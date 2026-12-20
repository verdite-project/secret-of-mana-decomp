; engine/engine_c2afe3.s
; C2:AFE3-C2:C000  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export sub_C2AFE3, sub_C2B01E, sub_C2B053, sub_C2B091, sub_C2B0D7, sub_C2B10A, sub_C2B49C
.export sub_C2B517, sub_C2B55A, sub_C2B59D, sub_C2B5C9, sub_C2B5E7, sub_C2B665, sub_C2B75E
.export sub_C2BAD6, sub_C2BC7E, sub_C2BF1D

sub_C2AFE3:
    sep #$20
    .a8
    lda a:$E000,x
    beq @loc_C2AFF3
    bmi @loc_C2AFF3
    lda a:$E191,x
    bit #$C1
    beq @loc_C2AFF4
@loc_C2AFF3:
    rts
@loc_C2AFF4:
    bit #$04
    beq @loc_C2AFF3
    eor #$04
    sta a:$E191,x
    lda a:$E060,x
    bne @loc_C2AFF3
    lda a:$E01C,x
    beq @loc_C2B011
    cmp #$20
    beq @loc_C2B011
    stz a:$E01C,x
    stz a:$E011,x
@loc_C2B011:
    lda #$FF
    sta f:actors+48,x
    phx
    jsl sub_C0E9F4
    plx
    rts

sub_C2B01E:
    stz a:$E085,x
    stz a:$E01A,x
    stz a:$E01B,x
    stz a:$E19B,x
    .i16
    cpx #$0600
    bcs @loc_C2B052
    lda a:$E1ED,x
    bne @loc_C2B052
    rep #$20
    .a16
    txa
    xba
    asl a
    asl a
    asl a
    phy
    tay
    lda #$2817
    sta a:hudCharacters+6,y
    lda #$0000
    sta a:hudCharacters,y
    sta a:hudCharacters+2,y
    sta a:hudCharacters+3,y
    ply
    sep #$20
    .a8
@loc_C2B052:
    rtl

sub_C2B053:
    rep #$10
    .i16
    ldx #$0400
@loc_C2B058:
    sep #$20
    .a8
    lda a:$E000,x
    beq @loc_C2B066
    bmi @loc_C2B066
    lda a:$E060,x
    bne @loc_C2B08F
@loc_C2B066:
    rep #$20
    .a16
    txa
    sec
    sbc #$0200
    tax
    bpl @loc_C2B058
    stz a:$E006
    stz a:$E206
    stz a:$E406
    stz a:$E008
    stz a:$E208
    stz a:$E408
    sep #$20
    .a8
    stz a:$E01D
    stz a:$E21D
    stz a:$E41D
    clc
    rtl
@loc_C2B08F:
    sec
    rtl

sub_C2B091:
    rep #$20
    .a16
    lda z:$FA
    and #$0FFF
    sec
    sbc a:$0128
    bpl @loc_C2B0BA
    cmp #$F801
    bcc @loc_C2B0AA
    cmp #$FF80
    bcc @loc_C2B0D6
    bra @loc_C2B0B2
@loc_C2B0AA:
    adc #$1000
    cmp #$0080
    bcs @loc_C2B0D6
@loc_C2B0B2:
    lda z:$FA
    clc
    adc #$0080
    bra @loc_C2B0D0
@loc_C2B0BA:
    cmp #$0800
    bcc @loc_C2B0C5
    sbc #$1000
    eor #$FFFF
@loc_C2B0C5:
    cmp #$0080
    bcs @loc_C2B0D6
    lda z:$FA
    sec
    sbc #$0080
@loc_C2B0D0:
    and #$0FFF
    sta a:$0128
@loc_C2B0D6:
    rtl

sub_C2B0D7:
    rep #$20
    .a16
    lda a:$0126
    adc #$0037
    sta a:$0126
    and #$00FF
    cmp #$0080
    bcc @loc_C2B0ED
    eor #$FF7F
@loc_C2B0ED:
    adc z:$FA
    and #$0FFF
    sta a:$0128
    lda a:$0126
    and #$007F
    ora #$0100
    eor #$FFFF
    adc z:$FC
    and #$0FFF
    sta a:$012A
    rtl

sub_C2B10A:
    rep #$10
    .i16
    sep #$20
    .a8
    lda z:$8C
    bne @loc_C2B118
    lda z:$E3
    bit #$40
    bne @loc_C2B119
@loc_C2B118:
    rtl
@loc_C2B119:
    lda z:$F4
    and #$FF
    bne @loc_C2B133
    lda z:$F5
    lsr a
    bcs @loc_C2B133
    lda z:$CF
    bne @loc_C2B133
    lda z:$C7
    clc
    adc #$4B
    sta z:$C7
    and #$3F
    sta z:$C6
@loc_C2B133:
    lda z:$C6
    beq @loc_C2B16B
    dec z:$C6
    rep #$20
    .a16
    lda a:$0128
    bit z:$C6
    bvc @loc_C2B148
    clc
    adc #$0006
    bra @loc_C2B14C
