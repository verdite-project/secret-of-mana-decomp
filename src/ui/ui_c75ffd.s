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
@loc_C7603A:
    lda a:.loword(windowPatterns),x
    sta a:.loword(windowPatternsBackup),x
    inx
    dey
    bne @loc_C7603A
    rts

; Copies windowColours (16 bytes) to windowColoursBackup.
WindowEdit_SaveColours:
    .i16
    ldx #$0000
    .a8
    lda #$10
@loc_C7604A:
    xba
    lda a:.loword(windowColours),x
    sta a:.loword(windowColoursBackup),x
    inx
    xba
    dec a
    bne @loc_C7604A
    rts

; Puts the three slider sprites (tile $20) on rows y = $20, $30, $40.
WindowEdit_PlaceSliders:
    .a8
    lda #$20
    sta a:.loword(nameEntryCursor)
    .i16
    ldx #$0001
    lda #$03
@loc_C76061:
    xba
    lda a:.loword(nameEntryCursor)
    sta a:.loword(menuOam),x
    inx
    clc
    adc #$10
    sta a:.loword(nameEntryCursor)
    lda #$20
    sta a:.loword(menuOam),x
    inx
    lda #$20
    sta a:.loword(menuOam),x
    inx
    inx
    xba
    dec a
    bne @loc_C76061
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
    sty a:.loword(ram_7E9C00)
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    pha
    jsr WindowEdit_StoreComponent
    tay
    sty a:.loword(ram_7E9C04)
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    jsr WindowEdit_StoreComponent
    tay
    sty a:.loword(ram_7E9C08)
    sep #$20
    .a8
    rep #$10
    .i16
    rts

; Stores the low 5 bits of A as component X of editColourRgb. Out: A = slider x position.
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

; Copies the two colour triples of the selected style (indexes C7:7159 / C7:7161 into D2:DB80)
; to 7E:A1A6 / 7E:A1AC, and its colour to 7E:A1B0 and windowPreviewColour.
WindowEdit_LoadPreviewColours:
    .a8
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    phx
    lda f:data_C77159,x
    .i16
    ldy #$0000
    jsr WindowEdit_CopyColourTriple
    iny
    iny
    plx
    lda f:data_C77161,x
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

; Copies colour triple A (6 bytes at D2:DB80 + 6 * A) to 7E:A1A6 + Y.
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
@loc_C76116:
    xba
    lda f:data_D2DB80,x
    sta a:.loword(textLineBuffer+2),y
    iny
    inx
    xba
    dec a
    bne @loc_C76116
    rts

; Copies the 16 bytes of the selected style's background pattern (D2:D480) and its 8 border
; tiles (D2:D080, 16 bytes each) to 7E:9000 for widening.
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
@loc_C7613F:
    xba
    lda f:data_D2D480,x
    sta a:.loword(menuTilemap),y
    inx
    iny
    xba
    dec a
    bne @loc_C7613F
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
@loc_C7615A:
    lda #$10
@loc_C7615C:
    xba
    lda f:data_D2D080,x
    sta a:.loword(menuTilemap),y
    inx
    iny
    xba
    dec a
    bne @loc_C7615C
    dec a:.loword(uiLoopCount2)
    bne @loc_C7615A
    rts

; Draws the preview window of the selected style into menuTilemap: top and bottom rows from
; C7:7169 (mirrored halves), side tiles from C7:7259, interior filled with $3C3E. JSL.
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
    sta a:.loword(ram_7EA171)
@loc_C7618F:
    lda f:data_C77169,x
    sec
    sbc #$10
    asl a
    clc
    adc #$40
    sta a:.loword(menuTilemap),y
    sta a:.loword(menuTilemap+192),y
    lda f:data_C7716A,x
    and #$E0
    ora #$38
    sta a:.loword(menuTilemap+1),y
    eor #$80
    sta a:.loword(menuTilemap+193),y
    inx
    inx
    iny
    iny
    dec a:.loword(ram_7EA171)
    bne @loc_C7618F
    lda #$08
    sta a:.loword(ram_7EA171)
@loc_C761BE:
    lda f:data_C77169,x
    sec
    sbc #$10
    asl a
    clc
    adc #$40
    sta a:.loword(menuTilemap),y
    sta a:.loword(menuTilemap+192),y
    lda f:data_C7716A,x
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
    dec a:.loword(ram_7EA171)
    bne @loc_C761BE
    lda #$00
    xba
    lda a:.loword(windowStyle)
    asl a
    asl a
    asl a
    tax
    ldy #$01C2
    lda f:data_C77259,x
    sec
    sbc #$10
    asl a
    clc
    adc #$40
    sta a:.loword(menuTilemap),y
    sta a:.loword(menuTilemap+28),y
    sta a:.loword(menuTilemap+64),y
    sta a:.loword(menuTilemap+92),y
    lda f:data_C7725A,x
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
@loc_C76235:
    lda #$000D
    sta a:.loword(ram_7EA171)
