; engine/engine_c0b4fe.s
; C0:B4FE-C0:C524  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export sub_C0B4FE, sub_C0B69C, sub_C0BB11, sub_C0BB27, sub_C0BC01, sub_C0BC0B, sub_C0BC9B
.export sub_C0BCAB, sub_C0BCCC, sub_C0BCF3, loc_C0BD7D, sub_C0BDBB, sub_C0BDC5, sub_C0BEAA
.export sub_C0BEFC, sub_C0C059, sub_C0C45E

sub_C0B4FE:
    sep #$30
    .a8
    .i8
    lda z:$2B
    cmp #$27
    bne @loc_C0B518
    bit z:$ED
    bpl @loc_C0B516
    lda z:$42
    eor #$10
    bne @loc_C0B518
    jsl sub_C2CFB8
    sep #$20
@loc_C0B516:
    stz z:$2B
@loc_C0B518:
    stz z:$5E
    stz z:$5F
    lda z:$49
    beq @loc_C0B565
    bpl @loc_C0B53D
    bit #$40
    beq @loc_C0B52D
    lda z:$F4
    and #$01
    asl a
    sta z:$5F
@loc_C0B52D:
    lda #$20
    bit z:$49
    beq @loc_C0B556
    lda z:$F4
    and #$01
    asl a
    asl a
    tsb z:$5F
    bra @loc_C0B556
@loc_C0B53D:
    bit #$40
    beq @loc_C0B548
    lda z:$F4
    and #$01
    asl a
    sta z:$5E
@loc_C0B548:
    lda #$20
    bit z:$49
    beq @loc_C0B556
    lda z:$F4
    and #$01
    asl a
    asl a
    tsb z:$5E
@loc_C0B556:
    lda z:$49
    bit #$1F
    beq @loc_C0B565
    dec a
    sta z:$49
    and #$1F
    bne @loc_C0B565
    stz z:$49
@loc_C0B565:
    lda z:$95
    bpl @loc_C0B58A
    lda z:$F4
    and #$03
    bne @loc_C0B58A
    lda z:$95
    and #$7F
    sta z:$95
    sta a:soundOperands
    lda #$02
    sta a:soundCommand
    stz a:soundOperands+1
    lda a:$0119
    sta a:soundOperands+2
    jsl Sound_Command
@loc_C0B58A:
    sep #$20
    lda #$04
    bit z:$E8
    beq @loc_C0B5C1
    lda z:$F4
    bpl @loc_C0B5C0
    cmp #$80
    bne @loc_C0B59D
    jsr sub_C08B09
@loc_C0B59D:
    sep #$20
    lda #$88
    sta z:$86
    stz z:$84
    jsr sub_C0D1F9
    sep #$20
    lda z:$E2
    and #$01
    bne @loc_C0B5C0
    jsr sub_C087C4
    jsl Mode7Scene_Run
    sep #$20
    lda #$83
    sta z:$E8
    brl sub_C0B03F
@loc_C0B5C0:
    rts
@loc_C0B5C1:
    bit z:$FF
    bpl @loc_C0B5E6
    lda z:$E2
    and #$01
    bne @loc_C0B5C0
    sta z:$E2
    sta a:NMITIMEN
    lda z:$FF
    lsr a
    bcc @loc_C0B5D9
    lda #$80
    bra @loc_C0B5DB
@loc_C0B5D9:
    lda #$7F
@loc_C0B5DB:
    sta z:$FE
    stz z:$FF
    lda #$44
    sta z:$F8
    jmp sub_C08038
@loc_C0B5E6:
    bit z:$FF
    bvc @loc_C0B605
    lda z:$E0
    and #$1F
    cmp #$1F
    beq @loc_C0B5F5
    brl sub_C0B9C5
@loc_C0B5F5:
    lda z:$E2
    and #$01
    bne @loc_C0B5C0
    sta z:$E2
    sta a:NMITIMEN
    stz z:$FF
    brl sub_C0B03F
@loc_C0B605:
    lda z:$FF
    bit #$20
    beq @loc_C0B60E
    brl sub_C0B9B6
@loc_C0B60E:
    rep #$10
    .i16
    ldx #$0000
    lda f:actors+74
    bne @loc_C0B62D
    ldx #$0200
    lda f:actors+586
    bne @loc_C0B62D
    ldx #$0400
    lda f:actors+1098
    bne @loc_C0B62D
    beq @loc_C0B630
@loc_C0B62D:
    brl sub_C0BBD1
@loc_C0B630:
    rep #$10
    lda z:$D0
    beq @loc_C0B637
    rts
@loc_C0B637:
    ldx #$0400
@loc_C0B63A:
    sep #$20
    lda f:actors+69,x
    bne @loc_C0B678
    lda f:actors+75,x
    cmp z:$4D
    bcc @loc_C0B678
    sbc z:$4D
    asl a
    sta z:$00
    lda z:$B8
    and #$04
    lsr a
    adc z:$00
    sta z:$00
    lda #$00
    sta f:actors+75,x
    sta z:$01
    rep #$20
    .a16
    lda z:$DC
    asl a
    phx
    tax
    lda f:Map_TriggerPointers,x
    clc
    adc z:$00
    tax
    lda f:Map_ScrollPresets,x
    sta z:$00
    plx
    bra @loc_C0B683
@loc_C0B678:
    rep #$20
    txa
    sec
    sbc #$0200
    tax
    bpl @loc_C0B63A
    rts
@loc_C0B683:
    rep #$20
    lda #$0000
    sta f:actors+6,x
    sta f:actors+8,x
    lda z:$00
    and #$0FFF
    stx z:$D4
    jsl Event_TriggerFar
    rts

sub_C0B69C:
    sep #$30
    .a8
    .i8
    bit z:$F1
    bvs @loc_C0B6B6
    bmi @loc_C0B6C6
    lda z:$FF
    ora z:$52
    bne @loc_C0B6B6
    lda z:$E2
    and #$01
    bne @loc_C0B6B6
    lda z:$E8
    and #$04
    beq @loc_C0B6C7
@loc_C0B6B6:
    rep #$20
    .a16
    stz z:$42
    stz z:$44
    stz z:$46
    sep #$20
    .a8
    stz z:$CC
    stz z:$CD
    stz z:$CE
@loc_C0B6C6:
    rts
@loc_C0B6C7:
    jsr sub_C0B799
    sep #$30
    phb
    lda #$7E
    pha
    plb
    lda z:$42
    sta z:$12
    lda z:$43
    sta z:$10
    lda z:$D9
    beq @loc_C0B6E4
    bmi @loc_C0B6E4
    sta z:$11
    jsr sub_C0B710
