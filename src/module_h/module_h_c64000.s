; module_h/module_h_c64000.s
; C6:4000-C6:46EA
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C6"

.export sub_C64000

sub_C64000:
    php
    phb
    rep #$30
    .a16
    .i16
    ldx #$0020
    ldy #$1040
    lda #$002F
    mvn $000000,$000000
    sep #$20
    .a8
    jsr sub_C64028
    rep #$20
    .a16
    ldx #$1040
    ldy #$0020
    lda #$002F
    mvn $000000,$000000
    sep #$20
    .a8
    plb
    plp
    rtl

sub_C64028:
    .a8
    lda #$8F
    sta a:INIDISP
    lda #$01
    sta a:NMITIMEN
    stz a:HDMAEN
    lda #$02
    sta a:OBSEL
    lda #$07
    sta a:BGMODE
    stz a:MOSAIC
    stz a:BG1HOFS
    stz a:BG1HOFS
    lda #$FF
    sta a:BG1VOFS
    lda #$FE
    sta a:BG1VOFS
    lda #$80
    sta a:M7SEL
    lda #$01
    stz a:M7A
    sta a:M7A
    stz a:M7B
    stz a:M7B
    stz a:M7C
    stz a:M7C
    stz a:M7D
    sta a:M7D
    stz a:M7X
    stz a:M7X
    stz a:M7Y
    stz a:M7Y
    lda #$11
    sta a:TM
    stz a:TS
    stz a:TMW
    stz a:TSW
    stz a:CGWSEL
    stz a:CGADSUB
    lda #$E0
    sta a:COLDATA
    jsr sub_C6438F
    lda #$00
    sta a:DMAP6
    lda #$21
    sta a:BBAD6
    .i16
    ldx #$1000
    stx a:A1TL6
    stz a:A1B6
    lda #$02
    sta a:DMAP7
    lda #$22
    sta a:BBAD7
    ldx #$1020
    stx a:A1TL7
    stz a:A1B7
    stz z:$4A
    stz z:$4B
    jsr sub_C641F6
    ldx #$2801
    stx a:soundCommand
    ldx #$FF0E
    stx a:soundOperands+1
    jsl Sound_Command
    jsr sub_C6459C
    lda #$C0
    sta a:HDMAEN
    lda #$0F
    sta a:INIDISP
@loc_C640E3:
    jsr sub_C64285
    jsr sub_C6459C
    jsr sub_C641F6
    jsl sub_C646C5
    lda z:$4A
    clc
    adc #$10
    sta z:$4A
    cmp #$E0
    bne @loc_C640E3
    jsr sub_C64285
    jsr sub_C6459C
    stz a:HDMAEN
    stz a:CGADD
    lda z:$48
    sta a:CGDATA
    lda z:$49
    sta a:CGDATA
    lda #$03
    sta z:$2C
    ldx #$0010
    stx z:$2E
    bra @loc_C64122
@loc_C6411C:
    jsr sub_C64285
    jsr sub_C6459C
@loc_C64122:
    jsl sub_C646C5
    rep #$20
    .a16
    lda z:$4A
    clc
    adc z:$2E
    sta z:$4A
    sep #$20
    .a8
    dec z:$2C
    bne @loc_C6411C
    lda #$03
    sta z:$2C
    dec z:$2E
    lda z:$2E
    cmp #$01
    bne @loc_C6411C
    jsr sub_C64285
    jsr sub_C6459C
    jsl sub_C646C5
    lda #$4C
    sta a:BG1HOFS
    lda #$FF
    sta a:BG1HOFS
    lda #$D9
    sta z:$4D
    sta a:BG1VOFS
    lda #$FF
    sta a:BG1VOFS
    sta a:M7X
    stz a:M7X
    sta a:M7Y
    stz a:M7Y
    lda #$30
    sta z:$44
    ldx #$0001
    stx z:$40
    stx z:$42
    stx z:$46
    jsr sub_C644DB
    rep #$20
    .a16
    lda z:$4A
    clc
    adc #$0001
    sta z:$4A
    sep #$20
    .a8
    stz z:$45
@loc_C6418B:
    jsr sub_C64285
    jsr sub_C6459C
    jsl sub_C646C5
    lda z:$4D
    sta a:BG1VOFS
    lda #$FF
    sta a:BG1VOFS
    dec z:$4D
    lda #$10
    sta a:M7X
    stz a:M7X
    sta a:M7Y
    stz a:M7Y
    jsr sub_C644DB
    dec z:$44
    bpl @loc_C641BA
    lda #$47
    sta z:$44
