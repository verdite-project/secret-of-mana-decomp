"""Event VM opcode model (interpreter at $C1:E8D3, dispatch table $01:E922).

Every entry is derived from the handler code; docs/formats/event-script.md has the
prose.  Operand kinds:

    b   one byte
    w   16-bit little-endian word
    e   event id: low 3 bits of the opcode are bits 8-10, next byte is bits 0-7
    m   map-entrance id: low 2 bits of the opcode are bits 8-9, next byte is bits 0-7

`cond` opcodes test something and then either fall into the next two bytes or skip
them (the VM adds 2 to the script pointer); they are written as `if ...:` in source.
Opcodes whose handler is not understood keep the name `op_XX`; their operand layout
is still exact.
"""

from collections import namedtuple

Op = namedtuple("Op", "first last name operands handler cond")


def _op(first, last, name, operands, handler, cond=False):
    return Op(first, last, name, operands, handler, cond)


OPS = [
    _op(0x00, 0x00, "end",            "",     0xE9C4),
    _op(0x01, 0x01, "yield",          "",     0xE9E7),
    _op(0x02, 0x02, "return",         "",     0xE9EC),
    _op(0x03, 0x03, "gather_party",   "",     0xE9FB),
    _op(0x04, 0x04, "op_04",          "",     0xEA26),
    _op(0x05, 0x05, "op_05",          "",     0xEA26),
    _op(0x06, 0x06, "hold_party",     "",     0xEA43),
    _op(0x07, 0x07, "release_party",  "",     0xEA4E),
    _op(0x08, 0x08, "wait_moves",     "",     0xEA59),
    _op(0x09, 0x09, "refresh_objects","",     0xEA62),
    _op(0x0A, 0x0A, "op_0A",          "",     0xEA99),
    _op(0x0B, 0x0B, "save_map",       "",     0xEAA3),
    _op(0x0C, 0x0C, "clear_saved_map", "",    0xEAAD),
    _op(0x0D, 0x0D, "warp_saved_map", "",     0xEAB4),
    _op(0x0E, 0x0E, "shop_sell",      "",     0xEAC1),
    _op(0x0F, 0x0F, "shop_forge",     "",     0xEAD6),
    _op(0x10, 0x17, "jump",           "e",    0xEAF0),
    _op(0x18, 0x1B, "warp",           "m",    0xEB07),
    _op(0x1C, 0x1C, "op_1C",          "b",    0xEB19),
    _op(0x1D, 0x1D, "op_1D",          "b",    0xEB2F),
    _op(0x1E, 0x1E, "give_item",      "b",    0xEB50),
    _op(0x1F, 0x1F, "op_1F",          "b",    0xEB63),
    _op(0x20, 0x27, "call",           "e",    0xEBF2),
    _op(0x28, 0x28, "wait",           "b",    0xEC1A),
    _op(0x29, 0x29, "inc_flag",       "b",    0xEC46),
    _op(0x2A, 0x2A, "dec_flag",       "b",    0xEC7F),
    _op(0x2B, 0x2B, "party_add",      "b",    0xECA0),
    _op(0x2C, 0x2C, "party_remove",   "b",    0xED01),
    _op(0x2D, 0x2D, "op_2D",          "b",    0xED35),   # some sub-ops add a word, see op_2d_has_word
    _op(0x2E, 0x2E, "shop_buy",       "b",    0xEDD2),
    _op(0x2F, 0x2F, "restore",        "b",    0xEDEF),
    _op(0x30, 0x30, "set_flag",       "bb",   0xEE8C),
    _op(0x31, 0x31, "op_31",          "bb",   0xEEA9),
    _op(0x32, 0x32, "walk",           "bb",   0xEEEA),
    _op(0x33, 0x33, "op_33",          "w",    0xEFB8),
    _op(0x34, 0x34, "op_34",          "bb",   0xEFD1),
    _op(0x35, 0x35, "op_35",          "",     0xEFDF),
    _op(0x36, 0x36, "add_gold",       "w",    0xEFE7),
    _op(0x37, 0x37, "sub_gold",       "w",    0xEFE7),
    _op(0x38, 0x38, "trigger",        "b",    0xEFFA, True),
    _op(0x39, 0x39, "set_byte",       "bbb",  0xF010),
    _op(0x3A, 0x3A, "op_3A",          "bw",   0xF04B),
    _op(0x3B, 0x3B, "op_3B",          "b",    0xF06F, True),
    _op(0x3C, 0x3C, "player_count",    "b",    0xF0C6, True),
    _op(0x3D, 0x3D, "op_3D",          "",     0xF0E9),
    _op(0x3E, 0x3E, "op_3E",          "",     0xF0EA),
    _op(0x3F, 0x3F, "op_3F",          "",     0xF0EB),
    _op(0x40, 0x40, "sound",          "bbbb", 0xF0EC),
    _op(0x41, 0x41, "op_41",          "bbw",  0xF10E),
    _op(0x42, 0x42, "flag",           "bb",   0xF140, True),
    _op(0x43, 0x43, "op_43",          "bb",   0xF16F),
    _op(0x44, 0x44, "op_44",          "",     0xF1CB),
    _op(0x45, 0x45, "op_45",          "",     0xF1CC),
    _op(0x46, 0x46, "op_46",          "",     0xF1CD),
    _op(0x47, 0x47, "op_47",          "",     0xF1CE),
    _op(0x48, 0x48, "op_48",          "bbb",  0xF1CF),
    _op(0x49, 0x4E, "byte",           "bbb",  0xF1F1, True),
    _op(0x4F, 0x4F, "op_4F",          "",     0xF279),
]

BY_OPCODE = {}
for _o in OPS:
    for _c in range(_o.first, _o.last + 1):
        BY_OPCODE[_c] = _o
BY_NAME = {o.name: o for o in OPS if not o.cond and o.name != "walk"}   # walk/face: script.py
assert len(BY_OPCODE) == 0x50

# comparison operators of opcodes $49-$4E (opcode & 7 -> operator)
BYTE_COND = {0x49: ">=", 0x4A: "<=", 0x4B: "&", 0x4C: "|", 0x4D: "!=", 0x4E: "=="}
BYTE_COND_OPCODE = {v: k for k, v in BYTE_COND.items()}

OPERAND_SIZE = {"b": 1, "w": 2, "e": 1, "m": 1}


def op_2d_has_word(sub):
    """Opcode $2D carries a 16-bit operand after the sub-op byte for these sub-ops."""
    return sub in (5, 6) or 0x80 <= sub < 0x90


def length(data, pos):
    """Length of the bytecode instruction at data[pos] (data[pos] < $50)."""
    code = data[pos]
    op = BY_OPCODE[code]
    n = 1 + sum(OPERAND_SIZE[k] for k in op.operands)
    if code == 0x2D and pos + 1 < len(data) and op_2d_has_word(data[pos + 1]):
        n += 2
    return n
