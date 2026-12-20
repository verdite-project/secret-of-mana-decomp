; module_b/module_b_c8e0b0.s
; C8:E0B0-C8:EFF0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C8"

.export sub_C8E0B0, sub_C8E1ED, sub_C8E301, sub_C8E5FB, sub_C8E6D4

sub_C8E0B0:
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
    sta z:$83
    stx z:$85
    tay
    sep #$20
    .a8
    lda a:$E190,y
    ora #$01
    sta a:$E190,y
    lda #$02
    sta a:$E1B4,y
    lda a:$E1FB,y
    ora #$06
    sta a:$E1FB,y
    lda z:$86
    lsr a
    sta a:$E1F0,y
    lda a:$E184,x
    pha
    lda a:$E1CA,x
    sta f:WRMPYA
    lda #$05
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    tax
    sep #$20
    .a8
    pla
    bne @loc_C8E109
    lda f:data_D03A51,x
    and #$F0
    lsr a
    cmp a:$E189,y
    bcs @loc_C8E11A
@loc_C8E109:
    phx
    ldx z:$85
    stz a:$E1C8,x
    lda #$FF
    sta a:$E183,x
    plx
    jsr sub_C8E12C
    bra loc_C8E128
@loc_C8E11A:
    jsl sub_C0389C
    bit #$01
    bne @loc_C8E109
    ldx z:$85
    jsl sub_C05907

loc_C8E128:
    plp
    plb
    pld
    rtl

sub_C8E12C:
    lda f:data_D03A52,x
    sta z:$AC
    .a8
    and #$38
    lsr a
    lsr a
    lsr a
    sta z:$A4
    jsl sub_C0389C
    and #$3F
    cmp z:$A4
    php
    lda z:$AC
    and #$C0
    bne @loc_C8E14B
    jmp @loc_C8E1CC
@loc_C8E14B:
    cmp #$40
    beq @loc_C8E162
    cmp #$80
    beq @loc_C8E171
    plp
    bcc @loc_C8E15C
    lda f:data_D03A53,x
    bra @loc_C8E17E
@loc_C8E15C:
    lda f:data_D03A54,x
    bra @loc_C8E1D9
@loc_C8E162:
    plp
    bcc @loc_C8E16B
    lda f:data_D03A53,x
    bra @loc_C8E17E
@loc_C8E16B:
    lda f:data_D03A54,x
    bra @loc_C8E17E
@loc_C8E171:
    plp
    bcc @loc_C8E17A
    lda f:data_D03A53,x
    bra @loc_C8E1D9
@loc_C8E17A:
    lda f:data_D03A54,x
@loc_C8E17E:
    sta z:$A4
    cmp #$00
    bmi @loc_C8E199
    jsl sub_C06420
    lda a:$CF0F
    bne @loc_C8E1C0
    lda z:$A4
    clc
    adc #$48
    sta z:$A6
    jsl sub_C058DB
    rts
@loc_C8E199:
    ldx z:$85
    sec
    sbc #$80
    sta a:$E1C9,x
    rep #$20
    .a16
    and #$00FF
    sep #$20
    .a8
    tay
    lda a:$CFC0,y
    sta z:$A6
    lda a:$CFB8,y
    inc a
    cmp z:$A6
    bcc @loc_C8E1BA
    lda #$40
    bra @loc_C8E17E
@loc_C8E1BA:
    lda #$08
    sta a:$E1C8,x
    rts
@loc_C8E1C0:
    lda z:$A4
    clc
    adc #$48
    sta z:$A6
    jsl sub_C058F1
    rts
@loc_C8E1CC:
    plp
    bcc @loc_C8E1D5
    lda f:data_D03A53,x
    bra @loc_C8E1D9
@loc_C8E1D5:
    lda f:data_D03A54,x
@loc_C8E1D9:
    rep #$20
    .a16
    and #$00FF
    phx
    pha
    jsl sub_C039CF
    pla
    plx
    sep #$20
    .a8
    jsl sub_C058C8
    rts

sub_C8E1ED:
    phd
    phb
    php
    phx
    phy
    plx
    ply
    jsl sub_C0395E
    .a8
    lda #$03
    sta z:$A4
    .i16
    ldx #$0000
    stx z:$B4
@loc_C8E201:
    ldx z:$B4
    lda a:$E1FB,x
    bit #$04
    beq @loc_C8E213
    lda z:$B5
    lsr a
    sta z:$81
    stx z:$85
    bra @loc_C8E21B
@loc_C8E213:
    inc z:$B5
    inc z:$B5
    dec z:$A4
    bne @loc_C8E201
@loc_C8E21B:
    ldx z:$85
    lda z:$82
    sta a:$E1EC,x
    lda a:$E190,x
    and #$FC
    sta a:$E190,x
    stz a:$E1F1,x
    stz a:$E1F2,x
    stz a:$E059,x
    lda a:$E1FB,x
    and #$FB
    sta a:$E1FB,x
    rep #$20
    .a16
    lda a:$E181,x
    asl a
    and #$00FF
    sta z:$96
    sep #$20
    .a8
    lda a:$E1C8,y
    asl a
    tax
    jsr (.loword(data_C8E259),x)
    ldx z:$85
    jsl sub_C8E301
    jmp loc_C8E128

data_C8E259:
    .addr .loword(sub_C8E26B)
    .addr .loword(sub_C8E26C)
    .addr .loword(sub_C8E29C)
    .addr .loword(sub_C8E2B5)
    .addr .loword(sub_C8E29C)
    .addr .loword(sub_C8E2C0)
    .addr .loword(sub_C8E2CB)
    .addr .loword(sub_C8E26B)
    .addr .loword(sub_C8E2F6)

sub_C8E26B:
    rts

sub_C8E26C:
    jsl sub_C0389C
    sta f:WRMPYA
    .a8
    lda #$03
    sta f:WRMPYB
    lda #$00
    xba
    nop
    nop
    lda f:RDMPYH
    asl a
    tax
    rep #$20
    .a16
    lda f:data_C8E296,x
    ldx z:$85
    ora a:$E190,x
    sta a:$E190,x
    sep #$20
    .a8
    rts

