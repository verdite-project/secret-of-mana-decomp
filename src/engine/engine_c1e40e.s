; engine/engine_c1e40e.s
; C1:E40E-C1:F413  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export sub_C1E40E, sub_C1E61D, sub_C1E6A8, sub_C1E6B6, sub_C1E753, sub_C1E76D, sub_C1E8C7
.export sub_C1F29C, sub_C1F403

sub_C1E40E:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    jsr sub_C1E4CC
    sta f:WRMPYA
    lda #$90
    sta f:WRMPYB
    lda a:$E19B,x
    asl a
    asl a
    asl a
    asl a
    sta z:$00
    stz z:$01
    lda a:$E000,y
    beq @loc_C1E45C
    bmi @loc_C1E45C
    lda a:$E190,y
    bit #$01
    beq @loc_C1E43F
    lda #$01
    bra @loc_C1E44D
@loc_C1E43F:
    bit #$02
    beq @loc_C1E447
    lda #$02
    bra @loc_C1E44D
@loc_C1E447:
    bit #$10
    beq @loc_C1E453
    lda #$03
@loc_C1E44D:
    asl a
    asl a
    ora z:$00
    sta z:$00
@loc_C1E453:
    lda a:$E1B1,y
    and #$02
    ora z:$00
    sta z:$00
@loc_C1E45C:
    lda z:$F4
    and #$01
    ora z:$00
    sta z:$00
    rep #$20
    .a16
    tya
    sta a:$E05E,x
    lda f:RDMPYL
    clc
    adc z:$00
    txy
    tax
    sep #$20
    .a8
    .i16
    cpy #$0600
    bcc @loc_C1E4A7
    lda a:$E180,y
    sta f:WRMPYA
    lda #$20
    sta f:WRMPYB
    lda a:$E1E4,y
    asl a
    lda f:data_D10240,x
    rep #$20
    .a16
    and #$00FF
    bcc @loc_C1E49A
    clc
    adc #$0010
@loc_C1E49A:
    adc f:RDMPYL
    tax
    sep #$20
    .a8
    lda f:data_D105C0,x
    bra @loc_C1E4C9
@loc_C1E4A7:
    lda a:$E068,y
    sta f:WRMPYA
    lda #$28
    sta f:WRMPYB
    lda f:data_D10000,x
    rep #$20
    .a16
    and #$00FF
    clc
    adc f:RDMPYL
    tax
    sep #$20
    .a8
    lda f:data_D10480,x
@loc_C1E4C9:
    tyx
    plb
    rtl

sub_C1E4CC:
    bcc @loc_C1E51B
    lda a:$E1AC,x
    rep #$20
    .a16
    xba
    and #$0F00
    asl a
    tay
    .i16
    cpx #$0600
    bcs @loc_C1E4F7
    cpx #$0000
    bne @loc_C1E4E8
    lda a:$E050,y
    bra @loc_C1E50E
@loc_C1E4E8:
    cpx #$0200
    bne @loc_C1E4F2
    lda a:$E053,y
    bra @loc_C1E50E
@loc_C1E4F2:
    lda a:$E056,y
    bra @loc_C1E50E
@loc_C1E4F7:
    cpy #$0000
    bne @loc_C1E501
    lda a:$E050,x
    bra @loc_C1E50E
@loc_C1E501:
    cpy #$0200
    bne @loc_C1E50B
    lda a:$E053,x
    bra @loc_C1E50E
@loc_C1E50B:
    lda a:$E056,x
@loc_C1E50E:
    sep #$20
    .a8
    sta z:$00
    xba
    cmp z:$00
    bcs @loc_C1E518
    xba
@loc_C1E518:
    brl @loc_C1E612
@loc_C1E51B:
    cpx #$0600
    bcc @loc_C1E523
    brl @loc_C1E5A5
@loc_C1E523:
    ldy #$0050
    cpx #$0000
    beq @loc_C1E536
    ldy #$0053
    cpx #$0200
    beq @loc_C1E536
    ldy #$0056
@loc_C1E536:
    lda #$FD
    sta z:$00
    lda a:$E600
    beq @loc_C1E54E
    bmi @loc_C1E54E
    lda a:$E600,y
    cmp a:$E601,y
    bcs @loc_C1E54C
    lda a:$E601,y
@loc_C1E54C:
    sta z:$00
@loc_C1E54E:
    lda #$FE
    sta z:$01
    bit z:$5C
    bmi @loc_C1E56A
    lda a:$E800
    beq @loc_C1E56A
    bmi @loc_C1E56A
    lda a:$E800,y
    cmp a:$E801,y
    bcs @loc_C1E568
    lda a:$E801,y
@loc_C1E568:
    sta z:$01
@loc_C1E56A:
    lda #$FF
    sta z:$02
    bit z:$5C
    bmi @loc_C1E586
    lda a:$EA00
    beq @loc_C1E586
    bmi @loc_C1E586
    lda a:$EA00,y
    cmp a:$EA01,y
    bcs @loc_C1E584
    lda a:$EA01,y
@loc_C1E584:
    sta z:$02
@loc_C1E586:
    lda z:$00
    cmp z:$01
    bcc @loc_C1E597
    lda z:$01
    cmp z:$02
    bcs @loc_C1E59B
    ldy #$0800
    bra @loc_C1E612
@loc_C1E597:
    cmp z:$02
    bcc @loc_C1E5A0
@loc_C1E59B:
    ldy #$0A00
    bra @loc_C1E612
@loc_C1E5A0:
    ldy #$0600
    bra @loc_C1E612
@loc_C1E5A5:
    lda #$FD
    sta z:$00
    lda a:$E000
    beq @loc_C1E5BD
    bmi @loc_C1E5BD
    lda a:$E050,x
    cmp a:$E051,x
    bcs @loc_C1E5BB
    lda a:$E051,x
@loc_C1E5BB:
    sta z:$00
@loc_C1E5BD:
    lda #$FE
    sta z:$01
    bit z:$5C
    bmi @loc_C1E5D9
    lda a:$E200
    beq @loc_C1E5D9
    bmi @loc_C1E5D9
    lda a:$E253,x
    cmp a:$E254,x
    bcs @loc_C1E5D7
    lda a:$E254,x
@loc_C1E5D7:
    sta z:$01
@loc_C1E5D9:
    lda #$FF
    sta z:$02
    bit z:$5C
    bmi @loc_C1E5F5
    lda a:$E400
    beq @loc_C1E5F5
    bmi @loc_C1E5F5
    lda a:$E456,x
    cmp a:$E457,x
    bcs @loc_C1E5F3
    lda a:$E457,x
@loc_C1E5F3:
    sta z:$02
