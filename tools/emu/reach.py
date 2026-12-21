"""reach.py -- what the batches reached: maps, doors, events, failures (markdown for the findings document).

    python tools/emu/reach.py [-o build/emu/coverage/reach.md]

Reads every build/emu/batch/*/jobs.jsonl and results.jsonl. A map counts as reached when a
job saw the field idle in it (`idle_maps`; batches run before that field existed: the map
the job ended in, or any later map of its map list). Writes a markdown fragment that
`coverage.py report --findings DOC --reach FILE` puts into the findings document DOC.
"""
import glob
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))


def door_maps():
    r = open(os.path.join(ROOT, "baserom.sfc"), "rb").read()
    out = {}
    for n in range(1024):
        b = r[0x083000 + 4 * n:0x083000 + 4 * n + 4]
        out[n] = (b[0] | (b[1] << 8)) & 0x1FF
    return out


def ranges_text(vals):
    vals = sorted(vals)
    out, i = [], 0
    while i < len(vals):
        j = i
        while j + 1 < len(vals) and vals[j + 1] == vals[j] + 1:
            j += 1
        out.append("%03X" % vals[i] if i == j else "%03X-%03X" % (vals[i], vals[j]))
        i = j + 1
    return ", ".join(out)


def main(argv):
    out = os.path.join(ROOT, "build", "emu", "coverage", "reach.md")
    if "-o" in argv:
        out = argv[argv.index("-o") + 1]
    dm = door_maps()
    all_maps = set()
    rows = []
    doors_ok, doors_bad = set(), {}
    events_done, events_open = set(), set()
    failed = []
    for d in sorted(glob.glob(os.path.join(ROOT, "build", "emu", "batch", "*"))):
        name = os.path.basename(d)
        jp, rp = os.path.join(d, "jobs.jsonl"), os.path.join(d, "results.jsonl")
        if not os.path.exists(jp) or not os.path.exists(rp):
            continue
        jobs = {}
        for line in open(jp, encoding="utf-8"):
            if line.strip():
                j = json.loads(line)
                jobs[j["id"]] = j
        res = {}
        for line in open(rp, encoding="utf-8"):
            if line.strip():
                r = json.loads(line)
                res[r["id"]] = r
        fp = os.path.join(d, "failed.txt")
        fl = [l.rstrip("\n").split("\t") for l in open(fp, encoding="utf-8")] if os.path.exists(fp) else []
        failed.extend((name, f[0], f[1] if len(f) > 1 else "") for f in fl)
        maps = set()
        sets = {j.get("set", "legit") for j in jobs.values()}
        for jid, r in res.items():
            j = jobs.get(jid, {})
            if "idle_maps" in r:
                ms = {int(v, 16) for v in r["idle_maps"]}
            else:
                lst = [int(t.split(":")[1], 16) for t in r.get("maps", [])]
                ms = set(lst[1:]) | {int(r["end_map"], 16)}
                if lst and r.get("fired") is not None and len(lst) == 2 and int(r["end_map"], 16) == lst[1]:
                    ms.add(lst[1])
            maps |= ms
            act = j.get("action") or {}
            if "warp" in act:
                t = dm[act["warp"]]
                if t in ms:
                    doors_ok.add(act["warp"])
                else:
                    doors_bad[act["warp"]] = (t, r.get("end_map"))
            if "event" in act:
                if r.get("vm_end", 0) == 0:
                    events_done.add(act["event"])
                else:
                    events_open.add(act["event"])
        all_maps |= maps
        rows.append((name, ",".join(sorted(sets)), len(jobs), len(res), len(fl), len(maps)))
    for n in doors_ok:
        doors_bad.pop(n, None)
    L = ["## What the runs reached", "",
         "Batches (`build/emu/batch/NAME/`, see `docs/emulator-harness.md`): jobs, results, jobs dropped",
         "after killing their worker twice, distinct maps reached (field idle in the map).", "",
         "| Batch | Set | Jobs | Results | Failed | Maps |", "|---|---|---|---|---|---|"]
    for r in rows:
        L.append("| `%s` | %s | %d | %d | %d | %d |" % r)
    L.append("")
    targets = set(dm.values())
    L.append("Maps reached in all batches: %d; door target maps: %d, of them reached: %d." % (
        len(all_maps), len(targets), len(targets & all_maps)))
    miss = sorted(targets - all_maps)
    if miss:
        L.append("Door target maps never reached: %s." % ranges_text(miss))
    L.append("Door records whose target map was not reached by the warp to them: %d%s" % (
        len(doors_bad), (": " + ", ".join("%03X (map %03X, ended in %s)" % (n, t, e) for n, (t, e) in sorted(doors_bad.items())[:80])
                         + (" ..." if len(doors_bad) > 80 else "")) if doors_bad else "."))
    if events_done or events_open:
        L.append("Events run: %d returned to idle within their frames, %d still running at the end%s." % (
            len(events_done), len(events_open - events_done),
            (" (" + ranges_text(events_open - events_done) + ")") if events_open - events_done else ""))
    if failed:
        L.append("Failed jobs: " + "; ".join("%s %s (%s)" % f for f in failed) + ".")
    L.append("")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(L) + "\n")
    print("\n".join(L))


if __name__ == "__main__":
    main(sys.argv[1:])
