; object/object_c28817.s
; C2:8817-C2:A000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export LimeSlime_CheckDefeated, LimeSlimeBody_Update, LimeSlimeBlob_Update, LimeSlimeFlash_Update
.export Dragon_Init, Dragon_ChooseIdleList, Dragon_ChooseAttack, Dragon_OnDeath, Dragon_Hover
.export Dragon_MoveAccelerating, Dragon_SetXSpeedToTarget, Dragon_SetYSpeedToTarget
.export Dragon_HoverAndMove, Dragon_TestNearX, Dragon_TestNearY, Dragon_TestNear
.export ManaBeast_UnpackPhase2Graphics, ManaBeast_Update

; State 4: once no effect runs on self, state + 1 and SetupObj_StartDeath.
LimeSlime_CheckDefeated:
    ldx z:<setupCurObject
    lda a:Actor::effectState,x
    .a16
    and #$00FF
    bne @loc_C28827
    inc a:SetupObject::state,x
    jsr SetupObj_StartDeath
@loc_C28827:
    clc
    rts

; Not referenced (not in LimeSlime_States; a copy of ManaBeast_DeathBurst): explosions every 4 frames and
; palette cycling up to frame $30, the monster's death at frame $18, then animation command $8A00.
LimeSlime_DeathBurstUnused:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bne @loc_C2883C
    jsl Stub_Combat_KillMonster
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
@loc_C2883C:
    cmp #$0030
    bcs @loc_C2884E
    and #$0003
    bne @loc_C28849
    jsr SetupObj_SpawnAtRandomWithPalette
@loc_C28849:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@loc_C2884E:
    stz a:SetupObject::shadowSize,x
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    lda #$8A00
    jsr Setup_RunAnimCommand
    clc
    rts

; Not referenced (copy of ManaBeast_TriggerDefeatEvent): triggers defeatEvent and frees the record.
LimeSlime_TriggerDefeatEventUnused:
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    .a16
    bit #$0080
    bne @loc_C28881
    lda a:dialogueRequests
    bit #$0020
    bne @loc_C28881
    ldx z:<setupCurObject
    lda a:SetupObject::defeatEvent,x
    beq @loc_C2887F
    jsr SetupObj_TriggerEvent
@loc_C2887F:
    sec
    rts
@loc_C28881:
    clc
    rts

; Handler of the slime's Mode 7 body: LimeSlimeBody_States[state].
LimeSlimeBody_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(LimeSlimeBody_States),x)

LimeSlimeBody_States:
    .addr .loword(LimeSlimeBody_Start)
    .addr .loword(LimeSlimeBody_Follow)
    .addr .loword(LimeSlimeBody_Free)

; State 0: slotState 1, sprite script $10F, scale = targetScale, Mode 7 centre ($30, $20), M7SEL = $C0.
LimeSlimeBody_Start:
    ldx z:<setupCurObject
    .a16
    lda #$0001
    sta a:Actor::slotState,x
    inc a:SetupObject::state,x
    lda #$010F
    jsr SetupObj_SetAnimation
    stz a:LimeSlimeBody::wobbleAngle,x
    stz a:LimeSlimeBody::rotation,x
    lda a:LimeSlimeBody::targetScale,x
    sta a:LimeSlimeBody::scale,x
    lda #$0030
    sta a:setupMode7Matrix+8
    lda #$0020
    sta a:setupMode7Matrix+10
    lda #$0030
    sta a:setupMode7Matrix+8
    lda #$0020
    sta a:setupMode7Matrix+10
    sep #$20
    .a8
    lda #$C0
    sta f:M7SEL
    rep #$20
    .a16

; State 1: stands 16 above the slime, steps the scale, writes the Mode 7 matrix (scale + wobble, angle
; rotation) to setupMode7Matrix; when the slime reaches state 6 goes to state 2 with script $17B.
LimeSlimeBody_Follow:
    ldx z:<setupCurObject
    ldy a:LimeSlimeBody::slime,x
    lda a:SetupObject::mapX,y
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    sec
    .a16
    sbc #$0010
    sta a:SetupObject::mapY,x
    jsr LimeSlimeBody_StepScale
    ldx z:<setupCurObject
    lda a:LimeSlimeBody::wobbleAngle,x
    jsr Math_Sin
    sta z:<mathOperandA
    ldx z:<setupCurObject
    ldy a:LimeSlimeBody::slime,x
    lda a:LimeSlime::hitFlag,y
    bne @loc_C2890B
    lda a:LimeSlimeBody::wobbleAngle,x
    clc
    adc #$0040
    sta a:LimeSlimeBody::wobbleAngle,x
    lda #$001E
    bra @loc_C28918
@loc_C2890B:
    lda a:LimeSlimeBody::wobbleAngle,x
    clc
    adc #$0100
    sta a:LimeSlimeBody::wobbleAngle,x
    lda #$000F
@loc_C28918:
    sta z:<mathOperandB
    jsr Math_DivideSigned16
    ldx z:<setupCurObject
    lda z:<mathResult
    clc
    adc a:LimeSlimeBody::scale,x
    sta z:<setupScratch
    ldx z:<setupCurObject
    lda a:LimeSlimeBody::rotation,x
    jsr Math_Sin
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda a:LimeSlimeBody::rotation,x
    jsr Math_Cos
    sta z:<(setupScratch+4)
    lda z:<(setupScratch+4)
    sta z:<mathOperandA
    lda z:<setupScratch
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<(setupScratch+6)
    lda z:<(setupScratch+2)
    sta z:<mathOperandA
    lda z:<setupScratch
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<(setupScratch+8)
    lda z:<(setupScratch+2)
    eor z:<setupAllOnes
    inc a
    sta z:<mathOperandA
    lda z:<setupScratch
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<(setupScratch+10)
    lda z:<(setupScratch+6)
    sta a:setupMode7Matrix
    lda z:<(setupScratch+8)
    sta a:setupMode7Matrix+2
    lda z:<(setupScratch+10)
    sta a:setupMode7Matrix+4
    lda z:<(setupScratch+6)
    sta a:setupMode7Matrix+6
    ldx z:<setupCurObject
    ldy a:LimeSlimeBody::slime,x
    lda a:SetupObject::state,y
    cmp #$0006
    bne @loc_C28995
    inc a:SetupObject::state,x
    lda #$017B
    jsr SetupObj_SetAnimation
@loc_C28995:
    clc
    rts

; State 2: frees the record.
LimeSlimeBody_Free:
    sec
    rts

; LimeSlimeBody_ScaleSteppers[spawnParam]: steps scale by 1 toward targetScale.
LimeSlimeBody_StepScale:
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    jmp (.loword(LimeSlimeBody_ScaleSteppers),x)

LimeSlimeBody_ScaleSteppers:
    .addr .loword(LimeSlimeBody_GrowStep)
    .addr .loword(LimeSlimeBody_ShrinkStep)

; Lime Slime: scale + 1 up to targetScale.
LimeSlimeBody_GrowStep:
    ldx z:<setupCurObject
    lda a:LimeSlimeBody::scale,x
    cmp a:LimeSlimeBody::targetScale,x
    bcs @loc_C289B3
    inc a:LimeSlimeBody::scale,x
    rts
@loc_C289B3:
    lda a:LimeSlimeBody::targetScale,x
    sta a:LimeSlimeBody::scale,x
    rts

; Dread Slime: scale - 1 down to targetScale.
LimeSlimeBody_ShrinkStep:
    ldx z:<setupCurObject
    lda a:LimeSlimeBody::scale,x
    cmp a:LimeSlimeBody::targetScale,x
    beq @loc_C289CA
    bcc @loc_C289CA
    dec a:LimeSlimeBody::scale,x
    rts
@loc_C289CA:
    lda a:LimeSlimeBody::targetScale,x
    sta a:LimeSlimeBody::scale,x
    rts

; Handler of a slime blob (LimeSlime_ThrowBlob): LimeSlimeBlob_States[state].
LimeSlimeBlob_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(LimeSlimeBlob_States),x)

LimeSlimeBlob_States:
    .addr .loword(LimeSlimeBlob_Start)
    .addr .loword(LimeSlimeBlob_Launch)
    .addr .loword(LimeSlimeBlob_Fly)
    .addr .loword(LimeSlimeBlob_Land)

; State 0: slotState 1, state 1, sprite script $10C.
LimeSlimeBlob_Start:
    ldx z:<setupCurObject
    .a16
    lda #$0001
    sta a:Actor::slotState,x
    inc a:SetupObject::state,x
    lda #$010C
    jsr SetupObj_SetAnimation

; State 1: when the animation ends: state 2, script $10D, z $10, zSpeed $1E, actionHandler =
; SetupObj_MoveAndTestMap (gravity is on).
LimeSlimeBlob_Launch:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C28A17
    inc a:SetupObject::state,x
    .a16
    lda #$010D
    jsr SetupObj_SetAnimation
    lda #$0010
    sta a:SetupObject::z,x
    lda #$001E
    sta a:SetupObject::zSpeed,x
    sta a:LimeSlimeBlob::lastZSpeed,x
    lda #.loword(SetupObj_MoveAndTestMap)
    sta a:SetupObject::actionHandler,x
@loc_C28A17:
    clc
    rts

; State 2: at the top of the jump (zSpeed turned negative) jumps to the target's x, y; on landing
; (z 0) state 3, script $10E, stops.
LimeSlimeBlob_Fly:
    ldx z:<setupCurObject
    lda a:SetupObject::zSpeed,x
    bpl @loc_C28A34
    lda a:LimeSlimeBlob::lastZSpeed,x
    bmi @loc_C28A34
    ldy a:LimeSlimeBlob::target,x
    lda a:Actor::xPos,y
    sta a:SetupObject::mapX,x
    lda a:Actor::yPos,y
    sta a:SetupObject::mapY,x
@loc_C28A34:
    lda a:SetupObject::zSpeed,x
    sta a:LimeSlimeBlob::lastZSpeed,x
    lda a:SetupObject::z,x
    bne @loc_C28A51
    inc a:SetupObject::state,x
    .a16
    lda #$010E
    jsr SetupObj_SetAnimation
    stz a:SetupObject::z,x
    stz a:SetupObject::actionHandler,x
    stz a:LimeSlimeBlob::lastZSpeed,x
@loc_C28A51:
    clc
    rts

; State 3: until it has hit (SetupObj_TestShotDone, then lastZSpeed = $FFFF); frees self when the
; animation ends.
LimeSlimeBlob_Land:
    ldx z:<setupCurObject
    lda a:LimeSlimeBlob::lastZSpeed,x
    bne @loc_C28A66
    jsr SetupObj_TestShotDone
    bcc @loc_C28A66
    ldx z:<setupCurObject
    lda z:<setupAllOnes
    sta a:LimeSlimeBlob::lastZSpeed,x
@loc_C28A66:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C28A6F
    sec
    rts
@loc_C28A6F:
    clc
    rts

Unused_DirectionVectors:
    .incbin "assets/misc/unused_dir_vectors.bin"

