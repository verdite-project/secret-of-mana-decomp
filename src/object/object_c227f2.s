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
.export SetupObj_MoveWithCollision, SetupObj_MoveSubpixelWithCollision, SetupObj_TestLanded

; Palette task state 0 (SetupObj_PaletteTaskStates): prepares a fade of a whole palette row.
; rowAddress = 7E:0600 + 32 * row (low byte of target); splits the row's current colours into
; record + $100 and the colours of paletteId (D0:BB24, bank $C2, copied to $0295) into record + $160
; (PaletteFade_SplitColors). Out: state = 1, carry clear.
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
    lda f:SetupGfx_Sets+100,x
    sta z:<setupWorkPtr
    ldx z:<setupZero
    txy
@loc_C22832:
    lda [<setupWorkPtr],y
    sta z:<setupScratch,x
    iny
    iny
    inx
    inx
    .i16
    cpx #$0020
    bcc @loc_C22832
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

; Palette task state 0 with option bit 15 (...StatesAlt): the same for one colour (index in bits 8-11 of
; target, row in bits 0-3): splits it into record + $30, the target colour (one word copied by MVN to
; $0295) into record + $36. Out: state + 1, carry clear.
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
    adc f:SetupGfx_Sets+100,x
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

; Splits BGR555 colours into three 8.8 words each (red, green, blue: component << 8).
; In: $0276 = source colours, $0279 = destination (advanced), $0266 = byte count. Runs with 8-bit index.
PaletteFade_SplitColors:
    sep #$10
    .i8
    ldy z:<setupZero
@loc_C228CA:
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
    bne @loc_C228CA
    rep #$10
    .i16
    rts

; Palette task state 1: per-step deltas of colours 0-3 (PaletteFade_ComputeSteps over 24 bytes). State + 1.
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

; Palette task state 2: per-step deltas of colours 4-7. State + 1.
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

; Palette task state 3: per-step deltas of colours 8-11. State + 1.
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

; Palette task state 4: per-step deltas of colours 12-15. State + 1.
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

; Palette task state 1 (one colour): per-step deltas of its three components; state = 2.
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

; Palette task states 2-4 of the one-colour fade: nothing to do, state + 1.
PaletteFade_NextState:
    ldx z:<setupCurObject
    inc a:PaletteTask::state,x
    clc
    rts

; Replaces each target component with (target - current) / stepsLeft (Math_DivideSigned16).
; In: $0276 = current components, $0279 = target components (overwritten), $0266 = byte count.
PaletteFade_ComputeSteps:
    lda a:PaletteTask::stepsLeft,x
    sta z:<(setupWorkArea+44)
    sep #$10
    .i8
    ldy z:<setupZero
@loc_C229A2:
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
    bne @loc_C229A2
    rep #$10
    .i16
    rts

; Palette task state 5: adds the deltas to the 16 current colours and writes them back joined
; (PaletteFade_JoinColors) to rowAddress; when stepsLeft counts down to 0, state + 1.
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
    bne @loc_C229E8
    inc a:PaletteTask::state,x
@loc_C229E8:
    clc
    rts

; Palette task state 5 (one colour): the same for one colour.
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
    bne @loc_C22A15
    inc a:PaletteTask::state,x
@loc_C22A15:
    clc
    rts

; Adds the words at $0279 to the words at $0276, $0266 bytes.
PaletteFade_AddSteps:
    ldy z:<setupZero
@loc_C22A19:
    clc
    lda (<setupWorkPtr),y
    adc (<setupSrcPtr),y
    sta (<setupWorkPtr),y
    iny
    iny
    cpy z:<(setupWorkArea+42)
    bne @loc_C22A19
    rts

; Joins 8.8 red, green, blue words at $0276 into BGR555 colours stored at ($0279) (advanced); $0266 bytes.
PaletteFade_JoinColors:
    ldy z:<setupZero
@loc_C22A29:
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
    bne @loc_C22A29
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

; Sine of a 1024-step angle. In: A = angle (bits 0-9 used). Out: A = sin in 8.8, -$100..$100.
Math_Sin:
    .a16
    and #$03FF
    jsr Math_SinWithSign
    rts

