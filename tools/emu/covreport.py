"""covreport.py -- compare runtime coverage with the static trace (tools/survey/trace.pkl).

    python tools/emu/coverage.py report [COV.tsv ...] [--out DIR]

Writes DIR/report.txt (also printed) and DIR/findings.tsv (default DIR = build/emu/coverage).

findings.tsv, tab separated: kind, address (canonical $C0-based for ROM), executed-as
addresses, detail. Kinds:

    notcode      executed ROM instruction the static trace did not mark as code at all
    misaligned   executed ROM instruction that starts on a byte the static trace decoded as
                 an operand byte (the static decode is wrong there, or code overlaps)
    flags        executed with an M/X state the static trace did not list for that instruction
                 (detail says whether the instruction's length depends on the flag)
    ijmp_target  indirect jump/call target the static trace did not mark as an instruction
    rjmp         RTS/RTL used as a computed jump (successor is not after an executed call)
    ram          code executed from RAM (address range, bytes)

The static trace is read only (kind / tier / iflags arrays, see tools/survey).
"""
import os
import pickle
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import coverage                      # noqa: E402
from coverage import ROM_SIZE, canon, rom_offset   # noqa: E402

TRACE_PKL = os.path.join(coverage.ROOT, "tools", "survey", "trace.pkl")
# opcodes whose length depends on M (immediate accumulator ops) or X (immediate index ops)
M_IMM = {0x09, 0x29, 0x49, 0x69, 0x89, 0xA9, 0xC9, 0xE9}
X_IMM = {0xA0, 0xA2, 0xC0, 0xE0}


def _ranges(sorted_ints, gap=1):
    out = []
    start = prev = None
    for v in sorted_ints:
        if start is None:
            start = prev = v
        elif v - prev <= gap:
            prev = v
        else:
            out.append((start, prev))
            start = prev = v
    if start is not None:
        out.append((start, prev))
    return out


