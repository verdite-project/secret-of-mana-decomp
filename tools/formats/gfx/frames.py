"""Sprite frame tables (banks D2 and D3) <-> text.

A range of kind `frames` is a table of 16-bit pointers followed by the frame records the
pointers address (same bank).  Option `table=$len` gives the size of the pointer table in
bytes.  The records are read by C0:F645; the tiles they name are streamed to VRAM by the
routines at C1:95BC.

Record:

    +0  flags: low nibble = number of 16x16 pieces n (0 means 1), $40 = first box present,
        $20 = second box present, $10 = boxes are 3 bytes instead of 2, $80 = unknown
    +1  tile words until 4*n tiles are listed (four 8x8 tiles per piece):
          0iii iiii iiii 0000   one tile, number i (address = set base + i * 32)
          11ii iiii iiii cccc   c+1 consecutive tiles starting at i
          10ii iiii iiii cccc   tile i, c+1 times
    ..  n piece words: low byte = y (7 bits, signed) | $80 "alt" flag (adds $10 to the OAM
        attribute byte in some object states), high byte = x (7 bits, signed) | $80
        horizontal-flip flag
    ..  boxes, 2 or 3 bytes each (kept as hex)

Text form, one record per `frame` block:

    pointers
      F0A7A F0A85 none ...            the pointer table, in order (`none` = $FFFF,
                                      `$1234` = a value that is not a record)
    frame F0A7A flags=42
      tiles 1F8 +4@200 *2@000         single / consecutive run / repeat
      piece -8 -16                    x y [hflip] [alt]
      box 02B1
    raw 0102...                       bytes no pointer leads to, kept as they are
    frame F0EEF flags=02 overlap=2    starts 2 bytes before the end of the record above

Option `chain=$ADDR` (data5) adds records that no pointer reaches: records laid back to back
from ADDR, as long as they fit in the range (the D2 records at D2:7D38).

Labels are only names: on the way back records are laid out in the order written and the
pointer table is filled with the addresses that result, so records can be added, removed
or resized.
"""


def _parse(rom, p):
    """Parse one record at file offset p -> (flags, tile tokens, piece words, boxes, length)."""
    s = p
    flags = rom[p]
    p += 1
    n = (flags & 15) or 1
    toks = []
    cnt = 0
    while cnt < 4 * n:
        w = rom[p] | rom[p + 1] << 8
        p += 2
        if w & 0x8000:
            c = (w & 15) + 1
            toks.append("%s%d@%03X" % ("+" if w & 0x4000 else "*", c, (w >> 4) & 0x3FF))
            cnt += c
        elif w & 0x400F:
            toks.append("w%04X" % w)
            cnt += 1
        else:
            toks.append("%03X" % (w >> 4))
            cnt += 1
    pieces = []
    for _ in range(n):
        pieces.append(rom[p] | rom[p + 1] << 8)
        p += 2
    boxes = []
    blen = 3 if flags & 0x10 else 2
    for bit in (0x40, 0x20):
        if flags & bit:
            boxes.append(bytes(rom[p:p + blen]))
            p += blen
    return flags, toks, pieces, boxes, p - s


def _s7(v):
    v &= 0x7F
    return v - 0x80 if v & 0x40 else v


def to_text(rom, r):
    tlen = int(r.opts["table"].replace("$", ""), 16)
    base = r.off
    bank_off = base & ~0xFFFF
    first = r.start & 0xFFFF
    end = (r.end - 1 & 0xFFFF) + 1
    ptrs = [rom[base + i] | rom[base + i + 1] << 8 for i in range(0, tlen, 2)]
    starts = {p for p in ptrs if first + tlen <= p < end}
    if "chain" in r.opts:
        # records no pointer reaches, laid back to back from this address (data5: D2:7D38)
        p = int(r.opts["chain"].replace("$", ""), 16) & 0xFFFF
        while p < end:
            ln = _parse(rom, bank_off + p)[4]
            if p + ln > end:
                break
            starts.add(p)
            p += ln
    starts = sorted(starts)
    lines = ["# sprite frames %02X:%04X-%04X: %d pointers, %d records" % (
        r.start >> 16, first, end, len(ptrs), len(starts)), "pointers"]
    row = []
    known = set(starts)
    for i, p in enumerate(ptrs):
        row.append("F%04X" % p if p in known else ("none" if p == 0xFFFF else "$%04X" % p))
        if len(row) == 8 or i == len(ptrs) - 1:
            lines.append("  " + " ".join(row))
            row = []
    pos = first + tlen
    for a in starts:
        extra = ""
        if a > pos:
            lines.append("raw " + rom[bank_off + pos:bank_off + a].hex().upper())
        elif a < pos:
            extra = " overlap=%d" % (pos - a)
        flags, toks, pieces, boxes, ln = _parse(rom, bank_off + a)
        if a + ln > end:
            raise ValueError("frame record at %04X runs past the range" % a)
        lines.append("frame F%04X flags=%02X%s" % (a, flags, extra))
        lines.append("  tiles " + " ".join(toks))
        for w in pieces:
            lines.append("  piece %d %d%s%s" % (_s7(w >> 8), _s7(w), " hflip" if w & 0x8000 else "",
                                              " alt" if w & 0x80 else ""))
        for b in boxes:
            lines.append("  box " + b.hex().upper())
        pos = max(pos, a + ln)
    if pos < end:
        lines.append("raw " + rom[bank_off + pos:bank_off + end].hex().upper())
    return "\n".join(lines) + "\n"


