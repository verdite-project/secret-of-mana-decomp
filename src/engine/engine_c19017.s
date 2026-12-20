; engine/engine_c19017.s
; C1:9017-C1:A185  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export sub_C19017, sub_C19106, sub_C191E1, sub_C1924C, sub_C1939C, sub_C1950D

sub_C19017:
    sep #$20
    .a8
    ldx z:$14
    lda a:$E110,x
    ora a:$E120,x
    ora a:$E130,x
    cmp #$03
    beq @loc_C1902A
    clc
    rtl
@loc_C1902A:
    rep #$20
    .a16
    txa
    lsr a
    tay
    lda a:$C06C,y
    sta a:$C060,y
    sta a:$C064,y
    sta a:$C068,y
    lda #$0000
    sep #$20
    .a8
    lda a:$E010,x
    rep #$20
    .a16
    beq @loc_C1905E
    bmi @loc_C19051
    dec a
    beq @loc_C19059
    lda #$0018
    bra @loc_C19054
@loc_C19051:
    lda #$FFE8
@loc_C19054:
    .i16
    ldy #$0000
    bra @loc_C19064
@loc_C19059:
    ldy #$0018
    bra @loc_C19061
@loc_C1905E:
    ldy #$FFE8
@loc_C19061:
    lda #$0000
@loc_C19064:
    clc
    adc a:$E020,x
    sta z:$04
    sty z:$06
    lda a:$E074,x
    and #$007F
    clc
    adc a:$E045,x
    eor #$FFFF
    sec
    adc z:$06
    clc
    adc a:$E022,x
    sta z:$06
    rep #$20
    stz z:$02
    lda z:$14
    lsr a
    ora #$0060
    tax
    ldy z:$14
    jsr sub_C190B7
    rep #$20
    lda z:$14
    ora #$0010
    tay
    jsr sub_C190B7
    rep #$20
    lda z:$14
    ora #$0020
    tay
    jsr sub_C190B7
    rep #$20
    lda z:$14
    lsr a
    ora #$C060
    tax
    lda z:$02
    cmp #$0001
    rtl

sub_C190B7:
    sep #$20
    .a8
    lda a:$E114,y
    bne @loc_C190C5
    lda a:$E110,y
    cmp #$03
    beq @loc_C190C6
@loc_C190C5:
    rts
@loc_C190C6:
    lda a:$E113,y
    cmp #$50
    bcs @loc_C190C5
    tya
    beq @loc_C190F6
    cmp #$10
    beq @loc_C190E5
    lda a:$C000,x
    sec
    sbc #$08
    sta a:$C000,x
    lda a:$C001,x
    clc
    adc #$08
    bra @loc_C190FC
@loc_C190E5:
    lda a:$C000,x
    clc
    adc #$08
    sta a:$C000,x
    lda a:$C001,x
    clc
    adc #$05
    bra @loc_C190FC
@loc_C190F6:
    lda a:$C001,x
    sec
    sbc #$08
@loc_C190FC:
    sta a:$C001,x
    inc z:$02
    inx
    inx
    inx
    inx
    rts

sub_C19106:
    sep #$20
    .a8
    lda a:$E110,y
    beq @loc_C19116
    cmp #$04
    bcs @loc_C19118
    lda a:$E114,y
    beq @loc_C19118
@loc_C19116:
    clc
    rtl
@loc_C19118:
    rep #$20
    .a16
    ldx z:$14
    lda a:$E084,x
    and #$000F
    sta z:$02
    lda a:$E118,y
    clc
    adc a:$E020,x
    sta z:$04
    lda a:$E074,x
    and #$007F
    clc
    adc a:$E045,x
    eor #$FFFF
    sec
    adc a:$E11A,y
    adc a:$E022,x
    sta z:$06
    lda z:$14
    lsr a
    ora #$C000
    tax
    sep #$20
    .a8
    lda a:$E110,y
    cmp #$01
    bne @loc_C1915B
    lda z:$02
    beq @loc_C19159
    sec
    rtl
@loc_C19159:
    clc
    rtl
@loc_C1915B:
    cmp #$04
    bcs @loc_C1916B
    lda #$03
    sta z:$02
    lda a:$E112,y
    jsr sub_C1918A
    sec
    rtl
@loc_C1916B:
    bne @loc_C19188
    rep #$20
    .a16
    lda z:$14
    lsr a
    ora a:$E11C,y
    ora #$C000
    tax
    sep #$20
    .a8
    lda a:$E113,y
    lsr a
    lsr a
    sta z:$02
    beq @loc_C19186
    sec
    rtl
