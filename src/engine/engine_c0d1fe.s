; engine/engine_c0d1fe.s
; C0:D1FE-C0:E1A8  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export sub_C0D5C0, loc_C0DA81, sub_C0DB1E, sub_C0DCDC, sub_C0DF51, sub_C0DFD4, sub_C0E00C
.export sub_C0E034, sub_C0E1A2

sub_C0D1FE:
    rep #$10
    .i16
    sep #$20
    .a8
    bit z:$5C
    bpl @loc_C0D207
    rts
@loc_C0D207:
    ldx #$0600
@loc_C0D20A:
    phx
    jsr sub_C0D229
    rep #$30
    .a16
    plx
    txa
    clc
    adc #$0200
    tax
    sep #$20
    .a8
    bit z:$ED
    bmi @loc_C0D223
    cpx #$1800
    bcc @loc_C0D20A
    rts
@loc_C0D223:
    cpx #$0C00
    bcc @loc_C0D20A
    rts

sub_C0D229:
    sep #$20
    .a8
    stx z:$10
    lda a:$E000,x
    bne @loc_C0D233
@loc_C0D232:
    rts
@loc_C0D233:
    bmi @loc_C0D232
    lda a:$E036,x
    beq @loc_C0D243
    dec a:$E037,x
    bmi @loc_C0D240
    rts
@loc_C0D240:
    sta a:$E037,x
@loc_C0D243:
    lda a:$E060,x
    bmi @loc_C0D250
    lda a:$E008,x
    beq @loc_C0D250
    jsr sub_C0D2C2
@loc_C0D250:
    lda a:$E006,x
    sta z:$1E
    lda a:$E007,x
    sta z:$1F
    ldy z:$A8
    sty z:$16
    ldy z:$AA
    sty z:$18
    lda a:$E089,x
    and #$03
    inc a
    asl a
    asl a
    clc
    adc #$06
    sta z:$1A
    lda a:$E00B,x
    sta z:$1B
    bpl @loc_C0D27E
    ldy z:$AC
    sty z:$16
    ldy z:$AE
    sty z:$18
@loc_C0D27E:
    rep #$20
    .a16
    lda a:$E002,x
    sta z:$12
    lda a:$E004,x
    sta z:$14
    jsr sub_C0D2E0
    sep #$20
    .a8
    lda z:$1F
    ora z:$1E
    bne @loc_C0D296
    rts
@loc_C0D296:
    ldx z:$10
    sep #$20
    bit z:$ED
    bpl @loc_C0D2A4
    lda a:$E074,x
    asl a
    bcc @loc_C0D2BE
@loc_C0D2A4:
    jsr sub_C0D74F
    bcs @loc_C0D2C1
    sep #$20
    rep #$10
    .i16
    ldx z:$10
    lda z:$00
    and #$04
    bne @loc_C0D2BE
    lda z:$01
    and #$07
    beq @loc_C0D2BE
    sta a:$E08E,x
@loc_C0D2BE:
    jsr sub_C0D890
@loc_C0D2C1:
    rts

sub_C0D2C2:
    bmi @loc_C0D2D1
    clc
    adc a:$E045,x
    bpl @loc_C0D2DC
    stz a:$E008,x
    .a8
    lda #$7F
    bra @loc_C0D2DC
@loc_C0D2D1:
    clc
    adc a:$E045,x
    bpl @loc_C0D2DC
    stz a:$E008,x
    lda #$00
@loc_C0D2DC:
    sta a:$E045,x
    rts

sub_C0D2E0:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:$10
    lda a:$E029,x
    beq @loc_C0D316
    bit #$01
    beq @loc_C0D2F3
    and #$8A
    stz z:$1E
@loc_C0D2F3:
    bit #$02
    beq @loc_C0D2FB
    and #$85
    stz z:$1F
@loc_C0D2FB:
    bit #$04
    beq @loc_C0D306
    xba
    lda a:$E03A,x
    sta z:$1E
    xba
@loc_C0D306:
    bit #$08
    beq @loc_C0D311
    xba
    lda a:$E03B,x
    sta z:$1F
    xba
@loc_C0D311:
    and #$80
    sta a:$E029,x
@loc_C0D316:
    sep #$20
    lda a:$E060,x
    bne @loc_C0D38E
    lda a:$E01C,x
    bne @loc_C0D38E
    lda z:$F1
    bmi @loc_C0D38E
    lda z:$D0
    beq @loc_C0D339
    cpx #$0600
    bcc @loc_C0D335
    cpx z:$3A
    beq @loc_C0D38E
    bne @loc_C0D359
@loc_C0D335:
    cpx z:$D4
    beq @loc_C0D38E
@loc_C0D339:
    lda a:$E01B,x
    bne @loc_C0D345
    lda a:$E01A,x
    cmp #$02
    bcc @loc_C0D359
@loc_C0D345:
    lda z:$1E
    beq @loc_C0D34F
    asl a
    lda #$02
    ror a
    sta z:$1E
@loc_C0D34F:
    lda z:$1F
    beq @loc_C0D359
    asl a
    lda #$02
    ror a
    sta z:$1F
@loc_C0D359:
    lda a:$E048,x
    sta z:$00
    and #$F0
    beq @loc_C0D38E
    cmp #$D0
    bne @loc_C0D372
    bit a:$E071,x
    bpl @loc_C0D38E
    lda z:$D0
    bne @loc_C0D38E
    brl @loc_C0D449
@loc_C0D372:
    cmp #$20
    beq @loc_C0D391
    cmp #$30
    beq @loc_C0D3DD
    cmp #$40
    bne @loc_C0D38E
    lda z:$00
    and #$0F
    ora #$70
    cmp z:$95
    beq @loc_C0D38E
    ora #$80
    jsl Field_QueueActorSoundIfIdleFar
@loc_C0D38E:
    brl sub_C0D482
@loc_C0D391:
    lda z:$F4
    and #$04
    beq @loc_C0D3B1
    lda #$02
    and z:$00
    beq @loc_C0D3AE
    lda z:$F4
    lsr a
    bcs @loc_C0D3AE
    lsr z:$00
    lda z:$1E
    beq @loc_C0D3AE
    bcs @loc_C0D3AC
    eor #$80
@loc_C0D3AC:
    sta z:$1F
@loc_C0D3AE:
    brl sub_C0D482
@loc_C0D3B1:
    lda z:$00
    and #$02
    beq @loc_C0D3D6
    lda z:$1E
    beq @loc_C0D3D3
@loc_C0D3BB:
    stz z:$1E
    stz z:$1F
    bit z:$95
    bmi @loc_C0D3D3
    lda a:$E02C,x
    beq @loc_C0D3D3
    lda z:$F4
    and #$07
    bne @loc_C0D3D3
    lda #$EF
    jsr Field_QueueActorSound
