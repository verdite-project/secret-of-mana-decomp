"""Tile-layer pieces: the pointer table at CD:0000 and the three data areas it points into.

ROM layout (routine C0:CC72):

    CD:0000  3 words: first piece number whose data starts in bank CE, in bank CF, and the
             first piece number of the bank-CC areas
    CD:0006  1,023 words: address of piece 1..$3FF inside its bank, $FFFF = no such piece
             (the routine indexes CD:0004 + 2n, so piece 0 would read the third bank word)
    CD:0804  area A: pieces 1..$2FF, one continuous stream that runs through CE into CF
    CC:0C00  area B: pieces $300..$376
    CC:F000  area C: pieces $37F..$387 (the area ends at CC:FD80, where other data starts)

Editable form, under assets/maps/pieces/:

    index.txt   one line per piece number: `NNN piece|empty|none`
                piece = NNN.json holds it; empty = no data, the table points at whatever
                comes next in the area; none = table entry $FFFF
    NNN.json    width, height, rows (hex tile numbers, `S0`..`S7` = stamp placement),
                stamps (small rectangles drawn over the piece at the placements)
    tail_*.bin  bytes between the last piece of an area and the end of the area
                (left-overs of earlier builds of the game; nothing refers to them)
"""
import json
import os

import tilecodec as tc
from common import off, word

TABLE = 0xCD0000
NPIECES = 0x400

# (name, first piece, last piece, start address, end address exclusive, [manifest ranges])
AREAS = [
    ("A", 0x001, 0x2FF, 0xCD0804, 0xCFFE00),
    ("B", 0x300, 0x376, 0xCC0C00, 0xCC93B0),
    ("C", 0x37F, 0x387, 0xCCF000, 0xCCFD80),
]
# ROM ranges rebuilt (start, end, file name, label)
RANGES = [
    (0xCD0000, 0xCE0000, "pieces_CD.bin", "MapPieces_TableAndData"),
    (0xCE0000, 0xCF0000, "pieces_CE.bin", "MapPieces_Data_CE"),
    (0xCF0000, 0xCFFE00, "pieces_CF.bin", "MapPieces_Data_CF"),
    (0xCC0C00, 0xCC93B0, "pieces_CC_low.bin", "MapPieces_Data_CC"),
    (0xCCF000, 0xCCFD80, "pieces_CC_high.bin", "MapPieces_Data_CC_Added"),
]


def linear(addr):
    return off(addr)


def piece_address(rom, n):
    """Address of piece n as the game computes it, or None."""
    ptr = word(rom, TABLE + 4 + 2 * n)
    if ptr == 0xFFFF:
        return None
    bank = 0xCD
    if n >= word(rom, TABLE):
        bank = 0xCE
    if n >= word(rom, TABLE + 2):
        bank = 0xCF
    if n >= word(rom, TABLE + 4):
        bank = 0xCC
    return bank << 16 | ptr


# ------------------------------------------------------------------ text form of a piece

def cells_to_rows(cells, width):
    rows = []
    for r in range(0, len(cells), width):
        rows.append(" ".join("S%d" % (v - tc.STAMP) if v >= tc.STAMP else "%02X" % v
                             for v in cells[r:r + width]))
    return rows


def rows_to_cells(rows, width, height, what):
    if len(rows) != height:
        raise ValueError("%s: %d rows, height says %d" % (what, len(rows), height))
    cells = []
    for r, line in enumerate(rows):
        items = line.split()
        if len(items) != width:
            raise ValueError("%s row %d: %d cells, width says %d" % (what, r, len(items), width))
        for it in items:
            if it[0] in "Ss":
                cells.append(tc.STAMP + int(it[1:]))
            else:
                cells.append(int(it, 16))
    return cells


