; engine/engine_c1b93e.s
; C1:B93E-C1:C8A9  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export sub_C1B93E, sub_C1BFE0, sub_C1C1A1, sub_C1C583, sub_C1C599

sub_C1B93E:
    sep #$20
    .a8
    rep #$10
    .i16
    lda z:$1E
    cmp #$80
    rep #$20
    .a16
    and #$000F
    bcs @loc_C1B958
    clc
    adc z:$12
    cmp z:$C0
    bcc @loc_C1B963
    sbc z:$C0
    bra @loc_C1B963
@loc_C1B958:
    eor #$FFFF
    sec
    adc z:$12
    bpl @loc_C1B963
    clc
    adc z:$C0
@loc_C1B963:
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
    and #$000F
    bcs @loc_C1B981
    clc
    adc z:$14
    cmp z:$C2
    bcc @loc_C1B98C
    sbc z:$C2
    bra @loc_C1B98C
@loc_C1B981:
    eor #$FFFF
    sec
    adc z:$14
    bpl @loc_C1B98C
    clc
    adc z:$C2
@loc_C1B98C:
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:$08
    tay
    lda [$0A],y
    and #$00FF
    sta z:$00
    asl a
    asl a
    tay
    sep #$20
    .a8
    ldx z:$10
    lda z:$00
    cmp z:$4D
    bcc @loc_C1B9C9
    cpx #$0600
    bcs @loc_C1B9BC
    lda a:$E02C,x
    bne @loc_C1B9BE
    rep #$20
    .a16
    lda [$0D],y
    bit #$4000
    bne @loc_C1B9C9
@loc_C1B9BC:
    sec
    rtl
@loc_C1B9BE:
    lda z:$FF
    bne @loc_C1B9C9
    lda z:$D0
    ora a:$E01C,x
    bne @loc_C1B9BC
@loc_C1B9C9:
    rep #$20
    lda [$0D],y
    bit #$1000
    sep #$20
    .a8
    beq @loc_C1B9E0
    cpx #$0600
    bcs @loc_C1B9BC
    lda z:$D0
    ora a:$E01C,x
    bne @loc_C1B9BC
@loc_C1B9E0:
    and #$08
    beq @loc_C1B9E6
    clc
    rtl
@loc_C1B9E6:
    jsr sub_C1BBE3
    rtl

sub_C1B9EA:
    php
    lda z:$1A
    lsr a
    clc
    adc z:$1E
    .a8
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @loc_C1BA05
    clc
    adc z:$12
    cmp z:$C0
    bcc @loc_C1BA10
    sbc z:$C0
    bra @loc_C1BA10
@loc_C1BA05:
    eor #$FFFF
    sec
    adc z:$12
    bpl @loc_C1BA10
    clc
    adc z:$C0
@loc_C1BA10:
    sta z:$04
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$08
    sep #$20
    .a8
    lda z:$1F
    bpl @loc_C1BA21
    eor #$7F
    inc a
@loc_C1BA21:
    clc
    adc #$04
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @loc_C1BA37
    adc z:$14
    cmp z:$C2
    bcc @loc_C1BA42
    sbc z:$C2
    bra @loc_C1BA42
@loc_C1BA37:
    eor #$FFFF
    sec
    adc z:$14
    bpl @loc_C1BA42
    clc
    adc z:$C2
@loc_C1BA42:
    pha
    xba
    sep #$20
    .a8
    lda z:$04
    rep #$20
    .a16
    and #$0F0F
    sta z:$04
    pla
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:$08
    sta z:$08
    tay
    lda [$0A],y
    and #$00FF
    asl a
    asl a
    tay
    sep #$20
    .a8
    lda [$0D],y
    sta z:$07
    iny
    iny
    lda [$0D],y
    sta z:$06
    and #$F0
    cmp #$10
    beq @loc_C1BA77
    stz z:$06
@loc_C1BA77:
    jsr sub_C1BE15
    bcs @loc_C1BA7F
    plp
    clc
    rts
@loc_C1BA7F:
    plp
    bcs @loc_C1BA88
    lda z:$02
    bne @loc_C1BA8A
@loc_C1BA86:
    stz z:$1E
@loc_C1BA88:
    sec
    rts
@loc_C1BA8A:
    cmp #$08
    bcc @loc_C1BAA6
    beq @loc_C1BAA2
    cmp #$09
    bne @loc_C1BA86
    lda z:$1E
    eor #$80
@loc_C1BA98:
    sta z:$1F
    stz z:$1E
    inc z:$1D
    sec
    brl sub_C1BAE2
@loc_C1BAA2:
    lda z:$1E
    bra @loc_C1BA98
@loc_C1BAA6:
    bit z:$1E
    bmi @loc_C1BAC6
    cmp #$05
    bne @loc_C1BAB7
    lda z:$1E
    sta z:$1F
    inc z:$1D
    brl sub_C1BBFB
@loc_C1BAB7:
    cmp #$07
    bne @loc_C1BA86
    lda z:$1E
    eor #$80
    sta z:$1F
    inc z:$1D
    brl sub_C1BBFB
@loc_C1BAC6:
    cmp #$04
    bne @loc_C1BAD3
    lda z:$1E
    sta z:$1F
    inc z:$1D
    brl sub_C1BBFB
@loc_C1BAD3:
    cmp #$06
    bne @loc_C1BA86
    lda z:$1E
    eor #$80
    sta z:$1F
    inc z:$1D
    brl sub_C1BBFB

sub_C1BAE2:
    php
    lda z:$1F
    clc
    .a8
    adc #$04
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @loc_C1BAFC
    clc
    adc z:$14
    cmp z:$C2
    bcc @loc_C1BB07
    sbc z:$C2
    bra @loc_C1BB07
@loc_C1BAFC:
    eor #$FFFF
    sec
    adc z:$14
    bpl @loc_C1BB07
    clc
    adc z:$C2
@loc_C1BB07:
    sta z:$04
    and #$0FF0
    asl a
    asl a
    asl a
    sta z:$08
    sep #$20
    .a8
    lda z:$1E
    bpl @loc_C1BB1A
    eor #$7F
    inc a
