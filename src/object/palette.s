; object/palette.s
; C2:26AC-C2:2A59
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Setup_LoadPaletteRow, Setup_SetPaletteRow, Setup_CopyPaletteRow, Setup_DoNothing
.export SetupObj_SpawnPaletteTask

; Loads palette id A (address from SetupGfx_PaletteAddrs, 32 bytes in bank C2) into palette row X & $0F of
; bgPaletteShadow by WRAM DMA and records it in paletteRowIds.
Setup_LoadPaletteRow:
    sep #$20
    .a8
    sta a:paletteRowIds,x
    rep #$20
    .a16
    tay
    txa
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #.loword(bgPaletteShadow)
    sta f:WMADDL
    tya
    asl a
    tax
    lda f:SetupGfx_PaletteAddrs,x
    sta f:A1TL7
    lda #$0020
    sta f:DASL7
    sep #$20
    .a8
    lda #$00
    sta f:WMADDH
    lda #DMAP_1REG
    sta f:DMAP7
    lda #<WMDATA
    sta f:BBAD7
    lda #$C2
    sta f:A1B7
    lda #DMA_CH7
    sta f:MDMAEN
    rep #$20
    .a16
    rts

; Records palette id A for row X in paletteRowIds, then falls into Setup_CopyPaletteRow.
Setup_SetPaletteRow:
    sep #$20
    .a8
    sta a:paletteRowIds,x
    rep #$20
    .a16

; Copies palette id A into palette row X of bgPaletteShadow by CPU loop.
Setup_CopyPaletteRow:
    tay
    txa
    .a16
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #.loword(bgPaletteShadow)
    sta z:<setupSrcPtr
    lda #$C200
    sta z:<(paletteCopySource+1)
    tya
    asl a
    tax
    lda f:SetupGfx_PaletteAddrs,x
    sta z:<paletteCopySource
    .i16
    ldy #$0000
@copyColor:
    lda [<paletteCopySource],y
    sta (<setupSrcPtr),y
    iny
    iny
    cpy #$0020
    bcc @copyColor
    rts

; Empty routine (RTS); target of the skip-word opcodes.
; Never runs: reached only from Setup_OpSkipWord and Setup_OpSkipWordAlt (set-up opcodes $14 and $15), which no set-up script uses.
Setup_DoNothing:
    rts

; Spawns the palette task object (SetupObj_PaletteTaskHandler, flags $6000: upper slot, every frame).
; In: A = number of fade steps (0 = one-shot copy), X = palette id, Y = row and options. Out: carry clear and
; X = the task's record, or carry set if no record (A/X/Y popped).
SetupObj_SpawnPaletteTask:
    pha
    phx
    phy
    .i16
    ldx #.loword(SetupObj_PaletteTaskHandler)
    ldy #SETUPOBJ_UPPER_SLOT|SETUPOBJ_EVERY_FRAME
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
    sta z:<taskColourOffset
    lda a:SetupObject::animPos,x
    asl a
    tax
    lda z:<taskColourOffset
    clc
    adc f:SetupGfx_PaletteAddrs,x
    sta z:<oneColourSource
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #.loword(bgPaletteShadow)
    adc z:<taskColourOffset
    sta z:<setupSrcPtr
    sep #$20
    .a8
    lda #$C2
    sta z:<(oneColourSource+2)
    rep #$20
    .a16
    lda [<oneColourSource]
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
    adc #.loword(bgPaletteShadow)
    sta z:<rowCopyDest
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
    sta (<rowCopyDest),y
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

; State routines of the palette task (they run on into object: PaletteFade_StartRow and up).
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

; State routines of the palette task with option bit 15 (PaletteFade_StartColor, _StepsOneColor, _NextState three times, _StepColor, _Finish).
SetupObj_PaletteTaskStatesAlt:
    .addr .loword(PaletteFade_StartColor)
    .addr .loword(PaletteFade_StepsOneColor)
    .addr .loword(PaletteFade_NextState)
    .addr .loword(PaletteFade_NextState)
    .addr .loword(PaletteFade_NextState)
    .addr .loword(PaletteFade_StepColor)
    .addr .loword(PaletteFade_Finish)

