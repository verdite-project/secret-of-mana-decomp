; module_c/module_c_c073db.s
; C0:73DB-C0:8000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export sub_C073DB, sub_C0747F, sub_C0748A, sub_C07594, sub_C0787E, sub_C078C3, sub_C07908
.export sub_C0793D, sub_C0794A, sub_C079C7, sub_C07A02, sub_C07AB5, sub_C07C4C, sub_C07CD4

sub_C073DB:
    sep #$20
    .a8
    .i16
    ldx #$19FD
    lda a:$1836
    sta z:$00,x
    lda a:$1808
    sta z:$01,x
    lda a:$1802
    sta z:$02,x
    lda #$C0
    sta a:$19F0
    lda a:$1876
    beq @loc_C07417
    dec a
    beq @loc_C07435
    jsl sub_D0CF08
    pha
    jsl Jump_Dialogue_ResetState
    pla
    jsl Stub_Menu_RunScreen
    jsl sub_C20018
    rep #$20
    .a16
    lda a:$19CE
    tcs
    jmp loc_C0645C
@loc_C07417:
    jsl sub_D9FC90
    beq @loc_C07450
    jsl sub_D0CF08
    jsl sub_D0C83F
    jsr sub_C0692D
    sep #$20
    .a8
    lda #$08
    tsb a:$1803
    lda #$04
    sta a:$1809
    rts
@loc_C07435:
    sep #$30
    .i8
    lda #$80
    sta a:$19F0
    lda #$80
    sta a:$1842
    jsl sub_D0DA60
    beq @loc_C07450
    jsl sub_D0DB58
    beq @loc_C07453
    jmp loc_C07275
@loc_C07450:
    jmp sub_C07271
@loc_C07453:
    jsl sub_D0CF40
    rep #$30
    .a16
    .i16
    jsr sub_C0787E
    rep #$10
    sep #$20
    .a8
    lda a:$19F3
    ldx a:$1844
    sta f:$7E002C,x
    rep #$30
    .a16
    txa
    and #$0600
    tax
    lda #$0000
    jsl sub_C10024
    lda #$01C0
    sta a:$19F0
    rts

sub_C0747F:
    jsl sub_D0CF08
    sep #$20
    .a8
    lda #$02
    sta a:$19F0

sub_C0748A:
    jsl sub_D0C800
    rep #$30
    .a16
    .i16
    stx a:$186A
    sty a:$186C
    sta a:$1840
    phy
    lda a:$1808
    and #$0003
    xba
    asl a
    clc
    adc #$E180
    clc
    adc $01,s
    sta a:$182A
    pla
    stx a:$1820
    lda a:$180A
    jsr sub_C07635
    sep #$30
    .a8
    .i8
    lda a:$185D
    jsr sub_C074D2
    pha
    jsr sub_C0794A
    jsr sub_C074D2
    asl a
    asl a
    clc
    adc $01,s
    ply
    asl a
    tax
    rep #$30
    .a16
    .i16
    jmp (.loword(data_C074E4),x)

sub_C074D2:
    sep #$30
    .a8
    .i8
    tay
    bit #$80
    bne @loc_C074E1
    lda #$00
    cpy a:$1808
    beq @loc_C074E1
    inc a
@loc_C074E1:
    inc a
    inc a
    rts

data_C074E4:
    .addr .loword(sub_C07598)
    .addr .loword(sub_C075AE)
    .addr .loword(sub_C07561)
    .addr .loword(sub_C07598)
    .addr .loword(sub_C075AE)
    .addr .loword(sub_C07504)
    .addr .loword(sub_C07527)
    .addr .loword(sub_C07598)
    .addr .loword(sub_C07561)
    .addr .loword(sub_C0751F)
    .addr .loword(sub_C07571)
    .addr .loword(sub_C0773A)
    .addr .loword(sub_C07598)
    .addr .loword(sub_C07598)
    .addr .loword(sub_C0773A)
    .addr .loword(sub_C07715)

sub_C07504:
    sep #$20
    .a8
    lda a:$180A
    cmp a:$185C
    beq sub_C07527
    sta a:$185C
    jsr sub_C07908
    jsr sub_C0794A
    sep #$20
    sta a:$185D
    jmp loc_C07275

sub_C0751F:
    rep #$30
    .a16
    .i16
    lda a:$185C
    jsr sub_C07635

