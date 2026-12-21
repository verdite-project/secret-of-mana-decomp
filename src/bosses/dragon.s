; bosses/dragon.s
; C2:8AFC-C2:8F20
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Dragon_Init, Dragon_ChooseIdleList, Dragon_ChooseAttack, Dragon_OnDeath, Dragon_Hover
.export Dragon_MoveAccelerating, Dragon_SetXSpeedToTarget, Dragon_SetYSpeedToTarget
.export Dragon_HoverAndMove, Dragon_TestNearX, Dragon_TestNearY, Dragon_TestNear

; Init routine of record 11 (Dragon_Record; Snow / Red / Blue Dragon, types $73 / $75 / $77 =
; spawnParam 0-2): z $60 (also hoverBaseZ, the hover base), hoverBaseZSub and hoverPhase 0, side 0,
; groundOffset $20; allocates DragonLowPart_Update and DragonOverlay_Update (dragon = self).
Dragon_Init:
    .a16
    lda #$0060
    sta a:SetupObject::z,x
    sta a:hoverBaseZ
    stz a:hoverBaseZSub
    stz a:hoverPhase
    stz a:Dragon::side,x
    lda #$0020
    sta a:SetupObject::groundOffset,x
    .i16
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$101
    ldx #.loword(DragonLowPart_Update)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:DragonPart::dragon,x
    ldy #SETUPOBJ_BG_FRAME|SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT|$101
    ldx #.loword(DragonOverlay_Update)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:DragonPart::dragon,x
    rts

; Idle routine: Dragon_IdleChoosers[spawnParam]. Out: A = action list (bank $C2).
Dragon_ChooseIdleList:
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    jmp (.loword(Dragon_IdleChoosers),x)

Dragon_IdleChoosers:
    .addr .loword(Dragon_ChooseIdleSnow)
    .addr .loword(Dragon_ChooseIdleRed)
    .addr .loword(Dragon_ChooseIdleBlue)

; Snow Dragon idle list: targets the nearest character; |dy| >= $50: Dragon_IdleList03; |dx| >= $20: Dragon_IdleList04;
; else the turn list if the side changed (Dragon_TestTurn), else the word at
; Dragon_IdleListsByDirection [targetDir]. X is not reloaded after SetupObj_FindNearestCharacter: when slot 2
; was skipped, targetSlot is stored into and every later field read from character 2's record (also in Dragon_TestTurn).
Dragon_ChooseIdleSnow:
    jsr SetupObj_FindNearestCharacter
    sta a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:SetupObject::mapY,x
    sec
    sbc a:Actor::yPos,y
    bpl @testDyLimit
    eor z:<setupAllOnes
    inc a
@testDyLimit:
    cmp #$0050
    bcc @testDx
    lda #.loword(Dragon_IdleList03)
    rts
@testDx:
    lda a:SetupObject::mapX,x
    sec
    sbc a:Actor::xPos,y
    bpl @testDxLimit
    eor z:<setupAllOnes
    inc a
@testDxLimit:
    cmp #$0020
    bcc @near
    lda #.loword(Dragon_IdleList04)
    rts
@near:
    jsr Dragon_TestTurn
    bcs @done
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Dragon_IdleListsByDirection,x
@done:
    rts

; Red Dragon: as the Snow Dragon's with x and y swapped (Dragon_IdleList03, then Dragon_IdleList05); the same
; stale X for the targetSlot store and the two distance tests, reloaded before Dragon_TestTurn.
Dragon_ChooseIdleRed:
    jsr SetupObj_FindNearestCharacter
    sta a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:SetupObject::mapX,x
    sec
    sbc a:Actor::xPos,y
    bpl @testDxLimit
    eor z:<setupAllOnes
    inc a
@testDxLimit:
    cmp #$0050
    bcc @testDy
    lda #.loword(Dragon_IdleList03)
    rts
@testDy:
    lda a:SetupObject::mapY,x
    sec
    sbc a:Actor::yPos,y
    bpl @testDyLimit
    eor z:<setupAllOnes
    inc a
@testDyLimit:
    cmp #$0020
    bcc @near
    lda #.loword(Dragon_IdleList05)
    rts
@near:
    ldx z:<setupCurObject
    jsr Dragon_TestTurn
    bcs @done
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Dragon_IdleListsByDirection,x
@done:
    rts

