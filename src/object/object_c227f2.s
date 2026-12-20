; object/object_c227f2.s
; C2:27F2-C2:37F8
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export sub_C227F2, sub_C2285B, sub_C228FA, sub_C22913, sub_C22934, sub_C22955, sub_C22976
.export sub_C22992, sub_C229BD, sub_C229EA, sub_C22A57, sub_C22A59, sub_C22A60, sub_C22AA6
.export sub_C22AC3, sub_C22B2F, sub_C22B94, sub_C22BC3, sub_C22CBF, sub_C22CE6, sub_C22D69
.export sub_C22E2A, sub_C22E50, sub_C22E77, sub_C22F61, sub_C2300B, sub_C23057, sub_C230C2
.export sub_C230E3, sub_C2310A, sub_C23224, sub_C2325A, sub_C232BC, sub_C23313, sub_C23372
.export sub_C23385, sub_C233BE, sub_C23438, sub_C234B0, sub_C234B9, sub_C236BC, sub_C236FF

sub_C227F2:
    ldx z:$87
    .a16
    lda #$0001
    sta a:$0094,x
    lda a:$009E,x
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    sta z:$76
    sta a:bgModeShadow,x
    lda z:$87
    clc
    adc #$0100
    sta z:$79
    sta a:layer2Width,x
    lda #$0020
    sta z:$66
    jsr sub_C228C6
    ldx z:$87
    lda #$C200
    sta z:$77
    lda a:layer1Width,x
    asl a
    tax
    lda f:data_D0BB24,x
    sta z:$76
    ldx z:$C5
    txy
@loc_C22832:
    lda [$76],y
    sta z:$95,x
    iny
    iny
    inx
    inx
    .i16
    cpx #$0020
    bcc @loc_C22832
    ldx z:$87
    lda #$0295
    sta z:$76
    lda z:$87
    clc
    adc #$0160
    sta z:$79
    sta a:$00A3,x
    lda #$0020
    sta z:$66
    jsr sub_C228C6
    clc
    rts

sub_C2285B:
    ldx z:$87
    inc a:$0094,x
    lda a:$009E,x
    .a16
    and #$0F00
    xba
    asl a
    sta z:$68
    lda a:$009E,x
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    adc z:$68
    sta z:$76
    sta a:bgModeShadow,x
    lda z:$87
    clc
    adc #$0030
    sta z:$79
    sta a:layer2Width,x
    lda #$0002
    sta z:$66
    jsr sub_C228C6
    ldx z:$87
    lda a:layer1Width,x
    asl a
    tax
    lda z:$68
    clc
    adc f:data_D0BB24,x
    tax
    .i16
    ldy #$0295
    lda #$0001
    mvn $C20000,$7E0000
    ldx z:$87
    lda #$0295
    sta z:$76
    lda z:$87
    clc
    adc #$0036
    sta z:$79
    sta a:$00A3,x
    lda #$0002
    sta z:$66
    jsr sub_C228C6
    clc
    rts

sub_C228C6:
    sep #$10
    .i8
    ldy z:$C5
@loc_C228CA:
    .a16
    lda #$7C00
    and ($76),y
    lsr a
    lsr a
    sta ($79)
    inc z:$79
    inc z:$79
    lda #$03E0
    and ($76),y
    asl a
    asl a
    asl a
    sta ($79)
    inc z:$79
    inc z:$79
    lda #$001F
    and ($76),y
    xba
    sta ($79)
    inc z:$79
    inc z:$79
    iny
    iny
    cpy z:$66
    bne @loc_C228CA
    rep #$10
    .i16
    rts

sub_C228FA:
    ldx z:$87
    inc a:$0094,x
    lda a:layer2Width,x
    sta z:$76
    lda a:$00A3,x
    sta z:$79
    .a16
    lda #$0018
    sta z:$66
    jsr sub_C22999
    clc
    rts

sub_C22913:
    ldx z:$87
    inc a:$0094,x
    lda a:layer2Width,x
    clc
    .a16
    adc #$0018
    sta z:$76
    lda a:$00A3,x
    clc
    adc #$0018
    sta z:$79
    lda #$0018
    sta z:$66
    jsr sub_C22999
    clc
    rts

sub_C22934:
    ldx z:$87
    inc a:$0094,x
    lda a:layer2Width,x
    clc
    .a16
    adc #$0030
    sta z:$76
    lda a:$00A3,x
    clc
    adc #$0030
    sta z:$79
    lda #$0018
    sta z:$66
    jsr sub_C22999
    clc
    rts

sub_C22955:
    ldx z:$87
    inc a:$0094,x
    lda a:layer2Width,x
    clc
    .a16
    adc #$0048
    sta z:$76
    lda a:$00A3,x
    clc
    adc #$0048
    sta z:$79
    lda #$0018
    sta z:$66
    jsr sub_C22999
    clc
    rts

sub_C22976:
    ldx z:$87
    .a16
    lda #$0002
    sta a:$0094,x
    lda a:layer2Width,x
    sta z:$76
    lda a:$00A3,x
    sta z:$79
    lda #$0006
    sta z:$66
    jsr sub_C22999
    clc
    rts

sub_C22992:
    ldx z:$87
    inc a:$0094,x
    clc
    rts

sub_C22999:
    lda a:tileAnim2Count,x
    sta z:$68
    sep #$10
    .i8
    ldy z:$C5
@loc_C229A2:
    lda ($79),y
    sec
    sbc ($76),y
    sta z:$46
    lda z:$68
    sta z:$4E
    jsr sub_C22D69
    lda z:$56
    sta ($79),y
    iny
    iny
    cpy z:$66
    bne @loc_C229A2
    rep #$10
    .i16
    rts

sub_C229BD:
    ldx z:$87
    lda a:layer2Width,x
    sta z:$76
    lda a:$00A3,x
    sta z:$79
    .a16
    lda #$0060
    sta z:$66
    jsr sub_C22A17
    lda a:bgModeShadow,x
    sta z:$79
    lda #$0060
    sta z:$66
    jsr sub_C22A27
    ldx z:$87
    dec a:tileAnim2Count,x
    bne @loc_C229E8
    inc a:$0094,x