@loc_C1BB1A:
    sta z:$00
    lda z:$1A
    lsr a
    clc
    adc z:$00
    bpl @loc_C1BB33
    rep #$20
    .a16
    ora #$FF00
    clc
    adc z:$12
    bpl @loc_C1BB41
    clc
    adc z:$C0
    bra @loc_C1BB41
@loc_C1BB33:
    rep #$20
    and #$007F
    clc
    adc z:$12
    cmp z:$C0
    bcc @loc_C1BB41
    sbc z:$C0
@loc_C1BB41:
    pha
    xba
    sep #$20
    .a8
    lda z:$04
    rep #$20
    .a16
    xba
    and #$0F0F
    sta z:$04
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    and #$007F
    ora z:$08
    sta z:$08
    tay
    lda [$0A],y
    and #$00FF
    asl a
    asl a
    tay
    sep #$20
    .a8
    lda [$0D],y
    sta z:$07
    iny
    iny
    lda [$0D],y
    sta z:$06
    and #$F0
    cmp #$10
    beq @loc_C1BB78
    stz z:$06
@loc_C1BB78:
    jsr sub_C1BC37
    bcs @loc_C1BB80
    plp
    clc
    rts
@loc_C1BB80:
    plp
    bcs @loc_C1BB89
    lda z:$02
    bne @loc_C1BB8B
@loc_C1BB87:
    stz z:$1F
@loc_C1BB89:
    sec
    rts
@loc_C1BB8B:
    cmp #$08
    bcc @loc_C1BBA7
    beq @loc_C1BBA3
    cmp #$09
    bne @loc_C1BB87
    lda z:$1F
    eor #$80
@loc_C1BB99:
    sta z:$1E
    stz z:$1F
    inc z:$1C
    sec
    brl sub_C1B9EA
@loc_C1BBA3:
    lda z:$1F
    bra @loc_C1BB99
@loc_C1BBA7:
    bit z:$1F
    bmi @loc_C1BBC7
    cmp #$04
    bne @loc_C1BBB8
    lda z:$1F
    sta z:$1E
    inc z:$1C
    brl sub_C1BBFB
@loc_C1BBB8:
    cmp #$07
    bne @loc_C1BB87
    lda z:$1F
    eor #$80
    sta z:$1E
    inc z:$1C
    brl sub_C1BBFB
@loc_C1BBC7:
    cmp #$05
    bne @loc_C1BBD4
    lda z:$1F
    sta z:$1E
    inc z:$1C
    brl sub_C1BBFB
@loc_C1BBD4:
    cmp #$06
    bne @loc_C1BB87
    lda z:$1F
    eor #$80
    sta z:$1E
    inc z:$1C
    brl sub_C1BBFB

sub_C1BBE3:
    sep #$20
    .a8
    lda z:$1E
    bne @loc_C1BBF3
    lda z:$1F
    beq @loc_C1BBF1
    clc
    brl sub_C1BAE2
@loc_C1BBF1:
    sec
    rts
@loc_C1BBF3:
    lda z:$1F
    bne sub_C1BBFB
    clc
    brl sub_C1B9EA

sub_C1BBFB:
    sec
    jsr sub_C1B9EA
    bcs @loc_C1BC08
    sec
    jsr sub_C1BAE2
    bcs @loc_C1BC08
    rts
@loc_C1BC08:
    lda z:$1F
    pha
    stz z:$1F
    sec
    jsr sub_C1B9EA
    bcs @loc_C1BC15
    pla
    rts
@loc_C1BC15:
    pla
    sta z:$1F
    lda z:$1E
    pha
    stz z:$1E
    sec
    jsr sub_C1BAE2
    bcs @loc_C1BC25
    pla
    rts
@loc_C1BC25:
    pla
    stz z:$1E
    stz z:$1F
    sec
    rts

sub_C1BC2C:
    sec
    jsr sub_C1B9EA
    bcs @loc_C1BC36
    sec
    jsr sub_C1BAE2
@loc_C1BC36:
    rts

sub_C1BC37:
    sep #$20
    .a8
    lda z:$1A
    sta z:$03
    stz z:$02
    lda z:$07
    and #$07
    beq @loc_C1BC55
    cmp #$04
    bcs @loc_C1BC55
    cmp #$03
    beq @loc_C1BC69
    eor z:$1B
    and #$03
    cmp #$03
    beq @loc_C1BC69
@loc_C1BC55:
    lda z:$06
    and #$07
    bne @loc_C1BC85
    lda z:$04
    sec
    sbc z:$03
    bpl @loc_C1BC65
    brl @loc_C1BD16
@loc_C1BC65:
    clc
    rts
@loc_C1BC67:
    sec
    rts
@loc_C1BC69:
    lda z:$1E
    bne @loc_C1BC67
    lda z:$04
    cmp #$08
    bcs @loc_C1BC67
    lda #$09
    bit z:$1F
    bpl @loc_C1BC7B
    lda #$08
@loc_C1BC7B:
    sta z:$02
    lda z:$04
    sec
    sbc z:$03
    brl @loc_C1BD16
@loc_C1BC85:
    cmp #$04
    bne @loc_C1BCA3
    lda z:$04
    cmp z:$05
    bcs @loc_C1BC95
@loc_C1BC8F:
    lda #$04
    sta z:$02
    sec
    rts
@loc_C1BC95:
    beq @loc_C1BC8F
    sbc z:$03
    bmi @loc_C1BC8F
    cmp z:$05
    beq @loc_C1BC8F
    bcc @loc_C1BC8F
    clc
    rts
@loc_C1BCA3:
    cmp #$05
    bne @loc_C1BCC8
    bit z:$1F
    bmi @loc_C1BCB5
    lda z:$1E
    bne @loc_C1BCB5
    lda z:$04
    cmp #$02
    bcc @loc_C1BCC6
@loc_C1BCB5:
    lda z:$04
    cmp z:$05
    bcc @loc_C1BCC1
    lda #$05
    sta z:$02
    sec
    rts
