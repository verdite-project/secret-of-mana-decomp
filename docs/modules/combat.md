# Module `combat`

Combat as the game state sees it: the per-frame update of every actor in a fight (status timers,
pending hits, HP and MP changes, reactions), damage and hit rolls, experience, level-ups and stat
recalculation, item effects, gold, treasure chests and their traps, status effects, and the queue
of battle messages shown in the one-line window. The movement and drawing of actors are in
`actor`, spells in `magic`, monster decisions in `ai`.

## Files

| File | Range | What it holds |
|---|---|---|
| `src/combat/update.s` | `C0:3800-C0:3F69` | the far-entry table, random numbers, `Combat_UpdateActor`, status timers, confusion controls |
| `src/combat/damage.s` | `C0:4004-C0:419C` | applying HP/MP changes, hit sound, killing a monster outright |
| `src/combat/skill_exp_percent.s` | `C0:419C-C0:4203` | `Stats_SkillExpPercent` (its table `Stats_SkillExpPerLevel` is in `stats.s`) |
| `src/combat/defeat.s` | `C0:4203-C0:4358` | `Combat_OnHpZero`, `Monster_HandleDefeat`, `Combat_ForgetSlot` |
| `src/combat/stats.s` | `C0:4358-C0:4E6B` | experience, `Stats_Recalculate`, attack records, equipment pointers; the character services of the jump table: `Combat_ResetPartyState`, `Stats_ReequipPartyWeapons`, `Stats_InitCharacter` |
| `src/combat/reactions.s` | `C0:4E6B-C0:5437` | hit, miss, damage and MP-loss reactions |
| `src/combat/items.s` | `C0:5437-C0:57C9` | percent multiplication, `Item_ApplyEffect`, actor init, new game defaults |
| `src/combat/battle_messages.s` | `C0:57C9-C0:6400` | the battle message queue and its texts, `Combat_ClearTransientState` |
| `src/combat/item_use.s` | `C2:B49C-C2:B517` | `Item_BeginUseEffect`: starting the effect of an item used on a character |
| `src/combat/treasure.s` | `C8:E0B0-C8:E301` | chests: opening, drops, traps |
| `src/combat/status.s` | `C8:E301-C8:E6D4` | `Combat_ApplyStatus`: applying and resolving status effects |

## Entry points

The stubs `C0:0018-0072` of `system/far_calls_c0.s` jump to the table at `C0:3800`, which jumps to
the bodies:

| `system` stub | Table entry | Routine | Callers |
|---|---|---|---|
| `C0:0018` | `C0:3800` | `Random_NextFar` | `ai/interpreter.s`, `fx/util.s` |
| `C0:001B` | `C0:3803` | `Spell_BeginCast` (D0, `magic`) | `ringmenu`, `ai`, `object`, `bosses` |
| `C0:001E` | `C0:3806` | `Spell_HandleOrbOrManaMagic` (`magic/mp_and_mana_magic.s`) | `magic/effects.s` |
| `C0:0021` | `C0:3809` | `Combat_ResetPartyState` | `menu/sram.s` |
| `C0:0024` | `C0:380C` | `Treasure_TriggerTrap` (C8) | `ai/op_actions.s` |
| `C0:0027` | `C0:380F` | `BattleMsg_QueueAttackName` | `object/projectiles.s` |
| `C0:002A` | `C0:3812` | `Item_ApplyEffect` | `ringmenu/ring.s` |
| `C0:002D` | `C0:3815` | `Combat_UpdateActor` | `actor/combat_gate.s`, `object/records.s` |
| `C0:0030` | `C0:3818` | `Party_InitNewGame` | `menu/file_slots.s` |
| `C0:0036` | `C0:381E` | `Stats_Recalculate` | `ringmenu`, `ai/interpreter.s`, `shop` |
| `C0:0039` | `C0:3821` | `Stats_InitCharacter` | `menu/naming.s` |
| `C0:003C` | `C0:3824` | `Stats_RecalculateMonster` | `ai/op_counters.s` |
| `C0:003F` | `C0:3827` | `Stats_InitActor` | `field/spawn.s`, `object`, `bosses` |
| `C0:0045` | `C0:382D` | `Combat_InitWorkArea` | `object/records.s` |
| `C0:0054` | `C0:383C` | `Spell_HitTarget` (D0, `magic`) | `magic/missiles.s` |
| `C0:0057` | `C0:383F` | `Gold_AddOrSubtract` | `event/actor_ops.s` |
| `C0:005A` | `C0:3842` | `Stats_ReequipPartyWeapons` | event scripts (`Event_OpSystem`) |
| `C0:005D` | `C0:3845` | `BattleMsg_Update` | `field/screen_effects.s` |
| `C0:0060` | `C0:3848` | `Combat_ClearTransientState` | `field/doors.s` |
| `C0:0063` | `C0:384B` | `Stats_SkillExpPercent` | `menu/status.s` |
| `C0:0066` | `C0:384E` | `Treasure_Open` (C8) | event scripts (`Event_OpSystem`) |
| `C0:006C` | `C0:3854` | `Stats_LoadAttackRecord` | `bosses`, `object` (18 calls) |
| `C0:006F` | `C0:3857` | `Combat_KillMonster` | `bosses`, `object` |
| `C0:0072` | `C0:385A` | `Party_SaveTriggerPosition` | event scripts (`Event_OpSystem`) |

