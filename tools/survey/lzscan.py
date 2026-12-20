"""lzscan.py ROM -- find SoM-LZ blobs by trial decode with structural validation:
header [type<=5][00][size BE]; every copy distance valid; output ends exactly at size; and no 'wasteful'
literal-after-short-literal command pairs (a real compressor never emits them; random data does constantly)."""
import sys, os, pickle, collections
rom = open(sys.argv[1], "rb").read()
N = len(rom)
try:
    kind = pickle.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "trace.pkl"), "rb"))["kind"]
except Exception:
    kind = bytes(N)


def try_lz(off, strict=True):
    t = rom[off]
    size = (rom[off + 2] << 8) | rom[off + 3]
    if size < 64:
        return None
    mask = 0x1F >> t
    shift = 5 - t
    n = 0
    p = off + 4
    copies = lits = waste = 0
    prev_lit = -1
    while n < size:
        if p + 1 >= N:
            return None
        c = rom[p]; p += 1
        if c < 0x80:
            if prev_lit >= 0 and prev_lit < 0x7F:
                waste += 1
                if strict:
                    return None
            n += c + 1
            p += c + 1
            lits += 1
            prev_lit = c
        else:
            v = c & 0x7F
            dist = (((v & mask) << 8) | rom[p]) + 1
            p += 1
            if dist > n:
                return None
            n += (v >> shift) + 3
            copies += 1
            prev_lit = -1
    if n != size or copies < 3:
        return None
    return p - off, size, copies, lits, waste


if len(sys.argv) > 2:
    for a in sys.argv[2:]:
        print(a, try_lz(int(a, 16), strict=False))
    sys.exit()
lz = []
o = 0
while o < N - 8:
    if rom[o] <= 5 and rom[o + 1] == 0 and not kind[o]:
        r = try_lz(o)
        if r and not any(kind[o:o + r[0]]):
            lz.append((o, r[0], r[1], rom[o]))
            o += r[0]
            continue
    o += 1
print("%d blobs, %d compressed bytes -> %d decompressed bytes" % (len(lz), sum(l[1] for l in lz), sum(l[2] for l in lz)))
lb = collections.defaultdict(lambda: [0, 0, 0])
for (o, cl, dl, t) in lz:
    lb[o >> 16][0] += 1; lb[o >> 16][1] += cl; lb[o >> 16][2] += dl
for b in sorted(lb):
    print("   $%02X: %4d blobs, %6d compressed, %7d decompressed" % (0xC0 + b, lb[b][0], lb[b][1], lb[b][2]))
print("by type:", dict(collections.Counter(l[3] for l in lz)))
print("decompressed size histogram:", dict(collections.Counter(min(l[2] // 4096 * 4, 32) for l in lz)))
for (o, cl, dl, t) in lz[:400]:
    print("   %06X type %d  %6d -> %6d" % (0xC00000 | o, t, cl, dl))
pickle.dump(lz, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "lz.pkl"), "wb"))
