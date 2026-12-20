"""Record tables (stats, levels, drops ...): ROM <-> named-column TSV.

    python tools/formats/tables/cli.py extract [--rom baserom.sfc] [--out assets/tables] [--force]
    python tools/formats/tables/cli.py build   [--build-dir build/tables] [--src assets/tables]
    python tools/formats/tables/cli.py verify  [--build-dir build/tables] [--src assets/tables]
    python tools/formats/tables/cli.py manifest
    python tools/formats/tables/cli.py labels      interior labels (none: tools/formats/codeclabels.py)

extract   ROM -> one <table>.tsv (shops.txt) per table under assets/tables/ (gitignored: game content).
          Existing files are left alone unless --force is given.
build     TSV -> binaries under <build-dir>/assets/tables/<table>.bin (quiet on success).
          Missing TSV files are extracted from the ROM first (existing files are never
          overwritten), so the command works on a fresh checkout.
verify    ROM -> text -> bytes in memory for every table, and (when the source directory
          exists) TSV on disk -> bytes; MATCH or MISMATCH per range, exit 1 on any mismatch.
manifest  print db/assets/tables.txt.

Only --out (extract) and --build-dir (build) are written; temporary files carry the
process id, so several builds with different build directories can run at once.
Tables, layouts and column meanings: tools/formats/tables/schema.py, docs/formats/tables.md.
"""

import argparse
import hashlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "formats"))

from tables.codec import TableError, set_anim_labels     # noqa: E402
from tables.schema import TABLES         # noqa: E402

ROM_PATH = os.path.join(ROOT, "baserom.sfc")

ROM_SHA1 = "8133041a363e3cc68cedef40b49b6d20d03c505d"


def _read_rom(path):
    with open(path, "rb") as f:
        rom = f.read()
    if hashlib.sha1(rom).hexdigest() != ROM_SHA1:
        sys.stderr.write("warning: %s is not the expected USA ROM (SHA-1 mismatch)\n" % path)
    return rom


def _write(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    tmp = "%s.tmp%d" % (path, os.getpid())
    if isinstance(data, str):
        with open(tmp, "w", encoding="utf-8", newline="\n") as f:
            f.write(data)
    else:
        with open(tmp, "wb") as f:
            f.write(data)
    os.replace(tmp, path)


def _snes(t, rel=0):
    a = t.start + rel
    return "%02X:%04X" % (a >> 16, a & 0xFFFF)


def _src(src, t):
    return os.path.join(src, t.name + t.ext)


def _bin(build_dir, t):
    return os.path.join(build_dir, "assets", "tables", t.name + ".bin")


def cmd_extract(args):
    rom = _read_rom(args.rom)
    n = kept = 0
    for t in TABLES:
        path = _src(args.out, t)
        if os.path.exists(path) and not args.force:
            kept += 1
            continue
        _write(path, t.decode(rom))
        n += 1
    print("extracted %d files to %s%s" % (n, args.out, " (%d existing files kept; --force "
                                          "replaces them)" % kept if kept else ""))
    return 0


def cmd_build(args):
    try:
        rom = _read_rom(args.rom)     # item names in the shop lists are resolved through it
        for t in TABLES:
            path = _src(args.src, t)
            if not os.path.exists(path):
                _write(path, t.decode(rom))
            with open(path, encoding="utf-8") as f:
                data = t.encode(f.read(), path, rom=rom)
            _write(_bin(args.build_dir, t), data)
    except (TableError, OSError) as e:
        sys.stderr.write("error: %s\n" % e)
        return 1
    return 0


def _report(label, t, built, rom):
    want = rom[t.offset:t.offset + t.length]
    rng = "%s-%s" % (_snes(t), _snes(t, t.length - 1))
    if built == want:
        print("MATCH     %s  %6d bytes  %s" % (rng, t.length, label))
        return True
    n = min(len(built), len(want))
    diff = next((i for i in range(n) if built[i] != want[i]), n)
    print("MISMATCH  %s  %6d bytes  %s  (built %d bytes, first difference at %s)"
          % (rng, t.length, label, len(built), _snes(t, diff)))
    return False


def cmd_verify(args):
    rom = _read_rom(args.rom)
    ok = True
    total = 0
    print("round trip in memory (ROM -> text -> bytes):")
    for t in TABLES:
        try:
            built = t.encode(t.decode(rom), rom=rom)
        except TableError as e:
            print("MISMATCH  %s: %s" % (t.name, e))
            ok = False
            continue
        ok &= _report(t.name, t, built, rom)
        total += t.length
    if os.path.isdir(args.src):
        print("files on disk (%s -> bytes):" % args.src)
        for t in TABLES:
            path = _src(args.src, t)
            if not os.path.exists(path):
                print("skipped   %s: source file missing (run extract)" % t.name)
                continue
            try:
                with open(path, encoding="utf-8") as f:
                    built = t.encode(f.read(), path, rom=rom)
            except (TableError, OSError) as e:
                print("MISMATCH  %s: %s" % (t.name, e))
                ok = False
                continue
            ok &= _report(os.path.basename(path), t, built, rom)
    print("%s: %d bytes in %d ranges" % ("all ranges match" if ok else "FAILED", total, len(TABLES)))
    return 0 if ok else 1


def cmd_manifest(_args):
    out = [
        "# db/assets/tables.txt -- ranges rebuilt by the record table codec",
        "# (tools/formats/tables/; layouts and columns in docs/formats/tables.md).",
        "# Source: assets/tables/*.tsv (gitignored), written by",
        "# `python tools/formats/tables/cli.py extract`; the build step extracts missing files itself.",
        "# Generated by `python tools/formats/tables/cli.py manifest`.",
        "!build {python} tools/formats/tables/cli.py build --build-dir {build}",
        "#",
        "# start    end(exclusive)  path of the built binary                 fields",
    ]
    for t in sorted(TABLES, key=lambda t: t.start):
        end = t.start + t.length
        fields = ("label=%-22s " % t.label if t.label else "") + "note=" + t.manifest_note()
        out.append("%s    %02X:%04X    %-40s %s" % (
            _snes(t), end >> 16, end & 0xFFFF, "{build}/assets/tables/%s.bin" % t.name, fields))
    print("\n".join(out))
    return 0


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("command", choices=["extract", "build", "verify", "manifest", "labels"])
    ap.add_argument("--rom", default=os.path.join(ROOT, "baserom.sfc"))
    ap.add_argument("--out", default=os.path.join(os.environ.get("SOM_ASSETS") or os.path.join(ROOT, "assets"), "tables"))
    ap.add_argument("--src", default=os.path.join(os.environ.get("SOM_ASSETS") or os.path.join(ROOT, "assets"), "tables"))
    ap.add_argument("--build-dir", default=os.path.join(ROOT, "build", "tables"))
    ap.add_argument("--force", action="store_true", help="extract: replace existing files")
    args = ap.parse_args()
    if args.command == "labels":
        import codeclabels
        return codeclabels.cli_labels("tables")
    if args.command != "manifest":
        # script columns are written with the labels of the animation codec
        from anim.cli import labels as anim_labels
        set_anim_labels(anim_labels(rom=_read_rom(args.rom)))
    return {"extract": cmd_extract, "build": cmd_build, "verify": cmd_verify,
            "manifest": cmd_manifest}[args.command](args)


if __name__ == "__main__":
    sys.exit(main())