data_C8E296:
    .byte $00, $02, $00, $10, $10, $00

sub_C8E29C:
    ldx z:$85
    jsl sub_C0389C
    rep #$20
    .a16
    and #$0007
    clc
    adc a:$E181,x
    and #$00FF
    inc a
    sta a:$E1F1,x
    sep #$20
    .a8
    rts

sub_C8E2B5:
    ldx z:$85
    lda a:$E191,x
    .a8
    ora #$20
    sta a:$E191,x
    rts

sub_C8E2C0:
    ldx z:$85
    .a8
    lda #$40
    ora a:$E190,x
    sta a:$E190,x
    rts

sub_C8E2CB:
    ldx z:$85
    jsl sub_C0389C
    .a8
    bit #$07
    bne @loc_C8E2E3
    rep #$20
    .a16
    lda a:$E182,x
    sta a:$E1F1,x
    stz a:$E1F3,x
    sep #$20
    .a8
    rts
@loc_C8E2E3:
    lda #$01
    sta a:$E182,x
    stz a:$E183,x
    lda z:$80
    ora #$40
    sta z:$80
    jsl sub_C05BC0
    rts

sub_C8E2F6:
    .a8
    lda #$05
    xba
    lda a:$E1C9,y
    jsl sub_C18000
    rts

sub_C8E301:
    rep #$20
    .a16
    stz z:$98
    lda z:$9A
    ora z:$98
    sta z:$98
    lda a:$E1AA,x
    eor #$FFFF
    sta z:$A4
    and z:$98
    sta z:$98
    stz z:$9A
    ora a:$E190,x
    and z:$A4
    sta a:$E190,x
    lda a:$E1EE,x
    sta z:$A6
    eor #$FFFC
    and a:$E190,x
    ora z:$98
    sta z:$98
    lda a:$E190,x
    and #$FFFC
    cmp a:$E1EE,x
    bne @loc_C8E342
    lda z:$98
    bne @loc_C8E34B
    sep #$20
    .a8
    rtl
@loc_C8E342:
    lda a:$E1FA,x
    .a16
    ora #$0002
    sta a:$E1FA,x
@loc_C8E34B:
    lda #$FFFF
    sta z:$B0
    lda a:$E190,x
    eor #$FFFF
    and a:$E1EE,x
    sta z:$AE
    bpl @loc_C8E362
    jsr sub_C8E441
    rep #$20
@loc_C8E362:
    lda a:$E190,x
    bpl @loc_C8E374
    and #$8000
    sta a:$E190,x
    lda z:$98
    and #$8000
    sta z:$98
@loc_C8E374:
    lda z:$98
    bpl @loc_C8E382
    lda #$8000
    sta z:$98
    sta a:$E190,x
    stz z:$B0
@loc_C8E382:
    lda a:$E190,x
    and #$FFFC
    sta a:$E1EE,x
    jsr sub_C8E487
    jsr sub_C8E4D7
    jsr sub_C8E50F
    lda z:$98
    and a:$E190,x
    sta z:$98
    bit #$4560
    beq @loc_C8E3A9
    lda a:$E1FB,x
    ora #$0002
    sta a:$E1FB,x
@loc_C8E3A9:
    lda a:$E1A8,x
    lsr a
    sta z:$A4
    lda z:$96
    lsr a
    lsr a
    sec
    sbc z:$A4
    sep #$20
    .a8
    bpl @loc_C8E3BC
    lda #$00
@loc_C8E3BC:
    cmp #$14
    bcs @loc_C8E3C2
    lda #$14
@loc_C8E3C2:
    sta z:$9C
    lda z:$99
    bit #$60
    beq @loc_C8E3D1
    lda z:$9C
    sta a:$E1B6,x
    lda z:$99
@loc_C8E3D1:
    bit #$1C
    beq @loc_C8E3DA
    lda z:$9C
    sta a:$E1B5,x
@loc_C8E3DA:
    rep #$20
    .a16
    lda z:$98
    bit #$0180
    sep #$20
    .a8
    beq @loc_C8E3EA
    lda z:$9C
    sta a:$E1B3,x
@loc_C8E3EA:
    lda z:$98
    bit #$7C
    beq @loc_C8E3F5
    lda z:$9C
    sta a:$E1B2,x
@loc_C8E3F5:
    lda z:$B0
    bne @loc_C8E3FE
    lda #$FF
    sta a:$E1E5,x
@loc_C8E3FE:
    lda z:$AE
    bpl @loc_C8E406
    jsl sub_C03F28
@loc_C8E406:
    jsl sub_C04530
    sep #$20
    lda #$05
    sta a:$E1B9,x
    jsr sub_C8E52F
    jsr sub_C8E5FF
    lda z:$80
    ora #$40
    sta z:$80
    lda a:$E000
    beq @loc_C8E427
    ldy a:$E182
    bne @loc_C8E43C
@loc_C8E427:
    lda a:$E200
    beq @loc_C8E431
    ldy a:$E382
    bne @loc_C8E43C
@loc_C8E431:
    lda a:$E400
    beq @loc_C8E43B
    ldy a:$E582
    bne @loc_C8E43C
@loc_C8E43B:
    rtl
@loc_C8E43C:
    jsl sub_C05A87
    rtl

sub_C8E441:
    .a16
    lda #$0000
    sta z:$98
    sta a:$E190,x
    sta z:$B0
    sta a:$E1F1,x
    sta a:$E1F5,x
    sep #$20
    .a8
    lda a:$E1FB,x
    bmi @loc_C8E459
    rts
@loc_C8E459:
    lda z:$81
    inc a
    cmp #$03
    bne @loc_C8E461
    inc a
@loc_C8E461:
    sta z:$AC
    lda #$D9
    and #$07
    cmp z:$AC
    beq @loc_C8E486
    lda #$DA
    and #$07
    cmp z:$AC
    beq @loc_C8E486
    lda #$DB
    and #$07
    cmp z:$AC
    beq @loc_C8E486
    lda z:$81
    clc
    adc #$80
    jsl sub_C10020
    ldx z:$85
@loc_C8E486:
    rts

