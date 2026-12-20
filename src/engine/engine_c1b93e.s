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
    bcs @loc_C1B958
    clc
    adc z:moveX
    cmp z:layer1PixelWidth
    bcc @loc_C1B963
    sbc z:layer1PixelWidth
    bra @loc_C1B963
@loc_C1B958:
    eor #$FFFF
    sec
    adc z:moveX
    bpl @loc_C1B963
    clc
    adc z:layer1PixelWidth
@loc_C1B963:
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
    bcs @loc_C1B981
    clc
    adc z:moveY
    cmp z:layer1PixelHeight
    bcc @loc_C1B98C
    sbc z:layer1PixelHeight
    bra @loc_C1B98C
@loc_C1B981:
    eor #$FFFF
    sec
    adc z:moveY
    bpl @loc_C1B98C
    clc
    adc z:layer1PixelHeight
@loc_C1B98C:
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
    bcc @loc_C1B9C9
    cpx #$0600
    bcs @blocked
    lda a:.loword(actors+Actor::controllerMask),x
    bne @loc_C1B9BE
    rep #$20
    .a16
    lda [moveTileProps],y
    bit #$4000
    bne @loc_C1B9C9
@blocked:
    sec
    rtl
@loc_C1B9BE:
    lda z:mapChangeState
    bne @loc_C1B9C9
    lda z:eventState
    ora a:.loword(actors+Actor::actionKind),x
    bne @blocked
@loc_C1B9C9:
    rep #$20
    lda [moveTileProps],y
    bit #$1000
    sep #$20
    .a8
    beq @loc_C1B9E0
    cpx #$0600
    bcs @blocked
    lda z:eventState
    ora a:.loword(actors+Actor::actionKind),x
    bne @blocked
@loc_C1B9E0:
    and #$08
    beq @loc_C1B9E6
    clc
    rtl
@loc_C1B9E6:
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
    bcs @loc_C1BA05
    clc
    adc z:moveX
    cmp z:layer1PixelWidth
    bcc @loc_C1BA10
    sbc z:layer1PixelWidth
    bra @loc_C1BA10
@loc_C1BA05:
    eor #$FFFF
    sec
    adc z:moveX
    bpl @loc_C1BA10
    clc
    adc z:layer1PixelWidth
@loc_C1BA10:
    sta z:stepProbeX
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:stepCellOffset
    sep #$20
    .a8
    lda z:moveSpeedY
    bpl @loc_C1BA21
    eor #$7F
    inc a
@loc_C1BA21:
    clc
    adc #$04
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @loc_C1BA37
    adc z:moveY
    cmp z:layer1PixelHeight
    bcc @loc_C1BA42
    sbc z:layer1PixelHeight
    bra @loc_C1BA42
@loc_C1BA37:
    eor #$FFFF
    sec
    adc z:moveY
    bpl @loc_C1BA42
    clc
    adc z:layer1PixelHeight
@loc_C1BA42:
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
    beq @loc_C1BA77
    stz z:stepCellSubShape
@loc_C1BA77:
    jsr Map_TestTileShapeHorizontal
    bcs @loc_C1BA7F
    plp
    clc
    rts
@loc_C1BA7F:
    plp
    bcs @loc_C1BA88
    lda z:stepBlockShape
    bne @loc_C1BA8A
@loc_C1BA86:
    stz z:moveSpeedX
@loc_C1BA88:
    sec
    rts
@loc_C1BA8A:
    cmp #$08
    bcc @loc_C1BAA6
    beq @loc_C1BAA2
    cmp #$09
    bne @loc_C1BA86
    lda z:moveSpeedX
    eor #$80
@loc_C1BA98:
    sta z:moveSpeedY
    stz z:moveSpeedX
    inc z:moveDeflectedX
    sec
    brl Map_TestVerticalStep
@loc_C1BAA2:
    lda z:moveSpeedX
    bra @loc_C1BA98
@loc_C1BAA6:
    bit z:moveSpeedX
    bmi @loc_C1BAC6
    cmp #$05
    bne @loc_C1BAB7
    lda z:moveSpeedX
    sta z:moveSpeedY
    inc z:moveDeflectedX
    brl Map_TestDiagonalStep
@loc_C1BAB7:
    cmp #$07
    bne @loc_C1BA86
    lda z:moveSpeedX
    eor #$80
    sta z:moveSpeedY
    inc z:moveDeflectedX
    brl Map_TestDiagonalStep
