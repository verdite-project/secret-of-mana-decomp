"""Bring the hand-written docs in line with the layout after tools/dis/relayout.py.

    python tools/dis/layout3_docs.py [--check]

1. The files table of every docs/modules/<module>.md (rows `| `src/<file>` | `<range>` | ... |`) is
   rewritten from db/modules.txt: one row per file of the module in address order, with the
   current range. A file that was already in the page's table keeps its description; a file new
   to the page takes the description of the row with the same range on any page, else
   the comment of its db/layout.txt line (names in backticks). Descriptions that the pass
   changed are in EDITS.
2. The text edits listed in EDITS below (file, old text, new text) are applied where the old
   text is found; an edit whose old text is missing and whose new text is not already there is
   reported (the page changed on main: apply it by hand).

Written for the placement pass of docs/handoff/layout3.md, and replayed by
tools/dis/layout3_replay.py on a newer main. Prints what it changed; --check writes nothing and
exits 1 when something would change.
"""

import argparse
import glob
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

ROW_RE = re.compile(r"^\| `src/([^`]+)` \| `([0-9A-F]{2}:[0-9A-F]{4}-[0-9A-F]{2}:[0-9A-F]{4})`( \(fixed\))? \| (.*) \|\s*$")
IDENT_RE = re.compile(r"(?<![`\w])([A-Z][A-Za-z0-9]*_[A-Za-z0-9_]*[A-Za-z0-9])(?![`\w])")

