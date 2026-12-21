; actor/palette_cycle_step.s
; C0:ED08-C0:EE8C  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Actor_StepPaletteCycle, Actor_StepPaletteCycle2

; Steps actor X's first palette cycle every 4th frame. In: A (8-bit) = colorCycle (bit 7 set).
; Bit 5: rotates the colours numbered +1 to +3 (low nibbles) of the actor's palette row (Palette_RotateColours, brl). Otherwise
; the index +3 moves between +1 and +2, bit 6 = counting down; at the top, control bit 0 turns it
; round, else it restarts at +1. Then copies 15 colours from Pal_Sprites + 30 * index to
; spritePaletteShadow at paletteOffset.
Actor_StepPaletteCycle:
    sep #$20
    .a8
    sta z:cycleControl
    lda z:frameCounter
    and #$03
    beq @step
    rts
@step:
    lda z:cycleControl
    bit #$20
    beq @notRotate
    lda a:.loword(actors+Actor::colorCycle+3),x
    xba
    lda a:.loword(actors+Actor::colorCycle+1),x
    ldy a:.loword(actors+Actor::paletteOffset),x
    dey
    dey
    brl Palette_RotateColours
@notRotate:
    bit #$40
    bne @countingDown
    lda a:.loword(actors+Actor::colorCycle+3),x
    cmp a:.loword(actors+Actor::colorCycle+2),x
    bcc @stepUp
    lsr z:cycleControl
    bcs @turnDown
    lda a:.loword(actors+Actor::colorCycle+1),x
    sta a:.loword(actors+Actor::colorCycle+3),x
    bra @loadColours
@turnDown:
    dec a
    sta a:.loword(actors+Actor::colorCycle+3),x
    pha
    lda a:.loword(actors+Actor::colorCycle),x
    eor #$40
    sta a:.loword(actors+Actor::colorCycle),x
    pla
    bra @loadColours
@stepUp:
    inc a
    sta a:.loword(actors+Actor::colorCycle+3),x
    bra @loadColours
@countingDown:
    lda a:.loword(actors+Actor::colorCycle+3),x
    cmp a:.loword(actors+Actor::colorCycle+1),x
    beq @turnUp
    bcs @stepDown
@turnUp:
    inc a
    sta a:.loword(actors+Actor::colorCycle+3),x
    pha
    lda a:.loword(actors+Actor::colorCycle),x
    eor #$40
    sta a:.loword(actors+Actor::colorCycle),x
    pla
    bra @loadColours
@stepDown:
    dec a
    sta a:.loword(actors+Actor::colorCycle+3),x
@loadColours:
    ldy a:.loword(actors+Actor::paletteOffset),x
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    lda #^Pal_Sprites
    sta z:cycleColourSource+2
    rep #$20
    .a16
    lda #.loword(Pal_Sprites)
    clc
    adc f:RDMPYL
    sta z:cycleColourSource
    lda #$000F
    sta z:cycleColoursLeft
@copyLoop:
    lda [cycleColourSource]
    sta a:spritePaletteShadow,y
    inc z:cycleColourSource
    inc z:cycleColourSource
    iny
    iny
    dec z:cycleColoursLeft
    bne @copyLoop
    sep #$20
    .a8
    rts

; Rotates a range of colours in spritePaletteShadow left by one (the first colour moves to the
; end). In: A low nibble = first colour, B low nibble = last colour, Y = row offset. Returns A 8-bit.
Palette_RotateColours:
    sty z:rotateRowBase
    rep #$20
    .a16
    pha
    and #$000F
    asl a
    clc
    adc z:rotateRowBase
    tay
    pla
    xba
    and #$000F
    asl a
    clc
    adc z:rotateRowBase
    sta z:rotateRangeEnd
    lda a:spritePaletteShadow,y
    pha
@shiftLoop:
    lda a:spritePaletteShadow+2,y
    sta a:spritePaletteShadow,y
    iny
    iny
    cpy z:rotateRangeEnd
    bcc @shiftLoop
    pla
    sta a:spritePaletteShadow,y
    sep #$20
    .a8
    rts

; Steps actor X's second palette cycle. In: A (8-bit) = colorCycle2 (bit 7 set). colorCycle2Delay:
; high nibble = reload (set by AnimScript command $B9), low nibble = count; no delay when the
; high nibble is 0. Bit 5: rotates the colours numbered +1 to +3 (low nibbles), counted from colorSetOffset (Palette_RotateColours, brl).
; Otherwise the same up/down stepping as Actor_StepPaletteCycle, copying 5 colours from
; Anim_ColorSets + 10 * index to spritePaletteShadow at colorSetOffset.
Actor_StepPaletteCycle2:
    sep #$20
    .a8
    sta z:cycleControl
    lda a:.loword(actors+Actor::colorCycle2Delay),x
    bit #$F0
    beq @step
    pha
    and #$0F
    dec a
    bmi @reloadDelay
    pla
    dec a
    sta a:.loword(actors+Actor::colorCycle2Delay),x
    rts
@reloadDelay:
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    ora a:.loword(actors+Actor::colorCycle2Delay),x
    sta a:.loword(actors+Actor::colorCycle2Delay),x
@step:
    lda z:cycleControl
    bit #$20
    beq @notRotate
    lda a:.loword(actors+Actor::colorCycle2+3),x
    xba
    lda a:.loword(actors+Actor::colorCycle2+1),x
    ldy a:.loword(actors+Actor::colorSetOffset),x
    brl Palette_RotateColours
@notRotate:
    bit #$40
    bne @countingDown
    lda a:.loword(actors+Actor::colorCycle2+3),x
    cmp a:.loword(actors+Actor::colorCycle2+2),x
    bcc @stepUp
    lsr z:cycleControl
    bcs @turnDown
    lda a:.loword(actors+Actor::colorCycle2+1),x
    sta a:.loword(actors+Actor::colorCycle2+3),x
    bra @loadColours
@turnDown:
    dec a
    sta a:.loword(actors+Actor::colorCycle2+3),x
    pha
    lda a:.loword(actors+Actor::colorCycle2),x
    eor #$40
    sta a:.loword(actors+Actor::colorCycle2),x
    pla
    bra @loadColours
@stepUp:
    inc a
    sta a:.loword(actors+Actor::colorCycle2+3),x
    bra @loadColours
@countingDown:
    lda a:.loword(actors+Actor::colorCycle2+3),x
    cmp a:.loword(actors+Actor::colorCycle2+1),x
    beq @turnUp
    bcs @stepDown
@turnUp:
    inc a
    sta a:.loword(actors+Actor::colorCycle2+3),x
    pha
    lda a:.loword(actors+Actor::colorCycle2),x
    eor #$40
    sta a:.loword(actors+Actor::colorCycle2),x
    pla
    bra @loadColours
@stepDown:
    dec a
    sta a:.loword(actors+Actor::colorCycle2+3),x
@loadColours:
    ldy a:.loword(actors+Actor::colorSetOffset),x
    sta f:WRMPYA
    lda #$0A
    sta f:WRMPYB
    lda #^Anim_ColorSets
    sta z:cycleColourSource+2
    rep #$20
    .a16
    lda #.loword(Anim_ColorSets)
    clc
    adc f:RDMPYL
    sta z:cycleColourSource
    lda #$0005
    sta z:cycleColoursLeft
@copyLoop:
    lda [cycleColourSource]
    sta a:spritePaletteShadow,y
    inc z:cycleColourSource
    inc z:cycleColourSource
    iny
    iny
    dec z:cycleColoursLeft
    bne @copyLoop
    sep #$20
    .a8
    rts