@loc_C7623B:
    lda #$3C3E
    sta a:.loword(menuTilemap),x
    inx
    inx
    dec a:.loword(ram_7EA171)
    bne @loc_C7623B
    txa
    clc
    adc #$0026
    tax
    dec a:.loword(uiLoopCount)
    bne @loc_C76235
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
@loc_C76275:
    xba
    lda a:.loword(windowColoursBackup),x
    sta a:.loword(windowColours),x
    inx
    xba
    dec a
    bne @loc_C76275
    ldx #$0000
    ldy #$0008
@loc_C76287:
    lda a:.loword(windowPatternsBackup),x
    sta a:.loword(windowPatterns),x
    inx
    dey
    bne @loc_C76287
    rtl

; Increases colour component Y (0-31) of the selected style, applies it, cursor sound. JSL.
WindowEdit_IncreaseComponent:
    lda a:.loword(editColourRgb),y
    inc a
    .a8
    cmp #$20
    beq @loc_C762A4
    sta a:.loword(editColourRgb),y
    jsr WindowEdit_ApplyColour
    jsl Ui_PlayCursorSoundFar
@loc_C762A4:
    rtl

; Decreases colour component Y (0-31) of the selected style, applies it, cursor sound. JSL.
WindowEdit_DecreaseComponent:
    lda a:.loword(editColourRgb),y
    dec a
    .a8
    cmp #$FF
    beq @loc_C762B7
    sta a:.loword(editColourRgb),y
    jsr WindowEdit_ApplyColour
    jsl Ui_PlayCursorSoundFar
@loc_C762B7:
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
@loc_C762CE:
    lda #$0005
    sta a:.loword(textColumn)
    lda a:.loword(editColourRgb),y
    and #$001F
@loc_C762DA:
    lsr a
    ror a:.loword(windowColours),x
    dec a:.loword(textColumn)
    bne @loc_C762DA
    iny
    dec a:.loword(uiScratch)
    bne @loc_C762CE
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
    bra @loc_C7632E
@weapons:
    jsr WeaponLevels_DrawSprites
    jsr WeaponLevels_DrawList
@loc_C7632E:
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
; (tiles $1848) or 2 (tiles $1850), 12 pixels apart from x = $10, y = $90.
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
    sta a:.loword(ram_7EA15A)
    lda #$10
    sta a:.loword(nameEntryCursor)
    ldx #$0100
@nextFlag:
    lda a:.loword(eventFlags+144),y
    beq @next
    dec a
    bne @loc_C76390
    stz a:.loword(textNextTile)
    jsr Status_DrawFlagSprite
    bra @next
@loc_C76390:
    dec a
    bne @next
    lda #$08
    sta a:.loword(textNextTile)
    jsr Status_DrawFlagSprite
@next:
    lda #$0C
    clc
    adc a:.loword(nameEntryCursor)
    sta a:.loword(nameEntryCursor)
    iny
    cpy #$0008
    bne @nextFlag
@done:
    sep #$20
    rts

; Picks the tile pair of flag Y (Status_PutSprite16x16).
Status_DrawFlagSprite:
    tya
    .a8
    and #$0E
    sta a:.loword(textNextTile+1)
    tya
    and #$01
    beq @loc_C763BA
    lda #$04
@loc_C763BA:
    clc
    adc a:.loword(textNextTile)
    sta a:.loword(textNextTile)
    jsr Status_PutSprite16x16
    rts

; Puts four OAM entries (16x16) at menuOam + $100 + X with the tiles in 7E:A17E + $1848;
; X decreases by 16.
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
    lda a:.loword(nameEntryCursor)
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
    bne @loc_C7640D
    jsr MagicLevels_ShowDetail
    bra @loc_C76410
@loc_C7640D:
    jsr WeaponLevels_ShowDetail
@loc_C76410:
    rtl

; Weapon detail of type menuCursor (when owned, weaponGrades not $FF): caption C7:7BA5, the
; type name, caption C7:7BAA with the values of event flags $B0 + n and $B8 + n (+ 1), the
; weapon name from the CA:0A9E table (C0:6426); then renders it.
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
    lda f:data_C77BB7,x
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
    bcc @loc_C764E0
    sec
    sbc #$06
@loc_C764E0:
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

; Renders 6 detail rows to VRAM $6500, redraws the layout, highlights the item and sets
; menuFlags bit 6 (item cursor shown).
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
    sta a:.loword(ram_7EA171)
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
    stx a:.loword(ram_7EA178)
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
    stx a:.loword(ram_7EA178)
    ldx a:.loword(ram_7EA178)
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
    sta a:.loword(ram_7EA171)
    plx
    jsr MenuText_Render
    rts

; Weapon page list: for each of the 8 weapon types owned: weapon level, ".", exp value and the
; weapon name ($55 code, C0:6426); renders 8 rows to VRAM $7040.
WeaponLevels_DrawList:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$00
    sta a:.loword(uiLoopCount)
