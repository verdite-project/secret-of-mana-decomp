; ui/ui_c00ffa.s
; C0:0FFA-C0:2010
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Dialogue_RequestUpload, Dialogue_BindWindowObject, Dialogue_Reset, SpriteWindow_CloseSteps
.export SpriteWindow_OpenSteps, Window_OpenSteps, Window_CloseSteps, Dialogue_CodeHandlers
.export SpriteWindow_TileExpanders, SpriteWindow_RowVramAddrs, SpriteWindow_ClearRowVramAddrs
.export Print_NoOp, Text_DrawLineGlyphs, Text_BuildLine, Window_SetUploadSize, Print_ResetCursor
.export Text_BuildGoldString, Ui_PlayConfirmSound, Ui_PlayCursorSound, Ui_PlayCancelSound
.export Window_ClearTile, Window_PutTile, Dialogue_UploadVram, Menu_RunScreen
.export Menu_RaiseSpritePriority, Menu_HideAllSprites, Menu_UploadOam, Menu_ClearTimers
.export Menu_LoadGraphics

; Requests VRAM uploads: A = dialogueRequests bits. Always logged in dialogueRequestLog;
; set in dialogueRequests unless the one-line window is current in a normal BG mode with
; the gold window closed. A 8-bit; DB saved.
Dialogue_RequestUpload:
    phb
    xba
    .a8
    lda #$00
    pha
    plb
    xba
    pha
    tsb a:dialogueRequestLog
    pla
    xba
    lda a:dialogueBgMode
    cmp #$07
    beq @loc_C0101E
    lda f:dialogueWindowFlags
    bit #$01
    bne @loc_C0101E
    lda f:windowKind
    cmp #WINDOW_KIND_SINGLE_LINE
    beq @loc_C01022
@loc_C0101E:
    xba
    tsb a:dialogueRequests
@loc_C01022:
    plb
    rts

; Takes the object record at $0287 as the sprite window object: stores it in
; windowObjectPtr ($0289 in windowObjectSprites) and initialises its fields. DB = $7E.
Dialogue_BindWindowObject:
    sep #$20
    .a8
    ldx a:setupCurObject
    stz a:ram_7E0000,x
    rep #$20
    .a16
    txa
    sta f:windowObjectPtr
    lda a:setupCurPieces
    sta f:windowObjectSprites
    lda #$07FF
    sta a:tsShadow,x
    lda #$0068
    sta a:ram_7E002B,x
    stz a:ram_7E0032,x
    lda #$017A
    sta a:tileAnim2Count,x
    stz a:layer1Width,x
    lda #$0001
    sta a:ram_7E009E,x
    sep #$20
    .a8
    sta a:ram_7E000B,x
    lda #$CA
    sta a:ram_7E00A2,x
    rts

; Clears the window: dialogueRequests/Flags/RequestLog = 0, windowTilemap cleared, tilemap
; upload requested, gold window closed, Dialogue_ResetState. JSL, returns RTL.
Dialogue_Reset:
    .a8
    lda #$00
    sta f:dialogueRequests
    sta f:dialogueFlags
    sta f:dialogueRequestLog
    php
    sep #$20
    rep #$10
    .i16
    phb
    lda #$7E
    pha
    plb
    ldx #$0536
@loc_C0107E:
    stz a:.loword(ram_7E9BFF),x
    dex
    bne @loc_C0107E
    lda f:dialogueRequests
    ora #$44
    sta f:dialogueRequests
    stz a:.loword(dialogueWindowFlags)
    jsl Dialogue_ResetState
    plb
    plp
    rtl

SpriteWindow_ClearSteps:
    .addr .loword(SpriteWindow_OpenStart)
    .addr .loword(SpriteWindow_DrawInnerRow)
    .addr .loword(SpriteWindow_DrawInnerRow)
    .addr .loword(SpriteWindow_DrawInnerRow)
    .addr .loword(SpriteWindow_DrawInnerRow)
    .addr .loword(Window_FinishClear)

SpriteWindow_CloseSteps:
    .addr .loword(SpriteWindow_Close)
    .addr .loword(Window_CloseFinish)

SpriteWindow_OpenSteps:
    .addr .loword(SpriteWindow_OpenStart)
    .addr .loword(SpriteWindow_DrawEdgeRow)
    .addr .loword(SpriteWindow_DrawInnerRow)
    .addr .loword(SpriteWindow_DrawInnerRow)
    .addr .loword(SpriteWindow_DrawEdgeRow)
    .addr .loword(SpriteWindow_DrawEdgeRow)
    .addr .loword(SpriteWindow_DrawInnerRow)
    .addr .loword(SpriteWindow_DrawInnerRow)
    .addr .loword(SpriteWindow_DrawEdgeRow)
    .addr .loword(Window_AdvanceOpenStep)
    .addr .loword(Window_OpenFinish)

Window_ClearSteps:
    .addr .loword(Window_ClearFromOrigin)
    .addr .loword(Window_ClearFromCursor)
    .addr .loword(Window_FinishClear)

Window_OpenSteps:
    .addr .loword(Window_OpenStart)
    .addr .loword(Window_OpenDrawSeed)
    .addr .loword(Window_OpenWiden)
    .addr .loword(Window_OpenDrawEdges)
    .addr .loword(Window_OpenGrowHeight)
    .addr .loword(Window_OpenFinish)

Window_CloseSteps:
    .addr .loword(Window_CloseCollapseRows)
    .addr .loword(Window_CloseDrawBar)
    .addr .loword(Window_CloseShrinkBar)
    .addr .loword(Window_CloseClearCenter)
    .addr .loword(Window_CloseFinish)

Dialogue_CodeHandlers:
    .addr .loword(Dialogue_CodeOpen)
    .addr .loword(Dialogue_CodeClose)
    .addr .loword(Dialogue_CodeClear)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_ChoiceStep)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_CodePrint)
    .addr .loword(Dialogue_CodeOpenGold)
    .addr .loword(Dialogue_CodeCloseGold)
    .addr .loword(Dialogue_CodeGold)

SpriteWindow_TileExpanders:
    .addr .loword(SpriteWindow_ExpandTilePlain)
    .addr .loword(SpriteWindow_ExpandTileHFlip)
    .addr .loword(SpriteWindow_ExpandTileVFlip)
    .addr .loword(SpriteWindow_ExpandTileHVFlip)

SpriteWindow_RowVramAddrs:
    .word $6480, $6580, $6680, $6780, $6880, $6980, $6A80, $6B80

SpriteWindow_ClearRowVramAddrs:
    .word $6580, $6680, $6980, $6A80

; Control code $53 (printing): if the page must be cleared first (dialogueFlags bit 6)
; switches to [clear]; otherwise runs one Print_Steps step (printStep).
Dialogue_CodePrint:
    lda f:dialogueFlags
    .a8
    and #$40
    beq @loc_C01133
    lda f:dialogueFlags
    and #$BF
    sta f:dialogueFlags
    lda #TEXT_CODE_CLEAR
    sta a:.loword(dialogueCode)
    bra @loc_C0113E
@loc_C01133:
    lda #$00
    xba
    lda a:.loword(printStep)
    asl a
    tax
    jsr (.loword(Print_Steps),x)
@loc_C0113E:
    rts

; Print step 0: builds the next row of text (Text_BuildLine); the engine owns the stream.
Print_BuildLine:
    lda f:dialogueRequests
    .a8
    ora #$01
    sta f:dialogueRequests
    jsr Text_BuildLine
    inc a:.loword(printStep)
    rts

; Print step 1: draws the row's glyphs into textGlyphRows.
Print_DrawGlyphs:
    jsr Text_DrawLineGlyphs
    inc a:.loword(printStep)
    rts

; Print step 2: does nothing but advance.
Print_EmptyStep:
    jsr Print_NoOp
    inc a:.loword(printStep)
    rts

; Print step 3: converts the glyph rows to 2bpp tiles.
Print_ConvertGlyphs:
    jsr Text_ConvertGlyphsTo2bpp
    inc a:.loword(printStep)
    rts

; Print step 4: adds the outline and resets the placing counters.
Print_OutlineGlyphs:
    jsr Text_AddOutline
    .i16
    ldx #$0000
    stx a:.loword(uiDmaSize)
    stx a:.loword(uiScratch)
    inc a:.loword(printStep)
    rts

