"""profiles2.py -- more seeded input profiles for jobs.py.

Registered into explore.PROFILES when jobs.py imports this module:

    cast2   reactive spell caster: every (character, spirit, spell) of opt["chars"] (default
            1, 2) x opt["spirits"] (default all) x opt["spells"] (0-2), seeded order, then
            `fight`. Polls the ring menu variables every frame instead of waiting fixed times.
    fight   walks to the nearest live monster (actor slots 3-15 with slotState set and hp > 0)
            and attacks: plain swings, charged swings (hold B until the gauge reaches
            opt["charge"] levels, default random 0-max), now and then a spell (cast2 step) and
            a character switch (Select). Without a monster it wanders.
    items   uses each inventory item (item ring, entries 0..n) on the default target, then fight.
    weapons, fly, drum   see their docstrings.
    menu    random buttons held 6-10 frames, 10-40 frames apart (menus that poll the pad slowly).
    idle    no input; unlike "none" it can be a phase of `seq`.
    chest   `fight`, but first walks to the nearest chest actor (type opt["chest_type"], $EA)
            and presses A facing it.
    castall cast2 with the target "all" when the spell offers it (opt["all"] = share of casts).
    seq     opt["phases"] = [[profile, frames, opt], ...], one after another.
    press   opt["keys"] = [[buttons, hold, gap], ...], repeated opt["rounds"] times.

RAM used (ringmenu / engine names): ringRunning $1826, ringAnimState $1812, ringStepActive
$1807, ringCharacter $1808, ringIndex $1809, ringEntryCount $180B, ringSelectedIndex $1835,
ringModeFlags $1803; Actor slots $7E:E000 + $200 n: slotState +0, xPos +2, yPos +4, effectState
+$60, chargeGauge +$1A, hp +$182, controllerMask +$2C.
"""
import random

from inputs import BIT, parse_buttons

W = 0x7E0000


def _hold(mask, n):
    for _ in range(n):
        yield mask


def _press(mask, n=3, gap=6):
    yield from _hold(mask, n)
    yield from _hold(0, gap)


class _R:
    def __init__(self, m):
        self.m = m
        self.w = None

    def b(self, a):
        return self.m.read(W + a)

    def wd(self, a):
        return self.m.read(W + a) | (self.m.read(W + a + 1) << 8)


def _ring_ready(r):
    # ringAnimState idle ($1807 stays set until the next press: not usable)
    return r.wd(0x1812) == 0


def _wait(r, cond, n):
    for _ in range(n):
        if cond():
            return True
        yield 0
    return cond()


def _select(r, e):
    """Rotate the shown ring until ringSelectedIndex = e mod ringEntryCount (short way)."""
    for _ in range(10):
        n = max(r.b(0x180B), 1)
        cur, want = r.b(0x1835), e % n
        if cur == want:
            return
        up = (want - cur) % n
        yield from _press(BIT["Left" if up <= n - up else "Right"], 2, 2)
        yield from _wait(r, lambda: _ring_ready(r) and r.b(0x1835) != cur, 30)
        yield from _hold(0, 2)


def _confirm_target(r):
    """After the entry is picked: confirm the default target while ringModeFlags bit 5 (target
    choice, which runs after ringRunning has dropped) is set. True if a target was confirmed
    or none was asked for."""
    seen = False
    for _ in range(12):
        ok = yield from _wait(r, lambda: (r.b(0x1803) & 0x20) or (r.wd(0x1826) == 0 and not seen), 30)
        if r.b(0x1803) & 0x20:
            seen = True
            yield from _press(BIT["B"], 2, 6)
            continue
        break
    return True


