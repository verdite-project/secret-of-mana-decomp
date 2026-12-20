# Hand-off from the `vm` agent

Names, RAM fields and tracer seeds found while decoding the AI scripts (interpreter
`C1:251A`) and the object set-up scripts (interpreter `C2:21B7`). Formats:
[`docs/formats/ai-scripts.md`](../formats/ai-scripts.md) and
[`docs/formats/object-scripts.md`](../formats/object-scripts.md). Analysis is static only;
nothing was run in an emulator and no outside source was used.

Addresses are `bank:offset`. Names are proposals in the project style; the evidence
column says what the code was seen to do. `Op` names (`Ai_Op61`) mean the handler is
understood only as far as the format doc says.

## 1. Naming hand-off

### AI interpreter core (bank `C1`; the code uses the stack-frame prologue, D = locals)

| Address | Proposed name | Evidence |
|---|---|---|
| `0020` | `Ai_StartFar` | `JSR 25B6`, `RTL`; 9 `JSL` callers |
| `0024` | `Ai_CallReactionFar` | `JSR 2698`, `RTL`; callers `C0:3F1E`, `C0:5D9D`, `C0:73E8` |
| `0028` | `Ai_RunFar` | `JSR 2552`, `RTL`; caller `C1:D948` |
| `25B6` | `Ai_Start` | position = word +9 of type record A at `D0:0000`; clears counters, `$014C`, `$014E`, call depth, targets |
| `263C` | `Ai_Restart` | the same with position + 3 (skips the opening `call`) |
| `2698` | `Ai_CallReaction` | pushes `$0144` on the record's call stack, position = `D0:4ED3[A]` |
| `26E0` | (entry inside `2698`) | `INC A / CMP #$10 / ...` tail shared with the overflow check; not a separate routine |
| `2552` | `Ai_Run` | executes `251A` until it returns 0, at most 256 times, then `0100`; copies `$0140` to `$014D` |
| `251A` | `Ai_Step` | `LDX $0144,Y / LDA $D04F15,X / ... / JSR ($2257,X)` |
| `2257` | `Ai_OpcodeHandlers` | 256 words, 217 distinct targets |
| `2457` | `Ai_CheckPartyControl` | only for character records (`< $E600`): if any character has `$0190 & $C57B`, clears `$014C.1` and runs; otherwise, when a controller's character has `$0011` = 2 and `$001C` = 0, restarts the script, sets `$0140` = 1 or 7 and skips the frame |
| `24D7` | `Ai_ReverseDirection` | when `$0140` is `$C1` or `$40` and `$0190.7` is set, flips the direction bits of `$0141` (`EOR #$0C` / `#$03`) |
| `2599` | `Ai_NotifyCharacter` | types `$80-$82` only: `JSL C0:0036` with X = record |
| `26FB` | `Ai_Random` | `JSL C0:0018` (-> `C0:38A0`, lagged-Fibonacci generator over `$03F1-$03FF`) |
| `2534` | (unnamed, called by `act_44` on failure) | not analysed |

### AI helper routines (bank `C1`)

