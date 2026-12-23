"""Secret of Mana for the emulator tools (toolkit/snesdis/emu/game.py, game.toml [plugins] emulator).

**How an action is started** -- by the event VM itself, so the game's own code does the work:
a short VM script is written to WRAM `$7E:0140` (below the field engine's stack, which stays in
`$01B6-$01FF`), and on the first frame where the field is idle (`nmiVector` holds the field NMI
trampoline `jml $00:C0A8`, VM state `$D0` = 0, no map change pending in `$FF`, `$E8` bit 2 clear)
the script pointer `$D1-$D3` is pointed at it, the triggering actor `$D4` set to the hero (0) and
`$D0` set to 1 (running). The next `Event_Update` fetches the script:

    {"warp": 18}       `18+(n>>8) n&$FF`, `00`   (Event_OpWarp -> Event_Trigger $800+n: the door
                       record, Camera_SaveStateAndBackup, $FF = $40; the field loop then runs the
                       door transition and Map_Load)
    {"event": 0x123}   `10+(n>>8) n&$FF`          (Event_OpJump -> Event_Trigger n: the script
                       table lookup; the VM continues in the ROM script), n = $000-$7FF
    {"trigger": 0xC05} any Event_Trigger id: below $800 as event; $800+ as warp; $C00+ `1C id&$FF`;
                       $D00+ `1D id&$3F` (spots)
    {"script": "2B01..00"}   raw event VM bytes (at most 32)

**Job field** `"monster_hp": [[1500, 50], ...]`: N frames after the action fired, set the hp of every
live monster actor (slots 3-15, slotState set, hp > 0) to that percent of its hpMax (at least 1).

**Requirements** beside the generic ones:

    {"door": 18}                 the field ran in the map door record 18 leads to
    {"map": "0D3"}               the field ran in map $0D3
    {"event": 1024}              event script $400 was started: its first byte was fetched
    {"actor": "57"}              an actor of type $57 was live in one of slots 3-15
                                 ("00-56": of any type in that range)
    {"cast": [2, "26"]}          actor slot 2 had an effect running with spellId $26
    {"cast": ["party", "any"]}   one of slots 0-2 had one running with any spellId but 0
    {"input2": true}             a button of the second pad was down in the game's own pad word for
                                 controller 2 or 3

The tables (doors, event scripts) are read from the ROM that runs. `event` looks at the whole run,
the others at the frames after the action fired.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.append(HERE)

import play                     # noqa: E402
import play2                    # noqa: E402
from snesdis.emu.game import EmuGame, Requirement    # noqa: E402

W = 0x7E0000
RAM_SCRIPT = 0x0140
FIELD_NMI = 0xC0C0A8                     # its trampoline at $0100 is jml $00:C0A8
MAP_DOORS = 0xC83000                     # Map_Doors, 4 bytes a record: word & $1FF = map number
EVENT_SCRIPTS = (0xC90000, 0xCA0000)     # EventScripts_Low / _High: 16-bit pointers, bank of the table
CDL_DATA = 2
PAD2_WORDS = range(0x44, 0x48)            # joypadHeld of controllers 2 and 3


def room(w):
    return w[0xDC] | (w[0xDD] & 1) << 8


def action_script(action):
    """Event VM bytes for a job action."""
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


class InMap(Requirement):
    def __init__(self, door):
        self.door = door

    def prepare(self, v, rom, image):
        if not self.door:
            return {"map": int(v, 16)}
        o = image(MAP_DOORS) + 4 * int(v)
        return {"map": (rom[o] | rom[o + 1] << 8) & 0x1FF}

    def frame(self, it, w):
        return GAME.field_runs(w) and room(w) == it["map"]


class EventStarted(Requirement):
    def prepare(self, v, rom, image):
        t = EVENT_SCRIPTS[int(v) >> 10 & 1]
        o = image(t) + 2 * (int(v) & 0x3FF)
        return {"off": image(t) & 0xFF0000 | rom[o] | rom[o + 1] << 8}

    def finish(self, it, cdl):
        return bool(cdl[it["off"]] & CDL_DATA)


class ActorLive(Requirement):
    def prepare(self, v, rom, image):
        lo, _, hi = v.partition("-")
        return {"types": range(int(lo, 16), int(hi or lo, 16) + 1)}

    def frame(self, it, w):
        return any(w[o] and not w[o] & 0x80 and w[o + 0x180] in it["types"] for o in range(0xE600, 0x10000, 0x200))


class SpellCast(Requirement):
    def prepare(self, v, rom, image):
        return {"slots": (0, 1, 2) if v[0] == "party" else (int(v[0]),),
                "spells": range(1, 0x100) if v[1] == "any" else (int(v[1], 16),)}

    def frame(self, it, w):
        return any(w[o] and w[o + 0x60] and w[o + 0x170] in it["spells"] for o in (0xE000 + 0x200 * n for n in it["slots"]))


class SecondPad(Requirement):
    def frame(self, it, w):
        return any(w[a] for a in PAD2_WORDS)


class SecretOfMana(EmuGame):
    sources = ("tools/game/play.py", "tools/game/play2.py")
    profiles = {**play.PROFILES, **play2.PROFILES}
    reactive = ("explore",)
    default_profile = "explore"
    requirements = {"door": InMap(True), "map": InMap(False), "event": EventStarted(), "actor": ActorLive(),
                    "cast": SpellCast(), "input2": SecondPad()}
    job_fields = ("monster_hp",)
    wild_from = 0xFF00                       # where crashed boss fights ended up spinning

    # The job start states (docs/emulator-harness.md, "States used"): event numbers, event VM bytes, WRAM pokes.
    boot = (("tools/emu/inputs/sword.inp", ("bushes_cut",)),)
    recipes = (
        ("party3", "bushes_cut", (
            "event:040", "event:041",                    # the girl and the sprite join (naming screens)
            "frames:60")),
        ("party3w", "party3", (
            # give_item $80 + 9t for the eight weapon types, each followed by op_1F $08; restore $44
            "script:1E801F081E891F081E921F081E9B1F081EA41F081EAD1F082F4400",
            "script:1EB61F081EBF1F082F4400",
            "script:1E401E411E421E431E441E451E461E471E481E491E4A1E4B1E4C00",   # give_item $40-$4C
            "frames:60")),
        ("partyF", "party3w", (
            "poke:7EE182=E703E703", "poke:7EE1C0=88888888",              # hp / hpMax 999, weapon levels 8
            "poke:7EE382=E703E703", "poke:7EE3C0=88888888",
            "poke:7EE582=E703E703", "poke:7EE5C0=88888888",
            "poke:7EE386=6363", "poke:7EE586=6363",                      # MP 99
            "poke:7EE3C4=88888888", "poke:7EE5C4=88888888",              # magic levels 8
            "poke:7EE3C8=3838383838383838", "poke:7EE5C8=0707070707070707",   # every spell known
            "poke:7ECC6A=3F420F",                                        # gold 999,999
            "frames:60")),
        ("party3w_saved", "party3w", (
            # event VM `1F 06 00`: the save screen, confirmed with the defaults, so the game is
            # saved and the battery RAM in the state holds a used slot (a later save overwrites it)
            "script:1F0600",
            "frames:30")),
    )
    # pressed one every 12 frames while an event runs: A / B confirm text and choices (default
    # option), B also enters a letter on the naming screen, Start leaves it
    confirm = ("A", "B", "A", "B", "B", "Start")

    selftest = {
        "pad": (1000, 1300),                                     # Start at the title screen
        "play": ("tools/emu/inputs/play_blind.inp", 19649, 8200),      # script, frames, savestate after frame
        "play_quick": ("tools/emu/inputs/play_blind.inp", 9000, 7700),
        # Joypad_ReadMultitapPort2 runs with a multitap only, once Start is pressed at the title
        "multitap": ("CF:FF2A", 1000, 1300),
        # requirements on the savestate of the check above: (action, met, not met)
        "require": ((({"warp": 18}),
                     [{"exec": "C1:EB07"}, {"exec": ["C1:EB07", "C1:E77B"]}, {"door": 18}, {"map": "017"},
                      {"ram": [["7E00DC", "FF", "17"], ["7E00DD", "01", "00"]], "from": 10}],
                     [{"exec": "C1:1ED4"}, {"exec": ["C1:EB07", "C1:1ED4"]}, {"door": 903}, {"map": "1FE"}, {"event": 0x23},
                      {"actor": "57"}, {"cast": [0, "26"]}, {"ram": [["7E00DC", "FF", "80"]], "from": 10}, {"input2": True}]),
                    ({"event": 0x23}, [{"event": 0x23}], [])),
    }

    def __init__(self):
        self.nmi = FIELD_NMI & 0xFFFF
        self.stub = b""
        self.use_rom(None, None)

    def use_rom(self, rom_path, shift_map):
        """The trampoline at $0100 jumps to where the ROM has the field NMI handler."""
        n = FIELD_NMI & 0xFFFF
        if shift_map is not None:
            img = shift_map.image(FIELD_NMI)
            if img is None or (img >> 16) != 0:
                raise ValueError("C0:C0A8 does not map into bank C0 in the shift map of %s" % rom_path)
            n = img & 0xFFFF
        self.nmi = n
        self.stub = bytes([0x5C, n & 0xFF, n >> 8, 0x00])

    def describe_rom(self):
        return "field NMI handler at $00:%04X" % self.nmi if self.nmi != FIELD_NMI & 0xFFFF else ""

    # ---- the field
    def field_runs(self, w):
        """The field loop runs and no map change is under way (an event may be running)."""
        return w[0x100:0x104] == self.stub and not w[0xE8] & 4

    def ready(self, w):
        """The field loop runs and nothing is pending."""
        return (w[0x100:0x104] == self.stub and w[0xD0] == 0 and w[0xFF] == 0
                and not (w[0xE8] & 4) and w[0x52] == 0)

    def settled(self, w):
        return self.ready(w) and w[0x48] == 0

    def room(self, w):
        return room(w)

    # ---- actions
    def compile_action(self, action):
        return action_script(action)

    def start(self, m, script):
        for i, v in enumerate(script):
            m.write(W + RAM_SCRIPT + i, v)
        m.write(W + 0xD1, RAM_SCRIPT & 0xFF)
        m.write(W + 0xD2, RAM_SCRIPT >> 8)
        m.write(W + 0xD3, 0x7E)
        m.write(W + 0xD4, 0)
        m.write(W + 0xD5, 0)
        m.write(W + 0xD0, 1)

    def step_action(self, kind, arg):
        """mkstate.py steps: event:NNN, warp:NNN (hex numbers), script:HEX."""
        return {"event": int(arg, 16)} if kind == "event" else {"warp": int(arg, 16)} if kind == "warp" else \
            {"script": arg} if kind == "script" else None

    # ---- one job
    def new_run(self, job):
        return {"maps": [], "pending": 0, "last": None, "idle": {},
                "hp": [(int(n), int(pc)) for n, pc in job.get("monster_hp", ())]}

    def watch(self, st, w, f):
        mp = room(w)
        if w[0x100:0x104] == self.stub and mp != st["last"]:
            st["last"] = mp
            st["maps"].append((f, mp))
        if w[0xFF]:
            st["pending"] += 1
        if self.ready(w):                  # a map counts as reached once the field is idle in it
            st["idle"].setdefault(mp, f)

    def job_frame(self, m, st, job, w, rel):
        for n, pc in st["hp"]:
            if rel == n:
                for s in range(3, 16):
                    o = 0xE000 + 0x200 * s
                    hp = w[o + 0x182] | w[o + 0x183] << 8
                    if w[o] and not (w[o] & 0x80) and hp:
                        v = max(1, (w[o + 0x184] | w[o + 0x185] << 8) * pc // 100)
                        m.write(W + o + 0x182, v & 0xFF)
                        m.write(W + o + 0x183, v >> 8)

    def result(self, st, w):
        return {"maps": ["%d:%03X" % t for t in st["maps"]][:64], "end_map": "%03X" % room(w), "nmi": w[0x100:0x104].hex(),
                "pending_frames": st["pending"], "idle_maps": ["%03X" % k for k, _ in sorted(st["idle"].items(), key=lambda t: t[1])],
                "vm_end": w[0xD0]}

    def lint_job(self, j):
        out, act, req = [], j.get("action") or {}, j.get("require") or []
        t = act.get("trigger", -1)
        for k, n in (("door", act.get("warp", t - 0x800 if 0x800 <= t < 0xC00 else None)),
                     ("event", act.get("event", t if 0 <= t < 0x800 else None))):
            if n is not None and any(k in r for r in req) and not any(r.get(k) == n for r in req):
                out.append("its %s requirement is not the one its action asks for (%d)" % (k, n))
        if any("input2" in r for r in req) and not j.get("pad2"):
            out.append("requires input2 without pad2")
        return out


GAME = SecretOfMana()
