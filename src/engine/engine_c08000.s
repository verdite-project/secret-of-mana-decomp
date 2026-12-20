; engine/engine_c08000.s
; C0:8000-C0:900A  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export sub_C08000, sub_C08004, sub_C0800C, sub_C08038, sub_C08260, sub_C083E7, sub_C08455
.export sub_C08700, sub_C087C4, sub_C087E0, sub_C08890, sub_C08B09, sub_C08B16, sub_C08B30
.export sub_C08B5E

sub_C08000:
    jsr sub_C0939F
    rtl

sub_C08004:
    clc
    xce
    sep #$30
    .a8
    .i8
    jml Boot_ResetFar

sub_C0800C:
    rep #$30
    .a16
    .i16
    ldx #$01FF
    txs
    pha
    lda #$0000
    tcd
    sep #$20
    .a8
    pha
    plb
    jsl sub_C2B5E7
    jsl sub_C2AA17
    rep #$30
    .a16
    pla
    ora #$0800
    jsl Event_TriggerFar
    sep #$20
    .a8
    stz z:$FF
    lda #$A0
    sta z:$E0
    jmp sub_C0B03F

sub_C08038:
    jsl sub_C2B0D7

loc_C0803C:
    rep #$10
    .i16
    ldx #$01FF
    txs
    jsr sub_C087C4
    jsr sub_C082C4
    sep #$30
    .a8
    .i8
    lda #$07
    sta a:BGMODE
    ldx #$02
@loc_C08051:
    bit a:RDNMI
    bpl @loc_C08051
@loc_C08056:
    bit a:RDNMI
    bmi @loc_C08056
    dex
    bne @loc_C08051
    ldx #$B1
    stx a:NMITIMEN
    cli
@loc_C08064:
    sep #$20
    jsr sub_C08B5E
    jsr sub_C083A8
    jsr sub_C0983A
    jsr sub_C0908B
    jsr sub_C095A0
    jsr sub_C09AB8
    jsl World_BuildOam
    jsr sub_C087E0
    jsr sub_C08272
    jsr sub_C08093
    sep #$20
    lda #$81
    sta z:$EC
    lda #$01
@loc_C0808D:
    bit z:$EC
    bne @loc_C0808D
    bra @loc_C08064

sub_C08093:
    rep #$20
    .a16
    lda z:$A2
    clc
    adc #$0080
    ora #$F000
    sta z:$A2
    and #$03FF
    clc
    adc #$2C00
    sta z:$A4
    sep #$20
    .a8
    lda z:$E3
    and #$06
    beq @loc_C080CA
    rep #$20
    .a16
    lda z:$92
    clc
    adc #$0040
    and #$03FF
    ora #$EC00
    sta z:$92
    and #$03FF
    clc
    adc #$2800
    sta z:$94
@loc_C080CA:
    sep #$30
    .a8
    .i8
    bit z:$FE
    bmi @loc_C080E5
    bvs @loc_C08113
    bit z:$E3
    bvc @loc_C080E4
    lda z:$F5
    bit #$01
    bne @loc_C080E4
    lda z:$F4
    bne @loc_C080E4
    lda #$16
    bra @loc_C08142
@loc_C080E4:
    rts
@loc_C080E5:
    rep #$20
    .a16
    lda z:$F6
    clc
    adc #$0010
    and #$03FF
    sta z:$F6
    sep #$20
    .a8
    lda z:$FE
    inc a
    sta z:$FE
    and #$3F
    beq @loc_C080FE
    rts
@loc_C080FE:
    lda #$00
    sta z:$FE
    lda #$00
    sta z:$2D
    lda #$44
    sta z:$F8
    rep #$10
    .i16
    lda #$00
    sta z:$E2
    jmp loc_C08255
@loc_C08113:
    rep #$20
    .a16
    lda z:$F6
    sec
    sbc #$0010
    and #$03FF
    sta z:$F6
    sep #$20
    .a8
    lda z:$FE
    dec a
    sta z:$FE
    and #$3F
    beq @loc_C0812C
    rts
@loc_C0812C:
    lda #$00
    sta z:$FE
    lda #$20
    tsb z:$CC
    rep #$20
    .a16
    lda z:$F6
    sec
    sbc #$0010
    and #$03FF
    sta z:$F6
    rts
@loc_C08142:
    sep #$20
    .a8
    sta a:soundOperands
    lda #$02
    sta a:soundCommand
    stz a:soundOperands+1
    lda z:$F5
    sta a:soundOperands+2
    jsl Sound_Command
    rts

sub_C08159:
    sep #$30
    .a8
    .i8
    lda z:$FD
    and #$0C
    sta z:$00
    lda z:$FB
    lsr a
    lsr a
    and #$03
    ora z:$00
    asl a
    asl a
    asl a
    sta z:$00
    asl a
    clc
    adc z:$00
    xba
    rol a
    and #$01
    xba
    rep #$30
    .a16
    .i16
    sta z:$00
    lda z:$FA
    lsr a
    lsr a
    lsr a
    and #$01FF
    sta z:$02
    lda z:$FC
    lsr a
    lsr a
    and #$00FE
    xba
    ora z:$02
    tax
    lda f:$7F0000,x
    and #$00FF
    cmp #$00A0
    bcc @loc_C081AD
    cmp #$00AF
    bne @loc_C081A7
    bit z:$E2
    bvc @loc_C081D3
    bvs @loc_C081AD
@loc_C081A7:
    bcs @loc_C081AD
    bit z:$E2
    bpl @loc_C081D3
@loc_C081AD:
    sta z:$02
    lsr a
    lsr a
    lsr a
    clc
    adc z:$00
    tax
    sep #$20
    .a8
    lda f:data_C67600,x
    sep #$10
    .i8
    sta z:$00
    lda z:$02
    and #$07
    tax
    lda z:$00
    cpx #$00
    beq @loc_C081CF
@loc_C081CB:
    lsr a
    dex
    bne @loc_C081CB
@loc_C081CF:
    and #$01
    beq @loc_C081D4
@loc_C081D3:
    rts
