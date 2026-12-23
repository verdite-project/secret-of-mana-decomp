"""Where the pointers of an edited codec range are: `edited_fields` for `build.py --mod` (plugin.py; the hook is described in
toolkit/snesdis/codec/registry.py).

Without it the build compares the old bytes of a range with the new ones, and a pointer between two edits stops it. The codecs
here know better, because a pointer is a name in their text:

  event   the pointer table in front of the scripts of banks C9 and CA
  anim    `.word` / `anim` words and `call` operands that are labels
  setup   words that are labels, and `NAME@XXXX`, a routine of bank C2
  misc    `.word LABEL[+-N]` and the field `list=` of `.fxeffect`

A codec range can also hold pointers that its text writes as numbers and that only db/ knows (`ptrfield` in db/seeds.txt, tables
found by reloc.py). Such a pointer stays at its distance behind the nearest label in front of it, as long as the edit left everything
between the two alone; when it did not, the range gets no answer and the build decides as it does without this module.
"""
import bisect
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
if __name__ == "__main__":
    sys.path[:0] = [HERE, os.path.dirname(HERE)]
from snesdis import profile as gameprofile        # noqa: E402
from snesdis.c816 import to_off                  # noqa: E402


class Layout:
    """One assembled text: `starts` of the codec's ranges, `labels` {name: address}, `image` {address: byte},
    `fields` {address: (address named, "own" | "original")}. Every range begins at its address in the ROM."""

    def __init__(self, starts, labels, image, fields):
        self.starts, self.labels, self.image, self.fields = sorted(starts), labels, image, fields

    def place(self, a):
        """(start of the range, offset) of an address of this layout."""
        s = self.starts[bisect.bisect_right(self.starts, a) - 1]
        return s, a - s


# ---------------------------------------------------------------- the texts
def _texts(names, generated, src):
    """[(file, text)] of the tree; a file it does not have comes from the ROM."""
    out = []
    for f in names:
        p = os.path.join(src, f) if src else None
        if p and os.path.exists(p):
            with open(p, encoding="utf-8") as fh:
                out.append((f, fh.read()))
        else:
            out.append((f, generated[f]))
    return out


def anim(rom, src=None):
    from anim import bank
    generated = bank.extract(rom)[0]
    texts = _texts(list(generated), generated, src)
    image, labels = bank.assemble(texts)
    return Layout([r[0] for r in bank.RANGES], labels, image, {a: (t, "own") for a, t in bank.pointer_fields(texts)})


def _words(item):
    """[(offset in the item, operand)] of the 16-bit operands that may name something."""
    from misc.statements import FX_FIELDS
    from setup.actions import OP_BY_NAME, OPS
    from setup.sprite import BY_NAME, KIND_SIZE
    op, args = item.op, item.args
    if op in (".word", ".rword"):
        return [(2 * k, a) for k, a in enumerate(args)]
    if op == "show":
        return [(0, args[0])]
    if op == "block":
        return [(4, args[4])]
    if op == ".fxeffect":
        given = dict(tok.partition("=")[::2] for tok in args)
        given = {k.strip(): v.strip() for k, v in given.items()}
        out, at = [], 0
        for key, size, kind in FX_FIELDS:
            if kind == "l":
                out.append((at, given[key]))
            at += size
        return out
    kinds = BY_NAME[op][1] if op in BY_NAME else OP_BY_NAME[op][1] if op in OP_BY_NAME else ""
    out, at = [], 1
    for k, a in zip(kinds, args):
        size = KIND_SIZE.get(k, 2)
        if size == 2 and k != "J":                  # J: a distance inside the script
            out.append((at, a))
        at += size
    return out


def _listing(parts, assembler, rom, src):
    from setup.actions import BANK, code_symbols
    from setup.listing import Expr, is_num
    generated = parts.extract(rom)[0]
    image, labels, items = assembler.assemble(_texts(parts.file_names(), generated, src))
    symbols = code_symbols()[0]
    fields = {}
    for it in items:
        if it.op in ("@label", ".org") or not it.size:
            continue
        for at, tok in _words(it):
            tok = tok.strip()
            if is_num(tok):
                continue
            if "@" in tok:
                name, number = tok.split("@", 1)
                fields[it.addr + at] = (symbols.get(name, BANK << 16 | int(number, 16)), "original")
                continue
            e = Expr(tok, it.where)
            if e.label not in labels and e.label in symbols:
                fields[it.addr + at] = (symbols[e.label] + e.value, "original")
            else:
                fields[it.addr + at] = (e.resolve(labels), "own")
    return Layout([r[0] for r in parts.ranges()], labels, image, fields)


