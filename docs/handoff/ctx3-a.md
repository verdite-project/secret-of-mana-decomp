# ctx3-a: third struct-context pass over engine_1 .. engine_7

Goal: bring down the placeholder operands (`ram_7Exxxx` / `ram_7Fxxxx`) left by ctx-a and ctx2-a, and
finish the shared `Actor` record (the effect area `$110-$13F` above all).

Checks: `python tools/dis/reloc.py` (changed: nothing), `python tools/build.py --build-dir build/ctx3-a`
prints **MATCH**, `python tools/lint.py` ends `lint: 0 error(s), 0 warning(s)`.

## Placeholder uses (distinct placeholders)

| module   | before    | after    |
|----------|-----------|----------|
| engine_1 | 99 (46)   | 48 (18)  |
| engine_2 | 186 (38)  | 133 (32) |
| engine_3 | 206 (18)  | 126 (17) |
| engine_4 | 92 (10)   | 68 (7)   |
| engine_5 | 42 (10)   | 30 (9)   |
| engine_6 | 217 (30)  | 142 (22) |
| engine_7 | 158 (31)  | 81 (27)  |
| total    | 1000 (97) | 628 (64) |

"Before" is the committed `src/engine`, "after" is `build/ctx3-a/src/engine`. Besides these, 309
Actor operands that printed as raw `actors+272` .. `actors+319` now have field names, and 70 more
for the new plain fields (`actors+67` -> `Actor::offscreen` and the like).

## 1. Actor `$110-$13F`: the effect work area

Every user was read (Spell_* missile code, Effect_* on-target / number pop-up code, swing arc,
piece morph, weapon pieces, Object_DrawSprite). The 48 bytes are one area whose layout depends on
the effect in `effectState`, so they are views. **Tool limit**: an `of=Actor` array operand
(`actors+$110,x`) is never smaller than the struct, so `X=Actor:view` contexts cannot select a view
for it; the view fields are written with operand overrides instead (232 lines in
engine_3/4/6/7 `operands.txt`, each section headed `ctx3-a`).

Plain fields (true for every user, so no override is needed):

| field | evidence |
|---|---|
| `$110 1 effectKind` | spell kind byte (spell record byte 1) copied by Spell_SetupMissiles / Effect_StartOnTarget; 4 = chain missiles (Effect_AnimateMissiles, Spell_UpdateMissileSlots), 5 = swing arc (Actor_BuildWeaponPieces -> Actor_BuildSwingArc), >= 5 with bit 6 of $114 = morph (Object_DrawSprite) |
| `$110 $30 effectWork` | umbrella for the area; offsets nobody understands print `effectWork+n` (one left: C1:8A82) |
| `$111 1 castFlags` | Spell_StartCasting: bit 7 several targets, low nibble level; copied to the target's pendingSpellFlags (Spell_RecordPendingHit); high byte of the effect block (Spell_GetCasterEffectBlock) |
| `$118 2 effectX`, `$11A 2 effectY` | Object_DrawSprite draws the effect pieces at screen + these; missile slot 0 position, number pop-up shift / arc, on-target drift (Effect_MoveOnTarget) |

Views (selected per instruction by override):

- `missiles`: `$110 $30 missileSlots` = three `MissileSlot` records (new struct, engine_4/structs.txt):
  `kind`, `heading`, `speed` (+2 a frame up to `maxSpeed`), `delay` (5/15/25), `maxSpeed`,
  `target` (actor offset, bit 15 = none), `posX`/`posY` (offset from the caster), `fracX`/`fracY`
  (Spell_SteerTowardTarget remainders). MissileSlot view `trail` (effectKind 4, chain missiles):
  `trailBytesDelay` (+2), `trailBytes` (+3, 4 * pieces in the piece ring, Actor_DecodeWeaponPieces),
  `trailOffset` (+$C, offset in the 64-byte ring at spritePieceBuffers+$60, rotated by
  Spell_RotateMissiles). Evidence: Spell_UpdateMissileSlots calls Spell_UpdateMissile with
  Y = 0/$10/$20; Spell_SetupMissiles writes all three records field by field.
