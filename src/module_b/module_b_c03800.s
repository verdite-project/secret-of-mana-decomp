; module_b/module_b_c03800.s
; C0:3800-C0:47DD
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export sub_C03800, sub_C03803, sub_C03806, sub_C03809, sub_C0380C, sub_C0380F, sub_C03812
.export sub_C03815, sub_C03818, sub_C0381B, sub_C0381E, sub_C03821, sub_C03824, sub_C03827
.export sub_C0382A, sub_C0382D, sub_C0383C, sub_C0383F, sub_C03842, sub_C03845, sub_C03848
.export sub_C0384B, sub_C0384E, sub_C03851, sub_C03854, sub_C03857, sub_C0385A, sub_C03884
.export sub_C0389C, sub_C038A0, sub_C0395E, sub_C03989, sub_C039CF, sub_C03F28, sub_C03F69
.export sub_C04518, sub_C04530, sub_C0457C, sub_C0464F

sub_C03800:
    jmp sub_C03872

sub_C03803:
    jmp sub_C03862

sub_C03806:
    jmp sub_C0385E

sub_C03809:
    jmp sub_C04C28

sub_C0380C:
    jmp sub_C0386E

sub_C0380F:
    jmp sub_C05BCA

sub_C03812:
    jmp sub_C054E7

sub_C03815:
    jmp sub_C03A79

sub_C03818:
    jmp sub_C05745

sub_C0381B:
    jmp sub_C0385D

sub_C0381E:
    jmp sub_C04530

sub_C03821:
    jmp sub_C04D72

sub_C03824:
    jmp sub_C0457C

sub_C03827:
    jmp sub_C055EC

sub_C0382A:
    jmp sub_C0385D

sub_C0382D:
    jmp sub_C038CE

sub_C03830:
    jmp sub_C0385D

sub_C03833:
    jmp sub_C0385D

sub_C03836:
    jmp sub_C0385D

sub_C03839:
    jmp sub_C0385D

sub_C0383C:
    jmp sub_C03866

sub_C0383F:
    jmp sub_C039CF

sub_C03842:
    jmp sub_C04CB8

sub_C03845:
    jmp sub_C057C9

sub_C03848:
    jmp sub_C05D46

sub_C0384B:
    jmp sub_C0419C

sub_C0384E:
    jmp sub_C0386A

sub_C03851:
    jmp sub_C0385D

sub_C03854:
    jmp sub_C045D6

sub_C03857:
    jmp sub_C04177

sub_C0385A:
    jmp sub_C03E35

sub_C0385D:
    rtl

sub_C0385E:
    jml sub_C03F94

sub_C03862:
    jml sub_D04D9E

sub_C03866:
    jml sub_D04C82

sub_C0386A:
    jml sub_C8E0B0

sub_C0386E:
    jml sub_C8E1ED

sub_C03872:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    lda #$0300
    tcd
    sep #$20
    .a8
    jsr sub_C038A0
    plp
    plb
    pld
    rtl

sub_C03884:
    jsr sub_C03888
    rtl

sub_C03888:
    sta f:WRMPYA
    jsr sub_C038A0
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    rts

sub_C0389C:
    jsr sub_C038A0
    rtl

sub_C038A0:
    phx
    phy
    php
    sep #$10
    .i8
    ldx a:$03F0
    lda a:$03F1,x
    sta z:$CC
    dex
    bpl @loc_C038B2
    ldx #$0E
@loc_C038B2:
    lda a:$03F1,x
    clc
    adc z:$CC
    sta a:$03F1,x
    xba
    inc a:$03F0
    .a8
    lda #$0F
    cmp a:$03F0
    bne @loc_C038C9
    stz a:$03F0
@loc_C038C9:
    xba
    plp
    ply
    plx
    rts

sub_C038CE:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    pha
    lda #$0300
    tcd
    lda #$0000
    ldx #$0000
    ldy #$0010
@loc_C038E1:
    sta a:$0380,x
    sta a:$03A0,x
    sta a:$03C0,x
    sta a:$03E0,x
    inx
    inx
    dey
    bne @loc_C038E1
    ldx #$FE00
    ldy #$0063
@loc_C038F8:
    sta a:$0000,x
    inx
    inx
    dey
    bne @loc_C038F8
    pla
    sta z:$B4
    bne @loc_C03908
    lda #$7524
@loc_C03908:
    sta z:$B4
@loc_C0390A:
    ldx #$03F1
    sep #$20
    .a8
    lda #$0F
    sta z:$B2
@loc_C03913:
    rep #$20
    .a16
    lda z:$B4
    and #$4001
    beq @loc_C0392B
    eor #$4001
    beq @loc_C0392B
    lda z:$B4
    ora #$8000
    lsr a
    sta z:$B4
    bra @loc_C03930
@loc_C0392B:
    lda z:$B4
    lsr a
    sta z:$B4
@loc_C03930:
    bit #$0001
    beq @loc_C03913
    lsr a
    sep #$20
    .a8
    sta a:$0000,x
    inx
    dec z:$B2
    bne @loc_C03913
    sep #$20
    ldx #$03F1
    lda #$0F
    sta z:$B2
    lda #$00
@loc_C0394B:
    ora a:$0000,x
    inx
    dec z:$B2
    bne @loc_C0394B
    cmp #$FF
    bne @loc_C0390A
    stz a:$03F0
    plp
    plb
    pld
    rtl

sub_C0395E:
    jsr sub_C03962
    rtl

sub_C03962:
    rep #$30
    .a16
    .i16
    lda #$0300
    tcd
    txa
    and #$1FFF
    sta z:$83
    tya
    and #$1FFF
    sta z:$85
    sep #$20
    .a8
    lda z:$84
    lsr a
    sta z:$82
    lda z:$86
    lsr a
    sta z:$81
    lda #$7E
    pha
    plb
    ldx z:$85
    ldy z:$83
    rts

sub_C03989:
    jsr sub_C0398D
    rtl

sub_C0398D:
    sta a:soundOperands
    .a8
    lda #$02
    sta a:soundCommand
    lda #$0F
    sta a:soundOperands+1
    lda #$00
    sta a:soundOperands+2
    jsl Sound_Command
    rts

