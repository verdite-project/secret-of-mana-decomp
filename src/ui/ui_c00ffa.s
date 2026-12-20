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
    beq @setRequest
    lda f:dialogueWindowFlags
    bit #$01
    bne @setRequest
    lda f:windowKind
    cmp #WINDOW_KIND_SINGLE_LINE
    beq @done
@setRequest:
    xba
    tsb a:dialogueRequests
@done:
    plb
    rts

; Takes the current set-up object (setupCurObject) as the sprite window object: clears its
; byte 0, stores it in windowObjectPtr (setupCurPieces in windowObjectSprites) and
; initialises its fields. DB = $7E, X 16-bit.
Dialogue_BindWindowObject:
    sep #$20
    .a8
    ldx a:setupCurObject
    stz a:$0000,x
    rep #$20
    .a16
    txa
    sta f:windowObjectPtr
    lda a:setupCurPieces
    sta f:windowObjectSprites
    lda #$07FF
    sta a:$0022,x
    lda #$0068
    sta a:$002B,x
    stz a:$0032,x
    lda #$017A
    sta a:$009A,x
    stz a:$009C,x
    lda #$0001
    sta a:$009E,x
    sep #$20
    .a8
    sta a:$000B,x
    lda #$CA
    sta a:$00A2,x
    rts

; Clears the window: dialogueRequests/Flags/RequestLog = 0 (stored with the caller's A
; width), windowTilemap cleared ($536 bytes), tilemap upload requested ($44), gold window
; closed, Dialogue_ResetState. JSL, returns RTL; P and DB preserved.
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
@clearTilemap:
    stz a:.loword(windowTilemap-1),x
    dex
    bne @clearTilemap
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
    beq @runStep
    lda f:dialogueFlags
    and #$BF
    sta f:dialogueFlags
    lda #TEXT_CODE_CLEAR
    sta a:.loword(dialogueCode)
    bra @done
@runStep:
    lda #$00
    xba
    lda a:.loword(printStep)
    asl a
    tax
    jsr (.loword(Print_Steps),x)
@done:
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

; Print step 4: adds the outline and clears uiDmaSize and uiScratch (Text_BuildLine sets uiScratch
; again before reading it).
Print_OutlineGlyphs:
    jsr Text_AddOutline
    .i16
    ldx #$0000
    stx a:.loword(uiDmaSize)
    stx a:.loword(uiScratch)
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
    lda #$66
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
    ldx #$9000
    stx a:.loword(textTileSource)
    lda f:dialogueFlags
    .a8
    bit #$80
    bne @endPage
    and #$01
    beq @fetchMore
    lda f:dialogueFlags
    and #$FE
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
    ora #$50
    sta f:dialogueFlags
    lda f:dialogueFlags
    and #$80
    beq @restoreStream
    lda f:dialogueFlags
    and #$3F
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
    sta f:oamBuffer,x
    lda a:$0002,y
    sta f:oamBuffer+1,x
    lda a:$0003,y
    sta f:oamBuffer+2,x
    lda a:$0004,y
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
    lda a:.loword(printTileCount)
    and #$00FF
    clc
    adc a:.loword(textVramAddr)
    sta a:.loword(textVramAddr)
    sep #$20
    .a8
    rts

; textTileSource += $20; dialogueTileSize = $20; printTileCount = $10.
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
    sta a:.loword(printTileCount)
    rts

; Copies the next character's two 16-byte tiles from textTileSource to uiTileStaging.
Print_CopyCharTiles:
    .a8
    lda #$02
    sta a:.loword(copyBlockCount)
    ldy a:.loword(textTileSource)
    .i16
    ldx #$9400
    jsr Ui_CopyBlocks16
    rts

; Copies the whole row ($380 bytes of textGlyphRows) to uiTileStaging and queues it for VRAM
; $4910 ($4F00, $200 bytes, for the gold window); sets textVramAddr = $4AD0,
; printTileCount = 0, textTileSource = textGlyphRows and textPlaceIndex = 0.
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
    sta a:.loword(printTileCount)
    lda #$0380
    jsr Window_SetUploadSize
    lda #.loword(textGlyphRows)
    sta a:.loword(textTileSource)
    lda a:.loword(windowKind)
    and #$00FF
    cmp #$0002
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
    ora #$20
    sta f:dialogueRequests
@done:
    rts

