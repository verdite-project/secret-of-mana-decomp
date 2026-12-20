# Window and menu screen tables (bank `C7`)

Own analysis of the window engine (`menu`, bank `C0`) and the menu screens (`menu`, bank `C7`).
Codec: the misc codec, part `tools/formats/misc/menus.py`, asset `assets/misc/menus_v2.txt`
(data5). Two ranges: `C7:7129-7312` (490 bytes) and `C7:74EA-784B` (866 bytes). The text
tables in between (`C7:7313-74E9` `menu_labels`, `C7:784C-7BB6` `status_text`) belong to the
event codec ([text.md](text.md)).

## Window tables `C7:7129-7312`

All are read with DB = `$C7` or with long addressing.

| Address | Size | Index | Contents | Readers |
|---|---|---|---|---|
| `C7:7129` | 12 | - | two rows of three words shaped like the geometry tables; no reader, no coverage read | - |
| `C7:7135` | 3 x 2 | `windowKind` * 2 | top row, left column of the open window | `Window_LoadGeometry` `C0:0D8B` (returned in B / A) |
| `C7:713B` | 3 x 2 | same | the same for the closed position (code `[close]`) | `Window_LoadGeometry` |
| `C7:7141` | 3 x 2 | same | `windowOriginRow`, `windowOriginColumn` | `Window_LoadGeometry` |
| `C7:7147` | 3 x 2 | same | `windowHeight`, `windowWidth` (also `loopRows` / `loopColumns`) | `Window_LoadGeometry` |
| `C7:714D` | 3 x 2 | same | `windowTextRows`, `windowTextColumns` | `Window_LoadGeometry` |
| `C7:7153` | 3 words | same | `dialogueTilemapSize` (`$0500` forced for kind 2, the gold window) | `Window_LoadGeometry` |
| `C7:7159` | 8 | `windowStyle` | colour set (x 6 bytes into `D2:DB80`) for palette entries 5-7 and 9-11 | `Window_LoadColours` `C0:0968`, `SpriteWindow_LoadColours`, `WindowEdit_LoadPreviewColours` `C7:60D7` |
| `C7:7161` | 8 | `windowStyle` | colour set for entries 1-3; its second colour also goes to `windowColours` | the same, `Window_InitColourTable` `C0:0E8D` |
| `C7:7169` | 8 x 30 | `windowStyle` * 30 | 15 (tile, attribute) pairs: the left half of the top edge. The right half is the same backwards with attribute `^ $40`, the bottom edge with `^ $80` / `^ $C0` | `Window_OpenDrawEdges` `C0:0B4F`, `SpriteWindow_DrawBorderTiles` `C0:0478`, `WindowEdit_DrawPreview` `C7:6170` |
| `C7:7259` | 8 x 8 | `windowStyle` * 8 + `uiTemp` | 4 (tile, attribute) pairs for the side columns | `Window_OpenGrowHeight` `C0:0C2A`, `WindowEdit_DrawPreview` |
| `C7:7299` | 61 x 2 | (byte - `$60`) or (byte - `$C3`) | letter pairs of the line builder | `Text_BuildLine` `C0:1719` ([text.md](text.md#pairs)) |

Text form: `.byte` / `.word` rows under a label per table; the pair table is one `.text "xy"`
per entry (dialogue character set).

## Menu layouts `C7:74EA-784B`

`Menu_DrawScreen` (`C0:21DB`) draws a screen from the layout record of `menuState`:
`menuLayoutPtr = C7:780A + 6 * state` (11 records, `C7:780A-784B`). A record is three words,
addresses in bank `C7`:

| Word | Contents | Reader |
|---|---|---|
| `+0` | label text: a text stream in the dialogue encoding (`menu_labels` of the event codec; layouts 7 and 10 point at a `$00` byte, the first tile list) | `Menu_DrawLabelText` `C0:2227` |
| `+2` | widget list | `Menu_DrawLayoutWidgets` `C0:2443` |
| `+4` | tile list | `Menu_DrawLayoutTiles` `C0:23CF` |

Positions are byte offsets into `menuTilemap` (32 x 32 tilemap words, so offset = row * 64 +
column * 2); the text writes them as `row, column`.

**Tile list** (`C7:74EA-7565`, 9 lists): first 1x2 tiles, 3 bytes each (tile, position word),
ended by `$00`; then runs, 4 bytes each (count, first tile, position word), ended by `$00`. A
1x2 tile puts tile T at the position and T+2 one row below, both with attribute `$20`; a run
does that `count` times, one column apart, with T increasing by 4. Text: `.tile T, R, C`,
`.end`, `.run N, T, R, C`, `.end`.

**Widget list** (`C7:7566-76AE`, 10 lists): records until `$00`. Byte 0: bits 0-4 = handler
1-9 of `Menu_WidgetHandlers` (`C0:2A68`), bit 6 = record the frame in `menuFrameList`, bit 7 =
frame without interior. Then the position word, then:

| Kind | Handler | Extra bytes | Draws |
|---|---|---|---|
| 1 | `Menu_WidgetFrame` `C0:248F` | height, width | a window frame |
| 2 | `Menu_WidgetBlockWithAttr` `C0:2626` | attribute | tile block `C7:77C7` with the attribute or'ed in |
| 3 | `Menu_WidgetControllerBlock` `C0:2642` | - | tile block `C7:7703`, or `C7:7765` when the controller of `menuCharacter` has a mode set |
| 4 | `Menu_WidgetBlock4x4` `C0:266D` | - | tile block `C7:76AF` |
| 5 | `Menu_WidgetMagicLevelsBlock` `C0:267B` | - | tile block `C7:76E3` |
| 6 | `Menu_WidgetWeaponLevelsBlock` `C0:2689` | - | tile block `C7:76D1` |
| 7 | `Menu_WidgetOptionPicture` `C0:2697` | - | tile block `C7:76F5` (also drawn alone from the record at `C7:75D2`) |
| 8 | `Menu_WidgetSliderTrack` `C0:26A5` | - | tile block `C7:77D1` |
| 9 | `Menu_WidgetCheckerGrid` `C0:26B3` | - | a 4 x 4 grid of 4 x 4-tile cells (tile `$26`), alternating attributes |

Text: `.widget K, R, C[, H, W | , ATTR]`, then `.end`.

**Tile blocks** (`C7:76AF-77E4`, 8 blocks): width, height, then width * height tilemap words
row by row (`Menu_DrawTileBlock` `C0:272B`, attribute `uiTemp4` or'ed into the high byte).
Text: `.byte W, H` and one `.word` row per tile row.

**`C7:77E5`**: 4 rows of 4 tilemap words copied by `Menu_CopyTileStrip` (`C0:205A`).
**`C7:7805`**: the 5-character word for an empty save slot, no terminator
(`FileMenu_PutSlotName` `C7:5AAB`); text `.text "....."`.

The lists and blocks are labelled with names (codecnames, `tools/formats/misc/itemnames.py`):
a list by the layout record that names it first (`menuState`, `MENU_STATE_*`):
`Menu_<State>Tiles` / `Menu_<State>Widgets` (`Menu_SaveWidgets`, `Menu_ControllerTiles`; the
first list of each run keeps the range label `Menu_TileLists` / `Menu_WidgetLists`), a tile block
by the widget handler that loads it (`Menu_WeaponLevelsBlock`, `Menu_MagicLevelsBlock`,
`Menu_OptionPictureBlock`, `Menu_ControllerBlock` / `Menu_ControllerModeBlock`, `Menu_AttrBlock`,
`Menu_SliderTrackBlock`).

Lists, blocks and records are written under labels and the record words refer to the labels
(`p` kind), so lists can grow or shrink as long as the range keeps its size (the misc codec
rejects data that runs past a range). The code still loads several of these addresses as
immediates (`ldy #$7703`, `ldy #$75D2`, `adc #$780A`, the `ldy #.loword(Menu_TileBlocks)` family);
those must become label expressions in the `menu` / `menu` operand files before the tables can
move.

## Edit tests (data5)

On the extracted text, assembled with `parts.assemble`: one `.tile` moved down a row -> the
position word `C7:7507` changes (`$00E2` -> `$0122`); a frame height `8 -> 9` -> one byte
(`C7:757B`); one pair entry changed -> one byte (`C7:7299`); one tile word of a block -> one
byte; a `.run` added to list `7506` and one removed from list `7538` -> the lists between move
by 4 and the two record words that name them change (`C7:7826` `$7538 -> $753C`, `C7:7832`
`$7522 -> $7526`).
