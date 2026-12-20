"""AI scripts and object set-up scripts: ROM <-> editable source.

    python tools/formats/vm/cli.py extract [--rom baserom.sfc] [--out assets/vm] [--force]
    python tools/formats/vm/cli.py build   [--build-dir build/vm] [--src assets/vm]
    python tools/formats/vm/cli.py verify  [--build-dir build/vm] [--src assets/vm]
    python tools/formats/vm/cli.py seeds   [--rom baserom.sfc]

extract  ROM -> source under assets/vm/ai/ and assets/vm/setup/ (gitignored: game content).
         Existing files are left alone unless --force is given.
build    source -> binaries under <build-dir>/assets/vm/ (quiet on success).  Source files
         that are missing are extracted from the ROM first (existing files are never
         overwritten), so the command works on a fresh checkout.
verify   ROM -> source -> bytes in memory for every range, and (when the source directory
         exists) source on disk -> bytes; prints MATCH or MISMATCH per range, exit 1 on
         any mismatch.
seeds    code addresses found in the set-up scripts (tracer seeds), one per line.

Only --out (extract) and --build-dir (build) are written; temporary files carry the
process id, so several builds with different build directories can run at once.
"""

import argparse
import hashlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "formats"))

from vm import ai                  # noqa: E402
from vm import setup               # noqa: E402

ROM_SHA1 = "8133041a363e3cc68cedef40b49b6d20d03c505d"

# codec name -> (module, source subdirectory, source files, error class)
CODECS = {
    "ai": (ai, "ai", ["scripts.ais", "types.txt", "reactions.txt"], ai.AiError),
    "setup": (setup, "setup", ["scripts.oss", "tables.txt"], setup.SetupError),
}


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


def _snes(off):
    return "%02X:%04X" % (0xC0 | off >> 16, off & 0xFFFF)


def _extract_texts(rom, name):
    mod = CODECS[name][0]
    res = mod.extract(rom)
    return res[0] if isinstance(res, tuple) else res


def outputs(build_dir):
    """[(codec, range name, file offset, size, output path)]"""
    base = os.path.join(build_dir, "assets", "vm")
    res = []
    for name, (mod, _sub, _files, _err) in CODECS.items():
        for rname, (off, size) in mod.RANGES.items():
            res.append((name, rname, off, size, os.path.join(base, "%s_%s.bin" % (name, rname))))
    return res


# --------------------------------------------------------------------------------------

def cmd_extract(args):
    rom = _read_rom(args.rom)
    n = kept = 0
    for name, (_mod, sub, _files, _err) in CODECS.items():
        for fname, text in _extract_texts(rom, name).items():
            path = os.path.join(args.out, sub, fname)
            if os.path.exists(path) and not args.force:
                kept += 1
                continue
            _write(path, text)
            n += 1
    print("extracted %d files to %s%s" % (n, args.out,
                                          " (%d existing files kept; --force replaces them)" % kept
                                          if kept else ""))
    return 0


def _ensure_sources(src, rom_path):
    rom = None
    for name, (_mod, sub, files, _err) in CODECS.items():
        missing = [f for f in files if not os.path.exists(os.path.join(src, sub, f))]
        if not missing:
            continue
        if rom is None:
            rom = _read_rom(rom_path)
        texts = _extract_texts(rom, name)
        for f in missing:
            path = os.path.join(src, sub, f)
            if not os.path.exists(path):
                _write(path, texts[f])


def _build_codec(src, name):
    mod, sub, _files, _err = CODECS[name]

    def read(fname):
        with open(os.path.join(src, sub, fname), encoding="utf-8") as f:
            return f.read()
    return mod.build(read)


def cmd_build(args):
    try:
        _ensure_sources(args.src, args.rom)
        for name in CODECS:
            built = _build_codec(args.src, name)
            for codec, rname, off, size, path in outputs(args.build_dir):
                if codec != name:
                    continue
                data = built[rname]
                if len(data) != size:
                    raise CODECS[name][3]("%s: built %d bytes, the range %s is %d"
                                          % (path, len(data), _snes(off), size))
                _write(path, data)
    except (ai.AiError, setup.SetupError, OSError, KeyError) as e:
        sys.stderr.write("error: %s\n" % e)
        return 1
    return 0


def _report(label, off, size, built, rom):
    want = rom[off:off + size]
    if built == want:
        print("MATCH     %s-%s  %6d bytes  %s" % (_snes(off), _snes(off + size - 1), size, label))
        return True
    n = min(len(built), len(want))
    diff = next((i for i in range(n) if built[i] != want[i]), n)
    print("MISMATCH  %s-%s  %6d bytes  %s  (built %d bytes, first difference at %s)"
          % (_snes(off), _snes(off + size - 1), size, label, len(built), _snes(off + diff)))
    return False


def cmd_verify(args):
    rom = _read_rom(args.rom)
    ok = True
    total = 0
    print("round trip in memory (ROM -> source -> bytes):")
    for name, (mod, _sub, _files, err) in CODECS.items():
        texts = _extract_texts(rom, name)
        try:
            built = mod.build(lambda f: texts[f])
        except err as e:
            print("MISMATCH  %s: %s" % (name, e))
            ok = False
            continue
        for codec, rname, off, size, _path in outputs(args.build_dir):
            if codec == name:
                ok &= _report("%s %s" % (name, rname), off, size, built[rname], rom)
                total += size
    if os.path.isdir(args.src):
        print("files on disk (%s -> bytes):" % args.src)
        for name, (mod, sub, files, err) in CODECS.items():
            if not all(os.path.exists(os.path.join(args.src, sub, f)) for f in files):
                print("skipped   %s: source files missing (run extract)" % name)
                continue
            try:
                built = _build_codec(args.src, name)
            except (err, OSError) as e:
                print("MISMATCH  %s: %s" % (name, e))
                ok = False
                continue
            for codec, rname, off, size, _path in outputs(args.build_dir):
                if codec == name:
                    ok &= _report("%s/%s" % (sub, rname), off, size, built[rname], rom)
    print("%s: %d bytes in %d ranges" % ("all ranges match" if ok else "FAILED", total,
                                         len(outputs(args.build_dir))))
    return 0 if ok else 1


def cmd_seeds(args):
    rom = _read_rom(args.rom)
    _texts, codes = setup.extract(rom)
    for addr in sorted(codes):
        uses = ", ".join("C1:%04X %s" % (a, setup.OPS[op][1]) for a, op in codes[addr])
        print("C2:%04X  m16 x16  %s" % (addr, uses))
    return 0


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("command", choices=["extract", "build", "verify", "seeds"])
    ap.add_argument("--rom", default=os.path.join(ROOT, "baserom.sfc"))
    ap.add_argument("--out", default=os.path.join(os.environ.get("SOM_ASSETS") or os.path.join(ROOT, "assets"), "vm"))
    ap.add_argument("--src", default=os.path.join(os.environ.get("SOM_ASSETS") or os.path.join(ROOT, "assets"), "vm"))
    ap.add_argument("--build-dir", default=os.path.join(ROOT, "build", "vm"))
    ap.add_argument("--force", action="store_true", help="extract: replace existing files")
    args = ap.parse_args()
    if args.command in ("extract", "build", "verify"):
        # the animation fields of the type table are written with the anim codec's labels
        from anim.cli import labels as anim_labels
        ai.set_anim_labels(anim_labels(rom=_read_rom(args.rom)))
    return {"extract": cmd_extract, "build": cmd_build, "verify": cmd_verify,
            "seeds": cmd_seeds}[args.command](args)


if __name__ == "__main__":
    sys.exit(main())
