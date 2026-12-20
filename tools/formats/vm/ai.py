"""AI script VM (interpreter C1:251A): ROM <-> script source.

Data (all in bank $D0):

    D0:0000-0FFF  object type table, 256 records of 16 bytes; bytes 9-10 of record n are
                  the script address of type n (a script address is an offset from D0:4F15)
    D0:4ED3-4F14  reaction table: 3 script addresses (used by C1:2698), then $FF filler
    D0:4F15-BABF  the scripts, then an unreferenced tail

Source files (under assets/vm/ai/):

    scripts.ais   the scripts: labels, instructions, `.byte` for unreferenced bytes
    types.txt     one line per type record, one column per field (see write_types); the AI
                  script is a label of scripts.ais, the animation fields are labels of the
                  animation codec (tools/formats/anim/, bank $D1)
    reactions.txt the reaction table

See docs/formats/ai-scripts.md for the language and the opcode reference.
"""

import re

from .ai_ops import OPS

ROM_BASE = 0x104F15        # file offset of script address 0 (D0:4F15)
SCRIPT_SIZE = 0xBAC0 - 0x4F15
TYPES_OFF = 0x100000       # D0:0000
TYPES_N = 256
TYPES_REC = 16
TYPES_FIELD = 9
REACT_OFF = 0x104ED3       # D0:4ED3
REACT_N = 3
REACT_SIZE = 0x4F15 - 0x4ED3


class AiError(Exception):
    pass


# ======================================================================================
# instruction model
# ======================================================================================

_FIELD_RE = re.compile(r"\{(\w+)\}")
TEMPLATES = {}      # opcode -> (mnemonic, [("lit", text) | ("f", kind)])
for _c, (_h, _t, _f) in OPS.items():
    _mn, _, _rest = _t.partition(" ")
    _toks = []
    for _a in ([a.strip() for a in _rest.split(",")] if _rest else []):
        _m = _FIELD_RE.fullmatch(_a)
        _toks.append(("f", _m.group(1)) if _m else ("lit", _a))
    TEMPLATES[_c] = (_mn, _toks)

BY_MNEMONIC = {}
for _c, (_mn, _toks) in TEMPLATES.items():
    BY_MNEMONIC.setdefault((_mn, len(_toks)), []).append(_c)
for _v in BY_MNEMONIC.values():      # most specific form (most literal words) first
    _v.sort(key=lambda c: -sum(1 for k, _ in TEMPLATES[c][1] if k == "lit"))

OBJ_NAMES = {0x80: "self", 0x81: "ta", 0x82: "tb"}
OBJ_VALUES = {v: k for k, v in OBJ_NAMES.items()}


def rel_decode(data, p):
    """Branch operand at data[p] -> (target, operand size)."""
    b = data[p]
    if b & 0x80:
        v = b & 0x7F if not b & 0x40 else b - 0x100
        return p + 1 + v, 1
    v = (b & 0x3F) << 8 | data[p + 1]
    if b & 0x40:
        v -= 0x4000
    return p + 2 + v, 2


def rel_short_ok(disp):
    return -64 <= disp <= 127


def rel_encode(disp, size):
    if size == 1:
        if not rel_short_ok(disp):
            raise AiError("short branch out of range (%d)" % disp)
        return bytes([0x80 | disp]) if disp >= 0 else bytes([disp & 0xFF])
    if not -0x4000 <= disp <= 0x3FFF:
        raise AiError("branch out of range (%d)" % disp)
    v = disp & 0x7FFF
    return bytes([v >> 8, v & 0xFF])


def decode_at(data, p):
    """Instruction at data[p] -> dict.  `fields` is [(kind, value)] in template order."""
    op = data[p]
    _, toks = TEMPLATES[op]
    q = p + 1
    fields = []
    target = call = None
    rsize = 0
    for kind, v in toks:
        if kind != "f":
            continue
        if v == "rel":
            target, rsize = rel_decode(data, q)
            fields.append(("rel", target))
            q += rsize
        elif v == "call":
            call = data[q] << 8 | data[q + 1]
            fields.append(("call", call))
            q += 2
        elif v == "w":
            fields.append(("w", data[q] | data[q + 1] << 8))
            q += 2
        else:
            fields.append((v, data[q]))
            q += 1
    return {"op": op, "pos": p, "size": q - p, "fields": fields, "target": target,
            "call": call, "rsize": rsize, "stop": OPS[op][2] == "stop"}


# ======================================================================================
# analysis of the ROM
# ======================================================================================