sub_C07527:
    rep #$30
    .a16
    .i16
    ldx a:$182C
    lda f:$7ECC00,x
    and #$003F
    ldy a:$1808
    jsl sub_C079C7
    beq sub_C07598
    rep #$30
    lda a:$1808
    jsr sub_C076CC
    sep #$20
    .a8
    pha
    ldx a:$182C
    lda f:$7ECC00,x
    ora $01,s
    sta f:$7ECC00,x
    jsl sub_D0D1FB
    ldx a:$182A
    jsr sub_C07A7D
    pla
    bra sub_C0759E

sub_C07561:
    rep #$30
    .a16
    .i16
    ldx a:$182A
    jsr sub_C07A54
    jsr sub_C079F9
    bne sub_C07598
    jsr sub_C075AE

sub_C07571:
    sep #$20
    .a8
    lda a:$1809
    cmp #$03
    beq sub_C07598
    lda a:$1808
    jsr sub_C076CC
    ldx a:$182A
    lda a:$1840
    jsr sub_C07A7D

loc_C07589:
    jsr sub_C075E4
    sep #$20
    .a8
    lda #$42
    trb a:$1803
    rts

sub_C07594:
    jsl sub_D0CF00

sub_C07598:
    jsr sub_C07908
    jmp loc_C0760A

sub_C0759E:
    lda a:$19F0
    bmi sub_C075E4
    lda a:$1808
    sta a:$19F2
    jsr sub_C07699
    bra sub_C075E4

sub_C075AE:
    rep #$30
    .a16
    .i16
    ldx a:$182A
    jsr sub_C07A54
    jsr sub_C079F9
    bne sub_C07598
    sep #$20
    .a8
    lda a:$180A
    jsr sub_C07635
    jsr sub_C0794A
    cmp #$FE
    bne @loc_C075D0
    lda a:$185C
    jsr sub_C07635
@loc_C075D0:
    ldx a:$182C
    rep #$20
    .a16
    lda a:$186A
    clc
    adc #$000B
    sta a:$1851
    jsr sub_C07E12
    bra loc_C07589

sub_C075E4:
    rep #$30
    .a16
    .i16
    lda a:$1808
    asl a
    xba
    and #$FF00
    tax
    jsr sub_C07A28
    jsr sub_C0761A
    sep #$20
    .a8
    lda a:$1808
    asl a
    bne @loc_C075FE
    inc a
@loc_C075FE:
    sta a:$19F2

loc_C07601:
    sep #$20
    .a8
    lda a:$19F0
    cmp #$02
    beq loc_C0760D

loc_C0760A:
    jsr sub_C0692D

loc_C0760D:
    sep #$20
    .a8
    lda #$40
    trb a:$1803
    lda #$02
    tsb a:$1803
    rts

sub_C0761A:
    sep #$20
    .a8
    lda #$04
    tsb a:$1802
    lda #$02
    tsb a:$1803
    jsr sub_C07908
    jsr sub_C07922
    jsr sub_C07971
    jsr sub_C06943
    jmp sub_C06BF8

sub_C07635:
    sep #$20
    .a8
    rep #$10
    .i16
    phx
    clc
    adc a:$182E
    tax
    cmp a:$180B
    bcc @loc_C07651
    sec
    sbc a:$180B
    tax
    lda a:$1809
    cmp #$04
    bcc @loc_C07651
    inx
@loc_C07651:
    lda a:$1809
    cmp #$03
    bne @loc_C0767C
    phx
    sep #$10
    .i8
    txy
    rep #$10
    .i16
    ldx a:$186A
@loc_C07661:
    lda f:$7ECC00,x
    inx
    cmp #$FF
    beq @loc_C07661
    dey
    bpl @loc_C07661
    dex
    rep #$20
    .a16
    txa
    sec
    sbc a:$1820
    sta $01,s
    sep #$20
    .a8
    plx
    bra @loc_C0768A
@loc_C0767C:
    cmp #$04
    bcc @loc_C0768A
    txa
    inc a
    cmp a:$180B
    bne @loc_C0768A
    ldx #$0000
@loc_C0768A:
    txa
    rep #$30
    .a16
    and #$00FF
    clc
    adc a:$1820
    sta a:$182C
    plx
    rts

