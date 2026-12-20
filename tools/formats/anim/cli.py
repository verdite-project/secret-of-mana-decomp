"""Animation data of bank $D1 (tables, frame lists, scripts): ROM <-> listing text.

    python tools/formats/anim/cli.py extract [--force]          ROM -> assets/anim/*.txt
    python tools/formats/anim/cli.py build   [--build-dir DIR]  assets/anim/ -> <build>/assets/anim/*.bin
    python tools/formats/anim/cli.py verify  [--build-dir DIR]  round trip, MATCH / MISMATCH per range
    python tools/formats/anim/cli.py manifest                   print db/assets/anim.txt
    python tools/formats/anim/cli.py report                     what was found (counts, unreferenced bytes)
    python tools/formats/anim/cli.py labels  [--src DIR]        interior labels (tools/formats/codeclabels.py)

extract never overwrites an existing file unless --force is given.  build extracts any
missing file from the ROM first (existing files are never touched), is quiet on success and
writes only under the build directory (temporary files carry the process id), so builds with
different build directories can run at once.  Format: docs/formats/animation-scripts.md.
"""

import argparse
import hashlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "formats"))

from anim.bank import (FILES, RANGES, AnimError, assemble, check_coverage, extract,  # noqa: E402
                       fa, off, range_bytes)

ROM_SHA1 = "8133041a363e3cc68cedef40b49b6d20d03c505d"
ASSETS = os.path.join(os.environ.get("SOM_ASSETS") or os.path.join(ROOT, "assets"), "anim")


def read_rom(path):
    with open(path, "rb") as f:
        rom = f.read()
    if hashlib.sha1(rom).hexdigest() != ROM_SHA1:
        sys.stderr.write("warning: %s is not the expected USA ROM (SHA-1 mismatch)\n" % path)
    return rom


