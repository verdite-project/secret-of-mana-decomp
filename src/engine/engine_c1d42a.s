; engine/engine_c1d42a.s
; C1:D42A-C1:E40E  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export sub_C1D42A, sub_C1D48D, sub_C1D517, sub_C1D52A, sub_C1D5C0, sub_C1D5CB, sub_C1D6DC
.export sub_C1D6EF, sub_C1D8F3, sub_C1D90D, sub_C1D942, sub_C1DB6B, sub_C1DC8F, sub_C1DF22
.export sub_C1DFCF, sub_C1DFD3, sub_C1E01E, sub_C1E022, sub_C1E0D7, sub_C1E0DB, sub_C1E326

sub_C1D42A:
    sep #$20
    .a8
    lda z:$12
    clc
    adc z:$16
    lsr a
    sta z:$12
    lda z:$13
    clc
    adc z:$17
    lsr a
    sta z:$13
    bit z:$06
    bmi @loc_C1D449
    lda z:$10
    eor #$FF
    sec
    adc z:$14
    bra @loc_C1D450
@loc_C1D449:
    lda z:$14
    eor #$FF
    sec
    adc z:$10
@loc_C1D450:
    bmi @loc_C1D45A
    clc
    adc z:$0A
    cmp z:$12
    bcc @loc_C1D466
@loc_C1D459:
    rts
@loc_C1D45A:
    clc
    adc z:$0A
    bpl @loc_C1D462
    eor #$FF
    inc a
@loc_C1D462:
    cmp z:$12
    bcs @loc_C1D459
@loc_C1D466:
    bit z:$07
    bmi @loc_C1D473
    lda z:$11
    eor #$FF
    sec
    adc z:$15
    bra @loc_C1D47A
@loc_C1D473:
    lda z:$15
    eor #$FF
    sec
    adc z:$11
@loc_C1D47A:
    bmi @loc_C1D482
    clc
    adc z:$0B
    cmp z:$13
    rts
@loc_C1D482:
    clc
    adc z:$0B
    bpl @loc_C1D48A
    eor #$FF
    inc a
@loc_C1D48A:
    cmp z:$13
    rts

sub_C1D48D:
    pha
    rep #$20
    .a16
    .i16
    ldy #$0001
    lda [$00],y
    sta z:$0C
    iny
    lda [$00],y
    sta z:$0D
    lda z:$00
    clc
    adc #$0004
    sta z:$00
    sep #$20
    .a8
    pla
    cmp #$F8
    bne @loc_C1D4DE
    lda z:$0E
    sta a:$E008,x
    lda a:$E010,x
    and #$80
    sta z:$0F
    lda z:$0D
    bpl @loc_C1D4C0
    eor #$7F
    inc a
    ora #$80
@loc_C1D4C0:
    eor z:$0F
    cmp #$80
    bne @loc_C1D4C8
    lda #$00
@loc_C1D4C8:
    sta a:$E006,x
    lda z:$0C
    bpl @loc_C1D4D4
    eor #$FF
    inc a
    ora #$80
@loc_C1D4D4:
    cmp #$80
    bne @loc_C1D4DA
    lda #$00
@loc_C1D4DA:
    sta a:$E007,x
    rtl
@loc_C1D4DE:
    cmp #$F9
    bne @loc_C1D502
    lda #$02
    sta a:$1E00
    lda z:$0C
    sta a:$1E01
    lda z:$0D
    sta a:$1E02
    jsr sub_C1D503
    sta a:$1E03
    rep #$20
    .a16
    dec z:$00
    sep #$20
    .a8
    jsl sub_C30004
    rtl
@loc_C1D502:
    rtl

sub_C1D503:
    beq sub_C1D517
    lda a:$E020,x
    .a8
    and #$F0
    sta a:$0118
    phy
    ldy a:$E10C,x
    lda a:$E020,x
    ply
    bra loc_C1D51F

sub_C1D517:
    lda a:$E020,x
    .a8
    and #$F0
    sta a:$0118

loc_C1D51F:
    lsr a
    lsr a
    lsr a
    lsr a
    ora a:$0118
    sta a:$0119
    rts

sub_C1D52A:
    pha
    rep #$20
    .a16
    .i16
    ldy #$0001
    lda [$00],y
    sta z:$0C
    lda z:$00
    inc a
    inc a
    inc a
    sta z:$00
    sep #$20
    .a8
    pla
    cmp #$F0
    bne @loc_C1D588
    lda z:$0D
    and #$0F
    cmp #$08
    bcc @loc_C1D54D
    eor #$F7
    inc a
@loc_C1D54D:
    sta a:$E008,x
    lda a:$E010,x
    and #$80
    sta z:$0F
    lda z:$0C
    and #$0F
    cmp #$08
    bcc @loc_C1D564
    eor #$87
    inc a
    and #$87
@loc_C1D564:
    eor z:$0F
    cmp #$80
    bne @loc_C1D56C
    lda #$00
@loc_C1D56C:
    sta a:$E006,x
    lda z:$0C
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @loc_C1D57E
    eor #$87
    inc a
    and #$87
@loc_C1D57E:
    cmp #$80
    bne @loc_C1D584
    lda #$00
@loc_C1D584:
    sta a:$E007,x
    rtl
@loc_C1D588:
    cmp #$F1
    bne @loc_C1D59B
    inc a:$E05D,x
    rep #$20
    .a16
    lda z:$00
    sta a:$E05E,x
    lda z:$0C
    sta z:$00
    rtl
@loc_C1D59B:
    lda z:$22
    .a8
    and #$F8
    sta f:TS
    lda z:$0D
    and #$80
    ora #$23
    sta f:CGADSUB
    lda z:$0C
    sta f:COLDATA
    lda z:$0D
    and #$7F
    inc a
    sta a:$105A
    lda #$10
    tsb z:$E2
    rtl

sub_C1D5C0:
    pha
    rep #$20
    .a16
    lda z:$00
    inc a
    sta z:$00
    sep #$20
    .a8
    pla

sub_C1D5CB:
    .a8
    cmp #$8F
    bcc @loc_C1D5D2
    brl @loc_C1D682
