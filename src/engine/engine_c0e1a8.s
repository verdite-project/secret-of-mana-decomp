; engine/engine_c0e1a8.s
; C0:E1A8-C0:F1AE  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export sub_C0E1A8, sub_C0E2A8, sub_C0E2E1, sub_C0E324, sub_C0E328, sub_C0E32C, sub_C0E351
.export sub_C0E355, sub_C0E38E, sub_C0E640, sub_C0E8D7, sub_C0E9F4, sub_C0E9F8, sub_C0EA19
.export sub_C0EA3D, sub_C0EB02, sub_C0EB06, sub_C0ED08, sub_C0EDD7

sub_C0E1A8:
    rep #$30
    .a16
    .i16
    lda a:$E802
    sta z:$0D
    lda #$0000
    ldx #$11FE
@loc_C0E1B5:
    sta a:$E600,x
    sta a:$E600,x
    dex
    dex
    bpl @loc_C0E1B5
    ldx #$00FE
@loc_C0E1C2:
    sta a:$C800,x
    sta a:$C900,x
    sta a:$CA00,x
    dex
    dex
    bpl @loc_C0E1C2
    ldx #$003E
@loc_C0E1D2:
    sta a:$CB00,x
    dex
    dex
    bpl @loc_C0E1D2
    sep #$20
    .a8
    bit z:$ED
    rep #$20
    .a16
    bpl @loc_C0E238
    lda #$0E60
    sta a:$E66E
    lda #$0EC0
    sta a:$E86E
    lda #$0F20
    sta a:$EA6E
    lda #$0D60
    sta a:$E66C
    lda #$0DB0
    sta a:$E86C
    lda #$0E00
    sta a:$EA6C
    lda #$0A40
    eor z:$98
    sta a:$E68A
    lda #$08C8
    eor z:$98
    sta a:$E686
    lda #$0C68
    eor z:$98
    sta a:$E88A
    lda #$08EC
    eor z:$98
    sta a:$E886
    lda #$0EA0
    eor z:$98
    sta a:$EA8A
    lda #$0920
    eor z:$98
    sta a:$EA86
    jmp sub_C0E2A8
@loc_C0E238:
    lda #$0E60
    sta a:$E66E
    lda #$0E80
    sta a:$E86E
    lda #$0EA0
    sta a:$EA6E
    lda #$0EC0
    sta a:$EC6E
    lda #$0EE0
    sta a:$EE6E
    lda #$0F00
    sta a:$F06E
    lda #$0F20
    sta a:$F26E
    lda #$0F40
    sta a:$F46E
    lda #$0F60
    sta a:$F66E
    lda #$0840
    eor z:$98
    sta a:$E68A
    clc
    adc #$0008
    sta a:$E88A
    adc #$0018
    sta a:$EA8A
    adc #$0008
    sta a:$EC8A
    adc #$0018
    sta a:$EE8A
    adc #$0008
    sta a:$F08A
    adc #$0018
    sta a:$F28A
    adc #$0008
    sta a:$F48A
    adc #$0018
    sta a:$F68A
    rts

sub_C0E2A8:
    rep #$30
    .a16
    .i16
    lda #$00A2
    ldy z:$98
    beq @loc_C0E2B4
    eor #$0080
@loc_C0E2B4:
    sta a:$E6F8
    clc
    adc #$0020
    sta a:$E8F8
    clc
    adc #$0020
    sta a:$EAF8
    lda #$0082
    ldy z:$98
    beq @loc_C0E2CF
    eor #$0080
@loc_C0E2CF:
    sta a:$E6FA
    clc
    adc #$000A
    sta a:$E8FA
    clc
    adc #$000A
    sta a:$EAFA
    rts

sub_C0E2E1:
    rep #$20
    .a16
    lda a:$E002,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$007F
    sta z:$00
    lda a:$E004,x
    lsr a
    lsr a
    lsr a
    lsr a
    xba
    and #$7F00
    ora z:$00
    phy
    ldy a:$E034,x
    sta a:$C80A,y
    sep #$20
    .a8
    lda a:$E00B,x
    and #$80
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$00
    lda a:$C80C,y
    and #$F7
    ora z:$00
    sta a:$C80C,y
    lda a:$C800,y
    and #$7F
    sta a:$C800,y
    ply
    rts

sub_C0E324:
    jsr sub_C0E640
    rtl

sub_C0E328:
    jsr sub_C0E32C
    rtl

sub_C0E32C:
    sep #$20
    .a8
    lda z:$ED
    pha
    lda #$40
    sta z:$ED
    jsr sub_C0E355
    sep #$20
    lda #$01
    sta z:$7D
    stz z:$7C
    lda #$10
    sta z:$5A
    lda #$01
    sta z:$59
    jsr sub_C0E38E
    sep #$20
    pla
    sta z:$ED
    rts

sub_C0E351:
    jsr sub_C0E355
    rtl

sub_C0E355:
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$E0FF
@loc_C0E35D:
    sta a:oamBuffer,x
    inx
    inx
    inx
    inx
    cpx #$0200
    bcc @loc_C0E35D
    sep #$30
    .a8
    .i8
    ldx #$3F
    lda #$00
@loc_C0E36F:
    sta a:oamHighBuffer,x
    dex
    bpl @loc_C0E36F
    stz z:$7C
    stz z:$7D
    stz z:$5A
    lda #$01
    stz z:$59
    jmp sub_C0E8D7

sub_C0E382:
    dec a
    dec a
    sta a:$E00F,x
    bmi @loc_C0E38C
    .a8
    cmp #$01
    rts
@loc_C0E38C:
    clc
    rts

sub_C0E38E:
    jsl Hud_DrawIconSpritesFar
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$10
    .i16
    ldy a:$057E
    beq @loc_C0E3AE
    dey
    dey
@loc_C0E3A2:
    ldx a:$0540,y
    phy
    jsr sub_C0E3CF
    ply
    dey
    dey
    bpl @loc_C0E3A2
@loc_C0E3AE:
    ldy a:$053E
    beq @loc_C0E3C1
    dey
    dey
@loc_C0E3B5:
    ldx a:$0500,y
    phy
    jsr sub_C0E3CF
    ply
    dey
    dey
    bpl @loc_C0E3B5
@loc_C0E3C1:
    sep #$20
    bit z:$5C
    bpl @loc_C0E3CD
    rep #$20
    .a16
    jsl sub_C2000C
@loc_C0E3CD:
    plb
    rts

