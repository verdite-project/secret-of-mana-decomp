; engine/engine_c18000.s
; C1:8000-C1:9017  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export sub_C18000, sub_C18003, sub_C18009, sub_C1800F, sub_C18015, sub_C18089, sub_C180BA
.export sub_C1818F, sub_C1833A, sub_C1859B, sub_C185D8, sub_C185E4, sub_C1864D, sub_C186C6
.export sub_C18707, sub_C188C7

sub_C18000:
    jmp Event_TriggerFarResetDP

sub_C18003:
    jmp sub_C1CB12

sub_C18006:
    jmp sub_C1C599

sub_C18009:
    jmp sub_C1C583

sub_C1800C:
    jmp sub_C18052

sub_C1800F:
    jmp sub_C1806F

sub_C18012:
    jmp sub_C1803D

sub_C18015:
    jmp @loc_C18018
@loc_C18018:
    php
    phd
    phb
    sep #$20
    .a8
    xba
    lda #$00
    pha
    pha
    pld
    bit z:$F1
    bmi @loc_C18039
    lda #$7E
    pha
    plb
    xba
    sta a:$E04F,x
    lda #$01
    sta a:$E061,x
    sty z:$1E
    jsr sub_C1810E
@loc_C18039:
    plb
    pld
    plp
    rtl

sub_C1803D:
    php
    phb
    phd
    rep #$20
    .a16
    lda #$0000
    tcd
    sep #$20
    .a8
    pha
    plb
    jsl Map_DrawScreenFar
    pld
    plb
    plp
    rtl

sub_C18052:
    php
    phy
    sep #$20
    .a8
    sta a:$E011,x
    stz a:$E006,x
    stz a:$E007,x
    jsr sub_C1CA6C
    lda #$40
    sta a:$E01C,x
    lda #$80
    sta a:$E064,x
    ply
    plp
    rtl

sub_C1806F:
    php
    phb
    phd
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda #$0000
    tcd
    jsr sub_C188C7
    jsl sub_C18707
    pld
    plb
    plp
    rtl

sub_C18089:
    sep #$20
    .a8
    lda z:$52
    ora z:$FF
    bne @loc_C180B7
    lda z:$F1
    bmi @loc_C180B7
    lda z:$E8
    and #$04
    bne @loc_C180B7
    lda z:$D0
    beq @loc_C180AE
    .i16
    cpx #$0600
    bcc @loc_C180AA
    cpx z:$3A
    bne @loc_C180AE
    beq @loc_C180B7
@loc_C180AA:
    cpx z:$D4
    beq @loc_C180B7
@loc_C180AE:
    bit z:$ED
    bmi @loc_C180B8
    cpx #$0600
    bcc @loc_C180B8
@loc_C180B7:
    rtl
@loc_C180B8:
    lda #$00

sub_C180BA:
    phx
    jsl sub_C0002D
    sep #$20
    .a8
    cmp #$00
    beq @loc_C1810C
    cmp #$01
    bne @loc_C180D4
    txa
    plx
    sta a:$E04F,x
    sty z:$1E
    jsr sub_C1810E
    rtl
@loc_C180D4:
    cmp #$02
    bne @loc_C180F3
    plx
    xba
    ora #$80
    sta a:$E011,x
    jsr sub_C1CA58
    lda #$40
    sta a:$E01C,x
    stz a:$E006,x
    stz a:$E007,x
    lda #$FF
    sta a:$E030,x
    rtl
@loc_C180F3:
    cmp #$03
    bne @loc_C180FE
    jsr Hud_RedrawNumbers
    rep #$10
    .i16
    plx
@loc_C180FD:
    rtl
@loc_C180FE:
    cmp #$04
    bne @loc_C1810C
    txa
    plx
    bit #$0F
    beq @loc_C180FD
    jsr sub_C1939C
    rtl
@loc_C1810C:
    plx
    rtl

sub_C1810E:
    stx z:$14
    sep #$20
    .a8
    lda a:$E060,x
    beq @loc_C1811C
    cmp #$40
    beq @loc_C1811F
    rts
@loc_C1811C:
    jsr sub_C185F1
@loc_C1811F:
    ldx z:$14
    jsr sub_C185D8
    rep #$10
    .i16
    ldx z:$14
    sep #$20
    lda #$03
    sta a:$E084,x
    lda #$40
    sta a:$E060,x
    rep #$20
    .a16
    lda a:$E092,x
    and #$3000
    ora a:$E086,x
    sta a:$E0D2,x
    clc
    adc #$0002
    sta a:$E0D6,x
    clc
    adc #$0002
    bit #$0010
    beq @loc_C18155
    adc #$0010
@loc_C18155:
    sta a:$E0DA,x
    lda #$00F4
    sta a:$E0D0,x
    lda #$00FC
    sta a:$E0D4,x
    lda #$0004
    sta a:$E0D8,x
    stz a:$E118,x
    lda a:$E074,x
    and #$007F
    sta a:$E11A,x
    lda #$2808
    sta a:$E11C,x
    stz a:$E11E,x
    jsr sub_C18425
    cpx #$0600
    bcs @loc_C1818A
    jsr Hud_RedrawNumbers
@loc_C1818A:
    rep #$10
    ldx z:$14
    rts

sub_C1818F:
    sep #$20
    .a8
    stz a:$E00C,x
    and #$E0
    cmp #$80
    bne @loc_C1819E
    jsr sub_C18245
    rtl
@loc_C1819E:
    cmp #$E0
    bne @loc_C181A6
    jsr sub_C1824E
    rtl
@loc_C181A6:
    cmp #$C0
    bne @loc_C181AE
    jsr sub_C181AF
    rtl
@loc_C181AE:
    rtl

sub_C181AF:
    lda a:$E110,x
    .a8
    cmp #$05
    bne @loc_C181BC
    lda a:$E114,x
    beq @loc_C181BC
    rts
@loc_C181BC:
    jsr sub_C18276
    bcs @loc_C181C2
    rts
