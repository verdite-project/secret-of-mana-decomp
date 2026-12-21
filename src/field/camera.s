; field/camera.s
; C0:DA6E-C0:DCDC  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Camera_ScrollWithParty, Camera_ApplyStep, Layer_AutoScroll

; Scrolls the camera after a character's step (not during a map change, nor while lastDoor is 0).
; Falls into Camera_ApplyStep, or takes Camera_ApplyStepLayer2First when moveLayerFlags bit 7.
Camera_ScrollWithParty:
    sep #$30
    .a8
    .i8
    lda z:mapChangeState
    beq @checkDoor
@return:
    rts
@checkDoor:
    lda a:lastDoor
    ora a:lastDoor+1
    beq @return
    lda z:moveLayerFlags
    bmi Camera_ApplyStepLayer2First     ; moveLayerFlags bit 7: scroll layer 2 before layer 1

; Applies cameraStepX / cameraStepY: layer 1 by the full step (Camera_ScrollLayer1X/Y), layer 2 by
; the step scaled through Camera_ScaleStepForLayer (skipped when it returns carry set; the scaled step is written back to cameraStepX/Y).
; Also reached by jmp from Camera_Move. In: A/X/Y 8-bit inside.
Camera_ApplyStep:
    lda z:cameraStepX
    beq @layer1Y
    jsr Camera_ScrollLayer1X
@layer1Y:
    sep #$30
    .a8
    .i8
    lda z:cameraStepY
    beq @layer2X
    jsr Camera_ScrollLayer1Y
@layer2X:
    sep #$30
    lda z:cameraStepX
    beq @layer2Y
    ldx #$20
    jsr Camera_ScaleStepForLayer
    bcs @layer2Y
    sta z:cameraStepX
    jsr Camera_ScrollLayer2X
    sep #$30
@layer2Y:
    lda z:cameraStepY
    beq @done
    ldx #$30
    jsr Camera_ScaleStepForLayer
    bcs @done
    sta z:cameraStepY
    jsr Camera_ScrollLayer2Y
@done:
    rts

; Same as Camera_ApplyStep with the layers swapped: layer 2 by the full step first, then layer 1
; scaled.
Camera_ApplyStepLayer2First:
    lda z:cameraStepX
    beq @layer2Y
    jsr Camera_ScrollLayer2X
@layer2Y:
    sep #$30
    .a8
    .i8
    lda z:cameraStepY
    beq @layer1X
    jsr Camera_ScrollLayer2Y
    sep #$30
@layer1X:
    lda z:cameraStepX
    beq @layer1Y
    ldx #$00
    jsr Camera_ScaleStepForLayer
    bcs @layer1Y
    sta z:cameraStepX
    jsr Camera_ScrollLayer1X
    sep #$30
@layer1Y:
    lda z:cameraStepY
    beq @done
    ldx #$10
    jsr Camera_ScaleStepForLayer
    bcs @done
    sta z:cameraStepY
    jsr Camera_ScrollLayer1Y
@done:
    rts

; Scales a sign-magnitude camera step by a layer's follow mode (layerScrollState+0,x): 0 locked,
; 1 half (a step of 1 alternates 0/1 by the counter at +1,x), 2 same, other values double.
; In: A (8-bit) = step, X = layerScrollState offset ($00/$10 layer 1 x/y, $20/$30 layer 2 x/y).
; Out: carry set = locked (no step); clear = A = scaled step.
Camera_ScaleStepForLayer:
    sta z:layerStepIn
    lda a:layerScrollState,x
    bne @notLocked
    sec
    rts
@notLocked:
    .a8
    cmp #$01
    bne @notHalf
    lda z:layerStepIn
    and #$7F
    lsr a
    bne @applySign
    inc a:layerScrollState+1,x
    lda a:layerScrollState+1,x
    and #$01
@applySign:
    asl a
    asl z:layerStepIn
    ror a
    clc
    rts
@notHalf:
    cmp #$02
    bne @double
    lda z:layerStepIn
    clc
    rts
@double:
    lda z:layerStepIn
    asl a
    asl a
    asl z:layerStepIn
    ror a
    clc
    rts

; Per-frame automatic layer scroll: for each of the 4 layerScrollState entries (layer 1 x/y,
; layer 2 x/y) mode byte +2: 0 none, 2 constant speed (Layer_AutoScrollConstant), any other
; value sine wave (Layer_AutoScrollWave).
Layer_AutoScroll:
    sep #$30
    .a8
    .i8
    ldx #$00
