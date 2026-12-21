# Module `menu`

The full-screen menus in BG mode 5: the file screen, the save screen, the naming screen, the
status and level pages, the action grid (AI behaviour of the allies), the window editor and the
controller screen. Bank C0 holds the menu driver (`Menu_RunScreen` with its own NMI handler, the
button-handler matrix, layout and widget drawing); bank C7 holds the screens themselves (their
set-up routines and the screen-specific work) and the SRAM save code. Everything runs with
DB = $7E and D = 0 (the `menu` scope).

Static analysis only: none of this module was checked state by state in the emulator, although
the coverage runs executed most of it.

## Files

| File | Range | What it holds |
|---|---|---|
| `src/menu/screen.s` | `C0:1D97-C0:2227` | `Menu_RunScreen`: screen loop, sprites, graphics, `Menu_Nmi`, palettes |
| `src/menu/draw.s` | `C0:2227-C0:28FF` | label and help text, layout tiles, widgets and frames, DMA, screen init |
| `src/menu/common.s` | `C0:28FF-C0:2AC7` | vblank wait, fades, character lookup, UI sounds, flag counts, menu tables, per-screen init stubs |
| `src/menu/far_calls.s` | `C0:2AC7-C0:2B06` | far (JSL) stubs into the menu drawing and upload routines of bank C0 |
| `src/menu/buttons.s` | `C0:2B06-C0:324A` | button dispatch and the handlers of each screen |
| `src/menu/input.s` | `C0:324A-C0:3800` | key repeat and pad decoding, `Menu_ButtonHandlers` |
| `src/menu/naming.s` | `C7:5000-C7:5229` | name entry screen |
| `src/menu/file.s` | `C7:5229-C7:557A` | file select and save screens: slot drawing, save confirm summary |
| `src/menu/sram.s` | `C7:557A-C7:57D5` | SRAM slots: write, counters, packed flags |
| `src/menu/highlight.s` | `C7:57D5-C7:583C` | `Menu_HighlightItem`, `Menu_UnhighlightItem` (the item under the cursor) |
| `src/menu/sram_read.s` | `C7:583C-C7:595C` | SRAM slots: locating the cursor's slot, reading the blocks back |
| `src/menu/highlight_colours.s` | `C7:595C-C7:5979` | `Menu_LoadHighlightColours` (palette 6) |
| `src/menu/file_slots.s` | `C7:5979-C7:5FFD` | slot list, saved values, checksums, character sprites, start or continue |
| `src/menu/window_edit.s` | `C7:5FFD-C7:62FD` | window colour and pattern editor |
| `src/menu/status.s` | `C7:62FD-C7:6BE3` | status, magic-level and weapon-level pages |
| `src/menu/action_grid.s` | `C7:6BE3-C7:6DAB` | action grid screen |
| `src/menu/controller_edit.s` | `C7:6DAB-C7:7001` | controller configuration screen |
| `src/menu/level_icons.s` | `C7:7001-C7:7129` | sprites and icons of the level pages |

## Entry points

- `Menu_RunScreen` (`Stub_Menu_RunScreen`, `C0:000F`): A = mode, X = argument (`menuArgument`,
  the character to name). Called by event op `$1F` `$00-$02` (naming) and by the ring menu
  (`RingMenu_SelectSetting`, modes 1-5).
- `Menu_RunSaveScreen` (`C0:000C`): A = entrance (event op `$1F` `$06`).
- `Title_RunFileSelect` (`C0:0009`): the file screen, entered from the boot program.
- Bank C7 routines called with JSL from the C0 handlers: the 11 set-up routines
  (`Menu_StateInits`), `Menu_HighlightItem` / `Menu_UnhighlightItem` (`C7:57DC` / `57D5`:
  palette 6 on the frame of `menuCursor`, used by every cursor mover), `Gold_ToDecimal`
  (`C7:54DB`: 24-bit number to 7 decimal digits, also used by the dialogue gold window),
  `Save_WriteSlot`, `Save_LoadSlot`, `FileMenu_StartOrContinue`, `NameEntry_*`,
  `ActionGrid_Apply`, `ActionGrid_PlaceCharacterSprite`, `WindowEdit_*`, `ControllerEdit_*`,
  `Menu_TestCharacterPresent`, `Menu_NextCharacterIndex`, `LevelsPage_ShowDetail`.

