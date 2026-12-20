; engine/engine_c1c8a9.s
; C1:C8A9-C1:D42A  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export sub_C1C8A9, sub_C1C9F1, sub_C1CA04, sub_C1CA4F, sub_C1CA58, sub_C1CA6C, sub_C1CB12
.export sub_C1CB38, sub_C1CB88, sub_C1CBCB, sub_C1CBCF, sub_C1CCF5, sub_C1CD17, sub_C1CD4E
.export sub_C1D28F

sub_C1C8A9:
    lda a:$0001,y
    and a:$0002,y
    .a8
    eor #$FF
    sta f:$7E2011,x
    and a:$0000,y
    sta f:$7E2000,x
    lda a:$0001,y
    eor #$FF
    sta f:$7E2001,x
    lda a:$0001,y
    eor a:$0002,y
    sta f:$7E2010,x
    lda a:$0004,y
    and a:$0005,y
    eor #$FF
    sta f:$7E2013,x
    and a:$0003,y
    sta f:$7E2002,x
    lda a:$0004,y
    eor #$FF
    sta f:$7E2003,x
    lda a:$0004,y
    eor a:$0005,y
    sta f:$7E2012,x
    lda a:$0007,y
    and a:$0008,y
    eor #$FF
    sta f:$7E2015,x
    and a:$0006,y
    sta f:$7E2004,x
    lda a:$0007,y
    eor #$FF
    sta f:$7E2005,x
    lda a:$0007,y
    eor a:$0008,y
    sta f:$7E2014,x
    lda a:$000A,y
    and a:$000B,y
    eor #$FF
    sta f:$7E2017,x
    and a:$0009,y
    sta f:$7E2006,x
    lda a:$000A,y
    eor #$FF
    sta f:$7E2007,x
    lda a:$000A,y
    eor a:$000B,y
    sta f:$7E2016,x
    lda a:$000D,y
    and a:$000E,y
    eor #$FF
    sta f:$7E2019,x
    and a:$000C,y
    sta f:$7E2008,x
    lda a:$000D,y
    eor #$FF
    sta f:$7E2009,x
    lda a:$000D,y
    eor a:$000E,y
    sta f:$7E2018,x
    lda a:$0010,y
    and a:$0011,y
    eor #$FF
    sta f:$7E201B,x
    and a:$000F,y
    sta f:$7E200A,x
    lda a:$0010,y
    eor #$FF
    sta f:$7E200B,x
    lda a:$0010,y
    eor a:$0011,y
    sta f:$7E201A,x
    lda a:$0013,y
    and a:$0014,y
    eor #$FF
    sta f:$7E201D,x
    and a:$0012,y
    sta f:$7E200C,x
    lda a:$0013,y
    eor #$FF
    sta f:$7E200D,x
    lda a:$0013,y
    eor a:$0014,y
    sta f:$7E201C,x
    lda a:$0016,y
    and a:$0017,y
    eor #$FF
    sta f:$7E201F,x
    and a:$0015,y
    sta f:$7E200E,x
    lda a:$0016,y
    eor #$FF
    sta f:$7E200F,x
    lda a:$0016,y
    eor a:$0017,y
    sta f:$7E201E,x
    rep #$20
    .a16
    txa
    clc
    adc #$0020
    tax
    tya
    clc
    adc #$0018
    tay
    sep #$20
    .a8
    dec z:$08
    beq @loc_C1C9F0
    brl sub_C1C8A9
@loc_C1C9F0:
    rts

sub_C1C9F1:
    lda a:$E100,x
    .a8
    bit #$08
    bne @loc_C1C9F9
    rtl
@loc_C1C9F9:
    lda #$8D
    sta z:$0C
    lda #$08
    sta a:$E100,x
    bra loc_C1CA49

sub_C1CA04:
    bcc @loc_C1CA18
    .i16
    cpx #$0600
    bcs @loc_C1CA17
    lda a:$E100,x
    .a8
    bit #$08
    beq @loc_C1CA15
    jsr Actor_RestorePalette
@loc_C1CA15:
    sep #$20
@loc_C1CA17:
    rtl
@loc_C1CA18:
    lda #$57
    cpx #$0000
    beq @loc_C1CA28
    lda #$5A
    cpx #$0200
    beq @loc_C1CA28
    lda #$5D
@loc_C1CA28:
    sta z:$0C
    lda #$CD
    pha
    and #$03
    inc a
    clc
    adc z:$0C
    sta a:$E102,x
    lda z:$0C
    sta a:$E101,x
    inc a
    sta a:$E103,x
    pla
    and #$04
    lsr a
    lsr a
    ora #$88
    sta a:$E100,x

