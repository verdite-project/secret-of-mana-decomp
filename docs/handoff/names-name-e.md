# Hand-off from name-e (`ui_2`, `module_h`, `misc`)

Names and facts for modules I do not own. Each line: address, proposal, evidence.
Proposals only; the owner applies them when the code agrees.

## Answers to the questions `ui_1` left open

- **Menu state 2** = the slot list for loading, reached from the file screen with
  "continue": `FileMenu_StartOrContinue` (C7:5F4A) sets state 2 when `menuCursor` is not 0;
  `FileSubmenu_Init` (C7:5278) draws the four slots and puts the cursor on the last slot used
  (30:7FFF). Confirming calls `FileMenu_StartOrContinue` again: an empty slot starts a new
  game, a used one is loaded by `Save_LoadSlot`. `MENU_STATE_FILE_SUBMENU` is acceptable;
  `MENU_STATE_LOAD_LIST` would say more.
- **Menu state 8** = the magic-level page (`MagicLevels_Init`, C7:62FD, help text 6; only for
  characters 1 and 2) and **state 9** = the weapon-level page (`WeaponLevels_Init`, C7:6304,
  help text 5). `LevelsPage_ShowDetail` (C7:6401) branches on exactly these two states.
  Proposal: `MENU_STATE_PAGE_R` -> `MENU_STATE_MAGIC_LEVELS`, `MENU_STATE_PAGE_L` ->
  `MENU_STATE_WEAPON_LEVELS`.
- **Widget pictures**: the sprite pictures 0-10 of `Menu_SpritePositions` (C7:5FE7) are the
  characters: 0-2 naming screen / action grid, 4-6 the saved characters of the slot being
  overwritten (save confirmation), 8-10 the status screen. The widget drawn by C0:2697 /
  C0:2AF6 with C7:75D2 is the option picture of the controller screen
  (`ControllerEdit_RedrawOption`, C7:6E17, mirrored by `ControllerEdit_SwapOptionTiles`
  when the option bit is set).

## `ui_1` (C0:0000-3800)

| Address | Proposal | Evidence |
|---|---|---|
| 7E:A136 `goldDigits` | size 7, not 6 | `Gold_ToDecimal` (C7:54DB) writes 7 digits, `MenuText_PutDecimal` (C7:54B0) reads 7 |
| 7E:A159 `nameEntryCursor` | a generic name such as `menuSpriteRow` | ui_2 also uses it as the row of every character picture (`Menu_LocateCharacterSprite`, `Menu_PutSprite8x8`) and of the level cursor (C7:6C45) |
| C0:2A14 | `Save_CountSlotFlags` | counts event flags $90-$97 equal to 1 in save slot `fileListSlot` (used by `Save_CountSavedFlags`, C7:5B17) |
| 7E:A161 | (dialogue/credits) | used as `creditsStep` by the staff roll; scoped name `creditsStep` in misc |

Stubs in bank C0 that ui_2 calls, targets not followed: C0:0021 (after loading a slot,
X = slot + 1), C0:0030 (new game, after the flags are cleared), C0:0039 (after a name is
stored, X = character * $200), C0:0063 (converts a weapon exp value for display),
C0:6409 / C0:640C / C0:6426 (level-page icons: load icon graphics, icon list pointer,
icon / name index of a weapon type).

## `data` module

| Address | Proposal | Evidence |
|---|---|---|
| CC:0B5B | `Credits_Colours` (3 colour words) | loaded to `bgPaletteShadow` + 2 by `Credits_ClearScreen` |
| CC:0B61 | `Credits_StepHandlers` (7 words) | `jsr (…,x)` at CC:0918 indexed by `creditsStep` |
| CC:0B6F | `Credits_CharHandlers` (5 words: $7C, $7D, $7E, $7F, other) | `jsr (…,x)` at CC:09B2 |
| C9:FFDB / C9:FFE1 / C9:FFEF | `CreditsDup_Colours` / `CreditsDup_StepHandlers` / `CreditsDup_CharHandlers` | same tables for the dead copy at C9:FD80 |
| C6:46EA | `Mode7Scene_SineTable` (72 signed words, 5 degrees each) | `Mode7Scene_SetMatrix`, cosine = index + $12 |
| C6:6A00 | `Mode7Scene_Tiles` (512 bytes, two pixels per byte) | `Mode7Scene_LoadGraphics` |
| C6:6700 | `Mode7Scene_SpriteTiles` | DMAed to VRAM $4000-$4380 |
| C6:75D0 / C6:75F0 | `Mode7Scene_Colours` (16) / `Mode7Scene_SpriteColours` (8) | CGRAM 0 / $80 |
| C7:FBA0 / C7:FBB8 | `Mode7Scene_StripPositions` / `Mode7Scene_SpritePositions` (8 x 3 bytes each: x, y word) | `Mode7Scene_BuildSprites` |
| C7:74B2 | `NameEntry_TileToCode` | tile -> text code for the stored name (`NameEntry_StoreName`) |
| C7:75D2 | `ControllerEdit_OptionWidget` | drawn by C0:2697 for `ControllerEdit_RedrawOption` |
| C7:7805 | `FileMenu_EmptySlotText` (5 bytes) | `FileMenu_PutSlotName` for an empty slot |
| D9:7F35 | VRAM cell index per entry of 7E:0F55 | `Vram_UploadTileBlock` (DB:F936) |

## `engine_2` / set-up

| Address | Proposal | Evidence |
|---|---|---|
| C0:B5B3 | (call site) | runs `Mode7Scene_Run` when bit 2 of `$E8` is set, then `$E8` = $83 |
| C2:019E | (caller of `Vram_UploadTileBlocks`, C2:01DB) | uploads the 16x16 cells listed at 7E:0F55 |

## `module_e_1` / AI

`ActionGrid_Apply` (C7:6CA7) writes `aiBehaviour` (7E:CC73, bits 0-1 from the grid cell),
`aiGridCell` (7E:CC7A) and `aiChargeLevel` (7E:CC7D, already named by module_e_1), one byte
per character, then calls C1:0020 (`Ai_StartFar` per name-d) with A = $80 + character and
X = its actor. `aiBehaviour` and `aiGridCell` are declared in `ui_2/ram.txt`; the AI owner
may move or rename them.

## `struct Actor` (db/global/structs.txt)

- Byte $00 of a character record is 1 when the character is in the party
  (`Menu_TestCharacterPresent`, C7:6BB7; the save code copies bytes 0-5 as the "head").
- $1C8 + n (n = 0-7) holds the known spells of spirit n for a character (low 6 bits;
  `MagicLevels_GetKnownSpells`, C7:6661). In monster records the same offset is `reward`, so
  a character-only field name is needed (e.g. `knownSpells`, 8 bytes) if the struct takes
  unions; I did not edit the struct.

## For the tools owner

- No generated-source problems found in the three modules. Note that `jsr (…,x)` tables
  for the credits (CC:0B61, CC:0B6F, C9:FFE1, C9:FFEF) lie in the data module's ranges and
  are typed there by `code.txt`.