@loc_C0B6E4:
    sep #$30
    lda z:$44
    sta z:$12
    lda z:$45
    sta z:$10
    lda z:$DA
    beq @loc_C0B6F9
    bmi @loc_C0B6F9
    sta z:$11
    jsr sub_C0B710
@loc_C0B6F9:
    sep #$30
    lda z:$46
    sta z:$12
    lda z:$47
    sta z:$10
    lda z:$DB
    beq @loc_C0B70E
    bmi @loc_C0B70E
    sta z:$11
    jsr sub_C0B710
@loc_C0B70E:
    plb
    rts

sub_C0B710:
    .i8
    ldx #$00
    txy
    lda z:$10
    .a8
    and #$03
    beq @loc_C0B721
    ldx #$02
    and #$01
    bne @loc_C0B721
    ldx #$82
@loc_C0B721:
    lda z:$10
    and #$0C
    beq @loc_C0B72F
    ldy #$02
    and #$04
    bne @loc_C0B72F
    ldy #$82
@loc_C0B72F:
    bit z:$10
    bmi @loc_C0B737
    lda #$30
    trb z:$12
@loc_C0B737:
    tya
    xba
    txa
    rep #$10
    .i16
    lsr z:$11
    bcs @loc_C0B74E
    lsr z:$11
    bcs @loc_C0B749
    ldx #$0400
    bra @loc_C0B751
@loc_C0B749:
    ldx #$0200
    bra @loc_C0B751
@loc_C0B74E:
    ldx #$0000
@loc_C0B751:
    tay
    stz a:$E067,x
    lda a:$E01C,x
    ora a:$E060,x
    ora a:$E00A,x
    beq @loc_C0B761
    rts
@loc_C0B761:
    lda z:$12
    bpl @loc_C0B77B
    sta a:$E01D,x
    lda a:$E011,x
    cmp #$02
    beq @loc_C0B798
    lda #$80
    trb z:$12
    lda a:$E063,x
    lsr a
    bcc @loc_C0B78D
    bcs @loc_C0B780
@loc_C0B77B:
    bit a:$E01D,x
    bpl @loc_C0B78F
@loc_C0B780:
    lda #$64
    sec
    sbc a:$E189,x
    lsr a
    clc
    adc #$32
    sta a:$E1ED,x
@loc_C0B78D:
    lda z:$12
@loc_C0B78F:
    sta a:$E01D,x
    rep #$20
    .a16
    tya
    sta a:$E006,x
@loc_C0B798:
    rts

sub_C0B799:
    jsl sub_C2B665
    lda z:$F1
    beq @loc_C0B7A2
    rts
@loc_C0B7A2:
    sep #$30
    .a8
    .i8
    lda z:$D9
    beq @loc_C0B7C9
    bmi @loc_C0B7C9
    lda #$08
    trb z:$CC
    beq @loc_C0B7B7
    lda z:$D9
    jsr sub_C0B851
    bra @loc_C0B7C9
@loc_C0B7B7:
    bit z:$ED
    bpl @loc_C0B7C9
    lda z:$D9
    bit z:$43
    bpl @loc_C0B7C6
    jsr sub_C0B330
    bra @loc_C0B7C9
@loc_C0B7C6:
    jsr sub_C0B21C
@loc_C0B7C9:
    sep #$30
    lda z:$DA
    beq @loc_C0B7F0
    bmi @loc_C0B7F0
    lda #$08
    trb z:$CD
    beq @loc_C0B7DE
    lda z:$DA
    jsr sub_C0B851
    bra @loc_C0B7F0
@loc_C0B7DE:
    bit z:$ED
    bpl @loc_C0B7F0
    lda z:$DA
    bit z:$45
    bpl @loc_C0B7ED
    jsr sub_C0B330
    bra @loc_C0B7F0
@loc_C0B7ED:
    jsr sub_C0B21C
@loc_C0B7F0:
    sep #$30
    lda z:$DB
    beq @loc_C0B817
    bmi @loc_C0B817
    lda #$08
    trb z:$CE
    beq @loc_C0B805
    lda z:$DB
    jsr sub_C0B851
    bra @loc_C0B817
@loc_C0B805:
    bit z:$ED
    bpl @loc_C0B817
    lda z:$DB
    bit z:$47
    bpl @loc_C0B814
    jsr sub_C0B330
    bra @loc_C0B817
@loc_C0B814:
    jsr sub_C0B21C
@loc_C0B817:
    sep #$20
    bit z:$ED
    bpl @loc_C0B850
    lda f:actors+44
    bne @loc_C0B82E
    lda f:actors+133
    beq @loc_C0B82E
    lda #$01
    jsr sub_C0B32A
@loc_C0B82E:
    lda f:actors+556
    bne @loc_C0B83F
    lda f:actors+645
    beq @loc_C0B83F
    lda #$02
    jsr sub_C0B32A
@loc_C0B83F:
    lda f:actors+1068
    bne @loc_C0B850
    lda f:actors+1157
    beq @loc_C0B850
    lda #$04
    jsr sub_C0B32A
@loc_C0B850:
    rts

sub_C0B851:
    rep #$10
    .i16
    sta z:$12
    ldx #$0000
    lsr a
    bcs @loc_C0B864
    ldx #$0200
    lsr a
    bcs @loc_C0B864
    ldx #$0400
@loc_C0B864:
    phx
    jsr sub_C0B31F
    sep #$20
    .a8
    plx
    stx z:$10
    ldy #$1600
    bit z:$ED
    bpl @loc_C0B87E
    ldy #$0A00
    bit z:$5C
    bpl @loc_C0B87E
    ldy #$0800
@loc_C0B87E:
    phb
    lda #$7E
    pha
    plb
@loc_C0B883:
    sep #$20
    lda a:$E000,y
    bne @loc_C0B88D
@loc_C0B88A:
    brl @loc_C0B959
@loc_C0B88D:
    bmi @loc_C0B88A
    lda a:$E01C,y
    ora a:$E060,y
    bne @loc_C0B88A
    lda a:$E03D,y
    bpl @loc_C0B88A
    lda a:$E03F,y
    sta z:$01
    and #$70
    cmp #$40
    bne @loc_C0B8AB
    lda #$08
    bra @loc_C0B8B5
@loc_C0B8AB:
    cmp #$50
    beq @loc_C0B8B3
    cmp #$60
    bne @loc_C0B88A
@loc_C0B8B3:
    lda #$1C
