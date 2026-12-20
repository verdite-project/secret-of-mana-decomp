; engine/engine_c0f1ae.s
; C0:F1AE-C0:FFB0  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export sub_C0F1AE, sub_C0F4AB, sub_C0F645, sub_C0FB8F, sub_C0FC8C, sub_C0FCB5, sub_C0FCDE
.export data_C0FD22

sub_C0F1AE:
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$7E
    pha
    plb
    ldx #$0200
    jsr sub_C0F1CF
    rep #$10
    ldx #$0400
    jsr sub_C0F1CF
    plb
    rts

sub_C0F1C7:
    rep #$30
    .a16
    .i16
    ldx #$0000
    jmp sub_C0F1CF

sub_C0F1CF:
    sep #$20
    .a8
    rep #$10
    .i16
    stx z:$14
    lda a:$E02F,x
    bne @loc_C0F21B
    lda a:$E060,x
    beq @loc_C0F210
    bit z:$ED
    bmi @loc_C0F1E8
    cpx #$0600
    bcs @loc_C0F20C
@loc_C0F1E8:
    cmp #$20
    beq @loc_C0F21B
    jsl Effect_UpdateAnimation
    sep #$20
    lda #$D4
    sta z:$12
    lda a:$E060,x
    and #$E0
    bpl @loc_C0F207
    dec z:$12
    cmp #$C0
    bcs @loc_C0F207
    lda #$D0
    sta z:$12
@loc_C0F207:
    lda a:$E00C,x
    bne @loc_C0F224
@loc_C0F20C:
    stz a:$E00C,x
    rts
@loc_C0F210:
    lda a:$E191,x
    bit #$C5
    bne @loc_C0F21B
    bit z:$ED
    bpl @loc_C0F20C
@loc_C0F21B:
    lda a:$E00C,x
    beq @loc_C0F20C
    lda #$D4
    sta z:$12
@loc_C0F224:
    stz a:$E00C,x
    rep #$20
    .a16
    clc
    lda a:$E06A,x
    adc a:$E026,x
    sta z:$10
    lda [$10]
    sta z:$10
    txa
    asl a
    asl a
    asl a
    clc
    adc #$2000
    sta z:$0A
    ldy a:$E06C,x
    sep #$20
    .a8
    stz z:$01
    lda [$10]
    inc z:$10
    bne @loc_C0F24F
    inc z:$11
@loc_C0F24F:
    sta a:$E024,x
    sta z:$04
    asl a
    asl a
    sta z:$05
    lda z:$04
    and #$0F
    sta a:$E084,x
    bne @loc_C0F276
    lda a:$E074,x
    and #$7F
    sta z:$03
    lda a:$E028,x
    and #$C0
    sta z:$02
    brl @loc_C0F409
@loc_C0F272:
    stz a:$E084,x
    rts
@loc_C0F276:
    cmp #$0B
    bcs @loc_C0F272
    asl a
    asl a
    sta z:$00
    rep #$20
    .a16
    ldx z:$00
@loc_C0F282:
    lda [$10]
    bit #$0080
    bne @loc_C0F2A8
    inc z:$10
    xba
    and #$7F00
    cmp #$7F00
    bne @loc_C0F299
    lda #$CB00
    bra @loc_C0F29E
@loc_C0F299:
    lsr a
    lsr a
    lsr a
    adc z:$0A
@loc_C0F29E:
    sta a:$0000,y
    iny
    iny
    dex
    bne @loc_C0F282
    beq @loc_C0F2F9
@loc_C0F2A8:
    inc z:$10
    inc z:$10
    bit #$0040
    beq @loc_C0F2D2
    pha
    and #$003F
    sta z:$02
    pla
    and #$7F00
    lsr a
    lsr a
    lsr a
    adc z:$0A
@loc_C0F2C0:
    sta a:$0000,y
    iny
    iny
    dex
    beq @loc_C0F2F9
    dec z:$02
    bmi @loc_C0F282
    clc
    adc #$0020
    bra @loc_C0F2C0
@loc_C0F2D2:
    pha
    and #$003F
    sta z:$02
    pla
    and #$7F00
    cmp #$7F00
    bne @loc_C0F2E6
    lda #$CB00
    bra @loc_C0F2EB
@loc_C0F2E6:
    lsr a
    lsr a
    lsr a
    adc z:$0A
@loc_C0F2EB:
    sta a:$0000,y
    iny
    iny
    dex
    beq @loc_C0F2F9
    dec z:$02
    bpl @loc_C0F2EB
    bmi @loc_C0F282
