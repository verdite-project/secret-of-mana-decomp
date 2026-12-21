; text/sprite_window.s
; C0:0261-C0:06EA
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export SpriteWindow_OpenStart, SpriteWindow_DrawEdgeRow, SpriteWindow_DrawInnerRow
.export Window_AdvanceOpenStep, SpriteWindow_ExpandTilePlain, SpriteWindow_ExpandTileVFlip
.export SpriteWindow_ExpandTileHFlip, SpriteWindow_ExpandTileHVFlip, Dialogue_CodeClose
.export Window_ClearFromOrigin, Window_ClearFromCursor, Window_FinishClear, SpriteWindow_Close

; Sprite window (BG mode 7) open, step 0: loads the geometry (Window_LoadGeometry), sets
; printVramStep = $100 and textVramAddr ($6480, or $6580 while clearing), the border-tile
; offset of windowStyle (swPatternRow = style * 30 into Window_EdgeTiles) and swPatternBase
; (windowPatterns[style] * $80), loads the colours and requests uploads $49. Advances
; windowOpenStep.
SpriteWindow_OpenStart:
    jsr Window_LoadGeometry
    .a8
    lda #$04
    sta a:.loword(windowOpenUnused)
    rep #$20
    .a16
    lda #$0100
    sta a:.loword(printVramStep)
    .i16
    ldx #$6480
    lda a:.loword(spriteWindowClearing)
    and #$00FF
    beq @setVramAddr
    ldx #$6580
@setVramAddr:
    stx a:.loword(textVramAddr)
    lda a:.loword(windowStyle)
    and #$00FF
    asl a
    sta a:.loword(mulPartial)
    asl a
    asl a
    asl a
    asl a
    sec
    sbc a:.loword(mulPartial)
    sta a:.loword(swPatternRow)
    lda a:.loword(windowStyle)
    and #$00FF
    tax
    lda a:.loword(windowPatterns),x
    and #$00FF
    xba
    lsr a
    sta a:.loword(swPatternBase)
    sep #$20
    .a8
    jsr SpriteWindow_LoadColours
    lda #$49
    jsr Dialogue_RequestUpload
    stz a:.loword(swRowFlags)
    stz a:.loword(swTileFlags)
    inc a:.loword(windowOpenStep)
    rts

; Sprite window: draws one top/bottom edge row of the window into uiTileStaging
; (SpriteWindow_DrawBorderTiles, swPlane1Mask = $FF) and queues its upload to
; SpriteWindow_RowVramAddrs[step-1] (row step $180). Advances windowOpenStep.
SpriteWindow_DrawEdgeRow:
    lda a:.loword(windowWidth)
    lsr a
    .a8
    adc #$00
    inc a
    sta a:.loword(loopColumns)
    ldx a:.loword(swPatternRow)
    stx a:.loword(swPatternIndex)
    .i16
    ldx #$0000
    ldy #$0000
    lda a:.loword(windowKind)
    cmp #WINDOW_KIND_SINGLE_LINE
    bne @setRowFlag
    lda a:.loword(windowOpenStep)
    cmp #$05
    bcs @setRowFlag
    jsr SpriteWindow_ClearTileBuffer
@setRowFlag:
    lda #$00
    xba
    lda a:.loword(windowOpenStep)
    cmp #$01
    beq @storeRowFlag
    cmp #$05
    beq @storeRowFlag
    lda #$02
    xba
@storeRowFlag:
    xba
    tsb a:.loword(swRowFlags)
    lda #$FF
    sta a:.loword(swPlane1Mask)
    jsr SpriteWindow_DrawBorderTiles
    lda a:.loword(windowOpenStep)
    cmp #$05
    bcc @uploadRow
    tyx
    jsr SpriteWindow_ClearTileBuffer
@uploadRow:
    jsr Window_SetRowUploadSize
    rep #$20
    .a16
    lda #$0180
    sta f:dialogueTileRowStep
    lda a:.loword(windowOpenStep)
    and #$00FF
    dec a
    asl a
    tax
    lda f:SpriteWindow_RowVramAddrs,x
    sta f:dialogueTileVram
    sep #$20
    .a8
    lda #DIALOGUE_REQ_STREAM|DIALOGUE_REQ_TILES|DIALOGUE_REQ_UPLOAD
    jsr Dialogue_RequestUpload
    lda a:.loword(windowOpenStep)
    cmp #$04
    bne @nextStep
    ldx a:.loword(swPatternIndex)
    dex
    dex
    stx a:.loword(swPatternRow)
    lda #$01
    sta a:.loword(swRowFlags)
