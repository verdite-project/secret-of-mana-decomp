; module_b/module_b_c047dd.s
; C0:47DD-C0:57C9
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export sub_C047DD, sub_C04860, sub_C048E6, sub_C049AA, sub_C04A0C, sub_C04A2D, sub_C04A53
.export sub_C04A75, sub_C04AFF, sub_C04B7D, sub_C04BBE, sub_C04BF9, sub_C04C28, sub_C04CB8
.export sub_C04D72, sub_C04EBC, sub_C04F1E, sub_C04F4F, sub_C04F7B, sub_C05437, sub_C054B2
.export sub_C054E7, sub_C055EC, sub_C05745

sub_C047DD:
    lda a:$E180,x
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    .a8
    lda f:data_D0000F,x
    ldx z:$BD
    sta a:$E1AF,x
    lda a:$E1FB,x
    and #$0E
    sta a:$E1FB,x
    lda a:$E1E7,x
    bmi @loc_C04841
    cmp #$2E
    beq @loc_C04810
    cmp #$3F
    beq @loc_C04810
    cmp #$20
    beq @loc_C04810
    bra @loc_C04819
@loc_C04810:
    lda a:$E1FB,x
    ora #$01
    sta a:$E1FB,x
    rts
@loc_C04819:
    lda a:$CFFB
    sta a:$E1E6,x
    lda a:$E1E7,x
    cmp #$57
    bcc @loc_C0482F
    lda a:$E1FB,x
    ora #$40
    sta a:$E1FB,x
@loc_C0482E:
    rts
@loc_C0482F:
    cmp #$55
    bcc @loc_C0482E
    lda a:$E1FB,x
    ora #$10
    sta a:$E1FB,x
    lda #$20
    sta a:$E190,x
    rts
@loc_C04841:
    lda a:$E1E7,x
    cmp #$83
    bcs @loc_C04857
    lda a:$E1FB,x
    ora #$80
    sta a:$E1FB,x
    lda a:$CFFC
    sta a:$E1E6,x
    rts
@loc_C04857:
    lda a:$E1FB,x
    ora #$20
    sta a:$E1FB,x
    rts

sub_C04860:
    .a8
    lda #$D0
    sta z:$CB
    sta z:$C8
    sta z:$C5
    sta z:$C2
    lda #$0A
    sta f:WRMPYA
    lda a:$E1E0,x
    sta f:WRMPYB
    rep #$20
    .a16
    nop
    nop
    nop
    lda f:RDMPYL
    sta z:$C9
    sep #$20
    .a8
    lda a:$E1E1,x
    sta f:WRMPYB
    rep #$20
    .a16
    nop
    nop
    nop
    lda f:RDMPYL
    sta z:$C6
    sep #$20
    .a8
    lda a:$E1E2,x
    sta f:WRMPYB
    rep #$20
    .a16
    nop
    nop
    nop
    lda f:RDMPYL
    sta z:$C3
    sep #$20
    .a8
    lda a:$E1FB,x
    bit #$40
    beq @loc_C048B4
    rts
@loc_C048B4:
    ldy z:$BD
    lda a:$E1E4,x
    bpl @loc_C048BC
    iny
@loc_C048BC:
    lda a:$E1E8,y
    sta f:WRMPYA
    lda #$0C
    sta f:WRMPYB
    rep #$20
    .a16
    nop
    nop
    nop
    lda f:RDMPYL
    sta z:$C0
    sep #$20
    .a8
    lda a:$E1FB,x
    bpl @loc_C048E5
    phy
    .i16
    ldy #$1000
    lda [$C0],y
    ply
    sta a:$E1E4,x
@loc_C048E5:
    rts

sub_C048E6:
    .a8
    lda #$00
    xba
    stx z:$D0
    lda a:$E1E4,x
    sta z:$D8
    lda a:$E1FB,x
    bmi @loc_C048F9
    lda #$01
    sta z:$D8
@loc_C048F9:
    lda z:$D8
    lsr a
    sta z:$D0
    ldy z:$D0
    lda a:$E1C0,y
    sta z:$D4
    lda #$01
    bit z:$D8
    bne @loc_C04913
    lsr z:$D4
    lsr z:$D4
    lsr z:$D4
    lsr z:$D4
@loc_C04913:
    lda z:$D4
    and #$0F
    sta a:$E19C,x
    lda z:$BA
    beq @loc_C0491F
@loc_C0491E:
    rts
@loc_C0491F:
    stz a:$CC76
    jsr sub_C0499A
    bcc @loc_C0491E
    lda a:$E1E4
    cmp #$01
    beq @loc_C0492F
    rts
@loc_C0492F:
    lda #$80
    sta a:$E195,x
    rep #$20
    .a16
    stz z:$A4
    .i16
    ldy #$0007
@loc_C0493B:
    lda a:$E1D0,y
    and #$00FF
    clc
    adc z:$A4
    sta z:$A4
    dey
    bpl @loc_C0493B
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$64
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
    sta z:$A4
    lda #$07
    sta z:$A6
    lda #$00
    sta z:$AA
    xba
@loc_C0496C:
    lda z:$A6
    lsr a
    php
    tay
    lda a:$E1C0,y
    sta z:$A8
    plp
    bcs @loc_C04981
    lsr z:$A8
    lsr z:$A8
    lsr z:$A8
    lsr z:$A8
@loc_C04981:
    lda z:$A8
    and #$0F
    clc
    adc z:$AA
    sta z:$AA
    dec z:$A6
    bpl @loc_C0496C
    lda z:$AA
    lsr a
    lsr a
    lsr a
    clc
    adc z:$A4
    sta a:$CC76
    rts

sub_C0499A:
    lda a:$CC79
    bne @loc_C049A1
    clc
    rts