def _word(rom, off):
    return rom[off] | rom[off + 1] << 8


def type_entries(rom):
    return [_word(rom, TYPES_OFF + TYPES_REC * i + TYPES_FIELD) for i in range(TYPES_N)]


def react_entries(rom):
    return [_word(rom, REACT_OFF + 2 * i) for i in range(REACT_N)]


def _trace(data, starts, seen, limit):
    work = list(starts)
    while work:
        p = work.pop()
        while 0 <= p < limit and p not in seen:
            ins = decode_at(data, p)
            if p + ins["size"] > limit:
                break
            seen[p] = ins
            if ins["target"] is not None:
                work.append(ins["target"])
            if ins["call"] is not None:
                work.append(ins["call"])
            if ins["stop"]:
                break
            p += ins["size"]


def analyse(rom):
    """-> dict with the decoded instructions and everything the writer needs."""
    data = rom[ROM_BASE:ROM_BASE + SCRIPT_SIZE]
    types = type_entries(rom)
    reacts = react_entries(rom)
    primary = {}
    _trace(data, set(types) | set(reacts), primary, SCRIPT_SIZE)
    # C1:263C restarts a script 3 bytes after its type entry (it expects a 3-byte call)
    restarts = sorted({t + 3 for t in types})
    secondary = {}
    _trace(data, restarts, secondary, SCRIPT_SIZE)
    for p in primary:
        secondary.pop(p, None)
    # choose a non-overlapping set: primary first (ascending), then secondary
    owner = [None] * SCRIPT_SIZE          # byte -> start of the accepted instruction
    accepted = {}
    for group in (primary, secondary):
        for p in sorted(group):
            ins = group[p]
            if any(owner[k] is not None for k in range(p, p + ins["size"])):
                continue
            accepted[p] = ins
            for k in range(p, p + ins["size"]):
                owner[k] = p
    reached = set(primary) | set(secondary)
    calls = {i["call"] for i in reached_ins(primary, secondary) if i["call"] is not None}
    return {"data": data, "types": types, "reacts": reacts, "restarts": restarts,
            "ins": accepted, "owner": owner, "reached": reached, "calls": calls,
            "primary": primary, "secondary": secondary}


def reached_ins(*groups):
    for g in groups:
        yield from g.values()


# ======================================================================================
# writing source
# ======================================================================================

def _label_names(an):
    """position -> label name for every position some reference needs."""
    names = {}
    for i, t in enumerate(an["types"]):
        names.setdefault(t, "type_%02X" % i)
    for i, r in enumerate(an["reacts"]):
        names.setdefault(r, "react_%d" % i)
    for c in sorted(an["calls"]):
        names.setdefault(c, "sub_%04X" % c)
    for ins in an["ins"].values():
        if ins["target"] is not None:
            names.setdefault(ins["target"], "L_%04X" % ins["target"])
    return names


def _fmt_ins(ins, names, data):
    mn, toks = TEMPLATES[ins["op"]]
    if ins["rsize"] == 2 and rel_short_ok(ins["target"] - (ins["pos"] + ins["size"])):
        mn += ".l"
    vals = iter(ins["fields"])
    args = []
    for kind, v in toks:
        if kind == "lit":
            args.append(v)
            continue
        k, val = next(vals)
        if k == "rel" or k == "call":
            args.append(names[val])
        elif k == "obj":
            args.append(OBJ_NAMES.get(val, "$%02X" % val))
        elif k == "w":
            args.append("$%04X" % val)
        else:
            args.append("$%02X" % val)
    return mn + (" " + ", ".join(args) if args else "")