@loc_C1BAC6:
    cmp #$04
    bne @loc_C1BAD3
    lda z:moveSpeedX
    sta z:moveSpeedY
    inc z:moveDeflectedX
    brl Map_TestDiagonalStep
@loc_C1BAD3:
    cmp #$06
    bne @loc_C1BA86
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
    bcs @loc_C1BAFC
    clc
    adc z:moveY
    cmp z:layer1PixelHeight
    bcc @loc_C1BB07
    sbc z:layer1PixelHeight
    bra @loc_C1BB07
@loc_C1BAFC:
    eor #$FFFF
    sec
    adc z:moveY
    bpl @loc_C1BB07
    clc
    adc z:layer1PixelHeight
@loc_C1BB07:
    sta z:stepProbeY
    and #$0FF0
    asl a
    asl a
    asl a
    sta z:stepCellOffset
    sep #$20
    .a8
    lda z:moveSpeedX
    bpl @loc_C1BB1A
    eor #$7F
    inc a
@loc_C1BB1A:
    sta z:stepSpeedXSigned
    lda z:moveFootprint
    lsr a
    clc
    adc z:stepSpeedXSigned
    bpl @loc_C1BB33
    rep #$20
    .a16
    ora #$FF00
    clc
    adc z:moveX
    bpl @loc_C1BB41
    clc
    adc z:layer1PixelWidth
    bra @loc_C1BB41
@loc_C1BB33:
    rep #$20
    and #$007F
    clc
    adc z:moveX
    cmp z:layer1PixelWidth
    bcc @loc_C1BB41
    sbc z:layer1PixelWidth
@loc_C1BB41:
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
    beq @loc_C1BB78
    stz z:stepCellSubShape
@loc_C1BB78:
    jsr Map_TestTileShapeVertical
    bcs @loc_C1BB80
    plp
    clc
    rts
@loc_C1BB80:
    plp
    bcs @loc_C1BB89
    lda z:stepBlockShape
    bne @loc_C1BB8B
@loc_C1BB87:
    stz z:moveSpeedY
@loc_C1BB89:
    sec
    rts
@loc_C1BB8B:
    cmp #$08
    bcc @loc_C1BBA7
    beq @loc_C1BBA3
    cmp #$09
    bne @loc_C1BB87
    lda z:moveSpeedY
    eor #$80
@loc_C1BB99:
    sta z:moveSpeedX
    stz z:moveSpeedY
    inc z:moveDeflectedY
    sec
    brl Map_TestHorizontalStep
@loc_C1BBA3:
    lda z:moveSpeedY
    bra @loc_C1BB99
@loc_C1BBA7:
    bit z:moveSpeedY
    bmi @loc_C1BBC7
    cmp #$04
    bne @loc_C1BBB8
    lda z:moveSpeedY
    sta z:moveSpeedX
    inc z:moveDeflectedY
    brl Map_TestDiagonalStep
@loc_C1BBB8:
    cmp #$07
    bne @loc_C1BB87
    lda z:moveSpeedY
    eor #$80
    sta z:moveSpeedX
    inc z:moveDeflectedY
    brl Map_TestDiagonalStep
@loc_C1BBC7:
    cmp #$05
    bne @loc_C1BBD4
    lda z:moveSpeedY
    sta z:moveSpeedX
    inc z:moveDeflectedY
    brl Map_TestDiagonalStep
@loc_C1BBD4:
    cmp #$06
    bne @loc_C1BB87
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
    bne @loc_C1BBF3
    lda z:moveSpeedY
    beq @loc_C1BBF1
    clc
    brl Map_TestVerticalStep
@loc_C1BBF1:
    sec
    rts
@loc_C1BBF3:
    lda z:moveSpeedY
    bne Map_TestDiagonalStep
    clc
    brl Map_TestHorizontalStep

; Tests a diagonal step.
Map_TestDiagonalStep:
    sec
    jsr Map_TestHorizontalStep
    bcs @loc_C1BC08
    sec
    jsr Map_TestVerticalStep
    bcs @loc_C1BC08
    rts
@loc_C1BC08:
    lda z:moveSpeedY
    pha
    stz z:moveSpeedY
    sec
    jsr Map_TestHorizontalStep
    bcs @loc_C1BC15
    pla
    rts
@loc_C1BC15:
    pla
    sta z:moveSpeedY
    lda z:moveSpeedX
    pha
    stz z:moveSpeedX
    sec
    jsr Map_TestVerticalStep
    bcs @loc_C1BC25
    pla
    rts