sub_C0E3CF:
    sep #$20
    .a8
    stx z:$14
    .i16
    cpx #$0600
    bcc @loc_C0E3FE
    bit z:$5C
    bpl @loc_C0E3FE
    lda a:$E000,x
    beq @loc_C0E403
    cpx #$0C00
    bcs @loc_C0E3F0
    lda a:$E060,x
    beq @loc_C0E3F0
    phx
    jsr sub_C0E4C1
    plx
@loc_C0E3F0:
    rep #$20
    .a16
    txa
    sec
    sbc #$0600
    lsr a
    xba
    jsl sub_C20006
    rts
@loc_C0E3FE:
    lda a:$E000,x
    bne @loc_C0E404
@loc_C0E403:
    rts
@loc_C0E404:
    bmi @loc_C0E403
    phx
    jsr sub_C0E40E
    plx
    brl sub_C0E760

sub_C0E40E:
    sep #$20
    .a8
    lda a:$E00B,x
    bpl @loc_C0E443
    rep #$20
    .a16
    lda a:$E002,x
    sec
    sbc z:$AC
    sta a:$E020,x
    bcs @loc_C0E42C
    adc z:$C0
    cmp #$0180
    bcs @loc_C0E42C
    sta a:$E020,x
@loc_C0E42C:
    lda a:$E004,x
    sec
    sbc z:$AE
    sta a:$E022,x
    bcs @loc_C0E46F
    adc z:$C2
    cmp #$0140
    bcs @loc_C0E46F
    sta a:$E022,x
    bra @loc_C0E46F
@loc_C0E443:
    rep #$20
    lda a:$E002,x
    sec
    sbc z:$A8
    sta a:$E020,x
    bcs @loc_C0E45A
    adc z:$C0
    cmp #$0180
    bcs @loc_C0E45A
    sta a:$E020,x
@loc_C0E45A:
    lda a:$E004,x
    sec
    sbc z:$AA
    sta a:$E022,x
    bcs @loc_C0E46F
    adc z:$C2
    cmp #$0140
    bcs @loc_C0E46F
    sta a:$E022,x
@loc_C0E46F:
    sep #$20
    .a8
    lda a:$E00F,x
    beq @loc_C0E47C
    jsr sub_C0E382
    bcc @loc_C0E47C
@loc_C0E47B:
    rts
@loc_C0E47C:
    lda a:$E00E,x
    beq @loc_C0E4B2
    asl a
    bcs @loc_C0E47B
    and #$06
    beq @loc_C0E4B2
    dec a:$E039,x
    bne @loc_C0E497
    lda a:$E00E,x
    and #$F0
    sta a:$E00E,x
    bra @loc_C0E4B2
@loc_C0E497:
    lda z:$F4
    lsr a
    bcs @loc_C0E4B2
    lda a:$E00E,x
    pha
    and #$01
    eor a:$E020,x
    sta a:$E020,x
    pla
    and #$02
    lsr a
    eor a:$E022,x
    sta a:$E022,x
@loc_C0E4B2:
    sep #$20
    lda a:$E061,x
    beq sub_C0E4C1
    bit z:$ED
    bvs sub_C0E4C1
    jsl sub_C2C3C1

sub_C0E4C1:
    sep #$20
    .a8
    lda a:$E084,x
    and #$0F
    sta z:$02
    beq @loc_C0E4E8
    bit z:$ED
    bmi @loc_C0E4EB
    bvs @loc_C0E4E8
    .i16
    cpx #$0600
    bcs @loc_C0E4E8
    lda a:$E02F,x
    bne @loc_C0E553
    lda a:$E060,x
    bne @loc_C0E4F0
    lda a:$E191,x
    bit #$C5
    bne @loc_C0E553
@loc_C0E4E8:
    brl loc_C0E8C6
@loc_C0E4EB:
    lda a:$E060,x
    beq @loc_C0E553
@loc_C0E4F0:
    cmp #$E0
    bne @loc_C0E4F7
    jmp sub_C0E88A
@loc_C0E4F7:
    cmp #$20
    beq @loc_C0E553
    cmp #$40
    beq @loc_C0E527
    cmp #$80
    beq @loc_C0E527
    lda a:$E00E,x
    bit #$20
    beq @loc_C0E511
    lda z:$F4
    lsr a
    bcc @loc_C0E511
    bcs @loc_C0E4E8
@loc_C0E511:
    lda a:$E110,x
    cmp #$05
    bcc @loc_C0E520
    bit a:$E114,x
    bvc @loc_C0E520
    brl sub_C0E6CF
@loc_C0E520:
    lda a:$E028,x
    bit #$20
    bne @loc_C0E57C
@loc_C0E527:
    rep #$20
    .a16
    lda a:$E118,x
    clc
    adc a:$E020,x
    sta z:$04
    lda a:$E074,x
    and #$007F
    clc
    adc a:$E045,x
    eor #$FFFF
    sec
    adc a:$E11A,x
    adc a:$E022,x
    sta z:$06
    txa
    ora #$E0D0
    tax
    jsr sub_C0E640
    brl loc_C0E8C6
@loc_C0E553:
    lda a:$E024,x
    bpl @loc_C0E565
    rep #$20
    txa
    ora #$E0D0
    tay
    jsr sub_C0E5F5
    brl sub_C0E5CE
@loc_C0E565:
    jsr sub_C0E5CE
    rep #$20
    ldx z:$14
    lda a:$E084,x
    and #$000F
    sta z:$02
    txa
    ora #$E0D0
    tay
    brl sub_C0E5F5
@loc_C0E57C:
    .a8
    bit #$10
    beq @loc_C0E5AF
    rep #$20
    .a16
    ldy a:$E10C,x
    lda a:$E118,x
    clc
    adc a:$E020,y
    sta z:$04
    lda a:$E074,y
    and #$007F
    clc
    adc a:$E045,y
    eor #$FFFF
    sec
    adc a:$E11A,x
    adc a:$E022,y
    sta z:$06
    txa
    ora #$E0D0
    tax
    jsr sub_C0E640
    brl loc_C0E8C6
@loc_C0E5AF:
    rep #$20
    lda a:$E118,x
    clc
    adc #$0080
    sta z:$04
    lda a:$E11A,x
    clc
    adc #$0070
    sta z:$06
    txa
    ora #$E0D0
    tax
    jsr sub_C0E640
    brl loc_C0E8C6

sub_C0E5CE:
    sep #$20
    .a8
    ldx z:$14
    lda a:$E00E,x
    beq @loc_C0E5E0
    asl a
    bpl @loc_C0E5E0
    lda z:$F4
    lsr a
    bcc @loc_C0E5E0
