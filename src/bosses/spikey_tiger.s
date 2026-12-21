; bosses/spikey_tiger.s
; C2:53F1-C2:56DB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export SpikeyTiger_Init, SpikeyTiger_ChooseIdleList, SpikeyTiger_ChooseAttack
.export SpikeyTiger_ChooseHitList, SpikeyTiger_OnDeath, SpikeyTiger_StartDeath
.export SpikeyTiger_DeathStep, SpikeyTiger_EndEffect, SpikeyTiger_PinTarget
.export SpikeyTiger_ReleaseTarget, SetupObj_AimAtTargetSpeed12, SetupObj_MoveRebounding
.export SetupObj_SteerTowardTarget, SpikeyTiger_LandBelowHeight32

; Spikey Tiger / Blue Spike initRoutine: frame bank $C7, mode 0, params+14 = 0 (Blue Spike's low-HP list
; not given yet), z = $400 (starts in the air), shadowSize 5. In: X = self. params+14 is the cell of
; BossObject::hitList, not read for this record because it has a hitRoutine.
SpikeyTiger_Init:
    jsr SetupObj_SelectFrameBankC7
    stz a:BossObject::mode,x
    stz a:SetupObject::params+14,x
    .a16
    lda #$0400
    sta a:SetupObject::z,x
    lda #$0005
    sta a:SetupObject::shadowSize,x
    lda a:SetupObject::spawnParam,x
    beq @done
@done:
    rts

; Spikey Tiger ChooseIdleList hook: targets the nearest character (4 directions); list for targetDir
; from SpikeyTiger_NearIdleLists when closer than 3 tiles, else from SpikeyTiger_FarIdleLists.
SpikeyTiger_ChooseIdleList:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0003
    bcs @farList
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:SpikeyTiger_NearIdleLists,x
    rts
@farList:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:SpikeyTiger_FarIdleLists,x
    rts

; Spikey Tiger ChooseAttack hook: targets the nearest character, then by spawnParam
; (SpikeyTiger_AttackRoutines: Tiger, Blue Spike).
SpikeyTiger_ChooseAttack:
    jsr SetupObj_TargetNearestDir4
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    jmp (.loword(SpikeyTiger_AttackRoutines),x)

; Word table: attack routines for spawnParam 0 (Spikey Tiger) and 1 (Blue Spike).
SpikeyTiger_AttackRoutines:
    .addr .loword(SpikeyTiger_ChooseAttackTiger)
    .addr .loword(SpikeyTiger_ChooseAttackBlueSpike)

; Spikey Tiger attack choice. Mode 0: on a 1-in-4 chance clears hitReaction bits 4-7 and takes one of the two
; words at SpikeyTiger_TigerChanceAttackLists; else, target distance < 3 and 8-way direction 0-2 or 7:
; SpikeyTiger_AttackList07, otherwise one of the two words at SpikeyTiger_TigerAttackLists. Mode non-zero: on a 2-in-3 chance, if hitReaction
; bits 5-6 are clear, one of the three words at SpikeyTiger_TigerModeAttackLists; else clears hitReaction bits 4-7 and returns
; SpikeyTiger_AttackList08. Out: carry clear, A = list.
SpikeyTiger_ChooseAttackTiger:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    bne @airborne
    .a16
    lda #$0003
    jsr SetupRng_Range
    bne @notRandomAttack
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    and #$FF0F
    sta a:SetupObject::hitReaction,x
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:SpikeyTiger_TigerChanceAttackLists,x
    clc
    rts
@notRandomAttack:
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0003
    bcs @otherList
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    cmp #$0003
    bcc @inFront
    cmp #$0007
    bcc @otherList
@inFront:
    lda #.loword(SpikeyTiger_AttackList07)
    clc
    rts
@otherList:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:SpikeyTiger_TigerAttackLists,x
    clc
    rts
@airborne:
    lda #$0002
    jsr SetupRng_Range
    beq @fallbackList
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    bit #$0060
    bne @fallbackList
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:SpikeyTiger_TigerModeAttackLists,x
    clc
    rts
@fallbackList:
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    and #$FF0F
    sta a:SetupObject::hitReaction,x
    lda #.loword(SpikeyTiger_AttackList08)
    clc
    rts

