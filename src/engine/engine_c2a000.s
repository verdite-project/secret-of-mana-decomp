; engine/engine_c2a000.s
; C2:A000-C2:AFE3  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export sub_C2A000, sub_C2A2E8, sub_C2A360, sub_C2A39F, sub_C2A407, sub_C2A480, sub_C2A6C5
.export sub_C2A801, sub_C2A852, sub_C2A914, sub_C2A943, sub_C2AA17, sub_C2AA5C, sub_C2AB03
.export sub_C2AB30, sub_C2AB42, sub_C2AB54, sub_C2ABCA, sub_C2ACA8, sub_C2ADAA, sub_C2ADEE
.export sub_C2AEF4, sub_C2AF7D, sub_C2AFD0

sub_C2A000:
    sep #$30
    .a8
    .i8
    phb
    lda #$7F
    pha
    plb
    lda z:$1C
    and #$3F
    xba
    and #$00
    rep #$30
    .a16
    .i16
    sta z:$10
    lsr a
    adc z:$10
    sta z:$10
    tax
    clc
    adc #$00C0
    sta z:$12
    lda #$B800
    sta z:$14
    bit z:$1B
    bvc @loc_C2A029
    ldx z:$12
@loc_C2A029:
    jsr sub_C2A043
    lda #$BC00
    sta z:$14
    ldx z:$12
    bit z:$1B
    bmi @loc_C2A039
    ldx z:$10
@loc_C2A039:
    jsr sub_C2A043
    jsr sub_C2A069
    sep #$30
    .a8
    .i8
    plb
    rtl

sub_C2A043:
    .i16
    ldy #$0000
@loc_C2A046:
    lda f:data_CB0400,x
    .a16
    and #$00FF
    inx
    asl a
    asl a
    phx
    tax
    lda f:Tilesets_PropertiesAndData,x
    sta ($14),y
    iny
    iny
    lda f:data_CB0002,x
    sta ($14),y
    iny
    iny
    plx
    cpy #$0300
    bcc @loc_C2A046
    rts

sub_C2A069:
    sep #$30
    .a8
    .i8
    lda z:$1C
    and #$3F
    sta z:$00
    asl a
    clc
    adc z:$00
    tax
    rep #$20
    .a16
    lda f:data_CB4000,x
    sta z:$10
    lda f:data_CB4002,x
    ora #$00C0
    sta z:$12
    lda #$C000
    sta z:$14
    lda #$C800
    sta z:$16
    lda #$0300
    sta z:$18
    stz z:$04
    sep #$20
    .a8
    ldy #$00
    lda [$10],y
    sta z:$00
    ldx #$04
@loc_C2A0A2:
    sep #$20
    asl z:$00
    rol a
    asl z:$00
    rol a
    dex
    bne @loc_C2A0BF
    ldx #$04
    inc z:$10
    bne @loc_C2A0B9
    inc z:$11
    bne @loc_C2A0B9
    inc z:$12
@loc_C2A0B9:
    pha
    lda [$10],y
    sta z:$00
    pla
@loc_C2A0BF:
    and #$03
    beq @loc_C2A0D1
    cmp #$03
    beq @loc_C2A11B
    cmp #$01
    bne @loc_C2A0CF
    inc z:$04
    bra @loc_C2A0D1
@loc_C2A0CF:
    dec z:$04
@loc_C2A0D1:
    rep #$20
    .a16
    lda z:$04
    bit z:$1B
    bpl @loc_C2A0FF
    bvc @loc_C2A0F3
    dec z:$18
    bpl @loc_C2A0A2
@loc_C2A0DF:
    sta ($14),y
    inc z:$14
    inc z:$14
@loc_C2A0E5:
    sta ($16),y
    lda z:$16
    inc a
    inc a
    sta z:$16
    cmp #$CE00
    bcc @loc_C2A0A2
    rts
@loc_C2A0F3:
    dec z:$18
    bmi @loc_C2A0E5
    sta ($14),y
    inc z:$14
    inc z:$14
    bra @loc_C2A0A2
@loc_C2A0FF:
    bvc @loc_C2A0DF
    dec z:$18
    bmi @loc_C2A10D
    sta ($16),y
    inc z:$16
    inc z:$16
    bra @loc_C2A0A2
@loc_C2A10D:
    sta ($14),y
    lda z:$14
    inc a
    inc a
    sta z:$14
    cmp #$C600
    bcc @loc_C2A0A2
    rts
@loc_C2A11B:
    asl z:$00
    rol a
    asl z:$00
    rol a
    dex
    bne @loc_C2A136
    ldx #$04
    inc z:$10
    bne @loc_C2A130
    inc z:$11
    bne @loc_C2A130
    inc z:$12
@loc_C2A130:
    pha
    lda [$10],y
    sta z:$00
    pla
@loc_C2A136:
    .a8
    and #$03
    cmp #$02
    bcs @loc_C2A147
    sta z:$01
    jsr sub_C2A227
    jsr sub_C2A15B
    jmp @loc_C2A0D1
@loc_C2A147:
    bne @loc_C2A155
    jsr sub_C2A282
    jsr sub_C2A227
    jsr sub_C2A17C
    jmp @loc_C2A0D1
@loc_C2A155:
    jsr sub_C2A19D
    jmp @loc_C2A0D1

sub_C2A15B:
    sep #$30
    .a8
    .i8
    lsr z:$01
    bcs @loc_C2A16B
    clc
    adc z:$04
    sta z:$04
    bcc @loc_C2A16A
    inc z:$05
@loc_C2A16A:
    rts
@loc_C2A16B:
    eor #$3F
    inc a
    sta z:$01
    lda z:$04
    sec
    sbc z:$01
    sta z:$04
    bcs @loc_C2A17B
    dec z:$05
@loc_C2A17B:
    rts

sub_C2A17C:
    sep #$30
    .a8
    .i8
    cmp #$20
    bcs @loc_C2A18C
    clc
    adc z:$04
    sta z:$04
    bcc @loc_C2A18B
    inc z:$05
