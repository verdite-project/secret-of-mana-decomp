"""Generic fixed-record table codec: bytes <-> TSV with named columns.

A table is `count` records of `size` bytes.  Each record is described by a list of
fields; a field covers `n` bytes at offset `off` (little-endian) and is split into one
or more sub-fields (name, bit shift, bit width, format).  Every bit of every record must
belong to exactly one sub-field, so the text holds the whole record and the round trip
is exact by construction.  An optional filler of one repeated byte may follow the
records (it is regenerated, not stored).

Text form (assets/tables/<name>.tsv):

    # comment lines
    id  (name)  level  hp  ...          <- header: column names, tab separated
    $00 Rabite  1      10  ...          <- one row per record

`id` is the record index (checked, must run 0, 1, 2 ...).  Columns in parentheses are
informational (looked up from the game's string table at extract time) and ignored by
the encoder.  Formats of a value:

    dec      decimal number
    hex      $-prefixed hex number
    flags    names of the set bits joined by `|`, `-` when none (unnamed bits: `bitN`)
    enum     a name from the field's list, or a $ hex number for values outside it
    bonus    the 2-bit stat bonus code of C0:4AFF / C0:4B79: 0, +1, +5, -5
    raw      the bytes as hex pairs (`00 1F 3C`), for opaque multi-byte fields
    script   a 16-bit address in bank $D1 written as the label the animation codec
             (tools/formats/anim/) gives it, `$XXXX` when there is no label there
    pieces_d3, pieces_d0
             the same for a piece table in bank $D3 / $D0 (anim codec, pieces.txt)
"""

# Label maps of the animation codec, filled in by set_anim_labels() before a table with a
# label column is converted: {ROM address: name} and {name: ROM address}.
ANIM_NAMES = {}
ANIM_LABELS = {}
LABEL_BANKS = {"script": 0xD1, "pieces_d3": 0xD3, "pieces_d0": 0xD0}


def set_anim_labels(labels):
    """labels: {name: ROM address} from anim.cli.labels()."""
    ANIM_LABELS.clear()
    ANIM_NAMES.clear()
    for name, addr in labels.items():
        ANIM_LABELS[name] = addr
        ANIM_NAMES.setdefault(addr, name)


class TableError(Exception):
    pass


class Sub:
    __slots__ = ("name", "shift", "width", "fmt", "names")

    def __init__(self, name, shift, width, fmt, names=None):
        self.name, self.shift, self.width, self.fmt, self.names = name, shift, width, fmt, names


class Field:
    """`n` bytes at record offset `off`, split into sub-fields."""

    def __init__(self, off, n, subs):
        self.off, self.n, self.subs = off, n, subs
        used = 0
        for s in subs:
            mask = ((1 << s.width) - 1) << s.shift
            if used & mask or s.shift + s.width > 8 * n:
                raise ValueError("field at +%d: overlapping or oversized sub-field %s" % (off, s.name))
            used |= mask
        if used != (1 << (8 * n)) - 1:
            raise ValueError("field at +%d: bits not covered" % off)


# ---- field constructors used by schema.py ----------------------------------------------

def u8(off, name, fmt="dec", names=None):
    return Field(off, 1, [Sub(name, 0, 8, fmt, names)])


def u16(off, name, fmt="dec"):
    return Field(off, 2, [Sub(name, 0, 16, fmt)])


def u24(off, name, fmt="dec"):
    return Field(off, 3, [Sub(name, 0, 24, fmt)])


def flags(off, n, name, names):
    return Field(off, n, [Sub(name, 0, 8 * n, "flags", names)])


def bits(off, n, *subs):
    """subs: (name, shift, width, fmt[, names])"""
    return Field(off, n, [Sub(*s) for s in subs])


def raw(off, n, name):
    return Field(off, n, [Sub(name, 0, 8 * n, "raw")])


def unk(off, n=1):
    """An unread / not understood byte run: `unk_NN` (NN = record offset in hex)."""
    if n == 1:
        return u8(off, "unk_%02X" % off, "hex")
    if n == 2:
        return u16(off, "unk_%02X" % off, "hex")
    return raw(off, n, "unk_%02X" % off)