; Handler of the slime's palette cycler: LimeSlimeFlash_States[state].
LimeSlimeFlash_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(LimeSlimeFlash_States),x)

LimeSlimeFlash_States:
    .addr .loword(LimeSlimeFlash_Start)
    .addr .loword(LimeSlimeFlash_Cycle)

; State 0: position ($C0, $C0), state 1, slotState 1, sprite script $173, drawFlags low priority, no rows.
LimeSlimeFlash_Start:
    ldx z:<setupCurObject
    .a16
    lda #$00C0
    sta a:SetupObject::mapX,x
    lda #$00C0
    sta a:SetupObject::mapY,x
    inc a:SetupObject::state,x
    lda #$0001
    sta a:Actor::slotState,x
    lda #$0173
    jsr SetupObj_SetAnimation
    stz a:LimeSlimeFlash::step,x
    lda #$0008
    sta a:SetupObject::drawFlags,x
    stz a:Actor::screenY,x

; State 1: every 2 frames colour row 14 = LimeSlimeFlash_PaletteIds[step], step 0-5 cyclic.
LimeSlimeFlash_Cycle:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0002
    bcc @loc_C28AF4
    lda a:LimeSlimeFlash::step,x
    tax
    lda f:LimeSlimeFlash_PaletteIds,x
    and #$00FF
    .i16
    ldx #$000E
    jsr Setup_SetPaletteRow
    ldx z:<setupCurObject
    stz a:SetupObject::stateTimer,x
    inc a:LimeSlimeFlash::step,x
    lda a:LimeSlimeFlash::step,x
    cmp #$0006
    bcc @loc_C28AF4
    stz a:LimeSlimeFlash::step,x
@loc_C28AF4:
    clc
    rts

LimeSlimeFlash_PaletteIds:
    .byte $7E, $7F, $80, $81, $80, $7F

; Init routine of record 11 (Snow / Red / Blue Dragon, types $73 / $75 / $77 = spawnParam 0-2): z $60
; (also the hover base $035A), hover phase 0, side 0, groundOffset $20; allocates DragonLowPart_Update and
; DragonOverlay_Update (dragon = self).
Dragon_Init:
    .a16
    lda #$0060
    sta a:SetupObject::z,x
    sta a:setupWorkC
    stz a:setupWorkA
    stz a:setupWorkB
    stz a:Dragon::side,x
    lda #$0020
    sta a:SetupObject::groundOffset,x
    .i16
    ldy #$3901
    ldx #.loword(DragonLowPart_Update)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:DragonPart::dragon,x
    ldy #$2909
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

; Snow Dragon idle list: targets the nearest character; |dy| >= $50: list $F032; |dx| >= $20: $F034;
; else the turn list if the side changed (Dragon_TestTurn), else DC:E5B5[targetDir].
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
    bpl @loc_C28B58
    eor z:<setupAllOnes
    inc a
@loc_C28B58:
    cmp #$0050
    bcc @loc_C28B61
    lda #.loword(Dragon_Record+38)
    rts
@loc_C28B61:
    lda a:SetupObject::mapX,x
    sec
    sbc a:Actor::xPos,y
    bpl @loc_C28B6D
    eor z:<setupAllOnes
    inc a
@loc_C28B6D:
    cmp #$0020
    bcc @loc_C28B76
    lda #.loword(Dragon_Record+40)
    rts
@loc_C28B76:
    jsr Dragon_TestTurn
    bcs @loc_C28B84
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1461,x
@loc_C28B84:
    rts

; Red Dragon: as the Snow Dragon's with x and y swapped ($F032, then $F036).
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
    bpl @loc_C28B9E
    eor z:<setupAllOnes
    inc a
@loc_C28B9E:
    cmp #$0050
    bcc @loc_C28BA7
    lda #.loword(Dragon_Record+38)
    rts
@loc_C28BA7:
    lda a:SetupObject::mapY,x
    sec
    sbc a:Actor::yPos,y
    bpl @loc_C28BB3
    eor z:<setupAllOnes
    inc a
@loc_C28BB3:
    cmp #$0020
    bcc @loc_C28BBC
    lda #.loword(Dragon_Record+42)
    rts
@loc_C28BBC:
    ldx z:<setupCurObject
    jsr Dragon_TestTurn
    bcs @loc_C28BCC
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1461,x
@loc_C28BCC:
    rts

; Blue Dragon: distance >= 5: $F032; >= 2: $F038; else turn list or DC:E5B5[targetDir].
Dragon_ChooseIdleBlue:
    jsr SetupObj_FindNearestCharacter
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0005
    bcc @loc_C28BDF
    lda #.loword(Dragon_Record+38)
    rts
@loc_C28BDF:
    cmp #$0002
    bcc @loc_C28BE8
    lda #.loword(Dragon_Record+44)
    rts
@loc_C28BE8:
    jsr Dragon_TestTurn
    bcs @loc_C28BF6
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1461,x
@loc_C28BF6:
    rts

; side = 1 if the target is right of the dragon, else 0. Out: carry set and A = $F030 (turn list) when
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
    bpl @loc_C28C0E
    lda z:<setupZero
    bra @loc_C28C11
@loc_C28C0E:
    lda #$0001
@loc_C28C11:
    cmp a:Dragon::side,x
    beq @loc_C28C1E
    sta a:Dragon::side,x
    lda #.loword(Dragon_Record+36)
    sec
    rts
@loc_C28C1E:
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

; Snow Dragon: nearest target in 8 directions; within 6: direction 1-3 -> DC:E5D7[random 0-1], else
; DC:E5C5[random 0-2]. Farther: carry set (idle).
Dragon_ChooseAttackSnow:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0006
    bcs @loc_C28C67
    lda a:BossObject::targetDir,x
    cmp #$0001
    bcc @loc_C28C59
    cmp #$0004
    bcs @loc_C28C59
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1495,x
    clc
    rts
@loc_C28C59:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1477,x
    clc
    rts
@loc_C28C67:
    sec
    rts

; Red Dragon: within 4: direction 1-3 -> z below $80 DC:E5D7[random 0-1] else $F052; other directions
; DC:E5CB[random 0-2]. Farther: carry set.
Dragon_ChooseAttackRed:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcs @loc_C28CAF
    lda a:BossObject::targetDir,x
    cmp #$0001
    bcc @loc_C28CA1
    cmp #$0004
    bcs @loc_C28CA1
    lda a:SetupObject::z,x
    cmp #$0080
    bcs @loc_C28C9C
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1495,x
    clc
    rts
@loc_C28C9C:
    lda #.loword(Dragon_Record+70)
    clc
    rts
@loc_C28CA1:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1483,x
    clc
    rts
@loc_C28CAF:
    sec
    rts

; Blue Dragon: as the Red Dragon's with DC:E5D1 for the other directions.
Dragon_ChooseAttackBlue:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcs @loc_C28CF7
    lda a:BossObject::targetDir,x
    cmp #$0001
    bcc @loc_C28CE9
    cmp #$0004
    bcs @loc_C28CE9
    lda a:SetupObject::z,x
    cmp #$0080
    bcs @loc_C28CE4
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1495,x
    clc
    rts
@loc_C28CE4:
    lda #.loword(Dragon_Record+70)
    clc
    rts
@loc_C28CE9:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1489,x
    clc
    rts
@loc_C28CF7:
    sec
    rts

; Lone RTS, not referenced.
Dragon_ReturnUnused:
    rts

; Death routine of record 11 (deathRoutine): does nothing.
Dragon_OnDeath:
    rts

; Action-script move routine (op $02) of the dragon: hover phase ($035C) + 8; z = base ($035A.$0358) +
; 16 * sin(phase) (8.8).
Dragon_Hover:
    lda a:setupWorkB
    clc
    .a16
    adc #$0008
    sta a:setupWorkB
    jsr Math_Sin
    sta z:<mathOperandA
    lda #$0010
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    ldx z:<setupCurObject
    lda z:<(setupWorkArea+25)
    and #$FF00
    clc
    adc a:setupWorkA
    sta a:SetupObject::zSub,x
    lda z:<(mathResult+1)
    adc a:setupWorkC
    sta a:SetupObject::z,x
    rts

; Move routine (op $02): accelerates along DC:E5DB[targetDir] (SetupObj_AccelerateInDirection, max speed
; 2), hovers, moves (SetupObj_MoveAndTestMap).
Dragon_MoveAccelerating:
    .a16
    lda #$0002
    sta z:<setupTemp
    lda #$DC00
    sta z:<(setupCallVector+1)
    lda #$E5DB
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
    bcc @loc_C28D5B
    lda #$FFFE
    sta a:SetupObject::xSpeed,x
    rts
@loc_C28D5B:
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
    bcc @loc_C28D7B
    lda #$FFFE
    sta a:SetupObject::ySpeed,x
    rts
@loc_C28D7B:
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
    bpl @loc_C28DA1
    eor z:<setupAllOnes
    inc a
@loc_C28DA1:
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
    bpl @loc_C28DBD
    eor z:<setupAllOnes
    inc a
@loc_C28DBD:
    cmp #$0030
    rts

; End test (op $04): carry set once both |dx| and |dy| are $30 or more.
Dragon_TestNear:
    jsr Dragon_TestNearX
    bcs @loc_C28DC9
    jsr Dragon_TestNearY
@loc_C28DC9:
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

; State 0: slotState 1, sprite script $157, state 1, actionHandler = DragonLowPart_StickToDragon.
DragonLowPart_Start:
    ldx z:<setupCurObject
    .a16
    lda #$0001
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
    bcs @loc_C28E19
    lda a:BossObject::currentAction,y
    asl a
    tax
    lda f:DragonLowPart_Anims,x
    ldx z:<setupCurObject
    cmp a:DragonPart::anim,x
    beq @loc_C28E18
    sta a:DragonPart::anim,x
    jsr SetupObj_SetAnimation
@loc_C28E18:
    clc
@loc_C28E19:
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

; State 0: slotState 1, script $15A, state 1, actionHandler = DragonOverlay_StickToDragon.
DragonOverlay_Start:
    ldx z:<setupCurObject
    .a16
    lda #$0001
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
    bcs @loc_C28E85
    lda a:BossObject::currentAction,y
    asl a
    tax
    lda f:DragonOverlay_Anims,x
    ldx z:<setupCurObject
    cmp a:DragonPart::anim,x
    beq @loc_C28E83
    sta a:DragonPart::anim,x
    jsr SetupObj_SetAnimation
@loc_C28E83:
    clc
    rts
@loc_C28E85:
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

; Set-up script routine of type $7F (`run code:C28F20` in phase 2): unpacks graphics entry $19 to high
; VRAM, or $18 when record 3's params+6 (ManaBeast::phase) is set (Setup_UnpackEntryToVramHigh).
ManaBeast_UnpackPhase2Graphics:
    lda a:.loword(actors+1718)
    bne @secondSet
    .a16
    lda #$0019
    jsr Setup_UnpackEntryToVramHigh
    rts
@secondSet:
    lda #$0018
    jsr Setup_UnpackEntryToVramHigh
    rts

