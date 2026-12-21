"""mkstate.py -- build a savestate by making the game run events / warps from a start state.

    python tools/emu/mkstate.py --from S.mss --out build/emu/states/NAME.mss STEP...
    python tools/emu/mkstate.py --rom ROM --states DIR      the job start states, by recipe

The second form builds the states the job lists start from, on any ROM, from nothing but
the ROM and the tracked input scripts (no state is tracked: each ROM gets its own, made by the
same steps):

    DIR/bushes_cut.mss   run.py with tools/emu/inputs/sword.inp (its `save bushes_cut`)
    DIR/party3.mss       RECIPES["party3"] from bushes_cut
    DIR/party3w.mss      RECIPES["party3w"] from party3
    DIR/partyF.mss       RECIPES["partyF"] from party3w (pokes: forced)
    DIR/party3w_saved.mss  RECIPES["party3w_saved"] from party3w (the game saved once)

docs/emulator-harness.md ("States used") says what each holds. With a shifted build the
field NMI trampoline the steps wait for is read from shift-map.tsv beside the ROM
(jobs.use_rom); --shift-map names another.

Steps, run in order on one (untraced) emulator:

    event:NNN          run event script NNN (hex) through the event VM (as jobs.py does), then
                       press A / B / Start in turn (CONFIRM) until the VM is idle and
                       the field has been idle for 30 frames (text boxes, naming screens and
                       choice menus are confirmed with their defaults)
    script:HEX         run raw event VM bytes the same way (e.g. 1E80 = give_item $80)
    warp:NNN           take door NNN, wait until the new map is idle
    poke:ADDR=HEX      write bytes to WRAM (24-bit address) -- makes the state `forced`
    frames:N[:BTNS]    run N frames holding BTNS (default nothing)
    shot:NAME          screenshot next to the output state
    sram:PATH          write the battery RAM (SRAM) as it is now to PATH (.srm, for jobs.py)

The state is saved with a .json sidecar: steps, start state, and "set": "forced" when any
poke was used, else "legit" (jobs built on it inherit that, see mkjobs.py).
"""
import argparse
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

import inputs as inp     # noqa: E402
import jobs              # noqa: E402
import mesen             # noqa: E402


# pressed one every 12 frames while an event runs: A / B confirm text and choices (default
# option), B also enters a letter on the naming screen, Start leaves it
CONFIRM = ["A", "B", "A", "B", "B", "Start"]

# The job start states: (name, made from, steps). Event numbers, event VM bytes and WRAM pokes.
RECIPES = [
    ("party3", "bushes_cut", [
        "event:040", "event:041",                    # the girl and the sprite join (naming screens)
        "frames:60"]),
    ("party3w", "party3", [
        # give_item $80 + 9t for the eight weapon types, each followed by op_1F $08; restore $44
        "script:1E801F081E891F081E921F081E9B1F081EA41F081EAD1F082F4400",
        "script:1EB61F081EBF1F082F4400",
        "script:1E401E411E421E431E441E451E461E471E481E491E4A1E4B1E4C00",   # give_item $40-$4C
        "frames:60"]),
    ("partyF", "party3w", [
        "poke:7EE182=E703E703", "poke:7EE1C0=88888888",              # hp / hpMax 999, weapon levels 8
        "poke:7EE382=E703E703", "poke:7EE3C0=88888888",
        "poke:7EE582=E703E703", "poke:7EE5C0=88888888",
        "poke:7EE386=6363", "poke:7EE586=6363",                      # MP 99
        "poke:7EE3C4=88888888", "poke:7EE5C4=88888888",              # magic levels 8
        "poke:7EE3C8=3838383838383838", "poke:7EE5C8=0707070707070707",   # every spell known
        "poke:7ECC6A=3F420F",                                        # gold 999,999
        "frames:60"]),
    ("party3w_saved", "party3w", [
        # event VM `1F 06 00`: the save screen, confirmed with the defaults, so the game is
        # saved and the battery RAM in the state holds a used slot (a later save overwrites it)
        "script:1F0600",
        "frames:30"]),
]


