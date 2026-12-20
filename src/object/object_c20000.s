; object/object_c20000.s
; C2:0000-C2:102B
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export sub_C20000, sub_C20003, sub_C20006, sub_C20009, sub_C2000C, sub_C2000F, sub_C20012
.export sub_C20015, sub_C20018, sub_C20501, sub_C2051C, sub_C205BF, data_C205F0, sub_C208BC
.export sub_C208D9, sub_C208E3, sub_C208F1, sub_C2091D, sub_C20941, sub_C20965, sub_C209B4
.export sub_C20A47, sub_C20AFD, sub_C20B14, sub_C20B4F, sub_C20B50, sub_C20B8B, sub_C20BCE
.export sub_C20C11, sub_C20C33, sub_C20C3C, sub_C20C89, sub_C20CE0, sub_C20CEA, sub_C20D53

sub_C20000:
    jmp sub_C20040

sub_C20003:
    jmp sub_C201F9

sub_C20006:
    jmp sub_C2023A

sub_C20009:
    jmp sub_C20266

sub_C2000C:
    jmp sub_C20250

sub_C2000F:
    jmp sub_C2001B

sub_C20012:
    jmp sub_C2019E

sub_C20015:
    jmp sub_C20363

sub_C20018:
    jmp sub_C20396

sub_C2001B:
    php
    phd
    phb
    pha
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$0200
    tcd
    pla
    pha
    jsr sub_C23057
    stz z:$C5
    lda #$FFFF
    sta z:$C7
    pla
    jsl sub_C00045
    plb
    pld
    plp
    rtl

sub_C20040:
    php
    phd
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$0200
    tcd
    lda #$61BA
    jsr sub_C221B7
    stz a:$0FAE
    stz a:$0352
    stz a:$0351
    stz a:$0360
    stz a:$0362
    stz a:$02CD
    stz a:$02CF
    stz a:$02D1
    stz a:$02D3
    stz a:$02D5
    stz a:$02D7
    stz a:$0FA4
    stz a:$0364
    ldy z:$C5
    lda z:$C5
@loc_C20080:
    sta a:$033F,y
    iny
    iny
    cpy #$0010
    bne @loc_C20080
    ldy z:$C5
@loc_C2008C:
    sty a:$0FA6
    lda z:$C5
    sep #$20
    .a8
    lda a:$C80D,y
    beq @loc_C200EA
    cmp #$57
    bcc @loc_C200E0
    cmp #$80
    bcs @loc_C200E0
    sta z:$1E
    lda a:$C808,y
    tax
    lda a:$CF00,x
    and #$0F
    sta z:$1A
    lda a:$C809,y
    and #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$1C
    lda z:$1A
    cmp z:$1C
    bcc @loc_C200E0
    lda a:$C809,y
    and #$0F
    cmp z:$1A
    bcc @loc_C200E0
    lda z:$1E
    rep #$20
    .a16
    sta a:$0FA2
    sec
    sbc #$0054
    asl a
    tax
    lda f:Setup_StartScripts,x
    phy
    jsr sub_C221B7
    ply
    inc a:$0FA4
@loc_C200E0:
    rep #$20
    tya
    clc
    adc #$0010
    tay
    bra @loc_C2008C
@loc_C200EA:
    plb
    pld
    plp
    rtl

Setup_StartScripts:
    .incbin "assets/vm/setup_start.bin"

Setup_Phase2Scripts:
    .incbin "assets/vm/setup_phase2.bin"

sub_C2019E:
    php
    phd
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$0200
    tcd
    lda z:$C7
    sta a:$0364
    lda a:$0FA2
    sec
    sbc #$0054
    asl a
    tax
    lda f:Setup_Phase2Scripts,x
    jsr sub_C221B7
    jsr sub_C201E3
    lda a:$EE8E
    cmp #$3D34
    bne @loc_C201D0
    stz a:$EE00
@loc_C201D0:
    lda a:$F08E
    cmp #$3D34
    bne @loc_C201DB
    stz a:$F000
@loc_C201DB:
    jsl Vram_UploadTileBlocks
    plb
    pld
    plp
    rtl

sub_C201E3:
    ldx z:$C5
@loc_C201E5:
    lda a:$033F,x
    .a16
    and #$00FF
    beq @loc_C201F2
    phx
    jsr sub_C226AC
    plx
@loc_C201F2:
    inx
    .i16
    cpx #$0010
    bne @loc_C201E5
    rts

sub_C201F9:
    php
    phd
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$0200
    tcd
    jsr sub_C20DB2
    lda a:$0360
    beq @loc_C20236
    lda a:$02CA
    and #$00FF
    bne @loc_C20236
    ldx a:$0360
    jsl sub_C0001B
    and #$00FF
    bne @loc_C20233
    lda a:$0360
    tax
    stz a:$0060,x
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@loc_C20233:
    stz a:$0360
@loc_C20236:
    plb
    pld
    plp
    rtl

sub_C2023A:
    php
    phd
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$0200
    tcd
    jsr sub_C20F91
    plb
    pld
    plp
    rtl

sub_C20250:
    php
    phd
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$0200
    tcd
    jsr sub_C2133F
    plb
    pld
    plp
    rtl

sub_C20266:
    php
    phd
    phb
    rep #$20
    .a16
    sep #$10
    .i8
    lda #$0200
    tcd
    ldx #$00
    phx
    plb
    ldx z:$CA
    beq @loc_C202CB
    ldx #$01
    stx a:DMAP6
    stx a:DMAP7
    ldx #$18
    stx a:BBAD6
    stx a:BBAD7
    ldx #$7F
    stx a:A1B6
    stx a:A1B7
    ldy #$00
