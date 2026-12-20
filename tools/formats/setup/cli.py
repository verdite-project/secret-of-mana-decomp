"""Set-up object data (sprite scripts, frames, BG blocks, cell tables, action scripts): ROM <-> text.

    python tools/formats/setup/cli.py extract [--force]          ROM -> assets/setup/*.txt
    python tools/formats/setup/cli.py build   [--build-dir DIR]  assets/setup/ -> <build>/assets/setup/*.bin
    python tools/formats/setup/cli.py verify  [--build-dir DIR]  round trip, MATCH / MISMATCH per range
    python tools/formats/setup/cli.py manifest                   print db/assets/setup.txt
    python tools/formats/setup/cli.py report                     what was found
    python tools/formats/setup/cli.py ptrfields                  ptrfield lines for db/seeds.txt (relocation)
    python tools/formats/setup/cli.py labels  [--src DIR]        interior labels (tools/formats/codeclabels.py)

extract never overwrites an existing file unless --force is given.  build extracts any
missing file from the ROM first (existing files are never touched), is quiet on success and
writes only under the build directory (temporary files carry the process id), so builds with
different build directories can run at once.  Formats: docs/formats/setup-sprites.md,
docs/formats/action-scripts.md.
"""

import argparse
import hashlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "formats"))

from setup import parts  # noqa: E402
from setup.listing import ListingError, fa, mod_range_bytes, range_bytes  # noqa: E402

ROM_SHA1 = "8133041a363e3cc68cedef40b49b6d20d03c505d"
CODEC = "setup"
ASSETS = os.path.join(os.environ.get("SOM_ASSETS") or os.path.join(ROOT, "assets"), CODEC)


def off(a):
    return ((a >> 16) & 0x3F) << 16 | (a & 0xFFFF)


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
    texts = []
    generated = None
    for fname in parts.file_names():
        path = os.path.join(src, fname)
        if os.path.exists(path):
            with open(path, encoding="utf-8") as f:
                texts.append((fname, f.read()))
            continue
        if generated is None:
            generated = parts.extract(rom)[0]
        if fill_missing:
            _write(path, generated[fname])
        texts.append((fname, generated[fname]))
    return texts


def cmd_extract(args):
    rom = read_rom(args.rom)
    texts, _ = parts.extract(rom)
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


def cmd_build(args):
    try:
        rom = read_rom(args.rom)
        image, _ = parts.assemble(load_texts(args.src, rom, fill_missing=True))
        mod = os.environ.get("SOM_MOD") == "1"
        starts = {r[0] for r in parts.ranges()}
        done = 0
        for s, e, name, _, _ in parts.ranges():
            # tools/build.py --mod: a range may end early or run on past its end (a list or script
            # that grew); otherwise every range is exactly its manifest size
            data = mod_range_bytes(image, s, e, starts) if mod else range_bytes(image, s, e)
            done += len(data)
            _write(os.path.join(args.build_dir, "assets", CODEC, name + ".bin"), data)
        if mod and done != len(image):
            raise ListingError("%d byte(s) assembled outside every range" % (len(image) - done))
    except (ListingError, OSError) as e:
        sys.stderr.write("%s build: %s\n" % (CODEC, e))
        return 1
    return 0


def _compare(image, rom):
    ok = True
    for s, e, name, _, _ in parts.ranges():
        want = rom[off(s):off(s) + (e - s)]
        try:
            got = range_bytes(image, s, e)
        except ListingError as ex:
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
        texts, _ = parts.extract(rom)
        image, _ = parts.assemble([(f, texts[f]) for f in parts.file_names()])
        ok &= _compare(image, rom)
    except ListingError as e:
        print("MISMATCH  %s" % e)
        ok = False
    if all(os.path.exists(os.path.join(args.src, f)) for f in parts.file_names()):
        print("files on disk (%s -> bytes):" % args.src)
        try:
            image, _ = parts.assemble(load_texts(args.src, rom))
            ok &= _compare(image, rom)
        except ListingError as e:
            print("MISMATCH  %s" % e)
            ok = False
    bdir = os.path.join(args.build_dir, "assets", CODEC)
    if os.path.isdir(bdir):
        bad = 0
        for s, e, name, _, _ in parts.ranges():
            p = os.path.join(bdir, name + ".bin")
            if not os.path.exists(p) or open(p, "rb").read() != rom[off(s):off(s) + (e - s)]:
                bad += 1
        print("built files in %s: %s" % (bdir, "MATCH" if not bad else "%d MISMATCH" % bad))
        ok &= not bad
    total = sum(e - s for s, e, *_ in parts.ranges())
    print("%s: %d bytes in %d ranges" % ("all ranges match" if ok else "FAILED", total, len(parts.ranges())))
    return 0 if ok else 1