# ---- value formatting ------------------------------------------------------------------

BONUS = ["0", "+1", "+5", "-5"]


def _fmt(sub, v):
    f = sub.fmt
    if f == "dec":
        return str(v)
    if f == "hex":
        return "$%0*X" % ((sub.width + 3) // 4, v)
    if f == "flags":
        names = sub.names or []
        out = []
        for b in range(sub.width):
            if v >> b & 1:
                out.append(names[b] if b < len(names) and names[b] else "bit%d" % b)
        return "|".join(out) if out else "-"
    if f == "enum":
        if v < len(sub.names) and sub.names[v]:
            return sub.names[v]
        return "$%0*X" % ((sub.width + 3) // 4, v)
    if f == "bonus":
        return BONUS[v]
    if f == "raw":
        n = sub.width // 8
        return " ".join("%02X" % (v >> (8 * i) & 0xFF) for i in range(n))
    if f in LABEL_BANKS:
        return ANIM_NAMES.get(LABEL_BANKS[f] << 16 | v) or "$%04X" % v
    raise ValueError(f)


def _num(s):
    s = s.strip()
    if s.startswith("$"):
        return int(s[1:], 16)
    if s.lower().startswith("0x"):
        return int(s[2:], 16)
    return int(s, 10)


def _parse(sub, s):
    f = sub.fmt
    s = s.strip()
    if f in ("dec", "hex"):
        v = _num(s)
    elif f == "flags":
        v = 0
        if s != "-":
            names = sub.names or []
            for tok in s.split("|"):
                tok = tok.strip()
                if tok in names and tok:
                    v |= 1 << names.index(tok)
                elif tok.startswith("bit") and tok[3:].isdigit():
                    v |= 1 << int(tok[3:])
                else:
                    raise TableError("unknown flag %r in column %s" % (tok, sub.name))
    elif f == "enum":
        if s in sub.names and s:
            v = sub.names.index(s)
        else:
            try:
                v = _num(s)
            except ValueError:
                raise TableError("unknown value %r in column %s" % (s, sub.name))
    elif f == "bonus":
        if s not in BONUS:
            raise TableError("bonus must be one of %s, not %r" % (", ".join(BONUS), s))
        v = BONUS.index(s)
    elif f in LABEL_BANKS:
        if s.startswith("$") or s.lower().startswith("0x"):
            v = _num(s)
        elif s in ANIM_LABELS and ANIM_LABELS[s] >> 16 == LABEL_BANKS[f]:
            v = ANIM_LABELS[s] & 0xFFFF
        else:
            raise TableError("unknown label %r in column %s (assets/anim/, bank $%02X)"
                             % (s, sub.name, LABEL_BANKS[f]))
    elif f == "raw":
        bs = bytes(int(t, 16) for t in s.split())
        if len(bs) != sub.width // 8:
            raise TableError("column %s needs %d bytes" % (sub.name, sub.width // 8))
        v = int.from_bytes(bs, "little")
    else:
        raise ValueError(f)
    if v < 0 or v >= 1 << sub.width:
        raise TableError("value %r does not fit column %s (%d bits)" % (s, sub.name, sub.width))
    return v


# ---- table -----------------------------------------------------------------------------

class Table:
    def __init__(self, name, start, size, count, fields, label, note, row_names=None,
                 fill=0, fill_byte=0xFF, info_cols=None, doc=None):
        """start: SNES address (C0-DF).  row_names(rom, i) -> informational name or ''.
        info_cols: [(header, fn(rom, i) -> str)] extra informational columns."""
        self.name, self.start, self.size, self.count = name, start, size, count
        self.fields, self.label, self.note = fields, label, note
        self.fill, self.fill_byte = fill, fill_byte
        self.info_cols = list(info_cols or [])
        if row_names is not None:
            self.info_cols.insert(0, ("(name)", row_names))
        self.doc = doc or []
        cover = bytearray(size)
        for f in fields:
            for i in range(f.off, f.off + f.n):
                if i >= size or cover[i]:
                    raise ValueError("%s: field overlap or overflow at +%d" % (name, i))
                cover[i] = 1
        if not all(cover):
            raise ValueError("%s: record bytes not covered: %s" % (
                name, [i for i in range(size) if not cover[i]]))
        self.subs = [s for f in fields for s in f.subs]
        names = [s.name for s in self.subs]
        if len(set(names)) != len(names):
            raise ValueError("%s: duplicate column names" % name)

    @property
    def offset(self):
        return (self.start >> 16 & 0x3F) << 16 | (self.start & 0xFFFF)

    @property
    def length(self):
        return self.size * self.count + self.fill

    ext = ".tsv"

    def manifest_note(self):
        return "%d x %d bytes%s: %s" % (self.count, self.size,
                                        " + %d filler" % self.fill if self.fill else "", self.note)

    def header(self):
        return ["id"] + [h for h, _ in self.info_cols] + [s.name for s in self.subs]

    def decode(self, rom):
        data = rom[self.offset:self.offset + self.length]
        tail = data[self.size * self.count:]
        if any(b != self.fill_byte for b in tail):
            raise TableError("%s: filler after the records is not all $%02X" % (self.name, self.fill_byte))
        bank = self.start >> 16
        lines = [
            "# Secret of Mana (USA) record table %s -- generated by tools/formats/tables/cli.py extract"
            % self.name,
            "# %02X:%04X-%02X:%04X: %d records of %d bytes%s. %s" % (
                bank, self.start & 0xFFFF, bank, (self.start + self.length) & 0xFFFF,
                self.count, self.size,
                ", then %d filler bytes $%02X" % (self.fill, self.fill_byte) if self.fill else "",
                self.note),
            "# Layout and column meanings: docs/formats/tables.md. Columns in parentheses are",
            "# informational and ignored by the build; unk_NN columns are not understood yet.",
        ]
        lines += ["# " + d for d in self.doc]
        lines.append("\t".join(self.header()))
        for i in range(self.count):
            rec = data[i * self.size:(i + 1) * self.size]
            row = ["$%02X" % i if self.count <= 256 else "$%03X" % i]
            row += [fn(rom, i) for _h, fn in self.info_cols]
            for f in self.fields:
                v = int.from_bytes(rec[f.off:f.off + f.n], "little")
                for s in f.subs:
                    row.append(_fmt(s, v >> s.shift & ((1 << s.width) - 1)))
            lines.append("\t".join(row))
        return "\n".join(lines) + "\n"

    def encode(self, text, where=None, rom=None):
        where = where or self.name + ".tsv"
        out = bytearray()
        header = None
        n = 0
        for ln, line in enumerate(text.splitlines(), 1):
            if not line.strip() or line.lstrip().startswith("#"):
                continue
            cells = line.rstrip("\r\n").split("\t")
            if header is None:
                header = [c.strip() for c in cells]
                missing = [s.name for s in self.subs if s.name not in header]
                if "id" not in header or missing:
                    raise TableError("%s:%d: header lacks column(s) %s" % (
                        where, ln, ", ".join((["id"] if "id" not in header else []) + missing)))
                col = {h: j for j, h in enumerate(header)}
                continue
            if len(cells) != len(header):
                raise TableError("%s:%d: %d cells, the header has %d" % (where, ln, len(cells), len(header)))
            try:
                rid = _num(cells[col["id"]])
            except ValueError:
                raise TableError("%s:%d: bad id %r" % (where, ln, cells[col["id"]]))
            if rid != n:
                raise TableError("%s:%d: id %s out of order (expected $%02X)" % (where, ln, cells[col["id"]], n))
            rec = bytearray(self.size)
            for f in self.fields:
                v = 0
                for s in f.subs:
                    try:
                        v |= _parse(s, cells[col[s.name]]) << s.shift
                    except (TableError, ValueError) as e:
                        raise TableError("%s:%d: column %s: %s" % (where, ln, s.name, e))
                rec[f.off:f.off + f.n] = v.to_bytes(f.n, "little")
            out += rec
            n += 1
        if n != self.count:
            raise TableError("%s: %d rows, the table has %d records (the code indexes a fixed "
                             "range; keep the row count)" % (where, n, self.count))
        out += bytes([self.fill_byte]) * self.fill
        return bytes(out)
