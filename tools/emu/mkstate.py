"""mkstate.py -- build a savestate by making the game run events / warps from a start state.

    python tools/emu/mkstate.py --from S.mss --out build/emu/states/NAME.mss STEP...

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


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--from", dest="src", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--rom", default=os.path.join(ROOT, "baserom.sfc"))
    ap.add_argument("--timeout-frames", type=int, default=6000)
    ap.add_argument("steps", nargs="+")
    args = ap.parse_args(argv)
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
