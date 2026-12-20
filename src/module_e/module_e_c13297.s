; module_e/module_e_c13297.s
; C1:3297-C1:4297
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export sub_C1376A, sub_C137E7, sub_C1386F, sub_C138EA, sub_C1392B, sub_C1395B, sub_C13B3C
.export sub_C13BD3, sub_C13D29, sub_C13D48, sub_C13D7D, sub_C13D8F, sub_C1402F, sub_C14090
.export sub_C140E5, sub_C14118, sub_C1412A, sub_C141A5, sub_C141E1

sub_C13297:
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
    stx z:$02
    sty z:$04
    sta z:$01
    lda a:$0000,y
    rep #$20
    .a16
    and #$00FF
    xba
    asl a
    tax
    sep #$20
    .a8
    lda f:actors+384,x
    cmp #$57
    bcc @loc_C132CF
    cmp #$80
    bcs @loc_C132CF
    lda z:$01
    ldx z:$02
    jsr sub_C13113
    bra @loc_C132D6
@loc_C132CF:
    lda z:$01
    ldx z:$02
    jsr sub_C131E4
@loc_C132D6:
    ldy z:$02
    lda #$08
    sta z:$06
@loc_C132DC:
    ldx a:$0000,y
    beq @loc_C132E6
    phy
    jsr sub_C14240
    ply
@loc_C132E6:
    iny
    iny
    dec z:$06
    bne @loc_C132DC
    jsr sub_C12FE4
    ldy z:$02
    lda #$08
    sta z:$06
@loc_C132F5:
    ldx a:$0000,y
    beq @loc_C132FF
    phy
    jsr sub_C143B6
    ply
@loc_C132FF:
    iny
    iny
    dec z:$06
    bne @loc_C132F5
    ldx z:$02
    rep #$20
    .a16
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

sub_C13312:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    jsl sub_C0641A
    plp
    pld
    rts

sub_C1331F:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    jsl sub_C0641D
    plp
    pld
    rts

sub_C1332C:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$000E
    tcd
    tcs
    stx z:$05
    sty z:$07
    lda a:$0026,y
    and #$0004
    asl a
    asl a
    asl a
    asl a
    sta z:$01
    lda a:$0028,y
    and #$0600
    lsr a
    xba
    sep #$20
    .a8
    xba
    lda #$05
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    inc a
    clc
    adc z:$01
    sta z:$01
    lda #$0000
    .i16
    ldx #$0028
    jsr sub_C13D48
    stx z:$03
    ldx z:$05
    ldy z:$03
    sep #$20
    .a8
    lda f:data_DCF80B,x
    sta a:$0024,y
    beq @loc_C133BB
    and #$C0
    ora #$03
    sta z:$0E
    lda a:$0024,y
    ora #$E0
    sta z:$0D
    ldx z:$07
    lda a:$002C,x
    bne @loc_C133BB
    lda #$30
    jsr sub_C144B3
    lda #$00
    sta a:$0002,x
    jsr sub_C14514
    lda #$31
    jsr sub_C144B3
    lda z:$0E
    sta a:$0002,x
    jsr sub_C14514
    lda #$32
    jsr sub_C144B3
    lda z:$0D
    sta a:$0002,x
    jsr sub_C14514
@loc_C133BB:
    jsr sub_C12FE4
    rep #$20
    .a16
    ldy z:$07
    ldx z:$03
    lda z:$01
    jsr sub_C13297
    ldx z:$05
    lda f:data_DCF80C,x
    sta z:$0B
    ldx z:$07
    lda a:$0027,x
    and #$00FF
    sta z:$09
    ldy z:$03
@loc_C133DD:
    iny
    iny
    ldx a:$0000,y
    beq @loc_C133F4
    phy
    ldy z:$0B
    beq @loc_C133EF
    lda #$C81E
    jsr sub_C14297
@loc_C133EF:
    ply
    dec z:$09
    bne @loc_C133DD
@loc_C133F4:
    ldy z:$03
    ldx z:$05
    lda f:data_DCF806,x
    and #$00FF
    sta a:$0010,y
    lda f:data_DCF807,x
    and #$00FF
    sta a:$0012,y
    sta a:$0014,y
    lda f:data_DCF80A,x
    and #$00FF
    sta a:$001E,y
    sta a:$0020,y
    lda f:data_DCF808,x
    sta a:$001A,y
    lda z:$01
    sta a:$0018,y
    and #$000F
    asl a
    clc
    adc a:$0000,y
    tay
    lda f:data_DCF808,x
    tyx
    tay
    lda #$D104
    jsr sub_C14297
    ldy z:$03
    ldx a:$0000,y
    jsr sub_C141F8
    ldx z:$03
    ldy z:$0B
    beq @loc_C13451
    lda #$0002
    sta a:$0026,x
