; module_c/module_c_c06400.s
; C0:6400-C0:73DB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export sub_C06400, sub_C06403, sub_C06409, data_C0640C, sub_C06411, sub_C06414, sub_C06417
.export sub_C0641A, sub_C0641D, sub_C06420, sub_C06423, sub_C06426, loc_C0645C, sub_C06481
.export sub_C064A4, sub_C068EA, sub_C068F1, sub_C068FF, sub_C0692D, sub_C0693F, sub_C06943
.export sub_C0695A, sub_C0695E, sub_C06BE2, sub_C06BF8, sub_C070A3, sub_C070DB, sub_C070DF
.export sub_C07271, loc_C07275, sub_C073AC

sub_C06400:
    jmp sub_C06433

sub_C06403:
    jmp sub_C06594

sub_C06406:
    jmp sub_C078C3

sub_C06409:
    jmp sub_C06429

data_C0640C:
    .byte $C0, $18, $4C, $2E, $64

sub_C06411:
    jmp sub_C06617

sub_C06414:
    jmp sub_C0663E

sub_C06417:
    jmp sub_C06653

sub_C0641A:
    jmp sub_C06460

sub_C0641D:
    jmp sub_C06474

sub_C06420:
    jmp sub_C064BD

sub_C06423:
    jmp sub_C064B3

sub_C06426:
    jmp sub_C06481

sub_C06429:
    jsl sub_D0C856
    rtl
    .byte $22, $10, $CA, $D0, $6B

sub_C06433:
    php
    phb
    phd
    jsl sub_C064A4
    rep #$30
    .a16
    .i16
    lda #$0000
    tax
    sep #$20
    .a8
    sta a:$1806
    sta a:$1807
@loc_C06448:
    sta a:$1870,x
    inx
    cpx #$0010
    bcc @loc_C06448
    lda #$03
    sta a:$1870
    sta a:$1871
    sta a:$1872

loc_C0645C:
    pld
    plb
    plp
    rtl

sub_C06460:
    php
    phb
    phd
    jsl sub_C064A4
    sep #$20
    .a8
    lda #$01
    tsb a:$1803
    jsl sub_D0CD2A
    bra loc_C0645C

sub_C06474:
    php
    phb
    phd
    jsl sub_C064A4
    jsl sub_D0CD6D
    bra loc_C0645C

sub_C06481:
    phx
    phy
    php
    phb
    phd
    jsl sub_C064A4
    sep #$30
    .a8
    .i8
    lda #$03
    sta a:$1809
    tya
    clc
    adc #$54
    tax
    lda f:$7ECC00,x
    jsl sub_D0D1FB
    pld
    plb
    plp
    ply
    plx
    rtl

sub_C064A4:
    rep #$30
    .a16
    .i16
    pha
    lda #$0000
    tcd
    sep #$20
    .a8
    pha
    plb
    rep #$30
    .a16
    pla
    rtl

sub_C064B3:
    php
    phb
    phd
    sep #$30
    .a8
    .i8
    stx a:$1821
    bra loc_C064C5

sub_C064BD:
    php
    phb
    phd
    sep #$20
    .a8
    stz a:$1821

loc_C064C5:
    sta a:$1820
    jsl sub_C064A4
    jsr sub_C064D1
    bra loc_C0645C

sub_C064D1:
    rep #$10
    .i16
    sep #$20
    .a8
    ldy #$0000
    lda a:$1820
    beq @loc_C06514
    cmp #$15
    beq @loc_C06514
    cmp #$2A
    beq @loc_C06514
    ldx #$0024
    cmp #$15
    bcc @loc_C06516
    ldx #$0030
    cmp #$2A
    bcc @loc_C06516
    ldx #$003C
    cmp #$3F
    bcc @loc_C06516
    sec
    sbc #$40
    sta a:$1820
    ldx #$0048
    cmp #$0C
    bcc @loc_C0652E
    sec
    sbc #$40
    sta a:$1820
    ldx #$0054
    cmp #$48
    bcc @loc_C0655F
@loc_C06514:
    bra @loc_C0658D
@loc_C06516:
    lda f:$7ECC00,x
    cmp #$FF
    beq @loc_C06529
    inx
    iny
    cpy #$000B
    bcc @loc_C06516
    lda #$01
    bra @loc_C0658F
@loc_C06529:
    lda a:$1820
    bra @loc_C0657A
@loc_C0652E:
    stz a:$1821
    lda f:$7ECC00,x
    cmp #$FF
    beq @loc_C0654B
    and #$1F
    cmp a:$1820
    beq @loc_C06552
    inx
    iny
    cpy #$000C
    bcc @loc_C0652E
@loc_C06547:
    lda #$02
    bra @loc_C0658F
@loc_C0654B:
    lda a:$1820
    ora #$20
    bra @loc_C0657A
@loc_C06552:
    lda f:$7ECC00,x
    clc
    adc #$20
    cmp #$9F
    bcs @loc_C06547
    bra @loc_C0657A
@loc_C0655F:
    sec
    sbc #$09
    bmi @loc_C06567
    inx
    bra @loc_C0655F
@loc_C06567:
    clc
    adc #$09
    sta a:$1820
    lda f:$7ECC00,x
    cmp #$FF
    beq @loc_C06529
    and #$C0
    ora a:$1820
@loc_C0657A:
    pha
    lda a:$1821
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    ora $01,s
    sta $01,s
    pla
    sta f:$7ECC00,x
@loc_C0658D:
    lda #$00
@loc_C0658F:
    sta f:eventFlags+15
    rts

sub_C06594:
    php
    phb
    phd
    rep #$20
    .a16
    sta a:$1820
    tsc
    sta a:$19CE
    lda a:$1820
    sep #$20
    .a8
    stz a:$1847
    jsr sub_C06696
    jsr sub_C069F0
    bne loc_C065D4
    jsl sub_D0DE29
    jsr sub_C066B5
    jsr sub_C065D7
    jsl sub_D0DCBE