@loc_C641BA:
    ldx z:$46
    stx z:$30
    lda z:$45
    sta z:$33
    jsr sub_C645D3
    rep #$20
    .a16
    lda z:$30
    lsr z:$32
    ror a
    lsr z:$32
    ror a
    clc
    adc z:$46
    sta z:$40
    sta z:$42
    lda z:$4A
    clc
    adc #$0001
    sta z:$4A
    sep #$20
    .a8
    inc z:$45
    lda z:$45
    cmp #$04
    bcc @loc_C641EE
    asl z:$46
    rol z:$47
    stz z:$45
@loc_C641EE:
    ldx z:$46
    bne @loc_C6418B
    jsr sub_C645BA
    rts

sub_C641F6:
    .i16
    ldx #$1000
    ldy #$1020
    lda z:$4A
    .a8
    cmp #$80
    bcs @loc_C64215
    sta z:$00,x
    sta a:$0000,y
    stz z:$01,x
    lda z:$48
    sta a:$0001,y
    lda z:$49
    sta a:$0002,y
    bra @loc_C6423C
@loc_C64215:
    sbc #$7F
    sta z:$00,x
    sta a:$0000,y
    stz z:$01,x
    lda #$7F
    sta z:$02,x
    sta a:$0003,y
    stz z:$03,x
    lda z:$48
    sta a:$0001,y
    sta a:$0004,y
    lda z:$49
    sta a:$0002,y
    sta a:$0005,y
    inx
    inx
    iny
    iny
    iny
@loc_C6423C:
    lda #$E0
    sec
    sbc z:$4A
    cmp #$80
    bcs @loc_C6425D
    sta z:$02,x
    sta a:$0003,y
    stz z:$03,x
    lda #$00
    sta a:$0004,y
    sta a:$0005,y
    stz z:$04,x
    lda #$00
    sta a:$0006,y
    bra @loc_C64284
@loc_C6425D:
    sbc #$7F
    sta z:$02,x
    sta a:$0003,y
    stz z:$03,x
    lda #$7F
    sta z:$04,x
    sta a:$0006,y
    stz z:$05,x
    lda #$00
    sta a:$0004,y
    sta a:$0005,y
    sta a:$0007,y
    sta a:$0008,y
    stz z:$06,x
    lda #$00
    sta a:$0009,y
@loc_C64284:
    rts

sub_C64285:
    phb
    .a8
    lda #$C7
    pha
    plb
    rep #$20
    .a16
    stz z:$4E
    lda #$0320
    sec
    sbc z:$4A
    sta z:$26
    lda #$00F0
    sec
    sbc z:$26
    bcc @loc_C642EA
    sbc #$0020
    cmp #$00E0
    bcs @loc_C642EA
    sep #$20
    .a8
    sta z:$22
    lda #$B4
    sta z:$20
    lda #$02
    sta z:$21
    .i16
    ldx #$0000
    stx z:$24
    jsl sub_C64604
    lda z:$20
    clc
    adc #$10
    sta z:$20
    lda #$02
    sta z:$24
    jsl sub_C64604
    lda z:$22
    clc
    adc #$10
    sta z:$22
    lda #$22
    sta z:$24
    jsl sub_C64604
    lda z:$20
    sec
    sbc #$10
    sta z:$20
    lda #$20
    sta z:$24
    jsl sub_C64604
    rep #$20
    .a16
@loc_C642EA:
    ldy #$FBA0
    lda #$0008
    sta z:$28
@loc_C642F2:
    lda a:$0001,y
    clc
    adc #$0010
    sec
    sbc z:$26
    bcc @loc_C64345
    sbc #$0010
    cmp #$00E0
    bcs @loc_C64345
    sep #$20
    .a8
    sta z:$22
    lda a:$0000,y
    sta z:$20
    lda #$00
    sta z:$21
    ldx #$0004
    stx z:$24
    jsl sub_C64604
    lda z:$20
    clc
    adc #$08
    sta z:$20
    inc z:$24
    jsl sub_C64604
    lda z:$20
    clc
    adc #$08
    sta z:$20
    inc z:$24
    jsl sub_C64604
    lda z:$20
    clc
    adc #$08
    sta z:$20
    inc z:$24
    jsl sub_C64604
    rep #$20
    .a16
@loc_C64345:
    iny
    iny
    iny
    dec z:$28
    bne @loc_C642F2
    ldy #$FBB8
    lda #$0008
    sta z:$28