sub_C8E487:
    rep #$20
    .a16
    lda a:$E190,x
    bit #$0040
    beq @loc_C8E49E
    and #$9AC0
    sta a:$E190,x
    lsr a:$E182,x
    inc a:$E182,x
    rts
@loc_C8E49E:
    bit #$0020
    beq @loc_C8E4AA
    and #$9AE0
    sta a:$E190,x
    rts
@loc_C8E4AA:
    bit #$0010
    beq @loc_C8E4BF
    and #$FBF0
    sta a:$E190,x
    lda a:$E1B1,x
    ora #$0001
    sta a:$E1B1,x
    rts
@loc_C8E4BF:
    bit #$0008
    beq @loc_C8E4CB
    and #$FBF0
    sta a:$E190,x
    rts
@loc_C8E4CB:
    bit #$0004
    beq @loc_C8E4D6
    and #$FFFC
    sta a:$E190,x
@loc_C8E4D6:
    rts

sub_C8E4D7:
    lda a:$E190,x
    .a16
    bit #$1000
    beq @loc_C8E4E6
    and #$92FF
    sta a:$E190,x
    rts
@loc_C8E4E6:
    bit #$0800
    beq @loc_C8E4FE
    bit #$0260
    bne @loc_C8E4F7
    and #$9A13
    sta a:$E190,x
    rts
@loc_C8E4F7:
    and #$F7FF
    sta a:$E190,x
    rts
@loc_C8E4FE:
    bit #$0400
    beq @loc_C8E50E
    bit #$617B
    beq @loc_C8E50E
    and #$FBFF
    sta a:$E190,x
@loc_C8E50E:
    rts

sub_C8E50F:
    lda a:$E190,x
    .a16
    bit #$4000
    beq @loc_C8E51E
    and #$DAFF
    sta a:$E190,x
    rts
@loc_C8E51E:
    bit #$2000
    beq @loc_C8E52E
    bit #$1860
    beq @loc_C8E52E
    and #$DFFF
    sta a:$E190,x
@loc_C8E52E:
    rts

sub_C8E52F:
    stz z:$A4
    lda a:$E191,x
    .a8
    bit #$02
    beq @loc_C8E53A
    inc z:$A4
@loc_C8E53A:
    lda a:$E1FB,x
    bmi @loc_C8E542
    jmp @loc_C8E5A3
@loc_C8E542:
    lda a:$E190,x
    bit #$40
    beq @loc_C8E550
    lda #$EC
    clc
    adc z:$A4
    bra @loc_C8E592
@loc_C8E550:
    bit #$20
    beq @loc_C8E55B
    lda #$EE
    clc
    adc z:$A4
    bra @loc_C8E592
@loc_C8E55B:
    lda a:$E191,x
    bpl @loc_C8E568
    lda z:$81
    clc
    adc #$E4
    jmp @loc_C8E592
@loc_C8E568:
    bit #$10
    beq @loc_C8E583
    lda a:$E1E7,x
    clc
    adc #$70
    sta z:$A6
    lda z:$A4
    beq @loc_C8E57F
    lda z:$A6
    clc
    adc #$03
    sta z:$A6
@loc_C8E57F:
    lda z:$A6
    bra @loc_C8E592
@loc_C8E583:
    lda z:$A4
    beq @loc_C8E58F
    lda a:$E1E7,x
    clc
    adc #$76
    bra @loc_C8E592
@loc_C8E58F:
    lda a:$E1E7,x
@loc_C8E592:
    cmp a:$E180,x
    beq @loc_C8E5A2
    sta a:$E180,x
    lda a:$E1FA,x
    ora #$01
    sta a:$E1FA,x
@loc_C8E5A2:
    rts
@loc_C8E5A3:
    lda a:$E191,x
    bpl @loc_C8E5A9
    rts
@loc_C8E5A9:
    lda a:$E190,x
    bit #$20
    beq @loc_C8E5B4
    lda #$83
    bra @loc_C8E592
@loc_C8E5B4:
    lda a:$E191,x
    bit #$08
    beq @loc_C8E58F
    sep #$20
    jsl sub_C0389C
    rep #$20
    .a16
    and #$0007
    tax
    sep #$20
    .a8
    lda f:data_C8E5F3,x
    ldx z:$85
    sta a:$E180,x
    lda a:$E1FA,x
    ora #$07
    sta a:$E1FA,x
    jsl sub_C04530
    lda a:$E1E8,x
    sta z:$A4
    lda a:$E1E4,x
    bpl @loc_C8E5ED
    lda a:$E1E9,x
    sta z:$A4
@loc_C8E5ED:
    lda z:$A4
    sta a:$E1E3,x

loc_C8E5F2:
    rts

data_C8E5F3:
    .byte $00, $02, $04, $06, $08, $0C, $16, $17

sub_C8E5FB:
    jsr sub_C8E5FF
    rtl

sub_C8E5FF:
    lda a:$E1FB,x
    .a8
    bit #$40
    bne loc_C8E5F2
    stz z:$A4
    lda a:$E191,x
    bpl @loc_C8E631
    lda a:$E1FB,x
    bpl @loc_C8E628
    lda z:$99
    beq @loc_C8E623
    lda #$1E
    sta a:$E1B9,x
    stz a:$E175,x
    lda #$FF
    jmp @loc_C8E6C3
@loc_C8E623:
    lda #$F1
    jmp @loc_C8E6C3
@loc_C8E628:
    bit #$01
    bne @loc_C8E64F
    lda #$00
    jmp @loc_C8E6C3
@loc_C8E631:
    bit #$02
    beq @loc_C8E637
    inc z:$A4
@loc_C8E637:
    bit #$40
    beq @loc_C8E650
    lda a:$E1FB,x
    bit #$81
    bne @loc_C8E647
    lda #$F6
    jmp @loc_C8E6C3
@loc_C8E647:
    lda #$FD
    clc
    adc z:$A4
    jmp @loc_C8E6C3
@loc_C8E64F:
    rts
@loc_C8E650:
    bit #$01
    beq @loc_C8E67A
    lda #$F7
    sta z:$A6
    lda a:$E1FB,x
    bit #$81
    bne @loc_C8E663
    lda #$F2
    sta z:$A6