@loc_C13451:
    tsc
    clc
    adc #$000E
    tcs
    plp
    pld
    rts

sub_C1345A:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0007
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    stx z:$04
    sty z:$06
    txy
    lda #$04
    sta z:$01
@loc_C13475:
    sty z:$02
    ldx a:$0000,y
    beq @loc_C1348F
    jsr sub_C143D3
    ldy z:$02
    ldx a:$0000,y
    jsr sub_C141F8
    ldy z:$02
    iny
    iny
    dec z:$01
    bne @loc_C13475
@loc_C1348F:
    ldx z:$04
    lda a:$0024,x
    beq @loc_C134C6
    ldx z:$06
    lda a:$002C,x
    bne @loc_C134C6
    lda #$30
    jsr sub_C144B3
    lda #$02
    sta a:$0002,x
    jsr sub_C14514
    lda #$31
    jsr sub_C144B3
    lda f:$000023
    sta a:$0002,x
    jsr sub_C14514
    lda #$32
    jsr sub_C144B3
    lda #$E0
    sta a:$0002,x
    jsr sub_C14514
@loc_C134C6:
    jsr sub_C12FE4
    lda #$FF
    ldx z:$04
    jsr sub_C130E2
    ldx z:$04
    jsr sub_C13D7D
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

sub_C134E1:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sty z:$01
    tyx
    lda a:$0016,x
    inc a
    cmp #$0005
    bcc @loc_C134F7
    lda #$0000
@loc_C134F7:
    sta a:$0016,x
    asl a
    asl a
    clc
    adc a:$0016,x
    asl a
    clc
    adc a:$001A,x
    tay
    lda a:$0018,x
    and #$000F
    asl a
    clc
    adc a:$0000,x
    tax
    lda #$D104
    jsr sub_C14297
    ldy z:$01
    ldx a:$0000,y
    jsr sub_C141F8
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_C13527:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sty z:$01
    tyx
    lda a:$0016,x
    inc a
    cmp #$0003
    bcc @loc_C1353D
    lda #$0000
@loc_C1353D:
    sta a:$0016,x
    asl a
    asl a
    clc
    adc a:$0016,x
    asl a
    clc
    adc a:$001A,x
    tay
    lda a:$0018,x
    and #$000F
    asl a
    clc
    adc a:$0000,x
    tax
    lda #$D104
    jsr sub_C14297
    ldy z:$01
    ldx a:$0000,y
    jsr sub_C141F8
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_C1356D:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    sty z:$01
    lda a:$0018,y
    and #$0F
    clc
    adc #$04
    xba
    lda a:$0018,y
    ldx a:$0000,y
    jsr sub_C1433E
    ldy z:$01
    ldx a:$0000,y
    jsr sub_C141F8
    pla
    pla
    plp
    pld
    rts

sub_C13597:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    sty z:$01
    lda #$32
    jsr sub_C144B3
    ldy z:$01
    lda a:$0022,y
    inc a
    cmp #$0A
    bcc @loc_C135B3
    lda #$00
@loc_C135B3:
    sta a:$0022,y
    sec
    sbc #$05
    bcs @loc_C135BE
    eor #$FF
    inc a
@loc_C135BE:
    asl a
    asl a
    ora #$20
    sta a:$0002,x
    jsr sub_C14514
    pla
    pla
    plp
    pld
    rts

sub_C135CD:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    jsr sub_C144A1
    lda a:$0032,x
    and #$1F
    cmp #$17
    bcs @loc_C135EF
    inc a
    ora #$C0
    pha
    lda #$32
    jsr sub_C144B3
    pla
    sta a:$0002,x
    jsr sub_C14514
@loc_C135EF:
    plp
    pld
    rts

sub_C135F2:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    jsr sub_C144A1
    lda a:$0032,x
    and #$1F
    cmp #$17
    bcs @loc_C13611
    lda #$32
    jsr sub_C144B3
    lda #$D7
    sta a:$0002,x
    jsr sub_C14514
@loc_C13611:
    plp
    pld
    rts

sub_C13614:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    jsr sub_C144A1
    lda a:$0032,x
    ora #$E0
    cmp #$F7
    bcs @loc_C13634
    inc a
    pha
    lda #$32
    jsr sub_C144B3
    pla
    sta a:$0002,x
    jsr sub_C14514
@loc_C13634:
    plp
    pld
    rts

sub_C13637:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phy
    jsr sub_C144A1
    ply
    lda a:$0032,x
    ora #$E0
    cmp #$F7
    bcc @loc_C1365C
    lda #$78
    sta a:$001E,y
    lda a:$0010,y
    and #$0F
    ora #$30
    sta a:$0010,y
    bra @loc_C1366A
