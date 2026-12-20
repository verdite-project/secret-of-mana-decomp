; engine/engine_c0900a.s
; C0:900A-C0:A462  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export WorldMap_AimAtTarget, WorldMap_UpdateMode7, WorldMap_SetRotationMatrix
.export WorldMap_SetQuadrantSigns, WorldMap_LookupSinCos, Joy_PollSaveRegs, Joy_Poll
.export WorldMap_InitShadowWindow, WorldMap_UpdateShadowWindow, WorldMap_PrepareLineUploads
.export WorldMap_NmiUploadLines, WorldMap_InstallUnpacker, WorldMap_DrawInitialView
.export WorldMap_UnpackRowAt, WorldMap_DrawFlammie, WorldMap_InitFlammieSprite
.export WorldMap_SetFlammiePoseNow, WorldMap_SelectFlammiePose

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
; (WorldMap_UpdateMode7). The first part runs until X wraps to 0, the tail until X =
; perspLastLine. Carry is not cleared before the row adds.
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
; hdmaState = $80 (new data for the NMI). Expects matrixUnitTerm = 0 on entry. Y = A.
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

; Joy_Poll with D = 0 and DB = 0, saving P, D and DB.
; Entered with A 16-bit, X/Y 16-bit (traced); falls through into the next routine.
Joy_PollSaveRegs:
    php
    phd
    phb
    rep #$20
    .a16
    lda #$0000
    tcd
    sep #$20
    .a8
    pha
    plb
    jsr Joy_Poll
    plb
    pld
    plp
    rts

; Soft reset (L + R + Select + Start on any controller): jsl to the boot code.
Joy_SoftReset:
    clc
    jsl Boot_ResetFar
    .byte $60

; Reads the pads (Joy_ReadHardware) into joypadHeld; a pad word with any of bits
; 0-3 set (not a standard pad) is zeroed; L+R+Select+Start resets. Applies the
; button configs, then packs each pad as A X L R B Y Select Start and ORs the
; newly pressed bits into controllerNewButtons (kept until consumed).
; In: D = 0, 8-bit A. Uses joypadPrevious.
Joy_Poll:
    sep #$20
    .a8
    jsr Joy_ReadHardware
    rep #$20
    .a16
    lda z:joypadHeld
    bit #$000F
    beq @checkReset1
    stz z:joypadHeld
@checkReset1:
    cmp #$3030
    beq Joy_SoftReset
    lda z:joypadHeld+2
    bit #$000F
    beq @checkReset2
    stz z:joypadHeld+2
@checkReset2:
    cmp #$3030
    beq Joy_SoftReset
    lda z:joypadHeld+4
    bit #$000F
    beq @checkReset3
    stz z:joypadHeld+4
@checkReset3:
    cmp #$3030
    beq Joy_SoftReset
    jsr Joy_ApplyButtonConfigs
    lda z:joypadHeld+5
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:joypadHeld+4
    sta z:packedPads+2
    lda z:joypadHeld+3
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:joypadHeld+2
    sta z:packedPads+1
    lda z:joypadHeld+1
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:joypadHeld
    sta z:packedPads
    eor z:joypadPrevious
    and z:packedPads
    ora z:controllerNewButtons
    sta z:controllerNewButtons
    lda z:packedPads+1
    eor z:joypadPrevious+1
    and z:packedPads+1
    ora z:controllerNewButtons+1
    sta z:controllerNewButtons+1
    lda z:packedPads+2
    eor z:joypadPrevious+2
    and z:packedPads+2
    ora z:controllerNewButtons+2
    sta z:controllerNewButtons+2
    lda z:packedPads
    sta z:joypadPrevious
    lda z:packedPads+1
    sta z:joypadPrevious+1
    lda z:packedPads+2
    sta z:joypadPrevious+2
    rts

; Applies controllerConfig to each of the three pads whose config byte is nonzero and which has a
; button down (Joy_RemapButtons on its joypadHeld word).
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts, 8-bit A/X/Y.
Joy_ApplyButtonConfigs:
    sep #$30
    .a8
    .i8
    ldx z:controllerConfig
    beq @pad2
    lda z:joypadHeld+1
    ora z:joypadHeld
    beq @pad2
    lda z:joypadHeld+1
    ldy z:joypadHeld
    jsr Joy_RemapButtons
    sta z:joypadHeld+1
    sty z:joypadHeld
@pad2:
    ldx z:controllerConfig+1
    beq @pad3
    lda z:joypadHeld+3
    ora z:joypadHeld+2
    beq @pad3
    lda z:joypadHeld+3
    ldy z:joypadHeld+2
    jsr Joy_RemapButtons
    sta z:joypadHeld+3
    sty z:joypadHeld+2
@pad3:
    ldx z:controllerConfig+2
    beq @done
    lda z:joypadHeld+5
    ora z:joypadHeld+4
    beq @done
    lda z:joypadHeld+5
    ldy z:joypadHeld+4
    jsr Joy_RemapButtons
    sta z:joypadHeld+5
    sty z:joypadHeld+4
@done:
    rts

; Rearranges one pad word by its config byte. In: A = high byte (B Y Sel Start Up Down Left Right),
; Y = low byte (A X L R), X = config: bits 6-7 exchange A/B and X/Y between the bytes, bit 5 B<->Y,
; bit 4 A<->X, bit 3 X<->B, bit 2 Y<->A, bit 0 flips Left/Right, bit 1 Up/Down (when either is
; down). Out: A = high, Y = low. Uses z:$02-$03.
Joy_RemapButtons:
    sta z:remapPadHigh
    txa
    .a8
    and #$C0
    beq @bits4and5
    sta z:remapSwapMask
    tya
    eor z:remapPadHigh
    and z:remapSwapMask
    sta z:remapSwapMask
    eor z:remapPadHigh
    sta z:remapPadHigh
    tya
    eor z:remapSwapMask
    tay
@bits4and5:
    txa
    and #$30
    beq @bits2and3
    bit #$20
    beq @exchangeLow67
    lda z:remapPadHigh
    and #$C0
    beq @testBit4
    cmp #$C0
    beq @testBit4
    lda z:remapPadHigh
    eor #$C0
    sta z:remapPadHigh
@testBit4:
    txa
    bit #$10
    beq @bits2and3
@exchangeLow67:
    tya
    and #$C0
    beq @bits2and3
    cmp #$C0
    beq @bits2and3
    tya
    eor #$C0
    tay
@bits2and3:
    txa
    and #$0C
    beq @bits0and1
    bit #$08
    beq @compareHigh6Low7
    tya
    bit #$40
    beq @lowBit6Clear
    bit z:remapPadHigh
    bmi @testBit2
    bpl @swapLow6High7
@lowBit6Clear:
    bit z:remapPadHigh
    bpl @testBit2
@swapLow6High7:
    lda z:remapPadHigh
    eor #$80
    sta z:remapPadHigh
    tya
    eor #$40
    tay
@testBit2:
    txa
    bit #$04
    beq @bits0and1
@compareHigh6Low7:
    lda z:remapPadHigh
    bit #$40
    beq @highBit6Clear
    tya
    bmi @bits0and1
    bpl @swapHigh6Low7
@highBit6Clear:
    tya
    bpl @bits0and1
@swapHigh6Low7:
    lda z:remapPadHigh
    eor #$40
    sta z:remapPadHigh
    tya
    eor #$80
    tay
@bits0and1:
    txa
    and #$03
    beq @done
    lsr a
    bcc @testBit1
    lda z:remapPadHigh
    bit #$03
    beq @testBit1
    eor #$03
    sta z:remapPadHigh
@testBit1:
    txa
    bit #$02
    beq @done
    lda z:remapPadHigh
    bit #$0C
    beq @done
    eor #$0C
    sta z:remapPadHigh
@done:
    lda z:remapPadHigh
    rts

; Reads the pads through Joy_ReadMultitap (multitap aware; A = 0 back means none). Without a
; multitap, a third controller that had characters is dropped: controllerCharMask+2 = 0, and
; controllerMask / heldControllerMask are cleared on the actor at X = (old mask & 6) << 8 (bit 1
; -> actor 1, bit 2 -> actor 2); if controllers 1 and 2 then drive nobody,
; Controller_ToggleCharacterFar with X = 0.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Joy_ReadHardware:
    php
    jsl Joy_ReadMultitap
    plp
    .a8
    and #$FF
    beq @noMultitap
@return:
    rts
@noMultitap:
    lda z:controllerCharMask+2
    beq @return
    stz z:controllerCharMask+2
    and #$06
    xba
    phb
    lda #$7E
    pha
    plb
    rep #$10
    .i16
    lda #$00
    tax
    stz a:.loword(actors+Actor::controllerMask),x
    stz a:.loword(actors+Actor::heldControllerMask),x
    plb
    lda z:controllerCharMask+1
    ora z:controllerCharMask
    bne @return
    sep #$30
    .i8
    ldx #$00
    jsl Controller_ToggleCharacterFar
    rts