- `missileChain`: `chainSlot` $11E (slot moved next, 0/$10/$20, Spell_SteerMissilesStep),
  `chainStepTimer` $124 (Spell_RotateMissiles steps at 2 and 0; 5 from Spell_SteerMissiles).
- `onTarget` (EFFECT_ON_TARGET and item effects): `effectSpeedX/Y` $11C/$11D (signed magnitude,
  Effect_MoveOnTarget), `effectMoveDelay/Timer` $11E/$11F, `effectItemId` $121 (Menu_StartItemEffect),
  and the fields saved while the effect runs and restored by Effect_RestoreTargetState:
  `savedZSpeed` $122, `savedColorCycle2Hi` $124, `savedActionKind` $128, `savedAnimCallActive` $129,
  `savedAnimReturnPos` $12A, `savedColorCycle2` $12E, `savedSpeeds` $134.
- `numberPopup`: `popupPhaseStep` $11C, `popupAmplitude` $11D, `popupPhase` $11E, `popupFadeTimer`
  $11F (Effect_UpdateMotion bounce, Effect_PositionNumberPopup, Effect_LoadNumberColors).
- `pieceAnim` (swing arc, morph): `pieceAnimFlags` $114 (bit 7 morph step, bit 6 arc / morph
  drawn), `arcSourceOffset` $115, `pieceAnimCount` $116 (pieces drawn, low nibble),
  `arcPiecesToAdd` $117, `arcRingIndex` $126 (Actor_BuildSwingArc / Actor_StepSwingArc,
  Sprite_StartPieceMorph, Object_DrawMorphPieces).

## 2. Other Actor fields

| field | evidence |
|---|---|
| `$32 1 removeWhenOffscreen` (view `aiSpawn`) | set to 1 for AI clones / transforms (Ai_RunAndApplyAction); Object_DespawnIfOffscreen frees such actors instead of marking them. A view because set-up objects use $32 as `SetupObject::mapY` and object_1 binds `X=Actor\|SetupObject` in places (5 overrides) |
| `$43 1 offscreen` | Object_DespawnIfOffscreen: 1 = more than 64 px off screen and kept, cleared otherwise; Actor_UpdateAnimation then runs Entity_SpawnScrolledIn; Entity_TrySpawn saves the position of such an actor before reusing the slot |
| `$47 1 colorCycle2Delay` | high nibble = delay (AnimScript $B9), low nibble = countdown (Actor_StepPaletteCycle2) |
| `$86 2 effectTileWord` | Party_InitForMap per character; weapon pieces numbered from it (Actor_BuildWeaponPieces); digits and trails use it with the frame's priority bits |
| `$8A 1 frameTile` | low byte of the OAM word whose high byte is `oamAttr`; Sprite_ParseFrame numbers the pieces from it, Actor_DmaFrameTiles takes the VRAM address, Actor_LoadAnimFrameTiles steps it |
| `$90 16 framePieces` (view `frame`) | Sprite_ParseFrame builds 4-byte pieces at +$90; Actor_CopyFramePieces handles up to 4 and parks the unused at $7F7F; Effect_StartNumberPopup / WeaponTrail_SetPosition read the priority bits of +$92. A view because set-up objects keep actionHandler/state/... at $90-$9F (16 overrides) |

Not named (uses do not prove a meaning): `$01` (written 1/2 by Effect_EndNumberPopup /
Effect_FlagSetupObjectRestore, cleared by Entity_TrySpawn, no reader found), `$46` (only cleared),
`$85` (set $80 / cleared with the attack charge; three uses), `$14E` (no operand left), `$48`
(the ground-effect byte of Actor_ApplyGroundEffects: probably `groundEffect`, its writer in the
collision code not read), `$8E` (Actor_ReadGroundTile stores tile property bits 0-2 there, six other
users not read), `$13`, `$62-$68`, `$1D`, `$2E`, `$36`, `$4E`, `$50-$58` and the rest of the list
`python build/ctx3-a/tools/rawact.py` prints.

## 3. World map borrowing RAM (engine_1/ram.txt, routine-local)