; Handler of the Mana Beast (set-up type $7F): refills MP, M7SEL = $C0, setupBgUploadMode 2, then
; ManaBeast_States[state] (21 states; the flow is in docs/modules/object_4.md).
ManaBeast_Update:
    .a16
    lda #$6363
    sta a:Actor::mp,x
    sep #$20
    .a8
    lda #$C0
    sta f:M7SEL
    rep #$20
    .a16
    lda #$0002
    sta a:setupBgUploadMode
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ManaBeast_States),x)

ManaBeast_States:
    .addr .loword(ManaBeast_Start)
    .addr .loword(ManaBeast_ZoomOutOfView)
    .addr .loword(ManaBeast_WaitTurnAnim)
    .addr .loword(ManaBeast_StartDive)
    .addr .loword(ManaBeast_DiveAtParty)
    .addr .loword(ManaBeast_ShrinkAway)
    .addr .loword(ManaBeast_DescendFromTop)
    .addr .loword(ManaBeast_FlyAcross)
    .addr .loword(ManaBeast_StartFlyIn)
    .addr .loword(ManaBeast_RecoverFromDive)
    .addr .loword(ManaBeast_StartFall)
    .addr .loword(ManaBeast_Hover)
    .addr .loword(ManaBeast_ShrinkToRise)
    .addr .loword(ManaBeast_AscendFromBottom)
    .addr .loword(ManaBeast_ShowRisingForm)
    .addr .loword(ManaBeast_ShowFlyByForm)
    .addr .loword(ManaBeast_FinalZoom)
    .addr .loword(ManaBeast_RestartFlyIn)
    .addr .loword(ManaBeast_CheckDefeated)
    .addr .loword(ManaBeast_DeathBurst)
    .addr .loword(ManaBeast_TriggerDefeatEvent)

; State 0: frame bank $C7, slotState 1, layer byte $0B = 2, M7SEL, matrix; allocates ManaBeastGlow_Update
; and DialogueAnchor_Update; next state 8.
ManaBeast_Start:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0001
    sta a:Actor::slotState,x
    lda #$0008
    sta a:SetupObject::state,x
    lda #$0002
    sta a:Actor::layerFlags,x
    sep #$20
    .a8
    lda #$C0
    sta f:M7SEL
    rep #$20
    .a16
    jsr ManaBeast_UpdateMatrix
    .i16
    ldx #.loword(ManaBeastGlow_Update)
    ldy #$3921
    jsr SetupObj_Allocate
    ldx #.loword(DialogueAnchor_Update)
    ldy #$2A20
    jsr SetupObj_Allocate
    clc
    rts

; State 1: scale + $20 until $800 (flies off), then hidden (slotState 0), scale $200, script $111, state 2.
ManaBeast_ZoomOutOfView:
    ldx z:<setupCurObject
    lda a:ManaBeast::scale,x
    clc
    .a16
    adc #$0020
    sta a:ManaBeast::scale,x
    cmp #$0800
    bcc @loc_C28FE8
    inc a:SetupObject::state,x
    stz a:Actor::slotState,x
    stz a:SetupObject::stateTimer,x
    stz a:SetupObject::actionHandler,x
    lda #$0200
    sta a:ManaBeast::scale,x
    lda #$0111
    jsr SetupObj_SetAnimation
    lda #$000E
    sta a:setupMode7Matrix+8
    lda #$000A
    sta a:setupMode7Matrix+10
@loc_C28FE8:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; Action handler: x, y += speeds (8.8, xSpeedSub/xSpeed, ySpeedSub/ySpeed); ySpeed - 1.0 per frame.
ManaBeast_MoveDecelerating:
    lda a:SetupObject::mapXSub,x
    clc
    adc a:SetupObject::xSpeedSub,x
    sta a:SetupObject::mapXSub,x
    lda a:SetupObject::mapX,x
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapYSub,x
    clc
    adc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    lda a:SetupObject::ySpeedSub,x
    sec
    .a16
    sbc #$0100
    sta a:SetupObject::ySpeedSub,x
    lda a:SetupObject::ySpeed,x
    sbc #$0000
    sta a:SetupObject::ySpeed,x
    rts

; State 2: when the animation ends, script $112, state 3.
ManaBeast_WaitTurnAnim:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C29049
    stz a:SetupObject::stateTimer,x
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    .a16
    lda #$0112
    jsr SetupObj_SetAnimation
    lda #$000C
    sta a:setupMode7Matrix+8
    lda #$0006
    sta a:setupMode7Matrix+10
@loc_C29049:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; State 3: at frame 60 scale $300, script $116, rows 4-7 <- palettes $62-$65, sound $D6, state 4.
ManaBeast_StartDive:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$003C
    bne @loc_C290A7
    stz a:SetupObject::stateTimer,x
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    lda #$0300
    sta a:ManaBeast::scale,x
    lda #$0116
    jsr SetupObj_SetAnimation
    lda #$0018
    sta a:setupMode7Matrix+8
    lda #$0018
    sta a:setupMode7Matrix+10
    lda #$0062
    .i16
    ldx #$0004
    jsr Setup_CopyPaletteRow
    lda #$0063
    ldx #$0005
    jsr Setup_CopyPaletteRow
    lda #$0064
    ldx #$0006
    jsr Setup_CopyPaletteRow
    lda #$0065
    ldx #$0007
    jsr Setup_CopyPaletteRow
    ldx z:<setupCurObject
    lda #$00D6
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
@loc_C290A7:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; State 4: angle + $80, scale - $18; below $10: state 9, attack $72, hits every character.
ManaBeast_DiveAtParty:
    ldx z:<setupCurObject
    lda a:ManaBeast::angle,x
    clc
    .a16
    adc #$0080
    sta a:ManaBeast::angle,x
    lda a:ManaBeast::scale,x
    sec
    sbc #$0018
    sta a:ManaBeast::scale,x
    cmp #$0010
    bcs @loc_C290DF
    lda #$0009
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    stz a:ManaBeast::scale,x
    lda #$0072
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    jsr ManaBeast_HitAllCharacters
@loc_C290DF:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; Marks a hit on all three characters: self's bit (SetupObj_BitMasks[setupCurIndex]) into each
; character's pendingHits, struckMask = 7. M = 8 inside.
ManaBeast_HitAllCharacters:
    sep #$20
    .a8
    ldx z:<setupCurIndex
    lda f:SetupObj_BitMasks,x
    sta z:<setupScratch
    ora a:.loword(actors+Actor::pendingHits)
    sta a:.loword(actors+Actor::pendingHits)
    lda z:<setupScratch
    ora a:.loword(actors+$200+Actor::pendingHits)
    sta a:.loword(actors+$200+Actor::pendingHits)
    lda z:<setupScratch
    ora a:.loword(actors+$400+Actor::pendingHits)
    sta a:.loword(actors+$400+Actor::pendingHits)
    ldx z:<setupCurObject
    lda #$07
    sta a:Actor::struckMask,x
    rep #$20
    .a16
    rts

; State 5: scale - $40 until negative, then script $117, scale $80, mapX 0, state 14, unpacks set $1F to
; RAM, phase 1, attack $71, hits every character.
ManaBeast_ShrinkAway:
    ldx z:<setupCurObject
    lda a:ManaBeast::scale,x
    sec
    .a16
    sbc #$0040
    sta a:ManaBeast::scale,x
    bpl @loc_C29153
    stz a:SetupObject::stateTimer,x
    lda #$0117
    jsr SetupObj_SetAnimation
    lda #$0080
    sta a:ManaBeast::scale,x
    stz a:SetupObject::actionHandler,x
    stz a:SetupObject::mapX,x
    lda #$000E
    sta a:SetupObject::state,x
    lda #$001F
    jsr Setup_UnpackEntryToRam
    lda #$0001
    sta a:ManaBeast::phase,x
    lda #$0071
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    jsr ManaBeast_HitAllCharacters
    ldx z:<setupCurObject
@loc_C29153:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; Action handler: y += ySpeed (8.8), ySpeed - 1.0 per frame.
ManaBeast_MoveYDecelerating:
    lda a:SetupObject::mapYSub,x
    clc
    adc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    lda a:SetupObject::ySpeedSub,x
    sec
    .a16
    sbc #$0100
    sta a:SetupObject::ySpeedSub,x
    lda a:SetupObject::ySpeed,x
    sbc #$0000
    sta a:SetupObject::ySpeed,x
    rts

; State 6: y + 2 a frame until $160, then state 11.
ManaBeast_DescendFromTop:
    ldx z:<setupCurObject
    lda a:SetupObject::mapY,x
    clc
    .a16
    adc #$0002
    sta a:SetupObject::mapY,x
    lda #$0160
    cmp a:SetupObject::mapY,x
    bcs @loc_C2919F
    stz a:SetupObject::stateTimer,x
    lda #$000B
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@loc_C2919F:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; State 7 (fly-by): when x passes $128 once (spin = $FFFF): pendingHits = 1 for the three characters,
; attack $6F; at x < $28 state 17, no action handler, scale $80.
ManaBeast_FlyAcross:
    ldx z:<setupCurObject
    lda a:ManaBeast::spin,x
    bne @loc_C291D4
    lda a:SetupObject::mapX,x
    .a16
    cmp #$0128
    bcs @loc_C291D4
    lda z:<setupAllOnes
    sta a:ManaBeast::spin,x
    sep #$20
    .a8
    lda #$01
    sta a:.loword(actors+Actor::pendingHits)
    lda #$01
    sta a:.loword(actors+$200+Actor::pendingHits)
    lda #$01
    sta a:.loword(actors+$400+Actor::pendingHits)
    rep #$20
    .a16
    lda #$006F
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
@loc_C291D4:
    lda #$0028
    cmp a:SetupObject::mapX,x
    bcc @loc_C291EE
    stz a:SetupObject::stateTimer,x
    lda #$0011
    sta a:SetupObject::state,x
    stz a:SetupObject::actionHandler,x
    lda #$0080
    sta a:ManaBeast::scale,x
@loc_C291EE:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; Fades colour rows 4-7 to palette $66 over $BB steps (four palette tasks).
ManaBeast_FadeBodyToDark:
    .a16
    lda #$00BB
    .i16
    ldx #$0066
    ldy #$0004
    jsr SetupObj_SpawnPaletteTask
    lda #$00BB
    ldx #$0066
    ldy #$0005
    jsr SetupObj_SpawnPaletteTask
    lda #$00BB
    ldx #$0066
    ldy #$0006
    jsr SetupObj_SpawnPaletteTask
    lda #$00BB
    ldx #$0066
    ldy #$0007
    jsr SetupObj_SpawnPaletteTask
    rts

; Action handler: x, y += speeds (8.8), no deceleration.
ManaBeast_Move:
    lda a:SetupObject::mapXSub,x
    clc
    adc a:SetupObject::xSpeedSub,x
    sta a:SetupObject::mapXSub,x
    lda a:SetupObject::mapX,x
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapYSub,x
    clc
    adc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    rts