@loc_C19186:
    clc
    rtl
@loc_C19188:
    clc
    rtl

sub_C1918A:
    .a8
    cmp #$10
    bcs @loc_C19190
    bra @loc_C191BA
@loc_C19190:
    cmp #$30
    bcs @loc_C19196
    bra @loc_C191BE
@loc_C19196:
    cmp #$50
    bcs @loc_C1919C
    bra @loc_C191C2
@loc_C1919C:
    cmp #$70
    bcs @loc_C191A2
    bra @loc_C191C6
@loc_C191A2:
    cmp #$90
    bcs @loc_C191A8
    bra @loc_C191CA
@loc_C191A8:
    cmp #$B0
    bcs @loc_C191AE
    bra @loc_C191CE
@loc_C191AE:
    cmp #$D0
    bcs @loc_C191B4
    bra @loc_C191D2
@loc_C191B4:
    cmp #$F0
    bcs @loc_C191BA
    bra @loc_C191D3
@loc_C191BA:
    lda #$18
    bra @loc_C191D5
@loc_C191BE:
    lda #$48
    bra @loc_C191D5
@loc_C191C2:
    lda #$24
    bra @loc_C191D5
@loc_C191C6:
    lda #$54
    bra @loc_C191D5
@loc_C191CA:
    lda #$3C
    bra @loc_C191D5
@loc_C191CE:
    lda #$30
    bra @loc_C191D5
@loc_C191D2:
    rts
@loc_C191D3:
    lda #$0C
@loc_C191D5:
    rep #$20
    .a16
    and #$00FF
    sta z:$00
    txa
    ora z:$00
    tax
    rts

sub_C191E1:
    lda a:$E11E,x
    beq @loc_C191EE
    dec a:$E11F,x
    bpl @loc_C1922C
    sta a:$E11F,x
@loc_C191EE:
    lda a:$E11C,x
    beq @loc_C1920C
    .a8
    cmp #$80
    rep #$20
    .a16
    bcc @loc_C19202
    and #$007F
    eor #$FFFF
    inc a
    bra @loc_C19205
@loc_C19202:
    and #$007F
@loc_C19205:
    clc
    adc a:$E118,x
    sta a:$E118,x
@loc_C1920C:
    sep #$20
    .a8
    lda a:$E11D,x
    beq @loc_C1922C
    cmp #$80
    rep #$20
    .a16
    bcc @loc_C19222
    and #$007F
    eor #$FFFF
    inc a
    bra @loc_C19225
@loc_C19222:
    and #$007F
@loc_C19225:
    clc
    adc a:$E11A,x
    sta a:$E11A,x
@loc_C1922C:
    sep #$20
    .a8
    lda a:$E114,x
    bpl @loc_C19238
    jsl sub_C2A407
    rts
@loc_C19238:
    bit #$40
    beq @loc_C19246
    lda a:$E110,x
    cmp #$05
    beq @loc_C19247
    inc a:$E116,x
@loc_C19246:
    rts
@loc_C19247:
    jsl sub_C2ACA8
    rts

sub_C1924C:
    rep #$20
    .a16
    txa
    lsr a
    tax
    lda a:$C026,x
    sta a:$C062,x
    sta a:$C066,x
    sta a:$C06A,x
    lda a:$C024,x
    sta a:$C06C,x
    lda a:$C000,x
    clc
    adc #$0F00
    eor #$FF00
    sta a:$C024,x
    lda a:$C002,x
    eor #$8000
    sta a:$C026,x
    lda a:$C004,x
    clc
    adc #$0F00
    eor #$FF00
    sta a:$C028,x
    lda a:$C006,x
    eor #$8000
    sta a:$C02A,x
    lda a:$C008,x
    clc
    adc #$0F00
    eor #$FF00
    sta a:$C02C,x
    lda a:$C00A,x
    eor #$8000
    sta a:$C02E,x
    lda a:$C00C,x
    pha
    clc
    adc #$0F00
    eor #$FF00
    sta a:$C048,x
    pla
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:$C030,x
    clc
    adc #$0F00
    eor #$FF00
    sta a:$C054,x
    lda a:$C00E,x
    eor #$4000
    sta a:$C032,x
    eor #$C000
    sta a:$C04A,x
    eor #$4000
    sta a:$C056,x
    lda a:$C010,x
    pha
    clc
    adc #$0F00
    eor #$FF00
    sta a:$C04C,x
    pla
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:$C034,x
    clc
    adc #$0F00
    eor #$FF00
    sta a:$C058,x
    lda a:$C012,x
    eor #$4000
    sta a:$C036,x
    eor #$C000
    sta a:$C04E,x
    eor #$4000
    sta a:$C05A,x
    lda a:$C014,x
    pha
    clc
    adc #$0F00
    eor #$FF00
    sta a:$C050,x
    pla
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:$C038,x
    clc
    adc #$0F00
    eor #$FF00
    sta a:$C05C,x
    lda a:$C016,x
    eor #$4000
    sta a:$C03A,x
    eor #$C000
    sta a:$C052,x
    eor #$4000
    sta a:$C05E,x
    lda a:$C018,x
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:$C03C,x
    lda a:$C01A,x
    eor #$4000
    sta a:$C03E,x
    lda a:$C01C,x
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:$C040,x
    lda a:$C01E,x
    eor #$4000
    sta a:$C042,x
    lda a:$C020,x
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:$C044,x
    lda a:$C022,x
    eor #$4000
    sta a:$C046,x
    rtl

