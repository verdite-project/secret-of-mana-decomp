"""Tilesets: the 16x16 metatile definitions and tile properties of bank CB (and their overflow).

ROM layout (routines C2:A000, C2:A043, C2:A069):

    CB:0000  256 tile property records, 4 bytes each (two words)
    CB:0400  32 tilesets x 2 sets x 192 bytes: the property record number of each metatile
    CB:4000  33 three-byte pointers (file offsets; the routine ORs $C0 into the bank byte)
    CB:4080  compressed metatile definitions of the first group of tilesets; the stream runs on
             into bank CC and ends before the code at CC:0900
    C8:F000  compressed metatile definitions of the second group (added later)

A tileset holds two sets of 192 metatiles; map header byte 2 picks the tileset and says which
set each layer uses. One compressed stream (tileset.py) holds 2 x 192 x 4 tilemap words.

Editable form, under assets/maps/tilesets/:

    properties.json   the 256 property records as "wwww wwww" (hex words)
    NN.json           tileset NN: for each set, 192 lines "t0 t1 t2 t3 pp" = the four tilemap
                      words of the metatile in stream order and its property record number;
                      "tiles": null when the tileset has no metatile data (pointer = end of data)
    tail_*.bin        bytes between the end of a data area and the end of its ROM range
"""
import json
import os

import tileset as codec
from common import off

PROPS = 0xCB0000
NPROPS = 256
INDEX = 0xCB0400
NSETS = 32                 # tilesets with property index blocks
POINTERS = 0xCB4000
NPOINTERS = 33
DATA1 = 0xCB4080           # first data area, ends at CC:0900
DATA1_END = 0xCC0900
DATA2 = 0xC8F000           # second data area, ends at C9:0000
DATA2_END = 0xC90000
NWORDS = 2 * 192 * 4

RANGES = [
    (0xCB0000, 0xCC0000, "tilesets_CB.bin", "Tilesets_PropertiesAndData"),
    (0xCC0000, 0xCC0900, "tilesets_CC.bin", "Tilesets_Data_CC"),
    (0xC8F000, 0xC90000, "tilesets_C8.bin", "Tilesets_Data_C8"),
]


def lin(addr):
    return off(addr)


def pointer(rom, n):
    o = lin(POINTERS) + 3 * n
    return rom[o] | rom[o + 1] << 8 | rom[o + 2] << 16


def dump(d):
    return json.dumps(d, indent=1) + "\n"


# ------------------------------------------------------------------ extract

def extract(rom, outdir, layout):
    os.makedirs(outdir, exist_ok=True)
    rep = {"tilesets": 0, "fallback": [], "bytes": 0}
    o = lin(PROPS)
    props = ["%04X %04X" % (rom[o + 4 * i] | rom[o + 4 * i + 1] << 8,
                            rom[o + 4 * i + 2] | rom[o + 4 * i + 3] << 8) for i in range(NPROPS)]
    with open(os.path.join(outdir, "properties.json"), "w", encoding="utf-8", newline="\n") as f:
        f.write(dump({"records": props}))
    ptrs = [pointer(rom, n) for n in range(NPOINTERS)]
    areas = [(lin(DATA1), lin(DATA1_END - 1) + 1, "1"), (lin(DATA2), lin(DATA2_END - 1) + 1, "2")]
    second_first = None
    ends = {}
    for n in range(NSETS):
        o = lin(INDEX) + n * 384
        index = [rom[o:o + 192], rom[o + 192:o + 384]]
        start, nxt = ptrs[n], ptrs[n + 1]
        area = [a for a in areas if a[0] <= start < a[1]][0]
        if area[2] == "2" and second_first is None:
            second_first = n
        same_area = area[0] <= nxt < area[1]
        d = {"tileset": n}
        words = None
        if same_area and nxt > start:
            words, end = codec.decode(rom, start, NWORDS)
            if end != nxt:
                raise ValueError("tileset %d: stream ends at %06X, next starts at %06X"
                                 % (n, end, nxt))
            raw = rom[start:end]
            if codec.encode(words) != raw:
                rep["fallback"].append(n)
                d["original_stream"] = raw.hex()
            rep["tilesets"] += 1
            rep["bytes"] += end - start
            ends[area[2]] = end
        elif same_area or nxt != areas[1][0]:
            raise ValueError("tileset %d: pointers %06X, %06X" % (n, start, nxt))
        else:
            ends.setdefault(area[2], start)
        sets = []
        for s in range(2):
            lines = []
            for t in range(192):
                if words is None:
                    lines.append("%02X" % index[s][t])
                else:
                    w = words[(s * 192 + t) * 4:(s * 192 + t) * 4 + 4]
                    lines.append("%04X %04X %04X %04X %02X" % (w[0], w[1], w[2], w[3], index[s][t]))
            sets.append(lines)
        d["tiles"] = words is not None
        d["set1"], d["set2"] = sets
        with open(os.path.join(outdir, "%02d.json" % n), "w", encoding="utf-8", newline="\n") as f:
            f.write(dump(d))
    layout["tilesets_second_area_first"] = second_first
    for a0, a1, name in areas:
        tail = rom[ends[name]:a1]
        # trailing $FF is padding, not a tail worth keeping
        if name == "2":
            tail = tail.rstrip(b"\xFF")
        with open(os.path.join(outdir, "tail_%s.bin" % name), "wb") as f:
            f.write(tail)
        rep["tail_" + name] = len(tail)
    return rep