; Shadow window set-up: shadowWindowState = 0, W12SEL = 0; builds the 16-line shape in
; shadowWindowLines+2 (left = $80 - w, right = w | $80, w from WorldMap_ShadowScaleTables), the
; two list headers (count 1) and DMA channel 7 from WorldMap_ShadowHdmaParams.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_InitShadowWindow:
    sep #$30
    .a8
    .i8
    lda #$00
    sta z:shadowWindowState
    sta a:W12SEL
    ldx #$00
    ldy #$00
@lineLoop:
    lda a:.loword(WorldMap_ShadowScaleTables),y
    sta z:shadowHalfWidth
    ora #$80
    sta a:shadowWindowLines+3,x
    lda #$80
    sec
    sbc z:shadowHalfWidth
    sta a:shadowWindowLines+2,x
    inx
    inx
    iny
    cpx #$20
    bcc @lineLoop
    lda #$01
    sta a:shadowWindowLines
    sta a:shadowWindowLines+32
    lda #$00
    sta a:shadowWindowLines+1
    sta a:shadowWindowLines+33
    ldx #$00
@dmaParamLoop:
    lda a:.loword(WorldMap_ShadowHdmaParams),x
    sta a:DMAP7,x
    inx
    cpx #$08
    bcc @dmaParamLoop
    rts

; DMA channel 7 register values for the shadow window (8 bytes).
WorldMap_ShadowHdmaParams:
    .byte $41, $26, $20, $18, $00, $00, $00, $00

WorldMap_UnusedBytes2:
    .byte $00, $00, $00, $00

; Shadow under Flammie in the perspective view: skipped in the overhead view, in scripted flight
; and while shadowWindowState is nonzero, and above altitude $70. Picks shadowLine and a width
; table by altitude (WorldMap_ShadowLineByAltitude / WorldMap_ShadowWidthTables), a scale table
; (WorldMap_ShadowScaleTables; +$20 on alternate 8-frame spans while Up/Down is held without
; Left/Right, +$10 moving backward) and a centre table by Left/Right
; (WorldMap_ShadowCentreTables), writes shadowHdmaTable and the 16 lines of shadowWindowLines,
; A1TL7 = $20, and sets shadowWindowState = 1 (the NMI turns the window on).
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_UpdateShadowWindow:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx z:flightView
    bpl @perspective
@return:
    rts
@perspective:
    lda z:autoFlightActive
    bne @return
    ldx z:shadowWindowState
    bne @return
    lda #shadowWindowLines
    sta a:shadowHdmaTable+1
    sta a:shadowHdmaTable+4
    lda #shadowWindowLines+2
    sta a:shadowHdmaTable+7
    lda #.loword(WorldMap_ShadowScaleTables)
    sta z:shadowScalePtr
    sep #$20
    .a8
    lda z:joypadHeld+1
    and #$03
    bne @checkAltitude
    lda z:joypadHeld+1
    and #$0C
    beq @checkAltitude
    rep #$20
    .a16
    lda z:frameCounter
    asl a
    asl a
    and #$0020
    clc
    adc z:shadowScalePtr
    sta z:shadowScalePtr
    sep #$20
    .a8
@checkAltitude:
    lda z:flightAltitude
    cmp #$70
    bcs @return
    lsr a
    lsr a
    sec
    sbc #$04
    tax
    cpx #$18
    bcc @lineByAltitude
    ldx #$17
@lineByAltitude:
    lda a:.loword(WorldMap_ShadowLineByAltitude),x
    sta z:shadowLine
    txa
    cmp #$10
    bcc @widthTable
    lda #$0F
    tax
@widthTable:
    asl a
    asl a
    asl a
    asl a
    rep #$20
    .a16
    and #$00FF
    adc #.loword(WorldMap_ShadowWidthTables)
    sta z:shadowWidthPtr
    sep #$20
    .a8
    lda #$00
    sta z:shadowLineHigh
    lda #$00
    sta a:shadowHdmaTable+9
    lda #$91
    sta a:shadowHdmaTable+6
    lda #$7F
    sta a:shadowHdmaTable
    lda z:shadowLine
    sec
    sbc #$8F
    sta a:shadowHdmaTable+3
    lda #$20
    sta a:A1TL7
    lda #$01
    sta z:shadowWindowState
    sep #$30
    lda z:joypadHeld+1
    tay
    and #$03
    tax
    lda z:moveDirection
    cmp #$04
    bne @pickCentre
    rep #$20
    .a16
    lda z:shadowScalePtr
    clc
    adc #$0010
    sta z:shadowScalePtr
@pickCentre:
    rep #$20
    lda #.loword(WorldMap_ShadowCentreTables)
    cpx #$00
    beq @storeCentre
    lda #.loword(WorldMap_ShadowCentreTables+$10)
    cpx #$02
    beq @storeCentre
    lda #.loword(WorldMap_ShadowCentreTables+$20)
@storeCentre:
    sta z:shadowCentrePtr
    lda #shadowWindowLines+2
    sta z:shadowLinePtr
    lda #$0001
    ldy #$20
@clearLoop:
    sta (shadowLinePtr),y
    dey
    dey
    bpl @clearLoop
    stz z:shadowRow
    sep #$20
    .a8
@rowLoop:
    ldy z:shadowRow
    lda (shadowWidthPtr),y
    beq @nextRow
    tax
    lda (shadowScalePtr),y
    sta a:WRMPYA
    stx a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYL
    asl a
    lda a:RDMPYH
    rol a
    sta z:shadowHalfWidth
    clc
    adc (shadowCentrePtr),y
    xba
    lda (shadowCentrePtr),y
    sec
    sbc z:shadowHalfWidth
    rep #$20
    .a16
    ldy #$00
    sta (shadowLinePtr),y
    sep #$20
    .a8
    inc z:shadowLinePtr
    inc z:shadowLinePtr
@nextRow:
    inc z:shadowRow
    lda z:shadowRow
    cmp #$10
    bcc @rowLoop
    rts

WorldMap_ShadowCentreTables:
    .byte $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80
    .byte $70, $72, $74, $76, $78, $7A, $7C, $7E, $80, $82, $84, $85, $87, $88, $89, $8A
    .byte $90, $8E, $8C, $8A, $88, $86, $84, $82, $80, $7E, $7D, $7B, $7A, $78, $77, $75

WorldMap_ShadowScaleTables:
    .byte $02, $03, $05, $04, $07, $0A, $05, $08, $0A, $0C, $0E, $03, $03, $02, $02, $01
    .byte $01, $02, $02, $03, $03, $0E, $0C, $0A, $08, $05, $0A, $07, $04, $05, $03, $02
    .byte $01, $03, $05, $04, $05, $08, $05, $06, $08, $0A, $0B, $03, $03, $02, $02, $01
    .byte $01, $02, $02, $03, $03, $0B, $0A, $08, $06, $05, $08, $05, $04, $05, $03, $01

WorldMap_ShadowLineByAltitude:
    .byte $97, $A6, $AC, $B1, $B5, $B9, $BD, $C1, $C4, $C8, $CB, $CF
    .byte $D2, $D5, $D7, $D9, $DB, $DD, $DF, $E1, $E3, $E5, $E7, $E9

WorldMap_ShadowWidthTables:
    .byte $A4, $00, $00, $AA, $00, $00, $B0, $00, $B4, $00, $B8, $00, $BC, $00, $C0, $C4
    .byte $A0, $00, $00, $A6, $00, $00, $AC, $00, $B0, $00, $B4, $B6, $00, $BA, $BD, $C0
    .byte $9C, $00, $00, $A2, $00, $A6, $00, $AB, $AE, $00, $B3, $B5, $00, $B8, $B9, $BA
    .byte $98, $00, $9C, $00, $A0, $00, $A2, $A4, $00, $A8, $AA, $00, $AE, $B0, $B2, $B5
    .byte $94, $96, $00, $9A, $9C, $00, $A0, $A3, $00, $A6, $A8, $00, $AB, $AC, $AE, $B0
    .byte $90, $92, $00, $96, $98, $00, $9C, $9E, $00, $A1, $A2, $00, $A6, $A8, $AA, $AC
    .byte $8C, $00, $90, $91, $00, $95, $97, $9A, $00, $9E, $A0, $A2, $A3, $A4, $A6, $A8
    .byte $8A, $00, $8E, $90, $00, $94, $96, $98, $00, $9B, $9D, $9F, $A0, $A1, $A3, $A4
    .byte $88, $89, $00, $8C, $8D, $8F, $90, $00, $96, $98, $99, $9C, $9D, $9E, $9F, $A0
    .byte $86, $87, $00, $8A, $8B, $8C, $8E, $00, $92, $93, $95, $97, $98, $9A, $9B, $9C
    .byte $83, $84, $85, $00, $88, $89, $8A, $8B, $8C, $8E, $90, $91, $92, $94, $95, $96
    .byte $80, $81, $82, $00, $84, $85, $86, $87, $88, $89, $8A, $8B, $8C, $8D, $8E, $90
    .byte $7C, $7D, $7D, $7E, $7F, $7F, $80, $81, $82, $82, $83, $84, $85, $85, $86, $88
    .byte $78, $79, $7A, $7B, $7C, $7D, $7E, $7E, $7F, $7F, $80, $80, $81, $82, $83, $84
    .byte $70, $71, $72, $73, $74, $75, $76, $77, $78, $79, $7A, $7B, $7C, $7D, $7E, $7F
    .byte $70, $71, $72, $73, $74, $75, $76, $77, $78, $79, $7A, $7B, $7C, $7D, $7E, $7F

