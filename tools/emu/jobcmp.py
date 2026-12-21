"""jobcmp.py -- run jobs.py jobs on the original ROM and on moved ROMs, compare them frame by frame.

    python tools/emu/jobcmp.py run LIST OUT --states DIR --b NAME=ROM [--b NAME=ROM ...]
                              [--a ROM] [--workers 3] [--ids ID,ID...|@FILE] [--keep-frames] [--no-warm]
    python tools/emu/jobcmp.py summary OUT [--list LIST] [--b NAME] [--expect FILE]
    python tools/emu/jobcmp.py cdl OUT FILE

`run` plays every job of LIST (one JSON job per line, the form jobs.py reads) on ROM A
(default baserom.sfc, named `base`) and then on each ROM B, in one emulator per worker, and
compares per frame:

    video   every pixel of the frame                (lua/framehash.lua)
    apu     running hash of the writes to $2140-$2143 and the write count
    spc     the sound CPU's RAM and DSP registers at the frame end
    map     the map number (7E:00DC, 9 bits)
    ppu     VRAM, CGRAM and OAM at the frame end
    spcio   every value the sound CPU reads from its ports, in blocks of 1,024 reads (lua/spcio.lua)

A save state cannot be carried from one ROM to another (it holds return addresses and stored
pointers), so each ROM has its own: a job's "state" is looked up by its file name in
DIR/<rom name>/ (DIR/base/ for ROM A), which `mkstate.py --rom ROM --states DIR/<name>` makes
by the same steps on every ROM. The field NMI trampoline a job waits for is taken from the
shift map beside each ROM (jobs.use_rom). A job with "port2" ("pad" or "multitap") runs in a
worker whose emulator has that in controller port 2; the others run with port 2 empty.

Everything goes to OUT:

    results_<port2>_<i>.jsonl   one line per job: the result of A (jobs.py) and, per ROM B, for
                                each channel [frames that differ, first such frame] (spcio:
                                [0, blocks] when identical, else [1, frame hint, block index])
    base/, <name>/              for a job that differs on some ROM (all jobs with --keep-frames):
                                ID.npy (frames x 11: video, apu, apu count, spc, map, ppu, CPU
                                cycles, SPC cycles, K:PC, SPC RAM, DSP registers) and ID.spcio.txt
    cdl_base_<port2>_<i>.bin    the emulator's code/data log of ROM A over the jobs, OR-ed

Runs are resumable (jobs with a result in a results file are skipped; a job that raised a
Python error is recorded as {"id", "error"} and run again by the next run); OUT/STOP ends them
after the current job. A worker process that ends with a non-zero exit status (the emulator core
can die with an access violation, docs/emulator-harness.md) is started again for the same part,
which resumes from its results file, up to --respawns times per part (default 10); `run` exits 1
and names the jobs left without a result when a part gives up. Workers enable faulthandler, so a
crash leaves its Python stack in OUT/log_<port2>_<i>.txt. Each worker runs one 300-frame warm-up of its first job on every ROM before
the first job it records. At most --workers emulator processes run at once (each is one
process with one emulator; no window, no sound).

`summary` prints one line per job and ROM B: `identical` or the differing channels, and the
totals. With --expect FILE it also compares every result with an expected-results file
(joblists/*.tsv: `id frames video apu spc map ppu spcio`, tab-separated; each channel `=` or
COUNT@FIRST frame, spcio `=` or BLOCK@FRAME; frames `A/B` when the two runs ended at different
frames) and exits 1 if any job that ran does not give its expected row. With more than one
ROM B in OUT, --expect needs --b NAME. `summary` also exits 1 when a job's last record is an
error (a rerun of `run` retries it).

`cdl` ORs OUT/cdl_base_*.bin (ROM A's code/data log over the jobs, one file per worker) into FILE:
for the 892-job selection that is the coverage tools/dis/unreadfill.py writes
db/unread_fill.txt from.
"""
import argparse
import ctypes as C
import faulthandler
import hashlib
import json
import os
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

CHANNELS = (("video", (0,)), ("apu", (1, 2)), ("spc", (3,)), ("map", (4,)), ("ppu", (5,)))


