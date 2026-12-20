#!/usr/bin/env python3
"""Build the ROM from the database and compare it with baserom.sfc.

    python tools/build.py [--build-dir build/<name>] [options]

    --build-dir DIR   where everything is written (default build/default). Each agent uses
                      its own directory; two builds may run at once if the directories differ.
    --write-src       also write the generated source tree to the top-level src/
                      (coordinator only; a normal build never touches src/). Only files
                      listed in src/GENERATED.txt are ever replaced or removed.
    --src-dir DIR     with --write-src: write the tree to DIR instead of src/
    --strict-assets   fail when a codec manifest line cannot be used (default: fall back to
                      the ROM slice and warn)
    --no-assets       ignore db/assets/*.txt: every data range comes from the ROM
    --jobs N          parallel assembler processes (default: number of CPUs)
    --clean           delete the build directory first
    --map             also write som.map and som.labels (ld65 map file, VICE label file)
    -q                print only the result line

Steps: load db/ -> analyse -> generate ca65 source under DIR/src -> cut the data slices from
baserom.sfc into DIR/rom -> assemble the files that changed -> link DIR/som.sfc -> compare
SHA-1 with baserom.sfc. Exit status 0 only on MATCH.
"""
import argparse
import hashlib
import os
import re
import shlex
import shutil
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(HERE, "dis"))
sys.path.insert(0, HERE)

import setup as toolchain          # noqa: E402
import c816                        # noqa: E402
from c816 import fa, canon, ROMSIZE  # noqa: E402
import db as dbmod                 # noqa: E402
import trace as tracemod           # noqa: E402
import analysis                    # noqa: E402
import gen                         # noqa: E402

ROM_SHA1 = "8133041a363e3cc68cedef40b49b6d20d03c505d"
INCBIN_RE = re.compile(r'^\s*\.incbin\s+"([^"]+)"', re.M)


def log(quiet, *a):
    if not quiet:
        print(*a)
        sys.stdout.flush()


def write_if_changed(path, data):
    """Write bytes/str only when the content differs. Returns True when written."""
    if isinstance(data, str):
        data = data.encode("utf-8")
    try:
        with open(path, "rb") as f:
            if f.read() == data:
                return False
    except OSError:
        pass
    os.makedirs(os.path.dirname(path), exist_ok=True)
    tmp = path + ".tmp%d" % os.getpid()
    with open(tmp, "wb") as f:
        f.write(data)
    os.replace(tmp, path)
    return True


def resolve_assets(prog, build_dir, args, quiet):
    """Run the codec build steps and decide, for each manifest range, whether its built file
    can be used. -> ({(off, end): include path}, [warnings])"""
    warns = []
    if args.no_assets:
        return {}, warns
    database = prog.db
    rel_build = os.path.relpath(build_dir, ROOT).replace("\\", "/")
    failed = set()
    for (codec, cmd, path, line) in database.asset_cmds:
        cmdline = cmd.replace("{build}", rel_build).replace("{python}", sys.executable.replace("\\", "/"))
        try:
            r = subprocess.run(shlex.split(cmdline), cwd=ROOT, capture_output=True, text=True, timeout=600)
            if r.returncode != 0:
                failed.add(codec)
                warns.append("codec %s: build step failed (exit %d): %s" % (
                    codec, r.returncode, (r.stderr or r.stdout).strip().splitlines()[-1:] or ""))
        except (OSError, subprocess.TimeoutExpired, ValueError) as e:
            failed.add(codec)
            warns.append("codec %s: build step could not run: %s" % (codec, e))
    out = {}
    img = prog.img
    for (o, e, a) in prog.assets:
        where = "%s:%d" % (os.path.relpath(a.file, ROOT).replace("\\", "/"), a.line)
        if "{build}" in a.path:
            inc = a.path.replace("\\", "/").replace("{build}/", "")
            full = os.path.join(build_dir, inc)
        else:
            inc = a.path.replace("\\", "/")
            full = os.path.join(ROOT, inc)
        try:
            with open(full, "rb") as f:
                data = f.read()
        except OSError:
            warns.append("%s: %s not found; using the ROM slice for %s-%s" % (where, a.path, fa(a.start), fa(a.end)))
            continue
        if len(data) != e - o:
            warns.append("%s: %s is %d bytes, the range %s-%s is %d; using the ROM slice" % (
                where, a.path, len(data), fa(a.start), fa(a.end), e - o))
            continue
        if data != img[o:e]:
            first = next(i for i in range(e - o) if data[i] != img[o + i])
            warns.append("%s: %s differs from the ROM at +$%X (%s); using the ROM slice" % (
                where, a.path, first, fa(canon(o + first))))
            continue
        out[(o, e)] = inc
    return out, warns


