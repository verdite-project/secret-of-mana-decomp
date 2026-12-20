# Hand-off: gen2 (generator: codec interior labels, views for of= arrays, setmx)

Agent gen2, branch `tools/gen2` (from main 1f4f0e2, origin/main 4a3dbb7 merged). No pushes, no
outside sources, no emulator runs.

## 1. Codec interior labels: done

- `tools/dis/db.py`: `DB._load_codec_labels()` reads `db/assets/labels/<codec>/labels.txt` last.
  Precedence is below the modules' `labels.txt` (the same rank as a manifest `label=`). If a module
  label, RAM symbol, constant, struct or manifest `label=` already has the address or name, the
  entry is left out with a warning (a name clash keeps the label but gives it the automatic name).
  `Label.codec` holds the codec name and `module` is None.
- `tools/lint.py`: the module-filing check skips these labels (module None). Style and uniqueness
  are still checked. `codec_labels_fresh()` runs the `codeclabels.py` providers in-process
  (about 2 s) and reports an **error** for any file that `write` would change. Tested: one edited
  name gives `out of date: run python tools/formats/codeclabels.py write`. A module label added at
  a codec label's address gives the warning and the stale-file error.
- `tools/formats/codeclabels.py`: `validate()` ignores the labels that the loader added
  (otherwise it would see its own output as taken). Its docstring is updated.
- `tools/modbuild.py`: `ModPlan.codec_label_corr()` is called from `resolve()`. For each changed
  range of a codec that has a label provider, it runs the provider on the ROM texts and on the
  edited tree (`<assets>/<codec>/`). Each text label found in both gives an old offset -> new
  offset in `ModAsset.corr`, which `ref()` uses first. Labels and references to them therefore
  land where the codec put them, also inside the edited part.
- `reloc.py` was rerun: 8 `operands.auto.txt` files were rewritten from `Base+N` to the interior
  labels (`retptr`/`xptr` lines in object_2/3/4 and others).

Counts are measured on the generated source (`build/gen2/tools/count_plus.py`, untracked). They
cover `Name+N` operands where `Name` is a ROM label, in instructions and in data
(`.addr`/`.faraddr`):

| | before (1f4f0e2) | after (same base) | after merging main |
|---|---|---|---|
| labels (named) | 12,061 (12,041) | 13,898 (13,331) | 13,880 (13,333) |
| `Label+N` operands, all | 23,238 | 20,705 | 20,699 |
| of them in instructions | 703 | 539 | 533 |
| into misc/setup/anim ranges | 15,092 | 12,559 | |
| `Label+N` whose target is exactly a codec label address | 2,533 | 0 | 0 |

data6 reported 1,516 -> 105 with its own count, which it did not define. Mine is the exact-target
row: 2,533 -> 0. Most of the remaining `+N` values are anim pointer fields into `Anim_Scripts` and
other ranges whose items get no published label.

Gates on that commit: strict build MATCH, `--mod` identical, `--shift rotate` SHIFTED BUILD OK,
lint 0/0.

**Mod-build proof** (`build/gen2/assets-edit`, a copy of `assets/`): one word was appended to the
anim piece table `epieces_spell00_b1` (`assets/anim/pieces.txt`, D3:6680). Result:
`Pieces_Effects` grew 33,688 -> 33,690 (+2), `BANK_D3` free 32 -> 30, MOD BUILD OK.
`anim/cli.py labels --src` gives `Pieces_Spell00_B3` D3:669C -> D3:669E and every later table +2.
In the generated `bank_d3_0000.s`, `Pieces_Spell00_B3:` and the later table labels now sit after
the added `.addr` line. Without `codec_label_corr` (same build, call disabled) they sit one word
early, on the inserted entry. The two ROMs have the same SHA-1 because nothing addresses these
labels by bytes (the tables codec writes the spell-block pointers itself), so only the source
shows the difference.

## 2. Views for of=Struct arrays: done

- `gen.py`: `_of_views()` returns the views that an `X=`/`Y=` view-list context names for each
  struct. `_ram_expr(..., of_views)` passes them to `_field_expr` for an of=Struct array and marks
  the context as used.
- Nested records: a struct field line may carry `of=Struct` (`db.py`: `Struct.field_of`, resolved
  after loading, error if not a struct). `_field_expr` writes `Outer::field[+$N]+Inner::sub` and
  passes the views down. `analysis._view_value` accepts the views of such inner structs
  (`Actor:missiles:trail`).
- `db/global/structs.txt`: `missileSlots ... of=MissileSlot`.
- 250 of the 253 ctx3-a overrides were removed from engine_3 (26), engine_4 (178), engine_6 (11)
  and engine_7 (35). In their place are 106 context lines in the same modules' `context.txt`,
  section headed `(gen2)`. Each range spans only former override sites with no other instruction
  indexed by the same register between them; merging wider would have turned effectX/effectY into
  missile fields (tried, 32 lines changed). **The source diff is empty**: textually identical.
  The 3 that stay (C1:E640/E650/E660, `actors+$N+Actor::framePieces+3`) are fixed-slot operands
  with no index register.

## 3. Smaller items

- Raw byte count: already fixed on main (C8:0600 is typed in `data/data.txt`). The build prints
  `2469 incbin from the ROM`. Nothing changed here.
- docs/database.md: codec interior labels (Labels), `of=Struct` fields (Structs), view selection
  for of= arrays (context table, Struct binding), `setmx` (Tracing), the lint freshness error
  (lint), interior labels in `--mod`. docs/modding.md: how interior labels follow an edit.

## 4. setmx (coordinator's extra task): done

`setmx <run addr> m8|m16 [x8|x16]` in a trace file (`db.py` parses it into `DB.mxforce`,
`trace.py` hands it to the tracer). `tracer.py` overrides m/x at the top of the instruction loop,
so the instruction is marked only with the forced state and `code_ranges` starts a range there.
The change is about 15 lines.

Applied: `db/modules/ui_1/trace.txt` sets `C0:009F` and `C0:00A5` to m16 x16, and
`db/modules/engine_3/trace.txt` sets `00:E903` to m8 x16, each with its evidence.

| | before | after |
|---|---|---|
| ui_1 code.txt | `C0:009F-C0:00B5 m8 x8 t2` | `C0:009F-C0:00B5 m16 x16 t2` |
| C0:00A5-00A8 | `8/8 phb / phx / pha / php` | `16/16 phb / phx / pha / php` |
| C0:00A2 `jmp Ui_NoOp` | 8/8 | 16/16 (the same range; the coverage also observed mx) |
| engine_3 code.txt | `C0:E7E9-C0:E9F4 m8 x16` | `C0:E7E9-C0:E903` + `C0:E903-C0:E9F4 m8 x16` |
| C0:E903 / E906 / E907 | `16/16 lda ... / lsr a / rep #$20` | `8/16` for all three |

The bytes are the same (MATCH). Generated source: only the two header comments change; no width
directive was needed. `regs.py` now also sees DB=$7E through C0:00B8 (`ui_1/context.auto.txt`:
one line where there were three). The `M/X:` headers of `Dialogue_BindWindowObjectFar`
(ui_1/comments.txt) and `Object_SortDrawLists` (engine_3/comments.txt) now say the state is
forced by `setmx` instead of "the listing shows ...".

## Not done

- Data6's 1,516 -> 105 figure is not reproduced as a number; my definitions are above.
- The C1:E640/E650/E660 overrides stay (no index register to carry a view).
- Immediates into codec ranges (`ldx #$F81E`, shop messages) are unchanged: that is relocation's
  work.