# ------------------------------------------------------------------ build

def parse_set(lines, what, tiles):
    if len(lines) != 192:
        raise ValueError("%s: %d metatiles, must be 192" % (what, len(lines)))
    words, index = [], []
    for t, line in enumerate(lines):
        f = line.split()
        if len(f) != (5 if tiles else 1):
            raise ValueError("%s metatile %02X: expected %d fields" % (what, t, 5 if tiles else 1))
        vals = [int(x, 16) for x in f]
        if tiles:
            words += vals[:4]
        index.append(vals[-1])
        if not 0 <= vals[-1] <= 255 or any(not 0 <= v <= 0xFFFF for v in vals):
            raise ValueError("%s metatile %02X: value out of range" % (what, t))
    return words, bytes(index)


def build(srcdir, layout):
    """-> {file name: bytes} for RANGES."""
    with open(os.path.join(srcdir, "properties.json"), encoding="utf-8") as f:
        props = json.load(f)["records"]
    if len(props) != NPROPS:
        raise ValueError("properties.json: %d records, must be %d" % (len(props), NPROPS))
    head = bytearray()
    for i, line in enumerate(props):
        a, b = (int(x, 16) for x in line.split())
        head += a.to_bytes(2, "little") + b.to_bytes(2, "little")
    index = bytearray()
    streams = {}
    for n in range(NSETS):
        with open(os.path.join(srcdir, "%02d.json" % n), encoding="utf-8") as f:
            d = json.load(f)
        tiles = bool(d.get("tiles"))
        w1, i1 = parse_set(d["set1"], "tileset %d set 1" % n, tiles)
        w2, i2 = parse_set(d["set2"], "tileset %d set 2" % n, tiles)
        index += i1 + i2
        if tiles:
            words = w1 + w2
            raw = None
            if "original_stream" in d:
                raw = bytes.fromhex(d["original_stream"])
                try:
                    w0, end = codec.decode(raw, 0, NWORDS)
                    if w0 != words or end != len(raw):
                        raw = None
                except (ValueError, IndexError):
                    raw = None
            streams[n] = raw if raw is not None else codec.encode(words)
    second_first = layout["tilesets_second_area_first"]
    ptrs = []
    blobs = []
    for name, start, end, members in (
            ("1", DATA1, DATA1_END, range(0, second_first)),
            ("2", DATA2, DATA2_END, range(second_first, NSETS))):
        base = lin(start)
        room = lin(end - 1) + 1 - base
        blob = bytearray()
        for n in members:
            ptrs.append(base + len(blob))
            blob += streams.get(n, b"")
        with open(os.path.join(srcdir, "tail_%s.bin" % name), "rb") as f:
            tail = f.read()
        if len(blob) > room:
            raise ValueError("tileset data area %s: %d bytes, room for %d" % (name, len(blob), room))
        if name == "2":
            ptrs.append(base + len(blob))          # end pointer of the second area
            blob += tail[:room - len(blob)]
            blob += b"\xFF" * (room - len(blob))
        else:
            free = room - len(blob)
            if free >= len(tail):
                blob += b"\xFF" * (free - len(tail)) + tail
            else:
                blob += tail[len(tail) - free:]
        blobs.append(bytes(blob))
    if len(ptrs) != NPOINTERS:
        raise AssertionError("pointer count")
    table = bytearray()
    for p in ptrs:
        table += bytes((p & 0xFF, p >> 8 & 0xFF, p >> 16 & 0xFF))
    cb = bytearray(head)
    cb += index
    cb += b"\xFF" * (lin(POINTERS) - lin(PROPS) - len(cb))
    cb += table
    cb += b"\xFF" * (lin(DATA1) - lin(PROPS) - len(cb))
    first = blobs[0]
    split = 0x10000 - len(cb)
    cb += first[:split]
    return {"tilesets_CB.bin": bytes(cb), "tilesets_CC.bin": first[split:],
            "tilesets_C8.bin": blobs[1]}