class _SpcState(C.Structure):
    _fields_ = [("Cycle", C.c_uint64), ("PC", C.c_uint16), ("rest", C.c_uint8 * 512)]


def _h(*chunks):
    x = hashlib.blake2b(digest_size=8)
    for c in chunks:
        x.update(c)
    return int.from_bytes(x.digest(), "little")


def _lua(name):
    with open(os.path.join(HERE, "lua", name), encoding="utf-8") as f:
        return f.read()


class Runner:
    def __init__(self, m, roms, states):
        self.m = m
        self.roms = roms                    # name -> ROM path, A first
        self.states = states
        self.spcio = {}
        self.spc = _SpcState()

    def state_for(self, name, path):
        p = os.path.join(self.states, name, os.path.basename(path))
        if not os.path.exists(p):
            raise RuntimeError("no state %s for ROM %s (mkstate.py --rom ROM --states %s)"
                               % (os.path.basename(path), name, os.path.join(self.states, name)))
        return p

    def run_one(self, name, job, cdl_acc=None):
        import numpy as np
        import jobs
        import mesen
        m = self.m
        rom = self.roms[name]
        jobs.use_rom(rom)
        job = dict(job)
        sram = job.get("sram")
        if not sram and job.get("state"):
            job["state"] = self.state_for(name, job["state"])
        m.load(rom, sram=jobs.rpath(sram) if sram else None)
        if cdl_acc is not None:
            m.reset_cdl()
        lua_out = os.path.join(m.home, "lua_frames.txt").replace("\\", "/")
        if os.path.exists(lua_out):
            os.remove(lua_out)
        sid = m.load_script("framehash", "OUT_PATH = %r\nVIDEO = true\nAPU = true\n" % lua_out + _lua("framehash.lua"))
        sio_out = os.path.join(m.home, "spcio_%s.txt" % name).replace("\\", "/")
        sio = m.load_script("spcio", "OUT_PATH = %r\n" % sio_out + _lua("spcio.lua"))
        rows = []

        def extra(m_, f, w):
            m_.dll.GetCpuState(C.byref(self.spc), mesen.CPU_SPC)
            c = m_.cpu()
            spcram, dsp = m_.mem(mesen.MEM_SPCRAM), m_.mem(mesen.MEM_DSPREG)
            rows.append((_h(spcram, dsp), w[0xDC] | ((w[0xDD] & 1) << 8),
                         _h(m_.mem(mesen.MEM_VRAM), m_.mem(mesen.MEM_CGRAM), m_.mem(mesen.MEM_OAM)),
                         c.CycleCount, self.spc.Cycle, c.K << 16 | c.PC, _h(spcram), _h(dsp)))
        powered = bool(sram or not job.get("state"))
        if powered:                         # loaded above with the Lua scripts in place
            m.load = lambda *a, **k: None
        m.set_input([])                     # the previous run's pad override would be the first frame's input
        try:
            res = jobs.run_job(m, job, on_frame_extra=extra, timeout=3600)
        finally:
            if "load" in m.__dict__:
                del m.__dict__["load"]
        m.remove_script(sid)
        m.remove_script(sio)
        with open(sio_out, encoding="utf-8") as f:
            self.spcio[name] = f.read()
        if cdl_acc is not None:
            cdl_acc |= np.frombuffer(m.cdl(), dtype=np.uint8)
        lua = {}
        with open(lua_out, encoding="utf-8") as f:
            for line in f:
                t = line.split()
                if len(t) == 4:
                    lua[int(t[0])] = (int(t[1], 16), int(t[2], 16), int(t[3]))
        off = 1 if powered else 0
        if len(lua) != len(rows) + off and not (res.get("crash") and len(lua) == len(rows) + off + 1):
            raise RuntimeError("frame hash log has %d lines for %d frames" % (len(lua), len(rows) + off))
        arr = np.zeros((len(rows), 11), dtype=np.uint64)
        for i, r in enumerate(rows, 1):
            arr[i - 1] = lua.get(i + off, (0, 0, 0)) + tuple(r)
        return res, arr


