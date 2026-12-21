"""Code/data map of the boot/title program (LZ blob $C7:7C00, runs at $7E:8000).

    python tools/formats/lz/bootmap.py [--rom baserom.sfc] [--write] [--dis ADDR [N]] [--gaps]

Recursive-descent trace of the decompressed program with M/X tracking:
  * REP/SEP change the flags, PHP/PLP are paired along each path,
  * every JSR target gets an exit-flag summary (the M/X states at its returns) that is
    used for the code after the call,
  * JMP (abs,X) / JSR (abs,X) tables come from db/boot/seeds.txt (hand-verified bounds).

Hand-maintained input : db/boot/seeds.txt   (entry points, jump tables, data hints, names)
Generated with --write: db/boot/ranges.txt, db/boot/routines.txt, db/boot/tables.txt,
                        db/boot/operands.txt
The trace is deterministic; --write on an unchanged seeds file reproduces the same files.
"""
import os
import sys
import collections

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, HERE)
import somlz  # noqa: E402

BLOB_OFFSET = 0x077C00
BASE = 0x8000
BANK = 0x7E
DSEG, DSEG_END = 0x5000, 0x6BE6      # initialised data segment (LZ blob C7:B480)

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
for _e in _T.replace("\n", "|").split("|"):
    _e = _e.strip()
    if _e:
        _h, _mn, _mode = _e.split()
        OPS[int(_h, 16)] = (_mn, _mode)
BASELEN = {"imp": 1, "acc": 1, "i8": 2, "d": 2, "dx": 2, "dy": 2, "di": 2, "dxi": 2, "diy": 2,
           "dil": 2, "dily": 2, "sr": 2, "sry": 2, "r": 2, "a": 3, "ax": 3, "ay": 3, "ai": 3,
           "axi": 3, "ail": 3, "rl": 3, "bm": 3, "al": 4, "alx": 4}
COND = {0x10, 0x30, 0x50, 0x70, 0x90, 0xB0, 0xD0, 0xF0}
SUSPECT = {0x00: "BRK", 0x02: "COP", 0xDB: "STP", 0x42: "WDM"}


def oplen(op, m, x):
    mode = OPS[op][1]
    if mode == "im":
        return 2 if m else 3
    if mode == "ix":
        return 2 if x else 3
    return BASELEN[mode]


def fmt(op, operand, pc, ln):
    mn, mode = OPS[op]
    b = operand
    if mode == "imp":
        return mn
    if mode == "acc":
        return mn + " A"
    if mode in ("im", "ix"):
        return "%s #$%0*X" % (mn, (ln - 1) * 2, b)
    if mode == "i8":
        return "%s #$%02X" % (mn, b)
    if mode == "r":
        return "%s $%04X" % (mn, (pc + 2 + (b - 256 if b > 127 else b)) & 0xFFFF)
    if mode == "rl":
        return "%s $%04X" % (mn, (pc + 3 + (b - 65536 if b > 32767 else b)) & 0xFFFF)
    if mode == "bm":
        return "%s $%02X,$%02X" % (mn, b & 0xFF, b >> 8)      # MVN/MVP: source,destination
    pat = {"d": "$%02X", "dx": "$%02X,X", "dy": "$%02X,Y", "di": "($%02X)", "dxi": "($%02X,X)",
           "diy": "($%02X),Y", "dil": "[$%02X]", "dily": "[$%02X],Y", "sr": "$%02X,S",
           "sry": "($%02X,S),Y", "a": "$%04X", "ax": "$%04X,X", "ay": "$%04X,Y", "ai": "($%04X)",
           "axi": "($%04X,X)", "ail": "[$%04X]", "al": "$%06X", "alx": "$%06X,X"}[mode]
    return mn + " " + pat % b


def load_image(rom_path):
    rom = open(rom_path, "rb").read()
    data, used, t = somlz.decompress(rom, BLOB_OFFSET)
    return data