@loc_C1E5F5:
    lda z:$00
    cmp z:$01
    bcc @loc_C1E606
    lda z:$01
    cmp z:$02
    bcs @loc_C1E60A
    ldy #$0200
    bra @loc_C1E612
@loc_C1E606:
    cmp z:$02
    bcc @loc_C1E60F
@loc_C1E60A:
    ldy #$0400
    bra @loc_C1E612
@loc_C1E60F:
    ldy #$0000
@loc_C1E612:
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$04
    bcc @loc_C1E61C
    lda #$03
@loc_C1E61C:
    rts

sub_C1E61D:
    jsr sub_C1E621
    rtl

sub_C1E621:
    sep #$20
    .a8
    lda f:$7ECF00
    bne @loc_C1E62A
    rts
@loc_C1E62A:
    rep #$10
    .i16
    lda z:$52
    beq @loc_C1E631
@loc_C1E630:
    rts
@loc_C1E631:
    lda z:$E8
    cmp #$03
    beq @loc_C1E630
    lda a:$0A55
    beq @loc_C1E647
    xba
    ldy #$01E8
    lda f:$7EE093
    jsr sub_C1E668
@loc_C1E647:
    lda a:$0A65
    beq @loc_C1E657
    xba
    ldy #$01EA
    lda f:$7EE293
    jsr sub_C1E668
@loc_C1E657:
    lda a:$0A75
    beq @loc_C1E667
    xba
    ldy #$01EC
    lda f:$7EE493
    jsr sub_C1E668
@loc_C1E667:
    rts

sub_C1E668:
    xba
    .a8
    and #$1F
    dec a
    dec a
    asl a
    asl a
    asl a
    sta z:$02
    lda #$C7
    sta z:$03
    rep #$20
    .a16
    and #$0E00
    ora #$3000
    sta z:$00
    tya
    ldy z:$7C
    ora z:$00
    sta a:$0802,y
    lda z:$02
    sta a:$0800,y
    tya
    clc
    adc #$0004
    tay
    sty z:$7C
    sep #$20
    .a8
    lda z:$59
    asl a
    asl a
    bcc @loc_C1E6A1
    inc z:$5A
    lda #$01
@loc_C1E6A1:
    sta z:$59
    rts

sub_C1E6A4:
    jsr sub_C1E6B6
    rtl

sub_C1E6A8:
    jsr sub_C1E6AC
    rtl

sub_C1E6AC:
    sep #$20
    .a8
    lda #$02
    sta z:$EC
@loc_C1E6B2:
    bit z:$EC
    bne @loc_C1E6B2

sub_C1E6B6:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$80
    sta a:VMAIN
    ldy #$7E80
    sty z:$00
    lda f:$7EE180
    jsr sub_C1E6DA
    lda f:$7EE380
    jsr sub_C1E6DA
    lda f:$7EE580
    jsr sub_C1E6DA
    rts

sub_C1E6DA:
    .a8
    cmp #$EC
    bcs @loc_C1E6E2
    and #$03
    bra @loc_C1E6E5
@loc_C1E6E2:
    sec
    sbc #$E9
@loc_C1E6E5:
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    tax
    lda z:$00
    sta a:VMADDL
    lda f:data_D2C600,x
    jsr sub_C1E723
    lda f:data_D2C602,x
    jsr sub_C1E723
    lda z:$00
    clc
    adc #$0100
    sta a:VMADDL
    lda f:data_D2C604,x
    jsr sub_C1E723
    lda f:data_D2C606,x
    jsr sub_C1E723
    lda z:$00
    clc
    adc #$0020
    sta z:$00
    sep #$20
    .a8
    rts

sub_C1E723:
    pha
    .a16
    and #$07FF
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:A1TL7
    lda #$1801
    sta a:DMAP7
    lda #$0020
    sta a:DASL7
    pla
    sep #$20
    .a8
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    clc
    adc #$D5
    sta a:A1B7
    lda #$80
    sta a:MDMAEN
    rep #$20
    .a16
    rts

sub_C1E753:
    php
    phd
    phb
    rep #$20
    .a16
    pha
    lda #$0000
    tcd
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    pla
    jsr sub_C1E77B
    plb
    pld
    plp
    rtl

sub_C1E76D:
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    jsr sub_C1E77B
    plb
    rtl

sub_C1E77B:
    rep #$30
    .a16
    .i16
    phx
    cmp #$0800
    bcs @loc_C1E7C9
    sta z:$00
    lda z:$D0
    and #$00FF
    beq @loc_C1E794
    cmp #$00FF
    beq @loc_C1E794
    brl @loc_C1E881
@loc_C1E794:
    lda z:$00
    cmp #$0400
    php
    and #$03FF
    asl a
    tax
    plp
    bcs @loc_C1E7AE
    lda f:EventScripts_Low,x
    sta z:$D1
    sep #$20
    .a8
    lda #$C9
    bra @loc_C1E7B8
@loc_C1E7AE:
    lda f:EventScripts_High,x
    sta z:$D1
    sep #$20
    lda #$CA
@loc_C1E7B8:
    sta z:$D3
    lda z:$D0
    cmp #$01
    lda #$01
    sta z:$D0
    bcc @loc_C1E7C6
    plx
    rts
@loc_C1E7C6:
    brl @loc_C1E88D
@loc_C1E7C9:
    .a16
    cmp #$0C00
    bcs @loc_C1E803
    pha
    jsl sub_C1CBCF
    rep #$20
    pla
    and #$03FF
    sta a:$010E
    asl a
    asl a
    tax
    lda f:data_C83000,x
    and #$01FF
    sta z:$DC
    lda f:data_C83001,x
    and #$00FF
    lsr a
    sta z:$DE
    lda f:data_C83002,x
    sta z:$DF
    sep #$20
    .a8
    lda #$40
    sta z:$FF
    stz z:$E8
    brl @loc_C1E881
@loc_C1E803:
    .a16
    cmp #$0D00
    bcs @loc_C1E83A
    bit z:$FE
    bmi @loc_C1E837
    and #$00FF
    asl a
    tax
    lda f:data_C67A80,x
    sta z:$00
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:$FA
    lda z:$01
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:$FC
    stz z:$F6
    sep #$20
    .a8
    lda #$04
    sta z:$E8
    jsl sub_C1CBCB
@loc_C1E837:
    brl @loc_C1E881
@loc_C1E83A:
    .a16
    cmp #$0D80
    bcs @loc_C1E871
    bit z:$FE
    bmi @loc_C1E86E
    and #$007F
    asl a
    asl a
    tax
    lda f:data_C67C80,x
    sta z:$00
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:$FA
    lda z:$01
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:$FC
    lda f:data_C67C82,x
    sta a:$0110
    jsl sub_C0BC01
@loc_C1E86E:
    brl @loc_C1E881
