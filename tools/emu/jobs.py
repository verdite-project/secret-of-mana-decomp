"""jobs.py -- one bounded emulator job: load a state, poke, make the game run something, play.

A job is a dict (JSON in the batch files):

    {"id": "door_012",              unique name
     "state": "build/.../x.mss",    savestate to start from (paths relative to the repository)
     "pokes": [["7ECF20", "05"], ...],   WRAM writes before the first frame (hex address, hex bytes)
     "action": {"warp": 18}         what the game is made to run once the field is idle:
               {"event": 0x123}       event script n ($000-$7FF), through the VM's `jump`
               {"trigger": 0xC05}     any Event_Trigger id: $800+ door, $C00+ / $D00+ spots
               {"script": "2B01..00"} raw event VM bytes (at most 32)
               null                   nothing: just play
     "frames": 900,                 frames to run after loading
     "seed": 1, "profile": "blind", seeded pad input (explore.py profiles; "none" = no input)
     "input_after": 0,              frames after the action fired before input starts
     "set": "legit" | "forced",     which coverage set the job's trace belongs to (batch.py)
     "sram": "x.srm",               power on with this battery file instead of loading a state
     "inputs": "x.inp",             input script / pad log played first (random input follows)
     "pad2": "blind",               random input on a second pad (batch.py --port2)
     "repoke": [["7EE182", "E703"], ...],   WRAM writes repeated every frame after the action
                                    fired (cover2: keep the party alive in boss fights)
     "late_pokes": [[600, "7EE782", "0100"], ...]}   WRAM writes once, N frames after the action
                                    fired (cover2: lower a boss's hp so it reaches its last
                                    phases and its death); both make a job `forced`
     "monster_hp": [[1500, 50], ...]}   N frames after the action fired, set the hp of every
                                    live monster actor (slots 3-15, slotState set, hp > 0) to
                                    that percent of its hpMax (at least 1) (forced)

How the action is started -- by the event VM itself, so the game's own code does the work:
a short VM script is written to WRAM `$7E:0140` (below the field engine's stack, which
stays in `$01B6-$01FF`), and on the first frame where the field is idle (`nmiVector` holds
the field NMI trampoline `jml $00:C0A8`, VM state `$D0` = 0, no map change pending in `$FF`,
`$E8` bit 2 clear) the script pointer `$D1-$D3` is pointed at it, the triggering actor
`$D4` set to the hero (0) and `$D0` set to 1 (running). The next `Event_Update` fetches the
script:

    warp n      `18+(n>>8) n&$FF`, `00`   (Event_OpWarp -> Event_Trigger $800+n: the door
                                           record, Camera_SaveStateAndBackup, $FF = $40;
                                           the field loop then runs the door transition and
                                           Map_Load)
    event n     `10+(n>>8) n&$FF`          (Event_OpJump -> Event_Trigger n: the script table
                                           lookup; the VM continues in the ROM script)
    trigger id  $800+: as warp; $C00+: `1C id&$FF`; $D00+: `1D id&$3F`

The pokes are the only writes outside that mechanism; a job with pokes that change game
state (party, items, flags) belongs in the `forced` set.
"""
import os
import random

W = 0x7E0000
RAM_SCRIPT = 0x0140
FIELD_NMI_STUB = bytes([0x5C, 0xA8, 0xC0, 0x00])        # jml $00:C0A8 at $0100

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))


def action_script(action):
    """Event VM bytes for a job action (None = nothing to run)."""
    if not action:
        return None
    if "warp" in action:
        n = int(action["warp"])
        return bytes([0x18 | ((n >> 8) & 3), n & 0xFF, 0x00])
    if "event" in action:
        n = int(action["event"])
        return bytes([0x10 | ((n >> 8) & 7), n & 0xFF])
    if "trigger" in action:
        t = int(action["trigger"])
        if 0x800 <= t < 0xC00:
            return action_script({"warp": t - 0x800})
        if t < 0x800:
            return action_script({"event": t})
        if t < 0xD00:
            return bytes([0x1C, t & 0xFF])
        return bytes([0x1D, t & 0x3F, 0x00])
    if "script" in action:
        b = bytes.fromhex(action["script"])
        if len(b) > 32:
            raise ValueError("script longer than 32 bytes")
        return b
    raise ValueError("unknown action %r" % (action,))


def rpath(p):
    return p if os.path.isabs(p) else os.path.join(ROOT, p)


def field_idle(w):
    """w = WRAM bytes. True when the field loop runs and nothing is pending."""
    return (w[0x100:0x104] == FIELD_NMI_STUB and w[0xD0] == 0 and w[0xFF] == 0
            and not (w[0xE8] & 4) and w[0x52] == 0)


