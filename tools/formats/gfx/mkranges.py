"""Print the table-driven part of ranges.txt (sprite tile pools, packed streams).

    python tools/formats/gfx/mkranges.py > section.txt

The output is the two "(mkranges.py)" sections of ranges.txt as they stand, labels included
(regenerate and diff to check: no difference).

Sprite tile pools: the sprite-set table at D0:0000 (256 records of 16 bytes, read by
C1:DFD3) gives every set a tile base (bank D5 + bits 10-12 of the first word, address =
low 10 bits * 64).  A pool is cut at every base, so each sheet starts where some set
starts.  The pool extents themselves (POOLS) were fixed by hand from the padding and the
neighbouring data; see docs/formats/graphics.md.

Packed streams: the 8-byte entries at D0:BC52 (indices 0-44) and the twelve $400-byte
streams listed at D0:BB0C.  Stream ends are found by unpacking.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, "..", "lz"))
import maskhist  # noqa: E402
import somlz     # noqa: E402

rom = open(os.path.join(ROOT, "baserom.sfc"), "rb").read()


def off(a):
    return ((a >> 16) & 0x3F) << 16 | (a & 0xFFFF)


def fa(a):
    return "%02X:%04X" % (a >> 16, a & 0xFFFF)


POOLS = [  # (start, end) of 4bpp tile pools that sprite sets point into
    (0xD50000, 0xD60000), (0xD60000, 0xD70000), (0xD70000, 0xD80000),
    (0xD80000, 0xD87600), (0xD88000, 0xD8FB80),
    (0xD90000, 0xD97DA0), (0xD98000, 0xD9FBA0),
    (0xDA0000, 0xDA0D60),
    (0xDC0000, 0xDC0140), (0xDC01C0, 0xDC0540), (0xDC0900, 0xDC3120), (0xDC3580, 0xDC7CC0),
]


def sprite_sets():
    sets = {}
    base = off(0xD00000)
    for i in range(256):
        rec = rom[base + i * 16:base + i * 16 + 16]
        w0 = rec[0] | rec[1] << 8
        if rec[2] == 0xFF and rec[3] == 0xFF:
            continue
        addr = (0xD5 + ((rec[1] >> 2) & 7)) << 16 | (w0 & 0x3FF) << 6
        sets.setdefault(addr, []).append(i)
    return sets


# Labels (datanames, PR #47): a pool is named after the lowest object type whose type record
# (Ai_TypeTable D0:0000 +0) starts its tiles there, a packed stream after the lowest D0:BC52
# entry that loads it, a D0:BB0C stream after its list index.  The LZ blobs (lz2 lines) get
# their label from the lz codec (tools/formats/lz/cli.py LABELS), so none here.  LABELS
# overrides the rule for one range start, should a name ever need to differ.
LABELS = {}


def pool_label(a, sets):
    t = min(sets[a])
    return LABELS.get(a, "Gfx_ObjTiles_%s" % MONSTERS.get(t, "Type%02X" % t))


# codecnames: a pool whose lowest type is a monster type with a unique name is named after the
# monster (`Gfx_ObjTiles_Type2E` -> `Gfx_ObjTiles_ShadowX1`); the names come from the ROM's
# string table (tables/names.py type_label_names), the other types keep their number
sys.path.insert(0, os.path.join(HERE, ".."))
from tables.names import type_label_names  # noqa: E402
MONSTERS = type_label_names(rom)


def stream_label(a, ids=None, lst=None):
    if a in LABELS:
        return LABELS[a]
    return "SetupGfx_Entry%02d" % min(ids) if ids is not None else "SetupGfx_Block%02d" % lst


def sprite_lines():
    sets = sprite_sets()
    out = []
    for start, end in POOLS:
        cuts = sorted({start, end} | {a for a in sets if start < a < end})
        for a, b in zip(cuts, cuts[1:]):
            ids = ",".join("%02X" % i for i in sets.get(a, []))
            label = " label=" + pool_label(a, sets) if sets.get(a) else ""
            out.append("%s %s tiles sprites/%06X%s fmt=4%s" % (fa(a), "%06X" % b if b & 0xFFFF else "+$%X" % (b - a), a,
                                                                 label, " sets=" + ids if ids else ""))
    return out


LZ_ENTRIES = (0, 1, 2, 3, 4, 5, 6, 7, 9, 10, 18, 20, 23, 26, 28, 29, 36)
SPECIAL = {24: "bin", 25: "bin", 26: "m7"}


def stream_lines():
    out = []
    seen = {}
    tab = off(0xD0BC52)
    entries = []
    for i in range(45):
        e = rom[tab + i * 8:tab + i * 8 + 8]
        size = e[6] | e[7] << 8
        if size:
            entries.append((i, e[0] << 16 | e[2] | e[3] << 8, size))
    lz_src = {src for i, src, _ in entries if i in LZ_ENTRIES}
    for i, src, size in entries:
        if src in seen:
            seen[src][1].append(i)
            seen[src][2] = max(seen[src][2], size)
            continue
        seen[src] = [src in lz_src, [i], size, SPECIAL.get(i, "4")]
    # an entry that starts where another one starts is the same stream read further; an
    # entry whose stream contains a later entry's start is cut there (17 = 33 + 34)
    starts = sorted(seen)
    for src in starts:
        lz, ids, size, fmt = seen[src]
        if lz:
            _, used, _ = somlz.decompress(rom, off(src))
            out.append((src, "%s +$%X lz2 packed/lz_%06X fmt=%s entries=%s" % (
                fa(src), used, src, fmt, ",".join(map(str, ids)))))
        else:
            _, used = maskhist.unpack(rom, off(src), size)
            end = src + used
            nxt = [s for s in starts if src < s < end]
            if nxt:
                end = nxt[0]
            out.append((src, "%s +$%X mh packed/mh_%06X label=%s fmt=%s entries=%s" % (
                fa(src), end - src, src, stream_label(src, ids=ids), fmt, ",".join(map(str, ids)))))
    ptab = off(0xD0BB0C)
    for i in range(12):
        p = 0xDB0000 | rom[ptab + 2 * i] | rom[ptab + 2 * i + 1] << 8
        _, used = maskhist.unpack(rom, off(p), 0x400)
        out.append((p, "%s +$%X mh packed/mh_%06X label=%s fmt=4 list=%d" % (fa(p), used, p, stream_label(p, lst=i), i)))
    return [line for _, line in sorted(out)]


if __name__ == "__main__":
    sys.stdout.reconfigure(newline="\n")
    print("# --- sprite tile pools (mkranges.py) ---")
    print("\n".join(sprite_lines()))
    print("# --- packed streams: D0:BC52 entries and D0:BB0C list (mkranges.py) ---")
    print("\n".join(stream_lines()))
