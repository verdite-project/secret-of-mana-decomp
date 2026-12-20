"""Opcode table of the AI script VM (interpreter `C1:251A`, handler table `C1:2257`).

Every entry: opcode -> (handler, template, flow).  The template is the source form; the
words in braces are operand fields, everything else is literal text:

    {b}     one byte, written $XX
    {obj}   object selector byte: self ($80), ta ($81, target A = record byte $01AC),
            tb ($82, target B = $01AD), otherwise $XX (slot number $00-$7F, or $83-$FF
            = the per-character block at 7E:CA80 + $100 * character)
    {w}     16-bit little-endian value, written $XXXX
    {call}  16-bit big-endian script address (call target), written as a label
    {rel}   relative branch (1 or 2 bytes, see docs/formats/ai-scripts.md)

`flow`: "next" (falls through), "stop" (no successor: return, goto, end).
A {rel} field always means "may continue at the label"; {call} means "runs the label,
then continues".

The behaviour of every opcode is described in docs/formats/ai-scripts.md; the names are
derived from the handler code only.
"""

OPS = {}


def _op(code, handler, template, flow="next"):
    assert code not in OPS, code
    OPS[code] = (handler, template, flow)


_op(0x00, 0x02F8, "return", "stop")
_op(0x01, 0x0285, "goto {rel}", "stop")

# four 4-bit counters c0-c3 (record bytes $0146 low/high nibble, $0147 low/high nibble)
for n in range(4):
    _op(0x02 + n, (0x0645, 0x0655, 0x0665, 0x0675)[n], "jnz c%d, {rel}" % n)
    _op(0x06 + n, (0x0685, 0x0695, 0x06A5, 0x06B5)[n], "jz c%d, {rel}" % n)
    _op(0x0A + n, 0x1741 + 0x15 * n, "jne c%d, {b}, {rel}" % n)
    _op(0x0E + n, 0x1795 + 0x15 * n, "jeq c%d, {b}, {rel}" % n)
    _op(0x12 + n, (0x17E9, 0x1800, 0x1817, 0x182E)[n], "jgt c%d, {b}, {rel}" % n)
    _op(0x16 + n, (0x1845, 0x185A, 0x186F, 0x1884)[n], "jlt c%d, {b}, {rel}" % n)
    _op(0x1A + n, 0x05DA + 10 * n, "inc c%d" % n)
    _op(0x1E + n, 0x0602 + 10 * n, "dec c%d" % n)
    _op(0x25 + n, 0x16B8 + 15 * n, "set c%d, {b}" % n)
    _op(0x29 + n, (0x171D, 0x1726, 0x172F, 0x1738)[n], "rand c%d, {b}" % n)
for n in range(1, 4):
    _op(0x21 + n, (0x062A, 0x0633, 0x063C)[n - 1], "mov c%d, c0" % n)

# tests of a byte in an object record (record byte $0180 + offset)
_op(0x2D, 0x2042, "jvset {obj}, {b}, {b}, {rel}")
_op(0x2E, 0x205A, "jvclr {obj}, {b}, {b}, {rel}")
_op(0x2F, 0x2072, "jvlt {obj}, {b}, {b}, {rel}")
_op(0x30, 0x208A, "jvgt {obj}, {b}, {b}, {rel}")
_op(0xBA, 0x20A4, "jvset16 {obj}, {b}, {w}, {rel}")
_op(0xBB, 0x20BE, "jvclr16 {obj}, {b}, {w}, {rel}")
_op(0xBC, 0x20D8, "jvlt16 {obj}, {b}, {w}, {rel}")
_op(0xBD, 0x20F2, "jvgt16 {obj}, {b}, {w}, {rel}")
_op(0xDA, 0x210E, "vor {obj}, {b}, {b}")
_op(0xDB, 0x2124, "vand {obj}, {b}, {b}")
_op(0xDC, 0x213A, "vset {obj}, {b}, {b}")

