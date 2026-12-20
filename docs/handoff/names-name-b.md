# Names proposed by `name-b` for routines outside `ui_1`

Static evidence only. Owners apply them when the code agrees.

| Address | Module | Proposed name | Evidence |
|---|---|---|---|
| `C0:939F` | engine_1 | `Joy_ReadPadsBody` | D = 0, DB = 0, `jsr C0:93B9`; reached by `C0:8000` |
| `C0:8000` | engine_1 | `Joy_ReadPadsFar` | `jsr C0:939F`, `rtl`; callers read `joypadHeld` (`$42-$47`) right after (`C0:1A98`, `C0:2BE3`) |
| `C0:93B9` | engine_1 | `Joy_Update` | `$42/$44/$46` = pad words (low nibble must be 0), `$3030` (L+R+Select+Start) soft-resets via `C1:0010`; derives new presses into `controllerNewButtons` (`$CC-$CE`) |
| `C0:3872` | module_b_1 | `Random_NextFar` | D = `$0300`, `jsr C0:38A0`, `rtl` (target of `C0:0018`) |
| `C0:6617` / `663E` / `6653` | module_c_1 | shop entries, modes 1/2/3 (`$1847`) | called through `C0:0048` / `004B` / `004E` by event ops shop_buy / shop_sell / shop_forge |
| `C0:57C9` | module_b_1 | (battle message frame) | sets `dialogueUpdating` = 1, then `Jump_Dialogue_UpdateSingleLine` |
| `C7:57D5` / `C7:57DC` | ui_2 | `FileMenu_EraseCursor` / `FileMenu_DrawCursor` | called around every `menuCursor` change in the file/save/paged screens |
| `C7:55D6` | ui_2 | `Save_WriteSlot` (likely) | called by `SaveMenu_ConfirmSave` before the slot number is written to SRAM `$307FFF` |
| `C7:54DB` | ui_2 | `Gold_ToDecimal` | converts the 4 bytes copied to `7E:A136` into the 6 digits `Text_FormatGoldDigits` encodes |
| `C7:6256` | ui_2 | `WindowEdit_RedrawPreview` (likely) | called after every `windowStyle`/pattern change |
| `C7:6BC7` / `C7:6BB7` | ui_2 | next character / character-valid test | used together by `Status_NextCharacter` to cycle `menuCharacter` |
| `C7:5000`, `5229`, `5273`, `5278`, `52AF`, `5FFD`, `62FD`, `6304`, `633C`, `6BE3`, `6DAB` | ui_2 | set-up of menu states 3, 0, 1, 2, 10, 5, 8, 9, 7, 4, 6 | `Menu_StateInits` (`C0:2A7A`) |
| `CC:0900` | misc? | `Credits_Update` (event agent) | sets `dialogueDmaFlags` bit 2; `Dialogue_UploadCreditsTiles` then uploads `uiTileStaging` to VRAM `$7440` |

RAM defined in `db/modules/ui_1/ram.txt` that other modules use and could move to
`db/global/ram.txt`: `joypadHeld` (7E:0042, 6), `nmiVector` (7E:0100, 4), `menuController`
(7E:19FD), `menuCharacter` (7E:19FE), the page-`$1D` dialogue variables (`dialogueFlags`,
`dialogueRequests`, `dialogueUpdating` ... used by battle code `C0:57C9` and the credits
code `CC:0900`, `C9:FD80`).