@loc_C2B148:
    sec
    sbc #$0006
@loc_C2B14C:
    and #$0FFF
    sta a:$0128
    lda a:$012A
    bit z:$C6
    bmi @loc_C2B15F
    clc
    adc #$0006
    bra @loc_C2B163
@loc_C2B15F:
    sec
    sbc #$0006
@loc_C2B163:
    and #$0FFF
    sta a:$012A
    sep #$20
    .a8
@loc_C2B16B:
    phy
    lda #$D0
    sta z:$0B
    rep #$20
    .a16
    lda a:$0128
    sta z:$0C
    lda a:$012A
    sta z:$0E
    jsr sub_C2B287
    ply
    bcc @loc_C2B18F
    sep #$20
    .a8
    stz z:$BE
    stz z:$BF
    lda z:$CF
    beq @loc_C2B18E
    dec z:$CF
@loc_C2B18E:
    rtl
@loc_C2B18F:
    rep #$20
    .a16
    and #$0007
    asl a
    tax
    lda f:data_C2B7A4,x
    tax
    lda z:$0C
    bpl @loc_C2B1A2
    eor #$FFFF
@loc_C2B1A2:
    cmp #$0040
    bcs @loc_C2B1E3
    lda z:$0E
    bpl @loc_C2B1AE
    eor #$FFFF
@loc_C2B1AE:
    cmp #$0040
    bcs @loc_C2B1E3
    sep #$20
    .a8
    lda z:$F8
    cmp #$B8
    bcc @loc_C2B1E3
    lda z:$CF
    inc a
    cmp #$5C
    bcc @loc_C2B1DF
    lda z:$BF
    adc #$00
    sta z:$BF
    bne @loc_C2B1EB
    lda #$01
    sta z:$E8
    lda #$80
    tsb z:$F2
    ldx #$01FF
    txs
    rep #$30
    .a16
    lda #$000A
    jml WorldMap_EnterFieldAtDestination
@loc_C2B1DF:
    inc z:$CF
    bra @loc_C2B1EB
@loc_C2B1E3:
    sep #$20
    .a8
    lda z:$CF
    beq @loc_C2B1EB
    dec z:$CF
@loc_C2B1EB:
    lda #$80
    tsb z:$BE
    bit z:$F2
    bpl @loc_C2B1F7
    lda #$10
    tsb z:$CC
@loc_C2B1F7:
    sep #$20
    lda f:sub_C20000,x
    inx
    sta z:$02
    sta z:$04
    stz z:$03
    jsr sub_C2B247
    sep #$20
    lda z:$BF
    beq @loc_C2B246
    bpl @loc_C2B21A
    lsr a
    lsr a
    lsr a
    and #$0F
    eor #$0F
    sta z:$E6
    lda #$7F
@loc_C2B21A:
    asl a
    sta a:WRMPYA
    lda z:$09
    adc #$20
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
    adc #$E4
    sta z:$09
    rep #$20
    .a16
    lda z:$F4
    lsr a
    and #$0006
    tax
    lda f:data_C2B7B4,x
    tax
    lda #$0002
    sta z:$02
    jsr sub_C2B247
@loc_C2B246:
    rtl

sub_C2B247:
    sep #$20
    .a8
    lda f:sub_C20000,x
    bpl @loc_C2B256
    clc
    adc z:$09
    bcc @loc_C2B27E
    bcs @loc_C2B25B
@loc_C2B256:
    clc
    adc z:$09
    bcs @loc_C2B27E
@loc_C2B25B:
    xba
    lda f:sub_C20000+1,x
    bpl @loc_C2B269
    clc
    adc z:$08
    bcc @loc_C2B27E
    bcs @loc_C2B26E
@loc_C2B269:
    clc
    adc z:$08
    bcs @loc_C2B27E
@loc_C2B26E:
    rep #$20
    .a16
    sta a:oamBuffer,y
    lda f:sub_C20000+2,x
    sta a:oamBuffer+2,y
    iny
    iny
    iny
    iny
@loc_C2B27E:
    inx
    inx
    inx
    inx
    dec z:$02
    bne sub_C2B247
    rts

sub_C2B287:
    rep #$30
    .a16
    .i16
    lda z:$FA
    and #$0FFF
    sta z:$00
    lda z:$FC
    and #$0FFF
    sta z:$02
    lda z:$0C
    sec
    sbc z:$00
    bpl @loc_C2B2A8
    cmp #$F801
    bcs @loc_C2B2B0
    adc #$1000
    bra @loc_C2B2B0
@loc_C2B2A8:
    cmp #$0800
    bcc @loc_C2B2B0
    sbc #$1000
@loc_C2B2B0:
    sta z:$0C
    lda z:$0E
    sec
    sbc z:$02
    bpl @loc_C2B2C3
    cmp #$F801
    bcs @loc_C2B2CB
    adc #$1000
    bra @loc_C2B2CB
@loc_C2B2C3:
    cmp #$0800
    bcc @loc_C2B2CB
    sbc #$1000
