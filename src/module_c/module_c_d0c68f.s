; module_c/module_c_d0c68f.s
; D0:C68F-D0:D66F
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export sub_D0C800, sub_D0C83F, sub_D0C856, sub_D0C8FB, sub_D0CB1F, sub_D0CBF6, sub_D0CD27
.export sub_D0CD2A, sub_D0CD6D, sub_D0CDF9, sub_D0CE5D, sub_D0CEF8, sub_D0CF00, sub_D0CF08
.export sub_D0CF10, sub_D0CF18, sub_D0CF20, sub_D0CF28, sub_D0CF30, sub_D0CF38, sub_D0CF40
.export sub_D0CF48, sub_D0D0B0, sub_D0D0DA, sub_D0D1FB, sub_D0D275, sub_D0D397, sub_D0D530
.export sub_D0D576, sub_D0D599, sub_D0D5A0, sub_D0D5B5, sub_D0D5C1

    .incbin "rom/D0C68F.bin"

sub_D0C800:
    rep #$30
    .a16
    .i16
    lda a:$1809
    and #$00FF
    sec
    sbc #$0004
    beq @loc_D0C821
    dec a
    beq @loc_D0C82B
    dec a
    beq @loc_D0C835
    dec a
    beq @loc_D0C82B
    ldx #$0054
    ldy #$0063
    lda #$0000
    rtl
@loc_D0C821:
    ldx #$0024
    ldy #$0060
    lda #$0000
    rtl
@loc_D0C82B:
    ldx #$0030
    ldy #$0061
    lda #$0015
    rtl
@loc_D0C835:
    ldx #$003C
    ldy #$0062
    lda #$002A
    rtl

sub_D0C83F:
    rep #$30
    .a16
    .i16
    ldx #$082D
    sep #$20
    .a8
    lda #$E8
@loc_D0C848:
    sta z:$00,x
    inx
    inx
    inx
    inx
    cpx #$0878
    bcc @loc_D0C848
    rep #$30
    .a16
    rtl

sub_D0C856:
    php
    phb
    phd
    jsl sub_C064A4
    rep #$30
    .a16
    .i16
    stx a:$180C
    jsr sub_D0C86C
    jsr sub_D0C8A3
    pld
    plb
    plp
    rtl

sub_D0C86C:
    sep #$20
    .a8
    .i16
    ldy #$18C0
    ldx #$1880
    lda #$0C
@loc_D0C876:
    pha
    phx
    lda a:$0000,y
    iny
    cmp #$FF
    bne @loc_D0C887
    rep #$20
    .a16
    lda #$FFFF
    bra @loc_D0C897
@loc_D0C887:
    rep #$20
    and #$00FF
    asl a
    clc
    adc f:data_D8FD62
    tax
    lda f:data_D8FD60,x
@loc_D0C897:
    plx
    sta z:$00,x
    inx
    inx
    sep #$20
    .a8
    pla
    dec a
    bne @loc_D0C876
    rts

sub_D0C8A3:
    sep #$20
    .a8
    lda #$FB
    sta a:$1810
    .i16
    ldx #$1880
    lda #$0C
@loc_D0C8AF:
    pha
    jsr sub_D0C979
    sep #$20
    pla
    cmp #$05
    bne @loc_D0C8CA
    pha
    rep #$20
    .a16
    lda a:$180C
    clc
    adc #$0100
    sta a:$180C
    sep #$20
    .a8
    pla
@loc_D0C8CA:
    dec a
    bne @loc_D0C8AF
    jsl sub_D0CB11
    rep #$20
    .a16
    sep #$10
    .i8
    ldx #$C0
    stx a:CGADD
    ldx #$00
    stx a:DMAP5
    ldx #$22
    stx a:BBAD5
    lda #$0780
    sta a:A1TL5
    ldx #$00
    stx a:A1B5
    lda #$0080
    sta a:DASL5
    ldx #$20
    stx a:MDMAEN
    rts

sub_D0C8FB:
    rep #$10
    .i16
    sep #$20
    .a8
    lda #$FB
    sta a:$1810
    ldx #$1880
    jsr sub_D0C90B
    rtl

sub_D0C90B:
    lda a:$1803
    bpl loc_D0C94B
    rep #$20
    .a16
    lda #$6E00
    sta a:$180C
    jsr sub_D0C91E
    jsr sub_D0C91E

sub_D0C91E:
    rep #$20
    .a16
    jsr sub_D0C979
    lda a:$180C
    pha
    clc
    adc #$01E0
    sta a:$180C
    phx
    dex
    dex
    lda z:$00,x
    cmp #$FFFF
    beq @loc_D0C945
    lda z:$20,x
    and #$FF00
    beq @loc_D0C945
    lda z:$00,x
    inc a
    jsr sub_D0C986
@loc_D0C945:
    plx
    pla
    sta a:$180C
    rts

loc_D0C94B:
    rep #$20
    .a16
    lda #$6E00
    jsr sub_D0C976
    jsr sub_D0C979
    jsr sub_D0C979
    jsr sub_D0C979
    jsr sub_D0C979
    jsr sub_D0C979
    jsr sub_D0C979
    jsr sub_D0C979
    lda #$7000
    jsr sub_D0C976
    jsr sub_D0C979
    jsr sub_D0C979
    bra sub_D0C979

sub_D0C976:
    sta a:$180C

sub_D0C979:
    jsr sub_D0C9FC
    sep #$20
    .a8
    lda z:$00,x
    cmp #$FF
    bne sub_D0C986
    lda #$00

