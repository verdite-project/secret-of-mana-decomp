"""pass1.py ROM [--seeds FILE] [--full] [--summ] [--xref ADDR] [--tables] [--why ADDR M X] [--whybad]

Trace the ROM from the survey seeds (somtrace.py) and print what was found: code bytes, call
targets, jump tables, diagnostics, code bytes per bank. Superseded by tools/dis/trace.py."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sys, time
from tracer import Tracer
import c816
from c816 import to_off
from somlz import decompress

import somtrace
rom = somtrace.load(sys.argv[1])
extra = []
for i, a in enumerate(sys.argv):
    if a == "--seeds":
        extra += somtrace.read_seeds(sys.argv[i + 1])
t = somtrace.run(rom, extra, verbose=True)
print("code bytes", t.stats(), "instr starts", sum(1 for k in t.kind if k == 1))
print("JSR targets", len(t.jsr_t), "JSL targets", len(t.jsl_t), "union", len(set(t.jsr_t) | set(t.jsl_t)))
print("tables", len(t.tables), "entries", sum(len(v[1]) for v in t.tables.values()))
for k, v in t.diag.items():
    print("diag", k, len(v))
    for e in (v if "--full" in sys.argv else v[:25]):
        print("    ", ["%06X" % q if isinstance(q, int) else q for q in e] if isinstance(e, tuple) else "%06X" % e)
print("ram calls", [("%06X" % a, n) for a, n in t.ram_calls.most_common(40)])
nr = t.noreturn_calls()
print("no-return call continuations:", len(nr))
for ret, cctx in nr[:60]:
    print("    ret %06X callee %06X m%d x%d" % (ret, cctx[0], cctx[1], cctx[2]))
per = [0] * 33
for i, k in enumerate(t.kind):
    if k:
        per[i >> 16] += 1
print("per bank:", " ".join("%02X:%d" % (0xC0 + i, n) for i, n in enumerate(per) if n))
if "--summ" in sys.argv:
    for ctx, s in sorted(t.summary.items()):
        if len(s) != 1 or list(s)[0] != (ctx[1], ctx[2]):
            print("summary %06X in m%d x%d -> %s" % (ctx[0], ctx[1], ctx[2], sorted(s)))
for i, a in enumerate(sys.argv):
    if a == "--xref":
        tgt = int(sys.argv[i + 1], 16)
        o = to_off(tgt)
        print("xref %06X: JSR from %s ; JSL from %s ; JMP from %s" % (tgt, ["%06X" % (0xC00000 | q) for q in sorted(t.jsr_t.get(o, []))][:20],
              ["%06X" % (0xC00000 | q) for q in sorted(t.jsl_t.get(o, []))][:20], ["%06X" % (0xC00000 | q) for q in sorted(t.jmp_t.get(o, []))][:20]))
        for site, (tab, ents, c) in t.tables.items():
            if tgt in ents:
                print("   in table %06X (site %06X) index %d of %d" % (tab, 0xC00000 | site, ents.index(tgt), len(ents)))
if "--tables" in sys.argv:
    for site, (tab, ents, c) in sorted(t.tables.items()):
        print("table site %06X tab %06X n=%d call=%s  %s" % (0xC00000 | site, tab, len(ents), c, " ".join("%04X" % (e & 0xFFFF) for e in ents[:300])))

for i, a in enumerate(sys.argv):
    if a == "--why":
        print("\n".join(t.why(int(sys.argv[i + 1], 16), int(sys.argv[i + 2]), int(sys.argv[i + 3]))))

for i, a in enumerate(sys.argv):
    if a == "--whybad":
        seenctx = set()
        k = 0
        for (pc, m, x, ctx) in t.badlog:
            if ctx in seenctx:
                continue
            seenctx.add(ctx)
            print("BAD at %06X m%d x%d ctx %s" % (pc, m, x, "%06X m%d x%d" % ctx if ctx else None))
            print("\n".join(t.why(pc, m, x, 400)[-12:]))
            k += 1
            if k >= int(sys.argv[i + 1]):
                break

def flagchg(lines):
    """keep only lines where flags change vs next line, calls, and returns"""
    out = []
    for i, l in enumerate(lines):
        nxt = lines[i + 1] if i + 1 < len(lines) else ""
        if "return from" in l or " call" in l or "seed" in l or i == 0 or l[9:16] != nxt[9:16]:
            out.append(l)
    return out

for i, a in enumerate(sys.argv):
    if a == "--whyexit":
        ctx = (int(sys.argv[i + 1], 16), int(sys.argv[i + 2]), int(sys.argv[i + 3]))
        em, ex = int(sys.argv[i + 4]), int(sys.argv[i + 5])
        site = t.exit_site.get((ctx, em, ex))
        print("exit site for ctx %06X m%d x%d -> m%d x%d: %s" % (ctx + (em, ex, "%06X" % site if site else None)))
        if site:
            print("\n".join(flagchg(t.why(site, em, ex, 300))[:40]))
