# Data formats and codecs: index

Every ROM range that is not code is either rebuilt by a **codec** from editable files under the
gitignored `assets/` tree, typed in a module's `data.txt` (small tables next to code), or still
cut from the ROM as raw `.incbin` (the last table on this page). A codec claims its ranges in a
manifest `db/assets/<codec>.txt`; `python tools/build.py` runs each manifest's `!build` step,
uses a built file only when its bytes equal the ROM range, and falls back to the ROM slice
otherwise (`--strict-assets` makes a fallback an error). How manifests work:
[docs/database.md](../database.md#asset-manifests-dbassetscodectxt). To build a game from
*edited* assets (content and size may change) use `python tools/build.py --mod`:
[docs/modding.md](../modding.md).

Common commands (every codec has them; extra commands are listed per codec):

```
python tools/formats/<codec>/cli.py extract    # ROM -> assets/<codec>/ (never overwrites without --force where offered)
python tools/formats/<codec>/cli.py build --build-dir build/<agent>    # assets -> <build>/assets/<codec>/*.bin
python tools/formats/<codec>/cli.py verify --build-dir build/<agent>   # round trip ROM -> text -> bytes, and built files
python tools/build.py --build-dir build/<agent> --strict-assets        # the whole ROM; prints MATCH and the raw byte count
```

The build step of each codec extracts any asset file that is missing (so a fresh checkout
builds) and never touches an existing one; edited assets are therefore kept. Text assets are
UTF-8; pictures are indexed PNG (pixel indices only; the PNG palette is ignored).

## Codecs

Byte counts are the ROM bytes claimed by each manifest (state of agent data6's pass; recount
with `python tools/formats/gfx/cli.py list` or by summing the manifest).

| Codec (`tools/formats/`) | Manifest ranges / bytes | Covers (main ranges) | Assets (`assets/...`) | Format pages | Extra commands |
|---|---|---|---|---|---|
| `event` | 6 / 114,690 | event scripts and their pointer tables `C9:0000-FD7F`, `CA:0000-B57B`; text tables `C0:33F0`, `C0:5E6B`, `C7:7313`, `C7:784C` | `event/c9/`, `event/ca/` (script text), `event/tables/*.txt` | [event-script.md](event-script.md), [text.md](text.md) | |
| `vm` | 7 / 32,853 | AI type table and scripts `D0:0000-0FFF`, `D0:4ED3-BABF`; object set-up scripts `C1:61BA-6519`, `C2:00EE-019D`, `CA:BE00-BE57` | `vm/ai/`, `vm/setup/` | [ai-scripts.md](ai-scripts.md), [object-scripts.md](object-scripts.md) | `seeds` |
| `setup` | 16 / 60,802 | set-up object sprite scripts, frames, BG blocks, cell tables, graphics sets, palettes (`C1:4D80-7FFF`, `C7:C4F5-FA21`, `CA:B57C-FF6F`, `DB:F9A8-FF89`, `D0:BAC0-BDC0`, `C2:F19C-FFDB`); scripted-object records, action lists and scripts (`C2:D080-F19B`, `D0:BC34`), boss constant pool `DC:E000-E7FF` | `setup/*.txt` | [setup-sprites.md](setup-sprites.md), [action-scripts.md](action-scripts.md) | `report`, `ptrfields` |
| `anim` | 16 / 120,501 | animation tables, frame lists and scripts `D1:0000-F100`, frame list pointers `D0:FFD0`; sprite piece lists `D0:C0E6-C7FF`, `D3:6668-E9FF`, `D4:3000-4D1B`, `D4:C000-FDB5` (data5: `$F9` sound is 3 bytes; scripts in `scripts_v2.txt`) | `anim/*.txt` | [animation-scripts.md](animation-scripts.md) | `report` |
| `tables` | 17 / 17,310 | stat records `D0:1000-4C81` (weapons, monsters, spells, armour, items, levels, experience), special attacks `D0:BDC1-C0E5`, shops `D8:FB80-FD0C`, ring menu `D8:FD60-FFCB` | `tables/*.tsv` | [tables.md](tables.md) | `manifest` |
| `misc` | 37 / 17,141 | small engine tables: split screen, tile and palette animation (`C8:0340-0CFD`), mode 7 scene and world map tables (`C6:46EA`, `C6:7400-7DFF`, `C6:7600-7A7F`, `C7:FBA0`), Flammie sprite blocks `C0:A0B2-A461`, HUD tables `D2:7E30`, `D2:C600`, set-up shape tables `D9:7DE0-7FCE`, Fx tables `DC:FE8A-FF29`, weapon trail rows `D4:FFC8`, world map sky layers `C6:4A00-66FF` (data6: typed unused by data4, read by `WorldMap_ScrollSky`), multitap strings in `CF`; data5: window and menu tables `C7:7129-7312`, `C7:74EA-784B`, Fx effect data `DC:F800-F906`, `DC:FA91-FBE0`, `DC:FC05-FE89`, ring menu tables and shop messages `D9:FE12-FF07`, leftover text and tables `C0:36A2`, `C0:637D`, `C7:7BB7`, `CC:0B79`, `D2:8200` | `misc/*.txt` (`tables.txt`, `hud.txt`, `worldmap_v2.txt`, `setup_shapes.txt`, `fx.txt`, `weapon_trail.txt`, `world_sky.txt`, `unused_v2.txt`, `menus_v2.txt`, `fx_effects.txt`, `ring_messages_v2.txt`, `leftovers.txt`) | [tables.md](tables.md#engine-tables-toolsformatsmisc-agent-data3), [menus.md](menus.md), [effects.md](effects.md), [text.md](text.md) | `manifest`, `report` |
| `gfx` | 212 / 858,515 | tile pools `D5:0000-DA:0D5F`, `DC:0000-DF:FFFF`, weapon and caster tiles (`D4`, `D0:DF00`, `D1:F118`), world map / mode 7 tiles `C6:0000-3FFF`, `C6:6700-75FF`, palettes (`C8:1000-2DFF`, `CC:93B0-E26F`, `D1:F600-FFFF`, ...), sprite frame tables `D2:0000-7D0B`, `D3:0000-6667`, menu icons, font and window tiles in `D2`, mask-and-history streams `DA:1000-DB:F79C`, title picture `D2:E536-FDFD`, HUD / menu / credits tiles and colours (data4), unused frame records `D2:7D0C` and debug hex font `D9:FF08` (data5; reader `Debug_UploadHexDigit`), world map palette `Pal_WorldAlt` `C6:4840` (typed unused by data4, read by `World_LoadPalette`) | `gfx/<group>/*.png`, `*.pal.txt`, `frames/*.txt`, `*.bin` | [graphics.md](graphics.md) | `manifest`, `list`, `picture` |
| `lz` | 22 / 61,234 | the 22 LZ blobs (boot program `C7:7C00`, boot data `C7:B480`, title tiles `C7:C1C0`, `DC:E800`, `DC:F240`, packed graphics in `D8`, `DA`, `DB`) | `lz/*.bin` (decompressed contents) | [lz.md](lz.md) | `manifest`, `compress`, `decompress` |
| `maps` | 27 / 410,160 | world map rows and spots (`C6:7A80-7D3F`, `C6:7FC0-C7:4FFF`), map headers, doors, triggers, frames, objects (`C8:0000-FFFF`), tilesets and map pieces (`CB:0000-CF:FDFF`, `CC:E270` graphics lists) | `maps/*.json`, `maps/maps/`, `maps/pieces/`, `maps/raw/` | [maps.md](maps.md) | `manifest`, `selftest`, `render` |
| `sound` | 17 / 194,872 | sound driver block, sequences, samples, instruments (`C3:06C8-FFFF`, `C4`, `C5`); the SPC700 driver source itself is hand-maintained under `src/sound/spc/` | `sound/` (songs, sfx, samples as WAV + BRR, instruments) | [sound.md](sound.md) | `gen-driver` |
| **all** | **377 / 1,888,078** | | | | |

### Labels inside codec ranges (data6)

A manifest line labels only the start of its range. The tables, lists and records inside a
range carry labels in the codec's text form; `python tools/formats/codeclabels.py write` turns
them into project names and writes them in `labels.txt` format to
`db/assets/labels/<codec>/labels.txt` (`python tools/formats/<codec>/cli.py labels` prints one
codec's file; `codeclabels.py check` says whether the files are up to date and drops names that
clash with the database). The items of list and block runs (menu lists and blocks, shop
messages, Flammie frames: `tools/formats/misc/itemnames.py`) and the boss action lists and
shared script tails (`tools/formats/setup/listnames.py`) are labelled in the text with names
derived from the code that reads them (codecnames, `docs/handoff/codecnames.md`); a text label
that still carries an address (an item a later edit adds) would be published without a name
(the label exists, the generator gives it the automatic name). Texts written before those names
(`Menu_MagicLevelsBlock`, `obj0_list_D09A`) are translated through the same tables. The generator
reads these files (`tools/dis/db.py` `_load_codec_labels`, gen2). Labels named after the lowest
object type that uses a table or tile pool use the monster's name when the type is a monster
with a unique name in the game's string table (`AnimTable_MantisAnt`, `Gfx_ObjTiles_ShadowX1`;
`tables/names.py` `type_label_names`); other types keep the number (`AnimTable_Type90`).

| Codec | Labels (named) | What |
|---|---|---|
| `misc` | 193 (193) | window, menu, Fx, ring menu, HUD, world map sub-tables; shop messages (`ShopMsg_*`), menu tile / widget lists by layout (`Menu_SaveWidgets`), widget tile blocks (`Menu_ControllerBlock`), Flammie frames by part and pose (`WorldMap_FlammiePart1TurnLeftFrame0`) |
| `setup` | 1,430 (1,430) | per boss: record, action table, extra states, start / hit list, actions by number, action lists by role (`Kilroy_IdleList03`, `Kilroy_HitListHalfHp`, `Unused_KettleKin_List05`), shared script tails (`Hexas_ActionTail06`), list tables (`Aegagropilon_WalkLists`); the 133 constant-pool tables by reader (`Kilroy_AttackLists1`, `Projectile_HandlersByKind`); sprite scripts and palettes by index |
| `anim` | 347 (347) | animation and attack tables by type (monster name where known) and weapon, frame lists, piece tables, weapon offset tables |
| `tables`, `gfx` | 0 | every sub-table is a range of its own / no text labels |

### Formats by page

| Page | Formats |
|---|---|
| [event-script.md](event-script.md) | event VM byte code, opcodes, script pointer tables |
| [text.md](text.md) | dialogue character set, control codes, sub-strings; text tables |
| [ai-scripts.md](ai-scripts.md) | AI byte code of map objects and monsters, type table |
| [object-scripts.md](object-scripts.md) | object set-up scripts of types `$57-$7F` |
| [setup-sprites.md](setup-sprites.md) | set-up object sprite scripts, frames, BG blocks, cell tables, graphics sets, palettes |
| [action-scripts.md](action-scripts.md) | scripted-object (boss) records, action lists and action scripts, constant pool |
| [animation-scripts.md](animation-scripts.md) | actor animation tables, frame lists, animation and effect scripts, piece lists |
| [tables.md](tables.md) | stat records, shops, ring menu; "Engine tables" = the misc codec |
| [graphics.md](graphics.md) | tile formats, palettes, mask-and-history packing, sprite frame tables, title picture, `bits` glyph rows |
| [lz.md](lz.md) | the LZ compressor/decompressor |
| [menus.md](menus.md) | window geometry and style tables, letter pairs, menu layouts (tile lists, widget lists, tile blocks) |
| [effects.md](effects.md) | effect (Fx) definitions, VRAM block lists, sprite frame pieces, DMA and register tables |
| [maps.md](maps.md) | map headers, layers, pieces, tilesets, doors, triggers, objects, world map |
| [sound.md](sound.md) | sound driver protocol, sequences, BRR samples, instruments |

## What is still raw

The build prints the number of bytes still cut straight from the ROM ("... incbin from the
ROM"). After data5: **2,599 bytes** by the build's count (before data5: 6,913; before data4:
21,935; before data3: 127,854). The `.incbin "rom/..."` statements of the generated source add
up to 2,469 bytes in 27 pieces. The other **130 bytes** are not raw at all: they are the
pointer table `C8:0600-0681` (65 `ptr16` words, `db/modules/data/data.auto.txt`), which the
generator writes entirely as `.addr` lines but counts in full as incbin bytes, because
`_emit_incbin` in `tools/dis/gen.py` adds `e - s` for the region even when every byte went out
as a pointer field (it also writes an unused `rom/C80600.bin`). The same 130 bytes were the
difference before data4 and data5.

Since main moved the module boundaries (data5's pass), `C2:D077-D07F` (9 bytes, `00 00 00`
then `F7 F7 94 94 94 94`, in `object_4`'s file before `ScriptedObj_Data`) and `D0:DEFB-DEFF`
(5 bytes, `module_c_2`) are raw pieces of their own; `D0:DEEC-DEFA` is typed by `module_c_2`.

| Range | Bytes | What it is / what was checked |
|---|---|---|
| `C0:FD22-FF23` | 514 | `SineQuarterTable`, typed by `engine_3` in its `data.txt` (too large to list inline, so the generator writes `.incbin`); not a codec range on purpose |
| `DC:F02F-F23F` | 529 | between two title LZ blobs. Ruled out (data4, data5): an LZ blob (type byte `$26`), an LZ header anywhere inside, a token stream ending at `F240` (walks converge and run on to `F267`), a copy of other ROM bytes, a static reference; the only coverage read is `Lz_FetchToken` one byte past the previous stream. Fits the tail of an older LZ stream left in the image (7.0 bits/byte), not provable |
| `C0:7EDF-7FFF` | 289 | dead code of an older build, at its own address: `C0:7EF5-7FF1` equals `C0:7DE2-7EDE` (shop and ring routines) except 2-byte operands; calls inside the copy are shifted by `$113` (its own distance: the copy's `jsr $7F93` is the current `jsr $7E80`), calls out of it by `$138` / `$13F` (older layout), its message immediate is `#$FF3C` instead of `#$FEEC`. Before it: `52 41 4D 55` (ASCII) twice around two short `tsb` / `jsl $D0D5C1` / `rts` fragments; after it 14 bytes ending in `jsl $D0D5B4` / `rts`. Code-map territory: proposal in `docs/handoff/data5.md` |
| `C7:FA22-FAFF` | 222 | 192 high-entropy bytes (6.8 bits/byte), then a `$FF` run. Ruled out: tile shapes (data4), an LZ header (type `$91`), a title-picture container (node count `$94` needs a 445-byte header), a copy of other ROM bytes, a reader (no reference, no coverage read) |
| `DB:F79D-F82D` | 145 | structured bytes after the mask-and-history streams; no static reference, no coverage read; entries of the `D0:BB0C` pointer table point into it (data4) |
| `C0:FF24-FFAF` | 140 | a word ramp up to `$0100` right after `SineQuarterTable` (a byte-shifted sine top); no reader |
| `DB:FF8A-FFEE` | 101 | bytes rising `$C0` to `$FE` (the top of a sine table); no reader |
| `DC:FF2A-FF7F` | 86 | after `Fx_SineTable`: 10 words `$00FF`, then bytes; no reader |
| `C0:37AD-37FF` | 83 | after the old status names: `$00`, two words, nine copies of the credits colour triple `$7FFF $7FFF $5694` (as at `C9:FFDB`), then 24 bytes of no known shape; no reader |
| `C1:003C-0084`, `C1:2741-2759` | 98 | `$FF` padding around 65816 code with no caller (proposed as code, `data4.md`) |
| `C0:FFB0-FFDF` | 48 | cartridge header area (header module) |
| `CF:FFD3-FFFF` | 45 | after the last multitap signature; not text |
| `C2:AECC-AEF3` | 40 | 1bpp-looking bytes, no reader |
| `C7:B464-B47F` | 28 | between the boot program and boot data LZ blobs; one past-the-end `Lz_FetchToken` read; no LZ header, no copy elsewhere |
| `D1:F101-F117`, `D4:4D1C-4D27` | 35 | parts of a tile whose other bytes belong to a neighbouring codec range (anim); kept raw |
| `C7:FBD0-FBDF` | 16 | between the scene sprite tables and the menu colours; no reader |
| `CC:0BF3-0BFF` | 13 | after the old naming help text (`CC:0B79`, now misc); no reader, no shape found |
| `C2:D077-D07F` | 9 | see above (module boundary change on main) |
| `DC:F7FA-F7FF` | 6 | after the LZ blob `DC:F240`; one past-the-end `Lz_FetchToken` read; no layout |
| `D0:DEFB-DEFF` | 5 | see above |
| `DC:FA8F-FA90` | 2 | bytes 4-5 of the burst VRAM block list `DC:FA8B`, whose first 4 bytes are a `.byte` line in `module_e_dcf927.s`; claimable once the code map ends at `DC:FA8B` |
| `C9:FFF9-FFFF`, `D0:4ED0-4ED2`, `C7:C1BD-C1BF`, `D8:FF16-FF17` | 15 | small gaps between claimed ranges |