@loc_C0E5DF:
    rts
@loc_C0E5E0:
    rep #$20
    .a16
    lda a:$E083,x
    and #$000F
    sta z:$02
    beq @loc_C0E5DF
    lda z:$14
    ora #$0090
    ora #$E000
    tay

sub_C0E5F5:
    ldx z:$14
    lda a:$E020,x
    sta z:$04
    lda a:$E074,x
    .a16
    and #$007F
    clc
    adc a:$E045,x
    eor #$FFFF
    sec
    adc a:$E022,x
    sta z:$06
    sep #$20
    .a8
    lda a:$E00D,x
    beq @loc_C0E63F
    sec
    sbc #$10
    sta a:$E00D,x
    bcs @loc_C0E625
    lda #$00
    sta a:$E00D,x
    bra @loc_C0E63F
@loc_C0E625:
    lsr a
    bcc @loc_C0E633
    pha
    lda z:$F4
    and #$01
    asl a
    eor z:$04
    sta z:$04
    pla
@loc_C0E633:
    lsr a
    bcc @loc_C0E63F
    lda z:$F4
    and #$01
    asl a
    eor z:$06
    sta z:$06
@loc_C0E63F:
    tyx

sub_C0E640:
    sep #$20
    .a8
    ldy z:$7C
    .i16
    cpy #$0200
    bcs @loc_C0E662
    lda #$00
    xba
    lda a:$0001,x
    rep #$20
    .a16
    bpl @loc_C0E656
    ora #$FF00
@loc_C0E656:
    clc
    adc z:$06
    bmi @loc_C0E663
    cmp #$00E0
    bcc @loc_C0E668
    bcs @loc_C0E6C1
@loc_C0E662:
    rts
@loc_C0E663:
    cmp #$FFF0
    bcc @loc_C0E6C1
@loc_C0E668:
    sep #$20
    .a8
    sta a:oamBuffer+1,y
    lda #$00
    xba
    lda a:$0000,x
    rep #$20
    .a16
    bpl @loc_C0E67A
    ora #$FF00
@loc_C0E67A:
    clc
    adc z:$04
    bmi @loc_C0E686
    cmp #$0100
    bcc @loc_C0E68B
    bcs @loc_C0E6C1
@loc_C0E686:
    cmp #$FFF0
    bcc @loc_C0E6C1
@loc_C0E68B:
    sep #$20
    .a8
    sta a:oamBuffer,y
    xba
    beq @loc_C0E6A3
    lda #$00
    xba
    lda z:$5A
    tay
    lda a:oamHighBuffer,y
    eor z:$59
    sta a:oamHighBuffer,y
    ldy z:$7C
@loc_C0E6A3:
    rep #$20
    .a16
    lda a:$0002,x
    sta a:oamBuffer+2,y
    tya
    clc
    adc #$0004
    tay
    sty z:$7C
    sep #$20
    .a8
    lda z:$59
    asl a
    asl a
    bcc @loc_C0E6BF
    inc z:$5A
    lda #$01
@loc_C0E6BF:
    sta z:$59
@loc_C0E6C1:
    sep #$20
    dec z:$02
    beq @loc_C0E6CE
    inx
    inx
    inx
    inx
    brl sub_C0E640
@loc_C0E6CE:
    rts

sub_C0E6CF:
    .a8
    cmp #$05
    bne @loc_C0E704
    ldx z:$14
    lda a:$E116,x
    and #$0F
    sta z:$02
    rep #$20
    .a16
    lda a:$E020,x
    sta z:$04
    lda a:$E074,x
    and #$007F
    clc
    adc #$0060
    adc a:$E045,x
    eor #$FFFF
    adc a:$E022,x
    sta z:$06
    lda z:$14
    ora #$E0D0
    tax
    jsr sub_C0E640
    brl loc_C0E8C6
@loc_C0E704:
    lda a:$E116,x
    pha
    .a8
    and #$0F
    cmp #$06
    bcc @loc_C0E710
    lda #$05
@loc_C0E710:
    sta z:$02
    pla
    rep #$20
    .a16
    bcc @loc_C0E724
    and #$000F
    sbc #$0005
    asl a
    asl a
    adc #$00D0
    bra @loc_C0E727
@loc_C0E724:
    lda #$00D0
@loc_C0E727:
    ora z:$14
    ora #$E000
    tay
    lda a:$E028,x
    and #$0030
    cmp #$0030
    bne @loc_C0E73E
    rep #$20
    lda a:$E10C,x
    tax
@loc_C0E73E:
    lda a:$E020,x
    sta z:$04
    lda a:$E074,x
    and #$007F
    adc a:$E045,x
    eor #$FFFF
    adc a:$E022,x
    sta z:$06
    ldx z:$14
    jsl sub_C2AB54
    jsr sub_C0E640
    brl loc_C0E8C6

sub_C0E760:
    sep #$20
    .a8
    .i16
    ldy #$FFF8
    sty z:$04
    lda a:$E00F,x
    beq @loc_C0E76D
@loc_C0E76C:
    rts
@loc_C0E76D:
    sep #$20
    lda a:$CF01
    bit #$06
    beq @loc_C0E785
    bit #$04
    beq @loc_C0E780
    cpx z:$D4
    beq @loc_C0E76C
    bne @loc_C0E785
@loc_C0E780:
    cpx #$0600
    bcc @loc_C0E76C
@loc_C0E785:
    lda a:$E00E,x
    bmi @loc_C0E76C
    lda a:$E074,x
    bpl @loc_C0E76C
    stz z:$0E
    lda a:$E08E,x
    beq @loc_C0E79C
    asl a
    asl a
    asl a
    asl a
    bra @loc_C0E79F
@loc_C0E79C:
    lda a:$E08B,x
@loc_C0E79F:
    and #$30
    sta z:$0F
    lda a:$E089,x
    and #$03
    beq @loc_C0E7B2
    dec a
    beq @loc_C0E7BD
    dec a
    beq @loc_C0E7D3
    bra @loc_C0E7E9
@loc_C0E7B2:
    rep #$20
    .a16
    lda #$0200
    ldy #$FFF8
    brl sub_C0E807
@loc_C0E7BD:
    rep #$20
    lda #$0202
    ldy #$FFF0
    jsr sub_C0E807
    rep #$20
    lda #$4202
    ldy #$0000
    brl sub_C0E807
@loc_C0E7D3:
    rep #$20
    lda #$0204
    ldy #$FFF0
    jsr sub_C0E807
    rep #$20
    lda #$4204
    ldy #$0000
    brl sub_C0E807