@loc_C229E8:
    clc
    rts

sub_C229EA:
    ldx z:$87
    lda a:layer2Width,x
    sta z:$76
    lda a:$00A3,x
    sta z:$79
    .a16
    lda #$0006
    sta z:$66
    jsr sub_C22A17
    lda a:bgModeShadow,x
    sta z:$79
    lda #$0006
    sta z:$66
    jsr sub_C22A27
    ldx z:$87
    dec a:tileAnim2Count,x
    bne @loc_C22A15
    inc a:$0094,x
@loc_C22A15:
    clc
    rts

sub_C22A17:
    ldy z:$C5
@loc_C22A19:
    clc
    lda ($76),y
    adc ($79),y
    sta ($76),y
    iny
    iny
    cpy z:$66
    bne @loc_C22A19
    rts

sub_C22A27:
    ldy z:$C5
@loc_C22A29:
    lda ($76),y
    iny
    iny
    .a16
    and #$1F00
    asl a
    asl a
    sta z:$68
    lda ($76),y
    iny
    iny
    and #$1F00
    lsr a
    lsr a
    lsr a
    ora z:$68
    sta z:$68
    lda ($76),y
    iny
    iny
    and #$1F00
    xba
    ora z:$68
    sta ($79)
    inc z:$79
    inc z:$79
    cpy z:$66
    bne @loc_C22A29
    rts

sub_C22A57:
    sec
    rts

sub_C22A59:
    sep #$20
    .a8
    xba
    inc a
    xba
    rep #$20
    .a16

sub_C22A60:
    .a16
    and #$03FF
    jsr sub_C22A67
    rts

sub_C22A67:
    .a16
    cmp #$0200
    bcs @loc_C22A70
    jsr sub_C22A7B
    rts
@loc_C22A70:
    and #$01FF
    jsr sub_C22A7B
    eor #$FFFF
    inc a
    rts

sub_C22A7B:
    .a16
    cmp #$00FF
    bcs @loc_C22A84
    jsr sub_C22A92
    rts
@loc_C22A84:
    sta a:$0266
    lda #$0200
    sec
    sbc a:$0266
    jsr sub_C22A92
    rts

sub_C22A92:
    tax
    .a16
    cmp #$00F6
    bcs @loc_C22AA2
    lda f:data_D97DE0,x
    rep #$20
    and #$00FF
    rts
@loc_C22AA2:
    lda #$0100
    rts

sub_C22AA6:
    lda z:$46
    sta f:WRMPYA
    lda z:$4E
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYL
    sta z:$56
    lda f:RDMPYH
    sta z:$57
    rts

sub_C22AC3:
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    stz z:$58
    stz z:$59
    lda z:$46
    sta a:WRMPYA
    lda z:$4E
    sta a:WRMPYB
    lda z:$47
    sta a:WRMPYA
    nop
    lda a:RDMPYL
    sta z:$56
    lda a:RDMPYH
    sta z:$57
    lda z:$4E
    sta a:WRMPYB
    lda z:$46
    sta a:WRMPYA
    nop
    lda a:RDMPYL
    clc
    adc z:$57
    sta z:$57
    lda a:RDMPYH
    adc z:$58
    sta z:$58
    lda z:$4F
    sta a:WRMPYB
    lda z:$47
    sta a:WRMPYA
    nop
    lda a:RDMPYL
    clc
    adc z:$57
    sta z:$57
    lda a:RDMPYH
    adc z:$58
    sta z:$58
    lda z:$4F
    sta a:WRMPYB
    plb
    rep #$20
    .a16
    nop
    lda f:RDMPYL
    clc
    adc z:$58
    sta z:$58
    rts

sub_C22B2F:
    php
    sep #$10
    .i8
    stz z:$56
    stz z:$58
    stz z:$5A
    stz z:$5C
    ldx #$20
@loc_C22B3C:
    asl z:$56
    rol z:$58
    rol z:$5A
    rol z:$5C
    asl z:$4E
    rol z:$50
    bcc @loc_C22B63
    lda z:$56
    clc
    adc z:$46
    sta z:$56
    lda z:$58
    adc z:$48
    sta z:$58
    lda z:$5A
    adc z:$C5
    sta z:$5A
    lda z:$5C
    adc z:$C5
    sta z:$5C
@loc_C22B63:
    dex
    bne @loc_C22B3C
    plp
    rts
    .incbin "rom/C22B68.bin"

sub_C22B94:
    lda z:$46
    eor z:$4E
    pha
    lda z:$46
    bpl @loc_C22BA4
    sec
    lda z:$C5
    sbc z:$46
    sta z:$46
@loc_C22BA4:
    lda z:$4E
    bpl @loc_C22BAF
    sec
    lda z:$C5
    sbc z:$4E
    sta z:$4E
@loc_C22BAF:
    jsr sub_C22AC3
    pla
    bpl @loc_C22BC2
    sec
    lda z:$C5
    sbc z:$56
    sta z:$56
    lda z:$C5
    sbc z:$58
    sta z:$58
@loc_C22BC2:
    rts

sub_C22BC3:
    lda z:$48
    eor z:$50
    pha
    lda z:$48
    bpl @loc_C22BD9
    sec
    lda z:$C5
    sbc z:$46
    sta z:$46
    lda z:$C5
    sbc z:$48
    sta z:$48
@loc_C22BD9:
    lda z:$50
    bpl @loc_C22BEA
    sec
    lda z:$C5
    sbc z:$4E
    sta z:$4E
    lda z:$C5
    sbc z:$50
    sta z:$50
@loc_C22BEA:
    jsr sub_C22B2F
    pla
    bpl @loc_C22C09
    sec
    lda z:$C5
    sbc z:$56
    sta z:$56
    lda z:$C5
    sbc z:$58
    sta z:$58
    lda z:$C5
    sbc z:$5A
    sta z:$5A
    lda z:$C5
    sbc z:$5C
    sta z:$5C
@loc_C22C09:
    rts

sub_C22C0A:
    lda z:$46
    php
    sta f:M7A
    lda z:$C5
    plp
    bpl @loc_C22C18
    .a8
    lda #$FF