def cast_one(r, c, sp, k, log=None, settle=240):
    """One cast through the ring menu: character c (0-2), spirit entry sp, spell entry k."""
    if r.wd(0x1826) == 0:
        yield from _press(BIT["X"], 2, 2)
        yield from _wait(r, lambda: r.wd(0x1826) != 0, 40)
    yield from _wait(r, lambda: _ring_ready(r), 80)
    for _ in range(4):
        if r.b(0x1808) == c:
            break
        yield from _press(BIT["X"], 2, 2)
        yield from _wait(r, lambda: _ring_ready(r), 60)
    for _ in range(8):
        if r.b(0x1809) == 1:
            break
        yield from _press(BIT["Down"], 2, 2)
        yield from _wait(r, lambda: _ring_ready(r), 60)
    ok = False
    if r.b(0x1809) == 1 and r.b(0x1808) == c:
        yield from _select(r, sp)
        yield from _press(BIT["B"], 2, 2)
        yield from _wait(r, lambda: (r.b(0x1803) & 0x80) and _ring_ready(r), 60)
        if r.b(0x1803) & 0x80:
            yield from _select(r, k)
            yield from _press(BIT["B"], 2, 2)
            ok = yield from _confirm_target(r)
    for _ in range(4):                           # leave whatever is still open
        if r.wd(0x1826) == 0:
            break
        yield from _press(BIT["Y"], 2, 2)
        yield from _wait(r, lambda: r.wd(0x1826) == 0, 30)
    # the cast has begun when the caster's effectState is set: its spellId is then current
    began = yield from _wait(r, lambda: r.b(0xE000 + 0x200 * c + 0x60) != 0, 40)
    if log is not None:
        log.append((c, sp, k, ok, r.b(0xE000 + 0x200 * c + 0x170) if began else -1))
    # let the spell play out: until no party member has an effect running (or settle frames)
    yield from _hold(0, 20)
    yield from _wait(r, lambda: all(r.b(0x0060 + 0xE000 + 0x200 * s) == 0 for s in range(3)), settle)


def profile_cast2(rng, ctx, opt):
    r = _R(ctx.m)
    combos = [tuple(t) for t in opt["combos"]] if "combos" in opt else \
        [(c, sp, k) for c in opt.get("chars", (1, 2)) for sp in opt.get("spirits", range(8))
         for k in opt.get("spells", range(3))]
    rng.shuffle(combos)
    log = getattr(ctx, "castlog", None)
    for _ in range(opt.get("rounds", 1)):
        for c, sp, k in combos:
            yield from cast_one(r, c, sp, k, log)
    yield from profile_fight(rng, ctx, opt)


def _monsters(r):
    out = []
    for s in range(3, 16):
        base = 0xE000 + 0x200 * s
        if base + 0x200 > 0x10000:
            break
        if r.b(base) and not (r.b(base) & 0x80) and r.wd(base + 0x182) > 0:
            out.append((r.wd(base + 2), r.wd(base + 4), s))
    return out


def _leader(r):
    """Slot of the character pad 1 drives (controllerMask bit 0), default 0."""
    for s in range(3):
        if r.wd(0xE000 + 0x200 * s + 0x2C) & 1:
            return s
    return 0