@loc_C2A18B:
    rts
@loc_C2A18C:
    eor #$3F
    inc a
    sta z:$01
    lda z:$04
    sec
    sbc z:$01
    sta z:$04
    bcs @loc_C2A19C
    dec z:$05
@loc_C2A19C:
    rts

sub_C2A19D:
    lda z:$00
    sta z:$02
    rep #$20
    .a16
    iny
    lda [$10],y
    xba
    sta z:$00
    dey
    lda z:$10
    clc
    adc #$0002
    sta z:$10
    bcc @loc_C2A1B6
    inc z:$12
@loc_C2A1B6:
    lda z:$01
    sta z:$04
    .i8
    cpx #$04
    bne @loc_C2A1BF
    rts
@loc_C2A1BF:
    cpx #$03
    bne @loc_C2A1DE
    sep #$20
    .a8
    xba
    lsr a
    lsr a
    xba
    rep #$20
    .a16
    asl a
    asl a
    sta z:$04
    sep #$20
    .a8
    asl z:$00
    rol a
    asl z:$00
    rol a
    and #$03
    ora z:$04
    sta z:$04
    rts
@loc_C2A1DE:
    cpx #$02
    bne @loc_C2A204
    sep #$20
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    xba
    rep #$20
    .a16
    asl a
    asl a
    asl a
    asl a
    sta z:$04
    sep #$20
    .a8
    lda z:$00
    asl a
    rol a
    rol a
    rol a
    sta z:$00
    rol a
    and #$0F
    ora z:$04
    sta z:$04
    rts
@loc_C2A204:
    sep #$20
    xba
    asl a
    rol a
    rol a
    xba
    rep #$20
    .a16
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta z:$04
    sep #$20
    .a8
    lda z:$00
    lsr a
    ror a
    pha
    ror a
    sta z:$00
    pla
    and #$3F
    ora z:$04
    sta z:$04
    rts

sub_C2A227:
    .i8
    cpx #$03
    bcc @loc_C2A24C
    lda z:$00
    pha
    lsr a
    ror a
    ror a
    sta z:$00
    dex
    dex
    dex
    bne @loc_C2A248
    ldx #$04
    inc z:$10
    bne @loc_C2A244
    inc z:$11
    bne @loc_C2A244
    inc z:$12
@loc_C2A244:
    lda [$10],y
    sta z:$00
@loc_C2A248:
    pla
    lsr a
    lsr a
    rts
@loc_C2A24C:
    lda z:$00
    lsr a
    lsr a
    .a8
    and #$3C
    cpx #$02
    beq @loc_C2A258
    and #$30
@loc_C2A258:
    sta z:$02
    inc z:$10
    bne @loc_C2A264
    inc z:$11
    bne @loc_C2A264
    inc z:$12
@loc_C2A264:
    lda [$10],y
    asl a
    rol a
    sta z:$00
    rol a
    cpx #$02
    bne @loc_C2A275
    and #$03
    ldx #$03
    bra @loc_C2A27F
@loc_C2A275:
    asl z:$00
    rol a
    asl z:$00
    rol a
    and #$0F
    ldx #$02
@loc_C2A27F:
    ora z:$02
    rts

sub_C2A282:
    .i8
    cpx #$02
    bcc @loc_C2A2C6
    lda z:$00
    asl a
    rol a
    rol a
    rol a
    sta z:$00
    rol a
    pha
    dex
    dex
    bne @loc_C2A2A4
    ldx #$04
    inc z:$10
    bne @loc_C2A2A0
    inc z:$11
    bne @loc_C2A2A0
    inc z:$12
@loc_C2A2A0:
    lda [$10],y
    sta z:$00
@loc_C2A2A4:
    pla
@loc_C2A2A5:
    .a8
    and #$0F
    asl a
    asl a
    cmp #$20
    bcs @loc_C2A2B8
    sta z:$01
    lda z:$05
    and #$E3
    ora z:$01
    sta z:$05
    rts
@loc_C2A2B8:
    asl a
    asl a
    asl a
    sta z:$01
    lda z:$05
    and #$1F
    ora z:$01
    sta z:$05
    rts
@loc_C2A2C6:
    lda z:$00
    asl a
    rol a
    rol a
    asl a
    asl a
    sta z:$01
    inc z:$10
    bne @loc_C2A2D9
    inc z:$11
    bne @loc_C2A2D9
    inc z:$12
@loc_C2A2D9:
    lda [$10],y
    asl a
    rol a
    sta z:$00
    rol a
    and #$03
    ldx #$03
    ora z:$01
    bra @loc_C2A2A5

sub_C2A2E8:
    rep #$20
    .a16
    lda #$0000
    sta a:$E006,x
    sta a:$E008,x
    sta a:$E00A,x
    sta a:$E010,x
    sta a:$E012,x
    sta a:$E014,x
    sta a:$E016,x
    sta a:$E018,x
    sta a:$E01A,x
    sta a:$E01C,x
    sta a:$E01E,x
    sta a:$E020,x
    sta a:$E022,x
    sta a:$E02C,x
    sta a:$E02E,x
    sta a:$E030,x
    sta a:$E036,x
    sta a:$E038,x
    sta a:$E040,x
    sta a:$E042,x
    sta a:$E044,x
    sta a:$E046,x
    sta a:$E048,x
    sta a:$E04A,x
    sta a:$E04C,x
    sta a:$E04E,x
    sta a:$E050,x
    sta a:$E052,x
    sta a:$E054,x
    sta a:$E056,x
    sta a:$E058,x
    sta a:$E060,x
    sta a:$E083,x
    sta a:$E100,x
    sta a:$E104,x
    sta a:$E108,x
    lda #$00FF
    sta a:$E030,x
    rtl

sub_C2A360:
    clc
    bit z:$ED
    bpl @loc_C2A39C
    .i16
    ldy #$0A00