@loc_C1E871:
    cmp #$0E00
    bcs @loc_C1E879
    brl @loc_C1E881
@loc_C1E879:
    cmp #$0F00
    bcs @loc_C1E881
    brl @loc_C1E881
@loc_C1E881:
    rep #$10
    sep #$20
    .a8
    stz z:$CC
    stz z:$CD
    stz z:$CE
    plx
    rts
@loc_C1E88D:
    rep #$10
    sep #$20
    stz z:$CC
    stz z:$CD
    stz z:$CE
    ldx z:$D4
    ldy #$0000
    lda a:$E02C,x
    and #$07
    beq @loc_C1E8B3
    lsr a
    beq @loc_C1E8AB
    iny
    lsr a
    beq @loc_C1E8AB
    iny
@loc_C1E8AB:
    lda a:$00D9,y
    ora #$80
    sta a:$00D9,y
@loc_C1E8B3:
    lda z:$FF
    bne @loc_C1E8C2
    rep #$20
    .a16
    lda #$0000
    sta a:$E006,x
    sta a:$E008,x
@loc_C1E8C2:
    jsr sub_C1F390
    plx
    rts

sub_C1E8C7:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    jsr sub_C1E8D3
    plb
    rtl

sub_C1E8D3:
    sep #$30
    .a8
    .i8
    lda z:$E2
    and #$01
    ora z:$FF
    ora z:$52
    beq @loc_C1E8E0
@loc_C1E8DF:
    rts
@loc_C1E8E0:
    lda z:$E8
    and #$04
    bne @loc_C1E8DF
    lda z:$D0
    bpl @loc_C1E8EF
    asl a
    tax
    jmp (.loword(data_C1E902),x)
@loc_C1E8EF:
    rep #$20
    .a16
    lda [$D1]
    sta z:$04
    sep #$20
    .a8
    cmp #$50
    bcc @loc_C1E8FD
    lda #$50
@loc_C1E8FD:
    asl a
    tax
    jmp (.loword(data_C1E922),x)

data_C1E902:
    .addr .loword(sub_C1F2E9)
    .addr .loword(sub_C1F2F5)
    .addr .loword(sub_C1F310)
    .addr .loword(sub_C1F31C)
    .addr .loword(sub_C1F341)
    .addr .loword(sub_C1F348)
    .addr .loword(sub_C1F37B)
    .addr .loword(sub_C1F389)
    .addr .loword(sub_C1F389)
    .addr .loword(sub_C1F389)
    .addr .loword(sub_C1F389)
    .addr .loword(sub_C1F389)
    .addr .loword(sub_C1F389)
    .addr .loword(sub_C1F389)
    .addr .loword(sub_C1F389)
    .addr .loword(sub_C1F389)

data_C1E922:
    .addr .loword(sub_C1E9C4)
    .addr .loword(sub_C1E9E7)
    .addr .loword(sub_C1E9EC)
    .addr .loword(sub_C1E9FB)
    .addr .loword(sub_C1EA26)
    .addr .loword(sub_C1EA26)
    .addr .loword(sub_C1EA43)
    .addr .loword(sub_C1EA4E)
    .addr .loword(sub_C1EA59)
    .addr .loword(sub_C1EA62)
    .addr .loword(sub_C1EA99)
    .addr .loword(sub_C1EAA3)
    .addr .loword(sub_C1EAAD)
    .addr .loword(sub_C1EAB4)
    .addr .loword(sub_C1EAC1)
    .addr .loword(sub_C1EAD6)
    .addr .loword(sub_C1EAF0)
    .addr .loword(sub_C1EAF0)
    .addr .loword(sub_C1EAF0)
    .addr .loword(sub_C1EAF0)
    .addr .loword(sub_C1EAF0)
    .addr .loword(sub_C1EAF0)
    .addr .loword(sub_C1EAF0)
    .addr .loword(sub_C1EAF0)
    .addr .loword(sub_C1EB07)
    .addr .loword(sub_C1EB07)
    .addr .loword(sub_C1EB07)
    .addr .loword(sub_C1EB07)
    .addr .loword(sub_C1EB19)
    .addr .loword(sub_C1EB2F)
    .addr .loword(sub_C1EB50)
    .addr .loword(sub_C1EB63)
    .addr .loword(sub_C1EBF2)
    .addr .loword(sub_C1EBF2)
    .addr .loword(sub_C1EBF2)
    .addr .loword(sub_C1EBF2)
    .addr .loword(sub_C1EBF2)
    .addr .loword(sub_C1EBF2)
    .addr .loword(sub_C1EBF2)
    .addr .loword(sub_C1EBF2)
    .addr .loword(sub_C1EC1A)
    .addr .loword(sub_C1EC46)
    .addr .loword(sub_C1EC7F)
    .addr .loword(sub_C1ECA0)
    .addr .loword(sub_C1ED01)
    .addr .loword(sub_C1ED35)
    .addr .loword(sub_C1EDD2)
    .addr .loword(sub_C1EDEF)
    .addr .loword(sub_C1EE8C)
    .addr .loword(sub_C1EEA9)
    .addr .loword(sub_C1EEEA)
    .addr .loword(sub_C1EFB8)
    .addr .loword(sub_C1EFD1)
    .addr .loword(sub_C1EFDF)
    .addr .loword(sub_C1EFE7)
    .addr .loword(sub_C1EFE7)
    .addr .loword(sub_C1EFFA)
    .addr .loword(sub_C1F010)
    .addr .loword(sub_C1F04B)
    .addr .loword(sub_C1F06F)
    .addr .loword(sub_C1F0C6)
    .addr .loword(sub_C1F0E9)
    .addr .loword(sub_C1F0EA)
    .addr .loword(sub_C1F0EB)
    .addr .loword(sub_C1F0EC)
    .addr .loword(sub_C1F10E)
    .addr .loword(sub_C1F140)
    .addr .loword(sub_C1F16F)
    .addr .loword(sub_C1F1CB)
    .addr .loword(sub_C1F1CC)
    .addr .loword(sub_C1F1CD)
    .addr .loword(sub_C1F1CE)
    .addr .loword(sub_C1F1CF)
    .addr .loword(sub_C1F1F1)
    .addr .loword(sub_C1F1F1)
    .addr .loword(sub_C1F1F1)
    .addr .loword(sub_C1F1F1)
    .addr .loword(sub_C1F1F1)
    .addr .loword(sub_C1F1F1)
    .addr .loword(sub_C1F279)
    .addr .loword(sub_C1F27A)

sub_C1E9C4:
    stz z:$F1
    stz z:$D0
    stz z:$4E
    stz z:$3A
    stz z:$3B
    stz z:$CC
    stz z:$CD
    stz z:$CE
    lda z:$D9
    .a8
    and #$7F
    sta z:$D9
    lda z:$DA
    and #$7F
    sta z:$DA
    lda z:$DB
    and #$7F
    sta z:$DB
    rts

