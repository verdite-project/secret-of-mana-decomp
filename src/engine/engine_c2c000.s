; engine/engine_c2c000.s
; C2:C000-C2:D411  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export sub_C2C000, sub_C2C021, sub_C2C221, sub_C2C3C1, sub_C2C757, sub_C2C786, sub_C2C7DD
.export sub_C2C806, sub_C2C820, sub_C2C976, sub_C2CEC1, sub_C2CFB8

sub_C2C000:
    rep #$20
    .a16
    lda a:$D001,y
    sta a:$D011,y
    sta a:$D021,y
    phy
    phx
    .i16
    ldx #$0007
@loc_C2C010:
    lda a:$D002,y
    sta a:$D012,y
    sta a:$D022,y
    iny
    iny
    dex
    bne @loc_C2C010
    plx
    ply
    rts

sub_C2C021:
    sta a:$D000,y
    lda a:$E010,x
    bpl @loc_C2C02B
    .a8
    lda #$03
@loc_C2C02B:
    sta a:$D001,y
    lda a:$E00B,x
    and #$80
    ora a:$D001,y
    sta a:$D001,y
    lda #$00
    sta a:$D008,y
    sta a:$D009,y
    jsr sub_C2C04D
    jsr sub_C2C171
    jsr sub_C2C148
    sep #$20
    rts

sub_C2C04D:
    rep #$20
    .a16
    lda a:$E092,x
    and #$3000
    ora a:$E086,x
    clc
    adc #$0020
    sta a:$D00E,y
    lda a:$E002,x
    sta a:$D002,y
    lda a:$E074,x
    and #$007F
    clc
    adc a:$E045,x
    sta a:$D006,y
    eor #$FFFF
    sec
    adc a:$E004,x
    bpl @loc_C2C07E
    clc
    adc z:$C2
@loc_C2C07E:
    sta a:$D004,y
    sep #$20
    .a8
    lda a:$D006,y
    sta a:$D00B,y
    lda a:$D000,y
    xba
    lda a:$D001,y
    and #$03
    cmp #$02
    bcc @loc_C2C0DA
    xba
    cmp #$01
    beq @loc_C2C0B1
    cmp #$02
    beq @loc_C2C0A8
    lda #$FC
    sta a:$D00D,y
    lda #$F8
    bra @loc_C2C0B8
@loc_C2C0A8:
    lda #$F4
    sta a:$D00D,y
    lda #$F0
    bra @loc_C2C0B8
@loc_C2C0B1:
    lda #$F8
    sta a:$D00D,y
    lda #$00
@loc_C2C0B8:
    pha
    eor #$FF
    sec
    adc a:$D006,y
    sta a:$D006,y
    lda #$F8
    sta a:$D00C,y
    pla
    xba
    lsr a
    lda #$0A
    bcc @loc_C2C100
    lda a:$D00F,y
    eor #$40
    sta a:$D00F,y
    lda #$F6
    bra @loc_C2C100
@loc_C2C0DA:
    lsr a
    lda #$F8
    sta a:$D00C,y
    sta a:$D00D,y
    lda #$F6
    bcc @loc_C2C0F1
    lda a:$D00F,y
    eor #$C0
    sta a:$D00F,y
    lda #$0A
@loc_C2C0F1:
    xba
    cmp #$01
    bne @loc_C2C0FE
    lda a:$D00F,y
    eor #$40
    sta a:$D00F,y
@loc_C2C0FE:
    lda #$00
@loc_C2C100:
    sep #$20
    pha
    xba
    cmp #$80
    rep #$20
    .a16
    and #$00FF
    bcc @loc_C2C110
    ora #$FF00
@loc_C2C110:
    clc
    adc a:$D004,y
    bpl @loc_C2C11A
    adc z:$C2
    bra @loc_C2C120
@loc_C2C11A:
    cmp z:$C2
    bcc @loc_C2C120
    sbc z:$C2
@loc_C2C120:
    sta a:$D004,y
    sep #$20
    .a8
    pla
    cmp #$80
    rep #$20
    .a16
    and #$00FF
    bcc @loc_C2C132
    ora #$FF00
@loc_C2C132:
    clc
    adc a:$D002,y
    bpl @loc_C2C13C
    adc z:$C0
    bra @loc_C2C142
@loc_C2C13C:
    cmp z:$C0
    bcc @loc_C2C142
    sbc z:$C0
@loc_C2C142:
    sta a:$D002,y
    sep #$20
    .a8
    rts

sub_C2C148:
    sep #$20
    .a8
    lda a:$E19B,x
    eor #$FF
    sec
    adc #$0E
    sta a:$D00A,y
    lda #$00
    sta a:$D008,y
    lda a:$D000,y
    dec a
    beq @loc_C2C167
    dec a
    beq @loc_C2C16B
    lda #$00
    bra @loc_C2C16D
@loc_C2C167:
    lda #$50
    bra @loc_C2C16D
@loc_C2C16B:
    lda #$30
@loc_C2C16D:
    sta a:$D009,y
    rts

sub_C2C171:
    jsr sub_C2C1D1
    sep #$20
    .a8
    clc
    adc a:$D006,y
    sta a:$D006,y
    lda #$00
    sta a:$D007,y
    rts

sub_C2C183:
    sep #$20
    .a8
    lda a:$E02C,x
    phx
    php
    jsr sub_C2C1D7
    xba
    plp
    beq @loc_C2C19F
    lda z:$D0
    bne @loc_C2C19F
    lda f:$7F0002,x
    and #$F0
    cmp #$F0
    beq @loc_C2C1AB
@loc_C2C19F:
    plx
    lda a:$D000,y
    cmp #$03
    xba
    bcc @loc_C2C1AA
    lda #$00
@loc_C2C1AA:
    rts
