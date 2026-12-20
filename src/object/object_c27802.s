; object/object_c27802.s
; C2:7802-C2:8817
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export GreatViperTail_Start, GreatViperSegment_Follow, GreatViperTail_Follow
.export GreatViperSegment_StartBurst, GreatViperSegment_WaitBurstEnd, GreatViperSegment_FollowPath
.export GreatViper_ReleaseTarget, GreatViper_CheckDefeated, GreatViper_DeathCyclePalettes
.export GreatViper_StartBurst, GreatViper_WaitBurstEnd, GreatViper_KillAfterBurst
.export GreatViper_TriggerDefeatEvent, WallFace_Update, WallFaceCaster_FireShot17
.export WallFaceCaster_FireShot0A, WallFaceCaster_CureWall, WallFaceCaster_FireShot10
.export WallFaceCaster_CastEnergyAbsorb, WallFaceCaster_CastFreeze, WallFaceCaster_CastThunderbolt
.export WallFaceCaster_CastEnergyAbsorbDoom, LimeSlime_Update

; Tail end, state 0: stands on its leader, sprite script $140 + spawnParam (the two tail ends),
; slotState 1, state 1, actionHandler = GreatViperSegment_FollowPath. Carry clear.
GreatViperTail_Start:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    ldy a:ViperSegment::leader,x
    lda a:SetupObject::mapX,y
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    sta a:SetupObject::mapY,x
    .a16
    lda #$0140
    clc
    adc a:SetupObject::spawnParam,x
    jsr SetupObj_SetAnimation
    lda #$0001
    sta a:Actor::slotState,x
    inc a:SetupObject::state,x
    lda #.loword(GreatViperSegment_FollowPath)
    sta a:SetupObject::actionHandler,x
    clc
    rts

; Body segment, state 1: while the leader's state is below 7 faces the leader and passes the signal
; word down the delay line (from the head when the leader is record 3, else from the leader);
; once the leader is dying, state 6 (the burst). Carry clear.
GreatViperSegment_Follow:
    ldx z:<setupCurObject
    ldy a:ViperSegment::leader,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0007
    bcs @leaderDying
    jsr GreatViperSegment_FaceLeader
    ldx z:<setupCurObject
    lda a:ViperSegment::leader,x
    cmp #$E600
    bne @loc_C27850
    jsr GreatViperSegment_TakeHeadSignal
    bra @loc_C27853
@loc_C27850:
    jsr GreatViperSegment_PassSignal
@loc_C27853:
    clc
    rts
@leaderDying:
    lda #$0006
    sta a:SetupObject::state,x
    clc
    rts

; Tail end, state 1: as GreatViperSegment_Follow, but faces the leader with the tail sprites and
; passes the signal only for tail end 0 (end 1 runs GreatViperTail_PassSignal, which drops it).
GreatViperTail_Follow:
    ldx z:<setupCurObject
    ldy a:ViperSegment::leader,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0007
    bcs @leaderDying
    jsr GreatViperTail_FaceLeader
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    bne @loc_C27879
    jsr GreatViperSegment_PassSignal
    bra @loc_C2787C
@loc_C27879:
    jsr GreatViperTail_PassSignal
@loc_C2787C:
    clc
    rts
@leaderDying:
    lda #$0006
    sta a:SetupObject::state,x
    clc
    rts

; States 2-6 of segments and tail ends: flags = $9811, sprite script $15C (burst), stateTimer = 0,
; state + 1; five frames later state 7. Carry clear.
GreatViperSegment_StartBurst:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$9811
    sta a:SetupObject::flags,x
    lda #$015C
    jsr SetupObj_SetAnimation
    stz a:SetupObject::stateTimer,x
    clc
    rts

; State 7: when the burst animation ends (animDelay 0) clears slotState and frees the record (carry set).
GreatViperSegment_WaitBurstEnd:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C278A8
    stz a:Actor::slotState,x
    sec
    rts
@loc_C278A8:
    clc
    rts

; Sets self's flip bits (SETUPOBJ_HFLIP / VFLIP) from the direction 0-3 to the leader (Math_Direction4)
; through the word table DC:E595. In: X = self.
GreatViperSegment_FaceLeader:
    ldy a:ViperSegment::leader,x
    lda a:SetupObject::mapX,x
    sta z:<mathOperandA
    lda a:SetupObject::mapY,x
    sta z:<mathOperandB
    lda a:SetupObject::mapX,y
    sta z:<mathResult
    lda a:SetupObject::mapY,y
    sta z:<mathRemainder
    jsr Math_Direction4
    lda z:<mathQuadrant
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1429,x
    sta z:<setupScratch
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    and #$FF3F
    ora z:<setupScratch
    sta a:SetupObject::flags,x
    rts

; Tail end: faceDir = direction 0-3 to the leader; flip bits from DC:E59D[faceDir] and sprite script
; DC:E5A5[faceDir] (end 0) or DC:E5AD[faceDir] (end 1). In: X = self.
GreatViperTail_FaceLeader:
    ldy a:ViperSegment::leader,x
    lda a:SetupObject::mapX,x
    sta z:<mathOperandA
    lda a:SetupObject::mapY,x
    sta z:<mathOperandB
    lda a:SetupObject::mapX,y
    sta z:<mathResult
    lda a:SetupObject::mapY,y
    sta z:<mathRemainder
    jsr Math_Direction4
    lda z:<mathQuadrant
    ldx z:<setupCurObject
    sta a:ViperSegment::faceDir,x
    lda a:SetupObject::spawnParam,x
    bne @loc_C27918
    lda a:ViperSegment::faceDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1437,x
    sta z:<setupScratch
    lda f:ScriptedObj_ConstPool+1445,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    bra @loc_C2792C
@loc_C27918:
    lda a:ViperSegment::faceDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1437,x
    sta z:<setupScratch
    lda f:ScriptedObj_ConstPool+1453,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
@loc_C2792C:
    lda a:SetupObject::flags,x
    .a16
    and #$FF3F
    ora z:<setupScratch
    sta a:SetupObject::flags,x
    rts

