"""Interior labels of the codec ranges: the sub-tables, lists and records inside a range that
code or other data refer to, published as database labels.

A codec range gets one label from its manifest (`label=` in db/assets/<codec>.txt).  The
tables inside it are labelled only in the codec's text form (assets/<codec>/*.txt), so the
generated source can only write `Window_Tables+12`.  This module turns the text labels into
project names (CLAUDE.md naming style) and writes them, one file per codec, in the format of
db/modules/<module>/labels.txt:

    db/assets/labels/<codec>/labels.txt      <address> <kind> <name>   # <codec text label>

    python tools/formats/codeclabels.py print [CODEC ...] [--src-root DIR]
    python tools/formats/codeclabels.py write                 rewrite db/assets/labels/*/labels.txt
    python tools/formats/codeclabels.py check                 files up to date, names unique

`python tools/formats/<codec>/cli.py labels` prints the same lines for one codec.

Addresses are those of the original layout (the codec texts extracted from the ROM), so the
files are a pure function of the ROM and the codec code.  With `--src-root DIR` the texts
under DIR/<codec>/ are assembled instead: the addresses of an edited (moved) layout, the
input a generator needs to place the labels when a codec's built bytes differ from the ROM.

What is published (counts in docs/handoff/data6.md):
  misc    every label of the text (all are project-style names; items of a list/block run
          are `<table>_<address>`), except the label at a range start (the manifest has it)
  setup   per scripted object (boss, prefix = the name of its init routine): record, action
          table, extra-state table, action lists (start/hit list by role from the record,
          others `<Boss>_ActionList_<address>`), action scripts (`<Boss>_ActionNN` by action
          number, unnumbered ones `<Boss>_ActionScript_<address>`), list tables; sprite
          scripts by index (`SetupAnim_ScriptNNN`), palettes by index (`SetupPal_NNN`).
          Not: frames and BG blocks (only address names in the text).
  anim    the tables: animation / attack tables by type or weapon, frame lists, piece tables,
          weapon offset tables.  Not: the scripts and piece records (`pc_`, dotted names).
  tables  none: every sub-table of the stat records is a manifest range of its own.
  gfx     none: the ranges are pictures and palettes; frame records carry no text labels.
  lz      none (one blob per range).

Hook for the generator (tools/dis, not this module): read db/assets/labels/*/labels.txt as
labels with a lower precedence than db/modules/*/labels.txt (as manifest `label=`); see
docs/handoff/data6.md.  Until then a line `extra <module> assets/labels/<codec>/labels.txt`
in db/modules.txt loads a file as that module's labels (lint warns about addresses outside
the module).
"""

import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, HERE)

OUT_DIR = os.path.join(ROOT, "db", "assets", "labels")
CODECS = ("misc", "setup", "anim", "tables", "gfx")
IDENT = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")
STYLE = re.compile(r"^[A-Z][A-Za-z0-9]*(_[A-Za-z0-9]+)*$")
# tools/lint.py: a name that carries an address.  Such a codec label (an item of a list or block
# run, `Menu_TileBlocks_76E3`, `Mantis_ActionList_D09A`) is published without a name: the label
# exists (automatic name data_XXXXXX), the codec label is kept in the comment.
ADDR_IN_NAME_RE = re.compile(r"(?:^|_)(?:[CD][0-9A-F]|7[EF])[0-9A-F]{4}(?:_|$)|_[0-9A-Fa-f]{4,6}$")

# names that the code proves better than the generated rule (address -> name), with evidence
OVERRIDES = {
    # 12 list addresses read `lda f:,x` by targetDir in Aegagropilon_IdleListMode0 (C2:51C4), data3
    0xC2DAD2: "Aegagropilon_WalkLists",
}


def fa(a):
    return "%02X:%04X" % (a >> 16, a & 0xFFFF)


def off(a):
    return ((a >> 16) & 0x3F) << 16 | (a & 0xFFFF)


def read_rom():
    with open(os.path.join(ROOT, "baserom.sfc"), "rb") as f:
        return f.read()


def _texts(mod_load, extract, file_names, rom, src):
    """[(file, text)]: from the ROM, or from src (missing files from the ROM)."""
    gen = extract(rom)[0]
    if src is None:
        return [(f, gen[f]) for f in file_names]
    out = []
    for f in file_names:
        p = os.path.join(src, f)
        if os.path.exists(p):
            with open(p, encoding="utf-8") as fh:
                out.append((f, fh.read()))
        else:
            out.append((f, gen[f]))
    return out


# ---------------------------------------------------------------- misc
def misc_labels(rom, src=None):
    from misc import parts
    texts = _texts(None, parts.extract, parts.file_names(), rom, src)
    _, labels = parts.assemble(texts)
    starts = {s for s, *_ in parts.ranges()}
    kinds = {}
    for p in parts.PARTS:
        for tabs in getattr(p, "LAYOUT", {}).values():
            for s, e, kind, cols, label, _c in tabs:
                kinds[label] = "table" if kind == "p" else "data"
    out = []
    for name, a in labels.items():
        if a in starts:
            continue
        base = re.sub(r"_[0-9A-F]{4}$", "", name)
        out.append((a, kinds.get(base, "data"), OVERRIDES.get(a, name), name))
    return out