@nextStep:
    inc a:.loword(windowOpenStep)
    rts

; Sprite window: draws one inner row (side tile, interior pattern with swPlane1Mask = 0, side
; tile) and queues its upload like SpriteWindow_DrawEdgeRow. While clearing, uses
; SpriteWindow_ClearRowVramAddrs.
SpriteWindow_DrawInnerRow:
    .i16
    ldx #$0000
    ldy #$0000
    lda a:.loword(windowKind)
    .a8
    cmp #WINDOW_KIND_SINGLE_LINE
    bne @leftSide
    lda a:.loword(spriteWindowClearing)
    beq @openingRow
    lda a:.loword(windowOpenStep)
    cmp #$03
    bcs @leftSide
    bra @clearBuffer
@openingRow:
    lda a:.loword(windowOpenStep)
    cmp #$05
    bcs @leftSide
@clearBuffer:
    jsr SpriteWindow_ClearTileBuffer
@leftSide:
    ldx a:.loword(swPatternIndex)
    phx
    lda a:.loword(spriteWindowClearing)
    beq @openingSide
    lda a:.loword(windowOpenStep)
    cmp #$03
    bcs @interior
    bra @drawLeftSide
@openingSide:
    lda a:.loword(windowOpenStep)
    cmp #$05
    bcs @interior
@drawLeftSide:
    jsr SpriteWindow_DrawSideTile
@interior:
    lda a:.loword(windowWidth)
    lsr a
    adc #$00
    sta a:.loword(loopColumns)
    ldx a:.loword(textPatternOffset)
    stx a:.loword(swPatternIndex)
    stz a:.loword(swTileFlags)
    stz a:.loword(swPlane1Mask)
    jsr SpriteWindow_DrawInteriorTiles
    lda a:.loword(spriteWindowClearing)
    beq @openingRightSide
    lda a:.loword(windowOpenStep)
    cmp #$03
    bcc @uploadRow
    bra @drawRightSide
@openingRightSide:
    lda a:.loword(windowOpenStep)
    cmp #$05
    bcc @uploadRow
@drawRightSide:
    jsr SpriteWindow_DrawSideTile
    tyx
    jsr SpriteWindow_ClearTileBuffer
@uploadRow:
    plx
    stx a:.loword(swPatternIndex)
    jsr Window_SetRowUploadSize
    rep #$20
    .a16
    lda a:.loword(windowOpenStep)
    and #$00FF
    dec a
    asl a
    tax
    lda f:SpriteWindow_RowVramAddrs,x
    sta f:dialogueTileVram
    sep #$20
    .a8
    lda a:.loword(spriteWindowClearing)
    beq @requestUpload
    lda a:.loword(windowOpenStep)
    cmp #$02
    bne @clearingVramAddr
    lda #$01
    tsb a:.loword(swRowFlags)
@clearingVramAddr:
    rep #$20
    .a16
    lda a:.loword(windowOpenStep)
    and #$00FF
    dec a
    asl a
    tax
    lda f:SpriteWindow_ClearRowVramAddrs,x
    sta f:dialogueTileVram
    lda #$0180
    sta f:dialogueTileRowStep
@requestUpload:
    sep #$20
    .a8
    lda #DIALOGUE_REQ_STREAM|DIALOGUE_REQ_TILES|DIALOGUE_REQ_UPLOAD
    jsr Dialogue_RequestUpload
    inc a:.loword(windowOpenStep)
    rts

; Advances windowOpenStep (an open step that does nothing else).
Window_AdvanceOpenStep:
    inc a:.loword(windowOpenStep)
    rts

; Sprite window: expands the side-edge tile of windowStyle (the first entry of the style's Window_SideTiles row, read as offset $F0 + 8 * style from
; Window_EdgeTiles) with swPlane1Mask = $FF. In: Y = staging offset. Out: Y advanced.
SpriteWindow_DrawSideTile:
    rep #$20
    .a16
    lda a:.loword(windowStyle)
    and #$00FF
    asl a
    asl a
    asl a
    clc
    adc #$00F0
    sta a:.loword(swPatternIndex)
    sep #$20
    .a8
    lda #$FF
    sta a:.loword(swPlane1Mask)
    lda #$01
    sta a:.loword(loopColumns)
    jsr SpriteWindow_DrawBorderTiles
    rts

