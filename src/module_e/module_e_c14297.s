; module_e/module_e_c14297.s
; C1:4297-C1:4D0F
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export sub_C14297, sub_C1433E, sub_C143B6, sub_C143D3, sub_C143F1, sub_C144A1, sub_C144B3
.export sub_C14514, sub_C1453C, sub_C145E0, sub_C146C3, sub_C14720, sub_C14738, sub_C14761
.export sub_C14801, sub_C1481F, sub_C14892, sub_C1493A, sub_C14993, sub_C149EC, sub_C14AA8
.export sub_C14C30, sub_C14CE5, sub_C14CFA

sub_C14297:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0005
    tcd
    tcs
    lda $06,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    sta z:$01
    xba
    sta z:$05
    xba
    sty z:$03
    stx z:$06
    rep #$20
    .a16
    and #$00F0
    lsr a
    lsr a
    lsr a
    clc
    adc z:$06
    tax
    lda z:$01
    and #$000F
    inc a
    sta z:$01
    ldy #$0000
@loc_C142CF:
    lda [$03],y
    sta a:$0000,x
    iny
    iny
    inx
    inx
    dec z:$01
    bne @loc_C142CF
    plb
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

sub_C142E6:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda $05,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    stx z:$01
    sta z:$05
    and #$00FF
    sta z:$03
    lda z:$05
    xba
    and #$00FF
    sec
    sbc z:$03
    beq @loc_C14334
    bcc @loc_C14334
    sta z:$05
    asl z:$03
    clc
    txa
    adc z:$03
    tax
    lda a:$0000,x
    sta z:$03
@loc_C14323:
    lda a:$0002,x
    sta a:$0000,x
    inx
    inx
    dec z:$05
    bne @loc_C14323
    lda z:$03
    sta a:$0000,x
@loc_C14334:
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

sub_C1433E:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda $05,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    stx z:$01
    sta z:$05
    and #$00FF
    sta z:$03
    lda z:$05
    xba
    and #$00FF
    sta z:$05
    sec
    sbc z:$03
    beq @loc_C1438E
    bcc @loc_C1438E
    sta z:$03
    asl z:$05
    clc
    txa
    adc z:$05
    tax
    lda a:$0000,x
    sta z:$05
@loc_C1437D:
    dex
    dex
    lda a:$0000,x
    sta a:$0002,x
    dec z:$03
    bne @loc_C1437D
    lda z:$05
    sta a:$0000,x
@loc_C1438E:
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

sub_C14398:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    txa
    sec
    sbc a:$8424
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    and #$0007
    plb
    plp
    pld
    rts

sub_C143B6:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    txa
    clc
    adc #$0200
    tay
    lda #$0020
    jsr sub_C14761
    plb
    plp
    pld
    rts

sub_C143D3:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    txa
    clc
    adc #$0200
    txy
    tax
    lda #$0020
    jsr sub_C14761
    plb
    plp
    pld
    rts

sub_C143F1:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda #$0000
    .i16
    ldx #$0060
    jsr sub_C13D48
    stx a:$8432
    sep #$20
    .a8
    lda #$0F
    sta a:$0000,x
    lda #$30
    sta a:$0030,x
    lda #$E0
    sta a:$0032,x
    ldx #$0100
    jsr sub_C13D29
    rep #$20
    .a16
    stx a:$8426
    txa
    clc
    adc #$0004
    sta a:$8428
    tax
    ldy #$003E
@loc_C14435:
    clc
    adc #$0004
    sta a:$0000,x
    tax
    dey
    bne @loc_C14435
    stz a:$0000,x
    stz a:$842E
    lda #$842E
    sta a:$8430
    stz a:$842A
    lda #$842A
    sta a:$842C
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_C1445D:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    .i16
    ldx #$FCC2
    stx z:$02
    lda #$DC
    sta z:$04
    lda #$26
    sta z:$01
@loc_C1447C:
    lda [$02]
    jsr sub_C144B3
    ldy #$0001
    lda [$02],y
    sta a:$0002,x
    stz a:$0003,x
    jsr sub_C14514
    ldx z:$02
    inx
    inx
    stx z:$02
    dec z:$01
    bne @loc_C1447C
    plb
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_C144A1:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    ldx a:$8432
    plb
    plp
    pld
    rts

sub_C144B3:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    ldx a:$8428
    beq @loc_C144F3
    and #$00FF
    pha
    lda a:$0000,x
    sta a:$8428
    pla
    sta a:$0000,x
    txy
    tax
    lda f:data_DCFC8E,x
    and #$00FF
    beq @loc_C144E6
    cmp #$0001
    beq @loc_C144E6
    tax
