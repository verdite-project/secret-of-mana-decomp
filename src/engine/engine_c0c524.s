; engine/engine_c0c524.s
; C0:C524-C0:D1FE  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export sub_C0C524, sub_C0C59F, sub_C0C692, sub_C0C9E6, sub_C0C9EA, sub_C0CAFF, sub_C0CB8C
.export sub_C0D1F9

sub_C0C524:
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    pha
    cmp #$FF
    lda #$00
    ror a
    sta z:$ED
    pla
    rep #$30
    .a16
    .i16
    and #$007F
    asl a
    asl a
    tax
    lda f:Map_NpcPaletteSets,x
    ldy #$0082
    jsr sub_C0C568
    lda f:data_C82E01,x
    ldy #$00A2
    jsr sub_C0C568
    lda f:data_C82E02,x
    ldy #$00C2
    jsr sub_C0C568
    lda f:data_C82E03,x
    ldy #$00E2
    jsr sub_C0C568
    plb
    rts

sub_C0C568:
    phx
    sep #$20
    .a8
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    lda #$0F
    sta z:$00
    stz z:$01
    rep #$20
    .a16
    lda z:$98
    beq @loc_C0C586
    tya
    eor #$0080
    tay
@loc_C0C586:
    lda f:RDMPYL
    tax
@loc_C0C58B:
    lda f:data_C81000,x
    sta a:spritePaletteShadow,y
    sta a:$DF00,y
    iny
    iny
    inx
    inx
    dec z:$00
    bne @loc_C0C58B
    plx
    rts

sub_C0C59F:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx #$00
    txy
    lda z:$88
    bne @loc_C0C5BA
    lda z:$A8
    and #$FFF0
    beq @loc_C0C5D6
    sta z:$88
    cmp #$0010
    beq @loc_C0C5D5
    bne @loc_C0C5D4
@loc_C0C5BA:
    lda z:$A8
    and #$FFF0
    bne @loc_C0C5CC
    lda z:$88
    stz z:$88
    cmp #$0010
    beq @loc_C0C5D4
    bne @loc_C0C5D5
@loc_C0C5CC:
    cmp z:$88
    beq @loc_C0C5D6
    sta z:$88
    bpl @loc_C0C5D5
@loc_C0C5D4:
    inx
@loc_C0C5D5:
    inx
@loc_C0C5D6:
    lda z:$8A
    bne @loc_C0C5EA
    lda z:$AA
    and #$FFF0
    beq @loc_C0C606
    sta z:$8A
    cmp #$0010
    beq @loc_C0C605
    bne @loc_C0C604
@loc_C0C5EA:
    lda z:$AA
    and #$FFF0
    bne @loc_C0C5FC
    lda z:$8A
    stz z:$8A
    cmp #$0010
    beq @loc_C0C604
    bne @loc_C0C605
@loc_C0C5FC:
    cmp z:$8A
    beq @loc_C0C606
    sta z:$8A
    bpl @loc_C0C605
@loc_C0C604:
    iny
@loc_C0C605:
    iny
@loc_C0C606:
    stx z:$2F
    sty z:$2E
    ldx z:$B9
    beq @loc_C0C68C
    ldx #$00
    txy
    lda z:$8C
    bne @loc_C0C625
    lda z:$AC
    and #$FFF0
    beq @loc_C0C641
    sta z:$8C
    cmp #$0010
    beq @loc_C0C640
    bne @loc_C0C63F
@loc_C0C625:
    lda z:$AC
    and #$FFF0
    bne @loc_C0C637
    lda z:$8C
    stz z:$8C
    cmp #$0010
    beq @loc_C0C63F
    bne @loc_C0C640
@loc_C0C637:
    cmp z:$8C
    beq @loc_C0C641
    sta z:$8C
    bpl @loc_C0C640
@loc_C0C63F:
    inx
@loc_C0C640:
    inx
@loc_C0C641:
    lda z:$8E
    bne @loc_C0C655
    lda z:$AE
    and #$FFF0
    beq @loc_C0C671
    sta z:$8E
    cmp #$0010
    beq @loc_C0C670
    bne @loc_C0C66F
@loc_C0C655:
    lda z:$AE
    and #$FFF0
    bne @loc_C0C667
    lda z:$8E
    stz z:$8E
    cmp #$0010
    beq @loc_C0C66F
    bne @loc_C0C670
@loc_C0C667:
    cmp z:$8E
    beq @loc_C0C671
    sta z:$8E
    bpl @loc_C0C670
@loc_C0C66F:
    iny
@loc_C0C670:
    iny
@loc_C0C671:
    sep #$20
    .a8
    lda z:$29
    bit #$04
    beq @loc_C0C67E
    stz z:$2F
    stz z:$2E
    rts
@loc_C0C67E:
    txa
    asl a
    asl a
    ora z:$2F
    sta z:$2F
    tya
    asl a
    asl a
    ora z:$2E
    sta z:$2E
@loc_C0C68C:
    jsr sub_C0C7C3
    jmp sub_C0C8EF

