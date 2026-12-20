"""crosscheck.py ROM [--list N] -- independent linear-sweep cross-check of the tracer result (trace.pkl).

Every unreached run is cut into chunks of <=256 bytes; each chunk is linearly decoded in the 4 M/X states and
scored by (a) mean log-likelihood ratio of its opcodes against the opcode histogram of traced code and
(b) the number of JSR/JSL operands that hit already-known subroutine entries.
The threshold is calibrated on chunks of traced code (5th percentile)."""
import sys, os, pickle, math, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from c816 import OPS, oplen

rom = open(sys.argv[1], "rb").read()
d = pickle.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "trace.pkl"), "rb"))
kind = d["kind"]
N = len(rom)
funcs = set(d["jsr"]) | set(d["jsl"])

hist = collections.Counter(rom[o] for o in range(N) if kind[o] == 1)
tot = sum(hist.values())
llr = [math.log(((hist[op] + 0.5) / (tot + 128)) / (1 / 256.0)) for op in range(256)]


def score(lo, hi):
    """best mean opcode LLR over the 4 flag states and 3 start alignments; plus known-call hits"""
    best = -99
    for m in (1, 0):
        for x in (0, 1):
            for st in (0, 1, 2):
                o = lo + st
                s = 0.0
                n = 0
                mm, xx = m, x
                while o < hi:
                    op = rom[o]
                    ln = oplen(op, mm, xx)
                    if op == 0xC2:
                        if rom[o + 1] & 0x20: mm = 0
                        if rom[o + 1] & 0x10: xx = 0
                    elif op == 0xE2 and o + 1 < N:
                        if rom[o + 1] & 0x20: mm = 1
                        if rom[o + 1] & 0x10: xx = 1
                    s += llr[op]
                    n += 1
                    o += ln
                if n:
                    best = max(best, s / n)
    calls = 0
    bank = lo & 0xFF0000
    for o in range(lo, hi - 2):
        if rom[o] == 0x20:
            t = bank | rom[o + 1] | (rom[o + 2] << 8)
            if t in funcs:
                calls += 1
        elif rom[o] == 0x22 and o + 3 < N:
            b = rom[o + 3]
            t = ((b & 0x1F) << 16) | rom[o + 1] | (rom[o + 2] << 8)
            if (b >= 0xC0 or (b < 0x40 and rom[o + 2] >= 0x80)) and t in funcs:
                calls += 1
    return best, calls


def runs(pred):
    out = []
    o = 0
    while o < N:
        if pred(o):
            s = o
            while o < N and pred(o) and (o >> 16) == (s >> 16):
                o += 1
            out.append((s, o))
        else:
            o += 1
    return out


def chunks(rs, minlen=24):
    for (s, e) in rs:
        if e - s < minlen:
            continue
        o = s
        while o < e:
            h = min(e, o + 256)
            if h - o >= minlen:
                yield (o, h)
            o = h


code_chunks = list(chunks(runs(lambda o: kind[o] != 0)))
cs = sorted(score(a, b)[0] for (a, b) in code_chunks)
thr = cs[len(cs) * 5 // 100]
print("calibration: %d chunks of traced code; LLR percentiles 1%%=%.2f 5%%=%.2f 50%%=%.2f" % (
    len(cs), cs[len(cs) // 100], thr, cs[len(cs) // 2]))

tier = d["tier"]
for tno in (1, 2, 3):
    tc = sorted(score(a, b)[0] for (a, b) in chunks(runs(lambda o: kind[o] != 0 and tier[o] == tno)))
    if tc:
        print("  tier %d chunks: %d; LLR 1%%=%.2f 5%%=%.2f 50%%=%.2f; below global 1%% cut: %d" % (
            tno, len(tc), tc[len(tc) // 100], tc[len(tc) * 5 // 100], tc[len(tc) // 2], sum(1 for v in tc if v < cs[len(cs) // 100])))
unk = list(chunks(runs(lambda o: kind[o] == 0)))
per_bank = collections.Counter()
per_bank_strong = collections.Counter()
hits = []
allsc = []
for (a, b) in unk:
    sc, calls = score(a, b)
    allsc.append(sc)
    if sc >= thr:
        per_bank[a >> 16] += b - a
        if calls >= 1:
            per_bank_strong[a >> 16] += b - a
        hits.append((a, b, sc, calls))
allsc.sort()
print("unreached chunks: %d; LLR percentiles 50%%=%.2f 90%%=%.2f 99%%=%.2f" % (len(allsc), allsc[len(allsc) // 2], allsc[len(allsc) * 9 // 10], allsc[len(allsc) * 99 // 100]))
print("unreached bytes in chunks scoring >= threshold: %d ; of which with >=1 call to a known subroutine: %d" % (
    sum(per_bank.values()), sum(per_bank_strong.values())))
print("per bank (code-like unreached bytes / with known calls):")
for b in range(32):
    if per_bank[b]:
        print("  %02X: %6d / %6d" % (0xC0 + b, per_bank[b], per_bank_strong[b]))
if "--list" in sys.argv:
    n = int(sys.argv[sys.argv.index("--list") + 1])
    # merge adjacent hits
    merged = []
    for h in hits:
        if merged and merged[-1][1] == h[0]:
            merged[-1] = (merged[-1][0], h[1], max(merged[-1][2], h[2]), merged[-1][3] + h[3])
        else:
            merged.append(h)
    merged.sort(key=lambda h: -(h[1] - h[0]))
    for (a, b, sc, calls) in merged[:n]:
        print("  %06X-%06X len %5d  llr %.2f  known-calls %d" % (0xC00000 | a, 0xC00000 | b, b - a, sc, calls))
pickle.dump(dict(hits=hits, thr=thr), open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "crosscheck.pkl"), "wb"))
