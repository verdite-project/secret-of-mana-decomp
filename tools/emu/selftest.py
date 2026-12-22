"""selftest.py -- checks that the harness does what docs/emulator-harness.md says.

    python tools/emu/selftest.py [--rom baserom.sfc] [--quick]

Checks (each prints PASS/FAIL; exit status 1 if any fails):

  1. core      the pinned emulator core loads, version matches the bindings
  2. poweron   work RAM is all zero before the first frame (the power-on setting, which is
               passed in a hand-laid-out struct, really reaches the core)
  3. pad       holding Start at the title screen changes what the game does (the
               controller configuration and the input override path work)
  4. repeat    two runs of the same script give identical video / APU / SPC / WRAM hashes
               on every frame
  5. resume    a run continued from a savestate matches the uninterrupted run frame for
               frame (video, SPC, WRAM)
  6. trace     the instruction trace arrives through the named pipe, the row count matches
               the reducer's count, the reset vector is the first address seen and it was
               executed in emulation mode
  7. hooks     jobs.py hooks (write, copy, copy8, every, if, stop, once) do what parse_hooks
               documents, on a stand-in memory (no emulator)
  8. port2     with mesen.Mesen(port2="multitap") the game's multitap reader
               Joypad_ReadMultitapPort2 (CF:FF2A) runs once Start is pressed at the title
               (1,300 frames); with the port empty or a plain pad in it, it does not (the port
               2 configuration reaches the core)
  9. jobcmp    jobcmp.py run on two 60-frame jobs with its test hooks: a job that raises is
               recorded as an error and retried, a worker that exits with a non-zero status is
               started again and resumes from its results files (no job run twice). The same
               folder is then resumed (nothing runs) and refused, with what differs named, when a
               job, a start state, a ROM or a harness file is another one; --adopt and --redo go past it
 10. summary   `jobcmp.py summary --expect` on stand-in results of a recorded list (no
               emulator): exit 1 and the jobs named for an empty folder, one error, one matching
               row, one mismatching row, a mismatch followed by a matching duplicate, an unlisted
               id, an unmet requirement, an action that never fired, no manifest, a job defined otherwise in the
               list, rows recorded on another ROM and an expected file that lacks a listed job; exit
               0 for the complete set, and for a part only with --ids or --partial, which say PARTIAL
 11. require   jobs.Require on a real run: requirements that hold are met and ones that do not are
               reported (exec, door, map, event, actor, cast, ram), also through a shift map
 12. reload    six ROM loads in one emulator: scripts removed while the core still hands out the
               event of the stop, and save RAM that starts at zero, or as the file given, each time

No window is opened and no sound is played by any of this (see mesen.py for why).
"""
import argparse
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
RUNS = os.path.join(ROOT, "build", "emu", "runs")
TMP = os.path.join(ROOT, "build", "emu", "selftest")


def run(*args):
    cmd = [sys.executable, os.path.join(HERE, "run.py"), "--quiet"] + list(args)
    r = subprocess.run(cmd, cwd=ROOT)
    if r.returncode:
        raise RuntimeError("run.py failed: " + " ".join(args))


def frames(name):
    rows = []
    with open(os.path.join(RUNS, name, "frames.tsv"), encoding="utf-8") as f:
        for line in f:
            if not line.startswith("#"):
                rows.append(line.rstrip("\n").split("\t"))
    return rows