def run_job(m, job, tracer=None, timeout=600, on_frame_extra=None):
    """Run one job on an already loaded emulator (mesen.Mesen). Returns a result dict.

    The tracer (tracer.Tracer) is begun after the state is loaded and ended at the end, so
    the trace covers exactly this job."""
    import explore
    import inputs as inp
    import profiles2
    profiles2.register(explore.PROFILES)
    if job.get("sram") or not job.get("state"):
        # power-on with a battery file (the load screen reads it); the ROM is loaded again
        m.load(m.rom_path, sram=rpath(job["sram"]) if job.get("sram") else None)
        # The trace logger only starts delivering rows after the reset code's XCE has run,
        # so the E flag the core reports now (1, before reset) would be wrong for the whole
        # trace: run one untraced frame first; E is 0 from then on.
        m.run(lambda m_, f: m_.set_input([]), 1)
    else:
        m.load_state(rpath(job["state"]))
    for addr, hexbytes in job.get("pokes", ()):
        a = int(addr, 16)
        for i, v in enumerate(bytes.fromhex(hexbytes)):
            m.write(a + i, v)
    script = action_script(job.get("action"))
    if tracer:
        tracer.begin(m, int(m.cpu().EmulationMode))
    prof = job.get("profile", "blind")
    rng = random.Random(job.get("seed", 1))
    gen = None
    ctx = _Ctx(m)
    if prof != "none":
        gen = explore.PROFILES[prof](rng, ctx, job.get("profile_opt", {}))
    repoke = [(int(a, 16), bytes.fromhex(h)) for a, h in job.get("repoke", ())]
    late = [(int(n), int(a, 16), bytes.fromhex(h)) for n, a, h in job.get("late_pokes", ())]
    mhp = [(int(n), int(pc)) for n, pc in job.get("monster_hp", ())]
    script_in = inp.InputSource.from_file(rpath(job["inputs"])) if job.get("inputs") else None
    gen2 = None
    if job.get("pad2"):                    # second controller (worker started with port2)
        gen2 = explore.PROFILES[job["pad2"]](random.Random(job.get("seed", 1) + 7), _Ctx(m), {})
    st = {"fired": None if script else 0, "maps": [], "pending": 0, "last_map": None, "mapframes": {}, "idle": {}}
    input_after = int(job.get("input_after", 0))

    def on_frame(m, f):
        if st.get("crash") is None:
            # cover2: a run that went wild (program counter in the bank-0 header/vectors,
            # where the crashed boss runs ended up spinning) ends here; its result says so and
            # its coverage chunk must be left out of the merge
            c = m.cpu()
            if c.K == 0 and c.PC >= 0xFF00:
                st["crash"] = "%d:%02X%04X" % (f, c.K, c.PC)
                return True
        w = m.wram()
        mp = w[0xDC] | ((w[0xDD] & 1) << 8)
        if w[0x100:0x104] == FIELD_NMI_STUB and mp != st["last_map"]:
            st["last_map"] = mp
            st["maps"].append((f, mp))
        if w[0xFF]:
            st["pending"] += 1
        if field_idle(w):                  # a map counts as reached once the field is idle in it
            st["idle"].setdefault(mp, f)
        if st["fired"] is None and field_idle(w):
            for i, v in enumerate(script):
                m.write(W + RAM_SCRIPT + i, v)
            m.write(W + 0xD1, RAM_SCRIPT & 0xFF)
            m.write(W + 0xD2, RAM_SCRIPT >> 8)
            m.write(W + 0xD3, 0x7E)
            m.write(W + 0xD4, 0)
            m.write(W + 0xD5, 0)
            m.write(W + 0xD0, 1)
            st["fired"] = f
        if st["fired"] is not None:
            for a, b in repoke:
                for i, v in enumerate(b):
                    m.write(a + i, v)
            for n, a, b in late:
                if f == st["fired"] + n:
                    for i, v in enumerate(b):
                        m.write(a + i, v)
            for n, pc in mhp:
                if f == st["fired"] + n:
                    for s_ in range(3, 16):
                        o = 0xE000 + 0x200 * s_
                        hp = w[o + 0x182] | w[o + 0x183] << 8
                        if w[o] and not (w[o] & 0x80) and hp:
                            v = max(1, (w[o + 0x184] | w[o + 0x185] << 8) * pc // 100)
                            m.write(W + o + 0x182, v & 0xFF)
                            m.write(W + o + 0x183, v >> 8)
        if on_frame_extra:
            on_frame_extra(m, f, w)
        mask = None
        if script_in is not None:
            mask, _ = script_in.next(None)
        if mask is None:
            mask = 0
            if gen is not None and st["fired"] is not None and f >= st["fired"] + input_after:
                mask = next(gen)
        m.set_input(inp.mask_to_names(mask))
        if gen2 is not None and st["fired"] is not None:
            m.set_input(inp.mask_to_names(next(gen2)), port=1)

    try:
        m.run(on_frame, int(job["frames"]), timeout=timeout)
    finally:
        if tracer:
            tracer.end(m)
    w = m.wram()
    return {"id": job["id"], "fired": st["fired"], "maps": ["%d:%03X" % t for t in st["maps"]][:64],
            "end_map": "%03X" % (w[0xDC] | ((w[0xDD] & 1) << 8)), "nmi": w[0x100:0x104].hex(),
            "pending_frames": st["pending"], "wall": round(getattr(m, "wall", 0), 2),
            "idle_maps": ["%03X" % k for k, _ in sorted(st["idle"].items(), key=lambda t: t[1])],
            "vm_end": w[0xD0], **({"crash": st["crash"]} if st.get("crash") else {}), **({"casts": ctx.castlog} if ctx.castlog else {})}


class _Ctx:
    """The context object explore.py profiles expect (only `explore` reads it)."""
    def __init__(self, m):
        self.m = m
        self.pos = (0, 0)
        self.visits = {}
        self.cell_of = lambda x, y: (x // 32, y // 32)
        self.castlog = []           # profiles2.cast2: (character, spirit, spell, menu ok)
