; boot/shooting_star.s
; 7E:B312-7E:B42B
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

; Main of task record 7E:6014 (started by AltSeq_TwinkleStars): creates a sprite,
; runs it to the end and frees it. RTL.
ShootStar_TaskMain:
@star = $01                             ; ShootStar record
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    jsr ShootStar_Create
    stx z:@star
    jsr ShootStar_Run
    ldx z:@star
    jsr ShootStar_Free
    plb
    pla
    pla
    plp
    pld
    rtl

; Exit routine of task 7E:6014: does nothing. RTL.
ShootStar_TaskExit:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    plb
    plp
    pld
    rtl

; Allocates the 6-byte star record (+0 sprite object, +2 phase, +4 hold counter) and a
; sprite object of type $0B: palette byte 8 (Spr_WriteOam uses bits 0-2, so palette 0),
; tile $20, y $38-$67, x $80-$EF, hold 1-16. Out: X = record.
ShootStar_Create:
@star = $01                             ; ShootStar record (Mem_AllocFilled)
@sprite = $03                           ; Spr_Alloc object
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    sep #$20
    .a8
    ldx #$0006
    lda #$00
    jsr Mem_AllocFilled
    stx z:@star
    lda #$0B
    jsr Spr_Alloc
    stx z:@sprite
    lda #$08
    sta a:SprObject::palette,x
    stz a:SprObject::flags,x
    lda #$30
    jsr Rng_Below
    rep #$20
    .a16
    clc
    adc #$0038
    ldx z:@sprite
    sta a:SprObject::yPos,x
    lda #$0070
    jsr Rng_Below
    clc
    adc #$0080
    ldx z:@sprite
    sta a:SprObject::xPos,x
    lda #$0020
    sta a:SprObject::tile,x
    txa
    ldx z:@star
    sta a:ShootStar::sprite,x
    lda #$0010
    jsr Rng_Below
    ldx z:@star
    inc a
    sta a:ShootStar::holdCount,x
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; In: X = star record. Once a frame: Spr_Update, ShootStar_Step, until phase $0F.
ShootStar_Run:
@star = $01                             ; X at entry
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    stx z:@star
@frameLoop:
    ldy a:ShootStar::sprite,x
    tyx
    jsr Spr_Update
    ldx #$0001
    jsr Task_WaitMessage
    ldx z:@star
    jsr ShootStar_Step
    ldx z:@star
    lda a:ShootStar::phase,x
    cmp #$0F
    bcc @frameLoop
    pla
    pla
    plp
    pld
    rts

; One step of the star: phases 0-6 move it down-left by one pixel and advance its tile;
; phase 7 keeps moving until the hold counter runs out; phases 8-$0E step the tile back.
ShootStar_Step:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:ShootStar::phase,x
    cmp #$07
    bcc @moveAndGrow
    beq @hold
    inc a:ShootStar::phase,x
    txy
    ldx a:ShootStar::sprite,y
    dec a:SprObject::tile,x
    bra @return
@moveAndGrow:
    inc a:ShootStar::phase,x
    txy
    ldx a:ShootStar::sprite,y
    inc a:SprObject::yPos,x
    dec a:SprObject::xPos,x
    inc a:SprObject::tile,x
    bra @return
@hold:
    txy
    ldx a:ShootStar::sprite,y
    inc a:SprObject::yPos,x
    dec a:SprObject::xPos,x
    tyx
    dec a:ShootStar::holdCount,x
    bne @return
    inc a:ShootStar::phase,x
@return:
    plp
    pld
    rts

; Frees the star's sprite object and record.
ShootStar_Free:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phx
    ldy a:ShootStar::sprite,x
    tyx
    jsr Spr_Free
    plx
    jsr Mem_Free
    plp
    pld
    rts