@loc_C2C1AB:
    lda f:$7F0003,x
    xba
    lda f:$7F0002,x
    asl a
    asl a
    asl a
    asl a
    rep #$20
    .a16
    lsr a
    lsr a
    lsr a
    lsr a
    plx
    stx z:$D4
    phy
    jsl Event_TriggerFar
    ply
    sep #$20
    .a8
    lda #$00
    sta a:$D000,y
    lda #$FF
    rts

sub_C2C1D1:
    phx
    jsr sub_C2C1D7
    plx
    rts

sub_C2C1D7:
    sep #$20
    .a8
    .i16
    ldx #$B800
    stx z:$0A
    ldx #$0000
    lda a:$D001,y
    asl a
    bcc @loc_C2C1EF
    ldx #$BC00
    stx z:$0A
    ldx #$4000
@loc_C2C1EF:
    stx z:$0C
    rep #$20
    .a16
    lda a:$D002,y
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$0E
    lda a:$D004,y
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:$0E
    clc
    adc z:$0C
    tax
    lda f:$7F0000,x
    and #$00FF
    asl a
    asl a
    clc
    adc z:$0A
    tax
    sep #$20
    .a8
    lda f:$7F0000,x
    and #$30
    rts

sub_C2C221:
    rep #$20
    .a16
    txa
    lsr a
    lsr a
    lsr a
    tay
    sep #$20
    .a8
    lda a:$D000,y
    ora a:$D010,y
    ora a:$D020,y
    beq @loc_C2C23A
    lda a:$E060,x
    bpl @loc_C2C24E
@loc_C2C23A:
    stz a:$E061,x
    stz a:$E19B,x
    lda #$64
    sec
    sbc a:$E189,x
    lsr a
    clc
    adc #$32
    sta a:$E1ED,x
    rtl
@loc_C2C24E:
    rep #$20
    .a16
    tya
    clc
    adc #$0010
    pha
    jsr sub_C2C26C
    rep #$20
    pla
    tay
    clc
    adc #$0010
    pha
    jsr sub_C2C26C
    rep #$20
    ply
    jsr sub_C2C26C
    rtl

sub_C2C26C:
    sep #$20
    .a8
    lda a:$D000,y
    bne @loc_C2C274
    rts
@loc_C2C274:
    bit #$F8
    beq @loc_C2C27F
    sec
    sbc #$08
    sta a:$D000,y
    rts
@loc_C2C27F:
    lda a:$D007,y
    beq @loc_C2C28E
    dec a
    sta a:$D007,y
    bne @loc_C2C28D
    sta a:$D000,y
@loc_C2C28D:
    rts
@loc_C2C28E:
    jsr sub_C2C526
    bcs @loc_C2C29B
    jsr sub_C2C183
    cmp a:$D006,y
    bcc @loc_C2C29E
@loc_C2C29B:
    brl @loc_C2C312
@loc_C2C29E:
    lda a:$D008,y
    clc
    adc a:$D00A,y
    bcc @loc_C2C2AE
    lda #$00
    sta a:$D00A,y
    lda #$FF
@loc_C2C2AE:
    sta a:$D008,y
    lda a:$D009,y
    clc
    adc a:$D00A,y
    bcc @loc_C2C2BC
    lda #$FF
@loc_C2C2BC:
    sta a:$D009,y
    phx
    rep #$20
    .a16
    and #$00FF
    cmp #$0080
    bcc @loc_C2C2CD
    eor #$00FF
@loc_C2C2CD:
    asl a
    asl a
    tax
    lda f:data_C0FD22,x
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$00
    lda a:$D008,y
    and #$00FF
    asl a
    tax
    lda f:data_C0FD22,x
    plx
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    eor #$FF
    sec
    adc #$08
    sta z:$01
    lda #$04
    sec
    sbc z:$00
    sta z:$00
    lda a:$D000,y
    cmp #$03
    bcs @loc_C2C338
    lda a:$D009,y
    bpl @loc_C2C321
    lda a:$D006,y
    sec
    sbc z:$00
    bcs @loc_C2C32C
@loc_C2C312:
    lda #$08
    sta a:$D007,y
    lda a:$D00E,y
    clc
    adc #$02
    sta a:$D00E,y
    rts
@loc_C2C321:
    lda z:$00
    lsr a
    clc
    adc z:$00
    sta z:$00
    adc a:$D006,y
@loc_C2C32C:
    sta a:$D006,y
    bcs @loc_C2C338
    lda z:$00
    eor #$FF
    inc a
    sta z:$00
@loc_C2C338:
    lda a:$D001,y
    and #$03
    cmp #$02
    bcc @loc_C2C395
    lda a:$D000,y
    cmp #$03
    lda z:$00
    rep #$20
    .a16
    bcs @loc_C2C36B
    bpl @loc_C2C35B
    ora #$FF00
    clc
    adc a:$D004,y
    bpl @loc_C2C368
    adc z:$C2
    bra @loc_C2C368
@loc_C2C35B:
    and #$00FF
    clc
    adc a:$D004,y
    cmp z:$C2
    bcc @loc_C2C368
    sbc z:$C2
@loc_C2C368:
    sta a:$D004,y
@loc_C2C36B:
    lda a:$D001,y
    lsr a
    bcc @loc_C2C382
    lda z:$01
    and #$00FF
    eor #$FFFF
    adc a:$D002,y
    bpl @loc_C2C391
    adc z:$C0
    bra @loc_C2C391
@loc_C2C382:
    lda z:$01
    and #$00FF
    clc
    adc a:$D002,y
    cmp z:$C0
    bcc @loc_C2C391
    sbc z:$C0
@loc_C2C391:
    sta a:$D002,y
    rts
@loc_C2C395:
    lda a:$D001,y
    lsr a
    rep #$20
    bcs @loc_C2C3AE
    lda z:$01
    and #$00FF
    eor #$FFFF
    adc a:$D004,y
    bpl @loc_C2C3BD
    adc z:$C2
    bra @loc_C2C3BD
