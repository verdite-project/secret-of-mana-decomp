#!/usr/bin/env python3
"""Derive register contexts (and other generated relocation data) from the code map.

    python tools/dis/reloc.py                 rewrite db/modules/*/context.auto.txt
    python tools/dis/reloc.py --check         report what would change, write nothing
    python tools/dis/reloc.py --stats         also print known/unknown/conflict counts per module
    python tools/dis/reloc.py --why ADDR      where D and DB stop being known for the routine at ADDR

Inputs : the code map (db/modules/*/code.txt), db/seeds.txt (`entry`, `ijump` lines), hand-written
         context.txt ranges that start at a routine entry (taken as that routine's entry state).
Output : db/modules/<module>/context.auto.txt -- D and DB per run of instructions, in the syntax of
         context.txt. Hand-written context.txt always wins over it (docs/database.md).

Run it after the code map or the entry contexts change (trace.py, new `entry` lines, a context.txt
entry at a routine start). The propagation crosses modules, so it always rewrites every module.
See tools/dis/regs.py for the method.
"""
import os
import sys
import time
import collections

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import c816                      # noqa: E402
from c816 import OPS, to_off, canon, fa, parse_addr   # noqa: E402
import db as dbmod               # noqa: E402
import trace as tracemod         # noqa: E402
import analysis                  # noqa: E402
import regs                      # noqa: E402
import ptrs                      # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

AUTO_CTX = "context.auto.txt"
AUTO_OPS = "operands.auto.txt"
AUTO_DATA = "data.auto.txt"
HEAD_DATA = ("# Pointer fields derived by tools/dis/reloc.py (tools/dis/ptrs.py) -- do not edit.\n"
             "# Words/longs inside data or codec ranges that the generator writes as label references.\n")
HEAD_OPS = ("# Operand expressions derived by tools/dis/reloc.py (tools/dis/ptrs.py) -- do not edit.\n"
            "# A hand-written operands.txt line for the same address always wins. After `#`: the evidence.\n")
HEAD = ("# Register contexts derived by tools/dis/reloc.py -- do not edit; generated from the code map.\n"
        "# Hand-written context.txt in this directory always wins over these lines.\n"
        "# D=frame-$0D: direct page is the routine's stack frame (D = S at routine entry - $0D).\n")


def entry_asserts(database, prog):
    """{entry offset: {"D": v, "DB": v}} from `entry` lines and hand-written context.txt ranges that
    start at an instruction."""
    out = {}
    for c in database.contexts:
        if getattr(c, "auto", False):
            continue
        o = to_off(c.start)
        if o is None or o not in prog.insn:
            continue
        for key in ("D", "DB"):
            raw = c.regs.get(key)
            if raw is None:
                continue
            try:
                out.setdefault(o, {})[key] = c816.parse_num(raw)
            except ValueError:
                pass
    for (a, rg, _f, _l) in database.entries:
        o = to_off(a)
        if o is not None and o in prog.insn:
            out.setdefault(o, {}).update(rg)
    return out


def compute(database=None):
    database = database or dbmod.DB()
    img = tracemod.load_image(database)
    prog = analysis.Program(img, database)
    rc = regs.RegContexts(prog, entry_asserts(database, prog))
    rc.run()
    return database, prog, rc


def fmt(key, v):
    if v[0] == "const":
        return "%s=$%04X" % (key, v[1]) if key == "D" else "%s=$%02X" % (key, v[1])
    if v[0] == "frame":
        k = v[1]
        return "D=frame" if k == 0 else ("D=frame-$%02X" % -k if k < 0 else "D=frame+$%02X" % k)
    return None