@loc_C64354:
    lda a:$0001,y
    clc
    adc #$0020
    sec
    sbc z:$26
    bcc @loc_C64380
    sbc #$0020
    cmp #$00E0
    bcs @loc_C64380
    sep #$20
    .a8
    sta z:$22
    lda a:$0000,y
    sta z:$20
    lda #$02
    sta z:$21
    ldx #$0008
    stx z:$24
    jsl sub_C64604
    rep #$20
    .a16
@loc_C64380:
    iny
    iny
    iny
    dec z:$28
    bne @loc_C64354
    sep #$20
    .a8
    plb
    jsl sub_C6462B
    rts

sub_C6438F:
    stz a:VMAIN
    stz a:VMADDL
    stz a:VMADDH
    .a8
    lda #$01
    sta z:$20
    stz z:$21
    lda #$08
    sta a:DMAP0
    lda #$18
    sta a:BBAD0
    .i16
    ldx #$0021
    stx a:A1TL0
    stz a:A1B0
    ldy #$0004
@loc_C643B4:
    ldx #$0004
@loc_C643B7:
    lda z:$20
    sta a:VMDATAL
    inc z:$20
    dex
    bne @loc_C643B7
    ldx #$007C
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    dey
    bne @loc_C643B4
    ldx #$3E00
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    lda #$80
    sta a:VMAIN
    stz a:VMADDL
    stz a:VMADDH
    ldx #$0020
@loc_C643E8:
    stz a:VMDATAH
    stz a:VMDATAH
    dex
    bne @loc_C643E8
    phb
    lda #$C6
    pha
    plb
    ldx #$6A00
    ldy #$0200
@loc_C643FC:
    lda a:$0000,x
    pha
    and #$0F
    sta f:VMDATAH
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta f:VMDATAH
    inx
    dey
    bne @loc_C643FC
    jsr sub_C645A9
    ldx #$75D0
    lda #$00
    sta f:CGADD
    lda a:$0000,x
    sta z:$48
    lda a:$0001,x
    sta z:$49
    ldy #$0010
@loc_C6442C:
    lda a:$0000,x
    sta f:CGDATA
    lda a:$0001,x
    sta f:CGDATA
    inx
    inx
    dey
    bne @loc_C6442C
    lda #$80
    sta f:CGADD
    ldx #$75F0
    ldy #$0008
@loc_C6444B:
    lda a:$0000,x
    sta f:CGDATA
    lda a:$0001,x
    sta f:CGDATA
    inx
    inx
    dey
    bne @loc_C6444B
    plb
    ldx #$4000
    stx a:VMADDL
    lda #$01
    sta a:DMAP0
    lda #$18
    sta a:BBAD0
    ldx #$6700
    stx a:A1TL0
    lda #$C6
    sta a:A1B0
    ldx #$0080
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    ldx #$4100
    stx a:VMADDL
    ldx #$0080
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    ldx #$4200
    stx a:VMADDL
    ldx #$0080
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    ldx #$4300
    stx a:VMADDL
    ldx #$0080
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    ldx #$4040
    stx a:VMADDL
    ldx #$00C0
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    ldx #$4180
    stx a:VMADDL
    ldx #$0040
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    rts

sub_C644DB:
    phb
    .a8
    lda #$C6
    pha
    plb
    rep #$20
    .a16
    lda z:$44
    and #$00FF
    clc
    adc #$0012
    cmp #$0048
    bcc @loc_C644F3
    sbc #$0048
@loc_C644F3:
    asl a
    tax
    lda a:$46EA,x
    sta z:$30
    lda z:$40
    jsr sub_C64556
    sep #$20
    .a8
    sta f:M7A
    xba
    sta f:M7A
    rep #$20
    .a16
    lda z:$42
    jsr sub_C64556
    sep #$20
    .a8
    sta f:M7D
    xba
    sta f:M7D
    rep #$20
    .a16
    lda z:$44
    and #$00FF
    asl a
    tax
    lda a:$46EA,x
    sta z:$30
    lda z:$40
    jsr sub_C64556
    sep #$20
    .a8
    sta f:M7B
    xba
    sta f:M7B
    rep #$20
    .a16
    lda z:$30
    eor #$FFFF
    inc a
    sta z:$30
    lda z:$42
    jsr sub_C64556
    sep #$20
    .a8
    sta f:M7C
    xba
    sta f:M7C
    plb
    rts

sub_C64556:
    sta z:$32
    lda z:$30
    bpl @loc_C64560
    .a16
    eor #$FFFF
    inc a
@loc_C64560:
    sta z:$36
    stz z:$34
    .i16
    ldx #$0018
    stz z:$38