sub_C07699:
    jsr sub_C07A54
    rep #$30
    .a16
    .i16
    asl a
    asl a
    pha
    asl a
    clc
    adc $01,s
    pla
    phx
    tax
    sep #$20
    .a8
    lda f:Stats_Weapons,x
    plx
    sta f:$7E0001,x
    rep #$30
    .a16
    txa
    and #$FF80
    tax
    sep #$20
    .a8
    lda #$00
    sta f:$7E0015,x
    sta f:$7E001D,x
    rts

sub_C076C7:
    php
    sep #$30
    .a8
    .i8
    bra loc_C076D5

sub_C076CC:
    php
    sep #$30
    .a8
    .i8
    stz a:$1820
    inc a:$1820

loc_C076D5:
    inc a
    rep #$20
    .a16
    xba
    lsr a
    lsr a
    and #$00C0
    sep #$20
    .a8
    pha
    ldx a:$186A
    .i8
    ldy #$0B
    lda a:$1809
    cmp #$03
    bne @loc_C076EF
    ldy #$08
@loc_C076EF:
    lda f:$7ECC00,x
    cmp #$FF
    beq @loc_C076FD
    and #$C0
    cmp $01,s
    beq @loc_C07703
@loc_C076FD:
    inx
    dey
    bne @loc_C076EF
    bra @loc_C07712
@loc_C07703:
    lda a:$1820
    beq @loc_C07712
    lda f:$7ECC00,x
    and #$3F
    sta f:$7ECC00,x
@loc_C07712:
    pla
    plp
    rts

sub_C07715:
    sep #$30
    .a8
    .i8
    lda a:$185C
    cmp a:$180A
    bne loc_C0777D
    ldy a:$180B
    ldx #$00
    lda a:$1808
    inc a
@loc_C07728:
    cmp a:$18A0,x
    beq loc_C07735
    inx
    inx
    dey
    bne @loc_C07728

loc_C07732:
    jmp sub_C07598

loc_C07735:
    txa
    lsr a
    sta a:$185C

sub_C0773A:
    sep #$20
    .a8
    lda #$20
    tsb a:$1804
    jsl sub_D0C800
    rep #$30
    .a16
    .i16
    sty a:$1853
    stz a:$1820
    lda a:$185C
    jsr sub_C07866
    stx a:$184F
    sty a:$1855
    lda a:$180A
    jsr sub_C07866
    stx a:$1851
    sty a:$1857
    sep #$20
    .a8
    lda a:$19F0
    cmp #$02
    bne loc_C0777F
    lda f:actors+28,x
    bne loc_C0777D
    ldx a:$184F
    lda f:actors+28,x
    beq loc_C0777F

loc_C0777D:
    bra loc_C07732

loc_C0777F:
    rep #$30
    .a16
    .i16
    inc a:$1820
    lda a:$185C
    jsr sub_C07866
    lda a:$180A
    jsr sub_C07866
    lda a:$184F
    clc
    adc a:$1853
    tax
    jsr sub_C07A54
    pha
    phx
    lda a:$1851
    clc
    adc a:$1853
    tax
    jsr sub_C07A54
    plx
    jsr sub_C0781E
    lda a:$1851
    clc
    adc a:$1853
    tax
    pla
    jsr sub_C0781E
    lda a:$184F
    ldy a:$1857
    jsr sub_C077E7
    lda a:$1851
    ldy a:$1855
    jsr sub_C077E7
    sep #$20
    .a8
    lda a:$1850
    bne @loc_C077D2
    inc a
@loc_C077D2:
    sta a:$19F2
    lda a:$1852
    bne @loc_C077DB
    inc a
@loc_C077DB:
    ora a:$19F2
    sta a:$19F2
    jsr sub_C0761A
    jmp loc_C07601

sub_C077E7:
    rep #$30
    .a16
    .i16
    pha
    clc
    adc a:$1853
    tax
    sep #$20
    .a8
    jsr sub_C07A54
    tyx
    ply
    cmp #$15
    bne @loc_C07801
    lda a:$1809
    cmp #$03
    bne @loc_C0781B
@loc_C07801:
    lda f:$7ECC00,x
    pha
    rep #$20
    .a16
    tya
    lsr a
    clc
    adc #$0100
    lsr a
    lsr a
    sep #$20
    .a8
    ora $01,s
    sta $01,s
    pla
    sta f:$7ECC00,x
@loc_C0781B:
    rep #$30
    .a16
    rts

