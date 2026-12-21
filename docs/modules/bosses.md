# Module `bosses`

The boss handlers of the set-up object engine, one file per boss (`src/bosses/`), and the bosses'
data: their scripted-object records and action lists (`records_mantis_kilroy.s`, `records.s`) and
the constant pool of their routines (`constant_pool.s`, bank DC). The handlers are
the routines a boss's record and action lists install: choosing idle, attack and hit lists, the
move, step and end-test routines of single actions, death sequences, and the handlers of the
parts, shots and effects that a boss spawns. The engine that runs them, the records and the
action-script machinery are in [object.md](object.md); the action lists and scripts are data
([action-scripts.md](../formats/action-scripts.md)).

## Files

| File | Range | What it holds |
|---|---|---|
| `src/bosses/mantis_ant.s` | `C2:3D48-C2:3F78` | Mantis Ant, its homing shot |
| `src/bosses/kilroy.s` | `C2:3F78-C2:41F8` | Kilroy, colour rotate and blink tasks |
| `src/bosses/kettle_kin.s` | `C2:41F8-C2:42E1` | Kettle Kin |
| `src/bosses/minotaur.s` | `C2:42E1-C2:44A8` | Minotaur, glow helpers |
| `src/bosses/tropicallo.s` | `C2:44A8-C2:4AFB` | Tropicallo |
| `src/bosses/brambler.s` | `C2:4AFB-C2:4F7D` | Brambler and its growing vines |
| `src/bosses/tropicallo_shot.s` | `C2:4F7D-C2:5150` | Tropicallo's shot and blinker |
| `src/bosses/aegagropilon.s` | `C2:5150-C2:53F1` | Aegagropilon (a monster with its own behaviour code) |
| `src/bosses/spikey_tiger.s` | `C2:53F1-C2:56DB` | Spikey Tiger, movement helpers |
| `src/bosses/jabberwocky.s` | `C2:56DB-C2:5FE0` | Jabberwocky and its heads |
| `src/bosses/biting_lizard.s` | `C2:5FE0-C2:62B8` | Biting Lizard |
| `src/bosses/gigas.s` | `C2:62B8-C2:6501` | Frost Gigas and its orb |
| `src/bosses/hexas.s` | `C2:6501-C2:66A0` | Hexas |
| `src/bosses/spring_beak.s` | `C2:66A0-C2:6B1B` | Spring Beak |
| `src/bosses/vampire.s` | `C2:6B1B-C2:6DE7` | Vampire |
| `src/bosses/dark_lich.s` | `C2:6DE7-C2:70B3` | Dark Lich |
| `src/bosses/mech_rider.s` | `C2:70B3-C2:74F9` | Mech Rider |
| `src/bosses/great_viper.s` | `C2:74F9-C2:7AF4` | Great Viper and its segments |
| `src/bosses/wall_face.s` | `C2:7AF4-C2:8455` | Wall Face (Doom's Wall): eyes, casters, overlay |
| `src/bosses/lime_slime.s` | `C2:8455-C2:8AFC` | Lime Slime |
| `src/bosses/dragon.s` | `C2:8AFC-C2:8F20` | dragons |
| `src/bosses/mana_beast.s` | `C2:8F20-C2:98DA` | Mana Beast |
| `src/bosses/records_mantis_kilroy.s` | `C2:D077-C2:D3F9` | Mantis Ant's and Kilroy's scripted-object records, lists, action tables and scripts (runs as bank 02) |
| `src/bosses/records.s` | `C2:D3F9-C2:F19C` | Kettle Kin's colour pulse task; the scripted-object records, lists, action tables and scripts of the other bosses, the dragons' last; Great Viper's quiet release, Wall Face caster and overlay tables |
| `src/bosses/constant_pool.s` | `DC:E000-DC:E800` (fixed) | the constant pool of the boss and projectile routines: action-list tables, speeds, flips, the projectile tables (fixed, like the rest of bank DC) |

All code runs as set-up object code: D = `$0200`, DB = `$7E`, X = the current record
(`setupCurObject`), M = X = 16 bits (one 8-bit stretch in `HexasPart_MatchParentFrame`).

## How the code is reached

There is no main loop here: everything is reached through words other code stores. Two kinds:

1. **Scripted-object hooks.** `SetupObj_SpawnFromRecord` (`object`) builds a boss or big monster
   from one of the 26-byte records of `ScriptedObj_Records` (`D0:BC34`). The record's routine
   words point into this module: Init, ChooseIdleList (returns an action list in A), ChooseAttack
   (carry clear + A = attack list, carry set = use the idle list), ChooseHitList, OnDeath, and an
   optional table of extra states (`BossObject::extraStates`, used for states >= 4, the death
   sequence). The action lists then install more routines from this module through action ops 2 /
   3 / 4 / 16: move routines (`actionHandler`), step routines (`actionStepRoutine`), end tests
   (`actionEndTest`, carry set = action over) and plain calls. Each routine's header says which
   role it has.
2. **Handlers of helper records** (`updateHandler`, state tables): the parts, shots and effects
   that the bosses spawn with `SetupObj_Allocate` (`<Boss>Part_Update`, `<Boss>Shot_Update`, ...),
   and the Jabberwocky / Hydra, which is a hand-written handler, not a scripted object.

`BossObject::mode` (`$7E`) is the per-boss state word: list-set number, flag bits, or an angle;
the action lists poke it (op `$11`). The list immediates are symbolic
(`lda #.loword(Mantis_IdleList06)`), so the lists follow a relocation.

## Who is who

The creature is the monster type of the map entity whose set-up script spawns the handler or
record (`assets/vm/setup/scripts.oss`; `poke $0304` gives `spawnParam`); the name is the type's
monster name string (string `$8CF + type`). Map numbers are the maps that place the type (maps
codec listing).

| Record / handler | Type, spawnParam: name | Maps | Routines |
|---|---|---|---|
| r3 | `$5E`,0 Frost Gigas; `$74`,1 Fire Gigas; `$7D`,2 Thunder Gigas | 16C, 1EF, 0E2 | `Gigas_*`, `GigasOrb_*` |
| r4 | `$62`,0 Vampire; `$78`,1 Buffy | 198, 0F4 | `Vampire_*`, `VampireShot_*`, `VampireEffect_*` |
| r5 | `$71`,0 Tonpole; `$7A`,0 Biting Lizard; `$5F`,1 Snap Dragon | 115/169, none (the Tonpole grows into it), 1AE | `BitingLizard_*` |
| r7 | `$60`,0 / `$64`,1 / `$72`,2 Mech Rider (three fights) | 154, 064, 0ED | `MechRider_*`, `MechRiderShot_*` |
| r8 | `$79` Dark Lich | 0F5/0F6 | `DarkLich_*`, `DarkLichPart_*` |
| r9 | `$6F` Hexas | 1A2 | `Hexas_*`, `HexasPart_*` |
| r10 | `$69`,0 Great Viper; `$7B`,1 Dragon Worm | 145, 0CC | `GreatViper_*`, `GreatViperSegment_*`, `GreatViperTail_*` |
| r12 | `$5B`,0 Spikey Tiger; `$6B`,1 Blue Spike | 136, 06F | `SpikeyTiger_*` |
| r13 | `$5D`,0 Spring Beak; `$76`,1 Axe Beak | 03C, 0D5 | `SpringBeak_*`, `SpringBeakPart_*` |
| r14 | `$6E` Aegagropilon | 0EE | `Aegagropilon_*`, `AegagropilonPart_*` (code in `bosses/aegagropilon.s`) |
| `Jabberwocky_Start` (`C2:56DB`) | `$5C`,0 Jabberwocky; `$6D`,1 Hydra | 08F, 1B2 | `Jabberwocky_*`, `JabberHead_*` |
| Tropicallo | (its shot's state routines and palette blinker) | | `TropicalloShot_*`, `TropicalloBlink_*` |

Wall Face, Lime Slime, the dragons and the Mana Beast are listed in
[object.md](object.md#boss-identification). Record 5 starts as the Tonpole: at half HP its idle
list switches mode 0 -> 1 and an action call (`BitingLizard_LoadLizardStats`) re-initialises its
stats as type `$7A`, the Biting Lizard; the routines are named after that grown form. A handler
shared by several types is named after one.

## Behaviour notes

- **Jabberwocky / Hydra.** `Jabberwocky_Start` spawns a shadow and two head records
  (`struct JabberHead`). The body (`struct Jabberwocky`) only decides and orders: it writes a
  command (`JABBERHEAD_*`) into a head's `command` field; the head's `JabberHead_TakeCommand`
  switches its handler through `JabberHead_CommandHandlers` (lunge, return, recoil, wither, die,
  idle). Each head keeps a 16-entry history of 4 neck joints at `jabberNeckHistory` (`7E:F500`)
  `+ $200 * headIndex` and draws neck and head as a 6-piece sprite list (`struct PieceList` /
  `SpritePiece`). Every time HP falls to `hpThreshold` (set to HP - hpMax / 2 for the Jabberwocky,
  HP - hpMax / 6 for the Hydra) a head withers; Hydra heads regrow after `$40` frames, Jabberwocky
  heads only after 65535.
- **Great Viper.** The segments trail their leader five moves behind through a path queue and pass
  a signal word down a 3-stage delay line; `$FFFF` makes each segment play its hurt script in
  turn. The segment state tables `GreatViperSegment_States` / `GreatViperTail_States`
  (`C2:77AF` / `77C7`) point at the state routines from `GreatViperTail_Start` (`C2:7802`) on.
- **Wall Face.** The wall gives turns to wall / left eye / right eye in order, skipping dead parts.
  An eye's turn is an order word (`WallFace::eyeOrder`) carried out by its caster (projectile kinds
  `$0A $10 $17`, spells 6 Freeze, 8 Energy Absorb, `$13` Thunderbolt, `$0B` Cure Water on the wall;
  names from `assets/tables/spells.tsv`). The wall casts spell `$21` (Revivifier,
  `WallFace_ReviveEye`) on a dead eye (the eye returns to life when its status clears). With both
  eyes dead Wall Face advances; at `mapY >= $118` the characters' HP is set to 0. Doom's Wall fires
  projectile kinds 28 / 30 instead.
- **Lime Slime** changes element after each blob (absorb and element word from
  `LimeSlime_Elements`, colour row 13, sound `$86`); its Mode 7 body grows as HP falls. Dread Slime
  shrinks, and casts back a spell id found in byte `+$0A` (`LimeSlime_CounterSpells`; the writer is
  outside this module).
- **Mana Beast** states (index: routine): 0 Start -> 8 StartFlyIn -> 1 ZoomOutOfView -> 2
  WaitTurnAnim -> 3 StartDive -> 4 DiveAtParty (hits all) -> 9 RecoverFromDive -> 10 StartFall -> 5
  ShrinkAway (hits all) -> 14 ShowRisingForm -> 6 DescendFromTop / 13 AscendFromBottom -> 11 Hover
  (spells) -> 12 ShrinkToRise -> 15 ShowFlyByForm -> 7 FlyAcross -> 17 RestartFlyIn -> 1 ...;
  death: 11 -> 18 CheckDefeated -> 19 DeathBurst -> 16 FinalZoom (frees). State 20 is not reached by
  the code read. The Mode 7 matrix is written to `setupMode7Matrix` by `ManaBeast_UpdateMatrix(XY)`.

## Structures and RAM

`db/modules/bosses/structs.txt`: `Jabberwocky`, `JabberHead`, `PieceList`, `SpritePiece`,
`ViperSegment`, `WallFaceEye`, `WallFaceCaster`, `WallFaceOverlay`, `LimeSlime`, `LimeSlimeBody`,
`LimeSlimeBlob`, `LimeSlimeFlash`, `Dragon`, `DragonPart`, `ManaBeast`; `WallFace`, `BossObject`
and `SetupObject` are in `db/global/structs.txt`. All are bound through `X=` / `Y=` context lists
(`X=ManaBeast|SetupObject|Actor`); the few operand overrides left are record fields read through a
struct order the context cannot give. RAM: `db/modules/bosses/ram.txt` (`jabberNeckHistory`,
`setupMode7Matrix`, ...).

## Code map

- `BitingLizard_IdleListRoutines` (`C2:6053`, record 5's idle-list table) had been decoded as code
  by a heuristic seed at `C2:6057`: `notcode C2:6057-C2:6059` + `tablelen C2:6050 3`.
- Typed tables: the state tables of every helper handler, the mode / `spawnParam` dispatch tables,
  the head command table (overlapping the body's death-state table), and the data in `data.txt`.
- Seeds: t2 for code reached only through tables (`C2:6B1B`, `70B3`, `76E3`, `77A7` / `77BF` with
  the right 16-bit widths); t1 for `SpikeyTiger_LandBelowHeight32` (`C2:56C3`) and for 56 entries
  executed in the coverage runs (`trace.txt`, all M = X = 16-bit, D = `$0200`, DB = `$7E`).

## Run-time coverage

The forced emulator runs (party kept alive, boss maps entered by warping) executed most of the
module. Not reached: the Mana Beast's death sequence (`ManaBeast_FinalZoom`, `_DeathBurst`,
`_StartDeath`, `_TriggerDefeatEvent`), Mech Rider's shot (`MechRider_SpawnShot`,
`MechRiderShot_*`), `WallFace_PushCharacters`, `DoomsWall_FireShot`, the pull and drop projectiles,
`Aegagropilon_SwallowTarget` / `_ReleaseTarget`, `Mantis_SpawnHomingShot` / `HomingShot_*`, and
Tropicallo's blink (`Tropicallo_SpawnBlink` -> `TropicalloBlink_Update`). These are reached from
record words and state tables that exist in the data; the triggering conditions did not occur.
39 action lists that nothing reads are named `Unused_<Boss>_ListNN`.

## Not understood

- `SetupObj_TestEntityOffsetHigh` (`C2:36B8`, wraps `SetupObj_TakeEntityOffsetHigh`; used as an end
  test); stray RTS bytes inside `Mantis_ChooseAttackMetal` (`C2:3E26`) and `Minotaur_ChooseAttack`
  (`C2:4411`).
- The Mantis companion object (`MantisProp_*`, waits until bit 0 of event flag byte `$FF` is clear) and Tropicallo's
  frame pieces 3-4 (`Tropicallo_*Pieces*`) are named by what the code does; what they show in the
  game was not checked.
- Actor bytes written through `Actor` field names that do not describe their use here: `+$0A`
  (`moveTimer`; Dread Slime counter spell; `WallFace_PushCharacters` writes 5 there), `+$92`
  (`framePieces+2`, `$3000` in the eye start), `+$46` / `+$47` / `+$74` (`height+1`,
  `colorCycle2Delay`, `typeRecord+4`, cleared by the eye start and by `Brambler_Start`).
- The head's params+4 word that feeds the Great Viper signal line.
- Spell ids are numbers in the code (no spell table names applied).
