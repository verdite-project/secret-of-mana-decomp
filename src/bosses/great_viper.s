; bosses/great_viper.s
; C2:74F9-C2:7AF4
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export GreatViper_Init, GreatViper_ChooseIdleList, GreatViper_ChooseAttack
.export GreatViper_ChooseHitList, GreatViper_SwallowTarget, GreatViper_MoveWeaving
.export GreatViper_MoveWeavingMirrored, GreatViper_ReleaseTarget, GreatViper_CheckDefeated
.export GreatViper_DeathCyclePalettes, GreatViper_StartBurst, GreatViper_WaitBurstEnd
.export GreatViper_KillAfterBurst, GreatViper_TriggerDefeatEvent

; GreatViper_Record Init hook: frame bank C7, path origin (pathOriginX / pathOriginY) = own position, sizeIndex 2,
; layerFlags 2, z 0; spawns the body chain: GreatViperSegment records (6 for spawnParam 0, 5 otherwise;
; flags $1801 for the first two, $3801 after), then two GreatViperTail records (spawnParam 0 / 1). Each
; piece gets params = the piece before it (the head for the first), params+2 = its starting bob angle (bobAngle; multiples of
; $CC; the tails keep $4C8 / $594 also when the sixth segment is missing) and params+4 = its bob
; height (bobHeight: 1, 2, 4, then 8). Allocation failures are not checked.
GreatViper_Init:
    jsr SetupObj_SelectFrameBankC7
    lda a:SetupObject::mapX,x
    sta a:pathOriginX
    lda a:SetupObject::mapY,x
    sta a:pathOriginY
    .a16
    lda #$0002
    sta a:SetupObject::sizeIndex,x
    sta a:Actor::layerFlags,x
    stz a:SetupObject::z,x
    .i16
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|$1
    ldx #.loword(GreatViperSegment_Update)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:ViperSegment::leader,x
    lda #$0000
    sta a:ViperSegment::bobAngle,x
    lda #$0001
    sta a:ViperSegment::bobHeight,x
    stx z:<prevPiece
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|$1
    ldx #.loword(GreatViperSegment_Update)
    jsr SetupObj_Allocate
    lda z:<prevPiece
    sta a:ViperSegment::leader,x
    lda #$00CC
    sta a:ViperSegment::bobAngle,x
    lda #$0002
    sta a:ViperSegment::bobHeight,x
    stx z:<prevPiece
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$1
    ldx #.loword(GreatViperSegment_Update)
    jsr SetupObj_Allocate
    lda z:<prevPiece
    sta a:ViperSegment::leader,x
    lda #$0198
    sta a:ViperSegment::bobAngle,x
    lda #$0004
    sta a:ViperSegment::bobHeight,x
    stx z:<prevPiece
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$1
    ldx #.loword(GreatViperSegment_Update)
    jsr SetupObj_Allocate
    lda z:<prevPiece
    sta a:ViperSegment::leader,x
    lda #$0264
    sta a:ViperSegment::bobAngle,x
    lda #$0008
    sta a:ViperSegment::bobHeight,x
    stx z:<prevPiece
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$1
    ldx #.loword(GreatViperSegment_Update)
    jsr SetupObj_Allocate
    lda z:<prevPiece
    sta a:ViperSegment::leader,x
    lda #$0330
    sta a:ViperSegment::bobAngle,x
    lda #$0008
    sta a:ViperSegment::bobHeight,x
    stx z:<prevPiece
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    bne @tails
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$1
    ldx #.loword(GreatViperSegment_Update)
    jsr SetupObj_Allocate
    lda z:<prevPiece
    sta a:ViperSegment::leader,x
    lda #$03FC
    sta a:ViperSegment::bobAngle,x
    lda #$0008
    sta a:ViperSegment::bobHeight,x
    stx z:<prevPiece