sub_C1E9E7:
    rep #$20
    .a16
    inc z:$D1
    rts

sub_C1E9EC:
    lda z:$D6
    sta z:$D1
    lda z:$D7
    sta z:$D2
    lda z:$D8
    sta z:$D3
    brl sub_C1E8D3

sub_C1E9FB:
    .a8
    lda #$80
    sta z:$4E
    sta z:$D0
    rep #$10
    .i16
    ldx #$0000
    cpx z:$D4
    beq @loc_C1EA0D
    jsr sub_C1CA6C
@loc_C1EA0D:
    ldx #$0200
    cpx z:$D4
    beq @loc_C1EA17
    jsr sub_C1CA6C
@loc_C1EA17:
    ldx #$0400
    cpx z:$D4
    beq @loc_C1EA21
    jsr sub_C1CA6C
@loc_C1EA21:
    rep #$20
    .a16
    inc z:$D1
    rts

sub_C1EA26:
    lda a:$E00E
    .a8
    eor #$80
    sta a:$E00E
    lda a:$E20E
    eor #$80
    sta a:$E20E
    lda a:$E40E
    eor #$80
    sta a:$E40E
    rep #$20
    .a16
    inc z:$D1
    rts

sub_C1EA43:
    .a8
    lda #$80
    tsb z:$F1
    jsl sub_C2B053
    bcc loc_C1EA54
    rts

sub_C1EA4E:
    lda z:$F1
    .a8
    and #$7F
    sta z:$F1

loc_C1EA54:
    rep #$20
    .a16
    inc z:$D1
    rts

sub_C1EA59:
    .a8
    lda #$85
    sta z:$D0
    rep #$20
    .a16
    inc z:$D1
    rts

sub_C1EA62:
    rep #$10
    .i16
    ldx #$1600
    bit z:$ED
    bpl @loc_C1EA6E
    ldx #$0A00
@loc_C1EA6E:
    stx z:$10
    jsr sub_C1EA84
    rep #$20
    .a16
    lda z:$10
    sec
    sbc #$0200
    tax
    cmp #$0600
    bcs @loc_C1EA6E
    inc z:$D1
    rts

sub_C1EA84:
    sep #$20
    .a8
    lda a:$E000,x
    beq @loc_C1EA94
    ldy a:$E034,x
    jsl sub_C2C757
    bcs @loc_C1EA98
@loc_C1EA94:
    jsl sub_C0E00C
@loc_C1EA98:
    rts

sub_C1EA99:
    rep #$20
    .a16
    inc z:$D1
    sec
    jsl sub_C0CAFF
    rts

sub_C1EAA3:
    rep #$20
    .a16
    lda a:$010E
    sta a:$0108
    bra sub_C1EAEB

sub_C1EAAD:
    rep #$20
    .a16
    stz a:$0108
    bra sub_C1EAEB

sub_C1EAB4:
    rep #$20
    .a16
    inc z:$D1
    lda a:$0108
    ora #$0800
    brl sub_C1E77B

sub_C1EAC1:
    rep #$30
    .a16
    .i16
    inc z:$D1
    ldx z:$3A
    jsr sub_C1F3F3
    lda z:$99
    and #$00FF
    jsl sub_C0004B
    brl sub_C1F3EA

sub_C1EAD6:
    rep #$30
    .a16
    .i16
    inc z:$D1
    ldx z:$3A
    jsr sub_C1F3F3
    lda z:$99
    and #$00FF
    jsl sub_C0004E
    brl sub_C1F3EA

sub_C1EAEB:
    rep #$20
    .a16
    inc z:$D1
    rts

sub_C1EAF0:
    stz z:$D0
    rep #$20
    .a16
    lda z:$04
    xba
    and #$07FF
    jsr sub_C1E77B
    sep #$20
    .a8
    lda z:$D0
    bne @loc_C1EB04
    rts
@loc_C1EB04:
    brl sub_C1E8D3

sub_C1EB07:
    rep #$20
    .a16
    inc z:$D1
    inc z:$D1
    lda z:$04
    xba
    and #$03FF
    ora #$0800
    brl sub_C1E77B

sub_C1EB19:
    rep #$20
    .a16
    inc z:$D1
    inc z:$D1
    lda z:$05
    and #$00FF
    ora #$0C00
    jsr sub_C1E77B
    sep #$20
    .a8
    brl sub_C1E9C4

sub_C1EB2F:
    rep #$20
    .a16
    inc z:$D1
    inc z:$D1
    sep #$20
    .a8
    lda z:$E3
    and #$F0
    bit z:$05
    bvc @loc_C1EB41
    ora #$01
@loc_C1EB41:
    sta z:$E3
    rep #$20
    .a16
    lda z:$05
    and #$003F
    ora #$0D00
    brl sub_C1E77B

sub_C1EB50:
    rep #$10
    .i16
    ldx z:$D1
    inx
    inx
    stx z:$D1
    ldx z:$D4
    lda z:$05
    jsl sub_C00051
    brl sub_C1E8D3

sub_C1EB63:
    rep #$20
    .a16
    inc z:$D1
    inc z:$D1
    sep #$20
    .a8
    lda z:$05
    cmp #$03
    bcs @loc_C1EB7C
    tax
    lda #$00
    jsl sub_C0000F
    jsr sub_C1FF3A
    rts
@loc_C1EB7C:
    cmp #$05
    bcs @loc_C1EBAF
    cmp #$03
    bne @loc_C1EB96
    rep #$20
    .a16
    lda #$0D80
    sta z:$FA
    lda #$0D80
    sta z:$FC
    sep #$20
    .a8
    lda #$02
    bra @loc_C1EBA6
@loc_C1EB96:
    rep #$20
    .a16
    lda #$0D80
    sta z:$FA
    lda #$0D80
    sta z:$FC
    sep #$20
    .a8
    lda #$84
@loc_C1EBA6:
    sta z:$E3
    jsl sub_C0BC01
    brl sub_C1E9C4
@loc_C1EBAF:
    bne @loc_C1EBB2
    rts
@loc_C1EBB2:
    cmp #$06
    bne @loc_C1EBC3
    rep #$20
    .a16
    lda a:$010E
    jsl sub_C0000C
    jsr sub_C1FF3A
    rts
@loc_C1EBC3:
    .a8
    cmp #$07
    bne @loc_C1EBCB
    jml sub_C08004
@loc_C1EBCB:
    cmp #$0C
    bcs @loc_C1EBD4
    jsl sub_C0005A
    rts
@loc_C1EBD4:
    bne @loc_C1EBE1
    rep #$30
    .a16
    .i16
    lda z:$D4
    ldx z:$3A
    jsl sub_C00066
    rts
