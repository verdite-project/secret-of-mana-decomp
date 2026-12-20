; ui/ui_c75000.s
; C7:5000-C7:5FFD
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export NameEntry_Init, NameEntry_DrawCursor, NameEntry_StoreName, NameEntry_GetCharUnderCursor
.export NameEntry_ErasePickedChar, NameEntry_PutPickedChar, NameEntry_CheckDuplicate
.export Menu_DrawArgumentCharacter, FileMenu_Init, SaveMenu_Init, FileSubmenu_Init, SaveConfirm_Init
.export MenuText_PutTwoSpaces, MenuText_PutSpace, MenuText_EndRow, MenuText_PutDecimal
.export Gold_ToDecimal, Save_LoadSlot, Save_WriteSlot, Menu_UnhighlightItem, Menu_HighlightItem
.export Menu_LoadHighlightColours, FileMenu_DrawSlotList, MenuText_PutColumn
.export MenuText_PutThreeDigits, MenuText_PutNumber, Menu_FormatNumber, MenuText_RenderFar
.export MenuText_Render, Menu_LoadCharacterSprites, Status_DrawCharacter0Sprite
.export Status_DrawCharacter1Sprite, Status_DrawCharacter2Sprite, FileMenu_StartOrContinue

; Set-up of the naming screen (menu state 3, Menu_StateInits): picks the menu controller,
; help text 3, draws the screen, loads the character sprites, draws the picture of the
; character being named (menuArgument), puts the bracket cursor at x $13, y $60 and
; starts the name at tile row 3, column $12, with nameLength = 0. JSL.
NameEntry_Init:
    jsr Menu_SelectActiveController
    .a8
    lda #$03
    sta a:.loword(menuHelpText)
    jsl Menu_DrawScreenFar
    jsr Menu_LoadCharacterSprites
    jsl Menu_HideAllSpritesFar
    jsl Menu_DrawArgumentCharacter
    .i16
    ldx #$6013
    stx a:.loword(menuSpriteX)
    jsl NameEntry_DrawCursor
    jsl Menu_UploadOamFar
    jsl Menu_ClearTimersFar
    lda #$12
    sta a:.loword(tileColumn)
    stz a:.loword(ram_7EA158)
    lda #$03
    sta a:.loword(tileRow)
    stz a:.loword(fileListSlot)
    stz a:.loword(nameLength)
    rtl

; Draws the naming cursor: four OAM entries (tile $21, flipped four ways) at the corners of
; the box whose top left is (menuSpriteX, menuSpriteY), 14 pixels wide and 8 high; requests
; the OAM upload (menuFlags bit 2). JSL (also from the action grid). X = 16-bit.
NameEntry_DrawCursor:
    ldy a:.loword(menuSpriteX)
    sty a:.loword(uiScratch)
    .i16
    ldx #$0000
    ldy #$B021
    jsr Menu_PutOamEntry
    lda a:.loword(uiScratch)
    clc
    .a8
    adc #$0E
    sta a:.loword(uiScratch)
    ldy #$F021
    jsr Menu_PutOamEntry
    lda a:.loword(uiScratch+1)
    clc
    adc #$08
    sta a:.loword(uiScratch+1)
    ldy #$7021
    jsr Menu_PutOamEntry
    lda a:.loword(uiScratch)
    sec
    sbc #$0E
    sta a:.loword(uiScratch)
    ldy #$3021
    jsr Menu_PutOamEntry
    lda #$04
    tsb a:.loword(menuFlags)
    rtl

; Stores the entered name: clears the 12-byte record of character menuArgument in
; characterNames, converts each of the nameLength tiles of the name row (menuTilemap +
; $D2) back to a text code through the table at Text_MenuLabels+415, and calls
; Stub_Character_Init with X = menuArgument * $200. JSL.
NameEntry_StoreName:
    lda a:.loword(nameLength)
    pha
    rep #$20
    .a16
    lda a:.loword(menuArgument)
    asl a
    asl a
    sta a:.loword(uiScratch)
    asl a
    clc
    adc a:.loword(uiScratch)
    tax
    phx
    sep #$20
    .a8
    lda #$0C
@clearName:
    stz a:.loword(characterNames),x
    inx
    dec a
    bne @clearName
    stz a:.loword(ram_7EA1CD)
    ply
    rep #$20
    .a16
    .i16
    ldx #$00D2
@nextChar:
    lda a:.loword(menuTilemap),x
    phx
    sec
    sbc #$2058
    lsr a
    tax
    sep #$20
    .a8
    lda f:Text_MenuLabels+415,x
    sta a:.loword(characterNames),y
    rep #$20
    .a16
    iny
    plx
    inx
    inx
    dec a:.loword(nameLength)
    bne @nextChar
    sep #$20
    .a8
    pla
    sta a:.loword(nameLength)
    rep #$20
    .a16
    lda a:.loword(menuArgument)
    and #$00FF
    xba
    asl a
    tax
    sep #$20
    .a8
    php
    jsl Stub_Character_Init
    plp
    rtl

; Reads the character tile under the naming cursor from the letter grid at menuTilemap+582:
; pickedCharTopTile = tile, pickedCharBottomTile = tile + 2. Out: carry set when the cell
; is blank (nothing stored). JSL; returns with A 8-bit.
NameEntry_GetCharUnderCursor:
    .a8
    lda #$00
    xba
    lda a:.loword(menuSpriteY)
    sec
    sbc #$48
    and #$F8
    rep #$20
    .a16
    asl a
    asl a
    asl a
    sta a:.loword(uiScratch)
    lda a:.loword(menuSpriteX)
    and #$00FF
    sec
    sbc #$0010
    and #$00F8
    lsr a
    lsr a
    clc
    adc a:.loword(uiScratch)
    tax
    lda a:.loword(menuTilemap+582),x
    sec
    beq @done
    sta a:.loword(pickedCharTopTile)
    inc a
    inc a
    sta a:.loword(pickedCharBottomTile)
    clc
@done:
    sep #$20
    .a8
    rtl

; Blanks the picked character (pickedCharTopTile/BottomTile = 0) and falls into
; NameEntry_PutPickedChar, which then erases the cell at tileRow/tileColumn. JSL.
NameEntry_ErasePickedChar:
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(pickedCharTopTile)
    sta a:.loword(pickedCharBottomTile)

; Writes pickedCharTopTile and pickedCharBottomTile (row below) into menuTilemap at tileRow
; (64 bytes per row) + tileColumn (read as a word: relies on the byte after it being 0,
; NameEntry_Init clears it) and requests the tilemap upload. JSL.
NameEntry_PutPickedChar:
    rep #$20
    .a16
    lda a:.loword(tileRow)
    and #$00FF
    xba
    lsr a
    lsr a
    clc
    adc a:.loword(tileColumn)
    tax
    lda a:.loword(pickedCharTopTile)
    sta a:.loword(menuTilemap),x
    lda a:.loword(pickedCharBottomTile)
    sta a:.loword(menuTilemap+64),x
    sep #$20
    .a8
    lda #$02
    tsb a:.loword(menuFlags)
    rtl

; Writes one OAM entry at menuOam + X: x = uiScratch, y = uiScratch+1, tile = low byte of Y,
; attributes = high byte of Y. Out: X += 4; Y kept.
Menu_PutOamEntry:
    phy
    lda a:.loword(uiScratch)
    sta a:.loword(menuOam),x
    inx
    lda a:.loword(uiScratch+1)
    sta a:.loword(menuOam),x
    inx
    pla
    sta a:.loword(menuOam),x
    inx
    pla
    sta a:.loword(menuOam),x
    inx
    rts

; Compares the entered name (record menuArgument) with the names of the other two
; characters. Out: uiTemp = 0 when it equals one of them (NameEntry_Finish refuses the
; name then), nonzero otherwise. JSL.
NameEntry_CheckDuplicate:
    .a8
    lda #$03
    sta a:.loword(uiLoopCount)
@nextCharacter:
    lda a:.loword(uiLoopCount)
    dec a
    cmp a:.loword(menuArgument)
    beq @skip
    stz a:.loword(uiTemp)
    jsr NameEntry_CompareNames
    lda a:.loword(uiTemp)
    beq @done
@skip:
    dec a:.loword(uiLoopCount)
    bne @nextCharacter
@done:
    rtl

; Compares the 12-byte name records of characters menuArgument and uiLoopCount - 1; sets
; uiTemp = 1 if any byte differs.
NameEntry_CompareNames:
    rep #$20
    .a16
    lda a:.loword(menuArgument)
    and #$00FF
    asl a
    asl a
    sta a:.loword(uiScratch)
    asl a
    clc
    adc a:.loword(uiScratch)
    tax
    lda a:.loword(uiLoopCount)
    and #$00FF
    dec a
    asl a
    asl a
    sta a:.loword(uiScratch)
    asl a
    clc
    adc a:.loword(uiScratch)
    tay
    sep #$20
    .a8
    lda #$0C
    sta a:.loword(textCharsPlaced)
@nextByte:
    lda a:.loword(characterNames),y
    cmp a:.loword(characterNames),x
    beq @same
    lda #$01
    sta a:.loword(uiTemp)
@same:
    inx
    iny
    dec a:.loword(textCharsPlaced)
    bne @nextByte
    rts