; Merges the upper tiles of the 28 character cells with the pattern (14 calls of
; Text_BlendTilePair from Y = 0); branches into Text_BlendTileRow.
Text_BlendUpperTiles:
    .i16
    ldy #$0000
    .a8
    lda #$0E
    bra Text_BlendTileRow

; Merges the lower tiles of the 28 character cells with the pattern (from Y = $10).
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

; Merges two text tiles (at uiTileStaging+Y and +Y+$20) with the pattern tile at
; Gfx_TextBlendMasks + swInteriorIndex into textGlyphRows: plane 0 = (pattern & ~text0) |
; text0, plane 1 = (pattern & ~text0) | text1. Out: Y += $30, X clobbered.
Text_BlendTilePair:
    .a8
    lda #$08
    sta a:.loword(uiLoopCount)
    ldx a:.loword(swInteriorIndex)
@upperRows:
    lda #$FF
    sec
    sbc a:.loword(uiTileStaging),y
    pha
    and f:Gfx_TextBlendMasks,x
    ora a:.loword(uiTileStaging),y
    sta a:.loword(textGlyphRows),y
    inx
    iny
    pla
    and f:Gfx_TextBlendMasks,x
    ora a:.loword(uiTileStaging),y
    sta a:.loword(textGlyphRows),y
    inx
    iny
    dec a:.loword(uiLoopCount)
    bne @upperRows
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
    ldx a:.loword(swInteriorIndex)
@lowerRows:
    lda #$FF
    sec
    sbc a:.loword(uiTileStaging),y
    pha
    and f:Gfx_TextBlendMasks,x
    ora a:.loword(uiTileStaging),y
    sta a:.loword(textGlyphRows),y
    iny
    inx
    pla
    and f:Gfx_TextBlendMasks,x
    ora a:.loword(uiTileStaging),y
    sta a:.loword(textGlyphRows),y
    iny
    inx
    dec a:.loword(uiLoopCount)
    bne @lowerRows
    rts

; swInteriorIndex = windowPatterns[windowStyle] * $80 (offset of the pattern tiles); Y = $9400.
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
    sta a:.loword(swInteriorIndex)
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
@nextGlyph:
    lda #$0C
@copyGlyphRow:
    xba
    lda a:.loword(textGlyphRows),y
    sta a:.loword(uiTileStaging+4),x
    sta a:.loword(uiTileStaging+5),x
    inx
    inx
    iny
    xba
    dec a
    bne @copyGlyphRow
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    dec a:.loword(uiLoopCount2)
    bne @nextGlyph
    ldx #$0000
    ldy #$0000
    lda #$20
    sta a:.loword(uiLoopCount2)
@nextCell:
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
@orGlyphRow:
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
    bne @orGlyphRow
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    dec a:.loword(uiLoopCount2)
    bne @nextCell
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
@nextGlyph:
    lda #$0C
@outlineRow:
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
    bne @outlineRow
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    dec a:.loword(uiLoopCount2)
    bne @nextGlyph
    rts

; RTS: does nothing. Called by print step 2 (Print_EmptyStep) and by Menu_RenderTextLine.
Print_NoOp:
    rts

; Draws the 32 characters of textLineBuffer as 12-byte glyphs from Gfx_DialogueFont (code -
; $80) into textGlyphRows. An empty row (outside BG mode 5) starts a new line instead
; (Print_NewLine, then printStep = 7).
Text_DrawLineGlyphs:
    lda a:.loword(textColumn)
    .a8
    and #$7F
    bne @drawGlyphs
    lda f:dialogueBgMode
    cmp #$05
    beq @drawGlyphs
    jsr Print_NewLine
    lda #$07
    sta a:.loword(printStep)
    bra @done
@drawGlyphs:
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
    sta a:.loword(uiTemp3)
    asl a
    clc
    adc a:.loword(uiTemp3)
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
@done:
    rts

; Builds the next text row in textLineBuffer (filled with $80 first) from the stream:
; characters $80-$D2, letter pairs $5F-$7E and $D3-$FF (Text_PairTable), $7F line break,
; codes $53-$5C through Text_CodeHandlers (X, the buffer position, is kept in textBufferPos
; so a handler can move it; $53-$57 set dialogueFlags bit 3). Any other code sets
; menuModeFlags bit 0 and ends a sub-string (back to textSavedStream + 1) or stops before
; the byte. Also stops at the end of the row (Text_PutChar), at a line break or when the
; page ended. Out: textStreamPtr advanced, textCharsPlaced = 0. DB = the stream bank while
; reading, restored at the end.
Text_BuildLine:
    .i16
    ldx #$0000
    .a8
    lda #$80
