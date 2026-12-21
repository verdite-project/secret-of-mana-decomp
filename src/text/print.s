; text/print.s
; C0:113F-C0:151A
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Print_BuildLine, Print_DrawGlyphs, Print_EmptyStep, Print_ConvertGlyphs, Print_OutlineGlyphs
.export Print_PlaceLine, Print_RepeatPlaceLine, Print_EndLine, Print_EndPage, Dialogue_CodeClear
.export Print_NewLine, Print_ApplyBackground

; Print step 0: builds the next row of text (Text_BuildLine); the engine owns the stream.
Print_BuildLine:
    lda f:dialogueRequests
    .a8
    ora #DIALOGUE_REQ_STREAM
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

; Print step 4: adds the outline and clears uiDmaSize and textBufferPos (Text_BuildLine sets textBufferPos
; again before reading it).
Print_OutlineGlyphs:
    jsr Text_AddOutline
    .i16
    ldx #$0000
    stx a:.loword(uiDmaSize)
    stx a:.loword(textBufferPos)
    inc a:.loword(printStep)
    rts

; Print step 6: places the row's characters in the window and queues their tiles.
; Dialogue window: one character per frame (Print_QueueCharUpload, Print_PlaceNextChar),
; then falls through into Print_RepeatPlaceLine; other windows: Print_PlaceWholeLine; sprite
; window: Print_PlaceLineSpriteWindow.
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

; Print step 7: goes back to step 6 until the row is placed (printStep reaches 8), and
; requests uploads $66. Print_PlaceWholeLine queues the whole row (Print_QueueLineUpload)
; and places all characters; Print_PlaceLineSpriteWindow hides the window object, uploads
; the next part (SpriteWindow_UploadTextPart) and requests $57.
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
@placeChars:
    jsr Print_PlaceNextChar
    lda a:.loword(printStep)
    .a8
    cmp #$08
    bne @placeChars
    inc a:.loword(printStep)

Print_RequestLineUploads:
    .a8
    lda #DIALOGUE_REQ_TILES|DIALOGUE_REQ_UPLOAD|DIALOGUE_REQ_WINDOW|DIALOGUE_REQ_TILEMAP
    ora f:dialogueRequests
    sta f:dialogueRequests
    bra Print_PlaceLineSpriteWindowDone

Print_PlaceLineSpriteWindow:
    rep #$20
    .a16
    lda f:windowObjectPtr
    tax
    sep #$20
    .a8
    stz a:$0000,x
    jsr SpriteWindow_UploadTextPart
    lda #$57
    jsr Dialogue_RequestUpload

Print_PlaceLineSpriteWindowDone:
    rts

; Sprite window: copies a quarter of the row's tiles and queues its upload
; (SpriteWindow_TextVramAddrs/Sizes); after four quarters advances printStep by 2.
SpriteWindow_UploadTextPart:
    .a8
    lda #$06
    xba
    lda a:.loword(textPlaceIndex)
    beq @storeRowCount
    cmp #$03
    beq @storeRowCount
    lda #$08
    xba
@storeRowCount:
    xba
    sta a:.loword(uiLoopCount)
    pha
    ldy a:.loword(textTileSource)
    .i16
    ldx #.loword(uiTileStaging)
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
    bne @done
    stz a:.loword(textPlaceIndex)
    inc a:.loword(printStep)
    inc a:.loword(printStep)
@done:
    rts

; Copies uiLoopCount blocks of 16 bytes from Y to X; after each block zeroes the next 16
; bytes at X (Ui_Clear16Bytes) and skips 16 source bytes. Out: X, Y advanced.
SpriteWindow_CopyTextRows:
    .a8
    lda #$10
@copyByte:
    xba
    lda a:$0000,y
    sta a:$0000,x
    inx
    iny
    xba
    dec a
    bne @copyByte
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

; Print step 8: ends a row (printStep, swTileFlags = 0, textTileSource = textGlyphRows).
; Goes to step 9 when the page ended (dialogueFlags bit 7) or the row was full on the last
; text row of the window; otherwise moves to the next row when it was full and fetches
; more text (dialogueCode = 0). Sprite window: step 9 with dialogueCode = $53.
Print_EndLine:
    stz a:.loword(printStep)
    stz a:.loword(swTileFlags)
    .i16
    ldx #.loword(textGlyphRows)
    stx a:.loword(textTileSource)
    lda f:dialogueFlags
    .a8
    bit #DIALOGUE_PAGE_ENDED
    bne @endPage
    and #DIALOGUE_ROW_FULL
    beq @fetchMore
    lda f:dialogueFlags
    and #$FF ^ DIALOGUE_ROW_FULL
    sta f:dialogueFlags
    lda a:.loword(windowHeight)
    lsr a
    dec a
    cmp a:.loword(textLine)
    bne @nextLine
    sta a:.loword(textLine)