loc_C1CA49:
    jsr Actor_LoadPaletteById
    sep #$20
    .a8
    rtl

sub_C1CA4F:
    phy
    phx
    tyx
    jsr sub_C1CAAC
    plx
    ply
    rts

sub_C1CA58:
    sep #$20
    .a8
    bit z:$5C
    bpl @loc_C1CA63
    .i16
    cpx #$0600
    bcs @loc_C1CA6B
@loc_C1CA63:
    lda a:$E01C,x
    bpl @loc_C1CA6B
    jsr sub_C1CACD
@loc_C1CA6B:
    rts

sub_C1CA6C:
    sep #$20
    .a8
    bit z:$5C
    bpl @loc_C1CA7E
    .i16
    cpx #$0600
    bcc @loc_C1CA7E
    stz a:$E104,x
    stz a:$E100,x
    rts
@loc_C1CA7E:
    lda a:$E01C,x
    bpl @loc_C1CA86
    jsr sub_C1CACD
@loc_C1CA86:
    lda a:$E01A,x
    ora a:$E01B,x
    beq @loc_C1CA91
    jsr sub_C1CACD
@loc_C1CA91:
    jsr sub_C1CAAC
    stz a:$E008,x
    stz a:$E041,x
    stz a:$E006,x
    stz a:$E007,x
    stz a:$E013,x
    stz a:$E067,x
    lda #$FF
    sta a:$E030,x
    rts

sub_C1CAAC:
    bit z:$5C
    bpl @loc_C1CAB5
    .i16
    cpx #$0600
    bcs @loc_C1CABF
@loc_C1CAB5:
    lda a:$E100,x
    bpl @loc_C1CABF
    jsr Actor_RestorePalette
    sep #$20
    .a8
@loc_C1CABF:
    lda a:$E104,x
    bpl @loc_C1CACC
    lda a:$E069,x
    jsr sub_C1859B
    sep #$20
@loc_C1CACC:
    rts

sub_C1CACD:
    stz a:$E01A,x
    stz a:$E01B,x
    stz a:$E19B,x
    .a8
    lda #$64
    sec
    sbc a:$E189,x
    lsr a
    clc
    adc #$32
    sta a:$E1ED,x
    stz a:$E063,x
    rts

sub_C1CAE7:
    phb
    phy
    phx
    jsl sub_C0E328
    sep #$20
    .a8
    lda #$01
    sta z:$EC
@loc_C1CAF4:
    bit z:$EC
    bne @loc_C1CAF4
    rep #$20
    .a16
    plx
    ply
    phx
    jsl Fx_RunSpellEffectFar
    plx
    jsl sub_C0E351
    plb
    sep #$20
    .a8
    lda #$02
    sta z:$EC
@loc_C1CB0D:
    bit z:$EC
    bne @loc_C1CB0D
    rts

sub_C1CB12:
    php
    phd
    phb
    rep #$20
    .a16
    pha
    lda #$0000
    tcd
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    pla
    sta z:$0C
    pla
    cmp #$B0
    bcs @loc_C1CB30
    jsl AnimScript_ExecCmd1Byte
    bra @loc_C1CB34
@loc_C1CB30:
    jsl AnimScript_ExecCmd2Byte
@loc_C1CB34:
    plb
    pld
    plp
    rtl

sub_C1CB38:
    rep #$20
    .a16
    stx z:$10
    sty z:$12
    phb
    jsr sub_C1CB82
    sep #$20
    .a8
    lda #$01
    sta z:$EC
@loc_C1CB48:
    bit z:$EC
    bne @loc_C1CB48
    lda z:$2A
    pha
    jsl sub_C2C7DD
    stz z:$2A
    rep #$10
    .i16
    ldx z:$10
    ldy z:$12
    lda #$00
    xba
    lda z:$99
    jsl sub_C00015
    sep #$20
    stz z:$EC
    pla
    sta z:$2A
    jsl sub_C2C7DD
    jsl sub_C2AB30
    jsr Menu_ApplyResult
    plb
    sep #$20
    lda #$06
    sta z:$EC
@loc_C1CB7D:
    bit z:$EC
    bne @loc_C1CB7D
    rtl

sub_C1CB82:
    sep #$20
    .a8
    lda #$7E
    pha
    plb

sub_C1CB88:
    jsl sub_C2AB42
    rep #$30
    .a16
    .i16
    ldy #$0100
    lda z:$98
    asl a
    asl a
    asl a
    asl a
    sta z:$00
