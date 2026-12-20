; engine/engine_c1b93e.s
; C1:B93E-C1:C8A9  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Map_TestActorStep, TileAnim2_Update, TileAnim2_BuildWideFrames, Gfx_ExpandTilesWithColorSet
.export Gfx_ExpandTilesForActor

; Tests whether actor X can make this frame's move against the map collision
; layer; splits it into horizontal, vertical or diagonal tests.
; In: X = actor. Out: carry set = blocked. Entered with jsl; D = $0000.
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
    cpx #$0600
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
    cpx #$0600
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

; Tests a horizontal step against the tiles at the leading edge.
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

; Tests a vertical step against the tiles at the leading edge.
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

; Tests a step by both axes in turn.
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

; Tests a diagonal step.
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

; Not referenced: tests a horizontal then a vertical step (carry set = blocked).
Unused_Map_TestStepBothAxes:
    sec
    jsr Map_TestHorizontalStep
    bcs @done
    sec
    jsr Map_TestVerticalStep
@done:
    rts

; Tests a tile's collision shape (slopes, half tiles) for a vertical step.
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

; Tests a tile's collision shape for a horizontal step.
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
    sta z:stepTileY
    lda z:stepCellOffset+1
    asl z:stepCellOffset
    rol a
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

; Per-frame update of the generated tile animations: steps each record (7F:8200).
; Entered with jsl.
TileAnim2_Update:
    sep #$30
    .a8
    .i8
    lda z:tileAnim2Count
    bne @active
    rtl
@active:
    and #$0F
    sta z:tileAnimUpdateLeft
    phb
    lda #$7F
    sta z:ram_7E0004
    pha
    plb
    stz z:tileAnimUpdateRecord
@nextRecord:
    sep #$30
    ldx z:tileAnimUpdateRecord
    lda #$00
    sta a:.loword(tileAnim2Records+TileAnim2Record::uploadPending),x
    dec a:.loword(tileAnim2Records+TileAnim2Record::delayCounter),x
    bpl @advanceRecord
    lda a:.loword(tileAnim2Records+TileAnim2Record::delay),x
    sta a:.loword(tileAnim2Records+TileAnim2Record::delayCounter),x
    inc a:.loword(tileAnim2Records+TileAnim2Record::uploadPending),x
    ldy a:.loword(tileAnim2Records+TileAnim2Record::mode),x
    jsr TileAnim2_StepRecord
    sep #$30
@advanceRecord:
    lda z:tileAnimUpdateRecord
    clc
    adc #$10
    sta z:tileAnimUpdateRecord
    dec z:tileAnimUpdateLeft
    bne @nextRecord
    plb
    lda z:tileAnim2Count
    ora #$80
    sta z:tileAnim2Count
    rtl

; Steps one generated animation record: counts down, copies the next frame.
TileAnim2_StepRecord:
    rep #$20
    .a16
    .i8
    cpy #$02
    bcs @modes2And3
@advanceShiftFrame:
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0020
    and #$01E0
@storeFrameOffset:
    sta a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc a:.loword(tileAnim2Records+TileAnim2Record::framesAddr),x
    sta a:.loword(tileAnim2Records+TileAnim2Record::uploadSource),x
    lda a:.loword(tileAnim2Records+TileAnim2Record::vramAddr),x
    sta a:.loword(tileAnim2Records+TileAnim2Record::uploadVram),x
    rts
@modes2And3:
    cpy #$04
    bcs @modesFrom4
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0002
    pha
    and #$0010
    sta z:tileAnimRowSkip
    pla
    adc z:tileAnimRowSkip
    and #$00FF
    sta a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    pha
    adc a:.loword(tileAnim2Records+TileAnim2Record::framesAddr),x
    sta z:tileAnimFramePtr
    ldy #$00
    lda (tileAnimFramePtr),y
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::data0),x
    ldy #$10
    lda (tileAnimFramePtr),y
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::data1),x
    pla
    and #$000F
    lsr a
    clc
    adc a:.loword(tileAnim2Records+TileAnim2Record::vramAddr),x
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::vram0),x
    ora #$0008
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::vram1),x
    rts
@modesFrom4:
    cpy #$05
    bcs @modesFrom5
@advanceWaveFrame:
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0040
    and #$03C0
    jmp @storeFrameOffset
@modesFrom5:
    cpy #$06
    bcs @modesFrom6
    bra @advanceWaveFrame