@loc_C20293:
    tya
    asl a
    asl a
    tax
    lda #$0040
    sta a:DASL6
    sta a:DASL7
    lda f:$7E0000+tileStreamList+637,x
    sta a:A1TL6
    clc
    adc #$0200
    sta a:A1TL7
    lda f:$7E0000+tileStreamList+639,x
    sta a:VMADDL
    ldx #$40
    stx a:MDMAEN
    clc
    adc #$0100
    sta a:VMADDL
    ldx #$80
    stx a:MDMAEN
    iny
    cpy z:$CA
    bne @loc_C20293
@loc_C202CB:
    lda a:$0FAE
    beq @loc_C202EF
    bit #$0002
    bne @loc_C202E9
    lda a:$0FBE
    clc
    adc #$0120
    bmi @loc_C202EC
    sec
    sbc #$01C0
    bpl @loc_C202EC
    jsr sub_C203D1
    bra @loc_C202EC
@loc_C202E9:
    jsr sub_C20439
@loc_C202EC:
    stz a:$0FAE
@loc_C202EF:
    ldx a:$0352
    beq @loc_C2031F
    ldx #$00
    stx a:DMAP7
    ldx #$19
    stx a:BBAD7
    ldx #$7F
    stx a:A1B7
    lda #$0800
    sta a:DASL7
    lda a:$0353
    sta a:A1TL7
    lda a:$0355
    sta a:VMADDL
    ldx #$80
    stx a:MDMAEN
    ldx #$00
    stx a:$0352
@loc_C2031F:
    ldx a:$0351
    beq @loc_C20357
    lda a:dialogueRequests
    bit #$0040
    bne @loc_C20357
    ldx #$01
    stx a:DMAP7
    ldx #$18
    stx a:BBAD7
    ldx #$7F
    stx a:A1B7
    lda #$0800
    sta a:DASL7
    lda #$6000
    sta a:A1TL7
    lda #$6200
    sta a:VMADDL
    ldx #$80
    stx a:MDMAEN
    ldx #$00
    stx a:$0351
@loc_C20357:
    ldx #$01
    stx a:DMAP7
    jsr sub_C2300B
    plb
    pld
    plp
    rtl

sub_C20363:
    php
    phd
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$0200
    tcd
    ldy #$0000
@loc_C20375:
    tya
    xba
    asl a
    clc
    adc #$E600
    tax
    stx z:$87
    lda a:$0000,x
    and #$00FF
    beq @loc_C2038C
    phy
    jsr sub_C2125B
    ply
@loc_C2038C:
    iny
    cpy #$0003
    bne @loc_C20375
    plb
    pld
    plp
    rtl

sub_C20396:
    php
    phd
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$0200
    tcd
    ldy #$0003
@loc_C203A8:
    tya
    xba
    asl a
    tax
    sep #$20
    .a8
    lda a:$E060,x
    cmp #$40
    bne @loc_C203C5
    lda a:$E180,x
    cmp #$57
    bcc @loc_C203C5
    cmp #$80
    bcs @loc_C203C5
    lda #$01
    sta a:$E061,x
@loc_C203C5:
    rep #$30
    .a16
    iny
    cpy #$0006
    bcc @loc_C203A8
    plb
    pld
    plp
    rtl

sub_C203D1:
    .i8
    ldx #$18
    stx a:BBAD7
    ldy #$00
@loc_C203D8:
    .a16
    lda #$0040
    sta a:DASL7
    tya
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:$0FAE
    clc
    adc #$3800
    sta a:VMADDL
    lda a:$0FBC
    clc
    adc #$0010
    bmi @loc_C20414
    sec
    sbc #$0100
    bpl @loc_C20414
    ldx #$01
    stx a:DMAP7
    ldx #$7F
    stx a:A1B7
    lda a:$0FAE
    asl a
    clc
    adc #$BC00
    sta a:A1TL7
    bra @loc_C20424
@loc_C20414:
    ldx #$01
    stx a:DMAP7
    ldx #$C2
    stx a:A1B7
    lda #$04C1
    sta a:A1TL7
@loc_C20424:
    ldx #$80
    stx a:MDMAEN
    lda a:$0FBC
    clc
    adc #$0008
    sta a:$0FBC
    iny
    cpy #$10
    bne @loc_C203D8
    rts

sub_C20439:
    ldx a:$02CD
    stx a:M7A
    ldx a:$02CE
    stx a:M7A
    ldx a:$02CF
    stx a:M7B
    ldx a:$02D0
    stx a:M7B
    ldx a:$02D1
    stx a:M7C
    ldx a:$02D2
    stx a:M7C
    ldx a:$02D3
    stx a:M7D
    ldx a:$02D4
    stx a:M7D
    ldx a:$02D5
    stx a:M7X
    ldx a:$02D6
    stx a:M7X
    ldx a:$02D7
    stx a:M7Y
    ldx a:$02D8
    stx a:M7Y
    .i8
    ldx #$00
    stx a:VMAIN
    ldx #$18
    stx a:BBAD7
    ldy #$00
@loc_C2048D:
    .a16
    lda #$0020
    sta a:DASL7
    tya
    xba
    lsr a
    sta a:$0FAE
    sta a:VMADDL
    ldx #$00
    stx a:DMAP7
    ldx #$7F
    stx a:A1B7
    lda a:$0FAE
    lsr a
    clc
    adc #$BC00
    sta a:A1TL7
    ldx #$80
    stx a:MDMAEN
    iny
    cpy #$10
    bne @loc_C2048D
    ldx #$80
    stx a:VMAIN
    rts
    .incbin "rom/C204C1.bin"