def _tile_words(toks):
    out = bytearray()
    for t in toks:
        if t[0] in "+*":
            c, _, i = t[1:].partition("@")
            c, i = int(c), int(i, 16)
            if not (1 <= c <= 16 and 0 <= i < 0x400):
                raise ValueError("frames: bad tile run %r" % t)
            w = 0x8000 | (0x4000 if t[0] == "+" else 0) | i << 4 | (c - 1)
        elif t[0] == "w":
            w = int(t[1:], 16)
        else:
            i = int(t, 16)
            if not 0 <= i < 0x400:
                raise ValueError("frames: bad tile number %r" % t)
            w = i << 4
        out += bytes((w & 255, w >> 8))
    return out


def from_text(text, r):
    tlen = int(r.opts["table"].replace("$", ""), 16)
    first = r.start & 0xFFFF
    ptr_toks = []
    body = bytearray()
    labels = {}
    mode = None
    cur = None

    def flush():
        nonlocal cur
        if cur is None:
            return
        label, flags, overlap, tw, pieces, boxes = cur
        rec = bytes([flags]) + bytes(tw) + b"".join(bytes((w & 255, w >> 8)) for w in pieces) + b"".join(boxes)
        if overlap:
            if bytes(body[-overlap:]) != rec[:overlap]:
                raise ValueError("frames: %s overlap=%d does not match the end of the record before it" % (label, overlap))
            labels[label] = first + tlen + len(body) - overlap
            body.extend(rec[overlap:])
        else:
            labels[label] = first + tlen + len(body)
            body.extend(rec)
        cur = None

    for num, rawline in enumerate(text.splitlines(), 1):
        line = rawline.split("#")[0].strip()
        if not line:
            continue
        f = line.split()
        if f[0] == "pointers":
            flush()
            mode = "ptr"
        elif f[0] == "frame":
            flush()
            mode = "frame"
            kv = dict(t.split("=", 1) for t in f[2:])
            cur = [f[1], int(kv["flags"], 16), int(kv.get("overlap", "0")), bytearray(), [], []]
        elif f[0] == "raw":
            flush()
            mode = None
            body.extend(bytes.fromhex(f[1]))
        elif mode == "ptr":
            ptr_toks.extend(f)
        elif mode == "frame" and f[0] == "tiles":
            cur[3] += _tile_words(f[1:])
        elif mode == "frame" and f[0] == "piece":
            x, y = int(f[1]), int(f[2])
            if not (-64 <= x < 64 and -64 <= y < 64):
                raise ValueError("frames: line %d: piece offset out of range" % num)
            cur[4].append((y & 0x7F) | (0x80 if "alt" in f[3:] else 0) | (x & 0x7F) << 8 | (0x8000 if "hflip" in f[3:] else 0))
        elif mode == "frame" and f[0] == "box":
            cur[5].append(bytes.fromhex(f[1]))
        else:
            raise ValueError("frames: line %d: cannot read %r" % (num, line))
    flush()
    if len(ptr_toks) * 2 != tlen:
        raise ValueError("frames: %d pointers, the table holds %d" % (len(ptr_toks), tlen // 2))
    out = bytearray()
    for t in ptr_toks:
        if t == "none":
            v = 0xFFFF
        elif t.startswith("$"):
            v = int(t[1:], 16)
        else:
            if t not in labels:
                raise ValueError("frames: pointer to unknown frame %s" % t)
            v = labels[t]
        out += bytes((v & 255, v >> 8))
    return bytes(out) + bytes(body)