@loc_C0B8B5:
    sta z:$02
    sta z:$03
    lda a:$E010,x
    cmp #$02
    bcs @loc_C0B8C6
    lda #$01
    sta z:$02
    bra @loc_C0B8CA
@loc_C0B8C6:
    lda #$03
    sta z:$03
@loc_C0B8CA:
    cpx #$0000
    beq @loc_C0B8EC
    cpx #$0200
    beq @loc_C0B8E0
    lda a:$E058,y
    sta z:$00
    rep #$20
    .a16
    lda a:$E056,y
    bra @loc_C0B8F6
@loc_C0B8E0:
    lda a:$E055,y
    sta z:$00
    rep #$20
    lda a:$E053,y
    bra @loc_C0B8F6
@loc_C0B8EC:
    lda a:$E052,y
    sta z:$00
    rep #$20
    lda a:$E050,y
@loc_C0B8F6:
    sep #$20
    .a8
    cmp z:$02
    bcs @loc_C0B959
    xba
    cmp z:$03
    bcs @loc_C0B959
    lda a:$E00B,x
    eor a:$E00B,y
    bmi @loc_C0B959
    and #$03
    cmp #$03
    beq @loc_C0B959
    lda a:$E045,x
    clc
    adc a:$E045,y
    cmp #$04
    bcs @loc_C0B959
    lda z:$01
    and #$70
    cmp #$60
    bcc @loc_C0B936
    lda a:$E010,x
    cmp #$02
    bcc @loc_C0B92D
    eor #$80
    bra @loc_C0B92F
@loc_C0B92D:
    eor #$01
@loc_C0B92F:
    cmp a:$E010,y
    bne @loc_C0B959
    bra @loc_C0B995
@loc_C0B936:
    lda a:$E010,x
    beq @loc_C0B94F
    cmp #$01
    beq @loc_C0B955
    cmp #$02
    beq @loc_C0B949
    bit z:$00
    bvs @loc_C0B959
    bvc @loc_C0B976
@loc_C0B949:
    bit z:$00
    bvc @loc_C0B959
    bvs @loc_C0B976
@loc_C0B94F:
    bit z:$00
    bmi @loc_C0B959
    bpl @loc_C0B976
@loc_C0B955:
    bit z:$00
    bmi @loc_C0B976
@loc_C0B959:
    rep #$20
    .a16
    tya
    sec
    sbc #$0200
    tay
    cmp #$0600
    bcc @loc_C0B969
    brl @loc_C0B883
@loc_C0B969:
    plb
    sep #$20
    .a8
    bit z:$ED
    bmi @loc_C0B971
    rts
@loc_C0B971:
    lda z:$12
    brl sub_C0B29F
@loc_C0B976:
    lda z:$D0
    bne @loc_C0B969
    lda #$00
    sta a:$E00A,y
    sta a:$E01C,y
    sta a:$E011,y
    lda a:$E010,x
    cmp #$02
    bcc @loc_C0B990
    eor #$80
    bra @loc_C0B992
@loc_C0B990:
    eor #$01
@loc_C0B992:
    sta a:$E010,y
@loc_C0B995:
    rep #$20
    .a16
    sty z:$3A
    stx z:$D4
    lda #$0000
    sta a:$E006,x
    sta a:$E008,x
    sta a:$E006,y
    sta a:$E008,y
    lda a:$E03E,y
    and #$0FFF
    jsl Event_TriggerFar
    plb
    rts

sub_C0B9B6:
    rep #$10
    .i16
    ldx z:$D4
    lda f:actors+10,x
    bne @loc_C0B9C4
    stz z:$FF
    stz z:$E1
@loc_C0B9C4:
    rts

sub_C0B9C5:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:$D4
    lda z:$E0
    and #$1F
    bne @loc_C0B9DC
@loc_C0B9D1:
    sep #$20
    lda z:$E0
    ora #$1F
    sta z:$E0
    jmp sub_C08B16
@loc_C0B9DC:
    pha
    lda #$80
    sta z:$4E
    pla
    cmp #$1E
    bne @loc_C0B9ED
    lda f:actors+10,x
    beq @loc_C0B9D1
    rts
@loc_C0B9ED:
    cmp #$05
    bcs @loc_C0BA4C
    sta z:$E1
    dec a
    sta z:$00
    lda #$20
    tsb z:$FF
    lda f:actors+14,x
    bmi @loc_C0BA14
    rep #$20
    .a16
    lda f:actors+32,x
    cmp #$0100
    bcs @loc_C0BA14
    lda f:actors+34,x
    cmp #$0100
    bcc @loc_C0BA1E
@loc_C0BA14:
    sep #$20
    .a8
    lda #$20
    sta f:actors+10,x
    bra @loc_C0B9D1
@loc_C0BA1E:
    sep #$20
    ldy #$8200
    lda z:$00
    beq @loc_C0BA36
    ldy #$0200
    dec a
    beq @loc_C0BA36
    ldy #$0002
    dec a
    beq @loc_C0BA36
    ldy #$0082
@loc_C0BA36:
    lda #$20
    sta f:actors+10,x
    rep #$20
    .a16
    tya
    sta f:actors+6
    sta f:actors+518
    sta f:actors+1030
    rts
@loc_C0BA4C:
    lsr z:$4E
    .a8
    cmp #$0B
    bcs loc_C0BA8B
    jsr sub_C0BAD5
    xba
    pha
    lda #$82
    sta f:actors+7
    sta f:actors+519
    sta f:actors+1031
    lda #$00
    sta f:actors+6
    sta f:actors+518
    sta f:actors+1030
    lda #$10
    sta f:actors+10,x
    lda z:$E0
    and #$E0
    ora #$1F
    sta z:$E0
    phx
    jsr sub_C08B16
    plx
    pla
    brl sub_C0BB32

sub_C0BA8A:
    rts

loc_C0BA8B:
    sta z:$E1
    pha
    .a8
    lda #$18
    sta f:actors+10,x
    lda z:$E0
    and #$E0
    ora #$1F
    sta z:$E0
    pla
    .i16
    ldy #$8200
    cmp #$0B
    beq @loc_C0BAC3
    ldy #$0200
    cmp #$0C
    beq @loc_C0BAC3
    ldy #$0282
    cmp #$0D
    beq @loc_C0BAC3
    ldy #$8202
    cmp #$0E
    beq @loc_C0BAC3
    ldy #$0202
    cmp #$0F
    beq @loc_C0BAC3
    ldy #$8282
