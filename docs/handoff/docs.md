# Hand-off from the `docs` agent: README, documentation index, subsystem docs, consistency pass

Documentation only. Nothing in db/, tools/ or src/ was edited. Nothing was committed or pushed.
Scratch tools and logs are in `build/docs/` (gitignored).

## What was written or changed

| Task | Files | What |
|---|---|---|
| 1 | `README.md` (new) | covers what the project is and is not (no ROM or data; why it is not C), requirements, quick start (setup, ROM, build, MATCH, SHA-1, Makefile targets), status table with limits, relocation and coverage summaries, the tree and the 20 subsystems, the database workflow in five steps, `show.py` and checks, modding in brief, the documentation map, not done and known limits, and sources. It says no licence has been chosen yet (there is no LICENSE file). It does not mention agents, models or people. |
| 2 | `docs/README.md` (new) | documentation index in reading order: workflow, subsystems, data, changing the game, tools and background |
| 3 | `docs/modules/*.md` (all 20) | each page rewritten as a subsystem doc: an opening paragraph on what the subsystem does in the game, a files table, entry points, the body sections (technical findings kept and regrouped), RAM and structures, data and formats links, quirks, unused code, not understood. Removed: the placeholder range prefixes ("In `X-Y`:"), sentences about the old partitions, stale names. Moved between pages: the game-wide frame model from worldmap to field; the tile-block upload (`DB:F900`) from cutscene to object; the credits RAM to cutscene; the weapon trail record and `AnimScript_SkipCommand` quirk to actor. |
| 4 | `docs/survey.md` | dated historical note at the top, with a table of the survey statements that later work settled and links to the current pages; the survey text itself is unchanged |
| 5 | `docs/database.md` | the labels, operands and `show.py` examples now use current names (`Dialogue_Update`, `Dialogue_UpdateBody`, `Dialogue_CodeHandlers`, `Sound_DriverBlock`); the sample `show.py` header is the real current output |
| 5 | `docs/formats/README.md` | "What is still raw" brought up to the current build (2,466 bytes in 26 pieces; the old 2,599 / 2,469 / 130-byte `C8:0600` explanation no longer applies). `DC:FA8B-FA90` is now one 6-byte piece in `src/fx/effect_data.s`, and `C9:FFF9` is no longer raw. The header row now points to `system` / `src/system/header.s`. Note on manifest bytes vs the build's codec counter. `AnimTable_MantisAnt` (gone) replaced by `AnimTable_BuzzBee`. |
| 5 | `docs/formats/action-scripts.md` | record word 8 is `SetupObject::actionTable` (there is no `BossObject::actionTable`) |
| 5 | `docs/formats/menus.md` | `data_C776AF` -> `Menu_TileBlocks` |
| 5 | `docs/modding.md` | fixed sprite pools `D5:0000-D9:FC00` and `DA` (was `D5:0000-DA:FFFF`, which included the movable `D9:FC00-FFFF`, as in relocation.md and `db/modules.txt`); quoted game text in proof rows a, b, g replaced by neutral descriptions |
| 5 | `docs/relocation.md` | quoted game text in the two `--mod` proof rows replaced by neutral descriptions |
| 5 | `docs/boot-program.md` | "Everything else keeps its automatic name" removed; every boot routine is named now (as its own "Not done" section already said) |

`CLAUDE.md` and `docs/emulator-harness.md` were checked. They contain no old module names, no
missing tool paths and no broken links, and they were not changed.

## Where the README numbers come from

The final numbers come from runs made at the end of the session. The database changed while I
worked: labels went from 13,880 to 14,013, and RAM symbols from 1,684 to 1,738.

| Number | Command |
|---|---|
| 252 files, 101,532 instructions, 3,648 routines, 377 codec ranges / 0 fallback, 2,466 incbin bytes, MATCH + SHA-1 | `python tools/build.py --build-dir build/docs/full --strict-assets` (log `build/docs/build2.log`) |
| 209 files with code, 43 data files | `python tools/show.py --modules` (data = 43 files, 0 code) |
| 14,013 labels all named; 1,738 RAM symbols, 80 structs, 258 constants; 0 errors 0 warnings | `python tools/lint.py` (`build/docs/lint2.log`) |
| one automatic name left (`data_C80602`), no `ram_`/`sub_` left | grep for `ram_`/`data_`/`sub_`/`loc_` + hex over `build/docs/full/src/**/*.s` |
| 17 routines without header (menu 11, system 6) | `python build/docs/headers.py` |
| 26 raw pieces | the `.incbin "rom/..."` lines of `build/docs/full/src`, sizes of `build/docs/full/rom/*.bin` summed (2,466) |
| 1,888,078 manifest bytes in 377 ranges | `python build/docs/codecsum.py` (sums `db/assets/*.txt`) |
| rotate 848,591 bytes moved, 19 SPC frames, 7 bytes on 9 frames; pad 297,478; 24.7 % of 190,890 code bytes | docs/relocation.md ("What is proven", "What it covers") |
| 74.7 % legit, 88.7 % legit+forced; 147 of 256 AI opcodes unused | docs/handoff/cover2.md |
| free space 144 / 51 / 31 / 32 / 17, fixed 52 + 33 + 94 = 179 | docs/modding.md; `BANK_02` = `C2:A000` from `build/docs/full/src/som.cfg` |
| 4 vague names, 7 header errors, 20 incomplete, of 160 | docs/handoff/audit.md |
| cc65 V2.19, pinned SHA-256 | `tools/setup.py` |