; New-game state: clears Actor bytes $180-$2FF of the three characters, sets their typeId and
; baseType to $80-$82, clears gold and 7E:CC70, menuEntrance = $0075, actionGridCells = 15,
; controllerConfig = 0. Sets DB = $7E itself.
NewGame_InitState:
    phb
    .a8
    lda #$7E
    pha
    plb
    .i16
    ldx #$0000
    ldy #$0180
@clearStats:
    stz a:.loword(actors+$180),x
    stz a:.loword(actors+$380),x
    stz a:.loword(actors+$580),x
    inx
    dey
    bne @clearStats
    lda #$80
    sta a:.loword(actors)+Actor::typeId
    sta a:.loword(actors)+Actor::baseType
    inc a
    sta a:.loword(actors)+$200+Actor::typeId
    sta a:.loword(actors)+$200+Actor::baseType
    inc a
    sta a:.loword(actors)+$400+Actor::typeId
    sta a:.loword(actors)+$400+Actor::baseType
    stz a:.loword(gold)
    stz a:.loword(gold+1)
    stz a:.loword(gold+2)
    stz a:.loword(ram_7ECC70)
    lda #$75
    sta a:.loword(menuEntrance)
    stz a:.loword(menuEntrance+1)
    lda #$0F
    sta a:.loword(actionGridCells)
    sta a:.loword(actionGridCells+1)
    sta a:.loword(actionGridCells+2)
    stz z:controllerConfig
    stz z:controllerConfig+1
    stz z:controllerConfig+2
    plb
    rts

; Draws the picture of character menuArgument (Menu_ArgumentCharacterDrawers). JSL; A 8-bit,
; X 16-bit.
Menu_DrawArgumentCharacter:
    .a8
    lda #$00
    xba
    lda a:.loword(menuArgument)
    asl a
    tax
    jsr (.loword(Menu_ArgumentCharacterDrawers),x)
    rtl

; Picture drawers for characters 0-2 (Menu_DrawArgumentCharacter).
Menu_ArgumentCharacterDrawers:
    .addr .loword(Menu_DrawCharacter0Sprite)
    .addr .loword(Menu_DrawCharacter1Sprite)
    .addr .loword(Menu_DrawCharacter2Sprite)

; Set-up of the file screen (state 0): plays UI sound 8 (song $12), help text 0, draws the
; screen and the highlight colours, checks the save slots; menuCursor = 1 (continue) when a
; slot is usable, otherwise 0 and the last-slot byte in SRAM is cleared. Highlights the
; cursor item with menuState temporarily 6 so that no cursor sound plays. JSL.
FileMenu_Init:
    .a8
    lda #$08
    jsl Ui_PlaySoundEffectFar
    stz a:.loword(menuCharacterController)
    lda #$00
    sta a:.loword(menuHelpText)
    jsl Menu_DrawScreenFar
    jsl Menu_HideAllSpritesFar
    jsl Menu_UploadOamFar
    jsl Menu_LoadHighlightColours
    lda #$00
    sta a:.loword(menuCursor)
    jsr Save_CheckAllSlots
    lda a:.loword(saveSlotStatus)
    inc a
    beq @noSaves
    inc a:.loword(menuCursor)
    bra @drawCursor
@noSaves:
    lda #$00
    sta f:SRAM_LAST_SLOT
@drawCursor:
    lda #MENU_STATE_CONTROLLER
    sta a:.loword(menuState)
    jsl Menu_HighlightItem
    lda #MENU_STATE_FILE_SELECT
    sta a:.loword(menuState)
    jsl Menu_ClearTimersFar
    rtl

; Set-up of the save screen (state 1): picks the menu controller, then continues as
; FileSubmenu_InitBody. JSL.
SaveMenu_Init:
    jsr Menu_SelectActiveController
    bra FileSubmenu_InitBody

; Set-up of file-screen state 2 (the slot list): menuCharacterController = 0, then the body:
; no help text, menuModeFlags bit 1, draws the screen (FileMenu_DrawSlotList through
; Menu_DrawScreen), highlight colours, menuCursor = the last slot used (SRAM_LAST_SLOT,
; 0 if invalid), highlights it. JSL.
FileSubmenu_Init:
    stz a:.loword(menuCharacterController)

; Body shared with SaveMenu_Init.
FileSubmenu_InitBody:
    .a8
    lda #$FF
    sta a:.loword(menuHelpText)
    lda #$02
    tsb a:.loword(menuModeFlags)
    jsl Menu_DrawScreenFar
    jsl Menu_HideAllSpritesFar
    jsl Menu_UploadOamFar
    jsl Menu_LoadHighlightColours
    lda f:SRAM_LAST_SLOT
    cmp #SAVE_SLOT_COUNT
    bcc @storeSlot
    lda #$00
@storeSlot:
    sta f:SRAM_LAST_SLOT
    sta a:.loword(menuCursor)
    jsl Menu_HighlightItem
    jsl Menu_ClearTimersFar
    rtl

; Set-up of the save confirmation (state 10): picks the menu controller, help text 1, draws the
; screen, maps the text area, loads the character sprites, fileListSlot = menuCursor; draws a
; line per character and, for a usable slot, the summary (location, gold, save count, flag
; count) and the pictures of the characters saved in the slot being overwritten. JSL.
SaveConfirm_Init:
    jsr Menu_SelectActiveController
    .a8
    lda #$01
    sta a:.loword(menuHelpText)
    jsl Menu_DrawScreenFar
    jsr SaveConfirm_MapTextArea
    jsr Menu_LoadCharacterSprites
    lda a:.loword(saveSlotStatus)
    sta a:.loword(saveSlotBits)
    lda a:.loword(menuCursor)
    sta a:.loword(fileListSlot)
    beq @drawLines
@shiftStatus:
    lsr a:.loword(saveSlotBits)
    lsr a:.loword(saveSlotBits)
    dec a
    bne @shiftStatus
@drawLines:
    lda #$00
    sta a:.loword(savedCharIndex)
    .i16
    ldx #$0000
@nextCharacter:
    jsr SaveConfirm_PutCharacterLine
    inc a:.loword(savedCharIndex)
    lda #$03
    cmp a:.loword(savedCharIndex)
    bne @nextCharacter
    jsr SaveConfirm_RenderCharacterLines
    lda a:.loword(saveSlotBits)
    and #$03
    cmp #$03
    beq @drawSprites
    jsr SaveConfirm_DrawSummary
@drawSprites:
    jsl Menu_HideAllSpritesFar
    jsr SaveConfirm_DrawCharacterSprites
    jsl Menu_UploadOamFar
    jsl Menu_ClearTimersFar
    rtl

; Builds the text line of saved character savedCharIndex (0-2) of slot fileListSlot at X:
; when the character is present (SaveSlot::actorHead0 byte 0 = 1) and the slot usable:
; name, level, HP line and MP line (MenuText_PutSavedMpLine leaves it empty for character
; 0); otherwise three empty rows. In/out: X = buffer offset.
SaveConfirm_PutCharacterLine:
    phx
    rep #$20
    .a16
    jsr Save_GetListSlotOffset
    stx a:.loword(uiTemp)
    lda a:.loword(savedCharIndex)
    and #$00FF
    asl a
    sta a:.loword(uiScratch)
    asl a
    clc
    adc a:.loword(uiScratch)
    clc
    adc a:.loword(uiTemp)
    tax
    sep #$20
    .a8
    lda f:SRAM_SLOTS+SaveSlot::actorHead0,x
    plx
    cmp #$01
    bne @emptyLine
    lda a:.loword(saveSlotBits)
    and #$03
    cmp #$03
    beq @emptyLine
    jsr MenuText_PutSavedName
    lda #$07
    jsr MenuText_PutColumn
    jsr MenuText_PutSavedLevel
    jsr MenuText_EndRow
    jsr MenuText_PutTwoSpaces
    jsr MenuText_PutSavedHpLine
    jsr MenuText_EndRow
    jsr MenuText_PutTwoSpaces
    jsr MenuText_PutSavedMpLine
    jsr MenuText_EndRow
    bra @done
@emptyLine:
    jsr MenuText_EndRow
    jsr MenuText_EndRow
    jsr MenuText_EndRow
@done:
    rts

; Renders the 9 rows of character lines to VRAM $70C0 ($180 words per row).
SaveConfirm_RenderCharacterLines:
    phx
    .i16
    ldx #$70C0
    stx a:.loword(textVramAddr)
    ldx #$0300
    stx a:.loword(uiDmaSize)
    ldx #$0180
    stx a:.loword(textRowVramStep)
    .a8
    lda #$09
    sta a:.loword(uiTemp)
    plx
    jsr MenuText_Render
    rts

; Appends two spaces ($80) to the menu text at X (falls into MenuText_PutSpace).
MenuText_PutTwoSpaces:
    jsr MenuText_PutSpace

; Appends a space ($80) to the menu text at X.
MenuText_PutSpace:
    .a8
    lda #$80
    bra MenuText_PutByte

; Appends $7F (end of row) to the menu text at X.
MenuText_EndRow:
    .a8
    lda #$7F

; Appends A to the menu text at X (X += 1).
MenuText_PutByte:
    sta a:.loword(menuTextBuffer),x
    inx
    rts

