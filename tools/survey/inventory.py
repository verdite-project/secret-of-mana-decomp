"""inventory.py ROM -- rough data inventory: per-256-byte Shannon entropy classes per bank (code excluded via
trace.pkl), FF/00 padding runs, text-like blocks (SoM US text encoding: 0x80 space, 0x81-0x9A a-z, 0x9B-0xB4 A-Z),
BRR sample runs (9-byte blocks, header low bits = loop/end), and 16-bit pointer-table-like blocks."""
import sys, os, pickle, math, collections
rom = open(sys.argv[1], "rb").read()
d = pickle.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "trace.pkl"), "rb"))
kind = d["kind"]
N = len(rom)
BL = 256


def entropy(b):
    c = collections.Counter(b)
    n = len(b)
    return -sum(v / n * math.log2(v / n) for v in c.values())


# padding runs
pad = bytearray(N)
o = 0
padtot = collections.Counter()
padruns = []
while o < N:
    if rom[o] in (0xFF, 0x00) and not kind[o]:
        v = rom[o]
        s = o
        while o < N and rom[o] == v and not kind[o]:
            o += 1
        if o - s >= 32:
            for q in range(s, o):
                pad[q] = 1
            padtot[v] += o - s
            padruns.append((o - s, s, v))
    else:
        o += 1

# BRR runs
brr = bytearray(N)
brr_runs = []
o = 0
while o < N - 9:
    q = o
    n = 0
    while q + 9 <= N:
        h = rom[q]
        if (h >> 4) > 12:
            n = -1
            break
        n += 1
        if h & 1:
            break
        q += 9
        if n > 8000:
            n = -1
            break
    if n >= 24 and q + 9 <= N and rom[q] & 1 and not any(kind[o:q + 9]) and entropy(rom[o:q + 9]) > 5.5:
        # require not-all-same headers / not padding
        if sum(pad[o:q + 9]) < 9:
            brr_runs.append((o, q + 9 - o, n))
            for z in range(o, q + 9):
                brr[z] = 1
            o = q + 9
            continue
    o += 1

text = bytearray(N // BL)
ent = [0.0] * (N // BL)
cls = {}
per = collections.defaultdict(collections.Counter)
for blk in range(N // BL):
    s = blk * BL
    b = rom[s:s + BL]
    bank = s >> 16
    e = entropy(b)
    ent[blk] = e
    ncode = sum(1 for q in range(s, s + BL) if kind[q])
    npad = sum(pad[s:s + BL])
    nbrr = sum(brr[s:s + BL])
    letters = sum(1 for v in b if 0x81 <= v <= 0xB4)
    lower = sum(1 for v in b if 0x81 <= v <= 0x9A)
    spaces = b.count(0x80)
    if ncode > BL // 2:
        c = "code"
    elif npad > BL // 2:
        c = "padding"
    elif nbrr > BL // 2:
        c = "brr"
    elif letters >= 0.45 * BL and 0.04 * BL <= spaces <= 0.30 * BL:
        c = "text"
    elif e >= 7.3:
        c = "high-entropy(>=7.3)"
    elif e >= 6.0:
        c = "mid-entropy(6.0-7.3)"
    elif e >= 3.5:
        c = "low-mid(3.5-6.0)"
    else:
        c = "low(<3.5)"
    cls[blk] = c
    per[bank][c] += BL

cats = ["code", "padding", "brr", "text", "high-entropy(>=7.3)", "mid-entropy(6.0-7.3)", "low-mid(3.5-6.0)", "low(<3.5)"]
print("per bank, bytes by 256-byte block class (block majority):")
print("bank  " + "  ".join("%8s" % c[:8] for c in cats) + "   mean-entropy(non-code)")
tot = collections.Counter()
for bank in range(32):
    es = [ent[blk] for blk in range(bank * 256, bank * 256 + 256) if cls[blk] != "code"]
    print("$%02X   " % (0xC0 + bank) + "  ".join("%8d" % per[bank][c] for c in cats) + "   %.2f" % (sum(es) / len(es) if es else 0))
    for c in cats:
        tot[c] += per[bank][c]
print("all   " + "  ".join("%8d" % tot[c] for c in cats))
print()
print("padding runs >=32 bytes outside code: $FF %d bytes, $00 %d bytes; largest:" % (padtot[0xFF], padtot[0x00]))
for ln, s, v in sorted(padruns, reverse=True)[:25]:
    print("   %06X-%06X  %6d x $%02X" % (0xC00000 | s, 0xC00000 | (s + ln - 1), ln, v))
print()
print("BRR-like runs (>=24 blocks ending with END flag): %d runs, %d bytes" % (len(brr_runs), sum(r[1] for r in brr_runs)))
bb = collections.Counter()
for s, ln, n in brr_runs:
    bb[s >> 16] += ln
print("   per bank:", {("%02X" % (0xC0 + b)): v for b, v in sorted(bb.items())})
if brr_runs:
    print("   first %06X, last ends %06X" % (0xC00000 | brr_runs[0][0], 0xC00000 | (brr_runs[-1][0] + brr_runs[-1][1])))
    for s, ln, n in brr_runs[:60]:
        print("   %06X len %6d (%d blocks)" % (0xC00000 | s, ln, n))
print()
# contiguous class regions (>= 2KB) for a map
print("region map (runs of the same block class, >= 2048 bytes):")
blk = 0
while blk < N // BL:
    s = blk
    while blk < N // BL and cls[blk] == cls[s]:
        blk += 1
    if (blk - s) * BL >= 2048:
        es = ent[s:blk]
        print("   %06X-%06X  %7d  %-22s meanH %.2f" % (0xC00000 | (s * BL), 0xC00000 | (blk * BL - 1), (blk - s) * BL, cls[s], sum(es) / len(es)))
# ---- 4 KB entropy summary -------------------------------------------------
print()
print("4 KB-block entropy per bank (min / mean / max, number of 4 KB blocks with H >= 7.0, and >= 6.5):")
for bank in range(32):
    es = [entropy(rom[(bank << 16) + i * 4096:(bank << 16) + (i + 1) * 4096]) for i in range(16)]
    print("   $%02X  %.2f / %.2f / %.2f   >=7.0: %2d   >=6.5: %2d   %s" % (0xC0 + bank, min(es), sum(es) / 16, max(es),
          sum(1 for e in es if e >= 7.0), sum(1 for e in es if e >= 6.5), " ".join("%.1f" % e for e in es)))

print()
print("(LZ blob detection lives in lzscan.py: strict structural validation)")
pickle.dump(dict(cls=cls, ent=ent, brr=brr_runs), open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "inventory.pkl"), "wb"))