sub_C039A4:
    lda z:$D2
    .a8
    cmp #$98
    rep #$20
    .a16
    bcc @loc_C039CC
    beq @loc_C039B0
    bcs @loc_C039BF
@loc_C039B0:
    lda #$967F
    cmp z:$D0
    bcs @loc_C039CC
    lda #$967F
    sta z:$D0
    sep #$20
    .a8
    rts
@loc_C039BF:
    sep #$20
    lda #$98
    sta z:$D2
    rep #$20
    .a16
    lda #$967F
    sta z:$D0
@loc_C039CC:
    sep #$20
    .a8
    rts

sub_C039CF:
    phd
    phb
    php
    rep #$10
    .i16
    sep #$20
    .a8
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    pha
    lda #$0300
    tcd
    pla
    cpx #$0037
    beq @loc_C03A0D
    clc
    adc a:$CC6A
    sta z:$D0
    sep #$20
    .a8
    lda #$00
    adc a:$CC6C
    sta z:$D2
    jsr sub_C039A4
    rep #$20
    .a16
    lda z:$D0
    sta a:$CC6A
    sep #$20
    .a8
    lda z:$D2
    sta a:$CC6C
    plp
    plb
    pld
    rtl
@loc_C03A0D:
    sta z:$AE
    lda a:$CC6A
    sec
    sbc z:$AE
    sta z:$A6
    sep #$20
    lda a:$CC6C
    sbc #$00
    bcs @loc_C03A29
    lda #$01
    sta a:$CF0F
    lda #$FF
    bra @loc_C03A36
@loc_C03A29:
    sta a:$CC6C
    lda z:$A6
    sta a:$CC6A
    lda z:$A7
    sta a:$CC6B
@loc_C03A36:
    plp
    plb
    pld
    rtl

loc_C03A3A:
    .a16
    lda #$0300
    tcd
    txa
    and #$1FFF
    sta z:$85
    tax
    sep #$20
    .a8
    xba
    lsr a
    sta z:$81
    lda a:controllerCharMask
    bne @loc_C03A64
    lda a:controllerCharMask+1
    bne @loc_C03A64
    lda a:controllerCharMask+2
    bne @loc_C03A64
    lda #$81
    sta a:controllerCharMask
    lda #$01
    sta a:$E02C
@loc_C03A64:
    jsl sub_C8E301
    jsr sub_C03E80
    lda a:$E1FA,x
    beq @loc_C03A76
    stz a:$E1FA,x
    tax
    lda #$04
@loc_C03A76:
    jmp loc_C03B08

sub_C03A79:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    and #$00FF
    cmp #$00FF
    beq loc_C03A3A
    lda #$0300
    tcd
    stz z:$96
    txa
    and #$1FFF
    sta z:$85
    tax
    sep #$20
    .a8
    xba
    lsr a
    sta z:$81
    lda a:$E060,x
    cmp #$20
    bne @loc_C03AAD
    inc a:$E1FC,x
    lda a:$E1FC,x
    cmp #$40
    bne @loc_C03AB0
    stz a:$E060,x
@loc_C03AAD:
    stz a:$E1FC,x
@loc_C03AB0:
    lda a:$E1F8,x
    beq @loc_C03AC1
    dec a:$E1F8,x
    bne @loc_C03ABD
    stz a:$E059,x
@loc_C03ABD:
    lda #$00
    bra loc_C03B08
@loc_C03AC1:
    lda a:$E1FB,x
    bit #$36
    beq loc_C03B16

loc_C03AC8:
    .a8
    bit #$02
    beq @loc_C03AE6
    lda a:$E060,x
    cmp #$40
    beq @loc_C03AD7
    bit #$E0
    bne @loc_C03AE6
@loc_C03AD7:
    lda a:$E1FB,x
    and #$FD
    sta a:$E1FB,x
@loc_C03ADF:
    rep #$20
    .a16
    lda #$0002
    bra loc_C03B08
@loc_C03AE6:
    lda a:$E1F0,x
    bmi @loc_C03AFE
    asl a
    xba
    .a8
    lda #$00
    tay
    lda a:$E180,y
    cmp #$EA
    bne @loc_C03AFE
    lda a:$E000,y
    beq @loc_C03AFE
    bra @loc_C03ADF
@loc_C03AFE:
    lda a:$E1FB,x
    and #$FB
    sta a:$E1FB,x
    lda #$00

loc_C03B08:
    sep #$20
    .a8
    cmp #$00
    bne @loc_C03B12
    plp
    plb
    pld
    rtl
@loc_C03B12:
    plp
    plb
    pld
    rtl

loc_C03B16:
    jsr sub_C03DDC
    lda a:$E190,x
    bpl @loc_C03B21
    jsr sub_C03F2C
@loc_C03B21:
    jsl sub_C8E301
    jsl sub_C04F7B
    jsr sub_C03C19
    ldx z:$85
    jsl sub_C8E301
    jsr sub_C04004
    sep #$20
    .a8
    jsr sub_C03F08
    lda a:$E1FB,x
    bit #$02
    beq @loc_C03B44
    jmp loc_C03AC8
@loc_C03B44:
    lda a:$E060,x
    cmp #$40
    beq @loc_C03B52
    bit #$E0
    beq @loc_C03B52
    jmp @loc_C03C05
@loc_C03B52:
    rep #$20
    .a16
    lda a:$E190,x
    eor a:$E19E,x
    bit #$D760
    sep #$20
    .a8
    bne @loc_C03BA1
    lda a:$E1E5,x
    bmi @loc_C03B8A
    rep #$20
    .a16
    lda a:$E19E,x
    ora a:$E190,x
    bit #$C570
    sep #$20
    .a8
    beq @loc_C03B7C
    lda #$FF
    sta a:$E1E5,x
    bra @loc_C03B8A
@loc_C03B7C:
    lda a:$E1E5,x
    xba
    lda #$FF
    sta a:$E1E5,x
    lda #$02
    jmp loc_C03B08
@loc_C03B8A:
    lda a:$E175,x
    beq @loc_C03BA1
    lda #$00
    xba
    ldy a:$E17B,x
    lda a:$E175,x
    stz a:$E175,x
    tax
    lda #$01
    jmp loc_C03B08
