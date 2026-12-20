"""Scripted-object records, action lists and action scripts (object's third interpreter).

Readers (docs/formats/action-scripts.md):
    SetupObj_SpawnFromRecord C2:3438   record n = C2:(D0:BC34[n]), 13 words
    ScriptedObj_RunNextAction C2:3561  list bytes, $FF ends a list
    ScriptedObj_RunAction    C2:377A   script = actionTable[action]; ActionOp_Handlers C2:37CC

Sections claimed (data in the code maps of field / bosses, see bank RANGES below):
    C2:D080-D3F9, C2:D451-EFBE, C2:F00C-F19C   one block per boss: record, extra state table,
                                              lists, action table, scripts
    D0:BC34-BC52                               the 15 record addresses
    DC:E000-E800                               constant pool of the boss routines (list tables,
                                              speeds, ...); list addresses become labels

Routine words (record words 2-5, 10, extra state tables, operands of ops $02-$04 and $10) are
written with the routine's name from db/modules/*/labels.txt when it has one.  The codec
resolves names to the routine's address in the original layout; to make them follow a moved
routine, the build needs the `ptrfield` lines printed by `cli.py ptrfields`.
"""

import collections
import glob
import os

from .listing import Expr, Format, ListingError, byte_val, fa, hx, num, raw_lines, word_bytes
from .listnames import LIST_NAMES
from .pooltables import spans as _pool_spans
from .pooltables import LIST_TABLE_SPLIT_NAMES


def pool_spans(s, e):
    """The pool tables inside s..e (the whole pool range in the original layout)."""
    return [t for t in _pool_spans() if s <= t[0] < e]


def pool_list_targets(rom):
    """Bank C2 addresses that the `lists` tables of the pool hold (they are list starts)."""
    out = set()
    for ts, te, _n, kind, _c in _pool_spans():
        if kind != "lists":
            continue
        for q in range(ts, te - 1, 2):
            o = off(q)
            v = rom[o] | rom[o + 1] << 8
            if v:
                out.add(BANK << 16 | v)
    return out

RECORD_TABLE = 0xD0BC34
RECORD_COUNT = 15
BANK = 0xC2
RECORD_WORDS = 13
FIELDS = ["flags", "drawFlags", "initRoutine", "idleRoutine", "decideRoutine", "hitRoutine",
          "startList", "hitList", "actionTable", "shadowSize", "deathRoutine", "centerYOffset",
          "extraStates"]
CODE_FIELDS = (2, 3, 4, 5, 10)

# op -> (mnemonic, operand kinds): w word, C routine word, b byte, s signed byte, G goto label
OPS = {
    0x00: ("sprite", "w"),
    0x01: ("speeds", "wwwwww"),
    0x02: ("mover", "C"),
    0x03: ("stepper", "C"),
    0x04: ("until", "C"),
    0x05: ("duration", "w"),
    0x06: ("hflip_on", ""),
    0x07: ("vflip_on", ""),
    0x08: ("hflip_toggle", ""),
    0x09: ("vflip_toggle", ""),
    0x0A: ("hflip_off", ""),
    0x0B: ("vflip_off", ""),
    0x0C: ("attack_record", "w"),
    0x0D: ("shadow", "w"),
    0x0E: ("cast", "w"),
    0x0F: ("projectile", "bss"),
    0x10: ("call", "C"),
    0x11: ("poke", "ww"),
    0x12: ("engine_anim", "w"),
    0x13: ("load_attack", "w"),
    0x14: ("sfx", "w"),
    0x15: ("goto", "G"),
}
OP_BY_NAME = {v[0]: (k, v[1]) for k, v in OPS.items()}
KSIZE = {"w": 2, "C": 2, "b": 1, "s": 1, "G": 2}


def op_size(code):
    return 1 + sum(KSIZE[k] for k in OPS[code][1])


def off(a):
    return ((a >> 16) & 0x3F) << 16 | (a & 0xFFFF)


def s8(v):
    return v - 256 if v >= 128 else v