sub_C0C692:
    sep #$20
    .a8
    rep #$10
    .i16
    stz a:DASH7
    lda #$7F
    sta a:A1B7
    ldx #$1801
    stx a:DMAP7
    lda #$81
    sta a:VMAIN
    lda z:$2F
    bpl @loc_C0C6D2
    ldx #$D200
    stx a:A1TL7
    ldx z:$78
    stx a:VMADDL
    lda #$40
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    ldx z:$78
    inx
    stx a:VMADDL
    lda #$40
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
@loc_C0C6D2:
    bit z:$2F
    bvc @loc_C0C6FB
    ldx #$D280
    stx a:A1TL7
    ldx z:$A6
    stx a:VMADDL
    lda #$40
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    ldx z:$A6
    inx
    stx a:VMADDL
    lda #$40
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
@loc_C0C6FB:
    stz z:$2F
    lda #$80
    sta a:VMAIN
    lda z:$2E
    bpl @loc_C0C761
    ldx #$D000
    stx a:A1TL7
    ldx z:$76
    stx a:VMADDL
    lda z:$6C
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    rep #$20
    .a16
    lda z:$76
    ora #$0020
    sta z:$76
    eor #$0420
    and #$FFE0
    sta a:VMADDL
    sep #$20
    .a8
    lda z:$6D
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    ldx z:$76
    stx a:VMADDL
    lda z:$6C
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    lda z:$6D
    sta a:DASL7
    rep #$20
    .a16
    lda z:$76
    eor #$0400
    and #$FFE0
    sta a:VMADDL
    sep #$20
    .a8
    lda #$80
    sta a:MDMAEN
@loc_C0C761:
    bit z:$2E
    bvc @loc_C0C7C0
    ldx #$D100
    stx a:A1TL7
    ldx z:$A4
    stx a:VMADDL
    lda z:$6E
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    rep #$20
    .a16
    lda z:$A4
    ora #$0020
    sta z:$A4
    eor #$0420
    and #$FFE0
    sta a:VMADDL
    sep #$20
    .a8
    lda z:$6F
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    ldx z:$A4
    stx a:VMADDL
    lda z:$6E
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    lda z:$6F
    sta a:DASL7
    rep #$20
    .a16
    lda z:$A4
    eor #$0400
    and #$FFE0
    sta a:VMADDL
    sep #$20
    .a8
    lda #$80
    sta a:MDMAEN
@loc_C0C7C0:
    stz z:$2E
    rts

sub_C0C7C3:
    sep #$30
    .a8
    .i8
    lda z:$2E
    beq loc_C0C7CE
    cmp #$C0
    bcc loc_C0C7D5

loc_C0C7CD:
    rts

loc_C0C7CE:
    lda z:$82
    beq loc_C0C7CD
    brl sub_C0C820

loc_C0C7D5:
    tax
    phb
    .a8
    lda #$7F
    pha
    plb
    txa
    jsr sub_C0C7E3
    sep #$20
    plb
    rts

sub_C0C7E3:
    .a8
    and #$03
    beq @loc_C0C7FE
    cmp #$02
    rep #$20
    .a16
    lda #$0000
    bcs @loc_C0C7F3
    lda #$00F0
@loc_C0C7F3:
    sta z:$00
    jsr sub_C0C859
    sep #$20
    .a8
    lda #$80
    tsb z:$2E
@loc_C0C7FE:
    sep #$30
    .i8
    lda z:$2E
    lsr a
    lsr a
    and #$03
    beq loc_C0C7CD
    cmp #$02
    rep #$20
    .a16
    lda #$0000
    bcs @loc_C0C814
    lda #$00F0
@loc_C0C814:
    sta z:$00
    jsr sub_C0D0C2
    sep #$20
    .a8
    lda #$40
    tsb z:$2E
    rts

sub_C0C820:
    phb
    .a8
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    lda z:$83
    and #$00FF
    sta z:$00
    sep #$20
    .a8
    sec
    sbc #$10
    sta z:$83
    bit z:$82
    lda z:$82
    bvc @loc_C0C841
    eor #$40
    sta z:$82
    bra @loc_C0C843
@loc_C0C841:
    stz z:$82
@loc_C0C843:
    bmi @loc_C0C84E
    lda #$80
    sta z:$2E
    jsr sub_C0C859
    bra @loc_C0C855
@loc_C0C84E:
    lda #$40
    sta z:$2E
    jsr sub_C0D0C2
@loc_C0C855:
    sep #$20
    plb
    rts

sub_C0C859:
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:$AA
    clc
    adc z:$00
    cmp z:$C2
    bcc @loc_C0C868
    sbc z:$C2