; Print step 6: places the row's characters in the window and queues their tiles.
; Dialogue window: one character per frame (Print_QueueCharUpload); other windows the
; whole row at once; sprite window: SpriteWindow_UploadTextPart.
Print_PlaceLine:
    lda f:dialogueBgMode
    .a8
    cmp #$07
    beq Print_PlaceLineSpriteWindow
    lda a:.loword(windowKind)
    bne Print_PlaceWholeLine
    jsr Print_QueueCharUpload
    jsr Print_PlaceNextChar
    inc a:.loword(printStep)

; Print step 7: goes back to step 6 until the row is placed (printStep reaches 8).
Print_RepeatPlaceLine:
    lda a:.loword(printStep)
    .a8
    cmp #$08
    beq Print_RequestLineUploads
    dec a:.loword(printStep)
    bra Print_RequestLineUploads

Print_PlaceWholeLine:
    jsr Print_QueueLineUpload
    inc a:.loword(printStep)
@loc_C0119D:
    jsr Print_PlaceNextChar
    lda a:.loword(printStep)
    .a8
    cmp #$08
    bne @loc_C0119D
    inc a:.loword(printStep)

Print_RequestLineUploads:
    .a8
    lda #$66
    ora f:dialogueRequests
    sta f:dialogueRequests
    bra loc_C011CA

Print_PlaceLineSpriteWindow:
    rep #$20
    .a16
    lda f:windowObjectPtr
    tax
    sep #$20
    .a8
    stz a:ram_7E0000,x
    jsr SpriteWindow_UploadTextPart
    lda #$57
    jsr Dialogue_RequestUpload

loc_C011CA:
    rts

; Sprite window: copies a quarter of the row's tiles and queues its upload
; (SpriteWindow_TextVramAddrs/Sizes); after four quarters advances printStep by 2.
SpriteWindow_UploadTextPart:
    .a8
    lda #$06
    xba
    lda a:.loword(textPlaceIndex)
    beq @loc_C011DA
    cmp #$03
    beq @loc_C011DA
    lda #$08
    xba
@loc_C011DA:
    xba
    sta a:.loword(uiLoopCount)
    pha
    ldy a:.loword(textTileSource)
    .i16
    ldx #$9400
    jsr SpriteWindow_CopyTextRows
    rep #$20
    .a16
    lda a:.loword(textTileSource)
    clc
    adc #$0010
    tay
    sep #$20
    .a8
    pla
    sta a:.loword(uiLoopCount)
    jsr SpriteWindow_CopyTextRows
    jsr SpriteWindow_AdvanceTextSource
    rep #$20
    .a16
    lda a:.loword(textPlaceIndex)
    and #$00FF
    asl a
    tax
    lda f:SpriteWindow_TextVramAddrs,x
    sta f:dialogueTileVram
    lda f:SpriteWindow_TextSizes,x
    sta f:dialogueTileSize
    lda #$0100
    sta f:dialogueTileRowStep
    sep #$20
    .a8
    inc a:.loword(textPlaceIndex)
    lda #$04
    cmp a:.loword(textPlaceIndex)
    bne @loc_C01234
    stz a:.loword(textPlaceIndex)
    inc a:.loword(printStep)
    inc a:.loword(printStep)
@loc_C01234:
    rts

; Copies uiLoopCount blocks of 16 bytes from Y to X, zeroing 16 bytes after each.
SpriteWindow_CopyTextRows:
    .a8
    lda #$10
@loc_C01237:
    xba
    lda a:ram_7E0000,y
    sta a:ram_7E0000,x
    inx
    iny
    xba
    dec a
    bne @loc_C01237
    jsr Ui_Clear16Bytes
    rep #$20
    .a16
    tya
    clc
    adc #$0010
    tay
    sep #$20
    .a8
    dec a:.loword(uiLoopCount)
    bne SpriteWindow_CopyTextRows
    rts

; Advances textTileSource by the size of the current quarter.
SpriteWindow_AdvanceTextSource:
    rep #$20
    .a16
    lda a:.loword(textPlaceIndex)
    and #$00FF
    asl a
    tax
    lda f:SpriteWindow_TextSizes,x
    clc
    adc a:.loword(textTileSource)
    sta a:.loword(textTileSource)
    sep #$20
    .a8
    rts

; Print step 8: ends a row. Goes to step 9 when the page ended or the last row of the
; window is full; otherwise moves to the next row and fetches more text.
Print_EndLine:
    stz a:.loword(printStep)
    stz a:.loword(ram_7EA16D)
    .i16
    ldx #$9000
    stx a:.loword(textTileSource)
    lda f:dialogueFlags
    .a8
    bit #$80
    bne @loc_C0129E
    and #$01
    beq @loc_C012A8
    lda f:dialogueFlags
    and #$FE
    sta f:dialogueFlags
    lda a:.loword(windowHeight)
    lsr a
    dec a
    cmp a:.loword(textLine)
    bne @loc_C012A5
    sta a:.loword(textLine)
@loc_C0129E:
    lda #$09
    sta a:.loword(printStep)
    bra @loc_C012BD
@loc_C012A5:
    inc a:.loword(textLine)
@loc_C012A8:
    stz a:.loword(dialogueCode)
    lda f:dialogueBgMode
    cmp #$07
    bne @loc_C012BD
    lda #$09
    sta a:.loword(printStep)
    lda #TEXT_CODE_PRINT
    sta a:.loword(dialogueCode)
@loc_C012BD:
    rts

; Print step 9: ends a page: the next text clears it (dialogueFlags bits 4/6). After [choose]
; continues with the choice (dialogueCode = $5A); otherwise returns from the gold window.
Print_EndPage:
    stz a:.loword(windowClearStep)
    stz a:.loword(windowCloseStep)
    lda f:dialogueFlags
    .a8
    ora #$50
    sta f:dialogueFlags
    lda f:dialogueFlags
    and #$80
    beq @loc_C012EA
    lda f:dialogueFlags
    and #$3F
    sta f:dialogueFlags
    lda #TEXT_CODE_CHOOSE_STEP
    sta a:.loword(dialogueCode)
    stz a:.loword(choiceStep)
    bra @loc_C012F0
@loc_C012EA:
    stz a:.loword(dialogueCode)
    jsr Dialogue_RestoreStream
@loc_C012F0:
    lda f:dialogueBgMode
    cmp #$07
    bne @loc_C012FB
    jsr SpriteWindow_Show
@loc_C012FB:
    stz a:.loword(printStep)
    rts

; Control code $52 [clear]: runs one step (windowClearStep) of Window_ClearSteps, or
; SpriteWindow_ClearSteps (windowOpenStep) in BG mode 7.
Dialogue_CodeClear:
    .a8
    lda #$00
    xba
    lda f:dialogueBgMode
    cmp #$07
    beq @spriteWindow
    lda a:.loword(windowClearStep)
    asl a
    tax
    jsr (.loword(Window_ClearSteps),x)
    bra @loc_C01321
@spriteWindow:
    lda #$01
    sta a:.loword(spriteWindowClearing)
    lda a:.loword(windowOpenStep)
    asl a
    tax
    jsr (.loword(SpriteWindow_ClearSteps),x)
@loc_C01321:
    rts

; Sprite window: shows the window object (byte 0 = 1) while Dialogue_Update runs,
; otherwise writes its sprites.
SpriteWindow_Show:
    lda f:dialogueUpdating
    beq @loc_C01338
    rep #$20
    .a16
    lda f:windowObjectPtr
    tax
    sep #$20
    .a8
    lda #$01
    sta a:ram_7E0000,x
    bra @loc_C0133B
@loc_C01338:
    jsr SpriteWindow_WriteOam
@loc_C0133B:
    rts

; Copies the 8 sprites of the window object (windowObjectSprites) to oamBuffer+$0C-$2B
; (x - $98) and sets their high-table bits, if the object is not active.
SpriteWindow_WriteOam:
    rep #$20
    .a16
    lda f:windowObjectPtr
    tax
    lda a:ram_7E0000,x
    and #$00FF
    bne @loc_C0139D
    lda f:windowObjectSprites
    tay
    sep #$20
    .a8
    .i16
    ldx #$0028
    lda #$08
@loc_C01357:
    xba
    lda a:ram_7E0001,y
    sec
    sbc #$98
    sta f:oamBuffer,x
    lda a:ram_7E0002,y
    sta f:oamBuffer+1,x
    lda a:ram_7E0003,y
    sta f:oamBuffer+2,x
    lda a:ram_7E0004,y
    sta f:oamBuffer+3,x
    iny
    iny
    iny
    iny
    dex
    dex
    dex
    dex
    xba
    dec a
    bne @loc_C01357
    lda f:oamHighBuffer
    ora #$80
    sta f:oamHighBuffer
    lda #$AA
    sta f:oamHighBuffer+1
    lda f:oamHighBuffer+2
    ora #$2A
    sta f:oamHighBuffer+2