@loc_C049A1:
    lda a:$CC78
    bne @loc_C049A8
    clc
    rts
@loc_C049A8:
    sec
    rts

sub_C049AA:
    lda a:$E189,x
    lsr a
    lsr a
    sta z:$A4
    phy
    .i16
    ldy #$1007
    lda [$C0],y
    ply
    clc
    adc z:$A4
    .a8
    cmp #$63
    bcc @loc_C049C1
    lda #$63
@loc_C049C1:
    sta a:$E197,x
    phy
    ldy #$1008
    lda [$C0],y
    ply
    clc
    adc a:$E188,x
    sta a:$E198,x
    rep #$20
    .a16
    lda a:$CC78
    sep #$20
    .a8
    bne @loc_C049F1
    lda a:$E19D,x
    bne @loc_C049F1
    stz a:$E195,x
    rep #$20
    .a16
    phy
    ldy #$1009
    lda [$C0],y
    ply
    sta a:$E199,x
    sep #$20
    .a8
@loc_C049F1:
    phy
    ldy #$1005
    lda [$C0],y
    ply
    sta a:$E194,x
    phy
    ldy #$1000
    lda [$C0],y
    ply
    sta z:$A4
    lda a:$E1E4,x
    and #$80
    ora z:$A4
    rts

sub_C04A0C:
    lda a:$E19C,x
    asl a
    clc
    adc a:$E19C,x
    sta z:$A4
    .i16
    ldy #$1006
    clc
    adc [$C0],y
    sta z:$A4
    .a8
    lda #$04
    cmp a:$E1E4,x
    bcs @loc_C04A27
    lsr z:$A4
@loc_C04A27:
    lda z:$A4
    sta a:$E196,x
    rts

sub_C04A2D:
    .i16
    ldy #$3ED6
    lda [$C9],y
    ora [$C6],y
    ora [$C3],y
    sta a:$E1A3,x
    stz a:$E1A2,x
    sta z:$A6
    asl a
    .a8
    and #$2A
    sta z:$A4
    lda z:$A6
    lsr a
    and #$15
    ora z:$A4
    and #$3F
    sta a:$E1A1,x
    stz a:$E1A0,x
    rts

sub_C04A53:
    lda a:$E193,x
    sta z:$A6
    sta a:$E1A3,x
    lda a:$E192,x
    stz a:$E1A2,x
    lda z:$A6
    asl a
    .a8
    and #$2A
    sta z:$A4
    lda z:$A6
    lsr a
    and #$15
    ora z:$A4
    and #$3F
    sta a:$E1A1,x
    rts

sub_C04A75:
    .i16
    ldy #$3ED2
    lda a:$E189,x
    lsr a
    lsr a
    clc
    adc [$C9],y
    clc
    adc [$C6],y
    clc
    adc [$C3],y
    sta a:$E1A4,x
    lda a:$E18C,x
    lsr a
    lsr a
    ldy #$3ED4
    clc
    adc [$C9],y
    clc
    adc [$C6],y
    clc
    adc [$C3],y
    sta a:$E1A7,x
    .a8
    lda #$00
    sta z:$A5
    sta z:$A7
    sta z:$A9
    lda a:$E18A,x
    sta z:$A4
    ldy #$3ED1
    lda [$C9],y
    sta z:$A6
    lda [$C6],y
    sta z:$A8
    lda [$C3],y
    rep #$20
    .a16
    and #$00FF
    clc
    adc z:$A4
    clc
    adc z:$A6
    clc
    adc z:$A8
    sta a:$E1A5,x
    sep #$20
    .a8
    lda a:$E18C,x
    sta z:$A4
    ldy #$3ED3
    lda [$C9],y
    sta z:$A6
    lda [$C6],y
    sta z:$A8
    lda [$C3],y
    rep #$20
    .a16
    and #$00FF
    clc
    adc z:$A4
    clc
    adc z:$A6
    clc
    adc z:$A8
    sta a:$E1A8,x
    ldy #$3ED7
    lda [$C9],y
    ora [$C6],y
    ora [$C3],y
    ora #$0800
    sta a:$E1AA,x
    sep #$20
    .a8
    rts

sub_C04AFF:
    .a8
    lda #$00
    xba
    txy
    phy
    .i16
    ldy #$1002
    lda [$C0],y
    ply
    and #$03
    tax
    lda f:data_C04B79,x
    clc
    adc a:$E188,y
    sta a:$E188,y
    phy
    ldy #$1001
    lda [$C0],y
    ply
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    lda f:data_C04B79,x
    clc
    adc a:$E189,y
    sta a:$E189,y
    phy
    ldy #$1001
    lda [$C0],y
    ply
    lsr a
    lsr a
    lsr a
    lsr a
    and #$03
    tax
    lda f:data_C04B79,x
    clc
    adc a:$E18A,y
    sta a:$E18A,y
    phy
    ldy #$1001
    lda [$C0],y
    ply
    lsr a
    lsr a
    and #$03
    tax
    lda f:data_C04B79,x
    clc
    adc a:$E18B,y
    sta a:$E18B,y
    phy
    ldy #$1001
    lda [$C0],y
    ply
    and #$03
    tax
    lda f:data_C04B79,x
    clc
    adc a:$E18C,y
    sta a:$E18C,y
    ldx z:$BD
    rts

data_C04B79:
    .byte $00, $01, $05, $FB

sub_C04B7D:
    .i16
    ldy #$3ED0
    lda [$C9],y
    jsr sub_C04B90
    lda [$C6],y
    jsr sub_C04B90
    lda [$C3],y
    jsr sub_C04B90
    rts

