"""Secret of Mana graphics assets: extract, rebuild, verify.

    python tools/formats/gfx/cli.py extract [--force] [--only PREFIX]
                                          ROM -> assets/gfx/<name>.{png,pal.txt,txt,bin}
    python tools/formats/gfx/cli.py build   [--build-dir build/x]
                                          assets/gfx/* -> <build>/assets/gfx/<name>.bin
    python tools/formats/gfx/cli.py verify  [--build-dir build/x]
                                          MATCH/MISMATCH per kind, and per range on failure
    python tools/formats/gfx/cli.py manifest   rewrite db/assets/gfx.txt
    python tools/formats/gfx/cli.py list       the range table with sizes
    python tools/formats/gfx/cli.py labels     interior labels (none: tools/formats/codeclabels.py)
    python tools/formats/gfx/cli.py picture [OUT.png] [--gain N]
                                          decode the title picture (lossy, view only; N
                                          multiplies the brightness of the preview)

The range table is tools/formats/gfx/ranges.txt (one line per ROM range, see its header).
`build` is quiet on success, writes only under the build directory, extracts any asset that
is missing from baserom.sfc first (existing assets are never overwritten) and skips outputs
that are newer than their asset, so it is cheap to run on every build and safe to run at
the same time as another build with a different build directory.  `verify` does the round
trip from the ROM in memory (decode, encode, compare with the ROM range) and, when the build
directory holds built files, compares those with the ROM too.  Exit status 1 on any
mismatch.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, HERE)
sys.path.append(os.path.join(ROOT, "tools"))
sys.path.insert(0, os.path.join(HERE, "..", "lz"))

from snesdis.codec import tiles      # noqa: E402
from snesdis.codec import palette    # noqa: E402
import maskhist   # noqa: E402
import frames     # noqa: E402
from snesdis.codec import bitmap     # noqa: E402
import somlz      # noqa: E402

ROM = os.path.join(ROOT, "baserom.sfc")
ASSETS = os.path.join(os.environ.get("SOM_ASSETS") or os.path.join(ROOT, "assets"), "gfx")
MANIFEST = os.path.join(ROOT, "db", "assets", "gfx.txt")
RANGES = os.path.join(HERE, "ranges.txt")


def parse_addr(text):
    v = int(text.replace(":", "").replace("$", ""), 16)
    return v


def to_off(addr):
    return ((addr >> 16) & 0x3F) << 16 | (addr & 0xFFFF)


def fa(addr):
    return "%02X:%04X" % (addr >> 16, addr & 0xFFFF)


class Range:
    def __init__(self, start, end, kind, name, opts, line):
        self.start, self.end, self.kind, self.name, self.opts, self.line = start, end, kind, name, opts, line
        self.off = to_off(start)
        self.size = end - start
        self.claims = kind not in ("lz1", "lz2")     # their ROM range belongs to db/assets/lz.txt

    def asset_ext(self):
        if self.kind in ("tiles", "lz1", "lz2", "bits") or (self.kind == "mh" and self.opts.get("fmt") != "bin"):
            return ".png"
        if self.kind == "pal":
            return ".pal.txt"
        if self.kind == "frames":
            return ".txt"
        return ".bin"

    def asset_path(self):
        return os.path.join(ASSETS, self.name.replace("/", os.sep) + self.asset_ext())

    def built_path(self, bdir):
        return os.path.join(bdir, self.name.replace("/", os.sep) + ".bin")


def load_ranges():
    out = []
    names = set()
    for num, raw in enumerate(open(RANGES, encoding="utf-8"), 1):
        line = raw.split("#")[0].strip()
        if not line:
            continue
        f = line.split()
        if len(f) < 4:
            raise ValueError("ranges.txt:%d: need START END KIND NAME" % num)
        start, end = parse_addr(f[0]), parse_addr(f[1])
        if f[1].startswith("+"):
            end = start + int(f[1][1:].replace("$", ""), 16)
        opts = {}
        for tok in f[4:]:
            k, _, v = tok.partition("=")
            opts[k] = v
        r = Range(start, end, f[2], f[3], opts, num)
        if r.size <= 0 or (start >> 16) != ((end - 1) >> 16):
            raise ValueError("ranges.txt:%d: bad range %s-%s" % (num, f[0], f[1]))
        if r.name in names:
            raise ValueError("ranges.txt:%d: duplicate name %s" % (num, r.name))
        names.add(r.name)
        out.append(r)
    claimed = sorted((r for r in out if r.claims), key=lambda r: r.off)
    for a, b in zip(claimed, claimed[1:]):
        if a.off + a.size > b.off:
            raise ValueError("ranges.txt: %s (line %d) overlaps %s (line %d)" % (a.name, a.line, b.name, b.line))
    return out


# ----------------------------------------------------------------------------- codecs

def lz_stage2(rom, r):
    """Decompressed LZ blob (lz1: tiles; lz2: a mask-history stream of whole groups)."""
    data, used, _ = somlz.decompress(rom, r.off)
    if used != r.size:
        raise ValueError("%s: LZ blob is %d bytes, range says %d" % (r.name, used, r.size))
    return data


def decode(rom, r):
    """ROM range -> asset content: ('png', fmt, tile bytes, cols) | ('text', str) | ('bin', bytes)."""
    raw = rom[r.off:r.off + r.size]
    k = r.kind
    if k == "tiles":
        return ("png", r.opts.get("fmt", "4"), raw, int(r.opts.get("cols", "16")))
    if k == "pal":
        return ("text", palette.to_text(raw, int(r.opts.get("cols", "16")), int(r.opts.get("first", "0"))))
    if k == "lz1":
        return ("png", r.opts.get("fmt", "2"), lz_stage2(rom, r), int(r.opts.get("cols", "16")))
    if k in ("mh", "lz2"):
        stream = lz_stage2(rom, r) if k == "lz2" else raw
        groups = maskhist.count_groups(stream)
        data, used = maskhist.unpack(stream, 0, groups * 8)
        if used != len(stream):
            raise ValueError("%s: stream does not end on a group boundary" % r.name)
        fmt = r.opts.get("fmt", "4")
        if fmt == "bin":
            return ("bin", data)
        return ("png", fmt, data, int(r.opts.get("cols", "16")))
    if k == "frames":
        return ("text", frames.to_text(rom, r))
    if k == "bin":
        return ("bin", raw)
    if k == "bits":
        return ("bits", raw)
    raise ValueError("ranges.txt:%d: unknown kind %s" % (r.line, k))


def tile_count(rom, r):
    k = r.kind
    fmt = r.opts.get("fmt", "4")
    if k == "tiles":
        return r.size // tiles.TILE_BYTES[fmt]
    if k == "lz1":
        return len(lz_stage2(rom, r)) // tiles.TILE_BYTES[r.opts.get("fmt", "2")]
    stream = lz_stage2(rom, r) if k == "lz2" else rom[r.off:r.off + r.size]
    return maskhist.count_groups(stream) * 8 // tiles.TILE_BYTES[fmt]


def write_asset(rom, r, path):
    d = decode(rom, r)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    tmp = "%s.%d.tmp" % (path, os.getpid())
    if d[0] == "png":
        _, fmt, data, cols = d
        tb = tiles.TILE_BYTES[fmt]
        if len(data) % tb:
            raise ValueError("%s: %d bytes is not a whole number of %s tiles" % (r.name, len(data), fmt))
        tiles.write_png(tmp, fmt, data, cols, None, r.opts.get("block", "1"))
    elif d[0] == "bits":
        bitmap.to_png(tmp, d[1], int(r.opts["width"]), int(r.opts.get("rows", "120")))
    elif d[0] == "text":
        with open(tmp, "w", encoding="utf-8", newline="\n") as f:
            f.write(d[1])
    else:
        with open(tmp, "wb") as f:
            f.write(d[1])
    os.replace(tmp, path)


def encode(rom, r, path):
    """Asset file -> the bytes of the ROM range (for lz2: the decompressed LZ blob)."""
    k = r.kind
    if k == "tiles":
        return tiles.read_png(path, r.opts.get("fmt", "4"), tile_count(rom, r), r.opts.get("block", "1"))
    if k == "lz1":
        return tiles.read_png(path, r.opts.get("fmt", "2"), tile_count(rom, r), r.opts.get("block", "1"))
    if k == "pal":
        return palette.from_text(open(path, encoding="utf-8").read())
    if k in ("mh", "lz2"):
        fmt = r.opts.get("fmt", "4")
        if fmt == "bin":
            data = open(path, "rb").read()
        else:
            data = tiles.read_png(path, fmt, tile_count(rom, r), r.opts.get("block", "1"))
        return maskhist.pack(data)
    if k == "frames":
        return frames.from_text(open(path, encoding="utf-8").read(), r)
    if k == "bin":
        return open(path, "rb").read()
    if k == "bits":
        return bitmap.from_png(path, r.size, int(r.opts["width"]), int(r.opts.get("rows", "120")))
    raise ValueError("unknown kind %s" % k)


def expected(rom, r):
    return lz_stage2(rom, r) if r.kind in ("lz1", "lz2") else rom[r.off:r.off + r.size]


# ----------------------------------------------------------------------------- commands

def opt(argv, name, default=None):
    if name in argv:
        return argv[argv.index(name) + 1]
    return default


def build_dir(argv):
    d = opt(argv, "--build-dir") or opt(argv, "--out")
    if d is None:
        d = os.path.join(ROOT, "build", "gfx")
    if not os.path.isabs(d):
        d = os.path.join(ROOT, d)
    return os.path.join(d, "assets", "gfx")


def read_rom():
    return open(ROM, "rb").read()


def selected(argv):
    only = opt(argv, "--only")
    rs = load_ranges()
    if only:
        rs = [r for r in rs if r.name.startswith(only)]
    return rs


def cmd_extract(argv):
    rom = read_rom()
    force = "--force" in argv
    n = skipped = 0
    for r in selected(argv):
        path = r.asset_path()
        if os.path.exists(path) and not force:
            skipped += 1
            continue
        write_asset(rom, r, path)
        n += 1
    print("extracted %d asset(s) to assets/gfx (%d already present%s)" % (
        n, skipped, "" if force or not skipped else "; --force overwrites"))
    return 0


def cmd_build(argv):
    bdir = build_dir(argv)
    rom = None
    bad = 0
    for r in selected(argv):
        src = r.asset_path()
        dst = r.built_path(bdir)
        if not os.path.exists(src):
            if rom is None:
                rom = read_rom()
            write_asset(rom, r, src)
        if os.path.exists(dst) and os.path.getmtime(dst) >= os.path.getmtime(src):
            continue
        if rom is None:
            rom = read_rom()
        try:
            data = encode(rom, r, src)
        except Exception as e:                      # report and go on: build.py falls back
            sys.stderr.write("gfx: %s: %s\n" % (r.name, e))
            bad += 1
            continue
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        tmp = "%s.%d.tmp" % (dst, os.getpid())
        with open(tmp, "wb") as f:
            f.write(data)
        os.replace(tmp, dst)
    return 1 if bad else 0


def cmd_verify(argv):
    import tempfile
    rom = read_rom()
    bdir = build_dir(argv)
    stats = {}
    fails = []
    tmpdir = tempfile.mkdtemp(prefix="gfxverify")
    try:
        for i, r in enumerate(selected(argv)):
            want = expected(rom, r)
            tmp = os.path.join(tmpdir, "a%d%s" % (i, r.asset_ext()))
            st = stats.setdefault(r.kind, [0, 0, 0, 0])       # ranges, bytes, ok, built ok
            st[0] += 1
            st[1] += r.size
            try:
                write_asset(rom, r, tmp)
                got = encode(rom, r, tmp)
            except Exception as e:
                got = None
                fails.append("%s %s: %s" % (fa(r.start), r.name, e))
            finally:
                if os.path.exists(tmp):
                    os.remove(tmp)
            if got == want:
                st[2] += 1
            elif got is not None:
                first = next((j for j in range(min(len(got), len(want))) if got[j] != want[j]), min(len(got), len(want)))
                fails.append("%s %s: round trip differs at +$%X (%d vs %d bytes)" % (
                    fa(r.start), r.name, first, len(got), len(want)))
            bp = r.built_path(bdir)
            if os.path.exists(bp):
                if open(bp, "rb").read() == want:
                    st[3] += 1
                else:
                    fails.append("%s %s: built file differs from the ROM" % (fa(r.start), r.name))
    finally:
        try:
            os.rmdir(tmpdir)
        except OSError:
            pass
    total_r = total_b = 0
    for kind in sorted(stats):
        n, b, ok, built = stats[kind]
        total_r += n
        total_b += b
        print("%-7s %4d range(s) %8d bytes  round trip %s (%d/%d)  built files matching: %d" % (
            kind, n, b, "MATCH" if ok == n else "MISMATCH", ok, n, built))
    print("total   %4d range(s) %8d bytes" % (total_r, total_b))
    for f in fails:
        print("MISMATCH " + f)
    return 1 if fails else 0


def cmd_manifest(argv):
    lines = [
        "# db/assets/gfx.txt -- ROM ranges rebuilt by the graphics codec (tools/formats/gfx/).",
        "# Written by `python tools/formats/gfx/cli.py manifest` from tools/formats/gfx/ranges.txt.",
        "# Formats: docs/formats/graphics.md.  Source: assets/gfx/ (gitignored), written by",
        "# `python tools/formats/gfx/cli.py extract`; the build step extracts what is missing.",
        "!build {python} tools/formats/gfx/cli.py build --build-dir {build}",
        "# start    length    path of the built binary",
    ]
    for r in sorted((r for r in load_ranges() if r.claims), key=lambda r: r.off):
        extra = ""
        if "label" in r.opts:
            extra += "  label=" + r.opts["label"]
        lines.append("%s    +$%-5X  {build}/assets/gfx/%s.bin%s" % (fa(r.start), r.size, r.name, extra))
    with open(MANIFEST, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    print("wrote %s (%d ranges)" % (os.path.relpath(MANIFEST, ROOT), len(lines) - 6))
    return 0


def cmd_list(argv):
    tot = {}
    for r in sorted(load_ranges(), key=lambda r: r.off):
        print("%s-%s %6d %-6s %s %s" % (fa(r.start), "%04X" % (r.end & 0xFFFF), r.size, r.kind, r.name,
                                       " ".join("%s=%s" % kv for kv in sorted(r.opts.items()))))
        if r.claims:
            tot[r.kind] = tot.get(r.kind, 0) + r.size
    for k in sorted(tot):
        print("# %-7s %8d bytes" % (k, tot[k]))
    print("# claimed %8d bytes" % sum(tot.values()))
    return 0


def cmd_picture(argv):
    import dct
    out = argv[0] if argv and not argv[0].startswith("--") else os.path.join(ASSETS, "title", "picture_preview.png")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    info = dct.decode_to_png(read_rom(), out, int(opt(argv, "--gain", "1")))
    print(info)
    return 0


def cmd_labels(_argv):
    sys.path.insert(0, os.path.dirname(HERE))
    import codeclabels
    return codeclabels.cli_labels("gfx")


def main(argv):
    cmds = {"extract": cmd_extract, "build": cmd_build, "verify": cmd_verify, "manifest": cmd_manifest,
            "list": cmd_list, "picture": cmd_picture, "labels": cmd_labels}
    if len(argv) < 2 or argv[1] not in cmds:
        sys.stderr.write(__doc__)
        return 2
    return cmds[argv[1]](argv[2:])


if __name__ == "__main__":
    sys.exit(main(sys.argv))
