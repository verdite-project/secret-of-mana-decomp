# Names and corrections proposed by name-f (module_e_1)

Static analysis only; nothing was run.

## For `docs/formats/ai-scripts.md` (vm) — corrections

| Opcode | Doc says | Code shows |
|---|---|---|
| `EA` `act_44_all` | targets = every valid record of target B's group | the loop at `C1:1ECF` / `C1:1EE6` never advances X: it tests the group's first record (slot 3, or slot 0) three times, so the target list is all three slots of the group or empty. Also: with enough MP the confusion / `$0060` tests are skipped; without enough MP the cast still goes ahead unless one of them fails. Target B need not be valid |
| `E9` / `EA` | `$0190.7` blocks act_44 | bit 7 of `status` is `STATUS_CONFUSED` |
| `E9` / `EA` | cost byte of the 64-byte record b of `D0:2ADF` | `D0:2ADF` = `Stats_Spells + $3F`, the MP cost of spell b; b goes to `spellId`, the targets to `spellTargets`, then `Spell_BeginCast` (`C0:001B`). act_44 is "cast spell" |
| `61` `op_61` | `JSL C0:0024` | `C0:0024` is `Treasure_TriggerTrap`; X = target A record (validity not checked) |
| `FC` `op_FC` | ORs byte 0 of 12-byte record of `D0:1000` | `D0:1000` is `Stats_Weapons`; the opcode swaps `weapon` / `weaponAlt` (`weaponType` bit 7, `attackRecord`) and calls `Stats_RecalculateMonster`; the skip test is `status` high byte & `$DF` (any status bit except poisoned) |
| `F9` / `FB` / `E8` / `FA` | `$019B` | `attackLevel` (damage-formula level term); act_02 copies `weaponLevels` byte 0 (`$01C0`, monster weapon level) into it |
| `F2` `op_F2`, `F3` `act_06` | `7E:CC7D + slot` | named `aiChargeLevel` here; capped at `weaponLevel` by `C0:7A3x`, set by the menu `C7:6C1x` |
| `64` / `6D` | "probably a typo for `$E600`" | agreed: the loop uses the monster test (`C1:058B`), so it was meant for slots 3-5 |
| `EB` `act_c0` | `$0143` = clamp(...) | it is the sound pan: `Ai_RunAndApplyAction` sends action `$C0` args to `soundCommand` / `soundOperands` |

Action states: see the table in `docs/modules/module_e_1.md` (from `Ai_RunAndApplyAction`, `C1:D942`).

## module_e_2 (name-d, finished)

- `C1:24D7 Ai_ReverseActionDirection`: the test bit (`status` bit 7) is `STATUS_CONFUSED`; the header
  could say "when the actor is confused".
- `C1:2534 Ai_SetFacingMoveAction`: called by the cast opcodes when the cast is refused.

## engine_2 / engine_7 / engine_4 (targets of the action states)

| Address | Note |
|---|---|
| `C0:B287` | entered for `AI_ACTION_ATTACK` (`$02`) |
| `C0:B295` | entered for action states 3 and 6 (characters only) |
| `C2:B01E` | entered for action state 7 |
| `C1:88C7` | entered for `AI_ACTION_CAST` (`$44`) after the `$40` set-up |

## Coordinator

- `aiChargeLevel` (`7E:CC7D`, 3) is in `module_e_1/ram.txt` but also used by `module_c` (`C0:7A3x`)
  and `ui_2` (`C7:6C1x`, `C7:6CEx`): candidate for `db/global/ram.txt`.
- Added to `struct Actor` in `db/global/structs.txt`: `$148 aiMarkX`, `$14A aiMarkY`.
- The `STATUS_*` constants used here live in `module_b_1/consts.txt`; candidates for global.
