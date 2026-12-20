# Action lists and action scripts (bank `$C2` bosses)

The third script interpreter of the game (after the event VM and the AI scripts). It drives
the **scripted objects** of the bank `$C2` set-up engine: the bosses that a set-up script
creates with `spawn_main_record n` ([object-scripts.md](object-scripts.md), opcode `$19`).
Each such object has two levels of data:

- **action lists**: byte strings of action numbers, `$FF`-terminated. The object steps
  through the current list, one action at a time.
- **action scripts**: one per action number (through the object's action table). An action
  script is a short sequence of commands that configures the action (sprite script, speeds,
  routines that move the object or decide when the action ends, spell to cast, projectile to
  throw) and runs to its end **at once**, in the frame the action starts. The action then
  lasts until its end condition holds; then the next list entry is started.

Which list runs is decided by 65816 routines of the boss (pointers in its record), not by
the data. Analysis is static plus the emulator coverage (scripts of Mantis Ant and Minotaur
were executed in the recorded runs). Code: `object_2` (`docs/modules/object_2.md`), names in
`db/modules/object_2/`.

## Where the data is

| What | Where | Notes |
|---|---|---|
| object record table | `D0:BC34`, 15 words | address (bank `$C2`) of record n, n = operand of `spawn_main_record` |
| object records | bank `$C2`, `C2:D080-F0xx` | 13 words each (below) |
| action tables | bank `$C2`, record word 8 | one word per action number: address (bank `$C2`) of its script |
| action scripts | bank `$C2`, after each action table | the tables are directly followed by their scripts |
| action lists | bank `$C2`, near each record | addresses come from the record (words 6, 7), from immediates in the boss routines (`lda #$D0AA`) and from word tables in bank `$DC` (`DC:E000-E1D9`, indexed by direction and phase) |

All of it lies in `C2:D080-FFFF`, the range `core` traced heuristically as code (module
`object_4` and later). A codec would have to claim it there.

### The object record (13 words, read by `SetupObj_SpawnFromRecord`, `C2:3438`)

| Word | Field it fills | Meaning |
|---|---|---|
| 0 | (allocation) | `SetupObject::flags` for `SetupObj_Allocate` (`SETUPOBJ_*`) |
| 1 | `SetupObject::drawFlags` | |
| 2 | `BossObject::initRoutine` | code, bank `$C2`: called once at start (`ScriptedObj_Start`) |
| 3 | `BossObject::idleRoutine` | code: returns A = an idle action list |
| 4 | `BossObject::decideRoutine` | code: called when the think delay has passed; carry clear = A is an attack list, carry set = no attack (use the idle routine) |
| 5 | `BossObject::hitRoutine` | code or 0: returns A = the hit-reaction list |
| 6 | `BossObject::startList` | action list run first |
| 7 | `BossObject::hitList` | action list used on a hit when word 5 is 0 |
| 8 | `BossObject::actionTable` | action table |
| 9 | `SetupObject::shadowSize` | 0 = no shadow, else the shadow sprite (`SetupObj_SpawnShadow`) |
| 10 | `SetupObject::deathRoutine` | code or 0: called during the death fade (object_1) |
| 11 | `SetupObject::centerYOffset` | signed; `Actor::height` = its negation |
| 12 | `BossObject::extraStates` | 0, or the address of a table of state routines for states 4 and up (replaces the standard death states) |

Code words are routine addresses in bank `$C2`; a codec should write them as labels. The 15
records (types per the set-up scripts and the monster table): 0 Mantis Ant / Metal Mantis,
1 Minotaur / Gorgon Bull, 2 Kilroy, 6 Kettle Kin, 12 Spikey Tiger / Blue Spike, 14
Aegagropilon; the others belong to the bosses whose routines are in object_3/object_4.
`SetupObject::spawnParam` (set by `poke $0304` before the spawn) selects the variant inside a
record's routines (0 = the first of the two types).

## Running

`ScriptedObj_Update` (`C2:34D8`) is the record's handler. States:

| State | Routine | |
|---|---|---|
| 0 | `ScriptedObj_Start` | shadow, `initRoutine`, list = `startList`, kind = idle, think delay `(100 - agility) / 2` |
| 1 | `ScriptedObj_ChooseList` | new list from `ScriptedObj_PickList` |
| 2 | `ScriptedObj_RunNextAction` | next byte of the list; `$FF` -> state 1; else start the action (`ScriptedObj_RunAction`), state 3 |
| 3 | `ScriptedObj_PerformAction` | every update frame: `actionStepRoutine`, then the end test (below); at the end -> state 2 (and the spell is cast if op `$0E` prepared one) |
| 4+ | death states, or `extraStates[state - 4]` | |

**Choosing a list** (`ScriptedObj_PickList`): when the think-delay counter (`frameCounter`)
has reached `thinkDelay`, `decideRoutine` may return an **attack list**; otherwise
`idleRoutine` returns an **idle list**. After an attack list the think delay restarts.
`BossObject::listKind`: 0 attack, 1 idle, 2 hit reaction (`ACTION_LIST_*`).

**End of an action** (`ScriptedObj_TestActionDone`), checked every update frame:

1. If `actionEndTest` (op `$04`) is set, only its carry decides (set = done).
2. A hit during an idle list, or death during any list, abandons the list: the hit list
   (`hitRoutine`'s result or `hitList`) starts, kind = hit. Death during a hit list goes to
   state 4. During an attack list ordinary hits do not interrupt.
3. With `actionDuration` (op `$05`) set: done after that many update frames.
4. An idle list action also ends when the think delay has passed, unless bit 0 of
   `actionFlags` is set (written by op `$11` or by object code).
5. Otherwise: done when the sprite script has ended (`SetupObject::animDelay` = 0).

### Starting an action (`ScriptedObj_RunAction`, `C2:377A`)

In: A = action number. If it equals `currentAction` nothing happens (an action repeated in a
list continues). Otherwise `currentAction` = A, the script address = `actionTable[A]`, and
these fields are cleared: `actionHandler`, the six speeds (`x/y/zSpeedSub`, `x/y/zSpeed`),
`actionDuration`, `actionStepRoutine`, `actionEndTest`, `actionFlags`. Then the script runs
to its `$FF`.

## Script format

A script is a sequence of instructions: an opcode byte, then its operands. Operands are
16-bit little-endian words unless stated. `$FF` ends the script. Opcodes `$16-$FE` are not in
the handler table (22 entries, `ActionOp_Handlers`, `C2:37CC`) and must not occur; they do
not occur in the data (checked over every table entry of the 15 records, below).

| Op | Handler | Operands | Effect |
|---|---|---|---|
| `00` | `ActionOp_SetAnimation` | w | start sprite script w (`SetupObj_SetAnimation`; scripts `DB:F9A8`) |
| `01` | `ActionOp_SetSpeeds` | w1-w6 | `xSpeedSub`, `xSpeed`, `ySpeedSub`, `ySpeed`, `zSpeedSub`, `zSpeed` (8.8 split as fraction word and pixel word) |
| `02` | `ActionOp_SetMoveRoutine` | code | `actionHandler` = routine run each frame by `SetupObj_RunActionHandler` (movement: e.g. `SetupObj_MoveWithCollision` `C2:36BC`, `SetupObj_MoveSubpixelWithCollision` `C2:36FF`, `SetupObj_MoveAndTestMap` `C2:3F4C`) |
| `03` | `ActionOp_SetStepRoutine` | code | `actionStepRoutine` = routine called each update frame of the action (e.g. `SetupObj_MarkHitOnTarget` `C2:3CAB`) |
| `04` | `ActionOp_SetEndTest` | code | `actionEndTest` = routine whose carry ends the action (e.g. `SetupObj_TestLanded` `C2:3766`, `SetupObj_EndWhenNearOrTimeout` `C2:4413`) |
| `05` | `ActionOp_SetDuration` | w | `actionDuration` = w update frames |
| `06` | `ActionOp_SetHFlip` | - | set `SETUPOBJ_HFLIP` |
| `07` | `ActionOp_SetVFlip` | - | set `SETUPOBJ_VFLIP` |
| `08` | `ActionOp_ToggleHFlip` | - | toggle `SETUPOBJ_HFLIP` |
| `09` | `ActionOp_ToggleVFlip` | - | toggle `SETUPOBJ_VFLIP` |
| `0A` | `ActionOp_ClearHFlip` | - | clear `SETUPOBJ_HFLIP` |
| `0B` | `ActionOp_ClearVFlip` | - | clear `SETUPOBJ_VFLIP` |
| `0C` | `ActionOp_SetAttackRecord` | w | word at `Actor::attackRecord` (and `weaponType`) = w |
| `0D` | `ActionOp_SetShadow` | w | `shadowSize` = w (0 removes the shadow, which frees itself) |
| `0E` | `ActionOp_CastSpell` | w | prepare spell: low byte = spell id, high byte = targets (`SetupObj_SetSpellTargets`: bit 1 clear = characters, bit 0 clear = the target character / set = all living ones; bit 1 set = set-up objects, bit 0 clear = itself / set = all in slots 3-5); cast when the action ends (`setupPendingCaster`) |
| `0F` | `ActionOp_SpawnProjectile` | k, dx, dy (3 bytes) | projectile kind k (handler `DC:E683[k]`, word `DC:E6C1[k]`) at the object + (dx, dy), signed bytes, dx negated when h-flipped; aimed at `targetSlot` (`SetupObj_SpawnProjectile`) |
| `10` | `ActionOp_Call` | code | calls the routine (bank `$C2`) at once; it returns with `RTS` (e.g. `Mantis_SpawnHomingShot` `C2:3E7F`) |
| `11` | `ActionOp_PokeField` | o, v | word at record + o = v (o is a record offset: a field such as `actionFlags`) |
| `12` | `ActionOp_AnimCommand` | w | engine_3 animation command w >> 8 with operand w & `$FF` on actor `setupAnimCommandActor` (`Setup_RunAnimCommand`, nothing when that is negative) |
| `13` | `ActionOp_LoadAttack` | w | attack entry w for the object (`Stub_Stats_LoadSpecialAttack`) |
| `14` | `ActionOp_PlaySfx` | w | sound effect w (`Setup_PlaySfx`, X = `$0F`) |
| `15` | `ActionOp_Goto` | addr | continue at addr (bank `$C2`); a shared tail of several scripts |
| `FF` | - | - | end of the script |

Lengths: opcode 1 byte, plus 2 per word; `01` = 13 bytes, `0F` = 4, `11` = 5, `06`-`0B` = 1.

Operands marked *code* are 65816 routine addresses in bank `$C2` (called with D = `$0200`,
DB = `$7E`, M = X = 16 bits, X = the object): a codec should write them as labels and the
disassembly should seed them (the static tracer cannot see them). Action-list addresses
and script addresses in `goto` and the tables are data addresses in bank `$C2`.

### Action lists

`[action]... $FF`: each byte is an index into the object's action table. Lists are read by
`ScriptedObj_RunNextAction` from `actionList` + `actionListPos`. The same list may be the
target of several pointers; an action may appear several times in a row (it then simply
continues, see `ScriptedObj_RunAction`).

## Facts about the data (measured; a codec must not depend on them)

- 15 records, 15 action tables. A table is directly followed by its scripts; bounding each
  table by its lowest script address gives 32 (record 0) to 64 entries (records 1 and 6),
  48 for the others. This bound is an estimate: entries past the highest action number any
  list uses may be filler.
- Decoding every table entry: 736 scripts, 1,841 instructions, no opcode above `$15`.
  Opcodes in use: `00 01 02 03 04 05 06 0A 0E 0F 10 11 12 13 14 15`; `07 08 09 0B 0C 0D` do
  not occur. Most frequent: `00` (444), `05` (269), `13` (209), `11` (199).
- The emulator coverage (build/emu/coverage, merged runs) read scripts at `C2:D109-D13F`,
  `D8C2-D8C8` and `DBAD-DD0D` through the interpreter, and lists at `C2:D09A-D0A4`,
  `D690`, `DB04-DB42`.

## Open

- Which action numbers each list table in bank `$DC` (`DC:E000-E1D9`) covers, and the exact
  length of each action table, need the lists of all bosses (object_3/object_4 routines).
- Record 12 has `hitList` = 0; its `hitRoutine` is set, so the word is never used.
