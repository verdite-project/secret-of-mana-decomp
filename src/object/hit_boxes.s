; object/hit_boxes.s
; C2:0501-C2:0A47
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export SetupObj_TakeHitReaction, SetupObj_TakeEntityOffsetHigh, SetupObj_RecordCharacterStrike
.export SetupObj_RecordStrikeOnCharacter, SetupObj_FindStruckCharacter, SetupObj_BitMasks
.export SetupObj_GetTargetDistanceClass, SetupObj_GetTargetDistance16, SetupObj_GetTargetDistance
.export SetupObj_GetDistanceTo, SetupObj_GetDirection4ToTarget, SetupObj_GetDirection8ToTarget
.export SetupObj_GetAngleToTarget, SetupObj_GetDamageLevel

; Out: carry set if the object is dead (status bit 15) or a pending hit reaction (hitReaction
; bit 0) was taken now (the bit is cleared). In: X = object.
SetupObj_TakeHitReaction:
    sep #$20
    .a8
    lda a:Actor::status+1,x
    bmi @taken
    lda a:SetupObject::hitReaction,x
    bit #$01
    beq @notTaken
    and #$FE
    sta a:SetupObject::hitReaction,x
@taken:
    rep #$20
    .a16
    sec
    rts
@notTaken:
    rep #$20
    clc
    rts

; Out: carry set if byte +$35 of the record (Actor: high byte of entityOffset; SetupObject: the byte
; after hitReaction) is non-zero, and the byte is cleared; carry clear otherwise. In: X = record.
; Used as an action end test (SetupObj_TestEntityOffsetHigh) and, ignoring the carry, by
; Tropicallo_TestHit, Brambler_TestHit, WallFaceEye_TestHit and LimeSlime_TestHit before
; SetupObj_TakeHitReaction. Named for the mechanism: no code sets the byte non-zero for a set-up object
; (Setup init clears $34-$35 with a 16-bit stz; the only other writes are 8-bit hitReaction updates and
; 16-bit read-modify-writes that keep it; no action script pokes $34/$35), so what it would signal is open.
SetupObj_TakeEntityOffsetHigh:
    sep #$20
    .a8
    lda a:Actor::entityOffset+1,x
    beq @notSet
    stz a:Actor::entityOffset+1,x
    rep #$20
    .a16
    sec
    rts
@notSet:
    rep #$20
    clc
    rts

; If a character's weapon box hits the current object (SetupObj_FindCharacterStrike), marks the
; object in the character's struckMask and the character in the object's pendingHits; carry set.
SetupObj_RecordCharacterStrike:
    jsr SetupObj_FindCharacterStrike
    bcc @done
    ldx z:<setupCurIndex
    lda z:<hitCharacter
    xba
    asl a
    clc
    .a16
    adc #.loword(actors)
    tay
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:Actor::struckMask,y
    sta a:Actor::struckMask,y
    ldx z:<hitCharacter
    ldy z:<setupCurObject
    lda f:SetupObj_BitMasks,x
    ora a:Actor::pendingHits,y
    sta a:Actor::pendingHits,y
    rep #$20
    .a16
    ldx z:<setupCurObject
    sec
@done:
    rts

; Out: carry set and hitCharacter = the first character (0-2) whose weapon box overlaps the current
; object's hurt box at reach height, unless its guard box takes the blow. It calls SetupObj_TestGuardBox with A as
; SetupObj_CheckHeightReach left it (the height difference, not the character index).
SetupObj_FindCharacterStrike:
    ldx z:<setupCurObject
    jsr SetupObj_LoadHurtBoxes
    bcs @noHit
    stz z:<hitCharacter
@nextCharacter:
    ldy z:<hitCharacter
    jsr SetupObj_LoadCharacterWeaponBox
    bcs @missed
    lda z:<hitCharacter
    jsr SetupObj_CheckHeightReach
    bcs @missed
    jsr SetupObj_TestGuardBox
    bcs @missed
    jsr SetupObj_TestHurtBox
    bcc @missed
    ldx z:<setupCurObject
    rts