; Palette task state 0 (SetupObj_PaletteTaskStates): prepares the fade of a whole palette row.
; rowAddress = bgPaletteShadow + 32 * low byte of target; the row's 16 colours are split
; into record + $100 (currentRgb), the 16 colours of paletteId (SetupGfx_PaletteAddrs, bank $C2, copied
; to fadeTargetColours first) into record + $160 (targetRgb). In: setupCurObject. Out: state = 1, carry clear.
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
    adc #.loword(bgPaletteShadow)
    sta z:<fadeColourPtr
    sta a:PaletteTask::rowAddress,x
    lda z:<setupCurObject
    clc
    adc #$0100
    sta z:<setupSrcPtr
    sta a:PaletteTask::currentRgb,x
    lda #$0020
    sta z:<fadeByteCount
    jsr PaletteFade_SplitColors
    ldx z:<setupCurObject
    lda #$C200
    sta z:<(fadeColourPtr+1)
    lda a:PaletteTask::paletteId,x
    asl a
    tax
    lda f:SetupGfx_PaletteAddrs,x
    sta z:<fadeColourPtr
    ldx z:<setupZero
    txy
@copyTargetColors:
    lda [<fadeColourPtr],y
    sta z:<fadeTargetColours,x
    iny
    iny
    inx
    inx
    .i16
    cpx #$0020
    bcc @copyTargetColors
    ldx z:<setupCurObject
    lda #fadeTargetColours
    sta z:<fadeColourPtr
    lda z:<setupCurObject
    clc
    adc #$0160
    sta z:<setupSrcPtr
    sta a:PaletteTask::targetRgb,x
    lda #$0020
    sta z:<fadeByteCount
    jsr PaletteFade_SplitColors
    clc
    rts

; Palette task state 0 with option bit 15 (SetupObj_PaletteTaskStatesAlt): the same for one colour (index
; in bits 8-11 of target, row in bits 0-3): rowAddress points at that colour; it is split into
; record + $30, the same colour of paletteId (one word, MVN to fadeTargetColourCopy) into record + $36.
; In: setupCurObject. Out: state + 1, carry clear.
PaletteFade_StartColor:
    ldx z:<setupCurObject
    inc a:PaletteTask::state,x
    lda a:PaletteTask::target,x
    .a16
    and #$0F00
    xba
    asl a
    sta z:<fadeColourOffset
    lda a:PaletteTask::target,x
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #.loword(bgPaletteShadow)
    adc z:<fadeColourOffset
    sta z:<fadeColourPtr
    sta a:PaletteTask::rowAddress,x
    lda z:<setupCurObject
    clc
    adc #$0030
    sta z:<setupSrcPtr
    sta a:PaletteTask::currentRgb,x
    lda #$0002
    sta z:<fadeByteCount
    jsr PaletteFade_SplitColors
    ldx z:<setupCurObject
    lda a:PaletteTask::paletteId,x
    asl a
    tax
    lda z:<fadeColourOffset
    clc
    adc f:SetupGfx_PaletteAddrs,x
    tax
    .i16
    ldy #fadeTargetColourCopy
    lda #$0001
    mvn $C20000,$7E0000
    ldx z:<setupCurObject
    lda #fadeTargetColourCopy
    sta z:<fadeColourPtr
    lda z:<setupCurObject
    clc
    adc #$0036
    sta z:<setupSrcPtr
    sta a:PaletteTask::targetRgb,x
    lda #$0002
    sta z:<fadeByteCount
    jsr PaletteFade_SplitColors
    clc
    rts

; Splits BGR555 colours into three 8.8 words each, in the order blue, green, red (component << 8).
; In: fadeColourPtr = source colours (not advanced), setupSrcPtr = destination (advanced by 6 per colour),
; fadeByteCount = source byte count (2 per colour). Switches to 8-bit index and back.
PaletteFade_SplitColors:
    sep #$10
    .i8
    ldy z:<setupZero
@nextColor:
    .a16
    lda #$7C00
    and (<fadeColourPtr),y
    lsr a
    lsr a
    sta (<setupSrcPtr)
    inc z:<setupSrcPtr
    inc z:<setupSrcPtr
    lda #$03E0
    and (<fadeColourPtr),y
    asl a
    asl a
    asl a
    sta (<setupSrcPtr)
    inc z:<setupSrcPtr
    inc z:<setupSrcPtr
    lda #$001F
    and (<fadeColourPtr),y
    xba
    sta (<setupSrcPtr)
    inc z:<setupSrcPtr
    inc z:<setupSrcPtr
    iny
    iny
    cpy z:<fadeByteCount
    bne @nextColor
    rep #$10
    .i16
    rts