loc_C065BE:
    sep #$20
    .a8
    lda a:$1847
    bne @loc_C065C9
    jsl sub_C20018
@loc_C065C9:
    lda a:$19F0
    cmp #$C0
    beq loc_C065D4
    jsl Jump_Dialogue_ResetState

loc_C065D4:
    jmp loc_C0645C

sub_C065D7:
    jsr sub_C0695E
    jsr sub_C06BF8
    sep #$30
    .a8
    .i8
    lda a:$1812
    bne @loc_C065ED
    jsr sub_C06740
    jsr sub_C066F3
    jsr sub_C06775
@loc_C065ED:
    sep #$20
    lda a:$19F0
    cmp #$C0
    beq @loc_C065FD
    lda a:$1826
    beq loc_C06608
    bra sub_C065D7
@loc_C065FD:
    lda a:$19F1
    bmi loc_C06610
    jsr sub_C0692D
    stz a:$1826

loc_C06608:
    jsl sub_D0D5A0
    jsl sub_D0CD6D

loc_C06610:
    rep #$20
    .a16
    stz z:$CC
    stz z:$CD
    rts

sub_C06617:
    php
    phb
    phd
    jsr sub_C06696
    sep #$20
    .a8
    lda #$01
    sta a:$1847

loc_C06624:
    jsr sub_C06AA5

loc_C06627:
    jsr sub_C066B5
    jsr sub_C0666F

loc_C0662D:
    rep #$30
    .a16
    .i16
    lda a:$1860
    sta a:$1870
    lda a:$1862
    sta a:$1872
    jmp loc_C065BE

sub_C0663E:
    php
    phb
    phd
    jsr sub_C06696
    jsl sub_D9FC90
    beq loc_C0662D
    sep #$20
    .a8
    lda #$02
    sta a:$1847
    bra loc_C06624

sub_C06653:
    php
    phb
    phd
    jsr sub_C06696
    sep #$20
    .a8
    lda #$03
    sta a:$1847
    stz a:$1846
    jsr sub_C06AA5
    sep #$20
    lda #$03
    sta a:$1809
    bra loc_C06627

sub_C0666F:
    jsr sub_C0695E
    jsr sub_C06BF8
    sep #$30
    .a8
    .i8
    lda a:$1812
    bne @loc_C0668C
    lda a:$1847
    cmp #$02
    bne @loc_C06686
    jsr sub_C06740
@loc_C06686:
    jsr sub_C066F3
    jsr sub_C067A8
@loc_C0668C:
    rep #$30
    .a16
    .i16
    lda a:$1826
    bne sub_C0666F
    jmp loc_C06608

sub_C06696:
    jsl sub_C064A4
    sep #$20
    .a8
    sta a:$1820
    stz a:$1802
    stz a:$1803
    stz a:$1804
    jsr sub_C0692D
    stz a:$1826
    stx a:$183E
    sty a:$1840
    rts

sub_C066B5:
    jsl sub_D0CD27
    jsl sub_D0D576
    jsl sub_D0CDF9
    jsr sub_C0692D
    jsr sub_C06961
    sep #$20
    .a8
    xba
    bit #$40
    beq @loc_C066D3
    lda #$08
    tsb a:$1804
@loc_C066D3:
    rep #$30
    .a16
    .i16
    lda #$0005
    sta a:$1812
    lda #$FFFF
    sta a:$1814
    stz a:$1830
    lda a:$1870
    sta a:$1860
    lda a:$1872
    sta a:$1862
    jmp sub_C06F72

sub_C066F3:
    sep #$30
    .a8
    .i8
    lda a:$1814
    bne @loc_C0673F
    lda a:$1801
    ldx #$FF
    bit #$01
    bne @loc_C06720
    ldx #$01
    bit #$02
    bne @loc_C06720
    lda a:$1807
    bne @loc_C0673F
    lda a:$1806
    beq @loc_C0673A
    lda #$04
    tsb a:$1802
    stz a:$1806
    jsl sub_C06B4C
    rts
@loc_C06720:
    lda a:$1806
    beq @loc_C06731
    cpx a:$1806
    beq @loc_C0673A
    lda a:$1807
    bne @loc_C0673A
    bra @loc_C06736
@loc_C06731:
    lda #$1E
    sta a:$1848
@loc_C06736:
    txa
    sta a:$1806
@loc_C0673A:
    lda #$04
    trb a:$1802
@loc_C0673F:
    rts

sub_C06740:
    sep #$30
    .a8
    .i8
    lda a:$1806
    bne @loc_C06774
    lda a:$1803
    bit #$80
    bne @loc_C06774
    rep #$10
    .i16
    lda a:$1801
    ldx #$0001
    ldy #$0002
    bit #$08
    bne @loc_C06767
    ldx #$FFFF
    ldy #$0004
    bit #$04
    beq @loc_C06774
@loc_C06767:
    tya
    sta a:$1812
    txa
    sta a:$1814
    lda #$40
    trb a:$1803
@loc_C06774:
    rts

sub_C06775:
    sep #$30
    .a8
    .i8
    lda a:$1812
    bne sub_C067A8
    lda a:$1800
    bit #$40
    beq sub_C067A8
    jsl sub_C06B4C
    jsr sub_C06986
    beq sub_C067A8
    jsr sub_C06914
    jsr sub_C068FF
    sep #$20
    lda #$48
    trb a:$1803
@loc_C06799:
    jsr sub_C0695E
    jsr sub_C06BF8
    sep #$20
    lda a:$1800
    and #$40
    bne @loc_C06799

sub_C067A8:
    sep #$20
    .a8
    lda a:$1804
    bit #$08
    beq @loc_C067BD
    lda a:$1801
    bit #$40
    bne @loc_C0680D
    lda #$08
    trb a:$1804
@loc_C067BD:
    rep #$30
    .a16
    .i16
    lda a:$1800
    bit #$4000
    beq @loc_C0680D
    jsl sub_C06B4C
    sep #$20
    .a8
    lda #$40
    bit a:$1803
    beq @loc_C067E4
    trb a:$1803
    jsr sub_C07908
    rep #$20
    .a16
    stz a:$1800
    jsr sub_C06BF8
    bra @loc_C06823