@missed:
    inc z:<hitCharacter
    lda z:<hitCharacter
    .a16
    cmp #$0003
    bcc @nextCharacter
@noHit:
    ldx z:<setupCurObject
    clc
    rts

; If the current object's weapon box hits a character (SetupObj_FindStruckCharacter), ORs the object's bit
; (SetupObj_BitMasks[setupCurIndex]) into the character's pendingHits and the character's bit into the
; object's struckMask. Out: carry set = hit; X = setupCurObject either way.
SetupObj_RecordStrikeOnCharacter:
    jsr SetupObj_FindStruckCharacter
    bcc @done
    ldx z:<setupCurIndex
    lda z:<hitCharacter
    xba
    asl a
    clc
    .a16
    adc #.loword(actors)
    tay
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:Actor::pendingHits,y
    sta a:Actor::pendingHits,y
    ldx z:<hitCharacter
    ldy z:<setupCurObject
    lda f:SetupObj_BitMasks,x
    ora a:Actor::struckMask,y
    sta a:Actor::struckMask,y
    rep #$20
    .a16
    ldx z:<setupCurObject
    sec
@done:
    rts

; Out: carry set and hitCharacter = the first character (0-2) whose hurt box the current object's weapon
; box overlaps, unless the character's guard box deflects it.
SetupObj_FindStruckCharacter:
    ldx z:<setupCurObject
    jsr SetupObj_LoadWeaponBox
    bcs @noHit
    stz z:<hitCharacter
@nextCharacter:
    ldy z:<hitCharacter
    jsr SetupObj_LoadCharacterHurtBoxes
    bcs @missed
    lda z:<hitCharacter
    jsr SetupObj_CheckHeightReach
    bcs @missed
    jsr SetupObj_TestCharacterGuardBox
    bcs @missed
    jsr SetupObj_TestHurtBox
    bcc @missed
    ldx z:<setupCurObject
    rts
@missed:
    inc z:<hitCharacter
    lda z:<hitCharacter
    .a16
    cmp #$0003
    bcc @nextCharacter
@noHit:
    ldx z:<setupCurObject
    clc
    rts

SetupObj_BitMasks:
    .byte $01, $02, $04, $08, $10, $20, $40, $80

; Out: carry set if weapon box (weaponBoxX/Y centre, weaponBoxHalfWidth/Height) overlaps hurt box (hurtBoxX/Y,
; hurtBoxHalfWidth/Height); a zero-sized hurt box never overlaps.
SetupObj_TestHurtBox:
    lda z:<hurtBoxHalfWidth
    ora z:<hurtBoxHalfHeight
    beq @noOverlap
    lda z:<hurtBoxX
    sec
    sbc z:<weaponBoxX
    bpl @dxAbs
    .a16
    eor #$FFFF
    inc a
@dxAbs:
    sta z:<boxAxisDistance
    lda z:<hurtBoxHalfWidth
    clc
    adc z:<weaponBoxHalfWidth
    cmp z:<boxAxisDistance
    bcc @noOverlap
    lda z:<hurtBoxY
    sec
    sbc z:<weaponBoxY
    bpl @dyAbs
    eor #$FFFF
    inc a
@dyAbs:
    sta z:<boxAxisDistance
    lda z:<hurtBoxHalfHeight
    clc
    adc z:<weaponBoxHalfHeight
    cmp z:<boxAxisDistance
    bcc @noOverlap
    rts
@noOverlap:
    clc
    rts