sub_D0C986:
    phx
    jsr sub_D0CA6E
    sep #$20
    .a8
    lda a:$19F0
    cmp #$C0
    beq @loc_D0C998
@loc_D0C993:
    lda a:HVBJOY
    bpl @loc_D0C993
@loc_D0C998:
    rep #$20
    .a16
    sep #$10
    .i8
    lda a:$180C
    sta a:VMADDL
    ldx #$01
    stx a:DMAP5
    ldx #$18
    stx a:BBAD5
    lda #$1900
    sta a:A1TL5
    ldx #$00
    stx a:A1B5
    lda #$0040
    sta a:DASL5
    ldx #$20
    stx a:MDMAEN
    lda a:$180C
    clc
    adc #$0100
    sta a:VMADDL
    ldx #$01
    stx a:DMAP5
    ldx #$18
    stx a:BBAD5
    lda #$1940
    sta a:A1TL5
    ldx #$00
    stx a:A1B5
    lda #$0040
    sta a:DASL5
    ldx #$20
    stx a:MDMAEN
    rep #$30
    .i16
    lda a:$180C
    clc
    adc #$0020
    sta a:$180C
    plx
    inx
    inx
    rts

sub_D0C9FC:
    sep #$20
    .a8
    lda a:$1810
    clc
    adc #$05
    cmp #$0F
    bcc @loc_D0CA0A
    lda #$00
@loc_D0CA0A:
    sta a:$1810
    rep #$30
    .a16
    .i16
    rts
    .incbin "rom/D0CA10.bin"

sub_D0CA6E:
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    pha
    asl a
    clc
    adc $01,s
    tax
    pla
    ldy #$1900
    jsr sub_D0CA8B
    jsr sub_D0CA8B
    jsr sub_D0CA8B

sub_D0CA8B:
    rep #$30
    .a16
    .i16
    phx
    sep #$20
    .a8
    phy
    ldy #$18C0
    lda #$08
@loc_D0CA96:
    pha
    lda f:Gfx_MenuIcons,x
    sta a:$0000,y
    inx
    lda f:Gfx_MenuIcons,x
    sta a:$0001,y
    inx
    lda f:Gfx_MenuIcons,x
    sta a:$0010,y
    inx
    iny
    iny
    pla
    dec a
    bne @loc_D0CA96
    ply
    jsr sub_D0CAD6
    rep #$30
    .a16
    ldx #$18E0
    lda #$0010
@loc_D0CAC1:
    pha
    lda z:$00,x
    sta a:$0000,y
    inx
    inx
    iny
    iny
    pla
    dec a
    bne @loc_D0CAC1
    pla
    clc
    adc #$0018
    tax
    rts

sub_D0CAD6:
    sep #$20
    .a8
    .i16
    ldx #$18C0
    lda #$08
@loc_D0CADD:
    pha
    lda #$08
@loc_D0CAE0:
    pha
    lda #$00
    clc
    rol a
    asl z:$10,x
    rol a
    asl z:$01,x
    rol a
    asl z:$00,x
    rol a
    cmp #$07
    bne @loc_D0CAF6
    lda #$00
    bra @loc_D0CAFA
@loc_D0CAF6:
    clc
    adc a:$1810
@loc_D0CAFA:
    lsr a
    rol z:$20,x
    lsr a
    rol z:$21,x
    lsr a
    rol z:$30,x
    lsr a
    rol z:$31,x
    pla
    dec a
    bne @loc_D0CAE0
    inx
    inx
    pla
    dec a
    bne @loc_D0CADD
    rts

sub_D0CB11:
    sep #$20
    .a8
    lda #$0C
    sta a:$180B
    jsr sub_D0D308
    rep #$30
    .a16
    .i16
    bra loc_D0CB2C

sub_D0CB1F:
    rep #$30
    .a16
    .i16
    ldx #$0702
    lda a:$1802
    and #$0001
    beq loc_D0CB2F

loc_D0CB2C:
    .i16
    ldx #$0782

loc_D0CB2F:
    txa
    sta a:$1822
    .i16
    ldy #$0000
    lda a:$180B
    .a16
    and #$00FF
@loc_D0CB3C:
    pha
    tya
    asl a
    clc
    adc #$1880
    tax
    clc
    adc #$0020
    sta a:$1820
    lda z:$00,x
    cmp #$FFFF
    beq @loc_D0CB76
    xba
    and #$00FF
    pha
    asl a
    asl a
    clc
    adc $01,s
    asl a
    tax
    pla
    rep #$20
    cpy #$0003
    beq @loc_D0CB70
    cpy #$0006
    beq @loc_D0CB70
    cpy #$0009
    bne @loc_D0CB76
@loc_D0CB70:
    lda #$0000
    jsr sub_D0CBBF
@loc_D0CB76:
    phx
    ldx a:$1820
    lda z:$00,x
    and #$4000
    beq @loc_D0CB86
    lda #$0000
    sta $01,s
@loc_D0CB86:
    plx
    jsr sub_D0CBA2
    jsr sub_D0CBA2
    jsr sub_D0CBA2
    jsr sub_D0CBA2
    jsr sub_D0CBA2
    iny
    pla
    dec a
    bne @loc_D0CB3C
    jsr sub_D0CDA9
    jsr sub_D0CBD6
    rtl

sub_D0CBA2:
    lda f:data_D2C900,x
    phx
    pha
    ldx a:$1820
    lda z:$00,x
    .a16
    and #$4000
    beq @loc_D0CBBB
    lda $03,s
    tax
    lda f:data_D0CBCC,x
    sta $01,s