@loc_C1CB99:
    lda a:oamBuffer+2,y
    and #$0E00
    bit z:$00
    bpl @loc_C1CBB3
    cmp #$0800
    bcs @loc_C1CBC1
    lda a:oamBuffer+2,y
    and #$F1FF
    ora #$0800
    bra @loc_C1CBBE
@loc_C1CBB3:
    cmp #$0800
    bcc @loc_C1CBC1
    lda a:oamBuffer+2,y
    and #$F1FF
@loc_C1CBBE:
    sta a:oamBuffer+2,y
@loc_C1CBC1:
    iny
    iny
    iny
    iny
    cpy #$0200
    bcc @loc_C1CB99
    rts

sub_C1CBCB:
    jsr sub_C1CBEA
    rtl

sub_C1CBCF:
    jsr sub_C1CBEA
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    ldx #$00FE
@loc_C1CBDE:
    lda a:$CD00,x
    sta a:$CE00,x
    dex
    dex
    bpl @loc_C1CBDE
    plb
    rtl

sub_C1CBEA:
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$7E
    pha
    plb
    ldx z:$D4
    rep #$20
    .a16
    lda a:$E020,x
    sec
    sbc #$0080
    sta z:$00
    sta z:$04
    lda a:$E022,x
    sec
    sbc #$0070
    sta z:$02
    sta z:$06
    lda a:$0A80
    and #$000F
    bne @loc_C1CC17
    stz z:$00
@loc_C1CC17:
    lda a:$0A90
    and #$000F
    bne @loc_C1CC21
    stz z:$02
@loc_C1CC21:
    lda a:$0AA0
    and #$000F
    bne @loc_C1CC2B
    stz z:$04
@loc_C1CC2B:
    lda a:$0AB0
    and #$000F
    bne @loc_C1CC35
    stz z:$06
@loc_C1CC35:
    lda z:$A8
    clc
    adc z:$00
    bpl @loc_C1CC3F
    clc
    adc z:$C0
@loc_C1CC3F:
    cmp z:$C0
    bcc @loc_C1CC45
    sbc z:$C0
@loc_C1CC45:
    sta a:$CD00
    lda z:$AA
    clc
    adc z:$02
    bpl @loc_C1CC52
    clc
    adc z:$C2
@loc_C1CC52:
    cmp z:$C2
    bcc @loc_C1CC58
    sbc z:$C2
@loc_C1CC58:
    sta a:$CD02
    lda z:$AC
    clc
    adc z:$04
    bpl @loc_C1CC65
    clc
    adc z:$C4
@loc_C1CC65:
    cmp z:$C4
    bcc @loc_C1CC6B
    sbc z:$C4
@loc_C1CC6B:
    sta a:$CD04
    lda z:$AE
    clc
    adc z:$06
    bpl @loc_C1CC78
    clc
    adc z:$C6
@loc_C1CC78:
    cmp z:$C6
    bcc @loc_C1CC7E
    sbc z:$C6
@loc_C1CC7E:
    sta a:$CD06
    lda z:$DC
    sta a:$CD08
    sep #$20
    .a8
    lda a:$E00B,x
    sta a:$CD0A
    ldx #$0000
    txy
@loc_C1CC92:
    sep #$20
    lda a:$C800,x
    bpl @loc_C1CC9C
    jsr sub_C1CCBA
@loc_C1CC9C:
    lda a:$C80C,x
    sta a:$CD72,y
    rep #$20
    .a16
    lda a:$C80A,x
    sta a:$CD70,y
    txa
    clc
    adc #$0010
    tax
    iny
    iny
    iny
    cpy #$0090
    bcc @loc_C1CC92
    plb
    rts

sub_C1CCBA:
    phy
    ldy a:$C802,x
    rep #$20
    .a16
    lda a:$E002,y
    lsr a
    lsr a
    lsr a
    lsr a
    and #$007F
    sta z:$00
    lda a:$E004,y
    lsr a
    lsr a
    lsr a
    lsr a
    xba
    and #$7F00
    ora z:$00
    sta a:$C80A,x
    sep #$20
    .a8
    lda a:$E00B,y
    and #$80
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$00
    lda a:$C80C,x
    and #$F7
    ora z:$00
    sta a:$C80C,x
    ply
    rts

sub_C1CCF5:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    ldx #$00FE
@loc_C1CD01:
    lda a:$CE00,x
    sta a:$CD00,x
    dex
    dex
    bpl @loc_C1CD01
    lda a:$CD08
    sta z:$DC
    lda #$0000
    sta z:$DF
    plb
    rtl