@loc_C0F2F9:
    rep #$30
    ldx z:$14
    lda a:$E084,x
    and #$000F
    tay
    sta z:$06
    lda a:$E028,x
    and #$00C0
    sta z:$02
    lda a:$E086,x
    sta z:$0C
    sep #$20
    .a8
    lda a:$E093,x
    and #$30
    ora z:$0D
    sta z:$0D
    lda a:$E074,x
    and #$7F
    sta z:$03
    lda a:$E025,x
    bne @loc_C0F32E
    sta z:$0A
    bra @loc_C0F344
@loc_C0F32E:
    pha
    and #$0F
    cmp #$08
    bcc @loc_C0F337
    ora #$F0
@loc_C0F337:
    sta z:$0A
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @loc_C0F344
    ora #$F0
@loc_C0F344:
    sta z:$0B
    lda a:$E060,x
    beq @loc_C0F381
    pha
    lda #$30
    tsb z:$0D
    pla
    cmp #$E0
    bne @loc_C0F36D
    lda a:$E110,x
    cmp #$04
    bne @loc_C0F365
    rep #$20
    .a16
    txa
    lsr a
    ora a:$E11C,x
    bra @loc_C0F369
@loc_C0F365:
    rep #$20
    txa
    lsr a
@loc_C0F369:
    tax
    brl sub_C0F9F1
@loc_C0F36D:
    .a8
    cmp #$C0
    bne @loc_C0F381
    bit z:$05
    bpl @loc_C0F381
    lda a:$E110,x
    cmp #$05
    bne @loc_C0F381
    jsl sub_C2ABCA
    rts
@loc_C0F381:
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
    bcc @loc_C0F3A5
    bit z:$05
    bvs @loc_C0F39C
    ror a
@loc_C0F39C:
    clc
    adc z:$0B
    bit z:$02
    bmi @loc_C0F3B1
    bpl @loc_C0F3B6
@loc_C0F3A5:
    bit z:$05
    bvs @loc_C0F3AA
    lsr a
@loc_C0F3AA:
    clc
    adc z:$0B
    bit z:$02
    bpl @loc_C0F3B6
@loc_C0F3B1:
    clc
    adc #$0F
    eor #$FF
@loc_C0F3B6:
    xba
    bpl @loc_C0F3C8
    bit z:$05
    bvs @loc_C0F3BF
    sec
    ror a
@loc_C0F3BF:
    clc
    adc z:$0A
    bit z:$02
    bvs @loc_C0F3D4
    bvc @loc_C0F3D9
@loc_C0F3C8:
    bit z:$05
    bvs @loc_C0F3CD
    lsr a
@loc_C0F3CD:
    clc
    adc z:$0A
    bit z:$02
    bvc @loc_C0F3D9
@loc_C0F3D4:
    clc
    adc #$0F
    eor #$FF
@loc_C0F3D9:
    rep #$20
    .a16
    sta a:$E0D0,x
    sep #$20
    .a8
    lda z:$01
    eor z:$02
    and #$C0
    ora z:$0D
    sta a:$E0D3,x
    lda z:$0C
    sta a:$E0D2,x
    clc
    adc #$02
    bit #$10
    beq @loc_C0F3FD
    adc #$10
    bcc @loc_C0F3FD
    inc z:$0D
@loc_C0F3FD:
    sta z:$0C
    inx
    inx
    inx
    inx
    dey
    beq @loc_C0F409
    brl @loc_C0F381
@loc_C0F409:
    sep #$20
    ldx z:$14
    lda a:$E060,x
    beq @loc_C0F42C
    cmp #$C0
    bne @loc_C0F423
    stz a:$E114,x
    bit z:$05
    bpl @loc_C0F423
    jsl sub_C2A480
    sep #$20
@loc_C0F423:
    lda #$00
    sta a:$E0C2,x
    sta a:$E0C3,x
    rts
@loc_C0F42C:
    bit z:$04
    bvc @loc_C0F423
    ldy #$0001
    lda #$10
    bit z:$04
    beq @loc_C0F460
    lda [$10]
    bit z:$02
    bpl @loc_C0F442
    eor #$FF
    inc a
@loc_C0F442:
    sec
    sbc z:$03
    sbc a:$E045,x
    bvc @loc_C0F44C
    lda #$80
@loc_C0F44C:
    sta a:$E0C1,x
    lda [$10],y
    bit z:$02
    bvc @loc_C0F458
    eor #$FF
    inc a
@loc_C0F458:
    sta a:$E0C0,x
    iny
    lda [$10],y
    bra @loc_C0F49A
@loc_C0F460:
    lda [$10]
    pha
    and #$0F
    cmp #$08
    bcc @loc_C0F46B
    ora #$F0
@loc_C0F46B:
    asl a
    asl a
    bit z:$02
    bvc @loc_C0F474
    eor #$FF
    inc a
@loc_C0F474:
    sta a:$E0C0,x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @loc_C0F482
    ora #$F0