@loc_C0D3D3:
    brl sub_C0D482
@loc_C0D3D6:
    lda z:$1F
    bne @loc_C0D3BB
    brl sub_C0D482
@loc_C0D3DD:
    lda z:$00
    pha
    jsr sub_C0D482
    sep #$20
    pla
    and #$0F
    pha
    lsr a
    lsr a
    inc a
    sta z:$00
    pla
    and #$03
    beq @loc_C0D435
    dec a
    beq @loc_C0D421
    dec a
    beq @loc_C0D40D
    lda z:$1E
    bpl @loc_C0D400
    eor #$7F
    inc a
@loc_C0D400:
    clc
    adc z:$00
    bpl @loc_C0D40A
    eor #$7F
    inc a
    ora #$80
@loc_C0D40A:
    sta z:$1E
    rts
@loc_C0D40D:
    lda z:$1E
    bpl @loc_C0D414
    eor #$7F
    inc a
@loc_C0D414:
    sec
    sbc z:$00
    bpl @loc_C0D41E
    eor #$7F
    inc a
    ora #$80
@loc_C0D41E:
    sta z:$1E
    rts
@loc_C0D421:
    lda z:$1F
    bpl @loc_C0D428
    eor #$7F
    inc a
@loc_C0D428:
    clc
    adc z:$00
    bpl @loc_C0D432
    eor #$7F
    inc a
    ora #$80
@loc_C0D432:
    sta z:$1F
    rts
@loc_C0D435:
    lda z:$1F
    bpl @loc_C0D43C
    eor #$7F
    inc a
@loc_C0D43C:
    sec
    sbc z:$00
    bpl @loc_C0D446
    eor #$7F
    inc a
    ora #$80
@loc_C0D446:
    sta z:$1F
    rts
@loc_C0D449:
    lda a:$E01C,x
    ora a:$E045,x
    bne @loc_C0D479
    rep #$20
    .a16
    lda a:$E05B,x
    sta z:$D4
    stx z:$3A
    stz z:$1E
    stz a:$E006,x
    lda a:$E048,x
    stz a:$E048,x
    pha
    and #$000F
    sta z:$00
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    and #$0FF0
    ora z:$00
    jsl Event_TriggerFar
@loc_C0D479:
    rts

loc_C0D47A:
    sep #$20
    .a8
    lda #$00
    sta a:$E029,x
    rts

sub_C0D482:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:$10
    cpx #$0600
    bcs loc_C0D47A
    lda a:$E01C,x
    ora a:$E060,x
    bne loc_C0D47A
    lda a:$E02F,x
    bne @loc_C0D4F8
    lda a:$E067,x
    bne loc_C0D47A
    rep #$20
    .a16
    lda a:$E190,x
    bit #$4160
    bne loc_C0D47A
    bit #$8404
    sep #$20
    .a8
    beq @loc_C0D4B3
    brl @loc_C0D531
@loc_C0D4B3:
    lda a:$E01D,x
    bit #$30
    beq @loc_C0D4C1
    and #$80
    sta a:$E01D,x
    bra @loc_C0D4E0
@loc_C0D4C1:
    lda a:$E006,x
    beq @loc_C0D4D0
    bmi @loc_C0D4CC
    lda #$02
    bra @loc_C0D4DD
@loc_C0D4CC:
    lda #$82
    bra @loc_C0D4DD
@loc_C0D4D0:
    lda a:$E007,x
    beq @loc_C0D4E0
    bmi @loc_C0D4DB
    lda #$01
    bra @loc_C0D4DD
@loc_C0D4DB:
    lda #$00
@loc_C0D4DD:
    sta a:$E010,x
@loc_C0D4E0:
    lda z:$1E
    bne @loc_C0D4FE
    lda z:$1F
    bne @loc_C0D4FE
    lda a:$E029,x
    bmi @loc_C0D52A
    bit z:$ED
    bpl @loc_C0D4FA
    lda a:$E1ED,x
    bne @loc_C0D4FA
    lda #$03
@loc_C0D4F8:
    bra @loc_C0D526
@loc_C0D4FA:
    lda #$00
    bra @loc_C0D526
@loc_C0D4FE:
    xba
    lda a:$E029,x
    bpl @loc_C0D50B
    stz a:$E029,x
    lda #$08
    bne @loc_C0D526
@loc_C0D50B:
    bit z:$ED
    bpl @loc_C0D51B
    lda a:$E01A,x
    ora a:$E01B,x
    beq @loc_C0D51B
    lda #$04
    bra @loc_C0D526
@loc_C0D51B:
    xba
    and #$7F
    cmp #$03
    lda #$01
    bcc @loc_C0D526
    lda #$02
@loc_C0D526:
    sta a:$E011,x
    rts
@loc_C0D52A:
    stz a:$E029,x
    lda #$08
    bne @loc_C0D526
@loc_C0D531:
    lda z:$FF
    bne @loc_C0D57C
    lda a:$E191,x
    bpl @loc_C0D556
    lda z:$1E
    asl a
    cmp #$06
    bcc @loc_C0D548
    lda #$04
    asl z:$1E
    ror a
    sta z:$1E
@loc_C0D548:
    lda z:$1F
    asl a
    cmp #$06
    bcc @loc_C0D556
    lda #$04
    asl z:$1F
    ror a
    sta z:$1F
@loc_C0D556:
    lda a:$E190,x
    ora a:$E191,x
    bit #$04
    beq @loc_C0D57C
    lda z:$1E
    asl a
    cmp #$04
    bcc @loc_C0D56E
    lda #$02
    asl z:$1E
    ror a
    sta z:$1E
@loc_C0D56E:
    lda z:$1F
    asl a
    cmp #$04
    bcc @loc_C0D57C
    lda #$02
    asl z:$1F
    ror a
    sta z:$1F
@loc_C0D57C:
    lda a:$E006,x
    beq @loc_C0D58B
    bmi @loc_C0D587
    lda #$02
    bra @loc_C0D598
@loc_C0D587:
    lda #$82
    bra @loc_C0D598
@loc_C0D58B:
    lda a:$E007,x
    beq @loc_C0D59B
    bmi @loc_C0D596
    lda #$01
    bra @loc_C0D598
@loc_C0D596:
    lda #$00
@loc_C0D598:
    sta a:$E010,x
@loc_C0D59B:
    lda a:$E191,x
    bpl @loc_C0D5AC
    lda z:$1E
    ora z:$1F
    cmp #$01
    lda #$00
    rol a
    brl @loc_C0D526
