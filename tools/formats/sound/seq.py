"""Sequence (music and sound-effect) text codec for the Secret of Mana sound driver.

The byte format is described in docs/formats/sound.md; everything here was read out of the
driver (src/sound/spc/): bytes $00-$D1 are notes, $D2-$FF are commands whose operand
counts come from the driver's own length table.

Text form, one statement per line:

    ; comment
    tracks: track0 track1 - ...     song header: the 8 track entry labels ("-" = unused)
    voices: a b                     sound-effect header: the two voice entry labels
    track0:                         label
        tempo 96                    command with operands
        c4 d8. r16 ^2 > e12 <       notes: pitch (c c+ d ... b), r = rest, ^ = tie, then the
                                    length (1 2. 2 3 4. 4 6 8. 8 12 16 24 32 48 64);
                                    > and < are octave up / down
        jump track0_1               jump operands are labels (or a raw $address)
        .byte $F2, $FF              bytes the driver never reaches

decode() and encode() are exact inverses for every sequence in the ROM (cli.py verify).
"""
import re

NOTE_BASE = 15                 # a note byte is pitch * 15 + length index
FIRST_COMMAND = 0xD2

PITCHES = ["c", "c+", "d", "d+", "e", "f", "f+", "g", "g+", "a", "a+", "b", "^", "r"]
# length index -> text; the driver's tick table is 192,144,96,64,72,48,32,36,24,16,12,8,6,4,3
LENGTHS = ["1", "2.", "2", "3", "4.", "4", "6", "8.", "8", "12", "16", "24", "32", "48", "64"]
LENGTH_TICKS = [192, 144, 96, 64, 72, 48, 32, 36, 24, 16, 12, 8, 6, 4, 3]

# operand kinds: u = unsigned byte, s = signed byte, a = 16-bit address (label)
COMMANDS = {
    0xD2: ("volume", "u"),
    0xD3: ("volume_fade", "uu"),            # ticks, target
    0xD4: ("pan", "u"),
    0xD5: ("pan_fade", "uu"),               # ticks, target
    0xD6: ("pitch_slide", "us"),            # ticks, semitones
    0xD7: ("vibrato", "uuu"),               # delay, period, depth
    0xD8: ("vibrato_off", ""),
    0xD9: ("tremolo", "uuu"),               # delay, period, depth
    0xDA: ("tremolo_off", ""),
    0xDB: ("pan_sweep", "uu"),              # period, depth
    0xDC: ("pan_sweep_off", ""),
    0xDD: ("noise_clock", "u"),
    0xDE: ("noise_on", ""),
    0xDF: ("noise_off", ""),
    0xE0: ("pitch_mod_on", ""),
    0xE1: ("pitch_mod_off", ""),
    0xE2: ("echo_on", ""),
    0xE3: ("echo_off", ""),
    0xE4: ("octave", "u"),
    0xE5: (">", ""),                        # octave up (written inline with notes)
    0xE6: ("<", ""),                        # octave down
    0xE7: ("transpose", "s"),
    0xE8: ("transpose_add", "s"),
    0xE9: ("detune", "s"),
    0xEA: ("instrument", "u"),
    0xEB: ("attack", "u"),
    0xEC: ("decay", "u"),
    0xED: ("sustain_level", "u"),
    0xEE: ("sustain_rate", "u"),
    0xEF: ("adsr_default", ""),
    0xF0: ("loop", "u"),                    # extra passes; 0 = endless
    0xF1: ("loop_end", ""),
    0xF2: ("end", ""),
    0xF3: ("tempo", "u"),
    0xF4: ("tempo_fade", "uu"),             # ticks, target
    0xF5: ("unused_f5", "u"),               # no effect in this driver
    0xF6: ("unused_f6", "uu"),              # no effect in this driver
    0xF7: ("unused_f7", "uu"),              # no effect in this driver
    0xF8: ("group_volume", "u"),
    0xF9: ("jump_on_pass", "ua"),           # pass number, target
    0xFA: ("jump", "a"),
    0xFB: ("jump_on_signal", "a"),
    0xFC: ("pass_reset", ""),
    0xFD: ("group_volume_except", "u"),     # instrument that ignores group_volume
    0xFE: ("end_fe", ""),                   # same handler as end
    0xFF: ("end_ff", ""),                   # same handler as end
}
BY_NAME = {name: (op, kinds) for op, (name, kinds) in COMMANDS.items()}
END_OPS = (0xF2, 0xFE, 0xFF)
OCTAVE_UP, OCTAVE_DOWN = 0xE5, 0xE6
NOTES_PER_LINE = 16


class SeqError(Exception):
    pass