@loc_C0139D:
    sep #$20
    rts

; Places the next character cell; at the end of the window row, or of a row ended by a
; line break, starts a new line (Print_NewLine); at the end of the text advances printStep.
Print_PlaceNextChar:
    jsr Print_PutCharTiles
    inc a:.loword(textPlaceIndex)
    inc a:.loword(textCharsPlaced)
    lda a:.loword(windowTextColumns)
    cmp a:.loword(textPlaceIndex)
    beq Print_NewLine
    lda a:.loword(textColumn)
    .a8
    bit #$80
    beq @loc_C013C1
    and #$7F
    cmp a:.loword(textCharsPlaced)
    beq Print_NewLine
    bra Print_PlaceNextCharDone
@loc_C013C1:
    and #$7F
    cmp a:.loword(textCharsPlaced)
    bne Print_PlaceNextCharDone
    inc a:.loword(printStep)
    bra Print_PlaceNextCharDone

; Moves the text cursor to the start of the next line (two tile rows down), marks the row
; full (dialogueFlags bit 0) and resets the per-line state.
Print_NewLine:
    lda f:dialogueFlags
    .a8
    ora #$01
    sta f:dialogueFlags
    lda a:.loword(windowOriginColumn)
    sta a:.loword(textCursorColumn)
    lda a:.loword(textCursorRow)
    inc a
    inc a
    sta a:.loword(textCursorRow)
    inc a:.loword(printStep)
    rep #$20
    .a16
    lda a:.loword(textNextTile)
    asl a
    asl a
    asl a
    clc
    adc #$4000
    sta a:.loword(textVramAddr)
    sep #$20
    .a8
    jsr Print_ResetLine

Print_PlaceNextCharDone:
    rts

; Puts the two tiles of the next character cell (textNextTile, +1) at the text cursor,
; upper and lower row, and moves the cursor one column right.
Print_PutCharTiles:
    lda a:.loword(textCursorColumn)
    sta a:.loword(tileColumn)
    lda a:.loword(textCursorRow)
    sta a:.loword(tileRow)
    ldx a:.loword(textNextTile)
    phx
    jsr Window_PutTile
    plx
    inx
    inc a:.loword(tileRow)
    phx
    jsr Window_PutTile
    plx
    dec a:.loword(tileRow)
    inc a:.loword(tileColumn)
    inx
    stx a:.loword(textNextTile)
    lda a:.loword(tileColumn)
    sta a:.loword(textCursorColumn)
    lda a:.loword(tileRow)
    sta a:.loword(textCursorRow)
    rts

; Queues the 32 bytes of one character's tiles for upload to textVramAddr.
Print_QueueCharUpload:
    jsr Print_CopyCharTiles
    jsr Print_AdvanceCharSource
    rep #$20
    .a16
    lda a:.loword(textVramAddr)
    sta f:dialogueTileVram
    lda a:.loword(ram_7EA18E)
    and #$00FF
    clc
    adc a:.loword(textVramAddr)
    sta a:.loword(textVramAddr)
    sep #$20
    .a8
    rts

; textTileSource += $20; dialogueTileSize = $20.
Print_AdvanceCharSource:
    rep #$20
    .a16
    lda a:.loword(textTileSource)
    clc
    adc #$0020
    sta a:.loword(textTileSource)
    lda #$0020
    sep #$20
    .a8
    jsr Window_SetUploadSize
    lda #$10
    sta a:.loword(ram_7EA18E)
    rts

; Copies the next character's two 16-byte tiles from textTileSource to uiTileStaging.
Print_CopyCharTiles:
    .a8
    lda #$02
    sta a:.loword(ram_7EA171)
    ldy a:.loword(textTileSource)
    .i16
    ldx #$9400
    jsr Ui_CopyBlocks16
    rts

; Copies the whole row ($380 bytes) to uiTileStaging and queues it for VRAM $4910 ($4F00,
; $200 bytes, for the gold window).
Print_QueueLineUpload:
    .a8
    lda #$38
    sta a:.loword(ram_7EA171)
    .i16
    ldy #$9000
    ldx #$9400
    jsr Ui_CopyBlocks16
    rep #$20
    .a16
    lda #$4910
    sta f:dialogueTileVram
    clc
    adc #$01C0
    sta a:.loword(textVramAddr)
    lda #$0000
    sta a:.loword(ram_7EA18E)
    lda #$0380
    jsr Window_SetUploadSize
    lda #$9000
    sta a:.loword(textTileSource)
    lda a:.loword(windowKind)
    and #$00FF
    cmp #$0002
    bne @loc_C014C0
    ldx #$4F00
    stx a:dialogueTileVram
    lda #$0200
    jsr Window_SetUploadSize
@loc_C014C0:
    sep #$20
    .a8
    stz a:.loword(textPlaceIndex)
    rts

; Copies 7E:A171 blocks of 16 bytes from Y to X. DB = $7E.
Ui_CopyBlocks16:
    .a8
    lda #$10
@loc_C014C8:
    xba
    lda a:ram_7E0000,y
    sta a:ram_7E0000,x
    inx
    iny
    xba
    dec a
    bne @loc_C014C8
    dec a:.loword(ram_7EA171)
    bne Ui_CopyBlocks16
    rts

; Zeroes 16 bytes at X (A 16-bit inside). Out: X += 16.
Ui_Clear16Bytes:
    rep #$20
    .a16
    lda #$0008
@loc_C014E0:
    stz a:ram_7E0000,x
    inx
    inx
    dec a
    bne @loc_C014E0
    sep #$20
    .a8
    rts

; Print step 5: merges the row's tiles with the window background pattern. One-line
; window: also loads the colours.
Print_ApplyBackground:
    lda f:dialogueBgMode
    .a8
    cmp #$07
    bne @loc_C014F9
    jsr Window_AdvanceOpenStep
    dec a:.loword(windowOpenStep)
@loc_C014F9:
    jsr Text_GetPatternOffset
    jsr Text_BlendUpperTiles
    jsr Text_BlendLowerTiles
    inc a:.loword(printStep)
    lda a:.loword(windowKind)
    cmp #WINDOW_KIND_SINGLE_LINE
    bne @loc_C01519
    jsr Window_LoadColours
    lda f:dialogueRequests
    ora #$20
    sta f:dialogueRequests
@loc_C01519:
    rts

; Merges the upper tiles of the 28 character cells with the pattern (14 pairs).
Text_BlendUpperTiles:
    .i16
    ldy #$0000
    .a8
    lda #$0E
    bra Text_BlendTileRow

; Merges the lower tiles of the 28 character cells with the pattern.
Text_BlendLowerTiles:
    .i16
    ldy #$0010
    .a8
    lda #$0E

Text_BlendTileRow:
    pha
    jsr Text_BlendTilePair
    rep #$20
    .a16
    tya
    clc
    adc #$0010
    tay
    sep #$20
    .a8
    pla
    dec a
    bne Text_BlendTileRow
    rts

; Merges two text tiles at uiTileStaging+Y with the pattern at D2:D480+7E:A182:
; result (into textGlyphRows) = (pattern & ~text) | text. Out: Y advanced 4 tiles.
Text_BlendTilePair:
    .a8
    lda #$08
    sta a:.loword(uiLoopCount)
    ldx a:.loword(ram_7EA182)
@loc_C01541:
    lda #$FF
    sec
    sbc a:.loword(uiTileStaging),y
    pha
    and f:data_D2D480,x
    ora a:.loword(uiTileStaging),y
    sta a:.loword(textGlyphRows),y
    inx
    iny
    pla
    and f:data_D2D480,x
    ora a:.loword(uiTileStaging),y
    sta a:.loword(textGlyphRows),y
    inx
    iny
    dec a:.loword(uiLoopCount)
    bne @loc_C01541
    lda #$08
    sta a:.loword(uiLoopCount)
    rep #$20
    .a16
    tya
    clc
    adc #$0010
    tay
    sep #$20
    .a8
    ldx a:.loword(ram_7EA182)
@loc_C01578:
    lda #$FF
    sec
    sbc a:.loword(uiTileStaging),y
    pha
    and f:data_D2D480,x
    ora a:.loword(uiTileStaging),y
    sta a:.loword(textGlyphRows),y
    iny
    inx
    pla
    and f:data_D2D480,x
    ora a:.loword(uiTileStaging),y
    sta a:.loword(textGlyphRows),y
    iny
    inx
    dec a:.loword(uiLoopCount)
    bne @loc_C01578
    rts