def render(database, prog, rc):
    per = collections.defaultdict(list)
    for reg in prog.regions:
        cur = None                                   # [start off, end off, text]
        i0 = __import__("bisect").bisect_left(prog.insn_offs, reg.off)
        for off in prog.insn_offs[i0:]:
            if off >= reg.offend:
                break
            ins = prog.insn[off]
            parts = [p for p in (fmt("D", rc.d.get(off, ("unknown",))), fmt("DB", rc.db.get(off, ("unknown",)))) if p]
            text = " ".join(parts)
            if cur is not None and cur[1] == off and cur[2] == text:
                cur[1] = off + ins.ln
                continue
            if cur is not None and cur[2]:
                per[reg.module].append(cur)
            cur = [off, off + ins.ln, text]
        if cur is not None and cur[2]:
            per[reg.module].append(cur)
    out = {}
    for mod in database.module_names():
        lines = [HEAD]
        for (s, e, text) in per.get(mod, ()):
            cs = canon(s)
            lines.append("%s-%s %s\n" % (fa(cs), fa(cs + (e - s)), text))
        out[mod] = "".join(lines)
    return out


def previous_runtime_lines(database):
    out = []
    for mod in database.module_names():
        path = os.path.join(database.dir, "modules", mod, AUTO_OPS)
        if not os.path.isfile(path):
            continue
        with open(path, encoding="utf-8") as f:
            for line in f:
                if "# banktable runtime" not in line:
                    continue
                head, why = line.rstrip("\n").split("  # ", 1)
                a, expr = head.split(None, 1)
                o = to_off(parse_addr(a))
                if o is not None:
                    out.append((o, expr, why))
    return out


def render_operands(database, prog, found):
    per = collections.defaultdict(list)
    for site, (expr, why) in sorted(found.items()):
        if canon(site) in database.operands and canon(site) not in database.operands_auto:
            continue                                  # a hand-written override wins
        per[prog.region_of(site).module].append("%s %s  # %s\n" % (fa(canon(site)), expr, why))
    out = {}
    for mod in database.module_names():
        out[mod] = HEAD_OPS + "".join(per.get(mod, ()))
    return out


def codec_pointer_fields(prog):
    """Pointer words inside codec ranges that the codec itself writes from labels (its text form
    rebuilds them), so they must follow the link: [(image offset, n words, bank, why)].

    Codecs that export `pointer_fields(texts) -> [(ROM address, target)]` (the listing decoded from
    the ROM, so this is a pure function of the ROM): anim (bank $D1 scripts and tables, sprite piece
    lists in $D0/$D3/$D4); columns of other codecs that hold anim labels (the vm type table); the set-up object codec
    (action scripts, sprite scripts and frames: its extractor's `*_ptrfields` report)."""
    sys.path.insert(0, os.path.join(ROOT, "tools", "formats"))
    from anim import bank as animbank            # noqa: E402
    with open(os.path.join(ROOT, "baserom.sfc"), "rb") as f:
        rom = f.read()
    texts = list(animbank.extract(rom)[0].items())
    fields = [(a, t, "anim codec label words") for (a, t) in animbank.pointer_fields(texts)]
    # the vm codec's type table (Ai_TypeTable D0:0000, 256 x 16 bytes) writes the animation columns
    # +5 / +7 / +$B / +$D from the anim codec's labels (tools/formats/vm/ai.py ANIM_FIELDS); a value
    # that is not a label address stays a number there (types $F6-$F8) and is left raw here too
    anim_addrs = set(animbank.assemble(texts)[1].values())
    for t in range(256):
        for k in (0x5, 0x7, 0xB, 0xD):
            a = 0xD00000 + 16 * t + k
            o = to_off(a)
            v = rom[o] | (rom[o + 1] << 8)
            if (0xD10000 | v) in anim_addrs:
                fields.append((a, 0xD10000 | v, "vm type table, anim label columns"))
    # the set-up object codec (tools/formats/setup): every word its text writes from a label or a
    # routine name (`NAME@XXXX`), as reported by its extractor (`cli.py ptrfields` prints the same list)
    from setup import parts as setupparts       # noqa: E402
    _, rep = setupparts.extract(rom)
    seen = set(a for (a, _t, _w) in fields)
    for k in sorted(rep):
        if k.endswith("_ptrfields"):
            for (a, bank) in sorted(rep[k]):
                if a not in seen:
                    seen.add(a)
                    o = to_off(a)
                    v = rom[o] | (rom[o + 1] << 8)
                    fields.append((a, (bank << 16) | v, "setup codec label words"))
    # the misc codec (tools/formats/misc): `.word LABEL[+-N]` and the `.fxeffect list=LABEL` field are
    # written from labels of the codec's own texts, so those words must follow the link too
    from misc import parts as miscparts         # noqa: E402
    from misc import statements as miscstmts    # noqa: E402
    from setup.listing import Assembler, Expr   # noqa: E402
    mtexts, _ = miscparts.extract(rom)
    _img, mlabels, items = Assembler(miscstmts.FORMATS).assemble(list(mtexts.items()))
    fx_list = sum(n for (k, n, _kind) in miscstmts.FX_FIELDS[:3])          # offset of `list`
    for it in items:
        words = []
        if it.op == ".word":
            words = [(it.addr + 2 * k, arg) for k, arg in enumerate(it.args)]
        elif it.op == ".fxeffect":
            kv = dict(tok.partition("=")[::2] for tok in it.args)
            words = [(it.addr + fx_list, kv.get("list", "").strip())]
        for a, arg in words:
            e = Expr(arg.strip(), it.where)
            if e.label is None or a in seen:
                continue
            t = e.resolve(mlabels)
            if to_off(t) is None:
                continue
            seen.add(a)
            fields.append((a, t, "misc codec label words"))
    runs = []
    for (a, t, why) in sorted(fields):
        o = to_off(a)
        if o is None:
            continue
        bank = t >> 16
        if runs and runs[-1][0] + 2 * runs[-1][1] == o and runs[-1][2] == bank and runs[-1][3] == why:
            runs[-1][1] += 1
        else:
            runs.append([o, 1, bank, why])
    return runs


