"""find_vectors.py ROM -- list traced instructions that store to the RAM interrupt trampolines
($0100-$0107) and other RAM jump vectors, with the immediately preceding instructions, to find handler addresses."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import somtrace, c816
from c816 import OPS, oplen, to_off, fmt

img = somtrace.load(sys.argv[1])
extra = []
for i, a in enumerate(sys.argv):
    if a == "--seeds":
        extra += somtrace.read_seeds(sys.argv[i + 1])
t = somtrace.run(img, extra)
targets = set(range(0x100, 0x108))
for a in sys.argv[2:]:
    if a.startswith("--addr="):
        lo, hi = a[7:].split("-")
        targets = set(range(int(lo, 16), int(hi, 16) + 1))

starts = sorted(o for o in range(len(img)) if t.kind[o] == 1)
idx = {o: i for i, o in enumerate(starts)}


def ins(o):
    fl = sorted(t.iflags[o])[0]
    op = img[o]
    ln = oplen(op, fl[0], fl[1])
    operand = int.from_bytes(img[o + 1:o + ln], "little")
    return OPS[op][0], OPS[op][1], operand, ln


def addr_of(o):
    if o >= 0x200000:
        for (s, e, vo) in c816.OVERLAYS:
            if vo <= o < vo + (e - s):
                return s + o - vo
    return 0xC00000 | o


for o in starts:
    mn, mode, operand, ln = ins(o)
    if mn in ("STA", "STX", "STY", "STZ") and mode in ("a", "al") and (operand & 0xFFFF) in targets and (mode == "a" or (operand >> 16) in (0, 0x7E)):
        i = idx[o]
        ctxl = []
        for j in range(max(0, i - 5), i + 1):
            po = starts[j]
            if o - po > 24:
                continue
            pm, pmode, poperand, pln = ins(po)
            ctxl.append(fmt(pm, pmode, poperand, addr_of(po) & 0xFFFF, pln))
        print("%06X: %s" % (addr_of(o), " ; ".join(ctxl)))