@loc_C8E663:
    stz z:$A4
    lda z:$9D
    cmp #$04
    bcc @loc_C8E673
    inc z:$A4
    cmp #$08
    bcc @loc_C8E673
    inc z:$A4
@loc_C8E673:
    lda z:$A4
    clc
    adc z:$A6
    bra @loc_C8E6C3
@loc_C8E67A:
    rep #$20
    .a16
    lda a:$E190,x
    bit #$1060
    sep #$20
    .a8
    beq @loc_C8E695
    lda a:$E1FB,x
    bit #$81
    bne @loc_C8E691
    lda #$00
    bra @loc_C8E6C3
@loc_C8E691:
    lda #$F1
    bra @loc_C8E6C3
@loc_C8E695:
    lda a:$E191,x
    bit #$04
    beq @loc_C8E6AE
    lda a:$E1FB,x
    bit #$81
    bne @loc_C8E6A7
    lda #$F5
    bra @loc_C8E6C3
@loc_C8E6A7:
    lda #$FB
    clc
    adc z:$A4
    bra @loc_C8E6C3
@loc_C8E6AE:
    lda z:$A4
    beq @loc_C8E6B6
    lda #$FA
    bra @loc_C8E6C3
@loc_C8E6B6:
    lda a:$E1E4,x
    bpl @loc_C8E6C0
    lda a:$E1E9,x
    bra @loc_C8E6C3
@loc_C8E6C0:
    lda a:$E1E8,x
@loc_C8E6C3:
    cmp a:$E1E3,x
    beq @loc_C8E6D3
    sta a:$E1E3,x
    lda #$04
    ora a:$E1FA,x
    sta a:$E1FA,x
@loc_C8E6D3:
    rts

sub_C8E6D4:
    jsl sub_C0395E
    .a8
    lda #$10
    sta a:$E1F8,x
    sta a:$E1F8,y
    lda a:$E170,y
    sta f:WRMPYA
    lda #$40
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    sta z:$DC
    sep #$20
    .a8
    lda #$D0
    sta z:$DE
    lda a:$E172,y
    bpl @loc_C8E727
    lda a:$E173,y
    bpl @loc_C8E727
    lda a:$E174,y
    bpl @loc_C8E727
    jsl sub_D04DCD
    .i16
    ldy #$2ADF
    lda [$DC],y
    ldy z:$83
    sta z:$A4
    lda a:$E186,y
    sec
    sbc z:$A4
    bpl @loc_C8E724
    lda #$00
@loc_C8E724:
    sta a:$E186,y
@loc_C8E727:
    stz z:$91
    stz z:$9A
    stz z:$9B
    ldx z:$83
    lda a:$E171,x
    sta z:$9D
    ldy #$0003
    lda z:$81
@loc_C8E739:
    cmp a:$E172,x
    beq @loc_C8E744
    inx
    dey
    bne @loc_C8E739
    bra @loc_C8E745
@loc_C8E744:
    rtl
@loc_C8E745:
    ldx z:$83
    ldy #$0003
@loc_C8E74A:
    lda a:$E172,x
    bmi @loc_C8E755
    inx
    dey
    bne @loc_C8E74A
    bra @loc_C8E744
@loc_C8E755:
    lda z:$81
    sta a:$E172,x
    ldx z:$85
    ldy z:$83
    lda a:$E191,y
    bmi @loc_C8E77D
    lda a:$E1FB,x
    bit #$10
    bne @loc_C8E77E
    lda a:$E170,y
    cmp #$21
    beq @loc_C8E77E
    lda a:$E180,x
    cmp #$EA
    beq @loc_C8E77E
    lda a:$E191,x
    bpl @loc_C8E77E
@loc_C8E77D:
    rtl
@loc_C8E77E:
    lda z:$82
    sta a:$E1EC,x
    lda #$FF
    sta a:$E1F0,x
    lda #$00
    xba
    lda a:$E1FB,x
    bit #$10
    beq @loc_C8E7A7
    lda a:$E02C,y
    beq @loc_C8E7A6
    dec a
    cmp #$03
    bne @loc_C8E79D
    dec a
@loc_C8E79D:
    tax
    lda a:controllerCharMask,x
    ora #$80
    sta a:controllerCharMask,x
@loc_C8E7A6:
    rtl
@loc_C8E7A7:
    lda a:$E1FB,x
    bit #$40
    beq @loc_C8E7B4
    lda a:$E170,y
    sta a:$E00A,x
@loc_C8E7B4:
    lda a:$E1FB,x
    bpl @loc_C8E7BF
    stz a:$E1F1,x
    stz a:$E1F2,x
@loc_C8E7BF:
    lda a:$E1FB,y
    bpl @loc_C8E7CC
    lda #$00
    sta a:$E1F1,y
    sta a:$E1F2,y
@loc_C8E7CC:
    jsr sub_C8E855
    lda a:$E1FB,y
    bpl @loc_C8E7DD
    ldy #$2ADA
    lda [$DC],y
    ldy z:$83
    sta z:$96
@loc_C8E7DD:
    lda a:$E176,y
    beq @loc_C8E800
    lda a:$E1B0,x
    pha
    lda #$00
    xba
    lda a:$E170,y
    asl a
    tax
    jsr (.loword(data_C8E801),x)
    sep #$20
    ldx z:$85
    pla
    eor #$FF
    and a:$E1B0,x
    tay
    jsl sub_C05921
@loc_C8E800:
    rtl