; Unpacks the world map row and column requested this frame (for the NMI).
; Entered with A 16-bit, X/Y 8-bit (traced); ends with jmp WorldMap_PrepareColumn.
WorldMap_PrepareLineUploads:
    jsr WorldMap_PrepareRow
    jmp WorldMap_PrepareColumn

; NMI part: when the frame is finished (nmiRequest bit 7), uploads the prepared
; Mode 7 column and row.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_NmiUploadLines:
    sep #$20
    .a8
    bit z:nmiRequest
    bpl @return
    jsr WorldMap_UploadColumn
    jmp WorldMap_UploadRow
@return:
    rts

; Uploads the prepared column ($0B80, 128 bytes, VRAM increment 128) to
; columnUploadVram when columnDrawRequest = $FF.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_UploadColumn:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx z:columnDrawRequest
    bmi @upload
    rts
@upload:
    ldx #$00
    stx z:columnDrawRequest
    ldx #$03
    stx a:VMAIN
    lda #$1800
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #.loword(columnTileBuffer)
    sta a:A1TL7
    lda z:columnUploadVram
    sta a:VMADDL
    lda #$0080
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    rts

; Uploads the prepared row from bank $7F (rowUploadSource) to rowUploadVram,
; in two parts where it wraps at 128 tiles, when rowDrawRequest = $FF.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_UploadRow:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx z:rowDrawRequest
    bmi @upload
    rts
@upload:
    ldx #$00
    stx z:rowDrawRequest
    ldx #$00
    stx a:VMAIN
    lda #$1800
    sta a:DMAP7
    ldx #$7F
    stx a:A1B7
    lda z:rowUploadSource
    sta a:A1TL7
    lda z:rowUploadVram
    sta a:VMADDL
    and #$007F
    eor #$007F
    inc a
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    cmp #$0080
    bne @wrapPart
    rts
@wrapPart:
    eor #$007F
    inc a
    sta a:DASL7
    lda z:rowUploadVram
    and #$3F80
    sta a:VMADDL
    lda z:rowUploadSource
    and #$01FF
    cmp #$0180
    bcc @startSecond
    lda z:rowUploadSource
    and #$FE00
    sta a:A1TL7
@startSecond:
    ldx #$80
    stx a:MDMAEN
    rts

; Row request 1/2: unpacks the world map row 63 below / 64 above the position
; into the ring at 7F:0000, sets rowUploadSource/Vram, rowDrawRequest = $FF.
; Entered with A 16-bit, X/Y 8-bit (traced); ends with bra @unpackRow.
WorldMap_PrepareRow:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx z:rowDrawRequest
    bne @requested
@return:
    rts
@requested:
    bmi @return
    cpx #$01
    bne @rowAbove
    lda z:flightY
    lsr a
    lsr a
    lsr a
    clc
    adc #$003F
@unpackRow:
    pha
    jsr WorldMap_UnpackRow
    rep #$20
    pla
    xba
    asl a
    and #$FE00
    sta z:rowUploadSource
    lda z:flightX
    lsr a
    lsr a
    lsr a
    sec
    sbc #$0040
    and #$01FF
    ora z:rowUploadSource
    sta z:rowUploadSource
    and #$007F
    sta z:rowUploadVram
    lda z:rowUploadSource
    lsr a
    lsr a
    and #$3F80
    ora z:rowUploadVram
    sta z:rowUploadVram
    sep #$10
    ldx #$FF
    stx z:rowDrawRequest
    rts
@rowAbove:
    lda z:flightY
    lsr a
    lsr a
    lsr a
    sec
    sbc #$0040
    bra @unpackRow

; Column request 1/2: gathers the 128 tiles of the column 63 right / 64 left of the position from
; worldTileRing (stride $200) into columnTileBuffer, sets columnUploadVram and
; columnDrawRequest = $FF. Uses columnGatherPtr (z:$00-$02).
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_PrepareColumn:
    rep #$20
    .a16
    sep #$10
    .i8
    ldx z:columnDrawRequest
    bne @requested
@return:
    rts
@requested:
    bmi @return
    cpx #$01
    bne @columnLeft
    lda z:flightX
    lsr a
    lsr a
    lsr a
    clc
    adc #$003F
    bra @setColumn
@columnLeft:
    lda z:flightX
    lsr a
    lsr a
    lsr a
    sec
    sbc #$0040
@setColumn:
    and #$01FF
    sta z:columnGatherPtr
    and #$007F
    sta z:columnUploadVram
    sep #$30
    .a8
    lda #$7F
    sta z:columnGatherPtr+2
    ldx #$00
@gatherLoop:
    lda [columnGatherPtr]
    sta a:columnTileBuffer,x
    lda z:columnGatherPtr+1
    clc
    adc #$02
    sta z:columnGatherPtr+1
    inx
    bpl @gatherLoop
    ldx #$FF
    stx z:columnDrawRequest
    rts

; Copies WorldMap_RowUnpacker (64 bytes) to RAM $0B00.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_InstallUnpacker:
    rep #$20
    .a16
    sep #$10
    .i8
    ldx #$3E
@copyLoop:
    lda a:.loword(WorldMap_RowUnpacker),x
    sta a:rowUnpackerRam,x
    dex
    dex
    bpl @copyLoop
    rts

; Draws the first view: installs the unpacker, unpacks and uploads 128 rows
; around the position, then scrolls the sky 64 steps to fill both sky layers.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
WorldMap_DrawInitialView:
    rep #$20
    .a16
    sep #$10
    .i8
    jsr WorldMap_InstallUnpacker
    ldx #$80
    lda z:flightY
    pha
@rowLoop:
    phx
    ldy #$02
    sty z:rowDrawRequest
    jsr WorldMap_PrepareRow
    jsr WorldMap_UploadRow
    rep #$20
    sep #$10
    plx
    lda z:flightY
    clc
    adc #$0008
    sta z:flightY
    dex
    bne @rowLoop
    pla
    sta z:flightY
    lda z:flightHeading
    sec
    sbc #$0100
    and #$03FF
    sta z:flightHeading
    ldx #$40
    stx z:skyStepsLeft
@skyLoop:
    rep #$20
    sep #$10
    lda #$0004
    clc
    adc z:flightHeading
    and #$03FF
    sta z:flightHeading
    ldy #$04
    ldx #$00
    jsr WorldMap_ScrollSky
    rep #$20
    sep #$10
    jsr WorldMap_UploadSkyColumns
    sep #$20
    .a8
    dec z:skyStepsLeft
    bne @skyLoop
    rts

; Unpacks world map row A (9 bits) into the ring at 7F:(row & $7F) << 9 and
; falls into WorldMap_UnpackRowAt. Sets D = $0B00; returns with D = 0.
; Entered with A 16-bit, X/Y 8-bit (traced); falls through into the next routine.
WorldMap_UnpackRow:
    rep #$30
    .a16
    .i16
    and #$01FF
    tay
    lda #$0B00
    tcd
    tya
    xba
    asl a
    and #$FE00
    sta a:WMADDL

; Unpacks world map row Y through WMDATA into WRAM bank $7F at the address already in WMADDL:
; source = WorldMap_RowPointers[row] (high byte patched into the unpacker's two lda operands,
; unpackLiteralSrc / unpackRunSrc; low byte = start Y), bank $C6 or $C7 from bit (row & 7) of
; WorldMap_RowBanks[row >> 3]; WMADDH = 1; then runs the unpacker at rowUnpackerRam with X = 511
; and DB = that bank. In: Y = row, D = $0B00, WMADDL set, 16-bit A/X/Y. Out: D = 0, DB restored.
WorldMap_UnpackRowAt:
    tya
    asl a
    tax
    lda f:WorldMap_RowPointers,x
    tax
    .a16
    and #$FF00
    sta z:<unpackLiteralSrc
    sta z:<unpackRunSrc
    txa
    and #$00FF
    sta z:<unpackRowStart
    tya
    lsr a
    lsr a
    lsr a
    tax
    sep #$30
    .a8
    .i8
    lda #$01
    sta a:WMADDH
    lda f:WorldMap_RowBanks,x
    sta z:<unpackRowBankBits
    tya
    and #$07
    tax
    bne @shiftBit
    lda z:<unpackRowBankBits
    bra @setBank
@shiftBit:
    lda z:<unpackRowBankBits
@shiftLoop:
    lsr a
    dex
    bne @shiftLoop
@setBank:
    and #$01
    ora #$C6
    sta z:<unpackRowBank
    sep #$30
    lda z:<unpackRowBank
    phb
    pha
    plb
    rep #$10
    .i16
    ldy z:<unpackRowStart
    ldx #$01FF
    stz z:<(unpackRowStart+1)
    jsr .loword(rowUnpackerRam)
    sep #$20
    plb
    rep #$20
    .a16
    lda #$0000
    tcd
    rts