def _write(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    tmp = "%s.tmp%d" % (path, os.getpid())
    mode = "w" if isinstance(data, str) else "wb"
    kw = {"encoding": "utf-8", "newline": "\n"} if isinstance(data, str) else {}
    with open(tmp, mode, **kw) as f:
        f.write(data)
    os.replace(tmp, path)


def load_texts(src, rom, fill_missing=False):
    """[(file name, text)] from src; missing files come from the ROM (and are written to
    src when fill_missing)."""
    texts = []
    generated = None
    for fname, _ in FILES:
        path = os.path.join(src, fname)
        if os.path.exists(path):
            with open(path, encoding="utf-8") as f:
                texts.append((fname, f.read()))
            continue
        if generated is None:
            generated = extract(rom)[0]
        if fill_missing:
            _write(path, generated[fname])
        texts.append((fname, generated[fname]))
    return texts


def labels(src=ASSETS, rom=None):
    """Label -> ROM address, for other codecs that refer to this data."""
    if rom is None:
        rom = read_rom(os.path.join(ROOT, "baserom.sfc"))
    return assemble(load_texts(src, rom))[1]


def cmd_extract(args):
    rom = read_rom(args.rom)
    texts, report = extract(rom)
    n = kept = 0
    for fname, text in texts.items():
        path = os.path.join(args.src, fname)
        if os.path.exists(path) and not args.force:
            kept += 1
            continue
        _write(path, text)
        n += 1
    print("extracted %d files to %s%s" % (n, args.src, " (%d existing files kept; --force "
                                          "replaces them)" % kept if kept else ""))
    return 0


def mod_range_bytes(image, start, end):
    """The bytes the assembler produced from `start` on: up to `end`, or past it while they
    continue without a gap; a range that ends early must not leave a gap inside [start, end)."""
    starts = set(r[0] for r in RANGES)
    a = start
    while a in image and (a < end or a not in starts):
        a += 1
    stray = [x for x in range(a, end) if x in image]
    if stray:
        raise AnimError("%s-%s: gap at %s before produced bytes at %s" % (fa(start), fa(end), fa(a), fa(stray[0])))
    return bytes(image[x] for x in range(start, a))


def cmd_build(args):
    try:
        rom = read_rom(args.rom)
        image, _ = assemble(load_texts(args.src, rom, fill_missing=True))
        if os.environ.get("SOM_MOD") == "1":
            # tools/build.py --mod: a range may end early or run on past its end (as long as it
            # does not run into another range of this codec, which the assembler reports)
            done = 0
            for s, e, name, _, _ in RANGES:
                data = mod_range_bytes(image, s, e)
                done += len(data)
                _write(os.path.join(args.build_dir, "assets", "anim", name + ".bin"), data)
            if done != len(image):
                raise AnimError("%d byte(s) produced outside every range" % (len(image) - done))
            return 0
        check_coverage(image)
        for s, e, name, _, _ in RANGES:
            _write(os.path.join(args.build_dir, "assets", "anim", name + ".bin"), range_bytes(image, s, e))
    except (AnimError, OSError) as e:
        sys.stderr.write("anim build: %s\n" % e)
        return 1
    return 0


def _compare(label, image, rom):
    ok = True
    for s, e, name, _, _ in RANGES:
        want = rom[off(s):off(s) + (e - s)]
        try:
            got = range_bytes(image, s, e)
        except AnimError as ex:
            print("MISMATCH  %s-%s  %s: %s" % (fa(s), fa(e - 1), name, ex))
            ok = False
            continue
        if got == want:
            print("MATCH     %s-%s  %6d bytes  %s" % (fa(s), fa(e - 1), e - s, name))
        else:
            d = next(i for i in range(e - s) if got[i] != want[i])
            print("MISMATCH  %s-%s  %6d bytes  %s  first difference at %s" % (
                fa(s), fa(e - 1), e - s, name, fa(s + d)))
            ok = False
    return ok


def cmd_verify(args):
    rom = read_rom(args.rom)
    ok = True
    print("round trip in memory (ROM -> text -> bytes):")
    try:
        texts, _ = extract(rom)
        image, _ = assemble([(f, texts[f]) for f, _ in FILES])
        check_coverage(image)
        ok &= _compare("rom", image, rom)
    except AnimError as e:
        print("MISMATCH  %s" % e)
        ok = False
    if all(os.path.exists(os.path.join(args.src, f)) for f, _ in FILES):
        print("files on disk (%s -> bytes):" % args.src)
        try:
            image, _ = assemble(load_texts(args.src, rom))
            check_coverage(image)
            ok &= _compare("disk", image, rom)
        except AnimError as e:
            print("MISMATCH  %s" % e)
            ok = False
    bdir = os.path.join(args.build_dir, "assets", "anim")
    if os.path.isdir(bdir):
        bad = 0
        for s, e, name, _, _ in RANGES:
            p = os.path.join(bdir, name + ".bin")
            if not os.path.exists(p) or open(p, "rb").read() != rom[off(s):off(s) + (e - s)]:
                bad += 1
        print("built files in %s: %s" % (bdir, "MATCH" if not bad else "%d MISMATCH" % bad))
        ok &= not bad
    total = sum(e - s for s, e, *_ in RANGES)
    print("%s: %d bytes in %d ranges" % ("all ranges match" if ok else "FAILED", total, len(RANGES)))
    return 0 if ok else 1


def cmd_report(args):
    rom = read_rom(args.rom)
    _, r = extract(rom)
    print("scripts with a label: %d (%d effect)" % (r["scripts"], r["effect_scripts"]))
    print("animation tables: %d, frame lists: %d" % (r["tables"], r["flists"]))
    print("unreferenced scripts (no reader found, decoded in the dialect of their area): %d, "
          "%d bytes reached only from them" % (len(r["unreferenced"]), r["unreferenced_bytes"]))
    print("  " + " ".join("D1:%04X" % a for a in r["unreferenced"]))
    for s, e in r["raw"]:
        print("raw (does not decode) D1:%04X-%04X %d bytes" % (s, e, e - s))
    for a in r["inside"]:
        print("script starting inside another script's command: D1:%04X" % a)
    for what, a, why in r["excluded"]:
        print("not followed: %s = $%04X (%s)" % (what, a, why))
    pr = r["pieces"]
    print("piece lists: %d tables, %d records (%d in swing-arc form), %d unreferenced records"
          % (pr["tables"], pr["records"], pr["arc"], pr["unreferenced"]))
    for s, e in pr["raw"]:
        print("piece area raw (does not decode) %02X:%04X-%04X %d bytes" % (s >> 16, s & 0xFFFF, e & 0xFFFF, e - s))
    return 0


def cmd_manifest(_args):
    out = [
        "# db/assets/anim.txt -- ranges rebuilt by the animation codec (tools/formats/anim/;",
        "# format in docs/formats/animation-scripts.md).  Source: assets/anim/*.txt (gitignored),",
        "# written by `python tools/formats/anim/cli.py extract`; the build step extracts missing files.",
        "# Generated by `python tools/formats/anim/cli.py manifest`.",
        "!build {python} tools/formats/anim/cli.py build --build-dir {build}",
        "#",
        "# start    end(exclusive)  path of the built binary                 fields",
    ]
    for s, e, name, label, note in RANGES:
        out.append("%s    +$%04X      %-40s label=%-24s note=%s" % (
            fa(s), e - s, "{build}/assets/anim/%s.bin" % name, label, note))
    print("\n".join(out))
    return 0


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("command", choices=["extract", "build", "verify", "manifest", "report", "labels"])
    ap.add_argument("--rom", default=os.path.join(ROOT, "baserom.sfc"))
    ap.add_argument("--src", default=ASSETS)
    ap.add_argument("--build-dir", default=os.path.join(ROOT, "build", "anim"))
    ap.add_argument("--force", action="store_true")
    args = ap.parse_args()
    if not os.path.isabs(args.build_dir):
        args.build_dir = os.path.join(ROOT, args.build_dir)
    if args.command == "labels":
        import codeclabels
        given = any(a == "--src" or a.startswith("--src=") for a in sys.argv[1:])
        return codeclabels.cli_labels("anim", args.src if given else None)
    return {"extract": cmd_extract, "build": cmd_build, "verify": cmd_verify,
            "manifest": cmd_manifest, "report": cmd_report}[args.command](args)


if __name__ == "__main__":
    sys.exit(main())