def profile_fight(rng, ctx, opt):
    r = _R(ctx.m)
    spells = opt.get("fight_cast", 0.08)
    while True:
        mons = _monsters(r)
        x = rng.random()
        if x < 0.04:
            yield from _press(BIT["Select"], 3, 20)
            continue
        if x < 0.04 + spells:
            c, sp, k = rng.choice(opt.get("chars", (1, 2))), rng.randrange(8), rng.randrange(3)
            yield from cast_one(r, c, sp, k, None, 160)
            continue
        if not mons:
            d = rng.choice(["Up", "Down", "Left", "Right", "Up+Left", "Down+Right"])
            yield from _hold(parse_buttons(d), rng.randint(20, 60))
            if rng.random() < 0.3:
                yield from _press(BIT["B"], 3, 20)
            continue
        ls = _leader(r)
        hx, hy = r.wd(0xE000 + 0x200 * ls + 2), r.wd(0xE000 + 0x200 * ls + 4)
        mx, my, _ = min(mons, key=lambda t: abs(t[0] - hx) + abs(t[1] - hy))
        dx, dy = mx - hx, my - hy
        if dx > 0x8000:
            dx -= 0x10000
        if dy > 0x8000:
            dy -= 0x10000
        if abs(dx) > 28 or abs(dy) > 28:
            d = ""
            if dy < -12:
                d = "Up"
            elif dy > 12:
                d = "Down"
            if dx < -12:
                d = (d + "+" if d else "") + "Left"
            elif dx > 12:
                d = (d + "+" if d else "") + "Right"
            m = parse_buttons(d) if d else 0
            moved = 0
            p0 = (hx, hy)
            for _ in range(rng.randint(8, 24)):
                yield m
            if (r.wd(0xE000 + 0x200 * ls + 2), r.wd(0xE000 + 0x200 * ls + 4)) == p0:   # blocked
                yield from _hold(parse_buttons(rng.choice(["Up", "Down", "Left", "Right"])), rng.randint(10, 40))
                if rng.random() < 0.3:
                    yield from _press(BIT[rng.choice(["B", "A"])], 3, 12)
            continue
        # in reach: face the monster and attack
        face = ("Right" if dx > 0 else "Left") if abs(dx) > abs(dy) else ("Down" if dy > 0 else "Up")
        yield from _hold(parse_buttons(face), 2)
        if rng.random() < opt.get("charge_rate", 0.35):
            lv = opt.get("charge", None)
            lv = rng.randint(1, 8) if lv is None else lv
            base = 0xE000 + 0x200 * ls
            for _ in range(60 * (lv + 1)):           # hold B until the gauge reaches level lv
                yield BIT["B"]
                if r.b(base + 0x1B) >= lv:
                    break
            yield from _hold(0, 40)
        else:
            yield from _press(BIT["B"], 3, rng.randint(14, 30))


def ring_pick(r, ring, e, c=0, equip=False):
    """Open the ring menu, show character c's ring `ring`, pick entry e, confirm the default
    target, close the menu. equip: press B on the entry a second time while it is marked as
    picked (ringModeFlags $1803 bit 6): an equipment ring only marks a free entry at the first
    press and equips it at the second (RingMenu_EquipPickAgain)."""
    if r.wd(0x1826) == 0:
        yield from _press(BIT["X"], 2, 2)
        yield from _wait(r, lambda: r.wd(0x1826) != 0, 40)
    yield from _wait(r, lambda: _ring_ready(r), 80)
    for _ in range(4):
        if r.b(0x1808) == c:
            break
        yield from _press(BIT["X"], 2, 2)
        yield from _wait(r, lambda: _ring_ready(r), 60)
    for _ in range(8):
        if r.b(0x1809) == ring:
            break
        yield from _press(BIT["Down"], 2, 2)
        yield from _wait(r, lambda: _ring_ready(r), 60)
    yield from _select(r, e)
    yield from _press(BIT["B"], 2, 2)
    if equip:
        yield from _wait(r, lambda: (r.b(0x1803) & 0x40) and _ring_ready(r), 40)
        yield from _hold(0, 4)
        yield from _press(BIT["B"], 2, 2)
        yield from _wait(r, lambda: not r.b(0x1803) & 0x40, 40)
    yield from _confirm_target(r)
    for _ in range(4):
        if r.wd(0x1826) == 0:
            break
        yield from _press(BIT["Y"], 2, 2)
        yield from _wait(r, lambda: r.wd(0x1826) == 0, 30)


def profile_weapons(rng, ctx, opt):
    """For each weapon-ring entry (RING_WEAPONS = 3) of the characters in opt["chars"]
    (default 0, 1, 2): equip it, then opt["per"] frames (default 700) of `fight` with
    charged attacks preferred. Pad 1 drives character 0; the others fight by their AI with
    the weapon they were given."""
    r = _R(ctx.m)
    per = opt.get("per", 700)
    fo = dict(opt, charge_rate=opt.get("charge_rate", 0.6), fight_cast=0.0)
    for e in range(opt.get("entries", 9)):
        for c in opt.get("chars", (0, 1, 2)):
            yield from ring_pick(r, 3, e + c, c, equip=True)
        g = profile_fight(rng, ctx, fo)
        for _ in range(per):
            yield next(g)
    yield from profile_fight(rng, ctx, opt)


