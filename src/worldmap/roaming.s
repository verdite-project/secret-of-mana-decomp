; worldmap/roaming.s
; C2:B091-C2:B49C  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export WorldMap_PushRoamingSprite, WorldMap_PlaceRoamingSprite, WorldMap_DrawRoamingSprite

; Pushes the roaming sprite 128 units away when Flammie comes within 128 in x.
WorldMap_PushRoamingSprite:
    rep #$20
    .a16
    lda z:flightX
    and #$0FFF
    sec
    sbc a:roamerX
    bpl @positiveGap
    cmp #$F801
    bcc @wrapNegativeGap
    cmp #$FF80
    bcc @done
    bra @placeRight
@wrapNegativeGap:
    adc #$1000
    cmp #$0080
    bcs @done
@placeRight:
    lda z:flightX
    clc
    adc #$0080
    bra @storeRoamerX
@positiveGap:
    cmp #$0800
    bcc @testGap
    sbc #$1000
    eor #$FFFF
@testGap:
    cmp #$0080
    bcs @done
    lda z:flightX
    sec
    sbc #$0080
@storeRoamerX:
    and #$0FFF
    sta a:roamerX
@done:
    rtl

; Places the roaming sprite relative to Flammie: roamerPhase += $37 (plus the carry on entry); with
; p = its low byte, roamerX = flightX + p (p < $80) or - (p - $80), roamerY = flightY - $101 - (p & $7F)
; + the carry of the x addition (both wrapped to $FFF). Leaves 16-bit A. RTL.
WorldMap_PlaceRoamingSprite:
    rep #$20
    .a16
    lda a:roamerPhase
    adc #$0037
    sta a:roamerPhase
    and #$00FF
    cmp #$0080
    bcc @addFlightX
    eor #$FF7F
@addFlightX:
    adc z:flightX
    and #$0FFF
    sta a:roamerX
    lda a:roamerPhase
    and #$007F
    ora #$0100
    eor #$FFFF
    adc z:flightY
    and #$0FFF
    sta a:roamerY
    rtl

; Draws the roaming sprite (World_BuildOam) when flightMode bit 6 and not autoFlightActive: every 512
; frames without contact a new drift (roamerDriftSeed += $4B, roamerDriftTimer = seed & $3F; 6 units a
; frame, way by seed bits 6/7); WorldMap_ProjectPoint at height $D0; off screen it clears
; flightNoViewSwitch / flightFrozen and lowers roamerContact. On screen: piece list by distance
; (WorldMap_RoamerPieceLists, Oam_AddPieceList), flightNoViewSwitch bit 7, and in the overhead view
; controllerNewButtons bit 4. Within $40 of Flammie in x and y at flightAltitude >= $B8, roamerContact counts
; up to $5B, then flightFrozen counts up each frame (while non-zero a second 2-piece list is drawn, from $80
; on brightness fades); when it wraps to 0: mapChangeFlags = 1, flightView bit 7, stack reset to $01FF and
; jml WorldMap_EnterFieldAtDestination with A = $0A. In: Y = oamBuffer offset. Out: Y past the added
; sprites. RTL.
WorldMap_DrawRoamingSprite:
    rep #$10
    .i16
    sep #$20
    .a8
    lda z:autoFlightActive
    bne @return
    lda z:flightMode
    bit #$40
    bne @active
@return:
    rtl
@active:
    lda z:frameCounter
    and #$FF
    bne @drift
    lda z:frameCounter+1
    lsr a
    bcs @drift
    lda z:roamerContact
    bne @drift
    lda z:roamerDriftSeed
    clc
    adc #$4B
    sta z:roamerDriftSeed
    and #$3F
    sta z:roamerDriftTimer
@drift:
    lda z:roamerDriftTimer
    beq @project
    dec z:roamerDriftTimer
    rep #$20
    .a16
    lda a:roamerX
    bit z:roamerDriftSeed-1             ; 16-bit bit: V = roamerDriftSeed bit 6
    bvc @driftLeft
    clc
    adc #$0006
    bra @storeX
@driftLeft:
    sec
    sbc #$0006