@loc_C181C2:
    sep #$20
    lda a:$E121,x
    pha
    stz a:$E060,x
    stz a:$E00C,x
    stz a:$E084,x
    txy
    jsr sub_C181F2
    jsr sub_C18DAB
    sep #$20
    pla
    cmp #$06
    bne @loc_C181F1
    rep #$20
    .a16
    lda a:returnDoor
    beq @loc_C181ED
    ora #$0800
    jsl Event_TriggerFar
@loc_C181ED:
    sep #$20
    .a8
    stz z:$E0
@loc_C181F1:
    rts

sub_C181F2:
    phx
    phy
    tyx
    ldy a:$E10C,x
    lda a:$E118,x
    .a8
    cmp #$01
    bne @loc_C18208
    lda a:$E121,x
    jsl sub_C00033
    bra @loc_C1820C
@loc_C18208:
    jsl sub_C0001E
@loc_C1820C:
    ply
    plx
    sep #$20
    jsr sub_C1CA4F
    lda a:$E128,y
    sta a:$E01C,y
    lda a:$E129,y
    sta a:$E05D,y
    lda #$FF
    sta a:$E008,y
    rep #$20
    .a16
    lda a:$E12E,y
    sta a:$E104,y
    lda a:$E124,y
    sta a:$E106,y
    lda a:$E134,y
    sta a:$E006,y
    lda a:$E122,y
    sta a:$E008,y
    lda a:$E12A,y
    sta a:$E05E,y
    rts

sub_C18245:
    jsr sub_C18276
    bcs @loc_C1824B
    rts
@loc_C1824B:
    jmp sub_C18775

sub_C1824E:
    jsr sub_C18276
    bcs @loc_C1825E
    lda a:$E110,x
    .a8
    cmp #$04
    bne @loc_C1825D
    brl sub_C18B26
@loc_C1825D:
    rts
@loc_C1825E:
    rep #$20
    .a16
    lda a:$E0FE,x
    sta a:$E0FC,x
    sep #$20
    .a8
    lda a:$E110,x
    cmp #$04
    bne sub_C1824E
    jsr sub_C1894D
    sep #$20
    bra sub_C1824E

sub_C18276:
    .a8
    lda #$D1
    sta z:$02
    lda a:$E012,x
    beq @loc_C18285
    dec a
    sta a:$E012,x
    clc
    rts
@loc_C18285:
    rep #$20
    .a16
    lda a:$E0FC,x
    sta z:$00
@loc_C1828C:
    sep #$20
    .a8
    lda [$00]
    bpl @loc_C18297
    jsr sub_C182F9
    bcs @loc_C1828C
@loc_C18297:
    sep #$20
    lda a:$E060,x
    cmp #$C0
    bne @loc_C182B4
    rep #$20
    .a16
    lda a:$E006,x
    sta a:$E11C,x
    lda a:$E036,x
    sta a:$E11E,x
    stz a:$E006,x
    stz a:$E036,x
@loc_C182B4:
    rep #$20
    lda z:$00
    inc a
    inc a
    sta a:$E0FC,x
    sep #$20
    .a8
    inc a:$E00C,x
    rep #$20
    .a16
    lda [$00]
    sep #$20
    .a8
    pha
    asl a
    sta a:$E028,x
    pla
    and #$07
    cmp #$04
    bcc @loc_C182D6
    lda #$00
@loc_C182D6:
    sta a:$E012,x
    xba
    cmp #$FF
    beq @loc_C182EE
    rep #$20
    .a16
    and #$00FF
    asl a
    sta a:$E026,x
    sep #$20
    .a8
    stz a:$E025,x
    clc
    rts
@loc_C182EE:
    stz a:$E00C,x
    stz a:$E084,x
    clc
    rts

sub_C182F6:
    ply
    sec
    rts

sub_C182F9:
    .a8
    cmp #$FF
    bne @loc_C18316
    lda #$00
    sta a:$E012,x
    lda a:$E05D,x
    beq @loc_C18313
    stz a:$E05D,x
    rep #$20
    .a16
    lda a:$E05E,x
    sta z:$00
    sec
    rts
@loc_C18313:
    brl sub_C182F6
@loc_C18316:
    .a8
    cmp #$B0
    bcs @loc_C18320
    jsl AnimScript_Cmd1Byte
    sec
    rts
@loc_C18320:
    cmp #$F0
    bcs @loc_C1832A
    jsl AnimScript_Cmd2Byte
    sec
    rts
@loc_C1832A:
    cmp #$F8
    bcs @loc_C18334
    jsl AnimScript_Cmd3Byte
    sec
    rts
@loc_C18334:
    jsl AnimScript_Cmd4Byte
    sec
    rts

sub_C1833A:
    sep #$20
    .a8
    lda a:$E060,x
    and #$E0
    cmp #$40
    beq @loc_C18355
    cmp #$E0
    bne @loc_C1834D
    jsr sub_C18D80
    rtl
@loc_C1834D:
    cmp #$C0
    bne @loc_C18354
    jsr sub_C191E1
@loc_C18354:
    rtl
@loc_C18355:
    lda a:$E11F,x
    bne @loc_C18376
    lda a:$E11E,x
    clc
    adc a:$E11C,x
    sta a:$E11E,x
    bne loc_C18381
    asl a:$E11C,x
    lda a:$E11D,x
    lsr a
    sta a:$E11D,x
    cmp #$02
    bcs loc_C18381
    lda #$FF
@loc_C18376:
    sec
    sbc #$07
    sta a:$E11F,x
    bcc loc_C183F9
    bra sub_C183DB

sub_C18380:
    rtl

loc_C18381:
    lda a:$E11E,x
    bpl @loc_C18388
    .a8
    eor #$FF
@loc_C18388:
    rep #$20
    .a16
    and #$007F
    asl a
    asl a
    phx
    tax
    lda f:data_C0FD22,x
    plx
    cmp #$0100
    sep #$20
    .a8
    bcc @loc_C1839F
    lda #$FF