sub_C0781E:
    rep #$30
    .a16
    .i16
    phx
    pha
    pha
    txa
    lsr a
    xba
    tay
    pla
    jsl sub_C079C7
    bne @loc_C0783E
    sep #$20
    .a8
    lda a:$1809
    cmp #$03
    beq @loc_C0783E
    rep #$30
    .a16
    lda #$0015
    sta $01,s
@loc_C0783E:
    rep #$30
    pla
    plx
    sep #$20
    .a8
    and #$7F
    jsr sub_C07A7D
    phx
    lda a:$1809
    cmp #$03
    bne @loc_C0785B
    rep #$20
    .a16
    txa
    ora #$E180
    tax
    jsr sub_C07699
@loc_C0785B:
    rep #$30
    pla
    and #$0600
    tax
    jsr sub_C07A28
    rts

sub_C07866:
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    tax
    lda a:$18A0,x
    and #$000F
    dec a
    pha
    jsr sub_C076C7
    txy
    pla
    xba
    asl a
    tax
    rts

sub_C0787E:
    rep #$30
    .a16
    .i16
    ldx a:$1822
    lda z:$00,x
    cmp #$FFFF
    beq @loc_C07897
    and #$0E00
    xba
    lsr a
    sep #$20
    .a8
    sta a:$19F3
    rep #$20
    .a16
    rts
@loc_C07897:
    sep #$20
    .a8
    lda #$00
    ldx a:$1812
    beq @loc_C078A2
    ora #$01
@loc_C078A2:
    ldx a:$1814
    beq @loc_C078A9
    ora #$02
@loc_C078A9:
    ldx a:$1816
    beq @loc_C078B0
    ora #$04
@loc_C078B0:
    ora #$20
    tax
    lda a:$1842
    bpl @loc_C078BD
    txa
    and #$07
    ora #$40
@loc_C078BD:
    sta a:$19F3
    rep #$20
    .a16
    rts

sub_C078C3:
    php
    sep #$30
    .a8
    .i8
    ldy #$20
    ora #$00
    bpl @loc_C078CE
    ldy #$E0
@loc_C078CE:
    phy
    lda f:$7ECC48,x
    tay
    clc
    adc $01,s
    and #$E0
    sta $01,s
    tya
    and #$1F
    ora $01,s
    sta f:$7ECC48,x
    and #$E0
    bne @loc_C07905
@loc_C078E8:
    cpx #$0B
    bcs @loc_C078F7
    lda f:$7ECC49,x
    sta f:$7ECC48,x
    inx
    bra @loc_C078E8
@loc_C078F7:
    lda #$FF
    sta f:$7ECC48,x
    dec a:$1873
    bpl @loc_C07905
    stz a:$1873
@loc_C07905:
    ply
    plp
    rtl

sub_C07908:
    rep #$30
    .a16
    .i16
    ldx #$0000
@loc_C0790D:
    lda a:$18C0,x
    and #$FF7F
    sta a:$18C0,x
    txa
    clc
    adc #$0010
    tax
    cpx #$00C0
    bcc @loc_C0790D
    rts

sub_C07922:
    rep #$30
    .a16
    .i16
    ldx #$0000
@loc_C07927:
    lda #$0000
    sta a:$18C0,x
    txa
    clc
    adc #$0010
    tax
    cpx #$001C
    bcc @loc_C07927
    jsl sub_C0793D
    rts

sub_C0793D:
    .a16
    lda #$E800
    sta a:oamBuffer+44
    sta a:oamBuffer+48
    sta a:oamBuffer+52
    rtl

sub_C0794A:
    sep #$30
    .a8
    .i8
    lda a:$180A
    asl a
    pha
    asl a
    asl a
    asl a
    tax
    lda a:$18C0,x
    ora #$80
    sta a:$18C0,x
    pla
    tax
    lda a:$18A0,x
    dec a
    tay
    lda a:$1880,x
    cmp f:data_D8FF16
    bne @loc_C0796F
    ldy #$FE
@loc_C0796F:
    tya
    rts

sub_C07971:
    rep #$30
    .a16
    .i16
    lda a:$182A
    pha
    lda a:$186A
    sta a:$182C
    lda a:$186C
    sta a:$182A
    ldx a:$182C
    lda a:$1809
    and #$00FF
    tay
    lda a:$180B
    and #$00FF
    cpy #$0003
    beq @loc_C07999
    dec a