@nextType:
    stx a:.loword(ram_7EA178)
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
    stx a:.loword(ram_7EA178)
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
    sta a:.loword(ram_7EA171)
    jsr MenuText_Render
    rts

; Appends the weapon exp of type 7E:A175 (weaponExp) converted by C0:0063, two digits.
WeaponLevels_PutExp:
    phx
    .i16
    ldx #$0050
    stx a:.loword(ram_7EA171)
    jsr Menu_GetCharacterFieldIndex
    lda a:.loword(actors+Actor::typeId),x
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

; Appends the magic exp of spirit 7E:A175 (magicExp), two digits.
MagicLevels_PutExp:
    phx
    .i16
    ldx #$0058
    stx a:.loword(ram_7EA171)
    jsr Menu_GetCharacterFieldIndex
    lda a:.loword(actors+Actor::typeId),x
    tay
    plx
    jsr MenuText_PutNumber
    rts

; Out: A = known-spell byte of spirit 7E:A175 of menuCharacter (Actor byte $1C8 + n).
MagicLevels_GetKnownSpells:
    phx
    .i16
    ldx #$0048
    stx a:.loword(ram_7EA171)
    jsr Menu_GetCharacterFieldIndex
    lda a:.loword(actors+Actor::typeId),x
    plx
    rts

; Appends the magic level of spirit 7E:A175 (magicLevels nibble) as a digit.
MagicLevels_PutLevel:
    phx
    .i16
    ldx #$0044
    stx a:.loword(ram_7EA171)
    bra Menu_PutSkillNibble

; Appends the weapon level of type 7E:A175 (weaponLevels nibble) as a digit.
WeaponLevels_PutLevel:
    phx
    .i16
    ldx #$0040
    stx a:.loword(ram_7EA171)

; Appends nibble 7E:A175 of the 4-byte nibble table at Actor offset 7E:A171 of menuCharacter
; (even index = high nibble) as a digit; the value is also left in 7E:A15A.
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
    adc a:.loword(ram_7EA171)
    tax
    plp
    sep #$20
    .a8
    bcc @loc_C766AA
    lda a:.loword(actors+Actor::typeId),x
    and #$0F
    bra @loc_C766B3
@loc_C766AA:
    lda a:.loword(actors+Actor::typeId),x
    and #$F0
    lsr a
    lsr a
    lsr a
    lsr a
@loc_C766B3:
    sta a:.loword(ram_7EA15A)
    clc
    adc #$B5
    plx
    sta a:.loword(menuTextBuffer),x
    inx
    rts

; Out: X = menuCharacter * $200 + 7E:A175 + 7E:A171 (index of an Actor byte from $180).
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
    adc a:.loword(ram_7EA171)
    tax
    lda #$0000
    sep #$20
    .a8
    rts

; Status attributes: copies strength..wisdom, attack and hit values, evade, defense and magic
; defense into 7E:A1E0 (words), then appends each value with its bar (VRAM from $5898) in
; three rows of five; renders them to VRAM $68C0.
Status_DrawAttributes:
    .i16
    ldx #$5898
    stx a:.loword(ram_7EA1C7)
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
    sta a:.loword(ram_7EA177)
@loc_C766FC:
    jsr Status_CopyByteValue
    dec a:.loword(ram_7EA177)
    bne @loc_C766FC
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
    sta a:.loword(ram_7EA178)
    stz a:.loword(uiLoopCount)
@nextRow:
    lda #$05
    sta a:.loword(ram_7EA177)
@nextValue:
    lda a:.loword(ram_7EA1E1),y
    xba
    lda a:.loword(ram_7EA1E0),y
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
    bne @loc_C7676B
    lda #$A8A9
    sta a:.loword(ram_7E9BFC),x
    bra @loc_C76776
@loc_C7676B:
    cmp #$0003
    bne @loc_C76776
    lda #$9F9D
    sta a:.loword(ram_7E9BFC),x
@loc_C76776:
    sep #$20
    .a8
    ply
    inc a:.loword(uiLoopCount)
    dec a:.loword(ram_7EA177)
    bne @nextValue
    jsr MenuText_EndRow
    dec a:.loword(ram_7EA178)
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
    sta a:.loword(ram_7EA171)
    jsr MenuText_Render
    rts

; Swaps value words 5/6 and 7/8 of the list at 7E:A1E0.
Status_SwapAttributeValues:
    ldx a:.loword(ram_7EA1EA)
    ldy a:.loword(ram_7EA1EC)
    stx a:.loword(ram_7EA1EC)
    sty a:.loword(ram_7EA1EA)
    ldx a:.loword(ram_7EA1EE)
    ldy a:.loword(ram_7EA1F0)
    stx a:.loword(ram_7EA1F0)
    sty a:.loword(ram_7EA1EE)
    rts

; Copies Actor byte $180 + Y to the value list at X as a word (high byte 0).
Status_CopyByteValue:
    lda a:.loword(actors+Actor::typeId),y
    sta a:.loword(ram_7EA1E0),x
    inx
    stz a:.loword(ram_7EA1E0),x
    inx
    iny
    rts