; Blue Dragon: distance >= 5: Dragon_IdleList03; >= 2: Dragon_IdleList06; else the turn list (Dragon_TestTurn) or the word at
; Dragon_IdleListsByDirection [targetDir]. targetSlot is stored through the X SetupObj_FindNearestCharacter
; leaves (character 2's record when slot 2 was skipped); SetupObj_GetTargetDistance16 then restores X.
Dragon_ChooseIdleBlue:
    jsr SetupObj_FindNearestCharacter
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0005
    bcc @notFar
    lda #.loword(Dragon_IdleList03)
    rts
@notFar:
    cmp #$0002
    bcc @near
    lda #.loword(Dragon_IdleList06)
    rts
@near:
    jsr Dragon_TestTurn
    bcs @done
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Dragon_IdleListsByDirection,x
@done:
    rts

; side = 1 if the target is left of the dragon (or at the same x), else 0. Out: carry set and A = .loword(Dragon_TurnList) when
; side changed; carry clear otherwise.
Dragon_TestTurn:
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:SetupObject::mapX,x
    sec
    sbc a:Actor::xPos,y
    bpl @targetLeft
    lda z:<setupZero
    bra @compareSide
@targetLeft:
    lda #$0001
@compareSide:
    cmp a:Dragon::side,x
    beq @sameSide
    sta a:Dragon::side,x
    lda #.loword(Dragon_TurnList)
    sec
    rts
@sameSide:
    clc
    rts

; Decide routine: Dragon_AttackChoosers[spawnParam]. Out: carry clear and A = attack list, or carry set.
Dragon_ChooseAttack:
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    jmp (.loword(Dragon_AttackChoosers),x)

Dragon_AttackChoosers:
    .addr .loword(Dragon_ChooseAttackSnow)
    .addr .loword(Dragon_ChooseAttackRed)
    .addr .loword(Dragon_ChooseAttackBlue)

; Snow Dragon: nearest target in 8 directions; within 6: direction 1-3 -> the word at
; Dragon_AttackListsDir1To3 [random 0-1], else Dragon_SnowAttackLists [random 0-2]. Farther: carry set (idle).
Dragon_ChooseAttackSnow:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0006
    bcs @tooFar
    lda a:BossObject::targetDir,x
    cmp #$0001
    bcc @otherDir
    cmp #$0004
    bcs @otherDir
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:Dragon_AttackListsDir1To3,x
    clc
    rts
@otherDir:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:Dragon_SnowAttackLists,x
    clc
    rts
@tooFar:
    sec
    rts

; Red Dragon: within 4: direction 1-3 -> with z below $80 the word at Dragon_AttackListsDir1To3
; [random 0-1], else Dragon_AttackList10; other directions Dragon_RedAttackLists [random 0-2]. Farther: carry set.
Dragon_ChooseAttackRed:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcs @tooFar
    lda a:BossObject::targetDir,x
    cmp #$0001
    bcc @otherDir
    cmp #$0004
    bcs @otherDir
    lda a:SetupObject::z,x
    cmp #$0080
    bcs @highUp
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:Dragon_AttackListsDir1To3,x
    clc
    rts
@highUp:
    lda #.loword(Dragon_AttackList10)
    clc
    rts
@otherDir:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:Dragon_RedAttackLists,x
    clc
    rts
@tooFar:
    sec
    rts

; Blue Dragon: as the Red Dragon's with Dragon_BlueAttackLists for the other directions.
Dragon_ChooseAttackBlue:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcs @tooFar
    lda a:BossObject::targetDir,x
    cmp #$0001
    bcc @otherDir
    cmp #$0004
    bcs @otherDir
    lda a:SetupObject::z,x
    cmp #$0080
    bcs @highUp
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:Dragon_AttackListsDir1To3,x
    clc
    rts
@highUp:
    lda #.loword(Dragon_AttackList10)
    clc
    rts
@otherDir:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:Dragon_BlueAttackLists,x
    clc
    rts
@tooFar:
    sec
    rts

; Lone RTS, not referenced.
Dragon_ReturnUnused:
    rts

; Death routine of record 11 (deathRoutine): does nothing.
Dragon_OnDeath:
    rts

; Action-script move routine (op $02) of the dragon, from Dragon_ActionTable entries (Dragon_Action02,
; 03, 10, 16, 18 and others) and Dragon_MoveAccelerating / Dragon_HoverAndMove: hover phase
; (hoverPhase) + 8; z.zSub = base (hoverBaseZ.hoverBaseZSub) + 16 * sin(phase) (8.8).
Dragon_Hover:
    lda a:hoverPhase
    clc
    .a16
    adc #$0008
    sta a:hoverPhase
    jsr Math_Sin
    sta z:<mathOperandA
    lda #$0010
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    ldx z:<setupCurObject
    lda z:<(mathResult-1)               ; word read for its high byte: the product's low byte, as the fraction
    and #$FF00
    clc
    adc a:hoverBaseZSub
    sta a:SetupObject::zSub,x
    lda z:<(mathResult+1)
    adc a:hoverBaseZ
    sta a:SetupObject::z,x
    rts

; Move routine (op $02, Dragon_Action17): accelerates along the direction table at Dragon_AccelByDirection
; (passed in setupCallVector) by targetDir (SetupObj_AccelerateInDirection,
; max speed 2 in maxAxisSpeed), hovers (Dragon_Hover), moves (SetupObj_MoveAndTestMap).
Dragon_MoveAccelerating:
    .a16
    lda #$0002
    sta z:<maxAxisSpeed
    lda #.bankbyte(Dragon_AccelByDirection) << 8
    sta z:<(setupCallVector+1)
    lda #.loword(Dragon_AccelByDirection)
    sta z:<setupCallVector
    jsr SetupObj_AccelerateInDirection
    jsr Dragon_Hover
    jsr SetupObj_MoveAndTestMap
    rts

; Action-script call (op $10): xSpeed = -2 if the dragon is right of its target, else +2.
Dragon_SetXSpeedToTarget:
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:SetupObject::mapX,x
    cmp a:Actor::xPos,y
    bcc @targetRight
    lda #$FFFE
    sta a:SetupObject::xSpeed,x
    rts
@targetRight:
    lda #$0002
    sta a:SetupObject::xSpeed,x
    rts

; Action-script call (op $10): ySpeed = -2 if the dragon is below its target, else +2.
Dragon_SetYSpeedToTarget:
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:SetupObject::mapY,x
    cmp a:Actor::yPos,y
    bcc @targetBelow
    lda #$FFFE
    sta a:SetupObject::ySpeed,x
    rts
@targetBelow:
    lda #$0002
    sta a:SetupObject::ySpeed,x
    rts

; Move routine (op $02): hovers and moves with collision (SetupObj_MoveSubpixelWithCollision).
Dragon_HoverAndMove:
    jsr Dragon_Hover
    jsr SetupObj_MoveSubpixelWithCollision
    rts

; End test (op $04): carry clear while |dx| to targetSlot < $30.
Dragon_TestNearX:
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:SetupObject::mapX,x
    sec
    sbc a:Actor::xPos,y
    bpl @compare
    eor z:<setupAllOnes
    inc a
@compare:
    cmp #$0030
    rts

; End test (op $04): carry clear while |dy| to targetSlot < $30.
Dragon_TestNearY:
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:SetupObject::mapY,x
    sec
    sbc a:Actor::yPos,y
    bpl @compare
    eor z:<setupAllOnes
    inc a
@compare:
    cmp #$0030
    rts

; End test (op $04, Dragon_Action1B): carry set once |dx| or |dy| to targetSlot is $30 or more
; (Dragon_TestNearX, then Dragon_TestNearY).
Dragon_TestNear:
    jsr Dragon_TestNearX
    bcs @done
    jsr Dragon_TestNearY
@done:
    rts

; Handler of the dragon's lower part: DragonLowPart_States[state].
DragonLowPart_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(DragonLowPart_States),x)