sub_C1939C:
    phy
    .a8
    bit #$01
    beq @loc_C193D0
    pha
    phx
    jsr sub_C194EA
    sep #$20
    lda a:$E180,x
    jsl Ai_StartFar
    plx
    .i16
    cpx #$0600
    bcs @loc_C193C3
    phx
    phb
    lda #$00
    pha
    plb
    jsl Hud_LoadIconTilesSyncedFar
    plb
    rep #$10
    plx
@loc_C193C3:
    jsr Actor_LoadPalette
    jsr Object_LoadTypeRecord
    jsl sub_C0EA3D
    sep #$20
    pla
@loc_C193D0:
    bit #$04
    beq @loc_C193E4
    pha
    phx
    stz a:$E069,x
    jsr sub_C194EA
    jsl sub_C0E9F4
    sep #$20
    plx
    pla
@loc_C193E4:
    ply
    bit #$02
    bne @loc_C193EA
@loc_C193E9:
    rts
@loc_C193EA:
    rep #$20
    .a16
    tya
    sep #$20
    .a8
    xba
    bpl @loc_C19463
    jsr sub_C194EA
    cpx #$0600
    bcs @loc_C193FE
    jsl sub_C2B01E
@loc_C193FE:
    lda a:$E191,x
    bpl @loc_C1942F
    stz a:$E067,x
    cpx #$0600
    bcs @loc_C193E9
    lda a:$E02C,x
    bne @loc_C19415
    lda a:$E08C,x
    beq @loc_C1942F
@loc_C19415:
    stz a:$E02C,x
    stz a:$E08C,x
    phx
    sep #$10
    .i8
    dec a
    cmp #$03
    bcc @loc_C19425
    lda #$02
@loc_C19425:
    tax
    stz z:$D9,x
    jsl Controller_ToggleCharacterFar
    rep #$10
    .i16
    plx
@loc_C1942F:
    lda a:$E000
    beq @loc_C1943B
    bmi @loc_C1943B
    lda a:$E191
    bpl @loc_C19462
@loc_C1943B:
    lda a:$E200
    beq @loc_C19447
    bmi @loc_C19447
    lda a:$E391
    bpl @loc_C19462
@loc_C19447:
    lda a:$E400
    beq @loc_C19453
    bmi @loc_C19453
    lda a:$E591
    bpl @loc_C19462
@loc_C19453:
    phx
    rep #$20
    .a16
    stz z:$D4
    lda #$07FF
    jsl Event_TriggerFar
    rep #$10
    plx
@loc_C19462:
    rts
@loc_C19463:
    .a8
    bit #$20
    beq @loc_C19472
    pha
    xba
    pha
    jsr Actor_LoadPalette
    sep #$20
    pla
    xba
    pla
@loc_C19472:
    bit #$41
    bne @loc_C1947B
    xba
    bit #$60
    beq @loc_C194E9
@loc_C1947B:
    cpx #$0600
    bcs @loc_C19498
    lda a:$E191,x
    bit #$41
    bne @loc_C1948E
    lda a:$E190,x
    bit #$60
    beq @loc_C194B5
@loc_C1948E:
    lda a:$E08C,x
    bne @loc_C19498
    lda a:$E02C,x
    bne @loc_C19499
@loc_C19498:
    rts
@loc_C19499:
    sta a:$E08C,x
    stz a:$E02C,x
    stz a:$E064,x
    stz a:$E062,x
    stz a:$E006,x
    stz a:$E007,x
    phx
    lda a:$E180,x
    jsl Ai_StartFar
    plx
    rts