@loc_C0D5AC:
    bit #$04
    beq @loc_C0D5B5
    lda #$04
    brl @loc_C0D526
@loc_C0D5B5:
    lda z:$1E
    ora z:$1F
    beq @loc_C0D5BD
    lda #$04
@loc_C0D5BD:
    brl @loc_C0D526

sub_C0D5C0:
    sep #$20
    .a8
    bit z:$F1
    bvc @loc_C0D5C7
    rts
@loc_C0D5C7:
    phb
    lda #$7E
    pha
    plb
    jsl Party_UpdateObjectContacts
    rep #$10
    .i16
    ldx #$0000
    jsr sub_C0D5ED
    rep #$10
    ldx #$0200
    jsr sub_C0D5ED
    rep #$10
    ldx #$0400
    jsr sub_C0D5ED
    jsr sub_C0D1FE
    plb
    rts

sub_C0D5ED:
    sep #$20
    .a8
    rep #$10
    .i16
    stx z:$10
    lda a:$E00F,x
    beq @loc_C0D5FB
    bmi @loc_C0D5FB
@loc_C0D5FA:
    rts
@loc_C0D5FB:
    lda a:$E000,x
    beq @loc_C0D5FA
    bmi @loc_C0D5FA
    lda a:$E036,x
    beq @loc_C0D610
    dec a:$E037,x
    bmi @loc_C0D60D
    rts
@loc_C0D60D:
    sta a:$E037,x
@loc_C0D610:
    lda a:$E060,x
    bmi @loc_C0D61D
    lda a:$E008,x
    beq @loc_C0D61D
    jsr sub_C0D2C2
@loc_C0D61D:
    lda a:$E006,x
    sta z:$1E
    lda a:$E007,x
    sta z:$1F
    ldy z:$A8
    sty z:$16
    ldy z:$AA
    sty z:$18
    lda #$0C
    sta z:$1A
    lda a:$E00B,x
    sta z:$1B
    bpl @loc_C0D642
    ldy z:$AC
    sty z:$16
    ldy z:$AE
    sty z:$18
@loc_C0D642:
    rep #$20
    .a16
    lda a:$E002,x
    sta z:$12
    lda a:$E004,x
    sta z:$14
    jsr sub_C0D2E0
    sep #$20
    .a8
    lda z:$1F
    ora z:$1E
    beq @loc_C0D65C
    jsr sub_C0D65D
@loc_C0D65C:
    rts

sub_C0D65D:
    jsr sub_C0D6C8
    jsr sub_C0D74F
    bcs @loc_C0D6B1
    rep #$10
    .i16
    sep #$20
    .a8
    ldx z:$10
    lda z:$FF
    ora z:$D0
    bne @loc_C0D695
    lda a:$E02C,x
    beq @loc_C0D695
    lda a:$E00E,x
    bmi @loc_C0D695
    lda z:$06
    cmp a:$E04C,x
    beq @loc_C0D688
    sta a:$E04B,x
    sta a:$E04C,x
@loc_C0D688:
    lda z:$01
    and #$10
    beq @loc_C0D695
    stx z:$D4
    lda #$80
    sta a:$E04A,x
@loc_C0D695:
    lda #$00
    sta a:$E02D,x
    lda z:$00
    and #$04
    bne @loc_C0D6A9
    lda z:$01
    and #$07
    beq @loc_C0D6A9
    sta a:$E08E,x
@loc_C0D6A9:
    jsr sub_C0D890
    jsr sub_C0DA6E
    clc
    rts
@loc_C0D6B1:
    rep #$10
    sep #$20
    ldx z:$10
    lda a:$E02C,x
    ora a:$E00A,x
    bne @loc_C0D6C6
    lda a:$E02D,x
    inc a
    sta a:$E02D,x
@loc_C0D6C6:
    sec
    rts

sub_C0D6C8:
    sep #$30
    .a8
    .i8
    lda z:$FF
    beq @loc_C0D6CF
    rts
@loc_C0D6CF:
    lda z:$1E
    beq @loc_C0D70E
    jsr sub_C0D962
    bcc @loc_C0D70E
    sep #$20
    rep #$10
    .i16
    ldx z:$10
    lda a:$E02C,x
    bne @loc_C0D6E7
    stz z:$1E
    bra @loc_C0D70E
@loc_C0D6E7:
    lda z:$11
    beq @loc_C0D702
    cmp #$02
    beq @loc_C0D6FA
    ldx #$0000
    jsr sub_C0D9AE
    ldx #$0200
    bra @loc_C0D70B
@loc_C0D6FA:
    ldx #$0000
    jsr sub_C0D9AE
    bra @loc_C0D708
@loc_C0D702:
    ldx #$0200
    jsr sub_C0D9AE
@loc_C0D708:
    ldx #$0400
@loc_C0D70B:
    jsr sub_C0D9AE
@loc_C0D70E:
    sep #$20
    lda z:$1F
    beq @loc_C0D74B
    jsr sub_C0D9E8
    bcc @loc_C0D74B
    sep #$20
    rep #$10
    ldx z:$10
    lda a:$E02C,x
    beq @loc_C0D74C
    lda z:$11
    beq @loc_C0D73F
    cmp #$02
    beq @loc_C0D737
    ldx #$0000
    jsr sub_C0DA34
    ldx #$0200
    bra @loc_C0D748
@loc_C0D737:
    ldx #$0000
    jsr sub_C0DA34
    bra @loc_C0D745
@loc_C0D73F:
    ldx #$0200
    jsr sub_C0DA34
@loc_C0D745:
    ldx #$0400
@loc_C0D748:
    jmp sub_C0DA34
@loc_C0D74B:
    rts
@loc_C0D74C:
    stz z:$1F
    rts

sub_C0D74F:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$7F
    sta z:$0F
    sta z:$0C
    lda z:$1B
    bmi @loc_C0D769
    ldx #$0000
    stx z:$0A
    ldx #$B800
    stx z:$0D
    bra @loc_C0D773
@loc_C0D769:
    ldx #$4000
    stx z:$0A
    ldx #$BC00
    stx z:$0D
@loc_C0D773:
    ldx #$0000
    stx z:$1C
    sep #$20
    lda z:$11
    cmp #$06
    bcs @loc_C0D7AA
    lda a:$CF01
    lsr a
    bcs @loc_C0D7A7
    lda z:$FF
    bit #$20
    beq @loc_C0D792
    lda z:$E1
    cmp #$05
    bcc @loc_C0D7A7
@loc_C0D792:
    lda z:$F1
    ora z:$4E
    bmi @loc_C0D7A7
    lda z:$D0
    beq @loc_C0D7AA
    lda a:$E00E
    ora a:$E20E
    ora a:$E40E
    bpl @loc_C0D7AA