@loc_C067E4:
    sep #$20
    .a8
    lda a:$1803
    bit #$88
    beq @loc_C0680F
    jsl sub_C06B4C
    sep #$20
    lda a:$1803
    bit #$08
    beq @loc_C06804
    lda #$C8
    trb a:$1803
    lda #$02
    sta a:$1809
@loc_C06804:
    jsr sub_C068FF
    jsr sub_C068F1
    jsr sub_C06896
@loc_C0680D:
    bra @loc_C06847
@loc_C0680F:
    lda a:$1805
    cmp a:$1808
    beq @loc_C0682F
    sta a:$1808
    jsr sub_C06914
    jsr sub_C06906
    jsr sub_C068F1
@loc_C06823:
    rep #$20
    .a16
    jsr sub_C0695E
    and #$4000
    bne @loc_C06823
    bra @loc_C06847
@loc_C0682F:
    rep #$20
    jsl sub_D0CF18
    lda #$0006
    sta a:$1812
    lda #$0001
    sta a:$1814
    jsr sub_C068F1
    stz a:$1826
@loc_C06847:
    sep #$20
    .a8
    lda a:$1806
    bne loc_C06894
    lda a:$1812
    bne loc_C06894
    rep #$20
    .a16
    lda a:$1800
    bit #$8000
    beq loc_C06894
    jsl sub_C06B4C
    sep #$20
    .a8
    lda a:$1809
    dec a
    bne loc_C068A7
    lda #$80
    bit a:$1803
    bne loc_C068A7
    tsb a:$1803
    bra loc_C06887

loc_C06875:
    jsl sub_D9FC90
    bne loc_C06887
    sep #$20
    .a8
    lda #$02
    sta a:$1809
    lda #$CA
    trb a:$1803

loc_C06887:
    jsr sub_C06906
    sep #$20
    .a8
    lda #$04
    tsb a:$1802
    jsr sub_C06896

loc_C06894:
    bra loc_C068E0

sub_C06896:
    jsr sub_C0695E
    jsr sub_C06BF8
    rep #$20
    .a16
    lda a:$1800
    and #$C000
    bne sub_C06896
    rts

loc_C068A7:
    jsr sub_C071A2
    sep #$30
    .a8
    .i8
    lda a:$1826
    bne @loc_C068B6
    jsl sub_D0C83F
    rts
@loc_C068B6:
    lda #$40
    bit a:$1804
    bne loc_C068E0
    lda #$10
    bit a:$1804
    bne @loc_C068D4
    lda a:$1803
    bit #$40
    bne @loc_C068D4
    bit #$02
    beq loc_C06875
    jsr sub_C06896
    bra loc_C068E0
@loc_C068D4:
    sep #$20
    lda a:$19F0
    cmp #$C0
    beq loc_C068E0
    jsr sub_C06896

loc_C068E0:
    sep #$20
    .a8
    lda #$02
    trb a:$1803
    rep #$30
    .a16
    .i16
    rts

sub_C068EA:
    jsr sub_C06906
    jsr sub_C068F1
    rtl

sub_C068F1:
    jsr sub_C06943
    jsr sub_C06BF8
    rep #$30
    .a16
    .i16
    lda a:$1812
    bne sub_C068F1
    rts

sub_C068FF:
    sep #$20
    .a8
    lda #$80
    trb a:$1803

sub_C06906:
    rep #$20
    .a16
    lda #$0001
    sta a:$1812
    sta a:$1814
    jmp sub_C06F72

sub_C06914:
    sep #$30
    .a8
    .i8
    ldx a:$1808
    lda a:$1870,x
    sta a:$1809
    rep #$30
    .a16
    .i16
    rts

sub_C06922:
    rep #$20
    .a16
    jsr sub_C0695E
    and #$4000
    bne sub_C06922
    rts

sub_C0692D:
    rep #$20
    .a16
    lda #$0001
    sta a:$1826
    lda #$8080
    sta a:$19F0
    sta a:$19F2
    rts

sub_C0693F:
    jsr sub_C06943
    rtl

sub_C06943:
    sep #$20
    .a8
@loc_C06945:
    lda a:HVBJOY
    bmi @loc_C06945
@loc_C0694A:
    lda a:HVBJOY
    bpl @loc_C0694A
    lda #$08
    tsb z:$EC
    jsl sub_D0D397
    rep #$20
    .a16
    rts

sub_C0695A:
    jsr sub_C0695E
    rtl

sub_C0695E:
    jsr sub_C06943

sub_C06961:
    rep #$30
    .a16
    .i16
    jsl sub_C08000
    lda a:$1836
    and #$00FF
    asl a
    tax
    lda f:joypadHeld,x
    sta a:$1800
    rts

sub_C06977:
    jsr sub_C06943
    jsl sub_D0C8FB
    jsr sub_C06943
    jsl sub_D0CB1F
    rts

sub_C06986:
    sep #$30
    .a8
    .i8
    stz a:$1820
    ldy a:$1877
    dey
@loc_C0698F:
    sep #$30
    iny
    cpy #$03
    bcc @loc_C06998
    ldy #$00
@loc_C06998:
    ldx #$00
    lda a:$1820
    inc a:$1820
    cmp #$03
    beq @loc_C069E9
    cpy a:$1808
    beq @loc_C0698F
    rep #$30
    .a16
    .i16
    tya
    xba
    asl a
    clc
    adc #$E000
    tax
    lda f:$7E0000,x
    and #$00FF
    cmp #$0001
    bne @loc_C0698F
    lda f:$7E0190,x
    and #$8000
    bne @loc_C0698F
    sep #$30
    .a8
    .i8
    lda #$01
    cpy #$00
    beq @loc_C069D6
    asl a
    cpy #$01
    beq @loc_C069D6
    asl a
@loc_C069D6:
    pha
    jsr sub_C06B03
    and $01,s
    tax
    pla
    txa
    ora #$00
    bne @loc_C0698F
    ldx #$01
    tya
    sta a:$1808