sub_C20501:
    sep #$20
    .a8
    lda a:$0191,x
    bmi @loc_C20514
    lda a:$0034,x
    bit #$01
    beq @loc_C20518
    and #$FE
    sta a:$0034,x
@loc_C20514:
    rep #$20
    .a16
    sec
    rts
@loc_C20518:
    rep #$20
    clc
    rts

sub_C2051C:
    sep #$20
    .a8
    lda a:$0035,x
    beq @loc_C2052A
    stz a:$0035,x
    rep #$20
    .a16
    sec
    rts
@loc_C2052A:
    rep #$20
    clc
    rts

sub_C2052E:
    jsr sub_C2055E
    bcc @loc_C2055D
    ldx z:$8B
    lda z:$24
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sep #$20
    .a8
    lda f:data_C205F0,x
    ora a:oamHighIndex,y
    sta a:oamHighIndex,y
    ldx z:$24
    ldy z:$87
    lda f:data_C205F0,x
    ora a:oamHighBit,y
    sta a:oamHighBit,y
    rep #$20
    .a16
    ldx z:$87
    sec
@loc_C2055D:
    rts

sub_C2055E:
    ldx z:$87
    jsr sub_C206FE
    bcs @loc_C2058B
    stz z:$24
@loc_C20567:
    ldy z:$24
    jsr sub_C20855
    bcs @loc_C20582
    lda z:$24
    jsr sub_C206C5
    bcs @loc_C20582
    jsr sub_C2062D
    bcs @loc_C20582
    jsr sub_C205F8
    bcc @loc_C20582
    ldx z:$87
    rts
@loc_C20582:
    inc z:$24
    lda z:$24
    .a16
    cmp #$0003
    bcc @loc_C20567
@loc_C2058B:
    ldx z:$87
    clc
    rts

sub_C2058F:
    jsr sub_C205BF
    bcc @loc_C205BE
    ldx z:$8B
    lda z:$24
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sep #$20
    .a8
    lda f:data_C205F0,x
    ora a:oamHighBit,y
    sta a:oamHighBit,y
    ldx z:$24
    ldy z:$87
    lda f:data_C205F0,x
    ora a:oamHighIndex,y
    sta a:oamHighIndex,y
    rep #$20
    .a16
    ldx z:$87
    sec
@loc_C205BE:
    rts

sub_C205BF:
    ldx z:$87
    jsr sub_C20779
    bcs @loc_C205EC
    stz z:$24
@loc_C205C8:
    ldy z:$24
    jsr sub_C207C7
    bcs @loc_C205E3
    lda z:$24
    jsr sub_C206C5
    bcs @loc_C205E3
    jsr sub_C20690
    bcs @loc_C205E3
    jsr sub_C205F8
    bcc @loc_C205E3
    ldx z:$87
    rts
@loc_C205E3:
    inc z:$24
    lda z:$24
    .a16
    cmp #$0003
    bcc @loc_C205C8
@loc_C205EC:
    ldx z:$87
    clc
    rts

data_C205F0:
    .byte $01, $02, $04, $08, $10, $20, $40, $80

sub_C205F8:
    lda z:$4A
    ora z:$4C
    beq @loc_C2062B
    lda z:$46
    sec
    sbc z:$56
    bpl @loc_C20609
    .a16
    eor #$FFFF
    inc a
@loc_C20609:
    sta z:$5E
    lda z:$4A
    clc
    adc z:$5A
    cmp z:$5E
    bcc @loc_C2062B
    lda z:$48
    sec
    sbc z:$58
    bpl @loc_C2061F
    eor #$FFFF
    inc a
@loc_C2061F:
    sta z:$5E
    lda z:$4C
    clc
    adc z:$5C
    cmp z:$5E
    bcc @loc_C2062B
    rts
@loc_C2062B:
    clc
    rts

sub_C2062D:
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sep #$20
    .a8
    ldx z:$8B
    lda f:data_C205F0,x
    and a:oamHighIndex,y
    rep #$20
    .a16
    bne @loc_C2068C
    lda z:$52
    ora z:$54
    beq @loc_C2068E
    lda z:$4E
    sec
    sbc z:$56
    bpl @loc_C20654
    eor #$FFFF
    inc a
@loc_C20654:
    sta z:$5E
    lda z:$52
    clc
    adc z:$5A
    cmp z:$5E
    bcc @loc_C2068E
    lda z:$50
    sec
    sbc z:$58
    bpl @loc_C2066A
    eor #$FFFF
    inc a
@loc_C2066A:
    sta z:$5E
    lda z:$54
    clc
    adc z:$5C
    cmp z:$5E
    bcc @loc_C2068E
    sep #$20
    .a8
    lda f:data_C205F0,x
    ora a:oamHighIndex,y
    sta a:oamHighIndex,y
    rep #$20
    .a16
    lda #$0000
    .i16
    ldx #$0000
    jsr sub_C230E3
@loc_C2068C:
    sec
    rts
@loc_C2068E:
    clc
    rts

sub_C20690:
    clc
    lda z:$52
    ora z:$54
    beq @loc_C206C4
    lda z:$4E
    sec
    sbc z:$56
    bpl @loc_C206A2
    .a16
    eor #$FFFF
    inc a
@loc_C206A2:
    sta z:$5E
    lda z:$52
    clc
    adc z:$5A
    cmp z:$5E
    bcc @loc_C206C4
    lda z:$50
    sec
    sbc z:$58
    bpl @loc_C206B8
    eor #$FFFF
    inc a