# (file, old text, new text): small hand edits of the placement pass
EDITS = [
    ("docs/naming-guide.md",
     "## RAM, fields, constants\n",
     "## Name prefix and file\n"
     "\n"
     "A routine's prefix names its subsystem, the module whose directory holds its file: a routine in\n"
     "`src/shop/` is `Shop_*`. When the prefix and the file disagree, decide from the code which is\n"
     "wrong. A run of routines that does another subsystem's work becomes a file of that subsystem\n"
     "(`db/layout.txt`; at least about 3 routines or 100 bytes, or a clear unit such as a table and\n"
     "its accessor); a routine that does its file's work under a misleading prefix is renamed. Left as\n"
     "they are, by design:\n"
     "\n"
     "- helper prefixes that are not a subsystem (`Math_`, `Oam_`, `Palette_`, `Dma_`, `Gfx_`,\n"
     "  `Vram_`, `Ppu_`, `Screen_`, `Ui_`): such a helper belongs to the file that holds it; the\n"
     "  original program keeps several copies near their users (`Math_Divide` in\n"
     "  `ringmenu/entries.s`, `Math_MulPercent` in `combat/items.s`, `Math_DivideBy10` in\n"
     "  `field/hud.s`);\n"
     "- far-call stubs and thunks (`Stub_*`, `Jump_*`, `*Entry`, `*Far`, `*Thunk`), which sit in the\n"
     "  entry table of the bank or beside their caller, and `Unused_*` copies;\n"
     "- the boot program (module `boot`) is a separate program with its own `Joy_`, `Title_`,\n"
     "  `Boot_` routines; the game's joypad routines are `Joypad_*`.\n"
     "\n"
     "The tree is at the limit of ld65 2.18, 255 object files (`ld65: Too many input files` at 256):\n"
     "a new file must be paid for by merging two others.\n"
     "\n"
     "## RAM, fields, constants\n"),
    ("docs/modules/actor.md",
     "draw-list sort, far wrappers |",
     "draw-list sort, far wrappers, `Sprite_ParseFrameFar`, `Object_SetPaletteOffsets3To5Far` |"),
    ("docs/modules/ai.md",
     "| `Ai_RunAndApplyAction`, `Field_ApplyMenuResult` |",
     "| `Ai_RunAndApplyAction`, `Ai_DirectionToFacing` |"),
    ("docs/modules/combat.md",
     "| experience, `Stats_Recalculate`, attack records, equipment pointers |",
     "| experience, `Stats_Recalculate`, attack records, equipment pointers; the character services of the jump table: `Combat_ResetPartyState`, `Stats_ReequipPartyWeapons`, `Stats_InitCharacter` |"),
    ("docs/modules/field.md",
     "iris effect, marker tiles |",
     "iris effect, marker tiles and their graphics (`Field_FlashTileGraphics`) |"),
    ("docs/modules/fx.md",
     "| Fx DMA queue |",
     "| Fx DMA queue; the far thunks of Dark Force, Fireball, Evil Gate and the target bursts |"),
    ("docs/modules/party.md",
     "palette cycles, `Sprite_ParseFrameFar` |",
     "palette cycles |"),
    ("docs/modules/ringmenu.md",
     "| entry table, init, inventory add, main loop, shop entry, session |",
     "| entry table (with the shop's `Shop_Open*Entry`), init, inventory add, run and main loop |"),
    ("docs/modules/ringmenu.md",
     "| ring animation states, drawing entries, switching rings, confirming |",
     "| session start, opening the screen, rotate / switch / character / button input, frame waits, characters, `Shop_Setup`; ring animation states, drawing entries, switching rings, confirming |"),
    ("docs/modules/ringmenu.md",
     "| menu sounds, spirits, loading the entries of each ring |",
     "| menu sounds, spirits, loading the entries of each ring, their captions (spell cost, weapon attack, armour defence) and number helpers (`RingMenu_Append*`, `Math_Divide`) |"),
    ("docs/modules/bosses.md",
     "The boss handlers of the set-up object engine, one file per boss (`src/object/bosses/`). They are",
     "The boss handlers of the set-up object engine, one file per boss (`src/bosses/`), and the bosses'\n"
     "data: their scripted-object records and action lists (`records_mantis_kilroy.s`, `records.s`) and\n"
     "the constant pool of their routines (`constant_pool.s`, bank DC). The handlers are"),
    ("docs/modules/bosses.md",
     "(code in `object/aegagropilon.s`)",
     "(code in `bosses/aegagropilon.s`)"),
    ("docs/modules/object.md",
     "action lists and action scripts, the projectiles, Aegagropilon, and the boss records and action\n"
     "data. The per-boss handler code is in the sub-module `bosses` (`src/object/bosses/`).",
     "action lists and action scripts, the projectiles, and the palette rows of the set-up objects.\n"
     "The per-boss handler code, Aegagropilon's, the boss records and action data and the bosses'\n"
     "constant pool are in module `bosses` (`src/bosses/`, [bosses.md](bosses.md))."),
    ("docs/modules/object.md",
     "The tail of the bank (`actions_a.s` on) runs in mirror bank",
     "The tail of the bank (from `C2:D057`, the boss records in `src/bosses/`) runs in mirror bank"),
    ("docs/modules/combat.md",
     "`object/bosses/mana_beast.s`",
     "`bosses/mana_beast.s`"),
    ("docs/modules/data.md",
     "| `graphics_dc.s` | DC | object and map tiles, boss constant pool, title logo, Fx effect data | `gfx`, `setup`, `lz`, `misc` |",
     "| `graphics_dc.s`, `title_and_fx_dc.s` | DC | object and map tiles; title logo and foliage, Fx effect data (the boss constant pool between them is `src/bosses/constant_pool.s`) | `gfx`, `lz`, `misc` |"),
    ("docs/modules/ringmenu.md",
     "Number helpers `Text_Append*`, `Math_Divide` (`entry_text.s`).",
     "Number helpers `RingMenu_Append*`, `Math_Divide` (`entries.s`); the shop's details (price,\n"
     "  forge level, wearers) are `src/shop/captions.s`."),
    ("docs/modules/shop.md",
     "Buying, selling and forging. A shop session runs inside the ring menu: the ring menu code in\n"
     "`ringmenu/main.s` opens it (`Shop_OpenBuy`, `Shop_OpenSell`, `Shop_OpenForge`), sets it up\n"
     "(`Shop_Setup`) and loops (`Shop_MainLoop`); this module holds what happens when the player\n"
     "confirms an entry, the price and gold arithmetic, and the shop messages.",
     "Buying, selling and forging. A shop session runs inside the ring menu: `shop/session.s` opens it\n"
     "(`Shop_OpenBuy`, `Shop_OpenSell`, `Shop_OpenForge`, reached through the ring menu's entry table\n"
     "`Shop_Open*Entry`), sets it up (`Shop_Setup`, which stayed in `ringmenu/ring.s` beside the ring\n"
     "helpers it calls) and loops (`Shop_MainLoop`); `shop/shop.s` holds what happens when the player\n"
     "confirms an entry, the price and gold arithmetic, and the shop messages; `shop/captions.s` the\n"
     "shop's part of the ring's help line (price, forge level, who can wear an item)."),
    ("docs/database.md",
     "  `src/field/`; `src/object/bosses/` is module `bosses`). `docs/layout.md` lists them all.",
     "  `src/field/`). `docs/layout.md` lists them all."),
    ("tools/dis/layoutdoc.py",
     "notes in `docs/modules/<module>.md`);\n`src/object/bosses/` is module `bosses`. Ranges",
     "notes in `docs/modules/<module>.md`).\nRanges"),
    ("README.md",
     "| [`bosses`](docs/modules/bosses.md) | one file per boss, under `src/object/bosses/` |",
     "| [`bosses`](docs/modules/bosses.md) | one file per boss under `src/bosses/`, and the bosses' records, action lists and constant pool |"),
    ("tools/formats/setup/pooltables.py",
     "(module bosses, src/object/bosses/)",
     "(module bosses, src/bosses/)"),
    ("tools/formats/setup/pooltables.py",
     "routines in object/bosses/mantis_ant.s)",
     "routines in bosses/mantis_ant.s)"),
    ("tools/formats/setup/pooltables.py",
     "(object/bosses/tropicallo.s, brambler.s)",
     "(bosses/tropicallo.s, brambler.s)"),
]