data_C8E801:
    .addr .loword(sub_C8EA8B)
    .addr .loword(sub_C8EA8B)
    .addr .loword(sub_C8EA97)
    .addr .loword(sub_C8EAA3)
    .addr .loword(sub_C8EB04)
    .addr .loword(sub_C8EB20)
    .addr .loword(sub_C8EA8B)
    .addr .loword(sub_C8EB39)
    .addr .loword(sub_C8EB54)
    .addr .loword(sub_C8EAA8)
    .addr .loword(sub_C8EB9F)
    .addr .loword(sub_C8EBB3)
    .addr .loword(sub_C8EA8B)
    .addr .loword(sub_C8EA8B)
    .addr .loword(sub_C8EA8B)
    .addr .loword(sub_C8EAAD)
    .addr .loword(sub_C8EBCA)
    .addr .loword(sub_C8EBE5)
    .addr .loword(sub_C8EA8B)
    .addr .loword(sub_C8EA8B)
    .addr .loword(sub_C8EBF4)
    .addr .loword(sub_C8EAB2)
    .addr .loword(sub_C8EBF4)
    .addr .loword(sub_C8EC00)
    .addr .loword(sub_C8EBF4)
    .addr .loword(sub_C8EC3B)
    .addr .loword(sub_C8EEF5)
    .addr .loword(sub_C8EABC)
    .addr .loword(sub_C8ECB5)
    .addr .loword(sub_C8ECD1)
    .addr .loword(sub_C8EBF4)
    .addr .loword(sub_C8EA8B)
    .addr .loword(sub_C8ECEA)
    .addr .loword(sub_C8ED04)
    .addr .loword(sub_C8ED53)
    .addr .loword(sub_C8ED68)
    .addr .loword(sub_C8ED82)
    .addr .loword(sub_C8EA8B)
    .addr .loword(sub_C8EDCB)
    .addr .loword(sub_C8EAB7)
    .addr .loword(sub_C8EA8B)
    .addr .loword(sub_C8EEB7)

sub_C8E855:
    lda a:$E170,y
    sta f:WRDIVL
    .a8
    lda #$00
    sta f:WRDIVH
    lda #$06
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda f:RDMPYL
    cmp #$03
    bcc @loc_C8E883
    lda a:$E1FE,y
    sta z:$96
    lda a:$E18C,y
    sta z:$91
    rts
@loc_C8E883:
    lda a:$E18B,y
    sta z:$91
    lda a:$E1FD,y
    sta z:$96
    rts

sub_C8E88E:
    rep #$20
    .a16
    .i16
    ldy #$2ADD
    lda [$DC],y
    ldy z:$83
    sta z:$9A
    sep #$20
    .a8
    jsl sub_C8E301
    rts

sub_C8E8A0:
    .i16
    ldy #$2ADC
    lda [$DC],y
    ldy z:$83
    bit a:$E1A3,x
    beq @loc_C8E8B1
    .a8
    lda #$01
    sta z:$8F
    rts
@loc_C8E8B1:
    bit a:$E1A1,x
    beq @loc_C8E8BB
    lda #$04
    sta z:$8F
    rts
@loc_C8E8BB:
    lda #$02
    sta z:$8F
    rts

sub_C8E8C0:
    jsr sub_C8E990
    lda z:$91
    lsr a
    lsr a
    sta z:$8D
    .i16
    ldy #$2ADB
    lda [$DC],y
    ldy z:$83
    clc
    adc z:$8D
    .a8
    cmp #$63
    bcc @loc_C8E8D9
    lda #$63
@loc_C8E8D9:
    sta z:$8D
    lda z:$96
    clc
    adc z:$91
    sta z:$D4
    stz z:$D5
    lda z:$9D
    clc
    adc #$02
    sta z:$D0
    jsl sub_C054B2
    rep #$20
    .a16
    lda z:$CC
    lsr a
    cmp #$03E7
    bcc @loc_C8E8FC
    lda #$03E7
@loc_C8E8FC:
    sta z:$89
    sep #$20
    .a8
    lda #$65
    jsl sub_C03884
    cmp z:$8D
    rep #$20
    .a16
    bcs @loc_C8E93D
    sep #$20
    .a8
    lda a:$E1E6,y
    sta f:WRMPYA
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    clc
    adc z:$89
    sta z:$89
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    jsl sub_C03884
    rep #$20
    .a16
    and #$00FF
    clc
    adc z:$89
    sta z:$89
    bra @loc_C8E951
@loc_C8E93D:
    lda z:$89
    sta z:$A8
    sep #$20
    .a8
    lda z:$8D
    sta z:$A6
    jsl sub_C05437
    rep #$20
    .a16
    lda z:$A4
    sta z:$89
@loc_C8E951:
    lda z:$8F
    and #$00FF
    sta z:$A4
    lda #$0000
@loc_C8E95B:
    clc
    adc z:$89
    dec z:$A4
    bne @loc_C8E95B
    lsr a
    sta f:WRDIVL
    sep #$20
    .a8
    lda a:$E176,y
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDDIVL
    cmp #$03E7
    bcc @loc_C8E985
    lda #$03E7
@loc_C8E985:
    sta z:$89
    sta z:$96
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:$9C
    rts

sub_C8E990:
    .a8
    lda #$65
    jsl sub_C03884
    cmp a:$E1A7,x
    rep #$20
    .a16
    bcs @loc_C8E9C0
    lda a:$E1A8,x
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    jsl sub_C03884
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:$E1A8,x
    cmp #$03E7
    bcc @loc_C8E9BB
    lda #$03E7
@loc_C8E9BB:
    sta z:$94
    sep #$20
    .a8
    rts
@loc_C8E9C0:
    lda a:$E1A8,x
    lsr a
    lsr a
    clc
    adc a:$E1A8,x
    sta z:$A8
    sep #$20
    lda a:$E1A7,x
    sta z:$A6
    jsl sub_C05437
    rep #$20
    .a16
    lda z:$A4
    sta z:$94
    sep #$20
    .a8
    rts

sub_C8E9DF:
    rep #$20
    .a16
    lda z:$89
    sec
    sbc z:$94
    bpl @loc_C8E9EB
    lda #$0001
@loc_C8E9EB:
    bne @loc_C8E9F0
    lda #$0001
@loc_C8E9F0:
    sta z:$89
    clc
    adc a:$E1F1,x
    sta a:$E1F1,x
    sep #$20
    .a8
    rts

sub_C8E9FC:
    lda a:$E191,x
    .a8
    and #$FD
    sta a:$E191,x
    lda z:$9D
    cmp #$08
    bne @loc_C8EA29
@loc_C8EA0A:
    lda #$01
    sta a:$E1B2,x
    sta a:$E1B3,x
    sta a:$E1B4,x
    sta a:$E1B5,x
    sta a:$E1B6,x
    rep #$20
    .a16
    lda a:$E190,x
    and #$8400
    sta a:$E190,x
    sep #$20
    .a8
    rts