@loc_C1EBE1:
    .a8
    cmp #$10
    bne @loc_C1EBEE
    rep #$30
    .a16
    lda z:$D4
    jsl sub_C00072
    rts
@loc_C1EBEE:
    jml sub_C00075

sub_C1EBF2:
    lda z:$D3
    sta z:$D8
    .a8
    lda #$FF
    sta z:$D0
    rep #$20
    .a16
    lda z:$D1
    clc
    adc #$0002
    sta z:$D6
    sep #$20
    .a8
    lda z:$04
    and #$07
    xba
    lda z:$05
    jsr sub_C1E77B
    sep #$20
    lda z:$D0
    bne @loc_C1EC17
    rts
@loc_C1EC17:
    brl sub_C1E8D3

sub_C1EC1A:
    lda z:$05
    bne @loc_C1EC39
    .a8
    lda #$83
    sta z:$D0
    rep #$10
    .i16
    ldx z:$D4
    lda a:$E02C,x
    dec a
    cmp #$03
    bne @loc_C1EC30
    lda #$02
@loc_C1EC30:
    sep #$20
    tax
    lda #$00
    sta z:$CC,x
    bra @loc_C1EC3F
@loc_C1EC39:
    sta z:$4F
    lda #$82
    sta z:$D0
@loc_C1EC3F:
    rep #$20
    .a16
    inc z:$D1
    inc z:$D1
    rts

sub_C1EC46:
    ldx z:$05
    beq @loc_C1EC58
    lda a:$CF00,x
@loc_C1EC4D:
    inc a
    .a8
    and #$0F
    bne @loc_C1EC54
    lda #$0F
@loc_C1EC54:
    sta z:$00
    bra loc_C1EC8D
@loc_C1EC58:
    lda a:$CF00,x
    bne @loc_C1EC4D
    lda z:$ED
    bmi @loc_C1EC6F
    eor #$80
    sta z:$ED
    stz z:$CC
    stz z:$CD
    stz z:$CE
    stz z:$00
    bra loc_C1EC8D
@loc_C1EC6F:
    inc a:$CF00,x
    rep #$20
    .a16
    inc z:$D1
    inc z:$D1
    jsl sub_C2C976
    jmp sub_C1E0DB

sub_C1EC7F:
    ldx z:$05
    lda a:$CF00,x
    .a8
    and #$0F
    dec a
    bpl @loc_C1EC8B
    lda #$00
@loc_C1EC8B:
    sta z:$00

loc_C1EC8D:
    lda a:$CF00,x
    .a8
    and #$F0
    ora z:$00
    sta a:$CF00,x
    rep #$20
    .a16
    inc z:$D1
    inc z:$D1
    brl sub_C1E8D3

sub_C1ECA0:
    rep #$30
    .a16
    .i16
    ldy z:$D4
    lda z:$04
    and #$0F00
    asl a
    tax
    lda #$0001
    sta a:$E000,x
    ldy z:$3A
    lda a:$E002,y
    sta a:$E002,x
    lda a:$E004,y
    sta a:$E004,x
    lda #$0000
    sta a:$E006,x
    sta a:$E008,x
    ldy z:$D4
    inc z:$D1
    inc z:$D1
    sep #$20
    .a8
    lda a:$E00B,y
    sta a:$E00B,x
    lda a:$E08E,y
    sta a:$E08E,x
    lda a:$E04C,y
    sta a:$E04C,x
    lda a:$E010,y
    cmp #$02
    bcc @loc_C1ECED
    eor #$80
    bra @loc_C1ECEF
@loc_C1ECED:
    eor #$01
@loc_C1ECEF:
    sta a:$E010,x
    lda #$FF
    sta a:$E030,x
    lda a:$E180,x
    jsl sub_C10020
    jmp sub_C1E0DB

sub_C1ED01:
    rep #$30
    .a16
    .i16
    lda z:$04
    and #$0F00
    asl a
    tax
    lda #$0080
    sta a:$E000,x
    inc z:$D1
    inc z:$D1
    sep #$20
    .a8
    lda a:$E02C,x
    beq @loc_C1ED32
    stz a:$E02C,x
    and #$0F
    dec a
    cmp #$03
    bne @loc_C1ED27
    lda #$02
@loc_C1ED27:
    sep #$10
    .i8
    tax
    lda #$00
    sta z:$D9,x
    jsl sub_C0BDBB
@loc_C1ED32:
    jmp sub_C1E0DB

sub_C1ED35:
    lda z:$05
    bpl @loc_C1ED44
    .a8
    cmp #$90
    bcs @loc_C1ED41
    and #$0F
    bra @loc_C1ED8B
@loc_C1ED41:
    brl @loc_C1EDC9
@loc_C1ED44:
    bne @loc_C1ED56
    lda #$00
    sta a:$1057
    lda z:$E6
    sta a:$1058
    lda #$04
    tsb z:$E2
    bra @loc_C1EDC9
@loc_C1ED56:
    cmp #$01
    bne @loc_C1ED61
    lda #$01
    sta a:$1057
    bra @loc_C1EDC9
@loc_C1ED61:
    cmp #$02
    bne @loc_C1ED6B
    lda #$E0
    sta z:$49
    bra @loc_C1EDC9
@loc_C1ED6B:
    cmp #$03
    bne @loc_C1ED75
    lda #$60
    sta z:$49
    bra @loc_C1EDC9
@loc_C1ED75:
    cmp #$04
    bne @loc_C1ED7D
    stz z:$49
    bra @loc_C1EDC9
@loc_C1ED7D:
    cmp #$05
    bne @loc_C1ED85
    lda #$20
    bra @loc_C1ED8B
@loc_C1ED85:
    cmp #$06
    bne @loc_C1EDA8
    lda #$60
@loc_C1ED8B:
    pha
    jsl sub_C2C806
    pla
    sta z:$2A
    rep #$20
    .a16
    .i8
    ldy #$02
    lda [$D1],y
    sta a:$010C
    stz a:$010A
    lda z:$D1
    clc
    adc #$0004
    sta z:$D1
    rts
@loc_C1EDA8:
    .a8
    cmp #$07
    bne @loc_C1EDBB
    lda z:$2A
    beq @loc_C1EDC9
    ora #$80
    sta z:$2A
@loc_C1EDB4:
    rep #$20
    .a16
    inc z:$D1
    inc z:$D1
    rts
@loc_C1EDBB:
    .a8
    cmp #$08
    bne @loc_C1EDC9
    lda #$08
    tsb z:$E2
    lda #$86
    sta z:$D0
    bra @loc_C1EDB4
@loc_C1EDC9:
    rep #$20
    .a16
    inc z:$D1
    inc z:$D1
    brl sub_C1E8D3

