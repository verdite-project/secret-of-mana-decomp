# Module `menu`

The full-screen menus: menu driver and drawing (bank C0) and the screens themselves (bank C7: naming, file and save, SRAM, window edit, status, action grid, controller edit).

Files (ranges and contents: `docs/layout.md`):

- `src/menu/screen.s` (`C0:1D97-C0:2227`): menu driver: screen loop, sprites, graphics, NMI, palettes
- `src/menu/draw.s` (`C0:2227-C0:28FF`): label and help text, layout tiles, widgets and frames, DMA, screen init
- `src/menu/common.s` (`C0:28FF-C0:2AC7`): vblank wait, fades, character lookup, UI sounds, flag counts, menu tables, per-screen init stubs
- `src/menu/far_calls.s` (`C0:2AC7-C0:2B06`): far (JSL) stubs into the menu drawing and upload routines of bank C0
- `src/menu/buttons.s` (`C0:2B06-C0:324A`): button dispatch and the handlers of each screen
- `src/menu/input.s` (`C0:324A-C0:3800`): key repeat and pad decoding, handler tables
- `src/menu/naming.s` (`C7:5000-C7:5229`): name entry screen
- `src/menu/file.s` (`C7:5229-C7:557A`): file select and save screens: slot drawing, save confirm summary
- `src/menu/sram.s` (`C7:557A-C7:5979`): SRAM slots: write, read, counters, packed flags
- `src/menu/file_slots.s` (`C7:5979-C7:5FFD`): slot list, saved values, checksums, character sprites, start or continue
- `src/menu/window_edit.s` (`C7:5FFD-C7:62FD`): window colour and pattern editor
- `src/menu/status.s` (`C7:62FD-C7:6BE3`): status, magic and weapon level pages
- `src/menu/action_grid.s` (`C7:6BE3-C7:6DAB`): action grid screen
- `src/menu/controller_edit.s` (`C7:6DAB-C7:7001`): controller configuration screen
- `src/menu/level_icons.s` (`C7:7001-C7:7129`): sprites and icons of the level pages

In `C0:1D97-3800`: Static analysis only; nothing here was checked in an emulator.

## What it does

4. **Full-screen menus** in BG mode 5: `Menu_RunScreen` (A = mode, X = argument) with its
   own NMI handler (`Menu_Nmi`), the 12-button x 11-state handler matrix
   `Menu_ButtonHandlers` (`C0:3297`), layout records in bank C7 (`C7:780A + 6 * state`:
   label text, widget list, tile list) and the widget drawers. Most per-screen logic is
   in `menu` (bank C7), called by JSL from the handlers here.

The bodies of the full-screen menus that `menu` drives. `menu` owns the menu loop
(`Menu_RunScreen`), the per-state input handlers and the generic window/frame drawing; for
each menu state it calls a set-up routine here through `Menu_StateInits`, and its input
handlers call back into this bank for the screen-specific work (highlighting, saving,
loading, editing). Everything runs with DB = $7E and D = 0 (the menu scope of `menu`).

| State | Screen | Set-up | Main helpers here |
|---|---|---|---|
| 0 | file screen (new game / continue) | `FileMenu_Init` | `FileMenu_StartOrContinue`, `FileMenu_DrawSlotList` |
| 1 | save screen (slot list) | `SaveMenu_Init` | `Save_WriteSlot` |
| 2 | load slot list (an empty slot starts a new game) | `FileSubmenu_Init` | `Save_LoadSlot` |
| 3 | naming screen | `NameEntry_Init` | `NameEntry_*` |
| 4 | action grid (AI behaviour) | `ActionGrid_Init` | `ActionGrid_Apply`, level bar |
| 5 | window edit (style, colours) | `WindowEdit_Init` | sliders, preview, revert |
| 6 | controller edit | `ControllerEdit_Init` | button order, swap masks |
| 7 | status screen | `Status_Init` | attributes, bars, vitals |
| 8 | magic-level page (characters 1 and 2) | `MagicLevels_Init` | spirit list, spell detail |
| 9 | weapon-level page | `WeaponLevels_Init` | weapon list, weapon detail |
| 10 | save confirmation | `SaveConfirm_Init` | slot summary, saved characters |