@clearBuffer:
    sta a:.loword(textLineBuffer),x
    inx
    cpx #$0021
    bne @clearBuffer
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
    beq @readByte
    brl Text_EndLineBreak
@readByte:
    lda a:$0000,y
    iny
    cmp #$7F
    bne @classifyByte
    brl Text_EndLineBreak
@classifyByte:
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
    lda f:Text_PairTable,x
    sta f:textPairChars
    plx
    sep #$20
    .a8
    jsr Text_PutChar
    lda f:textPairChars+1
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
    bcs @runHandler
    lda f:dialogueFlags
    ora #$08
    sta f:dialogueFlags
@runHandler:
    pla
    rep #$20
    .a16
    pha
    txa
    sta f:textBufferPos
    pla
    and #$00FF
    asl a
    tax
    jsr (.loword(Text_CodeHandlers),x)
    rep #$20
    lda f:textBufferPos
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
    lda f:textLineFullEnds
    bne Text_EndLine
    .a8
    lda #$00
    sta f:textLineUnused
    inc a
    sta f:textLineFullEnds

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
    sta a:textStreamPtr
    sep #$20
    .a8
    stz a:.loword(textCharsPlaced)
    rts

; Stores character A at textLineBuffer+X and counts the column. When the row is full,
; branches to Text_LineFull, which drops Text_PutChar's return address so Text_BuildLine
; ends the row; inside a sub-string it first marks the row full and returns to the saved
; stream position (textSavedStream + 1).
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
    bne @done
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
@done:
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

; Code $57 nn: prints the 12-byte name record nn (characterNames + 12 * nn) through a copy in
; textNameCopy (zero-terminated), saving the stream position in textSavedStream.
; Out: Y = textStreamPtr = start of the copy, DB = $7E. Uses textRowVramStep as scratch.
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
@copyName:
    xba
    lda a:.loword(characterNames),x
    sta a:.loword(textNameCopy),y
    inx
    iny
    xba
    dec a
    bne @copyName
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

; Code $59 nn [col]: continues at column nn of the row (textColumn and textBufferPos, the
; buffer position Text_BuildLine reloads into X). A 16-bit.
Text_CodeColumn:
    lda a:$0000,y
    iny
    .a16
    and #$00FF
    sta f:textColumn
    sta f:textBufferPos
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
    beq @dropParen
    pla
    bra @storeColumn
@dropParen:
    pla
    dec a
@storeColumn:
    sep #$20
    .a8
    tyx
    sta f:choiceColumns,x
    rep #$20
    .a16
    ply
    plx
    rts

; textColumn = textBufferPos = A (the column to continue at). DB saved.
Text_SetColumn:
    phb
    pha
    .a8
    lda #$7E
    pha
    plb
    pla
    sta a:.loword(textColumn)
    sta a:.loword(textBufferPos)
    plb
    rts

; Redirects the stream to entry choiceSlotPtr + 2 * nn of the EventScripts_High pointer
; table (CA:0000), saving the operand position in textSavedStream (Text_BuildLine resumes
; at +1). Out: Y = new offset, DB = $CA (textStreamPtr+2 is not changed).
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

; Resets the print cursor: textVramAddr = $4910 (sprite window $65A0 one-line / $6590),
; textNextTile = $122 ($1E0 for the gold window), cursor = window origin, textLine = 0,
; printStep = 0; falls through into Print_ResetLine.
Print_ResetCursor:
    .i16
    ldx #$4910
    lda f:dialogueBgMode
    .a8
    cmp #$07
    bne @setVramAddr
    ldx #$65A0
    lda a:.loword(windowKind)
    cmp #WINDOW_KIND_SINGLE_LINE
    beq @setVramAddr
    ldx #$6590
@setVramAddr:
    stx a:.loword(textVramAddr)
    ldx #$0122
    lda a:.loword(windowKind)
    cmp #WINDOW_KIND_GOLD
    bne @setNextTile
    ldx #$01E0
@setNextTile:
    stx a:.loword(textNextTile)
    lda a:.loword(windowOriginColumn)
    sta a:.loword(textCursorColumn)
    lda a:.loword(windowOriginRow)
    sta a:.loword(textCursorRow)
    stz a:.loword(textLine)
    stz a:.loword(printStep)