@loc_C1365C:
    inc a
    pha
    lda #$32
    jsr sub_C144B3
    pla
    sta a:$0002,x
    jsr sub_C14514
@loc_C1366A:
    plp
    pld
    rts

sub_C1366D:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    jsr sub_C144A1
    lda a:$0032,x
    ora #$E0
    cmp #$EB
    bcs @loc_C1368D
    inc a
    pha
    lda #$32
    jsr sub_C144B3
    pla
    sta a:$0002,x
    jsr sub_C14514
@loc_C1368D:
    plp
    pld
    rts

sub_C13690:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    jsr sub_C144A1
    lda a:$0032,x
    ora #$E0
    cmp #$E0
    beq @loc_C136B0
    dec a
    pha
    lda #$32
    jsr sub_C144B3
    pla
    sta a:$0002,x
    jsr sub_C14514
@loc_C136B0:
    plp
    pld
    rts

sub_C136B3:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    plp
    pld
    rts

data_C136BC:
    .addr .loword(sub_C136B3)
    .addr .loword(sub_C134E1)
    .addr .loword(sub_C1356D)
    .addr .loword(sub_C13527)

data_C136C4:
    .addr .loword(sub_C136B3)
    .addr .loword(sub_C13597)
    .addr .loword(sub_C13614)
    .addr .loword(sub_C13690)
    .addr .loword(sub_C1366D)
    .addr .loword(sub_C13637)
    .addr .loword(sub_C135CD)
    .addr .loword(sub_C135F2)

sub_C136D4:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda #$0002
    sta a:$0026,x
    txy
    lda #$0007
    sta z:$01
@loc_C136EB:
    iny
    iny
    sty z:$03
    ldx a:$0000,y
    beq @loc_C13708
    lda #$0F01
    jsr sub_C1433E
    ldy z:$03
    ldx a:$0000,y
    jsr sub_C141F8
    ldy z:$03
    dec z:$01
    bne @loc_C136EB
@loc_C13708:
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_C13711:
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
    stx z:$01
    dec a:$0012,x
    bne @loc_C1373C
    lda a:$0014,x
    sta a:$0012,x
    txy
    lda a:$0010,y
    and #$000F
    asl a
    tax
    jsr (.loword(data_C136BC),x)
    ldx z:$01
@loc_C1373C:
    dec a:$001E,x
    bne @loc_C13757
    lda a:$0020,x
    sta a:$001E,x
    txy
    lda a:$0010,y
    and #$00F0
    lsr a
    lsr a
    lsr a
    tax
    jsr (.loword(data_C136C4),x)
    ldx z:$01
@loc_C13757:
    dec a:$0026,x
    bne @loc_C1375F
    jsr sub_C136D4
@loc_C1375F:
    lda #$0000
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_C1376A:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$00
    pha
    plb
    pla
    cmp #$00
    beq @loc_C137A9
    sta a:soundOperands
    lda #$02
    sta a:soundCommand
    lda #$00
    sta a:soundOperands+1
    xba
    clc
    adc #$08
    bcc @loc_C13790
    lda #$FF
@loc_C13790:
    lsr a
    lsr a
    lsr a
    lsr a
    bne @loc_C13798
    lda #$01
@loc_C13798:
    sta a:soundOperands+2
    asl a
    asl a
    asl a
    asl a
    ora a:soundOperands+2
    sta a:soundOperands+2
    jsl Sound_Command
@loc_C137A9:
    plb
    plp
    pld
    rts

sub_C137AD:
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
    sep #$20
    .a8
    cmp #$00
    beq @loc_C137E0
    xba
    cmp #$00
    beq @loc_C137D9
    xba
    pha
    lda a:$0000,x
    asl a
    ora #$E0
    xba
    lda #$00
    tax
    lda a:$0020,x
    xba
    pla
    bra @loc_C137DD
@loc_C137D9:
    lda a:$0022,x
    xba
@loc_C137DD:
    jsr sub_C1376A
@loc_C137E0:
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_C137E7:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    stx z:$05
    sty z:$01
    lda #$0F
    xba
    lda #$01
    jsr sub_C13D8F
    rep #$20
    .a16
    lda z:$05
    sec
    sbc #$F800
    sta z:$05
    tax
    lda f:data_DCF800,x
    and #$00FF
    sta z:$07
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    jsr sub_C13D29
    stx z:$03
    ldx z:$05
    lda f:data_DCF801,x
    tay
    sep #$20
    .a8
    ldx z:$01
    lda a:$0029,x
    sec
    sbc #$E0
    lsr a
    xba
    lda z:$07
    ldx z:$03
    jsr sub_C13007
    jsr sub_C12FE4
    ldx z:$05
    rep #$20
    .a16
    lda f:data_DCF804,x
    tay
    lda f:data_DCF803,x
    ldx z:$03
    jsr sub_C1302E
    ldx z:$05
    lda f:data_DCF80E,x
    ldx z:$01
    jsr sub_C137AD
    ldy z:$01
    ldx z:$05
    jsr sub_C1332C
    plb
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