@loc_C069E9:
    rep #$30
    .a16
    .i16
    txa
    and #$00FF
    rts

sub_C069F0:
    rep #$30
    .a16
    .i16
    lda a:$183E
    xba
    tax
    lda a:$1840
    xba
    tay
    jsr sub_C06A5B
    sep #$30
    .a8
    .i8
    lda #$00
    cpx #$00
    beq @loc_C06A0D
    inc a
    cpx #$02
    beq @loc_C06A0D
    inc a
@loc_C06A0D:
    sta a:$1808
    phx
    ldx #$00
    lda #$01
    cpy #$00
    beq @loc_C06A21
    inx
    asl a
    cpy #$02
    beq @loc_C06A21
    inx
    asl a
@loc_C06A21:
    stx a:$1805
    plx
    pha
    jsr sub_C06ADE
    pla
    jsr sub_C06A73
    rep #$30
    .a16
    .i16
    lda a:$1808
    and #$00FF
    clc
    adc #$1870
    tax
    sep #$20
    .a8
    lda z:$00,x
    sta a:$1809

sub_C06A41:
    rep #$30
    .a16
    .i16
    lda a:$1808
    and #$00FF
    xba
    asl a
    clc
    adc #$E180
    sta a:$1844
    tax
    lda f:$7E0010,x
    and #$8000
    rts

sub_C06A5B:
    sep #$30
    .a8
    .i8
    phx
    lda a:$1802
    ldx a:$1820
    cpx #$00
    bne @loc_C06A6C
    ora #$01
    bra @loc_C06A6E
@loc_C06A6C:
    and #$FE
@loc_C06A6E:
    sta a:$1802
    plx
    rts

sub_C06A73:
    sep #$30
    .a8
    .i8
    pha
    ldx #$01
    lda z:$D9
    and #$07
    cmp $01,s
    beq @loc_C06A8C
    ldx #$02
    lda z:$DA
    and #$07
    cmp $01,s
    beq @loc_C06A8C
    ldx #$04
@loc_C06A8C:
    pla
    txa
    asl a
    asl a
    asl a
    asl a
    asl a
    pha
    lda a:$1802
    and #$1F
    ora $01,s
    sta a:$1802
    pla
    txa
    lsr a
    sta a:$1836
    rts

sub_C06AA5:
    sep #$30
    .a8
    .i8
    stz a:$1809
    jsr sub_C06A5B
    lda z:$D9
    bmi @loc_C06AB7
    lda z:$DA
    bmi @loc_C06AB7
    lda z:$DB
@loc_C06AB7:
    and #$07
    lsr a
    sta a:$1808
    sta a:$1805
    asl a
    bne @loc_C06AC4
    inc a
@loc_C06AC4:
    jsr sub_C06A73
    rep #$30
    .a16
    .i16
    lda a:$1840
    and #$00FF
    asl a
    clc
    adc f:Shop_Data
    tax
    lda f:data_D80000,x
    sta a:$183C
    rts

sub_C06ADE:
    sep #$30
    .a8
    .i8
    txa
    sta a:$1820
    tya
    cmp a:$1820
    bne @loc_C06AEB
    rts
@loc_C06AEB:
    lda a:$1877
    tax
    jsr sub_C06B0A
    bne @loc_C06AFE
    inx
    jsr sub_C06B0A
    bne @loc_C06AFE
    lda f:data_C06B47,x
@loc_C06AFE:
    lsr a
    sta a:$1808
    rts

sub_C06B03:
    lda z:$D9
    ora z:$DA
    ora z:$DB
    rts

sub_C06B0A:
    jsr sub_C06B03
    .a8
    eor #$FF
    and f:data_C06B46,x
    beq @loc_C06B43
    pha
    phx
    rep #$30
    .a16
    .i16
    and #$0006
    xba
    clc
    adc #$E000
    tax
    lda f:$7E0000,x
    tay
    lda f:$7E0190,x
    and #$8000
    sta a:$1820
    sep #$30
    .a8
    .i8
    plx
    pla
    cpy #$01
    bne @loc_C06B43
    ldy a:$1821
    cpy #$00
    bne @loc_C06B43
    ora #$00
    rts
@loc_C06B43:
    lda #$00
    rts

data_C06B46:
    .byte $01

data_C06B47:
    .byte $02, $04, $01, $02, $04

sub_C06B4C:
    rep #$30
    .a16
    .i16
    lda a:$1808
    and #$00FF
    clc
    adc #$1870
    tax
    sep #$20
    .a8
    lda #$08
    bit a:$1803
    beq @loc_C06B65
    jmp @loc_C06BD2
@loc_C06B65:
    lda a:$1809
    sta z:$00,x
    jsl sub_C06BE2
    lda a:$1809
    cmp #$03
    bcs @loc_C06BD2
    ldx #$1873
    ora #$00
    beq @loc_C06BCD
    ldx #$1876
    dec a
    bne @loc_C06BCD
    lda a:$1808
    cmp #$01
    bne @loc_C06BAA
    ldx #$1874
    lda a:$1803
    bpl @loc_C06BCD
    rep #$20
    .a16
    jsl sub_D0D0B0
    sep #$20
    .a8
    lda a:$1835
    and #$03
    asl a
    asl a
    asl a
    asl a
    pha
    lda a:$1878,x
    and #$03
    bra @loc_C06BC5
@loc_C06BAA:
    ldx #$1875
    lda a:$1803
    bpl @loc_C06BCD
    rep #$20
    .a16
    jsl sub_D0D0DA
    sep #$20
    .a8
    lda a:$1835
    and #$03
    pha
    lda a:$1878,x
    and #$30
@loc_C06BC5:
    ora $01,s
    sta a:$1878,x
    pla
    bra @loc_C06BD2
@loc_C06BCD:
    lda a:$1835
    sta z:$00,x
@loc_C06BD2:
    sep #$20
    lda a:$1808
    cmp a:$1805
    beq @loc_C06BDF
    sta a:$1877