| Address | Proposed name | Evidence |
|---|---|---|
| `0100` | `Ai_OpEnd` | `JSR 263C` with the record's type, `$0140` = 0, returns 0 |
| `0111` | `Ai_AdvanceYield` | position += A, returns 0 |
| `0121` / `012B` / `013B` / `014B` | `Ai_Next1` / `Ai_Next2` / `Ai_Next3` / `Ai_Next4` | position += 1..4, returns `$FFFF` (continue) |
| `015B` / `0169` / `0179` / `0187` | `Ai_GetCounter0` .. `Ai_GetCounter3` | nibbles of `$0146` / `$0147` |
| `0197` / `01AE` / `01C7` / `01DE` | `Ai_SetCounter0` .. `Ai_SetCounter3` | write the nibble |
| `01F7` | `Ai_SkipBranch` | X = operand address; skips a 1- or 2-byte branch operand |
| `0213` `021B` `0224` `022E` `0239` | `Ai_SkipBranchAt1` .. `At5` | `01F7` with the operand at position + 1..5 |
| `0245` | `Ai_TakeBranch` | decodes the variable-length displacement (format doc, "Branches") |
| `0285` `028D` `0296` `02A0` `02AB` | `Ai_TakeBranchAt1` .. `At5` | `0245` with the operand at position + 1..5; `0285` is also opcode `01` (`goto`) |
| `02B7` | `Ai_OpCall` | pushes position + 3, position = big-endian word operand; 16 levels |
| `02F8` | `Ai_OpReturn` | pops the position; underflow restarts |
| `032E` / `0343` | `Ai_GetSelfScreenY` / `Ai_GetOtherScreenY` | `$0022 - $0045` of the record in Y / X |
| `0358` | `Ai_GetDistanceClass` | squared distance thresholds `$100 $400 $900 $1000 $2400` -> 1 2 4 8 `$10` `$30` |
| `0404` | `Ai_GetDirection` | direction bits of the other object (format doc, "Distances and directions") |
| `04D3` | `Ai_GetControllerCharacter` | A = controller 0-2 -> X = its character record via `$D9+n` (0 if none) |
| `0502` | `Ai_FacingToDirection` | `$0010` 0/1/2/other -> 8/4/1/2 |
| `0526` | `Ai_IsActiveOnScreen` | `$0000` = 1, x < 256, y - height < 224 |
| `054A` | `Ai_IsValidOther` | `0526`, not the running record, `$0190 & $8460` = 0 |
| `058B` / `0598` | `Ai_IsValidMonster` / `Ai_IsValidSpecial` | `054A` and type < `$80` / >= `$83` |
| `057E` | (unreferenced) | `0526` and type < `$80` |
| `05A5` / `05BA` | `Ai_GetTargetA` / `Ai_GetTargetB` | slot `$01AC` / `$01AD` -> X = record, Z = valid |
| `05CF` | `Ai_RecordToSlot` | (X - `$E000`) / `$200` |
| `06C5` ... `0D7A` (the `jnfind` workers) | `Ai_FindPartyInColumn`, `Ai_FindPartyInRow`, `Ai_FindPartyAtDistance1`, ... | loop over a group with `054A`/`058B`/`0598` and a `0358`/`0404` test; return slot or `$FF`. Group and test per opcode in the format doc |
| `0D33` | `Ai_CountActiveMonsters` | counts `0526`-active records in slots 3-5 |
| `1660` | `Ai_CallC0003C` | `JSL C0:003C` with DBR = `$7E` (used by `op_FC`) |
| `16F4` | `Ai_RandomUpTo` | random 0..operand (rejects values above) |
| `1E16` | `Ai_CallC0001B` | `JSL C0:001B` (used by `act_44`) |
| `1E2C` | `Ai_CheckActionCost` | `$0186` - byte 0 of record (operand 2) of `D0:2ADF`, 64-byte records |
| `1FB3` | `Ai_CallC00024` | `JSL C0:0024` (used by `op_61`) |
| `1FEB` | `Ai_GetObjectOperand` | object selector + offset -> X (format doc, "Operands") |

### AI opcode handlers (bank `C1`)

Every handler address with its opcode(s) and source form is in the opcode tables of
[`ai-scripts.md`](../formats/ai-scripts.md). Proposed names follow the mnemonic:
`Ai_Op` + CamelCase of the source form, e.g. `0645` `Ai_OpJnzC0`, `1741` `Ai_OpJneC0`,
`2042` `Ai_OpJvset`, `08AC` `Ai_OpJnfindPartyD1`, `1195` `Ai_OpJnotTargetAD1`, `131F`
`Ai_OpSetaPartyD1`, `19FE` `Ai_OpActC1ToTargetA`, `1C8E` `Ai_OpActC1`, `1E47` `Ai_OpAct44`,
`214D` `Ai_OpJstill`, `2183` `Ai_OpMark`, `1673` `Ai_OpFC`. Handlers with identical code
(`113D`, `1153`, `1169`, `117F`) should get distinct names (`Ai_OpJnotTargetBHoriz`,
`...Horiz2`, ...).

Handler-shaped routines that no table entry uses (dead code, keep `sub_` names):
`1945`, `1970`, `199B`, `19C6` (inverted forms of `1899`-`191A`). `C1:003C-00FF` holds stale fragments of
`0100-01F0` (for example `0091-00DA` repeats `0111-015A`, shifted by `$80`), reached by
nothing.

### Object set-up interpreter (bank `C2`)