def render_tables(database, prog, tables, tables24, extra=()):
    per = collections.defaultdict(list)
    rows = [(to, "%s +$%X ptr16 bank=%02X  # %s\n" % (fa(canon(to)), 2 * n, bank, why)) for to, (n, bank, why) in tables.items()]
    rows += [(to, "%s +$%X ptr16 bank=%02X  # %s\n" % (fa(canon(to)), 2 * n, bank, why)) for (to, n, bank, why) in extra]
    rows += [(to, "%s +$%X ptr24  # %s\n" % (fa(canon(to)), 3 * n, why)) for to, (n, why) in tables24.items()]
    # a data-flow table that lies inside a codec feed run of the same bank says nothing new
    feed = [(to, to + 2 * n, bank) for (to, n, bank, _w) in extra]
    rows = [r for r in rows[:len(tables)] if not any(
        a <= r[0] and r[0] + 2 * tables[r[0]][0] <= e and tables[r[0]][1] == b for (a, e, b) in feed)] + rows[len(tables):]
    runs = []                    # consecutive fields of one seed line become one row
    rom = None
    for (a, size, bank, file, line) in database.ptrfield_seeds:
        to = to_off(a)
        if isinstance(bank, tuple):                 # bankat=+N: the entry's own bank byte
            if rom is None:
                with open(os.path.join(ROOT, "baserom.sfc"), "rb") as f:
                    rom = f.read()
            bo = to_off(a + bank[1])
            bank = rom[bo] if bo is not None else None
            if bank is None or bank < 0xC0 and not 0x40 <= bank < 0x7E:
                continue
        if to is None or prog.region_of(to) is None:
            continue
        if runs and runs[-1][1:5] == [size, bank, file, line] and runs[-1][0] + runs[-1][5] == to and \
                prog.region_of(runs[-1][0]) is prog.region_of(to):
            runs[-1][5] += size
            continue
        runs.append([to, size, bank, file, line, size])
    for (to, size, bank, file, line, n) in runs:
        rows.append((to, "%s +$%X %s%s  # ptrfield, %s:%d\n" % (
            fa(canon(to)), n, "ptr16" if size == 2 else "ptr24", " bank=%02X" % bank if bank is not None else "",
            os.path.basename(file), line)))
    for to, line in sorted(rows):
        per[prog.region_of(to).module].append(line)
    return {mod: HEAD_DATA + "".join(per.get(mod, ())) for mod in database.module_names()}