; State 8: after 60 frames: at ($108, $160), script $114, state 1, ySpeed $8000.$3000 rising
; (ManaBeast_MoveDecelerating), centre, darkens rows 4-7, sound $D6.
ManaBeast_StartFlyIn:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$003C
    bcc @loc_C292A6
    lda #$0108
    sta a:SetupObject::mapX,x
    lda #$0160
    sta a:SetupObject::mapY,x
    stz a:ManaBeast::angle,x
    stz a:ManaBeast::phase,x
    lda #$0114
    jsr SetupObj_SetAnimation
    stz a:ManaBeast::scale,x
    lda #$0001
    sta a:SetupObject::state,x
    lda #$3000
    sta a:SetupObject::xSpeedSub,x
    stz a:SetupObject::xSpeed,x
    lda #$8000
    sta a:SetupObject::ySpeedSub,x
    stz a:SetupObject::ySpeed,x
    lda #.loword(ManaBeast_MoveDecelerating)
    sta a:SetupObject::actionHandler,x
    lda #$0030
    sta a:setupMode7Matrix+8
    lda #$0018
    sta a:setupMode7Matrix+10
    jsr ManaBeast_FadeBodyToDark
    jsr ManaBeast_UpdateMatrix
    lda #$00D6
    jsr Setup_PlaySfx
@loc_C292A6:
    clc
    rts

; State 9: after 12 frames scale $200, script $112, rows 4-7 <- palette $66, state 10.
ManaBeast_RecoverFromDive:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$000C
    bcc @loc_C292F4
    stz a:SetupObject::stateTimer,x
    inc a:SetupObject::state,x
    lda #$0200
    sta a:ManaBeast::scale,x
    lda #$0112
    jsr SetupObj_SetAnimation
    lda #$000C
    sta a:setupMode7Matrix+8
    lda #$0006
    sta a:setupMode7Matrix+10
    lda #$0066
    .i16
    ldx #$0004
    jsr Setup_CopyPaletteRow
    lda #$0066
    ldx #$0005
    jsr Setup_CopyPaletteRow
    lda #$0066
    ldx #$0006
    jsr Setup_CopyPaletteRow
    lda #$0066
    ldx #$0007
    jsr Setup_CopyPaletteRow
@loc_C292F4:
    clc
    rts

; State 10: at frame 60 state 5, shown, scale $800, script $113, falls (ManaBeast_MoveYDecelerating),
; rows 4-7 fade back to palettes $62-$65, sound $D6.
ManaBeast_StartFall:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$003C
    bne @loc_C2937C
    stz a:SetupObject::stateTimer,x
    lda #$0005
    sta a:SetupObject::state,x
    lda #$0001
    sta a:Actor::slotState,x
    stz a:SetupObject::stateTimer,x
    lda #$0800
    sta a:ManaBeast::scale,x
    stz a:ManaBeast::angle,x
    lda #$0113
    jsr SetupObj_SetAnimation
    stz a:SetupObject::xSpeedSub,x
    stz a:SetupObject::xSpeed,x
    lda #$C000
    sta a:SetupObject::ySpeedSub,x
    stz a:SetupObject::ySpeed,x
    lda #.loword(ManaBeast_MoveYDecelerating)
    sta a:SetupObject::actionHandler,x
    lda #$0030
    sta a:setupMode7Matrix+8
    lda #$0020
    sta a:setupMode7Matrix+10
    lda #$005D
    .i16
    ldx #$0062
    ldy #$0004
    jsr SetupObj_SpawnPaletteTask
    lda #$005D
    ldx #$0063
    ldy #$0005
    jsr SetupObj_SpawnPaletteTask
    lda #$005D
    ldx #$0064
    ldy #$0006
    jsr SetupObj_SpawnPaletteTask
    lda #$005D
    ldx #$0065
    ldy #$0007
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    lda #$00D6
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
@loc_C2937C:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; State 11: dead: state 18 and rows 13 / 14 fade to palettes $84 / $85. At thinkDelay casts a spell
; (ManaBeast_ChooseSpell); after $F0 frames state 12.
ManaBeast_Hover:
    ldx z:<setupCurObject
    lda a:Actor::status,x
    bmi @dead
    lda a:SetupObject::frameCounter,x
    cmp a:BossObject::thinkDelay,x
    bcc @loc_C29399
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::frameCounter,x
    jsr ManaBeast_ChooseSpell
@loc_C29399:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$00F0
    bcc @loc_C293A6
    inc a:SetupObject::state,x
@loc_C293A6:
    clc
    rts
@dead:
    lda #$0012
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    .i16
    ldx #$0084
    ldy #$000D
    lda #$0078
    jsr SetupObj_SpawnPaletteTask
    ldx #$0085
    ldy #$000E
    lda #$0078
    jsr SetupObj_SpawnPaletteTask
    clc
    rts

; targetSlot = nearest (8 directions); without COMBAT_FLAG_WALL on self casts Wall on itself (index 0), with it the attack
; branch (ManaBeast_ChooseAttackSpell).
ManaBeast_ChooseSpell:
    jsr SetupObj_TargetNearestDir8
    ldx z:<setupCurObject
    lda a:Actor::combatFlags,x
    .a16
    bit #$0040
    bne ManaBeast_ChooseAttackSpell
    lda #$0000
    bra ManaBeast_CastSpellByIndex

; Not referenced: with buffs set the attack branch, else a random one of indexes 1-4 (Defender, Lunar Boost, Speed Up, Lucid Barrier on itself).
ManaBeast_ChooseSpellByBuffs:
    lda a:Actor::buffs,x
    .a16
    and #$00FF
    bne ManaBeast_ChooseAttackSpell
    lda #$0003
    jsr SetupRng_Range
    inc a
    bra ManaBeast_CastSpellByIndex

; Attack spells, used once self has Wall: when the target character has COMBAT_FLAG_WALL, Dispel Magic (index 5);
; else one time in three Lucent Beam (index 6), otherwise nothing. In: X = self.
ManaBeast_ChooseAttackSpell:
    ; wall branch: target has COMBAT_FLAG_WALL -> spell 5; else 1 in 3 spell 6, otherwise nothing
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:Actor::combatFlags,y
    bit #$0040
    bne @loc_C2940E
    lda #$0002
    jsr SetupRng_Range
    beq @loc_C29409
    rts
@loc_C29409:
    lda #$0006
    bra ManaBeast_CastSpellByIndex
@loc_C2940E:
    lda #$0005

; Jumps to ManaBeast_SpellRoutines[A]: the spell word for index A, then ManaBeast_CastSpell.
ManaBeast_CastSpellByIndex:
    ; A = index into ManaBeast_SpellRoutines
    asl a
    tax
    jmp (.loword(ManaBeast_SpellRoutines),x)

; Each entry loads a spell word (SetupObj_SetSpellTargets) and casts it (ManaBeast_CastSpell).
ManaBeast_SpellRoutines:
    .addr .loword(ManaBeast_CastWallOnSelf)
    .addr .loword(ManaBeast_CastDefenderOnSelf)
    .addr .loword(ManaBeast_CastLunarBoostOnSelf)
    .addr .loword(ManaBeast_CastSpeedUpOnSelf)
    .addr .loword(ManaBeast_CastLucidBarrierOnSelf)
    .addr .loword(ManaBeast_CastDispelMagic)
    .addr .loword(ManaBeast_CastLucentBeam)

; Spell word $0222: spell $22 (WALL in assets/tables/spells.tsv) on itself (high byte 2 = set-up objects, bit 0 clear = self).
ManaBeast_CastWallOnSelf:
    .a16
    lda #$0222
    bra ManaBeast_CastSpell

; Spell word $0205: spell $05 (DEFENDER) on itself.
ManaBeast_CastDefenderOnSelf:
    .a16
    lda #$0205
    bra ManaBeast_CastSpell

; Spell word $021C: spell $1C (LUNAR BOOST) on itself.
ManaBeast_CastLunarBoostOnSelf:
    .a16
    lda #$021C
    bra ManaBeast_CastSpell

; Spell word $0204: spell $04 (SPEED UP) on itself.
ManaBeast_CastSpeedUpOnSelf:
    .a16
    lda #$0204
    bra ManaBeast_CastSpell

; Spell word $0229: spell $29 (LUCID BARRIER) on itself.
ManaBeast_CastLucidBarrierOnSelf:
    .a16
    lda #$0229
    bra ManaBeast_CastSpell

; Spell word $0026: spell $26 (DISPEL MAGIC) on the target character.
ManaBeast_CastDispelMagic:
    .a16
    lda #$0026
    bra ManaBeast_CastSpell

; Spell word $0028: spell $28 (LUCENT BEAM) on the target character; runs on into ManaBeast_CastSpell.
ManaBeast_CastLucentBeam:
    .a16
    lda #$0028

; Prepares spell word A for self (SetupObj_SetSpellTargets) and starts it (Stub_Spell_BeginCast; when that returns 0,
; effectState = 0 and Stub_Spell_CastFar).
ManaBeast_CastSpell:
    ; prepare the spell word in A; if Spell_BeginCastFar returns 0, effectState 0 and Stub_Spell_CastFar
    ldx z:<setupCurObject
    jsr SetupObj_SetSpellTargets
    jsl Stub_Spell_BeginCast
    .a16
    and #$00FF
    bne @loc_C29462
    ldx z:<setupCurObject
    stz a:Actor::effectState,x
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@loc_C29462:
    rts

; State 12: scale - 8 until negative, then script $117, scale $80, mapX 0, state 15, set $20 to RAM, phase 0.
ManaBeast_ShrinkToRise:
    ldx z:<setupCurObject
    lda a:ManaBeast::scale,x
    sec
    .a16
    sbc #$0008
    sta a:ManaBeast::scale,x
    bpl @loc_C29494
    stz a:SetupObject::stateTimer,x
    lda #$0080
    sta a:ManaBeast::scale,x
    stz a:SetupObject::mapX,x
    lda #$0117
    jsr SetupObj_SetAnimation
    lda #$000F
    sta a:SetupObject::state,x
    lda #$0020
    jsr Setup_UnpackEntryToRam
    stz a:ManaBeast::phase,x
    ldx z:<setupCurObject
@loc_C29494:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; State 13: y - 2 a frame until $160, then state 11.
ManaBeast_AscendFromBottom:
    ldx z:<setupCurObject
    lda a:SetupObject::mapY,x
    sec
    .a16
    sbc #$0002
    sta a:SetupObject::mapY,x
    lda #$0160
    cmp a:SetupObject::mapY,x
    bcc @loc_C294B9
    stz a:SetupObject::stateTimer,x
    lda #$000B
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@loc_C294B9:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; State 14: unpacks set $1F when setupPhase2Flag is set; after 9 frames script $110, layer 2, phase 1,
; then 7 in 16 state 6 at ($128, $70) (from the top), else state 13 at ($128, $250) (from the bottom).
; Before that queues one $800 block of the map per frame (ManaBeast_QueueMapUpload).
ManaBeast_ShowRisingForm:
    lda a:setupPhase2Flag
    beq @loc_C294CC
    .a16
    lda #$001F
    jsr Setup_UnpackEntryToRam
    stz a:setupPhase2Flag