def profile_items(rng, ctx, opt):
    """Item ring (RING_ITEMS = 0) of character 0: each entry in turn, default target."""
    r = _R(ctx.m)
    for e in range(opt.get("max_items", 16)):
        if r.wd(0x1826) == 0:
            yield from _press(BIT["X"], 2, 2)
            yield from _wait(r, lambda: r.wd(0x1826) != 0, 40)
        yield from _wait(r, lambda: _ring_ready(r), 80)
        for _ in range(8):
            if r.b(0x1809) == 0:
                break
            yield from _press(BIT["Down"], 2, 2)
            yield from _wait(r, lambda: _ring_ready(r), 60)
        n = max(r.b(0x180B), 1)
        for i in range(n + 1):
            if r.b(0x1835) == e % n:
                break
            yield from _press(BIT["Right"], 2, 2)
            yield from _wait(r, lambda: _ring_ready(r), 40)
        yield from _press(BIT["B"], 2, 2)
        for _ in range(6):
            yield from _wait(r, lambda: (r.b(0x1803) & 0x20) or r.wd(0x1826) == 0, 30)
            if r.wd(0x1826) == 0:
                break
            yield from _press(BIT["B"], 2, 4)
        for _ in range(4):
            if r.wd(0x1826) == 0:
                break
            yield from _press(BIT["Y"], 2, 2)
            yield from _wait(r, lambda: r.wd(0x1826) == 0, 30)
        yield from _hold(0, 120)
    yield from profile_fight(rng, ctx, opt)


def profile_fly(rng, ctx, opt):
    """World map flight (and anything else): long holds of directions with the face buttons
    and shoulders mixed in, now and then Start (overview screens), L / R there to switch
    between globe and flat map, B to go back; B / A to land."""
    dirs = ["Up", "Down", "Left", "Right", "Up+Left", "Up+Right", "Down+Left", "Down+Right"]
    while True:
        x = rng.random()
        if x < 0.45:
            extra = rng.choice(["", "", "+Y", "+X", "+L", "+R", "+A"])
            yield from _hold(parse_buttons(rng.choice(dirs) + extra), rng.randint(20, 200))
        elif x < 0.55:
            yield from _press(BIT["Start"], 3, rng.randint(40, 90))
            for _ in range(rng.randint(1, 5)):
                yield from _hold(parse_buttons(rng.choice(dirs + ["L", "R", "L", "R"])), rng.randint(10, 60))
                yield from _hold(0, rng.randint(10, 40))
            yield from _press(BIT[rng.choice(["B", "B", "Start", "A"])], 3, rng.randint(40, 90))
        elif x < 0.70:
            yield from _press(BIT[rng.choice(["B", "A", "Y", "X"])], 3, rng.randint(30, 120))
        elif x < 0.80:
            yield from _hold(BIT[rng.choice(["L", "R"])], rng.randint(10, 80))
        elif x < 0.84:
            yield from _press(BIT["Select"], 3, rng.randint(20, 60))
        elif x < 0.84 + opt.get("land", 0.0):
            # descend all the way (B held: perspective view -> overhead view -> landing test)
            yield from _hold(BIT["B"] | parse_buttons(rng.choice(dirs)) * (rng.random() < 0.3), rng.randint(150, 400))
        else:
            yield from _hold(0, rng.randint(20, 120))


def profile_drum(rng, ctx, opt):
    """Use item-ring entry opt["entry"] (the Flammie Drum, default 7) of character 0, wait,
    then `fly` (flight controls, overview screens, landing)."""
    r = _R(ctx.m)
    yield from ring_pick(r, 0, opt.get("entry", 7), 0)
    yield from _hold(0, 300)
    yield from profile_fly(rng, ctx, opt)


