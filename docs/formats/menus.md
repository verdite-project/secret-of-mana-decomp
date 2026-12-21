# Window and menu screen tables (bank `C7`)

Own analysis of the window engine (`menu`, bank `C0`) and the menu screens (`menu`, bank `C7`).
Codec: the misc codec, part `tools/formats/misc/menus.py`, asset `assets/misc/menus_v2.txt`
. Two ranges: `C7:7129-7312` (490 bytes) and `C7:74EA-784B` (866 bytes). The text
tables in between (`C7:7313-74E9` `menu_labels`, `C7:784C-7BB6` `status_text`) belong to the
event codec ([text.md](text.md)).

## Window tables `C7:7129-7312`

All are read with DB = `$C7` or with long addressing.

| Address | Size | Index | Contents | Readers |
|---|---|---|---|---|
| `Window_Tables` | 12 | - | two rows of three words shaped like the geometry tables; no reader, no coverage read | - |
| `Window_OpenPosition` | 3 x 2 | `windowKind` * 2 | top row, left column of the open window | `Window_LoadGeometry` (returned in B / A) |
| `Window_ClosePosition` | 3 x 2 | same | the same for the closed position (code `[close]`) | `Window_LoadGeometry` |
| `Window_Origin` | 3 x 2 | same | `windowOriginRow`, `windowOriginColumn` | `Window_LoadGeometry` |
| `Window_Size` | 3 x 2 | same | `windowHeight`, `windowWidth` (also `loopRows` / `loopColumns`) | `Window_LoadGeometry` |
| `Window_TextSize` | 3 x 2 | same | `windowTextRows`, `windowTextColumns` | `Window_LoadGeometry` |
| `Window_TilemapSize` | 3 words | same | `dialogueTilemapSize` (`$0500` forced for kind 2, the gold window) | `Window_LoadGeometry` |
| `Window_StyleColoursB` | 8 | `windowStyle` | colour set (x 6 bytes into `Pal_WindowColourSets`) for palette entries 5-7 | `Window_LoadColours`, `SpriteWindow_LoadColours`, `WindowEdit_LoadPreviewColours` |
| `Window_StyleColoursA` | 8 | `windowStyle` | colour set for entries 1-3 and 9-11; its second colour also goes to `windowColours` | the same, `Window_InitColourTable` |
| `Window_EdgeTiles` | 8 x 30 | `windowStyle` * 30 | 15 (tile, attribute) pairs: the left half of the top edge. The right half is the same backwards with attribute `^ $40`, the bottom edge with `^ $80` / `^ $C0` | `Window_OpenDrawEdges`, `SpriteWindow_DrawBorderTiles`, `WindowEdit_DrawPreview` |
| `Window_SideTiles` | 8 x 8 | `windowStyle` * 8 + `windowSideTileOffset` | 4 (tile, attribute) pairs for the side columns | `Window_OpenGrowHeight`, `WindowEdit_DrawPreview` |
| `Text_PairTable` | 61 x 2 | (byte - `$60`) or (byte - `$C3`) | letter pairs of the line builder | `Text_BuildLine` ([text.md](text.md#pairs)) |

Text form: `.byte` / `.word` rows under a label per table; the pair table is one `.text "xy"`
per entry (dialogue character set).

## Menu layouts `C7:74EA-784B`

`Menu_DrawScreen` draws a screen from the layout record of `menuState`:
`menuLayoutPtr = Menu_LayoutRecords + 6 * state` (11 records, `C7:780A-784B`). A record is three words,
addresses in bank `C7`:

| Word | Contents | Reader |
|---|---|---|
| `+0` | label text: a text stream in the dialogue encoding (`menu_labels` of the event codec; layouts 7 and 10 point at a `$00` byte, the first tile list) | `Menu_DrawLabelText` |
| `+2` | widget list | `Menu_DrawLayoutWidgets` |
| `+4` | tile list | `Menu_DrawLayoutTiles` |

Positions are byte offsets into `menuTilemap` (32 x 32 tilemap words, so offset = row * 64 +
column * 2); the text writes them as `row, column`.

**Tile list** (`C7:74EA-7565`, 9 lists): first 1x2 tiles, 3 bytes each (tile, position word),
ended by `$00`; then runs, 4 bytes each (count, first tile, position word), ended by `$00`. A
1x2 tile puts tile T at the position and T+2 one row below, both with attribute `$20`; a run
does that `count` times, one column apart, with T increasing by 4. Text: `.tile T, R, C`,
`.end`, `.run N, T, R, C`, `.end`.

**Widget list** (`C7:7566-76AE`, 10 lists): records until `$00`. Byte 0: bits 0-4 = handler
1-9 of `Menu_WidgetHandlers`, bit 6 = record the frame in `menuFrameList`, bit 7 =
frame without interior. Then the position word, then:

| Kind | Handler | Extra bytes | Draws |
|---|---|---|---|
| 1 | `Menu_WidgetFrame` | height, width | a window frame |
| 2 | `Menu_WidgetBlockWithAttr` | attribute | tile block `Menu_AttrBlock` with the attribute or'ed in |
| 3 | `Menu_WidgetControllerBlock` | - | tile block `Menu_ControllerBlock`, or `Menu_ControllerModeBlock` when the controller of `menuCharacter` has a mode set |
| 4 | `Menu_WidgetBlock4x4` | - | tile block `Menu_TileBlocks` (the first block) |
| 5 | `Menu_WidgetMagicLevelsBlock` | - | tile block `Menu_MagicLevelsBlock` |
| 6 | `Menu_WidgetWeaponLevelsBlock` | - | tile block `Menu_WeaponLevelsBlock` |
| 7 | `Menu_WidgetOptionPicture` | - | tile block `Menu_OptionPictureBlock` (also drawn alone from the record at `Menu_ControllerWidgets+1`) |
| 8 | `Menu_WidgetSliderTrack` | - | tile block `Menu_SliderTrackBlock` |
| 9 | `Menu_WidgetCheckerGrid` | - | a 4 x 4 grid of 4 x 4-tile cells (tile `$26`), alternating attributes |

Text: `.widget K, R, C[, H, W | , ATTR]`, then `.end`.

**Tile blocks** (`C7:76AF-77E4`, 8 blocks): width, height, then width * height tilemap words
row by row (`Menu_DrawTileBlock`, attribute `menuBlockAttr` or'ed into the high byte).
Text: `.byte W, H` and one `.word` row per tile row.

**`Menu_FileTileStrip`**: 4 rows of 4 tilemap words copied by `Menu_CopyTileStrip`.
**`Menu_EmptySlotWord`**: the 5-character word for an empty save slot, no terminator
(`FileMenu_PutSlotName`); text `.text "....."`.

The lists and blocks are labelled with names (`tools/formats/misc/itemnames.py`):
a list by the layout record that names it first (`menuState`, `MENU_STATE_*`):
`Menu_<State>Tiles` / `Menu_<State>Widgets` (`Menu_SaveWidgets`, `Menu_ControllerTiles`; the
first tile list carries the range label `Menu_Layouts`, the first widget list is `Menu_WidgetLists`), a tile block
by the widget handler that loads it (`Menu_WeaponLevelsBlock`, `Menu_MagicLevelsBlock`,
`Menu_OptionPictureBlock`, `Menu_ControllerBlock` / `Menu_ControllerModeBlock`, `Menu_AttrBlock`,
`Menu_SliderTrackBlock`).

Lists, blocks and records are written under labels and the record words refer to the labels
(`p` kind), so lists can grow or shrink as long as the range keeps its size (the misc codec
rejects data that runs past a range). The code loads these addresses as label expressions
(`ldy #.loword(Menu_ControllerBlock)`, `ldy #.loword(Menu_ControllerWidgets+1)`,
`adc #.loword(Menu_LayoutRecords)`, ...), so the tables can move.

## Edit tests

On the extracted text, assembled with `parts.assemble`: one `.tile` moved down a row -> the
position word `C7:7507` changes (`$00E2` -> `$0122`); a frame height `8 -> 9` -> one byte
(`C7:757B`); one pair entry changed -> one byte (`C7:7299`); one tile word of a block -> one
byte; a `.run` added to list `7506` and one removed from list `7538` -> the lists between move
by 4 and the two record words that name them change (`C7:7826` `$7538 -> $753C`, `C7:7832`
`$7522 -> $7526`).