@loc_D0CBBB:
    pla
    plx
    inx
    inx

sub_D0CBBF:
    phx
    ldx a:$1822
    sta z:$00,x
    inx
    inx
    stx a:$1822
    plx
    rts

data_D0CBCC:
    .byte $94, $52, $10, $42, $AD, $35, $4A, $29, $84, $10

sub_D0CBD6:
    rep #$20
    .a16
    stz a:$1810
    stz a:$1820
    jsr sub_D0CD18
    tay
    .i16
    ldx #$0000
@loc_D0CBE5:
    lda a:$0000,y
    sta f:$7E8100,x
    inx
    inx
    iny
    iny
    cpx #$0080
    bcc @loc_D0CBE5
    rts

sub_D0CBF6:
    rep #$30
    .a16
    .i16
    lda a:$1809
    and #$00FF
    dec a
    bne @loc_D0CC10
    lda a:$1803
    and #$0080
    beq @loc_D0CC0D
    jsr sub_D0CC79
    rtl
@loc_D0CC0D:
    jsr sub_D0CC11
@loc_D0CC10:
    rtl

sub_D0CC11:
    sep #$20
    .a8
    lda a:$1837
    inc a
    cmp #$03
    bcc @loc_D0CC1D
    lda #$00
@loc_D0CC1D:
    sta a:$1837
    rep #$20
    .a16
    bne loc_D0CC78
    lda a:$1820
    inc a
    cmp #$000A
    bcc @loc_D0CC30
    lda #$0000
@loc_D0CC30:
    sta a:$1820
    asl a
    tax
    lda f:data_D9FEF4,x
    sta a:$1810
    .i16
    ldx #$8100
    lda #$0003
@loc_D0CC42:
    pha
    inx
    inx
    lda a:$1810
    sta f:$7E0000,x
    sta f:$7E000A,x
    sta f:$7E0014,x
    txa
    clc
    adc #$001E
    tax
    pla
    dec a
    bne @loc_D0CC42
    jsr sub_D0CD18
    tay
    ldx #$0000
@loc_D0CC65:
    lda f:$7E8100,x
    sta a:$0000,y
    inx
    inx
    iny
    iny
    cpx #$0080
    bcc @loc_D0CC65
    jsr sub_D0CDA9

loc_D0CC78:
    rts

sub_D0CC79:
    sep #$20
    .a8
    lda a:$1838
    inc a
    cmp #$0C
    bcc @loc_D0CC97
    rep #$20
    .a16
    .i16
    ldx #$0000
    lda a:$1822
    bne @loc_D0CC90
    ldx #$0020
@loc_D0CC90:
    stx a:$1822
    sep #$20
    .a8
    lda #$00
@loc_D0CC97:
    sta a:$1838
    lda a:$1837
    inc a
    cmp #$06
    bcc @loc_D0CCA4
    lda #$00
@loc_D0CCA4:
    sta a:$1837
    rep #$20
    .a16
    bne loc_D0CC78
    lda #$0000
    ldx #$8102
    jsr sub_D0CCD6
    jsr sub_D0CCD6
    jsr sub_D0CCD6
    jsr sub_D0CD18
    rep #$20
    tay
    ldx #$0000
@loc_D0CCC3:
    lda f:$7E8100,x
    sta a:$0000,y
    inx
    inx
    iny
    iny
    cpx #$0020
    bcc @loc_D0CCC3
    jmp sub_D0CDA9

sub_D0CCD6:
    pha
    phx
    phx
    tax
    lda a:$18A1,x
    plx
    .a16
    and #$0080
    bne @loc_D0CD0D
    lda f:$7E0000,x
    pha
    lda f:$7E0002,x
    sta f:$7E0000,x
    lda f:$7E0004,x
    sta f:$7E0002,x
    lda f:$7E0006,x
    sta f:$7E0004,x
    lda f:$7E0008,x
    sta f:$7E0006,x
    pla
    sta f:$7E0008,x
@loc_D0CD0D:
    plx
    txa
    clc
    adc #$000A
    tax
    pla
    inc a
    inc a
    rts

sub_D0CD18:
    rep #$20
    .a16
    lda a:$1802
    xba
    and #$0100
    lsr a
    clc
    adc #$0700
    rts

sub_D0CD27:
    jsr sub_D0CD8E

sub_D0CD2A:
    jsr sub_D0CD35
    jsr sub_D0CDA9
    jsl sub_C0693F
    rtl

sub_D0CD35:
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$0001
    bit a:$1803
    bne @loc_D0CD53
    jsr sub_D0CD5C
@loc_D0CD45:
    lda a:bgPaletteShadow,x
    sta f:$7E8000,x
    inx
    inx
    cpx #$0020
    bcc @loc_D0CD45
@loc_D0CD53:
    jsr sub_D0CD5C
    cpx #$0100
    bcc @loc_D0CD53
    rts

sub_D0CD5C:
    lda a:bgPaletteShadow,x
    sta f:$7E8000,x
    lsr a
    .a16
    and #$3DEF
    sta a:bgPaletteShadow,x
    inx
    inx
    rts

sub_D0CD6D:
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda f:$7E8000,x
    sta a:bgPaletteShadow,x
    ldx #$0020
@loc_D0CD7C:
    lda f:$7E8000,x
    sta a:bgPaletteShadow,x
    inx
    inx
    cpx #$0100
    bcc @loc_D0CD7C
    jsr sub_D0CDA9
    rtl

