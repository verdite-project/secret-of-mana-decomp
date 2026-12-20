"""report_code.py ROM -- numbers for the code/data split, subroutine counts, addressing-mode metrics
and the cross-bank call matrix, from trace.pkl."""
import sys, os, pickle, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import somtrace
from c816 import OPS, oplen

img = somtrace.load(sys.argv[1])
d = pickle.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "trace.pkl"), "rb"))
kind = d["kind"]; tier = d["tier"]; iflags = d["iflags"]
R = 0x200000

print("== code bytes (ROM only) ==")
tot = [0, 0, 0, 0]
print("bank   tier1   tier2   tier3   code    non-code  code%")
for b in range(32):
    c = [0, 0, 0, 0]
    for o in range(b << 16, (b + 1) << 16):
        if kind[o]:
            c[tier[o]] += 1
    s = c[1] + c[2] + c[3]
    for i in range(4):
        tot[i] += c[i]
    print("$%02X  %6d  %6d  %6d  %6d  %6d   %5.1f" % (0xC0 + b, c[1], c[2], c[3], s, 65536 - s, 100.0 * s / 65536))
s = tot[1] + tot[2] + tot[3]
print("all   %6d  %6d  %6d  %6d  %7d  %5.1f" % (tot[1], tot[2], tot[3], s, R - s, 100.0 * s / R))
ov = sum(1 for o in range(R, len(kind)) if kind[o])
print("RAM overlay (LZ blob C7:7C00, %d bytes decompressed): %d bytes traced as code" % (len(kind) - R - 16, ov))

tabbytes = set()
tabents = set()
for site, (tab, ents, call) in d["tables"].items():
    o = somtrace.to_off(tab)
    for i in range(2 * len(ents)):
        tabbytes.add(o + i)
    for e in ents:
        tabents.add(somtrace.to_off(e))
print("jump tables (JMP/JSR (abs,X)): %d tables, %d entries (%d distinct targets), %d bytes of table data" % (
    len(d["tables"]), sum(len(v[1]) for v in d["tables"].values()), len(tabents), len(tabbytes)))

print("\n== entry points ==")
jsr = set(d["jsr"]); jsl = set(d["jsl"])
ft = d["func_tier"]
for name, st in (("JSR targets", jsr), ("JSL targets", jsl), ("JSR or JSL", jsr | jsl)):
    rom_ = [o for o in st if o < R]
    by = collections.Counter(ft.get(o, 0) for o in rom_)
    print("%-12s ROM %5d (first seen in tier1 %d, tier2 %d, tier3 %d) ; RAM-blob %d" % (
        name, len(rom_), by[1], by[2], by[3], len(st) - len(rom_)))
acc = set(somtrace.to_off(a[0]) for a in d["accepted"])
allent = (jsr | jsl | tabents | acc)
print("jump-table targets not also call targets: %d" % len([o for o in tabents - jsr - jsl if o < R]))
print("tier2/3 accepted starts not also call/table targets: %d" % len([o for o in acc - jsr - jsl - tabents if o < R]))
print("union of all entry points in ROM: %d" % len([o for o in allent if o < R]))
rets = collections.Counter()
ninstr = 0
for o in range(R):
    if kind[o] == 1:
        ninstr += 1
        if img[o] in (0x60, 0x6B, 0x40):
            rets[OPS[img[o]][0]] += 1
print("instructions in ROM: %d ; return instructions: RTS %d, RTL %d, RTI %d" % (ninstr, rets["RTS"], rets["RTL"], rets["RTI"]))

print("\n== addressing-mode / idiom metrics (traced ROM code, all tiers) ==")
mode_c = collections.Counter(); mn_c = collections.Counter(); per_bank_sr = collections.Counter()
flag_states = collections.Counter()
for o in range(R):
    if kind[o] == 1:
        mn, mode = OPS[img[o]]
        mode_c[mode] += 1
        mn_c[mn] += 1
        if mode in ("sr", "sry"):
            per_bank_sr[o >> 16] += 1
        for f in iflags[o]:
            flag_states[f] += 1
