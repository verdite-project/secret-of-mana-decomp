"""goexplore.py -- coverage-driven exploration of the game with savestate branching.

    python tools/emu/goexplore.py --rom baserom.sfc --name ex1 --minutes 60 [--workers 3]
           [--root build/emu/runs/newgame/states/control.mss] [--resume] [--no-trace]
           [--seg-min 240] [--seg-max 720] [--seed 1]

Random button mashing from one savestate never gets far, so this keeps an archive of
savestates ("cells") and repeatedly: picks a cell, loads it, plays a few hundred frames of
seeded reactive random input (explore.profile_explore), and files every new cell reached.
Each worker process owns one emulator and one trace reducer; all execution is traced, so
the union of everything explored ends up in build/emu/coverage/NAME_rN_wK.cov.tsv (N =
run number, K = worker).

Cell key = (room, x // 32, y // 32):
    x, y   the hero's position, WRAM $7E:E002 / $7E:E004 (found empirically: the only
           16-bit pair that follows the pad, see docs/emulator-harness.md)
    room   the bytes of WRAM listed in tools/emu/room_addrs.txt: the map number $DC/$DD
           (empty list = everything is one room)
A cell's savestate is replaced when a trajectory with a higher score reaches it. Score =
novelty accumulated along the trajectory: ROM bytes newly executed (x1) or newly read as
data (x0.02) according to the emulator's code/data log, new cells (x0.5) and maps never
reached before (x15). Selection favours high score, few previous selections and recent
discovery.

The trace is reduced in memory and the coverage files are written when the run ends, so
end a run early by creating the file build/emu/explore/NAME/STOP (the workers finish their
segment and write everything); killing the processes loses that run's coverage. Long
explorations are better split: `--resume` continues the archive, and each run writes its
own coverage files (NAME_r1_wK, NAME_r2_wK, ...).

Everything is reproducible: build/emu/explore/NAME/ holds archive.json (all cells, their
parent cell and the segment that reached them), segs/*.json + *.inlog (pad log of every
segment, seed, parent state) and states/*.mss. A segment is replayed with
`run.py --load-state PARENT.mss --inputs SEG.inlog`.
"""
import argparse
import json
import math
import multiprocessing as mp
import os
import random
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.append(os.path.dirname(HERE))

POS_X, POS_Y = 0xE002, 0xE004
CELL = 32
MAX_NEW_CELLS_PER_SEG = 10
ROOM_BONUS = 15.0         # score for reaching a map number no trajectory has reached yet


def load_room_addrs():
    """WRAM offsets whose bytes identify the current map, from tools/emu/room_addrs.txt."""
    p = os.path.join(HERE, "room_addrs.txt")
    out = []
    if os.path.exists(p):
        with open(p, encoding="utf-8") as f:
            for line in f:
                t = line.split("#", 1)[0].split()
                out.extend(int(v, 16) for v in t)
    return out


