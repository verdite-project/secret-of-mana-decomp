#!/usr/bin/env python3
"""wramptr.py -- explain WRAM differences between the original and a shifted (relocated) ROM.

A ROM whose code and data have moved legitimately differs in work RAM wherever the game keeps a
ROM address: the cell holds the relocated value. This tool tells those cells apart from real
behaviour differences, so the `wram_safe` channel of a shifted build gets a verdict.

    # 1. the pointer cells, derived from the database (written with the evidence of each)
    python tools/emu/wramptr.py decl --out build/<agent>/wram_ptrs.tsv

    # 2. record both runs: per frame, the WRAM bytes that changed (zlib stream, ~1 MB per 1,000 frames)
    python tools/emu/wramptr.py record --rom baserom.sfc --inputs tools/emu/inputs/play_sword.inp \\
        --out build/<agent>/a.wd [--frames N] [--inlog-out build/<agent>/a.inlog]
    python tools/emu/wramptr.py record --rom build/<shift>/som.sfc --inputs build/<agent>/a.inlog \\
        --out build/<agent>/b.wd

    # 3. classify every differing WRAM byte of every frame
    python tools/emu/wramptr.py classify --a build/<agent>/a.wd --b build/<agent>/b.wd \\
        --map build/<shift>/shift-map.tsv --decl build/<agent>/wram_ptrs.tsv \\
        [--exclude build/reloc/wram_exclude.txt] [--list 40]

classify: a differing byte is EXPLAINED when it lies in a declared pointer cell (2 bytes, or 3 for
a long pointer) and the cell's value in run B is the layout-map image of its value in run A:
value_a, read as an address in the cell's declared bank, maps through shift-map.tsv to value_b
(an address one past the end of a moved piece is mapped as end-1, +1). Everything else is
UNEXPLAINED. Exit status 0 = no unexplained byte in any frame, 1 = some, 2 = error.

decl: a WRAM cell is a pointer cell with bank B when the code stores into it a value that was
    (imm)   loaded as an immediate the database writes as a ROM label of bank B (operands.txt /
            operands.auto.txt, i.e. a proven pointer operand);
    (field) loaded from a pointer field / pointer table (data.auto.txt, typed tables) whose
            targets are in bank B;
    (copy)  loaded from another pointer cell of bank B (fixpoint), possibly with an ADC/SBC/INC
            in between (pointer arithmetic: advancing through the object);
    (seed)  declared in db/seeds.txt with `wramptr <addr> ptr16|ptr24 bank=BB [stride=N count=K]`
            and evidence in the comment (copies the data flow above cannot follow: block copies of
            a record that holds pointer fields, pointers built in the stack frame, ...).
The source register is followed backwards inside the basic block (no label, no branch in
between) through TAX/TXA/TAY/TYA/TXY/TYX and PHA/PLA pairs are not followed. A store that is
indexed and whose operand lies in a RAM array declared `of=Struct` declares that field in every
record of the array; other indexed stores declare nothing (use a seed).
"""
import argparse
import bisect
import collections
import os
import re
import struct
import sys
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
WRAM = 0x20000


# ---- shift map --------------------------------------------------------------------------------

def to_off(addr):
    """HiROM address -> file offset, or None for non-ROM."""
    b, a = addr >> 16, addr & 0xFFFF
    if b >= 0xC0:
        return ((b & 0x3F) << 16) | a
    if 0x40 <= b < 0x7E:
        return ((b & 0x3F) << 16) | a
    if (b & 0x7F) < 0x40 and a >= 0x8000:
        return ((b & 0x3F) << 16) | a
    return None


class ShiftMap:
    def __init__(self, path):
        self.pieces = []                       # (start off, end off, new off)
        for line in open(path, encoding="utf-8"):
            c = line.rstrip("\n").split("\t")
            if len(c) != 3 or ":" not in c[0] or line.startswith("#"):
                continue
            try:
                a = to_off(int(c[0].replace(":", ""), 16))
                e = to_off(int(c[1].replace(":", ""), 16) - 1)
                n = to_off(int(c[2].replace(":", ""), 16))
            except ValueError:
                continue
            if a is None or e is None or n is None:
                continue
            self.pieces.append((a, e + 1, n))
        self.pieces.sort()
        self.starts = [p[0] for p in self.pieces]

    def off(self, o):
        i = bisect.bisect_right(self.starts, o) - 1
        if i >= 0 and o < self.pieces[i][1]:
            return self.pieces[i][2] + (o - self.pieces[i][0])
        return None

    def image(self, addr):
        """Address (bank:offset) -> the address of the same byte in the shifted ROM (low 16 bits
        and bank as the HiROM offset gives them), or None."""
        o = to_off(addr)
        if o is None:
            return None
        n = self.off(o)
        if n is None and o > 0:
            p = self.off(o - 1)                 # one past the end of a piece
            n = p + 1 if p is not None else None
        return n