@loc_C0C868:
    and #$07F0
    asl a
    asl a
    asl a
    adc z:$C8
    sta z:$10
    lda z:$A8
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:$04
    rep #$20
    .a16
    lda z:$00
    clc
    adc z:$B2
    and #$00F0
    asl a
    asl a
    ora #$5000
    sta z:$76
    lda z:$B0
    sep #$30
    .a8
    lsr a
    lsr a
    lsr a
    and #$1E
    pha
    ora z:$76
    sta z:$76
    pla
    asl a
    adc #$04
    sta z:$6D
    sec
    sbc #$04
    eor #$3F
    inc a
    sta z:$6C
    xba
    beq @loc_C0C8B0
    lda #$04
    tsb z:$77
@loc_C0C8B0:
    ldx #$00
@loc_C0C8B2:
    sep #$30
    ldy z:$04
    tya
    inc a
    sta z:$04
    cmp z:$9C
    bcc @loc_C0C8C2
    sbc z:$9C
    sta z:$04
@loc_C0C8C2:
    lda ($10),y
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    asl a
    asl a
    tay
    lda a:$C000,y
    sta a:$D000,x
    lda a:$C004,y
    sta a:$D044,x
    inx
    inx
    lda a:$C002,y
    sta a:$D000,x
    lda a:$C006,y
    sta a:$D044,x
    inx
    inx
    cpx #$0044
    bcc @loc_C0C8B2
    rts

sub_C0C8EF:
    sep #$30
    .a8
    .i8
    lda z:$2F
    beq loc_C0C8F9
    cmp #$C0
    bcc loc_C0C8FA

loc_C0C8F9:
    rts

loc_C0C8FA:
    tax
    phb
    .a8
    lda #$7F
    pha
    plb
    txa
    jsr sub_C0C908
    sep #$20
    plb
    rts

sub_C0C908:
    .a8
    and #$03
    beq @loc_C0C923
    cmp #$02
    rep #$20
    .a16
    lda #$0000
    bcs @loc_C0C918
    lda #$0100
@loc_C0C918:
    sta z:$00
    jsr sub_C0C945
    sep #$20
    .a8
    lda #$80
    tsb z:$2F
@loc_C0C923:
    sep #$30
    .i8
    lda z:$2F
    lsr a
    lsr a
    and #$03
    beq loc_C0C8F9
    cmp #$02
    rep #$20
    .a16
    lda #$0000
    bcs @loc_C0C939
    lda #$0100
@loc_C0C939:
    sta z:$00
    jsr sub_C0D158
    sep #$20
    .a8
    lda #$40
    tsb z:$2F
    rts

sub_C0C945:
    sep #$30
    .a8
    .i8
    rep #$20
    .a16
    lda z:$AA
    and #$07F0
    sta z:$04
    asl a
    asl a
    asl a
    adc z:$C8
    sta z:$10
    lda z:$C2
    sec
    sbc z:$04
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$04
    lda z:$A8
    clc
    adc z:$00
    cmp z:$C0
    bcc @loc_C0C96D
    sbc z:$C0
@loc_C0C96D:
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$1A
    sep #$20
    .a8
    ora z:$10
    sta z:$10
    rep #$20
    .a16
    lda z:$B0
    clc
    adc z:$00
    sep #$20
    .a8
    lsr a
    lsr a
    lsr a
    and #$1E
    sta z:$78
    xba
    lsr a
    lda #$50
    bcc @loc_C0C991
    lda #$54
@loc_C0C991:
    sta z:$79
    lda #$10
    sta z:$00
    stz z:$01
    lda z:$B2
    lsr a
    lsr a
    and #$FC
    tax
    rep #$30
    .a16
    .i16
@loc_C0C9A2:
    lda ($10)
    and #$00FF
    asl a
    asl a
    asl a
    tay
    lda z:$10
    clc
    adc #$0080
    sta z:$10
    dec z:$04
    bne @loc_C0C9BD
    lda z:$C8
    ora z:$1A
    sta z:$10
@loc_C0C9BD:
    lda a:$C000,y
    sta a:$D200,x
    lda a:$C002,y
    sta a:$D240,x
    inx
    inx
    lda a:$C004,y
    sta a:$D200,x
    lda a:$C006,y
    sta a:$D240,x
    inx
    inx
    cpx #$0040
    bcc @loc_C0C9E1
    ldx #$0000
@loc_C0C9E1:
    dec z:$00
    bne @loc_C0C9A2
    rts

sub_C0C9E6:
    jsr sub_C0CA71
    rtl

sub_C0C9EA:
    sep #$20
    .a8
    stz z:$9C
    stz z:$A0
    stz z:$B9
    jsr sub_C0CB90
    jsr sub_C0D037
    rep #$20
    .a16
    sep #$10
    .i8
    lda #$0000
    sta z:$C8
    lda #$4000
    sta z:$CA
    ldx z:$E8
    bpl @loc_C0CA10
    jsl sub_C1CD17
    bra sub_C0CA71
@loc_C0CA10:
    lda z:$DE
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sec
    sbc #$0078
    bpl @loc_C0CA21
    adc z:$C0
@loc_C0CA21:
    sta z:$A8
    pha
    and #$FFF0
    sta z:$88
    pla
    ldx z:$B9
    beq @loc_C0CA3D