@loc_C0F482:
    asl a
    asl a
    bit z:$02
    bpl @loc_C0F48B
    eor #$FF
    inc a
@loc_C0F48B:
    sec
    sbc z:$03
    sbc a:$E045,x
    bvc @loc_C0F495
    lda #$80
@loc_C0F495:
    sta a:$E0C1,x
    lda [$10],y
@loc_C0F49A:
    pha
    and #$0F
    asl a
    asl a
    sta a:$E0C2,x
    pla
    lsr a
    lsr a
    and #$3C
    sta a:$E0C3,x
    rts

sub_C0F4AB:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$10
    .i16
    ldx #$0000
    jsr sub_C0F4CB
    ldx #$0200
    jsr sub_C0F4CB
    ldx #$0400
    jsr sub_C0F4CB
    jsr sub_C0F1C7
    plb
    rts

sub_C0F4CB:
    rep #$10
    .i16
    stx z:$14
    sep #$20
    .a8
    bit z:$F1
    bvs @loc_C0F4E2
    lda a:$E000,x
    bne @loc_C0F4E3
    cpx #$0600
    bcc @loc_C0F4E2
    jmp sub_C0DFD4
@loc_C0F4E2:
    rts
@loc_C0F4E3:
    bmi @loc_C0F4FB
    lda a:$E043,x
    beq @loc_C0F4FB
    bmi @loc_C0F4FB
    pha
    phx
    jsr sub_C0DFD4
    plx
    sep #$20
    pla
    cmp a:$E043,x
    beq @loc_C0F4FB
    rts
@loc_C0F4FB:
    lda a:$E041,x
    beq @loc_C0F509
    dec a
    sta a:$E041,x
    lda #$FF
    sta a:$E030,x
@loc_C0F509:
    jsl Actor_UpdateCombatIfActive
    sep #$20
    lda a:$E060,x
    bmi @loc_C0F4E2
    lda a:$E02C,x
    ora a:$E01C,x
    ora a:$E060,x
    bne loc_C0F52D
    lda a:$E00A,x
    ora a:$E064,x
    ora a:$E062,x
    bne loc_C0F52D
    jsr sub_C0F8B3

loc_C0F52D:
    rep #$20
    .a16
    lda #$00D1
    sta z:$02
    lda a:$E010,x
    cmp a:$E030,x
    sta a:$E030,x
    sep #$20
    .a8
    beq @loc_C0F590
    stz a:$E05D,x
    stz a:$E036,x
    stz a:$E05A,x
    and #$0F
    sta z:$03
    stz z:$04
    lda a:$E01C,x
    beq @loc_C0F574
    stz a:$E013,x
    xba
    bpl @loc_C0F562
    rep #$20
    .a16
    and #$007F
    bra @loc_C0F57A
@loc_C0F562:
    rep #$20
    and #$007F
    sta z:$00
    asl a
    adc z:$00
    adc z:$03
    asl a
    adc a:$E065,x
    bra @loc_C0F585
@loc_C0F574:
    rep #$20
    xba
    and #$00FF
@loc_C0F57A:
    sta z:$00
    asl a
    adc z:$00
    adc z:$03
    asl a
    adc a:$E075,x
@loc_C0F585:
    sta z:$00
    lda [$00]
    sta a:$E018,x
    sta z:$00
    bra @loc_C0F5A1
@loc_C0F590:
    lda a:$E012,x
    beq @loc_C0F59A
    dec a
    sta a:$E012,x
    rts
@loc_C0F59A:
    rep #$20
    lda a:$E016,x
    sta z:$00
@loc_C0F5A1:
    sep #$20
    .a8
    lda [$00]
    bpl @loc_C0F5AC
    jsr sub_C0F90B
    bcs @loc_C0F5A1
@loc_C0F5AC:
    rep #$20
    .a16
    lda z:$00
    inc a
    inc a
    sta a:$E016,x
    sep #$20
    .a8
    inc a:$E00C,x
    lda a:$E010,x
    asl a
    rep #$20
    .a16
    lda [$00]
    sep #$20
    .a8
    bcc @loc_C0F5C8
    eor #$20
@loc_C0F5C8:
    pha
    asl a
    sta a:$E028,x
    pla
    and #$07
    cmp #$04
    bcc @loc_C0F5DB
    and #$03
    sta a:$E089,x
    lda #$00
@loc_C0F5DB:
    sta a:$E012,x
    lda #$D1
    sta z:$05
    lda a:$E041,x
    beq @loc_C0F5EB
    lda a:$E040,x
    xba