@modesFrom6:
    cpy #$08
    bcs @modesFrom8
    jmp @advanceShiftFrame
@modesFrom8:
    cpy #$0A
    bcs @modesFrom10
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0040
    and #$07C0
@storeWideOffset:
    sta a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc a:.loword(tileAnim2Records+TileAnim2Record::framesAddr),x
    sta a:.loword(tileAnim2Records+TileAnim2Record::uploadSource),x
    lda a:.loword(tileAnim2Records+TileAnim2Record::vramAddr),x
    sta a:.loword(tileAnim2Records+TileAnim2Record::uploadVram),x
    rts
@modesFrom10:
    cpy #$0C
    bcs @modesFrom12
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0002
    pha
    and #$0010
    beq @mode10RowSkip
    ora #$0020
@mode10RowSkip:
    sta z:tileAnimRowSkip
    pla
    adc z:tileAnimRowSkip
    and #$03FF
@uploadWideWords:
    sta a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    pha
    adc a:.loword(tileAnim2Records+TileAnim2Record::framesAddr),x
    sta z:tileAnimFramePtr
    ldy #$00
    lda (tileAnimFramePtr),y
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::data0),x
    ldy #$10
    lda (tileAnimFramePtr),y
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::data1),x
    ldy #$20
    lda (tileAnimFramePtr),y
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::data2),x
    ldy #$30
    lda (tileAnimFramePtr),y
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::data3),x
    pla
    and #$000F
    lsr a
    clc
    adc a:.loword(tileAnim2Records+TileAnim2Record::vramAddr),x
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::vram0),x
    ora #$0008
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::vram1),x
    eor #$0018
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::vram2),x
    ora #$0008
    sta a:.loword(tileAnim2WordUploads+TileAnim2WordUpload::vram3),x
    rts
@modesFrom12:
    cpy #$0D
    bcs @modesFrom13
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0040
    and #$00FF
    jmp @storeWideOffset
@modesFrom13:
    cpy #$0E
    bcs @modesFrom14
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0002
    pha
    and #$0010
    beq @mode13RowSkip
    ora #$0020
@mode13RowSkip:
    sta z:tileAnimRowSkip
    pla
    adc z:tileAnimRowSkip
    and #$007F
    jmp @uploadWideWords
@modesFrom14:
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0040
    and #$03C0
    jmp @storeWideOffset

; Wide frames: shift the rows left.
TileAnim2_BuildWideRowsLeft:
    sep #$30
    .a8
    .i8
    ldx #$0F
@shiftLoop:
    jsr TileAnim2_WideShiftEvenRowsLeft
    jsr TileAnim2_WideShiftOddRowsLeft
    dex
    bne @shiftLoop
    jsr TileAnim2_WideShiftEvenRowsLeft
    jmp TileAnim2_NextWideFrame

; Wide frames: shift the rows right.
TileAnim2_BuildWideRowsRight:
    sep #$30
    .a8
    .i8
    ldx #$0F
@shiftLoop:
    jsr TileAnim2_WideShiftEvenRowsRight
    jsr TileAnim2_WideShiftOddRowsRight
    dex
    bne @shiftLoop
    jsr TileAnim2_WideShiftEvenRowsRight
    jmp TileAnim2_NextWideFrame

; Wide frames: shift every row left.
TileAnim2_BuildWideLeft:
    sep #$30
    .a8
    .i8
    ldx #$0F
@shiftLoop:
    jsr TileAnim2_WideShiftLeft
    dex
    bne @shiftLoop
    jmp TileAnim2_NextWideFrame

; Wide frames: shift every row right. Note: the loop (jsr C1:C357 / bne) has no
; dex; the count must come from the called routine.
TileAnim2_BuildWideRight:
    sep #$30
    .a8
    .i8
    ldx #$0F
@shiftLoop:
    jsr TileAnim2_WideShiftRight
    bne @shiftLoop
    jmp TileAnim2_NextWideFrame

; Builds the frames of a 16px (two-tile) generated animation.
TileAnim2_BuildWideFrames:
    .a8
    cmp #$0C
    bcs @modesFrom12
    cmp #$08
    beq TileAnim2_BuildWideRowsLeft
    cmp #$09
    beq TileAnim2_BuildWideRowsRight
    cmp #$0A
    beq TileAnim2_BuildWideLeft
    bra TileAnim2_BuildWideRight