; Action handler of segments and tail ends: stands on the oldest path position (path0X/Y), bobs
; (z = bobHeight + bobHeight * cos(bobAngle) / 256, bobAngle + $10), and when the leader has moved
; since the newest entry pushes the leader's position into the 5-entry path queue.
GreatViperSegment_FollowPath:
    lda a:ViperSegment::path0X,x
    sta a:SetupObject::mapX,x
    lda a:ViperSegment::path0Y,x
    sta a:SetupObject::mapY,x
    lda a:ViperSegment::bobAngle,x
    clc
    .a16
    adc #$0010
    sta a:ViperSegment::bobAngle,x
    jsr Math_Cos
    sta z:<mathOperandA
    ldx z:<setupCurObject
    lda a:ViperSegment::bobHeight,x
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    ldx z:<setupCurObject
    lda z:<(mathResult+1)
    clc
    adc a:ViperSegment::bobHeight,x
    sta a:SetupObject::z,x
    ldy a:ViperSegment::leader,x
    lda a:SetupObject::mapX,y
    cmp a:ViperSegment::path4X,x
    bne @loc_C2797B
    lda a:SetupObject::mapY,y
    cmp a:ViperSegment::path4Y,x
    beq @leaderStill
@loc_C2797B:
    lda a:ViperSegment::path1X,x
    sta a:ViperSegment::path0X,x
    lda a:ViperSegment::path1Y,x
    sta a:ViperSegment::path0Y,x
    lda a:ViperSegment::path2X,x
    sta a:ViperSegment::path1X,x
    lda a:ViperSegment::path2Y,x
    sta a:ViperSegment::path1Y,x
    lda a:ViperSegment::path3X,x
    sta a:ViperSegment::path2X,x
    lda a:ViperSegment::path3Y,x
    sta a:ViperSegment::path2Y,x
    lda a:ViperSegment::path4X,x
    sta a:ViperSegment::path3X,x
    lda a:ViperSegment::path4Y,x
    sta a:ViperSegment::path3Y,x
    lda a:SetupObject::mapX,y
    sta a:ViperSegment::path4X,x
    lda a:SetupObject::mapY,y
    sta a:ViperSegment::path4Y,x
@leaderStill:
    rts