## Stale names and broken links

Checkers:
- `python build/docs/stale.py [--camel] [files]` checks for old module names, old paths, auto
  names that now have a name, undefined `Subsystem_Name` tokens and undefined `Struct::field`.
  It is adapted from `build/sweep/stale.py`.
- `python build/docs/links.py` checks relative Markdown links and anchors.

| Check | Before | After |
|---|---|---|
| stale names (README, CLAUDE.md, docs/*.md except layout.md, modules, formats) | 29 | 15, none real (below) |
| stale names, `--camel`, docs/modules | (not run before) | 3, none real |
| broken relative links | 0 of 154 | 0 of 331 (the new README files add links) |

The 15 left over are all intended:
- database.md, 9: examples of what automatic names look like (`sub_C0012C`, `data_D9FE2D`, ...).
- naming-guide.md, 2: made-up good and bad example names.
- bosses.md, 2: `Part_Update` and `Shot_Update` come from the pattern `<Boss>Part_Update`.
- action-scripts.md, 2: the `Aegagropilon_WalkListNN` pattern, and `Unused_DarkLich_List01`,
  which the page mentions as the old name of a list the database renamed during this session.

The `--camel` false positive is `battleMsg*` (a wildcard).

## Disagreements I could not settle

- **Codec bytes.** The manifests claim 1,888,078 bytes in 377 ranges. The build's counter says
  "1841887 from codecs" (1,841,955 earlier in the session) for the same 377 ranges. I did not find
  where the roughly 46,000-byte difference goes (`st["asset_bytes"]` in the generator). It may be
  ranges or parts of ranges that the generator writes another way. formats/README.md now gives
  both figures and says they differ.
- **Two coverage figures.** relocation.md says 24.7 % of the code is executed by the proof
  inputs; cover2.md says 74.7 % / 88.7 %. These come from different input sets, not a
  contradiction. The README states both, with what each covers.
- **`BANK_D9` free space.** modding.md lists `BANK_D9` 33 bytes as `fixed`. relocation.md says
  the pad build padded D9, and `D9:FC00-FFFF` is not in a fixed file of `db/modules.txt`. I could
  not tell from the docs whether those 33 bytes are in the fixed part. Left as written.
- **Agent wording.** database.md, naming-guide.md, emulator-harness.md, modding.md and CLAUDE.md
  still speak of agents, the coordinator and `build/<agent>`. That is right for CLAUDE.md. For
  the published reference pages it is a matter of style, and rewording them was beyond a
  consistency pass. Not changed.

## Would a layout re-run overwrite docs/modules? Yes, in two cases

`tools/dis/relayout_text.py` writes `docs/modules/<module>.md` for every module, built from the
docs at `--from REV`, unless it is given `--no-docs`.

- `python tools/dis/relayout_text.py --from c09d8ee~1 --check` now reports **21 file(s) would
  change**: the 20 module docs plus `tools/formats/setup/pooltables.py`. Before my edits it
  reported 0. So a re-run of the original apply step (`--from` a pre-layout revision) would
  replace all 20 pages with the generated text.
- `relayout_apply.md` step 7 has the gate `relayout_text.py --from HEAD~3 --check  # 0 file(s)
  would change`. That gate will now fail on any later layout change if HEAD~3 is before the
  layout.
- For a later layout change that renames no module, the script has nothing to do (step intro,
  line 9). If a module is renamed, the pages of the kept modules are re-rendered from REV. I could
  not test whether that keeps my structure without committing.

**Recommendation (tool not edited):** add `--no-docs` to the `relayout_text.py` calls in
`relayout_apply.md` (steps 5 and 7), or make `--no-docs` the default now that the subsystem docs
are hand-written.

With `--no-docs` the check still reports one file:
- `tools/formats/setup/pooltables.py` has the old module names `object_2-4` / `object_2` on
  lines 3, 28 and 167. Those should be `bosses`.
- It is a tool file, outside my scope.

## Not done

- The module docs keep the findings as earlier analysis wrote them. I checked their names
  against the database, not their claims against the code.
- The 17 routines without a header (menu 11, system 6) are listed in the README, not fixed.
- The audit's fix list (docs/handoff/audit.md section 7) was not checked for what has been
  applied since. The README quotes the audit's rates as a sample result.
- I did not reword agent and coordinator wording in the reference pages (see above).
- `docs/sources.md` and `docs/naming-guide.md` were not reviewed beyond the stale-name and link
  checks.
- The numbers will drift while the database work goes on. Re-run the commands above before
  publishing.