@loc_C2C3AE:
    lda z:$01
    and #$00FF
    clc
    adc a:$D004,y
    cmp z:$C2
    bcc @loc_C2C3BD
    sbc z:$C2
@loc_C2C3BD:
    sta a:$D004,y
    rts

sub_C2C3C1:
    phx
    rep #$20
    .a16
    txa
    lsr a
    lsr a
    lsr a
    tay
    clc
    adc #$0010
    pha
    jsr sub_C2C3E5
    rep #$20
    pla
    tay
    clc
    adc #$0010
    pha
    jsr sub_C2C3E5
    rep #$20
    ply
    jsr sub_C2C3E5
    plx
    rtl

sub_C2C3E5:
    sep #$20
    .a8
    lda a:$D000,y
    bne @loc_C2C3ED
@loc_C2C3EC:
    rts
@loc_C2C3ED:
    bit #$F8
    bne @loc_C2C3EC
    cmp #$02
    beq @loc_C2C41B
    lda a:$D007,y
    bne @loc_C2C405
    bcc @loc_C2C405
    lda z:$F4
    bit #$03
    bne @loc_C2C405
    jsr sub_C2C485
@loc_C2C405:
    jsr sub_C2C4C9
    .a16
    lda #$0001
    sta z:$02
    tya
    clc
    adc #$000C
    ora #$D000
    tax
    jsl sub_C0E324
    rts
@loc_C2C41B:
    jsr sub_C2C4C9
    lda #$0002
    sta z:$02
    tya
    and #$03C0
    ora #$D038
    tax
    lda a:$D00C,y
    sta a:$0000,x
    sta a:$0004,x
    lda a:$D00E,y
    sta a:$0002,x
    sta a:$0006,x
    sep #$20
    .a8
    lda a:$D001,y
    and #$03
    beq @loc_C2C467
    dec a
    beq @loc_C2C46F
    dec a
    beq @loc_C2C454
    lda a:$0004,x
    sec
    sbc #$10
    bra @loc_C2C45A
@loc_C2C454:
    lda a:$0004,x
    clc
    adc #$10
@loc_C2C45A:
    sta a:$0004,x
    lda a:$0007,x
    eor #$40
    sta a:$0007,x
    bra @loc_C2C480
@loc_C2C467:
    lda a:$0005,x
    clc
    adc #$10
    bra @loc_C2C475
@loc_C2C46F:
    lda a:$0005,x
    sec
    sbc #$10
@loc_C2C475:
    sta a:$0005,x
    lda a:$0007,x
    eor #$80
    sta a:$0007,x
@loc_C2C480:
    jsl sub_C0E324
    rts

sub_C2C485:
    lda a:$D00F,y
    xba
    lda a:$D00E,y
    .a8
    and #$FC
    pha
    lda z:$F4
    lsr a
    lsr a
    and #$03
    beq @loc_C2C4C1
    dec a
    beq @loc_C2C4B0
    dec a
    beq @loc_C2C4A5
    pla
    rep #$20
    .a16
    and #$3FFC
    bra @loc_C2C4B9
@loc_C2C4A5:
    pla
    rep #$20
    and #$3FFC
    ora #$4000
    bra @loc_C2C4BD
@loc_C2C4B0:
    pla
    rep #$20
    and #$3FFC
    ora #$8000
@loc_C2C4B9:
    clc
    adc #$0002
@loc_C2C4BD:
    sta a:$D00E,y
    rts
@loc_C2C4C1:
    pla
    rep #$20
    and #$3FFC
    bra @loc_C2C4BD

sub_C2C4C9:
    rep #$20
    .a16
    lda a:$D001,y
    bit #$0080
    beq @loc_C2C4FD
    rep #$20
    lda a:$D002,y
    sec
    sbc z:$AC
    sta z:$04
    bcs @loc_C2C4E8
    adc z:$C0
    cmp #$0180
    bcs @loc_C2C4E8
    sta z:$04
@loc_C2C4E8:
    lda a:$D004,y
    sec
    sbc z:$AE
    sta z:$06
    bcs @loc_C2C525
    adc z:$C2
    cmp #$0140
    bcs @loc_C2C525
    sta z:$06
    bra @loc_C2C525
@loc_C2C4FD:
    rep #$20
    lda a:$D002,y
    sec
    sbc z:$A8
    sta z:$04
    bcs @loc_C2C512
    adc z:$C0
    cmp #$0180
    bcs @loc_C2C512
    sta z:$04
@loc_C2C512:
    lda a:$D004,y
    sec
    sbc z:$AA
    sta z:$06
    bcs @loc_C2C525
    adc z:$C2
    cmp #$0140
    bcs @loc_C2C525
    sta z:$06
@loc_C2C525:
    rts

sub_C2C526:
    jsr sub_C2C4C9
    sep #$20
    .a8
    lda a:$D000,y
    cmp #$03
    bcc sub_C2C54E
    lda a:$D008,y
    cmp #$FF
    bne @loc_C2C549
    pla
    pla
    jsr sub_C2C64E
    bcs @loc_C2C546
    lda #$00
    sta a:$D000,y
    rts
@loc_C2C546:
    brl sub_C2C681
@loc_C2C549:
    jsr sub_C2C54E
    clc
    rts

sub_C2C54E:
    stx z:$00
    lda a:$E02E,x
    .i16
    cpx #$0600
    bcc @loc_C2C58B
    lsr a
    bcs @loc_C2C565
    ldx #$0000
    pha
    jsr sub_C2C5B4
    pla
    bcs @loc_C2C581
@loc_C2C565:
    lsr a
    bcs @loc_C2C572
    ldx #$0200
    pha
    jsr sub_C2C5B4
    pla
    bcs @loc_C2C581
@loc_C2C572:
    lsr a
    bcs @loc_C2C57D
    ldx #$0400
    jsr sub_C2C5B4
    bcs @loc_C2C581
@loc_C2C57D:
    ldx z:$00
    clc
    rts