@loc_C294CC:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    cmp #$0009
    bcc @loc_C29534
    stz a:SetupObject::stateTimer,x
    lda #$0080
    sta a:ManaBeast::scale,x
    lda #$0110
    jsr SetupObj_SetAnimation
    lda #$0002
    sta a:Actor::layerFlags,x
    lda #$0001
    sta a:ManaBeast::phase,x
    lda #$0040
    sta a:setupMode7Matrix+8
    lda #$0040
    sta a:setupMode7Matrix+10
    lda #$0010
    jsr SetupRng_Range
    cmp #$0007
    bcs @loc_C2951E
    ldx z:<setupCurObject
    lda #$0006
    sta a:SetupObject::state,x
    lda #$0128
    sta a:SetupObject::mapX,x
    lda #$0070
    sta a:SetupObject::mapY,x
    bra @loc_C29537
@loc_C2951E:
    ldx z:<setupCurObject
    lda #$000D
    sta a:SetupObject::state,x
    lda #$0128
    sta a:SetupObject::mapX,x
    lda #$0250
    sta a:SetupObject::mapY,x
    bra @loc_C29537
@loc_C29534:
    jsr ManaBeast_QueueMapUpload
@loc_C29537:
    clc
    rts

; State 15: unpacks set $20 when setupPhase2Flag is set; after 9 frames moves (ManaBeast_Move) from
; x $228 with xSpeed -8, script $115, state 7, sound $D6; before that queues map blocks.
ManaBeast_ShowFlyByForm:
    lda a:setupPhase2Flag
    beq @loc_C29547
    .a16
    lda #$0020
    jsr Setup_UnpackEntryToRam
    stz a:setupPhase2Flag
@loc_C29547:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    cmp #$0009
    bcc @loc_C2959B
    stz a:SetupObject::stateTimer,x
    lda #.loword(ManaBeast_Move)
    sta a:SetupObject::actionHandler,x
    lda #$0080
    sta a:ManaBeast::scale,x
    lda #$0115
    jsr SetupObj_SetAnimation
    stz a:ManaBeast::phase,x
    stz a:ManaBeast::spin,x
    lda #$0007
    sta a:SetupObject::state,x
    lda #$0228
    sta a:SetupObject::mapX,x
    lda #$FFF8
    sta a:SetupObject::xSpeed,x
    stz a:SetupObject::xSpeedSub,x
    stz a:SetupObject::ySpeed,x
    stz a:SetupObject::ySpeedSub,x
    lda #$0038
    sta a:setupMode7Matrix+8
    lda #$0020
    sta a:setupMode7Matrix+10
    lda #$00D6
    jsr Setup_PlaySfx
    bra @loc_C2959E
@loc_C2959B:
    jsr ManaBeast_QueueMapUpload
@loc_C2959E:
    clc
    rts

; setupMapUploadPending = 1, source = $4000 + (stateTimer - 1) * $800, destination (stateTimer - 1) * $800.
ManaBeast_QueueMapUpload:
    .a16
    lda #$0001
    sta a:setupMapUploadPending
    lda a:SetupObject::stateTimer,x
    dec a
    xba
    asl a
    asl a
    asl a
    sta z:<setupScratch
    clc
    adc #$4000
    sta a:setupMapUploadSource
    lda z:<setupScratch
    sta a:setupMapUploadDest
    rts

; State 16 (final zoom): spinStep + 3 (max $20) into spin; first half shrinks x scale and grows the y
; scale until $1000 (phase = $FFFF), second half grows the x scale until $1000; then triggers
; defeatEvent and frees (carry set). Matrix by ManaBeast_UpdateMatrixXY.
ManaBeast_FinalZoom:
    ldx z:<setupCurObject
    .a16
    lda #$0003
    clc
    adc a:ManaBeast::spinStep,x
    cmp #$0020
    bcc @loc_C295CE
    lda #$0020
@loc_C295CE:
    sta a:ManaBeast::spinStep,x
    lda a:ManaBeast::spin,x
    clc
    adc a:ManaBeast::spinStep,x
    sta a:ManaBeast::spin,x
    lda a:ManaBeast::phase,x
    bne @loc_C2961D
    lda #$0001
    sta a:ManaBeast::scaleXStep,x
    lda a:ManaBeast::scale,x
    sec
    sbc a:ManaBeast::scaleXStep,x
    bpl @loc_C295F1
    lda z:<setupZero
@loc_C295F1:
    sta a:ManaBeast::scale,x
    lda #$0003
    clc
    adc a:ManaBeast::scaleYStep,x
    sta a:ManaBeast::scaleYStep,x
    lda a:ManaBeast::angle,x
    clc
    adc a:ManaBeast::scaleYStep,x
    cmp #$1000
    sta a:ManaBeast::angle,x
    bcc @loc_C29646
    lda z:<setupAllOnes
    sta a:ManaBeast::phase,x
    stz a:ManaBeast::scaleXStep,x
    lda #$8000
    sta a:ManaBeast::angle,x
    bra @loc_C29646
@loc_C2961D:
    lda #$0003
    clc
    adc a:ManaBeast::scaleXStep,x
    sta a:ManaBeast::scaleXStep,x
    clc
    adc a:ManaBeast::scale,x
    cmp #$1000
    bcc @loc_C29643
    lda #$8000
    sta a:ManaBeast::scale,x
    lda a:SetupObject::defeatEvent,x
    jsr SetupObj_TriggerEvent
    ldx z:<setupCurObject
    jsr ManaBeast_UpdateMatrixXY
    sec
    rts
@loc_C29643:
    sta a:ManaBeast::scale,x
@loc_C29646:
    jsr ManaBeast_UpdateMatrixXY
    clc
    rts

; State 17: after 12 frames back to state 1 like ManaBeast_StartFlyIn.
ManaBeast_RestartFlyIn:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$000C
    bcc @loc_C296A3
    lda #$0001
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    stz a:ManaBeast::scale,x
    lda #$0114
    jsr SetupObj_SetAnimation
    lda #$0108
    sta a:SetupObject::mapX,x
    lda #$0160
    sta a:SetupObject::mapY,x
    lda #$3000
    sta a:SetupObject::xSpeedSub,x
    stz a:SetupObject::xSpeed,x
    lda #$8000
    sta a:SetupObject::ySpeedSub,x
    stz a:SetupObject::ySpeed,x
    lda #.loword(ManaBeast_MoveDecelerating)
    sta a:SetupObject::actionHandler,x
    jsr ManaBeast_FadeBodyToDark
    lda #$0030
    sta a:setupMode7Matrix+8
    lda #$0018
    sta a:setupMode7Matrix+10
    jsr ManaBeast_UpdateMatrix
    lda #$00D6
    jsr Setup_PlaySfx
@loc_C296A3:
    clc
    rts

; State 18: once no effect runs: state 19, ManaBeast_StartDeath, music volume $F0.
ManaBeast_CheckDefeated:
    ldx z:<setupCurObject
    lda a:Actor::effectState,x
    .a16
    and #$00FF
    bne @loc_C296BB
    inc a:SetupObject::state,x
    jsr ManaBeast_StartDeath
    lda #$00F0
    jsr Setup_SetMusicVolume
@loc_C296BB:
    clc
    rts

; effectState = EFFECT_CASTING, stateTimer 0, colour rows of paletteRows <- palette $87, set $27 to
; RAM, animation command $8B00, SetupObj_DoNothing.
ManaBeast_StartDeath:
    sep #$20
    .a8
    lda #$20
    sta a:Actor::effectState,x
    rep #$20
    .a16
    stz a:SetupObject::stateTimer,x
    .i16
    ldy #$0000
@loc_C296CC:
    lda a:SetupObject::paletteRows,x
    and #$00FF
    beq @loc_C296E6
    phx
    phy
    tax
    lda #$0087
    jsr Setup_SetPaletteRow
    ply
    plx
    inx
    iny
    cpy #$0004
    bcc @loc_C296CC
@loc_C296E6:
    lda #$0027
    jsr Setup_UnpackEntryToRam
    lda #$8B00
    jsr Setup_RunAnimCommand
    jsr SetupObj_DoNothing
    ldx z:<setupCurObject
    rts

; State 19: monster death at frame $18, explosions every 4 frames and palette cycling to frame $34; then
; state 16, scales reset, rows 4-7 fade to palette $86 over $1E0 steps, animation command $8A00.
ManaBeast_DeathBurst:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bne @loc_C2970D
    ldx z:<setupCurObject
    jsl Stub_Combat_KillMonster
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
@loc_C2970D:
    cmp #$0034
    bcs @loc_C2971F
    and #$0003
    bne @loc_C2971A
    jsr SetupObj_SpawnAtRandomWithPalette
@loc_C2971A:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@loc_C2971F:
    stz a:SetupObject::shadowSize,x
    lda #$0010
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    lda #$0080
    sta a:ManaBeast::scale,x
    sta a:ManaBeast::angle,x
    stz a:ManaBeast::spin,x
    stz a:ManaBeast::phase,x
    stz a:ManaBeast::scaleXStep,x
    stz a:ManaBeast::scaleYStep,x
    stz a:ManaBeast::spinStep,x
    .i16
    ldx #$0086
    ldy #$0004
    lda #$01E0
    jsr SetupObj_SpawnPaletteTask
    ldx #$0086
    ldy #$0005
    lda #$01E0
    jsr SetupObj_SpawnPaletteTask
    ldx #$0086
    ldy #$0006
    lda #$01E0
    jsr SetupObj_SpawnPaletteTask
    ldx #$0086
    ldy #$0007
    lda #$01E0
    jsr SetupObj_SpawnPaletteTask
    lda #$8A00
    jsr Setup_RunAnimCommand
    clc
    rts

; State 20: as GreatViper_TriggerDefeatEvent but frees the record even without an event.
ManaBeast_TriggerDefeatEvent:
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    .a16
    bit #$0080
    bne @loc_C2979D
    lda a:dialogueRequests
    bit #$0020
    bne @loc_C2979D
    ldx z:<setupCurObject
    lda a:SetupObject::defeatEvent,x
    beq @loc_C2979B
    jsr SetupObj_TriggerEvent
@loc_C2979B:
    sec
    rts
@loc_C2979D:
    clc
    rts

; Writes the Mode 7 matrix for scale and angle: A = scale * cos, B = scale * sin, C = -scale * sin,
; D = A (setupMode7Matrix, 8.8 products). In: X = self.
ManaBeast_UpdateMatrix:
    ldx z:<setupCurObject
    lda a:ManaBeast::scale,x
    sta z:<setupScratch
    lda a:ManaBeast::angle,x
    jsr Math_Sin
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda a:ManaBeast::angle,x
    jsr Math_Cos
    sta z:<(setupScratch+4)
    lda z:<(setupScratch+4)
    sta z:<mathOperandA
    lda z:<setupScratch
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<(setupScratch+6)
    lda z:<(setupScratch+2)
    sta z:<mathOperandA
    lda z:<setupScratch
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<(setupScratch+8)
    lda z:<(setupScratch+2)
    eor z:<setupAllOnes
    inc a
    sta z:<mathOperandA
    lda z:<setupScratch
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<(setupScratch+10)
    lda z:<(setupScratch+6)
    sta a:setupMode7Matrix
    lda z:<(setupScratch+8)
    sta a:setupMode7Matrix+2
    lda z:<(setupScratch+10)
    sta a:setupMode7Matrix+4
    lda z:<(setupScratch+6)
    sta a:setupMode7Matrix+6
    rts

