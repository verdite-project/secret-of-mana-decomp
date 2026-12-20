"""Minimal 65816 interpreter, used only to check the Python decoders against the game's
own routines (`cli.py selftest`). Native mode, binary arithmetic, no interrupts.

Memory model: HiROM. Banks $40-$7D/$C0-$FF = ROM, $00-$3F/$80-$BF upper half = ROM,
$7E/$7F = work RAM, $00-$3F:$0000-$1FFF = first 8 KB of work RAM. Hardware registers
are plain latches; the unsigned multiplier ($4202/$4203 -> $4216) is the only device
modelled. A write hook can observe register writes.
"""

_T = """
00 BRK i8|01 ORA dxi|02 COP i8|03 ORA sr|04 TSB d|05 ORA d|06 ASL d|07 ORA dil|08 PHP imp|09 ORA im|0A ASL acc|0B PHD imp|0C TSB a|0D ORA a|0E ASL a|0F ORA al
10 BPL r|11 ORA diy|12 ORA di|13 ORA sry|14 TRB d|15 ORA dx|16 ASL dx|17 ORA dily|18 CLC imp|19 ORA ay|1A INA acc|1B TCS imp|1C TRB a|1D ORA ax|1E ASL ax|1F ORA alx
20 JSR a|21 AND dxi|22 JSL al|23 AND sr|24 BIT d|25 AND d|26 ROL d|27 AND dil|28 PLP imp|29 AND im|2A ROL acc|2B PLD imp|2C BIT a|2D AND a|2E ROL a|2F AND al
30 BMI r|31 AND diy|32 AND di|33 AND sry|34 BIT dx|35 AND dx|36 ROL dx|37 AND dily|38 SEC imp|39 AND ay|3A DEA acc|3B TSC imp|3C BIT ax|3D AND ax|3E ROL ax|3F AND alx
40 RTI imp|41 EOR dxi|42 WDM i8|43 EOR sr|44 MVP bm|45 EOR d|46 LSR d|47 EOR dil|48 PHA imp|49 EOR im|4A LSR acc|4B PHK imp|4C JMP a|4D EOR a|4E LSR a|4F EOR al
50 BVC r|51 EOR diy|52 EOR di|53 EOR sry|54 MVN bm|55 EOR dx|56 LSR dx|57 EOR dily|58 CLI imp|59 EOR ay|5A PHY imp|5B TCD imp|5C JML al|5D EOR ax|5E LSR ax|5F EOR alx
60 RTS imp|61 ADC dxi|62 PER rl|63 ADC sr|64 STZ d|65 ADC d|66 ROR d|67 ADC dil|68 PLA imp|69 ADC im|6A ROR acc|6B RTL imp|6C JMP ai|6D ADC a|6E ROR a|6F ADC al
70 BVS r|71 ADC diy|72 ADC di|73 ADC sry|74 STZ dx|75 ADC dx|76 ROR dx|77 ADC dily|78 SEI imp|79 ADC ay|7A PLY imp|7B TDC imp|7C JMP axi|7D ADC ax|7E ROR ax|7F ADC alx
80 BRA r|81 STA dxi|82 BRL rl|83 STA sr|84 STY d|85 STA d|86 STX d|87 STA dil|88 DEY imp|89 BIT im|8A TXA imp|8B PHB imp|8C STY a|8D STA a|8E STX a|8F STA al
90 BCC r|91 STA diy|92 STA di|93 STA sry|94 STY dx|95 STA dx|96 STX dy|97 STA dily|98 TYA imp|99 STA ay|9A TXS imp|9B TXY imp|9C STZ a|9D STA ax|9E STZ ax|9F STA alx
A0 LDY ix|A1 LDA dxi|A2 LDX ix|A3 LDA sr|A4 LDY d|A5 LDA d|A6 LDX d|A7 LDA dil|A8 TAY imp|A9 LDA im|AA TAX imp|AB PLB imp|AC LDY a|AD LDA a|AE LDX a|AF LDA al
B0 BCS r|B1 LDA diy|B2 LDA di|B3 LDA sry|B4 LDY dx|B5 LDA dx|B6 LDX dy|B7 LDA dily|B8 CLV imp|B9 LDA ay|BA TSX imp|BB TYX imp|BC LDY ax|BD LDA ax|BE LDX ay|BF LDA alx
C0 CPY ix|C1 CMP dxi|C2 REP i8|C3 CMP sr|C4 CPY d|C5 CMP d|C6 DEC d|C7 CMP dil|C8 INY imp|C9 CMP im|CA DEX imp|CB WAI imp|CC CPY a|CD CMP a|CE DEC a|CF CMP al
D0 BNE r|D1 CMP diy|D2 CMP di|D3 CMP sry|D4 PEI di|D5 CMP dx|D6 DEC dx|D7 CMP dily|D8 CLD imp|D9 CMP ay|DA PHX imp|DB STP imp|DC JML ail|DD CMP ax|DE DEC ax|DF CMP alx
E0 CPX ix|E1 SBC dxi|E2 SEP i8|E3 SBC sr|E4 CPX d|E5 SBC d|E6 INC d|E7 SBC dil|E8 INX imp|E9 SBC im|EA NOP imp|EB XBA imp|EC CPX a|ED SBC a|EE INC a|EF SBC al
F0 BEQ r|F1 SBC diy|F2 SBC di|F3 SBC sry|F4 PEA a|F5 SBC dx|F6 INC dx|F7 SBC dily|F8 SED imp|F9 SBC ay|FA PLX imp|FB XCE imp|FC JSR axi|FD SBC ax|FE INC ax|FF SBC alx
"""
OPS = [None] * 256
for _e in _T.replace("\n", "|").split("|"):
    _e = _e.strip()
    if _e:
        _h, _mn, _mode = _e.split()
        OPS[int(_h, 16)] = (_mn, _mode)