@loc_C06BDF:
    rep #$20
    .a16
    rtl

sub_C06BE2:
    sep #$20
    .a8
    lda a:$180A
    clc
    adc a:$182E
    cmp a:$180B
    bcc @loc_C06BF4
    sec
    sbc a:$180B
@loc_C06BF4:
    sta a:$1835
    rtl

sub_C06BF8:
    sep #$30
    .a8
    .i8
    lda #$01
    sta a:$180C
    sta a:$1807
    lda a:$1812
    asl a
    tax
    rep #$30
    .a16
    .i16
    lda a:$181E
    jmp (.loword(data_C06C0F),x)

data_C06C0F:
    .addr .loword(sub_C06C6D)
    .addr .loword(sub_C06C28)
    .addr .loword(sub_C06C33)
    .addr .loword(sub_C06C3E)
    .addr .loword(sub_C06C1D)
    .addr .loword(sub_C06C3E)
    .addr .loword(sub_C06C33)

sub_C06C1D:
    .a16
    cmp #$0010
    bcc loc_C06C4C
    clc
    adc #$FFF6
    bra loc_C06C47

sub_C06C28:
    .a16
    cmp #$0024
    bcs loc_C06C4F
    clc
    adc #$000A
    bra loc_C06C47

sub_C06C33:
    .a16
    cmp #$00FE
    bcs loc_C06C4C
    clc
    adc #$000A
    bra loc_C06C47

sub_C06C3E:
    .a16
    cmp #$0024
    bcc loc_C06C4F
    clc
    adc #$FFF6

loc_C06C47:
    sta a:$181E
    bra sub_C06C6D

loc_C06C4C:
    jmp sub_C06E9F

loc_C06C4F:
    stz a:$1812
    stz a:$1814
    .a16
    lda #$0024
    sta a:$181E
    sep #$20
    .a8
    lda a:$1801
    and #$FC
    sta a:$1801
    lda #$04
    tsb a:$1802
    stz a:$1806

sub_C06C6D:
    rep #$30
    .a16
    .i16
    lda a:$181C
    sta a:$186C
    lda a:$181E
    sta a:$186E
    lda #$0012
    sta a:$1824
    lda #$0848
    sta a:$1832
    sep #$20
    .a8
    ldx #$0838
    lda a:$1812
    bne @loc_C06CB3
    lda a:$1847
    dec a
    bne @loc_C06CA0
    lda a:$181C
    clc
    adc a:$186E
    bra @loc_C06CA7
@loc_C06CA0:
    lda a:$181C
    sec
    sbc a:$186E
@loc_C06CA7:
    sec
    sbc #$08
    sta z:$01,x
    sta z:$05,x
    clc
    adc #$10
    bra @loc_C06CB9
@loc_C06CB3:
    lda #$E8
    sta z:$01,x
    sta z:$05,x
@loc_C06CB9:
    sta z:$09,x
    sta z:$0D,x
    sep #$30
    .i8
    lda a:$1812
    bne @loc_C06D16
    lda a:$1806
    beq @loc_C06D16
    lda a:$1801
    and #$03
    bne @loc_C06D16
    jsr sub_C06D37
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$18C0
    tax
    sep #$20
    .a8
    lda a:$1806
    bmi @loc_C06CF9
    rep #$20
    .a16
    lda z:$08,x
    sec
    sbc #$0012
    and #$FC00
    beq @loc_C06D16
    lda z:$08,x
    bra @loc_C06D0C
@loc_C06CF9:
    rep #$20
    lda z:$08,x
    clc
    adc #$0012
    cmp #$0400
    bcc @loc_C06D16
    lda #$0400
    sec
    sbc z:$08,x
@loc_C06D0C:
    sta a:$1824
    sep #$20
    .a8
    lda a:$1848
    bne loc_C06D55
@loc_C06D16:
    jsr sub_C06D1C
    jmp sub_C06E9F

sub_C06D1C:
    rep #$30
    .a16
    .i16
    ldx #$18C0
    lda a:$180B
    and #$00FF
@loc_C06D27:
    pha
    phx
    jsr sub_C06D74
    pla
    clc
    adc #$0010
    tax
    pla
    dec a
    bne @loc_C06D27
    rts

sub_C06D37:
    sep #$30
    .a8
    .i8
    ldx a:$180A
    dex
    lda a:$1806
    bmi @loc_C06D44
    inx
    inx
@loc_C06D44:
    txa
    cpx a:$180B
    bcc @loc_C06D54
    php
    lda #$00
    plp
    bpl @loc_C06D54
    lda a:$180B
    dec a
@loc_C06D54:
    rts

loc_C06D55:
    rep #$20
    .a16
    jsr sub_C06D1C
@loc_C06D5A:
    sep #$20
    .a8
    lda a:$1848
    beq @loc_C06D73
    dec a:$1848
    jsr sub_C0695E
    sep #$20
    lda a:$1801
    bit #$03
    bne @loc_C06D5A
    stz a:$1848
@loc_C06D73:
    rts

sub_C06D74:
    sep #$20
    .a8
    lda a:$1812
    beq @loc_C06D81
    cmp #$03
    bcs @loc_C06D93
    bra @loc_C06D88
@loc_C06D81:
    lda a:$1806
    beq @loc_C06DDF
    bmi @loc_C06D93
@loc_C06D88:
    rep #$20
    .a16
    lda z:$08,x
    tay
    sec
    sbc a:$1824
    bra @loc_C06D9C
@loc_C06D93:
    rep #$20
    lda z:$08,x
    tay
    clc
    adc a:$1824
@loc_C06D9C:
    pha
    and #$03FF
    sta z:$08,x
    beq @loc_C06DB2
    pla
    and #$FC00
    beq @loc_C06DDF
    tya
    cmp #$0000
    beq @loc_C06DDF
    bra @loc_C06DB8
@loc_C06DB2:
    pla
    sep #$20
    .a8
    stz a:$1807