sub_C1386F:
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
    phx
    lda f:data_DCF800,x
    sta z:$01
    ldx a:$0000,y
    sep #$20
    .a8
    lda z:$01
    cmp #$FF
    beq @loc_C138DE
    rep #$20
    .a16
    and #$003F
    cmp #$0030
    bcc @loc_C1389F
    clc
    adc #$0010
@loc_C1389F:
    clc
    adc #$0100
    sta a:$0006,x
    sep #$20
    .a8
    lda z:$01
    and #$C0
    sta a:$0000,x
    lda z:$02
    lsr a
    lsr a
    rep #$20
    .a16
    and #$003C
    sec
    sbc #$0020
    clc
    adc z:$0A
    sta a:$0002,x
    sep #$20
    .a8
    lda z:$02
    asl a
    asl a
    rep #$20
    .a16
    and #$003C
    sec
    sbc #$0020
    clc
    adc z:$08
    sta a:$0004,x
    sep #$20
    .a8
    jsr sub_C14118
    bra @loc_C138E1
@loc_C138DE:
    jsr sub_C14090
@loc_C138E1:
    plx
    inx
    inx
    plb
    pla
    pla
    plp
    pld
    rts

sub_C138EA:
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
    and #$00FF
    asl a
    xba
    txy
    tax
    lda f:actors+69,x
    and #$00FF
    sta z:$01
    lda f:actors+32,x
    sta a:$0002,y
    lda f:actors+34,x
    sec
    sbc z:$01
    sec
    sbc #$0008
    sta a:$0000,y
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_C1392B:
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
    sta z:$01
    xba
    sta z:$02
@loc_C1393B:
    phx
    lda #$0F
    jsl sub_C12E80
    lda z:$02
    sta a:$0001,x
    rep #$20
    .a16
    txa
    plx
    sta a:$0000,x
    sep #$20
    .a8
    inx
    inx
    dec z:$01
    bne @loc_C1393B
    pla
    pla
    plp
    pld
    rts

sub_C1395B:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
    sep #$20
    .a8
    sta z:$01
    txy
@loc_C1396A:
    phy
    ldx a:$0000,y
    jsl sub_C12E88
    ply
    iny
    iny
    dec z:$01
    bne @loc_C1396A
    pla
    plp
    pld
    rts

sub_C1397D:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:$0010,y
    beq @loc_C13994
    cmp #$01
    beq @loc_C13998
    cmp #$02
    beq @loc_C1399C
    lda #$80
    bra @loc_C1399E
@loc_C13994:
    lda #$C0
    bra @loc_C1399E
@loc_C13998:
    lda #$40
    bra @loc_C1399E
@loc_C1399C:
    lda #$00
@loc_C1399E:
    plp
    pld
    rts

sub_C139A1:
    phd
    php
    rep #$20
    .a16
    .i16
    ldx #$0380
    jsr sub_C13D29
    stx a:$8234
    ldy #$FC6A
    lda #$0006
    jsr sub_C1302E
    plp
    pld
    rts

sub_C139BA:
    phd
    php
    rep #$20
    .a16
    ldx a:$8234
    .i16
    ldy #$FC7C
    lda #$0006
    jsr sub_C1302E
    plp
    pld
    rts

sub_C139CD:
    phd
    php
    rep #$20
    .a16
    phx
    lda #$8438
    sec
    sbc #$8200
    tax
    jsr sub_C13BD3
    jsr sub_C143F1
    jsr sub_C14161
    jsr sub_C1280F
    lda #$0002
    jsr sub_C12896
    stz a:$0004,x
    stz a:$000A,x
    rep #$20
    lda #$0600
    sta a:$0002,x
    lda #$0018
    sta a:$0005,x
    jsr sub_C12997
    jsr sub_C12EEC
    jsr sub_C139A1
    sep #$20
    .a8
    .i16
    ldx #$002E
    lda #$00
    jsr sub_C13D48
    lda f:$000099
    and #$08
    sta a:$0026,x
    ply
    lda a:$0170,y
    cmp #$0C
    beq @loc_C13A44
    cmp #$0D
    beq @loc_C13A48
    cmp #$24
    beq @loc_C13A4C
    cmp #$25
    beq @loc_C13A50
    cmp #$10
    beq @loc_C13A54
    cmp #$1F
    beq @loc_C13A58
    cmp #$28
    beq @loc_C13A5C
    jsr sub_C13D7D
    ldx #$0000
    bra @loc_C13AC2
