# Hand-off: data3 (set-up object data, action scripts, engine tables, more tiles)

Agent `data3`. New codecs: `tools/formats/setup/` (set-up object sprite scripts, frames, BG
blocks, cell tables, graphics sets, palettes, scripted-object records, action lists and action
scripts, boss constant pool; manifest `db/assets/setup.txt`) and `tools/formats/misc/` (small
engine tables; `db/assets/misc.txt`). New ranges in `tools/formats/gfx/ranges.txt`. Formats:
`docs/formats/setup-sprites.md` (new), `docs/formats/action-scripts.md` (corrected and
extended), `docs/formats/tables.md` ("Engine tables"), `docs/formats/graphics.md`.

## Result

| | |
|---|---|
| raw `.incbin` from the ROM, before (build count) | 127,854 bytes |
| raw `.incbin` from the ROM, after (build count) | 21,935 bytes |
| codec ranges | 297 -> 327, `--strict-assets` MATCH, 0 fell back |
| lint | 0 errors, 0 warnings |

Decoded (every range: `verify` round trip MATCH, then the full build MATCH):

| Range | Bytes | Codec | What |
|---|---|---|---|
| `DB:F9A8-FC9F` | 760 | setup | sprite script table (380 words -> bank C1) |
| `C1:664E-7FFF` | 6,578 | setup | sprite scripts (tail `7DEB-7FFF` decoded as unreached script data) |
| `CA:BE58-FF6F` | 16,664 | setup | sprite frames, bank CA |
| `C7:C4F5-FA21` | 13,613 | setup | sprite frames, bank C7 |
| `DB:FCA0-FF89` | 746 | setup | sprite frames, bank DB |
| `CA:B57C-BDFF` | 2,180 | setup | frames no script uses (layout from the repeated stretches of `CA:BE58`; 349 bytes stay `.byte`) |
| `C1:4D80-61B9` | 5,178 | setup | 49 BG frame blocks (cells decoded; packed ones re-packed exactly) |
| `C1:651A-664D` | 308 | setup | 4 cell tables |
| `D0:BAC0-BC33` | 372 | setup | graphics sets, palette id table (labels) |
| `D0:BC52-BDC0` | 367 | setup | graphics entries |
| `C2:F19C-FFDB` | 3,648 | setup | 114 palettes (label `Setup_PaletteRowData`, object_4's name) |
| `D0:BC34-BC51` | 30 | setup | scripted-object record table |
| `C2:D080-D3F8` | 889 | setup | records 0, 2 with lists, action tables, scripts |
| `C2:D451-EFBD` | 7,021 | setup | records 6, 1, 14, 12, 5, 3, 9, 13, 4, 8, 7, 10 |
| `C2:F00C-F19B` | 400 | setup | record 11 |
| `DC:E000-E7FF` | 2,048 | setup | boss constant pool (365 list addresses as labels, rest bytes) |
| `C8:0340-03DF` | 160 | misc | split-screen line table and tiles |
| `C8:0400-04B6` | 183 | misc | tile animation sets |
| `C8:0682-06C1` | 64 | misc | generated tile animation frame words |
| `C8:0800-0CFD` | 1,278 | misc | palette animation (base label, offsets, entries, colours) |
| `C6:46EA-483F` | 342 | misc | mode 7 scene sine words, globe gradient |
| `C6:7600-7A7F` | 1,152 | misc | world map landing bits, 256 destination records |
| `D4:4D28-BFFF` | 29,400 | gfx | weapon tiles `$337-$7FF` (3bpp row-interleaved) |
| `D1:F118-F5AF` | 1,176 | gfx | 49 tiles of the `D1:F100` block |
| `D0:DF00-FFCF` | 8,400 | gfx | 350 caster tiles (`Spell_LoadCasterTiles`) |
| `C6:6700-6BFF`, `C6:75D0-75FF` | 1,328 | gfx | mode 7 scene sprite tiles, mode 7 tiles, colours |
| `D2:C900-D07F` | 1,920 | gfx | ring menu icon colours (192 x 5) |

Edit tests (scratch copies under `build/data3/`, codec build from the copy, bytes compared):
- frames: a piece added to `frame_CABE66`, 4 bytes taken off the end: count byte 2 -> 3, 655
  script bytes changed (every later frame pointer moved by 4).
- action scripts: `sfx` added to `obj0_act_00`, one `duration` removed in object 2: the action
  table entries after it +3, record table entry 2 `D20A -> D20D`, the 32 pool words that address
  object 2's lists moved.
- palette animation: 2 entry bytes added, one colour removed: `PaletteAnim_ColourBase`
  `08E4 -> 08E6`.
- palettes: one colour changed, exactly that word differs.
- routine rename: a db copy with `Mantis_Init` renamed: `setup verify` still MATCH (routine words
  are written `NAME@XXXX`, the address is the fallback when the name is gone).
- A ROM-level edit build is not possible: `build.py` uses a codec file only when its bytes equal
  the ROM.

Relocation: `python tools/formats/setup/cli.py ptrfields` prints 3,532 `ptrfield` lines
(routine words of the action data, list/script/record/frame/block/palette addresses). With them
appended to a copy of `db/seeds.txt` (`SOM_DB=build/data3/db`), `tools/dis/reloc.py` and the
build give MATCH and the routine words appear as `.addr .loword(Mantis_Init)` etc. The misc codec
needs one more: `ptrfield C8:0800 ptr16 bank=C8`. Not added to `db/seeds.txt` (not mine). A
shifted build was not run.

## Coordinator note (PR #28/#29) handled

- `sub_C1E40E` -> `AttackAnim_Choose`, `sub_C1E4CC` -> `AttackAnim_GetTargetRange` in
  `db/assets/anim.txt`, `tools/formats/anim/bank.py`, `docs/formats/animation-scripts.md`.
- `Map_RequestLoad`: no docs/formats page or asset uses it.
- `Math_SineTable_C0` (`C0:FD22`): the misc range was removed earlier in this pass because it
  overlapped engine_3's typed `SineQuarterTable`; `C0:FD22-FF23` (654 bytes incl. the 257-word
  quarter wave) stays engine_3's, raw `.incbin`. Not in `db/assets/misc.txt`.