class Seeds:
    """db/boot/seeds.txt: one directive per line, '#' comments.

    entry ADDR M X [name]        code entry point (routine) with its entry flags
    label ADDR M X               code reached only by computed control flow, not a routine
    dead  ADDR M X [name]        routine with no reference anywhere (decodes cleanly, starts where
                                 the previous routine ends); traced after everything else and
                                 reported as "probable code"
    table ADDR COUNT [call] [M X]  table of COUNT 16-bit code pointers (JMP/JSR (abs,X) or pushed)
    data  START END kind [note]  END exclusive; kind: bytes words ptrs text script gfx unknown
    deadlabel ADDR M X           unreachable code that is not a routine entry (epilogue after an
                                 endless loop)
    skipbranch ADDR              do not follow the taken path of the conditional branch at ADDR
                                 (a bug in the original: the target is assembled for other flags)
    exit  ADDR M X               force the exit flags of the routine at ADDR
    preserve ADDR                the routine at ADDR returns with the caller's flags (context switch)
    noreturn ADDR                calls to ADDR do not return (code after the JSR is not traced)
    rtlout ADDR                  the RTL/RTS at ADDR is a computed jump that leaves the program
    rtlto ADDR TARGET            the RTL/RTS at ADDR is a computed jump (return address built on
                                 the stack) that ends up at TARGET with the same M/X and PHP state
    name  ADDR name              proposed name (routine or data)
    ptr   PC TARGET [-1]         the 16-bit immediate at PC is a pointer to TARGET in this program
                                 (with -1: TARGET-1, an RTS/RTL return address). Every other
                                 immediate that happens to fall inside the program is a constant.
    ptrbyte PC lo|hi|bank TARGET the 8-bit immediate at PC is one byte of the address of TARGET
    """

    def __init__(self, path):
        self.entries = []      # (addr, m, x)
        self.dead = []
        self.deadlabels = []
        self.skipbranch = set()
        self.labels = []
        self.tables = []       # (addr, count, m, x)
        self.data = []         # (start, end, kind, note)
        self.exit = {}
        self.noreturn = set()
        self.preserve = set()
        self.rtlto = {}
        self.rtlout = set()
        self.ptrs = {}
        self.ptrbytes = {}
        self.names = {}
        self.why = {}
        if not os.path.exists(path):
            return
        for raw in open(path, encoding="utf-8"):
            comment = raw.split("#", 1)[1].strip() if "#" in raw else ""
            f = raw.split("#")[0].split()
            if not f:
                continue
            k = f[0]
            if k in ("entry", "label", "dead", "deadlabel"):
                a = int(f[1], 16)
                {"entry": self.entries, "label": self.labels, "dead": self.dead, "deadlabel": self.deadlabels}[k].append((a, int(f[2]), int(f[3])))
                if len(f) > 4:
                    self.names[a] = f[4]
                if comment:
                    self.why[a] = comment
            elif k == "table":
                rest = [v for v in f[3:] if v != "call"]
                m, x = (int(rest[0]), int(rest[1])) if len(rest) >= 2 else (None, None)
                self.tables.append((int(f[1], 16), int(f[2]), m, x))
            elif k == "data":
                self.data.append((int(f[1], 16), int(f[2], 16), f[3], " ".join(f[4:])))
            elif k == "exit":
                self.exit[int(f[1], 16)] = (int(f[2]), int(f[3]))
            elif k == "skipbranch":
                self.skipbranch.add(int(f[1], 16))
            elif k == "noreturn":
                self.noreturn.add(int(f[1], 16))
            elif k == "preserve":
                self.preserve.add(int(f[1], 16))
            elif k == "ptrbyte":
                self.ptrbytes[int(f[1], 16)] = (f[2], int(f[3], 16))
            elif k == "ptr":
                self.ptrs[int(f[1], 16)] = (int(f[2], 16), len(f) > 3 and f[3] == "-1")
            elif k == "rtlout":
                self.rtlout.add(int(f[1], 16))
            elif k == "rtlto":
                self.rtlto[int(f[1], 16)] = int(f[2], 16)
            elif k == "name":
                self.names[int(f[1], 16)] = f[2]
            else:
                raise ValueError("seeds.txt: unknown directive " + k)