@loc_C06DB8:
    sep #$20
    lda a:$1806
    clc
    adc a:$180A
    stz a:$180A
    cmp a:$180B
    bcc @loc_C06DCF
    bpl @loc_C06DD2
    lda a:$180B
    dec a
@loc_C06DCF:
    sta a:$180A
@loc_C06DD2:
    sep #$20
    lda a:$1812
    bne @loc_C06DDF
    rep #$20
    .a16
    jsl sub_D0CF10
@loc_C06DDF:
    rep #$30
    .i16
    phx
    lda a:$181A
    sta a:$186A
    lda z:$08,x
    pha
    lda a:$1847
    and #$00FF
    dec a
    bne @loc_C06DFC
    lda $01,s
    clc
    adc #$0200
    sta $01,s
@loc_C06DFC:
    pla
    sta a:$1868
    jsl sub_D9FC00
    plx
    sta z:$04,x
    sty z:$02,x
    jsr sub_C06E8D
    bcc @loc_C06E15
    lda #$00E8
    sta z:$04,x
    bra @loc_C06E18
@loc_C06E15:
    stz a:$180C
@loc_C06E18:
    ldy a:$1832
    sep #$20
    .a8
    lda z:$00,x
    bpl @loc_C06E36
    inc a:$1822
    lda a:$1822
    cmp #$05
    bcc @loc_C06E36
    cmp #$09
    bcc @loc_C06E32
    stz a:$1822
@loc_C06E32:
    lda #$E8
    sta z:$04,x
@loc_C06E36:
    lda z:$04,x
    xba
    lda z:$02,x
    rep #$20
    .a16
    sta a:$0000,y
    iny
    iny
    lda a:$1822
    beq @loc_C06E53
    lda z:$00,x
    bpl @loc_C06E53
    lda z:$06,x
    clc
    adc a:$1822
    bra @loc_C06E55
@loc_C06E53:
    lda z:$06,x
@loc_C06E55:
    sta a:$0000,y
    iny
    iny
    sty a:$1832
    lda z:$0A,x
    beq @loc_C06E8A
    tay
    sep #$20
    .a8
    lda a:$1847
    dec a
    beq @loc_C06E8A
    lda z:$04,x
    cmp #$E8
    beq @loc_C06E83
    xba
    lda z:$02,x
    rep #$20
    .a16
    clc
    adc #$0505
    sta a:$0000,y
    lda z:$02,x
    cmp #$00FB
    bcc @loc_C06E8A
@loc_C06E83:
    sep #$20
    .a8
    lda #$E8
    sta a:$0001,y
@loc_C06E8A:
    rep #$30
    .a16
    rts

sub_C06E8D:
    lda z:$02,x
    .a16
    cmp #$0100
    bcs @loc_C06E9D
    lda z:$04,x
    cmp #$00E8
    bcs @loc_C06E9D
    clc
    rts
@loc_C06E9D:
    sec
    rts

sub_C06E9F:
    lda a:$180C
    beq @loc_C06EE4
    jsl sub_C06B4C
    lda a:$1812
    rep #$10
    .i16
    .a16
    cmp #$0003
    beq @loc_C06EE4
    tay
    clc
    adc #$6EE9
    tax
    lda f:Stub_Ui_Init,x
    and #$00FF
    tax
    lda a:$181E
    cpy #$0005
    bne @loc_C06ECF
    cmp #$0024
    beq @loc_C06EDE
    bra @loc_C06EE4
@loc_C06ECF:
    cpy #$0006
    bne @loc_C06EDE
    jsl sub_D0C83F
    stz a:$1812
    jmp sub_C06943
@loc_C06EDE:
    stx a:$1812
    jsr sub_C06F77
@loc_C06EE4:
    jsl sub_D0CBF6
    rts
    .byte $00, $02, $01, $04, $03, $00, $00

sub_C06EF0:
    sep #$30
    .a8
    .i8
    lda #$08
    bit a:$1803
    beq @loc_C06F0F
    lda a:$1814
    ldx #$06
    clc
    adc a:$1809
    cmp #$04
    bcc @loc_C06F57
    tax
    cmp #$07
    bcc @loc_C06F57
    ldx #$04
    bra @loc_C06F57
@loc_C06F0F:
    lda a:$1847
    cmp #$02
    bne @loc_C06F35
@loc_C06F16:
    lda a:$1809
    ldx #$06
    clc
    adc a:$1814
    bmi @loc_C06F28
    tax
    cmp #$07
    bcc @loc_C06F28
    ldx #$00
@loc_C06F28:
    stx a:$1809
    cpx #$00
    beq @loc_C06F57
    cpx #$04
    bcc @loc_C06F16
    bra @loc_C06F57
@loc_C06F35:
    lda a:$1809
    ldx #$03
    clc
    adc a:$1814
    bmi @loc_C06F47
    tax
    cmp #$04
    bcc @loc_C06F47
    ldx #$00
@loc_C06F47:
    lda a:$1808
    bne @loc_C06F57
    cpx #$01
    bne @loc_C06F57
    lda a:$1814
    bpl @loc_C06F57
    ldx #$00
@loc_C06F57:
    txa
    sta a:$1809
    rep #$20
    .a16
    rts

sub_C06F5E:
    sep #$20
    .a8
    lda a:$1812
    cmp #$03
    bne @loc_C06F6D
    jsl sub_D0CF20
    bra @loc_C06F71
@loc_C06F6D:
    jsl sub_D0CF18
@loc_C06F71:
    rts

sub_C06F72:
    jsr sub_C06F5E
    bra loc_C06F7D

sub_C06F77:
    jsr sub_C06F5E

loc_C06F7A:
    jsr sub_C06EF0

loc_C06F7D:
    sep #$20
    .a8
    stz a:$1848
    stz a:$1806
    jsr sub_C06A41
    jsl sub_D0C83F
    jsl sub_D0CF48
    jsr sub_C07108
    beq loc_C06F7A
    jsr sub_C06977
    rep #$30
    .a16
    .i16
    ldx #$0000
    ldy #$0048
    lda a:$1812
    cmp #$0001
    beq @loc_C06FAE
    ldx #$00E8
    ldy #$FE98