; Resets the per-line state: textPlaceIndex and swRowFlags = 0, textTileSource =
; textGlyphRows, and the write-only cells printWidthUnused, printUnusedA/B.
Print_ResetLine:
    stz a:.loword(textPlaceIndex)
    stz a:.loword(swRowFlags)
    .i16
    ldx #$9000
    stx a:.loword(textTileSource)
    lda a:.loword(windowWidth)
    sta a:.loword(printWidthUnused)
    .a8
    lda #$68
    sta a:.loword(printUnusedB)
    lda #$48
    sta a:.loword(printUnusedA)
    rts

; Copies the 4 bytes of gold to goldDigits, converts them to decimal (Gold_ToDecimal),
; encodes the digits (Text_FormatGoldDigits) and points textStreamPtr at goldText (bank $7E).
Text_BuildGoldString:
    .i16
    ldy #$0000
    .a8
    lda #$04
    ldx #$0000
@copyGold:
    xba
    lda a:.loword(gold),x
    sta a:.loword(goldDigits),y
    inx
    iny
    xba
    dec a
    bne @copyGold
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

; Encodes the 6 goldDigits into goldText (leading zeros as spaces $80, at least one digit,
; digits $B5+) and appends the zero-terminated suffix at Text_StatusScreen+798.
Text_FormatGoldDigits:
    .i16
    ldy #$0000
    ldx #$0000
    .a8
    lda #$06
@skipLeadingZero:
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
    bne @skipLeadingZero
    iny
    xba
@firstDigit:
    xba
    dey
    inc a
@putDigit:
    xba
    lda a:.loword(goldDigits),y
    iny
    clc
    adc #$B5
    sta a:.loword(goldText),x
    inx
    xba
    dec a
    bne @putDigit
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

; Choice step 0: finds the controller that triggered the event (the highest of the three
; controllerCharMask bytes with bit 7, controller 0 if none), stores its joypad offset
; (2 * controller) in swInteriorIndex, highlights choice 0 and clears menuPollTimer.
Choice_Init:
    .i16
    ldx #$0003
@findTrigger:
    lda z:controllerCharMask-1,x
    .a8
    and #$80
    bne @storePad
    dex
    bne @findTrigger
    inx
@storePad:
    dex
    lda #$00
    xba
    txa
    asl a
    tax
    stx a:.loword(swInteriorIndex)
    stz a:.loword(choiceHighlight)
    jsr Choice_ToggleHighlight
    stz a:.loword(menuPollTimer)
    inc a:.loword(choiceStep)
    rts

; Choice step 1: reads the input.
Choice_Wait:
    jsr Choice_ReadInput
    rts

; Choice step 2: sets dialogueRequests bit 7 (the stream continues at choiceSlotPtr), clears
; the input latch (dialogueWindowFlags bit 1), ends the choice and closes the window
; (dialogueCode = [close]).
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

; Reads the triggering controller's pad (high byte of joypadHeld, once per press, latched in
; dialogueWindowFlags bit 1): exactly B = confirm, Y = cancel, Left / Right = move. Each
; handler is called with the Z flag of its compare and keeps A.
Choice_ReadInput:
    sep #$10
    .i8
    jsl Joy_PollFar
    rep #$10
    .i16
    ldx a:.loword(swInteriorIndex)
    lda z:joypadHeld+1,x
    bne @checkLatch
    .a8
    lda #$02
    trb a:.loword(dialogueWindowFlags)
    bra @done
@checkLatch:
    xba
    lda a:.loword(dialogueWindowFlags)
    bit #$02
    bne @done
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
@done:
    rts

; Confirm (Z set on entry): choiceSlotPtr += 2 * (choice + 1), stream there, next step,
; confirm sound. A preserved.
Choice_Confirm:
    bne @done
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
@done:
    rts

; Cancel (Z set on entry): if the slot after [choose] is not two zero bytes, continues there
; and goes to the next step with the cancel sound. A preserved.
Choice_Cancel:
    bne @done
    pha
    ldx a:.loword(choiceSlotPtr)
    phb
    lda a:textStreamPtr+2
    pha
    plb
    lda a:$0000,x
    ora a:$0001,x
    beq @restoreBank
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
@restoreBank:
    plb
    pla
@done:
    rts