@loc_C0CA2E:
    cmp z:$C4
    bcc @loc_C0CA36
    sbc z:$C4
    bra @loc_C0CA2E
@loc_C0CA36:
    sta z:$AC
    and #$FFF0
    sta z:$8C
@loc_C0CA3D:
    sep #$20
    .a8
    lda z:$DF
    lsr a
    ror z:$BF
    rep #$20
    .a16
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sec
    sbc #$0068
    bpl @loc_C0CA55
    adc z:$C2
@loc_C0CA55:
    sta z:$AA
    pha
    and #$FFF0
    sta z:$8A
    pla
    ldx z:$B9
    beq sub_C0CA71
@loc_C0CA62:
    cmp z:$C6
    bcc @loc_C0CA6A
    sbc z:$C6
    bra @loc_C0CA62
@loc_C0CA6A:
    sta z:$AE
    and #$FFF0
    sta z:$8E

sub_C0CA71:
    rep #$20
    .a16
    sep #$10
    .i8
    lda z:$A8
    and #$000F
    sta z:$B0
    lda z:$AC
    and #$000F
    sta z:$B4
    lda z:$AA
    pha
    and #$000F
    sta z:$B2
    pha
    lda z:$AE
    pha
    and #$000F
    sta z:$B6
    pha
    ldx #$10
@loc_C0CA97:
    phx
    ldx #$02
    ldy z:$B9
    beq @loc_C0CAA0
    ldx #$0A
@loc_C0CAA0:
    stx z:$2E
    ldx #$00
    stx z:$2F
    jsr sub_C0C7C3
    jsr sub_C0C692
    jsr sub_C0CAC6
    sep #$10
    plx
    dex
    bne @loc_C0CA97
    rep #$20
    sep #$10
    pla
    sta z:$B6
    pla
    sta z:$AE
    pla
    sta z:$B2
    pla
    sta z:$AA
    rts

sub_C0CAC6:
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:$AA
    clc
    adc #$0010
    cmp z:$C2
    bcc @loc_C0CAD6
    sbc z:$C2
@loc_C0CAD6:
    sta z:$AA
    lda z:$B2
    clc
    adc #$0010
    sta z:$B2
    sep #$20
    .a8
    lda z:$B9
    beq @loc_C0CAFE
    rep #$20
    .a16
    lda z:$AE
    clc
    adc #$0010
    cmp z:$C6
    bcc @loc_C0CAF4
    sbc z:$C6
@loc_C0CAF4:
    sta z:$AE
    lda z:$B6
    clc
    adc #$0010
    sta z:$B6
@loc_C0CAFE:
    rts

sub_C0CAFF:
    sep #$20
    .a8
    lda #$00
    pha
    plb
    rep #$30
    .a16
    .i16
    php
    ldx #$000E
@loc_C0CB0B:
    lda z:$20,x
    sta a:$05F0,x
    dex
    dex
    bpl @loc_C0CB0B
    plp
    jsr sub_C0CB27
    rep #$30
    ldx #$000E
@loc_C0CB1D:
    lda a:$05F0,x
    sta z:$20,x
    dex
    dex
    bpl @loc_C0CB1D
    rtl

sub_C0CB27:
    sep #$20
    .a8
    bcc @loc_C0CB33
    jsr sub_C0CB90
    jsr sub_C0D037
    bra sub_C0CB43
@loc_C0CB33:
    phb
    lda #$7F
    pha
    plb
    jsr sub_C0CBC2
    rep #$20
    .a16
    stz z:$16
    jsr sub_C0CC72
    plb

sub_C0CB43:
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:$AA
    pha
    lda z:$B2
    pha
    lda z:$AE
    pha
    lda z:$B6
    pha
    ldx #$10
@loc_C0CB55:
    phx
    ldx #$02
    ldy z:$B9
    beq @loc_C0CB5E
    ldx #$0A
@loc_C0CB5E:
    stx z:$2E
    ldx #$00
    stx z:$2F
    jsr sub_C0C7C3
    sep #$20
    .a8
    lda #$02
    tsb z:$EC
@loc_C0CB6D:
    bit z:$EC
    bne @loc_C0CB6D
    jsr sub_C0C692
    jsr sub_C0CAC6
    sep #$10
    plx
    dex
    bne @loc_C0CB55
    rep #$20
    .a16
    pla
    sta z:$B6
    pla
    sta z:$AE
    pla
    sta z:$B2
    pla
    sta z:$AA
    rts

sub_C0CB8C:
    jsr sub_C0CB43
    rtl

sub_C0CB90:
    rep #$30
    .a16
    .i16
    lda z:$DC
    asl a
    tax
    lda f:Map_FramePointers,x
    sta z:$20
    lda f:data_C85002,x
    sta z:$24
    sep #$30
    .a8
    .i8
    lda #$C8
    sta z:$22
    phb
    lda #$7F
    pha
    plb