| Address | Proposed name | Evidence |
|---|---|---|
| `0000` / `0040` | `Setup_RunMapObjectsFar` / `Setup_RunMapObjects` | runs `setup_common`, then `start[type - $54]` for each map object of type `$57-$7F` whose flag condition holds |
| `0012` / `019E` | `Setup_RunPhase2Far` / `Setup_RunPhase2` | runs `phase2[$0FA2 - $54]`, `01E3`, `JSL DB:F900` |
| `01E3` | `Palette_ReloadRemembered` | `26AC` for every non-zero id in `$033F-$034E` |
| `21B7` | `Setup_RunScript` | A = address in bank `C1`; loop until `$FF` |
| `21D2` | `Setup_Dispatch` | `JMP ($21DA,X)` |
| `21DA` | `Setup_OpcodeHandlers` | 31 words |
| `2218` | `Setup_OpLoadPalette` | opcodes `00`, `01` |
| `222A`, `223C` | `Setup_OpNop` | `RTS` (opcodes `02 03`, `05 06`) |
| `222B` | `Setup_OpSpawn` | `0D53` with Y = flags, X = handler |
| `223D` | `Setup_OpClearObjects` | `JMP 0CEA` |
| `2240` | `Setup_OpSound` | `JMP 30C2` |
| `2249` | `Setup_OpUnpackRam` | `JMP 24C3` (opcodes `09-11`) |
| `2252` | `Setup_OpUnpackVram` | `JMP 2534` |
| `225B` | `Setup_OpPoke` | `STA ($33)` |
| `226C`, `2275` | `Setup_OpNopWord` | `JMP 272C` (an `RTS`) |
| `227E` | `Setup_OpSpawnMain` | `0D53`, `2293` |
| `2293` | `Setup_InitMainObject` | fields from the map object record `7E:C800 + $0FA6`, `JSL C0:003F`, `2309` |
| `2309` | `Setup_LoadPaletteList` | pairs from `CA:BE00[$0FA2 - $54]` (bank `C1`) |
| `234B` | `Setup_OpClearBgMap` | `7F:BC00` and VRAM `$3800` filled with `$0300` |
| `238A` | `Setup_OpClearEC00` | DMA zero to `7E:EC00` and `7E:0E60` |
| `23DA` | `Setup_OpSpawnMainRecord` | `3438`, `2293` |
| `23E7` | `Setup_OpUnpackVramHigh` | `JMP 25AD` |
| `23F0` | `Setup_OpClearVram` | zero `7F:BC00` and VRAM `$0000-$7FFF` |
| `2459` | `Setup_OpRun` | `STA $33 / JMP ($0233)` |
| `2464` / `246D` | `Setup_OpUnpackLzVram` / `Setup_OpUnpackLzVramHigh` | `JMP 2614` / `JMP 2660` |
| `0D53` | `Object_Allocate` | first free of 9 busy bytes `$0E60+` (from 3 when Y bit 13), record `7E:E600 + $200n`, `$008E` = X, `$0098` = Y, returns A = n, carry set when full |
| `0CEA` | `Object_ClearAll` | DMA zero fills (format doc, opcode `07`) |
| `26AC` | `Palette_LoadToBuffer` | A = id, X = row: 32 bytes from bank `C2` at `D0:BB24[id]` to `7E:0600 + 32 * row`; `$033F + row` = id |
| `3438` | `Object_SpawnFromRecord` | allocates with handler `34D8`, copies 12 words of the 26-byte record `D0:BC34[A]` (bank `C2`) into `$0070 $00B4-$00BE $0076 $00A7 $0078 $0062 $004C` |
| `30C2` | `Sound_PlayCommand1` | `$1E00-$1E03` = 1, A low, 4, `$0F`; `JSL C3:0004` |
| `0E6A` | `Setup_CopyBlock02CB` | copies `$4D` bytes from `C1:[$02CB]` to `7E:0F55` |

## 2. RAM

### AI fields of an object record (`7E:E000 + $200 * slot`, Y = record, DBR = `$7E`)

