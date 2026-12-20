"""lowchunks.py ROM -- list traced-code chunks whose opcode statistics look least like code (garbage check)."""
import sys, os, pickle, math, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
rom = open(sys.argv[1], "rb").read()
d = pickle.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "trace.pkl"), "rb"))
kind = d["kind"]; tier = d["tier"]
N = len(rom)
hist = collections.Counter(rom[o] for o in range(N) if kind[o] == 1)
tot = sum(hist.values())
llr = [math.log(((hist[op] + 0.5) / (tot + 128)) / (1 / 256.0)) for op in range(256)]
# score traced code by its own traced opcodes, per run of traced bytes cut to <=128-byte chunks
o = 0
res = []
while o < N:
    if kind[o]:
        s = o
        while o < N and kind[o] and o - s < 128:
            o += 1
        ops = [rom[q] for q in range(s, o) if kind[q] == 1]
        if len(ops) >= 6:
            res.append((sum(llr[p] for p in ops) / len(ops), s, o, tier[s]))
    else:
        o += 1
res.sort()
print("lowest-scoring traced chunks (mean opcode LLR, range, tier):")
for sc, s, e, tr in res[:25]:
    print("  %.2f  %06X-%06X tier %d  %s" % (sc, 0xC00000 | s, 0xC00000 | e, tr, rom[s:s + 24].hex(" ")))