sub_D0CD8E:
    rep #$30
    .a16
    .i16
    lda a:$1847
    and #$00FF
    bne loc_D0CDB2
    ldx #$0000
@loc_D0CD9B:
    lda f:data_C81E6A,x
    sta a:spritePaletteShadow+2,x
    inx
    inx
    cpx #$001E
    bcc @loc_D0CD9B

sub_D0CDA9:
    sep #$20
    .a8
    lda #$04
    tsb z:$EC
    rep #$20
    .a16
    rts

loc_D0CDB2:
    rep #$30
    .a16
    .i16
    ldx a:$183E
    sep #$20
    .a8
    lda f:actors+384,x
    sta a:$185B
    sta a:M7A
    stz a:M7A
    lda #$1E
    sta a:M7B
    ldx a:MPYL
    sta a:M7B
    rep #$20
    .a16
    lda #$0000
    jsl sub_C070DF
    rep #$20
    and #$00FF
    xba
    asl a
    tay
    lda #$0010
@loc_D0CDE5:
    pha
    lda f:data_C81000,x
    phx
    tyx
    sta a:spritePaletteShadow+2,x
    plx
    inx
    inx
    iny
    iny
    pla
    dec a
    bne @loc_D0CDE5
    rts

sub_D0CDF9:
    rep #$30
    .a16
    .i16
    lda #$00D2
    sta a:$1820
    lda #$0000
    tax
@loc_D0CE05:
    pha
    phx
    clc
    adc #$C680
    pha
    lda f:sub_D0CE53,x
    and #$00FF
    clc
    adc #$0100
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    tay
    lda #$0040
    plx
    sty a:VMADDL
    stx a:A1TL5
    sta a:DASL5
    sep #$20
    .a8
    lda #$01
    sta a:DMAP5
    lda #$18
    sta a:BBAD5
    lda a:$1820
    sta a:A1B5
    lda #$20
    sta a:MDMAEN
    rep #$30
    .a16
    plx
    pla
    inx
    clc
    adc #$0040
    cmp #$0280
    bcc @loc_D0CE05
    rtl

sub_D0CE53:
    php
    clc
    asl a
    inc a
    tsb a:$0E1C
    asl a:$3020,x

sub_D0CE5D:
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:$1808
    and #$01
    beq @loc_D0CE92
    jsl sub_D0D0B0
    rep #$20
    .a16
    txa
    and #$00FF
    tax
    sep #$20
    .a8
    asl a
    pha
    asl a
    clc
    adc $01,s
    cmp #$2A
    bcc @loc_D0CE82
    sec
    sbc #$06
@loc_D0CE82:
    sta $01,s
    lda a:$1878,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$03
    clc
    adc #$03
    bra @loc_D0CEAC
@loc_D0CE92:
    jsl sub_D0D0DA
    rep #$20
    .a16
    txa
    and #$00FF
    tax
    sep #$20
    .a8
    asl a
    pha
    asl a
    clc
    adc $01,s
    sta $01,s
    lda a:$1878,x
    and #$03
@loc_D0CEAC:
    clc
    adc $01,s
    sta $01,s
    pla
    sta a:$1839
    sta a:$19F1
    txa
    sta a:$1846
    lda a:$1839

sub_D0CEBF:
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    .a8
    lda f:data_D02ADF,x
    sta a:$1843
    lda f:data_D02AD8,x
    sta a:$1842
    lda a:$1839
    rtl

sub_D0CEDF:
    sep #$20
    .a8
    sta a:soundOperands
    lda #$02
    sta a:soundCommand
    lda #$0F
    sta a:soundOperands+1
    stz a:soundOperands+2
    jsl Sound_Command
    plp
    pla
    rtl

sub_D0CEF8:
    pha
    php
    sep #$20
    .a8
    lda #$0C
    bra sub_D0CEDF

sub_D0CF00:
    pha
    php
    sep #$20
    .a8
    lda #$0D
    bra sub_D0CEDF

sub_D0CF08:
    pha
    php
    sep #$20
    .a8
    lda #$0E
    bra sub_D0CEDF

sub_D0CF10:
    pha
    php
    sep #$20
    .a8
    lda #$29
    bra sub_D0CEDF

sub_D0CF18:
    pha
    php
    sep #$20
    .a8
    lda #$2A
    bra sub_D0CEDF

sub_D0CF20:
    pha
    php
    sep #$20
    .a8
    lda #$2B
    bra sub_D0CEDF

sub_D0CF28:
    pha
    php
    sep #$20
    .a8
    lda #$2C
    bra sub_D0CEDF

sub_D0CF30:
    pha
    php
    sep #$20
    .a8
    lda #$4B
    bra sub_D0CEDF

sub_D0CF38:
    pha
    php
    sep #$20
    .a8
    lda #$28
    bra sub_D0CEDF

sub_D0CF40:
    pha
    php
    sep #$20
    .a8
    lda #$A3
    bra sub_D0CEDF

sub_D0CF48:
    rep #$30
    .a16
    .i16
    stz a:$182E
    sep #$20
    .a8
    stz a:$180A
    lda a:$1847
    cmp #$01
    beq @loc_D0CF5D
    jsr sub_D0CF9C
    rtl
@loc_D0CF5D:
    jsr sub_D0CF61
    rtl

sub_D0CF61:
    rep #$30
    .a16
    .i16
    jsr sub_D0D308
    ldx a:$183C
    ldy #$1880