@loc_C1BCC1:
    sec
    sbc z:$03
    bmi @loc_C1BD16
@loc_C1BCC6:
    clc
    rts
@loc_C1BCC8:
    cmp #$06
    bne @loc_C1BCE9
    lda z:$04
    eor #$0F
    cmp z:$05
    bcc @loc_C1BCDA
@loc_C1BCD4:
    lda #$06
    sta z:$02
    sec
    rts
@loc_C1BCDA:
    lda z:$04
    sec
    sbc z:$03
    bmi @loc_C1BCD4
    eor #$0F
    cmp z:$05
    bcs @loc_C1BCD4
    clc
    rts
@loc_C1BCE9:
    cmp #$07
    bne @loc_C1BD14
    bit z:$1F
    bpl @loc_C1BCFB
    lda z:$1E
    bne @loc_C1BCFB
    lda z:$04
    cmp #$02
    bcc @loc_C1BD12
@loc_C1BCFB:
    lda z:$04
    eor #$0F
    cmp z:$05
    bcs @loc_C1BD09
@loc_C1BD03:
    lda #$07
    sta z:$02
    sec
    rts
@loc_C1BD09:
    beq @loc_C1BD03
    lda z:$04
    sec
    sbc z:$03
    bmi @loc_C1BD16
@loc_C1BD12:
    clc
    rts
@loc_C1BD14:
    clc
    rts
@loc_C1BD16:
    eor #$FF
    inc a
@loc_C1BD19:
    sta z:$03
    lda #$0F
    sta z:$04
    lda z:$08
    and #$7F
    dec a
    bpl @loc_C1BD29
    lda z:$9C
    dec a
@loc_C1BD29:
    bit z:$08
    bpl @loc_C1BD2F
    ora #$80
@loc_C1BD2F:
    sta z:$08
    ldy z:$08
    lda [$0A],y
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    tay
    sep #$20
    .a8
    lda [$0D],y
    sta z:$07
    iny
    iny
    lda [$0D],y
    sta z:$06
    and #$F0
    cmp #$10
    beq @loc_C1BD51
    stz z:$06
@loc_C1BD51:
    lda z:$07
    and #$07
    beq @loc_C1BD67
    cmp #$04
    bcs @loc_C1BD67
    cmp #$03
    beq @loc_C1BD7E
    eor z:$1B
    and #$03
    cmp #$03
    beq @loc_C1BD7E
@loc_C1BD67:
    lda z:$06
    and #$07
    bne @loc_C1BD9D
    lda z:$03
    sec
    sbc #$10
    bpl @loc_C1BD19
    lda z:$02
    bne @loc_C1BD7C
    clc
    rts
@loc_C1BD7A:
    stz z:$02
@loc_C1BD7C:
    sec
    rts
@loc_C1BD7E:
    lda z:$1E
    bne @loc_C1BD7A
    lda z:$02
    bne @loc_C1BD7A
    lda z:$04
    sec
    sbc z:$03
    bmi @loc_C1BD7A
    cmp #$08
    bcc @loc_C1BD7A
    lda #$08
    bit z:$1F
    bpl @loc_C1BD99
    lda #$09
@loc_C1BD99:
    sta z:$02
    sec
    rts
@loc_C1BD9D:
    cmp #$04
    bne @loc_C1BDC8
    lda z:$04
    sec
    sbc z:$03
    bpl @loc_C1BDAE
@loc_C1BDA8:
    lda #$04
    sta z:$02
    sec
    rts
@loc_C1BDAE:
    sta z:$04
    bit z:$1F
    bpl @loc_C1BDBE
    lda z:$1E
    bne @loc_C1BDBE
    lda z:$04
    cmp #$0E
    bcs @loc_C1BDC6
@loc_C1BDBE:
    lda z:$04
    cmp z:$05
    beq @loc_C1BDA8
    bcc @loc_C1BDA8
@loc_C1BDC6:
    clc
    rts
@loc_C1BDC8:
    cmp #$05
    bne @loc_C1BDD8
    lda z:$02
    cmp #$08
    bcs @loc_C1BDD6
    lda #$05
    sta z:$02
@loc_C1BDD6:
    sec
    rts
@loc_C1BDD8:
    cmp #$06
    bne @loc_C1BE03
    lda z:$04
    sec
    sbc z:$03
    bpl @loc_C1BDE9
@loc_C1BDE3:
    lda #$06
    sta z:$02
    sec
    rts
@loc_C1BDE9:
    sta z:$04
    bit z:$1F
    bpl @loc_C1BDF9
    lda z:$1E
    bne @loc_C1BDF9
    lda z:$04
    cmp #$0E
    bcs @loc_C1BE01
@loc_C1BDF9:
    lda z:$04
    eor #$0F
    cmp z:$05
    bcs @loc_C1BDE3
@loc_C1BE01:
    clc
    rts
@loc_C1BE03:
    cmp #$07
    bne @loc_C1BE13
    lda z:$02
    cmp #$08
    bcs @loc_C1BE11
    lda #$07
    sta z:$02
@loc_C1BE11:
    sec
    rts
@loc_C1BE13:
    clc
    rts

sub_C1BE15:
    sep #$20
    .a8
    lda #$08
    sta z:$03
    stz z:$02
    lda z:$07
    and #$07
    beq @loc_C1BE33
    cmp #$04
    bcs @loc_C1BE33
    cmp #$03
    beq @loc_C1BE47
    eor z:$1B
    and #$03
    cmp #$03
    beq @loc_C1BE47
@loc_C1BE33:
    lda z:$06
    and #$07
    bne @loc_C1BE64
    lda z:$05
    sec
    sbc z:$03
    bpl @loc_C1BE43
@loc_C1BE40:
    brl @loc_C1BEF6
@loc_C1BE43:
    clc
    rts
@loc_C1BE45:
    sec
    rts
@loc_C1BE47:
    lda z:$1F
    bne @loc_C1BE45
    lda z:$05
    cmp #$08
    bcs @loc_C1BE45
    lda #$09
    bit z:$1E
    bpl @loc_C1BE59
    lda #$08
