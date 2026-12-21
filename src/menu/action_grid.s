; menu/action_grid.s
; C7:6BE3-C7:6DAB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export ActionGrid_Init, ActionGrid_PlaceLevelCursor, ActionGrid_Apply
.export ActionGrid_PlaceCharacterSprite, Menu_PutSprite16x16, ActionGrid_DrawCaptionNormal
.export ActionGrid_DrawCaptionEdit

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
    lda #MENU_EDITING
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
; weapon type; cells from tile $2180 down from offset $1BA. menuItemCount and uiLoopCount are
; stored as words. Returns with A 16-bit (no sep).
ActionGrid_DrawLevelBar:
    jsr ActionGrid_GetWeaponType
    .i16
    ldx #$0000
    jsr WeaponLevels_PutLevel
    rep #$20
    .a16
    lda a:.loword(levelBarDigit)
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
    sta a:.loword(cellBehaviourBits)
    lda a:.loword(aiBehaviour),y
    and #$80
    ora a:.loword(cellBehaviourBits)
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
    adc #.loword(actors)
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
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),y
    iny
    lda a:.loword(menuSpriteRow)
    asl a
    asl a
    asl a
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),y
    iny
    lda f:^Menu_SpriteTiles << 16,x
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),y
    iny
    inx
    lda f:^Menu_SpriteTiles << 16,x
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),y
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
    sta a:.loword(tileColumnsLeft)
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
    dec a:.loword(tileColumnsLeft)
    bne @putCell
    stz a:.loword(menuTilemap),x
    stz a:.loword(menuTilemap+64),x
    sep #$20
    .a8
    lda #MENU_UPLOAD_TILEMAP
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