@loc_C081D4:
    sep #$30
    lda #$03
    bit z:$F2
    beq @loc_C081E1
    lda #$10
    tsb z:$CC
    rts
@loc_C081E1:
    lda z:$F2
    bmi @loc_C081E9
    ora #$01
    sta z:$F2
@loc_C081E9:
    lda #$80
    sta z:$FE

sub_C081ED:
    sep #$30
    .a8
    .i8
    lda #$01
    sta z:$E8
    lda z:$FD
    and #$0C
    sta z:$00
    lda z:$FB
    and #$0C
    lsr a
    lsr a
    ora z:$00
    asl a
    asl a
    asl a
    asl a
    sta z:$00
    stz z:$01
    rep #$20
    .a16
    sep #$30
    .a8
    lda z:$FD
    and #$03
    asl a
    asl a
    sta z:$02
    lda z:$FB
    and #$03
    ora z:$02
    rep #$30
    .a16
    .i16
    and #$00FF
    clc
    adc z:$00

sub_C08223:
    sta z:$00
    lda z:$00
    asl a
    adc z:$00
    tax
    lda f:data_C67780,x
    .a16
    and #$01FF
    sta z:$DC
    ora #$8000
    sta a:lastDoor
    sep #$20
    .a8
    lda f:data_C67781,x
    lsr a
    sta z:$DE
    lda f:data_C67782,x
    sta z:$DF
    lda #$E0
    sta z:$E0
    rts

sub_C0824E:
    jsr sub_C081ED
    sep #$20
    .a8
    stz z:$E8

loc_C08255:
    rep #$10
    .i16
    ldx #$01FF
    txs
    sep #$20
    .a8
    jmp sub_C0B03F

sub_C08260:
    jsr sub_C08223
    jmp sub_C0B03F

sub_C08266:
    sep #$20
    .a8
    lda z:$FE
    bpl @loc_C08271
    stz z:$FE
    jmp sub_C08E3B
@loc_C08271:
    rts

sub_C08272:
    sep #$30
    .a8
    .i8
    lda #$03
    and z:$F2
    bne @loc_C08290
    lda #$1F
    clc
    adc z:$F8
    eor #$FF
    lsr a
    lsr a
    lsr a
    sta z:$00
    lsr a
    clc
    adc z:$00
    adc #$08
    sta a:$0F04
    rts
@loc_C08290:
    lsr a
    bcs @loc_C082AB
    lda z:$51
    clc
    adc #$01
    cmp #$10
    bcc @loc_C082A8
    lda #$02
    eor z:$F2
    sta z:$F2
    lda #$00
    sta a:MOSAIC
    rts
@loc_C082A8:
    sta z:$51
    rts
@loc_C082AB:
    lda z:$51
    sec
    sbc #$02
    bcs @loc_C082A8
    lda #$83
    eor z:$F2
    sta z:$F2
    and z:$BE
    bpl @loc_C082C0
    lda #$80
    trb z:$BE
@loc_C082C0:
    jsr sub_C09D67
    rts

sub_C082C4:
    jsl sub_C1FDB8
    sep #$10
    .i8
    rep #$20
    .a16
    ldx #$CE
    lda #$0000
@loc_C082D1:
    sta z:$00,x
    dex
    dex
    bne @loc_C082D1
    lda #$2000
    sta z:$C2
    ldx #$44
    stx a:BG12NBA
    ldx #$51
    stx a:BG1SC
    ldx #$59
    stx a:BG2SC
    lda #$8024
    sta z:$5C
    ldx #$FF
    stx z:$5E
    lda z:$F5
    ora #$0001
    sta z:$F5
    lda #$2C00
    sta z:$A4
    lda #$F000
    sta z:$A2
    lda #$EC00
    sta z:$92
    lda #$2800
    sta z:$94
    ldx #$84
    stx a:HTIMEL
    ldx #$00
    stx a:HTIMEH
    ldx #$60
    stx a:VTIMEL
    ldx #$00
    stx a:VTIMEH
    jsr sub_C08266
    jsr sub_C08566
    jsr sub_C08366
    jsl sub_C2AF7D
    jsl World_LoadGraphics
    jsr sub_C09996
    jsr sub_C09CEF
    jsr sub_C08350
    jsr sub_C09550
    rep #$10
    .i16
    ldx #$0F00
    ldy #$0401
    jsr sub_C08B30
    jsl sub_C2A914
    rts

sub_C08350:
    sep #$30
    .a8
    .i8
    ldx #$07
@loc_C08354:
    lda a:$835E,x
    sta a:nmiVector,x
    dex
    bpl @loc_C08354
    rts

sub_C0835E:
    jml sub_C088CF

sub_C08362:
    jml sub_C08A4B

sub_C08366:
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:$FA
    and #$FFF8
    sta z:$70
    lda z:$FC
    and #$FFF8
    sta z:$72
    jsr sub_C083C8
    ldx #$02
    stx a:CGWSEL
    ldx #$21
    stx a:CGADSUB
    stx z:$2A
    ldx #$E0
    stx a:COLDATA
    ldx #$02
    stx a:TS
    jsl sub_C2ADAA
    lda #$0000
    sta a:$1100
    sta a:$1200
    lda #$7F00
    sta a:$1000
    sta a:$1400
    rts

sub_C083A8:
    sep #$30
    .a8
    .i8
    lda z:$8C
    beq @loc_C083B3
    jsr sub_C08C78
    bra sub_C083C8
@loc_C083B3:
    lda #$C0
    and z:$FE
    ora z:$BF
    beq @loc_C083BC
    rts
@loc_C083BC:
    jsr sub_C08598
    jsr sub_C083E7
    jsr sub_C08638
    jsr sub_C08779

sub_C083C8:
    rep #$20
    .a16
    sep #$10
    .i8
    lda z:$3E
    sta z:$3A
    lda z:$FA
    and #$03FF
    sec
    sbc #$0080
    sta z:$3E
    lda z:$FC
    and #$03FF
    sec
    sbc #$0070
    sta z:$40
    rts

sub_C083E7:
    sep #$30
    .a8
    .i8
    lda z:$43
    and #$03
    beq @loc_C08435
    sta z:$3C
    ldy #$04
    ldx z:$5F
    cpx #$04
    bne @loc_C083FB
    ldy #$02
