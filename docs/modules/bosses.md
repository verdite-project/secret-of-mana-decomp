# Module `bosses`

The boss handlers of the set-up object engine, one file per boss (src/object/bosses/).

Files (ranges and contents: `docs/layout.md`):

- `src/object/bosses/mantis_ant.s` (`C2:3D48-C2:3F78`): Mantis Ant, its homing shot
- `src/object/bosses/kilroy.s` (`C2:3F78-C2:41F8`): Kilroy, colour rotate and blink tasks
- `src/object/bosses/kettle_kin.s` (`C2:41F8-C2:42E1`): Kettle Kin
- `src/object/bosses/minotaur.s` (`C2:42E1-C2:44A8`): Minotaur, glow helpers
- `src/object/bosses/tropicallo.s` (`C2:44A8-C2:4AFB`): Tropicallo
- `src/object/bosses/brambler.s` (`C2:4AFB-C2:4F7D`): Brambler and its growing vines
- `src/object/bosses/tropicallo_shot.s` (`C2:4F7D-C2:5150`): Tropicallo's shot
- `src/object/bosses/spikey_tiger.s` (`C2:53F1-C2:56DB`): Spikey Tiger, movement helpers
- `src/object/bosses/jabberwocky.s` (`C2:56DB-C2:5FE0`): Jabberwocky and its heads
- `src/object/bosses/biting_lizard.s` (`C2:5FE0-C2:62B8`): Biting Lizard
- `src/object/bosses/gigas.s` (`C2:62B8-C2:6501`): Frost Gigas and its orb
- `src/object/bosses/hexas.s` (`C2:6501-C2:66A0`): Hexas
- `src/object/bosses/spring_beak.s` (`C2:66A0-C2:6B1B`): Spring Beak
- `src/object/bosses/vampire.s` (`C2:6B1B-C2:6DE7`): Vampire
- `src/object/bosses/dark_lich.s` (`C2:6DE7-C2:70B3`): Dark Lich
- `src/object/bosses/mech_rider.s` (`C2:70B3-C2:74F9`): Mech Rider
- `src/object/bosses/great_viper.s` (`C2:74F9-C2:7AF4`): Great Viper and its segments
- `src/object/bosses/wall_face.s` (`C2:7AF4-C2:8455`): Wall Face (Doom's Wall): eyes, casters, overlay
- `src/object/bosses/lime_slime.s` (`C2:8455-C2:8AFC`): Lime Slime
- `src/object/bosses/dragon.s` (`C2:8AFC-C2:8F20`): dragons
- `src/object/bosses/mana_beast.s` (`C2:8F20-C2:98DA`): Mana Beast

In `C2:4FEB-7802`: Files: `object/bosses/tropicallo_shot.s`, `object/bosses/spring_beak.s`, `object/bosses/mech_rider.s`.
Database: `db/modules/bosses/` (named by name-o, 2026-12-20).

All code runs as set-up object code (docs/modules/object.md): D = `$0200`, DB = `$7E`,
X = the current record (`setupCurObject`), M = X = 16 bits (one 8-bit stretch in
`HexasPart_MatchParentFrame`). There is no main loop here: everything is reached through
words other code stores. Two kinds:

1. **Scripted-object hooks.** `SetupObj_SpawnFromRecord` (object) builds a boss / big monster
   from one of the 26-byte records at D0:BC34. The record's routine words point into this module:
   Init, ChooseIdleList (returns an action list in A), ChooseAttack (carry clear + A = attack
   list, carry set = use the idle list), ChooseHitList, OnDeath, and an optional table of extra
   states (`BossObject::extraStates`, used for states >= 4, the death sequence). The action lists
   (bank DC) then install more routines from this module through action ops 2 / 3 / 4 / 16:
   move routines (`actionHandler`), step routines (`actionStepRoutine`), end tests
   (`actionEndTest`, carry set = action over) and plain calls. Most routines named
   `X_Something` without "Choose" are of that kind; each header says which role.
2. **Handlers of helper records** (`updateHandler`, state tables): the parts, shots and effects
   that the bosses spawn with `SetupObj_Allocate` (`XPart_Update`, `XShot_Update`, ...), and the
   Jabberwocky / Hydra, which is a hand-written handler, not a scripted object.

`BossObject::mode` (`$7E`; name-n's `phaseOffset`, name-o's `BossVars::mode`, merged by review-c) is the per-boss state
word: list-set number, flag bits, or an angle; the action lists poke it (op $11).

In `C2:7802-98DA`: Boss handlers of the set-up object engine (name-p), plus the data block at the top of bank
`$C2`. Every routine runs under the far entries of `C2:0000` (D = `$0200`, DB = `$7E`,
M = X = 16), X = the record (`setupCurObject`). Mechanics of handlers, states and records:
`docs/modules/object.md`; scripted objects and action scripts: `docs/formats/action-scripts.md`.

## Code map

- `C2:6053` (record 5 idle-list table) was decoded as code by the heuristic seed at C2:6057:
  `notcode C2:6057-C2:6059` + `tablelen C2:6050 3`. The automatic seed (seeds.auto.txt:55) now
  warns; it can be dropped.
- Tables typed: state tables of every helper handler, the mode / spawnParam dispatch tables, the
  head command table (overlapping the body's death-state table), and the data in `data.txt`.
- Seeds: t2 for code reached only through tables (C2:6B1B, 70B3, 76E3, 77A7/77BF with the right
  16-bit widths); t1 for C2:56C3 and for 56 entries executed in the coverage runs
  (`trace.txt`, all M = X = 16-bit, D = $0200, DB = $7E).
- C2:77AF / C2:77C7 (Great Viper segment state tables) point into bosses (C2:7802...).

## Who is who

The creature is the monster type of the map entity whose set-up script spawns the handler or
record (`assets/vm/setup/scripts.oss`; `poke $0304` gives spawnParam); the name is the type's
monster name string (event `$8CF + type` in event block ca). Map numbers: maps that place the
type (tools/formats maps listing). No external source was needed.

| Record / handler | Type, spawnParam: name | Maps | Routines |
|---|---|---|---|
| r3 | $5E,0 Frost Gigas; $74,1 Fire Gigas; $7D,2 Thunder Gigas | 16C, 1EF, 0E2 | `Gigas_*`, `GigasOrb_*` |
| r4 | $62,0 Vampire; $78,1 Buffy | 198, 0F4 | `Vampire_*`, `VampireShot_*`, `VampireEffect_*` |
| r5 | $71,0 Tonpole; $7A,0 Biting Lizard; $5F,1 Snap Dragon | 115/169, none found (the Tonpole grows into it), 1AE | `BitingLizard_*` |
| r7 | $60,0 / $64,1 / $72,2 Mech Rider (three fights) | 154, 064, 0ED | `MechRider_*`, `MechRiderShot_*` |
| r8 | $79 Dark Lich | 0F5/0F6 | `DarkLich_*`, `DarkLichPart_*` |
| r9 | $6F Hexas | 1A2 | `Hexas_*`, `HexasPart_*` |
| r10 | $69,0 Great Viper; $7B,1 Dragon Worm | 145, 0CC | `GreatViper_*`, `GreatViperSegment_*`, `GreatViperTail_*` |
| r12 | $5B,0 Spikey Tiger; $6B,1 Blue Spike | 136, 06F | `SpikeyTiger_*` |
| r13 | $5D,0 Spring Beak; $76,1 Axe Beak | 03C, 0D5 | `SpringBeak_*`, `SpringBeakPart_*` |
| r14 | $6E Aegagropilon | 0EE | `Aegagropilon_*`, `AegagropilonPart_*` |
| handler C2:56DB | $5C,0 Jabberwocky; $6D,1 Hydra | 08F, 1B2 | `Jabberwocky_*`, `JabberHead_*` |
| bosses Tropicallo | (Tropicallo's shot state routines and palette blinker) | | `TropicalloShot_*`, `TropicalloBlink_*` |

Record 5 starts as the Tonpole: at half hp its idle list switches mode 0 -> 1 and an action call
(`BitingLizard_LoadLizardStats`) re-initialises its stats as type $7A, the Biting Lizard; the
routines are named after that grown form. A handler shared by several types is named after one.

## Jabberwocky / Hydra

`Jabberwocky_Start` spawns a shadow and two head records (`struct JabberHead`). The body
(`struct Jabberwocky`) only decides and orders: it writes a command (`JABBERHEAD_*`) into a
head's `command` field; the head's `JabberHead_TakeCommand` switches its handler through
`JabberHead_CommandHandlers` (lunge, return, recoil, wither, die, idle). Each head keeps a
16-entry history of 4 neck joints at `jabberNeckHistory` (`7E:F500`) `+ $200 * headIndex` and draws neck and head
as a 6-piece sprite list (`struct PieceList` / `SpritePiece`). Every time hp falls below
`hpThreshold` (hpMax / 2 for the Jabberwocky, / 6 for the Hydra) a head withers; Hydra heads regrow
after $40 frames, Jabberwocky heads never.

## Behaviour notes

- Great Viper segments trail their leader five moves behind through a path queue and pass a
  signal word down a 3-stage delay line; `$FFFF` makes each segment play its hurt script in turn.
- Wall Face: the wall gives turns to wall / left eye / right eye in order, skipping dead parts.
  An eye's turn is an order word (`WallFace::eyeOrder`) carried out by its caster (projectile
  kinds `$0A $10 $17`, spells 6 Freeze, 8 Energy Absorb, `$13` Thunderbolt, `$0B` Cure Water on the wall; names from assets/tables/spells.tsv). The wall casts spell `$21` (Revivifier, `WallFace_ReviveEye`) on a dead
  eye (the eye returns to life when its status clears). With both eyes dead Wall Face advances;
  at `mapY >= $118` the characters' HP is set to 0. Doom's Wall instead fires kinds 28 / 30.
- Lime Slime changes element after each blob (absorb/element word from `LimeSlime_Elements`,
  colour row 13, sound `$86`); its Mode 7 body grows as HP falls. Dread Slime shrinks, and casts
  back a spell id found in byte `+$0A` (`LimeSlime_CounterSpells`; the writer is outside this module).
- Mana Beast states (index: routine): 0 Start -> 8 StartFlyIn -> 1 ZoomOutOfView -> 2 WaitTurnAnim
  -> 3 StartDive -> 4 DiveAtParty (hits all) -> 9 RecoverFromDive -> 10 StartFall -> 5 ShrinkAway
  (hits all) -> 14 ShowRisingForm -> 6 DescendFromTop / 13 AscendFromBottom -> 11 Hover (spells)
  -> 12 ShrinkToRise -> 15 ShowFlyByForm -> 7 FlyAcross -> 17 RestartFlyIn -> 1 ...; death:
  11 -> 18 CheckDefeated -> 19 DeathBurst -> 16 FinalZoom (frees). State 20 is not reached by
  the code read. The Mode 7 matrix is written to `setupMode7Matrix` by `ManaBeast_UpdateMatrix(XY)`.

## Structures

`structs.txt`: `ViperSegment`, `WallFace`, `WallFaceEye`, `WallFaceCaster`, `WallFaceOverlay`,
`LimeSlime`, `LimeSlimeBody`, `LimeSlimeBlob`, `LimeSlimeFlash`, `Dragon`, `DragonPart`,
`ManaBeast`, `Projectile`. All of them, `SetupObject` and `Actor` are bound through `X=`/`Y=`
context lists (`X=ManaBeast|SetupObject|Actor`, ctx2-b); the few operand overrides left are
record fields read through a struct order the context cannot give.

## Not understood / left automatic

- `C2:36B8` (wraps object's `SetupObj_TakeEntityOffsetHigh`; used as an end test; review-c kept both automatic), `C2:3E26` and `C2:4411` (stray RTS),
  `C2:4535` (spawns a C2:50BA child; no reference found).
- The Mantis companion object (`MantisProp_*`, waits for event flag `$FF` bit 0) and the
  Tropicallo pieces 3-4 of its frame (name-n's "limb"; review-c renamed the routines `Tropicallo_*Pieces*`) are named by what the code does; what they
  show in the game was not checked.
- Actor bytes `$46`, `$47`, `$74`, `$92` cleared by `Brambler_Start` stay numeric.
- List addresses (`lda #$D0AA` etc.) are immediates into another source file and stay numeric
  (generator limit at the time; may be solvable with the new pointer-field relocation).

## Not understood

- Actor byte `+$0A` (Dread Slime counter spell; `WallFace_PushCharacters` writes 5 there), `+$92`
  (`$3000` in the eye start), bytes `$46 $47 $74` cleared by the eye start: left raw.
- The head's params+4 word that feeds the Great Viper signal line (written in bosses).
- Spell ids are numbers only (no spell table names applied).

## Not covered at run time

Coverage reaches Tropicallo's shot, Spikey Tiger, record 5, Spring Beak, Vampire movement, Mech
Rider and Great Viper. The Jabberwocky, Gigas, Hexas, Dark Lich and Aegagropilon code is still
heuristic (tier 2/3) but decodes cleanly, is reached from typed tables and record words, and has
no width conflicts.