@loc_C03BA1:
    rep #$20
    .a16
    lda a:$E19E,x
    bit #$4560
    sep #$20
    .a8
    bne @loc_C03BF4
    lda a:$E1B1,x
    bit #$08
    beq @loc_C03BCC
    and #$F7
    sta a:$E1B1,x
    lda a:$E191,x
    rep #$20
    .a16
    bmi @loc_C03BC6
    lda #$2B02
    jmp loc_C03B08
@loc_C03BC6:
    lda #$2F02
    jmp loc_C03B08
@loc_C03BCC:
    lda a:$E1B1,x
    .a8
    bit #$01
    beq @loc_C03BF4
    and #$FE
    sta a:$E1B1,x
    lda a:$E190,x
    bit #$10
    beq @loc_C03BF4
    lda a:$E1FB,x
    bit #$81
    rep #$20
    .a16
    beq @loc_C03BEE
    lda #$0F02
    jmp loc_C03B08
@loc_C03BEE:
    lda #$0A02
    jmp loc_C03B08
@loc_C03BF4:
    jsr sub_C03E80
    lda a:$E1FA,x
    beq @loc_C03C05
    stz a:$E1FA,x
    tax
    .a8
    lda #$04
    jmp loc_C03B08
@loc_C03C05:
    lda a:$E1FB,x
    bpl @loc_C03C14
    lda #$40
    trb z:$80
    beq @loc_C03C14
    lda #$03
    bra @loc_C03C16
@loc_C03C14:
    lda #$00
@loc_C03C16:
    jmp loc_C03B08

sub_C03C19:
    dec a:$E1B9,x
    bne @loc_C03C35
    lda a:$E191,x
    bpl @loc_C03C35
    lda a:$E1FB,x
    bpl @loc_C03C35
    .a8
    lda #$04
    ora a:$E1FA,x
    sta a:$E1FA,x
    lda #$F1
    sta a:$E1E3,x
@loc_C03C35:
    jsr sub_C03CA5
    lda a:$E1B9,x
    and #$03
    bne @loc_C03C87
    jsr sub_C03D1C
    jsr sub_C03D31
    jsr sub_C03D4D
    jsr sub_C03D5F
    jsr sub_C03D91
    lda z:$81
    bne @loc_C03C6C
    lda a:$CC79
    beq @loc_C03C5F
    dec a:$CC79
    bne @loc_C03C5F
    jsr sub_C03C88
@loc_C03C5F:
    lda a:$CC78
    beq @loc_C03C6C
    dec a:$CC78
    bne @loc_C03C6C
    jsr sub_C03C88
@loc_C03C6C:
    lda a:$E1B1,x
    bit #$04
    beq @loc_C03C87
    and #$FB
    sta a:$E1B1,x
    rep #$20
    .a16
    lda a:$E190,x
    sep #$20
    .a8
    beq @loc_C03C87
    jsl sub_C058AF
    ldx z:$85
@loc_C03C87:
    rts

sub_C03C88:
    lda a:$CC77
    sta a:$E1E8
    jsl sub_C8E5FB
    lda a:$E1FA,x
    .a8
    ora #$04
    sta a:$E1FA,x
    jsl sub_C04530
    jsl sub_C058B9
    ldx z:$85
    rts

sub_C03CA5:
    lda a:$E190,x
    .a8
    bit #$03
    beq @loc_C03CDD
    dec a:$E1B4,x
    bne @loc_C03CDC
    lda a:$E175,x
    beq @loc_C03CBA
    inc a:$E1B4,x
    rts
@loc_C03CBA:
    lda a:$E190,x
    and #$FC
    sta a:$E190,x
    ldy a:$E182,x
    bne @loc_C03CDC
    lda a:$E1FB,x
    bpl @loc_C03CD7
@loc_C03CCC:
    lda #$2F
    sta a:$E1E5,x
    lda z:$80
    ora #$40
    sta z:$80
@loc_C03CD7:
    lda #$80
    sta a:$E191,x
@loc_C03CDC:
    rts
@loc_C03CDD:
    lda a:$E1FB,x
    bpl @loc_C03CED
    lda a:$E191,x
    bmi @loc_C03CDC
    ldy a:$E182,x
    beq @loc_C03CCC
    rts
@loc_C03CED:
    lda a:$E191,x
    bmi @loc_C03CDC
    ldy a:$E182,x
    bne @loc_C03CDC
    lda #$80
    sta a:$E191,x
    lda a:$E1FA,x
    ora #$02
    sta a:$E1FA,x
    rep #$20
    .a16
    lda #$0000
    sta a:$E1EE,x
    sta a:$E19E,x
    lda a:$E190,x
    and #$8003
    sta a:$E190,x
    jsr sub_C04203
    rts

sub_C03D1C:
    lda a:$E190,x
    .a8
    bit #$7E
    beq @loc_C03D30
    dec a:$E1B2,x
    bne @loc_C03D30
    lda a:$E190,x
    and #$83
    sta a:$E190,x
@loc_C03D30:
    rts

sub_C03D31:
    rep #$20
    .a16
    lda a:$E190,x
    bit #$0180
    sep #$20
    .a8
    beq @loc_C03D4C
    dec a:$E1B3,x
    bne @loc_C03D4C
    rep #$20
    .a16
    and #$FE7F
    sta a:$E190,x
    sep #$20
    .a8
@loc_C03D4C:
    rts

sub_C03D4D:
    lda a:$E191,x
    .a8
    bit #$18
    beq @loc_C03D5E
    dec a:$E1B5,x
    bne @loc_C03D5E
    and #$E7
    sta a:$E191,x
@loc_C03D5E:
    rts

sub_C03D5F:
    lda a:$E191,x
    .a8
    bit #$60
    beq @loc_C03D85
    dec a:$E1B6,x
    beq @loc_C03D86
    lda z:$80
    ora #$40
    sta z:$80
    rep #$20
    .a16
    lda a:$E182,x
    beq @loc_C03D86
    dec a
    beq @loc_C03D86
    sta a:$E182,x
    sep #$20
    .a8
    lda #$39
    jsr sub_C0398D