@endPage:
    lda #$09
    sta a:.loword(printStep)
    bra @done
@nextLine:
    inc a:.loword(textLine)
@fetchMore:
    stz a:.loword(dialogueCode)
    lda f:dialogueBgMode
    cmp #$07
    bne @done
    lda #$09
    sta a:.loword(printStep)
    lda #TEXT_CODE_PRINT
    sta a:.loword(dialogueCode)
@done:
    rts

; Print step 9: ends a page: sets dialogueFlags bits 4 and 6 (the next text clears it).
; After [choose] (bit 7) clears bits 6-7 and continues with the choice (dialogueCode = $5A,
; choiceStep = 0); otherwise ends the code and returns from the gold window
; (Dialogue_RestoreStream). Sprite window: SpriteWindow_Show. printStep = 0.
Print_EndPage:
    stz a:.loword(windowClearStep)
    stz a:.loword(windowCloseStep)
    lda f:dialogueFlags
    .a8
    ora #DIALOGUE_KEEP_POSITION|DIALOGUE_PAGE_CLEAR
    sta f:dialogueFlags
    lda f:dialogueFlags
    and #DIALOGUE_PAGE_ENDED
    beq @restoreStream
    lda f:dialogueFlags
    and #$FF ^ (DIALOGUE_PAGE_CLEAR|DIALOGUE_PAGE_ENDED)
    sta f:dialogueFlags
    lda #TEXT_CODE_CHOOSE_STEP
    sta a:.loword(dialogueCode)
    stz a:.loword(choiceStep)
    bra @checkSpriteWindow
@restoreStream:
    stz a:.loword(dialogueCode)
    jsr Dialogue_RestoreStream
@checkSpriteWindow:
    lda f:dialogueBgMode
    cmp #$07
    bne @done
    jsr SpriteWindow_Show
@done:
    stz a:.loword(printStep)
    rts

; Control code $52 [clear] (also print step 10): runs one step (windowClearStep) of
; Window_ClearSteps, or in BG mode 7 sets spriteWindowClearing and runs SpriteWindow_ClearSteps
; by windowOpenStep.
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
    bra @done
@spriteWindow:
    lda #$01
    sta a:.loword(spriteWindowClearing)
    lda a:.loword(windowOpenStep)
    asl a
    tax
    jsr (.loword(SpriteWindow_ClearSteps),x)
@done:
    rts

; Sprite window: shows the window object (byte 0 = 1) while Dialogue_Update runs,
; otherwise writes its sprites.
SpriteWindow_Show:
    lda f:dialogueUpdating
    beq @writeOam
    rep #$20
    .a16
    lda f:windowObjectPtr
    tax
    sep #$20
    .a8
    lda #$01
    sta a:$0000,x
    bra @done
@writeOam:
    jsr SpriteWindow_WriteOam
@done:
    rts

; Copies the 8 sprites of the window object (windowObjectSprites) to oamBuffer+$0C-$2B
; (x - $98) and sets their high-table bits, if the object is not active.
SpriteWindow_WriteOam:
    rep #$20
    .a16
    lda f:windowObjectPtr
    tax
    lda a:$0000,x
    and #$00FF
    bne @done
    lda f:windowObjectSprites
    tay
    sep #$20
    .a8
    .i16
    ldx #$0028
    lda #$08
@copySprite:
    xba
    lda a:$0001,y
    sec
    sbc #$98
    sta f:oamBuffer+OamEntry::posX,x
    lda a:$0002,y
    sta f:oamBuffer+OamEntry::posY,x
    lda a:$0003,y
    sta f:oamBuffer+OamEntry::tile,x
    lda a:$0004,y
    sta f:oamBuffer+OamEntry::attr,x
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
    bne @copySprite
    lda f:oamHighBuffer
    ora #$80
    sta f:oamHighBuffer
    lda #$AA
    sta f:oamHighBuffer+1
    lda f:oamHighBuffer+2
    ora #$2A
    sta f:oamHighBuffer+2