@loc_C22C18:
    sta f:M7A
    lda z:$4E
    sta f:M7B
    lda f:MPYL
    sta z:$56
    lda f:MPYM
    sta z:$57
    rts

sub_C22C2F:
    sep #$20
    .a8
    lda z:$46
    sta f:M7A
    lda z:$47
    sta f:M7A
    lda z:$4E
    sta f:M7B
    lda f:MPYL
    sta z:$56
    lda f:MPYM
    sta z:$57
    lda f:MPYH
    sta z:$58
    stz z:$59
    bpl @loc_C22C5D
    lda #$FF
    sta z:$59
@loc_C22C5D:
    lda z:$46
    sta f:M7A
    lda z:$47
    sta f:M7A
    lda z:$4F
    sta f:M7B
    clc
    lda z:$C5
    adc z:$56
    sta z:$56
    lda f:MPYL
    adc z:$57
    sta z:$57
    lda f:MPYM
    adc z:$58
    sta z:$58
    lda f:MPYH
    adc z:$59
    sta z:$59
    rep #$20
    .a16
    rts

sub_C22C91:
    lda z:$46
    sta f:WRDIVL
    .a8
    lda #$00
    sta f:WRDIVH
    lda z:$4E
    beq @loc_C22CBC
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
    sta z:$56
    lda f:RDMPYL
    sta z:$5E
    lda z:$C5
    rts
@loc_C22CBC:
    lda #$FF
    rts

sub_C22CBF:
    lda z:$4E
    beq @loc_C22CE2
    php
    sep #$10
    .i8
    stz z:$56
    lda z:$C5
    ldx #$10
@loc_C22CCC:
    asl z:$56
    asl z:$46
    rol a
    cmp z:$4E
    bcc @loc_C22CD9
    sbc z:$4E
    inc z:$56
@loc_C22CD9:
    dex
    bne @loc_C22CCC
    sta z:$5E
    plp
    lda z:$C5
    rts
@loc_C22CE2:
    .a16
    lda #$FFFF
    rts

sub_C22CE6:
    lda z:$4E
    ora z:$50
    beq @loc_C22D2A
    php
    sep #$10
    .i8
    stz z:$56
    stz z:$58
    stz z:$5E
    stz z:$60
    ldx #$20
@loc_C22CF9:
    asl z:$56
    rol z:$58
    asl z:$46
    rol z:$48
    rol z:$5E
    rol z:$60
    sec
    lda z:$5E
    sbc z:$4E
    lda z:$60
    sbc z:$50
    bcc @loc_C22D23
    sec
    lda z:$5E
    sbc z:$4E
    sta z:$5E
    lda z:$60
    sbc z:$50
    sta z:$60
    inc z:$56
    bne @loc_C22D23
    inc z:$58
@loc_C22D23:
    dex
    bne @loc_C22CF9
    plp
    lda z:$C5
    rts
@loc_C22D2A:
    .a16
    lda #$FFFF
    rts

sub_C22D2E:
    lda z:$46
    pha
    eor z:$4E
    pha
    lda z:$46
    bpl @loc_C22D3F
    sec
    lda z:$C5
    sbc z:$46
    sta z:$46
@loc_C22D3F:
    lda z:$4E
    bpl @loc_C22D4A
    sec
    lda z:$C5
    sbc z:$4E
    sta z:$4E
@loc_C22D4A:
    jsr sub_C22C91
    bne @loc_C22D64
    pla
    bpl @loc_C22D59
    sec
    lda z:$C5
    sbc z:$56
    sta z:$56
@loc_C22D59:
    pla
    bpl @loc_C22D63
    sec
    lda z:$C5
    sbc z:$5E
    sta z:$5E
@loc_C22D63:
    rts
@loc_C22D64:
    pla
    pla
    .a8
    lda #$FF
    rts

sub_C22D69:
    lda z:$46
    pha
    eor z:$4E
    pha
    lda z:$46
    bpl @loc_C22D7A
    sec
    lda z:$C5
    sbc z:$46
    sta z:$46
@loc_C22D7A:
    lda z:$4E
    bpl @loc_C22D85
    sec
    lda z:$C5
    sbc z:$4E
    sta z:$4E
@loc_C22D85:
    jsr sub_C22CBF
    bne @loc_C22D9F
    pla
    bpl @loc_C22D94
    sec
    lda z:$C5
    sbc z:$56
    sta z:$56
@loc_C22D94:
    pla
    bpl @loc_C22D9E
    sec
    lda z:$C5
    sbc z:$5E
    sta z:$5E
@loc_C22D9E:
    rts
@loc_C22D9F:
    pla
    pla
    .a16
    lda #$FFFF
    rts

sub_C22DA5:
    lda z:$48
    pha
    eor z:$50
    pha
    lda z:$48
    bpl @loc_C22DBC
    sec
    lda z:$C5
    sbc z:$46
    sta z:$46
    lda z:$C5
    sbc z:$48
    sta z:$48
@loc_C22DBC:
    lda z:$50
    bpl @loc_C22DCD
    sec
    lda z:$C5
    sbc z:$4E
    sta z:$4E
    lda z:$C5
    sbc z:$50
    sta z:$50
@loc_C22DCD:
    jsr sub_C22CE6
    bne @loc_C22DF3
    pla
    bpl @loc_C22DE2
    sec
    lda z:$C5
    sbc z:$56
    sta z:$56
    lda z:$C5
    sbc z:$58
    sta z:$58
@loc_C22DE2:
    pla
    bpl @loc_C22DF2
    sec
    lda z:$C5
    sbc z:$5E
    sta z:$5E
    lda z:$C5
    sbc z:$60
    sta z:$60
@loc_C22DF2:
    rts
@loc_C22DF3:
    pla
    pla
    .a16
    lda #$FFFF
    rts

sub_C22DF9:
    sep #$10
    .i8
    stz z:$4E
    stz z:$4A
    ldx #$10
@loc_C22E01:
    lda z:$48
    .a16
    cmp #$4000
    lda z:$4A
    sbc z:$4E
    bcc @loc_C22E16
    sta z:$4A
    lda z:$48
    sbc #$4000
    sta z:$48
    sec
