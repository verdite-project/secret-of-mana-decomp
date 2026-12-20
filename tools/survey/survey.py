"""survey.py ROM [--seeds file]... -- full trace (tier 1 = statically reached from reset/interrupt seeds,
tier 2 = probable code adjacent to known code) and save the result map for the report scripts."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pickle, time
import somtrace
from somtrace import ROMSIZE

img = somtrace.load(sys.argv[1])
extra = []
for i, a in enumerate(sys.argv):
    if a == "--seeds":
        extra += somtrace.read_seeds(sys.argv[i + 1])
t0 = time.time()
t = somtrace.run(img, extra, verbose=True)
c1 = sum(1 for k in t.kind[:ROMSIZE] if k)
f1 = (set(t.jsr_t), set(t.jsl_t))
print("tier1: code bytes in ROM %d (+%d in RAM overlay), JSR targets %d, JSL targets %d, union %d" % (
    c1, sum(1 for k in t.kind[ROMSIZE:] if k), len(f1[0]), len(f1[1]), len(f1[0] | f1[1])))
diag1 = {k: len(v) for k, v in t.diag.items()}
acc = somtrace.probable_pass(t, img, verbose=True)
c2 = sum(1 for k in t.kind[:ROMSIZE] if k)
print("tier2: code bytes in ROM %d, JSR targets %d, JSL targets %d, union %d, accepted starts %d" % (
    c2, len(t.jsr_t), len(t.jsl_t), len(set(t.jsr_t) | set(t.jsl_t)), len(acc)))
acc3 = somtrace.interior_pass(t, img, verbose=True)
c3 = sum(1 for k in t.kind[:ROMSIZE] if k)
print("tier3: code bytes in ROM %d, JSR targets %d, JSL targets %d, union %d, accepted starts %d" % (
    c3, len(t.jsr_t), len(t.jsl_t), len(set(t.jsr_t) | set(t.jsl_t)), len(acc3)))
acc = acc + acc3
print("diag tier1:", diag1)
print("diag total:", {k: len(v) for k, v in t.diag.items()})
print("time %.1fs" % (time.time() - t0))
out = dict(kind=bytes(t.kind), tier=bytes(t.tier), iflags={k: sorted(v) for k, v in t.iflags.items()},
           jsr={k: sorted(v) for k, v in t.jsr_t.items()}, jsl={k: sorted(v) for k, v in t.jsl_t.items()},
           jmp={k: sorted(v) for k, v in t.jmp_t.items()},
           tables={k: v for k, v in t.tables.items()}, func_tier=dict(t.func_tier), accepted=acc,
           diag={k: list(v) for k, v in t.diag.items()}, ibank=dict(t.ibank), overlays=list(somtrace.c816.OVERLAYS),
           badlog=list(t.badlog), ram_calls=dict(t.ram_calls))
pickle.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "trace.pkl"), "wb"))
