"""jobcmp.py -- run jobs.py jobs on the original ROM and on moved ROMs, compare them frame by frame.

    python tools/emu/jobcmp.py run LIST OUT --states DIR [--b NAME=ROM ...]
                              [--a ROM] [--workers 3] [--adopt FILE,...] [--redo]
                              [--ids ID,ID...|@FILE] [--keep-frames] [--no-warm]
    python tools/emu/jobcmp.py summary OUT [--list LIST] [--b NAME] [--expect FILE]
                              [--ids ID,ID...|@FILE] [--partial]
    python tools/emu/jobcmp.py lint LIST [--a ROM]
    python tools/emu/jobcmp.py cdl OUT FILE
    python tools/emu/jobcmp.py branches FILE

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

**What a job must have done.** A job that asks for an action must have fired it, and every
requirement in its "require" (jobs.Require: map reached, script started, instructions executed,
actor type present, spell cast, RAM values, second pad seen) must be met, on ROM A and on every
ROM B, where the addresses go through that ROM's shift map. What was not done is recorded as
"unmet" in the job's result; such a job has FAILED, whatever its channels say. Without --b the
list runs on ROM A alone, which checks just that. `lint` checks a list without an emulator:
unique ids, known requirement kinds, an action has a requirement, a door / event requirement
names the action's own number, "pad2" has a "port2" to go through.

Everything goes to OUT:

    results_<port2>_<i>.jsonl   one line per job: the result of A (jobs.py) and, per ROM B, for
                                each channel [frames that differ, first such frame] (spcio:
                                [0, blocks] when identical, else [1, frame hint, block index])
    base/, <name>/              for a job that differs on some ROM (all jobs with --keep-frames):
                                ID.npy (frames x 11: video, apu, apu count, spc, map, ppu, CPU
                                cycles, SPC cycles, K:PC, SPC RAM, DSP registers) and ID.spcio.txt
    cdl_base_<port2>_<i>.bin    the emulator's code/data log of ROM A over the jobs, OR-ed

    manifest.json               what the results were made from (below)

Runs are resumable (jobs with a result in any results file are skipped; a job that raised a
Python error is recorded as {"id", "error"} and run again by the next run); OUT/STOP ends them
after the current job. **A folder is resumed only with the same inputs**: manifest.json holds
the SHA-1 of every ROM and its shift map, of every job run there (its definition and the input
script or battery file it names), of every start state used, of the emulator core and of the
harness files that decide what a job does or what is recorded (HARNESS below; Python files by
their syntax tree, so comments and docstrings do not count, and of this file only the code that
makes a result). `run` refuses a folder whose manifest differs and names what differs; jobs and
states that are new to the folder are added. Two ways past the refusal: --redo when jobs of the
list were changed (their records are dropped and only they run again; their old coverage stays in
the code/data log), and --adopt FILE,... when a hashed harness file was changed in a way that
cannot alter a result (kept in the manifest as "adopted"). A worker process that ends with a non-zero exit status (see
"Crashed workers" in docs/emulator-harness.md) is started again for the same part,
which resumes from its results file, up to --respawns times per part (default 10); `run` exits 1
and names the jobs left without a result when a part gives up. Workers enable faulthandler, so a
crash leaves its Python stack in OUT/log_<port2>_<i>.txt. Each worker runs one 300-frame warm-up of its first job on every ROM before
the first job it records. At most --workers emulator processes run at once (each is one
process with one emulator; no window, no sound).

`summary` prints one line per job and ROM B: `identical` or the differing channels, and the
totals. The jobs it wants are those of --list, or without it all jobs of the folder's manifest;
it wants exactly one successful record for each of them on each ROM B (of --b, or all of the
folder). It exits 1 and names the jobs when any is missing, has only an error record, has two
records, was not asked for, was run from another definition than the list's, or failed (above).
With --expect FILE it also compares every result with an expected-results file (joblists/*.tsv:
`id frames video apu spc map ppu spcio`, tab-separated; each channel `=` or COUNT@FIRST frame,
spcio `=` or BLOCK@FRAME; frames `A/B` when the two runs ended at different frames; a line
`# rom SHA-1` names the ROM B the rows belong to), whose ids must be exactly the wanted ones, and
exits 1 if any job does not give its row. With more than one ROM B in OUT, --expect needs --b
NAME. A part of a run is checked only when asked for, and the output then says PARTIAL: --ids
wants just those jobs, --partial the jobs that have a record.

`cdl` ORs OUT/cdl_base_*.bin (ROM A's code/data log over the jobs, one file per worker) into FILE:
for the 892-job selection that is the coverage tools/dis/unreadfill.py writes
db/unread_fill.txt from.

`branches` counts, from such a file, the conditional branches that were both taken and not taken.
The log marks the place a taken branch arrives at (flag 4), not the branch: a branch counts as
taken for certain when no other jump that ran refers to that place, and as not taken for certain
when the next instruction ran and nothing jumped to it. The rest is given as a range.
"""
import argparse
import ast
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


