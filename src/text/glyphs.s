; text/glyphs.s
; C0:151A-C0:1A46
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Text_BlendUpperTiles, Text_BlendLowerTiles, Text_GetPatternOffset, Text_ConvertGlyphsTo2bpp
.export Text_AddOutline, Print_NoOp, Text_DrawLineGlyphs, Text_BuildLine, Window_SetUploadSize
.export Print_ResetCursor, Print_ResetLine, Text_BuildGoldString, Print_Steps
.export SpriteWindow_TextVramAddrs, SpriteWindow_TextSizes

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
; Gfx_TextBlendMasks + textPatternOffset into textGlyphRows: plane 0 = (pattern & ~text0) |
; text0, plane 1 = (pattern & ~text0) | text1. Out: Y += $30, X clobbered.
Text_BlendTilePair:
    .a8
    lda #$08
    sta a:.loword(uiLoopCount)
    ldx a:.loword(textPatternOffset)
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
    ldx a:.loword(textPatternOffset)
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

; textPatternOffset = windowPatterns[windowStyle] * $80 (offset of the pattern tiles); Y = $9400.
Text_GetPatternOffset:
    .i16
    ldy #.loword(uiTileStaging)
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
    sta a:.loword(textPatternOffset)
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
    sta a:.loword(lineGlyphsLeft)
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
    dec a:.loword(lineGlyphsLeft)
    bne @nextGlyph
    ldx #$0000
    ldy #$0000
    lda #$20
    sta a:.loword(lineGlyphsLeft)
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
    dec a:.loword(lineGlyphsLeft)
    bne @nextCell
    rts

; Adds the glyph shifted one pixel left and right to plane 0 (with Text_ConvertGlyphsTo2bpp
; this gives each character an outline in colour 1). The left shift is a ROL: the bit the previous
; row's LSR shifted out (its rightmost pixel) comes in at bit 0.
Text_AddOutline:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$20
    sta a:.loword(lineGlyphsLeft)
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
    dec a:.loword(lineGlyphsLeft)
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
    sta a:.loword(lineGlyphsLeft)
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
    sta a:.loword(glyphRowsPartial)
    asl a
    clc
    adc a:.loword(glyphRowsPartial)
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
    dec a:.loword(lineGlyphsLeft)
    bne @nextChar
@done:
    rts

; Builds the next text row in textLineBuffer (filled with $80 first) from the stream:
; characters $80-$D2, letter pairs $5F-$7E and $D3-$FF (Text_PairTable entries code - $60 and code - $C3;
; $5F takes the word before the table), $7F line break,
; codes $53-$5C through Text_CodeHandlers (X, the buffer position, is kept in textBufferPos
; so a handler can move it; $53-$57 set dialogueFlags bit 3). Every code below $5F sets
; menuModeFlags bit 0 first; any other code ends a sub-string (back to textSavedStream + 1) or stops before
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
    and #DIALOGUE_PAGE_ENDED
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
    ora #MENU_TEXT_ENDED
    sta f:menuModeFlags
    pla
    sec
    sbc #TEXT_CODE_PRINT
    bcc @endOfSubString
    cmp #$0A
    bcs @endOfSubString
    pha
    cmp #$05
    bcs @runHandler
    lda f:dialogueFlags
    ora #DIALOGUE_IN_SUBSTRING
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
    bit #DIALOGUE_IN_SUBSTRING
    beq @stopBeforeByte
    and #$FF ^ DIALOGUE_IN_SUBSTRING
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
    bit #DIALOGUE_IN_SUBSTRING
    beq Text_LineFull
    ora #DIALOGUE_ROW_FULL
    and #$FF ^ DIALOGUE_IN_SUBSTRING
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
; Out: Y = textStreamPtr = start of the copy, DB = $7E. Uses nameMulPartial as scratch.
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
    sta a:.loword(nameMulPartial)
    asl a
    clc
    adc a:.loword(nameMulPartial)
    tax
    lda #.loword(textNameCopy)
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
; buffer position Text_BuildLine reloads into X). A 16-bit: both are stored as words, so the byte after textColumn is zeroed.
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
    ora #DIALOGUE_PAGE_ENDED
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
; table (bank $CA), saving the operand position in textSavedStream (Text_BuildLine resumes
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
    ldx #.loword(textGlyphRows)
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
    lda #.loword(goldText)
    sta f:textStreamPtr
    sep #$20
    .a8
    lda #$7E
    sta f:textStreamPtr+2
    rts

; Encodes the 7 goldDigits into goldText (up to 6 leading zeros as spaces $80, the last digit
; always printed, digits $B5+) and appends the zero-terminated suffix at Text_StatusScreen+798.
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