@loc_C1839F:
    sta f:WRMPYA
    lda a:$E11D,x
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    xba
    pha
    and #$00FF
    eor #$FFFF
    inc a
    sta a:$E11A,x
    lda a:$E074,x
    and #$007F
    clc
    adc a:$E11A,x
    sta a:$E11A,x
    pla
    sep #$20
    .a8
    lsr a
    sta a:$E0D1,x
    lsr a
    sta a:$E0D9,x
    jsr sub_C18564
    rtl

sub_C183DB:
    .a8
    cmp #$38
    bcs @loc_C183F5
    lda a:$E0D0,x
    cmp a:$E0D4,x
    beq @loc_C183EA
    inc a:$E0D0,x
@loc_C183EA:
    lda a:$E0D8,x
    cmp a:$E0D4,x
    beq @loc_C183F5
    dec a:$E0D8,x
@loc_C183F5:
    jsr sub_C18564
    rtl

loc_C183F9:
    sep #$20
    .a8
    stz a:$E00C,x
    stz a:$E059,x
    stz a:$E060,x
    stz a:$E084,x
    bit z:$5C
    bpl @loc_C18416
    .i16
    cpx #$0600
    bcc @loc_C18416
    lda #$01
    sta a:$E001,x
    rtl
@loc_C18416:
    lda #$01
    sta a:$E00C,x
    stx z:$14
    jsl sub_C185E4
    jsr sub_C1852B
    rtl

sub_C18425:
    jsr sub_C184C9
    jsr sub_C1852B
    rep #$30
    .a16
    .i16
    txa
    asl a
    asl a
    asl a
    clc
    adc #$2800
    sta z:$08
    lda z:$1E
    cmp #$0032
    bcs @loc_C18440
    bra @loc_C18493
@loc_C18440:
    cmp #$00C8
    bcs @loc_C1844D
    lda z:$08
    clc
    adc #$0280
    sta z:$08
@loc_C1844D:
    lda z:$04
    bmi @loc_C18464
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$08
    sta a:$0000,y
    clc
    adc #$0020
    sta a:$0004,y
@loc_C18464:
    lda z:$02
    bmi @loc_C1847B
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$08
    sta a:$0008,y
    clc
    adc #$0020
    sta a:$000C,y
@loc_C1847B:
    lda z:$00
    bmi @loc_C18492
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$08
    sta a:$0010,y
    clc
    adc #$0020
    sta a:$0014,y
@loc_C18492:
    rts
@loc_C18493:
    lda z:$08
    clc
    adc #$0500
    sta z:$08
    lda z:$04
    bmi @loc_C184AA
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$08
    sta a:$0000,y
@loc_C184AA:
    lda z:$02
    bmi @loc_C184B9
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$08
    sta a:$0008,y
@loc_C184B9:
    lda z:$00
    bmi @loc_C184C8
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$08
    sta a:$0010,y
@loc_C184C8:
    rts

sub_C184C9:
    rep #$20
    .a16
    lda #$CB00
    sta z:$02
    sta z:$04
    lda z:$1E
    sta f:WRDIVL
    sep #$20
    .a8
    jsr sub_C18503
    sta z:$00
    stz z:$01
    lda f:RDDIVL
    beq loc_C18516
    jsr sub_C184F9
    sta z:$02
    stz z:$03
    lda f:RDDIVL
    beq loc_C18522
    sta z:$04
    stz z:$05
    rts

sub_C184F9:
    sta f:WRDIVL
    .a8
    lda #$00
    sta f:WRDIVH

sub_C18503:
    .a8
    lda #$0A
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
    rts

loc_C18516:
    rep #$20
    .a16
    lda z:$00
    sta z:$02
    lda #$CB00
    sta z:$00
    rts

loc_C18522:
    rep #$20
    .a16
    lda #$FFFC
    sta a:$E118,x
    rts

sub_C1852B:
    rep #$20
    .a16
    ldy a:$E06C,x
    lda #$CB00
    sta a:$0000,y
    sta a:$0002,y
    sta a:$0004,y
    sta a:$0006,y
    sta a:$0008,y
    sta a:$000A,y
    sta a:$000C,y
    sta a:$000E,y
    sta a:$0010,y
    sta a:$0012,y
    sta a:$0014,y
    sta a:$0016,y
    sta a:$0018,y
    sta a:$001A,y
    sta a:$001C,y
    sta a:$001E,y
    rts

sub_C18564:
    sep #$20
    .a8
    lda a:$E11F,x
    beq @loc_C1857C
    cmp #$E0
    bcs @loc_C18592
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    eor #$07
    cmp #$03
    bcs @loc_C18598
    bcc @loc_C18592
@loc_C1857C:
    lda a:$E11C,x
    cmp #$08
    bne @loc_C18592
    lda a:$E11E,x
    cmp #$80
    bcs @loc_C18596
    cmp #$30
    bcs @loc_C18592
    lda #$00
    bra @loc_C18598
@loc_C18592:
    lda #$01
    bra @loc_C18598
@loc_C18596:
    lda #$02
@loc_C18598:
    ora a:$E04F,x

sub_C1859B:
    phx
    sta f:WRMPYA
    .a8
    lda #$0A
    sta f:WRMPYB
    ldy a:$E0FA,x
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    tax
    lda f:data_D1F600,x
    sta a:spritePaletteShadow,y
    lda f:data_D1F602,x
    sta a:spritePaletteShadow+2,y
    lda f:data_D1F604,x
    sta a:spritePaletteShadow+4,y
    lda f:data_D1F606,x
    sta a:spritePaletteShadow+6,y
    lda f:data_D1F608,x
    sta a:spritePaletteShadow+8,y
    plx
    sep #$20
    .a8
    rts

sub_C185D8:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx z:$14
    lda a:$E04F,x
    jmp sub_C1859B

sub_C185E4:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx z:$14
    lda a:$E069,x
    jsr sub_C1859B
    rtl