sub_C04B90:
    sta z:$A4
    .a8
    lda #$04
    sta z:$A6
    lda #$05
    sta z:$AA
    lda z:$A4
    bit a:$0040
    beq @loc_C04BA5
    lda #$FE
    sta z:$AA
@loc_C04BA5:
    lda z:$A4
    bit #$10
    beq @loc_C04BB4
    lda z:$AA
    clc
    adc a:$E188,x
    sta a:$E188,x
@loc_C04BB4:
    asl z:$A4
    inx
    dec z:$A6
    bne @loc_C04BA5
    ldx z:$BD
    rts

sub_C04BBE:
    lda a:$E190,x
    .a8
    bit #$08
    beq @loc_C04BD7
    lda a:$E189,x
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$A4
    lda a:$E189,x
    sec
    sbc z:$A4
    sta a:$E189,x
@loc_C04BD7:
    lda #$05
    sta z:$A4
@loc_C04BDB:
    lda #$63
    cmp a:$E188,x
    bcs @loc_C04BE5
    sta a:$E188,x
@loc_C04BE5:
    lda #$01
    cmp a:$E188,x
    bcc @loc_C04BEF
    sta a:$E188,x
@loc_C04BEF:
    inx
    dec z:$A4
    bne @loc_C04BDB
    ldx z:$BD
    rts

sub_C04BF7:
    rep #$10
    .i16

sub_C04BF9:
    rep #$20
    .a16
    lda #$03E7
    cmp a:$E1A8,x
    bcs @loc_C04C06
    sta a:$E1A8,x
@loc_C04C06:
    lda #$03E7
    cmp a:$E1A5,x
    bcs @loc_C04C11
    sta a:$E1A5,x
@loc_C04C11:
    sep #$20
    .a8
    lda #$63
    cmp a:$E1A4,x
    bcs @loc_C04C1D
    sta a:$E1A4,x
@loc_C04C1D:
    lda #$63
    cmp a:$E1A7,x
    bcs @loc_C04C27
    sta a:$E1A7,x
@loc_C04C27:
    rts

sub_C04C28:
    phd
    phb
    php
    jsr sub_C04518
    rep #$20
    .a16
    .i16
    ldx #$0000
    stx z:$B4
    lda #$0003
    sta z:$B2
@loc_C04C3A:
    lda #$0000
    sta a:$E1F1,x
    sta a:$E1F3,x
    sta a:$E1F5,x
    sta a:$CC78,x
    sep #$20
    .a8
    sta a:$E1E5,x
    sta a:$E19D,x
    sta a:$E175,x
    lda #$FF
    sta a:$E1E5,x
    sta a:$E1F0,x
    rep #$20
    .a16
    inc z:$B5
    inc z:$B5
    ldx z:$B4
    dec z:$B2
    bne @loc_C04C3A
    sep #$20
    .a8
    lda a:$00EE
    sta a:$CC6D
    lda a:$00EF
    sta a:$CC6E
    lda a:$00F0
    sta a:$CC6F
    ldx #$0000
    jsl sub_C04530
    ldx #$0200
    jsl sub_C04530
    ldx #$0400
    jsl sub_C04530
    ldx #$0000
    stx z:$B4
    ldy #$0003
@loc_C04C99:
    lda a:$E191,x
    bpl @loc_C04CAB
    lda #$2F
    sta a:$E1E5,x
    lda a:$E1B1,x
    ora #$08
    sta a:$E1B1,x
@loc_C04CAB:
    inc z:$B5
    inc z:$B5
    ldx z:$B4
    dey
    bne @loc_C04C99
    plp
    plb
    pld
    rtl

sub_C04CB8:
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
    lda #$7E
    pha
    plb
    ldy #$0000
    sty z:$CC
    stz z:$D1
    lda #$03
    sta z:$B0
@loc_C04CD2:
    lda #$07
    sta z:$D0
    lda a:$E1E4,y
    sta z:$AC
@loc_C04CDB:
    ldx z:$D0
    lda a:$CC54,x
    cmp #$FF
    beq @loc_C04D21
    and #$3F
    beq @loc_C04D21
    sta z:$A4
    lda z:$D0
    sta f:WRMPYA
    lda #$09
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYL
    clc
    adc z:$A4
    sta z:$A8
    sta f:WRMPYA
    lda #$0C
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
    lda f:Stats_Weapons,x
    cmp z:$AC
    beq @loc_C04D27
@loc_C04D21:
    dec z:$D0
    bpl @loc_C04CDB
    bra @loc_C04D4C
@loc_C04D27:
    ldx z:$D0
    lda z:$A8
    sta a:$E1E8,y
    sta z:$A6
    lda a:$E1FA,y
    ora #$04
    sta a:$E1FA,y
    rep #$20
    .a16
    lda a:$E190,y
    bit #$C760
    sep #$20
    .a8
    bne @loc_C04D4C
    lda z:$A6
    sta a:$E1E3,y
    sta a:$E1E8,y
@loc_C04D4C:
    inc z:$CD
    inc z:$CD
    ldy z:$CC
    dec z:$B0
    beq @loc_C04D59
    jmp @loc_C04CD2
@loc_C04D59:
    ldx #$0000
    jsl sub_C04530
    ldx #$0200
    jsl sub_C04530
    ldx #$0400
    jsl sub_C04530
    plp
    plb
    pld
    rtl