def build_recipes(rom, states, shift_map=None):
    """Make every state of RECIPES (and bushes_cut before them) in the directory `states`."""
    import subprocess
    states = os.path.abspath(states)
    os.makedirs(states, exist_ok=True)
    sw = os.path.join(states, "sword_run")
    rc = subprocess.call([sys.executable, os.path.join(HERE, "run.py"), "--rom", os.path.abspath(rom),
                          "--inputs", os.path.join(HERE, "inputs", "sword.inp"), "--name", "mkstate_sword",
                          "--out", sw, "--quiet", "--no-wram"])
    if rc:
        raise SystemExit("run.py sword.inp failed")
    import shutil
    shutil.copyfile(os.path.join(sw, "states", "bushes_cut.mss"), os.path.join(states, "bushes_cut.mss"))
    for name, src, steps in RECIPES:
        argv = ["--rom", rom, "--from", os.path.join(states, src + ".mss"),
                "--out", os.path.join(states, name + ".mss")] + steps
        if shift_map:
            argv[0:0] = ["--shift-map", shift_map]
        rc = subprocess.call([sys.executable, os.path.abspath(__file__)] + argv)
        if rc:
            raise SystemExit("mkstate %s failed" % name)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--from", dest="src")
    ap.add_argument("--out")
    ap.add_argument("--rom", default=os.path.join(ROOT, "baserom.sfc"))
    ap.add_argument("--states", help="build every state of RECIPES in this directory (no steps)")
    ap.add_argument("--shift-map", help="shift map of a shifted ROM (default: shift-map.tsv beside it)")
    ap.add_argument("--timeout-frames", type=int, default=6000)
    ap.add_argument("steps", nargs="*")
    args = ap.parse_args(argv)
    if args.states:
        if args.steps or args.src or args.out:
            ap.error("--states takes no --from, --out or steps")
        build_recipes(args.rom, args.states, args.shift_map)
        return
    if not (args.src and args.out and args.steps):
        ap.error("--from, --out and at least one step are needed")
    nmi = jobs.use_rom(args.rom, args.shift_map)
    if nmi != 0xC0A8:
        print("field NMI handler at $00:%04X" % nmi, flush=True)
    out = os.path.abspath(args.out)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    home = os.path.splitext(out)[0] + "_home"
    m = mesen.Mesen(home)
    m.load(os.path.abspath(args.rom), state=jobs.rpath(args.src))
    forced = False
    src_json = os.path.splitext(jobs.rpath(args.src))[0] + ".json"
    if os.path.exists(src_json):
        try:
            forced = json.load(open(src_json, encoding="utf-8")).get("set") == "forced"
        except Exception:
            pass
    log = []
    W = jobs.W

    def shot(nm):
        p = (os.path.splitext(out)[0] + "_" + nm + ".png").replace("\\", "/")
        src = ("local done=false\nemu.addEventCallback(function()\n if done then return end\n done=true\n"
               " local f=io.open(%r,'wb')\n f:write(emu.takeScreenshot())\n f:close()\nend, emu.eventType.endFrame)\n" % p)
        sid = m.load_script("shot", src)
        m.run(lambda m, f: None, 3)
        m.remove_script(sid)

    for step in args.steps:
        kind, _, arg = step.partition(":")
        if kind == "poke":
            a, _, hx = arg.partition("=")
            a = int(a, 16)
            for i, v in enumerate(bytes.fromhex(hx)):
                m.write(a + i, v)
            forced = True
            log.append(step)
            continue
        if kind == "sram":                 # write the battery RAM as it is now to a .srm file
            p = jobs.rpath(arg)
            os.makedirs(os.path.dirname(p), exist_ok=True)
            with open(p, "wb") as f:
                f.write(m.mem(mesen.MEM_SRAM))
            log.append(step)
            continue
        if kind == "shot":
            shot(arg)
            continue
        if kind == "frames":
            n, _, b = arg.partition(":")
            names = inp.mask_to_names(inp.parse_buttons(b)) if b else []
            m.run(lambda m, f: m.set_input(names), int(n))
            log.append(step)
            continue
        if kind == "event":
            script = jobs.action_script({"event": int(arg, 16)})
        elif kind == "script":
            script = jobs.action_script({"script": arg})
        elif kind == "warp":
            script = jobs.action_script({"warp": int(arg, 16)})
        else:
            raise SystemExit("unknown step " + step)
        st = {"fired": None, "idle": 0}

        def on_frame(m, f):
            w = m.wram()
            if st["fired"] is None:
                if jobs.field_idle(w):
                    for i, v in enumerate(script):
                        m.write(W + jobs.RAM_SCRIPT + i, v)
                    m.write(W + 0xD1, jobs.RAM_SCRIPT & 0xFF)
                    m.write(W + 0xD2, jobs.RAM_SCRIPT >> 8)
                    m.write(W + 0xD3, 0x7E)
                    m.write(W + 0xD4, 0)
                    m.write(W + 0xD5, 0)
                    m.write(W + 0xD0, 1)
                    st["fired"] = f
                m.set_input([])
                return False
            idle = jobs.field_idle(w) and w[0x48] == 0
            st["idle"] = st["idle"] + 1 if idle else 0
            if st["idle"] >= 30 and f > st["fired"] + 10:
                m.set_input([])
                return True
            k = (f - st["fired"]) // 12
            if idle or (f - st["fired"]) % 12 > 5:
                m.set_input([])
            else:
                m.set_input([CONFIRM[k % len(CONFIRM)]])
            return False

        n = m.run(on_frame, args.timeout_frames)
        w = m.wram()
        ok = st["idle"] >= 30
        log.append("%s fired=%s frames=%d %s map=%03X" % (step, st["fired"], n, "idle" if ok else "TIMEOUT",
                                                       w[0xDC] | ((w[0xDD] & 1) << 8)))
        print(log[-1], flush=True)
    m.save_state(out)
    with open(os.path.splitext(out)[0] + ".json", "w", encoding="utf-8") as f:
        json.dump({"from": args.src, "steps": log, "set": "forced" if forced else "legit"}, f, indent=1)
    m.close()
    print("saved %s (%s)" % (out, "forced" if forced else "legit"))


if __name__ == "__main__":
    main()
