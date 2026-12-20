; object/math.s
; C2:2A59-C2:300B
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Math_Cos, Math_Sin, Math_Multiply8, Math_Multiply16, Math_Multiply32, Math_MultiplySigned16
.export Math_MultiplySigned32, Math_Divide16, Math_Divide32, Math_DivideSigned16, Math_Direction4
.export Math_Direction8, Math_Angle256, Math_UnitVector

; Cosine of a 1024-step angle: adds $100 (a quarter turn, high byte incremented with M = 8) and falls
; into Math_Sin. In: A = angle. Out: A = cos in 8.8, -$100..$100.
Math_Cos:
    sep #$20
    .a8
    xba
    inc a
    xba
    rep #$20
    .a16

; Sine of a 1024-step angle. In: A = angle (bits 0-9 used). Out: A = sin in 8.8, -$100..$100; X clobbered.
Math_Sin:
    .a16
    and #$03FF
    jsr Math_SinWithSign
    rts

; Sine for an angle 0-$3FF: the second half (>= $200) is the negated first half.
Math_SinWithSign:
    .a16
    cmp #$0200
    bcs @secondHalf
    jsr Math_SinHalfTurn
    rts
@secondHalf:
    and #$01FF
    jsr Math_SinHalfTurn
    eor #$FFFF
    inc a
    rts

; Sine for an angle 0-$1FF: angles from $FF up are mirrored ($200 - A) onto the first quarter.
; Uses setupWorkArea+42 as scratch.
Math_SinHalfTurn:
    .a16
    cmp #$00FF
    bcs @mirror
    jsr Math_SinQuarterTurn
    rts
@mirror:
    sta a:setupWorkArea+42
    lda #$0200
    sec
    sbc a:setupWorkArea+42
    jsr Math_SinQuarterTurn
    rts

; Quarter-wave sine table lookup: A = angle 0-$FF; below $F6 the byte of Math_SineQuarterBytes at A,
; else $100 (1.0). Out: A 16-bit, X = angle.
Math_SinQuarterTurn:
    tax
    .a16
    cmp #$00F6
    bcs @full
    lda f:Math_SineQuarterBytes,x
    rep #$20
    and #$00FF
    rts
@full:
    lda #$0100
    rts

; Unsigned 8 x 8 multiply with the CPU multiplier: mathResult (word) = mathOperandA * mathOperandB (low bytes).
; Enter with M = 8 bits (A and the result stores are byte-wide).
Math_Multiply8:
    lda z:<mathOperandA
    sta f:WRMPYA
    lda z:<mathOperandB
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYL
    sta z:<mathResult
    lda f:RDMPYH
    sta z:<(mathResult+1)
    rts

; Unsigned 16 x 16 multiply: mathResult (32 bits) = mathOperandA * mathOperandB (words), from four
; 8 x 8 products of the CPU multiplier (DB = $00 meanwhile). The carry out of byte 2 when the low x high
; product is added is dropped, so for large operands the top byte can come out one short.
; Enter with any M; returns with M = 16 bits.
Math_Multiply16:
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    stz z:<(mathResult+2)
    stz z:<(mathResult+3)
    lda z:<mathOperandA
    sta a:WRMPYA
    lda z:<mathOperandB
    sta a:WRMPYB
    lda z:<(mathOperandA+1)
    sta a:WRMPYA
    nop
    lda a:RDMPYL
    sta z:<mathResult
    lda a:RDMPYH
    sta z:<(mathResult+1)
    lda z:<mathOperandB
    sta a:WRMPYB
    lda z:<mathOperandA
    sta a:WRMPYA
    nop
    lda a:RDMPYL
    clc
    adc z:<(mathResult+1)
    sta z:<(mathResult+1)
    lda a:RDMPYH
    adc z:<(mathResult+2)
    sta z:<(mathResult+2)
    lda z:<(mathOperandB+1)
    sta a:WRMPYB
    lda z:<(mathOperandA+1)
    sta a:WRMPYA
    nop
    lda a:RDMPYL
    clc
    adc z:<(mathResult+1)
    sta z:<(mathResult+1)
    lda a:RDMPYH
    adc z:<(mathResult+2)
    sta z:<(mathResult+2)
    lda z:<(mathOperandB+1)
    sta a:WRMPYB
    plb
    rep #$20
    .a16
    nop
    lda f:RDMPYL
    clc
    adc z:<(mathResult+2)
    sta z:<(mathResult+2)
    rts