def spcio_cmp(ta, tb):
    """[0, blocks] if identical, else [1, frame hint of the first differing block, block index]."""
    la = [l.split() for l in ta.splitlines() if l.strip()]
    lb = [l.split() for l in tb.splitlines() if l.strip()]
    ea = la.pop() if la and la[-1][0] == "end" else None
    eb = lb.pop() if lb and lb[-1][0] == "end" else None
    for i, (x, y) in enumerate(zip(la, lb)):
        if x[:2] != y[:2]:
            return [1, int(x[2]), i]
    if len(la) != len(lb) or (ea and eb and ea[1:3] != eb[1:3]):
        return [1, int(la[-1][2]) if la else 0, min(len(la), len(lb))]
    return [0, len(la)]


def compare(a, b, sio_a, sio_b):
    import numpy as np
    n = min(len(a), len(b))
    out = {"frames": n, "len_a": len(a), "len_b": len(b)}
    for name, cols in CHANNELS:
        d = np.zeros(n, dtype=bool)
        for c in cols:
            d |= a[:n, c] != b[:n, c]
        idx = np.nonzero(d)[0]
        out[name] = [int(len(idx)), int(idx[0]) + 1 if len(idx) else 0]
    out["spcio"] = spcio_cmp(sio_a, sio_b)
    return out


def differs(c):
    return any(c[k][0] for k, _ in CHANNELS) or c["spcio"][0] or c["len_a"] != c["len_b"]


def load_list(path):
    with open(path, encoding="utf-8") as f:
        return [json.loads(l) for l in f if l.strip()]


def want_ids(spec):
    """--ids: comma-separated ids, or @FILE with one id per line (blank lines and # comments skipped)."""
    if spec.startswith("@"):
        with open(spec[1:], encoding="utf-8") as f:
            return {l.split("#")[0].strip() for l in f} - {""}
    return set(spec.split(","))


def cell(v, spcio=False):
    """One channel of a result in the form of an expected-results file: `=` when identical,
    else COUNT@FIRST (spcio: BLOCK@FRAME, the first differing block and its frame hint)."""
    if not v[0]:
        return "="
    return "%d@%d" % (v[2], v[1]) if spcio else "%d@%d" % (v[0], v[1])


def result_row(c):
    frames = str(c["frames"]) if c["len_a"] == c["len_b"] else "%d/%d" % (c["len_a"], c["len_b"])
    return [frames] + [cell(c[k]) for k, _ in CHANNELS] + [cell(c["spcio"], True)]


def load_expect(path):
    """An expected-results file: `id frames video apu spc map ppu spcio`, tab-separated, # comments."""
    out = {}
    with open(path, encoding="utf-8") as f:
        for l in f:
            if l.strip() and not l.startswith("#"):
                t = l.rstrip("\n").split("\t")
                out[t[0]] = t[1:]
    return out


def parse_b(specs):
    out = {}
    for s in specs:
        name, _, rom = s.partition("=")
        if not rom or name in ("base",) or name in out:
            raise SystemExit("--b wants NAME=ROM with a new name other than base: %r" % s)
        out[name] = rom
    return out


def results(out):
    """{job id: its last record} over every results file of OUT (a later line replaces an earlier
    one: a retried job's result replaces its error)."""
    recs = {}
    for fn in sorted(os.listdir(out)):
        if fn.startswith("results_") and fn.endswith(".jsonl"):
            with open(os.path.join(out, fn), encoding="utf-8") as f:
                for l in f:
                    if l.strip():
                        x = json.loads(l)
                        recs[x["id"]] = x
    return recs


def _test_hook(var):
    """Test hooks for selftest.py: when the file named by environment variable `var` exists,
    delete it and return True (so each hook fires once)."""
    p = os.environ.get(var)
    if p and os.path.exists(p):
        os.remove(p)
        return True
    return False