def profile_menu(rng, ctx, opt):
    """Full-screen and ring menus: random buttons from opt["keys"] (default all twelve), each
    held 6-10 frames (long enough for the menus' 4-frame pad poll), 10-40 frames apart."""
    keys = opt.get("keys", ["A", "B", "X", "Y", "L", "R", "Up", "Down", "Left", "Right", "Select", "Start"])
    while True:
        yield from _press(BIT[rng.choice(keys)], rng.randint(6, 10), rng.randint(10, 40))


def profile_idle(rng, ctx, opt):
    """No buttons at all (unlike profile "none", it can be a phase of `seq`)."""
    while True:
        yield 0


def profile_chest(rng, ctx, opt):
    """`fight`, but first walk to the nearest live actor of type opt["chest_type"] (default
    $EA, a chest) and press A facing it; without one, 30 frames of `fight` at a time."""
    r = _R(ctx.m)
    ct = opt.get("chest_type", 0xEA)
    fight = profile_fight(rng, ctx, opt)
    while True:
        chests = []
        for s in range(3, 16):
            b = 0xE000 + 0x200 * s
            if r.b(b) and not (r.b(b) & 0x80) and r.b(b + 0x180) == ct:
                chests.append((r.wd(b + 2), r.wd(b + 4), s))
        if not chests:
            for _ in range(30):
                yield next(fight)
            continue
        ls = _leader(r)
        hx, hy = r.wd(0xE000 + 0x200 * ls + 2), r.wd(0xE000 + 0x200 * ls + 4)
        mx, my, _ = min(chests, key=lambda t: abs(t[0] - hx) + abs(t[1] - hy))
        dx, dy = mx - hx, my - hy
        if dx > 0x8000:
            dx -= 0x10000
        if dy > 0x8000:
            dy -= 0x10000
        d = ""
        if dy < -10:
            d = "Up"
        elif dy > 10:
            d = "Down"
        if dx < -10:
            d = (d + "+" if d else "") + "Left"
        elif dx > 10:
            d = (d + "+" if d else "") + "Right"
        if abs(dx) > 18 or abs(dy) > 18:
            p0 = (hx, hy)
            yield from _hold(parse_buttons(d) if d else 0, rng.randint(6, 16))
            if (r.wd(0xE000 + 0x200 * ls + 2), r.wd(0xE000 + 0x200 * ls + 4)) == p0:
                yield from _hold(parse_buttons(rng.choice(["Up", "Down", "Left", "Right"])), rng.randint(8, 30))
            continue
        face = ("Right" if dx > 0 else "Left") if abs(dx) > abs(dy) else ("Down" if dy > 0 else "Up")
        yield from _hold(parse_buttons(face), 3)
        yield from _press(BIT["A"], 3, 40)


def _confirm_all(r, want_all=True):
    """Target choice of a spell: when the candidates (targetCandidates $1812) offer the 'all'
    entry ($1818 = $FFFF), move the cursor ($1822) onto it with Right, then B; otherwise B on
    the default target. ringModeFlags $1803 bit 5 = target choice open."""
    for _ in range(12):
        yield from _wait(r, lambda: (r.b(0x1803) & 0x20) or r.wd(0x1826) == 0, 30)
        if r.b(0x1803) & 0x20:
            if want_all and r.wd(0x1818) == 0xFFFF:
                for _ in range(5):
                    if r.wd(0x1822) == 0x1818:
                        break
                    yield from _press(BIT["Right"], 2, 6)
            yield from _press(BIT["B"], 2, 6)
            continue
        break


