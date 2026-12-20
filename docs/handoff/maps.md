# Hand-off from the `maps` agent

What the map work learned about code, RAM and data, for the naming passes and for the
graphics work. Formats are in `docs/formats/maps.md`; this file is names and loose ends.
Nothing here has been entered in `db/` (not my files). Addresses of routines in
`C0:8000-FFFF`, `C1:8000-FFFF` and `C2:A000-D410` are given in the ROM bank; they run in
the mirror banks `$00-$02`.

Confidence: **A** = read instruction by instruction and, where a codec depends on it,
proven by running it (`cli.py selftest`); **B** = read, behaviour clear from the code shown
in the evidence; **C** = skimmed, name is a suggestion.

## Routines

### Map load

| Address | Proposed name | Evidence | |
|---|---|---|---|
| `C0:BC01` | `Map_RequestLoad` | `jsr C0:8B09`, then `$FF = $81`; called at the end of the `$D00` trigger path of `C1:E77B` | C |
| `C0:BC0B` | `Map_Load` | calls, in order, `C0:BC85`, `C0:C481`, `C0:C9EA`, `C2:AA5C`, `C1:FD4E`, `C2:A6C5`, `C1:DC8F`, `C0:DCDC`, `C1:E0D7`, `C0:E355`, then sets BG1 scroll and the IRQ position | B |
| `C0:BC85` | `Map_InstallRamVectors` | copies the 8 bytes at `C0:BC93` (two `jml`: `C0:C0A8`, `C0:C1CF`) to `$0100` | B |
| `C0:C45E` | `Map_ReloadTileGraphics` | reads header bytes 0 and 1 of map `$DC` into `$1C` / `$1B` and calls `C1:F403` | B |
| `C0:C481` | `Map_LoadHeader` | block pointer from `C8:7000`, passes each of the 8 header bytes to its handler, stores entity list address / count in `7E:E802` / `7E:E800` | A |
| `C0:C524` | `Map_LoadNpcPalettes` | `$ED` bit 7 = (A == `$FF`); four palette numbers from `C8:2E00 + 4 * (A & $7F)` to `C0:C568` | B |
| `C0:C568` | `Map_CopySpritePalette` | multiplies A by 30, copies 30 bytes from `C8:1000` to `$0700 + Y` and `7E:DF00 + Y` | B |
| `C0:C9EA` | `Map_BuildLayers` | clears `$9C`, `$A0`, `$B9`; `C0:CB90`; `C0:D037`; camera from `$DE` / `$DF` (or `C1:CD17` when `$E8` bit 7); draws 16 rows | B |
| `C0:CAFF` | `Map_RefreshLayers` | saves `$20-$2F`, carry set: `C0:CB90` + `C0:D037`, carry clear: one piece via `C0:CC72`; then `C0:CB43` redraws | B |
| `C0:CB43` | `Map_DrawScreen` | loop of 16: sets `$2E` to 2 (or `$0A` with layer 2), `C0:C7C3`, `C0:C692`, advance one row (`C0:CAC6`) | C |
| `C0:CB90` | `Map_LoadFrames` | walks the 5-byte frames from `C8:[C8:5000 + 2 * map]` to the next pointer, `C0:CBD1` for each | A |
| `C0:CBC2` | `Map_ClearStampTable` | zeroes `7F:FF00-FFFF` | A |
| `C0:CBD1` | `Map_LoadFrame` | layer marker `$FE` / `$FF`, flag range test against `7E:CF00 + n`, destination from x / y, falls into `C0:CC72` | A |
| `C0:CC72` | `Map_DrawPiece` | piece `$00` (10 bits) to `7F:$12`; bank from the three words at `CD:0000`, address from `CD:0004 + 2n`; first piece of a layer sets the layer size | A |
| `C0:CD93` | `Map_DecodePieceTokens` | the token loop of the piece format (literal, repeat, row copy, back copy, counting run, stamp placement) | A |
| `C0:D037` | `Map_NumberTriggerTiles` | scans both layers; a cell whose property word (`7F:B800 + 4 * tile`) is negative is replaced through `C2:B517` / `C2:B55A` | B |
| `C2:B517` | `Map_AddTriggerTile_Layer1` | copies properties to `7F:BB00 + 4k` and the metatile to `7F:C600 + 8k`, writes tile `$C0 + k` back into the layer | B |
| `C2:B55A` | `Map_AddTriggerTile_Layer2` | same with `7F:BF00` and `7F:CE00` | B |
| `C0:D0C2` | `Map_BuildRowTilemap_Layer2` | reads a row of layer 2 cells (`$CA` origin, wrap at `$A0`), metatile words from `7F:C800` to the buffers `7F:D100` (upper) and `7F:D144` (lower) | B |
| `C0:D158` | `Map_BuildColumnTilemap_Layer2` | same along a column | C |
| `C0:C59F` | `Map_UpdateScrollRequests` | compares camera `$A8...` with the drawn position `$88...` in 16-pixel steps and sets the row / column requests `$2E` / `$2F` | C |
| `C0:C692` | `Map_UploadTilemapStrip` | DMA from the `7F:D1xx` / `7F:D200` buffers to VRAM at `$78`, row or column by `VMAIN` | C |
| `C0:C7C3`, `C0:C8EF` | `Map_BuildRequestedRow`, `Map_BuildRequestedColumn` | dispatch on `$2E` / `$2F` to the row / column builders | C |

