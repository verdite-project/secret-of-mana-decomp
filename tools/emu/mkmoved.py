"""mkmoved.py -- make a test ROM in which code has MOVED but behaviour must not change.

    python tools/emu/mkmoved.py baserom.sfc build/emu/roms/moved1.sfc C013FD C02387 C1B6B4 ...

Each argument is the canonical address of a routine A that is immediately followed by
another routine B. The two are swapped in place (B first, then A) and every `JSR` to
either is re-pointed. Nothing else changes, so the game must behave identically, but:
the routines now run at different addresses, so every return address they push (their
own JSRs, interrupts taken inside them) differs from the base ROM. This is the property a
rebuilt ROM with padding inserted has, and it is what compare.py's default channels must
tolerate (see docs/emulator-harness.md).

A routine is accepted only if the static trace (tools/survey/trace.pkl) shows that it is
entered solely by `JSR abs` from known call sites, it ends in RTS, all its branches stay
inside it, and it contains no absolute jump. The tool refuses anything else. The output
is a test fixture under build/ (never committed).
"""
import os
import pickle
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, "tools", "survey"))

BRANCH = {0x10, 0x30, 0x50, 0x70, 0x80, 0x90, 0xB0, 0xD0, 0xF0}
REFUSE = {0x4C, 0x6C, 0x7C, 0xFC, 0xDC, 0x62, 0x82, 0x40, 0x6B, 0x00, 0x02, 0x54, 0x44, 0x5C}


def routine(rom, st, start):
    """Decode from `start` with the static trace's instruction marks; return its length."""
    import c816
    kind, iflags = st["kind"], st["iflags"]
    o = start
    while True:
        if kind[o] != 1:
            raise SystemExit("%06X: not a statically traced instruction" % (0xC00000 | o))
        fl = iflags[o]
        if len(set(map(tuple, fl))) != 1:
            raise SystemExit("%06X: more than one M/X state" % (0xC00000 | o))
        m, x = fl[0]
        op = rom[o]
        n = c816.oplen(op, m, x)
        if op in REFUSE:
            raise SystemExit("%06X: opcode %02X not allowed in a routine to move" % (0xC00000 | o, op))
        if op in BRANCH:
            d = rom[o + 1] - 256 if rom[o + 1] > 127 else rom[o + 1]
            yield ("branch", o, o + 2 + d)
        if op == 0x20:
            yield ("jsr", o, (o & 0xFF0000) | rom[o + 1] | (rom[o + 2] << 8))
        if op == 0x60:
            yield ("end", o + 1, 0)
            return
        o += n
        if o - start > 400:
            raise SystemExit("%06X: no RTS within 400 bytes" % (0xC00000 | start))


def check(rom, st, start):
    info = list(routine(rom, st, start))
    end = info[-1][1]
    for kind_, o, t in info:
        if kind_ == "branch" and not (start <= t < end):
            raise SystemExit("%06X: branch leaves the routine" % (0xC00000 | o))
        if kind_ == "jsr" and start <= t < end:
            raise SystemExit("%06X: JSR into itself" % (0xC00000 | o))
    for d in ("jsr", "jmp", "jsl"):
        for t in st[d]:
            if start < t < end or (t == start and d != "jsr"):
                raise SystemExit("%06X: referenced other than by JSR to its start (%s %06X)" % (0xC00000 | start, d, 0xC00000 | t))
    for site, (tab, ents, call) in st["tables"].items():
        for e in ents:
            if start <= (e & 0x1FFFFF) < end:
                raise SystemExit("%06X: is a jump table target" % (0xC00000 | start))
    callers = st["jsr"].get(start, [])
    if not callers:
        raise SystemExit("%06X: no static JSR callers" % (0xC00000 | start))
    for c in callers:
        if rom[c] != 0x20 or (rom[c + 1] | (rom[c + 2] << 8)) != (start & 0xFFFF):
            raise SystemExit("%06X: caller %06X is not a plain JSR" % (0xC00000 | start, 0xC00000 | c))
    return end, callers, sum(1 for k, _, _ in info if k == "jsr")


def main(argv):
    if len(argv) < 4:
        print(__doc__)
        return 2
    rom = bytearray(open(argv[1], "rb").read())
    orig = bytes(rom)
    with open(os.path.join(ROOT, "tools", "survey", "trace.pkl"), "rb") as f:
        st = pickle.load(f)
    moved = 0
    for arg in argv[3:]:
        a = int(arg, 16) & 0x1FFFFF
        a_end, a_callers, a_jsr = check(orig, st, a)
        b = a_end
        b_end, b_callers, b_jsr = check(orig, st, b)
        la, lb = a_end - a, b_end - b
        new_b, new_a = a, a + lb
        rom[new_b:new_b + lb] = orig[b:b_end]
        rom[new_a:new_a + la] = orig[a:a_end]

        def remap(o):          # a call site that itself lies inside A or B has moved too
            if a <= o < a_end:
                return o - a + new_a
            if b <= o < b_end:
                return o - b + new_b
            return o
        for c in a_callers:
            c2 = remap(c)
            rom[c2 + 1], rom[c2 + 2] = new_a & 0xFF, (new_a >> 8) & 0xFF
        for c in b_callers:
            c2 = remap(c)
            rom[c2 + 1], rom[c2 + 2] = new_b & 0xFF, (new_b >> 8) & 0xFF
        print("swapped %06X (%d bytes, %d JSR inside, %d callers) with %06X (%d bytes, %d JSR inside, %d callers)" % (
            0xC00000 | a, la, a_jsr, len(a_callers), 0xC00000 | b, lb, b_jsr, len(b_callers)))
        moved += la + lb
    os.makedirs(os.path.dirname(os.path.abspath(argv[2])), exist_ok=True)
    with open(argv[2], "wb") as f:
        f.write(rom)
    print("%d bytes of code moved, %d bytes differ from the base ROM" % (moved, sum(1 for x, y in zip(orig, rom) if x != y)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