sub_C185F1:
    rep #$30
    .a16
    .i16
    stx z:$14
    lda #$0032
    sta z:$08
    lda #$0800
    sta z:$00
    ldy #$F100
    lda #$00D1
    jsl sub_C1C599
    rts

sub_C1860A:
    rep #$30
    .a16
    .i16
    stx z:$14
    lda #$0040
    sta z:$08
    lda z:$01
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:$00
    asl a
    adc z:$00
    adc #$DF00
    tay
    lda #$0000
    sta z:$00
    lda #$00D0
    jsl sub_C1C599
    jmp sub_C185D8

sub_C18634:
    rep #$30
    .a16
    .i16
    ldx z:$14
    lda #$0040
    sta z:$08
    lda #$0800
    sta z:$00
    ldy #$BA00
    lda #$00D4
    jsl sub_C1C599
    rts

sub_C1864D:
    jsr sub_C18634
    jsr sub_C185D8
    rtl

sub_C18654:
    stx z:$14
    rep #$20
    .a16
    pha
    and #$007F
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta z:$08
    pla
    sep #$20
    .a8
    .i16
    ldy #$0002
    xba
    sta z:$0A
    and #$0F
    cmp #$08
    bcc @loc_C1867B
    iny
    iny
    bit z:$0A
    bpl @loc_C1867B
    iny
    iny
@loc_C1867B:
    rep #$20
    .a16
    tya
    clc
    adc z:$08
    tax
    lda f:Stats_Spells,x

loc_C18686:
    ldx z:$14
    pha
    .a16
    and #$07FF
    asl a
    asl a
    asl a
    sta z:$00
    asl a
    adc z:$00
    tay
    pla
    bit #$0800
    bne @loc_C186AF
    lda #$007F
    sta z:$08
    lda #$0000
    sta z:$00
    lda #$00D4
    jsl sub_C1C599
    ldx z:$14
    rts
@loc_C186AF:
    lda #$0040
    sta z:$08
    lda #$0000
    sta z:$00
    lda #$00D4
    jsl sub_C1C599
    jsr sub_C18634
    ldx z:$14
    rts

sub_C186C6:
    rep #$20
    .a16
    sty z:$14
    lda f:data_D04158,x
    jmp loc_C18686

sub_C186D1:
    sep #$20
    .a8
    lda a:$E111,x
    xba
    lda a:$E170,x

sub_C186DA:
    rep #$20
    .a16
    pha
    and #$007F
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta z:$18
    pla
    sep #$20
    .a8
    xba
    cmp #$88
    bne @loc_C186F4
    lda #$30
    bra @loc_C186FF
@loc_C186F4:
    rep #$20
    .a16
    and #$000E
    asl a
    asl a
    clc
    adc #$0008
@loc_C186FF:
    rep #$20
    and #$003F
    ora z:$18
    rts

sub_C18707:
    sep #$20
    .a8
    stz a:$E012,x
    stz a:$E025,x
    stz a:$E084,x
    bit z:$F1
    bpl @loc_C1871A
    stz a:$E060,x
    rtl
@loc_C1871A:
    .i16
    cpx #$0600
    bcc @loc_C18723
    jsr sub_C18775
    rtl
@loc_C18723:
    stx z:$14
    jsr sub_C18898
    sep #$20
    lda #$80
    sta a:$E060,x
    lda a:$E170,x
    txy
    rep #$20
    .a16
    and #$007F
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    rep #$20
    lda f:Stats_Spells,x
    sta a:$E0FC,y
    lda a:$E177,y
    and #$0007
    asl a
    asl a
    tax
    lda f:data_D02A82,x
    sta a:$E06A,y
    lda f:data_D02A80,x
    sta z:$00
    sep #$20
    .a8
    cpy #$0400
    bcc @loc_C18769
    lsr a
    lsr a
    lsr a
    lsr a
@loc_C18769:
    ora #$F0
    sta a:$E04F,y
    tyx
    rep #$20
    .a16
    jsr sub_C1860A
    rtl

sub_C18775:
    stx z:$14
    sep #$20
    .a8
    stz a:$E012,x
    stz a:$E084,x
    jsr sub_C18B82
    bcs @loc_C18787
    jmp sub_C18C96
@loc_C18787:
    sep #$20
    lda a:$E111,x
    xba
    lda a:$E170,x
    jsr sub_C18654
    jsr sub_C186D1
    txy
    tax
    sep #$20
    lda f:Stats_Spells,x
    sta a:$E04F,y
    lda #$E0
    sta a:$E060,y
    rep #$20
    .a16
    lda f:data_D02AA2,x
    sta a:$E06A,y
    lda f:data_D02AA4,x
    sta a:$E0FC,y
    sta a:$E0FE,y
    sep #$20
    .a8
    lda a:$E04F,y
    tyx
    jmp sub_C1859B

sub_C187C2:
    sep #$20
    .a8
    lda #$00
    sta a:$E121,y
    sta a:$E108,y
    lda z:$F1
    bmi @loc_C187E3
    lda z:$D0
    beq @loc_C187E4
    .i16
    cpy #$0600
    bcc @loc_C187DF
    cpy z:$3A
    bne @loc_C187E4
    beq @loc_C187E3
@loc_C187DF:
    cpy z:$D4
    bne @loc_C187E4
@loc_C187E3:
    rts
