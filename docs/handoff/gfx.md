# Hand-off from the `gfx` agent

Names, RAM fields, tracer seeds and open ends found while building the graphics codec
(`tools/formats/gfx/`). Formats and the range inventory:
[`docs/formats/graphics.md`](../formats/graphics.md). Manifest: `db/assets/gfx.txt`
(182 ranges, 798,996 bytes; `python tools/build.py` uses all of them, 0 fall back).

Analysis is static, plus the read coverage of the `emu` agent's runs
(`build/emu/coverage/*.romread.tsv`, `*.cdl`) to confirm which bytes a routine reads. No
outside source was used, so there is nothing to add to `docs/sources.md`.

Addresses are `bank:offset`. Names are proposals in the project style; the evidence column
says what the code was seen to do. Where a routine starts earlier than the instruction that
touches the data, the routine start is given and the instruction in the evidence.

## 1. Naming hand-off

### Packed graphics (bank `C2`, module `object_1`)

| Address | Proposed name | Evidence |
|---|---|---|
| `C2:24F1` | `Gfx_UnpackToRam` | groups = `($68 + 7) >> 3`; per group a mask byte from `[$79]`, 8 bits from the top: 1 = next byte of `[$79]`, 0 = `$6C` (byte two back); `STA [$7C]`; destination `$4000` continues at `$6000` |
| `C2:255E` | `Gfx_UnpackToVram` | the same loop writing alternately to `$2118` and `$2119` |
| `C2:25D7` | `Gfx_UnpackToVramHigh` | the same loop writing `$2119` only |
| `C2:2476` | `Gfx_LoadPackedSet` | indexes the lists at `D0:BAC0`, `D0:BADF`, `D0:BB0C` (stream addresses in bank `DB`), calls `C2:24F1` with size `$400`; caller `C2:3422` |
| `D0:BC52` | `Gfx_PackedTable` | 45 x 8 bytes: bank word, source, VRAM address, size; read by set-up opcodes `$09-$12`, `$1D`, `$1E` |
| `D0:BB0C` | `Gfx_PackedSetAddresses` | 12 words `DE3F, E0A0, ...` = starts of consecutive streams of `$400` unpacked bytes in bank `DB` |

### Object tiles and frames

| Address | Proposed name | Evidence |
|---|---|---|
| `C1:DFD3` | `Object_LoadTypeRecord` | copies the 16-byte record `D0:0000 + type * 16` to record fields `+$70..+$7F`; derives tile base `+$80` (low 10 bits x 64) and bank `+$82` (`$D5` + bits 10-12) |
| `C0:DDE3` | (contains the frame bank choice) | at `C0:DE83`: frame table bank = `$D2` when the type is `$80` or more, else `$D3`, stored in `+$33` |
| `C0:F645` | `Sprite_ParseFrame` | reads the flags byte of a frame record, expands tile words until 4 x pieces tiles are listed (bit 15 = run, bit 14 = consecutive), then the piece words (`C0:F704-F775`: low byte y and `$80` flag, high byte x and flip), then the boxes selected by flags `$40/$20/$10` |
| `C1:95BC` | `Sprite_StreamTiles` | one of the tile streaming variants entered through the word table at `C1:954E`: DMA of `$20` bytes x 4 per piece to VRAM from the list at `7E:0C00` |
| `C1:954E` | `Sprite_StreamTileHandlers` | word table: `95BC, 99CB`, then at `C1:9552` `9566, 956D, 9574, 95BC, 99CB` |
| `C1:8654` | `Weapon_LoadTiles` | 11-bit index from the 64-byte record at `D0:2AA0`, x 24, source bank `D4` |
| `C1:C599`, `C1:C5D1`, `C1:C731`, `C1:C8A9` | `Weapon_ExpandTiles...` | expand row-interleaved 3bpp tiles from bank `D4` to 4bpp at `7E:2000` (plain, and three transformed variants; the transformations were not told apart) |
| `C0:EA41` | (object set-up helper) | at `C0:EA5C` reads the 12-byte record `D0:1000 + type * 12`, at `C0:EAB2` the 4-byte record `D4:C000 + type * 4` |