@loc_C206B8:
    sta z:$5E
    lda z:$54
    clc
    adc z:$5C
    cmp z:$5E
    bcc @loc_C206C4
    sec
@loc_C206C4:
    rts

sub_C206C5:
    ldx z:$87
    lda z:$24
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sep #$20
    .a8
    lda a:$000B,y
    ora a:$000B,x
    and #$03
    cmp #$03
    bne @loc_C206E9
    rep #$20
    .a16
    jsr sub_C206EF
    bcs @loc_C206E7
    sec
    rts
@loc_C206E7:
    clc
    rts
@loc_C206E9:
    rep #$20
    jsr sub_C206EF
    rts

sub_C206EF:
    lda z:$62
    sec
    sbc z:$64
    bpl @loc_C206FA
    .a16
    eor #$FFFF
    inc a
@loc_C206FA:
    cmp #$0081
    rts

sub_C206FE:
    lda a:layer2Origin,x
    ora a:controllerNewButtons+2,x
    bne @loc_C20708
    sec
    rts
@loc_C20708:
    lda a:$002B,x
    sta z:$5E
    lda a:$0066,x
    lsr a
    .a16
    eor #$FFFF
    inc a
    clc
    adc a:$0032,x
    sta z:$60
    lda a:$0066,x
    sta z:$62
    txy
    sep #$20
    .a8
    .i16
    ldx #$0000
@loc_C20726:
    lda a:layer1Origin,y
    sta z:$46,x
    bpl @loc_C20733
    lda #$FF
    sta z:$47,x
    bra @loc_C20735
@loc_C20733:
    stz z:$47,x
@loc_C20735:
    inx
    inx
    iny
    cpx #$0008
    bne @loc_C20726
    ldy z:$87
    ldx #$0000
@loc_C20742:
    lda a:controllerNewButtons,y
    sta z:$4E,x
    bpl @loc_C2074F
    lda #$FF
    sta z:$4F,x
    bra @loc_C20751
@loc_C2074F:
    stz z:$4F,x
@loc_C20751:
    inx
    inx
    iny
    cpx #$0008
    bne @loc_C20742
    rep #$20
    .a16
    lda z:$5E
    clc
    adc z:$46
    sta z:$46
    lda z:$60
    clc
    adc z:$48
    sta z:$48
    lda z:$5E
    clc
    adc z:$4E
    sta z:$4E
    lda z:$60
    clc
    adc z:$50
    sta z:$50
    clc
    rts

sub_C20779:
    lda a:layer1PixelHeight,x
    beq @loc_C207C5
    lda a:$002B,x
    sta z:$5E
    lda a:$0066,x
    lsr a
    .a16
    eor #$FFFF
    inc a
    clc
    adc a:$0032,x
    sta z:$60
    lda a:$0066,x
    sta z:$64
    txy
    sep #$20
    .a8
    .i16
    ldx #$0000
@loc_C2079C:
    lda a:layer1PixelWidth,y
    sta z:$56,x
    bpl @loc_C207A9
    lda #$FF
    sta z:$57,x
    bra @loc_C207AB
@loc_C207A9:
    stz z:$57,x
@loc_C207AB:
    inx
    inx
    iny
    cpx #$0008
    bne @loc_C2079C
    rep #$20
    .a16
    lda z:$5E
    clc
    adc z:$56
    sta z:$56
    lda z:$60
    clc
    adc z:$58
    sta z:$58
    clc
    rts
@loc_C207C5:
    sec
    rts

sub_C207C7:
    tya
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:$0000,y
    and #$00FF
    cmp #$0001
    bne @loc_C20853
    sep #$20
    .a8
    ldx z:$24
    lda f:data_C205F0,x
    ldx z:$87
    and a:oamHighIndex,x
    rep #$20
    .a16
    bne @loc_C20853
    lda a:$0002,y
    sta z:$5E
    lda a:$0004,y
    sta z:$60
    lda a:joypadHeld+3,y
    asl a
    sta z:$62
    phy
    sep #$20
    .a8
    .i16
    ldx #$0000
@loc_C20801:
    lda a:layer1Origin,y
    sta z:$46,x
    bpl @loc_C2080E
    lda #$FF
    sta z:$47,x
    bra @loc_C20810
@loc_C2080E:
    stz z:$47,x
@loc_C20810:
    inx
    inx
    iny
    cpx #$0008
    bne @loc_C20801
    ply
    ldx #$0000
@loc_C2081C:
    lda a:controllerNewButtons,y
    sta z:$4E,x
    bpl @loc_C20829
    lda #$FF
    sta z:$4F,x
    bra @loc_C2082B
@loc_C20829:
    stz z:$4F,x
@loc_C2082B:
    inx
    inx
    iny
    cpx #$0008
    bne @loc_C2081C
    rep #$20
    .a16
    lda z:$5E
    clc
    adc z:$46
    sta z:$46
    lda z:$60
    clc
    adc z:$48
    sta z:$48
    lda z:$5E
    clc
    adc z:$4E
    sta z:$4E
    lda z:$60
    clc
    adc z:$50
    sta z:$50
    clc
    rts
@loc_C20853:
    sec
    rts

sub_C20855:
    tya
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:$0000,y
    and #$00FF
    cmp #$0001
    bne @loc_C208BA
    sep #$20
    .a8
    ldx z:$8B
    lda f:data_C205F0,x
    and a:oamHighIndex,y
    rep #$20
    .a16
    bne @loc_C208BA
    lda a:layer1PixelHeight,y
    beq @loc_C208BA
    lda a:$0002,y
    sta z:$5E
    lda a:$0004,y
    sta z:$60
    lda a:joypadHeld+3,y
    asl a
    sta z:$64
    sep #$20
    .a8
    .i16
    ldx #$0000
