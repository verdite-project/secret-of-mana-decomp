"""A small listing assembler shared by the set-up object data formats.

Text form (one statement per line, `;` starts a comment):

    .org BB:AAAA              start of a section (must be the start of a claimed range)
    NAME:                     a label (letters, digits, `_`, `.`); may precede a statement
    .byte V, V, ...           bytes (numbers)
    .word V, V, ...           words: numbers or label expressions (low 16 bits of the address)
    .fill N, V                N bytes of value V

plus the statements registered by a format module (see `Statement`).  Numbers are `$hex`,
`%binary` or decimal (may be negative).  A label expression is `NAME`, `NAME+N` or `NAME-N`.

Sizes never depend on label values, so the layout is computed in one pass and the bytes in a
second; labels are global across all files of a codec.
"""

import re


class ListingError(Exception):
    pass


LABEL_RE = re.compile(r"^([A-Za-z_][A-Za-z0-9_.]*):\s*(.*)$")
EXPR_RE = re.compile(r"^([A-Za-z_][A-Za-z0-9_.]*)(?:([+-])(\$[0-9A-Fa-f]+|\d+))?$")


def fa(a):
    return "%02X:%04X" % (a >> 16, a & 0xFFFF)


def parse_addr(tok, where):
    t = tok.replace(":", "").lstrip("$")
    try:
        v = int(t, 16)
    except ValueError:
        raise ListingError("%s: bad address %r" % (where, tok))
    return v


def num(tok, where, lo=None, hi=None):
    t = tok.strip()
    try:
        if t.startswith("$"):
            v = int(t[1:], 16)
        elif t.startswith("-$"):
            v = -int(t[2:], 16)
        elif t.startswith("%"):
            v = int(t[1:], 2)
        else:
            v = int(t, 10)
    except ValueError:
        raise ListingError("%s: bad number %r" % (where, tok))
    if lo is not None and not lo <= v <= hi:
        raise ListingError("%s: %s out of range (%d..%d)" % (where, tok, lo, hi))
    return v


def is_num(tok):
    t = tok.strip()
    return bool(re.match(r"^(-?\$[0-9A-Fa-f]+|%[01]+|-?\d+)$", t))


class Expr:
    """A number or a label expression, resolved after layout."""

    def __init__(self, tok, where):
        self.tok = tok.strip()
        self.where = where
        if is_num(self.tok):
            self.label = None
            self.value = num(self.tok, where)
        else:
            m = EXPR_RE.match(self.tok)
            if not m:
                raise ListingError("%s: bad operand %r" % (where, tok))
            self.label = m.group(1)
            k = num(m.group(3), where) if m.group(3) else 0
            self.value = -k if m.group(2) == "-" else k

    def resolve(self, labels):
        if self.label is None:
            return self.value
        if self.label not in labels:
            alt = renamed(self.label, labels)
            if alt is None:
                raise ListingError("%s: unknown label %s" % (self.where, self.label))
            return labels[alt] + self.value
        return labels[self.label] + self.value

    def word(self, labels):
        """16-bit value: a label stands for the low word of its address."""
        v = self.resolve(labels)
        return v & 0xFFFF if self.label is not None else v


def split_args(rest):
    """Operands separated by commas; a comma inside a double-quoted string does not split."""
    rest = rest.strip()
    if not rest:
        return []
    out, cur, quoted = [], [], False
    for c in rest:
        if c == '"':
            quoted = not quoted
        if c == "," and not quoted:
            out.append("".join(cur).strip())
            cur = []
            continue
        cur.append(c)
    out.append("".join(cur).strip())
    return out


def strip_comment(raw):
    """The statement part of a line: up to the first `;` that is not inside a double-quoted
    string (strings are operands of statements such as the misc codec's `.text`)."""
    quoted = False
    for i, c in enumerate(raw):
        if c == '"':
            quoted = not quoted
        elif c == ";" and not quoted:
            return raw[:i]
    return raw


def word_bytes(v, where):
    if not -0x8000 <= v <= 0xFFFF:
        raise ListingError("%s: word value %d out of range" % (where, v))
    v &= 0xFFFF
    return bytes((v & 0xFF, v >> 8))


def byte_val(v, where, signed_ok=True):
    if not (-0x80 if signed_ok else 0) <= v <= 0xFF:
        raise ListingError("%s: byte value %d out of range" % (where, v))
    return v & 0xFF


class Item:
    __slots__ = ("where", "op", "args", "aux", "addr", "size", "ctx")

    def __init__(self, where, op, args):
        self.where = where
        self.op = op
        self.args = args
        self.aux = None     # filled by a format's group pass (counts, packed bytes, ...)
        self.addr = None
        self.size = None
        self.ctx = {}


class Format:
    """A set of statements.  Subclasses define:

        group(items)                  optional pass over the parsed items (counts etc.)
        size(item)                    -> byte count (label independent)
        encode(item, labels)          -> bytes
        STATEMENTS                    set of mnemonics handled
    """

    STATEMENTS = set()

    def group(self, items):
        pass

    def size(self, item):
        raise NotImplementedError

    def encode(self, item, labels):
        raise NotImplementedError


