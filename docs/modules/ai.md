# Module `ai`

The AI script interpreter: the bytecode machine that decides what monsters and the
computer-controlled characters do each frame, its 256-entry opcode table and handlers (flow,
tests, searches, target setters, counters, actions), and `Ai_RunAndApplyAction`, which carries
out the action a script chose (attack, swing, cast, move, change type, sound) and also applies
the result of a ring-menu session. The script language itself (opcodes, operands, branch
encoding, data layout) is documented in [ai-scripts.md](../formats/ai-scripts.md); this file
describes the code.

## Files

| File | Range | What it holds |
|---|---|---|
| `src/ai/op_flow.s` | `C1:0100-C1:032E` | flow opcodes: end, yield, advance, branches, call and return |
| `src/ai/op_tests.s` | `C1:032E-C1:06C5` | geometry and object tests, counter opcodes |
| `src/ai/op_find.s` | `C1:06C5-C1:0AEC` | searches by row or column and by party distance |
| `src/ai/op_find_dist.s` | `C1:0AEC-C1:0F71` | searches by monster and special distance, monster count |
| `src/ai/op_jnot.s` | `C1:0F71-C1:131F` | `jnot` target conditions |
| `src/ai/op_target.s` | `C1:131F-C1:1657` | target setters |
| `src/ai/op_weapon.s` | `C1:1657-C1:16B8` | `Ai_OpSetAttackLevelC0`, `Ai_OpToggleWeapon`, `Ai_RecalculateMonsterStats` |
| `src/ai/op_counters.s` | `C1:16B8-C1:1899` | counters: set, random, compares |
| `src/ai/op_jnot_slot_dist.s` | `C1:1899-C1:19F1` | `jnot` tests of a slot's distance (`Ai_OpJnotSlotDist*`, `Unused_Ai_OpJnotSlotOrDist*`) |
| `src/ai/op_actions.s` | `C1:19F1-C1:1FD1` | action opcodes: move, attack, cast, change type, sound, traps |
| `src/ai/op_target_slot.s` | `C1:1FD1-C1:1FEB` | `Ai_OpSetTargetASlot`, `Ai_OpSetTargetBSlot` (seta / setb with a slot operand) |
| `src/ai/op_record.s` | `C1:1FEB-C1:2257` | object operand, record-byte opcodes, on/off-screen tests |
| `src/ai/interpreter.s` | `C1:2257-C1:2800` | `Ai_OpcodeHandlers`, `Ai_Step` / `Ai_Run` / `Ai_Start`, reactions |
| `src/ai/actions.s` | `C1:D942-C1:DB6B` | `Ai_RunAndApplyAction`, `Ai_DirectionToFacing` |

In address order inside the handler files:

| Range | Content |
|---|---|
| `C1:0100-0245` | flow helpers: `Ai_OpEnd`, `Ai_AdvanceAndYield`, `Ai_Advance1-4`, counter get/set, branch skip (`Ai_SkipBranchOperand`, `...At1-5`) |
| `C1:0245-032E` | `Ai_TakeBranch` (+ `At1-5`, `At1` = `goto`), `Ai_OpCall`, `Ai_OpReturn` |
| `C1:032E-05DA` | geometry and object tests: `Ai_GetSelfY/OtherY`, `Ai_GetDistanceClass`, `Ai_GetDirection`, `Ai_GetControllerCharacter`, `Ai_FacingToDirection`, `Ai_IsActiveOnScreen`, `Ai_IsValidOther/Monster/Special`, `Ai_GetTargetA/B`, `Ai_RecordToSlot` |
| `C1:05DA-06C5` | counter opcodes (`inc`, `dec`, `mov`, `jnz`, `jz`) |
| `C1:06C5-0F71` | searches: one worker per group and test (`Ai_Find<Group><Test>`, returns a slot or `$FF`), each followed by its `jnfind` handler; `Ai_CountActiveMonsters`, `Ai_OpJmonstersGt` |
| `C1:0F71-131F` | `jnot ta/tb` condition handlers |
| `C1:131F-1657` | target setters (`Ai_OpSetTargetA/B<Group><Test>`, self / other / none) |
| `C1:1657-19F1` | `set_19b`, `Ai_OpToggleWeapon`, `set` / `rand` counters, counter compares, `jnotslot` (and four dead inverted copies, `Unused_Ai_OpJnotSlotOrDist1-8`) |
| `C1:19F1-1FEB` | actions: move family, stop, attack, act 3/6/7/40/43/82, deactivate, cast spell, change type, sound; trap trigger; `seta/setb $s` |
| `C1:1FEB-2257` | object operand (`Ai_GetObjectOperand`) and the `jv*` / `v*` record-byte opcodes, `mark` / `jstill` / `jmoved`, `joffscreen` / `jonscreen`, `op_F2` |