@loc_C1BE59:
    sta z:$02
    lda z:$05
    sec
    sbc z:$03
    bmi @loc_C1BE40
    sec
    rts
@loc_C1BE64:
    cmp #$04
    bne @loc_C1BE89
    bit z:$1E
    bmi @loc_C1BE76
    lda z:$1F
    bne @loc_C1BE76
    lda z:$05
    cmp #$04
    bcc @loc_C1BE87
@loc_C1BE76:
    lda z:$05
    cmp z:$04
    bcc @loc_C1BE82
    lda #$04
    sta z:$02
    sec
    rts
@loc_C1BE82:
    sec
    sbc z:$03
    bmi @loc_C1BEF6
@loc_C1BE87:
    clc
    rts
@loc_C1BE89:
    cmp #$05
    bne @loc_C1BEA8
    lda z:$05
    cmp z:$04
    bcs @loc_C1BE99
@loc_C1BE93:
    lda #$05
    sta z:$02
    sec
    rts
@loc_C1BE99:
    beq @loc_C1BE93
    sec
    sbc z:$03
    bmi @loc_C1BE93
    cmp z:$04
    bcc @loc_C1BE93
    beq @loc_C1BE93
    clc
    rts
@loc_C1BEA8:
    cmp #$06
    bne @loc_C1BEC9
    lda z:$04
    eor #$0F
    cmp z:$05
    bcc @loc_C1BEBA
@loc_C1BEB4:
    lda #$06
    sta z:$02
    sec
    rts
@loc_C1BEBA:
    lda z:$05
    sec
    sbc z:$03
    bmi @loc_C1BEB4
    eor #$0F
    cmp z:$04
    bcs @loc_C1BEB4
    clc
    rts
@loc_C1BEC9:
    cmp #$07
    bne @loc_C1BEF4
    bit z:$1E
    bpl @loc_C1BEDB
    lda z:$1F
    bne @loc_C1BEDB
    lda z:$05
    cmp #$04
    bcc @loc_C1BEF2
@loc_C1BEDB:
    lda z:$04
    eor #$0F
    cmp z:$05
    bcs @loc_C1BEE9
@loc_C1BEE3:
    lda #$07
    sta z:$02
    sec
    rts
@loc_C1BEE9:
    beq @loc_C1BEE3
    lda z:$05
    sec
    sbc z:$03
    bmi @loc_C1BEF6
@loc_C1BEF2:
    clc
    rts
@loc_C1BEF4:
    clc
    rts
@loc_C1BEF6:
    eor #$FF
    inc a
    sta z:$03
    lda #$0F
    sta z:$05
    lda z:$09
    asl z:$08
    rol a
    and #$7F
    dec a
    bpl @loc_C1BF0C
    lda z:$9D
    dec a
@loc_C1BF0C:
    lsr a
    sta z:$09
    ror z:$08
    ldy z:$08
    lda [$0A],y
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    tay
    sep #$20
    .a8
    lda [$0D],y
    sta z:$07
    iny
    iny
    lda [$0D],y
    sta z:$06
    and #$F0
    cmp #$10
    beq @loc_C1BF31
    stz z:$06
@loc_C1BF31:
    lda z:$07
    and #$07
    beq @loc_C1BF47
    cmp #$04
    bcs @loc_C1BF47
    cmp #$03
    beq @loc_C1BF57
    eor z:$1B
    and #$03
    cmp #$03
    beq @loc_C1BF57
@loc_C1BF47:
    lda z:$06
    and #$07
    bne @loc_C1BF74
    lda z:$02
    bne @loc_C1BF55
    clc
    rts
@loc_C1BF53:
    stz z:$02
@loc_C1BF55:
    sec
    rts
@loc_C1BF57:
    lda z:$1F
    bne @loc_C1BF53
    lda z:$02
    bne @loc_C1BF53
    lda z:$05
    sec
    sbc z:$03
    cmp #$08
    bcc @loc_C1BF53
    lda #$08
    bit z:$1E
    bpl @loc_C1BF70
    lda #$09
@loc_C1BF70:
    sta z:$02
    sec
    rts
@loc_C1BF74:
    cmp #$04
    bne @loc_C1BF84
    lda z:$02
    cmp #$08
    bcs @loc_C1BF82
    lda #$04
    sta z:$02
@loc_C1BF82:
    sec
    rts
@loc_C1BF84:
    cmp #$05
    bne @loc_C1BFA9
    bit z:$1E
    bpl @loc_C1BF96
    lda z:$1F
    bne @loc_C1BF96
    lda z:$05
    cmp #$0C
    bcs @loc_C1BFA7
@loc_C1BF96:
    lda z:$05
    sec
    sbc z:$03
    cmp z:$04
    bcs @loc_C1BFA5
@loc_C1BF9F:
    lda #$05
    sta z:$02
    sec
    rts
@loc_C1BFA5:
    beq @loc_C1BF9F
@loc_C1BFA7:
    clc
    rts
@loc_C1BFA9:
    cmp #$06
    bne @loc_C1BFCE
    bit z:$1E
    bmi @loc_C1BFBB
    lda z:$1F
    bne @loc_C1BFBB
    lda z:$05
    cmp #$0C
    bcs @loc_C1BFCC
@loc_C1BFBB:
    lda z:$05
    sec
    sbc z:$03
    eor #$0F
    cmp z:$04
    bcc @loc_C1BFCC
    lda #$06
    sta z:$02
    sec
    rts
@loc_C1BFCC:
    clc
    rts
@loc_C1BFCE:
    cmp #$07
    bne @loc_C1BFDE
    lda z:$02
    cmp #$08
    bcs @loc_C1BFDC
    lda #$07
    sta z:$02
@loc_C1BFDC:
    sec
    rts
@loc_C1BFDE:
    clc
    rts

sub_C1BFE0:
    sep #$30
    .a8
    .i8
    lda z:$9A
    bne @loc_C1BFE7
    rtl