@loc_C20891:
    lda a:layer1PixelWidth,y
    sta z:$56,x
    bpl @loc_C2089E
    lda #$FF
    sta z:$57,x
    bra @loc_C208A0
@loc_C2089E:
    stz z:$57,x
@loc_C208A0:
    inx
    inx
    iny
    cpx #$0008
    bne @loc_C20891
    rep #$20
    .a16
    lda z:$5E
    clc
    adc z:$56
    sta z:$56
    lda z:$60
    clc
    adc z:$58
    sta z:$58
    clc
    rts
@loc_C208BA:
    sec
    rts

sub_C208BC:
    jsr sub_C208E3
    sta z:$99
    lsr a
    lsr a
    lsr a
    lsr a
    sec
    .a16
    sbc #$0001
    bmi @loc_C208D1
    cmp #$0004
    bcs @loc_C208D5
    rts
@loc_C208D1:
    lda #$0000
    rts
@loc_C208D5:
    lda #$0004
    rts

sub_C208D9:
    jsr sub_C208E3
    sta z:$99
    lsr a
    lsr a
    lsr a
    lsr a
    rts

sub_C208E3:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    jsr sub_C208F1
    rts

sub_C208F1:
    lda a:$0002,x
    sta z:$95
    lda a:$0004,x
    sta z:$97
    ldx z:$87
    lda a:$002B,x
    sec
    sbc z:$95
    bpl @loc_C20909
    .a16
    eor #$FFFF
    inc a
@loc_C20909:
    sta z:$95
    lda a:$0032,x
    sec
    sbc z:$97
    bpl @loc_C20917
    eor #$FFFF
    inc a
@loc_C20917:
    sta z:$97
    clc
    adc z:$95
    rts

sub_C2091D:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:$0002,x
    sta z:$46
    lda a:$0004,x
    sta z:$4E
    ldx z:$87
    lda a:$002B,x
    sta z:$56
    lda a:$0032,x
    sta z:$5E
    jsr sub_C22E2A
    rts

sub_C20941:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:$0002,x
    sta z:$46
    lda a:$0004,x
    sta z:$4E
    ldx z:$87
    lda a:$002B,x
    sta z:$56
    lda a:$0032,x
    sta z:$5E
    jsr sub_C22E50
    rts

sub_C20965:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:$0002,x
    sta z:$46
    lda a:$0004,x
    sta z:$4E
    ldx z:$87
    lda a:$002B,x
    sta z:$56
    lda a:$0032,x
    sta z:$5E
    jsr sub_C22E77
    rts

sub_C20989:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:$0190,x
    bpl @loc_C2099B
    lda z:$C5
    rts
@loc_C2099B:
    lda a:$0182,x
    sta z:$4E
    lda a:$0184,x
    sta z:$46
    jsr sub_C22CBF
    lda z:$56
    lsr a
    cmp #$0004
    bcc @loc_C209B3
    lda #$0004
@loc_C209B3:
    rts

sub_C209B4:
    ldx z:$87
    lda a:$0190,x
    bpl @loc_C209BE
    lda z:$C5
    rts
@loc_C209BE:
    lda a:$0182,x
    sta z:$4E
    lda a:$0184,x
    sta z:$46
    jsr sub_C22CBF
    lda z:$56
    .a16
    cmp #$0004
    bcc @loc_C209D5
    lda #$0004
@loc_C209D5:
    rts

sub_C209D6:
    sty z:$95
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:$0190,x
    beq @loc_C20A21
    and z:$95
    sta z:$95
    bit #$8000
    beq @loc_C209F4
    lda #$0000
    rts
@loc_C209F4:
    bit #$0200
    beq @loc_C209FD
    lda #$0001
    rts
@loc_C209FD:
    bit #$007F
    beq @loc_C20A06
    lda #$0002
    rts
@loc_C20A06:
    bit #$0180
    beq @loc_C20A0F
    lda #$0003
    rts
@loc_C20A0F:
    bit #$1C00
    beq @loc_C20A18
    lda #$0004
    rts
@loc_C20A18:
    bit #$6000
    beq @loc_C20A21
    lda #$0005
    rts
@loc_C20A21:
    lda #$FFFF
    rts

sub_C20A25:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:$019B,x
    and #$00FF
    beq @loc_C20A3B
    lda #$0000
    rts
@loc_C20A3B:
    lda #$FFFF
    rts

sub_C20A3F:
    .a16
    lda #$FFFF
    rts

sub_C20A43:
    .a16
    lda #$FFFF
    rts

sub_C20A47:
    sta z:$C3
    lda a:$002B,x
    clc
    adc a:$003C,x
    sta a:$002B,x
    jsr sub_C215B7
    bcs @loc_C20A5D
    jsr sub_C21723
    bcc @loc_C20A71
@loc_C20A5D:
    lda a:$002B,x
    sec
    sbc a:$003C,x
    sta a:$002B,x
    lda z:$C3
    .a16
    bit #$0001
    bne @loc_C20A71
    jsr sub_C2152B
@loc_C20A71:
    lda a:$0032,x
    clc
    adc a:bg3ScrollY,x
    sta a:$0032,x
    jsr sub_C215B7
    bcs @loc_C20A85
    jsr sub_C21723
    bcc @loc_C20A99
