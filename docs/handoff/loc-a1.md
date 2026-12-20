# loc-a1: local labels in engine_1, engine_2 and engine_3

Scope: `db/modules/<module>/labels.txt` and `comments.txt` of engine_1, engine_2 and engine_3. No
tool, generated file, `src/` or other hand-written file was edited.

Checks:
- `python tools/build.py --build-dir build/loc-a1` prints MATCH (SHA-1 8133041a…). It was run after
  each module.
- `python tools/lint.py` ends `lint: 0 error(s), 0 warning(s)`.
- In the generated source in build/loc-a1/src/engine/engine_c08000.s … engine_c0f1ae.s (the eight
  files of these three modules), `@loc_` now occurs 0 times.

## Method

loc-b's method and scripts (build/loc-b/work/), copied to build/loc-a1/work/. dump.py now reads
the file list from db/modules.txt. Each routine that held an `@loc_` target was read in full.
Each name comes from what happens at the target or why control gets there, using the field and
RAM names the routine already has: `@eventTile` / `@conveyor` in Actor_ApplyGroundEffects,
`@hangIfTooMany` in Entity_LoadList, `@gather1To0` in Party_GatherToTrigger, `@x1Forward` /
`@x1Back` in Map_UpdateScrollRequests, `@quadrant2` in WorldMap_CalcVelocity.

check.py refused any name used twice in one scope, counting the locals that already existed. All
new locals sit in one block at the end of each labels.txt, between
`# --- local labels: branch targets inside routines (loc-a1)` and
`# --- end of local labels (loc-a1)`.

Names that carry a number, and why each is not a generic numbered name:
- `@move1`…`@move13`, `@move13or14`, `@dispatch2to3`… (Object_SortDrawLists): the entry points of
  an unrolled insertion shift. The number is how many list entries the code from that point moves.
- `@quadrant0`…`@quadrant3`: the heading quadrant (bits 8-9 of the heading) that the arm handles.
- `@mode5`…`@mode9` (Door_QueueModeSound): the doorMode value of each case arm.
- `@controller1`…`3`, `@pad1…`/`@pad2…`/`@pad3…`, `@leader0`…`2`, `@takeChar0`…`2`,
  `@record2`/`@record3`: which controller, character slot or HUD record the arm serves.
- `@tileKind20` (Actor_ApplyGroundEffects): the arm for ground tile kind $20. What that kind does
  is not understood (see docs/modules/engine_3.md).

## Per module

| module   | automatic locals before | after | named | left automatic |
|----------|------------------------:|------:|------:|---------------:|
| engine_1 | 319 | 0 | 319 | 0 |
| engine_2 | 386 | 0 | 386 | 0 |
| engine_3 | 620 | 0 | 620 | 0 |
| total    | 1,325 | 0 | 1,325 | 0 |

All three modules are complete.

## Entries promoted

None. No automatic local was referenced from outside its scope, and no table or global label
separated a target from its routine. The lint check for that rule stays clean.

## Automatic global labels

None are left in these modules. No `sub_`/`loc_` global labels occur in the eight generated
files.

## Header comments corrected

- **engine_3, Object_DespawnIfOffscreen (C0:FC2E).** The header said "else marks it on screen
  (+$43)". The code does three things:
  - It clears +$43.
  - It returns while the object is within 64 px of the screen.
  - Otherwise it frees the slot when +$32 is set, and else sets +$43 = 1.

  So +$43 = 1 means the object is off screen and was kept, which is the opposite of the header.
  The test also runs only with 10+ entities (4+ when mapEntityMode bit 7) and with no event
  holding the object. The header now says all of this.
- **engine_1, WorldMap_Turn (C0:83E7).** The header said "turnDirection = $80 right / 1 left".
  - The code sets turnDirection = 1 when pad high-byte bit 0 (Right) is held, and $80 for bit 1
    (Left).
  - Field_PadToActor uses the same bit order: bit 0 gives a positive x speed.
  - The flammiePose note in engine_1/ram.txt agrees: $80 selects pose 2, "turning left".

  The header now says "$80 left / 1 right", and the turn-arm locals in WorldMap_DrawFlammie,
  WorldMap_SelectFlammiePose and WorldMap_DrawFlammieOverhead are named to match.
- **Stale local references in headers.** Seven "ends with bra/jmp @loc_…" lines now name the
  current label:
  - engine_1: C0:98E4 `@unpackRow`, C0:9D78 `@copyPose`, C0:9F02 `@storePose`.
  - engine_2: C0:B03F `@frameLoop`, C0:C238 `@nextRecord`, C0:CC72 `@stampLoop`,
    C0:CD93 `@nextToken`.

## Change needed in a file I do not own

- **db/modules/engine_1/ram.txt line 45:** the note on `turnDirection` (7E:007A) says "$80 right,
  1 left". It should be "$80 left, 1 right" (evidence above).

## Routine names that look wrong

None found.

## Not done / weaker names

- **Names that say less than they could:**
  - `@clearWords` (Object_ClearAll): the loop clears ram_7ECB00, whose purpose is unknown.
  - `@stateBit0Clear` (Field_UpdateMapChange): the arm that picks flightSpin $7F instead of $80.
  - `@debugCombo` (Field_HandleMenuButtons): the arm that counts the $2B debug press.
  - `@testExit` (Globe_HandleInput / FlatMap_HandleInput): named for the result (A = 0, carry
    set). I did not confirm which button it is.
- **Commits:** nothing was committed or pushed.