@loc_C06FAE:
    stx a:$181E
    sty a:$1816
    stz a:$1822
    jsl sub_C0793D
    ldx #$082C
    lda #$0001
    jsr sub_C070E3
    clc
    adc #$010A
    sta z:$02,x
    lda #$0002
    jsr sub_C070E3
    clc
    adc #$010C
    sta z:$06,x
    lda #$0003
    jsr sub_C070E3
    clc
    adc #$010E
    sta z:$0A,x
    ldx #$0838
    lda a:$181A
    and #$00FF
    ora #$E800
    sec
    sbc #$0008
    sta z:$00,x
    sta z:$08,x
    clc
    adc #$0010
    sta z:$04,x
    sta z:$0C,x
    lda a:$1808
    and #$00FF
    inc a
    jsr sub_C070E3
    clc
    adc #$0108
    sta z:$02,x
    ora #$4000
    sta z:$06,x
    ora #$8000
    sta z:$0E,x
    and #$BFFF
    sta z:$0A,x
    ldx #$18C0
    ldy #$0000
    lda a:$180B
    and #$00FF
@loc_C07029:
    pha
    stz z:$00,x
    stz z:$02,x
    lda #$00E8
    sta z:$04,x
    jsr sub_C070A3
    tya
    asl a
    cpy #$0008
    bcc @loc_C07041
    clc
    adc #$0010
@loc_C07041:
    clc
    adc #$00E0
    pha
    lda a:$1802
    and #$0001
    beq @loc_C07051
    lda #$0800
@loc_C07051:
    clc
    adc $01,s
    ora #$3000
    cpy #$0003
    jsr sub_C0709C
    cpy #$0006
    jsr sub_C0709C
    cpy #$0009
    jsr sub_C0709C
    sta z:$06,x
    lda a:$1810
    bpl @loc_C07077
    lda z:$00,x
    ora #$8000
    sta z:$00,x
@loc_C07077:
    pla
    tya
    asl a
    clc
    adc a:$180E
    phx
    tax
    lda f:data_D80000,x
    plx
    clc
    adc a:$1816
    and #$03FF
    sta z:$08,x
    txa
    clc
    adc #$0010
    tax
    iny
    pla
    dec a
    beq loc_C070EB
    jmp @loc_C07029

sub_C0709C:
    bcc @loc_C070A2
    clc
    .a16
    adc #$0200
@loc_C070A2:
    rts

sub_C070A3:
    rep #$30
    .a16
    .i16
    stz z:$0A,x
    phx
    tya
    asl a
    tax
    lda a:$18A0,x
    sta a:$1810
    and #$0003
    plx
    ora #$0000
    beq @loc_C070DA
    dec a
    asl a
    pha
    xba
    phx
    tax
    lda f:actors,x
    plx
    and #$00FF
    dec a
    beq @loc_C070D0
    lda #$0000
    bra @loc_C070D7
@loc_C070D0:
    lda $01,s
    asl a
    clc
    adc #$082C
@loc_C070D7:
    sta z:$0A,x
    pla
@loc_C070DA:
    rts

sub_C070DB:
    jsr sub_C070E3
    rtl

sub_C070DF:
    jsr sub_C070EC
    rtl

sub_C070E3:
    jsr sub_C070EC
    xba
    asl a
    .a16
    ora #$3000

loc_C070EB:
    rts

sub_C070EC:
    sep #$20
    .a8
    pha
    lda a:$1802
    and #$01
    beq @loc_C070FA
    lda #$00
    bra @loc_C070FC
@loc_C070FA:
    lda #$04
@loc_C070FC:
    clc
    adc $01,s
    sta $01,s
    pla
    rep #$20
    .a16
    and #$0007
    rts

sub_C07108:
    rep #$30
    .a16
    .i16
    ldy #$FFEB
    lda a:$1808
    and #$000F
    xba
    asl a
    tax
    cpx #$0400
    bcc @loc_C0711E
    ldy #$FFEE
@loc_C0711E:
    jsr sub_C07134
    lda a:$1847
    and #$00FF
    beq loc_C0715D
    dec a
    beq loc_C0714C
    ldy #$FFF8
    jsr sub_C07134
    bra loc_C0715D

sub_C07134:
    lda f:actors+32,x
    sec
    .a16
    sbc #$0008
    sta a:$181A
    phy
    lda f:actors+34,x
    clc
    adc $01,s
    sta a:$181C
    ply
    rts

loc_C0714C:
    ldx a:$183E
    txa
    clc
    .a16
    adc #$E180
    sta a:$1844
    .i16
    ldy #$FFCF
    jsr sub_C07134

loc_C0715D:
    .i16
    ldx #$0000
@loc_C07160:
    lda a:$1880,x
    .a16
    cmp #$FFFF
    beq @loc_C0716C
    inx
    inx
    bra @loc_C07160
@loc_C0716C:
    txa
    lsr a
    sep #$20
    .a8
    sta a:$180B
    rep #$20
    .a16
    and #$00FF
    dec a
    asl a
    tax
    lda f:RingMenu_Angles,x
    sta a:$180E
    lda a:$1808
    and #$00FF
    asl a
    xba
    and #$0600
    sta a:$1849
    lda a:$1880
    sec
    sbc #$FFFF
    beq @loc_C071A1
    lda a:$1880
    sec
    sbc f:data_D8FF16
@loc_C071A1:
    rts

sub_C071A2:
    sep #$30
    .a8
    .i8
    lda #$02
    trb a:$1803
    lda #$F0
    trb a:$1804
    lda a:$1847
    beq @loc_C071B6
    jmp sub_C07AB5