; Blue Spike attack choice: the first time its damage level reaches 3 (hp <= 1/3 of hpMax,
; SetupObj_GetDamageLevel) sets params+14 and returns SpikeyTiger_AttackList11; otherwise as the Tiger with the word
; tables SpikeyTiger_BlueSpikeChanceAttackLists / SpikeyTiger_BlueSpikeAttackLists / SpikeyTiger_BlueSpikeModeAttackLists and SpikeyTiger_AttackList15 in place of SpikeyTiger_AttackList08.
; Out: carry clear, A = list.
SpikeyTiger_ChooseAttackBlueSpike:
    ldx z:<setupCurObject
    lda a:SetupObject::params+14,x
    bne @notLowHp
    jsr SetupObj_GetDamageLevel
    ldx z:<setupCurObject
    .a16
    cmp #$0003
    bcc @notLowHp
    lda #$0001
    sta a:SetupObject::params+14,x
    lda #.loword(SpikeyTiger_AttackList11)
    clc
    rts
@notLowHp:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    bne @airborne
    lda #$0003
    jsr SetupRng_Range
    bne @notRandomAttack
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    and #$FF0F
    sta a:SetupObject::hitReaction,x
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:SpikeyTiger_BlueSpikeChanceAttackLists,x
    clc
    rts
@notRandomAttack:
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0003
    bcs @otherList
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    cmp #$0003
    bcc @inFront
    cmp #$0007
    bcc @otherList
@inFront:
    lda #.loword(SpikeyTiger_AttackList07)
    clc
    rts
@otherList:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:SpikeyTiger_BlueSpikeAttackLists,x
    clc
    rts
@airborne:
    lda #$0002
    jsr SetupRng_Range
    beq @fallbackList
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    bit #$0060
    bne @fallbackList
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:SpikeyTiger_BlueSpikeModeAttackLists,x
    clc
    rts
@fallbackList:
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    and #$FF0F
    sta a:SetupObject::hitReaction,x
    lda #.loword(SpikeyTiger_AttackList15)
    clc
    rts

; Spikey Tiger hitRoutine: SpikeyTiger_HitList.
SpikeyTiger_ChooseHitList:
    .a16
    lda #.loword(SpikeyTiger_HitList)
    rts

; Spikey Tiger OnDeath hook: nothing.
SpikeyTiger_OnDeath:
    rts

; Op $10 routine (SpikeyTiger_Action02): SetupObj_StartDeath.
SpikeyTiger_StartDeath:
    jsr SetupObj_StartDeath
    rts

; Op $03 step routine (SpikeyTiger_Action02): every 4th frame an explosion at a random spot
; (SetupObj_SpawnAtRandomWithPalette); cycles the palette rows (SetupObj_CyclePaletteRows). Carry clear.
SpikeyTiger_DeathStep:
    lda a:SetupObject::stateTimer,x
    .a16
    and #$0003
    bne @cycle
    jsr SetupObj_SpawnAtRandomWithPalette
@cycle:
    jsr SetupObj_CyclePaletteRows
    clc
    rts

; Op $10 routine (SpikeyTiger_Action0D): ends an effect on self: effectState 0, animation command $8A00
; (Setup_RunAnimCommand), palette rows 13 and 14 = $2F.
SpikeyTiger_EndEffect:
    stz a:Actor::effectState,x
    .a16
    lda #$8A00
    jsr Setup_RunAnimCommand
    lda #$002F
    .i16
    ldx #$000D
    jsr Setup_SetPaletteRow
    lda #$002F
    ldx #$000E
    jsr Setup_SetPaletteRow
    rts

; Op $03 step routine (SpikeyTiger_Action15): pins the target (BossObject::targetSlot) when it is free (status
; bits $C568 and effectState clear): reaction 7, status bit 0, flinchTimer $20, position = self's map
; position + (16, 1). In: X = self.
SpikeyTiger_PinTarget:
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:Actor::status,y
    and #STATUS_IMMOBILE|STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_BARREL|STATUS_ENGULFED|STATUS_DEAD
    bne @done
    sep #$20
    .a8
    lda a:Actor::effectState,y
    bne @done
    lda #$07
    sta a:Actor::reaction,y
    lda #$01
    ora a:Actor::status,y
    sta a:Actor::status,y
    lda #$20
    sta a:Actor::flinchTimer,y
    rep #$20
    .a16
    lda a:SetupObject::mapX,x
    clc
    adc #$0010
    sta a:Actor::xPos,y
    lda a:SetupObject::mapY,x
    inc a
    sta a:Actor::yPos,y