@loc_C144E6:
    txa
    clc
    adc a:$8432
    tax
    lda a:$0000,x
    sta a:$0002,y
    tyx
@loc_C144F3:
    plb
    plp
    pld
    rts

sub_C144F7:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    txa
    beq @loc_C14510
    lda a:$8428
    sta a:$0000,x
    stx a:$8428
@loc_C14510:
    plb
    plp
    pld
    rts

sub_C14514:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    txa
    beq @loc_C14538
    sec
    sbc a:$8426
    sep #$20
    .a8
    ldy a:$8430
    sta a:$0001,y
    stz a:$0001,x
    rep #$20
    .a16
    stx a:$8430
@loc_C14538:
    plb
    plp
    pld
    rts

sub_C1453C:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda #$2100
    sta z:$01
    lda #$0000
    sta z:$03
    .i16
    ldy #$842A
@loc_C1455D:
    lda a:$0001,y
    and #$00FF
    beq @loc_C14598
    clc
    adc a:$8426
    tay
    pha
    lda a:$0000,y
    and #$00FF
    tax
    lda a:$0002,y
    sep #$20
    .a8
    txy
    bne @loc_C14583
    ldx a:$8432
    sta a:$0000,x
    tyx
    ora #$80
@loc_C14583:
    sta [$01],y
    lda f:data_DCFC8E,x
    beq @loc_C14593
    cmp #$01
    bne @loc_C14590
    iny
@loc_C14590:
    xba
    sta [$01],y
@loc_C14593:
    ply
    rep #$20
    .a16
    bra @loc_C1455D
@loc_C14598:
    ldy #$842E
@loc_C1459B:
    lda a:$0001,y
    and #$00FF
    beq @loc_C145D6
    clc
    adc a:$8426
    tay
    pha
    lda a:$0000,y
    and #$00FF
    tax
    lda a:$0002,y
    sep #$20
    .a8
    txy
    bne @loc_C145C1
    ldx a:$8432
    sta a:$0000,x
    tyx
    ora #$80
@loc_C145C1:
    sta [$01],y
    lda f:data_DCFC8E,x
    beq @loc_C145D1
    cmp #$01
    bne @loc_C145CE
    iny
@loc_C145CE:
    xba
    sta [$01],y
@loc_C145D1:
    ply
    rep #$20
    .a16
    bra @loc_C1459B
@loc_C145D6:
    plb
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_C145E0:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda a:$8432
    sta z:$01
    .i16
    ldy #$842A
@loc_C145F8:
    lda a:$0001,y
    and #$00FF
    beq @loc_C1463C
    clc
    adc a:$8426
    tax
    pha
    lda a:$0000,x
    and #$00FF
    tay
    lda a:$0002,x
    sep #$20
    .a8
    sta ($01),y
    tyx
    lda f:data_DCFC8E,x
    beq @loc_C14637
    cmp #$01
    bne @loc_C14625
    iny
    xba
    sta ($01),y
    bra @loc_C14637
@loc_C14625:
    lda ($01),y
    rep #$20
    .a16
    pha
    lda f:data_DCFC8E,x
    and #$00FF
    tay
    pla
    sta ($01),y
    sep #$20
    .a8
@loc_C14637:
    ply
    rep #$20
    .a16
    bra @loc_C145F8
@loc_C1463C:
    ldy #$842E
@loc_C1463F:
    lda a:$0001,y
    and #$00FF
    beq @loc_C14691
    clc
    adc a:$8426
    tax
    pha
    cpy #$842E
    beq @loc_C1465B
    lda a:$8428
    sta a:$0000,y
    sty a:$8428
@loc_C1465B:
    lda a:$0000,x
    and #$00FF
    tay
    lda a:$0002,x
    sep #$20
    .a8
    sta ($01),y
    tyx
    lda f:data_DCFC8E,x
    beq @loc_C1468C
    cmp #$01
    bne @loc_C1467A
    iny
    xba
    sta ($01),y
    bra @loc_C1468C
@loc_C1467A:
    lda ($01),y
    rep #$20
    .a16
    pha
    lda f:data_DCFC8E,x
    and #$00FF
    tay
    pla
    sta ($01),y
    sep #$20
    .a8
@loc_C1468C:
    ply
    rep #$20
    .a16
    bra @loc_C1463F
@loc_C14691:
    cpy #$842E
    beq @loc_C1469F
    lda a:$8428
    sta a:$0000,y
    sty a:$8428
@loc_C1469F:
    stz a:$842E
    lda #$842E
    sta a:$8430
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_C146B0:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    jsl Stub_Random_Next
    plb
    plp
    pld
    rts