@loc_C22E16:
    rol z:$4E
    asl z:$46
    rol z:$48
    rol z:$4A
    asl z:$46
    rol z:$48
    rol z:$4A
    dex
    bne @loc_C22E01
    rep #$10
    .i16
    rts

sub_C22E2A:
    jsr sub_C22EA0
    jsr sub_C22EAF
    jsr sub_C22ECC
    jsr sub_C22EE3
    lda z:$6A
    lsr a
    bcs @loc_C22E43
    .a16
    lda #$0001
    sec
    sbc z:$6C
    sta z:$6C
@loc_C22E43:
    lda z:$6A
    clc
    adc z:$6C
    cmp #$0004
    bne @loc_C22E4F
    lda z:$C5
@loc_C22E4F:
    rts

sub_C22E50:
    jsr sub_C22EA0
    jsr sub_C22EAF
    jsr sub_C22ECC
    jsr sub_C22EF4
    lda z:$6A
    lsr a
    bcs @loc_C22E69
    .a16
    lda #$0002
    sec
    sbc z:$6C
    sta z:$6C
@loc_C22E69:
    lda z:$6A
    asl a
    clc
    adc z:$6C
    cmp #$0008
    bne @loc_C22E76
    lda z:$C5
@loc_C22E76:
    rts

sub_C22E77:
    jsr sub_C22EA0
    jsr sub_C22EAF
    jsr sub_C22ECC
    jsr sub_C22F1A
    lda z:$6A
    lsr a
    bcc @loc_C22E90
    .a16
    lda #$003F
    sec
    sbc z:$6C
    sta z:$6C
@loc_C22E90:
    lda z:$6A
    xba
    lsr a
    lsr a
    clc
    adc z:$6C
    cmp #$0100
    bcc @loc_C22E9F
    lda z:$C5
@loc_C22E9F:
    rts

sub_C22EA0:
    sec
    lda z:$46
    sbc z:$56
    sta z:$46
    sec
    lda z:$4E
    sbc z:$5E
    sta z:$4E
    rts

sub_C22EAF:
    stz z:$6A
    lda z:$4E
    bpl @loc_C22EB9
    inc z:$6A
    inc z:$6A
@loc_C22EB9:
    lda z:$46
    bpl @loc_C22EBF
    inc z:$6A
@loc_C22EBF:
    lda z:$6A
    .a16
    cmp #$0002
    bcc @loc_C22ECB
    eor #$0001
    sta z:$6A
@loc_C22ECB:
    rts

sub_C22ECC:
    lda z:$46
    bpl @loc_C22ED7
    sec
    lda z:$C5
    sbc z:$46
    sta z:$46
@loc_C22ED7:
    lda z:$4E
    bpl @loc_C22EE2
    sec
    lda z:$C5
    sbc z:$4E
    sta z:$4E
@loc_C22EE2:
    rts

sub_C22EE3:
    sec
    lda z:$4E
    sbc z:$46
    bcc @loc_C22EEE
    stz z:$6C
    bra @loc_C22EF3
@loc_C22EEE:
    .a16
    lda #$0001
    sta z:$6C
@loc_C22EF3:
    rts

sub_C22EF4:
    .a16
    lda #$0002
    sta z:$6C
    lda z:$4E
    sta z:$5E
    lsr z:$5E
    sec
    lda z:$5E
    sbc z:$46
    bcc @loc_C22F0A
    stz z:$6C
    bra @loc_C22F19
@loc_C22F0A:
    lda z:$46
    sta z:$56
    lsr z:$56
    sec
    lda z:$56
    sbc z:$4E
    bcs @loc_C22F19
    dec z:$6C
@loc_C22F19:
    rts

sub_C22F1A:
    .a16
    lda #$001F
    sta z:$6C
    lda z:$46
    cmp z:$4E
    bcc @loc_C22F3C
    jsr sub_C22CBF
    lda z:$56
    cmp #$0020
    bcc @loc_C22F32
    lda #$001F
@loc_C22F32:
    sta z:$56
    lda z:$6C
    sec
    sbc z:$56
    sta z:$6C
    rts
@loc_C22F3C:
    lda z:$46
    beq @loc_C22F54
    sta z:$56
    lda z:$4E
    sta z:$46
    lda z:$56
    sta z:$4E
    jsr sub_C22CBF
    lda z:$56
    cmp #$0020
    bcc @loc_C22F57
@loc_C22F54:
    lda #$001F
@loc_C22F57:
    sta z:$56
    lda z:$6C
    clc
    adc z:$56
    sta z:$6C
    rts

sub_C22F61:
    sec
    lda z:$A1
    sbc z:$99
    sta z:$A1
    sec
    lda z:$9D
    sbc z:$95
    sta z:$9D
    lda z:$9D
    bne @loc_C22F9A
    lda z:$A1
    sta z:$AD
    lda z:$AD
    bpl @loc_C22F82
    sec
    lda z:$C5
    sbc z:$AD
    sta z:$AD
@loc_C22F82:
    stz z:$A5
    stz z:$A7
    lda z:$A1
    bmi @loc_C22F92
    .a16
    lda #$0001
    sta z:$AB
    stz z:$A9
    rts
@loc_C22F92:
    lda #$FFFF
    sta z:$AB
    stz z:$A9
    rts
@loc_C22F9A:
    jsr sub_C22FCC
    stz z:$46
    lda z:$9D
    sta z:$48
    stz z:$50
    lda z:$AD
    sta z:$4E
    jsr sub_C22DA5
    lda z:$56
    sta z:$A5
    lda z:$58
    sta z:$A7
    stz z:$46
    lda z:$A1
    sta z:$48
    stz z:$50
    lda z:$AD
    sta z:$4E
    jsr sub_C22DA5
    lda z:$56
    sta z:$A9
    lda z:$58
    sta z:$AB
    rts

sub_C22FCC:
    lda z:$A1
    sta z:$46
    sta z:$4E
    jsr sub_C22B94
    lda z:$56
    sta z:$A5
    lda z:$58
    sta z:$A7
    lda z:$9D
    sta z:$46
    sta z:$4E
    jsr sub_C22B94
    lda z:$56
    sta z:$AD
    lda z:$58
    sta z:$AF
    clc
    lda z:$A5
    adc z:$AD
    sta z:$A5
    lda z:$A7
    adc z:$AF
    sta z:$A7
    lda z:$A5
    sta z:$46
    lda z:$A7
    sta z:$48
    jsr sub_C22DF9
    lda z:$4E
    sta z:$AD
    rts