def write_scripts(an):
    data = an["data"]
    names = _label_names(an)
    ins = an["ins"]
    owner = an["owner"]
    out = ["; AI scripts, D0:4F15-D0:BABF (script address 0 = D0:4F15)",
           "; generated by `python tools/formats/vm/cli.py extract`; see docs/formats/ai-scripts.md",
           ""]
    for pos in list(names):
        if not 0 <= pos < SCRIPT_SIZE:
            del names[pos]
    alias_by_base = {}
    for pos, name in names.items():
        o = owner[pos]
        if o is not None and o != pos:
            alias_by_base.setdefault(o, []).append((pos, name))
    for base in alias_by_base:
        names.setdefault(base, "L_%04X" % base)
    users = {}
    for i, t in enumerate(an["types"]):
        users.setdefault(t, []).append("type $%02X" % i)
    for i, r in enumerate(an["reacts"]):
        users.setdefault(r, []).append("reaction %d" % i)
    for t in an["restarts"]:
        if 0 <= t < SCRIPT_SIZE and owner[t] == t:
            users.setdefault(t, []).append("restart")
    p = 0
    raw = []

    def flush_raw():
        if raw:
            for i in range(0, len(raw), 16):
                out.append("    .byte " + ", ".join("$%02X" % b for b in raw[i:i + 16]))
            raw.clear()

    while p < SCRIPT_SIZE:
        lab = names.get(p)
        if lab is not None and (owner[p] is None or owner[p] == p):
            flush_raw()
            if not lab.startswith("L_"):
                out.append("")
            u = users.get(p)
            out.append(lab + ":" + ("    ; " + ", ".join(u) if u else ""))
        if p in ins:
            flush_raw()
            i = ins[p]
            out.append("    " + _fmt_ins(i, names, data))
            for apos, aname in sorted(alias_by_base.get(p, [])):
                out.append("%s = %s + %d" % (aname, names[p], apos - p))
            p += i["size"]
        else:
            if not raw:
                out.append("    ; unreferenced")
            raw.append(data[p])
            p += 1
    flush_raw()
    out.append("")
    return "\n".join(out), names


# Label maps of the animation codec (bank $D1), set by the vm cli before extract / build:
# {bank offset: name} and {name: bank offset}.  Empty maps: the fields are written as numbers.
ANIM_NAMES = {}
ANIM_LABELS = {}


def set_anim_labels(labels):
    """labels: {name: ROM address} from anim.cli.labels()."""
    ANIM_NAMES.clear()
    ANIM_LABELS.clear()
    for name, addr in labels.items():
        if addr >> 16 == 0xD1:
            ANIM_LABELS[name] = addr & 0xFFFF
            ANIM_NAMES.setdefault(addr & 0xFFFF, name)


# Columns of a type record (docs/formats/graphics.md "Object type records",
# docs/formats/animation-scripts.md "Where the data is"): (offset, size, name, kind)
TYPE_COLUMNS = [
    (0x0, 2, "tiles", "hex"),        # bits 0-9 * 64 = first tile, bits 10-12 = bank - $D5 (Object_LoadTypeRecord)
    (0x2, 2, "frames", "hex"),       # offset of the type's frame pointers, bank $D2 (types >= $80) / $D3
    (0x4, 1, "unk_4", "hex"),        # bits 0-6 read with the weapon pieces (C0:F316); not understood
    (0x5, 2, "anim", "anim"),        # animation table (Actor_UpdateAnimation)
    (0x7, 2, "attack", "anim"),      # attack animation table (attackAnimTable; characters + weapon type * 240)
    (0x9, 2, "ai", "ai"),            # AI script
    (0xB, 2, "frame_list", "anim"),  # frame list (animListPtr; monsters, Actor_LoadAttackRecord)
    (0xD, 2, "frame_list_alt", "anim"),  # frame list while weaponType bit 7 (weaponAlt) is set
    (0xF, 1, "hit_sound", "hex"),    # hitSound ($1AF)
]


def write_types(rom, names):
    out = ["; AI object type table D0:0000-D0:0FFF, 256 records of 16 bytes (Object_LoadTypeRecord).",
           "; tiles: first tile (bits 0-9 * 64) and bank (bits 10-12 + $D5); frames: frame pointer",
           "; offset (bank $D2 for types >= $80, else $D3); anim / attack: animation tables; ai:",
           "; AI script; frame_list(_alt): frame lists (bank $D1); hit_sound: actor $1AF.",
           "; Labels in anim/attack/frame_list columns are those of assets/anim/ (bank $D1).",
           ";",
           "; type  " + "  ".join(c[2] for c in TYPE_COLUMNS),
           ""]
    for i in range(TYPES_N):
        rec = rom[TYPES_OFF + TYPES_REC * i:TYPES_OFF + TYPES_REC * (i + 1)]
        cells = []
        for off, size, _name, kind in TYPE_COLUMNS:
            v = rec[off] | (rec[off + 1] << 8 if size == 2 else 0)
            if kind == "ai":
                cells.append("%-9s" % names.get(v, "$%04X" % v))
            elif kind == "anim":
                cells.append("%-16s" % ANIM_NAMES.get(v, "$%04X" % v))
            else:
                cells.append("$%0*X" % (2 * size, v))
        out.append("$%02X  %s" % (i, "  ".join(cells).rstrip()))
    out.append("")
    return "\n".join(out)