def command_length(op):
    return len(COMMANDS[op][1]) + COMMANDS[op][1].count("a")


def check_lengths(driver_lengths):
    """driver_lengths: the 46-byte operand-count table of the driver ($D2..$FF)."""
    for op in range(FIRST_COMMAND, 0x100):
        if command_length(op) != driver_lengths[op - FIRST_COMMAND]:
            raise SeqError("command $%02X: codec says %d operand bytes, driver table says %d" % (
                op, command_length(op), driver_lengths[op - FIRST_COMMAND]))


# ----------------------------------------------------------------------------------------
# decode

def decode(data, base, entries, music, names):
    """Decode one block of sequence data to text lines.

    data     the bytes
    base     address of data[0] as the sequence itself sees it (jump operands)
    entries  list of entry addresses (track / voice starts), None for an unused one
    music    True: jumps are followed (songs).  False: sound effects; the driver ignores
             the jump commands there, so their operands stay numbers.
    names    label name for each entry (same length as entries)
    Returns (header_labels, lines): the label (or "-") for each entry, and the body text.
    """
    n = len(data)
    stmt = {}                      # offset -> (size, op or None for note)
    labels = {}                    # offset -> name
    targets = set()
    work = []
    header = []
    for addr, name in zip(entries, names):
        if addr is None:
            header.append("-")
            continue
        off = (addr - base) & 0xFFFF
        if off > n:
            header.append("$%04X" % addr)
            continue
        labels.setdefault(off, name)
        header.append(labels[off])
        work.append(off)
    while work:
        o = work.pop()
        while o < n and o not in stmt:
            b = data[o]
            if b < FIRST_COMMAND:
                stmt[o] = (1, None)
                o += 1
                continue
            size = 1 + command_length(b)
            if o + size > n:
                break              # truncated command: left as raw bytes
            stmt[o] = (size, b)
            if music and "a" in COMMANDS[b][1]:
                t = ((data[o + size - 2] | (data[o + size - 1] << 8)) - base) & 0xFFFF
                if t <= n:
                    targets.add(t)
                    work.append(t)
            if b in END_OPS or (music and b == 0xFA):
                break
            o += size
    # statements must not overlap
    covered = {}
    for o, (size, _op) in stmt.items():
        for k in range(o, o + size):
            if k in covered:
                raise SeqError("overlapping decode at offset $%X (statements at $%X and $%X)" % (
                    k, covered[k], o))
            covered[k] = o
    # label the jump targets: <entry label>_<n> in address order
    starts = sorted(labels)
    counters = {}
    for t in sorted(targets):
        if t in labels:
            continue
        if t != n and covered.get(t, t) != t:
            continue               # lands inside a statement: stays a number
        if t == n:
            labels[t] = "end_of_data"
            continue
        owner = None
        for s in starts:
            if s <= t:
                owner = s
        prefix = labels[owner] if owner is not None else "pre"
        counters[prefix] = counters.get(prefix, 0) + 1
        labels[t] = "%s_%d" % (prefix, counters[prefix])

    def operand_text(kind, raw, o):
        if kind == "u":
            return "%d" % raw
        if kind == "s":
            return "%d" % (raw - 256 if raw >= 128 else raw)
        if music:
            t = (raw - base) & 0xFFFF
            if t in labels:
                return labels[t]
        return "$%04X" % raw

    lines = []
    notes = []

    def flush():
        if notes:
            lines.append("    " + " ".join(notes))
            del notes[:]

    o = 0
    while o <= n:
        if o in labels:
            flush()
            if lines and lines[-1] != "":
                lines.append("")
            lines.append(labels[o] + ":")
        if o == n:
            break
        if o not in stmt:
            flush()
            q = o
            raw = []
            while q < n and q not in stmt and (q == o or q not in labels) and len(raw) < 16:
                raw.append("$%02X" % data[q])
                q += 1
            lines.append("    .byte " + ", ".join(raw))
            o = q
            continue
        size, op = stmt[o]
        if op is None:
            b = data[o]
            notes.append(PITCHES[b // NOTE_BASE] + LENGTHS[b % NOTE_BASE])
        elif op in (OCTAVE_UP, OCTAVE_DOWN):
            notes.append(COMMANDS[op][0])
        else:
            flush()
            name, kinds = COMMANDS[op]
            args = []
            p = o + 1
            for k in kinds:
                if k == "a":
                    args.append(operand_text(k, data[p] | (data[p + 1] << 8), o))
                    p += 2
                else:
                    args.append(operand_text(k, data[p], o))
                    p += 1
            lines.append("    " + name + (" " + ", ".join(args) if args else ""))
            if op in END_OPS or op == 0xFA:
                lines.append("")
        if len(notes) >= NOTES_PER_LINE:
            flush()
        o += size
    flush()
    while lines and lines[-1] == "":
        lines.pop()
    return header, lines


# ----------------------------------------------------------------------------------------
# encode

_NOTE = re.compile(r"^(c\+?|d\+?|e|f\+?|g\+?|a\+?|b|r|\^)(1|2\.|2|3|4\.|4|6|8\.|8|12|16|24|32|48|64)$")
_LABEL = re.compile(r"^([A-Za-z_][A-Za-z0-9_]*):$")
_HEADER = re.compile(r"^(tracks|voices):\s*(.*)$")


def _number(text, where):
    try:
        if text.startswith("$"):
            return int(text[1:], 16)
        if text.startswith("-$"):
            return -int(text[2:], 16)
        return int(text, 10)
    except ValueError:
        raise SeqError("%s: bad number %r" % (where, text)) from None


def parse(text, where="sequence"):
    """Parse sequence text.  Returns (header, items); header is the list from the
    tracks:/voices: line (or None), items are ('label', name) / ('bytes', bytes) /
    ('cmd', op, [(kind, text)...], line)."""
    header = None
    items = []
    for no, raw in enumerate(text.splitlines(), 1):
        line = raw.split(";", 1)[0].strip()
        if not line:
            continue
        loc = "%s:%d" % (where, no)
        m = _HEADER.match(line)
        if m:
            if header is not None:
                raise SeqError("%s: second header line" % loc)
            header = m.group(2).split()
            continue
        m = _LABEL.match(line)
        if m:
            items.append(("label", m.group(1), loc))
            continue
        toks = line.split()
        if toks[0] == ".byte":
            vals = [_number(t.strip(), loc) for t in line[5:].split(",")]
            if any(not 0 <= v <= 255 for v in vals):
                raise SeqError("%s: .byte value out of range" % loc)
            items.append(("bytes", bytes(vals), loc))
            continue
        if toks[0] in (">", "<") or _NOTE.match(toks[0]):
            out = bytearray()
            for t in toks:
                if t == ">":
                    out.append(OCTAVE_UP)
                elif t == "<":
                    out.append(OCTAVE_DOWN)
                else:
                    m = _NOTE.match(t)
                    if not m:
                        raise SeqError("%s: bad note %r" % (loc, t))
                    out.append(PITCHES.index(m.group(1)) * NOTE_BASE + LENGTHS.index(m.group(2)))
            items.append(("bytes", bytes(out), loc))
            continue
        name = toks[0]
        if name not in BY_NAME:
            raise SeqError("%s: unknown command %r" % (loc, name))
        op, kinds = BY_NAME[name]
        rest = line[len(name):].strip()
        args = [a.strip() for a in rest.split(",")] if rest else []
        if len(args) != len(kinds):
            raise SeqError("%s: %s takes %d operand(s), got %d" % (loc, name, len(kinds), len(args)))
        items.append(("cmd", op, list(zip(kinds, args)), loc))
    return header, items


def encode(text, base, where="sequence"):
    """Encode sequence text.  base is the address of the first byte.
    Returns (data, header_addresses): header entries resolved to addresses, None for "-"."""
    header, items = parse(text, where)
    labels = {}
    o = 0
    for it in items:
        if it[0] == "label":
            if it[1] in labels:
                raise SeqError("%s: label %r defined twice" % (it[2], it[1]))
            labels[it[1]] = o
        elif it[0] == "bytes":
            o += len(it[1])
        else:
            o += 1 + command_length(it[1])

    def address(text_, loc):
        if text_ in labels:
            return (base + labels[text_]) & 0xFFFF
        if text_.startswith("$"):
            return _number(text_, loc) & 0xFFFF
        raise SeqError("%s: undefined label %r" % (loc, text_))

    out = bytearray()
    for it in items:
        if it[0] == "label":
            continue
        if it[0] == "bytes":
            out += it[1]
            continue
        _k, op, args, loc = it
        out.append(op)
        for kind, a in args:
            if kind == "a":
                v = address(a, loc)
                out += bytes((v & 0xFF, v >> 8))
            else:
                v = _number(a, loc)
                lo, hi = (-128, 127) if kind == "s" else (0, 255)
                if not lo <= v <= hi:
                    raise SeqError("%s: operand %d out of range %d..%d" % (loc, v, lo, hi))
                out.append(v & 0xFF)
    addrs = None
    if header is not None:
        addrs = [None if h == "-" else address(h, where + ": header") for h in header]
    return bytes(out), addrs