@loc_D0CF6C:
    txa
    sec
    sbc a:$183C
    cmp #$000C
    beq @loc_D0CF93
    lda f:data_D80000,x
    inx
    and #$00FF
    cmp #$00FF
    beq @loc_D0CF93
    phx
    dec a
    asl a
    tax
    lda f:RingMenu_Entries,x
    sta a:$0000,y
    iny
    iny
    plx
    bra @loc_D0CF6C
@loc_D0CF93:
    lda #$FFFF
    sta a:$0000,y
    jmp sub_D0D319

sub_D0CF9C:
    sep #$30
    .a8
    .i8
    lda a:$1809
    asl a
    tax
    rep #$30
    .a16
    .i16
    lda f:data_D8FD60,x
    sta a:$1828
    ldy #$1880
    jsr sub_D0CFC1
    rep #$30
    lda #$FFFF
    sta a:$0000,y
    jsl sub_D9FCBD
    jmp sub_D0D319

sub_D0CFC1:
    sep #$20
    .a8
    lda a:$1847
    cmp #$02
    bne @loc_D0CFD4
    lda a:$1809
    beq @loc_D0CFD4
    cmp #$04
    bcs @loc_D0CFD4
    rts
@loc_D0CFD4:
    jsr sub_D0D308
    rep #$30
    .a16
    .i16
    lda a:$1803
    bit #$0080
    bne loc_D0CFFA
    lda a:$1809
    and #$00FF
    asl a
    tax
    jmp (.loword(data_D0CFEC),x)

data_D0CFEC:
    .addr .loword(sub_D0D0FB)
    .addr .loword(sub_D0D128)
    .addr .loword(sub_D0D1AE)
    .addr .loword(sub_D0D1CF)
    .addr .loword(sub_D0D22F)
    .addr .loword(sub_D0D22F)
    .addr .loword(sub_D0D22F)

loc_D0CFFA:
    lda a:$1808
    .a16
    and #$00FF
    dec a
    bne @loc_D0D014
    jsl sub_D0D0B0
    pha
    lda a:$1878,x
    and #$00F0
    lsr a
    lsr a
    lsr a
    lsr a
    bra @loc_D0D01F
@loc_D0D014:
    jsl sub_D0D0DA
    pha
    lda a:$1878,x
    and #$000F
@loc_D0D01F:
    sta a:$182E
    .i16
    cpx #$0007
    bne @loc_D0D028
    dex
@loc_D0D028:
    txa
    asl a
    pha
    asl a
    clc
    adc $01,s
    sta $01,s
    lda a:$1808
    bit #$0001
    beq @loc_D0D040
    lda $01,s
    inc a
    inc a
    inc a
    sta $01,s
@loc_D0D040:
    pla
    sta a:$184F
    txa
    asl a
    tax
    lda f:data_D8FD70,x
    sta a:$1828
    pla
    ldx #$0000
    jsr sub_D0D058
    jsr sub_D0D058

sub_D0D058:
    pha
    phx
    .a16
    and #$0001
    beq @loc_D0D0A7
    lda a:$1808
    and #$00FF
    dec a
    bne @loc_D0D06E
    txa
    clc
    adc #$0006
    tax
@loc_D0D06E:
    txa
    clc
    adc a:$1828
    tax
    lda f:data_D80000,x
    and #$FF7F
    sta a:$0000,y
    sep #$20
    .a8
    lda f:data_D80000,x
    and #$80
    sta a:tmShadow,y
    lda a:$184F
    jsl sub_D0CEBF
    rep #$30
    .a16
    .i16
    jsl sub_C073AC
    bcs @loc_D0D0A3
    rep #$30
    lda a:$0020,y
    ora #$4000
    sta a:$0020,y
@loc_D0D0A3:
    rep #$30
    iny
    iny
@loc_D0D0A7:
    inc a:$184F
    plx
    inx
    inx
    pla
    lsr a
    rts

sub_D0D0B0:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$0000
    lda a:$1874
    inc a
    cmp #$07
    bcc @loc_D0D0C1
    lda #$07
@loc_D0D0C1:
    pha
@loc_D0D0C2:
    lda f:actors+968,x
    inx
    and #$38
    beq @loc_D0D0C2
    pla
    dec a
    bne @loc_D0D0C1
    dex
    lda f:actors+968,x
    lsr a
    lsr a
    lsr a
    rep #$20
    .a16
    rtl

sub_D0D0DA:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$0000
    lda a:$1875
    inc a
@loc_D0D0E5:
    pha
@loc_D0D0E6:
    lda f:actors+1480,x
    inx
    and #$07
    beq @loc_D0D0E6
    pla
    dec a
    bne @loc_D0D0E5
    dex
    lda f:actors+1480,x
    rep #$20
    .a16
    rtl

sub_D0D0FB:
    .i16
    ldx #$0000
    .a16
    lda #$000C
@loc_D0D101:
    pha
    lda f:$7ECC48,x
    and #$00FF
    cmp #$00FF
    beq @loc_D0D119
    and #$001F
    cmp #$000D
    bcs @loc_D0D119
    jsr sub_D0D263
@loc_D0D119:
    inx
    pla
    dec a
    bne @loc_D0D101
    lda a:$1873
    and #$00FF
    sta a:$182E

loc_D0D127:
    rts

sub_D0D128:
    lda a:$1808
    .a16
    and #$00FF
    ora #$0000
    beq loc_D0D127
    .i16
    ldx #$0000
    lda #$0007