; Unsigned 32 x 32 multiply by shift and add: mathResult (64 bits) = mathOperandA * mathOperandB;
; mathOperandB is shifted out (0 afterwards). Saves P; 8-bit index for the loop counter.
Math_Multiply32:
    php
    sep #$10
    .i8
    stz z:<mathResult
    stz z:<(mathResult+2)
    stz z:<(mathResult+4)
    stz z:<(mathResult+6)
    ldx #$20
@nextBit:
    asl z:<mathResult
    rol z:<(mathResult+2)
    rol z:<(mathResult+4)
    rol z:<(mathResult+6)
    asl z:<mathOperandB
    rol z:<(mathOperandB+2)
    bcc @noAdd
    lda z:<mathResult
    clc
    adc z:<mathOperandA
    sta z:<mathResult
    lda z:<(mathResult+2)
    adc z:<(mathOperandA+2)
    sta z:<(mathResult+2)
    lda z:<(mathResult+4)
    adc z:<setupZero
    sta z:<(mathResult+4)
    lda z:<(mathResult+6)
    adc z:<setupZero
    sta z:<(mathResult+6)
@noAdd:
    dex
    bne @nextBit
    plp
    rts

; Signed 8 x 8 multiply (unreferenced): signs from the mathOperandA / mathOperandB bytes, Math_Multiply8,
; then the product is negated when the signs differ. That negation is written for 16-bit A but runs
; with M = 8 (sep #$20 at the start, no rep): an original slip; the bpl skips it for positive results.
Math_MultiplySigned8:
    sep #$20
    .a8
    lda z:<mathOperandA
    eor z:<mathOperandB
    pha
    lda z:<mathOperandA
    bpl @aPositive
    sec
    lda z:<setupZero
    sbc z:<mathOperandA
    sta z:<mathOperandA
@aPositive:
    lda z:<mathOperandB
    bpl @bPositive
    sec
    lda z:<setupZero
    sbc z:<mathOperandB
    sta z:<mathOperandB
@bPositive:
    jsr Math_Multiply8
    pla
    bpl @done
    lda z:<mathResult
    eor #$FF
    sbc f:$7FFFFF & (Gfx_ObjTiles_Type91+602),x
@done:
    rts

; Signed 16 x 16 multiply: |A| * |B| with Math_Multiply16, mathResult (32 bits) negated when the signs differ.
Math_MultiplySigned16:
    lda z:<mathOperandA
    eor z:<mathOperandB
    pha
    lda z:<mathOperandA
    bpl @aPositive
    sec
    lda z:<setupZero
    sbc z:<mathOperandA
    sta z:<mathOperandA
@aPositive:
    lda z:<mathOperandB
    bpl @bPositive
    sec
    lda z:<setupZero
    sbc z:<mathOperandB
    sta z:<mathOperandB
@bPositive:
    jsr Math_Multiply16
    pla
    bpl @done
    sec
    lda z:<setupZero
    sbc z:<mathResult
    sta z:<mathResult
    lda z:<setupZero
    sbc z:<(mathResult+2)
    sta z:<(mathResult+2)
@done:
    rts

; Signed 32 x 32 multiply: |A| * |B| with Math_Multiply32, mathResult (64 bits) negated when the signs differ.
Math_MultiplySigned32:
    lda z:<(mathOperandA+2)
    eor z:<(mathOperandB+2)
    pha
    lda z:<(mathOperandA+2)
    bpl @aPositive
    sec
    lda z:<setupZero
    sbc z:<mathOperandA
    sta z:<mathOperandA
    lda z:<setupZero
    sbc z:<(mathOperandA+2)
    sta z:<(mathOperandA+2)
@aPositive:
    lda z:<(mathOperandB+2)
    bpl @bPositive
    sec
    lda z:<setupZero
    sbc z:<mathOperandB
    sta z:<mathOperandB
    lda z:<setupZero
    sbc z:<(mathOperandB+2)
    sta z:<(mathOperandB+2)
@bPositive:
    jsr Math_Multiply32
    pla
    bpl @done
    sec
    lda z:<setupZero
    sbc z:<mathResult
    sta z:<mathResult
    lda z:<setupZero
    sbc z:<(mathResult+2)
    sta z:<(mathResult+2)
    lda z:<setupZero
    sbc z:<(mathResult+4)
    sta z:<(mathResult+4)
    lda z:<setupZero
    sbc z:<(mathResult+6)
    sta z:<(mathResult+6)
@done:
    rts

; Signed 8 x 8 multiply on the PPU (M7A = sign-extended mathOperandA byte, M7B = mathOperandB byte):
; mathResult = MPYL/MPYM. Unreferenced. Enter with M = 8.
Math_MultiplySigned8Ppu:
    lda z:<mathOperandA
    php
    sta f:M7A
    lda z:<setupZero
    plp
    bpl @storeSignByte
    .a8
    lda #$FF
@storeSignByte:
    sta f:M7A
    lda z:<mathOperandB
    sta f:M7B
    lda f:MPYL
    sta z:<mathResult
    lda f:MPYM
    sta z:<(mathResult+1)
    rts

; Signed 16 x 16 multiply on the PPU: mathOperandA times the low, then the high byte of mathOperandB
; (M7A/M7B), mathResult = 32-bit sum. M7B takes a signed byte, so the low-byte product is wrong when
; mathOperandB's low byte is $80 or more. Unreferenced. Enter with any M; returns with M = 16.
Math_MultiplySigned16Ppu:
    sep #$20
    .a8
    lda z:<mathOperandA
    sta f:M7A
    lda z:<(mathOperandA+1)
    sta f:M7A
    lda z:<mathOperandB
    sta f:M7B
    lda f:MPYL
    sta z:<mathResult
    lda f:MPYM
    sta z:<(mathResult+1)
    lda f:MPYH
    sta z:<(mathResult+2)
    stz z:<(mathResult+3)
    bpl @highPositive
    lda #$FF
    sta z:<(mathResult+3)
@highPositive:
    lda z:<mathOperandA
    sta f:M7A
    lda z:<(mathOperandA+1)
    sta f:M7A
    lda z:<(mathOperandB+1)
    sta f:M7B
    clc
    lda z:<setupZero
    adc z:<mathResult
    sta z:<mathResult
    lda f:MPYL
    adc z:<(mathResult+1)
    sta z:<(mathResult+1)
    lda f:MPYM
    adc z:<(mathResult+2)
    sta z:<(mathResult+2)
    lda f:MPYH
    adc z:<(mathResult+3)
    sta z:<(mathResult+3)
    rep #$20
    .a16
    rts

; Unsigned 8 / 8 divide with the CPU divider: mathResult = mathOperandA / mathOperandB, mathRemainder =
; remainder (bytes). Enter with M = 8. Out: A = 0, or A = $FF (Z clear) when the divisor is 0.
Math_Divide8:
    lda z:<mathOperandA
    sta f:WRDIVL
    .a8
    lda #$00
    sta f:WRDIVH
    lda z:<mathOperandB
    beq @divideByZero
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda f:RDDIVL
    sta z:<mathResult
    lda f:RDMPYL
    sta z:<mathRemainder
    lda z:<setupZero
    rts
@divideByZero:
    lda #$FF
    rts

; Unsigned 16 / 16 divide by shift and subtract: mathResult = mathOperandA / mathOperandB, mathRemainder =
; remainder (mathOperandA is shifted out). Out: A = 0 (Z set), or A = $FFFF when the divisor is 0.
Math_Divide16:
    lda z:<mathOperandB
    beq @divideByZero
    php
    sep #$10
    .i8
    stz z:<mathResult
    lda z:<setupZero
    ldx #$10
@nextBit:
    asl z:<mathResult
    asl z:<mathOperandA
    rol a
    cmp z:<mathOperandB
    bcc @noSubtract
    sbc z:<mathOperandB
    inc z:<mathResult
@noSubtract:
    dex
    bne @nextBit
    sta z:<mathRemainder
    plp
    lda z:<setupZero
    rts
@divideByZero:
    .a16
    lda #$FFFF
    rts

; Unsigned 32 / 32 divide: mathResult (32) = mathOperandA / mathOperandB, mathRemainder (32) = remainder.
; Out: A = 0, or $FFFF when the divisor is 0.
Math_Divide32:
    lda z:<mathOperandB
    ora z:<(mathOperandB+2)
    beq @divideByZero
    php
    sep #$10
    .i8
    stz z:<mathResult
    stz z:<(mathResult+2)
    stz z:<mathRemainder
    stz z:<(mathRemainder+2)
    ldx #$20
@nextBit:
    asl z:<mathResult
    rol z:<(mathResult+2)
    asl z:<mathOperandA
    rol z:<(mathOperandA+2)
    rol z:<mathRemainder
    rol z:<(mathRemainder+2)
    sec
    lda z:<mathRemainder
    sbc z:<mathOperandB
    lda z:<(mathRemainder+2)
    sbc z:<(mathOperandB+2)
    bcc @noSubtract
    sec
    lda z:<mathRemainder
    sbc z:<mathOperandB
    sta z:<mathRemainder
    lda z:<(mathRemainder+2)
    sbc z:<(mathOperandB+2)
    sta z:<(mathRemainder+2)
    inc z:<mathResult
    bne @noSubtract
    inc z:<(mathResult+2)
@noSubtract:
    dex
    bne @nextBit
    plp
    lda z:<setupZero
    rts
@divideByZero:
    .a16
    lda #$FFFF
    rts

; Signed 8 / 8 divide (unreferenced): Math_Divide8 on the magnitudes, quotient negated when the signs
; differ, remainder takes the dividend's sign. Out: A = 0, $FF on a zero divisor. M = 8.
Math_DivideSigned8:
    lda z:<mathOperandA
    pha
    eor z:<mathOperandB
    pha
    lda z:<mathOperandA
    bpl @aPositive
    sec
    lda z:<setupZero
    sbc z:<mathOperandA
    sta z:<mathOperandA
@aPositive:
    lda z:<mathOperandB
    bpl @bPositive
    sec
    lda z:<setupZero
    sbc z:<mathOperandB
    sta z:<mathOperandB
@bPositive:
    jsr Math_Divide8
    bne @divideByZero
    pla
    bpl @quotientPositive
    sec
    lda z:<setupZero
    sbc z:<mathResult
    sta z:<mathResult
@quotientPositive:
    pla
    bpl @done
    sec
    lda z:<setupZero
    sbc z:<mathRemainder
    sta z:<mathRemainder
@done:
    rts
@divideByZero:
    pla
    pla
    .a8
    lda #$FF
    rts

; Signed 16 / 16 divide: Math_Divide16 on the magnitudes, quotient negated when the signs differ,
; remainder takes the dividend's sign. Out: A = 0 (Z set), $FFFF on a zero divisor.
Math_DivideSigned16:
    lda z:<mathOperandA
    pha
    eor z:<mathOperandB
    pha
    lda z:<mathOperandA
    bpl @aPositive
    sec
    lda z:<setupZero
    sbc z:<mathOperandA
    sta z:<mathOperandA
@aPositive:
    lda z:<mathOperandB
    bpl @bPositive
    sec
    lda z:<setupZero
    sbc z:<mathOperandB
    sta z:<mathOperandB
@bPositive:
    jsr Math_Divide16
    bne @divideByZero
    pla
    bpl @quotientPositive
    sec
    lda z:<setupZero
    sbc z:<mathResult
    sta z:<mathResult
@quotientPositive:
    pla
    bpl @done
    sec
    lda z:<setupZero
    sbc z:<mathRemainder
    sta z:<mathRemainder
@done:
    rts
@divideByZero:
    pla
    pla
    .a16
    lda #$FFFF
    rts

; Signed 32 / 32 divide (Math_Divide32 on the magnitudes, signs as in Math_DivideSigned16).
Math_DivideSigned32:
    lda z:<(mathOperandA+2)
    pha
    eor z:<(mathOperandB+2)
    pha
    lda z:<(mathOperandA+2)
    bpl @aPositive
    sec
    lda z:<setupZero
    sbc z:<mathOperandA
    sta z:<mathOperandA
    lda z:<setupZero
    sbc z:<(mathOperandA+2)
    sta z:<(mathOperandA+2)
@aPositive:
    lda z:<(mathOperandB+2)
    bpl @bPositive
    sec
    lda z:<setupZero
    sbc z:<mathOperandB
    sta z:<mathOperandB
    lda z:<setupZero
    sbc z:<(mathOperandB+2)
    sta z:<(mathOperandB+2)
@bPositive:
    jsr Math_Divide32
    bne @divideByZero
    pla
    bpl @quotientPositive
    sec
    lda z:<setupZero
    sbc z:<mathResult
    sta z:<mathResult
    lda z:<setupZero
    sbc z:<(mathResult+2)
    sta z:<(mathResult+2)
@quotientPositive:
    pla
    bpl @done
    sec
    lda z:<setupZero
    sbc z:<mathRemainder
    sta z:<mathRemainder
    lda z:<setupZero
    sbc z:<(mathRemainder+2)
    sta z:<(mathRemainder+2)
@done:
    rts
@divideByZero:
    pla
    pla
    .a16
    lda #$FFFF
    rts

; Integer square root: mathOperandB (word) = floor(sqrt(mathOperandA, 32 bits)), two bits per step;
; setupWorkArea+14 holds the remainder. mathOperandA is consumed. Returns with 16-bit index.
Math_SquareRoot32:
    sep #$10
    .i8
    stz z:<mathOperandB
    stz z:<(setupWorkArea+14)
    ldx #$10
@nextBitPair:
    lda z:<(mathOperandA+2)
    .a16
    cmp #$4000
    lda z:<(setupWorkArea+14)
    sbc z:<mathOperandB
    bcc @shiftResultBit
    sta z:<(setupWorkArea+14)
    lda z:<(mathOperandA+2)
    sbc #$4000
    sta z:<(mathOperandA+2)
    sec
@shiftResultBit:
    rol z:<mathOperandB
    asl z:<mathOperandA
    rol z:<(mathOperandA+2)
    rol z:<(setupWorkArea+14)
    asl z:<mathOperandA
    rol z:<(mathOperandA+2)
    rol z:<(setupWorkArea+14)
    dex
    bne @nextBitPair
    rep #$10
    .i16
    rts

; Direction (0-3) from the point (mathResult, mathRemainder) to (mathOperandA, mathOperandB):
; quadrant, then which axis is longer. Out: A = 0-3 (as SetupObj_GetDirection4ToTarget returns it).
Math_Direction4:
    jsr Math_SubtractPoints
    jsr Math_GetQuadrant
    jsr Math_AbsDelta
    jsr Math_SplitQuadrant2
    lda z:<mathQuadrant
    lsr a
    bcs @oddQuadrant
    .a16
    lda #$0001
    sec
    sbc z:<mathSector
    sta z:<mathSector
@oddQuadrant:
    lda z:<mathQuadrant
    clc
    adc z:<mathSector
    cmp #$0004
    bne @done
    lda z:<setupZero
@done:
    rts

; Direction (0-7) from (mathResult, mathRemainder) to (mathOperandA, mathOperandB): quadrant * 2 plus the
; sector of Math_SplitQuadrant3 (an axis ratio beyond 2:1 counts as straight). Out: A = 0-7.
Math_Direction8:
    jsr Math_SubtractPoints
    jsr Math_GetQuadrant
    jsr Math_AbsDelta
    jsr Math_SplitQuadrant3
    lda z:<mathQuadrant
    lsr a
    bcs @oddQuadrant
    .a16
    lda #$0002
    sec
    sbc z:<mathSector
    sta z:<mathSector
@oddQuadrant:
    lda z:<mathQuadrant
    asl a
    clc
    adc z:<mathSector
    cmp #$0008
    bne @done
    lda z:<setupZero
@done:
    rts

; Angle (0-$FF) from (mathResult, mathRemainder) to (mathOperandA, mathOperandB): quadrant * 64 plus a
; 0-$3F angle inside it (Math_SplitQuadrant64). Out: A = angle.
Math_Angle256:
    jsr Math_SubtractPoints
    jsr Math_GetQuadrant
    jsr Math_AbsDelta
    jsr Math_SplitQuadrant64
    lda z:<mathQuadrant
    lsr a
    bcc @evenQuadrant
    .a16
    lda #$003F
    sec
    sbc z:<mathSector
    sta z:<mathSector
@evenQuadrant:
    lda z:<mathQuadrant
    xba
    lsr a
    lsr a
    clc
    adc z:<mathSector
    cmp #$0100
    bcc @done
    lda z:<setupZero
@done:
    rts

; mathOperandA -= mathResult, mathOperandB -= mathRemainder: the vector dx, dy.
Math_SubtractPoints:
    sec
    lda z:<mathOperandA
    sbc z:<mathResult
    sta z:<mathOperandA
    sec
    lda z:<mathOperandB
    sbc z:<mathRemainder
    sta z:<mathOperandB
    rts

; mathQuadrant = quadrant of (dx = mathOperandA, dy = mathOperandB): 0 = +x +y, 1 = -x +y, 2 = -x -y, 3 = +x -y.
Math_GetQuadrant:
    stz z:<mathQuadrant
    lda z:<mathOperandB
    bpl @yPositive
    inc z:<mathQuadrant
    inc z:<mathQuadrant
@yPositive:
    lda z:<mathOperandA
    bpl @xPositive
    inc z:<mathQuadrant
@xPositive:
    lda z:<mathQuadrant
    .a16
    cmp #$0002
    bcc @done
    eor #$0001
    sta z:<mathQuadrant
@done:
    rts

; mathOperandA = |mathOperandA|, mathOperandB = |mathOperandB|.
Math_AbsDelta:
    lda z:<mathOperandA
    bpl @xPositive
    sec
    lda z:<setupZero
    sbc z:<mathOperandA
    sta z:<mathOperandA
@xPositive:
    lda z:<mathOperandB
    bpl @done
    sec
    lda z:<setupZero
    sbc z:<mathOperandB
    sta z:<mathOperandB
@done:
    rts

; mathSector = 0 when |dy| >= |dx|, else 1.
Math_SplitQuadrant2:
    sec
    lda z:<mathOperandB
    sbc z:<mathOperandA
    bcc @xLonger
    stz z:<mathSector
    bra @done
@xLonger:
    .a16
    lda #$0001
    sta z:<mathSector
@done:
    rts

; mathSector = 0 when |dy| / 2 >= |dx|, 2 when |dx| / 2 >= |dy|, else 1 (the diagonal).
; In: mathOperandA = |dx|, mathOperandB = |dy|. Uses mathResult and mathRemainder as scratch.
Math_SplitQuadrant3:
    .a16
    lda #$0002
    sta z:<mathSector
    lda z:<mathOperandB
    sta z:<mathRemainder
    lsr z:<mathRemainder
    sec
    lda z:<mathRemainder
    sbc z:<mathOperandA
    bcc @notMostlyVertical
    stz z:<mathSector
    bra @done
@notMostlyVertical:
    lda z:<mathOperandA
    sta z:<mathResult
    lsr z:<mathResult
    sec
    lda z:<mathResult
    sbc z:<mathOperandB
    bcs @done
    dec z:<mathSector
@done:
    rts

; mathSector = an angle 0-$3E inside the quadrant: $1F - min(|dx| / |dy|, 31) when |dx| >= |dy|, else
; $1F + min(|dy| / |dx|, 31) (Math_Divide16; |dx| = 0 counts as 31). In: mathOperandA = |dx|,
; mathOperandB = |dy|. With |dy| = 0 the divide is refused and the stale mathResult (the origin x) is used.
Math_SplitQuadrant64:
    .a16
    lda #$001F
    sta z:<mathSector
    lda z:<mathOperandA
    cmp z:<mathOperandB
    bcc @yLonger
    jsr Math_Divide16
    lda z:<mathResult
    cmp #$0020
    bcc @subtractRatio
    lda #$001F
@subtractRatio:
    sta z:<mathResult
    lda z:<mathSector
    sec
    sbc z:<mathResult
    sta z:<mathSector
    rts
@yLonger:
    lda z:<mathOperandA
    beq @maxRatio
    sta z:<mathResult
    lda z:<mathOperandB
    sta z:<mathOperandA
    lda z:<mathResult
    sta z:<mathOperandB
    jsr Math_Divide16
    lda z:<mathResult
    cmp #$0020
    bcc @addRatio
@maxRatio:
    lda #$001F
@addRatio:
    sta z:<mathResult
    lda z:<mathSector
    clc
    adc z:<mathResult
    sta z:<mathSector
    rts

; Unit vector from (setupScratch+0, +4) to (setupScratch+8, +12): dx / distance into setupScratch+16 (fraction)
; and +18 (integer), dy / distance into +20 / +22 (16.16 fixed point, Math_DivideSigned32), distance into
; +24 (Math_Distance). A vertical vector (dx = 0) gives 0 and +-1.0 directly. +8 / +12 are overwritten
; with dx, dy.
Math_UnitVector:
    sec
    lda z:<(setupScratch+12)
    sbc z:<(setupScratch+4)
    sta z:<(setupScratch+12)
    sec
    lda z:<(setupScratch+8)
    sbc z:<setupScratch
    sta z:<(setupScratch+8)
    lda z:<(setupScratch+8)
    bne @notVertical
    lda z:<(setupScratch+12)
    sta z:<(setupScratch+24)
    lda z:<(setupScratch+24)
    bpl @verticalUnit
    sec
    lda z:<setupZero
    sbc z:<(setupScratch+24)
    sta z:<(setupScratch+24)
@verticalUnit:
    stz z:<(setupScratch+16)
    stz z:<(setupScratch+18)
    lda z:<(setupScratch+12)
    bmi @negativeY
    .a16
    lda #$0001
    sta z:<(setupScratch+22)
    stz z:<(setupScratch+20)
    rts
@negativeY:
    lda #$FFFF
    sta z:<(setupScratch+22)
    stz z:<(setupScratch+20)
    rts
@notVertical:
    jsr Math_Distance
    stz z:<mathOperandA
    lda z:<(setupScratch+8)
    sta z:<(mathOperandA+2)
    stz z:<(mathOperandB+2)
    lda z:<(setupScratch+24)
    sta z:<mathOperandB
    jsr Math_DivideSigned32
    lda z:<mathResult
    sta z:<(setupScratch+16)
    lda z:<(mathResult+2)
    sta z:<(setupScratch+18)
    stz z:<mathOperandA
    lda z:<(setupScratch+12)
    sta z:<(mathOperandA+2)
    stz z:<(mathOperandB+2)
    lda z:<(setupScratch+24)
    sta z:<mathOperandB
    jsr Math_DivideSigned32
    lda z:<mathResult
    sta z:<(setupScratch+20)
    lda z:<(mathResult+2)
    sta z:<(setupScratch+22)
    rts

; setupScratch+24 = sqrt(dx^2 + dy^2) for dx = setupScratch+8, dy = setupScratch+12 (Math_MultiplySigned16,
; Math_SquareRoot32); setupScratch+16 to +26 are used as scratch.
Math_Distance:
    lda z:<(setupScratch+12)
    sta z:<mathOperandA
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<mathResult
    sta z:<(setupScratch+16)
    lda z:<(mathResult+2)
    sta z:<(setupScratch+18)
    lda z:<(setupScratch+8)
    sta z:<mathOperandA
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<mathResult
    sta z:<(setupScratch+24)
    lda z:<(mathResult+2)
    sta z:<(setupScratch+26)
    clc
    lda z:<(setupScratch+16)
    adc z:<(setupScratch+24)
    sta z:<(setupScratch+16)
    lda z:<(setupScratch+18)
    adc z:<(setupScratch+26)
    sta z:<(setupScratch+18)
    lda z:<(setupScratch+16)
    sta z:<mathOperandA
    lda z:<(setupScratch+18)
    sta z:<(mathOperandA+2)
    jsr Math_SquareRoot32
    lda z:<mathOperandB
    sta z:<(setupScratch+24)
    rts
