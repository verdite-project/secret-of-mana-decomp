; object/object_c227f2.s
; C2:27F2-C2:37F8
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export PaletteFade_StartRow, PaletteFade_StartColor, PaletteFade_StepsColors0To3
.export PaletteFade_StepsColors4To7, PaletteFade_StepsColors8To11, PaletteFade_StepsColors12To15
.export PaletteFade_StepsOneColor, PaletteFade_NextState, PaletteFade_StepRow, PaletteFade_StepColor
.export PaletteFade_Finish, Math_Cos, Math_Sin, Math_Multiply8, Math_Multiply16, Math_Multiply32
.export Math_MultiplySigned16, Math_MultiplySigned32, Math_Divide16, Math_Divide32
.export Math_DivideSigned16, Math_Direction4, Math_Direction8, Math_Angle256, Math_UnitVector
.export SetupRng_Range, SetupRng_Seed, Setup_PlaySong, Setup_PlaySfx, Setup_SetMusicVolume
.export SetupShadow_Update, SetupExplosion_Update, SetupChild_Update, SetupObj_FindNearestCharacter
.export SetupObj_FindFarthestCharacter, SetupObj_AccelerateInDirection, SetupObj_AimVelocityAtTarget
.export ScriptedObj_SetThinkDelay, SetupObj_SpawnShadow, SetupObj_SpawnProjectile
.export SetupObj_SpawnFromRecord, SetupObj_TestDead, SetupObj_TestHitDisplayDone
.export SetupObj_TestEntityOffsetHigh, SetupObj_MoveWithCollision
.export SetupObj_MoveSubpixelWithCollision, SetupObj_TestLanded

; Palette task state 0 (SetupObj_PaletteTaskStates): prepares the fade of a whole palette row.
; rowAddress = bgPaletteShadow row (7E:0600 + 32 * low byte of target); the row's 16 colours are split
; into record + $100 (currentRgb), the 16 colours of paletteId (SetupGfx_PaletteAddrs, bank $C2, copied
; to setupScratch first) into record + $160 (targetRgb). In: setupCurObject. Out: state = 1, carry clear.
PaletteFade_StartRow:
    ldx z:<setupCurObject
    .a16
    lda #$0001
    sta a:PaletteTask::state,x
    lda a:PaletteTask::target,x
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    sta z:<setupWorkPtr
    sta a:PaletteTask::rowAddress,x
    lda z:<setupCurObject
    clc
    adc #$0100
    sta z:<setupSrcPtr
    sta a:PaletteTask::currentRgb,x
    lda #$0020
    sta z:<(setupWorkArea+42)
    jsr PaletteFade_SplitColors
    ldx z:<setupCurObject
    lda #$C200
    sta z:<(setupWorkPtr+1)
    lda a:PaletteTask::paletteId,x
    asl a
    tax
    lda f:SetupGfx_PaletteAddrs,x
    sta z:<setupWorkPtr
    ldx z:<setupZero
    txy
@copyTargetColors:
    lda [<setupWorkPtr],y
    sta z:<setupScratch,x
    iny
    iny
    inx
    inx
    .i16
    cpx #$0020
    bcc @copyTargetColors
    ldx z:<setupCurObject
    lda #$0295
    sta z:<setupWorkPtr
    lda z:<setupCurObject
    clc
    adc #$0160
    sta z:<setupSrcPtr
    sta a:PaletteTask::targetRgb,x
    lda #$0020
    sta z:<(setupWorkArea+42)
    jsr PaletteFade_SplitColors
    clc
    rts

; Palette task state 0 with option bit 15 (SetupObj_PaletteTaskStatesAlt): the same for one colour (index
; in bits 8-11 of target, row in bits 0-3): rowAddress points at that colour; it is split into
; record + $30, the same colour of paletteId (one word, MVN to setupScratch) into record + $36.
; In: setupCurObject. Out: state + 1, carry clear.
PaletteFade_StartColor:
    ldx z:<setupCurObject
    inc a:PaletteTask::state,x
    lda a:PaletteTask::target,x
    .a16
    and #$0F00
    xba
    asl a
    sta z:<(setupWorkArea+44)
    lda a:PaletteTask::target,x
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    adc z:<(setupWorkArea+44)
    sta z:<setupWorkPtr
    sta a:PaletteTask::rowAddress,x
    lda z:<setupCurObject
    clc
    adc #$0030
    sta z:<setupSrcPtr
    sta a:PaletteTask::currentRgb,x
    lda #$0002
    sta z:<(setupWorkArea+42)
    jsr PaletteFade_SplitColors
    ldx z:<setupCurObject
    lda a:PaletteTask::paletteId,x
    asl a
    tax
    lda z:<(setupWorkArea+44)
    clc
    adc f:SetupGfx_PaletteAddrs,x
    tax
    .i16
    ldy #$0295
    lda #$0001
    mvn $C20000,$7E0000
    ldx z:<setupCurObject
    lda #$0295
    sta z:<setupWorkPtr
    lda z:<setupCurObject
    clc
    adc #$0036
    sta z:<setupSrcPtr
    sta a:PaletteTask::targetRgb,x
    lda #$0002
    sta z:<(setupWorkArea+42)
    jsr PaletteFade_SplitColors
    clc
    rts

; Splits BGR555 colours into three 8.8 words each, in the order blue, green, red (component << 8).
; In: setupWorkPtr = source colours (not advanced), setupSrcPtr = destination (advanced by 6 per colour),
; setupWorkArea+42 = source byte count (2 per colour). Switches to 8-bit index and back.
PaletteFade_SplitColors:
    sep #$10
    .i8
    ldy z:<setupZero
@nextColor:
    .a16
    lda #$7C00
    and (<setupWorkPtr),y
    lsr a
    lsr a
    sta (<setupSrcPtr)
    inc z:<setupSrcPtr
    inc z:<setupSrcPtr
    lda #$03E0
    and (<setupWorkPtr),y
    asl a
    asl a
    asl a
    sta (<setupSrcPtr)
    inc z:<setupSrcPtr
    inc z:<setupSrcPtr
    lda #$001F
    and (<setupWorkPtr),y
    xba
    sta (<setupSrcPtr)
    inc z:<setupSrcPtr
    inc z:<setupSrcPtr
    iny
    iny
    cpy z:<(setupWorkArea+42)
    bne @nextColor
    rep #$10
    .i16
    rts