; Appends the saved name (up to 12 bytes, ends at 0) of character savedCharIndex of slot
; fileListSlot.
MenuText_PutSavedName:
    txy
    rep #$20
    .a16
    jsr Save_GetListSlotOffset
    stx a:.loword(uiTemp)
    lda a:.loword(savedCharIndex)
    and #$00FF
    asl a
    asl a
    sta a:.loword(uiScratch)
    asl a
    clc
    adc a:.loword(uiScratch)
    clc
    adc a:.loword(uiTemp)
    tax
    sep #$20
    .a8
    lda #$0C
@nextChar:
    xba
    lda f:SRAM_SLOTS+SaveSlot::gameState,x
    sta a:.loword(menuTextBuffer),y
    beq @done
    inx
    iny
    xba
    dec a
    bne @nextChar
@done:
    tyx
    rts

; Appends the level mark ($A6), a space and the 2-digit saved level of character
; savedCharIndex.
MenuText_PutSavedLevel:
    .a8
    lda #$A6
    sta a:.loword(menuTextBuffer),x
    inx
    jsr MenuText_PutTwoSpaces
    dex
    jsr MenuText_PutSavedLevelValue
    rts

; Appends "HP" ($A2 $AA), column 12 and the saved HP / max HP of character savedCharIndex.
MenuText_PutSavedHpLine:
    .a8
    lda #$A2
    sta a:.loword(menuTextBuffer),x
    inx
    lda #$AA
    sta a:.loword(menuTextBuffer),x
    inx
    lda #$06
    jsr MenuText_PutColumn
    jsr MenuText_PutSavedHp
    rts

; For characters 1 and 2 (savedCharIndex not 0): appends "MP" ($A7 $AA), column 12, a space
; and the saved MP / max MP.
MenuText_PutSavedMpLine:
    lda a:.loword(savedCharIndex)
    beq @done
    .a8
    lda #$A7
    sta a:.loword(menuTextBuffer),x
    inx
    lda #$AA
    sta a:.loword(menuTextBuffer),x
    inx
    lda #$06
    jsr MenuText_PutColumn
    jsr MenuText_PutSpace
    jsr MenuText_PutSavedMp
@done:
    rts

; Appends the saved MP, "/" ($C1), a space and the saved max MP (2 digits each).
MenuText_PutSavedMp:
    jsr Save_GetSavedMp
    jsr MenuText_PutNumber
    .a8
    lda #$C1
    sta a:.loword(menuTextBuffer),x
    inx
    jsr MenuText_PutSpace
    jsr Save_GetSavedMpMax
    jsr MenuText_PutNumber
    rts

; Builds and renders the four summary fields of slot fileListSlot through
; SaveConfirm_FieldBuilders, each to its own VRAM address and size.
SaveConfirm_DrawSummary:
    .i16
    ldx #$0000
    ldy #$0008
    .a8
    lda #$7F
@clearBuffer:
    sta a:.loword(menuTextBuffer),x
    inx
    dey
    bne @clearBuffer
    stz a:.loword(summaryField)
    stz a:.loword(summaryField+1)
@nextField:
    ldx a:.loword(summaryField)
    phx
    jsr (.loword(SaveConfirm_FieldBuilders),x)
    txy
    plx
    rep #$20
    .a16
    lda f:SaveConfirm_FieldVramAddresses,x
    sta a:.loword(textVramAddr)
    lda f:SaveConfirm_FieldSizes,x
    sta a:.loword(uiDmaSize)
    tyx
    sep #$20
    .a8
    lda #$01
    sta a:.loword(uiTemp)
    jsr MenuText_Render
    lda a:.loword(summaryField)
    inc a
    inc a
    sta a:.loword(summaryField)
    cmp #$08
    bne @nextField
    rts

; Summary field: the number of event flags $90-$97 equal to 1 in the slot, as one digit.
SaveConfirm_PutFlagCount:
    .i16
    ldx #$0000
    jsr Save_CountSavedFlags
    tya
    clc
    .a8
    adc #$B5
    sta a:.loword(menuTextBuffer),x
    inx
    rts

; Summary field: the slot's gold (gameState offset $6A, 3 bytes) as 7 digits right aligned
; after 8 spaces, then $A1.
SaveConfirm_PutGold:
    rep #$20
    .a16
    jsr Save_GetListSlotOffset
    txa
    clc
    adc #$006D
    tax
    sep #$20
    .a8
    .i16
    ldy #$0000
    lda #$04
@copyGold:
    xba
    lda f:SRAM_SLOTS,x
    sta a:.loword(menuDigits),y
    inx
    iny
    xba
    dec a
    bne @copyGold
    jsl Gold_ToDecimal
    ldx #$0000
    ldy #$0008
    lda #$80
@pad:
    sta a:.loword(menuTextBuffer),x
    inx
    dey
    bne @pad
    jsr MenuText_PutDecimal
    lda #$A1
    sta a:.loword(menuTextBuffer),x
    inx
    rts

; Appends the 7 digits at menuDigits with leading zeros as spaces (the last digit always).
MenuText_PutDecimal:
    .i16
    ldy #$0000
    .a8
    lda #$06
@skipZero:
    xba
    lda a:.loword(menuDigits),y
    iny
    cmp #$00
    bne @firstDigit
    jsr MenuText_PutSpace
    xba
    dec a
    bne @skipZero
    iny
    xba
@firstDigit:
    xba
    dey
    inc a
@nextDigit:
    xba
    lda a:.loword(menuDigits),y
    iny
    clc
    adc #$B5
    sta a:.loword(menuTextBuffer),x
    inx
    xba
    dec a
    bne @nextDigit
    rts

; Converts the 24-bit number at menuDigits to 7 decimal digits (one per byte, most
; significant first) in place, by doubling a BCD accumulator at goldBcd in decimal mode for
; each of the 24 bits; the first byte is the whole top BCD byte, so only numbers below
; 10,000,000 come out as digits. Clobbers uiLoopCount (0). JSL (also from
; Text_BuildGoldString in the dialogue engine). X, Y 16-bit.
Gold_ToDecimal:
    .i16
    ldy #$0000
    .a8
    lda #$04
@clearBcd:
    xba
    lda #$00
    sta a:.loword(goldBcd),y
    iny
    xba
    dec a
    bne @clearBcd
    ldy #$0018
    sta a:.loword(uiLoopCount)
    sed
@nextBit:
    lda #$04
    ldx #$0000
    clc
@doubleBcd:
    xba
    lda a:.loword(goldBcd),x
    adc a:.loword(goldBcd),x
    sta a:.loword(goldBcd),x
    inx
    xba
    dec a
    bne @doubleBcd
    asl a:.loword(menuDigits)
    rol a:.loword(menuDigits+1)
    rol a:.loword(menuDigits+2)
    lda #$00
    adc a:.loword(goldBcd)
    sta a:.loword(goldBcd)
    dey
    bne @nextBit
    cld
    ldx #$0001
    ldy #$0003
    lda a:.loword(goldBcd+3)
    sta a:.loword(menuDigits)
@unpack:
    lda a:.loword(goldBcd-1),y
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:.loword(menuDigits),x
    inx
    pla
    and #$0F
    sta a:.loword(menuDigits),x
    inx
    dey
    bne @unpack
    rtl

; Maps the 12 x 9 text area of the save confirmation in menuTilemap (offset $8E) to
; consecutive 16x16 text tiles from $2218, and uploads the tilemap.
SaveConfirm_MapTextArea:
    .i16
    ldx #$008E
    rep #$20
    .a16
    lda #$0009
    sta a:.loword(uiTemp)
    ldy #$2218
@nextRow:
    lda #$000C
    sta a:.loword(uiScratch)
    tya
    phx
@nextCell:
    sta a:.loword(menuTilemap),x
    inc a
    inc a
    sta a:.loword(menuTilemap+64),x
    inc a
    inc a
    inx
    inx
    dec a:.loword(uiScratch)
    bne @nextCell
    tay
    pla
    clc
    adc #$0080
    tax
    tya
    dec a:.loword(uiTemp)
    bne @nextRow
    sep #$20
    .a8
    jsl Menu_UploadTilemapFar
    rts

; Loads save slot menuCursor (from its backup copy if the primary is bad): writes the slot
; number to SRAM_LAST_SLOT; if the slot is unusable (menuModeFlags bit 2 from
; Save_LocateCursorSlot) returns; otherwise copies every SaveSlot block back to RAM, calls
; Stub_Party_ResetCombatState with X = slot offset + 1, sets mapHeaderByte4 = $FE and
; loadedSaveChecksum. JSL (FileSubmenu_Confirm).
Save_LoadSlot:
    lda a:.loword(menuCursor)
    sta f:SRAM_LAST_SLOT
    jsr Save_LocateCursorSlot
    lda a:.loword(menuModeFlags)
    .a8
    bit #$04
    bne @done
    inx
    phx
    inx
    inx
    .i16
    ldy #$CC00
    jsr Save_ReadBlock
    ldy #$CF00
    jsr Save_ReadPackedFlags
    ldy #$E180
    jsr Save_ReadBlock
    ldy #$E380
    jsr Save_ReadBlock
    ldy #$E580
    jsr Save_ReadBlock
    jsr Save_ReadActorHeads
    jsr Save_ReadControllerConfig
    jsr Save_ReadControllerMask
    jsr Save_ReadWindowColours
    jsr Save_ReadEntrance
    jsr Save_ReadWindowPatterns
    jsr Save_ReadActionGridCells
    jsr Save_ReadReturnDoor
    plx
    phx
    jsl Stub_Party_ResetCombatState
    lda #$FE
    sta f:mapHeaderByte4
    plx
    jsr Save_ReadChecksum
