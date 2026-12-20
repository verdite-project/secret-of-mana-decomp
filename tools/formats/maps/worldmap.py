"""The world map (the Mode 7 overworld): 512 rows of 512 tile numbers, run-length packed.

ROM layout (routine C0:99F3, unpacker C0:9A60 which runs from RAM at $0B00):

    C6:7FC0  512 bits, bit n of byte n/8 (LSB first): row n starts in bank C7 instead of C6
    C6:8000  512 words: address of each row
    C6:8400  the rows, one continuous stream that runs on into bank C7 (a row may straddle
             the bank boundary: the unpacker reads with `lda abs,y`, which carries into the
             bank byte)

One row unpacks to 512 bytes:

    $00-$BF     one tile
    $C0-$FF v   tile v repeated (byte & $3F) + 1 times

The original packer wrote a run token for 3 or more equal tiles (64 at most per token) and
single tiles otherwise, and gave a row that equals an earlier row the earlier row's address.
`encode_row` does the same, which reproduces the ROM exactly.

Editable form: assets/maps/world/tilemap.txt, 512 lines of 512 hex tile numbers.
"""
import os

from common import off

BANKBITS = 0xC67FC0
POINTERS = 0xC68000
DATA = 0xC68400
DATA_END = 0xC75000
NROWS = 512
WIDTH = 512

RANGES = [
    (0xC67FC0, 0xC68000, "world_row_banks.bin", "WorldMap_RowBanks",
     "512 bits: row starts in bank C7 (C0:99F3)"),
    (0xC68000, 0xC68400, "world_row_pointers.bin", "WorldMap_RowPointers",
     "512 words (C0:99F3)"),
    (0xC68400, 0xC70000, "world_rows_C6.bin", "WorldMap_Rows",
     "run-length packed rows of 512 tiles (C0:9A60)"),
    (0xC70000, 0xC75000, "world_rows_C7.bin", "WorldMap_Rows_C7", "rows, continued"),
]


def decode_row(src, pos):
    """-> (list of WIDTH tiles, offset after the row)."""
    out = []
    while len(out) < WIDTH:
        b = src[pos]
        if b < 0xC0:
            out.append(b)
            pos += 1
        else:
            out += [src[pos + 1]] * ((b & 0x3F) + 1)
            pos += 2
    if len(out) != WIDTH:
        raise ValueError("row unpacks to %d tiles" % len(out))
    return out, pos


def encode_row(row):
    out = bytearray()
    i = 0
    while i < len(row):
        j = i
        while j < len(row) and row[j] == row[i] and j - i < 64:
            j += 1
        if j - i >= 3 or row[i] >= 0xC0:
            out += bytes((0xC0 | (j - i - 1), row[i]))
        else:
            out += bytes(row[i:j])
        i = j
    return bytes(out)


def row_offset(rom, n):
    p = rom[off(POINTERS) + 2 * n] | rom[off(POINTERS) + 2 * n + 1] << 8
    bank = 0xC6 | (rom[off(BANKBITS) + (n >> 3)] >> (n & 7) & 1)
    return off(bank << 16 | p)


def extract(rom, outdir):
    os.makedirs(os.path.join(outdir, "world"), exist_ok=True)
    os.makedirs(os.path.join(outdir, "raw"), exist_ok=True)
    lines = []
    end = off(DATA)
    distinct = set()
    for n in range(NROWS):
        o = row_offset(rom, n)
        row, e = decode_row(rom, o)
        end = max(end, e)
        distinct.add(o)
        lines.append(" ".join("%02X" % v for v in row))
    with open(os.path.join(outdir, "world", "tilemap.txt"), "w", encoding="utf-8",
              newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    with open(os.path.join(outdir, "raw", "world_tail.bin"), "wb") as f:
        f.write(rom[end:off(DATA_END - 1) + 1])
    return {"rows": NROWS, "distinct": len(distinct), "bytes": end - off(DATA),
            "tail": off(DATA_END - 1) + 1 - end}


def build(srcdir):
    """-> {file name: bytes} for RANGES."""
    with open(os.path.join(srcdir, "world", "tilemap.txt"), encoding="utf-8") as f:
        lines = [ln for ln in f.read().split("\n") if ln.strip()]
    if len(lines) != NROWS:
        raise ValueError("world/tilemap.txt: %d rows, must be %d" % (len(lines), NROWS))
    base = off(DATA)
    blob = bytearray()
    seen = {}
    ptrs = bytearray()
    bits = bytearray(NROWS // 8)
    for n, ln in enumerate(lines):
        row = [int(x, 16) for x in ln.split()]
        if len(row) != WIDTH or any(not 0 <= v <= 0xFF for v in row):
            raise ValueError("world/tilemap.txt row %d: must hold %d tile numbers 00-FF"
                             % (n, WIDTH))
        key = bytes(row)
        if key not in seen:
            seen[key] = base + len(blob)
            blob += encode_row(row)
        o = seen[key]
        ptrs += (o & 0xFFFF).to_bytes(2, "little")
        if o >> 16 == 7:
            bits[n >> 3] |= 1 << (n & 7)
        elif o >> 16 != 6:
            raise ValueError("world map row %d does not start in bank C6 or C7" % n)
    with open(os.path.join(srcdir, "raw", "world_tail.bin"), "rb") as f:
        tail = f.read()
    room = off(DATA_END - 1) + 1 - base
    if len(blob) > room:
        raise ValueError("world map rows: %d bytes, room for %d" % (len(blob), room))
    free = room - len(blob)
    if free >= len(tail):
        blob += b"\xFF" * (free - len(tail)) + tail
    else:
        blob += tail[len(tail) - free:]
    split = 0x70000 - base
    return {"world_row_banks.bin": bytes(bits), "world_row_pointers.bin": bytes(ptrs),
            "world_rows_C6.bin": bytes(blob[:split]), "world_rows_C7.bin": bytes(blob[split:])}