@loc_D0D139:
    pha
    sep #$20
    .a8
    lda a:$1808
    dec a
    bne @loc_D0D151
    lda f:actors+968,x
    cpx #$0006
    bne @loc_D0D155
    lda f:actors+969,x
    bra @loc_D0D155
@loc_D0D151:
    lda f:actors+1480,x
@loc_D0D155:
    inx
    rep #$20
    .a16
    and #$00FF
    beq @loc_D0D18F
    phx
    txa
    dec a
    pha
    asl a
    clc
    adc a:$1828
    tax
    lda $01,s
    cmp #$0006
    bcc @loc_D0D184
    inx
    inx
    lda a:$1808
    and #$00FF
    cmp #$0002
    bne @loc_D0D184
    lda $01,s
    cmp #$0006
    bne @loc_D0D184
    dex
    dex
@loc_D0D184:
    lda f:data_D8FD60,x
    sta a:$0000,y
    iny
    iny
    plx
    plx
@loc_D0D18F:
    pla
    dec a
    bne @loc_D0D139
    lda a:$1874
    tax
    lda a:$1808
    and #$00FF
    cmp #$0001
    beq @loc_D0D1A6
    lda a:$1875
    tax
@loc_D0D1A6:
    txa
    and #$00FF
    sta a:$182E
    rts

sub_D0D1AE:
    lda a:$1828
    tax
    .a16
    lda #$0007
@loc_D0D1B5:
    pha
    lda f:data_D8FD60,x
    sta a:$0000,y
    iny
    iny
    inx
    inx
    pla
    dec a
    bne @loc_D0D1B5
    lda a:$1876
    and #$00FF
    sta a:$182E
    rts

sub_D0D1CF:
    .a16
    lda #$0063
    sta a:$182A
    .i16
    ldx #$0054
    stx a:$182C
    lda #$0008
@loc_D0D1DE:
    pha
    lda f:$7ECC00,x
    and #$00FF
    cmp #$00FF
    beq @loc_D0D1F5
    jsl sub_D0D1FB
    jsr sub_D0D279
    jsr sub_D0D263
@loc_D0D1F5:
    inx
    pla
    dec a
    bne @loc_D0D1DE
    rts

sub_D0D1FB:
    php
    rep #$30
    .a16
    .i16
    and #$003F
    phx
    pha
    lda a:$1809
    and #$00FF
    cmp #$0003
    bne @loc_D0D22B
    pla
    pha
    txa
    sec
    sbc #$0054
    sep #$20
    .a8
    pha
    asl a
    asl a
    asl a
    clc
    adc $01,s
    sta $01,s
    pla
    rep #$20
    .a16
    and #$00FF
    clc
    adc $01,s
    sta $01,s
@loc_D0D22B:
    pla
    plx
    plp
    rtl

sub_D0D22F:
    rep #$30
    .a16
    .i16
    phy
    jsl sub_D0C800
    stx a:$182C
    sty a:$182A
    sta a:$183C
    ply
    lda #$000B
@loc_D0D243:
    pha
    lda f:$7ECC00,x
    and #$00FF
    cmp #$00FF
    beq @loc_D0D25D
    and #$003F
    jsr sub_D0D279
    sec
    sbc a:$183C
    jsr sub_D0D263
@loc_D0D25D:
    inx
    pla
    dec a
    bne @loc_D0D243
    rts

sub_D0D263:
    phx
    asl a
    clc
    adc a:$1828
    tax
    lda f:data_D8FD60,x
    sta a:$0000,y
    iny
    iny
    plx
    rts

sub_D0D275:
    jsr sub_D0D279
    rtl

sub_D0D279:
    php
    rep #$30
    .a16
    .i16
    phy
    pha
    phx
    txa
    sec
    sbc a:$182C
    asl a
    tay
    sep #$20
    .a8
    lda f:$7ECC00,x
    pha
    tyx
    lda a:$1809
    cmp #$03
    bne @loc_D0D2B5
    ldx a:$182C
    ldy #$0000
@loc_D0D29B:
    rep #$20
    .a16
    txa
    cmp $02,s
    beq @loc_D0D2B0
    sep #$20
    .a8
    lda f:$7ECC00,x
    inx
    cmp #$FF
    beq @loc_D0D29B
    iny
    bra @loc_D0D29B
@loc_D0D2B0:
    rep #$30
    .a16
    tya
    asl a
    tax
@loc_D0D2B5:
    sep #$20
    .a8
    pla
    ldy #$0000
    and #$C0
    beq @loc_D0D2E0
    rep #$20
    .a16
    and #$00C0
    asl a
    asl a
    xba
    tay
    sep #$20
    .a8
    dec a
    cmp a:$1808
    bne @loc_D0D2E0
    lda #$02
    bit a:$1803
    bne @loc_D0D2E0
    rep #$30
    .a16
    txa
    lsr a
    sta a:$182E
    bra @loc_D0D2FD
@loc_D0D2E0:
    sep #$20
    .a8
    lda #$02
    bit a:$1803
    beq @loc_D0D2FD
    txa
    lsr a
    sec
    sbc a:$182E
    bpl @loc_D0D2F6
    clc
    adc a:$180B
    dec a
@loc_D0D2F6:
    rep #$30
    .a16
    and #$00FF
    asl a
    tax
@loc_D0D2FD:
    rep #$30
    tya
    sta a:$18A0,x
    plx
    pla
    ply
    plp
    rts

sub_D0D308:
    rep #$30
    .a16
    .i16
    lda #$0000
    tax