@done:
    rtl

; Writes the game to save slot menuCursor, both copies: every SaveSlot block, the save
; counters, returnDoor, then the markers and the checksum (Save_SealSlot). JSL
; (SaveMenu_ConfirmSave).
Save_WriteSlot:
    jsr Save_GetCursorSlotOffset
    phx
    inx
    inx
    inx
    .i16
    ldy #$CC00
    jsr Save_WriteBlock
    ldy #$CF00
    jsr Save_WritePackedFlags
    ldy #$E180
    jsr Save_WriteBlock
    ldy #$E380
    jsr Save_WriteBlock
    ldy #$E580
    jsr Save_WriteBlock
    jsr Save_WriteActorHeads
    jsr Save_WriteControllerConfig
    jsr Save_WriteControllerMask
    jsr Save_WriteWindowColours
    jsr Save_WriteEntrance
    jsr Save_WriteWindowPatterns
    jsr Save_UpdateCounters
    jsr Save_WriteReturnDoor
    plx
    jsr Save_SealSlot
    rtl

; Save counters: saveCount and latestSaveCount of slot menuCursor = latestSaveCount of the
; first usable slot + 1 (Save_FindLatestCounter; 100 wraps to 1), then that value goes into
; every usable slot (Save_StoreLatestCounter). menuCursor is preserved. Out: X = slot offset.
Save_UpdateCounters:
    lda a:.loword(menuCursor)
    sta a:.loword(uiTemp2)
    jsr Save_FindLatestCounter
    lda a:.loword(uiLoopCount)
    inc a
    .a8
    cmp #$64
    bcc @store
    lda #$01
@store:
    sta a:.loword(uiLoopCount)
    pha
    lda a:.loword(uiTemp2)
    sta a:.loword(menuCursor)
    jsr Save_GetCursorSlotOffset
    pla
    sta f:SRAM_SLOTS+SaveSlot::saveCount,x
    sta f:SRAM_SLOTS_BACKUP+SaveSlot::saveCount,x
    sta f:SRAM_SLOTS+SaveSlot::latestSaveCount,x
    sta f:SRAM_SLOTS_BACKUP+SaveSlot::latestSaveCount,x
    jsr Save_StoreLatestCounter
    lda a:.loword(uiTemp2)
    sta a:.loword(menuCursor)
    rts

; Writes uiLoopCount into latestSaveCount of every usable slot (both copies) and reseals it;
; clears menuModeFlags bit 2, leaves menuCursor = 4. X preserved.
Save_StoreLatestCounter:
    phx
    .i16
    ldy #$0004
    stz a:.loword(menuCursor)
@nextSlot:
    jsr Save_LocateCursorSlot
    .a8
    lda #$04
    bit a:.loword(menuModeFlags)
    bne @skip
    jsr Save_GetCursorSlotOffset
    lda a:.loword(uiLoopCount)
    sta f:SRAM_SLOTS+SaveSlot::latestSaveCount,x
    sta f:SRAM_SLOTS_BACKUP+SaveSlot::latestSaveCount,x
    jsr Save_SealSlot
@skip:
    lda #$04
    trb a:.loword(menuModeFlags)
    inc a:.loword(menuCursor)
    dey
    bne @nextSlot
    plx
    rts

; Out: uiLoopCount = latestSaveCount of the first usable slot (0 when none), X = its
; offset; menuCursor = that slot (4 when none).
Save_FindLatestCounter:
    stz a:.loword(menuCursor)
@nextSlot:
    jsr Save_LocateCursorSlot
    .a8
    lda #$04
    bit a:.loword(menuModeFlags)
    beq @found
    trb a:.loword(menuModeFlags)
    lda a:.loword(menuCursor)
    inc a
    sta a:.loword(menuCursor)
    cmp #$04
    bne @nextSlot
    lda #$00
    bra @store
@found:
    lda f:SRAM_SLOTS+SaveSlot::latestSaveCount,x
@store:
    sta a:.loword(uiLoopCount)
    rts

; Seals the slot at X (both copies): head and tail markers, checksum of the primary copy.
Save_SealSlot:
    .a8
    lda #SAVE_HEAD_MARKER
    sta f:SRAM_SLOTS+SaveSlot::headMarker,x
    sta f:SRAM_SLOTS_BACKUP+SaveSlot::headMarker,x
    lda #SAVE_TAIL_MARKER
    sta f:SRAM_SLOTS+SaveSlot::tailMarker,x
    sta f:SRAM_SLOTS_BACKUP+SaveSlot::tailMarker,x
    jsr Save_ComputeChecksum
    rep #$20
    .a16
    lda a:.loword(uiScratch)
    sta f:SRAM_SLOTS+SaveSlot::checksum,x
    sta f:SRAM_SLOTS_BACKUP+SaveSlot::checksum,x
    sep #$20
    .a8
    rts

; Writes returnDoor to savedReturnDoor of the slot at X (both copies).
Save_WriteReturnDoor:
    rep #$20
    .a16
    lda f:returnDoor
    sta f:SRAM_SLOTS+SaveSlot::savedReturnDoor,x
    sta f:SRAM_SLOTS_BACKUP+SaveSlot::savedReturnDoor,x
    sep #$20
    .a8
    rts

; Copies 128 bytes from 7E:Y to the slot at X (both copies). Out: X, Y advanced.
Save_WriteBlock:
    .a8
    lda #$80
@copyByte:
    xba
    lda a:$0000,y
    sta f:SRAM_SLOTS,x
    sta f:SRAM_SLOTS_BACKUP,x
    inx
    iny
    xba
    dec a
    bne @copyByte
    rts

; Packs the 256 event flags at Y (low nibbles) into 128 bytes at the slot (both copies).
Save_WritePackedFlags:
    .a8
    lda #$80
    sta a:.loword(uiLoopCount)
@packPair:
    lda a:$0000,y
    asl a
    asl a
    asl a
    asl a
    sta a:.loword(uiOrBits)
    lda a:$0001,y
    and #$0F
    ora a:.loword(uiOrBits)
    sta f:SRAM_SLOTS,x
    sta f:SRAM_SLOTS_BACKUP,x
    iny
    iny
    inx
    dec a:.loword(uiLoopCount)
    bne @packPair
    rts

; Copies Actor bytes 0-5 of the three characters to the slot.
Save_WriteActorHeads:
    .i16
    ldy #$E000
    jsr Save_WriteActorHead
    ldy #$E200
    jsr Save_WriteActorHead
    ldy #$E400
    jsr Save_WriteActorHead
    rts

; Copies controllerConfig (3 bytes) to the slot. Sets DB = 0 for the copy.
Save_WriteControllerConfig:
    phb
    .a8
    lda #$00
    pha
    plb
    lda #$03
    .i16
    ldy #$0000
@copyByte:
    xba
    lda a:controllerConfig,y
    sta f:SRAM_SLOTS,x
    sta f:SRAM_SLOTS_BACKUP,x
    inx
    iny
    xba
    dec a
    bne @copyByte
    plb
    rts

; Writes one byte to the slot: the low nibble of the first controllerCharMask byte (controllers
; 0-2) whose bit 7 is set, or 1 when none is. Save_ReadControllerMask restores it to
; controller 0.
Save_WriteControllerMask:
    lda z:controllerCharMask
    .a8
    bit #$80
    bne @store
    lda z:controllerCharMask+1
    bit #$80
    bne @store
    lda z:controllerCharMask+2
    bit #$80
    bne @store
    lda #$01
@store:
    and #$0F
    sta f:SRAM_SLOTS,x
    sta f:SRAM_SLOTS_BACKUP,x
    inx
    rts

; Copies windowColours and windowStyle (17 bytes) to the slot.
Save_WriteWindowColours:
    .i16
    ldy #$0000
    .a8
    lda #$11
@copyByte:
    xba
    lda a:.loword(windowColours),y
    sta f:SRAM_SLOTS,x
    sta f:SRAM_SLOTS_BACKUP,x
    inx
    iny
    xba
    dec a
    bne @copyByte
    rts

; Copies the 12 bytes from windowPatterns (patterns, actionGridCells and one more) to the slot;
; the last byte is overwritten by saveCount afterwards.
Save_WriteWindowPatterns:
    .i16
    ldy #$0000
    .a8
    lda #$0C
@copyByte:
    xba
    lda a:.loword(windowPatterns),y
    sta f:SRAM_SLOTS,x
    sta f:SRAM_SLOTS_BACKUP,x
    inx
    iny
    xba
    dec a
    bne @copyByte
    rts

; Copies menuEntrance (2 bytes) to the slot.
Save_WriteEntrance:
    rep #$20
    .a16
    lda a:.loword(menuEntrance)
    sta f:SRAM_SLOTS,x
    sta f:SRAM_SLOTS_BACKUP,x
    inx
    inx
    sep #$20
    .a8
    rts

