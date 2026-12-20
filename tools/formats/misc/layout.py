"""Generic fixed-layout tables for the misc codec: ROM -> listing text (the way back is the
listing assembler of tools/formats/setup/listing.py, shared by every misc part).

A part is made with `TablePart(file name, heading, ranges, layout)`:

    ranges   [(start, end, bin name, manifest label, note)]       one manifest line each
    layout   {range start: [(start, end, kind, columns, label, comment), ...]}

The tables of a range must cover it exactly, in order.  Kinds:

    b     bytes (hex)                       sb    signed bytes (decimal)
    w     words (hex)                       sw    signed words (decimal)
    p     words that are addresses in the same bank, written as the label of the table
          or listing item they point at (a word that matches no label stays a number)
    h     bytes whose layout is not known (hex rows; runs of 8+ equal bytes as .fill)
    a     ASCII text: hex bytes with the text in a comment
    blocks    world map sprite blocks and their frame lists (see sprite_blocks below)

Kinds with statements of misc/statements.py (data5):

    tz        zero-terminated strings in the dialogue notation, one `.textz` a line (a last part
              without a terminator is a `.text`); columns = 1: every string after the first
              gets the label `<table label>_<address>` (strings whose address code loads)
    tx        one `.text` for the whole table (a fixed-length word, no terminator)
    tp        two-character entries, one `.text` each (the letter-pair table)
    zb        zero-terminated byte strings of unknown encoding, one `.byte` row each
    mtiles    menu layout tile lists, back to back: `.tile` entries, `.end`, `.run` entries, `.end`
    mwidgets  menu layout widget lists, back to back: `.widget` records, `.end`
    mblocks   menu tile blocks, back to back: width, height bytes, then rows of tile words
    vblocks   effect VRAM block list (`.vblock`, 3 bytes each)
    pieces    effect sprite pieces (`.piece`, 2 bytes each), `columns` pieces to a frame
    fxeffect  effect definitions (`.fxeffect`, 16 bytes each)

A kind that is a run of lists or blocks gives every item after the first the label
`<table label>_<address>`, so `p` words and effect records refer to them by name.

Every table is written under its label, so a `p` word or a frame list refers to it by name.
No game data here: addresses, kinds and names only.
"""

from setup.listing import fa, hx, raw_lines

from misc.statements import FX_FIELDS, FX_SIZE, WIDGET_EXTRA, decode_text, piece_text
from misc.itemnames import item_label


def off(a):
    return ((a >> 16) & 0x3F) << 16 | (a & 0xFFFF)


def w16(rom, a):
    return rom[off(a)] | rom[off(a) + 1] << 8


def sprite_blocks(rom, s, e, prefix):
    """Items of a world map sprite block area [s, e): a frame list is a run of words that
    address items of the area and ends where its lowest target starts; anything else is a
    block: header byte (width in the low nibble, rows in the high nibble, both >= 1), then
    width * rows tile/attribute words (WorldMap_PutSpriteBlock C0:9C2B).
    -> [(address, 'list', [targets]) | (address, 'block', header, [words])]."""
    lo, hi = s & 0xFFFF, e & 0xFFFF
    bank = s & 0xFF0000
    items = []
    p = s
    while p < e:
        ws = []
        while p + 2 * len(ws) + 1 < e:
            v = w16(rom, p + 2 * len(ws))
            if not lo <= v < hi:
                break
            ws.append(v)
            if (p & 0xFFFF) + 2 * len(ws) == min(ws):
                break
        if ws and (p & 0xFFFF) + 2 * len(ws) == min(ws):
            items.append((p, "list", [bank | v for v in ws]))
            p += 2 * len(ws)
            continue
        h = rom[off(p)]
        w, r = h & 15, h >> 4
        if not w or not r or p + 1 + 2 * w * r > e:
            raise ValueError("%s: no block or frame list at %s" % (prefix, fa(p)))
        items.append((p, "block", h, [w16(rom, p + 1 + 2 * k) for k in range(w * r)]))
        p += 1 + 2 * w * r
    return items


def _strings(data):
    """Split at $00 terminators, stepping over control-code operands -> [(bytes, terminated)]."""
    from event import text as T
    out, start, i = [], 0, 0
    while i < len(data):
        b = data[i]
        if b == 0:
            out.append((data[start:i], True))
            i += 1
            start = i
        elif b >= 0x50:
            i += min(T.token_length(data, i), len(data) - i)
        else:
            i += 1
    if start < len(data):
        out.append((data[start:], False))
    return out


