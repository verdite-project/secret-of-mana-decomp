; object/palette.s
; C2:272D-C2:2A59
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export SetupObj_SpawnPaletteTask

; Spawns the palette task object (SetupObj_PaletteTaskHandler, flags $6000: upper slot, every frame).
; In: A = mode (0 = one-shot), X = palette id, Y = row and options. Carry set if no record (A/X/Y popped).
SetupObj_SpawnPaletteTask:
    pha
    phx
    phy
    .i16
    ldx #.loword(SetupObj_PaletteTaskHandler)
    ldy #$6000
    jsr SetupObj_Allocate
    bcs @noRecord
    pla
    sta a:SetupObject::animDelay,x
    pla
    sta a:SetupObject::animPos,x
    pla
    sta a:SetupObject::animScript,x
    rts
@noRecord:
    ply
    plx
    pla
    rts

; Handler of the palette task: in one-shot mode copies one colour (option bit 15) or the whole
; palette id into the row and frees itself (carry set); otherwise runs the state routine for
; its state from SetupObj_PaletteTaskStates (or ...Alt when option bit 15 is set).
SetupObj_PaletteTaskHandler:
    lda a:SetupObject::animScript,x
    beq @oneShot
    jmp @runState
@oneShot:
    lda a:SetupObject::animDelay,x
    bpl @wholeRow
    .a16
    and #$0F00
    xba
    asl a
    sta z:<(setupWorkArea+42)
    lda a:SetupObject::animPos,x
    asl a
    tax
    lda z:<(setupWorkArea+42)
    clc
    adc f:SetupGfx_PaletteAddrs,x
    sta z:<setupWorkPtr
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    adc z:<(setupWorkArea+42)
    sta z:<setupSrcPtr
    sep #$20
    .a8
    lda #$C2
    sta z:<(setupWorkPtr+2)
    rep #$20
    .a16
    lda [<setupWorkPtr]
    sta (<setupSrcPtr)
    sec
    rts
@wholeRow:
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    sta z:<setupWorkPtr
    lda a:SetupObject::animPos,x
    asl a
    tax
    lda #$C200
    sta z:<(setupSrcPtr+1)
    lda f:SetupGfx_PaletteAddrs,x
    sta z:<setupSrcPtr
    .i16
    ldy #$0000
@copyColor:
    lda [<setupSrcPtr],y
    sta (<setupWorkPtr),y
    iny
    iny
    cpy #$0020
    bne @copyColor
    ldx z:<setupCurObject
    rep #$20
    sec
    rts
@runState:
    lda a:SetupObject::animDelay,x
    bmi SetupObj_PaletteTaskRunAltState
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SetupObj_PaletteTaskStates),x)

; State routines of the palette task (they run on into object: C2:27F2 and up).
SetupObj_PaletteTaskStates:
    .addr .loword(PaletteFade_StartRow)
    .addr .loword(PaletteFade_StepsColors0To3)
    .addr .loword(PaletteFade_StepsColors4To7)
    .addr .loword(PaletteFade_StepsColors8To11)
    .addr .loword(PaletteFade_StepsColors12To15)
    .addr .loword(PaletteFade_StepRow)
    .addr .loword(PaletteFade_Finish)

SetupObj_PaletteTaskRunAltState:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SetupObj_PaletteTaskStatesAlt),x)

; State routines of the palette task with option bit 15 (C2:28FA and up).
SetupObj_PaletteTaskStatesAlt:
    .addr .loword(PaletteFade_StartColor)
    .addr .loword(PaletteFade_StepsOneColor)
    .addr .loword(PaletteFade_NextState)
    .addr .loword(PaletteFade_NextState)
    .addr .loword(PaletteFade_NextState)
    .addr .loword(PaletteFade_StepColor)
    .addr .loword(PaletteFade_Finish)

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