@loc_C03D85:
    rts
@loc_C03D86:
    sep #$20
    lda a:$E191,x
    and #$9F
    sta a:$E191,x
    rts

sub_C03D91:
    lda a:$E1B0,x
    php
    .a8
    bit #$03
    beq @loc_C03DA3
    dec a:$E1BC,x
    bne @loc_C03DA3
    and #$FC
    sta a:$E1B0,x
@loc_C03DA3:
    bit #$0C
    beq @loc_C03DB1
    dec a:$E1BB,x
    bne @loc_C03DB1
    and #$F3
    sta a:$E1B0,x
@loc_C03DB1:
    bit #$30
    beq @loc_C03DBF
    dec a:$E1BA,x
    bne @loc_C03DBF
    and #$CF
    sta a:$E1B0,x
@loc_C03DBF:
    bit #$C0
    beq @loc_C03DCD
    dec a:$E1B7,x
    bne @loc_C03DCD
    and #$3F
    sta a:$E1B0,x
@loc_C03DCD:
    plp
    beq @loc_C03DDB
    lda a:$E1B0,x
    bne @loc_C03DDB
    jsl sub_C058B9
    ldx z:$85
@loc_C03DDB:
    rts

sub_C03DDC:
    lda a:$E1B1,x
    .a8
    bit #$20
    beq @loc_C03E34
    lda #$00
    xba
    lda z:$81
    asl a
    asl a
    tay
    rep #$20
    .a16
    lda a:$FF86,y
    clc
    adc #$000C
    sta z:$A4
    sec
    sbc #$0018
    sta z:$A6
    lda a:$FF88,y
    clc
    adc #$000C
    sta z:$A8
    sec
    sbc #$0018
    sta z:$AA
    lda a:$E002,x
    cmp z:$A4
    bcs @loc_C03E23
    cmp z:$A6
    bcc @loc_C03E23
    lda a:$E004,x
    cmp z:$A8
    bcs @loc_C03E23
    cmp z:$AA
    bcc @loc_C03E23
    bra @loc_C03E30
@loc_C03E23:
    sep #$20
    .a8
    stz a:$CF03
    lda a:$E1B1,x
    and #$DF
    sta a:$E1B1,x
@loc_C03E30:
    sep #$20
    ldx z:$85
@loc_C03E34:
    rts

sub_C03E35:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    lda #$0300
    tcd
    sep #$20
    .a8
    xba
    lda a:controllerCharMask
    bmi @loc_C03E53
    lda a:controllerCharMask+1
    bmi @loc_C03E53
    lda a:controllerCharMask+2
    bmi @loc_C03E53
    jmp @loc_C03E7C
@loc_C03E53:
    and #$0F
    dec a
    cmp #$03
    bne @loc_C03E5B
    dec a
@loc_C03E5B:
    sta z:$A4
    asl a
    xba
    tax
    xba
    lda a:$E1B1,x
    ora #$20
    sta a:$E1B1,x
    lda z:$A4
    asl a
    asl a
    tay
    rep #$20
    .a16
    lda a:$E002,x
    sta a:$FF86,y
    lda a:$E004,x
    sta a:$FF88,y
@loc_C03E7C:
    plp
    plb
    pld
    rtl

sub_C03E80:
    sep #$20
    .a8
    lda a:$E1FA,x
    bit #$05
    beq @loc_C03E90
    stz a:$E19D,x
    jsl sub_C04530
@loc_C03E90:
    lda a:$E1FA,x
    bit #$02
    beq @loc_C03F02
    lda a:$E1FB,x
    bit #$40
    bne @loc_C03F02
    rep #$20
    .a16
    lda a:$E190,x
    eor a:$E19E,x
    tay
    bpl @loc_C03EB7
    lda a:$E1FA,x
    bpl @loc_C03EB7
    lda a:$E1B1,x
    ora #$0008
    sta a:$E1B1,x
@loc_C03EB7:
    tya
    and a:$E190,x
    sta z:$AC
    bit #$4160
    beq @loc_C03ECB
    lda a:$E1FB,x
    ora #$0002
    sta a:$E1FB,x
@loc_C03ECB:
    lda a:$E02C,x
    bit #$000F
    bne @loc_C03EE6
    lda z:$AC
    bit #$5760
    beq @loc_C03EF7
    sep #$20
    .a8
    lda a:$E1FB,x
    ora #$08
    sta a:$E1FB,x
    bra @loc_C03EF7
@loc_C03EE6:
    lda z:$AC
    .a16
    bit #$4160
    beq @loc_C03EF7
    sep #$20
    .a8
    lda a:$E1FB,x
    ora #$08
    sta a:$E1FB,x
@loc_C03EF7:
    rep #$20
    .a16
    lda a:$E190,x
    sta a:$E19E,x
    sep #$20
    .a8
    rts
@loc_C03F02:
    sep #$20
    .i16
    ldy #$0000
    rts

sub_C03F08:
    lda a:$E1FB,x
    .a8
    bit #$08
    beq @loc_C03F24
    and #$F7
    sta a:$E1FB,x
    lda a:$E1FB,x
    php
    lda #$01
    plp
    bmi @loc_C03F1E
    inc a
@loc_C03F1E:
    jsl sub_C10024
    ldx z:$85
@loc_C03F24:
    sep #$20
    rts

sub_C03F27:
    rts

sub_C03F28:
    jsr sub_C03F2C
    rtl

sub_C03F2C:
    lda a:$CC6D
    sta a:$00EE
    lda a:$CC6E
    sta a:$00EF
    lda a:$CC6F
    sta a:$00F0
    stz z:$B4
    .a8
    lda #$04
    sta z:$B5
    lda #$00
    xba
@loc_C03F47:
    ldy z:$B4
    lda a:$E190,y
    bpl @loc_C03F62
    lda a:$E02C,y
    beq @loc_C03F62
    dec a
    cmp #$03
    bne @loc_C03F59
    dec a
@loc_C03F59:
    tay
    lda a:$00EE,y
    eor #$03
    sta a:$00EE,y
@loc_C03F62:
    dec z:$B5
    dec z:$B5
    bpl @loc_C03F47
    rts