; Palette task state 1: per-step deltas of colours 0-3 (PaletteFade_ComputeSteps over 24 bytes). State + 1, carry clear.
PaletteFade_StepsColors0To3:
    ldx z:<setupCurObject
    inc a:PaletteTask::state,x
    lda a:PaletteTask::currentRgb,x
    sta z:<setupWorkPtr
    lda a:PaletteTask::targetRgb,x
    sta z:<setupSrcPtr
    .a16
    lda #$0018
    sta z:<(setupWorkArea+42)
    jsr PaletteFade_ComputeSteps
    clc
    rts

; Palette task state 2: per-step deltas of colours 4-7. State + 1, carry clear.
PaletteFade_StepsColors4To7:
    ldx z:<setupCurObject
    inc a:PaletteTask::state,x
    lda a:PaletteTask::currentRgb,x
    clc
    .a16
    adc #$0018
    sta z:<setupWorkPtr
    lda a:PaletteTask::targetRgb,x
    clc
    adc #$0018
    sta z:<setupSrcPtr
    lda #$0018
    sta z:<(setupWorkArea+42)
    jsr PaletteFade_ComputeSteps
    clc
    rts

; Palette task state 3: per-step deltas of colours 8-11. State + 1, carry clear.
PaletteFade_StepsColors8To11:
    ldx z:<setupCurObject
    inc a:PaletteTask::state,x
    lda a:PaletteTask::currentRgb,x
    clc
    .a16
    adc #$0030
    sta z:<setupWorkPtr
    lda a:PaletteTask::targetRgb,x
    clc
    adc #$0030
    sta z:<setupSrcPtr
    lda #$0018
    sta z:<(setupWorkArea+42)
    jsr PaletteFade_ComputeSteps
    clc
    rts

; Palette task state 4: per-step deltas of colours 12-15. State + 1, carry clear.
PaletteFade_StepsColors12To15:
    ldx z:<setupCurObject
    inc a:PaletteTask::state,x
    lda a:PaletteTask::currentRgb,x
    clc
    .a16
    adc #$0048
    sta z:<setupWorkPtr
    lda a:PaletteTask::targetRgb,x
    clc
    adc #$0048
    sta z:<setupSrcPtr
    lda #$0018
    sta z:<(setupWorkArea+42)
    jsr PaletteFade_ComputeSteps
    clc
    rts

; Palette task state 1 (one colour): per-step deltas of its three components; state = 2, carry clear.
PaletteFade_StepsOneColor:
    ldx z:<setupCurObject
    .a16
    lda #$0002
    sta a:PaletteTask::state,x
    lda a:PaletteTask::currentRgb,x
    sta z:<setupWorkPtr
    lda a:PaletteTask::targetRgb,x
    sta z:<setupSrcPtr
    lda #$0006
    sta z:<(setupWorkArea+42)
    jsr PaletteFade_ComputeSteps
    clc
    rts

; Palette task states 2-4 of the one-colour fade: nothing to do, state + 1, carry clear.
PaletteFade_NextState:
    ldx z:<setupCurObject
    inc a:PaletteTask::state,x
    clc
    rts

; Replaces each target component word with (target - current) / stepsLeft (Math_DivideSigned16).
; In: X = task record (stepsLeft), setupWorkPtr = current components, setupSrcPtr = target components
; (overwritten with the deltas), setupWorkArea+42 = byte count. Uses setupWorkArea+44; 8-bit index inside.
PaletteFade_ComputeSteps:
    lda a:PaletteTask::stepsLeft,x
    sta z:<(setupWorkArea+44)
    sep #$10
    .i8
    ldy z:<setupZero
@nextComponent:
    lda (<setupSrcPtr),y
    sec
    sbc (<setupWorkPtr),y
    sta z:<mathOperandA
    lda z:<(setupWorkArea+44)
    sta z:<mathOperandB
    jsr Math_DivideSigned16
    lda z:<mathResult
    sta (<setupSrcPtr),y
    iny
    iny
    cpy z:<(setupWorkArea+42)
    bne @nextComponent
    rep #$10
    .i16
    rts

; Palette task state 5: adds the deltas to the 16 current colours and writes them joined
; (PaletteFade_JoinColors) to rowAddress; when stepsLeft counts down to 0, state + 1. Carry clear.
PaletteFade_StepRow:
    ldx z:<setupCurObject
    lda a:PaletteTask::currentRgb,x
    sta z:<setupWorkPtr
    lda a:PaletteTask::targetRgb,x
    sta z:<setupSrcPtr
    .a16
    lda #$0060
    sta z:<(setupWorkArea+42)
    jsr PaletteFade_AddSteps
    lda a:PaletteTask::rowAddress,x
    sta z:<setupSrcPtr
    lda #$0060
    sta z:<(setupWorkArea+42)
    jsr PaletteFade_JoinColors
    ldx z:<setupCurObject
    dec a:PaletteTask::stepsLeft,x
    bne @done
    inc a:PaletteTask::state,x
@done:
    clc
    rts

; Palette task state 5 (one colour): the same for the one colour.
PaletteFade_StepColor:
    ldx z:<setupCurObject
    lda a:PaletteTask::currentRgb,x
    sta z:<setupWorkPtr
    lda a:PaletteTask::targetRgb,x
    sta z:<setupSrcPtr
    .a16
    lda #$0006
    sta z:<(setupWorkArea+42)
    jsr PaletteFade_AddSteps
    lda a:PaletteTask::rowAddress,x
    sta z:<setupSrcPtr
    lda #$0006
    sta z:<(setupWorkArea+42)
    jsr PaletteFade_JoinColors
    ldx z:<setupCurObject
    dec a:PaletteTask::stepsLeft,x
    bne @done
    inc a:PaletteTask::state,x
@done:
    clc
    rts

; Adds the words at (setupSrcPtr) to the words at (setupWorkPtr); setupWorkArea+42 = byte count.
PaletteFade_AddSteps:
    ldy z:<setupZero
@nextWord:
    clc
    lda (<setupWorkPtr),y
    adc (<setupSrcPtr),y
    sta (<setupWorkPtr),y
    iny
    iny
    cpy z:<(setupWorkArea+42)
    bne @nextWord
    rts