@loc_C8EA29:
    cmp #$04
    bcc @loc_C8EA36
    lda a:$E176,y
    cmp #$01
    bne @loc_C8EA36
    bra @loc_C8EA0A
@loc_C8EA36:
    rep #$20
    .a16
    lda z:$96
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:$A4
    lda #$05
    sta z:$B2
@loc_C8EA44:
    lda a:$E1B2,x
    sec
    sbc z:$A4
    bcs @loc_C8EA4E
    lda #$00
@loc_C8EA4E:
    bne @loc_C8EA52
    lda #$01
@loc_C8EA52:
    sta a:$E1B2,x
    inx
    dec z:$B2
    bne @loc_C8EA44
    ldx z:$85
    ldx z:$85
    ldy z:$83
    lda a:$E1B1,x
    ora #$04
    sta a:$E1B1,x
    rts

sub_C8EA69:
    .a8
    lda #$00
    sta f:WRDIVH
    lda z:$9D
    sta f:WRDIVL
    lda a:$E176,y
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
    sta z:$9D
    rts

sub_C8EA8B:
    ldx z:$85
    jsr sub_C8E8A0
    jsr sub_C8E8C0
    jsr sub_C8E9DF
    rts

sub_C8EA97:
    ldx z:$85
    jsr sub_C8E8A0
    jsr sub_C8E8C0
    jsr sub_C8E88E
    rts

sub_C8EAA3:
    .a8
    lda #$01
    pha
    bra loc_C8EABF

sub_C8EAA8:
    .a8
    lda #$04
    pha
    bra loc_C8EABF

sub_C8EAAD:
    .a8
    lda #$08
    pha
    bra loc_C8EABF

sub_C8EAB2:
    .a8
    lda #$02
    pha
    bra loc_C8EABF

sub_C8EAB7:
    .a8
    lda #$20
    pha
    bra loc_C8EABF

sub_C8EABC:
    .a8
    lda #$40
    pha

loc_C8EABF:
    ldx z:$85
    stz a:$E19D,x
    phy
    phx
    jsl sub_C04530
    plx
    ply
    .a8
    lda #$04
    sta z:$8F
    jsr sub_C8E8C0
    pla
    ora a:$E195,x
    sta a:$E195,x
    rep #$20
    .a16
    stz a:$CC78
    .i16
    ldy #$2ADD
    lda [$DC],y
    ldy z:$83
    ora a:$E199,x
    sta a:$E199,x
    sep #$20
    .a8
    jsr sub_C8EA69
    lda z:$9D
    inc a
    asl a
    asl a
    sta a:$E19D,x
    lda a:$E1AE,x
    and #$F0
    ora z:$9D
    sta a:$E1AE,x
    rts

sub_C8EB04:
    ldx z:$85
    .a8
    lda #$04
    sta z:$8F
    jsr sub_C8E8C0
    lda a:$E1B0,x
    and #$C3
    ora #$14
    sta a:$E1B0,x
    lda z:$9C
    sta a:$E1BB,x
    sta a:$E1BA,x
    rts

sub_C8EB20:
    ldx z:$85
    .a8
    lda #$04
    sta z:$8F
    jsr sub_C8E8C0
    lda a:$E1B0,x
    and #$FC
    ora #$01
    sta a:$E1B0,x
    lda z:$9C
    sta a:$E1BC,x
    rts

sub_C8EB39:
    ldx z:$85
    jsr sub_C8E8A0
    jsr sub_C8E8C0
    jsr sub_C8E9DF
    lda a:$E1B0,x
    .a8
    and #$FC
    ora #$02
    sta a:$E1B0,x
    lda z:$9C
    sta a:$E1BC,x
    rts

sub_C8EB54:
    ldx z:$85
    .a8
    lda #$20
    sta a:$E1F8,y
    jsr sub_C8E8A0
    jsr sub_C8E8C0
    lda a:$E192,x
    bit #$20
    rep #$20
    .a16
    beq @loc_C8EB77
    sep #$20
    .a8
    ldx z:$83
    jsr sub_C8E990
    rep #$20
    .a16
    ldx z:$83
    ldy z:$85
@loc_C8EB77:
    lda z:$89
    sec
    sbc z:$94
    bpl @loc_C8EB81
    lda #$0001
@loc_C8EB81:
    bne @loc_C8EB86
    lda #$0001
@loc_C8EB86:
    cmp a:$E182,x
    bcc @loc_C8EB8E
    lda a:$E182,x
@loc_C8EB8E:
    sta z:$A4
    sta a:$E1F1,x
    lda z:$A4
    clc
    adc a:$E1F3,y
    sta a:$E1F3,y
    sep #$20
    .a8
    rts

sub_C8EB9F:
    ldx z:$85
    .a8
    lda #$04
    sta z:$8F
    jsr sub_C8E8C0
    jsr sub_C8EA69
    jsr sub_C8E9FC
    jsl sub_C03F28
    rts

sub_C8EBB3:
    ldx z:$85
    .a8
    lda #$04
    sta z:$8F
    jsr sub_C8E8C0
    rep #$20
    .a16
    lda a:$E1F3,x
    clc
    adc z:$89
    sta a:$E1F3,x
    sep #$20
    .a8
    rts

sub_C8EBCA:
    ldx z:$85
    jsr sub_C8E8A0
    jsr sub_C8E8C0
    jsr sub_C8E9DF
    lda a:$E1B0,x
    .a8
    and #$3F
    ora #$80
    sta a:$E1B0,x
    lda z:$9C
    sta a:$E1B7,x
    rts

sub_C8EBE5:
    ldx z:$85
    jsr sub_C8E8A0
    jsr sub_C8E8C0
    jsr sub_C8E9DF
    jsr sub_C8E88E
    rts

sub_C8EBF4:
    ldx z:$85
    jsr sub_C8E8A0
    jsr sub_C8E8C0
    jsr sub_C8E88E
    rts

sub_C8EC00:
    ldx z:$85
    lda a:$E180,x
    .a8
    cmp #$EA
    beq @loc_C8EC0E
    jsl sub_C0599D
    rts