### Tilesets, graphics lists, display

| Address | Proposed name | Evidence | |
|---|---|---|---|
| `C2:A000` | `Tileset_Load` | `$1C` = header byte 2; picks the property number blocks per layer from bits 6 / 7, `C2:A043` twice, `C2:A069` | A |
| `C2:A043` | `Tileset_ExpandProperties` | 192 x: number from `CB:0400,x`, 4-byte record from `CB:0000` to `($14)` | A |
| `C2:A069` | `Tileset_UnpackMetatiles` | 3-byte pointer from `CB:4000`, bit-code loop, destinations `7F:C000` / `7F:C800` chosen by bits 6 / 7 of `$1C` | A |
| `C2:A15B`, `C2:A17C`, `C2:A19D`, `C2:A227`, `C2:A282` | helpers of `C2:A069` | the delta, attribute and raw-word codes of the bit stream and their bit readers; I did not note which is which | C |
| `C1:F403` | `Map_LoadTileGraphics` | `C1:F5CE`, `C1:F62D`, `C1:F69B`, `C1:F702`, `C1:F413` | B |
| `C1:F413` | `TileGfx_LoadList` | list `CC:[CC:E27E + 2 * ($1C & $3F)]` to the next pointer; 3 bytes per run to `C1:F456` | B |
| `C1:F456` | `TileGfx_LoadRun` | run type in the top 3 bits selects a base from `CC:E270` and a bit depth | B |
| `C1:F5CE` | `TileGfx_LoadAnimatedTiles` | 8 x: page byte from `C8:0441,x` -> `$80` bytes from `DC:8000 + (b & $3F) * $200` to VRAM `$3600 + n * $40`. Note it indexes `C8:0400` with the whole header byte 0, not `& $3F` | B |
| `C1:F62D` | `Map_LoadBgPalettes` | `$1B & $7F` times 210 from `CC:8000`, 7 palettes of 15 colours to `$0622...` | B |
| `C1:B0EC` | `TileAnim_Setup` | header byte 0 bit 7; frame bytes `C8:0441 + 2 * C8:0400[n]` to a list at `7F:8000`; `$90 = $40` | B |
| `C1:B17E` | `TileAnim_SetupSecond` | header byte 0 bit 6; word table `C8:0600` (start / end per set, at most 16 entries), records built at `7F:8200`; `$9A` = count | B |
| `C2:BC7E` | `PaletteAnim_Setup` | header byte 1 bit 7; saves `$0600` / `$0700` to `7E:DE00` / `7E:DF00`; entries `C8:087B[C8:0802[n] .. C8:0803[n])` to `C2:BCD9`; `$9B` = count | B |
| `C2:AA5C` / `C2:AA60` | `Map_ApplyDisplaySettings` | record `C8:0100 + 9 * ($30 & $3F)` to `$20-$28`, PPU registers `MOSAIC`, `TM`, `TS`, `CGADSUB`, clears windows and HDMA | A |
| `C2:AB03` | `Map_SetHeaderByte4` | `$80 = A & $1F`; `$011E` / `$011F` = previous / new byte; on a change of bit 5 stores `$010E` (set) or 0 (cleared) in `$0108` | A |
| `C2:A6C5` / `C2:A6C9` | `Map_ApplyScrollPreset` | clears `$0A80-$0ABF`; record `C8:0000 + 4 * $80`; 2-bit modes to `$0A80`, `$0A90`, `$0AA0`, `$0AB0`; speeds through `C2:A765`, special modes through `C2:A7AD` | B |
| `C1:FD4E` / `C1:FD52` | `Map_SetBgRegisters` | `BGMODE = 9`, `BG1SC = $51`, `BG2SC = $39`, `BG3SC = $58` or `$5C` by `$E8` bit 0, `BG12NBA` | B |

