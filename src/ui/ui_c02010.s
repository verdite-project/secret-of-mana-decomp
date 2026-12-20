; ui/ui_c02010.s
; C0:2010-C0:3800
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export sub_C0205A, sub_C02082, sub_C025AD, sub_C025C8, sub_C025CC, sub_C025F7, sub_C02781
.export sub_C0279E, sub_C0281E, sub_C028A6, sub_C028D9, sub_C02910, sub_C02930, sub_C02955
.export sub_C029A5, sub_C029D2, sub_C029FC, sub_C02A14, data_C02A58, data_C02A59, data_C02A60
.export data_C02A7A, sub_C02AC7, sub_C02ACB, sub_C02ACF, sub_C02AD3, sub_C02AD7, sub_C02ADB
.export sub_C02ADF, sub_C02AE3, sub_C02AEA, sub_C02AEE, sub_C02AF2, sub_C02AF6, sub_C02AFA
.export sub_C02AFE, sub_C02B02, sub_C02B06, sub_C02BD9, data_C033D0

sub_C02010:
    phb
    .a8
    lda #$00
    pha
    plb
    .i16
    ldx #$4200
    stx a:VMADDL
    rep #$20
    .a16
    ldx #$0000
    ldy #$0002
@loc_C02023:
    phy
    ldy #$0008
@loc_C02027:
    lda f:data_D2DA30,x
    sta a:VMDATAL
    inx
    inx
    dey
    bne @loc_C02027
    ldy #$0008
@loc_C02036:
    stz a:VMDATAL
    dey
    bne @loc_C02036
    ply
    dey
    bne @loc_C02023
    sep #$20
    .a8
    lda #$81
    sta a:CGADD
    ldy #$0006
    ldx #$0030
@loc_C0204D:
    lda f:data_D2DBC0,x
    sta a:CGDATA
    inx
    dey
    bne @loc_C0204D
    plb
    rts

sub_C0205A:
    .i16
    ldx #$0000
    .a8
    lda #$04
    sta a:$A175
@loc_C02062:
    lda #$08
@loc_C02064:
    xba
    lda f:data_C777E5,x
    sta a:$9000,y
    inx
    iny
    xba
    dec a
    bne @loc_C02064
    rep #$20
    .a16
    tya
    clc
    adc #$0038
    tay
    sep #$20
    .a8
    dec a:$A175
    bne @loc_C02062
    rts

sub_C02082:
    .i16
    ldx #$0120
    stx a:$A191
    ldx #$61F0
    stx a:$A18C
    jsr sub_C023BA
    .a8
    lda #$18
    sta f:CGADD
    ldx #$A1A4
    stx a:$A194
    ldx #$0010
    stx a:$A191
    jsr sub_C025FB
    rts

sub_C020A7:
    phx
    phy
    phb
    pha
    php
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    lda f:RDNMI
    lda a:$A20C
    inc a
    sta a:$A20C
    and #$03
    bne @loc_C020DE
    lda a:$A20B
    inc a
    sta a:$A20B
    pha
    sta f:BG1HOFS
    lda #$00
    sta f:BG1HOFS
    pla
    sta f:BG1VOFS
    lda #$00
    sta f:BG1VOFS
@loc_C020DE:
    plp
    pla
    plb
    ply
    plx
    rti

sub_C020E4:
    pha
    lda f:data_C7FBE0
    sta a:$9000
    lda f:data_C7FBE1
    sta a:$9001
    .i16
    ldx #$0000
    ldy #$0002
    .a8
    lda #$0A
    sta a:$A171
@loc_C020FE:
    lda #$06
@loc_C02100:
    xba
    lda f:data_D2DBC0,x
    sta a:$9000,y
    inx
    iny
    xba
    dec a
    bne @loc_C02100
    iny
    iny
    dec a:$A171
    bne @loc_C020FE
    pla
    jsr sub_C0212F
    lda #$00
    sta f:CGADD
    ldx #$9000
    stx a:$A194
    ldx #$0040
    stx a:$A191
    jsr sub_C025FB
    rts

sub_C0212F:
    .a8
    cmp #$04
    beq @loc_C02137
    cmp #$05
    bne @loc_C02168
@loc_C02137:
    .i16
    ldx #$000C
    ldy #$0002
    lda #$06
    phy
@loc_C02140:
    xba
    lda f:data_D2DBC0,x
    sta a:$9018,y
    sta a:$9028,y
    inx
    iny
    xba
    dec a
    bne @loc_C02140
    ply
    ldx #$0024
    lda #$06
@loc_C02157:
    xba
    lda f:data_D2DBC0,x
    sta a:$9010,y
    sta a:$9020,y
    inx
    iny
    xba
    dec a
    bne @loc_C02157
@loc_C02168:
    rts

sub_C02169:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$1C
    sta a:$A176
@loc_C02174:
    lda #$10
    sta a:$A171
@loc_C02179:
    jsr sub_C02191
    dec a:$A171
    bne @loc_C02179
    rep #$20
    .a16
    txa
    clc
    adc #$0010
    tax
    sep #$20
    .a8
    dec a:$A176
    bne @loc_C02174
    rts

sub_C02191:
    stz a:$9400,x
    stz a:$9410,x
    lda a:$9000,y
    iny
    xba
    .a8
    lda #$04
@loc_C0219E:
    xba
    lsr a
    php
    ror a:$9410,x
    plp
    ror a:$9410,x
    xba
    dec a
    bne @loc_C0219E
    lda #$04
@loc_C021AE:
    xba
    lsr a
    php
    ror a:$9400,x
    plp
    ror a:$9400,x
    xba
    dec a
    bne @loc_C021AE
    inx
    rts

sub_C021BE:
    .i16
    ldx #$0000
    .a8
    lda #$1C
    sta a:$A171
@loc_C021C6:
    lda #$10
@loc_C021C8:
    xba
    lda f:data_D2D880,x
    sta a:$9000,x
    inx
    xba
    dec a
    bne @loc_C021C8
    dec a:$A171
    bne @loc_C021C6
    rts

sub_C021DB:
    stz a:$A198
    jsr sub_C02227
    lda a:$A202
    .a8
    cmp #$03
    bne @loc_C021E8
@loc_C021E8:
    jsr sub_C02293
    lda #$02
    bit a:$A212
    beq sub_C021F9
    trb a:$A212
    jsl sub_C75979

sub_C021F9:
    jsr sub_C02781
    lda a:$A202
    .a8
    cmp #$05
    bne @loc_C02207
    jsl sub_C76170
@loc_C02207:
    .i16
    ldx #$2050
    stx a:$A1C7
    jsr sub_C023CF
    lda a:$A202
    cmp #$07
    bne @loc_C0221D
    ldx #$2184
    stx a:$A1C7
@loc_C0221D:
    jsr sub_C02443
    jsr sub_C02985
    jsr sub_C025AD
    rts

sub_C02227:
    stz a:$A181
    .a8
    lda #$C7
    sta f:textStreamPtr+2
    phb
    pha
    plb
    rep #$20
    .a16
    lda #$0050
    sta f:$7EA217
    lda f:$7EA20D
    tay
    lda a:$0000,y
    sta f:textStreamPtr
    sep #$20
    .a8
    plb
    stz a:$A1C5
    lda #$01
    trb a:$A212
