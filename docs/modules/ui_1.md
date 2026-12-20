# Module `ui_1` (C0:0000-3800): dialogue window engine and full-screen menu driver

Static analysis only; nothing here was checked in an emulator.

## What it does

1. **Bank C0 public stub tables** at `C0:0000-0077` (JSL entry points) and `C0:0080-00A4`
   (JMPs to the bodies). Entries `C0:0012-0072` lead through the stub tables of
   `module_b_1` (`C0:3800`) and `module_c_1` (`C0:6400`).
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
4. **Full-screen menus** in BG mode 5: `Menu_RunScreen` (A = mode, X = argument) with its
   own NMI handler (`Menu_Nmi`), the 12-button x 11-state handler matrix
   `Menu_ButtonHandlers` (`C0:3297`), layout records in bank C7 (`C7:780A + 6 * state`:
   label text, widget list, tile list) and the widget drawers. Most per-screen logic is
   in `ui_2` (bank C7), called by JSL from the handlers here.

## Public entry points

| Stub | Body | What |
|---|---|---|
| `C0:0000` | `Ui_Init` | clears UI RAM, default window colours/patterns (boot, once) |
| `C0:0003` | `Dialogue_Update` | one frame of the dialogue engine |
| `C0:0006` | `Dialogue_UploadVram` | vblank uploads |
| `C0:0009` | `Title_RunFileSelect` | JML from the boot program: file screen, then start the game |
| `C0:000C` | `Menu_RunSaveScreen` | A = entrance (event op_1F $06) |
| `C0:000F` | `Menu_RunScreen` | A = mode, X = argument (naming: event op_1F $00-$02; ring menu: `C0:7406`) |
| `C0:0092` | `Dialogue_UpdateSingleLine` | one-line window (battle messages) |
| `C0:0095` / `0098` | `Dialogue_ResetState` / `Dialogue_Reset` | |
| `C0:009F` | `Dialogue_BindWindowObjectFar` | object engine `C2:3D3C` |
| `C0:0075` | JML `C1:0018` | reload the boot program (event op_1F default) |

Stubs into other modules (final target in brackets): `0012` (`C0:6433`), `0015`
(`C0:6594`), `0018` (`C0:3872` -> random `C0:38A0`), `001B` (`D0:4D9E`), `001E`
(`C0:3F94`), `0021` (`C0:4C28`), `0024` (`C8:E1ED`), `0027` (`C0:5BCA`), `002A`
(`C0:54E7`), `002D` (`C0:3A79`), `0030` (`C0:5745`), `0033`/`0042`/`0069` (`C0:385D`, a
bare RTL), `0036` (`C0:4530`), `0039` (`C0:4D72`), `003C` (`C0:457C`), `003F`
(`C0:55EC`), `0045` (`C0:38CE`), `0048`/`004B`/`004E` (shop modes 1/2/3, `C0:6617`,
`663E`, `6653`), `0051` (`C0:64BD` give item), `0054` (`D0:4C82`), `0057` (`C0:39CF`
gold), `005A` (`C0:4CB8`), `005D` (`C0:57C9`), `0060` (`C0:5D46`), `0063` (`C0:419C`),
`0066` (`C8:E0B0`), `006C` (`C0:45D6`), `006F` (`C0:4177`), `0072` (`C0:3E35`). Only
those whose target is known are named (`Stub_<target name>`); the rest should be named
by the coordinator once the owners of `module_b_1`/`module_c_1` name the targets.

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

## Menu states and modes

`Menu_ModeStates`: mode 0 -> state 3, 1 -> 7, 2 -> 9, 3 -> 4, 4 -> 6, 5 -> 5, 6 -> 0,
7 -> 1. Modes 1-5 come from the ring menu (`C0:73DB`).

| State | Screen | Evidence |
|---|---|---|
| 0 | file screen | entered by `Title_RunFileSelect`; idle timeout returns to the title |
| 1 | save screen | entered by `Menu_RunSaveScreen`; B goes to state 10 |
| 2 | second file-screen state | Y returns to state 0; purpose not identified |
| 3 | naming | entered with mode 0 from event op_1F $00-$02; add/delete characters, up to 6 |
| 4 | action grid | 4x4 cell cursor (`actionGridCell`), checkerboard widget `Menu_WidgetCheckerGrid` |
| 5 | window edit | Up/Down change `windowStyle`, Left/Right its pattern, A/X/Y + Left/Right a colour component |
| 6 | controller edit | A/B/X/Y picks, the same button twice selects (`controllerEditPick`) |
| 7 | status | B cycles `menuCharacter` |
| 8, 9 | two pages switched with R/L (state 8 not for character 0) | two-column item cursor; content not identified |
| 10 | save confirmation | B saves (C7:55D6) and stores the slot in SRAM `$307FFF` |

State names 4, 6 and 7 come from the input handling and the help-text list (title, save,
window edit, naming, action grid); the screens themselves are drawn by bank C7 code that
was not read.

## UI sounds

`Ui_SoundCommands` (`C0:2A34`): 0 sfx $13 (screen open), 1 $14 (screen close), 2 $07
(saved), 3 $A4 (refused), 4 $0C (cursor), 5 $0D (cancel), 6 $0E (confirm), 7 $A3 (name
accepted), 8 play song $12. Names of 4-6 follow their use in the choice code.

## Left automatic (with reason)

- Stubs `0012-0072` listed above whose targets are not named (25 routines): target in
  another module, behaviour not established.
- `0033`, `0042`, `0069`: lead to a bare RTL (`C0:385D`); `0078`, `00B9` (and its stub
  `00A2`): bare RTL, `0078` unreferenced, followed by `$FF` padding.
- `1663`: empty routine (RTS) called as a print step and from `Menu_RenderTextLine`.
- `266D`, `267B`, `2689`, `2697` (+ far wrapper `2AF6`), `26A5`: menu widgets 4-8, each
  draws one fixed tile block from a C7 table; the pictures were not identified.
- `2985`: state 9 with character 0 only, writes tile byte $14 into 20 bytes of two
  tilemap rows; meaning not established.
- `2A14`: counts nibbles equal to 1 in 4 SRAM bytes at `$3060CB+X` (caller `C7:5B1F`).

## Not understood

- `$1D10` bit 0, `$1D12`, `7E:A16D/A16E/A186` (sprite-window flags), `7E:A1C5/A1C6`.
- Event flag `$F8` (`7E:CFF8`) makes the window open and close without animation and with
  a blank background (pattern 4); which scenes set it was not checked.
- `0D8B` table row 3 (`windowKind` 3 is tested at `C0:0435`) is not in the C7 tables.
- `C0:0E40` clears 256 bytes from `$1D00+X` (X = caller's) because `LDA #$30` is
  overwritten by `LDA #$00` (original bug).

## Proposed split

`ui_1` is two subsystems: `dialogue/` (`C0:0000-1D97`: stubs, engine, window, uploads)
and `menu/` (`C0:1D97-3800`). A file split at `C0:1D97` (routine start, nothing falls
into it) would give `dialogue/dialogue_c00000.s`, `dialogue/dialogue_c00ffa.s` and
`menu/menu_c01d97.s`.
