#!/usr/bin/env python3
"""Labels in movable files that nothing in the database references.

A shifted or modified build moves code and data and rewrites every reference the database knows.
A label that no reference points into is either dead, or reached through an address the database
does not hold (a raw number, a computed base + index, or a reader that runs off the end of the
label before it): then it is a relocation gap. This lists every such label.

    python tools/unrefcheck.py                      # the table, with emulator evidence if present
    python tools/unrefcheck.py --summary            # counts only
    python tools/unrefcheck.py --romread FILE ...   # other ROM-read logs (default: the merged ones)

What counts as a reference to label L (span = L up to the next global label or the end of its
file): an operand, jump-table entry, typed pointer table, pointer field (data.auto.txt, seeds, codec
feeds) or operand override (operands.txt / operands.auto.txt) whose target lies in the span, from a
site outside the span. Not checked: cheap locals (@name), labels in `fixed` files (they cannot move),
code labels entered by falling through from the instruction before them (they move with that code),
labels inside a `unit` that has a reference elsewhere (the unit moves as one piece), and interior
labels of a codec range or typed definition whose range is referenced (nothing can be inserted inside
a range; the codec keeps its own layout). Those are counted in the summary.

Evidence columns (from build/emu/coverage, if present): rd = instructions that read the span as data
(merged.romread.tsv legit / merged_forced.romread.tsv forced: `L` / `F`), cdl = bytes of the span the
emulator's own log marks as data (this includes DMA reads, which the trace cannot see) / as code.
"""
import argparse
import bisect
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools", "dis"))
sys.path.insert(0, os.path.join(ROOT, "tools"))

COV = os.path.join(ROOT, "build", "emu", "coverage")


def load_program():
    import db as dbmod
    import trace as tracemod
    import analysis
    os.chdir(ROOT)
    d = dbmod.DB()
    img = tracemod.load_image(d)
    return analysis.Program(img, d)


def rom_off(a24):
    return ((a24 >> 16) & 0x3F) << 16 | (a24 & 0xFFFF)


def load_romread(paths, size):
    """-> {pc: [(lo, hi)]} and a per-byte reader count is not kept; spans are queried with readers()."""
    reads = []                     # (lo off, hi off inclusive, pc text, set tag)
    for path, tag in paths:
        if not os.path.exists(path):
            continue
        with open(path) as f:
            for line in f:
                if line.startswith("#"):
                    continue
                pc, _w, rs = line.rstrip("\n").split("\t")
                for r in rs.split(","):
                    a, _, b = r.partition("-")
                    reads.append((rom_off(int(a, 16)), rom_off(int(b, 16)), pc, tag))
    reads.sort()
    return reads


