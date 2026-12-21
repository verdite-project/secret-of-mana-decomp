"""Sprite piece lists ("weapon pieces"): pointer tables and records in banks $D0, $D3, $D4.

Reader: Actor_BuildWeaponPieces (C0:F1CF).  An actor's weaponPieceTable (+$6A) is the
address of a table of words; the word of the current piece entry (+$26 = frame byte * 2)
is the address of a record.  The bank depends on effectState: $D4 normally (weapons;
Actor_LoadAttackRecord takes the table from D4:C002[set * 4]), $D3 for $C0 and up (spell
and item effects: spell block +2, item +$A), $D0 for $80-$BF (the spell caster: D0:2A80
+2, one table per spirit).

Record:

    header   low nibble = piece count n (11 and more: no pieces), bit 4 = full-scale
             coordinates (else halved), bit 5 = morph / swing arc (effectState $C0),
             bit 6 = a tail follows, bit 7 not read
    tiles    n * 4 tile words (four 8x8 tiles per piece), byte coded:
               b < $80          one tile b ($7F = blank, $CB00)
               $80 | k, t       k + 1 times tile t
               $C0 | k, t       k + 1 tiles t, t + 1, ... (reading stops when n * 4 are made)
    coords   n pairs (y byte, x byte): bit 7 = flip (y byte v, x byte h), bits 0-6 signed
             (Actor_DecodeWeaponPieces); or, in the swing-arc form (Actor_BuildSwingArc),
             a byte k and k & $3F pairs
    tail     bit 6: 2 bytes (bit 4 clear) or 3 bytes (bit 4 set) read when effectState is 0

Text line of a record:

    NAME: piece $HH tiles $00 $01 $7F*3 $10+4 at 3,-4 5,6hv [arc $0F ...] [tail $12 $34]

`$T*K` = K copies of tile T, `$T+K` = K tiles from T; `at` lists the coordinate pairs as
x,y with flip letters; `arc $K` replaces `at` in the swing-arc form.
"""

from .bank import AnimError, fa, off

SPELLS = 0xD02AA0
N_SPELLS = 42
ITEMS = 0xD04150
N_ITEMS = 12
SPIRITS = 0xD02A80
SETS = 0xD4C000             # 73 x (tile base word, piece table)
N_SETS = 73

# (pointer table area, record area, end of the range): bank-local addresses.  The D4 table
# area ends at D4:4D10, where weapon tile $336 begins (graphics codec); the last table
# (set 65) ends at D4:4B92 and is followed by $FF fill that no reader reaches.
AREAS = {
    0xD0: ((0xC0E6, 0xC196), (0xC196, 0xC800)),
    0xD3: ((0x6680, 0x701A), (0x701A, 0xEA00)),
    0xD4: ((0x3000, 0x4D10), (0xC124, 0xFDB6)),
}

RANGES = [
    (0xD0C0E6, 0xD0C800, "pieces_d0", "Pieces_Caster",
     "piece tables (one per spirit, D0:2A80 +2) and records of the spell caster (effectState $80-$BF)"),
    (0xD36668, 0xD3EA00, "pieces_d3", "Pieces_Effects",
     "piece tables (spell block +2, item +$A) and records of spell and item effects (effectState $C0+)"),
    (0xD43000, 0xD44D10, "pieces_d4_tables", "Pieces_WeaponTables",
     "weapon piece tables (D4:C002[set * 4])"),
    (0xD4C000, 0xD4FDB6, "pieces_d4", "Pieces_Weapons",
     "73 weapon sets (tile base, piece table; Actor_LoadAttackRecord) and the weapon piece records"),
]

FILE = "pieces.txt"
SECTIONS = [0xD0C0E6, 0xD36668, 0xD43000, 0xD4C000]

HEADER = """\
# Sprite piece lists (Actor_BuildWeaponPieces): pointer tables and records.
# Bank $D4 = weapons, $D3 = spell / item effects, $D0 = spell caster.
# piece $HH: header (low nibble = piece count, bit 4 full-scale coordinates, bit 5 morph /
# swing arc, bit 6 tail); tiles: $T one tile, $T*K K copies, $T+K K tiles from T;
# at x,y[h][v]: one coordinate pair per piece; arc $K: swing-arc form, K & $3F pairs;
# tail: 2 or 3 bytes.  See docs/formats/animation-scripts.md (Piece lists).
"""


def _signed7(b):
    v = b & 0x7F
    return v - 128 if v >= 64 else v


def _coord(yb, xb):
    return "%d,%d%s%s" % (_signed7(xb), _signed7(yb), "h" if xb & 0x80 else "", "v" if yb & 0x80 else "")