; Sine for an angle 0-$3FF: the second half (>= $200) is the negated first half.
Math_SinWithSign:
    .a16
    cmp #$0200
    bcs @loc_C22A70
    jsr Math_SinHalfTurn
    rts
@loc_C22A70:
    and #$01FF
    jsr Math_SinHalfTurn
    eor #$FFFF
    inc a
    rts

; Sine for an angle 0-$1FF: angles from $FF up are mirrored ($200 - A) onto the first quarter.
; Uses $0266 as scratch (absolute operand).
Math_SinHalfTurn:
    .a16
    cmp #$00FF
    bcs @loc_C22A84
    jsr Math_SinQuarterTurn
    rts
@loc_C22A84:
    sta a:setupWorkArea+42
    lda #$0200
    sec
    sbc a:setupWorkArea+42
    jsr Math_SinQuarterTurn
    rts

; Quarter-wave sine table lookup: A = angle 0-$FF; below $F6 the byte at D9:7DE0 + A (the sine table the
; ring-menu code also uses), else $100 (1.0). Out: A 16-bit.
Math_SinQuarterTurn:
    tax
    .a16
    cmp #$00F6
    bcs @loc_C22AA2
    lda f:Math_SineQuarterBytes,x
    rep #$20
    and #$00FF
    rts
@loc_C22AA2:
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
; 8 x 8 products of the CPU multiplier (DB = $00 meanwhile). Returns with M = 16 bits.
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

; Unsigned 32 x 32 multiply by shift and add: mathResult (64 bits) = mathOperandA * mathOperandB.
; Saves P; 8-bit index for the loop counter.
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
    bcc @loc_C22B63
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
@loc_C22B63:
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
    bpl @loc_C22B7A
    sec
    lda z:<setupZero
    sbc z:<mathOperandA
    sta z:<mathOperandA
@loc_C22B7A:
    lda z:<mathOperandB
    bpl @loc_C22B85
    sec
    lda z:<setupZero
    sbc z:<mathOperandB
    sta z:<mathOperandB
@loc_C22B85:
    jsr Math_Multiply8
    pla
    bpl @loc_C22B93
    lda z:<mathResult
    eor #$FF
    sbc f:$7FFFFF & (data_D682C0+602),x
@loc_C22B93:
    rts

; Signed 16 x 16 multiply: |A| * |B| with Math_Multiply16, mathResult (32 bits) negated when the signs differ.
Math_MultiplySigned16:
    lda z:<mathOperandA
    eor z:<mathOperandB
    pha
    lda z:<mathOperandA
    bpl @loc_C22BA4
    sec
    lda z:<setupZero
    sbc z:<mathOperandA
    sta z:<mathOperandA
@loc_C22BA4:
    lda z:<mathOperandB
    bpl @loc_C22BAF
    sec
    lda z:<setupZero
    sbc z:<mathOperandB
    sta z:<mathOperandB
@loc_C22BAF:
    jsr Math_Multiply16
    pla
    bpl @loc_C22BC2
    sec
    lda z:<setupZero
    sbc z:<mathResult
    sta z:<mathResult
    lda z:<setupZero
    sbc z:<(mathResult+2)
    sta z:<(mathResult+2)
@loc_C22BC2:
    rts

; Signed 32 x 32 multiply: |A| * |B| with Math_Multiply32, mathResult (64 bits) negated when the signs differ.
Math_MultiplySigned32:
    lda z:<(mathOperandA+2)
    eor z:<(mathOperandB+2)
    pha
    lda z:<(mathOperandA+2)
    bpl @loc_C22BD9
    sec
    lda z:<setupZero
    sbc z:<mathOperandA
    sta z:<mathOperandA
    lda z:<setupZero
    sbc z:<(mathOperandA+2)
    sta z:<(mathOperandA+2)
@loc_C22BD9:
    lda z:<(mathOperandB+2)
    bpl @loc_C22BEA
    sec
    lda z:<setupZero
    sbc z:<mathOperandB
    sta z:<mathOperandB
    lda z:<setupZero
    sbc z:<(mathOperandB+2)
    sta z:<(mathOperandB+2)