def worker(a):
    import numpy as np
    import mesen
    faulthandler.enable()               # a crash in the emulator core leaves the Python stack in the log
    roms = {"base": a.a, **parse_b(a.b)}
    js = [j for j in load_list(a.list) if j.get("port2", "none") == a.port2]
    if a.ids:
        want = want_ids(a.ids)
        js = [j for j in js if j["id"] in want]
    pi, pn = [int(x) for x in a.part.split("/")]
    js = [j for i, j in enumerate(js) if i % pn == pi]
    out = a.out
    for name in roms:
        os.makedirs(os.path.join(out, name), exist_ok=True)
    tag = "%s_%d" % (a.port2, pi)
    resf = os.path.join(out, "results_%s.jsonl" % tag)
    done = set()
    if os.path.exists(resf):
        with open(resf, encoding="utf-8") as f:
            for l in f:
                if l.strip():
                    x = json.loads(l)
                    if "error" in x:
                        done.discard(x["id"])     # retried
                    else:
                        done.add(x["id"])
    js = [j for j in js if j["id"] not in done]
    if not js:
        return 0
    cdlp = os.path.join(out, "cdl_base_%s.bin" % tag)
    m = mesen.Mesen(os.path.join(out, "home_%s" % tag), port2=a.port2)
    r = Runner(m, roms, a.states)
    names_b = [n for n in roms if n != "base"]
    cdl_acc = None
    rc = 0
    try:
        for j in js:
            if os.path.exists(os.path.join(out, "STOP")):
                break
            t0 = time.time()
            if cdl_acc is None:
                if not a.no_warm:
                    w = dict(j, frames=min(300, j["frames"]), id="warmup")
                    for name in roms:
                        r.run_one(name, w)
                m.load(roms["base"])
                n = m.dll.GetMemorySize(mesen.MEM_PRGROM)
                cdl_acc = np.fromfile(cdlp, dtype=np.uint8) if os.path.exists(cdlp) else np.zeros(n, dtype=np.uint8)
            try:
                if _test_hook("JOBCMP_TEST_RAISE"):
                    raise RuntimeError("test hook JOBCMP_TEST_RAISE")
                ra, aa = r.run_one("base", j, cdl_acc)
                outs = {name: r.run_one(name, j) for name in names_b}
            except Exception as e:      # noqa: BLE001  one failed job must not end the list
                with open(resf, "a", encoding="utf-8") as f:
                    f.write(json.dumps({"id": j["id"], "error": repr(e)[:300]}) + "\n")
                print("ERROR", j["id"], repr(e)[:200], flush=True)
                if isinstance(e, RuntimeError) and "timeout" in str(e):
                    break
                continue
            rec = {"id": j["id"], "a": ra, "wall": round(time.time() - t0, 1)}
            keep = a.keep_frames
            for name in names_b:
                rb, ab = outs[name]
                c = compare(aa, ab, r.spcio.get("base", ""), r.spcio.get(name, ""))
                rec[name] = dict(c, b=rb)
                if differs(c) or a.keep_frames:
                    keep = True
                    np.save(os.path.join(out, name, j["id"] + ".npy"), ab)
                    with open(os.path.join(out, name, j["id"] + ".spcio.txt"), "w", encoding="utf-8") as f:
                        f.write(r.spcio.get(name, ""))
                print("%s %s %s" % (j["id"], name, line(c)), flush=True)
            if keep:
                np.save(os.path.join(out, "base", j["id"] + ".npy"), aa)
                with open(os.path.join(out, "base", j["id"] + ".spcio.txt"), "w", encoding="utf-8") as f:
                    f.write(r.spcio.get("base", ""))
            cdl_acc.tofile(cdlp)
            with open(resf, "a", encoding="utf-8") as f:
                f.write(json.dumps(rec) + "\n")
            if _test_hook("JOBCMP_TEST_EXIT"):
                # end the process with a non-zero status after this job, as a crash would. The
                # emulator is closed first: a process that exits with the core still open
                # (os._exit, TerminateProcess) can be left hanging in its termination on Windows.
                rc = 3
                break
    finally:
        m.close()
    return rc


