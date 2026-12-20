# ctx2-a: second struct-context pass over engine_1 .. engine_7

Goal: name the placeholder operands (`ram_7Exxxx` / `ram_7Fxxxx`) left by the first pass
(docs/handoff/ctx-a.md), mostly per-routine scratch in the low direct page, using the PR #35
generator features (stacked scopes, routine-local `in=` names, `X=ptr`/`Y=ptr`, views).
Build `build/ctx2-a`: MATCH; `python tools/lint.py`: 0 errors, 0 warnings.

## Placeholder uses (distinct placeholders)

| module   | before     | after      |
|----------|------------|------------|
| engine_1 | 364 (61)   | 99 (46)    |
| engine_2 | 412 (55)   | 186 (38)   |
| engine_3 | 456 (28)   | 206 (18)   |
| engine_4 | 190 (16)   | 92 (10)    |
| engine_5 | 518 (19)   | 42 (10)    |
| engine_6 | 316 (35)   | 217 (30)   |
| engine_7 | 504 (44)   | 158 (31)   |
| total    | 2760 (116) | 1000 (97)  |

"Before" is the generated source when this pass started (it already had ctx-a's engine_3
context block). Count: `grep -o "ram_7[EF][0-9A-F]*"` over `build/ctx2-a/src/engine`.

## What was added

Routine-local RAM names (`in=`), per module: engine_1 44, engine_2 44, engine_3 38, engine_4 25,
engine_5 47 (the three demo names also had their `in=` lists extended to the horizontal step
tests), engine_6 13, engine_7 76; 287 in all. Two scoped worldMap names in engine_1
(altitudeCoast 7E:006A, altitudeCoastMask 7E:006B). A sample:

- engine_5 step / sidestep / contact tests: `stepProbeX`, `stepTileX`, `sidestepSideCell`,
  `contactGapX`, `contactDistX`; Party_StrikeMapTile `strikeCellPtr`, `strikeTileAction`;
  TileAnim2 `transposeRows`, `wideSrcRight`.
- engine_1 Flammie sprite blocks (`spriteBlockRowsLeft`, `flammiePose`), perspective tables
  (`perspLineDivisor`), auto-flight aim (`targetDistX`, `aimNumerator`), landing tests
  (`landingTile`), shadow window (`shadowHalfWidth`).
- engine_2 Map_DecodePieceTokens (`pieceSourceRow`, `pieceCopyDistance`, `pieceRepeatTile`),
  flat map (`flatBits012Sum`, `flatPixelColour`), globe (`globeViewX`, `globeRowHalfWidth`,
  `globeUploadPart`, the bank-$7F `globeRowTables`), Field_TryTalk (`talkReachX`),
  Door_ReplaceTilesAbove (`doorCellPtr`), Character_ChargeAttack (`chargeMaxLevel`),
  RingMenu_ScrollCamera (`ringPartyTopY` then `ringCameraShift`).
- engine_3 frame / weapon piece parsers (`frameHeader`, `frameTileRun`, `framePieceTile`,
  `weaponOffsetX`), Actor_UpdateAnimation (`animTableEntryPtr`, `animFrameEntry`,
  `animWeaponOffsetPtr`), Party_FollowLeader (`followLeaderX`, `followGapX`, `followSpeed`),
  spawn window (`spawnLeft1`, `spawnWidth`).
- engine_4 missiles (`missileHeading`, `missileFracX`, `steerMajorDist`, `steerTurnStep`,
  `chainSlotNew`), number pop-ups (`popupNumber`, `popupDigitMiddle`).
- engine_6 TileGfx_LoadRun (`tileGfxSource`, `tileGfxTilesLeft`, `tileGfxListPtr`),
  Event_OpIfActorByte (`ifFieldValue`), Hud_DrawNumber (`hudLeftAlign`).
- engine_7 roamer projection (`projDepth`, `projLateral`), piece morph (`morphStepX`),
  palette animation / blend (`blendFraction`), tint, iris (`irisRowsLeft`, `sparkleRadius`),
  weapon trails (`trailStepX`).