class _Reader:
    def __init__(self, rom, bank):
        self.rom = rom
        self.bank = bank << 16

    def b(self, a):
        return self.rom[off(self.bank | a)]

    def w(self, a):
        o = off(self.bank | a)
        return self.rom[o] | self.rom[o + 1] << 8

    def tiles_end(self, a):
        h = self.b(a)
        p = a + 1
        n = (h & 0x0F) * 4
        toks = []
        while n > 0:
            t = self.b(p)
            if t & 0x80:
                k = (t & 0x3F) + 1
                toks.append("$%02X%s%d" % (self.b(p + 1), "+" if t & 0x40 else "*", k))
                p += 2
                n -= k
            else:
                toks.append("$%02X" % t)
                p += 1
                n -= 1
        return p, toks

    def record(self, a, arc):
        """-> (length, text) of the record at a (regular or swing-arc form)."""
        h = self.b(a)
        n = h & 0x0F
        p, toks = self.tiles_end(a)
        words = ["piece", "$%02X" % h]
        if toks:
            words += ["tiles"] + toks
        if arc:
            k = self.b(p)
            words += ["arc", "$%02X" % k]
            p += 1
            pairs = k & 0x3F
        else:
            pairs = n
            if pairs:
                words.append("at")
        for _ in range(pairs):
            words.append(_coord(self.b(p), self.b(p + 1)))
            p += 2
        if h & 0x40:
            t = 3 if h & 0x10 else 2
            words += ["tail"] + ["$%02X" % self.b(p + i) for i in range(t)]
            p += t
        return p - a, " ".join(words)

    def length(self, a, arc=False):
        return self.record(a, arc)[0]


def _table_names(rom):
    """{(bank, table address): name}"""
    names = {}

    def put(bank, a, name):
        names.setdefault((bank, a), name)
    r = _Reader(rom, 0xD4)
    for k in range(N_SETS):
        put(0xD4, r.w((SETS & 0xFFFF) + 4 * k + 2), "wpieces_set%02d" % k)
    r0 = _Reader(rom, 0xD0)
    for i in range(8):
        put(0xD0, r0.w((SPIRITS & 0xFFFF) + 4 * i + 2), "cpieces_spirit%d" % i)
    for i in range(N_SPELLS):
        for n in range(1, 7):
            put(0xD3, r0.w((SPELLS & 0xFFFF) + 64 * i + 8 * n + 2), "epieces_spell%02X_b%d" % (i, n))
    for i in range(N_ITEMS):
        put(0xD3, r0.w((ITEMS & 0xFFFF) + 16 * i + 10), "epieces_item%02X" % i)
    return names


def rec_name(bank, a):
    return "pc_%02X%04X" % (bank, a)


def extract(rom):
    """-> (pieces.txt text, report)."""
    tnames = _table_names(rom)
    report = {"tables": 0, "records": 0, "unreferenced": 0, "arc": 0, "raw": []}
    sections = {}
    for bank, ((t0, t1), (r0, r1)) in AREAS.items():
        rd = _Reader(rom, bank)
        ptrs = [rd.w(a) for a in range(t0, t1, 2)]
        targets = sorted(set(p for p in ptrs if r0 <= p < r1))
        tset = set(targets)
        # record walk: referenced records, then unreferenced ones that fit the gaps
        recs = {}       # addr -> (len, text, referenced)
        nexts = targets[1:] + [r1]
        for t, nx in zip(targets, nexts):
            L, txt = rd.record(t, False)
            if L != nx - t and rd.b(t) & 0x20:
                La, txta = rd.record(t, True)
                if La == nx - t:
                    L, txt = La, txta
                    report["arc"] += 1
            recs[t] = (L, txt, True)
        lines_rec = []
        p = r0
        while p < r1:
            if p in recs:
                L, txt, _ = recs[p]
                lines_rec.append("%s: %s" % (rec_name(bank, p), txt))
                report["records"] += 1
                if p + L > min([x for x in targets if x > p] + [r1]):
                    raise AnimError("%s: piece record runs into the next one" % fa(bank << 16 | p))
                p += L
                continue
            q = min([x for x in targets if x > p] + [r1])
            # FF fill at the end
            gap = bytes(rd.b(a) for a in range(p, q))
            if len(gap) >= 8 and gap == b"\xff" * len(gap):
                lines_rec.append("  .fill %d $FF" % len(gap))
                p = q
                continue
            while p < q:
                L, txt = rd.record(p, False)
                if p + L > q:
                    lines_rec.append("  .byte " + " ".join("$%02X" % rd.b(a) for a in range(p, q))
                                     + "   # unreferenced, does not decode")
                    report["raw"].append((bank << 16 | p, bank << 16 | q))
                    p = q
                    break
                lines_rec.append("%s: %s   # unreferenced" % (rec_name(bank, p), txt))
                report["unreferenced"] += 1
                p += L

        def tok(v):
            return rec_name(bank, v) if v in recs else "$%04X" % v
        lines_tab = []
        for i, a in enumerate(range(t0, t1, 2)):
            if (bank, a) in tnames:
                lines_tab.append("%s:" % tnames[(bank, a)])
                report["tables"] += 1
            if not lines_tab or not lines_tab[-1].startswith("  .word") or \
                    len(lines_tab[-1].split()) >= 9:
                lines_tab.append("  .word")
            lines_tab[-1] += " " + tok(ptrs[i])
        sections[bank] = (lines_tab, lines_rec, rd)

    out = [HEADER.rstrip("\n")]
    # D0
    tab, rec, rd = sections[0xD0]
    out += ["", ".org D0:C0E6"] + tab + [""] + rec
    # D3
    tab, rec, rd = sections[0xD3]
    out += ["", ".org D3:6668",
            "  .byte " + " ".join("$%02X" % rd.b(a) for a in range(0x6668, 0x6680))
            + "   # no reader found"] + tab + [""] + rec
    # D4 tables
    tab, rec, rd = sections[0xD4]
    out += ["", ".org D4:3000"] + tab
    out += ["", ".org D4:C000",
            "# weapon sets: tile base (x 24 bytes), piece table; index = weapon type, or weapon byte 3 + $12"]
    for k in range(N_SETS):
        base = rd.w(0xC000 + 4 * k)
        tab_a = rd.w(0xC002 + 4 * k)
        out.append("  .word $%04X %s   # set %d" % (base, _tname(tnames, 0xD4, tab_a), k))
    out += [""] + rec
    return "\n".join(out) + "\n", report