@loc_C187E4:
    lda a:$E109,y
    sta a:$E110,y
    lda a:$E10B,y
    xba
    lda a:$E10A,y
    rep #$20
    .a16
    pha
    tyx
    jsr sub_C18654
    txy
    rep #$20
    pla
    jsr sub_C186DA
    tax
    sep #$20
    .a8
    lda f:Stats_Spells,x
    sta a:$E04F,y
    lda #$C0
    sta a:$E060,y
    lda a:$E01C,y
    sta a:$E128,y
    lda a:$E05D,y
    sta a:$E129,y
    lda #$40
    sta a:$E01C,y
    lda #$00
    sta a:$E114,y
    sta a:$E05D,y
    sta a:$E012,y
    sta a:$E00C,y
    sta a:$E025,y
    sta a:$E084,y
    rep #$20
    .a16
    lda a:$E104,y
    sta a:$E12E,y
    lda a:$E106,y
    sta a:$E124,y
    lda a:$E05E,y
    sta a:$E12A,y
    lda a:$E006,y
    sta a:$E134,y
    lda a:$E008,y
    sta a:$E122,y
    lda f:data_D02AA6,x
    sta a:$E0FC,y
    lda f:data_D02AA2,x
    sta a:$E06A,y
    lda #$0000
    sta a:$E104,y
    sta a:$E006,y
    sta a:$E008,y
    sta a:$E118,y
    sta a:$E11A,y
    sta a:$E11C,y
    sta a:$E11E,y
    sep #$20
    .a8
    lda a:$E110,y
    cmp #$07
    bne @loc_C18891
    lda #$00
    sta a:$E110,y
    lda #$C0
    sta a:$E11A,y
    lda #$FF
    sta a:$E11B,y
@loc_C18891:
    lda a:$E04F,y
    tyx
    jmp sub_C1859B

sub_C18898:
    sep #$20
    .a8
    lda #$00
    xba
    lda a:$E010,x
    rep #$20
    .a16
    beq @loc_C188BD
    bmi @loc_C188AE
    dec a
    beq @loc_C188B8
    lda #$0018
    bra @loc_C188B1
@loc_C188AE:
    lda #$FFE8
@loc_C188B1:
    sta a:$E118,x
    stz a:$E11A,x
    rts
@loc_C188B8:
    lda #$0018
    bra @loc_C188C0
@loc_C188BD:
    lda #$FFE8
@loc_C188C0:
    sta a:$E11A,x
    stz a:$E118,x
    rts

sub_C188C7:
    sep #$20
    .a8
    stx z:$14
    bit z:$F1
    bmi @loc_C188E3
    lda z:$D0
    beq @loc_C188D7
    cpx z:$D4
    beq @loc_C188E3
@loc_C188D7:
    lda a:$E000,x
    beq @loc_C188E3
    bmi @loc_C188E3
    lda a:$E060,x
    beq @loc_C188E4
@loc_C188E3:
    rts
@loc_C188E4:
    stz a:$E111,x
    lda a:$E179,x
    ora a:$E17A,x
    and #$07
    beq @loc_C188F6
    lda #$80
    sta a:$E111,x
@loc_C188F6:
    lda a:$E171,x
    and #$0F
    ora a:$E111,x
    sta a:$E111,x
    stz a:$E108,x
    .i16
    cpx #$0600
    bcc @loc_C18918
    jsr sub_C18898
    sep #$20
    lda #$20
    sta a:$E060,x
    rep #$10
    ldx z:$14
    rts
@loc_C18918:
    sep #$20
    lda #$CE
    cpx #$0400
    bcc @loc_C18922
    inc a
@loc_C18922:
    sta a:$E04F,x
    lda #$40
    sta a:$E01C,x
    lda #$FF
    sta a:$E030,x
    lda #$94
    sta a:$E011,x
    stz a:$E006,x
    stz a:$E007,x
    stz a:$E008,x
    lda #$20
    sta a:$E060,x
    jsr sub_C18634
    jsr sub_C185D8
    rep #$10
    ldx z:$14
    rts

sub_C1894D:
    .a8
    lda #$05
    sta a:$E124,x

loc_C18952:
    lda a:$E11E,x
    sta z:$0E
    sec
    .a8
    sbc #$10
    bpl @loc_C1895E
    lda #$20
@loc_C1895E:
    sta z:$0C
    stz z:$0D
    stz z:$0F
    rep #$20
    .a16
    txa
    ora z:$0C
    tay
    lda a:$E118,y
    clc
    adc a:$E020,x
    sta z:$04
    lda a:$E074,x
    and #$007F
    clc
    adc a:$E045,x
    eor #$FFFF
    sec
    adc a:$E022,x
    adc a:$E11A,y
    sta z:$06
    phy
    ldy a:$E116,x
    lda a:$E074,y
    and #$007F
    clc
    adc a:$E045,y
    eor #$FFFF
    sec
    adc a:$E022,y
    sec
    sbc z:$06
    sta z:$06
    lda a:$E020,y
    sec
    sbc z:$04
    sta z:$04
    ply
    phx
    txa
    ora z:$0E
    tax
    lda z:$04
    bpl @loc_C189BF
    cmp #$FFE2
    bcs @loc_C189C7
    lda #$FFE2
    bra @loc_C189C7
@loc_C189BF:
    cmp #$001E
    bcc @loc_C189C7
    lda #$001E
@loc_C189C7:
    clc
    adc a:$E118,y
    sta a:$E118,x
    lda z:$06
    bpl @loc_C189DC
    cmp #$FFE2
    bcs @loc_C189E4
    lda #$FFE2
    bra @loc_C189E4
@loc_C189DC:
    cmp #$001E
    bcc @loc_C189E4
    lda #$001E
@loc_C189E4:
    clc
    adc a:$E11A,y
    sta a:$E11A,x
    plx
    sep #$20
    .a8
    lda a:$E11E,x
    clc
    adc #$10
    cmp #$30
    bcc @loc_C189FA
    lda #$00
@loc_C189FA:
    sta a:$E11E,x
    rep #$20
    .a16
    lda z:$04
    bpl @loc_C18A06
    eor #$FFFF
@loc_C18A06:
    cmp #$0008
    bcs @loc_C18A17
    lda z:$06
    bpl @loc_C18A12
    eor #$FFFF
@loc_C18A12:
    cmp #$0008
    bcc @loc_C18A24
@loc_C18A17:
    sep #$20
    .a8
    ldy a:$E116,x
    lda a:$E000,y
    beq @loc_C18A24
    bmi @loc_C18A24
    rts