def readers(reads, starts, o, e):
    out = {}
    i = bisect.bisect_left(starts, o)
    # ranges starting before o may still reach into [o, e): scan back over a bounded window
    j = i
    while j > 0 and starts[j - 1] > o - 0x10000:
        j -= 1
    for k in range(j, len(reads)):
        lo, hi, pc, tag = reads[k]
        if lo >= e:
            break
        if hi >= o:
            out.setdefault(pc, set()).add(tag)
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[1])
    ap.add_argument("--summary", action="store_true")
    ap.add_argument("--romread", nargs="*", default=None)
    ap.add_argument("--all", action="store_true", help="also list the excluded labels, with the reason")
    args = ap.parse_args()

    p = load_program()
    from c816 import fa, canon
    ROMSIZE = 0x200000
    refs = {}
    for t, lst in p.refs.items():
        refs.setdefault(t, []).extend(s for (s, _k) in lst)
    for t, sites in p.override_refs().items():
        refs.setdefault(t, []).extend(sites)
    tgts = sorted(refs)

    ranges = sorted([(d.args["_off"], d.args["_end"], "typed") for d in p.datadefs] +
                    [(o, e, "codec") for (o, e, _a) in p.assets] +
                    [(o, o + (tb.end - tb.start), "table") for o, tb in p.table_at.items()])
    rstarts = [r[0] for r in ranges]

    def range_of(o):
        i = bisect.bisect_right(rstarts, o) - 1
        if i >= 0 and ranges[i][0] <= o < ranges[i][1]:
            return ranges[i]
        return None

    units = []
    from c816 import to_off
    for (us, ue, _f, _l) in p.db.units:
        uo = to_off(us)
        if uo is not None:
            units.append((uo, uo + (ue - us)))

    def external_ref(o, e, lo=None, hi=None):
        """A reference into [o, e) from a site outside [lo, hi) (default the same span)."""
        lo = o if lo is None else lo
        hi = e if hi is None else hi
        i = bisect.bisect_left(tgts, o)
        while i < len(tgts) and tgts[i] < e:
            for s in refs[tgts[i]]:
                if not (lo <= s < hi):
                    return True
            i += 1
        return False

    glob = sorted(o for o, lb in p.labels.items() if not lb.cheap)
    reads = []
    cdl = None
    paths = [(x, "?") for x in args.romread] if args.romread is not None else [
        (os.path.join(COV, "merged.romread.tsv"), "L"), (os.path.join(COV, "merged_forced.romread.tsv"), "F")]
    reads = load_romread(paths, ROMSIZE)
    rds = [r[0] for r in reads]
    cdl_l = cdl_f = None
    if os.path.exists(os.path.join(COV, "merged.cdl")):
        cdl_l = open(os.path.join(COV, "merged.cdl"), "rb").read()
    if os.path.exists(os.path.join(COV, "merged_forced.cdl")):
        cdl_f = open(os.path.join(COV, "merged_forced.cdl"), "rb").read()

    counts = {}
    rows = []
    for k, o in enumerate(glob):
        if o >= ROMSIZE:
            continue                                   # boot program image: checked through its own build
        reg = p.region_of(o)
        if reg is None:
            continue
        e = min(glob[k + 1] if k + 1 < len(glob) else reg.offend, reg.offend)
        lb = p.labels[o]
        why = None
        if getattr(reg, "fixed", False):
            why = "fixed file"
        elif external_ref(o, e):
            why = "referenced"
        elif p.kind[o] == 1 and p.falls_into(o):
            why = "code entered by fall-through"
        else:
            u = next(((a, b) for (a, b) in units if a <= o < b), None)
            r = range_of(o)
            if u is not None and external_ref(u[0], u[1]):
                why = "inside a referenced unit"
            elif r is not None and r[0] != o and external_ref(r[0], r[1]):
                why = "interior of a referenced %s range" % r[2]
        counts[why or "UNREFERENCED"] = counts.get(why or "UNREFERENCED", 0) + 1
        if why and not args.all:
            continue
        rd = readers(reads, rds, o, e) if reads else {}
        dl = sum(1 for i in range(o, e) if (cdl_l and cdl_l[i] & 2) or (cdl_f and cdl_f[i] & 2)) if cdl_l else -1
        cl = sum(1 for i in range(o, e) if (cdl_l and cdl_l[i] & 1) or (cdl_f and cdl_f[i] & 1)) if cdl_l else -1
        r = range_of(o)
        what = "code" if p.kind[o] == 1 else (r[2] if r else "raw")
        rdtext = ",".join("%s%s" % (pc, "".join(sorted(t))) for pc, t in sorted(rd.items())[:4])
        if len(rd) > 4:
            rdtext += ",+%d" % (len(rd) - 4)
        rows.append((fa(canon(o)), e - o, lb.name, what, reg.path, dl, cl, rdtext or "-", why or ""))
    # Pieces a data-padded shifted build can separate (`--shift data=N` inserts in front of every jump
    # table, typed definition and codec range that follows data): such a piece needs a reference of
    # its own even when it has no label (a typed definition that continues the one before it).
    pts = sorted(set(o for (o, _e, _k) in ranges if o < ROMSIZE and p.region_of(o) is not None
                     and not getattr(p.region_of(o), "fixed", False)
                     and (p.kind[o - 1] == 0 or o == p.region_of(o).off)))
    prow = []
    for k, o in enumerate(pts):
        reg = p.region_of(o)
        e = min(pts[k + 1] if k + 1 < len(pts) else reg.offend, reg.offend)
        nxt = bisect.bisect_right(glob, o)
        if nxt < len(glob) and glob[nxt] < e:
            e = glob[nxt]                       # up to the next label: the label rows cover the rest
        if o in p.labels and not p.labels[o].cheap:
            continue                            # listed (or excluded) above
        if any(a < o < b for (a, b) in units):
            continue                            # nothing is inserted inside a unit
        if external_ref(o, e):
            continue
        r = range_of(o)
        prow.append((fa(canon(o)), e - o, r[2] if r else "?", reg.path))
    counts["unlabelled insertion point, unreferenced"] = len(prow)
    if not args.summary:
        print("%-8s %6s %-42s %-6s %-30s %6s %6s  %s" % ("label", "size", "name", "kind", "file", "cdl-d", "cdl-c", "rd"))
        for row in rows:
            print("%-8s %6d %-42s %-6s %-30s %6d %6d  %s%s" % (row[:8] + ((" [" + row[8] + "]") if row[8] else "",)))
        if prow:
            print("# unlabelled pieces that a data-padded build can move apart from the data before them:")
            for row in prow:
                print("%-8s %6d %-42s %-6s %-30s" % (row[0], row[1], "-", row[2], row[3]))
    for k2 in sorted(counts):
        print("# %-40s %5d" % (k2, counts[k2]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