@loc_C20A85:
    lda a:$0032,x
    sec
    sbc a:bg3ScrollY,x
    sta a:$0032,x
    lda z:$C3
    bit #$0001
    bne @loc_C20A99
    jsr sub_C21571
@loc_C20A99:
    rts

sub_C20A9A:
    sta z:$C3
    lda a:bgModeShadow,x
    clc
    adc a:eventOtherActor,x
    sta a:bgModeShadow,x
    lda a:$002B,x
    adc a:$003C,x
    sta a:$002B,x
    jsr sub_C215B7
    bcs @loc_C20AB9
    jsr sub_C21723
    bcc @loc_C20ACC
@loc_C20AB9:
    lda a:bgModeShadow,x
    sec
    sbc a:eventOtherActor,x
    sta a:bgModeShadow,x
    lda a:$002B,x
    sbc a:$003C,x
    sta a:$002B,x
@loc_C20ACC:
    lda a:displaySettingByte,x
    clc
    adc a:bg3ScrollX,x
    sta a:displaySettingByte,x
    lda a:$0032,x
    adc a:bg3ScrollY,x
    sta a:$0032,x
    jsr sub_C215B7
    bcs @loc_C20AE9
    jsr sub_C21723
    bcc @loc_C20AFC
@loc_C20AE9:
    lda a:displaySettingByte,x
    sec
    sbc a:bg3ScrollX,x
    sta a:displaySettingByte,x
    lda a:$0032,x
    sbc a:bg3ScrollY,x
    sta a:$0032,x
@loc_C20AFC:
    rts

sub_C20AFD:
    ldx z:$87
    lda a:$0060,x
    .a16
    and #$00FF
    bne @loc_C20B12
    lda a:$004C,x
    bne @loc_C20B12
    inc a:$0094,x
    jsr sub_C20B14
@loc_C20B12:
    clc
    rts

sub_C20B14:
    sep #$20
    .a8
    lda #$20
    sta a:$0060,x
    rep #$20
    .a16
    stz a:tileAnimVram,x
    .i16
    ldy #$0000
@loc_C20B23:
    lda a:$0018,x
    and #$00FF
    beq @loc_C20B3D
    phx
    phy
    tax
    lda #$0049
    jsr sub_C226F9
    ply
    plx
    inx
    iny
    cpy #$0004
    bcc @loc_C20B23
@loc_C20B3D:
    lda #$0027
    jsr sub_C224C3
    lda #$8B00
    jsr sub_C23963
    jsr sub_C20B4F
    ldx z:$87
    rts

sub_C20B4F:
    rts

sub_C20B50:
    ldx z:$87
    lda a:tileAnimVram,x
    .a16
    cmp #$0080
    bcs @loc_C20B67
    cmp #$0008
    bne @loc_C20B62
    jsr sub_C23A9A
@loc_C20B62:
    jsr sub_C20C89
    clc
    rts
@loc_C20B67:
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    bit #$0080
    bne @loc_C20B89
    lda a:dialogueRequests
    bit #$0020
    bne @loc_C20B89
    ldx z:$87
    lda a:$0072,x
    beq @loc_C20B87
    jsr sub_C20C11
@loc_C20B87:
    sec
    rts
@loc_C20B89:
    clc
    rts

sub_C20B8B:
    ldx z:$87
    lda a:tileAnimVram,x
    .a16
    cmp #$0018
    bne @loc_C20BA6
    lda #$07F8
    jsr sub_C20C11
    ldx z:$87
    jsl sub_C0006F
    ldx z:$87
    lda a:tileAnimVram,x
@loc_C20BA6:
    cmp #$0034
    bcs @loc_C20BB8
    and #$0003
    bne @loc_C20BB3
    jsr sub_C20C33
@loc_C20BB3:
    jsr sub_C20C89
    clc
    rts
@loc_C20BB8:
    stz a:column2Vram+1,x
    inc a:$0094,x
    stz a:tileAnimVram,x
    lda #$8A00
    jsr sub_C23963
    clc
    rts

sub_C20BC9:
    sta z:$0C
    jmp ($020C)

sub_C20BCE:
    ldx z:$87
    lda a:tileAnimVram,x
    .a16
    cmp #$0080
    bcs @loc_C20BED
    cmp #$0008
    bne @loc_C20BE8
    lda a:column1Vram,x
    beq @loc_C20BE5
    jsr sub_C20BC9
@loc_C20BE5:
    jsr sub_C23A9A
@loc_C20BE8:
    jsr sub_C20C89
    clc
    rts
@loc_C20BED:
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    bit #$0080
    bne @loc_C20C0F
    lda a:dialogueRequests
    bit #$0020
    bne @loc_C20C0F
    ldx z:$87
    lda a:$0072,x
    beq @loc_C20C0D
    jsr sub_C20C11
@loc_C20C0D:
    sec
    rts
@loc_C20C0F:
    clc
    rts

sub_C20C11:
    pha
    jsr sub_C20C1B
    pla
    jsl Stub_Event_TriggerFarResetDP
    rts

sub_C20C1B:
    sep #$30
    .a8
    .i8
    ldx #$00
@loc_C20C1F:
    lda a:controllerCharMask,x
    beq @loc_C20C2B
    ora #$80
    sta a:controllerCharMask,x
    bra @loc_C20C30
@loc_C20C2B:
    inx
    cpx #$03
    bcc @loc_C20C1F
@loc_C20C30:
    rep #$30
    .a16
    .i16
    rts

sub_C20C33:
    .a16
    lda #$0048
    .i16
    ldx #$000F
    jsr sub_C226F9