@loc_C2C581:
    ldx z:$00
    xba
    ora a:$E02E,x
    sta a:$E02E,x
    rts
@loc_C2C58B:
    lsr a
    bcs @loc_C2C598
    ldx #$0600
    pha
    jsr sub_C2C5B4
    pla
    bcs @loc_C2C581
@loc_C2C598:
    lsr a
    bcs @loc_C2C5A5
    ldx #$0800
    pha
    jsr sub_C2C5B4
    pla
    bcs @loc_C2C581
@loc_C2C5A5:
    lsr a
    bcs @loc_C2C5B0
    ldx #$0A00
    jsr sub_C2C5B4
    bcs @loc_C2C581
@loc_C2C5B0:
    ldx z:$00
    clc
    rts

sub_C2C5B4:
    sep #$20
    .a8
    lda a:$E000,x
    beq @loc_C2C5BD
    bpl @loc_C2C5C1
@loc_C2C5BD:
    sep #$20
    clc
    rts
@loc_C2C5C1:
    lda a:$E00B,x
    eor a:$D001,y
    bmi @loc_C2C5BD
    lda a:$D000,y
    cmp #$02
    bne @loc_C2C5D4
    lda #$20
    bra @loc_C2C5D6
@loc_C2C5D4:
    lda #$10
@loc_C2C5D6:
    sta z:$02
    sta z:$03
    rep #$20
    .a16
    lda a:$E0CA,x
    beq @loc_C2C5BD
    clc
    adc z:$02
    sta z:$02
    lda a:$E020,x
    sec
    sbc z:$04
    bpl @loc_C2C5F2
    eor #$FFFF
    inc a
@loc_C2C5F2:
    cmp #$0060
    bcs @loc_C2C5BD
    sep #$20
    .a8
    asl a
    cmp z:$02
    bcs @loc_C2C5BD
    rep #$20
    .a16
    lda a:$E074,x
    and #$007F
    clc
    adc a:$E045,x
    eor #$FFFF
    clc
    adc a:$E022,x
    sec
    sbc z:$06
    bpl @loc_C2C61A
    eor #$FFFF
    inc a
@loc_C2C61A:
    cmp #$0060
    bcs @loc_C2C5BD
    sep #$20
    .a8
    asl a
    cmp z:$03
    bcs @loc_C2C5BD
    sep #$20
    phx
    pla
    pla
    cmp #$06
    bcc @loc_C2C631
    sbc #$06
@loc_C2C631:
    and #$0F
    bne @loc_C2C637
    lda #$01
@loc_C2C637:
    xba
    lda z:$01
    cmp #$06
    bcc @loc_C2C640
    sbc #$06
@loc_C2C640:
    and #$0F
    bne @loc_C2C646
    lda #$01
@loc_C2C646:
    ora a:$E059,x
    sta a:$E059,x
    sec
    rts

sub_C2C64E:
    rep #$20
    .a16
    lda a:$E020,x
    sec
    sbc z:$04
    bpl @loc_C2C65C
    eor #$FFFF
    inc a
@loc_C2C65C:
    cmp #$0008
    bcs @loc_C2C67E
    lda a:$E074,x
    and #$007F
    clc
    adc a:$E045,x
    eor #$FFFF
    clc
    adc a:$E022,x
    sec
    sbc z:$06
    bpl @loc_C2C67B
    eor #$FFFF
    inc a
@loc_C2C67B:
    cmp #$0008
@loc_C2C67E:
    sep #$20
    .a8
    rts

sub_C2C681:
    sep #$20
    .a8
    lda a:$D00A,y
    clc
    adc #$08
    bcc @loc_C2C68D
    sbc #$08
@loc_C2C68D:
    sta a:$D00A,y
    rep #$20
    .a16
    and #$00FF
    asl a
    phx
    tax
    lda f:data_C0FD22,x
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$02
    plx
    lda a:$E020,x
    sec
    sbc z:$04
    bpl @loc_C2C6B9
    cmp #$FFF8
    bcs @loc_C2C6C0
    lda z:$02
    eor #$FFFF
    inc a
    bra @loc_C2C6C0
@loc_C2C6B9:
    cmp #$0008
    bcc @loc_C2C6C0
    lda z:$02
@loc_C2C6C0:
    sta z:$00
    lda a:$E074,x
    and #$007F
    clc
    adc a:$E045,x
    eor #$FFFF
    sec
    adc a:$E022,x
    sec
    sbc z:$06
    bpl @loc_C2C6E5
    cmp #$FFF8
    bcs @loc_C2C6EC
    lda z:$02
    eor #$FFFF
    inc a
    bra @loc_C2C6EC
@loc_C2C6E5:
    cmp #$0008
    bcc @loc_C2C6EC
    lda z:$02
@loc_C2C6EC:
    sta z:$02
    lda a:$D001,y
    and #$0003
    beq @loc_C2C714
    dec a
    beq @loc_C2C720
    dec a
    beq @loc_C2C708
    lda z:$00
    bpl @loc_C2C72A
    eor #$FFFF
    inc a
    sta z:$00
    bra @loc_C2C72A
@loc_C2C708:
    lda z:$00
    bmi @loc_C2C72A
    eor #$FFFF
    inc a
    sta z:$00
    bra @loc_C2C72A
@loc_C2C714:
    lda z:$02
    bpl @loc_C2C72A
    eor #$FFFF
    inc a
    sta z:$02
    bra @loc_C2C72A
@loc_C2C720:
    lda z:$02
    bmi @loc_C2C72A
    eor #$FFFF
    inc a
    sta z:$02
@loc_C2C72A:
    lda z:$02
    clc
    adc a:$D004,y
    bpl @loc_C2C737
    clc
    adc z:$C2
    bra @loc_C2C73D
@loc_C2C737:
    cmp z:$C2
    bcc @loc_C2C73D
    sbc z:$C2
