# Module `ai`

The AI script interpreter and its opcode handlers, and the routine that carries out an AI action.

Files (ranges and contents: `docs/layout.md`):

- `src/ai/op_flow.s` (`C1:0100-C1:032E`): flow opcodes: end, yield, advance, branches, call/return
- `src/ai/op_tests.s` (`C1:032E-C1:06C5`): geometry and object tests, counter opcodes
- `src/ai/op_find.s` (`C1:06C5-C1:0AEC`): searches by row/column and party distance
- `src/ai/op_find_dist.s` (`C1:0AEC-C1:0F71`): searches by monster and special distance, monster count
- `src/ai/op_jnot.s` (`C1:0F71-C1:131F`): `jnot` target conditions
- `src/ai/op_target.s` (`C1:131F-C1:1657`): target setters
- `src/ai/op_counters.s` (`C1:1657-C1:19F1`): counters, compares, weapon toggle
- `src/ai/op_actions.s` (`C1:19F1-C1:1FEB`): action opcodes: move, attack, cast, change type, sound
- `src/ai/op_record.s` (`C1:1FEB-C1:2257`): object operand, record-byte opcodes, on/off-screen tests
- `src/ai/interpreter.s` (`C1:2257-C1:280F`): opcode table, step/run/start, reactions
- `src/ai/actions.s` (`C1:D942-C1:DC8F`): carrying out an AI action, applying menu results

In `C1:0100-2257`: The script language itself (opcodes, operands, branch encoding, data layout) is documented in
[`docs/formats/ai-scripts.md`](../formats/ai-scripts.md); this file describes the code.

## AI interpreter core (`C1:2257-2728`)

Format and handler semantics: [`ai-scripts.md`](../formats/ai-scripts.md), names of the
handlers in `ai`: [`handoff/vm.md`](../handoff/vm.md).

- Entries: `Ai_Start` (far `C1:0020`), `Ai_CallReaction` (far `C1:0024`), `Ai_Run` (far
  `C1:0028`, from `C1:D948`). Every routine works on `struct Actor` (Y = record, DB = `$7E`).
- `Ai_Run` normalises X to `$E000 + (X & $1FFF)`, holds characters with
  `Ai_CheckPartyControl`, then calls `Ai_Step` until a handler returns 0 (256 steps at
  most, then the script is restarted through `C1:0100`).
- Fields added to `struct Actor` in `db/global/structs.txt`: `screenY` `$22`, `height`
  `$45`, `aiScriptPos` `$144`, `aiCounters` `$146`, `aiFlags` `$14C`, `aiLastAction`
  `$14D`, `aiCallDepth` `$14F`, `aiCallStack` `$150` (16 words).
- `Ai_CommitCallDepth` (`C1:26E0`) is an `entry`: the call-depth tail of `Ai_CallReaction`.

## Structure (address order)

| Range | Content |
|---|---|
| `C1:0100-0245` | flow helpers: `Ai_OpEnd`, `Ai_AdvanceAndYield`, `Ai_Advance1-4`, counter get/set, branch skip (`Ai_SkipBranchOperand`, `...At1-5`) |
| `C1:0245-032E` | `Ai_TakeBranch` (+ `At1-5`, `At1` = `goto`), `Ai_OpCall`, `Ai_OpReturn` |
| `C1:032E-05DA` | geometry and object tests: `Ai_GetSelfY/OtherY`, `Ai_GetDistanceClass`, `Ai_GetDirection`, `Ai_GetControllerCharacter`, `Ai_FacingToDirection`, `Ai_IsActiveOnScreen`, `Ai_IsValidOther/Monster/Special`, `Ai_GetTargetA/B`, `Ai_RecordToSlot` |
| `C1:05DA-06C5` | counter opcodes (`inc`, `dec`, `mov`, `jnz`, `jz`) |
| `C1:06C5-0F71` | searches: one worker per group and test (`Ai_Find<Group><Test>`, returns slot or `$FF`), each followed by its `jnfind` handler; `Ai_CountActiveMonsters`, `Ai_OpJmonstersGt` |
| `C1:0F71-131F` | `jnot ta/tb` condition handlers |
| `C1:131F-1657` | target setters (`Ai_OpSetTargetA/B<Group><Test>`, self / other / none) |
| `C1:1657-19F1` | `set_19b`, `Ai_OpToggleWeapon`, `set`/`rand` counters, counter compares, `jnotslot` (and four dead inverted copies) |
| `C1:19F1-1FEB` | actions: move family, stop, attack, act 3/6/7/40/43/82, deactivate, cast spell, change type, sound; trap trigger; `seta/setb $s` |
| `C1:1FEB-2257` | object operand (`Ai_GetObjectOperand`) and the `jv*` / `v*` record-byte opcodes, `mark` / `jstill` / `jmoved`, `joffscreen` / `jonscreen`, `op_F2` |

## Action states (`aiAction`) as `Ai_RunAndApplyAction` carries them out

