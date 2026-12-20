"""Game-specific driver: sets up the RAM overlay (LZ-compressed code), seeds, manual overrides,
and runs the tracer in rounds (each round uses the previous round's call summaries and table bases)."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import c816
from c816 import to_off
from tracer import Tracer
from somlz import decompress

ROMSIZE = 0x200000
BLOBS = [(0x77C00, 0x7E8000)]          # (file offset of compressed code, RAM load address)
SEEDS = [(0x008004, 1, 1, False),      # reset
         (0x009A60, 1, 0, True),       # RLE unpacker copied to RAM $0B00 by C0:9985 (JSR $0B00)
         (0xC14CB4, 1, 0, False), (0xC14CC0, 1, 0, False), (0xC14C06, 1, 0, False)]   # decompressor pieces
PRESERVE = {0xC14C30}
BLACKLIST = {0xC7D000}                 # JSL target that is data in this build (debug hook)
TABLE_LIMIT = {0x1763: 10, 0x1A4E: 3, 0x2BB5: 11, 0x75437: 4, 0x10CFE9: 7}   # site file offset -> entries (hand-verified)
HAND_TIER3 = [(0xC9FD80, 1, 0)]         # orphan code islands found by the linear-sweep cross-check (no static reference found)
EXTRA_SEEDS = []                       # filled by seeds files: (addr, m, x, as_func)


def load(path):
    rom = open(path, "rb").read()
    assert len(rom) == ROMSIZE
    c816.OVERLAYS.clear()
    img = bytearray(rom)
    for (off, addr) in BLOBS:
        blob, _ = decompress(rom, off)
        c816.OVERLAYS.append((addr, addr + len(blob), len(img)))
        img += blob
    img += bytes(16)
    return bytes(img)


def read_seeds(fn):
    out = []
    for line in open(fn):
        line = line.split("#")[0].split()
        if line:
            out.append((int(line[0], 16), int(line[1]), int(line[2]), True))
    return out


def run(img, extra=(), rounds=4, tier2=(), verbose=False):
    prev_summary = None
    bases = set()
    t = None
    for r in range(rounds):
        t = Tracer(img)
        t.preserve |= PRESERVE
        t.blacklist |= BLACKLIST
        t.table_limit.update(TABLE_LIMIT)
        t.prev_summary = prev_summary
        t.table_bases = bases
        for (a, m, x, f) in SEEDS + list(extra):
            t.seed(a, m, x, as_func=f)
        t.run()
        if tier2:
            t.cur_tier = 2
            for (a, m, x, f) in tier2:
                if t.plausible(a, m, x):
                    t.seed(a, m, x, as_func=f)
                    t.run()
        prev_summary = {k: set(v) for k, v in t.summary.items() if v}
        bases = set(to_off(v[0]) for v in t.tables.values() if to_off(v[0]) is not None)
        if verbose:
            print("round %d: code bytes %d, funcs %d, tables %d, conflicts %d, bad %d" % (
                r, sum(1 for k in t.kind[:ROMSIZE] if k), len(set(t.jsr_t) | set(t.jsl_t)), len(t.tables),
                len(t.diag["flag_conflict"]), len(t.badlog)))
    return t


TERMINATORS = {0x60, 0x6B, 0x40, 0x4C, 0x5C, 0x80, 0x82, 0x6C, 0x7C, 0xDC}


def instr_at_end(t, img, a):
    """Return (start_off) of the known instruction whose last byte is at a-1, else None."""
    for back in range(1, 5):
        s = a - back
        if s < 0:
            break
        if t.kind[s] == 1:
            fl = sorted(t.iflags[s])[0]
            ln = c816.oplen(img[s], fl[0], fl[1])
            return s if s + ln == a else None
        if t.kind[s] == 0:
            return None
    return None


def damage(t):
    return len(t.badlog) + len(t.diag["overlap"]) + len(t.diag["flag_conflict"])


def probable_pass(t, img, verbose=False, max_iter=60):
    """Tier 2: accept code that directly follows known code (after a terminator, a jump table,
    or FF/00 filler after those) when a strict speculative decode succeeds AND really tracing it
    produces no bad opcode / overlap / flag conflict (otherwise rolled back and banned)."""
    from collections import Counter
    hist = Counter(img[o] for o in range(ROMSIZE) if t.kind[o] == 1)
    t.rare_ops = set(op for op in range(256) if hist[op] == 0)
    t.code_banks = set(o >> 16 for o in range(ROMSIZE) if t.kind[o] == 1)
    t.cur_tier = 2
    t.prov = {}           # provenance not needed from here on (keeps snapshots small)
    accepted = []
    banned = set()
    for it in range(max_iter):
        snap = t.snapshot()
        acc0 = len(accepted)
        t.tabledata = t.table_data_bytes()
        tab_end = {}
        for site, (tab, ents, _) in t.tables.items():
            to = to_off(tab)
            if to is not None and ents:
                tab_end[to + 2 * len(ents)] = site
        new = 0
        rolled = False
        o = 1
        while o < ROMSIZE:
            if t.kind[o] == 0 and o not in t.tabledata and (t.kind[o - 1] != 0 or (o - 1) in t.tabledata):
                pred = instr_at_end(t, img, o)
                ok = False
                if (o - 1) in t.tabledata:
                    site = tab_end.get(o)
                    if site is not None:
                        ok = True
                        pf = sorted(t.iflags[site])
                        bank = t.ibank.get(site, 0xC0 | (o >> 16))
                elif pred is not None and img[pred] in TERMINATORS:
                    ok = True
                    pf = sorted(t.iflags[pred])
                    bank = t.ibank.get(pred, 0xC0 | (o >> 16))
                if ok:
                    a = o
                    while a < ROMSIZE and t.kind[a] == 0 and img[a] in (0xFF, 0x00) and a - o < 64:
                        a += 1
                    for start in ((o, a) if a != o else (o,)):
                        if start >= ROMSIZE or t.kind[start] != 0:
                            continue
                        pc = (bank << 16) | (start & 0xFFFF)
                        if to_off(pc) != start:
                            pc = 0xC00000 | start
                        order = list(pf) + [f for f in ((1, 0), (0, 0), (1, 1), (0, 1)) if f not in pf]
                        for (m, x) in order:
                            if (start, m, x) in banned:
                                continue
                            t.strict = True
                            good = t.plausible(pc, m, x, budget=1500)
                            t.strict = False
                            if not good:
                                continue
                            d0 = damage(t)
                            k0 = t.kind.count(0)
                            t.seed(pc, m, x, as_func=True)
                            t.run()
                            if damage(t) != d0:
                                banned.add((start, m, x))
                                rolled = True
                                break
                            accepted.append((pc, m, x, k0 - t.kind.count(0), 0, 0, 0))
                            new += 1
                            t.tabledata = t.table_data_bytes()
                            break
                        if rolled:
                            break
                if rolled:
                    break
            o += 1
        if rolled:
            t.restore(snap)
            del accepted[acc0:]
            if verbose:
                print("probable iter %d: rolled back (banned %d)" % (it, len(banned)))
            continue
        if verbose:
            print("probable iter %d: accepted %d, code bytes now %d" % (it, new, sum(1 for k in t.kind[:ROMSIZE] if k)))
        if not new:
            break
    t.banned = banned
    return accepted


def interior_pass(t, img, verbose=False, max_iter=30, min_llr=0.6):
    """Tier 3: code inside gaps that does not directly follow known code (e.g. small data tables then code).
    Candidates: (a) 16-bit immediates / PEA operands in known code that point into an unknown same-bank byte,
    (b) bytes following an RTS/RTL/JMP/BRA-looking byte pattern inside unknown gaps flanked by known code.
    Accepted only if a strict speculative decode succeeds, looks statistically like this game's code,
    and really tracing it produces no damage (else rolled back and banned)."""
    import math
    from collections import Counter
    hist = Counter(img[o] for o in range(ROMSIZE) if t.kind[o] == 1)
    tot = sum(hist.values())
    t.llr = [math.log(((hist[op] + 0.5) / (tot + 128)) / (1 / 256.0)) for op in range(256)]
    t.rare_ops = set(op for op in range(256) if hist[op] == 0)
    t.cur_tier = 3
    accepted = []
    banned = set(getattr(t, "banned", ()))
    for it in range(max_iter):
        snap = t.snapshot()
        acc0 = len(accepted)
        t.tabledata = t.table_data_bytes()
        cands = [(to_off(a), a, [(m, x)], "hand") for (a, m, x) in HAND_TIER3]
        # (a) immediates
        for o in range(ROMSIZE):
            if t.kind[o] == 1:
                op = img[o]
                fl = t.iflags[o]
                tgt = None
                if op == 0xA9 and (0, 0) in fl or op == 0xA9 and (0, 1) in fl:
                    tgt = img[o + 1] | (img[o + 2] << 8)
                elif op in (0xA2, 0xA0) and any(f[1] == 0 for f in fl):
                    tgt = img[o + 1] | (img[o + 2] << 8)
                elif op == 0xF4:
                    tgt = (img[o + 1] | (img[o + 2] << 8))
                if tgt is not None:
                    bank = t.ibank.get(o, 0xC0 | (o >> 16))
                    for tt in ((tgt, tgt + 1) if op == 0xF4 else (tgt,)):
                        pc = (bank << 16) | (tt & 0xFFFF)
                        to = to_off(pc)
                        if to is not None and to < ROMSIZE and t.kind[to] == 0 and to not in t.tabledata:
                            cands.append((to, pc, sorted(fl), "imm"))
        # (b) after-terminator byte patterns inside flanked gaps
        o = 0
        while o < ROMSIZE:
            if t.kind[o] == 0:
                s0 = o
                while o < ROMSIZE and t.kind[o] == 0 and (o >> 16) == (s0 >> 16):
                    o += 1
                e0 = o
                if e0 - s0 >= 8 and s0 > 0 and t.kind[s0 - 1] != 0 and e0 < ROMSIZE and t.kind[e0] != 0:
                    # flags: from nearest known instruction before the gap
                    q = s0 - 1
                    while q > 0 and t.kind[q] != 1:
                        q -= 1
                    pf = sorted(t.iflags.get(q, [(1, 0)]))
                    bank = t.ibank.get(q, 0xC0 | (s0 >> 16))
                    for a in range(s0, e0 - 1):
                        b = img[a]
                        nxt = None
                        if b in (0x60, 0x6B, 0x40):
                            nxt = a + 1
                        elif b == 0x4C:
                            nxt = a + 3
                        elif b == 0x80:
                            nxt = a + 2
                        elif b == 0x5C:
                            nxt = a + 4
                        if nxt is not None and nxt < e0:
                            cands.append((nxt, (bank << 16) | (nxt & 0xFFFF), pf, "seq"))
            else:
                o += 1
        new = 0
        rolled = False
        for (to, pc, pf, why) in cands:
            if t.kind[to] != 0:
                continue
            if to_off(pc) != to:
                pc = 0xC00000 | to
            order = list(pf) + [f for f in ((0, 0), (1, 0)) if f not in pf]
            for (m, x) in order:
                if (to, m, x) in banned:
                    continue
                t.strict = True
                good = t.plausible(pc, m, x, budget=1500)
                t.strict = False
                if not good or t.pl_count == 0:
                    continue
                if t.pl_llr / t.pl_count < min_llr:
                    continue
                if not (t.pl_known_calls >= 1 or t.pl_count >= 6):
                    continue
                d0 = damage(t)
                k0 = t.kind.count(0)
                t.seed(pc, m, x, as_func=True)
                t.run()
                if damage(t) != d0:
                    banned.add((to, m, x))
                    rolled = True
                    break
                accepted.append((pc, m, x, k0 - t.kind.count(0), 0, 0, 0))
                new += 1
                break
            if rolled:
                break
        if rolled:
            t.restore(snap)
            del accepted[acc0:]
            if verbose:
                print("interior iter %d: rolled back (banned %d)" % (it, len(banned)))
            continue
        if verbose:
            print("interior iter %d: accepted %d, code bytes now %d" % (it, new, sum(1 for k in t.kind[:ROMSIZE] if k)))
        if not new:
            break
    return accepted