@loc_C1BC25:
    pla
    stz z:moveSpeedX
    stz z:moveSpeedY
    sec
    rts

; Not referenced: tests a horizontal then a vertical step (carry set = blocked).
sub_C1BC2C:
    sec
    jsr Map_TestHorizontalStep
    bcs @loc_C1BC36
    sec
    jsr Map_TestVerticalStep
@loc_C1BC36:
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
    beq @loc_C1BC55
    cmp #$04
    bcs @loc_C1BC55
    cmp #$03
    beq @loc_C1BC69
    eor z:moveLayerFlags
    and #$03
    cmp #$03
    beq @loc_C1BC69
@loc_C1BC55:
    lda z:stepCellSubShape
    and #$07
    bne @loc_C1BC85
    lda z:stepTileX
    sec
    sbc z:stepSpanLeft
    bpl @loc_C1BC65
    brl @loc_C1BD16
@loc_C1BC65:
    clc
    rts
@loc_C1BC67:
    sec
    rts
@loc_C1BC69:
    lda z:moveSpeedX
    bne @loc_C1BC67
    lda z:stepTileX
    cmp #$08
    bcs @loc_C1BC67
    lda #$09
    bit z:moveSpeedY
    bpl @loc_C1BC7B
    lda #$08
@loc_C1BC7B:
    sta z:stepBlockShape
    lda z:stepTileX
    sec
    sbc z:stepSpanLeft
    brl @loc_C1BD16
@loc_C1BC85:
    cmp #$04
    bne @loc_C1BCA3
    lda z:stepTileX
    cmp z:stepTileY
    bcs @loc_C1BC95
@loc_C1BC8F:
    lda #$04
    sta z:stepBlockShape
    sec
    rts
@loc_C1BC95:
    beq @loc_C1BC8F
    sbc z:stepSpanLeft
    bmi @loc_C1BC8F
    cmp z:stepTileY
    beq @loc_C1BC8F
    bcc @loc_C1BC8F
    clc
    rts
@loc_C1BCA3:
    cmp #$05
    bne @loc_C1BCC8
    bit z:moveSpeedY
    bmi @loc_C1BCB5
    lda z:moveSpeedX
    bne @loc_C1BCB5
    lda z:stepTileX
    cmp #$02
    bcc @loc_C1BCC6
@loc_C1BCB5:
    lda z:stepTileX
    cmp z:stepTileY
    bcc @loc_C1BCC1
    lda #$05
    sta z:stepBlockShape
    sec
    rts
@loc_C1BCC1:
    sec
    sbc z:stepSpanLeft
    bmi @loc_C1BD16
@loc_C1BCC6:
    clc
    rts
@loc_C1BCC8:
    cmp #$06
    bne @loc_C1BCE9
    lda z:stepTileX
    eor #$0F
    cmp z:stepTileY
    bcc @loc_C1BCDA
@loc_C1BCD4:
    lda #$06
    sta z:stepBlockShape
    sec
    rts
@loc_C1BCDA:
    lda z:stepTileX
    sec
    sbc z:stepSpanLeft
    bmi @loc_C1BCD4
    eor #$0F
    cmp z:stepTileY
    bcs @loc_C1BCD4
    clc
    rts
@loc_C1BCE9:
    cmp #$07
    bne @loc_C1BD14
    bit z:moveSpeedY
    bpl @loc_C1BCFB
    lda z:moveSpeedX
    bne @loc_C1BCFB
    lda z:stepTileX
    cmp #$02
    bcc @loc_C1BD12
@loc_C1BCFB:
    lda z:stepTileX
    eor #$0F
    cmp z:stepTileY
    bcs @loc_C1BD09
@loc_C1BD03:
    lda #$07
    sta z:stepBlockShape
    sec
    rts
@loc_C1BD09:
    beq @loc_C1BD03
    lda z:stepTileX
    sec
    sbc z:stepSpanLeft
    bmi @loc_C1BD16
@loc_C1BD12:
    clc
    rts
@loc_C1BD14:
    clc
    rts
@loc_C1BD16:
    eor #$FF
    inc a
@loc_C1BD19:
    sta z:stepSpanLeft
    lda #$0F
    sta z:stepTileX
    lda z:stepCellOffset
    and #$7F
    dec a
    bpl @loc_C1BD29
    lda z:layer1Width
    dec a
@loc_C1BD29:
    bit z:stepCellOffset
    bpl @loc_C1BD2F
    ora #$80
@loc_C1BD2F:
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
    beq @loc_C1BD51
    stz z:stepCellSubShape