@loc_C07999:
    pha
    lda f:$7ECC00,x
    jsl sub_D0D275
    inx
    pla
    dec a
    bne @loc_C07999
    ldx #$18C0
    ldy #$0000
    lda a:$180B
    and #$00FF
@loc_C079B3:
    pha
    jsr sub_C070A3
    txa
    clc
    adc #$0010
    tax
    pla
    iny
    dec a
    bne @loc_C079B3
    pla
    sta a:$182A
    rts

sub_C079C7:
    sep #$30
    .a8
    .i8
    ldx a:$1809
    cpx #$03
    beq @loc_C079E3
    jsl sub_C07A02
    dey
    bmi @loc_C079DC
    asl a
    dey
    bmi @loc_C079DC
    asl a
@loc_C079DC:
    bit #$40
    bne @loc_C079F6
@loc_C079E0:
    lda #$00
    rtl
@loc_C079E3:
    rep #$30
    .a16
    .i16
    lda a:$182A
    and #$FE00
    tax
    sep #$20
    .a8
    lda f:$7E0191,x
    and #$C7
    bne @loc_C079E0
@loc_C079F6:
    lda #$01
    rtl

sub_C079F9:
    sep #$30
    .a8
    .i8
    jsl sub_C07A02
    bit #$80
    rts

sub_C07A02:
    php
    rep #$30
    .a16
    .i16
    and #$003F
    asl a
    pha
    asl a
    asl a
    clc
    adc $01,s
    tax
    pla
    sep #$20
    .a8
    lda f:Stats_Armor,x
    and #$80
    pha
    lda f:data_D03ED5,x
    and #$E0
    lsr a
    ora $01,s
    tax
    pla
    txa
    plp
    rtl

sub_C07A28:
    php
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    phx
    jsl sub_C00036
    plx
    txa
    xba
    lsr a
    and #$0003
    tay
    sep #$20
    .a8
    lda a:$CC7D,y
    cmp f:actors+412,x
    bcc @loc_C07A51
    lda f:actors+412,x
    sta a:$CC7D,y
@loc_C07A51:
    plb
    plp
    rts

sub_C07A54:
    phx
    php
    rep #$30
    .a16
    .i16
    txa
    and #$067F
    tax
    sep #$20
    .a8
    cmp #$63
    bne @loc_C07A71
    lda f:actors+384,x
    cmp #$F1
    bcc @loc_C07A75
    lda f:actors+389,x
    bra @loc_C07A75
@loc_C07A71:
    lda f:actors+384,x
@loc_C07A75:
    rep #$20
    .a16
    and #$00FF
    plp
    plx
    rts

sub_C07A7D:
    phx
    php
    rep #$30
    .a16
    .i16
    pha
    txa
    and #$067F
    tax
    sep #$20
    .a8
    cmp #$63
    bne @loc_C07AA9
    lda f:actors+384,x
    cmp #$F1
    bcc @loc_C07A9D
    lda $01,s
    sta f:actors+389,x
    bra @loc_C07AAF
@loc_C07A9D:
    lda $01,s
    sta f:actors+384,x
    sta f:actors+389,x
    bra @loc_C07AAF
@loc_C07AA9:
    lda $01,s
    sta f:actors+384,x
@loc_C07AAF:
    rep #$30
    .a16
    pla
    plp
    plx
    rts

sub_C07AB5:
    jsl sub_D0CF08
    sep #$30
    .a8
    .i8
    lda #$40
    tsb a:$1804
    lda a:$1847
    dec a
    asl a
    tax
    rep #$30
    .a16
    .i16
    jmp (.loword(data_C07ACB),x)

data_C07ACB:
    .addr .loword(sub_C07AD1)
    .addr .loword(sub_C07B17)
    .addr .loword(sub_C07B95)

sub_C07AD1:
    jsr sub_C07E30
    bne loc_C07B0C
    rep #$30
    .a16
    .i16
    lda a:$180A
    and #$00FF
    clc
    adc a:$183C
    tax
    lda f:data_D80000,x
    jsr sub_C07C7B
    cpx #$0000
    bne loc_C07B0D
    jsr sub_C07D83
    bne loc_C07B12
    jsr sub_C07D0D

