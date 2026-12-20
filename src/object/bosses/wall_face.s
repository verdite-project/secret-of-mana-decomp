; object/bosses/wall_face.s
; C2:7AF4-C2:8455
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export WallFace_Update, WallFaceCaster_FireShot17, WallFaceCaster_FireShot0A
.export WallFaceCaster_CureWall, WallFaceCaster_FireShot10, WallFaceCaster_CastEnergyAbsorb
.export WallFaceCaster_CastFreeze, WallFaceCaster_CastThunderbolt
.export WallFaceCaster_CastEnergyAbsorbDoom

; Handler of the wall (set-up types $58 Wall Face, $61 Doom's Wall = spawnParam 0 / 1, from
; spawn_main in their set-up scripts): moves it (WallFace_AdvanceAndCrush), then runs WallFace_States[state].
WallFace_Update:
    jsr WallFace_AdvanceAndCrush
    ldx z:<setupCurObject
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(WallFace_States),x)

; States: 0 start, 1 intro wait, 2 think, 3 take a turn, 4 SetupObj_CheckDefeated, 5 explosions, 6 fade.
WallFace_States:
    .addr .loword(WallFace_Start)
    .addr .loword(WallFace_WaitIntro)
    .addr .loword(WallFace_Think)
    .addr .loword(WallFace_TakeTurn)
    .addr .loword(SetupObj_CheckDefeated)
    .addr .loword(SetupObj_DeathExplosions)
    .addr .loword(WallFace_DeathFade)

; State 0: frame bank $C7, sprite script $121, clears params and the speeds, sizeIndex 6, targetSlot =
; nearest character, thinkDelay; allocates the two eyes (WallFaceEye_UpdateLeft / _UpdateRight: wall =
; self, spawnParam, hp 1) and their overlays (wall, eye); runs on into WallFace_WaitIntro.
WallFace_Start:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    inc a:SetupObject::state,x
    .a16
    lda #$0121
    jsr SetupObj_SetAnimation
    stz a:WallFace::activePart,x
    stz a:WallFace::lostEyesCount,x
    stz a:WallFace::eyeOrder,x
    stz a:WallFace::bothEyesLost,x
    stz a:WallFace::shotSide,x
    stz a:SetupObject::xSpeed,x
    stz a:SetupObject::ySpeed,x
    lda #$0006
    sta a:SetupObject::sizeIndex,x
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr ScriptedObj_SetThinkDelay
    lda a:SetupObject::spawnParam,x
    sta z:<wallSpawnParam
    .i16
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|$1
    ldx #.loword(WallFaceEye_UpdateLeft)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:WallFaceEye::wall,x
    lda z:<wallSpawnParam
    sta a:SetupObject::spawnParam,x
    lda #$0001
    sta a:Actor::hp,x
    stx z:<leftEye
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|$1
    ldx #.loword(WallFaceEye_UpdateRight)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:WallFaceEye::wall,x
    lda z:<wallSpawnParam
    sta a:SetupObject::spawnParam,x
    lda #$0001
    sta a:Actor::hp,x
    stx z:<rightEye
    ldy #SETUPOBJ_BG_FRAME|SETUPOBJ_FIXED_SCREEN_Y|SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT|$201
    ldx #.loword(WallFaceOverlay_UpdateLeft)
    jsr SetupObj_Allocate
    lda z:<leftEye
    sta a:WallFaceOverlay::eye,x
    lda z:<wallSpawnParam
    sta a:SetupObject::spawnParam,x
    lda z:<setupCurObject
    sta a:WallFaceOverlay::wall,x
    ldy #SETUPOBJ_BG_FRAME|SETUPOBJ_FIXED_SCREEN_Y|SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT|$201
    ldx #.loword(WallFaceOverlay_UpdateRight)
    jsr SetupObj_Allocate
    lda z:<rightEye
    sta a:WallFaceOverlay::eye,x
    lda z:<wallSpawnParam
    sta a:SetupObject::spawnParam,x
    lda z:<setupCurObject
    sta a:WallFaceOverlay::wall,x

; State 1: after 60 frames, state 2.
WallFace_WaitIntro:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$003C
    bcc @done
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@done:
    clc
    rts

; State 2: clears combatEvents bit 7; dead: state 4 and stops. Else targetAngle = angle to targetSlot;
; when frameCounter reaches thinkDelay: state 3, a new delay, targetSlot = nearest character.
WallFace_Think:
    sep #$20
    .a8
    lda a:combatEvents
    and #$FF ^ COMBAT_EVENT_BOSS_DIED
    sta a:combatEvents
    rep #$20
    .a16
    ldx z:<setupCurObject
    lda a:Actor::status,x
    bmi @dead
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetAngleToTarget
    ldx z:<setupCurObject
    sta a:WallFace::targetAngle,x
    lda a:SetupObject::frameCounter,x
    cmp a:BossObject::thinkDelay,x
    bcc @done
    inc a:SetupObject::state,x
    stz a:SetupObject::frameCounter,x
    jsr ScriptedObj_SetThinkDelay
    lda a:WallFace::bothEyesLost,x
    bne @findTarget
@findTarget:
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
@done:
    clc
    rts