@loc_C0D7A7:
    brl @loc_C0D7F3
@loc_C0D7AA:
    jsl Map_TestActorStep
    bcc @loc_C0D7B7
    rts
@loc_C0D7B1:
    rep #$20
    .a16
    stz z:$1E
    sec
    rts
@loc_C0D7B7:
    sep #$20
    .a8
    lda z:$11
    cmp #$06
    bcs @loc_C0D7F3
    lda z:$1C
    beq @loc_C0D7DA
    lda z:$1E
    beq @loc_C0D7F3
    lda z:$1F
    sta z:$1C
    stz z:$1F
    jsr sub_C0D6C8
    bcs @loc_C0D7B1
    sep #$20
    lda z:$1C
    sta z:$1F
    bra @loc_C0D7F3
@loc_C0D7DA:
    lda z:$1D
    beq @loc_C0D7F3
    lda z:$1F
    beq @loc_C0D7F3
    lda z:$1E
    sta z:$1D
    stz z:$1E
    jsr sub_C0D6C8
    bcs @loc_C0D7B1
    sep #$20
    lda z:$1D
    sta z:$1E
@loc_C0D7F3:
    sep #$20
    rep #$10
    lda z:$1E
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @loc_C0D80D
    clc
    adc z:$12
    cmp z:$C0
    bcc @loc_C0D818
    sbc z:$C0
    bra @loc_C0D818
@loc_C0D80D:
    eor #$FFFF
    sec
    adc z:$12
    bpl @loc_C0D818
    clc
    adc z:$C0
@loc_C0D818:
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$08
    sep #$20
    .a8
    lda z:$1F
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @loc_C0D836
    clc
    adc z:$14
    cmp z:$C2
    bcc @loc_C0D841
    sbc z:$C2
    bra @loc_C0D841
@loc_C0D836:
    eor #$FFFF
    sec
    adc z:$14
    bpl @loc_C0D841
    clc
    adc z:$C2
@loc_C0D841:
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:$08
    sta z:$08
    tay
    lda [$0A],y
    and #$00FF
    sta z:$06
    asl a
    asl a
    tay
    lda [$0D],y
    sta z:$00
    iny
    iny
    lda [$0D],y
    sta z:$04
    sep #$20
    .a8
    lda z:$00
    and #$08
    beq @loc_C0D876
    and z:$1B
    bne @loc_C0D88E
    lda z:$1B
    eor #$88
    and #$F8
    sta z:$1B
    bra @loc_C0D88E
@loc_C0D876:
    lda z:$00
    and #$07
    cmp #$03
    bcc @loc_C0D884
    lda z:$1B
    and #$F7
    bra @loc_C0D88C
@loc_C0D884:
    sta z:$00
    lda z:$1B
    and #$F0
    ora z:$00
@loc_C0D88C:
    sta z:$1B
@loc_C0D88E:
    clc
    rts

sub_C0D890:
    sep #$20
    .a8
    .i16
    cpx #$0600
    bcs @loc_C0D8AE
    lda z:$1B
    and #$08
    beq @loc_C0D8AE
    lda a:$E02C,x
    bne @loc_C0D8AE
    phx
    ldx z:$BA
    asl z:$1B
    lda a:$E00B,x
    asl a
    ror z:$1B
    plx
@loc_C0D8AE:
    lda z:$1B
    sta a:$E00B,x
    lda z:$04
    cmp a:$E04D,x
    beq @loc_C0D8C5
    sta a:$E04D,x
    sta a:$E048,x
    lda z:$05
    sta a:$E049,x
@loc_C0D8C5:
    lda z:$1E
    sta z:$84
    beq @loc_C0D912
    bmi @loc_C0D8DE
    rep #$20
    .a16
    and #$007F
    clc
    adc a:$E002,x
    cmp z:$C0
    bcc @loc_C0D8EF
    sbc z:$C0
    bra @loc_C0D8EF
@loc_C0D8DE:
    rep #$20
    and #$007F
    eor #$FFFF
    sec
    adc a:$E002,x
    bpl @loc_C0D8EF
    clc
    adc z:$C0
@loc_C0D8EF:
    sta a:$E002,x
    cpx #$0600
    bcs @loc_C0D90E
    sec
    sbc z:$16
    bcs @loc_C0D8FE
    adc z:$C0
@loc_C0D8FE:
    bit z:$1D
    bpl @loc_C0D909
    cmp #$0038
    bcs @loc_C0D90E
    bcc @loc_C0D912
@loc_C0D909:
    cmp #$00C8
    bcs @loc_C0D912
@loc_C0D90E:
    sep #$20
    .a8
    stz z:$84
@loc_C0D912:
    sep #$20
    lda z:$1F
    sta z:$86
    beq @loc_C0D961
    bmi @loc_C0D92D
    rep #$20
    .a16
    and #$007F
    clc
    adc a:$E004,x
    cmp z:$C2
    bcc @loc_C0D93E
    sbc z:$C2
    bra @loc_C0D93E
@loc_C0D92D:
    rep #$20
    and #$007F
    eor #$FFFF
    sec
    adc a:$E004,x
    bpl @loc_C0D93E
    clc
    adc z:$C2
@loc_C0D93E:
    sta a:$E004,x
    cpx #$0600
    bcs @loc_C0D961
    sec
    sbc z:$18
    bcs @loc_C0D94D
    adc z:$C2
@loc_C0D94D:
    bit z:$1E
    bpl @loc_C0D958
    cmp #$0048
    bcs @loc_C0D95D
    bcc @loc_C0D961
@loc_C0D958:
    cmp #$00B0
    bcs @loc_C0D961
@loc_C0D95D:
    sep #$20
    .a8
    stz z:$86
@loc_C0D961:
    rts

sub_C0D962:
    sep #$30
    .a8
    .i8
    lda z:$1E
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @loc_C0D97B
    sta z:$00
    adc z:$12
    cmp z:$C0
    bcc @loc_C0D989
    sbc z:$C0
    bra @loc_C0D989
@loc_C0D97B:
    eor #$FFFF
    inc a
    sta z:$00
    clc
    adc z:$12
    bpl @loc_C0D989
    clc
    adc z:$C0
@loc_C0D989:
    sec
    sbc z:$16
    bcs @loc_C0D990
    adc z:$C0
@loc_C0D990:
    bit z:$1D
    bmi @loc_C0D99B
    cmp #$00C8
    bcs @loc_C0D9A2
    clc
    rts
@loc_C0D99B:
    cmp #$0038
    bcc @loc_C0D9A2
    clc
    rts
@loc_C0D9A2:
    rep #$20
    lda z:$00
    eor #$FFFF
    inc a
    sta z:$00
    sec
    rts