@loc_C02253:
    lda #$00
    sta f:$001D00
    jsr sub_C02354
    rep #$20
    .a16
    lda a:$A217
    pha
    asl a
    asl a
    asl a
    clc
    adc #$6000
    sta a:$A18C
    lda a:$A1CE
    and #$007F
    sta a:$A173
    pla
    clc
    adc a:$A173
    adc a:$A173
    sta a:$A217
    sep #$20
    .a8
    .i16
    ldx #$0400
    stx a:$A191
    jsr sub_C023BA
    lda a:$A212
    and #$01
    beq @loc_C02253
    rts

sub_C02293:
    stz a:$A163
    .a8
    lda #$C0
    sta f:textStreamPtr+2
    rep #$20
    .a16
    stz a:$A1A0
    lda a:$A20F
    and #$00FF
    cmp #$00FF
    bne @loc_C022AF
    jmp @loc_C02351
@loc_C022AF:
    sta a:$A173
    asl a
    clc
    adc a:$A173
    tax
    lda f:data_C033B6,x
    sta f:textStreamPtr+1
    lda f:data_C033B5,x
    sta f:textStreamPtr
    sep #$20
    .a8
    stz a:$A1C5
    lda #$01
    trb a:$A212
@loc_C022D2:
    lda #$00
    sta f:$001D00
    jsr sub_C02354
    rep #$20
    .a16
    lda a:$A217
    pha
    asl a
    asl a
    asl a
    clc
    adc #$6000
    sta a:$A18C
    lda a:$A20A
    and #$0010
    beq @loc_C02312
    pla
    tax
    clc
    adc #$0040
    sta a:$A217
    lda a:$A1A0
    inc a
    sta a:$A1A0
    and #$0001
    bne @loc_C02330
    txa
    clc
    adc #$0014
    sta a:$A217
    bra @loc_C02330
@loc_C02312:
    pla
    clc
    adc #$0038
    sta a:$A217
    lda a:$A1A0
    inc a
    sta a:$A1A0
    and #$0001
    beq @loc_C02330
    lda a:$A217
    clc
    adc #$0008
    sta a:$A217
@loc_C02330:
    sep #$20
    .a8
    .i16
    ldx #$0400
    stx a:$A191
    jsr sub_C023BA
    inc a:$A163
    lda a:$A163
    cmp #$10
    bne @loc_C0234A
    lda #$10
    trb a:$A20A
@loc_C0234A:
    lda a:$A212
    bit #$01
    beq @loc_C022D2
@loc_C02351:
    sep #$20
    rts

sub_C02354:
    .a8
    lda #$20
    sta a:$A16A
    jsr sub_C016B8
    jsr sub_C01664
    jsr sub_C01663
    jsr sub_C02366
    rts

sub_C02366:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$20
    sta a:$A176
@loc_C02371:
    jsr sub_C02387
    jsr sub_C02387
    rep #$20
    .a16
    txa
    clc
    adc #$0020
    tax
    sep #$20
    .a8
    dec a:$A176
    bne @loc_C02371
    rts

sub_C02387:
    jsr sub_C023AD
    .a8
    lda #$06
@loc_C0238C:
    xba
    lda a:$9000,y
    sta a:$9400,x
    sta a:$9401,x
    lda a:$9006,y
    iny
    sta a:$941C,x
    sta a:$941D,x
    inx
    inx
    xba
    dec a
    bne @loc_C0238C
    iny
    iny
    iny
    iny
    iny
    iny
    rts

sub_C023AD:
    .a8
    lda #$04
@loc_C023AF:
    stz a:$9400,x
    stz a:$942C,x
    inx
    dec a
    bne @loc_C023AF
    rts

sub_C023BA:
    rep #$20
    .a16
    lda a:$A18C
    sta f:VMADDL
    lda #$9400
    sta a:$A194
    sep #$20
    .a8
    jsr sub_C025CC
    rts

sub_C023CF:
    ldx a:$A20D
    inx
    inx
    inx
    inx
    phb
    .a8
    lda #$C7
    pha
    plb
    ldy a:$0000,x
@loc_C023DE:
    lda #$20
    xba
    lda a:$0000,y
    beq @loc_C02401
    iny
    ldx a:$0000,y
    iny
    iny
    sta f:$7E9000,x
    inc a
    inc a
    sta f:$7E9040,x
    xba
    sta f:$7E9001,x
    sta f:$7E9041,x
    bra @loc_C023DE
@loc_C02401:
    iny
@loc_C02402:
    lda a:$0000,y
    beq @loc_C02434
    iny
    xba
    lda a:$0000,y
    iny
    ldx a:$0000,y
    iny
    iny
    xba
@loc_C02413:
    xba
    sta f:$7E9000,x
    inc a
    inc a
    sta f:$7E9040,x
    inc a
    inc a
    pha
    lda #$20
    sta f:$7E9001,x
    sta f:$7E9041,x
    pla
    inx
    inx
    xba
    dec a
    bne @loc_C02413
    bra @loc_C02402
@loc_C02434:
    plb
    ora #$20
    xba
    cmp #$20
    bne @loc_C0243E
    lda #$50
@loc_C0243E:
    tax
    stx a:$A1C7
    rts

sub_C02443:
    ldx a:$A20D
    inx
    inx
    phb
    .a8
    lda #$C7
    pha
    plb
    ldy a:$0000,x
@loc_C02450:
    lda #$F7
    and f:$7EA20A
    sta f:$7EA20A
    lda #$00
    xba
    lda a:$0000,y
    beq @loc_C0248D
    iny
    pha
    and #$80
    beq @loc_C02472
    lda #$18
    ora f:$7EA20A
    sta f:$7EA20A
@loc_C02472:
    pla
    bit #$40
    beq @loc_C02483
    pha
    lda #$20
    ora f:$7EA20A
    sta f:$7EA20A
    pla
@loc_C02483:
    and #$1F
    dec a
    asl a
    tax
    jsr (.loword(data_C02A68),x)
    bra @loc_C02450
@loc_C0248D:
    plb
    rts

sub_C0248F:
    ldx a:$0000,y
    iny
    iny
    rep #$20
    .a16
    lda a:$0000,y
    iny
    iny
    sep #$20
    .a8
    phy
    tay
    phb
    lda #$7E
    pha
    plb
    sty a:$A163
    sty a:$A16B
    lda a:$A20A
    bit #$20
    beq @loc_C024D0
    rep #$20
    .a16
    lda a:$A200
    and #$00FF
    asl a
    asl a
    tay
    txa
    sta a:$A1E0,y
    lda a:$A16B
    sta a:$A1E2,y
    sep #$20
    .a8
    inc a:$A200
    lda #$20
    trb a:$A20A
@loc_C024D0:
    phx
    jsr sub_C02556
    jsr sub_C024E3
    jsr sub_C02576
    lda #$40
    trb a:$A20A
    plx
    plb
    ply
    rts

sub_C024E3:
    phx
    rep #$20
    .a16
    lda #$2022
    sta a:$9000,x
    sta a:$9040,x
    inx
    inx
    lda a:$A20A
    and #$0008
    bne @loc_C024FE
    jsr sub_C02533
    bra @loc_C02501