def assemble_one(job):
    ca65, src, obj, inc, bin_dirs, key, keyfile = job
    cmd = [ca65, "--cpu", "65816", "-I", inc]
    for b in bin_dirs:
        cmd += ["--bin-include-dir", b]
    cmd += ["-o", obj, src]
    # run inside the build directory: a relative .incbin path is looked up there first
    # (the codec outputs), and only then in the repository root (prebuilt files in assets/)
    r = subprocess.run(cmd, cwd=bin_dirs[0], capture_output=True, text=True)
    if r.returncode != 0:
        try:
            os.remove(keyfile)
        except OSError:
            pass
        return src, (r.stderr or r.stdout).strip()
    with open(keyfile, "w") as f:
        f.write(key)
    return src, None


def describe_offset(prog, off):
    reg = prog.region_of(off)
    where = reg.path if reg else "?"
    i = None
    import bisect
    labs = sorted(prog.labels)
    j = bisect.bisect_right(labs, off) - 1
    near = ""
    if j >= 0 and reg and labs[j] >= reg.off:
        lab = prog.labels[labs[j]]
        near = " (%s+$%X)" % (lab.name, off - labs[j])
    return "%s in %s%s" % (fa(canon(off)), where, near)


def build(args):
    quiet = args.q
    t0 = time.time()
    build_dir = os.path.abspath(args.build_dir)
    if os.path.normcase(build_dir) == os.path.normcase(os.path.join(ROOT, "build")):
        raise SystemExit("use a sub-directory of build/ (for example --build-dir build/%s)" % "default")
    if args.clean and os.path.isdir(build_dir):
        shutil.rmtree(build_dir)
    os.makedirs(build_dir, exist_ok=True)
    if not toolchain.is_ready():
        toolchain.build()

    database = dbmod.DB()
    img = tracemod.load_image(database)
    if hashlib.sha1(img[:ROMSIZE]).hexdigest() != ROM_SHA1:
        raise SystemExit("baserom.sfc is not the expected ROM (SHA-1 %s)" % ROM_SHA1)
    prog = analysis.Program(img, database)
    t1 = time.time()

    asset_files, asset_warns = resolve_assets(prog, build_dir, args, quiet)
    g = gen.Generator(prog, asset_files)
    files = g.generate()
    g.unused()
    t2 = time.time()

    # sources
    changed = 0
    for rel, text in files.items():
        if write_if_changed(os.path.join(build_dir, rel), text):
            changed += 1
    srcdir = os.path.join(build_dir, "src")
    for dp, dn, fn in os.walk(srcdir):
        for f in fn:
            rel = os.path.relpath(os.path.join(dp, f), build_dir).replace("\\", "/")
            if rel not in files:
                os.remove(os.path.join(dp, f))
    # ROM slices
    for name, (off, ln) in g.slices.items():
        path = os.path.join(build_dir, name)
        try:
            ok = os.path.getsize(path) == ln
        except OSError:
            ok = False
        if not ok:
            write_if_changed(path, img[off:off + ln])

    # assemble
    ca65, ld65 = toolchain.tool("ca65"), toolchain.tool("ld65")
    inc_dir = os.path.join(srcdir, "include")
    inc_digest = hashlib.sha1()
    for rel in sorted(files):
        if rel.startswith("src/include/"):
            inc_digest.update(rel.encode())
            inc_digest.update(files[rel].encode("utf-8"))
    inc_digest.update((toolchain.installed_version() or "").encode())
    inc_digest = inc_digest.hexdigest()
    asset_digest = {}
    for (o, e), inc in asset_files.items():
        asset_digest[inc] = hashlib.sha1(img[o:e]).hexdigest()      # content equals the ROM range (checked)
    jobs = []
    objs = []
    for reg in prog.regions:
        rel = "src/" + reg.path
        text = files[rel]
        src = os.path.join(build_dir, rel)
        obj = os.path.join(build_dir, "obj", os.path.splitext(reg.path)[0] + ".o")
        objs.append((reg, obj))
        h = hashlib.sha1(text.encode("utf-8"))
        h.update(inc_digest.encode())
        for m in INCBIN_RE.finditer(text):
            h.update(asset_digest.get(m.group(1), "").encode())
        key = h.hexdigest()
        keyfile = obj + ".key"
        try:
            with open(keyfile) as f:
                fresh = f.read() == key and os.path.exists(obj)
        except OSError:
            fresh = False
        if not fresh:
            os.makedirs(os.path.dirname(obj), exist_ok=True)
            jobs.append((ca65, src, obj, inc_dir, (build_dir, ROOT), key, keyfile))
    errors = []
    if jobs:
        with ThreadPoolExecutor(max_workers=args.jobs) as ex:
            for src, err in ex.map(assemble_one, jobs):
                if err:
                    errors.append((src, err))
    t3 = time.time()
    if errors:
        for src, err in errors[:10]:
            print("assembler error in %s:" % os.path.relpath(src, ROOT))
            print("\n".join("    " + l for l in err.splitlines()[:12]))
        print("BUILD FAILED: %d file(s) did not assemble" % len(errors))
        return 2

    # link (one run: the ROM and the RAM-resident programs)
    out_rom = os.path.join(build_dir, "som.sfc")
    cmd = [ld65, "-C", os.path.join("src", "som.cfg"), "-o", "som.sfc"]
    if args.map:
        cmd += ["-m", "som.map", "-Ln", "som.labels"]
    cmd += [os.path.relpath(o, build_dir) for (_r, o) in objs]
    r = subprocess.run(cmd, cwd=build_dir, capture_output=True, text=True)
    if r.returncode != 0:
        print("\n".join((r.stderr or r.stdout).strip().splitlines()[:25]))
        print("BUILD FAILED: link error")
        return 2
    t4 = time.time()

    # compare
    with open(out_rom, "rb") as f:
        built = f.read()
    ok = True
    lines = []
    if built != img[:ROMSIZE]:
        ok = False
        lines.append("ROM MISMATCH: built %d bytes, SHA-1 %s" % (len(built), hashlib.sha1(built).hexdigest()))
        n = min(len(built), ROMSIZE)
        diffs = []
        i = 0
        while i < n and len(diffs) < 10:
            if built[i] != img[i]:
                j = i
                while j < n and built[j] != img[j]:
                    j += 1
                diffs.append((i, j))
                i = j
            else:
                i += 1
        for (a, b) in diffs:
            lines.append("    first differences: %s, %d byte(s): built %s, ROM %s" % (
                describe_offset(prog, a), b - a, built[a:min(b, a + 8)].hex(" "), img[a:min(b, a + 8)].hex(" ")))
        if len(built) != ROMSIZE:
            lines.append("    size differs: built %d, ROM %d" % (len(built), ROMSIZE))
    for (s, e, vo) in c816.OVERLAYS:
        names = [a[0] for a in g.areas if a[3] != "rom" and a[1] == s]
        if not names:
            continue
        image = [r.image for r in prog.regions if r.off == vo][0]
        try:
            with open(os.path.join(build_dir, image + ".bin"), "rb") as f:
                ov = f.read()
        except OSError:
            ov = b""
        want = img[vo:vo + (e - s)]
        if ov != want:
            ok = False
            first = next((i for i in range(min(len(ov), len(want))) if ov[i] != want[i]), min(len(ov), len(want)))
            lines.append("OVERLAY MISMATCH (%s): first difference at %s" % (image, fa(s + first)))

    problems = database.problems + prog.problems
    nerr = sum(1 for p in problems if p.sev == "error")
    nwarn = len(problems) - nerr
    st = g.stats
    code = st["insn_bytes"]
    if not quiet:
        for w in asset_warns:
            print("warning:", w)
        print("source: %d files (%d rewritten), %d assembled; %d instructions, %d routines, %d labels" % (
            len(prog.regions), changed, len(jobs), st["insn"], len(prog.routines), len(prog.labels)))
        print("bytes: %d as instructions, %d as pointer tables, %d typed/inline data, %d fill, "
              "%d from codecs, %d incbin from the ROM" % (
                  code, st["table_bytes"], st["typed_bytes"] + st["inline_bytes"], st["fill_bytes"],
                  st["asset_bytes"], st["incbin_bytes"]))
        if nerr or nwarn:
            print("database: %d error(s), %d warning(s) -- run: python tools/lint.py" % (nerr, nwarn))
        print("time: load+analyse %.1fs, generate %.1fs, assemble %.1fs, link %.1fs, total %.1fs" % (
            t1 - t0, t2 - t1, t3 - t2, t4 - t3, time.time() - t0))
    for l in lines:
        print(l)
    rejected = len(prog.assets) - len(asset_files) if not args.no_assets else 0
    note = ""
    if prog.assets and not args.no_assets:
        note = " (%d codec range(s) used, %d fell back to the ROM)" % (len(asset_files), rejected)
    if ok and args.strict_assets and (rejected or asset_warns):
        print("MISMATCH: --strict-assets and %d codec range(s) could not be used" % max(rejected, 1))
        return 1
    if ok:
        print("MATCH: %s is byte-identical to baserom.sfc, SHA-1 %s%s" % (
            os.path.relpath(out_rom, ROOT).replace("\\", "/"), ROM_SHA1, note))
    else:
        print("MISMATCH")

    if args.write_src and not ok:
        print("src/ not written: the build does not match")
    elif args.write_src:
        # The committed tree is generated for the state in which every codec range is
        # available. Only files this tool wrote before are ever removed: the list is kept in
        # <src>/GENERATED.txt, anything else under src/ (hand-written code) is left alone.
        g2 = gen.Generator(prog, None)
        files2 = g2.generate()
        top = os.path.abspath(args.src_dir or os.path.join(ROOT, "src"))
        listing = os.path.join(top, "GENERATED.txt")
        old = set()
        if os.path.isfile(listing):
            with open(listing, "r", encoding="utf-8") as f:
                old = set(ln.strip() for ln in f if ln.strip() and not ln.startswith("#"))
        new = set()
        n = 0
        for rel, text in files2.items():
            assert rel.startswith("src/")
            sub = rel[4:]
            new.add(sub)
            if write_if_changed(os.path.join(top, sub), text):
                n += 1
        gone = 0
        for sub in sorted(old - new):
            path = os.path.join(top, sub)
            if ".." not in sub.split("/") and os.path.isfile(path):
                os.remove(path)
                gone += 1
        write_if_changed(listing, "# Files written by tools/build.py --write-src. Do not edit them: "
                         "change db/ and regenerate.\n" + "".join(x + "\n" for x in sorted(new)))
        print("%s: %d file(s) written, %d stale file(s) removed, %d generated in total" % (
            os.path.relpath(top, ROOT).replace("\\", "/"), n, gone, len(new)))
    return 0 if ok else 1


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--build-dir", default=os.path.join(ROOT, "build", "default"))
    ap.add_argument("--write-src", action="store_true")
    ap.add_argument("--src-dir", help="with --write-src: write the tree here instead of src/")
    ap.add_argument("--strict-assets", action="store_true")
    ap.add_argument("--no-assets", action="store_true")
    ap.add_argument("--jobs", type=int, default=os.cpu_count() or 4)
    ap.add_argument("--clean", action="store_true")
    ap.add_argument("--map", action="store_true")
    ap.add_argument("-q", action="store_true")
    args = ap.parse_args()
    return build(args)


if __name__ == "__main__":
    sys.exit(main())
