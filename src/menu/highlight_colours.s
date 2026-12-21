; menu/highlight_colours.s
; C7:595C-C7:5979
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export Menu_LoadHighlightColours

; Loads 3 colours from Pal_MenuColourSets+$30 into CGRAM 25-27 (palette 6, used for the
; highlight). JSL.
Menu_LoadHighlightColours:
    .a8
    lda #$19
    sta f:CGADD
    lda #$00
    xba
    lda #$30
    tax
    lda #$06
@copyByte:
    xba
    lda f:Pal_MenuColourSets,x
    sta f:CGDATA
    inx
    xba
    dec a
    bne @copyByte
    rtl