@loc_C024FE:
    jsr sub_C02523
@loc_C02501:
    lda a:$A16C
    sta a:$A164
    rep #$20
    lda #$6022
    sta a:$9000,x
    sta a:$9040,x
    pla
    clc
    adc #$0080
    tax
    sep #$20
    .a8
    dec a:$A163
    dec a:$A163
    bne sub_C024E3
    rts

sub_C02523:
    lda a:$A16C
    .a16
    and #$00FF
    asl a
    stx a:$A173
    clc
    adc a:$A173
    tax
    rts

sub_C02533:
    lda a:$A1C7
@loc_C02536:
    rep #$20
    .a16
    sta a:$9000,x
    inc a
    inc a
    sta a:$9040,x
    inc a
    inc a
    inx
    inx
    sep #$20
    .a8
    dec a:$A164
    bne @loc_C02536
    rep #$20
    .a16
    ora #$2000
    sta a:$A1C7
    sep #$20
    .a8
    rts

sub_C02556:
    rep #$20
    .a16
    phx
    lda #$2020
    sta a:$9000,x
    inx
    inx
    lda #$2024
    jsr sub_C02596
    lda #$6020
    sta a:$9000,x
    pla
    clc
    adc #$0040
    tax
    sep #$20
    .a8
    rts

sub_C02576:
    rep #$20
    .a16
    phx
    lda #$A020
    sta a:$9000,x
    inx
    inx
    lda #$A024
    jsr sub_C02596
    lda #$E020
    sta a:$9000,x
    pla
    clc
    adc #$0040
    tax
    sep #$20
    .a8
    rts

sub_C02596:
    rep #$20
    .a16
    sta a:$9000,x
    inx
    inx
    sep #$20
    .a8
    dec a:$A164
    bne sub_C02596
    lda a:$A16C
    sta a:$A164
    rep #$20
    .a16
    rts

sub_C025AD:
    rep #$20
    .a16
    lda #$5800
    sta f:VMADDL
    lda #$0800
    sta a:$A191
    lda #$9000
    sta a:$A194
    sep #$20
    .a8
    jsr sub_C025CC
    rts

sub_C025C8:
    .a8
    lda #$C7
    bra sub_C025CE

sub_C025CC:
    .a8
    lda #$7E

sub_C025CE:
    sta f:A1B7
    rep #$20
    .a16
    lda a:$A191
    sta f:DASL7
    lda a:$A194
    sta f:A1TL7
    sep #$20
    .a8
    lda #$01
    sta f:DMAP7
    lda #$18
    sta f:BBAD7
    lda #$80
    sta f:MDMAEN
    rts

sub_C025F7:
    .a8
    lda #$C7
    bra loc_C025FD

sub_C025FB:
    .a8
    lda #$7E

loc_C025FD:
    sta f:A1B7
    rep #$20
    .a16
    lda a:$A194
    sta f:A1TL7
    lda a:$A191
    sta f:DASL7
    sep #$20
    .a8
    lda #$00
    sta f:DMAP7
    lda #$22
    sta f:BBAD7
    lda #$80
    sta f:MDMAEN
    rts

sub_C02626:
    ldx a:$0000,y
    iny
    iny
    lda a:$0000,y
    iny
    phy
    .i16
    ldy #$77C7
    sta f:$7EA198
    jsr sub_C0272B
    .a8
    lda #$00
    sta f:$7EA198
    ply
    rts

sub_C02642:
    ldx a:$0000,y
    iny
    iny
    phy
    .i16
    ldy #$7703
    phx
    lda f:$0019FE
    inc a
    ldx #$FFFF
@loc_C02654:
    inx
    cpx #$0003
    beq @loc_C0265E
    cmp z:$D9,x
    bne @loc_C02654
@loc_C0265E:
    lda z:$EE,x
    .a8
    and #$03
    beq @loc_C02667
    ldy #$7765
@loc_C02667:
    plx
    jsr sub_C0272B
    ply
    rts

sub_C0266D:
    ldx a:$0000,y
    iny
    iny
    phy
    .i16
    ldy #$76AF
    jsr sub_C0272B
    ply
    rts

sub_C0267B:
    ldx a:$0000,y
    iny
    iny
    phy
    .i16
    ldy #$76E3
    jsr sub_C0272B
    ply
    rts

sub_C02689:
    ldx a:$0000,y
    iny
    iny
    phy
    .i16
    ldy #$76D1
    jsr sub_C0272B
    ply
    rts

sub_C02697:
    ldx a:$0000,y
    iny
    iny
    phy
    .i16
    ldy #$76F5
    jsr sub_C0272B
    ply
    rts

sub_C026A5:
    ldx a:$0000,y
    iny
    iny
    phy
    .i16
    ldy #$77D1
    jsr sub_C0272B
    ply
    rts

sub_C026B3:
    ldx a:$0000,y
    iny
    iny
    phb
    .a8
    lda #$7E
    pha
    plb
    phy
    .i16
    ldy #$0038
    lda #$04
    sta a:$A178
@loc_C026C6:
    phx
    lda #$04
    sta a:$A171
@loc_C026CC:
    phx
    tya
    phy
    jsr sub_C026FC
    ply
    rep #$20
    .a16
    pla
    clc
    adc #$0008
    tax
    sep #$20
    .a8
    tya
    eor #$04
    tay
    dec a:$A171
    bne @loc_C026CC
    rep #$20
    .a16
    pla
    clc
    adc #$0100
    tax
    sep #$20
    .a8
    tya
    eor #$04
    tay
    dec a:$A178
    bne @loc_C026C6
    ply
    plb
    rts

sub_C026FC:
    xba
    .a8
    lda #$04
    sta a:$A175
@loc_C02702:
    phx
    lda #$04
    sta a:$A176
    lda #$26
@loc_C0270A:
    sta a:$9000,x
    inx
    xba
    sta a:$9000,x
    xba
    inx
    dec a:$A176
    bne @loc_C0270A
    rep #$20
    .a16
    tay
    pla
    clc
    adc #$0040
    tax
    tya
    sep #$20
    .a8
    dec a:$A175
    bne @loc_C02702
    rts

sub_C0272B:
    lda a:$0001,y
    sta f:$7EA174
    lda a:$0000,y
    sta f:$7EA173
    lda f:$7EA174
    sta f:$7EA176
@loc_C02741:
    phx
    lda f:$7EA173
    sta f:$7EA171
@loc_C0274A:
    lda a:$0002,y
    sta f:$7E9000,x
    lda a:$0003,y
    ora f:$7EA198
    sta f:$7E9001,x
    inx
    inx
    iny
    iny
    lda f:$7EA171
    dec a
    sta f:$7EA171
    bne @loc_C0274A
    rep #$20
    .a16
    pla
    clc
    adc #$0040
    tax
    sep #$20
    .a8
    lda f:$7EA176
    dec a
    sta f:$7EA176
    bne @loc_C02741
    rts

sub_C02781:
    .i16
    ldx #$0000
    ldy #$0536
@loc_C02787:
    stz a:$9C00,x
    inx
    dey
    bne @loc_C02787
    ldx #$0800
    ldy #$0000
    .a8
    lda #$00
@loc_C02796:
    sta a:$9000,y
    iny
    dex
    bne @loc_C02796
    rts

