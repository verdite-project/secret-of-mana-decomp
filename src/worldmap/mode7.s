; worldmap/mode7.s
; C0:900A-C0:939F  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export WorldMap_AimAtTarget, WorldMap_UpdateMode7, WorldMap_SetRotationMatrix
.export WorldMap_SetQuadrantSigns, WorldMap_LookupSinCos

; Heading toward the target from autoFlightX/Y (|dx|/2, |dy|/2): the smaller over the larger, x16,
; on the divider (clamped to 16), looked up in WorldMap_ArctanTable and inverted (eor $FF) when the
; two were swapped; which of x or y is the numerator depends on bit 0 of the quadrant already
; in flightHeading+1. Out: flightHeading low byte and autoFlightHeading (both bytes).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_AimAtTarget:
    rep #$20
    .a16
    lda z:autoFlightX
    sta z:aimNumerator
    lda z:flightHeading+1
    lsr a
    lda z:autoFlightY
    bcc @setDenominator
    sta z:aimNumerator
    lda z:autoFlightX
@setDenominator:
    sta z:aimDenominator
    stz z:aimSwapped
@reduceLoop:
    lda z:aimNumerator
    cmp #$0100
    bcs @halveBoth
    lda z:aimDenominator
    cmp #$0100
    bcc @compare
@halveBoth:
    lsr z:aimNumerator
    lsr z:aimDenominator
    bra @reduceLoop
@compare:
    lda z:aimNumerator
    cmp z:aimDenominator
    bcc @divide
    pha
    lda z:aimDenominator
    sta z:aimNumerator
    pla
    sta z:aimDenominator
    dec z:aimSwapped
@divide:
    lda z:aimNumerator
    asl a
    asl a
    asl a
    asl a
    sta a:WRDIVL
    sep #$20
    .a8
    lda z:aimDenominator
    sta a:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDDIVL
    cmp #$11
    bcc @lookUp
    lda #$10
@lookUp:
    sep #$10
    .i8
    tax
    lda f:WorldMap_ArctanTable,x
    bit z:aimSwapped
    bpl @storeHeading
    eor #$FF
@storeHeading:
    sta z:autoFlightHeading
    sta z:flightHeading
    lda z:flightHeading+1
    sta z:autoFlightHeading+1
    rts

; 17 angle bytes: heading offset for a dy/dx ratio of n/16.
WorldMap_ArctanTable:
    .incbin "assets/misc/world_arctan.bin"

; Builds the Mode 7 parameters for the frame: sin/cos of the heading, quadrant signs; overhead
; view: jmp WorldMap_CalcFlatScale; perspective view: per-line matrix tables for the HDMA into
; the buffer not on screen: hdmaState bit 2 set -> buffer 0 (perspM7ALines0.., perspM7ATail0..),
; then hdmaState = $80; clear -> buffer 1, hdmaState = $84. Starts the first division the fill
; loop reads.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_UpdateMode7:
    rep #$20
    .a16
    lda z:flightHeading
    jsr WorldMap_LookupSinCos
    jsr WorldMap_SetQuadrantSigns
    sep #$30
    .a8
    .i8
    bit z:flightView
    bpl @perspective
    jmp WorldMap_CalcFlatScale
@perspective:
    lda #$00
    sta a:WRDIVL
    lda #$0F
    sta a:WRDIVH
    lda z:flightAltitude
    lsr a
    lsr a
    sta a:WRDIVB
    stz z:perspLineRow
    lda z:flightY
    sec
    sbc #$28
    sta z:perspLineRow+1
    lda z:flightY+1
    and #$03
    sbc #$01
    sta z:perspLineRow+2
    lda a:RDDIVL
    sta z:perspRowStep
    lda a:RDDIVH
    sta z:perspRowStep+1
    lda z:flightAltitude
    lsr a
    lsr a
    stz a:WRDIVL
    sta a:WRDIVH
    inc a
    sta z:perspLineDivisor
    sta a:WRDIVB
    sec
    sbc #$18
    bcs @storeLastLine
    lda #$00
