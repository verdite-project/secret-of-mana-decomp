# Hand-off from the `event` agent

Names and tracer seeds found while decoding the event scripts and dialogue text.
Analysis is static only; nothing here was run in an emulator. Formats are in
[`docs/formats/event-script.md`](../formats/event-script.md) and
[`docs/formats/text.md`](../formats/text.md).

Addresses are `bank:offset`. Names are proposals in the project style; the
evidence column says what the code was seen to do. Entries named `Op04`,
`Op1C` and so on are not understood beyond the stated effect and should keep
those names.

## Naming hand-off

VM handlers enter with M=1, X=1, DBR=`$7E`.

### Event VM (bank `C1`)

| Address | Proposed name | Evidence |
|---|---|---|
| `E753` | `Event_TriggerFar` | sets D=0, DBR=`$7E`, `JSR E77B`, `RTL` |
| `E76D` | `Event_TriggerFarKeepDP` | same without the D change |
| `E77B` | `Event_Trigger` | id in A: `<$800` loads a pointer from `C9/CA:0000`; `$800+` map change via `C8:3000`; `$C00+` table `C6:7A80`; `$D00+` table `C6:7C80` |
| `E8C7` | `Event_UpdateFar` | DBR=`$7E`, `JSR E8D3`, `RTL` |
| `E8D3` | `Event_Update` | fetches `[$D1]`, dispatches via `($E922,X)` or `($E902,X)` |
| `E902` | `Event_WaitHandlers` | 16 words |
| `E922` | `Event_OpcodeHandlers` | 81 words |
| `E9C4` | `Event_OpEnd` | zeroes `$D0`, `$F1`, `$4E`, `$3A`; clears bit 7 of `$D9-$DB` |
| `E9E7` | `Event_OpYield` | `INC $D1`, `RTS` |
| `E9EC` | `Event_OpReturn` | `$D1-$D3` = `$D6-$D8` |
| `E9FB` | `Event_OpGatherParty` | `$4E`=`$80`, state `$80`, stops the two other characters |
| `EA26` | `Event_Op04` | toggles bit 7 of actor byte `$0E` on all three characters (opcodes 04 and 05) |
| `EA43` | `Event_OpHoldParty` | sets `$F1` bit 7, retries until `02:B053` returns carry clear |
| `EA4E` | `Event_OpReleaseParty` | clears `$F1` bit 7 |
| `EA59` | `Event_OpWaitMoves` | state `$85` |
| `EA62` / `EA84` | `Event_OpRefreshObjects` / `Event_RefreshObject` | removes objects whose flag-range condition fails |
| `EA99` | `Event_Op0A` | `SEC`, `JSL 00:CAFF` |
| `EAA3` / `EAAD` / `EAB4` | `Event_OpSaveMap` / `OpClearSavedMap` / `OpWarpSavedMap` | `$0108` = `$010E`; `$0108` = 0; trigger `$0108 \| $800` |
| `EAC1` / `EAD6` / `EDD2` | `Event_OpShopSell` / `OpShopForge` / `OpShopBuy` | call `C0:004E` / `004B`… family; named from the dialogue around each use |
| `EAF0` / `EBF2` | `Event_OpJump` / `Event_OpCall` | call saves `$D1`+2 in `$D6-$D8` |
| `EB07` | `Event_OpWarp` | trigger id `$800 + n` |
| `EB19`, `EB2F` | `Event_Op1C`, `Event_Op1D` | trigger ids `$C00+`, `$D00+` |
| `EB50` | `Event_OpGiveItem` | `JSL C0:0051`; scripts print a "received" line next to it and the ids match string-table order |
| `EB63` | `Event_Op1F` | sub-functions: naming screen, save screen, reset, others |
| `EC1A` | `Event_OpWait` | operand 0 → state `$83` (button), else `$4F` = n and state `$82` |
| `EC46` / `EC7F` / `EE8C` | `Event_OpIncFlag` / `OpDecFlag` / `OpSetFlag` | low nibble of `7E:CF00,X` |
| `ECA0` / `ED01` | `Event_OpPartyAdd` / `OpPartyRemove` | actor byte 0 = 1 at the `$3A` actor's position; byte 0 = `$80` and controller freed |
| `ED35` | `Event_Op2D` | palette fade set-up and screen flags |
| `EDEF` | `Event_OpRestore` | copies actor `$184`→`$182` (word), `$187`→`$186` (byte), or calls `01:80BA` |
| `EEA9`, `EFD1`, `EEAF` | `Event_Op31`, `Event_Op34`, `Event_SetActorByte11` | write actor bytes `$11`, `$1C`, `$42` |
| `EEEA` | `Event_OpWalk` | direction bits 6-7, count bits 0-5 |
| `EFB8`, `EFDF`, `F04B`, `F10E`, `F16F`, `F1CF` | `Event_Op33`, `Op35`, `Op3A`, `Op41`, `Op43`, `Op48` | effects in the doc; meaning not established |
| `EFE7` | `Event_OpAddSubGold` | `JSL C0:0057` with X = opcode |
| `EFFA` | `Event_OpIfTrigger` | `($D5 >> 1)` == operand |
| `F010` | `Event_OpSetActorByte` | actor byte `$100 + off` = value |
| `F06F` | `Event_OpIfController` | tests `$D9-$DB`; hangs when the high nibble is 0 and `$D9`/`$DA` has bit 7 |
| `F0C6` | `Event_OpIfPlayerCount` | counts non-zero bytes of `$D9-$DB` |
| `F0EC` | `Event_OpSound` | `$1E00-$1E03` = operands, `JSL C3:0004` |
| `F140` | `Event_OpIfFlagInRange` | lo ≤ flag ≤ hi |
| `F1F1` | `Event_OpIfActorByte` | operators `>= <= & \| != ==` |
| `F27A` | `Event_OpText` | `$1D01-3` = `$D1-3`, `$48` = 1, state `$81` |
| `F2E9` | `Event_WaitGather` | resumes when `$4E` = 0 |
| `F2F5` | `Event_WaitText` | resumes when `$48` = 0, reloads `$D1-3` from `$1D01-3` |
| `F310` | `Event_WaitTimer` | `DEC $4F` |
| `F31C` | `Event_WaitButton` | `$CC,x & $FC` |
| `F341`, `F389` | `Event_WaitNone` | resume immediately |
| `F348` | `Event_WaitMoves` | actor byte `$42` zero for all active actors |
| `F37B` | `Event_WaitE2Bit3` | `$E2` bit 3 clear |
| `F390` | `Event_ResetActorMotion` | zeroes motion fields of the trigger actor |
| `CA6C` | `Actor_StopMotion` | zeroes actor bytes `$06-$08`, `$13`, `$41`, `$67` |
| `F3F3` / `F3EA` | `Event_EnterMenu` / `Event_LeaveMenu` | wrap the shop calls |
| `FF3A` | `Screen_RestoreAfterMenu` | NMI off, forced blank, reloads PPU registers via `FF6B` |