# searches.  Groups: party = slots 0-2; monster = slots 3-5 with type < $80;
# special = slots 0-11 with type >= $83.  Distance classes (C1:0358): 1 (<=16 px),
# 2 (<=32), 4 (<=48), 8 (<=64), $10 (<=96), $30 (farther).
_DIST = ["d==1", "d==2", "d==4", "d==8", "d<=2", "d<=4", "d<=8", "d<=30"]
_GRID = {   # column -> handlers for _DIST rows (None = no such opcode)
    "party":   [0x08AC, 0x08F3, 0x093A, 0x0981, 0x0A01, 0x0A4A, 0x0A93, 0x0ADC],
    "monster": [0x0B23, 0x0B6A, 0x0BB1, 0x0BF8, 0x0C41, 0x0C8A, 0x0CD3, None],
    "special": [0x0DB1, 0x0DF8, 0x0E3F, 0x0E86, 0x0ECF, 0x0F18, 0x0F61, None],
    "ta":      [0x1195, 0x11AA, 0x11BF, 0x11D4, 0x11E9, 0x1200, 0x1217, 0x122E],
    "tb":      [0x1286, 0x129B, 0x12B0, 0x12C5, 0x12DA, 0x12F1, 0x1308, 0x125A],
}
# opcode layout of $31-$58: six columns for rows d==1..d==8, five for d<=2..d<=8
_cols6 = ["party", "monster", "special", "ta", "tb", "slot"]
_cols5 = ["party", "monster", "special", "ta", "tb"]
_SLOT = [0x1899, 0x18C4, 0x18EF, 0x191A]
code = 0x31
for row in range(4):
    for col in _cols6:
        if col == "slot":
            _op(code, _SLOT[row], "jnotslot {b}, %s, {rel}" % _DIST[row])
        elif col in ("ta", "tb"):
            _op(code, _GRID[col][row], "jnot %s, %s, {rel}" % (col, _DIST[row]))
        else:
            _op(code, _GRID[col][row], "jnfind %s, %s, {rel}" % (col, _DIST[row]))
        code += 1
for row in range(4, 7):
    for col in _cols5:
        if col in ("ta", "tb"):
            _op(code, _GRID[col][row], "jnot %s, %s, {rel}" % (col, _DIST[row]))
        else:
            _op(code, _GRID[col][row], "jnfind %s, %s, {rel}" % (col, _DIST[row]))
        code += 1
assert code == 0x58
_op(0x58, 0x0ADC, "jnfind party, d<=30, {rel}")
_op(0x59, 0x122E, "jnot ta, d<=30, {rel}")
_op(0x5A, 0x1245, "jnot ta, d>=10, {rel}")
_op(0x5B, 0x125A, "jnot tb, d<=30, {rel}")
_op(0x5C, 0x1271, "jnot tb, d>=10, {rel}")
_op(0x5D, 0x1367, "seta party, d>=10")
_op(0x5E, 0x1515, "setb party, d>=10")
_op(0x5F, 0x2194, "joffscreen {obj}, {rel}")
_op(0x60, 0x21DD, "jonscreen {obj}, {rel}")
_op(0x61, 0x1FC8, "op_61")
_op(0x62, 0x1CB0, "op_62 {rel}")
# direction tests (C1:0404: vline = within 16 px of the same column, hline = of the same row;
# up/down/left/right = the main axis of the offset; see the doc)
_op(0x63, 0x06FD, "jnfind party, vline, {rel}")
_op(0x64, 0x078D, "op_64 {rel}")
_op(0x65, 0x081D, "jnfind special, vline, {rel}")
_op(0x66, 0x0F71, "jnot ta, vline, d<=8, {rel}")
_op(0x67, 0x102B, "jnot tb, vline, d<=8, {rel}")
_op(0x68, 0x0F90, "jnot ta, vline, d<=4, {rel}")
_op(0x69, 0x104A, "jnot tb, vline, d<=4, {rel}")
_op(0x6A, 0x0FAF, "jnot ta, vline, d<=30, {rel}")
_op(0x6B, 0x1069, "jnot tb, vline, d<=30, {rel}")
_op(0x6C, 0x0745, "jnfind party, hline, {rel}")
_op(0x6D, 0x07D5, "op_6D {rel}")
_op(0x6E, 0x0865, "jnfind special, hline, {rel}")
_op(0x6F, 0x0FCE, "jnot ta, hline, d<=8, {rel}")
_op(0x70, 0x1088, "jnot tb, hline, d<=8, {rel}")
_op(0x71, 0x0FED, "jnot ta, hline, d<=4, {rel}")
_op(0x72, 0x10A7, "jnot tb, hline, d<=4, {rel}")
_op(0x73, 0x100C, "jnot ta, hline, d<=30, {rel}")
_op(0x74, 0x10C6, "jnot tb, hline, d<=30, {rel}")
_op(0x75, 0x10E5, "jnot ta, up, {rel}")
_op(0x76, 0x113D, "jnot tb, horiz, {rel}")
_op(0x77, 0x10FB, "jnot ta, down, {rel}")
_op(0x78, 0x1153, "jnot tb, horiz.b, {rel}")
_op(0x79, 0x1111, "jnot ta, left, {rel}")
_op(0x7A, 0x1169, "jnot tb, horiz.c, {rel}")
_op(0x7B, 0x1127, "jnot ta, right, {rel}")
_op(0x7C, 0x117F, "jnot tb, horiz.d, {rel}")

