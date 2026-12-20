"""65816 opcode table + single-instruction decoder + HiROM address helpers.
Shared by the other survey scripts."""

_T = """
00 BRK i8|01 ORA dxi|02 COP i8|03 ORA sr|04 TSB d|05 ORA d|06 ASL d|07 ORA dil|08 PHP imp|09 ORA im|0A ASL acc|0B PHD imp|0C TSB a|0D ORA a|0E ASL a|0F ORA al
10 BPL r|11 ORA diy|12 ORA di|13 ORA sry|14 TRB d|15 ORA dx|16 ASL dx|17 ORA dily|18 CLC imp|19 ORA ay|1A INC acc|1B TCS imp|1C TRB a|1D ORA ax|1E ASL ax|1F ORA alx
20 JSR a|21 AND dxi|22 JSL al|23 AND sr|24 BIT d|25 AND d|26 ROL d|27 AND dil|28 PLP imp|29 AND im|2A ROL acc|2B PLD imp|2C BIT a|2D AND a|2E ROL a|2F AND al
30 BMI r|31 AND diy|32 AND di|33 AND sry|34 BIT dx|35 AND dx|36 ROL dx|37 AND dily|38 SEC imp|39 AND ay|3A DEC acc|3B TSC imp|3C BIT ax|3D AND ax|3E ROL ax|3F AND alx
40 RTI imp|41 EOR dxi|42 WDM i8|43 EOR sr|44 MVP bm|45 EOR d|46 LSR d|47 EOR dil|48 PHA imp|49 EOR im|4A LSR acc|4B PHK imp|4C JMP a|4D EOR a|4E LSR a|4F EOR al
50 BVC r|51 EOR diy|52 EOR di|53 EOR sry|54 MVN bm|55 EOR dx|56 LSR dx|57 EOR dily|58 CLI imp|59 EOR ay|5A PHY imp|5B TCD imp|5C JML al|5D EOR ax|5E LSR ax|5F EOR alx
60 RTS imp|61 ADC dxi|62 PER rl|63 ADC sr|64 STZ d|65 ADC d|66 ROR d|67 ADC dil|68 PLA imp|69 ADC im|6A ROR acc|6B RTL imp|6C JMP ai|6D ADC a|6E ROR a|6F ADC al
70 BVS r|71 ADC diy|72 ADC di|73 ADC sry|74 STZ dx|75 ADC dx|76 ROR dx|77 ADC dily|78 SEI imp|79 ADC ay|7A PLY imp|7B TDC imp|7C JMP axi|7D ADC ax|7E ROR ax|7F ADC alx
80 BRA r|81 STA dxi|82 BRL rl|83 STA sr|84 STY d|85 STA d|86 STX d|87 STA dil|88 DEY imp|89 BIT im|8A TXA imp|8B PHB imp|8C STY a|8D STA a|8E STX a|8F STA al
90 BCC r|91 STA diy|92 STA di|93 STA sry|94 STY dx|95 STA dx|96 STX dy|97 STA dily|98 TYA imp|99 STA ay|9A TXS imp|9B TXY imp|9C STZ a|9D STA ax|9E STZ ax|9F STA alx
A0 LDY ix|A1 LDA dxi|A2 LDX ix|A3 LDA sr|A4 LDY d|A5 LDA d|A6 LDX d|A7 LDA dil|A8 TAY imp|A9 LDA im|AA TAX imp|AB PLB imp|AC LDY a|AD LDA a|AE LDX a|AF LDA al
B0 BCS r|B1 LDA diy|B2 LDA di|B3 LDA sry|B4 LDY dx|B5 LDA dx|B6 LDX dy|B7 LDA dily|B8 CLV imp|B9 LDA ay|BA TSX imp|BB TYX imp|BC LDY ax|BD LDA ax|BE LDX ay|BF LDA alx
C0 CPY ix|C1 CMP dxi|C2 REP i8|C3 CMP sr|C4 CPY d|C5 CMP d|C6 DEC d|C7 CMP dil|C8 INY imp|C9 CMP im|CA DEX imp|CB WAI imp|CC CPY a|CD CMP a|CE DEC a|CF CMP al
D0 BNE r|D1 CMP diy|D2 CMP di|D3 CMP sry|D4 PEI d|D5 CMP dx|D6 DEC dx|D7 CMP dily|D8 CLD imp|D9 CMP ay|DA PHX imp|DB STP imp|DC JML ail|DD CMP ax|DE DEC ax|DF CMP alx
E0 CPX ix|E1 SBC dxi|E2 SEP i8|E3 SBC sr|E4 CPX d|E5 SBC d|E6 INC d|E7 SBC dil|E8 INX imp|E9 SBC im|EA NOP imp|EB XBA imp|EC CPX a|ED SBC a|EE INC a|EF SBC al
F0 BEQ r|F1 SBC diy|F2 SBC di|F3 SBC sry|F4 PEA a|F5 SBC dx|F6 INC dx|F7 SBC dily|F8 SED imp|F9 SBC ay|FA PLX imp|FB XCE imp|FC JSR axi|FD SBC ax|FE INC ax|FF SBC alx
"""
OPS = [None] * 256
for ent in _T.replace("\n", "|").split("|"):
    ent = ent.strip()
    if not ent:
        continue
    h, mn, mode = ent.split()
    OPS[int(h, 16)] = (mn, mode)
assert all(OPS)