; Guard box test of the current object against character A (0-2). Out: carry set if the character's
; struckMask already has this object's bit (it struck the object before) or the weapon box touches the guard box
; (guardBoxX-guardBoxHalfHeight); a touch ORs the object's bit into the character's struckMask and plays sound 0 (Setup_PlaySfx),
; so the blow is spent. Y = the character's record on return. The one caller (SetupObj_FindCharacterStrike) passes
; A = |hurtBoxZ - weaponBoxZ| instead: with equal heights the record used is character 0's whoever swings.
SetupObj_TestGuardBox:
    xba
    asl a
    clc
    .a16
    adc #.loword(actors)
    tay
    sep #$20
    .a8
    ldx z:<setupCurIndex
    lda f:SetupObj_BitMasks,x
    and a:Actor::struckMask,y
    rep #$20
    .a16
    bne @blocked
    lda z:<guardBoxHalfWidth
    ora z:<guardBoxHalfHeight
    beq @notBlocked
    lda z:<guardBoxX
    sec
    sbc z:<weaponBoxX
    bpl @dxAbs
    eor #$FFFF
    inc a
@dxAbs:
    sta z:<boxAxisDistance
    lda z:<guardBoxHalfWidth
    clc
    adc z:<weaponBoxHalfWidth
    cmp z:<boxAxisDistance
    bcc @notBlocked
    lda z:<guardBoxY
    sec
    sbc z:<weaponBoxY
    bpl @dyAbs
    eor #$FFFF
    inc a
@dyAbs:
    sta z:<boxAxisDistance
    lda z:<guardBoxHalfHeight
    clc
    adc z:<weaponBoxHalfHeight
    cmp z:<boxAxisDistance
    bcc @notBlocked
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:Actor::struckMask,y
    sta a:Actor::struckMask,y
    rep #$20
    .a16
    lda #$0000
    .i16
    ldx #$0000
    jsr Setup_PlaySfx
@blocked:
    sec
    rts
@notBlocked:
    clc
    rts

; Out: carry set if the weapon box touches the character's guard box (guardBoxX-guardBoxHalfHeight).
SetupObj_TestCharacterGuardBox:
    clc
    lda z:<guardBoxHalfWidth
    ora z:<guardBoxHalfHeight
    beq @done
    lda z:<guardBoxX
    sec
    sbc z:<weaponBoxX
    bpl @dxAbs
    .a16
    eor #$FFFF
    inc a
@dxAbs:
    sta z:<boxAxisDistance
    lda z:<guardBoxHalfWidth
    clc
    adc z:<weaponBoxHalfWidth
    cmp z:<boxAxisDistance
    bcc @done
    lda z:<guardBoxY
    sec
    sbc z:<weaponBoxY
    bpl @dyAbs
    eor #$FFFF
    inc a
@dyAbs:
    sta z:<boxAxisDistance
    lda z:<guardBoxHalfHeight
    clc
    adc z:<weaponBoxHalfHeight
    cmp z:<boxAxisDistance
    bcc @done
    sec
@done:
    rts

; Out: carry set if the heights are out of reach (SetupObj_CompareHeights). When layerFlags bits 0-1 of the
; object and the character ORed together give 3 the result is inverted. In: hitCharacter = character (A is not read).
; Out: X = setupCurObject, Y = the character's record, A = |hurtBoxZ - weaponBoxZ|.
SetupObj_CheckHeightReach:
    ldx z:<setupCurObject
    lda z:<hitCharacter
    xba
    asl a
    clc
    .a16
    adc #.loword(actors)
    tay
    sep #$20
    .a8
    lda a:Actor::layerFlags,y
    ora a:Actor::layerFlags,x
    and #$03
    cmp #$03
    bne @normalCompare
    rep #$20
    .a16
    jsr SetupObj_CompareHeights
    bcs @inReach
    sec
    rts
@inReach:
    clc
    rts
@normalCompare:
    rep #$20
    jsr SetupObj_CompareHeights
    rts

; Out: carry set if |hurtBoxZ - weaponBoxZ| >= $81.
SetupObj_CompareHeights:
    lda z:<hurtBoxZ
    sec
    sbc z:<weaponBoxZ
    bpl @dzAbs
    .a16
    eor #$FFFF
    inc a