@loc_C1BFE7:
    and #$0F
    sta z:$00
    phb
    lda #$7F
    sta z:$04
    pha
    plb
    stz z:$01
@loc_C1BFF4:
    sep #$30
    ldx z:$01
    lda #$00
    sta a:$8200,x
    dec a:$8208,x
    bpl @loc_C1C013
    lda a:$8209,x
    sta a:$8208,x
    inc a:$8200,x
    ldy a:$8201,x
    jsr sub_C1C026
    sep #$30
@loc_C1C013:
    lda z:$01
    clc
    adc #$10
    sta z:$01
    dec z:$00
    bne @loc_C1BFF4
    plb
    lda z:$9A
    ora #$80
    sta z:$9A
    rtl

sub_C1C026:
    rep #$20
    .a16
    .i8
    cpy #$02
    bcs @loc_C1C047
@loc_C1C02C:
    lda a:$8204,x
    clc
    adc #$0020
    and #$01E0
@loc_C1C036:
    sta a:$8204,x
    clc
    adc a:$8202,x
    sta a:$820A,x
    lda a:$8206,x
    sta a:$820C,x
    rts
@loc_C1C047:
    cpy #$04
    bcs @loc_C1C088
    lda a:$8204,x
    clc
    adc #$0002
    pha
    and #$0010
    sta z:$02
    pla
    adc z:$02
    and #$00FF
    sta a:$8204,x
    pha
    adc a:$8202,x
    sta z:$02
    ldy #$00
    lda ($02),y
    sta a:$8302,x
    ldy #$10
    lda ($02),y
    sta a:$8306,x
    pla
    and #$000F
    lsr a
    clc
    adc a:$8206,x
    sta a:$8300,x
    ora #$0008
    sta a:$8304,x
    rts
@loc_C1C088:
    cpy #$05
    bcs @loc_C1C099
@loc_C1C08C:
    lda a:$8204,x
    clc
    adc #$0040
    and #$03C0
    jmp @loc_C1C036
@loc_C1C099:
    cpy #$06
    bcs @loc_C1C09F
    bra @loc_C1C08C
@loc_C1C09F:
    cpy #$08
    bcs @loc_C1C0A6
    jmp @loc_C1C02C
@loc_C1C0A6:
    cpy #$0A
    bcs @loc_C1C0C5
    lda a:$8204,x
    clc
    adc #$0040
    and #$07C0
@loc_C1C0B4:
    sta a:$8204,x
    clc
    adc a:$8202,x
    sta a:$820A,x
    lda a:$8206,x
    sta a:$820C,x
    rts
@loc_C1C0C5:
    cpy #$0C
    bcs @loc_C1C125
    lda a:$8204,x
    clc
    adc #$0002
    pha
    and #$0010
    beq @loc_C1C0D9
    ora #$0020
@loc_C1C0D9:
    sta z:$02
    pla
    adc z:$02
    and #$03FF
@loc_C1C0E1:
    sta a:$8204,x
    pha
    adc a:$8202,x
    sta z:$02
    ldy #$00
    lda ($02),y
    sta a:$8302,x
    ldy #$10
    lda ($02),y
    sta a:$8306,x
    ldy #$20
    lda ($02),y
    sta a:$830A,x
    ldy #$30
    lda ($02),y
    sta a:$830E,x
    pla
    and #$000F
    lsr a
    clc
    adc a:$8206,x
    sta a:$8300,x
    ora #$0008
    sta a:$8304,x
    eor #$0018
    sta a:$8308,x
    ora #$0008
    sta a:$830C,x
    rts
@loc_C1C125:
    cpy #$0D
    bcs @loc_C1C136
    lda a:$8204,x
    clc
    adc #$0040
    and #$00FF
    jmp @loc_C1C0B4
@loc_C1C136:
    cpy #$0E
    bcs @loc_C1C155
    lda a:$8204,x
    clc
    adc #$0002
    pha
    and #$0010
    beq @loc_C1C14A
    ora #$0020
@loc_C1C14A:
    sta z:$02
    pla
    adc z:$02
    and #$007F
    jmp @loc_C1C0E1
@loc_C1C155:
    lda a:$8204,x
    clc
    adc #$0040
    and #$03C0
    jmp @loc_C1C0B4

loc_C1C162:
    sep #$30
    .a8
    .i8
    ldx #$0F
@loc_C1C166:
    jsr sub_C1C1EF
    jsr sub_C1C28B
    dex
    bne @loc_C1C166
    jsr sub_C1C1EF
    jmp sub_C1C486

loc_C1C175:
    sep #$30
    .a8
    .i8
    ldx #$0F
@loc_C1C179:
    jsr sub_C1C23E
    jsr sub_C1C2DA
    dex
    bne @loc_C1C179
    jsr sub_C1C23E
    jmp sub_C1C486

loc_C1C188:
    sep #$30
    .a8
    .i8
    ldx #$0F
@loc_C1C18C:
    jsr sub_C1C327
    dex
    bne @loc_C1C18C
    jmp sub_C1C486

sub_C1C195:
    sep #$30
    .a8
    .i8
    ldx #$0F
@loc_C1C199:
    jsr sub_C1C357
    bne @loc_C1C199
    jmp sub_C1C486

sub_C1C1A1:
    .a8
    cmp #$0C
    bcs @loc_C1C1B3
    cmp #$08
    beq loc_C1C162
    cmp #$09
    beq loc_C1C175
    cmp #$0A
    beq loc_C1C188
    bra sub_C1C195
@loc_C1C1B3:
    beq @loc_C1C1BF
    cmp #$0D
    beq @loc_C1C1CD
    cmp #$0E
    beq @loc_C1C1D5
    bra @loc_C1C1E2
@loc_C1C1BF:
    sep #$30
    .i8
    jsr sub_C1C386
    jsr sub_C1C3D3
    jsr sub_C1C386
    jmp sub_C1C486
@loc_C1C1CD:
    sep #$30
    jsr sub_C1C420
    jmp sub_C1C486
@loc_C1C1D5:
    sep #$30
    ldx #$0F