Menu state 2 was open in `menu`: it is the slot list reached from the file screen with
"continue" (`FileMenu_StartOrContinue` sets it; confirming an empty slot there starts a new
game, a used one loads it). States 8 and 9 are the two level pages (help texts 6 and 5).

## Menu states and modes

`Menu_ModeStates`: mode 0 -> state 3, 1 -> 7, 2 -> 9, 3 -> 4, 4 -> 6, 5 -> 5, 6 -> 0,
7 -> 1. Modes 1-5 come from the ring menu (`C0:73DB`).

| State | Screen | Evidence |
|---|---|---|
| 2 | load slot list (file screen, "continue") | Y returns to state 0 (menu `FileSubmenu_Init`) |
| 3 | naming | entered with mode 0 from event op_1F $00-$02; add/delete characters, up to 6 |
| 4 | action grid | 4x4 cell cursor (`actionGridCell`), checkerboard widget `Menu_WidgetCheckerGrid` |
| 5 | window edit | Up/Down change `windowStyle`, Left/Right its pattern, A/X/Y + Left/Right a colour component |
| 6 | controller edit | A/B/X/Y picks, the same button twice selects (`controllerEditPick`) |
| 7 | status | B cycles `menuCharacter` |
| 8, 9 | magic-level page (not for character 0) / weapon-level page, switched with R/L | `MENU_STATE_MAGIC_LEVELS` / `MENU_STATE_WEAPON_LEVELS` (menu `MagicLevels_Init` / `WeaponLevels_Init`) |
| 10 | save confirmation | B saves (C7:55D6) and stores the slot in SRAM `$307FFF` |

State names 4, 6 and 7 come from the input handling and the help-text list (title, save,
window edit, naming, action grid); the screens themselves are drawn by bank C7 code that
was not read.

## UI sounds

`Ui_SoundCommands` (`C0:2A34`): 0 sfx $13 (screen open), 1 $14 (screen close), 2 $07
(saved), 3 $A4 (refused), 4 $0C (cursor), 5 $0D (cancel), 6 $0E (confirm), 7 $A3 (name
accepted), 8 play song $12. Names of 4-6 follow their use in the choice code.

## Public entry points (JSL from bank C0)

- The 11 set-up routines above (`Menu_StateInits` in `menu`).
- `Menu_HighlightItem` / `Menu_UnhighlightItem` (C7:57DC / 57D5): palette 6 on the frame of
  `menuCursor`; used by every cursor mover in `menu`.
- `Gold_ToDecimal` (C7:54DB): 24-bit number to 7 decimal digits, also used by the dialogue
  gold window.
- `Save_WriteSlot`, `Save_LoadSlot`, `FileMenu_StartOrContinue`.
- `NameEntry_*` (cursor, picked character, store name, compare names), `ActionGrid_Apply`,
  `ActionGrid_PlaceCharacterSprite`, `WindowEdit_*` (colour up/down, restore, redraw),
  `ControllerEdit_*` (next/previous picture, find config, flip option, apply/restore),
  `Menu_TestCharacterPresent`, `Menu_NextCharacterIndex`, `LevelsPage_ShowDetail`.

## Save slots (SRAM)

Four slots of `SAVE_SLOT_SIZE` ($400) at `SRAM_SLOTS` (30:6000), a backup copy of each at
+$1000, and the last slot used at `SRAM_LAST_SLOT` (30:7FFF). Layout in `struct SaveSlot`
(`db/modules/menu/structs.txt`): head marker $C5, checksum (16-bit sum of $2B8 bytes from
+3), 128 bytes of game state, 256 event flags packed as nibbles, the three 128-byte character
records (Actor bytes $180-$1FF), the first 6 Actor bytes of each, controller config and
mask, window settings, entrance, patterns and action grid, two save counters, return door,
tail marker $3A. `Save_CheckAllSlots` builds `saveSlotStatus` (bit 0 primary bad, bit 1 backup
bad per slot); loading falls back to the backup. `Save_CompareCopies` computes a comparison
whose result is shifted out again (original quirk, no effect).