| Value | Name | Effect seen in `C1:D942` |
|---|---|---|
| 0 | - | nothing (set by `Ai_OpEnd`) |
| `$01` | `AI_ACTION_STOP` | zeroes the speeds of a moving actor |
| `$02` | `AI_ACTION_ATTACK` | `jml C0:B287`; the scripts set `attackLevel` first |
| `$03`, `$06` | - | characters only, `jml C0:B295` |
| `$04` | `AI_ACTION_DEACTIVATE` | byte 0 of the record = 0 |
| `$05` | - | `C2:A360` / palette reload (no AI opcode sets it) |
| `$07` | - | `jml C2:B01E` |
| `$40` | - | `aiActionArgs` -> `$0011`, `$001C` = `$40` |
| `$43` | - | `aiActionArgs` becomes `typeId`, record reactivated |
| `$44` | `AI_ACTION_CAST` | as `$40`, then `C1:88C7` |
| `$81` | `AI_ACTION_CHANGE_TYPE` | `aiActionArgs+1` becomes `typeId` |
| `$82` | - | ignored by `C1:D942` |
| `$C0` | `AI_ACTION_SOUND` | args -> `soundCommand` / `soundOperands`, `Sound_Command` |
| `$C1` | `AI_ACTION_MOVE` | direction -> facing, args 1 / 2 -> `$0011` / `$0062` |

## Calling convention of the handlers

`Ai_Step` calls a handler with **Y = running actor record** (`7E:E000 + $200 * slot`), DB = `$7E`,
A 8-bit, index 16-bit, and `aiScriptPos` still at the opcode. Operand bytes are read as
`Ai_Scripts + 1 + aiScriptPos,x` with X = `aiScriptPos`. The handler advances `aiScriptPos` and
returns A = 0 to end the frame (yield) or non-zero to run the next instruction.

The helpers that need locals use the frame prologue (`PHD / PHP / REP #$20 / PHB or PHX / TSC /
TCD`, or `TSC / SBC #n / TCD / TCS`): direct-page operands there are stack locals (loop counter
`$01` in every search, the result returned through `sta $0n,s`). X is the "other" record in every
geometry helper (`Ai_GetDistanceClass`, `Ai_GetDirection`, `Ai_Is*`).

Actor fields are bound by `X=`/`Y=` struct contexts in `context.txt` (ctx-b); the v* opcodes use
the `Actor:stats` view. The overrides left in `operands.txt` are constants (`AI_*`, `.sizeof(Actor)`,
`.loword(actors)`) and a few deliberately numeric fields (`$0000` compared with 1, `$01ED`, `$0060`).

## Data and state

- Actor fields used: `aiAction`, `aiActionArgs`, `aiScriptPos`, `aiCounters`, `aiMarkX` / `aiMarkY`
  (added here), `aiFlags` (bit 0: set by act_06, cleared by act_07 and act_02_clear), `aiCallDepth`,
  `aiCallStack`, `aiTargetA` / `aiTargetB`, the spell fields (`spellId`, `spellTargetCount`,
  `spellTargets`) for the cast actions, `attackLevel` for the attack actions, `weaponType` /
  `attackRecord` / `weapon` / `weaponAlt` for `Ai_OpToggleWeapon`, `status`, `mp`, `typeId`,
  `screenX`, `screenY`, `height`, `xSpeed` / `ySpeed`, `facing`.
- `aiChargeLevel` (`7E:CC7D`, 3 bytes, one per character; `ram.txt`).
- Constants (`consts.txt`): `AI_DIST_*` distance classes, `AI_DIR_*` direction bits, `AI_ACTION_*`
  for the action states whose effect `Ai_RunAndApplyAction` (`C1:D942`) shows.

## Original slips found in the code

- `op_64` / `op_6D` workers (`Ai_FindMonsterInColumn/InRow`) start at `actors + 6`.
- `act_44_all` (`Ai_OpCastSpellOnGroup`): the target loop never advances X; the MP / confusion /
  `$0060` tests are wired so that enough MP skips the other two.
- `act_c1 moving` (`Ai_OpMoveAlongVelocity`): `bit z:$80` instead of `bit #$80`.
- `jnot tb, horiz` exists four times (`76 78 7A 7C`) with identical code.

## Bugs noted

- `C1:DADC`: `rts` inside `Ai_RunAndApplyAction`, which is entered with `jsl` (action
  `$C0` path) — would return to the wrong address if taken.
- `C1:D503`: loads Y from `$E10C,x` and then reads `screenX,x` again; probably meant
  `,y` (the pan is always the acting actor's).

## Not understood

- Action states 3, 5, 6, 7, `$40`, `$43`, `$82`: the routines they lead to (`C0:B24A`, `C0:B2A7`,
  `C2:B01E`, ...) are not named yet. Act 6 / 7 look like start / release of a charged attack
  (`aiChargeLevel`, `aiFlags` bit 0) but that is not proven.
- Record field `$0060` (`$E0` blocks casting), `$01ED` (blocks the attack actions; combat sees it
  halve the hit rate), byte `$0000` (1 = active for the AI; other values written elsewhere).
- The per-character block `7E:CA80 + $100 * c` reached by object selectors `$83-$FF`.