@loc_D0D30E:
    sta a:$18A0,x
    inx
    inx
    cpx #$0020
    bcc @loc_D0D30E
    rts

sub_D0D319:
    sep #$20
    .a8
    lda a:$1847
    cmp #$03
    bne @loc_D0D32D
    lda a:$1846
    rep #$30
    .a16
    .i16
    and #$00FF
    sta a:$182E
@loc_D0D32D:
    rep #$30
    lda a:$182E
    beq @loc_D0D364
    lda a:$182E
@loc_D0D337:
    pha
    ldx #$0000
    lda a:$1880,x
    pha
    lda a:$18A0,x
    pha
@loc_D0D343:
    lda a:$1882,x
    cmp #$FFFF
    beq @loc_D0D358
    sta a:$1880,x
    lda a:$18A2,x
    sta a:$18A0,x
    inx
    inx
    bra @loc_D0D343
@loc_D0D358:
    pla
    sta a:$18A0,x
    pla
    sta a:$1880,x
    pla
    dec a
    bne @loc_D0D337
@loc_D0D364:
    lda a:$1809
    and #$00FF
    cmp #$0004
    bcc @loc_D0D396
    lda a:$1847
    and #$00FF
    bne @loc_D0D396
    ldx #$0000
@loc_D0D37A:
    lda a:$1880,x
    cmp #$FFFF
    beq @loc_D0D386
    inx
    inx
    bra @loc_D0D37A
@loc_D0D386:
    sta a:$1882,x
    lda f:data_D8FF16
    sta a:$1880,x
    lda #$FFFF
    sta a:$1882,x
@loc_D0D396:
    rts

sub_D0D397:
    phx
    phy
    php
    sep #$20
    .a8
    lda #$04
    bit a:$1802
    beq @loc_D0D3DA
    trb a:$1802
    lda a:$1803
    bit #$10
    bne @loc_D0D3DA
    rep #$30
    .a16
    .i16
    lda #$527F
    sta a:$19D0
    lda #$0055
    sta a:$19D2
    stz a:$19D4
    jsl sub_C06BE2
    sep #$20
    .a8
    sta a:$19D3
    jsr sub_D0D3F0
    jsr sub_D0D5F3
    rep #$30
    .a16
    ldx #$19D0
    lda #$0000
    jsr sub_D0D5D7
    bra @loc_D0D3E3
@loc_D0D3DA:
    sep #$20
    .a8
    lda #$01
    bit a:dialogueRequests
    beq @loc_D0D3EC
@loc_D0D3E3:
    sep #$20
    stz a:dialogueUpdating
    jsl Jump_Dialogue_UpdateSingleLine
@loc_D0D3EC:
    plp
    ply
    plx
    rtl

sub_D0D3F0:
    sep #$20
    .a8
    lda a:$1803
    bit #$20
    beq @loc_D0D442
    rep #$30
    .a16
    .i16
    ldx a:$1822
    lda z:$00,x
    cmp #$FFFF
    bne @loc_D0D40C
    lda #$9C55
    sta a:$19D2
    rts
@loc_D0D40C:
    cmp #$E600
    bcs @loc_D0D41E
    ldx #$0057
    stx a:$19D2
    xba
    lsr a
    and #$0003
    bra @loc_D0D43F
@loc_D0D41E:
    ldx #$0054
    stx a:$19D2
    tax
    lda f:$7E0180,x
    and #$00FF
    cmp #$00EA
    bne @loc_D0D43B
    lda #$5654
    sta a:$19D2
    stz a:$19D4
    rts
@loc_D0D43B:
    lda f:$7E0180,x
@loc_D0D43F:
    jmp @loc_D0D4D9
@loc_D0D442:
    sep #$20
    .a8
    lda a:$1847
    dec a
    bne @loc_D0D46C
    rep #$30
    .a16
    lda a:$19D3
    and #$00FF
    clc
    adc a:$183C
    tax
    lda f:data_D80000,x
    sep #$20
    .a8
    cmp #$BA
    bcs @loc_D0D466
    clc
    adc #$CD
    bra @loc_D0D469
@loc_D0D466:
    sec
    sbc #$32
@loc_D0D469:
    jmp @loc_D0D4D9
@loc_D0D46C:
    rep #$30
    .a16
    lda a:$1809
    and #$00FF
    asl a
    clc
    adc #$D564
    tax
    sep #$20
    .a8
    stx a:$1859
    lda a:$1809
    dec a
    beq @loc_D0D4DF
    dec a
    beq @loc_D0D4CC
    dec a
    bne @loc_D0D48E
    jmp @loc_D0D511
@loc_D0D48E:
    lda f:Ai_TypeTable,x
    sep #$30
    .i8
    clc
    adc a:$19D3
    ldx a:$1809
    beq @loc_D0D4A4
    sec
    sbc a:$19D3
    jsr sub_D0D530
@loc_D0D4A4:
    tax
    lda f:$7ECC00,x
    cmp #$FE
    bcc @loc_D0D4BE
    cmp #$FF
    bne @loc_D0D4BA
    lda a:$1847
    beq @loc_D0D4BA
    stz a:$19D2
    rts
@loc_D0D4BA:
    lda #$9B
    bra @loc_D0D4D9
@loc_D0D4BE:
    and #$3F
    ldy a:$1809
    bne @loc_D0D4C7
    and #$1F
@loc_D0D4C7:
    sep #$20
    sta a:$19D3
