# Hand-off: layout2 (applying the subsystem layout), 2026-12-20

Branch `layout/apply` (worktree `E:\code\som-layout2`), not pushed. It continues the first layout
pass (`layout/subsystems`, ab3e189..2895ab4) on today's main.

## Commits

| Commit | Kind | What |
|---|---|---|
| `Subsystem layout: tools, spec, docs (commit A)` | hand, keep | `tools/dis/relayout.py` (from the first pass; docs step moved out), `tools/dis/relayout_text.py` + `relayout_docs.txt`, `tools/dis/layoutdoc.py`, `tools/dis/relayout_verify.py`, `tools/dis/relayout_apply.md`, `db/layout.txt`, `docs/database.md` ("The layout"), `CLAUDE.md`, `docs/handoff/README.md` |
| `Apply the subsystem layout: move the database` | generated, throw away | output of `relayout.py` |
| `Apply the subsystem layout: docs/modules and old names` | generated, throw away | output of `relayout_text.py --from HEAD~1` |
| `Apply the subsystem layout: trace, contexts, generated source, docs/layout.md` | generated, throw away | `trace.py`, `reloc.py`, `build.py --write-src`, `layoutdoc.py --from HEAD~2` |
| this file | hand, keep | report |

The final application: `tools/dis/relayout_apply.md` (cherry-pick commit A and this commit onto the
then-current main, then the generated steps and gates).

## Rehearsal

