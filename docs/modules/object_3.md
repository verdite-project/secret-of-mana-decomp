# Module object_3 (C2:4FEB-C2:7802): boss and monster behaviours

Files: `object/object_c24feb.s`, `object/object_c25fe0.s`, `object/object_c26fe9.s`.
Database: `db/modules/object_3/` (named by name-o, 2026-12-20).

All code runs as set-up object code (docs/modules/object_1.md): D = `$0200`, DB = `$7E`,
X = the current record (`setupCurObject`), M = X = 16 bits (one 8-bit stretch in
`HexasPart_MatchParentFrame`). There is no main loop here: everything is reached through
words other code stores. Two kinds:

1. **Scripted-object hooks.** `SetupObj_SpawnFromRecord` (object_2) builds a boss / big monster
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
| object_2 Tropicallo | (Tropicallo's shot state routines and palette blinker) | | `TropicalloShot_*`, `TropicalloBlink_*` |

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

## Code map

- `C2:6053` (record 5 idle-list table) was decoded as code by the heuristic seed at C2:6057:
  `notcode C2:6057-C2:6059` + `tablelen C2:6050 3`. The automatic seed (seeds.auto.txt:55) now
  warns; it can be dropped.
- Tables typed: state tables of every helper handler, the mode / spawnParam dispatch tables, the
  head command table (overlapping the body's death-state table), and the data in `data.txt`.
- Seeds: t2 for code reached only through tables (C2:6B1B, 70B3, 76E3, 77A7/77BF with the right
  16-bit widths); t1 for C2:56C3 and for 56 entries executed in the coverage runs
  (`trace.txt`, all M = X = 16-bit, D = $0200, DB = $7E).
- C2:77AF / C2:77C7 (Great Viper segment state tables) point into object_4 (C2:7802...).

## Not covered at run time

Coverage reaches Tropicallo's shot, Spikey Tiger, record 5, Spring Beak, Vampire movement, Mech
Rider and Great Viper. The Jabberwocky, Gigas, Hexas, Dark Lich and Aegagropilon code is still
heuristic (tier 2/3) but decodes cleanly, is reached from typed tables and record words, and has
no width conflicts.

## Possible file split

By creature: `tropicallo_shot`, `aegagropilon`, `spikey_tiger` (+ movement helpers),
`jabberwocky`, `biting_lizard`, `gigas`, `hexas`, `spring_beak`, `vampire`, `dark_lich`,
`mech_rider`, `great_viper` (its segment states continue in object_4).
