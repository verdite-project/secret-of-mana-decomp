"""Event script blocks <-> script source text.

A block is: a table of 16-bit pointers (offsets from the start of the bank), then the
scripts.  The source form is line oriented:

    event $123:                      label; fills pointer-table slot $123
        call $0A2                    instruction, operands separated by commas
        if flag($4B) in 0..3: jump $112     conditional guarding the next two bytes
        text "[open] Hello [name 1]!\\n"    text-mode bytes
        wait_button
        credits "STAFF\\n  NAME"            staff-roll block ($7D ... $7E)
        raw 12 34 56                 bytes copied as they are

See docs/formats/event-script.md for the full reference.
"""

import os
import re
from collections import namedtuple

from . import opcodes as O
from . import text as T

Block = namedtuple("Block", "name bank offset size first_id entries")

# The two script blocks of the USA ROM.  `offset` is the file offset, `size` the number
# of bytes that belong to the block (pointer table, scripts, unreferenced tail),
# `entries` the number of pointer-table slots (the scripts start right after the table).
BLOCKS = [
    Block("c9", 0xC9, 0x090000, 0xFD80, 0x000, 1024),
    Block("ca", 0xCA, 0x0A0000, 0xB57C, 0x400, 1537),
]
BLOCK_BY_NAME = {b.name: b for b in BLOCKS}

GROUP = 0x40          # events per source file


class ScriptError(Exception):
    pass


# ======================================================================================
# decoding
# ======================================================================================

def _fmt_operands(code, op, data, pos):
    """-> list of operand strings for the non-conditional instruction at pos."""
    out = []
    p = pos + 1
    for k in op.operands:
        if k == "b":
            out.append("$%02X" % data[p])
            p += 1
        elif k == "w":
            out.append("$%04X" % (data[p] | data[p + 1] << 8))
            p += 2
        elif k == "e":
            out.append("$%03X" % ((code & 7) << 8 | data[p]))
            p += 1
        elif k == "m":
            out.append("$%03X" % ((code & 3) << 8 | data[p]))
            p += 1
    if code == 0x2D and O.op_2d_has_word(data[pos + 1]):
        out.append("$%04X" % (data[p] | data[p + 1] << 8))
    return out


def _fmt_instruction(data, pos):
    code = data[pos]
    op = O.BY_OPCODE[code]
    if code == 0x28:
        if data[pos + 1] == 0:
            return "wait_button"
        return "wait %d" % data[pos + 1]
    if code == 0x32:
        b = data[pos + 2]
        if b & 0x3F == 0:
            return "face $%02X, %d" % (data[pos + 1], b >> 6)
        return "walk $%02X, %d, %d" % (data[pos + 1], b >> 6, b & 0x3F)
    if code in (0x29, 0x2A):
        return "%s $%02X" % (op.name, data[pos + 1])
    if code == 0x30:
        return "set_flag $%02X, %d" % (data[pos + 1], data[pos + 2]) if data[pos + 2] < 16 \
            else "set_flag $%02X, $%02X" % (data[pos + 1], data[pos + 2])
    args = _fmt_operands(code, op, data, pos)
    return op.name + (" " + ", ".join(args) if args else "")


def _fmt_condition(data, pos):
    code = data[pos]
    if code == 0x38:
        return "trigger() == %d" % data[pos + 1]
    if code == 0x3B:
        return "op_3B($%02X)" % data[pos + 1]
    if code == 0x3C:
        return "player_count() == %d" % data[pos + 1]
    if code == 0x42:
        return "flag($%02X) in %d..%d" % (data[pos + 1], data[pos + 2] >> 4, data[pos + 2] & 15)
    return "byte($%02X, $%02X) %s $%02X" % (data[pos + 1], data[pos + 2],
                                            O.BYTE_COND[code], data[pos + 3])