@loc_C0F5EB:
    xba
    rep #$20
    .a16
    and #$00FF
    pha
    asl a
    sta a:$E026,x
    clc
    adc a:$E02A,x
    sta z:$00
    pla
    clc
    adc a:$E07E,x
    sta z:$03
    lda [$00]
    pha
    xba
    and #$00FF
    asl a
    sta z:$00
    pla
    sep #$20
    .a8
    and #$C0
    xba
    lda a:$E041,x
    cmp #$01
    xba
    bcs @loc_C0F61E
    eor a:$E028,x
@loc_C0F61E:
    sta a:$E088,x
    lda #$00
    .i16
    cpx #$0000
    beq @loc_C0F62F
    cpx #$0600
    bcs @loc_C0F62F
    lda [$03]
@loc_C0F62F:
    sta a:$E025,x
    lda a:$E033,x
    sta z:$02
    sta z:$12
    rep #$20
    .a16
    lda a:$E072,x
    clc
    adc z:$00
    sta z:$00
    lda [$00]

sub_C0F645:
    rep #$20
    .a16
    ldx z:$14
    sta z:$10
    lda a:$E080,x
    sta z:$0A
    ldy a:$E06E,x
    sep #$20
    .a8
    stz z:$01
    lda [$10]
    sta z:$04
    and #$0F
    bne @loc_C0F661
    lda #$01
@loc_C0F661:
    sta a:$E083,x
    asl a
    asl a
    sta z:$00
    rep #$20
    .a16
    inc z:$10
    ldx z:$00
@loc_C0F66E:
    lda [$10]
    bmi @loc_C0F686
    inc z:$10
    inc z:$10
    and #$3FF0
    asl a
    adc z:$0A
    sta a:$0000,y
    iny
    iny
    dex
    bne @loc_C0F66E
    beq @loc_C0F6C0
@loc_C0F686:
    inc z:$10
    inc z:$10
    pha
    and #$000F
    sta z:$02
    pla
    asl a
    bpl @loc_C0F6AC
    and #$7FE0
    clc
    adc z:$0A
@loc_C0F69A:
    sta a:$0000,y
    iny
    iny
    dex
    beq @loc_C0F6C0
    dec z:$02
    bmi @loc_C0F66E
    clc
    adc #$0020
    bra @loc_C0F69A
@loc_C0F6AC:
    and #$7FE0
    clc
    adc z:$0A
@loc_C0F6B2:
    sta a:$0000,y
    iny
    iny
    dex
    beq @loc_C0F6C0
    dec z:$02
    bpl @loc_C0F6B2
    bmi @loc_C0F66E
@loc_C0F6C0:
    rep #$30
    .i16
    ldx z:$14
    lda a:$E083,x
    and #$000F
    tay
    sta z:$06
    lda a:$E08A,x
    sta z:$0C
    sep #$20
    .a8
    stz z:$01
    lda a:$E08E,x
    beq @loc_C0F6F6
    cmp #$04
    bcs @loc_C0F6EA
    sec
    ror z:$01
    cmp #$02
    beq @loc_C0F6F6
    lda #$30
    bra @loc_C0F6F2
@loc_C0F6EA:
    and #$03
    asl a
    asl a
    asl a
    asl a
    eor #$20
@loc_C0F6F2:
    eor z:$0D
    sta z:$0D
@loc_C0F6F6:
    lda a:$E088,x
    and #$C0
    sta z:$02
    lda a:$E074,x
    and #$7F
    sta z:$03
@loc_C0F704:
    rep #$20
    .a16
    lda [$10]
    inc z:$10
    inc z:$10
    sep #$20
    .a8
    xba
    asl a
    ror z:$00
    xba
    asl a
    ror z:$00
    cmp #$80
    bcc @loc_C0F721
    ror a
    bit z:$02
    bmi @loc_C0F726
    bpl @loc_C0F72B
@loc_C0F721:
    lsr a
    bit z:$02
    bpl @loc_C0F72B
@loc_C0F726:
    clc
    adc #$0F
    eor #$FF
@loc_C0F72B:
    xba
    bpl @loc_C0F736
    sec
    ror a
    bit z:$02
    bvs @loc_C0F73B
    bvc @loc_C0F740
@loc_C0F736:
    lsr a
    bit z:$02
    bvc @loc_C0F740
@loc_C0F73B:
    clc
    adc #$0F
    eor #$FF
@loc_C0F740:
    rep #$20
    .a16
    sta a:$E090,x
    sep #$20
    .a8
    lda z:$00
    bpl @loc_C0F75A
    bit z:$01
    bpl @loc_C0F75A
    and #$40
    eor z:$02
    ora z:$0D
    clc
    adc #$10
    bra @loc_C0F760
@loc_C0F75A:
    and #$40
    eor z:$02
    ora z:$0D