; 7E:A182 = windowPatterns[windowStyle] * $80 (offset of the pattern tiles).
Text_GetPatternOffset:
    .i16
    ldy #$9400
    .a8
    lda #$00
    xba
    lda f:windowStyle
    tax
    lda f:windowPatterns,x
    xba
    lda #$00
    rep #$20
    .a16
    lsr a
    sta a:.loword(ram_7EA182)
    sep #$20
    .a8
    rts

; Converts the 32 glyphs of textGlyphRows (12 rows of 1 bit) to 2bpp 8x16 cells in
; uiTileStaging: glyph in both planes, plane 0 also one row above and below.
Text_ConvertGlyphsTo2bpp:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$20
    sta a:.loword(uiLoopCount2)
@loc_C015C4:
    lda #$0C
@loc_C015C6:
    xba
    lda a:.loword(textGlyphRows),y
    sta a:.loword(uiTileStaging+4),x
    sta a:.loword(uiTileStaging+5),x
    inx
    inx
    iny
    xba
    dec a
    bne @loc_C015C6
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    dec a:.loword(uiLoopCount2)
    bne @loc_C015C4
    ldx #$0000
    ldy #$0000
    lda #$20
    sta a:.loword(uiLoopCount2)
@loc_C015EF:
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(uiTileStaging),x
    sta a:.loword(uiTileStaging+2),x
    sta a:.loword(uiTileStaging+28),x
    sta a:.loword(uiTileStaging+30),x
    sep #$20
    .a8
    lda #$0C
@loc_C01604:
    xba
    lda a:.loword(textGlyphRows),y
    ora a:.loword(uiTileStaging+2),x
    sta a:.loword(uiTileStaging+2),x
    lda a:.loword(textGlyphRows),y
    ora a:.loword(uiTileStaging+6),x
    sta a:.loword(uiTileStaging+6),x
    inx
    inx
    iny
    xba
    dec a
    bne @loc_C01604
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    dec a:.loword(uiLoopCount2)
    bne @loc_C015EF
    rts

; Adds the glyph shifted one pixel left and right to plane 0 (with Text_ConvertGlyphsTo2bpp
; this gives each character an outline in colour 1).
Text_AddOutline:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$20
    sta a:.loword(uiLoopCount2)
@loc_C01637:
    lda #$0C
@loc_C01639:
    xba
    lda a:.loword(textGlyphRows),y
    rol a
    ora a:.loword(uiTileStaging+4),x
    sta a:.loword(uiTileStaging+4),x
    lda a:.loword(textGlyphRows),y
    lsr a
    ora a:.loword(uiTileStaging+4),x
    sta a:.loword(uiTileStaging+4),x
    inx
    inx
    iny
    xba
    dec a
    bne @loc_C01639
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    dec a:.loword(uiLoopCount2)
    bne @loc_C01637
    rts

; RTS: does nothing. Used as print step 9 (Print_EmptyStep) and called by Menu_RenderTextLine.
Print_NoOp:
    rts

; Draws the 32 characters of textLineBuffer as 12-byte glyphs from Gfx_DialogueFont into
; textGlyphRows. An empty row (outside BG mode 5) starts a new line instead (printStep 7).
Text_DrawLineGlyphs:
    lda a:.loword(textColumn)
    .a8
    and #$7F
    bne @loc_C0167D
    lda f:dialogueBgMode
    cmp #$05
    beq @loc_C0167D
    jsr Print_NewLine
    lda #$07
    sta a:.loword(printStep)
    bra @loc_C016B7
@loc_C0167D:
    lda #$20
    sta a:.loword(uiLoopCount2)
    .i16
    ldx #$0000
    txy
@nextChar:
    lda a:.loword(textLineBuffer),x
    inx
    phx
    rep #$20
    .a16
    and #$00FF
    sec
    sbc #$0080
    asl a
    asl a
    sta a:.loword(ram_7EA1C7)
    asl a
    clc
    adc a:.loword(ram_7EA1C7)
    tax
    sep #$20
    .a8
    lda #$0C
@copyRow:
    xba
    lda f:Gfx_DialogueFont,x
    sta a:.loword(textGlyphRows),y
    iny
    inx
    xba
    dec a
    bne @copyRow
    plx
    dec a:.loword(uiLoopCount2)
    bne @nextChar
@loc_C016B7:
    rts

; Builds the next text row in textLineBuffer from the stream: characters, letter pairs
; (Text_PairTable), $7F line break, codes $53-$5C through Text_CodeHandlers; a sub-string
; end returns to the saved position. Stops at the end of the row, at a line break, at a
; page end, or before a byte that is not text. Out: textStreamPtr advanced.
; DB = the stream bank while reading.
Text_BuildLine:
    .i16
    ldx #$0000
    .a8
    lda #$80
@loc_C016BD:
    sta a:.loword(textLineBuffer),x
    inx
    cpx #$0021
    bne @loc_C016BD
    lda a:.loword(windowTextColumns)
    sec
    sbc a:.loword(textPlaceIndex)
    sta a:.loword(textColumnsLeft)
    stz a:.loword(textColumn)
    lda a:textStreamPtr+2
    ldy a:textStreamPtr
    phb
    pha
    plb
    ldx #$0000
@nextByte:
    lda f:dialogueFlags
    and #$80
    beq @loc_C016EA
    brl Text_EndLineBreak
@loc_C016EA:
    lda a:$0000,y
    iny
    cmp #$7F
    bne @loc_C016F5
    brl Text_EndLineBreak
@loc_C016F5:
    cmp #$D3
    bcs @pairHigh
    cmp #$80
    bcs @putChar
    cmp #$5F
    bcc @controlCode
    phx
    rep #$20
    .a16
    and #$00FF
    sec
    sbc #$0060
    bra @expandPair
@pairHigh:
    phx
    rep #$20
    and #$00FF
    sec
    sbc #$00C3
@expandPair:
    asl a
    tax
    lda f:data_C77299,x
    sta f:uiScratch
    plx
    sep #$20
    .a8
    jsr Text_PutChar
    lda f:uiScratch+1
@putChar:
    jsr Text_PutChar
    bra @nextByte
@controlCode:
    pha
    lda f:menuModeFlags
    ora #$01
    sta f:menuModeFlags
    pla
    sec
    sbc #$53
    bcc @endOfSubString
    cmp #$0A
    bcs @endOfSubString
    pha
    cmp #$05
    bcs @loc_C01754
    lda f:dialogueFlags
    ora #$08
    sta f:dialogueFlags
@loc_C01754:
    pla
    rep #$20
    .a16
    pha
    txa
    sta f:uiScratch
    pla
    and #$00FF
    asl a
    tax
    jsr (.loword(Text_CodeHandlers),x)
    rep #$20
    lda f:uiScratch
    tax
    sep #$20
    .a8
    brl @nextByte
@endOfSubString:
    lda f:dialogueFlags
    bit #$08
    beq @stopBeforeByte
    and #$F7
    sta f:dialogueFlags
    lda f:textSavedStream+2
    sta f:textStreamPtr+2
    pha
    plb
    rep #$20
    .a16
    lda f:textSavedStream
    inc a
    sta f:textStreamPtr
    tay
    sep #$20
    .a8
    brl @nextByte
@stopBeforeByte:
    dey
    bra Text_EndLine

; Row full (entered by branch from Text_PutChar, which drops its return address).
Text_LineFull:
    plx
    lda f:ram_7EA1C6
    bne Text_EndLine
    .a8
    lda #$00
    sta f:ram_7EA1C5
    inc a
    sta f:ram_7EA1C6

; Marks the row ended by a line break (textColumn bit 7).
Text_EndLineBreak:
    lda f:textColumn
    .a8
    ora #$80
    sta f:textColumn

; Stores the stream position (Y) and ends the row.
Text_EndLine:
    plb
    rep #$20
    .a16
    tya
    sta a:$1D01
    sep #$20
    .a8
    stz a:$A1D0
    rts