; Copies two Actor bytes (a word) to the value list.
Status_CopyTwoBytes:
    jsr Status_CopyByte

; Copies one Actor byte to the value list.
Status_CopyByte:
    lda a:.loword(actors+Actor::typeId),y
    sta a:.loword(ram_7EA1E0),x
    inx
    iny
    rts

; For values 0-9 (7E:A175): scales the value and writes its bar.
Status_DrawAttributeBar:
    lda a:.loword(uiLoopCount)
    .a8
    cmp #$0A
    bcs @loc_C767E5
    jsr Status_ScaleAttribute
    jsr Status_WriteAttributeBar
@loc_C767E5:
    rts

; Writes a bar of Y / 16 full tiles and one partial tile for the remainder to VRAM at 7E:A1C7
; (next call 64 words further). DB = 0.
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
    lda f:ram_7EA1C7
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
    sta f:ram_7EA1C7
    sep #$20
    .a8
    plb
    rts

; Writes Y full bar tiles and, when A is not 0, the partial tile for A (VMDATA).
Status_WriteBarTiles:
    pha
    .i16
    cpy #$0000
    beq @loc_C7682B
@loc_C76825:
    stx a:$2118
    dey
    bne @loc_C76825
@loc_C7682B:
    pla
    beq @loc_C7684C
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
@loc_C7684C:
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
    beq @loc_C76872
    cmp #$07
    beq @loc_C76862
    cmp #$09
    bne @loc_C7688E
@loc_C76862:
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
    bra @loc_C7688E
@loc_C76872:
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
@loc_C7688E:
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
    bne @loc_C768B9
    jsr Status_PutFlagCount
    jsr MenuText_EndRow
    jsr Status_PutGold
    bra @loc_C768BC
@loc_C768B9:
    jsr Status_PutAilments
@loc_C768BC:
    phx
    ldx #$6C20
    stx a:.loword(textVramAddr)
    ldx #$0380
    stx a:.loword(uiDmaSize)
    ldx #$01C0
    stx a:.loword(textRowVramStep)
    plx
    lda #$09
    sta a:.loword(ram_7EA171)
    rep #$20
    .a16
    jsr Status_GetAilments
    sep #$20
    .a8
    beq @loc_C768E3
    lda #$0A
    sta a:.loword(ram_7EA171)
@loc_C768E3:
    jsr MenuText_Render
    rts

; Appends the names (Menu_StatusTextPointers) of up to four ailments set in Actor status.
Status_PutAilments:
    rep #$20
    .a16
    sta a:.loword(windowBottom)
    lda #$0010
    .i16
    ldy #$0000
    sty a:.loword(windowTextRows)
@loc_C768F5:
    pha
    asl a:.loword(windowBottom)
    bcc @loc_C76911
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
@loc_C76911:
    lda a:.loword(windowTextRows)
    cmp #$0004
    beq @loc_C7692F
    pla
    iny
    dec a
    bne @loc_C768F5
    ldy a:.loword(windowTextRows)
@loc_C76921:
    sep #$20
    .a8
    jsr MenuText_EndRow
    rep #$20
    .a16
    iny
    cpy #$0004
    bne @loc_C76921
    pha
@loc_C7692F:
    pla
    sep #$20
    .a8
    rts

; Appends caption C7:7B39 and the experience (7 digits).
Status_PutExp:
    .i16
    ldy #$7B39
    jsr MenuText_PutMenuString
    phx
    jsr Menu_GetCharacterOffset
    ldx #$0000
    .a8
    lda #$04
@loc_C76942:
    xba
    lda a:.loword(actors)+Actor::exp,y
    sta a:.loword(menuDigits),x
    inx
    iny
    xba
    dec a
    bne @loc_C76942
    jsl Gold_ToDecimal
    plx
    jsr MenuText_PutDecimal
    jsr MenuText_EndRow
    rts

; Below level 99: caption C7:7B41 and the experience still needed for the next level.
Status_PutExpToNext:
    lda a:.loword(ram_7EA16E)
    .a8
    cmp #$63
    beq @loc_C76974
    .i16
    ldy #$7B41
    jsr MenuText_PutMenuString
    phx
    jsr Status_GetExpToNext
    jsl Gold_ToDecimal
    plx
    jsr MenuText_PutDecimal
@loc_C76974:
    jsr MenuText_EndRow
    rts

; Appends caption C7:7B53 and the number of event flags $90-$97 equal to 1.
Status_PutFlagCount:
    .i16
    ldy #$7B53
    jsr MenuText_PutMenuString
    jsl Event_CountFlagsEqualOne
    jsr MenuText_PutDigit
    rts

; Appends a space and digit A.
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

; Appends caption C7:7B61, the gold (7 digits) and C7:7B6A.
Status_PutGold:
    .i16
    ldy #$7B61
    jsr MenuText_PutMenuString
    phx
    ldy #$0000
    .a8
    lda #$04
    ldx #$0000