sub_C03F69:
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    tax
    lda #$0000
    sep #$20
    .a8
    lda f:data_D02ADF,x
    ldx z:$83
    sta z:$A4
    lda a:$E186,x
    sec
    sbc z:$A4
    bpl @loc_C03F8C
    lda #$FF
    bra sub_C04000
@loc_C03F8C:
    jsl sub_C05AFD
    lda #$00
    bra sub_C04000

sub_C03F94:
    phd
    phb
    php
    jsl sub_C0395E
    .a8
    lda #$00
    sta a:$E1F8,x
    sta a:$E1F8,y
    lda a:$E1FB,y
    bit #$10
    beq @loc_C03FBE
    lda a:$E170,x
    sta a:$E181,y
    rep #$20
    .a16
    lda a:$E03E,y
    and #$0FFF
    jsl sub_C18000
    bra sub_C04000
@loc_C03FBE:
    ldx z:$85
    lda a:$E170,x
    .a8
    cmp #$20
    beq @loc_C03FCD
    cmp #$23
    beq @loc_C03FCD
    bra sub_C04000
@loc_C03FCD:
    lda a:$CC79
    bne @loc_C03FD4
    bra sub_C04000
@loc_C03FD4:
    lda a:$CC78
    bne @loc_C03FDB
    bra sub_C04000
@loc_C03FDB:
    .i16
    ldx #$0000
    lda a:$E1E8
    cmp #$11
    beq @loc_C03FEA
    sta a:$CC77
    lda #$11
@loc_C03FEA:
    sta a:$E1E8
    jsl sub_C8E5FB
    jsl sub_C04530
    rep #$20
    .a16
    lda #$0008
    jsl sub_C18000
    bra sub_C04000

sub_C04000:
    plp
    plb
    pld
    rtl

sub_C04004:
    lda a:$E1E5,x
    bpl @loc_C0401A
    lda a:$E175,x
    bne @loc_C0401A
    lda a:$E060,x
    .a8
    bit #$E0
    bne @loc_C0401A
    lda a:$E191,x
    bpl @loc_C0401B
@loc_C0401A:
    rts
@loc_C0401B:
    rep #$20
    .a16
    lda a:$E1F3,x
    beq @loc_C04053
    lda #$03E7
    cmp a:$E1F3,x
    bcs @loc_C0402D
    sta a:$E1F3,x
@loc_C0402D:
    lda a:$E1F3,x
    clc
    adc a:$E182,x
    cmp a:$E184,x
    bcc @loc_C0403C
    lda a:$E184,x
@loc_C0403C:
    sta a:$E182,x
    lda a:$E1F3,x
    sta a:$E17B,x
    stz a:$E1F3,x
    sep #$20
    .a8
    jsr sub_C04F4F
    lda #$D8
    sta a:$E175,x
    rts
@loc_C04053:
    rep #$20
    .a16
    lda a:$E1F1,x
    bne @loc_C0405D
    jmp @loc_C040DE
@loc_C0405D:
    lda #$03E7
    cmp a:$E1F1,x
    bcs @loc_C04068
    sta a:$E1F1,x
@loc_C04068:
    lda a:$E1B0,x
    bit #$1000
    beq @loc_C040AB
    sep #$20
    .a8
    lda a:$E1F0,x
    bmi @loc_C040AB
    lda a:$E1AF,x
    pha
    lda #$2F
    sta a:$E1AF,x
    jsr sub_C04157
    pla
    sta a:$E1AF,x
    rep #$20
    .a16
    lda a:$E1BD,x
    sec
    sbc a:$E1F1,x
    bcs @loc_C04095
    lda #$0000
@loc_C04095:
    sta a:$E1BD,x
    bne @loc_C040A3
    lda #$EFFF
    and a:$E1B0,x
    sta a:$E1B0,x
@loc_C040A3:
    rep #$20
    stz a:$E1F1,x
    sep #$20
    .a8
    rts
@loc_C040AB:
    sep #$20
    jsr sub_C04157
    rep #$20
    .a16
    lda a:$E182,x
    sec
    sbc a:$E1F1,x
    bcs @loc_C040BE
    lda #$0000
@loc_C040BE:
    sta a:$E182,x
    bne @loc_C040C6
    jsr sub_C04203
@loc_C040C6:
    rep #$20
    lda a:$E1F1,x
    sta a:$E17B,x
    sta z:$89
    stz a:$E1F1,x
    sep #$20
    .a8
    jsr sub_C04EBC
    lda #$D0
    sta a:$E175,x
    rts
@loc_C040DE:
    sep #$20
    lda a:$E1F6,x
    beq @loc_C0411C
    lda #$63
    cmp a:$E1F6,x
    bcs @loc_C040EF
    sta a:$E1F6,x
@loc_C040EF:
    lda a:$E1F6,x
    clc
    adc a:$E186,x
    bcc @loc_C040FA
    lda #$63
@loc_C040FA:
    cmp a:$E187,x
    bcc @loc_C04102
    lda a:$E187,x
@loc_C04102:
    sta a:$E186,x
    lda a:$E1F6,x
    sta a:$E17B,x
    stz a:$E17C,x
    stz a:$E1F6,x
    sep #$20
    jsr sub_C04F4F
    lda #$E8
    sta a:$E175,x
    rts
@loc_C0411C:
    lda a:$E1F5,x
    beq @loc_C04156
    lda #$63
    cmp a:$E1F5,x
    bcs @loc_C0412B
    sta a:$E1F5,x
@loc_C0412B:
    lda a:$E1F5,x
    sta z:$A4
    lda a:$E186,x
    sec
    sbc z:$A4
    bcs @loc_C0413A
    lda #$00
@loc_C0413A:
    sta a:$E186,x
    lda a:$E1F5,x
    sta z:$89
    stz z:$8A
    sta a:$E17B,x
    stz a:$E17C,x
    stz a:$E1F5,x
    jsr sub_C04F1E
    lda #$E0
    sta a:$E175,x
    rts
@loc_C04156:
    rts

sub_C04157:
    .a8
    lda #$02
    sta a:soundCommand
    lda a:$E1AF,x
    sta a:soundOperands
    lda #$0F
    sta a:soundOperands+1
    lda a:$E020,x
    and #$F0
    bne @loc_C0416F
    inc a
