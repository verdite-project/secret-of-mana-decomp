# Module `text`

The dialogue window engine. It opens and closes the dialogue windows with their animations,
reads the text stream of an event script, runs the text control codes, builds each line from
font glyphs and uploads it to VRAM, and handles choices and the gold window. In BG mode 7 (world
map scenes) it draws the window with sprites instead. The text encoding itself is described in
[text.md](../formats/text.md); the event scripts that feed the engine in
[event-script.md](../formats/event-script.md).

## Files

| File | Range | What it holds |
|---|---|---|
| `src/text/dialogue.s` | `C0:00A5-C0:0261` | `Dialogue_Update` (one frame of the engine), control codes that open windows, file-select entry |
| `src/text/sprite_window.s` | `C0:0261-C0:06EA` | windows drawn with sprites: open, edges, interior tiles |
| `src/text/window_anim.s` | `C0:06EA-C0:0E2A` | window open and close animations (collapse, bars, clearing), `Window_LoadGeometry` |
| `src/text/dialogue_state.s` | `C0:0E2A-C0:113F` | `Ui_Init`, engine reset, text stream save and restore, close and print codes, the step tables |
| `src/text/print.s` | `C0:113F-C0:151A` | building lines, drawing glyphs, line and page ends, character placement |
| `src/text/glyphs.s` | `C0:151A-C0:1A46` | glyph blending, `Text_BuildLine`, name and number control codes, gold strings |
| `src/text/choice.s` | `C0:1A46-C0:1BF7` | choice cursor, UI sounds, window tiles |
| `src/text/upload.s` | `C0:1BF7-C0:1D97` | dialogue VRAM and tilemap uploads |

## Entry points

Reached through the bank C0 stubs of `system` ([system.md](system.md#the-far-call-tables)):

- `Ui_Init` (`C0:0000`): clears the UI RAM and sets the default window colours and patterns.
- `Dialogue_Update` (`Stub_Dialogue_Update`, every frame): reads the text stream at
  `textStreamPtr`, runs control codes `$50-$5F` through `Dialogue_CodeHandlers` and prints text
  through the 11-step `Print_Steps` sequence. The line builder `Text_BuildLine` handles codes
  `$53-$5C` through `Text_CodeHandlers`.
- `Dialogue_UploadVram` (`Stub_Dialogue_UploadVram`, from the vblank code `Field_NmiDialogueWindow`): the DMA
  of glyph rows and tilemap.
- `Dialogue_UpdateSingleLine` (`C0:0092`): the one-line window used by the battle messages
  (`combat`), the shop messages and the ring-menu text.
- `Dialogue_ResetState`, `Dialogue_Reset`, `Dialogue_BindWindowObjectFar` (`C0:0095-009F`).

## Windows

Animated open (`Window_OpenSteps`, 6 steps), close (`Window_CloseSteps`, 5) and clear
(`Window_ClearSteps`, 3) of the window tilemap at `windowTilemap` (`7E:9C00`, VRAM `$5820`). The
border tiles come from `Gfx_SpriteWindowTiles` (`D2:D080`, 8 tiles per style), the background
patterns from `D2:D480` (8 patterns; the label `Gfx_TextBlendMasks` names its other use, the
masks of `Text_BlendTilePair`), the colours from `Pal_WindowColourSets` (`D2:DB80`), and the
geometry from the tables at `Window_OpenPosition` (`C7:7135`, one row per `windowKind`).
`windowKind`: 0 three-line dialogue window, 1 one-line window (BG mode 7 and battle), 2 gold
window (`[open_gold]` / `[gold]` / `[close_gold]`). In BG mode 7 (`dialogueBgMode` = 7) the window
is made of sprites (`SpriteWindow_*`, object record `windowObjectPtr`). The font is
`Gfx_DialogueFont` (`D2:DC00`).

## RAM

- Page `$1D` (bank 0): `dialogueFlags`, `textStreamPtr`, `dialogueRequests` (upload requests,
  set by `Dialogue_RequestUpload`), `dialogueBgMode`, upload addresses and sizes.
- `7E:A156-A25B`: steps of the open, print, close, clear and choice sequences, window geometry,
  text cursor, the line buffer `textLineBuffer`, choices, gold string, the menu state of module
  `menu` (`menuState`, `menuFlags`, `menuCursor`, ...), window styles (`windowStyle`,
  `windowPatterns`, `windowColours`).
- Buffers: `7E:9000` glyph rows (dialogue) / BG2 tilemap (menus), `7E:9400` `uiTileStaging`,
  `7E:9C00` window tilemap (dialogue) / OAM copy (menus). The two uses are told apart with
  `scope=dialogue` / `scope=menu` in `ram.txt` and `context.txt`.

## Data and formats

- Text encoding and control codes: [text.md](../formats/text.md).
- Font, window tiles and colours: `gfx` codec ([graphics.md](../formats/graphics.md)).

## Not understood

- The cells once listed here are now described in `ram.txt` (`dialogueSingleLine`,
  `dialogueRequestLog`, `swTileFlags`, `windowOpenUnused`, `swRowFlags`, `textLineUnused`,
  `textLineFullEnds`); `windowOpenUnused` and `textLineUnused` are written but never read.
- Event flag `$F8` (`7E:CFF8`) makes the window open and close without animation and with a blank
  background (pattern 4); which scenes set it was not checked.
- `windowKind` 3 is tested by `SpriteWindow_ClearTileBuffer`, but the C7 window tables read by
  `Window_LoadGeometry` have rows for kinds 0-2 only, and no code found stores 3.
- `Ui_Init` clears 256 bytes from `$1D00+X` at `C0:0E40` (X = the caller's) because `LDA #$30` is
  overwritten by `LDA #$00` (a bug of the original).