@loc_C2C73D:
    sta a:$D004,y
    lda z:$00
    clc
    adc a:$D002,y
    bpl @loc_C2C74D
    clc
    adc z:$C0
    bra @loc_C2C753
@loc_C2C74D:
    cmp z:$C0
    bcc @loc_C2C753
    sbc z:$C0
@loc_C2C753:
    sta a:$D002,y
    rts

sub_C2C757:
    sep #$20
    .a8
    lda #$00
    xba
    lda a:$C808,y
    phx
    tax
    lda a:$CF00,x
    plx
    sta z:$00
    lda a:$C809,y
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
    bcc @loc_C2C784
    cmp z:$01
    beq @loc_C2C782
    bcs @loc_C2C784
@loc_C2C782:
    sec
    rtl
@loc_C2C784:
    clc
    rtl

sub_C2C786:
    sep #$20
    .a8
    rep #$10
    .i16
    lda z:$48
    bne @loc_C2C797
    lda z:$D0
    bne @loc_C2C796
    jsl sub_C0005D
@loc_C2C796:
    rtl
@loc_C2C797:
    ldx z:$D4
    phb
    jsl Stub_Dialogue_Update
    plb
    rep #$20
    .a16
    lda a:lastDoor
    bne @loc_C2C7A6
@loc_C2C7A6:
    sep #$20
    .a8
    lda a:dialogueRequests
    lsr a
    bcc @loc_C2C7AF
    rtl
@loc_C2C7AF:
    stz z:$48
    rtl

sub_C2C7B2:
    rep #$20
    .a16
    lda #$2641
    sta a:DMAP3
    lda #$EF00
    sta a:A1TL3
    lda #$007E
    sta a:A1B3
    xba
    sta a:DASH3
    lda #$0500
    sta a:DMAP2
    lda #$EF20
    sta a:A1TL2
    lda #$007E
    sta a:A1B2
    rts

sub_C2C7DD:
    sep #$20
    .a8
    lda z:$2A
    bne @loc_C2C7E4
    rtl
@loc_C2C7E4:
    phb
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    phy
    ldy #$01FE
@loc_C2C7EF:
    lda a:$BE00,y
    pha
    lda a:bgPaletteShadow,y
    sta a:$BE00,y
    pla
    sta a:bgPaletteShadow,y
    dey
    dey
    bpl @loc_C2C7EF
    ply
    sep #$20
    .a8
    plb
    rtl

sub_C2C806:
    rep #$10
    .i16
    ldx #$01FE
    rep #$20
    .a16
@loc_C2C80D:
    lda a:bgPaletteShadow,x
    sta a:$BE00,x
    dex
    dex
    bpl @loc_C2C80D
    lda a:bgPaletteShadow
    sta a:bgPaletteShadow+32
    sep #$30
    .a8
    .i8
    rtl

sub_C2C820:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$10
    .i16
    ldx #$01FE
    bit z:$2A
    bvs @loc_C2C833
    ldx #$00FE
@loc_C2C833:
    rep #$20
    .a16
    lda a:$010A
    and #$001F
    sta z:$00
    lda a:$010A
    and #$03E0
    sta z:$02
    lda a:$010A
    and #$7C00
    sta z:$04
    lda a:fadeTargetColour
    bpl @loc_C2C855
    brl @loc_C2C892
@loc_C2C855:
    lda a:bgPaletteShadow,x
    pha
    sep #$20
    .a8
    and #$1F
    clc
    adc z:$00
    cmp #$20
    bcc @loc_C2C866
    lda #$1F
@loc_C2C866:
    xba
    and #$7C
    clc
    adc z:$05
    bpl @loc_C2C870
    lda #$7C
@loc_C2C870:
    xba
    rep #$20
    .a16
    sta z:$06
    pla
    and #$03E0
    clc
    adc z:$02
    cmp #$0400
    bcc @loc_C2C884
    lda #$03E0
@loc_C2C884:
    ora z:$06
    sta a:$BE00,x
    dex
    dex
    cpx #$0020
    bcs @loc_C2C855
    bra @loc_C2C8C8
@loc_C2C892:
    lda a:bgPaletteShadow,x
    pha
    sep #$20
    .a8
    and #$1F
    sec
    sbc z:$00
    bpl @loc_C2C8A1
    lda #$00
@loc_C2C8A1:
    xba
    and #$7C
    sec
    sbc z:$05
    bpl @loc_C2C8AB
    lda #$00
@loc_C2C8AB:
    xba
    rep #$20
    .a16
    sta z:$06
    pla
    and #$03E0
    sec
    sbc z:$02
    bpl @loc_C2C8BC
    lda #$0000
@loc_C2C8BC:
    ora z:$06
    sta a:$BE00,x
    dex
    dex
    cpx #$0020
    bcs @loc_C2C892
@loc_C2C8C8:
    lda a:bgPaletteShadow,x
    sta a:$BE00,x
    dex
    dex
    bne @loc_C2C8C8
    lda a:$BE20
    sta a:$BE00
    sep #$20
    .a8
    bit z:$2A
    bmi @loc_C2C936
    rep #$20
    .a16
    lda a:fadeTargetColour
    and #$03E0
    beq @loc_C2C8FE
    sta z:$00
    lda a:$010A
    and #$03E0
    cmp z:$00
    beq @loc_C2C8FE
    lda a:$010A
    clc
    adc #$0020
    sta a:$010A
@loc_C2C8FE:
    sep #$20
    .a8
    lda a:fadeTargetColour
    and #$1F
    beq @loc_C2C919
    sta z:$00
    lda a:$010A
    and #$1F
    cmp z:$00
    beq @loc_C2C919
    lda a:$010A
    inc a
    sta a:$010A
@loc_C2C919:
    lda a:fadeTargetColour+1
    and #$7C
    beq @loc_C2C934
    sta z:$00
    lda a:$010B
    and #$7C
    cmp z:$00
    beq @loc_C2C934
    lda a:$010B
    clc
    adc #$04
    sta a:$010B
