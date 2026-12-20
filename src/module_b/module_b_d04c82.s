; module_b/module_b_d04c82.s
; D0:4C82-D0:4ED0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export sub_D04C82, sub_D04D9E, sub_D04DCD

sub_D04C82:
    phd
    phb
    php
    jsl sub_C0395E
    lda a:$E1FB,x
    bpl @loc_D04C9B
    lda a:$E191,x
    bpl @loc_D04C9B
    lda a:$E1B1,x
    .a8
    ora #$08
    sta a:$E1B1,x
@loc_D04C9B:
    lda a:$E1B1,x
    bit #$40
    bne @loc_D04CB3
@loc_D04CA2:
    ldy z:$85
    ldx z:$83
    jsl sub_C8E6D4
    lda #$00
    .i16
    ldx #$0000
@loc_D04CAF:
    plp
    plb
    pld
    rtl
@loc_D04CB3:
    lda a:$E170,y
    cmp #$20
    beq @loc_D04CA2
    cmp #$23
    beq @loc_D04CA2
    cmp #$26
    beq @loc_D04CA2
    ldx #$0003
    lda z:$81
    inc a
@loc_D04CC8:
    cmp a:$E178,y
    beq @loc_D04CD3
    iny
    dex
    bne @loc_D04CC8
    bra @loc_D04CA2
@loc_D04CD3:
    ldy z:$85
    ldx z:$83
    lda a:$E1B8,y
    dec a
    sta a:$E1B8,y
    bne @loc_D04CE8
    lda a:$E1B1,y
    and #$BF
    sta a:$E1B1,y
@loc_D04CE8:
    lda a:$E1FB,y
    bmi @loc_D04CF2
    ldx #$0000
    bra @loc_D04CF5
@loc_D04CF2:
    ldx #$0600
@loc_D04CF5:
    lda #$03
    sta z:$B2
    jsl sub_C0389C
    rep #$20
    .a16
    stx z:$D0
    and #$0003
    asl a
    asl a
    asl a
    sta z:$D4
    lda a:$E002,y
    sta z:$AC
    lda a:$E004,y
    sta z:$AE
    sep #$20
    .a8
@loc_D04D15:
    rep #$20
    .a16
    lda z:$D4
    tax
    lda f:data_D04D7E,x
    clc
    adc z:$D0
    tax
    sep #$20
    .a8
    lda a:$E000,x
    cmp #$01
    bne @loc_D04D6F
    lda a:$E191,x
    bmi @loc_D04D6F
    lda a:$E1FB,x
    bit #$30
    bne @loc_D04D6F
    lda a:$00ED
    bpl @loc_D04D6F
    rep #$20
    .a16
    lda a:$E002,x
    sec
    sbc z:$AC
    bpl @loc_D04D4A
    eor #$FFFF
    inc a
@loc_D04D4A:
    sta z:$A8
    lda a:$E004,x
    sec
    sbc z:$AE
    bpl @loc_D04D58
    eor #$FFFF
    inc a
@loc_D04D58:
    sta z:$AA
    clc
    adc z:$A8
    cmp #$00F0
    sep #$20
    .a8
    bcs @loc_D04D6F
    phx
    jsl sub_C0595F
    plx
    lda #$FF
    jmp @loc_D04CAF
@loc_D04D6F:
    inc z:$CD
    inc z:$CD
    inc z:$D4
    inc z:$D4
    dec z:$B2
    bne @loc_D04D15
    jmp @loc_D04CA2

data_D04D7E:
    .incbin "rom/D04D7E.bin"

sub_D04D9E:
    phd
    phb
    php
    jsl sub_C0395E
    ldx z:$83
    .a8
    lda #$FF
    sta a:$E172,x
    sta a:$E173,x
    sta a:$E174,x
    jsr sub_D04E6E
    ldx z:$83
    jsr sub_D04EAC
    ldx z:$83
    lda a:$E170,x
    sta f:WRMPYA
    lda #$40
    sta f:WRMPYB
    jml sub_C03F69

sub_D04DCD:
    lda a:$E1FB,y
    bmi @loc_D04DD3
    rtl
@loc_D04DD3:
    jsr sub_D04E6E
    lda a:$CFFC
    .a8
    cmp #$08
    bne @loc_D04DDE
    inc a
@loc_D04DDE:
    sta z:$A6
    lda z:$9D
    cmp z:$A6
    bcc @loc_D04DEC
    lda z:$9E
    sta z:$A8
    bra @loc_D04E5D
@loc_D04DEC:
    lda #$09
    sec
    sbc z:$9D
    sta z:$AC
    lda a:$00ED
    bmi @loc_D04DFA
    lsr z:$AC
@loc_D04DFA:
    lda a:$E177,y
    sta z:$CC
    ldy z:$CC
    lda a:$E1D8,y
    sta z:$9E
    clc
    adc z:$AC
    sta z:$A8
    cmp #$64
    bcc @loc_D04E5D
    lda #$08
    cmp z:$9D
    bne @loc_D04E1C
    lda #$63
    sta z:$A8
    jmp @loc_D04E5D
@loc_D04E1C:
    stz z:$A8
    inc z:$9D
    ldy z:$83
    lda a:$E177,y
    bit #$01
    bne @loc_D04E39
    lsr a
    sta z:$CC
    ldy z:$CC
    lda a:$E1C4,y
    clc
    adc #$10
    sta a:$E1C4,y
    bra @loc_D04E45
@loc_D04E39:
    lsr a
    sta z:$CC
    ldy z:$CC
    lda a:$E1C4,y
    inc a
    sta a:$E1C4,y
@loc_D04E45:
    lda z:$A8
    pha
    phx
    phy
    ldx z:$83
    jsl sub_C05B75
    lda #$CF
    jsl sub_C03989
    ply
    sty z:$CC
    plx
    pla
    sta z:$A8
@loc_D04E5D:
    ldy z:$83
    lda a:$E177,y
    sta z:$CC
    ldy z:$CC
    lda z:$A8
    sta a:$E1D8,y
    ldy z:$83
    rtl

sub_D04E6E:
    lda a:$E1FB,y
    bmi @loc_D04E7E
    lda a:$E1C4,y
    sta z:$9D
    lda a:$E1D8,y
    sta z:$9E
    rts
@loc_D04E7E:
    ldy z:$83
    sty z:$CC
    lda a:$E177,y
    sta z:$CC
    ldy z:$CC
    lda a:$E1D8,y
    sta z:$9E
    lsr z:$CC
    php
    ldy z:$CC
    lda a:$E1C4,y
    sta z:$D0
    plp
    bcs @loc_D04EA3
    lsr z:$D0
    lsr z:$D0
    lsr z:$D0
    lsr z:$D0
@loc_D04EA3:
    lda z:$D0
    .a8
    and #$0F
    sta z:$9D
    ldy z:$83
    rts

sub_D04EAC:
    lda a:$E1FB,x
    .a8
    bit #$C0
    bne @loc_D04EB9
@loc_D04EB3:
    lda z:$9D
    sta a:$E171,x
    rts
@loc_D04EB9:
    lda z:$9D
    cmp #$08
    bne @loc_D04ECC
    jsl sub_C0389C
    lsr a
    inc a
    cmp z:$9E
    bcc @loc_D04EB3
    lda z:$9D
    dec a
@loc_D04ECC:
    sta a:$E171,x
    rts