@loc_C0CBAD:
    jsr sub_C0CBD1
    rep #$30
    .a16
    .i16
    lda z:$20
    clc
    adc #$0005
    sta z:$20
    cmp z:$24
    bcc @loc_C0CBAD
    sep #$30
    .a8
    .i8
    plb
    rts

sub_C0CBC2:
    rep #$20
    .a16
    sep #$10
    .i8
    ldx #$00
    txa
@loc_C0CBC9:
    sta a:$FF00,x
    inx
    inx
    bne @loc_C0CBC9
    rts

sub_C0CBD1:
    jsr sub_C0CBC2
    sep #$30
    .a8
    .i8
    stz z:$16
    stz z:$17
    ldy #$00
    lda [$20],y
    cmp #$FE
    bcc @loc_C0CC2C
    inc z:$20
    bne @loc_C0CBE8
    inc z:$21
@loc_C0CBE8:
    cmp #$FF
    beq @loc_C0CC08
    ldy #$03
    lda [$20],y
    lsr a
    sta z:$9E
    iny
    lda [$20],y
    lsr a
    sta z:$9F
    xba
    lda z:$9E
    asl a
    rep #$20
    .a16
    lsr a
    sta z:$C8
    sep #$20
    .a8
    stz z:$13
    bra @loc_C0CC28
@loc_C0CC08:
    lda #$40
    sta z:$13
    ldy #$03
    lda [$20],y
    lsr a
    sta z:$A2
    iny
    lda [$20],y
    lsr a
    sta z:$A3
    ora #$80
    xba
    lda z:$A2
    asl a
    rep #$20
    .a16
    lsr a
    sta z:$CA
    sep #$20
    .a8
    inc z:$B9
@loc_C0CC28:
    ldy #$00
    lda [$20],y
@loc_C0CC2C:
    tax
    lda f:eventFlags,x
    sta z:$00
    iny
    lda [$20],y
    pha
    and #$0F
    sta z:$01
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$02
    lda z:$00
    cmp z:$02
    bcs @loc_C0CC49
@loc_C0CC48:
    rts
@loc_C0CC49:
    cmp z:$01
    beq @loc_C0CC4F
    bcs @loc_C0CC48
@loc_C0CC4F:
    iny
    lda z:$13
    and #$40
    sta z:$13
    lda [$20],y
    sta z:$00
    iny
    lda [$20],y
    lsr a
    ror z:$01
    asl a
    sta z:$12
    iny
    lda [$20],y
    lsr a
    rol z:$01
    rol z:$01
    lsr a
    ora z:$13
    sta z:$13
    ror z:$12

sub_C0CC72:
    rep #$20
    .a16
    lda z:$00
    and #$03FF
    .i8
    ldx #$CD
    cmp f:MapPieces_TableAndData
    bcc @loc_C0CC91
    inx
    cmp f:data_CD0002
    bcc @loc_C0CC91
    inx
    cmp f:data_CD0004
    bcc @loc_C0CC91
    ldx #$CC
@loc_C0CC91:
    stx z:$1F
    rep #$10
    .i16
    asl a
    tax
    lda f:data_CD0004,x
    sta z:$1D
    sep #$30
    .a8
    .i8
    ldy #$00
    lda [$1D],y
    lsr a
    ror z:$00
    inc a
    sta z:$14
    iny
    lda [$1D],y
    iny
    lsr a
    rol z:$00
    rol z:$00
    inc a
    sta z:$15
    lda z:$B9
    bne @loc_C0CCDF
    lda z:$9C
    bne @loc_C0CD03
    lda z:$14
    sta z:$9C
    lda z:$15
    sta z:$9D
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:$C2
    lda z:$9C
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:$C0
    sep #$20
    .a8
    bra @loc_C0CD03
@loc_C0CCDF:
    lda z:$A0
    bne @loc_C0CD03
    lda z:$14
    sta z:$A0
    lda z:$15
    sta z:$A1
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:$C6
    lda z:$A0
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:$C4
    sep #$20
    .a8
@loc_C0CD03:
    rep #$10
    .i16
    lda z:$00
    and #$03
    beq @loc_C0CD38
    ldx #$0000
@loc_C0CD0E:
    lda [$1D],y
    sta a:$FF00,x
    iny
    inx
    tya
    clc
    adc z:$1D
    sta a:$FF00,x
    inx
    lda z:$1E
    adc #$00
    sta a:$FF00,x
    inx
    lda z:$1F
    adc #$00
    sta a:$FF00,x
    inx
@loc_C0CD2D:
    lda [$1D],y
    iny
    cmp #$F8
    bcc @loc_C0CD2D
    cmp #$FF
    bne @loc_C0CD0E
@loc_C0CD38:
    rep #$20
    .a16
    tya
    clc
    adc z:$1D
    sta z:$1D
    sep #$30
    .a8
    .i8
    bcc @loc_C0CD46
    inc z:$1F
@loc_C0CD46:
    jsr sub_C0CD93
    sep #$30
    stz z:$26
