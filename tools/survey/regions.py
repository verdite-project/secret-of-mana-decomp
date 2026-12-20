"""regions.py ROM -- per code region: which bank form the code was traced in ($00-$3F mirror vs $C0+),
M/X state mix, PPU/APU/CPU register touch counts, entry stubs at region start, JSL fan-in/out by region."""
import sys, os, pickle, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import somtrace
from c816 import OPS, oplen
img = somtrace.load(sys.argv[1])
d = pickle.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "trace.pkl"), "rb"))
kind = d["kind"]; iflags = d["iflags"]; ibank = d["ibank"]
REG = [(0x000000, 0x0032FF), (0x003800, 0x005DFF), (0x006400, 0x007FFF), (0x008000, 0x00A0FF), (0x00A400, 0x00FFFF),
       (0x010000, 0x014DFF), (0x018000, 0x01FFFF), (0x020000, 0x027FFF), (0x028000, 0x02A7FF), (0x02A800, 0x02B7FF), (0x02B800, 0x02D4FF),
       (0x030000, 0x0306FF), (0x064000, 0x0646FF), (0x075000, 0x0771FF), (0x08E000, 0x08EFFF), (0x09FD80, 0x09FFFF),
       (0x0C0900, 0x0C0BFF), (0x0FFE00, 0x0FFFFF), (0x104C00, 0x104EFF), (0x10C600, 0x10DEFF), (0x13EA00, 0x13FFFF),
       (0x19FC00, 0x19FEFF), (0x1BF900, 0x1BF9FF), (0x1CF900, 0x1CFAFF)]


def reg_of(o):
    for i, (a, b) in enumerate(REG):
        if a <= o <= b:
            return i
    return None


stats = [collections.Counter() for _ in REG]
for o in range(0x200000):
    if kind[o] == 1:
        r = reg_of(o)
        if r is None:
            continue
        s = stats[r]
        s["instr"] += 1
        s["mirror" if ibank.get(o, 0xC0) < 0x40 else "hi"] += 1
        fl = sorted(iflags[o])[0]
        s["m%dx%d" % fl] += 1
        op = img[o]
        mn, mode = OPS[op]
        ln = oplen(op, fl[0], fl[1])
        if mode in ("a", "ax", "ay", "al", "alx") :
            v = int.from_bytes(img[o + 1:o + 3], "little")
            if mode in ("al", "alx") and img[o + 3] not in (0x00, 0x7E):
                continue
            if 0x2100 <= v <= 0x213F: s["PPU"] += 1
            elif 0x2140 <= v <= 0x2143: s["APU"] += 1
            elif 0x4200 <= v <= 0x437F: s["CPU/DMA"] += 1
            elif 0x4016 <= v <= 0x4017 or 0x4218 <= v <= 0x421F: s["JOY"] += 1
    if kind[o]:
        r = reg_of(o)
        if r is not None:
            stats[r]["bytes"] += 1
jin = [collections.Counter() for _ in REG]
jout = [collections.Counter() for _ in REG]
for tgt, sites in d["jsl"].items():
    rt = reg_of(tgt)
    for sO in sites:
        rs = reg_of(sO) if sO < 0x200000 else None
        if rt is not None:
            jin[rt]["%s" % (("%06X" % (0xC00000 | REG[rs][0])) if rs is not None else "RAM/other")] += 1
        if rs is not None and rt is not None:
            jout[rs]["%06X" % (0xC00000 | REG[rt][0])] += 1
jsl_t = collections.Counter(reg_of(t) for t in d["jsl"])
jsr_t = collections.Counter(reg_of(t) for t in d["jsr"])
for i, (a, b) in enumerate(REG):
    s = stats[i]
    if not s["instr"]:
        continue
    print("%06X-%06X code %6d B | run as: mirror %3d%% | m1x0 %2d%% m0x0 %2d%% m1x1 %2d%% m0x1 %2d%% | PPU %4d APU %3d CPU/DMA %4d | JSR targets %4d, JSL targets %3d" % (
        0xC00000 | a, 0xC00000 | b, s["bytes"], 100 * s["mirror"] // s["instr"],
        100 * s["m1x0"] // s["instr"], 100 * s["m0x0"] // s["instr"], 100 * s["m1x1"] // s["instr"], 100 * s["m0x1"] // s["instr"],
        s["PPU"], s["APU"], s["CPU/DMA"], jsr_t[i], jsl_t[i]))
    print("        first bytes: %s" % img[a:a + 12].hex(" "))
    print("        JSL in from: %s" % dict(jin[i].most_common(8)))
    print("        JSL out to : %s" % dict(jout[i].most_common(8)))
