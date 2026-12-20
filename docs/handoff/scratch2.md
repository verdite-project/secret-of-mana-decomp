# Handoff: scratch2 (generic scratch RAM names outside the ui code)

Agent scratch2, 2026-12-20. Database-only change: no tools, src or assets touched. Final state:
`reloc.py` "changed: nothing"; full build with `--strict-assets` MATCH; `lint` 0 errors, 14012/14012
labels named; `--shift rotate` SHIFTED BUILD OK.

## Generic names: uses in the generated source, before / after

| name | address | before | after |
|---|---|---|---|
| setupScratch | 7E:0295 | 747 | 0 |
| setupWorkArea | 7E:023C | 276 | 0 (setupMath scope names still print there in the maths routines) |
| setupWorkPtr | 7E:0276 | 90 | 0 |
| setupTemp | 7E:021A | 90 | 0 |
| ringTemp (+1) | 7E:1820 | 78 | 0 |
| bossTemp | 7E:0200 | 74 | 0 |
| boxScratch | 7E:025E | 32 | 0 |
| setupWorkA / B / C | 7E:0358 / 035C / 035A | 14 / 10 / 2 | 0 |
| apTemp | 7E:03A4 | 4 | 0 |
| uiTemp4 | 7E:A198 | 1 (ControllerEdit_RedrawOption) | 0 |
| numberWork | 7E:03D0 | 19 | 19 (left, see below) |
| controllerOrderWork | | 11 | 0 (not mine: it no longer prints by the end) |

The brief's counts (778, 100) were from an older tree; the table is from build/scratch2/full/src.
The definitions stay (they are the fallback for the address); their notes now say every use is named.
Not RAM, so not counted: Gold_ClampWork, Lz_CopyLoopTemplate, Combat_InitWorkArea* (labels),
clearWorkArea (local label), effectWork (Actor struct field).

## What was added

- 324 RAM names, all routine-local (`in=` lists of routines or ranges) except the 7 of the new scope
  `unitVector`:
  - 305 in `# scratch2-begin` / `# scratch2-end` blocks: db/modules/object/ram.txt (161),
    db/modules/bosses/ram.txt (137), db/global/ram.txt (7, the names whose routines span object
    and bosses).
  - 17 in db/modules/ringmenu/ram.txt (the ringTemp uses), 2 in db/modules/combat/ram.txt (apTemp:
    agilityQuarter, returnedWeaponBits).
  - db/modules/menu/ram.txt: menuBlockAttr's `in=` gained ControllerEdit_RedrawOption (it clears the
    attribute before Menu_DrawOptionPictureFar, which leads to Menu_DrawTileBlock ORing it in).
- One new scope: `unitVector` (vecFromX/Y, vecToX/Y, unitX/Y, vecLength: the arguments and results of
  Math_UnitVector / Math_Distance). Contexts:
  - object: Math_UnitVector, Math_Distance and SetupObj_AimVelocityAtTarget changed from `scope=setupMath`
    to `scope=setupMath,unitVector`; `C2:9E6F-C2:9EDA scope=+unitVector` (ProjectilePull_StepTarget);
    `C2:3CE8-C2:3D34 scope=+setupHitBox` (SetupObj_RegisterHitForParent reads hitCharacter).
  - bosses: SpringBeak_ComputeLeapSpeeds to `scope=setupMath,unitVector`; `C2:67D1-C2:6877
    scope=+unitVector` (SpringBeak_StartLeap and the leap point routines); `C2:7E39-C2:7EC3
    scope=+setupBodyBox` (WallFace_PushCharacters fills the boxes SetupObj_TestCharacterOverlap reads).
- Operand overrides: object C2:2841 `fadeTargetColours`, C2:28A1 and C2:28AC `fadeTargetColourCopy`
  (the immediates that point at the colour copy); bosses C2:8D14 `<(mathResult-1)` (Dragon_Hover reads
  the fraction byte below mathResult; it printed as setupWorkArea+25).
- Shared names worth knowing (in= lists over five or more routines): shotX/shotY (the dx, dy argument
  of SetupObj_SpawnProjectile and its eight callers), spawnX/spawnY (seven boss spawners),
  maxAxisSpeed (SetupObj_AccelerateInDirection and its six callers), wrappedColour (six colour
  rotators), pieceOamSlot (six OAM emitters), the unpacker's unpackSize / unpackLastByte /
  unpackPrevByte (nine Setup_Unpack* / MaskHist_* routines), fadeByteCount / fadeColourPtr (13
  palette-fade routines), spriteScriptPtr (16 sprite script commands plus SetupObj_StepAnimScript and
  SetupObj_UpdateAnimation).

## Headers updated

95 `In:`/`Out:`/body header lines rewritten to the new names: ringmenu/comments.txt 17,
object/comments.txt 47 (distance helpers, child spawn, OAM, palette fade and split, unit vector,
nearest/farthest character, accelerate, spawn projectile, burst particles, cell allocator, map
collision, unpackers, colour sets, handler jumps, sprite script, BG blocks, sqrt, sine),
bosses/comments.txt 31 (Minotaur, Tropicallo, Brambler, Jabberwocky, Gigas, Hexas, Spring Beak,
Vampire, Mech Rider, Great Viper, wall faces, Dragon).

## What remains generic and why

- numberWork (19 uses, combat): not a scratch cell; it is the 24-bit gold/exp number of the combat
  page with one meaning in every routine (its note says so). Left as is.
- Nothing else in my list prints any more. Code whose meaning I could not prove still got a name
  for what is visible (e.g. `shotUnusedRead` for an `lda` in SetupObj_SpawnProjectile that is
  overwritten at once; `targetDistance` and `attackTargetActor` say in their notes that no caller
  reads them).

## Findings (no wrong label or routine name found)

- SetupObj_GetTargetDistanceClass / SetupObj_GetTargetDistance16 store the distance in 7E:0299;
  no caller reads it.
- MechRider_ChooseAttack stores the target actor in 7E:0295; nothing reads it.
- mathSector (scope setupMath) also printed in SetupObj_TestTileAt and SetupObj_DrawBgBlock,
  where 7E:026C is a probe x or a BG block position, not a sector: the setupMath scope covers more
  than the maths routines. Now covered by in= names (probeX, bgBlockPos); the scope range may be worth
  narrowing.
- db/seeds.txt:208 still says `sta ringTemp` in a comment (that store now prints as frameTilesBank);
  seeds.txt was outside the files I may edit.

## Tool notes and limits

- `python` is a batch wrapper: inline `python -c` with newlines or `|` breaks; use script files.
- A RAM name is a global symbol: one definition per name, so a cell shared by caller and callee gets
  one line with an `in=` list (or a scope). Several obvious names were taken already (speedLimit,
  maskBits, paletteSourcePtr, animScriptPtr, fadeTargetColour); lint reports these.
- Lint parses `in=` anywhere in a line, including inside `note=` text ("named in= by" broke it).
- `in=` names also apply to absolute operands (`jmp (handlerVector)`, `sta a:mirroredAngle`).
- Helper scripts (untracked, build/scratch2/): gen.py writes the scratch2 blocks from spec_*.txt
  (module from labels.txt / db/modules.txt, mixed modules to db/global), count.py / perrout.py
  measure what prints, repl.py applies exact-once header replacements.
- While I worked, other agents' half-finished operand edits (combat/character.s, worldmap/oam.s) broke
  the build for a few minutes; a later rerun was clean.