def write_reactions(rom, names):
    out = ["; AI reaction table D0:4ED3-D0:4F14: script addresses used by C1:2698 (index 0-2),",
           "; then filler bytes.", ""]
    for i, r in enumerate(react_entries(rom)):
        out.append("entry %s" % names.get(r, "$%04X" % r))
    rest = rom[REACT_OFF + 2 * REACT_N:REACT_OFF + REACT_SIZE]
    for i in range(0, len(rest), 16):
        out.append(".byte " + ", ".join("$%02X" % b for b in rest[i:i + 16]))
    out.append("")
    return "\n".join(out)


def extract(rom):
    """-> {filename: text}"""
    an = analyse(rom)
    scripts, names = write_scripts(an)
    return {"scripts.ais": scripts, "types.txt": write_types(rom, names),
            "reactions.txt": write_reactions(rom, names)}


# ======================================================================================
# assembling source
# ======================================================================================

_LABEL_RE = re.compile(r"^([A-Za-z_][\w.]*):$")
_ALIAS_RE = re.compile(r"^([A-Za-z_][\w.]*)\s*=\s*([A-Za-z_][\w.]*)\s*\+\s*(\d+)$")
_NUM_RE = re.compile(r"^\$([0-9A-Fa-f]+)$")


def _num(s, what, line, maxv):
    m = _NUM_RE.match(s)
    if not m:
        raise AiError("line %d: %s expected, got %r" % (line, what, s))
    v = int(m.group(1), 16)
    if v > maxv:
        raise AiError("line %d: %s out of range: %s" % (line, what, s))
    return v


def _split_args(s):
    return [a.strip() for a in s.split(",")] if s.strip() else []


def parse_scripts(text):
    """-> (items, labels, aliases).  item: ("ins", op, long, [field values], line) or
    ("raw", bytes, line); labels: name -> item index; aliases: name -> (base, offset)."""
    items = []
    labels = {}
    aliases = {}
    for ln, line in enumerate(text.split("\n"), 1):
        s = line.split(";", 1)[0].strip()
        if not s:
            continue
        m = _LABEL_RE.match(s)
        if m:
            if m.group(1) in labels or m.group(1) in aliases:
                raise AiError("line %d: label %s defined twice" % (ln, m.group(1)))
            labels[m.group(1)] = len(items)
            continue
        m = _ALIAS_RE.match(s)
        if m:
            if m.group(1) in labels or m.group(1) in aliases:
                raise AiError("line %d: label %s defined twice" % (ln, m.group(1)))
            aliases[m.group(1)] = (m.group(2), int(m.group(3)), ln)
            continue
        if s.startswith(".byte"):
            vals = [_num(a, "byte", ln, 0xFF) for a in _split_args(s[5:])]
            items.append(("raw", bytes(vals), ln))
            continue
        mn, _, rest = s.partition(" ")
        long = mn.endswith(".l")
        if long:
            mn = mn[:-2]
        args = _split_args(rest)
        cands = BY_MNEMONIC.get((mn, len(args)))
        if not cands:
            raise AiError("line %d: unknown instruction %r" % (ln, s))
        for op in cands:
            toks = TEMPLATES[op][1]
            if all(k != "lit" or a == v for (k, v), a in zip(toks, args)):
                break
        else:
            raise AiError("line %d: no form of %s matches %r" % (ln, mn, s))
        fields = []
        for (k, v), a in zip(toks, args):
            if k == "lit":
                continue
            if v in ("rel", "call"):
                fields.append((v, a))
            elif v == "obj":
                fields.append((v, OBJ_VALUES[a] if a in OBJ_VALUES else _num(a, "object", ln, 0xFF)))
            elif v == "w":
                fields.append((v, _num(a, "word", ln, 0xFFFF)))
            else:
                fields.append((v, _num(a, "byte", ln, 0xFF)))
        if long and not any(k == "rel" for k, _ in fields):
            raise AiError("line %d: .l on an instruction without a branch" % ln)
        items.append(("ins", op, long, fields, ln))
    return items, labels, aliases


def _ins_size(item, rsize):
    _, op, long, fields, _ = item
    n = 1
    for k, _v in fields:
        n += {"rel": rsize, "call": 2, "w": 2}.get(k, 1)
    return n