def cast_all_one(r, c, sp, k, want_all=True, settle=240, log=None):
    """cast_one, with the 'all' target taken when want_all and the spell offers it."""
    if r.wd(0x1826) == 0:
        yield from _press(BIT["X"], 2, 2)
        yield from _wait(r, lambda: r.wd(0x1826) != 0, 40)
    yield from _wait(r, lambda: _ring_ready(r), 80)
    for _ in range(4):
        if r.b(0x1808) == c:
            break
        yield from _press(BIT["X"], 2, 2)
        yield from _wait(r, lambda: _ring_ready(r), 60)
    for _ in range(8):
        if r.b(0x1809) == 1:
            break
        yield from _press(BIT["Down"], 2, 2)
        yield from _wait(r, lambda: _ring_ready(r), 60)
    if r.b(0x1809) == 1 and r.b(0x1808) == c:
        yield from _select(r, sp)
        yield from _press(BIT["B"], 2, 2)
        yield from _wait(r, lambda: (r.b(0x1803) & 0x80) and _ring_ready(r), 60)
        if r.b(0x1803) & 0x80:
            yield from _select(r, k)
            yield from _press(BIT["B"], 2, 2)
            yield from _confirm_all(r, want_all)
    for _ in range(4):
        if r.wd(0x1826) == 0:
            break
        yield from _press(BIT["Y"], 2, 2)
        yield from _wait(r, lambda: r.wd(0x1826) == 0, 30)
    began = yield from _wait(r, lambda: r.b(0xE000 + 0x200 * c + 0x60) != 0, 40)
    if log is not None:
        log.append((c, sp, k, r.b(0xE000 + 0x200 * c + 0x170) if began else -1, r.b(0xE000 + 0x200 * c + 0x176) if began else -1))
    yield from _hold(0, 20)
    yield from _wait(r, lambda: all(r.b(0xE060 + 0x200 * s) == 0 for s in range(3)), settle)


def profile_castall(rng, ctx, opt):
    """Like cast2, but the target is 'all' when the spell offers it (opt["all"]: the share of
    casts that take it, default 1.0): every (character, spirit, spell) of opt["combos"] or of
    opt["chars"] x opt["spirits"] x opt["spells"], opt["rounds"] times, then `fight`."""
    r = _R(ctx.m)
    combos = [tuple(t) for t in opt["combos"]] if "combos" in opt else \
        [(c, sp, k) for c in opt.get("chars", (1, 2)) for sp in opt.get("spirits", range(8))
         for k in opt.get("spells", range(3))]
    for _ in range(opt.get("rounds", 1)):
        rng.shuffle(combos)
        for c, sp, k in combos:
            yield from cast_all_one(r, c, sp, k, rng.random() < opt.get("all", 1.0), log=getattr(ctx, "castlog", None))
    yield from profile_fight(rng, ctx, opt)


_PROFILES = [{}]               # the table register() filled (seq looks its phases up there)


def profile_seq(rng, ctx, opt):
    """Profiles one after another: opt["phases"] = [[profile, frames, opt], ...]; the last
    phase runs until the job ends."""
    ph = opt["phases"]
    for i, (name, n, o) in enumerate(ph):
        g = _PROFILES[0][name](rng, ctx, o)
        if i == len(ph) - 1:
            yield from g
        for _ in range(n):
            yield next(g)


def profile_press(rng, ctx, opt):
    """Fixed presses: opt["keys"] = [[buttons, hold, gap], ...] in order (buttons "" = none),
    the list repeated opt["rounds"] times (default 1000), then nothing."""
    for _ in range(opt.get("rounds", 1000)):
        for b, n, gap in opt["keys"]:
            yield from _hold(parse_buttons(b) if b else 0, n)
            yield from _hold(0, gap)


def register(profiles):
    profiles.update({"cast2": profile_cast2, "fight": profile_fight, "items": profile_items,
                     "fly": profile_fly, "weapons": profile_weapons, "drum": profile_drum,
                     "menu": profile_menu, "idle": profile_idle, "chest": profile_chest,
                     "castall": profile_castall, "seq": profile_seq, "press": profile_press})
    _PROFILES[0] = profiles
