; combat/skill_exp_percent.s
; C0:419C-C0:4203
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Stats_SkillExpPercent

; Converts skill experience to a percentage of the experience of the current level.
; In: A = experience, X = actor, Y = weapon type / spirit (0-7; the nibble of
; weaponLevels selected by Y; 8-15 would reach the magicLevels nibble of spirit Y-8).
; Out: A = A * 99 / Stats_SkillExpPerLevel[level]; X (= the level) and Y are not restored. Far.
; X must be the record offset from actors: only its high byte is used and it is not masked.
Stats_SkillExpPercent:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    pha
    lda #$0300
    tcd
    pla
    and #$00FF
    sep #$20
    .a8
    sta f:WRMPYA
    lda #$63
    sta f:WRMPYB
    lda #$7E
    pha
    plb
    sty z:<sePairIndex
    rep #$20
    .a16
    txa
    sep #$20
    .a8
    tya
    lsr a
    tay
    lda #$00
    xba
    lda a:.loword(actors+Actor::weaponLevels),y
    sta z:<seLevelPair
    lda #$01
    bit z:<sePairIndex
    bne @lowNibble
    lsr z:<seLevelPair
    lsr z:<seLevelPair
    lsr z:<seLevelPair
    lsr z:<seLevelPair
@lowNibble:
    lda z:<seLevelPair
    and #$0F
    tax
    rep #$20
    .a16
    lda f:RDMPYL
    sta f:WRDIVL
    sep #$20
    .a8
    lda f:Stats_SkillExpPerLevel,x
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
    plp
    plb
    pld
    rtl