- object_4 data map: no overlap with the claimed ranges (its code `C2:D3F9-D401`, `D407-D451`,
  `EFBE-EFDC`, data `C2:EFDC-F00C`, are outside them). The palette range uses its label name.

## Corrections to earlier docs

- `action-scripts.md`: the data ends at `C2:F19B`, not `FFFF`; `C2:F19C-FFDB` are set-up
  palettes. Data is one block per object (record, extra states, lists, table, scripts); `object_4`
  code sits between blocks at `C2:D3F9-D450` and `C2:EFBE-F00B`. The `DC` list tables are not
  limited to `DC:E000-E1D9`. There is a list-address table in bank C2 (`C2:DAD2`).
- `graphics.md` "Not identified": the CA and C7 ranges are set-up sprite frames with a reader
  (`SetupObj_BuildFrame`), not piece lists behind a 16-bit count; `D1:F101-F5AF` has a reader
  (the 3bpp expanders, base `D1:F100` at `C1:85FF`); `D4:4D1C-BFFF` is weapon tiles, not partly
  code.
- `data2.md` "D4:C000 word 0 (* 24): target not followed": the bases `$0000-$067A` index the
  3bpp tiles of bank D4 from `D4:0000`.
- object_1 comment on `SetupObj_BuildPieceList` ("piece size 8 or 16 from attribute bit 4"): the
  size is bit 5 of the attribute high byte, values 16 / 32 (`SetupObj_PieceSizes` `C2:1EE9`).
- `db/modules/data/data.auto.txt` `C9:0000 +$14E4 ptr16 bank=CA`: wrong. The C9 table is 1,024
  words for bank C9 (`C9:0000-07FF`, `event-script.md`); `C9:0800-14E3` is script data. It makes
  bogus labels such as `data_CAB57F` and references like `SetupFrames_CA+16594`; its generator
  input needs fixing by its owner.

## Names proposed (code / RAM owners apply)

| Address | Proposed | Evidence |
|---|---|---|
| `C2:DAD2` (`data_C2DAD2`) | `Aegagropilon_WalkLists` | 12 list addresses read `lda f:,x` by targetDir in `Aegagropilon_IdleListMode0` `C2:51C4` |
| `DB:F9A8` | `SetupAnim_ScriptTable` (manifest label) | `SetupObj_StepAnimScript` `C2:13F2` |
| `C8:0800` | `PaletteAnim_ColourBase` (manifest label) | word added to entry * 30, `C2:BD16` |
| `C6:7600` / `C6:7780` | `WorldMap_LandingBitmap` / `WorldMap_Destinations` | `C0:81B8` / `C0:8223` |
| `D0:DF00` | `Gfx_CasterTiles` (manifest label) | `Spell_LoadCasterTiles` `C1:8621` |
| `C2:36B8` | an entry inside `ScriptedObj_CallRoutine` (`C2:36B3`) used as an `until` routine by one script; needs a local label | `assets/setup/actions.txt` |

