"""flood.py -- map where the hero can walk by trying it, and plan routes over the result.

    python tools/emu/flood.py --rom baserom.sfc --state START.mss --name NAME
           [--box X0,Y0,X1,Y1] [--max-nodes 4000] [--step 6]
    python tools/emu/flood.py --name NAME --show
    python tools/emu/flood.py --name NAME --route X,Y [--out FILE.inp]

Breadth-first search over hero positions, entirely by emulation: from every reached node
(position quantised to --q pixels) each pad direction is held for --step frames, followed
by one frame with nothing pressed, from that node's savestate, and a new position becomes
a new node with its own savestate.

The game's collision is pixel-exact and the hero does not slide round corners, so narrow
openings are missed by the coarse default (--q 8 --step 6: fast, good for open ground).
`--q 2 --step 2 --dirs 4` visits every position of the hero's 2-pixel lattice (a move of
2 frames advances 2 pixels; the first frame of a new press only starts the walk).
No knowledge of the game's collision data is used, so the result is ground truth for the
state the map was in (doors, events and moving objects included).

The search tree gives, for every reachable position, a pad sequence that walks there from
START.mss; --route prints it as input-script lines (`hold DIR N`), so reaching a far place
deterministically is "flood, pick the spot, paste the route".

Outputs in build/emu/flood/NAME/: nodes.json (position -> parent, direction, state file),
states/*.mss, map.txt (ASCII picture, one character per 8x8 pixels).

Hero position = WRAM $7E:E002 (X) / $7E:E004 (Y), found empirically (see
docs/emulator-harness.md). A node whose position jumps by more than 64 pixels in one step
(a map change) is recorded as an exit and not expanded.
"""
import argparse
import json
import os
import sys
import time
from collections import deque

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.append(os.path.dirname(HERE))

POS_X, POS_Y = 0xE002, 0xE004
DIRS8 = ["Up", "Down", "Left", "Right", "Up+Left", "Up+Right", "Down+Left", "Down+Right"]
DIRS4 = DIRS8[:4]


def base_dir(name):
    return os.path.join(ROOT, "build", "emu", "flood", name)