; Stores character A at textLineBuffer+X and counts the column. When the row is full,
; ends it (pops the return address of the caller, Text_BuildLine).
Text_PutChar:
    phb
    pha
    .a8
    lda #$7E
    pha
    plb
    pla
    sta a:.loword(textLineBuffer),x
    inx
    inc a:.loword(textColumn)
    lda a:.loword(textColumnsLeft)
    dec a:.loword(textColumnsLeft)
    plb
    dec a
    bne @loc_C01803
    lda f:dialogueFlags
    bit #$08
    beq Text_LineFull
    ora #$01
    and #$F7
    sta f:dialogueFlags
    rep #$20
    .a16
    lda f:textSavedStream
    inc a
    tay
    sep #$20
    .a8
    lda f:textSavedStream+2
    sta f:textStreamPtr+2
    bra Text_LineFull
@loc_C01803:
    rts

; Code $54 nn: prints string $8CF + nn of the string table (monster names; text.md).
Text_CodeMonsterName:
    rep #$20
    .a16
    lda #$099E
    sta f:choiceSlotPtr
    jsr Text_EnterTableString
    rts

; Code $55 nn: prints string $832 + nn (weapon, armour, item names and captions).
Text_CodeItemName:
    rep #$20
    .a16
    lda #$0864
    sta f:choiceSlotPtr
    jsr Text_EnterTableString
    rts

; Code $56 nn: prints string $800 + nn (spell and elemental names).
Text_CodeSpellName:
    rep #$20
    .a16
    lda #$0800
    sta f:choiceSlotPtr
    jsr Text_EnterTableString
    rts

; Code $57 nn: prints the 12-byte name record nn (7E:CC00 + 12 * nn) through a copy in
; textNameCopy, saving the stream position. Out: Y = start of the copy, DB = $7E.
Text_CodeName:
    rep #$20
    .a16
    lda f:textStreamPtr+1
    sta f:textSavedStream+1
    tya
    sta f:textSavedStream
    lda a:$0000,y
    pha
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    pla
    and #$00FF
    asl a
    asl a
    sta a:.loword(textRowVramStep)
    asl a
    clc
    adc a:.loword(textRowVramStep)
    tax
    lda #$A22F
    sta f:textStreamPtr
    tay
    sep #$20
    .a8
    phy
    lda #$0C
    .i16
    ldy #$0000
@loc_C01865:
    xba
    lda a:.loword(characterNames),x
    sta a:.loword(textNameCopy),y
    inx
    iny
    xba
    dec a
    bne @loc_C01865
    sta a:.loword(textNameCopy),y
    ply
    rts

; Code $53 inside a row: does nothing.
Text_CodeNop:
    rts

; Code $58 [options]: starts a list of choices (choiceCount = 0).
Text_CodeOptions:
    sep #$20
    .a8
    lda #$00
    sta f:choiceCount
    rep #$20
    .a16
    rts

; Code $59 nn [col]: continues at column nn of the row. A 16-bit.
Text_CodeColumn:
    lda a:$0000,y
    iny
    .a16
    and #$00FF
    sta f:textColumn
    sta f:uiScratch
    rts

; Code $5C nn [col_b]: as $59 (Text_SetColumn).
Text_CodeColumnB:
    sep #$20
    .a8
    lda a:$0000,y
    iny
    jsr Text_SetColumn
    rts

; Code $5A nn [option]: continues at column nn and records it as the next choice start.
Text_CodeOption:
    sep #$20
    .a8
    lda a:$0000,y
    iny
    pha
    jsr Text_SetColumn
    lda #$00
    xba
    lda f:choiceCount
    tax
    inc a
    sta f:choiceCount
    pla
    sta f:choiceColumns,x
    rts

; Code $5B [choose]: records the end column of the last choice (one less when the last
; character is ')'), sets choiceSlotPtr = Y and dialogueFlags bit 7 (page ends).
Text_CodeChoose:
    tya
    sta f:choiceSlotPtr
    lda f:dialogueFlags
    .a16
    ora #$0080
    sta f:dialogueFlags
    phx
    phy
    lda f:choiceCount
    and #$00FF
    tay
    lda f:textColumn
    and #$00FF
    pha
    dec a
    tax
    lda f:textLineBuffer,x
    and #$00FF
    cmp #$00CC
    beq @loc_C018ED
    pla
    bra @loc_C018EF
@loc_C018ED:
    pla
    dec a
@loc_C018EF:
    sep #$20
    .a8
    tyx
    sta f:choiceColumns,x
    rep #$20
    .a16
    ply
    plx
    rts

; textColumn = A (the column to continue at). DB saved.
Text_SetColumn:
    phb
    pha
    .a8
    lda #$7E
    pha
    plb
    pla
    sta a:.loword(textColumn)
    sta a:.loword(uiScratch)
    plb
    rts

; Redirects the stream to entry choiceSlotPtr + 2 * nn of the CA:0000 pointer table,
; saving the position after the operand in textSavedStream. Out: Y = new offset, DB = $CA.
Text_EnterTableString:
    rep #$20
    .a16
    lda f:textStreamPtr+1
    sta f:textSavedStream+1
    tya
    sta f:textSavedStream
    lda a:$0000,y
    and #$00FF
    asl a
    clc
    adc f:choiceSlotPtr
    tax
    lda f:EventScripts_High,x
    sta f:textStreamPtr
    tay
    sep #$20
    .a8
    lda #$CA
    pha
    plb
    rts

; dialogueTileSize = A (16-bit value; P preserved).
Window_SetUploadSize:
    php
    rep #$20
    .a16
    sta f:dialogueTileSize
    plp
    rts

; Resets the print cursor: textVramAddr = $4910 (sprite window $65A0/$6590), textNextTile
; = $122 ($1E0 for the gold window), cursor = window origin, textLine = 0, printStep = 0.
Print_ResetCursor:
    .i16
    ldx #$4910
    lda f:dialogueBgMode
    .a8
    cmp #$07
    bne @loc_C01957
    ldx #$65A0
    lda a:.loword(windowKind)
    cmp #WINDOW_KIND_SINGLE_LINE
    beq @loc_C01957
    ldx #$6590
@loc_C01957:
    stx a:.loword(textVramAddr)
    ldx #$0122
    lda a:.loword(windowKind)
    cmp #WINDOW_KIND_GOLD
    bne @loc_C01967
    ldx #$01E0
@loc_C01967:
    stx a:.loword(textNextTile)
    lda a:.loword(windowOriginColumn)
    sta a:.loword(textCursorColumn)
    lda a:.loword(windowOriginRow)
    sta a:.loword(textCursorRow)
    stz a:.loword(textLine)
    stz a:.loword(printStep)

; Resets the per-line state (textPlaceIndex, textTileSource = $9000, ...).
Print_ResetLine:
    stz a:.loword(textPlaceIndex)
    stz a:.loword(ram_7EA186)
    .i16
    ldx #$9000
    stx a:.loword(textTileSource)
    lda a:.loword(windowWidth)
    sta a:.loword(ram_7EA193)
    .a8
    lda #$68
    sta a:.loword(ram_7EA15B)
    lda #$48
    sta a:.loword(ram_7EA19F)
    rts

; Converts the gold (7E:CC6A, 4 bytes) to decimal (C7:54DB) and points the stream at the
; encoded string in goldText.
Text_BuildGoldString:
    .i16
    ldy #$0000
    .a8
    lda #$04
    ldx #$0000
@loc_C019A1:
    xba
    lda a:.loword(gold),x
    sta a:.loword(goldDigits),y
    inx
    iny
    xba
    dec a
    bne @loc_C019A1
    jsl Gold_ToDecimal
    jsr Text_FormatGoldDigits
    rep #$20
    .a16
    lda #$A1E0
    sta f:textStreamPtr
    sep #$20
    .a8
    lda #$7E
    sta f:textStreamPtr+2
    rts

; Encodes the 6 goldDigits into goldText (leading zeros as spaces, digits $B5+) and appends
; the zero-terminated suffix at C7:7B6A.
Text_FormatGoldDigits:
    .i16
    ldy #$0000
    ldx #$0000
    .a8
    lda #$06
@loc_C019CF:
    xba
    lda a:.loword(goldDigits),y
    iny
    cmp #$00
    bne @firstDigit
    lda #$80
    sta a:.loword(goldText),x
    inx
    xba
    dec a
    bne @loc_C019CF
    iny
    xba
@firstDigit:
    xba
    dey
    inc a
@loc_C019E7:
    xba
    lda a:.loword(goldDigits),y
    iny
    clc
    adc #$B5
    sta a:.loword(goldText),x
    inx
    xba
    dec a
    bne @loc_C019E7
    stz a:.loword(goldText),x
    txy
    ldx #$0000