@loc_C0CD4D:
    ldx z:$26
    lda a:$FF20,x
    bne @loc_C0CD55
    rts
@loc_C0CD55:
    pha
    lda a:$FF22,x
    sta z:$12
    lda a:$FF23,x
    sta z:$13
    pla
    asl a
    asl a
    tax
    lda a:$FF00,x
    pha
    and #$0F
    inc a
    sta z:$14
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    inc a
    sta z:$15
    lda a:$FF01,x
    sta z:$1D
    lda a:$FF02,x
    sta z:$1E
    lda a:$FF03,x
    sta z:$1F
    jsr sub_C0CD93
    sep #$30
    lda z:$26
    clc
    adc #$04
    sta z:$26
    bra @loc_C0CD4D

sub_C0CD92:
    rts

sub_C0CD93:
    sep #$30
    .a8
    .i8
    lda #$00
    sta z:$04
@loc_C0CD99:
    ldy z:$04
@loc_C0CD9B:
    lda [$1D]
    inc z:$1D
    bne @loc_C0CDA7
    inc z:$1E
    bne @loc_C0CDA7
    inc z:$1F
@loc_C0CDA7:
    ldy z:$04
    cmp #$C0
    bcs @loc_C0CDCC
    sta ($12),y
@loc_C0CDAF:
    iny
    sty z:$04
    cpy z:$14
    bcc @loc_C0CD9B
    tya
    sbc z:$14
    sta z:$04
    rep #$20
    .a16
    lda z:$12
    clc
    adc #$0080
    sta z:$12
    sep #$20
    .a8
    dec z:$15
    bne @loc_C0CD99
    rts
@loc_C0CDCC:
    cmp #$E0
    bcs @loc_C0CDE0
    pha
    and #$07
    tax
    pla
    lsr a
    lsr a
    lsr a
    and #$03
    inc a
    sta z:$02
    jmp @loc_C0CFF1
@loc_C0CDE0:
    bne @loc_C0CE0C
    lda [$1D]
    inc z:$1D
    bne @loc_C0CDEE
    inc z:$1E
    bne @loc_C0CDEE
    inc z:$1F
@loc_C0CDEE:
    ldy z:$04
    pha
    and #$80
    sta z:$00
    stz z:$01
    pla
    and #$7F
    tax
    rep #$20
    .a16
    lda z:$12
    sec
    sbc z:$00
    sbc #$0080
    sta z:$00
    sep #$20
    .a8
    jmp @loc_C0CF05
@loc_C0CE0C:
    cmp #$E8
    bcs @loc_C0CE22
    and #$07
    tax
    rep #$20
    .a16
    lda z:$12
    sec
    sbc #$0080
    sta z:$00
    sep #$20
    .a8
    jmp @loc_C0CF05
@loc_C0CE22:
    cmp #$F0
    bcs @loc_C0CE4C
    and #$07
    sta z:$02
    lda [$1D]
    inc z:$1D
    bne @loc_C0CE36
    inc z:$1E
    bne @loc_C0CE36
    inc z:$1F
@loc_C0CE36:
    ldy z:$04
    cmp #$80
    rol z:$02
    inc z:$02
    and #$7F
    tax
    lda z:$12
    sta z:$00
    lda z:$13
    sta z:$01
    jmp @loc_C0CF94
@loc_C0CE4C:
    bne @loc_C0CE63
    lda [$1D]
    inc z:$1D
    bne @loc_C0CE5A
    inc z:$1E
    bne @loc_C0CE5A
    inc z:$1F
@loc_C0CE5A:
    ldy z:$04
    cmp #$80
    php
    and #$7F
    bra @loc_C0CE93
@loc_C0CE63:
    cmp #$F8
    bcs @loc_C0CE6D
    and #$07
    clc
    php
    bra @loc_C0CE93
@loc_C0CE6D:
    and #$07
    pha
    asl a
    asl a
    tax
    lda a:$FF00,x
    lda z:$16
    inc z:$16
    asl a
    asl a
    tax
    lda z:$12
    clc
    adc z:$04
    sta a:$FF22,x
    lda z:$13
    sta a:$FF23,x
    pla
    ora #$80
    sta a:$FF20,x
    jmp @loc_C0CDAF
@loc_C0CE93:
    tax
    dey
    lda ($12),y
    cpy #$80
    bcc @loc_C0CEAE
    tya
    clc
    adc z:$14
    tay
    rep #$20
    .a16
    lda z:$12
    sec
    sbc #$0080
    sta z:$00
    sep #$20
    .a8
    lda ($00),y
@loc_C0CEAE:
    ldy z:$04
    plp
    bcs @loc_C0CEDC
@loc_C0CEB3:
    inc a
    sta ($12),y
    iny
    cpy z:$14
    bcc @loc_C0CED4
    pha
    tya
    sbc z:$14
    tay
    sta z:$04
    rep #$20
    .a16
    lda z:$12
    clc
    adc #$0080
    sta z:$12
    sep #$20
    .a8
    pla
    dec z:$15
    bne @loc_C0CED4
    rts
