# Module `text`

The dialogue window engine: control codes, text printing and glyphs, window open/close animations, sprite windows, choices.

Files (ranges and contents: `docs/layout.md`):

- `src/text/dialogue.s` (`C0:00A5-C0:0261`): dialogue engine frame, control codes that open windows, file-select entry
- `src/text/sprite_window.s` (`C0:0261-C0:06EA`): windows drawn with sprites: open, edges, interior tiles
- `src/text/window_anim.s` (`C0:06EA-C0:0E2A`): window open/close animations (collapse, bars, clearing)
- `src/text/dialogue_state.s` (`C0:0E2A-C0:113F`): engine init and reset, text stream save/restore, close/print codes
- `src/text/print.s` (`C0:113F-C0:151A`): building lines, drawing glyphs, line and page ends, character placement
- `src/text/glyphs.s` (`C0:151A-C0:1A46`): glyph blending, line building, name and number control codes, gold strings
- `src/text/choice.s` (`C0:1A46-C0:1BF7`): choice cursor, UI sounds, window tiles
- `src/text/upload.s` (`C0:1BF7-C0:1D97`): dialogue VRAM and tilemap uploads

## Menu states and modes

| State | Screen | Evidence |
|---|---|---|
| 0 | file screen | entered by `Title_RunFileSelect`; idle timeout returns to the title |
| 1 | save screen | entered by `Menu_RunSaveScreen`; B goes to state 10 |

## What it does

2. **Dialogue engine**: `Dialogue_Update` (per frame, via `Stub_Dialogue_Update`) reads the
   text stream at `textStreamPtr`, runs control codes `$50-$5F` through
   `Dialogue_CodeHandlers` and prints text through the 11-step `Print_Steps` sequence. The
   line builder `Text_BuildLine` handles codes `$53-$5C` through `Text_CodeHandlers`.
   `Dialogue_UploadVram` (via `Stub_Dialogue_UploadVram`, from the vblank code at
   `C0:C1F0`) does the DMA. Format of the text: `docs/formats/text.md`.
3. **Window drawing**: animated open (`Window_OpenSteps`, 6 steps), close
   (`Window_CloseSteps`, 5) and clear (`Window_ClearSteps`, 3) of the window tilemap at
   `windowTilemap` (7E:9C00, VRAM $5820), tiles from `D2:D080` (8 border tiles per style)
   and `D2:D480` (8 background patterns), colours from `D2:DB80`, geometry from the
   `C7:7135` tables (row per `windowKind`). In BG mode 7 (`dialogueBgMode` = 7) the window
   is made of sprites (`SpriteWindow_*`, object record `windowObjectPtr`).

## State

- Page `$1D` (bank 0): `dialogueFlags`, `textStreamPtr`, `dialogueRequests` (upload
  requests, set by `Dialogue_RequestUpload`), `dialogueBgMode`, upload addresses/sizes.
- `7E:A156-A25B`: steps of the open/print/close/clear/choice sequences, window geometry,
  text cursor, line buffer `textLineBuffer`, choices, gold string, menu state
  (`menuState`, `menuFlags`, `menuCursor`...), window styles (`windowStyle`,
  `windowPatterns`, `windowColours`).
- Buffers: `7E:9000` glyph rows (dialogue) / BG2 tilemap (menus), `7E:9400`
  `uiTileStaging`, `7E:9C00` window tilemap (dialogue) / OAM copy (menus). The two uses
  are told apart with `scope=dialogue` / `scope=menu` in `ram.txt` and `context.txt`.
- `windowKind`: 0 three-line dialogue window, 1 one-line window (BG mode 7 and battle),
  2 gold window (`[open_gold]`/`[gold]`/`[close_gold]`).

## Not understood

- `$1D10` bit 0, `$1D12`, `7E:A16D/A16E/A186` (sprite-window flags), `7E:A1C5/A1C6`.
- Event flag `$F8` (`7E:CFF8`) makes the window open and close without animation and with
  a blank background (pattern 4); which scenes set it was not checked.
- `C0:0D8B` table row 3 (`windowKind` 3 is tested at `C0:0435`) is not in the C7 tables.
- `C0:0E40` clears 256 bytes from `$1D00+X` (X = caller's) because `LDA #$30` is
  overwritten by `LDA #$00` (original bug).