@loc_C769A6:
    xba
    lda a:.loword(gold),x
    sta a:.loword(menuDigits),y
    inx
    iny
    xba
    dec a
    bne @loc_C769A6
    jsl Gold_ToDecimal
    plx
    jsr MenuText_PutDecimal
    ldy #$7B6A
    jsr MenuText_PutMenuString
    rts

; Appends column 8, caption C7:7B2D and HP / max HP of menuCharacter.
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

; For characters 1 and 2: column 8, caption C7:7B33 and MP / max MP.
Status_PutMp:
    lda f:menuCharacter
    beq @loc_C76A2B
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
@loc_C76A2B:
    jsr MenuText_EndRow
    rts

; Appends column 8, caption C7:7B24 and level + 1 (also kept in 7E:A16E).
Status_PutLevel:
    .a8
    lda #$04
    jsr MenuText_PutColumn
    .i16
    ldy #$7B24
    jsr MenuText_PutMenuString
    jsr Menu_GetCharacterOffset
    lda #$00
    xba
    lda a:.loword(actors)+Actor::level,y
    inc a
    sta a:.loword(ram_7EA16E)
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
@loc_C76A68:
    xba
    lda a:.loword(characterNames),y
    beq @loc_C76A77
    sta a:.loword(menuTextBuffer),x
    inx
    iny
    xba
    dec a
    bne @loc_C76A68
@loc_C76A77:
    jsr MenuText_EndRow
    rts

; Out: 7E:A136-A138 = expNext - exp (24-bit) of menuCharacter.
Status_GetExpToNext:
    jsr Menu_GetCharacterOffset
    .a8
    lda #$03
    .i16
    ldx #$0000
    sec
@loc_C76A84:
    xba
    lda a:.loword(actors)+Actor::expNext,y
    sbc a:.loword(actors)+Actor::exp,y
    sta a:.loword(menuDigits),x
    iny
    inx
    xba
    dec a
    bne @loc_C76A84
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
    beq @loc_C76AD0
    sta f:menuTextBuffer,x
    inx
    iny
    bra MenuText_PutString
@loc_C76AD0:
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

; Maps the status text areas (5 and 2 rows of 10 cells from tile $2050); with an ailment also
; the ailment area in palette 5 with its border tiles. Uploads the tilemap.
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
    beq @loc_C76B1C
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
@loc_C76B1C:
    sep #$20
    .a8
    jsl Menu_UploadTilemapFar
    rts

; Maps Y rows of 4 cells at menuTilemap + X from tile A.
Status_MapAilmentArea:
    sty a:.loword(uiScratch)
    .i16
    ldy #$0004
    bra loc_C76B31

; Maps Y rows of 10 cells at menuTilemap + X from tile A (cells of 2x2 tiles).
Status_MapTextArea:
    sty a:.loword(uiScratch)
    .i16
    ldy #$000A

loc_C76B31:
    sty a:.loword(ram_7EA171)
@loc_C76B34:
    ldy a:.loword(uiScratch)
    phx
@loc_C76B38:
    sta a:.loword(menuTilemap),x
    inc a
    inc a
    sta a:.loword(menuTilemap+64),x
    inx
    inx
    inc a
    inc a
    dey
    bne @loc_C76B38
    tay
    pla
    clc
    .a16
    adc #$0080
    tax
    tya
    dec a:.loword(ram_7EA171)
    bne @loc_C76B34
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
    sty a:.loword(ram_7EA1C7)
@loc_C76B63:
    lda a:.loword(ram_7EA1C7)
    jsr Status_FillTileRows
    lda #$00
    jsr Status_FillTileRows
    lda a:.loword(ram_7EA1C8)
    jsr Status_FillTileRows
    lda #$00
    jsr Status_FillTileRows
    sec
    ror a:.loword(ram_7EA1C7)
    ror a:.loword(ram_7EA1C8)
    dec a:.loword(uiLoopCount)
    bne @loc_C76B63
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
@loc_C76B99:
    sta a:.loword(menuTilemap+1024),x
    inx
    sta a:.loword(menuTilemap+1024),x
    inx
    dey
    bne @loc_C76B99
    rts

; Out: Y = Y / A, remainder in RDMPY (hardware divider).
Menu_Divide:
    sty a:.loword(effectTileBuffer+8708)
    sta a:.loword(effectTileBuffer+8710)
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    ldy a:.loword(effectTileBuffer+8724)
    rts

; Out: A = Actor byte 0 of character A - 1; Z set when the character is present. JSL.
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
    bne @loc_C76BCE
    lda #$00
@loc_C76BCE:
    rtl

; Starts the menu text with six $7F (empty rows).
Menu_ClearTextRows:
    .i16
    ldx #$0000
    .a8
    lda #$06
@loc_C76BD4:
    xba
    jsr MenuText_EndRow
    xba
    dec a
    bne @loc_C76BD4
    rts

