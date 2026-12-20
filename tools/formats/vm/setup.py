"""Object set-up scripts (interpreter C2:21B7, opcode table C2:21DA): ROM <-> source.

The interpreter runs a script to its end in one call (no waiting).  An instruction is an
opcode byte followed by 16-bit little-endian operands; $FF ends the script.  Scripts are
in bank $C1 (the interpreter sets the bank byte to $C1).

Data:

    C1:61BA-6519  scripts and palette lists
    C2:00EE       44 script addresses: run by C2:0040 for each map object of type $57-$7F
                  (index = type - $54)
    C2:0146       44 script addresses: run by C2:019E for the current type ($0FA2)
    CA:BE00       44 palette-list addresses (C2:2309): byte pairs (palette row relative
                  to $0FA4, palette id = index into D0:BB24), $FF ends the list
    C2:0052       `LDA #$61BA`: the script run first by C2:0040 (code, not rebuilt here)

Source files (under assets/vm/setup/): scripts.oss (scripts and palette lists) and
tables.txt (the three address tables).  See docs/formats/object-scripts.md.
"""

import re

BANK = 0xC1
REGION_START = 0x61BA        # C1:61BA
REGION_END = 0x651A          # exclusive
REGION_OFF = 0x010000 + REGION_START

TABLES = [
    # name, file offset, entries, kind of target
    ("start", 0x0200EE, 44, "script"),
    ("phase2", 0x020146, 44, "script"),
    ("palettes", 0x0ABE00, 44, "palettes"),
]
FIRST_TYPE = 0x54
COMMON_SCRIPT = 0x61BA       # immediate operand at C2:0052

# opcode -> (handler, mnemonic, operand kinds).  Kinds: w (value), code (address of a
# 65816 routine in bank $C2), gfx (index into the graphics table D0:BC52), pal (palette
# id, index into D0:BB24), obj (index into the object record table D0:BC34)
OPS = {
    0x00: (0x2218, "load_palette.0", ["pal", "w"]),
    0x01: (0x2218, "load_palette", ["pal", "w"]),
    0x02: (0x222A, "nop_02", []),
    0x03: (0x222A, "nop_03", []),
    0x04: (0x222B, "spawn", ["w", "code"]),
    0x05: (0x223C, "nop_05", []),
    0x06: (0x223C, "nop_06", []),
    0x07: (0x223D, "clear_objects", []),
    0x08: (0x2240, "sound", ["w"]),
    0x12: (0x2252, "unpack_vram", ["gfx"]),
    0x13: (0x225B, "poke", ["w", "w"]),
    0x14: (0x226C, "nop_14", ["w"]),
    0x15: (0x2275, "nop_15", ["w"]),
    0x16: (0x227E, "spawn_main", ["w", "code"]),
    0x17: (0x234B, "clear_bg_map", []),
    0x18: (0x238A, "clear_ec00", []),
    0x19: (0x23DA, "spawn_main_record", ["obj"]),
    0x1A: (0x23E7, "unpack_vram_hi", ["gfx"]),
    0x1B: (0x23F0, "clear_vram", []),
    0x1C: (0x2459, "run", ["code"]),
    0x1D: (0x2464, "unpack_lz_vram", ["gfx"]),
    0x1E: (0x246D, "unpack_lz_vram_hi", ["gfx"]),
}
for _c in range(0x09, 0x12):
    OPS[_c] = (0x2249, "unpack_ram" if _c == 0x11 else "unpack_ram.%X" % _c, ["gfx"])
END = 0xFF
BY_NAME = {v[1]: k for k, v in OPS.items()}


class SetupError(Exception):
    pass


def _word(b, p):
    return b[p] | b[p + 1] << 8


# ======================================================================================
# decoding
# ======================================================================================

def table_entries(rom):
    return {name: [_word(rom, off + 2 * i) for i in range(n)] for name, off, n, _ in TABLES}


def analyse(rom):
    data = rom[REGION_OFF:REGION_OFF + (REGION_END - REGION_START)]
    ents = table_entries(rom)
    starts = {}            # address -> "script" | "palettes"
    for name, _off, _n, kind in TABLES:
        for a in ents[name]:
            starts.setdefault(a, kind)
    starts.setdefault(COMMON_SCRIPT, "script")
    items = {}             # address -> (kind, size, fields)
    codes = {}             # code address -> [(script address, opcode)]
    for a0, kind in sorted(starts.items()):
        a = a0
        while True:
            if not REGION_START <= a < REGION_END:
                raise SetupError("item at C1:%04X leaves the region" % a)
            if a in items:
                break
            p = a - REGION_START
            op = data[p]
            if op == END:
                items[a] = ("end", 1, [])
                break
            if kind == "palettes":
                items[a] = ("pal", 2, [data[p], data[p + 1]])
                a += 2
                continue
            if op not in OPS:
                raise SetupError("undefined opcode $%02X at C1:%04X" % (op, a))
            kinds = OPS[op][2]
            fields = [_word(data, p + 1 + 2 * i) for i in range(len(kinds))]
            for k, v in zip(kinds, fields):
                if k == "code":
                    codes.setdefault(v, []).append((a, op))
            items[a] = ("op", 1 + 2 * len(kinds), [op] + fields)
            a += items[a][1]
    return data, ents, starts, items, codes


def _names(ents, starts):
    names = {COMMON_SCRIPT: "setup_common"}
    for name, _off, _n, kind in TABLES:
        for i, a in enumerate(ents[name]):
            names.setdefault(a, "%s_%02X" % (name, FIRST_TYPE + i))
    return names