class Tracer:
    def __init__(self, img, seeds):
        self.img = img
        self.end = BASE + len(img)
        self.seeds = seeds
        self.kind = bytearray(len(img))          # 0 unknown, 1 opcode, 2 operand
        self.iflags = collections.defaultdict(set)   # pc -> {(m,x)}
        self.summary = {}                        # (entry,m,x) -> set of exit (m,x)
        self.active = set()
        self.routines = collections.defaultdict(set)  # entry -> {(m,x)}
        self.callers = collections.defaultdict(set)   # entry -> {caller pc}
        self.jumps = collections.defaultdict(set)     # target -> {source pc} (JMP/branch)
        self.ext_calls = collections.defaultdict(set)  # 24-bit target -> {pc}
        self.ext_jumps = collections.defaultdict(set)
        self.indirect = {}                       # pc -> text (unresolved indirect transfer)
        self.diag = []
        self.table_at = {t[0]: t for t in seeds.tables}
        self.labels_set = set(a for (a, m, x) in seeds.labels)
        self.table_targets = {}

    def inside(self, a):
        return BASE <= a < self.end

    # -- one routine instance -------------------------------------------------
    def routine(self, entry, m, x, caller=None):
        key = (entry, m, x)
        if caller is not None:
            self.callers[entry].add(caller)
        self.routines[entry].add((m, x))
        if key in self.summary:
            return self.summary[key]
        if key in self.active:
            return None                           # recursion: caller assumes "preserved"
        self.active.add(key)
        exits = set()
        seen = set()
        work = [(entry, m, x, ())]
        while work:
            pc, m_, x_, php = work.pop()
            while True:
                st = (pc, m_, x_, php)
                if st in seen:
                    break
                seen.add(st)
                if not self.inside(pc):
                    self.diag.append("runs out of the image at %04X (routine %04X)" % (pc, entry))
                    break
                o = pc - BASE
                op = self.img[o]
                ln = oplen(op, m_, x_)
                if o + ln > len(self.img):
                    self.diag.append("instruction at %04X crosses the end" % pc)
                    break
                # overlap checks
                if self.kind[o] == 2 or any(self.kind[o + i] == 1 for i in range(1, ln)):
                    self.diag.append("overlap at %04X (routine %04X, m%d x%d)" % (pc, entry, m_, x_))
                self.kind[o] = 1
                for i in range(1, ln):
                    self.kind[o + i] = 2
                self.iflags[pc].add((m_, x_))
                if op in SUSPECT:
                    self.diag.append("%s at %04X (routine %04X)" % (SUSPECT[op], pc, entry))
                operand = int.from_bytes(self.img[o + 1:o + ln], "little")
                nxt = pc + ln
                if op == 0xC2:
                    if operand & 0x20: m_ = 0
                    if operand & 0x10: x_ = 0
                elif op == 0xE2:
                    if operand & 0x20: m_ = 1
                    if operand & 0x10: x_ = 1
                elif op == 0x08:
                    php = php + ((m_, x_),)
                elif op == 0x28:
                    if php:
                        m_, x_ = php[-1]
                        php = php[:-1]
                    elif not getattr(self, "quiet", False) and entry not in self.labels_set:
                        self.diag.append("PLP without PHP at %04X (routine %04X): flags kept" % (pc, entry))
                elif op in COND:
                    t = (nxt + (operand - 256 if operand > 127 else operand)) & 0xFFFF
                    self.jumps[t].add(pc)
                    if pc not in self.seeds.skipbranch:
                        work.append((t, m_, x_, php))
                elif op == 0x80:
                    t = (nxt + (operand - 256 if operand > 127 else operand)) & 0xFFFF
                    self.jumps[t].add(pc)
                    pc = t
                    continue
                elif op == 0x82:
                    t = (nxt + (operand - 65536 if operand > 32767 else operand)) & 0xFFFF
                    self.jumps[t].add(pc)
                    pc = t
                    continue
                elif op == 0x4C:
                    self.jumps[operand].add(pc)
                    if self.inside(operand):
                        pc = operand
                        continue
                    self.ext_jumps[(BANK << 16) | operand].add(pc)
                    break
                elif op == 0x5C:
                    if (operand >> 16) == BANK and self.inside(operand & 0xFFFF):
                        self.jumps[operand & 0xFFFF].add(pc)
                        pc = operand & 0xFFFF
                        continue
                    self.ext_jumps[operand].add(pc)
                    break
                elif op == 0x20:
                    if self.inside(operand):
                        if operand in self.seeds.noreturn:
                            self.routine(operand, m_, x_, pc)
                            break
                        ex = self.routine(operand, m_, x_, pc)
                        if operand in self.seeds.exit:
                            ex = {self.seeds.exit[operand]}
                        if operand in self.seeds.preserve:
                            ex = {(m_, x_)}
                        if ex is None or not ex:
                            if ex is not None:
                                self.diag.append("call at %04X to %04X never returns? (flags kept)" % (pc, operand))
                        elif len(ex) == 1:
                            m_, x_ = next(iter(ex))
                        else:
                            self.diag.append("call at %04X to %04X returns with several flag states %s" % (pc, operand, sorted(ex)))
                            for (em, ex_) in sorted(ex)[1:]:
                                work.append((nxt, em, ex_, php))
                            m_, x_ = sorted(ex)[0]
                    else:
                        self.ext_calls[(BANK << 16) | operand].add(pc)
                elif op == 0x22:
                    if (operand >> 16) == BANK and self.inside(operand & 0xFFFF):
                        self.diag.append("JSL into the program at %04X" % pc)
                    self.ext_calls[operand].add(pc)
                elif op in (0x7C, 0xFC):
                    tab = self.table_at.get(operand)
                    if tab is None:
                        self.indirect[pc] = fmt(op, operand, pc, ln)
                        if op == 0x7C:
                            break
                    else:
                        tgts = [self.img[operand - BASE + 2 * i] | (self.img[operand - BASE + 2 * i + 1] << 8)
                                for i in range(tab[1])]
                        self.table_targets[operand] = tgts
                        for t in tgts:
                            if op == 0xFC:
                                ex = self.routine(t, m_, x_, pc)
                            else:
                                self.jumps[t].add(pc)
                                work.append((t, m_, x_, php))
                        if op == 0x7C:
                            break
                elif op in (0x6C, 0xDC):
                    self.indirect[pc] = fmt(op, operand, pc, ln)
                    break
                elif op in (0x60, 0x6B, 0x40):
                    if pc in self.seeds.rtlto:
                        t = self.seeds.rtlto[pc]
                        self.jumps[t].add(pc)
                        pc = t
                        continue
                    if pc not in self.seeds.rtlout:
                        exits.add((m_, x_))
                    break
                pc = nxt
        self.active.discard(key)
        self.summary[key] = exits
        return exits

    def run(self):
        for (a, m, x) in self.seeds.entries + self.seeds.labels:
            self.routine(a, m, x)
        for (a, n, m, x) in self.seeds.tables:
            if m is not None and a not in self.table_targets:
                tgts = [self.img[a - BASE + 2 * i] | (self.img[a - BASE + 2 * i + 1] << 8) for i in range(n)]
                self.table_targets[a] = tgts
                for t in tgts:
                    self.routine(t, m, x)
        self.labels_only = set(a for (a, m, x) in self.seeds.labels)
        self.proven = bytes(self.kind)
        self.proven_routines = set(self.routines)
        for (a, m, x) in self.seeds.dead:
            self.routine(a, m, x)
        self.quiet = True
        nr = set(self.routines)
        for (a, m, x) in self.seeds.deadlabels:
            self.routine(a, m, x)
            self.labels_only.add(a)
        for a in set(self.routines) - nr:
            del self.routines[a]

    # -- reporting -----------------------------------------------------------
    def real_conflicts(self):
        """Instructions reached in several M/X states whose length depends on the state."""
        return [a for a, v in sorted(self.iflags.items())
                if len(set(oplen(self.img[a - BASE], m, x) for (m, x) in v)) > 1]

    def table_bytes(self):
        s = set()
        for (a, n, m, x) in self.seeds.tables:
            s.update(range(a, a + 2 * n))
        return s

    def ranges(self):
        """List of (start, end, kind, flags, note); kind code/ptrs/data kinds/unknown."""
        tb = self.table_bytes()
        dk = {}
        for (s, e, kind, note) in self.seeds.data:
            for a in range(s, e):
                dk[a] = (kind, note, s)
        out = []
        a = BASE
        while a < self.end:
            o = a - BASE
            if self.kind[o]:
                s = a
                live = bool(self.proven[o])
                while a < self.end and self.kind[a - BASE] and bool(self.proven[a - BASE]) == live:
                    a += 1
                out.append((s, a, "code" if live else "deadcode", "", ""))
            elif a in tb:
                s = a
                while a < self.end and a in tb and not self.kind[a - BASE]:
                    a += 1
                out.append((s, a, "ptrs", "", "jump table"))
            elif a in dk:
                s = a
                k = dk[a]
                while a < self.end and dk.get(a) == k and not self.kind[a - BASE]:
                    a += 1
                out.append((s, a, k[0], "", k[1]))
            else:
                s = a
                while a < self.end and not self.kind[a - BASE] and a not in tb and a not in dk:
                    a += 1
                out.append((s, a, "unknown", "", ""))
        return out

    def flag_runs(self):
        """Code as linear-sweep runs: (start, end, m, x).

        Inside a run a disassembler that starts with (m, x) and follows REP/SEP only is in
        the traced state at every instruction. A new run starts where that stops being true
        (after PLP, after a call that changes the flags, at a join) or where code resumes.
        """
        out = []
        cur = None
        m = x = None
        a = BASE
        while a < self.end:
            o = a - BASE
            if self.kind[o] != 1:
                if cur:
                    out.append(tuple(cur))
                    cur = None
                a += 1
                continue
            fl = self.iflags[a]
            if cur is None or (m, x) not in fl:
                if cur:
                    out.append(tuple(cur))
                if cur is None or len(set(oplen(self.img[o], fm, fx) for (fm, fx) in fl)) > 1 or (m, x) not in fl:
                    m, x = sorted(fl)[0]
                cur = [a, a, m, x]
            op = self.img[o]
            ln = oplen(op, m, x)
            if op == 0xC2:
                if self.img[o + 1] & 0x20: m = 0
                if self.img[o + 1] & 0x10: x = 0
            elif op == 0xE2:
                if self.img[o + 1] & 0x20: m = 1
                if self.img[o + 1] & 0x10: x = 1
            a += ln
            cur[1] = a
        if cur:
            out.append(tuple(cur))
        return out

    def disasm(self, a, n=40):
        lines = []
        m, x = 1, 0
        for _ in range(n):
            if not self.inside(a):
                break
            o = a - BASE
            mark = " "
            if self.kind[o] == 1:
                fl = sorted(self.iflags[a])
                m, x = fl[0]
                if len(fl) > 1:
                    mark = "!"
            elif self.kind[o] == 2:
                mark = "~"
            else:
                mark = "?"
            op = self.img[o]
            ln = oplen(op, m, x)
            operand = int.from_bytes(self.img[o + 1:o + ln], "little")
            head = ""
            if a in self.routines:
                head = "%s:" % self.seeds.names.get(a, "sub_7E%04X" % a)
            elif a in self.jumps:
                head = "  @%04X:" % a
            if head:
                lines.append(head)
            fl0 = (m, x)
            if op == 0xC2:
                if operand & 0x20: m = 0
                if operand & 0x10: x = 0
            elif op == 0xE2:
                if operand & 0x20: m = 1
                if operand & 0x10: x = 1
            lines.append("%s %04X  %-11s  %-22s %s" % (mark, a, self.img[o:o + ln].hex(" "), fmt(op, operand, a, ln),
                                                     "; a%d i%d" % (16 - 8 * m, 16 - 8 * x) if (m, x) != fl0 or head else ""))
            a += ln
        return lines