# ---------------------------------------------------------------------------------------
# routine names of the database (the original addresses)
# ---------------------------------------------------------------------------------------

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))


def code_symbols():
    """name -> address and address -> name for routine labels of bank C2.

    `entry` labels count too (a second way into a routine): BitingLizard_ExtraStates state 5
    is BitingLizard_DeathWaitKill, the fall-through half of BitingLizard_DeathStart; written
    as a number it did not follow a moved routine (reloc5: the spells job crashed in a
    rotated build). A routine name wins where both name one address."""
    dbdir = os.environ.get("SOM_DB", os.path.join(ROOT, "db"))
    by_name, by_addr = {}, {}
    entries = []
    for path in sorted(glob.glob(os.path.join(dbdir, "modules", "*", "labels.txt"))):
        with open(path, encoding="utf-8") as f:
            for line in f:
                t = line.split("#", 1)[0].split()
                if len(t) >= 3 and t[1] == "entry":
                    entries.append(t)
                if len(t) < 3 or t[1] != "routine":
                    continue
                try:
                    a = int(t[0].replace(":", "").lstrip("$"), 16)
                except ValueError:
                    continue
                if a >> 16 != BANK:
                    continue
                by_name[t[2]] = a
                by_addr.setdefault(a, t[2])
    for t in entries:
        try:
            a = int(t[0].replace(":", "").lstrip("$"), 16)
        except ValueError:
            continue
        if a >> 16 != BANK:
            continue
        by_name.setdefault(t[2], a)
        by_addr.setdefault(a, t[2])
    return by_name, by_addr


def resolve_word(tok, symbols, labels, where):
    """A word operand.  `NAME@XXXX` names a routine of bank C2 and keeps its address as a
    fallback: the name wins while db/modules has it (so the word follows a renamed-in-place or
    moved routine), the address is used once the name has gone (a rename by a code owner)."""
    if "@" in tok:
        name, lit = tok.split("@", 1)
        if name in symbols:
            return symbols[name] & 0xFFFF
        try:
            return int(lit, 16) & 0xFFFF
        except ValueError:
            raise ListingError("%s: bad routine word %r" % (where, tok))
    e = Expr(tok, where)
    if e.label is not None and e.label not in labels and e.label in symbols:
        return (symbols[e.label] + e.value) & 0xFFFF
    return e.word(labels)


# =======================================================================================
# statements
# =======================================================================================

class ActionFormat(Format):
    STATEMENTS = set(OP_BY_NAME) | {"stop", "acts"}

    def __init__(self):
        self.symbols = code_symbols()[0]

    def resolve(self, tok, labels, where):
        return resolve_word(tok, self.symbols, labels, where)

    def size(self, it):
        if it.op == "stop":
            return 1
        if it.op == "acts":
            return len(it.args)
        return op_size(OP_BY_NAME[it.op][0])

    def encode(self, it, labels):
        w = it.where
        if it.op == "stop":
            return b"\xFF"
        if it.op == "acts":
            out = bytearray()
            for t in it.args:
                out.append(0xFF if t == "end" else byte_val(num(t, w, 0, 254), w))
            return bytes(out)
        code, kinds = OP_BY_NAME[it.op]
        if len(it.args) != len(kinds):
            raise ListingError("%s: %s takes %d operand(s)" % (w, it.op, len(kinds)))
        out = bytearray([code])
        for k, t in zip(kinds, it.args):
            if k == "b":
                out.append(byte_val(num(t, w, 0, 255), w))
            elif k == "s":
                out.append(byte_val(num(t, w, -128, 127), w))
            else:
                out += word_bytes(self.resolve(t, labels, w), w)
        return bytes(out)


class SymbolWordFormat(Format):
    """`.rword V, ...`: words that may name a routine of bank C2 (see ActionFormat)."""
    STATEMENTS = {".rword"}

    def __init__(self):
        self.symbols = code_symbols()[0]

    def size(self, it):
        return 2 * len(it.args)

    def encode(self, it, labels):
        out = bytearray()
        for t in it.args:
            out += word_bytes(resolve_word(t, self.symbols, labels, it.where), it.where)
        return bytes(out)