@modesFrom12:
    beq @mode12
    cmp #$0D
    beq @mode13
    cmp #$0E
    beq @mode14
    bra @mode15
@mode12:
    sep #$30
    .i8
    jsr TileAnim2_MirrorWideEvenRows
    jsr TileAnim2_MirrorWideOddRows
    jsr TileAnim2_MirrorWideEvenRows
    jmp TileAnim2_NextWideFrame
@mode13:
    sep #$30
    jsr TileAnim2_MirrorWide
    jmp TileAnim2_NextWideFrame
@mode14:
    sep #$30
    ldx #$0F
@shiftUpLoop:
    jsr TileAnim2_WideShiftColumnsUp
    dex
    bne @shiftUpLoop
    jmp TileAnim2_NextWideFrame
@mode15:
    sep #$30
    ldx #$0F
@shiftDownLoop:
    jsr TileAnim2_WideShiftColumnsDown
    dex
    bne @shiftDownLoop
    jmp TileAnim2_NextWideFrame

; Wide: shifts the even rows left.
TileAnim2_WideShiftEvenRowsLeft:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$00
@rowPairLoop:
    lda (tileAnimSrcFrame),y
    cmp #$80
    lda (wideSrcRight),y
    rol a
    sta (wideDstRight),y
    lda (tileAnimSrcFrame),y
    rol a
    sta (tileAnimDstFrame),y
    iny
    lda (tileAnimSrcFrame),y
    cmp #$80
    lda (wideSrcRight),y
    rol a
    sta (wideDstRight),y
    lda (tileAnimSrcFrame),y
    rol a
    sta (tileAnimDstFrame),y
    iny
    rep #$20
    .a16
    lda (tileAnimSrcFrame),y
    sta (tileAnimDstFrame),y
    lda (wideSrcRight),y
    sta (wideDstRight),y
    sep #$20
    .a8
    iny
    iny
    cpy #$20
    bcc @rowPairLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Wide: shifts the even rows of a two-tile frame one pixel right (carry passes between the tiles).
TileAnim2_WideShiftEvenRowsRight:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$00
@rowPairLoop:
    lda (wideSrcRight),y
    pha
    lsr a
    lda (tileAnimSrcFrame),y
    ror a
    sta (tileAnimDstFrame),y
    pla
    ror a
    sta (wideDstRight),y
    iny
    lda (wideSrcRight),y
    pha
    lsr a
    lda (tileAnimSrcFrame),y
    ror a
    sta (tileAnimDstFrame),y
    pla
    ror a
    sta (wideDstRight),y
    iny
    rep #$20
    .a16
    lda (tileAnimSrcFrame),y
    sta (tileAnimDstFrame),y
    lda (wideSrcRight),y
    sta (wideDstRight),y
    sep #$20
    .a8
    iny
    iny
    cpy #$20
    bcc @rowPairLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Wide: shifts the odd rows left (even rows copied).
TileAnim2_WideShiftOddRowsLeft:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$00
@rowPairLoop:
    rep #$20
    .a16
    lda (tileAnimSrcFrame),y
    sta (tileAnimDstFrame),y
    lda (wideSrcRight),y
    sta (wideDstRight),y
    sep #$20
    .a8
    iny
    iny
    lda (tileAnimSrcFrame),y
    cmp #$80
    lda (wideSrcRight),y
    rol a
    sta (wideDstRight),y
    lda (tileAnimSrcFrame),y
    rol a
    sta (tileAnimDstFrame),y
    iny
    lda (tileAnimSrcFrame),y
    cmp #$80
    lda (wideSrcRight),y
    rol a
    sta (wideDstRight),y
    lda (tileAnimSrcFrame),y
    rol a
    sta (tileAnimDstFrame),y
    iny
    cpy #$20
    bcc @rowPairLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Wide: shifts the odd rows right.
TileAnim2_WideShiftOddRowsRight:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$00
@rowPairLoop:
    rep #$20
    .a16
    lda (tileAnimSrcFrame),y
    sta (tileAnimDstFrame),y
    lda (wideSrcRight),y
    sta (wideDstRight),y
    sep #$20
    .a8
    iny
    iny
    lda (wideSrcRight),y
    pha
    lsr a
    lda (tileAnimSrcFrame),y
    ror a
    sta (tileAnimDstFrame),y
    pla
    ror a
    sta (wideDstRight),y
    iny
    lda (wideSrcRight),y
    pha
    lsr a
    lda (tileAnimSrcFrame),y
    ror a
    sta (tileAnimDstFrame),y
    pla
    ror a
    sta (wideDstRight),y
    iny
    cpy #$20
    bcc @rowPairLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Wide: shifts every row left.
