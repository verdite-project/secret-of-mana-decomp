# Hand-off: name-o, module object_3 (C2:4FEB-C2:7802), 2026-12-20

Overview of the module, the "who is who" table and the Jabberwocky notes: docs/modules/object_3.md.

## Result

- **227 of 235 routines named** (plus 5 `entry` and 7 `local` labels, 40 tables / data labels).
  The 8 left automatic have no references at all: 6 lone `RTS` (C2:52EF, 63AA, 65DB, 67AC,
  6BAC, 7271), a lone `CLC/RTS` (C2:65D9), and C2:60AD (returns a record-5 idle list from DC:E292;
  no table points at it). Each has a header comment saying so.
- Every named routine, table and data label has a `head` comment (behaviour, inputs/outputs, carry
  result, hook / action-script role, creature evidence where it applies).
- `python tools/build.py --build-dir build/name-o`: **MATCH**. `python tools/lint.py`:
  **0 errors, 0 warnings** (full tree, at hand-back).

## Files

`db/modules/object_3/`: labels.txt, comments.txt, operands.txt (1,013 lines), structs.txt,
consts.txt, ram.txt, data.txt, context.txt, trace.txt. Nothing edited outside object_3 by hand
(no change to db/global or object_1/structs.txt was needed).

## Code-map corrections (trace.txt / data.txt)

- C2:6053-6059: record 5's idle-list table was decoded as code (heuristic seed C2:6057).
  `tablelen C2:6050 3` + `notcode C2:6057-C2:6059`; now a 3-entry jump table.
  **The tracer warns about seed C2:6057 in seeds.auto.txt:55. That seed lands on table data and
  can be dropped.**
- C2:77A7 / C2:77BF: the automatic seed had m8; the code runs with M = 16 (coverage). A hand seed
  with m16 x16 fixes it, and the tables C2:77AF / C2:77C7 are now typed (`tablelen` 8 each).
- t2 seeds for code reached only through tables: C2:6B1B (after the 8-byte table 6B13), C2:70B3
  (after 70A3-70B2), C2:76E3 (after the 4-word table 76DB).
- t1 seed C2:56C3 (coverage; the end test inside what was decoded as a table at 56A3).
- **t1 seeds for 56 entries executed in the coverage runs** (build/emu/coverage/merged.cov.tsv as of
  today; every one ran with flags `mx`, D = 0200, DB = 7E). They change only the tiers and the
  points where ranges split. No extents change.
- Typed data (data.txt): steering speeds 56A3, Jabberwocky facing table 580D, head rest offsets
  5A39/5A3B, head direction tiles 5DDF, Spring Beak part keys / animations / offsets 6A8A, 6A8E,
  6B13, Dark Lich palette-id rows 70A3-70B2, Great Viper hit lists 76DB. 76DB is left as words,
  not ptr16, because its entries are action-list addresses in bank DC.

**Needs the coordinator:** `trace.py --module object_3` reports that the code map also changes
for object_1, object_2 and object_4. Those changes are tier promotions only (callees of the
newly proven code; object_4 C2:7802-7938 and 79B8-7A29 t3 to t2 through the Great Viper tables).
I checked this in a copy of db (build/name-o/db): it builds MATCH after a full retrace + reloc.
A full retrace is needed.

**Side effect in generated files:** following the coordinator's note, I ran `reloc.py` after the
retrace. It rewrote object_1/object_2 `context.auto.txt`. With my t1 seeds, regs.py drops a few
derived D=$0200 ranges there: object_2 C2:2E50-2E77 and 2EF4-2F1A, object_1 08D9-08E3,
0941-0965, 09B4-09D6 and 0A47-0A9A, and two ranges end at a slightly different place. A test in a
db copy without the seeds confirms the seeds cause this. It changes no output, because the
hand-written context.txt of both modules covers those ranges with D=$0200 DB=$7E. But it looks
like regs.py stops trusting the entry state once tier-1 callers come from code whose state is set
only by a hand context. That is a tool question for core.

## Names added

- **Structs (object_3/structs.txt):** `BossVars` ($7E mode); `Jabberwocky` (head0, head1, cooldown,
  savedValue, hpThreshold); `JabberHead` (timer, step, targetX/Y, headIndex, command, lost, body,
  headTile, historyIndex, offsetX/Y, velocityX/Y); `PieceList` (count) and `SpritePiece`
  (offsetX, offsetY, tile), the piece-list format at `setupCurPieces`.