@done:
    rep #$20
    rts

; Op $10 routine (SpikeyTiger_Action16): lets the pinned target go: y + 2, reaction $0E unless it has an
; effect, flinchTimer 1. In: X = self.
SpikeyTiger_ReleaseTarget:
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:Actor::yPos,y
    clc
    adc #$0002
    sta a:Actor::yPos,y
    sep #$20
    .a8
    lda a:Actor::effectState,y
    bne @setFlinch
    lda #REACTION_RELEASED
    sta a:Actor::reaction,y
@setFlinch:
    lda #$01
    sta a:Actor::flinchTimer,y
    rep #$20
    .a16
    rts

; Op $10 routine (Aegagropilon_Action0D / 0E, SpikeyTiger_Action14): aims the speed at the target once,
; speed 12 (SetupObj_AimVelocityAtTarget).
SetupObj_AimAtTargetSpeed12:
    .a16
    lda #$000C
    jsr SetupObj_AimVelocityAtTarget
    rts

; Action move routine (op $02): moves x then y by xSpeed / ySpeed; on a map wall or a character
; (SetupObj_TestMapCollision / SetupObj_TestCharacterCollision) undoes that axis's step and reverses
; its speed (rebounds). In: X = self.
SetupObj_MoveRebounding:
    lda a:SetupObject::mapX,x
    clc
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @reboundX
    jsr SetupObj_TestCharacterCollision
    bcc @moveY
@reboundX:
    lda a:SetupObject::mapX,x
    sec
    sbc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    lda a:SetupObject::xSpeed,x
    .a16
    eor #$FFFF
    inc a
    sta a:SetupObject::xSpeed,x
@moveY:
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @reboundY
    jsr SetupObj_TestCharacterCollision
    bcc @done
@reboundY:
    lda a:SetupObject::mapY,x
    sec
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    lda a:SetupObject::ySpeed,x
    eor #$FFFF
    inc a
    sta a:SetupObject::ySpeed,x
@done:
    rts

; Action move routine (op $02): speed toward the target (BossObject::targetSlot) by its 8-way direction
; (Math_Direction8) from SetupObj_SteerSpeeds / SetupObj_SteerSpeedsY, then SetupObj_MoveWithCollision.
; In: X = self.
SetupObj_SteerTowardTarget:
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:Actor::xPos,y
    sta z:<mathOperandA
    lda a:Actor::yPos,y
    sta z:<mathOperandB
    lda a:SetupObject::mapX,x
    sta z:<mathResult
    lda a:SetupObject::mapY,x
    sta z:<mathRemainder
    jsr Math_Direction8
    asl a
    asl a
    tax
    lda f:SetupObj_SteerSpeeds,x
    sta z:<steerSpeedX
    lda f:SetupObj_SteerSpeedsY,x
    sta z:<steerSpeedY
    ldx z:<setupCurObject
    lda z:<steerSpeedX
    sta a:SetupObject::xSpeed,x
    lda z:<steerSpeedY
    sta a:SetupObject::ySpeed,x
    jsr SetupObj_MoveWithCollision
    rts

; 8 pairs of words: xSpeed, ySpeed for each Math_Direction8 direction (read with stride 4;
; SetupObj_SteerSpeedsY is the second word of each pair).
SetupObj_SteerSpeeds:
    .word $0002

; The ySpeed words of SetupObj_SteerSpeeds (second word of each pair).
SetupObj_SteerSpeedsY:
    .word $0000, $0002
    .word $0002, $0000
    .word $0002, $FFFE
    .word $0002, $FFFE
    .word $0000, $FFFE
    .word $FFFE, $0000
    .word $FFFE, $0002
    .word $FFFE

; Action end test (op $04, SpikeyTiger_Action11): when z <= $20 lands (z, zSub, actionHandler cleared) and
; returns carry set; carry clear while higher.
SpikeyTiger_LandBelowHeight32:
    lda a:SetupObject::z,x
    sec
    .a16
    sbc #$0020
    beq @landed
    bpl @inAir
@landed:
    stz a:SetupObject::zSub,x
    stz a:SetupObject::z,x
    stz a:SetupObject::actionHandler,x
    sec
    rts
@inAir:
    clc
    rts