def worker_main(wid, rom, name, trace, task_q, res_q, room_addrs, dump_teleports=0, cov_name=None):
    import numpy as np
    from snesdis.emu import explore
    from snesdis.emu import inputs as inp
    from snesdis.emu import mesen
    tracer = None
    try:
        if trace:
            from snesdis.emu import tracer as tracer_mod
            tracer = tracer_mod.Tracer(rom)
        base = os.path.join(ROOT, "build", "emu", "explore", name)
        m = mesen.Mesen(os.path.join(base, "home_w%d" % wid))
        m.load(rom)
        known_cdl = np.zeros(m.dll.GetMemorySize(mesen.MEM_PRGROM), dtype=np.uint8)
        union_cdl = np.zeros_like(known_cdl)
        ctx = type("Ctx", (), {})()
        ctx.m = m
        ctx.visits = {}
        ctx.pos = (0, 0)
        dump_budget = [dump_teleports]
        os.makedirs(os.path.join(base, "teleports"), exist_ok=True)

        def cell_of_pos(room, x, y):
            return (room, x // CELL, y // CELL)

        while True:
            task = task_q.get()
            if task[0] == "stop":
                break
            _, seg_id, state_path, seed, frames, known_cells = task
            known = set(known_cells)
            m.load_state(state_path)
            m.reset_cdl()
            if tracer:
                tracer.begin(m, int(m.cpu().EmulationMode))
            w = m.wram()
            room = tuple(w[a] for a in room_addrs)
            ctx.pos = (w[POS_X] | (w[POS_X + 1] << 8), w[POS_Y] | (w[POS_Y + 1] << 8))
            ctx.cell_of = lambda x, y: cell_of_pos(room_box[0], x, y)
            room_box = [room]
            gen = explore.profile_explore(random.Random(seed), ctx, {})
            log = ["............"]
            found = []            # (cell, frame, state path, teleported)
            seen_here = set()
            pending = []          # one-shot script ids to remove
            prev = [ctx.pos]
            teleports = []
            last_w = [None]
            dump_after = []

            def on_frame(m, frame):
                w = m.wram()
                x, y = w[POS_X] | (w[POS_X + 1] << 8), w[POS_Y] | (w[POS_Y + 1] << 8)
                rm = tuple(w[a] for a in room_addrs)
                if abs(x - prev[0][0]) > 40 or abs(y - prev[0][1]) > 40 or rm != room_box[0]:
                    teleports.append((frame, prev[0], (x, y)))
                    if dump_budget[0] > 0 and last_w[0] is not None:
                        dump_budget[0] -= 1
                        tag = os.path.join(base, "teleports", "seg%06d_f%04d" % (seg_id, frame))
                        with open(tag + "_before.bin", "wb") as f:
                            f.write(last_w[0])
                        dump_after.append((frame + 45, tag))
                while dump_after and dump_after[0][0] <= frame:
                    with open(dump_after.pop(0)[1] + "_after.bin", "wb") as f:
                        f.write(w)
                last_w[0] = w
                room_box[0] = rm
                prev[0] = (x, y)
                ctx.pos = (x, y)
                c = cell_of_pos(rm, x, y)
                ctx.visits[c] = ctx.visits.get(c, 0) + 1
                while pending and pending[0][1] <= frame:
                    m.remove_script(pending.pop(0)[0])
                if c not in known and c not in seen_here and len(found) < MAX_NEW_CELLS_PER_SEG and frame < frames - 2:
                    seen_here.add(c)
                    sp = os.path.join(base, "states", "s%06d_%02d.mss" % (seg_id, len(found)))
                    pending.append((m.request_savestate(sp), frame + 2))
                    found.append((c, frame, sp))
                mask = next(gen)
                m.set_input(inp.mask_to_names(mask))
                log.append(inp.mask_to_field(mask))

            m.run(on_frame, frames, timeout=300)
            for sid, _ in pending:
                m.remove_script(sid)
            if tracer:
                tracer.end(m)
            cdl = np.frombuffer(m.cdl(), dtype=np.uint8)
            new_idx = np.flatnonzero(cdl & ~known_cdl)
            new_val = cdl[new_idx]
            known_cdl |= cdl
            union_cdl |= cdl
            end_path = os.path.join(base, "states", "s%06d_end.mss" % seg_id)
            m.save_state(end_path)
            w = m.wram()
            end_pos = (w[POS_X] | (w[POS_X + 1] << 8), w[POS_Y] | (w[POS_Y + 1] << 8))
            end_cell = cell_of_pos(tuple(w[a] for a in room_addrs), *end_pos)
            segdir = os.path.join(base, "segs")
            with open(os.path.join(segdir, "seg%06d.inlog" % seg_id), "w", encoding="utf-8", newline="\n") as f:
                f.write("\n".join(log) + "\n")
            res_q.put(("seg", wid, seg_id, {
                "found": [(list(c[0]) + [c[1], c[2]], fr, sp) for c, fr, sp in found],
                "end_cell": list(end_cell[0]) + [end_cell[1], end_cell[2]], "end_state": end_path,
                "end_pos": end_pos, "new_idx": new_idx, "new_val": new_val,
                "wall": m.wall, "frames": frames, "teleports": teleports[:8]}))
        acc = tracer.finish() if tracer else None
        m.close()
        if acc is not None:
            from snesdis.emu import coverage
            cbase = os.path.join(coverage.COV_DIR, "%s_w%d" % (cov_name or name, wid))
            os.makedirs(coverage.COV_DIR, exist_ok=True)
            recs = acc.write_tsv(cbase + ".cov.tsv", header=["goexplore %s worker %d" % (name, wid), "rom %s" % os.path.basename(rom),
                                                             "rom_sha1 %s" % coverage.rom_sha1(rom)])
            acc.write_romread(cbase + ".romread.tsv")
            union_cdl.tofile(cbase + ".cdl")
            res_q.put(("done", wid, acc.rows, len(recs)))
        else:
            res_q.put(("done", wid, 0, 0))
    except BaseException as e:
        import traceback
        res_q.put(("error", wid, traceback.format_exc()))
        res_q.close()
        res_q.join_thread()       # deliver the message before this process is ended
        if tracer:
            tracer.abort()


def key_of(lst):
    """JSON-safe cell: [room bytes..., cx, cy] -> hashable."""
    return tuple(lst)


class Archive:
    def __init__(self, base):
        self.base = base
        self.cells = {}          # key -> dict(state, score, chosen, born, parent, seg, depth)
        self.room_order = {}     # map key -> order of first appearance
        self.iter = 0
        self.segs = 0
        self.runs = 0

    def save(self):
        data = {"iter": self.iter, "segs": self.segs, "runs": self.runs,
                "rooms": [list(r) for r, _ in sorted(self.room_order.items(), key=lambda t: t[1])],
                "cells": [dict(v, key=list(k)) for k, v in self.cells.items()]}
        tmp = os.path.join(self.base, "archive.json.tmp")
        with open(tmp, "w", encoding="utf-8") as f:
            json.dump(data, f)
        os.replace(tmp, os.path.join(self.base, "archive.json"))

    def load(self):
        with open(os.path.join(self.base, "archive.json"), encoding="utf-8") as f:
            data = json.load(f)
        self.iter, self.segs, self.runs = data["iter"], data["segs"], data.get("runs", 1)
        self.room_order = {tuple(r): i for i, r in enumerate(data.get("rooms", []))}
        for c in data["cells"]:
            k = key_of(c.pop("key"))
            self.cells[k] = c

    def choose(self, rng):
        """Pick the map first, then a cell in it.

        Maps: the later a map was first reached, the more often it is picked (x1.6 per
        map, so the newest few get most of the time: the way on is usually through them),
        less the more segments were already started in it. Cells within the map: high
        score, recently found, rarely picked."""
        by_room = {}
        for k in self.cells:
            by_room.setdefault(tuple(k[:-2]) if k != ("root",) else ("root",), []).append(k)
        rooms = list(by_room)
        for r in rooms:
            if r not in self.room_order:
                self.room_order[r] = len(self.room_order)
        newest = max(self.room_order[r] for r in rooms)
        rw = []
        for r in rooms:
            started = sum(self.cells[k]["chosen"] for k in by_room[r])
            rw.append(1.6 ** -min(newest - self.room_order[r], 14) / (1.0 + started / 40.0))
        room = rng.choices(rooms, weights=rw)[0]
        keys = by_room[room]
        top = max(self.cells[k]["score"] for k in keys) or 1.0
        w = []
        for k in keys:
            v = self.cells[k]
            s = v["score"] / top
            recent = 1.0 + 2.0 * math.exp(-(self.iter - v["born"]) / 150.0)
            w.append((0.05 + s ** 3) * recent / (1 + v["chosen"]) ** 0.8)
        k = rng.choices(keys, weights=w)[0]
        self.cells[k]["chosen"] += 1
        return k


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--rom", required=True)
    ap.add_argument("--name", default="ex")
    ap.add_argument("--root", default=os.path.join(ROOT, "build", "emu", "runs", "newgame", "states", "control.mss"))
    ap.add_argument("--minutes", type=float, default=10)
    ap.add_argument("--workers", type=int, default=3)
    ap.add_argument("--seg-min", type=int, default=240)
    ap.add_argument("--seg-max", type=int, default=720)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--resume", action="store_true")
    ap.add_argument("--no-trace", action="store_true")
    ap.add_argument("--dump-teleports", type=int, default=0, help="per worker: WRAM dumps around position jumps (for finding the map variables)")
    args = ap.parse_args(argv)
    if args.workers > 3:
        raise SystemExit("at most 3 emulator instances")
    import numpy as np
    rom = os.path.abspath(args.rom)
    base = os.path.join(ROOT, "build", "emu", "explore", args.name)
    for d in ("states", "segs"):
        os.makedirs(os.path.join(base, d), exist_ok=True)
    room_addrs = load_room_addrs()
    arch = Archive(base)
    rng = random.Random(args.seed)
    global_cdl = np.zeros(os.path.getsize(rom), dtype=np.uint8)
    if args.resume and os.path.exists(os.path.join(base, "archive.json")):
        arch.load()
        if os.path.exists(os.path.join(base, "cdl.bin")):
            global_cdl = np.fromfile(os.path.join(base, "cdl.bin"), dtype=np.uint8)
        rng.seed(args.seed + arch.segs)
    else:
        # the root cell's key is fixed up by the first segment that runs from it
        arch.cells[("root",)] = {"state": os.path.abspath(args.root), "score": 1.0, "chosen": 0, "born": 0,
                                 "parent": None, "seg": None, "depth": 0}
    if not args.resume:
        # novelty is measured against everything earlier runs already covered
        import glob
        for c in glob.glob(os.path.join(ROOT, "build", "emu", "coverage", "*.cdl")):
            b = np.fromfile(c, dtype=np.uint8)
            if b.size == global_cdl.size:
                global_cdl |= b
    arch.runs += 1
    cov_name = "%s_r%d" % (args.name, arch.runs)      # a resumed run must not overwrite the last one's coverage
    stop_file = os.path.join(base, "STOP")
    if os.path.exists(stop_file):
        os.remove(stop_file)
    ctx = mp.get_context("spawn")
    res_q = ctx.Queue()
    workers = []
    for i in range(args.workers):
        tq = ctx.Queue()
        p = ctx.Process(target=worker_main, args=(i, rom, args.name, not args.no_trace, tq, res_q, room_addrs, args.dump_teleports, cov_name))
        p.start()
        workers.append((p, tq))
    t0 = time.time()
    deadline = t0 + args.minutes * 60
    busy = {}
    alive = set(range(args.workers))
    logf = open(os.path.join(base, "log.txt"), "a", encoding="utf-8")

    def say(s):
        print(s, flush=True)
        logf.write(s + "\n")
        logf.flush()

    def dispatch(wid):
        k = arch.choose(rng)
        arch.segs += 1
        seg_id = arch.segs
        frames = rng.randint(args.seg_min, args.seg_max)
        seed = rng.getrandbits(32)
        v = arch.cells[k]
        busy[wid] = (seg_id, k, seed, frames)
        known = [c for c in arch.cells if c != ("root",)]
        workers[wid][1].put(("seg", seg_id, v["state"], seed, frames, known))

    for wid in list(alive):
        dispatch(wid)
    total_frames = 0
    rooms_seen = {tuple(k[:-2]) for k in arch.cells if k != ("root",)}
    last_say = t0
    code_total = data_total = 0
    stopping = False
    done = 0
    while alive:
        try:
            r = res_q.get(timeout=600)
        except Exception:
            say("no result for 600 s; giving up")
            break
        if r[0] == "error":
            say("worker %d failed:\n%s" % (r[1], r[2]))
            alive.discard(r[1])
            continue
        if r[0] == "done":
            say("worker %d: %d trace rows, %d addresses" % (r[1], r[2], r[3]))
            alive.discard(r[1])
            continue
        _, wid, seg_id, res = r
        seg_id2, pk, seed, frames = busy.pop(wid)
        parent = arch.cells[pk]
        arch.iter += 1
        total_frames += frames
        idx, val = res["new_idx"], res["new_val"]
        fresh = val & ~global_cdl[idx]
        new_code = int(((fresh & 1) != 0).sum())
        new_data = int(((fresh & 2) != 0).sum())
        global_cdl[idx] |= val
        code_total += new_code
        data_total += new_data
        gain = new_code + 0.02 * new_data
        rooms_here = {tuple(c[0][:-2]) for c in res["found"]} | {tuple(res["end_cell"][:-2])}
        fresh_rooms = rooms_here - rooms_seen
        if fresh_rooms:
            rooms_seen.update(fresh_rooms)
            gain += ROOM_BONUS * len(fresh_rooms)
            say("  new map %s (segment %d)" % (", ".join("".join("%02X" % b for b in reversed(r)) for r in sorted(fresh_rooms)), seg_id))
        n_new = 0
        for cell, fr, sp in res["found"]:
            k = key_of(cell)
            if k not in arch.cells and os.path.exists(sp):
                n_new += 1
                arch.cells[k] = {"state": sp, "score": parent["score"] + 0.5 * n_new, "chosen": 0, "born": arch.iter,
                                 "parent": list(pk), "seg": seg_id, "frame": fr, "depth": parent["depth"] + fr}
            elif os.path.exists(sp):
                os.remove(sp)
        end_k = key_of(res["end_cell"])
        end_score = parent["score"] + 0.5 * n_new + gain
        old = arch.cells.get(end_k)
        if old is None or end_score > old["score"] + 0.01:
            if old and old["state"] != os.path.abspath(args.root) and os.path.exists(old["state"]) and "_end" in old["state"]:
                pass                # other cells may descend from it; states are small, keep them
            arch.cells[end_k] = {"state": res["end_state"], "score": end_score, "chosen": old["chosen"] if old else 0,
                                 "born": arch.iter if (old is None or gain > 0) else old["born"],
                                 "parent": list(pk), "seg": seg_id, "frame": frames, "depth": parent["depth"] + frames}
        else:
            os.remove(res["end_state"])
        with open(os.path.join(base, "segs", "seg%06d.json" % seg_id), "w", encoding="utf-8") as f:
            json.dump({"seg": seg_id, "parent_cell": list(pk), "parent_state": parent["state"], "seed": seed,
                       "frames": frames, "new_code": new_code, "new_data": new_data, "new_cells": n_new,
                       "end_cell": res["end_cell"], "end_pos": res["end_pos"], "teleports": res["teleports"]}, f)
        if new_code or n_new or res["teleports"]:
            say("seg %5d w%d from %s: +%d code +%d data +%d cells end %s score %.1f%s" % (
                seg_id, wid, pk, new_code, new_data, n_new, res["end_pos"], end_score,
                (" TELEPORT %s" % res["teleports"][:2]) if res["teleports"] else ""))
        now = time.time()
        if now - last_say > 60:
            last_say = now
            say("[%5.1f min] segs %d frames %d (%.0f fps total) cells %d code bytes %d data bytes %d" % (
                (now - t0) / 60, arch.iter, total_frames, total_frames / (now - t0), len(arch.cells),
                int((global_cdl & 1).astype(bool).sum()), int((global_cdl & 2).astype(bool).sum())))
            arch.save()
            global_cdl.tofile(os.path.join(base, "cdl.bin"))
        if now < deadline and not stopping and not os.path.exists(stop_file):
            dispatch(wid)
        else:
            stopping = True
            workers[wid][1].put(("stop",))
    arch.save()
    global_cdl.tofile(os.path.join(base, "cdl.bin"))
    say("finished: %d segments, %d frames, %d cells, %.1f min" % (arch.iter, total_frames, len(arch.cells), (time.time() - t0) / 60))
    for p, _ in workers:
        p.join(60)
        if p.is_alive():
            p.terminate()         # our own child
    return 0


if __name__ == "__main__":
    sys.exit(main())