sub_C1EDD2:
    rep #$30
    .a16
    .i16
    inc z:$D1
    inc z:$D1
    lda z:$05
    and #$00FF
    tay
    ldx z:$3A
    jsr sub_C1F3F3
    lda z:$99
    and #$00FF
    jsl sub_C00048
    brl sub_C1F3EA

sub_C1EDEF:
    rep #$10
    .i16
    ldy z:$D1
    iny
    iny
    sty z:$D1
    ldx z:$D4
    lda z:$05
    bmi @loc_C1EE2F
    .a8
    cmp #$40
    bcs @loc_C1EE5A
    and #$3F
    beq @loc_C1EE0F
    cmp #$04
    bcs @loc_C1EE19
    dec a
    asl a
    xba
    lda #$00
    tax
@loc_C1EE0F:
    rep #$20
    .a16
    lda a:$E184,x
    sta a:$E182,x
    bra @loc_C1EE57
@loc_C1EE19:
    rep #$20
    lda a:$E184
    sta a:$E182
    lda a:$E384
    sta a:$E382
    lda a:$E584
    sta a:$E582
    bra @loc_C1EE57
@loc_C1EE2F:
    .a8
    and #$7F
    beq @loc_C1EE3D
    cmp #$04
    bcs @loc_C1EE45
    dec a
    asl a
    xba
    lda #$00
    tax
@loc_C1EE3D:
    lda a:$E187,x
    sta a:$E186,x
    bra @loc_C1EE57
@loc_C1EE45:
    lda a:$E187
    sta a:$E186
    lda a:$E387
    sta a:$E386
    lda a:$E587
    sta a:$E586
@loc_C1EE57:
    brl sub_C1E8D3
@loc_C1EE5A:
    and #$3F
    beq @loc_C1EE68
    cmp #$04
    bcs @loc_C1EE6E
    dec a
    asl a
    xba
    lda #$00
    tax
@loc_C1EE68:
    jsr sub_C1EE83
    brl sub_C1E8D3
@loc_C1EE6E:
    ldx #$0000
    jsr sub_C1EE83
    ldx #$0200
    jsr sub_C1EE83
    ldx #$0400
    jsr sub_C1EE83
    brl sub_C1E8D3

sub_C1EE83:
    sep #$20
    .a8
    lda #$FF
    jsl sub_C180BA
    rts

sub_C1EE8C:
    .i8
    ldy #$02
    lda [$D1],y
    sta z:$00
    ldx z:$05
    lda a:$CF00,x
    .a8
    and #$F0
    ora z:$00
    sta a:$CF00,x
    rep #$20
    .a16
    lda z:$D1
    clc
    adc #$0003
    sta z:$D1
    rts

sub_C1EEA9:
    jsr sub_C1EEAF
    brl sub_C1E8D3

sub_C1EEAF:
    .i8
    ldy #$02
    lda [$D1],y
    sta z:$02
    rep #$30
    .a16
    .i16
    ldy z:$D1
    iny
    iny
    iny
    sty z:$D1
    ldx z:$D4
    lda z:$05
    and #$00FF
    beq @loc_C1EED2
    ldx z:$3A
    bit #$0080
    bne @loc_C1EED2
    dec a
    asl a
    xba
    tax
@loc_C1EED2:
    jsr sub_C1CA6C
    .a8
    lda #$40
    sta a:$E01C,x
    lda z:$02
    sta a:$E011,x
    lda #$FF
    sta a:$E030,x
    lda #$01
    sta a:$E042,x
    rts

sub_C1EEEA:
    rep #$10
    .i16
    ldy #$0002
    lda [$D1],y
    sta z:$00
    ldy z:$D1
    iny
    iny
    iny
    sty z:$D1
    ldx z:$D4
    lda z:$05
    beq @loc_C1EF0C
    bpl @loc_C1EF06
    ldx z:$3A
    bra @loc_C1EF0C
@loc_C1EF06:
    dec a
    asl a
    xba
    .a8
    lda #$00
    tax
@loc_C1EF0C:
    stz a:$E01C,x
    stz a:$E013,x
    lda #$FF
    sta z:$01
    lda z:$00
    and #$3F
    bne @loc_C1EF20
    stz z:$01
    lda #$01
@loc_C1EF20:
    sta a:$E00A,x
    stz a:$E067,x
    lda #$01
    sta a:$E042,x
    lda z:$00
    and #$C0
    beq @loc_C1EF69
    cmp #$40
    beq @loc_C1EF81
    cmp #$80
    beq @loc_C1EF51
    lda #$82
    and z:$01
    sta a:$E006,x
    lda #$00
    sta a:$E007,x
    lda #$82
    sta a:$E010,x
    cpx #$0600
    bcc @loc_C1EFB5
    bra @loc_C1EF97
@loc_C1EF51:
    lda #$02
    and z:$01
    sta a:$E006,x
    lda #$00
    sta a:$E007,x
    lda #$02
    sta a:$E010,x
    cpx #$0600
    bcc @loc_C1EFB5
    bra @loc_C1EF97
@loc_C1EF69:
    lda #$00
    sta a:$E006,x
    lda #$82
    and z:$01
    sta a:$E007,x
    lda #$00
    sta a:$E010,x
    cpx #$0600
    bcc @loc_C1EFB5
    bra @loc_C1EF97
@loc_C1EF81:
    lda #$00
    sta a:$E006,x
    lda #$02
    and z:$01
    sta a:$E007,x
    lda #$01
    sta a:$E010,x
    cpx #$0600
    bcc @loc_C1EFB5
@loc_C1EF97:
    lda #$FF
    sta a:$E030,x
    lda a:$E071,x
    and #$60
    beq @loc_C1EFAE
    and #$40
    beq @loc_C1EFAA
    stz a:$E010,x
@loc_C1EFAA:
    lda #$00
    bra @loc_C1EFB2
@loc_C1EFAE:
    lda #$01
    and z:$01
@loc_C1EFB2:
    sta a:$E011,x
@loc_C1EFB5:
    brl sub_C1E8D3

sub_C1EFB8:
    rep #$10
    .i16
    ldy #$0002
    lda [$D1],y
    xba
    ldy z:$D1
    iny
    iny
    iny
    sty z:$D1
    lda z:$05
    rep #$20
    .a16
    sta a:$0600
    brl sub_C1E8D3

sub_C1EFD1:
    jsr sub_C1EEAF
    .a8
    lda #$30
    sta a:$E01C,x
    stz a:$E042,x
    brl sub_C1E8D3

sub_C1EFDF:
    rep #$20
    .a16
    inc z:$D1
    jsr sub_C1E326
    rts

