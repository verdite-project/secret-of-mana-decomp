# Hand-off: toolfix (asset tree record, label names, show.py, moved-range check, leftovers)

Agent toolfix, 2026-12-20, shared tree on main (e522b06, then f02f1aa). Tools and db/assets only;
no commits, pushes or uploads; no emulator runs. Builds in `build/toolfix/`.

## 1. Stale extracted assets: the extraction record

New `tools/assettree.py` (library + CLI), called by `tools/build.py` (`check_tree`) before the codec
steps of every build (normal and `--mod`; skipped with `--no-assets`).

- Each asset tree carries `<tree>/.extracted/<codec>.json` (record version, the tools stamp it was
  checked against, SHA-1 of every file as extracted) and a pristine copy of each extracted file in
  `<tree>/.extracted/pristine/<codec>/`. `.extracted/` is at the tree root, outside every codec
  directory, so no codec globs it.
- Tools stamp = SHA-1 over every file under `tools/formats/` (not db/: a routine rename only changes
  comments / `NAME@XXXX` words that still assemble). Same stamp as recorded: nothing is done (cost:
  hashing ~100 small tool files).
- Stamp changed: all ten codecs are extracted afresh into `<build>/fresh-assets/` (`cli.py extract`
  with `SOM_ASSETS`, 5 in parallel, ~5 s, cached per build dir and stamp), then per file:
  unedited and extracted differently now -> replaced; edited and the extraction unchanged -> kept
  (the user's edit); edited and extracted differently -> **conflict**, file untouched; missing ->
  copied in; no record (tree from before this change) and different -> normal build: moved to
  `<tree>/.extracted/backup/<time>/` and re-extracted (announced); `--mod`: conflict.
- Conflicts: `--mod` stops (`MOD BUILD FAILED: the asset tree needs migrating; no ROM was written`),
  `--strict-assets` stops (`MISMATCH: --strict-assets and the asset tree needs migrating`), a plain
  build prints the message and goes on. The message names every file and the commands
  `assettree.py migrate` (three-way merge `git merge-file` of the edit onto the new extraction using
  the pristine copy; for a tree without records: applies the known label renames, then records the
  file), `reextract FILE...` (drop the edit, original kept in backup/), `adopt FILE...` (keep as is),
  `status` (per codec and per file, with the `git diff --no-index` command to compare).
- Writes to a tree are under `<tree>/.extracted/lock` (builds share `assets/`); every replace is
  atomic; nothing is ever deleted (old copies go to `backup/`).
- `build.py --assets DIR` now also works without `--mod` (a normal build of another tree, still
  compared with the ROM); `modbuild.default_env(assets_dir)` passes it as `SOM_ASSETS`.
  `modbuild.select_tree()` (was inline in `resolve`) empties `<build>/assets` when the tree or the
  kind of build changes, now for normal builds too (the gfx codec caches by file time).
- Old label forms keep working: `tools/formats/setup/listing.py` `renamed()` lets a text refer to
  either side of `LIST_RENAMES` (old `Unused_DarkLich_List01-03` / new `DarkLich_IdleList15-17`)
  whichever is defined. Tested: the 1bea991 `actions_v2.txt` with today's `boss_pool_v3.txt`
  assembles to byte-identical `actions_b.bin` and `boss_pool.bin`. The `_vN` file-name bumps are no
  longer needed (existing names kept).

Tests:

| | what | result |
|---|---|---|
| (a) | fresh tree: `build.py --build-dir build/toolfix/a --assets build/toolfix/a_assets --strict-assets` (tree did not exist) | MATCH, 377 codec ranges, 0 fell back; record written for all 10 codecs |
| (b) | tree extracted by a 1bea991 worktree build, copied to `build/toolfix/old_assets`; current main `--assets build/toolfix/old_assets --strict-assets` | MATCH (0 fell back) after: 45 missing files extracted (`setup/boss_pool_v3.txt`, sound wavs), 5 unrecorded files that differed (`misc/fx_effects.txt`, `misc/ring_messages_v2.txt`, `misc/unused_v2.txt`, `setup/actions_v2.txt`, `setup/palettes.txt`) moved to `.extracted/backup/` and re-extracted |
| (c) | same old tree, `Unused_DarkLich_List01` list edited, `--mod --assets` | refused with the message (5 unrecorded files named, commands); then `reextract` of the 4 unedited + `migrate` (3 renames applied) -> `MOD BUILD OK`, 1 changed range (a growth edit was refused by the area check: BANK_C2_2 has no room, correct) |
| (c') | recorded tree, pristine copy and record set to the old (1bea991) form, user edit far from the renames, `--mod` | conflict reported; `migrate` -> "merged" (renames + edit); `MOD BUILD OK`. An edit on the line next to a rename gives a merge conflict: merged text with markers in `.extracted/merge/`, file left as it was, `adopt` hint printed |

The shared `assets/` went through the mechanism at 16:32 (a build by another agent with these
tools): 6 unrecorded files that differed only in comments/labels (`anim/attack_choice.txt`,
`misc/fx_effects.txt`, `misc/ring_messages_v2.txt`, `misc/unused_v2.txt`, `setup/palettes.txt`,
`tables/ring_groups.tsv`) are in `assets/.extracted/backup/20261220-163248/`; `assettree.py status`:
all 10 codecs up to date, 0 edited.

(d) The "fell back to the ROM" path of the default build still happens when: a file in the tree
is edited (in the current form) - the codec output differs from the ROM; a conflict (above) in a
build without `--strict-assets`; a codec build step fails (a codec bug, or a ROM-less checkout); a
built file is missing or has the wrong size. Proposal (not done): keep the fallback only for the
first case (edited trees are the modder's; one summary line "N ranges differ from the ROM because
assets are edited, see --mod" instead of one warning per range), and make a failed codec step or a
missing output an error in every build: since the record keeps unedited trees current, those can
only be tool bugs, and a silent-looking MATCH with fallbacks hides them. Removing the fallback
outright would stop every normal build of a tree with mod edits in it.

Known limits: a tree from before records cannot tell edits from old formats (normal build backs up
and re-extracts, `--mod` refuses); a refused `--mod` tree that is later built normally gets its
unrecorded differing files backed up and re-extracted (announced). Any edit under tools/formats/
makes the next build of each build dir run the fresh extraction once (~5 s).

## 2. Asset labels `ScriptedObj_Data_b`, `Pieces_Caster_b`

- `setup/actions.py` RANGES: each range starts with a scripted-object record (the record table
  D0:BC34 points at it; the interior record label is suppressed at a range start), so the range
  label is the record's name, like the other records: `ScriptedObj_Data` -> `Mantis_Record`
  (obj0, `Mantis_Init@3D48`), `ScriptedObj_Data_b` -> `KettleKin_Record` (obj6, `KettleKin_Init`),
  `ScriptedObj_Data_c` -> `Dragon_Record` (obj11, `Dragon_Init`).
- `anim/pieces.py`: `Pieces_Caster_b` (D0:C68F-C800) was a split at an old source-file start
  (old module_c_2 began at D0:C68F) that cut the piece record `pc_D0C68A` in two; D0:4ED0-C800 is
  one file (`data/ai_scripts.s`) now, so the two ranges are merged into `Pieces_Caster`
  D0:C0E6-C800 and the `_b` label is gone.
- `db/assets/setup.txt`, `db/assets/anim.txt` regenerated (`cli.py manifest`). This also brought the
  setup manifest's palette label in line with palettes.py (`SetupPal_Rows` -> `Setup_PaletteRowData`,
  the name db/modules/object/labels.txt already gives C2:F19C).
- `apply_label_renames.py --check` over docs/ and db/ (handoff excluded): 4 stale references,
  not mine to edit:
  - `docs/formats/README.md:98`: `ScriptedObj_Data` -> `Mantis_Record`
  - `db/modules/object/comments.txt` (naming agent), better written against the table that holds
    the words (C2:DAD2 + n) than against the range start:
    ```
    C2:51DC head   is clear one of the two words at C2:DADA (Aegagropilon_WalkLists+8) at random, otherwise Aegagropilon_IdleList02.
    C2:5248 head Attack in mode 1: the first time (sets mode bit 15) one of the four words at C2:DADE (Aegagropilon_WalkLists
    C2:5248 head   +$C) at random, carry clear; after that Aegagropilon_AttackList03 with the carry left by Aegagropilon_ChooseAttack
    C2:526A head Aegagropilon hitRoutine: the word at C2:DAE6 (Aegagropilon_WalkLists+$14) indexed by the low byte of mode.
    ```
    (the second line replaces `(ScriptedObj_Data_b` / `+$68D)`; DAD2+$C = DADE). These three word
    tables inside the Aegagropilon block have no label of their own: a codec follow-up could label
    them (C2:DADA, DADE, DAE6) like the pool tables.

## 3. `show.py` on 7E:8000-D6D3

`resolve()`: an address in the boot program image that is also game RAM gives the RAM references
when it lies inside a game RAM symbol (any scope), else the boot program listing; both print the
command for the other reading. New `--ram` / `--boot` force one. Names worked already. Checked:
`7E:A156` (tileRow, 58 refs; `--boot` gives Huff_DecodeSymbol), `7E:8000` (savedBgPalette).

## 4. C2:D057 `Field_FlashTileGraphics`

Neither unused nor a gap: 32 bytes of tile graphics referenced by the operand pair at C2:D02F /
C2:D035 in `Field_UploadMarkerTiles` (`.loword(Field_FlashTileGraphics)` / `^Field_FlashTileGraphics`,
db/modules/field/operands.auto.txt lines 17-18, a DMA source), so it follows the link. The warning
came from `modbuild.report` (and `show.py`'s "no static references") looking only at `prog.refs`,
which does not hold operand-override references. Fixed: `analysis.Program.override_refs()` (labels
named in operands.txt / operands.auto.txt -> instruction offsets), used by the moved-range check and
by `show.py` (`C2:D02F operand ldy in Field_UploadMarkerTiles+$4F`). No label change.

General case (every codec range checked statically against `prog.refs` + `override_refs`, script
`build/toolfix/unref.py`): 150 of 376 ranges have no reference. 134 are in `fixed` files
(object tile pools D6-DA/DC, map tiles DE/DF, world map rows/tiles C6/C7): they cannot move in a
`--mod` build. The 16 that can move:

- dead data (warning right, harmless): `Unused_OldStatusNames`, `Unused_DirectionVectors`,
  `Unused_GreyRampColours`, `Unused_WorldMap_Sky2ExtraColumns`, `Unused_WorldMap_SkyExtraColumns`,
  `Unused_OldNamingHelp`, `Unused_Stats_FlagWords`, `Unused_Stats_RisingWords`,
  `Unused_SpriteFrameRecords`, `Unused_OldRingEntries`, `Unused_Glyphs12`, `Unused_Glyphs12Kanji`,
  `SetupFrames_CA_Unused`, `Multitap_Signature0-2` (ASCII in the library, "read by nothing").
- probable gaps (read, but through an address the database does not hold):
  - `Setup_CellTables` C1:651A: read by `SetupObj_LoadCellTable` C2:0E6A through `setupCellTableSource`
    (bank C1 fixed); no static writer of `setupCellTableSource` found (written through a DP alias
    or from data).
  - `Anim_WeaponOffsets` D1:1040, `Pal_Maps` CC:93B0, `Map_SpotsD00Tail` C6:7D40: no static reference;
    reached by a computed address (base + index) or as the run-on of the table before
    (`AttackAnim_ByMonsterType` types $54-$56 run into D1:1040).
  Reading those readers (and the coverage `romread` data) is the next step; not done.

## 5. Leftovers

- `tools/emu/selftest.py` read against today's modules: it uses `run.py` options (`--quiet --rom
  --inputs --name --frames --trace --no-video --no-apu --no-wram --no-spc --load-state`, all
  present), `frames.tsv` columns 2/5/6 (video, spc, wram: unchanged), `summary.json` `trace_rows`
  (written), `coverage.load`, `COV_DIR`, `Coverage.get/recs`, `Seen.flags/count` (all present). It
  does not use jobs.py, batch.py or wramptr.py. Nothing it would trip on found. One risk: if a run
  dies between check 6 and the cleanup, `build/emu/coverage/st_trace.*` stays and default merges
  (every `*.cov.tsv`) pick it up.
- Old module names under tools/: `setup/pooltables.py` lines 3, 28, 167 (`object_2-4`, `object_2`
  -> module bosses / `object/bosses/mantis_ant.s` / `tropicallo.s, brambler.s`);
  `misc/screens.py` note of `Multitap_Signature0` said "(fx)", the file is `system/multitap.s`
  (now "(system)", matching db/assets/misc.txt). No other old module or file names in tools/
  outside tools/survey and the relayout tools; `build.py --help`, `lint.py` and the Makefile
  targets (`setup build strict lint trace-check check clean`) describe the tree.
- Coordinator's additions:
  - `tools/dis/relayout_text.py`: docs/modules/ is no longer written by default (the pages are
    hand-written since PR #70); `--new-docs` writes a page only for a module that has none, never
    overwrites one and removes none; `--no-docs` kept (hidden) for old scripts. Docstring and help
    updated; `tools/dis/relayout_apply.md` steps 5 and 7 updated. `relayout_text.py --from
    c09d8ee~1 --check`: `0 file(s) would change, 0 old doc(s) removed` (also with `--new-docs`).
  - pooltables.py: done (above).

## Gates (final tree)

- all ten codecs `verify` exit 0 (misc, setup, anim re-run after the last codec change)
- `codeclabels.py check`: misc 193, setup 1430, anim 347, tables 0, gfx 0, all up to date
- `build.py --build-dir build/toolfix/full --strict-assets`: MATCH (376 codec ranges, 0 fell back;
  376 = one fewer after the Pieces_Caster merge)
- `lint.py`: 0 error(s), 0 warning(s); 14012 of 14012 labels named
- `build.py --build-dir build/toolfix/rot --shift rotate`: SHIFTED BUILD OK
- `build.py --build-dir build/toolfix/mod --mod`: MOD BUILD OK, identical to baserom.sfc
- `relayout.py --check`: label list identical, no module created/removed, but "consts moved 10,
  ram moved 3": from the uncommitted db/modules + db/global/ram.txt edits of the naming agent in
  the shared tree (none of my files hold RAM symbols or constants); re-check after that work lands.

Temporary worktree E:\code\som-toolfix-old removed.

## Files

`tools/assettree.py` (new), `tools/build.py`, `tools/modbuild.py`, `tools/show.py`,
`tools/dis/analysis.py`, `tools/dis/relayout_text.py`, `tools/dis/relayout_apply.md`,
`tools/formats/setup/listing.py`, `tools/formats/setup/actions.py`, `tools/formats/setup/pooltables.py`,
`tools/formats/anim/pieces.py`, `tools/formats/misc/screens.py`, `db/assets/setup.txt`,
`db/assets/anim.txt`.

## Ready-to-paste doc sections

### docs/database.md: after "### Modified builds: `--mod`" (new subsection)

````markdown
### The extraction record: `<tree>/.extracted/`

When a codec changes the text it writes (its format, a label name, a comment), a tree extracted
before the change no longer fits it. Every asset tree therefore carries a record of what was
extracted into it: `<tree>/.extracted/<codec>.json` (the *tools stamp*, a SHA-1 over every file under
`tools/formats/`, and the SHA-1 of each file as extracted) and a pristine copy of each file under
`<tree>/.extracted/pristine/`. `build.py` checks it before the codec steps (`tools/assettree.py`):

- stamp unchanged: nothing to do;
- stamp changed: the ten codecs are extracted afresh into `<build>/fresh-assets/` (about 5 s, once per
  build directory) and each file of the tree is compared with the record and the new extraction:

| file | the codecs now write | what happens |
|---|---|---|
| unedited | the same | nothing |
| unedited | something else | replaced by the new extraction |
| edited | the same as before | kept: it is your edit, still in the current form |
| edited | something else | **conflict**: the file is not touched |
| missing | | extracted |
| no record (tree older than records), differs | | normal build: moved to `.extracted/backup/<time>/` and re-extracted; `--mod`: conflict |

A conflict stops a `--mod` or `--strict-assets` build (a plain build prints the same message and goes
on, the ranges concerned falling back to the ROM). The message names each file and the way out:

```
python tools/assettree.py status    [--assets DIR]          what differs, per file
python tools/assettree.py migrate   [--assets DIR] [FILE]   carry the edits over: three-way merge onto the
                                                            new extraction (label renames only for a tree
                                                            without records); originals in .extracted/backup/
python tools/assettree.py reextract [--assets DIR] FILE...  drop the edits, take the new extraction
python tools/assettree.py adopt     [--assets DIR] FILE...  keep the files as they are
```

A merge that conflicts leaves your file as it was and writes the merged text with conflict markers to
`.extracted/merge/`. Nothing in the tree is ever deleted. Codec authors no longer rename a text file
(`_v2`, `_v3`) when its form changes; a renamed label should still be listed with its old name where
the codec has a rename table (`setup/listnames.py` `LIST_RENAMES`: the set-up codec accepts either name).

`--assets DIR` also works without `--mod`: a normal build of another tree, still compared with the ROM.
````

In "Build and check", table of options, replace the `--assets` row with:

```markdown
| `--assets DIR` | the asset tree to build from (default `assets/`); with `--mod` the tree to build the changed game from |
```

and in "Modified builds", replace "A normal build (no `--mod`) never sees `SOM_ASSETS`/`SOM_MOD`" with
"A normal build (no `--mod`) never sees `SOM_MOD`, and sees `SOM_ASSETS` only when `--assets` is given".

### docs/modding.md: after "## Extract and edit" (new short section) and one line in Quick start

In Quick start, after the `cp -r` line add the comment `# (the copy takes .extracted/ along: keep it)`.

````markdown
## When the tools change under your edits

Your tree remembers what was extracted into it (`.extracted/` at its top; copy it along with the
tree). After a `git pull` that changes a codec, the next build re-extracts every file you did not
edit and keeps every edited file that the codec still reads the same way. An edited file that the
codec now writes differently stops the `--mod` build:

```
asset tree build/mine/assets-edit does not fit the codecs any more:
  1 file(s) edited since extraction, which the codecs now extract differently (...):
      setup/actions_v2.txt
  Nothing was changed in those files. Then one of:
    python tools/assettree.py migrate --assets build/mine/assets-edit   ...
MOD BUILD FAILED: the asset tree needs migrating; no ROM was written
```

`python tools/assettree.py migrate --assets DIR` merges your edits onto the new extraction (a copy of
the original goes to `.extracted/backup/`); where an edit and the codec change touch the same lines
it writes the merged text with conflict markers to `.extracted/merge/` for you to resolve, then
`python tools/assettree.py adopt --assets DIR FILE`. `reextract FILE` drops an edit; `status` lists
what differs. A tree extracted before these records existed cannot tell an edit from an old format:
the `--mod` build lists every differing file; `reextract` the ones you did not edit and `migrate`
the others.
````

Also in modding.md "Extract and edit", the sentence "each codec's `build` step writes any file that
is missing and never overwrites one that exists" becomes: "the build writes any file that is missing,
and after a codec change replaces the files you did not edit (see [When the tools change](#when-the-tools-change-under-your-edits)); an edited file is never overwritten".