; Status pictures of characters 0-2.
Status_CharacterDrawers:
    .addr .loword(Status_DrawCharacter0Sprite)
    .addr .loword(Status_DrawCharacter1Sprite)
    .addr .loword(Status_DrawCharacter2Sprite)

; Set-up of the action grid (state 4): help text 4, menuArgument = menuCharacter,
; actionGridCell = its saved cell, draws the screen and the level bar, the cursor, the
; character picture at the cell; menuCursor = aiChargeLevel capped by the bar. JSL.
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
    lda a:.loword(ram_7EA15A)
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
    sta a:.loword(ram_7EA19F)
    lda #$20
    trb a:.loword(menuModeFlags)
    rtl

; Places the level cursor (7E:A159 = $E3, 7E:A15A = menuCursor * 16 + $30). JSL.
ActionGrid_PlaceLevelCursor:
    lda a:.loword(menuCursor)
    asl a
    asl a
    asl a
    asl a
    clc
    .a8
    adc #$30
    sta a:.loword(ram_7EA15A)
    lda #$E3
    sta a:.loword(nameEntryCursor)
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

; Out: 7E:A175 = Actor weaponType of menuCharacter.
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

; Applies the grid: stores actionGridCell in actionGridCells, aiBehaviour bits 0-1 from
; ActionGrid_CellBehaviour, aiGridCell, aiChargeLevel = menuCursor, then calls C1:0020 with
; A = $80 + character, X = its actor. JSL (ActionGrid_ToggleEdit).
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

; On the action grid: moves the character picture to the selected cell (column (cell & 3) * 4
; + 6, row (cell & $FC) + 6; character 2 one up and one right).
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
    sta a:.loword(ram_7EA15A)
    pla
    and #$FC
    clc
    adc #$06
    sta a:.loword(nameEntryCursor)
    lda a:.loword(menuArgument)
    cmp #$02
    bne @done
    dec a:.loword(ram_7EA15A)
    inc a:.loword(nameEntryCursor)
@done:
    rts

; Puts a 16x16 sprite (four Menu_PutSprite8x8) at column 7E:A15A, row 7E:A159.
Menu_PutSprite16x16:
    jsr Menu_PutSprite8x8
    inc a:.loword(ram_7EA15A)
    jsr Menu_PutSprite8x8
    dec a:.loword(ram_7EA15A)
    inc a:.loword(nameEntryCursor)
    jsr Menu_PutSprite8x8
    inc a:.loword(ram_7EA15A)
    jsr Menu_PutSprite8x8
    rts

; Puts one 8x8 sprite at column 7E:A15A, row 7E:A159 (times 8) with the tile word at C7:X.
; X += 2, Y += 4.
Menu_PutSprite8x8:
    lda a:.loword(ram_7EA15A)
    asl a
    asl a
    asl a
    sta a:.loword(menuOam),y
    iny
    lda a:.loword(nameEntryCursor)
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
    sta a:.loword(ram_7EA171)
    phx
    .i16
    ldx #$0042
    pla
@loc_C76D6C:
    sta a:.loword(menuTilemap),x
    inc a
    inc a
    sta a:.loword(menuTilemap+64),x
    inx
    inx
    inc a
    inc a
    dec a:.loword(ram_7EA171)
    bne @loc_C76D6C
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
; draws the screen, builds the button order, mirrors the option picture when set; menuCursor
; = 0, menuPreviousPads cleared, no button picked. JSL.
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
    beq @loc_C76DDA
    jsl ControllerEdit_SwapOptionTiles
@loc_C76DDA:
    jsl Menu_UploadTilemapFar
    stz a:.loword(menuCursor)
    stz a:.loword(textLine)
    jsl Menu_ClearTimersFar
    .i16
    ldx #$0006
@loc_C76DEB:
    stz a:.loword(menuState),x
    dex
    bne @loc_C76DEB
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
@loc_C76E01:
    sta a:.loword(ram_7E9BFF),x
    dec a
    dex
    bne @loc_C76E01
    ldx a:.loword(menuCharacterController)
    lda a:.loword(controllerConfigEdit),x
    lsr a
    lsr a
    jsr ControllerEdit_ApplySwaps
    jsr ControllerEdit_DrawButtons
    rtl

; Redraws the option picture (widget C7:75D2) and mirrors it when the option is set. JSL.
ControllerEdit_RedrawOption:
    stz a:.loword(ram_7EA198)
    phb
    .a8
    lda #$C7
    pha
    plb
    .i16
    ldy #$75D2
    jsl Menu_DrawOptionPictureFar
    plb
    ldx a:.loword(menuCharacterController)
    lda a:.loword(controllerConfigEdit),x
    and #$03
    beq @loc_C76E35
    jsl ControllerEdit_SwapOptionTiles
@loc_C76E35:
    rtl