@loc_C22BEA:
    jsr Math_Multiply32
    pla
    bpl @loc_C22C09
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
@loc_C22C09:
    rts

; Signed 8 x 8 multiply on the PPU (M7A = sign-extended mathOperandA byte, M7B = mathOperandB byte):
; mathResult = MPYL/MPYM. Unreferenced. Enter with M = 8.
Math_MultiplySigned8Ppu:
    lda z:<mathOperandA
    php
    sta f:M7A
    lda z:<setupZero
    plp
    bpl @loc_C22C18
    .a8
    lda #$FF
@loc_C22C18:
    sta f:M7A
    lda z:<mathOperandB
    sta f:M7B
    lda f:MPYL
    sta z:<mathResult
    lda f:MPYM
    sta z:<(mathResult+1)
    rts

; Signed 16 x 16 multiply on the PPU: two 16 x 8 products (M7A/M7B), mathResult = 32-bit product.
; Unreferenced. Returns with M = 16.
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
    bpl @loc_C22C5D
    lda #$FF
    sta z:<(mathResult+3)
@loc_C22C5D:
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
    bcc @loc_C22CD9
    sbc z:<mathOperandB
    inc z:<mathResult
@loc_C22CD9:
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
    bcc @loc_C22D23
    sec
    lda z:<mathRemainder
    sbc z:<mathOperandB
    sta z:<mathRemainder
    lda z:<(mathRemainder+2)
    sbc z:<(mathOperandB+2)
    sta z:<(mathRemainder+2)
    inc z:<mathResult
    bne @loc_C22D23
    inc z:<(mathResult+2)
@loc_C22D23:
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
    bpl @loc_C22D3F
    sec
    lda z:<setupZero
    sbc z:<mathOperandA
    sta z:<mathOperandA
@loc_C22D3F:
    lda z:<mathOperandB
    bpl @loc_C22D4A
    sec
    lda z:<setupZero
    sbc z:<mathOperandB
    sta z:<mathOperandB
@loc_C22D4A:
    jsr Math_Divide8
    bne @loc_C22D64
    pla
    bpl @loc_C22D59
    sec
    lda z:<setupZero
    sbc z:<mathResult
    sta z:<mathResult
@loc_C22D59:
    pla
    bpl @loc_C22D63
    sec
    lda z:<setupZero
    sbc z:<mathRemainder
    sta z:<mathRemainder
@loc_C22D63:
    rts
@loc_C22D64:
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
    bpl @loc_C22D7A
    sec
    lda z:<setupZero
    sbc z:<mathOperandA
    sta z:<mathOperandA
@loc_C22D7A:
    lda z:<mathOperandB
    bpl @loc_C22D85
    sec
    lda z:<setupZero
    sbc z:<mathOperandB
    sta z:<mathOperandB
@loc_C22D85:
    jsr Math_Divide16
    bne @loc_C22D9F
    pla
    bpl @loc_C22D94
    sec
    lda z:<setupZero
    sbc z:<mathResult
    sta z:<mathResult
@loc_C22D94:
    pla
    bpl @loc_C22D9E
    sec
    lda z:<setupZero
    sbc z:<mathRemainder
    sta z:<mathRemainder
@loc_C22D9E:
    rts
@loc_C22D9F:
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
    bpl @loc_C22DBC
    sec
    lda z:<setupZero
    sbc z:<mathOperandA
    sta z:<mathOperandA
    lda z:<setupZero
    sbc z:<(mathOperandA+2)
    sta z:<(mathOperandA+2)
@loc_C22DBC:
    lda z:<(mathOperandB+2)
    bpl @loc_C22DCD
    sec
    lda z:<setupZero
    sbc z:<mathOperandB
    sta z:<mathOperandB
    lda z:<setupZero
    sbc z:<(mathOperandB+2)
    sta z:<(mathOperandB+2)
@loc_C22DCD:
    jsr Math_Divide32
    bne @loc_C22DF3
    pla
    bpl @loc_C22DE2
    sec
    lda z:<setupZero
    sbc z:<mathResult
    sta z:<mathResult
    lda z:<setupZero
    sbc z:<(mathResult+2)
    sta z:<(mathResult+2)