@loc_C194B5:
    lda a:$E08C,x
    bne @loc_C194BB
@loc_C194BA:
    rts
@loc_C194BB:
    stz a:$E08C,x
    sta z:$00
    lda a:$E02C,x
    bne @loc_C194BA
    lda #$00
    xba
    lda z:$00
    dec a
    cmp #$03
    bcc @loc_C194D1
    lda #$02
@loc_C194D1:
    tay
    lda a:controllerCharMask,y
    beq @loc_C194BA
    lda z:$00
    sta a:$E02C,x
    stz a:$E013,x
    phx
    pla
    pla
    bne @loc_C194E6
    lda #$01
@loc_C194E6:
    sta a:controllerCharMask,y
@loc_C194E9:
    rts

sub_C194EA:
    jsr sub_C1CA6C
    lda a:$E060,x
    beq @loc_C194F4
    sep #$20
    .a8
@loc_C194F4:
    stz a:$E01C,x
    stz a:$E011,x
    stz a:$E084,x
    stz a:$E060,x
    stz a:$E061,x
    stz a:$E064,x
    stz a:$E062,x
    stz a:$E00A,x
    rts

sub_C1950D:
    rep #$20
    .a16
    sep #$10
    .i8
    phd
    lda #$4300
    tcd
    ldx #$00
    stx z:$46
    stx z:$56
    stx z:$66
    stx z:$76
    lda #$1801
    sta z:$40
    sta z:$50
    sta z:$60
    sta z:$70
    ldx #$80
    stx a:VMAIN
    lda a:fieldFramePhase
    asl a
    tax
    ldy a:mapEntityMode
    bne @loc_C1953D
    jmp (.loword(data_C1955C),x)
@loc_C1953D:
    ldy a:$005C
    bpl @loc_C19545
    jmp (.loword(data_C19552),x)
@loc_C19545:
    jmp (.loword(data_C19548),x)

data_C19548:
    .addr .loword(sub_C19D7F)
    .addr .loword(sub_C1A185)
    .addr .loword(sub_C1A58B)
    .addr .loword(sub_C195BC)
    .addr .loword(sub_C199CB)

data_C19552:
    .addr .loword(sub_C19566)
    .addr .loword(sub_C1956D)
    .addr .loword(sub_C19574)
    .addr .loword(sub_C195BC)
    .addr .loword(sub_C199CB)

data_C1955C:
    .addr .loword(sub_C1A991)
    .addr .loword(sub_C1ABC7)
    .addr .loword(sub_C1ADFD)
    .addr .loword(sub_C195BC)
    .addr .loword(sub_C199CB)

sub_C19566:
    rep #$10
    .i16
    ldx #$0600
    bra loc_C19579

sub_C1956D:
    rep #$10
    .i16
    ldx #$0800
    bra loc_C19579

sub_C19574:
    rep #$10
    .i16
    ldx #$0A00

loc_C19579:
    sep #$20
    .a8
    lda f:actors+96,x
    beq @loc_C195B4
    bmi @loc_C19595
    lda f:actors+97,x
    beq @loc_C195B4
    lda #$00
    sta f:actors+97,x
    phx
    jsl sub_C20009
    plx
@loc_C19595:
    .i16
    cpx #$0600
    beq @loc_C195AD
    cpx #$0800
    beq @loc_C195A6
    rep #$20
    .a16
    sep #$10
    .i8
    brl loc_C1A7B6
@loc_C195A6:
    rep #$20
    sep #$10
    brl loc_C1A3B0
@loc_C195AD:
    rep #$20
    sep #$10
    brl loc_C19FAA
@loc_C195B4:
    pld
    rep #$30
    .i16
    jsl sub_C20009
    rtl

sub_C195BC:
    lda f:actors+131
    tax
    bne @loc_C195C6
    brl @loc_C19678
@loc_C195C6:
    .a16
    lda #$7C00
    sta a:VMADDL
    lda a:$0C00
    sta z:$42
    lda a:$0C02
    sta z:$52
    lda a:$0C08
    sta z:$62
    lda a:$0C0A
    sta z:$72
    lda f:actors+130
    and #$00FF
    ora #$2000
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$7D00
    sta a:VMADDL
    lda a:$0C04
    sta z:$42
    lda a:$0C06
    sta z:$52
    lda a:$0C0C
    sta z:$62
    lda a:$0C0E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C19678
    dex
    beq @loc_C19678
    lda #$7C40
    sta a:VMADDL
    lda a:$0C10
    sta z:$42
    lda a:$0C12
    sta z:$52
    lda a:$0C18
    sta z:$62
    lda a:$0C1A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7D40
    sta a:VMADDL
    lda a:$0C14
    sta z:$42
    lda a:$0C16
    sta z:$52
    lda a:$0C1C
    sta z:$62
    lda a:$0C1E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C19678:
    lda f:actors+643
    tax
    bne @loc_C19682
    brl @loc_C19734
