"""mkjobs.py -- write a batch's jobs.jsonl (see batch.py / jobs.py).

    python tools/emu/mkjobs.py doors  NAME --state S.mss [--doors 0-3FF] [--frames 900] [--seed 1] [--set legit]
    python tools/emu/mkjobs.py events NAME --state S.mss [--events 0-7FF] [--frames 900] ...
    python tools/emu/mkjobs.py spots  NAME --state S.mss [--frames 600]    ($C00-$CFF and $D00-$D2F)

Common options: --pokes FILE (JSON list of [addr, hexbytes], applied to every job; makes the
batch `forced` unless --set is given), --profile blind|explore|none, --input-after N,
--repeat K (K seeds per target).

doors: one job per door record (C8:3000, 1,024 records): warp to it, then random play.
events: one job per event script id.
"""
import argparse
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)


def rng_list(text, top):
    out = []
    for part in text.split(","):
        if "-" in part:
            a, b = part.split("-")
            out.extend(range(int(a, 16), int(b, 16) + 1))
        else:
            out.append(int(part, 16))
    return [v for v in out if v <= top]


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("kind", choices=("doors", "events", "spots", "play"))
    ap.add_argument("name")
    ap.add_argument("--state", required=True, action="append", help="may be repeated: jobs cycle through the states")
    ap.add_argument("--doors", default="0-3FF")
    ap.add_argument("--events", default="0-7FF")
    ap.add_argument("--frames", type=int, default=900)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--repeat", type=int, default=1)
    ap.add_argument("--profile", default="blind")
    ap.add_argument("--input-after", type=int, default=0)
    ap.add_argument("--pokes")
    ap.add_argument("--set")
    ap.add_argument("--append", action="store_true")
    args = ap.parse_args(argv)
    pokes = []
    if args.pokes:
        with open(args.pokes, encoding="utf-8") as f:
            pokes = json.load(f)
    states = [os.path.relpath(os.path.abspath(s), ROOT).replace("\\", "/") for s in args.state]
    forced_state = False
    for s in args.state:                  # a state built with pokes (mkstate.py sidecar) is forced
        side = os.path.splitext(os.path.abspath(s))[0] + ".json"
        if os.path.exists(side):
            try:
                forced_state |= json.load(open(side, encoding="utf-8")).get("set") == "forced"
            except ValueError:
                pass
    jset = args.set or ("forced" if (pokes or forced_state) else "legit")
    targets = []
    if args.kind == "doors":
        targets = [("door_%03X" % n, {"warp": n}) for n in rng_list(args.doors, 0x3FF)]
    elif args.kind == "events":
        targets = [("ev_%03X" % n, {"event": n}) for n in rng_list(args.events, 0x7FF)]
    elif args.kind == "spots":
        targets = [("spot_%03X" % t, {"trigger": t}) for t in list(range(0xC00, 0xD00)) + list(range(0xD00, 0xD30))]
    elif args.kind == "play":
        targets = [("play", None)]
    base = os.path.join(ROOT, "build", "emu", "batch", args.name)
    os.makedirs(base, exist_ok=True)
    n = 0
    with open(os.path.join(base, "jobs.jsonl"), "a" if args.append else "w", encoding="utf-8", newline="\n") as f:
        for i, (tid, action) in enumerate(targets):
            for r in range(args.repeat):
                st = states[(i + r) % len(states)]
                job = {"id": "%s_%s_s%d" % (args.name, tid, args.seed + r), "state": st, "pokes": pokes, "action": action,
                       "frames": args.frames, "seed": (args.seed + r) * 100003 + i, "profile": args.profile,
                       "input_after": args.input_after, "set": jset}
                f.write(json.dumps(job) + "\n")
                n += 1
    print("%s: %d jobs (%s) -> %s" % (args.name, n, jset, os.path.join(base, "jobs.jsonl")))


if __name__ == "__main__":
    main()