; World map row unpacker; this copy is never run, it runs at RAM $0B00. Byte
; < $C0 = literal, else (b & $3F) + 1 copies of the next byte, to WMDATA.
; The two lda operands ($8400) are patched by WorldMap_UnpackRowAt.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
WorldMap_RowUnpacker:
    lda a:$8400,y                       ; operand patched at run time by WorldMap_UnpackRowAt (unpackLiteralSrc)
    .a8
    cmp #$C0
    bcs @run
    sta f:WMDATA
    iny
    dex
    bpl WorldMap_RowUnpacker
    bmi @done
@run:
    and #$3F
    sta z:<unpackRunLength
    iny
    lda a:$8400,y                       ; operand patched at run time by WorldMap_UnpackRowAt (unpackRunSrc)
    iny
    phy
    ldy z:<unpackRunLength
@runLoop:
    sta f:WMDATA
    dey
    bpl @runLoop
    ply
    rep #$20
    .a16
    txa
    clc
    sbc z:<unpackRunLength
    tax
    sep #$20
    .a8
    bpl WorldMap_RowUnpacker
@done:
    rts

; DMA of the OAM buffer ($0800, 544 bytes) to OAM.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Oam_UploadAll:
    sep #$10
    .i8
    rep #$20
    .a16
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #$0400
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #$0220
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    rts

; Draws Flammie. Scripted flight that is not an arrival: flying to a target (flightMode bit 0)
; draws nothing; otherwise jmp WorldMap_DrawPartyFlying. flightFrozen: hides every sprite
; (oamIndex = 0, Oam_HideRest). Else a turn change reselects the pose, or the animation steps;
; overhead view -> jmp WorldMap_DrawFlammieOverhead; perspective view: flammiePose 0/2/4/6 =
; straight/left/right/backward, six sprite blocks split over two frames (forward: blocks 5-2
; from oamIndex 0 on even frames, blocks 1-0 and Oam_HideRest on odd ones; backward the other
; way round), so the OAM is only complete over two frames.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_DrawFlammie:
    sep #$30
    .a8
    .i8
    lda z:autoFlightActive
    beq @notScripted
    lda z:flightMode
    bit #$06
    bne @notScripted
    lsr a
    bcs @return
    jmp WorldMap_DrawPartyFlying
@return:
    rts
@hidden:
    stz z:oamIndex
    brl Oam_HideRest
@notScripted:
    lda z:flightFrozen
    bne @hidden
    ldx z:turnDirection
    cpx z:shownTurnDirection
    beq @animate
    stx z:shownTurnDirection
    jsr WorldMap_SelectFlammiePose
    bra @pickView
@animate:
    jsr WorldMap_AnimateFlammie
@pickView:
    lda z:flightView
    bpl @perspective
    jmp WorldMap_DrawFlammieOverhead
@perspective:
    lda z:moveDirection
    and #$04
    beq @forward
    bra @backward
@forward:
    lda z:turnDirection
    beq @straight
    bpl @turningRight
    bmi @turningLeft
@straight:
    lda #$00
    bra @storePose
@turningLeft:
    lda #$02
    bra @storePose
@turningRight:
    lda #$04
@storePose:
    sta z:flammiePose
    lda z:frameCounter
    lsr a
    bcs @oddFrame
    lda #$00
    sta z:oamIndex
    sta z:oamIndex+1
    jsr WorldMap_DrawFlammiePart5
    jsr WorldMap_DrawFlammiePart4
    jsr WorldMap_DrawFlammiePart3
    jmp WorldMap_DrawFlammiePart2
@oddFrame:
    jsr WorldMap_DrawFlammiePart1
    jsr WorldMap_DrawFlammiePart0
    jmp Oam_HideRest
@backward:
    lda #$06
    sta z:flammiePose
    lda z:frameCounter
    lsr a
    bcc @backEvenFrame
    lda #$00
    sta z:oamIndex
    sta z:oamIndex+1
    jsr WorldMap_DrawFlammiePart0
    jmp WorldMap_DrawFlammiePart1
@backEvenFrame:
    jsr WorldMap_DrawFlammiePart2
    jsr WorldMap_DrawFlammiePart3
    jsr WorldMap_DrawFlammiePart4
    jsr WorldMap_DrawFlammiePart5
    jmp Oam_HideRest

; Flammie sprite block 0 (animation slot 0 of flammieAnim). In: flammiePose = pose offset.
WorldMap_DrawFlammiePart0:
    rep #$20
    .a16
    lda #$F0F4
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_FlammieFramePtrs),y
    .i8
    ldy #$00
    bra WorldMap_DrawFlammiePartAt

; Flammie sprite block 3.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawFlammiePartAt.
WorldMap_DrawFlammiePart3:
    rep #$20
    .a16
    lda #$F8F8
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_FlammieFramePtrs+$18),y
    .i8
    ldy #$03
    bra WorldMap_DrawFlammiePartAt

; Flammie sprite block 4.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawFlammiePartAt.
WorldMap_DrawFlammiePart4:
    rep #$20
    .a16
    lda #$F8F8
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_FlammieFramePtrs+$20),y
    .i8
    ldy #$04
    bra WorldMap_DrawFlammiePartAt

; Flammie sprite block 1 (two frames, switching every 8 frames).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_PickFlammieFrame.
WorldMap_DrawFlammiePart1:
    rep #$20
    .a16
    lda #$F6F0
    ldx z:moveDirection
    .i8
    cpx #$04
    bne @storeOffset
    lda #$F0F0
@storeOffset:
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_FlammieFramePtrs+$08),y
    ldx #$01
    sta z:spriteBlockPtr
    lda z:frameCounter
    lsr a
    lsr a
    bra WorldMap_PickFlammieFrame

; Flammie sprite block 2 (two frames switching every 8 frames while Up/Down is held, else the
; first).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jmp WorldMap_PutSpriteBlock.
WorldMap_DrawFlammiePart2:
    rep #$20
    .a16
    lda #$F0F0
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_FlammieFramePtrs+$10),y
    .i8
    ldx #$02
    sta z:spriteBlockPtr
    txy
    lda z:joypadHeld+1
    and #$000C
    beq WorldMap_LoadFlammieFrame
    lda z:frameCounter
    lsr a
    lsr a

; Shared tail: Y = A & 2 (picks the first or second frame word), then WorldMap_LoadFlammieFrame.
WorldMap_PickFlammieFrame:
    .a16
    and #$0002
    tay

; Shared tail: A = frame word (spriteBlockPtr),y, Y = slot (from X), then
; WorldMap_DrawFlammiePartAt.
WorldMap_LoadFlammieFrame:
    lda (spriteBlockPtr),y
    txy

; Common tail: spriteBlockY += WorldMap_FlammieBobTable[flammieAnim[Y]] + $50 - roamerContact,
; spriteBlockX += flammieOffset[Y] (halved around $80 when moving backward), spriteBlockSkew = 0,
; then jmp WorldMap_PutSpriteBlock. In: A (16-bit) = block data pointer, Y = slot,
; spriteBlockX/Y = the block's offset.
WorldMap_DrawFlammiePartAt:
    sta z:spriteBlockPtr
    sep #$20
    .a8
    ldx a:flammieAnim,y
    lda a:.loword(WorldMap_FlammieBobTable),x
    clc
    adc #$50
    sec
    sbc z:roamerContact
    clc
    adc z:spriteBlockY
    sta z:spriteBlockY
    lda a:flammieOffset,y
    ldx z:moveDirection
    .i8
    cpx #$04
    bne @addOffset
    sec
    sbc #$80
    cmp #$80
    ror a
    clc
    adc #$80
@addOffset:
    clc
    adc z:spriteBlockX
    sta z:spriteBlockX
    stz z:spriteBlockSkew
    jmp WorldMap_PutSpriteBlock

; Flammie sprite block 5 (frame chosen by flammieAnim+5 through WorldMap_FlammiePart5Frames).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawFlammiePartAt.
WorldMap_DrawFlammiePart5:
    rep #$20
    .a16
    ldy z:flammiePose
    lda a:.loword(WorldMap_FlammieFramePtrs+$28),y
    sta z:spriteBlockPtr
    ldx a:flammieAnim+5
    lda a:.loword(WorldMap_FlammiePart5Frames),x
    asl a
    and #$0007
    tay
    lda #$F4FC
    .i8
    cpy #$00
    beq @storeOffset
    lda #$FCFC
    cpy #$02
    beq @storeOffset
    lda #$FCFC
@storeOffset:
    sta z:spriteBlockX
    lda (spriteBlockPtr),y
    ldy #$05
    bra WorldMap_DrawFlammiePartAt

WorldMap_FlammiePart5Frames:
    .byte $02, $01, $01, $01, $00, $00, $00, $00, $00, $01, $01, $01, $02, $02, $02, $02