sub_C146C3:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0002
    tcd
    tcs
    lda $03,s
    and #$00FF
    bne @loc_C146D9
    lda #$0100
@loc_C146D9:
    sta z:$01
    dec a
    beq @loc_C146FD
    tax
    jsr sub_C14720
    sec
    sbc #$0008
    eor #$FFFF
    inc a
    tay
    lda #$01FF
@loc_C146EE:
    lsr a
    dey
    bne @loc_C146EE
    sta z:$03
@loc_C146F4:
    jsr sub_C146B0
    and z:$03
    cmp z:$01
    bcs @loc_C146F4
@loc_C146FD:
    sep #$20
    .a8
    sta $04,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_C14708:
    phd
    php
    rep #$30
    .a16
    .i16
    and #$000F
    tax
    lda #$0001
    cpx #$0000
    beq @loc_C1471C
@loc_C14718:
    asl a
    dex
    bne @loc_C14718
@loc_C1471C:
    tax
    plp
    pld
    rts

sub_C14720:
    phd
    php
    rep #$20
    .a16
    txa
    .i16
    ldx #$0010
@loc_C14728:
    asl a
    bcs @loc_C14733
    dex
    bne @loc_C14728
    lda #$FFFF
    bra @loc_C14735
@loc_C14733:
    txa
    dec a
@loc_C14735:
    plp
    pld
    rts

sub_C14738:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    pha
    sta a:$0000,x
    tya
    and #$01
    beq @loc_C1474B
    inx
    dey
    beq @loc_C1475B
@loc_C1474B:
    lda $01,s
    xba
    lda $01,s
    rep #$20
    .a16
@loc_C14752:
    sta a:$0000,x
    inx
    inx
    dey
    dey
    bne @loc_C14752
@loc_C1475B:
    sep #$20
    .a8
    pla
    plp
    pld
    rts

sub_C14761:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    cmp #$0000
    beq @loc_C14796
    bit #$0001
    beq @loc_C14785
    pha
    sep #$20
    .a8
    lda a:$0000,x
    sta a:$0000,y
    rep #$20
    .a16
    inx
    iny
    pla
    dec a
    beq @loc_C14796
@loc_C14785:
    lsr a
    sta z:$01
@loc_C14788:
    lda a:$0000,x
    sta a:$0000,y
    inx
    inx
    iny
    iny
    dec z:$01
    bne @loc_C14788
@loc_C14796:
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_C1479D:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    rep #$20
    .a16
    ldx z:$12
    beq @loc_C147E2
    lda z:$0C
    sta z:$01
    lda z:$0E
    sta z:$03
    lda z:$10
    sta z:$05
    .i16
    ldy #$0000
    txa
    bit #$0001
    beq @loc_C147D7
    sep #$20
    .a8
    lda [$04],y
    sta [$01],y
    rep #$20
    .a16
    iny
    txa
    dec a
    beq @loc_C147E2
@loc_C147D7:
    lsr a
    tax
@loc_C147D9:
    lda [$04],y
    sta [$01],y
    iny
    iny
    dex
    bne @loc_C147D9
@loc_C147E2:
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

sub_C147EC:
    phd
    php
    rep #$30
    .a16
    .i16
    bit #$0080
    beq @loc_C147FA
    ora #$FF00
    bra @loc_C147FD
@loc_C147FA:
    and #$00FF
@loc_C147FD:
    tax
    plp
    pld
    rts

sub_C14801:
    jsl sub_D3F831
    rts

sub_C14806:
    jsl sub_D3F97F
    rts

sub_C1480B:
    jsl sub_D3FD0D
    rts

sub_C14810:
    jsl sub_D3FD3F
    rts

sub_C14815:
    jsl sub_D3FE39
    rts

sub_C1481A:
    jsl sub_D3FFB9
    rts

sub_C1481F:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda #$8438
    sec
    sbc #$8200
    tax
    jsr sub_C13BD3
    lda #$0F03
    jsr sub_C13D8F
    jsl sub_D3F4F1
    stx a:$8436
    plb
    plp
    pld
    rts

sub_C14848:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    rep #$20
    .a16
    lda #$F0F0
    sta a:oamBuffer
    .i16
    ldx #$0800
    ldy #$0801
    lda #$005E
    mvn $000000,$000000
    lda #$0000
    sta a:oamHighBuffer
    ldx #$0A00
    ldy #$0A01
    lda #$0004
    mvn $000000,$000000
    lda #$0060
    sta f:oamIndex
    lda #$0006
    sta f:$00005A
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_C14892:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    lda f:eventFlags+247
    and #$000F
    beq @loc_C148D5
    dec a
    asl a
    tax
    lda f:data_DCFE8A,x
    ldx a:$8436
    sta a:lastDoor,x
    cmp a:fadeTargetColour,x
    bcs @loc_C148BF
    sta a:fadeTargetColour,x
