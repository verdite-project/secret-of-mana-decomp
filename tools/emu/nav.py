"""nav.py -- drive the hero by position, step by step, and record what was pressed.

    python tools/emu/nav.py --state START.mss --name NAME [--rom baserom.sfc] CMD...

For working out a route by hand: every command prints where the hero ended up, so a route
is built by trying a few commands, looking at the result (and at a screenshot), and adding
more. The pad log of the whole call is written next to the end state, and the next call
continues from that state:

    build/emu/nav/NAME.mss       savestate at the end
    build/emu/nav/NAME.inlog     pad log (replays with run.py --load-state START.mss)
    build/emu/nav/NAME_k.png     the k-th `shot`

`python tools/emu/inputs.py compact A.inlog B.inlog ... -o route.inp` turns a chain of such
logs into input-script lines (that is how tools/emu/inputs/sword.inp was made).

Commands:

    x=N  y=N      walk along one axis until that coordinate is reached (within 1 pixel) or
                  nothing has moved for 24 frames ("stuck at" is printed). The hero slides
                  along diagonal walls, so the other coordinate may change.
    U30 D30 L30 R30 UL30 UR30 DL30 DR30     hold a direction for N frames
    B  A  Y  X  S  E      press once: 3 frames down, 12 up (S = Start, E = Select)
    B*5   B*5/30          five presses; with 30 frames up after each
    w30           wait 30 frames
    shot          screenshot

Hero position = WRAM $7E:E002 (X) / $7E:E004 (Y), 16-bit (object slot 0, +2/+4).
A text box or a scripted scene freezes the hero: walking commands then report "stuck";
press B (B*8/20) to get through the text first.
"""
import argparse
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.append(os.path.dirname(HERE))
from snesdis.emu.env import ROM, ROOT   # noqa: E402

from snesdis.emu import inputs as inp      # noqa: E402

DIR = {"U": "Up", "D": "Down", "L": "Left", "R": "Right"}
BTN = {"B": "B", "A": "A", "Y": "Y", "X": "X", "S": "Start", "E": "Select"}
POS_X, POS_Y = 0xE002, 0xE004


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--rom", default=ROM)
    ap.add_argument("--state", required=True)
    ap.add_argument("--name", required=True)
    ap.add_argument("cmds", nargs="+")
    a = ap.parse_args(argv)
    from snesdis.emu import mesen
    outdir = os.path.join(ROOT, "build", "emu", "nav")
    os.makedirs(outdir, exist_ok=True)
    m = mesen.Mesen(os.path.join(ROOT, "build", "emu", "home", "nav_" + a.name))
    m.load(a.rom, state=a.state)
    # Line 1 of an input log never reaches the game (see inputs.py); a loaded state already
    # holds the pad for its first frame. Every later line is "set at the end of frame N-1".
    log = ["............"]
    shots = [0]

    def pos():
        w = m.wram()
        return (w[POS_X] | (w[POS_X + 1] << 8), w[POS_Y] | (w[POS_Y + 1] << 8))

    def frames(buttons, n):
        """n frames with `buttons` as the pad state set for the following frame"""
        if n <= 0:
            return
        field = inp.mask_to_field(inp.parse_buttons("+".join(buttons)) if buttons else 0)

        def cb(mm, f):
            if f < n:
                mm.set_input(buttons)
                log.append(field)
        m.set_input(buttons)
        log.append(field)
        m.run(cb, n)

    def axis(ax, target):
        still = 0
        for _ in range(900):
            p = pos()
            d = target - p[ax]
            if abs(d) < 2:
                return
            frames([("Right" if d > 0 else "Left") if ax == 0 else ("Down" if d > 0 else "Up")], 1)
            still = still + 1 if pos() == p else 0
            if still > 24:
                print("   stuck at", pos())
                return

    try:
        for c in a.cmds:
            if c[:2] in ("x=", "y="):
                axis(0 if c[0] == "x" else 1, int(c[2:]))
            elif c == "shot":
                shots[0] += 1
                p = os.path.join(outdir, "%s_%d.png" % (a.name, shots[0])).replace("\\", "/")
                sid = m.load_script("shot", "local d=false\nemu.addEventCallback(function()\n if d then return end\n d=true\n"
                                    " local f=io.open(%r,'wb')\n f:write(emu.takeScreenshot())\n f:close()\nend, emu.eventType.endFrame)\n" % p)
                frames([], 2)
                m.remove_script(sid)
            elif c[0] == "w" and c[1:].isdigit():
                frames([], int(c[1:]))
            elif c[0] in BTN and (len(c) == 1 or c[1] == "*"):
                k, gap = 1, 12
                if len(c) > 1:
                    t = c[2:].split("/")
                    k = int(t[0])
                    gap = int(t[1]) if len(t) > 1 else 12
                for _ in range(k):
                    frames([BTN[c[0]]], 3)
                    frames([], gap)
            else:
                i = 0
                while i < len(c) and c[i] in DIR:
                    i += 1
                if i == 0 or not c[i:].isdigit():
                    raise SystemExit("unknown command %r" % c)
                frames([DIR[ch] for ch in c[:i]], int(c[i:]))
            print("%-8s -> %s" % (c, pos()), flush=True)
        frames([], 1)                 # leave nothing pressed in the end state
        m.save_state(os.path.join(outdir, a.name + ".mss"))
        with open(os.path.join(outdir, a.name + ".inlog"), "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(log) + "\n")
        print("end %s, %d frames -> build/emu/nav/%s.mss, .inlog" % (pos(), len(log) - 1, a.name))
    finally:
        m.close()
    return 0


if __name__ == "__main__":
    sys.exit(main())