@storeLastLine:
    sta z:perspLastLine
    ldy #$00
    ldx #$02
    lda #$04
    bit z:hdmaState
    rep #$20
    .a16
    bne @buffer0
    jmp WorldMap_FillPerspectiveTables1Done
@buffer0:
    jsr WorldMap_FillPerspectiveTables0
    ldx #$80
    stx z:hdmaState
    rts

; Fills perspective HDMA buffer 0: per scan line the map row (perspRowLines0 / perspRowTail0) and
; the Mode 7 matrix (cosScaled / sinScaled times 1 / distance from the hardware divider, signs
; from matrixSigns) into perspM7A/B/CLines0, then perspM7A/B/CTail0. In: 16-bit A, 8-bit X = 2,
; perspRowStep / perspLineRow / perspLineDivisor / perspLastLine set and a division running
; (WorldMap_UpdateMode7). The first part runs until X wraps to 0, the tail at least once and
; until X >= perspLastLine. Carry is not cleared before the row adds.
WorldMap_FillPerspectiveTables0:
    lda z:perspLineRow+1
    sta a:perspRowLines0
@upperLoop:
    lda z:perspRowStep
    adc z:perspLineRow
    sta z:perspLineRow
    bcc @upperRow
    inc z:perspLineRow+2
@upperRow:
    lda z:perspLineRow+1
    sta a:perspRowLines0,x
    ldy a:RDDIVL
    sty a:WRMPYA
    ldy z:cosScaled
    sty a:WRMPYB
    inc z:perspLineDivisor
    ldy z:sinScaled
    lda a:RDMPYL
    sty a:WRMPYB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:matrixSigns-1
    bpl @upperCos
    .a16
    eor #$FFFF
@upperCos:
    sta a:perspM7ALines0,x
    lda a:RDMPYL
    ldy z:perspLineDivisor
    sty a:WRDIVB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:matrixSigns-1
    bvc @upperSinFlip
    sta a:perspM7BLines0,x
    eor #$FFFF
    sta a:perspM7CLines0,x
    inx
    inx
    bne @upperLoop
    beq @lowerLoop
@upperSinFlip:
    sta a:perspM7CLines0,x
    eor #$FFFF
    sta a:perspM7BLines0,x
    inx
    inx
    bne @upperLoop
@lowerLoop:
    lda z:perspRowStep
    adc z:perspLineRow
    sta z:perspLineRow
    bcc @lowerRow
    inc z:perspLineRow+2
@lowerRow:
    lda z:perspLineRow+1
    sta a:perspRowTail0,x
    ldy a:RDDIVL
    sty a:WRMPYA
    ldy z:cosScaled
    sty a:WRMPYB
    inc z:perspLineDivisor
    ldy z:sinScaled
    lda a:RDMPYL
    sty a:WRMPYB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:matrixSigns-1
    bpl @lowerCos
    eor #$FFFF
@lowerCos:
    sta a:perspM7ATail0,x
    lda a:RDMPYL
    ldy z:perspLineDivisor
    sty a:WRDIVB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:matrixSigns-1
    bvc @lowerSinFlip
    sta a:perspM7BTail0,x
    eor #$FFFF
    sta a:perspM7CTail0,x
    inx
    inx
    cpx z:perspLastLine
    bcc @lowerLoop
    rts
@lowerSinFlip:
    sta a:perspM7CTail0,x
    eor #$FFFF
    sta a:perspM7BTail0,x
    inx
    inx
    cpx z:perspLastLine
    bcc @lowerLoop
    rts

; Fills buffer 1 and marks it ready (hdmaState = $84).
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_FillPerspectiveTables1Done:
    jsr WorldMap_FillPerspectiveTables1
    .i8
    ldx #$84
    stx z:hdmaState
    rts