@loc_C22DE2:
    pla
    bpl @loc_C22DF2
    sec
    lda z:<setupZero
    sbc z:<mathRemainder
    sta z:<mathRemainder
    lda z:<setupZero
    sbc z:<(mathRemainder+2)
    sta z:<(mathRemainder+2)
@loc_C22DF2:
    rts
@loc_C22DF3:
    pla
    pla
    .a16
    lda #$FFFF
    rts

; Integer square root: mathOperandB (word) = floor(sqrt(mathOperandA, 32 bits)), two bits per step;
; $024A holds the remainder. mathOperandA is consumed. Returns with 16-bit index.
Math_SquareRoot32:
    sep #$10
    .i8
    stz z:<mathOperandB
    stz z:<(setupWorkArea+14)
    ldx #$10
@loc_C22E01:
    lda z:<(mathOperandA+2)
    .a16
    cmp #$4000
    lda z:<(setupWorkArea+14)
    sbc z:<mathOperandB
    bcc @loc_C22E16
    sta z:<(setupWorkArea+14)
    lda z:<(mathOperandA+2)
    sbc #$4000
    sta z:<(mathOperandA+2)
    sec
@loc_C22E16:
    rol z:<mathOperandB
    asl z:<mathOperandA
    rol z:<(mathOperandA+2)
    rol z:<(setupWorkArea+14)
    asl z:<mathOperandA
    rol z:<(mathOperandA+2)
    rol z:<(setupWorkArea+14)
    dex
    bne @loc_C22E01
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
    bcs @loc_C22E43
    .a16
    lda #$0001
    sec
    sbc z:<mathSector
    sta z:<mathSector
@loc_C22E43:
    lda z:<mathQuadrant
    clc
    adc z:<mathSector
    cmp #$0004
    bne @loc_C22E4F
    lda z:<setupZero
@loc_C22E4F:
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
    bcs @loc_C22E69
    .a16
    lda #$0002
    sec
    sbc z:<mathSector
    sta z:<mathSector
@loc_C22E69:
    lda z:<mathQuadrant
    asl a
    clc
    adc z:<mathSector
    cmp #$0008
    bne @loc_C22E76
    lda z:<setupZero
@loc_C22E76:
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
    bcc @loc_C22E90
    .a16
    lda #$003F
    sec
    sbc z:<mathSector
    sta z:<mathSector
@loc_C22E90:
    lda z:<mathQuadrant
    xba
    lsr a
    lsr a
    clc
    adc z:<mathSector
    cmp #$0100
    bcc @loc_C22E9F
    lda z:<setupZero
@loc_C22E9F:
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
    bpl @loc_C22EB9
    inc z:<mathQuadrant
    inc z:<mathQuadrant
@loc_C22EB9:
    lda z:<mathOperandA
    bpl @loc_C22EBF
    inc z:<mathQuadrant
@loc_C22EBF:
    lda z:<mathQuadrant
    .a16
    cmp #$0002
    bcc @loc_C22ECB
    eor #$0001
    sta z:<mathQuadrant
@loc_C22ECB:
    rts

; mathOperandA = |mathOperandA|, mathOperandB = |mathOperandB|.
Math_AbsDelta:
    lda z:<mathOperandA
    bpl @loc_C22ED7
    sec
    lda z:<setupZero
    sbc z:<mathOperandA
    sta z:<mathOperandA
@loc_C22ED7:
    lda z:<mathOperandB
    bpl @loc_C22EE2
    sec
    lda z:<setupZero
    sbc z:<mathOperandB
    sta z:<mathOperandB
@loc_C22EE2:
    rts

; mathSector = 0 when |dy| >= |dx|, else 1.
Math_SplitQuadrant2:
    sec
    lda z:<mathOperandB
    sbc z:<mathOperandA
    bcc @loc_C22EEE
    stz z:<mathSector
    bra @loc_C22EF3
@loc_C22EEE:
    .a16
    lda #$0001
    sta z:<mathSector
@loc_C22EF3:
    rts

