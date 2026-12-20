"""blobcheck.py ROM -- linear-sweep code-likeness of the untraced part of the decompressed RAM program
(LZ blob C7:7C00 -> 7E:8000), using the opcode statistics of traced ROM code."""
import sys, os, pickle, math, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import somtrace
from c816 import oplen
img = somtrace.load(sys.argv[1])
d = pickle.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "trace.pkl"), "rb"))
kind = d["kind"]
R = 0x200000
E = len(img) - 16
hist = collections.Counter(img[o] for o in range(R) if kind[o] == 1)
tot = sum(hist.values())
llr = [math.log(((hist[op] + 0.5) / (tot + 128)) / (1 / 256.0)) for op in range(256)]


def score(lo, hi):
    best = -99
    for m in (1, 0):
        for st in (0, 1, 2):
            o = lo + st; s = 0.0; n = 0; mm = m
            while o < hi:
                op = img[o]
                if op == 0xC2 and img[o + 1] & 0x20: mm = 0
                if op == 0xE2 and img[o + 1] & 0x20: mm = 1
                s += llr[op]; n += 1
                o += oplen(op, mm, 0)
            if n:
                best = max(best, s / n)
    return best


traced = sum(1 for o in range(R, E) if kind[o])
like = 0
o = R
rows = []
while o < E:
    if kind[o] == 0:
        s = o
        while o < E and kind[o] == 0:
            o += 1
        q = s
        while q < o:
            h = min(o, q + 256)
            if h - q >= 24:
                sc = score(q, h)
                if sc >= 0.79:
                    like += h - q
                rows.append((q - R + 0x8000, h - q, sc))
            q = h
    else:
        o += 1
print("RAM program: %d bytes total, %d traced as code, %d untraced bytes in code-like chunks (LLR>=0.79), rest %d (data/tables)" % (
    E - R, traced, like, E - R - traced - like))
print("call targets inside RAM program:", sum(1 for t in d["jsr"] if t >= R), "JSR,", sum(1 for t in d["jsl"] if t >= R), "JSL")
