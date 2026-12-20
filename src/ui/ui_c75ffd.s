; ui/ui_c75ffd.s
; C7:5FFD-C7:7129
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export WindowEdit_Init, WindowEdit_DrawPreview, WindowEdit_RedrawPreview
.export WindowEdit_RestoreSettings, WindowEdit_IncreaseComponent, WindowEdit_DecreaseComponent
.export MagicLevels_Init, WeaponLevels_Init, Status_Init, LevelsPage_ShowDetail
.export Menu_TestCharacterPresent, Menu_NextCharacterIndex, ActionGrid_Init
.export ActionGrid_PlaceLevelCursor, ActionGrid_Apply, ActionGrid_PlaceCharacterSprite
.export Menu_PutSprite16x16, ActionGrid_DrawCaptionNormal, ActionGrid_DrawCaptionEdit
.export ControllerEdit_Init, ControllerEdit_BuildOrder, ControllerEdit_RedrawOption
.export ControllerEdit_RotateNext, ControllerEdit_RotatePrevious, ControllerEdit_FindConfig
.export ControllerEdit_CopyOrder, ControllerEdit_FlipOption, Menu_StoreControllerConfig
.export Menu_RevertControllerConfig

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
    sta a:.loword(menuOam),x
    inx
    clc
    adc #$10
    sta a:.loword(windowSliderY)
    lda #$20
    sta a:.loword(menuOam),x
    inx
    lda #$20
    sta a:.loword(menuOam),x
    inx
    inx
    xba
    dec a
    bne @placeSlider
    rts

; Splits the colour of the selected style into red, green, blue (editColourRgb) and moves the
; three slider sprites to x = $A7 + 2 * component. Runs with X 8-bit inside.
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

; Stores the low 5 bits of A as component X of editColourRgb (X 8-bit, advanced). Out: A =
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
    lda #$80
    tsb a:.loword(menuModeFlags)
    rts

; Copies the two colour triples of the selected style (indexes Window_Tables+48 / +56 into
; Pal_WindowColourSets) to textLineBuffer+2 / +8, and its colour to textLineBuffer+12 and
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
    sta a:.loword(textLineBuffer+12)
    sta a:.loword(windowPreviewColour)
    sep #$20
    .a8
    rts

; Copies colour triple A (6 bytes at Pal_WindowColourSets + 6 * A) to textLineBuffer+2 + Y.
WindowEdit_CopyColourTriple:
    rep #$20
    .a16
    asl a
    sta a:.loword(uiScratch)
    asl a
    clc
    adc a:.loword(uiScratch)
    tax
    sep #$20
    .a8
    lda #$06
@copyByte:
    xba
    lda f:Pal_WindowColourSets,x
    sta a:.loword(textLineBuffer+2),y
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
    sta a:.loword(uiLoopCount2)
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
    dec a:.loword(uiLoopCount2)
    bne @nextTile
    rts

; Draws the preview window of the selected style into menuTilemap: top and bottom rows from
; Window_Tables+64 (left half as stored, right half mirrored, bottom row flipped), side tiles
; from Window_Tables+304, two interior rows filled with $3C3E. JSL.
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
    sta a:.loword(uiScratch)
    asl a
    asl a
    asl a
    asl a
    sec
    sbc a:.loword(uiScratch)
    tax
    sep #$20
    .a8
    lda #$07
    sta a:.loword(uiTemp)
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
    dec a:.loword(uiTemp)
    bne @leftHalf
    lda #$08
    sta a:.loword(uiTemp)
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
    dec a:.loword(uiTemp)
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
    sta a:.loword(uiTemp)
@fillInterior:
    lda #$3C3E
    sta a:.loword(menuTilemap),x
    inx
    inx
    dec a:.loword(uiTemp)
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
    lda #$06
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
; in windowColours and windowPreviewColour, moves the sliders, requests the colour upload.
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
    sta a:.loword(uiScratch)
@nextComponent:
    lda #$0005
    sta a:.loword(textColumn)
    lda a:.loword(editColourRgb),y
    and #$001F
@shiftBit:
    lsr a
    ror a:.loword(windowColours),x
    dec a:.loword(textColumn)
    bne @shiftBit
    iny
    dec a:.loword(uiScratch)
    bne @nextComponent
    lsr a:.loword(windowColours),x
    lda a:.loword(windowColours),x
    sta a:.loword(windowPreviewColour)
    sep #$20
    .a8
    jsr WindowEdit_UpdateSliders
    lda #$04
    tsb a:.loword(menuFlags)
    rts

; Set-up of state 8, the magic-level page (not for character 0): help text 6, then
; LevelsPage_InitBody. JSL.
MagicLevels_Init:
    .a8
    lda #$06
    sta a:.loword(menuHelpText)
    bra LevelsPage_InitBody

; Set-up of state 9, the weapon-level page: help text 5; body: draws the screen and the
; character name, highlight colours, the icons and the list of the page, redraws the layout.
; JSL.
WeaponLevels_Init:
    .a8
    lda #$05
    sta a:.loword(menuHelpText)

; Body shared by the two level pages.
LevelsPage_InitBody:
    jsl Menu_DrawScreenFar
    jsl Menu_DrawCharacterName
    jsl Menu_HideAllSpritesFar
    jsl Menu_LoadHighlightColours
    lda a:.loword(menuHelpText)
    .a8
    cmp #$05
    beq @weapons
    jsr MagicLevels_DrawSprites
    jsr MagicLevels_DrawList
    bra @redraw
@weapons:
    jsr WeaponLevels_DrawSprites
    jsr WeaponLevels_DrawList
@redraw:
    jsl Menu_RedrawLayoutFar
    jsl Menu_ClearTimersFar
    lda #$08
    trb a:.loword(menuModeFlags)
    rtl

; Set-up of the status screen (state 7): help text 8, bar tiles, screen, sprites, text areas,
; attributes, vitals, character picture and the flag sprites. JSL.
Status_Init:
    .a8
    lda #$08
    sta a:.loword(menuHelpText)
    jsr Status_BuildBarTiles
    jsl Menu_DrawScreenFar
    jsr Menu_LoadCharacterSprites
    jsr Status_MapTextAreas
    jsr Status_DrawAttributes
    jsr Status_DrawVitals
    jsl Menu_HideAllSpritesFar
    jsr Status_DrawCharacterSprite
    jsr Status_DrawFlagSprites
    jsl Menu_UploadOamFar
    jsl Menu_ClearTimersFar
    rtl

; When the character has no ailment: a 16x16 sprite for each event flag $90-$97 that is 1
; (tiles from $1848) or 2 (tiles from $1850), each with its own tile/palette offset
; (Status_DrawFlagSprite), 12 pixels apart from x = $10, y = $90.
Status_DrawFlagSprites:
    rep #$20
    .a16
    jsr Status_GetAilments
    bne @done
    sep #$20
    .a8
    .i16
    ldy #$0000
    lda #$90
    sta a:.loword(menuSpriteY)
    lda #$10
    sta a:.loword(menuSpriteX)
    ldx #$0100
@nextFlag:
    lda a:.loword(eventFlags+144),y
    beq @next
    dec a
    bne @checkTwo
    stz a:.loword(textNextTile)
    jsr Status_DrawFlagSprite
    bra @next
@checkTwo:
    dec a
    bne @next
    lda #$08
    sta a:.loword(textNextTile)
    jsr Status_DrawFlagSprite
@next:
    lda #$0C
    clc
    adc a:.loword(menuSpriteX)
    sta a:.loword(menuSpriteX)
    iny
    cpy #$0008
    bne @nextFlag
@done:
    sep #$20
    rts

; Adds the offsets of flag Y to textNextTile (palette bits Y & $0E in the high byte, tile + 4
; for odd flags) and puts the sprite (Status_PutSprite16x16).
Status_DrawFlagSprite:
    tya
    .a8
    and #$0E
    sta a:.loword(textNextTile+1)
    tya
    and #$01
    beq @addTile
    lda #$04
@addTile:
    clc
    adc a:.loword(textNextTile)
    sta a:.loword(textNextTile)
    jsr Status_PutSprite16x16
    rts