@loc_C0CED4:
    dex
    bpl @loc_C0CEB3
    sty z:$04
    jmp @loc_C0CD9B
@loc_C0CEDC:
    dec a
    sta ($12),y
    iny
    cpy z:$14
    bcc @loc_C0CEFD
    pha
    tya
    sbc z:$14
    tay
    sta z:$04
    rep #$20
    .a16
    lda z:$12
    clc
    adc #$0080
    sta z:$12
    sep #$20
    .a8
    pla
    dec z:$15
    bne @loc_C0CEFD
    rts
@loc_C0CEFD:
    dex
    bpl @loc_C0CEDC
    sty z:$04
    jmp @loc_C0CD9B
@loc_C0CF05:
    txa
    stx z:$02
    sec
    adc z:$04
    cmp z:$14
    bcs @loc_C0CF2C
    sta z:$04
    rep #$30
    .a16
    .i16
    tya
    clc
    adc z:$00
    tax
    tya
    clc
    adc z:$12
    tay
    lda z:$02
    and #$007F
    mvn $7F0000,$7F0000
    sep #$30
    .a8
    .i8
    ldy z:$04
    jmp @loc_C0CD9B
@loc_C0CF2C:
    sbc z:$14
    sta z:$04
    eor #$FF
    inc a
    clc
    adc z:$02
    sta z:$02
    rep #$30
    .a16
    .i16
    tya
    clc
    adc z:$00
    tax
    tya
    clc
    adc z:$12
    tay
    lda z:$02
    and #$007F
@loc_C0CF49:
    mvn $7F0000,$7F0000
    lda z:$00
    clc
    adc #$0080
    sta z:$00
    lda z:$12
    clc
    adc #$0080
    sta z:$12
    sep #$30
    .a8
    .i8
    dec z:$15
    bne @loc_C0CF63
    rts
@loc_C0CF63:
    ldy z:$04
    beq @loc_C0CF91
    tya
    cmp z:$14
    bcc @loc_C0CF7E
    sbc z:$14
    sta z:$04
    rep #$30
    .a16
    .i16
    ldx z:$00
    ldy z:$12
    lda z:$14
    and #$007F
    dec a
    bra @loc_C0CF49
@loc_C0CF7E:
    rep #$30
    ldx z:$00
    ldy z:$12
    lda z:$04
    and #$007F
    dec a
    mvn $7F0000,$7F0000
    sep #$30
    .a8
    .i8
    ldy z:$04
@loc_C0CF91:
    jmp @loc_C0CD9B
@loc_C0CF94:
    lda z:$04
    sec
    sbc z:$02
    sta z:$02
    bcs @loc_C0CFAD
    adc z:$14
    sta z:$02
    rep #$20
    .a16
    lda z:$00
    sec
    sbc #$0080
    sta z:$00
    sep #$20
    .a8
@loc_C0CFAD:
    ldy z:$02
    lda ($00),y
    ldy z:$04
    sta ($12),y
    inc z:$02
    lda z:$02
    cmp z:$14
    bcc @loc_C0CFCD
    sbc z:$14
    sta z:$02
    rep #$20
    .a16
    lda z:$00
    clc
    adc #$0080
    sta z:$00
    sep #$20
    .a8
@loc_C0CFCD:
    iny
    sty z:$04
    cpy z:$14
    bcc @loc_C0CFEB
    tya
    sbc z:$14
    tay
    sta z:$04
    rep #$20
    .a16
    lda z:$12
    clc
    adc #$0080
    sta z:$12
    sep #$20
    .a8
    dec z:$15
    bne @loc_C0CFEB
    rts
@loc_C0CFEB:
    dex
    bpl @loc_C0CFAD
    jmp @loc_C0CD9B
@loc_C0CFF1:
    lda z:$04
    sec
    sbc z:$02
    tay
    lda ($12),y
    bcs @loc_C0D00D
    tya
    adc z:$14
    tay
    rep #$20
    .a16
    lda z:$12
    sec
    sbc #$0080
    sta z:$00
    sep #$20
    .a8
    lda ($00),y
@loc_C0D00D:
    sta z:$02
    ldy z:$04
@loc_C0D011:
    sta ($12),y
    iny
    cpy z:$14
    bcc @loc_C0D02F
    tya
    sbc z:$14
    tay
    rep #$20
    .a16
    lda z:$12
    clc
    adc #$0080
    sta z:$12
    sep #$20
    .a8
    dec z:$15
    bne @loc_C0D02D
    rts
@loc_C0D02D:
    lda z:$02
@loc_C0D02F:
    dex
    bpl @loc_C0D011
    sty z:$04
    jmp @loc_C0CD9B

sub_C0D037:
    sep #$30
    .a8
    .i8
    phb
    lda #$7F
    pha
    plb
    lda z:$9C
    sta z:$12
    lda z:$9D
    sta z:$14
    stz z:$13
    stz z:$15
    rep #$30
    .a16
    .i16
    lda z:$C8
    sta z:$10
    ldx #$0000
    stx z:$18
    txy