@dead:
    lda #WALLFACE_CHECK_DEFEATED
    sta a:SetupObject::state,x
    stz a:SetupObject::ySpeedSub,x
    stz a:SetupObject::ySpeed,x
    clc
    rts

; State 3: clears combatEvents bit 7, gives the turn to the next living part (WallFace_PickActivePart),
; back to state 2.
WallFace_TakeTurn:
    sep #$20
    .a8
    lda a:combatEvents
    and #$FF ^ COMBAT_EVENT_BOSS_DIED
    sta a:combatEvents
    rep #$20
    .a16
    ldx z:<setupCurObject
    jsr WallFace_PickActivePart
    dec a:SetupObject::state,x
    clc
    rts

; State 6: stops the vertical move, SetupObj_DeathFade; when it ends triggers defeatEvent and frees.
WallFace_DeathFade:
    ldx z:<setupCurObject
    stz a:SetupObject::ySpeedSub,x
    jsr SetupObj_DeathFade
    bcc @done
    ldx z:<setupCurObject
    lda a:SetupObject::defeatEvent,x
    beq @free
    jsr SetupObj_TriggerEvent
@free:
    sec
@done:
    rts

; Unless self is dead: activePart = next of 0-2 (wall, left eye, right eye = $E600, $E800, $EA00,
; actor slots 3-5) whose Actor::status bit 15 is clear, then runs its turn (WallFace_RunPartTurn).
WallFace_PickActivePart:
    lda a:Actor::status,x
    bpl @nextPart
    rts
@nextPart:
    inc a:WallFace::activePart,x
    lda a:WallFace::activePart,x
    .a16
    cmp #$0003
    bcc @runPart
    stz a:WallFace::activePart,x
@runPart:
    lda a:WallFace::activePart,x
    xba
    asl a
    clc
    adc #$E600
    tay
    lda a:Actor::status,y
    bmi @nextPart
    jsr WallFace_RunPartTurn
    rts

; Runs WallFace_PartTurns[activePart].
WallFace_RunPartTurn:
    lda a:WallFace::activePart,x
    asl a
    tax
    jmp (.loword(WallFace_PartTurns),x)

WallFace_PartTurns:
    .addr .loword(WallFace_WallTurn)
    .addr .loword(WallFace_OrderLeftEye)
    .addr .loword(WallFace_OrderRightEye)

; Left eye's turn: eyeOrder = $8000 | random 0-2 (attack of WallFaceCaster_UpdateLeft); sprite script
; $12F, lostEyesCount = 0.
WallFace_OrderLeftEye:
    .a16
    lda #$0002
    jsr SetupRng_Range
    ora #$8000
    ldx z:<setupCurObject
    sta a:WallFace::eyeOrder,x
    lda #$012F
    jsr SetupObj_SetAnimation
    stz a:WallFace::lostEyesCount,x
    rts

; Right eye's turn: eyeOrder = $4000 | random 0-1 (attack of WallFaceCaster_UpdateRight); sprite script
; $12F, lostEyesCount = 0.
WallFace_OrderRightEye:
    .a16
    lda #$0001
    jsr SetupRng_Range
    ora #$4000
    ldx z:<setupCurObject
    sta a:WallFace::eyeOrder,x
    lda #$012F
    jsr SetupObj_SetAnimation
    stz a:WallFace::lostEyesCount,x
    rts

; Wall's turn: WallFace_WallTurns[spawnParam].
WallFace_WallTurn:
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    jmp (.loword(WallFace_WallTurns),x)

WallFace_WallTurns:
    .addr .loword(WallFace_WallTurnWallFace)
    .addr .loword(WallFace_WallTurnDoomsWall)

; Wall Face's turn: with one eye dead a 1-in-3 chance to cast spell $21 on it (WallFace_ReviveEye with
; target slot + 1 = 5 / 6; an eye whose status clears comes back, WallFaceEye_DeadLeft). With both eyes
; dead counts lostEyesCount; at 3, sprite script $120 and ySpeedSub = $8000: the wall starts to advance.
WallFace_WallTurnWallFace:
    ldx z:<setupCurObject
    lda a:.loword(actors+$800+Actor::status)
    and a:.loword(actors+$A00+Actor::status)
    bmi @bothEyesDead
    lda a:.loword(actors+$800+Actor::status)
    bpl @checkRightEye
    .a16
    lda #$0002
    jsr SetupRng_Range
    bne @setAnim
    lda #$0005
    sta z:<reviveTarget
    jsr WallFace_ReviveEye
    bra @setAnim
@checkRightEye:
    lda a:.loword(actors+$A00+Actor::status)
    bpl @setAnim
    lda #$0002
    jsr SetupRng_Range
    bne @setAnim
    lda #$0006
    sta z:<reviveTarget
    jsr WallFace_ReviveEye
@setAnim:
    ldx z:<setupCurObject
    lda #$012F
    jsr SetupObj_SetAnimation
    rts
@bothEyesDead:
    lda a:WallFace::lostEyesCount,x
    bne @countEyes
    inc a:WallFace::lostEyesCount,x
    rts
@countEyes:
    inc a:WallFace::lostEyesCount,x
    lda a:WallFace::lostEyesCount,x
    cmp #$0003
    bne @done
    lda #$0120
    jsr SetupObj_SetAnimation
    lda #$8000
    sta a:SetupObject::ySpeedSub,x