## How a screen runs

`Menu_RunScreen` maps the mode to a state through `Menu_ModeStates` (mode 0 -> state 3, 1 -> 7,
2 -> 9, 3 -> 4, 4 -> 6, 5 -> 5, 6 -> 0, 7 -> 1), installs `Menu_Nmi`, calls the state's set-up
routine through `Menu_StateInits`, and loops. Buttons are dispatched through
`Menu_ButtonHandlers` (`C0:3297`), a matrix of 12 buttons x 11 states. Each state has a layout
record in bank C7 (`Menu_LayoutRecords`, `C7:780A + 6 * state`: label text, widget list, tile
list), drawn by the widget drawers of `draw.s`.

| State | Screen | Set-up | Notes |
|---|---|---|---|
| 0 | file screen (new game / continue) | `FileMenu_Init` | entered by `Title_RunFileSelect`; an idle timeout returns to the title |
| 1 | save screen (slot list) | `SaveMenu_Init` | entered by `Menu_RunSaveScreen`; B goes to state 10; `Save_WriteSlot` |
| 2 | load slot list | `FileSubmenu_Init` | reached from the file screen with "continue" (`FileMenu_StartOrContinue`); an empty slot starts a new game, a used one loads it (`Save_LoadSlot`); Y returns to state 0 |
| 3 | naming | `NameEntry_Init` | mode 0, from event op `$1F` `$00-$02`; up to 6 characters |
| 4 | action grid | `ActionGrid_Init` | 4x4 cell cursor (`actionGridCell`), checkerboard widget `Menu_WidgetCheckerGrid` |
| 5 | window edit | `WindowEdit_Init` | Up/Down change `windowStyle`, Left/Right its pattern, A/X/Y + Left/Right a colour component |
| 6 | controller edit | `ControllerEdit_Init` | a face button held alone picks its position (`controllerEditPick`; the first button of the hold stays in `controllerEditFirstPick`); Left/Right while it is held change the picture; releasing it commits (`ControllerEdit_Release`) |
| 7 | status | `Status_Init` | B cycles `menuCharacter` |
| 8 | magic-level page (not for character 0) | `MagicLevels_Init` | `MENU_STATE_MAGIC_LEVELS`; R/L switch with state 9 |
| 9 | weapon-level page | `WeaponLevels_Init` | `MENU_STATE_WEAPON_LEVELS` |
| 10 | save confirmation | `SaveConfirm_Init` | B saves (`Save_WriteSlot`) and stores the slot in SRAM `$307FFF` |

## Save slots (SRAM)

Four slots of `SAVE_SLOT_SIZE` (`$400`) at `SRAM_SLOTS` (`30:6000`), a backup copy of each at
`+$1000`, and the last slot used at `SRAM_LAST_SLOT` (`30:7FFF`). The layout is `struct SaveSlot`
(`db/modules/menu/structs.txt`): head marker `$C5`, checksum (16-bit sum of `$2B8` bytes from
`+3`), 128 bytes of game state, 256 event flags packed as nibbles, the three 128-byte character
records (Actor bytes `$180-$1FF`), the first 6 Actor bytes of each, controller config and mask,
window settings, entrance, patterns and action grid, two save counters, return door, tail marker
`$3A`. `Save_CheckAllSlots` builds `saveSlotStatus` (bit 0 primary bad, bit 1 backup bad, per
slot); loading falls back to the backup. `Save_CompareCopies` computes a comparison whose result
is shifted out again (a quirk of the original, no effect). `Save_CountSlotFlags` counts the event
flags `$90-$97` that equal 1 in a slot.

## Menu text and sprites

- Screens build their text at `menuTextBuffer` (`7E:9C00`) with the text codes of
  [text.md](../formats/text.md) (`$5C nn` column, `$55` / `$56 nn` strings, `$80` space, digits
  `$B5`+n) plus `$7F` (end of row); `MenuText_Render` renders the rows to `textVramAddr`, stepping
  `textRowVramStep`. Captions are strings at `C7:7B24-7BAA` and in bank CA (location names
  `CA:0B82`, weapon names `CA:0A9E`, spell descriptions `CA:0B2E`).