@loc_C2C934:
    plb
    rtl
@loc_C2C936:
    sep #$20
    lda a:$010A
    ora a:$010B
    bne @loc_C2C942
    stz z:$2A
@loc_C2C942:
    lda a:$010A
    and #$1F
    beq @loc_C2C950
    lda a:$010A
    dec a
    sta a:$010A
@loc_C2C950:
    lda a:$010B
    and #$7C
    beq @loc_C2C960
    lda a:$010B
    sec
    sbc #$04
    sta a:$010B
@loc_C2C960:
    rep #$20
    .a16
    lda a:$010A
    and #$03E0
    beq @loc_C2C974
    lda a:$010A
    sec
    sbc #$0020
    sta a:$010A
@loc_C2C974:
    plb
    rtl

sub_C2C976:
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    jsr sub_C2CB1A
    jsr sub_C2CD67
    jsr sub_C2CB6F
    jsr sub_C2C98B
    plb
    rtl

sub_C2C98B:
    rep #$30
    .a16
    .i16
    stz z:$18
@loc_C2C98F:
    jsr sub_C2C9D7
    sep #$20
    .a8
    lda z:$18
    clc
    adc #$01
    bcs @loc_C2C99F
    sta z:$18
    bra @loc_C2C98F
@loc_C2C99F:
    dec z:$19
@loc_C2C9A1:
    jsr sub_C2C9D7
    sep #$20
    lda z:$18
    sec
    sbc #$01
    bcc @loc_C2C9B1
    sta z:$18
    bra @loc_C2C9A1
@loc_C2C9B1:
    jsr sub_C2CD55
    sep #$20
    stz z:$2C
    lda #$00
    sta f:WOBJSEL
    lda z:$21
    sta f:TM
    lda #$02
    sta f:CGWSEL
    lda z:$23
    sta f:CGADSUB
    lda #$E0
    sta f:COLDATA
    rts

sub_C2C9D7:
    jsr sub_C2C9E0
    jsr sub_C2CD55
    brl sub_C2CBEF

sub_C2C9E0:
    sep #$30
    .a8
    .i8
    lda #$00
    sta f:WRDIVL
    lda #$FF
    sta f:WRDIVH
    lda z:$18
    bne @loc_C2C9F4
    lda #$01
@loc_C2C9F4:
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda f:RDDIVL
    sta z:$06
    sta z:$07
    lda f:RDDIVH
    sta z:$08
    stz z:$09
    lda z:$18
    sta f:WRMPYA
    ldx #$00
    txy
    lda a:$F700,y
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta a:$F500,x
    inx
    inx
    ldy z:$08
    rep #$10
    .i16
    lda #$00
    xba
@loc_C2CA34:
    lda a:$F700,y
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta a:$F500,x
    clc
    adc a:$F4FE,x
    ror a
    sta a:$F4FF,x
    inx
    inx
    cpx #$00E0
    bcs @loc_C2CA6E
    lda z:$06
    clc
    adc z:$07
    sta z:$06
    tya
    adc z:$08
    bcs @loc_C2CA64
    tay
    bra @loc_C2CA34
@loc_C2CA64:
    dex
@loc_C2CA65:
    stz a:$F500,x
    inx
    cpx #$00E0
    bcc @loc_C2CA65
@loc_C2CA6E:
    rep #$30
    .a16
    lda z:$1F
    and #$00FF
    asl a
    tay
    ldx #$0000
    phy
    sep #$20
    .a8
@loc_C2CA7D:
    lda z:$1E
    sec
    sbc a:$F500,x
    bcs @loc_C2CA87
    lda #$00
@loc_C2CA87:
    sta a:$F220,y
    cmp z:$1E
    bne @loc_C2CA91
    dec a
    bra @loc_C2CA9B
@loc_C2CA91:
    lda z:$1E
    clc
    adc a:$F500,x
    bcc @loc_C2CA9B
    lda #$FF
@loc_C2CA9B:
    sta a:$F221,y
    inx
    dey
    dey
    bpl @loc_C2CA7D
    ply
    lda #$E0
    sec
    sbc z:$1F
    sta z:$08
    ldx #$0000
@loc_C2CAAE:
    lda z:$1E
    sec
    sbc a:$F500,x
    bcs @loc_C2CAB8
    lda #$00
@loc_C2CAB8:
    sta a:$F220,y
    cmp z:$1E
    bne @loc_C2CAC2
    dec a
    bra @loc_C2CACC
@loc_C2CAC2:
    lda z:$1E
    clc
    adc a:$F500,x
    bcc @loc_C2CACC
    lda #$FF
@loc_C2CACC:
    sta a:$F221,y
    iny
    iny
    inx
    dec z:$08
    bne @loc_C2CAAE
    lda #$04
    sta z:$2C
    lda z:$18
    lsr a
    lsr a
    lsr a
    ora #$E0
    pha
    lda #$0C
    sta z:$EC
@loc_C2CAE6:
    bit z:$EC
    bne @loc_C2CAE6
    pla
    sta f:COLDATA
    lda #$30
    sta f:WOBJSEL
    lda #$20
    sta f:CGWSEL
    lda #$13
    sta f:TM
    lda #$33
    sta f:CGADSUB
    ldx #$0000
    rep #$20
    .a16
@loc_C2CB0C:
    lda a:$F220,x
    sta a:$F020,x
    inx
    inx
    cpx #$01C0
    bcc @loc_C2CB0C
    rts

sub_C2CB1A:
    rep #$20
    .a16
    lda #$2641
    sta f:DMAP2
    lda #$F018
    sta f:A1TL2
    lda #$007E
    sta f:A1B2
    lda #$7E00
    sta f:DASH2
    lda #$F020
    sta a:$F019
    lda #$F11E
    sta a:$F01C
    lda #$0000
    sta a:$F01E
    lda a:$E020
    sta z:$1E
    lda a:$E074
    and #$007F
    clc
    adc a:$E045
    eor #$FFFF
    sec
    adc a:$E022
    sep #$20
    .a8
    sta z:$1F
    lda #$FF
    sta a:$F018
    lda #$E0
    sta a:$F01B
    rts