sub_C1EFE7:
    rep #$20
    .a16
    .i8
    ldy #$01
    lda [$D1],y
    inc z:$D1
    inc z:$D1
    inc z:$D1
    ldx z:$04
    jsl sub_C00057
    rts

sub_C1EFFA:
    rep #$10
    .i16
    sta z:$00
    ldy z:$D1
    iny
    iny
    lda z:$D5
    lsr a
    cmp z:$05
    beq @loc_C1F00B
    iny
    iny
@loc_C1F00B:
    sty z:$D1
    brl sub_C1E8D3

sub_C1F010:
    rep #$30
    .a16
    .i16
    ldy #$0002
    lda [$D1],y
    sta z:$00
    lda z:$D1
    clc
    adc #$0004
    sta z:$D1
    ldx z:$D4
    lda z:$05
    and #$00FF
    beq @loc_C1F035
    ldx z:$3A
    bit #$0080
    bne @loc_C1F035
    dec a
    asl a
    xba
    tax
@loc_C1F035:
    stx z:$02
    lda z:$00
    and #$00FF
    clc
    adc #$0100
    ora z:$02
    tax
    sep #$20
    .a8
    lda z:$01
    sta a:$E000,x
    rts

sub_C1F04B:
    rep #$30
    .a16
    .i16
    ldy #$0002
    lda [$D1],y
    sta z:$00
    lda z:$D1
    clc
    adc #$0004
    sta z:$D1
    ldx z:$D4
    lda z:$05
    and #$00FF
    beq @loc_C1F069
    dec a
    asl a
    xba
    tax
@loc_C1F069:
    lda z:$00
    sta a:$E040,x
    rts

sub_C1F06F:
    lda z:$05
    .a8
    and #$0F
    cmp #$03
    bne @loc_C1F079
    lda #$04
@loc_C1F079:
    sta z:$02
    lda z:$05
    lsr a
    lsr a
    lsr a
    lsr a
    bne @loc_C1F08F
    lda z:$D9
    bmi @loc_C1F079
    lda z:$DA
    bmi @loc_C1F079
    lda z:$DB
    bra @loc_C1F09F
@loc_C1F08F:
    dec a
    bne @loc_C1F096
    lda z:$D9
    bra @loc_C1F09F
@loc_C1F096:
    dec a
    bne @loc_C1F09D
    lda z:$DA
    bra @loc_C1F09F
@loc_C1F09D:
    lda z:$DB
@loc_C1F09F:
    sta z:$03
    lda z:$02
    beq @loc_C1F0AB
    and z:$03
    bne @loc_C1F0B9
    beq @loc_C1F0AF
@loc_C1F0AB:
    lda z:$03
    beq @loc_C1F0B9
@loc_C1F0AF:
    rep #$20
    .a16
    lda z:$D1
    clc
    adc #$0004
    bra @loc_C1F0C1
@loc_C1F0B9:
    rep #$20
    lda z:$D1
    clc
    adc #$0002
@loc_C1F0C1:
    sta z:$D1
    brl sub_C1E8D3

sub_C1F0C6:
    .i8
    ldx #$00
    lda z:$D9
    beq @loc_C1F0D7
    inx
    lda z:$DA
    beq @loc_C1F0D7
    inx
    lda z:$DB
    beq @loc_C1F0D7
    inx
@loc_C1F0D7:
    txa
    rep #$10
    .i16
    ldy z:$D1
    iny
    iny
    cmp z:$05
    beq @loc_C1F0E4
    iny
    iny
@loc_C1F0E4:
    sty z:$D1
    brl sub_C1E8D3

sub_C1F0E9:
    rts

sub_C1F0EA:
    rts

sub_C1F0EB:
    rts

sub_C1F0EC:
    lda z:$05
    sta a:$1E00
    .i8
    ldy #$02
    lda [$D1],y
    sta a:$1E01
    rep #$20
    .a16
    ldy #$03
    lda [$D1],y
    sta a:$1E02
    lda z:$D1
    clc
    adc #$0005
    sta z:$D1
    jsl sub_C30004
    rts

sub_C1F10E:
    lda z:$05
    sta z:$00
    .i8
    ldy #$02
    lda [$D1],y
    sta z:$01
    iny
    rep #$20
    .a16
    lda [$D1],y
    sta z:$02
    lda z:$D1
    clc
    adc #$0005
    sta z:$D1
    lda z:$02
    sep #$20
    .a8
    xba
    asl a
    rep #$20
    .a16
    and #$7FFF
    bcc @loc_C1F137
    ora #$8000
@loc_C1F137:
    lsr a
    sta z:$12
    clc
    jsl sub_C0CAFF
    rts

sub_C1F140:
    .i8
    ldy #$02
    lda [$D1],y
    sta z:$01
    .a8
    and #$0F
    sta z:$00
    lda z:$01
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$01
    ldx z:$05
    rep #$10
    .i16
    ldy z:$D1
    iny
    iny
    iny
    lda a:$CF00,x
    cmp z:$01
    bcc @loc_C1F168
    cmp z:$00
    beq @loc_C1F16A
    bcc @loc_C1F16A
@loc_C1F168:
    iny
    iny
@loc_C1F16A:
    sty z:$D1
    brl sub_C1E8D3

sub_C1F16F:
    .i8
    ldy #$02
    lda [$D1],y
    sta z:$04

loc_C1F175:
    ldx z:$04
    lda a:$CF00,x
    .a8
    and #$0F
    sta z:$02
    lda z:$05
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bcs @loc_C1F199
    lsr a
    bcs @loc_C1F193
    lsr a
    bcc @loc_C1F1A1
    lda z:$05
    eor z:$02
    bra @loc_C1F19D
@loc_C1F193:
    lda z:$05
    ora z:$02
    bra @loc_C1F19D
@loc_C1F199:
    lda z:$05
    ora z:$02
@loc_C1F19D:
    and #$0F
    sta z:$02
@loc_C1F1A1:
    lda z:$05
    bpl @loc_C1F1AF
    lda a:$CF00,x
    and #$F0
    ora z:$02
    sta a:$CF00,x
@loc_C1F1AF:
    lda z:$02
    beq @loc_C1F1BD
    rep #$20
    .a16
    lda z:$D1
    clc
    adc #$0003
    bra loc_C1F1C6
@loc_C1F1BD:
    rts

sub_C1F1BE:
    rep #$20
    .a16
    lda z:$D1
    clc
    adc #$0005

loc_C1F1C6:
    sta z:$D1
    brl sub_C1E8D3

sub_C1F1CB:
    rts

sub_C1F1CC:
    rts

sub_C1F1CD:
    rts

sub_C1F1CE:
    rts