sub_C0D9AE:
    sep #$20
    .a8
    lda a:$E000,x
    beq @loc_C0D9E2
    bmi @loc_C0D9E2
    rep #$20
    .a16
    lda z:$00
    clc
    bpl @loc_C0D9C8
    adc a:$E002,x
    bpl @loc_C0D9D1
    clc
    adc z:$C0
    bra @loc_C0D9D1
@loc_C0D9C8:
    adc a:$E002,x
    cmp z:$C0
    bcc @loc_C0D9D1
    sbc z:$C0
@loc_C0D9D1:
    sec
    sbc z:$16
    bcs @loc_C0D9D8
    adc z:$C0
@loc_C0D9D8:
    cmp #$0038
    bcc @loc_C0D9E3
    cmp #$00C8
    bcs @loc_C0D9E3
@loc_C0D9E2:
    rts
@loc_C0D9E3:
    sep #$20
    .a8
    stz z:$1E
    rts

sub_C0D9E8:
    sep #$30
    .a8
    .i8
    lda z:$1F
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @loc_C0DA01
    sta z:$00
    adc z:$14
    cmp z:$C2
    bcc @loc_C0DA0F
    sbc z:$C2
    bra @loc_C0DA0F
@loc_C0DA01:
    eor #$FFFF
    inc a
    sta z:$00
    clc
    adc z:$14
    bpl @loc_C0DA0F
    clc
    adc z:$C2
@loc_C0DA0F:
    sec
    sbc z:$18
    bcs @loc_C0DA16
    adc z:$C2
@loc_C0DA16:
    bit z:$1E
    bmi @loc_C0DA21
    cmp #$00B0
    bcs @loc_C0DA28
    clc
    rts
@loc_C0DA21:
    cmp #$0048
    bcc @loc_C0DA28
    clc
    rts
@loc_C0DA28:
    rep #$20
    lda z:$00
    eor #$FFFF
    inc a
    sta z:$00
    sec
    rts

sub_C0DA34:
    sep #$20
    .a8
    lda a:$E000,x
    beq @loc_C0DA68
    bmi @loc_C0DA68
    rep #$20
    .a16
    lda z:$00
    clc
    bpl @loc_C0DA4E
    adc a:$E004,x
    bpl @loc_C0DA57
    clc
    adc z:$C2
    bra @loc_C0DA57
@loc_C0DA4E:
    adc a:$E004,x
    cmp z:$C2
    bcc @loc_C0DA57
    sbc z:$C2
@loc_C0DA57:
    sec
    sbc z:$18
    bcs @loc_C0DA5E
    adc z:$C2
@loc_C0DA5E:
    cmp #$0048
    bcc @loc_C0DA69
    cmp #$00B0
    bcs @loc_C0DA69
@loc_C0DA68:
    rts
@loc_C0DA69:
    sep #$20
    .a8
    stz z:$1F
    rts

sub_C0DA6E:
    sep #$30
    .a8
    .i8
    lda z:$FF
    beq @loc_C0DA75
@loc_C0DA74:
    rts
@loc_C0DA75:
    lda a:lastDoor
    ora a:lastDoor+1
    beq @loc_C0DA74
    lda z:$1B
    bmi loc_C0DAB6

loc_C0DA81:
    lda z:$84
    beq @loc_C0DA88
    jsr sub_C0DBDA
@loc_C0DA88:
    sep #$30
    .a8
    .i8
    lda z:$86
    beq @loc_C0DA91
    jsr sub_C0DC18
@loc_C0DA91:
    sep #$30
    lda z:$84
    beq @loc_C0DAA5
    ldx #$20
    jsr sub_C0DAEB
    bcs @loc_C0DAA5
    sta z:$84
    jsr sub_C0DC56
    sep #$30
@loc_C0DAA5:
    lda z:$86
    beq @loc_C0DAB5
    ldx #$30
    jsr sub_C0DAEB
    bcs @loc_C0DAB5
    sta z:$86
    jsr sub_C0DC99
@loc_C0DAB5:
    rts

loc_C0DAB6:
    lda z:$84
    beq @loc_C0DABD
    jsr sub_C0DC56
@loc_C0DABD:
    sep #$30
    .a8
    .i8
    lda z:$86
    beq @loc_C0DAC8
    jsr sub_C0DC99
    sep #$30
@loc_C0DAC8:
    lda z:$84
    beq @loc_C0DADA
    ldx #$00
    jsr sub_C0DAEB
    bcs @loc_C0DADA
    sta z:$84
    jsr sub_C0DBDA
    sep #$30
@loc_C0DADA:
    lda z:$86
    beq @loc_C0DAEA
    ldx #$10
    jsr sub_C0DAEB
    bcs @loc_C0DAEA
    sta z:$86
    jsr sub_C0DC18
@loc_C0DAEA:
    rts

sub_C0DAEB:
    sta z:$00
    lda a:$0A80,x
    bne @loc_C0DAF4
    sec
    rts
@loc_C0DAF4:
    .a8
    cmp #$01
    bne @loc_C0DB0D
    lda z:$00
    and #$7F
    lsr a
    bne @loc_C0DB07
    inc a:$0A81,x
    lda a:$0A81,x
    and #$01
@loc_C0DB07:
    asl a
    asl z:$00
    ror a
    clc
    rts
@loc_C0DB0D:
    cmp #$02
    bne @loc_C0DB15
    lda z:$00
    clc
    rts
@loc_C0DB15:
    lda z:$00
    asl a
    asl a
    asl z:$00
    ror a
    clc
    rts

sub_C0DB1E:
    sep #$30
    .a8
    .i8
    ldx #$00
@loc_C0DB22:
    lda a:$0A82,x
    beq @loc_C0DB3C
    cmp #$01
    bne @loc_C0DB30
    jsr sub_C0DB48
    bra @loc_C0DB3C
@loc_C0DB30:
    cmp #$02
    bne @loc_C0DB39
    jsr sub_C0DB9E
    bra @loc_C0DB3C
@loc_C0DB39:
    jsr sub_C0DB48
@loc_C0DB3C:
    sep #$30
    txa
    clc
    adc #$10
    tax
    cmp #$40
    bcc @loc_C0DB22
    rts

sub_C0DB48:
    rep #$30
    .a16
    .i16
    lda a:$0A8E,x
    clc
    adc a:$0A8A,x
    and #$03FF
    sta a:$0A8A,x
    sta z:$00
    sep #$20
    .a8
    lsr z:$01
    bcc @loc_C0DB62
    eor #$FF
    inc a