@loc_C083FB:
    ldx z:$3D
    bne @loc_C08403
    ldx #$08
    stx z:$3D
@loc_C08403:
    and #$01
    rep #$20
    .a16
    bne @loc_C0841D
    tya
    clc
    adc z:$F6
    and #$03FF
    sta z:$F6
    ldx #$00
    jsr sub_C08455
    ldx #$80
    stx z:$7A
    bra @loc_C08434
@loc_C0841D:
    tya
    eor #$FFFF
    sec
    adc z:$F6
    and #$03FF
    sta z:$F6
    sty z:$01
    ldx #$20
    jsr sub_C08455
    ldx #$01
    stx z:$7A
@loc_C08434:
    rts
@loc_C08435:
    .a8
    lda #$00
    sta z:$7A
    lda z:$3D
    beq @loc_C08454
    lda z:$3C
    clc
    adc #$08
    sta z:$3C
    and z:$3D
    beq @loc_C08454
    asl z:$3D
    bit z:$F2
    bmi @loc_C08454
    lda z:$3C
    ldy #$02
    bra @loc_C08403
@loc_C08454:
    rts

sub_C08455:
    rep #$20
    .a16
    stx z:$00
    lda #$0700
    sta z:$02
    lda #$0500
    sta z:$04
    .i8
    cpy #$04
    beq @loc_C0846B
    lsr z:$02
    lsr z:$04
@loc_C0846B:
    ldx z:$00
    bne @loc_C0847C
    lda z:$A8
    sec
    sbc z:$02
    sta z:$A8
    bcs @loc_C08487
    dec z:$AA
    bra @loc_C08487
@loc_C0847C:
    lda z:$A8
    clc
    adc z:$02
    sta z:$A8
    bcc @loc_C08487
    inc z:$AA
@loc_C08487:
    lda z:$A9
    and #$01F8
    cmp z:$B0
    bne @loc_C08494
    stz z:$B4
    bra @loc_C084E6
@loc_C08494:
    sta z:$B0
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    clc
    adc z:$00
    and #$3F
    cmp #$20
    rep #$20
    .a16
    ora #$5000
    bcc @loc_C084AF
    and #$001F
    ora #$5400
@loc_C084AF:
    sta z:$B6
    sep #$20
    .a8
    lda z:$00
    bne @loc_C084C4
    lda z:$BC
    sec
    sbc #$01
    bcs @loc_C084C0
    adc #$E0
@loc_C084C0:
    sta z:$BC
    bra @loc_C084D8
@loc_C084C4:
    lda z:$BC
    inc a
    cmp #$E0
    bcc @loc_C084CD
    sbc #$E0
@loc_C084CD:
    sta z:$BC
    clc
    adc z:$00
    cmp #$E0
    bcc @loc_C084D8
    sbc #$E0
@loc_C084D8:
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    adc #$5700
    sta z:$B4
@loc_C084E6:
    ldx #$A0
    stx a:WRMPYB
    ldx z:$00
    bne @loc_C084FC
    lda z:$AC
    sec
    sbc z:$04
    sta z:$AC
    bcs @loc_C08507
    dec z:$AE
    bra @loc_C08507
@loc_C084FC:
    lda z:$AC
    clc
    adc z:$04
    sta z:$AC
    bcc @loc_C08507
    inc z:$AE
@loc_C08507:
    lda z:$AD
    and #$01F8
    cmp z:$B2
    bne @loc_C08513
    stz z:$B8
    rts
@loc_C08513:
    sta z:$B2
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    clc
    adc z:$00
    and #$3F
    cmp #$20
    rep #$20
    .a16
    ora #$5800
    bcc @loc_C0852E
    and #$001F
    ora #$5C00
@loc_C0852E:
    sta z:$BA
    sep #$20
    .a8
    lda z:$00
    bne @loc_C08543
    lda z:$BD
    sec
    sbc #$01
    bcs @loc_C0853F
    adc #$A0
@loc_C0853F:
    sta z:$BD
    bra @loc_C08557
@loc_C08543:
    lda z:$BD
    inc a
    cmp #$A0
    bcc @loc_C0854C
    sbc #$A0
@loc_C0854C:
    sta z:$BD
    clc
    adc z:$00
    cmp #$A0
    bcc @loc_C08557
    sbc #$A0
@loc_C08557:
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    adc #$4A00
    sta z:$B8
    rts

sub_C08566:
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:$F6
    and #$03FC
    sta z:$F6
    eor #$03FF
    lsr a
    lsr a
    sep #$20
    .a8
    sta a:WRMPYA
    lda #$E0
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
    sta z:$BC
    lda #$A0
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
    sta z:$BD
    rts

sub_C08598:
    sep #$30
    .a8
    .i8
    ldy #$02
    bit z:$42
    bpl @loc_C085A9
    lda z:$F8
    cmp #$30
    bcs @loc_C085C1
    dey
    bra @loc_C085C1
@loc_C085A9:
    lda z:$F8
    cmp #$30
    bcs @loc_C085C1
    dey
    cmp #$20
    bcs @loc_C085C1
    lsr a
    lsr a
    and #$03
    eor #$03
    ora #$01
    and z:$F4
    beq @loc_C085C1
    rts
@loc_C085C1:
    bit z:$42
    bmi @loc_C085E8
    bit z:$43
    bmi @loc_C085FE
    lda z:$6B
    beq @loc_C085E7
    lda z:$6A
    clc
    adc #$04
    sta z:$6A
    and z:$6B
    beq @loc_C085E7
    asl z:$6B
    dey
    bpl @loc_C085DF
    ldy #$00
@loc_C085DF:
    lda #$01
    bit z:$6A
    bne @loc_C085F0
    beq @loc_C08606
@loc_C085E7:
    rts
@loc_C085E8:
    lda #$04
    sta z:$6B
    lda #$01
    sta z:$6A
@loc_C085F0:
    tya
    clc
    adc z:$F8
    sta z:$F8
    cmp #$32
    bcc @loc_C0861B
    cmp #$E0
    bcc @loc_C0862D