TileAnim2_WideShiftLeft:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$1F
@byteLoop:
    lda (tileAnimSrcFrame),y
    cmp #$80
    lda (wideSrcRight),y
    rol a
    sta (wideDstRight),y
    lda (tileAnimSrcFrame),y
    rol a
    sta (tileAnimDstFrame),y
    dey
    bpl @byteLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Wide: shifts every row right.
TileAnim2_WideShiftRight:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$1F
@byteLoop:
    lda (wideSrcRight),y
    pha
    lsr a
    lda (tileAnimSrcFrame),y
    ror a
    sta (tileAnimDstFrame),y
    pla
    ror a
    sta (wideDstRight),y
    dey
    bpl @byteLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Wide: mirrors the even rows.
TileAnim2_MirrorWideEvenRows:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$00
@rowPairLoop:
    lda (tileAnimSrcFrame),y
    xba
    lda (wideSrcRight),y
    jsr TileAnim2_ReverseBits16
    sta (wideDstRight),y
    xba
    sta (tileAnimDstFrame),y
    iny
    lda (tileAnimSrcFrame),y
    xba
    lda (wideSrcRight),y
    jsr TileAnim2_ReverseBits16
    sta (wideDstRight),y
    xba
    sta (tileAnimDstFrame),y
    iny
    rep #$20
    .a16
    lda (tileAnimSrcFrame),y
    sta (tileAnimDstFrame),y
    lda (wideSrcRight),y
    sta (wideDstRight),y
    sep #$20
    .a8
    iny
    iny
    cpy #$20
    bcc @rowPairLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Wide: mirrors the odd rows.
TileAnim2_MirrorWideOddRows:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$00
@rowPairLoop:
    rep #$20
    .a16
    lda (tileAnimSrcFrame),y
    sta (tileAnimDstFrame),y
    lda (wideSrcRight),y
    sta (wideDstRight),y
    sep #$20
    .a8
    iny
    iny
    lda (tileAnimSrcFrame),y
    xba
    lda (wideSrcRight),y
    jsr TileAnim2_ReverseBits16
    sta (wideDstRight),y
    xba
    sta (tileAnimDstFrame),y
    iny
    lda (tileAnimSrcFrame),y
    xba
    lda (wideSrcRight),y
    jsr TileAnim2_ReverseBits16
    sta (wideDstRight),y
    xba
    sta (tileAnimDstFrame),y
    iny
    cpy #$20
    bcc @rowPairLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Wide: mirrors the frame.
TileAnim2_MirrorWide:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    sep #$30
    .a8
    .i8
    ldy #$1F
@byteLoop:
    lda (tileAnimSrcFrame),y
    xba
    lda (wideSrcRight),y
    jsr TileAnim2_ReverseBits16
    sta (wideDstRight),y
    xba
    sta (tileAnimDstFrame),y
    dey
    bpl @byteLoop
    rep #$20
    .a16
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Reverses the bits of a 16-bit word (for mirroring).
TileAnim2_ReverseBits16:
    rep #$20
    .a16
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lsr a
    rol z:reversedBits
    lda z:reversedBits
    sep #$20
    .a8
    rts

; Advances the frame output pointer z:$06 by one two-tile frame (64 bytes).
TileAnim2_NextWideFrame:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0040
    sta z:tileAnimSrcFrame
    rts

; Wide: shifts the columns up.
TileAnim2_WideShiftColumnsUp:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    .i8
    ldy #$00
    lda (tileAnimSrcFrame),y
    sta z:wideWrapRow
@firstPlanes01Loop:
    iny
    iny
    lda (tileAnimSrcFrame),y
    dey
    dey
    sta (tileAnimDstFrame),y
    iny
    iny
    cpy #$0E
    bcc @firstPlanes01Loop
    ldy #$00
    lda (wideSrcRight),y
    ldy #$0E
    sta (tileAnimDstFrame),y
    ldy #$00
@secondPlanes01Loop:
    iny
    iny
    lda (wideSrcRight),y
    dey
    dey
    sta (wideDstRight),y
    iny
    iny
    cpy #$0E
    bcc @secondPlanes01Loop
    lda z:wideWrapRow
    sta (wideDstRight),y
    iny
    iny
    lda (tileAnimSrcFrame),y
    sta z:wideWrapRow