@loc_C2B2CB:
    sta z:$0E
    lda z:$F6
    and #$00FF
    asl a
    tay
    eor #$01FE
    inc a
    inc a
    tax
    lda #$0100
    bit z:$F6
    beq @loc_C2B2E5
    phy
    phx
    ply
    plx
@loc_C2B2E5:
    lda a:$FD22,y
    sta z:$02
    lda a:$FD22,x
    sta z:$04
    sep #$20
    .a8
    lda z:$03
    beq @loc_C2B307
    lda z:$04
    sta a:WRMPYA
    jsr sub_C2B444
    ldx z:$0C
    stx z:$00
    ldx z:$0E
    stx z:$04
    bra @loc_C2B32E
@loc_C2B307:
    lda z:$05
    beq @loc_C2B31D
    lda z:$02
    sta a:WRMPYA
    jsr sub_C2B435
    ldx z:$0C
    stx z:$02
    ldx z:$0E
    stx z:$06
    bra @loc_C2B32E
@loc_C2B31D:
    lda z:$04
    sta a:WRMPYA
    ldy z:$02
    jsr sub_C2B444
    tya
    sta a:WRMPYA
    jsr sub_C2B435
@loc_C2B32E:
    rep #$20
    .a16
    lda z:$F7
    lsr a
    bcc @loc_C2B358
    lsr a
    bcs @loc_C2B34A
    lda z:$02
    clc
    adc z:$04
    eor #$FFFF
    inc a
    sta z:$02
    lda z:$00
    sec
    sbc z:$06
    bra @loc_C2B379
@loc_C2B34A:
    lda z:$02
    clc
    adc z:$04
    sta z:$02
    lda z:$06
    sec
    sbc z:$00
    bra @loc_C2B379
@loc_C2B358:
    lsr a
    bcc @loc_C2B36D
    lda z:$04
    sec
    sbc z:$02
    sta z:$02
    lda z:$06
    clc
    adc z:$00
    eor #$FFFF
    inc a
    bra @loc_C2B379
@loc_C2B36D:
    lda z:$02
    sec
    sbc z:$04
    sta z:$02
    lda z:$06
    clc
    adc z:$00
@loc_C2B379:
    sta z:$04
    bmi @loc_C2B37F
@loc_C2B37D:
    sec
    rts
@loc_C2B37F:
    eor #$FFFF
    inc a
    cmp #$0200
    bcs @loc_C2B37D
    cmp #$0008
    bcc @loc_C2B37D
    lsr a
    sta z:$09
    lda z:$02
    bpl @loc_C2B398
    eor #$FFFF
    inc a
@loc_C2B398:
    cmp #$0150
    bcs @loc_C2B37D
    lsr a
    sta z:$00
    lsr a
    lsr a
    eor #$FFFF
    sec
    adc z:$00
    xba
    sta a:WRDIVL
    sep #$20
    .a8
    lda z:$09
    eor #$FF
    inc a
    lsr a
    lsr a
    lsr a
    adc z:$09
    sta a:WRDIVB
    rep #$20
    .a16
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDDIVL
    cmp #$0080
    bcs @loc_C2B37D
    sep #$20
    .a8
    clc
    bit z:$03
    bpl @loc_C2B3D6
    eor #$FF
@loc_C2B3D6:
    adc #$80
    sta z:$08
    stz z:$0A
    lda z:$F8
    sec
    sbc z:$0B
    bcs @loc_C2B3E8
    eor #$FF
    inc a
    dec z:$0A
@loc_C2B3E8:
    stz a:WRDIVL
    lsr a
    lsr a
    lsr a
    sta a:WRDIVH
    lda z:$09
    sta a:WRDIVB
    rep #$20
    .a16
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDDIVL
    cmp #$0080
    bcc @loc_C2B40A
@loc_C2B408:
    sec
    rts
@loc_C2B40A:
    sep #$20
    .a8
    bit z:$0A
    bpl @loc_C2B41A
    eor #$FF
    clc
    adc a:$0FD8
    bmi @loc_C2B408
    bra @loc_C2B420
@loc_C2B41A:
    clc
    adc a:$0FD8
    bcs @loc_C2B408
@loc_C2B420:
    sec
    sbc #$20
    bcc @loc_C2B408
    xba
    lda z:$09
    xba
    sta z:$09
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    eor #$07
    clc
    rts

sub_C2B435:
    ldx z:$0E
    jsr sub_C2B453
    stx z:$04
    ldx z:$0C
    jsr sub_C2B453
    stx z:$00
    rts

sub_C2B444:
    ldx z:$0C
    jsr sub_C2B453
    stx z:$02
    ldx z:$0E
    jsr sub_C2B453
    stx z:$06
    rts

sub_C2B453:
    bpl @loc_C2B47F
    txa
    .a8
    eor #$FF
    clc
    adc #$01
    sta a:WRMPYB
    phx
    pla
    stz z:$01
    lda a:RDMPYH
    sta z:$00
    pla
    eor #$FF
    adc #$00
    sta a:WRMPYB
    clc
    rep #$20
    .a16
    lda z:$00
    adc a:RDMPYL
    eor #$FFFF
    inc a
    tax
    sep #$20
    .a8
    rts