class _Decoder:
    def __init__(self, data, labels, start, limit):
        self.data = data
        self.labels = labels        # offset -> [ids]
        self.pos = start
        self.limit = limit
        self.lines = []             # (offset, kind, text)  kind: 'label' | 'stmt'

    def _label_inside(self, a, b):
        """True if a label lies strictly inside (a, b)."""
        for p in range(a + 1, b):
            if p in self.labels:
                return True
        return False

    def _simple_token(self, pos):
        """Describe one token at pos that is not a conditional: (length, source) or None."""
        d = self.data
        if pos >= self.limit:
            return None
        b = d[pos]
        if b == 0x7D:
            return None
        if b >= 0x50:
            n = T.token_length(d, pos)
            if pos + n > self.limit:
                return None
            return n, 'text "%s"' % T.decode_tokens(d[pos:pos + n])
        if O.BY_OPCODE[b].cond:
            return None
        if pos + 1 >= self.limit and O.BY_OPCODE[b].operands:
            return None
        n = O.length(d, pos)
        if pos + n > self.limit:
            return None
        return n, _fmt_instruction(d, pos)

    def _guard(self, g):
        """Source text of the two guarded bytes at g, or None if they are not whole tokens."""
        if g in self.labels or (g + 1) in self.labels or g + 2 > self.limit:
            return None
        t1 = self._simple_token(g)
        if t1 is None:
            return None
        if t1[0] == 2:
            return t1[1]
        if t1[0] != 1:
            return None
        t2 = self._simple_token(g + 1)
        if t2 is None or t2[0] != 1:
            return None
        return t1[1] + "; " + t2[1]

    def run(self):
        d = self.data
        out = self.lines
        while self.pos < self.limit:
            pos = self.pos
            for ident in self.labels.get(pos, ()):
                out.append((pos, "label", ident))
            b = d[pos]
            if b == 0x7D:                                   # staff-roll block
                end = d.find(b"\x7e", pos + 1, self.limit)
                if end < 0 or self._label_inside(pos, end + 1):
                    out.append((pos, "stmt", "raw %02X" % b))
                    self.pos = pos + 1
                    continue
                out.append((pos, "stmt", 'credits "%s"' % T.decode_credits(d[pos + 1:end])))
                self.pos = end + 1
                continue
            if b >= 0x50:                                   # text run, one display line
                p = pos
                while p < self.limit and d[p] >= 0x50 and d[p] != 0x7D:
                    if p != pos and p in self.labels:
                        break
                    n = T.token_length(d, p)
                    if p + n > self.limit or self._label_inside(p, p + n):
                        break
                    p += n
                    if d[p - n] == T.NEWLINE:
                        break
                if p == pos:                                # truncated control code
                    out.append((pos, "stmt", "raw %02X" % b))
                    self.pos = pos + 1
                    continue
                out.append((pos, "stmt", 'text "%s"' % T.decode_tokens(d[pos:p])))
                self.pos = p
                continue
            op = O.BY_OPCODE[b]
            n = O.length(d, pos) if pos + 1 < self.limit or not op.operands else 99
            if pos + n > self.limit or self._label_inside(pos, pos + n):
                out.append((pos, "stmt", "raw %02X" % b))
                self.pos = pos + 1
                continue
            if op.cond:
                cond = _fmt_condition(d, pos)
                guard = self._guard(pos + n)
                if guard is None:
                    out.append((pos, "stmt", "if %s:" % cond))
                    self.pos = pos + n
                else:
                    out.append((pos, "stmt", "if %s: %s" % (cond, guard)))
                    self.pos = pos + n + 2
                continue
            out.append((pos, "stmt", _fmt_instruction(d, pos)))
            self.pos = pos + n
        return out


def _script_end(data, start, size):
    """Offset just past the last referenced script: the last event runs to its first
    `end` opcode that is not skipped over by a conditional."""
    dec = _Decoder(data, {}, start, size)
    pos = start
    while pos < size:
        b = data[pos]
        if b == 0x7D:
            e = data.find(b"\x7e", pos + 1, size)
            if e < 0:
                return size
            pos = e + 1
        elif b >= 0x50:
            pos += T.token_length(data, pos)
        else:
            if b == 0x00:
                return pos + 1
            n = O.length(data, pos)
            if O.BY_OPCODE[b].cond:
                n += 2
            pos += n
    return size


