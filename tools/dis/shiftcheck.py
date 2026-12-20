"""Static checks for relocatable source.

1. diff(prog, g, built): compare a shifted build with the original ROM through the layout map of
   the generator: every original byte is looked up at its new address. A byte that differs must be
   part of an operand or a pointer-table entry the generator wrote as an expression (an expected
   relocation); anything else is a bug in the build machinery.

2. raw_scan(prog, g): operands and data words that are still numbers but whose value, in its
   context, looks like a ROM address -- the relocations that are still missing. Classes:

     ctl        JMP/JSR/JSL/JML/BRL with a numeric operand
     long-rom   long operand into ROM written as a number
     abs-rom?   absolute data operand >= $8000 (or any, with DB a ROM bank) whose data bank is unknown
     abs-noctx  absolute data operand $2000-$7FFF, $4400-$7FFF with an unknown data bank
     imm-code   16-bit immediate equal to the address of a routine start / code label in the bank
                the code runs in (LDA/LDX/LDY/PEA/CPX..)
     imm-data   16-bit immediate equal to a data label (start of a typed range, codec range or
                referenced data) in the bank the code runs in or in the bank of a nearby bank immediate
     imm-bank   8-bit immediate $C0-$DF (or a mirror bank) pushed/stored next to a pointer
     mvn-rom    MVN/MVP whose source bank is a ROM bank (the source address is in X)
     data-ptr   a word in untyped (incbin) data outside codec ranges that equals a routine start in
                the same bank (address-like; may be coincidence)
"""
import bisect
import collections

from c816 import OPS, canon, fa, to_off, ROMSIZE
from analysis import DP_MODES, ABS_MODES, LONG_MODES


def file_off(addr):
    """Run address in ROM -> file offset (HiROM)."""
    o = to_off(addr)
    return o if o is not None and o < ROMSIZE else None


def diff(prog, g, built):
    img = prog.img
    sym_bytes = set()
    for off in g.sym_sites:
        ins = prog.insn[off]
        for i in range(1, ins.ln):
            sym_bytes.add(off + i)
    for off in g.sym_data:
        for i in range(g.sym_data_size.get(off, 3)):
            sym_bytes.add(off + i)
    asset_ranges = sorted((o, e) for (o, e, a) in prog.assets)
    astarts = [o for (o, e) in asset_ranges]
    res = collections.Counter()
    bad = []
    moved = 0
    for (a, b, cur) in g.pieces:
        if a >= ROMSIZE:
            continue
        fo = file_off(cur)
        if fo is None:
            res["unmapped"] += b - a
            continue
        if cur != prog.value(a):
            moved += b - a
        new = built[fo:fo + (b - a)]
        old = img[a:b]
        if new == old:
            res["same"] += b - a
            continue
        for i in range(b - a):
            if new[i] != old[i]:
                o = a + i
                if o in sym_bytes:
                    res["relocated"] += 1
                else:
                    j = bisect.bisect_right(astarts, o) - 1
                    if j >= 0 and asset_ranges[j][0] <= o < asset_ranges[j][1]:
                        res["codec"] += 1
                        if len(bad) < 40:
                            bad.append((o, "codec range"))
                    else:
                        res["unexpected"] += 1
                        if len(bad) < 40:
                            bad.append((o, "not a symbolic operand"))
            else:
                res["same"] += 1
    res["moved"] = moved
    return res, bad


ADDR_IMM_OPS = frozenset((0xA9, 0xA2, 0xA0, 0xC9, 0xE0, 0xC0, 0x69, 0xE9))  # LDA LDX LDY CMP CPX CPY ADC SBC
ROM_BANKS = frozenset(list(range(0xC0, 0xE0)))


def _rom_bank(b):
    return b in ROM_BANKS or (0x40 <= b < 0x60)


def _near_banks(prog, off, span=48):
    """ROM bank immediates (LDA/LDX/LDY #$BB, 8- or 16-bit) within `span` bytes of off, same region."""
    reg = prog.region_of(off)
    banks = []
    for o in range(off - span, off + span):
        ins = prog.insn.get(o)
        if ins is None or prog.region_of(o) is not reg or ins.op not in (0xA9, 0xA2, 0xA0):
            continue
        v = ins.val if ins.ln == 2 else (ins.val if ins.val < 0x100 else None)
        if v is not None and v in ROM_BANKS and v not in banks:
            banks.append(v)
    return banks