@tails:
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$1
    ldx #.loword(GreatViperTail_Update)
    jsr SetupObj_Allocate
    lda z:<prevPiece
    sta a:ViperSegment::leader,x
    lda #$04C8
    sta a:ViperSegment::bobAngle,x
    lda #$0008
    sta a:ViperSegment::bobHeight,x
    stz a:SetupObject::spawnParam,x
    stx z:<prevPiece
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$1
    ldx #.loword(GreatViperTail_Update)
    jsr SetupObj_Allocate
    lda z:<prevPiece
    sta a:ViperSegment::leader,x
    lda #$0594
    sta a:ViperSegment::bobAngle,x
    lda #$0008
    sta a:ViperSegment::bobHeight,x
    lda #$0001
    sta a:SetupObject::spawnParam,x
    stx z:<prevPiece
    rts

; GreatViper_Record ChooseIdleList hook: one time in four the list for the current targetDir
; (GreatViper_StayIdleLists); else targets the nearest character, takes its quadrant (mathQuadrant),
; and when that is opposite to the current direction turns by one quadrant either way at random; list
; for the new targetDir at GreatViper_IdleListsByDirection (carry clear on this path only).
GreatViper_ChooseIdleList:
    .a16
    lda #$0003
    jsr SetupRng_Range
    bne @aimAtNearest
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:GreatViper_StayIdleLists,x
    rts
@aimAtNearest:
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    lda z:<mathQuadrant
    sta z:<newDirection
    ldx z:<setupCurObject
    sec
    sbc a:BossObject::targetDir,x
    bpl @compareQuadrant
    eor z:<setupAllOnes
    inc a
@compareQuadrant:
    cmp #$0002
    bne @setDir
    lda #$0001
    jsr SetupRng_Range
    bne @turnBack
    lda z:<newDirection
    inc a
    and #$0003
    sta z:<newDirection
    bra @setDir
@turnBack:
    lda z:<newDirection
    dec a
    and #$0003
    sta z:<newDirection
@setDir:
    lda z:<newDirection
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    asl a
    tax
    lda f:GreatViper_IdleListsByDirection,x
    clc
    rts

; GreatViper_Record ChooseAttack hook: targets the nearest character, targetDir = its quadrant. spawnParam 0:
; closer than 3 tiles the list for targetDir at GreatViper_CloseAttackLists; 6 tiles or more one time in
; eight GreatViper_AttackList16; else the one at GreatViper_AttackListsByDirection. spawnParam non-zero: closer than 3 tiles the one at GreatViper_CloseAttackListsParam1,
; else one of three at GreatViper_AttackListsParam1. Carry clear.
GreatViper_ChooseAttack:
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    lda z:<mathQuadrant
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    lda a:SetupObject::spawnParam,x
    bne @dragonWorm
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0003
    bcs @notNear
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:GreatViper_CloseAttackLists,x
    clc
    rts
@notNear:
    cmp #$0006
    bcc @dirList
    lda #$0007
    jsr SetupRng_Range
    bne @dirList
    lda #.loword(GreatViper_AttackList16)
    clc
    rts
@dirList:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:GreatViper_AttackListsByDirection,x
    clc
    rts
@dragonWorm:
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0003
    bcs @randomList
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:GreatViper_CloseAttackListsParam1,x
    clc
    rts
@randomList:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:GreatViper_AttackListsParam1,x
    clc
    rts

; Great Viper ChooseHitList hook: GreatViper_HitLists[targetDir].
GreatViper_ChooseHitList:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:GreatViper_HitLists,x
    rts

; 4 words: action-list addresses (bank C2) of the hit list per quadrant (targetDir 0-3).
GreatViper_HitLists:
    .addr .loword(GreatViper_HitList)
    .addr .loword(GreatViper_HitListDir1)
    .addr .loword(GreatViper_HitListDir2)
    .addr .loword(GreatViper_HitListDir3)

