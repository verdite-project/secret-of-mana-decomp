# hdr-i: header check of engine_6 and engine_7

Every routine header in engine_6 (C1:D42A-C2:0000) and engine_7 (C2:A000-C2:D057) was read
against the code and rewritten where it was false, incomplete or cited raw addresses of named
things. Build `build/hdr-i/full` MATCH (SHA-1 8133041a...), `tools/lint.py` 0 errors, 0 warnings.
Per-routine verdicts: `build/hdr-i/progress.txt` (not tracked).

## Counts

| module | routines | entries | false | completed (fix) | written from nothing | ok as it was |
|---|---|---|---|---|---|---|
| engine_6 | 180 | 1 | 28 | 99 | 6 | 48 |
| engine_7 | 117 | 3 | 17 | 80 | 6 | 17 |

45 of 301 headers (15%) held a false statement; all were corrected. "fix" covers missing
In/Out/traps, raw addresses of named things and incomplete effects.

Ten worst false statements:

1. WorldMap_ProjectPoint: "A = direction index" - A is a size index, 7 - distance / 32; so
   WorldMap_DrawRoamingSprite picks its piece list by distance, not direction.
2. WeaponTrail_CheckHits / WeaponTrail_SteerToTarget: "homing records steer to their target" -
   kind 3+ trails fly back to their owner (actor X) and end within 8 pixels of it; CheckHits
   drops WeaponTrail_Update's return address (pla pla) on that path.
3. Layer_SetWaveFromTable: "parameters from Map_ScrollPresets + 2 * n" - it reads the words at
   Map_ScrollPresets + X (the preset record itself); the A * 2 it computes is never used, and it
   sets mode 3 on axes Y+$10 / Y+$20.
4. Math_DivideBy10 (engine_6): divides Y, not A.
5. Hud_DrawFrame: "In: X = character" - X is the VRAM address.
6. Event_OpGatherParty: "walks the other two to the leader" - it stops them.
7. Event_OpCombineFlag: "jumps when the result is not zero" - a zero result retries without
   stepping; its local labels were misnumbered (see renames).
8. Math_MultiplySigned: "X * WRMPYA" - the result is X * WRMPYA / 256.
9. WeaponTrail_LoadTiles: "loads the trail tiles (Gfx_WeaponTiles)" - it writes 8 tile-stream
   words to [effectStreamPtr] + $40; no Gfx_WeaponTiles access.
10. Event_OpIfTrigger: "jumps if started by a given trigger" - it runs the next op if the trigger
    actor is character n.

Others: Tileset_Load (order of expand / unpack), Tileset_AddDeltaWithAttributes ("same" coding:
it is not), Sprite_StartPieceMorph (wrong caller), Sprite_AddMirroredPieces (-(n+16), not
-(n+15)), WorldMap_OrbitRoamingSprite (no orbit), WorldMap_DrawRoamingSprite (field entry comes
$5C contact frames plus a 256-frame flightFrozen count later), Item_BeginUseEffect (saved range),
WeaponTrail_SetSpeed (from attackLevel and kind, not direction), IrisEffect_DrawSparkle, Hud_DmaTile
(immediate, not queued), Hud_RebuildFar / Hud_RebuildSynced, Bg3_LoadTiles, World_LoadPalette,
World_ReadBackVram, Party_WrapX, Event_OpSound, Event_OpSetFlag, Event_OpStartAction,
Event_OpSetBackdrop, Event_WaitMovesDone, Actor_LoadPaletteById, Actor_LoadPalette.

Headers written from nothing: AnimScript_ExecCmd2Byte, Event_OpSystem, Event_OpWalk,
Event_OpStall45/46/47 (engine_6); Map_ApplyScrollPresetFar, Map_ApplyDisplaySettingsFar,
Actor_StepSwingArcFar, WorldMap_RotateTermsA/B, Controller_RefuseCharacter (engine_7).

Traps now in headers (selection): Event_OpIfController loops forever when the high nibble is 0
and controllerCharMask byte 0/1 has bit 7; Object_CloneActor returns X = Y and DB = $7E (MVN);
World_LoadMarkerGraphics copies 16 words for a 15-colour palette, the 16th lands on oamBuffer+0;
PaletteAnim_SetupEntry with bit 7 clear uses the multiplier's previous product; kind-3 blends go
toward 15 words at 01:BEFD, inside Map_TestTileShapeHorizontal; Math_MultiplySigned takes the sign
from the caller's ldx N flag.

## Renames

- engine_6 local labels: C1:F193 opBit4Or -> opBit5Or, C1:F199 opBit3Or -> opBit4Or
  (Event_OpCombineFlag: after five lsr the carry is operand bit 4 -> C1:F199; the next lsr gives
  bit 5 -> C1:F193).
- engine_7 routines: Map_UploadMarkerTilesTop -> Map_UploadMarkerTilePlane0,
  Map_UploadMarkerTilesBottom -> Map_UploadMarkerTilePlane1 (each writes one 4bpp tile: 8 bytes
  to VMDATAL (plane 0) / VMDATAH (plane 1) of words 0-7, then 8 zero words; not upper / lower rows).