; Writes a block of 8x8 sprites to oamBuffer at oamIndex. In: spriteBlockPtr = block data (first
; byte: width in the low nibble, rows in the high nibble; then 2-byte tile/attribute words),
; spriteBlockX/Y = x/y of the top left. A block of width 4 is skewed: it starts
; 2 * spriteBlockSkew higher and each column moves down by spriteBlockSkew (twice after the first).
; Out: oamIndex advanced.
WorldMap_PutSpriteBlock:
    sep #$30
    .a8
    .i8
    stz z:spriteBlockSkewStep
    ldy #$00
    lda z:spriteBlockX
    sta z:spriteBlockRowX
    lda z:spriteBlockY
    sta z:spriteBlockRowY
    lda (spriteBlockPtr),y
    pha
    and #$0F
    sta z:spriteBlockWidth
    sta z:spriteBlockColumnsLeft
    cmp #$04
    bne @rowCount
    lda z:spriteBlockSkew
    sta z:spriteBlockSkewStep
    asl a
    eor #$FF
    sec
    adc z:spriteBlockY
    sta z:spriteBlockY
    sta z:spriteBlockRowY
@rowCount:
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:spriteBlockRowsLeft
    iny
    ldx z:oamIndex
@spriteLoop:
    rep #$20
    .a16
    lda z:spriteBlockX
    sta a:oamBuffer,x
    lda (spriteBlockPtr),y
    sta a:oamBuffer+2,x
    inx
    inx
    inx
    inx
    sep #$20
    .a8
    iny
    iny
    lda z:spriteBlockX
    clc
    adc #$08
    sta z:spriteBlockX
    lda z:spriteBlockSkewStep
    beq @nextColumn
    clc
    adc z:spriteBlockY
    sta z:spriteBlockY
    lda z:spriteBlockColumnsLeft
    cmp #$03
    bne @nextColumn
    lda z:spriteBlockSkewStep
    clc
    adc z:spriteBlockY
    sta z:spriteBlockY
@nextColumn:
    dec z:spriteBlockColumnsLeft
    bne @spriteLoop
    lda z:spriteBlockRowX
    sta z:spriteBlockX
    lda z:spriteBlockWidth
    sta z:spriteBlockColumnsLeft
    lda z:spriteBlockRowY
    clc
    adc #$08
    sta z:spriteBlockRowY
    sta z:spriteBlockY
    dec z:spriteBlockRowsLeft
    bne @spriteLoop
    stx z:oamIndex
    rts

; Hides all 128 sprites (x/y word $E0FF), clears 64 bytes at oamHighBuffer (the 32-byte high table
; and the 32 bytes after it), uploads OAM, oamIndex = 0, then jmp WorldMap_SetFlammiePoseNow.
; Entered with A 8-bit, X/Y 8-bit (traced).
Oam_ClearAndUpload:
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$E0FF
@hideLoop:
    sta a:oamBuffer,x
    inx
    inx
    inx
    inx
    cpx #$0200
    bcc @hideLoop
    sep #$30
    .a8
    .i8
    ldx #$3F
    lda #$00
@clearHighLoop:
    sta a:oamHighBuffer,x
    dex
    bpl @clearHighLoop
    jsr Oam_UploadAll
    sep #$20
    lda #$00
    sta z:oamIndex
    sta z:oamIndex+1
    jmp WorldMap_SetFlammiePoseNow

WorldMap_FlammieBobTable:
    .byte $00, $04, $06, $08, $09, $08, $06, $04, $00, $FC, $FA, $F8, $F7, $F8, $FA, $FC

WorldMap_FlammieAnimStart:
    .byte $00, $09, $0A, $0B, $0C, $0D

; Sprite set-up: Oam_ClearAndUpload, flammieAnim = WorldMap_FlammieAnimStart (6 bytes),
; turnDirection = shownTurnDirection = 0.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_InitFlammieSprite:
    jsr Oam_ClearAndUpload
    sep #$10
    .i8
    rep #$20
    .a16
    ldx #$00
@copyLoop:
    lda a:.loword(WorldMap_FlammieAnimStart),x
    sta a:flammieAnim,x
    inx
    inx
    cpx #$06
    bcc @copyLoop
    lda #$0000
    sta z:turnDirection
    rts

; Moves the six sprite block offsets (flammieOffset) 2 px a step toward the pose's targets
; (flammieTarget); when frameCounter is a multiple of 4 (Up/Down held) or 6 (not), advances the
; animation: flammieAnim[0] + 1, flammieAnim[1-5] - 1 (each mod 16).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_AnimateFlammie:
    sep #$30
    .a8
    .i8
    lda z:frameCounter
    sta a:WRDIVL
    stz a:WRDIVH
    ldx #$04
    lda z:joypadHeld+1
    and #$0C
    bne @setDelay
    ldx #$06
@setDelay:
    stx a:WRDIVB
    ldx #$05
@blockLoop:
    lda a:flammieOffset,x
    cmp a:flammieTarget,x
    beq @nextBlock
    bcc @increase
    sbc #$02
    cmp a:flammieTarget,x
    bcs @storeOffset
    lda a:flammieTarget,x
    bra @storeOffset
@increase:
    adc #$02
    cmp a:flammieTarget,x
    bcc @storeOffset
    lda a:flammieTarget,x
@storeOffset:
    sta a:flammieOffset,x
@nextBlock:
    dex
    bpl @blockLoop
    lda a:RDMPYL
    beq @advanceAnim
    rts
@advanceAnim:
    lda a:flammieAnim
    inc a
    and #$0F
    sta a:flammieAnim
    ldx #$05
@animLoop:
    lda a:flammieAnim,x
    dec a
    and #$0F
    sta a:flammieAnim,x
    dex
    bne @animLoop
    rts

; Selects the pose and puts the blocks there at once.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_SetFlammiePoseNow:
    jsr WorldMap_SelectFlammiePose
    sep #$30
    .a8
    .i8
    ldx #$05
@copyLoop:
    lda a:flammieTarget,x
    sta a:flammieOffset,x
    dex
    bpl @copyLoop
    rts

; Selects the pose targets (flammieTarget, 6 bytes) from WorldMap_FlammiePoseTable by view and
; shownTurnDirection (straight, left, right; moving backward swaps left and right); in the
; overhead view the blocks (flammieOffset) are set at once too.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_SelectFlammiePose:
    sep #$30
    .a8
    .i8
    ldx z:shownTurnDirection
    cpx #$00
    beq @straight
    lda z:moveDirection
    and #$04
    cmp #$04
    txa
    bcc @testSide
    eor #$FE
@testSide:
    bmi @turnLeft
    bra @turnRight
@straight:
    sep #$30
    ldx #$05
    lda z:flightView
    bpl @copyPose
    ldx #$17
@copyPose:
    ldy #$05
@copyLoop:
    lda a:.loword(WorldMap_FlammiePoseTable),x
    sta a:flammieTarget,y
    bit z:flightView
    bpl @nextBlock
    sta a:flammieOffset,y
@nextBlock:
    dex
    dey
    bpl @copyLoop
    rts
@turnRight:
    sep #$30
    ldx #$0B
    lda z:flightView
    bpl @copyPose
    ldx #$1D
    bra @copyPose
@turnLeft:
    sep #$30
    ldx #$11
    lda z:flightView
    bpl @copyPose
    ldx #$23
    bra @copyPose

WorldMap_FlammiePoseTable:
    .byte $80, $80, $80, $80, $80, $80
    .byte $8C, $80, $7C, $7A, $78, $76
    .byte $74, $80, $84, $86, $88, $8A
    .byte $80, $80, $80, $80, $80, $80
    .byte $82, $81, $80, $80, $81, $82
    .byte $7E, $7F, $80, $80, $7F, $7E

; Hides the sprites from oamIndex up to sprite 63 (x/y word $E0FF; the 8-bit index stops at
; byte $100 of oamBuffer, so sprites 64-127 are not touched).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Oam_HideRest:
    rep #$20
    .a16
    sep #$10
    .i8
    ldx z:oamIndex
@hideLoop:
    lda #$E0FF
    sta a:oamBuffer,x
    inx
    inx
    inx
    inx
    bne @hideLoop
    rts

; Scripted flight with flightMode 0 (spin down to land): advances partyFlyFrame every 4 frames
; (0, $30, $60, $90), sets z:$9D = $E7 and oamIndex = 0 and draws the party members (DB = $7E).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts, 16-bit index.
WorldMap_DrawPartyFlying:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda z:frameCounter
    and #$03
    bne @draw
    lda z:partyFlyFrame
    clc
    adc #$30
    cmp #$C0
    bcc @storeFrame
    lda #$00
@storeFrame:
    sta z:partyFlyFrame
@draw:
    lda #$E7
    sta z:$9D
    stz z:oamIndex
    stz z:oamIndex+1
    jsr WorldMap_DrawPartyMembers
    plb
    rts

; Draws the party members whose slotState is 1-$7F (actor slots 0-2): one at the screen centre
; (128, 112), two at (128, 112) and (128, 144), all three by WorldMap_DrawThreePartyMembers; sets
; the large-size bits in oamHighBuffer for the sprites drawn. Expects oamIndex = 0, DB = $7E.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
WorldMap_DrawPartyMembers:
    lda a:.loword(actors+Actor::slotState)
    beq @no0
    bmi @no0
    lda a:.loword(actors+$200+Actor::slotState)
    beq @no1
    bmi @no1
    lda a:.loword(actors+$400+Actor::slotState)
    beq @only0And1
    bmi @only0And1
    bra @allThree
