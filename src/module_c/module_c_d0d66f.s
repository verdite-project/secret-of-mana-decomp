; module_c/module_c_d0d66f.s
; D0:D66F-D0:DEEC
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export sub_D0D66F, sub_D0D6BF, sub_D0D6C0, sub_D0D720, sub_D0D7E2, sub_D0D7FD, sub_D0D822
.export sub_D0D9B4, sub_D0D9BF, sub_D0DA60, sub_D0DB58, sub_D0DCBE, sub_D0DE29

sub_D0D66F:
    rep #$30
    .a16
    .i16
    lda #$1559
    sta a:$19D4
    ldx #$19D6
    lda a:$1803
    and #$0080
    beq @loc_D0D693
    rep #$20
    lda #$1359
    sta a:$19D4
    lda a:$1843
    and #$00FF
    jsr sub_D0D7B8
@loc_D0D693:
    rep #$20
    lda #$AAA7
    sta z:$00,x
    inx
    inx
    lda a:$1808
    and #$0001
    beq @loc_D0D6B1
    lda f:actors+902
    jsr sub_D0D787
    lda f:actors+903
    bra @loc_D0D6BC
@loc_D0D6B1:
    lda f:actors+1414
    jsr sub_D0D787
    lda f:actors+1415
@loc_D0D6BC:
    jsr sub_D0D7A9

sub_D0D6BF:
    rts

sub_D0D6C0:
    jsr sub_D0D9CE
    rep #$30
    .a16
    .i16
    lda #$1559
    sta a:$19D4
    ldx a:$1849
    lda f:actors+488,x
    pha
    lda f:actors+408,x
    ldx #$19D6
    jsr sub_D0D787
    phx
    jsl sub_C06BE2
    sep #$30
    .a8
    .i8
    tay
    ldx #$54
@loc_D0D6E7:
    lda f:$7ECC00,x
    inx
    cmp #$FF
    beq @loc_D0D6E7
    dey
    bpl @loc_D0D6E7
    dex
    rep #$10
    .i16
    jsl sub_D0D1FB
    ldx a:$1849
    sep #$20
    sta f:actors+488,x
    jsr sub_D0D9CE
    rep #$20
    .a16
    ldx a:$1849
    lda f:actors+408,x
    plx
    jsr sub_D0D7A9
    pla
    ldx a:$1849
    sep #$20
    .a8
    sta f:actors+488,x
    jmp sub_D0D9CE

sub_D0D720:
    jsl sub_D0C800
    rep #$30
    .a16
    .i16
    tya
    clc
    adc a:$1849
    sta a:$184B
    stx a:$184D
    lda #$1559
    sta a:$19D4
    ldx a:$184B
    lda f:actors+384,x
    jsr sub_D0D9DE
    ldx #$19D6
    jsr sub_D0D787
    rep #$30
    phx
    lda #$0000
    jsr sub_D0D530
    rep #$30
    and #$00FF
    clc
    adc a:$184D
    tax
    lda f:$7ECC00,x
    phx
    php
    ldy a:$1808
    jsl sub_C079C7
    plp
    plx
    and #$0001
    beq @loc_D0D778
    lda f:$7ECC00,x
    jsr sub_D0D9DE
    plx
    bra sub_D0D7A9
@loc_D0D778:
    plx
    rep #$30
    lda #$BFBF
    sta z:$00,x
    sta z:$02,x
    inx
    inx
    inx
    bra loc_D0D7B1

sub_D0D787:
    rep #$20
    .a16
    and #$00FF
    jsr sub_D0D7B8
    sep #$20
    .a8
    lda a:$1809
    cmp #$01
    bne @loc_D0D7A0
    lda #$C1
    sta z:$00,x
    inx
    rep #$20
    .a16
    rts
@loc_D0D7A0:
    rep #$20
    lda #$00D0

loc_D0D7A5:
    sta z:$00,x
    inx
    rts

sub_D0D7A9:
    rep #$20
    .a16
    and #$00FF
    jsr sub_D0D7B8

loc_D0D7B1:
    rep #$20
    .a16
    lda #$0000
    bra loc_D0D7A5