WorldMap_InitHdma copies WorldMap_HdmaSetup to 7E:0FD8 and sets channels 0-5 (data_C2AD7A): M7A
and M7D from 0FD8, M7B 0FE2, M7C 0FEC, BG1VOFS 0FF6 (indirect, two writes), COLDATA 7E:0F00
(indirect, one write). Each table: $60 lines from $1n00, 127 from $1n02, 32 from $0C00 + 64k; page
$10/$0C or $14/$0D from hdmaState bit 2. Names: `perspM7AdHdma`, `perspM7BHdma`, `perspM7CHdma`,
`perspRowHdma`, `horizonFadeHdma`, `horizonFadeLevels`, `perspM7A/B/CLines0/1`, `perspRowLines0/1`,
`perspM7A/B/CTail0/1`, `perspRowTail0/1`, all `in=` the seven world-map routines that use them
(the field uses this RAM as tileStreamList, the mode 7 scene and the globe for their own tables).
`tileStreamList+768` at C0:89E4 and the `tileStreamList+n` operands of
WorldMap_FillPerspectiveTables0/1 and WorldMap_BuildHorizonHdma now read correctly.

7E:004B: `bit z:$4B` with a 16-bit A reads `matrixSigns` (7E:004C) as its high byte; 10 overrides
write it `matrixSigns-1`. Nothing writes 7E:004B.

Original quirk seen: WorldMap_NmiSetPpu stores the page byte to 7E:0FEA twice (C0:8999 and
C0:899C) where 7E:0FF4 would complete the pattern, so channel 2 (M7C) always reads its last 32
lines from page $0C (buffer 0).

## 4. Local names added

80 routine-local (`in=`) names, one scope (`pieceDraw`: `drawPieceCount`, `drawOriginX/Y`,
`drawActor` for Object_Draw .. Object_DrawMorphPieces, Spell_DrawMissileSprites and the three
Spell_Get*Sprite helpers), and three `scope=+spriteFrame` contexts (Actor_BuildSwingArc,
Actor_LoadAnimFrameTiles) plus `in=` extensions of the six weapon-piece names to Actor_BuildSwingArc.
Routines cleared or nearly: Actor_BuildSwingArc, Actor_StepSwingArc, WorldMap_NmiSetPpu,
WorldMap_FillPerspectiveTables0/1, WeaponTrail_Update, Actor_ApplyGroundEffects,
World_ExpandMode7Tiles, Controller_SwitchCharacter, Spell_GetTripleSprite, Camera_BuildSavedState,
Actor_ReadGroundTile, Party_HandleDashInput / Party_TryStartDash, Actor_StepPaletteCycle(2),
Actor_LoadPaletteById, Event_Trigger, Event_OpWalk, Field_ApplyPads / Field_PadToActor,
Actor_CheckTargetTile, Object_DrawSprite and the other piece drawers, Actor_LoadAnimFrameTiles,
AttackAnim_Choose, Map_LoadFrame (flag range part).

Unscoped variables: `flightTargetCellX/Y` 7E:0110/0111 (WorldMap_CalcTargetDistance; Event_Trigger
sets them), `soundPanNibble` / `soundPan` 7E:0118/0119 (Field_QueueActorSound, Actor_ScreenXToPan;
third sound operand in Field_UpdateMapChange), `oamUsedEnd` 7E:0120 (Oam_HideUnused, Map_Load),
`debugComboCount` 7E:002B (Field_HandleMenuButtons / Field_UpdateMapChange).

## 5. Operands changed outside the engine

4, all `stz a:$0047,x` -> `stz a:Actor::colorCycle2Delay,x` in set-up object initialisers
(object_c2102b.s, object_c237f8.s, object_c27802.s x2), next to the other actor-field clears. The
framePieces / removeWhenOffscreen fields were made views precisely so that object code bound with
`X=Actor|SetupObject` keeps `SetupObject::state`, `::mapY` and so on.

## 6. What remains, by reason