### Map and world loaders (bank `C1`, file `engine/engine_c1f413.s`)

| Address | Proposed name | Evidence |
|---|---|---|
| `C1:F413` | `Map_LoadTilesetGraphics` | list pointer from `CC:E27E + tileset * 2`, loops over 3-byte runs calling `C1:F456` |
| `C1:F456` | `Map_LoadTileRun` | run type in bits 13-15 selects the base from `CC:E270` and the expansion: 2bpp (16 bytes), 3bpp (24 bytes), 4bpp copy from `DC:0000 + index * 32` |
| `C1:F5CE` | `Map_LoadAnimatedTiles` | `C8:0400[tileset]` -> 8-byte entry at `C8:0441`; each byte selects a `$200` page of bank `DC`, `$80` bytes to VRAM `$3600 + n * $40` |
| `C1:F62D` | `Map_LoadPalette` | `(index & $7F) * $D2 + CC:8000` (lowest index with data: 24), 7 rows of 15 colours to `7E:0622...`; `C6:75B0` 30 bytes to `7E:0602` when `$E8.0`; `D2:7E00` 4 bytes to `7E:0604` |
| `C1:F69B` | `Map_LoadExtraTiles` | `C6:6C00`, `$800` bytes to VRAM `$4900` when `$E8.0` |
| `C1:F702` | `Map_LoadD1Tiles` (position name; purpose not traced) | `D1:F5B0`, `$50` bytes expanded to VRAM `$6000` |
| `C1:F767` | `Map_LoadD2Tiles` (position name; purpose not traced) | `D2:7F00`, `$300` bytes to VRAM `$4000`; `D2:7E70`, 8 x 16 bytes to `7F:FF10` |
| `C1:F83C` | `World_ExpandMode7Tiles` | `C6:0000`: two pixels per byte, each OR-ed with the tile's high nibble from `C6:7D80`, to VRAM high bytes (Mode 7 characters) |
| `C1:F8A7` | `World_LoadSpriteTiles` | DMA described by the table at `C1:F8DE`: `C6:3000`, `$1000` bytes to VRAM `$6000` |
| `C1:F8E9` | `World_LoadPalette` | at `C1:F90A`: `C6:7E00` to the palette buffer |
| `C1:F96A` | `World_LoadTiles` | `C6:2000`, `$1000` bytes to VRAM `$4000` |
| `C0:9A60` | `World_UnpackMapChunk` (source of a RAM routine) | 49 bytes copied to `7E:0B00` and run there: pointer word from `C6:8000`, bank bit from `C6:7FC0`, 512 bytes out through `$2180`; byte `< $C0` literal, else repeat next byte `(b & $3F) + 1` times |

### Menus (module `ui_1`, bank `C0`; module `module_c_2`, bank `D0`)

| Address | Proposed name | Evidence |
|---|---|---|
| `C0:04E2` | `Ui_LoadWindowTiles` | expands 2bpp tiles from `D2:D080` to 4bpp |
| `C0:1539` | (contains mask use) | at `C0:1548` reads `D2:D480` as masks |
| `C0:1664` | `Ui_DrawGlyph` | at `C0:16A4`: glyph row bytes from `D2:DC00 + (code - $80) * 12` |
| `C0:21BE` | `Ui_LoadCursorTiles` (purpose of the tiles not confirmed) | copies 448 bytes from `D2:D880` |
| `C0:2010` | `Ui_LoadPalette` | reads `D2:DBC0` and `D2:DA30` |
| `D0:CA10` | `Menu_LoadIconFromD4` | **not traced yet** (see seeds): 8 x 3 bytes from `D4:0000,X` to `$18C0`, then `JSR $CAD6` and a copy to `7E:0000,X` |
| `D0:CA6E` | `Menu_LoadIcon` | `icon * 96 + D2:8400`, four 24-byte tiles through `D0:CA8B` |
| `D0:CA8B` | `Menu_ExpandIconTile` | row-interleaved 3bpp to 4bpp |