### Triggers and entities

| Address | Proposed name | Evidence | |
|---|---|---|---|
| `C0:B630` | `Trigger_CheckPartyTiles` | for the three party slots: tile under the object (`7E:E04B,x`) >= `$4D` -> word from the map's list at `C8:4000`, low 12 bits to `C1:E76D` | A |
| `C0:BEAA` | `Trigger_SetupForMap` | `$4D = $C0 - ($B8 & 3)`; if `$B8` bit 2, runs the first trigger word | A |
| `C1:E76D` | `Trigger_Run` (far wrapper, sets DB `$7E`) | `jsr C1:E77B` | A |
| `C1:E77B` | `Trigger_Dispatch` | `< $800` event script (pointer tables `EventScripts_Low` / `_High`), `< $C00` door record `C8:3000`, `< $D00` `C6:7A80`, `< $D80` `C6:7C80` | A |
| `C0:B9C5` | `Door_StartTransition` | switches on `$E0 & $1F`: 0 -> immediate (`C0:8B16`), `$1E`, 1-4 walk | C |
| `C0:DCDC` | `Entity_LoadList` | count `7E:E800` -> `$BC` (hangs if over 48), `C0:DD55`, `C0:DD8B` | B |
| `C0:DD55` | `Entity_CopyRecords` | 8 bytes per entity through `[$0D]` to `7E:C808 + 16 * i`; `+7` = flag bits from bytes 2 / 3; `+0 = 1` | B |
| `C0:DD8B` | `Entity_SpawnInitial` | object slots from `$0600` in steps of `$0200`: 9, or 3 when `$ED` bit 7 | B |
| `C0:DDBE` | `Entity_FindSpawnable` | walks the table from Y, skipping state 0 / negative, `C0:DDE3` for the rest | B |
| `C0:DDE3` | `Entity_TrySpawn` | flag test `C2:C757`, window test `C0:DF85` unless `+7` bit 6; then fills the object | B |
| `C0:DF85` | `Entity_IsInWindow` | `(x - $04) mod $9C < $08` and `(y - $05) mod $9D < $09` (`$06` / `$07` for layer 2 entities) | B |
| `C0:DFD4` | `Entity_SpawnScroll` | per-frame: spawns entities that scrolled into the window, a slice of the table per call (`$BD`) | C |
| `C2:C757` | `Entity_TestFlagRange` | `7E:CF00[byte 0]` between the two nibbles of byte 1 -> carry | A |
| `C1:DFCF` / `C1:DFD3` | `Object_LoadTypeRecord` | 16 bytes `Ai_TypeTable + 16 * type` to object `+$70` | B |
| `C1:CD17` | `Camera_RestoreSaved` | `7E:CD00-CD06` to `$A8`, `$AA`, `$AC`, `$AE` and the 16-pixel copies | B |
| `C1:CBCB`, `C1:CBCF` | `Camera_SavePositions` (second entry also copies `7E:CD00-CDFF` to `7E:CE00`) | computes values from the lead object's position minus (`$80`, `$70`) | C |

### World map

