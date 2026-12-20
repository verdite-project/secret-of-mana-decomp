"""Animation and effect script commands (bank $D1): bytes <-> text, one command at a time.

Two dialects share the command bytes (docs/formats/animation-scripts.md):

    actor   read by AnimScript_Run (C0:F90B) for the actor animation scripts that the
            animation tables point at.  $FB-$FE are one byte and handled by the interpreter.
    effect  read by Effect_StepScript (C1:827A) for spell and item effects.  $FB-$FE go to
            AnimScript_Cmd4Byte like $F8-$FA and are four bytes long (they do nothing);
            the same lengths are assumed by AnimScript_SkipCommand (C2:A69C).

A byte below $80 starts a two-byte frame entry; $FF ends a script in both dialects.
"""


class ScriptError(Exception):
    pass


def cmd_len(c, effect):
    if c < 0x80:
        return 2
    if c < 0xB0:
        return 1
    if c < 0xF0:
        return 2
    if c < 0xF8:
        return 3
    if c == 0xFF:
        return 1
    if c >= 0xFB and not effect:
        return 1
    if c == 0xF9:
        # AnimScript_Cmd4Byte (C1:D48D) steps 4 and then backs up one byte for $F9 (dec at
        # C1:D4F9): sound takes two operands in both dialects.  AnimScript_SkipCommand
        # (C2:A69C) counts 4 for it all the same (data5).
        return 3
    return 4


# Single-code mnemonics: code -> name.  Codes that do nothing, and the extra codes of a
# group that behaves the same, are written `cmd $XX ...` (a name would claim a meaning).
NAMES = {
    0x80: "restore_colors",     # object set-up mode: colorCycle = $80; else Actor_RestorePalette
    0x81: "attack_colors",      # baseColorSet = attack record byte 4, load that colour set
    0x82: "base_colors",        # load colour set baseColorSet ($83 does the same)
    0x84: "shake_bit1",         # displayFlags |= 2, shakeTimer = 16
    0x85: "shake_bit0",         # displayFlags |= 1, shakeTimer = 16
    0x86: "display_bit6",       # displayFlags |= $40
    0x87: "display_bit5",       # displayFlags |= $20
    0x88: "display_clear_hi",   # displayFlags &= $0F
    0x89: "remove",             # slotState = 0, +$43 = 0
    0x8A: "set_0049_00",        # RAM $0049 = 0 (direct page 0)
    0x8B: "set_0049_e0",        # RAM $0049 = $E0
    0x8C: "set_0049_60",        # RAM $0049 = $60
    0x8D: "cycle2_base",        # +$47 = 0, then as `cycle2 0 baseColorSet`
    0xB0: "palette",            # object set-up mode: colorCycle; else Actor_LoadPaletteById (C8:1000)
    0xB1: "set_base_colors",    # baseColorSet = op, load colour set op
    0xB2: "colors",             # load colour set op ($B3 does the same)
    0xB4: "cycle_range",        # colorCycle range: two nibbles
    0xB5: "screen_effect",      # effectCounter = op, $1058 = brightness, screenEffects |= 4
    0xB6: "fade_out",           # fadeTarget 0, fade delay op
    0xB7: "fade_in",            # fadeTarget $0F, fade delay op
    0xB9: "cycle2_delay",       # +$47 = op << 4
    0xBA: "cycle2_range",       # colorCycle2 range: two nibbles
    0xBC: "set_0049",           # RAM $0049 = op
    0xD0: "speed_xy",           # xSpeed / ySpeed from the nibbles (x mirrored by facing)
    0xD1: "yspeed",
    0xD2: "xspeed",             # mirrored by facing
    0xD3: "zspeed",
    0xD4: "link_action",        # actor at +$5E takes this position and action op
    0xF0: "speed_xyz",          # nibbles: op1 low x, op1 high y, op2 low z
    0xF1: "call",               # sub-script at the word operand, returns at $FF
    0xF2: "colormath",          # TS, CGADSUB, COLDATA = op1, timer op2 & $7F ($F3-$F7 the same)
    0xF8: "speed3",             # x (mirrored), y, z
    0xF9: "sound",              # sound effect op1, volume op2, panned by screenX (3 bytes)
    0xFF: "end",
}
ACTOR_NAMES = {
    0xFB: "trail",              # WeaponTrail_Start
    0xFC: "wait_effect",        # hold while effectState bit 6 or status & 3
    0xFD: "spell_hook",         # effectState 0: go on; $20: Spell_StartEffect and stop; else hold
    0xFE: "wait_status",        # hold while status & $7B
}
GROUPS = [                       # name, first code, count, carries the code offset
    ("move", 0x8F, 28),          # speeds from animSpeedTable entry N (7E:C700 + 4 * N)
    ("frameskip", 0xAB, 5),      # +$36 = +$37 = N
    ("cycle2", 0xC0, 8),         # colorCycle2 from colour set op, count / flag from N
    ("cycle", 0xC8, 8),          # colorCycle (object set-up mode) or palette cycle
]