sub_C0279E:
    .a8
    lda #$04
    sta a:$A175
    .i16
    ldy #$58C1
    sty a:$A173
    ldy #$9182
    sty a:$A194
@loc_C027AF:
    rep #$20
    .a16
    lda a:$A173
    pha
    sta f:VMADDL
    lda #$0078
    sta a:$A191
    sep #$20
    .a8
    jsr sub_C025CC
    rep #$20
    .a16
    pla
    clc
    adc #$0020
    sta a:$A173
    lda a:$A194
    clc
    adc #$0040
    sta a:$A194
    sep #$20
    .a8
    dec a:$A175
    bne @loc_C027AF
    rts

sub_C027E0:
    phb
    .a8
    lda #$00
    pha
    plb
    lda #$05
    sta a:BGMODE
    lda #$48
    sta a:BG1SC
    lda #$58
    sta a:BG2SC
    lda #$64
    sta a:BG12NBA
    stz a:BG2HOFS
    stz a:BG2HOFS
    stz a:MOSAIC
    lda #$FF
    sta a:BG2VOFS
    sta a:BG2VOFS
    lda #$30
    sta a:CGWSEL
    lda #$13
    sta a:TM
    sta a:TS
    lda #$02
    sta a:OBSEL
    plb
    rts

sub_C0281E:
    pha
    .a8
    lda #$7E
    pha
    plb
    lda #$01
    sta f:NMITIMEN
    lda #$00
    sta f:HDMAEN
    stz a:$A20B
    stz a:$A20A
    stz a:$A211
    stz a:$A17B
    lda #$05
    sta f:$001D05
    lda #$00
    sta f:$001D04
    sta f:$001D12
    sta f:$001D00
    lda #$10
    tsb a:$A212
    lda #$80
    sta f:INIDISP
    sta f:VMAIN
    jsr sub_C01F97
    jsr sub_C027E0
    jsr sub_C021BE
    jsr sub_C02169
    .i16
    ldx #$0420
    stx a:$A191
    ldx #$6000
    stx a:$A18C
    jsr sub_C023BA
    jsr sub_C02010
    pla
    jsr sub_C020E4
    rep #$20
    .a16
    lda f:$000102
    sta a:$A21D
    lda f:$000100
    sta a:$A21B
    lda #$20A7
    sta f:$000101
    sep #$20
    .a8
    lda #$C0
    sta f:$000103
    lda #$5C
    sta f:$000100
    rts

sub_C028A6:
    .a8
    lda #$01
    sta f:NMITIMEN
    lda #$80
    sta f:INIDISP
    stz a:$A200
    lda #$FF
    sta a:$A210
    lda #$80
    sta a:$A20A
    rep #$20
    .a16
    lda a:$A202
    and #$00FF
    asl a
    sta a:$A173
    asl a
    clc
    adc a:$A173
    adc #$780A
    sta a:$A20D
    sep #$20
    .a8
    rts

sub_C028D9:
    lda a:$A202
    .a8
    cmp #$00
    bne @loc_C028FE
    lda a:$A203
    ora a:$A204
    bne @loc_C028F8
    ldy a:$A213
    iny
    .i16
    cpy #$0708
    bne @loc_C028FB
    lda #$01
    tsb a:$A20A
    bra @loc_C028FE
@loc_C028F8:
    ldy #$0000
@loc_C028FB:
    sty a:$A213
@loc_C028FE:
    rts

sub_C028FF:
    lda f:HVBJOY
    .a8
    and #$80
    bne sub_C028FF
@loc_C02907:
    lda f:HVBJOY
    and #$80
    beq @loc_C02907
    rts

sub_C02910:
    lda f:$7EA212
    .a8
    bit #$10
    bne @loc_C0292F
    lda #$0F
@loc_C0291A:
    pha
    jsr sub_C028FF
    pla
    sta f:INIDISP
    dec a
    dec a
    cmp #$FF
    bne @loc_C0291A
    lda #$00
    sta f:INIDISP
@loc_C0292F:
    rts

sub_C02930:
    lda a:$A202
    beq @loc_C0293A
    .a8
    lda #$00
    jsr sub_C029D2
@loc_C0293A:
    lda #$00
@loc_C0293C:
    pha
    jsr sub_C028FF
    pla
    sta f:INIDISP
    inc a
    inc a
    cmp #$0F
    bcc @loc_C0293C
    jsr sub_C028FF
    lda #$0F
    sta f:INIDISP
    rts

sub_C02955:
    phb
    .a8
    lda #$7E
    pha
    plb
    lda f:$0019FE
    asl a
    bne @loc_C02962
    inc a
@loc_C02962:
    .i16
    ldx #$0000
    sta a:$A173
@loc_C02968:
    lda z:$D9,x
    and #$7F
    cmp a:$A173
    beq @loc_C0297A
    inx
    cpx #$0003
    bne @loc_C02968
    ldx #$0000
@loc_C0297A:
    txa
    sta a:$A220
    lda #$00
    sta a:$A221
    plb
    rts

sub_C02985:
    lda a:$A202
    .a8
    cmp #$09
    bne @loc_C029A4
    lda f:$0019FE
    bne @loc_C029A4
    .i16
    ldx #$0068
    ldy #$0014
    lda #$14
@loc_C0299A:
    sta a:$9000,x
    sta a:$9040,x
    inx
    dey
    bne @loc_C0299A
@loc_C029A4:
    rts

sub_C029A5:
    .a8
    lda #$57
    sta a:$9C00
    lda f:$0019FE
    sta a:$9C01
    .i16
    ldx #$0002
    phx
    ldx #$6360
    stx a:$A18C
    ldx #$0180
    stx a:$A191
    ldx #$00C0
    stx a:$A199
    lda #$01
    sta a:$A171
    plx
    jsl sub_C75D96
    rtl

sub_C029D2:
    tax
    phb
    .a8
    lda #$00
    pha
    plb
    txa
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    tax
    sep #$20
    .a8
    .i16
    ldy #$0000
    lda #$04
@loc_C029E8:
    xba
    lda f:data_C02A34,x
    sta a:soundCommand,y
    inx
    iny
    xba
    dec a
    bne @loc_C029E8
    plb
    jsl Sound_Command
    rts

sub_C029FC:
    phx
    .i16
    ldx #$0000
    ldy #$0000
@loc_C02A03:
    lda a:$CF90,x
    inx
    .a8
    cmp #$01
    bne @loc_C02A0C
    iny
@loc_C02A0C:
    cpx #$0008
    bne @loc_C02A03
    tya
    plx
    rtl

sub_C02A14:
    .i16
    ldy #$0000
    .a8
    lda #$04
@loc_C02A19:
    xba
    lda f:$3060CB,x
    pha
    and #$0F
    cmp #$01
    bne @loc_C02A26
    iny
@loc_C02A26:
    pla
    and #$F0
    cmp #$10
    bne @loc_C02A2E
    iny
@loc_C02A2E:
    inx
    xba
    dec a
    bne @loc_C02A19
    rtl

data_C02A34:
    .incbin "rom/C02A34.bin", $0, $24

data_C02A58:
    .incbin "rom/C02A34.bin", $24, $1

data_C02A59:
    .incbin "rom/C02A34.bin", $25, $7

