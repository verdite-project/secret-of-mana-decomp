; misc/misc_dbf900.s
; DB:F900-DB:F9A8
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DB"

.export sub_DBF900

sub_DBF900:
    sep #$30
    .a8
    .i8
    lda #$00
    pha
    plb
    ldx #$01
    stx a:DMAP6
    stx a:DMAP7
    ldx #$18
    stx a:BBAD6
    stx a:BBAD7
    ldx #$7F
    stx a:A1B6
    stx a:A1B7
    ldx #$00
@loc_DBF920:
    lda f:$7E0F55,x
    bmi @loc_DBF92E
    sta z:$68
    txa
    phx
    jsr sub_DBF936
    plx
@loc_DBF92E:
    inx
    cpx #$4D
    bne @loc_DBF920
    rep #$30
    .a16
    .i16
    rtl

sub_DBF936:
    sta z:$6A
    rep #$20
    .a16
    lda z:$68
    and #$00F8
    asl a
    asl a
    sta z:$6C
    lda z:$68
    and #$0007
    asl a
    clc
    adc z:$6C
    asl a
    asl a
    asl a
    asl a
    asl a
    cmp #$2000
    bcc @loc_DBF95A
    clc
    adc #$2000
@loc_DBF95A:
    clc
    adc #$2000
    sta f:$7E0E7D
    lda z:$6A
    asl a
    tax
    lda f:data_D97F35,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    sta f:$7E0E7F
    lda #$0040
    sta a:DASL6
    sta a:DASL7
    lda f:$7E0E7D
    sta a:A1TL6
    clc
    adc #$0200
    sta a:A1TL7
    lda f:$7E0E7F
    sta a:VMADDL
    .i8
    ldx #$40
    stx a:MDMAEN
    clc
    adc #$0100
    sta a:VMADDL
    ldx #$80
    stx a:MDMAEN
    sep #$20
    .a8
    rts