; Action step (op $03): when the target has no effect and no displayFlags puts it into reaction $24, hidden
; (displayFlags bit 7), status bit 0, flinchTimer $20. In: X = self.
GreatViper_SwallowTarget:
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
    bne @done
    lda a:Actor::displayFlags,y
    bne @done
    lda #$24
    sta a:Actor::reaction,y
    lda #$80
    ora a:Actor::displayFlags,y
    sta a:Actor::displayFlags,y
    lda #$01
    ora a:Actor::status,y
    sta a:Actor::status,y
    lda #$20
    sta a:Actor::flinchTimer,y
@done:
    rep #$20
    .a16
    rts

; Action move routine: moves the path origin by the speeds, advances the wave angle (mode + $20) and
; sets x = origin x + 8 * sin, y = origin y + 8 * sin (a diagonal weave).
GreatViper_MoveWeaving:
    jsr GreatViper_MovePathOrigin
    lda a:BossObject::mode,x
    clc
    .a16
    adc #$0020
    sta a:BossObject::mode,x
    jsr GreatViper_SetXFromPath
    jsr GreatViper_SetYFromPath
    rts

; The same weave mirrored in y (y = origin y - 8 * sin).
GreatViper_MoveWeavingMirrored:
    jsr GreatViper_MovePathOrigin
    lda a:BossObject::mode,x
    clc
    .a16
    adc #$0020
    sta a:BossObject::mode,x
    jsr GreatViper_SetXFromPath
    jsr GreatViper_SetYFromPathMirrored
    rts

; Path origin (pathOriginX / pathOriginY) += xSpeed / ySpeed.
GreatViper_MovePathOrigin:
    lda a:pathOriginX
    clc
    adc a:SetupObject::xSpeed,x
    sta a:pathOriginX
    lda a:pathOriginY
    clc
    adc a:SetupObject::ySpeed,x
    sta a:pathOriginY
    rts

; mapX = pathOriginX + 8 * sin(mode) (8.8 product, Math_MultiplySigned16).
GreatViper_SetXFromPath:
    lda a:BossObject::mode,x
    jsr Math_Sin
    sta z:<mathOperandA
    .a16
    lda #$0008
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    ldx z:<setupCurObject
    lda z:<(mathResult+1)
    clc
    adc a:pathOriginX
    sta a:SetupObject::mapX,x
    rts

; mapY = pathOriginY + 8 * sin(mode).
GreatViper_SetYFromPath:
    lda a:BossObject::mode,x
    jsr Math_Sin
    sta z:<mathOperandA
    .a16
    lda #$0008
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    ldx z:<setupCurObject
    lda a:pathOriginY
    clc
    adc z:<(mathResult+1)
    sta a:SetupObject::mapY,x
    rts

; mapY = pathOriginY - 8 * sin(mode).
GreatViper_SetYFromPathMirrored:
    lda a:BossObject::mode,x
    jsr Math_Sin
    sta z:<mathOperandA
    .a16
    lda #$0008
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    ldx z:<setupCurObject
    lda a:pathOriginY
    sec
    sbc z:<(mathResult+1)
    sta a:SetupObject::mapY,x
    rts

; Handler of a Great Viper body segment: dispatches state (GreatViperSegment_States).
GreatViperSegment_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(GreatViperSegment_States),x)

; States of GreatViperSegment_Update: GreatViperSegment_Start, GreatViperSegment_Follow, five times
; GreatViperSegment_StartBurst, GreatViperSegment_WaitBurstEnd (all in bosses).
GreatViperSegment_States:
    .addr .loword(GreatViperSegment_Start)
    .addr .loword(GreatViperSegment_Follow)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_WaitBurstEnd)

; Handler of the last two Great Viper pieces: dispatches state (GreatViperTail_States).
GreatViperTail_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(GreatViperTail_States),x)

