# Module `ui_2` (C7:5000-7129): menu screens

## What it does

The bodies of the full-screen menus that `ui_1` drives. `ui_1` owns the menu loop
(`Menu_RunScreen`), the per-state input handlers and the generic window/frame drawing; for
each menu state it calls a set-up routine here through `Menu_StateInits`, and its input
handlers call back into this bank for the screen-specific work (highlighting, saving,
loading, editing). Everything runs with DB = $7E and D = 0 (the menu scope of `ui_1`).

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

Menu state 2 was open in `ui_1`: it is the slot list reached from the file screen with
"continue" (`FileMenu_StartOrContinue` sets it; confirming an empty slot there starts a new
game, a used one loads it). States 8 and 9 are the two level pages (help texts 6 and 5).

## Public entry points (JSL from bank C0)

- The 11 set-up routines above (`Menu_StateInits` in `ui_1`).
- `Menu_HighlightItem` / `Menu_UnhighlightItem` (C7:57DC / 57D5): palette 6 on the frame of
  `menuCursor`; used by every cursor mover in `ui_1`.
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
(`db/modules/ui_2/structs.txt`): head marker $C5, checksum (16-bit sum of $2B8 bytes from
+3), 128 bytes of game state, 256 event flags packed as nibbles, the three 128-byte character
records (Actor bytes $180-$1FF), the first 6 Actor bytes of each, controller config and
mask, window settings, entrance, patterns and action grid, two save counters, return door,
tail marker $3A. `Save_CheckAllSlots` builds `saveSlotStatus` (bit 0 primary bad, bit 1 backup
bad per slot); loading falls back to the backup. `Save_CompareCopies` computes a comparison
whose result is shifted out again (original quirk, no effect).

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

## Controller config copies (review-b)

`Menu_BackupControllerConfig` keeps two copies of `controllerConfig` in the bytes of `ui_1`'s
`textNameCopy`: a working copy at 7E:A22F (`controllerConfigEdit`, option bits only) and the
original at 7E:A237 (`controllerConfigSaved`). They are declared with `scope=controllerEdit` and
used through operand overrides (the routines are not all inside the controllerEdit context
ranges, and `ui_2/context.txt` was not edited). `Menu_FormatNumber` also uses `textNameCopy`
+6-10 as its digit buffer.

## Left automatic

None: all 212 routines are named.

## Not understood

- C0:0021 (called after loading with X = slot + 1), C0:0030 (new game), C0:0039 (after
  storing a name), C0:0063 (weapon exp conversion) are stubs in `ui_1`'s area whose
  targets were not followed.
- The byte at `SaveSlot` +$2B6 (last byte of the patterns/grid block) is overwritten by the
  save count; its own meaning is unknown.

## Proposed name and split

Subsystem name `menu_screens`. Split: `file.s` (C7:5229-5F9F: file, save, load, SRAM),
`naming.s` (5000-5229), `window_edit.s` (5FFD-62FD), `status.s` (62FD-6BE3, levels and
status), `action_grid.s` (6BE3-6DAB), `controller_edit.s` (6DAB-7001), `level_icons.s`
(7001-7129).