def line(c):
    if not differs(c):
        return "identical (%d frames, spcio %d blocks)" % (c["frames"], c["spcio"][1])
    parts = ["%s %d from %d" % (k, c[k][0], c[k][1]) for k, _ in CHANNELS if c[k][0]]
    if c["spcio"][0]:
        parts.append("spcio from block %d (frame %d)" % (c["spcio"][2], c["spcio"][1]))
    if c["len_a"] != c["len_b"]:
        parts.append("length %d / %d" % (c["len_a"], c["len_b"]))
    return "differ: " + ", ".join(parts)


def run(a):
    """Start the workers: per port2 kind in use, up to --workers parts; at most --workers at once."""
    import mesen
    js = load_list(a.list)
    if a.ids:
        want = want_ids(a.ids)
        missing = want - {j["id"] for j in js}
        if missing:
            raise SystemExit("not in %s: %s" % (a.list, ", ".join(sorted(missing))))
        js = [j for j in js if j["id"] in want]
    parse_b(a.b)
    kinds = []
    for j in js:
        k = j.get("port2", "none")
        if k not in mesen.PORT2_KINDS:
            raise SystemExit("job %s: port2 %r" % (j["id"], k))
        if k not in kinds:
            kinds.append(k)
    tasks = []
    for k in kinds:
        n = min(a.workers, sum(1 for j in js if j.get("port2", "none") == k))
        tasks += [(k, i, n) for i in range(n)]
    os.makedirs(a.out, exist_ok=True)
    base = [sys.executable, os.path.abspath(__file__), "worker", a.list, a.out, "--states", a.states, "--a", a.a]
    for s in a.b:
        base += ["--b", s]
    if a.ids:
        base += ["--ids", a.ids]
    if a.keep_frames:
        base.append("--keep-frames")
    if a.no_warm:
        base.append("--no-warm")
    running, rc = [], 0
    respawned, gave_up = {}, []
    while tasks or running:
        while tasks and len(running) < a.workers:
            k, i, n = tasks.pop(0)
            log = open(os.path.join(a.out, "log_%s_%d.txt" % (k, i)), "a", encoding="utf-8")
            p = subprocess.Popen(base + ["--port2", k, "--part", "%d/%d" % (i, n)], cwd=ROOT, stdout=log,
                                 stderr=subprocess.STDOUT)
            print("worker %s %d/%d: pid %d" % (k, i, n, p.pid), flush=True)
            running.append((p, log, k, i, n))
        time.sleep(1)
        for t in list(running):
            p, log = t[0], t[1]
            if p.poll() is not None:
                running.remove(t)
                log.close()
                if p.returncode:
                    key = t[2:]
                    n_ = respawned.get(key, 0)
                    print("worker %s %d/%d (pid %d) ended with exit status %d (0x%X); see %s"
                          % (t[2], t[3], t[4], p.pid, p.returncode, p.returncode & 0xFFFFFFFF, log.name),
                          flush=True)
                    if n_ < a.respawns:
                        # the part resumes from its results file: no job is lost or run twice
                        respawned[key] = n_ + 1
                        tasks.insert(0, key)
                        print("worker %s %d/%d: started again (%d of at most %d)"
                              % (t[2], t[3], t[4], n_ + 1, a.respawns), flush=True)
                    else:
                        gave_up.append(key)
                        print("worker %s %d/%d: gave up after %d restart(s)" % (t[2], t[3], t[4], n_), flush=True)
                        rc = rc or p.returncode
    if respawned:
        print("restarted: %s" % ", ".join("%s %d/%d %dx" % (k[0], k[1], k[2], v) for k, v in respawned.items()),
              flush=True)
    srec = summary(a)
    recs = results(a.out)
    left = [j["id"] for j in js if j["id"] not in recs or "error" in recs[j["id"]]]
    if left:
        # a job that raised a Python error, or the rest of a part that gave up: the same command
        # runs them, as jobs with a result are skipped
        print("%d job(s) without a result: run the same command again to run them (%s%s)"
              % (len(left), ", ".join(left[:5]), ", ..." if len(left) > 5 else ""), flush=True)
        rc = rc or 1
    return rc or srec