; Joins 8.8 blue, green, red words at (setupWorkPtr) into BGR555 colours stored at (setupSrcPtr), which
; is advanced by 2 per colour; setupWorkArea+42 = source byte count (6 per colour). Uses setupWorkArea+44.
PaletteFade_JoinColors:
    ldy z:<setupZero
@nextColor:
    lda (<setupWorkPtr),y
    iny
    iny
    .a16
    and #$1F00
    asl a
    asl a
    sta z:<(setupWorkArea+44)
    lda (<setupWorkPtr),y
    iny
    iny
    and #$1F00
    lsr a
    lsr a
    lsr a
    ora z:<(setupWorkArea+44)
    sta z:<(setupWorkArea+44)
    lda (<setupWorkPtr),y
    iny
    iny
    and #$1F00
    xba
    ora z:<(setupWorkArea+44)
    sta (<setupSrcPtr)
    inc z:<setupSrcPtr
    inc z:<setupSrcPtr
    cpy z:<(setupWorkArea+42)
    bne @nextColor
    rts

; Palette task state 6: the fade is done; carry set frees the record.
PaletteFade_Finish:
    sec
    rts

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

; Random number in 0..A: SetupRng_NextByte * (A + 1) / 256; with A = 0 the byte itself (0-255).
; In: A = range (low byte). Out: A = result; returns with 16-bit A and index, X clobbered.
; Works with DB = $00 or $7E (setupRngTable is in the low 8 KB).
SetupRng_Range:
    sep #$30
    .a8
    .i8
    pha
    jsr SetupRng_NextByte
    sta z:<mathOperandA
    pla
    beq @fullRange
    inc a
    sta z:<mathOperandB
    jsr Math_Multiply8
    lda z:<(mathResult+1)
    rep #$30
    .a16
    .i16
    and #$00FF
    rts
@fullRange:
    lda z:<mathOperandA
    rep #$30
    and #$00FF
    rts

; Next byte of the generator: advances setupRngIndexA / setupRngIndexB (mod 55) and XORs entry B into
; entry A. Out: A = new entry (8-bit A and index, as SetupRng_Range calls it).
SetupRng_NextByte:
    .i8
    ldx #$00
    jsr SetupRng_AdvanceIndex
    jsr SetupRng_AdvanceIndex
    ldx a:setupRngIndexB
    lda a:setupRngTable,x
    sta z:<(setupWorkArea+10)
    ldx a:setupRngIndexA
    lda a:setupRngTable,x
    eor z:<(setupWorkArea+10)
    sta a:setupRngTable,x
    rts

; Advances the index at setupRngIndexA + X (mod 55); X + 1. 8-bit A and index.
SetupRng_AdvanceIndex:
    inc a:setupRngIndexA,x
    lda a:setupRngIndexA,x
    .a8
    cmp #$37
    bne @done
    stz a:setupRngIndexA,x
@done:
    inx
    rts

; Seeds the generator: copies SetupRng_SeedTable to setupRngTable, setupRngIndexA = A * 55 / 256,
; setupRngIndexB = 31 entries further. In: A = seed byte (called from Setup_InitGame).
SetupRng_Seed:
    sep #$30
    .a8
    .i8
    sta a:setupRngIndexA
    ldx #$00
@copySeed:
    lda f:SetupRng_SeedTable,x
    sta a:setupRngTable,x
    inx
    cpx #$37
    bne @copySeed
    lda a:setupRngIndexA
    sta z:<mathOperandA
    lda #$37
    sta z:<mathOperandB
    jsr Math_Multiply8
    lda z:<(mathResult+1)
    sta a:setupRngIndexA
    clc
    adc #$1F
    cmp #$37
    bcc @storeIndexB
    sec
    sbc #$37
@storeIndexB:
    sta a:setupRngIndexB
    rep #$30
    .a16
    .i16
    rts

; Initial contents of setupRngTable (55 bytes).
SetupRng_SeedTable:
    .byte $9C, $F6, $F8, $63, $D9, $DB, $CB, $EC, $5E, $23, $1E, $10, $9B, $40, $61, $40
    .byte $7E, $1E, $82, $6B, $7A, $32, $74, $02, $FE, $6A, $27, $F6, $FA, $35, $08, $B6
    .byte $5F, $05, $8B, $B2, $1B, $C8, $1C, $D8, $1E, $F0, $2E, $1B, $DA, $EB, $B0, $6B
    .byte $BD, $A9, $91, $36, $39, $1D, $43

; Starts a song: soundCommand = SOUND_CMD_PLAY_SONG, operands = A (low byte), 4, $0F; Sound_Command.
; Target of the set-up script opcode sound.
Setup_PlaySong:
    sep #$20
    .a8
    xba
    lda #$01
    sta f:soundCommand
    xba
    sta f:soundOperands
    lda #$04
    sta f:soundOperands+1
    lda #$0F
    sta f:soundOperands+2
    jsl Sound_Command
    rep #$20
    .a16
    rts

; Plays a sound effect: soundCommand = SOUND_CMD_PLAY_SFX, operand 0 = A (low byte), operands 1-2 = X (word);
; Sound_Command. Returns with M = 16.
Setup_PlaySfx:
    sep #$20
    .a8
    xba
    lda #$02
    sta f:soundCommand
    xba
    sta f:soundOperands
    rep #$20
    .a16
    txa
    sta f:soundOperands+1
    jsl Sound_Command
    rts

; Sends sound command A (low byte) without operands. Unreferenced.
Setup_SendSoundCommand:
    sep #$20
    .a8
    sta f:soundCommand
    jsl Sound_Command
    rep #$20
    .a16
    rts

; Sends SOUND_CMD_MUSIC_VOLUME with operand A (low byte).
Setup_SetMusicVolume:
    sep #$20
    .a8
    sta f:soundOperands
    lda #$80
    sta f:soundCommand
    jsl Sound_Command
    rep #$20
    .a16
    rts

; Handler of a shadow object (spawned by SetupObj_SpawnShadow): runs SetupShadow_States[state].
SetupShadow_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SetupShadow_States),x)

; States of the shadow object.
SetupShadow_States:
    .addr .loword(SetupShadow_Start)
    .addr .loword(SetupShadow_Follow)

