; menu/window_edit.s
; C7:5FFD-C7:62FD
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export WindowEdit_Init, WindowEdit_DrawPreview, WindowEdit_RedrawPreview
.export WindowEdit_RestoreSettings, WindowEdit_IncreaseComponent, WindowEdit_DecreaseComponent

; Set-up of the window-edit screen (state 5): help text 2, backs up controllerConfig, draws the
; preview window, the screen and the preview tiles, places the three colour sliders and
; backs up the window settings for Select (revert). JSL.
WindowEdit_Init:
    .a8
    lda #$02
    sta a:.loword(menuHelpText)
    jsl Menu_BackupControllerConfig
    jsl WindowEdit_DrawPreview
    jsl Menu_DrawScreenFar
    jsr WindowEdit_LoadPreviewTiles
    jsl Menu_UploadWindowPreviewFar
    jsl Menu_HideAllSpritesFar
    jsr WindowEdit_UpdateSliders
    jsr WindowEdit_PlaceSliders
    jsl Menu_UploadOamFar
    jsl Menu_ClearTimersFar
    jsr WindowEdit_SaveSettings
    rtl

; Backs up windowStyle, windowColours and windowPatterns (for WindowEdit_RestoreSettings).
WindowEdit_SaveSettings:
    lda a:.loword(windowStyle)
    sta a:.loword(windowStyleBackup)
    jsr WindowEdit_SaveColours
    .i16
    ldx #$0000
    ldy #$0008
@copyPattern:
    lda a:.loword(windowPatterns),x
    sta a:.loword(windowPatternsBackup),x
    inx
    dey
    bne @copyPattern
    rts

; Copies windowColours (16 bytes) to windowColoursBackup.
WindowEdit_SaveColours:
    .i16
    ldx #$0000
    .a8
    lda #$10
@copyByte:
    xba
    lda a:.loword(windowColours),x
    sta a:.loword(windowColoursBackup),x
    inx
    xba
    dec a
    bne @copyByte
    rts

; Puts the three slider sprites (tile $20) on rows y = $20, $30, $40 (windowSliderY); writes only
; their y, tile and attribute bytes.
WindowEdit_PlaceSliders:
    .a8
    lda #$20
    sta a:.loword(windowSliderY)
    .i16
    ldx #$0001
    lda #$03
@placeSlider:
    xba
    lda a:.loword(windowSliderY)
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),x
    inx
    clc
    adc #$10
    sta a:.loword(windowSliderY)
    lda #$20
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),x
    inx
    lda #$20
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),x
    inx
    inx
    xba
    dec a
    bne @placeSlider
    rts

; Splits the colour of the selected style into red, green, blue (editColourRgb) and moves the
; three slider sprites to x = $A7 + 2 * component. Runs with X 8-bit inside. Out: X = 3, Y =
; the last slider position (high bytes 0).
WindowEdit_UpdateSliders:
    rep #$20
    .a16
    lda a:.loword(windowStyle)
    and #$00FF
    asl a
    tax
    lda a:.loword(windowColours),x
    sep #$10
    .i8
    ldx #$00
    pha
    jsr WindowEdit_StoreComponent
    tay
    sty a:.loword(menuOam)
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    pha
    jsr WindowEdit_StoreComponent
    tay
    sty a:.loword(menuOam+4)
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    jsr WindowEdit_StoreComponent
    tay
    sty a:.loword(menuOam+8)
    sep #$20
    .a8
    rep #$10
    .i16
    rts

; Stores the low 5 bits of A as component X of editColourRgb (a word store; X 8-bit, advanced). Out: A =
; slider x position ($A7 + 2 * component).
WindowEdit_StoreComponent:
    .a16
    and #$001F
    sta a:.loword(editColourRgb),x
    inx
    asl a
    clc
    adc #$00A7
    rts

; Loads the preview: border and pattern tiles of the selected style, widened to 4 bpp
; (Menu_WidenTilesFar), and its colours; menuModeFlags bit 7.
WindowEdit_LoadPreviewTiles:
    jsr WindowEdit_CopyPreviewTiles
    jsl Menu_WidenTilesFar
    jsr WindowEdit_LoadPreviewColours
    .a8
    lda #MENU_VALUE_CHANGED
    tsb a:.loword(menuModeFlags)
    rts