@storeX:
    and #$0FFF
    sta a:roamerX
    lda a:roamerY
    bit z:roamerDriftSeed-1             ; 16-bit bit: N = roamerDriftSeed bit 7
    bmi @driftUp
    clc
    adc #$0006
    bra @storeY
@driftUp:
    sec
    sbc #$0006
@storeY:
    and #$0FFF
    sta a:roamerY
    sep #$20
    .a8
@project:
    phy
    lda #$D0
    sta z:projPointHeight
    rep #$20
    .a16
    lda a:roamerX
    sta z:projPointX
    lda a:roamerY
    sta z:projPointY
    jsr WorldMap_ProjectPoint
    ply
    bcc @visible
    sep #$20
    .a8
    stz z:flightNoViewSwitch
    stz z:flightFrozen
    lda z:roamerContact
    beq @offScreenDone
    dec z:roamerContact
@offScreenDone:
    rtl
@visible:
    rep #$20
    .a16
    and #$0007
    asl a
    tax
    lda f:WorldMap_RoamerPieceLists,x
    tax
    lda z:projPointX
    bpl @compareX
    eor #$FFFF
@compareX:
    cmp #$0040
    bcs @noContact
    lda z:projPointY
    bpl @compareY
    eor #$FFFF
@compareY:
    cmp #$0040
    bcs @noContact
    sep #$20
    .a8
    lda z:flightAltitude
    cmp #$B8
    bcc @noContact
    lda z:roamerContact
    inc a
    cmp #$5C
    bcc @countContact
    lda z:flightFrozen
    adc #$00
    sta z:flightFrozen
    bne @drawPieces
    lda #$01
    sta z:mapChangeFlags
    lda #$80
    tsb z:flightView
    ldx #$01FF
    txs                                 ; resets the stack: the world map loop is left for good
    rep #$30
    .a16
    lda #$000A
    jml WorldMap_EnterFieldAtDestination
@countContact:
    inc z:roamerContact
    bra @drawPieces
@noContact:
    sep #$20
    .a8
    lda z:roamerContact
    beq @drawPieces
    dec z:roamerContact
@drawPieces:
    lda #$80
    tsb z:flightNoViewSwitch
    bit z:flightView
    bpl @addPieces
    lda #$10
    tsb z:controllerNewButtons
@addPieces:
    sep #$20
    lda f:$C00000 | (^WorldMap_RoamerPieceData << 16),x
    inx
    sta z:pieceListLeft
    sta z:roamerPieceCountCopy
    stz z:pieceListLeft+1
    jsr Oam_AddPieceList
    sep #$20
    lda z:flightFrozen
    beq @done
    bpl @drawShadow
    lsr a
    lsr a
    lsr a
    and #$0F
    eor #$0F
    sta z:brightness
    lda #$7F
@drawShadow:
    asl a
    sta a:WRMPYA
    lda z:projScreenY
    adc #$20
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
    adc #$E4
    sta z:projScreenY
    rep #$20
    .a16
    lda z:frameCounter
    lsr a
    and #$0006
    tax
    lda f:WorldMap_RoamerBlinkLists,x
    tax
    lda #$0002
    sta z:pieceListLeft
    jsr Oam_AddPieceList
@done:
    rtl

; Adds a piece list (4 bytes a piece: y offset, x offset, tile / attribute word; bank $C2) to oamBuffer
; at Y around the screen point projScreenX / projScreenY; a piece whose position leaves 0-255 is dropped.
; In: X = list, Y = oamBuffer offset, pieceListLeft = count. Out: Y past the added sprites. RTS.
Oam_AddPieceList:
    sep #$20
    .a8
    lda f:$C00000 | (^WorldMap_RoamerPieceData << 16),x
    bpl @positiveY
    clc
    adc z:projScreenY
    bcc @nextPiece
    bcs @addX
@positiveY:
    clc
    adc z:projScreenY
    bcs @nextPiece
@addX:
    xba
    lda f:1 + ($C00000 | (^WorldMap_RoamerPieceData << 16)),x
    bpl @positiveX
    clc
    adc z:projScreenX
    bcc @nextPiece
    bcs @storePiece
@positiveX:
    clc
    adc z:projScreenX
    bcs @nextPiece