class Assembler:
    def __init__(self, formats):
        self.formats = formats
        self.ops = {}
        for f in formats:
            for s in f.STATEMENTS:
                self.ops[s] = f

    def parse(self, texts):
        items = []
        for fname, text in texts:
            for ln, raw in enumerate(text.splitlines(), 1):
                where = "%s:%d" % (fname, ln)
                line = strip_comment(raw).strip()
                while line:
                    m = LABEL_RE.match(line)
                    if m and not line.startswith("."):
                        items.append(Item(where, "@label", [m.group(1)]))
                        line = m.group(2).strip()
                        continue
                    break
                if not line:
                    continue
                parts = line.split(None, 1)
                op = parts[0]
                args = split_args(parts[1]) if len(parts) > 1 else []
                if op not in (".org", ".byte", ".word", ".fill") and op not in self.ops:
                    raise ListingError("%s: unknown statement %r" % (where, op))
                items.append(Item(where, op, args))
        for f in self.formats:
            f.group(items)
        return items

    def layout(self, items):
        labels = {}
        pc = None
        for it in items:
            if it.op == ".org":
                if len(it.args) != 1:
                    raise ListingError("%s: .org takes one address" % it.where)
                pc = parse_addr(it.args[0], it.where)
                it.addr, it.size = pc, 0
                continue
            if pc is None:
                raise ListingError("%s: statement before the first .org" % it.where)
            it.addr = pc
            if it.op == "@label":
                if it.args[0] in labels:
                    raise ListingError("%s: label %s defined twice" % (it.where, it.args[0]))
                labels[it.args[0]] = pc
                it.size = 0
            elif it.op == ".byte":
                it.size = len(it.args)
            elif it.op == ".word":
                it.size = 2 * len(it.args)
            elif it.op == ".fill":
                if len(it.args) != 2:
                    raise ListingError("%s: .fill N, V" % it.where)
                it.size = num(it.args[0], it.where, 0, 0x10000)
            else:
                it.size = self.ops[it.op].size(it)
            pc += it.size
            if (pc - 1) >> 16 != it.addr >> 16 and it.size:
                raise ListingError("%s: crosses a bank boundary" % it.where)
        return labels

    def assemble(self, texts):
        """[(file name, text)] -> ({ROM address: byte}, labels, items)."""
        items = self.parse(texts)
        labels = self.layout(items)
        image = {}
        for it in items:
            if not it.size:
                continue
            if it.op == ".byte":
                data = bytes(byte_val(num(a, it.where), it.where) for a in it.args)
            elif it.op == ".word":
                data = b"".join(word_bytes(Expr(a, it.where).word(labels), it.where) for a in it.args)
            elif it.op == ".fill":
                data = bytes([byte_val(num(it.args[1], it.where), it.where)]) * it.size
            else:
                data = self.ops[it.op].encode(it, labels)
            if len(data) != it.size:
                raise ListingError("%s: internal size mismatch (%d != %d)" % (it.where, len(data), it.size))
            for k, b in enumerate(data):
                a = it.addr + k
                if a in image:
                    raise ListingError("%s: overlaps data already placed at %s" % (it.where, fa(a)))
                image[a] = b
        return image, labels, items


def mod_range_bytes(image, start, end, starts):
    """tools/build.py --mod (SOM_MOD=1): the bytes assembled from `start` on, up to `end` or past
    it while they continue without a gap and do not reach another range start (`starts`); a range
    that ends early must not leave assembled bytes behind a gap inside [start, end).  The same
    rule as the animation codec (tools/formats/anim/cli.py mod_range_bytes)."""
    a = start
    while a in image and (a < end or a not in starts):
        a += 1
    stray = [x for x in range(a, end) if x in image]
    if stray:
        raise ListingError("%s-%s: gap at %s before assembled bytes at %s" % (fa(start), fa(end - 1), fa(a), fa(stray[0])))
    return bytes(image[x] for x in range(start, a))


def range_bytes(image, start, end):
    out = bytearray()
    for a in range(start, end):
        if a not in image:
            raise ListingError("nothing assembled at %s (range %s-%s)" % (fa(a), fa(start), fa(end - 1)))
        out.append(image[a])
    return bytes(out)


# ---------------------------------------------------------------------------------------
# text output helpers
# ---------------------------------------------------------------------------------------

def hx(v, digits=2):
    return "$%0*X" % (digits, v)


def raw_lines(data, cols=16, indent="    "):
    """.byte / .fill lines for a run of bytes (runs of 8+ equal bytes become .fill)."""
    out = []
    i = 0
    row = []

    def flush():
        if row:
            out.append(indent + ".byte " + ", ".join(hx(b) for b in row))
            del row[:]

    while i < len(data):
        j = i
        while j < len(data) and data[j] == data[i]:
            j += 1
        if j - i >= 8:
            flush()
            out.append(indent + ".fill %d, %s" % (j - i, hx(data[i])))
            i = j
            continue
        row.append(data[i])
        if len(row) == cols:
            flush()
        i += 1
    flush()
    return out


def renamed(name, labels):
    """A label renamed since an older text was extracted (setup/listnames.py LIST_RENAMES):
    a text may refer to either form while the other is the one defined. -> defined name or None."""
    from .listnames import LIST_RENAMES
    for old, new in LIST_RENAMES.items():
        if name == old and new in labels:
            return new
        if name == new and old in labels:
            return old
    return None