@nextLayer:
    lda a:layerScrollState+2,x
    beq @advance
    cmp #$01
    bne @checkConstant
    ; Never runs: layerScrollState+2 is only ever 0 or 2 here; no map header selects a scroll preset with a wave nibble (8: presets 5 and 9) or a byte-3 nibble (20-31, the $FF fill).
    jsr Layer_AutoScrollWave
    bra @advance
@checkConstant:
    cmp #$02
    bne @otherMode
    jsr Layer_AutoScrollConstant
    bra @advance
@otherMode:
    ; Never runs: layerScrollState+2 is only ever 0 or 2 here; no map header selects a scroll preset with a wave nibble (8: presets 5 and 9) or a byte-3 nibble (20-31, the $FF fill).
    jsr Layer_AutoScrollWave
@advance:
    sep #$30
    txa
    clc
    adc #$10
    tax
    cmp #$40
    bcc @nextLayer
    rts

; Sine-wave auto scroll of entry X: phase (+10) += speed (+14) mod $400; the quarter-wave sample
; (SineQuarterTable, mirrored by phase bit 8, negative for bit 9) times amplitude +12 through the
; M7A/M7B multiplier; the fraction accumulates in +6, the whole part (at most 8) becomes the step,
; applied by Layer_AddAutoScroll (bra). No step: plain rts. In: X = layerScrollState offset.
; Never runs: called only for wave modes; no map header selects a scroll preset with a wave nibble (8: presets 5 and 9) or a byte-3 nibble (20-31, the $FF fill).
Layer_AutoScrollWave:
    rep #$30
    .a16
    .i16
    lda a:layerScrollState+14,x
    clc
    adc a:layerScrollState+10,x
    and #$03FF
    sta a:layerScrollState+10,x
    sta z:wavePhase
    sep #$20
    .a8
    lsr z:wavePhase+1
    bcc @quarterIndex
    eor #$FF
    inc a
@quarterIndex:
    rep #$20
    .a16
    and #$00FF
    asl a
    tay
    lda a:.loword(SineQuarterTable),y
    sep #$30
    .a8
    .i8
    sta a:M7A
    xba
    sta a:M7A
    lda a:layerScrollState+12,x
    sta a:M7B
    lda a:MPYL
    clc
    adc a:layerScrollState+6,x
    sta a:layerScrollState+6,x
    lda a:MPYM
    ldy a:MPYH
    adc #$00
    beq @noStep
    cmp #$09
    bcc @applySign
    lda #$08
@applySign:
    lsr z:wavePhase+1
    bcc Layer_AddAutoScroll
    ora #$80
    bra Layer_AddAutoScroll
@noStep:
    rts