@loc_C1BD51:
    lda z:stepCellProps
    and #$07
    beq @loc_C1BD67
    cmp #$04
    bcs @loc_C1BD67
    cmp #$03
    beq @loc_C1BD7E
    eor z:moveLayerFlags
    and #$03
    cmp #$03
    beq @loc_C1BD7E
@loc_C1BD67:
    lda z:stepCellSubShape
    and #$07
    bne @loc_C1BD9D
    lda z:stepSpanLeft
    sec
    sbc #$10
    bpl @loc_C1BD19
    lda z:stepBlockShape
    bne @loc_C1BD7C
    clc
    rts
@loc_C1BD7A:
    stz z:stepBlockShape
@loc_C1BD7C:
    sec
    rts
@loc_C1BD7E:
    lda z:moveSpeedX
    bne @loc_C1BD7A
    lda z:stepBlockShape
    bne @loc_C1BD7A
    lda z:stepTileX
    sec
    sbc z:stepSpanLeft
    bmi @loc_C1BD7A
    cmp #$08
    bcc @loc_C1BD7A
    lda #$08
    bit z:moveSpeedY
    bpl @loc_C1BD99
    lda #$09
@loc_C1BD99:
    sta z:stepBlockShape
    sec
    rts
@loc_C1BD9D:
    cmp #$04
    bne @loc_C1BDC8
    lda z:stepTileX
    sec
    sbc z:stepSpanLeft
    bpl @loc_C1BDAE
@loc_C1BDA8:
    lda #$04
    sta z:stepBlockShape
    sec
    rts
@loc_C1BDAE:
    sta z:stepTileX
    bit z:moveSpeedY
    bpl @loc_C1BDBE
    lda z:moveSpeedX
    bne @loc_C1BDBE
    lda z:stepTileX
    cmp #$0E
    bcs @loc_C1BDC6
@loc_C1BDBE:
    lda z:stepTileX
    cmp z:stepTileY
    beq @loc_C1BDA8
    bcc @loc_C1BDA8
@loc_C1BDC6:
    clc
    rts
@loc_C1BDC8:
    cmp #$05
    bne @loc_C1BDD8
    lda z:stepBlockShape
    cmp #$08
    bcs @loc_C1BDD6
    lda #$05
    sta z:stepBlockShape
@loc_C1BDD6:
    sec
    rts
@loc_C1BDD8:
    cmp #$06
    bne @loc_C1BE03
    lda z:stepTileX
    sec
    sbc z:stepSpanLeft
    bpl @loc_C1BDE9
@loc_C1BDE3:
    lda #$06
    sta z:stepBlockShape
    sec
    rts
@loc_C1BDE9:
    sta z:stepTileX
    bit z:moveSpeedY
    bpl @loc_C1BDF9
    lda z:moveSpeedX
    bne @loc_C1BDF9
    lda z:stepTileX
    cmp #$0E
    bcs @loc_C1BE01
@loc_C1BDF9:
    lda z:stepTileX
    eor #$0F
    cmp z:stepTileY
    bcs @loc_C1BDE3
@loc_C1BE01:
    clc
    rts
@loc_C1BE03:
    cmp #$07
    bne @loc_C1BE13
    lda z:stepBlockShape
    cmp #$08
    bcs @loc_C1BE11
    lda #$07
    sta z:stepBlockShape
@loc_C1BE11:
    sec
    rts
@loc_C1BE13:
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
    beq @loc_C1BE33
    cmp #$04
    bcs @loc_C1BE33
    cmp #$03
    beq @loc_C1BE47
    eor z:moveLayerFlags
    and #$03
    cmp #$03
    beq @loc_C1BE47
@loc_C1BE33:
    lda z:stepCellSubShape
    and #$07
    bne @loc_C1BE64
    lda z:stepTileY
    sec
    sbc z:stepSpanLeft
    bpl @loc_C1BE43
@loc_C1BE40:
    brl @loc_C1BEF6
@loc_C1BE43:
    clc
    rts
@loc_C1BE45:
    sec
    rts
@loc_C1BE47:
    lda z:moveSpeedY
    bne @loc_C1BE45
    lda z:stepTileY
    cmp #$08
    bcs @loc_C1BE45
    lda #$09
    bit z:moveSpeedX
    bpl @loc_C1BE59
    lda #$08
@loc_C1BE59:
    sta z:stepBlockShape
    lda z:stepTileY
    sec
    sbc z:stepSpanLeft
    bmi @loc_C1BE40
    sec
    rts