| Address | Proposed name | Evidence | |
|---|---|---|---|
| `C0:99F3` | `WorldMap_UnpackRow` | A = row (9 bits); `WMADD = 7F:(row << 9) & $FE00`; pointer `C6:8000 + 2 * row`, bank bit from `C6:7FC0`; `D = $0B00`, patches the two operands, `jsr $0B00` | A |
| `C0:9A60` | `WorldMap_RowUnpacker` (runs at `$0B00`) | byte `< $C0` literal, else run of the next byte; 512 bytes through `WMDATA` | A |
| `C0:9985` | `WorldMap_InstallUnpacker` | copies 64 bytes from `C0:9A60` to `$0B00` | B |
| `C0:98E4` | `WorldMap_UnpackRequestedRows` | on a request in `$2E`: row = `($FC >> 3) + $3F` (and further cases) to `C0:99F3` | C |

## Tracer seeds and code facts

- `C0:9A60-9A90` is code that executes at `$00:0B00-0B30` (copied by `C0:9985`). Entry state: M = 8-bit, X = 16-bit, `D = $0B00`, DB = `$C6` or `$C7`.
  The operand words at `+1` and `+$17` (the two `lda abs,y`) are overwritten before every
  call, so the `$8400` in the ROM copy is a placeholder.
- `C0:BC93-BC9A` is two `jml` instructions used as data: they are copied to `$0100` and
  `$0104` and reached with `jmp` / `jsl` to RAM. Targets `C0:C0A8` and `C0:C1CF`.
- I found no jump tables in the routines above; the dispatchers (`C1:E77B`, `C0:B9C5`,
  `C2:A0BF`) are compare chains.
- `C0:CC72` is entered with M = 8, X = 8 from `C0:CBD1` (falls through) and from
  `C0:CB3F`; `C2:A069`, `C2:A000` with M = X = 8.
- In `C2:A000` and `C2:A0D5`, `bit $1B` runs with 16-bit A: it tests bits 7 / 6 of `$1C`.

## RAM

Direct page 0 unless noted; the field engine runs with `D = 0` and mostly DB = `$7E` or
`$00`, so the same variables also appear as `$00xx` absolute.