# ---------------------------------------------------------------- setup
def setup_labels(rom, src=None):
    from setup import parts
    texts = _texts(None, parts.extract, parts.file_names(), rom, src)
    _, labels = parts.assemble(texts)
    starts = {s for s, *_ in parts.ranges()}
    # boss prefix per object: the routine name of record word 2 (`Mantis_Init@3D48`)
    boss = {}
    text = dict(texts).get("actions.txt", "")
    for m in re.finditer(r"^obj(\d+)_record:\n(?:.*\n){2}\s*\.rword\s+([A-Za-z0-9_]+)@", text, re.M):
        name = m.group(2)
        boss[int(m.group(1))] = name.split("_")[0] if "_" in name and not re.match(r"(sub|loc)_", name) \
            else "ScriptedObj%d" % int(m.group(1))
    records = sorted((a, int(n[3:-7])) for n, a in labels.items() if re.match(r"obj\d+_record$", n))
    roles = {}
    for a, n in records:
        o = off(a)
        start = 0xC20000 | rom[o + 12] | rom[o + 13] << 8
        hit = 0xC20000 | rom[o + 14] | rom[o + 15] << 8
        roles.setdefault(hit, "%s_HitList" % boss[n])
        roles[start] = "%s_StartList" % boss[n]

    def owner(a):
        best = None
        for ra, n in records:
            if ra <= a and (a >> 16) == (ra >> 16):
                best = n
        return boss.get(best)

    out = []
    for name, a in labels.items():
        if a in starts:
            continue
        new, kind = None, "data"
        m = re.match(r"obj(\d+)_(record|actions|extra_states|list_([0-9A-F]{4})|act_([0-9A-F]{2}))$", name)
        if m:
            b = boss[int(m.group(1))]
            what = m.group(2)
            if what == "record":
                new = "%s_Record" % b
            elif what == "actions":
                new, kind = "%s_ActionTable" % b, "table"
            elif what == "extra_states":
                new, kind = "%s_ExtraStates" % b, "table"
            elif m.group(3):
                new = roles.get(a, "%s_ActionList_%s" % (b, m.group(3)))
            else:
                new = "%s_Action%s" % (b, m.group(4))
        elif re.match(r"act_[0-9A-F]{4}$", name) and owner(a):
            new = "%s_ActionScript_%s" % (owner(a), name[4:])
        elif re.match(r"list_table_[0-9A-F]{4}$", name) and owner(a):
            new, kind = "%s_ListTable_%s" % (owner(a), name[11:]), "table"
        elif re.match(r"anim_\d+$", name):
            new = "SetupAnim_Script%s" % name[5:]
        elif re.match(r"pal_\d+$", name):
            new = "SetupPal_%s" % name[4:]
        elif re.match(r"cells_\d+$", name):
            new = "Setup_CellTable%s" % name[6:]
        if new is None:
            continue
        out.append((a, kind, OVERRIDES.get(a, new), name))
    return out


# ---------------------------------------------------------------- anim
ANIM_RULES = [
    (r"anim_t([0-9A-F]{2})$", "AnimTable_Type%s", "table"),
    (r"attack_t([0-9A-F]{2})$", "AttackTable_Type%s", "table"),
    (r"attack_(glove|sword|axe|spear|whip|bow|boomerang|javelin)$", "AttackTable_%s", "table"),
    (r"frames_t([0-9A-F]{2})$", "FrameList_Type%s", "table"),
    (r"frames_set(\d)$", "FrameList_Set%s", "table"),
    (r"wpieces_set([0-9A-F]{2})$", "Pieces_WeaponSet%s", "table"),
    (r"epieces_spell([0-9A-F]{2})_b(\d)$", "Pieces_Spell%s_B%s", "table"),
    (r"epieces_item([0-9A-F]{2})$", "Pieces_Item%s", "table"),
    (r"cpieces_spirit(\d)$", "Pieces_Spirit%s", "table"),
    (r"weapon_offsets_c(\d)_set(\d)$", "Anim_WeaponOffsets_C%s_Set%s", "data"),
]


def anim_labels(rom, src=None):
    from anim import bank
    gen = bank.extract(rom)[0]
    if src is None:
        texts = list(gen.items())
    else:
        texts = []
        for f in gen:
            p = os.path.join(src, f)
            texts.append((f, open(p, encoding="utf-8").read() if os.path.exists(p) else gen[f]))
    labels = bank.assemble(texts)[1]
    starts = {s for s, *_ in bank.RANGES}
    out = []
    for name, a in labels.items():
        if a in starts:
            continue
        for pat, fmt, kind in ANIM_RULES:
            m = re.match(pat, name)
            if m:
                g = tuple(x[0].upper() + x[1:] for x in m.groups())
                out.append((a, kind, OVERRIDES.get(a, fmt % g), name))
                break
    return out


def none_labels(rom, src=None):
    return []


PROVIDERS = {"misc": misc_labels, "setup": setup_labels, "anim": anim_labels,
             "tables": none_labels, "gfx": none_labels}