; Shadow state 0: clears the sub-pixels and z, selfDraw = 1, sprite script SetupShadow_Anims[shadowSize],
; actionHandler = SetupShadow_StickToParent; falls through into SetupShadow_Follow (state 1).
SetupShadow_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::mapXSub,x
    stz a:SetupObject::mapYSub,x
    stz a:SetupObject::z,x
    .a16
    lda #$0001
    sta a:SetupObject::selfDraw,x
    lda a:SetupObject::shadowSize,x
    asl a
    tax
    lda f:SetupShadow_Anims,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    lda #.loword(SetupShadow_StickToParent)
    sta a:SetupObject::actionHandler,x

; Shadow state 1: follows the parent's shadowSize (params+0 = parent): 0 frees the shadow (carry set);
; a new value changes its sprite script. Carry clear otherwise.
SetupShadow_Follow:
    ldx z:<setupCurObject
    ldy a:SetupObject::params,x
    lda a:SetupObject::shadowSize,y
    beq @freeShadow
    cmp a:SetupObject::shadowSize,x
    beq @done
    sta a:SetupObject::shadowSize,x
    asl a
    tax
    lda f:SetupShadow_Anims,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
@done:
    clc
    rts
@freeShadow:
    sec
    rts

; Sprite script of the shadow for each shadowSize.
SetupShadow_Anims:
    .word $0000, $0003, $0004, $0005, $0006, $0000, $0006, $0005

; Action handler of the shadow: mapX = parent's mapX, mapY = parent's mapY + parent's groundOffset, i.e. the
; ground point under the parent whatever its z. In: X = shadow record, params+0 = parent record.
SetupShadow_StickToParent:
    lda a:SetupObject::params,x
    tay
    lda a:SetupObject::mapX,y
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    clc
    adc a:SetupObject::groundOffset,y
    sta a:SetupObject::mapY,x
    rts

; Handler of an explosion (spawned by SetupObj_SpawnAtRandomOffset, object_1): SetupExplosion_States[state].
SetupExplosion_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SetupExplosion_States),x)

; States of the explosion object.
SetupExplosion_States:
    .addr .loword(SetupExplosion_Start)
    .addr .loword(SetupExplosion_WaitEnd)

; Explosion state 0: screenY = $7FFF (sorted last), layerFlags = 1, sub-pixels and z cleared,
; slotState = 1, sprite script $15C; falls through into SetupExplosion_WaitEnd (state 1).
SetupExplosion_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$7FFF
    sta a:Actor::screenY,x
    lda #$0001
    sta a:Actor::layerFlags,x
    stz a:SetupObject::mapXSub,x
    stz a:SetupObject::mapYSub,x
    stz a:SetupObject::z,x
    lda #$0001
    sta a:Actor::slotState,x
    lda #$015C
    jsr SetupObj_SetAnimation

; Explosion state 1: frees itself (carry set) once the sprite script has ended (animDelay = 0).
SetupExplosion_WaitEnd:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    beq @animEnded
    clc
    rts
@animEnded:
    sec
    rts

; Handler of a child sprite (ObjAnim_SpawnChild*, object_1): SetupChild_States[state].
SetupChild_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SetupChild_States),x)

; States of the child sprite.
SetupChild_States:
    .addr .loword(SetupChild_Start)
    .addr .loword(SetupChild_FollowParent)

; Child state 0: slotState = 1, screenY = $07FF, starts sprite script animScript (set by the spawner);
; falls through into SetupChild_FollowParent (state 1).
SetupChild_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$0001
    sta a:Actor::slotState,x
    lda #$07FF
    sta a:Actor::screenY,x
    lda a:SetupObject::animScript,x
    jsr SetupObj_SetAnimation

; Child state 1: position = parent (params+0) mapX + params+2, mapY + params+4; frees itself when
; its sprite script has ended.
SetupChild_FollowParent:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    lda a:SetupObject::mapX,x
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda z:<setupScratch
    clc
    adc a:SetupObject::params+2,x
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    clc
    adc a:SetupObject::params+4,x
    sta a:SetupObject::mapY,x
    lda a:SetupObject::animDelay,x
    bne @keep
    sec
    rts
@keep:
    clc
    rts

; Nearest character: of slots 0-2 with slotState 1 and not STATUS_DEAD, the one with the smallest
; |dx| + |dy| to the current object (SetupObj_GetDistanceTo). Out: A = slot (0 if none),
; setupTemp = its distance ($7FFF if none), X = setupCurObject.
SetupObj_FindNearestCharacter:
    .i16
    ldy #$0000
    .a16
    lda #$7FFF
    sta z:<setupTemp
    stz z:<(setupTemp+2)
@nextCharacter:
    tya
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::slotState,x
    and #$00FF
    cmp #$0001
    bne @skipCharacter
    lda a:Actor::status,x
    bmi @skipCharacter
    jsr SetupObj_GetDistanceTo
    cmp z:<setupTemp
    bcs @skipCharacter
    sta z:<setupTemp
    sty z:<(setupTemp+2)
@skipCharacter:
    iny
    cpy #$0003
    bne @nextCharacter
    lda z:<(setupTemp+2)
    rts

; Farthest character (as SetupObj_FindNearestCharacter, largest distance). Out: A = slot (0 if none),
; setupTemp = distance, X = setupCurObject.
SetupObj_FindFarthestCharacter:
    .i16
    ldy #$0000
    stz z:<setupTemp
    stz z:<(setupTemp+2)
@nextCharacter:
    tya
    xba
    asl a
    clc
    .a16
    adc #$E000
    tax
    lda a:Actor::slotState,x
    and #$00FF
    cmp #$0001
    bne @skipCharacter
    lda a:Actor::status,x
    bmi @skipCharacter
    jsr SetupObj_GetDistanceTo
    cmp z:<setupTemp
    bcc @skipCharacter
    sta z:<setupTemp
    sty z:<(setupTemp+2)
@skipCharacter:
    iny
    cpy #$0003
    bne @nextCharacter
    lda z:<(setupTemp+2)
    rts

; First active, living character whose status has bit 1 or bit 4 set (part of STATUS_FLINCH, STATUS_UNCONSCIOUS).
; Out: A = slot, or $FFFF. No static caller.
SetupObj_FindStunnedCharacter:
    .i16
    ldy #$0000
@nextCharacter:
    tya
    xba
    asl a
    clc
    .a16
    adc #$E000
    tax
    lda a:Actor::slotState,x
    and #$00FF
    cmp #$0001
    bne @skipCharacter
    lda a:Actor::status,x
    bmi @skipCharacter
    lda a:Actor::status,x
    bit #$0012
    beq @skipCharacter
    tya
    rts