# ---- WRAM delta streams ------------------------------------------------------------------------

MAGIC = b"WRAMDLT1"


def record(args):
    sys.path.insert(0, HERE)
    import numpy as np
    import shutil
    import inputs as inp
    import mesen
    out = os.path.abspath(args.out)
    home = out + ".home"
    shutil.rmtree(home, ignore_errors=True)
    os.makedirs(home)
    src = inp.InputSource.from_file(args.inputs)
    frames = args.frames or src.total_frames()
    m = mesen.Mesen(home)
    m.load(os.path.abspath(args.rom))
    ctx = type("Ctx", (), {})()
    ctx.m, ctx.frame, ctx.rom = m, 0, args.rom
    comp = zlib.compressobj(6)
    f = open(out, "wb")
    f.write(MAGIC)
    prev = np.zeros(WRAM, dtype=np.uint8)
    log = []

    def emit(b):
        f.write(comp.compress(b))

    def on_frame(mm, frame):
        ctx.frame = frame
        cur = np.frombuffer(mm.wram(), dtype=np.uint8).copy()
        idx = np.flatnonzero(cur != prev)
        runs = []
        if len(idx):
            brk = np.flatnonzero(np.diff(idx) > 4) + 1
            for seg in np.split(idx, brk):
                s, e = int(seg[0]), int(seg[-1]) + 1
                runs.append((s, cur[s:e].tobytes()))
        emit(struct.pack("<II", frame, len(runs)))
        for s, b in runs:
            emit(struct.pack("<IH", s, len(b)) + b)
        prev[:] = cur
        mask, _ev = src.next(ctx)
        mask = mask or 0
        mm.set_input(inp.mask_to_names(mask))
        log.append(inp.mask_to_field(mask))

    mask, _ev = src.next(ctx)
    mask = mask or 0
    m.set_input(inp.mask_to_names(mask))
    log.append(inp.mask_to_field(mask))
    try:
        n = m.run(on_frame, frames, timeout=args.timeout)
    finally:
        m.close()
        f.write(comp.flush())
        f.close()
        shutil.rmtree(home, ignore_errors=True)
    if args.inlog_out:
        with open(args.inlog_out, "w", encoding="utf-8", newline="\n") as g:
            g.write("\n".join(log) + "\n")
    print("recorded %d frames -> %s" % (n, args.out))


def read_stream(path):
    """Yield (frame, [(offset, bytes)]) from a delta stream."""
    d = zlib.decompressobj()
    with open(path, "rb") as f:
        if f.read(len(MAGIC)) != MAGIC:
            raise SystemExit("%s: not a WRAM delta stream" % path)
        buf = b""
        pos = 0
        while True:
            chunk = f.read(1 << 20)
            if chunk:
                buf = buf[pos:] + d.decompress(chunk)
            else:
                buf = buf[pos:] + d.flush()
            pos = 0
            while True:
                if len(buf) - pos < 8:
                    break
                frame, n = struct.unpack_from("<II", buf, pos)
                p = pos + 8
                runs = []
                ok = True
                for _ in range(n):
                    if len(buf) - p < 6:
                        ok = False
                        break
                    s, ln = struct.unpack_from("<IH", buf, p)
                    if len(buf) - p - 6 < ln:
                        ok = False
                        break
                    runs.append((s, buf[p + 6:p + 6 + ln]))
                    p += 6 + ln
                if not ok:
                    break
                yield frame, runs
                pos = p
            if not chunk:
                return


# ---- declarations ------------------------------------------------------------------------------

def parse_ranges(path):
    out = []
    if not path:
        return out
    for line in open(path, encoding="utf-8"):
        line = line.split("#", 1)[0].strip()
        if not line:
            continue
        a, _, b = line.partition("-")
        out.append((int(a, 16), int(b or a, 16)))
    return out


def load_decl(path):
    """-> {WRAM offset of a byte: (cell offset, size, bank, decl index)}, [decl lines]."""
    cover = {}
    lines = []
    for line in open(path, encoding="utf-8"):
        if line.startswith("#") or not line.strip():
            continue
        c = line.rstrip("\n").split("\t")
        lines.append(c)
        k = len(lines) - 1
        cell, size, bank = int(c[0], 16), int(c[1]), int(c[2], 16)
        stride, count = int(c[3], 16), int(c[4])
        for i in range(count):
            o = cell + i * stride
            for j in range(size):
                cover.setdefault(o + j, (o, size, bank, k))
    return cover, lines


