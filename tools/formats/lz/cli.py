"""Secret of Mana LZ blobs: extract, rebuild, verify.

    python tools/formats/lz/cli.py extract                      ROM -> assets/lz/<name>.bin
    python tools/formats/lz/cli.py build  [--build-dir build/x] assets/lz/*.bin -> <build>/assets/lz/<name>.lz
                                                                (<build>/assets/gfx/packed/<name>.bin wins when present)
    python tools/formats/lz/cli.py verify [--build-dir build/x] MATCH/MISMATCH per blob
    python tools/formats/lz/cli.py manifest                     rewrite db/assets/lz.txt
    python tools/formats/lz/cli.py compress IN OUT --parser greedy|lazy [--type N]
    python tools/formats/lz/cli.py decompress IN OUT [--offset HEX]

The blob list is tools/formats/lz/blobs.txt. `build` is quiet on success and writes only
under the build directory, so several builds can run at once. `verify` does the round trip
from the ROM (decompress, recompress, compare) and, when the build directory holds built
blobs, compares those files with the ROM too. Exit status 1 if anything mismatches.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, HERE)
import somlz  # noqa: E402

ROM = os.path.join(ROOT, "baserom.sfc")
ASSETS = os.path.join(os.environ.get("SOM_ASSETS") or os.path.join(ROOT, "assets"), "lz")
MANIFEST = os.path.join(ROOT, "db", "assets", "lz.txt")
# Manifest labels by blob name (the manifest is generated, so the names live here). The SetupGfx_EntryNN
# names use the lowest D0:BC52 entry index that loads the blob.
LABELS = {
    "boot_program": "BootProgram_Lz",
    "boot_data": "BootData_Lz",
    "lz_C7C1C0": "TitleFont_Lz",
    "lz_DCE800": "TitleLogo_Lz",
    "lz_DCF240": "TitleFoliage_Lz",
    "lz_DAE598": "SetupGfx_Entry00",
    "lz_DAC294": "SetupGfx_Entry01",
    "lz_DACEF6": "SetupGfx_Entry02",
    "lz_DAB63A": "SetupGfx_Entry03",
    "lz_DABC9C": "SetupGfx_Entry04",
    "lz_DBD1FA": "SetupGfx_Entry05",
    "lz_DB9B69": "SetupGfx_Entry06",
    "lz_DB8E86": "SetupGfx_Entry07",
    "lz_DBA467": "SetupGfx_Entry09",
    "lz_DBA683": "SetupGfx_Entry10",
    "lz_DADA27": "SetupGfx_Entry11",
    "lz_DBBC2C": "SetupGfx_Entry20",
    "lz_DBC64A": "SetupGfx_Entry23",
    "lz_DB0000": "SetupGfx_Entry26",
    "lz_DBADA1": "SetupGfx_Entry28",
    "lz_DBB31C": "SetupGfx_Entry29",
    "lz_D877E0": "SetupGfx_Entry36",
}


class Blob:
    def __init__(self, addr, name, parser, dest, note):
        self.addr, self.name, self.parser, self.dest, self.note = addr, name, parser, dest, note
        self.offset = ((addr >> 16) & 0x3F) << 16 | (addr & 0xFFFF)
        self.lazy = parser == "lazy"


def load_blobs():
    blobs = []
    for raw in open(os.path.join(HERE, "blobs.txt"), encoding="utf-8"):
        line = raw.split("#")[0].strip()
        if not line:
            continue
        f = line.split(None, 4)
        if f[2] not in ("greedy", "lazy"):
            raise ValueError("blobs.txt: parser must be greedy or lazy: " + line)
        blobs.append(Blob(int(f[0].replace(":", ""), 16), f[1], f[2], f[3], f[4] if len(f) > 4 else ""))
    return blobs


def opt(argv, name, default=None):
    if name in argv:
        return argv[argv.index(name) + 1]
    return default


def build_root(argv):
    d = opt(argv, "--build-dir") or opt(argv, "--out")
    if d is None:
        d = os.path.join(ROOT, "build", "lz")
    if not os.path.isabs(d):
        d = os.path.join(ROOT, d)
    return d


def build_dir(argv):
    return os.path.join(build_root(argv), "assets", "lz")


def source_path(root, b):
    """Content to compress for blob b. The graphics codec (tools/formats/gfx/, which runs
    earlier in the build: manifests are processed in file-name order) writes the first-stage
    content of the graphics blobs to <build>/assets/gfx/packed/<name>.bin; when that file
    exists it wins over assets/lz/<name>.bin, so an edited picture reaches the ROM."""
    gfx = os.path.join(root, "assets", "gfx", "packed", b.name + ".bin")
    if os.path.exists(gfx):
        return gfx
    return os.path.join(ASSETS, b.name + ".bin")


def ignored_edits(root, blobs):
    """Edited files under assets/lz/ that the build would not use: blobs whose content comes from a
    picture of the graphics codec, and the boot program, which tools/build.py compresses from the
    assembled code. -> [text]"""
    if not os.path.exists(ROM):
        return []
    rom = read_rom()
    out = []
    for b in blobs:
        own = os.path.join(ASSETS, b.name + ".bin")
        used = source_path(root, b)
        if (used == own and b.name != "boot_program") or not os.path.exists(own):
            continue
        with open(own, "rb") as f:
            if f.read() == somlz.decompress(rom, b.offset)[0]:
                continue
        out.append("lz/%s.bin is edited, but its bytes are built from %s: make the edit there and put "
                   "this file back (python tools/assettree.py reextract lz/%s.bin)" % (
                       b.name, "db/ (the boot program is assembled)" if used == own else
                       "the picture gfx/packed/%s.png" % b.name, b.name))
    return out


def read_rom():
    return open(ROM, "rb").read()


def cmd_extract(argv):
    rom = read_rom()
    os.makedirs(ASSETS, exist_ok=True)
    for b in load_blobs():
        data, used, t = somlz.decompress(rom, b.offset)
        with open(os.path.join(ASSETS, b.name + ".bin"), "wb") as f:
            f.write(data)
        print("%06X %-13s type %d  %5d -> %5d bytes" % (b.addr, b.name, t, used, len(data)))
    return 0


def cmd_build(argv):
    out = build_dir(argv)
    os.makedirs(out, exist_ok=True)
    blobs = load_blobs()
    # Fresh checkout: assets/lz/ is gitignored, so fill in whatever is missing from the ROM.
    # Files that are already there are never overwritten (they may have been edited).
    missing = [b for b in blobs if not os.path.exists(os.path.join(ASSETS, b.name + ".bin"))]
    if missing:
        if not os.path.exists(ROM):
            sys.stderr.write("lz build: %d file(s) missing under assets/lz/ and no ROM at %s to "
                             "extract them from\n" % (len(missing), os.path.relpath(ROM, ROOT)))
            return 1
        rom = read_rom()
        os.makedirs(ASSETS, exist_ok=True)
        for b in missing:
            data, used, t = somlz.decompress(rom, b.offset)
            with open(os.path.join(ASSETS, b.name + ".bin"), "wb") as f:
                f.write(data)
    root = build_root(argv)
    if os.environ.get("SOM_MOD") == "1":
        lost = ignored_edits(root, blobs)
        if lost:
            sys.stderr.write("lz build: %s\n" % "; ".join(lost))
            return 1
    for b in blobs:
        with open(source_path(root, b), "rb") as f:
            data = f.read()
        dst = os.path.join(out, b.name + ".lz")
        tmp = "%s.tmp%d" % (dst, os.getpid())
        with open(tmp, "wb") as f:
            f.write(somlz.compress(data, b.lazy))
        os.replace(tmp, dst)
    return 0


def cmd_verify(argv):
    rom = read_rom()
    out = build_dir(argv)
    bad = 0
    blobs = load_blobs()
    for b in blobs:
        data, used, t = somlz.decompress(rom, b.offset)
        orig = rom[b.offset:b.offset + used]
        mine = somlz.compress(data, b.lazy)
        status = "MATCH" if mine == orig else "MISMATCH"
        detail = ""
        if mine != orig:
            n = next((i for i in range(min(len(mine), len(orig))) if mine[i] != orig[i]), min(len(mine), len(orig)))
            detail = "  first difference at +$%X (rebuilt %d bytes)" % (n, len(mine))
            bad += 1
        built = os.path.join(out, b.name + ".lz")
        if os.path.exists(built):
            with open(built, "rb") as f:
                same = f.read() == orig
            detail += "  built file %s" % ("MATCH" if same else "MISMATCH")
            if not same and status == "MATCH":
                bad += 1
                status = "MISMATCH"
        print("%s  %02X:%04X %-13s type %d %-6s %5d -> %5d%s" % (
            status, b.addr >> 16, b.addr & 0xFFFF, b.name, t, b.parser, used, len(data), detail))
    print("%d of %d blobs rebuilt exactly" % (len(blobs) - bad, len(blobs)))
    return 1 if bad else 0


def cmd_manifest(argv):
    rom = read_rom()
    lines = ["# LZ blobs (routine C1:4C30) that tools/formats/lz rebuilds bit-exactly.",
             "# Written by `python tools/formats/lz/cli.py manifest` from tools/formats/lz/blobs.txt.",
             "# Format: docs/database.md, \"Asset manifests\". The build step compresses assets/lz/*.bin",
             "# (gitignored) and extracts any of those files that are missing from the ROM first.",
             "!build {python} tools/formats/lz/cli.py build --build-dir {build}",
             "# start    end(exclusive)  path of the built binary"]
    for b in sorted(load_blobs(), key=lambda b: b.addr):
        data, used, t = somlz.decompress(rom, b.offset)
        if somlz.compress(data, b.lazy) != rom[b.offset:b.offset + used]:
            continue                                  # not reproducible: stays a raw ROM slice
        end = b.addr + used
        label = "  label=" + LABELS[b.name] if b.name in LABELS else ""
        lines.append("%02X:%04X    %02X:%04X         {build}/assets/lz/%s.lz%s" % (
            b.addr >> 16, b.addr & 0xFFFF, end >> 16, end & 0xFFFF, b.name, label))
    os.makedirs(os.path.dirname(MANIFEST), exist_ok=True)
    with open(MANIFEST, "w", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    print("wrote %s (%d ranges)" % (os.path.relpath(MANIFEST, ROOT), len(lines) - 6))
    return 0


def cmd_compress(argv):
    src, dst = argv[0], argv[1]
    parser = opt(argv, "--parser", "greedy")
    if parser not in ("greedy", "lazy"):
        sys.stderr.write("--parser must be greedy or lazy\n")
        return 2
    t = opt(argv, "--type")
    with open(src, "rb") as f:
        data = f.read()
    with open(dst, "wb") as f:
        f.write(somlz.compress(data, parser == "lazy", None if t is None else int(t)))
    return 0


def cmd_decompress(argv):
    src, dst = argv[0], argv[1]
    with open(src, "rb") as f:
        buf = f.read()
    data, used, t = somlz.decompress(buf, int(opt(argv, "--offset", "0"), 16))
    with open(dst, "wb") as f:
        f.write(data)
    print("type %d, %d -> %d bytes" % (t, used, len(data)))
    return 0


COMMANDS = {"extract": cmd_extract, "build": cmd_build, "verify": cmd_verify, "manifest": cmd_manifest,
            "compress": cmd_compress, "decompress": cmd_decompress}

if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] not in COMMANDS:
        sys.stderr.write(__doc__)
        sys.exit(2)
    sys.exit(COMMANDS[sys.argv[1]](sys.argv[2:]))