@loc_C8EC0E:
    lda a:$E1CA,x
    sta f:WRMPYA
    lda #$05
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    tax
    sep #$20
    .a8
    lda f:data_D03A51,x
    and #$0F
    cmp z:$9D
    beq @loc_C8EC33
    bcs @loc_C8EC3A
@loc_C8EC33:
    ldx z:$85
    lda #$FF
    sta a:$E184,x
@loc_C8EC3A:
    rts

sub_C8EC3B:
    ldx z:$85
    .a8
    lda #$20
    sta a:$E1F8,y
    jsr sub_C8E8A0
    jsr sub_C8E8C0
    rep #$20
    .a16
    lda z:$96
    sec
    sbc z:$94
    bpl @loc_C8EC54
    lda #$0000
@loc_C8EC54:
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$0A
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    lda a:$E192,x
    bit #$40
    bne @loc_C8EC90
    lda f:RDDIVL
    bne @loc_C8EC73
    lda #$01
@loc_C8EC73:
    cmp a:$E186,x
    bcc @loc_C8EC7B
    lda a:$E186,x
@loc_C8EC7B:
    sta z:$A4
    lda a:$E1F5,x
    clc
    adc z:$A4
    sta a:$E1F5,x
    lda a:$E1F6,y
    clc
    adc z:$A4
    sta a:$E1F6,y
    rts
@loc_C8EC90:
    lda f:RDDIVL
    bne @loc_C8EC98
    lda #$01
@loc_C8EC98:
    cmp a:$E186,y
    bcc @loc_C8ECA0
    lda a:$E186,y
@loc_C8ECA0:
    sta z:$A4
    lda a:$E1F5,y
    clc
    adc z:$A4
    sta a:$E1F5,y
    lda a:$E1F6,x
    clc
    adc z:$A4
    sta a:$E1F6,x
    rts

sub_C8ECB5:
    ldx z:$85
    .a8
    lda #$04
    sta z:$8F
    jsr sub_C8E8C0
    lda a:$E1B0,x
    and #$33
    ora #$48
    sta a:$E1B0,x
    lda z:$9C
    sta a:$E1B7,x
    sta a:$E1BB,x
    rts

sub_C8ECD1:
    ldx z:$85
    jsr sub_C8EA69
    lda z:$9D
    inc a
    asl a
    asl a
    asl a
    asl a
    sta z:$A4
    lda a:$E1AE,x
    .a8
    and #$0F
    ora z:$A4
    sta a:$E1AE,x
    rts

sub_C8ECEA:
    ldx z:$85
    lda a:$E1E4
    .a8
    cmp #$01
    beq @loc_C8ECF4
    rts
@loc_C8ECF4:
    stz a:$E19D
    lda #$04
    sta z:$8F
    jsr sub_C8E8C0
    lda z:$9C
    sta a:$CC78
    rts

sub_C8ED04:
    ldx z:$85
    lda a:$E1FB,x
    .a8
    bit #$C0
    beq @loc_C8ED52
    lda #$04
    sta z:$8F
    jsr sub_C8E8C0
    jsr sub_C8EA69
    jsr sub_C8E9FC
    lda a:$E191,x
    and #$7F
    sta a:$E191,x
    rep #$20
    .a16
    lda z:$89
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$09
    sec
    sbc z:$9D
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDDIVL
    sta a:$E1F3,x
    lda a:$E182,x
    bne @loc_C8ED4D
    inc a:$E182,x
@loc_C8ED4D:
    stz a:$E1F1,x
    sep #$20
    .a8
@loc_C8ED52:
    rts

sub_C8ED53:
    ldx z:$85
    jsr sub_C8EA69
    lda a:$E1B1,x
    .a8
    ora #$40
    sta a:$E1B1,x
    lda z:$9D
    inc a
    inc a
    sta a:$E1B8,x
    rts

sub_C8ED68:
    ldx z:$85
    lda a:$E1E4
    .a8
    cmp #$01
    beq @loc_C8ED72
    rts
@loc_C8ED72:
    stz a:$E19D
    lda #$04
    sta z:$8F
    jsr sub_C8E8C0
    lda z:$9C
    sta a:$CC79
    rts

sub_C8ED82:
    ldx z:$85
    jsr sub_C8EA69
    jsr sub_C8E8C0
    rep #$20
    .a16
    lda a:$E182,x
    clc
    adc a:$E184,x
    lsr a
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$0A
    sec
    sbc z:$9D
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDDIVL
    sta z:$89
    lda a:$E1FB,x
    bit #$0040
    php
    lda z:$89
    plp
    beq @loc_C8EDC1
    lda #$0001
@loc_C8EDC1:
    clc
    adc a:$E1F1,x
    sta a:$E1F1,x
    sep #$20
    .a8
    rts

sub_C8EDCB:
    ldx z:$85
    stz a:$E19B,x
    jsr sub_C8E8A0
    jsr sub_C8E8C0
    lda a:$E1FA,x
    .a8
    ora #$04
    sta a:$E1FA,x
    lda z:$9D
    cmp #$08
    bne @loc_C8EDFB
@loc_C8EDE4:
    lda #$01
    sta a:$E1B7,x
    sta a:$E1BA,x
    sta a:$E1BB,x
    sta a:$E1BC,x
    stz a:$E19D,x
    stz a:$E1B8,x
    jmp @loc_C8EE8D
@loc_C8EDFB:
    cmp #$04
    bcc @loc_C8EE08
    lda a:$E176,y
    cmp #$01
    bne @loc_C8EE08
    bra @loc_C8EDE4
@loc_C8EE08:
    rep #$20
    .a16
    lda a:$E1A8,x
    lsr a
    sta z:$A4
    lda z:$96
    lsr a
    lsr a
    sec
    sbc z:$A4
    bcs @loc_C8EE1C
    lda #$0000
@loc_C8EE1C:
    sep #$20
    .a8
    sta z:$A4
    lda a:$E1B7,x
    sec
    sbc z:$A4
    bcs @loc_C8EE2A
    lda #$00
@loc_C8EE2A:
    bne @loc_C8EE2E
    lda #$01
@loc_C8EE2E:
    sta a:$E1B7,x
    lda a:$E1BA,x
    sec
    sbc z:$A4
    bcs @loc_C8EE3B
    lda #$00