@skipCharacter:
    iny
    cpy #$0003
    bne @nextCharacter
    lda #$FFFF
    rts

; Adds an acceleration to xSpeed / ySpeed and clamps both to +-setupTemp.
; In: X = self, setupCallVector = long pointer to a table of (x, y) word pairs indexed by targetDir,
; setupTemp = maximum speed. Uses setupTemp+2 and setupScratch+0/+2.
SetupObj_AccelerateInDirection:
    lda z:<setupTemp
    .a16
    eor #$FFFF
    inc a
    sta z:<(setupTemp+2)
    lda a:BossObject::targetDir,x
    asl a
    asl a
    tay
    lda [<setupCallVector],y
    sta z:<setupScratch
    iny
    iny
    lda [<setupCallVector],y
    sta z:<(setupScratch+2)
    lda z:<setupScratch
    clc
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::xSpeed,x
    bmi @xNegative
    cmp z:<setupTemp
    bcc @clampY
    lda z:<setupTemp
    sta a:SetupObject::xSpeed,x
    bra @clampY
@xNegative:
    cmp z:<(setupTemp+2)
    bcs @clampY
    lda z:<(setupTemp+2)
    sta a:SetupObject::xSpeed,x
@clampY:
    lda z:<(setupScratch+2)
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::ySpeed,x
    bmi @yNegative
    cmp z:<setupTemp
    bcc @done
    lda z:<setupTemp
    sta a:SetupObject::ySpeed,x
    bra @done
@yNegative:
    cmp z:<(setupTemp+2)
    bcs @done
    lda z:<(setupTemp+2)
    sta a:SetupObject::ySpeed,x
@done:
    rts

; Aims the speed at the target character: xSpeed / ySpeed = unit vector (Math_UnitVector) from self's
; mapX / mapY to actor targetSlot's xPos / yPos, times A (Math_MultiplySigned32, integer part).
; In: A = speed, X = self (= setupCurObject). Out: X = self.
SetupObj_AimVelocityAtTarget:
    sta z:<setupWorkArea
    lda a:BossObject::targetSlot,x
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::xPos,x
    sta z:<(setupScratch+8)
    lda a:Actor::yPos,x
    sta z:<(setupScratch+12)
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sta z:<(setupScratch+4)
    jsr Math_UnitVector
    lda z:<(setupScratch+16)
    sta z:<mathOperandA
    lda z:<(setupScratch+18)
    sta z:<(mathOperandA+2)
    lda z:<setupWorkArea
    sta z:<(mathOperandB+2)
    stz z:<mathOperandB
    jsr Math_MultiplySigned32
    lda z:<(mathResult+4)
    sta z:<setupScratch
    lda z:<(setupScratch+20)
    sta z:<mathOperandA
    lda z:<(setupScratch+22)
    sta z:<(mathOperandA+2)
    lda z:<setupWorkArea
    sta z:<(mathOperandB+2)
    stz z:<mathOperandB
    jsr Math_MultiplySigned32
    lda z:<(mathResult+4)
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda z:<setupScratch
    sta a:SetupObject::xSpeed,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::ySpeed,x
    rts

; thinkDelay = (100 - agility) / 2 (Actor::agility of self). In: X = self.
ScriptedObj_SetThinkDelay:
    lda a:Actor::agility,x
    .a16
    and #$00FF
    sta z:<setupScratch
    lda #$0064
    sec
    sbc z:<setupScratch
    lsr a
    sta a:BossObject::thinkDelay,x
    rts

; Spawns the shadow of self: shadowSize = sizeIndex = A, allocates a SetupShadow_Update record (flags =
; self's flags & 7 | $2800) placed at self, params+0 = setupCurObject. In: A = shadow size, X = self
; (= setupCurObject). Out: X = shadow record, A = self. A failed allocation is not tested.
SetupObj_SpawnShadow:
    sta a:SetupObject::shadowSize,x
    sta a:SetupObject::sizeIndex,x
    sta z:<setupScratch
    lda a:SetupObject::mapX,x
    sta z:<(setupScratch+2)
    lda a:SetupObject::mapY,x
    sta z:<(setupScratch+4)
    lda a:SetupObject::flags,x
    .a16
    and #$0007
    ora #$2800
    tay
    .i16
    ldx #.loword(SetupShadow_Update)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:BossObject::actionList,x
    lda z:<setupScratch
    sta a:SetupObject::shadowSize,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+4)
    sta a:SetupObject::mapY,x
    lda z:<setupCurObject
    rts

; Spawns a projectile of kind A at self + (dx, dy) toward the character Y.
; In: A = kind, Y = target slot (low 2 bits), X = self, setupScratch+0 / +2 = dx, dy (dy is also raised
; by z / 2). Handler = word Projectile_HandlersByKind[kind], flags = self's flags & 3 | $AA20; Projectile::parent = self,
; target = target actor record, targetSlot = Y, kind = A, paletteId = word Projectile_PaletteIds[kind] (struct
; Projectile, object_4); loads the kind's graphics set (Setup_UnpackSetListToRam) and the palette into
; colour row 15. Out: carry set (from SetupObj_Allocate) if no record was free, else X = projectile.
SetupObj_SpawnProjectile:
    sta z:<(setupScratch+8)
    sty z:<(setupScratch+10)
    lda a:SetupObject::mapX,x
    clc
    adc z:<setupScratch
    sta z:<setupScratch
    lda a:SetupObject::z,x
    lsr a
    sta z:<(setupScratch+4)
    lda a:SetupObject::mapY,x
    clc
    adc z:<(setupScratch+2)
    sec
    sbc z:<(setupScratch+4)
    sta z:<(setupScratch+2)
    stx z:<(setupScratch+4)
    tya
    .a16
    and #$0003
    xba
    asl a
    clc
    adc #$E000
    sta z:<(setupScratch+6)
    lda a:SetupObject::flags,x
    and #$0003
    ora #$AA20
    tay
    lda z:<(setupScratch+8)
    asl a
    tax
    lda f:Projectile_HandlersByKind,x
    tax
    jsr SetupObj_Allocate
    bcs @done
    lda z:<(setupScratch+12)
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
    lda z:<(setupScratch+4)
    sta a:Projectile::parent,x
    lda z:<(setupScratch+6)
    sta a:Projectile::target,x
    lda z:<(setupScratch+10)
    sta a:Projectile::targetSlot,x
    lda z:<(setupScratch+8)
    sta a:Projectile::kind,x
    phx
    jsr Setup_UnpackSetListToRam
    lda z:<(setupScratch+8)
    asl a
    tax
    lda f:Projectile_PaletteIds,x
    plx
    sta a:Projectile::paletteId,x
    .i16
    ldx #$000F
    jsr Setup_CopyPaletteRow