@loc_C0BAC3:
    rep #$20
    .a16
    tya
    sta f:actors+6
    sta f:actors+518
    sta f:actors+1030
    jmp sub_C08B09

sub_C0BAD5:
    .a8
    cmp #$05
    beq @loc_C0BB0C
    cmp #$06
    beq @loc_C0BB05
    cmp #$07
    beq @loc_C0BAFE
    cmp #$08
    beq @loc_C0BAF7
    cmp #$09
    beq @loc_C0BAF0
    lda #$01
    xba
    lda #$EC
    bra sub_C0BB11
@loc_C0BAF0:
    lda #$00
    xba
    lda #$EB
    bra sub_C0BB11
@loc_C0BAF7:
    lda #$03
    xba
    lda #$EB
    bra sub_C0BB11
@loc_C0BAFE:
    lda #$02
    xba
    lda #$EA
    bra sub_C0BB11
@loc_C0BB05:
    lda #$01
    xba
    lda #$E9
    bra sub_C0BB11
@loc_C0BB0C:
    lda #$00
    xba
    lda #$E8

sub_C0BB11:
    sta z:$95
    lda f:actors+32,x
    .a8
    and #$F0
    sta a:$0118
    lsr a
    lsr a
    lsr a
    lsr a
    ora a:$0118
    sta a:$0119
    rts

sub_C0BB27:
    pha
    lda f:actors+44,x
    .a8
    cmp #$01
    pla
    bcs sub_C0BB11
    rts

sub_C0BB32:
    phb
    pha
    .a8
    lda #$7E
    pha
    plb
    lda #$7F
    sta z:$02
    lda #$41
    sta z:$82
    lda a:$E00B,x
    .i16
    ldy #$0000
    asl a
    bcc @loc_C0BB50
    lda #$C0
    sta z:$82
    ldy #$4000
@loc_C0BB50:
    sty z:$00
    rep #$20
    .a16
    lda a:$E002,x
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$04
    lda a:$E004,x
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:$04
    clc
    adc z:$00
    sec
    sbc #$0080
    sta z:$00
    sep #$20
    .a8
    pla
    beq @loc_C0BBA3
    dec a
    beq @loc_C0BB98
    dec a
    beq @loc_C0BB81
    ldy z:$00
    dey
    sty z:$00
@loc_C0BB81:
    ldy #$0001
    lda #$B2
    sta [$00]
    lda #$B6
    sta [$00],y
    ldy #$0080
    lda #$B3
    sta [$00],y
    iny
    lda #$B7
    bra @loc_C0BBAC
@loc_C0BB98:
    lda #$B6
    sta [$00]
    ldy #$0080
    lda #$B7
    bra @loc_C0BBAC
@loc_C0BBA3:
    lda #$B2
    sta [$00]
    ldy #$0080
    lda #$B3
@loc_C0BBAC:
    sta [$00],y
    lda z:$82
    asl a
    rep #$20
    .a16
    lda a:$E004,x
    bcc @loc_C0BBC1
    sec
    sbc z:$AE
    bcs @loc_C0BBC8
    adc z:$C6
    bra @loc_C0BBC8
@loc_C0BBC1:
    sec
    sbc z:$AA
    bcs @loc_C0BBC8
    adc z:$C2
@loc_C0BBC8:
    sep #$20
    .a8
    sec
    sbc #$02
    sta z:$83
    plb
    rts

sub_C0BBD1:
    rep #$20
    .a16
    lda #$0000
    sta f:actors+6
    sta f:actors+518
    sta f:actors+1030
    sta f:actors+8,x
    sep #$20
    .a8
    lda z:$D0
    bne @loc_C0BBEE
    stx z:$D4
@loc_C0BBEE:
    jsl sub_C1CCF5
    sep #$20
    lda #$A0
    sta z:$E0
    lda #$40
    sta z:$FF
    lda #$80
    sta z:$E8
    rts

sub_C0BC01:
    jsr sub_C08B09
    sep #$20
    .a8
    lda #$81
    sta z:$FF
    rtl

sub_C0BC0B:
    jsr sub_C0BC85
    jsr sub_C0C481
    jsr sub_C0C9EA
    jsl sub_C2AA5C
    jsl Map_SetBgRegistersFar
    jsl sub_C2A6C5
    jsl Party_InitForMap
    jsr sub_C0DCDC
    jsl Hud_RebuildFar
    jsr sub_C0E355
    rep #$10
    .i16
    ldx #$0200
    stx a:$0120
    ldx #$0F00
    ldy #$0101
    jsr sub_C08B30
    jsl sub_C1F29C
    sep #$20
    .a8
    stz a:dialogueRequests
    sep #$30
    .i8
    lda #$0F
    trb z:$E3
    lda z:$B0
    sta a:BG1HOFS
    stz a:BG1HOFS
    lda z:$B2
    sta a:BG1VOFS
    stz a:BG1VOFS
    lda z:$E8
    and #$03
    sta z:$52
    lda #$B8
    sta a:HTIMEL
    stz a:HTIMEH
    lda #$C4
    sta a:VTIMEL
    stz a:VTIMEH
    lda a:lastDoor
    ora a:lastDoor+1
    bne @loc_C0BC80
    jsl sub_C2CEC1
@loc_C0BC80:
    jsl sub_C00060
    rts

sub_C0BC85:
    sep #$30
    .a8
    .i8
    ldx #$07
@loc_C0BC89:
    lda a:$BC93,x
    sta a:nmiVector,x
    dex
    bpl @loc_C0BC89
    rts

sub_C0BC93:
    jml sub_C0C0A8

sub_C0BC97:
    jml sub_C0C1CF

sub_C0BC9B:
    sep #$30
    .a8
    .i8
    ldx #$CE
    rep #$20
    .a16
    lda #$0000
@loc_C0BCA4:
    sta z:$00,x
    dex
    dex
    bne @loc_C0BCA4
    rts

sub_C0BCAB:
    rep #$30
    .a16
    .i16
    ldx z:$7C
    lda #$E0FF
@loc_C0BCB2:
    cpx a:$0120
    bcs @loc_C0BCC3
    sta a:oamBuffer,x
    inx
    inx
    inx
    inx
    cpx #$01FC
    bcc @loc_C0BCB2
@loc_C0BCC3:
    sta a:oamBuffer,x
    lda z:$7C
    sta a:$0120
    rts

sub_C0BCCC:
    rep #$30
    .a16
    .i16
    lda #$0001
    sta z:$59
    stz z:$5A
    stz z:$7C
    stz z:$7D
    ldx #$0200