# Files that decide what a job does or what is recorded about it (manifest.json). This file is
# listed by the names of its own parts that make a result.
HARNESS = ("mesen.py", "jobs.py", "explore.py", "profiles2.py", "inputs.py", "wramptr.py",
           "lua/framehash.lua", "lua/spcio.lua")
MAX_WORKERS = 16
STALE = 4                   # exit status of a worker that found other harness files than the manifest's
OWN_PARTS = ("CHANNELS", "_SpcState", "_h", "Runner", "spcio_cmp", "compare")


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
        self.rom_bytes = {}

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
        if name not in self.rom_bytes:
            with open(rom, "rb") as f:
                self.rom_bytes[name] = f.read()
        req = jobs.Require(job.get("require"), self.rom_bytes[name], shift_map_of(rom))
        job = dict(job)
        sram = job.get("sram")
        if not sram and job.get("state"):
            job["state"] = self.state_for(name, job["state"])
        m.load(rom, sram=jobs.rpath(sram) if sram else None)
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
            res = jobs.run_job(m, job, on_frame_extra=extra, timeout=3600, require=req)
        finally:
            if "load" in m.__dict__:
                del m.__dict__["load"]
        m.remove_script(sid)
        m.remove_script(sio)
        with open(sio_out, encoding="utf-8") as f:
            self.spcio[name] = f.read()
        cdl = m.cdl()
        if cdl_acc is not None:
            cdl_acc |= np.frombuffer(cdl, dtype=np.uint8)
        unmet = (["the action never fired"] if job.get("action") and res["fired"] is None else []) + req.finish(cdl)
        if unmet:
            res["unmet"] = unmet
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


def shift_map_of(rom):
    """The shift map beside a moved ROM, or None (the original has none)."""
    p = os.path.join(os.path.dirname(os.path.abspath(rom)), "shift-map.tsv")
    return p if os.path.exists(p) else None


# ---- the manifest: what the results of a folder were made from ------------------------------

