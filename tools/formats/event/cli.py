"""Event script and dialogue text codec.

    python tools/formats/event/cli.py extract [--rom baserom.sfc] [--out assets/event]
    python tools/formats/event/cli.py build   [--build-dir build/event] [--src assets/event]
    python tools/formats/event/cli.py verify  [--build-dir build/event] [--rom baserom.sfc]

extract  ROM -> script source under assets/event/ (gitignored: it is game content)
build    script source -> binaries under <build-dir>/assets/event/ (quiet on success)
verify   decodes every range from the ROM, encodes it again in memory and compares
         (and, when assets/event/ exists, also checks that the files on disk still
         rebuild the ROM bytes); prints MATCH or MISMATCH per range, exit status 1 on
         any mismatch

Nothing is written outside --out (extract) or --build-dir (build, verify), so the tool
can run next to other agents' builds.
"""

import argparse
import hashlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "formats"))

from event import script as S          # noqa: E402
from event import tables as TB         # noqa: E402

ROM_SHA1 = "8133041a363e3cc68cedef40b49b6d20d03c505d"


def _read_rom(path):
    with open(path, "rb") as f:
        rom = f.read()
    if hashlib.sha1(rom).hexdigest() != ROM_SHA1:
        sys.stderr.write("warning: %s is not the expected USA ROM (SHA-1 mismatch)\n" % path)
    return rom


def _write(path, data, binary=False):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    tmp = path + ".tmp%d" % os.getpid()
    if binary:
        with open(tmp, "wb") as f:
            f.write(data)
    else:
        with open(tmp, "w", encoding="utf-8", newline="\n") as f:
            f.write(data)
    os.replace(tmp, path)


def _snes(off):
    return "%02X:%04X" % (0xC0 | off >> 16, off & 0xFFFF)


# --------------------------------------------------------------------------------------

def cmd_extract(args):
    rom = _read_rom(args.rom)
    out = args.out
    count = 0
    for blk in S.BLOCKS:
        cfg, files = S.decode_block(rom, blk)
        d = os.path.join(out, blk.name)
        keep = {"block.cfg"} | {name for name, _ in files}
        if os.path.isdir(d):
            for old in os.listdir(d):
                if old.endswith(".evs") and old not in keep:
                    os.remove(os.path.join(d, old))
        _write(os.path.join(d, "block.cfg"), cfg)
        for name, text in files:
            _write(os.path.join(d, name), text)
            count += 1
    for tab in TB.TABLES:
        _write(os.path.join(out, "tables", tab.name + ".txt"), TB.decode_table(rom, tab))
        count += 1
    print("extracted %d files to %s" % (count, out))
    return 0


def _build_block_from_dir(src, blk):
    d = os.path.join(src, blk.name)
    with open(os.path.join(d, "block.cfg"), encoding="utf-8") as f:
        cfg = S.parse_config(f.read())

    def read_file(name):
        with open(os.path.join(d, name), encoding="utf-8") as f:
            return f.read()
    return S.encode_block(cfg, read_file)


def _build_table_from_dir(src, tab):
    with open(os.path.join(src, "tables", tab.name + ".txt"), encoding="utf-8") as f:
        return TB.encode_table(f.read(), tab)


def outputs(build_dir):
    """[(file offset, size, output path, kind, object)] for every range the codec rebuilds."""
    base = os.path.join(build_dir, "assets", "event")
    res = []
    for blk in S.BLOCKS:
        res.append((blk.offset, blk.size, os.path.join(base, "event_%s.bin" % blk.name), "block", blk))
    for tab in TB.TABLES:
        res.append((tab.offset, tab.size, os.path.join(base, tab.name + ".bin"), "table", tab))
    return res


def cmd_build(args):
    src = args.src
    if not os.path.isdir(src):
        # Fresh checkout: extract the sources from the ROM first (never overwrites).
        args.out = src
        rc = cmd_extract(args)
        if rc or not os.path.isdir(src):
            sys.stderr.write("error: %s does not exist and could not be extracted\n" % src)
            return 1
    try:
        for off, size, path, kind, obj in outputs(args.build_dir):
            data = _build_block_from_dir(src, obj) if kind == "block" else _build_table_from_dir(src, obj)
            if len(data) != size and not (os.environ.get("SOM_MOD") == "1" and len(data) > size):
                raise S.ScriptError("%s: built %d bytes, the range is %d" % (path, len(data), size))
            _write(path, data, binary=True)
    except (S.ScriptError, TB.TableError, OSError) as e:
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
    for blk in S.BLOCKS:
        cfg, files = S.decode_block(rom, blk)
        texts = dict(files)
        built = S.encode_block(S.parse_config(cfg), lambda name: texts[name])
        ok &= _report("event scripts, block %s" % blk.name, blk.offset, blk.size, built, rom)
        total += blk.size
    for tab in TB.TABLES:
        built = TB.encode_table(TB.decode_table(rom, tab), tab)
        ok &= _report("text table %s" % tab.name, tab.offset, tab.size, built, rom)
        total += tab.size
    if os.path.isdir(args.src):
        print("files on disk (%s -> bytes):" % args.src)
        for off, size, path, kind, obj in outputs(args.build_dir):
            try:
                built = _build_block_from_dir(args.src, obj) if kind == "block" \
                    else _build_table_from_dir(args.src, obj)
            except (S.ScriptError, TB.TableError, OSError) as e:
                print("MISMATCH  %s  %s  (%s)" % (_snes(off), os.path.basename(path), e))
                ok = False
                continue
            ok &= _report(os.path.basename(path), off, size, built, rom)
    print("%s: %d bytes in %d ranges" % ("all ranges match" if ok else "FAILED", total,
                                         len(S.BLOCKS) + len(TB.TABLES)))
    return 0 if ok else 1


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("command", choices=["extract", "build", "verify"])
    ap.add_argument("--rom", default=os.path.join(ROOT, "baserom.sfc"))
    ap.add_argument("--out", default=os.path.join(os.environ.get("SOM_ASSETS") or os.path.join(ROOT, "assets"), "event"),
                    help="extract: destination directory")
    ap.add_argument("--src", default=os.path.join(os.environ.get("SOM_ASSETS") or os.path.join(ROOT, "assets"), "event"),
                    help="build/verify: directory holding the extracted source")
    ap.add_argument("--build-dir", default=os.path.join(ROOT, "build", "event"))
    args = ap.parse_args()
    return {"extract": cmd_extract, "build": cmd_build, "verify": cmd_verify}[args.command](args)


if __name__ == "__main__":
    sys.exit(main())