@loc_C0F760:
    sta a:$E093,x
    lda z:$0C
    sta a:$E092,x
    clc
    adc #$02
    bit #$10
    beq @loc_C0F775
    adc #$10
    bcc @loc_C0F775
    inc z:$0D
@loc_C0F775:
    sta z:$0C
    inx
    inx
    inx
    inx
    dey
    beq @loc_C0F781
    brl @loc_C0F704
@loc_C0F781:
    sep #$20
    bit z:$ED
    bmi @loc_C0F788
    rts
@loc_C0F788:
    ldx z:$14
    lda #$60
    bit z:$04
    bne @loc_C0F79C
    rep #$20
    .a16
    lda #$0000
    sta a:$E0CA,x
    sta a:$E0CE,x
    rts
@loc_C0F79C:
    ldy #$0000
    .a8
    lda #$40
    bit z:$04
    beq @loc_C0F822
    lda #$10
    bit z:$04
    beq @loc_C0F7D4
    lda [$10],y
    bit z:$02
    bpl @loc_C0F7B4
    eor #$FF
    inc a
@loc_C0F7B4:
    iny
    sec
    sbc z:$03
    sbc a:$E045,x
    bvc @loc_C0F7BF
    lda #$80
@loc_C0F7BF:
    sta a:$E0C9,x
    lda [$10],y
    bit z:$02
    bvc @loc_C0F7CB
    eor #$FF
    inc a
@loc_C0F7CB:
    iny
    sta a:$E0C8,x
    lda [$10],y
    iny
    bra @loc_C0F810
@loc_C0F7D4:
    lda [$10],y
    iny
    pha
    and #$0F
    cmp #$08
    bcc @loc_C0F7E0
    ora #$F0
@loc_C0F7E0:
    asl a
    asl a
    bit z:$02
    bvc @loc_C0F7E9
    eor #$FF
    inc a
@loc_C0F7E9:
    sta a:$E0C8,x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @loc_C0F7F7
    ora #$F0
@loc_C0F7F7:
    asl a
    asl a
    bit z:$02
    bpl @loc_C0F800
    eor #$FF
    inc a
@loc_C0F800:
    sec
    sbc z:$03
    sbc a:$E045,x
    bvc @loc_C0F80A
    lda #$80
@loc_C0F80A:
    sta a:$E0C9,x
    lda [$10],y
    iny
@loc_C0F810:
    pha
    and #$0F
    asl a
    asl a
    sta a:$E0CA,x
    pla
    lsr a
    lsr a
    and #$3C
    sta a:$E0CB,x
    bra @loc_C0F82A
@loc_C0F822:
    lda #$00
    sta a:$E0CA,x
    sta a:$E0CB,x
@loc_C0F82A:
    lda #$20
    bit z:$04
    bne @loc_C0F839
    lda #$00
    sta a:$E0CE,x
    sta a:$E0CF,x
    rts
@loc_C0F839:
    lda #$10
    bit z:$04
    beq @loc_C0F867
    lda [$10],y
    bit z:$02
    bpl @loc_C0F848
    eor #$FF
    inc a
@loc_C0F848:
    iny
    sec
    sbc z:$03
    sbc a:$E045,x
    bvc @loc_C0F853
    lda #$80
@loc_C0F853:
    sta a:$E0CD,x
    lda [$10],y
    bit z:$02
    bvc @loc_C0F85F
    eor #$FF
    inc a
@loc_C0F85F:
    iny
    sta a:$E0CC,x
    lda [$10],y
    bra @loc_C0F8A2
@loc_C0F867:
    lda [$10],y
    iny
    pha
    and #$0F
    cmp #$08
    bcc @loc_C0F873
    ora #$F0
@loc_C0F873:
    asl a
    asl a
    bit z:$02
    bvc @loc_C0F87C
    eor #$FF
    inc a
@loc_C0F87C:
    sta a:$E0CC,x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$08
    bcc @loc_C0F88A
    ora #$F0
@loc_C0F88A:
    asl a
    asl a
    bit z:$02
    bpl @loc_C0F893
    eor #$FF
    inc a
@loc_C0F893:
    sec
    sbc z:$03
    sbc a:$E045,x
    bvc @loc_C0F89D
    lda #$80
@loc_C0F89D:
    sta a:$E0CD,x
    lda [$10],y
@loc_C0F8A2:
    pha
    and #$0F
    asl a
    asl a
    sta a:$E0CE,x
    pla
    lsr a
    lsr a
    and #$3C
    sta a:$E0CF,x
    rts