@loc_C085FE:
    lda #$04
    sta z:$6B
    lda #$02
    sta z:$6A
@loc_C08606:
    tya
    eor #$FF
    inc a
    clc
    adc z:$F8
    cmp #$2B
    bcs @loc_C08619
    bit z:$F2
    bpl @loc_C0861F
    cmp #$10
    bcc @loc_C0861C
@loc_C08619:
    sta z:$F8
@loc_C0861B:
    rts
@loc_C0861C:
    jmp sub_C08159
@loc_C0861F:
    lda #$03
    bit z:$F2
    beq @loc_C08626
    rts
@loc_C08626:
    lda #$10
    tsb z:$9E
    jmp sub_C087B7
@loc_C0862D:
    lda #$10
    trb z:$9E
    beq @loc_C08637
    ora z:$CC
    sta z:$CC
@loc_C08637:
    rts

sub_C08638:
    jsr sub_C0869B
    sep #$30
    .a8
    .i8
    ldx #$00
    txy
    lda z:$5F
    and #$04
    rep #$20
    .a16
    beq loc_C08658

loc_C08648:
    lda z:$FC
    clc
    adc z:$68
    sta z:$FC
    lda z:$FA
    clc
    adc z:$66
    sta z:$FA
    bra loc_C08666

loc_C08658:
    lda z:$FC
    sec
    sbc z:$68
    sta z:$FC
    lda z:$FA
    sec
    sbc z:$66
    sta z:$FA

loc_C08666:
    lda z:$FA
    .a16
    and #$FFF8
    cmp z:$70
    beq @loc_C0867E
    sta z:$70
    bmi @loc_C0867C
    .i8
    ldx #$01
    bcs @loc_C0867E
    cmp #$0000
    beq @loc_C0867E
@loc_C0867C:
    ldx #$02
@loc_C0867E:
    lda z:$FC
    and #$FFF8
    cmp z:$72
    beq @loc_C08696
    sta z:$72
    bmi @loc_C08694
    ldy #$01
    bcs @loc_C08696
    cmp #$0000
    beq @loc_C08696
@loc_C08694:
    ldy #$02
@loc_C08696:
    stx z:$2F
    sty z:$2E
    rts

sub_C0869B:
    sep #$30
    .a8
    .i8
    lda z:$43
    and #$0C
    bne @loc_C086C3
    lda z:$5E
    cmp #$FF
    bne @loc_C086B4
@loc_C086A9:
    lda #$00
    sta z:$66
    sta z:$67
    sta z:$68
    sta z:$69
    rts
@loc_C086B4:
    clc
    adc #$04
    bcc @loc_C086BF
    lda #$FF
    sta z:$5E
    bra @loc_C086A9
@loc_C086BF:
    sta z:$5E
    bra sub_C08700
@loc_C086C3:
    cmp z:$5F
    beq @loc_C086E1
    ldx z:$5E
    cpx #$FF
    beq @loc_C086DA
    lda z:$5E
    clc
    adc #$08
    bcc @loc_C086D6
    lda #$FF
@loc_C086D6:
    sta z:$5E
    bra sub_C08700
@loc_C086DA:
    sta z:$5F
    pha
    jsr sub_C09D78
    pla
@loc_C086E1:
    sep #$30
    ldx z:$5D
    and #$04
    bne @loc_C086EB
    ldx z:$5C
@loc_C086EB:
    stx z:$00
    lda z:$5E
    cmp z:$00
    beq sub_C08700
    lda z:$5E
    sec
    sbc #$03
    cmp z:$00
    bcs @loc_C086FE
    lda z:$00
@loc_C086FE:
    sta z:$5E

sub_C08700:
    rep #$20
    .a16
    lda z:$64
    clc
    adc z:$32
    sta a:WRDIVL
    ldx z:$5E
    stx a:WRDIVB
    nop
    nop
    lda z:$62
    clc
    adc z:$30
    pha
    ldy a:RDDIVL
    lda a:RDMPYL
    sta z:$64
    pla
    sta a:WRDIVL
    ldx z:$5E
    stx a:WRDIVB
    rep #$10
    .i16
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    ldx a:RDDIVL
    lda a:RDMPYL
    sta z:$62
    lda #$0200
    bit z:$F6
    beq @loc_C0874A
    lda #$0100
    bit z:$F6
    beq @loc_C08760
    bne @loc_C0876F
@loc_C0874A:
    lda #$0100
    bit z:$F6
    bne @loc_C08756
    sty z:$68
    stx z:$66
    rts
@loc_C08756:
    tya
    eor #$FFFF
    inc a
    sta z:$68
    stx z:$66
    rts
@loc_C08760:
    tya
    eor #$FFFF
    inc a
    sta z:$68
    txa
    eor #$FFFF
    inc a
    sta z:$66
    rts
@loc_C0876F:
    sty z:$68
    txa
    eor #$FFFF
    inc a
    sta z:$66
    rts

sub_C08779:
    sep #$30
    .a8
    .i8
    lda #$10
    ora #$20
    trb z:$CC
    beq @loc_C0878A
    bit z:$BE
    bmi @loc_C0878A
    jsr sub_C087A2
@loc_C0878A:
    lda #$02
    trb z:$CC
    beq @loc_C08790
@loc_C08790:
    lda #$01
    trb z:$CC
    beq loc_C087A1
    jsr sub_C0A5CC
    jsl sub_C2B091
    jmp loc_C0803C

sub_C087A0:
    rts

loc_C087A1:
    rts

sub_C087A2:
    bit z:$F2
    bpl @loc_C087AC
    lda z:$F8
    .a8
    cmp #$20
    bcc @loc_C087B6
@loc_C087AC:
    lda #$03
    bit z:$F2
    beq sub_C087B7
    lda #$10
    tsb z:$CC
@loc_C087B6:
    rts

sub_C087B7:
    sep #$30
    .a8
    .i8
    lda z:$F2
    ora #$01
    sta z:$F2
    lda #$0E
    sta z:$51
    rts