@loc_C1BE64:
    cmp #$04
    bne @loc_C1BE89
    bit z:moveSpeedX
    bmi @loc_C1BE76
    lda z:moveSpeedY
    bne @loc_C1BE76
    lda z:stepTileY
    cmp #$04
    bcc @loc_C1BE87
@loc_C1BE76:
    lda z:stepTileY
    cmp z:stepTileX
    bcc @loc_C1BE82
    lda #$04
    sta z:stepBlockShape
    sec
    rts
@loc_C1BE82:
    sec
    sbc z:stepSpanLeft
    bmi @loc_C1BEF6
@loc_C1BE87:
    clc
    rts
@loc_C1BE89:
    cmp #$05
    bne @loc_C1BEA8
    lda z:stepTileY
    cmp z:stepTileX
    bcs @loc_C1BE99
@loc_C1BE93:
    lda #$05
    sta z:stepBlockShape
    sec
    rts
@loc_C1BE99:
    beq @loc_C1BE93
    sec
    sbc z:stepSpanLeft
    bmi @loc_C1BE93
    cmp z:stepTileX
    bcc @loc_C1BE93
    beq @loc_C1BE93
    clc
    rts
@loc_C1BEA8:
    cmp #$06
    bne @loc_C1BEC9
    lda z:stepTileX
    eor #$0F
    cmp z:stepTileY
    bcc @loc_C1BEBA
@loc_C1BEB4:
    lda #$06
    sta z:stepBlockShape
    sec
    rts
@loc_C1BEBA:
    lda z:stepTileY
    sec
    sbc z:stepSpanLeft
    bmi @loc_C1BEB4
    eor #$0F
    cmp z:stepTileX
    bcs @loc_C1BEB4
    clc
    rts
@loc_C1BEC9:
    cmp #$07
    bne @loc_C1BEF4
    bit z:moveSpeedX
    bpl @loc_C1BEDB
    lda z:moveSpeedY
    bne @loc_C1BEDB
    lda z:stepTileY
    cmp #$04
    bcc @loc_C1BEF2
@loc_C1BEDB:
    lda z:stepTileX
    eor #$0F
    cmp z:stepTileY
    bcs @loc_C1BEE9
@loc_C1BEE3:
    lda #$07
    sta z:stepBlockShape
    sec
    rts
@loc_C1BEE9:
    beq @loc_C1BEE3
    lda z:stepTileY
    sec
    sbc z:stepSpanLeft
    bmi @loc_C1BEF6
@loc_C1BEF2:
    clc
    rts
@loc_C1BEF4:
    clc
    rts
@loc_C1BEF6:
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
    bpl @loc_C1BF0C
    lda z:layer1Height
    dec a
@loc_C1BF0C:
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
    beq @loc_C1BF31
    stz z:stepCellSubShape
@loc_C1BF31:
    lda z:stepCellProps
    and #$07
    beq @loc_C1BF47
    cmp #$04
    bcs @loc_C1BF47
    cmp #$03
    beq @loc_C1BF57
    eor z:moveLayerFlags
    and #$03
    cmp #$03
    beq @loc_C1BF57
@loc_C1BF47:
    lda z:stepCellSubShape
    and #$07
    bne @loc_C1BF74
    lda z:stepBlockShape
    bne @loc_C1BF55
    clc
    rts
@loc_C1BF53:
    stz z:stepBlockShape
@loc_C1BF55:
    sec
    rts
@loc_C1BF57:
    lda z:moveSpeedY
    bne @loc_C1BF53
    lda z:stepBlockShape
    bne @loc_C1BF53
    lda z:stepTileY
    sec
    sbc z:stepSpanLeft
    cmp #$08
    bcc @loc_C1BF53
    lda #$08
    bit z:moveSpeedX
    bpl @loc_C1BF70
    lda #$09
@loc_C1BF70:
    sta z:stepBlockShape
    sec
    rts
@loc_C1BF74:
    cmp #$04
    bne @loc_C1BF84
    lda z:stepBlockShape
    cmp #$08
    bcs @loc_C1BF82
    lda #$04
    sta z:stepBlockShape
@loc_C1BF82:
    sec
    rts
@loc_C1BF84:
    cmp #$05
    bne @loc_C1BFA9
    bit z:moveSpeedX
    bpl @loc_C1BF96
    lda z:moveSpeedY
    bne @loc_C1BF96
    lda z:stepTileY
    cmp #$0C
    bcs @loc_C1BFA7
