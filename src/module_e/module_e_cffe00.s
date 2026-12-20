; module_e/module_e_cffe00.s
; CF:FE00-CF:FFA0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CF"

.export sub_CFFE00

sub_CFFE00:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0014
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    jsr sub_CFFE70
    lda z:$01
    bit #$40
    rep #$20
    .a16
    beq @loc_CFFE34
    jsr sub_CFFF2A
    lda z:$0A
    sta a:joypadHeld
    lda z:$08
    sta a:joypadHeld+2
    lda z:$06
    sta a:joypadHeld+4
    lda #$FFFF
    bra @loc_CFFE46
@loc_CFFE34:
    lda a:JOY1L
    sta a:joypadHeld
    lda a:JOY2L
    sta a:joypadHeld+2
    lda #$0000
    sta a:joypadHeld+4
@loc_CFFE46:
    plb
    sta $13,s
    tsc
    clc
    adc #$0012
    tcs
    pla
    plp
    pld
    rtl
    .incbin "rom/CFFE53.bin"

sub_CFFE70:
    php
    sep #$30
    .a8
    .i8
    stz z:$01
@loc_CFFE75:
    lda a:HVBJOY
    and #$01
    bne @loc_CFFE75
    stz a:JOYSER0
    lda #$01
    sta a:JOYSER0
    ldx #$08
@loc_CFFE86:
    lda a:JOYSER0
    lsr a
    lsr a
    rol z:$12
    lda a:JOYSER1
    lsr a
    lsr a
    rol z:$14
    dex
    bne @loc_CFFE86
    stz a:JOYSER0
    ldx #$08
@loc_CFFE9C:
    lda a:JOYSER0
    lsr a
    lsr a
    rol z:$11
    lda a:JOYSER1
    lsr a
    lsr a
    rol z:$13
    dex
    bne @loc_CFFE9C
    lda z:$12
    cmp #$FF
    bne @loc_CFFEBD
    lda z:$11
    cmp #$FF
    beq @loc_CFFEBD
    lda #$80
    sta z:$01
@loc_CFFEBD:
    lda z:$14
    cmp #$FF
    bne @loc_CFFECF
    lda z:$13
    cmp #$FF
    beq @loc_CFFECF
    lda #$40
    ora z:$01
    sta z:$01
@loc_CFFECF:
    plp
    rts
    .incbin "rom/CFFED1.bin"

sub_CFFF2A:
    php
    sep #$30
    .a8
    .i8
    stz z:$01
@loc_CFFF2F:
    lda a:HVBJOY
    and #$01
    bne @loc_CFFF2F
    lda a:JOY1H
    sta z:$0B
    lda a:JOY1L
    sta z:$0A
    and #$0F
    sta z:$10
    lda a:JOYSER0
    lsr a
    rol z:$10
    lda a:JOY2H
    sta z:$09
    lda a:JOY2L
    sta z:$08
    and #$0F
    sta z:$0F
    lda a:JOY4H
    sta z:$07
    lda a:JOY4L
    sta z:$06
    and #$0F
    sta z:$0E
    lda a:JOYSER1
    lsr a
    rol z:$0F
    lsr a
    rol z:$0E
    stz a:WRIO
    ldy #$10
@loc_CFFF74:
    lda a:JOYSER1
    rep #$20
    .a16
    lsr a
    rol z:$04
    lsr a
    rol z:$02
    sep #$20
    .a8
    dey
    bne @loc_CFFF74
    lda z:$04
    and #$0F
    sta z:$0D
    lda z:$02
    and #$0F
    sta z:$0C
    lda a:JOYSER1
    lsr a
    rol z:$0D
    lsr a
    rol z:$0C
    lda #$80
    sta a:WRIO
    plp
    rts