; Mode 7 matrix with x scale, y scale and rotation spin: A = sx cos, B = sx sin, C = -sy sin, D = sy cos.
ManaBeast_UpdateMatrixXY:
    ldx z:<setupCurObject
    lda a:ManaBeast::scale,x
    sta z:<setupScratch
    lda a:ManaBeast::angle,x
    sta z:<(setupScratch+2)
    lda a:ManaBeast::spin,x
    jsr Math_Sin
    sta z:<(setupScratch+4)
    ldx z:<setupCurObject
    lda a:ManaBeast::spin,x
    jsr Math_Cos
    sta z:<(setupScratch+6)
    sta z:<mathOperandA
    lda z:<setupScratch
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<(setupScratch+8)
    lda z:<(setupScratch+4)
    sta z:<mathOperandA
    lda z:<setupScratch
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<(setupScratch+10)
    lda z:<(setupScratch+4)
    eor z:<setupAllOnes
    inc a
    sta z:<mathOperandA
    lda z:<(setupScratch+2)
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<(setupScratch+12)
    lda z:<(setupScratch+6)
    sta z:<mathOperandA
    lda z:<(setupScratch+2)
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<(setupScratch+14)
    lda z:<(setupScratch+8)
    sta a:setupMode7Matrix
    lda z:<(setupScratch+10)
    sta a:setupMode7Matrix+2
    lda z:<(setupScratch+12)
    sta a:setupMode7Matrix+4
    lda z:<(setupScratch+14)
    sta a:setupMode7Matrix+6
    rts

; Handler of the Mana Beast's glow sprite: ManaBeastGlow_States[state].
ManaBeastGlow_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ManaBeastGlow_States),x)

ManaBeastGlow_States:
    .addr .loword(ManaBeastGlow_Start)
    .addr .loword(ManaBeastGlow_Cycle)

; State 0: at ($128, $190), state 1, slotState 1, script $172, paletteRows 0; runs on into the cycle.
ManaBeastGlow_Start:
    ldx z:<setupCurObject
    .a16
    lda #$0128
    sta a:SetupObject::mapX,x
    lda #$0190
    sta a:SetupObject::mapY,x
    inc a:SetupObject::state,x
    lda #$0001
    sta a:Actor::slotState,x
    lda #$0172
    jsr SetupObj_SetAnimation
    stz a:SetupObject::params,x
    stz a:Actor::screenY,x

; State 1: rotates the glow colours each frame.
ManaBeastGlow_Cycle:
    jsr ManaBeastGlow_RotateColors
    clc
    rts

; Rotates sprite colours 12-15 of sprite rows 5 and 6 one place (spritePaletteShadow).
ManaBeastGlow_RotateColors:
    lda a:spritePaletteShadow+190
    sta z:<setupScratch
    lda a:spritePaletteShadow+188
    sta a:spritePaletteShadow+190
    lda a:spritePaletteShadow+186
    sta a:spritePaletteShadow+188
    lda a:spritePaletteShadow+184
    sta a:spritePaletteShadow+186
    lda z:<setupScratch
    sta a:spritePaletteShadow+184
    lda a:spritePaletteShadow+222
    sta z:<setupScratch
    lda a:spritePaletteShadow+220
    sta a:spritePaletteShadow+222
    lda a:spritePaletteShadow+218
    sta a:spritePaletteShadow+220
    lda a:spritePaletteShadow+216
    sta a:spritePaletteShadow+218
    lda z:<setupScratch
    sta a:spritePaletteShadow+216
    rts

; slotState 1, mapXSub / mapYSub / zSub / z 0, layer byte $0B = 1.
Projectile_InitRecord:
    .a16
    lda #$0001
    sta a:Actor::slotState,x
    stz a:SetupObject::mapXSub,x
    stz a:SetupObject::mapYSub,x
    stz a:SetupObject::zSub,x
    stz a:SetupObject::z,x
    sep #$20
    .a8
    lda #$01
    sta a:Actor::layerFlags,x
    rep #$20
    .a16
    rts

; Unless the target's status has any of $C568 or an effect runs on it, reaction $19 on the target.
Projectile_StartTargetReaction:
    ldy a:Projectile::target,x
    lda a:Actor::status,y
    .a16
    and #$C568
    bne @loc_C2990F
    sep #$20
    .a8
    lda a:Actor::effectState,y
    bne @loc_C2990D
    lda #$19
    sta a:Actor::reaction,y
@loc_C2990D:
    rep #$20
    .a16
@loc_C2990F:
    rts

; Unless the target's status has any of $C568: status bit 0 (part of STATUS_FLINCH) set and
; flinchTimer $20: the target is held while the projectile shows.
Projectile_HoldTarget:
    ldy a:Projectile::target,x
    lda a:Actor::status,y
    .a16
    and #$C568
    bne @loc_C2992C
    sep #$20
    .a8
    lda #$01
    ora a:Actor::status,y
    sta a:Actor::status,y
    lda #$20
    sta a:Actor::flinchTimer,y
    rep #$20
    .a16
@loc_C2992C:
    rts

; Clears status bit 0 of the target (Projectile_HoldTarget).
Projectile_ReleaseTarget:
    ldy a:Projectile::target,x
    sep #$20
    .a8
    lda #$FE
    and a:Actor::status,y
    sta a:Actor::status,y
    rep #$20
    .a16
    rts

; Action handler: stands on the target's xPos / yPos.
Projectile_StickToTarget:
    ldy a:Projectile::target,x
    lda a:Actor::xPos,y
    sta a:SetupObject::mapX,x
    lda a:Actor::yPos,y
    sta a:SetupObject::mapY,x
    rts

; Handler of kinds 0-2, 4-9, 16-20, 25, 26 (an effect shown on the target): frees self when the parent
; is dead, else ProjectileEffect_States[state].
ProjectileEffect_Update:
    ldy a:Projectile::parent,x
    lda a:Actor::status,y
    bmi Projectile_FreeOrphan
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ProjectileEffect_States),x)

; Handler of kinds 10-15: a shot that flies at the target (ProjectileShot_States).
ProjectileShot_Update:
    ldy a:Projectile::parent,x
    lda a:Actor::status,y
    bmi Projectile_FreeOrphan
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ProjectileShot_States),x)

; Handler of kind 27: an effect on the target with a rotating colour row.
ProjectileColorCycle_Update:
    ldy a:Projectile::parent,x
    lda a:Actor::status,y
    bmi Projectile_FreeOrphan
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ProjectileColorCycle_States),x)

; Handler of kinds 21-24: an effect on one or all three characters at once.
ProjectileAllEffect_Update:
    ldy a:Projectile::parent,x
    lda a:Actor::status,y
    bmi Projectile_FreeOrphan
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ProjectileAllEffect_States),x)

; Handler of kind 3: an effect on the target with a flashing colour row.
ProjectileFlash_Update:
    ldy a:Projectile::parent,x
    lda a:Actor::status,y
    bmi Projectile_FreeOrphan
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ProjectileFlash_States),x)

; Handler of kind 28 (Doom's Wall): holds the target and pulls it beside the parent.
ProjectilePull_Update:
    ldy a:Projectile::parent,x
    lda a:Actor::status,y
    bmi Projectile_FreeOrphan
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ProjectilePull_States),x)

; Handler of kind 29: an effect on the target (start like Projectile_Start with SETUPOBJ_CELL_TILES cleared). Was ProjectileTouch (review-c: behaviour name).
ProjectileNoCellTiles_Update:
    ldy a:Projectile::parent,x
    lda a:Actor::status,y
    bmi Projectile_FreeOrphan
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ProjectileNoCellTiles_States),x)

; Handler of kind 30 (Doom's Wall): an object that drops onto the target.
ProjectileDrop_Update:
    ldy a:Projectile::parent,x
    lda a:Actor::status,y
    bmi Projectile_FreeOrphan
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ProjectileDrop_States),x)

; The parent is dead: carry set (free).
Projectile_FreeOrphan:
    sec
    rts

ProjectileEffect_States:
    .addr .loword(Projectile_Start)
    .addr .loword(Projectile_WaitStartAnim)
    .addr .loword(Projectile_HoldUntilAnimEnd)

ProjectileShot_States:
    .addr .loword(Projectile_Start)
    .addr .loword(ProjectileShot_WaitStartAnim)
    .addr .loword(ProjectileShot_Fly)

ProjectileColorCycle_States:
    .addr .loword(Projectile_Start)
    .addr .loword(ProjectileColorCycle_Begin)
    .addr .loword(ProjectileColorCycle_Hold)

ProjectileAllEffect_States:
    .addr .loword(Projectile_Start)
    .addr .loword(ProjectileAllEffect_Begin)
    .addr .loword(ProjectileAllEffect_Hold)

ProjectileFlash_States:
    .addr .loword(Projectile_Start)
    .addr .loword(Projectile_WaitStartAnim)
    .addr .loword(Projectile_HoldAndFlash)

ProjectilePull_States:
    .addr .loword(ProjectilePull_Start)
    .addr .loword(ProjectilePull_Begin)
    .addr .loword(ProjectilePull_Pull)
    .addr .loword(ProjectilePull_WaitEnd)

ProjectileNoCellTiles_States:
    .addr .loword(ProjectileNoCellTiles_Start)
    .addr .loword(ProjectileNoCellTiles_Begin)
    .addr .loword(ProjectileNoCellTiles_Hold)

ProjectileDrop_States:
    .addr .loword(ProjectileDrop_Start)
    .addr .loword(ProjectileDrop_Fall)
    .addr .loword(ProjectileDrop_WaitEnd)

; State 0: C0:0027 with A = kind, sprite script DC:E6FF[kind], start sound, state 1, first paletteRows word =
; $07FF, Projectile_InitRecord.
Projectile_Start:
    ldx z:<setupCurObject
    lda a:Projectile::kind,x
    jsl Stub_BattleMsg_QueueAttackName
    ldx z:<setupCurObject
    lda a:Projectile::kind,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1791,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    jsr Projectile_PlayStartSound
    inc a:SetupObject::state,x
    .a16
    lda #$07FF
    sta a:Actor::screenY,x
    jsr Projectile_InitRecord
    clc
    rts

; Plays sound DC:E77B[kind] (X = $0F) if it is not 0.
Projectile_PlayStartSound:
    lda a:Projectile::kind,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1915,x
    beq @loc_C29A3C
    .i16
    ldx #$000F
    jsr Setup_PlaySfx
@loc_C29A3C:
    ldx z:<setupCurObject
    rts