## Entry points

- `Ai_Start` (far `Ai_StartFar`, `C1:0020`; A = type, X = actor), `Ai_CallReaction` (far
  `Ai_CallReactionFar`; A = 0-2), `Ai_Run` (far `C1:0028`, from `Ai_RunAndApplyAction`). Every routine works
  on `struct Actor` (Y = record, DB = `$7E`).
- `Ai_Run` normalises X to `$E000 + (X & $1FFF)`, holds characters with `Ai_CheckPartyControl`,
  then calls `Ai_Step` until a handler returns 0 (256 steps at most, then `Ai_OpEnd` restarts
  the script).
- `Ai_CommitCallDepth` (`C1:26E0`) is an `entry`: the call-depth tail of `Ai_CallReaction`.
- `Field_ApplyMenuResult` (`C1:DB6B`, module `field`, after `ai/actions.s`) acts on the result of a ring-menu session ([ringmenu.md](ringmenu.md)).

## Calling convention of the handlers

`Ai_Step` calls a handler with **Y = running actor record** (`7E:E000 + $200 * slot`), DB =
`$7E`, A 8-bit, index 16-bit, and `aiScriptPos` still at the opcode. Operand bytes are read as
`Ai_Scripts + 1 + aiScriptPos,x` with X = `aiScriptPos`. The handler advances `aiScriptPos` and
returns A = 0 to end the frame (yield) or non-zero to run the next instruction.

The helpers that need locals use the frame prologue (`PHD / PHP / REP #$20 / PHB or PHX / TSC /
TCD`, or `TSC / SBC #n / TCD / TCS`): direct-page operands there are stack locals (loop counter
`$01` in every search, the result returned through `sta $0n,s`). X is the "other" record in every
geometry helper (`Ai_GetDistanceClass`, `Ai_GetDirection`, `Ai_Is*`).

Actor fields are bound by `X=` / `Y=` struct contexts in `context.txt`; the `v*` opcodes use the
`Actor:stats` view. The overrides left in `operands.txt` are constants (`AI_*`,
`.sizeof(Actor)`, `.loword(actors)`) and a few deliberately numeric operands (`$0000`).

## Action states

`aiAction` as `Ai_RunAndApplyAction` (`C1:D942`) carries it out:

| Value | Name | Effect |
|---|---|---|
| 0 | - | nothing (set by `Ai_OpEnd`) |
| `$01` | `AI_ACTION_STOP` | zeroes the speeds of a moving actor |
| `$02` | `AI_ACTION_ATTACK` | `jml Actor_StartAttackFar`; the scripts set `attackLevel` first |
| `$03`, `$06` | - | characters only, `jml Actor_StartSwingFar` |
| `$04` | `AI_ACTION_DEACTIVATE` | `slotState` = 0 and `offscreen` = 0 |
| `$05` | - | clones the actor into a free or off-screen slot (`Object_FindFreeOrOffscreenSlot`, `Object_CloneActor`), palette reload (no AI opcode sets it) |
| `$07` | - | `jml Actor_ResetAttackCharge` |
| `$40` | - | `aiActionArgs` -> `animId`, `actionKind` = `$40` (play an animation) |
| `$43` | - | a clone of the actor in a free or off-screen slot, with type `aiActionArgs` (`Object_LoadTypeRecord`) |
| `$44` | `AI_ACTION_CAST` | as `$40`, then `Spell_StartCasting` (`C1:88C7`) |
| `$81` | `AI_ACTION_CHANGE_TYPE` | `aiActionArgs+1` becomes `typeId` |
| `$41`, `$42`, `$82` | - | ignored |
| `$C0` | `AI_ACTION_SOUND` | args -> `soundCommand` / `soundOperands`, `Sound_Command` |
| `$C1` | `AI_ACTION_MOVE` | direction -> facing, args 1 / 2 -> `animId` / `aiMoveFrames`; when arg 2 is 0, `aiWaitAnimEnd` = `$80` |

