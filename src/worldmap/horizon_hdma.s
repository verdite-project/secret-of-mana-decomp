; worldmap/horizon_hdma.s
; C2:AF7D-C2:AFD0  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export WorldMap_BuildHorizonHdma

; Builds the world-map horizon HDMA table: WorldMap_HorizonHdmaHead (8 bytes) to horizonFadeHdma, then
; horizonFadeLevels: for rows 0-$3F, (64 - row)^2 / 144 (Math_SquareDiv144) | $E0, for rows $40-$97,
; $E0. Leaves 8-bit A/X/Y. RTL.
WorldMap_BuildHorizonHdma:
    sep #$30
    .a8
    .i8
    ldx #$07
@copyHead:
    lda f:WorldMap_HorizonHdmaHead,x
    sta a:horizonFadeHdma,x
    dex
    bpl @copyHead
    ldx #$00
@curveLoop:
    txa
    eor #$3F
    inc a
    jsr Math_SquareDiv144
    ora #$E0
    sta a:horizonFadeLevels,x
    inx
    cpx #$40
    bcc @curveLoop
    lda #$E0
@fillLoop:
    sta a:horizonFadeLevels,x
    inx
    cpx #$98
    bcc @fillLoop
    rtl

; A * A / $90. In/out: A (8-bit).
Math_SquareDiv144:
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