def classify(args):
    import numpy as np
    sm = ShiftMap(args.map)
    cover, dlines = load_decl(args.decl)
    excl = np.zeros(WRAM, dtype=bool)
    for a, b in parse_ranges(args.exclude):
        excl[a:b + 1] = True
    wa = np.zeros(WRAM, dtype=np.uint8)
    wb = np.zeros(WRAM, dtype=np.uint8)
    used = collections.Counter()
    bad_frames = []
    bad_cells = collections.Counter()
    first_bad = {}
    frames = 0
    max_diff = 0
    for (fa_, ra), (fb_, rb) in zip(read_stream(args.a), read_stream(args.b)):
        if fa_ != fb_:
            raise SystemExit("frame numbers out of step: %d / %d" % (fa_, fb_))
        for s, b in ra:
            wa[s:s + len(b)] = np.frombuffer(b, dtype=np.uint8)
        for s, b in rb:
            wb[s:s + len(b)] = np.frombuffer(b, dtype=np.uint8)
        frames = fa_
        idx = np.flatnonzero((wa != wb) & ~excl)
        if not len(idx):
            continue
        max_diff = max(max_diff, len(idx))
        nbad = 0
        seen = set()
        for o in idx.tolist():
            c = cover.get(o)
            if c is None:
                nbad += 1
                bad_cells[o] += 1
                first_bad.setdefault(o, (fa_, int(wa[o]), int(wb[o])))
                continue
            cell, size, bank, k = c
            if cell in seen:
                continue
            seen.add(cell)
            va = int(wa[cell]) | int(wa[cell + 1]) << 8
            vb = int(wb[cell]) | int(wb[cell + 1]) << 8
            if size == 3:
                va |= int(wa[cell + 2]) << 16
                vb |= int(wb[cell + 2]) << 16
                n = sm.image(va)
                ok = n is not None and (n & 0x3FFFFF) == (to_off(vb) or -1)
            else:
                n = sm.image((bank << 16) | va)
                ok = n is not None and (n & 0xFFFF) == vb and (n >> 16) == (to_off(bank << 16) >> 16)
            if ok:
                used[k] += 1
            else:
                for j in range(size):
                    if wa[cell + j] != wb[cell + j]:
                        nbad += 1
                        bad_cells[cell + j] += 1
                        first_bad.setdefault(cell + j, (fa_, va, vb))
        if nbad:
            bad_frames.append((fa_, nbad))
    print("frames %d; most differing bytes in one frame %d; declarations %d (%d used)" % (
        frames, max_diff, len(dlines), len(used)))
    print("frames with unexplained bytes: %d" % len(bad_frames))
    if bad_frames:
        ws = []
        for f, _n in bad_frames:
            if ws and ws[-1][1] == f - 1:
                ws[-1][1] = f
            else:
                ws.append([f, f])
        print("  windows: " + " ".join("%d-%d" % (a, b) if b > a else str(a) for a, b in ws[:30]))
        print("unexplained cells (WRAM offset: frames differing, first frame, value a -> b):")
        for o, n in sorted(bad_cells.items(), key=lambda t: (first_bad[t[0]][0], t[0]))[:args.list]:
            f, va, vb = first_bad[o]
            print("  %05X  %6d  first %d  %X -> %X" % (o, n, f, va, vb))
    if args.used:
        print("declarations that explained a difference:")
        for k, n in sorted(used.items()):
            print("  %6d  %s" % (n, "\t".join(dlines[k])))
    return 1 if bad_frames else 0


# ---- deriving the declarations from the database ----------------------------------------------