def _annotate_choices(lines, data, end):
    """Add a comment to the 2-byte slots that follow a [choose] code: the first is taken
    when the player cancels, the others belong to the options in order."""
    out = []
    count = 0
    pending = []
    stmts = [i for i, l in enumerate(lines) if l[1] == "stmt"]
    next_pos = {}
    for k, i in enumerate(stmts):
        next_pos[i] = lines[stmts[k + 1]][0] if k + 1 < len(stmts) else end
    for i, (pos, kind, val) in enumerate(lines):
        if kind != "stmt":
            pending = []
            out.append((pos, kind, val))
            continue
        size = next_pos[i] - pos
        if val.startswith('text "'):
            pending = []
            p = pos
            while p < pos + size:
                b = data[p]
                if b == 0x58:
                    count = 0
                elif b == 0x5A:
                    count += 1
                elif b == 0x5B:
                    pending = ["cancel"] + ["option %d" % (k + 1) for k in range(count)]
                    count = 0
                p += T.token_length(data, p)
        elif pending and size == 2 and not val.startswith("if "):
            val = "%-28s # %s" % (val, pending.pop(0))
        else:
            pending = []
        out.append((pos, kind, val))
    return out


def decode_block(rom, blk):
    """-> (config text, [(file name, text)]) for one block."""
    data = rom[blk.offset:blk.offset + blk.size]
    entries = blk.entries
    first = 2 * entries
    if first > blk.size:
        raise ScriptError("%s: bad pointer table" % blk.name)
    ptrs = [data[2 * i] | data[2 * i + 1] << 8 for i in range(entries)]
    labels = {}
    for i, p in enumerate(ptrs):
        if not first <= p < blk.size:
            raise ScriptError("%s: pointer %d out of range" % (blk.name, i))
        labels.setdefault(p, []).append(blk.first_id + i)
    last = max(ptrs)
    script_end = _script_end(data, last, blk.size)
    lines = _annotate_choices(_Decoder(data, labels, first, script_end).run(), data, script_end)

    files = []
    used = set()
    cur = None
    for pos, kind, val in lines:
        if kind == "label":
            if cur is None or (val % GROUP == 0 and cur[2]):
                name = "%03X.evs" % (val - val % GROUP)
                k = 2
                while name in used:               # only when ids are not in ROM order
                    name = "%03X_%d.evs" % (val - val % GROUP, k)
                    k += 1
                used.add(name)
                cur = [name, [], False]
                files.append(cur)
            cur[1].append("")
            cur[1].append("event $%03X:" % val)
        else:
            if cur is None:           # bytes before the first label
                cur = ["head.evs", [], False]
                files.append(cur)
            cur[1].append("    " + val)
            cur[2] = True
    if script_end < blk.size:
        tail = ["# bytes after the last referenced script; no pointer leads here"]
        for i in range(script_end, blk.size, 16):
            tail.append("    raw " + " ".join("%02X" % c for c in data[i:min(i + 16, blk.size)]))
        files.append(["tail.evs", tail, True])

    out_files = []
    for name, body, _ in files:
        header = "# Secret of Mana (USA) event script, block %s -- generated by " \
                 "tools/formats/event/cli.py extract\n" % blk.name
        out_files.append((name, header + "\n".join(body).lstrip("\n") + "\n"))
    cfg = [
        "# event script block; `python tools/formats/event/cli.py build` reads this",
        "block %s" % blk.name,
        "bank $%02X" % blk.bank,
        "size $%04X" % blk.size,
        "first_id $%03X" % blk.first_id,
        "entries %d" % entries,
    ] + ["file %s" % name for name, _ in out_files]
    return "\n".join(cfg) + "\n", out_files


# ======================================================================================
# encoding
# ======================================================================================

def _num(s):
    s = s.strip()
    try:
        if s.startswith("$"):
            return int(s[1:], 16)
        return int(s, 10)
    except ValueError:
        raise ScriptError("bad number %r" % s)


def _split_outside_quotes(line, sep):
    parts = []
    cur = []
    inq = False
    for c in line:
        if c == '"':
            inq = not inq
        if c == sep and not inq:
            parts.append("".join(cur))
            cur = []
        else:
            cur.append(c)
    parts.append("".join(cur))
    return parts


def _quoted(arg, what):
    arg = arg.strip()
    if len(arg) < 2 or arg[0] != '"' or arg[-1] != '"':
        raise ScriptError("%s needs a quoted string" % what)
    return arg[1:-1]