@loc_C0416F:
    sta a:soundOperands+2
    jsl Sound_Command
    rts

sub_C04177:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    txy
    jsr sub_C03962
    jsl sub_C05D46
    ldx z:$85
    jsr sub_C04247
    lda z:$80
    .a8
    and #$7F
    sta z:$80
    stz a:$E059
    stz a:$E259
    stz a:$E459
    plp
    plb
    pld
    rtl

sub_C0419C:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    pha
    lda #$0300
    tcd
    pla
    and #$00FF
    sep #$20
    .a8
    sta f:WRMPYA
    lda #$63
    sta f:WRMPYB
    lda #$7E
    pha
    plb
    sty z:$A4
    rep #$20
    .a16
    txa
    sep #$20
    .a8
    tya
    lsr a
    tay
    lda #$00
    xba
    lda a:$E1C0,y
    sta z:$A6
    lda #$01
    bit z:$A4
    bne @loc_C041DA
    lsr z:$A6
    lsr z:$A6
    lsr z:$A6
    lsr z:$A6
@loc_C041DA:
    lda z:$A6
    and #$0F
    tax
    rep #$20
    .a16
    lda f:RDMPYL
    sta f:WRDIVL
    sep #$20
    .a8
    lda f:data_C043AC,x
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
    plp
    plb
    pld
    rtl

sub_C04203:
    sep #$20
    .a8
    stz a:$E1B1,x
    stz a:$E1B0,x
    jsr sub_C04315
    lda a:$E1FB,x
    bit #$40
    beq sub_C04247
    lda z:$80
    ora #$80
    sta z:$80
    rep #$20
    .a16
    lda a:$E190
    and #$8200
    sta a:$E190
    lda a:$E390
    and #$8200
    sta a:$E390
    lda a:$E590
    and #$8200
    sta a:$E590
    lda #$8000
    sta a:$E190,x
    sep #$20
    .a8
    jsl sub_C05D46
    ldx z:$85
    rts

sub_C04247:
    lda a:$E1EC,x
    .a8
    cmp #$03
    bcs @loc_C04260
    sta z:$82
    asl a
    sta z:$84
    ldy z:$83
    jsr sub_C04358
    jsr sub_C0445B
    jsr sub_C044F0
    ldx z:$85
@loc_C04260:
    lda a:$E1FB,x
    bit #$C1
    bne @loc_C042A3
    lda #$80
    sta a:$E191,x
    stz a:$E190,x
    lda a:$E1CA,x
    and #$1E
    lsr a
    clc
    adc #$F9
    sta a:$E180,x
    stz a:$E1E3,x
    lda a:$E1FA,x
    ora #$07
    sta a:$E1FA,x
    jsl sub_C8E301
    jsr sub_C038A0
    and #$3F
    inc a
    sta z:$A8
    lda a:$E1CE,x
    sta z:$A4
    bit #$40
    bne @loc_C042A4
    and #$3F
    cmp z:$A8
    bcs @loc_C042A4
    ldx z:$85
@loc_C042A3:
    rts
@loc_C042A4:
    lda z:$A4
    bpl @loc_C042AB
    dec a:$E182,x
@loc_C042AB:
    lda #$80
    sta a:$E1B1,x
    stz a:$E1B0,x
    lda a:$E1CF,x
    beq @loc_C042BB
    dec a
    bra @loc_C042FD
@loc_C042BB:
    lda #$03
    jsr sub_C03888
    sta z:$A4
    lda a:$E181,x
    cmp #$0A
    bcc @loc_C042F1
    lda #$02
    sta z:$A4
    lda a:$E181,x
    cmp #$0F
    bcc @loc_C042F1
    inc z:$A4
    cmp #$19
    bcc @loc_C042F1
    inc z:$A4
    cmp #$1E
    bcc @loc_C042F1
    inc z:$A4
    cmp #$24
    bcc @loc_C042F1
    inc z:$A4
    jsr sub_C038A0
    cmp #$20
    bcs @loc_C042F1
    inc z:$A4
@loc_C042F1:
    phx
    lda #$00
    xba
    lda z:$A4
    tax
    lda f:data_C0430D,x
    plx
@loc_C042FD:
    sta a:$E1C8,x
    lda a:$E1E7,x
    sta a:$E1CA,x
    stz a:$E181,x
    stz a:$E184,x
    rts

data_C0430D:
    .byte $02, $03, $04, $01, $05, $07, $06, $00

sub_C04315:
    stz z:$A6
    stz z:$A7
    .a8
    lda #$06
    sta z:$B2
@loc_C0431D:
    ldy z:$A6
    lda z:$81
    cmp a:$E1AC,y
    bne @loc_C0432B
    lda #$FF
    sta a:$E1AC,y
@loc_C0432B:
    lda z:$81
    cmp a:$E1AD,y
    bne @loc_C04337
    lda #$FF
    sta a:$E1AD,y
@loc_C04337:
    lda z:$81
    cmp a:$E1EC,y
    bne @loc_C04343
    lda #$0F
    sta a:$E1EC,y
@loc_C04343:
    lda z:$81
    cmp a:$E1F0,y
    bne @loc_C0434F
    lda #$FF
    sta a:$E1EC,y
@loc_C0434F:
    inc z:$A7
    inc z:$A7
    dec z:$B2
    bne @loc_C0431D
    rts

sub_C04358:
    .a8
    lda #$09
    sec
    sbc a:$E19C,y
    sta z:$A6
    lda a:$E181,x
    cmp a:$E181,y
    bcs @loc_C0436A
    lsr z:$A6
@loc_C0436A:
    lda a:$E1F0,x
    bpl @loc_C04370
    rts
@loc_C04370:
    bne @loc_C04384
    jsr sub_C043B7
    lsr z:$A6
    .i16
    ldy #$0200
    jsr sub_C043B7
    ldy #$0400
    jsr sub_C043B7
    rts
@loc_C04384:
    cmp #$02
    beq @loc_C0439A
    jsr sub_C043B7
    lsr z:$A6
    ldy #$0000
    jsr sub_C043B7
    ldy #$0400
    jsr sub_C043B7
    rts