sub_C2300B:
    sep #$30
    .a8
    .i8
    pha
    jsr sub_C2302C
    sta z:$46
    pla
    beq @loc_C23024
    inc a
    sta z:$4E
    jsr sub_C22AA6
    lda z:$57
    rep #$30
    .a16
    .i16
    and #$00FF
    rts
@loc_C23024:
    lda z:$46
    rep #$30
    and #$00FF
    rts

sub_C2302C:
    .i8
    ldx #$00
    jsr sub_C23048
    jsr sub_C23048
    ldx a:$033E
    lda a:$0306,x
    sta z:$46
    ldx a:$033D
    lda a:$0306,x
    eor z:$46
    sta a:$0306,x
    rts

sub_C23048:
    inc a:$033D,x
    lda a:$033D,x
    .a8
    cmp #$37
    bne @loc_C23055
    stz a:$033D,x
@loc_C23055:
    inx
    rts

sub_C23057:
    sep #$30
    .a8
    .i8
    sta a:$033D
    ldx #$00
@loc_C2305E:
    lda f:data_C2308B,x
    sta a:$0306,x
    inx
    cpx #$37
    bne @loc_C2305E
    lda a:$033D
    sta z:$46
    lda #$37
    sta z:$4E
    jsr sub_C22AA6
    lda z:$57
    sta a:$033D
    clc
    adc #$1F
    cmp #$37
    bcc @loc_C23085
    sec
    sbc #$37
@loc_C23085:
    sta a:$033E
    rep #$30
    .a16
    .i16
    rts

data_C2308B:
    .incbin "rom/C2308B.bin"

sub_C230C2:
    sep #$20
    .a8
    xba
    lda #$01
    sta f:soundCommand
    xba
    sta f:soundOperands
    lda #$04
    sta f:soundOperands+1
    lda #$0F
    sta f:soundOperands+2
    jsl Sound_Command
    rep #$20
    .a16
    rts

sub_C230E3:
    sep #$20
    .a8
    xba
    lda #$02
    sta f:soundCommand
    xba
    sta f:soundOperands
    rep #$20
    .a16
    txa
    sta f:soundOperands+1
    jsl Sound_Command
    rts

sub_C230FD:
    sep #$20
    .a8
    sta f:soundCommand
    jsl Sound_Command
    rep #$20
    .a16
    rts

sub_C2310A:
    sep #$20
    .a8
    sta f:soundOperands
    lda #$80
    sta f:soundCommand
    jsl Sound_Command
    rep #$20
    .a16
    rts

sub_C2311D:
    lda a:$0094,x
    asl a
    tax
    jmp (.loword(data_C23125),x)

data_C23125:
    .addr .loword(sub_C23129)
    .addr .loword(sub_C23151)

sub_C23129:
    ldx z:$87
    inc a:$0094,x
    stz a:bgModeShadow,x
    stz a:displaySettingByte,x
    stz a:$0066,x
    .a16
    lda #$0001
    sta a:drawnX2,x
    lda a:column2Vram+1,x
    asl a
    tax
    lda f:data_C23172,x
    ldx z:$87
    jsr SetupObj_SetAnimation
    lda #.loword(sub_C23182)
    sta a:tileAnimFlags,x

sub_C23151:
    ldx z:$87
    ldy a:bg1ScrollX,x
    lda a:column2Vram+1,y
    beq @loc_C23170
    cmp a:column2Vram+1,x
    beq @loc_C2316E
    sta a:column2Vram+1,x
    asl a
    tax
    lda f:data_C23172,x
    ldx z:$87
    jsr SetupObj_SetAnimation
@loc_C2316E:
    clc
    rts
@loc_C23170:
    sec
    rts

data_C23172:
    .byte $00, $00, $03, $00, $04, $00, $05, $00, $06, $00, $00, $00, $06, $00, $05, $00

sub_C23182:
    lda a:bg1ScrollX,x
    tay
    lda a:$002B,y
    sta a:$002B,x
    lda a:$0032,y
    clc
    adc a:row2Vram+1,y
    sta a:$0032,x
    rts

sub_C23197:
    lda a:$0094,x
    asl a
    tax
    jmp (.loword(data_C2319F),x)

data_C2319F:
    .addr .loword(sub_C231A3)
    .addr .loword(sub_C231C9)

sub_C231A3:
    ldx z:$87
    inc a:$0094,x
    .a16
    lda #$7FFF
    sta a:tsShadow,x
    lda #$0001
    sta a:$000B,x
    stz a:bgModeShadow,x
    stz a:displaySettingByte,x
    stz a:$0066,x
    lda #$0001
    sta a:$0000,x
    lda #$015C
    jsr SetupObj_SetAnimation

sub_C231C9:
    ldx z:$87
    lda a:$009E,x
    beq @loc_C231D2
    clc
    rts
@loc_C231D2:
    sec
    rts

sub_C231D4:
    lda a:$0094,x
    asl a
    tax
    jmp (.loword(data_C231DC),x)

data_C231DC:
    .addr .loword(sub_C231E0)
    .addr .loword(sub_C231F7)

sub_C231E0:
    ldx z:$87
    inc a:$0094,x
    .a16
    lda #$0001
    sta a:$0000,x
    lda #$07FF
    sta a:tsShadow,x
    lda a:tileAnim2Count,x
    jsr SetupObj_SetAnimation

sub_C231F7:
    ldx z:$87
    lda a:bg1ScrollX,x
    tax
    lda a:$002B,x
    sta z:$95
    lda a:$0032,x
    sta z:$97
    ldx z:$87
    lda z:$95
    clc
    adc a:bg1ScrollY,x
    sta a:$002B,x
    lda z:$97
    clc
    adc a:bg2ScrollX,x
    sta a:$0032,x
    lda a:$009E,x
    bne @loc_C23222
    sec
    rts