@done:
    rts

; Doom's Wall's turn: as Wall Face's, but with both eyes dead bothEyesLost = $FFFF and a shot
; (DoomsWall_FireShot) instead of advancing.
WallFace_WallTurnDoomsWall:
    ldx z:<setupCurObject
    lda a:.loword(actors+$800+Actor::status)
    and a:.loword(actors+$A00+Actor::status)
    bmi @bothEyesDead
    lda a:.loword(actors+$800+Actor::status)
    bpl @checkRightEye
    .a16
    lda #$0002
    jsr SetupRng_Range
    bne @setAnim
    lda #$0005
    sta z:<reviveTarget
    jsr WallFace_ReviveEye
    bra @setAnim
@checkRightEye:
    lda a:.loword(actors+$A00+Actor::status)
    bpl @setAnim
    lda #$0002
    jsr SetupRng_Range
    bne @setAnim
    lda #$0006
    sta z:<reviveTarget
    jsr WallFace_ReviveEye
@setAnim:
    ldx z:<setupCurObject
    lda #$012F
    jsr SetupObj_SetAnimation
    rts
@bothEyesDead:
    ldx z:<setupCurObject
    lda z:<setupAllOnes
    sta a:WallFace::bothEyesLost,x
    lda #$012F
    jsr SetupObj_SetAnimation
    jsr DoomsWall_FireShot
    rts

; 50%: targets the farthest character and, if it is within 8 (SetupObj_GetTargetDistance16), fires kind
; 28 (ProjectilePull_Update) with attack $2E; shotSide is toggled either way. Else the nearest
; character in 8 directions gets kind 30 (ProjectileDrop_Update) with attack $2E.
DoomsWall_FireShot:
    .a16
    lda #$0001
    jsr SetupRng_Range
    bne @fallingShot
    ldx z:<setupCurObject
    jsr SetupObj_FindFarthestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0008
    bcs @toggleSide
    stz z:<shotX
    stz z:<shotY
    ldy a:BossObject::targetSlot,x
    lda #$001C
    jsr SetupObj_SpawnProjectile
    lda #$002E
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadAttackRecord
@toggleSide:
    ldx z:<setupCurObject
    lda #$0001
    eor a:WallFace::shotSide,x
    sta a:WallFace::shotSide,x
    rts
@fallingShot:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    stz z:<shotX
    stz z:<shotY
    ldy a:BossObject::targetSlot,x
    lda #$001E
    jsr SetupObj_SpawnProjectile
    lda #$002E
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    rts

; Casts spell $21 (REVIVIFIER in the spell table, assets/tables/spells.tsv) from self on target
; reviveTarget (slot + 1): spellId, one target, spirit 0; Stub_Spell_BeginCast and, if it returns 0,
; Stub_Spell_CastFar (X = self & $1FFF). M = 8 while the spell fields are written.
WallFace_ReviveEye:
    ldx z:<setupCurObject
    sep #$20
    .a8
    lda #SPELL_REVIVIFIER
    sta a:Actor::spellId,x
    lda #$01
    sta a:Actor::spellTargetCount,x
    stz a:Actor::spellSpirit,x
    lda z:<reviveTarget
    sta a:Actor::spellTargets,x
    stz a:Actor::spellTargets+1,x
    stz a:Actor::spellTargets+2,x
    rep #$20
    .a16
    jsl Stub_Spell_BeginCast
    and #$00FF
    bne @done
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@done:
    rts

; While ySpeedSub is set moves the wall down (WallFace_MoveDown); at mapY >= $118 with self alive sets
; the hp of the three characters to 0 (crushed). In: X = self.
WallFace_AdvanceAndCrush:
    lda a:SetupObject::ySpeedSub,x
    beq @done
    jsr WallFace_MoveDown
    ldx z:<setupCurObject
    lda a:SetupObject::mapY,x
    .a16
    cmp #$0118
    bcc @done
    lda a:Actor::status,x
    bmi @done
    stz a:.loword(actors+Actor::hp)
    stz a:.loword(actors+$200+Actor::hp)
    stz a:.loword(actors+$400+Actor::hp)
@done:
    rts

; Adds ySpeedSub / ySpeed to mapYSub / mapY; if the map blocks the move (SetupObj_TestMapCollision) or a
; character is pushed (WallFace_PushCharacters) takes the step back.
WallFace_MoveDown:
    lda a:SetupObject::mapYSub,x
    clc
    adc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @undoMove
    jsr WallFace_PushCharacters
    bcc @done
@undoMove:
    lda a:SetupObject::mapYSub,x
    sec
    sbc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
@done:
    rts

; For each character (actor slots 0-2) with slotState 1 whose box (SetupObj_BodyBoxes[(shadowSize & 3)
; + 1]) overlaps self's box (SetupObj_BodyBoxes[sizeIndex], at mapY + groundOffset;
; SetupObj_TestCharacterOverlap): Actor ySpeed and moveTimer = 5 (pushed down for 5 frames).
; Out: carry set if any was touched, X = self.
WallFace_PushCharacters:
    stz z:<charsPushed
    lda a:SetupObject::mapX,x
    sta z:<bodyBoxX
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::groundOffset,x
    sta z:<bodyBoxY
    lda a:SetupObject::sizeIndex,x
    asl a
    tax
    lda f:SetupObj_BodyBoxes,x
    .a16
    and #$00FF
    sta z:<bodyBoxHalfWidth
    lda f:SetupObj_BodyBoxes+1,x
    and #$00FF
    sta z:<bodyBoxHalfHeight
    .i16
    ldy #$0000