; Left (Z set on entry): highlight the previous choice (wraps).
Choice_MoveLeft:
    bne @done
    pha
    jsr Choice_ToggleHighlight
    lda a:.loword(choiceHighlight)
    dec a
    .a8
    cmp #$FF
    bne @storeHighlight
    lda a:.loword(choiceCount)
    dec a
@storeHighlight:
    sta a:.loword(choiceHighlight)
    tay
    jsr Choice_ToggleHighlight
    pla
@done:
    rts

; Right (Z set on entry): highlight the next choice (wraps).
Choice_MoveRight:
    bne @done
    pha
    jsr Choice_ToggleHighlight
    lda a:.loword(choiceHighlight)
    inc a
    cmp a:.loword(choiceCount)
    bcc @storeHighlight
    .a8
    lda #$00
@storeHighlight:
    sta a:.loword(choiceHighlight)
    tay
    jsr Choice_ToggleHighlight
    pla
@done:
    rts

; Toggles the highlight of choice choiceHighlight: flips bit 3 of the high byte (palette) of the
; windowTilemap entries from its start column (choiceStartColumn) to its end column on both
; tile rows of textLine; requests the tilemap upload ($44); cursor sound.
Choice_ToggleHighlight:
    jsr Ui_PlayCursorSound
    .a8
    lda #$00
    xba
    lda a:.loword(choiceHighlight)
    tax
    lda a:.loword(choiceColumns),x
    sta a:.loword(choiceStartColumn)
    lda a:.loword(choiceColumns+1),x
    sec
    sbc a:.loword(choiceStartColumn)
    tay
    stz a:.loword(choiceStartColumn+1)
    lda a:.loword(textLine)
    rep #$20
    .a16
    xba
    lsr a
    clc
    adc #$0044
    clc
    adc a:.loword(choiceStartColumn)
    adc a:.loword(choiceStartColumn)
    tax
    sep #$20
    .a8
@flipEntry:
    lda a:.loword(windowTilemap+1),x
    eor #$08
    sta a:.loword(windowTilemap+1),x
    lda a:.loword(windowTilemap+65),x
    eor #$08
    sta a:.loword(windowTilemap+65),x
    inx
    inx
    dey
    bne @flipEntry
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
    lda a:$0000,y
    pha
    txa
    eor #$2000
    sta a:$0000,y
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
; (DMA channel 7), then clears dialogueRequests bits 1-4 and 6 (bits 1, 3, 4, 6 in BG
; mode 7). JSL, returns RTL; DB = 0 inside, P and DB preserved.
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
    bne @normalMode
    lda #$5A
    bra @clearRequests
@normalMode:
    lda #$5E
@clearRequests:
    trb a:dialogueRequests
    plb
    plp
    rtl

; Uploads the window tilemap (not in BG mode 7): first clears it in VRAM when dialogueDmaFlags
; bit 3 (Dialogue_ClearTilemapVram); then, when dialogueRequests bit 6, DMAs
; dialogueTilemapSize bytes of windowTilemap to VRAM $5820, or of uiTileStaging to $5800
; (dialogueDmaFlags bit 0), and clears request bits 1 and 6. DB = 0.
Dialogue_UploadTilemap:
    lda a:dialogueBgMode
    .a8
    cmp #$07
    beq @done
    lda a:dialogueDmaFlags
    and #$08
    beq @checkRequest
    jsr Dialogue_ClearTilemapVram
@checkRequest:
    lda a:dialogueRequests
    and #$40
    beq @done
    .i16
    ldx #$5820
    lda a:dialogueDmaFlags
    and #$01
    beq @windowTilemap
    ldx #$5800
    stx a:VMADDL
    ldx #.loword(uiTileStaging)
    bra @startDma
@windowTilemap:
    stx a:VMADDL
    ldx #.loword(windowTilemap)
@startDma:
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
@done:
    rts

; Clears the window tilemap in VRAM (fixed-source DMA of the zero word stored at
; textGlyphRows, dialogueTilemapSize bytes to $5820); clears request bit 6 (and bit 5 unless
; the gold window is open) and dialogueDmaFlags bit 3. DB = 0.
Dialogue_ClearTilemapVram:
    lda f:dialogueWindowFlags
    .a8
    and #$01
    bne @clearTilemap
    lda #$60
    trb a:dialogueRequests
@clearTilemap:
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
    lda #.loword(textGlyphRows)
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