sub_D0D7B8:
    tay
    sep #$20
    .a8
    lda #$10
    tsb a:$1802
    lda a:$1809
    cmp #$01
    beq @loc_D0D7D1
    lda #$10
    trb a:$1802
    lda #$64
    jsr sub_D0D7F9
@loc_D0D7D1:
    sep #$20
    lda #$0A
    jsr sub_D0D7F9
    lda #$10
    tsb a:$1802
    lda a:RDMPYL
    bra sub_D0D7FD

sub_D0D7E2:
    sep #$20
    .a8
    sty a:WRDIVL
    sta a:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDDIVL
    ldy a:RDMPYL
    rtl

sub_D0D7F9:
    jsl sub_D0D7E2

sub_D0D7FD:
    sep #$20
    .a8
    pha
    lda #$10
    bit a:$1802
    bne @loc_D0D816
    lda $01,s
    bne @loc_D0D811
    lda #$80
    sta $01,s
    bra @loc_D0D816
@loc_D0D811:
    lda #$10
    tsb a:$1802
@loc_D0D816:
    pla
    bit #$80
    bne @loc_D0D81E
    clc
    adc #$B5
@loc_D0D81E:
    sta z:$00,x
    inx
    rts

sub_D0D822:
    rep #$30
    .a16
    .i16
    lda #$1559
    sta a:$19D4
    ldx #$19D6
    sep #$20
    .a8
    lda a:$1847
    cmp #$03
    bne @loc_D0D87F
    rep #$20
    .a16
    lda #$1059
    sta a:$19D4
    lda #$00D0
    sta a:$19D6
    lda #$BFBF
    sta a:$19D7
    sta a:$19D9
    lda a:$180A
    and #$00FF
    asl a
    tax
    lda f:$0018A0,x
    bit #$4000
    bne @loc_D0D876
    jsl sub_C07C4C
    sep #$20
    .a8
    lda a:$1842
    inc a
    clc
    adc #$B5
    sta a:$19D7
    rep #$30
    .a16
    lda #$8080
    sta a:$19D8
@loc_D0D876:
    lda #$1559
    sta a:$19DA
    ldx #$19DC
@loc_D0D87F:
    rep #$30
    lda #$0000
    sta z:$00,x
    jsr sub_D0D8DE
    cmp #$FFFF
    beq @loc_D0D89D
    jsr sub_D0D89E
    rep #$20
    lda #$AAA1
    sta z:$00,x
    lda #$0000
    sta z:$02,x
@loc_D0D89D:
    rts

sub_D0D89E:
    rep #$30
    .a16
    .i16
    tay
    sep #$20
    .a8
    lda #$10
    trb a:$1802
    rep #$20
    .a16
    lda #$2710
    jsr sub_D0D8C6
    lda #$03E8
    jsr sub_D0D8C6
    lda #$0064
    jsr sub_D0D8C6
    lda #$000A
    jsr sub_D0D8C6
    tya
    jmp sub_D0D7FD

sub_D0D8C6:
    pha
    tya
    .i16
    ldy #$FFFF
@loc_D0D8CB:
    iny
    sec
    sbc $01,s
    bcs @loc_D0D8CB
    clc
    adc $01,s
    sta $01,s
    tya
    ply
    jsr sub_D0D7FD
    rep #$20
    .a16
    rts

sub_D0D8DE:
    phx
    phy
    php
    jsr sub_D0D8E8
    plp
    ply
    plx
    rts

sub_D0D8E8:
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:$1847
    dec a
    beq @loc_D0D961
    dec a
    beq @loc_D0D90F
    sep #$20
    jsl sub_C07C4C
    lda a:$1842
    rep #$30
    .a16
    and #$00FF
    asl a
    clc
    adc f:data_D8FB82
    tax
    lda f:data_D80000,x
    rts
@loc_D0D90F:
    sep #$20
    .a8
    lda a:$1809
    ldx #$0024
    ldy #$0012
    cmp #$04
    beq @loc_D0D938
    ldx #$0030
    ldy #$000C
    cmp #$05
    beq @loc_D0D938
    ldx #$003C
    ldy #$0006
    cmp #$06
    beq @loc_D0D938
    ldx #$0048
    ldy #$0000