@loc_C0DB62:
    rep #$20
    .a16
    and #$00FF
    asl a
    tay
    lda a:$FD22,y
    sep #$30
    .a8
    .i8
    sta a:M7A
    xba
    sta a:M7A
    lda a:$0A8C,x
    sta a:M7B
    lda a:MPYL
    clc
    adc a:$0A86,x
    sta a:$0A86,x
    lda a:MPYM
    ldy a:MPYH
    adc #$00
    beq @loc_C0DB9D
    cmp #$09
    bcc @loc_C0DB95
    lda #$08
@loc_C0DB95:
    lsr z:$01
    bcc loc_C0DBBA
    ora #$80
    bra loc_C0DBBA
@loc_C0DB9D:
    rts

sub_C0DB9E:
    lda a:$0A84,x
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:$0A86,x
    sep #$20
    .a8
    sta a:$0A84,x
    lda a:$0A85,x
    bpl @loc_C0DBB9
    xba
    ora #$80
    bra loc_C0DBBA
@loc_C0DBB9:
    xba

loc_C0DBBA:
    .i8
    cpx #$00
    bne @loc_C0DBC3
    sta z:$84
    jmp sub_C0DBDA
@loc_C0DBC3:
    cpx #$10
    bne @loc_C0DBCC
    sta z:$86
    jmp sub_C0DC18
@loc_C0DBCC:
    cpx #$20
    bne @loc_C0DBD5
    sta z:$84
    jmp sub_C0DC56
@loc_C0DBD5:
    sta z:$86
    jmp sub_C0DC99

sub_C0DBDA:
    sep #$30
    .a8
    .i8
    lda z:$84
    bmi @loc_C0DBFB
    rep #$20
    .a16
    and #$000F
    pha
    clc
    adc z:$A8
    cmp z:$C0
    bcc @loc_C0DBEF
    sbc z:$C0
@loc_C0DBEF:
    sta z:$A8
    pla
    clc
    adc z:$B0
    and #$01FF
    sta z:$B0
    rts
@loc_C0DBFB:
    rep #$20
    and #$007F
    sta z:$00
    lda z:$B0
    sec
    sbc z:$00
    and #$01FF
    sta z:$B0
    lda z:$A8
    sec
    sbc z:$00
    bcs @loc_C0DC15
    adc z:$C0
@loc_C0DC15:
    sta z:$A8
    rts

sub_C0DC18:
    sep #$30
    .a8
    .i8
    lda z:$86
    bmi @loc_C0DC39
    rep #$20
    .a16
    and #$000F
    pha
    clc
    adc z:$AA
    cmp z:$C2
    bcc @loc_C0DC2D
    sbc z:$C2
@loc_C0DC2D:
    sta z:$AA
    pla
    clc
    adc z:$B2
    and #$01FF
    sta z:$B2
    rts
@loc_C0DC39:
    rep #$20
    and #$000F
    sta z:$00
    lda z:$B2
    sec
    sbc z:$00
    and #$01FF
    sta z:$B2
    lda z:$AA
    sec
    sbc z:$00
    bcs @loc_C0DC53
    adc z:$C2
@loc_C0DC53:
    sta z:$AA
    rts

sub_C0DC56:
    sep #$30
    .a8
    .i8
    lda z:$B9
    bne @loc_C0DC5D
    rts
@loc_C0DC5D:
    lda z:$84
    bmi @loc_C0DC7C
    rep #$20
    .a16
    and #$000F
    pha
    clc
    adc z:$AC
    cmp z:$C4
    bcc @loc_C0DC70
    sbc z:$C4
@loc_C0DC70:
    sta z:$AC
    pla
    clc
    adc z:$B4
    and #$01FF
    sta z:$B4
    rts
@loc_C0DC7C:
    rep #$20
    and #$000F
    sta z:$00
    lda z:$B4
    sec
    sbc z:$00
    and #$01FF
    sta z:$B4
    lda z:$AC
    sec
    sbc z:$00
    bcs @loc_C0DC96
    adc z:$C4
@loc_C0DC96:
    sta z:$AC
    rts

sub_C0DC99:
    sep #$30
    .a8
    .i8
    lda z:$B9
    bne @loc_C0DCA0
    rts
@loc_C0DCA0:
    lda z:$86
    bmi @loc_C0DCBF
    rep #$20
    .a16
    and #$000F
    pha
    clc
    adc z:$AE
    cmp z:$C6
    bcc @loc_C0DCB3
    sbc z:$C6
@loc_C0DCB3:
    sta z:$AE
    pla
    clc
    adc z:$B6
    and #$01FF
    sta z:$B6
    rts
@loc_C0DCBF:
    rep #$20
    and #$000F
    sta z:$00
    lda z:$B6
    sec
    sbc z:$00
    and #$01FF
    sta z:$B6
    lda z:$AE
    sec
    sbc z:$00
    bcs @loc_C0DCD9
    adc z:$C6
@loc_C0DCD9:
    sta z:$AE
    rts

sub_C0DCDC:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda a:$E800
    sta z:$BC
@loc_C0DCE8:
    cmp #$31
    bcs @loc_C0DCE8
    lda a:$E804
    sta z:$0F
    jsr sub_C0E1A8
    jsr sub_C0DCFC
    jsr sub_C0DD8B
    plb
    rts

sub_C0DCFC:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$0000
    stz z:$BD
    lda z:$BC
    sta z:$04
    bne @loc_C0DD10
    lda #$80
    trb z:$E8
    rts
@loc_C0DD10:
    jsr sub_C0DD55
    rep #$20
    .a16
    lda z:$0D
    clc
    adc #$0008
    sta z:$0D
    txa
    clc
    adc #$0010
    tax
    sep #$20
    .a8
    dec z:$04
    bne @loc_C0DD10
    lda #$80
    trb z:$E8
    bne @loc_C0DD30
    rts
@loc_C0DD30:
    rep #$20
    .a16
    ldx #$0000
    txy
@loc_C0DD36:
    lda a:$CD70,y
    sta a:$C80A,x
    sep #$20
    .a8
    lda a:$CD72,y
    sta a:$C80C,x
    rep #$20
    .a16
    txa
    clc
    adc #$0010
    tax
    iny
    iny
    iny
    cpy #$0090
    bcc @loc_C0DD36
    rts

sub_C0DD55:
    .i16
    ldy #$0000
    rep #$20
    .a16
    lda [$0D],y
    sta a:$C808,x
    iny
    iny
    lda [$0D],y
    sta a:$C80A,x
    pha
    iny
    iny
    lda [$0D],y
    sta a:$C80C,x
    iny
    iny
    lda [$0D],y
    sta a:$C80E,x
    pla
    sep #$20
    .a8
    lsr a
    sta z:$00
    xba
    and #$80
    ora z:$00
    and #$C0
    sta a:$C807,x
    lda #$01
    sta a:$C800,x
    rts