; Puts four OAM entries (16x16) at menuOam + X with the tiles textNextTile + $1848 on, at the
; position word menuSpriteX (x, y); X decreases by 16.
Status_PutSprite16x16:
    rep #$20
    .a16
    lda a:.loword(textNextTile)
    clc
    adc #$1848
    sta a:.loword(menuOam+2),x
    inc a
    sta a:.loword(menuOam+6),x
    inc a
    sta a:.loword(menuOam+10),x
    inc a
    sta a:.loword(menuOam+14),x
    lda a:.loword(menuSpriteX)
    sta a:.loword(menuOam),x
    clc
    adc #$0008
    sta a:.loword(menuOam+4),x
    clc
    adc #$0800
    sta a:.loword(menuOam+12),x
    sec
    sbc #$0008
    sta a:.loword(menuOam+8),x
    txa
    sec
    sbc #$0010
    tax
    sep #$20
    .a8
    rts

; Paged screens, item confirmed: magic detail in state 8, weapon detail in state 9. JSL.
LevelsPage_ShowDetail:
    lda a:.loword(menuState)
    .a8
    cmp #MENU_STATE_MAGIC_LEVELS
    bne @weapons
    jsr MagicLevels_ShowDetail
    bra @done
@weapons:
    jsr WeaponLevels_ShowDetail
@done:
    rtl

; Weapon detail of type menuCursor (when owned, weaponGrades not $FF): caption C7:7BA5, the
; type name, caption C7:7BAA with the values of event flags $B0 + n and $B8 + n (+ 1), the
; weapon name from the word table at CA:0A9E (index from Inventory_GetWeaponIdEntry); then
; renders it (LevelsPage_RenderDetail).
WeaponLevels_ShowDetail:
    jsr Menu_ClearTextRows
    .a8
    lda #$00
    xba
    lda a:.loword(menuCursor)
    tax
    lda a:.loword(weaponGrades),x
    cmp #$FF
    beq @render
    .i16
    ldx #$0000
    jsr MenuText_PutSpace
    ldy #$7BA5
    jsr MenuText_PutMenuString
    lda #$04
    jsr MenuText_PutColumn
    phx
    rep #$20
    .a16
    lda a:.loword(menuCursor)
    and #$00FF
    asl a
    tax
    lda f:WeaponLevels_TypeNamePtrs,x
    tay
    sep #$20
    .a8
    plx
    jsr MenuText_PutMenuString
    jsr MenuText_EndRow
    lda #$04
    jsr MenuText_PutColumn
    ldy #$7BAA
    jsr MenuText_PutMenuString
    jsr MenuText_PutTwoSpaces
    lda #$00
    xba
    lda a:.loword(menuCursor)
    tay
    lda a:.loword(eventFlags+176),y
    phy
    inc a
    tay
    jsr MenuText_PutNumber
    ldy #$7BB5
    jsr MenuText_PutMenuString
    ply
    lda #$00
    xba
    lda a:.loword(eventFlags+184),y
    inc a
    tay
    jsr MenuText_PutNumber
    jsr MenuText_EndRow
    rep #$20
    .a16
    phx
    lda a:.loword(menuCursor)
    and #$00FF
    tay
    jsl Inventory_GetWeaponIdEntry
    asl a
    tax
    lda f:EventScripts_High+2718,x
    tay
    plx
    sep #$20
    .a8
    jsr MenuText_PutScriptString
@render:
    jsr LevelsPage_RenderDetail
    rts

; Magic detail of spirit menuCursor: for each known spell (bits 0-5 of the known-spell byte)
; its name ($56 code), column 16, "." ($C5) and its description from the CA:0B2E table.
MagicLevels_ShowDetail:
    jsr Menu_ClearTextRows
    lda a:.loword(menuCursor)
    sta a:.loword(uiLoopCount)
    jsr MagicLevels_GetKnownSpells
    .a8
    and #$3F
    beq @render
    pha
    rep #$20
    .a16
    lda a:.loword(menuCursor)
    and #$00FF
    asl a
    sta a:.loword(uiScratch)
    asl a
    clc
    adc a:.loword(uiScratch)
    sep #$20
    .a8
    .i16
    ldy #$0006
    ldx #$0000
    sta a:.loword(textCharsPlaced)
    pla
@nextSpell:
    lsr a
    bcc @skip
    pha
    lda #$56
    sta a:.loword(menuTextBuffer),x
    inx
    lda a:.loword(textCharsPlaced)
    cmp #$2A
    bcc @putSpellIndex
    sec
    sbc #$06
@putSpellIndex:
    sta a:.loword(menuTextBuffer),x
    pha
    inx
    lda #$08
    jsr MenuText_PutColumn
    lda #$C5
    sta a:.loword(menuTextBuffer),x
    inx
    lda #$00
    xba
    pla
    rep #$20
    .a16
    asl a
    phx
    tax
    lda f:EventScripts_High+2862,x
    tay
    sep #$20
    .a8
    plx
    jsr MenuText_PutScriptString
    jsr MenuText_EndRow
    pla
@skip:
    inc a:.loword(textCharsPlaced)
    dey
    bne @nextSpell
@render:
    jsr LevelsPage_RenderDetail
    rts

; Renders 6 detail rows to VRAM $6500, redraws the layout, highlights the item (with
; menuState briefly MENU_STATE_CONTROLLER, so no cursor sound) and sets menuFlags bit 6
; (item cursor shown). In: X = end of the text.
LevelsPage_RenderDetail:
    phx
    .i16
    ldx #$6500
    stx a:.loword(textVramAddr)
    ldx #$03C0
    stx a:.loword(uiDmaSize)
    ldx #$01E0
    stx a:.loword(textRowVramStep)
    .a8
    lda #$06
    sta a:.loword(uiTemp)
    plx
    jsr MenuText_Render
    jsl Menu_RedrawLayoutFar
    lda a:.loword(menuState)
    pha
    lda #MENU_STATE_CONTROLLER
    sta a:.loword(menuState)
    jsl Menu_HighlightItem
    pla
    sta a:.loword(menuState)
    lda #$40
    tsb a:.loword(menuFlags)
    rts

; Magic page list: for each of the 8 spirits with a known spell: magic level, ".", magic exp
; and the spirit name ($56 code $2A + n); renders 8 rows to VRAM $7040.
MagicLevels_DrawList:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$00
    sta a:.loword(uiLoopCount)
@nextSpirit:
    stx a:.loword(uiTemp2)
    jsr MenuText_PutTwoSpaces
    jsr MenuText_PutTwoSpaces
    jsr MagicLevels_GetKnownSpells
    and #$3F
    beq @endRow
    phy
    jsr MagicLevels_PutLevel
    lda #$C5
    sta a:.loword(menuTextBuffer),x
    inx
    jsr MagicLevels_PutExp
    ply
    lda a:.loword(uiLoopCount)
    clc
    adc #$2A
    sta a:.loword(menuTextBuffer+1),x
    lda #$56
    sta a:.loword(menuTextBuffer),x
    inx
    inx
@endRow:
    jsr MenuText_EndRow
    stx a:.loword(uiTemp2)
    ldx a:.loword(uiTemp2)
    iny
    lda a:.loword(uiLoopCount)
    inc a
    sta a:.loword(uiLoopCount)
    cmp #$08
    bne @nextSpirit
    phx
    ldx #$7040
    stx a:.loword(textVramAddr)
    ldx #$0380
    stx a:.loword(uiDmaSize)
    ldx #$01C0
    stx a:.loword(textRowVramStep)
    lda #$08
    sta a:.loword(uiTemp)
    plx
    jsr MenuText_Render
    rts

; Weapon page list: for each of the 8 weapon types owned (weaponGrades not $FF): weapon
; level, ".", exp value and the weapon name ($55 code, id from Inventory_GetWeaponIdEntry);
; renders 8 rows to VRAM $7040.
WeaponLevels_DrawList:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$00
    sta a:.loword(uiLoopCount)
@nextType:
    stx a:.loword(uiTemp2)
    jsr MenuText_PutTwoSpaces
    jsr MenuText_PutTwoSpaces
    lda a:.loword(weaponGrades),y
    inc a
    beq @endRow
    phy
    jsr WeaponLevels_PutLevel
    lda #$C5
    sta a:.loword(menuTextBuffer),x
    inx
    jsr WeaponLevels_PutExp
    ply
    jsl Inventory_GetWeaponIdEntry
    sta a:.loword(menuTextBuffer+1),x
    lda #$55
    sta a:.loword(menuTextBuffer),x
    inx
    inx