# position mark
_op(0x9D, 0x214D, "jstill {rel}")
_op(0x9E, 0x2168, "jmoved {rel}")
_op(0x9F, 0x2183, "mark")

# target A / target B selection
_op(0xA0, 0x14C5, "seta none")
_op(0xA1, 0x14BC, "seta tb")
_op(0xA4, 0x14AB, "seta self")
_op(0xC0, 0x164F, "setb none")
_op(0xC1, 0x1646, "setb ta")
_op(0xC4, 0x1635, "setb self")
_SETA = [0x131F, 0x13AF, 0x142D, 0x1331, 0x13C1, 0x143F, 0x1343, 0x13D3, 0x1451, 0x1355,
         0x13E5, 0x1463, 0x1379, 0x13F7, 0x1475, 0x138B, 0x1409, 0x1487, 0x139D, 0x141B,
         0x1499]
_SETB = [0x14CD, 0x155D, 0x15DB, 0x14DF, 0x156F, 0x15ED, 0x14F1, 0x1581, 0x15FF, 0x1503,
         0x1593, 0x1611, 0x1527, 0x15A5, 0x1623, 0x1539, 0x15B7, None, 0x154B, 0x15C9, None]
for i in range(21):
    row, col = divmod(i, 3)
    grp = ("party", "monster", "special")[col]
    _op(0xA5 + i, _SETA[i], "seta %s, %s" % (grp, _DIST[row]))
    if _SETB[i] is not None:
        _op(0xC5 + i, _SETB[i], "setb %s, %s" % (grp, _DIST[row]))
_op(0xD6, 0x0D20, "jnfind_seta monster, d<20, {rel}")
_op(0xF0, 0x1FD1, "seta {b}")
_op(0xF1, 0x1FDE, "setb {b}")

# actions: set the record's action state ($0140) and its parameters ($0141-$0143)
_op(0xE0, 0x1C8E, "act_c1 {b}, {b}, {b}")
_op(0xE3, 0x1C24, "act_c1 moving, {b}, {b}")
_op(0xE4, 0x19FE, "act_c1 to_ta, {b}, {b}")
_op(0xE5, 0x1A40, "act_c1 to_tb, {b}, {b}")
_op(0xE6, 0x1A82, "act_c1 from_ta, {b}, {b}")
_op(0xE7, 0x1AC8, "act_c1 from_tb, {b}, {b}")
_op(0xBE, 0x1B0E, "act_c1 to_ta4, {b}, {b}")
_op(0xBF, 0x1B51, "act_c1 from_ta4, {b}, {b}")
_op(0xFD, 0x1B98, "act_c1 to_ta_sign, {b}, {b}")
_op(0xFE, 0x1BDC, "act_c1 from_ta_sign, {b}, {b}")
_op(0xE1, 0x1D52, "act_01")
_op(0xE8, 0x1D5C, "act_02")
_op(0xDF, 0x1D74, "act_02_clear")
_op(0xFA, 0x1D8E, "act_02 {b}")
_op(0xEC, 0x1DAA, "act_03")
_op(0xEE, 0x1DF8, "act_04")
_op(0xF3, 0x1DCD, "act_06")
_op(0xF4, 0x1DB4, "act_07")
_op(0xE2, 0x1E02, "act_40 {b}")
_op(0xED, 0x1F37, "act_43 {b}")
_op(0xE9, 0x1E47, "act_44 {b}, {b}")
_op(0xEA, 0x1E98, "act_44_all {b}, {b}")
_op(0xEF, 0x1F4B, "act_81 {b}, {b}")
_op(0xF7, 0x1F98, "act_82 {b}, {b}")
_op(0xEB, 0x1F66, "act_c0 {b}, {b}")

_op(0xF2, 0x2226, "op_F2 {b}, {rel}")
_op(0xF5, 0x0D63, "jmonsters_gt {b}, {rel}")
_op(0xF6, 0x1CFF, "op_F6 {rel}")
_op(0xF9, 0x19F1, "set_19b {b}")
_op(0xFB, 0x1657, "set_19b c0")
_op(0xFC, 0x1673, "op_FC")
_op(0xFF, 0x02B7, "call {call}")

# every opcode that runs C1:0100: stop the script and restart it from its type's entry
END_OPCODES = [c for c in range(0x7D, 0x9D)] + [0xA2, 0xA3, 0xC2, 0xC3, 0xD9, 0xDD, 0xDE, 0xF8]
DEFAULT_END = 0xF8
for c in END_OPCODES:
    _op(c, 0x0100, "end" if c == DEFAULT_END else "end $%02X" % c, "stop")

assert len(OPS) == 256, sorted(set(range(256)) - set(OPS))