@loc_C1BF96:
    lda z:stepTileY
    sec
    sbc z:stepSpanLeft
    cmp z:stepTileX
    bcs @loc_C1BFA5
@loc_C1BF9F:
    lda #$05
    sta z:stepBlockShape
    sec
    rts
@loc_C1BFA5:
    beq @loc_C1BF9F
@loc_C1BFA7:
    clc
    rts
@loc_C1BFA9:
    cmp #$06
    bne @loc_C1BFCE
    bit z:moveSpeedX
    bmi @loc_C1BFBB
    lda z:moveSpeedY
    bne @loc_C1BFBB
    lda z:stepTileY
    cmp #$0C
    bcs @loc_C1BFCC
@loc_C1BFBB:
    lda z:stepTileY
    sec
    sbc z:stepSpanLeft
    eor #$0F
    cmp z:stepTileX
    bcc @loc_C1BFCC
    lda #$06
    sta z:stepBlockShape
    sec
    rts
@loc_C1BFCC:
    clc
    rts
@loc_C1BFCE:
    cmp #$07
    bne @loc_C1BFDE
    lda z:stepBlockShape
    cmp #$08
    bcs @loc_C1BFDC
    lda #$07
    sta z:stepBlockShape
@loc_C1BFDC:
    sec
    rts
@loc_C1BFDE:
    clc
    rts

; Per-frame update of the generated tile animations: steps each record (7F:8200).
; Entered with jsl.
TileAnim2_Update:
    sep #$30
    .a8
    .i8
    lda z:tileAnim2Count
    bne @loc_C1BFE7
    rtl
@loc_C1BFE7:
    and #$0F
    sta z:tileAnimUpdateLeft
    phb
    lda #$7F
    sta z:ram_7E0004
    pha
    plb
    stz z:tileAnimUpdateRecord
@loc_C1BFF4:
    sep #$30
    ldx z:tileAnimUpdateRecord
    lda #$00
    sta a:.loword(tileAnim2Records+TileAnim2Record::uploadPending),x
    dec a:.loword(tileAnim2Records+TileAnim2Record::delayCounter),x
    bpl @loc_C1C013
    lda a:.loword(tileAnim2Records+TileAnim2Record::delay),x
    sta a:.loword(tileAnim2Records+TileAnim2Record::delayCounter),x
    inc a:.loword(tileAnim2Records+TileAnim2Record::uploadPending),x
    ldy a:.loword(tileAnim2Records+TileAnim2Record::mode),x
    jsr TileAnim2_StepRecord
    sep #$30
@loc_C1C013:
    lda z:tileAnimUpdateRecord
    clc
    adc #$10
    sta z:tileAnimUpdateRecord
    dec z:tileAnimUpdateLeft
    bne @loc_C1BFF4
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
    bcs @loc_C1C047
@loc_C1C02C:
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0020
    and #$01E0
@loc_C1C036:
    sta a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc a:.loword(tileAnim2Records+TileAnim2Record::framesAddr),x
    sta a:.loword(tileAnim2Records+TileAnim2Record::uploadSource),x
    lda a:.loword(tileAnim2Records+TileAnim2Record::vramAddr),x
    sta a:.loword(tileAnim2Records+TileAnim2Record::uploadVram),x
    rts
@loc_C1C047:
    cpy #$04
    bcs @loc_C1C088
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
@loc_C1C088:
    cpy #$05
    bcs @loc_C1C099
@loc_C1C08C:
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0040
    and #$03C0
    jmp @loc_C1C036
@loc_C1C099:
    cpy #$06
    bcs @loc_C1C09F
    bra @loc_C1C08C
@loc_C1C09F:
    cpy #$08
    bcs @loc_C1C0A6
    jmp @loc_C1C02C
@loc_C1C0A6:
    cpy #$0A
    bcs @loc_C1C0C5
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0040
    and #$07C0
@loc_C1C0B4:
    sta a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc a:.loword(tileAnim2Records+TileAnim2Record::framesAddr),x
    sta a:.loword(tileAnim2Records+TileAnim2Record::uploadSource),x
    lda a:.loword(tileAnim2Records+TileAnim2Record::vramAddr),x
    sta a:.loword(tileAnim2Records+TileAnim2Record::uploadVram),x
    rts
@loc_C1C0C5:
    cpy #$0C
    bcs @loc_C1C125
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0002
    pha
    and #$0010
    beq @loc_C1C0D9
    ora #$0020
@loc_C1C0D9:
    sta z:tileAnimRowSkip
    pla
    adc z:tileAnimRowSkip
    and #$03FF