; Sprite window: zeroes $20 bytes of uiTileStaging at X ($60 for window kind 3).
; Out: X = Y = end of the cleared bytes.
SpriteWindow_ClearTileBuffer:
    .a8
    lda #$20
    xba
    lda a:.loword(windowKind)
    cmp #$03
    bne @haveCount
    lda #$60
    xba
@haveCount:
    xba
@clearLoop:
    stz a:.loword(uiTileStaging),x
    inx
    dec a
    bne @clearLoop
    txy
    rts

; Sprite window: expands loopColumns interior tiles, all the tile at $0400 + swPatternBase in
; Gfx_SpriteWindowTiles (the style's background pattern), two per pass. In: Y = staging
; offset; swTileFlags (flips) and swPlane1Mask set by the caller.
SpriteWindow_DrawInteriorTiles:
    rep #$20
    .a16
    lda #$0400
    clc
    adc a:.loword(swPatternBase)
    tax
    sep #$20
    .a8
    jsr SpriteWindow_ExpandTile
    lda #$00
    xba
    dec a:.loword(loopColumns)
    beq @done
    rep #$20
    .a16
    lda #$0400
    clc
    adc a:.loword(swPatternBase)
    tax
    sep #$20
    .a8
    jsr SpriteWindow_ExpandTile
    dec a:.loword(loopColumns)
    bne SpriteWindow_DrawInteriorTiles
@done:
    rts

; Sprite window: expands loopColumns border tiles listed in Window_EdgeTiles (tile,
; attribute pairs) from byte offset swPatternIndex, forwards before open step 5 and backwards
; from step 5 on; the flip is attribute bits 6-7 XOR swRowFlags. Tile n is source (n - $10 + 8 *
; style) * 16 in Gfx_SpriteWindowTiles. In: Y = staging offset.
SpriteWindow_DrawBorderTiles:
    lda a:.loword(swRowFlags)
    sta a:.loword(swTileFlags)
    ldx a:.loword(swPatternIndex)
    lda f:Window_EdgeTiles+1,x
    clc
    rol a
    rol a
    rol a
    .a8
    and #$03
    eor a:.loword(swTileFlags)
    sta a:.loword(swTileFlags)
    lda #$00
    xba
    lda f:Window_EdgeTiles,x
    pha
    lda a:.loword(windowOpenStep)
    cmp #$05
    bcs @backwards
    inx
    inx
    bra @storeIndex
@backwards:
    dex
    dex
@storeIndex:
    stx a:.loword(swPatternIndex)
    pla
    rep #$20
    .a16
    sec
    sbc #$0010
    sta a:.loword(borderTileIndex)
    lda a:.loword(windowStyle)
    and #$00FF
    asl a
    asl a
    asl a
    clc
    adc a:.loword(borderTileIndex)
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    .a8
    jsr SpriteWindow_ExpandTile
    dec a:.loword(loopColumns)
    bne SpriteWindow_DrawBorderTiles
    rts

; Expands one 2bpp window tile (X = source offset in Gfx_SpriteWindowTiles, passed on in A)
; to a 4bpp tile at uiTileStaging+Y through SpriteWindow_TileExpanders, index = swTileFlags
; (0 none, 1 H, 2 V, 3 both). Out: Y += $20.
SpriteWindow_ExpandTile:
    .a8
    lda #$00
    xba
    lda a:.loword(swTileFlags)
    asl a
    rep #$20
    .a16
    phx
    tax
    pla
    sep #$20
    .a8
    jsr (.loword(SpriteWindow_TileExpanders),x)
    rts

; Expands one 2bpp tile from Gfx_SpriteWindowTiles+A to 4bpp at uiTileStaging+Y: planes 0/1
; copied, plane 2 = plane 0 | (plane 1 & swPlane1Mask), plane 3 = 0. Out: Y += $20.
; A 8-bit (its 16-bit value is the source offset), X/Y 16-bit.
SpriteWindow_ExpandTilePlain:
    tax
    .a8
    lda #$08
@nextRow:
    xba
    lda f:Gfx_SpriteWindowTiles,x
    sta a:.loword(uiTileStaging),y
    lda f:Gfx_SpriteWindowTiles+1,x
    sta a:.loword(uiTileStaging+1),y
    and a:.loword(swPlane1Mask)
    ora a:.loword(uiTileStaging),y
    sta a:.loword(uiTileStaging+16),y
    lda #$00
    sta a:.loword(uiTileStaging+17),y
    inx
    inx
    iny
    iny
    xba
    dec a
    bne @nextRow
    clc
    rep #$20
    .a16
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    rts

; As SpriteWindow_ExpandTilePlain, rows taken bottom to top (vertical flip), and plane 2 =
; plane 0 | plane 1 (no mask).
SpriteWindow_ExpandTileVFlip:
    rep #$20
    .a16
    clc
    adc #$000E
    tax
    sep #$20
    .a8
    lda #$08
@nextRow:
    xba
    lda f:Gfx_SpriteWindowTiles,x
    sta a:.loword(uiTileStaging),y
    lda f:Gfx_SpriteWindowTiles+1,x
    sta a:.loword(uiTileStaging+1),y
    ora a:.loword(uiTileStaging),y
    sta a:.loword(uiTileStaging+16),y
    lda #$00
    sta a:.loword(uiTileStaging+17),y
    dex
    dex
    iny
    iny
    xba
    dec a
    bne @nextRow
    clc
    rep #$20
    .a16
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    rts

; As SpriteWindow_ExpandTilePlain, every byte bit-reversed by Ui_ReverseBits (horizontal
; flip), and plane 2 = plane 0 | plane 1 (no mask).
SpriteWindow_ExpandTileHFlip:
    tax
    .a8
    lda #$08
@nextRow:
    xba
    lda f:Gfx_SpriteWindowTiles,x
    jsr Ui_ReverseBits
    sta a:.loword(uiTileStaging),y
    lda f:Gfx_SpriteWindowTiles+1,x
    jsr Ui_ReverseBits
    sta a:.loword(uiTileStaging+1),y
    ora a:.loword(uiTileStaging),y
    sta a:.loword(uiTileStaging+16),y
    lda #$00
    sta a:.loword(uiTileStaging+17),y
    inx
    inx
    iny
    iny
    xba
    dec a
    bne @nextRow
    clc
    rep #$20
    .a16
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    rts

; As SpriteWindow_ExpandTilePlain with both flips, and plane 2 = plane 0 | plane 1 (no mask).
SpriteWindow_ExpandTileHVFlip:
    tax
    rep #$20
    .a16
    txa
    clc
    adc #$000E
    tax
    sep #$20
    .a8
    lda #$08
@nextRow:
    xba
    lda f:Gfx_SpriteWindowTiles,x
    jsr Ui_ReverseBits
    sta a:.loword(uiTileStaging),y
    lda f:Gfx_SpriteWindowTiles+1,x
    jsr Ui_ReverseBits
    sta a:.loword(uiTileStaging+1),y
    ora a:.loword(uiTileStaging),y
    sta a:.loword(uiTileStaging+16),y
    lda #$00
    sta a:.loword(uiTileStaging+17),y
    dex
    dex
    iny
    iny
    xba
    dec a
    bne @nextRow
    clc
    rep #$20
    .a16
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    rts

; Sprite window: loads the two colour sets of windowStyle (Window_StyleColoursA / B, 6 bytes
; each in Pal_WindowColourSets) into colours 1-3 and 5-7 of sprite palette 7
; (spritePaletteShadow+$E2 and +$EA) and the style colour into spritePaletteShadow+$E4.
; Window_LoadPaletteColours also sets bgPaletteShadow entries 2 and 10 on each call.
SpriteWindow_LoadColours:
    .a8
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    phx
    lda f:Window_StyleColoursA,x
    rep #$20
    .a16
    asl a
    sta a:.loword(mulPartial)
    asl a
    clc
    adc a:.loword(mulPartial)
    tay
    .i16
    ldx #$01E0
    sep #$20
    .a8
    jsr Window_LoadPaletteColours
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    lda f:Window_StyleColoursB,x
    rep #$20
    .a16
    asl a
    sta a:.loword(mulPartial)
    asl a
    clc
    adc a:.loword(mulPartial)
    tay
    ldx #$01E8
    sep #$20
    .a8
    jsr Window_LoadPaletteColours
    rep #$20
    .a16
    pla
    asl a
    tax
    lda a:.loword(windowColours),x
    sta f:spritePaletteShadow+228
    sep #$20
    .a8
    rts

; Control code $51 [close]: runs one step (windowCloseStep) of the close sequence per frame:
; Window_CloseSteps, or SpriteWindow_CloseSteps in BG mode 7.
Dialogue_CodeClose:
    .a8
    lda #$00
    xba
    lda a:.loword(windowCloseStep)
    asl a
    tax
    lda f:dialogueBgMode
    cmp #$07
    beq @spriteWindow
    jsr (.loword(Window_CloseSteps),x)
    bra @done
@spriteWindow:
    jsr (.loword(SpriteWindow_CloseSteps),x)
@done:
    rts

; Control code $52 [clear], step 0: blanks the text area from the window origin. Branches
; into Window_ClearRows.
Window_ClearFromOrigin:
    lda a:.loword(windowOriginColumn)
    sta a:.loword(tileColumn)
    lda a:.loword(windowOriginRow)
    sta a:.loword(tileRow)
    bra Window_ClearRows

; [clear] step 1: blanks the rest of the text area from where step 0 stopped.
Window_ClearFromCursor:
    lda a:.loword(textCursorColumn)
    sta a:.loword(tileColumn)
    lda a:.loword(textCursorRow)
    sta a:.loword(tileRow)

; Blanks windowHeight/2 rows of the text area with tile $0118 (0 when event flag $F8 is
; set), saves the position in textCursorRow/Column and advances windowClearStep.
Window_ClearRows:
    lda a:.loword(windowHeight)
    lsr a
    sta a:.loword(loopRows)
@nextRow:
    lda a:.loword(windowWidth)
    lsr a
    bcc @storeColumns
    inc a
@storeColumns:
    sta a:.loword(loopColumns)
@nextCell:
    .i16
    ldx #$0118
    lda a:.loword(eventFlags+248)
    beq @putLeftTile
    ldx #$0000
@putLeftTile:
    jsr Window_PutTile
    inc a:.loword(tileColumn)
    lda a:.loword(loopColumns)
    .a8
    cmp #$01
    bne @secondTile
    lda a:.loword(windowWidth)
    lsr a
    bcs @nextColumn
@secondTile:
    ldx #$0118
    lda a:.loword(eventFlags+248)
    beq @putRightTile
    ldx #$0000
@putRightTile:
    jsr Window_PutTile
@nextColumn:
    iny
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @nextCell
    lda a:.loword(windowOriginColumn)
    sta a:.loword(tileColumn)
    inc a:.loword(tileRow)
    dec a:.loword(loopRows)
    bne @nextRow
    lda a:.loword(tileColumn)
    sta a:.loword(textCursorColumn)
    lda a:.loword(tileRow)
    sta a:.loword(textCursorRow)
    inc a:.loword(windowClearStep)
    rts

; [clear] last step: resets the print cursor, ends the code, steps the stream past it unless
; dialogueFlags bit 4 was set, and clears all of dialogueFlags (the AND keeps only bits the
; bit-4 test left, so it stores 0), windowClearStep, windowOpenStep and spriteWindowClearing.
Window_FinishClear:
    jsr Print_ResetCursor
    stz a:.loword(windowClearStep)
    .a8
    lda #$00
    stz a:.loword(dialogueCode)
    lda f:dialogueFlags
    and #DIALOGUE_KEEP_POSITION
    pha
    bne @clearFlags
    rep #$20
    .a16
    lda f:textStreamPtr
    inc a
    sta f:textStreamPtr
    sep #$20
    .a8
@clearFlags:
    pla
    and #$FF ^ (DIALOGUE_ROW_FULL|DIALOGUE_KEEP_POSITION)
    sta f:dialogueFlags
    stz a:.loword(windowClearStep)
    stz a:.loword(windowOpenStep)
    stz a:.loword(spriteWindowClearing)
    rts

; Sprite window close, step 0: removes the window object (byte 0 of the record at
; windowObjectPtr = 0) and advances windowCloseStep.
SpriteWindow_Close:
    rep #$20
    .a16
    lda f:windowObjectPtr
    tax
    sep #$20
    .a8
    stz a:$0000,x
    inc a:.loword(windowCloseStep)
    rts