@endRow:
    jsr MenuText_EndRow
    stx a:.loword(uiTemp2)
    iny
    lda a:.loword(uiLoopCount)
    inc a
    sta a:.loword(uiLoopCount)
    cmp #$08
    bne @nextType
    phx
    ldx #$7040
    stx a:.loword(textVramAddr)
    ldx #$0380
    stx a:.loword(uiDmaSize)
    ldx #$01C0
    stx a:.loword(textRowVramStep)
    plx
    lda #$08
    sta a:.loword(uiTemp)
    jsr MenuText_Render
    rts

; Appends the weapon exp of type uiLoopCount (weaponExp, Actor byte $1D0 + n) converted by
; Stub_Stats_SkillExpPercent, two digits.
WeaponLevels_PutExp:
    phx
    .i16
    ldx #$0050
    stx a:.loword(uiTemp)
    jsr Menu_GetCharacterFieldIndex
    lda a:.loword(actors+$180),x
    pha
    rep #$20
    .a16
    lda f:menuCharacter
    and #$00FF
    xba
    asl a
    tax
    lda a:.loword(uiLoopCount)
    and #$00FF
    tay
    sep #$20
    .a8
    pla
    jsl Stub_Stats_SkillExpPercent
    rep #$20
    .a16
    and #$00FF
    tay
    sep #$20
    .a8
    plx
    jsr MenuText_PutNumber
    rts

; Appends the magic exp of spirit uiLoopCount (magicExp, Actor byte $1D8 + n), two digits.
MagicLevels_PutExp:
    phx
    .i16
    ldx #$0058
    stx a:.loword(uiTemp)
    jsr Menu_GetCharacterFieldIndex
    lda a:.loword(actors+$180),x
    tay
    plx
    jsr MenuText_PutNumber
    rts

; Out: A = known-spell byte of spirit uiLoopCount of menuCharacter (Actor byte $1C8 + n).
; X preserved.
MagicLevels_GetKnownSpells:
    phx
    .i16
    ldx #$0048
    stx a:.loword(uiTemp)
    jsr Menu_GetCharacterFieldIndex
    lda a:.loword(actors+$180),x
    plx
    rts

; Appends the magic level of spirit uiLoopCount (magicLevels nibble) as a digit.
MagicLevels_PutLevel:
    phx
    .i16
    ldx #$0044
    stx a:.loword(uiTemp)
    bra Menu_PutSkillNibble

; Appends the weapon level of type uiLoopCount (weaponLevels nibble) as a digit.
WeaponLevels_PutLevel:
    phx
    .i16
    ldx #$0040
    stx a:.loword(uiTemp)

; Appends nibble uiLoopCount of the 4-byte nibble table at Actor offset $180 + uiTemp of
; menuCharacter (even index = high nibble) as a digit; the value is also left in
; shownSkillNibble.
Menu_PutSkillNibble:
    lda f:menuCharacter
    rep #$20
    .a16
    xba
    and #$FF00
    asl a
    sta a:.loword(uiScratch)
    lda a:.loword(uiLoopCount)
    and #$00FF
    lsr a
    php
    clc
    adc a:.loword(uiScratch)
    adc a:.loword(uiTemp)
    tax
    plp
    sep #$20
    .a8
    bcc @highNibble
    lda a:.loword(actors+$180),x
    and #$0F
    bra @putDigit
@highNibble:
    lda a:.loword(actors+$180),x
    and #$F0
    lsr a
    lsr a
    lsr a
    lsr a
@putDigit:
    sta a:.loword(shownSkillNibble)
    clc
    adc #$B5
    plx
    sta a:.loword(menuTextBuffer),x
    inx
    rts

; Out: X = menuCharacter * $200 + uiLoopCount + uiTemp (index of an Actor byte from $180),
; A = 0.
Menu_GetCharacterFieldIndex:
    rep #$20
    .a16
    lda f:menuCharacter
    and #$00FF
    xba
    asl a
    sta a:.loword(uiScratch)
    lda a:.loword(uiLoopCount)
    and #$00FF
    clc
    adc a:.loword(uiScratch)
    adc a:.loword(uiTemp)
    tax
    lda #$0000
    sep #$20
    .a8
    rts

; Status attributes: copies strength..wisdom, attack and hit values, evade, defense and magic
; defense into statusValues (words), then appends each value with its bar (VRAM from $5898)
; in three rows of five; renders them to VRAM $68C0.
Status_DrawAttributes:
    .i16
    ldx #$5898
    stx a:.loword(uiTemp3)
    ldx #$0000
    jsr Menu_GetCharacterOffset
    rep #$20
    .a16
    tya
    clc
    adc #$0008
    tay
    sep #$20
    .a8
    lda #$05
    sta a:.loword(uiLoopCount3)
@copyAttributes:
    jsr Status_CopyByteValue
    dec a:.loword(uiLoopCount3)
    bne @copyAttributes
    rep #$20
    .a16
    tya
    clc
    adc #$000A
    tay
    sep #$20
    .a8
    jsr Status_CopyByteValue
    jsr Status_CopyByteValue
    tya
    clc
    adc #$0B
    tay
    sep #$20
    jsr Status_CopyByteValue
    jsr Status_CopyTwoBytes
    iny
    jsr Status_CopyTwoBytes
    jsr Status_SwapAttributeValues
    ldx #$0000
    ldy #$0000
    lda #$03
    sta a:.loword(uiTemp2)
    stz a:.loword(uiLoopCount)
@nextRow:
    lda #$05
    sta a:.loword(uiLoopCount3)
@nextValue:
    lda a:.loword(statusValues+1),y
    xba
    lda a:.loword(statusValues),y
    iny
    iny
    phy
    tay
    phy
    phx
    jsr Status_DrawAttributeBar
    plx
    ply
    jsr Menu_FormatNumber
    jsr MenuText_PutSpace
    jsr MenuText_PutThreeDigits
    rep #$20
    .a16
    lda a:.loword(uiLoopCount)
    and #$00FF
    cmp #$0002
    bne @checkHitValue
    lda #$A8A9
    sta a:.loword(menuTextBuffer-4),x
    bra @countValue
@checkHitValue:
    cmp #$0003
    bne @countValue
    lda #$9F9D
    sta a:.loword(menuTextBuffer-4),x
@countValue:
    sep #$20
    .a8
    ply
    inc a:.loword(uiLoopCount)
    dec a:.loword(uiLoopCount3)
    bne @nextValue
    jsr MenuText_EndRow
    dec a:.loword(uiTemp2)
    bne @nextRow
    phx
    ldx #$68C0
    stx a:.loword(textVramAddr)
    ldx #$0280
    stx a:.loword(uiDmaSize)
    ldx #$0140
    stx a:.loword(textRowVramStep)
    plx
    lda #$03
    sta a:.loword(uiTemp)
    jsr MenuText_Render
    rts

; Swaps value words 5/6 and 7/8 of statusValues.
Status_SwapAttributeValues:
    ldx a:.loword(statusValues+10)
    ldy a:.loword(statusValues+12)
    stx a:.loword(statusValues+12)
    sty a:.loword(statusValues+10)
    ldx a:.loword(statusValues+14)
    ldy a:.loword(statusValues+16)
    stx a:.loword(statusValues+16)
    sty a:.loword(statusValues+14)
    rts

; Copies Actor byte $180 + Y to the value list at X as a word (high byte 0).
Status_CopyByteValue:
    lda a:.loword(actors+$180),y
    sta a:.loword(statusValues),x
    inx
    stz a:.loword(statusValues),x
    inx
    iny
    rts

; Copies two Actor bytes (a word) to the value list.
Status_CopyTwoBytes:
    jsr Status_CopyByte

; Copies one Actor byte to the value list.
Status_CopyByte:
    lda a:.loword(actors+$180),y
    sta a:.loword(statusValues),x
    inx
    iny
    rts

; For values 0-9 (uiLoopCount): scales the value Y and writes its bar.
Status_DrawAttributeBar:
    lda a:.loword(uiLoopCount)
    .a8
    cmp #$0A
    bcs @done
    jsr Status_ScaleAttribute
    jsr Status_WriteAttributeBar