def _pos(rom, a):
    """A menu tilemap position word as 'R, C', or None when it is not on the 32 x 32 grid."""
    v = w16(rom, a)
    if v & 1 or v >= 0x800:
        return None
    return "%d, %d" % (v >> 6, (v & 63) >> 1)


def menu_items(rom, s, e, kind):
    """Items of a run of menu lists/blocks [s, e) -> [(address, [lines])]."""
    items = []
    p = s
    while p < e:
        start, L = p, []
        if kind == "mtiles":
            for part, step in (("tile", 3), ("run", 4)):
                while rom[off(p)]:
                    pos = _pos(rom, p + step - 2)
                    vals = [rom[off(p + k)] for k in range(step - 2)]
                    if pos is None:
                        L.append("    .byte " + ", ".join(hx(rom[off(p + k)]) for k in range(step)))
                    else:
                        L.append("    .%s %s, %s" % (part, ", ".join(
                            (str(v) if part == "run" and k == 0 else hx(v)) for k, v in enumerate(vals)), pos))
                    p += step
                L.append("    .end")
                p += 1
        elif kind == "mwidgets":
            while rom[off(p)]:
                k = rom[off(p)]
                n = 3 + WIDGET_EXTRA.get(k & 0x1F, 0)
                pos = _pos(rom, p + 1)
                if pos is None or not 1 <= k & 0x1F <= 9:
                    raise ValueError("menu widget at %s: kind %02X / position not understood" % (fa(p), k))
                extra = "".join(", %d" % rom[off(p + 3 + j)] if n == 5 else ", %s" % hx(rom[off(p + 3 + j)])
                                for j in range(n - 3))
                L.append("    .widget %s, %s%s" % (hx(k), pos, extra))
                p += n
            L.append("    .end")
            p += 1
        else:  # mblocks
            wd, ht = rom[off(p)], rom[off(p + 1)]
            if not wd or not ht or p + 2 + 2 * wd * ht > e:
                raise ValueError("menu tile block at %s does not fit" % fa(p))
            L.append("    .byte %d, %d   ; width, height" % (wd, ht))
            p += 2
            for r in range(ht):
                L.append("    .word " + ", ".join(hx(w16(rom, p + 2 * (r * wd + c)), 4) for c in range(wd)))
            p += 2 * wd * ht
        if p > e:
            raise ValueError("menu list at %s runs past %s" % (fa(start), fa(e)))
        items.append((start, L))
    return items