sub_C2CB6F:
    rep #$30
    .a16
    .i16
    ldy #$0000
@loc_C2CB74:
    rep #$20
    tyx
    lda f:data_C0FD22,x
    sta z:$08
    tya
    eor #$01FE
    inc a
    inc a
    tax
    lda f:data_C0FD22,x
    sta z:$0A
    sep #$20
    .a8
    lda #$FF
    sta f:WRMPYA
    lda z:$09
    beq @loc_C2CB9A
    lda #$FF
    bra @loc_C2CBA8
@loc_C2CB9A:
    lda z:$08
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
@loc_C2CBA8:
    sta z:$08
    lda z:$0B
    beq @loc_C2CBB2
    lda #$FF
    bra @loc_C2CBC0
@loc_C2CBB2:
    lda z:$0A
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
@loc_C2CBC0:
    sta z:$0A
    lda #$00
    xba
    lda z:$08
    tax
    lda z:$0A
    sta a:$F700,x
    iny
    iny
    cpy #$0200
    bcc @loc_C2CB74
    ldx #$0000
    ldy #$00D0
    lda #$FF
    sta z:$08
@loc_C2CBDE:
    lda a:$F700,x
    bne @loc_C2CBE8
    lda z:$08
    sta a:$F700,x
@loc_C2CBE8:
    sta z:$08
    inx
    dey
    bne @loc_C2CBDE
    rts

sub_C2CBEF:
    rep #$10
    .i16
    ldy #$0000
    sty z:$08
@loc_C2CBF6:
    jsr sub_C2CC07
    rep #$20
    .a16
    tya
    clc
    adc #$0008
    tay
    cpy #$00A0
    bcc @loc_C2CBF6
    rts

sub_C2CC07:
    sep #$20
    .a8
    lda z:$18
    bit #$03
    bne @loc_C2CC21
    tya
    lda a:$F645,y
    clc
    adc #$55
    sta a:$F645,y
    and #$03
    asl a
    ora #$20
    sta a:$F646,y
@loc_C2CC21:
    lda a:$F641,y
    clc
    adc a:$F642,y
    bcc @loc_C2CC4C
    lda a:$F643,y
    eor #$08
    sta a:$F643,y
    lda a:$F640,y
    eor #$10
    sta a:$F640,y
    lda #$00
    bit z:$19
    bpl @loc_C2CC4C
    bit z:$18
    bmi @loc_C2CC4C
    sta a:$F642,y
    lda #$FF
    sta a:$F640,y
@loc_C2CC4C:
    sta a:$F641,y
    rep #$20
    .a16
    and #$00FF
    eor #$00FF
    asl a
    tax
    lda #$0100
    sec
    sbc f:data_C0FD22,x
    cmp #$0100
    sep #$20
    .a8
    bcc @loc_C2CC6D
    lda a:$F640,y
    bra @loc_C2CC80
@loc_C2CC6D:
    sta f:WRMPYA
    lda a:$F640,y
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
@loc_C2CC80:
    sta z:$00
    lda a:$F643,y
    and #$40
    cmp #$40
    rep #$20
    .a16
    lda a:$F643,y
    and #$003F
    bcc @loc_C2CC96
    eor #$003F
@loc_C2CC96:
    asl a
    asl a
    asl a
    tax
    lda f:data_C0FD22,x
    cmp #$0100
    bcc @loc_C2CCA6
    lda #$00FF
@loc_C2CCA6:
    sta z:$02
    txa
    eor #$01FE
    inc a
    inc a
    tax
    lda f:data_C0FD22,x
    cmp #$0100
    bcc @loc_C2CCBB
    lda #$00FF
@loc_C2CCBB:
    sta z:$04
    sep #$20
    .a8
    lda z:$00
    sta f:WRMPYA
    lda z:$02
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta z:$02
    lda z:$04
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta z:$04
    lda a:$F643,y
    bmi @loc_C2CCFC
    cmp #$40
    bcc @loc_C2CD18
    lda z:$04
    eor #$FF
    sta z:$04
    lda z:$05
    eor #$FF
    sta z:$05
    bra @loc_C2CD18
@loc_C2CCFC:
    cmp #$C0
    bcs @loc_C2CD0C
    lda z:$04
    eor #$FF
    sta z:$04
    lda z:$05
    eor #$FF
    sta z:$05
@loc_C2CD0C:
    lda z:$02
    eor #$FF
    sta z:$02
    lda z:$03
    eor #$FF
    sta z:$03
@loc_C2CD18:
    rep #$20
    .a16
    lda z:$1E
    and #$00FF
    sec
    sbc #$0004
    clc
    adc z:$02
    cmp #$0100
    bcs @loc_C2CD3E
    sta z:$02
    lda z:$1F
    sec
    sbc #$0004
    and #$00FF
    clc
    adc z:$04
    cmp #$0100
    bcc @loc_C2CD3F
@loc_C2CD3E:
    rts
@loc_C2CD3F:
    sta z:$03
    ldx z:$08
    lda z:$02
    sta a:oamBuffer+256,x
    lda a:$F646,y
    sta a:oamBuffer+258,x
    inx
    inx
    inx
    inx
    stx z:$08
    rts

sub_C2CD55:
    rep #$30
    .a16
    .i16
    ldx #$004C
    lda #$E0FF
@loc_C2CD5D:
    sta a:oamBuffer+256,x
    dex
    dex
    dex
    dex
    bpl @loc_C2CD5D
    rts

sub_C2CD67:
    rep #$10
    .i16
    jsr sub_C2CD70
    jsr sub_C2CE11
    rts