@loc_C1C0E1:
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
@loc_C1C125:
    cpy #$0D
    bcs @loc_C1C136
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0040
    and #$00FF
    jmp @loc_C1C0B4
@loc_C1C136:
    cpy #$0E
    bcs @loc_C1C155
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0002
    pha
    and #$0010
    beq @loc_C1C14A
    ora #$0020
@loc_C1C14A:
    sta z:tileAnimRowSkip
    pla
    adc z:tileAnimRowSkip
    and #$007F
    jmp @loc_C1C0E1
@loc_C1C155:
    lda a:.loword(tileAnim2Records+TileAnim2Record::frameOffset),x
    clc
    adc #$0040
    and #$03C0
    jmp @loc_C1C0B4

; Wide frames: shift the rows left.
TileAnim2_BuildWideRowsLeft:
    sep #$30
    .a8
    .i8
    ldx #$0F
@loc_C1C166:
    jsr TileAnim2_WideShiftEvenRowsLeft
    jsr TileAnim2_WideShiftOddRowsLeft
    dex
    bne @loc_C1C166
    jsr TileAnim2_WideShiftEvenRowsLeft
    jmp TileAnim2_NextWideFrame

; Wide frames: shift the rows right.
TileAnim2_BuildWideRowsRight:
    sep #$30
    .a8
    .i8
    ldx #$0F
@loc_C1C179:
    jsr TileAnim2_WideShiftEvenRowsRight
    jsr TileAnim2_WideShiftOddRowsRight
    dex
    bne @loc_C1C179
    jsr TileAnim2_WideShiftEvenRowsRight
    jmp TileAnim2_NextWideFrame

; Wide frames: shift every row left.
TileAnim2_BuildWideLeft:
    sep #$30
    .a8
    .i8
    ldx #$0F
@loc_C1C18C:
    jsr TileAnim2_WideShiftLeft
    dex
    bne @loc_C1C18C
    jmp TileAnim2_NextWideFrame

; Wide frames: shift every row right. Note: the loop (jsr C1:C357 / bne) has no
; dex; the count must come from the called routine.
TileAnim2_BuildWideRight:
    sep #$30
    .a8
    .i8
    ldx #$0F
@loc_C1C199:
    jsr TileAnim2_WideShiftRight
    bne @loc_C1C199
    jmp TileAnim2_NextWideFrame

; Builds the frames of a 16px (two-tile) generated animation.
TileAnim2_BuildWideFrames:
    .a8
    cmp #$0C
    bcs @loc_C1C1B3
    cmp #$08
    beq TileAnim2_BuildWideRowsLeft
    cmp #$09
    beq TileAnim2_BuildWideRowsRight
    cmp #$0A
    beq TileAnim2_BuildWideLeft
    bra TileAnim2_BuildWideRight
@loc_C1C1B3:
    beq @loc_C1C1BF
    cmp #$0D
    beq @loc_C1C1CD
    cmp #$0E
    beq @loc_C1C1D5
    bra @loc_C1C1E2
@loc_C1C1BF:
    sep #$30
    .i8
    jsr TileAnim2_MirrorWideEvenRows
    jsr TileAnim2_MirrorWideOddRows
    jsr TileAnim2_MirrorWideEvenRows
    jmp TileAnim2_NextWideFrame
@loc_C1C1CD:
    sep #$30
    jsr TileAnim2_MirrorWide
    jmp TileAnim2_NextWideFrame
@loc_C1C1D5:
    sep #$30
    ldx #$0F
@loc_C1C1D9:
    jsr TileAnim2_WideShiftColumnsUp
    dex
    bne @loc_C1C1D9
    jmp TileAnim2_NextWideFrame
@loc_C1C1E2:
    sep #$30
    ldx #$0F