@firstPlanes23Loop:
    iny
    iny
    lda (tileAnimSrcFrame),y
    dey
    dey
    sta (tileAnimDstFrame),y
    iny
    iny
    cpy #$1E
    bcc @firstPlanes23Loop
    ldy #$10
    lda (wideSrcRight),y
    ldy #$1E
    sta (tileAnimDstFrame),y
    ldy #$10
@secondPlanes23Loop:
    iny
    iny
    lda (wideSrcRight),y
    dey
    dey
    sta (wideDstRight),y
    iny
    iny
    cpy #$1E
    bcc @secondPlanes23Loop
    lda z:wideWrapRow
    sta (wideDstRight),y
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Wide: shifts the columns down.
TileAnim2_WideShiftColumnsDown:
    rep #$20
    .a16
    lda z:tileAnimSrcFrame
    clc
    adc #$0020
    sta z:wideSrcRight
    adc #$0020
    sta z:tileAnimDstFrame
    adc #$0020
    sta z:wideDstRight
    .i8
    ldy #$1E
    lda (wideSrcRight),y
    sta z:wideWrapRow
@secondPlanes23Loop:
    dey
    dey
    lda (wideSrcRight),y
    iny
    iny
    sta (wideDstRight),y
    dey
    dey
    cpy #$12
    bcs @secondPlanes23Loop
    ldy #$1E
    lda (tileAnimSrcFrame),y
    ldy #$10
    sta (wideDstRight),y
    ldy #$1E
@firstPlanes23Loop:
    dey
    dey
    lda (tileAnimSrcFrame),y
    iny
    iny
    sta (tileAnimDstFrame),y
    dey
    dey
    cpy #$12
    bcs @firstPlanes23Loop
    lda z:wideWrapRow
    sta (tileAnimDstFrame),y
    dey
    dey
    lda (wideSrcRight),y
    sta z:wideWrapRow
@secondPlanes01Loop:
    dey
    dey
    lda (wideSrcRight),y
    iny
    iny
    sta (wideDstRight),y
    dey
    dey
    cpy #$02
    bcs @secondPlanes01Loop
    ldy #$0E
    lda (tileAnimSrcFrame),y
    ldy #$00
    sta (wideDstRight),y
    ldy #$0E
@firstPlanes01Loop:
    dey
    dey
    lda (tileAnimSrcFrame),y
    iny
    iny
    sta (tileAnimDstFrame),y
    dey
    dey
    cpy #$02
    bcs @firstPlanes01Loop
    lda z:wideWrapRow
    sta (tileAnimDstFrame),y
    lda z:tileAnimDstFrame
    sta z:tileAnimSrcFrame
    rts

; Far (stub C1:8009): expands packed tiles with a given colour set into
; effectTileBuffer. Entered with jsl, returns with rtl.
Gfx_ExpandTilesWithColorSet:
    sep #$20
    .a8
    sta z:expandTileCount
    xba
    bne @notSet0
    jsr Gfx_ExpandTilesColorSet0
    rtl
@notSet0:
    dec a
    bne @set2
    jsr Gfx_ExpandTilesColorSet1
    rtl
@set2:
    jsr Gfx_ExpandTilesColorSet2
    rtl

; Expands packed tiles for an actor into its effectTileBuffer slot ($1000 per
; slot), choosing the expander by colour set 0/1/2. Entered with jsl.
Gfx_ExpandTilesForActor:
    sep #$20
    .a8
    phb
    pha
    plb
    rep #$10
    .i16
    stx z:expandActor
    lda z:expandActor+1
    lsr a
    sta z:expandActorSlot
    asl a
    asl a
    asl a
    asl a
    ora z:expandDestOffset+1
    sta z:expandDestOffset+1
    stz z:expandDestOffset
    ldx z:expandDestOffset
    lda z:expandActorSlot
    cmp #$03
    bcc @haveSet
    sbc #$03
@haveSet:
    cmp #$00
    beq @set0
    dec a
    beq @set1
    jsr Gfx_ExpandTilesColorSet2
    plb
    rtl
@set1:
    jsr Gfx_ExpandTilesColorSet1
    plb
    rtl
@set0:
    jsr Gfx_ExpandTilesColorSet0
    plb
    rtl