; Draws the 4 button pictures (C7:6FE1 by controllerButtonOrder) into their frames
; (menuFrameList + $42), keeping the palette bits.
ControllerEdit_DrawButtons:
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(ram_7EA171)
@nextButton:
    lda a:.loword(ram_7EA171)
    asl a
    asl a
    tax
    lda a:.loword(menuFrameList),x
    clc
    adc #$0042
    pha
    lda a:.loword(ram_7EA171)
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
@loc_C76E6E:
    sta a:.loword(menuTilemap),x
    inc a
    inc a
    sta a:.loword(menuTilemap+64),x
    inc a
    inc a
    inx
    inx
    dey
    bne @loc_C76E6E
    inc a:.loword(ram_7EA171)
    lda #$0004
    cmp a:.loword(ram_7EA171)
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
@loc_C76E97:
    lda a:.loword(controllerButtonOrder+7),x
    sta a:.loword(controllerButtonOrder+3),x
    dex
    bne @loc_C76E97
    .a8
    lda #$00
    xba
    lda a:.loword(menuCursor)
    tax
    lda a:.loword(controllerButtonOrder),x
    clc
    adc a:.loword(uiLoopCount)
    and #$03
    sta a:.loword(controllerButtonOrder),x
    pha
    txy
    ldx #$FFFF
@loc_C76EB8:
    inx
    cmp a:.loword(controllerButtonOrder+4),x
    bne @loc_C76EB8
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

; Finds the swap mask (C7:6FE9, 24 tries) whose order equals the edited order and stores it in
; the working config, keeping the option bits. JSL (ControllerEdit_Release).
ControllerEdit_FindConfig:
    .i16
    ldx #$0000
    stx a:.loword(ram_7EA1A2)
    .a8
    lda #$18
    sta a:.loword(ram_7EA198)
@tryNext:
    lda a:.loword(ram_7EA198)
    beq @done
    ldx a:.loword(ram_7EA1A2)
    lda f:ControllerEdit_SwapMasks,x
    sta a:.loword(ram_7EA1CB)
    inx
    stx a:.loword(ram_7EA1A2)
    ldx a:.loword(menuCharacterController)
    lda a:.loword(controllerConfigEdit),x
    and #$03
    ora a:.loword(ram_7EA1CB)
    sta a:.loword(controllerConfigEdit),x
    jsl ControllerEdit_BuildOrder
    jsr ControllerEdit_CompareOrders
    php
    dec a:.loword(ram_7EA198)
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
@loc_C76F1A:
    xba
    lda a:.loword(controllerButtonOrder),x
    cmp a:.loword(controllerButtonOrder+4),x
    bne @loc_C76F28
    inx
    xba
    dec a
    bne @loc_C76F1A
@loc_C76F28:
    rts

; Copies controllerButtonOrder to +4 and +8. JSL.
ControllerEdit_CopyOrder:
    .i16
    ldx #$0004
@loc_C76F2C:
    lda a:.loword(ram_7E9BFF),x
    sta a:.loword(controllerButtonOrder+3),x
    sta a:.loword(controllerButtonOrder+7),x
    dex
    bne @loc_C76F2C
    rtl

; Applies to controllerButtonOrder the swaps (C7:6FD5 pairs) selected by bits 0-6 of A.
ControllerEdit_ApplySwaps:
    xba
    .i16
    ldy #$0000
    .a8
    lda #$00
    xba
@loc_C76F40:
    lsr a
    bcc @loc_C76F62
    pha
    phy
    tya
    asl a
    tax
    lda f:ControllerEdit_SwapPairs,x
    tay
    lda f:ControllerEdit_SwapPairs+1,x
    tax
    lda a:.loword(controllerButtonOrder),x
    pha
    lda a:.loword(controllerButtonOrder),y
    sta a:.loword(controllerButtonOrder),x
    pla
    sta a:.loword(controllerButtonOrder),y
    ply
    pla
@loc_C76F62:
    iny
    cpy #$0007
    bne @loc_C76F40
    rts

; Flips the option bits of the working config and mirrors the option picture. JSL.
ControllerEdit_FlipOption:
    ldx a:.loword(menuCharacterController)
    .a8
    lda #$03
    eor a:.loword(controllerConfigEdit),x
    sta a:.loword(controllerConfigEdit),x

; Mirrors the option picture: swaps 3 tilemap words between offsets $6C and $B0, flipping them.
ControllerEdit_SwapOptionTiles:
    .i16
    ldx #$006C
    ldy #$00B0
    rep #$20
    .a16
    lda #$0003
    sta a:.loword(ram_7EA171)
@loc_C76F82:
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
    dec a:.loword(ram_7EA171)
    bne @loc_C76F82
    sep #$20
    .a8
    lda #$02
    tsb a:.loword(menuFlags)
    rtl

; Stores the working configs (7E:A22F-A231) into controllerConfig and controllerConfigCopy. JSL.
Menu_StoreControllerConfig:
    .i16
    ldx #$0003