@loc_C19682:
    lda #$7C80
    sta a:VMADDL
    lda a:$0C20
    sta z:$42
    lda a:$0C22
    sta z:$52
    lda a:$0C28
    sta z:$62
    lda a:$0C2A
    sta z:$72
    lda f:actors+642
    and #$00FF
    ora #$2000
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    ldy #$F0
    sty a:MDMAEN
    lda #$7D80
    sta a:VMADDL
    lda a:$0C24
    sta z:$42
    lda a:$0C26
    sta z:$52
    lda a:$0C2C
    sta z:$62
    lda a:$0C2E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C19734
    dex
    beq @loc_C19734
    lda #$7CC0
    sta a:VMADDL
    lda a:$0C30
    sta z:$42
    lda a:$0C32
    sta z:$52
    lda a:$0C38
    sta z:$62
    lda a:$0C3A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7DC0
    sta a:VMADDL
    lda a:$0C34
    sta z:$42
    lda a:$0C36
    sta z:$52
    lda a:$0C3C
    sta z:$62
    lda a:$0C3E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C19734:
    lda f:actors+1155
    tax
    bne @loc_C1973E
    brl @loc_C197F0
@loc_C1973E:
    lda #$7E00
    sta a:VMADDL
    lda a:$0C40
    sta z:$42
    lda a:$0C42
    sta z:$52
    lda a:$0C48
    sta z:$62
    lda a:$0C4A
    sta z:$72
    lda f:actors+1154
    and #$00FF
    ora #$2000
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    ldy #$F0
    sty a:MDMAEN
    lda #$7F00
    sta a:VMADDL
    lda a:$0C44
    sta z:$42
    lda a:$0C46
    sta z:$52
    lda a:$0C4C
    sta z:$62
    lda a:$0C4E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C197F0
    dex
    beq @loc_C197F0
    lda #$7E40
    sta a:VMADDL
    lda a:$0C50
    sta z:$42
    lda a:$0C52
    sta z:$52
    lda a:$0C58
    sta z:$62
    lda a:$0C5A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7F40
    sta a:VMADDL
    lda a:$0C54
    sta z:$42
    lda a:$0C56
    sta z:$52
    lda a:$0C5C
    sta z:$62
    lda a:$0C5E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C197F0:
    lda f:actors+132
    tax
    bne @loc_C197FA
    brl @loc_C199B6
@loc_C197FA:
    lda #$7440
    sta a:VMADDL
    lda a:$0C60
    sta z:$42
    lda a:$0C62
    sta z:$52
    lda a:$0C68
    sta z:$62
    lda a:$0C6A
    sta z:$72
    lda #$207E
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    ldy #$F0
    sty a:MDMAEN
    lda #$7540
    sta a:VMADDL
    lda a:$0C64
    sta z:$42
    lda a:$0C66
    sta z:$52
    lda a:$0C6C
    sta z:$62
    lda a:$0C6E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19853
@loc_C19850:
    brl @loc_C199B6
@loc_C19853:
    dex
    beq @loc_C19850
    lda #$7480
    sta a:VMADDL
    lda a:$0C70
    sta z:$42
    lda a:$0C72
    sta z:$52
    lda a:$0C78
    sta z:$62
    lda a:$0C7A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7580
    sta a:VMADDL
    lda a:$0C74
    sta z:$42
    lda a:$0C76
    sta z:$52
    lda a:$0C7C
    sta z:$62
    lda a:$0C7E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C198AE
@loc_C198AB:
    brl @loc_C199B6
@loc_C198AE:
    dex
    beq @loc_C198AB
    lda #$74C0
    sta a:VMADDL
    lda a:$0C80
    sta z:$42
    lda a:$0C82
    sta z:$52
    lda a:$0C88
    sta z:$62
    lda a:$0C8A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$75C0
    sta a:VMADDL
    lda a:$0C84
    sta z:$42
    lda a:$0C86
    sta z:$52
    lda a:$0C8C
    sta z:$62
    lda a:$0C8E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19909
@loc_C19906:
    brl @loc_C199B6