@loc_C13A44:
    lda #$00
    bra @loc_C13A60
@loc_C13A48:
    lda #$01
    bra @loc_C13A60
@loc_C13A4C:
    lda #$02
    bra @loc_C13A60
@loc_C13A50:
    lda #$03
    bra @loc_C13A60
@loc_C13A54:
    lda #$04
    bra @loc_C13A60
@loc_C13A58:
    lda #$05
    bra @loc_C13A60
@loc_C13A5C:
    lda #$06
    bra @loc_C13A60
@loc_C13A60:
    sta a:$0025,x
    jsr sub_C1397D
    sta a:$0024,x
    lda a:$0178,y
    dec a
    sta a:$0000,x
    inc a:$0027,x
    lda a:$0179,y
    beq @loc_C13A8B
    dec a
    sta a:$0008,x
    inc a:$0027,x
    lda a:$017A,y
    beq @loc_C13A8B
    dec a
    sta a:$0010,x
    inc a:$0027,x
@loc_C13A8B:
    rep #$20
    .a16
    lda a:$0020,y
    sta a:$0022,x
    lda a:$0022,y
    sta a:$0020,x
    tya
    sta a:$0028,x
    ldy #$0014
    lda a:$0024,x
    bit #$0080
    beq @loc_C13AAB
    ldy #$FFEC
@loc_C13AAB:
    bit #$0040
    beq @loc_C13ABA
    tya
    clc
    adc a:$0020,x
    sta a:$0020,x
    bra @loc_C13AC2
@loc_C13ABA:
    tya
    clc
    adc a:$0022,x
    sta a:$0022,x
@loc_C13AC2:
    plp
    pld
    rts

sub_C13AC5:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    .i16
    cpx #$0000
    beq @loc_C13B19
    stx z:$03
    lda #$0004
    sta z:$01
    clc
    txa
    adc #$0000
    tax
@loc_C13AE2:
    stx z:$05
    lda a:$0006,x
    beq @loc_C13AF5
    pea $3AF4
    txy
    ldx a:$0002,y
    ldy z:$03
    dec a
    pha
    rts
@loc_C13AF5:
    ldx z:$05
    stz a:$0004,x
    stz a:$0002,x
    stz a:$0006,x
    clc
    txa
    adc #$0008
    tax
    dec z:$01
    bne @loc_C13AE2
    ldx z:$03
    lda a:$002C,x
    bne @loc_C13B25
    ldx z:$03
    jsr sub_C13D7D
    jsr sub_C12FE4
@loc_C13B19:
    jsr sub_C139BA
    jsr sub_C12FE4
    jsr sub_C12F33
    ldx #$0000
@loc_C13B25:
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

data_C13B2E:
    .addr .loword(sub_C12BE8)
    .addr .loword(sub_C12C06)
    .addr .loword(sub_C12BF7)
    .addr .loword(sub_C12800)
    .addr .loword(sub_C12EDD)
    .addr .loword(sub_C12C06)
    .addr .loword(sub_C14801)

sub_C13B3C:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$000A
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
    txa
    and #$1E00
    clc
    adc #$E000
    tax
    jsr sub_C139CD
    .i16
    cpx #$0000
    beq @loc_C13BC1
    stx z:$03
@loc_C13B63:
    jsr sub_C12FE4
    ldx z:$03
    lda a:$0025,x
    and #$00FF
    asl a
    txy
    tax
    jsr (.loword(data_C13B2E),x)
    ldx z:$03
    lda a:$002A,x
    sta z:$01
    jsr sub_C12FE4
@loc_C13B7E:
    ldx z:$03
    lda #$00FF
    sta z:$09
    lda #$0004
    sta z:$07
    txa
    clc
    adc #$0000
@loc_C13B8F:
    sta z:$05
    tay
    lda a:$0004,y
    beq @loc_C13BA0
    pea $3B9F
    ldx a:$0002,y
    dec a
    pha
    rts
@loc_C13BA0:
    eor #$00FF
    and z:$09
    sta z:$09
    lda z:$05
    clc
    adc #$0008
    dec z:$07
    bne @loc_C13B8F
    jsr sub_C12FE4
    lda z:$09
    and #$00FF
    bne @loc_C13BBF
    dec z:$01
    bne @loc_C13B7E
@loc_C13BBF:
    ldx z:$03
@loc_C13BC1:
    jsr sub_C13AC5
    cpx #$0000
    bne @loc_C13B63
    plb
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

sub_C13BD3:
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
    phx
    txy
    .i16
    ldx #$8200
    lda #$00
    jsr sub_C14738
    plx
    jsr sub_C13D29
    ldx a:$8238
    phx
    ldx #$0038
    stx a:$8238
    ldx #$125F
    jsr sub_C13D29
    plx
    stx a:$8238
    plb
    plp
    pld
    rts

