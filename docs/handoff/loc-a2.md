# loc-a2: local labels in engine_4 to engine_7

Agent loc-a2 named the automatic local labels (`@loc_XXXXXX`) inside routines in the
main-engine modules engine_4, engine_5, engine_6 and engine_7. All four modules are done.

## Result

| module   | automatic locals before | named | left automatic |
|----------|------------------------:|------:|---------------:|
| engine_4 | 316 | 316 | 0 |
| engine_5 | 420 | 420 | 0 |
| engine_6 | 472 | 472 | 0 |
| engine_7 | 478 | 478 | 0 |
| total    | 1,686 | 1,686 | 0 |

The counts come from the generated source in build/loc-a2 (lines starting `@loc_` in the
module's files, per db/modules.txt). After the work, `grep -c '@loc_'` finds 0 in all
twelve files (engine_c18000/c19017/c1a185, c1a991/c1b93e/c1c8a9, c1d42a/c1e40e/c1f413,
c2a000/c2afe3/c2c000).

Checks: `python tools/build.py --build-dir build/loc-a2` prints MATCH (SHA-1
8133041a363e3cc68cedef40b49b6d20d03c505d) after each module and at the end;
`python tools/lint.py` ends `lint: 0 error(s), 0 warning(s)`.

## Method

Same as loc-b (docs/handoff/loc-b.md). Its scripts were copied to build/loc-a2/work/ and
adapted: dump.py lists the locals of each routine; check.py rejects duplicate names
within one scope and numbered generic names, and reports targets with no name; apply.py
writes the `local` lines. The lines sit in one block at the end of each module's
labels.txt, between `# --- local labels: branch targets inside routines (loc-a2)` and
`# --- end of local labels (loc-a2)`. Every name comes from reading the routine: loop
heads (`@slotLoop`, `@rowLoop`), exits (`@done`, `@return`, `@miss`), condition arms
named after the field the branch tests (`@textActive`, `@alive`, `@targetRight`), and
case arms.

Where the arms really are just numbered cases, the names stay close to the code:
tile-stream piece-count trampolines (`@toExtra2`, `@pieces3To4`), shape numbers
(`@subShape4`), command or mode numbers (`@cmdB4`, `@mode12`), and facing or sector
names. These are cases of a value the code selects on, not counters.

## Entries promoted

None. No local is reached from another routine. Lint reports no local referenced from
outside its scope, and no table or global label separates a local from its routine.

## Automatic globals

engine_7 has none. The rest are all left as they are. Each already has a header saying
what is known:

- engine_4 `sub_C18380`: a lone `rtl`, unreferenced.
- engine_5 `sub_C1BC2C`: unreferenced horizontal-then-vertical step test.
- engine_5 `sub_C1CAE7`: unreferenced menu redraw + spell effect + OAM clear.
- engine_6 `sub_C1DC37`: a lone `rts`.
- engine_6 `sub_C1E2BC`: no caller; runs Hud_ClearTilemap for each character not under control.
- engine_6 `sub_C1F1BE`: no static reference; steps eventScriptPtr by 5 and falls into
  Event_StorePtrContinue.
- engine_6 `sub_C1F29C` / `sub_C1F2AC`: called from Map_Load; they read a table at 7E:05D0
  that is shaped like an HDMA table, but what it is for is still unknown.
- engine_6 `sub_C1FAAF`: flightMode-driven copy/swap of 64 bytes between 7E:EBC0 and
  7E:EFC0, purpose unknown.
- engine_6 `sub_C1FDB8`: DMA of $A0 bytes C7:FB00 -> VRAM $7000, what they are is unidentified.

## Header comments corrected (db/modules/engine_6/comments.txt)

- `Ai_DirectionToFacing` (C1:DB27): the old text said it converts a direction in A (0-7).
  The code reads direction bits in aiActionArgs and returns a facing in A: bit 0 -> 2,
  bit 1 -> $82, bit 2 -> 1, bit 3 or no bit -> 0. On a diagonal it also sets +$13 to 1 or $80.
- `Party_FindControllerOfCharacter` (C1:DF0A): the old text said it returns X = controller
  and carry. The code returns A = 1 / 2 / 4, the bit of the controller whose
  controllerCharMask byte has the character, or 0 if none.
- `Party_SetEntryDirection` (C1:DE27): the old text said it dispatches to Party_EnterFrom*.
  It does not. It handles walk-in modes 5 and up from Party_StartEntryWalk. It sets the same
  xSpeed/ySpeed pair for all three characters ($0B up, $0C down, $0D left-down, $0E right-up,
  $0F right-down, any other value left-up) and sets moveTimer = $0C.

## Routine names thought wrong

None found to be plainly wrong. One name may mislead: `Party_SetEntryDirection` sets walk
speeds for the walk-in modes and does not choose an entry direction from the entrance
record. A name like `Party_StartWalkInMode` might fit better. Not renamed.

## Observations left as the code has them

- `Actor_ShowNumberFar` starts with a `jmp` to the next instruction (that label is named `@start`).
- `Event_OpIfController`: `bmi` back to `@storeTestMask` while controllerCharMask bit 7 is
  set. This looks like a possible endless loop.
- `Event_CombineFlag`: two arms both OR (`@opBit3Or`, `@opBit4Or`). One may have been meant
  to AND. Named as the code behaves.
- `Effect_PositionNumberPopup`: its header says "reached by jmp", but it is reached by a branch.
  This is minor and the header was not changed.
- `Dialogue_RunFrame`: `bne` to the next instruction (`@checkRequest`), already marked in the source.
- `WeaponTrail_SteerToTarget` pushes the step toward the opposite of the record's travel
  direction (direction 0 forces stepY positive, 2 forces stepX negative). This fits a
  returning trail. The arm names (`@forceDown`, `@forceLeft`, ...) describe the sign that is
  forced, not a direction meaning in the game.

## Not done

Nothing in scope. No files outside db/modules/engine_{4,5,6,7}/labels.txt and
engine_6/comments.txt were edited. There were no commits and no pushes.