def piece_to_json(piece, original=None):
    d = {"width": piece.width, "height": piece.height,
         "rows": cells_to_rows(piece.cells, piece.width)}
    if piece.stamps:
        d["stamps"] = [{"width": sw, "height": sh, "rows": cells_to_rows(sc, sw)}
                       for sw, sh, sc in piece.stamps]
    if original is not None:
        d["original_stream"] = original.hex()
    return d


def piece_from_json(d, what="piece"):
    w, h = d["width"], d["height"]
    stamps = [(s["width"], s["height"],
               rows_to_cells(s["rows"], s["width"], s["height"], "%s stamp %d" % (what, k)))
              for k, s in enumerate(d.get("stamps", []))]
    return tc.Piece(w, h, rows_to_cells(d["rows"], w, h, what), stamps)


def dump_json(d):
    """JSON with one row string per line."""
    return json.dumps(d, indent=1) + "\n"


def encode_json(d, what="piece"):
    """Bytes for a piece file. Uses `original_stream` while it still describes the rows."""
    piece = piece_from_json(d, what)
    if "original_stream" in d:
        raw = bytes.fromhex(d["original_stream"])
        try:
            p0, end = tc.parse_piece(raw, 0)
            same = (end == len(raw) and (p0.width, p0.height, p0.cells, p0.stamps) ==
                    (piece.width, piece.height, piece.cells, piece.stamps))
        except (ValueError, IndexError):
            same = False
        if same:
            return raw
    return tc.build_piece(piece)


# ------------------------------------------------------------------ extract

def slot_states(rom):
    """-> {n: ('piece', address) | ('empty', address) | ('none', None)} for n in 1..$3FF."""
    addr = {n: piece_address(rom, n) for n in range(1, NPIECES)}
    states = {}
    for name, first, last, start, end in AREAS:
        nxt = None
        for n in range(last, first - 1, -1):
            a = addr[n]
            if a is None:
                states[n] = ("none", None)
                continue
            # a slot with the address of the next slot (or the end of data) has no data
            states[n] = ("piece" if nxt is None or a != nxt else "empty", a)
            nxt = a
    for n in range(1, NPIECES):
        states.setdefault(n, ("none", None))
    return states


def extract(rom, outdir):
    """Write assets/maps/pieces/. Returns a report dict."""
    os.makedirs(outdir, exist_ok=True)
    states = slot_states(rom)
    rep = {"pieces": 0, "empty": 0, "none": 0, "fallback": [], "console_differs": [],
           "bytes": 0}
    # the last slot with an address in each area is "empty" by construction only if it
    # points at the end of the data; find the data end = address of the last slot
    lines = []
    for name, first, last, start, end in AREAS:
        pos = linear(start)
        for n in range(first, last + 1):
            st, a = states[n]
            if st == "none":
                continue
            if linear(a) != pos:
                # the last slots of an area point at the end of data: they are empty
                raise ValueError("piece %03X at %06X, expected %06X" % (n, a, 0xC00000 | pos))
            nxt = [states[m][1] for m in range(n + 1, last + 1) if states[m][0] != "none"]
            if not nxt:
                # final slot of the area: empty if nothing decodes there by convention
                states[n] = ("empty", a)
                continue
            if st == "empty":
                continue
            size = linear(nxt[0]) - pos
            raw = rom[pos:pos + size]
            piece, used = tc.parse_piece(raw, 0)
            if used != size:
                raise ValueError("piece %03X: %d bytes parsed, slot holds %d" % (n, used, size))
            rebuilt = tc.build_piece(piece)
            d = piece_to_json(piece, None if rebuilt == raw else raw)
            if rebuilt != raw:
                rep["fallback"].append(n)
            if tc.game_view(raw) != piece.flattened():
                rep["console_differs"].append(n)
                d["console_differs"] = True
            with open(os.path.join(outdir, "%03X.json" % n), "w", encoding="utf-8",
                      newline="\n") as f:
                f.write(dump_json(d))
            rep["pieces"] += 1
            rep["bytes"] += size
            pos += size
        tail = rom[pos:linear(end - 1) + 1]
        with open(os.path.join(outdir, "tail_%s.bin" % name), "wb") as f:
            f.write(tail)
        rep["tail_" + name] = len(tail)
    for n in range(1, NPIECES):
        st = states[n][0]
        lines.append("%03X %s" % (n, st))
        if st != "piece":
            rep[st] += 1
    with open(os.path.join(outdir, "index.txt"), "w", encoding="utf-8", newline="\n") as f:
        f.write("# piece number, state: piece (NNN.json) | empty (no data) | none ($FFFF)\n")
        f.write("\n".join(lines) + "\n")
    return rep