@loc_C1C1D9:
    jsr sub_C1C491
    dex
    bne @loc_C1C1D9
    jmp sub_C1C486
@loc_C1C1E2:
    sep #$30
    ldx #$0F
@loc_C1C1E6:
    jsr sub_C1C50A
    dex
    bne @loc_C1C1E6
    jmp sub_C1C486

sub_C1C1EF:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$0A
    adc #$0020
    sta z:$08
    adc #$0020
    sta z:$0C
    sep #$30
    .a8
    .i8
    ldy #$00
@loc_C1C207:
    lda ($06),y
    cmp #$80
    lda ($0A),y
    rol a
    sta ($0C),y
    lda ($06),y
    rol a
    sta ($08),y
    iny
    lda ($06),y
    cmp #$80
    lda ($0A),y
    rol a
    sta ($0C),y
    lda ($06),y
    rol a
    sta ($08),y
    iny
    rep #$20
    .a16
    lda ($06),y
    sta ($08),y
    lda ($0A),y
    sta ($0C),y
    sep #$20
    .a8
    iny
    iny
    cpy #$20
    bcc @loc_C1C207
    rep #$20
    .a16
    lda z:$08
    sta z:$06
    rts

sub_C1C23E:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$0A
    adc #$0020
    sta z:$08
    adc #$0020
    sta z:$0C
    sep #$30
    .a8
    .i8
    ldy #$00
@loc_C1C256:
    lda ($0A),y
    pha
    lsr a
    lda ($06),y
    ror a
    sta ($08),y
    pla
    ror a
    sta ($0C),y
    iny
    lda ($0A),y
    pha
    lsr a
    lda ($06),y
    ror a
    sta ($08),y
    pla
    ror a
    sta ($0C),y
    iny
    rep #$20
    .a16
    lda ($06),y
    sta ($08),y
    lda ($0A),y
    sta ($0C),y
    sep #$20
    .a8
    iny
    iny
    cpy #$20
    bcc @loc_C1C256
    rep #$20
    .a16
    lda z:$08
    sta z:$06
    rts

sub_C1C28B:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$0A
    adc #$0020
    sta z:$08
    adc #$0020
    sta z:$0C
    sep #$30
    .a8
    .i8
    ldy #$00
@loc_C1C2A3:
    rep #$20
    .a16
    lda ($06),y
    sta ($08),y
    lda ($0A),y
    sta ($0C),y
    sep #$20
    .a8
    iny
    iny
    lda ($06),y
    cmp #$80
    lda ($0A),y
    rol a
    sta ($0C),y
    lda ($06),y
    rol a
    sta ($08),y
    iny
    lda ($06),y
    cmp #$80
    lda ($0A),y
    rol a
    sta ($0C),y
    lda ($06),y
    rol a
    sta ($08),y
    iny
    cpy #$20
    bcc @loc_C1C2A3
    rep #$20
    .a16
    lda z:$08
    sta z:$06
    rts

sub_C1C2DA:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$0A
    adc #$0020
    sta z:$08
    adc #$0020
    sta z:$0C
    sep #$30
    .a8
    .i8
    ldy #$00
@loc_C1C2F2:
    rep #$20
    .a16
    lda ($06),y
    sta ($08),y
    lda ($0A),y
    sta ($0C),y
    sep #$20
    .a8
    iny
    iny
    lda ($0A),y
    pha
    lsr a
    lda ($06),y
    ror a
    sta ($08),y
    pla
    ror a
    sta ($0C),y
    iny
    lda ($0A),y
    pha
    lsr a
    lda ($06),y
    ror a
    sta ($08),y
    pla
    ror a
    sta ($0C),y
    iny
    cpy #$20
    bcc @loc_C1C2F2
    rep #$20
    .a16
    lda z:$08
    sta z:$06
    rts

sub_C1C327:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$0A
    adc #$0020
    sta z:$08
    adc #$0020
    sta z:$0C
    sep #$30
    .a8
    .i8
    ldy #$1F
@loc_C1C33F:
    lda ($06),y
    cmp #$80
    lda ($0A),y
    rol a
    sta ($0C),y
    lda ($06),y
    rol a
    sta ($08),y
    dey
    bpl @loc_C1C33F
    rep #$20
    .a16
    lda z:$08
    sta z:$06
    rts

sub_C1C357:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$0A
    adc #$0020
    sta z:$08
    adc #$0020
    sta z:$0C
    sep #$30
    .a8
    .i8
    ldy #$1F
@loc_C1C36F:
    lda ($0A),y
    pha
    lsr a
    lda ($06),y
    ror a
    sta ($08),y
    pla
    ror a
    sta ($0C),y
    dey
    bpl @loc_C1C36F
    rep #$20
    .a16
    lda z:$08
    sta z:$06
    rts

sub_C1C386:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$0A
    adc #$0020
    sta z:$08
    adc #$0020
    sta z:$0C
    sep #$30
    .a8
    .i8
    ldy #$00
@loc_C1C39E:
    lda ($06),y
    xba
    lda ($0A),y
    jsr sub_C1C44F
    sta ($0C),y
    xba
    sta ($08),y
    iny
    lda ($06),y
    xba
    lda ($0A),y
    jsr sub_C1C44F
    sta ($0C),y
    xba
    sta ($08),y
    iny
    rep #$20
    .a16
    lda ($06),y
    sta ($08),y
    lda ($0A),y
    sta ($0C),y
    sep #$20
    .a8
    iny
    iny
    cpy #$20
    bcc @loc_C1C39E
    rep #$20
    .a16
    lda z:$08
    sta z:$06
    rts

sub_C1C3D3:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$0A
    adc #$0020
    sta z:$08
    adc #$0020
    sta z:$0C
    sep #$30
    .a8
    .i8
    ldy #$00