### Scene module (`module_h`, bank `C6`)

| Address | Proposed name | Evidence |
|---|---|---|
| `C6:438F` | (scene loader) | sets up the scene whose data follows at `C6:4A00-6BFF`; only the tables were identified |
| `C0:A841` | (gradient writer) | reads the 192-byte table at `C6:4780` |
| `C6:46EA` | `sineTable` candidate | signed sine-shaped bytes |

### Title picture decoder (decompressed boot program, addresses in bank `7E`)

The boot program is the LZ blob `C7:7C00` run at `7E:8000` (`docs/handoff/boot.md`). All of
these use the stack-frame prologue (`PHD / PHP / REP #$30 / TSC / ... / TCD`).

| Address | Proposed name | Evidence |
|---|---|---|
| `968D` | `TitlePic_Task` | builds the tree from `D2:E536`, opens the bit stream at `+3 * (N + 1)`, reads the palette (`83AD`), builds the colour table (`8621`), decodes the picture (`A009`) |
| `A090` | `TitlePic_BuildTree` | N = header byte 1; node k links from 2 stream bytes, 4 bytes per node, leaves `$3FC` after the root; returns the header word |
| `A12E` | `TitlePic_OpenStream` | stores pointer, bank, empty bit buffer in the 8-byte reader record |
| `A14E` | `TitlePic_ReadSymbol` | refills 16 bits (`LDA [$01] / XBA`), walks the tree one bit at a time until a leaf |
| `A1A7` | `TitlePic_ReadValue` | symbol with bit 7 = run of zeros (counted down in record byte 7), else sign-extended 7-bit value |
| `837E` | `TitlePic_ReadPaletteComponent` | A values, each a delta to the last, stored with stride 4 |
| `83AD` | `TitlePic_ReadPalette` | three calls of `837E` with `$E8` (232) values at offsets 0, 1, 2 |
| `83E2` | `TitlePic_ColourIndex` | `(c0 & $1E) >> 1 | (c1 & $1E) << 3 | (c2 & $1E) << 7` |
| `8411` | `TitlePic_ColourWord` | `(c0 & $1F) | (c1 & $1F) << 5 | (c2 & $1F) << 10` |
| `8444`, `84EB`, `8577`, `8621` | `TitlePic_BuildColourTable...` | fill the table at `7F:8000` with palette indices: cells reached from a palette colour by the offsets listed at `7E:59E0` are set if still empty (nearest colour by growing regions) |
| `87C9` | `TitlePic_MapPixel` | `83E2`, then `LDA $7F8000,X` |
| `991C` | `TitlePic_LoadQuantTable` | copies 64 bytes `7E:5FCA` -> `00:1D00`, zero terminator at `$1D40` |
| `995C` | `TitlePic_ReadBlock` | 64 calls of `A1A7` stored in zig-zag order (unrolled); first value added to the predictor in A |
| `9AA4` | `TitlePic_Dequantize` | `$211B` = table byte, `$211C` = value, result from `$2134/$2135` |
| `9AD4` | `TitlePic_InverseTransform` | two unrolled passes of sums and differences (Walsh-Hadamard), second with `+4 >> 3` |
| `9D0E` | `TitlePic_DecodeBlock` | `995C`, `9AA4`, `9AD4`; returns the predictor in X |
| `9D1E` | `TitlePic_BlockToTile` | maps 64 pixels with `87C9`, converts to 8 bitplanes, queues the tile (`BF2A`) |
| `9DB6` | `TitlePic_DecodeMacroblock` | six `9D0E` calls with D = `$1600..$1B00`, predictors `$0110`, `$0112`, `$0114` |
| `9DF5` | `TitlePic_ConvertColour` | colour blocks `$1A00/$1B00` -> three offsets per pixel at `$1C00` |
| `9E3D` | `TitlePic_ConvertBlock` | luminance / 4 + offsets, range fitting, halving; in place, 4 bytes per pixel |
| `9F74` | `TitlePic_ConvertMacroblock` | `9DF5`, then `9E3D` for `$1600/$1C00`, `$1700/$1C80`, `$1800/$1C90`, `$1900/$1C10` |
| `A009` | `TitlePic_Decode` | 12 rows x 16 macroblocks: `9DB6`, `9F74` |