EXTRA_FORMATS = [ActionFormat, SymbolWordFormat]

# =======================================================================================
# ranges and analysis
# =======================================================================================

RANGES = [
    (0xC2D080, 0xC2D3F9, "actions_a", "Mantis_Record",
     "scripted-object records 0 and 2: record, lists, action table, scripts (C2:3438, C2:377A)", "act"),
    (0xC2D451, 0xC2EFBE, "actions_b", "KettleKin_Record",
     "scripted-object records 6, 1, 14, 12, 5, 3, 9, 13, 4, 8, 7, 10 (C2:3438, C2:377A)", "act"),
    (0xC2F00C, 0xC2F19C, "actions_c", "Dragon_Record",
     "scripted-object record 11 (C2:3438, C2:377A)", "act"),
    (0xD0BC34, 0xD0BC52, "record_table", "ScriptedObj_Records",
     "15 record addresses in bank C2 (SetupObj_SpawnFromRecord C2:3438)", "rectab"),
    (0xDCE000, 0xDCE800, "boss_pool", "ScriptedObj_ConstPool",
     "constant tables of the boss routines (bosses): action-list tables, speeds, ...", "pool"),
]
FILES = [
    # _v2 (codecnames): lists and script tails are labelled with names (listnames.py) instead of
    # objN_list_XXXX / act_XXXX, so a text of the older form is not picked up by name
    ("actions_v2.txt", [0xD0BC34, 0xC2D080, 0xC2D451, 0xC2F00C]),
    # _v3 (pool): the pool is written table by table under the names of pooltables.py
    ("boss_pool_v3.txt", [0xDCE000]),
]


def section_end(a):
    for r in RANGES:
        if r[0] <= a < r[1]:
            return r[1]
    return None


class Model:
    def __init__(self, rom):
        self.rom = rom
        self.recs = [self.w(RECORD_TABLE + 2 * i) | BANK << 16 for i in range(RECORD_COUNT)]
        self.blocks = []        # dicts per record, sorted by address
        self.scripts = {}       # instr address -> op
        self.goto_targets = set()
        self.script_starts = set()
        self.list_refs = collections.defaultdict(set)
        self.issues = []
        self._blocks()

    def b(self, a):
        return self.rom[off(a)]

    def w(self, a):
        o = off(a)
        return self.rom[o] | self.rom[o + 1] << 8

    def _blocks(self):
        order = sorted(range(RECORD_COUNT), key=lambda i: self.recs[i])
        for k, i in enumerate(order):
            r = self.recs[i]
            end = section_end(r)
            nxt = self.recs[order[k + 1]] if k + 1 < len(order) else None
            if nxt is not None and nxt < end:
                end = nxt
            words = [self.w(r + 2 * j) for j in range(RECORD_WORDS)]
            table = BANK << 16 | words[8]
            # entries until the lowest script address (all tables are followed by their scripts)
            ents = []
            lo = end
            p = table
            while p < lo and p + 2 <= end:
                e = self.w(p)
                ents.append(e)
                if table < (BANK << 16 | e) < lo:
                    lo = BANK << 16 | e
                p += 2
            tend = table + 2 * len(ents)
            ext = BANK << 16 | words[12] if words[12] else None
            lists_start = r + 2 * RECORD_WORDS
            ext_n = 0
            if ext:
                if ext != lists_start:
                    self.issues.append("record %d: extra state table not right after the record" % i)
                first_list = min(BANK << 16 | words[6], BANK << 16 | words[7] if words[7] else table)
                ext_n = (first_list - ext) // 2
                lists_start = ext + 2 * ext_n
            for j in (6, 7):
                if words[j]:
                    self.list_refs[BANK << 16 | words[j]].add("record %d word %d" % (i, j))
            blk = dict(index=i, rec=r, words=words, ext=ext, ext_n=ext_n, lists=(lists_start, table),
                       table=table, entries=ents, scripts=(tend, end))
            self.blocks.append(blk)
            for e in ents:
                self._walk(BANK << 16 | e, end, i)

    def _walk(self, a, end, i):
        self.script_starts.add(a)
        n = 0
        while True:
            if not (0xC2D080 <= a < 0xC30000):
                self.issues.append("record %d: script runs to %s" % (i, fa(a)))
                return
            c = self.b(a)
            if a in self.scripts:
                return
            if c == 0xFF:
                self.scripts[a] = 0xFF
                return
            if c not in OPS:
                self.issues.append("record %d: bad op $%02X at %s" % (i, c, fa(a)))
                return
            self.scripts[a] = c
            if c == 0x15:
                t = BANK << 16 | self.w(a + 1)
                self.goto_targets.add(t)
                a = t
                n += 1
                if n > 100:
                    return
                continue
            a += op_size(c)