Narrow contexts (cross-scope, step 3): `scope=spriteFrame` for Sprite_StartPieceMorph /
Sprite_SetupPieceMorph (C2:A480-A631), `scope=mapHeader` for PaletteAnim_Setup (C2:BC7E-BCD9)
and Map_LoadTileGraphics / TileGfx_LoadList (C1:F403-F456), `scope=tileAnim2` for
TileAnim2_TransposeTile, `scope=animScript` for the script read in Actor_UpdateAnimation
(C0:F589-F5F1), and `scope=+worldMap` on single instructions or short runs where field / event
code touches the flight variables: flightMode (Map_Load, Event_OpTriggerWorldSpot,
Event_OpSystem, World_LoadSpriteTiles, World_LoadPalette, sub_C1FAAF, Screen_ReloadState,
Field_ResetState), flightX/Y, flightHeading, flightSpin (Event_Trigger, Event_OpSystem),
flightSpin / flightAltitude (Field_UpdateMapChange before `jmp WorldMap_Run`) and the initial
flight state in Field_ResetState. One operand override: C2:BC53 `bgPaletteShadow-2`.

## Overrides removed (step 4)

All 40 numeric `$00NN` overrides ctx-a wrote for pointer walks are gone, replaced by
`X=ptr` / `Y=ptr` context ranges (engine_2: 3, engine_3: 12, engine_6: 8, engine_7: 17).
The generated text did not change, except that the FlatMap_RenderBlockRow range (C0:AF42-AF61)
also turned the five `ram_7F00xx,x` placeholders of the same rol run into plain offsets.

## Actor struct (step 6)

The "union" at Actor $D0-$DA is not a union: every user (Actor_BuildWeaponPieces,
Effect_StartNumberPopup / Effect_CloseNumberDigits, Sprite_SetupPieceMorph /
Sprite_StepPieceMorph, Actor_StepSwingArc, drawn with X = actor | $E0D0 by Oam_AddPieces)
treats it as an array of 4-byte sprite pieces (x offset, y offset, tile word), counted by
effectPieceCount. Added one field: `$D0 $28 effectPieces` (ends at paletteOffset $F8; the
weapon parser allows at most 10 pieces). 30 operands now read `Actor::effectPieces+n`.
No views added. $110-$13F is not done: see below.

## What remains, by reason

- **Meaning not proven / changes too often**: 7E:004B (sign flags, no writer found), 7E:009E,
  7E:0099 (set to 8 by Map_LoadHeader when header byte 5 & $C0 = $40; shops get it in A,
  Fx_BeginSpellEffect tests bit 3 - not enough to name), $03 in Sprite_ParseFrame /
  TileGfx_LoadRun (low halves of rotates), $01 in Sprite_ParseFrame, $06 (piece count, written
  but read elsewhere), Character_ChargeAttack $03.
- **World map HDMA tables**: 7E:0FD8-0FFE (WorldMap_NmiSetPpu, 21 uses), 7E:1000-17FF and
  7E:0C00-0DC0 need WorldMap_InitHdma (C2:ADAA) read first. The world map borrows
  tileStreamList's RAM, so `tileStreamList+768` at C0:89E4 and in
  WorldMap_FillPerspectiveTables0/1 is wrong there (an `in=` name over that range would fix it).
- **Actor $110-$13F**: three 16-byte sub-records (missile slots, effect piece lists: +0 state,
  +2 heading, +3 speed / piece count, +6 target, +8 x, +$A y, +$C fraction / buffer offset),
  used with Y = actor | slot offset by the missile code and with X = actor plus fixed
  272/288/304 offsets by Actor_DecodeWeaponPieces; some bytes (286, 292) are per-actor values
  inside record 0. Naming it well needs a survey of all ~350 uses and probably a separate
  record struct; not started.
- **Small returns** (stopped there): engine_6 has 217 uses spread over 67 routines, 57 of them
  with 8 or fewer; engine_3/engine_7 likewise. Next targets if someone continues:
  Actor_BuildSwingArc (31), WorldMap_NmiSetPpu (21), WeaponTrail_Update (15),
  Event_Trigger (14), Actor_ApplyGroundEffects (13), World_ExpandMode7Tiles (13),
  Party_HandleDashInput (12), Spell_GetTripleSprite (12), Camera_BuildSavedState (12).
- **Not in my lane**: C0:7777 (ring menu, ctx-c's module): `ldx esPickedOwner` then
  `actors+Actor::actionKind,x`; esPickedOwner looks like an actor offset, so the field is
  probably right. Iris C2:C976-CEC1: checked, its only Actor operand (C2:CD79, Y = $0200)
  indexes a real actor record; nothing to change.

## Proposed renames (not applied)

- engine_3 has the generic `animScriptPtr` only in the animScript scope; my
  `animTableEntryPtr` covers the table lookup before it. No rename needed.
- `tileStreamList` usage in the world map routines: rather than renaming, add world-map
  `in=` names over its RAM (see above).

## Tool notes

No generator problems. Lint correctly rejected `in=` naming a label that is not a routine
start (FlatMap_UploadHalf, Effect_CenterOneDigit); ranges work there.