# ------------------------------------------------------------------ build

def read_index(srcdir):
    states = {}
    with open(os.path.join(srcdir, "index.txt"), encoding="utf-8") as f:
        for line in f:
            line = line.split("#")[0].split()
            if line:
                states[int(line[0], 16)] = line[1]
    return states


def build(srcdir, check_console=True):
    """-> {file name: bytes} for RANGES."""
    states = read_index(srcdir)
    table = [0xFFFF] * NPIECES
    image = {}          # linear offset -> bytes of an area
    bank_first = {}
    for name, first, last, start, end in AREAS:
        pos = linear(start)
        limit = linear(end - 1) + 1
        blob = bytearray()
        for n in range(first, last + 1):
            st = states.get(n, "none")
            if st == "none":
                continue
            here = pos + len(blob)
            table[n] = here & 0xFFFF
            bank_first.setdefault((name, here >> 16), n)
            if st == "empty":
                continue
            path = os.path.join(srcdir, "%03X.json" % n)
            with open(path, encoding="utf-8") as f:
                d = json.load(f)
            data = encode_json(d, "piece %03X" % n)
            if check_console and not d.get("console_differs"):
                piece = piece_from_json(d)
                if tc.game_view(data) != piece.flattened():
                    raise ValueError(
                        "piece %03X: the console would not decode this the way it is drawn "
                        "(a stamp taller than the piece is wide, or a very narrow piece); "
                        "set \"console_differs\": true to build it anyway" % n)
            blob += data
        with open(os.path.join(srcdir, "tail_%s.bin" % name), "rb") as f:
            tail = f.read()
        room = limit - pos
        if len(blob) > room:
            raise ValueError("piece area %s: %d bytes, room for %d" % (name, len(blob), room))
        # the tail is what was left behind the data; it shrinks or is padded with $FF
        free = room - len(blob)
        if free >= len(tail):
            blob += b"\xFF" * (free - len(tail)) + tail
        else:
            blob += tail[len(tail) - free:]
        image[pos] = bytes(blob)
    # table: bank words, then the addresses
    words = [bank_first.get(("A", 0x0E), AREAS[1][1]), bank_first.get(("A", 0x0F), AREAS[1][1]),
             AREAS[1][1]]
    head = bytearray()
    for wv in words[:2]:
        head += wv.to_bytes(2, "little")
    table[0] = words[2]
    for n in range(NPIECES):
        head += table[n].to_bytes(2, "little")
    a_start = linear(AREAS[0][3])
    if len(head) != a_start - linear(TABLE):
        raise AssertionError("table size")
    full = {linear(TABLE): bytes(head)}
    full.update(image)
    out = {}
    for start, end, fname, label in RANGES:
        s, e = linear(start), linear(end - 1) + 1
        buf = bytearray()
        for base in sorted(full):
            blob = full[base]
            lo, hi = max(s, base), min(e, base + len(blob))
            if lo < hi:
                if lo != s + len(buf):
                    raise AssertionError("gap in %s" % fname)
                buf += blob[lo - base:hi - base]
        if len(buf) != e - s:
            raise AssertionError("%s: %d bytes, range is %d" % (fname, len(buf), e - s))
        out[fname] = bytes(buf)
    return out