print("stack-relative d,S: %d ; (d,S),Y: %d ; of %d instructions (%.2f%%)" % (
    mode_c["sr"], mode_c["sry"], ninstr, 100.0 * (mode_c["sr"] + mode_c["sry"]) / ninstr))
print("  per bank:", {("%02X" % (0xC0 + b)): n for b, n in sorted(per_bank_sr.items())})
for mn in ("REP", "SEP", "MVN", "MVP", "PHP", "PLP", "PHD", "PLD", "TCD", "TDC", "TSC", "TCS", "PHB", "PLB", "PEA", "PER", "PEI", "XBA", "JSR", "JSL", "JMP", "JML", "RTS", "RTL", "BRK", "COP", "WAI", "XCE"):
    print("  %s %d" % (mn, mn_c[mn]), end=";")
print()
print("instruction-start flag states seen (m,x):", dict(flag_states))
multi = sum(1 for o in range(R) if kind[o] == 1 and len(iflags[o]) > 1)
print("instructions reached in more than one M/X state: %d" % multi)

# frame-prologue detection: function entries whose first 12 instructions contain TSC...TCD
framed = collections.Counter(); nfunc = collections.Counter()
for o in sorted(jsr | jsl):
    if o >= R:
        continue
    nfunc[o >> 16] += 1
    q = o
    seq = []
    fl = sorted(iflags.get(q, [(1, 0)]))[0]
    m, x = fl
    for _ in range(12):
        if q >= R or kind[q] != 1:
            break
        op = img[q]
        seq.append(OPS[op][0])
        ln = oplen(op, m, x)
        if op == 0xC2:
            if img[q + 1] & 0x20: m = 0
            if img[q + 1] & 0x10: x = 0
        elif op == 0xE2:
            if img[q + 1] & 0x20: m = 1
            if img[q + 1] & 0x10: x = 1
        q += ln
    if "TSC" in seq and "TCD" in seq:
        framed[o >> 16] += 1
print("call targets with a TSC..TCD stack-frame prologue in their first 12 instructions, per bank (framed/total):")
print("  ", {("%02X" % (0xC0 + b)): "%d/%d" % (framed[b], nfunc[b]) for b in sorted(nfunc)})

print("\n== cross-bank JSL matrix (distinct call sites; caller bank -> callee bank) ==")
mat = collections.Counter()
for tgt, sites in d["jsl"].items():
    for sO in sites:
        cb = "RAM" if sO >= R else "%02X" % (0xC0 + (sO >> 16))
        tb = "RAM" if tgt >= R else "%02X" % (0xC0 + (tgt >> 16))
        mat[(cb, tb)] += 1
for (cb, tb), n in sorted(mat.items()):
    print("  %s -> %s : %d" % (cb, tb, n))
print("JSL targets per callee bank:", dict(sorted(collections.Counter("RAM" if t >= R else "%02X" % (0xC0 + (t >> 16)) for t in jsl).items())))
print("JSR targets per bank:", dict(sorted(collections.Counter("RAM" if t >= R else "%02X" % (0xC0 + (t >> 16)) for t in jsr).items())))
print("top JSL fan-in:", [("%06X" % (0xC00000 | t), len(s)) for t, s in sorted(d["jsl"].items(), key=lambda kv: -len(kv[1]))[:15]])
print("top JSR fan-in:", [("%06X" % (0xC00000 | t), len(s)) for t, s in sorted(d["jsr"].items(), key=lambda kv: -len(kv[1]))[:15]])

# contiguous code regions (merge gaps < 512 bytes)
print("\n== code regions (traced code, gaps < 1024 merged) ==")
o = 0
regs = []
while o < R:
    if kind[o]:
        s = o
        last = o
        while o < R and (o >> 16) == (s >> 16) and (kind[o] or o - last < 1024):
            if kind[o]:
                last = o
            o += 1
        regs.append((s, last + 1))
        o = last + 1
    else:
        o += 1
for (s, e) in regs:
    n = sum(1 for q in range(s, e) if kind[q])
    if n >= 64:
        print("  %06X-%06X  span %6d  code %6d (%.0f%%)" % (0xC00000 | s, 0xC00000 | (e - 1), e - s, n, 100.0 * n / (e - s)))