@loc_C0BCDC:
    stz a:oamBuffer,x
    inx
    inx
    cpx #$0220
    bcc @loc_C0BCDC
    sep #$20
    .a8
    lda f:eventFlags+247
    beq @loc_C0BCF2
    jsl Fx_UpdateFieldEffectFar
@loc_C0BCF2:
    rts

sub_C0BCF3:
    sep #$20
    .a8
    rep #$10
    .i16
    stz z:$00
    stz z:$02
    stz z:$04
    phb
    lda #$7E
    pha
    plb
    lda a:controllerCharMask,y
    lsr a
    bcs @loc_C0BD23
    lsr a
    bcs @loc_C0BD17
    lda #$00
    sta z:$01
    lda #$02
    sta z:$03
    lda #$04
    bra @loc_C0BD2D
@loc_C0BD17:
    lda #$04
    sta z:$01
    lda #$00
    sta z:$03
    lda #$02
    bra @loc_C0BD2D
@loc_C0BD23:
    lda #$02
    sta z:$01
    lda #$04
    sta z:$03
    lda #$00
@loc_C0BD2D:
    sta z:$05
    ldx z:$00
    jsr sub_C0BD3D
    bcs @loc_C0BD3B
    ldx z:$02
    jsr sub_C0BD3D
@loc_C0BD3B:
    plb
    rts

sub_C0BD3D:
    lda a:$E000,x
    beq loc_C0BD8F
    bmi loc_C0BD8F
    rep #$20
    .a16
    lda a:$E190,x
    and #$C160
    sep #$20
    .a8
    bne loc_C0BD8F
    lda a:$E02C,x
    ora a:$E08C,x
    bne loc_C0BD8F
    stx z:$00
    lda z:$01
    bne @loc_C0BD5F
    inc a
@loc_C0BD5F:
    sta a:controllerCharMask,y
    tya
    inc a
    cmp #$03
    bne @loc_C0BD6A
    lda #$04
@loc_C0BD6A:
    sta a:$E02C,x
    lda #$00
    sta a:$E013,x
    ldx z:$04
    stz a:$E02C,x
    lda a:$E08C,x
    stz a:$E08C,x

loc_C0BD7D:
    bne @loc_C0BD84
    jsr sub_C0BDB0
    sep #$20
    .a8
@loc_C0BD84:
    phb
    lda #$00
    pha
    plb
    jsr sub_C0BF38
    plb
    sec
    rts

loc_C0BD8F:
    clc
    rts

sub_C0BD91:
    rep #$10
    .i16
    ldx #$0000
    bra loc_C0BDA4

sub_C0BD98:
    rep #$10
    .i16
    ldx #$0200
    bra loc_C0BDA4

sub_C0BD9F:
    rep #$10
    .i16
    ldx #$0400

loc_C0BDA4:
    sep #$20
    .a8
    lda #$00
    sta f:actors+44,x
    sta f:actors+140,x

sub_C0BDB0:
    sep #$20
    .a8
    lda f:actors+384,x
    jsl Ai_StartFar
    rts

sub_C0BDBB:
    phb
    .a8
    lda #$00
    pha
    plb
    jsr sub_C0BDC5
    plb
    rtl

sub_C0BDC5:
    lda z:$D9,x
    bpl loc_C0BDCA

loc_C0BDC9:
    rts

loc_C0BDCA:
    jsr sub_C0BDD0
    brl sub_C0BF38

sub_C0BDD0:
    beq @loc_C0BDF0
    stx z:$00
    dec a
    .a8
    cmp #$03
    bne @loc_C0BDDB
    lda #$04
@loc_C0BDDB:
    asl a
    xba
    lda #$00
    rep #$10
    .i16
    tax
    lda f:actors+28,x
    ora f:actors+96,x
    sep #$10
    .i8
    bne loc_C0BDC9
    ldx z:$00
@loc_C0BDF0:
    ldy z:$D9,x
    beq @loc_C0BE2C
    cpx #$00
    beq @loc_C0BE10
    cpx #$01
    beq @loc_C0BE06
    lda z:$D9
    bne @loc_C0BE18
    lda z:$DA
    bne @loc_C0BE18
    beq loc_C0BDC9
@loc_C0BE06:
    lda z:$D9
    bne @loc_C0BE18
    lda z:$DB
    bne @loc_C0BE18
    beq loc_C0BDC9
@loc_C0BE10:
    lda z:$DA
    bne @loc_C0BE18
    lda z:$DB
    beq loc_C0BDC9
@loc_C0BE18:
    stz z:$D9,x
    tya
    ldy #$00
    lsr a
    bcs @loc_C0BE29
    lsr a
    bcs @loc_C0BE26
    brl sub_C0BD9F
@loc_C0BE26:
    brl sub_C0BD98
@loc_C0BE29:
    brl sub_C0BD91
@loc_C0BE2C:
    txa
    inc a
    cmp #$03
    bne @loc_C0BE34
    lda #$04
@loc_C0BE34:
    sta z:$00
    phb
    lda #$7E
    pha
    plb
    lda #$00
    jsl sub_C2B59D
    bcc @loc_C0BE75
    lda #$02
    jsl sub_C2B59D
    bcc @loc_C0BE71
    lda #$04
    jsl sub_C2B59D
    bcc @loc_C0BE6D
    lda #$00
    jsl sub_C2B5C9
    bcc @loc_C0BE75
    lda #$02
    jsl sub_C2B5C9
    bcc @loc_C0BE71
    lda #$04
    jsl sub_C2B5C9
    bcc @loc_C0BE6D
    plb
    rts
@loc_C0BE6D:
    lda #$04
    bra @loc_C0BE77
@loc_C0BE71:
    lda #$02
    bra @loc_C0BE77
@loc_C0BE75:
    lda #$01
@loc_C0BE77:
    sta z:$D9,x
    cmp #$01
    bne @loc_C0BE7F
    lda #$00
@loc_C0BE7F:
    stz z:$CC,x
    xba
    phx
    lda #$00
    rep #$10
    .i16
    tax
    lda a:$E191,x
    and #$41
    bne @loc_C0BEA0
    lda a:$E190,x
    and #$60
    bne @loc_C0BEA0
    lda z:$00
    sta a:$E02C,x
    stz a:$E013,x
    bra @loc_C0BEA5
@loc_C0BEA0:
    lda z:$00
    sta a:$E08C,x
@loc_C0BEA5:
    sep #$10
    .i8
    plx
    plb
    rts