sub_C1CD17:
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda a:$CD00
    sta z:$A8
    and #$FFF0
    sta z:$88
    lda a:$CD02
    sta z:$AA
    and #$FFF0
    sta z:$8A
    lda a:$CD04
    sta z:$AC
    and #$FFF0
    sta z:$8C
    lda a:$CD06
    sta z:$AE
    and #$FFF0
    sta z:$8E
    sep #$20
    .a8
    plb
    rtl

sub_C1CD4E:
    rep #$20
    .a16
    lda z:$C0
    lsr a
    sta z:$18
    lda z:$C2
    lsr a
    sta z:$1A
    stz z:$0E
    rep #$10
    .i16
    sep #$20
    .a8
    bit z:$FF
    bmi @loc_C1CD72
    bvs @loc_C1CD72
    bit z:$F1
    bmi @loc_C1CD72
    bit z:$5C
    bpl @loc_C1CD73
    jsl sub_C20015
@loc_C1CD72:
    rtl
@loc_C1CD73:
    lda a:$CF01
    lsr a
    bcs @loc_C1CD72
    lda #$11
    sta z:$51
    ldx #$0000
    jsr sub_C1CDCD
    ldx #$0200
    jsr sub_C1CDCD
    ldx #$0400
    jsr sub_C1CDCD
    sep #$20
    lda z:$D0
    bne @loc_C1CDCC
    ldy z:$0E
    beq @loc_C1CDCC
    cpy #$8000
    ldx z:$1C
    ldy z:$1E
    stx z:$D4
    sty z:$3A
    bcs @loc_C1CDC1
    lda a:$E010,x
    cmp #$02
    bcc @loc_C1CDB1
    eor #$80
    bra @loc_C1CDB3
@loc_C1CDB1:
    eor #$01
@loc_C1CDB3:
    sta a:$E010,y
    rep #$20
    .a16
    lda #$0000
    sta a:$E006,y
    sta a:$E008,y
@loc_C1CDC1:
    rep #$20
    lda z:$0E
    and #$0FFF
    jsl Event_TriggerFar
@loc_C1CDCC:
    rtl

sub_C1CDCD:
    sep #$20
    .a8
    lda a:$E000,x
    bne @loc_C1CDD5
@loc_C1CDD4:
    rts
@loc_C1CDD5:
    bmi @loc_C1CDD4
    lda a:$E00E,x
    ora a:$E191,x
    bmi @loc_C1CDD4
    bit z:$ED
    bmi @loc_C1CE14
    lda a:$E02C,x
    bne @loc_C1CDE9
    rts
@loc_C1CDE9:
    .i16
    ldy #$0600
@loc_C1CDEC:
    sep #$20
    lda a:$E000,y
    beq @loc_C1CE06
    bmi @loc_C1CE06
    lda a:$E00B,x
    eor a:$E00B,y
    bmi @loc_C1CE06
    and #$03
    cmp #$03
    beq @loc_C1CE06
    jsr sub_C1CE59
@loc_C1CE06:
    rep #$20
    .a16
    tya
    clc
    adc #$0200
    tay
    cmp #$1800
    bcc @loc_C1CDEC
    rts
@loc_C1CE14:
    lda z:$82
    bne @loc_C1CE20
    lda a:$E0C2,x
    beq @loc_C1CE20
    jsr sub_C1D293
@loc_C1CE20:
    sep #$20
    .a8
    lda #$11
    sta z:$50
    ldy #$0600
@loc_C1CE29:
    sep #$20
    lda a:$E000,y
    beq @loc_C1CE43
    bmi @loc_C1CE43
    lda a:$E00B,x
    eor a:$E00B,y
    bmi @loc_C1CE43
    and #$03
    cmp #$03
    beq @loc_C1CE43
    jsr sub_C1CE62
@loc_C1CE43:
    sep #$20
    asl z:$50
    rep #$20
    .a16
    tya
    clc
    adc #$0200
    tay
    cmp #$0C00
    bcc @loc_C1CE29
    sep #$20
    .a8
    asl z:$51
    rts

sub_C1CE59:
    rep #$20
    .a16
    lda #$000A
    sta z:$04
    bra loc_C1CE72

sub_C1CE62:
    sep #$20
    .a8
    lda a:$E089,y
    and #$03
    asl a
    asl a
    clc
    adc #$0A
    sta z:$04
    stz z:$05

loc_C1CE72:
    rep #$20
    .a16
    stz z:$06
    lda a:$E002,x
    sec
    sbc a:$E002,y
    bpl @loc_C1CE85
    eor #$FFFF
    inc a
    inc z:$06
@loc_C1CE85:
    cmp z:$18
    bcc @loc_C1CE91
    eor #$FFFF
    sec
    adc z:$C0
    inc z:$06