@loc_C0E7E9:
    rep #$20
    lda #$0206
    ldy #$FFE8
    jsr sub_C0E807
    rep #$20
    lda #$0208
    ldy #$FFF8
    jsr sub_C0E807
    rep #$20
    lda #$4206
    ldy #$0008

sub_C0E807:
    ora z:$98
    sty z:$02
    ora z:$0E
    sta z:$00
    lda z:$04
    clc
    adc a:$E022,x
    bmi @loc_C0E81D
    .a16
    cmp #$00E0
    bcc @loc_C0E829
@loc_C0E81C:
    rts
@loc_C0E81D:
    cmp #$FFF0
    bcs @loc_C0E829
    adc z:$C2
    cmp #$00E0
    bcs @loc_C0E81C
@loc_C0E829:
    sep #$20
    .a8
    sta z:$08
    rep #$20
    .a16
    lda z:$02
    clc
    adc a:$E020,x
    bmi @loc_C0E83D
    cmp #$0100
    bcc @loc_C0E849
@loc_C0E83C:
    rts
@loc_C0E83D:
    cmp #$FFE0
    bcs @loc_C0E849
    adc z:$C0
    cmp #$0100
    bcs @loc_C0E83C
@loc_C0E849:
    sep #$20
    .a8
    ldy z:$7C
    .i16
    cpy #$0200
    bcs @loc_C0E83C
    sta a:oamBuffer,y
    lda z:$08
    sta a:oamBuffer+1,y
    xba
    beq @loc_C0E86D
    lda #$00
    xba
    lda z:$5A
    tay
    lda a:oamHighBuffer,y
    eor z:$59
    sta a:oamHighBuffer,y
    ldy z:$7C
@loc_C0E86D:
    rep #$20
    .a16
    lda z:$00
    sta a:oamBuffer+2,y
    tya
    clc
    adc #$0004
    sta z:$7C
    sep #$20
    .a8
    lda z:$59
    asl a
    asl a
    bcc @loc_C0E887
    inc z:$5A
    lda #$01
@loc_C0E887:
    sta z:$59
    rts

sub_C0E88A:
    rep #$20
    .a16
    lda #$0000
    ora z:$14
    tay
    jsl Spell_GetMissileSprite
    bcc @loc_C0E89B
    jsr sub_C0E640
@loc_C0E89B:
    rep #$20
    lda #$0010
    ora z:$14
    tay
    jsl Spell_GetMissileSprite
    bcc @loc_C0E8AC
    jsr sub_C0E640
@loc_C0E8AC:
    rep #$20
    lda #$0020
    ora z:$14
    tay
    jsl Spell_GetMissileSprite
    bcc @loc_C0E8BD
    jsr sub_C0E640
@loc_C0E8BD:
    jsl Spell_GetTripleSprite
    bcc loc_C0E8C6
    jsr sub_C0E640

loc_C0E8C6:
    sep #$20
    .a8
    ldx z:$14
    .i16
    cpx #$0600
    bcc @loc_C0E8D3
    bit z:$5C
    bmi @loc_C0E8D6
@loc_C0E8D3:
    brl sub_C0E5CE
@loc_C0E8D6:
    rts

sub_C0E8D7:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    phd
    lda #$7E
    pha
    plb
    ldy #$0000
    sty a:$053E
    sty a:$057E
    ldy #$1600
    bit z:$ED
    bpl @loc_C0E8F8
    bit z:$5C
    bmi @loc_C0E8F8
    ldy #$0A00
@loc_C0E8F8:
    sep #$20
    lda a:$E000,y
    bne @loc_C0E903
    rep #$20
    .a16
    beq @loc_C0E92B
@loc_C0E903:
    lda a:$E00B,y
    lsr a
    rep #$20
    lda #$0500
    bcc @loc_C0E911
    lda #$0540
@loc_C0E911:
    tcd
    lda a:$E022,y
    ldx z:$3E
    beq @loc_C0E923
@loc_C0E919:
    cmp z:$1E,x
    bcs @loc_C0E936
    dex
    dex
    bne @loc_C0E919
    beq @loc_C0E936
@loc_C0E923:
    sta z:$20,x
    sty z:$00,x
@loc_C0E927:
    inc z:$3E
    inc z:$3E
@loc_C0E92B:
    tya
    sec
    sbc #$0200
    tay
    bpl @loc_C0E8F8
    pld
    plb
    rts
@loc_C0E936:
    cpx z:$3E
    beq @loc_C0E923
    stx z:$1E
    pha
    lda z:$3E
    sec
    sbc z:$1E
    lsr a
    dec a
    beq @loc_C0E958
    cmp #$0008
    bcs @loc_C0E96A
    cmp #$0004
    bcs @loc_C0E95F
    cmp #$0002
    bcs @loc_C0E95B
    brl @loc_C0E9DC
@loc_C0E958:
    brl @loc_C0E9E4
@loc_C0E95B:
    beq @loc_C0E9D4
    bra @loc_C0E9CC
@loc_C0E95F:
    beq @loc_C0E9C4
    cmp #$0006
    bcc @loc_C0E9BC
    beq @loc_C0E9B4
    bra @loc_C0E9AC
@loc_C0E96A:
    beq @loc_C0E9A4
    cmp #$000C
    bcs @loc_C0E97A
    cmp #$000A
    bcc @loc_C0E99C
    beq @loc_C0E994
    bra @loc_C0E98C
@loc_C0E97A:
    beq @loc_C0E984
    lda z:$1A,x
    sta z:$1C,x
    lda z:$3A,x
    sta z:$3C,x
@loc_C0E984:
    lda z:$18,x
    sta z:$1A,x
    lda z:$38,x
    sta z:$3A,x
@loc_C0E98C:
    lda z:$16,x
    sta z:$18,x
    lda z:$36,x
    sta z:$38,x
@loc_C0E994:
    lda z:$14,x
    sta z:$16,x
    lda z:$34,x
    sta z:$36,x
@loc_C0E99C:
    lda z:$12,x
    sta z:$14,x
    lda z:$32,x
    sta z:$34,x
@loc_C0E9A4:
    lda z:$10,x
    sta z:$12,x
    lda z:$30,x
    sta z:$32,x
@loc_C0E9AC:
    lda z:$0E,x
    sta z:$10,x
    lda z:$2E,x
    sta z:$30,x
@loc_C0E9B4:
    lda z:$0C,x
    sta z:$0E,x
    lda z:$2C,x
    sta z:$2E,x
