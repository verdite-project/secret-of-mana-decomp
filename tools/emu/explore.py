"""explore.py -- seeded pseudo-random play for `random N seed=S profile=P` script lines.

make(profile, seed, frames, options) returns a factory; the factory is called with the run
context (ctx.m = emulator, ctx.frame) and returns a generator yielding one pad bitmask per
frame. Profiles are listed in PROFILES.
"""
import random

from inputs import BIT, parse_buttons

DIRS8 = ["Up", "Down", "Left", "Right", "Up+Left", "Up+Right", "Down+Left", "Down+Right"]


def _hold(mask, n):
    for _ in range(n):
        yield mask


def _press(mask, n=3, gap=6):
    yield from _hold(mask, n)
    yield from _hold(0, gap)


def profile_blind(rng, ctx, opt):
    """No knowledge of game state: walk, attack, menus, confirm/cancel at random."""
    while True:
        r = rng.random()
        if r < 0.50:                      # walk
            yield from _hold(parse_buttons(rng.choice(DIRS8)), rng.randint(8, 70))
        elif r < 0.62:                    # walk and attack
            d = parse_buttons(rng.choice(DIRS8))
            for _ in range(rng.randint(1, 4)):
                yield from _hold(d, rng.randint(4, 20))
                yield from _press(d | BIT["B"], 3, rng.randint(10, 40))
        elif r < 0.72:                    # talk / confirm
            for _ in range(rng.randint(1, 6)):
                yield from _press(BIT[rng.choice(["A", "B"])], 3, rng.randint(6, 25))
        elif r < 0.80:                    # ring menu: open, move around, pick or leave
            yield from _press(BIT[rng.choice(["Y", "X"])], 3, 30)
            for _ in range(rng.randint(1, 8)):
                yield from _press(BIT[rng.choice(["Left", "Right", "Left", "Right", "Up", "Down"])], 3, rng.randint(8, 20))
            yield from _press(BIT[rng.choice(["B", "B", "Y", "A"])], 3, 30)
            if rng.random() < 0.5:
                for _ in range(rng.randint(1, 5)):
                    yield from _press(BIT[rng.choice(["B", "Y", "A", "Left", "Right", "Up", "Down"])], 3, rng.randint(8, 20))
                yield from _press(BIT["Y"], 3, 30)
                yield from _press(BIT["Y"], 3, 30)
        elif r < 0.84:
            yield from _press(BIT[rng.choice(["Select", "Start", "L", "R"])], 3, rng.randint(10, 40))
        elif r < 0.90:                    # charge attack: hold B
            yield from _hold(BIT["B"], rng.randint(30, 200))
            yield from _hold(0, rng.randint(5, 40))
        else:
            yield from _hold(0, rng.randint(5, 60))


def _ring_menu(rng):
    """Open a ring menu, move through it, select or leave."""
    yield from _press(BIT[rng.choice(["Y", "Y", "X"])], 3, 28)
    for _ in range(rng.randint(1, 7)):
        yield from _press(BIT[rng.choice(["Left", "Right", "Left", "Right", "Up", "Down"])], 3, rng.randint(8, 18))
    r = rng.random()
    if r < 0.45:                          # select the entry, then whatever follows
        yield from _press(BIT["B"], 3, 26)
        for _ in range(rng.randint(0, 5)):
            yield from _press(BIT[rng.choice(["B", "Left", "Right", "Up", "Down", "Y", "A"])], 3, rng.randint(8, 20))
    for _ in range(2):                    # leave
        yield from _press(BIT["Y"], 3, 24)


