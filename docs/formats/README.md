# Data formats and codecs: index

Every ROM range that is not code is either rebuilt by a **codec** from editable files under the
gitignored `assets/` tree, typed in a module's `data.txt` (small tables next to code), or still
cut from the ROM as raw `.incbin` (the last table on this page). A codec claims its ranges in a
manifest `db/assets/<codec>.txt`; `python tools/build.py` runs each manifest's `!build` step,
uses a built file only when its bytes equal the ROM range, and falls back to the ROM slice
otherwise (`--strict-assets` makes a fallback an error). How manifests work:
[docs/database.md](../database.md#asset-manifests-dbassetscodectxt).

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

Byte counts are the ROM bytes claimed by each manifest (state of agent data4's pass; recount
with `python tools/formats/gfx/cli.py list` or by summing the manifest).

| Codec (`tools/formats/`) | Manifest ranges / bytes | Covers (main ranges) | Assets (`assets/...`) | Format pages | Extra commands |
|---|---|---|---|---|---|
| `event` | 6 / 114,690 | event scripts and their pointer tables `C9:0000-FD7F`, `CA:0000-B57B`; text tables `C0:33F0`, `C0:5E6B`, `C7:7313`, `C7:784C` | `event/c9/`, `event/ca/` (script text), `event/tables/*.txt` | [event-script.md](event-script.md), [text.md](text.md) | |
| `vm` | 7 / 32,853 | AI type table and scripts `D0:0000-0FFF`, `D0:4ED3-BABF`; object set-up scripts `C1:61BA-6519`, `C2:00EE-019D`, `CA:BE00-BE57` | `vm/ai/`, `vm/setup/` | [ai-scripts.md](ai-scripts.md), [object-scripts.md](object-scripts.md) | `seeds` |
| `setup` | 16 / 60,802 | set-up object sprite scripts, frames, BG blocks, cell tables, graphics sets, palettes (`C1:4D80-7FFF`, `C7:C4F5-FA21`, `CA:B57C-FF6F`, `DB:F9A8-FF89`, `D0:BAC0-BDC0`, `C2:F19C-FFDB`); scripted-object records, action lists and scripts (`C2:D080-F19B`, `D0:BC34`), boss constant pool `DC:E000-E7FF` | `setup/*.txt` | [setup-sprites.md](setup-sprites.md), [action-scripts.md](action-scripts.md) | `report`, `ptrfields` |
| `anim` | 16 / 120,501 | animation tables, frame lists and scripts `D1:0000-F100`, frame list pointers `D0:FFD0`; sprite piece lists `D0:C0E6-C7FF`, `D3:6668-E9FF`, `D4:3000-4D1B`, `D4:C000-FDB5` | `anim/*.txt` | [animation-scripts.md](animation-scripts.md) | `report` |
| `tables` | 17 / 17,310 | stat records `D0:1000-4C81` (weapons, monsters, spells, armour, items, levels, experience), special attacks `D0:BDC1-C0E5`, shops `D8:FB80-FD0C`, ring menu `D8:FD60-FFCB` | `tables/*.tsv` | [tables.md](tables.md) | `manifest` |
| `misc` | 30 / 11,765 | small engine tables: split screen, tile and palette animation (`C8:0340-0CFD`), mode 7 scene and world map tables (`C6:46EA`, `C6:7400-7DFF`, `C6:7600-7A7F`, `C7:FBA0`), Flammie sprite blocks `C0:A0B2-A461`, HUD tables `D2:7E30`, `D2:C600`, set-up shape tables `D9:7DE0-7FCE`, Fx tables `DC:FE8A-FF29`, weapon trail rows `D4:FFC8`, unused maps `C6:4A00-66B7`, multitap strings in `CF` | `misc/*.txt` (`tables.txt`, `hud.txt`, `worldmap.txt`, `setup_shapes.txt`, `fx.txt`, `weapon_trail.txt`, `unused.txt`) | [tables.md](tables.md#engine-tables-toolsformatsmisc-agent-data3) | `manifest`, `report` |
| `gfx` | 210 / 858,056 | tile pools `D5:0000-DA:0D5F`, `DC:0000-DF:FFFF`, weapon and caster tiles (`D4`, `D0:DF00`, `D1:F118`), world map / mode 7 tiles `C6:0000-3FFF`, `C6:6700-75FF`, palettes (`C8:1000-2DFF`, `CC:93B0-E26F`, `D1:F600-FFFF`, ...), sprite frame tables `D2:0000-7D0B`, `D3:0000-6667`, menu icons, font and window tiles in `D2`, mask-and-history streams `DA:1000-DB:F79C`, title picture `D2:E536-FDFD`, HUD / menu / credits tiles and colours (data4) | `gfx/<group>/*.png`, `*.pal.txt`, `frames/*.txt`, `*.bin` | [graphics.md](graphics.md) | `manifest`, `list`, `picture` |
| `lz` | 22 / 61,234 | the 22 LZ blobs (boot program `C7:7C00`, boot data `C7:B480`, title tiles `C7:C1C0`, `DC:E800`, `DC:F240`, packed graphics in `D8`, `DA`, `DB`) | `lz/*.bin` (decompressed contents) | [lz.md](lz.md) | `manifest`, `compress`, `decompress` |
| `maps` | 27 / 410,160 | world map rows and spots (`C6:7A80-7D3F`, `C6:7FC0-C7:4FFF`), map headers, doors, triggers, frames, objects (`C8:0000-FFFF`), tilesets and map pieces (`CB:0000-CF:FDFF`, `CC:E270` graphics lists) | `maps/*.json`, `maps/maps/`, `maps/pieces/`, `maps/raw/` | [maps.md](maps.md) | `manifest`, `selftest`, `render` |
| `sound` | 17 / 194,872 | sound driver block, sequences, samples, instruments (`C3:06C8-FFFF`, `C4`, `C5`); the SPC700 driver source itself is hand-maintained under `src/sound/spc/` | `sound/` (songs, sfx, samples as WAV + BRR, instruments) | [sound.md](sound.md) | `gen-driver` |
| **all** | **368 / 1,882,243** | | | | |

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
| [maps.md](maps.md) | map headers, layers, pieces, tilesets, doors, triggers, objects, world map |
| [sound.md](sound.md) | sound driver protocol, sequences, BRR samples, instruments |

## What is still raw

The build prints the number of bytes still cut straight from the ROM ("... incbin from the
ROM"). After data4: **6,913 bytes** by the build's count (before data4: 21,935; before data3:
127,854). The `.incbin "rom/..."` statements of the generated source add up to 6,783 bytes in
34 pieces; the build's count is 130 bytes higher, as it was before this pass (21,935 vs
21,805), which was not looked into. The list, with what was checked (details in [graphics.md](graphics.md#not-identified)
and `docs/handoff/data4.md`):

| Range | Bytes | What it is / what was checked |
|---|---|---|
| `C7:74EA-784B`, `C7:7129-7312` | 1,356 | menu tile blocks and small menu tables between the text tables; read by many menu routines (`C0:0481-0E9C`, `C0:2065-2751`, `C7:5AC0`, `C7:60DF-6210`); some 40 labelled pieces of different shapes, layout per reader not settled (a menu codec job) |
| `DC:F7FA-F906`, `DC:FA8F-FBE0`, `DC:FC05-FE89` | 1,252 | Fx engine data (`DC:F800` effect entries read by `Fx_LoadEffect` `C1:37E7`, DMA kind tables `F838/F83D/F842`, register table `FC8E`, block lists), interleaved with Fx code (`DC:F927-FA8F`); entry layout only partly known |
| `DC:F02F-F23F` | 529 | between two title LZ blobs; not an LZ blob (invalid type byte); no static reference; only coverage read is `Lz_FetchToken` touching its first byte |
| `C0:FD22-FF23` | 514 | `SineQuarterTable`, typed by `engine_3` in its `data.txt` (too large to list inline, so the generator writes `.incbin`); not a codec range on purpose |
| `D9:FE12-FFDE` | 461 | read by `D9:FDE9` (`FE12-FE1E`), `D0:CC35` (`FEF4-FF06`), `C0:717B` (`FF16`); words then text-like bytes with `$7F $52` separators; not decoded |
| `D2:8200-8399` | 410 | 205 byte pairs; no static reference, no coverage read |
| `C0:36A2-37FF` | 350 | no reference, no coverage read; decodes as zero-terminated strings in the dialogue set (status names, then a garbled second copy), the last bytes are not text: a leftover |
| `C0:7EDF-7FFF` | 289 | unreachable code fragments (module_c's comment: leftovers of `Shop_RemoveSoldItem` / `Shop_ShowMessage`) |
| `D2:7D0C-7DFF` | 244 | after the `D2` sprite frames; no pointer, no coverage read, does not parse as frame records |
| `C7:FA22-FAFF` | 222 | 192 high-entropy bytes (not tile shaped), then a `$FF` run; no reader |
| `DB:F79D-F82D` | 145 | structured bytes after the mask-and-history streams; no reference, no coverage read |
| `C0:FF24-FFAF` | 140 | a word ramp up to `$0100` right after `SineQuarterTable` (a byte-shifted sine top); no reader |
| `CC:0B79-0BFF` | 135 | credits text of the credits engine in bank `CC` (handlers `Credits*_Char*`); the credits text form is not decoded |
| `C0:637D-63FF` | 131 | after the battle messages: labels `BattleMsg_OpenWindowCode` / `CloseWindowCode` (no reference), then text-like bytes |
| `DB:FF8A-FFEE` | 101 | bytes rising `$C0` to `$FE` (the top of a sine table); no reader |
| `DC:FF2A-FF7F` | 86 | after `Fx_SineTable`: 10 words `$00FF`, then bytes; no reader |
| `C1:003C-0084`, `C1:2741-2759` | 98 | `$FF` padding around 65816 code with no caller (proposed as code, `data4.md`) |
| `C7:7BB7-7BFF` | 73 | words and strings in the dialogue set after `Text_StatusScreen`; `C7:643E` reads `7BB7-7BBB` |
| `C0:FFB0-FFDF` | 48 | cartridge header area (header module) |
| `CF:FFD3-FFFF` | 45 | after the last multitap signature; not text |
| `C2:AECC-AEF3` | 40 | 1bpp-looking bytes, no reader |
| `C7:B464-B47F` | 28 | between the boot program and boot data LZ blobs; one `Lz_FetchToken` read of its first byte |
| `D1:F101-F117`, `D4:4D1C-4D27` | 35 | parts of a tile whose other bytes belong to a neighbouring codec range (anim); kept raw |
| `D0:DEEC-DEFF` | 20 | tail of `module_c_2` code (data3) and 4 unknown bytes |
| `C7:FBD0-FBDF` | 16 | between the scene sprite tables and the menu colours; no reader |
| `C9:FFF9-FFFF`, `D0:4ED0-4ED2`, `C7:C1BD-C1BF`, `D8:FF16-FF17` | 15 | small gaps between claimed ranges |