@done:
    rts

; Writes a bar of Y / 16 full tiles and one partial tile for the remainder to VRAM at
; uiTemp3 (then advanced 64 words); tile palette from menuCharacter. DB = 0.
Status_WriteAttributeBar:
    phb
    .a8
    lda #$00
    pha
    plb
    lda #$10
    jsr Menu_Divide
    rep #$20
    .a16
    lda f:uiTemp3
    pha
    sta a:VMADDL
    lda a:menuCharacter
    and #$00FF
    clc
    adc #$0003
    xba
    asl a
    asl a
    clc
    adc #$204E
    tax
    lda a:RDMPYL
    jsr Status_WriteBarTiles
    pla
    clc
    adc #$0040
    sta f:uiTemp3
    sep #$20
    .a8
    plb
    rts

; Writes Y full bar tiles (tile word X) to VMDATA and, when A is not 0, the partial tile
; $2030 + 2 * A with the palette of menuCharacter (read as 00:19FE: needs DB = 0). A 16-bit.
Status_WriteBarTiles:
    pha
    .i16
    cpy #$0000
    beq @partialTile
@putFullTile:
    stx a:$2118
    dey
    bne @putFullTile
@partialTile:
    pla
    beq @done
    asl a
    sta f:uiScratch
    lda a:$19FE
    .a16
    and #$00FF
    clc
    adc #$0003
    xba
    asl a
    asl a
    clc
    adc f:uiScratch
    clc
    adc #$2030
    sta a:$2118
@done:
    rts

; Scales the bar value: value 5 (attack) * 10 / 16 through the mode-7 multiplier, values 7
; and 9 (defense, magic defense) - 1 / 8. DB = 0.
Status_ScaleAttribute:
    phb
    .a8
    lda #$00
    pha
    plb
    lda f:uiLoopCount
    cmp #$05
    beq @scaleAttack
    cmp #$07
    beq @scaleDefense
    cmp #$09
    bne @done
@scaleDefense:
    lda #$00
    pha
    plb
    dey
    rep #$20
    .a16
    tya
    lsr a
    lsr a
    lsr a
    tay
    sep #$20
    .a8
    bra @done
@scaleAttack:
    lda #$00
    pha
    plb
    tya
    sta a:M7A
    xba
    sta a:M7A
    lda #$0A
    sta a:M7B
    ldy a:MPYL
    lda #$10
    sta a:M7B
    jsr Menu_Divide
@done:
    plb
    rts

; Status vitals: name, level, HP, MP, exp, exp to the next level, and when no ailment the
; flag count and gold, otherwise the ailment names; renders 9 or 10 rows to VRAM $6C20.
Status_DrawVitals:
    .i16
    ldx #$0000
    jsr Status_PutName
    jsr Status_PutLevel
    jsr Status_PutHp
    jsr Status_PutMp
    jsr Status_PutExp
    jsr Status_PutExpToNext
    rep #$20
    .a16
    jsr Status_GetAilments
    sep #$20
    .a8
    bne @ailments
    jsr Status_PutFlagCount
    jsr MenuText_EndRow
    jsr Status_PutGold
    bra @render
@ailments:
    jsr Status_PutAilments
@render:
    phx
    ldx #$6C20
    stx a:.loword(textVramAddr)
    ldx #$0380
    stx a:.loword(uiDmaSize)
    ldx #$01C0
    stx a:.loword(textRowVramStep)
    plx
    lda #$09
    sta a:.loword(uiTemp)
    rep #$20
    .a16
    jsr Status_GetAilments
    sep #$20
    .a8
    beq @renderRows
    lda #$0A
    sta a:.loword(uiTemp)
@renderRows:
    jsr MenuText_Render
    rts

; Appends the name (Menu_StatusTextPointers) of every ailment bit set in A, from bit 15 down,
; then four empty rows (windowTextRows is never counted up, so the list is not capped).
; In: A (16-bit) = ailment bits (Status_GetAilments).
Status_PutAilments:
    rep #$20
    .a16
    sta a:.loword(windowBottom)
    lda #$0010
    .i16
    ldy #$0000
    sty a:.loword(windowTextRows)
@nextStatusBit:
    pha
    asl a:.loword(windowBottom)
    bcc @checkRowCount
    phy
    phx
    tya
    asl a
    tax
    lda f:Menu_StatusTextPointers,x
    tay
    plx
    sep #$20
    .a8
    jsr MenuText_PutMenuString
    jsr MenuText_EndRow
    rep #$20
    .a16
    ply
@checkRowCount:
    lda a:.loword(windowTextRows)
    cmp #$0004
    beq @done
    pla
    iny
    dec a
    bne @nextStatusBit
    ldy a:.loword(windowTextRows)
@padRows:
    sep #$20
    .a8
    jsr MenuText_EndRow
    rep #$20
    .a16
    iny
    cpy #$0004
    bne @padRows
    pha
@done:
    pla
    sep #$20
    .a8
    rts

; Appends caption Text_StatusScreen+$2ED and the experience (7 digits).
Status_PutExp:
    .i16
    ldy #$7B39
    jsr MenuText_PutMenuString
    phx
    jsr Menu_GetCharacterOffset
    ldx #$0000
    .a8
    lda #$04
@copyExp:
    xba
    lda a:.loword(actors)+Actor::exp,y
    sta a:.loword(menuDigits),x
    inx
    iny
    xba
    dec a
    bne @copyExp
    jsl Gold_ToDecimal
    plx
    jsr MenuText_PutDecimal
    jsr MenuText_EndRow
    rts

; Below level 99: caption Text_StatusScreen+$2F5 and the experience still needed for the
; next level.
Status_PutExpToNext:
    lda a:.loword(statusLevelShown)
    .a8
    cmp #$63
    beq @endRow
    .i16
    ldy #$7B41
    jsr MenuText_PutMenuString
    phx
    jsr Status_GetExpToNext
    jsl Gold_ToDecimal
    plx
    jsr MenuText_PutDecimal
@endRow:
    jsr MenuText_EndRow
    rts

; Appends caption Text_StatusScreen+$307 and the number of event flags $90-$97 equal to 1.
Status_PutFlagCount:
    .i16
    ldy #$7B53
    jsr MenuText_PutMenuString
    jsl Event_CountFlagsEqualOne
    jsr MenuText_PutDigit
    rts

; Appends a space and digit A, then ends the row.
MenuText_PutDigit:
    clc
    .a8
    adc #$B5
    sta a:.loword(menuTextBuffer+1),x
    lda #$80
    sta a:.loword(menuTextBuffer),x
    inx
    inx
    jsr MenuText_EndRow
    rts

; Appends caption Text_StatusScreen+$315, the gold (7 digits) and Text_StatusScreen+$31E.
Status_PutGold:
    .i16
    ldy #$7B61
    jsr MenuText_PutMenuString
    phx
    ldy #$0000
    .a8
    lda #$04
    ldx #$0000
@copyGold:
    xba
    lda a:.loword(gold),x
    sta a:.loword(menuDigits),y
    inx
    iny
    xba
    dec a
    bne @copyGold
    jsl Gold_ToDecimal
    plx
    jsr MenuText_PutDecimal
    ldy #$7B6A
    jsr MenuText_PutMenuString
    rts

; Appends column 8, caption Text_StatusScreen+$2E1 and HP / max HP of menuCharacter.
Status_PutHp:
    .a8
    lda #$04
    jsr MenuText_PutColumn
    .i16
    ldy #$7B2D
    jsr MenuText_PutMenuString
    jsr Menu_GetCharacterOffset
    phy
    rep #$20
    .a16
    lda a:.loword(actors)+Actor::hp,y
    tay
    sep #$20
    .a8
    jsr Menu_FormatNumber
    jsr MenuText_PutThreeDigits
    lda #$C1
    sta a:.loword(menuTextBuffer),x
    inx
    ply
    rep #$20
    .a16
    lda a:.loword(actors)+Actor::hpMax,y
    tay
    sep #$20
    .a8
    jsr Menu_FormatNumber
    jsr MenuText_PutThreeDigits
    jsr MenuText_EndRow
    rts