sub_C20C3C:
    .a16
    lda #$0040
    jsr sub_C2300B
    sta z:$99
    lda #$0040
    jsr sub_C2300B
    sta z:$9B
    ldx z:$87
    lda a:$002B,x
    sta z:$95
    lda a:$0032,x
    sta z:$97
    lda a:$0098,x
    and #$0003
    ora #$A920
    tay
    .i16
    ldx #$3197
    jsr sub_C20D53
    bcs @loc_C20C86
    lda z:$99
    sec
    sbc #$0020
    eor #$FFFF
    inc a
    clc
    adc z:$95
    sta a:$002B,x
    lda z:$9B
    sec
    sbc #$0040
    clc
    adc z:$97
    sta a:$0032,x
@loc_C20C86:
    ldx z:$87
    rts

sub_C20C89:
    ldx z:$87
@loc_C20C8B:
    lda a:$0018,x
    .a16
    and #$00FF
    beq @loc_C20CDD
    phx
    xba
    lsr a
    lsr a
    lsr a
    sta z:$1A
    clc
    adc #$001E
    adc #$0600
    sta z:$0C
    lda z:$1A
    clc
    adc #$0004
    adc #$0600
    sta z:$0F
    lda ($0C)
    sta z:$95
    lda z:$1A
    clc
    adc #$001C
    tax
    lda z:$1A
    clc
    adc #$001E
    tay
    lda z:$1A
    clc
    adc #$0004
    sta z:$1A
@loc_C20CC8:
    lda a:bgPaletteShadow,x
    sta a:bgPaletteShadow,y
    txy
    dex
    dex
    cpy z:$1A
    bne @loc_C20CC8
    lda z:$95
    sta ($0F)
    plx
    inx
    bra @loc_C20C8B
@loc_C20CDD:
    ldx z:$87
    rts

sub_C20CE0:
    sep #$20
    .a8
    lda #$C7
    sta a:$00A2,x
    rep #$20
    .a16
    rts

sub_C20CEA:
    .a16
    lda #$E600
    sta f:WMADDL
    lda #$0D52
    sta f:A1TL7
    lda #$1200
    sta f:DASL7
    sep #$20
    .a8
    lda #$00
    sta f:WMADDH
    lda #$08
    sta f:DMAP7
    lda #$80
    sta f:BBAD7
    lda #$C2
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    lda #$0800
    sta f:WMADDL
    lda #$0220
    sta f:DASL7
    sep #$20
    .a8
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    lda #$0E60
    sta f:WMADDL
    lda #$0200
    sta f:DASL7
    sep #$20
    .a8
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    rts
    .byte $00

sub_C20D53:
    stx z:$66
    sty z:$68
    sep #$20
    .a8
    .i16
    ldx #$0000
    lda z:$69
    bit #$20
    beq @loc_C20D65
    ldx #$0003
@loc_C20D65:
    lda a:tileStreamList+608,x
    beq @loc_C20D74
    inx
    cpx #$0009
    bne @loc_C20D65
    rep #$20
    .a16
    sec
    rts
@loc_C20D74:
    .a8
    lda #$01
    sta a:tileStreamList+608,x
    rep #$20
    .a16
    txa
    pha
    xba
    asl a
    clc
    adc #$E600
    tax
    lda z:$68
    sta a:$0098,x
    lda z:$66
    stz a:oamHighBit,x
    sta a:drawnY2,x
    stz a:$0094,x
    stz a:tileAnimVram,x
    stz a:cameraX2+1,x
    stz a:tileAnimFlags,x
    stz a:$0070,x
    stz a:$0062,x
    stz a:$00A3,x
    stz a:drawnX1,x
    stz a:$0018
    stz a:$001A
    pla
    clc
    rts

sub_C20DB2:
    stz a:tileStreamList+617
    sep #$20
    .a8
    lda a:fieldFramePhase
    sta a:$02C9
    bne @loc_C20DC2
    jsr sub_C20E6A
@loc_C20DC2:
    stz z:$CA
    .i16
    ldx #$0000

loc_C20DC7:
    lda a:tileStreamList+608,x
    beq loc_C20E39
    phx
    rep #$20
    .a16
    txa
    sta z:$8B
    xba
    asl a
    clc
    adc #$E600
    tax
    stx z:$87
    lda z:$8B
    xba
    lsr a
    clc
    adc #$F800
    sta z:$89
    lda a:$0098,x
    bit #$4000
    bne @loc_C20DF8
    lda a:$0099,x
    eor a:$02C9
    and #$0003
    bne loc_C20E36
@loc_C20DF8:
    lda a:$0098,x
    bit #$2000
    bne @loc_C20E1E
    lda a:$0094,x
    beq @loc_C20E16
    lda f:eventFlags+255
    bit #$0001
    bne loc_C20E36
    lda a:dialogueRequests
    bit #$0040
    bne loc_C20E36
@loc_C20E16:
    jsr sub_C20E9B
    jsr sub_C20F27
    ldx z:$87
@loc_C20E1E:
    jsr sub_C20F83
    .incbin "rom/C20E21.bin"

sub_C20E33:
    jsr sub_C20E42

loc_C20E36:
    plx
    sep #$20
    .a8

loc_C20E39:
    inx
    .i16
    cpx #$0009
    bne loc_C20DC7
    rep #$20
    .a16
    rts

sub_C20E42:
    lda a:$0098,x
    .a16
    bit #$0008
    beq @loc_C20E5E
    lda a:$002B,x
    sta a:$0FB0
    lda a:$0066,x
    lsr a
    eor z:$C7
    inc a
    clc
    adc a:$0032,x
    sta a:$0FB2