@loc_C64569:
    rol z:$34
    rol z:$36
    rol z:$38
    lda z:$38
    bcc @loc_C6457A
    sbc z:$32
    sta z:$38
    sec
    bra @loc_C64582
@loc_C6457A:
    cmp z:$32
    bcc @loc_C64582
    sbc z:$32
    sta z:$38
@loc_C64582:
    dex
    bne @loc_C64569
    lda z:$30
    bpl @loc_C64591
    lda z:$34
    eor #$FFFF
    inc a
    bra @loc_C6459B
@loc_C64591:
    lda z:$34
    cmp #$8000
    bcc @loc_C6459B
    lda #$7FFF
@loc_C6459B:
    rts

sub_C6459C:
    .a8
    lda #$80
@loc_C6459E:
    bit a:HVBJOY
    bne @loc_C6459E
@loc_C645A3:
    bit a:HVBJOY
    beq @loc_C645A3
    rts

sub_C645A9:
    lda f:HVBJOY
    .a8
    bit #$80
    bne sub_C645A9
@loc_C645B1:
    lda f:HVBJOY
    bit #$80
    beq @loc_C645B1
    rts

sub_C645BA:
    jsr sub_C6459C
    jsr sub_C6459C
    .a8
    lda #$0F
    sta a:INIDISP
    lda #$0E
@loc_C645C7:
    pha
    jsr sub_C6459C
    pla
    sta a:INIDISP
    dec a
    bpl @loc_C645C7
    rts

sub_C645D3:
    phx
    lda z:$33
    sta a:WRMPYA
    lda z:$30
    sta a:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda a:RDMPYL
    tax
    sep #$20
    .a8
    lda z:$31
    sta a:WRMPYB
    nop
    nop
    nop
    stx z:$30
    lda a:RDMPYL
    clc
    adc z:$31
    sta z:$31
    lda a:RDMPYH
    adc #$00
    sta z:$32
    plx
    rts

sub_C64604:
    rep #$20
    .a16
    lda z:$4E
    asl a
    asl a
    clc
    adc z:$4E
    clc
    adc #$1100
    tax
    inc z:$4E
    sep #$20
    .a8
    lda z:$21
    sta z:$00,x
    lda z:$20
    sta z:$01,x
    lda z:$22
    sta z:$02,x
    lda z:$24
    sta z:$03,x
    lda z:$25
    sta z:$04,x
    rtl

sub_C6462B:
    rep #$20
    .a16
    .i16
    ldx #$15E0
    ldy #$0080
    lda #$E000
@loc_C64636:
    sta a:$0000,x
    stz a:$0002,x
    inx
    inx
    inx
    inx
    dey
    bne @loc_C64636
    ldy #$0008
@loc_C64646:
    stz a:$0000,x
    stz a:$0002,x
    inx
    inx
    inx
    inx
    dey
    bne @loc_C64646
    lda z:$4E
    beq @loc_C646C2
    sta z:$30
    ldy #$1100
    ldx #$15E0
    lda #$17E0
    sta z:$32
    stz z:$34
@loc_C64666:
    lda a:$0001,y
    sta z:$00,x
    lda a:$0003,y
    sta z:$02,x
    sep #$20
    .a8
    phx
    ldx z:$32
    lda z:$34
    beq @loc_C646A8
    cmp #$01
    beq @loc_C6469F
    cmp #$02
    beq @loc_C64694
    lda a:$0000,y
    ror a
    ror a
    ror a
    and #$C0
    ora z:$00,x
    sta z:$00,x
    inx
    stx z:$32
    stz z:$34
    bra @loc_C646AF
@loc_C64694:
    lda a:$0000,y
    asl a
    asl a
    asl a
    asl a
    ora z:$00,x
    bra @loc_C646AB
@loc_C6469F:
    lda a:$0000,y
    asl a
    asl a
    ora z:$00,x
    bra @loc_C646AB
@loc_C646A8:
    lda a:$0000,y
@loc_C646AB:
    sta z:$00,x
    inc z:$34
@loc_C646AF:
    plx
    rep #$20
    .a16
    txa
    clc
    adc #$0004
    tax
    tya
    clc
    adc #$0005
    tay
    dec z:$30
    bne @loc_C64666
@loc_C646C2:
    sep #$20
    .a8
    rtl

sub_C646C5:
    stz a:OAMADDL
    stz a:OAMADDH
    .a8
    lda #$00
    sta a:DMAP0
    lda #$04
    sta a:BBAD0
    .i16
    ldx #$15E0
    stx a:A1TL0
    stz a:A1B0
    ldx #$0220
    stx a:DASL0
    lda #$01
    sta a:MDMAEN
    rtl