@loc_C2B47F:
    txa
    sta a:WRMPYB
    phx
    pla
    stz z:$01
    lda a:RDMPYH
    sta z:$00
    pla
    sta a:WRMPYB
    clc
    rep #$20
    .a16
    lda z:$00
    adc a:RDMPYL
    tax
    sep #$20
    .a8
    rts

sub_C2B49C:
    sep #$20
    .a8
    lda f:data_D04157,x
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
    lda f:data_D0415C,x
    sta a:$E0FC,y
    lda f:data_D0415A,x
    sta a:$E06A,y
    lda #$0000
    sta a:$E104,y
    sta a:$E006,y
    sta a:$E008,y
    sta a:$E11A,y
    sta a:$E11C,y
    sta a:$E11E,y
    inc a
    sta a:$E118,y
    rtl

sub_C2B517:
    phy
    ldy z:$18
    lda a:$B800,x
    sta a:$BB00,y
    lda a:$B802,x
    sta a:$BB02,y
    txa
    asl a
    tax
    tya
    asl a
    tay
    lda a:$C000,x
    sta a:$C600,y
    lda a:$C002,x
    sta a:$C602,y
    lda a:$C004,x
    sta a:$C604,y
    lda a:$C006,x
    sta a:$C606,y
    ply
    sep #$20
    .a8
    lda z:$18
    lsr a
    lsr a
    ora #$C0
    sta ($10),y
    rep #$20
    .a16
    lda z:$18
    clc
    adc #$0004
    sta z:$18
    rtl

sub_C2B55A:
    phy
    ldy z:$18
    lda a:$BC00,x
    sta a:$BF00,y
    lda a:$BC02,x
    sta a:$BF02,y
    txa
    asl a
    tax
    tya
    asl a
    tay
    lda a:$C800,x
    sta a:$CE00,y
    lda a:$C802,x
    sta a:$CE02,y
    lda a:$C804,x
    sta a:$CE04,y
    lda a:$C806,x
    sta a:$CE06,y
    ply
    sep #$20
    .a8
    lda z:$18
    lsr a
    lsr a
    ora #$C0
    sta ($10),y
    rep #$20
    .a16
    lda z:$18
    clc
    adc #$0004
    sta z:$18
    rtl

sub_C2B59D:
    phx
    xba
    .a8
    lda #$00
    rep #$10
    .i16
    tax
    lda a:$E000,x
    beq loc_C2B5C4
    bmi loc_C2B5C4
    lda a:$E191,x
    and #$C1
    bne loc_C2B5C4
    lda a:$E190,x
    and #$60
    bne loc_C2B5C4
    lda a:$E02C,x
    ora a:$E08C,x
    bne loc_C2B5C4
    clc
    bra loc_C2B5C5

loc_C2B5C4:
    sec

loc_C2B5C5:
    sep #$10
    .i8
    plx
    rtl

sub_C2B5C9:
    phx
    xba
    .a8
    lda #$00
    rep #$10
    .i16
    tax
    lda a:$E000,x
    beq loc_C2B5C4
    bmi loc_C2B5C4
    lda a:$E02C,x
    ora a:$E08C,x
    bne loc_C2B5C4
    lda a:$E191,x
    bmi loc_C2B5C4
    clc
    bra loc_C2B5C5

sub_C2B5E7:
    sep #$30
    .a8
    .i8
    lda #$8F
    sta a:INIDISP
    stz a:NMITIMEN
    stz a:OBSEL
    stz a:OAMADDL
    stz a:OAMADDH
    ldx #$00
    txa
@loc_C2B5FD:
    sta a:BGMODE,x
    inx
    cpx #$08
    bne @loc_C2B5FD
    ldx #$00
@loc_C2B607:
    sta a:BG1HOFS,x
    sta a:BG1HOFS,x
    inx
    cpx #$08
    bcc @loc_C2B607
    ldx #$80
    stx a:VMAIN
    stx a:VMADDL
    stx a:VMADDH
    sta a:CGADD
    ldx #$00
@loc_C2B622:
    sta a:W12SEL,x
    sta a:WRMPYA,x
    inx
    cpx #$0C
    bcc @loc_C2B622
    ldx #$00
    sta a:CGADSUB
    sta a:SETINI
    sta a:M7B
    sta a:M7B
    sta a:M7C
    sta a:M7C
    sta a:M7X
    sta a:M7X
    lda #$01
    sta a:M7A
    stx a:M7A
    sta a:M7D
    stx a:M7D
    lda #$30
    sta a:CGWSEL
    lda #$E0
    sta a:COLDATA
    lda #$FF
    sta a:WRIO
    rtl