@nextCharacter:
    tya
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::slotState,x
    cmp #SLOT_ACTIVE
    bne @skipCharacter
    lda a:Actor::xPos,x
    sta z:<charBoxX
    lda a:Actor::yPos,x
    sta z:<charBoxY
    lda a:Actor::shadowSize,x
    and #$0003
    inc a
    asl a
    tax
    lda f:SetupObj_BodyBoxes,x
    and #$00FF
    sta z:<charBoxHalfWidth
    lda f:SetupObj_BodyBoxes+1,x
    and #$00FF
    sta z:<charBoxHalfHeight
    jsr SetupObj_TestCharacterOverlap
    bcc @skipCharacter
    tya
    xba
    asl a
    clc
    adc #$E000
    tax
    sep #$20
    .a8
    lda #$05
    sta a:Actor::ySpeed,x
    sta a:Actor::moveTimer,x
    rep #$20
    .a16
    sta z:<charsPushed
@skipCharacter:
    iny
    cpy #$0003
    bne @nextCharacter
    ldx z:<setupCurObject
    lda z:<charsPushed
    beq @untouched
    sec
    rts
@untouched:
    clc
    rts

; Handler of the left eye: WallFaceEye_LeftStates[state] (the right eye has the same states, x + $40).
WallFaceEye_UpdateLeft:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(WallFaceEye_LeftStates),x)

WallFaceEye_LeftStates:
    .addr .loword(WallFaceEye_StartLeft)
    .addr .loword(WallFaceEye_WaitIntroLeft)
    .addr .loword(WallFaceEye_FollowLeft)
    .addr .loword(WallFaceEye_HitPauseLeft)
    .addr .loword(WallFaceEye_DeadLeft)