| Offset | Size | Meaning |
|---|---|---|
| `$0000` | 1 | 1 = active (tested by `0526`) |
| `$0006` / `$0007` | 1 / 1 | velocity x / y (signs used by `act_c1 moving`) |
| `$0010` | 1 | facing 0-3 (`0502`) |
| `$0011`, `$001C` | 1, 1 | tested by `2457` (2 and 0) |
| `$0020` | 2 | screen x |
| `$0022` | 2 | screen y; `$0022 - $0045` is the y used for distances |
| `$0045` | 1 | height |
| `$0060` | 1 | `$E0` blocks `act_44` |
| `$0140` | 1 | action state (`act_*`); `$C1`, `$40`, `$43`, `$44`, `$81`, `$82`, `$C0`, 1-7 seen |
| `$0141-$0143` | 3 | action parameters |
| `$0144` | 2 | script position (offset from `D0:4F15`) |
| `$0146` / `$0147` | 1 / 1 | counters c0/c1 and c2/c3 (nibbles) |
| `$0148` / `$014A` | 2 / 2 | `mark` position (x, y - height) |
| `$014C` | 1 | flags: bit 0 (`act_06`/`act_07`/`act_02_clear`), bit 1 (`2457`) |
| `$014D` | 1 | copy of `$0140` after the frame's steps |
| `$014E` | 1 | cleared by start/restart |
| `$014F` | 1 | call depth |
| `$0150-$016F` | 32 | call stack |
| `$0170` | 1 | `act_44` second operand |
| `$0176-$017A` | 5 | `act_44` target count and target list (slot + 1) |
| `$0180` | 1 | type id (index into `D0:0000`); base of the `jv*` / `v*` byte operands |
| `$0186` | 1 | compared with the cost byte of `D0:2ADF` records |
| `$0190` | 2 | status bits: `$8460` excludes a record from searches, `$C57B` (characters) lets `2457` run the script, `$5760` triggers reaction 1 at start, bit 7 reverses actions and blocks `act_44` |
| `$0191` | 1 | `& $DF` non-zero skips `op_FC` |
| `$019B` | 1 | set by `set_19b`, `act_02`; compared by `op_F2` |
| `$01AC` / `$01AD` | 1 / 1 | target A / B slot, `$FF` = none |
| `$01C0` | 1 | copied to `$019B` by `act_02` |
| `$01E3` `$01E4` `$01E8` `$01E9` | 1 each | `op_FC` |
| `$01ED` | 1 | non-zero: `act_02` forms do nothing |

Other RAM: `7E:CC7D + slot` (1 byte per character; `act_06`, `op_F2`); `7E:CA80 + $100 * c`
(per-character block reached by object selectors `$83-$FF`); `$03F0-$03FF` random
generator state (`C0:38A0`).

### Set-up interpreter (D = `$0200`, DBR = `$7E`)

| Address | Size | Meaning |
|---|---|---|
| `$0230-$0232` | 3 | script pointer (bank `$C1`) |
| `$0233-$0234` | 2 | operand / call address of `run` (`JMP ($0233)`) |
| `$02C5` | 2 | start offset into the map object records (`7E:C800`) |
| `$02C7` | 2 | copied to `$0364` |
| `$02CB` | 2 | address in bank `$C1` of a 77-byte block copied to `7E:0F55` by `C2:0E6A`; set by `poke $02CB` |
| `$033F-$034E` | 16 | palette id per colour row (reloaded by `01E3`) |
| `$0E60-$0E68` | 9 | busy bytes of the allocatable records `7E:E600-$F7FF` |
| `$0FA2` | 2 | type of the object being set up |
| `$0FA4` | 2 | palette row base, incremented per object |
| `$0FA6` | 2 | offset of its map object record |
| object `$008E` | 2 | handler routine (bank `C2`), called with M = X = 16 through `C2:0F83` (`JMP ($0276)`) |
| object `$0098` | 2 | flags from `spawn` |
| object `$0018+` | n | palette rows of the object (`2309`) |

## 3. Tracer seeds