### Text engine and helpers

| Address | Proposed name | Evidence |
|---|---|---|
| `C0:012C` | `Dialogue_Update` | per-frame; dispatches codes via `($10DA,X)` |
| `C0:0229` / `0611` / `12FF` | `Dialogue_CodeOpen` / `CodeClose` / `CodeClear` | window open, close and blank sequences |
| `C0:111A` | `Dialogue_PrintStep` | steps via `($1A0C,X)` |
| `C0:1A46` | `Dialogue_ChoiceStep` | steps via `($1BB7,X)` |
| `C0:0F6C` / `0F59` / `0F87` | `Dialogue_CodeOpenGold` / `CodeCloseGold` / `CodeGold` | second window; prints `7E:CC6A` |
| `C0:0F08` / `0F2C` | `Dialogue_SaveStream` / `RestoreStream` | save and restore `$1D01-3` |
| `C0:16B8` | `Dialogue_BuildLine` | parses the stream into `7E:A1A4` |
| `C0:17C7` | `Dialogue_PutChar` | stores one character, counts the column |
| `C0:1664` | `Dialogue_RenderLine` | copies 12-byte glyphs from `D2:DC00` |
| `C0:1804` / `1811` / `181E` / `190A` | `Dialogue_CodeString8CF` / `832` / `800` / `Dialogue_EnterTableString` | redirect the stream to a `CA` table entry |
| `C0:182B` | `Dialogue_CodeName` | copies 12 bytes from `7E:CC00 + 12n` |
| `C0:1878` / `189D` / `18BA` | `Dialogue_CodeOptions` / `CodeOption` / `CodeChoose` | choice list bookkeeping |
| `C0:1883` / `1893` / `18FB` | `Dialogue_CodeColumn` / `CodeColumnB` / `Dialogue_SetColumn` | set the row column |
| `C0:1999` / `19C7` | `Dialogue_BuildGoldString` / `FormatGoldDigits` | decimal digits plus suffix at `C7:7B6A` |
| `C0:1A52` / `1A96` / `1ACF` / `1AF1` / `1B20` / `1B3B` / `1B55` | `Choice_Init` / `ReadInput` / `Confirm` / `Cancel` / `Left` / `Right` / `ToggleHighlight` | choice input handling |
| `C0:0EBF` / `1063` | `Dialogue_ResetState` / `Dialogue_Init` | far entries that clear engine state |
| `C2:C786` | `Dialogue_RunFrame` | calls `C0:0003` while `$48` is set, clears `$48` when done |
| `C2:C757` | `Object_CheckFlagCondition` | flag-range test from the map object record |
| `C0:E00C` | `Object_Remove` | clears actor byte 0 |
| `C2:B053` | `Party_StopIfIdle` | carry set while any character is busy |
| `C0:F025` | `Party_GatherToTrigger` | clears `$4E` when done |
| `C0:39CF` | `Gold_AddOrSubtract` | X = `$37` subtracts; sets `7E:CF0F` on shortfall |
| `C2:C806` | `Palette_SaveForFade` | copies `$0600` (512 bytes) to `7E:BE00` |
| `CC:0900` / `CC:0B00` | `Credits_Update` / `Credits_CopyBlock` | staff-roll renderer and block copy up to `$7E` |