sub_C0F8B3:
    sep #$20
    .a8
    lda z:$52
    ora z:$FF
    ora z:$F1
    bne @loc_C0F8ED
    lda z:$E8
    and #$04
    bne @loc_C0F8ED
    lda a:$E000,x
    bmi @loc_C0F8ED
    .i16
    cpx #$0600
    bcs @loc_C0F8E0
    lda a:$E00F,x
    bne @loc_C0F8ED
    lda a:$E191,x
    bmi @loc_C0F8ED
    bit z:$4E
    bpl @loc_C0F8E9
    stz a:$E067,x
    bra @loc_C0F8ED
@loc_C0F8E0:
    lda a:$E044,x
    bmi @loc_C0F8ED
    cpx z:$3A
    beq @loc_C0F8ED
@loc_C0F8E9:
    jsl Ai_RunAndApplyAction
@loc_C0F8ED:
    rts

sub_C0F8EE:
    sep #$20
    .a8
    lda #$FF
    sta a:$E030,x
    lda a:$E02C,x
    ora a:$E060,x
    bne @loc_C0F905
    lda a:$E064,x
    bpl @loc_C0F905
    jsr sub_C0F8B3
@loc_C0F905:
    rep #$20
    .a16
    pla
    jmp loc_C0F52D

sub_C0F90B:
    .a8
    cmp #$FF
    bne @loc_C0F976
    lda #$00
    sta a:$E012,x
    lda a:$E05D,x
    beq @loc_C0F925
    stz a:$E05D,x
    rep #$20
    .a16
    lda a:$E05E,x
    sta z:$00
    sec
    rts
@loc_C0F925:
    lda a:$E01C,x
    beq sub_C0F8EE
    bpl @loc_C0F949
    stz a:$E01A,x
    stz a:$E01B,x
@loc_C0F932:
    lda a:$E061,x
    bne @loc_C0F955
    stz a:$E19B,x
    .a8
    lda #$64
    sec
    sbc a:$E189,x
    lsr a
    clc
    adc #$32
    sta a:$E1ED,x
    bra @loc_C0F955
@loc_C0F949:
    cmp #$20
    beq @loc_C0F932
    cmp #$30
    bne @loc_C0F955
    lda z:$D0
    bne @loc_C0F96D
@loc_C0F955:
    stz a:$E01C,x
    stz a:$E011,x
    stz a:$E041,x
    stz a:$E042,x
    stz a:$E006,x
    stz a:$E007,x
    stz a:$E008,x
    brl sub_C0F8EE
@loc_C0F96D:
    rep #$20
    .a16
    lda a:$E018,x
    sta z:$00
    sec
    rts
@loc_C0F976:
    .a8
    cmp #$FE
    bne @loc_C0F987
    lda a:$E190,x
    and #$7B
    bne @loc_C0F9A7
@loc_C0F981:
    rep #$20
    .a16
    inc z:$00
    sec
    rts
@loc_C0F987:
    .a8
    cmp #$FB
    bcc @loc_C0F9C6
    bne @loc_C0F993
    jsl sub_C2BF1D
    bra @loc_C0F981
@loc_C0F993:
    cmp #$FC
    bne @loc_C0F9B0
    lda a:$E060,x
    and #$40
    bne @loc_C0F9A7
    lda a:$E190,x
    and #$03
    bne @loc_C0F9A7
    bra @loc_C0F981
@loc_C0F9A7:
    rep #$20
    .a16
    lda z:$00
    sta a:$E016,x
    pla
    rts
@loc_C0F9B0:
    lda a:$E060,x
    beq @loc_C0F981
    .a8
    cmp #$20
    bne @loc_C0F9A7
    rep #$20
    .a16
    lda z:$00
    sta a:$E016,x
    pla
    jsl Spell_StartEffect
    rts
@loc_C0F9C6:
    .a8
    cmp #$B0
    bcs @loc_C0F9D7
    jsl AnimScript_Cmd1Byte
    sep #$20
    lda a:$E000,x
    beq @loc_C0F9A7
    sec
    rts
@loc_C0F9D7:
    cmp #$F0
    bcs @loc_C0F9E1
    jsl AnimScript_Cmd2Byte
    sec
    rts
@loc_C0F9E1:
    cmp #$F8
    bcs @loc_C0F9EB
    jsl AnimScript_Cmd3Byte
    sec
    rts
@loc_C0F9EB:
    jsl AnimScript_Cmd4Byte
    sec
    rts

sub_C0F9F1:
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
    bcc @loc_C0FA15
    bit z:$05
    bvs @loc_C0FA0C
    ror a
@loc_C0FA0C:
    clc
    adc z:$0B
    bit z:$02
    bmi @loc_C0FA21
    bpl @loc_C0FA26
@loc_C0FA15:
    bit z:$05
    bvs @loc_C0FA1A
    lsr a
@loc_C0FA1A:
    clc
    adc z:$0B
    bit z:$02
    bpl @loc_C0FA26