@loc_C1C3EB:
    rep #$20
    .a16
    lda ($06),y
    sta ($08),y
    lda ($0A),y
    sta ($0C),y
    sep #$20
    .a8
    iny
    iny
    lda ($06),y
    xba
    lda ($0A),y
    jsr sub_C1C44F
    sta ($0C),y
    xba
    sta ($08),y
    iny
    lda ($06),y
    xba
    lda ($0A),y
    jsr sub_C1C44F
    sta ($0C),y
    xba
    sta ($08),y
    iny
    cpy #$20
    bcc @loc_C1C3EB
    rep #$20
    .a16
    lda z:$08
    sta z:$06
    rts

sub_C1C420:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$0A
    adc #$0020
    sta z:$08
    adc #$0020
    sta z:$0C
    sep #$30
    .a8
    .i8
    ldy #$1F
@loc_C1C438:
    lda ($06),y
    xba
    lda ($0A),y
    jsr sub_C1C44F
    sta ($0C),y
    xba
    sta ($08),y
    dey
    bpl @loc_C1C438
    rep #$20
    .a16
    lda z:$08
    sta z:$06
    rts

sub_C1C44F:
    rep #$20
    .a16
    lsr a
    rol z:$00
    lsr a
    rol z:$00
    lsr a
    rol z:$00
    lsr a
    rol z:$00
    lsr a
    rol z:$00
    lsr a
    rol z:$00
    lsr a
    rol z:$00
    lsr a
    rol z:$00
    lsr a
    rol z:$00
    lsr a
    rol z:$00
    lsr a
    rol z:$00
    lsr a
    rol z:$00
    lsr a
    rol z:$00
    lsr a
    rol z:$00
    lsr a
    rol z:$00
    lsr a
    rol z:$00
    lda z:$00
    sep #$20
    .a8
    rts

sub_C1C486:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0040
    sta z:$06
    rts

sub_C1C491:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$0A
    adc #$0020
    sta z:$08
    adc #$0020
    sta z:$0C
    .i8
    ldy #$00
    lda ($06),y
    sta z:$02
@loc_C1C4AB:
    iny
    iny
    lda ($06),y
    dey
    dey
    sta ($08),y
    iny
    iny
    cpy #$0E
    bcc @loc_C1C4AB
    ldy #$00
    lda ($0A),y
    ldy #$0E
    sta ($08),y
    ldy #$00
@loc_C1C4C3:
    iny
    iny
    lda ($0A),y
    dey
    dey
    sta ($0C),y
    iny
    iny
    cpy #$0E
    bcc @loc_C1C4C3
    lda z:$02
    sta ($0C),y
    iny
    iny
    lda ($06),y
    sta z:$02
@loc_C1C4DB:
    iny
    iny
    lda ($06),y
    dey
    dey
    sta ($08),y
    iny
    iny
    cpy #$1E
    bcc @loc_C1C4DB
    ldy #$10
    lda ($0A),y
    ldy #$1E
    sta ($08),y
    ldy #$10
@loc_C1C4F3:
    iny
    iny
    lda ($0A),y
    dey
    dey
    sta ($0C),y
    iny
    iny
    cpy #$1E
    bcc @loc_C1C4F3
    lda z:$02
    sta ($0C),y
    lda z:$08
    sta z:$06
    rts

sub_C1C50A:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$0A
    adc #$0020
    sta z:$08
    adc #$0020
    sta z:$0C
    .i8
    ldy #$1E
    lda ($0A),y
    sta z:$02
@loc_C1C524:
    dey
    dey
    lda ($0A),y
    iny
    iny
    sta ($0C),y
    dey
    dey
    cpy #$12
    bcs @loc_C1C524
    ldy #$1E
    lda ($06),y
    ldy #$10
    sta ($0C),y
    ldy #$1E
@loc_C1C53C:
    dey
    dey
    lda ($06),y
    iny
    iny
    sta ($08),y
    dey
    dey
    cpy #$12
    bcs @loc_C1C53C
    lda z:$02
    sta ($08),y
    dey
    dey
    lda ($0A),y
    sta z:$02
@loc_C1C554:
    dey
    dey
    lda ($0A),y
    iny
    iny
    sta ($0C),y
    dey
    dey
    cpy #$02
    bcs @loc_C1C554
    ldy #$0E
    lda ($06),y
    ldy #$00
    sta ($0C),y
    ldy #$0E
@loc_C1C56C:
    dey
    dey
    lda ($06),y
    iny
    iny
    sta ($08),y
    dey
    dey
    cpy #$02
    bcs @loc_C1C56C
    lda z:$02
    sta ($08),y
    lda z:$08
    sta z:$06
    rts

sub_C1C583:
    sep #$20
    .a8
    sta z:$08
    xba
    bne @loc_C1C58E
    jsr sub_C1C5D1
    rtl
@loc_C1C58E:
    dec a
    bne @loc_C1C595
    jsr sub_C1C731
    rtl
@loc_C1C595:
    jsr sub_C1C8A9
    rtl

sub_C1C599:
    sep #$20
    .a8
    phb
    pha
    plb
    rep #$10
    .i16
    stx z:$02
    lda z:$03
    lsr a
    sta z:$04
    asl a
    asl a
    asl a
    asl a
    ora z:$01
    sta z:$01
    stz z:$00
    ldx z:$00
    lda z:$04
    cmp #$03
    bcc @loc_C1C5BB
    sbc #$03
@loc_C1C5BB:
    cmp #$00
    beq @loc_C1C5CC
    dec a
    beq @loc_C1C5C7
    jsr sub_C1C8A9
    plb
    rtl
@loc_C1C5C7:
    jsr sub_C1C731
    plb
    rtl
@loc_C1C5CC:
    jsr sub_C1C5D1
    plb
    rtl