sub_C04D72:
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
    lda #$7E
    pha
    plb
    stx z:$BD
    jsr sub_C04E31
    ldx z:$BD
    sep #$20
    lda z:$BE
    lsr a
    sta z:$BA
    clc
    adc #$80
    sta a:$E180,x
    sta a:$E1E7,x
    jsr sub_C0464F
    rep #$20
    .a16
    lda a:$E184,x
    sta a:$E182,x
    lda #$0000
    sep #$20
    .a8
    lda a:$E187,x
    sta a:$E186,x
    lda #$07
    sta a:$E1FA,x
    lda z:$BA
    asl a
    tax
    rep #$20
    .a16
    lda f:data_C04E2B,x
    sta z:$B4
    tax
    ldy z:$BD
    sep #$20
    .a8
    lda #$80
    sta a:$E1FB,y
    lda f:Stub_Ui_Init,x
    sta a:$E1E0,y
    lda f:Stub_Ui_Init+1,x
    sta a:$E1E1,y
    lda f:Stub_Ui_Init+2,x
    sta a:$E1E2,y
    lda f:Stub_Dialogue_Update,x
    sta a:$E1E3,y
    sta a:$E1E8,y
    inc z:$BA
    lda f:Stub_Ui_Init,x
    beq @loc_C04DF6
    ldx z:$BA
    jsl sub_C06423
@loc_C04DF6:
    ldx z:$B4
    lda f:Stub_Ui_Init+1,x
    beq @loc_C04E04
    ldx z:$BA
    jsl sub_C06423
@loc_C04E04:
    ldx z:$B4
    lda f:Stub_Ui_Init+2,x
    beq @loc_C04E12
    ldx z:$BA
    jsl sub_C06423
@loc_C04E12:
    ldx z:$B4
    lda f:Stub_Dialogue_Update,x
    clc
    adc #$80
    ldx z:$BA
    jsl sub_C06423
    ldx z:$BD
    jsl sub_C04530
    plp
    plb
    pld
    rtl

data_C04E2B:
    .byte $BD, $57, $C1, $57, $C5, $57

sub_C04E31:
    phx
    rep #$20
    .a16
    lda #$0000
    .i16
    ldy #$0009
@loc_C04E3A:
    sta a:$E170,x
    sta a:$E182,x
    sta a:$E194,x
    sta a:$E1A6,x
    sta a:$E1B8,x
    sta a:$E1CA,x
    sta a:$E1DC,x
    sta a:$E1EE,x
    inx
    inx
    dey
    bne @loc_C04E3A
    sep #$20
    .a8
    plx
    lda #$0F
    sta a:$E1EC,x
    lda #$FF
    sta a:$E1F0,x
    sta a:$E1E5,x
    sta a:$E1FC,x
    rts

sub_C04E6B:
    jsr sub_C04E6F
    rtl

sub_C04E6F:
    rep #$20
    .a16
    lda a:$E190,x
    bit #$C57D
    sep #$20
    .a8
    bne @loc_C04EA8
    lda a:$E1E5,x
    bmi @loc_C04E81
    rts
@loc_C04E81:
    lda a:$E175,x
    bne @loc_C04EA8
    jsr sub_C038A0
    sta f:WRMPYA
    lda #$03
    sta f:WRMPYB
    lda a:$E1FB,x
    bit #$81
    bne @loc_C04E9E
    lda #$0C
    bra @loc_C04EA0
@loc_C04E9E:
    lda #$11
@loc_C04EA0:
    clc
    adc f:RDMPYH
    sta a:$E1E5,x
@loc_C04EA8:
    rts

loc_C04EA9:
    sep #$20
    .a8
    lda z:$A4
    inc a
    sta a:$E1E5,x
    lda #$02
    sta a:$E190,x
    lda #$20
    sta a:$E1B4,x
    rts

sub_C04EBC:
    rep #$20
    .a16
    lda a:$E190,x
    bit #$C578
    sep #$20
    .a8
    bne @loc_C04F1D
    lda #$01
    sta z:$AC
    lda #$0D
    sta z:$A4
    lda a:$E1FB,x
    bit #$81
    bne @loc_C04EDB
    lda #$08
    sta z:$A4
@loc_C04EDB:
    rep #$20
    .a16
    lda a:$E182,x
    beq loc_C04EA9
    lda a:$E184,x
    lsr a
    lsr a
    sta z:$A8
    cmp z:$89
    bcs @loc_C04EF1
    inc z:$A4
    asl z:$AC
@loc_C04EF1:
    lda z:$89
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    cmp #$06
    bcs @loc_C04EFE
    lda #$06
@loc_C04EFE:
    sta z:$AA
    lda z:$A4
    jsr sub_C04F6E
    lda a:$E190,x
    and #$FC
    ora z:$AC
    sta a:$E190,x
    lda a:$E1FB,x
    bpl @loc_C04F18
    lda #$01
    bra @loc_C04F1A
@loc_C04F18:
    lda z:$AA
@loc_C04F1A:
    sta a:$E1B4,x
@loc_C04F1D:
    rts

sub_C04F1E:
    rep #$20
    .a16
    lda a:$E190,x
    bit #$C578
    sep #$20
    .a8
    bne @loc_C04F4E
    lda #$08
    sta z:$A4
    lda a:$E1FB,x
    bit #$81
    beq @loc_C04F39
    lda #$0D
    sta z:$A4
@loc_C04F39:
    lda a:$E187,x
    lsr a
    lsr a
    cmp z:$89
    bcs @loc_C04F44
    inc z:$A4
@loc_C04F44:
    lda z:$A4
    jsr sub_C04F6E
    lda #$03
    sta a:$E1B4,x
@loc_C04F4E:
    rts

sub_C04F4F:
    rep #$20
    .a16
    lda a:$E190,x
    bit #$C578
    sep #$20
    .a8
    bne @loc_C04F67
    lda a:$E1FB,x
    bit #$81
    bne @loc_C04F68
    lda #$12
    jsr sub_C04F6E
@loc_C04F67:
    rts