; State 0: frame bank $C7, slotState 1, framePieces+2 = $3000, sprite script 0, z 0, state 1, clears bytes
; initClearedByte, colorCycle2Delay, typeRecord+4, facing FACING_DOWN; allocates WallFaceCaster_UpdateLeft (eye = self, wall, spawnParam), and
; makes self a monster of type WallFace_EyeTypes[wall's spawnParam] (Stub_Stats_InitActor); runs on
; into the intro wait.
WallFaceEye_StartLeft:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #$3000
    sta a:Actor::framePieces+2,x
    lda #$0000
    jsr SetupObj_SetAnimation
    stz a:SetupObject::z,x
    inc a:SetupObject::state,x
    sep #$20
    .a8
    stz a:Actor::initClearedByte,x
    stz a:Actor::colorCycle2Delay,x
    stz a:Actor::typeRecord+4,x
    lda #FACING_DOWN
    sta a:Actor::facing,x
    rep #$20
    .a16
    lda a:WallFaceEye::wall,x
    sta z:<eyeWall
    lda a:SetupObject::spawnParam,x
    sta z:<eyeSpawnParam
    .i16
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$101
    ldx #.loword(WallFaceCaster_UpdateLeft)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:WallFaceCaster::eye,x
    lda z:<eyeWall
    sta a:WallFaceCaster::wall,x
    lda z:<eyeSpawnParam
    sta a:SetupObject::spawnParam,x
    ldx z:<setupCurObject
    ldy a:WallFaceEye::wall,x
    lda a:SetupObject::spawnParam,y
    tax
    lda f:WallFace_EyeTypes,x
    and #$00FF
    ldx z:<setupCurObject
    jsl Stub_Stats_InitActor

; State 1: after 60 frames sprite script $11A, state 2.
WallFaceEye_WaitIntroLeft:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$003C
    bcc @done
    lda #$011A
    jsr SetupObj_SetAnimation
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@done:
    clc
    rts

; State 2: frees self when the wall is in state 6; on a hit goes to state 3 (WallFaceEye_TestHit); else
; stands at the wall - $40, + $10 and copies its targetSlot and targetAngle.
WallFaceEye_FollowLeft:
    ldx z:<setupCurObject
    ldy a:WallFaceEye::wall,x
    lda a:SetupObject::state,y
    .a16
    cmp #WALLFACE_DEATH_FADE
    beq @free
    jsr WallFaceEye_TestHit
    bcs @done
    lda a:SetupObject::mapX,y
    sec
    sbc #$0040
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    clc
    adc #$0010
    sta a:SetupObject::mapY,x
    lda a:BossObject::targetSlot,y
    sta a:BossObject::targetSlot,x
    lda a:WallFace::targetAngle,y
    sta a:WallFaceEye::targetAngle,x
@done:
    clc
    rts
@free:
    sec
    rts

; State 3 (hit pause): after 24 frames back to state 2 with script $118 if alive, else state 4, script 0.
WallFaceEye_HitPauseLeft:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @done
    lda a:Actor::status,x
    bmi @eyeDead
    dec a:SetupObject::state,x
    lda #$0118
    jsr SetupObj_SetAnimation
    stz a:SetupObject::stateTimer,x
    clc
    rts
@eyeDead:
    inc a:SetupObject::state,x
    lda #$0000
    jsr SetupObj_SetAnimation
    stz a:SetupObject::stateTimer,x
@done:
    clc
    rts

; State 4 (dead eye): stands at its place; frees self when the wall is in state 6; goes back to
; state 1 when its status bit 15 clears (revived by the wall's spell $21).
WallFaceEye_DeadLeft:
    ldx z:<setupCurObject
    ldy a:WallFaceEye::wall,x
    lda a:SetupObject::mapX,y
    sec
    .a16
    sbc #$0040
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    clc
    adc #$0010
    sta a:SetupObject::mapY,x
    lda a:SetupObject::state,y
    cmp #WALLFACE_DEATH_FADE
    beq @free
    lda a:Actor::status,x
    bmi @done
    lda #WALLFACEEYE_WAIT_INTRO_LEFT
    sta a:SetupObject::state,x
@done:
    clc
    rts
@free:
    sec
    rts

; On a hit (SetupObj_TakeHitReaction after SetupObj_TakeEntityOffsetHigh): state + 1, sprite script $12E, stateTimer 0,
; combatEvents bit 7 cleared. Out: carry set when hit.
WallFaceEye_TestHit:
    jsr SetupObj_TakeEntityOffsetHigh
    jsr SetupObj_TakeHitReaction
    bcc @done
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$012E
    jsr SetupObj_SetAnimation
    stz a:SetupObject::stateTimer,x
    sep #$20
    .a8
    lda a:combatEvents
    and #$FF ^ COMBAT_EVENT_BOSS_DIED
    sta a:combatEvents
    rep #$20
    .a16
    sec
@done:
    rts

; Handler of the right eye: WallFaceEye_RightStates[state].
WallFaceEye_UpdateRight:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(WallFaceEye_RightStates),x)

WallFaceEye_RightStates:
    .addr .loword(WallFaceEye_StartRight)
    .addr .loword(WallFaceEye_WaitIntroRight)
    .addr .loword(WallFaceEye_FollowRight)
    .addr .loword(WallFaceEye_HitPauseRight)
    .addr .loword(WallFaceEye_DeadRight)

; State 0 of the right eye: as WallFaceEye_StartLeft, plus SETUPOBJ_HFLIP; caster WallFaceCaster_UpdateRight.
WallFaceEye_StartRight:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #$3000
    sta a:Actor::framePieces+2,x
    lda a:SetupObject::flags,x
    ora #SETUPOBJ_HFLIP
    sta a:SetupObject::flags,x
    lda #$0000
    jsr SetupObj_SetAnimation
    stz a:SetupObject::z,x
    inc a:SetupObject::state,x
    sep #$20
    .a8
    stz a:Actor::initClearedByte,x
    stz a:Actor::colorCycle2Delay,x
    stz a:Actor::typeRecord+4,x
    lda #FACING_DOWN
    sta a:Actor::facing,x
    rep #$20
    .a16
    lda a:WallFaceEye::wall,x
    sta z:<eyeWall
    lda a:SetupObject::spawnParam,x
    sta z:<eyeSpawnParam
    .i16
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$101
    ldx #.loword(WallFaceCaster_UpdateRight)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:WallFaceCaster::eye,x
    lda z:<eyeWall
    sta a:WallFaceCaster::wall,x
    lda z:<eyeSpawnParam
    sta a:SetupObject::spawnParam,x
    ldx z:<setupCurObject
    ldy a:WallFaceEye::wall,x
    lda a:SetupObject::spawnParam,y
    tax
    lda f:WallFace_EyeTypes,x
    and #$00FF
    ldx z:<setupCurObject
    jsl Stub_Stats_InitActor

; State 1: after 60 frames sprite script $11A, state 2.
WallFaceEye_WaitIntroRight:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$003C
    bcc @done
    lda #$011A
    jsr SetupObj_SetAnimation
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@done:
    clc
    rts

; State 2: as WallFaceEye_FollowLeft at the wall + $40, + $10.
WallFaceEye_FollowRight:
    ldx z:<setupCurObject
    ldy a:WallFaceEye::wall,x
    lda a:SetupObject::state,y
    .a16
    cmp #WALLFACE_DEATH_FADE
    beq @free
    jsr WallFaceEye_TestHit
    bcs @done
    lda a:SetupObject::mapX,y
    clc
    adc #$0040
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    clc
    adc #$0010
    sta a:SetupObject::mapY,x
    lda a:BossObject::targetSlot,y
    sta a:BossObject::targetSlot,x
    lda a:WallFace::targetAngle,y
    sta a:WallFaceEye::targetAngle,x
@done:
    clc
    rts
@free:
    sec
    rts

; State 3: as WallFaceEye_HitPauseLeft.
WallFaceEye_HitPauseRight:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @waiting
    lda a:Actor::status,x
    bmi @eyeDead
    dec a:SetupObject::state,x
    lda #$0118
    jsr SetupObj_SetAnimation
    stz a:SetupObject::stateTimer,x
    clc
    rts
@eyeDead:
    inc a:SetupObject::state,x
    lda #$0000
    jsr SetupObj_SetAnimation
    stz a:SetupObject::stateTimer,x
    clc
    rts
@waiting:
    clc
    rts

; State 4: as WallFaceEye_DeadLeft.
WallFaceEye_DeadRight:
    ldx z:<setupCurObject
    ldy a:WallFaceEye::wall,x
    lda a:SetupObject::mapX,y
    clc
    .a16
    adc #$0040
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    clc
    adc #$0010
    sta a:SetupObject::mapY,x
    lda a:SetupObject::state,y
    cmp #WALLFACE_DEATH_FADE
    beq @free
    lda a:Actor::status,x
    bmi @done
    lda #WALLFACEEYE_WAIT_INTRO_RIGHT
    sta a:SetupObject::state,x
@done:
    clc
    rts
@free:
    sec
    rts

; Monster type of the eyes by spawnParam (Wall Face, Doom's Wall): read by lda f:WallFace_EyeTypes,x.
WallFace_EyeTypes:
    .byte $6C, $7E

; Handler of the left eye's caster: WallFaceCaster_LeftStates[state].
WallFaceCaster_UpdateLeft:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(WallFaceCaster_LeftStates),x)

WallFaceCaster_LeftStates:
    .addr .loword(WallFaceCaster_StartLeft)
    .addr .loword(WallFaceCaster_WaitOrderLeft)
    .addr .loword(WallFaceCaster_AttackLeft)

; State 0: frame bank $C7, slotState 1, sprite script $11B, z 0, state 1; runs on into the wait.
WallFaceCaster_StartLeft:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #$011B
    jsr SetupObj_SetAnimation
    stz a:SetupObject::z,x
    inc a:SetupObject::state,x

; State 1: stays in front of the eye (WallFaceCaster_FollowEye); frees self when the wall is in state 6;
; when eyeOrder bit 15 is set: attack = its low byte, state 2, sprite script $11C, eyeOrder cleared.
WallFaceCaster_WaitOrderLeft:
    ldx z:<setupCurObject
    jsr WallFaceCaster_FollowEye
    ldy a:WallFaceCaster::wall,x
    lda a:SetupObject::state,y
    .a16
    cmp #WALLFACE_DEATH_FADE
    beq @free
    ldy a:WallFaceCaster::wall,x
    lda a:WallFace::eyeOrder,y
    bit #$8000
    beq @done
    and #$00FF
    sta a:WallFaceCaster::attack,x
    inc a:SetupObject::state,x
    lda #$011C
    jsr SetupObj_SetAnimation
    lda #$0000
    sta a:WallFace::eyeOrder,y
@done:
    clc
    rts
@free:
    sec
    rts

; State 2: when the animation ends back to state 1, sprite script $11D, and the attack runs.
WallFaceCaster_AttackLeft:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @done
    dec a:SetupObject::state,x
    .a16
    lda #$011D
    jsr SetupObj_SetAnimation
    lda a:WallFaceCaster::attack,x
    jsr WallFaceCaster_RunAttackLeft
@done:
    clc
    rts

; Runs WallFaceCaster_LeftAttacks[spawnParam * 4 + attack] (A = attack). In: X = self.
WallFaceCaster_RunAttackLeft:
    asl a
    sta z:<attackOffset
    lda a:SetupObject::spawnParam,x
    asl a
    asl a
    asl a
    clc
    adc z:<attackOffset
    tax
    jmp (.loword(WallFaceCaster_LeftAttacks),x)

; Fires projectile kind $17 at dx $18 (WallFaceCaster_FireShot). Doom's Wall attack 0 (also Wall Face 0).
WallFaceCaster_FireShot17:
    .a16
    lda #$0018
    sta z:<shotX
    stz z:<shotY
    lda #$0017
    jsr WallFaceCaster_FireShot
    rts

; Fires projectile kind $0A at dx $18.
WallFaceCaster_FireShot0A:
    .a16
    lda #$0018
    sta z:<shotX
    stz z:<shotY
    lda #$000A
    jsr WallFaceCaster_FireShot
    rts

; The eye casts spell $0B (CURE WATER) on set-up slot 3 (the wall, target byte 4); Stub_Spell_BeginCast and, if it returns 0, Stub_Spell_CastFar.
WallFaceCaster_CureWall:
    ldx z:<setupCurObject
    lda a:WallFaceCaster::eye,x
    sta z:<casterEye
    tax
    sep #$20
    .a8
    lda #SPELL_CURE_WATER
    sta a:Actor::spellId,x
    lda #$01
    sta a:Actor::spellTargetCount,x
    stz a:Actor::spellSpirit,x
    lda #$04
    sta a:Actor::spellTargets,x
    stz a:Actor::spellTargets+1,x
    stz a:Actor::spellTargets+2,x
    rep #$20
    .a16
    jsl Stub_Spell_BeginCast
    and #$00FF
    bne @done
    lda z:<casterEye
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@done:
    rts

; Fires projectile kind $10 at dx $18.
WallFaceCaster_FireShot10:
    .a16
    lda #$0018
    sta z:<shotX
    stz z:<shotY
    lda #$0010
    jsr WallFaceCaster_FireShot
    rts

; Handler of the right eye's caster: WallFaceCaster_RightStates[state].
WallFaceCaster_UpdateRight:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(WallFaceCaster_RightStates),x)

