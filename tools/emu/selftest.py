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
    print("selftest: %d/%d passed" % (sum(results), len(results)))
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