sub_C0DD8B:
    sep #$20
    .a8
    .i16
    ldx #$0600
    sep #$20
    lda z:$ED
    asl a
    lda #$09
    bcc @loc_C0DD9B
    lda #$03
@loc_C0DD9B:
    ldy #$0000
@loc_C0DD9E:
    pha
    lda z:$BC
    sta z:$0C
    phy
    jsr sub_C0E0EB
    jsr sub_C0DDBE
    rep #$20
    .a16
    ply
    txa
    clc
    adc #$0200
    tax
    sep #$20
    .a8
    pla
    bit z:$5C
    bmi @loc_C0DDBD
    dec a
    bne @loc_C0DD9E
@loc_C0DDBD:
    rts

sub_C0DDBE:
    sep #$20
    .a8
    lda a:$C800,y
    beq @loc_C0DDCD
    bmi @loc_C0DDCF
    jsr sub_C0DDE3
    bcc @loc_C0DDCF
    rts
@loc_C0DDCD:
    clc
    rts
@loc_C0DDCF:
    sep #$20
    dec z:$0C
    beq @loc_C0DDCD
    rep #$20
    .a16
    tya
    clc
    adc #$0010
    tay
    cmp #$0300
    bcc sub_C0DDBE
    rts

sub_C0DDE3:
    sep #$20
    .a8
    lda a:$C807,y
    and #$40
    beq @loc_C0DDF4
    jsl sub_C2C757
    bcs @loc_C0DE00
    bcc @loc_C0DDFF
@loc_C0DDF4:
    jsl sub_C2C757
    bcc @loc_C0DDFF
    jsr sub_C0DF85
    bcs @loc_C0DE00
@loc_C0DDFF:
    rts
@loc_C0DE00:
    sep #$20
    lda a:$C80D,y
    cmp #$57
    bcc @loc_C0DE3B
    cmp #$80
    bcs @loc_C0DE3B
    lda #$80
    sta z:$5C
    rep #$20
    .a16
    lda a:$C80A,y
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sta a:$0300
    lda a:$C80B,y
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sta a:$0302
    lda a:$C80D,y
    and #$00FF
    jsl sub_C20000
    sep #$20
    .a8
    sec
    rts
@loc_C0DE3B:
    lda #$01
    sta a:$E000,x
    stz a:$E001,x
    lda a:$E043,x
    beq @loc_C0DE4B
    jsr sub_C0E2E1
@loc_C0DE4B:
    rep #$20
    .a16
    phx
    phy
    .i16
    ldy #$0030
@loc_C0DE52:
    stz a:$E002,x
    inx
    inx
    dey
    bne @loc_C0DE52
    ply
    plx
    lda a:$C80E,y
    sta a:$E03E,x
    lda a:$C80C,y
    sta a:$E03C,x
    sep #$20
    .a8
    stz a:$E045,x
    stz a:$E060,x
    stz a:$E061,x
    stz a:$E069,x
    stz a:$E100,x
    stz a:$E104,x
    stz a:$E108,x
    xba
    sta a:$E180,x
    asl a
    lda #$D2
    bcs @loc_C0DE89
    inc a
@loc_C0DE89:
    sta a:$E033,x
    lda #$00
    sta a:$E083,x
    jsl Object_LoadTypeRecordFar
    rep #$20
    .a16
    lda f:data_D0FFF0
    sta a:$E02A,x
    lda a:$C80A,y
    and #$007F
    asl a
    sec
    rol a
    asl a
    asl a
    sta a:$E002,x
    lda a:$C80B,y
    and #$007F
    asl a
    sec
    rol a
    asl a
    asl a
    sta a:$E004,x
    tya
    sta a:$E034,x
    txa
    sta a:$C802,y
    sep #$20
    .a8
    lda a:$C807,y
    sta a:$E044,x
    lda #$81
    sta a:$C800,y
    lda a:$E03C,x
    pha
    asl a
    asl a
    asl a
    asl a
    and #$80
    sta a:$E00B,x
    pla
    pha
    asl a
    rol a
    rol a
    and #$03
    cmp #$03
    bne @loc_C0DEEB
    lda #$02
    bra @loc_C0DEF1
@loc_C0DEEB:
    cmp #$02
    bne @loc_C0DEF1
    lda #$82
@loc_C0DEF1:
    sta a:$E010,x
    lda a:$E071,x
    and #$20
    beq @loc_C0DF00
    lda #$00
    sta a:$E010,x
@loc_C0DF00:
    lda #$00
    sta a:$E011,x
    lda #$FF
    sta a:$E030,x
    pla
    bit z:$ED
    bpl @loc_C0DF12
    brl @loc_C0DF45
@loc_C0DF12:
    and #$30
    lsr a
    lsr a
    lsr a
    sta z:$00
    lda a:$E08B,x
    and #$F9
    ora z:$00
    sta a:$E08B,x
    and #$0E
    asl a
    asl a
    asl a
    asl a
    rep #$20
    .a16
    and #$00FF
    inc a
    inc a
    sta a:$E0F8,x
    jsr sub_C0DF55
    rep #$10
    phx
    sep #$20
    .a8
    lda a:$E03D,x
    jsl Ai_StartFar
    plx
    sec
    rts
@loc_C0DF45:
    jsr sub_C0DF55

sub_C0DF48:
    jsl Actor_LoadPaletteFar
    jsr sub_C0E038
    sec
    rts

sub_C0DF51:
    jsr sub_C0DF48
    rtl

sub_C0DF55:
    sep #$20
    .a8
    lda a:$E03C,x
    and #$07
    cmp #$04
    bcs @loc_C0DF71
    lda #$20
    lda a:$E08B,x
    and #$CF
    ora #$20
    sta a:$E08B,x
    jsl Actor_ReadGroundTileFar
    rts
@loc_C0DF71:
    and #$03
    lsr a
    ror a
    ror a
    lsr a
    lsr a
    sta z:$00
    lda a:$E08B,x
    and #$CF
    ora z:$00
    sta a:$E08B,x
    rts

sub_C0DF85:
    sep #$20
    .a8
    lda a:$C80C,y
    and #$08
    bne @loc_C0DFB2
    lda a:$C80A,y
    and #$7F
    sec
    sbc z:$04
    bcs @loc_C0DF9A
    adc z:$9C
@loc_C0DF9A:
    cmp z:$08
    bcs @loc_C0DFB0
    lda a:$C80B,y
    and #$7F
    sec
    sbc z:$05
    bcs @loc_C0DFAA
    adc z:$9D