def kind_lines(rom, s, e, kind, cols, labels):
    """Lines of the data5 kinds (one table)."""
    data = rom[off(s):off(s) + (e - s)]
    L = []
    if kind == "tz":
        a = s
        for part, term in _strings(data):
            if cols == 1 and a != s:
                L.append("%s:" % labels[a])
            L.append('    .%s "%s"' % ("textz" if term else "text", decode_text(part)))
            a += len(part) + term
    elif kind == "tx":
        L.append('    .text "%s"' % decode_text(data))
    elif kind == "tp":
        for k in range(0, len(data), 2):
            L.append('    .text "%s"   ; $%02X' % (decode_text(data[k:k + 2]), k // 2))
    elif kind == "zb":
        i = 0
        while i < len(data):
            j = data.find(b"\x00", i)
            j = len(data) if j < 0 else j + 1
            L.append("    .byte " + ", ".join(hx(b) for b in data[i:j]))
            i = j
    elif kind == "vblocks":
        for k in range(0, len(data), 3):
            v, src, n = data[k:k + 3]
            L.append("    .vblock %s, %s, %d%s" % (hx(v), "clear" if src == 0xFF else hx(src), n & 0x7F,
                                                  ", save" if n & 0x80 else ""))
    elif kind == "pieces":
        for k in range(0, len(data), 2 * cols):
            row = data[k:k + 2 * cols]
            if cols == 1:
                L.append("    .piece %s" % piece_text(row[0], row[1]))
                continue
            L.append("    ; frame %d" % (k // (2 * cols)))
            for j in range(0, len(row), 2):
                L.append("    .piece %s" % piece_text(row[j], row[j + 1]))
    elif kind == "fxeffect":
        for k in range(0, len(data), FX_SIZE):
            rec = data[k:k + FX_SIZE]
            toks, q = [], 0
            for key, n, fk in FX_FIELDS:
                v = rec[q] if n == 1 else rec[q] | rec[q + 1] << 8
                q += n
                if fk == "l":
                    toks.append("%s=%s" % (key, labels.get((s & 0xFF0000) | v, hx(v, 4))))
                else:
                    toks.append("%s=%s" % (key, hx(v, 2 * n)))
            L.append("    .fxeffect " + ", ".join(toks))
    else:
        raise ValueError("unknown kind %s" % kind)
    return L


ITEM_KINDS = ("mtiles", "mwidgets", "mblocks")
TEXT_KINDS = ("tz", "tx", "tp", "zb", "vblocks", "pieces", "fxeffect")


class TablePart:
    def __init__(self, fname, heading, ranges, layout):
        self.FILES = [(fname, [r[0] for r in ranges])]
        self.RANGES = ranges
        self.LAYOUT = layout
        self.fname = fname
        self.heading = heading
        self.__name__ = "misc." + fname.rsplit(".", 1)[0]
        for s0, e0, *_ in ranges:
            tabs = layout[s0]
            pos = s0
            for s, e, *_ in tabs:
                if s != pos:
                    raise ValueError("%s: layout of %s has a gap or overlap at %s" % (fname, fa(s0), fa(s)))
                pos = e
            if pos != e0:
                raise ValueError("%s: layout of %s ends at %s, the range at %s" % (fname, fa(s0), fa(pos), fa(e0)))

    def extract(self, rom):
        labels = {}
        blocks = {}
        for tabs in self.LAYOUT.values():
            for s, e, kind, cols, label, _ in tabs:
                labels[s] = label
                if kind == "tz" and cols == 1:
                    a = s
                    for part, term in _strings(rom[off(s):off(s) + (e - s)]):
                        if a != s:
                            labels.setdefault(a, item_label(label, a))
                        a += len(part) + term
                if kind == "blocks":
                    items = sprite_blocks(rom, s, e, label)
                    blocks[s] = items
                    for it in items[1:]:
                        labels.setdefault(it[0], item_label(label, it[0]))
                elif kind in ITEM_KINDS:
                    items = menu_items(rom, s, e, kind)
                    blocks[s] = items
                    for it in items[1:]:
                        labels.setdefault(it[0], item_label(label, it[0]))
        L = ["; " + self.heading]
        for s0, e0, _, _, note in self.RANGES:
            L += ["", "; " + note, ".org %s" % fa(s0)]
            for s, e, kind, cols, label, comment in self.LAYOUT[s0]:
                L.append("%s:   ; %s" % (label, comment))
                if kind in ITEM_KINDS:
                    for a, lines in blocks[s]:
                        if a != s:
                            L.append("%s:" % labels[a])
                        L += lines
                    continue
                if kind in TEXT_KINDS:
                    L += kind_lines(rom, s, e, kind, cols, labels)
                    continue
                if kind == "blocks":
                    for it in blocks[s]:
                        if it[0] != s:
                            L.append("%s:" % labels[it[0]])
                        if it[1] == "list":
                            L.append("    .word " + ", ".join(labels.get(t, hx(t & 0xFFFF, 4)) for t in it[2]))
                        else:
                            h, words = it[2], it[3]
                            w = h & 15
                            L.append("    .byte %s   ; %d wide, %d rows" % (hx(h), w, h >> 4))
                            for k in range(0, len(words), w):
                                L.append("    .word " + ", ".join(hx(v, 4) for v in words[k:k + w]))
                    continue
                if kind in ("b", "sb", "h", "a"):
                    vals = rom[off(s):off(s) + (e - s)]
                    if kind == "h":
                        L += raw_lines(vals, cols)
                        continue
                    for k in range(0, len(vals), cols):
                        row = vals[k:k + cols]
                        toks = [str(v - 256 if v >= 128 else v) if kind == "sb" else hx(v) for v in row]
                        line = "    .byte " + ", ".join(toks)
                        if kind == "a":
                            line += "   ; \"%s\"" % "".join(chr(c) if 32 <= c < 127 and c != 34 else "." for c in row)
                        L.append(line)
                    continue
                n = (e - s) // 2
                vals = [w16(rom, s + 2 * k) for k in range(n)]
                if kind == "sw":
                    toks = [str(v - 0x10000 if v >= 0x8000 else v) for v in vals]
                elif kind == "p":
                    toks = [labels.get((s & 0xFF0000) | v, hx(v, 4)) for v in vals]
                else:
                    toks = [hx(v, 4) for v in vals]
                for k in range(0, len(toks), cols):
                    L.append("    .word " + ", ".join(toks[k:k + cols]))
                if (e - s) % 2:
                    L.append("    .byte " + hx(rom[off(e - 1)]))
        return {self.fname: "\n".join(L) + "\n"}, {}
