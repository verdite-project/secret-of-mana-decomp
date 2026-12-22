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
     "pad2": "blind",               random input on a second pad (seed + 7); it reaches the game
                                    only when something is plugged into port 2 (batch.py
                                    --port2, or the job's own "port2" in jobcmp.py)
     "port2": "pad" | "multitap",   what jobcmp.py plugs into controller port 2 for this job
                                    (mesen.Mesen port2); without it the port is empty
     "hooks": [{...}, ...],         WRAM writes or copies at frames counted from the action,
                                    with conditions on live RAM (see run_hooks below; forced)
     "repoke": [["7EE182", "E703"], ...],   WRAM writes repeated every frame after the action
                                    fired (keep the party alive in boss fights)
     "late_pokes": [[600, "7EE782", "0100"], ...]}   WRAM writes once, N frames after the action
                                    fired (lower a boss's hp so it reaches its last
                                    phases and its death); both make a job `forced`
     "monster_hp": [[1500, 50], ...],   N frames after the action fired, set the hp of every
                                    live monster actor (slots 3-15, slotState set, hp > 0) to
                                    that percent of its hpMax (at least 1) (forced)
     "require": [{...}, ...],       what the run must have done for the job to count: the map
                                    reached, the event script started, the instructions
                                    executed, ... (class Require below; checked by jobcmp.py)
     "note": "..."}                 what the job is, where its name says something else; not used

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
import json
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


def use_rom(rom_path, shift_map=None):
    """Set the field NMI trampoline that field_idle() looks for to the one of this ROM.

    In a shifted build (tools/build.py --shift) the field NMI handler C0:C0A8 has moved, and
    the trampoline at $0100 jumps to its new address. The address is taken from the build's
    shift map, by default shift-map.tsv beside the ROM; a ROM without one (baserom.sfc, a
    MATCH build) keeps $00:C0A8. Returns the handler's 16-bit address."""
    if shift_map is None:
        p = os.path.join(os.path.dirname(os.path.abspath(rom_path)), "shift-map.tsv")
        shift_map = p if os.path.exists(p) else None
    n = 0xC0A8
    if shift_map:
        import wramptr
        img = wramptr.ShiftMap(shift_map).image(0xC0C0A8)
        if img is None or (img >> 16) != 0:
            raise ValueError("C0:C0A8 does not map into bank C0 in %s" % shift_map)
        n = img & 0xFFFF
    global FIELD_NMI_STUB
    FIELD_NMI_STUB = bytes([0x5C, n & 0xFF, n >> 8, 0x00])
    return n


def _hex_tests(conds):
    return [(int(a, 16), int(mk, 16), int(v, 16)) for a, mk, v in conds]


def parse_hooks(job):
    """job["hooks"]: a list of RAM hooks, run every frame from the frame the action fired
    (frame 0 when the job has no action), after the job's repoke / late_pokes / monster_hp
    writes and before the frame's input is set. Fields of one hook (rel = frames since the
    action fired):

        "at": 0, "until": 10**9    run while at <= rel <= until
        "every": 1                 ... on every n-th frame of that span, counted from "at"
        "if": [[addr, mask, value], ...]     run only when every (byte & mask) == value
        "stop": [[addr, mask, value], ...]   when all of these hold, the hook ends for good
                                   (tested before "if"; it does not run in that frame)
        "once": true               end after the first frame it ran
        and what it does (any of):
        "write": [addr, hex]       write the bytes
        "copy": [dst, src, add(, mask)]  16-bit: word(dst) = (word(src) + add) & mask
        "copy8": [dst, src, add]   8-bit: byte(dst) = byte(src) + add

    Addresses are 24-bit hex strings (7E0128), masks and values hex bytes, add a signed
    integer, mask a hex word (default FFFF)."""
    out = []
    for x in job.get("hooks", ()):
        h = {"at": int(x.get("at", 0)), "until": int(x.get("until", 10 ** 9)), "every": int(x.get("every", 1)),
             "if": _hex_tests(x.get("if", ())), "stop": _hex_tests(x.get("stop", ())), "once": bool(x.get("once")),
             "done": False, "write": None, "copy": None, "copy8": None}
        if "write" in x:
            h["write"] = (int(x["write"][0], 16), bytes.fromhex(x["write"][1]))
        if "copy" in x:
            c = x["copy"]
            h["copy"] = (int(c[0], 16), int(c[1], 16), int(c[2]), int(c[3], 16) if len(c) > 3 else 0xFFFF)
        if "copy8" in x:
            c = x["copy8"]
            h["copy8"] = (int(c[0], 16), int(c[1], 16), int(c[2]))
        out.append(h)
    return out