sub_C2B665:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda z:$D9
    beq @loc_C2B68D
    bmi @loc_C2B68D
    and #$06
    xba
    lda #$00
    tax
    ldy z:$42
    sty z:$01
    lda z:$CC
    sta z:$00
    jsr sub_C2B6CD
    lda z:$00
    sta z:$CC
    ldy z:$01
    sty z:$42
@loc_C2B68D:
    lda z:$DA
    beq @loc_C2B6AC
    bmi @loc_C2B6AC
    and #$06
    xba
    lda #$00
    tax
    ldy z:$44
    sty z:$01
    lda z:$CD
    sta z:$00
    jsr sub_C2B6CD
    lda z:$00
    sta z:$CD
    ldy z:$01
    sty z:$44
@loc_C2B6AC:
    lda z:$DB
    beq @loc_C2B6CB
    bmi @loc_C2B6CB
    and #$06
    xba
    lda #$00
    tax
    ldy z:$46
    sty z:$01
    lda z:$CE
    sta z:$00
    jsr sub_C2B6CD
    lda z:$00
    sta z:$CE
    ldy z:$01
    sty z:$46
@loc_C2B6CB:
    plb
    rtl

sub_C2B6CD:
    rep #$20
    .a16
    lda a:$E190,x
    bit #$C160
    sep #$20
    .a8
    bne @loc_C2B753
    lda a:$E060,x
    bne @loc_C2B753
    lda a:$E1ED,x
    ora a:$E01C,x
    ora a:$E00A,x
    bne @loc_C2B742
    lda #$80
    trb z:$00
    beq @loc_C2B741
    lda a:$E01A,x
    ora a:$E01B,x
    bne @loc_C2B741
    lda a:$E063,x
    ora #$01
    sta a:$E063,x
    lda #$02
    sta a:$E011,x
    lda a:$E006,x
    beq @loc_C2B710
    and #$80
    ora #$03
    sta a:$E006,x
@loc_C2B710:
    lda a:$E007,x
    beq @loc_C2B71C
    and #$80
    ora #$03
    sta a:$E007,x
@loc_C2B71C:
    ora a:$E006,x
    bne @loc_C2B75D
    .i16
    ldy #$8300
    lda a:$E010,x
    beq @loc_C2B738
    ldy #$0300
    dec a
    beq @loc_C2B738
    ldy #$0003
    dec a
    beq @loc_C2B738
    ldy #$0083
@loc_C2B738:
    phy
    pla
    sta a:$E006,x
    pla
    sta a:$E007,x
@loc_C2B741:
    rts
@loc_C2B742:
    lda a:$E063,x
    and #$F0
    sta a:$E063,x
    lda #$80
    trb z:$00
    lda #$80
    trb z:$01
    rts
@loc_C2B753:
    lda #$42
    eor #$FF
    trb z:$00
    stz z:$01
    stz z:$02
@loc_C2B75D:
    rts

sub_C2B75E:
    sep #$20
    .a8
    lda z:$8C
    beq @loc_C2B76A
    lda z:$E3
    and #$06
    beq @loc_C2B7A3
@loc_C2B76A:
    rep #$10
    .i16
    lda #$80
    sta a:VMAIN
    ldx #$7800
    stx a:VMADDL
    ldx #$1801
    stx a:DMAP7
    ldx #$B8D6
    stx a:A1TL7
    lda #$C2
    sta a:A1B7
    ldx #$0200
    stx a:DASL7
    lda #$80
    sta a:MDMAEN
    ldx #$001E
    rep #$20
    .a16
@loc_C2B798:
    lda f:data_C2B7BC,x
    sta a:spritePaletteShadow+226,x
    dex
    dex
    bpl @loc_C2B798
@loc_C2B7A3:
    rtl

data_C2B7A4:
    .incbin "rom/C2B7A4.bin", $0, $10

data_C2B7B4:
    .incbin "rom/C2B7A4.bin", $10, $8

data_C2B7BC:
    .incbin "rom/C2B7A4.bin", $18, $31A

sub_C2BAD6:
    sep #$30
    .a8
    .i8
    lda z:$F4
    lsr a
    bcs @loc_C2BAE1
    lda z:$9B
    bne @loc_C2BAE2
@loc_C2BAE1:
    rtl
@loc_C2BAE2:
    sta z:$00
    stz z:$01
    phb
    lda #$7E
    pha
    plb
@loc_C2BAEB:
    sep #$30
    ldx z:$01
    dec a:$D202,x
    bpl @loc_C2BB02
    lda a:$D203,x
    sta a:$D202,x
    lda a:$D200,x
    jsr sub_C2BB0F
    sep #$30
@loc_C2BB02:
    lda z:$01
    clc
    adc #$10
    sta z:$01
    dec z:$00
    bne @loc_C2BAEB
    plb
    rtl

sub_C2BB0F:
    .a8
    cmp #$04
    bcs @loc_C2BB3D
    cmp #$03
    bne @loc_C2BB1B
    lda #$04
    bra @loc_C2BB3D