def raw_scan(prog, g):
    """-> {class: [(offset, text)]} of operands / data words that look like ROM addresses."""
    out = collections.defaultdict(list)
    labels = prog.labels
    routines = set(prog.routines)
    for off in prog.insn_offs:
        ins = prog.insn[off]
        mn, mode = OPS[ins.op]
        if off in g.sym_sites or mode in ("imp", "acc", "r", "sr", "sry"):
            continue
        txt = None
        P = ins.val
        if ins.op in (0x20, 0x4C, 0x22, 0x5C, 0x82, 0xFC, 0x7C):
            if mode == "rl" or (ins.op in (0x20, 0x4C) and prog.region_of(off).run >= 0):
                pass
            if ins.op in (0x20, 0x4C, 0xFC, 0x7C):
                o = to_off((prog.run_bank(off) << 16) | P)
                if o is not None and o < prog.n:
                    out["ctl"].append((off, "%s $%04X" % (mn, P)))
            elif ins.op in (0x22, 0x5C):
                o = to_off(P)
                if o is not None and o < prog.n:
                    out["ctl"].append((off, "%s $%06X" % (mn, P)))
            continue
        if mode == "rl":
            if ins.op == 0x62:
                out["ctl"].append((off, "PER"))
            continue
        if mode in LONG_MODES:
            if to_off(P) is not None and (P >> 16) not in (0x7E, 0x7F) and ((P >> 16) >= 0x40 or (P & 0xFFFF) >= 0x8000):
                out["long-rom"].append((off, "%s $%06X" % (mn, P)))
            continue
        if mode in ABS_MODES or mode in ("ai", "axi", "ail"):
            if ins.op == 0xF4:
                o = to_off((prog.run_bank(off) << 16) | ((P + 1) & 0xFFFF))
                if o is not None and o in prog.insn and (o in routines or o in labels):
                    out["imm-code"].append((off, "PEA $%04X (return address -1?)" % P))
                elif o is not None and o in labels:
                    out["imm-data"].append((off, "PEA $%04X" % P))
                continue
            db = prog.ctx["DB"].get(off)
            if db is None or db[0] != "const":
                if P >= 0x8000:
                    out["abs-rom?"].append((off, "%s $%04X (DB unknown)" % (mn, P)))
                elif 0x4400 <= P < 0x8000 or 0x2000 <= P < 0x2100:
                    out["abs-noctx"].append((off, "%s $%04X (DB unknown)" % (mn, P)))
            continue
        if mode in ("im", "ix") and ins.ln == 3 and ins.op in ADDR_IMM_OPS:
            if P < 0x0100:
                continue
            o = to_off((prog.run_bank(off) << 16) | P)
            if o is not None and o < prog.n and o in labels:
                lab = labels[o]
                if prog.kind[o] == 1:
                    out["imm-code"].append((off, "%s #$%04X = %s" % (mn, P, lab.name)))
                else:
                    out["imm-data"].append((off, "%s #$%04X = %s" % (mn, P, lab.name)))
                continue
            for bk in _near_banks(prog, off):
                if bk == prog.run_bank(off):
                    continue
                o = to_off((bk << 16) | P)
                if o is not None and o < prog.n and o in labels and prog.kind[o] != 1:
                    out["imm-data"].append((off, "%s #$%04X = %s (bank immediate $%02X nearby)" % (
                        mn, P, labels[o].name, bk)))
                    break
            continue
        if mode in ("im", "i8") and ins.ln == 2 and ins.op == 0xA9 and _rom_bank(P):
            nxt = prog.insn.get(off + 2)
            if nxt is not None and OPS[nxt.op][0] in ("PHA", "STA"):
                out["imm-bank"].append((off, "LDA #$%02X then %s" % (P, OPS[nxt.op][0])))
            continue
        if mode == "bm":
            src = P >> 8
            if _rom_bank(src) or (src < 0x40 and src not in (0x7E, 0x7F)):
                out["mvn-rom"].append((off, "%s src bank $%02X" % (mn, src)))
    # data words in untyped ROM slices outside codec ranges: equal to a routine start in the bank
    for name, (o0, ln) in g.slices.items():
        if o0 >= ROMSIZE:
            continue
        bank = prog.run_bank(o0) if prog.region_of(o0) else (o0 >> 16) | 0xC0
        for o in range(o0, o0 + ln - 1):
            v = prog.img[o] | (prog.img[o + 1] << 8)
            if v < 0x8000 and bank < 0x40:
                continue
            t = to_off((bank << 16) | v)
            if t is not None and t in routines and labels.get(t) is not None:
                out["data-ptr"].append((o, "$%04X = %s" % (v, labels[t].name)))
    return out