BASELEN = {"imp": 1, "acc": 1, "i8": 2, "d": 2, "dx": 2, "dy": 2, "di": 2, "dxi": 2, "diy": 2,
           "dil": 2, "dily": 2, "sr": 2, "sry": 2, "r": 2, "a": 3, "ax": 3, "ay": 3, "ai": 3,
           "axi": 3, "ail": 3, "rl": 3, "bm": 3, "al": 4, "alx": 4}


def oplen(op, m, x):
    mode = OPS[op][1]
    if mode == "im":
        return 2 if m else 3
    if mode == "ix":
        return 2 if x else 3
    return BASELEN[mode]


OVERLAYS = []   # (start24, end24_exclusive, virtual_offset) for RAM-resident (decompressed) code


def to_off(addr24):
    """SNES 24-bit address -> file offset for a 2 MB HiROM, or None if not ROM.
    RAM overlays (decompressed code) map to virtual offsets >= 0x200000."""
    for (s, e, vo) in OVERLAYS:
        if s <= addr24 < e:
            return vo + addr24 - s
    b = addr24 >> 16
    a = addr24 & 0xFFFF
    if b in (0x7E, 0x7F):
        return None
    if (b & 0x7F) < 0x40:
        if a < 0x8000:
            return None
        return ((b & 0x1F) << 16) | a
    return ((b & 0x1F) << 16) | a


def norm(addr24):
    """Normalise to a canonical SNES address: $C0-$DF for ROM."""
    off = to_off(addr24)
    if off is None:
        return None
    return 0xC00000 | off


def fmt(mn, mode, operand, pc, ln):
    b = operand
    if mode in ("imp",):
        return mn
    if mode == "acc":
        return mn + " A"
    if mode in ("im", "ix"):
        return "%s #$%0*X" % (mn, (ln - 1) * 2, b)
    if mode == "i8":
        return "%s #$%02X" % (mn, b)
    if mode == "d":
        return "%s $%02X" % (mn, b)
    if mode == "dx":
        return "%s $%02X,X" % (mn, b)
    if mode == "dy":
        return "%s $%02X,Y" % (mn, b)
    if mode == "di":
        return "%s ($%02X)" % (mn, b)
    if mode == "dxi":
        return "%s ($%02X,X)" % (mn, b)
    if mode == "diy":
        return "%s ($%02X),Y" % (mn, b)
    if mode == "dil":
        return "%s [$%02X]" % (mn, b)
    if mode == "dily":
        return "%s [$%02X],Y" % (mn, b)
    if mode == "sr":
        return "%s $%02X,S" % (mn, b)
    if mode == "sry":
        return "%s ($%02X,S),Y" % (mn, b)
    if mode == "a":
        return "%s $%04X" % (mn, b)
    if mode == "ax":
        return "%s $%04X,X" % (mn, b)
    if mode == "ay":
        return "%s $%04X,Y" % (mn, b)
    if mode == "ai":
        return "%s ($%04X)" % (mn, b)
    if mode == "axi":
        return "%s ($%04X,X)" % (mn, b)
    if mode == "ail":
        return "%s [$%04X]" % (mn, b)
    if mode == "al":
        return "%s $%06X" % (mn, b)
    if mode == "alx":
        return "%s $%06X,X" % (mn, b)
    if mode == "r":
        t = (pc + 2 + (b - 256 if b > 127 else b)) & 0xFFFF
        return "%s $%04X" % (mn, t)
    if mode == "rl":
        t = (pc + 3 + (b - 65536 if b > 32767 else b)) & 0xFFFF
        return "%s $%04X" % (mn, t)
    if mode == "bm":
        return "%s $%02X,$%02X" % (mn, b >> 8, b & 0xFF)
    return mn + " ?"


def disasm(rom, addr24, m, x, count=40, stop_at_ret=False):
    """Linear disassembly, tracking REP/SEP. Returns list of text lines."""
    out = []
    for _ in range(count):
        off = to_off(addr24)
        if off is None:
            out.append("%06X: <not ROM>" % addr24)
            break
        op = rom[off]
        mn, mode = OPS[op]
        ln = oplen(op, m, x)
        operand = int.from_bytes(rom[off + 1:off + ln], "little")
        raw = " ".join("%02X" % v for v in rom[off:off + ln])
        out.append("%06X: %-12s %s   %s" % (addr24, raw, fmt(mn, mode, operand, addr24 & 0xFFFF, ln),
                                             "[m%d x%d]" % (m, x) if mn in ("REP", "SEP", "PLP") else ""))
        if mn == "REP":
            if operand & 0x20: m = 0
            if operand & 0x10: x = 0
        elif mn == "SEP":
            if operand & 0x20: m = 1
            if operand & 0x10: x = 1
        addr24 = (addr24 & 0xFF0000) | ((addr24 + ln) & 0xFFFF)
        if stop_at_ret and mn in ("RTS", "RTL", "RTI", "JMP", "JML", "BRA", "BRL"):
            break
    return out


if __name__ == "__main__":
    import sys
    rom = open(sys.argv[1], "rb").read()
    a = int(sys.argv[2], 16)
    m = int(sys.argv[3]) if len(sys.argv) > 3 else 1
    x = int(sys.argv[4]) if len(sys.argv) > 4 else 1
    n = int(sys.argv[5]) if len(sys.argv) > 5 else 40
    print("\n".join(disasm(rom, a, m, x, n)))