@loc_C2BB1B:
    cmp #$02
    bne @loc_C2BB3A
    lda a:$D201,x
    tay
    lda a:$D206,x
    inc a
    cmp a:$D20C,x
    bcc @loc_C2BB36
    lda a:$D201,x
    eor #$01
    sta a:$D201,x
    lda #$00
@loc_C2BB36:
    sta a:$D206,x
    tya
@loc_C2BB3A:
    jmp @loc_C2BC30
@loc_C2BB3D:
    cmp #$05
    bne @loc_C2BB6F
    inc a:$D206,x
    rep #$30
    .a16
    .i16
    lda a:$D204,x
    ora #$001E
    tay
    lda a:$D206,x
    asl a
    and #$001E
    cmp #$001E
    bne @loc_C2BB60
    lda a:$DE00,y
    sta a:bgPaletteShadow,y
    rts
@loc_C2BB60:
    clc
    adc a:$D208,x
    phx
    tax
    lda f:Map_ScrollPresets,x
    sta a:bgPaletteShadow,y
    plx
    rts
@loc_C2BB6F:
    .a8
    cmp #$04
    bne @loc_C2BBCB
    lda a:$D201,x
    bne @loc_C2BB8D
    lda a:$D206,x
    tay
    inc a
    cmp #$0F
    bcc @loc_C2BB9E
    lda a:$D201,x
    eor #$01
    sta a:$D201,x
    lda #$0F
    bra @loc_C2BB9E
@loc_C2BB8D:
    lda a:$D206,x
    tay
    dec a
    bpl @loc_C2BB9E
    lda a:$D201,x
    eor #$01
    sta a:$D201,x
    lda #$00
@loc_C2BB9E:
    sta a:$D206,x
    tya
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    rep #$30
    .a16
    lda a:$D204,x
    inc a
    inc a
    ora #$0600
    tay
    lda a:$D208,x
    clc
    adc f:RDMPYL
    phx
    tax
    lda #$001D
    mvn $7E0000,$7E0000
    plx
    sep #$30
    .a8
    .i8
    rts
@loc_C2BBCB:
    cmp #$07
    bne @loc_C2BC07
    lda a:$D206,x
    inc a
    cmp #$10
    bcc @loc_C2BBD9
    lda #$00
@loc_C2BBD9:
    sta a:$D206,x
    cmp #$0F
    beq @loc_C2BC18
@loc_C2BBE0:
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    rep #$30
    .a16
    .i16
    lda a:$D204,x
    inc a
    inc a
    ora #$0600
    tay
    lda a:$D208,x
    clc
    adc f:RDMPYL
    phx
    tax
    lda #$001D
    mvn $C80000,$7E0000
    plx
    rts
@loc_C2BC07:
    lda a:$D206,x
    inc a
    .a8
    cmp #$08
    bcc @loc_C2BC11
    lda #$00
@loc_C2BC11:
    sta a:$D206,x
    cmp #$07
    bne @loc_C2BBE0
@loc_C2BC18:
    lda a:$D204,x
    tay
    phx
    .i8
    ldx #$0F
    rep #$20
    .a16
@loc_C2BC21:
    lda a:$DE02,y
    sta a:bgPaletteShadow+2,y
    iny
    iny
    dex
    bne @loc_C2BC21
    sep #$20
    .a8
    plx
    rts
@loc_C2BC30:
    cmp #$01
    lda a:$D20C,x
    bne @loc_C2BC38
    rts
@loc_C2BC38:
    pha
    rep #$20
    .a16
    lda a:$D20A,x
    sta z:$02
    lda a:$D204,x
    plx
    rep #$10
    .i16
    bcs @loc_C2BC63
    sep #$20
    .a8
    ora z:$03
    rep #$20
    .a16
    tay
    lda a:bgPaletteShadow,y
    pha
@loc_C2BC53:
    lda a:$05FE,y
    sta a:bgPaletteShadow,y
    dey
    dey
    dex
    bne @loc_C2BC53
    pla
    sta a:bgPaletteShadow,y
    rts
@loc_C2BC63:
    sep #$20
    .a8
    ora z:$02
    rep #$20
    .a16
    tay
    lda a:bgPaletteShadow,y
    pha
@loc_C2BC6E:
    lda a:bgPaletteShadow+2,y
    sta a:bgPaletteShadow,y
    iny
    iny
    dex
    bne @loc_C2BC6E
    pla
    sta a:bgPaletteShadow,y
    rts

sub_C2BC7E:
    sep #$30
    .a8
    .i8
    stz z:$9B
    lda z:$1C
    bmi @loc_C2BC87
    rtl
@loc_C2BC87:
    phb
    lda #$7E
    pha
    plb
    lda z:$1C
    and #$7F
    tax
    rep #$20
    .a16
    ldy #$00
@loc_C2BC95:
    lda a:bgPaletteShadow,y
    sta a:$DE00,y
    lda a:spritePaletteShadow,y
    sta a:$DF00,y
    iny
    iny
    bne @loc_C2BC95
    sep #$20
    .a8
    lda f:data_C80803,x
    sta z:$10
    stz z:$11
    lda f:data_C80802,x
    tax
    rep #$20
    .a16
    lda #$D300
    sta z:$12
    sep #$20
    .a8
    rep #$10
    .i16