@loc_C1D5D2:
    cmp #$88
    bcs @loc_C1D645
    cmp #$84
    bcs @loc_C1D621
    cmp #$82
    bcs @loc_C1D617
    cmp #$80
    bne @loc_C1D5EF
    bit z:$5C
    bpl @loc_C1D613
    .i16
    cpx #$0600
    bcc @loc_C1D613
    sta a:$E100,x
    rtl
@loc_C1D5EF:
    phx
    rep #$20
    .a16
    lda a:$E1E3,x
    and #$00FF
    asl a
    asl a
    sta z:$0C
    asl a
    asl a
    sec
    sbc z:$0C
    tax
    sep #$20
    .a8
    lda f:data_D01004,x
    plx
    sta a:$E069,x
    stz a:$E104,x
    jsr sub_C1859B
    rtl
@loc_C1D613:
    jsr sub_C1D8F3
    rtl
@loc_C1D617:
    stz a:$E104,x
    lda a:$E069,x
    jsr sub_C1859B
    rtl
@loc_C1D621:
    cmp #$86
    bcs @loc_C1D636
    sec
    sbc #$83
    eor #$03
    ora a:$E00E,x
    sta a:$E00E,x
    lda #$10
    sta a:$E039,x
    rtl
@loc_C1D636:
    bne @loc_C1D641
    lda #$40
@loc_C1D63A:
    ora a:$E00E,x
    sta a:$E00E,x
    rtl
@loc_C1D641:
    lda #$20
    bra @loc_C1D63A
@loc_C1D645:
    bne @loc_C1D650
    lda a:$E00E,x
    and #$0F
    sta a:$E00E,x
    rtl
@loc_C1D650:
    cmp #$8D
    bcs @loc_C1D672
    cmp #$8A
    bcs @loc_C1D65F
    stz a:$E000,x
    stz a:$E043,x
    rtl
@loc_C1D65F:
    bne @loc_C1D664
    stz z:$49
    rtl
@loc_C1D664:
    cmp #$8B
    bne @loc_C1D66D
    lda #$E0
    sta z:$49
    rtl
@loc_C1D66D:
    lda #$60
    sta z:$49
    rtl
@loc_C1D672:
    bne @loc_C1D681
    stz a:$E047,x
    lda a:$E069,x
    sta z:$0C
    lda #$C0
    brl sub_C1D6EF
@loc_C1D681:
    rtl
@loc_C1D682:
    cmp #$AB
    bcs @loc_C1D6D2
    sec
    sbc #$8F
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    tay
    sep #$20
    .a8
    lda a:$E010,x
    and #$80
    sta z:$0F
    lda a:$C700,y
    cmp #$80
    beq @loc_C1D6BD
    eor z:$0F
    cmp #$80
    bne @loc_C1D6A9
    lda #$00
@loc_C1D6A9:
    sta a:$E006,x
    xba
    lda a:$E013,x
    beq @loc_C1D6BD
    asl a
    xba
    beq @loc_C1D6BA
    bcc @loc_C1D6BA
    eor #$80
@loc_C1D6BA:
    sta a:$E007,x
@loc_C1D6BD:
    lda a:$C701,y
    cmp #$80
    beq @loc_C1D6C7
    sta a:$E007,x
@loc_C1D6C7:
    lda a:$C702,y
    cmp #$80
    beq @loc_C1D6D1
    sta a:$E008,x
@loc_C1D6D1:
    rtl
@loc_C1D6D2:
    sec
    sbc #$AB
    sta a:$E036,x
    sta a:$E037,x
    rtl

sub_C1D6DC:
    pha
    .i16
    ldy #$0001
    lda [$00],y
    sta z:$0C
    rep #$20
    .a16
    lda z:$00
    inc a
    inc a
    sta z:$00
    sep #$20
    .a8
    pla

sub_C1D6EF:
    .a8
    cmp #$C0
    bcc @loc_C1D704
    cmp #$D0
    bcs @loc_C1D6FA
    brl @loc_C1D7DF
@loc_C1D6FA:
    cmp #$E0
    bcs @loc_C1D701
    brl @loc_C1D83C
@loc_C1D701:
    brl @loc_C1D8F2
@loc_C1D704:
    cmp #$B8
    bcc @loc_C1D70B
    brl @loc_C1D7A2
@loc_C1D70B:
    cmp #$B4
    bcs @loc_C1D74B
    cmp #$B2
    bcs @loc_C1D742
    cmp #$B0
    bne @loc_C1D72F
    bit z:$5C
    bpl @loc_C1D73B
    .i16
    cpx #$0600
    bcc @loc_C1D73B
    sta a:$E100,x
    sta a:$E102,x
    lda z:$0C
    sta a:$E101,x
    sta a:$E103,x
    rtl
@loc_C1D72F:
    lda z:$0C
    sta a:$E069,x
    stz a:$E104,x
    jsr sub_C1859B
    rtl
@loc_C1D73B:
    stz a:$E100,x
    jsr sub_C1D90D
    rtl
@loc_C1D742:
    stz a:$E104,x
    lda z:$0C
    jsr sub_C1859B
    rtl
@loc_C1D74B:
    beq @loc_C1D760
    cmp #$B6
    bcs @loc_C1D78D
    lda z:$0C
    sta a:$1057
    lda z:$E6
    sta a:$1058
    lda #$04
    tsb z:$E2
    rtl
@loc_C1D760:
    bit z:$5C
    bpl @loc_C1D772
    cpx #$0600
    bcc @loc_C1D772
    lda z:$0C
    sta a:$E101,x
    lda #$B4
    bra @loc_C1D789
@loc_C1D772:
    lda z:$0C
    pha
    and #$0F
    sta a:$E103,x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:$E101,x
    cmp a:$E103,x
    bcs @loc_C1D789
    lda #$A0
@loc_C1D789:
    sta a:$E100,x
    rtl
@loc_C1D78D:
    bne @loc_C1D793
    lda #$00
    beq @loc_C1D795
@loc_C1D793:
    lda #$0F
@loc_C1D795:
    sta z:$E7
    lda z:$0C
    sta z:$E4
    sta z:$E5
    lda #$01
    tsb z:$E2
    rtl
@loc_C1D7A2:
    cmp #$B8
    bne @loc_C1D7A7
    rtl