@loc_D0D938:
    jsl sub_C06BE2
    rep #$20
    .a16
    and #$00FF
    phx
    clc
    adc $01,s
    plx
    tax
    lda f:$7ECC00,x
    and #$003F
    tyx
    cpy #$0000
    bne @loc_D0D959
    and #$001F
    bra @loc_D0D9A4
@loc_D0D959:
    sec
    sbc f:data_D8FB86,x
    jmp @loc_D0D9A4
@loc_D0D961:
    sep #$20
    .a8
    lda a:$180A
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:$183C
    tax
    lda f:data_D80000,x
    and #$00FF
    pha
    jsl sub_C0793D
    ldx #$FFFA
@loc_D0D97F:
    inx
    inx
    inx
    inx
    inx
    inx
    lda f:data_D8FB84,x
    cmp $01,s
    beq @loc_D0D98F
    bcs @loc_D0D97F
@loc_D0D98F:
    ply
    pha
    tya
    sec
    sbc $01,s
    pha
    phx
    php
    clc
    adc f:data_D8FB86,x
    jsr sub_D0D9F6
    plp
    plx
    pla
    ply
@loc_D0D9A4:
    asl a
    clc
    adc f:data_D8FB88,x
    tax
    lda f:data_D80000,x
    jsl sub_C07CD4
    rts

sub_D0D9B4:
    rep #$20
    .a16
    jsr sub_D0D9BF
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    rts

sub_D0D9BF:
    sep #$30
    .a8
    .i8
    and #$0F
    tax
    lda f:$7ECC48,x
    rep #$30
    .a16
    .i16
    and #$00FF
    rts

sub_D0D9CE:
    rep #$30
    .a16
    .i16
    lda a:$1808
    asl a
    xba
    and #$0600
    tax
    jsl sub_C00036
    rts

sub_D0D9DE:
    rep #$30
    .a16
    .i16
    phx
    and #$003F
    asl a
    pha
    asl a
    asl a
    clc
    adc $01,s
    tax
    pla
    lda f:data_D03ED1,x
    and #$00FF
    plx
    rts

sub_D0D9F6:
    sep #$30
    .a8
    .i8
    cpx #$06
    bcc @loc_D0DA3C
    jsl sub_C07A02
    rep #$30
    .a16
    .i16
    pha
    sep #$20
    .a8
    lda a:$181C
    sec
    sbc #$02
    xba
    lda a:$181A
    sec
    sbc #$0C
    rep #$20
    .a16
    sta a:$1820
    ldy #$082C
    ldx #$E000
    lda $01,s
    bit #$0040
    jsr sub_D0DA3D
    ldx #$E200
    lda $01,s
    bit #$0020
    jsr sub_D0DA3D
    ldx #$E400
    lda $01,s
    bit #$0010
    jsr sub_D0DA3D
    pla
@loc_D0DA3C:
    rts

sub_D0DA3D:
    beq @loc_D0DA51
    lda f:$7E0000,x
    .a16
    and #$00FF
    cmp #$0001
    bne @loc_D0DA51
    lda a:$1820
    sta a:$0000,y
@loc_D0DA51:
    iny
    iny
    iny
    iny
    lda a:$1820
    clc
    adc #$000A
    sta a:$1820
    rts

sub_D0DA60:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$FFFF
    lda a:$1842
    bit #$01
    bne @loc_D0DA6F
    dex
@loc_D0DA6F:
    stx a:$1818
    ldx #$E000
    lda a:$1842
    bpl @loc_D0DA7D
    ldx #$E600
@loc_D0DA7D:
    rep #$20
    .a16
    stz a:$1834
    ldy #$1812
    jsr sub_D0DAA1
    jsr sub_D0DAA1
    jsr sub_D0DAA1
    lda a:$1834
    and #$00FF
    dec a
    bne @loc_D0DA9F
    pha
    lda #$FFFE
    sta a:$1818
    pla
@loc_D0DA9F:
    inc a
    rtl