@loc_C2A368:
    lda a:$E000,y
    beq @loc_C2A39D
    rep #$20
    .a16
    stx z:$00
    cpy z:$00
    beq @loc_C2A38F
    lda a:$E020,y
    cmp #$0120
    bcc @loc_C2A382
    cmp #$FFE0
    bcc @loc_C2A39D
@loc_C2A382:
    lda a:$E022,y
    cmp #$0100
    bcc @loc_C2A38F
    cmp #$FFE0
    bcc @loc_C2A39D
@loc_C2A38F:
    tya
    sec
    sbc #$0200
    tay
    sep #$20
    .a8
    cpy #$0600
    bcs @loc_C2A368
@loc_C2A39C:
    rtl
@loc_C2A39D:
    sec
    rtl

sub_C2A39F:
    rep #$20
    .a16
    phx
    phy
    txa
    ora #$E000
    tax
    tya
    ora #$E000
    tay
    lda #$006B
    mvn $7E0000,$7E0000
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    lda #$0015
    mvn $7E0000,$7E0000
    tya
    clc
    adc #$0006
    tay
    txa
    clc
    adc #$0006
    tax
    lda #$0173
    mvn $7E0000,$7E0000
    ply
    plx
    sep #$20
    .a8
    lda a:$E08B,x
    and #$F0
    sta z:$00
    lda a:$E08B,y
    and #$0F
    ora z:$00
    sta a:$E08B,y
    lda #$FF
    sta a:$E030,y
    tyx
    stz a:$E104,x
    stz a:$E100,x
    stz a:$E083,x
    stz a:$E084,x
    stz a:$E01C,x
    stz a:$E00A,x
    stz a:$E064,x
    stz a:$E062,x
    rtl

sub_C2A407:
    rep #$20
    .a16
    phx
    txa
    lsr a
    tay
    lda a:$C060,y
    sta z:$08
    sep #$20
    .a8
    lda z:$08
    bne @loc_C2A41A
    plx
    rtl
@loc_C2A41A:
    lda a:$C000,y
    clc
    adc a:$E0D0,x
    sta a:$E0D0,x
    lda a:$C001,y
    clc
    adc a:$E0D1,x
    sta a:$E0D1,x
    lda a:$C002,y
    clc
    adc a:$C032,y
    cmp z:$09
    bcc @loc_C2A44D
    sbc z:$09
    sta a:$C002,y
    lda a:$C030,y
    bmi @loc_C2A448
    inc a:$E0D0,x
    bra @loc_C2A450
@loc_C2A448:
    dec a:$E0D0,x
    bra @loc_C2A450
@loc_C2A44D:
    sta a:$C002,y
@loc_C2A450:
    lda a:$C003,y
    clc
    adc a:$C033,y
    cmp z:$09
    bcc @loc_C2A46F
    sbc z:$09
    sta a:$C003,y
    lda a:$C031,y
    bmi @loc_C2A46A
    inc a:$E0D1,x
    bra @loc_C2A472
@loc_C2A46A:
    dec a:$E0D1,x
    bra @loc_C2A472
@loc_C2A46F:
    sta a:$C003,y
@loc_C2A472:
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    dec z:$08
    bne @loc_C2A41A
    plx
    rtl

sub_C2A480:
    ldx z:$14
    lda a:$E110,x
    .a8
    cmp #$05
    bcs @loc_C2A48F
    jsr sub_C2A4A5
    ldx z:$14
    rtl
@loc_C2A48F:
    stz a:$E012,x
    lda #$40
    sta a:$E114,x
    lda a:$E084,x
    sec
    sbc #$04
    bpl @loc_C2A4A1
    lda #$00
@loc_C2A4A1:
    sta a:$E116,x
    rtl

sub_C2A4A5:
    rep #$20
    .a16
    lda #$00D1
    sta z:$02
    lda a:$E0FC,x
    sta z:$00
@loc_C2A4B1:
    sep #$20
    .a8
    lda [$00]
    bpl @loc_C2A4BC
    jsr sub_C2A69C
    bra @loc_C2A4B1
@loc_C2A4BC:
    rep #$20
    .a16
    lda [$00]
    sep #$20
    .a8
    asl a
    sta z:$08
    xba
    rep #$20
    .a16
    and #$00FF
    asl a
    adc a:$E06A,x
    sta z:$10
    lda [$10]
    sta z:$10
    sep #$20
    .a8
    stz z:$01
    lda [$10]
    sta z:$04
    asl a
    asl a
    sta z:$05
    lda z:$04
    and #$0F
    sta z:$0A
    bne @loc_C2A4EA
    rts
@loc_C2A4EA:
    asl a
    asl a
    rep #$20
    .a16
    and #$00FF
    tax
    inc z:$10
@loc_C2A4F4:
    lda [$10]
    bit #$0080
    bne @loc_C2A502
    inc z:$10
    dex
    bne @loc_C2A4F4
    beq @loc_C2A523
@loc_C2A502:
    inc z:$10
    inc z:$10
    bit #$0040
    beq @loc_C2A517
    and #$003F
    tay
@loc_C2A50F:
    dex
    beq @loc_C2A523
    dey
    bmi @loc_C2A4F4
    bra @loc_C2A50F
@loc_C2A517:
    and #$003F
    tay
@loc_C2A51B:
    dex
    beq @loc_C2A523
    dey
    bpl @loc_C2A51B
    bmi @loc_C2A4F4
@loc_C2A523:
    rep #$30
    .i16
    ldx z:$14
    lda a:$E084,x
    and #$000F
    pha
    lda z:$0A
    and #$000F
    tay
    sta z:$06
    lda z:$08
    and #$00C0
    sta z:$02
    txa
    lsr a
    tax
    pla
    sep #$20
    .a8
    cmp z:$0A
    beq @loc_C2A552
    bcc @loc_C2A552
    sbc z:$0A
@loc_C2A54B:
    inx
    inx
    inx
    inx
    dec a
    bne @loc_C2A54B