### Data

- `C7:7299` `Text_PairTable` (122 bytes)
- `D2:DC00-DFE3` `Font_Dialogue` (83 glyphs × 12)
- `C8:3000` 4-byte map entrance records
- `C6:7A80` (2-byte) and `C6:7C80` (4-byte) coordinate records
- `C0:33B5` (9 long pointers) and `C0:33D0` (16 words) point into the help and status text
- `C0:5DBB` (88 words) points into the battle messages
- `C7:780A` (33 words) and `C7:7BB7` (8 words) point into the menu and status text

### RAM

| Address | Size | Meaning |
|---|---|---|
| `$D0` | 1 | VM state: 0 idle, 1 running, `$FF` in call, `$80+n` waiting |
| `$D1-$D3` | 3 | script pointer |
| `$D4-$D5` | 2 | actor offset of the triggering character |
| `$D6-$D8` | 3 | call return address |
| `$D9-$DB` | 3 | per-controller byte; bit 7 = triggered the current event |
| `$3A-$3B` | 2 | actor offset of the other party of the event |
| `$04-$05` | 2 | opcode and first operand (scratch) |
| `$48` | 1 | text busy |
| `$4E` | 1 | gather pending |
| `$4F` | 1 | wait timer |
| `$F1` | 1 | bit 7 = party under script control |
| `$CC-$CE` | 3 | per-controller button presses |
| `$0108` / `$010E` | 2 each | saved entrance / current entrance |
| `$010A` / `$010C` / `$2A` | 2, 2, 1 | palette fade current colour, target colour, mode |
| `$1E00-$1E03` | 4 | sound command buffer |
| `7E:CF00` | 256 | event flags, low nibble used (`CF0F` = "cannot pay") |
| `7E:CC6A` | 3 | gold |
| `7E:CC00` | 12 each | name records |
| `7E:E000` | `$200` each | actor records (0-2 characters, 3-11 map objects) |

Text engine variables (`$1D00-$1D05`, `7E:A15C-A22F`) are tabulated in
[`docs/formats/text.md`](../formats/text.md).

### Actor fields

Offsets into one `$200`-byte actor record at `7E:E000`, as seen from the VM
handlers:

- `$00` active (`$80` = removed)
- `$02` / `$04` position
- `$06` / `$07` velocity
- `$0A` move count
- `$10` direction
- `$11` (written by `Event_Op31`; meaning not established)
- `$1C` (written by `Event_Op34`; meaning not established)
- `$2C` controller bit mask
- `$42` scripted action pending
- `$182` / `$184` (word copied `$184`→`$182` by `Event_OpRestore`)
- `$186` / `$187` (byte copied `$187`→`$186` by `Event_OpRestore`)

## Tracer seeds for `core`

- **VM tables:** `C1:E902` (16 words) and `C1:E922` (81 words); targets enter with M=1, X=1.
- **Text engine tables in `C0`** (targets M=1, X=0):
  - `1098-10D9`: 33 words, indexed from several bases
  - `10DA`: 16 words
  - `10FA`: 4 words
  - `1A0C`: 11 words
  - `1A22`: 10 words
  - `1BB7`: 3 words
- **Credits tables:** `CC:0B61` (7 words), `CC:0B6F` (5 words).
- **Data words, not code:** `C0:1102-1119` and `C0:1A36-1A45`.

## Still open

- The 16 `op_XX` opcode values (`04 05 0A 1C 1D 1F 2D 31 33 34 35 3A 3B 41 43 48`), the `op_1F` and `op_2D` sub-functions, and the actor field meanings need the engine side to name.
- `walk` directions 0-3 are not mapped to compass directions.
- `CA:B57C-FF6F` looks like sprite frame definitions (16-bit piece count, then 4-byte pieces); what references it was not found.