; State 1: when the start animation ends: state 2, actionHandler = Projectile_StickToTarget, first target.
Projectile_WaitStartAnim:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C29A52
    inc a:SetupObject::state,x
    .a16
    lda #.loword(Projectile_StickToTarget)
    sta a:SetupObject::actionHandler,x
    jsr Projectile_StartOnTarget
@loc_C29A52:
    clc
    rts

; State 2: holds the target; when the animation ends registers the hit and goes on to the next target.
Projectile_HoldUntilAnimEnd:
    ldx z:<setupCurObject
    jsr Projectile_HoldTarget
    lda a:SetupObject::animDelay,x
    bne @loc_C29A65
    jsr Projectile_RegisterHit
    jsr Projectile_NextTarget
    rts
@loc_C29A65:
    clc
    rts

; targetSlot + 1, stateTimer 0, Projectile_InitRecord, Projectile_ShowOnTarget.
Projectile_StartOnTarget:
    inc a:Projectile::targetSlot,x
    stz a:SetupObject::stateTimer,x
    jsr Projectile_InitRecord
    jsr Projectile_ShowOnTarget
    rts

; With targetSlot bit 2 (all characters) below 7: target = record of slot targetSlot & 3, targetSlot + 1,
; skipping characters that are inactive or dead; shows the effect there (carry clear). Else carry set (free).
Projectile_NextTarget:
    ldx z:<setupCurObject
    lda a:Projectile::targetSlot,x
    .a16
    bit #$0004
    beq @loc_C29AAD
    cmp #$0007
    bcs @loc_C29AAD
    and #$0003
    xba
    asl a
    clc
    adc #$E000
    sta a:Projectile::target,x
    inc a:Projectile::targetSlot,x
    tax
    lda a:Actor::slotState,x
    cmp #$0001
    bne Projectile_NextTarget
    lda a:Actor::status,x
    bmi Projectile_NextTarget
    ldx z:<setupCurObject
    stz a:SetupObject::stateTimer,x
    jsr Projectile_InitRecord
    jsr Projectile_ShowOnTarget
    clc
    rts
@loc_C29AAD:
    sec
    rts

; Sprite script DC:E73D[kind], hit sound, stands on the target, flashColor = paletteId, reaction $19.
Projectile_ShowOnTarget:
    ldx z:<setupCurObject
    lda a:Projectile::kind,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1853,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    jsr Projectile_PlayHitSound
    jsr Projectile_StickToTarget
    lda a:Projectile::paletteId,x
    sta a:Projectile::flashColor,x
    jsr Projectile_StartTargetReaction
    ldx z:<setupCurObject
    rts

; Plays sound DC:E7B9[kind] (X = $0F) if it is not 0.
Projectile_PlayHitSound:
    lda a:Projectile::kind,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1977,x
    beq @loc_C29AE2
    .i16
    ldx #$000F
    jsr Setup_PlaySfx
@loc_C29AE2:
    ldx z:<setupCurObject
    rts

; Shot state 1: when the start animation ends: state 2, layer byte 0, aims (ProjectileShot_Aim).
ProjectileShot_WaitStartAnim:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C29AF5
    inc a:SetupObject::state,x
    stz a:Actor::layerFlags,x
    jsr ProjectileShot_Aim
@loc_C29AF5:
    clc
    rts

; Direction 0-15 = angle to the target / 16: sprite script, flip bits and speeds (x sub, x, y sub, y)
; from the ProjectileShot_Dir* tables; actionHandler = Projectile_Move; hit sound.
ProjectileShot_Aim:
    lda a:Projectile::targetSlot,x
    jsr SetupObj_GetAngleToTarget
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:<setupScratch
    asl a
    tax
    lda f:ProjectileShot_DirAnims,x
    sta z:<(setupScratch+2)
    lda f:ProjectileShot_DirFlips,x
    sta z:<(setupScratch+4)
    txa
    asl a
    asl a
    tax
    lda f:ProjectileShot_DirSpeeds,x
    sta z:<(setupScratch+6)
    lda f:ProjectileShot_DirSpeeds+2,x
    sta z:<(setupScratch+8)
    lda f:ProjectileShot_DirSpeeds+4,x
    sta z:<(setupScratch+10)
    lda f:ProjectileShot_DirSpeeds+6,x
    sta z:<(setupScratch+12)
    ldx z:<setupCurObject
    lda z:<(setupScratch+6)
    sta a:SetupObject::xSpeedSub,x
    lda z:<(setupScratch+8)
    sta a:SetupObject::xSpeed,x
    lda z:<(setupScratch+10)
    sta a:SetupObject::ySpeedSub,x
    lda z:<(setupScratch+12)
    sta a:SetupObject::ySpeed,x
    lda a:SetupObject::flags,x
    .a16
    and #$FF3F
    ora z:<(setupScratch+4)
    sta a:SetupObject::flags,x
    lda z:<(setupScratch+2)
    jsr SetupObj_SetAnimation
    lda #.loword(Projectile_Move)
    sta a:SetupObject::actionHandler,x
    stz a:SetupObject::stateTimer,x
    jsr Projectile_PlayHitSound
    rts

; Shot sprite script per direction 0-15 (word).
ProjectileShot_DirAnims:
    .word $0175, $0176, $0177, $0178, $0179, $0178, $0177, $0176
    .word $0175, $0176, $0177, $0178, $0179, $0178, $0177, $0176

; Shot flip bits per direction 0-15 (word, ORed into flags).
ProjectileShot_DirFlips:
    .word $0000, $0000, $0000, $0000, $0040, $0040, $0040, $0040
    .word $00C0, $00C0, $00C0, $00C0, $0080, $0080, $0080, $0080

; Shot speeds per direction 0-15: xSpeedSub, xSpeed, ySpeedSub, ySpeed (4 words).
ProjectileShot_DirSpeeds:
    .word $0000, $0003, $0000, $0000
    .word $991B, $0002, $8000, $0001
    .word $1F0E, $0002, $1F0E, $0002
    .word $8000, $0001, $991B, $0002
    .word $0000, $0000, $0000, $0003
    .word $8000, $FFFE, $991B, $0002
    .word $E0F2, $FFFD, $1F0E, $0002
    .word $66E5, $FFFD, $8000, $0001
    .word $0000, $FFFD, $0000, $0000
    .word $66E5, $FFFD, $8000, $FFFE
    .word $E0F2, $FFFD, $E0F2, $FFFD
    .word $8000, $FFFE, $66E5, $FFFD
    .word $0000, $0000, $0000, $FFFD
    .word $8000, $0001, $66E5, $FFFD
    .word $1F0E, $0002, $E0F2, $FFFD
    .word $991B, $0002, $8000, $FFFE

; Action handler: x, y += xSpeed, ySpeed (8.8 with the sub-pixel words).
Projectile_Move:
    lda a:SetupObject::mapXSub,x
    clc
    adc a:SetupObject::xSpeedSub,x
    sta a:SetupObject::mapXSub,x
    lda a:SetupObject::mapX,x
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapYSub,x
    clc
    adc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    rts

; Shot state 2: carry set (free) when it hit a character (SetupObj_RegisterHitForParent) or after $24 frames.
ProjectileShot_Fly:
    ldx z:<setupCurObject
    jsr SetupObj_RegisterHitForParent
    bcs @loc_C29C54
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0024
@loc_C29C54:
    rts

; Kind 27 state 1: state 2, stateTimer 0, paletteTimer 0, paletteRows 0, sticks to the target, first target.
ProjectileColorCycle_Begin:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    .a16
    lda #.loword(Projectile_RotateColors)
    sta a:SetupObject::actionHandler,x
    stz a:Projectile::paletteTimer,x
    stz a:Actor::screenY,x
    lda #.loword(Projectile_StickToTarget)
    sta a:SetupObject::actionHandler,x
    jsr Projectile_StartOnTarget
    clc
    rts

; Kind 27 state 2: holds the target 12 frames, registers the hit, rotates the colours, next target.
ProjectileColorCycle_Hold:
    ldx z:<setupCurObject
    jsr Projectile_HoldTarget
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$000C
    bcc @loc_C29C92
    jsr Projectile_RegisterHit
    ldx z:<setupCurObject
    lda #.loword(Projectile_RotateColors)
    sta a:SetupObject::actionHandler,x
    stz a:Projectile::paletteTimer,x
    jsr Projectile_NextTarget
@loc_C29C92:
    rts

; Every other frame rotates colours 1-15 of sprite row 7 one place.
Projectile_RotateColors:
    inc a:Projectile::paletteTimer,x
    lda a:Projectile::paletteTimer,x
    .a16
    bit #$0001
    bne @loc_C29CB5
    lda a:spritePaletteShadow+254
    sta z:<setupScratch
    .i16
    ldx #$001C
@loc_C29CA6:
    lda a:spritePaletteShadow+224,x
    sta a:spritePaletteShadow+226,x
    dex
    dex
    bne @loc_C29CA6
    lda z:<setupScratch
    sta a:spritePaletteShadow+226
@loc_C29CB5:
    rts

; Kind 21-24 state 1: when the start animation ends: state 2, script 0, reaction on the target(s).
ProjectileAllEffect_Begin:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C29CCC
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    .a16
    lda #$0000
    jsr SetupObj_SetAnimation
    jsr Projectile_StartReactionAll
@loc_C29CCC:
    clc
    rts

; Projectile_StartTargetReaction on the target, or on all three characters when targetSlot bit 2 is set.
Projectile_StartReactionAll:
    lda a:Projectile::targetSlot,x
    .a16
    bit #$0004
    bne @loc_C29CDA
    jsr Projectile_StartTargetReaction
    rts
@loc_C29CDA:
    lda #$E000
    sta a:Projectile::target,x
    jsr Projectile_StartTargetReaction
    ldx z:<setupCurObject
    lda #$E200
    sta a:Projectile::target,x
    jsr Projectile_StartTargetReaction
    ldx z:<setupCurObject
    lda #$E400
    sta a:Projectile::target,x
    jsr Projectile_StartTargetReaction
    rts

; Projectile_HoldTarget on the target or all three characters.
Projectile_HoldAll:
    lda a:Projectile::targetSlot,x
    .a16
    bit #$0004
    bne @loc_C29D06
    jsr Projectile_HoldTarget
    rts
@loc_C29D06:
    lda #$E000
    sta a:Projectile::target,x
    jsr Projectile_HoldTarget
    ldx z:<setupCurObject
    lda #$E200
    sta a:Projectile::target,x
    jsr Projectile_HoldTarget
    ldx z:<setupCurObject
    lda #$E400
    sta a:Projectile::target,x
    jsr Projectile_HoldTarget
    rts

; Kind 21-24 state 2: holds; after 3 frames registers the hit on the target(s) and frees self.
ProjectileAllEffect_Hold:
    ldx z:<setupCurObject
    jsr Projectile_HoldAll
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0003
    bcc @loc_C29D37
    jsr Projectile_RegisterHitAll
    sec
@loc_C29D37:
    rts