_RE_FLAG = re.compile(r"^flag\((.+)\)\s+in\s+(\S+?)\.\.(\S+)$")
_RE_BYTE = re.compile(r"^byte\((.+),(.+)\)\s*(>=|<=|!=|==|&|\|)\s*(\S+)$")
_RE_TRIGGER = re.compile(r"^trigger\(\)\s*==\s*(\S+)$")
_RE_PARTY = re.compile(r"^player_count\(\)\s*==\s*(\S+)$")
_RE_3B = re.compile(r"^op_3B\((.+)\)$")


def _byte(v, what):
    if not 0 <= v <= 0xFF:
        raise ScriptError("%s out of range: %d" % (what, v))
    return v


def _encode_condition(cond):
    cond = cond.strip()
    m = _RE_FLAG.match(cond)
    if m:
        lo, hi = _num(m.group(2)), _num(m.group(3))
        if not (0 <= lo <= 15 and 0 <= hi <= 15):
            raise ScriptError("flag range bounds must be 0..15")
        return bytes([0x42, _byte(_num(m.group(1)), "flag"), lo << 4 | hi])
    m = _RE_BYTE.match(cond)
    if m:
        return bytes([O.BYTE_COND_OPCODE[m.group(3)], _byte(_num(m.group(1)), "actor"),
                      _byte(_num(m.group(2)), "offset"), _byte(_num(m.group(4)), "value")])
    m = _RE_TRIGGER.match(cond)
    if m:
        return bytes([0x38, _byte(_num(m.group(1)), "value")])
    m = _RE_PARTY.match(cond)
    if m:
        return bytes([0x3C, _byte(_num(m.group(1)), "value")])
    m = _RE_3B.match(cond)
    if m:
        return bytes([0x3B, _byte(_num(m.group(1)), "value")])
    raise ScriptError("cannot parse condition %r" % cond)


def _encode_statement(stmt):
    stmt = stmt.strip()
    if not stmt:
        raise ScriptError("empty statement")
    m = re.match(r"^(\w+)\s*(.*)$", stmt, re.S)
    if not m:
        raise ScriptError("cannot parse %r" % stmt)
    name, rest = m.group(1), m.group(2).strip()
    if name == "text":
        return T.encode_string(_quoted(rest, "text"))
    if name == "credits":
        return b"\x7d" + T.encode_credits(_quoted(rest, "credits")) + b"\x7e"
    if name == "raw":
        try:
            return bytes(int(x.lstrip("$"), 16) for x in rest.replace(",", " ").split())
        except ValueError:
            raise ScriptError("bad raw bytes %r" % rest)
    args = [a for a in (x.strip() for x in rest.split(","))] if rest else []
    if name == "wait_button":
        if args:
            raise ScriptError("wait_button takes no operands")
        return b"\x28\x00"
    if name in ("walk", "face"):
        if len(args) != (3 if name == "walk" else 2):
            raise ScriptError("usage: walk ACTOR, DIRECTION, COUNT / face ACTOR, DIRECTION")
        d = _num(args[1])
        n = _num(args[2]) if name == "walk" else 0
        if not (0 <= d <= 3 and 0 <= n <= 0x3F):
            raise ScriptError("%s: direction 0..3, count 0..63" % name)
        return bytes([0x32, _byte(_num(args[0]), "actor"), d << 6 | n])
    op = O.BY_NAME.get(name)
    if op is None:
        raise ScriptError("unknown instruction %r" % name)
    vals = [_num(a) for a in args]
    kinds = op.operands
    if op.first == 0x2D and vals and O.op_2d_has_word(vals[0]):
        kinds = kinds + "w"
    if len(vals) != len(kinds):
        raise ScriptError("%s takes %d operand(s), got %d" % (name, len(kinds), len(vals)))
    code = op.first
    out = bytearray([code])
    for k, v in zip(kinds, vals):
        if k == "b":
            out.append(_byte(v, "operand of " + name))
        elif k == "w":
            if not 0 <= v <= 0xFFFF:
                raise ScriptError("word operand of %s out of range" % name)
            out += bytes([v & 0xFF, v >> 8])
        elif k == "e":
            if not 0 <= v <= 0x7FF:
                raise ScriptError("event id out of range in %s" % name)
            out[0] = code | v >> 8
            out.append(v & 0xFF)
        elif k == "m":
            if not 0 <= v <= 0x3FF:
                raise ScriptError("map id out of range in %s" % name)
            out[0] = code | v >> 8
            out.append(v & 0xFF)
    return bytes(out)