; For characters 1 and 2: column 8, caption Text_StatusScreen+$2E7 and MP / max MP.
Status_PutMp:
    lda f:menuCharacter
    beq @endRow
    .a8
    lda #$04
    jsr MenuText_PutColumn
    .i16
    ldy #$7B33
    jsr MenuText_PutMenuString
    jsr Menu_GetCharacterOffset
    phy
    lda #$00
    xba
    lda a:.loword(actors)+Actor::mp,y
    tay
    jsr MenuText_PutNumber
    lda #$C1
    sta a:.loword(menuTextBuffer),x
    inx
    jsr MenuText_PutSpace
    ply
    lda #$00
    xba
    lda a:.loword(actors)+Actor::mpMax,y
    tay
    jsr MenuText_PutNumber
@endRow:
    jsr MenuText_EndRow
    rts

; Appends column 8, caption Text_StatusScreen+$2D8 and level + 1 (also kept in
; statusLevelShown).
Status_PutLevel:
    .a8
    lda #$04
    jsr MenuText_PutColumn
    .i16
    ldy #.loword(Text_StatusScreen+$2D8)
    jsr MenuText_PutMenuString
    jsr Menu_GetCharacterOffset
    lda #$00
    xba
    lda a:.loword(actors)+Actor::level,y
    inc a
    sta a:.loword(statusLevelShown)
    tay
    jsr MenuText_PutNumber
    jsr MenuText_EndRow
    rts

; Appends column 8 and the name of menuCharacter.
Status_PutName:
    .a8
    lda #$04
    jsr MenuText_PutColumn
    lda #$00
    xba
    lda f:menuCharacter
    asl a
    asl a
    sta a:.loword(uiScratch)
    asl a
    clc
    adc a:.loword(uiScratch)
    tay
    lda #$0C
@copyName:
    xba
    lda a:.loword(characterNames),y
    beq @endRow
    sta a:.loword(menuTextBuffer),x
    inx
    iny
    xba
    dec a
    bne @copyName
@endRow:
    jsr MenuText_EndRow
    rts

; Out: menuDigits (24-bit) = expNext - exp of menuCharacter. X clobbered.
Status_GetExpToNext:
    jsr Menu_GetCharacterOffset
    .a8
    lda #$03
    .i16
    ldx #$0000
    sec
@subtractByte:
    xba
    lda a:.loword(actors)+Actor::expNext,y
    sbc a:.loword(actors)+Actor::exp,y
    sta a:.loword(menuDigits),x
    iny
    inx
    xba
    dec a
    bne @subtractByte
    rts

; Out: Y = menuCharacter * $200 (Actor offset).
Menu_GetCharacterOffset:
    rep #$20
    .a16
    lda f:menuCharacter
    and #$00FF
    xba
    asl a
    tay
    sep #$20
    .a8
    rts

; Out: A (16-bit) = Actor status of menuCharacter with bits 0-1 cleared; Z set when none.
Status_GetAilments:
    phx
    lda f:menuCharacter
    xba
    .a16
    and #$FF00
    asl a
    tax
    lda a:.loword(actors)+Actor::status,x
    plx
    and #$FFFC
    rts

; Appends the zero-terminated string at CA:Y.
MenuText_PutScriptString:
    phb
    .a8
    lda #$CA
    pha
    plb
    bra MenuText_PutString

; Appends the zero-terminated string at C7:Y.
MenuText_PutMenuString:
    phb
    .a8
    lda #$C7
    pha
    plb

; Common copy loop; restores DB.
MenuText_PutString:
    lda a:$0000,y
    beq @done
    sta f:menuTextBuffer,x
    inx
    iny
    bra MenuText_PutString
@done:
    plb
    rts

; Draws the status picture of menuCharacter (Status_CharacterDrawers).
Status_DrawCharacterSprite:
    .a8
    lda #$00
    xba
    lda f:menuCharacter
    asl a
    tax
    jsr (.loword(Status_CharacterDrawers),x)
    rts

; Maps the status text areas from tile $2050: 10 rows of 5 cells and 10 rows of 2 cells
; (a cell is two tilemap entries one above the other, rows $80 bytes apart); with an
; ailment also 4 rows of 14 cells at menuTilemap+$402 in palette 5 with border tiles
; $2022/$6022. Uploads the tilemap.
Status_MapTextAreas:
    rep #$20
    .a16
    lda #$2050
    .i16
    ldx #$00E2
    ldy #$0005
    jsr Status_MapTextArea
    ldx #$00EC
    ldy #$0002
    jsr Status_MapTextArea
    jsr Status_GetAilments
    beq @upload
    ldx #$0402
    ldy #$000E
    lda a:.loword(menuTilemap),x
    ora #$1400
    jsr Status_MapAilmentArea
    lda #$2022
    sta a:.loword(menuTilemap+1280)
    sta a:.loword(menuTilemap+1344)
    lda #$6022
    sta a:.loword(menuTilemap+1310)
    sta a:.loword(menuTilemap+1374)
@upload:
    sep #$20
    .a8
    jsl Menu_UploadTilemapFar
    rts

; Maps 4 rows of Y cells at menuTilemap + X from tile A.
Status_MapAilmentArea:
    sty a:.loword(uiScratch)
    .i16
    ldy #$0004
    bra Status_MapAreaRows

; Maps 10 rows of Y cells at menuTilemap + X from tile A (a cell = two entries, one above
; the other).
Status_MapTextArea:
    sty a:.loword(uiScratch)
    .i16
    ldy #$000A

Status_MapAreaRows:
    sty a:.loword(uiTemp)
@nextRow:
    ldy a:.loword(uiScratch)
    phx
@putCell:
    sta a:.loword(menuTilemap),x
    inc a
    inc a
    sta a:.loword(menuTilemap+64),x
    inx
    inx
    inc a
    inc a
    dey
    bne @putCell
    tay
    pla
    clc
    .a16
    adc #$0080
    tax
    tya
    dec a:.loword(uiTemp)
    bne @nextRow
    rts

; Builds 16 partially filled bar tiles (one more column each) at uiTileStaging and uploads
; them to VRAM $6180.
Status_BuildBarTiles:
    .a8
    lda #$10
    sta a:.loword(uiLoopCount)
    .i16
    ldx #$0000
    ldy #$0080
    sty a:.loword(uiTemp3)
@nextTile:
    lda a:.loword(uiTemp3)
    jsr Status_FillTileRows
    lda #$00
    jsr Status_FillTileRows
    lda a:.loword(uiTemp3+1)
    jsr Status_FillTileRows
    lda #$00
    jsr Status_FillTileRows
    sec
    ror a:.loword(uiTemp3)
    ror a:.loword(uiTemp3+1)
    dec a:.loword(uiLoopCount)
    bne @nextTile
    ldx #$0200
    stx a:.loword(uiDmaSize)
    ldx #$6180
    stx a:.loword(textVramAddr)
    jsl Menu_UploadTilesFar
    rts

; Writes A to 8 bytes (4 rows of a 2 bpp tile) at uiTileStaging + X.
Status_FillTileRows:
    .i16
    ldy #$0004
@fillRow:
    sta a:.loword(menuTilemap+1024),x
    inx
    sta a:.loword(menuTilemap+1024),x
    inx
    dey
    bne @fillRow
    rts

; Out: Y = Y / A, remainder in RDMPY (hardware divider).
Menu_Divide:
    sty a:WRDIVL
    sta a:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    ldy a:RDDIVL
    rts

; Out: A = slotState (Actor byte 0) of character A minus 1; Z set when the character is
; present. JSL.
Menu_TestCharacterPresent:
    rep #$20
    .a16
    and #$00FF
    xba
    asl a
    tax
    sep #$20
    .a8
    lda f:actors+Actor::slotState,x
    dec a
    rtl

; Out: A = A + 1, wrapping from 3 to 0. JSL.
Menu_NextCharacterIndex:
    inc a
    .a8
    cmp #$03
    bne @done
    lda #$00
@done:
    rtl

; Starts the menu text with six $7F (empty rows).
Menu_ClearTextRows:
    .i16
    ldx #$0000
    .a8
    lda #$06
@endRow:
    xba
    jsr MenuText_EndRow
    xba
    dec a
    bne @endRow
    rts

; Status pictures of characters 0-2.
Status_CharacterDrawers:
    .addr .loword(Status_DrawCharacter0Sprite)
    .addr .loword(Status_DrawCharacter1Sprite)
    .addr .loword(Status_DrawCharacter2Sprite)