@loc_C2A552:
    rep #$20
    .a16
    lda [$10]
    inc z:$10
    inc z:$10
    sep #$20
    .a8
    xba
    asl a
    ror z:$01
    xba
    asl a
    ror z:$01
    cmp #$80
    bcc @loc_C2A574
    bit z:$05
    bvs @loc_C2A56D
    ror a
@loc_C2A56D:
    clc
    bit z:$02
    bmi @loc_C2A57E
    bpl @loc_C2A583
@loc_C2A574:
    bit z:$05
    bvs @loc_C2A579
    lsr a
@loc_C2A579:
    clc
    bit z:$02
    bpl @loc_C2A583
@loc_C2A57E:
    clc
    adc #$0F
    eor #$FF
@loc_C2A583:
    xba
    bpl @loc_C2A593
    bit z:$05
    bvs @loc_C2A58C
    sec
    ror a
@loc_C2A58C:
    clc
    bit z:$02
    bvs @loc_C2A59D
    bvc @loc_C2A5A2
@loc_C2A593:
    bit z:$05
    bvs @loc_C2A598
    lsr a
@loc_C2A598:
    clc
    bit z:$02
    bvc @loc_C2A5A2
@loc_C2A59D:
    clc
    adc #$0F
    eor #$FF
@loc_C2A5A2:
    rep #$20
    .a16
    sta a:$C000,x
    inx
    inx
    inx
    inx
    dey
    bne @loc_C2A552
    ldx z:$14
    txa
    lsr a
    tay
    sep #$20
    .a8
    lda a:$E084,x
    and #$0F
    cmp z:$0A
    beq @loc_C2A5C2
    bcs @loc_C2A5C2
    sta z:$0A
@loc_C2A5C2:
    sta a:$C060,y
    lda a:$E012,x
    sta z:$00
    asl a
    asl a
    adc z:$00
    adc #$05
    sta z:$08
    sta a:$C061,y
    lda #$80
    sta a:$E114,x
    lda a:$C060,y
    cmp z:$0A
    beq @loc_C2A603
    bcc @loc_C2A603
    sbc z:$0A
    sta z:$00
    phx
    phy
@loc_C2A5E9:
    lda a:$E0D0,x
    sta a:$C000,y
    lda a:$E0D1,x
    sta a:$C001,y
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    dec z:$00
    bne @loc_C2A5E9
    ply
    plx
@loc_C2A603:
    rep #$20
    .a16
    lda a:$E0D0,x
    sta z:$00
    lda a:$C000,y
    jsr sub_C2A631
    rep #$20
    sta a:$C000,y
    lda z:$02
    sta a:$C002,y
    sta a:$C032,y
    lda z:$00
    sta a:$C030,y
    sep #$20
    .a8
    iny
    iny
    iny
    iny
    inx
    inx
    inx
    inx
    dec z:$0A
    bne @loc_C2A603
    rts

sub_C2A631:
    sep #$20
    .a8
    sec
    sbc z:$00
    sta z:$00
    bpl @loc_C2A63D
    eor #$FF
    inc a
@loc_C2A63D:
    sta f:WRDIVL
    lda #$00
    sta f:WRDIVH
    lda z:$08
    sta f:WRDIVB
    xba
    sec
    sbc z:$01
    sta z:$01
    bpl @loc_C2A658
    eor #$FF
    inc a
@loc_C2A658:
    pha
    nop
    nop
    lda f:RDDIVL
    sta z:$04
    lda f:RDMPYL
    sta z:$02
    pla
    sta f:WRDIVL
    lda #$00
    sta f:WRDIVH
    lda z:$08
    sta f:WRDIVB
    lda z:$04
    bit z:$00
    bpl @loc_C2A681
    eor #$FF
    inc a
@loc_C2A681:
    xba
    nop
    nop
    nop
    nop
    lda f:RDMPYL
    sta z:$03
    lda f:RDDIVL
    bit z:$01
    bpl @loc_C2A697
    eor #$FF
    inc a
@loc_C2A697:
    xba
    rts

loc_C2A699:
    ply
    sec
    rts

sub_C2A69C:
    .a8
    cmp #$FF
    beq loc_C2A699
    cmp #$B0
    bcs @loc_C2A6A8
    lda #$01
    bra @loc_C2A6BA
@loc_C2A6A8:
    cmp #$F0
    bcs @loc_C2A6B0
    lda #$02
    bra @loc_C2A6BA
@loc_C2A6B0:
    cmp #$F8
    bcs @loc_C2A6B8
    lda #$03
    bra @loc_C2A6BA
@loc_C2A6B8:
    lda #$04
@loc_C2A6BA:
    rep #$20
    .a16
    and #$0007
    clc
    adc z:$00
    sta z:$00
    rts

sub_C2A6C5:
    jsr sub_C2A6C9
    rtl

sub_C2A6C9:
    sep #$30
    .a8
    .i8
    lda #$00
    tax
@loc_C2A6CE:
    sta a:$0A80,x
    inx
    cpx #$40
    bcc @loc_C2A6CE
    lda z:$80
    asl a
    asl a
    tax
    lda f:Map_ScrollPresets,x
    ldy z:$9C
    bne @loc_C2A6E5
    and #$F0
@loc_C2A6E5:
    ldy z:$A0
    bne @loc_C2A6EB
    and #$0F
@loc_C2A6EB:
    sta z:$80
    and #$03
    sta a:$0A80
    lda z:$80
    lsr a
    lsr a
    and #$03
    sta a:$0A90
    lda z:$80
    lsr a
    lsr a
    lsr a
    lsr a
    and #$03
    sta a:$0AA0
    lda z:$80
    asl a
    rol a
    rol a
    and #$03
    sta a:$0AB0
    ldy #$00
    lda z:$9C
    beq @loc_C2A739
    lda f:data_C80003,x
    and #$0F
    beq @loc_C2A723
    jsr sub_C2A7AD
    bra @loc_C2A739
@loc_C2A723:
    lda f:data_C80001,x
    and #$0F
    jsr sub_C2A765
    ldy #$10
    lda f:data_C80001,x
    lsr a
    lsr a
    lsr a
    lsr a
    jsr sub_C2A765