## RAM and fields

- Fields of `struct Actor` (`db/global/structs.txt`) used and added here: `screenY` `$22`,
  `height` `$45`, `aiScriptPos` `$144`, `aiCounters` `$146`, `aiFlags` `$14C` (bit 0: set by
  act_06, cleared by act_07 and act_02_clear), `aiLastAction` `$14D`, `aiCallDepth` `$14F`,
  `aiCallStack` `$150` (16 words), `aiAction`, `aiActionArgs`, `aiMarkX` / `aiMarkY`, `aiTargetA` /
  `aiTargetB`; the spell fields (`spellId`, `spellTargetCount`, `spellTargets`) for the cast
  actions, `attackLevel` for the attack actions, `weaponType` / `attackRecord` / `weapon` /
  `weaponAlt` for `Ai_OpToggleWeapon`, and `status`, `mp`, `typeId`, `screenX`, `xSpeed` /
  `ySpeed`, `facing`.
- `aiChargeLevel` (`7E:CC7D`, 3 bytes, one per character; `db/modules/ai/ram.txt`).
- Constants (`consts.txt`): `AI_DIST_*` distance classes, `AI_DIR_*` direction bits,
  `AI_ACTION_*`.

## Data and formats

`Ai_Scripts` (`D0:4F15`) and the AI type table at `D0:0000` (`stat_tables.s`) are decoded by the
`vm` codec into `assets/vm/ai/`: [ai-scripts.md](../formats/ai-scripts.md). 147 of the 256
opcodes do not occur in the game's scripts, so much of this module cannot be reached from the
data (the emulator coverage of the module stayed near 53 %).

## Unused code

`C1:0080-00FF` (in `system/far_calls_c1.s`) is an older copy of `C1:0100-017F`
(`Unused_OldCopy_Ai_*`), and `C1:275A-27CB` holds more unreferenced copies. The four inverted
`jnotslot` copies are `Unused_Ai_OpJnotSlotOrDist1-8`.

## Quirks of the original

- The `op_64` / `op_6D` workers (`Ai_FindMonsterInColumn/InRow`) start at `actors + 6`.
- `act_44_all` (`Ai_OpCastSpellOnGroup`): the target loop never advances X; the MP, confusion and
  `$0060` tests are wired so that enough MP skips the other two.
- `act_c1 moving` (`Ai_OpMoveAlongVelocity`): `bit z:$80` instead of `bit #$80`.
- `jnot tb, horiz` exists four times (`76 78 7A 7C`) with identical code.
- `C1:DADC`: an `rts` inside `Ai_RunAndApplyAction`, which is entered with `jsl` (action `$C0`
  path); it would return to the wrong address if taken.
- `AnimScript_GetSoundPan` (`C1:D503`, `actor`) loads Y from `$E10C,x` and then reads `screenX,x`
  again; probably meant `,y` (the pan is always the acting actor's).

## Not understood

- Act 6 / 7 look like start / release of a charged attack (`aiChargeLevel`, `aiFlags` bit 0), but
  that is not proven.
- `effectState` value `$E0` blocks casting; `attackRecoveryTimer` blocks the attack actions
  (`combat` sees it halve the hit rate); `slotState` 1 = active for the AI (other values are
  written elsewhere).
- The block reached by object selectors `$83-$FF`: `Ai_GetObjectOperand` returns `7E:CA80 + c`
  (c = bits 9-10 of the running record's address, added as is), and the byte is read through
  `statBlock`, so it is `7E:CC00 + c + offset`.