; Set-up of the action grid (state 4): help text 4, menuArgument = menuCharacter,
; actionGridCell = its saved cell, draws the screen and the level bar, the cursor, the
; character picture at the cell; menuCursor = aiChargeLevel capped by the weapon level
; (shownSkillNibble as left by ActionGrid_DrawLevelBar); menuBlinkTimer = 10, menuModeFlags
; bit 5 cleared. JSL.
ActionGrid_Init:
    .a8
    lda #$04
    sta a:.loword(menuHelpText)
    lda #$00
    xba
    lda f:menuCharacter
    sta a:.loword(menuArgument)
    tax
    lda a:.loword(actionGridCells),x
    sta a:.loword(actionGridCell)
    jsl Menu_DrawScreenFar
    jsr ActionGrid_DrawLevelBar
    jsl Menu_UploadTilemapFar
    jsl Menu_HideAllSpritesFar
    jsr Menu_LoadCharacterSprites
    lda a:.loword(shownSkillNibble)
    sta a:.loword(uiLoopCount)
    lda #$00
    xba
    lda a:.loword(menuArgument)
    tax
    lda a:.loword(aiChargeLevel),x
    cmp a:.loword(uiLoopCount)
    bcc @setLevel
    lda a:.loword(uiLoopCount)
@setLevel:
    sta a:.loword(menuCursor)
    jsl ActionGrid_PlaceLevelCursor
    jsl NameEntry_DrawCursor
    jsl Menu_DrawArgumentCharacter
    jsl Menu_UploadOamFar
    jsl Menu_ClearTimersFar
    lda #$0A
    sta a:.loword(menuBlinkTimer)
    lda #$20
    trb a:.loword(menuModeFlags)
    rtl

; Places the level cursor: menuSpriteY = menuCursor * 16 + $30, menuSpriteX = $E3. JSL.
ActionGrid_PlaceLevelCursor:
    lda a:.loword(menuCursor)
    asl a
    asl a
    asl a
    asl a
    clc
    .a8
    adc #$30
    sta a:.loword(menuSpriteY)
    lda #$E3
    sta a:.loword(menuSpriteX)
    rtl

; Draws the level bar: its height (menuItemCount) is the weapon level + 1 of the equipped
; weapon type; cells from tile $2180 down from offset $1BA.
ActionGrid_DrawLevelBar:
    jsr ActionGrid_GetWeaponType
    .i16
    ldx #$0000
    jsr WeaponLevels_PutLevel
    rep #$20
    .a16
    lda a:.loword(menuOam)
    sec
    sbc #$00B5
    inc a
    and #$00FF
    sta a:.loword(menuItemCount)
    sta a:.loword(uiLoopCount)
    ldx #$01BA
    lda #$2180
@nextCell:
    sta a:.loword(menuTilemap),x
    inc a
    inc a
    sta a:.loword(menuTilemap+64),x
    pha
    txa
    clc
    adc #$0080
    tax
    pla
    inc a
    inc a
    dec a:.loword(uiLoopCount)
    bne @nextCell
    rts

; Out: uiLoopCount = Actor weaponType of menuCharacter; X = its Actor offset.
ActionGrid_GetWeaponType:
    lda f:menuCharacter
    rep #$20
    .a16
    xba
    and #$FF00
    asl a
    tax
    sep #$20
    .a8
    lda a:.loword(actors)+Actor::weaponType,x
    sta a:.loword(uiLoopCount)
    rts

; Applies the grid: stores actionGridCell in actionGridCells, aiBehaviour = its bit 7 |
; ActionGrid_CellBehaviour, aiGridCell (ActionGrid_CellIndex), aiChargeLevel = menuCursor,
; then Ai_StartFar with A = $80 + character, X = its Actor ($E000 + character * $200).
; JSL (ActionGrid_ToggleEdit).
ActionGrid_Apply:
    .a8
    lda #$00
    xba
    lda a:.loword(menuArgument)
    tay
    lda a:.loword(actionGridCell)
    sta a:.loword(actionGridCells),y
    tax
    phx
    lda f:ActionGrid_CellBehaviour,x
    sta a:.loword(uiScratch)
    lda a:.loword(aiBehaviour),y
    and #$80
    ora a:.loword(uiScratch)
    sta a:.loword(aiBehaviour),y
    plx
    lda f:ActionGrid_CellIndex,x
    sta a:.loword(aiGridCell),y
    lda a:.loword(menuCursor)
    sta a:.loword(aiChargeLevel),y
    rep #$20
    .a16
    tya
    xba
    asl a
    clc
    adc #$E000
    tax
    tya
    sep #$20
    .a8
    clc
    adc #$80
    jsl Ai_StartFar
    rtl

; On the action grid: moves the character picture to the selected cell (menuSpriteColumn =
; (cell & 3) * 4 + 6, menuSpriteRow = (cell & $FC) + 6; character 2 one column
; left and one row down).
ActionGrid_PlaceCharacterSprite:
    lda a:.loword(menuState)
    .a8
    cmp #MENU_STATE_ACTION_GRID
    bne @done
    lda a:.loword(actionGridCell)
    pha
    and #$03
    asl a
    asl a
    clc
    adc #$06
    sta a:.loword(menuSpriteColumn)
    pla
    and #$FC
    clc
    adc #$06
    sta a:.loword(menuSpriteRow)
    lda a:.loword(menuArgument)
    cmp #$02
    bne @done
    dec a:.loword(menuSpriteColumn)
    inc a:.loword(menuSpriteRow)
@done:
    rts

; Puts a 16x16 sprite (four Menu_PutSprite8x8, tile words at C7:X) at column
; menuSpriteColumn, row menuSpriteRow (8-pixel units). Leaves both one higher.
Menu_PutSprite16x16:
    jsr Menu_PutSprite8x8
    inc a:.loword(menuSpriteColumn)
    jsr Menu_PutSprite8x8
    dec a:.loword(menuSpriteColumn)
    inc a:.loword(menuSpriteRow)
    jsr Menu_PutSprite8x8
    inc a:.loword(menuSpriteColumn)
    jsr Menu_PutSprite8x8
    rts

; Puts one 8x8 sprite at menuOam + Y: x = menuSpriteColumn * 8, y = menuSpriteRow * 8, tile word
; from C7:X. Out: X += 2, Y += 4.
Menu_PutSprite8x8:
    lda a:.loword(menuSpriteColumn)
    asl a
    asl a
    asl a
    sta a:.loword(menuOam),y
    iny
    lda a:.loword(menuSpriteRow)
    asl a
    asl a
    asl a
    sta a:.loword(menuOam),y
    iny
    lda f:$C70000,x
    sta a:.loword(menuOam),y
    iny
    inx
    lda f:$C70000,x
    sta a:.loword(menuOam),y
    iny
    inx
    rts

; Draws the caption row with the tiles from $2090 (grid not being edited). JSL.
ActionGrid_DrawCaptionNormal:
    .i16
    ldx #$2090
    bra ActionGrid_DrawCaption

; Draws the caption row with the tiles from $2108 (editing). JSL.
ActionGrid_DrawCaptionEdit:
    .i16
    ldx #$2108

; Fills 29 cells of row 1 (offset $42) with consecutive tiles from X, requests the upload.
ActionGrid_DrawCaption:
    rep #$20
    .a16
    lda #$001D
    sta a:.loword(uiTemp)
    phx
    .i16
    ldx #$0042
    pla
@putCell:
    sta a:.loword(menuTilemap),x
    inc a
    inc a
    sta a:.loword(menuTilemap+64),x
    inx
    inx
    inc a
    inc a
    dec a:.loword(uiTemp)
    bne @putCell
    stz a:.loword(menuTilemap),x
    stz a:.loword(menuTilemap+64),x
    sep #$20
    .a8
    lda #$02
    tsb a:.loword(menuFlags)
    rtl

; aiBehaviour bits 0-1 of each grid cell: bit 1 = right half, bit 0 = lower half.
ActionGrid_CellBehaviour:
    .byte $00, $00, $02, $02
    .byte $00, $00, $02, $02
    .byte $01, $01, $03, $03
    .byte $01, $01, $03, $03