@loc_C18A24:
    ldy a:$E116,x
    phx
    jsr sub_C18D12
    plx
    stx z:$14
    bcs @loc_C18A51
    rep #$20
    .a16
    lda a:$E126,x
    bpl @loc_C18A41
    stz a:$E110,x
    stz a:$E120,x
    stz a:$E130,x
    rts
@loc_C18A41:
    sta a:$E116,x
    lda a:$E136,x
    sta a:$E126,x
    lda #$8000
    sta a:$E136,x
    rts
@loc_C18A51:
    rep #$20
    sta a:$E116,x
    sep #$20
    .a8
    lda #$80
    sta a:$E127,x
    sta a:$E137,x
    rts

sub_C18A61:
    lda a:$E137,x
    cmp a:$E117,x
    bne @loc_C18A6C
    stz a:$E130,x
@loc_C18A6C:
    lda a:$E127,x
    cmp a:$E117,x
    bne @loc_C18A77
    stz a:$E120,x
@loc_C18A77:
    rep #$20
    .a16
    lda a:$E110,x
    sta a:$E120,x
    sta a:$E130,x
    stz a:$E12E,x
    stz a:$E11E,x
    stz a:$E13C,x
    lda #$0008
    sta a:$E12C,x
    lda #$0010
    sta a:$E11C,x
    stz a:$E112,x
    lda #$0404
    sta a:$E122,x
    sta a:$E132,x
    stz a:$E124,x
    lda a:$E118,x
    sta a:$E128,x
    sta a:$E138,x
    lda a:$E12A,x
    sta a:$E11A,x
    txa
    lsr a
    tay
    lda #$0010
    sta z:$00
    lda #$CB00
@loc_C18AC0:
    sta a:$C060,y
    iny
    iny
    dec z:$00
    bne @loc_C18AC0
    sep #$20
    .a8
    lda #$00
    xba
    lda a:$E010,x
    rep #$20
    .a16
    beq @loc_C18B00
    bmi @loc_C18AED
    dec a
    beq @loc_C18B13
    lda a:$E118,x
    clc
    adc #$000C
    sta a:$E128,x
    clc
    adc #$0012
    sta a:$E138,x
    bra @loc_C18B24
@loc_C18AED:
    lda a:$E118,x
    sec
    sbc #$000C
    sta a:$E128,x
    sec
    sbc #$0012
    sta a:$E138,x
    bra @loc_C18B24
@loc_C18B00:
    lda a:$E11A,x
    sec
    sbc #$000C
    sta a:$E12A,x
    sec
    sbc #$0012
    sta a:$E13A,x
    bra @loc_C18B24
@loc_C18B13:
    lda a:$E11A,x
    clc
    adc #$000C
    sta a:$E12A,x
    clc
    adc #$0012
    sta a:$E13A,x
@loc_C18B24:
    sec
    rts

sub_C18B26:
    rep #$20
    .a16
    lda a:$E113,x
    and #$007F
    bne @loc_C18B31
    rts
@loc_C18B31:
    clc
    adc a:$E11C,x
    and #$003F
    sta a:$E11C,x
    lda a:$E12C,x
    clc
    adc a:$E123,x
    and #$003F
    sta a:$E12C,x
    lda a:$E13C,x
    clc
    adc a:$E133,x
    and #$003F
    sta a:$E13C,x
    sep #$20
    .a8
    lda a:$E132,x
    sta a:$E133,x
    lda a:$E123,x
    sta a:$E132,x
    lda a:$E122,x
    sta a:$E123,x
    lda a:$E113,x
    sta a:$E122,x
    lda a:$E124,x
    beq @loc_C18B7E
    dec a
    sta a:$E124,x
    beq @loc_C18B7F
    cmp #$02
    beq @loc_C18B7F
@loc_C18B7E:
    rts
@loc_C18B7F:
    brl loc_C18952

sub_C18B82:
    rep #$20
    .a16
    lda a:$E118,x
    clc
    adc #$0008
    sta a:$E128,x
    sec
    sbc #$0010
    sta a:$E138,x
    lda a:$E11A,x
    clc
    adc #$0005
    sta a:$E12A,x
    adc #$0003
    sta a:$E13A,x
    sec
    sbc #$0010
    sta a:$E11A,x
    stz a:$E11C,x
    txy
    jsr sub_C186D1
    tax
    sep #$20
    .a8
    lda f:data_D02AA1,x
    tyx
    pha
    sta a:$E110,x
    sta a:$E120,x
    sta a:$E130,x
    lda a:$E111,x
    and #$0F
    cmp #$08
    bne @loc_C18BD2
    lda #$40
    tsb z:$F1
@loc_C18BD2:
    lda a:$E179,x
    bne @loc_C18BDD
    lda a:$E178,x
    sta a:$E179,x
@loc_C18BDD:
    lda a:$E17A,x
    bne @loc_C18BE8
    lda a:$E178,x
    sta a:$E17A,x
@loc_C18BE8:
    lda a:$E178,x
    and #$07
    dec a
    asl a
    sta a:$E117,x
    stz a:$E116,x
    lda a:$E179,x
    and #$07
    dec a
    asl a
    sta a:$E127,x
    stz a:$E126,x
    lda a:$E17A,x
    and #$07
    dec a
    asl a
    sta a:$E137,x
    stz a:$E136,x
    pla
    bne @loc_C18C2E
@loc_C18C12:
    lda a:$E178,x
    cmp a:$E17A,x
    bne @loc_C18C1F
    lda #$80
    sta a:$E137,x
@loc_C18C1F:
    lda a:$E178,x
    cmp a:$E179,x
    bne @loc_C18C2C
    lda #$80
    sta a:$E127,x
@loc_C18C2C:
    clc
    rts
@loc_C18C2E:
    cmp #$04
    bne @loc_C18C35
    brl sub_C18A61