data_C02A60:
    .incbin "rom/C02A34.bin", $2C, $8

data_C02A68:
    .addr .loword(sub_C0248F)
    .addr .loword(sub_C02626)
    .addr .loword(sub_C02642)
    .addr .loword(sub_C0266D)
    .addr .loword(sub_C0267B)
    .addr .loword(sub_C02689)
    .addr .loword(sub_C02697)
    .addr .loword(sub_C026A5)
    .addr .loword(sub_C026B3)

data_C02A7A:
    .addr .loword(sub_C02AA9)
    .addr .loword(sub_C02AB3)
    .addr .loword(sub_C02AAE)
    .addr .loword(sub_C02AA4)
    .addr .loword(sub_C02A9F)
    .addr .loword(sub_C02ABD)
    .addr .loword(sub_C02AC2)
    .addr .loword(sub_C02A9A)
    .addr .loword(sub_C02A90)
    .addr .loword(sub_C02A95)
    .addr .loword(sub_C02AB8)

sub_C02A90:
    jsl sub_C762FD
    rts

sub_C02A95:
    jsl sub_C76304
    rts

sub_C02A9A:
    jsl sub_C7633C
    rts

sub_C02A9F:
    jsl sub_C76BE3
    rts

sub_C02AA4:
    jsl sub_C75000
    rts

sub_C02AA9:
    jsl sub_C75229
    rts

sub_C02AAE:
    jsl sub_C75278
    rts

sub_C02AB3:
    jsl sub_C75273
    rts

sub_C02AB8:
    jsl sub_C752AF
    rts

sub_C02ABD:
    jsl sub_C75FFD
    rts

sub_C02AC2:
    jsl sub_C76DAB
    rts

sub_C02AC7:
    jsr sub_C01F88
    rtl

sub_C02ACB:
    jsr sub_C021DB
    rtl

sub_C02ACF:
    jsr sub_C01F36
    rtl

sub_C02AD3:
    jsr sub_C01F5B
    rtl

sub_C02AD7:
    jsr sub_C025AD
    rtl

sub_C02ADB:
    jsr sub_C02354
    rtl

sub_C02ADF:
    jsr sub_C023BA
    rtl

sub_C02AE3:
    stz a:$A200
    jsr sub_C021F9
    rtl

sub_C02AEA:
    jsr sub_C028FF
    rtl

sub_C02AEE:
    jsr sub_C025CE
    rtl

sub_C02AF2:
    jsr sub_C01BAA
    rtl

sub_C02AF6:
    jsr sub_C02697
    rtl

sub_C02AFA:
    jsr sub_C02082
    rtl

sub_C02AFE:
    jsr sub_C02169
    rtl

sub_C02B02:
    jsr sub_C029D2
    rtl

sub_C02B06:
    jsr sub_C03269
    phx
    stz a:$A209
    .a8
    lda #$80
    and z:$42,x
    jsr sub_C02B9A
    inc a:$A209
    lda #$40
    and z:$42,x
    jsr sub_C02B9A
    inc a:$A209
    lda #$20
    and z:$42,x
    jsr sub_C02B9A
    inc a:$A209
    lda #$10
    and z:$42,x
    jsr sub_C02B9A
    inc a:$A209
    lda #$80
    and z:$43,x
    jsr sub_C02B9A
    inc a:$A209
    lda #$40
    and z:$43,x
    jsr sub_C02B9A
    inc a:$A209
    lda #$20
    and z:$43,x
    jsr sub_C02B9A
    inc a:$A209
    lda #$10
    and z:$43,x
    jsr sub_C02B9A
    inc a:$A209
    lda #$08
    and z:$43,x
    jsr sub_C02B9A
    inc a:$A209
    lda #$04
    and z:$43,x
    jsr sub_C02B9A
    inc a:$A209
    lda #$02
    and z:$43,x
    jsr sub_C02B9A
    inc a:$A209
    lda #$01
    and z:$43,x
    jsr sub_C02B9A
    inc a:$A209
    jsr sub_C02BA5
    plx
    lda #$06
    .i16
    ldx #$0000
@loc_C02B8E:
    xba
    lda z:$42,x
    sta a:$A203,x
    inx
    xba
    dec a
    bne @loc_C02B8E
    rts

sub_C02B9A:
    phx
    beq @loc_C02BA3
    jsr sub_C03275
    jsr (.loword(data_C03297),x)
@loc_C02BA3:
    plx
    rts

sub_C02BA5:
    phx
    lda z:$42,x
    ora z:$43,x
    bne @loc_C02BB8
    .a8
    lda #$00
    xba
    lda f:$7EA202
    asl a
    tax
    jsr (.loword(data_C0339F),x)
@loc_C02BB8:
    plx
    rts

sub_C02BBA:
    jsr sub_C03269
    phx
    lda z:$43,x
    .a8
    and #$02
    beq @loc_C02BC8
    jsl sub_C762A5
@loc_C02BC8:
    plx
    lda z:$43,x
    and #$01
    beq @loc_C02BD8
    jsl sub_C76292
    lda #$80
    tsb a:$A212
@loc_C02BD8:
    rts

sub_C02BD9:
    lda f:HVBJOY
    .a8
    and #$01
    bne sub_C02BD9
    sep #$10
    .i8
    jsl sub_C08000
    rep #$10
    .i16
    rts

sub_C02BEA:
    .i16
    ldy #$0000
    bra loc_C02BF7

sub_C02BEF:
    .i16
    ldy #$0002
    bra loc_C02BF7

sub_C02BF4:
    .i16
    ldy #$0001

loc_C02BF7:
    jsr sub_C02BBA
    rts

sub_C02BFB:
    jsr sub_C03269
    lda z:$43,x
    cmp a:$A204,x
    beq @loc_C02C0E
    jsl sub_C76FA7
    .a8
    lda #$01
    tsb a:$A20A
@loc_C02C0E:
    rts

sub_C02C0F:
    jsr sub_C03269
    lda z:$43,x
    cmp a:$A204,x
    beq @loc_C02C3B
    jsl sub_C7626A
    .a8
    lda #$80
    bit a:$A212
    beq @loc_C02C32
    jsr sub_C01BAF
    jsl sub_C76256
    lda #$80
    trb a:$A212
    bra @loc_C02C3B
@loc_C02C32:
    lda #$01
    tsb a:$A20A
    jsl sub_C76FA7
@loc_C02C3B:
    rts

sub_C02C3C:
    jsr sub_C03269
    lda z:$42,x
    .a8
    bit #$C0
    bne @loc_C02C58
    lda z:$43,x
    bit #$40
    bne @loc_C02C58
    lda a:$A24E
    inc a
    and #$07
    sta a:$A24E
    jsl sub_C76256
@loc_C02C58:
    rts

sub_C02C59:
    jsr sub_C03269
    lda z:$42,x
    .a8
    bit #$C0
    bne @loc_C02C75
    lda z:$43,x
    bit #$40
    bne @loc_C02C75
    lda a:$A24E
    dec a
    and #$07
    sta a:$A24E
    jsl sub_C76256
@loc_C02C75:
    rts