@loc_C148BF:
    sep #$20
    .a8
    jsr sub_C14848
    ldx a:$8436
    jsl sub_D3F79F
    lda f:nmiRequest
    ora #$08
    sta f:nmiRequest
@loc_C148D5:
    plb
    plp
    pld
    rts

sub_C148D9:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    stz z:$01
    and #$00FF
    bit #$0080
    beq @loc_C148FF
    sec
    sbc #$0080
    beq @loc_C148FF
    dec z:$01
@loc_C148FF:
    bit #$0040
    beq @loc_C1490C
    sec
    sbc #$0080
    eor #$FFFF
    inc a
@loc_C1490C:
    asl a
    tax
    lda f:data_DCFEA8,x
    asl z:$01
    bcc @loc_C14919
    ora #$FF00
@loc_C14919:
    plb
    sep #$20
    .a8
    sta $02,s
    pla
    pla
    plp
    pld
    rts

sub_C14923:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    clc
    adc #$40
    jsr sub_C148D9
    plb
    plp
    pld
    rts

sub_C1493A:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    xba
    sta z:$02
    xba
    jsr sub_C148D9
    cmp #$00
    beq @loc_C1497B
    xba
    sta z:$01
    xba
    xba
    lda z:$02
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$01
    bcc @loc_C1498B
    rep #$20
    .a16
    eor #$FFFF
    inc a
    sep #$20
    .a8
    bra @loc_C1498B
@loc_C1497B:
    xba
    bmi @loc_C14985
    beq @loc_C1498B
    lda z:$02
    xba
    bra @loc_C1498B
@loc_C14985:
    lda z:$02
    eor #$FF
    inc a
    xba
@loc_C1498B:
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts

sub_C14993:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    xba
    sta z:$02
    xba
    jsr sub_C14923
    cmp #$00
    beq @loc_C149D4
    xba
    sta z:$01
    xba
    xba
    lda z:$02
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$01
    bcc @loc_C149E4
    rep #$20
    .a16
    eor #$FFFF
    inc a
    sep #$20
    .a8
    bra @loc_C149E4
@loc_C149D4:
    xba
    bmi @loc_C149DE
    beq @loc_C149E4
    lda z:$02
    xba
    bra @loc_C149E4
@loc_C149DE:
    lda z:$02
    eor #$FF
    inc a
    xba
@loc_C149E4:
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts

sub_C149EC:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0007
    tcd
    tcs
    lda $08,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    sta z:$01
    stz z:$02
    txa
    bpl @loc_C14A12
    eor #$FFFF
    inc a
    dec z:$02
@loc_C14A12:
    sta z:$04
    sep #$20
    .a8
    lda z:$01
    jsr sub_C148D9
    cmp #$00
    beq @loc_C14A7C
    xba
    eor z:$02
    sta z:$02
    xba
    sta z:$09
    xba
    lda z:$04
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$02
    rep #$20
    .a16
    bcc @loc_C14A43
    eor #$FFFF
    inc a
@loc_C14A43:
    sta z:$06
    sep #$20
    .a8
    stz z:$08
    xba
    and #$80
    beq @loc_C14A50
    dec z:$08
@loc_C14A50:
    ldx z:$07
    lda z:$05
    beq @loc_C14A78
    xba
    lda z:$09
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$02
    rep #$20
    .a16
    bcc @loc_C14A72
    eor #$FFFF
    inc a
@loc_C14A72:
    clc
    adc z:$07
    tax
    sep #$20
    .a8
@loc_C14A78:
    lda z:$06
    bra @loc_C14A99
@loc_C14A7C:
    xba
    bmi @loc_C14A87
    beq @loc_C14A96
    ldx z:$04
    lda #$00
    bra @loc_C14A99
@loc_C14A87:
    rep #$20
    .a16
    lda z:$04
    eor #$FFFF
    inc a
    tax
    sep #$20
    .a8
    lda #$00
    bra @loc_C14A99
@loc_C14A96:
    ldx #$0000
@loc_C14A99:
    plb
    rep #$20
    .a16
    sta $08,s
    tsc
    clc
    adc #$0007
    tcs
    pla
    plp
    pld
    rts

