# hdr-f hand-off: header check of object_2 and object_3

Scope: every routine header of **object_2** (C2:27F2-C2:4FEB: palette fades, set-up maths, scripted-object
runner, bursts, Minotaur, Tropicallo, Brambler, blink and colour tasks) and **object_3** (C2:4FEB-C2:7802:
Tropicallo shots, Aegagropilon, Spikey Tiger, Jabberwocky / Hydra, Biting Lizard, Gigas, Hexas, Spring Beak,
Vampire, Dark Lich, Mech Rider, Great Viper), checked against its code in address order. Driver, compact
listings and per-routine verdicts are in build/hdr-f/ (compact.py, chunks/, progress.txt, o2.patch, o3.patch).

Build: `python tools/build.py --build-dir build/hdr-f/full --strict-assets` prints MATCH (SHA-1 8133041a...);
`python tools/lint.py` ends `lint: 0 error(s), 0 warning(s)`.

## Counts

| module | routines (tool) | headers replaced (addresses) | with a false or unsupported statement | written from nothing |
|---|---|---|---|---|
| object_2 | 225 | 145 | 18 | 0 |
| object_3 | 228 | 138 | 55 (8 of them only unverifiable monster-type / record ids) | 0 |

All 453 routines have a verdict in build/hdr-f/progress.txt. "Replaced" covers raw addresses swapped for names
(mostly `DC:Exxx` to `ScriptedObj_ConstPool+$xxx` and `$Dxxx` lists to their `data_C2xxxx` labels), In/Out,
fall-through and op-kind notes added, and false statements removed. Neither module has pre/eol comments.

## Ten worst false statements

- C2:6501 Hexas_Init and C2:6DE7 DarkLich_Init: after SetupObj_Allocate X is the new part, so "mode 0" (and
  Hexas's special attack $64 load) hit the part record, not the boss. Allocation failure is not checked.
- C2:5951 Jabberwocky_CheckDamage: wither order was inverted (x >= own x -> head0 first); the compared x is
  read at 7E:0002 + $200 * targetSlot, without the actors base (an original slip, now stated).
- C2:5EC9 JabberHead_FollowNeck: the averaging scheme was wrong. Joint 0 = (head offset + previous joint 1) / 2,
  joints 1-2 = average of the neighbours' previous positions, joint 3 = previous joint 2 / 2.
- C2:6DAE VampireShot_Home (and C2:3F12 HomingShot_Home in object_2): "re-aims every third frame" is false;
  the counter is cleared whenever it is below 3, so it re-aims every frame.
- C2:701A DarkLichPart_CyclePalettes: the $133 test is on the part's own animation, not the parent's; C2:703B
  table comment fixed per audit (third entry is CycleRow13).
- C2:52F0 Aegagropilon_MarkHitOnTarget (audit): the target's bit goes into self's pendingHits. The audit's
  own replacement text "same as SetupObj_MarkHitOnTarget without its tests" is also false (it is the mirror
  image), so that sentence was not taken.
- C2:581D Jabberwocky_Decide: the Hydra does not alternate $00/$1B, it picks at random; targetSlot is forced
  to 4 before a ranged shot. C2:58EF FireAtTarget spawns at self, not "at the target".
- C2:6B1B Vampire_Init, C2:6BFF Vampire_SpawnEffect, C2:56DB Jabberwocky_Start: flags bits 0-1 are the
  camera bits (SETUPOBJ_CAMERA_MASK), not palette bits.
- C2:5ACF JabberHead_WaitRegrow: hides the head by PieceList::count = 0, not slotState 0; on the regrow frame
  X is left on the body, so the command test/clear hit the body's byte $81.
- Action op kinds: nine routines were called "step" / "move routine" / "call" with the wrong op
  (SetupObj_SetRandomSpeed, BitingLizard_GrabTarget, Aegagropilon_SwallowTarget, SetupObj_AimAtTargetSpeed12,
  SpringBeak_RotateColors, DarkLich_BlendLayer2, MechRider_AlignWithTargetRow, Gigas_ChaseTarget,
  Hexas_StepWithSlide); SetupObj_SwallowTarget and Vampire_GrabTarget are used under two ops each.

Others: Aegagropilon list tables are in bank C2 (Aegagropilon_WalkLists, C2:DADA...) not DC; GreatViperTail_States
comment named the wrong first entry; Tropicallo_PullPiecesBack moves piece 4's y not x; SetupBurst_PlotParticle
plane usage; PaletteFade_Split/JoinColors order is blue, green, red; Minotaur_ChooseAttack indexing; the
MechRider attack routines test self's buffs / combatFlags, not the target's; BitingLizard_RestorePalette had
palette id and row swapped.

## Renames

- C2:4865 Tropicallo_CirclePieces -> Tropicallo_SwingPieces (second coordinate uses sin(a + $200) = -sin(a):
  the pieces swing along a line, not a circle; no flash).
- C2:47D2 Tropicallo_CirclePiecesThenCast -> Tropicallo_SwingPiecesThenCast.
  Updated in object_2 labels, context.txt and structs.txt. docs/handoff/ctx-b.md and ctx2-b.md (history) still
  use the old names.

## Other fixes

- Operands: C2:45AD `.loword(actors+$800+Actor::slotState)` (was printed as entityListCount); audit §7
  C2:530B `.loword(actors)` and C2:5312 `.loword(actors+$600)`. All MATCH.
- Tropicallo and BossObject::currentAction ($7A): settled. Tropicallo runs its own state machine
  (Tropicallo_Update) and never ScriptedObj_RunAction, so currentAction is unused there; the view=tropicallo
  overlay savedPiece4X / savedPiece3X at $7A / $7B is right (Idle saves, SwingPiecesThenCast restores).

## Audit items

- §7 C2:52F0 head: applied with the correction above. §7 C2:703B: applied (the existing comment there is a
  head line, so the text replaced that head rather than adding a pre). §7 C2:530B / C2:5312 operands: applied.
- No §8 items fall in these modules.

## Not checked / open

- Data tables were not dumped (lists, offsets, speed tables); headers only name them.
- DarkLichPart_FollowParent relies on Y = parent surviving SetupObj_SetAnimation (in object_1, its header does
  not say); not verified.
- Tropicallo_RaisePieces moves the pieces down on screen; name kept, needs a look in the emulator.
- db/modules/object_3/ram.txt `7E:F500 $100 jabberNeckHistory` covers head 0 only; head 1 uses 7E:F700-F7FF
  (overlapping engine_7's irisCircleTable, different scope). Left as is; the note above it explains the layout.
- Several targetSlot reads use a 16-bit load (byte $AA must be 0); not traced.
- Nothing here has been seen running in the emulator.
