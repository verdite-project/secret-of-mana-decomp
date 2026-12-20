# module_e_1 — bank C1 far stubs and the AI script opcodes (`C1:0000-2257`)

Named by name-f. Proposed subsystem name: **`ai`**, files `ai/ai_ops.s` (`C1:0100-2257`, the
opcode handlers and helpers) with the interpreter core of `module_e_2` (`C1:2257-2710`) as
`ai/ai_core.s`. The far stub block `C1:0000-0100` belongs to no subsystem in particular; it can stay
at the head of `ai/ai_ops.s` (it must stay at `C1:0010`, which the reset code jumps to) or become
`bank_c1_stubs.s`.

The script language itself (opcodes, operands, branch encoding, data layout) is documented in
[`docs/formats/ai-scripts.md`](../formats/ai-scripts.md); this file describes the code.

## Public entry points

| Stub | Target | Callers |
|---|---|---|
| `Boot_ResetFar` (`C1:0010`) | `jml Boot_Reset` | reset vector code, soft reset, title return |
| `Lz_DecompressFar` (`C1:0014`) | `Lz_Decompress` | set-up opcodes `C2:2614`/`2660`, `CC:0928`, the boot program |
| `Boot_ResetToAlternateFar` (`C1:0018`) | `jml Boot_ResetToAlternate` | `C0:009B` |
| `Ai_StartFar` (`C1:0020`) | `Ai_Start` (A = type, X = actor) | object set-up, `Combat_OnRevive`, ... (8) |
| `Ai_CallReactionFar` (`C1:0024`) | `Ai_CallReaction` (A = 0-2) | combat (`C0:3F1E`, `C0:5D9D`, `C0:73E8`) |
| `Ai_RunFar` (`C1:0028`) | `Ai_Run` (X = actor) | `Ai_RunAndApplyAction` |
| `Fx_InitFieldEffectFar`, `Fx_UpdateFieldEffectFar`, `Fx_RunSpellEffectFar` (`0030-0038`) | effect engine | engine, effect code |

Everything from `C1:0100` on is reached only through `Ai_OpcodeHandlers` (`C1:2257`, module_e_2) or
from the handlers themselves.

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

## Structure (address order)

| Range | Content |
|---|---|
| `0100-0245` | flow helpers: `Ai_OpEnd`, `Ai_AdvanceAndYield`, `Ai_Advance1-4`, counter get/set, branch skip (`Ai_SkipBranchOperand`, `...At1-5`) |
| `0245-032E` | `Ai_TakeBranch` (+ `At1-5`, `At1` = `goto`), `Ai_OpCall`, `Ai_OpReturn` |
| `032E-05DA` | geometry and object tests: `Ai_GetSelfY/OtherY`, `Ai_GetDistanceClass`, `Ai_GetDirection`, `Ai_GetControllerCharacter`, `Ai_FacingToDirection`, `Ai_IsActiveOnScreen`, `Ai_IsValidOther/Monster/Special`, `Ai_GetTargetA/B`, `Ai_RecordToSlot` |
| `05DA-06C5` | counter opcodes (`inc`, `dec`, `mov`, `jnz`, `jz`) |
| `06C5-0F71` | searches: one worker per group and test (`Ai_Find<Group><Test>`, returns slot or `$FF`), each followed by its `jnfind` handler; `Ai_CountActiveMonsters`, `Ai_OpJmonstersGt` |
| `0F71-131F` | `jnot ta/tb` condition handlers |
| `131F-1657` | target setters (`Ai_OpSetTargetA/B<Group><Test>`, self / other / none) |
| `1657-19F1` | `set_19b`, `Ai_OpToggleWeapon`, `set`/`rand` counters, counter compares, `jnotslot` (and four dead inverted copies) |
| `19F1-1FEB` | actions: move family, stop, attack, act 3/6/7/40/43/82, deactivate, cast spell, change type, sound; trap trigger; `seta/setb $s` |
| `1FEB-2257` | object operand (`Ai_GetObjectOperand`) and the `jv*` / `v*` record-byte opcodes, `mark` / `jstill` / `jmoved`, `joffscreen` / `jonscreen`, `op_F2` |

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

## Original slips found in the code

- `op_64` / `op_6D` workers (`Ai_FindMonsterInColumn/InRow`) start at `actors + 6`.
- `act_44_all` (`Ai_OpCastSpellOnGroup`): the target loop never advances X; the MP / confusion /
  `$0060` tests are wired so that enough MP skips the other two.
- `act_c1 moving` (`Ai_OpMoveAlongVelocity`): `bit z:$80` instead of `bit #$80`.
- `jnot tb, horiz` exists four times (`76 78 7A 7C`) with identical code.

## Not understood

- Action states 3, 5, 6, 7, `$40`, `$43`, `$82`: the routines they lead to (`C0:B24A`, `C0:B2A7`,
  `C2:B01E`, ...) are not named yet. Act 6 / 7 look like start / release of a charged attack
  (`aiChargeLevel`, `aiFlags` bit 0) but that is not proven.
- Record field `$0060` (`$E0` blocks casting), `$01ED` (blocks the attack actions; module_b_1 sees it
  halve the hit rate), byte `$0000` (1 = active for the AI; other values written elsewhere).
- The per-character block `7E:CA80 + $100 * c` reached by object selectors `$83-$FF`.