@loc_C0439A:
    jsr sub_C043B7
    lsr z:$A6
    ldy #$0000
    jsr sub_C043B7
    ldy #$0200
    jsr sub_C043B7
    rts

data_C043AC:
    .byte $63, $63, $63, $63, $63, $63, $63, $63, $63, $63, $63

sub_C043B7:
    lda a:$E000,y
    .a8
    cmp #$01
    beq @loc_C043BF
    rts
@loc_C043BF:
    lda a:$E191,y
    bpl @loc_C043C5
    rts
@loc_C043C5:
    rep #$20
    .a16
    lda a:$E19C,y
    and #$00FF
    tax
    sep #$20
    .a8
    lda f:data_C043AC,x
    sta z:$D8
    lda a:$E1E4,y
    tax
    lda a:$CFB0,x
    inc a
    sta z:$B0
    sty z:$CC
    sty z:$D4
    lda a:$E19C,y
    cmp z:$B0
    bne @loc_C043F0
    stz z:$D0
    jmp sub_C0444A
@loc_C043F0:
    lda a:$E1E4,y
    sta z:$D4
    ldy z:$D4
    lda a:$E1D0,y
    clc
    adc z:$A6
    sta z:$D0
    ldy z:$CC
    lda z:$D0
    cmp z:$D8
    bcc sub_C0444A
    lda a:$E19C,y
    cmp #$08
    bne @loc_C04414
    lda z:$D8
    sta z:$D0
    bra sub_C0444A
@loc_C04414:
    stz z:$D0
    lda a:$E1E4,y
    sta z:$D8
    lsr a
    sta z:$D4
    ldy z:$D4
    lda z:$D8
    bit #$01
    bne @loc_C04431
    lda a:$E1C0,y
    clc
    adc #$10
    sta a:$E1C0,y
    bra @loc_C04438
@loc_C04431:
    lda a:$E1C0,y
    inc a
    sta a:$E1C0,y
@loc_C04438:
    jsr sub_C0444A
    ldx z:$CC
    jsl sub_C04530
    jsr sub_C05B40
    lda #$CE
    jsr sub_C0398D
    rts

sub_C0444A:
    ldy z:$CC
    lda a:$E1E4,y
    sta z:$D4
    ldy z:$D4
    lda z:$D0
    sta a:$E1D0,y
    rts

sub_C04459:
    rep #$10
    .i16

sub_C0445B:
    .a8
    lda #$04
    sta z:$84
@loc_C0445F:
    ldx z:$83
    lda a:$E000,x
    cmp #$01
    bne @loc_C0446F
    ldy a:$E182,x
    beq @loc_C0446F
    bra @loc_C04476
@loc_C0446F:
    dec z:$84
    dec z:$84
    bpl @loc_C0445F
    rts
@loc_C04476:
    ldy z:$85
    rep #$20
    .a16
    lda a:$E18D,y
    clc
    adc a:$E18D,x
    sta z:$D0
    sep #$20
    .a8
    lda #$00
    adc a:$E18F,x
    sta z:$D2
    jsr sub_C039A4
    rep #$20
    .a16
    lda z:$D0
    sta a:$E18D,x
    sep #$20
    .a8
    lda z:$D2
    sta a:$E18F,x
@loc_C0449D:
    lda a:$E181,x
    cmp #$62
    beq @loc_C044E4
    lda a:$E17F,x
    cmp a:$E18F,x
    beq @loc_C044AE
    bcs @loc_C044E4
@loc_C044AE:
    bcc @loc_C044BC
    rep #$20
    .a16
    lda a:$E17D,x
    cmp a:$E18D,x
    beq @loc_C044BC
    bcs @loc_C044E4
@loc_C044BC:
    sep #$20
    .a8
    lda a:$E181,x
    inc a
    sta a:$E181,x
    jsl sub_C04530
    jsr sub_C05B20
    lda #$AF
    jsr sub_C0398D
    rep #$20
    .a16
    lda a:$E184,x
    sta a:$E182,x
    sep #$20
    .a8
    lda z:$80
    ora #$40
    sta z:$80
    jmp @loc_C0449D
@loc_C044E4:
    sep #$20
    dec z:$84
    dec z:$84
    bmi @loc_C044EF
    jmp @loc_C0445F
@loc_C044EF:
    rts

sub_C044F0:
    ldx z:$85
    rep #$20
    .a16
    lda a:$E1C8,x
    clc
    adc a:$CC6A
    sta z:$D0
    sep #$20
    .a8
    lda #$00
    adc a:$CC6C
    sta z:$D2
    jsr sub_C039A4
    rep #$20
    .a16
    lda z:$D0
    sta a:$CC6A
    sep #$20
    .a8
    lda z:$D2
    sta a:$CC6C
    rts

sub_C04518:
    rep #$30
    .a16
    .i16
    lda #$0300
    tcd
    txa
    and #$1FFF
    sta z:$BD
    tax
    sep #$20
    .a8
    xba
    lsr a
    sta z:$BA
    lda #$7E
    pha
    plb
    rts

sub_C04530:
    phd
    phb
    php
    jsr sub_C04518
    jsr sub_C047DD
    lda a:$E1FB,x
    .a8
    bit #$20
    beq @loc_C04543
    jmp loc_C04576
@loc_C04543:
    lda a:$E1FB,x
    bmi @loc_C0454B
    jmp loc_C04597
@loc_C0454B:
    jsr sub_C0464F
    jsr sub_C04860
    jsr sub_C048E6
    jsr sub_C04B7D
    jsr sub_C04AFF
    jsr sub_C04BBE
    jsr sub_C049AA
    jsr sub_C04A0C
    jsr sub_C04A2D
    jsr sub_C04A75
    jsr sub_C04BF9
    phy
    .i16
    ldy #$100B
    lda [$C0],y
    ply
    sta a:$E1F7,x

loc_C04576:
    plp
    plb
    pld
    rtl

sub_C0457A:
    rep #$10
    .i16

sub_C0457C:
    phd
    phb
    php
    jsr sub_C04518
    jsr sub_C047DD
    lda a:$E1FB,x
    .a8
    bit #$30
    beq @loc_C0458F
    jmp loc_C04576