# ---------------------------------------------------------------- checks and output
def _db():
    sys.path.insert(0, os.path.join(ROOT, "tools", "dis"))
    import db as dbmod
    return dbmod.DB(load_code=False)


def collect(codecs=CODECS, src_root=None, rom=None):
    """-> ({codec: [(addr, kind, name, codec label)]}, [problems])."""
    rom = rom or read_rom()
    res = {}
    for c in codecs:
        src = os.path.join(src_root, c) if src_root else None
        res[c] = sorted(PROVIDERS[c](rom, src))
    return res, []


def validate(res, database=None):
    """Drop entries that clash with the database or each other -> (res, problems)."""
    d = database or _db()
    # the database's own labels: db/modules (the loader adds these files' labels too, codec set)
    mlabels = {a: lb for a, lb in d.labels.items() if getattr(lb, "codec", None) is None}
    taken = {}
    for a, lb in mlabels.items():
        if lb.name:
            taken[lb.name] = a
    for a in d.assets:
        if a.args.get("label"):
            taken.setdefault(a.args["label"], a.start)
    for r in d.ram:
        taken.setdefault(r.name, None)
    for n in list(d.consts) + list(d.structs):
        taken.setdefault(n, None)
    labelled = set(mlabels)
    asset_starts = {a.start for a in d.assets}
    probs, out, seen_n, seen_a = [], {}, {}, set()
    for c, items in res.items():
        keep = []
        for a, kind, name, src in items:
            if ADDR_IN_NAME_RE.search(name):
                name = None
            if name is None:
                if a in labelled or a in asset_starts or a in seen_a:
                    continue
                seen_a.add(a)
                keep.append((a, kind, None, src))
                continue
            if not IDENT.match(name) or not STYLE.match(name):
                probs.append("%s %s %s: not a project-style name (from %s)" % (c, fa(a), name, src))
                continue
            if name in taken and taken[name] != a:
                probs.append("%s %s %s: name already used%s" % (
                    c, fa(a), name, " at %s" % fa(taken[name]) if taken[name] is not None else ""))
                continue
            if name in seen_n:
                probs.append("%s %s %s: name published twice (also %s)" % (c, fa(a), name, fa(seen_n[name])))
                continue
            if a in labelled or a in asset_starts or a in seen_a:
                lb = mlabels.get(a)
                probs.append("%s %s %s: address already labelled (%s)" % (
                    c, fa(a), name, lb.name if lb is not None and lb.name else "range start"))
                continue
            seen_n[name] = a
            seen_a.add(a)
            keep.append((a, kind, name, src))
        out[c] = keep
    return out, probs


def render(codec, items):
    L = ["# %s codec: labels inside its ranges (generated by `python tools/formats/codeclabels.py write`;" % codec,
         "# do not edit: change the codec or tools/formats/codeclabels.py).  <address> <kind> <name>  # codec text label"]
    for a, kind, name, src in sorted(items):
        L.append("%s %-6s %-40s # %s" % (fa(a), kind, name or "", src))
    return "\n".join(L) + "\n"


def cli_labels(codec, src=None):
    """`python tools/formats/<codec>/cli.py labels [--src DIR]`: print the codec's file."""
    res, _ = collect((codec,), None) if src is None else ({codec: sorted(PROVIDERS[codec](read_rom(), src))}, [])
    res, probs = validate(res)
    sys.stdout.reconfigure(newline="\n")
    sys.stdout.write(render(codec, res[codec]))
    for p in probs:
        sys.stderr.write("skipped: %s\n" % p)
    return 0


def main(argv):
    import argparse
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("command", choices=["print", "write", "check"])
    ap.add_argument("codecs", nargs="*")
    ap.add_argument("--src-root", help="assemble the texts under DIR/<codec>/ instead of the ROM's")
    args = ap.parse_args(argv)
    codecs = tuple(args.codecs) or CODECS
    res, _ = collect(codecs, args.src_root)
    res, probs = validate(res)
    if args.command == "print":
        sys.stdout.reconfigure(newline="\n")
        for c in codecs:
            sys.stdout.write(render(c, res[c]))
        for p in probs:
            sys.stderr.write("skipped: %s\n" % p)
        return 0
    bad = 0
    for c in codecs:
        path = os.path.join(OUT_DIR, c, "labels.txt")
        text = render(c, res[c])
        old = open(path, encoding="utf-8").read() if os.path.exists(path) else None
        if args.command == "write":
            if old != text:
                os.makedirs(os.path.dirname(path), exist_ok=True)
                with open(path, "w", encoding="utf-8", newline="\n") as f:
                    f.write(text)
            print("%-7s %4d labels (%d named)  %s" % (c, len(res[c]), sum(1 for x in res[c] if x[2]),
                                                    os.path.relpath(path, ROOT)))
        else:
            ok = old == text
            bad += not ok
            print("%-7s %4d labels  %s" % (c, len(res[c]), "up to date" if ok else "OUT OF DATE (run write)"))
    for p in probs:
        print("skipped: %s" % p)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