@loc_C1D7A7:
    cmp #$BC
    bcs @loc_C1D7D7
    cmp #$BA
    bcs @loc_C1D7B9
    lda z:$0C
    asl a
    asl a
    asl a
    asl a
    sta a:$E047,x
    rtl
@loc_C1D7B9:
    bne @loc_C1D7D6
    lda z:$0C
    pha
    and #$0F
    dec a
    sta a:$E107,x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:$E105,x
    cmp a:$E107,x
    bcs @loc_C1D7D3
    lda #$A0
@loc_C1D7D3:
    sta a:$E104,x
@loc_C1D7D6:
    rtl
@loc_C1D7D7:
    bne @loc_C1D7DE
    lda z:$0C
    sta z:$49
    rtl
@loc_C1D7DE:
    rtl
@loc_C1D7DF:
    cmp #$C8
    bcs @loc_C1D809
    pha
    and #$03
    inc a
    clc
    adc z:$0C
    sta a:$E106,x
    lda z:$0C
    sta a:$E105,x
    inc a
    sta a:$E107,x
    pla
    and #$04
    lsr a
    lsr a
    ora #$80
    sta a:$E104,x
    stz a:$E047,x
    lda z:$0C
    jsr sub_C1859B
    rtl
@loc_C1D809:
    bit z:$5C
    bpl @loc_C1D81B
    cpx #$0600
    bcc @loc_C1D81B
    sta a:$E100,x
    lda z:$0C
    sta a:$E101,x
    rtl
@loc_C1D81B:
    pha
    and #$03
    inc a
    clc
    adc z:$0C
    sta a:$E102,x
    lda z:$0C
    sta a:$E101,x
    inc a
    sta a:$E103,x
    pla
    and #$04
    lsr a
    lsr a
    ora #$80
    sta a:$E100,x
    jsr sub_C1D90D
    rtl
@loc_C1D83C:
    cmp #$D0
    bne @loc_C1D878
    lda a:$E010,x
    and #$80
    sta z:$0F
    lda z:$0C
    and #$0F
    cmp #$08
    bcc @loc_C1D854
    eor #$87
    inc a
    and #$87
@loc_C1D854:
    eor z:$0F
    cmp #$80
    bne @loc_C1D85C
    lda #$00
@loc_C1D85C:
    sta a:$E006,x
    lda z:$0C
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @loc_C1D86E
    eor #$87
    inc a
    and #$87
@loc_C1D86E:
    cmp #$80
    bne @loc_C1D874
    lda #$00
@loc_C1D874:
    sta a:$E007,x
    rtl
@loc_C1D878:
    cmp #$D4
    bcs @loc_C1D8B8
    cmp #$D3
    beq @loc_C1D8B2
    xba
    xba
    bit z:$0C
    bpl @loc_C1D897
    xba
    lda z:$0C
    eor #$FF
    inc a
    ora #$80
    cmp #$80
    bne @loc_C1D894
    lda #$00
@loc_C1D894:
    sta z:$0C
    xba
@loc_C1D897:
    cmp #$D1
    bne @loc_C1D8A1
    lda z:$0C
    sta a:$E007,x
    rtl
@loc_C1D8A1:
    lda a:$E010,x
    and #$80
    eor z:$0C
    cmp #$80
    bne @loc_C1D8AE
    lda #$00
@loc_C1D8AE:
    sta a:$E006,x
    rtl
@loc_C1D8B2:
    lda z:$0C
    sta a:$E008,x
    rtl
@loc_C1D8B8:
    bne @loc_C1D8F1
    ldy a:$E05E,x
    lda a:$E060,y
    beq @loc_C1D8C6
    cmp #$40
    bne @loc_C1D8F1
@loc_C1D8C6:
    rep #$20
    .a16
    lda a:$E002,x
    sta a:$E002,y
    lda a:$E004,x
    sta a:$E004,y
    lda #$0000
    sta a:$E006,y
    sep #$20
    .a8
    lda z:$0C
    sta a:$E011,y
    lda #$40
    sta a:$E01C,y
    lda #$80
    sta a:$E064,y
    lda #$FF
    sta a:$E030,y
    rtl
@loc_C1D8F1:
    rtl
@loc_C1D8F2:
    rtl

sub_C1D8F3:
    rep #$20
    .a16
    lda #$000F
    sta z:$0A
    stz a:$E100,x
    ldy a:$E0F8,x
@loc_C1D900:
    lda a:$DF00,y
    sta a:$0700,y
    iny
    iny
    dec z:$0A
    bne @loc_C1D900
    rts

sub_C1D90D:
    lda z:$0C
    sta f:WRMPYA
    .a8
    lda #$1E
    sta f:WRMPYB
    lda #$0F
    sta z:$0A
    stz z:$0B
    ldy a:$E0F8,x
    lda #$C8
    sta z:$0F
    rep #$20
    .a16
    lda #$1000
    clc
    adc f:RDMPYL
    sta z:$0D
@loc_C1D932:
    lda [$0D]
    sta a:$0700,y
    inc z:$0D
    inc z:$0D
    iny
    iny
    dec z:$0A
    bne @loc_C1D932
    rts

sub_C1D942:
    sep #$20
    .a8
    phx
    stz a:$E064,x
    jsl sub_C10028
    plx
    sep #$20
    lda a:$E140,x
    bne @loc_C1D955
    rtl
@loc_C1D955:
    bmi @loc_C1D962
    bit #$40
    beq @loc_C1D974
    cmp #$45
    bcs @loc_C1D97E
    brl @loc_C1DA22
@loc_C1D962:
    bit #$40
    bne @loc_C1D96D
    cmp #$81
    bne @loc_C1D97E
    brl @loc_C1DA84
@loc_C1D96D:
    cmp #$C2
    bcs @loc_C1D97E
    brl @loc_C1DABE
@loc_C1D974:
    cmp #$07
    bcc @loc_C1D97F
    bne @loc_C1D97E
    jml sub_C2B01E
@loc_C1D97E:
    rtl
@loc_C1D97F:
    cmp #$01
    beq @loc_C1D9A7
    cmp #$02
    beq @loc_C1D99B
    cmp #$04
    beq @loc_C1D992
    cmp #$05
    beq @loc_C1D9C4
    brl @loc_C1D9E3