WallFaceCaster_RightStates:
    .addr .loword(WallFaceCaster_StartRight)
    .addr .loword(WallFaceCaster_WaitOrderRight)
    .addr .loword(WallFaceCaster_AttackRight)

; State 0: as the left caster's, with SETUPOBJ_HFLIP.
WallFaceCaster_StartRight:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #$011B
    jsr SetupObj_SetAnimation
    lda a:SetupObject::flags,x
    ora #SETUPOBJ_HFLIP
    sta a:SetupObject::flags,x
    stz a:SetupObject::z,x
    inc a:SetupObject::state,x

; State 1: as the left caster's, reacting to eyeOrder bit 14.
WallFaceCaster_WaitOrderRight:
    ldx z:<setupCurObject
    jsr WallFaceCaster_FollowEye
    ldy a:WallFaceCaster::wall,x
    lda a:SetupObject::state,y
    .a16
    cmp #WALLFACE_DEATH_FADE
    beq @free
    ldy a:WallFaceCaster::wall,x
    lda a:WallFace::eyeOrder,y
    bit #$4000
    beq @done
    and #$00FF
    sta a:WallFaceCaster::attack,x
    inc a:SetupObject::state,x
    lda #$011C
    jsr SetupObj_SetAnimation
    lda #$0000
    sta a:WallFace::eyeOrder,y