## 2. RAM

### Object record (`7E:E000 + $200 * slot`; fields seen through the graphics code)

| Field | Size | Meaning | Evidence |
|---|---|---|---|
| `+$2A` | 2 | frame-index list (bank `D1`) | from type record `+$B/+$D` |
| `+$33` | 1 | bank of the frame pointer table (`$D2`/`$D3`) | `C0:DE83` |
| `+$6E` | 2 | pointer to the object's entries in the tile stream list | `C1:95BC` family |
| `+$70..+$7F` | 16 | copy of the type record `D0:0000 + type * 16` | `C1:DFD3` |
| `+$72` | 2 | frame pointer table of the type | type record `+2` |
| `+$75` | 2 | animation table of the type (bank `D1`) | type record `+5` |
| `+$80` | 2 | address of the type's first tile | `C1:DFD3` |
| `+$82` | 1 | bank of the type's tiles (`$D5`-`$DC`) | `C1:DFD3` |
| `+$83` | 1 | number of pieces of the current frame | `C0:F645` |
| `+$88` | 1 | flip flags of the current frame | `C0:F645` (use not followed further) |
| `+$90...` | 4 per piece | pieces of the current frame as prepared for OAM | `C0:F645` |

The `vm` hand-off documents the AI fields of the same record; `+$10`/`+$30` (animation
number) and `+$16` (script position) were only seen being read here.

### Other

| Address | Size | Name | Meaning |
|---|---|---|---|
| `7E:0C00` | list | `tileStreamList` | per-frame list of tile transfers built for `C1:95BC` (source address/bank, VRAM position) |
| `7E:0602`, `7E:0622` | - | `paletteBuffer` (parts) | colour buffer filled by `C1:F62D` |
| `7E:2000` | - | `weaponTileBuffer` | 4bpp output of the weapon tile expanders |
| `7E:0B00` | 49 | `ramRoutine` | RAM copy of `C0:9A60` |
| `7F:6000` | - | `lzBuffer` | LZ output that the second-stage unpackers read |
| `7F:FF10` | 128 | - | 8 x 16 bytes from `D2:7E70` (`C1:F767`) |

Direct-page variables of the bank `C2` unpackers (the set-up interpreter runs with D =
`$0200`, see the `vm` hand-off, so these are `$0268...`):

| DP | Size | Meaning |
|---|---|---|
| `$68` | 2 | size in bytes on entry, then groups left |
| `$6A` | 1 (+1) | last output byte |
| `$6C` | 1 (+1) | output byte before that |
| `$6E` | 2 | mask being shifted (in the high byte after `XBA`) |
| `$79` | 3 | source pointer |
| `$7C` | 3 | destination pointer (RAM variant) |

Title picture decoder (bank `00`/`7F` while the title program runs): `$0110/$0112/$0114`
predictors of the three components, `$0116` reader record address (`$0080`, in bank `7F`:
`+0` pointer, `+2` bank, `+4` bit buffer, `+6` bits left, `+7` run state), `$1600-$19FF`
luminance blocks, `$1A00/$1B00` colour blocks, `$1C00` colour offsets, `$1D00` quantisation
table, `7F:8000` nearest-colour table.

## 3. Tracer seeds

| Address | Kind | Entry state | Evidence |
|---|---|---|---|
| `D0:CA10` | code, far entry | any (starts `PHP / PHB / PHD / JSL $C064A4 / REP #$30 / SEP #$20`) | currently `.incbin`; reads `D4:0000,X`; sibling of `D0:CA6E` |
| `C1:954E` | word table | targets run M = 16, X = 8 (as `C1:95BC` is traced now) | 2 words, then 5 words at `C1:9552` (already typed as `.addr`) |
| `C2:2476` | code | M = 16, X = 16 | traced as tier 2 (heuristic); confirmed: caller `C2:3422`, calls `C2:24F1` |
| `C0:9A60` | code that runs at `7E:0B00` | M = 8, X = 16 | 49 bytes, already traced in place; operands that name its own address must be read as `$0B00 + offset` |