; Uploads the credits tiles (dialogueDmaFlags bit 2) and the pending tiles (dialogueRequests
; bit 1, then clears request bits 1 and 3). DB = 0.
Dialogue_UploadTiles:
    lda a:dialogueDmaFlags
    .a8
    and #$04
    beq @checkTiles
    jsr Dialogue_UploadCreditsTiles
@checkTiles:
    lda a:dialogueRequests
    and #$02
    beq @done
    jsr Dialogue_UploadTileRowsMode7
    jsr Dialogue_UploadTileBlock
    lda a:dialogueRequests
    and #$F5
    sta a:dialogueRequests
@done:
    rts

; BG mode 7 only: uploads two rows of dialogueTileSize bytes from uiTileStaging to
; dialogueTileVram and dialogueTileVram + dialogueTileRowStep.
Dialogue_UploadTileRowsMode7:
    lda a:dialogueBgMode
    .a8
    cmp #$07
    bne @done
    .i16
    ldy #.loword(uiTileStaging)
    ldx a:dialogueTileVram
    lda #$02
@uploadRow:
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
    bne @uploadRow
@done:
    rts

; Other BG modes: uploads dialogueTileSize bytes from uiTileStaging to dialogueTileVram.
Dialogue_UploadTileBlock:
    lda a:dialogueBgMode
    .a8
    cmp #$07
    beq @done
    ldx a:dialogueTileVram
    stx a:VMADDL
    ldx a:dialogueTileSize
    stx a:DASL7
    lda #$01
    sta a:DMAP7
    lda #$18
    sta a:BBAD7
    .i16
    ldx #.loword(uiTileStaging)
    stx a:A1TL7
    lda #$7E
    sta a:A1B7
    lda #$80
    sta a:MDMAEN
@done:
    rts

; Uploads the staff-roll tiles staged by Credits_LoadTiles (dialogueDmaFlags bit 2, cleared
; here): $100 bytes of uiTileStaging to VRAM $7440, then a fixed-source fill of $100 bytes
; from 7E:9500 to $7540; falls through into Ui_StartVramDma256 for the second DMA. DB = 0.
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
    ldx #.loword(uiTileStaging)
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

; Runs a full-screen menu (BG mode 5) until it is left. JSL, returns RTL; P, DB, D preserved.
; In: A = menu mode (Menu_ModeStates: 0 naming, 6 file screen, 7 save, 1-5 from the ring
; menu), X (16-bit) = argument (character to name) -> menuArgument. Per state: fade out,
; Menu_EnterState and the state's Menu_StateInits routine, NMI on, fade in; then each frame
; the vblank uploads, idle counter and blinking, and every 4 frames (menuPollTimer) the
; buttons (Menu_DispatchButtons). Changes state when a handler sets menuFlags bit 0
; (menuNextState, $FF = leave). On leaving: close sound (not after save-confirm or naming),
; tilemap cleared, NMI vector restored, dialogueBgMode = 1, windowKind, dialogueRequests and
; dialogueFlags = 0, menuCharacter restored; with eventFlags+246 set also calls C7:D000
; (SetupFrames_C7+2827). D = 0 inside.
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
    beq @restoreScreen
    cmp #MENU_STATE_NAMING
    beq @restoreScreen
    lda #UI_SFX_CLOSE
    jsr Ui_PlaySoundEffect
@restoreScreen:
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
    sta f:windowKind
    sta f:dialogueRequests
    sta f:dialogueFlags
    lda a:.loword(menuSavedCharacter)
    sta f:menuCharacter
    lda f:eventFlags+246
    beq @return
    jsl SetupFrames_C7+2827
@return:
    pld
    plb
    plp
    rtl

; Vblank uploads of the menu: tilemap (or the window preview in the window-edit state)
; when menuFlags bit 1; OAM and CGRAM colour $1E (windowPreviewColour) when bit 2. Clears
; both bits.
Menu_UploadPending:
    .a8
    lda #$02
    bit a:.loword(menuFlags)
    beq @checkOam
    lda a:.loword(menuState)
    cmp #MENU_STATE_WINDOW_EDIT
    bne @uploadTilemap
    jsr Menu_UploadWindowPreview
    jsr Menu_UploadPreviewTilemap
    bra @checkOam
@uploadTilemap:
    jsr Menu_UploadTilemap
