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

Every table is written under its label, so a `p` word or a frame list refers to it by name.
No game data here: addresses, kinds and names only.
"""

from setup.listing import fa, hx, raw_lines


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
                if kind == "blocks":
                    items = sprite_blocks(rom, s, e, label)
                    blocks[s] = items
                    for it in items[1:]:
                        labels.setdefault(it[0], "%s_%04X" % (label, it[0] & 0xFFFF))
        L = ["; " + self.heading]
        for s0, e0, _, _, note in self.RANGES:
            L += ["", "; " + note, ".org %s" % fa(s0)]
            for s, e, kind, cols, label, comment in self.LAYOUT[s0]:
                L.append("%s:   ; %s" % (label, comment))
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