@no1:
    lda a:.loword(actors+$400+Actor::slotState)
    beq @only0
    bmi @only0
    bra @only0And2
@no0:
    lda a:.loword(actors+$200+Actor::slotState)
    beq @only2
    bmi @only2
    lda a:.loword(actors+$400+Actor::slotState)
    beq @only1
    bmi @only1
    bra @only1And2
@only0:
    .a8
    lda #$00
    bra WorldMap_DrawPartyMemberCentre
@only1:
    lda #$10
    bra WorldMap_DrawPartyMemberCentre
@only2:
    lda #$20
    bra WorldMap_DrawPartyMemberCentre
@only0And1:
    lda #$10
    xba
    lda #$00
    bra @drawPair
@only0And2:
    lda #$20
    xba
    lda #$00
    bra @drawPair
@only1And2:
    lda #$20
    xba
    lda #$10
    bra @drawPair
@allThree:
    bra WorldMap_DrawThreePartyMembers
@drawPair:
    rep #$20
    .a16
    pha
    jsr WorldMap_DrawPartyMemberCentre
    rep #$20
    pla
    xba
    and #$00FF
    clc
    adc z:partyFlyFrame
    .i16
    ldx #$0080
    ldy #$0090
    jsr WorldMap_DrawPartySprite
    sep #$20
    .a8
    lda a:oamHighBuffer+1
    ora #$AA
    sta a:oamHighBuffer+1
    rts

; Draws one party sprite at (128, 112) and sets the large-size bits of sprites 0-3 in
; oamHighBuffer. In: A = character offset (0, $10, $20), added to partyFlyFrame.
WorldMap_DrawPartyMemberCentre:
    rep #$20
    .a16
    and #$00FF
    clc
    adc z:partyFlyFrame
    .i16
    ldx #$0080
    ldy #$0070
    jsr WorldMap_DrawPartySprite
    sep #$20
    .a8
    lda a:oamHighBuffer
    ora #$AA
    sta a:oamHighBuffer
    rts

; Draws three party sprites at (128, 112), (96, 128), (160, 128).
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
WorldMap_DrawThreePartyMembers:
    rep #$20
    .a16
    lda #$0000
    jsr WorldMap_DrawPartyMemberCentre
    rep #$20
    lda z:partyFlyFrame
    clc
    adc #$0010
    .i16
    ldx #$0060
    ldy #$0080
    jsr WorldMap_DrawPartySprite
    rep #$20
    lda z:partyFlyFrame
    clc
    adc #$0020
    ldx #$00A0
    ldy #$0080
    jsr WorldMap_DrawPartySprite
    sep #$20
    .a8
    lda a:oamHighBuffer+1
    ora #$AA
    sta a:oamHighBuffer+1
    lda a:oamHighBuffer+2
    ora #$AA
    sta a:oamHighBuffer+2
    rts

; Draws a 4-piece party sprite at X, Y with frame offset A (Oam_AddPieces with drawPieceCount = 4).
; Entered with A 16-bit, X/Y 16-bit (traced); ends with jmp Oam_AddPieces.
WorldMap_DrawPartySprite:
    stx z:drawOriginX
    sty z:drawOriginY
    tax
    .a16
    lda #$0004
    sta z:drawPieceCount
    jmp Oam_AddPieces

; Draws Flammie in the overhead view: spriteBlockSkew = $FF turning left, 1 right, else 0;
; flammiePose 0/2/4/6 = straight/left/right/backward; blocks 5-2 from oamIndex 0 on even frames,
; blocks 1-0 and Oam_HideRest on odd frames.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_DrawFlammieOverhead:
    sep #$30
    .a8
    .i8
    stz z:spriteBlockSkew
    lda z:moveDirection
    and #$04
    beq @forward
    bra @backward
@forward:
    lda z:turnDirection
    beq @straight
    bpl @turningRight
    bmi @turningLeft
@straight:
    lda #$00
    bra @storePose
@turningLeft:
    lda #$FF
    sta z:spriteBlockSkew
    lda #$02
    bra @storePose
@turningRight:
    lda #$01
    sta z:spriteBlockSkew
    lda #$04
@storePose:
    sta z:flammiePose
    lda z:frameCounter
    lsr a
    bcs @oddFrame
    lda #$00
    sta z:oamIndex
    sta z:oamIndex+1
    jsr WorldMap_DrawOverheadPart5
    jsr WorldMap_DrawOverheadPart4
    jsr WorldMap_DrawOverheadPart3
    jmp WorldMap_DrawOverheadPart2
@oddFrame:
    jsr WorldMap_DrawOverheadPart1
    jsr WorldMap_DrawOverheadPart0
    jmp Oam_HideRest
@backward:
    lda #$06
    bra @storePose

; Overhead Flammie block 0.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with brl WorldMap_DrawOverheadPartAt.
WorldMap_DrawOverheadPart0:
    rep #$20
    .a16
    lda #$E0F8
    ldx z:moveDirection
    .i8
    cpx #$04
    bne @storeOffset
    lda #$08F8
@storeOffset:
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_OverheadFramePtrs),y
    ldy #$00
    brl WorldMap_DrawOverheadPartAt

; Overhead Flammie block 3.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawOverheadPartAt.
WorldMap_DrawOverheadPart3:
    rep #$20
    .a16
    lda #$08FC
    ldx z:moveDirection
    .i8
    cpx #$04
    bne @storeOffset
    lda #$F0FC
@storeOffset:
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_OverheadFramePtrs+$18),y
    ldy #$03
    bra WorldMap_DrawOverheadPartAt

; Overhead Flammie block 4 (shifted by the turn).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawOverheadPartAt.
WorldMap_DrawOverheadPart4:
    rep #$20
    .a16
    lda #$0CFC
    ldx z:moveDirection
    .i8
    cpx #$04
    bne @turnShift
    lda #$ECFC
    bra @storeOffset
@turnShift:
    ldx z:turnDirection
    beq @storeOffset
    bmi @shiftLeft
    inc a
    bra @storeOffset
@shiftLeft:
    dec a
@storeOffset:
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_OverheadFramePtrs+$20),y
    ldy #$04
    bra WorldMap_DrawOverheadPartAt

; Overhead Flammie block 1.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_PickOverheadFrame.
WorldMap_DrawOverheadPart1:
    rep #$20
    .a16
    lda #$00F0
    ldx z:moveDirection
    .i8
    cpx #$04
    beq @storeOffset
    lda #$F0F0
    ldx z:turnDirection
    beq @storeOffset
    bmi @shiftLeft
    lda #$F0F1
    bra @storeOffset
@shiftLeft:
    lda #$F0EF
@storeOffset:
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_OverheadFramePtrs+$08),y
    ldx #$01
    sta z:spriteBlockPtr
    lda z:frameCounter
    lsr a
    lsr a
    bra WorldMap_PickOverheadFrame

; Overhead Flammie block 2 (two frames switching every 8 frames while Up/Down is held).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jmp WorldMap_PutSpriteBlock.
WorldMap_DrawOverheadPart2:
    rep #$20
    .a16
    lda #$FCF0
    ldx z:moveDirection
    .i8
    cpx #$04
    bne @storeOffset
    lda #$F4F0
@storeOffset:
    sta z:spriteBlockX
    ldy z:flammiePose
    lda a:.loword(WorldMap_OverheadFramePtrs+$10),y
    ldx #$02
    sta z:spriteBlockPtr
    txy
    lda z:joypadHeld+1
    and #$000C
    beq WorldMap_LoadOverheadFrame
    lda z:frameCounter
    lsr a
    lsr a

; Shared tail: Y = A & 2 (picks the first or second frame word), then WorldMap_LoadOverheadFrame.
WorldMap_PickOverheadFrame:
    .a16
    and #$0002
    tay

; Shared tail: A = frame word (spriteBlockPtr),y, Y = slot (from X), then
; WorldMap_DrawOverheadPartAt.
WorldMap_LoadOverheadFrame:
    lda (spriteBlockPtr),y
    txy

; Common tail: spriteBlockX += WorldMap_OverheadSwayTable[flammieAnim[Y]] (negated for a left turn
; when not moving backward) + flammieOffset[Y], spriteBlockY += $70, then jmp
; WorldMap_PutSpriteBlock. In: A (16-bit) = block data pointer, Y = slot.
WorldMap_DrawOverheadPartAt:
    sta z:spriteBlockPtr
    sep #$20
    .a8
    ldx a:flammieAnim,y
    lda a:.loword(WorldMap_OverheadSwayTable),x
    ldx z:moveDirection
    .i8
    cpx #$04
    beq @addOffset
    ldx z:turnDirection
    beq @addOffset
    bpl @addOffset
    eor #$FF
    inc a