@loc_C0D056:
    lda ($10),y
    and #$00FF
    asl a
    asl a
    tax
    lda a:$B800,x
    bpl @loc_C0D067
    jsl sub_C2B517
@loc_C0D067:
    iny
    cpy z:$12
    bcc @loc_C0D056
    lda z:$10
    clc
    adc #$0080
    sta z:$10
    ldy #$0000
    dec z:$14
    bne @loc_C0D056
    sep #$30
    .a8
    .i8
    lda z:$A0
    beq @loc_C0D0BE
    lda z:$A0
    sta z:$12
    lda z:$A1
    sta z:$14
    stz z:$13
    stz z:$15
    rep #$30
    .a16
    .i16
    lda z:$CA
    sta z:$10
    ldx #$0000
    stx z:$18
    txy
@loc_C0D099:
    lda ($10),y
    and #$00FF
    asl a
    asl a
    tax
    lda a:$BC00,x
    bpl @loc_C0D0AA
    jsl sub_C2B55A
@loc_C0D0AA:
    iny
    cpy z:$12
    bcc @loc_C0D099
    lda z:$10
    clc
    adc #$0080
    sta z:$10
    ldy #$0000
    dec z:$14
    bne @loc_C0D099
@loc_C0D0BE:
    sep #$30
    .a8
    .i8
    plb
    rts

sub_C0D0C2:
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:$AE
    clc
    adc z:$00
    cmp z:$C6
    bcc @loc_C0D0D1
    sbc z:$C6
@loc_C0D0D1:
    and #$07F0
    asl a
    asl a
    asl a
    adc z:$CA
    sta z:$10
    lda z:$AC
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:$04
    rep #$20
    .a16
    lda z:$00
    clc
    adc z:$B6
    and #$00F0
    asl a
    asl a
    ora #$3800
    sta z:$A4
    lda z:$B4
    sep #$30
    .a8
    lsr a
    lsr a
    lsr a
    and #$1E
    pha
    ora z:$A4
    sta z:$A4
    pla
    asl a
    adc #$04
    sta z:$6F
    sec
    sbc #$04
    eor #$3F
    inc a
    sta z:$6E
    xba
    beq @loc_C0D119
    lda #$04
    tsb z:$A5
@loc_C0D119:
    ldx #$00
@loc_C0D11B:
    sep #$30
    ldy z:$04
    tya
    inc a
    sta z:$04
    cmp z:$A0
    bcc @loc_C0D12B
    sbc z:$A0
    sta z:$04
@loc_C0D12B:
    lda ($10),y
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    asl a
    asl a
    tay
    lda a:$C800,y
    sta a:$D100,x
    lda a:$C804,y
    sta a:$D144,x
    inx
    inx
    lda a:$C802,y
    sta a:$D100,x
    lda a:$C806,y
    sta a:$D144,x
    inx
    inx
    cpx #$0044
    bcc @loc_C0D11B
    rts

sub_C0D158:
    sep #$30
    .a8
    .i8
    rep #$20
    .a16
    lda z:$AE
    and #$07F0
    sta z:$04
    asl a
    asl a
    asl a
    adc z:$CA
    sta z:$10
    lda z:$C6
    sec
    sbc z:$04
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$04
    lda z:$AC
    clc
    adc z:$00
    cmp z:$C4
    bcc @loc_C0D180
    sbc z:$C4
@loc_C0D180:
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$1A
    sep #$20
    .a8
    ora z:$10
    sta z:$10
    rep #$20
    .a16
    lda z:$B4
    clc
    adc z:$00
    sep #$20
    .a8
    lsr a
    lsr a
    lsr a
    and #$1E
    sta z:$A6
    xba
    lsr a
    lda #$38
    bcc @loc_C0D1A4
    lda #$3C
@loc_C0D1A4:
    sta z:$A7
    lda #$10
    sta z:$00
    stz z:$01
    lda z:$B6
    lsr a
    lsr a
    and #$FC
    tax
    rep #$30
    .a16
    .i16
@loc_C0D1B5:
    lda ($10)
    and #$00FF
    asl a
    asl a
    asl a
    tay
    lda z:$10
    clc
    adc #$0080
    sta z:$10
    dec z:$04
    bne @loc_C0D1D0
    lda z:$CA
    ora z:$1A
    sta z:$10
@loc_C0D1D0:
    lda a:$C800,y
    sta a:$D280,x
    lda a:$C802,y
    sta a:$D2C0,x
    inx
    inx
    lda a:$C804,y
    sta a:$D280,x
    lda a:$C806,y
    sta a:$D2C0,x
    inx
    inx
    cpx #$0040
    bcc @loc_C0D1F4
    ldx #$0000
@loc_C0D1F4:
    dec z:$00
    bne @loc_C0D1B5
    rts

sub_C0D1F9:
    sep #$30
    .a8
    .i8
    jmp loc_C0DA81