def run_hooks(m, hooks, rel):
    """One frame of parse_hooks() hooks, rel frames after the action fired."""
    def holds(tests):
        return all((m.read(a) & mk) == v for a, mk, v in tests)
    for h in hooks:
        if h["done"] or rel < h["at"] or rel > h["until"] or (rel - h["at"]) % h["every"]:
            continue
        if h["stop"] and holds(h["stop"]):
            h["done"] = True
            continue
        if h["if"] and not holds(h["if"]):
            continue
        if h["write"]:
            a, b = h["write"]
            for i, v in enumerate(b):
                m.write(a + i, v)
        if h["copy"]:
            d, s, add, mask = h["copy"]
            v = ((m.read(s) | m.read(s + 1) << 8) + add) & mask
            m.write(d, v & 0xFF)
            m.write(d + 1, (v >> 8) & 0xFF)
        if h["copy8"]:
            d, s, add = h["copy8"]
            m.write(d, (m.read(s) + add) & 0xFF)
        if h["once"]:
            h["done"] = True


MAP_DOORS = 0xC83000                     # Map_Doors, 4 bytes a record: word & $1FF = map number
EVENT_SCRIPTS = (0xC90000, 0xCA0000)     # EventScripts_Low / _High: 16-bit pointers, bank of the table
CDL_CODE, CDL_DATA = 1, 2
PAD2_WORDS = range(0x44, 0x48)            # joypadHeld of controllers 2 and 3


def _rom_off(addr):
    return addr & 0x3FFFFF