; mathSector = 0 when |dy| / 2 >= |dx|, 2 when |dx| / 2 >= |dy|, else 1 (the diagonal).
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
    bcc @loc_C22F0A
    stz z:<mathSector
    bra @loc_C22F19
@loc_C22F0A:
    lda z:<mathOperandA
    sta z:<mathResult
    lsr z:<mathResult
    sec
    lda z:<mathResult
    sbc z:<mathOperandB
    bcs @loc_C22F19
    dec z:<mathSector
@loc_C22F19:
    rts

; mathSector = an angle 0-$3F inside the quadrant: $1F minus or plus min(larger / smaller, 31) (Math_Divide16).
Math_SplitQuadrant64:
    .a16
    lda #$001F
    sta z:<mathSector
    lda z:<mathOperandA
    cmp z:<mathOperandB
    bcc @loc_C22F3C
    jsr Math_Divide16
    lda z:<mathResult
    cmp #$0020
    bcc @loc_C22F32
    lda #$001F
@loc_C22F32:
    sta z:<mathResult
    lda z:<mathSector
    sec
    sbc z:<mathResult
    sta z:<mathSector
    rts
@loc_C22F3C:
    lda z:<mathOperandA
    beq @loc_C22F54
    sta z:<mathResult
    lda z:<mathOperandB
    sta z:<mathOperandA
    lda z:<mathResult
    sta z:<mathOperandB
    jsr Math_Divide16
    lda z:<mathResult
    cmp #$0020
    bcc @loc_C22F57
@loc_C22F54:
    lda #$001F
@loc_C22F57:
    sta z:<mathResult
    lda z:<mathSector
    clc
    adc z:<mathResult
    sta z:<mathSector
    rts

; Unit vector from ($0295, $0299) to ($029D, $02A1): $02A5/$02A7 = dx / distance and $02A9/$02AB = dy /
; distance as 16.16 fixed point, $02AD = distance (Math_Distance); a vertical vector (dx = 0) gives
; 0 and +-1 directly. $029D / $02A1 are overwritten with dx, dy.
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
    bpl @loc_C22F82
    sec
    lda z:<setupZero
    sbc z:<(setupScratch+24)
    sta z:<(setupScratch+24)
@loc_C22F82:
    stz z:<(setupScratch+16)
    stz z:<(setupScratch+18)
    lda z:<(setupScratch+12)
    bmi @loc_C22F92
    .a16
    lda #$0001
    sta z:<(setupScratch+22)
    stz z:<(setupScratch+20)
    rts
@loc_C22F92:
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

; $02AD = sqrt(dx^2 + dy^2) for dx = $029D, dy = $02A1 (Math_MultiplySigned16, Math_SquareRoot32).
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
; In: A = range (low byte). Out: A = result, 16-bit A and index. Works with DB = $00 or $7E.
SetupRng_Range:
    sep #$30
    .a8
    .i8
    pha
    jsr SetupRng_NextByte
    sta z:<mathOperandA
    pla
    beq @loc_C23024
    inc a
    sta z:<mathOperandB
    jsr Math_Multiply8
    lda z:<(mathResult+1)
    rep #$30
    .a16
    .i16
    and #$00FF
    rts
@loc_C23024:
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
    bne @loc_C23055
    stz a:setupRngIndexA,x
@loc_C23055:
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
@loc_C2305E:
    lda f:SetupRng_SeedTable,x
    sta a:setupRngTable,x
    inx
    cpx #$37
    bne @loc_C2305E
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
    bcc @loc_C23085
    sec
    sbc #$37
@loc_C23085:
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

; Plays a sound effect: soundCommand = SOUND_CMD_PLAY_SFX, operands = A (low byte), X (word: the
; callers pass $000F, or 0); Sound_Command.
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
; actionHandler = SetupShadow_StickToParent; runs on into state 1.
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
    beq @loc_C23170
    cmp a:SetupObject::shadowSize,x
    beq @loc_C2316E
    sta a:SetupObject::shadowSize,x
    asl a
    tax
    lda f:SetupShadow_Anims,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
@loc_C2316E:
    clc
    rts
@loc_C23170:
    sec
    rts