def main(argv):
    rom = os.path.join(ROOT, "baserom.sfc")
    if "--rom" in argv:
        rom = argv[argv.index("--rom") + 1]
    img = load_image(rom)
    seeds = Seeds(os.path.join(ROOT, "db", "boot", "seeds.txt"))
    t = Tracer(img, seeds)
    t.run()
    if "--dis" in argv:
        i = argv.index("--dis")
        a = int(argv[i + 1], 16)
        n = int(argv[i + 2]) if len(argv) > i + 2 and not argv[i + 2].startswith("--") else 60
        print("\n".join(t.disasm(a, n)))
        return
    rs = t.ranges()
    tot = collections.Counter()
    for (s, e, kind, _, _) in rs:
        tot[kind] += e - s
    if "--gaps" in argv:
        for (s, e, kind, _, note) in rs:
            if kind not in ("code",) and (kind != "deadcode" or "--dead" in argv):
                print("%04X-%04X %5d %-8s %s  %s" % (s, e, e - s, kind, img[s - BASE:min(e, s + 24) - BASE].hex(" "), note))
    print("image %d bytes: %s" % (len(img), ", ".join("%s %d" % kv for kv in sorted(tot.items()))))
    print("routines %d, flag-conflict instructions %d, unresolved indirect %d, diagnostics %d" % (
        len(t.routines), len(t.real_conflicts()), len(t.indirect), len(t.diag)))
    if "--diag" in argv or "--gaps" in argv:
        for d in t.diag:
            print("  diag:", d)
        for pc, s in sorted(t.indirect.items()):
            print("  indirect: %04X %s" % (pc, s))
        for a in t.real_conflicts():
            print("  flags: %04X %s decodes differently in %s" % (a, OPS[img[a - BASE]][0], sorted(t.iflags[a])))
        for tgt, pcs in sorted(t.ext_calls.items()):
            print("  call  %06X from %s" % (tgt, " ".join("%04X" % p for p in sorted(pcs))))
        for tgt, pcs in sorted(t.ext_jumps.items()):
            print("  jump  %06X from %s" % (tgt, " ".join("%04X" % p for p in sorted(pcs))))
    if "--write" in argv:
        write_db(t, os.path.join(ROOT, "db", "boot"))
    return t