@loc_C18C35:
    bcs @loc_C18C12
    lda #$05
    sta a:$E114,x
    lda #$0F
    sta a:$E124,x
    lda #$19
    sta a:$E134,x
    lda #$70
    sta a:$E115,x
    sta a:$E125,x
    sta a:$E135,x
    stz a:$E113,x
    stz a:$E123,x
    stz a:$E133,x
    lda a:$E010,x
    bmi @loc_C18C73
    beq @loc_C18C81
    cmp #$01
    beq @loc_C18C85
    lda #$C0
    sta a:$E112,x
    lda #$00
    sta a:$E122,x
    lda #$40
    bra @loc_C18C91
@loc_C18C73:
    lda #$C0
    sta a:$E112,x
    lda #$40
    sta a:$E122,x
    lda #$80
    bra @loc_C18C91
@loc_C18C81:
    lda #$C0
    bra @loc_C18C87
@loc_C18C85:
    lda #$40
@loc_C18C87:
    sta a:$E112,x
    lda #$00
    sta a:$E122,x
    lda #$80
@loc_C18C91:
    sta a:$E132,x
    sec
    rts

sub_C18C96:
    ldx z:$14
    sep #$20
    .a8
    lda a:$E110,x
    cmp #$08
    bcc @loc_C18CB9
    pha
    phx
    jsl sub_C0E328
    sep #$20
    plx
    pla
    stx z:$14
    jsl Fx_RunSpellEffectFar
    jsl sub_C0E351
    sep #$20
    ldx z:$14
@loc_C18CB9:
    stz a:$E060,x
    ldy a:$E116,x
    phx
    jsr sub_C18D12
    rep #$10
    .i16
    plx
    bcc @loc_C18CCB
    jsr sub_C18D09
@loc_C18CCB:
    ldy a:$E126,x
    bmi @loc_C18CED
    phx
    jsr sub_C18D12
    rep #$10
    plx
    bcc @loc_C18CDC
    jsr sub_C18D09
@loc_C18CDC:
    ldy a:$E136,x
    bmi @loc_C18CED
    phx
    jsr sub_C18D12
    rep #$10
    plx
    bcc @loc_C18CED
    jsr sub_C18D09
@loc_C18CED:
    sep #$20
    lda a:$E108,x
    bpl @loc_C18CF8
    txy
    jmp sub_C187C2
@loc_C18CF8:
    cpx #$0600
    bcs @loc_C18D08
    lda a:$E060,x
    bne @loc_C18D08
    stz a:$E104,x
    jmp sub_C18DAB
@loc_C18D08:
    rts

sub_C18D09:
    tay
    phx
    jsr sub_C18D12
    rep #$10
    .i16
    plx
    rts

sub_C18D12:
    sep #$20
    .a8
    bit z:$ED
    bmi @loc_C18D1F
    .i16
    cpy #$0600
    bcc @loc_C18D1F
@loc_C18D1D:
    clc
    rts
@loc_C18D1F:
    lda a:$E000,y
    beq @loc_C18D1D
    bmi @loc_C18D1D
    rep #$20
    .a16
    lda a:$E116,x
    phx
    phy
    jsl sub_C00054
    rep #$20
    and #$00FF
    beq @loc_C18D3F
    cmp #$0080
    txa
    ply
    plx
    rts
@loc_C18D3F:
    ply
    plx
    sep #$20
    .a8
    lda #$80
    sta a:$E108,y
    lda a:$E170,x
    sta a:$E10A,y
    lda a:$E110,x
    sta a:$E109,y
    lda a:$E111,x
    sta a:$E10B,y
    phx
    lda a:$E060,y
    beq @loc_C18D75
    cmp #$40
    beq @loc_C18D75
    cmp #$C0
    bne @loc_C18D6D
    jsr sub_C181F2
    bra @loc_C18D75
@loc_C18D6D:
    rep #$20
    .a16
    pla
    sta a:$E10C,y
    clc
    rts
@loc_C18D75:
    rep #$20
    pla
    sta a:$E10C,y
    jsr sub_C187C2
    clc
    rts

sub_C18D80:
    lda a:$E110,x
    ora a:$E120,x
    ora a:$E130,x
    beq @loc_C18D8D
    bra sub_C18DC5
@loc_C18D8D:
    rep #$20
    .a16
    sep #$20
    .a8
    stz a:$E104,x
    lda a:$E108,x
    bpl @loc_C18D9D
    txy
    jmp sub_C187C2
@loc_C18D9D:
    sep #$20
    stz a:$E060,x
    .i16
    cpx #$0600
    bcc sub_C18DAB
    bit z:$ED
    bpl loc_C18DBE

sub_C18DAB:
    sep #$20
    .a8
    .i16
    cpx #$0600
    bcc @loc_C18DB6
    bit z:$5C
    bmi loc_C18DBF
@loc_C18DB6:
    jsl sub_C0E9F4
    rep #$10
    ldx z:$14

loc_C18DBE:
    rts

loc_C18DBF:
    .a8
    lda #$02
    sta a:$E001,x
    rts

sub_C18DC5:
    sep #$20
    .a8
    lda a:$E110,x
    cmp #$04
    bne @loc_C18DCF
    rts
@loc_C18DCF:
    .i16
    ldy #$0000
    jsr sub_C18DDE
    ldy #$0010
    jsr sub_C18DDE
    ldy #$0020

sub_C18DDE:
    sty z:$00
    rep #$20
    .a16
    txa
    ora z:$00
    tay
    sep #$20
    .a8
    lda a:$E110,y
    beq @loc_C18DF6
    lda a:$E114,y
    beq @loc_C18DF7
    dec a
    sta a:$E114,y
@loc_C18DF6:
    rts
@loc_C18DF7:
    lda a:$E113,y
    cmp a:$E115,y
    bcs @loc_C18E04
    inc a
    inc a
    sta a:$E113,y
@loc_C18E04:
    phy
    lda a:$E117,y
    xba
    lda #$00
    tay
    lda a:$E000,y
    beq @loc_C18E13
    bpl @loc_C18E1A
@loc_C18E13:
    lda #$00
    ply
    sta a:$E110,y
    rts
