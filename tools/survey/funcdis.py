"""funcdis.py ROM addr [max_instr] [--flags m x] -- disassemble from addr using the traced M/X flags (trace.pkl);
stops after a return/jump when the next byte is not traced code, or after max_instr."""
import sys, os, pickle
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import somtrace
from c816 import OPS, oplen, fmt, to_off

img = somtrace.load(sys.argv[1])
d = pickle.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "trace.pkl"), "rb"))
kind = d["kind"]; iflags = d["iflags"]
pc = int(sys.argv[2], 16)
n = int(sys.argv[3]) if len(sys.argv) > 3 and not sys.argv[3].startswith("--") else 60
ents = set(d["jsr"]) | set(d["jsl"])
m, x = 1, 0
if "--flags" in sys.argv:
    i = sys.argv.index("--flags")
    m, x = int(sys.argv[i + 1]), int(sys.argv[i + 2])
for _ in range(n):
    o = to_off(pc)
    if o is None:
        break
    if o in iflags:
        m, x = sorted(iflags[o])[0]
        mark = " "
    else:
        mark = "?"
    op = img[o]
    ln = oplen(op, m, x)
    operand = int.from_bytes(img[o + 1:o + ln], "little")
    lab = "sub:" if o in ents else "    "
    print("%s%s%06X  %-11s  %s" % (lab, mark, pc, img[o:o + ln].hex(" "), fmt(OPS[op][0], OPS[op][1], operand, pc & 0xFFFF, ln)))
    if op == 0xC2:
        if operand & 0x20: m = 0
        if operand & 0x10: x = 0
    elif op == 0xE2:
        if operand & 0x20: m = 1
        if operand & 0x10: x = 1
    pc = (pc & 0xFF0000) | ((pc + ln) & 0xFFFF)