; States of GreatViperTail_Update: GreatViperTail_Start, GreatViperTail_Follow, five times
; GreatViperSegment_StartBurst, GreatViperSegment_WaitBurstEnd (all in bosses).
GreatViperTail_States:
    .addr .loword(GreatViperTail_Start)
    .addr .loword(GreatViperTail_Follow)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_WaitBurstEnd)

; Segment state 0: frame bank C7, at the position of the piece before it, animation $13C, slotState 1,
; state + 1, action handler GreatViperSegment_FollowPath. Carry clear.
GreatViperSegment_Start:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    ldy a:ViperSegment::leader,x
    lda a:SetupObject::mapX,y
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    sta a:SetupObject::mapY,x
    .a16
    lda #$013C
    jsr SetupObj_SetAnimation
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    inc a:SetupObject::state,x
    lda #.loword(GreatViperSegment_FollowPath)
    sta a:SetupObject::actionHandler,x
    clc
    rts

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
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    inc a:SetupObject::state,x
    lda #.loword(GreatViperSegment_FollowPath)
    sta a:SetupObject::actionHandler,x
    clc
    rts

; Body segment, state 1: while the leader's state is below 7 faces the leader and passes the signal
; word down the delay line (from the head when the leader is $E600, set-up record 0, else from the
; leader); once the leader is dying, state 6 (the burst). Carry clear.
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
    bne @fromLeader
    jsr GreatViperSegment_TakeHeadSignal
    bra @done
@fromLeader:
    jsr GreatViperSegment_PassSignal
@done:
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
    bne @tailEnd1
    jsr GreatViperSegment_PassSignal
    bra @done
@tailEnd1:
    jsr GreatViperTail_PassSignal
@done:
    clc
    rts
@leaderDying:
    lda #$0006
    sta a:SetupObject::state,x
    clc
    rts

; States 2-6 of segments and tail ends: flags = $9811, sprite script $15C (burst), stateTimer = 0,
; state + 1, so state 7 follows state 6 (the Follow states enter at 6: one frame). Carry clear.
GreatViperSegment_StartBurst:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #SETUPOBJ_SOLID|SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_CELL_TILES|$1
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
    bne @waiting
    stz a:Actor::slotState,x
    sec
    rts
@waiting:
    clc
    rts

; Sets self's flip bits (SETUPOBJ_HFLIP / VFLIP) from the quadrant 0-3 of self as seen from the leader (mathQuadrant left by Math_Direction4, not its A)
; through the word table at GreatViperSegment_FlipByDirection. In: X = self.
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
    lda f:GreatViperSegment_FlipByDirection,x
    sta z:<flipBits
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    and #$FFFF ^ (SETUPOBJ_HFLIP|SETUPOBJ_VFLIP)
    ora z:<flipBits
    sta a:SetupObject::flags,x
    rts

; Tail end: faceDir = quadrant 0-3 of self as seen from the leader (mathQuadrant left by Math_Direction4); flip bits from the word table at
; GreatViperTail_FlipByDirection and sprite script from GreatViperTail_AnimByDirectionParam0 (end 0) or GreatViperTail_AnimByDirectionParam1 (end 1), indexed by
; faceDir. In: X = self.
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
    bne @tailEnd1
    lda a:ViperSegment::faceDir,x
    asl a
    tax
    lda f:GreatViperTail_FlipByDirection,x
    sta z:<flipBits
    lda f:GreatViperTail_AnimByDirectionParam0,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    bra @setFlip
@tailEnd1:
    lda a:ViperSegment::faceDir,x
    asl a
    tax
    lda f:GreatViperTail_FlipByDirection,x
    sta z:<flipBits
    lda f:GreatViperTail_AnimByDirectionParam1,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
@setFlip:
    lda a:SetupObject::flags,x
    .a16
    and #$FFFF ^ (SETUPOBJ_HFLIP|SETUPOBJ_VFLIP)
    ora z:<flipBits
    sta a:SetupObject::flags,x
    rts