; Constant-speed auto scroll of entry X: adds speed word +6 to the fraction byte +4; the high byte of the sum (the speed's high byte plus the carry)
; is the step, negative when +5 bit 7. Falls into Layer_AddAutoScroll.
; In: X = layerScrollState offset, A/X 8-bit.
Layer_AutoScrollConstant:
    lda a:layerScrollState+4,x
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:layerScrollState+6,x
    sep #$20
    .a8
    sta a:layerScrollState+4,x
    lda a:layerScrollState+5,x
    bpl @positive
    xba
    ora #$80
    bra Layer_AddAutoScroll
@positive:
    xba

; Applies auto-scroll step A to the layer of entry X: stores it in cameraStepX (X = $00, $20) or
; cameraStepY ($10, $30) and tail-jumps to Camera_ScrollLayer1X/1Y/2X/2Y.
Layer_AddAutoScroll:
    .i8
    cpx #$00
    bne @notLayer1X
    sta z:cameraStepX
    jmp Camera_ScrollLayer1X
@notLayer1X:
    cpx #$10
    bne @notLayer1Y
    sta z:cameraStepY
    jmp Camera_ScrollLayer1Y
@notLayer1Y:
    cpx #$20
    bne @layer2Y
    sta z:cameraStepX
    jmp Camera_ScrollLayer2X
@layer2Y:
    sta z:cameraStepY
    jmp Camera_ScrollLayer2Y

; Scrolls layer 1 horizontally by cameraStepX (sign-magnitude; right at most 15, left at most
; 127): cameraX1 wrapped at layer1PixelWidth, bg1ScrollX mod 512. Draws nothing itself.
Camera_ScrollLayer1X:
    sep #$30
    .a8
    .i8
    lda z:cameraStepX
    bmi @scrollLeft
    rep #$20
    .a16
    and #$000F
    pha
    clc
    adc z:cameraX1
    cmp z:layer1PixelWidth
    bcc @storeCamera
    sbc z:layer1PixelWidth
@storeCamera:
    sta z:cameraX1
    pla
    clc
    adc z:bg1ScrollX
    and #$01FF
    sta z:bg1ScrollX
    rts
@scrollLeft:
    rep #$20
    and #$007F
    sta z:scrollBackDistance
    lda z:bg1ScrollX
    sec
    sbc z:scrollBackDistance
    and #$01FF
    sta z:bg1ScrollX
    lda z:cameraX1
    sec
    sbc z:scrollBackDistance
    bcs @storeCameraLeft
    adc z:layer1PixelWidth
@storeCameraLeft:
    sta z:cameraX1
    rts

; Scrolls layer 1 vertically by cameraStepY (sign-magnitude, at most 15 either way): cameraY1
; wrapped at layer1PixelHeight, bg1ScrollY mod 512. Draws nothing itself.
Camera_ScrollLayer1Y:
    sep #$30
    .a8
    .i8
    lda z:cameraStepY
    bmi @scrollUp
    rep #$20
    .a16
    and #$000F
    pha
    clc
    adc z:cameraY1
    cmp z:layer1PixelHeight
    bcc @storeCamera
    sbc z:layer1PixelHeight
@storeCamera:
    sta z:cameraY1
    pla
    clc
    adc z:bg1ScrollY
    and #$01FF
    sta z:bg1ScrollY
    rts
@scrollUp:
    rep #$20
    and #$000F
    sta z:scrollBackDistance
    lda z:bg1ScrollY
    sec
    sbc z:scrollBackDistance
    and #$01FF
    sta z:bg1ScrollY
    lda z:cameraY1
    sec
    sbc z:scrollBackDistance
    bcs @storeCameraUp
    adc z:layer1PixelHeight
@storeCameraUp:
    sta z:cameraY1
    rts

; Scrolls layer 2 horizontally by cameraStepX (sign-magnitude, at most 15): cameraX2 wrapped at
; layer2PixelWidth, bg2ScrollX mod 512. Does nothing while layer2Present is 0.
Camera_ScrollLayer2X:
    sep #$30
    .a8
    .i8
    lda z:layer2Present
    bne @present
    rts
@present:
    lda z:cameraStepX
    bmi @scrollLeft
    rep #$20
    .a16
    and #$000F
    pha
    clc
    adc z:cameraX2
    cmp z:layer2PixelWidth
    bcc @storeCamera
    sbc z:layer2PixelWidth
@storeCamera:
    sta z:cameraX2
    pla
    clc
    adc z:bg2ScrollX
    and #$01FF
    sta z:bg2ScrollX
    rts
@scrollLeft:
    rep #$20
    and #$000F
    sta z:scrollBackDistance
    lda z:bg2ScrollX
    sec
    sbc z:scrollBackDistance
    and #$01FF
    sta z:bg2ScrollX
    lda z:cameraX2
    sec
    sbc z:scrollBackDistance
    bcs @storeCameraLeft
    adc z:layer2PixelWidth
@storeCameraLeft:
    sta z:cameraX2
    rts

; Scrolls layer 2 vertically by cameraStepY (at most 15): cameraY2 wrapped at layer2PixelHeight,
; bg2ScrollY mod 512. Does nothing while layer2Present is 0.
Camera_ScrollLayer2Y:
    sep #$30
    .a8
    .i8
    lda z:layer2Present
    bne @present
    rts
@present:
    lda z:cameraStepY
    bmi @scrollUp
    rep #$20
    .a16
    and #$000F
    pha
    clc
    adc z:cameraY2
    cmp z:layer2PixelHeight
    bcc @storeCamera
    sbc z:layer2PixelHeight
@storeCamera:
    sta z:cameraY2
    pla
    clc
    adc z:bg2ScrollY
    and #$01FF
    sta z:bg2ScrollY
    rts
@scrollUp:
    rep #$20
    and #$000F
    sta z:scrollBackDistance
    lda z:bg2ScrollY
    sec
    sbc z:scrollBackDistance
    and #$01FF
    sta z:bg2ScrollY
    lda z:cameraY2
    sec
    sbc z:scrollBackDistance
    bcs @storeCameraUp
    adc z:layer2PixelHeight
@storeCameraUp:
    sta z:cameraY2
    rts