Needed in files I do not own:

- `D0:DEEC-DEFB` (16 bytes) is the tail of `module_c_2`'s code (the routine at `D0:DEE1`
  continues: `lsr` x4, `tay`, `pla`, `xba`, `rts`, then a second copy); the module boundary ends
  at `DEEC`, so the bytes are raw in the data file. `D0:DEFC-DEFF` 4 bytes unknown.
- `C2:D057-D3F8` is in `engine_7`'s file `engine_c2c000.s` but is scripted-object data (from
  `C2:D080`) plus 41 unknown bytes `C2:D057-D07F` (no reader found).
- `C2:DAB5-DAD1`: 29 bytes of 65816 code with no reference, inside record 14's block; kept as
  bytes in the codec.
- The boss routines load list addresses as immediates (`lda #$D0AA` and about 90 more in
  object_2-4); they need `operands.txt` lines (`.loword(...)`) to follow the data after a move.
- `C0:1E8C` `jsl data_C7D000` (when `eventFlags+246` is set) jumps into sprite frame data: a
  dead debug call.
- The reloc run with my new gfx label changed `engine_4/operands.auto.txt` (`data_D0DF00` ->
  `Gfx_CasterTiles`) in the scratch db only; the coordinator's next reloc will do the same.
- Script 281 (`C1:77F8`) ends on frame `C7:BE58`, inside the boot LZ block (probably meant
  `CA:BE58`; never shown in play).

## Still raw (21,935 bytes by the build; the larger pieces)

| Range | Bytes | Checked |
|---|---|---|
| `C6:4840-66FF` (in pieces) | ~7,900 | no reader in the coverage logs or static references; zero runs between blocks |
| `D2:7D0C-83FF` | 1,678 | `D2:7E00` colours (`Map_LoadBgPalettes`), `7E30-7E6A` (`Hud_DrawFrame`), `7E70+` (`Bg3_LoadTiles`); extents not settled |
| `C7:FA22-FFFF` | 1,502 | high-entropy block and a `$FF` run; `C7:FBA0`/`FBB8` read by `Mode7Scene_BuildSprites`; rest unknown |
| `D2:DFE4-E535` | 1,362 | glyph-like; two stray coverage reads only |
| `DC:FC05-FFFF` | 1,019 | `DC:FF80-FFFF` read by `Credits_Finish`, `DC:FE8A` by `Fx_UpdateFieldEffect`; not decoded |
| `C7:74EA-784B`, `C7:7129-7312` | 1,356 | menu tile blocks (`Menu_DrawTileBlock`, `WindowEdit_DrawPreview`, `Window_OpenDrawEdges`): a menu codec job |
| `C0:FD22-FF23` | 654 | engine_3 typed `SineQuarterTable` (too big for inline source); not claimed |
| `CC:FD80-FFFF` | 640 | `Menu_LoadCharacterSprites` reads `CC:FD80-FDFF` |
| `DC:F02F-F23F` | 529 | not an LZ blob (type byte invalid); one coverage read by `Lz_FetchToken` |
| `C0:A0B2-A2BD`, `C0:A2EE+` | 896 | world map sprite blocks (`WorldMap_PutSpriteBlock`) |
| `D2:FDFE-FFFF` | 514 | no reader found |
| `C2:B8D6-BAD5` | 512 | no reader found (engine_7 file) |
| `D9:7DE1-7FCF` | 494 | sine terms (`RingMenu_SineTerm`, `Math_SinQuarterTurn`) and set-up tables `D9:7EE0/7EE5/7F0D/7F35`; boundaries not settled |
| `D2:C600-C6D5`, `D2:C70A-C8FF` | 716 | `D2:C600` = 8 bytes per icon type (`Hud_LoadIconForType`); `C70A-C8FF` no reader |
| `D1:F101-F117`, `D4:4D1C-4D27` | 35 | partial tiles before the tile ranges |
| others | < 470 each | not examined |

## Not done

- Ranges with readers but unsettled layout (table above) are left raw.
- No `ptrfield` lines were added to the database; without them the codec ranges are correct only
  in the original layout.
- In `D0:BAC0-BC33` and the pool `DC:E000` only proven pointer runs are labels; the rest is bytes
  or words where the element sizes are not proven by the code.