; Sprite script of the shadow for each shadowSize.
SetupShadow_Anims:
    .word $0000, $0003, $0004, $0005, $0006, $0000, $0006, $0005

; Action handler of the shadow: mapX = parent's mapX, mapY = parent's mapY + groundOffset, i.e. the
; ground point under the parent whatever its z.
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
; slotState = 1, sprite script $15C; runs on into state 1.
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
    beq @loc_C231D2
    clc
    rts
@loc_C231D2:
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

; Child state 0: slotState = 1, screenY = $07FF, starts sprite script animScript (set by the spawner).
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
    bne @loc_C23222
    sec
    rts
@loc_C23222:
    clc
    rts

; Nearest character: of slots 0-2 with slotState 1 and not STATUS_DEAD, the one with the smallest
; |dx| + |dy| to self (SetupObj_GetDistanceTo). Out: A = slot (0 if none), $021A = its distance.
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
    bne @loc_C23251
    lda a:Actor::status,x
    bmi @loc_C23251
    jsr SetupObj_GetDistanceTo
    cmp z:<setupTemp
    bcs @loc_C23251
    sta z:<setupTemp
    sty z:<(setupTemp+2)
@loc_C23251:
    iny
    cpy #$0003
    bne @nextCharacter
    lda z:<(setupTemp+2)
    rts

; Farthest character (as SetupObj_FindNearestCharacter, largest distance). Out: A = slot, $021A = distance.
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
    bne @loc_C23284
    lda a:Actor::status,x
    bmi @loc_C23284
    jsr SetupObj_GetDistanceTo
    cmp z:<setupTemp
    bcc @loc_C23284
    sta z:<setupTemp
    sty z:<(setupTemp+2)
@loc_C23284:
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
@loc_C23290:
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
    bne @loc_C232B2
    lda a:Actor::status,x
    bmi @loc_C232B2
    lda a:Actor::status,x
    bit #$0012
    beq @loc_C232B2
    tya
    rts
@loc_C232B2:
    iny
    cpy #$0003
    bne @loc_C23290
    lda #$FFFF
    rts

; Adds an acceleration to xSpeed / ySpeed and clamps both to +-$021A.
; In: [$020C] = table of (x, y) word pairs indexed by targetDir, $021A = maximum speed.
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
    bmi @loc_C232EA
    cmp z:<setupTemp
    bcc @loc_C232F3
    lda z:<setupTemp
    sta a:SetupObject::xSpeed,x
    bra @loc_C232F3
@loc_C232EA:
    cmp z:<(setupTemp+2)
    bcs @loc_C232F3
    lda z:<(setupTemp+2)
    sta a:SetupObject::xSpeed,x
@loc_C232F3:
    lda z:<(setupScratch+2)
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::ySpeed,x
    bmi @loc_C23309
    cmp z:<setupTemp
    bcc @loc_C23312
    lda z:<setupTemp
    sta a:SetupObject::ySpeed,x
    bra @loc_C23312
@loc_C23309:
    cmp z:<(setupTemp+2)
    bcs @loc_C23312
    lda z:<(setupTemp+2)
    sta a:SetupObject::ySpeed,x
@loc_C23312:
    rts

; Aims the speed at the target character: xSpeed / ySpeed = unit vector (Math_UnitVector) to actor
; targetSlot times A (Math_MultiplySigned32, integer part). In: A = speed, X = self.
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