def summary(a):
    recs = results(a.out)
    order = [j["id"] for j in load_list(a.list)] if getattr(a, "list", None) else sorted(recs)
    expect = load_expect(a.expect) if getattr(a, "expect", None) else None
    if expect is not None and not a.b:
        names = {k for x in recs.values() for k, c in x.items() if isinstance(c, dict) and "frames" in c}
        if len(names) > 1:
            raise SystemExit("summary --expect: %s holds results for %s; give --b NAME" % (a.out, ", ".join(sorted(names))))
    tot, chk, errors = {}, [0, 0], 0
    for jid in order:
        x = recs.get(jid)
        if x is None:
            continue
        if "error" in x:
            print("%-28s ERROR %s" % (jid, x["error"]))
            errors += 1
            continue
        for name, c in x.items():
            if isinstance(c, dict) and "frames" in c and (not a.b or name in [s.partition("=")[0] for s in a.b]):
                t = tot.setdefault(name, [0, 0])
                t[1 if differs(c) else 0] += 1
                note = ""
                if expect is not None and jid in expect:
                    got = result_row(c)
                    ok = got == expect[jid]
                    chk[0 if ok else 1] += 1
                    note = "  [as expected]" if ok else "  [EXPECTED %s, GOT %s]" % (" ".join(expect[jid]), " ".join(got))
                print("%-28s %-6s %s%s" % (jid, name, line(c), note))
    for name, (same, diff) in tot.items():
        print("%s: %d identical, %d differ" % (name, same, diff))
    rc = 0
    if expect is not None:
        print("expected results (%s): %d as expected, %d not" % (a.expect, chk[0], chk[1]))
        rc = 1 if chk[1] else 0
    if errors:
        print("%d job(s) ended with a Python error (a rerun of `run` retries them)" % errors)
        rc = 1
    return rc


def cdl(a):
    import numpy as np
    parts = sorted(fn for fn in os.listdir(a.out) if fn.startswith("cdl_base_") and fn.endswith(".bin"))
    if not parts:
        raise SystemExit("no cdl_base_*.bin in %s" % a.out)
    acc = None
    for fn in parts:
        x = np.fromfile(os.path.join(a.out, fn), dtype=np.uint8)
        acc = x if acc is None else acc | x
    acc.tofile(a.file)
    print("%s: OR of %s; %d of %d bytes executed or read" % (a.file, ", ".join(parts), int((acc != 0).sum()), len(acc)))
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    for cmd in ("run", "worker"):
        p = sub.add_parser(cmd)
        p.add_argument("list")
        p.add_argument("out")
        p.add_argument("--states", required=True, help="directory with one subdirectory of states per ROM name")
        p.add_argument("--a", default=os.path.join(ROOT, "baserom.sfc"), help="ROM A (name base)")
        p.add_argument("--b", action="append", default=[], required=True, help="NAME=ROM, repeatable")
        p.add_argument("--ids", help="only these job ids (comma-separated, or @FILE: one per line)")
        p.add_argument("--keep-frames", action="store_true", help="keep the per-frame arrays of every job")
        p.add_argument("--no-warm", action="store_true", help="no warm-up run")
        if cmd == "run":
            p.add_argument("--workers", type=int, default=3)
            p.add_argument("--respawns", type=int, default=10,
                           help="restarts per part after its process ends with a non-zero status")
        else:
            p.add_argument("--port2", default="none")
            p.add_argument("--part", default="0/1")
    p = sub.add_parser("summary")
    p.add_argument("out")
    p.add_argument("--list", help="job list, for the order of the lines")
    p.add_argument("--b", action="append", default=[], help="only this ROM name")
    p.add_argument("--expect", help="expected-results file (one ROM B: give --b NAME when there are several)")
    p = sub.add_parser("cdl")
    p.add_argument("out")
    p.add_argument("file")
    a = ap.parse_args(argv)
    if a.cmd == "run":
        if not 1 <= a.workers <= 3:
            ap.error("--workers must be 1-3")
        return run(a)
    if a.cmd == "worker":
        return worker(a)
    if a.cmd == "cdl":
        return cdl(a)
    return summary(a)


if __name__ == "__main__":
    sys.exit(main())