class Require:
    """job["require"]: what a run must have done to be the test its job claims to be. A list of
    dicts, one requirement each (plus an optional "why" text); every one must be met. An address
    is one of the original ROM ("C1:1ED4"); on a moved ROM the byte is looked up through that
    ROM's shift map, and tables (doors, event scripts) are read from the ROM that runs.

        {"exec": "C1:1ED4"}          the instruction at the address was executed (a list: all of
                                     them), by the emulator's code/data log
        {"not_exec": "C1:1ED4"}      it was not (a list: none of them): a job that shows a test refusing
        {"door": 18}                 the field ran in the map door record 18 leads to
        {"map": "0D3"}               the field ran in map $0D3
        {"event": 1024}              event script $400 was started: its first byte was fetched
        {"actor": "57"}              an actor of type $57 was live in one of slots 3-15
                                     ("00-56": of any type in that range)
        {"cast": [2, "26"]}          actor slot 2 had an effect running with spellId $26
        {"cast": ["party", "any"]}   one of slots 0-2 had one running with any spellId but 0
        {"ram": [[addr, mask, value], ...], "from": 0, "until": 10**9}
                                     (byte & mask) == value for all of them at one frame end,
                                     from / until counted from the action
        {"input2": true}             a button of the second pad was down in the game's own pad
                                     word for controller 2 or 3

    door, map, actor, cast, ram and input2 look at the frames after the action fired; exec, not_exec
    and event at the whole run (nothing the job aims at runs in the few frames before)."""

    KINDS = ("exec", "not_exec", "door", "map", "event", "actor", "cast", "ram", "input2")

    def __init__(self, reqs, rom, shift_map=None):
        """rom: the ROM's bytes; shift_map: path of its shift map (None: the original)."""
        self.items = []
        image = _rom_off
        if shift_map:
            import wramptr
            sm = wramptr.ShiftMap(shift_map)

            def image(a):
                n = sm.image(a)
                if n is None:
                    raise ValueError("%06X is not in %s" % (a, shift_map))
                return _rom_off(n)
        for r in reqs or ():
            kind = [k for k in self.KINDS if k in r]
            extra = set(r) - set(self.KINDS) - {"why", "from", "until"}
            if len(kind) != 1 or extra or (set(r) & {"from", "until"} and kind != ["ram"]):
                raise ValueError("bad requirement %r" % (r,))
            k = kind[0]
            v = r[k]
            it = {"kind": k, "text": self.text(r), "met": False}
            if k in ("exec", "not_exec"):
                it["offs"] = [image(int(a.replace(":", ""), 16)) for a in ([v] if isinstance(v, str) else v)]
            elif k == "door":
                o = image(MAP_DOORS) + 4 * int(v)
                it["map"] = (rom[o] | rom[o + 1] << 8) & 0x1FF
            elif k == "map":
                it["map"] = int(v, 16)
            elif k == "event":
                t = EVENT_SCRIPTS[int(v) >> 10 & 1]
                o = image(t) + 2 * (int(v) & 0x3FF)
                it["off"] = _rom_off(t & 0xFF0000 | rom[o] | rom[o + 1] << 8)
            elif k == "actor":
                lo, _, hi = v.partition("-")
                it["types"] = range(int(lo, 16), int(hi or lo, 16) + 1)
            elif k == "cast":
                it["slots"] = (0, 1, 2) if v[0] == "party" else (int(v[0]),)
                it["spells"] = range(1, 0x100) if v[1] == "any" else (int(v[1], 16),)
            elif k == "ram":
                it["tests"] = [(a - W, mk, x) for a, mk, x in _hex_tests(v)]
                it["from"], it["until"] = int(r.get("from", 0)), int(r.get("until", 10 ** 9))
            self.items.append(it)

    @staticmethod
    def text(r):
        return " ".join("%s=%s" % (k, r[k] if isinstance(r[k], (str, int)) else json.dumps(r[k]))
                        for k in r if k != "why")

    def frame(self, w, rel):
        """One frame end, rel frames after the action fired; w = WRAM bytes."""
        for it in self.items:
            if it["met"]:
                continue
            k = it["kind"]
            if k in ("door", "map"):
                it["met"] = field_runs(w) and (w[0xDC] | (w[0xDD] & 1) << 8) == it["map"]
            elif k == "actor":
                it["met"] = any(w[o] and not w[o] & 0x80 and w[o + 0x180] in it["types"]
                                for o in range(0xE600, 0x10000, 0x200))
            elif k == "cast":
                it["met"] = any(w[o] and w[o + 0x60] and w[o + 0x170] in it["spells"]
                                for o in (0xE000 + 0x200 * n for n in it["slots"]))
            elif k == "ram":
                it["met"] = (it["from"] <= rel <= it["until"]
                             and all(w[a] & mk == v for a, mk, v in it["tests"]))
            elif k == "input2":
                it["met"] = any(w[a] for a in PAD2_WORDS)

    def finish(self, cdl):
        """After the run, with the emulator's code/data log of it. Returns the texts of the
        requirements that were not met."""
        for it in self.items:
            if it["kind"] == "exec":
                miss = [i for i, o in enumerate(it["offs"]) if not cdl[o] & CDL_CODE]
                it["met"] = not miss
                if miss and len(it["offs"]) > 1:
                    it["text"] += " (not executed: number %s)" % ", ".join(str(i + 1) for i in miss)
            elif it["kind"] == "not_exec":
                it["met"] = not any(cdl[o] & CDL_CODE for o in it["offs"])
            elif it["kind"] == "event":
                it["met"] = bool(cdl[it["off"]] & CDL_DATA)
        return [it["text"] for it in self.items if not it["met"]]


def field_runs(w):
    """w = WRAM bytes. True when the field loop runs and no map change is under way (an event
    may be running)."""
    return w[0x100:0x104] == FIELD_NMI_STUB and not w[0xE8] & 4


def field_idle(w):
    """w = WRAM bytes. True when the field loop runs and nothing is pending."""
    return (w[0x100:0x104] == FIELD_NMI_STUB and w[0xD0] == 0 and w[0xFF] == 0
            and not (w[0xE8] & 4) and w[0x52] == 0)


def run_job(m, job, tracer=None, timeout=600, on_frame_extra=None, require=None):
    """Run one job on an already loaded emulator (mesen.Mesen). Returns a result dict.

    require: a Require object, shown every frame end from the one after the action fired; the caller
    calls its finish() with the code/data log.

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
    hooks = parse_hooks(job)
    script_in = inp.InputSource.from_file(rpath(job["inputs"])) if job.get("inputs") else None
    gen2 = None
    if job.get("pad2"):                    # second controller (worker started with port2)
        gen2 = explore.PROFILES[job["pad2"]](random.Random(job.get("seed", 1) + 7), _Ctx(m), {})
    st = {"fired": None if script else 0, "maps": [], "pending": 0, "last_map": None, "mapframes": {}, "idle": {}}
    input_after = int(job.get("input_after", 0))

    def on_frame(m, f):
        if st.get("crash") is None:
            # A run that went wild (program counter in the bank-0 header/vectors,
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
        if require is not None and st["fired"] is not None:
            require.frame(w, f - st["fired"])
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
            if hooks:
                run_hooks(m, hooks, f - st["fired"])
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