@done:
    clc
    rts
@free:
    sec
    rts

; State 2: when the animation ends back to state 1, sprite script $11D, and the attack runs.
WallFaceCaster_AttackRight:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @done
    dec a:SetupObject::state,x
    .a16
    lda #$011D
    jsr SetupObj_SetAnimation
    lda a:WallFaceCaster::attack,x
    jsr WallFaceCaster_RunAttackRight
@done:
    clc
    rts

; Runs WallFaceCaster_RightAttacks[spawnParam * 2 + attack] (A = attack, 0-1).
WallFaceCaster_RunAttackRight:
    asl a
    sta z:<attackOffset
    lda a:SetupObject::spawnParam,x
    asl a
    asl a
    clc
    adc z:<attackOffset
    tax
    jmp (.loword(WallFaceCaster_RightAttacks),x)

; The eye casts spell 8 (ENERGY ABSORB) at its target (WallFaceCaster_CastSpell).
WallFaceCaster_CastEnergyAbsorb:
    .a16
    lda #$0008
    jsr WallFaceCaster_CastSpell
    rts

; The eye casts spell 6 (FREEZE) at its target.
WallFaceCaster_CastFreeze:
    .a16
    lda #$0006
    jsr WallFaceCaster_CastSpell
    rts

; The eye casts spell $13 (THUNDERBOLT) at its target.
WallFaceCaster_CastThunderbolt:
    .a16
    lda #$0013
    jsr WallFaceCaster_CastSpell
    rts

; The eye casts spell 8 (ENERGY ABSORB) at its target (the Doom's Wall entry).
WallFaceCaster_CastEnergyAbsorbDoom:
    .a16
    lda #$0008
    jsr WallFaceCaster_CastSpell
    rts

; Fires a projectile from the eye: clears self's struckMask, loads attack A for the eye
; (Stub_Stats_LoadAttackRecord), then SetupObj_SpawnProjectile of kind A from the eye at offset
; (shotX, shotY) toward self's targetSlot. In: A = kind (= attack), shotX /
; shotY = dx, dy.
WallFaceCaster_FireShot:
    sta z:<eyeAttackKind
    ldx z:<setupCurObject
    sep #$20
    .a8
    stz a:Actor::struckMask,x
    rep #$20
    .a16
    lda a:WallFaceCaster::eye,x
    tax
    lda z:<eyeAttackKind
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    ldy a:BossObject::targetSlot,x
    lda a:WallFaceCaster::eye,x
    tax
    lda z:<eyeAttackKind
    jsr SetupObj_SpawnProjectile
    rts

; The eye casts spell A at the eye's targetSlot (spellTargets = slot + 1, one target, spirit 0), then
; Stub_Spell_BeginCast and, if it returns 0, Stub_Spell_CastFar. M = 8 while the spell fields are
; written.
WallFaceCaster_CastSpell:
    sta z:<casterSpellId
    ldx z:<setupCurObject
    lda a:WallFaceCaster::eye,x
    sta z:<casterEye
    tax
    sep #$20
    .a8
    lda z:<casterSpellId
    sta a:Actor::spellId,x
    lda #$01
    sta a:Actor::spellTargetCount,x
    stz a:Actor::spellSpirit,x
    lda a:BossObject::targetSlot,x
@setTarget:
    inc a
    sta a:Actor::spellTargets,x
    stz a:Actor::spellTargets+1,x
    stz a:Actor::spellTargets+2,x
    rep #$20
    .a16
    ldx z:<casterEye
    jsl Stub_Spell_BeginCast
    and #$00FF
    bne @done
    lda z:<casterEye
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@done:
    rts

; Puts the caster $18 pixels right of the eye (left of it when the eye is h-flipped), $12 below, copies
; targetSlot / targetAngle from the eye and sways x by cos(targetAngle * 4) / 32. In: X = self.
WallFaceCaster_FollowEye:
    ldy a:WallFaceCaster::eye,x
    lda a:SetupObject::flags,y
    .a16
    bit #SETUPOBJ_HFLIP
    bne @eyeFlipped
    lda a:SetupObject::mapX,y
    clc
    adc #$0018
    sta a:SetupObject::mapX,x
    bra @setY
@eyeFlipped:
    lda a:SetupObject::mapX,y
    sec
    sbc #$0018
    sta a:SetupObject::mapX,x
@setY:
    lda a:SetupObject::mapY,y
    clc
    adc #$0012
    sta a:SetupObject::mapY,x
    lda a:BossObject::targetSlot,y
    sta a:BossObject::targetSlot,x
    lda a:WallFaceEye::targetAngle,y
    sta a:WallFaceCaster::targetAngle,x
    asl a
    asl a
    jsr Math_Cos
    sta z:<mathOperandA
    lda #$0020
    sta z:<mathOperandB
    jsr Math_DivideSigned16
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    clc
    adc z:<mathResult
    sta a:SetupObject::mapX,x
    rts

; Handler of the left eye's overlay: WallFaceOverlay_LeftStates[state].
WallFaceOverlay_UpdateLeft:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(WallFaceOverlay_LeftStates),x)