sub_C13C04:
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
    sta z:$02
    stz z:$03
    lda #$01
    sta z:$07
    ldx a:$8238
    stx z:$04
    lda #$F0
    sec
    sbc a:$8238
    sta z:$01
    lda z:$02
    sta z:$06
@loc_C13C34:
    lda a:$823A,x
    bne @loc_C13C3F
    dec z:$06
    beq @loc_C13C4F
    bra @loc_C13C45
@loc_C13C3F:
    lda z:$02
    sta z:$06
    stx z:$04
@loc_C13C45:
    inx
    dec z:$01
    bne @loc_C13C34
    ldx #$0000
    bra @loc_C13CAC
@loc_C13C4F:
    lda #$F0
    sec
    sbc z:$01
    cmp a:$8236
    beq @loc_C13C5E
    bcc @loc_C13C5E
    sta a:$8236
@loc_C13C5E:
    rep #$20
    .a16
    lda z:$04
    cmp a:$8238
    bne @loc_C13C82
    clc
    adc z:$02
    tay
    sep #$20
    .a8
@loc_C13C6D:
    lda a:$823A,y
    beq @loc_C13C7A
    iny
    dec z:$01
    bne @loc_C13C6D
    ldy #$0000
@loc_C13C7A:
    sty a:$8238
    rep #$20
    .a16
    lda z:$04
    dec a
@loc_C13C82:
    inc a
    tax
    sta z:$04
    sep #$20
    .a8
    lda z:$02
    sta z:$01
@loc_C13C8C:
    lda z:$01
    sta a:$823A,x
    lda z:$07
    sta a:$832A,x
    inx
    dec z:$01
    bne @loc_C13C8C
    rep #$20
    .a16
    lda z:$04
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$8200
    tax
    sep #$20
    .a8
@loc_C13CAC:
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

sub_C13CB8:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    stx z:$02
    txa
    beq @loc_C13D20
    sec
    sbc #$8200
    and #$003F
    bne @loc_C13D20
    lda z:$02
    sec
    sbc #$8200
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:$01
    rep #$20
    .a16
    and #$00FF
    tax
    sep #$20
    .a8
    lda a:$823A,x
    sta z:$04
    beq @loc_C13D1E
    lda a:$823A,x
    sta z:$06
    phx
@loc_C13CF6:
    stz a:$823A,x
    stz a:$832A,x
    inx
    dec z:$06
    bne @loc_C13CF6
    plx
    lda z:$04
@loc_C13D04:
    dex
    lda a:$823A,x
    sec
    sbc z:$04
    beq @loc_C13D14
    bcc @loc_C13D14
    sta a:$823A,x
    bra @loc_C13D04
@loc_C13D14:
    lda z:$01
    cmp a:$8238
    bcs @loc_C13D1E
    sta a:$8238
@loc_C13D1E:
    rep #$20
    .a16
@loc_C13D20:
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

sub_C13D29:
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
    adc #$003F
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    jsr sub_C13C04
    plb
    plp
    pld
    rts

sub_C13D48:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0003
    tcd
    tcs
    lda $04,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    sta z:$01
    stx z:$04
    jsr sub_C13D29
    stx z:$02
    lda z:$01
    ldy z:$04
    jsr sub_C14738
    ldx z:$02
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0005
    tcs
    plp
    pld
    rts

sub_C13D7D:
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
    jsr sub_C13CB8
    plb
    plp
    pld
    rts

sub_C13D8F:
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
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    pha
    and #$02
    sta a:$8421
    pla
    and #$01
    sta a:$8420
    xba
    sta z:$03
    stz a:$8422
    lda #$00
    ldx #$0400
    jsr sub_C13D48
    stx a:$841A
    ldx #$0800
    stx a:$841E
    lda #$00
    ldx #$0100
    jsr sub_C13D48
    stx a:$841C
    ldx a:$841A
    lda #$40
    sta z:$01
@loc_C13DDB:
    phx
    rep #$20
    .a16
    lda #$FFF0
    sta a:$0002,x
    stz a:$0004,x
    sep #$20
    .a8
    lda #$40
    sec
    sbc z:$01
    sta a:$000A,x
    lda z:$03
    lsr a
    lsr a
    sta a:$000B,x
    stz a:$0008,x
    jsr sub_C13E9C
    plx
    clc
    rep #$20
    .a16
    txa
    adc #$0010
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C13DDB
    ldx a:$841C
    ldy a:$841A
    rep #$20
    .a16
    lda #$0010
    sta z:$01