def profile_explore(rng, ctx, opt):
    """Reactive play: reads the hero's position (ctx.pos, set by the host every frame from
    WRAM $7E:E002/$7E:E004) to notice that walking is blocked, and ctx.visits (cell ->
    count) to prefer directions that lead to less visited ground."""
    vec = {"Up": (0, -1), "Down": (0, 1), "Left": (-1, 0), "Right": (1, 0),
           "Up+Left": (-1, -1), "Up+Right": (1, -1), "Down+Left": (-1, 1), "Down+Right": (1, 1)}
    cell = getattr(ctx, "cell_of", None)
    visits = getattr(ctx, "visits", {})
    heading = rng.choice(DIRS8)
    while True:
        r = rng.random()
        if r < 0.62:
            # choose a direction: keep heading sometimes, else weigh by how new the ground is
            if rng.random() < 0.35:
                d = heading
            else:
                w = []
                for name in DIRS8:
                    dx, dy = vec[name]
                    x, y = ctx.pos
                    v = visits.get(cell(x + dx * 48, y + dy * 48), 0) if cell else 0
                    w.append(1.0 / (1 + v) ** 1.5)
                d = rng.choices(DIRS8, weights=w)[0]
            heading = d
            m = parse_buttons(d)
            stuck = 0
            for _ in range(rng.randint(24, 140)):
                p0 = ctx.pos
                yield m
                stuck = stuck + 1 if ctx.pos == p0 else 0
                if stuck >= 14:
                    break
            if stuck >= 14:               # blocked: wall, dialogue box, menu, cutscene
                k = rng.random()
                if k < 0.45:
                    for _ in range(rng.randint(1, 5)):
                        yield from _press(BIT[rng.choice(["B", "B", "A"])], 3, rng.randint(8, 22))
                elif k < 0.55:
                    yield from _press(BIT[rng.choice(["Y", "X", "Start", "Select"])], 3, 24)
                elif k < 0.70:            # swing at whatever blocks the way
                    for _ in range(rng.randint(1, 3)):
                        yield from _press(m | BIT["B"], 3, rng.randint(16, 40))
                heading = rng.choice(DIRS8)
        elif r < 0.74:                    # attack while moving
            d = parse_buttons(heading if rng.random() < 0.6 else rng.choice(DIRS8))
            for _ in range(rng.randint(1, 5)):
                yield from _hold(d, rng.randint(3, 16))
                yield from _press(BIT["B"], 3, rng.randint(14, 45))
        elif r < 0.84:                    # talk / confirm / advance text
            for _ in range(rng.randint(1, 6)):
                yield from _press(BIT[rng.choice(["B", "B", "A"])], 3, rng.randint(6, 24))
        elif r < 0.90:
            yield from _ring_menu(rng)
        elif r < 0.93:
            yield from _press(BIT[rng.choice(["Select", "Start", "L", "R", "A"])], 3, rng.randint(10, 40))
        elif r < 0.96:                    # charge the weapon
            yield from _hold(BIT["B"], rng.randint(40, 220))
            yield from _hold(0, rng.randint(5, 30))
        else:
            yield from _hold(0, rng.randint(5, 50))


def profile_magic(rng, ctx, opt):
    """Mostly ring-menu work for whichever character the pad drives: switch character
    (Select), open the ring, change ring, rotate, pick an entry (spirit, item, weapon), pick
    from the second ring (spell), choose a target, confirm. Walking and attacks in between
    keep enemies coming."""
    while True:
        r = rng.random()
        if r < 0.12:
            yield from _press(BIT["Select"], 3, rng.randint(20, 50))
        elif r < 0.72:
            # X opens the ring menu (with the button configuration of these states), Down
            # steps through the rings: weapons, settings, magic, items
            yield from _press(BIT[rng.choice(["X", "X", "X", "Y"])], 3, 30)
            for _ in range(rng.choice([0, 1, 2, 2, 2, 3])):
                yield from _press(BIT[rng.choice(["Down", "Down", "Up"])], 3, rng.randint(14, 24))
            for _ in range(rng.randint(0, 7)):
                yield from _press(BIT[rng.choice(["Left", "Right"])], 3, rng.randint(10, 18))
            yield from _press(BIT["B"], 3, 28)
            for _ in range(rng.randint(0, 3)):
                yield from _press(BIT[rng.choice(["Left", "Right"])], 3, rng.randint(10, 18))
            yield from _press(BIT["B"], 3, 28)
            for _ in range(rng.randint(0, 2)):
                yield from _press(BIT[rng.choice(["Left", "Right", "Up", "Down"])], 3, rng.randint(10, 18))
            yield from _press(BIT["B"], 3, rng.randint(40, 120))
            if rng.random() < 0.3:
                yield from _press(BIT["X"], 3, 24)
        elif r < 0.86:
            yield from _hold(parse_buttons(rng.choice(DIRS8)), rng.randint(8, 60))
        elif r < 0.94:
            d = parse_buttons(rng.choice(DIRS8))
            yield from _hold(d, rng.randint(4, 16))
            yield from _press(d | BIT["B"], 3, rng.randint(10, 40))
        else:
            yield from _hold(BIT["B"], rng.randint(30, 200))
            yield from _hold(0, rng.randint(5, 40))