@loc_C20E5E:
    lda a:$0098,x
    bit #$0800
    beq @loc_C20E69
    jsr sub_C213AD
@loc_C20E69:
    rts

sub_C20E6A:
    .a8
    lda #$C1
    sta z:$78
    lda #$00
    sta f:WMADDH
    rep #$20
    .a16
    lda #$0F55
    sta f:WMADDL
    lda z:$CB
    sta z:$76
    sep #$30
    .a8
    .i8
    ldy #$00
@loc_C20E85:
    lda [$76],y
    sta f:WMDATA
    iny
    cpy #$4D
    bne @loc_C20E85
    stz a:$0FA8
    lda #$30
    sta a:$0FAA
    rep #$10
    .i16
    rts

sub_C20E9B:
    stz a:bg3SceneState,x
    stz a:$0055,x
    lda a:$002B,x
    sta z:$46
    lda a:$0032,x
    sta z:$4E
    .i16
    ldy #$0000
@loc_C20EAE:
    lda z:$46
    sec
    sbc a:$E002,y
    bmi @loc_C20EC7
    .a16
    cmp #$0080
    bcc @loc_C20EBE
    lda #$0080
@loc_C20EBE:
    sep #$20
    .a8
    sta a:$0050,x
    rep #$20
    .a16
    bra @loc_C20EDF
@loc_C20EC7:
    eor #$FFFF
    inc a
    cmp #$0080
    bcc @loc_C20ED3
    lda #$0080
@loc_C20ED3:
    sep #$20
    .a8
    sta a:$0050,x
    lda #$80
    sta a:bg3SceneState,x
    rep #$20
    .a16
@loc_C20EDF:
    lda z:$4E
    sec
    sbc a:$E004,y
    bmi @loc_C20EF8
    cmp #$0080
    bcc @loc_C20EEF
    lda #$0080
@loc_C20EEF:
    sep #$20
    .a8
    sta a:$0051,x
    rep #$20
    .a16
    bra @loc_C20F13
@loc_C20EF8:
    eor #$FFFF
    inc a
    cmp #$0080
    bcc @loc_C20F04
    lda #$0080
@loc_C20F04:
    sep #$20
    .a8
    sta a:$0051,x
    lda #$40
    ora a:bg3SceneState,x
    sta a:bg3SceneState,x
    rep #$20
    .a16
@loc_C20F13:
    txa
    clc
    adc #$0003
    tax
    tya
    clc
    adc #$0200
    tay
    cmp #$0600
    bcc @loc_C20EAE
    ldx z:$87
    rts

sub_C20F27:
    ldx z:$87
    jsr sub_C2058F
    jsr sub_C2052E
    jsl sub_C0002D
    sta z:$56
    .a16
    and #$00FF
    beq @loc_C20F58
    cmp #$0001
    beq @loc_C20F48
    cmp #$0002
    bne @loc_C20F58
    jsr sub_C20F59
    rts
@loc_C20F48:
    stx z:$46
    sty z:$4E
    lda z:$87
    and #$1FFF
    tax
    lda z:$46
    jsl Actor_ShowNumberFar
@loc_C20F58:
    rts

sub_C20F59:
    lda z:$56
    xba
    .a16
    and #$00FF
    cmp #$0008
    beq @loc_C20F69
    cmp #$0009
    bne @loc_C20F82
@loc_C20F69:
    sep #$20
    .a8
    ldx z:$87
    lda a:$0034,x
    and #$70
    asl a
    ora #$01
    ora a:$0034,x
    sta a:$0034,x
    lda #$C0
    sta a:nmiVector,x
    rep #$20
    .a16
@loc_C20F82:
    rts

sub_C20F83:
    inc a:tileAnimVram,x
    inc a:cameraX2+1,x
    lda a:drawnY2,x
    sta z:$76
    jmp ($0276)

sub_C20F91:
    txa
    sta z:$8B
    clc
    .a16
    adc #$E000
    sta z:$87
    tax
    sec
    sbc #$E600
    lsr a
    lsr a
    clc
    adc #$F800
    sta z:$89
    lda a:$0098,x
    sta z:$8D
    bit #$0008
    beq @loc_C20FB4
    jsr sub_C2102B
@loc_C20FB4:
    ldx z:$87
    lda a:mapEntityMode
    bit #$0040
    beq @loc_C20FC7
    lda a:$0098,x
    bit #$1000
    bne @loc_C20FC7
    rts
@loc_C20FC7:
    jsr sub_C210AC
    jsr sub_C211F4
    ldx z:$87
    lda a:$0070,x
    bit #$0004
    beq @loc_C20FEF
    bit #$0002
    beq @loc_C20FE6
    lda #$0002
    eor a:$0070,x
    sta a:$0070,x
    rts
@loc_C20FE6:
    lda #$0002
    ora a:$0070,x
    sta a:$0070,x
@loc_C20FEF:
    lda a:oamIndex
    lsr a
    lsr a
    sta z:$7F
    lda a:oamHighBit
    sta z:$81
    lda #$0080
    sta z:$83
    jsr sub_C21F80
    lda z:$7F
    asl a
    asl a
    sta a:oamIndex
    lda z:$7F
    and #$0003
    tax
    lda z:$7F
    lsr a
    lsr a
    tay
    sep #$20
    .a8
    lda f:data_D97F2D,x
    sta a:oamHighBit
    tya
    sta a:oamHighIndex
    rep #$20
    .a16
    lda #$0001
    sta a:$0FAC
    rts