; Tile expander for colour set 0.
Gfx_ExpandTilesColorSet0:
    lda a:Tile3bpp::row0+1,y
    and a:Tile3bpp::row0+2,y
    .a8
    eor #$FF
    sta z:expandPlaneMask
    and a:Tile3bpp::row0,y
    sta f:effectTileBuffer,x
    lda a:Tile3bpp::row0+1,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+1,x
    lda a:Tile3bpp::row0+2,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+16,x
    lda #$00
    sta f:effectTileBuffer+17,x
    lda a:Tile3bpp::row1+1,y
    and a:Tile3bpp::row1+2,y
    eor #$FF
    sta z:expandPlaneMask
    and a:Tile3bpp::row1,y
    sta f:effectTileBuffer+2,x
    lda a:Tile3bpp::row1+1,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+3,x
    lda a:Tile3bpp::row1+2,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+18,x
    lda #$00
    sta f:effectTileBuffer+19,x
    lda a:Tile3bpp::row2+1,y
    and a:Tile3bpp::row2+2,y
    eor #$FF
    sta z:expandPlaneMask
    and a:Tile3bpp::row2,y
    sta f:effectTileBuffer+4,x
    lda a:Tile3bpp::row2+1,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+5,x
    lda a:Tile3bpp::row2+2,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+20,x
    lda #$00
    sta f:effectTileBuffer+21,x
    lda a:Tile3bpp::row3+1,y
    and a:Tile3bpp::row3+2,y
    eor #$FF
    sta z:expandPlaneMask
    and a:Tile3bpp::row3,y
    sta f:effectTileBuffer+6,x
    lda a:Tile3bpp::row3+1,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+7,x
    lda a:Tile3bpp::row3+2,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+22,x
    lda #$00
    sta f:effectTileBuffer+23,x
    lda a:Tile3bpp::row4+1,y
    and a:Tile3bpp::row4+2,y
    eor #$FF
    sta z:expandPlaneMask
    and a:Tile3bpp::row4,y
    sta f:effectTileBuffer+8,x
    lda a:Tile3bpp::row4+1,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+9,x
    lda a:Tile3bpp::row4+2,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+24,x
    lda #$00
    sta f:effectTileBuffer+25,x
    lda a:Tile3bpp::row5+1,y
    and a:Tile3bpp::row5+2,y
    eor #$FF
    sta z:expandPlaneMask
    and a:Tile3bpp::row5,y
    sta f:effectTileBuffer+10,x
    lda a:Tile3bpp::row5+1,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+11,x
    lda a:Tile3bpp::row5+2,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+26,x
    lda #$00
    sta f:effectTileBuffer+27,x
    lda a:Tile3bpp::row6+1,y
    and a:Tile3bpp::row6+2,y
    eor #$FF
    sta z:expandPlaneMask
    and a:Tile3bpp::row6,y
    sta f:effectTileBuffer+12,x
    lda a:Tile3bpp::row6+1,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+13,x
    lda a:Tile3bpp::row6+2,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+28,x
    lda #$00
    sta f:effectTileBuffer+29,x
    lda a:Tile3bpp::row7+1,y
    and a:Tile3bpp::row7+2,y
    eor #$FF
    sta z:expandPlaneMask
    and a:Tile3bpp::row7,y
    sta f:effectTileBuffer+14,x
    lda a:Tile3bpp::row7+1,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+15,x
    lda a:Tile3bpp::row7+2,y
    and z:expandPlaneMask
    sta f:effectTileBuffer+30,x
    lda #$00
    sta f:effectTileBuffer+31,x
    rep #$20
    .a16
    txa
    clc
    adc #$0020
    tax
    tya
    clc
    adc #$0018
    tay
    sep #$20
    .a8
    dec z:expandTileCount
    beq @done
    brl Gfx_ExpandTilesColorSet0
@done:
    rts