def counts(prog, rc, by_module=False):
    """Instructions with a DP operand (D) and with an absolute data operand (DB): known / ..."""
    res = collections.defaultdict(collections.Counter)
    for off in prog.insn_offs:
        ins = prog.insn[off]
        mode = OPS[ins.op][1]
        mod = prog.region_of(off).module if by_module else "all"
        if mode in analysis.DP_MODES:
            res[mod]["D " + rc.d.get(off, ("unknown",))[0]] += 1
        elif mode in analysis.ABS_MODES and ins.op not in (0x20, 0x4C, 0xF4):
            res[mod]["DB " + rc.db.get(off, ("unknown",))[0]] += 1
    return res


def main(argv):
    check = "--check" in argv
    t0 = time.time()
    database, prog, rc = compute()
    if "--why" in argv:
        a = to_off(parse_addr(argv[argv.index("--why") + 1]))
        r = prog.routine_of(a) if a not in rc.sym else a
        for i, name in ((0, "D"), (1, "DB")):
            print("%s: entry value %s" % (name, rc.entry.get(r, ["?", "?"])[i]))
            for (o, why, s, stk) in rc.explain(r, i):
                print("  %s %s" % (fa(canon(o)), why))
        return 0
    per = render(database, prog, rc)
    rr_path = argv[argv.index("--romread") + 1] if "--romread" in argv else os.environ.get("SOM_ROMREAD")
    fnd = ptrs.Finder(prog, rc, ptrs.load_coverage(ROOT) if "--cov" in argv else None,
                      ptrs.load_romread(rr_path) if rr_path else None)
    found = fnd.run()
    if not rr_path:
        # runtime-derived lines cannot be recomputed without the read log: keep the committed ones
        for (site, expr, why) in previous_runtime_lines(database):
            if site not in found:
                found[site] = (expr, why)
                fnd.why[why.split()[0]] += 1
    opers = render_operands(database, prog, found)
    tabs = render_tables(database, prog, fnd.tables, fnd.tables24, codec_pointer_fields(prog))
    changed = []
    todo = [(mod, AUTO_CTX, text) for mod, text in per.items()] + [(mod, AUTO_OPS, text) for mod, text in opers.items()] + \
        [(mod, AUTO_DATA, text) for mod, text in tabs.items()]
    for mod, fname, text in todo:
        path = os.path.join(database.dir, "modules", mod, fname)
        try:
            with open(path, "r", encoding="utf-8") as f:
                old = f.read()
        except OSError:
            old = None
        if old == text or (old is None and text in (HEAD_OPS, HEAD_DATA)):
            continue
        changed.append("%s/%s" % (mod, fname))
        if not check and os.path.isdir(os.path.dirname(path)):
            with open(path, "w", encoding="utf-8", newline="\n") as f:
                f.write(text)
    c = counts(prog, rc)["all"]
    nd = sum(v for k, v in c.items() if k.startswith("D "))
    nb = sum(v for k, v in c.items() if k.startswith("DB "))
    print("direct-page operands: %d; D known %d, stack frame %d, conflicting %d, unknown %d" % (
        nd, c["D const"], c["D frame"], c["D conflict"], c["D unknown"]))
    print("absolute data operands: %d; DB known %d, conflicting %d, unknown %d" % (
        nb, c["DB const"], c["DB conflict"], c["DB unknown"]))
    print("contexts %d (%d dropped continuation seeds, %d weak), %d analyses" % (
        len(rc.sym), len(rc.dropped), len(rc.weak), rc.rounds))
    if "--stats" in argv:
        for mod, c in sorted(counts(prog, rc, True).items()):
            print("  %-12s D %5d known %5d frame %4d unknown %4d conflict | DB %5d known %4d unknown %4d conflict" % (
                mod, c["D const"], c["D frame"], c["D unknown"], c["D conflict"],
                c["DB const"], c["DB unknown"], c["DB conflict"]))
    print("pointer immediates: %d (%s)" % (len(found), ", ".join("%s %d" % kv for kv in sorted(fnd.why.items()))))
    print("pointer tables: %d (%d entries)" % (len(fnd.tables), sum(t[0] for t in fnd.tables.values())))
    print("%s %s" % ("would change:" if check else "changed:", ", ".join(changed) if changed else "nothing"))
    print("time %.1fs" % (time.time() - t0))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