@checkOam:
    lda #$04
    bit a:.loword(menuFlags)
    beq @clearFlags
    jsr Menu_UploadOam
    lda #$1E
    sta f:CGADD
    lda a:.loword(windowPreviewColour)
    sta f:CGDATA
    lda a:.loword(windowPreviewColour+1)
    sta f:CGDATA
@clearFlags:
    lda #$06
    trb a:.loword(menuFlags)
    rts

; Action-grid state: every 10 frames toggles the priority bits of the cursor sprites
; (blinking) and requests the OAM upload.
Menu_BlinkSprites:
    lda a:.loword(menuState)
    .a8
    cmp #MENU_STATE_ACTION_GRID
    bne @done
    dec a:.loword(menuBlinkTimer)
    bne @done
    lda #$00
    xba
    jsr Menu_GetCursorSprites
@toggleSprite:
    lda a:.loword(menuOam+3),x
    eor #$30
    sta a:.loword(menuOam+3),x
    inx
    inx
    inx
    inx
    dey
    bne @toggleSprite
    lda #$0A
    sta a:.loword(menuBlinkTimer)
    lda #$04
    tsb a:.loword(menuFlags)
@done:
    rts

; Sets the priority bits of the cursor sprites (ends the blinking).
Menu_RaiseSpritePriority:
    .a8
    lda #$00
    xba
    jsr Menu_GetCursorSprites
@raiseSprite:
    lda a:.loword(menuOam+3),x
    ora #$30
    sta a:.loword(menuOam+3),x
    inx
    inx
    inx
    inx
    dey
    bne @raiseSprite
    lda #$04
    tsb a:.loword(menuFlags)
    rts

; Out: X = first OAM offset, Y = count of the cursor sprites of menuCharacter (entry 3
; while editing), from Menu_CursorSprites.
Menu_GetCursorSprites:
    lda a:.loword(menuModeFlags)
    .a8
    bit #$20
    beq @currentCharacter
    lda #$03
    bra @lookUp
@currentCharacter:
    lda f:menuCharacter
@lookUp:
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
@hideSprite:
    sta a:.loword(menuOam),x
    inx
    inx
    stz a:.loword(menuOam),x
    inx
    inx
    dey
    bne @hideSprite
    sep #$20
    .a8
    ldy #$0020
@clearHighTable:
    stz a:.loword(menuOam),x
    inx
    dey
    bne @clearHighTable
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
    stx a:OAMADDL
    lda #$00
    sta a:DMAP7
    lda #$04
    sta a:BBAD7
    ldx #$9C00
    stx a:A1TL7
    lda #$7E
    sta a:A1B7
    ldx #$0220
    stx a:DASL7
    lda #$80
    sta a:MDMAEN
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

; Loads the menu graphics: $400 bytes Gfx_MenuBgTiles -> VRAM $4000, $20 bytes (16
; colours) Pal_Menu -> CGRAM colour $20, and $800 bytes built in menuTilemap from 8 x 8
; copies of Menu_FileTileStrip (Menu_CopyTileStrip) -> VRAM $4800.
Menu_LoadGraphics:
    rep #$20
    .a16
    lda #$4000
    sta f:VMADDL
    lda #$0400
    sta a:.loword(uiDmaSize)
    lda #.loword(Gfx_MenuBgTiles)
    sta a:.loword(uiDmaSource)
    sep #$20
    .a8
    jsr Menu_DmaVramFromRom
    lda #$20
    sta f:CGADD
    .i16
    ldx #.loword(Pal_Menu)
    stx a:.loword(uiDmaSource)
    ldx #$0020
    stx a:.loword(uiDmaSize)
    jsr Menu_DmaCgramFromRom
    ldy #$0000
    lda #$08
    sta a:.loword(uiLoopCount2)
@nextBand:
    lda #$08
    sta a:.loword(tileStripsLeft)
@nextStrip:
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
    dec a:.loword(tileStripsLeft)
    bne @nextStrip
    rep #$20
    .a16
    tya
    clc
    adc #$00C0
    tay
    sep #$20
    .a8
    dec a:.loword(uiLoopCount2)
    bne @nextBand
    rep #$20
    .a16
    lda #$4800
    sta f:VMADDL
    lda #$0800
    sta a:.loword(uiDmaSize)
    lda #.loword(menuTilemap)
    sta a:.loword(uiDmaSource)
    sep #$20
    .a8
    jsr Menu_DmaVramFromRam
    rts