@loc_C0E9BC:
    lda z:$0A,x
    sta z:$0C,x
    lda z:$2A,x
    sta z:$2C,x
@loc_C0E9C4:
    lda z:$08,x
    sta z:$0A,x
    lda z:$28,x
    sta z:$2A,x
@loc_C0E9CC:
    lda z:$06,x
    sta z:$08,x
    lda z:$26,x
    sta z:$28,x
@loc_C0E9D4:
    lda z:$04,x
    sta z:$06,x
    lda z:$24,x
    sta z:$26,x
@loc_C0E9DC:
    lda z:$02,x
    sta z:$04,x
    lda z:$22,x
    sta z:$24,x
@loc_C0E9E4:
    lda z:$00,x
    sta z:$02,x
    lda z:$20,x
    sta z:$22,x
    pla
    sta z:$20,x
    sty z:$00,x
    brl @loc_C0E927

sub_C0E9F4:
    jsr sub_C0EA19
    rtl

sub_C0E9F8:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$10
    .i16
    ldx #$0000
    jsr sub_C0EA19
    rep #$10
    ldx #$0200
    jsr sub_C0EA19
    rep #$10
    ldx #$0400
    jsr sub_C0EA19
    plb
    rts

sub_C0EA19:
    stx z:$14
    sep #$20
    .a8
    stz a:$E084,x
    stz a:$E00C,x
    jsr sub_C0EA41
    rep #$20
    .a16
    lda #$0040
    sta z:$08
    ldy z:$00
    stz z:$00
    lda #$00D4
    jsl Gfx_ExpandTilesForActor
    jsl Actor_LoadBaseColorSetFar
    rts

sub_C0EA3D:
    jsr sub_C0EA41
    rtl

sub_C0EA41:
    phy
    txy
    rep #$20
    .a16
    lda a:$E1E3,x
    and #$00FF
    asl a
    asl a
    sta z:$00
    asl a
    asl a
    sec
    sbc z:$00
    tax
    sep #$20
    .a8
    lda a:$E069,y
    bne @loc_C0EA63
    lda f:data_D01004,x
    sta a:$E069,y
@loc_C0EA63:
    lda f:Stats_Weapons,x
    sta a:$E068,y
    xba
    lda f:data_D01003,x
    rep #$20
    .a16
    pha
    tya
    lsr a
    lsr a
    lsr a
    tax
    pla
    sep #$20
    .a8
    sta a:$D030,x
    cmp #$04
    bcc @loc_C0EA85
    clc
    adc #$12
    xba
@loc_C0EA85:
    xba
    rep #$20
    .a16
    and #$00FF
    .i16
    cpy #$0600
    bcs @loc_C0EAAE
    pha
    lda a:$E068,y
    xba
    and #$FF00
    sta z:$00
    xba
    asl a
    asl a
    asl a
    asl a
    eor #$FFFF
    inc a
    clc
    adc z:$00
    clc
    adc a:$E077,y
    sta a:$E065,y
    pla
@loc_C0EAAE:
    pha
    asl a
    asl a
    tax
    lda f:data_D4C000,x
    asl a
    asl a
    asl a
    sta z:$00
    asl a
    clc
    adc z:$00
    sta z:$00
    lda f:data_D4C002,x
    sta a:$E06A,y
    pla
    cpy #$0600
    bcc @loc_C0EADC
    lda a:$E1E3,y
    asl a
    lda a:$E07B,y
    bcc @loc_C0EAFC
    lda a:$E07D,y
    bra @loc_C0EAFC
@loc_C0EADC:
    pha
    cmp #$0008
    bcc @loc_C0EAE5
    lda #$0000
@loc_C0EAE5:
    xba
    cpy #$0400
    bcc @loc_C0EAEF
    clc
    adc #$0800
@loc_C0EAEF:
    adc #$1040
    sta a:$E07E,y
    pla
    asl a
    tax
    lda f:data_D0FFD0,x
@loc_C0EAFC:
    tyx
    sta a:$E02A,x
    ply
    rts

sub_C0EB02:
    jsr sub_C0F645
    rtl

sub_C0EB06:
    sep #$30
    .a8
    .i8
    phb
    lda #$7E
    pha
    plb
    jsr sub_C0EB18
    jsr sub_C0EE8C
    jsr sub_C0FB8F
    plb
    rts

sub_C0EB18:
    rep #$10
    .i16
    sep #$20
    .a8
    lda z:$4E
    beq @loc_C0EB23
    jsr sub_C0F025
@loc_C0EB23:
    ldx #$0000
    jsr sub_C0EB36
    ldx #$0200
    jsr sub_C0EB36
    ldx #$0400
    jsr sub_C0EB36

loc_C0EB35:
    rts

sub_C0EB36:
    sep #$20
    .a8
    lda a:$E00F,x
    bne loc_C0EB35
    lda a:$E000,x
    beq loc_C0EB35
    bmi loc_C0EB35
    lda a:$E061,x
    beq @loc_C0EB4D
    jsl sub_C2C221
@loc_C0EB4D:
    sep #$20
    lda a:$E1ED,x
    beq @loc_C0EB68
    sta z:$00
    lda a:$E01C,x
    bit #$A0
    bne @loc_C0EB68
    lda z:$00
    dec a
    sta a:$E1ED,x
    jsr sub_C0EBB6
    sep #$20
@loc_C0EB68:
    lda a:$E100,x
    bpl @loc_C0EB70
    jsr sub_C0ED08
@loc_C0EB70:
    lda a:$E104,x
    bpl @loc_C0EB78
    jsr sub_C0EDD7
@loc_C0EB78:
    lda a:$E060,x
    beq @loc_C0EB82
    jsl Effect_UpdateMotion
    rts
@loc_C0EB82:
    bit z:$F1
    bvs @loc_C0EBA6
    lda a:$E00A,x
    beq @loc_C0EBA7
    dec a
    sta a:$E00A,x
    bne @loc_C0EBA6
    sta a:$E011,x
    sta a:$E042,x
    sta a:$E006,x
    sta a:$E007,x
    sta a:$E008,x
    sta a:$E064,x
    sta a:$E062,x
@loc_C0EBA6:
    rts
@loc_C0EBA7:
    lda a:$E064,x
    bmi @loc_C0EBB5
    lda a:$E062,x
    beq @loc_C0EBB5
    dec a
    sta a:$E062,x
@loc_C0EBB5:
    rts