; aiGridCell value of each grid cell.
ActionGrid_CellIndex:
    .byte $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0A, $0B, $0C, $0D, $0E, $0F

; Set-up of the controller-edit screen (state 6): help text 7, backs up controllerConfig,
; draws the screen, builds the button order, mirrors the option picture when set;
; menuCursor = 0, textLine = 0, menuPreviousPads cleared, no button picked
; (controllerEditPick+1 = 4), menuModeFlags bit 7 cleared. JSL.
ControllerEdit_Init:
    .a8
    lda #$07
    sta a:.loword(menuHelpText)
    jsl Menu_BackupControllerConfig
    jsl Menu_DrawScreenFar
    jsl Menu_HideAllSpritesFar
    jsl Menu_UploadOamFar
    jsl Menu_LoadHighlightColours
    jsl ControllerEdit_BuildOrder
    jsl ControllerEdit_CopyOrder
    ldx a:.loword(menuCharacterController)
    lda a:.loword(controllerConfigEdit),x
    and #$03
    beq @upload
    jsl ControllerEdit_SwapOptionTiles
@upload:
    jsl Menu_UploadTilemapFar
    stz a:.loword(menuCursor)
    stz a:.loword(textLine)
    jsl Menu_ClearTimersFar
    .i16
    ldx #$0006
@clearState:
    stz a:.loword(menuState),x
    dex
    bne @clearState
    lda #$04
    sta a:.loword(controllerEditPick+1)
    lda #$80
    trb a:.loword(menuModeFlags)
    rtl

; Builds controllerButtonOrder from the config of menuCharacterController (identity order,
; then the swaps of bits 2-7) and draws the buttons. JSL.
ControllerEdit_BuildOrder:
    .a8
    lda #$03
    .i16
    ldx #$0004
@identityOrder:
    sta a:.loword(controllerOrderWork-1),x
    dec a
    dex
    bne @identityOrder
    ldx a:.loword(menuCharacterController)
    lda a:.loword(controllerConfigEdit),x
    lsr a
    lsr a
    jsr ControllerEdit_ApplySwaps
    jsr ControllerEdit_DrawButtons
    rtl

; Redraws the option picture (widget at C7:75D2) and mirrors it when the option is set. JSL.
ControllerEdit_RedrawOption:
    stz a:.loword(uiTemp4)
    phb
    .a8
    lda #$C7
    pha
    plb
    .i16
    ldy #.loword(Menu_ControllerWidgets+1)
    jsl Menu_DrawOptionPictureFar
    plb
    ldx a:.loword(menuCharacterController)
    lda a:.loword(controllerConfigEdit),x
    and #$03
    beq @done
    jsl ControllerEdit_SwapOptionTiles
@done:
    rtl

; Draws the 4 button pictures (ControllerEdit_ButtonTiles by controllerButtonOrder) into
; their frames (menuFrameList + $42), keeping the palette bits.
ControllerEdit_DrawButtons:
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(uiTemp)
@nextButton:
    lda a:.loword(uiTemp)
    asl a
    asl a
    tax
    lda a:.loword(menuFrameList),x
    clc
    adc #$0042
    pha
    lda a:.loword(uiTemp)
    tax
    lda a:.loword(controllerButtonOrder),x
    and #$00FF
    asl a
    tax
    lda f:ControllerEdit_ButtonTiles,x
    .i16
    ldy #$0007
    plx
    pha
    lda a:.loword(menuTilemap),x
    and #$1C00
    sta a:.loword(uiScratch)
    pla
    ora a:.loword(uiScratch)
@putTile:
    sta a:.loword(menuTilemap),x
    inc a
    inc a
    sta a:.loword(menuTilemap+64),x
    inc a
    inc a
    inx
    inx
    dey
    bne @putTile
    inc a:.loword(uiTemp)
    lda #$0004
    cmp a:.loword(uiTemp)
    bne @nextButton
    sep #$20
    .a8
    rts

; Changes the button at menuCursor to the next picture. JSL.
ControllerEdit_RotateNext:
    .a8
    lda #$01
    bra ControllerEdit_Rotate

; Changes the button at menuCursor to the previous picture. JSL.
ControllerEdit_RotatePrevious:
    .a8
    lda #$FF

; The position that showed the new picture gets the old one; redraws, change pending.
ControllerEdit_Rotate:
    sta a:.loword(uiLoopCount)
    .i16
    ldx #$0004
@copyOrder:
    lda a:.loword(controllerButtonOrder+7),x
    sta a:.loword(controllerOrderWork+3),x
    dex
    bne @copyOrder
    .a8
    lda #$00
    xba
    lda a:.loword(menuCursor)
    tax
    lda a:.loword(controllerOrderWork),x
    clc
    adc a:.loword(uiLoopCount)
    and #$03
    sta a:.loword(controllerOrderWork),x
    pha
    txy
    ldx #$FFFF
@findPicture:
    inx
    cmp a:.loword(controllerButtonOrder+4),x
    bne @findPicture
    lda a:.loword(controllerButtonOrder+4),y
    sta a:.loword(controllerButtonOrder+4),x
    pla
    sta a:.loword(controllerButtonOrder+4),y
    jsr ControllerEdit_DrawButtons
    lda #$02
    tsb a:.loword(menuFlags)
    lda #$80
    tsb a:.loword(menuModeFlags)
    rtl

; Finds the swap mask (ControllerEdit_SwapMasks, 24 tries) whose order equals the edited
; order (controllerButtonOrder+4) and stores it in the working config, keeping the option
; bits; when none matches, the last mask stays. JSL (ControllerEdit_Release).
ControllerEdit_FindConfig:
    .i16
    ldx #$0000
    stx a:.loword(uiTemp6)
    .a8
    lda #$18
    sta a:.loword(uiTemp4)
@tryNext:
    lda a:.loword(uiTemp4)
    beq @done
    ldx a:.loword(uiTemp6)
    lda f:ControllerEdit_SwapMasks,x
    sta a:.loword(uiOrBits)
    inx
    stx a:.loword(uiTemp6)
    ldx a:.loword(menuCharacterController)
    lda a:.loword(controllerConfigEdit),x
    and #$03
    ora a:.loword(uiOrBits)
    sta a:.loword(controllerConfigEdit),x
    jsl ControllerEdit_BuildOrder
    jsr ControllerEdit_CompareOrders
    php
    dec a:.loword(uiTemp4)
    plp
    bne @tryNext
    jsl ControllerEdit_CopyOrder
@done:
    rtl

; Compares controllerButtonOrder with its copy at +4. Out: Z set when equal.
ControllerEdit_CompareOrders:
    .a8
    lda #$04
    .i16
    ldx #$0000
@compareByte:
    xba
    lda a:.loword(controllerOrderWork),x
    cmp a:.loword(controllerButtonOrder+4),x
    bne @done
    inx
    xba
    dec a
    bne @compareByte
@done:
    rts

; Copies controllerButtonOrder to +4 and +8. JSL.
ControllerEdit_CopyOrder:
    .i16
    ldx #$0004
@copyByte:
    lda a:.loword(controllerOrderWork-1),x
    sta a:.loword(controllerOrderWork+3),x
    sta a:.loword(controllerButtonOrder+7),x
    dex
    bne @copyByte
    rtl

; Applies to controllerButtonOrder the swaps (ControllerEdit_SwapPairs) selected by bits
; 0-6 of A.
ControllerEdit_ApplySwaps:
    xba
    .i16
    ldy #$0000
    .a8
    lda #$00
    xba
@nextSwap:
    lsr a
    bcc @next
    pha
    phy
    tya
    asl a
    tax
    lda f:ControllerEdit_SwapPairs,x
    tay
    lda f:ControllerEdit_SwapPairs+1,x
    tax
    lda a:.loword(controllerOrderWork),x
    pha
    lda a:.loword(controllerOrderWork),y
    sta a:.loword(controllerOrderWork),x
    pla
    sta a:.loword(controllerOrderWork),y
    ply
    pla
@next:
    iny
    cpy #$0007
    bne @nextSwap
    rts

; Flips the option bits of the working config, then falls through into
; ControllerEdit_SwapOptionTiles to mirror the option picture. JSL.
ControllerEdit_FlipOption:
    ldx a:.loword(menuCharacterController)
    .a8
    lda #$03
    eor a:.loword(controllerConfigEdit),x
    sta a:.loword(controllerConfigEdit),x

