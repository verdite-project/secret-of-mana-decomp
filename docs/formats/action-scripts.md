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
were executed in the recorded runs). Code: `object` (`docs/modules/object.md`), names in
`db/modules/object/`.

## Where the data is

| What | Where | Notes |
|---|---|---|
| object record table | `D0:BC34`, 15 words | address (bank `$C2`) of record n, n = operand of `spawn_main_record` |
| object records | bank `$C2`, `C2:D080-F0xx` | 13 words each (below) |
| action tables | bank `$C2`, record word 8 | one word per action number: address (bank `$C2`) of its script |
| action scripts | bank `$C2`, after each action table | the tables are directly followed by their scripts |
| action lists | bank `$C2`, between the record (or its extra state table) and the action table | addresses come from the record (words 6, 7), from immediates in the boss routines (`lda #$D0AA`), from word tables in bank `$DC` (indexed by direction and phase) and four small tables in bank `$C2` (`C2:DAD2-DAE9`) |
| constant pool | `DC:E000-E7FF` | the boss and projectile routines' constant tables: 134 tables, each named after the routine that reads it (`tools/formats/setup/pooltables.py`): 89 action-list tables (376 words: 368 list addresses and 8 zeros), the projectile handler table (31 routine words), speeds, direction tables, sprite-script numbers, sounds, flip bits, byte tables; 6 short runs with no reader. See [The constant pool](#the-constant-pool) |

All of it lies in `C2:D080-F19B` (not up to `FFFF`). The data is laid out
**one block per object**, in this order: the 13-word record, the extra state table (records 5,
7, 10), all action lists of the object, the action table, the scripts; the next object's record
follows. Blocks in ROM order: records 0, 2 (`C2:D080-D3F8`), then code of `object`
(`C2:D3F9-D450`), records 6, 1, 14, 12, 5, 3, 9, 13, 4, 8, 7, 10 (`C2:D451-EFBD`), code and word
tables of `object` (`C2:EFBE-F00B`), record 11 (`C2:F00C-F19B`). `C2:F19C-FFDB` are the 114
palettes of the set-up objects (`D0:BB24`, [setup-sprites.md](setup-sprites.md)), not action
data. Inside the block of record 14 lie 29 bytes of unreferenced 65816 code (`C2:DAB5-DAD1`)
and 12 list addresses in four tables (`Aegagropilon_WalkLists` at `C2:DAD2`, read by `Aegagropilon_IdleListMode0`, then `Aegagropilon_WallAttackLists`, `Aegagropilon_FirstAttackListsMode1`, `Aegagropilon_HitListsByMode`).