def setup(rom, src=None):
    from setup import parts
    return _listing(parts, parts.make_assembler(), rom, src)


def misc(rom, src=None):
    from misc import parts, statements
    from setup.listing import Assembler
    return _listing(parts, Assembler(statements.FORMATS), rom, src)


TEXTS = {"anim": anim, "setup": setup, "misc": misc}


# ---------------------------------------------------------------- the pointers only db/ knows
def _database_fields():
    from snesdis import db as dbmod
    out = {}
    for start, end, size, bank, _file, _line, form in dbmod.DB().ptrfields:
        for a in range(start, end, size):
            out[a] = (size, bank, form)
    return out


def _carry(old, new, a, size, known, data, start):
    """The offset in `data` (the new bytes of the range at `start`) of the pointer at address a of the original, or None."""
    names = sorted((t, n) for n, t in old.labels.items() if start <= t <= a and n in new.labels and new.place(new.labels[n])[0] == start)
    base, at = (names[-1][0], new.labels[names[-1][1]]) if names else (start, start)
    n = at - start + a - base
    if n + size > len(data):
        return None
    pointers = {x + i for x, (s, _b, _f) in known.items() if base <= x <= a for i in range(s)} | {
        x + i for x in old.fields if base <= x <= a for i in range(2)}
    same = all(x in pointers or old.image.get(x) == data[at - start + x - base] for x in range(base, a + size))
    return n if same else None


class Edited:
    """The answers for one build: each text is assembled once from the ROM and once from the tree."""

    def __init__(self):
        self.key, self.layouts, self.known = None, {}, None

    def __call__(self, codec, address, data, tree):
        if codec == "event":
            return event_table(address, data)
        if codec not in TEXTS:
            return None
        if self.key != tree:
            self.key, self.layouts = tree, {}
        if codec not in self.layouts:
            rom = gameprofile.current().read_rom()
            self.layouts[codec] = TEXTS[codec](rom), TEXTS[codec](rom, os.path.join(tree, codec))
        if self.known is None:
            self.known = _database_fields()
        old, new = self.layouts[codec]
        end = address + len(data)
        out = [(a - address, new.place(t) if kind == "own" else t) for a, (t, kind) in new.fields.items()
               if address <= a < end and new.place(a)[0] == address]
        for a, (size, bank, form) in self.known.items():
            if a not in old.image or old.place(a)[0] != address or a in old.fields:
                continue
            n = _carry(old, new, a, size, self.known, data, address)
            if n is None or size != 2 or form is not None:
                return None
            v = int.from_bytes(data[n:n + 2], "little")
            if v == 0xFFFF or n in {at for at, _t in out}:
                continue
            t = (address >> 16 if bank is None else bank) << 16 | v
            if to_off(t) is None:
                return None
            out.append((n, t))
        return sorted(out, key=lambda f: f[0])


def event_table(address, data):
    """The block begins with one 16-bit address for each event of its bank; the captions have no pointers."""
    from event import script
    for block in script.BLOCKS:
        if address == 0xC00000 | block.offset:
            base = address & 0xFFFF
            return [(at, (address, int.from_bytes(data[at:at + 2], "little") - base)) for at in range(0, 2 * block.entries, 2)]
    return []


# ---------------------------------------------------------------- python tools/formats/edited.py
def check():
    """With an asset tree nobody edited, the answer for each range is what db/ has there: the same pointers, the same targets."""
    from snesdis import show
    from snesdis.c816 import canon, fa
    import codeclabels
    _db, prog, _gen = show.load()
    rom, bad, ranges, total = gameprofile.current().read_rom(), 0, 0, 0
    told = codeclabels.with_codec_packages(Edited())
    for o, e, a in prog.assets:
        got = told(a.codec, canon(o), rom[o:e], os.path.join(HERE, "no-such-tree"))
        if got is None and a.codec not in TEXTS:
            continue
        got = {o + at: to_off(t[0] + t[1] if isinstance(t, tuple) else t) for at, t in got or ()}
        want = {x: prog.ptr_fields[x][1] for x in prog.ptr_field_offs if o <= x < e}
        ranges, total = ranges + 1, total + len(want)
        for x in sorted(set(got) | set(want)):
            if got.get(x) != want.get(x):
                bad += 1
                print("%s %s: db/ has %s, the codec says %s" % (a.codec, fa(canon(x)), *(
                    "no pointer" if t is None else fa(canon(t)) for t in (want.get(x), got.get(x)))))
    print("edited fields: %d pointer(s) in %d range(s), %d problem(s)" % (total, ranges, bad))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(check())