@loc_C1D992:
    lda #$00
    sta a:$E000,x
    sta a:$E043,x
    rtl
@loc_C1D99B:
    lda #$80
    sta a:$E064,x
    stz a:$E085,x
    jml sub_C0B287
@loc_C1D9A7:
    lda a:$E067,x
    beq @loc_C1D9C3
    stz a:$E006,x
    stz a:$E007,x
    stz a:$E008,x
    stz a:$E013,x
    stz a:$E011,x
    stz a:$E067,x
    lda #$FF
    sta a:$E030,x
@loc_C1D9C3:
    rtl
@loc_C1D9C4:
    jsl sub_C2A360
    bcc @loc_C1D9C3
    phx
    jsl sub_C2A39F
    jsl sub_C0E1A2
    jsr sub_C1E022
    sep #$20
    lda #$01
    sta a:$E032,x
    jsl sub_C0E034
    plx
    rtl
@loc_C1D9E3:
    .i16
    cpx #$0600
    bcs @loc_C1D9C3
    bit z:$ED
    bpl @loc_C1D9C3
    lda a:$E01A,x
    ora a:$E01B,x
    bne @loc_C1D9C3
    lda #$80
    sta a:$E064,x
    sta a:$E085,x
    jml sub_C0B295
@loc_C1DA00:
    lda a:$E141,x
    sta a:$E011,x
    lda #$40
    sta a:$E01C,x
    lda #$80
    sta a:$E064,x
    lda #$FF
    sta a:$E030,x
    stz a:$E006,x
    stz a:$E007,x
    stz a:$E008,x
    jsr sub_C188C7
    rtl
@loc_C1DA22:
    cmp #$40
    beq @loc_C1DA34
    cmp #$41
    beq @loc_C1DA53
    cmp #$42
    beq @loc_C1DA53
    cmp #$43
    beq @loc_C1DA54
    bra @loc_C1DA00
@loc_C1DA34:
    lda a:$E141,x
    sta a:$E011,x
    lda #$40
    sta a:$E01C,x
    lda #$80
    sta a:$E064,x
    lda #$FF
    sta a:$E030,x
    stz a:$E006,x
    stz a:$E007,x
    stz a:$E008,x
    rtl
@loc_C1DA53:
    rtl
@loc_C1DA54:
    jsl sub_C2A360
    bcc @loc_C1DA53
    phx
    jsl sub_C2A39F
    sep #$20
    lda a:$E141,x
    sta a:$E03D,x
    sta a:$E180,x
    lda #$01
    sta a:$E032,x
    sta a:$E000,x
    lda #$00
    sta a:$E043,x
    jsl sub_C0E1A2
    jsr sub_C1DFD3
    jsl sub_C0DF51
    plx
    rtl
@loc_C1DA84:
    lda #$00
    sta a:$E043,x
    lda a:$E142,x
    sta a:$E03D,x
    sta a:$E180,x
    lda #$01
    sta a:$E032,x
    jsr sub_C1DFD3
    jsl sub_C0DF51
    sep #$20
    lda #$FF
    sta a:$E030,x
    stz a:$E104,x
    stz a:$E100,x
    stz a:$E083,x
    stz a:$E084,x
    stz a:$E01C,x
    stz a:$E00A,x
    stz a:$E064,x
    stz a:$E062,x
    rtl
@loc_C1DABE:
    cmp #$C0
    bne @loc_C1DADD
    lda a:$E141,x
    sta a:$1E00
    lda a:$E142,x
    sta a:$1E01
    lda a:$E143,x
    sta a:$1E02
    phx
    jsl sub_C30004
    rep #$10
    plx
    rts
@loc_C1DADD:
    lda #$80
    sta a:$E067,x
    stz a:$E013,x
    lda a:$E010,x
    sta z:$0C
    lda a:$E011,x
    sta z:$0D
    lda a:$E142,x
    sta a:$E011,x
    lda a:$E143,x
    bne @loc_C1DB01
    lda #$80
    sta a:$E064,x
    lda #$00
@loc_C1DB01:
    sta a:$E062,x
    jsr sub_C1DB27
    sta a:$E010,x
    lda a:$E030,x
    cmp #$FF
    rep #$20
    .a16
    beq @loc_C1DB1D
    lda a:$E010,x
    cmp z:$0C
    beq @loc_C1DB26
    lda #$00FF
@loc_C1DB1D:
    sta a:$E030,x
    stz a:$E006,x
    stz a:$E008,x
@loc_C1DB26:
    rtl

sub_C1DB27:
    lda a:$E141,x
    .a8
    bit #$01
    beq @loc_C1DB42
    bit #$04
    beq @loc_C1DB36
    lda #$01
    bra @loc_C1DB3C
@loc_C1DB36:
    bit #$08
    beq @loc_C1DB3F
    lda #$80
@loc_C1DB3C:
    sta a:$E013,x
@loc_C1DB3F:
    lda #$02
    rts
@loc_C1DB42:
    bit #$02
    beq @loc_C1DB5A
    bit #$04
    beq @loc_C1DB4E
    lda #$80
    bra @loc_C1DB54
@loc_C1DB4E:
    bit #$08
    beq @loc_C1DB57
    lda #$01
@loc_C1DB54:
    sta a:$E013,x
@loc_C1DB57:
    lda #$82
    rts
@loc_C1DB5A:
    bit #$04
    beq @loc_C1DB61
    lda #$01
    rts
@loc_C1DB61:
    bit #$08
    beq @loc_C1DB68
    lda #$00
    rts
@loc_C1DB68:
    lda #$00
    rts

sub_C1DB6B:
    sep #$20
    .a8
    lda a:$19F0
    bpl @loc_C1DB7D
    cmp #$C0
    bne @loc_C1DB7C
    stz a:$1D04
    jmp sub_C1FF3A
@loc_C1DB7C:
    rts
@loc_C1DB7D:
    bne @loc_C1DB81
    bra sub_C1DBC6
@loc_C1DB81:
    cmp #$01
    bne @loc_C1DB88
    brl sub_C1DC38
@loc_C1DB88:
    cmp #$02
    beq @loc_C1DB8D
    rts
@loc_C1DB8D:
    lda a:$19F2
    lsr a
    bcc @loc_C1DB98
    lda #$00
    jsr sub_C1DBAE