sub_C1C5D1:
    lda a:$0001,y
    and a:$0002,y
    .a8
    eor #$FF
    sta z:$00
    and a:$0000,y
    sta f:$7E2000,x
    lda a:$0001,y
    and z:$00
    sta f:$7E2001,x
    lda a:$0002,y
    and z:$00
    sta f:$7E2010,x
    lda #$00
    sta f:$7E2011,x
    lda a:$0004,y
    and a:$0005,y
    eor #$FF
    sta z:$00
    and a:$0003,y
    sta f:$7E2002,x
    lda a:$0004,y
    and z:$00
    sta f:$7E2003,x
    lda a:$0005,y
    and z:$00
    sta f:$7E2012,x
    lda #$00
    sta f:$7E2013,x
    lda a:$0007,y
    and a:$0008,y
    eor #$FF
    sta z:$00
    and a:$0006,y
    sta f:$7E2004,x
    lda a:$0007,y
    and z:$00
    sta f:$7E2005,x
    lda a:$0008,y
    and z:$00
    sta f:$7E2014,x
    lda #$00
    sta f:$7E2015,x
    lda a:$000A,y
    and a:$000B,y
    eor #$FF
    sta z:$00
    and a:$0009,y
    sta f:$7E2006,x
    lda a:$000A,y
    and z:$00
    sta f:$7E2007,x
    lda a:$000B,y
    and z:$00
    sta f:$7E2016,x
    lda #$00
    sta f:$7E2017,x
    lda a:$000D,y
    and a:$000E,y
    eor #$FF
    sta z:$00
    and a:$000C,y
    sta f:$7E2008,x
    lda a:$000D,y
    and z:$00
    sta f:$7E2009,x
    lda a:$000E,y
    and z:$00
    sta f:$7E2018,x
    lda #$00
    sta f:$7E2019,x
    lda a:$0010,y
    and a:$0011,y
    eor #$FF
    sta z:$00
    and a:$000F,y
    sta f:$7E200A,x
    lda a:$0010,y
    and z:$00
    sta f:$7E200B,x
    lda a:$0011,y
    and z:$00
    sta f:$7E201A,x
    lda #$00
    sta f:$7E201B,x
    lda a:$0013,y
    and a:$0014,y
    eor #$FF
    sta z:$00
    and a:$0012,y
    sta f:$7E200C,x
    lda a:$0013,y
    and z:$00
    sta f:$7E200D,x
    lda a:$0014,y
    and z:$00
    sta f:$7E201C,x
    lda #$00
    sta f:$7E201D,x
    lda a:$0016,y
    and a:$0017,y
    eor #$FF
    sta z:$00
    and a:$0015,y
    sta f:$7E200E,x
    lda a:$0016,y
    and z:$00
    sta f:$7E200F,x
    lda a:$0017,y
    and z:$00
    sta f:$7E201E,x
    lda #$00
    sta f:$7E201F,x
    rep #$20
    .a16
    txa
    clc
    adc #$0020
    tax
    tya
    clc
    adc #$0018
    tay
    sep #$20
    .a8
    dec z:$08
    beq @loc_C1C730
    brl sub_C1C5D1
@loc_C1C730:
    rts

sub_C1C731:
    lda a:$0000,y
    .a8
    eor #$FF
    sta f:$7E2000,x
    eor #$FF
    eor a:$0001,y
    sta f:$7E2001,x
    lda a:$0002,y
    eor #$FF
    and f:$7E2001,x
    sta f:$7E2010,x
    lda a:$0000,y
    and a:$0001,y
    eor a:$0002,y
    sta f:$7E2011,x
    lda a:$0003,y
    eor #$FF
    sta f:$7E2002,x
    eor #$FF
    eor a:$0004,y
    sta f:$7E2003,x
    lda a:$0005,y
    eor #$FF
    and f:$7E2003,x
    sta f:$7E2012,x
    lda a:$0003,y
    and a:$0004,y
    eor a:$0005,y
    sta f:$7E2013,x
    lda a:$0006,y
    eor #$FF
    sta f:$7E2004,x
    eor #$FF
    eor a:$0007,y
    sta f:$7E2005,x
    lda a:$0008,y
    eor #$FF
    and f:$7E2005,x
    sta f:$7E2014,x
    lda a:$0006,y
    and a:$0007,y
    eor a:$0008,y
    sta f:$7E2015,x
    lda a:$0009,y
    eor #$FF
    sta f:$7E2006,x
    eor #$FF
    eor a:$000A,y
    sta f:$7E2007,x
    lda a:$000B,y
    eor #$FF
    and f:$7E2007,x
    sta f:$7E2016,x
    lda a:$0009,y
    and a:$000A,y
    eor a:$000B,y
    sta f:$7E2017,x
    lda a:$000C,y
    eor #$FF
    sta f:$7E2008,x
    eor #$FF
    eor a:$000D,y
    sta f:$7E2009,x
    lda a:$000E,y
    eor #$FF
    and f:$7E2009,x
    sta f:$7E2018,x
    lda a:$000C,y
    and a:$000D,y
    eor a:$000E,y
    sta f:$7E2019,x
    lda a:$000F,y
    eor #$FF
    sta f:$7E200A,x
    eor #$FF
    eor a:$0010,y
    sta f:$7E200B,x
    lda a:$0011,y
    eor #$FF
    and f:$7E200B,x
    sta f:$7E201A,x
    lda a:$000F,y
    and a:$0010,y
    eor a:$0011,y
    sta f:$7E201B,x
    lda a:$0012,y
    eor #$FF
    sta f:$7E200C,x
    eor #$FF
    eor a:$0013,y
    sta f:$7E200D,x
    lda a:$0014,y
    eor #$FF
    and f:$7E200D,x
    sta f:$7E201C,x
    lda a:$0012,y
    and a:$0013,y
    eor a:$0014,y
    sta f:$7E201D,x
    lda a:$0015,y
    eor #$FF
    sta f:$7E200E,x
    eor #$FF
    eor a:$0016,y
    sta f:$7E200F,x
    lda a:$0017,y
    eor #$FF
    and f:$7E200F,x
    sta f:$7E201E,x
    lda a:$0015,y
    and a:$0016,y
    eor a:$0017,y
    sta f:$7E201F,x
    rep #$20
    .a16
    txa
    clc
    adc #$0020
    tax
    tya
    clc
    adc #$0018
    tay
    sep #$20
    .a8
    dec z:$08
    beq @loc_C1C8A8
    brl sub_C1C731
@loc_C1C8A8:
    rts