; Action handler of segments and tail ends (set by GreatViperSegment_Start / GreatViperTail_Start):
; stands on the oldest path position (path0X/Y), bobs (z = bobHeight + bobHeight * cos(bobAngle) /
; 256, bobAngle + $10), and when the leader has moved since the newest entry pushes the leader's
; position into the 5-entry path queue. In: X = self.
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
    bne @pushPath
    lda a:SetupObject::mapY,y
    cmp a:ViperSegment::path4Y,x
    beq @leaderStill
@pushPath:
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

; First segment: shifts the signal delay line (signalOut <- signal1 <- signal0 <- word $B4 of the head
; (BossObject::initRoutine's cell, free once the head has started and reused as the signal word),
; which is then cleared); a signal of $FFFF leaving the line starts sprite script $13B (hurt).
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
    bne @done
    lda #$013B
    jsr SetupObj_SetAnimation
@done:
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
    bne @done
    lda #$013B
    jsr SetupObj_SetAnimation
@done:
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
    bne @done
@done:
    rts

; Action-script routine of the Great Viper, reached only through GreatViper_Action18
; (GreatViper_ActionTable): lets the swallowed character targetSlot go: REACTION_RELEASED unless an effect
; runs on it or self has status bit 7 (an 8-bit read: STATUS_CONFUSED, not STATUS_DEAD), flinchTimer = 1, displayFlags bit 7 cleared, all on the
; character. M = 8 inside, 16 on return.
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
    bne @setFlinch
    lda a:Actor::status,x
    bmi @setFlinch
    lda #REACTION_RELEASED
    sta a:Actor::reaction,y
@setFlinch:
    lda #$01
    sta a:Actor::flinchTimer,y
    lda #$7F
    and a:Actor::displayFlags,y
    sta a:Actor::displayFlags,y
    rep #$20
    .a16
    rts

; Great Viper extra state 4 (first entry of GreatViper_ExtraStates): once no effect runs on self, lets
; the target go (GreatViper_ReleaseTargetQuiet), state + 1 and SetupObj_StartDeath. Carry clear.
GreatViper_CheckDefeated:
    ldx z:<setupCurObject
    lda a:Actor::effectState,x
    .a16
    and #$00FF
    bne @done
    inc a:SetupObject::state,x
    jsr GreatViper_ReleaseTargetQuiet
    jsr SetupObj_StartDeath
@done:
    clc
    rts

; Extra state 5: cycles the palette rows for 24 frames (SetupObj_CyclePaletteRows), then removes the
; shadow (shadowSize 0), state + 1.
GreatViper_DeathCyclePalettes:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcs @finished
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@finished:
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
    lda #SETUPOBJ_SOLID|SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_CELL_TILES|$1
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

; Extra state 7: when the burst animation ends clears slotState and stateTimer and goes on to state 8
; (carry left as it was, no clc); else carry clear.
GreatViper_WaitBurstEnd:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @waiting
    stz a:Actor::slotState,x
    stz a:SetupObject::stateTimer,x
    inc a:SetupObject::state,x
    rts
@waiting:
    clc
    rts

; Extra state 8: after 24 frames state + 1 and the monster's death (Stub_Combat_KillMonster).
GreatViper_KillAfterBurst:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @done
    inc a:SetupObject::state,x
    jsl Stub_Combat_KillMonster
@done:
    clc
    rts

; Extra state 9: unless bit 7 of a controllerCharMask byte is set or dialogueRequests bit 5 is
; pending, triggers defeatEvent and frees the record (carry set); waits (carry clear) otherwise,
; also for good when defeatEvent is 0.
GreatViper_TriggerDefeatEvent:
    ldx z:<setupCurObject
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    .a16
    bit #$0080
    bne @wait
    lda a:dialogueRequests
    bit #DIALOGUE_REQ_WINDOW
    bne @wait
    lda a:SetupObject::defeatEvent,x
    beq @wait
    jsr SetupObj_TriggerEvent
    sec
    rts
@wait:
    clc
    rts