@dzAbs:
    cmp #$0081
    rts

; Loads the object's hurt box to hurtBoxX-hurtBoxHalfHeight and guard box to guardBoxX-guardBoxHalfHeight (centre = mapX, mapY - z/2,
; signed byte offsets) and its z to hurtBoxZ. Out: carry set if it has neither box. In: X = object (not kept).
SetupObj_LoadHurtBoxes:
    lda a:SetupObject::hurtBoxSize,x
    ora a:SetupObject::guardBoxSize,x
    bne @hasBox
    sec
    rts
@hasBox:
    lda a:SetupObject::mapX,x
    sta z:<boxOriginX
    lda a:SetupObject::z,x
    lsr a
    .a16
    eor #$FFFF
    inc a
    clc
    adc a:SetupObject::mapY,x
    sta z:<boxOriginY
    lda a:SetupObject::z,x
    sta z:<hurtBoxZ
    txy
    sep #$20
    .a8
    .i16
    ldx #$0000
@hurtLoop:
    lda a:SetupObject::hurtBoxOffset,y
    sta z:<hurtBoxX,x
    bpl @hurtHighZero
    lda #$FF
    sta z:<(hurtBoxX+1),x
    bra @nextHurt
@hurtHighZero:
    stz z:<(hurtBoxX+1),x
@nextHurt:
    inx
    inx
    iny
    cpx #$0008
    bne @hurtLoop
    ldy z:<setupCurObject
    ldx #$0000
@guardLoop:
    lda a:SetupObject::guardBoxOffset,y
    sta z:<guardBoxX,x
    bpl @guardHighZero
    lda #$FF
    sta z:<(guardBoxX+1),x
    bra @nextGuard
@guardHighZero:
    stz z:<(guardBoxX+1),x
@nextGuard:
    inx
    inx
    iny
    cpx #$0008
    bne @guardLoop
    rep #$20
    .a16
    lda z:<boxOriginX
    clc
    adc z:<hurtBoxX
    sta z:<hurtBoxX
    lda z:<boxOriginY
    clc
    adc z:<hurtBoxY
    sta z:<hurtBoxY
    lda z:<boxOriginX
    clc
    adc z:<guardBoxX
    sta z:<guardBoxX
    lda z:<boxOriginY
    clc
    adc z:<guardBoxY
    sta z:<guardBoxY
    clc
    rts

; Loads the object's weapon box to weaponBoxX-weaponBoxHalfHeight and its z to weaponBoxZ. Out: carry set if it has none.
SetupObj_LoadWeaponBox:
    lda a:SetupObject::weaponBoxSize,x
    beq @noBox
    lda a:SetupObject::mapX,x
    sta z:<boxOriginX
    lda a:SetupObject::z,x
    lsr a
    .a16
    eor #$FFFF
    inc a
    clc
    adc a:SetupObject::mapY,x
    sta z:<boxOriginY
    lda a:SetupObject::z,x
    sta z:<weaponBoxZ
    txy
    sep #$20
    .a8
    .i16
    ldx #$0000
@offsetLoop:
    lda a:SetupObject::weaponBoxOffset,y
    sta z:<weaponBoxX,x
    bpl @highZero
    lda #$FF
    sta z:<(weaponBoxX+1),x
    bra @nextOffset
@highZero:
    stz z:<(weaponBoxX+1),x
@nextOffset:
    inx
    inx
    iny
    cpx #$0008
    bne @offsetLoop
    rep #$20
    .a16
    lda z:<boxOriginX
    clc
    adc z:<weaponBoxX
    sta z:<weaponBoxX
    lda z:<boxOriginY
    clc
    adc z:<weaponBoxY
    sta z:<weaponBoxY
    clc
    rts
@noBox:
    sec
    rts

