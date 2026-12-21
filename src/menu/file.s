; menu/file.s
; C7:5229-C7:557A
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export FileMenu_Init, SaveMenu_Init, FileSubmenu_Init, SaveConfirm_Init, MenuText_PutTwoSpaces
.export MenuText_PutSpace, MenuText_EndRow, SaveConfirm_PutFlagCount, SaveConfirm_PutGold
.export MenuText_PutDecimal, Gold_ToDecimal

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
    stx a:.loword(savedSlotOffset)
    lda a:.loword(savedCharIndex)
    and #$00FF
    asl a
    sta a:.loword(mulPartial)
    asl a
    clc
    adc a:.loword(mulPartial)
    clc
    adc a:.loword(savedSlotOffset)
    tax
    sep #$20
    .a8
    lda f:SRAM_SLOTS+SaveSlot::actorHead0,x
    plx
    cmp #SLOT_ACTIVE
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
    sta a:.loword(renderRowsLeft)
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
    stx a:.loword(savedSlotOffset)
    lda a:.loword(savedCharIndex)
    and #$00FF
    asl a
    asl a
    sta a:.loword(mulPartial)
    asl a
    clc
    adc a:.loword(mulPartial)
    clc
    adc a:.loword(savedSlotOffset)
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

; Appends the level mark ($A6), two spaces (the dex is undone by the inx of
; MenuText_PutSavedLevelValue) and the 2-digit saved level of character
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
    sta a:.loword(renderRowsLeft)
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

; Summary field: the slot's saved gold (gameState offset $6A, 3 bytes) as 7 digits right aligned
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
    sta a:.loword(mapRowsLeft)
    ldy #$2218
@nextRow:
    lda #$000C
    sta a:.loword(mapCellsLeft)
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
    dec a:.loword(mapCellsLeft)
    bne @nextCell
    tay
    pla
    clc
    adc #$0080
    tax
    tya
    dec a:.loword(mapRowsLeft)
    bne @nextRow
    sep #$20
    .a8
    jsl Menu_UploadTilemapFar
    rts