@loc_C071B6:
    sep #$30
    lda a:$180A
    asl a
    tax
    rep #$30
    .a16
    .i16
    lda a:$18A0,x
    and #$4000
    bne @loc_C071EB
    sep #$20
    .a8
    lda a:$1809
    cmp #$03
    bcc @loc_C071EE
    jsl sub_D0CF08
    lda #$40
    bit a:$1803
    bne @loc_C071EE
    tsb a:$1803
    lda a:$180A
    sta a:$185C
    jsr sub_C0794A
    sta a:$185D
    rts
@loc_C071EB:
    jmp sub_C07594
@loc_C071EE:
    sep #$30
    .i8
    stz a:$1826
    lda a:$1809
    cmp #$04
    bcs @loc_C071FD
    sta a:$19F0
@loc_C071FD:
    asl a
    tax
    rep #$30
    .a16
    .i16
    jmp (.loword(data_C07204),x)

data_C07204:
    .addr .loword(sub_C07212)
    .addr .loword(sub_C072B3)
    .addr .loword(sub_C073DB)
    .addr .loword(sub_C0747F)
    .addr .loword(sub_C0748A)
    .addr .loword(sub_C0748A)
    .addr .loword(sub_C0748A)

sub_C07212:
    sep #$30
    .a8
    .i8
    lda a:$1808
    sta a:$19F2
    ldx a:$1873
    lda f:$7ECC48,x
    and #$1F
    sta a:$19F1
    cmp #$06
    beq loc_C0727F
    cmp #$07
    beq loc_C0727F
    sep #$30
    lda #$00
    sta a:$1842
    jsl sub_D0DA60
    beq sub_C07271
    jsl sub_D0DB58
    bne loc_C07275
    jsl sub_D0CF08
    jsr sub_C0787E
    rep #$30
    .a16
    .i16
    ldx a:$1822
    lda z:$00,x
    and #$0E00
    tax
    lda a:$19F1
    jsl sub_C0002A
    sep #$30
    .a8
    .i8
    lda a:$19F1
    cmp #$08
    beq @loc_C07270
    cmp #$09
    beq @loc_C07270
    ldx a:$1873
    lda #$FF
    jsl sub_C078C3
@loc_C07270:
    rts

sub_C07271:
    jsl sub_D0CF00

loc_C07275:
    sep #$20
    .a8
    lda #$10
    tsb a:$1804
    jmp sub_C0692D

loc_C0727F:
    sep #$30
    .a8
    .i8
    ldx a:$19F1
    lda #$80
    cpx #$07
    beq @loc_C07291
    lsr a
    cpx #$06
    beq @loc_C07291
    bra @loc_C07296
@loc_C07291:
    bit a:$011F
    beq @loc_C0729B
@loc_C07296:
    jsl sub_D0CF08
    rts
@loc_C0729B:
    lda a:$19F1
    clc
    adc #$38
    asl a
    tax
    rep #$30
    .a16
    .i16
    lda f:data_CA0B82,x
    tax
    lda #$00CA
    jsl sub_D0D5B5
    bra sub_C07271

sub_C072B3:
    jsl sub_C06B4C
    jsl sub_D0CE5D
    sep #$20
    .a8
    sta a:$19D3
    rep #$30
    .a16
    .i16
    jsl sub_C073AC
    bcs @loc_C072CF
    jsl sub_D0CF00
    jmp sub_C0692D
@loc_C072CF:
    sep #$20
    .a8
    sta a:$185B
    stx a:$182C
    jsl sub_D0DA60
    beq @loc_C072E6
    jsl sub_D0DB58
    beq @loc_C072FD
    jmp loc_C07275
@loc_C072E6:
    jsl sub_D0CF00
@loc_C072EA:
    rep #$20
    .a16
    jsr sub_C0695E
    jsr sub_C06BF8
    lda a:$1800
    and #$8000
    bne @loc_C072EA
    jmp loc_C07275
@loc_C072FD:
    jsl sub_D0CF08
    sep #$20
    .a8
    lda a:$1808
    sta a:$19F1
    jsr sub_C0787E
    jsr sub_C0731F
    rep #$30
    .a16
    lda a:$1808
    and #$0003
    xba
    asl a
    tax
    jsl sub_C0001B
    rts

sub_C0731F:
    rep #$30
    .a16
    .i16
    lda a:$1844
    clc
    adc #$FFF0
    tax
    sep #$20
    .a8
    lda a:$1839
    sta f:$7E0000,x
    lda a:$1846
    sta f:$7E0007,x
    lda #$00
    sta f:$7E0008,x
    sta f:$7E0009,x
    sta f:$7E000A,x
    sta a:$1820
    phx
    ldx a:$1822
    lda z:$01,x
    plx
    cmp #$FF
    beq @loc_C07364
    and #$0E
    lsr a
    inc a
    sta f:$7E0008,x
    lda #$01
    sta f:$7E0006,x
    rts
@loc_C07364:
    ldy #$0000
    lda a:$1842
    bpl @loc_C0736F
    iny
    iny
    iny
@loc_C0736F:
    tya
    phx
    inc a
    ldy a:$1812
    cpy #$0000
    beq @loc_C07382
    sta f:$7E0008,x
    inc a:$1820
    inx
@loc_C07382:
    inc a
    ldy a:$1814
    cpy #$0000
    beq @loc_C07393
    sta f:$7E0008,x
    inc a:$1820
    inx
@loc_C07393:
    inc a
    ldy a:$1816
    cpy #$0000
    beq @loc_C073A3
    sta f:$7E0008,x
    inc a:$1820
@loc_C073A3:
    plx
    lda a:$1820
    sta f:$7E0006,x
    rts

sub_C073AC:
    rep #$30
    .a16
    .i16
    lda a:$1844
    clc
    adc #$FEE0
    tax
    sep #$20
    .a8
    lda f:$7E0000,x
    beq @loc_C073C2
    cmp #$40
    bne @loc_C073D9
@loc_C073C2:
    ldx #$0186
    lda a:$1808
    and #$01
    bne @loc_C073CF
    ldx #$0386
@loc_C073CF:
    lda f:actors+512,x
    sec
    sbc a:$1843
    bcs @loc_C073DA
@loc_C073D9:
    clc
@loc_C073DA:
    rtl
