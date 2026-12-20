# hdr-g hand-off: header check of object_4, engine_1 and engine_2

Scope: every routine header of **object_4** (238 routines: C2:7802-A000, C2:D3F9-D451, C2:EFBE),
**engine_1** (104: C0:8000-A462) and **engine_2** (118: C0:A462-D1FE) checked against its code, in
address order. Some inner entry points with their own comment were checked as well (C0:803C,
C0:8255, C0:8648, C0:8658, C0:8666 and others). The driver, listings, patches and verdicts are in
build/hdr-g/: dump.py, apply_heads.py, check.py, chunks/, p/*.patch, progress.txt (one verdict line
per routine). `python check.py object_4 engine_1 engine_2` reports 460 routines, 0 missing.

Build: `python tools/build.py --build-dir build/hdr-g/full --strict-assets` prints MATCH (SHA-1
8133041a363e3cc68cedef40b49b6d20d03c505d); `python tools/lint.py` ends `lint: 0 error(s), 0 warning(s)`.

## Counts

| module | routines | true and complete | corrected | false statement fixed |
|---|---|---|---|---|
| object_4 | 238 | 176 | 42 | 20 |
| engine_1 | 104 | 42 | 48 | 14 (+2 inner entries) |
| engine_2 | 118 | 29 | 71 | 18 |

No header was missing, so none was written from nothing. Most of the engine headers were rewritten
in full (In/Out, width, callees, the real order of work). "Corrected" means raw addresses replaced by
names, In/Out, fall-through or carry added, vague parts made exact.

## Headers with a false statement: 52 (object_4 20, engine_1 14, engine_2 18)

Ten worst:
- C0:8638 WorldMap_MoveForward / C0:8658 WorldMap_SubtractVelocity: direction backwards (Down adds,
  forward subtracts).
- C0:81ED WorldMap_FindLandingDestination: said a 4x4 region; it is a 16x16 grid (bits 8-11).
- C0:8B3D Screen_StartMosaic: the carry meaning was the wrong way round.
- C0:B851 Field_TryTalk: said map object record bytes 6-7; it reads actor bytes $3E/$3F of the
  object's slot.
- C0:BB32 Door_ReplaceTilesAbove: the lower tile goes in the actor's own row, not the row above.
- C0:BFA2 RingMenu_ScrollCamera: said it moves the camera down; the view scrolls up.
- C0:C1E7 Field_NmiDialogueWindow: said HDMA window channels; it writes CGADD/CGDATA.
- C2:7A29 GreatViper_TriggerDefeatEvent: without a defeatEvent it waits forever (it does not free).
- C2:8DC1 Dragon_TestNear: said both |dx| and |dy|; carry is set when either one reaches $30.
- C2:9DDF ProjectilePull_Pull: said "$50 beside and $28 below"; it lets go on any one of three
  tests (60 frames, target y < parent y + $28, target x past parent x -/+ $50).

Others: WorldMap_UpdateSpinAndSound, WorldMap_InitDisplay, WorldMap_NmiPaletteAndWindow,
WorldMap_Restart, Joy_ReadHardware, WorldMap_DrawFlammie, DrawFlammiePart1/2 (every 8 frames, not 4),
WorldMap_PutSpriteBlock, Oam_HideRest, WorldMap_DrawPartyFlying, WorldMap_DrawPartyMembers;
Globe_Nmi, Globe_NmiSetMatrix, Globe_Run (only R), FlatMap_Nmi, FlatMap_Run (only L), FlatMap_RenderRows,
FlatMap_UploadHalf, FlatMap_Build, FlatMap_SaveVram, Character_ChargeAttack (colour pairs by slot),
Oam_HideUnused, Controller_ReleaseCharacter0, Field_ShiftPartyAndPanCamera (+$0F is hideTimer),
Field_NmiUploadHudAndTiles, Map_DrawPiece, Map_DecodePieceTokens (the last three return with rts);
DoomsWall_FireShot, WallFaceCaster_FollowEye (+$18 = right), WallFaceOverlay_StartLeft/FollowRight,
LimeSlime_ChangeElement (0-3), LimeSlimeFlash_Start, ManaBeast_MoveDecelerating / MoveYDecelerating /
Move and Projectile_Move (speeds are 16.16; the slow-down is 1/256 pixel a frame, not 1.0),
ManaBeast_StartFlyIn, ManaBeast_ShowRisingForm (7 in 17, not 7 in 16), ManaBeast_UpdateMatrix,
ManaBeastGlow_Start / Projectile_Start / ProjectileColorCycle_Begin / ProjectilePull_Start (word $22
is Actor::screenY, not paletteRows).

## Renames

- engine_2 local label C0:BC00 `unreachedRts` -> `return` (it is reached; the eol saying "unreached
  rts" was false and is deleted).

## Other fixes

- engine_1 operands.txt: `C0:823C WorldMap_Destinations+1`, `C0:8243 WorldMap_Destinations+2`.
- object_4 operands.txt: `C2:7E57` and `C2:7E8F` `SetupObj_BodyBoxes+1` (printed
  Math_SineQuarterBytes+298); `C2:8F20 .loword(actors+3*.sizeof(Actor)+ManaBeast::phase)`.
- object_4 context.txt: `C2:EFBE-C2:EFDC D=$0200 DB=$7E scope=setupObj`, so GreatViper_ReleaseTargetQuiet
  prints `z:<setupCurObject` and not `z:$87`.
- object_4 comments: the C2:9445 pre comment named a label that does not exist (Spell_BeginCastFar ->
  Stub_Spell_BeginCast); history removed from the ProjectileNoCellTiles_Update header.
- Raw DC:E5xx-E7xx table addresses in the Dragon and Projectile headers given as
  `ScriptedObj_ConstPool + $nnn`; C0:0027 given as Stub_BattleMsg_QueueAttackName.
- engine eols deleted: C0:BC00 (false), C0:CBD8 and C0:C4F1 (placeholder names, now in ram.txt);
  C0:9A60/9A76 fixed; C0:81ED fixed.
- `ram_7E…` placeholders named (all only written, never read, unless the note says otherwise):
  engine_1 `7E:0001 turnStepCopy` (WorldMap_Turn), `7E:1058 flashSavedBrightness`; engine_2
  `7E:0012 globeDrawClearedWord`, `7E:0004 globeRowClearedByte`, `7E:0006 globeRowClearedByte2`,
  `7E:0057 fieldLoopClearedByte`, `7E:0010 talkActorCopy`, `7E:0094 mapHeaderByte6`,
  `7E:0017 stampPlaceCountHi`; horizonFadeHdma in= gains WorldMap_UpdateViewFade.
- 7E:0099 named `mapHeaderBit8`: Map_LoadHeader sets it to 8 when bits 6-7 of map header byte 5
  are %01, else it stays 0 (Field_ClearDirectPage runs before Map_Load). It is passed in A to
  Stub_RingMenu_Run and the shop stubs, and bit 3 goes into FxSpellEffect::flags. What it means in
  the game is not proved, so the name says only where it comes from.

## Audit §7 / §8

Applied in these modules: raw address citations replaced by names; the callees of Map_Load named;
the history in the C0:BC01 Map_RequestLoad header removed. There were no §7 operand items for these
modules that needed a MATCH check beyond the operands above (all MATCH).

## For other agents / not done

- db/modules/module_e_2/comments.txt line 228 (C1:39CD head, hdr-d's module) still says
  `flags = ram_7E0099 bit 3`; it should say `mapHeaderBit8 bit 3`.
- Retail bug noted, not changed: Controller_ReassignCharacter reads actor slot 4 ($0800 offset) for
  character bit 4.
- Not checked: whether the projectile kind numbers in the Projectile*_Update headers (kinds 0-30)
  match the kind table (taken as given); the meaning of SetupObject word $22 for set-up objects
  (named only as Actor::screenY); routines outside the three modules.