@loc_C19909:
    dex
    beq @loc_C19906
    lda #$7600
    sta a:VMADDL
    lda a:$0C90
    sta z:$42
    lda a:$0C92
    sta z:$52
    lda a:$0C98
    sta z:$62
    lda a:$0C9A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7700
    sta a:VMADDL
    lda a:$0C94
    sta z:$42
    lda a:$0C96
    sta z:$52
    lda a:$0C9C
    sta z:$62
    lda a:$0C9E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C199B6
    dex
    beq @loc_C199B6
@loc_C19964:
    lda #$7640
    sta a:VMADDL
    lda a:$0CA0
    sta z:$42
    lda a:$0CA2
    sta z:$52
    lda a:$0CA8
    sta z:$62
    lda a:$0CAA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7740
    sta a:VMADDL
    lda a:$0CA4
    sta z:$42
    lda a:$0CA6
    sta z:$52
    lda a:$0CAC
    sta z:$62
    lda a:$0CAE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C199B6:
    lda f:actors+141
    tax
    beq @loc_C199C9
    and #$FF00
    sta f:actors+141
    ldx #$04
    brl @loc_C19964
@loc_C199C9:
    pld
    rtl

sub_C199CB:
    lda f:actors+644
    tax
    bne @loc_C199D5
    brl @loc_C19B91
@loc_C199D5:
    .a16
    lda #$7680
    sta a:VMADDL
    lda a:$0CB0
    sta z:$42
    lda a:$0CB2
    sta z:$52
    lda a:$0CB8
    sta z:$62
    lda a:$0CBA
    sta z:$72
    lda #$207E
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$7780
    sta a:VMADDL
    lda a:$0CB4
    sta z:$42
    lda a:$0CB6
    sta z:$52
    lda a:$0CBC
    sta z:$62
    lda a:$0CBE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19A2E
@loc_C19A2B:
    brl @loc_C19B91
@loc_C19A2E:
    dex
    beq @loc_C19A2B
    lda #$76C0
    sta a:VMADDL
    lda a:$0CC0
    sta z:$42
    lda a:$0CC2
    sta z:$52
    lda a:$0CC8
    sta z:$62
    lda a:$0CCA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$77C0
    sta a:VMADDL
    lda a:$0CC4
    sta z:$42
    lda a:$0CC6
    sta z:$52
    lda a:$0CCC
    sta z:$62
    lda a:$0CCE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19A89
@loc_C19A86:
    brl @loc_C19B91
@loc_C19A89:
    dex
    beq @loc_C19A86
    lda #$7800
    sta a:VMADDL
    lda a:$0CD0
    sta z:$42
    lda a:$0CD2
    sta z:$52
    lda a:$0CD8
    sta z:$62
    lda a:$0CDA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7900
    sta a:VMADDL
    lda a:$0CD4
    sta z:$42
    lda a:$0CD6
    sta z:$52
    lda a:$0CDC
    sta z:$62
    lda a:$0CDE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19AE4
@loc_C19AE1:
    brl @loc_C19B91
@loc_C19AE4:
    dex
    beq @loc_C19AE1
    lda #$7840
    sta a:VMADDL
    lda a:$0CE0
    sta z:$42
    lda a:$0CE2
    sta z:$52
    lda a:$0CE8
    sta z:$62
    lda a:$0CEA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7940
    sta a:VMADDL
    lda a:$0CE4
    sta z:$42
    lda a:$0CE6
    sta z:$52
    lda a:$0CEC
    sta z:$62
    lda a:$0CEE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C19B91
    dex
    beq @loc_C19B91
@loc_C19B3F:
    lda #$7880
    sta a:VMADDL
    lda a:$0CF0
    sta z:$42
    lda a:$0CF2
    sta z:$52
    lda a:$0CF8
    sta z:$62
    lda a:$0CFA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7980
    sta a:VMADDL
    lda a:$0CF4
    sta z:$42
    lda a:$0CF6
    sta z:$52
    lda a:$0CFC
    sta z:$62
    lda a:$0CFE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C19B91:
    lda f:actors+653
    tax
    beq @loc_C19BA4
    and #$FF00
    sta f:actors+653
    ldx #$04
    brl @loc_C19B3F
@loc_C19BA4:
    lda f:actors+1156
    tax
    bne @loc_C19BAE
    brl @loc_C19D6A
@loc_C19BAE:
    lda #$78C0
    sta a:VMADDL
    lda a:$0D00
    sta z:$42
    lda a:$0D02
    sta z:$52
    lda a:$0D08
    sta z:$62
    lda a:$0D0A
    sta z:$72
    lda #$207E
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    ldy #$F0
    sty a:MDMAEN
    lda #$79C0
    sta a:VMADDL
    lda a:$0D04
    sta z:$42
    lda a:$0D06
    sta z:$52
    lda a:$0D0C
    sta z:$62
    lda a:$0D0E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19C07