| Address | Size | Proposed name | Meaning (where seen) |
|---|---|---|---|
| `$DC` | 2 | `mapId` | current / target map, 9 bits (`C0:C481`, `C0:CB90`, `C1:E7E6`) |
| `$DE` | 1 | `doorTargetX` | door record byte 1 >> 1 (`C1:E7F0`, `C0:CA10`) |
| `$DF` | 1 | `doorTargetY` | door record byte 2: y << 1 | layer bit (`C0:CA3F`) |
| `$E0` | 1 | `doorMode` | door record byte 3 (`C0:B9C5`, `C1:E081`) |
| `$E8` | 1 | `mapChangeFlags` | bit 7: keep the saved camera (`C0:CA08`); bit 0: `BG3SC` choice; set to 4 by spot triggers; `$83` tested in `C2:AB03` |
| `$FF` | 1 | `mapChangeState` | `$40` door taken (`C1:E7FC`), `$20` walk transition, `$81` load requested |
| `$B8` | 1 | `mapHeaderFlags` | header byte 3 |
| `$B9` | 1 | `layer2Present` | incremented for each layer 2 marker |
| `$9C`, `$9D` | 1+1 | `layer1Width`, `layer1Height` | metatiles; from the first piece of the layer |
| `$A0`, `$A1` | 1+1 | `layer2Width`, `layer2Height` | |
| `$C0`, `$C2` | 2+2 | `layer1PixelWidth`, `layer1PixelHeight` | |
| `$C4`, `$C6` | 2+2 | `layer2PixelWidth`, `layer2PixelHeight` | |
| `$C8`, `$CA` | 2+2 | `layer1Origin`, `layer2Origin` | address in bank `7F` of the layer's first cell |
| `$9E`, `$9F`, `$A2`, `$A3` | 1 each | `layer1OriginX/Y`, `layer2OriginX/Y` | |
| `$A8`, `$AA`, `$AC`, `$AE` | 2 each | `cameraX1`, `cameraY1`, `cameraX2`, `cameraY2` | pixel position per layer |
| `$88`, `$8A`, `$8C`, `$8E` | 2 each | `drawnX1` ... | the camera values rounded down to 16: what the tilemap currently shows |
| `$B0`, `$B2`, `$B4`, `$B6` | 2 each | `scrollX1` ... | BG scroll values (low 4 bits of the camera at load) |
| `$2E`, `$2F` | 1+1 | `rowDrawRequest`, `columnDrawRequest` | which layer strips to build this frame |
| `$4D` | 1 | `firstTriggerTile` | `$C0 -` shared trigger tile count |
| `$30` | 1 | `displaySettingByte` | header byte 5 |
| `$20-$28` | 9 | `displaySetting` | copy of the record (`$20` MOSAIC, `$21` TM, `$22` TS, `$23` CGADSUB, `$27` backdrop). `$20-$2F` double as scratch in `C0:CB90` (`$20-$22` frame pointer, `$24` end) |
| `$80` | 1 | `scrollPreset` | header byte 4 & `$1F`, then the mode byte of the preset |
| `$90` | 1 | `tileAnimFlags` | `$40` when the header enables tile animation |
| `$9A`, `$9B` | 1+1 | `tileAnim2Count`, `paletteAnimCount` | |
| `$94`, `$99` | 1+1 | | header byte 6; set to 8 by header byte 5 bits 6-7 = 1 |
| `$ED` | 1 | `mapEntityMode` | bit 7 = header byte 7 is `$FF` |
| `$BC`, `$BD` | 1+1 | `entityCount`, `entityScanIndex` | |
| `$BF` | 1 | | bit 7 = door landed on layer 2 (`C0:CA42`) |
| `$D0` | 1 | `eventRunning` | (`C1:E785`, `C0:B632`) |
| `$D1-$D3` | 3 | `eventPointer` | set from the script tables in `C1:E7A2` |
| `$D4` | 2 | `triggerObject` | object slot offset that caused the trigger |
| `$FA`, `$FC` | 2+2 | | pixel position from a spot record |
| `$1B`, `$1C`, `$1D-$1F` | | | scratch during `C0:C481`: header byte in `$1C` (byte 1 in `$1B` for `C1:F403`), block pointer |
| `$0100`, `$0104` | 4+4 | | `jml` stubs installed by `C0:BC85` |
| `$0108` | 2 | `entryDoor` | door number kept by `C2:AB03` |
| `$010E` | 2 | `lastDoor` | door number of the last door trigger (`C1:E7D9`) |
| `$0110` | 2 | | word of a spot-2 record |
| `$011E`, `$011F` | 1+1 | `prevHeaderByte4`, `headerByte4` | |
| `$0600`, `$0700` | 256 each | `bgPaletteShadow`, `spritePaletteShadow` | CGRAM shadows; `$0600` word 0 = backdrop |
| `$0A80-$0ABF` | 64 | `layerScrollState` | four 16-byte blocks set up by `C2:A6C9` |
| `$0B00-$0B30` | 49 | | the world map row unpacker |
| `7E:C800 + 16 * i` | 16 x 48 | `entityTable` | `+0` state (1 listed, `$81` spawned), `+2` object offset, `+7` flags (bit 6 spawn off-screen, bit 7 = record byte 3 bit 7), `+8..+F` the record |
| `7E:CD00`, `7E:CE00` | 256 each | | saved camera / position block and its copy (`C1:CBCF`) |
| `7E:CF00` | 256 | `eventFlags` | flag bytes tested by frames and entities |
| `7E:DE00`, `7E:DF00` | 256 each | | copies of the palette shadows for palette animation |
| `7E:E000 + $200 * slot` | | object slots | `+$02/+$04` position, `+$10` facing, `+$3C-$3F` entity record bytes 4-7, `+$44` entity flags, `+$4B` tile under the object (trigger lookup), `+$70..` type record, `+$180` type |
| `7E:E800`, `7E:E802` | 2+3 | `entityListCount`, `entityListPointer` | |
| `7F:0000`, `7F:4000` | 16 K each | `layer1Cells`, `layer2Cells` | 128 cells per row |
| `7F:8000`, `7F:8200` | | | tile animation lists built by `C1:B0EC`, `C1:B17E` |
| `7F:B800`, `7F:BC00` | 1 K each | `layer1TileProperties`, `layer2TileProperties` | 4 bytes per tile number; `$C0+` are the per-map trigger tiles |
| `7F:C000`, `7F:C800` | 2 K each | `layer1Metatiles`, `layer2Metatiles` | 8 bytes per tile number |
| `7F:D100`, `7F:D144`, `7F:D200` | | | tilemap strip buffers for the scroll update |
| `7F:FF00` | 32 | `stampTable` | 8 x (size byte, 24-bit address) while a piece is decoded |
| `7F:FF20` | 224 | `stampPlacements` | 4 bytes each: stamp number | `$80`, pad, address |
| `7F:xx00` (world map) | 512 x 128 | | ring of unpacked world map rows, row `n` at `(n & $7F) << 9` |