@loc_C23222:
    clc
    rts

sub_C23224:
    .i16
    ldy #$0000
    .a16
    lda #$7FFF
    sta z:$1A
    stz z:$1C
@loc_C2322E:
    tya
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:$0000,x
    and #$00FF
    cmp #$0001
    bne @loc_C23251
    lda a:$0190,x
    bmi @loc_C23251
    jsr SetupObj_GetDistanceTo
    cmp z:$1A
    bcs @loc_C23251
    sta z:$1A
    sty z:$1C
@loc_C23251:
    iny
    cpy #$0003
    bne @loc_C2322E
    lda z:$1C
    rts

sub_C2325A:
    .i16
    ldy #$0000
    stz z:$1A
    stz z:$1C
@loc_C23261:
    tya
    xba
    asl a
    clc
    .a16
    adc #$E000
    tax
    lda a:$0000,x
    and #$00FF
    cmp #$0001
    bne @loc_C23284
    lda a:$0190,x
    bmi @loc_C23284
    jsr SetupObj_GetDistanceTo
    cmp z:$1A
    bcc @loc_C23284
    sta z:$1A
    sty z:$1C
@loc_C23284:
    iny
    cpy #$0003
    bne @loc_C23261
    lda z:$1C
    rts

sub_C2328D:
    .i16
    ldy #$0000
@loc_C23290:
    tya
    xba
    asl a
    clc
    .a16
    adc #$E000
    tax
    lda a:$0000,x
    and #$00FF
    cmp #$0001
    bne @loc_C232B2
    lda a:$0190,x
    bmi @loc_C232B2
    lda a:$0190,x
    bit #$0012
    beq @loc_C232B2
    tya
    rts
@loc_C232B2:
    iny
    cpy #$0003
    bne @loc_C23290
    lda #$FFFF
    rts

sub_C232BC:
    lda z:$1A
    .a16
    eor #$FFFF
    inc a
    sta z:$1C
    lda a:cameraY1+1,x
    asl a
    asl a
    tay
    lda [$0C],y
    sta z:$95
    iny
    iny
    lda [$0C],y
    sta z:$97
    lda z:$95
    clc
    adc a:$003C,x
    sta a:$003C,x
    bmi @loc_C232EA
    cmp z:$1A
    bcc @loc_C232F3
    lda z:$1A
    sta a:$003C,x
    bra @loc_C232F3
@loc_C232EA:
    cmp z:$1C
    bcs @loc_C232F3
    lda z:$1C
    sta a:$003C,x
@loc_C232F3:
    lda z:$97
    clc
    adc a:bg3ScrollY,x
    sta a:bg3ScrollY,x
    bmi @loc_C23309
    cmp z:$1A
    bcc @loc_C23312
    lda z:$1A
    sta a:bg3ScrollY,x
    bra @loc_C23312
@loc_C23309:
    cmp z:$1C
    bcs @loc_C23312
    lda z:$1C
    sta a:bg3ScrollY,x
@loc_C23312:
    rts

sub_C23313:
    sta z:$3C
    lda a:cameraX1+1,x
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:$0002,x
    sta z:$9D
    lda a:$0004,x
    sta z:$A1
    ldx z:$87
    lda a:$002B,x
    sta z:$95
    lda a:$0032,x
    sta z:$99
    jsr sub_C22F61
    lda z:$A5
    sta z:$46
    lda z:$A7
    sta z:$48
    lda z:$3C
    sta z:$50
    stz z:$4E
    jsr sub_C22BC3
    lda z:$5A
    sta z:$95
    lda z:$A9
    sta z:$46
    lda z:$AB
    sta z:$48
    lda z:$3C
    sta z:$50
    stz z:$4E
    jsr sub_C22BC3
    lda z:$5A
    sta z:$97
    ldx z:$87
    lda z:$95
    sta a:$003C,x
    lda z:$97
    sta a:bg3ScrollY,x
    rts

sub_C23372:
    lda a:$0189,x
    .a16
    and #$00FF
    sta z:$95
    lda #$0064
    sec
    sbc z:$95
    lsr a
    sta a:$002D,x
    rts

sub_C23385:
    sta a:column2Vram+1,x
    sta a:$001E,x
    sta z:$95
    lda a:$002B,x
    sta z:$97
    lda a:$0032,x
    sta z:$99
    lda a:$0098,x
    .a16
    and #$0007
    ora #$2800
    tay
    .i16
    ldx #$311D
    jsr SetupObj_Allocate
    lda z:$87
    sta a:bg1ScrollX,x
    lda z:$95
    sta a:column2Vram+1,x
    lda z:$97
    sta a:$002B,x
    lda z:$99
    sta a:$0032,x
    lda z:$87
    rts

sub_C233BE:
    sta z:$9D
    sty z:$9F
    lda a:$002B,x
    clc
    adc z:$95
    sta z:$95
    lda a:$0066,x
    lsr a
    sta z:$99
    lda a:$0032,x
    clc
    adc z:$97
    sec
    sbc z:$99
    sta z:$97
    stx z:$99
    tya
    .a16
    and #$0003
    xba
    asl a
    clc
    adc #$E000
    sta z:$9B
    lda a:$0098,x
    and #$0003
    ora #$AA20
    tay
    lda z:$9D
    asl a
    tax
    lda f:data_DCE683,x
    tax
    jsr SetupObj_Allocate
    bcs @loc_C23437
    lda z:$A1
    lda z:$95
    sta a:$002B,x
    lda z:$97
    sta a:$0032,x
    lda z:$99
    sta a:bg1ScrollX,x
    lda z:$9B
    sta a:bg1ScrollY,x
    lda z:$9F
    sta a:mapHeaderFlags,x
    lda z:$9D
    sta a:bg2ScrollX,x
    phx
    jsr Setup_UnpackSetListToRam
    lda z:$9D
    asl a
    tax
    lda f:data_DCE6C1,x
    plx
    sta a:bg2ScrollY,x
    .i16
    ldx #$000F
    jsr Setup_CopyPaletteRow
@loc_C23437:
    rts