sub_C0EBB6:
    pha
    rep #$20
    .a16
    txa
    xba
    asl a
    asl a
    asl a
    tay
    lda #$2817
    sta a:hudCharacters+6,y
    sep #$20
    .a8
    pla
    bne @loc_C0EC07
    lda a:$E063,x
    clc
    adc #$10
    sta a:$E063,x
    and #$F0
    beq @loc_C0EBE8
    inc a:$E1ED,x
    cmp #$40
    bne @loc_C0EBE4
    phy
    jsl sub_C1C9F1
    ply
@loc_C0EBE4:
    lda #$00
    bra @loc_C0EC07
@loc_C0EBE8:
    sta a:hudCharacters,y
    sta a:hudCharacters+1,y
    sta a:hudCharacters+2,y
    sta a:hudCharacters+3,y
    sta a:hudCharacters+4,y
    sec
    jsl Character_SetPaletteCycle
    lda a:$E02C,x
    bne @loc_C0EC02
    rts
@loc_C0EC02:
    lda #$A6
    jmp Field_QueueActorSound
@loc_C0EC07:
    sta f:WRMPYA
    lda #$64
    sta f:WRMPYB
    rep #$20
    .a16
    txa
    sep #$20
    .a8
    xba
    lsr a
    sta z:$00
    lda z:$F4
    and #$03
    cmp z:$00
    beq @loc_C0EC23
    rts
@loc_C0EC23:
    lda #$64
    sec
    sbc a:$E189,x
    lsr a
    clc
    adc #$32
    sta z:$00
    rep #$20
    .a16
    lda f:RDMPYL
    sta f:WRDIVL
    sep #$20
    .a8
    lda z:$00
    sta f:WRDIVB
    lda #$14
    sta a:hudCharacters,y
    inc a
    sta a:hudCharacters+4,y
    jsr sub_C0ECB1
    sep #$20
    lda z:$02
    clc
    adc #$08
    sta a:hudCharacters+1,y
    lda z:$01
    clc
    adc #$08
    sta a:hudCharacters+2,y
    lda z:$00
    clc
    adc #$08
    sta a:hudCharacters+3,y
    rep #$20
    .a16
    tya
    lsr a
    tay
    lda f:dialogueRequests
    bit #$0020
    bne @loc_C0EC85
    lda f:data_D27E00
    sta a:bgPaletteShadow+12,y
    lda f:data_D27E02
    sta a:bgPaletteShadow+14,y
    bra @loc_C0EC93
@loc_C0EC85:
    lda f:data_D27E00
    sta a:$DE0C,y
    lda f:data_D27E02
    sta a:$DE0E,y
@loc_C0EC93:
    sep #$20
    .a8
    .i16
    cpx #$0600
    bcs @loc_C0ECB0
    lda a:$E02C,x
    beq @loc_C0ECB0
    lda a:$E1ED,x
    cmp #$02
    bcc @loc_C0ECB0
    lda a:$E100,x
    bmi @loc_C0ECB0
    clc
    jsl Character_SetPaletteCycle
@loc_C0ECB0:
    rts

sub_C0ECB1:
    .a8
    lda #$0B
    sta z:$00
    sta z:$01
    sta z:$02
    lda #$65
    sec
    sbc f:RDDIVL
    cmp #$65
    bcc @loc_C0ECC6
    lda #$64
@loc_C0ECC6:
    cmp #$0A
    bcs @loc_C0ECCD
    sta z:$00
    rts
@loc_C0ECCD:
    jsr sub_C0ECF1
    lda f:RDMPYL
    sta z:$00
    lda f:RDDIVL
    cmp #$0A
    bcs @loc_C0ECE1
    sta z:$01
    rts
@loc_C0ECE1:
    jsr sub_C0ECF1
    lda f:RDMPYL
    sta z:$01
    lda f:RDDIVL
    sta z:$02
    rts

sub_C0ECF1:
    sta f:WRDIVL
    .a8
    lda #$00
    sta f:WRDIVH
    lda #$0A
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    rts

sub_C0ED08:
    sep #$20
    .a8
    sta z:$00
    lda z:$F4
    and #$03
    beq @loc_C0ED13
    rts
@loc_C0ED13:
    lda z:$00
    bit #$20
    beq @loc_C0ED28
    lda a:$E103,x
    xba
    lda a:$E101,x
    ldy a:$E0F8,x
    dey
    dey
    brl sub_C0EDA8
@loc_C0ED28:
    bit #$40
    bne @loc_C0ED56
    lda a:$E103,x
    cmp a:$E102,x
    bcc @loc_C0ED50
    lsr z:$00
    bcs @loc_C0ED40
    lda a:$E101,x
    sta a:$E103,x
    bra @loc_C0ED74
@loc_C0ED40:
    dec a
    sta a:$E103,x
    pha
    lda a:$E100,x
    eor #$40
    sta a:$E100,x
    pla
    bra @loc_C0ED74
@loc_C0ED50:
    inc a
    sta a:$E103,x
    bra @loc_C0ED74
@loc_C0ED56:
    lda a:$E103,x
    cmp a:$E101,x
    beq @loc_C0ED60
    bcs @loc_C0ED70
@loc_C0ED60:
    inc a
    sta a:$E103,x
    pha
    lda a:$E100,x
    eor #$40
    sta a:$E100,x
    pla
    bra @loc_C0ED74
@loc_C0ED70:
    dec a
    sta a:$E103,x
@loc_C0ED74:
    ldy a:$E0F8,x
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    lda #$C8
    sta z:$0F
    rep #$20
    .a16
    lda #$1000
    clc
    adc f:RDMPYL
    sta z:$0D
    lda #$000F
    sta z:$0A
@loc_C0ED96:
    lda [$0D]
    sta a:spritePaletteShadow,y
    inc z:$0D
    inc z:$0D
    iny
    iny
    dec z:$0A
    bne @loc_C0ED96
    sep #$20
    .a8
    rts

sub_C0EDA8:
    sty z:$0E
    rep #$20
    .a16
    pha
    and #$000F
    asl a
    clc
    adc z:$0E
    tay
    pla
    xba
    and #$000F
    asl a
    clc
    adc z:$0E
    sta z:$0E
    lda a:spritePaletteShadow,y
    pha
@loc_C0EDC4:
    lda a:spritePaletteShadow+2,y
    sta a:spritePaletteShadow,y
    iny
    iny
    cpy z:$0E
    bcc @loc_C0EDC4
    pla
    sta a:spritePaletteShadow,y
    sep #$20
    .a8
    rts

sub_C0EDD7:
    sep #$20
    .a8
    sta z:$00
    lda a:$E047,x
    bit #$F0
    beq @loc_C0EDF9
    pha
    and #$0F
    dec a
    bmi @loc_C0EDEE
    pla
    dec a
    sta a:$E047,x
    rts
