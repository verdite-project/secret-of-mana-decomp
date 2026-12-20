# Names proposed by name-c (combat module) for other modules

Evidence is static (the code of module_b and its callers); nothing was run.

## ui_1 (name-b): the stub table at C0:0018-0072

Each stub `JMP`s into the combat jump table at `C0:3800`, which jumps to the routine named
here. The stubs could carry the routine's name with a `Far` suffix, or a short neutral name.

| Stub | Target | Evidence |
|---|---|---|
| `C0:0018` | `Random_NextFar` | `3800 -> 3872`: saves D/DB, D = $0300, `Random_Next`, RTL |
| `C0:001B` | `Spell_BeginCast` | `3803 -> 3862 -> D0:4D9E` |
| `C0:001E` | `Spell_HandleOrbOrManaMagic` | `3806 -> 385E -> C0:3F94` |
| `C0:0021` | `Party_ResetCombatState` | `3809 -> C0:4C28` |
| `C0:0024` | `Treasure_TriggerTrap` | `380C -> 386E -> C8:E1ED` |
| `C0:0027` | `BattleMsg_QueueAttackName` | `380F -> C0:5BCA` |
| `C0:002A` | `Item_ApplyEffect` | `3812 -> C0:54E7` |
| `C0:002D` | `Combat_UpdateActor` | `3815 -> C0:3A79` |
| `C0:0030` | `Party_InitNewGame` | `3818 -> C0:5745` |
| `C0:0033`, `C0:0042` | (no operation) | `381B`, `382A` jump to an RTL |
| `C0:0036` | `Stats_Recalculate` | `381E -> C0:4530` |
| `C0:0039` | `Character_Init` | `3821 -> C0:4D72` |
| `C0:003C` | `Stats_RecalculateMonster` | `3824 -> C0:457C` |
| `C0:003F` | `Stats_InitActor` | `3827 -> C0:55EC` |
| `C0:0045` | `Combat_InitWorkArea` | `382D -> C0:38CE` |
| `C0:0054` | `Spell_HitTarget` | `383C -> 3866 -> D0:4C82` |
| `C0:0057` | `Gold_AddOrSubtract` | `383F -> C0:39CF` |
| `C0:005A` | `Party_ReequipWeapons` | `3842 -> C0:4CB8` |
| `C0:005D` | `BattleMsg_Update` | `3845 -> C0:57C9` |
| `C0:0060` | `Combat_ClearTransientState` | `3848 -> C0:5D46` |
| `C0:0063` | `Stats_SkillExpPercent` | `384B -> C0:419C` |
| `C0:0066` | `Treasure_Open` | `384E -> 386A -> C8:E0B0` |
| `C0:0069` | (no operation) | `3851` jumps to an RTL |
| `C0:006C` | `Stats_LoadAttackRecord` | `3854 -> C0:45D6` |
| `C0:006F` | `Combat_KillMonster` | `3857 -> C0:4177` |
| `C0:0072` | `Party_SaveTriggerPosition` | `385A -> C0:3E35` |

## Other modules

| Address | Proposed | Evidence |
|---|---|---|
| `C0:6420` (module C) | (inventory add item) | `Treasure_GiveDrop` calls it with A = item id, then reads event flag `$0F` (`7E:CF0F`) as "did not fit" before queueing "won't fit" |
| `C0:6423` (module C) | (inventory add for a character) | `Character_Init` calls it with X = slot + 1 and A = each starting armour id and weapon id + $80 |
| `C1:0024` | `Ai_CallReactionFar` (as the vm hand-off) | `Combat_SendStatusReaction`, `Combat_ClearTransientState` call it with A = 1 / 2 |
| `C1:0020` (module_e) | (AI restart, far) | `Combat_OnRevive` calls it with A = $80 + slot for a character no controller drives |
| `C1:8000` (engine) | - | called with an orb's entity id (`$3E & $FFF`), with 8 after the Mana Sword is equipped, with `$05 << 8 \| orb` for a weapon orb chest; meaning not established |

## Corrections to `docs/handoff/tables.md` / `docs/formats/tables.md`

- **Monster byte `$1A`**: the high nibble goes to `$1C0` and is the weapon level
  (`Stats_GetWeaponLevel`, `C0:48E6`, reads `$1C0 & $0F` for non-characters); the low nibble
  goes to `$1C4` and is the magic level (`Spell_GetMagicLevel`, `D0:4E6E`, reads `$1C4`). The
  column names `weapon_level` (low) / `magic_level` (high) in `monsters.tsv` are swapped.
- **`$1FB` bit 7** marks a playable character (types `$80-$82`, `Stats_ClassifyActor`
  `C0:4841`), not a monster. Bit 6 marks types `$57`+ (bosses), bit 5 types `$83`+, bit 4 types
  `$55`/`$56`, bit 0 the three Shadow X.
- **`$194`** is one byte (species); `$195` is the attack element added by saber spells. The
  species check (`C0:50CA`) reads `$194` as a word against `$1A2` / `$1A0`, so it tests species
  and element together.
- `$1E0`-`$1E2`: the code treats the three armour slots alike; head / body / accessory order is
  not shown by the combat code.
- The status bits are named by the game's own messages (`C0:5DBB`, one per bit): `$0004`
  tangled, `$0008` can't move, `$0010` unconscious, `$0020` frozen, `$0040` petrified, `$0080`
  confused, `$0100` spaced out (balloon), `$0200` pygmy, `$0400` barrel, `$0800` transformed,
  `$1000` moogle, `$2000` poisoned, `$4000` engulfed, `$8000` dead.

## Possible problem in another agent's names

- None found; `actors`, `eventFlags`, `controllerCharMask`, `textStreamPtr`, `soundCommand` /
  `soundOperands` agree with what module_b does with them.