sub_C087C4:
    sep #$30
    .a8
    .i8
    lda #$8F
    sta a:INIDISP
    lda #$01
    sta a:NMITIMEN
    stz a:HDMAEN
    stz a:W12SEL
    stz a:W34SEL
    stz a:WOBJSEL
    stz a:WOBJSEL
    rts

sub_C087E0:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:$D4
    lda f:actors+44,x
    bit #$02
    bne @loc_C087F8
    bit #$04
    beq @loc_C087FC
    lda z:$CC
    sta z:$CE
    bra @loc_C087FC
@loc_C087F8:
    lda z:$CC
    sta z:$CD
@loc_C087FC:
    jsr sub_C093B9
    sep #$20
    rep #$10
    ldx z:$D4
    lda f:actors+44,x
    bit #$02
    bne @loc_C0881E
    bit #$04
    beq @loc_C0881D
    lda z:$CE
    sta z:$CC
    lda z:$46
    sta z:$42
    lda z:$47
    sta z:$43
@loc_C0881D:
    rts
@loc_C0881E:
    lda z:$CD
    sta z:$CC
    lda z:$44
    sta z:$42
    lda z:$45
    sta z:$43
    rts

sub_C0882B:
    sep #$10
    .i8
    rep #$20
    .a16
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #$0400
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #$0220
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    stx a:VMAIN
    lda #$1900
    sta a:DMAP7
    lda z:$A2
    sta a:A1TL7
    ldx #$7E
    stx a:A1B7
    lda z:$A4
    sta a:VMADDL
    lda #$0080
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    lda z:$E3
    and #$0006
    beq sub_C08890
    lda z:$92
    sta a:A1TL7
    lda z:$94
    sta a:VMADDL
    lda #$0040
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN

sub_C08890:
    .i8
    ldx #$01
    stx a:VMAIN
    ldx #$C6
    stx a:A1B7
    .a16
    lda #$1800
    sta a:DMAP7
    lda z:$B4
    beq @loc_C088B7
    sta a:A1TL7
    lda z:$B6
    sta a:VMADDL
    lda #$0010
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
@loc_C088B7:
    lda z:$B8
    beq @loc_C088CE
    sta a:A1TL7
    lda z:$BA
    sta a:VMADDL
    lda #$0010
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
@loc_C088CE:
    rts

sub_C088CF:
    rep #$30
    .a16
    .i16
    pha
    phx
    phy
    phd
    phb
    sep #$10
    .i8
    ldx #$00
    phx
    plb
    ldx a:RDNMI
    lda #$0000
    tcd
    lda #$0000
    sta a:TMW
    ldx z:$E6
    stx a:INIDISP
    inc z:$F4
    jsr sub_C0882B
    jsr sub_C09840
    jsr sub_C08A79
    sep #$20
    .a8
    lda z:$EC
    lsr a
    bcc @loc_C08903
    jsr sub_C0890B
@loc_C08903:
    rep #$30
    .a16
    .i16
    plb
    pld
    ply
    plx
    pla
    rti

sub_C0890B:
    sep #$20
    .a8
    lda #$13
    sta a:TM
    lda #$80
    trb z:$60
    bne @loc_C08919
    rts
@loc_C08919:
    sep #$20
    lda #$03
    bit z:$F2
    beq @loc_C08928
    lda z:$51
    sta a:INIDISP
    bra @loc_C08935
@loc_C08928:
    lda z:$FE
    beq @loc_C08935
    lsr a
    lsr a
    and #$0F
    eor #$0F
    sta a:INIDISP
@loc_C08935:
    stz a:M7SEL
    bit z:$F2
    bpl @loc_C08990
    lda z:$2C
    and #$C0
    sta a:HDMAEN
    lda z:$36
    sta a:M7A
    lda z:$37
    sta a:M7A
    lda z:$36
    sta a:M7D
    lda z:$37
    sta a:M7D
    lda z:$38
    sta a:M7B
    lda z:$39
    sta a:M7B
    lda z:$38
    eor #$FF
    clc
    adc #$01
    sta a:M7C
    lda z:$39
    eor #$FF
    adc #$00
    sta a:M7C
    lda z:$3E
    sta a:BG1HOFS
    lda z:$3F
    sta a:BG1HOFS
    lda z:$40
    sta a:BG1VOFS
    lda z:$41
    sta a:BG1VOFS
    lda #$07
    sta a:BGMODE
    jmp @loc_C08A2E
@loc_C08990:
    lda z:$60
    lsr a
    lsr a
    ora #$0C
    sta a:$0FE0
    sta a:$0FEA
    sta a:$0FEA
    sta a:$0FFE
    and #$C0
    lda z:$60
    ora #$10
    sta a:$0FDA
    sta a:$0FDD
    inc a
    sta a:$0FE4
    sta a:$0FE7
    inc a
    sta a:$0FEE
    sta a:$0FF1
    inc a
    sta a:$0FF8
    sta a:$0FFB
    lda z:$F8
    lsr a
    lsr a
    lsr a
    sta z:$50
    eor #$1F
    clc
    adc #$4C
    sta a:$0FD8
    sta a:$0FE2
    sta a:$0FEC
    sta a:$0FF6
    inc a
    sta a:VTIMEL
    lda a:$0FD8
    and #$7F
    sta a:$0F00
    lda z:$2C
    ora #$3F
    sta a:HDMAEN
    lda #$01
    sta a:BGMODE
    rep #$20
    .a16
    lda z:$A9
    tax
    stx a:BG1HOFS
    xba
    tax
    stx a:BG1HOFS
    lda z:$AD
    sep #$20
    .a8
    sta a:BG2HOFS
    xba
    sta a:BG2HOFS
    lda z:$50
    eor #$1F
    sta a:$1300
    sta a:$1700
    lda #$00
    sta a:$1301
    sta a:$1701
    lda z:$50
    lsr a
    clc
    adc z:$50
    dec a
    sta z:$50
    sta a:BG2VOFS
    lda #$00
    sta a:BG2VOFS
@loc_C08A2E:
    lda z:$FA
    sta a:M7X
    lda z:$FB
    and #$03
    sta a:M7X
    lda z:$FC
    sta a:M7Y
    lda z:$FD
    and #$03
    sta a:M7Y
    lda #$01
    trb z:$EC
    rts