@loc_C1DB98:
    sep #$20
    lda a:$19F2
    and #$02
    beq @loc_C1DBA4
    jsr sub_C1DBAE
@loc_C1DBA4:
    sep #$20
    lda a:$19F2
    and #$04
    bne sub_C1DBAE
    rts

sub_C1DBAE:
    xba
    .a8
    lda #$00
    rep #$30
    .a16
    .i16
    tax
    sep #$20
    .a8
    lda a:$E060,x
    bne @loc_C1DBC5
    stz a:$E069,x
    stz a:$E104,x
    jsl sub_C0E9F4
@loc_C1DBC5:
    rts

sub_C1DBC6:
    lda a:$19F1
    .a8
    cmp #$07
    bne @loc_C1DC31
    lda a:$19F2
    and #$03
    asl a
    xba
    lda #$00
    tax
    stx z:$14
    jsr sub_C1CA6C
    lda #$7F
    sta a:$E04F,x
    stz a:$E104,x
    lda #$05
    sta a:$E02F,x
    stz a:$E00C,x
    stz a:$E084,x
    stz a:$E006
    stz a:$E007
    stz a:$E206
    stz a:$E207
    stz a:$E406
    stz a:$E407
    lda z:$F4
    and #$1F
    ora #$20
    sta z:$F4
    jsr sub_C185D8
    rep #$30
    .a16
    .i16
    lda #$0040
    sta z:$08
    lda #$0000
    sta z:$00
    ldy #$2850
    lda #$00D4
    jsl sub_C1C599
    rep #$20
    lda z:$DC
    and #$00FF
    ora #$0C00
    jsl sub_C1E76D
    rts
@loc_C1DC31:
    phx
    jsr sub_C1DC48
    plx
    rts

sub_C1DC37:
    rts

sub_C1DC38:
    lda a:$19F1
    bpl @loc_C1DC3E
    rts
@loc_C1DC3E:
    .a8
    and #$03
    asl a
    xba
    lda #$00
    tax
    jmp sub_C188C7

sub_C1DC48:
    lda a:$19F3
    .a8
    and #$03
    asl a
    xba
    lda #$00
    tay
    sep #$20
    lda a:$E060,y
    beq @loc_C1DC5A
    rts
@loc_C1DC5A:
    lda #$00
    sta a:$E110,y
    sta a:$E108,y
    lda a:$19F1
    sta a:$E121,y
    lda a:$19F2
    and #$03
    asl a
    xba
    lda #$00
    rep #$20
    .a16
    sta a:$E10C,y
    lda a:$19F1
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    tax
    phx
    phy
    jsr sub_C186C6
    ply
    plx
    jsl sub_C2B49C
    jmp sub_C185D8

sub_C1DC8F:
    jsl sub_C2AEF4
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$CB00
    ldx #$03FE
@loc_C1DCA2:
    sta a:$0C00,x
    dex
    dex
    bpl @loc_C1DCA2
    ldx #$01FE
@loc_C1DCAC:
    stz a:$D000,x
    dex
    dex
    bpl @loc_C1DCAC
    rep #$20
    lda #$0C00
    sta a:$E06E
    lda #$0C20
    sta a:$E26E
    lda #$0C40
    sta a:$E46E
    lda #$0C60
    sta a:$E06C
    lda #$0CB0
    sta a:$E26C
    lda #$0D00
    sta a:$E46C
    lda #$23C0
    eor z:$98
    sta a:$E08A
    lda #$25C8
    eor z:$98
    sta a:$E28A
    lda #$27E0
    eor z:$98
    sta a:$E48A
    lda #$0144
    eor z:$98
    sta a:$E086
    lda #$0168
    eor z:$98
    sta a:$E286
    lda #$018C
    eor z:$98
    sta a:$E486
    jsr sub_C1DF96
    ldx #$0000
    jsr sub_C1E06F
    ldx #$0200
    jsr sub_C1E06F
    ldx #$0400
    jsr sub_C1E06F
    sep #$20
    .a8
    lda #$08
    sta a:$E01E
    lda #$04
    sta a:$E21E
    lda #$00
    sta a:$E41E
    lda #$01
    jsr sub_C1DF0A
    sta a:$E02C
    lda #$02
    jsr sub_C1DF0A
    sta a:$E22C
    lda #$04
    jsr sub_C1DF0A
    sta a:$E42C
    jsr sub_C1DF26
    jsr sub_C1DD66
    jsr sub_C1DE00
    rep #$20
    .a16
    lda a:$010E
    bne @loc_C1DD64
    sep #$20
    .a8
    lda #$80
    sta a:$E00E
    sta a:$E20E
    sta a:$E40E
@loc_C1DD64:
    plb
    rtl

sub_C1DD66:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:$D4
    lda z:$E8
    and #$03
    bne @loc_C1DDAC
    lda z:$E1
    bne @loc_C1DD77
    rts
@loc_C1DD77:
    pha
    lda #$20
    sta z:$FF
    pla
    cmp #$05
    bcs @loc_C1DDA9
    lda z:$E0
    bmi @loc_C1DD91
    lda a:$E010,x
    bmi @loc_C1DDA6
    beq @loc_C1DD95
    lsr a
    bcs @loc_C1DD9C
    bcc @loc_C1DDA3
@loc_C1DD91:
    and #$60
    bne @loc_C1DD98
@loc_C1DD95:
    brl sub_C1DE87
@loc_C1DD98:
    cmp #$20
    bne @loc_C1DD9F
@loc_C1DD9C:
    brl sub_C1DE69
@loc_C1DD9F:
    cmp #$40
    bne @loc_C1DDA6
@loc_C1DDA3:
    brl sub_C1DEAF
@loc_C1DDA6:
    brl sub_C1DECD
@loc_C1DDA9:
    brl sub_C1DE27
@loc_C1DDAC:
    and #$02
    bne @loc_C1DDB4
    lda #$28
    bra @loc_C1DDB6
@loc_C1DDB4:
    lda #$A8
@loc_C1DDB6:
    sta a:$E00F
    sta a:$E20F
    sta a:$E40F
    lda z:$D5
    beq @loc_C1DDED
    cmp #$02
    beq @loc_C1DDDA
    lda #$82
    sta a:$E206
    sta a:$E006
    lda #$08
    sta a:$E00A
    lda #$12
    sta a:$E20A
    rts