; Spawns the shadow of self: shadowSize = sizeIndex = A, allocates a SetupShadow_Update record (flags
; self's camera bits | $2800) placed at self, params+0 = self. In: A = shadow size, X = self. Out: A = self.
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
; In: A = kind, Y = target slot, X = self, $0295/$0297 = dx, dy (dy is also raised by z / 2).
; Handler = DC:E683[kind], flags = self's camera bits | $AA20; Projectile::parent = self, target = target record,
; targetSlot = Y, kind = A, paletteId = DC:E6C1[kind] (struct Projectile, object_4); loads the kind's graphics set
; (Setup_UnpackSetListToRam) and colour row 15. Carry set (from SetupObj_Allocate) if no record.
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
    lda f:ScriptedObj_ConstPool+1667,x
    tax
    jsr SetupObj_Allocate
    bcs @loc_C23437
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
    lda f:ScriptedObj_ConstPool+1729,x
    plx
    sta a:Projectile::paletteId,x
    .i16
    ldx #$000F
    jsr Setup_CopyPaletteRow
@loc_C23437:
    rts

; Spawns a scripted object from record A of D0:BC34 (13 words in bank $C2; set-up opcode
; spawn_main_record): word 0 = allocation flags, handler ScriptedObj_Update; then drawFlags,
; initRoutine, idleRoutine, decideRoutine, hitRoutine, startList, hitList, actionTable, shadowSize,
; deathRoutine, centerYOffset (Actor::height = its negation), extraStates. Out: X = record.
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

; Carry set when self is dead (Actor::status bit 15).
SetupObj_TestDead:
    lda a:Actor::status,x
    bmi @loc_C234B7
    clc
    rts
@loc_C234B7:
    sec
    rts

; Carry clear while a hit display is due: stateTimer < 60 and (an HP change is pending or the damage
; number effect (effectState $40) runs); carry set otherwise.
SetupObj_TestHitDisplayDone:
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$003C
    bcs @loc_C234D4
    lda a:Actor::hpChangeKind,x
    and #$00FF
    bne @loc_C234D6
    lda a:Actor::effectState,x
    and #$00FF
    cmp #$0040
    beq @loc_C234D6
@loc_C234D4:
    sec
    rts
@loc_C234D6:
    clc
    rts

; Handler of the scripted objects (records from SetupObj_SpawnFromRecord): states 0-3 run action lists
; (ScriptedObj_States); states 4 and up go to extraStates[state - 4] (JMP ($020C)) when extraStates
; is set, else to the death states. Format: docs/formats/action-scripts.md.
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
; actionList = startList, listKind = ACTION_LIST_IDLE, state 2; runs on into ScriptedObj_RunNextAction.
ScriptedObj_Start:
    ldx z:<setupCurObject
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::frameCounter,x
    .a16
    lda #$00FF
    sta a:BossObject::currentAction,x
    lda a:SetupObject::shadowSize,x
    beq @loc_C23528
    jsr SetupObj_SpawnShadow
@loc_C23528:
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

; State 3: calls actionStepRoutine, then ScriptedObj_TestActionDone; when the action is done, requests
; the spell cast if castPending was set and goes back to state 2. Carry clear (keep the record).
ScriptedObj_PerformAction:
    ldx z:<setupCurObject
    lda a:BossObject::actionStepRoutine,x
    beq @loc_C2359E
    jsr ScriptedObj_CallRoutine
@loc_C2359E:
    ldx z:<setupCurObject
    jsr ScriptedObj_TestActionDone
    bcc @loc_C235B7
    ldx z:<setupCurObject
    lda a:BossObject::castPending,x
    beq @loc_C235B4
    jsr ScriptedObj_RequestCast
    ldx z:<setupCurObject
    stz a:BossObject::castPending,x
@loc_C235B4:
    dec a:SetupObject::state,x
@loc_C235B7:
    clc
    rts

; setupPendingCaster = self: Setup_UpdateObjects starts self's prepared spell.
ScriptedObj_RequestCast:
    lda z:<setupCurObject
    sta a:setupPendingCaster
    rts

; Calls initRoutine (JMP ($020C)) if it is set.
ScriptedObj_CallInitRoutine:
    ldx z:<setupCurObject
    lda a:BossObject::initRoutine,x
    beq @loc_C235CB
    sta z:<setupCallVector
    jmp (setupCallVector)
@loc_C235CB:
    rts

; Chooses the next action list. listKind HIT and dead: state 4 and on to SetupObj_CheckDefeated (pops its
; caller's return address). After an attack list: restarts thinkDelay. When frameCounter has reached
; thinkDelay: decideRoutine; carry clear = its list (listKind ATTACK). Otherwise listKind IDLE and the list
; of idleRoutine. Out: A = list address.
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
    bne @loc_C235F0
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::frameCounter,x
@loc_C235F0:
    lda a:SetupObject::frameCounter,x
    cmp a:BossObject::thinkDelay,x
    bcc @idleList
    stz a:BossObject::listKind,x
    jsr ScriptedObj_CallDecideRoutine
    bcc @loc_C2360B
    ldx z:<setupCurObject
@idleList:
    lda #ACTION_LIST_IDLE
    sta a:BossObject::listKind,x
    jmp @callIdleRoutine
@loc_C2360B:
    rts
@callIdleRoutine:
    lda a:BossObject::idleRoutine,x
    beq @loc_C23616
    sta z:<setupCallVector
    jmp (setupCallVector)
@loc_C23616:
    rts

; Calls decideRoutine (JMP ($020C)); returns at once if it is 0.
ScriptedObj_CallDecideRoutine:
    lda a:BossObject::decideRoutine,x
    beq @loc_C23621
    sta z:<setupCallVector
    jmp (setupCallVector)
@loc_C23621:
    rts

; Calls hitRoutine (JMP ($020C)); returns at once if it is 0. Unreferenced.
ScriptedObj_CallHitRoutine:
    lda a:BossObject::hitRoutine,x
    beq @loc_C2362C
    sta z:<setupCallVector
    jmp (setupCallVector)
@loc_C2362C:
    rts

; Carry set when the running action is over. actionEndTest (if set) decides alone. Otherwise: a hit
; (SetupObj_TakeHitReaction) during an idle list, or death, starts the hit list (hitRoutine's list or
; hitList, listKind HIT); death during a hit list goes to state 4; actionDuration frames, or else the end
; of the sprite script, end the action; an idle list also ends when thinkDelay has passed (unless actionFlags bit 0).
ScriptedObj_TestActionDone:
    lda a:BossObject::actionEndTest,x
    beq @loc_C23638
    jsr ScriptedObj_CallRoutine
    bcc @loc_C23638
    rts
@loc_C23638:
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
    bra @loc_C23667
@useHitList:
    lda a:BossObject::hitList,x
@loc_C23667:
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

; Calls the routine at address A in bank $C2 (stores it in setupScriptPtr, JMP ($0230)); it returns with RTS.
ScriptedObj_CallRoutine:
    sta z:<setupScriptPtr
    jmp (setupScriptPtr)

; Action end test (address in a script at C2:D81C): carry = sub_C2051C (Actor +$35 set, then cleared). Left automatic like sub_C2051C.
sub_C236B8:
    jsr sub_C2051C
    rts

; Moves self by xSpeed / ySpeed (whole pixels): each axis is undone and nudged
; (SetupObj_NudgeVertical / Horizontal) when map or character collision blocks it.
SetupObj_MoveWithCollision:
    lda a:SetupObject::mapX,x
    clc
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C236D0
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C236DD
@loc_C236D0:
    lda a:SetupObject::mapX,x
    sec
    sbc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_NudgeVertical
@loc_C236DD:
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C236F1
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C236FE
@loc_C236F1:
    lda a:SetupObject::mapY,x
    sec
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_NudgeHorizontal
@loc_C236FE:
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
    bcs @loc_C2371C
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C23732
@loc_C2371C:
    lda a:SetupObject::mapXSub,x
    sec
    sbc a:SetupObject::xSpeedSub,x
    sta a:SetupObject::mapXSub,x
    lda a:SetupObject::mapX,x
    sbc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_NudgeVertical
@loc_C23732:
    lda a:SetupObject::mapYSub,x
    clc
    adc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C2374F
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C23765
@loc_C2374F:
    lda a:SetupObject::mapYSub,x
    sec
    sbc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_NudgeHorizontal
@loc_C23765:
    rts

; Action end test: carry set (and z, zSub, actionHandler cleared) once z is 0 or below: the object has landed.
SetupObj_TestLanded:
    lda a:SetupObject::z,x
    beq @loc_C2376D
    bpl @loc_C23778
@loc_C2376D:
    stz a:SetupObject::zSub,x
    stz a:SetupObject::z,x
    stz a:SetupObject::actionHandler,x
    sec
    rts
@loc_C23778:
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
; return Y past their operands (operands are words read with lda [$30],y unless stated).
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