@appendSuffix:
    lda f:Text_StatusScreen+798,x
    sta a:.loword(goldText),y
    php
    inx
    iny
    plp
    bne @appendSuffix
    rts

Print_Steps:
    .addr .loword(Print_BuildLine)
    .addr .loword(Print_DrawGlyphs)
    .addr .loword(Print_EmptyStep)
    .addr .loword(Print_ConvertGlyphs)
    .addr .loword(Print_OutlineGlyphs)
    .addr .loword(Print_ApplyBackground)
    .addr .loword(Print_PlaceLine)
    .addr .loword(Print_RepeatPlaceLine)
    .addr .loword(Print_EndLine)
    .addr .loword(Print_EndPage)
    .addr .loword(Dialogue_CodeClear)

Text_CodeHandlers:
    .addr .loword(Text_CodeNop)
    .addr .loword(Text_CodeMonsterName)
    .addr .loword(Text_CodeItemName)
    .addr .loword(Text_CodeSpellName)
    .addr .loword(Text_CodeName)
    .addr .loword(Text_CodeOptions)
    .addr .loword(Text_CodeColumn)
    .addr .loword(Text_CodeOption)
    .addr .loword(Text_CodeChoose)
    .addr .loword(Text_CodeColumnB)

SpriteWindow_TextVramAddrs:
    .word $65A0, $6700, $6980, $6B00

SpriteWindow_TextSizes:
    .word $00C0, $0100, $0100, $00C0

; Control code $5A in the dispatcher (after [choose]): runs one Choice_Steps step (choiceStep).
Dialogue_ChoiceStep:
    .a8
    lda #$00
    xba
    lda a:.loword(choiceStep)
    asl a
    tax
    jsr (.loword(Choice_Steps),x)
    rts

; Choice step 0: finds the controller that triggered the event (bit 7 of controllerCharMask,
; controller 0 if none), stores its pad offset in 7E:A182, highlights choice 0.
Choice_Init:
    .i16
    ldx #$0003
@loc_C01A55:
    lda z:controllerCharMask-1,x
    .a8
    and #$80
    bne @loc_C01A5F
    dex
    bne @loc_C01A55
    inx
@loc_C01A5F:
    dex
    lda #$00
    xba
    txa
    asl a
    tax
    stx a:.loword(ram_7EA182)
    stz a:.loword(choiceHighlight)
    jsr Choice_ToggleHighlight
    stz a:.loword(ram_7EA201)
    inc a:.loword(choiceStep)
    rts

; Choice step 1: reads the input.
Choice_Wait:
    jsr Choice_ReadInput
    rts

; Choice step 2: sets dialogueRequests bit 7 (the stream continues at choiceSlotPtr), ends
; the choice and closes the window (dialogueCode = [close]).
Choice_Finish:
    phb
    .a8
    lda #$00
    pha
    plb
    lda #$80
    tsb a:dialogueRequests
    plb
    lda #$02
    trb a:.loword(dialogueWindowFlags)
    stz a:.loword(choiceStep)
    stz a:.loword(dialogueCode)
    lda #TEXT_CODE_CLOSE
    sta a:.loword(dialogueCode)
    rts

; Reads the triggering controller's pad (high byte, once per press, latched in
; dialogueWindowFlags bit 1): exactly B = confirm, Y = cancel, Left / Right = move.
Choice_ReadInput:
    sep #$10
    .i8
    jsl Joy_PollFar
    rep #$10
    .i16
    ldx a:.loword(ram_7EA182)
    lda z:joypadHeld+1,x
    bne @loc_C01AAC
    .a8
    lda #$02
    trb a:.loword(dialogueWindowFlags)
    bra @loc_C01ACE
@loc_C01AAC:
    xba
    lda a:.loword(dialogueWindowFlags)
    bit #$02
    bne @loc_C01ACE
    xba
    cmp #$80
    jsr Choice_Confirm
    cmp #$40
    jsr Choice_Cancel
    cmp #$02
    jsr Choice_MoveLeft
    cmp #$01
    jsr Choice_MoveRight
    lda #$02
    tsb a:.loword(dialogueWindowFlags)
@loc_C01ACE:
    rts

; Confirm (Z set on entry): choiceSlotPtr += 2 * (choice + 1), stream there, next step,
; confirm sound. A preserved.
Choice_Confirm:
    bne @loc_C01AF0
    pha
    rep #$20
    .a16
    lda a:.loword(choiceHighlight)
    and #$00FF
    inc a
    asl a
    clc
    adc a:.loword(choiceSlotPtr)
    sta a:.loword(choiceSlotPtr)
    sta f:textStreamPtr
    sep #$20
    .a8
    inc a:.loword(choiceStep)
    jsr Ui_PlayConfirmSound
    pla
@loc_C01AF0:
    rts

; Cancel (Z set on entry): if the slot after [choose] is not two zero bytes, continues there
; and goes to the next step with the cancel sound. A preserved.
Choice_Cancel:
    bne @loc_C01B1F
    pha
    ldx a:.loword(choiceSlotPtr)
    phb
    lda a:textStreamPtr+2
    pha
    plb
    lda a:ram_7E0000,x
    ora a:ram_7E0001,x
    beq @loc_C01B1D
    rep #$20
    .a16
    lda f:choiceSlotPtr
    sta f:textStreamPtr
    sep #$20
    .a8
    lda f:choiceStep
    inc a
    sta f:choiceStep
    jsr Ui_PlayCancelSound
@loc_C01B1D:
    plb
    pla
@loc_C01B1F:
    rts

; Left (Z set on entry): highlight the previous choice (wraps).
Choice_MoveLeft:
    bne @loc_C01B3A
    pha
    jsr Choice_ToggleHighlight
    lda a:.loword(choiceHighlight)
    dec a
    .a8
    cmp #$FF
    bne @loc_C01B32
    lda a:.loword(choiceCount)
    dec a
@loc_C01B32:
    sta a:.loword(choiceHighlight)
    tay
    jsr Choice_ToggleHighlight
    pla
@loc_C01B3A:
    rts

; Right (Z set on entry): highlight the next choice (wraps).
Choice_MoveRight:
    bne @loc_C01B54
    pha
    jsr Choice_ToggleHighlight
    lda a:.loword(choiceHighlight)
    inc a
    cmp a:.loword(choiceCount)
    bcc @loc_C01B4C
    .a8
    lda #$00
@loc_C01B4C:
    sta a:.loword(choiceHighlight)
    tay
    jsr Choice_ToggleHighlight
    pla
@loc_C01B54:
    rts

; Toggles the highlight of choice choiceHighlight: flips palette bit $08 of the tilemap
; entries between its start and end column on both rows of textLine; cursor sound.
Choice_ToggleHighlight:
    jsr Ui_PlayCursorSound
    .a8
    lda #$00
    xba
    lda a:.loword(choiceHighlight)
    tax
    lda a:.loword(choiceColumns),x
    sta a:.loword(uiScratch)
    lda a:.loword(choiceColumns+1),x
    sec
    sbc a:.loword(uiScratch)
    tay
    stz a:.loword(uiScratch+1)
    lda a:.loword(textLine)
    rep #$20
    .a16
    xba
    lsr a
    clc
    adc #$0044
    clc
    adc a:.loword(uiScratch)
    adc a:.loword(uiScratch)
    tax
    sep #$20
    .a8
@loc_C01B85:
    lda a:.loword(windowTilemap+1),x
    eor #$08
    sta a:.loword(windowTilemap+1),x
    lda a:.loword(windowTilemap+65),x
    eor #$08
    sta a:.loword(windowTilemap+65),x
    inx
    inx
    dey
    bne @loc_C01B85
    lda f:dialogueRequests
    ora #$44
    sta f:dialogueRequests
    rts

; Plays UI sound 6 (confirm). A preserved.
Ui_PlayConfirmSound:
    pha
    .a8
    lda #$06
    bra Ui_PlaySoundKeepA

; Plays UI sound 4 (cursor). A preserved.
Ui_PlayCursorSound:
    pha
    .a8
    lda #$04
    bra Ui_PlaySoundKeepA

; Plays UI sound 5 (cancel). A preserved.
Ui_PlayCancelSound:
    pha
    .a8
    lda #$05

; Plays UI sound A, keeping the A pushed by the caller.
Ui_PlaySoundKeepA:
    jsr Ui_PlaySoundEffect
    pla
    rts

Choice_Steps:
    .addr .loword(Choice_Init)
    .addr .loword(Choice_Wait)
    .addr .loword(Choice_Finish)