loc_C07AF7:
    jsr sub_C07B00
    .i16
    ldx #$FE20
    jmp sub_C07E95

sub_C07B00:
    jsl sub_D0CF28
    jsl sub_D0D599
    jsl sub_D0D599

loc_C07B0C:
    rts

loc_C07B0D:
    .i16
    ldx #$FE2D
    bra loc_C07B7D

loc_C07B12:
    .i16
    ldx #$FE49
    bra loc_C07B7D

sub_C07B17:
    jsr sub_C07E30
    bne loc_C07B0C
    jsl sub_D0C800
    rep #$30
    .a16
    .i16
    cpx #$0054
    bne @loc_C07B2A
    ldx #$0048
@loc_C07B2A:
    stx a:$1840
    sty a:$184F
    phx
    jsl sub_C06BE2
    rep #$20
    and #$00FF
    clc
    adc $01,s
    plx
    tax
    stx a:$183E
    sep #$20
    .a8
    lda f:$7ECC00,x
    and #$3F
    clc
    adc #$7B
    cpx #$0048
    bcc @loc_C07B5B
    lda f:$7ECC00,x
    and #$1F
    clc
    adc #$BA
@loc_C07B5B:
    rep #$30
    .a16
    jsr sub_C07CA5
    cmp #$FFFF
    beq @loc_C07B7A
    jsr sub_C07DB1
    bne @loc_C07B7A
    jsr sub_C07D34
    jsl sub_D9FC90
    beq @loc_C07B76
    jmp loc_C07AF7
@loc_C07B76:
    stz a:$1826
    rts
@loc_C07B7A:
    ldx #$FE65

loc_C07B7D:
    jsl sub_D0CF00

sub_C07B81:
    jmp sub_C07E95

loc_C07B84:
    .i16
    ldx #$FE96
    bra loc_C07B7D

loc_C07B89:
    rep #$30
    .a16
    .i16
    ldx #$FEB5
    bra loc_C07B7D

loc_C07B90:
    .i16
    ldx #$FED1
    bra loc_C07B7D

sub_C07B95:
    jsr sub_C07E30
    beq @loc_C07B9B
    rts
@loc_C07B9B:
    rep #$30
    .a16
    .i16
    jsl sub_C07C4C
    sep #$20
    .a8
    rep #$10
    lda f:eventFlags+176,x
    cmp #$08
    bcs loc_C07B90
    cmp f:eventFlags+184,x
    bcs loc_C07B89
    rep #$30
    .a16
    lda a:$1842
    and #$00FF
    asl a
    clc
    adc f:data_D8FB82
    tax
    lda f:data_D80000,x
    sta a:$1822
    jsr sub_C07C86
    cpx #$0000
    bne loc_C07B84
    sep #$30
    .a8
    .i8
    ldx a:$1843
    lda f:eventFlags+176,x
    inc a
    sta f:eventFlags+176,x
    lda #$02
    sta a:$19F0
    lda a:$1808
    sta a:$19F2
    rep #$10
    .i16
    ldx a:$183E
    lda f:$7ECC00,x
    inc a
    sta f:$7ECC00,x
    bit #$C0
    beq @loc_C07C28
    rep #$20
    .a16
    and #$00C0
    pha
    txa
    sec
    sbc #$0054
    tay
    jsl sub_C06481
    sta a:$1839
    pla
    asl a
    asl a
    sec
    sbc #$0100
    and #$0300
    asl a
    tax
    sep #$20
    .a8
    lda a:$1839
    sta f:actors+488,x
    jsl sub_C00036
@loc_C07C28:
    jsr sub_C07D0D
    jsr sub_C07B00
    sep #$20
    lda #$80
    tsb a:$1804
    rep #$30
    .a16
    ldx #$FE7E
    jsr sub_C07E95
    jsl sub_C06BE2
    sep #$20
    .a8
    sta a:$1846
    jsr sub_C068FF
    jmp sub_C068F1

sub_C07C4C:
    jsl sub_C06BE2
    rep #$30
    .a16
    .i16
    and #$00FF
    tay
    ldx #$0054
    sep #$20
    .a8
@loc_C07C5B:
    lda f:$7ECC00,x
    inx
    cmp #$FF
    beq @loc_C07C5B
    dey
    bpl @loc_C07C5B
    dex
    stx a:$183E
    sep #$30
    .i8
    and #$3F
    sta a:$1842
    txa
    sec
    sbc #$54
    tax
    stx a:$1843
    rtl