sub_C08A4B:
    sep #$20
    .a8
    pha
    phb
    lda #$00
    pha
    plb
    lda a:TIMEUP
    lda a:$00F2
    bmi @loc_C08A76
    rep #$10
    .i16
    phx
    phy
    sep #$10
    .i8
    lda #$07
    ldx a:eventOtherActor
    ldy a:eventOtherActor+1
    sta a:BGMODE
    stx a:BG1HOFS
    sty a:BG1HOFS
    rep #$10
    .i16
    ply
    plx
@loc_C08A76:
    plb
    pla
    rti

sub_C08A79:
    sep #$30
    .a8
    .i8
    bit z:$E3
    bvc @loc_C08AC1
    lda z:$F5
    bit #$01
    bne @loc_C08AC1
    lda z:$F4
    bmi @loc_C08AC1
    bit #$22
    bne @loc_C08A9C
    rep #$20
    .a16
    ldx #$7E
    stx a:A1B7
    lda #$DE00
    sta a:A1TL7
    bra @loc_C08AA9
@loc_C08A9C:
    rep #$20
    ldx #$00
    stx a:A1B7
    lda #$0600
    sta a:A1TL7
@loc_C08AA9:
    ldx #$00
    stx a:CGADD
    lda #$2200
    sta a:DMAP7
    lda #$0200
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    sep #$20
    .a8
@loc_C08AC1:
    lda z:$2D
    beq @loc_C08AF1
    lsr a
    bcs @loc_C08AD1
    lda #$00
    sta z:$2D
    sta a:W12SEL
    bra @loc_C08AF1
@loc_C08AD1:
    lda #$02
    sta a:W12SEL
    lda #$01
    sta a:TMW
    inc z:$2D
    lda z:$2C
    ora #$80
    sta z:$2C
    ldx #$00
@loc_C08AE5:
    lda a:$8AF8,x
    sta a:DMAP7,x
    inx
    cpx #$08
    bcc @loc_C08AE5
    rts
@loc_C08AF1:
    lda z:$2C
    and #$7F
    sta z:$2C
    rts
    .byte $41, $26, $20, $18, $00, $00, $00, $00, $00, $00, $00, $00, $60

sub_C08B05:
    jsr sub_C08B09
    rtl

sub_C08B09:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$00
    sta z:$E7
    ldy #$0201
    bra loc_C08B36

sub_C08B16:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$00
    sta z:$E7
    ldy #$0401
    bra loc_C08B36

sub_C08B23:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$0F
    sta z:$E7
    ldy #$0401
    bra loc_C08B36

sub_C08B30:
    sep #$20
    .a8
    rep #$10
    .i16
    stx z:$E6

loc_C08B36:
    sty z:$E4
    .a8
    lda #$01
    tsb z:$E2
    rts

sub_C08B3D:
    sep #$30
    .a8
    .i8
    lda #$00
    ror a
    eor #$80
    sta a:$1057
    lda #$02
    tsb z:$E2
    rts

sub_C08B4C:
    sep #$30
    .a8
    .i8
    lda #$40
    sta a:$1057
    lda z:$E6
    sta a:$1058
    lda #$04
    tsb z:$E2
    rts

sub_C08B5D:
    rts

sub_C08B5E:
    sep #$30
    .a8
    .i8
    lda z:$E2
    bne @loc_C08B65
    rts
@loc_C08B65:
    sep #$30
    lda #$01
    bit z:$E2
    beq @loc_C08B97
    dec z:$E4
    bne @loc_C08B97
    lda z:$E5
    sta z:$E4
    lda z:$E6
    bpl @loc_C08B7B
    lda #$00
@loc_C08B7B:
    cmp z:$E7
    beq @loc_C08B85
    bcc @loc_C08B84
    dec a
    bra @loc_C08B85
@loc_C08B84:
    inc a
@loc_C08B85:
    sta z:$E6
    cmp z:$E7
    bne @loc_C08B97
    cmp #$00
    bne @loc_C08B93
    lda #$8F
    sta z:$E6
@loc_C08B93:
    lda #$01
    trb z:$E2
@loc_C08B97:
    lda #$02
    bit z:$E2
    beq @loc_C08BC8
    lda a:$1057
    bpl @loc_C08BAE
    clc
    adc #$02
    bcc @loc_C08BB9
    lda z:$20
    sta a:MOSAIC
    bra @loc_C08BB3
@loc_C08BAE:
    clc
    adc #$02
    bpl @loc_C08BB9
@loc_C08BB3:
    lda #$02
    trb z:$E2
    bra @loc_C08BFE
@loc_C08BB9:
    sta a:$1057
    bpl @loc_C08BC0
    eor #$FF
@loc_C08BC0:
    asl a
    and #$F0
    ora #$07
    sta a:MOSAIC
@loc_C08BC8:
    lda #$04
    bit z:$E2
    beq @loc_C08BFE
    lda a:$1057
    beq @loc_C08BEC
    dec a:$1057
    bne @loc_C08BEC
    lda #$04
    trb z:$E2
@loc_C08BDC:
    lda #$02
    sta a:CGWSEL
    lda z:$23
    sta a:CGADSUB
    lda #$E0
    sta a:COLDATA
    rts
@loc_C08BEC:
    lda z:$F4
    lsr a
    bcc @loc_C08BDC
    stz a:CGWSEL
    lda #$0F
    sta a:CGADSUB
    lda #$FF
    sta a:COLDATA
@loc_C08BFE:
    lda #$08
    bit z:$E2
    beq @loc_C08C52
    rep #$10
    .i16
    ldx z:$D4
    lda f:actors+32,x
    stz z:$84
    cmp #$7F
    bcc @loc_C08C29
    cmp #$82
    bcs @loc_C08C29
    stz z:$86
    lda f:actors+34,x
    cmp #$7F
    bcc @loc_C08C43
    cmp #$82
    bcs @loc_C08C43
    lda #$08
    trb z:$E2
    rts