@loc_C1CE91:
    sta z:$0A
    cmp z:$04
    bcs @loc_C1CE9C
    lda #$0000
    bra @loc_C1CEA6
@loc_C1CE9C:
    sbc z:$04
    cmp #$0080
    bcc @loc_C1CEA6
    lda #$0080
@loc_C1CEA6:
    sta z:$08
    lda a:$E004,x
    sec
    sbc a:$E004,y
    bpl @loc_C1CEB7
    eor #$FFFF
    inc a
    inc z:$07
@loc_C1CEB7:
    cmp z:$1A
    bcc @loc_C1CEC3
    eor #$FFFF
    sec
    adc z:$C2
    inc z:$07
@loc_C1CEC3:
    sta z:$0B
    cmp #$0008
    bcs @loc_C1CECF
    lda #$0000
    bra @loc_C1CEDA
@loc_C1CECF:
    sbc #$0008
    cmp #$0080
    bcc @loc_C1CEDA
    lda #$0080
@loc_C1CEDA:
    sep #$20
    .a8
    sta z:$09
    lsr z:$07
    ror z:$07
    lda z:$06
    lsr a
    ror a
    sta z:$06
    lsr a
    ora z:$07
    and #$C0
    .i16
    cpx #$0000
    bne @loc_C1CEFE
    sta a:$E052,y
    rep #$20
    .a16
    lda z:$08
    sta a:$E050,y
    bra @loc_C1CF19
@loc_C1CEFE:
    cpx #$0200
    bne @loc_C1CF0F
    sta a:$E055,y
    rep #$20
    lda z:$08
    sta a:$E053,y
    bra @loc_C1CF19
@loc_C1CF0F:
    sta a:$E058,y
    rep #$20
    lda z:$08
    sta a:$E056,y
@loc_C1CF19:
    sep #$20
    .a8
    lda z:$08
    ora z:$09
    bpl @loc_C1CF38
@loc_C1CF21:
    phx
    pla
    pla
    bne @loc_C1CF28
    lda #$01
@loc_C1CF28:
    sta z:$00
    asl a
    asl a
    asl a
    ora z:$00
    eor #$FF
    and a:$E04E,y
    sta a:$E04E,y
    rts
@loc_C1CF38:
    bit z:$ED
    bpl @loc_C1CF3F
    jsr sub_C1D14A
@loc_C1CF3F:
    sep #$20
    lda z:$08
    cmp #$18
    bcs @loc_C1CF21
    lda z:$09
    cmp #$18
    bcs @loc_C1CF21
    lda a:$E03F,y
    sta z:$02
    and #$70
    cmp #$10
    bne @loc_C1CF65
    lda a:$E02C,x
    beq @loc_C1CF65
    clc
    jsr sub_C1D12C
    .byte $D0, $02, $80, $6D
@loc_C1CF65:
    lda z:$08
    cmp #$08
    bcs @loc_C1CF71
    lda z:$09
    cmp #$08
    bcc @loc_C1CF84
@loc_C1CF71:
    phx
    pla
    pla
    bne @loc_C1CF78
    lda #$01
@loc_C1CF78:
    asl a
    asl a
    asl a
    eor #$FF
    and a:$E04E,y
    sta a:$E04E,y
    rts
@loc_C1CF84:
    lda a:$E010,x
    cmp #$02
    bcs @loc_C1CF93
    lda z:$08
    bne @loc_C1CFE4
    lda z:$09
    bra @loc_C1CF99
@loc_C1CF93:
    lda z:$09
    bne @loc_C1CFE4
    lda z:$08
@loc_C1CF99:
    cmp #$03
    bcs @loc_C1CFE4
    lda z:$02
    and #$70
    cmp #$20
    beq @loc_C1CFC7
    cmp #$30
    bne @loc_C1CFE5
    lda a:$E010,x
    cmp #$02
    bcc @loc_C1CFB4
    eor #$80
    bra @loc_C1CFB6
@loc_C1CFB4:
    eor #$01
@loc_C1CFB6:
    cmp a:$E010,y
    bne @loc_C1D017
    lda a:$E02C,x
    beq @loc_C1CFE5
    jsr sub_C1D107
    .byte $D0, $20, $F0, $0B
@loc_C1CFC7:
    lda a:$E02C,x
    beq @loc_C1CFE5
    sec
    jsr sub_C1D12C
    .incbin "rom/C1CFD0.bin"
@loc_C1CFE4:
    rts