`C0:381B`, `C0:382A`, `C0:3830-3839` and `C0:3851` jump to `Combat_NoOp` (a bare RTL); the
`system` stubs that lead there are `Stub_Combat_NoOp`, `Stub_Combat_NoOpB` and `Stub_Combat_NoOpC`.

Two groups of services in bank C8:

- `Treasure_Open` and `Treasure_TriggerTrap`: chest opening, the drop, the agility trap check and
  the nine trap and orb handlers (`Treasure_TrapHandlers`, index = `Actor::reward` byte 0, set at
  death from `Treasure_TrapByLevelBand`).
- `Combat_ApplyStatus` (C8): applies `inflictStatus`, resolves conflicting statuses, sets the
  status timers, updates the displayed type (`Combat_UpdateStatusForm`) and the attack record
  (`Combat_SelectAttackRecord`), and queues the status messages.

## Calling convention

Every far entry saves D, DB and P, then sets **D = $0300, DB = $7E** (`Combat_SetActorPair`,
`Stats_SelectActor` or inline). `$0380-$03FF` is the module's work area, cleared by
`Combat_InitWorkArea`. Actors are passed as record offsets from `actors` (`7E:E000`), masked with
`$1FFF`; the code reads fields as `actors+Actor::field,x`. A is 8-bit, index 16-bit.

## What it does

- **Random numbers.** A 15-byte lagged-Fibonacci generator (`Random_Next`, state `randomState`,
  index `randomIndex`), seeded by `Combat_InitWorkArea`; `Random_Below` scales it with the
  hardware multiplier.
- **Per-frame actor update** (`Combat_UpdateActor`): hit cooldown, status timers (ticked every 4
  frames), weapon hit resolution, pending HP/MP changes applied one per frame, reactions. It
  returns one event code to the object engine (see its header).
- **Weapon hits.** `Combat_ResolvePendingHits` -> `Combat_RollHit`, `Combat_CheckSpecies`,
  `Combat_ComputeDamage` (attack, defence roll, critical or charge, barrier), `Combat_RollStatus`.
  Damage lands in `pendingDamage`; `Combat_ApplyPendingChanges` applies it.
- **Death and rewards.** `Combat_OnHpZero`, `Monster_HandleDefeat`: weapon and party experience,
  level-ups, gold, conversion into a trapped chest.
- **Stats.** `Stats_Recalculate` rebuilds every derived field from the level table, the weapon and
  armour records (`weaponRecordPtr`, `armorRecordPtrs`), bonuses and caps; monsters from their
  record or an attack record.
- **Items.** `Item_ApplyEffect` and its 13-entry handler table. `Item_BeginUseEffect` (C2) starts
  the visual effect of an item used on a character.
- **Gold.** `Gold_AddOrSubtract`, clamped to 9,999,999.
- **Battle messages.** 12 records of 30 bytes at `battleMessages` (`7E:FE00`), a ring whose head
  and tail (`battleMsgHead`, `battleMsgTail`) are in the work area. The `BattleMsg_Queue*`
  routines fill it from the strings of `Text_BattleMessages` (`C0:5E6B`) with name and number
  control codes; `BattleMsg_Update` shows them one by one through the dialogue engine
  (`textStreamPtr`, module `text`).

## RAM

- The work area `7E:0380-03FF` (`db/modules/combat/ram.txt`): `battleMsg*`, `statsSlot`,
  `statsActor`, `weaponRecordPtr`, `armorRecordPtrs`, `numberWork`, `randomIndex`, `randomState`.
  Most other names there are scoped to one routine (two-letter prefixes such as `cc...` for
  `Combat_ComputeDamage`), because the same bytes are reused by every routine.
- `battleMessages` (`7E:FE00`), `battleMessageText`, `triggerPositions`, `manaSwordPower`,
  `inventoryBody`, `inventoryAccessory`.
- The actor record `Actor` (`db/global/structs.txt`): HP, MP, status, experience, equipment.

## Data and formats

- Stat tables read by this module (weapons, armour, monsters, levels, items): `D0:0000-4C82`,
  decoded by the `tables` codec ([tables.md](../formats/tables.md)).
- Battle message strings: [text.md](../formats/text.md).
- Typed tables in the code: `Treasure_TrapByLevelBand`, `Stats_SkillExpPerLevel`,
  `Stats_AllyAttributeBonus`, `Stats_BonusValues`, `Character_StartingEquipment(Table)`,
  `Party_NewGameDefaults`, `BattleMsg_PowersOfTen`, and seven pointer tables into the message text
  (`BattleMsg_*Texts`).

## Not understood

- Why `attackRecoveryTimer` halves the hit rate and selects a "charged" damage formula;
  `effectState` bits `$E0`, `kindFlags` bits 1-3, `combatFlags` bits 0-3.
- `controllerConfigCopy` / `controllerConfig` (per-controller bytes whose bits 0-1 confusion flips),
  `aiGridCell` (per-character index into `Stats_AllyAttributeBonus`), `7E:CFFB` / `CFFC`
  (source of the damage bonus; `CFFC` also caps magic levels), RAM `$0040` bit 6.
  (`$00ED` bit 7 is `mapEntityMode`: maps with only three object slots.)
- Which scripts the event ids passed to `C1:8000` (`Stub_Event_TriggerFarResetDP`) start (orb
  entity id, `8`, `$05xx`).
- Return codes of `Combat_UpdateActor` beyond what the code shows.