WallFaceOverlay_LeftStates:
    .addr .loword(WallFaceOverlay_StartLeft)
    .addr .loword(WallFaceOverlay_FollowLeft)

; State 0: frame bank $C7, slotState 1, sprite script $12C, z 0, word $22 (Actor::screenY) = $07FF,
; state 1; runs on into WallFaceOverlay_FollowLeft.
WallFaceOverlay_StartLeft:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #$012C
    jsr SetupObj_SetAnimation
    stz a:SetupObject::z,x
    lda #$07FF
    sta a:Actor::screenY,x
    inc a:SetupObject::state,x

; State 1: frees self when the wall is in state 6; else matches the eye (WallFaceOverlay_MatchEyeLeft).
WallFaceOverlay_FollowLeft:
    ldx z:<setupCurObject
    ldy a:WallFaceOverlay::wall,x
    lda a:SetupObject::state,y
    .a16
    cmp #WALLFACE_DEATH_FADE
    beq @free
    jsr WallFaceOverlay_MatchEyeLeft
    clc
    rts
@free:
    sec
    rts

; Finds the eye's framePtr in WallFaceOverlay_LeftEyeFrames (3 words) and starts the sprite script of the
; same index in WallFaceOverlay_LeftAnims. Out: carry set if the frame is not in the table.
WallFaceOverlay_MatchEyeLeft:
    ldy a:WallFaceOverlay::eye,x
    lda a:SetupObject::framePtr,y
    sta z:<eyeFramePtr
    .i16
    ldx #$0000
@nextFrame:
    lda f:WallFaceOverlay_LeftEyeFrames,x
    cmp z:<eyeFramePtr
    beq @found
    inx
    inx
    cpx #$0006
    bne @nextFrame
    sec
    rts
@found:
    lda f:WallFaceOverlay_LeftAnims,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    clc
    rts

; Handler of the right eye's overlay: WallFaceOverlay_RightStates[state].
WallFaceOverlay_UpdateRight:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(WallFaceOverlay_RightStates),x)

WallFaceOverlay_RightStates:
    .addr .loword(WallFaceOverlay_StartRight)
    .addr .loword(WallFaceOverlay_FollowRight)
    .addr .loword(WallFaceOverlay_Free)

; State 0: as the left one, sprite script $132.
WallFaceOverlay_StartRight:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #$0132
    jsr SetupObj_SetAnimation
    stz a:SetupObject::z,x
    lda #$07FF
    sta a:Actor::screenY,x
    inc a:SetupObject::state,x

; State 1: stands on the wall's position (mapX / mapY of WallFaceOverlay::wall) and matches the eye's
; frame (WallFaceOverlay_MatchEyeRight); when the wall is in state 6, script $133, state 2.
WallFaceOverlay_FollowRight:
    ldx z:<setupCurObject
    ldy a:WallFaceOverlay::wall,x
    lda a:SetupObject::state,y
    .a16
    cmp #WALLFACE_DEATH_FADE
    beq @wallDying
    lda a:SetupObject::mapX,y
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    sta a:SetupObject::mapY,x
    jsr WallFaceOverlay_MatchEyeRight
    clc
    rts
@wallDying:
    lda #$0133
    jsr SetupObj_SetAnimation
    inc a:SetupObject::state,x
    clc
    rts

; State 2: frees the record (carry set).
WallFaceOverlay_Free:
    sec
    rts

; As WallFaceOverlay_MatchEyeLeft with the right-eye tables.
WallFaceOverlay_MatchEyeRight:
    ldy a:WallFaceOverlay::eye,x
    lda a:SetupObject::framePtr,y
    sta z:<eyeFramePtr
    .i16
    ldx #$0000
@nextFrame:
    lda f:WallFaceOverlay_RightEyeFrames,x
    cmp z:<eyeFramePtr
    beq @found
    inx
    inx
    cpx #$0006
    bne @nextFrame
    sec
    rts
@found:
    lda f:WallFaceOverlay_RightAnims,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    clc
    rts