## Data ranges identified but not decoded

| Range | What I know |
|---|---|
| `C8:0340-03DE` | 159 bytes, no reader found by me; looks like pairs of bit masks |
| `C8:0400-0440` | 65 bytes: for tile graphics set n, the first entry number in the next table (cumulative) |
| `C8:0441-04B6` | tile animation entries, 2 bytes per entry as read by `C1:B0EC` (`C8:0441 + 2 * index`); byte & `$3F` = `$200`-byte page in bank `DC` from `DC:8000`. Graphics-related |
| `C8:0600-06C1` | second tile animation: word table at `C8:0600` (pointers into this same range, one per tile graphics set + end), then word entries: bits 0-9 a tile number (x16), bits 10-11 and 12-15 two small fields (`C1:B1D0`) |
| `C8:0800-0CFD` | palette animation: `C8:0802 + n` cumulative index per palette set (121 bytes), `C8:087B` entries (`C2:BCD9`: bits 0-2 and 3-4 of the first byte, an optional second byte when bit 7 is set = colour block number x 30), then colour data; the first word `C8:0800` = `$08E4` looks like the address of that data |
| `C8:1000-2DFF` | 256 sprite palettes of 15 colours (30 bytes), copied by `C0:C568`. Graphics |
| `C6:7D40-7D7F` | 64 bytes between the spot-2 table and the nibble table at `C6:7D80`; no reader found |
| `CB:0000-01F7` | the 126 tile property records are rebuilt, but only bit 15 of the first word is understood (trigger tile). The collision and priority bits are read by the movement code, not by the loader |
| `CC:FD80-FFFF` | not map data: referenced from `C7:5E53` (UI); left alone |
| `CC:EADA-EFFF` | `$FF` fill behind the tile graphics lists (inside my range `CC:E270-EFFF`) |
| stale tails | `C8:6FAD-6FFF`, `C8:88F7-89FF` (frames), `CC:08E3-08FF` (tileset stream), `CF:FCFE-FDFF`, `CC:92F1-93AF`, `CC:FBA2-FD7F` (pieces), `C7:423E-4284` (world map row): kept verbatim, nothing refers to them |

Notes for the graphics work:

- `CC:8000 + 210 * n` is only a base: BG palette sets 0-23 would lie inside the piece
  data at `CC:8000-93AF`. Headers use sets 24-118.
- Header byte 0 bit 7 and bit 6 gate the two tile animation set-ups; the frame data they
  point at is in bank `DC` (`DC:8000 + page * $200`).
- The tile graphics run lists (`CC:E300`) are rebuilt by the map codec as
  `assets/maps/tile_graphics.json`; the pools they index are the graphics codec's.
- The Mode 7 world map tile numbers go up to `$BE`; values `$C0+` cannot be stored as
  literals by the row packer.

## Open questions

- Header bits without a traced reader: byte 3 bits 3-7, byte 4 bits 6-7, byte 5 bits 6-7
  (only the value 1 has an effect at load). Public documentation calls them "single-layer
  mode", "special map flag", "magic rope enabled" and "Flammie drum enabled"; I did not
  verify those.
- Entity byte 3 bit 7 (object `+$44` bit 7) and byte 4 bits 0-2 (`C1:DF22` for 0-3).
- The transition numbers in door byte 3 (`C0:B9C5` onward).
- What ids `$C00-$D7F` are for: no map trigger or entity uses them; the event VM can pass
  any id to `C1:E77B`.
