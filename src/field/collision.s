; field/collision.s
; C1:B93E-C1:BFE0  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Map_TestActorStep, PaletteAnim_Kind3StrayTarget

; Tests the move in moveX/moveY by moveSpeedX/Y (sign-magnitude, low nibble) against
; [moveLayerCells]/[moveTileProps] for actor moveActor. Destination tile at or above
; firstTriggerTile: blocks objects, AI-driven characters unless its properties bit 14, and
; player-driven ones while eventState or actionKind (not during mapChangeState). Property bit 12
; blocks objects and busy characters too; bit 3 = free (only tested when bit 12 is clear: with bit 12 set
; the and #$08 sees the zero busy test); else Map_TestStepByAxes.
; Out: carry set = blocked; X = moveActor. Entered with jsl (Actor_CheckTargetTile); D = $0000.
Map_TestActorStep:
    sep #$20
    .a8
    rep #$10
    .i16
    lda z:moveSpeedX
    cmp #$80
    rep #$20
    .a16
    and #$000F
    bcs @movingLeft
    clc
    adc z:moveX
    cmp z:layer1PixelWidth
    bcc @haveColumn
    sbc z:layer1PixelWidth
    bra @haveColumn
@movingLeft:
    eor #$FFFF
    sec
    adc z:moveX
    bpl @haveColumn
    clc
    adc z:layer1PixelWidth
@haveColumn:
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:stepTargetColumn
    sep #$20
    .a8
    lda z:moveSpeedY
    cmp #$80
    rep #$20
    .a16
    and #$000F
    bcs @movingUp
    clc
    adc z:moveY
    cmp z:layer1PixelHeight
    bcc @haveRow
    sbc z:layer1PixelHeight
    bra @haveRow
@movingUp:
    eor #$FFFF
    sec
    adc z:moveY
    bpl @haveRow
    clc
    adc z:layer1PixelHeight
@haveRow:
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:stepTargetColumn
    tay
    lda [moveLayerCells],y
    and #$00FF
    sta z:stepTargetTile
    asl a
    asl a
    tay
    sep #$20
    .a8
    ldx z:moveActor
    lda z:stepTargetTile
    cmp z:firstTriggerTile
    bcc @notTrigger
    cpx #3*.sizeof(Actor)
    bcs @blocked
    lda a:.loword(actors+Actor::controllerMask),x
    bne @controlled
    rep #$20
    .a16
    lda [moveTileProps],y
    bit #$4000
    bne @notTrigger
@blocked:
    sec
    rtl
@controlled:
    lda z:mapChangeState
    bne @notTrigger
    lda z:eventState
    ora a:.loword(actors+Actor::actionKind),x
    bne @blocked
@notTrigger:
    rep #$20
    lda [moveTileProps],y
    bit #$1000
    sep #$20
    .a8
    beq @testPassable
    cpx #3*.sizeof(Actor)
    bcs @blocked
    lda z:eventState
    ora a:.loword(actors+Actor::actionKind),x
    bne @blocked
@testPassable:
    and #$08
    beq @testAxes
    clc
    rtl
@testAxes:
    jsr Map_TestStepByAxes
    rtl

; Tests the horizontal part of the move: probe point x = moveX + moveSpeedX + half moveFootprint
; ahead, y = moveY + 4 + y speed (a negative sum, upward speed 5 or more, is masked to 7 bits and
; subtracted: the row 124-127 pixels up); Map_TestTileShapeHorizontal on that tile (stepTileX,
; stepCellProps, stepCellSubShape). Free: carry clear. Blocked on a retry (carry set on entry): carry
; set. Else by stepBlockShape: 0 or unknown -> moveSpeedX = 0; 8/9 -> slides along y (moveSpeedY =
; moveSpeedX, sign flipped for 9; moveSpeedX = 0) and retries Map_TestVerticalStep; slopes 5/7
; (moving right) or 4/6 (moving left) -> moveSpeedY = moveSpeedX (flipped for 6/7) and
; Map_TestDiagonalStep. Each deflection increments moveDeflectedX. Out: carry set = blocked; M/X widths restored (php/plp).
Map_TestHorizontalStep:
    php
    lda z:moveFootprint
    lsr a
    clc
    adc z:moveSpeedX
    .a8
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @probeLeft
    clc
    adc z:moveX
    cmp z:layer1PixelWidth
    bcc @haveProbeX
    sbc z:layer1PixelWidth
    bra @haveProbeX
@probeLeft:
    eor #$FFFF
    sec
    adc z:moveX
    bpl @haveProbeX
    clc
    adc z:layer1PixelWidth
@haveProbeX:
    sta z:stepProbeX
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:stepCellOffset
    sep #$20
    .a8
    lda z:moveSpeedY
    bpl @addProbeOffset
    eor #$7F
    inc a
@addProbeOffset:
    clc
    adc #$04
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @probeUp
    adc z:moveY
    cmp z:layer1PixelHeight
    bcc @haveProbeY
    sbc z:layer1PixelHeight
    bra @haveProbeY
@probeUp:
    eor #$FFFF
    sec
    adc z:moveY
    bpl @haveProbeY
    clc
    adc z:layer1PixelHeight
@haveProbeY:
    pha
    xba
    sep #$20
    .a8
    lda z:stepProbeX
    rep #$20
    .a16
    and #$0F0F
    sta z:stepTileX
    pla
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:stepCellOffset
    sta z:stepCellOffset
    tay
    lda [moveLayerCells],y
    and #$00FF
    asl a
    asl a
    tay
    sep #$20
    .a8
    lda [moveTileProps],y
    sta z:stepCellProps
    iny
    iny
    lda [moveTileProps],y
    sta z:stepCellSubShape
    and #$F0
    cmp #$10
    beq @testShape
    stz z:stepCellSubShape
@testShape:
    jsr Map_TestTileShapeHorizontal
    bcs @blocked
    plp
    clc
    rts
@blocked:
    plp
    bcs @returnBlocked
    lda z:stepBlockShape
    bne @deflect
@stopX:
    stz z:moveSpeedX
@returnBlocked:
    sec
    rts
@deflect:
    cmp #$08
    bcc @slope
    beq @shape8
    cmp #$09
    bne @stopX
    lda z:moveSpeedX
    eor #$80
@slideVertical:
    sta z:moveSpeedY
    stz z:moveSpeedX
    inc z:moveDeflectedX
    sec
    brl Map_TestVerticalStep
@shape8:
    lda z:moveSpeedX
    bra @slideVertical
@slope:
    bit z:moveSpeedX
    bmi @leftSlope
    cmp #$05
    bne @rightTestShape7
    lda z:moveSpeedX
    sta z:moveSpeedY
    inc z:moveDeflectedX
    brl Map_TestDiagonalStep
@rightTestShape7:
    cmp #$07
    bne @stopX
    lda z:moveSpeedX
    eor #$80
    sta z:moveSpeedY
    inc z:moveDeflectedX
    brl Map_TestDiagonalStep
@leftSlope:
    cmp #$04
    bne @leftTestShape6
    lda z:moveSpeedX
    sta z:moveSpeedY
    inc z:moveDeflectedX
    brl Map_TestDiagonalStep
@leftTestShape6:
    cmp #$06
    bne @stopX
    lda z:moveSpeedX
    eor #$80
    sta z:moveSpeedY
    inc z:moveDeflectedX
    brl Map_TestDiagonalStep

; Tests the vertical part of the move: probe y = moveY + moveSpeedY + 4 ahead, x = moveX + half
; moveFootprint + x speed; Map_TestTileShapeVertical on that tile. Free: carry clear. Blocked on a
; retry (carry set on entry): carry set. Else by stepBlockShape: 0 or unknown -> moveSpeedY = 0;
; 8/9 -> slides along x (moveSpeedX = moveSpeedY, flipped for 9) and retries
; Map_TestHorizontalStep; slopes 4/7 (moving down) or 5/6 (moving up) -> moveSpeedX = moveSpeedY
; (flipped for 6/7) and Map_TestDiagonalStep. Each deflection increments moveDeflectedY.
; Out: carry set = blocked; M/X widths restored (php/plp).
Map_TestVerticalStep:
    php
    lda z:moveSpeedY
    clc
    .a8
    adc #$04
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @probeUp
    clc
    adc z:moveY
    cmp z:layer1PixelHeight
    bcc @haveProbeY
    sbc z:layer1PixelHeight
    bra @haveProbeY
@probeUp:
    eor #$FFFF
    sec
    adc z:moveY
    bpl @haveProbeY
    clc
    adc z:layer1PixelHeight
@haveProbeY:
    sta z:stepProbeY
    and #$0FF0
    asl a
    asl a
    asl a
    sta z:stepCellOffset
    sep #$20
    .a8
    lda z:moveSpeedX
    bpl @storeSpeedX
    eor #$7F
    inc a
@storeSpeedX:
    sta z:stepSpeedXSigned
    lda z:moveFootprint
    lsr a
    clc
    adc z:stepSpeedXSigned
    bpl @probeRight
    rep #$20
    .a16
    ora #$FF00
    clc
    adc z:moveX
    bpl @haveProbeX
    clc
    adc z:layer1PixelWidth
    bra @haveProbeX
@probeRight:
    rep #$20
    and #$007F
    clc
    adc z:moveX
    cmp z:layer1PixelWidth
    bcc @haveProbeX
    sbc z:layer1PixelWidth
@haveProbeX:
    pha
    xba
    sep #$20
    .a8
    lda z:stepProbeY
    rep #$20
    .a16
    xba
    and #$0F0F
    sta z:stepTileX
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    and #$007F
    ora z:stepCellOffset
    sta z:stepCellOffset
    tay
    lda [moveLayerCells],y
    and #$00FF
    asl a
    asl a
    tay
    sep #$20
    .a8
    lda [moveTileProps],y
    sta z:stepCellProps
    iny
    iny
    lda [moveTileProps],y
    sta z:stepCellSubShape
    and #$F0
    cmp #$10
    beq @testShape
    stz z:stepCellSubShape
@testShape:
    jsr Map_TestTileShapeVertical
    bcs @blocked
    plp
    clc
    rts
@blocked:
    plp
    bcs @returnBlocked
    lda z:stepBlockShape
    bne @deflect
@stopY:
    stz z:moveSpeedY
@returnBlocked:
    sec
    rts
@deflect:
    cmp #$08
    bcc @slope
    beq @shape8
    cmp #$09
    bne @stopY
    lda z:moveSpeedY
    eor #$80
@slideHorizontal:
    sta z:moveSpeedX
    stz z:moveSpeedY
    inc z:moveDeflectedY
    sec
    brl Map_TestHorizontalStep
@shape8:
    lda z:moveSpeedY
    bra @slideHorizontal
@slope:
    bit z:moveSpeedY
    bmi @upSlope
    cmp #$04
    bne @downTestShape7
    lda z:moveSpeedY
    sta z:moveSpeedX
    inc z:moveDeflectedY
    brl Map_TestDiagonalStep
@downTestShape7:
    cmp #$07
    bne @stopY
    lda z:moveSpeedY
    eor #$80
    sta z:moveSpeedX
    inc z:moveDeflectedY
    brl Map_TestDiagonalStep
@upSlope:
    cmp #$05
    bne @upTestShape6
    lda z:moveSpeedY
    sta z:moveSpeedX
    inc z:moveDeflectedY
    brl Map_TestDiagonalStep
@upTestShape6:
    cmp #$06
    bne @stopY
    lda z:moveSpeedY
    eor #$80
    sta z:moveSpeedX
    inc z:moveDeflectedY
    brl Map_TestDiagonalStep

; Dispatches the map test by moveSpeedX/Y: none -> carry set (treated as blocked); only y ->
; Map_TestVerticalStep; only x -> Map_TestHorizontalStep (both entered with carry clear, so they may
; deflect); both -> falls into Map_TestDiagonalStep.
Map_TestStepByAxes:
    sep #$20
    .a8
    lda z:moveSpeedX
    bne @movingX
    lda z:moveSpeedY
    beq @notMoving
    clc
    brl Map_TestVerticalStep
@notMoving:
    sec
    rts
@movingX:
    lda z:moveSpeedY
    bne Map_TestDiagonalStep
    clc
    brl Map_TestHorizontalStep

; Diagonal move: horizontal then vertical test (carry set: no deflection); both free -> carry
; clear. Else tries x alone (moveSpeedY = 0) and then y alone (moveSpeedX = 0); the first that is free
; returns carry clear with the other speed left at 0. Both blocked: both speeds 0, carry set.
Map_TestDiagonalStep:
    sec
    jsr Map_TestHorizontalStep
    bcs @tryHorizontalOnly
    sec
    jsr Map_TestVerticalStep
    bcs @tryHorizontalOnly
    rts
@tryHorizontalOnly:
    lda z:moveSpeedY
    pha
    stz z:moveSpeedY
    sec
    jsr Map_TestHorizontalStep
    bcs @tryVerticalOnly
    pla
    rts
@tryVerticalOnly:
    pla
    sta z:moveSpeedY
    lda z:moveSpeedX
    pha
    stz z:moveSpeedX
    sec
    jsr Map_TestVerticalStep
    bcs @bothBlocked
    pla
    rts
@bothBlocked:
    pla
    stz z:moveSpeedX
    stz z:moveSpeedY
    sec
    rts

; Not referenced: horizontal then vertical test without deflection (carry set on entry).
; Out: carry set = blocked.
Unused_Map_TestStepBothAxes:
    sec
    jsr Map_TestHorizontalStep
    bcs @done
    sec
    jsr Map_TestVerticalStep
@done:
    rts

; Collision shape test for a vertical step (from Map_TestVerticalStep): checks the probe tile
; (stepTileX/Y, stepCellProps, stepCellSubShape) and, while the moveFootprint span reaches past
; its left edge, the cells to the left. Layer walls (shape 3, or 1/2 opposite moveLayerFlags) block;
; moving straight up/down near a wall corner (x < 8 here, >= 8 in the left cell) gives
; stepBlockShape 8/9 for a slide (probe tile: 9 down, 8 up; left cell: the reverse); slope sub-shapes
; 4-7 set stepBlockShape = the shape and block by comparing x and y in the tile (in a left cell 5 and 7
; block outright, keeping a slide shape already set). Out: carry set = blocked, stepBlockShape (0 = plain stop).
Map_TestTileShapeVertical:
    sep #$20
    .a8
    lda z:moveFootprint
    sta z:stepSpanLeft
    stz z:stepBlockShape
    lda z:stepCellProps
    and #$07
    beq @testSubShape
    cmp #$04
    bcs @testSubShape
    cmp #$03
    beq @layerWall
    eor z:moveLayerFlags
    and #$03
    cmp #$03
    beq @layerWall
@testSubShape:
    lda z:stepCellSubShape
    and #$07
    bne @subShape4
    lda z:stepTileX
    sec
    sbc z:stepSpanLeft
    bpl @free
    brl @intoLeftCell
@free:
    clc
    rts
@blocked:
    sec
    rts
@layerWall:
    lda z:moveSpeedX
    bne @blocked
    lda z:stepTileX
    cmp #$08
    bcs @blocked
    lda #$09
    bit z:moveSpeedY
    bpl @storeWallShape
    lda #$08
@storeWallShape:
    sta z:stepBlockShape
    lda z:stepTileX
    sec
    sbc z:stepSpanLeft
    brl @intoLeftCell
@subShape4:
    cmp #$04
    bne @subShape5
    lda z:stepTileX
    cmp z:stepTileY
    bcs @testShape4Span
@setShape4:
    lda #$04
    sta z:stepBlockShape
    sec
    rts
@testShape4Span:
    beq @setShape4
    sbc z:stepSpanLeft
    bmi @setShape4
    cmp z:stepTileY
    beq @setShape4
    bcc @setShape4
    clc
    rts
@subShape5:
    cmp #$05
    bne @subShape6
    bit z:moveSpeedY
    bmi @testShape5
    lda z:moveSpeedX
    bne @testShape5
    lda z:stepTileX
    cmp #$02
    bcc @passShape5
@testShape5:
    lda z:stepTileX
    cmp z:stepTileY
    bcc @testShape5Span
    lda #$05
    sta z:stepBlockShape
    sec
    rts
@testShape5Span:
    sec
    sbc z:stepSpanLeft
    bmi @intoLeftCell
@passShape5:
    clc
    rts
@subShape6:
    cmp #$06
    bne @subShape7
    lda z:stepTileX
    eor #$0F
    cmp z:stepTileY
    bcc @testShape6Span
@setShape6:
    lda #$06
    sta z:stepBlockShape
    sec
    rts
@testShape6Span:
    lda z:stepTileX
    sec
    sbc z:stepSpanLeft
    bmi @setShape6
    eor #$0F
    cmp z:stepTileY
    bcs @setShape6
    clc
    rts
@subShape7:
    cmp #$07
    bne @noShape
    bit z:moveSpeedY
    bpl @testShape7
    lda z:moveSpeedX
    bne @testShape7
    lda z:stepTileX
    cmp #$02
    bcc @passShape7
@testShape7:
    lda z:stepTileX
    eor #$0F
    cmp z:stepTileY
    bcs @testShape7Span
@setShape7:
    lda #$07
    sta z:stepBlockShape
    sec
    rts
@testShape7Span:
    beq @setShape7
    lda z:stepTileX
    sec
    sbc z:stepSpanLeft
    bmi @intoLeftCell
@passShape7:
    clc
    rts
@noShape:
    clc
    rts
@intoLeftCell:
    eor #$FF
    inc a
@leftCellLoop:
    sta z:stepSpanLeft
    lda #$0F
    sta z:stepTileX
    lda z:stepCellOffset
    and #$7F
    dec a
    bpl @keepRowBit
    lda z:layer1Width
    dec a
@keepRowBit:
    bit z:stepCellOffset
    bpl @storeLeftCell
    ora #$80
@storeLeftCell:
    sta z:stepCellOffset
    ldy z:stepCellOffset
    lda [moveLayerCells],y
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    tay
    sep #$20
    .a8
    lda [moveTileProps],y
    sta z:stepCellProps
    iny
    iny
    lda [moveTileProps],y
    sta z:stepCellSubShape
    and #$F0
    cmp #$10
    beq @testLeftWall
    stz z:stepCellSubShape
@testLeftWall:
    lda z:stepCellProps
    and #$07
    beq @testLeftSubShape
    cmp #$04
    bcs @testLeftSubShape
    cmp #$03
    beq @leftWall
    eor z:moveLayerFlags
    and #$03
    cmp #$03
    beq @leftWall
@testLeftSubShape:
    lda z:stepCellSubShape
    and #$07
    bne @leftSubShape4
    lda z:stepSpanLeft
    sec
    sbc #$10
    bpl @leftCellLoop
    lda z:stepBlockShape
    bne @blockedKeepShape
    clc
    rts
@blockedNoShape:
    stz z:stepBlockShape
@blockedKeepShape:
    sec
    rts
@leftWall:
    lda z:moveSpeedX
    bne @blockedNoShape
    lda z:stepBlockShape
    bne @blockedNoShape
    lda z:stepTileX
    sec
    sbc z:stepSpanLeft
    bmi @blockedNoShape
    cmp #$08
    bcc @blockedNoShape
    lda #$08
    bit z:moveSpeedY
    bpl @storeLeftWallShape
    lda #$09
@storeLeftWallShape:
    sta z:stepBlockShape
    sec
    rts
@leftSubShape4:
    cmp #$04
    bne @leftSubShape5
    lda z:stepTileX
    sec
    sbc z:stepSpanLeft
    bpl @leftTestShape4
@leftSetShape4:
    lda #$04
    sta z:stepBlockShape
    sec
    rts
@leftTestShape4:
    sta z:stepTileX
    bit z:moveSpeedY
    bpl @leftCompareShape4
    lda z:moveSpeedX
    bne @leftCompareShape4
    lda z:stepTileX
    cmp #$0E
    bcs @leftPassShape4
@leftCompareShape4:
    lda z:stepTileX
    cmp z:stepTileY
    beq @leftSetShape4
    bcc @leftSetShape4
@leftPassShape4:
    clc
    rts
@leftSubShape5:
    cmp #$05
    bne @leftSubShape6
    lda z:stepBlockShape
    cmp #$08
    bcs @leftBlocked5
    lda #$05
    sta z:stepBlockShape
@leftBlocked5:
    sec
    rts
@leftSubShape6:
    cmp #$06
    bne @leftSubShape7
    lda z:stepTileX
    sec
    sbc z:stepSpanLeft
    bpl @leftTestShape6
@leftSetShape6:
    lda #$06
    sta z:stepBlockShape
    sec
    rts
@leftTestShape6:
    sta z:stepTileX
    bit z:moveSpeedY
    bpl @leftCompareShape6
    lda z:moveSpeedX
    bne @leftCompareShape6
    lda z:stepTileX
    cmp #$0E
    bcs @leftPassShape6
@leftCompareShape6:
    lda z:stepTileX
    eor #$0F
    cmp z:stepTileY
    bcs @leftSetShape6
@leftPassShape6:
    clc
    rts
@leftSubShape7:
    cmp #$07
    bne @leftNoShape
    lda z:stepBlockShape
    cmp #$08
    bcs @leftBlocked7
    lda #$07
    sta z:stepBlockShape
@leftBlocked7:
    sec
    rts
@leftNoShape:
    clc
    rts

; Collision shape test for a horizontal step (from Map_TestHorizontalStep): as
; Map_TestTileShapeVertical with the axes swapped: an 8-pixel span checked upward from stepTileY
; into the cells above; wall corners give stepBlockShape 8/9, slopes 4-7 their shape.
; Out: carry set = blocked, stepBlockShape (0 = plain stop).
Map_TestTileShapeHorizontal:
    sep #$20
    .a8
    lda #$08
    sta z:stepSpanLeft
    stz z:stepBlockShape
    lda z:stepCellProps
    and #$07
    beq @testSubShape
    cmp #$04
    bcs @testSubShape
    cmp #$03
    beq @layerWall
    eor z:moveLayerFlags
    and #$03
    cmp #$03
    beq @layerWall
@testSubShape:
    lda z:stepCellSubShape
    and #$07
    bne @subShape4
    lda z:stepTileY
    sec
    sbc z:stepSpanLeft
    bpl @free
@jumpUpperCell:
    brl @intoUpperCell
@free:
    clc
    rts
@blocked:
    sec
    rts
@layerWall:
    lda z:moveSpeedY
    bne @blocked
    lda z:stepTileY
    cmp #$08
    bcs @blocked
    lda #$09
    bit z:moveSpeedX
    bpl @storeWallShape
    lda #$08
@storeWallShape:
    sta z:stepBlockShape
    lda z:stepTileY
    sec
    sbc z:stepSpanLeft
    bmi @jumpUpperCell
    sec
    rts
@subShape4:
    cmp #$04
    bne @subShape5
    bit z:moveSpeedX
    bmi @testShape4
    lda z:moveSpeedY
    bne @testShape4
    lda z:stepTileY
    cmp #$04
    bcc @passShape4
@testShape4:
    lda z:stepTileY
    cmp z:stepTileX
    bcc @testShape4Span
    lda #$04
    sta z:stepBlockShape
    sec
    rts
@testShape4Span:
    sec
    sbc z:stepSpanLeft
    bmi @intoUpperCell
@passShape4:
    clc
    rts
@subShape5:
    cmp #$05
    bne @subShape6
    lda z:stepTileY
    cmp z:stepTileX
    bcs @testShape5Span
@setShape5:
    lda #$05
    sta z:stepBlockShape
    sec
    rts
@testShape5Span:
    beq @setShape5
    sec
    sbc z:stepSpanLeft
    bmi @setShape5
    cmp z:stepTileX
    bcc @setShape5
    beq @setShape5
    clc
    rts
@subShape6:
    cmp #$06
    bne @subShape7
    lda z:stepTileX
    eor #$0F
    cmp z:stepTileY
    bcc @testShape6Span
@setShape6:
    lda #$06
    sta z:stepBlockShape
    sec
    rts
@testShape6Span:
    lda z:stepTileY
    sec
    sbc z:stepSpanLeft
    bmi @setShape6
    eor #$0F
    cmp z:stepTileX
    bcs @setShape6
    clc
    rts
@subShape7:
    cmp #$07
    bne @noShape
    bit z:moveSpeedX
    bpl @testShape7
    lda z:moveSpeedY
    bne @testShape7
    lda z:stepTileY
    cmp #$04
    bcc @passShape7
@testShape7:
    lda z:stepTileX
    eor #$0F
    cmp z:stepTileY
    bcs @testShape7Span
@setShape7:
    lda #$07
    sta z:stepBlockShape
    sec
    rts
@testShape7Span:
    beq @setShape7
    lda z:stepTileY
    sec
    sbc z:stepSpanLeft
    bmi @intoUpperCell
@passShape7:
    clc
    rts
@noShape:
    clc
    rts
@intoUpperCell:
    eor #$FF
    inc a
    sta z:stepSpanLeft
    lda #$0F

; Not an entry point. PaletteAnim_SetupEntry kind 3 reads 15 words from this address as colours
; (it sets bank $01 where bank $C2 was probably meant; see docs/original-bugs.md). The label only keeps
; that operand pointing at the same bytes when the code moves.
PaletteAnim_Kind3StrayTarget:
    sta z:stepTileY
    lda z:stepCellOffset+1
    asl z:stepCellOffset
    rol a
    .a8
    and #$7F
    dec a
    bpl @storeUpperCell
    lda z:layer1Height
    dec a
@storeUpperCell:
    lsr a
    sta z:stepCellOffset+1
    ror z:stepCellOffset
    ldy z:stepCellOffset
    lda [moveLayerCells],y
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    tay
    sep #$20
    .a8
    lda [moveTileProps],y
    sta z:stepCellProps
    iny
    iny
    lda [moveTileProps],y
    sta z:stepCellSubShape
    and #$F0
    cmp #$10
    beq @testUpperWall
    stz z:stepCellSubShape
@testUpperWall:
    lda z:stepCellProps
    and #$07
    beq @testUpperSubShape
    cmp #$04
    bcs @testUpperSubShape
    cmp #$03
    beq @upperWall
    eor z:moveLayerFlags
    and #$03
    cmp #$03
    beq @upperWall
@testUpperSubShape:
    lda z:stepCellSubShape
    and #$07
    bne @upperSubShape4
    lda z:stepBlockShape
    bne @blockedKeepShape
    clc
    rts
@blockedNoShape:
    stz z:stepBlockShape
@blockedKeepShape:
    sec
    rts
@upperWall:
    lda z:moveSpeedY
    bne @blockedNoShape
    lda z:stepBlockShape
    bne @blockedNoShape
    lda z:stepTileY
    sec
    sbc z:stepSpanLeft
    cmp #$08
    bcc @blockedNoShape
    lda #$08
    bit z:moveSpeedX
    bpl @storeUpperWallShape
    lda #$09
@storeUpperWallShape:
    sta z:stepBlockShape
    sec
    rts
@upperSubShape4:
    cmp #$04
    bne @upperSubShape5
    lda z:stepBlockShape
    cmp #$08
    bcs @upperBlocked4
    lda #$04
    sta z:stepBlockShape
@upperBlocked4:
    sec
    rts
@upperSubShape5:
    cmp #$05
    bne @upperSubShape6
    bit z:moveSpeedX
    bpl @upperTestShape5
    lda z:moveSpeedY
    bne @upperTestShape5
    lda z:stepTileY
    cmp #$0C
    bcs @upperPassShape5
@upperTestShape5:
    lda z:stepTileY
    sec
    sbc z:stepSpanLeft
    cmp z:stepTileX
    bcs @upperCompareShape5
@upperSetShape5:
    lda #$05
    sta z:stepBlockShape
    sec
    rts
@upperCompareShape5:
    beq @upperSetShape5
@upperPassShape5:
    clc
    rts
@upperSubShape6:
    cmp #$06
    bne @upperSubShape7
    bit z:moveSpeedX
    bmi @upperTestShape6
    lda z:moveSpeedY
    bne @upperTestShape6
    lda z:stepTileY
    cmp #$0C
    bcs @upperPassShape6
@upperTestShape6:
    lda z:stepTileY
    sec
    sbc z:stepSpanLeft
    eor #$0F
    cmp z:stepTileX
    bcc @upperPassShape6
    lda #$06
    sta z:stepBlockShape
    sec
    rts
@upperPassShape6:
    clc
    rts
@upperSubShape7:
    cmp #$07
    bne @upperNoShape
    lda z:stepBlockShape
    cmp #$08
    bcs @upperBlocked7
    lda #$07
    sta z:stepBlockShape
@upperBlocked7:
    sec
    rts
@upperNoShape:
    clc
    rts