## 4. Data identified but not finished

See the table "Not identified" in `docs/formats/graphics.md` for the complete list with
sizes. The ones worth a codec next:

- **`D1:0000-FFFF` animation tables** (type record `+5`, `+$B`, `+$D`): the frame-index
  lists and animation scripts that select the frame records of `D2`/`D3`. Not decoded.
  Without them the frame text has no animation names, only labels by address.
- **`CA:B57A-BDFF`, `CA:BE58-FF6F`**: lists of 4-byte sprite pieces (x, y, tile,
  attributes) with a 16-bit count, some followed by 8 more bytes. No reader found: no
  static reference into the range, and no coverage run reaches it. `CA:BE00-BE57` in the
  middle is the set-up palette-list table (`vm`). Probably used by the large objects that
  the packed graphics belong to.
- **`D4:3000-FDB6`**: word pointer table (3,529 entries, default `$FDAD`) and
  variable-length records; `D4:C000` is also read as 4-byte records per object type.
- **`D3:6680-E9FF`**: word table and records from `D3:701A`.
- **`D2:7D0C-7DFF`**: frame records no pointer of the `D2` table reaches.
- **`D2:7E00-83FF`**: colour tables and `$300` bytes of tiles (`C1:F767`).
- **`D2:C600-D07F`**, **`D2:DFE4-E535`**, **`D2:FE00-FFFF`**: after the icons and around
  the title picture; the latter two look like 12-pixel-wide glyphs.
- **`CC:E270-EADA`**: tileset graphics bases and run lists - format fully known
  (`docs/formats/graphics.md`, "Map tileset graphics"); left for the map codec because it is
  per-tileset structure.
- **`C6:8000-C7:423D`** (+ pointer words, bank bits at `C6:7FC0`): world tile map chunks,
  byte-run packed; format known (same section); left for the map codec.
- **Sprite and map palettes in the PNGs**: sheets are written with a grey ramp. Attaching
  the game's colours needs the palette lists of the set-up scripts (`vm`) for objects and
  the map headers (`maps`) for tilesets.
- **Title picture brightness**: the decoded values match the stream's palette, but the
  screen shows the picture brighter; the stage after the palette upload was not traced.

## 5. Notes for other agents

- **`lz`**: `tools/formats/lz/cli.py build` compresses `assets/lz/lz_XXXXXX.bin`. For the
  20 blobs that hold graphics the edited content is produced by the graphics codec as
  `<build>/assets/gfx/packed/lz_XXXXXX.bin` (same bytes as `assets/lz/lz_XXXXXX.bin` while
  nothing is edited). For an edited picture to reach the ROM the LZ build has to prefer
  that file when it exists. Nothing breaks without the change: the ROM still matches.
- **`maps`**: this codec claims the map palettes `CC:93B0-E270` (palette n is at `CC:8000 + n * $D2`,
  the first one that exists is 24, right after your `MapPieces_Data_CC`) and the tile pools in
  `DC:7E60-DF:FFFF`, and the two Mode 7 tile maps `DA:1000-37F8`, `DA:37F8-652B` (as
  mask-and-history streams, unpacked form kept as `.bin`). It does not claim
  `CC:E270-EADA` or `C6:7FC0-C7:423D`.
- **`vm`**: `Ai_TypeTable` (`D0:0000`) fields `+0`, `+2`, `+5`, `+$B`, `+$D` are the
  graphics fields described in `docs/formats/graphics.md`, "Object graphics".
- **`core`**: all 182 manifest lines are accepted by `tools/build.py --strict-assets`;
  `lint.py` reports no problem with them.