@loc_C18E1A:
    ply
    rep #$20
    .a16
    lda a:$E112,y
    sta z:$02
    lda a:$E11C,y
    and #$0F0F
    sta z:$0C
    lda a:$E118,y
    clc
    adc a:$E020,x
    sta z:$04
    lda a:$E074,x
    and #$007F
    clc
    adc a:$E045,x
    eor #$FFFF
    sec
    adc a:$E022,x
    clc
    adc a:$E11A,y
    sta z:$06
    lda a:$E116,y
    phy
    tay
    jsr sub_C18E93
    ply
    bcc @loc_C18E74
    rep #$20
    lda z:$02
    sta a:$E112,y
    lda z:$0C
    sta a:$E11C,y
    lda z:$04
    clc
    adc a:$E118,y
    sta a:$E118,y
    lda z:$06
    clc
    adc a:$E11A,y
    sta a:$E11A,y
    rts
@loc_C18E74:
    rep #$20
    lda a:$E116,y
    phy
    phx
    tay
    jsr sub_C18D12
    bcs @loc_C18E8B
    plx
    ply
    sep #$20
    .a8
    lda #$00
    sta a:$E110,y
    rts
@loc_C18E8B:
    plx
    ply
    rep #$20
    .a16
    sta a:$E116,y
    rts

sub_C18E93:
    sep #$20
    .a8
    rep #$20
    .a16
    lda a:$E074,y
    and #$007F
    clc
    adc a:$E045,y
    eor #$FFFF
    sec
    adc a:$E022,y
    sec
    sbc z:$06
    sta z:$08
    lda a:$E020,y
    sec
    sbc z:$04
    sta z:$0A
    bpl @loc_C18ED1
    eor #$FFFF
    inc a
    sta z:$0A
    lda z:$08
    bmi @loc_C18EC6
    lda #$0040
    bra @loc_C18EDE
@loc_C18EC6:
    eor #$FFFF
    inc a
    sta z:$08
    lda #$0080
    bra @loc_C18EEF
@loc_C18ED1:
    lda z:$08
    bpl @loc_C18EEC
    eor #$FFFF
    inc a
    sta z:$08
    lda #$00C0
@loc_C18EDE:
    pha
    lda z:$0A
    pha
    lda z:$08
    sta z:$0A
    pla
    sta z:$08
    pla
    bra @loc_C18EEF
@loc_C18EEC:
    lda #$0000
@loc_C18EEF:
    sta z:$00
    lda z:$08
    cmp z:$0A
    bcc @loc_C18F06
    pha
    lda z:$0A
    sta z:$08
    pla
    sta z:$0A
    lda #$8000
    tsb z:$00
    lda z:$08
@loc_C18F06:
    asl a
    asl a
    asl a
    asl a
    sta f:WRDIVL
    sep #$20
    .a8
    lda z:$0A
    cmp #$18
    bcs @loc_C18F18
    clc
    rts
@loc_C18F18:
    sta f:WRDIVB
    eor #$FF
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$03
    bcs @loc_C18F29
    lda #$03
@loc_C18F29:
    sta z:$0A
    lda #$00
    xba
    lda f:RDDIVL
    cmp #$11
    bcc @loc_C18F38
    lda #$10
@loc_C18F38:
    phx
    tax
    lda z:$03
    cmp #$20
    bcc @loc_C18F6B
    lda f:data_C19006,x
    bit z:$01
    bpl @loc_C18F4A
    eor #$3F
@loc_C18F4A:
    ora z:$00
    sec
    sbc z:$02
    beq @loc_C18F6B
    bpl @loc_C18F60
    cmp #$FB
    bcs @loc_C18F66
    lda z:$02
    sec
    sbc z:$0A
    sta z:$02
    bra @loc_C18F6B
@loc_C18F60:
    cmp #$05
    bcc @loc_C18F67
    lda z:$0A
@loc_C18F66:
    clc
@loc_C18F67:
    adc z:$02
    sta z:$02
@loc_C18F6B:
    lda z:$03
    sta f:WRMPYA
    rep #$20
    .a16
    lda z:$02
    and #$003F
    asl a
    asl a
    asl a
    tax
    phy
    eor #$01FE
    inc a
    inc a
    tay
    bit z:$01
    bvc @loc_C18F8B
    phy
    phx
    ply
    plx
@loc_C18F8B:
    lda f:data_C0FD22,x
    lsr a
    sta z:$0A
    tyx
    lda f:data_C0FD22,x
    lsr a
    ply
    plx
    sep #$20
    .a8
    sta f:WRMPYB
    lda #$00
    xba
    bit z:$02
    bpl @loc_C18FAB
    bvs @loc_C18FC1
    bvc @loc_C18FAD
@loc_C18FAB:
    bvc @loc_C18FC1
@loc_C18FAD:
    lda f:RDMPYH
    clc
    adc z:$0C
    sta z:$0C
    lsr a
    lsr a
    lsr a
    rep #$20
    .a16
    eor #$FFFF
    inc a
    bra @loc_C18FCF
@loc_C18FC1:
    lda f:RDMPYH
    clc
    adc z:$0C
    sta z:$0C
    lsr a
    lsr a
    lsr a
    rep #$20
@loc_C18FCF:
    sta z:$04
    sep #$20
    .a8
    lda z:$0A
    sta f:WRMPYB
    lda #$00
    xba
    bit z:$02
    bpl @loc_C18FF4
    lda f:RDMPYH
    clc
    adc z:$0D
    sta z:$0D
    lsr a
    lsr a
    lsr a
    rep #$20
    .a16
    eor #$FFFF
    inc a
    bra @loc_C19002
@loc_C18FF4:
    lda f:RDMPYH
    clc
    adc z:$0D
    sta z:$0D
    lsr a
    lsr a
    lsr a
    rep #$20
@loc_C19002:
    sta z:$06
    sec
    rts

data_C19006:
    .incbin "rom/C19006.bin"