@storePiece:
    rep #$20
    .a16
    sta a:oamBuffer+OamEntry::posX,y
    lda f:2 + ($C00000 | (^WorldMap_RoamerPieceData << 16)),x
    sta a:oamBuffer+OamEntry::tile,y
    iny
    iny
    iny
    iny
@nextPiece:
    inx
    inx
    inx
    inx
    dec z:pieceListLeft
    bne Oam_AddPieceList
    rts

; Projects a world point for the roaming sprite with the current heading. In: projPointX / projPointY
; (replaced by the distances from flightX / flightY, wrapped to -$800..$7FF), projPointHeight.
; Visible when 8 <= depth in front < $200, |lateral| < $150, the scaled x stays within 128 of the
; centre and the height (flightAltitude - projPointHeight, scaled, off perspM7AdHdma) lands on screen
; below line $20. Out: carry set = not visible; else carry clear, projScreenX / projScreenY set and
; A = size index 7 - distance / 32 (0-7, near = 7). 8-bit A. RTS.
WorldMap_ProjectPoint:
    rep #$30
    .a16
    .i16
    lda z:flightX
    and #$0FFF
    sta z:projFlightX
    lda z:flightY
    and #$0FFF
    sta z:projFlightY
    lda z:projPointX
    sec
    sbc z:projFlightX
    bpl @dxPositive
    cmp #$F801
    bcs @storeDx
    adc #$1000
    bra @storeDx
@dxPositive:
    cmp #$0800
    bcc @storeDx
    sbc #$1000
@storeDx:
    sta z:projPointX
    lda z:projPointY
    sec
    sbc z:projFlightY
    bpl @dyPositive
    cmp #$F801
    bcs @storeDy
    adc #$1000
    bra @storeDy
@dyPositive:
    cmp #$0800
    bcc @storeDy
    sbc #$1000
@storeDy:
    sta z:projPointY
    lda z:flightHeading
    and #$00FF
    asl a
    tay
    eor #$01FE
    inc a
    inc a
    tax
    lda #$0100
    bit z:flightHeading
    beq @readSine
    phy
    phx
    ply
    plx
@readSine:
    lda a:.loword(SineQuarterTable),y
    sta z:projSine
    lda a:.loword(SineQuarterTable),x
    sta z:projCosine
    sep #$20
    .a8
    lda z:projSine+1
    beq @testCosineOne
    lda z:projCosine
    sta a:WRMPYA
    jsr WorldMap_RotateTermsB
    ldx z:projPointX
    stx z:projDxSin
    ldx z:projPointY
    stx z:projDySin
    bra @rotate
@testCosineOne:
    lda z:projCosine+1
    beq @bothFractional
    lda z:projSine
    sta a:WRMPYA
    jsr WorldMap_RotateTermsA
    ldx z:projPointX
    stx z:projDxCos
    ldx z:projPointY
    stx z:projDyCos
    bra @rotate
@bothFractional:
    lda z:projCosine
    sta a:WRMPYA
    ldy z:projSine
    jsr WorldMap_RotateTermsB
    tya
    sta a:WRMPYA
    jsr WorldMap_RotateTermsA
@rotate:
    rep #$20
    .a16
    lda z:flightHeading+1
    lsr a
    bcc @quadrants0And2
    lsr a
    bcs @quadrant3
    lda z:projDxCos
    clc
    adc z:projDySin
    eor #$FFFF
    inc a
    sta z:projLateral
    lda z:projDxSin
    sec
    sbc z:projDyCos
    bra @storeDepth
@quadrant3:
    lda z:projDxCos
    clc
    adc z:projDySin
    sta z:projLateral
    lda z:projDyCos
    sec
    sbc z:projDxSin
    bra @storeDepth
@quadrants0And2:
    lsr a
    bcc @quadrant0
    lda z:projDySin
    sec
    sbc z:projDxCos
    sta z:projLateral
    lda z:projDyCos
    clc
    adc z:projDxSin
    eor #$FFFF
    inc a
    bra @storeDepth
@quadrant0:
    lda z:projDxCos
    sec
    sbc z:projDySin
    sta z:projLateral
    lda z:projDyCos
    clc
    adc z:projDxSin