def cmd_report(args):
    rom = read_rom(args.rom)
    _, rep = parts.extract(rom)
    for k in sorted(rep):
        v = rep[k]
        if k.endswith("_ptrfields"):
            print("%s: %d pointer words (see `ptrfields`)" % (k, len(v)))
        elif isinstance(v, list):
            print("%s: %d" % (k, len(v)))
            for x in v[:40]:
                print("    %s" % (x,))
        else:
            print("%s: %s" % (k, v))
    return 0


def cmd_ptrfields(args):
    """`ptrfield` lines (db/seeds.txt syntax) for every pointer word the text writes as a label or
    routine name: with them the build writes those words as label references (relocation)."""
    rom = read_rom(args.rom)
    _, rep = parts.extract(rom)
    seen = set()
    out = ["# ptrfield lines for the set-up object codec (tools/formats/setup/cli.py ptrfields)"]
    for k in sorted(rep):
        if not k.endswith("_ptrfields"):
            continue
        for a, bank in sorted(rep[k]):
            if a in seen:
                continue
            seen.add(a)
            out.append("ptrfield %s ptr16 bank=%02X" % (fa(a), bank))
    print("\n".join(out))
    return 0


MANIFEST_HEAD = None


def cmd_manifest(_args):
    if MANIFEST_HEAD:
        out = list(MANIFEST_HEAD)
        for s, e, name, label, note in parts.ranges():
            out.append("%s    +$%04X      %-42s label=%-24s note=%s" % (
                fa(s), e - s, "{build}/assets/%s/%s.bin" % (CODEC, name), label, note))
        print("\n".join(out))
        return 0
    out = [
        "# db/assets/setup.txt -- ranges rebuilt by the set-up object data codec (tools/formats/setup/;",
        "# formats in docs/formats/setup-sprites.md and docs/formats/action-scripts.md).",
        "# Source: assets/setup/*.txt (gitignored), written by `python tools/formats/setup/cli.py extract`;",
        "# the build step extracts missing files.  Generated by `python tools/formats/setup/cli.py manifest`.",
        "!build {python} tools/formats/setup/cli.py build --build-dir {build}",
        "#",
        "# start    end(exclusive)  path of the built binary                  fields",
    ]
    for s, e, name, label, note in parts.ranges():
        out.append("%s    +$%04X      %-42s label=%-24s note=%s" % (
            fa(s), e - s, "{build}/assets/setup/%s.bin" % name, label, note))
    print("\n".join(out))
    return 0


def cmd_labels(args):
    import codeclabels
    return codeclabels.cli_labels(CODEC, args.src if args.src_given else None)


def main(doc=None):
    ap = argparse.ArgumentParser(description=doc or __doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("command", choices=["extract", "build", "verify", "manifest", "report", "ptrfields", "labels"])
    ap.add_argument("--rom", default=os.path.join(ROOT, "baserom.sfc"))
    ap.add_argument("--src", default=ASSETS)
    ap.add_argument("--build-dir", default=os.path.join(ROOT, "build", CODEC))
    ap.add_argument("--force", action="store_true")
    args = ap.parse_args()
    args.src_given = any(a == "--src" or a.startswith("--src=") for a in sys.argv[1:])
    if not os.path.isabs(args.build_dir):
        args.build_dir = os.path.join(ROOT, args.build_dir)
    return {"extract": cmd_extract, "build": cmd_build, "verify": cmd_verify,
            "manifest": cmd_manifest, "report": cmd_report, "ptrfields": cmd_ptrfields,
            "labels": cmd_labels}[args.command](args)


if __name__ == "__main__":
    sys.exit(main())