@addOffset:
    clc
    adc a:flammieOffset,y
    clc
    adc z:spriteBlockX
    sta z:spriteBlockX
    lda #$70
    clc
    adc z:spriteBlockY
    sta z:spriteBlockY
    clc
    jmp WorldMap_PutSpriteBlock

; Overhead Flammie block 5 (frame from flammieAnim+5 through WorldMap_OverheadPart5Frames,
; shifted 2 px by the turn).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawOverheadPartAt.
WorldMap_DrawOverheadPart5:
    rep #$20
    .a16
    ldy z:flammiePose
    lda a:.loword(WorldMap_OverheadFramePtrs+$28),y
    sta z:spriteBlockPtr
    ldx a:flammieAnim+5
    lda a:.loword(WorldMap_OverheadPart5Frames),x
    asl a
    and #$0007
    tay
    lda #$10FC
    ldx z:moveDirection
    .i8
    cpx #$04
    bne @turnShift
    lda #$E8FC
    bra @storeOffset
@turnShift:
    ldx z:turnDirection
    beq @storeOffset
    bmi @shiftLeft
    inc a
    inc a
    bra @storeOffset
@shiftLeft:
    dec a
    dec a
@storeOffset:
    sta z:spriteBlockX
    lda (spriteBlockPtr),y
    ldy #$05
    bra WorldMap_DrawOverheadPartAt

WorldMap_OverheadPart5Frames:
    .byte $01, $01, $01, $00, $00, $00, $00, $01, $01, $01, $01, $02, $02, $02, $02, $01

WorldMap_OverheadSwayTable:
    .byte $00, $02, $03, $04, $04, $04, $03, $02, $00, $FE, $FD, $FC, $FC, $FC, $FD, $FE

WorldMap_FlammieFramePtrs:
    .addr .loword(WorldMap_FlammieFrames)
    .addr .loword(WorldMap_FlammiePart0TurnLeft)
    .addr .loword(WorldMap_FlammiePart0TurnRight)
    .addr .loword(WorldMap_FlammiePart0Backward)
    .addr .loword(WorldMap_FlammiePart1Straight)
    .addr .loword(WorldMap_FlammiePart1TurnLeft)
    .addr .loword(WorldMap_FlammiePart1TurnRight)
    .addr .loword(WorldMap_FlammiePart1Backward)
    .addr .loword(WorldMap_FlammiePart2Straight)
    .addr .loword(WorldMap_FlammiePart2TurnLeft)
    .addr .loword(WorldMap_FlammiePart2TurnRight)
    .addr .loword(WorldMap_FlammiePart2Backward)
    .addr .loword(WorldMap_FlammiePart3Straight)
    .addr .loword(WorldMap_FlammiePart3TurnLeft)
    .addr .loword(WorldMap_FlammiePart3TurnRight)
    .addr .loword(WorldMap_FlammiePart3Backward)
    .addr .loword(WorldMap_FlammiePart4Straight)
    .addr .loword(WorldMap_FlammiePart4TurnLeft)
    .addr .loword(WorldMap_FlammiePart4TurnRight)
    .addr .loword(WorldMap_FlammiePart4Backward)
    .addr .loword(WorldMap_FlammiePart5Straight)
    .addr .loword(WorldMap_FlammiePart5TurnLeft)
    .addr .loword(WorldMap_FlammiePart5TurnRight)
    .addr .loword(WorldMap_FlammiePart5Backward)

WorldMap_FlammieFrames:
    .incbin "assets/misc/flammie_blocks.bin", $0, $13

WorldMap_FlammiePart1Straight:
    .addr .loword(WorldMap_FlammiePart1StraightFrame0)
    .addr .loword(WorldMap_FlammiePart1StraightFrame1)

WorldMap_FlammiePart1StraightFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $17, $11

WorldMap_FlammiePart1StraightFrame1:
    .incbin "assets/misc/flammie_blocks.bin", $28, $11

WorldMap_FlammiePart2Straight:
    .addr .loword(WorldMap_FlammiePart2StraightFrame0)
    .addr .loword(WorldMap_FlammiePart2StraightFrame1)

WorldMap_FlammiePart2StraightFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $3D, $19

WorldMap_FlammiePart2StraightFrame1:
    .incbin "assets/misc/flammie_blocks.bin", $56, $19

WorldMap_FlammiePart3Straight:
    .incbin "assets/misc/flammie_blocks.bin", $6F, $9

WorldMap_FlammiePart4Straight:
    .incbin "assets/misc/flammie_blocks.bin", $78, $9

WorldMap_FlammiePart5Straight:
    .addr .loword(WorldMap_FlammiePart5StraightFrame0)
    .addr .loword(WorldMap_FlammiePart5StraightFrame1)
    .addr .loword(WorldMap_FlammiePart5StraightFrame2)

WorldMap_FlammiePart5StraightFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $87, $5

WorldMap_FlammiePart5StraightFrame1:
    .incbin "assets/misc/flammie_blocks.bin", $8C, $3

WorldMap_FlammiePart5StraightFrame2:
    .incbin "assets/misc/flammie_blocks.bin", $8F, $5

WorldMap_FlammiePart0TurnRight:
    .incbin "assets/misc/flammie_blocks.bin", $94, $13

WorldMap_FlammiePart1TurnRight:
    .addr .loword(WorldMap_FlammiePart1TurnRightFrame0)
    .addr .loword(WorldMap_FlammiePart1TurnRightFrame0)

WorldMap_FlammiePart1TurnRightFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $AB, $11

WorldMap_FlammiePart2TurnRight:
    .addr .loword(WorldMap_FlammiePart2TurnRightFrame0)
    .addr .loword(WorldMap_FlammiePart2TurnRightFrame0)

WorldMap_FlammiePart2TurnRightFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $C0, $19

WorldMap_FlammiePart3TurnRight:
    .incbin "assets/misc/flammie_blocks.bin", $D9, $9

WorldMap_FlammiePart4TurnRight:
    .incbin "assets/misc/flammie_blocks.bin", $E2, $9

WorldMap_FlammiePart5TurnRight:
    .addr .loword(WorldMap_FlammiePart5TurnRightFrame0)
    .addr .loword(WorldMap_FlammiePart5TurnRightFrame1)
    .addr .loword(WorldMap_FlammiePart5TurnRightFrame2)

WorldMap_FlammiePart5TurnRightFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $F1, $5

WorldMap_FlammiePart5TurnRightFrame1:
    .incbin "assets/misc/flammie_blocks.bin", $F6, $3

WorldMap_FlammiePart5TurnRightFrame2:
    .incbin "assets/misc/flammie_blocks.bin", $F9, $5

WorldMap_FlammiePart0TurnLeft:
    .incbin "assets/misc/flammie_blocks.bin", $FE, $13

WorldMap_FlammiePart1TurnLeft:
    .addr .loword(WorldMap_FlammiePart1TurnLeftFrame0)
    .addr .loword(WorldMap_FlammiePart1TurnLeftFrame0)

WorldMap_FlammiePart1TurnLeftFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $115, $11

WorldMap_FlammiePart2TurnLeft:
    .addr .loword(WorldMap_FlammiePart2TurnLeftFrame0)
    .addr .loword(WorldMap_FlammiePart2TurnLeftFrame0)

WorldMap_FlammiePart2TurnLeftFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $12A, $19

WorldMap_FlammiePart3TurnLeft:
    .incbin "assets/misc/flammie_blocks.bin", $143, $9

WorldMap_FlammiePart4TurnLeft:
    .incbin "assets/misc/flammie_blocks.bin", $14C, $9

WorldMap_FlammiePart5TurnLeft:
    .addr .loword(WorldMap_FlammiePart5TurnLeftFrame0)
    .addr .loword(WorldMap_FlammiePart5TurnLeftFrame1)
    .addr .loword(WorldMap_FlammiePart5TurnLeftFrame2)

WorldMap_FlammiePart5TurnLeftFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $15B, $5

WorldMap_FlammiePart5TurnLeftFrame1:
    .incbin "assets/misc/flammie_blocks.bin", $160, $3

WorldMap_FlammiePart5TurnLeftFrame2:
    .incbin "assets/misc/flammie_blocks.bin", $163, $5

WorldMap_FlammiePart0Backward:
    .incbin "assets/misc/flammie_blocks.bin", $168, $13

WorldMap_FlammiePart1Backward:
    .addr .loword(WorldMap_FlammiePart1BackwardFrame0)
    .addr .loword(WorldMap_FlammiePart1BackwardFrame1)

WorldMap_FlammiePart1BackwardFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $17F, $19

WorldMap_FlammiePart1BackwardFrame1:
    .incbin "assets/misc/flammie_blocks.bin", $198, $19

WorldMap_FlammiePart2Backward:
    .addr .loword(WorldMap_FlammiePart2BackwardFrame0)
    .addr .loword(WorldMap_FlammiePart2BackwardFrame1)

WorldMap_FlammiePart2BackwardFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $1B5, $19

WorldMap_FlammiePart2BackwardFrame1:
    .incbin "assets/misc/flammie_blocks.bin", $1CE, $19

WorldMap_FlammiePart3Backward:
    .incbin "assets/misc/flammie_blocks.bin", $1E7, $9