; Fills perspective HDMA buffer 1 (perspRowLines1 / perspM7A-CLines1 and the ..Tail1 tables); same
; code and inputs as WorldMap_FillPerspectiveTables0.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_FillPerspectiveTables1:
    lda z:perspLineRow+1
    sta a:perspRowLines1
@upperLoop:
    lda z:perspRowStep
    adc z:perspLineRow
    sta z:perspLineRow
    bcc @upperRow
    inc z:perspLineRow+2
@upperRow:
    lda z:perspLineRow+1
    sta a:perspRowLines1,x
    ldy a:RDDIVL
    sty a:WRMPYA
    ldy z:cosScaled
    sty a:WRMPYB
    inc z:perspLineDivisor
    ldy z:sinScaled
    lda a:RDMPYL
    sty a:WRMPYB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:matrixSigns-1
    bpl @upperCos
    .a16
    eor #$FFFF
@upperCos:
    sta a:perspM7ALines1,x
    lda a:RDMPYL
    ldy z:perspLineDivisor
    sty a:WRDIVB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:matrixSigns-1
    bvc @upperSinFlip
    sta a:perspM7BLines1,x
    eor #$FFFF
    sta a:perspM7CLines1,x
    inx
    inx
    bne @upperLoop
    beq @lowerLoop
@upperSinFlip:
    sta a:perspM7CLines1,x
    eor #$FFFF
    sta a:perspM7BLines1,x
    inx
    inx
    bne @upperLoop
@lowerLoop:
    lda z:perspRowStep
    adc z:perspLineRow
    sta z:perspLineRow
    bcc @lowerRow
    inc z:perspLineRow+2
@lowerRow:
    lda z:perspLineRow+1
    sta a:perspRowTail1,x
    ldy a:RDDIVL
    sty a:WRMPYA
    ldy z:cosScaled
    sty a:WRMPYB
    inc z:perspLineDivisor
    ldy z:sinScaled
    lda a:RDMPYL
    sty a:WRMPYB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:matrixSigns-1
    bpl @lowerCos
    eor #$FFFF
@lowerCos:
    sta a:perspM7ATail1,x
    lda a:RDMPYL
    ldy z:perspLineDivisor
    sty a:WRDIVB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:matrixSigns-1
    bvc @lowerSinFlip
    sta a:perspM7BTail1,x
    eor #$FFFF
    sta a:perspM7CTail1,x
    inx
    inx
    cpx z:perspLastLine
    bcc @lowerLoop
    rts
@lowerSinFlip:
    sta a:perspM7CTail1,x
    eor #$FFFF
    sta a:perspM7BTail1,x
    inx
    inx
    cpx z:perspLastLine
    bcc @lowerLoop
    rts

; Overhead view scale, then the matrix (WorldMap_SetRotationMatrix): during a scripted flight that
; is not an arrival, autoFlightScale and then m7Cos/m7Sin x 1.5; during a spin ($3F - the
; flightSpin count; landing: scaled to about 3/8 + 1); else flightAltitude + 4. Clears
; matrixUnitTerm first.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts (directly or through the matrix).
WorldMap_CalcFlatScale:
    sep #$30
    .a8
    .i8
    lda #$00
    xba
    stz z:matrixUnitTerm
    stz z:matrixUnitTerm+1
    lda z:autoFlightActive
    beq @notTargetFlight
    lda z:flightMode
    bit #$06
    bne @notTargetFlight
    lda z:autoFlightScale
    jsr WorldMap_SetRotationMatrix
    rep #$20
    .a16
    lda z:m7Cos
    cmp #$8000
    ror a
    adc z:m7Cos
    sta z:m7Cos
    lda z:m7Sin
    cmp #$8000
    ror a
    adc z:m7Sin
    sta z:m7Sin
    rts
@notTargetFlight:
    lda z:flightSpin
    .a8
    and #$3F
    bne @spinScale
    lda z:flightAltitude
    clc
    adc #$04
    bra WorldMap_SetRotationMatrix