; Palette task state 1: per-step deltas of colours 0-3 (PaletteFade_ComputeSteps over 24 bytes). State + 1, carry clear.
PaletteFade_StepsColors0To3:
    ldx z:<setupCurObject
    inc a:PaletteTask::state,x
    lda a:PaletteTask::currentRgb,x
    sta z:<fadeColourPtr
    lda a:PaletteTask::targetRgb,x
    sta z:<setupSrcPtr
    .a16
    lda #$0018
    sta z:<fadeByteCount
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
    sta z:<fadeColourPtr
    lda a:PaletteTask::targetRgb,x
    clc
    adc #$0018
    sta z:<setupSrcPtr
    lda #$0018
    sta z:<fadeByteCount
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
    sta z:<fadeColourPtr
    lda a:PaletteTask::targetRgb,x
    clc
    adc #$0030
    sta z:<setupSrcPtr
    lda #$0018
    sta z:<fadeByteCount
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
    sta z:<fadeColourPtr
    lda a:PaletteTask::targetRgb,x
    clc
    adc #$0048
    sta z:<setupSrcPtr
    lda #$0018
    sta z:<fadeByteCount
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
    sta z:<fadeColourPtr
    lda a:PaletteTask::targetRgb,x
    sta z:<setupSrcPtr
    lda #$0006
    sta z:<fadeByteCount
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
; In: X = task record (stepsLeft), fadeColourPtr = current components, setupSrcPtr = target components
; (overwritten with the deltas), fadeByteCount = byte count. Uses fadeStepCount; 8-bit index inside.
PaletteFade_ComputeSteps:
    lda a:PaletteTask::stepsLeft,x
    sta z:<fadeStepCount
    sep #$10
    .i8
    ldy z:<setupZero
@nextComponent:
    lda (<setupSrcPtr),y
    sec
    sbc (<fadeColourPtr),y
    sta z:<mathOperandA
    lda z:<fadeStepCount
    sta z:<mathOperandB
    jsr Math_DivideSigned16
    lda z:<mathResult
    sta (<setupSrcPtr),y
    iny
    iny
    cpy z:<fadeByteCount
    bne @nextComponent
    rep #$10
    .i16
    rts

; Palette task state 5: adds the deltas to the 16 current colours and writes them joined
; (PaletteFade_JoinColors) to rowAddress; when stepsLeft counts down to 0, state + 1. Carry clear.
PaletteFade_StepRow:
    ldx z:<setupCurObject
    lda a:PaletteTask::currentRgb,x
    sta z:<fadeColourPtr
    lda a:PaletteTask::targetRgb,x
    sta z:<setupSrcPtr
    .a16
    lda #$0060
    sta z:<fadeByteCount
    jsr PaletteFade_AddSteps
    lda a:PaletteTask::rowAddress,x
    sta z:<setupSrcPtr
    lda #$0060
    sta z:<fadeByteCount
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
    sta z:<fadeColourPtr
    lda a:PaletteTask::targetRgb,x
    sta z:<setupSrcPtr
    .a16
    lda #$0006
    sta z:<fadeByteCount
    jsr PaletteFade_AddSteps
    lda a:PaletteTask::rowAddress,x
    sta z:<setupSrcPtr
    lda #$0006
    sta z:<fadeByteCount
    jsr PaletteFade_JoinColors
    ldx z:<setupCurObject
    dec a:PaletteTask::stepsLeft,x
    bne @done
    inc a:PaletteTask::state,x
@done:
    clc
    rts

; Adds the words at (setupSrcPtr) to the words at (fadeColourPtr); fadeByteCount = byte count.
PaletteFade_AddSteps:
    ldy z:<setupZero
@nextWord:
    clc
    lda (<fadeColourPtr),y
    adc (<setupSrcPtr),y
    sta (<fadeColourPtr),y
    iny
    iny
    cpy z:<fadeByteCount
    bne @nextWord
    rts

; Joins 8.8 blue, green, red words at (fadeColourPtr) into BGR555 colours stored at (setupSrcPtr), which
; is advanced by 2 per colour; fadeByteCount = source byte count (6 per colour). Uses joinedColour.
PaletteFade_JoinColors:
    ldy z:<setupZero
@nextColor:
    lda (<fadeColourPtr),y
    iny
    iny
    .a16
    and #$1F00
    asl a
    asl a
    sta z:<joinedColour
    lda (<fadeColourPtr),y
    iny
    iny
    and #$1F00
    lsr a
    lsr a
    lsr a
    ora z:<joinedColour
    sta z:<joinedColour
    lda (<fadeColourPtr),y
    iny
    iny
    and #$1F00
    xba
    ora z:<joinedColour
    sta (<setupSrcPtr)
    inc z:<setupSrcPtr
    inc z:<setupSrcPtr
    cpy z:<fadeByteCount
    bne @nextColor
    rts

; Palette task state 6: the fade is done; carry set frees the record.
PaletteFade_Finish:
    sec
    rts