def flood(args):
    from snesdis.emu import mesen
    base = base_dir(args.name)
    os.makedirs(os.path.join(base, "states"), exist_ok=True)
    box = [int(v) for v in args.box.split(",")] if args.box else None
    Q = args.q
    DIRS = DIRS4 if args.dirs == 4 else DIRS8
    m = mesen.Mesen(os.path.join(base, "home"))
    m.load(os.path.abspath(args.rom), state=args.state)

    def pos():
        w = m.wram()
        return (w[POS_X] | (w[POS_X + 1] << 8), w[POS_Y] | (w[POS_Y + 1] << 8))

    def step(direction):
        btn = direction.split("+")
        n = args.step

        def cb(m, f):
            m.set_input(btn if f < n else [])
        m.set_input(btn)
        m.run(cb, n + 1, poll=0.0005)
        return pos()

    p0 = pos()
    k0 = (p0[0] // Q, p0[1] // Q)
    nodes = {k0: {"pos": p0, "parent": None, "dir": None, "state": os.path.abspath(args.state), "depth": 0}}
    exits = []
    queue = deque([k0])
    t0 = time.time()
    probes = 0
    last_say = t0
    while queue and len(nodes) < args.max_nodes:
        k = queue.popleft()
        nd = nodes[k]
        for d in DIRS:
            m.load_state(nd["state"])
            p = step(d)
            probes += 1
            if abs(p[0] - nd["pos"][0]) > 64 or abs(p[1] - nd["pos"][1]) > 64:
                exits.append({"from": list(k), "dir": d, "to": p})
                continue
            k2 = (p[0] // Q, p[1] // Q)
            if k2 in nodes:
                continue
            if box and not (box[0] <= p[0] <= box[2] and box[1] <= p[1] <= box[3]):
                continue
            sp = os.path.join(base, "states", "n%04d_%04d.mss" % k2)
            m.save_state(sp)
            nodes[k2] = {"pos": p, "parent": list(k), "dir": d, "state": sp, "depth": nd["depth"] + 1}
            queue.append(k2)
        if not args.keep_states and nd["parent"] is not None:
            os.remove(nd["state"])        # expanded; routes are replayed from the start state
            nd["state"] = None
        if time.time() - last_say > 20:
            last_say = time.time()
            print("  %d nodes, %d probes, queue %d, %.0f s" % (len(nodes), probes, len(queue), time.time() - t0), flush=True)
    m.close()
    with open(os.path.join(base, "nodes.json"), "w", encoding="utf-8") as f:
        json.dump({"step": args.step, "q": Q, "start": os.path.abspath(args.state), "exits": exits,
                   "complete": not queue,
                   "nodes": [dict(v, key=list(k)) for k, v in nodes.items()]}, f)
    txt = picture(nodes, Q)
    with open(os.path.join(base, "map.txt"), "w", encoding="utf-8") as f:
        f.write(txt)
    print(txt)
    print("%d nodes, %d probes, %.0f s, %s; %d exits" % (
        len(nodes), probes, time.time() - t0, "complete" if not queue else "stopped at --max-nodes", len(exits)))


def picture(nodes, Q):
    xs = [k[0] for k in nodes]
    ys = [k[1] for k in nodes]
    x0, x1, y0, y1 = min(xs), max(xs), min(ys), max(ys)
    out = ["x %d..%d  y %d..%d  (one character = %d pixels; S = start)" % (x0 * Q, x1 * Q + Q - 1, y0 * Q, y1 * Q + Q - 1, Q)]
    for y in range(y0, y1 + 1):
        row = ""
        for x in range(x0, x1 + 1):
            nd = nodes.get((x, y))
            row += " " if nd is None else ("S" if nd["parent"] is None else "#")
        out.append("%5d %s" % (y * Q, row.rstrip()))
    return "\n".join(out) + "\n"


def load_nodes(name):
    with open(os.path.join(base_dir(name), "nodes.json"), encoding="utf-8") as f:
        data = json.load(f)
    return data, {tuple(n["key"]): n for n in data["nodes"]}


def route(name, x, y):
    """Input-script lines walking from the flood's start state to the node nearest (x, y)."""
    data, nodes = load_nodes(name)
    k = min(nodes, key=lambda k: (nodes[k]["pos"][0] - x) ** 2 + (nodes[k]["pos"][1] - y) ** 2)
    steps = []
    while nodes[k]["parent"] is not None:
        steps.append(nodes[k]["dir"])
        k = tuple(nodes[k]["parent"])
    steps.reverse()
    # every step was probed as: hold DIR `step` frames, then one neutral frame
    lines = ["hold %s %d\nwait 1" % (d, data["step"]) for d in steps]
    return lines, nodes[min(nodes, key=lambda k: (nodes[k]["pos"][0] - x) ** 2 + (nodes[k]["pos"][1] - y) ** 2)]


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--rom")
    ap.add_argument("--state")
    ap.add_argument("--name", required=True)
    ap.add_argument("--box", help="X0,Y0,X1,Y1 pixel limits of the search")
    ap.add_argument("--max-nodes", type=int, default=4000)
    ap.add_argument("--step", type=int, default=6, help="frames per move; a move must cross a whole 8-pixel cell (6 frames walk 10 pixels)")
    ap.add_argument("--q", type=int, default=8, help="position quantum in pixels (2 = exact: the hero moves on a 2-pixel lattice)")
    ap.add_argument("--dirs", type=int, default=8, choices=(4, 8))
    ap.add_argument("--keep-states", action="store_true", help="keep every node's savestate (default: only unexpanded ones)")
    ap.add_argument("--show", action="store_true")
    ap.add_argument("--route", help="X,Y: print the pad sequence to the reachable node nearest that position")
    ap.add_argument("--out")
    args = ap.parse_args(argv)
    if args.show:
        data, nodes = load_nodes(args.name)
        print(picture(nodes, data.get("q", 8)))
        return 0
    if args.route:
        x, y = [int(v) for v in args.route.split(",")]
        lines, nd = route(args.name, x, y)
        text = "# route to %s (asked %d,%d), %d moves, from %s\n" % (tuple(nd["pos"]), x, y, len(lines), load_nodes(args.name)[0]["start"])
        text += "\n".join(lines) + "\n"
        if args.out:
            with open(args.out, "w", encoding="utf-8", newline="\n") as f:
                f.write(text)
            print("wrote", args.out, "->", tuple(nd["pos"]))
        else:
            print(text)
        return 0
    if not (args.rom and args.state):
        ap.error("--rom and --state are needed to flood")
    flood(args)
    return 0


if __name__ == "__main__":
    sys.exit(main())