; Tile expander for colour set 1.
Gfx_ExpandTilesColorSet1:
    lda a:Tile3bpp::row0,y
    .a8
    eor #$FF
    sta f:effectTileBuffer,x
    eor #$FF
    eor a:Tile3bpp::row0+1,y
    sta f:effectTileBuffer+1,x
    lda a:Tile3bpp::row0+2,y
    eor #$FF
    and f:effectTileBuffer+1,x
    sta f:effectTileBuffer+16,x
    lda a:Tile3bpp::row0,y
    and a:Tile3bpp::row0+1,y
    eor a:Tile3bpp::row0+2,y
    sta f:effectTileBuffer+17,x
    lda a:Tile3bpp::row1,y
    eor #$FF
    sta f:effectTileBuffer+2,x
    eor #$FF
    eor a:Tile3bpp::row1+1,y
    sta f:effectTileBuffer+3,x
    lda a:Tile3bpp::row1+2,y
    eor #$FF
    and f:effectTileBuffer+3,x
    sta f:effectTileBuffer+18,x
    lda a:Tile3bpp::row1,y
    and a:Tile3bpp::row1+1,y
    eor a:Tile3bpp::row1+2,y
    sta f:effectTileBuffer+19,x
    lda a:Tile3bpp::row2,y
    eor #$FF
    sta f:effectTileBuffer+4,x
    eor #$FF
    eor a:Tile3bpp::row2+1,y
    sta f:effectTileBuffer+5,x
    lda a:Tile3bpp::row2+2,y
    eor #$FF
    and f:effectTileBuffer+5,x
    sta f:effectTileBuffer+20,x
    lda a:Tile3bpp::row2,y
    and a:Tile3bpp::row2+1,y
    eor a:Tile3bpp::row2+2,y
    sta f:effectTileBuffer+21,x
    lda a:Tile3bpp::row3,y
    eor #$FF
    sta f:effectTileBuffer+6,x
    eor #$FF
    eor a:Tile3bpp::row3+1,y
    sta f:effectTileBuffer+7,x
    lda a:Tile3bpp::row3+2,y
    eor #$FF
    and f:effectTileBuffer+7,x
    sta f:effectTileBuffer+22,x
    lda a:Tile3bpp::row3,y
    and a:Tile3bpp::row3+1,y
    eor a:Tile3bpp::row3+2,y
    sta f:effectTileBuffer+23,x
    lda a:Tile3bpp::row4,y
    eor #$FF
    sta f:effectTileBuffer+8,x
    eor #$FF
    eor a:Tile3bpp::row4+1,y
    sta f:effectTileBuffer+9,x
    lda a:Tile3bpp::row4+2,y
    eor #$FF
    and f:effectTileBuffer+9,x
    sta f:effectTileBuffer+24,x
    lda a:Tile3bpp::row4,y
    and a:Tile3bpp::row4+1,y
    eor a:Tile3bpp::row4+2,y
    sta f:effectTileBuffer+25,x
    lda a:Tile3bpp::row5,y
    eor #$FF
    sta f:effectTileBuffer+10,x
    eor #$FF
    eor a:Tile3bpp::row5+1,y
    sta f:effectTileBuffer+11,x
    lda a:Tile3bpp::row5+2,y
    eor #$FF
    and f:effectTileBuffer+11,x
    sta f:effectTileBuffer+26,x
    lda a:Tile3bpp::row5,y
    and a:Tile3bpp::row5+1,y
    eor a:Tile3bpp::row5+2,y
    sta f:effectTileBuffer+27,x
    lda a:Tile3bpp::row6,y
    eor #$FF
    sta f:effectTileBuffer+12,x
    eor #$FF
    eor a:Tile3bpp::row6+1,y
    sta f:effectTileBuffer+13,x
    lda a:Tile3bpp::row6+2,y
    eor #$FF
    and f:effectTileBuffer+13,x
    sta f:effectTileBuffer+28,x
    lda a:Tile3bpp::row6,y
    and a:Tile3bpp::row6+1,y
    eor a:Tile3bpp::row6+2,y
    sta f:effectTileBuffer+29,x
    lda a:Tile3bpp::row7,y
    eor #$FF
    sta f:effectTileBuffer+14,x
    eor #$FF
    eor a:Tile3bpp::row7+1,y
    sta f:effectTileBuffer+15,x
    lda a:Tile3bpp::row7+2,y
    eor #$FF
    and f:effectTileBuffer+15,x
    sta f:effectTileBuffer+30,x
    lda a:Tile3bpp::row7,y
    and a:Tile3bpp::row7+1,y
    eor a:Tile3bpp::row7+2,y
    sta f:effectTileBuffer+31,x
    rep #$20
    .a16
    txa
    clc
    adc #$0020
    tax
    tya
    clc
    adc #$0018
    tay
    sep #$20
    .a8
    dec z:expandTileCount
    beq @done
    brl Gfx_ExpandTilesColorSet1
@done:
    rts