FN, FV, FM, FX, FD, FI, FZ, FC = 0x80, 0x40, 0x20, 0x10, 0x08, 0x04, 0x02, 0x01
BRANCH = {"BPL": (FN, 0), "BMI": (FN, 1), "BVC": (FV, 0), "BVS": (FV, 1),
          "BCC": (FC, 0), "BCS": (FC, 1), "BNE": (FZ, 0), "BEQ": (FZ, 1)}
STOP = 0xFFFFFF       # return address that ends a call


class Halt(Exception):
    pass


class CPU:
    def __init__(self, rom):
        self.rom = rom
        self.ram = bytearray(0x20000)
        self.io = bytearray(0x10000)
        self.A = self.X = self.Y = 0
        self.S = 0x1FF0
        self.D = 0
        self.DB = 0
        self.PB = 0
        self.PC = 0
        self.P = FM | FX | FI
        self.write_hook = None
        self.steps = 0

    # ---- memory
    def rd(self, a):
        a &= 0xFFFFFF
        b, lo = a >> 16, a & 0xFFFF
        if b in (0x7E, 0x7F):
            return self.ram[(b & 1) << 16 | lo]
        if (b & 0x7F) >= 0x40:
            return self.rom[(b & 0x3F) << 16 | lo]
        if lo < 0x2000:
            return self.ram[lo]
        if lo >= 0x8000:
            return self.rom[(b & 0x3F) << 16 | lo]
        if lo == 0x4216:
            return (self.io[0x4202] * self.io[0x4203]) & 0xFF
        if lo == 0x4217:
            return (self.io[0x4202] * self.io[0x4203]) >> 8
        return self.io[lo]

    def wr(self, a, v):
        a &= 0xFFFFFF
        b, lo = a >> 16, a & 0xFFFF
        if b in (0x7E, 0x7F):
            self.ram[(b & 1) << 16 | lo] = v
        elif (b & 0x7F) >= 0x40 or lo >= 0x8000:
            raise Halt("write to ROM %06X at %02X:%04X" % (a, self.PB, self.PC))
        elif lo < 0x2000:
            self.ram[lo] = v
        else:
            self.io[lo] = v
            if self.write_hook:
                self.write_hook(self, lo, v)

    def rd16(self, a):
        return self.rd(a) | self.rd((a & 0xFF0000) | ((a + 1) & 0xFFFF)) << 8

    def rd16l(self, a):         # no bank wrap (absolute long indexed data)
        return self.rd(a) | self.rd(a + 1) << 8

    # ---- stack
    def push(self, v):
        self.ram[self.S] = v
        self.S = (self.S - 1) & 0xFFFF

    def pull(self):
        self.S = (self.S + 1) & 0xFFFF
        return self.ram[self.S]

    def push16(self, v):
        self.push(v >> 8)
        self.push(v & 0xFF)

    def pull16(self):
        lo = self.pull()
        return lo | self.pull() << 8

    # ---- helpers
    def fetch(self):
        v = self.rd(self.PB << 16 | self.PC)
        self.PC = (self.PC + 1) & 0xFFFF
        return v

    def fetch16(self):
        lo = self.fetch()
        return lo | self.fetch() << 8

    def nz(self, v, wide):
        self.P &= ~(FN | FZ)
        if wide:
            if v & 0x8000:
                self.P |= FN
            if not v & 0xFFFF:
                self.P |= FZ
        else:
            if v & 0x80:
                self.P |= FN
            if not v & 0xFF:
                self.P |= FZ

    def setp(self, v):
        self.P = v & 0xFF
        if self.P & FX:
            self.X &= 0xFF
            self.Y &= 0xFF

    def ea(self, mode):
        """Effective address (24 bit) for a memory operand; consumes the operand bytes."""
        D, X, Y = self.D, self.X, self.Y
        if mode == "d":
            return (D + self.fetch()) & 0xFFFF
        if mode == "dx":
            return (D + self.fetch() + X) & 0xFFFF
        if mode == "dy":
            return (D + self.fetch() + Y) & 0xFFFF
        if mode == "a":
            return self.DB << 16 | self.fetch16()
        if mode == "ax":
            return (self.DB << 16) + self.fetch16() + X
        if mode == "ay":
            return (self.DB << 16) + self.fetch16() + Y
        if mode == "al":
            lo = self.fetch16()
            return self.fetch() << 16 | lo
        if mode == "alx":
            lo = self.fetch16()
            return (self.fetch() << 16 | lo) + X
        if mode == "di":
            return self.DB << 16 | self.rd16((D + self.fetch()) & 0xFFFF)
        if mode == "diy":
            return (self.DB << 16 | self.rd16((D + self.fetch()) & 0xFFFF)) + Y
        if mode == "dxi":
            return self.DB << 16 | self.rd16((D + self.fetch() + X) & 0xFFFF)
        if mode in ("dil", "dily"):
            p = (D + self.fetch()) & 0xFFFF
            a = self.rd16(p) | self.rd((p + 2) & 0xFFFF) << 16
            return a + (Y if mode == "dily" else 0)
        if mode == "sr":
            return (self.S + self.fetch()) & 0xFFFF
        if mode == "sry":
            return (self.DB << 16 | self.rd16((self.S + self.fetch()) & 0xFFFF)) + Y
        raise Halt("mode " + mode)

    def load(self, a, wide):
        if wide:
            return self.rd(a) | self.rd(a + 1) << 8
        return self.rd(a)

    def store(self, a, v, wide):
        self.wr(a, v & 0xFF)
        if wide:
            self.wr(a + 1, (v >> 8) & 0xFF)

    def operand(self, mode, wide):
        if mode in ("im", "ix"):
            return self.fetch16() if wide else self.fetch()
        return self.load(self.ea(mode), wide)

    # ---- execution
    def call(self, addr, long=None, max_steps=50_000_000):
        """Call a routine at a 24-bit address and run until it returns."""
        self.PB, self.PC = addr >> 16, addr & 0xFFFF
        if long is None:
            long = False
        self._stop_s = self.S
        if long:
            self.push(0xFF)
        self.push16(0xFFFE)
        self._long = long
        n = 0
        while True:
            if self.step():
                break
            n += 1
            if n > max_steps:
                raise Halt("step limit at %02X:%04X" % (self.PB, self.PC))
        self.steps += n

    def step(self):
        op = self.fetch()
        mn, mode = OPS[op]
        P = self.P
        m8 = bool(P & FM)
        x8 = bool(P & FX)
        if mn in BRANCH:
            flag, want = BRANCH[mn]
            d = self.fetch()
            if bool(P & flag) == bool(want):
                self.PC = (self.PC + (d - 256 if d & 0x80 else d)) & 0xFFFF
            return False
        if mn == "LDA":
            v = self.operand(mode, not m8)
            if m8:
                self.A = (self.A & 0xFF00) | v
            else:
                self.A = v
            self.nz(v, not m8)
        elif mn == "STA":
            self.store(self.ea(mode), self.A, not m8)
        elif mn == "LDX":
            self.X = self.operand(mode, not x8)
            self.nz(self.X, not x8)
        elif mn == "LDY":
            self.Y = self.operand(mode, not x8)
            self.nz(self.Y, not x8)
        elif mn == "STX":
            self.store(self.ea(mode), self.X, not x8)
        elif mn == "STY":
            self.store(self.ea(mode), self.Y, not x8)
        elif mn == "STZ":
            self.store(self.ea(mode), 0, not m8)
        elif mn in ("ADC", "SBC"):
            if P & FD:
                raise Halt("decimal mode")
            v = self.operand(mode, not m8)
            mask = 0xFF if m8 else 0xFFFF
            sign = 0x80 if m8 else 0x8000
            if mn == "SBC":
                v ^= mask
            a = self.A & mask
            r = a + v + (P & FC)
            self.P &= ~(FC | FV)
            if r > mask:
                self.P |= FC
            if (~(a ^ v)) & (a ^ r) & sign:
                self.P |= FV
            r &= mask
            self.A = (self.A & 0xFF00) | r if m8 else r
            self.nz(r, not m8)
        elif mn in ("AND", "ORA", "EOR"):
            v = self.operand(mode, not m8)
            mask = 0xFF if m8 else 0xFFFF
            a = self.A & mask
            r = a & v if mn == "AND" else a | v if mn == "ORA" else a ^ v
            self.A = (self.A & 0xFF00) | r if m8 else r
            self.nz(r, not m8)
        elif mn in ("CMP", "CPX", "CPY"):
            wide = not (m8 if mn == "CMP" else x8)
            v = self.operand(mode, wide)
            mask = 0xFFFF if wide else 0xFF
            reg = (self.A if mn == "CMP" else self.X if mn == "CPX" else self.Y) & mask
            r = reg - v
            self.P &= ~FC
            if r >= 0:
                self.P |= FC
            self.nz(r & mask, wide)
        elif mn == "BIT":
            v = self.operand(mode, not m8)
            mask = 0xFF if m8 else 0xFFFF
            self.P &= ~FZ
            if not (self.A & mask & v):
                self.P |= FZ
            if mode != "im":
                self.P &= ~(FN | FV)
                if v & (0x80 if m8 else 0x8000):
                    self.P |= FN
                if v & (0x40 if m8 else 0x4000):
                    self.P |= FV
        elif mn in ("INC", "DEC", "ASL", "LSR", "ROL", "ROR", "TSB", "TRB"):
            wide = not m8
            mask = 0xFFFF if wide else 0xFF
            top = 0x8000 if wide else 0x80
            if mode == "acc":
                a = None
                v = self.A & mask
            else:
                a = self.ea(mode)
                v = self.load(a, wide)
            c = P & FC
            if mn == "INC":
                r = (v + 1) & mask
            elif mn == "DEC":
                r = (v - 1) & mask
            elif mn == "ASL":
                self.P = (self.P & ~FC) | (FC if v & top else 0)
                r = (v << 1) & mask
            elif mn == "LSR":
                self.P = (self.P & ~FC) | (v & 1)
                r = v >> 1
            elif mn == "ROL":
                self.P = (self.P & ~FC) | (FC if v & top else 0)
                r = ((v << 1) | c) & mask
            elif mn == "ROR":
                self.P = (self.P & ~FC) | (v & 1)
                r = (v >> 1) | (top if c else 0)
            elif mn == "TSB":
                self.P = (self.P & ~FZ) | (0 if v & self.A & mask else FZ)
                r = v | (self.A & mask)
            else:
                self.P = (self.P & ~FZ) | (0 if v & self.A & mask else FZ)
                r = v & ~self.A & mask
            if mn not in ("TSB", "TRB"):
                self.nz(r, wide)
            if a is None:
                self.A = (self.A & 0xFF00) | r if m8 else r
            else:
                self.store(a, r, wide)
        elif mn in ("INA", "DEA"):
            mask = 0xFF if m8 else 0xFFFF
            r = ((self.A & mask) + (1 if mn == "INA" else -1)) & mask
            self.A = (self.A & 0xFF00) | r if m8 else r
            self.nz(r, not m8)
        elif mn in ("INX", "DEX", "INY", "DEY"):
            mask = 0xFF if x8 else 0xFFFF
            d = 1 if mn[0] == "I" else -1
            if mn[2] == "X":
                self.X = (self.X + d) & mask
                self.nz(self.X, not x8)
            else:
                self.Y = (self.Y + d) & mask
                self.nz(self.Y, not x8)
        elif mn == "REP":
            self.setp(P & ~self.fetch())
        elif mn == "SEP":
            self.setp(P | self.fetch())
        elif mn == "CLC":
            self.P &= ~FC
        elif mn == "SEC":
            self.P |= FC
        elif mn == "CLV":
            self.P &= ~FV
        elif mn in ("CLD", "CLI", "SEI", "NOP"):
            pass
        elif mn == "SED":
            raise Halt("SED")
        elif mn == "XBA":
            self.A = ((self.A << 8) | (self.A >> 8)) & 0xFFFF
            self.nz(self.A & 0xFF, False)
        elif mn == "TAX":
            self.X = self.A & (0xFF if x8 else 0xFFFF)
            self.nz(self.X, not x8)
        elif mn == "TAY":
            self.Y = self.A & (0xFF if x8 else 0xFFFF)
            self.nz(self.Y, not x8)
        elif mn == "TXA":
            self.A = (self.A & 0xFF00) | (self.X & 0xFF) if m8 else self.X
            self.nz(self.A, not m8)
        elif mn == "TYA":
            self.A = (self.A & 0xFF00) | (self.Y & 0xFF) if m8 else self.Y
            self.nz(self.A, not m8)
        elif mn == "TXY":
            self.Y = self.X
            self.nz(self.Y, not x8)
        elif mn == "TYX":
            self.X = self.Y
            self.nz(self.X, not x8)
        elif mn == "TSX":
            self.X = self.S & (0xFF if x8 else 0xFFFF)
            self.nz(self.X, not x8)
        elif mn == "TXS":
            self.S = self.X
        elif mn == "TCS":
            self.S = self.A
        elif mn == "TSC":
            self.A = self.S
            self.nz(self.A, True)
        elif mn == "TCD":
            self.D = self.A
            self.nz(self.A, True)
        elif mn == "TDC":
            self.A = self.D
            self.nz(self.A, True)
        elif mn == "PHA":
            if m8:
                self.push(self.A & 0xFF)
            else:
                self.push16(self.A)
        elif mn == "PLA":
            if m8:
                v = self.pull()
                self.A = (self.A & 0xFF00) | v
            else:
                v = self.A = self.pull16()
            self.nz(v, not m8)
        elif mn in ("PHX", "PHY"):
            v = self.X if mn == "PHX" else self.Y
            if x8:
                self.push(v & 0xFF)
            else:
                self.push16(v)
        elif mn in ("PLX", "PLY"):
            v = self.pull() if x8 else self.pull16()
            if mn == "PLX":
                self.X = v
            else:
                self.Y = v
            self.nz(v, not x8)
        elif mn == "PHP":
            self.push(self.P)
        elif mn == "PLP":
            self.setp(self.pull())
        elif mn == "PHB":
            self.push(self.DB)
        elif mn == "PLB":
            self.DB = self.pull()
            self.nz(self.DB, False)
        elif mn == "PHK":
            self.push(self.PB)
        elif mn == "PHD":
            self.push16(self.D)
        elif mn == "PLD":
            self.D = self.pull16()
            self.nz(self.D, True)
        elif mn == "PEA":
            self.push16(self.fetch16())
        elif mn == "JMP":
            if mode == "a":
                self.PC = self.fetch16()
            elif mode == "ai":
                self.PC = self.rd16(self.fetch16())
            else:
                self.PC = self.rd16(self.PB << 16 | ((self.fetch16() + self.X) & 0xFFFF))
        elif mn == "JML":
            if mode == "al":
                lo = self.fetch16()
                self.PB = self.fetch()
                self.PC = lo
            else:
                p = self.fetch16()
                self.PC = self.rd16(p)
                self.PB = self.rd((p + 2) & 0xFFFF)
        elif mn == "BRA":
            d = self.fetch()
            self.PC = (self.PC + (d - 256 if d & 0x80 else d)) & 0xFFFF
        elif mn == "BRL":
            d = self.fetch16()
            self.PC = (self.PC + d) & 0xFFFF
        elif mn == "JSR":
            if mode == "a":
                t = self.fetch16()
            else:
                t = self.rd16(self.PB << 16 | ((self.fetch16() + self.X) & 0xFFFF))
            self.push16((self.PC - 1) & 0xFFFF)
            self.PC = t
        elif mn == "JSL":
            lo = self.fetch16()
            b = self.fetch()
            self.push(self.PB)
            self.push16((self.PC - 1) & 0xFFFF)
            self.PB, self.PC = b, lo
        elif mn == "RTS":
            self.PC = (self.pull16() + 1) & 0xFFFF
            if self.S == self._stop_s and not self._long:
                return True
        elif mn == "RTL":
            self.PC = (self.pull16() + 1) & 0xFFFF
            self.PB = self.pull()
            if self.S == self._stop_s and self._long:
                return True
        elif mn in ("MVN", "MVP"):
            dst = self.fetch()
            src = self.fetch()
            self.DB = dst
            d = 1 if mn == "MVN" else -1
            n = self.A + 1
            for _ in range(n):
                self.wr(dst << 16 | self.Y, self.rd(src << 16 | self.X))
                self.X = (self.X + d) & 0xFFFF
                self.Y = (self.Y + d) & 0xFFFF
            if x8:
                self.X &= 0xFF
                self.Y &= 0xFF
            self.A = 0xFFFF
        else:
            raise Halt("opcode %s at %02X:%04X" % (mn, self.PB, (self.PC - 1) & 0xFFFF))
        return False