DragonLowPart_States:
    .addr .loword(DragonLowPart_Start)
    .addr .loword(DragonLowPart_Follow)

; State 0: slotState 1, sprite script $157, state 1, actionHandler = DragonLowPart_StickToDragon,
; anim 0; runs on into DragonLowPart_Follow.
DragonLowPart_Start:
    ldx z:<setupCurObject
    .a16
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #$0157
    jsr SetupObj_SetAnimation
    inc a:SetupObject::state,x
    lda #.loword(DragonLowPart_StickToDragon)
    sta a:SetupObject::actionHandler,x
    stz a:DragonPart::anim,x

; State 1: registers its weapon hits for the dragon (SetupObj_RegisterHitForParent); until the dragon
; reaches state 6 plays DragonLowPart_Anims[dragon.currentAction] (on change). Carry set at state 6 (free).
DragonLowPart_Follow:
    ldx z:<setupCurObject
    jsr SetupObj_RegisterHitForParent
    ldx z:<setupCurObject
    ldy a:DragonPart::dragon,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0006
    bcs @done
    lda a:BossObject::currentAction,y
    asl a
    tax
    lda f:DragonLowPart_Anims,x
    ldx z:<setupCurObject
    cmp a:DragonPart::anim,x
    beq @keep
    sta a:DragonPart::anim,x
    jsr SetupObj_SetAnimation
