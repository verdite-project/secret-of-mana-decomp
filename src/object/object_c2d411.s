; object/object_c2d411.s
; C2:D411-C2:EFBE
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2_2"

.export data_C2DAD2, data_C2DADA, data_C2DADE, data_C2DAE6

sub_C2D411:
    ldx z:$87
    lda a:tileAnimVram,x
    .a16
    cmp #$0006
    bne @loc_C2D42F
    lda #$0003
    .i16
    ldx #$0019
    ldy #$8F0D
    jsr SetupObj_SpawnPaletteTask
    ldx z:$87
    inc a:$0094,x
    stz a:tileAnimVram,x
@loc_C2D42F:
    clc
    rts

sub_C2D431:
    ldx z:$87
    lda a:tileAnimVram,x
    .a16
    cmp #$0006
    bne @loc_C2D44F
    lda #$0003
    .i16
    ldx #$0016
    ldy #$8F0D
    jsr SetupObj_SpawnPaletteTask
    ldx z:$87
    dec a:$0094,x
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