; Copies 6 bytes from 7E:Y to the slot at X (both copies).
Save_WriteActorHead:
    .a8
    lda #$06
@copyByte:
    xba
    lda a:$0000,y
    sta f:SRAM_SLOTS,x
    sta f:SRAM_SLOTS_BACKUP,x
    iny
    inx
    xba
    dec a
    bne @copyByte
    rts

; Out: X = menuCursor * SAVE_SLOT_SIZE (offset of the cursor's slot).
Save_GetCursorSlotOffset:
    rep #$20
    .a16
    lda a:.loword(menuCursor)
    and #$00FF
    xba
    asl a
    asl a
    tax
    sep #$20
    .a8
    rts

; Removes the highlight from item menuCursor: palette bits of its frame (menuFrameList) set to
; 0. JSL from the cursor movers of ui_1.
Menu_UnhighlightItem:
    .a8
    lda #$00
    sta a:.loword(uiOrBits)
    bra Menu_SetItemPalette

; Highlights item menuCursor: the tiles of its frame rectangle (menuFrameList: position, size)
; get palette 6 (Menu_LoadHighlightColours); plays the cursor sound except in state 6;
; requests the tilemap upload. JSL.
Menu_HighlightItem:
    .a8
    lda #$18
    sta a:.loword(uiOrBits)

; Common body: uiOrBits = palette bits ($00 or $18).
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
    ora a:.loword(uiOrBits)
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
    lda #$02
    tsb a:.loword(menuFlags)
    rtl

; Out: X = offset of slot menuCursor, + SAVE_BACKUP_OFFSET when only its backup copy is good;
; menuModeFlags bit 2 set when both copies are bad (empty slot).
Save_LocateCursorSlot:
    lda a:.loword(saveSlotStatus)
    sta a:.loword(saveSlotBits)
    lda a:.loword(menuCursor)
    pha
    rep #$20
    .a16
    and #$00FF
    xba
    asl a
    asl a
    tax
    sep #$20
    .a8
    pla
    beq @checkStatus
@shiftStatus:
    lsr a:.loword(saveSlotBits)
    lsr a:.loword(saveSlotBits)
    dec a
    bne @shiftStatus
@checkStatus:
    lda a:.loword(saveSlotBits)
    bit #$01
    beq @done
    bit #$02
    bne @empty
    rep #$20
    .a16
    txa
    clc
    adc #SAVE_BACKUP_OFFSET
    tax
    sep #$20
    .a8
    bra @done
@empty:
    lda #$04
    tsb a:.loword(menuModeFlags)
@done:
    rts

; Copies 128 bytes from the slot at X to 7E:Y.
Save_ReadBlock:
    .a8
    lda #$80
@copyByte:
    xba
    lda f:SRAM_SLOTS,x
    sta a:$0000,y
    inx
    iny
    xba
    dec a
    bne @copyByte
    rts

; Unpacks 128 slot bytes into 256 event flags at 7E:Y (high nibble first).
Save_ReadPackedFlags:
    .a8
    lda #$80
@unpackByte:
    xba
    lda f:SRAM_SLOTS,x
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:$0000,y
    iny
    pla
    and #$0F
    sta a:$0000,y
    iny
    inx
    xba
    dec a
    bne @unpackByte
    rts

; Copies the three saved Actor heads (6 bytes) back to the actor records.
Save_ReadActorHeads:
    .i16
    ldy #$E000
    .a8
    lda #$03
    sta a:.loword(uiLoopCount)
@nextActor:
    lda #$06
    phy
@copyByte:
    xba
    lda f:SRAM_SLOTS,x
    sta a:$0000,y
    inx
    iny
    xba
    dec a
    bne @copyByte
    rep #$20
    .a16
    pla
    clc
    adc #$0200
    tay
    sep #$20
    .a8
    dec a:.loword(uiLoopCount)
    bne @nextActor
    rts

; Copies the saved controllerConfig back. Sets DB = 0 for the copy.
Save_ReadControllerConfig:
    phb
    .a8
    lda #$00
    pha
    plb
    .i16
    ldy #$0000
    lda #$03
@copyByte:
    xba
    lda f:SRAM_SLOTS,x
    sta a:controllerConfig,y
    inx
    iny
    xba
    dec a
    bne @copyByte
    plb
    rts

; Skips the two save counters and restores returnDoor.
Save_ReadReturnDoor:
    inx
    inx
    rep #$20
    .a16
    lda f:SRAM_SLOTS,x
    sta f:returnDoor
    sep #$20
    .a8
    rts

; Restores controllerCharMask of controller 0 from the slot; controllers 1 and 2 get 0.
Save_ReadControllerMask:
    lda f:SRAM_SLOTS,x
    inx
    sta z:controllerCharMask
    stz z:controllerCharMask+1
    stz z:controllerCharMask+2
    rts

; Restores windowColours and windowStyle.
Save_ReadWindowColours:
    .i16
    ldy #$0000
    .a8
    lda #$11
@copyByte:
    xba
    lda f:SRAM_SLOTS,x
    sta a:.loword(windowColours),y
    inx
    iny
    xba
    dec a
    bne @copyByte
    rts

; Restores the 8 windowPatterns.
Save_ReadWindowPatterns:
    .i16
    ldy #$0000
    .a8
    lda #$08
@copyByte:
    xba
    lda f:SRAM_SLOTS,x
    sta a:.loword(windowPatterns),y
    inx
    iny
    xba
    dec a
    bne @copyByte
    rts

; Restores menuEntrance.
Save_ReadEntrance:
    rep #$20
    .a16
    lda f:SRAM_SLOTS,x
    sta a:.loword(menuEntrance)
    sep #$20
    .a8
    inx
    inx
    rts

; Out: loadedSaveChecksum = the checksum word at X.
Save_ReadChecksum:
    rep #$20
    .a16
    lda f:SRAM_SLOTS,x
    sta a:.loword(loadedSaveChecksum)
    sep #$20
    .a8
    rts

; Restores actionGridCells.
Save_ReadActionGridCells:
    .i16
    ldy #$0000
    .a8
    lda #$03
@copyByte:
    xba
    lda f:SRAM_SLOTS,x
    sta a:.loword(actionGridCells),y
    inx
    iny
    xba
    dec a
    bne @copyByte
    rts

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

; Draws the four save slots of the file screens (called by Menu_DrawScreen): per slot the
; level, the name of character 0 (or the empty-slot word), HP, the location and the save
; count, as two rendered rows. JSL.
FileMenu_DrawSlotList:
    .a8
    lda #$00
    sta a:.loword(windowKind)
    jsr Save_CheckAllSlots
    lda a:.loword(saveSlotStatus)
    sta a:.loword(saveSlotBits)
@nextSlot:
    stz a:.loword(choiceCount)
    jsr FileMenu_PutSlotLevel
    jsr FileMenu_PutSlotName
    jsr MenuText_EndRow
    jsr MenuText_PutTwoSpaces
    jsr MenuText_PutSpace
    stz a:.loword(savedCharIndex)
    jsr MenuText_PutSavedHp
    .i16
    ldy #$0000
    sty a:.loword(textRowVramStep)
    jsr FileMenu_RenderSlotRows
    ldx #$0000
    lda #$05
    jsr MenuText_PutColumn
    jsr FileMenu_PutLocation
    jsr MenuText_EndRow
    lda #$03
    jsr MenuText_PutColumn
    jsr MenuText_PutSpace
    jsr FileMenu_PutSaveCount
    ldy #$02A0
    sty a:.loword(textRowVramStep)
    jsr FileMenu_RenderSlotRows
    lsr a:.loword(saveSlotBits)
    lsr a:.loword(saveSlotBits)
    inc a:.loword(windowKind)
    lda #$04
    cmp a:.loword(windowKind)
    bne @nextSlot
    lda #$02
    trb a:.loword(menuFlags)
    rtl

; Appends the column code $5C with column A * 2 at X.
MenuText_PutColumn:
    asl a
    sta a:.loword(menuTextBuffer+1),x
    .a8
    lda #$5C
    sta a:.loword(menuTextBuffer),x
    inx
    inx
    rts

; For a usable slot: appends the level mark and the level of character 0.
FileMenu_PutSlotLevel:
    .i16
    ldx #$0000
    lda a:.loword(saveSlotBits)
    .a8
    and #$03
    cmp #$03
    beq @done
    jsr FileMenu_PutLevelMark
@done:
    rts

; For a usable slot: saved HP, "/", saved max HP of character savedCharIndex (3 digits
; each).
MenuText_PutSavedHp:
    lda a:.loword(saveSlotBits)
    .a8
    and #$03
    cmp #$03
    beq @done
    jsr Save_GetSavedHp
    jsr Menu_FormatNumber
    jsr MenuText_PutThreeDigits
    lda #$C1
    sta a:.loword(menuTextBuffer),x
    inx
    jsr Save_GetSavedHpMax
    jsr Menu_FormatNumber
    jsr MenuText_PutThreeDigits
@done:
    rts

; Appends the hundreds digit (space when 0) and then the last two digits of the number
; formatted by Menu_FormatNumber.
MenuText_PutThreeDigits:
    lda a:.loword(textNameCopy+8)
    bne @putHundreds
    .a8
    lda #$80
    sta a:.loword(menuTextBuffer),x
    bra @putRest
@putHundreds:
    sta a:.loword(menuTextBuffer),x
@putRest:
    inx
    jsr MenuText_PutTwoDigits
    rts

; For a usable slot: appends the location (SaveConfirm_PutLocation).
FileMenu_PutLocation:
    lda a:.loword(saveSlotBits)
    .a8
    and #$03
    cmp #$03
    beq FileMenu_PutLocationDone

; Appends a space and the location name of slot fileListSlot: index = event flag $FD * 16 +
; flag $FE (from the packed flags), name string through the word table at CA:0B82.
SaveConfirm_PutLocation:
    phx
    rep #$20
    .a16
    jsr Save_GetListSlotOffset
    sep #$20
    .a8
    lda #$00
    xba
    lda f:SRAM_SLOTS+SaveSlot::packedFlags+$7E,x
    and #$0F
    asl a
    asl a
    asl a
    asl a
    sta a:.loword(uiScratch)
    lda f:SRAM_SLOTS+SaveSlot::packedFlags+$7F,x
    and #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc a:.loword(uiScratch)
    asl a
    tay
    plx
    phb
    lda #$CA
    pha
    plb
    rep #$20
    .a16
    lda a:EventScripts_High+2946,y
    tay
    sep #$20
    .a8
    lda #$80
    sta f:menuTextBuffer,x
    inx
@copyName:
    lda a:$0000,y
    beq @restoreBank
    sta f:menuTextBuffer,x
    inx
    iny
    bra @copyName
@restoreBank:
    plb

; Shared return.
FileMenu_PutLocationDone:
    rts

; Summary field: X = 0, then FileMenu_PutSaveCount.
SaveConfirm_PutSaveCount:
    .i16
    ldx #$0000

; For a usable slot: a space and the slot's saveCount (2 digits).
FileMenu_PutSaveCount:
    lda a:.loword(saveSlotBits)
    .a8
    and #$03
    cmp #$03
    beq @done
    phx
    rep #$20
    .a16
    jsr Save_GetListSlotOffset
    lda f:SRAM_SLOTS+SaveSlot::saveCount,x
    and #$007F
    tay
    sep #$20
    .a8
    plx
    jsr MenuText_PutSpace
    jsr MenuText_PutNumber
@done:
    rts

; Column 5 and the saved name of character 0, or the 5-byte empty-slot word at
; Menu_Layouts+795.
FileMenu_PutSlotName:
    .a8
    lda #$05
    jsr MenuText_PutColumn
    lda a:.loword(saveSlotBits)
    and #$03
    cmp #$03
    bne @name
    txy
    .i16
    ldx #$0000
    lda #$05
@emptyWord:
    xba
    lda f:Menu_EmptySlotWord,x
    sta a:.loword(menuTextBuffer),y
    iny
    inx
    xba
    dec a
    bne @emptyWord
    tyx
    bra @done
@name:
    rep #$20
    .a16
    phx
    jsr Save_GetListSlotOffset
    sep #$20
    .a8
    ply
    lda #$0C
@copyName:
    xba
    lda f:SRAM_SLOTS+SaveSlot::gameState,x
    beq @nameEnd
    sta a:.loword(menuTextBuffer),y
    inx
    iny
    xba
    dec a
    bne @copyName
@nameEnd:
    tyx
@done:
    rts

; Appends a space and the level mark, then (falling into MenuText_PutSavedLevelValue) the
; level of character 0 (savedCharIndex = 0).
FileMenu_PutLevelMark:
    jsr MenuText_PutSpace
    .a8
    lda #$A6
    sta a:.loword(menuTextBuffer),x
    stz a:.loword(savedCharIndex)

; Steps over one byte, then appends the 2-digit saved level of character savedCharIndex
; (falls into MenuText_PutNumber).
MenuText_PutSavedLevelValue:
    inx
    jsr Save_GetSavedLevel

; Appends the number Y as two digits (Menu_FormatNumber, then falls into
; MenuText_PutTwoDigits).
MenuText_PutNumber:
    jsr Menu_FormatNumber

; Appends the tens digit (space when 0) and the units digit formatted by Menu_FormatNumber.
MenuText_PutTwoDigits:
    lda a:.loword(textNameCopy+9)
    bne @putTens
    .a8
    lda #$80
    sta a:.loword(menuTextBuffer),x
    bra @putUnits
@putTens:
    sta a:.loword(menuTextBuffer),x
@putUnits:
    inx
    lda a:.loword(textNameCopy+10)
    sta a:.loword(menuTextBuffer),x
    inx
    rts

; Out: Y = number of event flags $90-$97 equal to 1 in slot fileListSlot
; (Save_CountSlotFlags). X preserved.
Save_CountSavedFlags:
    rep #$20
    .a16
    phx
    jsr Save_GetListSlotOffset
    sep #$20
    .a8
    jsl Save_CountSlotFlags
    plx
    rts

; Out: Y = saved level + 1 of character savedCharIndex of slot fileListSlot. X preserved.
Save_GetSavedLevel:
    rep #$20
    .a16
    phx
    jsr Save_GetListSlotOffset
    stx a:.loword(uiTemp)
    lda a:.loword(savedCharIndex)
    and #$00FF
    xba
    lsr a
    clc
    adc a:.loword(uiTemp)
    tax
    lda f:SRAM_SLOTS+SaveSlot::character0+Actor::level-$180,x
    inc a
    and #$00FF
    plx
    tay
    sep #$20
    .a8
    rts

; Out: Y = saved HP of character savedCharIndex of slot fileListSlot. X preserved.
Save_GetSavedHp:
    rep #$20
    .a16
    phx
    jsr Save_GetListSlotOffset
    stx a:.loword(uiTemp)
    lda a:.loword(savedCharIndex)
    and #$00FF
    xba
    lsr a
    clc
    adc a:.loword(uiTemp)
    tax
    lda f:SRAM_SLOTS+SaveSlot::character0+Actor::hp-$180,x
    plx
    tay
    sep #$20
    .a8
    rts

; Out: Y = saved max HP of character savedCharIndex of slot fileListSlot. X preserved.
Save_GetSavedHpMax:
    rep #$20
    .a16
    phx
    jsr Save_GetListSlotOffset
    stx a:.loword(uiTemp)
    lda a:.loword(savedCharIndex)
    and #$00FF
    xba
    lsr a
    clc
    adc a:.loword(uiTemp)
    tax
    lda f:SRAM_SLOTS+SaveSlot::character0+Actor::hpMax-$180,x
    plx
    tay
    sep #$20
    .a8
    rts

; Out: Y = saved MP of character savedCharIndex of slot fileListSlot. X preserved.
Save_GetSavedMp:
    rep #$20
    .a16
    phx
    jsr Save_GetListSlotOffset
    stx a:.loword(uiTemp)
    lda a:.loword(savedCharIndex)
    and #$00FF
    xba
    lsr a
    clc
    adc a:.loword(uiTemp)
    tax
    lda f:SRAM_SLOTS+SaveSlot::character0+Actor::mp-$180,x
    and #$00FF
    plx
    tay
    sep #$20
    .a8
    rts

; Out: Y = saved max MP of character savedCharIndex of slot fileListSlot. X preserved.
Save_GetSavedMpMax:
    rep #$20
    .a16
    phx
    jsr Save_GetListSlotOffset
    stx a:.loword(uiTemp)
    lda a:.loword(savedCharIndex)
    and #$00FF
    xba
    lsr a
    clc
    adc a:.loword(uiTemp)
    tax
    lda f:SRAM_SLOTS+SaveSlot::character0+Actor::mpMax-$180,x
    and #$00FF
    plx
    tay
    sep #$20
    .a8
    rts

; Checks the four save slots: markers, comparison of the two copies, checksums. Out:
; saveSlotStatus (2 bits per slot: bit 0 primary bad, bit 1 backup bad).
Save_CheckAllSlots:
    stz a:.loword(saveSlotStatus)
    stz a:.loword(saveSlotBits)
    jsr Save_CheckMarkers
    jsr Save_CompareCopies
    jsr Save_CheckChecksums
    rts

; Shifts one bit per copy (primary, backup of slots 0-3) into saveSlotBits: 1 = marker bad.
Save_CheckMarkers:
    .a8
    lda #$04
    sta a:.loword(uiLoopCount)
    .i16
    ldx #$0000
@nextSlot:
    phx
    phx
    jsr Save_CheckMarker
    rep #$20
    .a16
    pla
    clc
    adc #SAVE_BACKUP_OFFSET
    tax
    sep #$20
    .a8
    jsr Save_CheckMarker
    rep #$20
    .a16
    pla
    clc
    adc #SAVE_SLOT_SIZE
    tax
    sep #$20
    .a8
    dec a:.loword(uiLoopCount)
    bne @nextSlot
    rts

; Shifts 1 into saveSlotBits when the copy at X lacks the head or tail marker, else 0.
Save_CheckMarker:
    lda f:SRAM_SLOTS+SaveSlot::headMarker,x
    .a8
    cmp #SAVE_HEAD_MARKER
    bne @bad
    lda f:SRAM_SLOTS+SaveSlot::tailMarker,x
    cmp #SAVE_TAIL_MARKER
    beq @good
@bad:
    sec
    ror a:.loword(saveSlotBits)
    bra @done
@good:
    clc
    ror a:.loword(saveSlotBits)
@done:
    rts

; Runs Save_CheckSlotChecksums for the four slots.
Save_CheckChecksums:
    .i16
    ldx #$0000
    .a8
    lda #$04
    sta a:.loword(uiLoopCount)
@nextSlot:
    phx
    jsr Save_CheckSlotChecksums
    rep #$20
    .a16
    pla
    clc
    adc #SAVE_SLOT_SIZE
    tax
    sep #$20
    .a8
    dec a:.loword(uiLoopCount)
    bne @nextSlot
    rts

; For both copies of the slot at X: shifts 1 into saveSlotStatus when its marker is bad or its
; checksum differs, else 0.
Save_CheckSlotChecksums:
    .a8
    lda #$02
@nextCopy:
    pha
    ror a:.loword(saveSlotBits)
    bcs @bad
    jsr Save_ComputeChecksum
    lda a:.loword(uiScratch)
    cmp f:SRAM_SLOTS+SaveSlot::checksum,x
    bne @bad
    lda a:.loword(uiScratch+1)
    cmp f:SRAM_SLOTS+SaveSlot::checksum+1,x
    bne @bad
    clc
    bra @good
@bad:
    sec
    ror a:.loword(saveSlotStatus)
    bra @nextBackup
@good:
    clc
    ror a:.loword(saveSlotStatus)
@nextBackup:
    rep #$20
    .a16
    txa
    clc
    adc #SAVE_BACKUP_OFFSET
    tax
    sep #$20
    .a8
    pla
    dec a
    bne @nextCopy
    rts

; Compares the two copies of each slot byte by byte up to the tail marker and shifts two bits
; per slot into saveSlotStatus (these are shifted out again by Save_CheckChecksums).
; Sets DB = $30 (SRAM); saveSlotBits is preserved.
Save_CompareCopies:
    lda a:.loword(saveSlotBits)
    pha
    phb
    .a8
    lda #$30
    pha
    plb
    .i16
    ldx #$0000
    lda #$04
    sta f:uiLoopCount
@nextSlot:
    phx
    lda f:saveSlotBits
    ror a
    bcs @primaryBad
    ror a
    sta f:saveSlotBits
    bcs @bad
    ldy #SaveSlot::tailMarker
@compare:
    lda a:.loword(SRAM_SLOTS),x
    cmp a:.loword(SRAM_SLOTS_BACKUP),x
    bne @bad
    inx
    dey
    bne @compare
    lda f:saveSlotStatus
    ror a
    ror a
    sta f:saveSlotStatus
    bra @next
@primaryBad:
    ror a
    sta f:saveSlotBits
@bad:
    lda f:saveSlotStatus
    sec
    ror a
    sec
    ror a
    sta f:saveSlotStatus
@next:
    rep #$20
    .a16
    pla
    clc
    adc #SAVE_SLOT_SIZE
    tax
    sep #$20
    .a8
    lda f:uiLoopCount
    dec a
    sta f:uiLoopCount
    bne @nextSlot
    plb
    pla
    sta a:.loword(saveSlotBits)
    rts

; Out: uiScratch = 16-bit sum of the SAVE_CHECKSUM_BYTES bytes from gameState of the slot at
; X. X preserved; uiTemp clobbered.
Save_ComputeChecksum:
    phx
    rep #$20
    .a16
    lda #SAVE_CHECKSUM_BYTES
    sta a:.loword(uiTemp)
    stz a:.loword(uiScratch)
@add:
    lda f:SRAM_SLOTS+SaveSlot::gameState,x
    and #$00FF
    clc
    adc a:.loword(uiScratch)
    sta a:.loword(uiScratch)
    inx
    dec a:.loword(uiTemp)
    bne @add
    sep #$20
    .a8
    plx
    rts

; Out: X = offset of slot fileListSlot, + SAVE_BACKUP_OFFSET when saveSlotBits bit 0 is set.
; Entered with A 16-bit.
Save_GetListSlotOffset:
    lda a:.loword(fileListSlot)
    .a16
    and #$00FF
    xba
    asl a
    asl a
    tax
    lda a:.loword(saveSlotBits)
    lsr a
    bcc @done
    txa
    clc
    adc #SAVE_BACKUP_OFFSET
    tax
@done:
    rts

; Formats Y (0-65535) as decimal digit characters ($B5 + digit) into textNameCopy + 6-10,
; leading positions 0; Y = 0 gives a single "0". Uses the hardware divider (DB = 0).
Menu_FormatNumber:
    phx
    .i16
    ldx #$0000
    .a8
    lda #$0D
@clearDigits:
    stz a:.loword(textNameCopy),x
    inx
    dec a
    bne @clearDigits
    phb
    lda #$00
    pha
    plb
    cpy #$0000
    beq @zero
    ldx #$000B
    lda #$05
@nextDigit:
    xba
    sty a:WRDIVL
    lda #$0A
    sta a:WRDIVB
    dex
    lda #$B5
    cpy #$0000
    beq @done
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    clc
    adc a:RDMPYL
    sta f:textNameCopy,x
    ldy a:RDDIVL
    xba
    dec a
    bne @nextDigit
    bra @done
@zero:
    lda #$B5
    sta f:textNameCopy+10
@done:
    plb
    plx
    rts

; Renders two text rows of the slot being listed (fileListSlot, named windowKind in this
; code) at FileMenu_SlotVramAddresses[slot] + textRowVramStep; leaves textRowVramStep =
; $1C0. In: X = end of the text.
FileMenu_RenderSlotRows:
    rep #$20
    .a16
    phx
    lda a:.loword(windowKind)
    and #$00FF
    asl a
    tax
    lda f:FileMenu_SlotVramAddresses,x
    clc
    adc a:.loword(textRowVramStep)
    sta a:.loword(textVramAddr)
    sep #$20
    .a8
    .i16
    ldx #$0380
    stx a:.loword(uiDmaSize)
    ldx #$01C0
    stx a:.loword(textRowVramStep)
    lda #$02
    sta a:.loword(uiTemp)
    plx
    jsr MenuText_Render
    rts

; Far wrapper of MenuText_Render (Menu_DrawCharacterName). JSL.
MenuText_RenderFar:
    jsr MenuText_Render
    rtl

; Terminates the menu text at X with 0 and renders uiTemp rows of it: points textStreamPtr
; at menuTextBuffer, clears menuModeFlags bit 0 and dialogueFlags, and per row runs
; Menu_RenderTextLine, waits for vblank and uploads the tiles to textVramAddr (advanced by
; textRowVramStep).
MenuText_Render:
    stz a:.loword(menuTextBuffer),x
    .a8
    lda #$7E
    sta f:textStreamPtr+2
    rep #$20
    .a16
    lda #$9C00
    sta f:textStreamPtr
    sep #$20
    .a8
    stz a:.loword(textLineUnused)
    lda #$01
    trb a:.loword(menuModeFlags)
    lda #$00
    sta f:dialogueFlags
@nextRow:
    jsl Menu_RenderTextLineFar
    jsl Ui_WaitForVblankFar
    jsl Menu_UploadTilesFar
    rep #$20
    .a16
    lda a:.loword(textVramAddr)
    clc
    adc a:.loword(textRowVramStep)
    sta a:.loword(textVramAddr)
    sep #$20
    .a8
    dec a:.loword(uiTemp)
    bne @nextRow
    rts

; Picks the first controller (0-2) whose controllerCharMask has bit 7 set (0 if none) as
; menuCharacterController and menuController.
Menu_SelectActiveController:
    .i16
    ldx #$0000
@findController:
    .a8
    lda #$80
    and f:controllerCharMask,x
    bne @store
    inx
    cpx #$0003
    bne @findController
    ldx #$0000
@store:
    txa
    sta a:.loword(menuCharacterController)
    sta f:menuController
    rts

; Loads the menu sprite graphics: $100 bytes each from D5:0000, D5:8000 and D6:0000 to VRAM
; $4300 on; on the status screen also $200 bytes from CC:FE00 and the 128 bytes of
; Pal_MenuCharacters to CGRAM $C0; then 3 palettes to CGRAM $90: colour 0 gets junk ($C8C8,
; transparent anyway), colours 1-15 come from Pal_Sprites+$F00 on (DB = $C8 for that copy).
Menu_LoadCharacterSprites:
    rep #$20
    .a16
    lda #$4300
    sta f:VMADDL
    sep #$20
    .a8
    .i16
    ldx #.loword(Gfx_ObjTiles_ShadowX1)
    stx a:.loword(uiDmaSource)
    ldx #$0100
    stx a:.loword(uiDmaSize)
    lda #^Gfx_ObjTiles_ShadowX1
    jsl Menu_DmaVramFar
    ldx #.loword(Gfx_ObjTiles_ShadowX2)
    stx a:.loword(uiDmaSource)
    lda #^Gfx_ObjTiles_ShadowX2
    jsl Menu_DmaVramFar
    ldx #.loword(Gfx_ObjTiles_ShadowX3)
    stx a:.loword(uiDmaSource)
    lda #^Gfx_ObjTiles_ShadowX3
    jsl Menu_DmaVramFar
    lda a:.loword(menuState)
    cmp #MENU_STATE_STATUS
    bne @loadPalettes
    ldx #$0200
    stx a:.loword(uiDmaSize)
    ldx #.loword(Pal_MenuCharacters+128)
    stx a:.loword(uiDmaSource)
    lda #^(Pal_MenuCharacters+128)
    jsl Menu_DmaVramFar
    lda #$C0
    sta f:CGADD
    ldy #$0080
    ldx #$0000
@copyStatusColour:
    lda f:Pal_MenuCharacters,x
    sta f:CGDATA
    inx
    dey
    bne @copyStatusColour
@loadPalettes:
    lda #$03
    sta a:.loword(uiLoopCount)
    lda #$90
    sta f:CGADD
    ldx #$0F00
    phb
    lda #$C8
    pha
    plb
@nextPalette:
    ldy #$001E
    sta f:CGDATA
    sta f:CGDATA
@copyColour:
    lda a:Pal_Sprites,x
    sta f:CGDATA
    inx
    dey
    bne @copyColour
    lda f:uiLoopCount
    dec a
    sta f:uiLoopCount
    bne @nextPalette
    plb
    rts

; For a usable slot: draws the pictures of the saved characters that are present
; (SaveSlot::actorHead0 byte 0 = 1): sprite pictures 4, 5, 6.
SaveConfirm_DrawCharacterSprites:
    lda a:.loword(saveSlotBits)
    .a8
    and #$03
    eor #$03
    beq @done
    rep #$20
    .a16
    jsr Save_GetListSlotOffset
    sep #$20
    .a8
    lda f:SRAM_SLOTS+SaveSlot::actorHead0,x
    phx
    dec a
    bne @checkCharacter1
    jsr SaveConfirm_DrawCharacter0Sprite
@checkCharacter1:
    plx
    lda f:SRAM_SLOTS+SaveSlot::actorHead1,x
    phx
    dec a
    bne @checkCharacter2
    jsr SaveConfirm_DrawCharacter1Sprite
@checkCharacter2:
    plx
    lda f:SRAM_SLOTS+SaveSlot::actorHead2,x
    dec a
    bne @done
    jsr SaveConfirm_DrawCharacter2Sprite
@done:
    rts

; Draws sprite picture 0 (character 0, naming screen and action grid).
Menu_DrawCharacter0Sprite:
    .a8
    lda #$00
    bra Menu_DrawCharacterSprite

; Draws sprite picture 1 (character 1, naming screen and action grid).
Menu_DrawCharacter1Sprite:
    .a8
    lda #$01
    bra Menu_DrawCharacterSprite

; Draws sprite picture 8 (character 0, status screen).
Status_DrawCharacter0Sprite:
    .a8
    lda #$08
    bra Menu_DrawCharacterSprite

; Draws sprite picture 9 (character 1, status screen).
Status_DrawCharacter1Sprite:
    .a8
    lda #$09
    bra Menu_DrawCharacterSprite

; Draws sprite picture 4 (character 0, save confirmation).
SaveConfirm_DrawCharacter0Sprite:
    .a8
    lda #$04
    bra Menu_DrawCharacterSprite

; Draws sprite picture 5 (character 1, save confirmation).
SaveConfirm_DrawCharacter1Sprite:
    .a8
    lda #$05

; Draws sprite picture A as a 16x32 block (Menu_LocateCharacterSprite, Menu_PutSprite16x32).
Menu_DrawCharacterSprite:
    jsr Menu_LocateCharacterSprite
    bra Menu_PutSprite16x32

; Draws sprite picture 10 (character 2, status screen).
Status_DrawCharacter2Sprite:
    .a8
    lda #$0A
    bra Menu_DrawWideCharacterSprite

; Draws sprite picture 2 (character 2, naming screen and action grid).
Menu_DrawCharacter2Sprite:
    .a8
    lda #$02
    bra Menu_DrawWideCharacterSprite

; Draws sprite picture 6 (character 2, save confirmation).
SaveConfirm_DrawCharacter2Sprite:
    .a8
    lda #$06

; Draws sprite picture A as two 16x32 columns with the tile list at Menu_SpriteTiles+$20,
; then hides four of its 8x8 sprites (y = $F8).
Menu_DrawWideCharacterSprite:
    jsr Menu_LocateCharacterSprite
    lda a:.loword(menuSpriteRow)
    pha
    .i16
    ldx #$5FC7
    jsr Menu_PutSprite16x32
    pla
    sta a:.loword(menuSpriteRow)
    inc a:.loword(menuSpriteColumn)
    jsr Menu_PutSprite16x32
    .a8
    lda #$F8
    sta a:.loword(menuOam+105)
    sta a:.loword(menuOam+109)
    sta a:.loword(menuOam+137)
    sta a:.loword(menuOam+141)
    rts

; Puts a 16x32 sprite (two Menu_PutSprite16x16 blocks, one under the other) at column
; menuSpriteColumn, row menuSpriteRow (8-pixel units). In: X = tile list, Y = OAM offset;
; both advanced.
Menu_PutSprite16x32:
    jsr Menu_PutSprite16x16
    inc a:.loword(menuSpriteRow)
    dec a:.loword(menuSpriteColumn)
    jsr Menu_PutSprite16x16
    rts

; Sets up sprite picture A: menuSpriteRow and menuSpriteColumn from
; Menu_SpritePositions[A], X = tile list Menu_SpriteTiles + (A & 3) * 16, Y = OAM offset
; ((A & 3) + 1) * 16; on the action grid the position follows the selected cell
; (ActionGrid_PlaceCharacterSprite).
Menu_LocateCharacterSprite:
    rep #$20
    .a16
    and #$00FF
    pha
    asl a
    tax
    lda f:Menu_SpritePositions,x
    sta a:.loword(menuSpriteRow)
    pla
    and #$0003
    asl a
    pha
    asl a
    asl a
    asl a
    clc
    adc #.loword(Menu_SpriteTiles)
    tax
    pla
    inc a
    asl a
    asl a
    asl a
    asl a
    tay
    sep #$20
    .a8
    jsr ActionGrid_PlaceCharacterSprite
    rts

; File screen, confirm: new-game state (NewGame_InitState), last slot made valid. menuCursor
; 0 (new game): clears the 256 eventFlags, calls Stub_Party_InitNewGame and goes to the
; naming screen; otherwise goes to the slot list (state 2). Sets menuNextState, menuCursor
; = 0, menuFlags bit 0. JSL (FileMenu_Confirm, FileSubmenu_Confirm).
FileMenu_StartOrContinue:
    jsr NewGame_InitState
    lda f:SRAM_LAST_SLOT
    .a8
    cmp #SAVE_SLOT_COUNT
    bcc @checkNewGame
    lda #$00
    sta f:SRAM_LAST_SLOT
@checkNewGame:
    lda #MENU_STATE_FILE_SUBMENU
    xba
    lda a:.loword(menuCursor)
    bne @setNextState
    .i16
    ldx #$0100
    lda #$00
@clearFlags:
    sta a:.loword(eventFlags-1),x
    dex
    bne @clearFlags
    php
    jsl Stub_Party_InitNewGame
    plp
    ldy #$0000
    lda #MENU_STATE_NAMING
    xba
@setNextState:
    xba
    sta a:.loword(menuNextState)
    stz a:.loword(menuCursor)
    lda #$01
    tsb a:.loword(menuFlags)
    rtl

; VRAM word address of the text rows of each of the four slots (FileMenu_RenderSlotRows).
FileMenu_SlotVramAddresses:
    .word $6380, $68C0, $6E00, $7340

; Builders of the four save-confirmation summary fields: location, gold, save count, flag count.
SaveConfirm_FieldBuilders:
    .addr .loword(SaveConfirm_PutLocation)
    .addr .loword(SaveConfirm_PutGold)
    .addr .loword(SaveConfirm_PutSaveCount)
    .addr .loword(SaveConfirm_PutFlagCount)

; VRAM word address of each summary field.
SaveConfirm_FieldVramAddresses:
    .word $63A0, $65E0, $67E0, $6920

; Upload size in bytes of each summary field.
SaveConfirm_FieldSizes:
    .word $0240, $0200, $0080, $0040

; Tile/attribute words of the character pictures: 16 bytes (two 16x16 blocks) per picture & 3;
; the second half (C7:5FC7) is used by Menu_DrawWideCharacterSprite.
Menu_SpriteTiles:
    .word $3230, $3231, $3232, $3233, $3234, $3235, $3236, $3237
    .word $3438, $7438, $3439, $7439, $343A, $343B, $343C, $343D
    .word $3640, $3641, $3642, $3643, $3644, $3645, $0644, $0645
    .word $7641, $7640, $7643, $7642, $7645, $7644, $0645, $0644

; Row, column (8-pixel units) of each sprite picture 0-10.
Menu_SpritePositions:
    .byte $02, $12
    .byte $02, $12
    .byte $02, $11
    .byte $00, $00
    .byte $04, $04
    .byte $0A, $04
    .byte $10, $03
    .byte $00, $00
    .byte $04, $02
    .byte $04, $02
    .byte $05, $01