@keep:
    clc
@done:
    rts

; Action handler: dragon x + 8, y + $38, z = the dragon's z.
DragonLowPart_StickToDragon:
    ldy a:DragonPart::dragon,x
    lda a:SetupObject::mapX,y
    clc
    .a16
    adc #$0008
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    clc
    adc #$0038
    sta a:SetupObject::mapY,x
    lda a:SetupObject::z,y
    sta a:SetupObject::z,x
    rts

; Handler of the dragon's overlay part: DragonOverlay_States[state].
DragonOverlay_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(DragonOverlay_States),x)

DragonOverlay_States:
    .addr .loword(DragonOverlay_Start)
    .addr .loword(DragonOverlay_Follow)
    .addr .loword(DragonOverlay_Free)

; State 0: slotState 1, script $15A, state 1, actionHandler = DragonOverlay_StickToDragon, anim 0;
; runs on into DragonOverlay_Follow.
DragonOverlay_Start:
    ldx z:<setupCurObject
    .a16
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #$015A
    jsr SetupObj_SetAnimation
    inc a:SetupObject::state,x
    lda #.loword(DragonOverlay_StickToDragon)
    sta a:SetupObject::actionHandler,x
    stz a:DragonPart::anim,x

; State 1: plays DragonOverlay_Anims[dragon.currentAction]; at the dragon's state 6, script $133, state 2.
DragonOverlay_Follow:
    ldx z:<setupCurObject
    ldy a:DragonPart::dragon,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0006
    bcs @dragonDying
    lda a:BossObject::currentAction,y
    asl a
    tax
    lda f:DragonOverlay_Anims,x
    ldx z:<setupCurObject
    cmp a:DragonPart::anim,x
    beq @done
    sta a:DragonPart::anim,x
    jsr SetupObj_SetAnimation
@done:
    clc
    rts
@dragonDying:
    inc a:SetupObject::state,x
    lda #$0133
    jsr SetupObj_SetAnimation
    clc
    rts

; State 2: frees the record.
DragonOverlay_Free:
    sec
    rts

; Action handler: dragon x, y - z / 2 (on the raised body, no z of its own).
DragonOverlay_StickToDragon:
    ldy a:DragonPart::dragon,x
    lda a:SetupObject::mapX,y
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    sta a:SetupObject::mapY,x
    lda a:SetupObject::z,y
    lsr a
    eor z:<setupAllOnes
    inc a
    clc
    adc a:SetupObject::mapY,x
    sta a:SetupObject::mapY,x
    rts

; Sprite script per action number of the dragon (28 words), DragonLowPart_Follow.
DragonLowPart_Anims:
    .word $0157, $0157, $0157, $0157, $0157, $0157, $0157
    .word $0157, $0157, $0157, $0157, $0157, $0157, $0157
    .word $0157, $0157, $0157, $0157, $0157, $0157, $0157
    .word $0157, $0157, $0157, $0158, $0157, $0157, $0157

DragonOverlay_Anims:
    .word $015A, $015A, $015A, $015A, $015A, $015A, $015A
    .word $015A, $015A, $015A, $015A, $015A, $015A, $015A
    .word $015A, $015A, $015A, $015A, $015A, $015B, $015B
    .word $015B, $015A, $015A, $015A, $015A, $015A, $015B