def assemble_scripts(text):
    """-> (bytes, positions {label: script address})."""
    items, labels, aliases = parse_scripts(text)
    rs = [2 if it[0] == "ins" and it[2] else 1 for it in items]

    def layout():
        pos = []
        p = 0
        for it, r in zip(items, rs):
            pos.append(p)
            p += len(it[1]) if it[0] == "raw" else _ins_size(it, r)
        pos.append(p)
        lab = {n: pos[i] for n, i in labels.items()}
        for n, (base, off, ln) in aliases.items():
            if base not in lab:
                raise AiError("line %d: alias base %s is not a label" % (ln, base))
            lab[n] = lab[base] + off
        return pos, lab

    def resolve(name, ln, lab):
        if name in lab:
            return lab[name]
        m = _NUM_RE.match(name)
        if m:
            return int(m.group(1), 16)
        raise AiError("line %d: unknown label %s" % (ln, name))

    for _ in range(64):
        pos, lab = layout()
        changed = False
        for i, it in enumerate(items):
            if it[0] != "ins" or rs[i] == 2:
                continue
            for k, v in it[3]:
                if k == "rel":
                    end = pos[i + 1]
                    if not rel_short_ok(resolve(v, it[4], lab) - end):
                        rs[i] = 2
                        changed = True
        if not changed:
            break
    else:
        raise AiError("branch sizes do not settle")
    out = bytearray()
    for i, it in enumerate(items):
        if it[0] == "raw":
            out += it[1]
            continue
        _, op, long, fields, ln = it
        out.append(op)
        for k, v in fields:
            if k == "rel":
                out += rel_encode(resolve(v, ln, lab) - pos[i + 1], rs[i])
            elif k == "call":
                t = resolve(v, ln, lab)
                out += bytes([t >> 8 & 0xFF, t & 0xFF])
            elif k == "w":
                out += bytes([v & 0xFF, v >> 8])
            else:
                out.append(v)
    return bytes(out), lab


def _resolve_field(s, lab, what, ln):
    if s in lab:
        return lab[s]
    m = _NUM_RE.match(s)
    if m:
        return int(m.group(1), 16)
    raise AiError("%s line %d: unknown label %s" % (what, ln, s))


def assemble_types(text, lab):
    out = bytearray()
    n = 0
    for ln, line in enumerate(text.split("\n"), 1):
        s = line.split(";", 1)[0].split()
        if not s:
            continue
        if len(s) != 1 + len(TYPE_COLUMNS) or int(s[0].lstrip("$"), 16) != n:
            raise AiError("types.txt line %d: expected record $%02X with %d columns"
                          % (ln, n, len(TYPE_COLUMNS)))
        rec = bytearray(TYPES_REC)
        for (off, size, name, kind), cell in zip(TYPE_COLUMNS, s[1:]):
            if kind == "ai":
                v = _resolve_field(cell, lab, "types.txt", ln)
            elif kind == "anim" and cell in ANIM_LABELS:
                v = ANIM_LABELS[cell]
            else:
                m = _NUM_RE.match(cell)
                if not m:
                    raise AiError("types.txt line %d: column %s: unknown label %s" % (ln, name, cell))
                v = int(m.group(1), 16)
            if v >= 1 << (8 * size):
                raise AiError("types.txt line %d: column %s: %s too large" % (ln, name, cell))
            rec[off] = v & 0xFF
            if size == 2:
                rec[off + 1] = v >> 8
        out += rec
        n += 1
    if n != TYPES_N:
        raise AiError("types.txt: %d records, expected %d" % (n, TYPES_N))
    return bytes(out)


def assemble_reactions(text, lab):
    out = bytearray()
    for ln, line in enumerate(text.split("\n"), 1):
        s = line.split(";", 1)[0].strip()
        if not s:
            continue
        if s.startswith("entry "):
            v = _resolve_field(s[6:].strip(), lab, "reactions.txt", ln)
            out += bytes([v & 0xFF, v >> 8])
        elif s.startswith(".byte"):
            out += bytes(_num(a, "byte", ln, 0xFF) for a in _split_args(s[5:]))
        else:
            raise AiError("reactions.txt line %d: cannot parse %r" % (ln, s))
    return bytes(out)


def build(read):
    """read(filename) -> text.  -> {"types": bytes, "reactions": bytes, "scripts": bytes}"""
    scripts, lab = assemble_scripts(read("scripts.ais"))
    return {"scripts": scripts, "types": assemble_types(read("types.txt"), lab),
            "reactions": assemble_reactions(read("reactions.txt"), lab)}


# ROM ranges: name -> (file offset, size)
RANGES = {
    "types": (TYPES_OFF, TYPES_N * TYPES_REC),
    "reactions": (REACT_OFF, REACT_SIZE),
    "scripts": (ROM_BASE, SCRIPT_SIZE),
}