@loc_C04F68:
    lda #$2B
    jsr sub_C04F6E
    rts

sub_C04F6E:
    pha
    lda a:$E175,x
    beq @loc_C04F76
    pla
    rts
@loc_C04F76:
    pla
    sta a:$E1E5,x
    rts

sub_C04F7B:
    lda a:$E191,x
    .a8
    bit #$04
    bne @loc_C04F8C
    ldy a:$E182,x
    beq @loc_C04F8C
    lda a:$E059,x
    bne @loc_C04F90
@loc_C04F8C:
    stz a:$E059,x
    rtl
@loc_C04F90:
    sta z:$92
    stz a:$E059,x
    jsr sub_C04FED
    lda #$02
    sta z:$93
    stz z:$83
@loc_C04F9E:
    lsr z:$92
    bcs @loc_C04FA9
    dec z:$93
    bpl @loc_C04F9E
    jmp @loc_C04FE8
@loc_C04FA9:
    lda #$05
    sta z:$A4
    lda a:$E1FB,x
    bmi @loc_C04FB6
    lda #$02
    sta z:$A4
@loc_C04FB6:
    lda z:$A4
    sec
    sbc z:$93
    sta z:$82
    asl a
    sta z:$84
    ldy z:$83
    rep #$20
    .a16
    lda a:$E182,y
    sep #$20
    .a8
    beq @loc_C04FE4
    jsr sub_C0505B
    bcc @loc_C04FE0
    lda z:$82
    sta a:$E1F0,x
    jsr sub_C050CA
    jsr sub_C0514B
    jsr sub_C05119
    bra @loc_C04FE4
@loc_C04FE0:
    jsl sub_C04E6B
@loc_C04FE4:
    dec z:$93
    bpl @loc_C04F9E
@loc_C04FE8:
    jsl sub_C8E301
    rtl

sub_C04FED:
    lda a:$E1A4,x
    sta z:$8E
    lsr a
    lsr a
    sta z:$A6
    lda a:$E1B0,x
    .a8
    bit #$04
    beq @loc_C05006
    lda z:$8E
    clc
    adc z:$A6
    sta z:$8E
    bra @loc_C05011
@loc_C05006:
    bit #$08
    beq @loc_C05011
    lda z:$8E
    sec
    sbc z:$A6
    sta z:$8E
@loc_C05011:
    lda #$63
    cmp z:$8E
    bcs @loc_C05019
    sta z:$8E
@loc_C05019:
    rep #$20
    .a16
    lda a:$E1A5,x
    sta z:$87
    lsr a
    lsr a
    sta z:$AE
    lda a:$E1B0,x
    bit #$0001
    beq @loc_C05035
    lda z:$87
    clc
    adc z:$AE
    sta z:$87
    bra @loc_C05041
@loc_C05035:
    bit #$0002
    beq @loc_C05041
    lda z:$87
    sec
    sbc z:$AE
    sta z:$87
@loc_C05041:
    lda a:$E191,x
    bit #$0002
    beq @loc_C0504F
    lda z:$87
    lsr a
    lsr a
    sta z:$87
@loc_C0504F:
    lda #$03E7
    cmp z:$87
    bcs @loc_C05058
    sta z:$87
@loc_C05058:
    sep #$20
    .a8
    rts

sub_C0505B:
    lda a:$E197,y
    sta z:$8D
    lda a:$E190,y
    .a8
    bit #$04
    beq @loc_C05076
    lda z:$8D
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$A4
    lda z:$8D
    sec
    sbc z:$A4
    sta z:$8D
@loc_C05076:
    lsr a
    lsr a
    sta z:$A6
    lda a:$E1B0,y
    bit #$10
    beq @loc_C0508A
    lda z:$8D
    clc
    adc z:$A6
    sta z:$8D
    bra @loc_C05095
@loc_C0508A:
    bit #$20
    beq @loc_C05095
    lda z:$8D
    sec
    sbc z:$A6
    sta z:$8D
@loc_C05095:
    lda #$63
    cmp z:$8D
    bcs @loc_C0509D
    sta z:$8D
@loc_C0509D:
    lda a:$E1ED,y
    beq @loc_C050A7
    lda z:$8D
    lsr a
    sta z:$8D
@loc_C050A7:
    jsl sub_C0389C
    sta f:WRMPYA
    lda z:$8E
    lsr a
    sta f:WRMPYB
    sta z:$A4
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    clc
    adc z:$A4
    sta z:$A4
    lda z:$8D
    cmp z:$A4
    rts

sub_C050CA:
    rep #$20
    .a16
    lda a:$E194,x
    bit a:$E1A2,x
    beq @loc_C050DC
    sep #$20
    .a8
    lda #$01
    sta z:$8F
    bra @loc_C050EF
@loc_C050DC:
    bit a:$E1A0,x
    beq @loc_C050E9
    sep #$20
    lda #$04
    sta z:$8F
    bra @loc_C050EF
@loc_C050E9:
    sep #$20
    lda #$02
    sta z:$8F
@loc_C050EF:
    lda a:$E19D,y
    beq @loc_C05118
    dec a
    sta a:$E19D,y
    beq @loc_C050FB
    rts
@loc_C050FB:
    lda a:$E1AE,y
    and #$F0
    sta a:$E1AE,y
    phy
    phx
    tyx
    jsl sub_C04530
    jsl sub_C058B9
    plx
    ply
    lda a:$E1FA,y
    ora #$04
    sta a:$E1FA,y
@loc_C05118:
    rts

sub_C05119:
    lda a:$E190,x
    .a8
    bit #$10
    beq @loc_C05125
    and #$EF
    sta a:$E190,x