sub_C0BEAA:
    sep #$20
    .a8
    lda f:eventFlags
    bne @loc_C0BEC8
    lda z:$ED
    bpl @loc_C0BEC8
    and #$7F
    sta z:$ED
    lda f:actors+2178
    sta f:actors+3202
    lda #$04
    sta f:actors+3203
@loc_C0BEC8:
    lda z:$B8
    and #$03
    eor #$FF
    sec
    adc #$C0
    sta z:$4D
    lda z:$B8
    and #$04
    bne @loc_C0BEDA
@loc_C0BED9:
    rts
@loc_C0BEDA:
    lda z:$E8
    bmi @loc_C0BED9
    and #$03
    cmp #$03
    bne @loc_C0BEE5
    rts
@loc_C0BEE5:
    rep #$30
    .a16
    .i16
    lda z:$DC
    asl a
    tax
    lda f:Map_TriggerPointers,x
    tax
    lda f:Map_ScrollPresets,x
    and #$0FFF
    jsl Event_TriggerFar
    rts

sub_C0BEFC:
    sep #$20
    .a8
    phx
    phy
    plx
    phx
    lda f:actors+28,x
    ora f:actors+96,x
    beq @loc_C0BF0F
    plx
    ply
    rts
@loc_C0BF0F:
    stx z:$D4
    lda #$01
    tsb z:$EC
@loc_C0BF15:
    bit z:$EC
    bne @loc_C0BF15
    clc
    jsr sub_C0BFA2
    jsr sub_C0E32C
    rep #$10
    .i16
    ply
    plx
    jsl sub_C1CB38
    jsr sub_C0E355
    sep #$20
    lda #$04
    bit z:$E8
    bne @loc_C0BF37
    sec
    brl sub_C0BFA2
@loc_C0BF37:
    rts

sub_C0BF38:
    sep #$20
    .a8
    lda f:eventFlags
    bne @loc_C0BF41
    rts
@loc_C0BF41:
    rep #$10
    .i16
    lda #$02
    sta z:$EC
@loc_C0BF47:
    bit z:$EC
    bne @loc_C0BF47
    stz a:VMAIN
    lda #$5B
    xba
    lda a:hudCharacters+5
    beq @loc_C0BF5C
    ldx #$0000
    jsr sub_C0BF73
@loc_C0BF5C:
    lda a:hudCharacters+21
    beq @loc_C0BF67
    ldx #$0200
    jsr sub_C0BF73
@loc_C0BF67:
    lda a:hudCharacters+37
    beq @loc_C0BF72
    ldx #$0400
    jsr sub_C0BF73
@loc_C0BF72:
    rts

sub_C0BF73:
    rep #$20
    .a16
    sec
    sbc #$0021
    sta a:VMADDL
    sep #$20
    .a8
    lda f:actors+44,x
    bne @loc_C0BF8A
    lda f:actors+140,x
    beq @loc_C0BF9C
@loc_C0BF8A:
    lsr a
    bcs @loc_C0BF94
    lsr a
    bcs @loc_C0BF98
    lda #$23
    bra @loc_C0BF9E
@loc_C0BF94:
    lda #$21
    bra @loc_C0BF9E
@loc_C0BF98:
    lda #$22
    bra @loc_C0BF9E
@loc_C0BF9C:
    lda #$16
@loc_C0BF9E:
    sta a:VMDATAL
    rts

sub_C0BFA2:
    sep #$20
    .a8
    bcs @loc_C0C024
    lda f:actors+34,x
    sta z:$1F
    lda f:actors
    beq @loc_C0BFC4
    bmi @loc_C0BFC4
    lda f:actors+44
    bne @loc_C0BFC4
    lda f:actors+34
    cmp z:$1F
    bcs @loc_C0BFC4
    sta z:$1F
@loc_C0BFC4:
    lda f:actors+512
    beq @loc_C0BFDC
    bmi @loc_C0BFDC
    lda f:actors+556
    bne @loc_C0BFDC
    lda f:actors+546
    cmp z:$1F
    bcs @loc_C0BFDC
    sta z:$1F
@loc_C0BFDC:
    lda f:actors+1024
    beq @loc_C0BFF4
    bmi @loc_C0BFF4
    lda f:actors+1068
    bne @loc_C0BFF4
    lda f:actors+1058
    cmp z:$1F
    bcs @loc_C0BFF4
    sta z:$1F
@loc_C0BFF4:
    lda z:$1F
    cmp #$64
    bcc @loc_C0C000
    lda #$00
    sta z:$1F
    clc
    rts
@loc_C0C000:
    lda #$64
    sec
    sbc z:$1F
    cmp #$1C
    bcc @loc_C0C00B
    lda #$1C
@loc_C0C00B:
    sta z:$1F
    cmp #$0F
    bcs @loc_C0C015
    ora #$80
    bra sub_C0C037
@loc_C0C015:
    lda #$8E
    jsr sub_C0C037
    lda z:$1F
    sec
    sbc #$0E
    ora #$80
    brl sub_C0C037
@loc_C0C024:
    lda z:$1F
    bne @loc_C0C029
    rts
@loc_C0C029:
    cmp #$0F
    bcc sub_C0C037
    lda #$0E
    jsr sub_C0C037
    lda z:$1F
    sec
    sbc #$0E

sub_C0C037:
    sta z:$86
    stz z:$84
    jsr sub_C0D1F9
    jsr sub_C0C59F
    jsr sub_C0BCCC
    jsr sub_C0E38E
    jsr sub_C0BCAB
    jsr sub_C0BCCC
    sep #$20
    .a8
    lda #$01
    sta z:$EC
@loc_C0C053:
    bit z:$EC
    bne @loc_C0C053
    sec
    rts

sub_C0C059:
    sep #$20
    .a8
    lda a:lastDoor+1
    eor #$80
    bne @loc_C0C069
    lda a:lastDoor
    cmp #$FF
    beq @loc_C0C06A
@loc_C0C069:
    rts
@loc_C0C06A:
    jsl Party_WrapX
    sep #$20
    lda #$80
    sta z:$1F
@loc_C0C074:
    lda #$88
    sta z:$84
    stz z:$86
    jsr sub_C0D1F9
    jsr sub_C0C59F
    jsr sub_C0BCCC
    jsr sub_C0E38E
    jsr sub_C0BCAB
    sep #$20
    lda #$08
    sta f:actors+15
    sta f:actors+527
    sta f:actors+1039
    lda #$01
    sta z:$EC
@loc_C0C09D:
    bit z:$EC
    bne @loc_C0C09D
    dec z:$1F
    bne @loc_C0C074
    sep #$30
    .i8
    rts