| Seed | Entry flags | Note |
|---|---|---|
| `C1:2257` table, 256 words | handlers M8 X16, DBR `$7E`, Y = record | already traced by `core` |
| `C2:21DA` table, 31 words | handlers M16 X16, D `$0200`, DBR `$7E` | |
| `C2:56DB` | M16 X16 | object handler, `spawn_main` (2 uses) |
| `C2:41A0` | M16 X16 | object handler, `spawn` |
| `C2:415D` | M16 X16 | object handler, `spawn` (2 uses) |
| `C2:D3F9` | M16 X16 | object handler, `spawn`; not traced yet; `JMP ($D401,X)` with a 3-word table at `C2:D401` (`D407`, `D411`, `D431`) |
| `C2:44A8` | M16 X16 | object handler, `spawn_main` (2 uses) |
| `C2:7AF4` | M16 X16 | object handler, `spawn_main` (2 uses) |
| `C2:8455` | M16 X16 | object handler, `spawn_main` (2 uses) |
| `C2:8F33` | M16 X16 | object handler, `spawn_main` |
| `C2:8F20` | M16 X16 | routine called by `run` (`JMP ($0233)`, returns with `RTS`); not traced yet (core has it inside `data_C28EE8`) |
| `C2:34D8` | M16 X16 | object handler used by `C2:3438` (immediate `LDX #$34D8`) |
| `C2:37CC` table, 22 words | M16 X16 | third interpreter, see 5 |

`python tools/formats/vm/cli.py seeds` prints the code operands of the set-up scripts
with their uses.

Immediate operands that are data addresses: `C2:004F LDA #$61BA` (the set-up script
`setup_common`), and the `poke $02CB, $xxxx` values in the scripts (blocks at `C1:651A`,
`6567`, `65B4`, `6601`).

## 4. Data identified but not decoded

| Range | What | Evidence |
|---|---|---|
| `D0:0000-0FFF` bytes 0-8, 11-15 of each record | object type record fields other than the script | read by `C1:DFE8`, `D0:D48E`, `D0:D4D1`, `D0:D511`, `C0:47EC`; kept raw in `types.txt` |
| `D0:1000-` | 12-byte records | byte 0 read by `op_FC` (`C1:16A5`); also `C0:4D19`, `C0:76AA`, `C0:EA63` |
| `D0:2ADF-` | 64-byte records | byte 0 = cost compared with `$0186` (`C1:1E42`); also `C0:3F78`, `D0:CECD` |
| `D0:BA75-BABF` | stale copy of the list at `D0:BAC0` | byte-identical to most of `D0:BAC0-BB0B`; inside the claimed AI range as unreferenced bytes |
| `D0:BB24-` | palette source addresses (words, bank `C2`), 32 bytes each | `C2:26C7` |
| `D0:BC34-` | addresses (bank `C2`) of 26-byte object records | `C2:343F` |
| `C1:651A-664D` | four 77-byte blocks | copied to `7E:0F55` (`C2:0E6A`); chosen by the set-up scripts |
| `C2:D080-` and up | object records and their action tables (bank `C2`) | targets of `D0:BC34`; see 5 |

## 5. Open: a third interpreter in bank `C2`

`C2:377A` (A = action number, X = object record): if the action differs from `$007A`,
stores it, takes the word at `C2:[$0076 + 2 * action]` as a script address in bank `C2`
and runs that script at once: opcode bytes, word operands read with `LDA [$30],Y`,
dispatch `JMP ($37CC,X)` (22 handlers `C2:37F8-...`), `$FF` ends. Its only caller is
`C2:3561`, which steps through a byte list at `C2:[$00B0] + $00B2` (action numbers, `$FF`
ends). The action tables come from field `$0076` of the 26-byte records of `D0:BC34`
(e.g. records at `C2:D080`, `D658`, ... with tables at `C2:D0C9`, `D6CA`, ...), but
`$0076` is also written by other object code (`STA $0076,X` at `C2:4901`, `C2:5BD2`,
`C2:5E2B`, `C2:799C`, partly with computed values), so finding every script needs the object code first. Not decoded;
these scripts sit inside what `core` currently traces heuristically as code in
`C2:D411-FFFF`.

## 6. Notes for other agents

- `docs/formats/event-script.md` describes `CA:B57C-FF6F` as sprite frame definitions;
  `CA:BE00-BE57` inside it is the set-up palette-list table (44 words), claimed in
  `db/assets/vm.txt`. Whoever decodes the rest of that range should start after it or
  split around it.
- `db/assets/vm.txt` claims the whole object type table `D0:0000-0FFF` because its
  script field must be regenerated from labels; the other 14 bytes per record are raw
  columns in `assets/vm/ai/types.txt`, ready to be given names when their meaning is
  known.