@loc_C0458F:
    lda a:$E1FA,x
    ora #$04
    sta a:$E1FA,x

loc_C04597:
    lda a:$E1FB,x
    .a8
    bit #$40
    bne loc_C045E6
    jsr sub_C048E6
    jsr sub_C0474F
    jsr sub_C04860
    jsr sub_C04AFF
    jsr sub_C04BBE
    jsr sub_C049AA
    phy
    .i16
    ldy #$1006
    lda [$C0],y
    ply
    sta a:$E196,x
    phy
    ldy #$100B
    lda [$C0],y
    ply
    sta a:$E1F7,x
    jsr sub_C04A53
    lda a:$E1AB,x
    ora #$12
    sta a:$E1AB,x
    jsr sub_C04BF9
    plp
    plb
    pld
    rtl

sub_C045D6:
    phd
    phb
    php
    sep #$20
    .a8
    pha
    jsr sub_C04518
    pla
    sta a:$E1E3,x
    sta a:$E1E8,x

loc_C045E6:
    jsr sub_C047DD
    jsr sub_C0474F
    jsr sub_C04860
    jsr sub_C04BBE
    jsr sub_C04A53
    lda a:$E1AB,x
    .a8
    ora #$12
    sta a:$E1AB,x
    txy
    lda a:$E1E3,x
    sta f:WRMPYA
    lda #$07
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    tax
    lda f:data_D0BDC5,x
    sta a:$E199,y
    lda f:Stats_SpecialAttacks,x
    sta a:$E194,y
    sep #$20
    .a8
    lda f:data_D0BDC3,x
    sta a:$E197,y
    lda f:data_D0BDC4,x
    clc
    adc a:$E188,y
    sta a:$E198,y
    lda f:data_D0BDC7,x
    sta a:$E1F7,y
    lda a:$E1C0,y
    sta a:$E19C,y
    sta a:$E19B,y
    tyx
    jsr sub_C04BF9
    plp
    plb
    pld
    rtl

sub_C0464F:
    lda a:$E1E7,x
    sec
    .a8
    sbc #$80
    rep #$20
    .a16
    and #$00FF
    tay
    lda #$0318
    sta z:$A4
    lda #$0000
@loc_C04663:
    dey
    bmi @loc_C0466B
    clc
    adc z:$A4
    bra @loc_C04663
@loc_C0466B:
    sta z:$B4
    lda a:$E181,x
    and #$00FF
    asl a
    asl a
    asl a
    clc
    adc z:$B4
    txy
    tax
    lda f:Stats_CharacterLevels,x
    sta a:$E184,y
    sep #$20
    .a8
    lda f:data_D04212,x
    sta a:$E187,y
    lda f:data_D04213,x
    sta a:$E188,y
    lda f:data_D04214,x
    sta a:$E189,y
    lda f:data_D04215,x
    sta a:$E18A,y
    lda f:data_D04216,x
    sta a:$E18B,y
    lda f:data_D04217,x
    sta a:$E18C,y
    lda a:$E181,y
    sta f:WRMPYA
    lda #$03
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    tax
    lda f:Stats_ExpToNextLevel,x
    sta a:$E17D,y
    sep #$20
    .a8
    lda f:data_D04B5A,x
    sta a:$E17F,y
    ldx z:$BD
    lda z:$BA
    inc a
    cmp #$03
    bne @loc_C046DF
    inc a
@loc_C046DF:
    sta z:$A4
    lda a:controllerCharMask
    and #$0F
    cmp z:$A4
    beq @loc_C046FE
    lda a:controllerCharMask+1
    and #$0F
    cmp z:$A4
    beq @loc_C046FE
    lda a:controllerCharMask+2
    and #$0F
    cmp z:$A4
    beq @loc_C046FE
    bra @loc_C046FF
@loc_C046FE:
    rts
@loc_C046FF:
    lda #$00
    xba
    lda z:$BA
    tay
    lda a:$CC7A,y
    tax
    lda f:data_C0473F,x
    sta z:$A4
    lda #$03
    sta z:$A6
    ldx z:$BD
@loc_C04715:
    lda z:$A4
    and #$03
    beq @loc_C04733
    cmp #$01
    bne @loc_C04724
    inc a:$E188,x
    bra @loc_C04733
@loc_C04724:
    cmp #$02
    bne @loc_C04730
    inc a:$E188,x
    inc a:$E188,x
    bra @loc_C04733
@loc_C04730:
    dec a:$E188,x
@loc_C04733:
    lsr z:$A4
    lsr z:$A4
    inx
    dec z:$A6
    bne @loc_C04715
    ldx z:$BD
    rts

data_C0473F:
    .byte $35, $04, $04, $17, $32, $00, $00, $23, $32, $00, $00, $23, $35, $04, $04, $17

sub_C0474F:
    lda a:$E1B1,x
    .a8
    and #$FD
    sta a:$E1B1,x
    lda a:$E191,x
    bit #$08
    beq @loc_C04765
    lda a:$E180,x
    bmi @loc_C04765
    bra @loc_C04768
@loc_C04765:
    lda a:$E1E7,x
@loc_C04768:
    sta f:WRMPYA
    lda #$1D
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    tax
    ldy z:$BD
    lda f:data_D01C04,x
    sta a:$E188,y
    lda f:data_D01C06,x
    sta a:$E18B,y
    lda f:data_D01C08,x
    sta a:$E1A4,y
    lda f:data_D01C0A,x
    sta a:$E1A6,y
    lda f:data_D01C0C,x
    sta a:$E1A8,y
    lda f:data_D01C0E,x
    sta a:$E192,y
    lda f:data_D01C09,x
    sta a:$E1A5,y
    lda f:data_D01C0C,x
    sta a:$E1A8,y
    lda f:data_D01C12,x
    sta a:$E1FD,y
    lda f:data_D01C14,x
    sta a:$E1AA,y
    lda f:data_D01C19,x
    and #$0001
    asl a
    ora a:$E1B1,y
    sta a:$E1B1,y
    lda f:data_D01C17,x
    sta a:$E1E8,y
    tyx
    sep #$20
    .a8
    rts