; Mirrors the option picture: swaps the tilemap words at $6C/$B0, $6E/$AE and $70/$AC,
; flipping each (eor $C000), and requests the tilemap upload (menuFlags bit 1). JSL.
ControllerEdit_SwapOptionTiles:
    .i16
    ldx #$006C
    ldy #$00B0
    rep #$20
    .a16
    lda #$0003
    sta a:.loword(uiTemp)
@swapWord:
    lda a:.loword(menuTilemap),x
    pha
    lda a:.loword(menuTilemap),y
    eor #$C000
    sta a:.loword(menuTilemap),x
    pla
    eor #$C000
    sta a:.loword(menuTilemap),y
    inx
    inx
    dey
    dey
    dec a:.loword(uiTemp)
    bne @swapWord
    sep #$20
    .a8
    lda #$02
    tsb a:.loword(menuFlags)
    rtl

; Stores controllerConfigEdit into controllerConfig and controllerConfigCopy. JSL.
Menu_StoreControllerConfig:
    .i16
    ldx #$0003
@storeConfig:
    lda a:.loword(controllerConfigEdit-1),x
    sta z:controllerConfig-1,x
    sta f:controllerConfigCopy-1,x
    dex
    bne @storeConfig
    rtl

; Restores controllerConfig from controllerConfigSaved, then falls through into
; Menu_BackupControllerConfig. JSL.
Menu_RevertControllerConfig:
    .i16
    ldx #$0003
@restoreConfig:
    lda a:.loword(controllerConfigSaved-1),x
    sta z:controllerConfig-1,x
    dex
    bne @restoreConfig

; Backs up controllerConfig to controllerConfigEdit and controllerConfigSaved and keeps
; only its option bits while the menu runs (default button layout). JSL.
Menu_BackupControllerConfig:
    .i16
    ldx #$0003
@backupConfig:
    lda z:controllerConfig-1,x
    sta a:.loword(controllerConfigEdit-1),x
    sta a:.loword(controllerConfigSaved-1),x
    .a8
    and #$03
    sta z:controllerConfig-1,x
    dex
    bne @backupConfig
    rtl

; Position pairs swapped by bits 0-5 of the swap mask.
ControllerEdit_SwapPairs:
    .byte $00, $03
    .byte $01, $02
    .byte $01, $03
    .byte $00, $02
    .byte $00, $01
    .byte $02, $03

; First tile of each of the 4 button pictures.
ControllerEdit_ButtonTiles:
    .word $2094, $20B0, $20CC, $20E8

; Swap masks tried by ControllerEdit_FindConfig.
ControllerEdit_SwapMasks:
    .byte $00, $80, $08, $88, $90, $10, $40, $C0
    .byte $60, $E0, $38, $44, $48, $C8, $20, $A0
    .byte $30, $4C, $1C, $50, $84, $04, $70, $0C

; Magic page icons: OAM size bits, an icon per spirit with a known spell, icon tiles loaded.
MagicLevels_DrawSprites:
    jsr LevelsPage_InitSprites
    .a8
    lda #$AA
    sta a:.loword(menuOam+512)
    lda #$2A
    sta a:.loword(menuOam+513)
    jsr MagicLevels_PutIcons
    jsr LevelsPage_FinishSprites
    jsl Menu_UploadOamFar
    rts

; Weapon page icons: OAM size bits, an icon per owned weapon type, icon tiles loaded.
WeaponLevels_DrawSprites:
    jsr LevelsPage_InitSprites
    .a8
    lda #$AA
    sta a:.loword(menuOam+512)
    sta a:.loword(menuOam+513)
    jsr WeaponLevels_PutIcons
    jsr LevelsPage_FinishSprites
    jsl Menu_UploadOamFar
    rts

; Ends the icon list with $FF and loads the icon graphics to VRAM $4300
; (Icons_UploadListEntry).
LevelsPage_FinishSprites:
    .a8
    lda #$FF
    ldx a:.loword(uiTemp2)
    sta f:$000000,x
    .i16
    ldx #$4300
    jsl Icons_UploadListEntry
    rts

; Starts the icon column at row 4 (menuSpriteRow), column 1 (menuSpriteColumn); icon list pointer
; uiTemp2 from RingMenu_EntrySpritesAddr; tile uiTemp3 = $3030; icon counters cleared.
LevelsPage_InitSprites:
    .a8
    lda #$04
    sta a:.loword(menuSpriteRow)
    lda #$01
    sta a:.loword(menuSpriteColumn)
    lda #$00
    sta a:.loword(levelsIconCount)
    stz a:.loword(levelsIconStep)
    stz a:.loword(levelsIconIndex)
    rep #$20
    .a16
    lda f:RingMenu_EntrySpritesAddr
    sta a:.loword(uiTemp2)
    sep #$20
    .a8
    .i16
    ldx #$3030
    stx a:.loword(uiTemp3)
    rts

; For each of the 8 weapon types owned (weaponGrades not $FF): icon number
; (Inventory_GetWeaponIdEntry) + 8 into the list and a sprite; the position advances for
; every type.
WeaponLevels_PutIcons:
    .i16
    ldx #$0008
    ldy #$0000
@nextType:
    lda a:.loword(weaponGrades),y
    inc a
    beq @nextPosition
    jsl Inventory_GetWeaponIdEntry
    clc
    .a8
    adc #$08
    phx
    ldx a:.loword(uiTemp2)
    sta f:$000000,x
    inx
    stx a:.loword(uiTemp2)
    jsr LevelsPage_PutIcon
    plx
@nextPosition:
    jsr LevelsPage_NextIconPosition
    iny
    dex
    bne @nextType
    rts

; For each of the 8 spirits with a known spell: icon number = spirit into the list and a
; sprite; the position advances for every spirit.
MagicLevels_PutIcons:
    stz a:.loword(uiLoopCount)
    .i16
    ldy #$0008
@nextSpirit:
    jsr MagicLevels_GetKnownSpells
    .a8
    and #$3F
    beq @nextPosition
    lda a:.loword(uiLoopCount)
    ldx a:.loword(uiTemp2)
    sta f:$000000,x
    inx
    stx a:.loword(uiTemp2)
    jsr LevelsPage_PutIcon
@nextPosition:
    jsr LevelsPage_NextIconPosition
    inc a:.loword(uiLoopCount)
    dey
    bne @nextSpirit
    rts

; Next icon position: menuSpriteColumn $11, or 1 for every second icon (then menuSpriteRow + 4).
LevelsPage_NextIconPosition:
    .a8
    lda #$11
    sta a:.loword(menuSpriteColumn)
    lda a:.loword(levelsIconStep)
    bit #$01
    beq @advance
    lda #$01
    sta a:.loword(menuSpriteColumn)
    lda a:.loword(menuSpriteRow)
    inc a
    inc a
    inc a
    inc a
    sta a:.loword(menuSpriteRow)
@advance:
    inc a:.loword(levelsIconStep)
    rts

; Puts the next icon sprite (OAM entry levelsIconCount) at column menuSpriteColumn,
; row menuSpriteRow (times 8) with tile uiTemp3 (+2 per icon) and palette 4 + levelsIconIndex / 3.
LevelsPage_PutIcon:
    lda a:.loword(levelsIconIndex)
    sta f:WRDIVL
    .a8
    lda #$00
    sta f:WRDIVH
    xba
    lda #$03
    sta f:WRDIVB
    lda a:.loword(levelsIconCount)
    asl a
    asl a
    tax
    lda a:.loword(menuSpriteColumn)
    asl a
    asl a
    asl a
    sta a:.loword(menuOam),x
    inx
    lda a:.loword(menuSpriteRow)
    asl a
    asl a
    asl a
    sta a:.loword(menuOam),x
    inx
    rep #$20
    .a16
    lda f:RDDIVL
    xba
    asl a
    adc #$0800
    ora a:.loword(uiTemp3)
    sta a:.loword(menuOam),x
    inc a:.loword(uiTemp3)
    inc a:.loword(uiTemp3)
    inx
    inx
    sep #$20
    .a8
    inc a:.loword(levelsIconIndex)
    inc a:.loword(levelsIconCount)
    rts
