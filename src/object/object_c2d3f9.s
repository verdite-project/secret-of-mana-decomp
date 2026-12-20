; object/object_c2d3f9.s
; C2:D3F9-C2:EFBE
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2_2"

.export ColorPulseTask_Update, data_C2DAD2, data_C2DADA, data_C2DADE, data_C2DAE6

; Handler spawned by the set-up script of type $70 (Kettle Kin, `spawn $2000, code:C2D3F9`):
; ColorPulseTask_States[state].
ColorPulseTask_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ColorPulseTask_States),x)

ColorPulseTask_States:
    .addr .loword(ColorPulseTask_Start)
    .addr .loword(ColorPulseTask_FadeUp)
    .addr .loword(ColorPulseTask_FadeDown)

; State 0: state 1, stateTimer 0.
ColorPulseTask_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    clc
    rts

; State 1: at frame 6 fades colour 15 of row 13 to palette $19 in 3 steps (palette task, Y = $8F0D:
; one colour), state 2, stateTimer 0.
ColorPulseTask_FadeUp:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0006
    bne @loc_C2D42F
    lda #$0003
    .i16
    ldx #$0019
    ldy #$8F0D
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@loc_C2D42F:
    clc
    rts

; State 2: at frame 6 fades the colour back to palette $16, state 1.
ColorPulseTask_FadeDown:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0006
    bne @loc_C2D44F
    lda #$0003
    .i16
    ldx #$0016
    ldy #$8F0D
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    dec a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@loc_C2D44F:
    clc
    rts
    .incbin "rom/C2D451.bin", $0, $681

data_C2DAD2:
    .incbin "rom/C2D451.bin", $681, $8

data_C2DADA:
    .incbin "rom/C2D451.bin", $689, $4

data_C2DADE:
    .incbin "rom/C2D451.bin", $68D, $8

data_C2DAE6:
    .incbin "rom/C2D451.bin", $695, $14D8