@done:
    rts

; Spawns a scripted object from record A of ScriptedObj_Records (13 words in bank $C2; set-up opcode
; spawn_main_record): word 0 = allocation flags, handler ScriptedObj_Update; then drawFlags,
; initRoutine, idleRoutine, decideRoutine, hitRoutine, startList, hitList, actionTable, shadowSize,
; deathRoutine, centerYOffset (Actor::height = its negation), extraStates. Out: X = record.
; A failed allocation is not tested.
SetupObj_SpawnFromRecord:
    asl a
    tax
    .a16
    lda #$C200
    sta z:<(setupCallVector+1)
    lda f:ScriptedObj_Records,x
    sta z:<setupCallVector
    .i16
    ldy #$0000
    lda [<setupCallVector],y
    iny
    iny
    phy
    tay
    ldx #.loword(ScriptedObj_Update)
    jsr SetupObj_Allocate
    ply
    lda [<setupCallVector],y
    sta a:SetupObject::drawFlags,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:BossObject::initRoutine,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:BossObject::idleRoutine,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:BossObject::decideRoutine,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:BossObject::hitRoutine,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:BossObject::startList,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:BossObject::hitList,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:SetupObject::actionTable,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:SetupObject::shadowSize,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:SetupObject::deathRoutine,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:SetupObject::centerYOffset,x
    eor z:<setupAllOnes
    inc a
    sta a:Actor::height,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:BossObject::extraStates,x
    iny
    iny
    rts

; Carry set when the object X is dead (Actor::status bit 15).
SetupObj_TestDead:
    lda a:Actor::status,x
    bmi @isDead
    clc
    rts
@isDead:
    sec
    rts

; Carry clear while a hit display is due: stateTimer < 60 and (an HP change is pending or the damage
; number effect (effectState $40) runs); carry set otherwise. In: X = self. Also an action-script end
; test (op $04) of many bosses' hit-reaction actions (Mantis_Action03, Kilroy_Action22, ...).
SetupObj_TestHitDisplayDone:
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$003C
    bcs @done
    lda a:Actor::hpChangeKind,x
    and #$00FF
    bne @displayDue
    lda a:Actor::effectState,x
    and #$00FF
    cmp #$0040
    beq @displayDue
@done:
    sec
    rts
@displayDue:
    clc
    rts

; Handler of the scripted objects (records from SetupObj_SpawnFromRecord): states 0-3 run action lists
; (ScriptedObj_States); states 4 and up jump through extraStates[state - 4] (bank $C2, via
; setupCallVector) when extraStates is set, else to the death states. In: X = self.
; Format: docs/formats/action-scripts.md.
ScriptedObj_Update:
    lda a:SetupObject::state,x
    .a16
    cmp #$0004
    bcc @ownStates
    lda a:BossObject::extraStates,x
    beq @ownStates
    sta z:<setupCallVector
    lda #$00C2
    sta z:<setupCallVectorBank
    lda a:SetupObject::state,x
    sec
    sbc #$0004
    asl a
    tay
    lda [<setupCallVector],y
    sta z:<setupCallVector
    jmp (setupCallVector)
@ownStates:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ScriptedObj_States),x)

; States of a scripted object: 0 start, 1 choose a list, 2 next action, 3 perform it, 4-6 death
; (SetupObj_CheckDefeated, SetupObj_DeathExplosions, SetupObj_DeathFadeWithCall).
ScriptedObj_States:
    .addr .loword(ScriptedObj_Start)
    .addr .loword(ScriptedObj_ChooseList)
    .addr .loword(ScriptedObj_RunNextAction)
    .addr .loword(ScriptedObj_PerformAction)
    .addr .loword(SetupObj_CheckDefeated)
    .addr .loword(SetupObj_DeathExplosions)
    .addr .loword(SetupObj_DeathFadeWithCall)

; State 0: thinkDelay, frameCounter = 0, currentAction = $FF, shadow (shadowSize), initRoutine;
; actionList = startList, castPending / actionDuration / actionStepRoutine / actionEndTest cleared,
; listKind = ACTION_LIST_IDLE, state 2; tail-jumps to ScriptedObj_RunNextAction.
ScriptedObj_Start:
    ldx z:<setupCurObject
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::frameCounter,x
    .a16
    lda #$00FF
    sta a:BossObject::currentAction,x
    lda a:SetupObject::shadowSize,x
    beq @noShadow
    jsr SetupObj_SpawnShadow
@noShadow:
    jsr ScriptedObj_CallInitRoutine
    ldx z:<setupCurObject
    lda a:BossObject::startList,x
    sta a:BossObject::actionList,x
    stz a:BossObject::actionListPos,x
    lda #$0002
    sta a:SetupObject::state,x
    stz a:BossObject::castPending,x
    stz a:BossObject::actionDuration,x
    stz a:BossObject::actionStepRoutine,x
    stz a:BossObject::actionEndTest,x
    lda #ACTION_LIST_IDLE
    sta a:BossObject::listKind,x
    jmp ScriptedObj_RunNextAction

; State 1: actionList = ScriptedObj_PickList, position 0, state 2; falls into ScriptedObj_RunNextAction.
ScriptedObj_ChooseList:
    ldx z:<setupCurObject
    jsr ScriptedObj_PickList
    ldx z:<setupCurObject
    sta a:BossObject::actionList,x
    stz a:BossObject::actionListPos,x
    inc a:SetupObject::state,x

; State 2: reads the next action number of actionList (bank $C2). $FF: back to state 1 (new list).
; Else ScriptedObj_RunAction, stateTimer = 0, state 3; runs on into ScriptedObj_PerformAction.
ScriptedObj_RunNextAction:
    ldx z:<setupCurObject
    .a16
    lda #$C200
    sta z:<(setupScriptPtr+1)
    lda a:BossObject::actionList,x
    sta z:<setupScriptPtr
    ldy a:BossObject::actionListPos,x
    lda [<setupScriptPtr],y
    and #$00FF
    cmp #ACTION_LIST_END
    beq @listEnded
    iny
    sty z:<actionListNext
    jsr ScriptedObj_RunAction
    lda z:<actionListNext
    sta a:BossObject::actionListPos,x
    stz a:SetupObject::stateTimer,x
    inc a:SetupObject::state,x
    jmp ScriptedObj_PerformAction