sub_C02C76:
    jsr sub_C03269
    lda z:$42,x
    .a8
    bit #$C0
    bne @loc_C02C99
    lda z:$43,x
    bit #$40
    bne @loc_C02C99
    lda #$00
    xba
    lda a:$A24E
    tax
    lda a:$A24F,x
    dec a
    and #$07
    sta a:$A24F,x
    jsl sub_C76256
@loc_C02C99:
    rts

sub_C02C9A:
    jsr sub_C03269
    lda z:$42,x
    .a8
    bit #$C0
    bne @loc_C02CBD
    lda z:$43,x
    bit #$40
    bne @loc_C02CBD
    lda #$00
    xba
    lda a:$A24E
    tax
    lda a:$A24F,x
    inc a
    and #$07
    sta a:$A24F,x
    jsl sub_C76256
@loc_C02CBD:
    rts

sub_C02CBE:
    jsr sub_C03269
    lda z:$43,x
    cmp a:$A204,x
    beq loc_C02CF2
    .a8
    and #$F0
    bne loc_C02CF2
    lda f:$7EA202
    cmp #$00
    bne @loc_C02CDB
    lda f:$7EA215
    inc a
    beq loc_C02CF2
@loc_C02CDB:
    jsl sub_C757D5
    lda a:$A211
    dec a
    cmp #$FF
    bne @loc_C02CEB
    lda a:$A200
    dec a
@loc_C02CEB:
    sta a:$A211
    jsl sub_C757DC

loc_C02CF2:
    rts

sub_C02CF3:
    jsr sub_C03269
    lda z:$43,x
    cmp a:$A204,x
    beq @loc_C02D26
    .a8
    and #$F0
    bne loc_C02CF2
    lda f:$7EA202
    cmp #$00
    bne @loc_C02D10
    lda f:$7EA215
    inc a
    beq @loc_C02D26
@loc_C02D10:
    jsl sub_C757D5
    lda a:$A211
    inc a
    cmp a:$A200
    bne @loc_C02D1F
    lda #$00
@loc_C02D1F:
    sta a:$A211
    jsl sub_C757DC
@loc_C02D26:
    rts

sub_C02D27:
    lda z:$43
    cmp a:$A204
    beq @loc_C02D35
    jsr sub_C01BA5
    jsl sub_C75F4A
@loc_C02D35:
    rts

sub_C02D36:
    lda f:$0019FE
    beq @loc_C02D4F
    .a8
    lda #$08
    sta a:$A210
    lda a:$A211
    sta a:$A17A
    lda a:$A17B
    sta a:$A211
    bra loc_C02D61
@loc_C02D4F:
    rts

sub_C02D50:
    .a8
    lda #$09
    sta a:$A210
    lda a:$A211
    sta a:$A17B
    lda a:$A17A
    sta a:$A211

loc_C02D61:
    jsr sub_C01BA5
    .a8
    lda #$40
    trb a:$A20A
    lda #$01
    tsb a:$A20A
    rts

sub_C02D6F:
    jsr sub_C03269
    lda z:$43,x
    cmp a:$A204,x
    beq @loc_C02DAC
    .a8
    lda #$08
    bit a:$A212
    bne @loc_C02DA5
    tsb a:$A212
    lda #$40
    and a:$A20A
    bne @loc_C02DAC
    lda a:$A202
    pha
    lda #$06
    sta a:$A202
    jsl sub_C757DC
    pla
    jsr sub_C01BA5
    sta a:$A202
    lda #$40
    tsb a:$A20A
    bra @loc_C02DAC
@loc_C02DA5:
    jsr sub_C01BA5
    jsl sub_C76401
@loc_C02DAC:
    rts

sub_C02DAD:
    lda a:$A20A
    .a8
    bit #$40
    beq @loc_C02DE1
    jsr sub_C03269
    lda z:$43,x
    cmp a:$A204,x
    beq @loc_C02DE1
    jsl sub_C757D5
    lda a:$A211
    beq @loc_C02DD6
    cmp #$01
    beq @loc_C02DCF
    dec a
    dec a
    bra @loc_C02DDA
@loc_C02DCF:
    lda a:$A200
    dec a
    dec a
    bra @loc_C02DDA
@loc_C02DD6:
    lda a:$A200
    dec a
@loc_C02DDA:
    sta a:$A211
    jsl sub_C757DC
@loc_C02DE1:
    rts

sub_C02DE2:
    lda a:$A20A
    .a8
    bit #$40
    beq @loc_C02E13
    jsr sub_C03269
    lda z:$43,x
    cmp a:$A204,x
    beq loc_C02E3C
    jsl sub_C757D5
    lda a:$A211
    cmp #$06
    beq @loc_C02E06
    cmp #$07
    beq @loc_C02E0A
    inc a
    inc a
    bra @loc_C02E0C
@loc_C02E06:
    lda #$01
    bra @loc_C02E0C
@loc_C02E0A:
    lda #$00
@loc_C02E0C:
    sta a:$A211
    jsl sub_C757DC
@loc_C02E13:
    rts

sub_C02E14:
    lda a:$A20A
    .a8
    bit #$40
    beq loc_C02E3C
    jsr sub_C03269
    lda z:$43,x
    cmp a:$A204,x
    beq loc_C02E3C
    jsl sub_C757D5
    lda a:$A211
    dec a
    cmp #$FF
    bne @loc_C02E35
    lda a:$A200
    dec a
@loc_C02E35:
    sta a:$A211
    jsl sub_C757DC

loc_C02E3C:
    rts

sub_C02E3D:
    lda a:$A20A
    .a8
    bit #$40
    beq @loc_C02E64
    jsr sub_C03269
    lda z:$43,x
    cmp a:$A204,x
    beq @loc_C02E64
    jsl sub_C757D5
    lda a:$A211
    inc a
    cmp a:$A200
    bne @loc_C02E5D
    lda #$00
@loc_C02E5D:
    sta a:$A211
    jsl sub_C757DC
@loc_C02E64:
    rts

sub_C02E65:
    jsr sub_C0325A
    beq @loc_C02E7C
    .a8
    lda #$0A
    sta a:$A210
    lda #$01
    tsb a:$A20A
    lda #$20
    trb a:$A212
    jsr sub_C01BA5
@loc_C02E7C:
    rts

sub_C02E7D:
    jsr sub_C03269
    lda a:$A204,x
    .a8
    bit #$80
    bne @loc_C02EA1
    jsl sub_C755D6
    lda a:$A211
    sta f:$307FFF
    lda #$01
    tsb a:$A20A
    lda #$20
    trb a:$A212
    lda #$02
    jsr sub_C029D2
@loc_C02EA1:
    rts

sub_C02EA2:
    jsr sub_C0325A
    beq @loc_C02EBB
    .a8
    lda #$01
    sta a:$A210
    lda a:$A211
    sta f:$307FFF
    lda #$01
    tsb a:$A20A
    jsr sub_C01BAF
@loc_C02EBB:
    rts

sub_C02EBC:
    jsr sub_C0325A
    beq @loc_C02EDA
    jsl sub_C7557A
    lda a:$A212
    .a8
    bit #$04
    beq @loc_C02ED5
    stz a:$A211
    jsl sub_C75F4A
    bra @loc_C02EDA
@loc_C02ED5:
    lda #$01
    tsb a:$A20A