def script(name, text):
    os.makedirs(TMP, exist_ok=True)
    p = os.path.join(TMP, name)
    with open(p, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    return p


def child(code):
    """Run a snippet in a fresh interpreter (one emulator per process); returns its stdout."""
    r = subprocess.run([sys.executable, "-c", "import sys; sys.path.insert(0, %r)\n%s" % (HERE, code)],
                       cwd=ROOT, capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError(r.stderr[-2000:])
    return r.stdout


def hooks_check():
    """Run parse_hooks/run_hooks over 12 frames on a dict standing in for the emulator."""
    import jobs

    class Mem:
        def __init__(self):
            self.b = {}

        def read(self, a):
            return self.b.get(a, 0)

        def write(self, a, v):
            self.b[a] = v & 0xFF

    m = Mem()
    m.b[0x7E0010] = 0x34
    m.b[0x7E0011] = 0x12
    hooks = jobs.parse_hooks({"hooks": [
        {"at": 2, "until": 8, "every": 3, "write": ["7E0020", "AA"]},           # frames 2, 5, 8
        {"at": 0, "once": True, "copy": ["7E0030", "7E0010", 1, "0FFF"]},        # $0235 once
        {"if": [["7E0040", "01", "01"]], "copy8": ["7E0050", "7E0010", -4]},    # only while bit 0 set
        {"stop": [["7E0060", "FF", "05"]], "write": ["7E0070", "01"]}]})         # until $60 = 5
    runs20, runs50, runs70 = [], [], []
    for rel in range(12):
        m.b[0x7E0020] = m.b[0x7E0050] = m.b[0x7E0070] = 0
        if rel == 4:
            m.b[0x7E0040] = 1
        if rel == 6:
            m.b[0x7E0040] = 0
            m.b[0x7E0060] = 5
        if rel == 7:
            m.b[0x7E0010] = 0x10
        jobs.run_hooks(m, hooks, rel)
        runs20 += [rel] if m.b[0x7E0020] == 0xAA else []
        runs50 += [rel] if m.b[0x7E0050] == 0x30 else []
        runs70 += [rel] if m.b[0x7E0070] == 1 else []
    word = m.b[0x7E0030] | m.b[0x7E0031] << 8
    ok = runs20 == [2, 5, 8] and word == 0x0235 and runs50 == [4, 5] and runs70 == [0, 1, 2, 3, 4, 5]
    return ok, "write on %s, copy %04X, copy8 on %s, stopped write on %s" % (runs20, word, runs50, runs70)


def jobcmp_cli(*args, env=None):
    return subprocess.run([sys.executable, os.path.join(HERE, "jobcmp.py")] + list(args),
                          cwd=ROOT, capture_output=True, text=True, env=env)


def jobcmp_check(rom):
    """jobcmp.py's recovery paths, driven by its test hooks (JOBCMP_TEST_RAISE, JOBCMP_TEST_EXIT),
    and its refusal to resume a folder made from other inputs."""
    import shutil
    sub = "jobcmp_%d" % os.getpid()
    d = os.path.join(TMP, sub)
    shutil.rmtree(d, ignore_errors=True)
    os.makedirs(d)

    def jobfile(name, frames):
        return script(os.path.join(sub, name), "".join(
            json.dumps({"id": i, "frames": frames, "profile": "none", "require": [{"exec": "C0:8005"}]}) + "\n"
            for i in ("st_jc1", "st_jc2")))
    lst = jobfile("list.jsonl", 60)
    out = os.path.join(d, "out")
    env = dict(os.environ, JOBCMP_TEST_RAISE=script(os.path.join(sub, "raise"), ""),
               JOBCMP_TEST_EXIT=script(os.path.join(sub, "exit"), ""))

    def run_(l, b=rom, *more):
        return jobcmp_cli("run", l, out, "--states", d, "--a", rom, "--b", "same=" + b, "--workers", "1",
                          "--no-warm", *more, env=env)

    def records():
        with open(os.path.join(out, "results_none_0.jsonl"), encoding="utf-8") as f:
            return [("E:" if "error" in x else "") + x["id"] for x in (json.loads(l) for l in f if l.strip())]
    r = run_(lst)
    seq = records()
    ok_run = (r.returncode == 0 and "started again (1 of" in r.stdout and seq == ["E:st_jc1", "st_jc2", "st_jc1"]
              and "same: 2 identical, 0 differ" in r.stdout)
    # resuming: the same inputs run nothing again; other inputs are refused and named
    r = run_(lst)
    refused = [("resumed", r.returncode == 0 and records() == seq)]
    r = run_(jobfile("list2.jsonl", 61))
    refused.append(("job", r.returncode != 0 and "job st_jc1" in r.stderr and "job st_jc2" in r.stderr))
    rom2 = os.path.join(d, "other.sfc")
    with open(rom, "rb") as f, open(rom2, "wb") as g:
        g.write(f.read()[:-1] + b"\0")
    r = run_(lst, rom2)
    refused.append(("ROM", r.returncode != 0 and "ROM of same" in r.stderr))
    man = os.path.join(out, "manifest.json")
    with open(man, encoding="utf-8") as f:
        keep = f.read()
    for what, key, val in (("harness", ("harness", "jobs.py"), "harness file jobs.py"),
                           ("emulator", ("emulator",), "emulator core")):
        x = json.loads(keep)
        y = x
        for k in key[:-1]:
            y = y[k]
        y[key[-1]] = "0" * 40
        script(man, json.dumps(x))
        r = run_(lst)
        refused.append((what, r.returncode != 0 and val in r.stderr))
        if what == "harness":
            r = run_(lst, rom, "--adopt", "jobs.py")
            refused.append(("--adopt", r.returncode == 0 and "jobs.py changed" in r.stdout and records() == seq))
    script(man, keep)
    import jobcmp
    a, b = json.loads(keep), json.loads(keep)
    a["states"]["base/x.mss"], b["states"]["base/x.mss"] = "1", "2"
    refused.append(("state", jobcmp.manifest_diff(a, b) == ["start state base/x.mss"]))
    refused.append(("records kept", records() == seq))
    # one of the two jobs defined anew: --redo runs it again and leaves the other
    with open(os.path.join(d, "list.jsonl"), encoding="utf-8") as f:
        one, two = [json.loads(l) for l in f]
    r = run_(script(os.path.join(sub, "list3.jsonl"), json.dumps(dict(one, frames=50)) + "\n" + json.dumps(two) + "\n"), rom, "--redo")
    refused.append(("--redo", r.returncode == 0 and records() == ["st_jc2", "st_jc1"]))
    bad = [n for n, ok in refused if not ok]
    shutil.rmtree(d, ignore_errors=True)
    return ok_run and not bad, "records %s; same folder resumed, refused for another job, ROM, harness file, " \
        "emulator, state; --adopt, --redo%s" % (" ".join(seq), "" if not bad else "; WRONG: " + ", ".join(bad))


def summary_check():
    """jobcmp.py summary on stand-in results of the recorded list unexecuted.jsonl."""
    import shutil
    import jobcmp
    d = os.path.join(TMP, "summary_%d" % os.getpid())
    shutil.rmtree(d, ignore_errors=True)
    os.makedirs(d)
    lists = os.path.join(HERE, "joblists")
    lst, exp = os.path.join(lists, "unexecuted.jsonl"), os.path.join(lists, "unexecuted_rot.tsv")
    js = jobcmp.load_list(lst)
    rows, erom = jobcmp.load_expect(exp)

    def rec(i, spoil=False):
        """A record that gives the expected row of job i (spoil: one with another video cell)."""
        row = rows[i]
        fr = row[0].split("/")
        c = {"frames": min(map(int, fr)), "len_a": int(fr[0]), "len_b": int(fr[-1]), "b": {"fired": 1}}
        for k, v in zip(("video", "apu", "spc", "map", "ppu", "spcio"), row[1:]):
            n, _, f = v.partition("@")
            c[k] = ([0, 0] if v == "=" else [1, int(f), int(n)] if k == "spcio" else [int(n), int(f)])
        if spoil:
            c["video"] = [c["video"][0] + 1, 1]
        return {"id": i, "a": {"fired": 1}, "rot": c}
    man = {"roms": {"base": {"rom": "0", "shift_map": None}, "rot": {"rom": erom, "shift_map": None}},
           "emulator": "", "harness": {}, "states": {}, "jobs": {j["id"]: jobcmp.job_sha(j) for j in js}}
    full = [rec(j["id"]) for j in js]
    one = js[0]["id"]
    unmet = rec(one)
    unmet["rot"]["b"]["unmet"] = ["exec=C1:1ED4"]
    unfired = rec(one)
    unfired["a"] = {"fired": None, "unmet": ["the action never fired"]}
    other = dict(man, jobs=dict(man["jobs"], **{one: "0"}))
    rom = dict(man, roms=dict(man["roms"], rot={"rom": "1" * 40, "shift_map": None}))
    short = os.path.join(d, "short.tsv")
    with open(exp, encoding="utf-8") as f, open(short, "w", encoding="utf-8") as g:
        g.writelines(l for l in f if not l.startswith(one + "\t"))
    std = ("--list", lst, "--expect", exp)
    cases = [("empty", [], man, std, 1, one), ("one error", [{"id": one, "error": "x"}], man, std, 1, "only an error"),
             ("one matching row", [rec(one)], man, std, 1, "no record: %d job(s)" % (len(js) - 1)),
             ("one mismatch", [rec(one, True)], man, std, 1, "not as expected"),
             ("mismatch then match", [rec(one, True)] + full, man, std, 1, "contradict each other on ROM rot: 1 job(s): " + one),
             ("mismatch then match alone", [rec(one, True), rec(one)], man, std, 1, "more than one record: 1 job(s): " + one),
             ("complete", full, man, std, 0, "%d as expected, 0 not" % len(js)),
             ("complete after a retry", [{"id": one, "error": "x"}] + full, man, std, 0, "%d as expected" % len(js)),
             ("missing one", full[1:], man, std, 1, "no record: 1 job(s): " + one),
             ("unlisted id", full + [dict(rec(one), id="zz")], man, std, 1, "not in the list: 1 job(s): zz"),
             ("unmet requirement", [unmet] + full[1:], man, std, 1, "FAILED: exec=C1:1ED4"),
             ("never fired", [unfired] + full[1:], man, std, 1, "FAILED: the action never fired"),
             ("no manifest", full, None, std, 1, "no manifest.json"),
             ("other definition", full, other, std, 1, "another definition"),
             ("other ROM", full, rom, std, 1, "was recorded on ROM"),
             ("short expected file", full, man, ("--list", lst, "--expect", short), 1, "no row in"),
             ("part by --ids", [rec(one)], man, std + ("--ids", one), 0, "PARTIAL"),
             ("part by --partial", [rec(one)], man, std + ("--partial",), 0, "PARTIAL"),
             ("mismatch by --partial", [rec(one, True)], man, std + ("--partial",), 1, "PARTIAL")]
    bad = []
    for name, recs, m, args, rc, text in cases:
        for fn in ("manifest.json", "results_none_0.jsonl"):
            if os.path.exists(os.path.join(d, fn)):
                os.remove(os.path.join(d, fn))
        if m is not None:
            with open(os.path.join(d, "manifest.json"), "w", encoding="utf-8") as f:
                json.dump(m, f)
        if recs:
            with open(os.path.join(d, "results_none_0.jsonl"), "w", encoding="utf-8") as f:
                f.writelines(json.dumps(x) + "\n" for x in recs)
        r = jobcmp_cli("summary", d, "--b", "rot", *args)
        if r.returncode != rc or text not in r.stdout or (rc == 0) != ("PROBLEM" not in r.stdout):
            bad.append("%s (exit %d)" % (name, r.returncode))
    # two ROM B and no --b
    man["roms"]["pad"] = {"rom": "2", "shift_map": None}
    with open(os.path.join(d, "manifest.json"), "w", encoding="utf-8") as f:
        json.dump(man, f)
    r = jobcmp_cli("summary", d, *std)
    if r.returncode == 0 or "give --b NAME" not in r.stderr:
        bad.append("two ROM B without --b")
    shutil.rmtree(d, ignore_errors=True)
    return not bad, "%d cases%s" % (len(cases) + 1, "" if not bad else "; WRONG: " + ", ".join(bad))


def require_check(rom):
    """jobs.Require: a warp from the field state check 5 saved (no pokes) with requirements that hold
    and ones that do not, a job for an event script, and the addresses through a shift map."""
    import jobs
    state = os.path.join(RUNS, "st_save", "states", "mid.mss")
    good = [{"exec": "C1:EB07"}, {"exec": ["C1:EB07", "C1:E77B"]}, {"door": 18}, {"map": "017"},
            {"ram": [["7E00DC", "FF", "17"], ["7E00DD", "01", "00"]], "from": 10}]
    bad = [{"exec": "C1:1ED4"}, {"exec": ["C1:EB07", "C1:1ED4"]}, {"door": 903}, {"map": "1FE"}, {"event": 0x23},
           {"actor": "57"}, {"cast": [0, "26"]}, {"ram": [["7E00DC", "FF", "80"]], "from": 10}, {"input2": True}]
    out = child(
        "import json, mesen, jobs\n"
        "rom = open(%r, 'rb').read()\n"
        "m = mesen.Mesen(%r)\n"
        "for act, req in %r:\n"
        "    m.load(%r)\n"
        "    m.reset_cdl()\n"
        "    q = jobs.Require(req, rom)\n"
        "    r = jobs.run_job(m, {'id': 'st_req', 'state': %r, 'action': act, 'frames': 700, 'profile': 'none'}, require=q)\n"
        "    print('REQ', json.dumps([r['fired'], len(q.finish(m.cdl())), [i['met'] for i in q.items]]))\n"
        "m.close()\n" % (rom, os.path.join(TMP, "home_require"),
                         [({"warp": 18}, good + bad), ({"event": 0x23}, [{"event": 0x23}])], rom, state))
    got = [json.loads(l[4:]) for l in out.splitlines() if l.startswith("REQ")]
    ok = (len(got) == 2 and got[0][0] is not None and got[0][2] == [True] * len(good) + [False] * len(bad)
          and got[0][1] == len(bad) and got[1][2] == [True])
    sm = script("shift.tsv", "C1:0000\tC1:8000\tC1:0000\nC1:8000\tC2:0000\tC1:9000\n")
    q = jobs.Require([{"exec": ["C1:1ED4", "C1:EB07"]}], bytes(0x400000), sm)
    ok_map = q.items[0]["offs"] == [0x011ED4, 0x01FB07]
    refused = 0
    for r in ({"exec": "D0:0000"}, {"door": 1, "map": "017"}, {"nothing": 1}, {"map": "017", "from": 3}):
        try:
            jobs.Require([r], bytes(0x400000), sm)
        except ValueError:
            refused += 1
    if got and got[0][2] != [True] * len(good) + [False] * len(bad):
        print("require: expected %s, got %s" % ([True] * len(good) + [False] * len(bad), got[0][2]))
    return ok and ok_map and refused == 4, "%d requirements met and %d not, as they should be; event script %s; " \
        "shift map %s; %d of 4 bad ones refused" % (sum(got[0][2]), got[0][2].count(False), "started" if got[1][2] == [True] else
                                                    "NOT SEEN", "applied" if ok_map else "WRONG", refused)


def reload_check(rom):
    """Several ROM loads in one emulator: scripts removed while the core still hands out the event
    of the stop, and save RAM carried from one load to the next (mesen.py _hold and load())."""
    srm = os.path.join(TMP, "reload_given.srm")
    os.makedirs(TMP, exist_ok=True)
    with open(srm, "wb") as f:
        f.write(b"\xAB" * 8192)
    code = (
        "import mesen\n"
        "m = mesen.Mesen(%r)\n"
        "slow = ('emu.addEventCallback(function() local t = os.clock() while os.clock() - t < 0.005 do end end, '\n"
        "        'emu.eventType.codeBreak)')\n"
        "sram = []\n"
        "for i in range(6):\n"
        "    m.load(%r, sram=%r if i == 5 else None)\n"
        "    sram.append(m.mem(mesen.MEM_SRAM)[0])\n"
        "    for k in range(5):\n"
        "        ids = [m.load_script('slow', slow), m.load_script('slow2', slow)]\n"
        "        m.run(lambda m, f: None, 2)\n"
        "        for s in ids:\n"
        "            m.remove_script(s)\n"
        "    m.write(0, 0x5A, mesen.MEM_SRAM)\n"
        "m.close()\n"
        "print(*sram)\n" % (os.path.join(TMP, "home_reload"), rom, srm))
    try:
        got = child(code).strip().split("\n")[-1]
    except RuntimeError as e:
        return False, "the emulator process died: " + " ".join(str(e).split())[:120]
    return got == "0 0 0 0 0 171", "60 script removals during the stop event; save RAM byte 0 at 6 loads: " + got


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", default=os.path.join(ROOT, "baserom.sfc"))
    ap.add_argument("--quick", action="store_true", help="shorter runs")
    a = ap.parse_args()
    rom = a.rom
    results = []

    def check(name, ok, detail):
        results.append(ok)
        print("%-8s %s  %s" % (name, "PASS" if ok else "FAIL", detail), flush=True)

    # 1 + 2
    out = child(
        "import mesen\n"
        "m = mesen.Mesen(%r)\n"
        "m.load(%r)\n"
        "w = m.wram()\n"
        "print(m.version, sum(w), len(w), m.cpu().EmulationMode, '%%04X' %% m.cpu().PC)\n"
        "m.close()\n" % (os.path.join(TMP, "home_core"), rom))
    t = out.strip().split("\n")[-1]
    check("core", t.startswith("(2, 1, 1)"), "core version " + t.split(")")[0] + ")")
    f = t.split(")")[1].split()
    check("poweron", f[0] == "0" and f[1] == "131072" and f[2] == "True",
          "WRAM sum %s over %s bytes, E=%s, PC=%s before the first frame" % (f[0], f[1], f[2], f[3]))

    # 3
    n = 1300
    s_idle = script("idle.inp", "wait %d\n" % n)
    s_start = script("start.inp", "wait 1000\npress Start 3 120\nwait %d\n" % (n - 1123))
    run("--rom", rom, "--inputs", s_idle, "--name", "st_idle", "--frames", str(n))
    run("--rom", rom, "--inputs", s_start, "--name", "st_start", "--frames", str(n))
    fi, fs = frames("st_idle"), frames("st_start")
    first = next((i + 1 for i in range(n) if fi[i][2] != fs[i][2]), None)
    check("pad", first is not None and first > 1000, "Start pressed from frame 1001; picture first differs at frame %s" % first)

    # 4
    play = os.path.join(HERE, "inputs", "play_blind.inp")
    nrep = 9000 if a.quick else 19649
    run("--rom", rom, "--inputs", play, "--name", "st_rep1", "--frames", str(nrep))
    run("--rom", rom, "--inputs", play, "--name", "st_rep2", "--frames", str(nrep))
    r1, r2 = frames("st_rep1"), frames("st_rep2")
    bad = next((i + 1 for i in range(len(r1)) if r1[i] != r2[i]), None)
    check("repeat", bad is None and len(r1) == len(r2) == nrep, "%d frames, first difference: %s" % (len(r1), bad))

    # 5: save at frame K in a run, continue from the state with the rest of the pad log
    k = 8200 if not a.quick else 7700
    with open(os.path.join(RUNS, "st_rep1", "inputs.inlog"), encoding="utf-8") as f:
        log = [line.rstrip("\n") for line in f if not line.startswith("#")]
    s_save = script("save.inlog", "\n".join(log[:k]) + "\n" + log[k] + " @save mid\n" + "\n".join(log[k + 1:k + 40]) + "\n")
    run("--rom", rom, "--inputs", s_save, "--name", "st_save", "--frames", str(k + 20), "--no-video", "--no-apu")
    # line k+1 (index k) was set at the end of frame k, where the save is requested; the
    # state already holds that latch. The resumed run's line 1 is never latched.
    s_cont = script("cont.inlog", "............\n" + "\n".join(log[k + 1:]) + "\n")
    cont_n = nrep - k
    run("--rom", rom, "--inputs", s_cont, "--name", "st_cont", "--frames", str(cont_n),
        "--load-state", os.path.join(RUNS, "st_save", "states", "mid.mss"))
    rc = frames("st_cont")
    bad = None
    for j in range(cont_n):
        x, y = r1[k + j], rc[j]
        if (x[2], x[5], x[6]) != (y[2], y[5], y[6]):
            bad = j + 1
            break
    check("resume", bad is None and len(rc) == cont_n,
          "state saved after frame %d; %d continued frames compared (video, SPC, WRAM), first difference: %s" % (k, cont_n, bad))

    # 6
    s_short = script("short.inp", "wait 400\n")
    run("--rom", rom, "--inputs", s_short, "--name", "st_trace", "--frames", "400", "--trace",
        "--no-video", "--no-apu", "--no-wram", "--no-spc")
    import coverage
    cov = coverage.load(os.path.join(coverage.COV_DIR, "st_trace.cov.tsv"))
    summ = json.load(open(os.path.join(RUNS, "st_trace", "summary.json")))
    rst = cov.get(0x008004)
    ok = (rst is not None and "E" in rst.flags and summ["trace_rows"] == sum(s.count for s in cov.recs.values())
          and summ["trace_rows"] > 1000000)
    check("trace", ok, "%d rows over 400 frames, %d addresses, reset vector $00:8004 seen with flags %s" % (
        summ["trace_rows"], len(cov.recs), sorted(rst.flags) if rst else None))
    for ext in (".cov.tsv", ".romread.tsv", ".cdl"):
        try:
            os.remove(os.path.join(coverage.COV_DIR, "st_trace" + ext))   # keep the test out of merges
        except OSError:
            pass
    # 7
    check("hooks", *hooks_check())

    # 8: CDL flag of CF:FF2A (PRG offset $0FFF2A) per port 2 kind; the pads are first read
    # through Joypad_ReadMultitap on the game select screen, after Start at the title
    seen = {}
    for kind in ("none", "pad", "multitap"):
        out = child(
            "import mesen\n"
            "m = mesen.Mesen(%r, port2=%r)\n"
            "m.load(%r)\n"
            "m.run(lambda m, f: m.set_input(['Start'] if 1000 <= f < 1003 else []), 1300)\n"
            "print(m.cdl()[0x0FFF2A] & 1)\n"
            "m.close()\n" % (os.path.join(TMP, "home_port2_" + kind), kind, rom))
        seen[kind] = out.strip().split("\n")[-1] == "1"
    check("port2", seen == {"none": False, "pad": False, "multitap": True},
          "CF:FF2A executed: " + ", ".join("%s %s" % (k, "yes" if v else "no") for k, v in seen.items()))
    # 9
    check("jobcmp", *jobcmp_check(rom))
    # 10
    check("summary", *summary_check())
    # 11
    check("require", *require_check(rom))
    # 12
    check("reload", *reload_check(rom))
    print("selftest: %d/%d passed" % (sum(results), len(results)))
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