def write_db(t, d):
    os.makedirs(d, exist_ok=True)
    names = t.seeds.names
    with open(os.path.join(d, "ranges.txt"), "w", newline="\n") as f:
        f.write("# Boot/title program, run address $7E:8000 (LZ blob $C7:7C00). Generated by\n"
                "# tools/formats/lz/bootmap.py --write from seeds.txt; do not edit.\n"
                "# start end(exclusive) kind [m x] [note]   -- addresses are 16-bit in bank $7E\n"
                "# kind: code (m/x = width flags at the first instruction of the run; 1 = 8 bit)\n"
                "#       deadcode (same, but no reference to the routine exists: probable code)\n"
                "#       ptrs (16-bit pointers into this program), bytes, words, text, unknown ...\n")
        fr = t.flag_runs()
        for (s, e, kind, _, note) in t.ranges():
            if kind in ("code", "deadcode"):
                for (fs, fe, m, x) in fr:
                    if fs < e and fe > s:       # a run may begin in the range before
                        f.write("%04X %04X %s %d %d\n" % (max(fs, s), min(fe, e), kind, m, x))
            else:
                f.write("%04X %04X %s%s\n" % (s, e, kind, (" # " + note) if note else ""))
    with open(os.path.join(d, "routines.txt"), "w", newline="\n") as f:
        f.write("# Routine entry points of the boot/title program. Generated; names come from seeds.txt.\n"
                "# addr m x name callers(count) exit-flags\n")
        for a in sorted(t.routines):
            for (m, x) in sorted(t.routines[a]):
                ex = t.seeds.exit.get(a) and {t.seeds.exit[a]} or t.summary.get((a, m, x), set())
                f.write("%04X %d %d %s %d %s\n" % (a, m, x, names.get(a, "sub_7E%04X" % a), len(t.callers[a]),
                                                 ",".join("m%dx%d" % e for e in sorted(ex)) or "noreturn"))
    with open(os.path.join(d, "tables.txt"), "w", newline="\n") as f:
        f.write("# Tables of 16-bit code pointers. Generated.\n# table addr count: targets\n")
        for a in sorted(t.table_targets):
            f.write("%04X %d: %s\n" % (a, len(t.table_targets[a]), " ".join("%04X" % v for v in t.table_targets[a])))
    with open(os.path.join(d, "operands.txt"), "w", newline="\n") as f:
        f.write("# Operand notes for the generator. Generated.\n"
                "# pc kind value   kind: call/jump (target in this program), far (24-bit target outside),\n"
                "#                 ptr16 (16-bit immediate that is a pointer into the program; '-1' = target minus one)\n"
                "#                 ptrlo / ptrhi / ptrbank (8-bit immediate that is one byte of a program address)\n"
                "#                 const (16-bit immediate that falls inside the program range but is a constant,\n"
                "#                 checked by hand)\n"
                "#                 abs / long (absolute operand inside the program)\n"
                "#                 dimm16 / dlong (immediate / long operand inside the data segment 7E:5000-6BE5;\n"
                "#                 dimm16 is a candidate: a constant can fall in that range by chance)\n")
        for a in sorted(t.iflags):
            o = a - BASE
            op = t.img[o]
            m, x = sorted(t.iflags[a])[0]
            ln = oplen(op, m, x)
            operand = int.from_bytes(t.img[o + 1:o + ln], "little")
            mode = OPS[op][1]
            if op in (0x20, 0x4C) and t.inside(operand):
                f.write("%04X %s %04X\n" % (a, "call" if op == 0x20 else "jump", operand))
            elif op in (0x22, 0x5C):
                f.write("%04X far %06X\n" % (a, operand))
            elif a in t.seeds.ptrbytes:
                part, tgt = t.seeds.ptrbytes[a]
                want = {"lo": tgt & 0xFF, "hi": tgt >> 8, "bank": BANK}[part]
                if ln != 2 or operand != want:
                    raise ValueError("seeds.txt: ptrbyte %04X does not match the operand" % a)
                f.write("%04X ptr%s %04X\n" % (a, part, tgt))
            elif a in t.seeds.ptrs:
                tgt, minus = t.seeds.ptrs[a]
                if operand != tgt - (1 if minus else 0):
                    raise ValueError("seeds.txt: ptr %04X does not match the operand %04X" % (a, operand))
                f.write("%04X ptr16 %04X%s\n" % (a, tgt, " -1" if minus else ""))
            elif (mode in ("im", "ix") and ln == 3 or op == 0xF4) and t.inside(operand):
                f.write("%04X const %04X\n" % (a, operand))
            elif mode in ("a", "ax", "ay", "ai", "axi", "ail") and t.inside(operand) and op not in (0x20, 0x4C):
                f.write("%04X abs %04X\n" % (a, operand))
            elif mode in ("al", "alx") and (operand >> 16) == BANK and t.inside(operand & 0xFFFF):
                f.write("%04X long %06X\n" % (a, operand))
            elif mode in ("al", "alx") and (operand >> 16) == BANK and DSEG <= (operand & 0xFFFF) < DSEG_END:
                f.write("%04X dlong %06X\n" % (a, operand))
            elif mode in ("im", "ix") and ln == 3 and DSEG <= operand < DSEG_END:
                f.write("%04X dimm16 %04X\n" % (a, operand))
    write_core(t, d)