- Character pictures are numbered 0-10 (`Menu_SpritePositions`, `C7:5FE7`): 0-2 the three
  characters on the naming screen and action grid, 4-6 the saved characters on the save
  confirmation, 8-10 the status screen. Tiles from `Menu_SpriteTiles` (`C7:5FA7`). The status
  screen adds the 16x16 flag sprites (event flags `$90-$97`), the level pages an icon per spirit
  or weapon type (`level_icons.s`).
- Widgets that draw one fixed tile block from a C7 table: `Menu_WidgetBlock4x4`,
  `Menu_WidgetMagicLevelsBlock`, `Menu_WidgetWeaponLevelsBlock`, `Menu_WidgetSliderTrack`, and
  `Menu_WidgetOptionPicture` (the controller screen's option picture, far form
  `Menu_DrawOptionPictureFar`, mirrored by `ControllerEdit_SwapOptionTiles`).
  `WeaponLevels_FillTopStrip` (state 9, character 0 only) writes `$1414` into two 10-word strips
  of `menuTilemap` (rows 1-2 from column 20).

## UI sounds

`Ui_SoundCommands` (`C0:2A34`): 0 sfx `$13` (screen open), 1 `$14` (screen close), 2 `$07`
(saved), 3 `$A4` (refused), 4 `$0C` (cursor), 5 `$0D` (cancel), 6 `$0E` (confirm), 7 `$A3` (name
accepted), 8 play song `$12`. The names of 4-6 follow their use in the choice code.

## RAM

- `db/modules/menu/ram.txt`: `menuState` (`MENU_STATE_*`), `menuFlags`, `menuCursor`,
  `menuNextState`, `menuLayoutPtr`, `menuHelpText`, `menuButtonIndex`, `menuPollTimer`,
  `menuArgument`, `menuCharacter`, `nameLength`, `actionGridCell`, `controllerEditPick`, `controllerEditFirstPick`; the
  buffers `menuTilemap` (`7E:9000`) and `menuOam` (`7E:9C00`), which share their RAM with the
  dialogue buffers (scope `menu`).
- Unscoped state used across modules: `controllerConfig` (`7E:00EE`), `controllerConfigCopy`,
  `aiBehaviour`, `aiGridCell`, `actionGridCells`, `saveSlotStatus`, `saveSlotBits`,
  `loadedSaveChecksum`, `textRowVramStep`, window-edit backups.
- Scoped (`menuText`, `windowEdit`, `controllerEdit`): `menuTextBuffer`, `menuDigits`,
  `windowColoursBackup`, `editColourRgb`, `controllerButtonOrder`.
- `Menu_BackupControllerConfig` keeps two copies of `controllerConfig` in the bytes of
  `textNameCopy`: a full working copy at `7E:A22F` (`controllerConfigEdit`) and the
  original at `7E:A237` (`controllerConfigSaved`), declared with `scope=controllerEdit` and used
  through operand overrides. While the menu runs it cuts `controllerConfig` itself to its option
  bits, and `Menu_StoreControllerConfig` writes the working copy back. `Menu_FormatNumber` builds its digits in the same bytes (`numberDigits`, `7E:A22F`: 13 bytes cleared, digits at +6..+10).
- The scratch words `uiTemp` / `uiTemp2` (`7E:A171`, `7E:A178`) are reused with a different
  meaning per routine (see their notes). `7E:A159` is `menuSpriteX` for the naming cursor and
  status sprites, `menuSpriteRow` for the 8x8-cell sprite helpers and `windowSliderY` in
  `WindowEdit_PlaceSliders` (scoped names).

## Data and formats

- Menu layouts, tile lists, widget lists and tile blocks (`C7:7129-7C00`) are decoded by the
  `misc` codec: [menus.md](../formats/menus.md).
- Captions and names: [text.md](../formats/text.md).

## Not understood

- `Save_WriteWindowPatterns` copies 12 bytes from `windowPatterns` (the 8 patterns, the 3
  `actionGridCells` and the low byte of `menuEntrance`); the twelfth lands at `+$2B7` and is
  overwritten by `saveCount`. Whether the twelfth byte was meant to be saved is not known.
- What `WeaponLevels_FillTopStrip` shows.
