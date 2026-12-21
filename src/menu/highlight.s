; menu/highlight.s
; C7:57D5-C7:583C
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export Menu_UnhighlightItem, Menu_HighlightItem

; Removes the highlight from item menuCursor: palette bits of its frame (menuFrameList) set to
; 0, then the body shared with Menu_HighlightItem (cursor sound except in state 6, tilemap
; upload). JSL from the cursor movers of menu.
Menu_UnhighlightItem:
    .a8
    lda #$00
    sta a:.loword(itemPaletteBits)
    bra Menu_SetItemPalette

; Highlights item menuCursor: the tiles of its frame rectangle (menuFrameList: position, size)
; get palette 6 (Menu_LoadHighlightColours); plays the cursor sound except in state 6;
; requests the tilemap upload. JSL.
Menu_HighlightItem:
    .a8
    lda #$18
    sta a:.loword(itemPaletteBits)

; Common body: itemPaletteBits = palette bits ($00 or $18).
Menu_SetItemPalette:
    rep #$20
    .a16
    lda a:.loword(menuCursor)
    and #$00FF
    asl a
    asl a
    tax
    lda a:.loword(menuFrameList),x
    pha
    lda a:.loword(menuFrameList+2),x
    sta a:.loword(windowHeight)
    sep #$20
    .a8
    lda a:.loword(windowHeight)
    inc a
    inc a
    sta a:.loword(loopRows)
    plx
@nextRow:
    lda a:.loword(windowWidth)
    inc a
    inc a
    sta a:.loword(loopColumns)
    phx
@nextCell:
    lda a:.loword(menuTilemap+1),x
    and #$E3
    ora a:.loword(itemPaletteBits)
    sta a:.loword(menuTilemap+1),x
    inx
    inx
    dec a:.loword(loopColumns)
    bne @nextCell
    rep #$20
    .a16
    pla
    clc
    adc #$0040
    tax
    sep #$20
    .a8
    dec a:.loword(loopRows)
    bne @nextRow
    lda a:.loword(menuState)
    cmp #MENU_STATE_CONTROLLER
    beq @done
    jsl Ui_PlayCursorSoundFar
@done:
    lda #MENU_UPLOAD_TILEMAP
    tsb a:.loword(menuFlags)
    rtl