sub_D0DAA1:
    rep #$30
    .a16
    .i16
    phx
    lda #$0000
    sta a:$0000,y
    lda f:$7E0020,x
    cmp #$0008
    bcc @loc_D0DAE9
    cmp #$00F8
    bcs @loc_D0DAE9
    lda f:$7E0000+tsShadow,x
    cmp #$00D8
    bcs @loc_D0DAE9
    sep #$20
    .a8
    lda f:$7E0000,x
    dec a
    bne @loc_D0DAE9
    cpx #$E600
    bcc @loc_D0DAEB
    lda a:$1842
    bpl @loc_D0DADA
    lda f:$7E0180,x
    bpl @loc_D0DB32
@loc_D0DADA:
    lda #$20
    bit a:$1842
    beq @loc_D0DAE9
    lda f:$7E0180,x
    cmp #$EA
    beq @loc_D0DB44
@loc_D0DAE9:
    bra @loc_D0DB4D
@loc_D0DAEB:
    lda #$40
    bit a:$1842
    beq @loc_D0DB01
    cpx #$E000
    bne @loc_D0DB4D
    lda f:weaponGrades+1
    and #$C0
    cmp #$40
    bne @loc_D0DB4D
@loc_D0DB01:
    lda a:$1809
    bne @loc_D0DB20
    lda a:$19F1
    cmp #$04
    beq @loc_D0DB11
    cmp #$05
    bra @loc_D0DB28
@loc_D0DB11:
    rep #$20
    .a16
    lda f:$7E0190,x
    bit #$73FC
    beq @loc_D0DB4D
    sep #$20
    .a8
    bra @loc_D0DB44
@loc_D0DB20:
    dec a
    bne @loc_D0DB32
    lda a:$1839
    cmp #$21
@loc_D0DB28:
    bne @loc_D0DB32
    lda f:$7E0191,x
    bpl @loc_D0DB4D
    bra @loc_D0DB44
@loc_D0DB32:
    lda f:$7E0180,x
    cmp #$54
    beq @loc_D0DB44
    cmp #$55
    beq @loc_D0DB44
    lda f:$7E0191,x
    bmi @loc_D0DB4D
@loc_D0DB44:
    inc a:$1834
    rep #$20
    .a16
    txa
    sta a:$0000,y
@loc_D0DB4D:
    rep #$20
    iny
    iny
    pla
    clc
    adc #$0200
    tax
    rts

sub_D0DB58:
    jsl sub_D0CF08
    jsl sub_D0C83F
    sep #$30
    .a8
    .i8
    lda a:$1842
    bmi @loc_D0DB7A
    lda a:$1808
    asl a
    tax
    rep #$30
    .a16
    .i16
    lda a:$1812,x
    php
    txa
    clc
    adc #$1812
    plp
    bne @loc_D0DB8F
@loc_D0DB7A:
    rep #$30
    lda #$1812
    ldx a:$1812
    bne @loc_D0DB8F
    lda #$1814
    ldx a:$1814
    bne @loc_D0DB8F
    lda #$1816
@loc_D0DB8F:
    sta a:$1822
    sta a:$183E
    stz a:$1840
    jsr sub_D0DC14
    sep #$20
    .a8
    lda #$20
    tsb a:$1803
    lda #$04
    tsb a:$1802
@loc_D0DBA7:
    jsl sub_C0695A
    jsr sub_D0DC44
    rep #$20
    .a16
    lda a:$1800
    bmi @loc_D0DBA7

loc_D0DBB5:
    jsl sub_C0695A
    jsr sub_D0DC44
    sep #$20
    .a8
    lda a:$1801
    bit #$40
    bne @loc_D0DBCB
    bit #$80
    beq @loc_D0DBE0
    lda #$00
@loc_D0DBCB:
    pha
    lda #$20
    trb a:$1803
    pla
    rep #$20
    .a16
    bit #$0040
    beq @loc_D0DBDF
    php
    jsl sub_C068EA
    plp
@loc_D0DBDF:
    rtl
@loc_D0DBE0:
    sep #$20
    .a8
    lda a:$1801
    .i16
    ldx #$FFFE
    bit #$0A
    bne @loc_D0DBF3
    ldx #$0002
    bit #$05
    beq loc_D0DC12
@loc_D0DBF3:
    jsl sub_D0CEF8
    lda #$04
    tsb a:$1802
    stx a:$1840
    jsr sub_D0DC14

loc_D0DC02:
    jsl sub_C0695A
    jsr sub_D0DC44
    sep #$20
    .a8
    lda a:$1801
    and #$8F
    bne loc_D0DC02