@loc_C1C1E6:
    jsr TileAnim2_WideShiftColumnsDown
    dex
    bne @loc_C1C1E6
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
@loc_C1C207:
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
    bcc @loc_C1C207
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
@loc_C1C256:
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
    bcc @loc_C1C256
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
@loc_C1C2A3:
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
    bcc @loc_C1C2A3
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
@loc_C1C2F2:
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
    bcc @loc_C1C2F2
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
@loc_C1C33F:
    lda (tileAnimSrcFrame),y
    cmp #$80
    lda (wideSrcRight),y
    rol a
    sta (wideDstRight),y
    lda (tileAnimSrcFrame),y
    rol a
    sta (tileAnimDstFrame),y
    dey
    bpl @loc_C1C33F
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
@loc_C1C36F:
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
    bpl @loc_C1C36F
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
@loc_C1C39E:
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
    bcc @loc_C1C39E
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
@loc_C1C3EB:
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
    bcc @loc_C1C3EB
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
@loc_C1C438:
    lda (tileAnimSrcFrame),y
    xba
    lda (wideSrcRight),y
    jsr TileAnim2_ReverseBits16
    sta (wideDstRight),y
    xba
    sta (tileAnimDstFrame),y
    dey
    bpl @loc_C1C438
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
@loc_C1C4AB:
    iny
    iny
    lda (tileAnimSrcFrame),y
    dey
    dey
    sta (tileAnimDstFrame),y
    iny
    iny
    cpy #$0E
    bcc @loc_C1C4AB
    ldy #$00
    lda (wideSrcRight),y
    ldy #$0E
    sta (tileAnimDstFrame),y
    ldy #$00
@loc_C1C4C3:
    iny
    iny
    lda (wideSrcRight),y
    dey
    dey
    sta (wideDstRight),y
    iny
    iny
    cpy #$0E
    bcc @loc_C1C4C3
    lda z:wideWrapRow
    sta (wideDstRight),y
    iny
    iny
    lda (tileAnimSrcFrame),y
    sta z:wideWrapRow
@loc_C1C4DB:
    iny
    iny
    lda (tileAnimSrcFrame),y
    dey
    dey
    sta (tileAnimDstFrame),y
    iny
    iny
    cpy #$1E
    bcc @loc_C1C4DB
    ldy #$10
    lda (wideSrcRight),y
    ldy #$1E
    sta (tileAnimDstFrame),y
    ldy #$10
@loc_C1C4F3:
    iny
    iny
    lda (wideSrcRight),y
    dey
    dey
    sta (wideDstRight),y
    iny
    iny
    cpy #$1E
    bcc @loc_C1C4F3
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
@loc_C1C524:
    dey
    dey
    lda (wideSrcRight),y
    iny
    iny
    sta (wideDstRight),y
    dey
    dey
    cpy #$12
    bcs @loc_C1C524
    ldy #$1E
    lda (tileAnimSrcFrame),y
    ldy #$10
    sta (wideDstRight),y
    ldy #$1E
@loc_C1C53C:
    dey
    dey
    lda (tileAnimSrcFrame),y
    iny
    iny
    sta (tileAnimDstFrame),y
    dey
    dey
    cpy #$12
    bcs @loc_C1C53C
    lda z:wideWrapRow
    sta (tileAnimDstFrame),y
    dey
    dey
    lda (wideSrcRight),y
    sta z:wideWrapRow
@loc_C1C554:
    dey
    dey
    lda (wideSrcRight),y
    iny
    iny
    sta (wideDstRight),y
    dey
    dey
    cpy #$02
    bcs @loc_C1C554
    ldy #$0E
    lda (tileAnimSrcFrame),y
    ldy #$00
    sta (wideDstRight),y
    ldy #$0E
@loc_C1C56C:
    dey
    dey
    lda (tileAnimSrcFrame),y
    iny
    iny
    sta (tileAnimDstFrame),y
    dey
    dey
    cpy #$02
    bcs @loc_C1C56C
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
    bne @loc_C1C58E
    jsr Gfx_ExpandTilesColorSet0
    rtl
@loc_C1C58E:
    dec a
    bne @loc_C1C595
    jsr Gfx_ExpandTilesColorSet1
    rtl
@loc_C1C595:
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
    stx z:ram_7E0002
    lda z:ram_7E0003
    lsr a
    sta z:ram_7E0004
    asl a
    asl a
    asl a
    asl a
    ora z:ram_7E0001
    sta z:ram_7E0001
    stz z:ram_7E0000
    ldx z:ram_7E0000
    lda z:ram_7E0004
    cmp #$03
    bcc @loc_C1C5BB
    sbc #$03
@loc_C1C5BB:
    cmp #$00
    beq @loc_C1C5CC
    dec a
    beq @loc_C1C5C7
    jsr Gfx_ExpandTilesColorSet2
    plb
    rtl
@loc_C1C5C7:
    jsr Gfx_ExpandTilesColorSet1
    plb
    rtl
@loc_C1C5CC:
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
    beq @loc_C1C730
    brl Gfx_ExpandTilesColorSet0
@loc_C1C730:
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
    beq @loc_C1C8A8
    brl Gfx_ExpandTilesColorSet1
@loc_C1C8A8:
    rts