- **Constants:** `JABBERHEAD_IDLE/RECOIL/LUNGE/DIE/RETURN/WITHER` (1-6, values of `JabberHead::command`).
- **RAM (object_3/ram.txt):** 7E:0358 `setupWorkA`, 7E:035C `setupWorkB`. These are shared scratch
  words with different uses per creature (Minotaur in object_2, Mech Rider bob, Great Viper path
  origin, object_4 C2:8B05 / 8CFB), so they get generic names; the uses are in the notes. Because
  object_2 and object_4 use them too, they may belong in db/global/ram.txt (coordinator).
- **Operands:** record fields everywhere, with the right struct per range. Writes into freshly
  allocated child records use `SetupObject::params+N`; Jabberwocky body vs head records were fixed
  by hand (C2:571D/5736/5747/5752). Piece-list operands use `PieceList` / `SpritePiece`.
  Generated with build/name-o/genops.py (scratch).

## Uncertain names (please target these in review)

- `BitingLizard_*` (record 5): the record is shared by Tonpole ($71), Biting Lizard ($7A) and
  Snap Dragon ($5F). Named after the grown form, because the Tonpole turns into type $7A
  (`BitingLizard_LoadLizardStats` calls Stats_InitMonster $7A). `Tonpole_*` would also be
  defensible.
- `Jabberwocky_*`: the handler is shared with the Hydra ($6D, spawnParam 1).
- `MechRider_ChooseAttackFirst/Second/Third`: named after the three fights (spawnParam 0/1/2 =
  types $60/$64/$72). The order of the fights in the game was not checked.
- `GreatViperTail_*`: the last two pieces of the chain run a separate state table (object_4
  targets). "Tail" is inferred from their position in the chain only.
- `DarkLich_BlendLayer2`, `DarkLich_FadeRowsTo*`: describe the register / palette effect. What it
  looks like in the game is not verified.
- `JabberHead_Wither` / `WaitRegrow` / `StartWither`: the head-loss reading comes from the
  regrow timer and the hp thresholds, not from seeing it.
- `TropicalloBlink_*`: a palette blinker spawned by the Tropicallo code. Its purpose (hit flash?)
  is a guess, so the name is by behaviour.
- `JabberHead_RestOffsetX/Y`: the table at C2:5A39 is read with stride 4 (x, y). The two labels
  overlap, so the Y table also holds the words after it.

## Proposals for other modules

- object_1 `SetupObj_GetDamageLevel` (C2:09B4): the header says "hp / hpMax", but the code returns
  the level from hpMax / hp (1 = full, 2 = at most half, 3 = at most 1/3, 4 = at most 1/4).
  Blue Spike and Mech Rider use it this way.
- object_2 `BossObject::phaseOffset` ($7E): object_3's bosses use it as a general mode word
  (list set, flag bits, an angle). A broader name (`mode`) would fit. I bound it through my own
  `BossVars::mode` in the meantime.
- object_4: data at D0/DC that are state tables for my code. Extra-state tables DD4F (record 5
  death: C2:5FE0, 5FF1, 600F, 602D), EB63 (Mech Rider: 727D, 72C1, 72FF, 72FF) and ED17 (Great
  Viper, targets in object_4 7A56...) could become `ptr16 to=code` tables. The D0:BC34 record words
  of records 3-14 point at my hooks.
- seeds.auto.txt: drop C2:6057 (data) and the m8 seed at C2:77A7.

## Tool notes

- show.py margin: tier-3 lines carry `??` (two characters). My first operand script expected one
  `?` and silently skipped tier-3 code. Worth knowing for anyone who parses show.py output.
- Absolute `sta $0000,x` stores into piece lists showed up as `Actor::slotState` / `Actor::xPos`
  through the struct binding. They are overridden now; other modules that write piece lists
  (object_1 C2:1C37 area) may have the same.
- Operands that name labels in other files were not needed: the handler immediates
  (`ldx #handler`) are now generated by reloc.py (`operands.auto.txt`).

## Not done / not verified

- The Jabberwocky, Gigas, Hexas, Dark Lich and Aegagropilon code has not run in any coverage
  run. Their behaviour descriptions come from static reading only.
- Action-list contents (bank DC) were decoded only far enough to find which routines they
  install. Which list does what in the game is not described.
- The local `@loc_` labels inside routines were not renamed, except `clearHistory`,
  `regrowTimer` and `randomYSpeed`.
- No emulator was run (as instructed). Nothing was committed or pushed.
