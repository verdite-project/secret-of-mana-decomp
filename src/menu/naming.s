; menu/naming.s
; C7:5000-C7:5229
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export NameEntry_Init, NameEntry_DrawCursor, NameEntry_StoreName, NameEntry_GetCharUnderCursor
.export NameEntry_ErasePickedChar, NameEntry_PutPickedChar, NameEntry_CheckDuplicate
.export NewGame_InitState, Menu_DrawArgumentCharacter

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
    stz a:.loword(tileColumnHigh)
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
    sty a:.loword(oamEntryXY)
    .i16
    ldx #$0000
    ldy #$B021
    jsr Menu_PutOamEntry
    lda a:.loword(oamEntryXY)
    clc
    .a8
    adc #$0E
    sta a:.loword(oamEntryXY)
    ldy #$F021
    jsr Menu_PutOamEntry
    lda a:.loword(oamEntryXY+1)
    clc
    adc #$08
    sta a:.loword(oamEntryXY+1)
    ldy #$7021
    jsr Menu_PutOamEntry
    lda a:.loword(oamEntryXY)
    sec
    sbc #$0E
    sta a:.loword(oamEntryXY)
    ldy #$3021
    jsr Menu_PutOamEntry
    lda #MENU_UPLOAD_OAM
    tsb a:.loword(menuFlags)
    rtl

; Stores the entered name: clears the 12-byte record of character menuArgument in
; characterNames, converts each of the nameLength tiles of the name row (menuTilemap +
; $D2) back to a text code through the table at Text_MenuLabels+415, and calls
; Stub_Stats_InitCharacter with X = menuArgument * $200. The record offset comes from a 16-bit
; read of menuArgument without a mask (C7:5085: needs 7E:A22C = 0); nameLength is counted down
; as a word (nameLengthHigh cleared first) and restored. JSL.
NameEntry_StoreName:
    lda a:.loword(nameLength)
    pha
    rep #$20
    .a16
    lda a:.loword(menuArgument)
    asl a
    asl a
    sta a:.loword(mulPartial)
    asl a
    clc
    adc a:.loword(mulPartial)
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
    stz a:.loword(nameLengthHigh)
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
    jsl Stub_Stats_InitCharacter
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
    sta a:.loword(cursorRowOffset)
    lda a:.loword(menuSpriteX)
    and #$00FF
    sec
    sbc #$0010
    and #$00F8
    lsr a
    lsr a
    clc
    adc a:.loword(cursorRowOffset)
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
    lda #MENU_UPLOAD_TILEMAP
    tsb a:.loword(menuFlags)
    rtl

; Writes one OAM entry at menuOam + X: x = oamEntryXY, y = oamEntryXY+1, tile = low byte of Y,
; attributes = high byte of Y. Out: X += 4; Y kept.
Menu_PutOamEntry:
    phy
    lda a:.loword(oamEntryXY)
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),x
    inx
    lda a:.loword(oamEntryXY+1)
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),x
    inx
    pla
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),x
    inx
    pla
    sta a:.loword(menuOam+OamBuffer::entries+OamEntry::posX),x
    inx
    rts

; Compares the entered name (record menuArgument) with the names of the other two
; characters. Out: namesDiffer = 0 when it equals one of them (NameEntry_Finish refuses the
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
    stz a:.loword(namesDiffer)
    jsr NameEntry_CompareNames
    lda a:.loword(namesDiffer)
    beq @done
@skip:
    dec a:.loword(uiLoopCount)
    bne @nextCharacter
@done:
    rtl

; Compares the 12-byte name records of characters menuArgument and uiLoopCount - 1; sets
; namesDiffer = 1 if any byte differs.
NameEntry_CompareNames:
    rep #$20
    .a16
    lda a:.loword(menuArgument)
    and #$00FF
    asl a
    asl a
    sta a:.loword(mulPartial)
    asl a
    clc
    adc a:.loword(mulPartial)
    tax
    lda a:.loword(uiLoopCount)
    and #$00FF
    dec a
    asl a
    asl a
    sta a:.loword(mulPartial)
    asl a
    clc
    adc a:.loword(mulPartial)
    tay
    sep #$20
    .a8
    lda #$0C
    sta a:.loword(nameBytesLeft)
@nextByte:
    lda a:.loword(characterNames),y
    cmp a:.loword(characterNames),x
    beq @same
    lda #$01
    sta a:.loword(namesDiffer)
@same:
    inx
    iny
    dec a:.loword(nameBytesLeft)
    bne @nextByte
    rts

; New-game state: clears Actor bytes $180-$2FF of the three characters (each run goes $100 bytes
; into the next record: the first $100 bytes of actors 1, 2 and 3), sets their typeId and
; baseType to $80-$82, clears gold and newGameClearedByte, menuEntrance = $0075,
; actionGridCells = 15,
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
    stz a:.loword(actors+Actor::statBlock),x
    stz a:.loword(actors+1*.sizeof(Actor)+Actor::statBlock),x
    stz a:.loword(actors+2*.sizeof(Actor)+Actor::statBlock),x
    inx
    dey
    bne @clearStats
    lda #AI_TYPE_FIRST_CHARACTER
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
    stz a:.loword(newGameClearedByte)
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