@loc_C1CFE5:
    sep #$20
    lda a:$E074,y
    bpl @loc_C1CFE4
    lda a:$E045,x
    cmp #$18
    bcs @loc_C1CFE4
    lda a:$E045,y
    cmp #$18
    bcs @loc_C1CFE4
    bit z:$02
    bpl @loc_C1D00B
    cpy z:$3A
    beq @loc_C1D007
    lda a:$E060,y
    bpl @loc_C1D00B
@loc_C1D007:
    lda #$80
    trb z:$02
@loc_C1D00B:
    lda z:$08
    ora z:$09
    beq @loc_C1D017
    lda z:$02
    bpl @loc_C1CFE4
    bmi @loc_C1D090
@loc_C1D017:
    lda a:$E006,x
    beq @loc_C1D042
    eor z:$06
    bpl @loc_C1D042
    lda z:$02
    and #$80
    ora #$01
    ora a:$E029,x
    sta a:$E029,x
    bit z:$02
    bpl @loc_C1D042
    lda a:$E006,x
    and #$80
    ora #$01
    sta a:$E03A,y
    lda #$04
    ora a:$E029,y
    sta a:$E029,y
@loc_C1D042:
    lda a:$E007,x
    beq @loc_C1D06D
    eor z:$07
    bpl @loc_C1D06D
    lda z:$02
    and #$80
    ora #$02
    ora a:$E029,x
    sta a:$E029,x
    bit z:$02
    bpl @loc_C1D06D
    lda a:$E007,x
    and #$80
    ora #$01
    sta a:$E03B,y
    lda #$08
    ora a:$E029,y
    sta a:$E029,y
@loc_C1D06D:
    lda a:$E006,y
    beq @loc_C1D07E
    eor z:$06
    bmi @loc_C1D07E
    lda #$01
    ora a:$E029,y
    sta a:$E029,y
@loc_C1D07E:
    lda a:$E007,y
    beq @loc_C1D08F
    eor z:$07
    bmi @loc_C1D08F
    lda #$02
    ora a:$E029,y
    sta a:$E029,y
@loc_C1D08F:
    rts
@loc_C1D090:
    lda a:$E006,x
    beq @loc_C1D0B7
    eor z:$06
    bpl @loc_C1D0B7
    eor z:$06
    and #$80
    ora #$01
    sta a:$E03A,y
    sta a:$E03A,x
    lda #$84
    ora a:$E029,x
    sta a:$E029,x
    lda #$04
    ora a:$E029,y
    sta a:$E029,y
    bra @loc_C1D0C8
@loc_C1D0B7:
    lda a:$E006,y
    beq @loc_C1D0C8
    eor z:$06
    bmi @loc_C1D0C8
    lda #$01
    ora a:$E029,y
    sta a:$E029,y
@loc_C1D0C8:
    lda a:$E007,x
    beq @loc_C1D0EF
    eor z:$07
    bpl @loc_C1D0EF
    eor z:$07
    and #$80
    ora #$01
    sta a:$E03B,y
    sta a:$E03B,x
    lda #$88
    ora a:$E029,x
    sta a:$E029,x
    lda #$08
    ora a:$E029,y
    sta a:$E029,y
    bra @loc_C1D100
@loc_C1D0EF:
    lda a:$E007,y
    beq @loc_C1D100
    eor z:$07
    bmi @loc_C1D100
    lda #$02
    ora a:$E029,y
    sta a:$E029,y
@loc_C1D100:
    rep #$20
    .a16
    txa
    sta a:$E05B,y
    rts

sub_C1D107:
    lda a:$E010,x
    bne @loc_C1D112
    bit z:$07
    bmi @loc_C1D128
    bpl @loc_C1D12B
@loc_C1D112:
    .a8
    cmp #$02
    bcs @loc_C1D11C
    bit z:$07
    bpl @loc_C1D128
    bmi @loc_C1D12B
@loc_C1D11C:
    bne @loc_C1D124
    bit z:$06
    bpl @loc_C1D128
    bmi @loc_C1D12B
@loc_C1D124:
    bit z:$06
    bpl @loc_C1D12B
@loc_C1D128:
    lda #$01
    rts
@loc_C1D12B:
    sec

sub_C1D12C:
    phx
    pla
    pla
    bne @loc_C1D133
    .a8
    lda #$01
@loc_C1D133:
    bcc @loc_C1D138
    asl a
    asl a
    asl a
@loc_C1D138:
    sta z:$00
    and a:$E04E,y
    bne @loc_C1D149
    lda z:$00
    ora a:$E04E,y
    sta a:$E04E,y
    lda #$00
@loc_C1D149:
    rts

sub_C1D14A:
    rep #$20
    .a16
    lda a:$E0C2,x
    bne @loc_C1D154
    brl @loc_C1D1F8