def profile_cast(rng, ctx, opt):
    """Reactive spell caster: reads the ring menu state from WRAM (module_c_1 ram.txt names)
    and casts, for character 1 and 2 and every spirit in opt["spirits"] (default all 8), each
    of the three spells (opt["spells"], default 0-2), in a seeded order; then plays `magic`.
    Each cast: X to open the ring, X again until ringCharacter ($1808) = the character, Down until ringIndex ($1809) = RING_MAGIC, Right until ringSelectedIndex ($1835) = spirit,
    B (spell list: ringModeFlags $1803 bit 7), Right to the spell, B, B for the default target,
    then 100 frames for the spell to play out. Offensive spells need an enemy on screen
    (Target_FindCandidates), so run this after warps into maps with enemies."""
    m = ctx.m
    rd = lambda a: m.read(0x7E0000 + a)
    combos = [(c, sp, k) for c in (1, 2) for sp in opt.get("spirits", range(8)) for k in opt.get("spells", range(3))]
    rng.shuffle(combos)

    def wait_idle(n):
        for _ in range(n):
            if rd(0x1812) == 0 and rd(0x1813) == 0:
                return
            yield 0

    for c, sp, k in combos:
        if rd(0x1826) == 0:
            yield from _press(BIT["X"], 3, 6)
            for _ in range(60):
                if rd(0x1826) or rd(0x1827):
                    break
                yield 0
        yield from wait_idle(60)
        for _ in range(3):                               # X in the ring: next character's rings
            if rd(0x1808) == c:
                break
            yield from _press(BIT["X"], 3, 6)
            yield from wait_idle(40)
        for _ in range(7):
            if rd(0x1809) == 1:
                break
            yield from _press(BIT["Down"], 3, 6)
            yield from wait_idle(40)
        if rd(0x1809) == 1:
            n = max(rd(0x180B), 1)
            for i in range(2 * n + 2):                   # (a press can move by 2: try both ways)
                if rd(0x1835) == sp % n:
                    break
                yield from _press(BIT["Right" if i <= n else "Left"], 2, 4)
                yield from wait_idle(30)
            yield from _press(BIT["B"], 3, 10)
            yield from wait_idle(40)
            if rd(0x1803) & 0x80:
                n = max(rd(0x180B), 1)
                for i in range(2 * n + 2):
                    if rd(0x1835) == k % n:
                        break
                    yield from _press(BIT["Right" if i <= n else "Left"], 2, 4)
                    yield from wait_idle(30)
                yield from _press(BIT["B"], 3, 16)
                for _ in range(4):                       # target choice (ringModeFlags bit 5): default
                    if not (rd(0x1803) & 0x20):
                        break
                    yield from _press(BIT["B"], 3, 16)
        for _ in range(3):                               # leave whatever is still open
            if rd(0x1826) == 0 and rd(0x1827) == 0:
                break
            yield from _press(BIT["Y"], 3, 20)
        yield from _hold(0, 100)
    yield from profile_magic(rng, ctx, opt)


PROFILES = {"blind": profile_blind, "explore": profile_explore, "magic": profile_magic, "cast": profile_cast}
REACTIVE = ("explore",)        # profiles that read emulated RAM (compare.py replays these from a log)


def make(profile, seed, frames, options):
    fn = PROFILES[profile]

    def factory(ctx):
        return fn(random.Random(seed), ctx, options)
    return factory