sub_C23438:
    asl a
    tax
    .a16
    lda #$C200
    sta z:$0D
    lda f:data_D0BC34,x
    sta z:$0C
    .i16
    ldy #$0000
    lda [$0C],y
    iny
    iny
    phy
    tay
    ldx #$34D8
    jsr SetupObj_Allocate
    ply
    lda [$0C],y
    sta a:$0070,x
    iny
    iny
    lda [$0C],y
    sta a:bg2ScrollX,x
    iny
    iny
    lda [$0C],y
    sta a:bg2ScrollY,x
    iny
    iny
    lda [$0C],y
    sta a:mapHeaderFlags,x
    iny
    iny
    lda [$0C],y
    sta a:leaderActor,x
    iny
    iny
    lda [$0C],y
    sta a:entityCount,x
    iny
    iny
    lda [$0C],y
    sta a:$00BE,x
    iny
    iny
    lda [$0C],y
    sta a:row1Vram,x
    iny
    iny
    lda [$0C],y
    sta a:column2Vram+1,x
    iny
    iny
    lda [$0C],y
    sta a:column1Vram,x
    iny
    iny
    lda [$0C],y
    sta a:$0062,x
    eor z:$C7
    inc a
    sta a:joypadHeld+3,x
    iny
    iny
    lda [$0C],y
    sta a:$004C,x
    iny
    iny
    rts

sub_C234B0:
    lda a:$0190,x
    bmi @loc_C234B7
    clc
    rts
@loc_C234B7:
    sec
    rts

sub_C234B9:
    lda a:tileAnimVram,x
    .a16
    cmp #$003C
    bcs @loc_C234D4
    lda a:$0175,x
    and #$00FF
    bne @loc_C234D6
    lda a:$0060,x
    and #$00FF
    cmp #$0040
    beq @loc_C234D6
@loc_C234D4:
    sec
    rts
@loc_C234D6:
    clc
    rts

sub_C234D8:
    lda a:$0094,x
    .a16
    cmp #$0004
    bcc @loc_C234FC
    lda a:$004C,x
    beq @loc_C234FC
    sta z:$0C
    lda #$00C2
    sta z:$0E
    lda a:$0094,x
    sec
    sbc #$0004
    asl a
    tay
    lda [$0C],y
    sta z:$0C
    jmp (setupCallVector)
@loc_C234FC:
    lda a:$0094,x
    asl a
    tax
    jmp (.loword(data_C23504),x)

data_C23504:
    .addr .loword(sub_C23512)
    .addr .loword(sub_C23551)
    .addr .loword(sub_C23561)
    .addr .loword(sub_C23594)
    .addr .loword(SetupObj_CheckDefeated)
    .addr .loword(SetupObj_DeathExplosions)
    .addr .loword(SetupObj_DeathFadeWithCall)

sub_C23512:
    ldx z:$87
    jsr sub_C23372
    stz a:cameraX2+1,x
    .a16
    lda #$00FF
    sta a:$007A,x
    lda a:column2Vram+1,x
    beq @loc_C23528
    jsr sub_C23385
@loc_C23528:
    jsr sub_C235BF
    ldx z:$87
    lda a:entityCount,x
    sta a:bg1ScrollX,x
    stz a:bg1ScrollY,x
    lda #$0002
    sta a:$0094,x
    stz a:scrollPreset,x
    stz a:$0014,x
    stz a:textBusy,x
    stz a:$004A,x
    lda #$0001
    sta a:pendingRowFlags,x
    jmp sub_C23561

sub_C23551:
    ldx z:$87
    jsr sub_C235CC
    ldx z:$87
    sta a:bg1ScrollX,x
    stz a:bg1ScrollY,x
    inc a:$0094,x

sub_C23561:
    ldx z:$87
    .a16
    lda #$C200
    sta z:$31
    lda a:bg1ScrollX,x
    sta z:$30
    ldy a:bg1ScrollY,x
    lda [$30],y
    and #$00FF
    cmp #$00FF
    beq @loc_C2358E
    iny
    sty z:$36
    jsr sub_C2377A
    lda z:$36
    sta a:bg1ScrollY,x
    stz a:tileAnimVram,x
    inc a:$0094,x
    jmp sub_C23594
@loc_C2358E:
    dec a:$0094,x
    jmp sub_C23551

sub_C23594:
    ldx z:$87
    lda a:textBusy,x
    beq @loc_C2359E
    jsr sub_C236B3
@loc_C2359E:
    ldx z:$87
    jsr sub_C2362D
    bcc @loc_C235B7
    ldx z:$87
    lda a:scrollPreset,x
    beq @loc_C235B4
    jsr sub_C235B9
    ldx z:$87
    stz a:scrollPreset,x
@loc_C235B4:
    dec a:$0094,x
@loc_C235B7:
    clc
    rts

sub_C235B9:
    lda z:$87
    sta a:setupPendingCaster
    rts

sub_C235BF:
    ldx z:$87
    lda a:bg2ScrollX,x
    beq @loc_C235CB
    sta z:$0C
    jmp (setupCallVector)
@loc_C235CB:
    rts

sub_C235CC:
    lda a:pendingRowFlags,x
    .a16
    cmp #$0002
    bne @loc_C235E3
    jsr sub_C234B0
    bcc @loc_C235E3
    lda #$0004
    sta a:$0094,x
    pla
    jmp SetupObj_CheckDefeated
@loc_C235E3:
    ldx z:$87
    lda a:pendingRowFlags,x
    bne @loc_C235F0
    jsr sub_C23372
    stz a:cameraX2+1,x
@loc_C235F0:
    lda a:cameraX2+1,x
    cmp a:$002D,x
    bcc @loc_C23602
    stz a:pendingRowFlags,x
    jsr sub_C23617
    bcc @loc_C2360B
    ldx z:$87
@loc_C23602:
    lda #$0001
    sta a:pendingRowFlags,x
    jmp @loc_C2360C
@loc_C2360B:
    rts
@loc_C2360C:
    lda a:bg2ScrollY,x
    beq @loc_C23616
    sta z:$0C
    jmp (setupCallVector)
@loc_C23616:
    rts

sub_C23617:
    lda a:mapHeaderFlags,x
    beq @loc_C23621
    sta z:$0C
    jmp (setupCallVector)