def main(argv):
    out_dir = coverage.COV_DIR
    if "--out" in argv:
        i = argv.index("--out")
        out_dir = argv[i + 1]
        del argv[i:i + 2]
    cov = coverage.load(*argv)
    with open(TRACE_PKL, "rb") as f:
        st = pickle.load(f)
    kind, tier, iflags = st["kind"], st["tier"], st["iflags"]
    overlays = st.get("overlays", [])
    lines = []
    findings = []

    def P(s=""):
        lines.append(s)

    execk = cov.executed_rom_bytes()
    recs = cov.recs
    rom_addrs = [a for a in recs if rom_offset(a) is not None]
    ram_addrs = sorted(a for a in recs if rom_offset(a) is None)

    P("Runtime coverage vs static trace")
    P("  coverage files: %s" % (", ".join(os.path.basename(p) for p in argv) or os.path.basename(coverage.MERGED)))
    P("  trace rows (instructions executed): %d" % cov.acc.rows)
    P("  distinct executed addresses: %d (ROM %d, RAM %d)" % (len(recs), len(rom_addrs), len(ram_addrs)))
    P()
    P("== ROM code bytes: static vs executed, per bank ==")
    P("bank  static   tier1   tier2   tier3   exec   exec&static  exec-not-static  static%exec  t1%  t2%  t3%")
    tot = [0] * 10
    for b in range(ROM_SIZE >> 16):
        lo, hi = b << 16, (b + 1) << 16
        s = [0, 0, 0, 0]
        ex = both = new = 0
        bt = [0, 0, 0, 0]
        for o in range(lo, hi):
            k, e = kind[o], execk[o]
            if k:
                s[tier[o]] += 1
            if e:
                ex += 1
                if k:
                    both += 1
                    bt[tier[o]] += 1
                else:
                    new += 1
        stat = s[1] + s[2] + s[3]
        if stat or ex:
            pct = lambda a, b_: ("%5.1f" % (100.0 * a / b_)) if b_ else "    -"
            P("$%02X  %6d  %6d  %6d  %6d  %6d  %6d  %6d       %s    %s %s %s" % (
                0xC0 + b, stat, s[1], s[2], s[3], ex, both, new, pct(both, stat),
                pct(bt[1], s[1]), pct(bt[2], s[2]), pct(bt[3], s[3])))
        for i, v in enumerate((stat, s[1], s[2], s[3], ex, both, new, bt[1], bt[2], bt[3])):
            tot[i] += v
    pct = lambda a, b_: ("%5.1f" % (100.0 * a / b_)) if b_ else "    -"
    P("all  %6d  %6d  %6d  %6d  %6d  %6d  %6d       %s    %s %s %s" % (
        tot[0], tot[1], tot[2], tot[3], tot[4], tot[5], tot[6], pct(tot[5], tot[0]),
        pct(tot[7], tot[1]), pct(tot[8], tot[2]), pct(tot[9], tot[3])))
    P()

    # ---- executed ROM instructions vs static marks -----------------------------------
    by_off = {}
    for a in rom_addrs:
        by_off.setdefault(rom_offset(a), []).append(a)
    notcode, misal, flagdiff = [], [], []
    mirrors = 0
    for off in sorted(by_off):
        addrs = sorted(by_off[off])
        if len(addrs) > 1:
            mirrors += 1
        obs = set()
        for a in addrs:
            r = recs[a]
            for f in r.flags:
                obs.add((1, 1) if f == "E" else (1 if f[0] == "M" else 0, 1 if f[1] == "X" else 0))
        if kind[off] == 0:
            notcode.append(off)
        elif kind[off] == 2:
            misal.append(off)
        else:
            stat = set(tuple(t) for t in iflags.get(off, ()))
            extra = obs - stat
            if extra:
                flagdiff.append((off, sorted(obs), sorted(stat), sorted(extra)))
    P("== executed ROM instructions the static trace got differently ==")
    P("instruction starts executed: %d ROM offsets (%d of them under more than one bank mirror)" % (len(by_off), mirrors))
    P("  not marked as code:            %d instructions" % len(notcode))
    P("  start inside a static operand: %d instructions" % len(misal))
    P("  extra M/X state at runtime:    %d instructions" % len(flagdiff))
    lendep = 0
    for off, obs, stat, extra in flagdiff:
        r = recs[by_off[off][0]]
        op = r.bytes[0][0] if r.bytes else -1
        allst = set(obs) | set(stat)
        dep = (op in M_IMM and len({m for m, _ in allst}) > 1) or (op in X_IMM and len({x for _, x in allst}) > 1)
        lendep += bool(dep)
        findings.append(("flags", canon(off), by_off[off],
                         "observed %s static %s%s" % (_fl(obs), _fl(stat), " LENGTH-DEPENDS" if dep else "")))
    P("    of which the instruction length depends on the differing flag: %d" % lendep)
    P()
    P("-- not marked as code (ranges of executed instruction starts, canonical addresses) --")
    for lo, hi in _ranges(notcode, gap=4):
        n = sum(1 for o in notcode if lo <= o <= hi)
        as_exec = sorted({a >> 16 for o in notcode if lo <= o <= hi for a in by_off[o]})
        P("  %06X-%06X  %4d instructions  executed in bank(s) %s" % (canon(lo), canon(hi), n, ",".join("%02X" % b for b in as_exec)))
    for o in notcode:
        r = recs[by_off[o][0]]
        findings.append(("notcode", canon(o), by_off[o], "bytes %s flags %s count %d" % (
            "|".join(b.hex().upper() for b in r.bytes), ",".join(sorted(r.flags)), sum(recs[a].count for a in by_off[o]))))
    P()
    P("-- start inside a static operand byte --")
    for lo, hi in _ranges(misal, gap=4):
        n = sum(1 for o in misal if lo <= o <= hi)
        P("  %06X-%06X  %4d instructions" % (canon(lo), canon(hi), n))
    for o in misal:
        r = recs[by_off[o][0]]
        findings.append(("misaligned", canon(o), by_off[o], "bytes %s flags %s" % (
            "|".join(b.hex().upper() for b in r.bytes), ",".join(sorted(r.flags)))))
    P()
    P("-- extra M/X states (first 60; all are in findings.tsv) --")
    for off, obs, stat, extra in flagdiff[:60]:
        P("  %06X  observed %-22s static %s" % (canon(off), _fl(obs), _fl(stat)))
    P()

    # ---- indirect jumps ---------------------------------------------------------------
    ij_sites = [(a, r) for a, r in sorted(recs.items()) if r.ijmp]
    ij_targets = {t for _, r in ij_sites for t in r.ijmp}
    bad_t = []
    for a, r in ij_sites:
        for t in r.ijmp:
            o = rom_offset(t)
            if o is not None and kind[o] != 1:
                bad_t.append((a, t))
                findings.append(("ijmp_target", canon(o), [t], "from %06X; static kind %d" % (a, kind[o])))
    P("== indirect jumps and calls ==")
    P("sites executed: %d; distinct targets: %d; targets the static trace did not mark as an instruction start: %d" % (
        len(ij_sites), len(ij_targets), len(bad_t)))
    by_op = {}
    for a, r in ij_sites:
        op = r.bytes[0][0]
        by_op.setdefault(op, [0, 0])
        by_op[op][0] += 1
        by_op[op][1] += len(r.ijmp)
    names = {0x6C: "JMP (a)", 0x7C: "JMP (a,X)", 0xDC: "JML [a]", 0xFC: "JSR (a,X)"}
    for op in sorted(by_op):
        P("  %-10s %4d sites, %5d site/target pairs" % (names.get(op, "%02X" % op), by_op[op][0], by_op[op][1]))
    rj = [(a, r) for a, r in sorted(recs.items()) if r.rjmp]
    P("RTS/RTL used as a jump (successor is not after an executed JSR/JSL): %d sites, %d site/target pairs" % (
        len(rj), sum(len(r.rjmp) for _, r in rj)))
    for a, r in rj[:40]:
        P("  %06X %s -> %s%s" % (a, "RTL" if r.bytes[0][0] == 0x6B else "RTS",
                                ",".join("%06X" % t for t in r.rjmp[:8]), " ..." if len(r.rjmp) > 8 else ""))
        findings.append(("rjmp", a, [a], "targets " + ",".join("%06X" % t for t in r.rjmp)))
    for a, r in rj[40:]:
        findings.append(("rjmp", a, [a], "targets " + ",".join("%06X" % t for t in r.rjmp)))
    P()

    # ---- RAM code -----------------------------------------------------------------------
    P("== code executed from RAM ==")
    ram_bytes = set()
    for a in ram_addrs:
        n = max((len(b) for b in recs[a].bytes), default=1)
        for i in range(n):
            ram_bytes.add(a + i)
    ov_static = 0
    ov_exec_static = 0
    ovk = {}
    for ent in overlays:
        s, e, vo = ent[0], ent[1], ent[2]
        for a in range(s, e):
            if kind[vo + a - s]:
                ov_static += 1
                ovk[a] = kind[vo + a - s]
    for a in ram_bytes:
        if a in ovk:
            ov_exec_static += 1
    P("RAM instruction starts executed: %d; instruction bytes: %d" % (len(ram_addrs), len(ram_bytes)))
    P("static trace of the RAM program (%s): %d bytes marked code; executed %d of them; executed RAM bytes outside it: %d" % (
        ", ".join("%06X-%06X" % (e[0], e[1] - 1) for e in overlays), ov_static, ov_exec_static,
        len(ram_bytes) - ov_exec_static))
    for lo, hi in _ranges(sorted(ram_bytes), gap=16):
        n = sum(1 for a in ram_addrs if lo <= a <= hi)
        var = sum(1 for a in ram_addrs if lo <= a <= hi and len(recs[a].bytes) > 1)
        P("  %06X-%06X  %5d instructions%s" % (lo, hi, n, ("  (%d with more than one byte pattern)" % var) if var else ""))
        findings.append(("ram", lo, [lo], "to %06X, %d instructions, %d with varying bytes" % (hi, n, var)))
    P()

    # ---- registers -----------------------------------------------------------------------
    P("== register observations ==")
    multi = sum(1 for r in recs.values() if len(r.flags) > 1)
    P("instructions seen in more than one M/X/E state: %d" % multi)
    P("instructions seen with more than one D: %d (more than 16: %d)" % (
        sum(1 for r in recs.values() if len(r.d) > 1), sum(1 for r in recs.values() if r.d_more is not None)))
    P("instructions seen with more than one DB: %d" % sum(1 for r in recs.values() if len(r.db) > 1))
    P("stack pages used (high byte of S): %s" % ",".join("%02X" % p for p in cov.acc.sp_pages.tolist()))
    dvals = {}
    for r in recs.values():
        for v in r.d:
            dvals[v] = dvals.get(v, 0) + 1
    top = sorted(dvals.items(), key=lambda kv: -kv[1])[:16]
    P("most common D values (instructions): " + ", ".join("%04X:%d" % kv for kv in top))
    dbv = {}
    for r in recs.values():
        for v in r.db:
            dbv[v] = dbv.get(v, 0) + 1
    P("DB values (instructions): " + ", ".join("%02X:%d" % kv for kv in sorted(dbv.items(), key=lambda kv: -kv[1])))
    P()
    P("ROM bytes read through a memory operand: %d distinct (offset, reader) pairs" % cov.acc.romread.size)

    text = "\n".join(lines) + "\n"
    os.makedirs(out_dir, exist_ok=True)
    with open(os.path.join(out_dir, "report.txt"), "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    with open(os.path.join(out_dir, "findings.tsv"), "w", encoding="utf-8", newline="\n") as f:
        f.write("#kind\taddr\texecuted_as\tdetail\n")
        for kind_, a, as_, detail in findings:
            f.write("%s\t%06X\t%s\t%s\n" % (kind_, a, ",".join("%06X" % v for v in as_), detail))
    sys.stdout.write(text)
    return 0


def _fl(states):
    return ",".join(("M" if m else "m") + ("X" if x else "x") for m, x in states) or "-"


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