@loc_C13E1A:
    tya
    sta a:$0000,x
    tay
    txa
    sta a:$000C,y
    clc
    tya
    adc #$0010
    tay
    sta a:$0002,x
    txa
    sta a:$000C,y
    clc
    tya
    adc #$0010
    tay
    sta a:$0004,x
    txa
    sta a:$000C,y
    clc
    tya
    adc #$0010
    tay
    sta a:$0006,x
    txa
    sta a:$000C,y
    clc
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    lda #$10
    sec
    sbc z:$01
    asl a
    asl a
    sta a:$0009,x
    asl a
    sta a:$000A,x
    lda z:$03
    sta a:$000B,x
    rep #$20
    .a16
    clc
    txa
    adc #$0010
    tax
    dec z:$01
    bne @loc_C13E1A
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

sub_C13E7B:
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
    ldx a:$841A
    jsr sub_C13D7D
    ldx a:$841C
    jsr sub_C13D7D
    ldx a:$841E
    jsr sub_C13D7D
    plb
    plp
    pld
    rts

sub_C13E9C:
    phd
    php
    rep #$20
    .a16
    phb
    phx
    tsc
    tcd
    sep #$20
    .a8
    txy
    lda a:$000A,x
    sta z:$01
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    clc
    adc a:$841E
    tax
    lda a:$0008,y
    and #$00FF
    beq @loc_C13ED8
    lda a:$0002,y
    clc
    adc #$0010
    cmp #$00F0
    bcs @loc_C13ED8
    lda a:$0004,y
    clc
    adc #$0010
    cmp #$0110
    bcc @loc_C13EE2
@loc_C13ED8:
    sep #$20
    .a8
    lda #$F0
    sta a:$0001,x
    jmp @loc_C13F6B
@loc_C13EE2:
    sep #$20
    lda a:$000B,y
    and #$03
    asl a
    asl a
    asl a
    pha
    lda a:$0001,y
    and #$07
    ora $01,s
    asl a
    sta $01,s
    lda a:$0007,y
    and #$01
    ora $01,s
    sta $01,s
    lda a:$0000,y
    and #$C0
    ora $01,s
    sta a:$0003,x
    lda a:$0006,y
    sta a:$0002,x
    lda a:$0002,y
    sta a:$0001,x
    lda a:$0004,y
    sta a:$0000,x
    lda a:$8421
    bne @loc_C13F6A
    lda a:$0000,y
    and #$02
    sta $01,s
    lda a:$0005,y
    and #$01
    ora $01,s
    sta $01,s
    lda z:$01
    and #$03
    inc a
    sta z:$02
    lda #$03
    sta z:$03
    pla
@loc_C13F3D:
    dec z:$02
    beq @loc_C13F49
    asl a
    asl a
    asl z:$03
    asl z:$03
    bra @loc_C13F3D
@loc_C13F49:
    pha
    lda z:$03
    eor #$FF
    sta z:$03
    lda z:$01
    lsr a
    lsr a
    rep #$20
    .a16
    and #$001F
    clc
    adc a:$841E
    tax
    sep #$20
    .a8
    lda a:$0200,x
    and z:$03
    ora $01,s
    sta a:$0200,x
@loc_C13F6A:
    pla
@loc_C13F6B:
    pla
    pla
    pla
    plp
    pld
    rts

sub_C13F71:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
    sep #$20
    .a8
    ldx a:$841A
    beq @loc_C13FCC
    sta z:$01
    clc
    rep #$20
    .a16
    txa
    adc #$0400
    tax
    sep #$20
    .a8
    ldy #$0040
@loc_C13F91:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:$0008,x
    bne @loc_C13FA7
    lda a:$000B,x
    cmp z:$01
    beq @loc_C13FCC
@loc_C13FA7:
    dey
    bne @loc_C13F91
    clc
    rep #$20
    .a16
    txa
    adc #$0400
    tax
    sep #$20
    .a8
    ldy #$0040
@loc_C13FB7:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:$0008,x
    beq @loc_C13FCC
    dey
    bne @loc_C13FB7
    ldx #$0000
@loc_C13FCC:
    pla
    plp
    pld
    rts

sub_C13FD0:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
    sep #$20
    .a8
    ldx a:$841C
    beq @loc_C1402B
    sta z:$01
    clc
    rep #$20
    .a16
    txa
    adc #$0100
    tax
    sep #$20
    .a8
    ldy #$0010
@loc_C13FF0:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:$0008,x
    bne @loc_C14006
    lda a:$000B,x
    cmp z:$01
    beq @loc_C1402B
@loc_C14006:
    dey
    bne @loc_C13FF0
    clc
    rep #$20
    .a16
    txa
    adc #$0100
    tax
    sep #$20
    .a8
    ldy #$0010
@loc_C14016:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:$0008,x
    beq @loc_C1402B
    dey
    bne @loc_C14016
    ldx #$0000
@loc_C1402B:
    pla
    plp
    pld
    rts

