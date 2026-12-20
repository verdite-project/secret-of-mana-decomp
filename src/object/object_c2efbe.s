; object/object_c2efbe.s
; C2:EFBE-C3:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2_2"

.export sub_C2EFBE, data_C2EFDC, data_C2EFE4, data_C2EFF4, data_C2EFFA, data_C2F000, data_C2F006

sub_C2EFBE:
    ldx z:$87
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sep #$20
    .a8
    lda #$01
    sta a:ram_7E01B4,y
    lda #$7F
    and a:ram_7E000E,y
    sta a:ram_7E000E,y
    rep #$20
    .a16
    rts

data_C2EFDC:
    .addr .loword(sub_C282A4)
    .addr .loword(sub_C282AB)
    .addr .loword(sub_C282B2)
    .addr .loword(sub_C282B9)

data_C2EFE4:
    .addr .loword(sub_C281B9)
    .addr .loword(sub_C281C7)
    .addr .loword(sub_C281D5)
    .addr .loword(Setup_RunMapObjectsFar)
    .addr .loword(sub_C281B9)
    .addr .loword(sub_C2820D)
    .addr .loword(sub_C281D5)
    .addr .loword(Setup_RunMapObjectsFar)

data_C2EFF4:
    .incbin "rom/C2EFF4.bin", $0, $6

data_C2EFFA:
    .incbin "rom/C2EFF4.bin", $6, $6

data_C2F000:
    .incbin "rom/C2EFF4.bin", $C, $6

data_C2F006:
    .incbin "rom/C2EFF4.bin", $12, $196
    .res 34, $00
    .incbin "rom/C2F1BE.bin"