; Blanks the cell at (tileRow, tileColumn): Window_PutTile with X = 0.
Window_ClearTile:
    .i16
    ldx #$0000

; Writes tilemap entry X (priority bit $2000 inverted) to windowTilemap at row tileRow
; (1-based), column tileColumn. Out: X = the entry it replaced (priority bit cleared).
; Requests uploads $44. Y and DB preserved.
Window_PutTile:
    phb
    phy
    .a8
    lda #$7E
    pha
    plb
    lda #$00
    xba
    lda a:.loword(tileRow)
    dec a
    rep #$20
    .a16
    asl a
    asl a
    asl a
    asl a
    asl a
    adc a:.loword(tileColumn)
    asl a
    clc
    adc #$9C00
    tay
    lda a:ram_7E0000,y
    pha
    txa
    eor #$2000
    sta a:ram_7E0000,y
    pla
    and #$DFFF
    tax
    sep #$20
    .a8
    ply
    plb
    lda #$44
    jsr Dialogue_RequestUpload
    rts

; Vblank part of the dialogue engine: uploads pending tiles and the window tilemap
; (DMA channel 7) and clears their request bits. JSL, returns RTL; DB = 0.
Dialogue_UploadVram:
    php
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$00
    pha
    plb
    jsr Dialogue_UploadTiles
    jsr Dialogue_UploadTilemap
    lda a:dialogueBgMode
    cmp #$07
    bne @loc_C01C12
    lda #$5A
    bra @loc_C01C14
@loc_C01C12:
    lda #$5E
@loc_C01C14:
    trb a:dialogueRequests
    plb
    plp
    rtl

; Uploads the window tilemap when requested (dialogueRequests bit 6): windowTilemap to
; VRAM $5820, or uiTileStaging to $5800 (dialogueDmaFlags bit 0), dialogueTilemapSize bytes.
Dialogue_UploadTilemap:
    lda a:dialogueBgMode
    .a8
    cmp #$07
    beq @loc_C01C74
    lda a:dialogueDmaFlags
    and #$08
    beq @loc_C01C2B
    jsr Dialogue_ClearTilemapVram
@loc_C01C2B:
    lda a:dialogueRequests
    and #$40
    beq @loc_C01C74
    .i16
    ldx #$5820
    lda a:dialogueDmaFlags
    and #$01
    beq @loc_C01C47
    ldx #$5800
    stx a:VMADDL
    ldx #$9400
    bra @loc_C01C4D
@loc_C01C47:
    stx a:VMADDL
    ldx #$9C00
@loc_C01C4D:
    stx a:A1TL7
    ldx a:dialogueTilemapSize
    stx a:DASL7
    sep #$20
    lda #$01
    sta a:DMAP7
    lda #$18
    sta a:BBAD7
    lda #$7E
    sta a:A1B7
    lda a:dialogueRequests
    and #$BD
    sta a:dialogueRequests
    lda #$80
    sta a:MDMAEN
@loc_C01C74:
    rts

; Clears the window tilemap in VRAM (fixed-source DMA of a zero word to $5820).
Dialogue_ClearTilemapVram:
    lda f:dialogueWindowFlags
    .a8
    and #$01
    bne @loc_C01C82
    lda #$60
    trb a:dialogueRequests
@loc_C01C82:
    lda #$40
    trb a:dialogueRequests
    lda #$08
    trb a:dialogueDmaFlags
    rep #$20
    .a16
    .i16
    ldx #$5820
    stx a:VMADDL
    lda #$0000
    sta f:textGlyphRows
    lda #$9000
    sta a:A1TL7
    lda a:dialogueTilemapSize
    sta a:DASL7
    sep #$20
    .a8
    lda #$09
    sta a:DMAP7
    lda #$18
    sta a:BBAD7
    lda #$7E
    sta a:A1B7
    lda #$80
    sta a:MDMAEN
    rts

; Uploads pending tiles (dialogueRequests bit 1) and the credits tiles (dialogueDmaFlags bit 2).
Dialogue_UploadTiles:
    lda a:dialogueDmaFlags
    .a8
    and #$04
    beq @loc_C01CC8
    jsr Dialogue_UploadCreditsTiles
@loc_C01CC8:
    lda a:dialogueRequests
    and #$02
    beq @loc_C01CDD
    jsr Dialogue_UploadTileRowsMode7
    jsr Dialogue_UploadTileBlock
    lda a:dialogueRequests
    and #$F5
    sta a:dialogueRequests
@loc_C01CDD:
    rts

; BG mode 7 only: uploads two rows of dialogueTileSize bytes from uiTileStaging to
; dialogueTileVram and dialogueTileVram + dialogueTileRowStep.
Dialogue_UploadTileRowsMode7:
    lda a:dialogueBgMode
    .a8
    cmp #$07
    bne @loc_C01D23
    .i16
    ldy #$9400
    ldx a:dialogueTileVram
    lda #$02
@loc_C01CED:
    pha
    phx
    stx a:VMADDL
    ldx a:dialogueTileSize
    stx a:DASL7
    lda #$01
    sta a:DMAP7
    lda #$18
    sta a:BBAD7
    sty a:A1TL7
    lda #$7E
    sta a:A1B7
    lda #$80
    sta a:MDMAEN
    rep #$20
    .a16
    pla
    clc
    adc a:dialogueTileRowStep
    tax
    tya
    clc
    adc a:dialogueTileSize
    tay
    sep #$20
    .a8
    pla
    dec a
    bne @loc_C01CED
@loc_C01D23:
    rts

; Other BG modes: uploads dialogueTileSize bytes from uiTileStaging to dialogueTileVram.
Dialogue_UploadTileBlock:
    lda a:dialogueBgMode
    .a8
    cmp #$07
    beq @loc_C01D51
    ldx a:dialogueTileVram
    stx a:VMADDL
    ldx a:dialogueTileSize
    stx a:DASL7
    lda #$01
    sta a:DMAP7
    lda #$18
    sta a:BBAD7
    .i16
    ldx #$9400
    stx a:A1TL7
    lda #$7E
    sta a:A1B7
    lda #$80
    sta a:MDMAEN
@loc_C01D51:
    rts

; Uploads the staff-roll text tiles (requested by CC:0900 via dialogueDmaFlags bit 2):
; $100 bytes to VRAM $7440 and a fixed fill of $100 bytes to $7540.
Dialogue_UploadCreditsTiles:
    lda f:dialogueDmaFlags
    .a8
    and #$FB
    sta f:dialogueDmaFlags
    .i16
    ldx #$7440
    stx a:VMADDL
    lda #$01
    sta a:DMAP7
    ldx #$9400
    stx a:A1TL7
    jsr Ui_StartVramDma256
    ldx #$7540
    stx a:VMADDL
    lda #$09
    sta a:DMAP7
    ldx #$9500
    stx a:A1TL7

; Starts DMA channel 7 of $100 bytes from bank $7E to VMDATA.
Ui_StartVramDma256:
    .i16
    ldx #$0100
    stx a:DASL7
    .a8
    lda #$18
    sta a:BBAD7
    lda #$7E
    sta a:A1B7
    lda #$80
    sta a:MDMAEN
    rts

; Runs a full-screen menu (BG mode 5) until it is left. JSL, returns RTL.
; In: A = menu mode (Menu_ModeStates: 0 naming, 6 file screen, 7 save, 1-5 from the ring
; menu), X = argument (character to name) -> menuArgument. Installs Menu_Nmi, polls the
; buttons every 4 frames (Menu_DispatchButtons) and changes state when a handler sets
; menuFlags bit 0 (menuNextState, $FF = leave). Restores the NMI vector, dialogueBgMode = 1 and
; menuCharacter on exit. D = 0.
Menu_RunScreen:
    php
    phb
    phd
    sep #$20
    .a8
    rep #$10
    .i16
    phx
    pha
    ldy #$0000
    phy
    pld
    lda f:menuCharacter
    sta f:menuSavedCharacter
    jsr Menu_FadeOut
    jsr Menu_FindCharacterController
    jsl Dialogue_ResetState
    pla
    pha
    jsr Menu_InitScreen
    pla
    rep #$20
    .a16
    and #$00FF
    sep #$20
    .a8
    tax
    lda f:Menu_ModeStates,x
    ply
@enterState:
    sta f:menuState
    sty a:.loword(menuArgument)
    pha
    jsr Menu_FadeOut
    lda #$10
    trb a:.loword(menuModeFlags)
    jsr Menu_EnterState
    lda #$00
    xba
    pla
    asl a
    tax
    jsr (.loword(Menu_StateInits),x)    ; state set-up routine (C7)
    lda #$81
    sta f:NMITIMEN
    jsr Menu_FadeIn