@loc_C2A739:
    ldy #$20
    lda z:$A0
    beq @loc_C2A764
    lda f:data_C80003,x
    lsr a
    lsr a
    lsr a
    lsr a
    beq @loc_C2A74E
    jsr sub_C2A7AD
    bra @loc_C2A764
@loc_C2A74E:
    lda f:data_C80002,x
    and #$0F
    jsr sub_C2A765
    ldy #$30
    lda f:data_C80002,x
    lsr a
    lsr a
    lsr a
    lsr a
    jsr sub_C2A765
@loc_C2A764:
    rts

sub_C2A765:
    .a8
    and #$0F
    beq @loc_C2A799
    cmp #$08
    beq @loc_C2A79A
    bcc @loc_C2A776
    pha
    lda #$80
    sta a:$0A85,y
    pla
@loc_C2A776:
    pha
    lda #$02
    sta a:$0A82,y
    pla
    and #$07
    dec a
    bne @loc_C2A788
    lda #$55
    sta a:$0A86,y
    rts
@loc_C2A788:
    dec a
    bne @loc_C2A790
    lda #$80
    sta a:$0A86,y
@loc_C2A790:
    cmp #$05
    bne @loc_C2A796
    lda #$08
@loc_C2A796:
    sta a:$0A87,y
@loc_C2A799:
    rts
@loc_C2A79A:
    lda #$01
    sta a:$0A82,y
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:$F4
    inc z:$F4
    and #$13FF
    jmp sub_C2A7D5

sub_C2A7AD:
    .a8
    and #$0F
    asl a
    phx
    rep #$20
    .a16
    lda f:$480000,x
    jsr sub_C2A7D5
    rep #$20
    tya
    clc
    adc #$0010
    tay
    lda f:$480002,x
    jsr sub_C2A7D5
    sep #$20
    .a8
    lda #$03
    sta a:$0A82,y
    sta a:$0A92,y
    plx
    rts

sub_C2A7D5:
    rep #$20
    .a16
    pha
    and #$001F
    xba
    lsr a
    lsr a
    lsr a
    sta a:$0A8A,y
    pla
    sep #$20
    .a8
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    inc a
    sta a:$0A8C,y
    xba
    rep #$20
    .a16
    and #$00FF
    inc a
    sta a:$0A8E,y
    lda #$0000
    sta a:$0A86,y
    sep #$20
    .a8
    rts

sub_C2A801:
    .a16
    bit #$0010
    beq @loc_C2A817
    lda #$E0FF
    sta a:oamBuffer
    sta a:oamBuffer+4
    sta a:oamBuffer+8
    sta a:oamBuffer+16
    bra @loc_C2A82C
@loc_C2A817:
    lda #$6070
    sta a:oamBuffer
    lda #$6080
    sta a:oamBuffer+4
    lda #$7070
    sta a:oamBuffer+8
    lda #$7080
@loc_C2A82C:
    sta a:oamBuffer+12
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #$0400
    sta a:DMAP7
    .i8
    ldx #$00
    stx a:A1B7
    lda #$0010
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    rtl

sub_C2A852:
    rep #$20
    .a16
    sep #$10
    .i8
    lda z:$F4
    bit #$0008
    bne @loc_C2A862
    lda #$3FE1
    bra @loc_C2A865
@loc_C2A862:
    lda #$3FE2
@loc_C2A865:
    sta a:oamBuffer+18
    lda z:$F4
    bit #$0010
    beq @loc_C2A87D
    lda #$E0FF
    sta a:oamBuffer
    sta a:oamBuffer+4
    sta a:oamBuffer+8
    bra @loc_C2A8A2
@loc_C2A87D:
    jsr sub_C2A8C8
    sta a:oamBuffer
    sep #$20
    .a8
    pha
    clc
    adc #$10
    rep #$20
    .a16
    sta a:oamBuffer+4
    sep #$20
    .a8
    pla
    xba
    clc
    adc #$10
    xba
    rep #$20
    .a16
    sta a:oamBuffer+8
    sep #$20
    .a8
    clc
    adc #$10
    rep #$20
    .a16
@loc_C2A8A2:
    sta a:oamBuffer+12
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #$0400
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #$0014
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    rtl

sub_C2A8C8:
    sep #$20
    .a8
    lda z:$15
    beq @loc_C2A8D0
    lda #$20
@loc_C2A8D0:
    sta z:$02
    bit z:$E3
    bvc @loc_C2A8F7
    rep #$20
    .a16
    lda a:$0128
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$00
    lda a:$012A
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    sec
    sbc z:$02
    sbc #$08
    sta a:oamBuffer+17
    lda z:$00
    sta a:oamBuffer+16
@loc_C2A8F7:
    lda z:$09
    lsr a
    lda z:$08
    ror a
    sec
    sbc #$10
    sta z:$00
    lda z:$0B
    lsr a
    lda z:$0A
    ror a
    sec
    sbc #$10
    sbc z:$02
    sta z:$01
    rep #$20
    .a16
    lda z:$00
    rts

sub_C2A914:
    sep #$20
    .a8
    lda z:$8C
    bne @loc_C2A942
    rep #$10
    .i16
    bit z:$E3
    bmi @loc_C2A932
    bvs @loc_C2A92A
    ldx #$0101
    ldy #$FF09
    bra @loc_C2A938
@loc_C2A92A:
    ldx #$0301
    ldy #$FF0B
    bra @loc_C2A938
@loc_C2A932:
    ldx #$0201
    ldy #$FF0D
@loc_C2A938:
    stx a:soundCommand
    sty a:soundOperands+1
    jsl Sound_Command
@loc_C2A942:
    rtl

sub_C2A943:
    lda z:$D9,x
    .a8
    and #$06
    xba
    lda #$00
    rep #$10
    .i16
    tay
    cpy #$0000
    beq @loc_C2A9B7
    cpy #$0200
    beq @loc_C2A986
    stz z:$00
    ldx #$0000
    jsr sub_C2A9F4
    bcs @loc_C2A963
    inc z:$00