@listEnded:
    dec a:SetupObject::state,x
    jmp ScriptedObj_ChooseList

; State 3: calls actionStepRoutine (if set), then ScriptedObj_TestActionDone; when the action is done,
; requests the spell cast if castPending was set and goes back to state 2. Carry clear (keep the record).
ScriptedObj_PerformAction:
    ldx z:<setupCurObject
    lda a:BossObject::actionStepRoutine,x
    beq @testDone
    jsr ScriptedObj_CallRoutine
@testDone:
    ldx z:<setupCurObject
    jsr ScriptedObj_TestActionDone
    bcc @done
    ldx z:<setupCurObject
    lda a:BossObject::castPending,x
    beq @noCast
    jsr ScriptedObj_RequestCast
    ldx z:<setupCurObject
    stz a:BossObject::castPending,x
@noCast:
    dec a:SetupObject::state,x
@done:
    clc
    rts

; setupPendingCaster = self (setupCurObject): Setup_UpdateObjects then casts self's prepared spell.
ScriptedObj_RequestCast:
    lda z:<setupCurObject
    sta a:setupPendingCaster
    rts

; Calls initRoutine through setupCallVector if it is set (the routine returns with RTS).
ScriptedObj_CallInitRoutine:
    ldx z:<setupCurObject
    lda a:BossObject::initRoutine,x
    beq @done
    sta z:<setupCallVector
    jmp (setupCallVector)
@done:
    rts