def _tname(tnames, bank, a):
    return tnames.get((bank, a), "$%04X" % a)


# ---------------------------------------------------------------------------------------
# encoder (called by bank.assemble for `piece` lines)
# ---------------------------------------------------------------------------------------

def _hex(tok, where, lo=0, hi=255):
    try:
        v = int(tok[1:], 16) if tok.startswith("$") else int(tok)
    except ValueError:
        raise AnimError("%s: not a number: %s" % (where, tok))
    if not lo <= v <= hi:
        raise AnimError("%s: out of range: %s" % (where, tok))
    return v


def _pair(tok, where):
    body = tok.rstrip("hv")
    flags = tok[len(body):]
    try:
        x, y = (int(v) for v in body.split(","))
    except ValueError:
        raise AnimError("%s: coordinate is X,Y[h][v]: %s" % (where, tok))
    if not (-64 <= x <= 63 and -64 <= y <= 63):
        raise AnimError("%s: coordinates are -64..63: %s" % (where, tok))
    return bytes([(y & 0x7F) | (0x80 if "v" in flags else 0),
                  (x & 0x7F) | (0x80 if "h" in flags else 0)])


def encode(words, where):
    """`piece ...` words -> bytes."""
    if len(words) < 2:
        raise AnimError("%s: piece $HH ..." % where)
    h = _hex(words[1], where)
    parts = {"tiles": [], "at": [], "arc": [], "tail": []}
    order = []
    cur = None
    for t in words[2:]:
        if t in parts:
            if t in order:
                raise AnimError("%s: %s given twice" % (where, t))
            cur = t
            order.append(t)
            continue
        if cur is None:
            raise AnimError("%s: expected tiles / at / arc / tail: %s" % (where, t))
        parts[cur].append(t)
    out = bytearray([h])
    n = h & 0x0F
    need = n * 4
    made = 0
    for t in parts["tiles"]:
        if made >= need:
            raise AnimError("%s: more tiles than the header's %d pieces need" % (where, n))
        if "*" in t or "+" in t:
            sep = "*" if "*" in t else "+"
            a, k = t.split(sep)
            tv = _hex(a, where)
            kv = _hex(k, where, 1, 64)
            out += bytes([0x80 | (0x40 if sep == "+" else 0) | (kv - 1), tv])
            made += kv
        else:
            tv = _hex(t, where, 0, 0x7F)
            out.append(tv)
            made += 1
    if made < need:
        raise AnimError("%s: %d tile(s) given, the header's %d pieces need %d" % (where, made, n, need))
    if parts["arc"] or "arc" in order:
        if parts["at"]:
            raise AnimError("%s: at and arc together" % where)
        if not parts["arc"]:
            raise AnimError("%s: arc $K x,y ..." % where)
        k = _hex(parts["arc"][0], where)
        pairs = parts["arc"][1:]
        if len(pairs) != k & 0x3F:
            raise AnimError("%s: arc $%02X takes %d pairs, %d given" % (where, k, k & 0x3F, len(pairs)))
        out.append(k)
    else:
        pairs = parts["at"]
        if len(pairs) != n:
            raise AnimError("%s: %d coordinate pairs for %d pieces" % (where, len(pairs), n))
    for t in pairs:
        out += _pair(t, where)
    tl = (3 if h & 0x10 else 2) if h & 0x40 else 0
    if len(parts["tail"]) != tl:
        raise AnimError("%s: header $%02X takes a tail of %d bytes" % (where, h, tl))
    out += bytes(_hex(t, where) for t in parts["tail"])
    return bytes(out)