; Loads character Y's (0-2) hurt and guard boxes like SetupObj_LoadHurtBoxes, but centred on xPos, yPos, with
; height * 2 to hurtBoxZ. Out: carry set if the character's slotState is not 1 or the object's struckMask already
; has the character's bit (the object already hit it).
SetupObj_LoadCharacterHurtBoxes:
    tya
    xba
    asl a
    clc
    .a16
    adc #.loword(actors)
    tay
    lda a:Actor::slotState,y
    and #$00FF
    cmp #SLOT_ACTIVE
    bne @unavailable
    sep #$20
    .a8
    ldx z:<hitCharacter
    lda f:SetupObj_BitMasks,x
    ldx z:<setupCurObject
    and a:Actor::struckMask,x
    rep #$20
    .a16
    bne @unavailable
    lda a:Actor::xPos,y
    sta z:<boxOriginX
    lda a:Actor::yPos,y
    sta z:<boxOriginY
    lda a:Actor::height,y
    asl a
    sta z:<hurtBoxZ
    phy
    sep #$20
    .a8
    .i16
    ldx #$0000
@hurtLoop:
    lda a:Actor::hurtBoxOffset,y
    sta z:<hurtBoxX,x
    bpl @hurtHighZero
    lda #$FF
    sta z:<(hurtBoxX+1),x
    bra @nextHurt
@hurtHighZero:
    stz z:<(hurtBoxX+1),x
@nextHurt:
    inx
    inx
    iny
    cpx #$0008
    bne @hurtLoop
    ply
    ldx #$0000
@guardLoop:
    lda a:Actor::guardBoxOffset,y
    sta z:<guardBoxX,x
    bpl @guardHighZero
    lda #$FF
    sta z:<(guardBoxX+1),x
    bra @nextGuard
@guardHighZero:
    stz z:<(guardBoxX+1),x
@nextGuard:
    inx
    inx
    iny
    cpx #$0008
    bne @guardLoop
    rep #$20
    .a16
    lda z:<boxOriginX
    clc
    adc z:<hurtBoxX
    sta z:<hurtBoxX
    lda z:<boxOriginY
    clc
    adc z:<hurtBoxY
    sta z:<hurtBoxY
    lda z:<boxOriginX
    clc
    adc z:<guardBoxX
    sta z:<guardBoxX
    lda z:<boxOriginY
    clc
    adc z:<guardBoxY
    sta z:<guardBoxY
    clc
    rts
@unavailable:
    sec
    rts

; Loads character Y's (0-2) weapon box to weaponBoxX-weaponBoxHalfHeight, centred on xPos, yPos (height * 2 to weaponBoxZ). Out: carry set
; if the character's slotState is not 1, its struckMask already has this object's bit (it already struck the
; object), or it has no weapon box.
SetupObj_LoadCharacterWeaponBox:
    tya
    xba
    asl a
    clc
    .a16
    adc #.loword(actors)
    tay
    lda a:Actor::slotState,y
    and #$00FF
    cmp #SLOT_ACTIVE
    bne @unavailable
    sep #$20
    .a8
    ldx z:<setupCurIndex
    lda f:SetupObj_BitMasks,x
    and a:Actor::struckMask,y
    rep #$20
    .a16
    bne @unavailable
    lda a:Actor::weaponBoxSize,y
    beq @unavailable
    lda a:Actor::xPos,y
    sta z:<boxOriginX
    lda a:Actor::yPos,y
    sta z:<boxOriginY
    lda a:Actor::height,y
    asl a
    sta z:<weaponBoxZ
    sep #$20
    .a8
    .i16
    ldx #$0000
@offsetLoop:
    lda a:Actor::weaponBoxOffset,y
    sta z:<weaponBoxX,x
    bpl @highZero
    lda #$FF
    sta z:<(weaponBoxX+1),x
    bra @nextOffset
@highZero:
    stz z:<(weaponBoxX+1),x