_RE_LABEL = re.compile(r"^event\s+(\$[0-9A-Fa-f]+|\d+)\s*:$")
_RE_IF = re.compile(r'^if\s+((?:[^":]|"[^"]*")*):(.*)$', re.S)


def _remove_comment(line):
    """Comments start with '#' outside a string and run to the end of the line."""
    inq = False
    for i, c in enumerate(line):
        if c == '"':
            inq = not inq
        elif c == "#" and not inq:
            return line[:i].rstrip()
    return line.rstrip()


def assemble_lines(lines, where="<input>"):
    """-> list of ('label', id) / ('bytes', bytes) items."""
    items = []
    for ln, raw in enumerate(lines, 1):
        line = _remove_comment(raw).strip()
        if not line:
            continue
        try:
            m = _RE_LABEL.match(line)
            if m:
                items.append(("label", _num(m.group(1))))
                continue
            m = _RE_IF.match(line)
            if m:
                items.append(("bytes", _encode_condition(m.group(1))))
                guard = m.group(2).strip()
                if guard:
                    g = b"".join(_encode_statement(s) for s in _split_outside_quotes(guard, ";"))
                    if len(g) != 2:
                        raise ScriptError("an `if` guards exactly 2 bytes; this guard is %d "
                                          "byte(s)" % len(g))
                    items.append(("bytes", g))
                continue
            for s in _split_outside_quotes(line, ";"):
                items.append(("bytes", _encode_statement(s)))
        except (ScriptError, T.TextError) as e:
            raise ScriptError("%s:%d: %s" % (where, ln, e))
    return items


def parse_config(text):
    cfg = {"files": []}
    for line in text.splitlines():
        line = line.split("#")[0].strip()
        if not line:
            continue
        key, _, val = line.partition(" ")
        val = val.strip()
        if key == "file":
            cfg["files"].append(val)
        elif key == "block":
            cfg["block"] = val
        elif key in ("bank", "size", "first_id", "entries"):
            cfg[key] = _num(val)
        else:
            raise ScriptError("unknown config key %r" % key)
    for k in ("block", "bank", "size", "first_id", "entries"):
        if k not in cfg:
            raise ScriptError("config is missing %r" % k)
    return cfg


def encode_block(cfg, read_file):
    """cfg: parsed config; read_file(name) -> text.  Returns the block bytes."""
    entries = cfg["entries"]
    first_id = cfg["first_id"]
    body = bytearray()
    base = 2 * entries
    where = {}
    for name in cfg["files"]:
        for kind, val in assemble_lines(read_file(name).splitlines(), name):
            if kind == "label":
                if val in where:
                    raise ScriptError("%s: event $%03X defined twice" % (name, val))
                if not first_id <= val < first_id + entries:
                    raise ScriptError("%s: event $%03X is outside this block's table "
                                      "($%03X-$%03X)" % (name, val, first_id,
                                                         first_id + entries - 1))
                where[val] = base + len(body)
            else:
                body += val
    out = bytearray()
    for i in range(entries):
        ident = first_id + i
        if ident not in where:
            raise ScriptError("block %s: event $%03X has no label" % (cfg["block"], ident))
        p = where[ident]
        if p > 0xFFFF:
            raise ScriptError("block %s: event $%03X lies beyond the bank" % (cfg["block"], ident))
        out += bytes([p & 0xFF, p >> 8])
    out += body
    size = cfg["size"]
    # tools/build.py --mod sets SOM_MOD=1: a block may then grow past its range (the build
    # moves what follows and reports it); a shorter block is still padded to the range.
    if len(out) > size and os.environ.get("SOM_MOD") != "1":
        raise ScriptError("block %s is %d bytes, %d more than the $%04X available"
                          % (cfg["block"], len(out), len(out) - size, size))
    if len(out) < size:
        out += bytes(size - len(out))
    return bytes(out)