@loc_C1DDDA:
    lda #$82
    sta a:$E406
    sta a:$E006
    lda #$08
    sta a:$E00A
    lda #$12
    sta a:$E40A
    rts
@loc_C1DDED:
    lda #$82
    sta a:$E206
    sta a:$E406
    lda #$08
    sta a:$E40A
    lda #$12
    sta a:$E20A
    rts

sub_C1DE00:
    rep #$10
    .i16
    ldx #$0000
    jsr sub_C1DE11
    ldx #$0200
    jsr sub_C1DE11
    ldx #$0400

sub_C1DE11:
    sep #$20
    .a8
    lda a:$E000,x
    beq @loc_C1DE26
    bmi @loc_C1DE26
    lda a:$E02C,x
    bne @loc_C1DE26
    lda a:$E180,x
    jsl sub_C10020
@loc_C1DE26:
    rts

sub_C1DE27:
    rep #$10
    .i16
    ldy #$8200
    .a8
    cmp #$0B
    beq @loc_C1DE4F
    ldy #$0200
    cmp #$0C
    beq @loc_C1DE4F
    ldy #$0282
    cmp #$0D
    beq @loc_C1DE4F
    ldy #$8202
    cmp #$0E
    beq @loc_C1DE4F
    ldy #$0202
    cmp #$0F
    beq @loc_C1DE4F
    ldy #$8282
@loc_C1DE4F:
    rep #$20
    .a16
    tya
    sta a:$E006
    sta a:$E206
    sta a:$E406
    sep #$20
    .a8
    lda #$0C
    sta a:$E00A
    sta a:$E20A
    sta a:$E40A
    rts

sub_C1DE69:
    rep #$10
    .i16
    ldx z:$D4
    lda a:$E00B,x
    asl a
    rep #$20
    .a16
    lda z:$AA
    bcc @loc_C1DE79
    lda z:$AE
@loc_C1DE79:
    sta a:$E004
    sta a:$E204
    sta a:$E404
    lda #$0200
    bra loc_C1DEF3

sub_C1DE87:
    rep #$10
    .i16
    ldx z:$D4
    lda a:$E00B,x
    asl a
    rep #$20
    .a16
    lda z:$AA
    bcc @loc_C1DE97
    lda z:$AE
@loc_C1DE97:
    clc
    adc #$00E0
    cmp z:$C2
    bcc @loc_C1DEA1
    sbc z:$C2
@loc_C1DEA1:
    sta a:$E004
    sta a:$E204
    sta a:$E404
    lda #$8200
    bra loc_C1DEF3

sub_C1DEAF:
    rep #$10
    .i16
    ldx z:$D4
    lda a:$E00B,x
    asl a
    rep #$20
    .a16
    lda z:$A8
    bcc @loc_C1DEBF
    lda z:$AC
@loc_C1DEBF:
    sta a:$E002
    sta a:$E202
    sta a:$E402
    lda #$0002
    bra loc_C1DEF3

sub_C1DECD:
    rep #$10
    .i16
    ldx z:$D4
    lda a:$E00B,x
    asl a
    rep #$20
    .a16
    lda z:$A8
    bcc @loc_C1DEDD
    lda z:$AC
@loc_C1DEDD:
    clc
    adc #$0100
    cmp z:$C0
    bcc @loc_C1DEE7
    sbc z:$C0
@loc_C1DEE7:
    sta a:$E002
    sta a:$E202
    sta a:$E402
    lda #$0082

loc_C1DEF3:
    sta a:$E006
    sta a:$E206
    sta a:$E406
    sep #$20
    .a8
    lda #$24
    sta a:$E00A
    sta a:$E20A
    sta a:$E40A
    rts

sub_C1DF0A:
    bit z:$D9
    bne @loc_C1DF19
    bit z:$DA
    bne @loc_C1DF1C
    bit z:$DB
    bne @loc_C1DF1F
    .a8
    lda #$00
    rts
@loc_C1DF19:
    lda #$01
    rts
@loc_C1DF1C:
    lda #$02
    rts
@loc_C1DF1F:
    lda #$04
    rts

sub_C1DF22:
    jsr sub_C1DF37
    rtl

sub_C1DF26:
    rep #$10
    .i16
    ldx #$0000
    jsr sub_C1DF37
    ldx #$0200
    jsr sub_C1DF37
    ldx #$0400

sub_C1DF37:
    rep #$30
    .a16
    .i16
    lda a:$E002,x
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$00
    lda a:$E004,x
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:$00
    tay
    sep #$20
    .a8
    lda #$7F
    sta z:$06
    sta z:$09
    lda a:$E00B,x
    asl a
    rep #$20
    .a16
    bcc @loc_C1DF6A
    lda #$4000
    sta z:$04
    lda #$BC00
    sta z:$07
    bra @loc_C1DF74
@loc_C1DF6A:
    lda #$0000
    sta z:$04
    lda #$B800
    sta z:$07
@loc_C1DF74:
    lda [$04],y
    sta z:$00
    and #$00FF
    asl a
    asl a
    tay
    lda [$07],y
    sep #$20
    .a8
    and #$03
    ora a:$E00B,x
    sta a:$E00B,x
    xba
    and #$07
    sta a:$E08E,x
    lda z:$00
    sta a:$E04C,x
    rts

sub_C1DF96:
    rep #$30
    .a16
    .i16
    lda #$0022
    ldy z:$98
    beq @loc_C1DFA2
    eor #$0080
@loc_C1DFA2:
    sta a:$E0F8
    clc
    adc #$0020
    sta a:$E2F8
    clc
    adc #$0020
    sta a:$E4F8
    lda #$0002
    ldy z:$98
    beq @loc_C1DFBD
    eor #$0080
@loc_C1DFBD:
    sta a:$E0FA
    clc
    adc #$000A
    sta a:$E2FA
    clc
    adc #$000A
    sta a:$E4FA
    rts

sub_C1DFCF:
    jsr sub_C1DFD3
    rtl

sub_C1DFD3:
    rep #$20
    .a16
    phy
    lda #$0008
    sta z:$00
    lda a:$E180,x
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    phx
    txy
    tax