sub_C07C7B:
    rep #$30
    .a16
    .i16
    pha
    jsr sub_C07CA5
    jsr sub_C07C86
    pla
    rts

sub_C07C86:
    rep #$30
    .a16
    .i16
    pha
    ldx #$0000
    lda f:$7ECC6A
    sec
    sbc $01,s
    bcs @loc_C07CA1
    sep #$20
    .a8
    lda f:$7ECC6C
    dec a
    cmp #$FF
    bne @loc_C07CA1
    inx
@loc_C07CA1:
    rep #$30
    .a16
    pla
    rts

sub_C07CA5:
    rep #$30
    .a16
    .i16
    and #$00FF
    ldx #$FB84
@loc_C07CAD:
    cmp f:data_D80000,x
    bcs @loc_C07CBB
    inx
    inx
    inx
    inx
    inx
    inx
    bra @loc_C07CAD
@loc_C07CBB:
    sec
    sbc f:data_D80000,x
    asl a
    pha
    lda f:data_D80004,x
    clc
    adc $01,s
    tax
    pla
    lda f:data_D80000,x
    jsl sub_C07CD4
    rts

sub_C07CD4:
    sta a:$1822
    tay
    .a16
    cmp #$FFFF
    beq @loc_C07D07
    sep #$20
    .a8
    lda a:$1847
    dec a
    bne @loc_C07CF3
    lda #$99
    cmp a:$185B
    bne @loc_C07D07
    rep #$20
    .a16
    asl a:$1822
    bra @loc_C07D07
@loc_C07CF3:
    sep #$20
    .a8
    dec a
    bne @loc_C07D07
    lda #$03
    jsl sub_D0D7E2
    rep #$20
    .a16
    lda a:RDDIVL
    asl a
    sta a:$1822
@loc_C07D07:
    rep #$20
    lda a:$1822
    rtl

sub_C07D0D:
    rep #$30
    .a16
    .i16
    lda a:$1822
    pha
    ldx #$0000
    lda f:$7ECC6A
    sec
    sbc $01,s
    php
    sta f:$7ECC6A
    plp
    bcs @loc_C07D30
    sep #$20
    .a8
    lda f:$7ECC6C
    dec a
    sta f:$7ECC6C
@loc_C07D30:
    rep #$30
    .a16
    pla
    rts

sub_C07D34:
    rep #$30
    .a16
    .i16
    lda a:$1822
    pha
    ldx #$0000
    lda f:$7ECC6A
    clc
    adc $01,s
    php
    sta f:$7ECC6A
    plp
    bcc @loc_C07D57
    sep #$20
    .a8
    lda f:$7ECC6C
    inc a
    sta f:$7ECC6C
@loc_C07D57:
    sep #$20
    lda f:$7ECC6C
    cmp #$98
    bcc @loc_C07D7F
    bne @loc_C07D6E
    rep #$20
    .a16
    lda f:$7ECC6A
    cmp #$967F
    bcc @loc_C07D7F
@loc_C07D6E:
    sep #$20
    .a8
    lda #$98
    sta f:$7ECC6C
    rep #$20
    .a16
    lda #$967F
    sta f:$7ECC6A
@loc_C07D7F:
    rep #$30
    pla
    rts

sub_C07D83:
    rep #$30
    .a16
    .i16
    and #$00FF
    sec
    sbc #$007B
    cmp #$003F
    bcc @loc_C07D99
    sec
    sbc #$003F
    clc
    adc #$0040
@loc_C07D99:
    jsl Stub_Item_Give
    sep #$20
    .a8
    lda f:eventFlags+15
    pha
    lda #$00
    sta f:eventFlags+15
    pla
    rep #$20
    .a16
    and #$00FF
    rts

sub_C07DB1:
    rep #$30
    .a16
    .i16
    ldy #$000B
    ldx a:$183E
    lda f:$7ECC00,x
    cpx #$0048
    bcc @loc_C07DD4
    sep #$20
    .a8
    sec
    sbc #$20
    sta f:$7ECC00,x
    and #$F0
    bne loc_C07E2A
    ldy #$000C
    bra @loc_C07E01
