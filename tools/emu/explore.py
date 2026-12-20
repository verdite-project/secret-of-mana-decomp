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


PROFILES = {"blind": profile_blind, "explore": profile_explore}
REACTIVE = ("explore",)        # profiles that read emulated RAM (compare.py replays these from a log)


def make(profile, seed, frames, options):
    fn = PROFILES[profile]

    def factory(ctx):
        return fn(random.Random(seed), ctx, options)
    return factory