def write_core(t, d):
    """The same facts in the syntax of db/modules/<module>/ (docs/database.md), ready to be
    merged into the module that owns the program."""
    names = t.seeds.names
    dead = set(a for (a, m, x) in t.seeds.dead)
    w = lambda v: "m%d x%d" % (16 - 8 * v[0], 16 - 8 * v[1])
    with open(os.path.join(d, "trace.txt"), "w", newline="\n") as f:
        f.write("# Boot/title program (7E:8000): trace seeds in the syntax of db/seeds.txt and\n"
                "# db/modules/*/trace.txt. Generated by tools/formats/lz/bootmap.py --write from\n"
                "# db/boot/seeds.txt; t1 = referenced (entry JML, IRQ vector, task descriptor in the\n"
                "# data segment, call or jump from t1 code), t2 = unreferenced routine (dead code).\n")
        for (a, m, x) in t.seeds.entries:
            f.write("seed 7E:%04X %s t1%s\n" % (a, w((m, x)), ("   # " + t.seeds.why[a]) if a in t.seeds.why else ""))
        for (a, m, x) in t.seeds.labels:
            f.write("seed 7E:%04X %s t1 entry%s\n" % (a, w((m, x)), ("   # " + t.seeds.why[a]) if a in t.seeds.why else ""))
        for src, dst in sorted(t.seeds.rtlto.items()):
            f.write("seed 7E:%04X %s t1 entry   # continues after the RTL/RTS at 7E:%04X (return address built on the stack)\n" % (
                dst, w(sorted(t.iflags[dst])[0]), src))
        for (a, m, x) in t.seeds.dead:
            f.write("seed 7E:%04X %s t2\n" % (a, w((m, x))))
        for (a, m, x) in t.seeds.deadlabels:
            f.write("seed 7E:%04X %s t2 entry   # unreachable epilogue\n" % (a, w(sorted(t.iflags[a])[0])))
        for a in sorted(t.seeds.preserve):
            f.write("preserve 7E:%04X\n" % a)
        sites = {}
        for pc in sorted(t.iflags):
            op = t.img[pc - BASE]
            if op in (0x7C, 0xFC):
                operand = t.img[pc - BASE + 1] | (t.img[pc - BASE + 2] << 8)
                if operand in t.table_targets:
                    f.write("tablelen 7E:%04X %d\n" % (pc, len(t.table_targets[operand])))
        for (s, e, kind, _, note) in t.ranges():
            if kind not in ("code", "deadcode", "ptrs"):
                f.write("notcode 7E:%04X-7E:%04X\n" % (s, e))
    with open(os.path.join(d, "labels.txt"), "w", newline="\n") as f:
        f.write("# Proposed labels, syntax of db/modules/*/labels.txt: <addr> <kind> [name]. Generated.\n"
                "# Names come from the `name` (and entry / dead) lines of seeds.txt, for routines, tables and data.\n")
        lab = set(a for (a, m, x) in t.seeds.labels)
        for a in sorted(set(t.routines) | lab):
            kind = "entry" if a in lab or a in (0xAF0B, 0xAF28, 0xA266) else "routine"
            if a in names:
                f.write("7E:%04X %s %s\n" % (a, kind, names[a]))
        for (s, e, kind, _, note) in t.ranges():
            name = (" " + names[s]) if s in names else ""
            if kind == "ptrs":
                f.write("7E:%04X table%s\n" % (s, name))
            elif kind not in ("code", "deadcode"):
                f.write("7E:%04X data%s\n" % (s, name))
    with open(os.path.join(d, "data.txt"), "w", newline="\n") as f:
        f.write("# Data ranges, syntax of db/modules/*/data.txt: <range> <type>. Generated.\n")
        for (s, e, kind, _, note) in t.ranges():
            if kind == "ptrs":
                f.write("7E:%04X-7E:%04X ptr16\n" % (s, e))
            elif kind not in ("code", "deadcode"):
                f.write("7E:%04X-7E:%04X %s\n" % (s, e, kind if kind in ("bytes", "words") else "bytes"))


if __name__ == "__main__":
    main(sys.argv[1:])