@nextOffset:
    inx
    inx
    iny
    cpx #$0008
    bne @offsetLoop
    rep #$20
    .a16
    lda z:<boxOriginX
    clc
    adc z:<weaponBoxX
    sta z:<weaponBoxX
    lda z:<boxOriginY
    clc
    adc z:<weaponBoxY
    sta z:<weaponBoxY
    clc
    rts
@unavailable:
    sec
    rts

; Out: A = (|dx| + |dy| from the current object to actor slot A) / 16 - 1, clamped 0-4; targetDistance = the
; distance; X = setupCurObject.
SetupObj_GetTargetDistanceClass:
    jsr SetupObj_GetTargetDistance
    sta z:<targetDistance
    lsr a
    lsr a
    lsr a
    lsr a
    sec
    .a16
    sbc #$0001
    bmi @clampLow
    cmp #$0004
    bcs @clampHigh
    rts
@clampLow:
    lda #$0000
    rts
@clampHigh:
    lda #$0004
    rts

; Out: A = (distance to actor A) / 16; targetDistance = the distance.
SetupObj_GetTargetDistance16:
    jsr SetupObj_GetTargetDistance
    sta z:<targetDistance
    lsr a
    lsr a
    lsr a
    lsr a
    rts

; Out: A = |dx| + |dy| from the current object to actor slot A (low byte).
SetupObj_GetTargetDistance:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #.loword(actors)
    tax
    jsr SetupObj_GetDistanceTo
    rts

; Out: A = |dx| + |dy| from the current object to actor X; distanceX = |dx|, distanceY = |dy|.
SetupObj_GetDistanceTo:
    lda a:Actor::xPos,x
    sta z:<distanceX
    lda a:Actor::yPos,x
    sta z:<distanceY
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sec
    sbc z:<distanceX
    bpl @dxAbs
    .a16
    eor #$FFFF
    inc a
@dxAbs:
    sta z:<distanceX
    lda a:SetupObject::mapY,x
    sec
    sbc z:<distanceY
    bpl @dyAbs
    eor #$FFFF
    inc a
@dyAbs:
    sta z:<distanceY
    clc
    adc z:<distanceX
    rts

; Out: A = the 4-way direction from the current object to actor slot A (Math_Direction4). X = setupCurObject.
SetupObj_GetDirection4ToTarget:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #.loword(actors)
    tax
    lda a:Actor::xPos,x
    sta z:<mathOperandA
    lda a:Actor::yPos,x
    sta z:<mathOperandB
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sta z:<mathResult
    lda a:SetupObject::mapY,x
    sta z:<mathRemainder
    jsr Math_Direction4
    rts

; Out: A = the 8-way direction from the current object to actor slot A (Math_Direction8). X = setupCurObject.
SetupObj_GetDirection8ToTarget:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #.loword(actors)
    tax
    lda a:Actor::xPos,x
    sta z:<mathOperandA
    lda a:Actor::yPos,x
    sta z:<mathOperandB
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sta z:<mathResult
    lda a:SetupObject::mapY,x
    sta z:<mathRemainder
    jsr Math_Direction8
    rts

; Out: A = the 256-step angle from the current object to actor slot A (Math_Angle256). X is not the object
; on return: the divide inside Math_Angle256 leaves X = 0 and clears Y's high byte (X = setupCurObject only
; when dx or dy is 0).
SetupObj_GetAngleToTarget:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #.loword(actors)
    tax
    lda a:Actor::xPos,x
    sta z:<mathOperandA
    lda a:Actor::yPos,x
    sta z:<mathOperandB
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sta z:<mathResult
    lda a:SetupObject::mapY,x
    sta z:<mathRemainder
    jsr Math_Angle256
    rts

