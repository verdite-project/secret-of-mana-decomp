"""srcount.py ROM -- stack-relative addressing usage per tier (and in the RAM program), instruction counts per tier."""
import sys, os, pickle, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import somtrace
from c816 import OPS
img = somtrace.load(sys.argv[1])
d = pickle.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "trace.pkl"), "rb"))
kind = d["kind"]; tier = d["tier"]
R = 0x200000
c = collections.Counter()
for o in range(len(kind)):
    if kind[o] == 1:
        where = "ram" if o >= R else "t%d" % tier[o]
        c[(where, "instr")] += 1
        md = OPS[img[o]][1]
        if md in ("sr", "sry"):
            c[(where, md)] += 1
            c[(where, OPS[img[o]][0] + " " + md)] += 1
for w in ("t1", "t2", "t3", "ram"):
    print(w, "instructions", c[(w, "instr")], "d,S", c[(w, "sr")], "(d,S),Y", c[(w, "sry")],
          {k[1]: v for k, v in c.items() if k[0] == w and " " in k[1]})