## Controller config copies (review-b)

`Menu_BackupControllerConfig` keeps two copies of `controllerConfig` in the bytes of `menu`'s
`textNameCopy`: a working copy at 7E:A22F (`controllerConfigEdit`, option bits only) and the
original at 7E:A237 (`controllerConfigSaved`). They are declared with `scope=controllerEdit` and
used through operand overrides (the routines are not all inside the controllerEdit context
ranges, and `menu/context.txt` was not edited). `Menu_FormatNumber` also uses `textNameCopy`
+6-10 as its digit buffer.

## Menu text

Screens build their text at `menuTextBuffer` (7E:9C00) with the text codes of
`docs/formats/text.md` (`$5C nn` column, `$55`/`$56 nn` strings, `$80` space, digits
`$B5`+n) plus `$7F` (end of row), then `MenuText_Render` renders `7E:A171` rows to
`textVramAddr`, stepping `textRowVramStep`. Captions are strings at C7:7B24-7BAA and in
bank CA (location names CA:0B82, weapon names CA:0A9E, spell descriptions CA:0B2E).

## Sprites ("widget pictures")

Character pictures are numbered 0-10 (`Menu_SpritePositions`, C7:5FE7): 0-2 the three
characters on the naming screen and action grid, 4-6 the saved characters on the save
confirmation, 8-10 the status screen. Tiles from `Menu_SpriteTiles` (C7:5FA7). The status
screen adds the 16x16 flag sprites (event flags $90-$97), the level pages an icon per
spirit or weapon type (C7:7001-7129). The option picture of the controller screen is the
widget at C7:75D2, mirrored by `ControllerEdit_SwapOptionTiles`.

## State (RAM)

Unscoped: `controllerConfig` (7E:00EE), `controllerConfigCopy`, `aiBehaviour`,
`aiGridCell`, `actionGridCells`, `saveSlotStatus`, `saveSlotBits`, `loadedSaveChecksum`,
`textRowVramStep`, window-edit backups. Scoped (`menuText`, `windowEdit`,
`controllerEdit`): `menuTextBuffer`, `menuDigits`, `windowColoursBackup`, `editColourRgb`,
`controllerButtonOrder`; `fileListSlot` (A162) in the menu scope. Scratch bytes
A171-A178, A15A, A1C7 are reused with different meanings and stay unnamed.

## Left automatic (with reason)

- `C0:0033`, `C0:0042`, `C0:0069`: lead to a bare RTL (`C0:385D`); `C0:0078`: bare RTL, unreferenced,
  followed by `$FF` padding.
- `C0:266D`, `C0:267B`, `C0:2689`, `C0:26A5`: menu widgets 3-5 and 7, each draws one fixed tile block from
  a C7 table; the pictures were not identified. (Widget 6, `C0:2697`, is the controller screen's
  option picture: `Menu_WidgetOptionPicture`, far form `Menu_DrawOptionPictureFar` at `C0:2AF6`.)
- `C0:2985`: state 9 (weapon levels) with character 0 only, writes tile byte $14 into 20 bytes of
  two tilemap rows; meaning not established.

Named by review-b: `C0:1663` `Print_NoOp` (empty print step), `C0:2A14` `Save_CountSlotFlags`
(event flags $90-$97 equal to 1 in a save slot).

None: all

## Not understood

- C0:0021 (called after loading with X = slot + 1), C0:0030 (new game), C0:0039 (after
  storing a name), C0:0063 (weapon exp conversion) are stubs in `system`'s area whose
  targets were not followed.
- The byte at `SaveSlot` +$2B6 (last byte of the patterns/grid block) is overwritten by the
  save count; its own meaning is unknown.