@spinScale:
    eor #$3F
    bit z:flightSpin
    bvs WorldMap_SetRotationMatrix
    lsr a
    lsr a
    sta z:spinScaleQuarter
    lsr a
    sec
    adc z:spinScaleQuarter
    bra WorldMap_SetRotationMatrix

; Rotation matrix for scale A (8-bit): m7Cos = 2 * (cosValue * A >> 8, or A when cosValue is
; 1.0), negated when matrixSigns bit 7; m7Sin the same from sinValue, negated when bit 6 is clear;
; hdmaState = $80 (new data for the NMI). Expects matrixUnitTerm = 0 and B (high byte of A) = 0 on
; entry (the products are moved with an 8-bit txa, then added 16-bit). Y = A.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_SetRotationMatrix:
    tay
    sty a:WRMPYA
    ldx z:cosValue
    stx a:WRMPYB
    nop
    ldx z:cosValue+1
    beq @readCos
    sty z:matrixUnitTerm
@readCos:
    ldx a:RDMPYH
    txa
    ldx z:sinValue
    stx a:WRMPYB
    rep #$20
    .a16
    clc
    adc z:matrixUnitTerm
    bit z:matrixSigns-1
    bpl @storeCos
    eor #$FFFF
    inc a
@storeCos:
    asl a
    sta z:m7Cos
    .i8
    ldx #$00
    stx z:matrixUnitTerm
    ldx z:sinValue+1
    beq @readSin
    sty z:matrixUnitTerm
@readSin:
    ldx a:RDMPYH
    txa
    clc
    adc z:matrixUnitTerm
    bit z:matrixSigns-1
    bvs @storeSin
    eor #$FFFF
    inc a
@storeSin:
    asl a
    sta z:m7Sin
    ldx #$80
    stx z:hdmaState
    rts

; Sets matrixSigns and matrixSigns2 from the heading quadrant in headingQuadrant (bits 0-1, set by
; WorldMap_LookupSinCos); shifts headingQuadrant right as it tests it.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts, 8-bit A/X/Y.
WorldMap_SetQuadrantSigns:
    sep #$30
    .a8
    .i8
    lda #$02
    bit z:headingQuadrant
    beq @quadrant0or1
    lsr z:headingQuadrant
    bcc @quadrant2
    bcs @quadrant3
@quadrant0or1:
    lsr z:headingQuadrant
    bcs @quadrant1
    lda #$40
    sta z:matrixSigns
    lda #$00
    sta z:matrixSigns2
    rts
@quadrant1:
    lda #$C0
    sta z:matrixSigns
    lda #$80
    sta z:matrixSigns2
    rts
@quadrant2:
    lda #$80
    sta z:matrixSigns
    lda #$C0
    sta z:matrixSigns2
    rts
@quadrant3:
    lda #$00
    sta z:matrixSigns
    lda #$40
    sta z:matrixSigns2
    rts

; Sine and cosine of a 10-bit angle from SineQuarterTable. In: A = angle (16-bit). Out:
; sinValue/cosValue, x0.625 in sinScaled/cosScaled (also in Y/X), headingQuadrant = angle bits
; 8-9 (high byte of sinCosAngle); returns with 8-bit index.
WorldMap_LookupSinCos:
    rep #$30
    .a16
    .i16
    sta z:sinCosAngle
    and #$00FF
    asl a
    tay
    eor #$01FE
    inc a
    inc a
    tax
    lda #$0100
    bit z:sinCosAngle
    beq @readTable
    phy
    phx
    ply
    plx
@readTable:
    lda a:.loword(SineQuarterTable),y
    sta z:sinValue
    lsr a
    lsr a
    adc z:sinValue
    lsr a
    tay
    lda a:.loword(SineQuarterTable),x
    sta z:cosValue
    lsr a
    lsr a
    adc z:cosValue
    lsr a
    tax
    sep #$10
    .i8
    sty z:sinScaled
    stx z:cosScaled
    rts