@loc_D0D4CC:
    rep #$10
    .i16
    ldx a:$1859
    lda f:data_D00001,x
    clc
    adc a:$19D3
@loc_D0D4D9:
    sta a:$19D3
    rep #$30
    .a16
    rts
@loc_D0D4DF:
    rep #$20
    lda #$0056
    sta a:$19D2
    lda a:$1803
    and #$0080
    bne @loc_D0D509
    lda a:$1808
    and #$0001
    beq @loc_D0D4FD
    jsl sub_D0D0B0
    bra @loc_D0D501
@loc_D0D4FD:
    jsl sub_D0D0DA
@loc_D0D501:
    txa
    sep #$20
    .a8
    clc
    adc #$2A
    bra @loc_D0D4D9
@loc_D0D509:
    rep #$20
    .a16
    jsl sub_D0CE5D
    bra @loc_D0D4D9
@loc_D0D511:
    lda f:Ai_TypeTable,x
    sep #$30
    .a8
    .i8
    tax
    ldy a:$19D3
@loc_D0D51B:
    lda f:$7ECC00,x
    inx
    cmp #$FF
    beq @loc_D0D51B
    dey
    bpl @loc_D0D51B
    and #$3F
    dex
    jsl sub_D0D1FB
    bra @loc_D0D4C7

sub_D0D530:
    sep #$30
    .a8
    .i8
    pha
    lda a:$1847
    cmp #$02
    bne @loc_D0D540
    jsl sub_C06BE2
    bra @loc_D0D55D
@loc_D0D540:
    lda a:$180A
    clc
    adc a:$182E
    tax
    inc a
    cmp a:$180B
    bcc @loc_D0D55C
    sec
    sbc a:$180B
    tax
    cmp a:$182E
    bne @loc_D0D55C
    ldx a:$180B
    dex
@loc_D0D55C:
    txa
@loc_D0D55D:
    clc
    adc $01,s
    sta $01,s
    pla
    rts
    .byte $48, $88, $00, $00, $00, $94, $54, $00, $24, $48, $30, $48, $3C, $48

loc_D0D572:
    jsl sub_C0693F

sub_D0D576:
    sep #$20
    .a8
    lda a:$1847
    bne @loc_D0D592
    lda a:dialogueRequests
    bit #$01
    bne loc_D0D572
    lda a:dialogueRequestLog
    bit #$20
    beq @loc_D0D592
    lda #$01
    tsb a:$1803
    bra loc_D0D5CE
@loc_D0D592:
    rep #$30
    .a16
    .i16
    ldx #$D5D1
    bra loc_D0D5B2

sub_D0D599:
    rep #$30
    .a16
    .i16
    ldx #$D5D5
    bra loc_D0D5B2

sub_D0D5A0:
    sep #$20
    .a8
    lda #$01
    bit a:$1803
    bne loc_D0D5CE
    rep #$30
    .a16
    .i16
    jsl sub_C0693F
    ldx #$D5D3

loc_D0D5B2:
    .a16
    lda #$00D0

sub_D0D5B5:
    jsr sub_D0D5D7
    sep #$20
    .a8
    stz a:dialogueUpdating
    jsl Jump_Dialogue_UpdateSingleLine

sub_D0D5C1:
    jsl sub_C0693F
    sep #$20
    .a8
    lda #$01
    bit a:dialogueRequests
    bne sub_D0D5C1

loc_D0D5CE:
    rep #$20
    .a16
    rtl
    .byte $50, $00, $51, $00, $5F, $00

sub_D0D5D7:
    rep #$10
    .i16
    sep #$20
    .a8
    pha
    phx
    lda #$01
    bit a:dialogueRequests
    beq @loc_D0D5E8
    jsl Jump_Dialogue_ResetState
@loc_D0D5E8:
    plx
    pla
    sta a:textStreamPtr+2
    stx a:textStreamPtr
    rep #$20
    .a16
    rts

sub_D0D5F3:
    sep #$30
    .a8
    .i8
    lda a:$1847
    beq @loc_D0D5FD
    jmp sub_D0D822
@loc_D0D5FD:
    lda #$20
    bit a:$1803
    bne @loc_D0D60B
    lda a:$19D3
    cmp #$9B
    bne @loc_D0D60C
@loc_D0D60B:
    rts
@loc_D0D60C:
    lda a:$1809
    asl a
    tax
    rep #$30
    .a16
    .i16
    jmp (.loword(data_D0D616),x)

data_D0D616:
    .addr .loword(sub_D0D624)
    .addr .loword(sub_D0D66F)
    .addr .loword(sub_D0D6BF)
    .addr .loword(sub_D0D6C0)
    .addr .loword(sub_D0D720)
    .addr .loword(sub_D0D720)
    .addr .loword(sub_D0D720)

sub_D0D624:
    jsl sub_C06BE2
    rep #$30
    .a16
    .i16
    and #$00FF
    jsr sub_D0D9BF
    and #$001F
    cmp #$0006
    bcc @loc_D0D63D
    cmp #$000A
    bcc @loc_D0D66E
@loc_D0D63D:
    lda #$1A59
    sta a:$19D4
    ldx #$19D6
    lda #$00CD
    sta z:$00,x
    jsl sub_C06BE2
    rep #$20
    and #$00FF
    jsr sub_D0D9B4
    pha
    lda #$0010
    tsb a:$1802
    pla
    and #$000F
    sep #$20
    .a8
    ldx #$19D7
    jsr sub_D0D7FD
    lda #$00
    sta z:$01,x
@loc_D0D66E:
    rts