loc_D0DC12:
    bra loc_D0DBB5

sub_D0DC14:
    rep #$30
    .a16
    .i16
    lda a:$1840
    clc
    adc a:$1822
    ldx #$1812
    cmp #$181A
    bcs @loc_D0DC2E
    tax
    cmp #$1812
    bcs @loc_D0DC2E
    ldx #$1818
@loc_D0DC2E:
    stx a:$1822
    lda z:$00,x
    bne @loc_D0DC3F
    lda a:$1822
    cmp a:$183E
    beq loc_D0DC02
    bra sub_D0DC14
@loc_D0DC3F:
    cmp #$FFFE
    beq sub_D0DC14

sub_D0DC44:
    .a16
    lda #$082C
    sta a:$1832
    jsl sub_C0793D
    ldx a:$1822
    lda z:$00,x
    inc a
    bne @loc_D0DC70
    lda a:$181E
    inc a
    cmp #$0002
    bcc @loc_D0DC62
    lda #$0000
@loc_D0DC62:
    sta a:$181E
    beq @loc_D0DC73
    .i16
    ldx #$1812
    jsr sub_D0DC74
    jsr sub_D0DC74
@loc_D0DC70:
    jsr sub_D0DC74
@loc_D0DC73:
    rts

sub_D0DC74:
    phx
    lda z:$00,x
    beq @loc_D0DCBA
    tax
    sep #$20
    .a8
    lda f:$7E0000+tsShadow,x
    sec
    sbc #$16
    sec
    sbc f:$7E0000+joypadHeld+3,x
    xba
    .i16
    ldy #$0120
    lda f:$7E0020,x
    clc
    adc #$04
    cmp #$F0
    bcc @loc_D0DC9D
    sec
    sbc #$18
    ldy #$4120
@loc_D0DC9D:
    rep #$20
    .a16
    ldx a:$1832
    sta z:$00,x
    inx
    inx
    lda #$0001
    jsl sub_C070DB
    sta z:$00,x
    tya
    clc
    adc z:$00,x
    sta z:$00,x
    inx
    inx
    stx a:$1832
@loc_D0DCBA:
    plx
    inx
    inx
    rts

sub_D0DCBE:
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:$19F0
    cmp #$02
    bne @loc_D0DCEE
    lda #$20
    bit a:$1804
    beq @loc_D0DCEE
    jsr sub_D0DCF0
    jsl sub_D0CF30
@loc_D0DCD8:
    jsl sub_C0695A
    jsr sub_D0DDB0
    sep #$30
    .i8
    lda a:$1826
    beq @loc_D0DCD8
    jsl sub_C0693F
    jsl sub_D0CF38
@loc_D0DCEE:
    plp
    rtl

sub_D0DCF0:
    rep #$30
    .a16
    .i16
    stz a:$1826
    sep #$20
    .a8
    ldx a:$184F
    ldy #$1832
    jsr sub_D0DD8F
    ldx a:$1851
    ldy #$1842
    jsr sub_D0DD8F
    ldx #$1832
    lda a:$1842
    sta a:$1821
    lda a:$1832
    jsr sub_D0DD44
    ldx #$1836
    lda a:$1843
    sta a:$1821
    lda a:$1833
    jsr sub_D0DD44
    rep #$30
    .a16
    ldx #$1832
    lda a:$185C
    jsr sub_D0DD38
    ldx #$1842
    lda a:$180A

sub_D0DD38:
    .a16
    and #$00FF
    asl a
    asl a
    clc
    adc #$0848
    sta z:$0C,x
    rts

sub_D0DD44:
    sep #$20
    .a8
    php
    sta a:$1820
    .i16
    ldy #$FFFF
    sec
    sbc a:$1821
    bcs @loc_D0DD5D
    lda a:$1821
    sec
    sbc a:$1820
    ldy #$0001
@loc_D0DD5D:
    rep #$20
    .a16
    xba
    and #$FF00
    phy
    tay
    php
    sep #$20
    .a8
    lda #$33
    jsl sub_D0D7E2
    rep #$20
    .a16
    lda a:RDDIVL
    plp
    ply
    cpy #$FFFF
    bne @loc_D0DD7E
    eor #$FFFF
    inc a