@loc_C05125:
    rep #$20
    .a16
    lda a:$E199,y
    bit a:$E1AA,x
    bne @loc_C05148
    sep #$20
    .a8
    lda #$64
    jsl sub_C03884
    cmp a:$E1F7,y
    bcs @loc_C05148
    rep #$20
    .a16
    lda a:$E1F1,x
    beq @loc_C05148
    lda a:$E199,y
    sta z:$9A
@loc_C05148:
    sep #$20
    .a8
    rts

sub_C0514B:
    lda a:$E1BF,x
    sta z:$90
    lda z:$82
    sta a:$E1EC,x
    rep #$20
    .a16
    lda z:$87
    sta z:$94
    sep #$20
    .a8
    jsr sub_C051E7
    jsr sub_C052E7
    jsr sub_C0532C
    jsr sub_C0541B
    rep #$20
    .a16
    lda z:$89
    sec
    sbc z:$94
    beq @loc_C05174
    bpl @loc_C0519A
@loc_C05174:
    sep #$20
    .a8
    jsl sub_C04E6B
    lda a:$E1FB,x
    bpl @loc_C05180
    rts
@loc_C05180:
    rep #$20
    .a16
    lda a:$E1F1,x
    sep #$20
    .a8
    bne @loc_C05199
    lda a:$E175,x
    bne @loc_C05199
    stz a:$E17B,x
    stz a:$E17C,x
    lda #$D0
    sta a:$E175,x
@loc_C05199:
    rts
@loc_C0519A:
    sta z:$89
    lda a:$E195,y
    .a16
    bit #$0040
    beq @loc_C051DB
    lda a:$E192,x
    bit #$0020
    bne @loc_C051C0
    lda z:$89
    clc
    adc a:$E1F1,x
    sta a:$E1F1,x
    lda z:$89
    clc
    adc a:$E1F3,y
    sta a:$E1F3,y
    bra @loc_C051E4
@loc_C051C0:
    lda z:$89
    clc
    adc a:$E1F1,y
    sta a:$E1F1,y
    lda z:$89
    clc
    adc a:$E1F3,x
    sta a:$E1F3,x
    sep #$20
    .a8
    lda z:$82
    sta a:$E1EC,y
    bra @loc_C051E4
@loc_C051DB:
    lda z:$89
    clc
    adc a:$E1F1,x
    sta a:$E1F1,x
@loc_C051E4:
    sep #$20
    rts

sub_C051E7:
    lda z:$82
    bne @loc_C051F7
    lda a:$CC76
    beq @loc_C051F7
    clc
    adc a:$E19B,y
    sta a:$E19B,y
@loc_C051F7:
    lda a:$E198,y
    sta z:$D4
    stz z:$D5
    sep #$20
    .a8
    lda a:$E19B,y
    asl a
    sta z:$9D
    clc
    adc #$04
    sta z:$D0
    jsr sub_C054B6
    rep #$20
    .a16
    lda z:$CC
    lsr a
    lsr a
    sta z:$89
    sta f:WRDIVL
    lsr a
    lsr a
    sta z:$AE
    lda a:$E1B0,y
    bit #$0080
    beq @loc_C0522F
    lda z:$89
    sec
    sbc z:$AE
    sta z:$89
    bra @loc_C0523B
@loc_C0522F:
    bit #$0040
    beq @loc_C0523B
    lda z:$89
    clc
    adc z:$AE
    sta z:$89
@loc_C0523B:
    sep #$20
    .a8
    lda a:$E1AE,y
    and #$0F
    beq @loc_C05261
    sta z:$A4
    lda #$0A
    sec
    sbc z:$A4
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
    clc
    adc z:$89
    sta z:$89
@loc_C05261:
    rep #$20
    lda z:$8F
    and #$00FF
    sta z:$A4
    lda #$0000
@loc_C0526D:
    clc
    adc z:$89
    dec z:$A4
    bne @loc_C0526D
    lsr a
    cmp #$03E7
    bcc @loc_C0527D
    lda #$03E7
@loc_C0527D:
    sta z:$89
    lda a:$E191,y
    bit #$0002
    beq @loc_C0528C
    lda #$0001
    sta z:$89
@loc_C0528C:
    sep #$20
    .a8
    lda #$65
    jsl sub_C03884
    cmp z:$8D
    bcs @loc_C052C5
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
    bra @loc_C052D8
@loc_C052C5:
    lda z:$8D
    sta z:$A6
    rep #$20
    lda z:$89
    sta z:$A8
    sep #$20
    .a8
    jsr sub_C0543B
    rep #$20
    .a16
    lda z:$A4
@loc_C052D8:
    cmp #$03E7
    bcc @loc_C052E0
    lda #$03E7
@loc_C052E0:
    sta z:$89
    sta z:$96
    sep #$20
    .a8
    rts

sub_C052E7:
    .a8
    lda #$64
    jsl sub_C03884
    cmp z:$8E
    rep #$20
    .a16
    bcs @loc_C05309
    lda z:$94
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
    adc z:$94
    bra @loc_C0531F
@loc_C05309:
    lda z:$94
    sta z:$A8
    lsr a
    lsr a
    clc
    adc z:$A8
    sep #$20
    .a8
    lda z:$8E
    sta z:$A6
    jsr sub_C0543B
    rep #$20
    .a16
    lda z:$A4
@loc_C0531F:
    cmp #$03E7
    bcc @loc_C05327
    lda #$03E7
@loc_C05327:
    sta z:$94
    sep #$20
    .a8
    rts

sub_C0532C:
    lda a:$E1AE,y
    .a8
    bit #$F0
    bne @loc_C0536A
    lda a:$E1ED,y
    bne @loc_C05381
    lda a:$E196,y
    sta z:$A4
    lda a:$E190,x
    bit #$10
    beq @loc_C05346
    asl z:$A4