@waitVblankEnd:
    lda f:HVBJOY
    and #$80
    bne @waitVblankEnd
@waitVblankStart:
    lda f:HVBJOY
    and #$80
    beq @waitVblankStart
    jsr Menu_UploadPending
    jsr Menu_CountIdleFrames
    jsr Menu_BlinkSprites
    lda a:.loword(menuPollTimer)
    inc a
    sta a:.loword(menuPollTimer)
    cmp #$04
    bne @checkExit
    stz a:.loword(menuPollTimer)
    jsr Menu_ReadPads
    jsr Menu_DispatchButtons
@checkExit:
    lda a:.loword(menuFlags)
    and #$01
    beq @waitVblankEnd
    lda a:.loword(menuNextState)
    cmp #$FF
    beq @leaveScreen
    sta a:.loword(menuState)
    jmp @enterState
@leaveScreen:
    jsr Menu_FadeOut
    lda a:.loword(menuState)
    cmp #MENU_STATE_SAVE_CONFIRM
    beq @loc_C01E43
    cmp #$03
    beq @loc_C01E43
    lda #UI_SFX_CLOSE
    jsr Ui_PlaySoundEffect
@loc_C01E43:
    lda #$80
    tsb a:.loword(menuFlags)
    jsr Menu_ClearBuffers
    jsr Menu_UploadTilemap
    lda #$80
    trb a:.loword(menuFlags)
    lda #$01
    sta f:NMITIMEN
    rep #$20
    .a16
    lda a:.loword(menuSavedNmiVector+2)
    sta f:nmiVector+2
    lda a:.loword(menuSavedNmiVector)
    sta f:nmiVector
    sep #$20
    .a8
    lda #$01
    sta f:dialogueBgMode
    lda #WINDOW_KIND_DIALOGUE
    sta f:fileListSlot
    sta f:dialogueRequests
    sta f:dialogueFlags
    lda a:.loword(menuSavedCharacter)
    sta f:menuCharacter
    lda f:eventFlags+246
    beq @loc_C01E90
    jsl SetupFrames_C7+2827
@loc_C01E90:
    pld
    plb
    plp
    rtl

; Vblank uploads of the menu: tilemap (or the window preview in the window-edit state)
; when menuFlags bit 1, OAM and CGRAM colour $1E when bit 2.
Menu_UploadPending:
    .a8
    lda #$02
    bit a:.loword(menuFlags)
    beq @loc_C01EAD
    lda a:.loword(menuState)
    cmp #MENU_STATE_WINDOW_EDIT
    bne @loc_C01EAA
    jsr Menu_UploadWindowPreview
    jsr Menu_UploadPreviewTilemap
    bra @loc_C01EAD
@loc_C01EAA:
    jsr Menu_UploadTilemap
@loc_C01EAD:
    lda #$04
    bit a:.loword(menuFlags)
    beq @loc_C01ECB
    jsr Menu_UploadOam
    lda #$1E
    sta f:CGADD
    lda a:.loword(windowPreviewColour)
    sta f:CGDATA
    lda a:.loword(windowPreviewColour+1)
    sta f:CGDATA
@loc_C01ECB:
    lda #$06
    trb a:.loword(menuFlags)
    rts

; Action-grid state: every 10 frames toggles the priority bits of the cursor sprites
; (blinking) and requests the OAM upload.
Menu_BlinkSprites:
    lda a:.loword(menuState)
    .a8
    cmp #MENU_STATE_ACTION_GRID
    bne @loc_C01EFC
    dec a:.loword(ram_7EA19F)
    bne @loc_C01EFC
    lda #$00
    xba
    jsr Menu_GetCursorSprites
@loc_C01EE3:
    lda a:.loword(menuOam+3),x
    eor #$30
    sta a:.loword(menuOam+3),x
    inx
    inx
    inx
    inx
    dey
    bne @loc_C01EE3
    lda #$0A
    sta a:.loword(ram_7EA19F)
    lda #$04
    tsb a:.loword(menuFlags)
@loc_C01EFC:
    rts

; Sets the priority bits of the cursor sprites (ends the blinking).
Menu_RaiseSpritePriority:
    .a8
    lda #$00
    xba
    jsr Menu_GetCursorSprites
@loc_C01F03:
    lda a:.loword(menuOam+3),x
    ora #$30
    sta a:.loword(menuOam+3),x
    inx
    inx
    inx
    inx
    dey
    bne @loc_C01F03
    lda #$04
    tsb a:.loword(menuFlags)
    rts

; Out: X = first OAM offset, Y = count of the cursor sprites of menuCharacter (entry 3
; while editing), from Menu_CursorSprites.
Menu_GetCursorSprites:
    lda a:.loword(menuModeFlags)
    .a8
    bit #$20
    beq @loc_C01F23
    lda #$03
    bra @loc_C01F27
@loc_C01F23:
    lda f:menuCharacter
@loc_C01F27:
    asl a
    tax
    lda f:Menu_CursorSprites,x
    pha
    lda f:Menu_CursorSprites+1,x
    tay
    pla
    tax
    rts

; Fills menuOam with off-screen sprites ($F8,$F8) and clears its high table.
Menu_HideAllSprites:
    .i16
    ldx #$0000
    ldy #$0080
    rep #$20
    .a16
    lda #$F8F8
@loc_C01F41:
    sta a:.loword(menuOam),x
    inx
    inx
    stz a:.loword(menuOam),x
    inx
    inx
    dey
    bne @loc_C01F41
    sep #$20
    .a8
    ldy #$0020
@loc_C01F53:
    stz a:.loword(menuOam),x
    inx
    dey
    bne @loc_C01F53
    rts

; DMA menuOam ($220 bytes) to OAM.
Menu_UploadOam:
    phb
    .a8
    lda #$00
    pha
    plb
    .i16
    ldx #$0000
    stx a:.loword(effectTileBuffer+258)
    lda #$00
    sta a:.loword(effectTileBuffer+9072)
    lda #$04
    sta a:.loword(effectTileBuffer+9073)
    ldx #$9C00
    stx a:.loword(effectTileBuffer+9074)
    lda #$7E
    sta a:.loword(effectTileBuffer+9076)
    ldx #$0220
    stx a:.loword(effectTileBuffer+9077)
    lda #$80
    sta a:.loword(effectTileBuffer+8715)
    plb
    rts

; Clears menuFlags bit 7, menuNmiCount and menuPollTimer.
Menu_ClearTimers:
    .a8
    lda #$80
    trb a:.loword(menuFlags)
    lda #$00
    sta a:.loword(menuNmiCount)
    xba
    stz a:.loword(menuPollTimer)
    rts

; Loads the menu graphics: $400 bytes C7:FC00 -> VRAM $4000, 32 colours C7:FBE0 -> CGRAM
; $20, and $800 bytes built from C7:77E5 -> VRAM $4800.
Menu_LoadGraphics:
    rep #$20
    .a16
    lda #$4000
    sta f:VMADDL
    lda #$0400
    sta a:.loword(uiDmaSize)
    lda #$FC00
    sta a:.loword(uiDmaSource)
    sep #$20
    .a8
    jsr Menu_DmaVramFromRom
    lda #$20
    sta f:CGADD
    .i16
    ldx #$FBE0
    stx a:.loword(uiDmaSource)
    ldx #$0020
    stx a:.loword(uiDmaSize)
    jsr Menu_DmaCgramFromRom
    ldy #$0000
    lda #$08
    sta a:.loword(uiLoopCount2)
@loc_C01FCE:
    lda #$08
    sta a:.loword(ram_7EA171)
@loc_C01FD3:
    phy
    jsr Menu_CopyTileStrip
    rep #$20
    .a16
    pla
    clc
    adc #$0008
    tay
    sep #$20
    .a8
    dec a:.loword(ram_7EA171)
    bne @loc_C01FD3
    rep #$20
    .a16
    tya
    clc
    adc #$00C0
    tay
    sep #$20
    .a8
    dec a:.loword(uiLoopCount2)
    bne @loc_C01FCE
    rep #$20
    .a16
    lda #$4800
    sta f:VMADDL
    lda #$0800
    sta a:.loword(uiDmaSize)
    lda #$9000
    sta a:.loword(uiDmaSource)
    sep #$20
    .a8
    jsr Menu_DmaVramFromRam
    rts