@loc_C08C29:
    bcs @loc_C08C2F
    lda #$82
    bra @loc_C08C31
@loc_C08C2F:
    lda #$02
@loc_C08C31:
    sta z:$84
    lda f:actors+34,x
    stz z:$86
    cmp #$7F
    bcc @loc_C08C43
    cmp #$82
    bcs @loc_C08C43
    bra @loc_C08C4D
@loc_C08C43:
    bcs @loc_C08C49
    lda #$82
    bra @loc_C08C4B
@loc_C08C49:
    lda #$02
@loc_C08C4B:
    sta z:$86
@loc_C08C4D:
    jsr sub_C0D1F9
    sec
    rts
@loc_C08C52:
    lda #$10
    bit z:$E2
    beq @loc_C08C77
    lda z:$F4
    and #$03
    bne @loc_C08C76
    dec a:$105A
    bne @loc_C08C76
    lda #$10
    trb z:$E2
    lda z:$22
    sta a:TS
    lda z:$23
    sta a:CGADSUB
    lda #$E0
    sta a:COLDATA
@loc_C08C76:
    rts
@loc_C08C77:
    rts

sub_C08C78:
    sep #$20
    .a8
    lda z:$8C
    bne @loc_C08C7F
    rts
@loc_C08C7F:
    lda z:$E3
    bit #$06
    beq @loc_C08D02
    bit #$04
    beq @loc_C08C8D
    lda #$0C
    sta z:$E7
@loc_C08C8D:
    rep #$20
    .a16
    lda z:$F6
    inc a
    and #$03FF
    sta z:$F6
    lda z:$F4
    lsr a
    bcs @loc_C08CA5
    sep #$10
    .i8
    ldx #$00
    ldy #$02
    jsr sub_C08455
@loc_C08CA5:
    sep #$10
    lda z:$8E
    dec a
    sta z:$8E
    sep #$20
    .a8
    bne @loc_C08CFF
    lda #$0D
    stz a:soundOperands+1
    lda z:$E3
    stz z:$E3
    and #$02
    cmp #$02
    bcs @loc_C08CC1
    lda #$03
@loc_C08CC1:
    sta a:soundOperands
    ror z:$E3
    bmi @loc_C08CD1
    lda #$0B
    sta a:soundOperands+1
    lda #$40
    tsb z:$E3
@loc_C08CD1:
    stz z:$8C
    lda z:$E3
    asl a
    rol a
    rol a
    and #$03
    sta f:eventFlags+2
    lda #$01
    sta a:soundCommand
    lda #$0F
    sta a:soundOperands+2
    stz a:NMITIMEN
    bit z:$E3
    bvc @loc_C08CF3
    jsl World_LoadPaletteFar
@loc_C08CF3:
    jsl Sound_Command
    sep #$20
    lda #$B1
    sta a:NMITIMEN
    rts
@loc_C08CFF:
    jmp sub_C08F24
@loc_C08D02:
    lsr a
    bcs @loc_C08D08
    brl @loc_C08D8E
@loc_C08D08:
    rep #$20
    .a16
    lda z:$8E
    dec a
    sta z:$8E
    sep #$20
    .a8
    bne @loc_C08D1A
    lda #$80
    sta z:$F2
    jmp sub_C0824E
@loc_C08D1A:
    lda z:$8F
    lsr a
    lda z:$8E
    bcs @loc_C08D2A
    cmp #$40
    bcs @loc_C08D2A
    lsr a
    lsr a
    sta a:INIDISP
@loc_C08D2A:
    lda z:$8F
    lsr a
    lda z:$8E
    ror a
    sta a:WRMPYA
    lda #$D0
    sta a:WRMPYB
    lda #$10
    clc
    nop
    nop
    adc a:RDMPYH
    sta z:$F8
    rep #$30
    .a16
    .i16
    lda z:$8E
    stz z:$00
    bit #$0100
    beq @loc_C08D4F
    dec z:$00
@loc_C08D4F:
    bit #$0080
    beq @loc_C08D57
    eor #$007F
@loc_C08D57:
    and #$007F
    asl a
    asl a
    tax
    lda a:$FD22,x
    lsr a
    bit z:$00
    bpl @loc_C08D68
    eor #$FFFF
@loc_C08D68:
    clc
    adc z:$96
    and #$03FF
    sta z:$F6
    jsr sub_C08DEE
    sep #$30
    .a8
    .i8
    lda z:$8F
    lsr a
    ror a
    eor z:$8E
    eor #$80
    lsr a
    lsr a
    and #$20
    tax
    ldy #$02
    lda z:$F4
    bit #$01
    beq @loc_C08D8B
    rts
@loc_C08D8B:
    jmp sub_C08455
@loc_C08D8E:
    rep #$20
    .a16
    sep #$10
    lda z:$F6
    sec
    sbc #$0004
    sta z:$F6
    lda z:$8E
    sec
    sbc #$0001
    sta z:$8E
    bcs @loc_C08DAC
    ldx #$00
    stx z:$8C
    jmp sub_C0824E
@loc_C08DAB:
    rts
@loc_C08DAC:
    sta z:$8E
    cmp #$0100
    sep #$20
    .a8
    bcc @loc_C08DB9
    eor #$FF
    bra @loc_C08DC4
@loc_C08DB9:
    cmp #$40
    bcs @loc_C08DC4
    pha
    lsr a
    lsr a
    sta a:INIDISP
    pla
@loc_C08DC4:
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    tax
    lda a:$FD22,x
    cmp #$0100
    sep #$30
    .a8
    .i8
    bne @loc_C08DD7
    lda #$FF
@loc_C08DD7:
    sta a:WRMPYA
    lda #$F8
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
    ora #$01
    sta z:$90
    lda z:$8F
    beq @loc_C08DAB

sub_C08DEE:
    rep #$30
    .a16
    .i16
    lda z:$84
    clc
    adc z:$86
    tax
    lda z:$88
    clc
    adc z:$8A
    sep #$20
    .a8
    sta z:$8A
    xba
    sta z:$00
    rep #$20
    .a16
    txa
    sep #$30
    .a8
    .i8
    sta z:$86
    lda #$00
    xba
    and #$0F
    bit z:$8D
    rep #$20
    .a16
    bpl @loc_C08E18
    eor #$FFFF
    inc a