sub_C1F1CF:
    .i8
    ldy #$02
    lda [$D1],y
    sta z:$04
    iny
    lda [$D1],y
    tax
    lda z:$05
    .a8
    and #$F0
    sta z:$05
    lda a:$CF00,x
    and #$0F
    ora z:$05
    sta z:$05
    rep #$20
    .a16
    inc z:$D1
    sep #$20
    .a8
    brl loc_C1F175

sub_C1F1F1:
    .i8
    ldy #$02
    rep #$20
    .a16
    lda [$D1],y
    sta z:$02
    rep #$10
    .i16
    ldx z:$D4
    lda z:$05
    and #$00FF
    beq @loc_C1F20F
    ldx z:$3A
    cmp #$0080
    bcs @loc_C1F20F
    dec a
    asl a
    xba
    tax
@loc_C1F20F:
    txa
    ora #$0100
    sep #$20
    .a8
    lda z:$02
    tax
    lda a:$E000,x
    sta z:$02
    lda z:$04
    and #$07
    dec a
    beq @loc_C1F240
    dec a
    beq @loc_C1F248
    dec a
    beq @loc_C1F252
    dec a
    beq @loc_C1F25A
    dec a
    beq @loc_C1F238
    lda z:$02
    cmp z:$03
    beq @loc_C1F26C
    bra @loc_C1F260
@loc_C1F238:
    lda z:$02
    eor z:$03
    bne @loc_C1F26C
    beq @loc_C1F260
@loc_C1F240:
    lda z:$02
    cmp z:$03
    bcs @loc_C1F26C
    bcc @loc_C1F260
@loc_C1F248:
    lda z:$02
    cmp z:$03
    beq @loc_C1F26C
    bcs @loc_C1F260
    bcc @loc_C1F26C
@loc_C1F252:
    lda z:$02
    and z:$03
    bne @loc_C1F26C
    beq @loc_C1F260
@loc_C1F25A:
    lda z:$02
    ora z:$03
    bne @loc_C1F26C
@loc_C1F260:
    rep #$20
    .a16
    lda z:$D1
    clc
    adc #$0006
    sta z:$D1
    bra @loc_C1F274
@loc_C1F26C:
    rep #$20
    lda z:$D1
    clc
    adc #$0004
@loc_C1F274:
    sta z:$D1
    brl sub_C1E8D3

sub_C1F279:
    rts

sub_C1F27A:
    lda z:$D1
    sta a:$1D01
    lda z:$D2
    sta a:$1D02
    lda z:$D3
    sta a:$1D03
    lda z:$B8
    asl a
    rol a
    rol a
    .a8
    and #$03
    sta a:$1D05
    lda #$01
    sta z:$48
    lda #$81
    sta z:$D0
    rts

sub_C1F29C:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda #$10
    trb z:$E2
    jsr sub_C1F2AC
    plb
    rtl

sub_C1F2AC:
    rep #$20
    .a16
    lda a:$0602
    sta a:$DE02
    lda a:$0604
    sta a:$DE04
    lda a:$0606
    sta a:$DE06
    lda a:$0608
    sta a:$DE08
    lda a:$060A
    sta a:$DE0A
    lda a:$060C
    sta a:$DE0C
    lda a:$060E
    sta a:$DE0E
    phb
    rep #$30
    .i16
    ldx #$F3C9
    ldy #$05D0
    lda #$0027
    mvn $010000,$7E0000
    plb
    rts

sub_C1F2E9:
    lda z:$4E
    beq @loc_C1F2EE
    rts
@loc_C1F2EE:
    .a8
    lda #$01
    sta z:$D0
    brl sub_C1E8D3

sub_C1F2F5:
    lda z:$48
    beq @loc_C1F2FA
    rts
@loc_C1F2FA:
    lda a:$1D01
    sta z:$D1
    lda a:$1D02
    sta z:$D2
    lda a:$1D03
    sta z:$D3
    .a8
    lda #$01
    sta z:$D0
    brl sub_C1E8D3

sub_C1F310:
    dec z:$4F
    beq @loc_C1F315
    rts
@loc_C1F315:
    .a8
    lda #$01
    sta z:$D0
    brl sub_C1E8D3

sub_C1F31C:
    rep #$10
    .i16
    ldx z:$D4
    lda a:$E02C,x
    beq @loc_C1F32C
    dec a
    .a8
    cmp #$03
    bne @loc_C1F32C
    lda #$02
@loc_C1F32C:
    sep #$10
    .i8
    tax
    lda #$FC
    bit z:$CC,x
    bne @loc_C1F336
    rts
@loc_C1F336:
    lda #$00
    sta z:$CC,x
    lda #$01
    sta z:$D0
    brl sub_C1E8D3

sub_C1F341:
    .a8
    lda #$01
    sta z:$D0
    brl sub_C1E8D3

sub_C1F348:
    rep #$10
    .i16
    ldx #$1600
    bit z:$ED
    bpl @loc_C1F35B
    ldx #$0A00
    bit z:$5C
    bpl @loc_C1F35B
    ldx #$0400
@loc_C1F35B:
    lda a:$E000,x
    beq @loc_C1F368
    bmi @loc_C1F368
    lda a:$E042,x
    beq @loc_C1F368
    rts
@loc_C1F368:
    rep #$20
    .a16
    txa
    sec
    sbc #$0200
    tax
    sep #$20
    .a8
    bpl @loc_C1F35B
    lda #$01
    sta z:$D0
    brl sub_C1E8D3

sub_C1F37B:
    lda z:$E2
    .a8
    bit #$08
    beq @loc_C1F382
    rts
@loc_C1F382:
    lda #$01
    sta z:$D0
    brl sub_C1E8D3

sub_C1F389:
    .a8
    lda #$01
    sta z:$D0
    brl sub_C1E8D3

sub_C1F390:
    rep #$20
    .a16
    txa
    xba
    asl a
    asl a
    asl a
    tay
    lda #$0000
    sta a:$0A50,y
    sta a:$0A52,y
    sta a:$0A53,y
    sta a:$E01A,x
    lda #$2817
    sta a:$0A56,y
    sep #$20
    .a8
    lda #$00
    sta a:$E041,x
    sta a:$E01C,x
    sta a:$E01D,x
    sta a:$E011,x
    sta a:$E013,x
    lda #$FF
    sta a:$E030,x
    stz a:$E063,x
    rts
    .incbin "rom/C1F3C9.bin"

sub_C1F3EA:
    jsl sub_C0E351
    jsl sub_C2AB30
    rts

sub_C1F3F3:
    phy
    phx
    jsl sub_C0E328
    rep #$30
    .a16
    .i16
    jsr sub_C1CB88
    rep #$30
    plx
    ply
    rts

sub_C1F403:
    jsr sub_C1F5CE
    jsr sub_C1F62D
    jsr sub_C1F69B
    jsr sub_C1F702
    jsr sub_C1F413
    rtl