@loc_C0FA21:
    clc
    adc #$0F
    eor #$FF
@loc_C0FA26:
    xba
    bpl @loc_C0FA38
    bit z:$05
    bvs @loc_C0FA2F
    sec
    ror a
@loc_C0FA2F:
    clc
    adc z:$0A
    bit z:$02
    bvs @loc_C0FA44
    bvc @loc_C0FA49
@loc_C0FA38:
    bit z:$05
    bvs @loc_C0FA3D
    lsr a
@loc_C0FA3D:
    clc
    adc z:$0A
    bit z:$02
    bvc @loc_C0FA49
@loc_C0FA44:
    clc
    adc #$0F
    eor #$FF
@loc_C0FA49:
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
    beq @loc_C0FA6D
    adc #$10
    bcc @loc_C0FA6D
    inc z:$0D
@loc_C0FA6D:
    sta z:$0C
    inx
    inx
    inx
    inx
    dey
    beq @loc_C0FA79
    brl sub_C0F9F1
@loc_C0FA79:
    ldx z:$14
    sep #$20
    lda a:$E110,x
    cmp #$04
    beq @loc_C0FA87
    brl @loc_C0FB83
@loc_C0FA87:
    lda a:$E084,x
    asl a
    asl a
    sta a:$E113,x
    rep #$20
    .a16
    and #$007F
    sta z:$00
    phx
    txa
    lsr a
    sta z:$02
    ldy a:$E06C,x
    lda a:$E11C,x
    asl a
    ora z:$02
    tax
@loc_C0FAA5:
    lda a:$0000,y
    sta a:$C060,x
    inx
    inx
    iny
    iny
    dec z:$00
    bne @loc_C0FAA5
    plx
    phx
    lda a:$E123,x
    and #$007F
    sta z:$00
    lda a:$E12C,x
    asl a
    ora z:$02
    tax
@loc_C0FAC4:
    lda a:$C060,x
    sta a:$0000,y
    iny
    iny
    inx
    inx
    dec z:$00
    bne @loc_C0FAC4
    plx
    phx
    lda a:$E133,x
    and #$007F
    sta z:$00
    lda a:$E13C,x
    asl a
    ora z:$02
    tax
@loc_C0FAE3:
    lda a:$C060,x
    sta a:$0000,y
    iny
    iny
    inx
    inx
    dec z:$00
    bne @loc_C0FAE3
    plx
    sep #$20
    .a8
    lda a:$E113,x
    clc
    adc a:$E123,x
    adc a:$E133,x
    lsr a
    lsr a
    sta a:$E084,x
    rep #$20
    .a16
    lda a:$E113,x
    and #$007F
    dec a
    dec a
    clc
    adc a:$E11C,x
    ora z:$02
    tay
    lda a:$C000,y
    and #$01FF
    sta z:$04
    lda a:$E123,x
    and #$007F
    lsr a
    lsr a
    sta z:$00
    lda a:$E12C,x
    ora z:$02
    tay
@loc_C0FB2C:
    lda z:$04
    clc
    adc #$0002
    bit #$0010
    beq @loc_C0FB3A
    adc #$0010
@loc_C0FB3A:
    sta z:$04
    lda a:$C002,y
    and #$FE00
    ora z:$04
    sta a:$C002,y
    iny
    iny
    iny
    iny
    dec z:$00
    bne @loc_C0FB2C
    lda a:$E133,x
    and #$007F
    lsr a
    lsr a
    sta z:$00
    lda a:$E13C,x
    ora z:$02
    tay
@loc_C0FB5F:
    lda z:$04
    clc
    adc #$0002
    bit #$0010
    beq @loc_C0FB6D
    adc #$0010
@loc_C0FB6D:
    sta z:$04
    lda a:$C002,y
    and #$FE00
    ora z:$04
    sta a:$C002,y
    iny
    iny
    iny
    iny
    dec z:$00
    bne @loc_C0FB5F
@loc_C0FB82:
    rts
@loc_C0FB83:
    bcs @loc_C0FB8E
    .a8
    cmp #$01
    beq @loc_C0FB82
    jsl Sprite_BuildMirroredPieces
    rts
@loc_C0FB8E:
    rts

sub_C0FB8F:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$0A00
    bit z:$ED
    bmi @loc_C0FB9D
    ldx #$1600
@loc_C0FB9D:
    phx
    jsr sub_C0FBB0
    rep #$30
    .a16
    plx
    txa
    sec
    sbc #$0200
    tax
    cpx #$0600
    bcs @loc_C0FB9D

loc_C0FBAF:
    rts

sub_C0FBB0:
    sep #$20
    .a8
    lda a:$E000,x
    bmi loc_C0FBAF
    beq loc_C0FBAF
    bit z:$ED
    bpl @loc_C0FBEF
    bit z:$5C
    bmi @loc_C0FBDD
    lda a:$E061,x
    beq @loc_C0FBCA
    jsl sub_C2C221
