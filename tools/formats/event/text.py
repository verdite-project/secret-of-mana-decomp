"""Dialogue text codec: the character table and the in-text control codes.

Everything here is derived from the text engine in bank $C0 (line builder at
$C0:16B8, control-code table at $C0:1A22, top-level dispatcher at $C0:012C); see
docs/formats/text.md.  The module converts between raw bytes and the bracketed
notation used inside quoted strings of the event script language.
"""

# --- single glyphs ($80-$D2; glyph bitmap = $D2:DC00 + 12 * (code - $80)) -------------

_PUNCT = {
    0xBF: ".", 0xC0: ",", 0xC1: "/", 0xC2: "'", 0xC3: "\u201c", 0xC4: "\u201d",
    0xC5: ":", 0xC6: "-", 0xC7: "%", 0xC8: "!", 0xC9: "&", 0xCA: "?", 0xCB: "(",
    0xCC: ")", 0xCD: "\u00d7", 0xCE: "\u25bc", 0xCF: "\u2190", 0xD0: "\u2192",
    0xD1: "\u2191", 0xD2: "\u2193",
}

CHAR_OF = {0x80: " "}
for _i in range(26):
    CHAR_OF[0x81 + _i] = chr(ord("a") + _i)
    CHAR_OF[0x9B + _i] = chr(ord("A") + _i)
for _i in range(10):
    CHAR_OF[0xB5 + _i] = chr(ord("0") + _i)
CHAR_OF.update(_PUNCT)
CODE_OF = {c: b for b, c in CHAR_OF.items()}

NEWLINE = 0x7F

# --- control codes ($50-$5F) ----------------------------------------------------------
# name, number of operand bytes.  Names follow what the handlers do (docs/formats/text.md).
CONTROL = {
    0x50: ("open", 0),
    0x51: ("close", 0),
    0x52: ("clear", 0),
    0x53: ("code53", 0),
    0x54: ("str_8CF", 1),
    0x55: ("str_832", 1),
    0x56: ("str_800", 1),
    0x57: ("name", 1),
    0x58: ("options", 0),
    0x59: ("col", 1),
    0x5A: ("option", 1),
    0x5B: ("choose", 0),
    0x5C: ("col_b", 1),
    0x5D: ("open_gold", 0),
    0x5E: ("close_gold", 0),
    0x5F: ("gold", 0),
}
CONTROL_BY_NAME = {name: (code, n) for code, (name, n) in CONTROL.items()}

# First string-table event id reached by each sub-string code (pointer-table offset in
# the $CA block / 2 + $400): $56 -> +$800, $55 -> +$864, $54 -> +$99E.
SUBSTRING_BASE = {0x56: 0x800, 0x55: 0x832, 0x54: 0x8CF}


def token_length(data, pos):
    """Length in bytes of the text-mode token at data[pos] (data[pos] >= $50)."""
    b = data[pos]
    if b in CONTROL:
        return 1 + CONTROL[b][1]
    return 1


def decode_tokens(data):
    """bytes of one text run -> string in script notation (without the quotes)."""
    out = []
    i = 0
    n = len(data)
    while i < n:
        b = data[i]
        if b in CHAR_OF:
            out.append(CHAR_OF[b])
            i += 1
        elif b == NEWLINE:
            out.append("\\n")
            i += 1
        elif b in CONTROL:
            name, nops = CONTROL[b]
            if nops and i + nops >= n:
                # truncated operand: fall back to a raw byte
                out.append("[$%02X]" % b)
                i += 1
                continue
            if nops:
                out.append("[%s %d]" % (name, data[i + 1]))
            else:
                out.append("[%s]" % name)
            i += 1 + nops
        else:
            out.append("[$%02X]" % b)
            i += 1
    return "".join(out)


class TextError(ValueError):
    pass


def _num(s):
    s = s.strip()
    if s.startswith("$"):
        return int(s[1:], 16)
    return int(s, 10)


def encode_string(s):
    """string in script notation (without the quotes) -> bytes."""
    out = bytearray()
    i = 0
    n = len(s)
    while i < n:
        c = s[i]
        if c == "\\":
            if i + 1 < n and s[i + 1] == "n":
                out.append(NEWLINE)
                i += 2
                continue
            raise TextError("unknown escape %r" % s[i:i + 2])
        if c == "[":
            j = s.find("]", i)
            if j < 0:
                raise TextError("unterminated [ in %r" % s)
            body = s[i + 1:j].strip()
            i = j + 1
            if body.startswith("$"):
                for part in body.split():
                    v = _num(part)
                    if not 0 <= v <= 0xFF:
                        raise TextError("byte out of range in [%s]" % body)
                    out.append(v)
                continue
            parts = body.split()
            if not parts or parts[0] not in CONTROL_BY_NAME:
                raise TextError("unknown control code [%s]" % body)
            code, nops = CONTROL_BY_NAME[parts[0]]
            if len(parts) - 1 != nops:
                raise TextError("[%s] takes %d operand(s)" % (parts[0], nops))
            out.append(code)
            for part in parts[1:]:
                v = _num(part)
                if not 0 <= v <= 0xFF:
                    raise TextError("operand out of range in [%s]" % body)
                out.append(v)
            continue
        if c not in CODE_OF:
            raise TextError("character %r is not in the dialogue font" % c)
        out.append(CODE_OF[c])
        i += 1
    return bytes(out)


# --- staff-roll blocks ($7D ... $7E, drawn by $CC:0900) --------------------------------

def decode_credits(body):
    """bytes between $7D and $7E -> string notation."""
    out = []
    i = 0
    while i < len(body):
        b = body[i]
        if b == 0x7F:
            out.append("\\n")
        elif b == 0x7C and i + 1 < len(body):
            out.append("[col %d]" % body[i + 1])
            i += 1
        elif 0x20 <= b < 0x7C and b not in (0x22, 0x5B, 0x5C, 0x5D):
            out.append(chr(b))
        else:
            out.append("[$%02X]" % b)
        i += 1
    return "".join(out)


def encode_credits(s):
    out = bytearray()
    i = 0
    n = len(s)
    while i < n:
        c = s[i]
        if c == "\\":
            if i + 1 < n and s[i + 1] == "n":
                out.append(0x7F)
                i += 2
                continue
            raise TextError("unknown escape %r" % s[i:i + 2])
        if c == "[":
            j = s.find("]", i)
            if j < 0:
                raise TextError("unterminated [ in %r" % s)
            body = s[i + 1:j].strip()
            i = j + 1
            if body.startswith("$"):
                for part in body.split():
                    out.append(_num(part) & 0xFF)
                continue
            parts = body.split()
            if len(parts) == 2 and parts[0] == "col":
                out.append(0x7C)
                out.append(_num(parts[1]) & 0xFF)
                continue
            raise TextError("unknown credits code [%s]" % body)
        v = ord(c)
        if not 0x20 <= v < 0x7C:
            raise TextError("character %r cannot appear in a credits block" % c)
        out.append(v)
        i += 1
    if 0x7E in out:
        raise TextError("a credits block cannot contain byte $7E")
    return bytes(out)