; First segment: shifts the signal delay line (signalOut <- signal1 <- signal0 <- the head's params+4) and
; clears the head's word; a signal of $FFFF leaving the line starts sprite script $13B (hurt).
GreatViperSegment_TakeHeadSignal:
    ldx z:<setupCurObject
    ldy a:ViperSegment::leader,x
    lda a:ViperSegment::signal1,x
    sta a:ViperSegment::signalOut,x
    lda a:ViperSegment::signal0,x
    sta a:ViperSegment::signal1,x
    lda a:$00B4,y
    sta a:ViperSegment::signal0,x
    lda z:<setupZero
    sta a:$00B4,y
    lda a:ViperSegment::signalOut,x
    .a16
    cmp #$FFFF
    bne @loc_C279E2
    lda #$013B
    jsr SetupObj_SetAnimation
@loc_C279E2:
    rts

; Shifts the signal delay line, taking the leader's signal1; $FFFF leaving it starts sprite script $13B.
GreatViperSegment_PassSignal:
    ldx z:<setupCurObject
    ldy a:ViperSegment::leader,x
    lda a:ViperSegment::signal1,x
    sta a:ViperSegment::signalOut,x
    lda a:ViperSegment::signal0,x
    sta a:ViperSegment::signal1,x
    lda a:ViperSegment::signal1,y
    sta a:ViperSegment::signal0,x
    lda a:ViperSegment::signalOut,x
    .a16
    cmp #$FFFF
    bne @loc_C27A08
    lda #$013B
    jsr SetupObj_SetAnimation
@loc_C27A08:
    rts

; Tail end 1: shifts the delay line like GreatViperSegment_PassSignal but plays nothing.
GreatViperTail_PassSignal:
    ldx z:<setupCurObject
    ldy a:ViperSegment::leader,x
    lda a:ViperSegment::signal1,x
    sta a:ViperSegment::signalOut,x
    lda a:ViperSegment::signal0,x
    sta a:ViperSegment::signal1,x
    lda a:ViperSegment::signal1,y
    sta a:ViperSegment::signal0,x
    lda a:ViperSegment::signalOut,x
    .a16
    cmp #$FFFF
    bne @loc_C27A28
@loc_C27A28:
    rts

; Action-script routine of the Great Viper (op $10, called from one of record 10's scripts): lets the
; swallowed character targetSlot go: reaction $0E unless an effect runs on it or self is dead,
; flinchTimer = 1, displayFlags bit 7 cleared. M = 8 inside, 16 on return.
GreatViper_ReleaseTarget:
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sep #$20
    .a8
    lda a:Actor::effectState,y
    bne @loc_C27A46
    lda a:Actor::status,x
    bmi @loc_C27A46
    lda #$0E
    sta a:Actor::reaction,y
@loc_C27A46:
    lda #$01
    sta a:Actor::flinchTimer,y
    lda #$7F
    and a:Actor::displayFlags,y
    sta a:Actor::displayFlags,y
    rep #$20
    .a16
    rts

; Great Viper extra state 4 (extraStates table at C2:ED17): once no effect runs on self, lets the target
; go (GreatViper_ReleaseTargetQuiet), state + 1 and SetupObj_StartDeath. Carry clear.
GreatViper_CheckDefeated:
    ldx z:<setupCurObject
    lda a:Actor::effectState,x
    .a16
    and #$00FF
    bne @loc_C27A69
    inc a:SetupObject::state,x
    jsr GreatViper_ReleaseTargetQuiet
    jsr SetupObj_StartDeath
@loc_C27A69:
    clc
    rts

; Extra state 5: cycles the palette rows for 24 frames (SetupObj_CyclePaletteRows), then removes the
; shadow (shadowSize 0), state + 1.
GreatViper_DeathCyclePalettes:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcs @loc_C27A7A
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@loc_C27A7A:
    stz a:SetupObject::shadowSize,x
    inc a:SetupObject::state,x
    clc
    rts

; Extra state 6: flags $9811, sprite script $15C (burst), stateTimer 0, state + 1, SetupObj_DoNothing,
; animation command $8A00 (Setup_RunAnimCommand), colour row 15 <- palette $48.
GreatViper_StartBurst:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$9811
    sta a:SetupObject::flags,x
    lda #$015C
    jsr SetupObj_SetAnimation
    stz a:SetupObject::stateTimer,x
    jsr SetupObj_DoNothing
    lda #$8A00
    jsr Setup_RunAnimCommand
    lda #$0048
    .i16
    ldx #$000F
    jsr Setup_SetPaletteRow
    clc
    rts

; Extra state 7: when the burst animation ends clears slotState and stateTimer and goes on to state 8.
GreatViper_WaitBurstEnd:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C27ABB
    stz a:Actor::slotState,x
    stz a:SetupObject::stateTimer,x
    inc a:SetupObject::state,x
    rts
@loc_C27ABB:
    clc
    rts

; Extra state 8: after 24 frames state + 1 and the monster's death (Stub_Combat_KillMonster).
GreatViper_KillAfterBurst:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @loc_C27ACE
    inc a:SetupObject::state,x
    jsl Stub_Combat_KillMonster
@loc_C27ACE:
    clc
    rts

; Extra state 9: unless a character's controller mask bit 7 is set or dialogueRequests bit 5 is pending,
; triggers defeatEvent (if any) and frees the record (carry set); otherwise waits (carry clear).
GreatViper_TriggerDefeatEvent:
    ldx z:<setupCurObject
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    .a16
    bit #$0080
    bne @loc_C27AF2
    lda a:dialogueRequests
    bit #$0020
    bne @loc_C27AF2
    lda a:SetupObject::defeatEvent,x
    beq @loc_C27AF2
    jsr SetupObj_TriggerEvent
    sec
    rts
@loc_C27AF2:
    clc
    rts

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
    sta z:<(setupScratch+4)
    .i16
    ldy #$1801
    ldx #.loword(WallFaceEye_UpdateLeft)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:WallFaceEye::wall,x
    lda z:<(setupScratch+4)
    sta a:SetupObject::spawnParam,x
    lda #$0001
    sta a:Actor::hp,x
    stx z:<setupScratch
    ldy #$1801
    ldx #.loword(WallFaceEye_UpdateRight)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:WallFaceEye::wall,x
    lda z:<(setupScratch+4)
    sta a:SetupObject::spawnParam,x
    lda #$0001
    sta a:Actor::hp,x
    stx z:<(setupScratch+2)
    ldy #$2A29
    ldx #.loword(WallFaceOverlay_UpdateLeft)
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:WallFaceOverlay::eye,x
    lda z:<(setupScratch+4)
    sta a:SetupObject::spawnParam,x
    lda z:<setupCurObject
    sta a:WallFaceOverlay::wall,x
    ldy #$2A29
    ldx #.loword(WallFaceOverlay_UpdateRight)
    jsr SetupObj_Allocate
    lda z:<(setupScratch+2)
    sta a:WallFaceOverlay::eye,x
    lda z:<(setupScratch+4)
    sta a:SetupObject::spawnParam,x
    lda z:<setupCurObject
    sta a:WallFaceOverlay::wall,x

; State 1: after 60 frames, state 2.
WallFace_WaitIntro:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$003C
    bcc @loc_C27BBE
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@loc_C27BBE:
    clc
    rts

; State 2: clears combatEvents bit 7; dead: state 4 and stops. Else targetAngle = angle to targetSlot;
; when frameCounter reaches thinkDelay: state 3, a new delay, targetSlot = nearest character.
WallFace_Think:
    sep #$20
    .a8
    lda a:combatEvents
    and #$7F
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
    bcc @loc_C27BFC
    inc a:SetupObject::state,x
    stz a:SetupObject::frameCounter,x
    jsr ScriptedObj_SetThinkDelay
    lda a:WallFace::bothEyesLost,x
    bne @loc_C27BF4
@loc_C27BF4:
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
@loc_C27BFC:
    clc
    rts
@dead:
    lda #$0004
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
    and #$7F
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
    bcc @loc_C27C37
    ldx z:<setupCurObject
    lda a:SetupObject::defeatEvent,x
    beq @loc_C27C36
    jsr SetupObj_TriggerEvent
@loc_C27C36:
    sec
@loc_C27C37:
    rts

; Unless self is dead: activePart = next of 0-2 (wall, left eye, right eye = records 3, 4, 5) whose
; Actor::status bit 15 is clear, then runs its turn (WallFace_RunPartTurn).
WallFace_PickActivePart:
    lda a:Actor::status,x
    bpl @nextPart
    rts
@nextPart:
    inc a:WallFace::activePart,x
    lda a:WallFace::activePart,x
    .a16
    cmp #$0003
    bcc @loc_C27C4C
    stz a:WallFace::activePart,x
@loc_C27C4C:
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

; Left eye's turn: eyeOrder = $8000 | random 0-2 (attack of WallFaceCaster_UpdateLeft); sprite script $12F.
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

; Right eye's turn: eyeOrder = $4000 | random 0-1 (attack of WallFaceCaster_UpdateRight).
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
    bpl @loc_C27CCC
    .a16
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C27CE1
    lda #$0005
    sta z:<setupScratch
    jsr WallFace_ReviveEye
    bra @loc_C27CE1
@loc_C27CCC:
    lda a:.loword(actors+$A00+Actor::status)
    bpl @loc_C27CE1
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C27CE1
    lda #$0006
    sta z:<setupScratch
    jsr WallFace_ReviveEye
@loc_C27CE1:
    ldx z:<setupCurObject
    lda #$012F
    jsr SetupObj_SetAnimation
    rts
@bothEyesDead:
    lda a:WallFace::lostEyesCount,x
    bne @loc_C27CF3
    inc a:WallFace::lostEyesCount,x
    rts
@loc_C27CF3:
    inc a:WallFace::lostEyesCount,x
    lda a:WallFace::lostEyesCount,x
    cmp #$0003
    bne @loc_C27D0A
    lda #$0120
    jsr SetupObj_SetAnimation
    lda #$8000
    sta a:SetupObject::ySpeedSub,x
@loc_C27D0A:
    rts

; Doom's Wall's turn: as Wall Face's, but with both eyes dead bothEyesLost = $FFFF and a shot
; (DoomsWall_FireShot) instead of advancing.
WallFace_WallTurnDoomsWall:
    ldx z:<setupCurObject
    lda a:.loword(actors+$800+Actor::status)
    and a:.loword(actors+$A00+Actor::status)
    bmi @bothEyesDead
    lda a:.loword(actors+$800+Actor::status)
    bpl @loc_C27D2C
    .a16
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C27D41
    lda #$0005
    sta z:<setupScratch
    jsr WallFace_ReviveEye
    bra @loc_C27D41
@loc_C27D2C:
    lda a:.loword(actors+$A00+Actor::status)
    bpl @loc_C27D41
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C27D41
    lda #$0006
    sta z:<setupScratch
    jsr WallFace_ReviveEye
@loc_C27D41:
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
; 28 (ProjectilePull_Update) with attack $2E and toggles shotSide; else the nearest character in 8
; directions gets kind 30 (ProjectileDrop_Update) with attack $2E.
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
    bcs @loc_C27D8B
    stz z:<setupScratch
    stz z:<(setupScratch+2)
    ldy a:BossObject::targetSlot,x
    lda #$001C
    jsr SetupObj_SpawnProjectile
    lda #$002E
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadAttackRecord
@loc_C27D8B:
    ldx z:<setupCurObject
    lda #$0001
    eor a:WallFace::shotSide,x
    sta a:WallFace::shotSide,x
    rts
@fallingShot:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    stz z:<setupScratch
    stz z:<(setupScratch+2)
    ldy a:BossObject::targetSlot,x
    lda #$001E
    jsr SetupObj_SpawnProjectile
    lda #$002E
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    rts

; Casts spell $21 (REVIVIFIER in the spell table, assets/tables/spells.tsv) from self on target $0295 (slot + 1): spellId, one target, spirit 0; Spell_BeginCastFar
; (Stub_Spell_BeginCast) and, if it returns 0, Stub_Spell_CastFar. M = 8 while the spell fields are written.
WallFace_ReviveEye:
    ldx z:<setupCurObject
    sep #$20
    .a8
    lda #$21
    sta a:Actor::spellId,x
    lda #$01
    sta a:Actor::spellTargetCount,x
    stz a:Actor::spellSpirit,x
    lda z:<setupScratch
    sta a:Actor::spellTargets,x
    stz a:Actor::spellTargets+1,x
    stz a:Actor::spellTargets+2,x
    rep #$20
    .a16
    jsl Stub_Spell_BeginCast
    and #$00FF
    bne @loc_C27DE6
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@loc_C27DE6:
    rts

; While ySpeedSub is set moves the wall down (WallFace_MoveDown); at mapY >= $118 with self alive sets
; the hp of the three characters to 0 (crushed).
WallFace_AdvanceAndCrush:
    lda a:SetupObject::ySpeedSub,x
    beq @loc_C27E07
    jsr WallFace_MoveDown
    ldx z:<setupCurObject
    lda a:SetupObject::mapY,x
    .a16
    cmp #$0118
    bcc @loc_C27E07
    lda a:Actor::status,x
    bmi @loc_C27E07
    stz a:.loword(actors+Actor::hp)
    stz a:.loword(actors+$200+Actor::hp)
    stz a:.loword(actors+$400+Actor::hp)
@loc_C27E07:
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
    bcc @loc_C27E38
@undoMove:
    lda a:SetupObject::mapYSub,x
    sec
    sbc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
@loc_C27E38:
    rts

; For each character with slotState 1 whose box (D9:7F09 by shadowSize) overlaps self's box (sizeIndex)
; (SetupObj_TestCharacterOverlap): Actor ySpeed and moveTimer = 5 (a 5-frame push). Out: carry set if any was touched.
WallFace_PushCharacters:
    stz z:<(setupWorkArea+40)
    lda a:SetupObject::mapX,x
    sta z:<(setupWorkArea+10)
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::groundOffset,x
    sta z:<(setupWorkArea+18)
    lda a:SetupObject::sizeIndex,x
    asl a
    tax
    lda f:Math_SineQuarterBytes+297,x
    .a16
    and #$00FF
    sta z:<(setupWorkArea+12)
    lda f:Math_SineQuarterBytes+298,x
    and #$00FF
    sta z:<(setupWorkArea+20)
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
    cmp #$0001
    bne @loc_C27EB3
    lda a:Actor::xPos,x
    sta z:<(setupWorkArea+26)
    lda a:Actor::yPos,x
    sta z:<(setupWorkArea+34)
    lda a:Actor::shadowSize,x
    and #$0003
    inc a
    asl a
    tax
    lda f:Math_SineQuarterBytes+297,x
    and #$00FF
    sta z:<(setupWorkArea+28)
    lda f:Math_SineQuarterBytes+298,x
    and #$00FF
    sta z:<(setupWorkArea+36)
    jsr SetupObj_TestCharacterOverlap
    bcc @loc_C27EB3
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
    sta z:<(setupWorkArea+40)
@loc_C27EB3:
    iny
    cpy #$0003
    bne @nextCharacter
    ldx z:<setupCurObject
    lda z:<(setupWorkArea+40)
    beq @loc_C27EC1
    sec
    rts
@loc_C27EC1:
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

; State 0: frame bank $C7, slotState 1, +$92 = $3000, sprite script 0, z 0, state 1, clears bytes $46,
; $47, $74, facing 1; allocates WallFaceCaster_UpdateLeft (eye = self, wall), and makes self a monster
; of type WallFace_EyeTypes[spawnParam] (Stub_Stats_InitActor); runs on into the intro wait.
WallFaceEye_StartLeft:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0001
    sta a:Actor::slotState,x
    lda #$3000
    sta a:$0092,x
    lda #$0000
    jsr SetupObj_SetAnimation
    stz a:SetupObject::z,x
    inc a:SetupObject::state,x
    sep #$20
    .a8
    stz a:$0046,x
    stz a:$0047,x
    stz a:Actor::typeRecord+4,x
    lda #$01
    sta a:Actor::facing,x
    rep #$20
    .a16
    lda a:WallFaceEye::wall,x
    sta z:<setupScratch
    lda a:SetupObject::spawnParam,x
    sta z:<(setupScratch+2)
    .i16
    ldy #$3901
    ldx #.loword(WallFaceCaster_UpdateLeft)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:WallFaceCaster::eye,x
    lda z:<setupScratch
    sta a:WallFaceCaster::wall,x
    lda z:<(setupScratch+2)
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
    bcc @loc_C27F52
    lda #$011A
    jsr SetupObj_SetAnimation
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@loc_C27F52:
    clc
    rts

; State 2: frees self when the wall is in state 6; on a hit goes to state 3 (WallFaceEye_TestHit); else
; stands at the wall - $40, + $10 and copies its targetSlot and targetAngle.
WallFaceEye_FollowLeft:
    ldx z:<setupCurObject
    ldy a:WallFaceEye::wall,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0006
    beq @loc_C27F88
    jsr WallFaceEye_TestHit
    bcs @loc_C27F86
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
@loc_C27F86:
    clc
    rts
@loc_C27F88:
    sec
    rts

; State 3 (hit pause): after 24 frames back to state 2 with script $118 if alive, else state 4, script 0.
WallFaceEye_HitPauseLeft:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @loc_C27FB3
    lda a:Actor::status,x
    bmi @loc_C27FA7
    dec a:SetupObject::state,x
    lda #$0118
    jsr SetupObj_SetAnimation
    stz a:SetupObject::stateTimer,x
    clc
    rts
@loc_C27FA7:
    inc a:SetupObject::state,x
    lda #$0000
    jsr SetupObj_SetAnimation
    stz a:SetupObject::stateTimer,x
@loc_C27FB3:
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
    cmp #$0006
    beq @loc_C27FE3
    lda a:Actor::status,x
    bmi @loc_C27FE1
    lda #$0001
    sta a:SetupObject::state,x
@loc_C27FE1:
    clc
    rts
@loc_C27FE3:
    sec
    rts

; On a hit (SetupObj_TakeHitReaction after sub_C2051C): state + 1, sprite script $12E, stateTimer 0,
; combatEvents bit 7 cleared. Out: carry set when hit.
WallFaceEye_TestHit:
    jsr sub_C2051C
    jsr SetupObj_TakeHitReaction
    bcc @loc_C28008
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$012E
    jsr SetupObj_SetAnimation
    stz a:SetupObject::stateTimer,x
    sep #$20
    .a8
    lda a:combatEvents
    and #$7F
    sta a:combatEvents
    rep #$20
    .a16
    sec
@loc_C28008:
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
    lda #$0001
    sta a:Actor::slotState,x
    lda #$3000
    sta a:$0092,x
    lda a:SetupObject::flags,x
    ora #$0040
    sta a:SetupObject::flags,x
    lda #$0000
    jsr SetupObj_SetAnimation
    stz a:SetupObject::z,x
    inc a:SetupObject::state,x
    sep #$20
    .a8
    stz a:$0046,x
    stz a:$0047,x
    stz a:Actor::typeRecord+4,x
    lda #$01
    sta a:Actor::facing,x
    rep #$20
    .a16
    lda a:WallFaceEye::wall,x
    sta z:<setupScratch
    lda a:SetupObject::spawnParam,x
    sta z:<(setupScratch+2)
    .i16
    ldy #$3901
    ldx #.loword(WallFaceCaster_UpdateRight)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:WallFaceCaster::eye,x
    lda z:<setupScratch
    sta a:WallFaceCaster::wall,x
    lda z:<(setupScratch+2)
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
    bcc @loc_C280A1
    lda #$011A
    jsr SetupObj_SetAnimation
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@loc_C280A1:
    clc
    rts

; State 2: as WallFaceEye_FollowLeft at the wall + $40, + $10.
WallFaceEye_FollowRight:
    ldx z:<setupCurObject
    ldy a:WallFaceEye::wall,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0006
    beq @loc_C280D7
    jsr WallFaceEye_TestHit
    bcs @loc_C280D5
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
@loc_C280D5:
    clc
    rts
@loc_C280D7:
    sec
    rts

; State 3: as WallFaceEye_HitPauseLeft.
WallFaceEye_HitPauseRight:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @loc_C28104
    lda a:Actor::status,x
    bmi @loc_C280F6
    dec a:SetupObject::state,x
    lda #$0118
    jsr SetupObj_SetAnimation
    stz a:SetupObject::stateTimer,x
    clc
    rts
@loc_C280F6:
    inc a:SetupObject::state,x
    lda #$0000
    jsr SetupObj_SetAnimation
    stz a:SetupObject::stateTimer,x
    clc
    rts
@loc_C28104:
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
    cmp #$0006
    beq @loc_C28134
    lda a:Actor::status,x
    bmi @loc_C28132
    lda #$0001
    sta a:SetupObject::state,x
@loc_C28132:
    clc
    rts
@loc_C28134:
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
    lda #$0001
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
    cmp #$0006
    beq @loc_C2818F
    ldy a:WallFaceCaster::wall,x
    lda a:WallFace::eyeOrder,y
    bit #$8000
    beq @loc_C2818D
    and #$00FF
    sta a:WallFaceCaster::attack,x
    inc a:SetupObject::state,x
    lda #$011C
    jsr SetupObj_SetAnimation
    lda #$0000
    sta a:WallFace::eyeOrder,y
@loc_C2818D:
    clc
    rts
@loc_C2818F:
    sec
    rts

; State 2: when the animation ends back to state 1, sprite script $11D, and the attack runs.
WallFaceCaster_AttackLeft:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C281A7
    dec a:SetupObject::state,x
    .a16
    lda #$011D
    jsr SetupObj_SetAnimation
    lda a:WallFaceCaster::attack,x
    jsr WallFaceCaster_RunAttackLeft
@loc_C281A7:
    clc
    rts

; Runs WallFaceCaster_LeftAttacks[spawnParam * 4 + attack] (A = attack). In: X = self.
WallFaceCaster_RunAttackLeft:
    asl a
    sta z:<setupScratch
    lda a:SetupObject::spawnParam,x
    asl a
    asl a
    asl a
    clc
    adc z:<setupScratch
    tax
    jmp (.loword(WallFaceCaster_LeftAttacks),x)

; Fires projectile kind $17 at dx $18 (WallFaceCaster_FireShot). Doom's Wall attack 0 (also Wall Face 0).
WallFaceCaster_FireShot17:
    .a16
    lda #$0018
    sta z:<setupScratch
    stz z:<(setupScratch+2)
    lda #$0017
    jsr WallFaceCaster_FireShot
    rts

; Fires projectile kind $0A at dx $18.
WallFaceCaster_FireShot0A:
    .a16
    lda #$0018
    sta z:<setupScratch
    stz z:<(setupScratch+2)
    lda #$000A
    jsr WallFaceCaster_FireShot
    rts

; The eye casts spell $0B (CURE WATER) on set-up slot 3 (the wall, target byte 4); Spell_BeginCastFar, Stub_Spell_CastFar.
WallFaceCaster_CureWall:
    ldx z:<setupCurObject
    lda a:WallFaceCaster::eye,x
    sta z:<setupScratch
    tax
    sep #$20
    .a8
    lda #$0B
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
    bne @loc_C2820C
    lda z:<setupScratch
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@loc_C2820C:
    rts

; Fires projectile kind $10 at dx $18.
WallFaceCaster_FireShot10:
    .a16
    lda #$0018
    sta z:<setupScratch
    stz z:<(setupScratch+2)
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
    lda #$0001
    sta a:Actor::slotState,x
    lda #$011B
    jsr SetupObj_SetAnimation
    lda a:SetupObject::flags,x
    ora #$0040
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
    cmp #$0006
    beq @loc_C2827B
    ldy a:WallFaceCaster::wall,x
    lda a:WallFace::eyeOrder,y
    bit #$4000
    beq @loc_C28279
    and #$00FF
    sta a:WallFaceCaster::attack,x
    inc a:SetupObject::state,x
    lda #$011C
    jsr SetupObj_SetAnimation
    lda #$0000
    sta a:WallFace::eyeOrder,y
@loc_C28279:
    clc
    rts
@loc_C2827B:
    sec
    rts

; State 2: when the animation ends back to state 1 and runs the attack.
WallFaceCaster_AttackRight:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C28293
    dec a:SetupObject::state,x
    .a16
    lda #$011D
    jsr SetupObj_SetAnimation
    lda a:WallFaceCaster::attack,x
    jsr WallFaceCaster_RunAttackRight
@loc_C28293:
    clc
    rts

; Runs WallFaceCaster_RightAttacks[spawnParam * 2 + attack] (A = attack, 0-1).
WallFaceCaster_RunAttackRight:
    asl a
    sta z:<setupScratch
    lda a:SetupObject::spawnParam,x
    asl a
    asl a
    clc
    adc z:<setupScratch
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
; (Stub_Stats_LoadAttackRecord), then SetupObj_SpawnProjectile of kind A from the eye at ($0295, $0297)
; toward self's targetSlot. In: A = kind (= attack), $0295/$0297 = dx, dy.
WallFaceCaster_FireShot:
    sta z:<(setupWorkArea+10)
    ldx z:<setupCurObject
    sep #$20
    .a8
    stz a:Actor::struckMask,x
    rep #$20
    .a16
    lda a:WallFaceCaster::eye,x
    tax
    lda z:<(setupWorkArea+10)
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    ldy a:BossObject::targetSlot,x
    lda a:WallFaceCaster::eye,x
    tax
    lda z:<(setupWorkArea+10)
    jsr SetupObj_SpawnProjectile
    rts

; The eye casts spell A at its targetSlot (spellTargets = slot + 1, one target, spirit 0), then
; Spell_BeginCastFar / Stub_Spell_CastFar. M = 8 while the spell fields are written.
WallFaceCaster_CastSpell:
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda a:WallFaceCaster::eye,x
    sta z:<setupScratch
    tax
    sep #$20
    .a8
    lda z:<(setupScratch+2)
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
    ldx z:<setupScratch
    jsl Stub_Spell_BeginCast
    and #$00FF
    bne @loc_C28321
    lda z:<setupScratch
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@loc_C28321:
    rts

; Puts the caster $18 pixels beside the eye (left of it unless the eye is h-flipped), $12 below, copies
; targetSlot / targetAngle and sways x by cos(targetAngle * 4) / 32.
WallFaceCaster_FollowEye:
    ldy a:WallFaceCaster::eye,x
    lda a:SetupObject::flags,y
    .a16
    bit #$0040
    bne @loc_C28339
    lda a:SetupObject::mapX,y
    clc
    adc #$0018
    sta a:SetupObject::mapX,x
    bra @loc_C28343
@loc_C28339:
    lda a:SetupObject::mapX,y
    sec
    sbc #$0018
    sta a:SetupObject::mapX,x
@loc_C28343:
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

; State 0: frame bank $C7, slotState 1, sprite script $12C, z 0, first paletteRows word = $07FF, state 1.
WallFaceOverlay_StartLeft:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0001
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
    cmp #$0006
    beq @loc_C283AF
    jsr WallFaceOverlay_MatchEyeLeft
    clc
    rts
@loc_C283AF:
    sec
    rts

; Finds the eye's framePtr in WallFaceOverlay_LeftEyeFrames (3 words) and starts the sprite script of the
; same index in WallFaceOverlay_LeftAnims. Out: carry set if the frame is not in the table.
WallFaceOverlay_MatchEyeLeft:
    ldy a:WallFaceOverlay::eye,x
    lda a:SetupObject::framePtr,y
    sta z:<setupScratch
    .i16
    ldx #$0000
@loc_C283BC:
    lda f:WallFaceOverlay_LeftEyeFrames,x
    cmp z:<setupScratch
    beq @loc_C283CD
    inx
    inx
    cpx #$0006
    bne @loc_C283BC
    sec
    rts
@loc_C283CD:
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
    lda #$0001
    sta a:Actor::slotState,x
    lda #$0132
    jsr SetupObj_SetAnimation
    stz a:SetupObject::z,x
    lda #$07FF
    sta a:Actor::screenY,x
    inc a:SetupObject::state,x

; State 1: stands on the eye and matches its frame; when the wall is in state 6, script $133, state 2.
WallFaceOverlay_FollowRight:
    ldx z:<setupCurObject
    ldy a:WallFaceOverlay::wall,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0006
    beq @loc_C28421
    lda a:SetupObject::mapX,y
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    sta a:SetupObject::mapY,x
    jsr WallFaceOverlay_MatchEyeRight
    clc
    rts
@loc_C28421:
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
    sta z:<setupScratch
    .i16
    ldx #$0000
@loc_C28439:
    lda f:WallFaceOverlay_RightEyeFrames,x
    cmp z:<setupScratch
    beq @loc_C2844A
    inx
    inx
    cpx #$0006
    bne @loc_C28439
    sec
    rts
@loc_C2844A:
    lda f:WallFaceOverlay_RightAnims,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    clc
    rts

; Handler of the slime (set-up types $6A Lime Slime, $7C Dread Slime = spawnParam 0 / 1): refills its
; MP ($63 / $63) every frame, then LimeSlime_States[state].
LimeSlime_Update:
    .a16
    lda #$6363
    sta a:Actor::mp,x
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(LimeSlime_States),x)

; States: 0 start, 1 creep, 2 attack, 3 hit pause, 4 check defeated, 5 explosions, 6 fade.
LimeSlime_States:
    .addr .loword(LimeSlime_Start)
    .addr .loword(LimeSlime_Creep)
    .addr .loword(LimeSlime_Attack)
    .addr .loword(LimeSlime_HitPause)
    .addr .loword(LimeSlime_CheckDefeated)
    .addr .loword(SetupObj_DeathExplosions)
    .addr .loword(SetupObj_DeathFade)

; State 0: byte +$0A = $FF, sprite script $10B, drawFlags = low priority, sizeIndex 8, thinkDelay,
; clears element and blobsThrown, centerYOffset -12, height 12, setupAnimCommandActor = -1; allocates the
; Mode 7 body (LimeSlimeBody_Update) 16 pixels above, sizes it, and allocates LimeSlimeFlash_Update and
; a DialogueAnchor_Update record.
LimeSlime_Start:
    ldx z:<setupCurObject
    sep #$20
    .a8
    lda #$FF
    sta a:LimeSlime::counterSpell,x
    rep #$20
    .a16
    inc a:SetupObject::state,x
    lda #$010B
    jsr SetupObj_SetAnimation
    lda #$0008
    sta a:SetupObject::drawFlags,x
    lda #$0008
    sta a:SetupObject::sizeIndex,x
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::frameCounter,x
    stz a:LimeSlime::element,x
    stz a:LimeSlime::blobsThrown,x
    lda #$FFF4
    sta a:SetupObject::centerYOffset,x
    eor z:<setupAllOnes
    inc a
    sta a:Actor::height,x
    lda z:<setupAllOnes
    sta a:setupAnimCommandActor
    lda a:SetupObject::mapX,x
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sec
    sbc #$0010
    sta z:<(setupScratch+2)
    lda a:SetupObject::spawnParam,x
    sta z:<(setupScratch+4)
    txa
    sta z:<(setupScratch+6)
    .i16
    ldx #.loword(LimeSlimeBody_Update)
    ldy #$290D
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
    lda z:<(setupScratch+4)
    sta a:SetupObject::spawnParam,x
    lda z:<(setupScratch+6)
    sta a:LimeSlimeBody::slime,x
    txa
    ldx z:<setupCurObject
    sta a:LimeSlime::body,x
    jsr LimeSlime_UpdateSize
    ldx #.loword(LimeSlimeFlash_Update)
    ldy #$B821
    jsr SetupObj_Allocate
    ldx #.loword(DialogueAnchor_Update)
    ldy #$2A20
    jsr SetupObj_Allocate

; State 1: a hit goes to state 3; at thinkDelay state 2; Lime Slime changes its element after a blob was
; thrown (LimeSlime_ChangeElement); then steps toward the farthest character.
LimeSlime_Creep:
    ldx z:<setupCurObject
    jsr LimeSlime_TestHit
    bcs @move
    lda a:SetupObject::frameCounter,x
    cmp a:BossObject::thinkDelay,x
    bcc @loc_C28510
    inc a:SetupObject::state,x
    clc
    rts
@loc_C28510:
    lda a:SetupObject::spawnParam,x
    bne @move
    lda a:LimeSlime::blobsThrown,x
    .a16
    cmp #$0001
    bcc @move
    stz a:LimeSlime::blobsThrown,x
    jsr LimeSlime_ChangeElement
@move:
    jsr LimeSlime_MoveTowardTarget
    clc
    rts

; Picks a new element 0-2 (random, must differ): Actor absorbFlags / baseElements word from
; LimeSlime_Elements, paletteRowIds+7 and colour row 13 = palette $5B + element (with a 16-step fade
; task), sound $86.
LimeSlime_ChangeElement:
    stz a:SetupObject::stateTimer,x
    .a16
    lda #$0003
    jsr SetupRng_Range
    ldx z:<setupCurObject
    cmp a:LimeSlime::element,x
    beq @loc_C28574
    sta a:LimeSlime::element,x
    asl a
    tax
    lda f:LimeSlime_Elements,x
    ldx z:<setupCurObject
    sta a:Actor::absorbFlags,x
    lda a:LimeSlime::element,x
    clc
    adc #$005B
    .i16
    ldx #$0007
    sep #$20
    .a8
    sta a:paletteRowIds,x
    rep #$20
    .a16
    txy
    tax
    lda #$0010
    jsr SetupObj_SpawnPaletteTask
    lda #$0086
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
    lda a:LimeSlime::element,x
    clc
    adc #$005B
    ldx #$000D
    jsr Setup_SetPaletteRow
@loc_C28574:
    rts

; Elements by LimeSlime::element: word stored at Actor::absorbFlags (absorbFlags, baseElements).
LimeSlime_Elements:
    .word $0110, $0010, $0810, $0410

; On a hit (SetupObj_TakeHitReaction after sub_C2051C): state 3, hitFlag = $FFFF, stateTimer 0. Carry set then.
LimeSlime_TestHit:
    jsr sub_C2051C
    jsr SetupObj_TakeHitReaction
    bcc @loc_C28596
    ldx z:<setupCurObject
    .a16
    lda #$0003
    sta a:SetupObject::state,x
    lda z:<setupAllOnes
    sta a:LimeSlime::hitFlag,x
    stz a:SetupObject::stateTimer,x
    sec
@loc_C28596:
    rts

; targetSlot = farthest character, direction 0-7 to it, mapX / mapY += LimeSlime_StepOffsets[dir].
LimeSlime_MoveTowardTarget:
    jsr SetupObj_FindFarthestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    asl a
    asl a
    tax
    lda f:LimeSlime_StepOffsets,x
    sta z:<setupScratch
    lda f:LimeSlime_StepOffsets+2,x
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda z:<setupScratch
    clc
    adc a:SetupObject::mapX,x
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    clc
    adc a:SetupObject::mapY,x
    sta a:SetupObject::mapY,x
    rts

; Step per direction 0-7: x, y words (read as two interleaved word columns at +0 and +2).
LimeSlime_StepOffsets:
    .word $0001, $0000
    .word $0001, $0001
    .word $0000, $0001
    .word $FFFF, $0001
    .word $FFFF, $0000
    .word $FFFF, $FFFF
    .word $0000, $FFFF
    .word $0001, $FFFF

; State 2: new thinkDelay, targetSlot = farthest. Lime Slime: 1 in 4 casts one of LimeSlime_LimeSpells,
; else throws a blob (blobsThrown + 1). Dread Slime: casts back counterSpell if it is set
; (LimeSlime_TakeCounterSpell), else 50% one of LimeSlime_DreadSpells. Back to state 1.
LimeSlime_Attack:
    ldx z:<setupCurObject
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::frameCounter,x
    jsr SetupObj_FindFarthestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    lda a:SetupObject::spawnParam,x
    bne @dreadSlime
    .a16
    lda #$0003
    jsr SetupRng_Range
    bne @loc_C28612
    jsr LimeSlime_CastRandomSpell
    ldx z:<setupCurObject
    dec a:SetupObject::state,x
    clc
    rts
@loc_C28612:
    jsr LimeSlime_ThrowBlob
    ldx z:<setupCurObject
    inc a:LimeSlime::blobsThrown,x
    dec a:SetupObject::state,x
    clc
    rts
@dreadSlime:
    jsr LimeSlime_TakeCounterSpell
    bcs @loc_C28642
    and #$00FF
    ora #$0000
    jsr SetupObj_SetSpellTargets
    jsl Stub_Spell_BeginCast
    and #$00FF
    bne @loc_C28673
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
    bra @loc_C28673
@loc_C28642:
    lda #$0001
    jsr SetupRng_Range
    bne @loc_C28673
    lda #$0003
    jsr SetupRng_Range
    tax
    lda f:LimeSlime_DreadSpells,x
    and #$00FF
    ora #$0000
    ldx z:<setupCurObject
    jsr SetupObj_SetSpellTargets
    jsl Stub_Spell_BeginCast
    and #$00FF
    bne @loc_C28673
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@loc_C28673:
    ldx z:<setupCurObject
    dec a:SetupObject::state,x
    clc
    rts

; If byte +$0A (counterSpell) is one of the 10 ids of LimeSlime_CounterSpells: sets it to $FF and
; returns it in A with carry clear; else carry set. M = X = 8 inside (X = 16 on return).
LimeSlime_TakeCounterSpell:
    lda a:LimeSlime::counterSpell,x
    sep #$30
    .a8
    .i8
    sta z:<setupScratch
    ldx #$00
@loc_C28683:
    lda f:LimeSlime_CounterSpells,x
    cmp z:<setupScratch
    beq @loc_C28696
    inx
    cpx #$0A
    bcc @loc_C28683
    rep #$30
    .a16
    .i16
    ldx z:<setupCurObject
    sec
    rts
@loc_C28696:
    rep #$10
    ldx z:<setupCurObject
    .a8
    lda #$FF
    sta a:LimeSlime::counterSpell,x
    lda z:<setupScratch
    rep #$20
    .a16
    clc
    rts

; Spell ids the Dread Slime casts back (LimeSlime_TakeCounterSpell).
LimeSlime_CounterSpells:
    .byte $01, $00, $06, $08, $0D, $0C, $13, $12, $1F, $28

LimeSlime_DreadSpells:
    .byte $07, $07, $07, $07

; Casts a random one of LimeSlime_LimeSpells (7 bytes, random 0-6) at the target.
LimeSlime_CastRandomSpell:
    .a16
    lda #$0006
    jsr SetupRng_Range
    tax
    lda f:LimeSlime_LimeSpells,x
    and #$00FF
    ora #$0000
    ldx z:<setupCurObject
    jsr SetupObj_SetSpellTargets
    jsl Stub_Spell_BeginCast
    and #$00FF
    bne @loc_C286DC
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@loc_C286DC:
    rts

LimeSlime_LimeSpells:
    .byte $24, $24, $24, $25, $25, $25, $26

; Throws a blob: clears struckMask, attack LimeSlime_BlobAttacks[element] (Stub_Stats_LoadAttackRecord),
; allocates LimeSlimeBlob_Update at self (targetSlot, slime = self, target record), gravity on.
LimeSlime_ThrowBlob:
    ldx z:<setupCurObject
    sep #$20
    .a8
    stz a:Actor::struckMask,x
    rep #$20
    .a16
    lda a:LimeSlime::element,x
    tax
    lda f:LimeSlime_BlobAttacks,x
    and #$00FF
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sta z:<(setupScratch+2)
    lda a:BossObject::targetSlot,x
    sta z:<(setupScratch+4)
    xba
    asl a
    clc
    adc #$E000
    sta z:<(setupScratch+6)
    .i16
    ldx #.loword(LimeSlimeBlob_Update)
    ldy #$AA01
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
    lda z:<(setupScratch+4)
    sta a:BossObject::targetSlot,x
    lda z:<setupCurObject
    sta a:LimeSlimeBlob::slime,x
    lda z:<(setupScratch+6)
    sta a:LimeSlimeBlob::target,x
    lda #$0001
    sta a:SetupObject::drawFlags,x
    stz a:SetupObject::xSpeed,x
    stz a:SetupObject::ySpeed,x
    rts

LimeSlime_BlobAttacks:
    .byte $53, $54, $55, $56

; State 3: after 12 frames state 4 if dead (SetupObj_TestDead), else state 1, hitFlag 0, new size.
LimeSlime_HitPause:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$000C
    bcc @loc_C2876A
    jsr SetupObj_TestDead
    bcc @loc_C2875E
    inc a:SetupObject::state,x
    clc
    rts
@loc_C2875E:
    lda #$0001
    sta a:SetupObject::state,x
    stz a:LimeSlime::hitFlag,x
    jsr LimeSlime_UpdateSize
@loc_C2876A:
    clc
    rts

; LimeSlime_SizeRoutines[spawnParam]: sets the body's targetScale and self's sizeIndex from the HP.
LimeSlime_UpdateSize:
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    jmp (.loword(LimeSlime_SizeRoutines),x)

LimeSlime_SizeRoutines:
    .addr .loword(LimeSlime_GrowWithDamage)
    .addr .loword(LimeSlime_ShrinkWithDamage)

; Lime Slime grows as it loses HP: ratio = (hpMax - hp) * 256 / hpMax; targetScale = ratio + $80,
; sizeIndex = 8 + min(4, ratio * 4 / 256).
LimeSlime_GrowWithDamage:
    ldx z:<setupCurObject
    stz z:<mathOperandA
    stz z:<(mathOperandA+2)
    stz z:<(mathOperandB+2)
    lda a:Actor::hpMax,x
    sta z:<mathOperandB
    sec
    sbc a:Actor::hp,x
    sta z:<(mathOperandA+1)
    jsr Math_Divide32
    lda z:<mathResult
    clc
    .a16
    adc #$0080
    sta z:<setupScratch
    ldx z:<setupCurObject
    lda a:LimeSlime::body,x
    tax
    lda z:<setupScratch
    sta a:LimeSlimeBody::targetScale,x
    lda #$0004
    sta z:<mathOperandA
    lda z:<mathResult
    sta z:<mathOperandB
    jsr Math_Multiply16
    lda z:<(mathResult+1)
    cmp #$0004
    bcc @loc_C287B7
    lda #$0004
@loc_C287B7:
    ldx z:<setupCurObject
    clc
    adc #$0008
    sta a:SetupObject::sizeIndex,x
    rts

; Dread Slime shrinks as it loses HP: ratio = hp * 256 / hpMax; targetScale = ratio * $CC / 256 + $33,
; sizeIndex = 12 + min(4, targetScale * 4 / 256).
LimeSlime_ShrinkWithDamage:
    ldx z:<setupCurObject
    stz z:<mathOperandA
    stz z:<(mathOperandA+2)
    stz z:<(mathOperandB+2)
    lda a:Actor::hp,x
    sta z:<(mathOperandA+1)
    lda a:Actor::hpMax,x
    sta z:<mathOperandB
    jsr Math_Divide32
    lda z:<mathResult
    sta z:<setupScratch
    sta z:<mathOperandA
    .a16
    lda #$00CC
    sta z:<mathOperandB
    jsr Math_Multiply16
    lda z:<(mathResult+1)
    clc
    adc #$0033
    sta z:<setupScratch
    ldx z:<setupCurObject
    lda a:LimeSlime::body,x
    tax
    lda z:<setupScratch
    sta a:LimeSlimeBody::targetScale,x
    lda #$0004
    sta z:<mathOperandA
    lda z:<setupScratch
    sta z:<mathOperandB
    jsr Math_Multiply16
    lda z:<(mathResult+1)
    cmp #$0004
    bcc @loc_C2880D
    lda #$0004
@loc_C2880D:
    ldx z:<setupCurObject
    clc
    adc #$000C
    sta a:SetupObject::sizeIndex,x
    rts