@loc_C07DD4:
    sep #$20
    bit #$C0
    beq @loc_C07E01
    sec
    sbc #$40
    rep #$20
    .a16
    phx
    phy
    and #$00C0
    asl a
    asl a
    asl a
    clc
    adc a:$184F
    tax
    sep #$20
    .a8
    lda #$15
    sta f:actors+384,x
    rep #$20
    .a16
    txa
    and #$0600
    tax
    jsl sub_C00036
    ply
    plx
@loc_C07E01:
    sep #$20
    .a8
    lda #$40
    trb a:$1804
    rep #$30
    .a16
    tya
    clc
    adc a:$1840
    sta a:$1851

sub_C07E12:
    sep #$20
    .a8
    inx
    lda f:$7ECC00,x
    cpx a:$1851
    beq @loc_C07E24
    sta f:$7ECBFF,x
    bra sub_C07E12
@loc_C07E24:
    lda #$FF
    sta f:$7ECBFF,x

loc_C07E2A:
    rep #$20
    .a16
    lda #$0000
    rts

sub_C07E30:
    sep #$20
    .a8
    lda #$40
    tsb a:$1803
    jsr sub_C0794A
    sep #$20
    lda #$80
    tsb a:$1804
    rep #$30
    .a16
    .i16
    ldx #$FEEC
    jsr sub_C07B81
    sep #$20
    .a8
    lda #$80
    trb a:$1804
@loc_C07E50:
    sep #$20
    lda a:$1801
    cmp #$80
    beq @loc_C07E70
    cmp #$40
    beq @loc_C07E62
    jsr sub_C07E80
    bra @loc_C07E50
@loc_C07E62:
    sep #$20
    lda #$02
    tsb a:$1803
    jsr sub_C07ED5
    sep #$20
    lda #$01
@loc_C07E70:
    php
    jsr sub_C07908
    jsr sub_C07E80
    sep #$20
    lda #$40
    trb a:$1803
    plp
    rts

sub_C07E80:
    jsr sub_C0695E
    sep #$20
    .a8
    lda #$40
    bit a:$1803
    beq @loc_C07E8F
    jsr sub_C06BF8
@loc_C07E8F:
    rep #$20
    .a16
    lda a:$1800
    rts

sub_C07E95:
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda #$01
    bit a:dialogueRequests
    beq @loc_C07EA6
    phx
    jsl Jump_Dialogue_ResetState
    plx
@loc_C07EA6:
    lda #$D9
    sta a:textStreamPtr+2
    stx a:textStreamPtr
    jsl Jump_Dialogue_UpdateSingleLine
    jsl sub_D0D5C1
@loc_C07EB6:
    rep #$30
    .a16
    jsl sub_D0D5C1
    jsr sub_C07E80
    bit #$CFC0
    bne @loc_C07EB6
@loc_C07EC4:
    jsr sub_C07E80
    bit #$CFC0
    beq @loc_C07EC4
    sep #$20
    .a8
    lda #$80
    bit a:$1804
    bne loc_C07EDE

sub_C07ED5:
    .a8
    lda #$04
    tsb a:$1802
    jsl sub_D0D5C1

loc_C07EDE:
    rts
    .incbin "rom/C07EDF.bin"

sub_C07EF5:
    .i16
    cpy #$0A00
    asl a
    asl a
    clc
    adc a:$184F
    tax
    sep #$20
    .a8
    lda #$15
    sta f:actors+384,x
    rep #$20
    .a16
    txa
    and #$0600
    tax
    jsl sub_C00036
    ply
    plx
    sep #$20
    .a8
    lda #$40
    trb a:$1804
    rep #$30
    .a16
    tya
    clc
    adc a:$1840
    sta a:$1851
@loc_C07F25:
    sep #$20
    .a8
    inx
    lda f:$7ECC00,x
    cpx a:$1851
    beq @loc_C07F37
    sta f:$7ECBFF,x
    bra @loc_C07F25
@loc_C07F37:
    lda #$FF
    sta f:$7ECBFF,x
    rep #$20
    .a16
    lda #$0000
    rts
    .incbin "rom/C07F43.bin"

sub_C07FE4:
    tsb z:$18
    bne @loc_C07FF1
    .a8
    lda #$04
    tsb a:$1802
    jsl sub_D0D5C1
@loc_C07FF1:
    rts
    .byte $04, $18, $D0, $09, $A9, $04, $0C, $02, $18, $22, $B4, $D5, $D0, $60