; Copies the two colour triples of the selected style (indexes Window_StyleColoursB /
; Window_StyleColoursA into Pal_WindowColourSets) to windowEditColours+2 / +10, and its colour
; to windowEditColours+12 (over the middle colour of the second triple) and
; windowPreviewColour.
WindowEdit_LoadPreviewColours:
    .a8
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    phx
    lda f:Window_StyleColoursB,x
    .i16
    ldy #$0000
    jsr WindowEdit_CopyColourTriple
    iny
    iny
    plx
    lda f:Window_StyleColoursA,x
    phx
    jsr WindowEdit_CopyColourTriple
    plx
    rep #$20
    .a16
    txa
    asl a
    tax
    lda a:.loword(windowColours),x
    sta a:.loword(windowEditColours+12)
    sta a:.loword(windowPreviewColour)
    sep #$20
    .a8
    rts

; Copies colour triple A (6 bytes at Pal_WindowColourSets + 6 * A) to windowEditColours+2 + Y. Out: Y += 6.
WindowEdit_CopyColourTriple:
    rep #$20
    .a16
    asl a
    sta a:.loword(mulPartial)
    asl a
    clc
    adc a:.loword(mulPartial)
    tax
    sep #$20
    .a8
    lda #$06
@copyByte:
    xba
    lda f:Pal_WindowColourSets,x
    sta a:.loword(windowEditColours+2),y
    iny
    inx
    xba
    dec a
    bne @copyByte
    rts

; Copies to menuTilemap (as a work buffer for widening): the 16 bytes of background pattern
; windowPatterns[style] from Gfx_TextBlendMasks, then the style's 8 border tiles (16 bytes
; each) from Gfx_SpriteWindowTiles.
WindowEdit_CopyPreviewTiles:
    lda a:.loword(windowStyle)
    rep #$20
    .a16
    and #$00FF
    pha
    tax
    lda a:.loword(windowPatterns),x
    and #$00FF
    xba
    lsr a
    tax
    .i16
    ldy #$0000
    sep #$20
    .a8
    lda #$10
@copyPattern:
    xba
    lda f:Gfx_TextBlendMasks,x
    sta a:.loword(menuTilemap),y
    inx
    iny
    xba
    dec a
    bne @copyPattern
    rep #$20
    .a16
    pla
    xba
    lsr a
    tax
    sep #$20
    .a8
    lda #$08
    sta a:.loword(borderTilesLeft)
@nextTile:
    lda #$10
@copyByte:
    xba
    lda f:Gfx_SpriteWindowTiles,x
    sta a:.loword(menuTilemap),y
    inx
    iny
    xba
    dec a
    bne @copyByte
    dec a:.loword(borderTilesLeft)
    bne @nextTile
    rts

; Draws the preview window of the selected style into menuTilemap: top and bottom rows from
; Window_EdgeTiles (left half as stored, right half mirrored, bottom row flipped), side tiles
; from Window_SideTiles, two interior rows filled with $3C3E. JSL.
WindowEdit_DrawPreview:
    .i16
    ldy #$0182
    .a8
    lda #$00
    xba
    lda a:.loword(windowStyle)
    rep #$20
    .a16
    asl a
    sta a:.loword(mulPartial)
    asl a
    asl a
    asl a
    asl a
    sec
    sbc a:.loword(mulPartial)
    tax
    sep #$20
    .a8
    lda #$07
    sta a:.loword(previewTilesLeft)
@leftHalf:
    lda f:Window_EdgeTiles,x
    sec
    sbc #$10
    asl a
    clc
    adc #$40
    sta a:.loword(menuTilemap),y
    sta a:.loword(menuTilemap+192),y
    lda f:Window_EdgeTiles+1,x
    and #$E0
    ora #$38
    sta a:.loword(menuTilemap+1),y
    eor #$80
    sta a:.loword(menuTilemap+193),y
    inx
    inx
    iny
    iny
    dec a:.loword(previewTilesLeft)
    bne @leftHalf
    lda #$08
    sta a:.loword(previewTilesLeft)