sub_C2CD70:
    .i16
    ldy #$0200
    sty z:$14
    sep #$20
    .a8
    lda #$83
    sta a:$E04F,y
    jsl Effect_LoadCommonTilesFar
    rep #$20
    .a16
    lda a:spritePaletteShadow+140
    sta a:$BF8C
    lda a:spritePaletteShadow+142
    sta a:$BF8E
    lda a:spritePaletteShadow+144
    sta a:$BF90
    lda a:spritePaletteShadow+146
    sta a:$BF92
    lda a:spritePaletteShadow+148
    sta a:$BF94
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    ldy #$1801
    sty a:DMAP7
    sty a:DMAP6
    lda #$7E
    sta a:A1B7
    sta a:A1B6
    lda #$02
    sta z:$EC
@loc_C2CDBC:
    bit z:$EC
    bne @loc_C2CDBC
    ldy #$39E0
    sty a:A1TL7
    lda #$80
    sta a:VMAIN
    ldy #$7200
    sty a:VMADDL
    lda #$04
@loc_C2CDD3:
    pha
    ldy #$0020
    sty a:DASL7
    sty a:DASL6
    lda #$80
    sta a:MDMAEN
    ldy #$CB00
    sty a:A1TL6
    lda #$40
    sta a:MDMAEN
    pla
    dec a
    bne @loc_C2CDD3
    ldy #$7300
    sty a:VMADDL
    lda #$08
@loc_C2CDF9:
    pha
    ldy #$CB00
    sty a:A1TL6
    ldy #$0020
    sty a:DASL6
    lda #$40
    sta a:MDMAEN
    pla
    dec a
    bne @loc_C2CDF9
    plb
    rts

sub_C2CE11:
    rep #$20
    .a16
    .i16
    ldx #$009E
@loc_C2CE16:
    lda f:data_C2CE21,x
    sta a:$F640,x
    dex
    bpl @loc_C2CE16
    rts

data_C2CE21:
    .incbin "rom/C2CE21.bin"

sub_C2CEC1:
    rep #$20
    .a16
    lda z:$B4
    dec a
    dec a
    sta z:$B4
    lda z:$B6
    dec a
    sta z:$B6
    sep #$10
    .i8
    lda #$0380
    sta a:A1TL7
    ldx #$C8
    stx a:A1B7
    lda #$1801
    sta a:DMAP7
    lda #$0060
    sta a:DASL7
    ldx #$80
    stx a:VMAIN
    lda #$4100
    sta a:VMADDL
    ldx #$80
    stx a:MDMAEN
    lda f:data_C80340
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    ora #$5800
    sta a:VMADDL
    ldx #$10
@loc_C2CF0B:
    lda #$3020
    sta a:VMDATAL
    lda #$3021
    sta a:VMDATAL
    dex
    bne @loc_C2CF0B
    ldx #$10
@loc_C2CF1C:
    lda #$3022
    sta a:VMDATAL
    lda #$3023
    sta a:VMDATAL
    dex
    bne @loc_C2CF1C
    ldx #$10
@loc_C2CF2D:
    lda #$3424
    sta a:VMDATAL
    lda #$3425
    sta a:VMDATAL
    dex
    bne @loc_C2CF2D
    ldx #$00
@loc_C2CF3E:
    lda f:data_C80340,x
    sta f:actors+3968,x
    inx
    inx
    cpx #$80
    bcc @loc_C2CF3E
    lda #$0001
    sta f:actors+3968
    lda #$EF80
    sta f:actors+3841
    sta f:actors+3844
    sta f:actors+3850
    lda #$EF82
    sta f:actors+3847
    lda #$0960
    sta f:actors+3872
    lda #$0160
    sta f:actors+3874
    lda #$0000
    sta f:actors+3876
    jsr sub_C2C7B2
    sep #$20
    .a8
    lda #$00
    sta f:actors+3852
    lda f:data_C80340
    asl a
    asl a
    sta f:actors+3840
    dec a
    sta f:actors+3843
    lda #$9F
    sta f:actors+3846
    lda #$40
    sta f:actors+3849
    lda #$0C
    sta z:$2C
    lda #$22
    sta a:W12SEL
    lda #$03
    sta a:W34SEL
    lda #$01
    sta a:TMW
    rtl

sub_C2CFB8:
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    lda #$01
    jsr sub_C2CFE0
    lda #$40
@loc_C2CFC6:
    xba
    jsr sub_C2CFD5
    xba
    dec a
    bne @loc_C2CFC6
    lda #$00
    jsr sub_C2CFE0
    plb
    rtl

sub_C2CFD5:
    sep #$20
    .a8
    lda #$02
    sta z:$EC
@loc_C2CFDB:
    bit z:$EC
    bne @loc_C2CFDB
    rts

sub_C2CFE0:
    xba
    jsr sub_C2CFD5
    .a8
    lda #$80
    sta a:VMAIN
    rep #$10
    .i16
    ldy #$1801
    sty a:DMAP7
    xba
    lsr a
    bcs @loc_C2D029
    ldy #$40B8
    sty a:VMADDL
    ldy #$7FF0
    sty a:A1TL7
    lda #$D2
    sta a:A1B7
    ldy #$0010
    sty a:DASL7
    lda #$80
    sta a:MDMAEN
    ldy #$4140
    sty a:VMADDL
    ldy #$8100
    sty a:A1TL7
    ldy #$0010
    sty a:DASL7
    lda #$80
    sta a:MDMAEN
    rts
@loc_C2D029:
    ldy #$40B8
    sty a:VMADDL
    ldy #$D057
    sty a:A1TL7
    lda #$02
    sta a:A1B7
    ldy #$0010
    sty a:DASL7
    lda #$80
    sta a:MDMAEN
    ldy #$4140
    sty a:VMADDL
    ldy #$0010
    sty a:DASL7
    lda #$80
    sta a:MDMAEN
    rts
    .incbin "rom/C2D057.bin"