@loc_C2A963:
    ldx #$0200
    jsr sub_C2A9F4
    bcs @loc_C2A96F
    inc z:$00
    inc z:$00
@loc_C2A96F:
    lda z:$00
    beq @loc_C2A9B5
    cmp #$01
    beq @loc_C2A9EC
    cmp #$02
    beq @loc_C2A9E8
    lda z:$BE
    eor #$01
    sta z:$BE
    lsr a
    bcs @loc_C2A9EC
    bcc @loc_C2A9E8
@loc_C2A986:
    stz z:$00
    ldx #$0000
    jsr sub_C2A9F4
    bcs @loc_C2A992
    inc z:$00
@loc_C2A992:
    ldx #$0400
    jsr sub_C2A9F4
    bcs @loc_C2A99E
    inc z:$00
    inc z:$00
@loc_C2A99E:
    lda z:$00
    beq @loc_C2A9B5
    cmp #$01
    beq @loc_C2A9EC
    cmp #$02
    beq @loc_C2A9E4
    lda z:$BE
    eor #$01
    sta z:$BE
    lsr a
    bcs @loc_C2A9EC
    bcc @loc_C2A9E4
@loc_C2A9B5:
    sec
    rtl
@loc_C2A9B7:
    stz z:$00
    ldx #$0200
    jsr sub_C2A9F4
    bcs @loc_C2A9C3
    inc z:$00
@loc_C2A9C3:
    ldx #$0400
    jsr sub_C2A9F4
    bcs @loc_C2A9CF
    inc z:$00
    inc z:$00
@loc_C2A9CF:
    lda z:$00
    beq @loc_C2A9B5
    cmp #$01
    beq @loc_C2A9E8
    cmp #$02
    beq @loc_C2A9E4
    lda z:$BE
    eor #$01
    sta z:$BE
    lsr a
    bcs @loc_C2A9E8
@loc_C2A9E4:
    lda #$04
    bra @loc_C2A9EE
@loc_C2A9E8:
    lda #$02
    bra @loc_C2A9EE
@loc_C2A9EC:
    lda #$00
@loc_C2A9EE:
    xba
    lda #$00
    tax
    clc
    rtl

sub_C2A9F4:
    lda f:actors,x
    beq @loc_C2AA15
    bmi @loc_C2AA15
    lda f:actors+44,x
    ora f:actors+140,x
    bne @loc_C2AA15
    rep #$20
    .a16
    lda f:actors+400,x
    bit #$C160
    sep #$20
    .a8
    bne @loc_C2AA15
    clc
    rts
@loc_C2AA15:
    sec
    rts

sub_C2AA17:
    sep #$10
    .i8
    rep #$20
    .a16
    stz z:$D0
    stz z:$D2
    stz z:$D4
    stz z:$D6
    stz z:$D7
    stz z:$E0
    stz z:$E2
    stz z:$E4
    stz z:$E6
    stz z:$E8
    stz z:$EA
    stz z:$F1
    stz z:$FE
    lda #$0000
    sta z:$F6
    lda #$0044
    sta z:$F8
    lda #$0080
    sta z:$F2
    lda #$0200
    sta z:$FA
    lda #$0208
    sta z:$FC
    sep #$20
    .a8
    lda f:eventFlags+2
    lsr a
    ror a
    ror a
    and #$C0
    sta z:$E3
    rtl

sub_C2AA5C:
    jsr sub_C2AA60
    rtl

sub_C2AA60:
    rep #$30
    .a16
    .i16
    lda z:$30
    and #$003F
    sta z:$00
    asl a
    asl a
    asl a
    clc
    adc z:$00
    tax
    lda f:Map_DisplaySettings,x
    sta z:$20
    lda f:data_C80102,x
    sta z:$22
    lda f:data_C80104,x
    sta z:$24
    lda f:data_C80105,x
    sta z:$25
    lda f:data_C80107,x
    sta z:$27
    sta a:bgPaletteShadow
    sta f:bgPaletteCopy
    stz z:$2C
    stz z:$2E
    stz a:DASH0
    stz a:DASH1
    stz a:DASH2
    stz a:DASH3
    stz a:DASH4
    stz a:DASH5
    stz a:DASH6
    stz a:DASH7
    sep #$30
    .a8
    .i8
    lda z:$20
    sta a:MOSAIC
    stz a:W12SEL
    stz a:W34SEL
    stz a:WOBJSEL
    stz a:WBGLOG
    stz a:WOBJLOG
    lda z:$21
    sta a:TM
    lda z:$22
    sta a:TS
    stz a:TMW
    stz a:TSW
    lda #$02
    sta a:CGWSEL
    lda z:$23
    sta a:CGADSUB
    stz a:COLDATA
    lda #$00
    sta a:WH0
    sta a:WH2
    lda #$FF
    sta a:WH1
    sta a:WH3
    lda #$60
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora #$60
    sta z:$91
    sta a:OBSEL
    rts

sub_C2AB03:
    pha
    .a8
    and #$1F
    sta z:$80
    pla
    xba
    lda z:$E8
    cmp #$83
    beq @loc_C2AB2D
    lda a:$011F
    rep #$20
    .a16
    sta a:$011E
    and #$2020
    beq @loc_C2AB2D
    cmp #$2020
    beq @loc_C2AB2D
    eor #$0020
    beq @loc_C2AB2A
    lda a:lastDoor
@loc_C2AB2A:
    sta a:returnDoor
@loc_C2AB2D:
    sep #$20
    .a8
    rtl

sub_C2AB30:
    rep #$30
    .a16
    .i16
    phy
    ldy #$00FE
@loc_C2AB36:
    lda a:$C600,y
    sta a:spritePaletteShadow,y
    dey
    dey
    bpl @loc_C2AB36
    ply
    rtl

sub_C2AB42:
    rep #$30
    .a16
    .i16
    phy
    ldy #$00FE