On main `dd0180a` (Merge #66; an earlier rehearsal on `ff89db3` gave the same results), following
`tools/dis/relayout_apply.md` exactly:

- base build MATCH; `trace.py` on main changes nothing; snapshot 13,880 labels, 111 files
- `relayout.py --check` / apply: `label list identical (13880 labels)`, 252 files in 20 modules
- `relayout_text.py --from HEAD~1`: 124 doc sections moved (9 cut further), 6 dropped (placeholder
  split proposals), 108 blocks dropped (range tables of those proposals), 447 module and 25 file
  mentions rewritten, 22 old docs removed
- `trace.py`: exit 1 with the same 30 seed warnings as on main (compared without file names)
- `reloc.py`; `build.py --strict-assets --write-src`: MATCH, 252 files written, 111 stale removed
- `lint.py`: 0 errors, 0 warnings
- `--shift rotate`: SHIFTED BUILD OK (848,591 bytes moved); `--mod`: identical to baserom.sfc
- `relayout_verify.py compare`: label list identical; label definitions in the source the same
  multiset (13,880); source text in address order 164,125 lines before and after, 25 comment lines
  differ (old module names rewritten in database comments) and one data emission (`C9:FFF9`, 7 bytes:
  `.incbin` before, `.byte` after, since the data tail now sits in a code file); 0 other changes;
  0 placeholder names left outside `docs/handoff/` and the table in `docs/layout.md`
- re-runs: `relayout.py --check` nothing moved, `relayout_text.py --check` 0 files, `layoutdoc.py --check` up to date

## What newer main needed

- `db/layout.txt`: C8:0400 is a new `fixed` area (tile animation) -> lines C8:0000 / C8:0400 / C8:0800.
  DC:FA8F became DC:FA8B on main: no change needed (the tool takes block ends from db/modules.txt).
- New database file kinds: per-module `trace.txt` with `setmx`, `data/data.txt`,
  `operands.hand.txt`, codec labels under `db/assets/labels/`: all handled by the existing rules
  (address in field 1, field 2 for trace-style files; db/assets is not moved). `unit` lines in
  db/seeds.txt are honoured by the boundary check. db/seeds.txt names no module or file except in
  comments (rewritten).
- Tools: nothing reads module or file names; comments and note strings that named old modules
  (`tools/formats/*`, `tools/emu/*`, `tools/formats/gfx/ranges.txt`) are rewritten, so regenerated
  manifests keep the new names.

## Open items of the first pass

- **Old names in the text: done.** `relayout_text.py` (re-runnable, `--from REV`). Outside
  `docs/handoff/` there were about 470 mentions besides db/modules.txt, which is regenerated (the
  3,500 of the first count were mostly in the hand-offs, which stay). Each goes by the addresses and names on its line, then its paragraph or
  database entry, then the module of the file it is in, then the successor. A few comments come out
  imprecise where the line names nothing (e.g. "reached from ui_1's stubs" -> "menu's"), but none
  points at a module that does not exist.
- **docs/modules: done, automatic.** One doc per new module, sections placed by their subject,
  no "notes of the old module" wrappers; overrides in `tools/dis/relayout_docs.txt` (8 forced
  sections, drops of the proposal tables and history sentences). Since the docs are cut from the old
  docs at REV on every run, the docs/modules edits made on main (d28619f, bd08b22, 91f9f47) are taken
  in automatically; nothing needs re-merging by hand. Some opening paragraphs still describe the old
  placeholder module (marked with the range they are about).
- **docs/layout.md: done.** `tools/dis/layoutdoc.py` writes it from db/modules.txt and the
  descriptions in db/layout.txt (`module` lines, comment after each file); line counts dropped;
  the "Old module names" table is the one place with old names besides docs/handoff/.
- **Mixed files: done where the boundary was clean.** `actor/expand_tiles.s` -> + `actor/palette_cycle.s`,
  `field/menu_call.s`; `worldmap/graphics.s` -> + `actor/frame_tiles.s`, `worldmap/oam.s`,
  `system/screen_restore.s`; `field/display.s` -> `field/layer_scroll.s`, `worldmap/markers.s`,
  `field/display.s`, and its last two routines (mirrored pieces) start `actor/swing_arc.s`;
  `worldmap/roaming.s` -> `worldmap/hdma.s`, `party/status_reset.s`, `worldmap/roaming.s`;
  `party/dash.s` -> `combat/item_use.s`, `field/trigger_tiles.s`, `party/dash.s` (PPU reset stays in
  dash.s: one routine between controller checks and the dash code); `menu/common.s` -> + `menu/far_calls.s`.
  Also `combat/contacts.s` -> `party/contacts.s` (10 of 11 routines are `Party_*`).
- **Data files: done.** Bank kept only where one subject crosses banks (sound c3-c5, world map rows
  c6/c7, tilesets c8/cb/cc, events c9/ca, map pieces cc-cf, sprite frames d2/d3, object tiles d5-d9,
  set-up graphics da/db, map tiles dd-df, set-up frames c7); others named by content
  (`setup_scripts`, `worldmap_tiles`, `worldmap_data`, `map_settings`, `tile_anim`, `maps`,
  `stat_tables`, `ai_scripts`, `caster_tiles`, `animation`, `weapon_sprites`, `ring_menu_data`,
  `setup_anim_table`, `graphics_dc`), C7:7129 split into `menu_tables` / `boot_program` / `setup_frames_c7`.
  Tails: CF:FFA0 (multitap signature) stays in `system/multitap.s`, D3:FFE0 (fill) in `fx/streaks.s`,
  C9:FFDB (colours and handler tables of the unused credits copy) in `cutscene/staff_roll_unused.s`
  -- all three belong to the code before them; DC:FA8B (Fx effect tables of all the D3 effects) was
  wrongly with Evil Gate and is now `fx/effect_data.s`.
- **Whole-tree review: done.** Routines whose name prefix belongs mostly to another module:
  255 of 3,729 before, 226 after. The rest are single routines between others, module entry tables
  (`combat/update.s` C0:3800 stubs, `magic/effects.s` C1:8000 stubs, `system/far_calls_c1.s`), or
  prefixes that are not a subsystem (`Joy_` also names the boot program's routines, `Math_`).
  Worst left: `ringmenu/entry_text.s` (number printing for ring captions: `Text_*`, `Shop_*` -- it is
  ring-menu code), `ringmenu/main.s` (the shop session runs inside the ring menu loop, C0:6617-6696),
  `worldmap/hdma.s` (marker sprites and OAM buffers between world-map HDMA routines).

## Tree

20 directories, 252 files (first pass: 235): system 9, text 8, menu 15, combat 10, ringmenu 8,
shop 1, worldmap 15, field 21, party 7, actor 15, ai 11, event 3, magic 4, fx 18, object 18,
object/bosses 21, cutscene 3, sound 1, data 43, boot 21.

## Not done

- Opening paragraphs of some module docs still read as descriptions of the old placeholder module
  (they are prefixed with the range they describe); a hand edit would be lost on a re-run, so it
  should be done after the final application.
- A handful of rewritten comments name a module only loosely (no address on the line).
