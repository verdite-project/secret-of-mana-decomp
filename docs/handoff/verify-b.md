# verify-b: header check of field, worldmap, actor, party

Independent check of every routine header comment in these four modules against the code (listing
margins for M/X widths, every In/Out, flag, number, order and caller/callee claim). The 267
routines in build/fix2/recheck.tsv were skipped as the brief says. Per-routine verdicts, each with
the deciding instruction: build/verify-b/progress.tsv (417 rows).

Build: `python tools/build.py --build-dir build/verify-b/full --strict-assets` prints MATCH;
`python tools/lint.py` ends `lint: 0 error(s), 0 warning(s)`.

Note: the working tree is shared. Commit 540001d (verify-a, merged as #78) already took in my
edits made before it, among them all of the worldmap and party ones. My later actor and field
edits are uncommitted in db/modules/actor/comments.txt and db/modules/field/comments.txt.

## Routines checked

| module   | routines checked | skipped (recheck.tsv) | E | I | W | open |
|----------|-----------------:|----------------------:|--:|--:|--:|-----:|
| field    | 163 | 93 | 7 | 1 | 9 | 1 |
| worldmap | 159 |  0 | 9 | 1 | 5 | 0 |
| actor    |  51 | 86 | 5 | 0 | 7 | 0 |
| party    |  44 | 28 | 0 | 0 | 7 | 0 |
| total    | 417 | 207 | 21 | 2 | 28 | 1 |

All 417 were checked; I did not stop early.

## Fifteen worst corrections

1. Tileset_Load (C2:A000): said the metatile sets come from mapHeaderByte1 bits 7/6. The code runs `bit z:mapHeaderByte1` with 16-bit A, so it tests bits 7/6 of mapHeaderArg (header byte 2).
2. Tileset_UnpackMetatiles (C2:A069): same mistake, at A0D5.
3. WeaponTrail_TestHit (C2:C5B4): said both axes are tested against hurtBoxSize + 16. One 16-bit add into trailHitWidth also writes trailHitHeight, so y is tested against the high byte of hurtBoxSize + 16 (+ carry), and only x uses the low byte.
4. Gfx_RotateBytesLeft (C1:F804): said it rotates left. It does `lsr` on a copy and then `rol`, so bit 0 is kept, bit 7 is lost and the value is (b << 1) | (b & 1).
5. Bg3_ExpandShiftedTiles (C1:F7CF): said the tiles are "rotated left". They are shifted left with bit 0 kept (see 4).
6. Globe_DrawMap (C0:AA14): said 64 rows. It draws 128: globeDrawRow steps by 2 from -$80 until it wraps to 0.
7. Globe_NmiFade (C0:A6D4): said it steps INIDISP toward a target. There is no target: each step is driven by globeFadeCounter (fade in 1-$3F, fade out $80-$FF), and the step that reaches 0 writes nothing.
8. FlatMap_HandleInput (C0:AC95): said every half switch happens only when the other half is shown. The wraps past 0 / $1FC switch without that test.
9. WorldMap_DrawFlammiePart2 (C0:9B9A): said that with no Up/Down it uses the first frame word. It uses the second (Y = X = 2).
10. WeaponTrail_Draw (C2:C3E5): said the second kind-2 piece is 16 px behind the facing. That holds only for up / down; for right / left it is 16 px ahead (`adc #$10` for direction 2).
11. WeaponTrail_SteerToTarget (C2:C681): said the step is 0 within 8 px. Within -8..7 the step is the distance itself, so the trail lands on its target.
12. AnimScript_Cmd3Byte (C1:D52A): said nibble values 8-15 are negative. 8 gives 0, and zSpeed reads 9-15 as -1..-7 while x / y read them as -7..-1.
13. PaletteAnim_SetupEntry (C2:BCD9): said the kind is in bits 5-6. It is byte >> 5, so bits 5-7; bit 7 adds 4.
14. Map_InitMarkerSprites (C2:ADEE): said four 4bpp tiles. It makes five upload calls, which write five tiles.
15. World_BuildOam (C1:FDE4): said it always clears oamHighBuffer 16-19 and worldOamClearedWord. The skip path (FDEB/FDEF) leaves them alone.

Other E: World_LoadPalette (only row 0's colour 0 is zeroed), Globe_InitPpu (leaves 8-bit A, not
16-bit), WorldMap_UpdateAltitude (the below-$20 frame gating applies only when A is not held),
Character_ChargeAttack (the early rts at B380 leaves 8-bit A), Object_FindFreeOrOffscreenSlot
(cloneSourceActor is set only once an occupied slot has been tested), IrisEffect_DrawSparkle (a
phase wrap restarts the phase at 0; pulse = $100 - sine(255 - phase); x uses the sine and y the
cosine, not the reverse).

I (incomplete or imprecise): WorldMap_SetRotationMatrix (B must be 0, which both callers ensure;
added to In), IrisEffect_Animate ("irisShrinking = $FF" is really `dec` of a scope byte that
nothing clears).

W (raw numbers now named, wording only): WorldMap_SetDestination, WorldMap_Turn, WorldMap_ScrollSky,
WorldMap_PutSpriteBlock, FlatMap_SaveVram, Actor_StartAttack, Actor_StartSwing,
Character_ChargeAttackA8, Field_PadToActor, Field_HandleActionButtons, Field_TryTalk,
Controller_TakeCharacter, Controller_ReassignCharacter, Collision_TestBoxOverlap,
AnimScript_ExecCmd1Byte, Actor_ReadGroundTile, Party_InitCharacter, AttackAnim_Choose,
AttackAnim_GetTargetRange, Actor_LoadAnimFrameTiles, Actor_DmaFrameTiles, Object_CloneActor,
Party_IsCharacterAvailable, Actor_ResetAttackCharge, Party_StopIfIdle, Party_TryStartDash,
WeaponTrail_Start, WeaponTrail_HitTargets.

## Names I think are wrong

- Gfx_RotateBytesLeft (C1:F804) -> e.g. Gfx_ShiftBytesLeftKeepBit0: it does not rotate.

## Wrong notes outside my files (not edited; for whoever owns them)

- db/modules/field/ram.txt, mapHeaderByte1: says its bits 6/7 pick the metatile sets. They are mapHeaderArg's bits, read through a 16-bit `bit` (see corrections 1-2).
- db/modules/worldmap/ram.txt, roamerDriftTimer: says its bits 6-7 give the drift direction. They are roamerDriftSeed's bits, read through a 16-bit `bit`.
- db/modules/actor/ram.txt, trailHitWidth: says the trail box size is $08 / $10. The code uses $10 / $20. trailHitHeight is filled by the high byte of the same 16-bit add (see correction 3).
- db/modules/actor/structs.txt, WeaponTrailSlot::doublePieces: "the second 16 px behind" is true only for up / down (see correction 10).

Quirks seen (true code, headers left alone): NmiSetPpu writes perspM7BHdma+8 twice; Globe_InitPpu
has a dead `inc a`; FindColourRange has a dead `lda #$03`; Map_LoadFrame's `rol drawPieceId+1`
keeps old high bits; Ppu_ResetRegisters' window loop also clears TM/TS/TMW; WeaponTrail_Update's
upward step subtracts advance + 1; WeaponTrail_TestHit / IsNearTarget compute screenY - height - 1.

## Left open

- Field_DrawBg3SceneColumn (C0:A4EE): "uploads 18 tilemap words". Field_NmiUploadHudAndTiles sets only DASL7 = $18 and leaves DASH7 to whoever wrote it last, so the count is $18 bytes (12 words) unless DASH7 is nonzero. I could not decide this from the code.

## Not checked

- Claims that rest on routines outside these modules, taken on trust: Actor_StartSwingFar's AI action numbers; Field_ReturnToSavedMap's Camera_RestoreBackup claim; Field_UpdateBg3Scene's held-code claims; Controller_ReassignCharacter's status values (taken from constant names); Hud_RedrawNumbers' "combat event code 3"; Actor_ResetAttackCharge's "action 7"; SplitScreen_Setup's "only when lastDoor = 0" (Map_Load's side not read); WeaponTrail_CheckTileTrigger's "X preserved" (taken from Event_TriggerFar's header).
- Map_LoadTileGraphics' In claims, and Tileset_ReadRawWord's bit assembly (only skimmed).
- PaletteAnim_SetupEntry: "01:BEFD lies inside Map_TestTileShapeHorizontal".
- World_LoadMarkerGraphics: "16th word lands on oamBuffer+0".
- The 207 skipped recheck.tsv routines. Inline (eol/pre) comments were checked only where they sit inside routines I checked.