Codec: `tools/formats/setup/actions.py` (part of the set-up codec, `db/assets/setup.txt`,
text `assets/setup/actions_v2.txt` and `boss_pool_v3.txt`); see [Text form](#text-form-codec).

### The object record (13 words, read by `SetupObj_SpawnFromRecord`)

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
| 8 | `SetupObject::actionTable` | action table |
| 9 | `SetupObject::shadowSize` | 0 = no shadow, else the shadow sprite (`SetupObj_SpawnShadow`) |
| 10 | `SetupObject::deathRoutine` | code or 0: called during the death fade (object) |
| 11 | `SetupObject::centerYOffset` | signed; `Actor::height` = its negation |
| 12 | `BossObject::extraStates` | 0, or the address of a table of state routines for states 4 and up (replaces the standard death states) |

Code words are routine addresses in bank `$C2`; a codec should write them as labels. The 15
records (types per the set-up scripts and the monster table): 0 Mantis Ant / Metal Mantis,
1 Minotaur / Gorgon Bull, 2 Kilroy, 6 Kettle Kin, 12 Spikey Tiger / Blue Spike, 14
Aegagropilon; the others belong to the bosses whose routines are in bosses/bosses.
`SetupObject::spawnParam` (set by `poke $0304` before the spawn) selects the variant inside a
record's routines (0 = the first of the two types).

## Running

`ScriptedObj_Update` is the record's handler. States:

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

### Starting an action (`ScriptedObj_RunAction`)

In: A = action number. If it equals `currentAction` nothing happens (an action repeated in a
list continues). Otherwise `currentAction` = A, the script address = `actionTable[A]`, and
these fields are cleared: `actionHandler`, the six speeds (`x/y/zSpeedSub`, `x/y/zSpeed`),
`actionDuration`, `actionStepRoutine`, `actionEndTest`, `actionFlags`. Then the script runs
to its `$FF`.

## Script format

A script is a sequence of instructions: an opcode byte, then its operands. Operands are
16-bit little-endian words unless stated. `$FF` ends the script. Opcodes `$16-$FE` are not in
the handler table (22 entries, `ActionOp_Handlers`) and must not occur; they do
not occur in the data (checked over every table entry of the 15 records, below).

| Op | Handler | Operands | Effect |
|---|---|---|---|
| `00` | `ActionOp_SetAnimation` | w | start sprite script w (`SetupObj_SetAnimation`; scripts `DB:F9A8`) |
| `01` | `ActionOp_SetSpeeds` | w1-w6 | `xSpeedSub`, `xSpeed`, `ySpeedSub`, `ySpeed`, `zSpeedSub`, `zSpeed` (8.8 split as fraction word and pixel word) |
| `02` | `ActionOp_SetMoveRoutine` | code | `actionHandler` = routine run each frame by `SetupObj_RunActionHandler` (movement: e.g. `SetupObj_MoveWithCollision`, `SetupObj_MoveSubpixelWithCollision`, `SetupObj_MoveAndTestMap`) |
| `03` | `ActionOp_SetStepRoutine` | code | `actionStepRoutine` = routine called each update frame of the action (e.g. `SetupObj_MarkHitOnTarget`) |
| `04` | `ActionOp_SetEndTest` | code | `actionEndTest` = routine whose carry ends the action (e.g. `SetupObj_TestLanded`, `Minotaur_EndWhenNearOrTimeout`) |
| `05` | `ActionOp_SetDuration` | w | `actionDuration` = w update frames |
| `06` | `ActionOp_SetHFlip` | - | set `SETUPOBJ_HFLIP` |
| `07` | `ActionOp_SetVFlip` | - | set `SETUPOBJ_VFLIP` |
| `08` | `ActionOp_ToggleHFlip` | - | toggle `SETUPOBJ_HFLIP` |
| `09` | `ActionOp_ToggleVFlip` | - | toggle `SETUPOBJ_VFLIP` |
| `0A` | `ActionOp_ClearHFlip` | - | clear `SETUPOBJ_HFLIP` |
| `0B` | `ActionOp_ClearVFlip` | - | clear `SETUPOBJ_VFLIP` |
| `0C` | `ActionOp_SetAttackRecord` | w | word at `Actor::attackRecord` (and `weaponType`) = w |
| `0D` | `ActionOp_SetShadow` | w | `shadowSize` = w (0 removes the shadow, which frees itself) |
| `0E` | `ActionOp_CastSpell` | w | prepare spell: low byte = spell id, high byte = targets (`SetupObj_SetSpellTargets`: bit 1 clear = characters, bit 0 clear = the target character / set = all living ones; bit 1 set = set-up objects, bit 0 clear = itself / set = all in slots 3-5); `castPending` = 1: cast when the action ends (`ScriptedObj_PerformAction`, through `setupPendingCaster`) |
| `0F` | `ActionOp_SpawnProjectile` | k, dx, dy (3 bytes) | projectile kind k (handler `Projectile_HandlersByKind[k]`, word `Projectile_PaletteIds[k]`) at the object + (dx, dy), signed bytes, dx negated when h-flipped; aimed at `targetSlot` (`SetupObj_SpawnProjectile`) |
| `10` | `ActionOp_Call` | code | calls the routine (bank `$C2`) at once; it returns with `RTS` (e.g. `Mantis_SpawnHomingShot`) |
| `11` | `ActionOp_PokeField` | o, v | word at record + o = v (o is a record offset: a field such as `actionFlags`) |
| `12` | `ActionOp_AnimCommand` | w | actor animation command w >> 8 with operand w & `$FF` on actor `setupAnimCommandActor` (`Setup_RunAnimCommand`, nothing when that is negative) |
| `13` | `ActionOp_LoadAttack` | w | attack entry w for the object (`Stub_Stats_LoadAttackRecord`) |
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

**Names of the lists** (table `tools/formats/setup/listnames.py`, used as the text
labels and published by `codeclabels.py`). Owner = the boss whose block holds the list; role =
the routine that hands it to `ScriptedObj_PickList`, from every reference in the generated
source (an immediate `lda #list` in a routine, or a word of a constant-pool table that a
routine reads with `lda f:ScriptedObj_ConstPool+N,x`):

| Name | Reached from |
|---|---|
| `<Boss>_StartList`, `<Boss>_HitList` | record words 6 / 7 |
| `<Boss>_IdleListNN` | the idle routine (record word 3) |
| `<Boss>_AttackListNN` | the decide routine (record word 4) |
| `<Boss>_HitListHalfHp` / `ModeN` / `DirN` | the hit routine (record word 5), with its condition; `GreatViper_HitListDir1-3` through `GreatViper_HitLists` (by `targetDir`) |
| `Aegagropilon_WalkListNN` | `Aegagropilon_WalkLists` (`C2:DAD2`) and the tables after it |
| `Dragon_TurnList` | `Dragon_TestTurn` |
| `Unused_<Boss>_ListNN` | nothing (no immediate, pool word, table word or raw word in the code; no read in the emulator coverage). 36 lists, mostly one-action lists (`acts N, end`) that sit between used ones: Kettle Kin has one per action, 25 of them unused. (`DarkLich_IdleList15-17` were `Unused_DarkLich_List01-03` until the pool tables `DarkLich_IdleListsMode1` / `Mode1Bit15`, which mix list words with zeros, were found to hold them) |

`NN` numbers the lists of one owner and role in ROM order: most lists are entries of pool
tables indexed by `targetDir`, mode or a random number, so the number is an index, not a
behaviour. The shared tails that scripts reach only by `goto` are `<Boss>_ActionTailNN`, `NN` =
the lowest action number that jumps there.

## The constant pool

`ScriptedObj_ConstPool` (`DC:E000-E7FF`, text `assets/setup/boss_pool_v3.txt`) is written table
by table. A table starts where a routine reads it (`lda f:$DCxxxx[,x]`, or the address of a
direction table that six move routines pass to `SetupObj_AccelerateInDirection` in
`setupCallVector`) and runs to the next table. Names: `<Owner>_<What>[By<Index>]` after the
reader (`python tools/show.py <routine>`): owner = the routine's object, what = what it does with
the entry, index = what it indexes by (`ByDirection` = targetDir, `ByMode`, `ParamN` = spawnParam N,
plain plural = a random pick). Examples: `Kilroy_AttackLists1` (`Kilroy_ChooseAttack`, first of
three random tables, by targetDir), `Gigas_CloseAttackLists` (by spawnParam),
`Projectile_HandlersByKind`, `Dragon_AccelByDirection`. The table, with the reader of each entry,
is `tools/formats/setup/pooltables.py`; the codec publishes the names as interior labels
(`codeclabels.py`), so the source reads `lda f:Kilroy_AttackLists1,x`.

- Kinds: `lists` (list addresses, bank C2: written as list labels and reported as pointer
  fields), `code` (routine addresses, bank C2: `NAME@XXXX`, pointer fields; only
  `Projectile_HandlersByKind`), `words`, `bytes`, and 6 runs with no reader (`DC:E2A8`, `E313`,
  `E460`, `E565-E566`, `E60B-E62A`, `E7F7-E7FF`; the single bytes are `$60`/`$18 $60`).
- Some tables are read past their end by an index range: `Hexas_NearIdleLists` is read for 8
  directions, so its second half is `Hexas_FarIdleLists`.
- The table at offset 0 (`Mantis_ChooseIdleList`'s walk lists) shares the address of the range
  label, so its reader still prints `ScriptedObj_ConstPool,x`.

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

## Text form (codec)

`assets/setup/actions_v2.txt` holds, per object: the record as 13 `.rword` lines (field names in
comments), the extra state table (`.rword` per state routine), the lists (`acts 14, 12, 15, end`,
`end` = `$FF`; every list start is labelled), the action table (`.word` of
script labels `objN_act_NN`) and the scripts in mnemonics. A routine word is written
`NAME@XXXX` (e.g. `Mantis_Init@3D48`): the routine name from `db/modules/*/labels.txt` wins
while it exists, the address is the fallback once the routine is renamed, so a rename
never breaks the asset. Words with no routine name are plain `$XXXX` (2 such words):

| Op | Text | Op | Text | Op | Text |
|---|---|---|---|---|---|
| `00` | `sprite w` | `08` | `hflip_toggle` | `10` | `call ROUTINE` |
| `01` | `speeds w x 6` | `09` | `vflip_toggle` | `11` | `poke off, val` |
| `02` | `mover ROUTINE` | `0A` | `hflip_off` | `12` | `engine_anim w` |
| `03` | `stepper ROUTINE` | `0B` | `vflip_off` | `13` | `load_attack w` |
| `04` | `until ROUTINE` | `0C` | `attack_record w` | `14` | `sfx w` |
| `05` | `duration w` | `0D` | `shadow w` | `15` | `goto LABEL` |
| `06` | `hflip_on` | `0E` | `cast w` | `FF` | `stop` |
| `07` | `vflip_on` | `0F` | `projectile k, dx, dy` | | |

Routine words (record words 2-5 and 10, extra state tables, the operands of `02`-`04` and `10`)
are written with the routine's name from `db/modules/*/labels.txt` (resolved to its address in
the original layout); 2 routine words have no name yet and stay numbers. Bytes no action table
reaches are decoded as script where they parse, else kept as `.byte` (29 bytes: the unreferenced code at `C2:DAB5`). The record
table `D0:BC34` (labels of the records) and the pool `DC:E000` (one label per table, see
[The constant pool](#the-constant-pool)) are in the same codec. For the routine and list words to follow a moved
routine or list in the build, `cli.py ptrfields` prints the `ptrfield` lines.

Measured with the codec (distinct addresses, not per table entry): 477 scripts, 1,829
instructions (incl. 400 `$FF`). Opcode counts: `00` 351, `05` 207, `11` 159, `13` 142, `15` 77,
`0E` 72, `0A` 69, `02` 64, `10` 61, `01` 58, `06` 57, `04` 51, `0F` 35, `03` 19, `14` 5, `12` 2;
`07 08 09 0B 0C 0D` do not occur (confirmed).

## Open

- Which action numbers each list table in bank `$DC` covers needs the boss routines
  (bosses/bosses). The action-table lengths above (32/64/48) are the bound "up to the lowest
  script address"; the codec keeps every entry, so it does not depend on the true length.
- Record 12 has `hitList` = 0; its `hitRoutine` is set, so the word is never used.