; Unreferenced. A = hpMax / hp of actor slot A (Math_Divide16), halved and capped at 4: 0 above half hp,
; 1 at half or less, 2 at a quarter, ... 4 at an eighth; 0 if dead (status bit 15). In: A = slot (low byte).
; Out: X = 0 and Y's high byte cleared after the divide (X = the actor record on the dead return).
SetupObj_GetSlotDamageLevelHalved:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #.loword(actors)
    tax
    lda a:Actor::status,x
    bpl @alive
    lda z:<setupZero
    rts
@alive:
    lda a:Actor::hp,x
    sta z:<mathOperandB
    lda a:Actor::hpMax,x
    sta z:<mathOperandA
    jsr Math_Divide16
    lda z:<mathResult
    lsr a
    cmp #$0004
    bcc @done
    lda #$0004
@done:
    rts

; Out: A = hpMax / hp of the current object (Math_Divide16 with mathOperandA = hpMax, mathOperandB = hp),
; capped at 4: 1 = more than half hp left, 2 = at most 1/2, 3 = at most 1/3, 4 = at most 1/4; 0 if dead (status bit 15).
; Bigger = more damaged. hp = 0 on a live object would leave mathResult unchanged (divide by zero).
; Out: on the live path X = 0 and Y's high byte is cleared (Math_Divide16), so X is no longer the object;
; X = setupCurObject only on the dead return.
SetupObj_GetDamageLevel:
    ldx z:<setupCurObject
    lda a:Actor::status,x
    bpl @alive
    lda z:<setupZero
    rts
@alive:
    lda a:Actor::hp,x
    sta z:<mathOperandB
    lda a:Actor::hpMax,x
    sta z:<mathOperandA
    jsr Math_Divide16
    lda z:<mathResult
    .a16
    cmp #$0004
    bcc @done
    lda #$0004
@done:
    rts

; Unreferenced. Classifies the status word of actor slot A masked with Y: bit 15 -> 0, bit 9 -> 1,
; bits 0-6 -> 2, bits 7-8 -> 3, bits 10-12 -> 4, bits 13-14 -> 5 (first match), $FFFF if none or status = 0.
; In: A = slot (low byte), Y = mask (statusMask is left holding status & mask).
SetupObj_ClassifySlotStatus:
    sty z:<statusMask
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #.loword(actors)
    tax
    lda a:Actor::status,x
    beq @none
    and z:<statusMask
    sta z:<statusMask
    bit #STATUS_DEAD
    beq @notDead
    lda #$0000
    rts
@notDead:
    bit #STATUS_PYGMY
    beq @notBit9
    lda #$0001
    rts
@notBit9:
    bit #STATUS_FLINCH | STATUS_TANGLED | STATUS_IMMOBILE | STATUS_UNCONSCIOUS | STATUS_FROZEN | STATUS_PETRIFIED
    beq @notBits0To6
    lda #$0002
    rts
@notBits0To6:
    bit #STATUS_CONFUSED | STATUS_SPACED_OUT
    beq @notBits7To8
    lda #$0003
    rts
@notBits7To8:
    bit #STATUS_BARREL | STATUS_TRANSFORMED | STATUS_MOOGLE
    beq @notBits10To12
    lda #$0004
    rts
@notBits10To12:
    bit #STATUS_POISONED | STATUS_ENGULFED
    beq @none
    lda #$0005
    rts
@none:
    lda #$FFFF
    rts

; Unreferenced. A = 0 if actor slot A has a non-zero attackLevel, else $FFFF. In: A = slot (low byte).
SetupObj_TestSlotAttackLevel:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #.loword(actors)
    tax
    lda a:Actor::attackLevel,x
    and #$00FF
    beq @zeroLevel
    lda #$0000
    rts
@zeroLevel:
    lda #$FFFF
    rts

; Unreferenced: returns A = $FFFF.
Unused_SetupObj_ReturnMinusOne:
    .a16
    lda #$FFFF
    rts

; Unreferenced: returns A = $FFFF (copy of Unused_SetupObj_ReturnMinusOne).
Unused_SetupObj_ReturnMinusOneB:
    .a16
    lda #$FFFF
    rts