@done:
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
    beq @checkTextEnd
    and #$7F
    cmp a:.loword(textCharsPlaced)
    beq Print_NewLine
    bra Print_PlaceNextCharDone
@checkTextEnd:
    and #$7F
    cmp a:.loword(textCharsPlaced)
    bne Print_PlaceNextCharDone
    inc a:.loword(printStep)
    bra Print_PlaceNextCharDone

; Moves the text cursor to the start of the next line (two tile rows down), marks the row
; full (dialogueFlags bit 0), advances printStep, sets textVramAddr = $4000 + 8 *
; textNextTile and resets the per-line state (Print_ResetLine).
Print_NewLine:
    lda f:dialogueFlags
    .a8
    ora #DIALOGUE_ROW_FULL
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
    lda a:.loword(printVramStep)
    and #$00FF
    clc
    adc a:.loword(textVramAddr)
    sta a:.loword(textVramAddr)
    sep #$20
    .a8
    rts

; textTileSource += $20; dialogueTileSize = $20; printVramStep = $10.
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
    sta a:.loword(printVramStep)
    rts

; Copies the next character's two 16-byte tiles from textTileSource to uiTileStaging.
Print_CopyCharTiles:
    .a8
    lda #$02
    sta a:.loword(copyBlockCount)
    ldy a:.loword(textTileSource)
    .i16
    ldx #.loword(uiTileStaging)
    jsr Ui_CopyBlocks16
    rts

; Copies the whole row ($380 bytes of textGlyphRows) to uiTileStaging and queues it for VRAM
; $4910 ($4F00, $200 bytes, for the gold window); sets textVramAddr = $4AD0,
; printVramStep = 0, textTileSource = textGlyphRows and textPlaceIndex = 0.
Print_QueueLineUpload:
    .a8
    lda #$38
    sta a:.loword(copyBlockCount)
    .i16
    ldy #.loword(textGlyphRows)
    ldx #.loword(uiTileStaging)
    jsr Ui_CopyBlocks16
    rep #$20
    .a16
    lda #$4910
    sta f:dialogueTileVram
    clc
    adc #$01C0
    sta a:.loword(textVramAddr)
    lda #$0000
    sta a:.loword(printVramStep)
    lda #$0380
    jsr Window_SetUploadSize
    lda #.loword(textGlyphRows)
    sta a:.loword(textTileSource)
    lda a:.loword(windowKind)
    and #$00FF
    cmp #WINDOW_KIND_GOLD
    bne @done
    ldx #$4F00
    stx a:dialogueTileVram
    lda #$0200
    jsr Window_SetUploadSize
@done:
    sep #$20
    .a8
    stz a:.loword(textPlaceIndex)
    rts

; Copies copyBlockCount blocks of 16 bytes from Y to X. DB = $7E. Out: X, Y advanced.
Ui_CopyBlocks16:
    .a8
    lda #$10
@copyByte:
    xba
    lda a:$0000,y
    sta a:$0000,x
    inx
    iny
    xba
    dec a
    bne @copyByte
    dec a:.loword(copyBlockCount)
    bne Ui_CopyBlocks16
    rts

; Zeroes 16 bytes at X (A 16-bit inside). Out: X += 16.
Ui_Clear16Bytes:
    rep #$20
    .a16
    lda #$0008
@clearWord:
    stz a:$0000,x
    inx
    inx
    dec a
    bne @clearWord
    sep #$20
    .a8
    rts

; Print step 5: merges the row's tiles with the window background pattern. One-line
; window: also loads the colours and requests upload bit 5.
Print_ApplyBackground:
    lda f:dialogueBgMode
    .a8
    cmp #$07
    bne @blend
    jsr Window_AdvanceOpenStep
    dec a:.loword(windowOpenStep)
@blend:
    jsr Text_GetPatternOffset
    jsr Text_BlendUpperTiles
    jsr Text_BlendLowerTiles
    inc a:.loword(printStep)
    lda a:.loword(windowKind)
    cmp #WINDOW_KIND_SINGLE_LINE
    bne @done
    jsr Window_LoadColours
    lda f:dialogueRequests
    ora #DIALOGUE_REQ_WINDOW
    sta f:dialogueRequests
@done:
    rts