@loc_C2AB48:
    lda a:spritePaletteShadow,y
    sta a:$C600,y
    dey
    dey
    bpl @loc_C2AB48
    ply
    rtl

sub_C2AB54:
    rep #$20
    .a16
    txa
    lsr a
    tax
    phx
    phy
    jsr sub_C2ABA9
    ply
    jsr sub_C2ABA9
    plx
    phx
    sep #$20
    .a8
    lda z:$02
    asl z:$02
@loc_C2AB6A:
    pha
    lda a:$C000,x
    bmi @loc_C2AB76
    cmp #$71
    bcc @loc_C2AB76
    lda #$70
@loc_C2AB76:
    clc
    adc #$0F
    eor #$FF
    sta a:$C000,x
    lda a:$C001,x
    bmi @loc_C2AB89
    cmp #$71
    bcc @loc_C2AB89
    lda #$70
@loc_C2AB89:
    clc
    adc #$0F
    eor #$FF
    sta a:$C001,x
    lda a:$C003,x
    eor #$C0
    sta a:$C003,x
    inx
    inx
    inx
    inx
    pla
    dec a
    bne @loc_C2AB6A
    rep #$20
    .a16
    pla
    ora #$C000
    tax
    rtl

sub_C2ABA9:
    rep #$20
    .a16
    lda z:$02
    and #$00FF
@loc_C2ABB0:
    pha
    lda a:$0000,y
    sta a:$C000,x
    lda a:$0002,y
    sta a:$C002,x
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    pla
    dec a
    bne @loc_C2ABB0
    rts

sub_C2ABCA:
    sep #$20
    .a8
    lda #$0A
    sta z:$04
    rep #$20
    .a16
    lda [$10]
    inc z:$10
    and #$003F
    sta a:$E114,x
    tay
    txa
    lsr a
    tax
@loc_C2ABE0:
    rep #$20
    lda [$10]
    inc z:$10
    inc z:$10
    sep #$20
    .a8
    xba
    asl a
    ror z:$01
    xba
    asl a
    ror z:$01
    cmp #$80
    bcc @loc_C2AC04
    bit z:$05
    bvs @loc_C2ABFB
    ror a
@loc_C2ABFB:
    clc
    adc z:$0B
    bit z:$02
    bmi @loc_C2AC10
    bpl @loc_C2AC15
@loc_C2AC04:
    bit z:$05
    bvs @loc_C2AC09
    lsr a
@loc_C2AC09:
    clc
    adc z:$0B
    bit z:$02
    bpl @loc_C2AC15
@loc_C2AC10:
    clc
    adc #$0F
    eor #$FF
@loc_C2AC15:
    xba
    bpl @loc_C2AC27
    bit z:$05
    bvs @loc_C2AC1E
    sec
    ror a
@loc_C2AC1E:
    clc
    adc z:$0A
    bit z:$02
    bvs @loc_C2AC33
    bvc @loc_C2AC38
@loc_C2AC27:
    bit z:$05
    bvs @loc_C2AC2C
    lsr a
@loc_C2AC2C:
    clc
    adc z:$0A
    bit z:$02
    bvc @loc_C2AC38
@loc_C2AC33:
    clc
    adc #$0F
    eor #$FF
@loc_C2AC38:
    rep #$20
    .a16
    sta a:$C000,x
    sep #$20
    .a8
    lda z:$01
    eor z:$02
    and #$C0
    ora z:$0D
    sta a:$C003,x
    lda z:$0C
    sta a:$C002,x
    clc
    adc #$02
    bit #$10
    beq @loc_C2AC5C
    adc #$10
    bcc @loc_C2AC5C
    inc z:$0D
@loc_C2AC5C:
    sta z:$0C
    dec z:$04
    bne @loc_C2AC7A
    lda #$0A
    sta z:$04
    rep #$20
    .a16
    lda z:$0C
    sec
    sbc #$0024
    bit #$0010
    beq @loc_C2AC76
    sbc #$0010
@loc_C2AC76:
    sta z:$0C
    sep #$20
    .a8
@loc_C2AC7A:
    inx
    inx
    inx
    inx
    dey
    beq @loc_C2AC84
    brl @loc_C2ABE0
@loc_C2AC84:
    ldx z:$14
    rep #$20
    .a16
    sep #$20
    .a8
    stz a:$E0C2,x
    stz a:$E0C3,x
    lda a:$E114,x
    sta a:$E117,x
    stz a:$E115,x
    stz a:$E116,x
    stz a:$E126,x
    lda #$40
    sta a:$E114,x
    jsr sub_C2ACAC
    rtl

sub_C2ACA8:
    jsr sub_C2ACAC
    rtl

sub_C2ACAC:
    sep #$20
    .a8
    lda a:$E117,x
    bne @loc_C2ACB6
    brl @loc_C2AD0D
@loc_C2ACB6:
    rep #$20
    .a16
    txa
    lsr a
    sta z:$00
    lda a:$E115,x
    and #$00FF
    ora z:$00
    tay
    phx
    stx z:$00
    lda a:$E126,x
    and #$00FF
    asl a
    asl a
    clc
    adc #$00D0
    ora z:$00
    tax
    lda a:$C000,y
    sta a:$E000,x
    lda a:$C002,y
    sta a:$E002,x
    plx
    sep #$20
    .a8
    lda a:$E115,x
    clc
    adc #$04
    sta a:$E115,x
    lda a:$E126,x
    inc a
    cmp #$0A
    bcc @loc_C2ACF9
    lda #$00
@loc_C2ACF9:
    sta a:$E126,x
    lda a:$E116,x
    inc a
    cmp #$0B
    bcc @loc_C2AD06
    lda #$0A
@loc_C2AD06:
    sta a:$E116,x
    dec a:$E117,x
    rts
@loc_C2AD0D:
    lda a:$E116,x
    dec a
    sta a:$E116,x
    bne @loc_C2AD1D
    stz a:$E114,x
    stz a:$E084,x
    rts
