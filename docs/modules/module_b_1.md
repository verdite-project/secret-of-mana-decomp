# module_b_1 — combat, stats, items, battle messages (`C0:3800-6400`)

Named by name-c. Proposed subsystem name: **`combat`** (files `combat/combat_core.s` for
`C0:3800-47DD`, `combat/stats.s` for `C0:47DD-57C9`, `combat/battle_messages.s` for
`C0:57C9-6400`); `module_b_2` would join it as `combat/status_spells.s` (bank C8) and
`combat/spell_hit.s` (bank D0).

## Calling convention

Every far entry saves D, DB and P, then sets **D = $0300, DB = $7E** (`Combat_SetActorPair`,
`Stats_SelectActor` or inline). `$0380-$03FF` is the module's work area (`ram.txt`), cleared by
`Combat_InitWorkArea`. Actors are passed as record offsets from `actors` (`7E:E000`), masked
with `$1FFF`; the code reads fields as `actors+Actor::field,x`. A is 8-bit, index 16-bit.

## Public entry points

ui_1's stubs `C0:0018-0072` jump to the table at `C0:3800`, which jumps to:

| ui_1 stub | entry | routine | callers |
|---|---|---|---|
| `0018` | `3800` | `Random_NextFar` | `module_e` (`C1:2257`, `C1:4297` files) |
| `001B` | `3803` | `Spell_BeginCast` (D0) | module C, `module_e`, `object` |
| `001E` | `3806` | `Spell_HandleOrbOrManaMagic` | `engine_c18000` |
| `0021` | `3809` | `Party_ResetCombatState` | `ui_c75000` |
| `0024` | `380C` | `Treasure_TriggerTrap` (C8) | `module_e_c1100c` |
| `0027` | `380F` | `BattleMsg_QueueAttackName` | `object_c28817` |
| `002A` | `3812` | `Item_ApplyEffect` | `module_c_c06400` |
| `002D` | `3815` | `Combat_UpdateActor` | `engine_c18000`, `object_c20000` |
| `0030` | `3818` | `Party_InitNewGame` | `ui_c75000` |
| `0036` | `381E` | `Stats_Recalculate` | module C, `module_e_c12257` |
| `0039` | `3821` | `Character_Init` | `ui_c75000` |
| `003C` | `3824` | `Stats_RecalculateMonster` | `module_e_c1100c` |
| `003F` | `3827` | `Stats_InitActor` | `engine_c0d1fe`, `object` |
| `0045` | `382D` | `Combat_InitWorkArea` | `object_c20000` |
| `0054` | `383C` | `Spell_HitTarget` (D0) | `engine_c18000` |
| `0057` | `383F` | `Gold_AddOrSubtract` | `engine_c1e40e` (event VM) |
| `005A` | `3842` | `Party_ReequipWeapons` | event VM |
| `005D` | `3845` | `BattleMsg_Update` | `engine_c2c000` |
| `0060` | `3848` | `Combat_ClearTransientState` | `engine_c0b4fe` |
| `0063` | `384B` | `Stats_SkillExpPercent` | `ui_c75ffd` |
| `0066` | `384E` | `Treasure_Open` (C8) | event VM |
| `006C` | `3854` | `Stats_LoadAttackRecord` | `object` (18 calls) |
| `006F` | `3857` | `Combat_KillMonster` | `object` |
| `0072` | `385A` | `Party_SaveTriggerPosition` | event VM |

`C0:381B`, `382A`, `3830-3839`, `3851` jump to a bare RTL (`Combat_NoOp`).

## What it does

- **Random numbers**: 15-byte lagged-Fibonacci generator (`Random_Next`), seeded by
  `Combat_InitWorkArea`; `Random_Below` scales it with the multiplier.
- **Per-frame actor update** (`Combat_UpdateActor`): hit cooldown, status timers (ticked every
  4 frames), weapon hit resolution, pending HP/MP changes applied one per frame, reactions; it
  returns one event code to the object engine (see its header).
- **Weapon hits**: `Combat_ResolvePendingHits` -> `Combat_RollHit`, `Combat_CheckSpecies`,
  `Combat_ComputeDamage` (attack, defence roll, critical / charge, barrier), `Combat_RollStatus`.
  Damage lands in `pendingDamage`; `Combat_ApplyPendingChanges` applies it.
- **Death and rewards**: `Combat_OnHpZero`, `Monster_HandleDefeat` (weapon and party
  experience, level-ups, gold, conversion to a trapped chest).
- **Stats**: `Stats_Recalculate` rebuilds every derived field from the level table, the
  weapon/armour records (`weaponRecordPtr`, `armorRecordPtrs`), bonuses and caps; monsters from
  their record or an attack record.
- **Items**: `Item_ApplyEffect` and its 13-entry handler table.
- **Gold**: `Gold_AddOrSubtract`, clamp 9,999,999.
- **Battle message queue**: 12 records of 30 bytes at `7E:FE00` (ring, head/tail in the work
  area), filled by the `BattleMsg_Queue*` routines from the strings of `Text_BattleMessages`
  (`C0:5E6B`) with name / number control codes, shown one by one by `BattleMsg_Update`
  through the dialogue engine (`textStreamPtr`).

## Data

`Treasure_TrapByLevelBand`, `Stats_SkillExpPerLevel`, `Stats_AllyAttributeBonus`,
`Stats_BonusValues`, `Character_StartingEquipment(Table)`, `Party_NewGameDefaults`,
`BattleMsg_PowersOfTen`, and seven pointer tables into the message text (`BattleMsg_*Texts`).

## Not understood

- The meaning of field `$1ED` (halves the hit rate, selects a "charged" damage formula),
  `$1FC`, field `$60` bits `$E0`, kindFlags bits 1-3, combatFlags bits 0-3.
- `7E:CC6D-CC6F` / `$00EE-$00F0` (per-controller bytes whose bits 0-1 confusion flips),
  `7E:CC7A-CC7C` (per-character index into `Stats_AllyAttributeBonus`), `7E:CFFB` / `CFFC`
  (damageBonus source; CFFC also caps magic levels), RAM `$0040` bit 6, `$00ED` bit 7.
- What `C1:8000` does with the ids it is given (orb entity id, `8`, `$05xx`).
- Return code meanings of `Combat_UpdateActor` beyond what the code shows.