; Projectile_RegisterHit on the target or all three characters.
Projectile_RegisterHitAll:
    lda a:Projectile::targetSlot,x
    .a16
    bit #$0004
    bne @loc_C29D44
    jsr Projectile_RegisterHit
    rts
@loc_C29D44:
    lda #$E000
    sta a:Projectile::target,x
    jsr Projectile_RegisterHit
    ldx z:<setupCurObject
    lda #$E200
    sta a:Projectile::target,x
    jsr Projectile_RegisterHit
    ldx z:<setupCurObject
    lda #$E400
    sta a:Projectile::target,x
    jsr Projectile_RegisterHit
    rts

; Kind 3 state 2: holds the target; colour row 15 = flashColor, stepping between paletteId - 1 and + 1;
; at the end of the animation registers the hit and goes on to the next target.
Projectile_HoldAndFlash:
    ldx z:<setupCurObject
    jsr Projectile_HoldTarget
    lda a:SetupObject::animDelay,x
    bne @loc_C29D75
    jsr Projectile_RegisterHit
    jsr Projectile_NextTarget
    rts
@loc_C29D75:
    lda a:Projectile::paletteId,x
    inc a
    inc a
    sta z:<setupScratch
    lda a:Projectile::flashColor,x
    inc a
    cmp z:<setupScratch
    bcc @loc_C29D88
    lda a:Projectile::paletteId,x
    dec a
@loc_C29D88:
    sta a:Projectile::flashColor,x
    .i16
    ldx #$000F
    jsr Setup_SetPaletteRow
    clc
    rts

; Kind 28 state 0: pullSide = parent's shotSide, script DC:E6FF[kind], start sound, state 1, paletteRows word $07FF,
; SETUPOBJ_CELL_TILES cleared, Projectile_InitRecord.
ProjectilePull_Start:
    ldx z:<setupCurObject
    ldy a:Projectile::parent,x
    lda a:WallFace::shotSide,y
    sta a:Projectile::pullSide,x
    lda a:Projectile::kind,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1791,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    jsr Projectile_PlayStartSound
    inc a:SetupObject::state,x
    .a16
    lda #$07FF
    sta a:Actor::screenY,x
    lda a:SetupObject::flags,x
    and #$7FFF
    sta a:SetupObject::flags,x
    jsr Projectile_InitRecord
    clc
    rts

; Kind 28 state 1: state 2, sticks to the target, first target.
ProjectilePull_Begin:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    stz a:Projectile::paletteTimer,x
    stz a:Actor::screenY,x
    .a16
    lda #.loword(Projectile_StickToTarget)
    sta a:SetupObject::actionHandler,x
    jsr Projectile_StartOnTarget
    clc
    rts

; Kind 28 state 2: holds the target and steps it toward the parent's side (ProjectilePull_StepTarget); after
; 60 frames or when it is $50 beside and $28 below the parent: script $124, state 3, release reaction.
ProjectilePull_Pull:
    ldx z:<setupCurObject
    jsr Projectile_HoldTarget
    jsr ProjectilePull_StepTarget
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$003C
    bcs @loc_C29E34
    lda a:Projectile::pullSide,x
    bne @loc_C29E15
    ldy a:Projectile::target,x
    lda a:Projectile::parent,x
    tax
    lda a:Actor::yPos,y
    sec
    sbc #$0028
    cmp a:SetupObject::mapY,x
    bcc @loc_C29E34
    lda a:Actor::xPos,y
    clc
    adc #$0050
    cmp a:SetupObject::mapX,x
    bcc @loc_C29E34
    bra @loc_C29E42
@loc_C29E15:
    ldy a:Projectile::target,x
    lda a:Projectile::parent,x
    tax
    lda a:Actor::yPos,y
    sec
    sbc #$0028
    cmp a:SetupObject::mapY,x
    bcc @loc_C29E34
    lda a:Actor::xPos,y
    sec
    sbc #$0050
    cmp a:SetupObject::mapX,x
    bcc @loc_C29E42
@loc_C29E34:
    ldx z:<setupCurObject
    lda #$0124
    jsr SetupObj_SetAnimation
    inc a:SetupObject::state,x
    jsr Projectile_StartReleaseReaction
@loc_C29E42:
    clc
    rts

; Kind 28 state 3: when the animation ends registers the hit and frees self; else keeps holding.
ProjectilePull_WaitEnd:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C29E50
    jsr Projectile_RegisterHit
    sec
    rts
@loc_C29E50:
    jsr Projectile_HoldTarget
    clc
    rts

; Unless the target's status has any of $C568 or an effect runs on it, reaction $24 on the target.
Projectile_StartReleaseReaction:
    ldy a:Projectile::target,x
    lda a:Actor::status,y
    .a16
    and #$C568
    bne @loc_C29E6E
    sep #$20
    .a8
    lda a:Actor::effectState,y
    bne @loc_C29E6C
    lda #$24
    sta a:Actor::reaction,y
@loc_C29E6C:
    rep #$20
    .a16
@loc_C29E6E:
    rts

; Moves the target a step (Math_UnitVector result * 4) toward the parent's x -/+ $50 (pullSide), y + $28.
ProjectilePull_StepTarget:
    ldx z:<setupCurObject
    ldy a:Projectile::target,x
    lda a:Actor::xPos,y
    sta z:<setupScratch
    lda a:Actor::yPos,y
    sta z:<(setupScratch+4)
    lda a:Projectile::pullSide,x
    bne @loc_C29E9A
    ldy a:Projectile::parent,x
    lda a:SetupObject::mapX,y
    sec
    .a16
    sbc #$0050
    sta z:<(setupScratch+8)
    lda a:SetupObject::mapY,y
    clc
    adc #$0028
    sta z:<(setupScratch+12)
    bra @loc_C29EAF
@loc_C29E9A:
    ldy a:Projectile::parent,x
    lda a:SetupObject::mapX,y
    clc
    adc #$0050
    sta z:<(setupScratch+8)
    lda a:SetupObject::mapY,y
    clc
    adc #$0028
    sta z:<(setupScratch+12)
@loc_C29EAF:
    jsr Math_UnitVector
    asl z:<(setupScratch+16)
    rol z:<(setupScratch+18)
    asl z:<(setupScratch+16)
    rol z:<(setupScratch+18)
    asl z:<(setupScratch+20)
    rol z:<(setupScratch+22)
    asl z:<(setupScratch+20)
    rol z:<(setupScratch+22)
    ldx z:<setupCurObject
    ldy a:Projectile::target,x
    lda z:<(setupScratch+18)
    clc
    adc a:Actor::xPos,y
    sta a:Actor::xPos,y
    lda z:<(setupScratch+22)
    clc
    adc a:Actor::yPos,y
    sta a:Actor::yPos,y
    rts

; Kind 29 state 0: like Projectile_Start with SETUPOBJ_CELL_TILES cleared.
ProjectileNoCellTiles_Start:
    ldx z:<setupCurObject
    lda a:Projectile::kind,x
    jsl Stub_BattleMsg_QueueAttackName
    ldx z:<setupCurObject
    lda a:Projectile::kind,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1791,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    jsr Projectile_PlayStartSound
    inc a:SetupObject::state,x
    .a16
    lda #$07FF
    sta a:Actor::screenY,x
    lda a:SetupObject::flags,x
    and #$7FFF
    sta a:SetupObject::flags,x
    jsr Projectile_InitRecord
    clc
    rts

; Kind 29 state 1: state 2, sticks to the target, first target.
ProjectileNoCellTiles_Begin:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    stz a:Projectile::paletteTimer,x
    stz a:Actor::screenY,x
    .a16
    lda #.loword(Projectile_StickToTarget)
    sta a:SetupObject::actionHandler,x
    jsr Projectile_StartOnTarget
    clc
    rts

; Kind 29 state 2: holds; at the end of the animation registers the hit and goes on to the next target.
ProjectileNoCellTiles_Hold:
    ldx z:<setupCurObject
    jsr Projectile_HoldTarget
    lda a:SetupObject::animDelay,x
    bne @loc_C29F3B
    jsr Projectile_RegisterHit
    ldx z:<setupCurObject
    stz a:Projectile::paletteTimer,x
    jsr Projectile_NextTarget
@loc_C29F3B:
    rts

; Kind 30 state 0: C0:0027, script $126, z $200, gravity, slotState 1, layer byte 1, hit sound,
; animation command $8B00.
ProjectileDrop_Start:
    ldx z:<setupCurObject
    lda a:Projectile::kind,x
    jsl Stub_BattleMsg_QueueAttackName
    ldx z:<setupCurObject
    .a16
    lda #$0126
    jsr SetupObj_SetAnimation
    inc a:SetupObject::state,x
    lda #$0200
    sta a:SetupObject::z,x
    lda #$07FF
    sta a:Actor::screenY,x
    lda a:SetupObject::flags,x
    and #$7FFF
    sta a:SetupObject::flags,x
    lda #$0001
    sta a:SetupObject::drawFlags,x
    lda #$0001
    sta a:Actor::slotState,x
    sep #$20
    .a8
    lda #$01
    sta a:Actor::layerFlags,x
    rep #$20
    .a16
    jsr Projectile_PlayHitSound
    lda #$8B00
    jsr Setup_RunAnimCommand
    clc
    rts

; Kind 30 state 1: falls; at z 0 script $127, state 2; reaction and hold on the target, sticks to it.
ProjectileDrop_Fall:
    ldx z:<setupCurObject
    lda a:SetupObject::z,x
    bne @loc_C29F95
    inc a:SetupObject::state,x
    .a16
    lda #$0127
    jsr SetupObj_SetAnimation
@loc_C29F95:
    jsr Projectile_StartTargetReaction
    jsr Projectile_HoldTarget
    jsr Projectile_StickToTarget
    clc
    rts

; Kind 30 state 2: at the end of the animation registers the hit, animation command $8A00, frees self.
ProjectileDrop_WaitEnd:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C29FB2
    jsr Projectile_RegisterHit
    .a16
    lda #$8A00
    jsr Setup_RunAnimCommand
    sec
    rts
@loc_C29FB2:
    jsr Projectile_StartTargetReaction
    jsr Projectile_HoldTarget
    jsr Projectile_StickToTarget
    clc
    rts

; Releases the target and records the hit: the parent's bit (SetupObj_BitMasks by parent record) into the
; target's pendingHits and the target's bit into self's struckMask. M = 8 inside.
Projectile_RegisterHit:
    jsr Projectile_ReleaseTarget
    ldy a:Projectile::target,x
    lda a:Projectile::parent,x
    sec
    .a16
    sbc #$E600
    lsr a
    xba
    tax
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:Actor::pendingHits,y
    sta a:Actor::pendingHits,y
    rep #$20
    .a16
    ldx z:<setupCurObject
    lda a:Projectile::target,x
    sec
    sbc #$E000
    lsr a
    xba
    tax
    ldy z:<setupCurObject
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:Actor::struckMask,y
    sta a:Actor::struckMask,y
    rep #$20
    .a16
    rts

sub_C29FF8:
    sta a:Actor::struckMask,y
    rep #$20
    .a16
    rts
    .byte $FF, $00