@loc_C1D154:
    sta z:$16
    lda a:$E0C0,x
    sta z:$14
    sep #$20
    .a8
    lda z:$50
    and #$F0
    and a:$E05A,x
    bne @loc_C1D18A
    rep #$20
    .a16
    lda a:$E0C2,y
    beq @loc_C1D18A
    sta z:$12
    lda a:$E0C0,y
    sta z:$10
    jsr Collision_TestBoxOverlap
    bcs @loc_C1D18A
    sep #$20
    .a8
    lda #$80
    jsr sub_C1D285
    lda z:$50
    and #$F0
    ora a:$E05A,x
    sta a:$E05A,x
@loc_C1D18A:
    sep #$20
    lda z:$50
    and #$0F
    and a:$E05A,x
    bne @loc_C1D1C9
    rep #$20
    .a16
    lda a:$E0CA,y
    beq @loc_C1D1C9
    sta z:$12
    lda a:$E0C8,y
    sta z:$10
    jsr Collision_TestBoxOverlap
    bcs @loc_C1D1C9
    sep #$20
    .a8
    lda #$01
    .i16
    cpx #$0000
    beq @loc_C1D1B9
    inc a
    cpx #$0200
    beq @loc_C1D1B9
    lda #$04
@loc_C1D1B9:
    ora a:$E059,y
    sta a:$E059,y
    lda z:$50
    and #$0F
    ora a:$E05A,x
    sta a:$E05A,x
@loc_C1D1C9:
    sep #$20
    lda z:$50
    and #$F0
    and a:$E05A,x
    bne @loc_C1D1F8
    rep #$20
    .a16
    lda a:$E0CE,y
    beq @loc_C1D1F8
    sta z:$12
    lda a:$E0CC,y
    sta z:$10
    jsr Collision_TestBoxOverlap
    bcs @loc_C1D1F8
    sep #$20
    .a8
    lda #$81
    jsr sub_C1D285
    lda z:$50
    and #$F0
    ora a:$E05A,x
    sta a:$E05A,x
@loc_C1D1F8:
    rep #$20
    .a16
    lda z:$06
    eor #$8080
    sta z:$06
    lda a:$E0C2,y
    beq @loc_C1D27B
    sta z:$16
    lda a:$E0C0,y
    sta z:$14
    sep #$20
    .a8
    lda z:$51
    and #$0F
    and a:$E05A,y
    bne @loc_C1D24C
    rep #$20
    .a16
    lda a:$E0CA,x
    beq @loc_C1D24C
    sta z:$12
    lda a:$E0C8,x
    sta z:$10
    jsr Collision_TestBoxOverlap
    bcs @loc_C1D24C
    sep #$20
    .a8
    lda #$01
    cpy #$0600
    beq @loc_C1D23C
    inc a
    cpy #$0800
    beq @loc_C1D23C
    lda #$04
@loc_C1D23C:
    ora a:$E059,x
    sta a:$E059,x
    lda z:$51
    and #$0F
    ora a:$E05A,y
    sta a:$E05A,y
@loc_C1D24C:
    sep #$20
    lda z:$51
    and #$F0
    and a:$E05A,y
    bne @loc_C1D27B
    rep #$20
    .a16
    lda a:$E0CE,x
    beq @loc_C1D27B
    sta z:$12
    lda a:$E0CC,x
    sta z:$10
    jsr Collision_TestBoxOverlap
    bcs @loc_C1D27B
    sep #$20
    .a8
    lda #$81
    jsr sub_C1D285
    lda z:$51
    and #$F0
    ora a:$E05A,y
    sta a:$E05A,y
@loc_C1D27B:
    rep #$20
    .a16
    lda z:$06
    eor #$8080
    sta z:$06
    rts

sub_C1D285:
    bit z:$95
    bmi @loc_C1D28E
    sta z:$95
    brl Actor_ScreenXToPan
@loc_C1D28E:
    rts

sub_C1D28F:
    jsr sub_C1D285
    rtl

sub_C1D293:
    rep #$30
    .a16
    .i16
    lda a:$E0C0,x
    sta z:$04
    lda #$1010
    sta z:$06
    lda z:$56
    and #$000F
    beq @loc_C1D2B9
    dec a
    beq @loc_C1D2C8
    dec a
    beq @loc_C1D2D4
    dec a
    beq @loc_C1D2B8
    lda z:$06
    sep #$20
    .a8
    lsr a
    xba
    lsr a
    bra @loc_C1D2DE
@loc_C1D2B8:
    rts