@loc_C2AD1D:
    pha
    stx z:$00
    asl a
    asl a
    sta z:$00
    lda a:$E115,x
    sec
    sbc z:$00
    sta z:$00
    lsr z:$01
    ldy z:$00
    pla
    rep #$20
    .a16
    and #$00FF
    phx
@loc_C2AD37:
    pha
    lda a:$C000,y
    sta a:$E0D0,x
    lda a:$C002,y
    sta a:$E0D2,x
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    pla
    dec a
    bne @loc_C2AD37
    plx
    rts

sub_C2AD52:
    rts
    .incbin "rom/C2AD53.bin", $0, $27

data_C2AD7A:
    .incbin "rom/C2AD53.bin", $27, $8

data_C2AD82:
    .incbin "rom/C2AD53.bin", $2F, $8

data_C2AD8A:
    .incbin "rom/C2AD53.bin", $37, $8

data_C2AD92:
    .incbin "rom/C2AD53.bin", $3F, $8

data_C2AD9A:
    .incbin "rom/C2AD53.bin", $47, $8

data_C2ADA2:
    .incbin "rom/C2AD53.bin", $4F, $8

sub_C2ADAA:
    phb
    .i8
    ldx #$02
    phx
    plb
    ldx #$26
@loc_C2ADB1:
    lda f:sub_C2AD52,x
    sta a:$0FD8,x
    dex
    dex
    bpl @loc_C2ADB1
    ldx #$06
@loc_C2ADBE:
    lda f:data_C2AD7A,x
    sta a:DMAP0,x
    lda f:data_C2AD82,x
    sta a:DMAP1,x
    lda f:data_C2AD8A,x
    sta a:DMAP2,x
    lda f:data_C2AD92,x
    sta a:DMAP3,x
    lda f:data_C2AD9A,x
    sta a:DMAP4,x
    lda f:data_C2ADA2,x
    sta a:DMAP5,x
    dex
    dex
    bpl @loc_C2ADBE
    plb
    rtl

sub_C2ADEE:
    sep #$20
    .a8
    lda #$80
    sta a:VMAIN
    stz a:VMADDL
    lda #$7E
    sta a:VMADDH
    .i8
    ldx #$00
    jsr sub_C2AE1D
    jsr sub_C2AE1D
    jsr sub_C2AE39
    stz a:VMADDL
    lda #$7F
    sta a:VMADDH
    jsr sub_C2AE1D
    jsr sub_C2AE1D
    jsr sub_C2AE55
    jsr sub_C2AEA5
    rtl

sub_C2AE1D:
    .i8
    ldy #$00
@loc_C2AE1F:
    lda f:data_C2AECC,x
    sta a:VMDATAL
    stz a:VMDATAH
    inx
    iny
    cpy #$08
    bcc @loc_C2AE1F
@loc_C2AE2F:
    stz a:VMDATAL
    stz a:VMDATAH
    dey
    bne @loc_C2AE2F
    rts

sub_C2AE39:
    .i8
    ldy #$00
@loc_C2AE3B:
    stz a:VMDATAL
    lda f:data_C2AECC,x
    sta a:VMDATAH
    inx
    iny
    cpy #$08
    bcc @loc_C2AE3B
@loc_C2AE4B:
    stz a:VMDATAL
    stz a:VMDATAH
    dey
    bne @loc_C2AE4B
    rts

sub_C2AE55:
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$E0FF
@loc_C2AE5D:
    sta a:oamBuffer,x
    inx
    inx
    inx
    inx
    cpx #$0200
    bcc @loc_C2AE5D
@loc_C2AE69:
    stz a:oamBuffer,x
    inx
    cpx #$0220
    bcc @loc_C2AE69
    lda #$00AA
    sta a:oamHighBuffer
    lda #$3FE0
    sta a:oamBuffer+2
    lda #$7FE0
    sta a:oamBuffer+6
    lda #$BFE0
    sta a:oamBuffer+10
    lda #$FFE0
    sta a:oamBuffer+14
    sep #$30
    .a8
    .i8
    lda #$03
    sta a:OBSEL
    lda #$81
    sta a:CGADD
    lda #$FF
    sta a:CGDATA
    sta a:CGDATA
    rts

sub_C2AEA5:
    rep #$20
    .a16
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #$0400
    sta a:DMAP7
    lda #$0220
    sta a:DASL7
    sep #$20
    .a8
    .i8
    ldx #$00
    stx a:A1B7
    ldx #$80
    stx a:MDMAEN
    rts

data_C2AECC:
    .incbin "rom/C2AECC.bin"

sub_C2AEF4:
    phb
    rep #$30
    .a16
    .i16
    ldx #$AF05
    ldy #$C700
    lda #$006F
    mvn $020000,$7E0000
    plb
    rtl
    .incbin "rom/C2AF05.bin", $0, $70

data_C2AF75:
    .incbin "rom/C2AF05.bin", $70, $8

sub_C2AF7D:
    sep #$30
    .a8
    .i8
    ldx #$07
@loc_C2AF81:
    lda f:data_C2AF75,x
    sta a:tileStreamList+768,x
    dex
    bpl @loc_C2AF81
    ldx #$00
@loc_C2AF8D:
    txa
    eor #$3F
    inc a
    jsr sub_C2AFA9
    ora #$E0
    sta a:tileStreamList+776,x
    inx
    cpx #$40
    bcc @loc_C2AF8D
    lda #$E0
@loc_C2AFA0:
    sta a:tileStreamList+776,x
    inx
    cpx #$98
    bcc @loc_C2AFA0
    rtl

sub_C2AFA9:
    sta a:WRMPYA
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYL
    sta a:WRDIVL
    lda a:RDMPYH
    sta a:WRDIVH
    .a8
    lda #$90
    sta a:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDDIVL
    rts

sub_C2AFD0:
    .i16
    ldx #$0000
    jsr sub_C2AFE3
    ldx #$0200
    jsr sub_C2AFE3
    ldx #$0400
    jsr sub_C2AFE3
    rtl