- **Meaning not proven**: 7E:0099 (set to 8 by Map_LoadHeader for header byte 5 bits 6-7 = 1,
  `b5_high` in docs/formats/maps.md, readers "not traced"; passed in A to the shop and ring-menu
  entries, Fx_BeginSpellEffect tests bit 3; nothing clears it in the engine), 7E:009E bit 4
  (WorldMap_UpdateAltitude remembers a $10 press while too low and re-queues it into
  controllerNewButtons once high enough: candidate `deferredViewButton`, scope worldMap), 7E:CB00
  ($40 bytes cleared after entityTable by Object_ClearAll, no other user), 7E:011E/011F (header byte 4
  bits 6-7; readers in the ring menu and save code), 7E:0017 in Map_LoadFrame (only cleared).
- **Per-routine temporaries with several meanings** (each needs a careful range-by-range read,
  8-11 uses per routine): Map_BuildColumnLayer1/2, Map_BuildRowLayer1/2, Field_DrawBg3SceneColumn,
  Gfx_LoadEffectTilesByWord, Gfx_ExpandTilesForActor, Tileset_Load, WeaponTrail_ReadTileProperty,
  World_AddObjectSprites, World_BuildOam, Hud_ConvertPercentDigits, Map_ApplyDisplaySettings,
  Actor_LoadAttackRecord, Party_UpdateAttackGauge, Event_CombineFlag, Oam_AddShadowPiece /
  Object_DrawShadow (their $00-$0F differ from pieceDraw).
- **World map row buffer** 7E:0B00-0BFF (WorldMap_UnpackRowAt, WorldMap_PrepareColumn): not read.
- **Globe_InitPpu** 7E:1080-1200: the globe's own HDMA rows, a different layout from the
  perspective tables; not named.
- **Spell_SteerTowardTarget** $08/$0A (9): the ranges ctx2-a gave cover most uses; the rest are
  between those ranges.
- Long tail: about 120 routines with 1-5 uses.

## 7. For other owners (not edited)

- **object_1, C2:0DB2** `stz a:tileStreamList+617` (7E:0E69, SetupObj_UpdateAll): the byte after
  the nine `setupObjectBusy` flags, written here only. Not a tileStreamList entry. Until someone
  reads its use, the neutral form is a numeric override, ready to apply in
  db/modules/object_1/operands.txt: `C2:0DB2 $0E69`.
- **engine_7 labels (loc-a2), Actor_BuildSwingArc**: the first decoded byte ends in the high byte
  of the piece word (y) and is mirrored by flip bit 7 (vertical), exactly as in
  Actor_DecodeWeaponPieces (whose labels say yPositive / flipY). So the x and y labels are swapped.
  Ready lines for db/modules/engine_7/labels.txt (replace the existing ones at these addresses):
  ```
  C2:ABFB local   negativeYScaled
  C2:AC04 local   positiveY
  C2:AC09 local   positiveYScaled
  C2:AC10 local   mirrorY
  C2:AC15 local   decodeX
  C2:AC1E local   negativeXScaled
  C2:AC27 local   positiveX
  C2:AC2C local   positiveXScaled
  C2:AC33 local   mirrorX
  ```
- The engine_4 comments that say "saves target state at $121-$135" and "Two digits: actor +$118"
  still read fine; the fields now have names (savedActionKind, effectX, ...).

## 8. Tool notes

1. `of=Struct` arrays ignore view selection. Minimal example: with
   `C1:8DDE-C1:8E93 Y=Actor:missiles` in a context file, `lda $E110,y` still prints
   `actors+Actor::effectKind,y`, because `_struct_expr` applies struct contexts only to operands
   smaller than the struct and `_ram_expr` calls `_field_expr(st, r)` with no views. Wish: let an
   `X=`/`Y=Struct:view` context also pick the view for an `of=Struct` RAM array indexed by that
   register. That would replace the 253 per-instruction (232 effect-area + 21 view-field) overrides written here.
2. Environment, not the tools: on this machine `python` is a batch wrapper, and a command-line
   argument containing a newline or `|` is mangled by cmd.exe (`||  goto :error` appeared in a
   comment written through an argument). Pass such text through files.

Helper scripts used (not tracked): build/ctx3-a/tools/ (count.py per-routine placeholder count,
permod.py per-module count, odiff.py operand-level diff of two src trees, rawact.py Actor offsets
without a field, gen_actor_ovr.py the effect-area overrides).