@loc_C0EDEE:
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    ora a:$E047,x
    sta a:$E047,x
@loc_C0EDF9:
    lda z:$00
    bit #$20
    beq @loc_C0EE0C
    lda a:$E107,x
    xba
    lda a:$E105,x
    ldy a:$E0FA,x
    brl sub_C0EDA8
@loc_C0EE0C:
    bit #$40
    bne @loc_C0EE3A
    lda a:$E107,x
    cmp a:$E106,x
    bcc @loc_C0EE34
    lsr z:$00
    bcs @loc_C0EE24
    lda a:$E105,x
    sta a:$E107,x
    bra @loc_C0EE58
@loc_C0EE24:
    dec a
    sta a:$E107,x
    pha
    lda a:$E104,x
    eor #$40
    sta a:$E104,x
    pla
    bra @loc_C0EE58
@loc_C0EE34:
    inc a
    sta a:$E107,x
    bra @loc_C0EE58
@loc_C0EE3A:
    lda a:$E107,x
    cmp a:$E105,x
    beq @loc_C0EE44
    bcs @loc_C0EE54
@loc_C0EE44:
    inc a
    sta a:$E107,x
    pha
    lda a:$E104,x
    eor #$40
    sta a:$E104,x
    pla
    bra @loc_C0EE58
@loc_C0EE54:
    dec a
    sta a:$E107,x
@loc_C0EE58:
    ldy a:$E0FA,x
    sta f:WRMPYA
    lda #$0A
    sta f:WRMPYB
    lda #$D1
    sta z:$0F
    rep #$20
    .a16
    lda #$F600
    clc
    adc f:RDMPYL
    sta z:$0D
    lda #$0005
    sta z:$0A
@loc_C0EE7A:
    lda [$0D]
    sta a:spritePaletteShadow,y
    inc z:$0D
    inc z:$0D
    iny
    iny
    dec z:$0A
    bne @loc_C0EE7A
    sep #$20
    .a8
    rts

sub_C0EE8C:
    sep #$20
    .a8
    lda z:$4E
    beq @loc_C0EE9E
    lda z:$D5
    and #$07
    beq @loc_C0EECE
    cmp #$02
    beq @loc_C0EEE0
    bra @loc_C0EEF2
@loc_C0EE9E:
    lda z:$F1
    beq @loc_C0EEA3
    rts
@loc_C0EEA3:
    lda z:$D9
    and #$0F
    beq @loc_C0EEB1
    lsr a
    bcs @loc_C0EECE
    lsr a
    bcs @loc_C0EEE0
    bra @loc_C0EEF2
@loc_C0EEB1:
    lda z:$DA
    and #$0F
    beq @loc_C0EEBF
    lsr a
    bcs @loc_C0EECE
    lsr a
    bcs @loc_C0EEE0
    bra @loc_C0EEF2
@loc_C0EEBF:
    lda z:$DB
    and #$0F
    beq @loc_C0EECD
    lsr a
    bcs @loc_C0EECE
    lsr a
    bcs @loc_C0EEE0
    bra @loc_C0EEF2
@loc_C0EECD:
    rts
@loc_C0EECE:
    rep #$30
    .a16
    .i16
    ldx #$0000
    ldy #$0200
    sty z:$14
    ldy #$0400
    lda #$0000
    bra @loc_C0EF02
@loc_C0EEE0:
    rep #$30
    ldx #$0200
    ldy #$0400
    sty z:$14
    ldy #$0000
    lda #$0200
    bra @loc_C0EF02
@loc_C0EEF2:
    rep #$30
    ldx #$0400
    ldy #$0200
    sty z:$14
    ldy #$0000
    lda #$0400
@loc_C0EF02:
    sta z:$BA
    stx z:$12
    lda a:$E002,x
    sta z:$1C
    lda a:$E004,x
    sta z:$1E
    lda a:$E006,x
    and #$7F7F
    sta z:$16
    lda z:$4E
    bne @loc_C0EF24
    lda a:$E00B,x
    and #$0008
    beq @loc_C0EF2A
@loc_C0EF24:
    stz z:$18
    stz z:$1A
    bra @loc_C0EF51
@loc_C0EF2A:
    lda #$0040
    sta z:$18
    lda #$0040
    sta z:$1A
    lda z:$16
    beq @loc_C0EF51
    and #$007F
    beq @loc_C0EF48
    lda z:$16
    and #$7F00
    bne @loc_C0EF51
    stz z:$1A
    bra @loc_C0EF51
@loc_C0EF48:
    lda z:$16
    and #$7F00
    beq @loc_C0EF51
    stz z:$18
@loc_C0EF51:
    sep #$20
    .a8
    lda z:$F1
    and z:$4E
    bmi @loc_C0EF67
    lda a:$E02C,y
    ora a:$E01C,y
    ora a:$E060,y
    ora a:$E067,y
    bne @loc_C0EFC3
@loc_C0EF67:
    lda a:$E000,y
    beq @loc_C0EFC3
    bmi @loc_C0EFC3
    lda a:$E00A,y
    bne @loc_C0EFC3
    rep #$20
    .a16
    lda a:$E002,y
    sta z:$0C
    lda a:$E004,y
    sta z:$0E
    phy
    jsr sub_C0F124
    rep #$30
    ply
    lda z:$06
    bne @loc_C0EF94
    sta a:$E006,y
    sep #$20
    .a8
    sta a:$E02D,y
    bra @loc_C0EFAF
@loc_C0EF94:
    sep #$20
    lda a:$E02D,y
    cmp #$06
    bcc @loc_C0EFA8
    lda #$00
    sta a:$E02D,y
    jsl Actor_SteerAroundObstacle
    bra @loc_C0EFAF
@loc_C0EFA8:
    rep #$20
    .a16
    lda z:$06
    sta a:$E006,y
@loc_C0EFAF:
    rep #$20
    lda z:$18
    beq @loc_C0EFBA
    lda #$0080
    sta z:$18
@loc_C0EFBA:
    lda z:$1A
    beq @loc_C0EFC3
    lda #$0080
    sta z:$1A
@loc_C0EFC3:
    rep #$30
    ldy z:$14
    sep #$20
    .a8
    lda z:$F1
    and z:$4E
    bmi @loc_C0EFDD
    lda a:$E02C,y
    ora a:$E01C,y
    ora a:$E060,y
    ora a:$E067,y
    bne @loc_C0F024