; Chooses the next action list. In: X = self. listKind HIT and dead: state 4, drops its return address and
; jumps to SetupObj_CheckDefeated (which then returns to ScriptedObj_ChooseList's caller). After an attack
; list (listKind 0): restarts thinkDelay and frameCounter. When frameCounter has reached thinkDelay:
; decideRoutine; carry clear = A is its list (listKind ATTACK). Otherwise listKind IDLE and tail-jump to
; idleRoutine, which returns the list. Out: A = list address (0 when idleRoutine is 0).
ScriptedObj_PickList:
    lda a:BossObject::listKind,x
    .a16
    cmp #ACTION_LIST_HIT
    bne @notDying
    jsr SetupObj_TestDead
    bcc @notDying
    lda #$0004
    sta a:SetupObject::state,x
    pla
    jmp SetupObj_CheckDefeated
@notDying:
    ldx z:<setupCurObject
    lda a:BossObject::listKind,x
    bne @checkThinkDelay
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::frameCounter,x
@checkThinkDelay:
    lda a:SetupObject::frameCounter,x
    cmp a:BossObject::thinkDelay,x
    bcc @idleList
    stz a:BossObject::listKind,x
    jsr ScriptedObj_CallDecideRoutine
    bcc @haveList
    ldx z:<setupCurObject
@idleList:
    lda #ACTION_LIST_IDLE
    sta a:BossObject::listKind,x
    jmp @callIdleRoutine
@haveList:
    rts
@callIdleRoutine:
    lda a:BossObject::idleRoutine,x
    beq @noIdleRoutine
    sta z:<setupCallVector
    jmp (setupCallVector)
@noIdleRoutine:
    rts

; Calls decideRoutine through setupCallVector; returns at once (carry unchanged) if it is 0.
ScriptedObj_CallDecideRoutine:
    lda a:BossObject::decideRoutine,x
    beq @done
    sta z:<setupCallVector
    jmp (setupCallVector)
@done:
    rts

; Calls hitRoutine through setupCallVector; returns at once if it is 0. Unreferenced.
ScriptedObj_CallHitRoutine:
    lda a:BossObject::hitRoutine,x
    beq @done
    sta z:<setupCallVector
    jmp (setupCallVector)
@done:
    rts

; Carry set when the running action is over. In: X = self. actionEndTest (if set) is called first: carry
; set ends the action; with carry clear the other checks still run, except the two time-outs below. A
; hit (SetupObj_TakeHitReaction) during an idle list, or a fatal one during an attack list, starts the
; hit list (hitRoutine's list or hitList, listKind HIT, thinkDelay = 0; carry set); death during a hit
; list sets state 4 (carry clear). actionDuration frames (stateTimer) end the action. Without an end
; test: an idle or hit list's action ends once frameCounter >= thinkDelay (unless actionFlags bit 0),
; otherwise, with no actionDuration, when the sprite script ends (animDelay = 0).
ScriptedObj_TestActionDone:
    lda a:BossObject::actionEndTest,x
    beq @noEndTest
    jsr ScriptedObj_CallRoutine
    bcc @noEndTest
    rts
@noEndTest:
    lda a:BossObject::listKind,x
    .a16
    cmp #ACTION_LIST_HIT
    beq @dying
    jsr SetupObj_TakeHitReaction
    bcc @notHit
    lda a:BossObject::listKind,x
    bne @startHitReaction
    jsr SetupObj_TestDead
    bcc @notHit
@startHitReaction:
    lda #ACTION_LIST_HIT
    sta a:BossObject::listKind,x
    stz a:BossObject::thinkDelay,x
    lda a:BossObject::hitRoutine,x
    beq @useHitList
    jsr ScriptedObj_CallRoutine
    ldx z:<setupCurObject
    bra @setList
@useHitList:
    lda a:BossObject::hitList,x
@setList:
    sta a:BossObject::actionList,x
    stz a:BossObject::actionListPos,x
    sec
    rts
@dying:
    jsr SetupObj_TestDead
    bcc @notHit
    lda #$0004
    sta a:SetupObject::state,x
    clc
    rts
@notHit:
    lda a:BossObject::actionDuration,x
    beq @durationNotReached
    lda a:SetupObject::stateTimer,x
    cmp a:BossObject::actionDuration,x
    bcc @durationNotReached
    rts
@durationNotReached:
    lda a:BossObject::actionEndTest,x
    bne @notDone
    lda a:BossObject::listKind,x
    beq @waitAnimation
    lda a:BossObject::actionFlags,x
    bit #$0001
    bne @waitAnimation
    lda a:SetupObject::frameCounter,x
    cmp a:BossObject::thinkDelay,x
    bcc @waitAnimation
    rts
@waitAnimation:
    lda a:BossObject::actionDuration,x
    bne @notDone
    lda a:SetupObject::animDelay,x
    bne @notDone
    sec
    rts
@notDone:
    clc
    rts

; Calls the routine at address A in bank $C2 (stores it in setupScriptPtr and jumps through it); it returns with RTS.
ScriptedObj_CallRoutine:
    sta z:<setupScriptPtr
    jmp (setupScriptPtr)

; Action end test (op $04 of the action script Minotaur_ActionTail1C): carry = SetupObj_TakeEntityOffsetHigh.
SetupObj_TestEntityOffsetHigh:
    jsr SetupObj_TakeEntityOffsetHigh
    rts

; Moves self by xSpeed / ySpeed (whole pixels): each axis is undone and nudged
; (SetupObj_NudgeVertical / Horizontal) when map or character collision blocks it. In: X = self.
; Also an action move routine (op $02) of many bosses' actions.
SetupObj_MoveWithCollision:
    lda a:SetupObject::mapX,x
    clc
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @undoX
    jsr SetupObj_TestCharacterCollision
    bcc @moveY
@undoX:
    lda a:SetupObject::mapX,x
    sec
    sbc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_NudgeVertical
@moveY:
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @undoY
    jsr SetupObj_TestCharacterCollision
    bcc @done
@undoY:
    lda a:SetupObject::mapY,x
    sec
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_NudgeHorizontal
@done:
    rts

; As SetupObj_MoveWithCollision with sub-pixel speeds (xSpeedSub / ySpeedSub added to mapXSub / mapYSub).
SetupObj_MoveSubpixelWithCollision:
    lda a:SetupObject::mapXSub,x
    clc
    adc a:SetupObject::xSpeedSub,x
    sta a:SetupObject::mapXSub,x
    lda a:SetupObject::mapX,x
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @undoX
    jsr SetupObj_TestCharacterCollision
    bcc @moveY
@undoX:
    lda a:SetupObject::mapXSub,x
    sec
    sbc a:SetupObject::xSpeedSub,x
    sta a:SetupObject::mapXSub,x
    lda a:SetupObject::mapX,x
    sbc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_NudgeVertical
@moveY:
    lda a:SetupObject::mapYSub,x
    clc
    adc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @undoY
    jsr SetupObj_TestCharacterCollision
    bcc @done
@undoY:
    lda a:SetupObject::mapYSub,x
    sec
    sbc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_NudgeHorizontal
@done:
    rts

; Action end test (op $04): carry set (and z, zSub, actionHandler cleared) once z is 0 or below: the object
; has landed. In: X = self.
SetupObj_TestLanded:
    lda a:SetupObject::z,x
    beq @landed
    bpl @inAir
@landed:
    stz a:SetupObject::zSub,x
    stz a:SetupObject::z,x
    stz a:SetupObject::actionHandler,x
    sec
    rts
@inAir:
    clc
    rts

; The action-script interpreter: starts action A of self. Same as currentAction: nothing. Otherwise
; currentAction = A, script = actionTable[A] (bank $C2, pointer in setupScriptPtr), clears actionHandler,
; the six speeds, actionDuration, actionStepRoutine, actionEndTest and actionFlags, then runs the whole
; script at once: opcode bytes through ActionOp_Handlers, $FF ends. In: A = action, X = self. Y = script offset.
ScriptedObj_RunAction:
    cmp a:BossObject::currentAction,x
    beq @done
    sta a:BossObject::currentAction,x
    asl a
    tay
    .a16
    lda #$C200
    sta z:<(setupScriptPtr+1)
    lda a:SetupObject::actionTable,x
    sta z:<setupScriptPtr
    lda [<setupScriptPtr],y
    sta z:<setupScriptPtr
    stz a:SetupObject::actionHandler,x
    stz a:SetupObject::xSpeedSub,x
    stz a:SetupObject::xSpeed,x
    stz a:SetupObject::ySpeedSub,x
    stz a:SetupObject::ySpeed,x
    stz a:SetupObject::zSpeedSub,x
    stz a:SetupObject::zSpeed,x
    stz a:BossObject::actionDuration,x
    stz a:BossObject::actionStepRoutine,x
    stz a:BossObject::actionEndTest,x
    stz a:BossObject::actionFlags,x
    .i16
    ldy #$0000
@nextOpcode:
    lda [<setupScriptPtr],y
    and #$00FF
    cmp #ACTION_LIST_END
    beq @done
    iny
    jsr ScriptedObj_DispatchOp
    bra @nextOpcode
@done:
    rts

; Jumps to the handler of opcode A (ActionOp_Handlers). Handlers get Y = offset of the first operand and
; return Y past their operands (operands are words read with lda [setupScriptPtr],y unless stated). X is
; clobbered; the handlers reload it from setupCurObject.
ScriptedObj_DispatchOp:
    asl a
    tax
    jmp (.loword(ActionOp_Handlers),x)

; Opcode handlers of the action-script interpreter, opcodes $00-$15.
ActionOp_Handlers:
    .addr .loword(ActionOp_SetAnimation)
    .addr .loword(ActionOp_SetSpeeds)
    .addr .loword(ActionOp_SetMoveRoutine)
    .addr .loword(ActionOp_SetStepRoutine)
    .addr .loword(ActionOp_SetEndTest)
    .addr .loword(ActionOp_SetDuration)
    .addr .loword(ActionOp_SetHFlip)
    .addr .loword(ActionOp_SetVFlip)
    .addr .loword(ActionOp_ToggleHFlip)
    .addr .loword(ActionOp_ToggleVFlip)
    .addr .loword(ActionOp_ClearHFlip)
    .addr .loword(ActionOp_ClearVFlip)
    .addr .loword(ActionOp_SetAttackRecord)
    .addr .loword(ActionOp_SetShadow)
    .addr .loword(ActionOp_CastSpell)
    .addr .loword(ActionOp_SpawnProjectile)
    .addr .loword(ActionOp_Call)
    .addr .loword(ActionOp_PokeField)
    .addr .loword(ActionOp_AnimCommand)
    .addr .loword(ActionOp_LoadAttack)
    .addr .loword(ActionOp_PlaySfx)
    .addr .loword(ActionOp_Goto)