@loc_D0DD7E:
    sta z:$04,x
    eor #$FFFF
    inc a
    sta z:$14,x
    lda #$0000
    sta z:$06,x
    sta z:$16,x
    plp
    rts

sub_D0DD8F:
    sep #$20
    .a8
    lda f:actors+32,x
    sec
    sbc #$08
    sta a:$0000,y
    lda f:actors+34,x
    sec
    sbc #$18
    sta a:$0001,y
    lda #$00
    sta a:$0002,y
    lda #$50
    sta a:$0003,y
    rts

sub_D0DDB0:
    rep #$30
    .a16
    .i16
    ldx #$1832
    jsr sub_D0DDBD
    rep #$30
    ldx #$1842

sub_D0DDBD:
    lda z:$0C,x
    tay
    sep #$20
    .a8
    lda z:$03,x
    sec
    sbc #$03
    sta z:$03,x
    lsr a
    lsr a
    lsr a
    bit #$10
    beq @loc_D0DDD2
    ora #$E0
@loc_D0DDD2:
    clc
    adc z:$02,x
    sta z:$02,x
    cmp #$E8
    bcs @loc_D0DE1E
    eor #$FF
    inc a
    pha
    rep #$20
    .a16
    lda z:$0A,x
    clc
    adc z:$08,x
    sep #$20
    .a8
    sta z:$0A,x
    xba
    clc
    adc z:$01,x
    sta z:$01,x
    clc
    adc $01,s
    sta $01,s
    pla
    cmp #$F0
    bcc @loc_D0DDFC
    lda #$E8
@loc_D0DDFC:
    xba
    rep #$20
    .a16
    and #$FF00
    pha
    lda z:$06,x
    clc
    adc z:$04,x
    sep #$20
    .a8
    sta z:$06,x
    xba
    clc
    adc z:$00,x
    sta z:$00,x
    rep #$20
    .a16
    and #$00FF
    ora $01,s
    sta a:$0000,y
    pla
    rts
@loc_D0DE1E:
    sep #$20
    .a8
    inc a:$1826
    lda #$E8
    sta a:$0001,y
    rts

sub_D0DE29:
    rep #$30
    .a16
    .i16
    lda f:eventFlags+245
    and #$00FF
    beq @loc_D0DE81
    lda #$B010
    sta a:oamBuffer+508
    lda #$3350
    sta a:oamBuffer+510
    lda f:actors+2
    jsr sub_D0DEE1
    sep #$30
    .a8
    .i8
    sta a:$1880
    sty a:$1881
    rep #$30
    .a16
    .i16
    lda f:actors+4
    jsr sub_D0DEE1
    sep #$30
    .a8
    .i8
    sta a:$1882
    sty a:$1883
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$7500
    jsr sub_D0DE82
    lda #$7510
    jsr sub_D0DE82
    lda #$7600
    jsr sub_D0DE82
    lda #$7610
    jsr sub_D0DE82
    jsl sub_C0693F
@loc_D0DE81:
    rtl

sub_D0DE82:
    phx
    pha
    lda a:$1880,x
    .a16
    and #$000F
    asl a
    asl a
    asl a
    tax
    .i16
    ldy #$0000
@loc_D0DE91:
    phx
    sep #$20
    .a8
    lda f:data_D9FF08,x
    tyx
    sta f:$7E8101,x
    sta f:$7E8110,x
    sta f:$7E8111,x
    lda #$FF
    sta f:$7E8100,x
    rep #$20
    .a16
    plx
    inx
    iny
    iny
    cpy #$0010
    bne @loc_D0DE91
    pla
    sep #$10
    .i8
    sta a:VMADDL
    ldx #$01
    stx a:DMAP5
    ldx #$18
    stx a:BBAD5
    lda #$8100
    sta a:A1TL5
    ldx #$7E
    stx a:A1B5
    lda #$0020
    sta a:DASL5
    ldx #$20
    stx a:MDMAEN
    rep #$30
    .i16
    plx
    inx
    rts

sub_D0DEE1:
    rep #$30
    .a16
    .i16
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    tay
    pla
    xba
    rts