WorldMap_FlammiePart4Backward:
    .incbin "assets/misc/flammie_blocks.bin", $1F0, $9

WorldMap_FlammiePart5Backward:
    .addr .loword(WorldMap_FlammiePart5BackwardFrame0)
    .addr .loword(WorldMap_FlammiePart5BackwardFrame1)
    .addr .loword(WorldMap_FlammiePart5BackwardFrame2)

WorldMap_FlammiePart5BackwardFrame0:
    .incbin "assets/misc/flammie_blocks.bin", $1FF, $5

WorldMap_FlammiePart5BackwardFrame1:
    .incbin "assets/misc/flammie_blocks.bin", $204, $3

WorldMap_FlammiePart5BackwardFrame2:
    .incbin "assets/misc/flammie_blocks.bin", $207, $5

WorldMap_OverheadFramePtrs:
    .addr .loword(WorldMap_OverheadFrames)
    .addr .loword(WorldMap_OverheadPart0TurnLeft)
    .addr .loword(WorldMap_OverheadPart0TurnRight)
    .addr .loword(WorldMap_OverheadPart0Backward)
    .addr .loword(WorldMap_OverheadPart1Straight)
    .addr .loword(WorldMap_OverheadPart1TurnLeft)
    .addr .loword(WorldMap_OverheadPart1TurnRight)
    .addr .loword(WorldMap_OverheadPart1Backward)
    .addr .loword(WorldMap_OverheadPart2Straight)
    .addr .loword(WorldMap_OverheadPart2TurnLeft)
    .addr .loword(WorldMap_OverheadPart2TurnRight)
    .addr .loword(WorldMap_OverheadPart2Backward)
    .addr .loword(WorldMap_OverheadPart3Straight)
    .addr .loword(WorldMap_OverheadPart3TurnLeft)
    .addr .loword(WorldMap_OverheadPart3TurnRight)
    .addr .loword(WorldMap_OverheadPart3Backward)
    .addr .loword(WorldMap_OverheadPart4Straight)
    .addr .loword(WorldMap_OverheadPart4TurnLeft)
    .addr .loword(WorldMap_OverheadPart4TurnRight)
    .addr .loword(WorldMap_OverheadPart4Backward)
    .addr .loword(WorldMap_OverheadPart5Straight)
    .addr .loword(WorldMap_OverheadPart5TurnLeft)
    .addr .loword(WorldMap_OverheadPart5TurnRight)
    .addr .loword(WorldMap_OverheadPart5Backward)

WorldMap_OverheadFrames:
    .incbin "assets/misc/overhead_blocks.bin", $0, $D

WorldMap_OverheadPart1Straight:
    .addr .loword(WorldMap_OverheadPart1StraightFrame0)
    .addr .loword(WorldMap_OverheadPart1StraightFrame1)

WorldMap_OverheadPart1StraightFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $11, $11

WorldMap_OverheadPart1StraightFrame1:
    .incbin "assets/misc/overhead_blocks.bin", $22, $11

WorldMap_OverheadPart2Straight:
    .addr .loword(WorldMap_OverheadPart2StraightFrame0)
    .addr .loword(WorldMap_OverheadPart2StraightFrame1)

WorldMap_OverheadPart2StraightFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $37, $11

WorldMap_OverheadPart2StraightFrame1:
    .incbin "assets/misc/overhead_blocks.bin", $48, $11

WorldMap_OverheadPart3Straight:
    .incbin "assets/misc/overhead_blocks.bin", $59, $3

WorldMap_OverheadPart4Straight:
    .incbin "assets/misc/overhead_blocks.bin", $5C, $3

WorldMap_OverheadPart5Straight:
    .addr .loword(WorldMap_OverheadPart5StraightFrame0)
    .addr .loword(WorldMap_OverheadPart5StraightFrame1)
    .addr .loword(WorldMap_OverheadPart5StraightFrame2)

WorldMap_OverheadPart5StraightFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $65, $3

WorldMap_OverheadPart5StraightFrame1:
    .incbin "assets/misc/overhead_blocks.bin", $68, $3

WorldMap_OverheadPart5StraightFrame2:
    .incbin "assets/misc/overhead_blocks.bin", $6B, $3

WorldMap_OverheadPart0TurnRight:
    .incbin "assets/misc/overhead_blocks.bin", $6E, $D

WorldMap_OverheadPart1TurnRight:
    .addr .loword(WorldMap_OverheadPart1TurnRightFrame0)
    .addr .loword(WorldMap_OverheadPart1TurnRightFrame0)

WorldMap_OverheadPart1TurnRightFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $7F, $11

WorldMap_OverheadPart2TurnRight:
    .addr .loword(WorldMap_OverheadPart2TurnRightFrame0)
    .addr .loword(WorldMap_OverheadPart2TurnRightFrame0)

WorldMap_OverheadPart2TurnRightFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $94, $11

WorldMap_OverheadPart3TurnRight:
    .incbin "assets/misc/overhead_blocks.bin", $A5, $3

WorldMap_OverheadPart4TurnRight:
    .incbin "assets/misc/overhead_blocks.bin", $A8, $3

WorldMap_OverheadPart5TurnRight:
    .addr .loword(WorldMap_OverheadPart5TurnRightFrame0)
    .addr .loword(WorldMap_OverheadPart5TurnRightFrame1)
    .addr .loword(WorldMap_OverheadPart5TurnRightFrame2)

WorldMap_OverheadPart5TurnRightFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $B1, $3

WorldMap_OverheadPart5TurnRightFrame1:
    .incbin "assets/misc/overhead_blocks.bin", $B4, $3

WorldMap_OverheadPart5TurnRightFrame2:
    .incbin "assets/misc/overhead_blocks.bin", $B7, $3

WorldMap_OverheadPart0TurnLeft:
    .incbin "assets/misc/overhead_blocks.bin", $BA, $D

WorldMap_OverheadPart1TurnLeft:
    .addr .loword(WorldMap_OverheadPart1TurnLeftFrame0)
    .addr .loword(WorldMap_OverheadPart1TurnLeftFrame0)

WorldMap_OverheadPart1TurnLeftFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $CB, $11

WorldMap_OverheadPart2TurnLeft:
    .addr .loword(WorldMap_OverheadPart2TurnLeftFrame0)
    .addr .loword(WorldMap_OverheadPart2TurnLeftFrame0)

WorldMap_OverheadPart2TurnLeftFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $E0, $11

WorldMap_OverheadPart3TurnLeft:
    .incbin "assets/misc/overhead_blocks.bin", $F1, $3

WorldMap_OverheadPart4TurnLeft:
    .incbin "assets/misc/overhead_blocks.bin", $F4, $3

WorldMap_OverheadPart5TurnLeft:
    .addr .loword(WorldMap_OverheadPart5TurnLeftFrame0)
    .addr .loword(WorldMap_OverheadPart5TurnLeftFrame1)
    .addr .loword(WorldMap_OverheadPart5TurnLeftFrame2)

WorldMap_OverheadPart5TurnLeftFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $FD, $3

WorldMap_OverheadPart5TurnLeftFrame1:
    .incbin "assets/misc/overhead_blocks.bin", $100, $3

WorldMap_OverheadPart5TurnLeftFrame2:
    .incbin "assets/misc/overhead_blocks.bin", $103, $3

WorldMap_OverheadPart0Backward:
    .incbin "assets/misc/overhead_blocks.bin", $106, $D

WorldMap_OverheadPart1Backward:
    .addr .loword(WorldMap_OverheadPart1BackwardFrame0)
    .addr .loword(WorldMap_OverheadPart1BackwardFrame1)

WorldMap_OverheadPart1BackwardFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $117, $11

WorldMap_OverheadPart1BackwardFrame1:
    .incbin "assets/misc/overhead_blocks.bin", $128, $11

WorldMap_OverheadPart2Backward:
    .addr .loword(WorldMap_OverheadPart2BackwardFrame0)
    .addr .loword(WorldMap_OverheadPart2BackwardFrame1)

WorldMap_OverheadPart2BackwardFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $13D, $11

WorldMap_OverheadPart2BackwardFrame1:
    .incbin "assets/misc/overhead_blocks.bin", $14E, $11

WorldMap_OverheadPart3Backward:
    .incbin "assets/misc/overhead_blocks.bin", $15F, $3

WorldMap_OverheadPart4Backward:
    .incbin "assets/misc/overhead_blocks.bin", $162, $3

WorldMap_OverheadPart5Backward:
    .addr .loword(WorldMap_OverheadPart5BackwardFrame0)
    .addr .loword(WorldMap_OverheadPart5BackwardFrame1)
    .addr .loword(WorldMap_OverheadPart5BackwardFrame2)

WorldMap_OverheadPart5BackwardFrame0:
    .incbin "assets/misc/overhead_blocks.bin", $16B, $3

WorldMap_OverheadPart5BackwardFrame1:
    .incbin "assets/misc/overhead_blocks.bin", $16E, $3

WorldMap_OverheadPart5BackwardFrame2:
    .incbin "assets/misc/overhead_blocks.bin", $171, $3