## Placeholders named (ram.txt, routine-scoped)

engine_6 (0 left): opIfTriggerUnusedA (7E:0000), worldOamClearedWord (7E:0010),
keptRingCameraShift (7E:001F, the open item in Screen_RestoreAfterMenu: ringCameraShift pushed
around Screen_ReloadState because Map_ReloadTileGraphics writes mapHeaderPtr+2 there;
Field_OpenRingMenu reads it again). 7E:1058 was already `flashSavedBrightness` (engine_1).
engine_7 (0 left): morphTargetCountCopy (7E:0006), displaySettingByte4 / displaySettingBytes56
(7E:0024 / 0025), roamerPieceZero / roamerPieceCountCopy (7E:0003 / 0004), irisStepWholeHigh
(7E:0009): each written, no reader found (notes give the reason). New locals flatMarkerX/Y,
flatMarkerHalfShift for FlatMap_GetMarkerPosition.

## Other fixes

- engine_6 operands: World_SyncArrivalBottomRows prints arrivalTiles+$3C0 /
  arrivalTilesShown+$3C0 (was actors+$A00/$E00+weaponLevels).
- engine_7 context: C2:A801-C2:A914 D=? -> D=$0000 (Globe_Nmi sets D = 0 at C0:A65D before
  Globe_UploadMarkerOam; FlatMap_Run runs under engine_2's D=$0000 range); the old comment "they
  use no direct-page variables" was false (frameCounter, flightMode, globe view). engine_7 operands
  C2:A8CA/A8F7/A8FA/A902/A905 print flatLowerHalf / globeViewX / globeViewY (engine_2 names).
- engine_7 ram note colourRangeEnd corrected: it is the last colour of the range, and 15 (not 3)
  when no colour qualifies (the lda #$03 is overwritten by tya).

## For other owners (not edited)

- db/global/structs.txt, Actor (proposed lines):
  `  $2E 1 trailHitMask         # targets this attack's weapon trail already hit: bits 0-2 = characters 0-2 (object's trail) or slots 3-5 (character's trail); WeaponTrail_HitTargets sets, WeaponTrail_Start clears`
  `  $85 1 aiHoldCharge         # non-zero: the AI keeps charging this character's attack (Field_HandleActionButtons C0:B823-B845, mapEntityMode bit 7); Ai_RunAndApplyAction writes 0 / $80 (C1:D9A0, C1:D9F9), cleared at C0:B350 / C0:B37C and by Actor_ResetAttackCharge`
  `  $8D 1 trailRestream        # raised by WeaponTrail_Start; Sprite_StreamCharacterTiles clears it and streams the last tile pair once more`
  `  $8E 1 groundAttr           # attribute byte 1 & 7 of the tile under the actor (Actor_ReadGroundTile C1:DF8D); copied by Event_OpPartyAdd (C1:ECD6), cleared by Actor_LoadAnimFrameTiles (C1:FB80)`
  +$01: written 0 only, by the 16-bit slotState stores in Event_OpPartyAdd / Event_OpPartyRemove
  (C1:ECAE, C1:ED0D). +$46: only cleared (as a word with +$47) by Actor_ClearMotionState; no
  meaning found. +$92: lies inside framePieces ($90-$9F) = framePieces+2, the first piece's
  tile / attribute word (WeaponTrail_SetPosition takes its priority bits).
- engine_3 ram.txt `7E:CB00 $40 mapLoadClearedBlock ... no reader found in any module` is
  not true: IrisEffect_LoadSparkleGraphics DMAs from 7E:CB00 (C2:CDE2, C2:CDFA) and
  WeaponTrail_LoadTiles queues $CB00 as a tile source (C2:BFE7): it serves as a blank tile.
- engine_2 ram.txt: globeViewX / globeViewY / flatLowerHalf could add FlatMap_GetMarkerPosition
  to their in= lists (then the engine_7 operand overrides can go).

## Audit items

- §7 engine items in my modules (Palette_StepTint, Field_SelectNextCharacter) applied by ctx4:
  verified true, not re-applied.
- §8: 7E:E700 already settled (worldPartyFramePieces); 7E:1058 named by engine_1;
  `mapEntityMode` bit 7 writer = Event_OpIncFlag flag 0 (C1:EC61 eor #$80); the $8E doubt:
  $8E writers listed above (values 0-7); Sprite_StreamCharacterTiles now reads +$8D, which
  WeaponTrail_Start raises.
- Field_AnimateObjectsGroup1-3 are in engine_3 (hdr-h); their headers already say that with
  mapEntityMode bit 7 each animates only slot 3 / 4 / 5 through Object_AnimateOne (checked).

## Not checked

Data blocks with heads (WorldMap_HdmaSetup, AnimScript speed table, roamer piece records,
sparkle records) were not reviewed. Callers' claims outside my modules were read only where a
header of mine depends on them.