@storeDepth:
    sta z:projDepth
    bmi @inFront
@notVisible:
    sec
    rts
@inFront:
    eor #$FFFF
    inc a
    cmp #$0200
    bcs @notVisible
    cmp #$0008
    bcc @notVisible
    lsr a
    sta z:projDistance
    lda z:projLateral
    bpl @testLateral
    eor #$FFFF
    inc a
@testLateral:
    cmp #$0150
    bcs @notVisible
    lsr a
    sta z:projLateralHalf
    lsr a
    lsr a
    eor #$FFFF
    sec
    adc z:projLateralHalf
    xba
    sta a:WRDIVL
    sep #$20
    .a8
    lda z:projDistance
    eor #$FF
    inc a
    lsr a
    lsr a
    lsr a
    adc z:projDistance
    sta a:WRDIVB
    rep #$20
    .a16
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDDIVL
    cmp #$0080
    bcs @notVisible
    sep #$20
    .a8
    clc
    bit z:projLateral+1
    bpl @centreX
    eor #$FF
@centreX:
    adc #$80
    sta z:projScreenX
    stz z:projAboveFlag
    lda z:flightAltitude
    sec
    sbc z:projPointHeight
    bcs @divideHeight
    eor #$FF
    inc a
    dec z:projAboveFlag
@divideHeight:
    stz a:WRDIVL
    lsr a
    lsr a
    lsr a
    sta a:WRDIVH
    lda z:projDistance
    sta a:WRDIVB
    rep #$20
    .a16
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDDIVL
    cmp #$0080
    bcc @scaleY
@offScreenY:
    sec
    rts
@scaleY:
    sep #$20
    .a8
    bit z:projAboveFlag
    bpl @below
    eor #$FF
    clc
    adc a:perspM7AdHdma
    bmi @offScreenY
    bra @testTop
@below:
    clc
    adc a:perspM7AdHdma
    bcs @offScreenY
@testTop:
    sec
    sbc #$20
    bcc @offScreenY
    xba
    lda z:projDistance
    xba
    sta z:projScreenY
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    eor #$07
    clc
    rts

; Sine terms of the rotation: projDySin = projPointY * WRMPYA / 256, projDxSin = projPointX * WRMPYA / 256
; (Math_MultiplySigned). In: WRMPYA = sine fraction. 8-bit A, 16-bit X. RTS.
WorldMap_RotateTermsA:
    ldx z:projPointY
    jsr Math_MultiplySigned
    stx z:projDySin
    ldx z:projPointX
    jsr Math_MultiplySigned
    stx z:projDxSin
    rts

; Cosine terms of the rotation: projDxCos = projPointX * WRMPYA / 256, projDyCos = projPointY * WRMPYA
; / 256 (Math_MultiplySigned). In: WRMPYA = cosine fraction. 8-bit A, 16-bit X. RTS.
WorldMap_RotateTermsB:
    ldx z:projPointX
    jsr Math_MultiplySigned
    stx z:projDxCos
    ldx z:projPointY
    jsr Math_MultiplySigned
    stx z:projDyCos
    rts

; Signed multiply by a fraction: X = X * WRMPYA / 256. In: X (16-bit, signed), WRMPYA (unsigned byte);
; the sign is taken from the N flag of the caller's ldx. 8-bit A. RTS.
Math_MultiplySigned:
    bpl @positive
    txa
    .a8
    eor #$FF
    clc
    adc #$01
    sta a:WRMPYB
    phx
    pla
    stz z:mulHighPartial+1
    lda a:RDMPYH
    sta z:mulHighPartial
    pla
    eor #$FF
    adc #$00
    sta a:WRMPYB
    clc
    rep #$20
    .a16
    lda z:mulHighPartial
    adc a:RDMPYL
    eor #$FFFF
    inc a
    tax
    sep #$20
    .a8
    rts
@positive:
    txa
    sta a:WRMPYB
    phx
    pla
    stz z:mulHighPartial+1
    lda a:RDMPYH
    sta z:mulHighPartial
    pla
    sta a:WRMPYB
    clc
    rep #$20
    .a16
    lda z:mulHighPartial
    adc a:RDMPYL
    tax
    sep #$20
    .a8
    rts