@loc_C23621:
    rts

sub_C23622:
    lda a:leaderActor,x
    beq @loc_C2362C
    sta z:$0C
    jmp (setupCallVector)
@loc_C2362C:
    rts

sub_C2362D:
    lda a:$004A,x
    beq @loc_C23638
    jsr sub_C236B3
    .byte $90, $01, $60
@loc_C23638:
    lda a:pendingRowFlags,x
    .a16
    cmp #$0002
    beq @loc_C2366F
    jsr SetupObj_TakeHitReaction
    bcc @loc_C2367C
    lda a:pendingRowFlags,x
    bne @loc_C2364F
    jsr sub_C234B0
    bcc @loc_C2367C
@loc_C2364F:
    lda #$0002
    sta a:pendingRowFlags,x
    stz a:$002D,x
    lda a:leaderActor,x
    beq @loc_C23664
    jsr sub_C236B3
    .byte $A6, $87, $80, $03
@loc_C23664:
    lda a:$00BE,x
    sta a:bg1ScrollX,x
    stz a:bg1ScrollY,x
    sec
    rts
@loc_C2366F:
    jsr sub_C234B0
    bcc @loc_C2367C
    lda #$0004
    sta a:$0094,x
    clc
    rts
@loc_C2367C:
    lda a:$0014,x
    beq @loc_C2368A
    lda a:tileAnimVram,x
    cmp a:$0014,x
    bcc @loc_C2368A
    rts
@loc_C2368A:
    lda a:$004A,x
    bne @loc_C236B1
    lda a:pendingRowFlags,x
    beq @loc_C236A5
    lda a:oamIndex,x
    bit #$0001
    bne @loc_C236A5
    lda a:cameraX2+1,x
    cmp a:$002D,x
    bcc @loc_C236A5
    rts
@loc_C236A5:
    lda a:$0014,x
    bne @loc_C236B1
    lda a:$009E,x
    bne @loc_C236B1
    sec
    rts
@loc_C236B1:
    clc
    rts

sub_C236B3:
    sta z:$30
    jmp (setupScriptPtr)

sub_C236B8:
    jsr sub_C2051C
    rts

sub_C236BC:
    lda a:$002B,x
    clc
    adc a:$003C,x
    sta a:$002B,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C236D0
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C236DD
@loc_C236D0:
    lda a:$002B,x
    sec
    sbc a:$003C,x
    sta a:$002B,x
    jsr SetupObj_NudgeVertical
@loc_C236DD:
    lda a:$0032,x
    clc
    adc a:bg3ScrollY,x
    sta a:$0032,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C236F1
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C236FE
@loc_C236F1:
    lda a:$0032,x
    sec
    sbc a:bg3ScrollY,x
    sta a:$0032,x
    jsr SetupObj_NudgeHorizontal
@loc_C236FE:
    rts

sub_C236FF:
    lda a:bgModeShadow,x
    clc
    adc a:eventOtherActor,x
    sta a:bgModeShadow,x
    lda a:$002B,x
    adc a:$003C,x
    sta a:$002B,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C2371C
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C23732
@loc_C2371C:
    lda a:bgModeShadow,x
    sec
    sbc a:eventOtherActor,x
    sta a:bgModeShadow,x
    lda a:$002B,x
    sbc a:$003C,x
    sta a:$002B,x
    jsr SetupObj_NudgeVertical
@loc_C23732:
    lda a:displaySettingByte,x
    clc
    adc a:bg3ScrollX,x
    sta a:displaySettingByte,x
    lda a:$0032,x
    adc a:bg3ScrollY,x
    sta a:$0032,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C2374F
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C23765
@loc_C2374F:
    lda a:displaySettingByte,x
    sec
    sbc a:bg3ScrollX,x
    sta a:displaySettingByte,x
    lda a:$0032,x
    sbc a:bg3ScrollY,x
    sta a:$0032,x
    jsr SetupObj_NudgeHorizontal
@loc_C23765:
    rts

sub_C23766:
    lda a:$0066,x
    beq @loc_C2376D
    bpl @loc_C23778
@loc_C2376D:
    stz a:$0064,x
    stz a:$0066,x
    stz a:tileAnimFlags,x
    sec
    rts
@loc_C23778:
    clc
    rts

sub_C2377A:
    cmp a:$007A,x
    beq @loc_C237C6
    sta a:$007A,x
    asl a
    tay
    .a16
    lda #$C200
    sta z:$31
    lda a:row1Vram,x
    sta z:$30
    lda [$30],y
    sta z:$30
    stz a:tileAnimFlags,x
    stz a:eventOtherActor,x
    stz a:$003C,x
    stz a:bg3ScrollX,x
    stz a:bg3ScrollY,x
    stz a:layer2PixelWidth,x
    stz a:layer2PixelHeight,x
    stz a:$0014,x
    stz a:textBusy,x
    stz a:$004A,x
    stz a:oamIndex,x
    .i16
    ldy #$0000
@loc_C237B6:
    lda [$30],y
    and #$00FF
    cmp #$00FF
    beq @loc_C237C6
    iny
    jsr sub_C237C7
    bra @loc_C237B6
@loc_C237C6:
    rts

sub_C237C7:
    asl a
    tax
    jmp (.loword(data_C237CC),x)

data_C237CC:
    .addr .loword(sub_C237F8)
    .addr .loword(sub_C23802)
    .addr .loword(sub_C2382F)
    .addr .loword(sub_C23839)
    .addr .loword(sub_C23843)
    .addr .loword(sub_C2384D)
    .addr .loword(sub_C23857)
    .addr .loword(sub_C23866)
    .addr .loword(sub_C23875)
    .addr .loword(sub_C23881)
    .addr .loword(sub_C2388D)
    .addr .loword(sub_C23899)
    .addr .loword(sub_C238A5)
    .addr .loword(sub_C238AF)
    .addr .loword(sub_C238B9)
    .addr .loword(sub_C238CB)
    .addr .loword(sub_C2390F)
    .addr .loword(sub_C23922)
    .addr .loword(sub_C23934)
    .addr .loword(sub_C23940)
    .addr .loword(sub_C2394F)
    .addr .loword(sub_C2395C)