def derive(args):
    sys.path.insert(0, os.path.join(ROOT, "tools", "dis"))
    import db as dbmod
    import trace as tracemod
    import analysis
    from c816 import OPS
    database = dbmod.DB()
    img = tracemod.load_image(database)
    prog = analysis.Program(img, database)

    ident = re.compile(r"[A-Za-z_@][A-Za-z0-9_@]*")

    def operand_bank(site):
        """Bank of the ROM label an immediate at `site` is written as, or None."""
        t = prog.immptr.get(site)
        if t is None:
            ent = database.operands.get(_addr(site))
            if ent is None:
                return None
            text = ent[0]
            for nm in ident.findall(text):
                lab = prog.label_by_name.get(nm)
                if lab is not None:
                    t = lab.off
                    break
            if t is None:
                return None
        r = prog.region_of(t)
        if r is None or t >= prog.n:
            return None
        return prog.run_bank(t)

    def _addr(off):
        return (prog.run_bank(off) << 16) | (off & 0xFFFF)

    # ROM bytes inside pointer fields / pointer tables -> (field start, size, bank of the target)
    field_at = {}
    for o, (size, t, a24) in prog.ptr_fields.items():
        for j in range(size):
            field_at[o + j] = (o, size, a24 >> 16)
    for to, tab in prog.table_at.items():
        ents = getattr(tab, "entries", None) or []
        size = getattr(tab, "size", 2) or 2
        for i, t in enumerate(ents):
            if t is None:
                continue
            o = to + i * size
            bank = prog.run_bank(t) if isinstance(t, int) and t < prog.n and prog.region_of(t) else None
            if bank is None:
                continue
            for j in range(size):
                field_at.setdefault(o + j, (o, size, bank))

    LOADS = {0xA9: "A", 0xA2: "X", 0xA0: "Y"}               # immediates
    STORE_REG = {}
    for op, (mn, mode) in enumerate(OPS):
        if mn in ("STA", "STX", "STY"):
            STORE_REG[op] = mn[2]
    breaks = set(prog.labels) | set(prog.routines)

    def wram_of(ins):
        a, assumed = prog.mem_address(ins)
        if a is None:
            return None
        k = analysis.Program.ram_key(a)
        return None if k is None else k - 0x7E0000

    def record_base(ins, w):
        """For an indexed store into an of=Struct array: (array start, struct size, count, field offset)."""
        mode = OPS[ins.op][1]
        if mode not in ("ax", "ay", "alx", "dx", "dy"):
            return None
        hit = prog.ram_lookup(0x7E0000 + w, None)
        if hit is None:
            return None
        sym, d = hit
        of = (sym.args or {}).get("of")
        st = database.structs.get(of) if of else None
        if st is None or not st.size:
            return None
        start = analysis.Program.ram_key(sym.addr) - 0x7E0000
        count = max(1, sym.size // st.size) if getattr(sym, "size", None) else 1
        return start, st.size, count, d % st.size

    def source(off, reg, depth=0):
        """Walk back from the store at off to the instruction that put the value into `reg`.
        -> ("imm", bank, site) | ("field", bank, site) | ("cell", wram, site) | None."""
        o = off
        steps = 0
        while steps < 24:
            if o in breaks and o != off:
                return None
            ins = prog.prev_insn(o)
            if ins is None:
                return None
            p = ins.off
            mn, mode = OPS[ins.op]
            if mn in ("JSR", "JSL", "RTS", "RTL", "RTI", "JMP", "JML", "BRA", "BRL") or mode == "r":
                return None
            if reg == "A" and mn in ("TXA", "TYA"):
                reg = mn[1]
            elif reg == "X" and mn in ("TAX", "TYX"):
                reg = "A" if mn == "TAX" else "Y"
            elif reg == "Y" and mn in ("TAY", "TXY"):
                reg = "A" if mn == "TAY" else "X"
            elif mn in ("LDA", "LDX", "LDY") and mn[2] == reg:
                if mode in ("im", "ix", "i8"):
                    b = operand_bank(p)
                    return ("imm", b, p) if b is not None else None
                a, _assumed = prog.mem_address(ins)
                if a is None:
                    return None
                ro = to_off(a) if (a >> 16) not in (0x7E, 0x7F) and not ((a >> 16) & 0x7F < 0x40 and (a & 0xFFFF) < 0x8000) else None
                if ro is not None:
                    if mode in ("ax", "ay", "alx"):
                        # a table read: every field of the table must be a pointer field of one bank
                        f = field_at.get(ro)
                        return ("field", f[2], p) if f is not None and f[0] == ro else None
                    f = field_at.get(ro)
                    return ("field", f[2], p) if f is not None and f[0] == ro else None
                k = analysis.Program.ram_key(a)
                if k is not None and mode in ("a", "d", "al"):
                    return ("cell", k - 0x7E0000, p)
                return None
            elif mn.startswith("LD") or mn.startswith("PL") or (mn.startswith("T") and mn.endswith(reg) and len(mn) == 3):
                if mn[-1] == reg or mn == "PL" + reg:
                    return None
            elif reg == "A" and mn in ("ADC", "SBC", "INC", "DEC", "CLC", "SEC", "REP", "SEP"):
                pass                               # pointer arithmetic / flag changes keep the pointer
            elif reg == "A" and mn in ("AND", "ORA", "EOR", "ASL", "LSR", "ROL", "ROR", "XBA", "TDC", "TSC"):
                return None
            elif reg in ("X", "Y") and mn in ("IN" + reg, "DE" + reg):
                pass
            o = p
            steps += 1
        return None

    decls = {}                     # (cell, size, stride, count) -> (bank, evidence)
    pending = []                   # (target decl key, source wram cell, site, evidence) for copies
    for off in prog.insn_offs:
        ins = prog.insn[off]
        reg = STORE_REG.get(ins.op)
        if reg is None:
            continue
        w = wram_of(ins)
        if w is None or w >= WRAM:
            continue
        rb = record_base(ins, w)
        if rb is not None:
            start, size_, count, field = rb
            key = (start + field, 2, size_, count)
        elif OPS[ins.op][1] in ("a", "d", "al"):
            key = (w, 2, 0, 1)
        else:
            continue
        s = source(off, reg)
        if s is None:
            continue
        here = "%02X:%04X" % (prog.run_bank(off), off & 0xFFFF)
        if s[0] in ("imm", "field"):
            ev = "%s store at %s of the %s loaded at %02X:%04X" % (
                s[0], here, "immediate" if s[0] == "imm" else "pointer field", prog.run_bank(s[2]), s[2] & 0xFFFF)
            decls.setdefault(key, (s[1], ev))
        else:
            pending.append((key, s[1], here))
    # copies, to a fixpoint
    changed = True
    while changed:
        changed = False
        for key, src_cell, here in pending:
            if key in decls:
                continue
            for k2, (bank, _ev) in list(decls.items()):
                c2, sz, stride, count = k2
                if any(c2 + i * max(stride, 1) == src_cell for i in range(count)):
                    decls[key] = (bank, "copy store at %s of pointer cell %05X" % (here, src_cell))
                    changed = True
                    break
    # seeds
    for (a, size, bank, stride, count, file, line) in getattr(database, "wramptr_seeds", []):
        decls[(analysis.Program.ram_key(a) - 0x7E0000, size, stride or 0, count or 1)] = (
            bank, "seed %s:%d" % (os.path.basename(file), line))
    seeds_path = os.path.join(ROOT, "db", "seeds.txt")
    for n, line in enumerate(open(seeds_path, encoding="utf-8"), 1):
        mo = re.match(r"\s*wramptr\s+([0-9A-Fa-f]{2}):?([0-9A-Fa-f]{4})\s+(ptr16|ptr24)\s+bank=([0-9A-Fa-f]{2})"
                      r"(?:\s+stride=\$?([0-9A-Fa-f]+))?(?:\s+count=(\d+))?", line)
        if mo:
            a = int(mo.group(1) + mo.group(2), 16)
            k = analysis.Program.ram_key(a) - 0x7E0000
            decls[(k, 2 if mo.group(3) == "ptr16" else 3, int(mo.group(5) or "0", 16), int(mo.group(6) or 1))] = (
                int(mo.group(4), 16), "seed seeds.txt:%d" % n)
    rows = sorted(decls.items())
    with open(args.out, "w", encoding="utf-8", newline="\n") as f:
        f.write("# WRAM pointer cells derived by tools/emu/wramptr.py decl -- generated, do not edit.\n")
        f.write("# cell(WRAM offset)\tsize\tbank\tstride\tcount\tevidence\n")
        for (cell, size, stride, count), (bank, ev) in rows:
            f.write("%05X\t%d\t%02X\t%X\t%d\t%s\n" % (cell, size, bank, stride, count, ev))
    print("%d pointer cells declared -> %s" % (len(rows), args.out))


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[1],
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("record")
    p.add_argument("--rom", required=True)
    p.add_argument("--inputs", required=True)
    p.add_argument("--out", required=True)
    p.add_argument("--frames", type=int)
    p.add_argument("--inlog-out")
    p.add_argument("--timeout", type=float)
    p = sub.add_parser("classify")
    p.add_argument("--a", required=True)
    p.add_argument("--b", required=True)
    p.add_argument("--map", required=True)
    p.add_argument("--decl", required=True)
    p.add_argument("--exclude")
    p.add_argument("--list", type=int, default=40)
    p.add_argument("--used", action="store_true", help="list the declarations that explained a difference")
    p = sub.add_parser("decl")
    p.add_argument("--out", required=True)
    args = ap.parse_args(argv)
    if args.cmd == "record":
        record(args)
        return 0
    if args.cmd == "decl":
        derive(args)
        return 0
    return classify(args)


if __name__ == "__main__":
    sys.exit(main())