_BY_NAME = {}
for _c, _n in NAMES.items():
    _BY_NAME[(_n, False)] = _c
    _BY_NAME[(_n, True)] = _c
for _c, _n in ACTOR_NAMES.items():
    _BY_NAME[(_n, False)] = _c
_GROUP_BY_NAME = {g[0]: g for g in GROUPS}


def _hex(v):
    return "$%02X" % v


def frame_text(b0, b1):
    """Frame entry -> text.  b0: bits 0-2 d (delay, or shadow size + 4 in actor scripts),
    bits 3-4 m (placement mode), bit 5 h (horizontal flip), bit 6 v (vertical flip)."""
    parts = ["frame", str(b1)]
    if b0 & 7:
        parts.append("d=%d" % (b0 & 7))
    if b0 & 0x18:
        parts.append("m=%d" % (b0 >> 3 & 3))
    if b0 & 0x20:
        parts.append("h")
    if b0 & 0x40:
        parts.append("v")
    return " ".join(parts)


def decode(data, p, effect, label_of):
    """Command at data[p] (data indexed by bank offset) -> (text, length).
    label_of(addr) gives the label text for a call target."""
    c = data[p]
    n = cmd_len(c, effect)
    if c < 0x80:
        return frame_text(c, data[p + 1]), 2
    ops = list(data[p + 1:p + n])
    if c == 0xF1:
        return "call " + label_of(ops[0] | ops[1] << 8), n
    name = NAMES.get(c)
    if name is None and not effect:
        name = ACTOR_NAMES.get(c)
    if name is not None:
        return " ".join([name] + [_hex(v) for v in ops]), n
    for g, first, count in GROUPS:
        if first <= c < first + count:
            return " ".join([g, str(c - first)] + [_hex(v) for v in ops]), n
    return " ".join(["cmd", _hex(c)] + [_hex(v) for v in ops]), n


def _num(tok, where):
    try:
        if tok.startswith("$"):
            v = int(tok[1:], 16)
        elif tok.lower().startswith("0x"):
            v = int(tok, 16)
        else:
            v = int(tok)
    except ValueError:
        raise ScriptError("%s: not a number: %s" % (where, tok))
    if not 0 <= v <= 0xFF:
        raise ScriptError("%s: byte out of range: %s" % (where, tok))
    return v


def size_of(words, effect, where):
    """Byte length of a command given as tokens (without resolving labels)."""
    return len(encode(words, effect, where, lambda name: 0))


def encode(words, effect, where, resolve):
    """Tokens of one command -> bytes.  resolve(label) -> bank offset of a call target."""
    op = words[0]
    if op == "frame":
        if len(words) < 2:
            raise ScriptError("%s: frame needs a frame number" % where)
        b1 = _num(words[1], where)
        b0 = 0
        for w in words[2:]:
            if w == "h":
                b0 |= 0x20
            elif w == "v":
                b0 |= 0x40
            elif w.startswith("d="):
                d = _num(w[2:], where)
                if d > 7:
                    raise ScriptError("%s: d= is 0-7" % where)
                b0 |= d
            elif w.startswith("m="):
                m = _num(w[2:], where)
                if m > 3:
                    raise ScriptError("%s: m= is 0-3" % where)
                b0 |= m << 3
            else:
                raise ScriptError("%s: unknown frame flag %s" % (where, w))
        return bytes([b0, b1])
    if op == "call":
        if len(words) != 2:
            raise ScriptError("%s: call takes one label" % where)
        t = resolve(words[1])
        return bytes([0xF1, t & 0xFF, t >> 8 & 0xFF])
    if op == "cmd":
        if len(words) < 2:
            raise ScriptError("%s: cmd needs a code" % where)
        c = _num(words[1], where)
        ops = words[2:]
    elif op in _GROUP_BY_NAME:
        g, first, count = _GROUP_BY_NAME[op]
        if len(words) < 2:
            raise ScriptError("%s: %s needs a number" % (where, op))
        k = _num(words[1], where)
        if k >= count:
            raise ScriptError("%s: %s takes 0-%d" % (where, op, count - 1))
        c = first + k
        ops = words[2:]
    elif (op, effect) in _BY_NAME:
        c = _BY_NAME[(op, effect)]
        ops = words[1:]
    else:
        raise ScriptError("%s: unknown command %s%s" % (where, op, " in an effect script"
                                                         if op in ACTOR_NAMES.values() else ""))
    if c < 0x80:
        raise ScriptError("%s: codes below $80 are frames" % where)
    n = cmd_len(c, effect)
    if len(ops) != n - 1:
        raise ScriptError("%s: %s takes %d operand byte(s), got %d" % (where, op, n - 1, len(ops)))
    return bytes([c] + [_num(t, where) for t in ops])