@loc_C1D2B9:
    lda z:$06
    sep #$20
    lsr a
    eor #$FF
    inc a
    xba
    lsr a
    eor #$FF
    inc a
    bra @loc_C1D2DE
@loc_C1D2C8:
    lda z:$06
    sep #$20
    lsr a
    xba
    lsr a
    eor #$FF
    inc a
    bra @loc_C1D2DE
@loc_C1D2D4:
    lda z:$06
    sep #$20
    lsr a
    eor #$FF
    inc a
    xba
    lsr a
@loc_C1D2DE:
    clc
    adc z:$05
    sta z:$05
    xba
    clc
    adc z:$04
    sta z:$04
    lda #$7F
    sta z:$02
    sta z:$08
    lda #$01
    sta z:$82
    lda a:$E00B,x
    ldy #$B800
    sty z:$06
    ldy #$0000
    asl a
    bcc @loc_C1D30D
    lda #$80
    sta z:$82
    ldy #$BC00
    sty z:$06
    ldy #$4000
@loc_C1D30D:
    sty z:$00
    lda z:$04
    bmi @loc_C1D324
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:$E002,x
    cmp z:$C0
    bcc @loc_C1D332
    sbc z:$C0
    bra @loc_C1D332
@loc_C1D324:
    rep #$20
    ora #$FF00
    clc
    adc a:$E002,x
    bpl @loc_C1D332
    clc
    adc z:$C0
@loc_C1D332:
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$0A
    sep #$20
    .a8
    lda z:$05
    bmi @loc_C1D34F
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:$E004,x
    cmp z:$C2
    bcc @loc_C1D35D
    sbc z:$C2
    bra @loc_C1D35D
@loc_C1D34F:
    rep #$20
    ora #$FF00
    clc
    adc a:$E004,x
    bpl @loc_C1D35D
    clc
    adc z:$C2
@loc_C1D35D:
    sta z:$04
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:$0A
    clc
    adc z:$00
    sta z:$00
    lda [$00]
    and #$00FF
    asl a
    asl a
    tay
    iny
    iny
    lda [$06],y
    sep #$20
    .a8
    sta z:$0A
    and #$F0
    cmp #$C0
    beq @loc_C1D3AB
    cmp #$F0
    beq @loc_C1D389
@loc_C1D386:
    brl @loc_C1D425
@loc_C1D389:
    lda a:$E02C,x
    beq @loc_C1D386
    lda z:$0E
    ora z:$0F
    bne @loc_C1D386
    lda z:$0A
    asl a
    asl a
    asl a
    asl a
    rep #$20
    .a16
    lsr a
    lsr a
    lsr a
    lsr a
    ora #$8000
    sta z:$0E
    stx z:$1C
    stz z:$1E
    bra @loc_C1D425
@loc_C1D3AB:
    lda z:$0A
    .a8
    and #$0F
    cmp #$08
    bcc @loc_C1D3EF
    beq @loc_C1D3C3
    cmp #$09
    beq @loc_C1D3D0
    cmp #$0A
    beq @loc_C1D3DD
    cmp #$0B
    beq @loc_C1D3E6
    bra @loc_C1D425
@loc_C1D3C3:
    lda a:$E068,x
    cmp #$01
    beq @loc_C1D3F4
    cmp #$02
    beq @loc_C1D3F4
    bne @loc_C1D425
@loc_C1D3D0:
    lda a:$E068,x
    cmp #$03
    beq @loc_C1D3F4
    cmp #$04
    beq @loc_C1D3F4
    bne @loc_C1D425
@loc_C1D3DD:
    lda a:$E068,x
    cmp #$05
    bcs @loc_C1D3F4
    bcc @loc_C1D425
@loc_C1D3E6:
    lda a:$E068,x
    cmp #$03
    bcc @loc_C1D3F4
    bcs @loc_C1D425
@loc_C1D3EF:
    cmp a:$E068,x
    bne @loc_C1D425
@loc_C1D3F4:
    xba
    sta [$00]
    pha
    lda z:$82
    asl a
    rep #$20
    .a16
    lda z:$04
    bcc @loc_C1D40A
    sec
    sbc z:$AE
    bcs @loc_C1D411
    adc z:$C6
    bra @loc_C1D411
@loc_C1D40A:
    sec
    sbc z:$AA
    bcs @loc_C1D411
    adc z:$C6
@loc_C1D411:
    sep #$20
    .a8
    sta z:$83
    pla
    cmp #$C1
    beq @loc_C1D424
    lda z:$0A
    and #$0F
    clc
    adc #$D8
    jsr sub_C1D285
@loc_C1D424:
    rts
@loc_C1D425:
    sep #$20
    stz z:$82
    rts