sub_C14AA8:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0007
    tcd
    tcs
    lda $08,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    sta z:$01
    stz z:$02
    txa
    bpl @loc_C14ACE
    eor #$FFFF
    inc a
    dec z:$02
@loc_C14ACE:
    sta z:$04
    sep #$20
    .a8
    lda z:$01
    jsr sub_C14923
    cmp #$00
    beq @loc_C14B38
    xba
    eor z:$02
    sta z:$02
    xba
    sta z:$09
    xba
    lda z:$04
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$02
    rep #$20
    .a16
    bcc @loc_C14AFF
    eor #$FFFF
    inc a
@loc_C14AFF:
    sta z:$06
    sep #$20
    .a8
    stz z:$08
    xba
    and #$80
    beq @loc_C14B0C
    dec z:$08
@loc_C14B0C:
    ldx z:$07
    lda z:$05
    beq @loc_C14B34
    xba
    lda z:$09
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$02
    rep #$20
    .a16
    bcc @loc_C14B2E
    eor #$FFFF
    inc a
@loc_C14B2E:
    clc
    adc z:$07
    tax
    sep #$20
    .a8
@loc_C14B34:
    lda z:$06
    bra @loc_C14B55
@loc_C14B38:
    xba
    bmi @loc_C14B43
    beq @loc_C14B52
    ldx z:$04
    lda #$00
    bra @loc_C14B55
@loc_C14B43:
    rep #$20
    .a16
    lda z:$04
    eor #$FFFF
    inc a
    tax
    sep #$20
    .a8
    lda #$00
    bra @loc_C14B55
@loc_C14B52:
    ldx #$0000
@loc_C14B55:
    plb
    rep #$20
    .a16
    sta $08,s
    tsc
    clc
    adc #$0007
    tcs
    pla
    plp
    pld
    rts
    .res 156, $FF

data_C14C00:
    .incbin "rom/C14C00.bin"
@loc_C14C06:
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    .a8
    adc #$02
    sta z:$01
    rep #$20
    .a16
    tya
    sec
    sbc z:$03
    phx
    tax
    lda z:$01
    mvn $000000,$000000
    plx
    inc a
    sep #$20
    .a8
@loc_C14C21:
    plb
    jsl sub_C14CC0
    phb
    bne @loc_C14C06
    mvn $000000,$000000
    inc a
    xba
    bra @loc_C14C21

sub_C14C30:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0031
    tcd
    tcs
    lda $32,s
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    rep #$20
    .a16
    phy
    phx
    pha
    tdc
    clc
    adc #$0008
    tay
    ldx #$4C06
    lda #$0029
    mvn $C10000,$000000
    pla
    sep #$20
    .a8
    pha
    plb
    sta z:$2D
    xba
    sta z:$2C
    sta z:$1D
    sta z:$1E
    stz z:$02
    rep #$20
    .a16
    lda $01,s
    tax
    lda a:$0002,x
    xba
    clc
    adc $03,s
    sta z:$05
    sep #$20
    .a8
    lda a:$0000,x
    clc
    adc z:$2A
    sta z:$2A
    lda #$00
    xba
    lda a:$0000,x
    tax
    lda f:data_C14C00,x
    sta z:$07
    plx
    ply
    lda #$C1
    pha
    rep #$20
    .a16
    clc
    txa
    adc #$0004
    tax
    lda #$4CB3
    pha
    sep #$20
    .a8
    lda #$00
    pha
    rep #$20
    .a16
    tdc
    clc
    adc #$0023
    pha
    sep #$20
    .a8
    lda #$00
    xba
    rtl

sub_C14CB4:
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0033
    tcs
    plp
    pld
    rts

sub_C14CC0:
    lda a:$0000,x
    inx
    cpy z:$05
    bcs @loc_C14CE1
    .a8
    bit #$80
    beq @loc_C14CE0
    and #$7F
    pha
    and z:$07
    xba
    lda a:$0000,x
    inx
    rep #$20
    .a16
    inc a
    sta z:$03
    sep #$20
    .a8
    pla
    rep #$02
@loc_C14CE0:
    rtl
@loc_C14CE1:
    pla
    pla
    pla
    rtl

sub_C14CE5:
    rep #$10
    .i16
    rep #$20
    .a16
    lda #$01FF
    tcs
    sep #$20
    .a8
    lda #$00
    pha
    plb
    jsr sub_C14D0F
    jml Boot_Main

sub_C14CFA:
    rep #$10
    .i16
    rep #$20
    .a16
    lda #$01FF
    tcs
    sep #$20
    .a8
    lda #$00
    pha
    plb
    jsr sub_C14D0F
    jml Boot_MainAlternate