def _sha(path):
    x = hashlib.sha1()
    with open(path, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            x.update(b)
    return x.hexdigest()


def code_sha(source, names=None):
    """SHA-1 of Python source without its comments, docstrings and layout; names: only the
    top-level definitions and assignments of these names."""
    t = ast.parse(source)
    for n in ast.walk(t):
        if isinstance(n, (ast.Module, ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)) and n.body \
                and isinstance(n.body[0], ast.Expr) and isinstance(n.body[0].value, ast.Constant) \
                and isinstance(n.body[0].value.value, str):
            n.body = n.body[1:]
    body = [n for n in t.body if names is None or getattr(n, "name", None) in names
            or (isinstance(n, ast.Assign) and getattr(n.targets[0], "id", None) in names)]
    return hashlib.sha1("\n".join(ast.dump(n) for n in body).encode()).hexdigest()


def harness_shas():
    out = {}
    for fn in HARNESS:
        with open(os.path.join(HERE, *fn.split("/")), encoding="utf-8") as f:
            src = f.read()
        out[fn] = code_sha(src) if fn.endswith(".py") else hashlib.sha1(src.encode()).hexdigest()
    with open(os.path.abspath(__file__), encoding="utf-8") as f:
        out["jobcmp.py"] = code_sha(f.read(), OWN_PARTS)
    return out


def input_lines(path):
    """An input script without comments and layout, its includes spliced in (a .inlog as it is)."""
    out = []
    with open(path, encoding="utf-8") as f:
        for l in f:
            t = l.split("#", 1)[0].split() if not path.endswith(".inlog") else [l.rstrip("\n")]
            if t and t[0].lower() == "include" and len(t) > 1:
                out += input_lines(os.path.join(os.path.dirname(os.path.abspath(path)), t[1]))
            elif t:
                out.append(" ".join(t))
    return out


def job_sha(job):
    """SHA-1 of a job: its definition (without "note" and the "why" of a requirement, and the state by file name only, which is
    all jobcmp.py uses) and the files it names. None when a named file is missing."""
    import jobs
    j = {k: v for k, v in job.items() if k != "note"}
    if j.get("require"):
        j["require"] = [{k: v for k, v in r.items() if k != "why"} for r in j["require"]]
    if j.get("state"):
        j["state"] = os.path.basename(j["state"])
    for k in ("inputs", "sram"):
        if j.get(k):
            p = jobs.rpath(j[k])
            if not os.path.exists(p):
                return None
            j[k] = (hashlib.sha1("\n".join(input_lines(p)).encode()).hexdigest() if k == "inputs" else _sha(p))
    return hashlib.sha1(json.dumps(j, sort_keys=True).encode()).hexdigest()


def make_manifest(roms, js, states):
    import mesen
    m = {"roms": {}, "emulator": _sha(mesen.DLL_PATH), "harness": harness_shas(), "jobs": {}, "states": {}}
    for name, rom in roms.items():
        sm = shift_map_of(rom)
        m["roms"][name] = {"rom": _sha(rom), "shift_map": _sha(sm) if sm else None}
        for fn in sorted({os.path.basename(j["state"]) for j in js if j.get("state") and not j.get("sram")}):
            p = os.path.join(states, name, fn)
            if not os.path.exists(p):
                raise SystemExit("no state %s (mkstate.py --rom %s --states %s)" % (p, rom, os.path.join(states, name)))
            m["states"]["%s/%s" % (name, fn)] = _sha(p)
    for j in js:
        h = job_sha(j)
        if h is None:
            raise SystemExit("job %s: input or battery file not found" % j["id"])
        m["jobs"][j["id"]] = h
    return m


def manifest_diff(old, new):
    """What differs between a folder's manifest and the one of the run about to start: texts.
    Jobs and states only one of them has do not count (a list may be run in parts)."""
    out = []
    for name in sorted(set(old["roms"]) | set(new["roms"])):
        a, b = old["roms"].get(name), new["roms"].get(name)
        if a is None or b is None:
            out.append("ROM %s is %s" % (name, "new" if a is None else "not in this run"))
        elif a != b:
            out += ["%s of %s" % ({"rom": "ROM", "shift_map": "shift map"}[k], name) for k in ("rom", "shift_map") if a[k] != b[k]]
    if old["emulator"] != new["emulator"]:
        out.append("emulator core")
    for k, what in (("harness", "harness file"), ("states", "start state"), ("jobs", "job")):
        for x in sorted(set(old[k]) | set(new[k])):
            if (x in old[k] and x in new[k] or k == "harness") and old[k].get(x) != new[k].get(x):
                out.append("%s %s" % (what, x))
    return out


def load_manifest(out):
    p = os.path.join(out, "manifest.json")
    if not os.path.exists(p):
        return None
    with open(p, encoding="utf-8") as f:
        return json.load(f)


def drop_records(out, ids):
    """Remove every record and per-frame file of the jobs `ids` from a results folder."""
    for fn in os.listdir(out):
        if fn.startswith("results_") and fn.endswith(".jsonl"):
            p = os.path.join(out, fn)
            with open(p, encoding="utf-8") as f:
                keep = [l for l in f if l.strip() and json.loads(l)["id"] not in ids]
            with open(p, "w", encoding="utf-8") as f:
                f.writelines(keep)
        elif os.path.isdir(os.path.join(out, fn)):
            for i in ids:
                for ext in (".npy", ".spcio.txt"):
                    q = os.path.join(out, fn, i + ext)
                    if os.path.exists(q):
                        os.remove(q)


def settle_manifest(out, new, adopt=(), redo=False):
    """Write the manifest of a new folder, extend a matching one, refuse any other. adopt: harness
    files whose change the caller vouches for; redo: drop the records of jobs defined anew."""
    old = load_manifest(out)
    if old is None:
        if any(fn.startswith("results_") for fn in os.listdir(out)):
            raise SystemExit("%s has results but no manifest.json: what they were made from is unknown; use another folder" % out)
        old = new
    else:
        bad = [x for x in adopt if x not in new["harness"]]
        if bad:
            raise SystemExit("--adopt: not a file of the manifest: %s (they are %s)"
                             % (", ".join(bad), ", ".join(sorted(new["harness"]))))
        for x in adopt:
            if old["harness"].get(x) != new["harness"][x]:
                old.setdefault("adopted", []).append([x, old["harness"].get(x), new["harness"][x]])
                old["harness"][x] = new["harness"][x]
        again = {i for i in new["jobs"] if redo and old["jobs"].get(i, new["jobs"][i]) != new["jobs"][i]}
        for i in again:
            old["jobs"][i] = new["jobs"][i]
        d = manifest_diff(old, new)
        if d:
            raise SystemExit("%s holds results made from other inputs; use another folder. Different: %s%s"
                             % (out, "; ".join(d[:12]), "; and %d more" % (len(d) - 12) if len(d) > 12 else ""))
        if again:
            drop_records(out, again)
            old["redone"] = sorted(set(old.get("redone", ())) | again)
            print("%d job(s) defined anew, their old records removed: %s" % (len(again), ", ".join(sorted(again))), flush=True)
        old["jobs"].update(new["jobs"])
        old["states"].update(new["states"])
    tmp = os.path.join(out, "manifest.json.tmp")
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(old, f, indent=1, sort_keys=True)
    os.replace(tmp, os.path.join(out, "manifest.json"))


def load_list(path):
    with open(path, encoding="utf-8") as f:
        return [json.loads(l) for l in f if l.strip()]


def lint_list(js, rom=None):
    """What is wrong with a job list, as texts (no emulator): see the docstring."""
    import jobs
    out, seen, unproven = [], set(), []
    rom = rom if rom is not None else bytes(0x400000)
    for j in js:
        i, act, req = j.get("id"), j.get("action") or {}, j.get("require") or []
        if i in seen:
            out.append("%s: the id is used twice" % i)
        seen.add(i)
        try:
            jobs.Require(req, rom)
        except (ValueError, KeyError, IndexError, TypeError, AttributeError) as e:
            out.append("%s: %s" % (i, e))
            continue
        if act and not req:
            unproven.append(str(i))
        t = act.get("trigger", -1)
        for k, n in (("door", act.get("warp", t - 0x800 if 0x800 <= t < 0xC00 else None)),
                     ("event", act.get("event", t if 0 <= t < 0x800 else None))):
            if n is not None and any(k in r for r in req) and not any(r.get(k) == n for r in req):
                out.append("%s: its %s requirement is not the one its action asks for (%d)" % (i, k, n))
        if j.get("pad2") and j.get("port2", "none") == "none":
            out.append("%s: pad2 without port2: that input never reaches the game" % i)
        if any("input2" in r for r in req) and not j.get("pad2"):
            out.append("%s: requires input2 without pad2" % i)
    if unproven:
        out.append("%d job(s) ask for an action and say nothing it must have done: add a \"require\" to each, for "
                   "example [{\"door\": N}] to a warp, [{\"event\": N}] to an event, [{\"exec\": \"C1:1ED4\"}] "
                   "(jobs.py, class Require): %s%s"
                   % (len(unproven), ", ".join(unproven[:8]), ", ..." if len(unproven) > 8 else ""))
    return out


def lint(a):
    js = load_list(a.list)
    with open(a.a, "rb") as f:
        bad = lint_list(js, f.read())
    for x in bad:
        print(x)
    kinds = {}
    for j in js:
        for k in {k for r in j.get("require") or () for k in r if k not in ("why", "from", "until")}:
            kinds[k] = kinds.get(k, 0) + 1
    print("%s: %d jobs, %d with an action, %d with a requirement (%s); %d problem(s)"
          % (a.list, len(js), sum(1 for j in js if j.get("action")), sum(1 for j in js if j.get("require")),
             ", ".join("%s %d" % kv for kv in sorted(kinds.items(), key=lambda t: -t[1])), len(bad)))
    return 1 if bad else 0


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
    """An expected-results file: `id frames video apu spc map ppu spcio`, tab-separated, # comments.
    Returns ({id: row}, SHA-1 of the ROM B from its `# rom` line or None)."""
    out, rom = {}, None
    with open(path, encoding="utf-8") as f:
        for l in f:
            if l.startswith("# rom "):
                rom = l.split()[2]
            elif l.strip() and not l.startswith("#"):
                t = l.rstrip("\n").split("\t")
                if t[0] in out:
                    raise SystemExit("%s: two rows for %s" % (path, t[0]))
                out[t[0]] = t[1:]
    return out, rom


def parse_b(specs):
    out = {}
    for s in specs:
        name, _, rom = s.partition("=")
        if not rom or name in ("base",) or name in out:
            raise SystemExit("--b wants NAME=ROM with a new name other than base: %r" % s)
        out[name] = rom
    return out


def results(out):
    """{job id: [its records without an error, its records with one]} over every results file of OUT."""
    recs = {}
    for fn in sorted(os.listdir(out)) if os.path.isdir(out) else ():
        if fn.startswith("results_") and fn.endswith(".jsonl"):
            with open(os.path.join(out, fn), encoding="utf-8") as f:
                for l in f:
                    if l.strip():
                        try:
                            x = json.loads(l)
                        except ValueError:          # a line cut short by a crash: its job has no record from it
                            print("%s: a line that is not a record was skipped" % fn)
                            continue
                        recs.setdefault(x["id"], ([], []))[1 if "error" in x else 0].append(x)
    return recs


def append_record(path, rec):
    """Add one line; a line that a crash cut short is ended first."""
    with open(path, "ab+") as f:
        if f.tell():
            f.seek(-1, os.SEEK_END)
            if f.read(1) != b"\n":
                f.write(b"\n")
        f.write(json.dumps(rec).encode() + b"\n")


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
    man = load_manifest(a.out)
    if man is None or man["harness"] != harness_shas():
        # an edit made while the run is on must not mix two harnesses in one folder
        print("the harness files are not those of %s/manifest.json" % a.out, flush=True)
        return STALE
    pi, pn = [int(x) for x in a.part.split("/")]
    js.sort(key=lambda j: -j["frames"])                  # deal the long jobs out first: parts of about equal length
    js = [j for i, j in enumerate(js) if i % pn == pi]
    out = a.out
    for name in roms:
        os.makedirs(os.path.join(out, name), exist_ok=True)
    tag = "%s_%d" % (a.port2, pi)
    resf = os.path.join(out, "results_%s.jsonl" % tag)
    done = {i for i, (good, _) in results(out).items() if good}      # any part's: --workers may have changed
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
                append_record(resf, {"id": j["id"], "error": repr(e)[:300]})
                print("ERROR", j["id"], repr(e)[:200], flush=True)
                if isinstance(e, RuntimeError) and "timeout" in str(e):
                    break
                continue
            rec = {"id": j["id"], "a": ra, "wall": round(time.time() - t0, 1)}
            keep = a.keep_frames
            for name, r_ in [("base", ra)] + [(n, outs[n][0]) for n in names_b]:
                if r_.get("unmet"):
                    print("%s %s FAILED: %s" % (j["id"], name, "; ".join(r_["unmet"])), flush=True)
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
            append_record(resf, rec)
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
    roms = {"base": a.a, **parse_b(a.b)}
    with open(a.a, "rb") as f:
        bad = lint_list(js, f.read())
    if bad:
        raise SystemExit("%s:\n  %s" % (a.list, "\n  ".join(bad)))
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
    settle_manifest(a.out, make_manifest(roms, js, a.states),
                    [x for x in (a.adopt or "").split(",") if x], a.redo)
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
                    if n_ < a.respawns and p.returncode != STALE:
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
    a.expect, a.partial = None, False
    srec = summary(a)
    recs = results(a.out)
    left = [j["id"] for j in js if not recs.get(j["id"], ([], []))[0]]
    if left:
        # a job that raised a Python error, or the rest of a part that gave up: the same command
        # runs them, as jobs with a result are skipped
        print("%d job(s) without a result: run the same command again to run them (%s%s)"
              % (len(left), ", ".join(left[:5]), ", ..." if len(left) > 5 else ""), flush=True)
        rc = rc or 1
    return rc or srec


def summary(a):
    recs = results(a.out)
    man = load_manifest(a.out)
    bad = []                                    # (what is wrong, the jobs): any of them is exit 1

    def wrong(what, ids=None):
        """ids None: a fault of the folder or the call; else of these jobs, if there are any."""
        if ids is None or ids:
            bad.append((what, list(ids or ())))

    # the jobs wanted
    js = load_list(a.list) if a.list else None
    partial = bool(a.ids or a.partial)
    if js is not None:
        order = [j["id"] for j in js]
        if len(set(order)) != len(order):
            wrong("ids twice in %s" % a.list, sorted({i for i in order if order.count(i) > 1}))
            order = list(dict.fromkeys(order))
    else:
        order = sorted(man["jobs"] if man else recs)
    known = set(order)
    if a.ids:
        want = want_ids(a.ids)
        if want - known:
            wrong("asked for, not in the list", sorted(want - known))
        order = [i for i in order if i in want]
    elif a.partial:
        order = [i for i in order if i in recs]
    if man is None:
        if not partial:
            wrong("%s has no manifest.json: what the results were made from is unknown" % a.out)
    elif js is not None:
        wrong("run from another definition than the one in %s" % a.list,
              [j["id"] for j in js if j["id"] in order and man["jobs"].get(j["id"]) not in (None, job_sha(j))])

    # the ROMs wanted
    names = sorted((set(man["roms"]) if man else
                    {k for good, _ in recs.values() for x in good for k, c in x.items() if isinstance(c, dict) and "frames" in c})
                   - {"base"})
    if a.b:
        want_b = [s.partition("=")[0] for s in a.b]
        if man and set(want_b) - set(names):
            wrong("no results for ROM %s (the folder has: %s)" % (", ".join(sorted(set(want_b) - set(names))), ", ".join(names) or "base only"))
        names = want_b
    expect = None
    if a.expect:
        if len(names) != 1:
            raise SystemExit("summary --expect: %s holds results for %s; give --b NAME" % (a.out, ", ".join(names) or "the original only"))
        expect, erom = load_expect(a.expect)
        if erom and man and names[0] in man["roms"] and man["roms"][names[0]]["rom"] != erom:
            wrong("%s was recorded on ROM %s, the results are from %s" % (a.expect, erom, man["roms"][names[0]]["rom"]))
        wrong("no row in %s" % a.expect, [i for i in order if i not in expect])
        if not partial:
            wrong("a row in %s and not in the list" % a.expect, [i for i in expect if i not in known])

    # the records
    wrong("no record", [i for i in order if i not in recs])
    wrong("only an error (a rerun of `run` retries it)", [i for i in order if i in recs and not recs[i][0]])
    wrong("more than one record", [i for i in order if i in recs and len(recs[i][0]) > 1])
    if not a.ids:
        wrong("a record, but not in the list", sorted(set(recs) - known))
    tot, chk, failed, norom, nb = {n: [0, 0, 0] for n in names}, [0, 0], [], [], 0
    for jid in order:
        good, errs = recs.get(jid, ([], []))
        if not good:
            for x in errs[-1:]:
                print("%-28s ERROR %s" % (jid, x["error"]))
            continue
        rows = {}
        for x in good:                          # normally one
            un = {n: (x["a"] if n == "base" else x.get(n, {}).get("b", {})).get("unmet") for n in ["base"] + names if n in x or n == "base"}
            for n, u in un.items():
                if u:
                    print("%-28s %-6s FAILED: %s" % (jid, n, "; ".join(u)))
            if any(un.values()):
                failed.append(jid)
            else:
                nb += 1
            for name in names:
                c = x.get(name)
                if c is None:
                    norom.append(jid)
                    continue
                t = tot[name]
                bad_here = un.get("base") or un.get(name)
                t[2 if bad_here else 1 if differs(c) else 0] += 1
                got = result_row(c)
                if rows.setdefault(name, got) != got:
                    wrong("records that contradict each other on ROM %s" % name, [jid])
                note = ""
                if expect is not None and jid in expect:
                    ok = got == expect[jid] and not bad_here
                    chk[0 if ok else 1] += 1
                    note = ("  [as expected]" if ok else "  [FAILED, see above]" if bad_here else
                            "  [EXPECTED %s, GOT %s]" % (" ".join(expect[jid]), " ".join(got)))
                print("%-28s %-6s %s%s" % (jid, name, line(c), note))
    wrong("no result for a wanted ROM", dict.fromkeys(norom))
    wrong("did not do what the job says (FAILED above)", dict.fromkeys(failed))
    for name, (same, diff, f) in tot.items():
        print("%s: %d identical, %d differ%s" % (name, same, diff, ", %d failed" % f if f else ""))
    if not names:
        print("base: %d job(s) did what they say, %d failed" % (nb, len(failed)))
    if expect is not None:
        print("expected results (%s): %d as expected, %d not" % (a.expect, chk[0], chk[1]))
        if chk[1]:
            wrong("%d result(s) not as expected" % chk[1])
    for fn, *_ in (man or {}).get("adopted", ()):
        print("note: %s changed while this folder was filled, and was adopted (--adopt)" % fn)
    for w, ids in bad:
        print("PROBLEM: %s%s" % (w, ": %d job(s): %s" % (len(ids), ", ".join(ids)) if ids else ""))
    print("%s of %d wanted job(s)%s: %s" % ("PARTIAL check" if partial else "check", len(order),
          " (%d in the list)" % len(known) if partial else "", "NOT OK" if bad else "ok"))
    return 1 if bad else 0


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


def branches(a):
    """Outcomes of the conditional branches in a code/data log (see `branches` in the docstring)."""
    for d in ("tools", os.path.join("tools", "dis")):
        sys.path.insert(0, os.path.join(ROOT, d))
    import show
    prog = show.load()[1]
    with open(a.file, "rb") as f:
        log = f.read()
    code, jump, call = 1, 4, 8
    n = {"all": 0, "run": 0, "both": 0, "maybe": 0, "always": 0, "never": 0}
    for off in prog.insn_offs:
        op = prog.img[off]
        if op & 0x1F != 0x10 or off + 2 >= len(log):         # BPL BMI BVC BVS BCC BCS BNE BEQ; ROM only
            continue
        n["all"] += 1
        if not log[off] & code:
            continue
        n["run"] += 1
        d = prog.img[off + 1]
        fall = off + 2
        to = fall + d - (256 if d & 0x80 else 0)
        # who else can have jumped to TO: every reference except an instruction that never ran
        others = [r for r, *_ in prog.refs.get(to, ()) if r != off and (r not in prog.insn or r >= len(log) or log[r] & code)]
        taken = 0 if not log[to] & jump else 1 if others else 2
        passed = 0 if not log[fall] & code else 1 if log[fall] & (jump | call) else 2
        n["both"] += taken == 2 and passed == 2
        n["maybe"] += taken > 0 and passed > 0 and taken + passed < 4
        n["always"] += passed == 0
        n["never"] += taken == 0
    print("%s: %d conditional branches in the ROM's code, %d executed" % (a.file, n["all"], n["run"]))
    print("both outcomes seen: %d for certain, %d at most (%.1f to %.1f %% of the executed, %.1f to %.1f %% of all)" % (
        n["both"], n["both"] + n["maybe"], 100.0 * n["both"] / max(n["run"], 1),
        100.0 * (n["both"] + n["maybe"]) / max(n["run"], 1), 100.0 * n["both"] / max(n["all"], 1),
        100.0 * (n["both"] + n["maybe"]) / max(n["all"], 1)))
    print("one outcome only: %d always taken, %d never taken; %d cannot be told (another jump leads to the same place)" % (
        n["always"], n["never"], n["maybe"]))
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
        p.add_argument("--b", action="append", default=[], help="NAME=ROM, repeatable; none: ROM A alone")
        p.add_argument("--ids", help="only these job ids (comma-separated, or @FILE: one per line)")
        p.add_argument("--keep-frames", action="store_true", help="keep the per-frame arrays of every job")
        p.add_argument("--no-warm", action="store_true", help="no warm-up run")
        if cmd == "run":
            p.add_argument("--workers", type=int, default=3, help="emulator processes at once, 1-%d (about 200 MB each)" % MAX_WORKERS)
            p.add_argument("--adopt", metavar="FILE,...", help="continue a folder although these harness files differ from "
                           "its manifest: you say that the change cannot alter a result")
            p.add_argument("--redo", action="store_true", help="continue a folder in which jobs are now defined otherwise: "
                           "only those run again")
            p.add_argument("--respawns", type=int, default=10,
                           help="restarts per part after its process ends with a non-zero status")
        else:
            p.add_argument("--port2", default="none")
            p.add_argument("--part", default="0/1")
    p = sub.add_parser("summary")
    p.add_argument("out")
    p.add_argument("--list", help="job list: the jobs wanted (default: those of the folder's manifest)")
    p.add_argument("--b", action="append", default=[], help="only this ROM name")
    p.add_argument("--expect", help="expected-results file (one ROM B: give --b NAME when there are several)")
    p.add_argument("--ids", help="check only these jobs (comma-separated, or @FILE); the output says PARTIAL")
    p.add_argument("--partial", action="store_true", help="check only the jobs with a record; the output says PARTIAL")
    p = sub.add_parser("lint")
    p.add_argument("list")
    p.add_argument("--a", default=os.path.join(ROOT, "baserom.sfc"), help="ROM A (its door and event tables)")
    p = sub.add_parser("branches")
    p.add_argument("file", help="code/data log of the original ROM (from `cdl`)")
    p = sub.add_parser("cdl")
    p.add_argument("out")
    p.add_argument("file")
    a = ap.parse_args(argv)
    if a.cmd == "run":
        if not 1 <= a.workers <= MAX_WORKERS:
            ap.error("--workers must be 1-%d" % MAX_WORKERS)
        return run(a)
    if a.cmd == "worker":
        return worker(a)
    if a.cmd == "cdl":
        return cdl(a)
    if a.cmd == "lint":
        return lint(a)
    if a.cmd == "branches":
        return branches(a)
    return summary(a)


if __name__ == "__main__":
    sys.exit(main())