# =======================================================================================
# text
# =======================================================================================

class Writer:
    def __init__(self, model, code_names, immediates):
        self.m = model
        self.code_names = code_names
        self.names = {}
        self.report = collections.Counter()
        self.ptrfields = []          # (address, bank) of pointer words written as names/labels
        self.immediates = immediates
        self.list_addrs = set()      # list starts (labelled from LIST_NAMES or objN_list_XXXX)
        self._names()

    def _names(self):
        m = self.m
        for blk in m.blocks:
            i = blk["index"]
            self.names[blk["rec"]] = "obj%d_record" % i
            if blk["ext"]:
                self.names[blk["ext"]] = "obj%d_extra_states" % i
            self.names[blk["table"]] = "obj%d_actions" % i
            for n, e in enumerate(blk["entries"]):
                a = BANK << 16 | e
                if blk["scripts"][0] <= a < blk["scripts"][1]:
                    self.names.setdefault(a, "obj%d_act_%02X" % (i, n))
            # lists: every list start in the list area, plus referenced addresses
            s, e = blk["lists"]
            p = s
            starts = {s}
            for q in range(s, e):
                if m.b(q) == 0xFF and q + 1 < e:
                    starts.add(q + 1)
            refs = {a for a in m.list_refs if s <= a < e} | {a for a in self.immediates if s <= a < e}
            for a in sorted(starts | refs):
                self.names.setdefault(a, LIST_NAMES.get(a) or "obj%d_list_%04X" % (i, a & 0xFFFF))
                self.list_addrs.add(a)
        for t in m.goto_targets:
            if t not in self.names:
                self.names[t] = LIST_NAMES.get(t) or "act_%04X" % (t & 0xFFFF)

    def code_word(self, addr_of_word, v):
        a = BANK << 16 | v
        n = self.code_names.get(a)
        if v and n:
            self.ptrfields.append((addr_of_word, BANK))
            return "%s@%04X" % (n, v)
        if v:
            self.report["routine words without a name"] += 1
        return hx(v, 4)

    def data_word(self, addr_of_word, v, bank=BANK):
        a = bank << 16 | v
        n = self.names.get(a)
        if n:
            self.ptrfields.append((addr_of_word, bank))
            return n
        return hx(v, 4) if v else "0"

    def op_text(self, a):
        m = self.m
        c = m.b(a)
        if c == 0xFF:
            return "    stop", 1
        name, kinds = OPS[c]
        ops = []
        p = a + 1
        for k in kinds:
            if k == "b":
                ops.append(hx(m.b(p)))
                p += 1
            elif k == "s":
                ops.append(str(s8(m.b(p))))
                p += 1
            elif k == "C":
                ops.append(self.code_word(p, m.w(p)))
                p += 2
            elif k == "G":
                ops.append(self.data_word(p, m.w(p)))
                p += 2
            else:
                ops.append(hx(m.w(p), 4))
                p += 2
        return "    %s%s" % (name, (" " + ", ".join(ops)) if ops else ""), op_size(c)

    def heuristic(self, a, end):
        m = self.m
        out = []
        p = a
        while p < end:
            c = m.b(p)
            if c == 0xFF:
                n = 1
            elif c in OPS:
                n = op_size(c)
            else:
                break
            if p + n > end:
                break
            out.append(p)
            p += n
        return out, p

    def block_lines(self, blk):
        m = self.m
        i = blk["index"]
        L = ["", "; ---- scripted object %d ----" % i, "%s:" % self.names[blk["rec"]]]
        for j, v in enumerate(blk["words"]):
            q = blk["rec"] + 2 * j
            if j in CODE_FIELDS:
                tok = self.code_word(q, v) if v else "0"
            elif j in (6, 7, 8, 12):
                tok = self.data_word(q, v)
            elif j == 11:
                tok = str(v - 0x10000 if v >= 0x8000 else v)
            else:
                tok = hx(v, 4)
            L.append("    .rword %-28s ; %2d %s" % (tok, j, FIELDS[j]))
        if blk["ext"]:
            L.append("%s:" % self.names[blk["ext"]])
            for k in range(blk["ext_n"]):
                q = blk["ext"] + 2 * k
                L.append("    .rword %-28s ; state %d" % (self.code_word(q, m.w(q)), 4 + k))
        s, e = blk["lists"]
        p = s
        row = []
        while p < e:
            if p in self.names and p != s or (p == s):
                if row:
                    L.append("    acts " + ", ".join(row))
                    row = []
                L.append("%s:" % self.names[p])
            v = m.b(p)
            row.append("end" if v == 0xFF else str(v))
            if v == 0xFF:
                L.append("    acts " + ", ".join(row))
                row = []
            p += 1
        if row:
            L.append("    acts " + ", ".join(row))
            self.report["lists without an end"] += 1
        L.append("%s:" % self.names[blk["table"]])
        for n, ent in enumerate(blk["entries"]):
            q = blk["table"] + 2 * n
            L.append("    .word %-24s ; action $%02X" % (self.data_word(q, ent), n))
        s, e = blk["scripts"]
        p = s
        while p < e:
            if p in m.scripts:
                if p in self.names:
                    L.append("%s:" % self.names[p])
                t, n = self.op_text(p)
                L.append(t)
                p += n
                continue
            nxt = min([a for a in m.scripts if p < a < e] + [e])
            h, stop = self.heuristic(p, nxt)
            if h:
                L.append("    ; not reached from an action table (decoded as script)")
                for q in h:
                    if q in self.names:
                        L.append("%s:" % self.names[q])
                    L.append(self.op_text(q)[0])
                self.report["unreached script bytes, decoded"] += stop - p
            if stop < nxt:
                # a trailing table of action-list addresses (read by a boss routine)
                lists = self.list_addrs
                t = nxt
                while t - 2 >= stop and (BANK << 16 | m.w(t - 2)) in lists:
                    t -= 2
                if nxt - t < 4:
                    t = nxt
                if stop < t:
                    L.append("    ; not reached")
                    L += raw_lines(m.rom[off(stop):off(t)])
                    self.report["unreached bytes, raw"] += t - stop
                if t < nxt:
                    if t not in self.names:
                        self.names[t] = "list_table_%04X" % (t & 0xFFFF)
                    L.append("%s:   ; action-list addresses" % self.names[t])
                    # a reader that enters the table in the middle gets a label there
                    # (pooltables.LIST_TABLE_SPLITS); rows break at it
                    cuts = [t] + [a for a in sorted(LIST_TABLE_SPLIT_NAMES) if t < a < nxt and not (a - t) % 2] + [nxt]
                    for c0, c1 in zip(cuts, cuts[1:]):
                        if c0 != t:
                            L.append("%s:" % LIST_TABLE_SPLIT_NAMES[c0])
                        toks = [self.data_word(q, m.w(q)) for q in range(c0, c1, 2)]
                        for k in range(0, len(toks), 4):
                            L.append("    .word " + ", ".join(toks[k:k + 4]))
                    self.report["list address tables in script areas"] += 1
            p = nxt
        return L

    def section_act(self, s, e):
        L = [".org %s" % fa(s)]
        p = s
        for blk in sorted(self.m.blocks, key=lambda b: b["rec"]):
            if not s <= blk["rec"] < e:
                continue
            if p < blk["rec"]:
                L.append("    ; before the first record")
                L += raw_lines(self.m.rom[off(p):off(blk["rec"])])
            L += self.block_lines(blk)
            p = blk["scripts"][1]
        if p < e:
            L.append("    ; after the last block")
            L += raw_lines(self.m.rom[off(p):off(e)])
        return L

    def section_rectab(self, s, e):
        L = [".org %s" % fa(s)]
        for i in range((e - s) // 2):
            q = s + 2 * i
            L.append("    .word %-20s ; record %d" % (self.data_word(q, self.m.w(q)), i))
        return L

    def section_pool(self, s, e):
        """The tables of pooltables.POOL_TABLES, each under its label: list and routine words as
        names (pointer fields, bank C2), the rest as words or bytes."""
        m = self.m
        L = [".org %s" % fa(s)]
        for ts, te, name, kind, note in pool_spans(s, e):
            L.append("")
            if name:
                L.append("%s:   ; %s" % (name, note))
            else:
                L.append("    ; %s" % note)
            if kind in ("lists", "code", "words") and (te - ts) % 2 == 0:
                toks = []
                for q in range(ts, te, 2):
                    v = m.w(q)
                    if kind == "lists":
                        tok = self.data_word(q, v)
                        if v and tok.startswith("$"):
                            self.report["pool list words without a list label"] += 1
                            self.m.issues.append("pool %s: $%04X is not a list start" % (fa(q), v))
                        else:
                            self.report["pool list addresses"] += bool(v)
                    elif kind == "code":
                        tok = self.code_word(q, v) if v else "0"
                        self.report["pool routine addresses"] += bool(v)
                    else:
                        tok = hx(v, 4)
                    toks.append(tok)
                per = 4 if kind != "words" else 8
                for k in range(0, len(toks), per):
                    stmt = ".rword" if kind == "code" else ".word"
                    L.append("    %s %s" % (stmt, ", ".join(toks[k:k + per])))
                continue
            if kind in ("lists", "code", "words"):
                self.m.issues.append("pool %s %s: odd length %d" % (fa(ts), name, te - ts))
            for k in range(ts, te, 16):
                chunk = m.rom[off(k):off(min(te, k + 16))]
                L.append("    .byte " + ", ".join(hx(v) for v in chunk))
        return L


def extract(rom, immediates=None):
    m = Model(rom)
    _, by_addr = code_symbols()
    w = Writer(m, by_addr, set(immediates or ()) | pool_list_targets(rom))
    texts = {}
    by_start = {r[0]: r for r in RANGES}
    for fname, starts in FILES:
        L = ["; Scripted objects (bank C2 bosses): records, action lists (`acts`, `end` = $FF),",
             "; action tables and action scripts.  Format: docs/formats/action-scripts.md"] \
            if fname == "actions_v2.txt" else \
            ["; Constant pool of the boss routines (DC:E000-E7FF), one label per table (named after the",
             "; routine that reads it, tools/formats/setup/pooltables.py).  Action-list and routine words",
             "; are written as names.  Format: docs/formats/action-scripts.md"]
        for st in starts:
            s, e, _, _, _, kind = by_start[st]
            L.append("")
            L += {"act": w.section_act, "rectab": w.section_rectab, "pool": w.section_pool}[kind](s, e)
        texts[fname] = "\n".join(L) + "\n"
    rep = dict(w.report)
    rep["issues"] = m.issues
    rep["records"] = len(m.blocks)
    rep["scripts"] = len(m.script_starts)
    rep["instructions"] = len(m.scripts)
    rep["pointer words written as names"] = len(w.ptrfields)
    rep["_ptrfields"] = w.ptrfields
    return texts, rep