@loc_C02EDA:
    lda #$04
    trb a:$A212
    rts

sub_C02EE0:
    phy
    jsr sub_C0325A
    beq @loc_C02F13
    lda f:$0019FE
    jsl sub_C76BC7
    tay
    jsl sub_C76BB7
    beq @loc_C02F01
    tya
    jsl sub_C76BC7
    tay
    jsl sub_C76BB7
    bne @loc_C02F13
@loc_C02F01:
    tya
    sta f:$0019FE
    .a8
    lda #$07
    sta a:$A210
    jsr sub_C01BA5
    lda #$01
    tsb a:$A20A
@loc_C02F13:
    ply
    rts

sub_C02F15:
    jsr sub_C0325A
    beq @loc_C02F40
    lda a:$A212
    .a8
    bit #$20
    bne @loc_C02F32
    jsr sub_C01BA5
    jsr sub_C01EFD
    jsl sub_C76D5C
    lda #$20
    tsb a:$A212
    bra @loc_C02F40
@loc_C02F32:
    jsl sub_C76CA7
    lda #$01
    tsb a:$A20A
    lda #$20
    trb a:$A212
@loc_C02F40:
    rts

sub_C02F41:
    jsr sub_C0325A
    beq @loc_C02F82
    jsr sub_C01BAA
    lda a:$A212
    .a8
    bit #$20
    bne @loc_C02F6B
    lda a:$A136
    beq @loc_C02F5A
    sec
    sbc #$04
    bcs @loc_C02F5B
@loc_C02F5A:
    dec a
@loc_C02F5B:
    and #$0F
    sta a:$A136
    jsl sub_C75217
    lda #$04
    tsb a:$A20A
    bra @loc_C02F82
@loc_C02F6B:
    lda a:$A211
    dec a
    cmp #$FF
    bne @loc_C02F77
    lda a:$A200
    dec a
@loc_C02F77:
    sta a:$A211
    jsl sub_C76C45
    jsl sub_C7503D
@loc_C02F82:
    rts

sub_C02F83:
    jsr sub_C0325A
    beq @loc_C02FC7
    jsr sub_C01BAA
    lda a:$A212
    .a8
    bit #$20
    bne @loc_C02FB1
    lda a:$A136
    cmp #$0F
    beq @loc_C02FA0
    clc
    adc #$04
    cmp #$10
    bcc @loc_C02FA1
@loc_C02FA0:
    inc a
@loc_C02FA1:
    and #$0F
    sta a:$A136
    jsl sub_C75217
    lda #$04
    tsb a:$A20A
    bra @loc_C02FC7
@loc_C02FB1:
    lda a:$A211
    inc a
    cmp a:$A200
    bne @loc_C02FBC
    lda #$00
@loc_C02FBC:
    sta a:$A211
    jsl sub_C76C45
    jsl sub_C7503D
@loc_C02FC7:
    rts

sub_C02FC8:
    jsr sub_C0325A
    beq @loc_C02FE9
    lda a:$A212
    .a8
    bit #$20
    bne @loc_C02FE9
    lda a:$A136
    dec a
    and #$0F
    sta a:$A136
    jsl sub_C75217
    lda #$04
    tsb a:$A20A
    jsr sub_C01BAA
@loc_C02FE9:
    rts

sub_C02FEA:
    jsr sub_C0325A
    beq @loc_C0300B
    lda a:$A212
    .a8
    bit #$20
    bne @loc_C0300B
    lda a:$A136
    inc a
    and #$0F
    sta a:$A136
    jsl sub_C75217
    lda #$04
    tsb a:$A20A
    jsr sub_C01BAA
@loc_C0300B:
    rts

sub_C0300C:
    .a8
    lda #$80
    bit a:$A212
    beq sub_C0305A
    trb a:$A212
    jsr sub_C01BAF
    jsl sub_C76FB7
    jsl sub_C76DFC
    jsl sub_C76E17
    jsl sub_C76F29
    lda #$02
    tsb a:$A20A
    rts

sub_C0302F:
    jsl sub_C76FA7
    jsr sub_C0325A
    beq @loc_C03042
    .a8
    lda #$01
    tsb a:$A20A
    lda #$20
    trb a:$A212
@loc_C03042:
    rts

sub_C03043:
    .a8
    lda #$20
    bit a:$A212
    beq sub_C0305A
    pha
    jsr sub_C01EFD
    pla
    trb a:$A212
    jsr sub_C01BAF
    jsl sub_C76D57
    rts

sub_C0305A:
    jsr sub_C0325A
    beq @loc_C03069
    .a8
    lda #$01
    tsb a:$A20A
    lda #$20
    trb a:$A212
@loc_C03069:
    rts

sub_C0306A:
    .a8
    lda #$00
    sta a:$A210
    jsr sub_C01BAF
    lda #$01
    tsb a:$A20A
    rts

sub_C03078:
    jsr sub_C03269
    lda z:$42,x
    .a8
    and #$C0
    cmp #$80
    bne loc_C030FE
    lda z:$43,x
    and #$C0
    bne loc_C030FE
    lda #$03
    bra loc_C030CA

sub_C0308D:
    jsr sub_C03269
    lda z:$42,x
    .a8
    and #$C0
    bne loc_C030FE
    lda z:$43,x
    and #$C0
    cmp #$80
    bne loc_C030FE
    lda #$02
    bra loc_C030CA

sub_C030A2:
    jsr sub_C03269
    lda z:$42,x
    .a8
    and #$C0
    cmp #$40
    bne loc_C030FE
    lda z:$43,x
    and #$C0
    bne loc_C030FE
    lda #$01
    bra loc_C030CA

sub_C030B7:
    jsr sub_C03269
    lda z:$42,x
    .a8
    and #$C0
    bne loc_C030FE
    lda z:$43,x
    and #$C0
    cmp #$40
    bne loc_C030FE
    lda #$00

loc_C030CA:
    pha
    xba
    lda a:$A1D8
    .a8
    cmp #$04
    bne @loc_C030D7
    xba
    sta a:$A1D8
@loc_C030D7:
    pla
    sta a:$A1D7
    cmp a:$A1D8
    bne loc_C030FE
    sta a:$A1D8
    pha
    lda #$40
    bit a:$A212
    bne @loc_C030F6
    tsb a:$A212
    jsr sub_C01BAA
    pla
    sta a:$A211
    pha
@loc_C030F6:
    pla
    jsl sub_C757DC
    jsr sub_C0314B

loc_C030FE:
    rts

sub_C030FF:
    jsr sub_C03269
    lda z:$42,x
    ora z:$43,x
    bne @loc_C03133
    lda a:$A203,x
    ora a:$A204,x
    .a8
    and #$C0
    beq @loc_C03133
    jsr sub_C01BA5
    jsl sub_C757D5
    jsl sub_C76ED6
    jsl sub_C76DFC
    stz a:$A180
    lda #$04
    sta a:$A1D8
    lda #$02
    tsb a:$A20A
    lda #$40
    trb a:$A212
@loc_C03133:
    rts

sub_C03134:
    jsr sub_C03269
    lda z:$42,x
    cmp a:$A203,x
    beq @loc_C0314A
    jsr sub_C01BA5
    jsl sub_C76F69
    .a8
    lda #$80
    tsb a:$A212