sub_C0C0A8:
    rep #$30
    .a16
    .i16
    pha
    phx
    phy
    phd
    phb
    lda #$0000
    tcd
    sep #$20
    .a8
    pha
    plb
    lda a:RDNMI
    lda #$8F
    sta a:INIDISP
    stz a:HDMAEN
    lda z:$29
    bit #$04
    beq @loc_C0C0D0
    sta a:BGMODE
    lda z:$21
    sta a:TM
@loc_C0C0D0:
    lda a:dialogueRequests
    bit #$20
    bne @loc_C0C0F0
    lda a:lastDoor
    ora a:lastDoor+1
    beq @loc_C0C0EA
    lda #$03
    trb z:$2C
    beq @loc_C0C0EA
    jsr sub_C0C42C
    bra @loc_C0C0F0
@loc_C0C0EA:
    lda z:$EC
    bit #$05
    beq @loc_C0C118
@loc_C0C0F0:
    lda #$00
    sta a:CGADD
    ldx #$0600
    lda z:$2A
    beq @loc_C0C0FF
    ldx #$BE00
@loc_C0C0FF:
    stx a:A1TL7
    ldx #$2200
    stx a:DMAP7
    lda #$7E
    sta a:A1B7
    ldx #$0200
    stx a:DASL7
    lda #$80
    sta a:MDMAEN
@loc_C0C118:
    lda #$09
    bit z:$EC
    beq @loc_C0C13E
    ldx #$0000
    stx a:OAMADDL
    ldx #$0800
    stx a:A1TL7
    ldx #$0400
    stx a:DMAP7
    stz a:A1B7
    ldx #$0220
    stx a:DASL7
    lda #$80
    sta a:MDMAEN
@loc_C0C13E:
    lda #$01
    bit z:$EC
    beq @loc_C0C155
    rep #$20
    .a16
    inc z:$F4
    jsr sub_C0C692
    jsr sub_C0C238
    jsl sub_C1950D
    jsr sub_C0C170
@loc_C0C155:
    jsr sub_C0C1E7
    sep #$20
    .a8
    lda z:$2C
    sta a:HDMAEN
    lda z:$E6
    sta a:INIDISP
    lda #$FF
    trb z:$EC
    rep #$30
    .a16
    plb
    pld
    ply
    plx
    pla
    rti

sub_C0C170:
    sep #$20
    .a8
    lda z:$5E
    and #$02
    eor z:$B0
    sta a:BG1HOFS
    lda z:$B1
    sta a:BG1HOFS
    lda z:$5F
    and #$02
    eor z:$B2
    sta a:BG1VOFS
    lda z:$B3
    sta a:BG1VOFS
    lda z:$B9
    bne @loc_C0C1A0
    lda z:$B4
    sta a:BG2HOFS
    lda z:$B5
    sta a:BG2HOFS
    lda z:$B6
    bra @loc_C0C1B6
@loc_C0C1A0:
    lda z:$5E
    and #$04
    lsr a
    eor z:$B4
    sta a:BG2HOFS
    lda z:$B5
    sta a:BG2HOFS
    lda z:$5F
    and #$04
    lsr a
    eor z:$B6
@loc_C0C1B6:
    sta a:BG2VOFS
    stz a:BG2VOFS
    lda z:$3E
    sta a:BG3HOFS
    lda z:$3F
    sta a:BG3HOFS
    lda z:$40
    sta a:BG3VOFS
    stz a:BG3VOFS
    rts

sub_C0C1CF:
    sep #$20
    .a8
    phb
    pha
    lda #$00
    pha
    plb
    lda a:TIMEUP
    lda #$09
    sta a:BGMODE
    lda #$14
    sta a:TM
    pla
    plb
    rti

sub_C0C1E7:
    sep #$20
    .a8
    lda #$04
    bit a:dialogueRequests
    beq @loc_C0C1F4
    jsl Stub_Dialogue_UploadVram
@loc_C0C1F4:
    sep #$20
    lda a:dialogueRequests
    and #$20
    bne @loc_C0C1FE
@loc_C0C1FD:
    rts
@loc_C0C1FE:
    lda z:$2C
    and #$03
    bne @loc_C0C1FD
    rep #$20
    .a16
    lda a:lastDoor
    beq @loc_C0C1FD
    lda #$05D0
    sta a:A1TL1
    lda #$05DB
    sta a:A1TL0
    sta a:A2AL0
    lda #$2242
    sta a:DMAP1
    lda #$2100
    sta a:DMAP0
    sep #$20
    .a8
    stz a:A1B0
    stz a:A1B1
    lda #$7E
    sta a:DASB1
    lda #$03
    tsb z:$2C
    rts

sub_C0C238:
    rep #$10
    .i16
    sep #$20
    .a8
    lda #$5B
    xba
    stz a:VMAIN
    lda a:hudCharacters+5
    beq @loc_C0C275
    tax
    stx a:VMADDL
    lda a:hudCharacters+6
    sta a:VMDATAL
    lda a:hudCharacters+7
    sta a:VMDATAL
    lda a:hudCharacters
    sta a:VMDATAL
    lda a:hudCharacters+1
    sta a:VMDATAL
    lda a:hudCharacters+2
    sta a:VMDATAL
    lda a:hudCharacters+3
    sta a:VMDATAL
    lda a:hudCharacters+4
    sta a:VMDATAL
@loc_C0C275:
    lda a:hudCharacters+21
    beq @loc_C0C2A8
    tax
    stx a:VMADDL
    lda a:hudCharacters+22
    sta a:VMDATAL
    lda a:hudCharacters+23
    sta a:VMDATAL
    lda a:hudCharacters+16
    sta a:VMDATAL
    lda a:hudCharacters+17
    sta a:VMDATAL
    lda a:hudCharacters+18
    sta a:VMDATAL
    lda a:hudCharacters+19
    sta a:VMDATAL
    lda a:hudCharacters+20
    sta a:VMDATAL
@loc_C0C2A8:
    lda a:hudCharacters+37
    beq @loc_C0C2DB
    tax
    stx a:VMADDL
    lda a:hudCharacters+38
    sta a:VMDATAL
    lda a:hudCharacters+39
    sta a:VMDATAL
    lda a:hudCharacters+32
    sta a:VMDATAL
    lda a:hudCharacters+33
    sta a:VMDATAL
    lda a:hudCharacters+34
    sta a:VMDATAL
    lda a:hudCharacters+35
    sta a:VMDATAL
    lda a:hudCharacters+36
    sta a:VMDATAL