@loc_C1DFE8:
    lda f:Ai_TypeTable,x
    sta a:$E070,y
    inx
    inx
    iny
    iny
    dec z:$00
    bne @loc_C1DFE8
    plx
    lda a:$E077,x
    sta a:$E065,x
    lda a:$E070,x
    and #$03FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:$E080,x
    sep #$20
    .a8
    lda a:$E071,x
    lsr a
    lsr a
    and #$07
    clc
    adc #$D5
    sta a:$E082,x
    ply
    rts

sub_C1E01E:
    jsr sub_C1E022
    rtl

sub_C1E022:
    sep #$20
    .a8
    phy
    .i16
    cpx #$0600
    bcs @loc_C1E03A
    lda a:$E191,x
    bit #$20
    beq @loc_C1E03A
    phx
    pla
    pla
    lsr a
    clc
    adc #$E7
    bra @loc_C1E040
@loc_C1E03A:
    lda a:$E180,x
    stz a:$E100,x
@loc_C1E040:
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    ldy a:$E0F8,x
    rep #$20
    .a16
    lda #$000F
    sta z:$00
    phx
    lda f:RDMPYL
    tax
@loc_C1E05A:
    lda f:data_C81000,x
    sta a:$0700,y
    sta a:$DF00,y
    iny
    iny
    inx
    inx
    dec z:$00
    bne @loc_C1E05A
    plx
    ply
    rts

sub_C1E06F:
    jsr sub_C1E022
    jsr sub_C1DFD3
    jsl sub_C2A2E8
    sep #$20
    .a8
    stz a:$E02F,x
    stz a:$E19B,x
    lda z:$E0
    bpl @loc_C1E094
    asl a
    asl a
    rol a
    rol a
    and #$03
    cmp #$03
    bne @loc_C1E091
    lda #$82
@loc_C1E091:
    sta a:$E010,x
@loc_C1E094:
    sep #$20
    lda #$01
    sta a:$E083,x
    lda #$D2
    sta a:$E033,x
    lda z:$BF
    bit z:$E8
    bpl @loc_C1E0A9
    lda a:$CD0A
@loc_C1E0A9:
    and #$80
    sta a:$E00B,x
    asl a
    rep #$20
    .a16
    lda z:$A8
    ldy z:$AA
    bcc @loc_C1E0BB
    lda z:$AC
    ldy z:$AE
@loc_C1E0BB:
    clc
    adc #$0080
    cmp z:$C0
    bcc @loc_C1E0C5
    sbc z:$C0
@loc_C1E0C5:
    sta a:$E002,x
    tya
    clc
    adc #$0072
    cmp z:$C2
    bcc @loc_C1E0D3
    sbc z:$C2
@loc_C1E0D3:
    sta a:$E004,x
    rts

sub_C1E0D7:
    jsr sub_C1E104
    rtl

sub_C1E0DB:
    jsr sub_C1E2FE
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    jsr sub_C1E0F9
    jsr sub_C1E2E5
    jsr sub_C1E113
    jsr sub_C1E0F9
    jsr sub_C1E339
    jsr sub_C1E6B6
    plb
    rts

sub_C1E0F9:
    sep #$20
    .a8
    lda #$02
    sta z:$EC
@loc_C1E0FF:
    bit z:$EC
    bne @loc_C1E0FF
    rts

sub_C1E104:
    jsr sub_C1E2FE
    jsr sub_C1E2E5
    jsr sub_C1E113
    jsr sub_C1E339
    jmp sub_C1E6B6

sub_C1E113:
    sep #$20
    .a8
    lda f:$7ECF00
    bne @loc_C1E11C
    rts
@loc_C1E11C:
    rep #$10
    .i16
    lda f:$7EE000
    bmi @loc_C1E126
    bne @loc_C1E137
@loc_C1E126:
    lda f:$7EE200
    bmi @loc_C1E12E
    bne @loc_C1E154
@loc_C1E12E:
    lda f:$7EE400
    bmi @loc_C1E136
    bne @loc_C1E17A
@loc_C1E136:
    rts
@loc_C1E137:
    lda f:$7EE200
    bmi @loc_C1E13F
    bne @loc_C1E149
@loc_C1E13F:
    lda f:$7EE400
    bmi @loc_C1E15E
    bne @loc_C1E1AF
    beq @loc_C1E15E
@loc_C1E149:
    lda f:$7EE400
    bmi @loc_C1E18C
    beq @loc_C1E18C
    brl @loc_C1E1F5
@loc_C1E154:
    lda f:$7EE400
    bmi @loc_C1E16C
    bne @loc_C1E1D2
    beq @loc_C1E16C
@loc_C1E15E:
    lda #$4D
    sta a:$0A55
    lda f:$7EE02C
    ldy #$0024
    bra @loc_C1E186
@loc_C1E16C:
    lda #$4D
    sta a:$0A65
    lda f:$7EE22C
    ldy #$0028
    bra @loc_C1E186
@loc_C1E17A:
    lda #$4D
    sta a:$0A75
    lda f:$7EE42C
    ldy #$002C
@loc_C1E186:
    ldx #$5B2B
    brl sub_C1E228
@loc_C1E18C:
    lda #$48
    sta a:$0A55
    lda #$52
    sta a:$0A65
    lda f:$7EE02C
    ldx #$5B26
    ldy #$0024
    jsr sub_C1E228
    lda f:$7EE22C
    ldx #$5B30
    ldy #$0028
    bra sub_C1E228
@loc_C1E1AF:
    lda #$48
    sta a:$0A55
    lda #$52
    sta a:$0A75
    lda f:$7EE02C
    ldx #$5B26
    ldy #$0024
    jsr sub_C1E228
    lda f:$7EE42C
    ldx #$5B30
    ldy #$002C
    bra sub_C1E228
@loc_C1E1D2:
    lda #$48
    sta a:$0A65
    lda #$52
    sta a:$0A75
    lda f:$7EE22C
    ldx #$5B26
    ldy #$0028
    jsr sub_C1E228
    lda f:$7EE42C
    ldx #$5B30
    ldy #$002C
    bra sub_C1E228