@loc_C19C04:
    brl @loc_C19D6A
@loc_C19C07:
    dex
    beq @loc_C19C04
    lda #$7A00
    sta a:VMADDL
    lda a:$0D10
    sta z:$42
    lda a:$0D12
    sta z:$52
    lda a:$0D18
    sta z:$62
    lda a:$0D1A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7B00
    sta a:VMADDL
    lda a:$0D14
    sta z:$42
    lda a:$0D16
    sta z:$52
    lda a:$0D1C
    sta z:$62
    lda a:$0D1E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19C62
@loc_C19C5F:
    brl @loc_C19D6A
@loc_C19C62:
    dex
    beq @loc_C19C5F
    lda #$7A40
    sta a:VMADDL
    lda a:$0D20
    sta z:$42
    lda a:$0D22
    sta z:$52
    lda a:$0D28
    sta z:$62
    lda a:$0D2A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7B40
    sta a:VMADDL
    lda a:$0D24
    sta z:$42
    lda a:$0D26
    sta z:$52
    lda a:$0D2C
    sta z:$62
    lda a:$0D2E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19CBD
@loc_C19CBA:
    brl @loc_C19D6A
@loc_C19CBD:
    dex
    beq @loc_C19CBA
    lda #$7A80
    sta a:VMADDL
    lda a:$0D30
    sta z:$42
    lda a:$0D32
    sta z:$52
    lda a:$0D38
    sta z:$62
    lda a:$0D3A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7B80
    sta a:VMADDL
    lda a:$0D34
    sta z:$42
    lda a:$0D36
    sta z:$52
    lda a:$0D3C
    sta z:$62
    lda a:$0D3E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C19D6A
    dex
    beq @loc_C19D6A
@loc_C19D18:
    lda #$7AC0
    sta a:VMADDL
    lda a:$0D40
    sta z:$42
    lda a:$0D42
    sta z:$52
    lda a:$0D48
    sta z:$62
    lda a:$0D4A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$7BC0
    sta a:VMADDL
    lda a:$0D44
    sta z:$42
    lda a:$0D46
    sta z:$52
    lda a:$0D4C
    sta z:$62
    lda a:$0D4E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C19D6A:
    lda f:actors+1165
    tax
    beq @loc_C19D7D
    and #$FF00
    sta f:actors+1165
    ldx #$04
    brl @loc_C19D18
@loc_C19D7D:
    pld
    rtl

sub_C19D7F:
    lda f:actors+1667
    tax
    bne @loc_C19D89
    brl loc_C19FAA
@loc_C19D89:
    .a16
    lda #$6400
    sta a:VMADDL
    lda a:$0E60
    sta z:$42
    lda a:$0E62
    sta z:$52
    lda a:$0E68
    sta z:$62
    lda a:$0E6A
    sta z:$72
    lda f:actors+1666
    and #$00FF
    ora #$2000
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$6500
    sta a:VMADDL
    lda a:$0E64
    sta z:$42
    lda a:$0E66
    sta z:$52
    lda a:$0E6C
    sta z:$62
    lda a:$0E6E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19DE9
@loc_C19DE6:
    brl loc_C19FAA
@loc_C19DE9:
    dex
    beq @loc_C19DE6
    lda #$6440
    sta a:VMADDL
    lda a:$0E70
    sta z:$42
    lda a:$0E72
    sta z:$52
    lda a:$0E78
    sta z:$62
    lda a:$0E7A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6540
    sta a:VMADDL
    lda a:$0E74
    sta z:$42
    lda a:$0E76
    sta z:$52
    lda a:$0E7C
    sta z:$62
    lda a:$0E7E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19E44
@loc_C19E41:
    brl loc_C19FAA
@loc_C19E44:
    dex
    beq @loc_C19E41
    lda #$6480
    sta a:VMADDL
    lda a:$0E80
    sta z:$42
    lda a:$0E82
    sta z:$52
    lda a:$0E88
    sta z:$62
    lda a:$0E8A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6580
    sta a:VMADDL
    lda a:$0E84
    sta z:$42
    lda a:$0E86
    sta z:$52
    lda a:$0E8C
    sta z:$62
    lda a:$0E8E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19E9F
@loc_C19E9C:
    brl loc_C19FAA
@loc_C19E9F:
    dex
    beq @loc_C19E9C
    lda #$64C0
    sta a:VMADDL
    lda a:$0E90
    sta z:$42
    lda a:$0E92
    sta z:$52
    lda a:$0E98
    sta z:$62
    lda a:$0E9A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$65C0
    sta a:VMADDL
    lda a:$0E94
    sta z:$42
    lda a:$0E96
    sta z:$52
    lda a:$0E9C
    sta z:$62
    lda a:$0E9E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19EFA
@loc_C19EF7:
    brl loc_C19FAA
@loc_C19EFA:
    dex
    beq @loc_C19EF7
    lda #$6600
    sta a:VMADDL
    lda a:$0EA0
    sta z:$42
    lda a:$0EA2
    sta z:$52
    lda a:$0EA8
    sta z:$62
    lda a:$0EAA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6700
    sta a:VMADDL
    lda a:$0EA4
    sta z:$42
    lda a:$0EA6
    sta z:$52
    lda a:$0EAC
    sta z:$62
    lda a:$0EAE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C19F55
@loc_C19F52:
    brl loc_C19FAA
@loc_C19F55:
    dex
    beq @loc_C19F52
    lda #$6640
    sta a:VMADDL
    lda a:$0EB0
    sta z:$42
    lda a:$0EB2
    sta z:$52
    lda a:$0EB8
    sta z:$62
    lda a:$0EBA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6740
    sta a:VMADDL
    lda a:$0EB4
    sta z:$42
    lda a:$0EB6
    sta z:$52
    lda a:$0EBC
    sta z:$62
    lda a:$0EBE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN

loc_C19FAA:
    lda f:actors+1668
    tax
    bne @loc_C19FB4
    brl @loc_C1A170
@loc_C19FB4:
    .a16
    lda #$6C80
    sta a:VMADDL
    lda a:$0D60
    sta z:$42
    lda a:$0D62
    sta z:$52
    lda a:$0D68
    sta z:$62
    lda a:$0D6A
    sta z:$72
    lda #$207E
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$6D80
    sta a:VMADDL
    lda a:$0D64
    sta z:$42
    lda a:$0D66
    sta z:$52
    lda a:$0D6C
    sta z:$62
    lda a:$0D6E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A00D
@loc_C1A00A:
    brl @loc_C1A170
@loc_C1A00D:
    dex
    beq @loc_C1A00A
    lda #$6CC0
    sta a:VMADDL
    lda a:$0D70
    sta z:$42
    lda a:$0D72
    sta z:$52
    lda a:$0D78
    sta z:$62
    lda a:$0D7A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6DC0
    sta a:VMADDL
    lda a:$0D74
    sta z:$42
    lda a:$0D76
    sta z:$52
    lda a:$0D7C
    sta z:$62
    lda a:$0D7E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A068
@loc_C1A065:
    brl @loc_C1A170
@loc_C1A068:
    dex
    beq @loc_C1A065
    lda #$6E00
    sta a:VMADDL
    lda a:$0D80
    sta z:$42
    lda a:$0D82
    sta z:$52
    lda a:$0D88
    sta z:$62
    lda a:$0D8A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6F00
    sta a:VMADDL
    lda a:$0D84
    sta z:$42
    lda a:$0D86
    sta z:$52
    lda a:$0D8C
    sta z:$62
    lda a:$0D8E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    bne @loc_C1A0C3
@loc_C1A0C0:
    brl @loc_C1A170
@loc_C1A0C3:
    dex
    beq @loc_C1A0C0
    lda #$6E40
    sta a:VMADDL
    lda a:$0D90
    sta z:$42
    lda a:$0D92
    sta z:$52
    lda a:$0D98
    sta z:$62
    lda a:$0D9A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6F40
    sta a:VMADDL
    lda a:$0D94
    sta z:$42
    lda a:$0D96
    sta z:$52
    lda a:$0D9C
    sta z:$62
    lda a:$0D9E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1A170
    dex
    beq @loc_C1A170
@loc_C1A11E:
    lda #$6E80
    sta a:VMADDL
    lda a:$0DA0
    sta z:$42
    lda a:$0DA2
    sta z:$52
    lda a:$0DA8
    sta z:$62
    lda a:$0DAA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6F80
    sta a:VMADDL
    lda a:$0DA4
    sta z:$42
    lda a:$0DA6
    sta z:$52
    lda a:$0DAC
    sta z:$62
    lda a:$0DAE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C1A170:
    lda f:actors+1677
    tax
    beq @loc_C1A183
    and #$FF00
    sta f:actors+1677
    ldx #$04
    brl @loc_C1A11E
@loc_C1A183:
    pld
    rtl