@loc_C0DFAA:
    cmp z:$09
    bcs @loc_C0DFB0
    sec
    rts
@loc_C0DFB0:
    clc
    rts
@loc_C0DFB2:
    lda a:$C80A,y
    and #$7F
    sec
    sbc z:$06
    bcs @loc_C0DFBE
    adc z:$9C
@loc_C0DFBE:
    cmp z:$08
    bcs @loc_C0DFB0
    lda a:$C80B,y
    and #$7F
    sec
    sbc z:$07
    bcs @loc_C0DFCE
    adc z:$9D
@loc_C0DFCE:
    cmp z:$09
    bcs @loc_C0DFB0
    sec
    rts

sub_C0DFD4:
    sep #$20
    .a8
    lda z:$FF
    ora z:$52
    bne @loc_C0DFE6
    lda z:$E8
    and #$04
    bne @loc_C0DFE6
    lda z:$BC
    bne @loc_C0DFE7
@loc_C0DFE6:
    rts
@loc_C0DFE7:
    jsr sub_C0E058
    sep #$20
    lda z:$BC
    lsr a
    lsr a
    lsr a
    inc a
    sta z:$0C
    clc
    adc z:$BD
    cmp z:$BC
    bcc @loc_C0DFFD
    sbc z:$BC
@loc_C0DFFD:
    sta z:$BD
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    tay
    jmp sub_C0DDBE

sub_C0E00C:
    sep #$20
    .a8
    lda a:$E000,x
    beq @loc_C0E019
    stz a:$E000,x
    jsr sub_C0E2E1
@loc_C0E019:
    sep #$20
    stz a:$E043,x
    lda z:$BC
    sta z:$0C
    .i16
    ldy #$0000
    rep #$20
    .a16
    stz z:$04
    stz z:$06
    lda #$FFFF
    sta z:$08
    jsr sub_C0DDBE
    rtl

sub_C0E034:
    jsr sub_C0E038
    rtl

sub_C0E038:
    sep #$20
    .a8
    phx
    lda a:$E03D,x
    jsl Stub_Stats_InitMonster
    rep #$10
    .i16
    plx
    jsr sub_C0EA19
    rep #$10
    ldx z:$14
    sep #$20
    lda a:$E03D,x
    phx
    jsl Ai_StartFar
    plx
    rts

sub_C0E058:
    rep #$30
    .a16
    .i16
    ldy z:$BA
    lda a:$E006,y
    sep #$20
    .a8
    xba
    bne @loc_C0E06B
    xba
    beq @loc_C0E07B
    bpl @loc_C0E0D3
    bmi @loc_C0E0DF
@loc_C0E06B:
    bpl @loc_C0E074
    xba
    beq @loc_C0E0BB
    bmi @loc_C0E0AF
    bpl @loc_C0E0A3
@loc_C0E074:
    xba
    beq @loc_C0E0C7
    bmi @loc_C0E097
    bpl @loc_C0E08B
@loc_C0E07B:
    lda z:$F4
    lsr a
    lsr a
    and #$03
    beq @loc_C0E0DF
    dec a
    beq @loc_C0E0D3
    dec a
    beq @loc_C0E0BB
    bra @loc_C0E0C7
@loc_C0E08B:
    rep #$20
    .a16
    lda #$0612
    sta z:$00
    lda #$1008
    bra loc_C0E111
@loc_C0E097:
    rep #$20
    lda #$06F8
    sta z:$00
    lda #$1008
    bra loc_C0E111
@loc_C0E0A3:
    rep #$20
    lda #$0612
    sta z:$00
    lda #$10F8
    bra loc_C0E111
@loc_C0E0AF:
    rep #$20
    lda #$06F8
    sta z:$00
    lda #$10F8
    bra loc_C0E111
@loc_C0E0BB:
    rep #$20
    lda #$14FE
    sta z:$00
    lda #$06F8
    bra loc_C0E111
@loc_C0E0C7:
    rep #$20
    lda #$14FE
    sta z:$00
    lda #$0612
    bra loc_C0E111
@loc_C0E0D3:
    rep #$20
    lda #$0612
    sta z:$00
    lda #$12FE
    bra loc_C0E111
@loc_C0E0DF:
    rep #$20
    lda #$06F8
    sta z:$00
    lda #$12FE
    bra loc_C0E111

sub_C0E0EB:
    sep #$20
    .a8
    lda z:$BC
    bit z:$ED
    bpl @loc_C0E103
    cmp #$04
    bcs @loc_C0E107
@loc_C0E0F7:
    rep #$20
    .a16
    stz z:$04
    stz z:$06
    lda #$FFFF
    sta z:$08
    rts
@loc_C0E103:
    .a8
    cmp #$0A
    bcc @loc_C0E0F7
@loc_C0E107:
    rep #$20
    .a16
    lda #$20F8
    sta z:$00
    lda #$20F8

loc_C0E111:
    sep #$20
    .a8
    xba
    sta z:$09
    lda z:$01
    sta z:$08
    xba
    sta z:$01
    rep #$20
    .a16
    lda z:$A8
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    clc
    bit z:$00
    bpl @loc_C0E134
    adc z:$00
    bpl @loc_C0E13C
    adc z:$9C
    bra @loc_C0E13C
@loc_C0E134:
    adc z:$00
    cmp z:$9C
    bcc @loc_C0E13C
    sbc z:$9C
@loc_C0E13C:
    sta z:$04
    rep #$20
    .a16
    lda z:$AA
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    clc
    bit z:$01
    bpl @loc_C0E155
    adc z:$01
    bpl @loc_C0E15D
    adc z:$9D
    bra @loc_C0E15D
@loc_C0E155:
    adc z:$01
    cmp z:$9D
    bcc @loc_C0E15D
    sbc z:$9D
@loc_C0E15D:
    sta z:$05
    rep #$20
    .a16
    lda z:$AC
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    clc
    bit z:$00
    bpl @loc_C0E176
    adc z:$00
    bpl @loc_C0E17E
    adc z:$A0
    bra @loc_C0E17E
@loc_C0E176:
    adc z:$00
    cmp z:$A0
    bcc @loc_C0E17E
    sbc z:$A0
@loc_C0E17E:
    sta z:$06
    rep #$20
    .a16
    lda z:$AE
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    clc
    bit z:$01
    bpl @loc_C0E197
    adc z:$01
    bpl @loc_C0E19F
    adc z:$A1
    bra @loc_C0E19F
@loc_C0E197:
    adc z:$01
    cmp z:$A1
    bcc @loc_C0E19F
    sbc z:$A1
@loc_C0E19F:
    sta z:$07
    rts

sub_C0E1A2:
    rep #$20
    .a16
    jsr sub_C0E2A8
    rtl
