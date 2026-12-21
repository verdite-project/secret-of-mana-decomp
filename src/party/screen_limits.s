; party/screen_limits.s
; C0:D962-C0:DA6E  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Move_TestLeaveScreenX, Move_CancelIfOtherLeavesX, Move_TestLeaveScreenY
.export Move_CancelIfOtherLeavesY

; Tests whether the x step takes the moving character past the scroll margin: new screen x >= $C8
; moving right, < $38 moving left (screen x = moveX + step - moveCameraX, wrapped).
; Out: carry set = past it, leaveStepX = minus the signed step; clear = not, leaveStepX = the step.
; Ends A 16-bit, X 8-bit.
Move_TestLeaveScreenX:
    sep #$30
    .a8
    .i8
    lda z:moveSpeedX
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @stepLeft
    sta z:leaveStepX
    adc z:moveX
    cmp z:layer1PixelWidth
    bcc @toScreen
    sbc z:layer1PixelWidth
    bra @toScreen
@stepLeft:
    eor #$FFFF
    inc a
    sta z:leaveStepX
    clc
    adc z:moveX
    bpl @toScreen
    clc
    adc z:layer1PixelWidth
@toScreen:
    sec
    sbc z:moveCameraX
    bcs @testMargin
    adc z:layer1PixelWidth
@testMargin:
    bit z:moveSpeedX-1                  ; 16-bit bit of $1D-$1E: N = moveSpeedX sign
    bmi @movingLeft
    cmp #$00C8
    bcs @leaves
    clc
    rts
@movingLeft:
    cmp #$0038
    bcc @leaves
    clc
    rts
@leaves:
    rep #$20
    lda z:leaveStepX
    eor #$FFFF
    inc a
    sta z:leaveStepX
    sec
    rts

; Zeroes moveSpeedX when shifting party character X by leaveStepX would put it outside screen x
; $38-$C7 (relative to moveCameraX). Inactive slots are skipped. In: X = actor (16-bit index).
Move_CancelIfOtherLeavesX:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @done
    bmi @done
    rep #$20
    .a16
    lda z:leaveStepX
    clc
    bpl @stepRight
    adc a:.loword(actors+Actor::xPos),x
    bpl @toScreen
    clc
    adc z:layer1PixelWidth
    bra @toScreen
@stepRight:
    adc a:.loword(actors+Actor::xPos),x
    cmp z:layer1PixelWidth
    bcc @toScreen
    sbc z:layer1PixelWidth
@toScreen:
    sec
    sbc z:moveCameraX
    bcs @testWindow
    adc z:layer1PixelWidth
@testWindow:
    cmp #$0038
    bcc @cancel
    cmp #$00C8
    bcs @cancel
@done:
    rts
@cancel:
    sep #$20
    .a8
    stz z:moveSpeedX
    rts

; Y version of Move_TestLeaveScreenX: margins $B0 moving down, $48 moving up; result in leaveStepY.
Move_TestLeaveScreenY:
    sep #$30
    .a8
    .i8
    lda z:moveSpeedY
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @stepUp
    sta z:leaveStepY
    adc z:moveY
    cmp z:layer1PixelHeight
    bcc @toScreen
    sbc z:layer1PixelHeight
    bra @toScreen
@stepUp:
    eor #$FFFF
    inc a
    sta z:leaveStepY
    clc
    adc z:moveY
    bpl @toScreen
    clc
    adc z:layer1PixelHeight
@toScreen:
    sec
    sbc z:moveCameraY
    bcs @testMargin
    adc z:layer1PixelHeight
@testMargin:
    bit z:moveSpeedY-1                  ; 16-bit bit of $1E-$1F: N = moveSpeedY sign
    bmi @movingUp
    cmp #$00B0
    bcs @leaves
    clc
    rts
@movingUp:
    cmp #$0048
    bcc @leaves
    clc
    rts
@leaves:
    rep #$20
    lda z:leaveStepY
    eor #$FFFF
    inc a
    sta z:leaveStepY
    sec
    rts

; Y version of Move_CancelIfOtherLeavesX: zeroes moveSpeedY outside screen y $48-$AF.
Move_CancelIfOtherLeavesY:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @done
    bmi @done
    rep #$20
    .a16
    lda z:leaveStepY
    clc
    bpl @stepDown
    adc a:.loword(actors+Actor::yPos),x
    bpl @toScreen
    clc
    adc z:layer1PixelHeight
    bra @toScreen
@stepDown:
    adc a:.loword(actors+Actor::yPos),x
    cmp z:layer1PixelHeight
    bcc @toScreen
    sbc z:layer1PixelHeight
@toScreen:
    sec
    sbc z:moveCameraY
    bcs @testWindow
    adc z:layer1PixelHeight
@testWindow:
    cmp #$0048
    bcc @cancel
    cmp #$00B0
    bcs @cancel
@done:
    rts
@cancel:
    sep #$20
    .a8
    stz z:moveSpeedY
    rts