@loc_C2BCBF:
    lda f:data_C8087B,x
    jsr sub_C2BCD9
    rep #$20
    .a16
    tya
    clc
    adc #$0010
    tay
    sep #$20
    .a8
    inc z:$9B
    inx
    cpx z:$10
    bcc @loc_C2BCBF
    plb
    rtl

sub_C2BCD9:
    pha
    bpl @loc_C2BCEB
    inx
    lda f:data_C8087B,x
    sta f:WRMPYA
    .a8
    lda #$1E
    sta f:WRMPYB
@loc_C2BCEB:
    pla
    pha
    and #$07
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:$D204,y
    lda #$00
    sta a:$D205,y
    pla
    lsr a
    lsr a
    lsr a
    pha
    and #$03
    sta a:$D202,y
    sta a:$D203,y
    rep #$20
    .a16
    lda #$0000
    sta a:$D206,y
    lda f:RDMPYL
    clc
    adc f:data_C80800
    sta a:$D208,y
    sep #$20
    .a8
    lda #$00
    sta a:$D201,y
    pla
    lsr a
    lsr a
    sta a:$D200,y
    cmp #$04
    beq @loc_C2BD48
    cmp #$03
    beq @loc_C2BD38
    bcs @loc_C2BD37
    jmp sub_C2BEB1
@loc_C2BD37:
    rts
@loc_C2BD38:
    phx
    phy
    rep #$20
    .a16
    lda #$BEFD
    sta z:$14
    lda #$0001
    sta z:$16
    bra @loc_C2BD56
@loc_C2BD48:
    phx
    phy
    rep #$20
    lda a:$D208,y
    sta z:$14
    lda #$00C8
    sta z:$16
@loc_C2BD56:
    ldx a:$D204,y
    inx
    inx
    .i16
    ldy #$0000
@loc_C2BD5E:
    lda [$14],y
    sta z:$00
    lda a:bgPaletteShadow,x
    sta z:$02
    phy
    phx
    tya
    clc
    adc z:$12
    sta z:$18
    jsr sub_C2BD8D
    rep #$30
    plx
    ply
    inx
    inx
    iny
    iny
    cpy #$001E
    bcc @loc_C2BD5E
    ply
    plx
    lda z:$12
    sta a:$D208,y
    clc
    adc #$01E0
    sta z:$12
    rts

sub_C2BD8D:
    lda z:$00
    asl a
    asl a
    asl a
    xba
    sep #$30
    .a8
    .i8
    and #$1F
    sta z:$05
    lda z:$00
    and #$1F
    sta z:$04
    lda z:$01
    lsr a
    lsr a
    and #$1F
    sta z:$06
    rep #$20
    .a16
    lda z:$02
    asl a
    asl a
    asl a
    xba
    sep #$20
    .a8
    and #$1F
    sta z:$08
    lda z:$02
    and #$1F
    sta z:$07
    lda z:$03
    lsr a
    lsr a
    and #$1F
    sta z:$09
    lda #$00
    sta z:$00
@loc_C2BDC7:
    lda z:$03
    bpl @loc_C2BDCE
    jmp @loc_C2BE94
@loc_C2BDCE:
    ldx z:$04
    lda z:$00
    bne @loc_C2BDD8
    ldx z:$07
    bra @loc_C2BE09
@loc_C2BDD8:
    inc a
    beq @loc_C2BE09
    xba
    txa
    sta f:WRMPYA
    xba
    sta f:WRMPYB
    eor #$FF
    inc a
    tax
    ldy z:$07
    rep #$20
    .a16
    lda f:RDMPYL
    pha
    sep #$20
    .a8
    txa
    xba
    tya
    rep #$20
    .a16
    sta f:WRMPYA
    pla
    nop
    clc
    adc f:RDMPYL
    xba
    sep #$20
    .a8
    tax
@loc_C2BE09:
    stx z:$02
    ldx z:$06
    lda z:$00
    bne @loc_C2BE15
    ldx z:$09
    bra @loc_C2BE47
@loc_C2BE15:
    inc a
    beq @loc_C2BE47
    xba
    txa
    sta f:WRMPYA
    xba
    sta f:WRMPYB
    eor #$FF
    inc a
    tax
    ldy z:$09
    rep #$20
    .a16
    lda f:RDMPYL
    pha
    sep #$20
    .a8
    txa
    xba
    tya
    rep #$20
    .a16
    sta f:WRMPYA
    pla
    nop
    nop
    clc
    adc f:RDMPYL
    xba
    sep #$20
    .a8
    tax
@loc_C2BE47:
    stx z:$03
    ldx z:$05
    lda z:$00
    bne @loc_C2BE53
    ldx z:$08
    bra @loc_C2BE84