def _fmt(item):
    kind, size, f = item
    if kind == "end":
        return "end"
    if kind == "pal":
        return "pal $%02X, %d" % (f[0], f[1])
    op = f[0]
    _, mn, kinds = OPS[op]
    args = []
    for k, v in zip(kinds, f[1:]):
        if k == "code":
            args.append("code:C2%04X" % v)
        elif k in ("gfx", "pal", "obj"):
            args.append("%d" % v)
        else:
            args.append("$%04X" % v)
    return mn + (" " + ", ".join(args) if args else "")


def extract(rom):
    data, ents, starts, items, codes = analyse(rom)
    names = _names(ents, starts)
    users = {}
    for name, _off, _n, _k in TABLES:
        for i, a in enumerate(ents[name]):
            users.setdefault(a, []).append("%s[$%02X]" % (name, FIRST_TYPE + i))
    out = ["; object set-up scripts and palette lists, C1:61BA-C1:6519",
           "; generated by `python tools/formats/vm/cli.py extract`; see docs/formats/object-scripts.md",
           ""]
    a = REGION_START
    raw = []

    def flush():
        if raw:
            out.append("    .byte " + ", ".join("$%02X" % b for b in raw))
            raw.clear()

    while a < REGION_END:
        if a in names:
            flush()
            out.append("")
            u = users.get(a, [])
            out.append(names[a] + ":" + ("    ; " + " ".join(u) if u else ""))
        if a in items:
            flush()
            out.append("    " + _fmt(items[a]))
            a += items[a][1]
        else:
            if not raw:
                out.append("    ; unreferenced")
            raw.append(data[a - REGION_START])
            a += 1
    flush()
    out.append("")
    tab = ["; address tables of the object set-up scripts; index = object type - $54", ""]
    for name, off, n, _k in TABLES:
        tab.append("table %s    ; %06X" % (name, 0xC00000 | off))
        for i, v in enumerate(ents[name]):
            tab.append("    $%02X %s" % (FIRST_TYPE + i, names.get(v, "$%04X" % v)))
        tab.append("")
    return {"scripts.oss": "\n".join(out), "tables.txt": "\n".join(tab)}, codes


# ======================================================================================
# assembling
# ======================================================================================

_LABEL_RE = re.compile(r"^([A-Za-z_]\w*):$")


def _int(s, ln, maxv=0xFFFF):
    s = s.strip()
    try:
        v = int(s[1:], 16) if s.startswith("$") else int(s, 10)
    except ValueError:
        raise SetupError("line %d: number expected, got %r" % (ln, s))
    if not 0 <= v <= maxv:
        raise SetupError("line %d: %r out of range" % (ln, s))
    return v


def assemble_scripts(text):
    out = bytearray()
    lab = {}
    for ln, line in enumerate(text.split("\n"), 1):
        s = line.split(";", 1)[0].strip()
        if not s:
            continue
        m = _LABEL_RE.match(s)
        if m:
            if m.group(1) in lab:
                raise SetupError("line %d: label %s defined twice" % (ln, m.group(1)))
            lab[m.group(1)] = REGION_START + len(out)
            continue
        mn, _, rest = s.partition(" ")
        args = [x.strip() for x in rest.split(",")] if rest.strip() else []
        if mn == ".byte":
            out += bytes(_int(x, ln, 0xFF) for x in args)
        elif mn == "end":
            out.append(END)
        elif mn == "pal":
            if len(args) != 2:
                raise SetupError("line %d: pal takes two bytes" % ln)
            a, b = _int(args[0], ln, 0xFF), _int(args[1], ln, 0xFF)
            if a == END:
                raise SetupError("line %d: a palette entry cannot start with $FF" % ln)
            out += bytes([a, b])
        elif mn in BY_NAME:
            op = BY_NAME[mn]
            kinds = OPS[op][2]
            if len(args) != len(kinds):
                raise SetupError("line %d: %s takes %d operands" % (ln, mn, len(kinds)))
            out.append(op)
            for k, x in zip(kinds, args):
                if k == "code":
                    if not x.upper().startswith("CODE:C2") or len(x) != 11:
                        raise SetupError("line %d: code:C2xxxx expected, got %r" % (ln, x))
                    v = int(x[7:], 16)
                else:
                    v = _int(x, ln)
                out += bytes([v & 0xFF, v >> 8])
        else:
            raise SetupError("line %d: unknown instruction %r" % (ln, s))
    if len(out) != REGION_END - REGION_START:
        raise SetupError("scripts.oss: %d bytes, the region is %d" % (len(out), REGION_END - REGION_START))
    return bytes(out), lab


def assemble_tables(text, lab):
    res = {}
    cur = None
    for ln, line in enumerate(text.split("\n"), 1):
        s = line.split(";", 1)[0].split()
        if not s:
            continue
        if s[0] == "table":
            cur = s[1]
            res[cur] = bytearray()
            continue
        if cur is None or len(s) != 2:
            raise SetupError("tables.txt line %d: cannot parse" % ln)
        v = lab[s[1]] if s[1] in lab else _int(s[1], ln)
        res[cur] += bytes([v & 0xFF, v >> 8])
    for name, _off, n, _k in TABLES:
        if len(res.get(name, b"")) != 2 * n:
            raise SetupError("tables.txt: table %s needs %d entries" % (name, n))
    return {k: bytes(v) for k, v in res.items()}


def build(read):
    scripts, lab = assemble_scripts(read("scripts.oss"))
    out = {"scripts": scripts}
    out.update(assemble_tables(read("tables.txt"), lab))
    return out


RANGES = {"scripts": (REGION_OFF, REGION_END - REGION_START)}
RANGES.update({name: (off, 2 * n) for name, off, n, _k in TABLES})