@loc_C0FBCA:
    sep #$20
    lda a:$E1ED,x
    beq @loc_C0FBD5
    dec a
    sta a:$E1ED,x
@loc_C0FBD5:
    lda a:$E100,x
    bpl @loc_C0FBDD
    jsr sub_C0ED08
@loc_C0FBDD:
    lda a:$E104,x
    bpl @loc_C0FBE5
    jsr sub_C0EDD7
@loc_C0FBE5:
    lda a:$E060,x
    beq @loc_C0FBEF
    jsl Effect_UpdateMotion
    rts
@loc_C0FBEF:
    sep #$20
    bit z:$F1
    bvs @loc_C0FC1E
    bit z:$5C
    bmi @loc_C0FC1E
    jsr sub_C0FC2E
    sep #$20
    lda a:$E00A,x
    beq @loc_C0FC1F
    dec a
    sta a:$E00A,x
    bne @loc_C0FC1E
    sta a:$E011,x
    sta a:$E042,x
    sta a:$E006,x
    sta a:$E007,x
    sta a:$E008,x
    sta a:$E064,x
    sta a:$E062,x
@loc_C0FC1E:
    rts
@loc_C0FC1F:
    lda a:$E064,x
    bmi @loc_C0FC2D
    lda a:$E062,x
    beq @loc_C0FC2D
    dec a
    sta a:$E062,x
@loc_C0FC2D:
    rts

sub_C0FC2E:
    sep #$20
    .a8
    lda a:$E044,x
    and #$40
    bne @loc_C0FC4E
    lda z:$D0
    bne @loc_C0FC4E
    cpx z:$3A
    beq @loc_C0FC4E
    lda z:$BC
    bit z:$ED
    bpl @loc_C0FC4A
    cmp #$04
    bcs @loc_C0FC4F
    rts
@loc_C0FC4A:
    cmp #$0A
    bcs @loc_C0FC4F
@loc_C0FC4E:
    rts
@loc_C0FC4F:
    stz a:$E043,x
    rep #$20
    .a16
    lda a:$E020,x
    bmi @loc_C0FC61
    cmp #$0140
    bcc @loc_C0FC66
@loc_C0FC5E:
    brl @loc_C0FC78
@loc_C0FC61:
    cmp #$FFC0
    bcc @loc_C0FC5E
@loc_C0FC66:
    lda a:$E022,x
    bmi @loc_C0FC72
    cmp #$0120
    bcc @loc_C0FC77
    bcs @loc_C0FC5E
@loc_C0FC72:
    cmp #$FFC0
    bcc @loc_C0FC5E
@loc_C0FC77:
    rts
@loc_C0FC78:
    sep #$20
    .a8
    lda a:$E032,x
    beq @loc_C0FC86
    stz a:$E000,x
    stz a:$E032,x
    rts
@loc_C0FC86:
    lda #$01
    sta a:$E043,x
    rts

sub_C0FC8C:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    bit z:$ED
    bpl @loc_C0FCA1
    ldx #$0600
    jsr sub_C0FD07
    plb
    rts
@loc_C0FCA1:
    ldx #$0600
    jsr sub_C0FD1F
    ldx #$0800
    jsr sub_C0FD1F
    ldx #$0A00
    jsr sub_C0FD1F
    plb
    rts

sub_C0FCB5:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    bit z:$ED
    bpl @loc_C0FCCA
    ldx #$0800
    jsr sub_C0FD07
    plb
    rts
@loc_C0FCCA:
    ldx #$0C00
    jsr sub_C0FD1F
    ldx #$0E00
    jsr sub_C0FD1F
    ldx #$1000
    jsr sub_C0FD1F
    plb
    rts

sub_C0FCDE:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    bit z:$ED
    bpl @loc_C0FCF3
    ldx #$0A00
    jsr sub_C0FD07
    plb
    rts
@loc_C0FCF3:
    ldx #$1200
    jsr sub_C0FD1F
    ldx #$1400
    jsr sub_C0FD1F
    ldx #$1600
    jsr sub_C0FD1F
    plb
    rts

sub_C0FD07:
    bit z:$5C
    bpl @loc_C0FD17
    lda a:$E060,x
    bmi @loc_C0FD1C
    rep #$20
    .a16
    jsl sub_C20003
    rts
@loc_C0FD17:
    jsr sub_C0F4CB
    ldx z:$14
@loc_C0FD1C:
    jmp sub_C0F1CF

sub_C0FD1F:
    jmp sub_C0F4CB

data_C0FD22:
    .incbin "rom/C0FD22.bin"
