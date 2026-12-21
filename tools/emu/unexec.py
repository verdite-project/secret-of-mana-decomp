"""unexec.py -- database routines by executed / never-executed code bytes (from the merged coverage).

    python tools/emu/unexec.py [--module M,...] [--tier 2,3] [--min 1] [--top 60] [--legit]
                               [--ranges]      (tier-2/3 code ranges never executed, one per line)

Reads the merged coverage (SOM_COV_MERGED_DIR or build/emu/coverage; legit + forced unless
--legit) and the database code map (via dbreport.Static). A "routine" is the code from one
routine/entry label to the next label or the end of its code range.
"""
import argparse
import bisect
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "dis"))


def main(argv=None):
    import numpy as np
    import coverage
    import dbreport
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--module", default="")
    ap.add_argument("--tier", default="1,2,3")
    ap.add_argument("--min", type=int, default=1)
    ap.add_argument("--top", type=int, default=60)
    ap.add_argument("--legit", action="store_true")
    ap.add_argument("--ranges", action="store_true")
    args = ap.parse_args(argv)
    S = dbreport.Static()
    paths = [coverage.MERGED] + ([] if args.legit else [coverage.MERGED_FORCED])
    ex = dbreport.executed_map(coverage.load(*[p for p in paths if os.path.exists(p)]))
    mods = set(m for m in args.module.split(",") if m)
    tiers = set(int(t) for t in args.tier.split(","))
    def kind(a):
        lab = S.labels.get(a)
        lab = lab[0] if isinstance(lab, list) and lab else lab
        return getattr(lab, "kind", "")
    labs = sorted((a & 0x1FFFFF, a) for a in S.labels
                  if (a >> 16) not in (0x7E, 0x7F) and a >= 0xC00000 and kind(a) in ("routine", "entry"))
    lab_offs = [o for o, _ in labs]
    rows = []
    for lo, hi, m, x, t, mod in S.ranges:
        if mods and mod not in mods or t not in tiers:
            continue
        if args.ranges:
            n = int((ex[lo:hi] != 0).sum())
            if n == 0:
                j = bisect.bisect_right(lab_offs, lo) - 1
                own = S.label_at(0xC00000 | lo) or ((S.label_at(labs[j][1]) + "+") if j >= 0 else "")
                print("%02X:%04X-%02X:%04X t%d %-11s %5d %s" % (0xC0 | lo >> 16, lo & 0xFFFF, 0xC0 | (hi - 1) >> 16,
                                                           (hi - 1) & 0xFFFF, t, mod, hi - lo, own))
            continue
        # split at labels
        i = bisect.bisect_left(lab_offs, lo)
        cuts = [lo] + [o for o in lab_offs[i:bisect.bisect_left(lab_offs, hi)] if o > lo] + [hi]
        for a, b in zip(cuts, cuts[1:]):
            n = b - a
            e = int((ex[a:b] != 0).sum())
            name = S.label_at(0xC00000 | a)
            if not name:
                j = bisect.bisect_right(lab_offs, a) - 1
                name = (S.label_at(labs[j][1]) + "+") if j >= 0 else "?"
            rows.append((n - e, n, e, a, t, mod, name))
    if args.ranges:
        return
    rows.sort(reverse=True)
    tot = sum(r[1] for r in rows)
    une = sum(r[0] for r in rows)
    print("%d code bytes, %d never executed (%.1f%%)" % (tot, une, 100.0 * une / max(tot, 1)))
    for un, n, e, a, t, mod, name in rows[:args.top]:
        if un < args.min:
            break
        print("%02X:%04X %5d/%5d t%d %-11s %s" % (0xC0 | a >> 16, a & 0xFFFF, un, n, t, mod, name))


if __name__ == "__main__":
    main()