@loc_C76FAA:
    lda a:.loword(windowPreviewColour+1),x
    sta z:mapEntityMode,x
    sta f:gold+2,x
    dex
    bne @loc_C76FAA
    rtl

; Restores controllerConfig from the original copy (7E:A237-A239), then backs it up again.
Menu_RevertControllerConfig:
    .i16
    ldx #$0003
@loc_C76FBA:
    lda a:.loword(controllerConfigSaved-1),x
    sta z:controllerConfig-1,x
    dex
    bne @loc_C76FBA

; Backs up controllerConfig to 7E:A22F and 7E:A237 and keeps only its option bits while the
; menu runs (default button layout). JSL.
Menu_BackupControllerConfig:
    .i16
    ldx #$0003
@loc_C76FC5:
    lda z:controllerConfig-1,x
    sta a:.loword(controllerConfigEdit-1),x
    sta a:.loword(controllerConfigSaved-1),x
    .a8
    and #$03
    sta z:controllerConfig-1,x
    dex
    bne @loc_C76FC5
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

; Ends the icon list with $FF and loads the icon graphics to VRAM $4300 (C0:6409).
LevelsPage_FinishSprites:
    .a8
    lda #$FF
    ldx a:.loword(ram_7EA178)
    sta f:ram_7E0000,x
    .i16
    ldx #$4300
    jsl Icons_UploadListEntry
    rts

; Starts the icon column at row 4, column 1; icon list pointer from C0:640C; tiles $3030.
LevelsPage_InitSprites:
    .a8
    lda #$04
    sta a:.loword(nameEntryCursor)
    lda #$01
    sta a:.loword(ram_7EA15A)
    lda #$00
    sta a:.loword(ram_7EA15B)
    stz a:.loword(ram_7EA185)
    stz a:.loword(ram_7EA184)
    rep #$20
    .a16
    lda f:data_C0640C
    sta a:.loword(ram_7EA178)
    sep #$20
    .a8
    .i16
    ldx #$3030
    stx a:.loword(ram_7EA1C7)
    rts

; For each owned weapon type: icon number C0:6426(type) + 8 into the list, sprite.
WeaponLevels_PutIcons:
    .i16
    ldx #$0008
    ldy #$0000
@loc_C7706D:
    lda a:.loword(weaponGrades),y
    inc a
    beq @loc_C7708A
    jsl Inventory_GetWeaponIdEntry
    clc
    .a8
    adc #$08
    phx
    ldx a:.loword(ram_7EA178)
    sta f:ram_7E0000,x
    inx
    stx a:.loword(ram_7EA178)
    jsr LevelsPage_PutIcon
    plx
@loc_C7708A:
    jsr LevelsPage_NextIconPosition
    iny
    dex
    bne @loc_C7706D
    rts

; For each spirit with a known spell: icon number = spirit into the list, sprite.
MagicLevels_PutIcons:
    stz a:.loword(uiLoopCount)
    .i16
    ldy #$0008
@loc_C77098:
    jsr MagicLevels_GetKnownSpells
    .a8
    and #$3F
    beq @loc_C770B0
    lda a:.loword(uiLoopCount)
    ldx a:.loword(ram_7EA178)
    sta f:ram_7E0000,x
    inx
    stx a:.loword(ram_7EA178)
    jsr LevelsPage_PutIcon
@loc_C770B0:
    jsr LevelsPage_NextIconPosition
    inc a:.loword(uiLoopCount)
    dey
    bne @loc_C77098
    rts

; Next icon position: column $11, or 1 for every second icon (then row + 4).
LevelsPage_NextIconPosition:
    .a8
    lda #$11
    sta a:.loword(ram_7EA15A)
    lda a:.loword(ram_7EA185)
    bit #$01
    beq @loc_C770D5
    lda #$01
    sta a:.loword(ram_7EA15A)
    lda a:.loword(nameEntryCursor)
    inc a
    inc a
    inc a
    inc a
    sta a:.loword(nameEntryCursor)
@loc_C770D5:
    inc a:.loword(ram_7EA185)
    rts

; Puts the next icon sprite (OAM entry 7E:A15B) with tile 7E:A1C7 (+2 per icon) and a palette
; that changes every three icons.
LevelsPage_PutIcon:
    lda a:.loword(ram_7EA184)
    sta f:WRDIVL
    .a8
    lda #$00
    sta f:WRDIVH
    xba
    lda #$03
    sta f:WRDIVB
    lda a:.loword(ram_7EA15B)
    asl a
    asl a
    tax
    lda a:.loword(ram_7EA15A)
    asl a
    asl a
    asl a
    sta a:.loword(menuOam),x
    inx
    lda a:.loword(nameEntryCursor)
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
    ora a:.loword(ram_7EA1C7)
    sta a:.loword(menuOam),x
    inc a:.loword(ram_7EA1C7)
    inc a:.loword(ram_7EA1C7)
    inx
    inx
    sep #$20
    .a8
    inc a:.loword(ram_7EA184)
    inc a:.loword(ram_7EA15B)
    rts