def read(path):
    with open(os.path.join(ROOT, path), encoding="utf-8") as f:
        return f.read()


def module_map():
    files = []          # (start, module, path, range text)
    for line in read("db/modules.txt").splitlines():
        t = line.split("#")[0].split()
        if len(t) >= 3 and re.match(r"^[0-9A-F]{2}:[0-9A-F]{4}-[0-9A-F]{2}:[0-9A-F]{4}$", t[0]):
            files.append((t[0], t[1], t[2], "fixed" in t[3:]))
    notes = {}
    for line in read("db/layout.txt").splitlines():
        m = re.match(r"^[0-9A-F]{2}:[0-9A-F]{4}\s+\S+\s+(\S+)[^#]*#\s*(.*)$", line)
        if m:
            notes[m.group(1)] = m.group(2).strip()
    return files, notes


def sync_tables(check):
    files, notes = module_map()
    pages = sorted(glob.glob(os.path.join(ROOT, "docs", "modules", "*.md")))
    old_rows = {}       # path -> (range, description), from every page
    by_range = {}       # range -> description: a file that moved to another directory keeps its range
    for p in pages:
        for line in read(os.path.relpath(p, ROOT)).splitlines():
            m = ROW_RE.match(line)
            if m:
                old_rows[m.group(1)] = (m.group(2), m.group(4))
                by_range[m.group(2)] = m.group(4)
    changed = []
    for p in pages:
        rel = os.path.relpath(p, ROOT).replace("\\", "/")
        module = os.path.basename(p)[:-3]
        lines = read(rel).split("\n")
        idx = [i for i, l in enumerate(lines) if ROW_RE.match(l)]
        if not idx:
            continue
        first, last = idx[0], idx[-1]
        if idx != list(range(first, last + 1)):
            print("layout3_docs: %s: the files table is not one block; left alone" % rel)
            continue
        here = {}
        for i in idx:
            m = ROW_RE.match(lines[i])
            here[m.group(1)] = m.group(4)
        new = []
        for (rg, mod, path, fixed) in files:
            if mod != module:
                continue
            old = old_rows.get(path)
            if path in here:
                desc = here[path]
            elif old and old[0] == rg:
                desc = old[1]
            elif rg in by_range:
                desc = by_range[rg]
            else:
                desc = IDENT_RE.sub(r"`\1`", notes.get(path, ""))
            new.append("| `src/%s` | `%s`%s | %s |" % (path, rg, " (fixed)" if fixed else "", desc))
        if new != lines[first:last + 1]:
            changed.append(rel)
            if not check:
                lines[first:last + 1] = new
                with open(p, "w", encoding="utf-8", newline="\n") as f:
                    f.write("\n".join(lines))
    return changed


def apply_edits(check):
    changed, missing = [], []
    for (path, old, new) in EDITS:
        full = os.path.join(ROOT, path)
        if not os.path.exists(full):
            missing.append((path, old))
            continue
        text = read(path)
        if new in text:
            continue                    # already applied
        if old in text:
            changed.append(path)
            if not check:
                with open(full, "w", encoding="utf-8", newline="\n") as f:
                    f.write(text.replace(old, new, 1))
        else:
            missing.append((path, old))
    return changed, missing


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--check", action="store_true", help="write nothing; exit 1 when something would change")
    args = ap.parse_args()
    tables = sync_tables(args.check)
    edits, missing = apply_edits(args.check)
    for rel in tables:
        print("layout3_docs: files table %s %s" % ("would change in" if args.check else "rewritten in", rel))
    for rel in edits:
        print("layout3_docs: text edit %s %s" % ("would apply to" if args.check else "applied to", rel))
    for (path, old) in missing:
        print("layout3_docs: NOT APPLIED (old text not found) %s: %s" % (path, old.splitlines()[0][:90]))
    if not tables and not edits:
        print("layout3_docs: up to date")
    return 1 if (args.check and (tables or edits)) or missing else 0


if __name__ == "__main__":
    sys.exit(main())