@loc_C05346:
    lda a:$E1FB,y
    bpl @loc_C05361
    lda z:$82
    cmp #$01
    bne @loc_C0535A
    lda z:$A4
    clc
    adc #$0A
    sta z:$A4
    bra @loc_C05361
@loc_C0535A:
    lda z:$A4
    clc
    adc #$05
    sta z:$A4
@loc_C05361:
    jsl sub_C0389C
    cmp z:$A4
    bcc @loc_C05372
    rts
@loc_C0536A:
    sec
    sbc #$10
    sta a:$E1AE,y
    bra @loc_C05372
@loc_C05372:
    jsl sub_C05990
    ldx z:$85
    ldy z:$83
    rep #$20
    .a16
    asl z:$89
    sep #$20
    .a8
    rts
@loc_C05381:
    rep #$20
    .a16
    lsr z:$89
    stz z:$CC
    stz z:$D8
    sep #$20
    .a8
    stz z:$CE
    stz z:$DA
    lda a:$E189,y
    sta z:$AC
    lda #$63
    sec
    sbc z:$AC
    lsr a
    clc
    adc #$50
    sta z:$AC
    lda a:$E1ED,y
    sta z:$A8
    lda z:$AC
    sec
    sbc z:$A8
    sta f:WRMPYA
    lda z:$89
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    sta z:$CC
    sep #$20
    .a8
    lda z:$8A
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    clc
    adc z:$CD
    sta z:$CD
    sta f:WRDIVL
    sep #$20
    .a8
    lda z:$AC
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
    sta z:$D9
    sep #$20
    .a8
    lda f:RDMPYL
    xba
    lda z:$CC
    rep #$20
    .a16
    sta f:WRDIVL
    sep #$20
    .a8
    lda z:$AC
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
    clc
    adc z:$D8
    sta z:$89
    sep #$20
    .a8
    rts

sub_C0541B:
    lda a:$E1B1,x
    .a8
    bit #$10
    beq @loc_C05436
    rep #$20
    .a16
    lda z:$90
    and #$00FF
    sta z:$A4
    lda z:$89
    sec
    sbc z:$A4
    sta z:$89
    stz z:$94
    sep #$20
    .a8
@loc_C05436:
    rts

sub_C05437:
    jsr sub_C0543B
    rtl

sub_C0543B:
    stz z:$CE
    lda z:$A6
    sta f:WRMPYA
    lda z:$A8
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    sta z:$CC
    sep #$20
    .a8
    lda z:$A9
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    clc
    adc z:$CD
    sta z:$CD
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$64
    sta f:WRDIVB
    stz z:$D0
    nop
    nop
    nop
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDDIVL
    sta z:$D1
    sep #$20
    .a8
    lda f:RDMPYL
    xba
    lda z:$CC
    rep #$20
    .a16
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$64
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
    clc
    adc z:$D0
    sta z:$A4
    sep #$20
    .a8
    rts

sub_C054B2:
    jsr sub_C054B6
    rtl

sub_C054B6:
    lda z:$D0
    sta f:WRMPYA
    lda z:$D4
    sta f:WRMPYB
    rep #$20
    .a16
    stz z:$CD
    nop
    nop
    lda f:RDMPYL
    sta z:$CC
    sep #$20
    .a8
    lda z:$D5
    sta f:WRMPYB
    rep #$20
    .a16
    nop
    nop
    nop
    lda f:RDMPYL
    clc
    adc z:$CD
    sta z:$CD
    sep #$20
    .a8
    rts

sub_C054E7:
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
    and #$000F
    sta z:$AC
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    lda #$10
    sta a:$E1F8,x
    lda z:$80
    ora #$40
    sta z:$80
    lda z:$AC
    asl a
    txy
    stz a:$E1F1,x
    stz a:$E1F2,x
    stz a:$E059,x
    tax
    asl a
    asl a
    asl a
    jmp (.loword(data_C0551C),x)

data_C0551C:
    .addr .loword(sub_C05536)
    .addr .loword(sub_C05536)
    .addr .loword(sub_C05550)
    .addr .loword(sub_C0555A)
    .addr .loword(sub_C05573)
    .addr .loword(sub_C05593)
    .addr .loword(sub_C0554C)
    .addr .loword(sub_C0554C)
    .addr .loword(sub_C055B2)
    .addr .loword(sub_C055CA)
    .addr .loword(sub_C055E1)
    .addr .loword(sub_C0554C)
    .addr .loword(sub_C0554C)

sub_C05536:
    tax
    rep #$20
    .a16
    lda a:$E182,y
    beq sub_C0554C
    lda f:data_D04152,x
    and #$00FF
    clc
    adc a:$E1F3,y
    sta a:$E1F3,y

sub_C0554C:
    plp
    plb
    pld
    rtl

sub_C05550:
    rep #$20
    .a16
    lda a:$E184,y
    sta a:$E1F3,y
    bra sub_C0554C

sub_C0555A:
    rep #$20
    .a16
    tax
    lda a:$E182,y
    beq sub_C0554C
    sep #$20
    .a8
    lda f:data_D04152,x
    and #$FF
    clc
    adc a:$E1F6,y
    sta a:$E1F6,y
    bra sub_C0554C

sub_C05573:
    .a8
    lda #$01
    sta a:$E1B2,y
    sta a:$E1B3,y
    sta a:$E1B4,y
    sta a:$E1B5,y
    sta a:$E1B6,y
    lda #$00
    sta a:$E190,y
    lda a:$E191,y
    and #$80
    sta a:$E191,y

loc_C05591:
    bra sub_C0554C