@loc_C0EFDD:
    lda a:$E000,y
    beq @loc_C0F024
    bmi @loc_C0F024
    lda a:$E00A,y
    bne @loc_C0F024
    rep #$20
    .a16
    lda a:$E002,y
    sta z:$0C
    lda a:$E004,y
    sta z:$0E
    phy
    jsr sub_C0F124
    rep #$30
    ply
    lda z:$06
    bne @loc_C0F00A
    sta a:$E006,y
    sep #$20
    .a8
    sta a:$E02D,y
    bra @loc_C0F024
@loc_C0F00A:
    sep #$20
    lda a:$E02D,y
    cmp #$06
    bcc @loc_C0F01D
    lda #$00
    sta a:$E02D,y
    jsl Actor_SteerAroundObstacle
    rts
@loc_C0F01D:
    rep #$20
    .a16
    lda z:$06
    sta a:$E006,y
@loc_C0F024:
    rts

sub_C0F025:
    stz a:$E067
    stz a:$E267
    stz a:$E467
    lda z:$D5
    bne @loc_C0F04E
    bit z:$F1
    bmi @loc_C0F03B
    lda a:$E22C
    bne @loc_C0F03E
@loc_C0F03B:
    jsr sub_C0F0C6
@loc_C0F03E:
    bit z:$F1
    bmi @loc_C0F047
    lda a:$E42C
    bne @loc_C0F04A
@loc_C0F047:
    jsr sub_C0F0E8
@loc_C0F04A:
    stz z:$4E
    bra @loc_C0F088
@loc_C0F04E:
    .a8
    cmp #$02
    bne @loc_C0F06E
    bit z:$F1
    bmi @loc_C0F05B
    lda a:$E02C
    bne @loc_C0F05E
@loc_C0F05B:
    jsr sub_C0F0BE
@loc_C0F05E:
    bit z:$F1
    bmi @loc_C0F067
    lda a:$E42C
    bne @loc_C0F06A
@loc_C0F067:
    jsr sub_C0F10A
@loc_C0F06A:
    stz z:$4E
    bra @loc_C0F088
@loc_C0F06E:
    bit z:$F1
    bmi @loc_C0F077
    lda a:$E02C
    bne @loc_C0F07A
@loc_C0F077:
    jsr sub_C0F0E0
@loc_C0F07A:
    bit z:$F1
    bmi @loc_C0F083
    lda a:$E22C
    bne @loc_C0F086
@loc_C0F083:
    jsr sub_C0F102
@loc_C0F086:
    stz z:$4E
@loc_C0F088:
    ldx z:$D4
    lda a:$E010,x
    sta a:$E010
    sta a:$E210
    sta a:$E410
    lda a:$E00B,x
    sta a:$E00B
    sta a:$E20B
    sta a:$E40B
    lda a:$E08E,x
    sta a:$E08E
    sta a:$E28E
    sta a:$E48E
    lda z:$FF
    bne @loc_C0F0BD
    rep #$20
    .a16
    stz a:$E406
    stz a:$E206
    stz a:$E006
@loc_C0F0BD:
    rts

sub_C0F0BE:
    lda a:$E000
    beq @loc_C0F0C5
    bpl loc_C0F0CD
@loc_C0F0C5:
    rts

sub_C0F0C6:
    lda a:$E200
    beq loc_C0F0DF
    bmi loc_C0F0DF

loc_C0F0CD:
    lda a:$E002
    cmp a:$E202
    bne @loc_C0F0DD
    lda a:$E004
    cmp a:$E204
    beq loc_C0F0DF
@loc_C0F0DD:
    pla
    pla

loc_C0F0DF:
    rts

sub_C0F0E0:
    lda a:$E000
    beq @loc_C0F0E7
    bpl loc_C0F0EF
@loc_C0F0E7:
    rts

sub_C0F0E8:
    lda a:$E400
    beq loc_C0F101
    bmi loc_C0F101

loc_C0F0EF:
    lda a:$E002
    cmp a:$E402
    bne @loc_C0F0FF
    lda a:$E004
    cmp a:$E404
    beq loc_C0F101
@loc_C0F0FF:
    pla
    pla

loc_C0F101:
    rts

sub_C0F102:
    lda a:$E200
    beq @loc_C0F109
    bpl loc_C0F111
@loc_C0F109:
    rts

sub_C0F10A:
    lda a:$E400
    beq loc_C0F123
    bmi loc_C0F123

loc_C0F111:
    lda a:$E202
    cmp a:$E402
    bne @loc_C0F121
    lda a:$E204
    cmp a:$E404
    beq loc_C0F123
@loc_C0F121:
    pla
    pla

loc_C0F123:
    rts

sub_C0F124:
    sep #$10
    .i8
    rep #$20
    .a16
    stz z:$06
    ldx #$00
    lda z:$1C
    sec
    sbc z:$0C
    bpl @loc_C0F139
    ldx #$80
    eor #$FFFF
    inc a
@loc_C0F139:
    asl a
    cmp z:$C0
    bcc @loc_C0F14B
    sta z:$00
    txa
    eor #$0080
    tax
    lda z:$C0
    asl a
    sec
    sbc z:$00
@loc_C0F14B:
    sec
    sbc z:$18
    bmi @loc_C0F16A
    beq @loc_C0F16A
    lsr a
    cmp #$0004
    sep #$20
    .a8
    bcc @loc_C0F162
    lda z:$16
    cmp #$03
    bcs @loc_C0F162
    lda #$03
@loc_C0F162:
    cpx #$80
    bcc @loc_C0F168
    ora #$80
@loc_C0F168:
    sta z:$06
@loc_C0F16A:
    rep #$20
    .a16
    ldx #$00
    lda z:$1E
    sec
    sbc z:$0E
    bpl @loc_C0F17B
    ldx #$80
    eor #$FFFF
    inc a
@loc_C0F17B:
    asl a
    cmp z:$C2
    bcc @loc_C0F18D
    sta z:$00
    txa
    eor #$0080
    tax
    lda z:$C2
    asl a
    sec
    sbc z:$00
@loc_C0F18D:
    sec
    sbc z:$1A
    bmi @loc_C0F1AC
    beq @loc_C0F1AC
    lsr a
    cmp #$0004
    sep #$20
    .a8
    bcc @loc_C0F1A4
    lda z:$17
    cmp #$03
    bcs @loc_C0F1A4
    lda #$03
@loc_C0F1A4:
    cpx #$80
    bcc @loc_C0F1AA
    ora #$80
@loc_C0F1AA:
    sta z:$07
@loc_C0F1AC:
    sec
    rts