@rightHalf:
    lda f:Window_EdgeTiles,x
    sec
    sbc #$10
    asl a
    clc
    adc #$40
    sta a:.loword(menuTilemap),y
    sta a:.loword(menuTilemap+192),y
    lda f:Window_EdgeTiles+1,x
    and #$E0
    ora #$38
    eor #$40
    pha
    sta a:.loword(menuTilemap+1),y
    pla
    eor #$80
    sta a:.loword(menuTilemap+193),y
    dex
    dex
    iny
    iny
    dec a:.loword(previewTilesLeft)
    bne @rightHalf
    lda #$00
    xba
    lda a:.loword(windowStyle)
    asl a
    asl a
    asl a
    tax
    ldy #$01C2
    lda f:Window_SideTiles,x
    sec
    sbc #$10
    asl a
    clc
    adc #$40
    sta a:.loword(menuTilemap),y
    sta a:.loword(menuTilemap+28),y
    sta a:.loword(menuTilemap+64),y
    sta a:.loword(menuTilemap+92),y
    lda f:Window_SideTiles+1,x
    and #$E0
    ora #$38
    sta a:.loword(menuTilemap+1),y
    eor #$40
    sta a:.loword(menuTilemap+29),y
    eor #$80
    sta a:.loword(menuTilemap+93),y
    eor #$40
    sta a:.loword(menuTilemap+65),y
    rep #$20
    .a16
    ldx #$01C4
    lda #$0002
    sta a:.loword(uiLoopCount)
@nextRow:
    lda #$000D
    sta a:.loword(previewTilesLeft)
@fillInterior:
    lda #$3C3E
    sta a:.loword(menuTilemap),x
    inx
    inx
    dec a:.loword(previewTilesLeft)
    bne @fillInterior
    txa
    clc
    adc #$0026
    tax
    dec a:.loword(uiLoopCount)
    bne @nextRow
    sep #$20
    .a8
    rtl

; Redraws the preview after a style or pattern change, updates the sliders, requests the
; tilemap and colour uploads and plays the cursor sound. JSL.
WindowEdit_RedrawPreview:
    jsl WindowEdit_DrawPreview
    jsr WindowEdit_LoadPreviewTiles
    jsr WindowEdit_UpdateSliders
    .a8
    lda #MENU_UPLOAD_TILEMAP|MENU_UPLOAD_OAM
    tsb a:.loword(menuFlags)
    jsl Ui_PlayCursorSoundFar
    rtl

; Restores windowStyle, windowColours and windowPatterns from the backups (Select). JSL.
WindowEdit_RestoreSettings:
    lda a:.loword(windowStyleBackup)
    sta a:.loword(windowStyle)
    .i16
    ldx #$0000
    .a8
    lda #$10
@copyColour:
    xba
    lda a:.loword(windowColoursBackup),x
    sta a:.loword(windowColours),x
    inx
    xba
    dec a
    bne @copyColour
    ldx #$0000
    ldy #$0008
@copyPattern:
    lda a:.loword(windowPatternsBackup),x
    sta a:.loword(windowPatterns),x
    inx
    dey
    bne @copyPattern
    rtl

; Increases colour component Y (0-31) of the selected style, applies it, cursor sound. JSL.
WindowEdit_IncreaseComponent:
    lda a:.loword(editColourRgb),y
    inc a
    .a8
    cmp #$20
    beq @done
    sta a:.loword(editColourRgb),y
    jsr WindowEdit_ApplyColour
    jsl Ui_PlayCursorSoundFar
@done:
    rtl

; Decreases colour component Y (0-31) of the selected style, applies it, cursor sound. JSL.
WindowEdit_DecreaseComponent:
    lda a:.loword(editColourRgb),y
    dec a
    .a8
    cmp #$FF
    beq @done
    sta a:.loword(editColourRgb),y
    jsr WindowEdit_ApplyColour
    jsl Ui_PlayCursorSoundFar
@done:
    rtl

; Rebuilds the colour word of the selected style from editColourRgb (5 bits each), stores it
; in windowColours and windowPreviewColour, moves the sliders, requests the colour upload. X and
; Y are not preserved (as WindowEdit_UpdateSliders leaves them).
WindowEdit_ApplyColour:
    .a8
    lda #$00
    xba
    lda a:.loword(windowStyle)
    asl a
    tax
    .i16
    ldy #$0000
    rep #$20
    .a16
    stz a:.loword(windowColours),x
    lda #$0003
    sta a:.loword(colourComponentsLeft)
@nextComponent:
    lda #$0005
    sta a:.loword(colourBitsLeft)
    lda a:.loword(editColourRgb),y
    and #$001F
@shiftBit:
    lsr a
    ror a:.loword(windowColours),x
    dec a:.loword(colourBitsLeft)
    bne @shiftBit
    iny
    dec a:.loword(colourComponentsLeft)
    bne @nextComponent
    lsr a:.loword(windowColours),x
    lda a:.loword(windowColours),x
    sta a:.loword(windowPreviewColour)
    sep #$20
    .a8
    jsr WindowEdit_UpdateSliders
    lda #MENU_UPLOAD_OAM
    tsb a:.loword(menuFlags)
    rts