sub_C05593:
    lda a:$E191,y
    .a8
    and #$7F
    sta a:$E191,y
    rep #$20
    .a16
    lda a:$E184,y
    sta a:$E1F3,y
    sta a:$E182,y
    lda #$0000
    sta a:$E1F1,y
    sta a:$E1F5,y
    jmp sub_C0554C

sub_C055B2:
    .a8
    lda #$10
    eor a:$E191,y
    sta a:$E191,y
    lda a:$E191,y
    bit #$10
    beq loc_C05591
    lda #$FF
    sta a:$E1B5,y
    plp
    plb
    pld
    rtl

sub_C055CA:
    .a8
    lda #$02
    eor a:$E191,y
    sta a:$E191,y
    lda a:$E191,y
    bit #$02
    beq loc_C05591
    lda #$FF
    sta a:$E1B5,y
    jmp sub_C0554C

sub_C055E1:
    .a8
    lda #$04
    ora a:$E191,y
    sta a:$E191,y
    jmp sub_C0554C

sub_C055EC:
    phd
    phb
    php
    sep #$20
    .a8
    pha
    rep #$20
    .a16
    lda #$0300
    tcd
    txa
    and #$1FFF
    tay
    sty z:$83
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    ldx z:$83
    pla
    sta z:$B2
    bpl @loc_C0560F
    jmp @loc_C05719
@loc_C0560F:
    sta f:WRMPYA
    lda #$1D
    sta f:WRMPYB
    jsr sub_C04E31
    rep #$20
    .a16
    ldy z:$83
    lda f:RDMPYL
    tax
    lda f:data_D01C01,x
    sta a:$E182,y
    sta a:$E184,y
    lda f:data_D01C0E,x
    sta a:$E192,y
    lda f:data_D01C09,x
    sta a:$E1A5,y
    lda f:data_D01C0C,x
    sta a:$E1A8,y
    lda f:data_D01C14,x
    sta a:$E1AA,y
    lda f:data_D01C17,x
    sta a:$E1E8,y
    lda f:data_D01C04,x
    sta a:$E188,y
    lda f:data_D01C06,x
    sta a:$E18B,y
    lda f:data_D01C10,x
    sta a:$E18D,y
    lda f:data_D01C1B,x
    sta a:$E1C8,y
    sep #$20
    .a8
    lda z:$B2
    sta a:$E180,y
    sta a:$E1E7,y
    lda f:Stats_Monsters,x
    sta a:$E181,y
    lda f:data_D01C03,x
    sta a:$E186,y
    sta a:$E187,y
    lda f:data_D01C08,x
    sta a:$E1A4,y
    lda f:data_D01C0B,x
    sta a:$E1A7,y
    lda f:data_D01C19,x
    sta a:$E1CA,y
    sta z:$A4
    and #$01
    sta a:$E1B1,y
    lda z:$A4
    and #$80
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora a:$E1B1,y
    sta a:$E1B1,y
    lda z:$A4
    and #$40
    lsr a
    lsr a
    lsr a
    lsr a
    ora a:$E1B1,y
    sta a:$E1B1,y
    lda f:data_D01C1A,x
    and #$0F
    sta a:$E1C4,y
    lda f:data_D01C1A,x
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:$E1C0,y
    lda a:$E1E8,y
    sta a:$E1E3,y
    ldx z:$83
    jsl sub_C0457C
    lda a:$E1E7,x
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
    ldy z:$83
    lda f:Stats_MonsterDrops,x
    sta a:$E1CE,y
    ldx z:$83
    lda a:$E1FB,x
    bit #$01
    bne @loc_C05712
@loc_C0570E:
    plp
    plb
    pld
    rtl
@loc_C05712:
    lda #$D2
    sta a:$E033,x
    bra @loc_C0570E
@loc_C05719:
    sta a:$E180,y
    sta a:$E1E7,y
    rep #$20
    .a16
    stz a:$E190,x
    stz a:$E1EE,x
    stz a:$E19E,x
    sep #$20
    .a8
    stz a:$E1E3,x
    stz a:$E1E9,x
    stz a:$E1E8,x
    stz a:$E1FB,x
    lda #$07
    sta a:$E1FA,x
    jsl sub_C04530
    plp
    plb
    pld
    rtl

sub_C05745:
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
    lda #$7E
    pha
    plb
    ldx #$CC00
    lda #$FF
    ldy #$0024
@loc_C0575C:
    sta a:$0000,x
    inx
    dey
    bne @loc_C0575C
    lda #$FF
    ldy #$0038
@loc_C05768:
    sta a:$0000,x
    inx
    dey
    bne @loc_C05768
    lda #$FE
    sta a:$CC2F
    sta a:$CC3B
    sta a:$CC47
    rep #$20
    .a16
    lda f:data_C057B3
    sta a:$CC6A
    lda f:data_C057B5
    sta a:$CFFC
    lda f:data_C057B7
    sta a:$CC73
    sep #$20
    .a8
    lda f:data_C057B9
    sta a:$CC75
    lda f:data_C057BA
    sta a:$CC7A
    lda f:data_C057BB
    sta a:$CC7B
    lda f:data_C057BC
    sta a:$CC7C
    plp
    plb
    pld
    rtl

data_C057B3:
    .incbin "rom/C057B3.bin", $0, $2

data_C057B5:
    .incbin "rom/C057B3.bin", $2, $2

data_C057B7:
    .incbin "rom/C057B3.bin", $4, $2

data_C057B9:
    .incbin "rom/C057B3.bin", $6, $1

data_C057BA:
    .incbin "rom/C057B3.bin", $7, $1

data_C057BB:
    .incbin "rom/C057B3.bin", $8, $1

data_C057BC:
    .incbin "rom/C057B3.bin", $9, $D