@loc_C1E1F5:
    lda #$43
    sta a:$0A55
    lda #$4D
    sta a:$0A65
    lda #$57
    sta a:$0A75
    lda f:$7EE02C
    ldx #$5B21
    ldy #$0024
    jsr sub_C1E228
    lda f:$7EE22C
    ldx #$5B2B
    ldy #$0028
    jsr sub_C1E228
    lda f:$7EE42C
    ldx #$5B35
    ldy #$002C

sub_C1E228:
    pha
    stx z:$00
    stx a:VMADDL
    .a8
    lda #$80
    sta a:VMAIN
    rep #$20
    .a16
    .i16
    ldx #$0000
@loc_C1E238:
    lda f:data_D27E30,x
    sta a:VMDATAL
    inx
    inx
    cpx #$0014
    bcc @loc_C1E238
    lda z:$00
    clc
    adc #$0020
    sta a:VMADDL
@loc_C1E24F:
    lda f:data_D27E30,x
    sta a:VMDATAL
    inx
    inx
    cpx #$0028
    bcc @loc_C1E24F
    lda z:$00
    clc
    adc #$0040
    sta a:VMADDL
@loc_C1E266:
    lda f:data_D27E30,x
    sta a:VMDATAL
    inx
    inx
    cpx #$003C
    bcc @loc_C1E266
    sep #$20
    .a8
    ldx z:$00
    inx
    stx a:VMADDL
    pla
    beq @loc_C1E291
    lsr a
    bcs @loc_C1E289
    lsr a
    bcs @loc_C1E28D
    lda #$23
    bra @loc_C1E293
@loc_C1E289:
    lda #$21
    bra @loc_C1E293
@loc_C1E28D:
    lda #$22
    bra @loc_C1E293
@loc_C1E291:
    lda #$16
@loc_C1E293:
    sta a:VMDATAL
    rep #$20
    .a16
    lda z:$00
    clc
    adc #$0024
    sta a:VMADDL
    tya
    sep #$20
    .a8
    bit z:$B8
    bmi @loc_C1E2AA
    bvc @loc_C1E2AC
@loc_C1E2AA:
    lda #$24
@loc_C1E2AC:
    sta a:VMDATAH
    sta a:VMDATAH
    sta a:VMDATAH
    sta a:VMDATAH
    sta a:VMDATAH
    rts

sub_C1E2BC:
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$7E
    pha
    plb
    ldx #$0000
@loc_C1E2C8:
    lda a:$E000,x
    beq @loc_C1E2D7
    bmi @loc_C1E2D7
    lda a:$E02C,x
    bne @loc_C1E2D7
    jsr sub_C1E2E5
@loc_C1E2D7:
    rep #$20
    .a16
    txa
    clc
    adc #$0200
    cmp #$0600
    bcc @loc_C1E2C8
    plb
    rts

sub_C1E2E5:
    sep #$20
    .a8
    lda #$80
    sta a:VMAIN
    rep #$30
    .a16
    .i16
    lda #$5B20
    sta a:VMADDL
    ldy #$0060
@loc_C1E2F7:
    stz a:VMDATAL
    dey
    bne @loc_C1E2F7
    rts

sub_C1E2FE:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx #$2E
    lda #$0000
@loc_C1E307:
    sta a:$0A50,x
    dex
    bpl @loc_C1E307
    sep #$20
    .a8
    lda #$17
    sta a:$0A56
    sta a:$0A66
    sta a:$0A76
    lda #$28
    sta a:$0A57
    sta a:$0A67
    sta a:$0A77
    rts

sub_C1E326:
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    jsr sub_C1E0F9
    jsr sub_C1E339
    plb
    rts

sub_C1E335:
    jsr sub_C1E339
    rtl

sub_C1E339:
    sep #$20
    .a8
    lda f:$7ECF00
    bne @loc_C1E342
    rts
@loc_C1E342:
    rep #$10
    .i16
    stz a:VMAIN
    lda a:$0A55
    beq @loc_C1E352
    ldx #$0000
    jsr sub_C1E369
@loc_C1E352:
    lda a:$0A65
    beq @loc_C1E35D
    ldx #$0200
    jsr sub_C1E369
@loc_C1E35D:
    lda a:$0A75
    beq @loc_C1E368
    ldx #$0400
    jsr sub_C1E369
@loc_C1E368:
    rts

sub_C1E369:
    rep #$20
    .a16
    stz z:$08
    and #$00FF
    ora #$5B00
    sec
    sbc #$0020
    sta a:VMADDL
    lda f:$7EE182,x
    jsr sub_C1E390
    .a8
    lda #$12
    sta a:VMDATAL
    dec z:$08
    stz z:$09
    rep #$20
    .a16
    lda f:$7EE184,x

sub_C1E390:
    tay
    sep #$20
    .a8
    jsr sub_C1E3FA
    sta z:$01
    stz z:$00
    ldy a:RDDIVL
    jsr sub_C1E3FA
    sta z:$02
    lda a:RDDIVL
    bne @loc_C1E3B6
    bit z:$08
    bpl @loc_C1E3AF
    inc z:$09
    bra @loc_C1E3BE
@loc_C1E3AF:
    lda #$13
    sta a:VMDATAL
    bra @loc_C1E3BE
@loc_C1E3B6:
    clc
    adc #$08
    sta a:VMDATAL
    dec z:$00
@loc_C1E3BE:
    lda z:$02
    bne @loc_C1E3D5
    bit z:$00
    bmi @loc_C1E3D5
    bit z:$08
    bpl @loc_C1E3CE
    inc z:$09
    bra @loc_C1E3DD
@loc_C1E3CE:
    lda #$13
    sta a:VMDATAL
    bra @loc_C1E3DD
@loc_C1E3D5:
    clc
    adc #$08
    sta a:VMDATAL
    dec z:$00
@loc_C1E3DD:
    lda z:$01
    clc
    adc #$08
    sta a:VMDATAL
    bit z:$08
    bpl @loc_C1E3F9
    lda #$13
    dec z:$09
    bmi @loc_C1E3F9
    sta a:VMDATAL
    dec z:$09
    bmi @loc_C1E3F9
    sta a:VMDATAL
@loc_C1E3F9:
    rts

sub_C1E3FA:
    sty a:WRDIVL
    .a8
    lda #$0A
    sta a:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDMPYL
    rts