@loc_C8EE3B:
    bne @loc_C8EE3F
    lda #$01
@loc_C8EE3F:
    sta a:$E1BA,x
    lda a:$E1BB,x
    sec
    sbc z:$A4
    bcs @loc_C8EE4C
    lda #$00
@loc_C8EE4C:
    bne @loc_C8EE50
    lda #$01
@loc_C8EE50:
    sta a:$E1BB,x
    lda a:$E1BC,x
    sec
    sbc z:$A4
    bcs @loc_C8EE5D
    lda #$00
@loc_C8EE5D:
    bne @loc_C8EE61
    lda #$01
@loc_C8EE61:
    sta a:$E1BC,x
    ldx z:$85
    lda z:$9D
    inc a
    asl a
    asl a
    sta z:$A4
    lda a:$E19D,x
    sec
    sbc z:$A4
    bpl @loc_C8EE77
    lda #$00
@loc_C8EE77:
    sta a:$E19D,x
    lda z:$9D
    inc a
    inc a
    sta z:$A4
    lda a:$E1B8,x
    sec
    sbc z:$A4
    bpl @loc_C8EE8A
    lda #$00
@loc_C8EE8A:
    sta a:$E1B8,x
@loc_C8EE8D:
    lda a:$E1B8,x
    bne @loc_C8EE9A
    lda a:$E1B1,x
    and #$BF
    sta a:$E1B1,x
@loc_C8EE9A:
    lda a:$E19D,x
    bne @loc_C8EEAB
    lda a:$E1FA,x
    ora #$04
    sta a:$E1FA,x
    jsl sub_C04530
@loc_C8EEAB:
    lda a:$E1B1,x
    bit #$40
    beq @loc_C8EEB6
    jsl sub_C05BB6
@loc_C8EEB6:
    rts

sub_C8EEB7:
    ldx z:$85
    .a8
    lda #$04
    sta z:$8F
    jsr sub_C8E8C0
    lda a:$E1B1,x
    ora #$10
    sta a:$E1B1,x
    rep #$20
    .a16
    lda a:$E1A5,x
    lsr a
    sta f:WRDIVL
    sep #$20
    .a8
    lda a:$E176,y
    sta f:WRDIVB
    rep #$20
    .a16
    lda a:$E184,x
    cmp z:$89
    bcs @loc_C8EEE6
    sta z:$89
@loc_C8EEE6:
    lda z:$89
    sta a:$E1BD,x
    sep #$20
    .a8
    lda f:RDDIVL
    sta a:$E1BF,x
    rts

sub_C8EEF5:
    ldx z:$85
    jsr sub_C8E8A0
    jsr sub_C8E8C0
    .a8
    lda #$08
    jsl sub_C03884
    rep #$20
    .a16
    and #$000F
    sep #$20
    .a8
    pha
    jsl sub_C05BA4
    lda #$00
    xba
    pla
    asl a
    tax
    jsr (.loword(data_C8EF19),x)
    rts

data_C8EF19:
    .addr .loword(sub_C8EF2B)
    .addr .loword(sub_C8EF48)
    .addr .loword(sub_C8EF5E)
    .addr .loword(sub_C8EF74)
    .addr .loword(sub_C8EF8A)
    .addr .loword(sub_C8EFA0)
    .addr .loword(sub_C8EFB6)
    .addr .loword(sub_C8EFD0)
    .addr .loword(sub_C8EFE6)

sub_C8EF2B:
    .i16
    ldy #$0A00
    sty z:$CC
@loc_C8EF30:
    ldy z:$CC
    lda a:$E191,y
    bmi @loc_C8EF41
    rep #$20
    .a16
    lda a:$E184,y
    sta a:$E1F3,y
    sep #$20
    .a8
@loc_C8EF41:
    dec z:$CD
    dec z:$CD
    bpl @loc_C8EF30
    rts

sub_C8EF48:
    ldx z:$85
    lda z:$9C
    sta a:$E1B7,x
    sta a:$E1BA,x
    sta a:$E1BB,x
    sta a:$E1BC,x
    .a8
    lda #$55
    sta a:$E1B0,x
    rts

sub_C8EF5E:
    ldx z:$85
    lda z:$9C
    sta a:$E1B7,x
    sta a:$E1BA,x
    sta a:$E1BB,x
    sta a:$E1BC,x
    .a8
    lda #$AA
    sta a:$E1B0,x
    rts

sub_C8EF74:
    .i16
    ldy #$0A00
    sty z:$CC
@loc_C8EF79:
    ldy z:$CC
    lda a:$E190,y
    .a8
    ora #$80
    sta a:$E190,y
    dec z:$CD
    dec z:$CD
    bpl @loc_C8EF79
    rts

sub_C8EF8A:
    .i16
    ldy #$0A00
    sty z:$CC
@loc_C8EF8F:
    ldy z:$CC
    lda a:$E191,y
    .a8
    ora #$10
    sta a:$E191,y
    dec z:$CD
    dec z:$CD
    bpl @loc_C8EF8F
    rts

sub_C8EFA0:
    .i16
    ldy #$0400
    sty z:$CC
@loc_C8EFA5:
    ldy z:$CC
    lda a:$E191,y
    .a8
    ora #$02
    sta a:$E191,y
    dec z:$CD
    dec z:$CD
    bpl @loc_C8EFA5
    rts

sub_C8EFB6:
    .i16
    ldy #$0600
    sty z:$CC
@loc_C8EFBB:
    ldy z:$CC
    lda a:$E191,y
    .a8
    ora #$08
    sta a:$E191,y
    inc z:$CD
    inc z:$CD
    lda z:$CD
    cmp #$0C
    bne @loc_C8EFBB
    rts

sub_C8EFD0:
    .i16
    ldy #$0A00
    sty z:$CC
@loc_C8EFD5:
    ldy z:$CC
    lda a:$E190,y
    .a8
    ora #$10
    sta a:$E190,y
    dec z:$CD
    dec z:$CD
    bpl @loc_C8EFD5
    rts

sub_C8EFE6:
    ldy z:$83
    lda a:$E187,y
    lsr a
    sta a:$E187,y
    rts