@loc_C08E18:
    sta z:$66
    lda #$0000
    sep #$20
    .a8
    lda z:$00
    and #$0F
    bit z:$8D
    rep #$20
    .a16
    bvc @loc_C08E2D
    eor #$FFFF
    inc a
@loc_C08E2D:
    sta z:$68
    sep #$10
    rep #$20
    lda #$0000
    tax
    tay
    jmp loc_C08648

sub_C08E3B:
    sep #$20
    .a8
    lda #$01
    sta z:$8C
    stz z:$8D
    lda z:$E3
    bit #$06
    beq @loc_C08E68
    lda #$03
    sta z:$8F
    lda #$FF
    sta z:$8E
    lda #$E0
    sta z:$F8
    stz z:$F2
    lda #$80
    sta z:$86
    rep #$20
    .a16
    lda z:$FA
    sta z:$84
    lda z:$FC
    sta z:$88
    stz z:$8A
    rts
@loc_C08E68:
    lsr a
    bcc loc_C08E92
    jsr sub_C08E9E
    sep #$20
    .a8
    stz z:$F2
    bit z:$8D
    bmi @loc_C08E7A
    bvc @loc_C08E82
    bvs @loc_C08E7E
@loc_C08E7A:
    bvc @loc_C08E86
    bvs @loc_C08E8A
@loc_C08E7E:
    lda #$03
    bra @loc_C08E8C
@loc_C08E82:
    lda #$02
    bra @loc_C08E8C
@loc_C08E86:
    lda #$01
    bra @loc_C08E8C
@loc_C08E8A:
    lda #$00
@loc_C08E8C:
    sta z:$F7
    jmp sub_C0900A

sub_C08E91:
    rts

loc_C08E92:
    jsr sub_C08E9E
    lda z:$00
    sta z:$84
    lda z:$02
    sta z:$88
    rts

sub_C08E9E:
    rep #$20
    .a16
    lda a:$0110
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:$04
    lda a:$0111
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:$06
    lda z:$FA
    sec
    sbc z:$04
    bcs @loc_C08ECE
    eor #$FFFF
    inc a
    cmp #$0800
    bcc @loc_C08ED7
    eor #$0FFF
    inc a
    bra @loc_C08EDB
@loc_C08ECE:
    cmp #$0800
    bcc @loc_C08EDB
    eor #$0FFF
    inc a
@loc_C08ED7:
    sta z:$00
    bra @loc_C08EE4
@loc_C08EDB:
    sta z:$00
    lda z:$8D
    eor #$0080
    sta z:$8D
@loc_C08EE4:
    lda z:$FC
    sec
    sbc z:$06
    bcs @loc_C08EFA
    eor #$FFFF
    inc a
    cmp #$0800
    bcc @loc_C08F03
    eor #$0FFF
    inc a
    bra @loc_C08F07
@loc_C08EFA:
    cmp #$0800
    bcc @loc_C08F07
    eor #$0FFF
    inc a
@loc_C08F03:
    sta z:$02
    bra @loc_C08F10
@loc_C08F07:
    sta z:$02
    lda z:$8D
    eor #$0040
    sta z:$8D
@loc_C08F10:
    lda z:$00
    lsr a
    sta z:$84
    lda z:$02
    lsr a
    sta z:$88
    stz z:$86
    stz z:$8A
    lda #$01FF
    sta z:$8E
    rts

sub_C08F24:
    rep #$30
    .a16
    .i16
    lda z:$F6
    and #$00FF
    asl a
    tax
    eor #$01FE
    inc a
    inc a
    tay
    lda z:$F6
    bit #$0100
    beq @loc_C08F3E
    phy
    phx
    ply
    plx
@loc_C08F3E:
    lda a:$FD22,x
    sta z:$00
    lda a:$FD22,y
    sta z:$02
    sep #$20
    .a8
    lda z:$8E
    and #$07
    bne @loc_C08F52
    dec z:$F8
@loc_C08F52:
    lda z:$8E
    and #$07
    bne @loc_C08F6B
    lda z:$86
    beq @loc_C08F6B
    dec a
    sta z:$86
    cmp #$10
    bne @loc_C08F6B
    lda #$01
    sta z:$F2
    lda #$0E
    sta z:$51
@loc_C08F6B:
    lda z:$86
    sta a:WRMPYA
    lda z:$01
    beq @loc_C08F78
    lda z:$86
    bra @loc_C08F84
@loc_C08F78:
    lda z:$00
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
@loc_C08F84:
    sta z:$00
    lda z:$03
    beq @loc_C08F8E
    lda z:$86
    bra @loc_C08F9A
@loc_C08F8E:
    lda z:$02
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
@loc_C08F9A:
    sta z:$02
    stz z:$01
    stz z:$03
    rep #$20
    .a16
    lda z:$F6
    and #$0300
    beq @loc_C08FD7
    cmp #$0100
    bne @loc_C08FB8
    lda z:$02
    eor #$FFFF
    inc a
    sta z:$02
    bra @loc_C08FD7
@loc_C08FB8:
    cmp #$0300
    bne @loc_C08FC7
    lda z:$00
    eor #$FFFF
    inc a
    sta z:$00
    bra @loc_C08FD7
@loc_C08FC7:
    lda z:$02
    eor #$FFFF
    inc a
    sta z:$02
    lda z:$00
    eor #$FFFF
    inc a
    sta z:$00
@loc_C08FD7:
    lda z:$84
    clc
    adc z:$00
    sta z:$FA
    lda z:$88
    clc
    adc z:$02
    sta z:$FC
    sep #$20
    .a8
    rep #$10
    phb
    lda #$7E
    pha
    plb
    jsr sub_C08FF3
    plb
    rts

sub_C08FF3:
    rep #$20
    .a16
    lda z:$8A
    clc
    adc #$002D
    and #$03FF
    sta z:$8A
    tax
    sep #$20
    .a8
    lda a:$E800,x
    sta a:$EC00,x
    rts