sub_C1402F:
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
    sta z:$02
    lda a:$8420
    beq @loc_C1405E
    lda z:$02
    jsr sub_C13F71
    cpx #$0000
    beq @loc_C1408A
    lda #$01
    sta a:$0008,x
    lda z:$02
    sta a:$000B,x
    bra @loc_C1408A
@loc_C1405E:
    lda z:$02
    jsr sub_C13FD0
    cpx #$0000
    beq @loc_C1408A
    lda #$01
    sta a:$0008,x
    lda z:$02
    sta a:$000B,x
    lda #$04
    sta z:$01
@loc_C14076:
    ldy a:$0000,x
    lda #$01
    sta a:$0008,y
    lda z:$02
    sta a:$000B,y
    inx
    inx
    dec z:$01
    bne @loc_C14076
    plx
@loc_C1408A:
    plb
    pla
    pla
    plp
    pld
    rts

sub_C14090:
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
    lda #$FFF0
    sta a:$0002,x
    stz a:$0004,x
    lda a:$000A,x
    and #$00FF
    asl a
    asl a
    clc
    adc a:$841E
    tax
    sep #$20
    .a8
    lda #$F0
    sta a:$0001,x
    plb
    plp
    pld
    rts

sub_C140BE:
    phd
    php
    rep #$20
    .a16
    lda #$FFF0
    sta a:$0002,x
    stz a:$0004,x
    stz a:$0008,x
    lda a:$000A,x
    and #$00FF
    asl a
    asl a
    clc
    adc a:$841E
    tax
    sep #$20
    .a8
    lda #$F0
    sta a:$0001,x
    plp
    pld
    rts

sub_C140E5:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda a:$8420
    beq @loc_C140FD
    jsr sub_C140BE
    bra @loc_C14113
@loc_C140FD:
    stz a:$0008,x
    txy
    lda #$04
    sta z:$01
@loc_C14105:
    phy
    ldx a:$0000,y
    jsr sub_C140BE
    ply
    iny
    iny
    dec z:$01
    bne @loc_C14105
@loc_C14113:
    plb
    pla
    plp
    pld
    rts

sub_C14118:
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
    jsr sub_C13E9C
    plb
    plp
    pld
    rts

sub_C1412A:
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
    ldx a:$841E
    beq @loc_C1415D
    lda #$FF
    xba
    lda #$04
    jsr sub_C12896
    lda #$7E
    sta a:$0004,x
    rep #$20
    .a16
    lda a:$841E
    sta a:$0002,x
    lda #$0220
    sta a:$0005,x
    stz a:$000A,x
    sep #$20
    .a8
    jsr sub_C12997
@loc_C1415D:
    plb
    plp
    pld
    rts

sub_C14161:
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
    .i16
    ldx #$0400
    lda #$0000
    jsr sub_C13D48
    stx a:$8424
    ldy #$0010
@loc_C1417D:
    lda #$8000
    sta a:$0000,x
    clc
    txa
    adc #$0020
    tax
    dey
    bne @loc_C1417D
    plb
    plp
    pld
    rts

sub_C14190:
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
    ldx a:$8424
    jsr sub_C13D7D
    plb
    plp
    pld
    rts

sub_C141A5:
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
    and #$000F
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:$8424
    tax
    ldy #$0008
@loc_C141C4:
    lda #$8000
    bit a:$0000,x
    bne @loc_C141DA
    clc
    txa
    adc #$0020
    tax
    dey
    bne @loc_C141C4
    ldx #$0000
    bra @loc_C141DD
@loc_C141DA:
    stz a:$0000,x
@loc_C141DD:
    plb
    plp
    pld
    rts

sub_C141E1:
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
    lda #$8000
    sta a:$0000,x
    plb
    plp
    pld
    rts

sub_C141F8:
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
    stx z:$01
    stz a:$0000,x
    lda #$0002
    jsr sub_C12896
    lda #$0020
    sta a:$0005,x
    lda z:$01
    sta a:$0002,x
    lda z:$01
    sec
    sbc a:$8424
    lsr a
    sep #$20
    .a8
    pha
    sta a:$000A,x
    lda #$7E
    sta a:$0004,x
    jsr sub_C12997
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts

sub_C14240:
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
    stx z:$01
    lda #$0002
    jsr sub_C12896
    lda #$0020
    sta a:$0005,x
    lda z:$01
    sta a:$0002,x
    lda z:$01
    sec
    sbc a:$8424
    lsr a
    sep #$20
    .a8
    pha
    sta a:$000A,x
    lda #$7E
    sta a:$0004,x
    lda #$80
    sta a:$0000,x
    lda #$3B
    sta a:$0001,x
    jsr sub_C12997
    ldx z:$01
    stz a:$0000,x
    stz a:$0001,x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts
