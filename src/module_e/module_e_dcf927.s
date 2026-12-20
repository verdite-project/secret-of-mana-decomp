; module_e/module_e_dcf927.s
; DC:F927-DC:FA8F
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DC"

.export sub_DCF927, sub_DCFA04, sub_DCFA6A

sub_DCF927:
    jsr sub_DCF92B
    rtl

sub_DCF92B:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    sty z:$02
    lda #$0040
    jsl Fx_RandomBelowFar
    ldy z:$02
    tax
    bne @loc_DCF953
    jsl sub_D3FD3F
    bra @loc_DCF9A5
@loc_DCF953:
    .i16
    ldx #$F8D7
    jsl Fx_LoadEffectFar
    stx z:$07
    txa
    ldx z:$02
    sta a:$001A,x
    lda #$010E
    sta a:paletteAltSource,x
    lda #$3711
    sta a:$001C,x
    lda #$345A
    sta a:$001E,x
    sep #$20
    .a8
    lda a:$0027,x
    sta z:$01
@loc_DCF97B:
    stx z:$04
    lda a:$0000,x
    ldx z:$07
    jsr sub_DCF9B1
    rep #$20
    .a16
    txa
    ldx z:$04
    sta a:$0002,x
    lda #$2C01
    sta a:$0004,x
    lda #$2BFC
    sta a:$0006,x
    clc
    txa
    adc #$0008
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_DCF97B
@loc_DCF9A5:
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

sub_DCF9B1:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0002
    tcd
    tcs
    lda $03,s
    sep #$20
    .a8
    sta z:$01
    lda a:$0018,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:$04
    ldx #$0026
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:$02
    clc
    rep #$20
    .a16
    txa
    adc #$0020
    tax
    sep #$20
    .a8
    lda z:$01
    jsl Fx_GetActorPositionFar
    ldx z:$02
    lda z:$01
    and #$01
    sta a:$0024,x
    lda z:$04
    xba
    lda #$10
    jsl Fx_AllocSpriteListFar
    ldx z:$02
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_DCFA04:
    jsr sub_DCFA08
    rtl

sub_DCFA08:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    stx z:$01
    lda #$0010
    jsl Fx_FreeSpriteListFar
    ldx z:$01
    jsl Fx_FreeFar
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_DCFA25:
    phd
    php
    rep #$20
    .a16
    phb
    phx
    tsc
    tcd
    sep #$20
    .a8
    lda a:$0024,x
    asl a
    asl a
    asl a
    asl a
    asl a
    rep #$20
    .a16
    and #$00FF
    clc
    adc #$F8E7
    sec
    sbc #$F800
    txy
    tax
    lda a:$0020,y
    pha
    lda a:tsShadow,y
    pha
    sep #$20
    .a8
    lda #$10
    sta z:$01
@loc_DCFA54:
    sty z:$02
    jsl Fx_SetSpriteFromFrameFar
    ldy z:$02
    iny
    iny
    dec z:$01
    bne @loc_DCFA54
    ply
    ply
    pla
    pla
    pla
    plp
    pld
    rts

sub_DCFA6A:
    jsr sub_DCFA6E
    rtl

sub_DCFA6E:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phx
    jsr sub_DCFA25
    plx
    lda a:$0024,x
    inc a
    cmp #$02
    bcc @loc_DCFA83
    lda #$00
@loc_DCFA83:
    sta a:$0024,x
    lda #$FF
    plp
    pld
    rts
    .byte $00, $FF, $40, $40
