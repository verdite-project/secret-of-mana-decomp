# Module `combat`

Combat state of actors: status timers, damage, experience and stats, reactions, item effects and item use, battle messages, treasure chests, status application.

Files (ranges and contents: `docs/layout.md`):

- `src/combat/update.s` (`C0:3800-C0:3F69`): per-frame combat update of an actor, status timers, confusion controls
- `src/combat/damage.s` (`C0:3F69-C0:4358`): MP cost, orb/mana magic, applying changes, killing monsters, defeat
- `src/combat/stats.s` (`C0:4358-C0:4C28`): experience, stat recalculation, attack records, equipment pointers
- `src/combat/character.s` (`C0:4C28-C0:4E6B`): combat reset and re-equip of characters, character init
- `src/combat/reactions.s` (`C0:4E6B-C0:5437`): hit, miss, damage and MP-loss reactions
- `src/combat/items.s` (`C0:5437-C0:57C9`): percent multiplication, item effects, actor init, new game
- `src/combat/battle_messages.s` (`C0:57C9-C0:6400`): battle message queue and texts, clearing transient combat state
- `src/combat/item_use.s` (`C2:B49C-C2:B517`): starting the effect of an item used on a character
- `src/combat/treasure.s` (`C8:E0B0-C8:E301`): chests: opening, drops, traps
- `src/combat/status.s` (`C8:E301-C8:E6D4`): applying and resolving status effects

## Public entry points

system's stubs `C0:0018-0072` jump to the table at `C0:3800`, which jumps to:

| menu stub | entry | routine | callers |
|---|---|---|---|
| `0018` | `C0:3800` | `Random_NextFar` | `ai` (`C1:2257`, `C1:4297` files) |
| `001B` | `C0:3803` | `Spell_BeginCast` (D0) | module C, `ai`, `object` |
| `001E` | `C0:3806` | `Spell_HandleOrbOrManaMagic` | `magic/effects.s` |
| `0021` | `C0:3809` | `Party_ResetCombatState` | `menu/file_slots.s` |
| `0024` | `C0:380C` | `Treasure_TriggerTrap` (C8) | `ai/op_actions.s` |
| `0027` | `C0:380F` | `BattleMsg_QueueAttackName` | `object/bosses/mana_beast.s` |
| `002A` | `C0:3812` | `Item_ApplyEffect` | `ringmenu/ring.s` |
| `002D` | `C0:3815` | `Combat_UpdateActor` | `magic/effects.s`, `object/records.s` |
| `0030` | `C0:3818` | `Party_InitNewGame` | `menu/file_slots.s` |
| `0036` | `C0:381E` | `Stats_Recalculate` | module C, `ai/interpreter.s` |
| `0039` | `C0:3821` | `Character_Init` | `menu/file_slots.s` |
| `003C` | `C0:3824` | `Stats_RecalculateMonster` | `ai/op_actions.s` |
| `003F` | `C0:3827` | `Stats_InitActor` | `actor/movement.s`, `object` |
| `0045` | `C0:382D` | `Combat_InitWorkArea` | `object/records.s` |
| `0054` | `C0:383C` | `Spell_HitTarget` (D0) | `magic/effects.s` |
| `0057` | `C0:383F` | `Gold_AddOrSubtract` | `event/actor_ops.s` (event VM) |
| `005A` | `C0:3842` | `Party_ReequipWeapons` | event VM |
| `005D` | `C0:3845` | `BattleMsg_Update` | `field/screen_effects.s` |
| `0060` | `C0:3848` | `Combat_ClearTransientState` | `field/input.s` |
| `0063` | `C0:384B` | `Stats_SkillExpPercent` | `menu/status.s` |
| `0066` | `C0:384E` | `Treasure_Open` (C8) | event VM |
| `006C` | `C0:3854` | `Stats_LoadAttackRecord` | `object` (18 calls) |
| `006F` | `C0:3857` | `Combat_KillMonster` | `object` |
| `0072` | `C0:385A` | `Party_SaveTriggerPosition` | event VM |

`C0:381B`, `C0:382A`, `C0:3830-3839`, `C0:3851` jump to a bare RTL (`Combat_NoOp`).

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

## Calling convention

Every far entry saves D, DB and P, then sets **D = $0300, DB = $7E** (`Combat_SetActorPair`,
`Stats_SelectActor` or inline). `$0380-$03FF` is the module's work area (`ram.txt`), cleared by
`Combat_InitWorkArea`. Actors are passed as record offsets from `actors` (`7E:E000`), masked
with `$1FFF`; the code reads fields as `actors+Actor::field,x`. A is 8-bit, index 16-bit.

## Entry points

- `Treasure_Open` (`C0:0066`), `Treasure_TriggerTrap` (`C0:0024`): chest opening, drop, the
  agility trap check, and the nine trap / orb handlers (`Treasure_TrapHandlers`, index =
  `Actor::reward` byte 0, set at death from `Treasure_TrapByLevelBand`).
- `Combat_ApplyStatus` (JSL from combat): applies `inflictStatus`, resolves conflicting
  statuses, sets the status timers, updates the displayed type (`Combat_UpdateStatusForm`) and
  attack record (`Combat_SelectAttackRecord`), queues the status messages.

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

- `Item_BeginUseEffect`: the saved action state at `+$128-$135` and what restores it.