@loc_C0314A:
    rts

sub_C0314B:
    jsr sub_C03269
    phx
    lda z:$43,x
    cmp a:$A204,x
    beq @loc_C0317C
    ora z:$42,x
    .a8
    and #$C0
    beq @loc_C0317C
    lda z:$43,x
    bit #$01
    beq @loc_C03169
    jsl sub_C76E8B
    jsr sub_C01BAA
@loc_C03169:
    plx
    lda z:$43,x
    cmp a:$A204,x
    beq @loc_C0317C
    bit #$02
    beq @loc_C0317C
    jsl sub_C76E8F
    jsr sub_C01BAA
@loc_C0317C:
    plx
    rts

sub_C0317E:
    .a8
    lda #$40
    trb a:$A20A
    lda #$08
    trb a:$A212
    lda #$01
    tsb a:$A20A
    rts

sub_C0318E:
    jsr sub_C03269
    lda a:$A204,x
    .a8
    and #$80
    bne loc_C031B5
    lda a:$A1CC
    cmp #$06
    beq loc_C031B5
    jsl sub_C750E0
    bcs loc_C031B5
    jsl sub_C75124
    inc a:$A157
    inc a:$A157
    inc a:$A1CC
    jsr sub_C01BA5

loc_C031B5:
    rts

sub_C031B6:
    jsr sub_C03269
    lda a:$A204,x
    .a8
    and #$20
    bne loc_C031E1
    bra loc_C031CC

sub_C031C2:
    jsr sub_C03269
    lda a:$A204,x
    .a8
    and #$40
    bne loc_C031E1

loc_C031CC:
    lda a:$A1CC
    beq loc_C031B5
    dec a:$A157
    dec a:$A157
    jsl sub_C75119
    dec a:$A1CC
    jsr sub_C01BAF

loc_C031E1:
    rts

sub_C031E2:
    jsr sub_C03269
    lda a:$A204,x
    .a8
    and #$10
    bne @loc_C0320F
    lda a:$A1CC
    beq @loc_C0320A
    jsl sub_C7507F
    jsl sub_C75162
    lda a:$A171
    beq @loc_C0320A
    lda #$07
    jsr sub_C029D2
    lda #$01
    tsb a:$A20A
    bra @loc_C0320F
@loc_C0320A:
    lda #$03
    jsr sub_C029D2
@loc_C0320F:
    rts

sub_C03210:
    jsr sub_C0324A
    lda a:$A159
    sec
    .a8
    sbc #$08
    cmp #$13
    bcs loc_C03230
    lda #$DB
    bra loc_C03230

sub_C03221:
    jsr sub_C0324A
    lda a:$A159
    clc
    .a8
    adc #$08
    cmp #$E0
    bcc loc_C03230
    lda #$13

loc_C03230:
    sta a:$A159
    jsl sub_C7503D
    jsr sub_C03269
    lda z:$43,x
    .a8
    and #$0C
    bne @loc_C03243
    jsr sub_C01BAA
@loc_C03243:
    rts

sub_C03244:
    .a8
    lda #$03
    sta a:$A201
    rts

sub_C0324A:
    jsr sub_C03269
    lda a:$A204,x
    .a8
    and #$0F
    bne @loc_C03259
    lda #$F2
    sta a:$A201
@loc_C03259:
    rts

sub_C0325A:
    .a8
    lda #$00
    xba
    lda f:$0019FD
    asl a
    tax
    lda z:$43,x
    cmp a:$A204,x
    rts

sub_C03269:
    pha
    .a8
    lda #$00
    xba
    lda f:$0019FD
    asl a
    tax
    pla
    rts

sub_C03275:
    .a8
    lda #$00
    xba
    lda a:$A209
    sta a:$A173
    asl a
    asl a
    asl a
    clc
    adc a:$A173
    adc a:$A173
    adc a:$A173
    adc f:$7EA202
    rep #$20
    .a16
    asl a
    tax
    sep #$20
    .a8
    rts

sub_C03296:
    rts

data_C03297:
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C02BEA)
    .addr .loword(sub_C03078)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C02BEF)
    .addr .loword(sub_C030A2)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03134)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C02D50)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03134)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C02D36)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C02D27)
    .addr .loword(sub_C02E65)
    .addr .loword(sub_C02EBC)
    .addr .loword(sub_C0318E)
    .addr .loword(sub_C02F15)
    .addr .loword(sub_C02BFB)
    .addr .loword(sub_C0308D)
    .addr .loword(sub_C02EE0)
    .addr .loword(sub_C02D6F)
    .addr .loword(sub_C02D6F)
    .addr .loword(sub_C02E7D)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C0305A)
    .addr .loword(sub_C0306A)
    .addr .loword(sub_C031C2)
    .addr .loword(sub_C03043)
    .addr .loword(sub_C02BF4)
    .addr .loword(sub_C030B7)
    .addr .loword(sub_C0305A)
    .addr .loword(sub_C0317E)
    .addr .loword(sub_C0317E)
    .addr .loword(sub_C02EA2)
    .addr .loword(sub_C02CBE)
    .addr .loword(sub_C0305A)
    .addr .loword(sub_C0306A)
    .addr .loword(sub_C031B6)
    .addr .loword(sub_C03043)
    .addr .loword(sub_C02C0F)
    .addr .loword(sub_C0300C)
    .addr .loword(sub_C0305A)
    .addr .loword(sub_C0317E)
    .addr .loword(sub_C0317E)
    .addr .loword(sub_C02EA2)
    .addr .loword(sub_C02D27)
    .addr .loword(sub_C02E65)
    .addr .loword(sub_C02EBC)
    .addr .loword(sub_C031E2)
    .addr .loword(sub_C02F15)
    .addr .loword(sub_C02BFB)
    .addr .loword(sub_C0302F)
    .addr .loword(sub_C02EE0)
    .addr .loword(sub_C02D6F)
    .addr .loword(sub_C02D6F)
    .addr .loword(sub_C02E7D)
    .addr .loword(sub_C02CBE)
    .addr .loword(sub_C02CBE)
    .addr .loword(sub_C02CBE)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C02F41)
    .addr .loword(sub_C02C3C)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C02DAD)
    .addr .loword(sub_C02DAD)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C02CF3)
    .addr .loword(sub_C02CF3)
    .addr .loword(sub_C02CF3)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C02F83)
    .addr .loword(sub_C02C59)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C02DE2)
    .addr .loword(sub_C02DE2)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03210)
    .addr .loword(sub_C02FC8)
    .addr .loword(sub_C02C76)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C02E14)
    .addr .loword(sub_C02E14)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03221)
    .addr .loword(sub_C02FEA)
    .addr .loword(sub_C02C9A)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C02E3D)
    .addr .loword(sub_C02E3D)
    .addr .loword(sub_C03296)

data_C0339F:
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03244)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C030FF)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)
    .addr .loword(sub_C03296)

data_C033B5:
    .incbin "rom/C033B5.bin", $0, $1

data_C033B6:
    .incbin "rom/C033B5.bin", $1, $1A

data_C033D0:
    .incbin "rom/C033B5.bin", $1B, $20

Text_TitleHelp:
    .incbin "assets/event/title_help.bin"
    .incbin "rom/C036A2.bin"