@loc_C0C2DB:
    lda z:$52
    beq @loc_C0C304
    lda #$81
    sta a:VMAIN
    ldx #$1801
    stx a:DMAP7
    lda #$7F
    sta a:A1B7
    ldx #$FF00
    stx a:A1TL7
    ldx z:$74
    stx a:VMADDL
    lda #$18
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
@loc_C0C304:
    sep #$30
    .i8
    lda z:$90
    bpl @loc_C0C337
    and #$7F
    sta z:$90
    rep #$20
    .a16
    ldx #$80
    stx a:VMAIN
    lda z:$92
    beq @loc_C0C337
    sta a:A1TL7
    ldx #$DC
    stx a:A1B7
    lda z:$96
    sta a:VMADDL
    lda #$0080
    sta a:DASL7
    lda #$1801
    sta a:DMAP7
    ldx #$80
    stx a:MDMAEN
@loc_C0C337:
    sep #$30
    .a8
    lda z:$9A
    bmi @loc_C0C33E
    rts
@loc_C0C33E:
    and #$0F
    sta z:$9A
    tay
    lda #$01
    sta a:DMAP7
    lda #$18
    sta a:BBAD7
    lda #$7F
    sta a:A1B7
    lda #$80
    sta a:VMAIN
    ldx #$00
@loc_C0C359:
    lda f:$7F8200,x
    bne @loc_C0C368
@loc_C0C35F:
    txa
    clc
    adc #$10
    tax
    dey
    bne @loc_C0C359
    rts
@loc_C0C368:
    lda f:$7F8201,x
    cmp #$08
    bcs @loc_C0C3C1
    cmp #$02
    bcc @loc_C0C39A
    cmp #$04
    bcs @loc_C0C39A
    rep #$20
    .a16
    lda f:$7F8300,x
    sta a:VMADDL
    lda f:$7F8302,x
    sta a:VMDATAL
    lda f:$7F8304,x
    sta a:VMADDL
    lda f:$7F8306,x
    sta a:VMDATAL
    sep #$20
    .a8
    bra @loc_C0C35F
@loc_C0C39A:
    cmp #$04
    beq @loc_C0C3CD
    cmp #$05
    beq @loc_C0C3CD
    rep #$20
    .a16
    lda f:$7F820C,x
    sta a:VMADDL
    lda f:$7F820A,x
    sta a:A1TL7
    lda #$0020
    sta a:DASL7
    sep #$20
    .a8
    lda #$80
    sta a:MDMAEN
    bra @loc_C0C35F
@loc_C0C3C1:
    cmp #$0A
    beq @loc_C0C3ED
    cmp #$0B
    beq @loc_C0C3ED
    cmp #$0D
    beq @loc_C0C3ED
@loc_C0C3CD:
    rep #$20
    .a16
    lda f:$7F820A,x
    sta a:A1TL7
    lda f:$7F820C,x
    sta a:VMADDL
    lda #$0040
    sta a:DASL7
    sep #$20
    .a8
    lda #$80
    sta a:MDMAEN
    jmp @loc_C0C35F
@loc_C0C3ED:
    rep #$20
    .a16
    lda f:$7F8300,x
    sta a:VMADDL
    lda f:$7F8302,x
    sta a:VMDATAL
    lda f:$7F8304,x
    sta a:VMADDL
    lda f:$7F8306,x
    sta a:VMDATAL
    lda f:$7F8308,x
    sta a:VMADDL
    lda f:$7F830A,x
    sta a:VMDATAL
    lda f:$7F830C,x
    sta a:VMADDL
    lda f:$7F830E,x
    sta a:VMDATAL
    sep #$20
    .a8
    jmp @loc_C0C35F

sub_C0C42C:
    phb
    .a8
    lda #$7E
    pha
    plb
    ldx a:$DE02
    stx a:bgPaletteShadow+2
    ldx a:$DE04
    stx a:bgPaletteShadow+4
    ldx a:$DE06
    stx a:bgPaletteShadow+6
    ldx a:$DE08
    stx a:bgPaletteShadow+8
    ldx a:$DE0A
    stx a:bgPaletteShadow+10
    ldx a:$DE0C
    stx a:bgPaletteShadow+12
    ldx a:$DE0E
    stx a:bgPaletteShadow+14
    plb
    rts

sub_C0C45D:
    rts

sub_C0C45E:
    rep #$30
    .a16
    .i16
    lda z:$DC
    asl a
    tax
    lda f:Map_ObjectPointers,x
    sta z:$1D
    sep #$30
    .a8
    .i8
    lda #$C8
    sta z:$1F
    ldy #$01
    lda [$1D],y
    sta z:$1B
    ldy #$00
    lda [$1D],y
    sta z:$1C
    jsl Map_LoadTileGraphics
    rtl

sub_C0C481:
    rep #$30
    .a16
    .i16
    lda z:$DC
    asl a
    tax
    lda f:Map_ObjectPointers,x
    sta z:$1D
    lda f:data_C87002,x
    pha
    sep #$30
    .a8
    .i8
    lda #$C8
    sta z:$1F
    ldy #$03
    lda [$1D],y
    sta z:$B8
    ldy #$01
    lda [$1D],y
    sta z:$1B
    ldy #$00
    lda [$1D],y
    sta z:$1C
    jsl Map_LoadTileGraphics
    jsl sub_C1B0EC
    jsl sub_C1B17E
    sep #$30
    ldy #$01
    lda [$1D],y
    sta z:$1C
    jsl sub_C2BC7E
    sep #$30
    ldy #$02
    lda [$1D],y
    sta z:$1C
    jsl sub_C2A000
    sep #$30
    ldy #$03
    lda [$1D],y
    jsr sub_C0C45D
    sep #$30
    ldy #$04
    lda [$1D],y
    jsl sub_C2AB03
    sep #$30
    ldy #$05
    lda [$1D],y
    sta z:$30
    and #$C0
    cmp #$40
    bne @loc_C0C4F3
    lda #$08
    sta z:$99
@loc_C0C4F3:
    sep #$30
    ldy #$06
    lda [$1D],y
    sta z:$94
    sep #$30
    ldy #$07
    lda [$1D],y
    jsr sub_C0C524
    rep #$20
    .a16
    lda z:$1D
    clc
    adc #$0008
    sta f:actors+2050
    lda z:$1F
    sta f:actors+2052
    pla
    sec
    sbc f:actors+2050
    lsr a
    lsr a
    lsr a
    sta f:actors+2048
    rts
