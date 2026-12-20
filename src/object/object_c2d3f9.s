; object/object_c2d3f9.s
; C2:D3F9-C2:EFBE
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2_2"

.export sub_C2D3F9, data_C2DAD2, data_C2DADA, data_C2DADE, data_C2DAE6

sub_C2D3F9:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C2D401),x)

data_C2D401:
    .addr .loword(sub_C2D407)
    .addr .loword(sub_C2D411)
    .addr .loword(sub_C2D431)

sub_C2D407:
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
    clc
    rts

sub_C2D411:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$0006
    bne @loc_C2D42F
    lda #$0003
    .i16
    ldx #$0019
    ldy #$8F0D
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
@loc_C2D42F:
    clc
    rts

sub_C2D431:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$0006
    bne @loc_C2D44F
    lda #$0003
    .i16
    ldx #$0016
    ldy #$8F0D
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    dec a:ram_7E0094,x
    stz a:tileAnimVram,x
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