@loc_C2BE53:
    inc a
    beq @loc_C2BE84
    xba
    txa
    sta f:WRMPYA
    xba
    sta f:WRMPYB
    eor #$FF
    inc a
    tax
    ldy z:$08
    rep #$20
    .a16
    lda f:RDMPYL
    pha
    sep #$20
    .a8
    txa
    xba
    tya
    rep #$20
    .a16
    sta f:WRMPYA
    pla
    nop
    clc
    adc f:RDMPYL
    xba
    sep #$20
    .a8
    tax
@loc_C2BE84:
    txa
    asl a
    asl a
    asl a
    asl a
    rol z:$03
    asl a
    rol z:$03
    ora z:$02
    sta z:$02
    ldy #$00
@loc_C2BE94:
    rep #$20
    .a16
    lda z:$02
    sta ($18),y
    lda z:$18
    clc
    adc #$001E
    sta z:$18
    sep #$20
    .a8
    lda z:$00
    clc
    adc #$11
    sta z:$00
    bcs @loc_C2BEB0
    jmp @loc_C2BDC7
@loc_C2BEB0:
    rts

sub_C2BEB1:
    phx
    phy
    .a8
    lda #$00
    xba
    lda a:$D204,y
    inc a
    inc a
    tax
    .i16
    ldy #$0001
@loc_C2BEBF:
    lda a:bgPaletteShadow+1,x
    bpl @loc_C2BED3
    inx
    inx
    iny
    cpy #$0010
    bcc @loc_C2BEBF
    lda #$01
    xba
    lda #$03
    bra @loc_C2BEE5
@loc_C2BED3:
    tya
    xba
    inx
    inx
    iny
@loc_C2BED8:
    lda a:bgPaletteShadow+1,x
    bmi @loc_C2BEE5
    inx
    inx
    iny
    cpy #$0010
    bcc @loc_C2BED8
@loc_C2BEE5:
    tya
    dec a
    xba
    ply
    plx
    rep #$20
    .a16
    sta z:$02
    asl a
    sta a:$D20A,y
    sep #$20
    .a8
    lda z:$03
    sec
    sbc z:$02
    sta a:$D20C,y
    rts
    .res 32, $00

sub_C2BF1D:
    sep #$20
    .a8
    lda a:$E061,x
    beq @loc_C2BF25
@loc_C2BF24:
    rtl
@loc_C2BF25:
    rep #$20
    .a16
    txa
    lsr a
    lsr a
    lsr a
    tay
    sep #$20
    .a8
    lda a:$D030,y
    beq @loc_C2BF24
    stz a:$E02E,x
    inc a:$E061,x
    jsr sub_C2C021
    jsr sub_C2C000
    sep #$20
    lda a:$E19B,x
    cmp #$06
    bcc @loc_C2BF59
    lda a:$D000,y
    pha
    ora #$50
    sta a:$D010,y
    pla
    ora #$A0
    sta a:$D020,y
    bra @loc_C2BF65
@loc_C2BF59:
    cmp #$03
    bcc @loc_C2BF7C
    lda a:$D000,y
    ora #$50
    sta a:$D010,y
@loc_C2BF65:
    lda a:$D000,y
    and #$07
    cmp #$02
    bne @loc_C2BF7C
    lda a:$D00A,y
    clc
    adc #$02
    sta a:$D01A,y
    adc #$02
    sta a:$D02A,y
@loc_C2BF7C:
    inc a:$E08D,x
    jsr sub_C2BF83
    rtl

sub_C2BF83:
    phx
    stx z:$0A
    lda a:$D000,y
    phy
    ldy a:$E06C,x
    .a8
    cmp #$01
    bne @loc_C2BFA0
    lda a:$E010,x
    .i16
    ldx #$FFC8
    cmp #$02
    bcs @loc_C2BFC4
    ldx #$FFD0
    bra @loc_C2BFC4
@loc_C2BFA0:
    cmp #$02
    bne @loc_C2BFB3
    lda a:$E010,x
    ldx #$FFD8
    cmp #$02
    bcs @loc_C2BFC4
    ldx #$FFE0
    bra @loc_C2BFC4
@loc_C2BFB3:
    ldx #$FFE8
    cmp #$03
    beq @loc_C2BFC4
    ldx #$FFF0
    cmp #$04
    beq @loc_C2BFC4
    ldx #$FFF8
@loc_C2BFC4:
    rep #$20
    .a16
    tya
    clc
    adc #$0040
    tay
    lda z:$0A
    asl a
    asl a
    asl a
    clc
    adc #$2000
    sta z:$0A
    lda #$0008
@loc_C2BFDA:
    pha
    lda f:Gfx_WeaponTiles,x
    and #$00FF
    cmp #$00FF
    bne @loc_C2BFEC
    lda #$CB00
    bra @loc_C2BFF3
@loc_C2BFEC:
    asl a
    asl a
    asl a
    asl a
    asl a
    adc z:$0A
@loc_C2BFF3:
    sta a:$0000,y
    iny
    iny
    inx
    pla
    dec a
    bne @loc_C2BFDA
    ply
    plx
    rts
