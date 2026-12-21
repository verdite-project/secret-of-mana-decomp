; text/window_anim.s
; C0:06EA-C0:0E2A
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Window_CloseCollapseRows, Window_CloseDrawBar, Window_CloseShrinkBar
.export Window_CloseClearCenter, Window_CloseFinish, Window_OpenStart, Window_LoadColours
.export Window_OpenDrawSeed, Window_OpenWiden, Window_OpenDrawEdges, Window_OpenGrowHeight
.export Window_OpenFinish, Window_SetRowUploadSize, Window_LoadGeometry, Window_LoadPaletteColours

; Close step 0: on the first call (collapseStarted = 0, then set to 1) reads the window rectangle
; (Window_LoadGeometry; the one-line window also sets dialogueDmaFlags bit 3 and requests
; bits 0 and 2 and clears dialogueRequestLog bit 5). Every call moves the top and bottom rows one row towards the centre
; (Window_ClearTile / Window_PutTile move a cell). When the rows meet, stages a blank tile
; whose last row is $00FF, uploads it to VRAM $4900 and advances windowCloseStep.
; In: Y = stream offset of the code.
Window_CloseCollapseRows:
    lda a:.loword(collapseStarted)
    bne @collapse
    lda a:.loword(windowKind)
    .a8
    cmp #WINDOW_KIND_SINGLE_LINE
    bne @loadGeometry
    lda f:dialogueDmaFlags
    ora #DIALOGUE_DMA_CLEAR_TILEMAP
    sta f:dialogueDmaFlags
    lda f:dialogueRequests
    ora #DIALOGUE_REQ_STREAM|DIALOGUE_REQ_UPLOAD
    sta f:dialogueRequests
    lda f:dialogueRequestLog
    and #$FF ^ DIALOGUE_REQ_WINDOW
    sta f:dialogueRequestLog
@loadGeometry:
    lda f:textStreamPtr+2
    iny
    phb
    pha
    plb
    lda a:$0000,y
    plb
    sep #$20
    jsr Window_LoadGeometry
    pha
    lda #$01
    sta a:.loword(collapseStarted)
    pla
    sta a:.loword(windowLeft)
    clc
    adc a:.loword(loopColumns)
    sta a:.loword(windowRight)
    xba
    sta a:.loword(windowTop)
    clc
    adc a:.loword(loopRows)
    inc a
    sta a:.loword(windowBottom)
    inc a:.loword(windowWidth)
    inc a:.loword(windowWidth)
@collapse:
    lda a:.loword(windowWidth)
    sta a:.loword(loopColumns)
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
@collapseTop:
    jsr Window_ClearTile
    inc a:.loword(tileRow)
    jsr Window_PutTile
    dec a:.loword(tileRow)
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @collapseTop
    lda a:.loword(windowWidth)
    sta a:.loword(loopColumns)
    dec a:.loword(loopRows)
    beq @collapsed
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    lda a:.loword(windowBottom)
    sta a:.loword(tileRow)
@collapseBottom:
    jsr Window_ClearTile
    dec a:.loword(tileRow)
    jsr Window_PutTile
    inc a:.loword(tileRow)
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @collapseBottom
    inc a:.loword(windowTop)
    dec a:.loword(windowBottom)
    dec a:.loword(loopRows)
    bne @done
@collapsed:
    stz a:.loword(uiTileStaging)
    .i16
    ldx #.loword(uiTileStaging)
    ldy #.loword(uiTileStaging+1)
    rep #$20
    .a16
    lda #$001F
    mvn $7E0000,$7E0000
    lda #$00FF
    sta a:.loword(uiTileStaging+14)
    ldx #$4900
    txa
    sta f:dialogueTileVram
    lda #$0020
    sta f:dialogueTileSize
    sep #$20
    .a8
    lda #DIALOGUE_REQ_STREAM|DIALOGUE_REQ_TILES|DIALOGUE_REQ_UPLOAD
    jsr Dialogue_RequestUpload
    inc a:.loword(windowCloseStep)
    lda a:.loword(windowWidth)
    dec a
    dec a
    sta a:.loword(loopColumns)
    inc a:.loword(windowRight)
@done:
    rts

; Close step 1: draws the collapsed window as a two-row bar (tiles $0120/$8120). With event
; flag $F8 set, skips to step 4 and puts back the style's pattern (savedWindowPattern).
Window_CloseDrawBar:
    lda a:.loword(eventFlags+248)
    beq @drawBar
    .a8
    lda #$04
    sta a:.loword(windowCloseStep)
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    lda a:.loword(savedWindowPattern)
    sta a:.loword(windowPatterns),x
    bra @done
@drawBar:
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    pha
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
    lda a:.loword(windowWidth)
    sta a:.loword(loopColumns)
    pha
@topRow:
    .i16
    ldx #$0120
    phx
    jsr Window_PutTile
    plx
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @topRow
    pla
    sta a:.loword(loopColumns)
    pla
    sta a:.loword(tileColumn)
    inc a:.loword(tileRow)
@bottomRow:
    ldx #$8120
    phx
    jsr Window_PutTile
    plx
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @bottomRow
    inc a:.loword(windowCloseStep)
    lda a:.loword(windowWidth)
    dec a
    dec a
    sta a:.loword(loopColumns)
@done:
    rts

; Close step 2: shortens the bar from both ends, two columns from each end per frame
; (Window_ShiftCellsRight / Window_ShiftCellsLeft).
Window_CloseShrinkBar:
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
    jsr Window_ShiftCellsRight
    inc a:.loword(windowLeft)
    dec a:.loword(loopColumns)
    beq @nextStep
    lda a:.loword(windowRight)
    sta a:.loword(tileColumn)
    dec a:.loword(tileRow)
    jsr Window_ShiftCellsLeft
    dec a:.loword(windowRight)
    dec a:.loword(loopColumns)
    beq @nextStep
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
    jsr Window_ShiftCellsRight
    inc a:.loword(windowLeft)
    dec a:.loword(loopColumns)
    beq @nextStep
    lda a:.loword(windowRight)
    sta a:.loword(tileColumn)
    dec a:.loword(tileRow)
    jsr Window_ShiftCellsLeft
    dec a:.loword(windowRight)
    dec a:.loword(loopColumns)
    bne @done
@nextStep:
    inc a:.loword(windowCloseStep)
@done:
    rts

; Close step 3: blanks the last 2x2 cells.
Window_CloseClearCenter:
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
    jsr Window_ClearTile
    inc a:.loword(tileRow)
    jsr Window_ClearTile
    inc a:.loword(tileColumn)
    jsr Window_ClearTile
    dec a:.loword(tileRow)
    jsr Window_ClearTile
    inc a:.loword(windowCloseStep)
    rts

; Close step 4: clears the first $2C bytes of windowTilemap (not for the gold window), resets
; the close state, steps the stream past the code (unless a choice was made), sets
; dialogueFlags bit 7 and, for the gold window, clears dialogueWindowFlags bit 0; then
; Dialogue_RestoreStream (returns to the saved stream when the gold window is current).
Window_CloseFinish:
    lda a:.loword(windowKind)
    .a8
    cmp #WINDOW_KIND_GOLD
    beq @resetState
    .i16
    ldy #$002C
    ldx #$0000
@clearTilemap:
    stz a:.loword(windowTilemap),x
    inx
    dey
    bne @clearTilemap
@resetState:
    stz a:.loword(windowCloseStep)
    stz a:.loword(collapseStarted)
    stz a:.loword(dialogueCode)
    lda f:dialogueRequests
    bit #DIALOGUE_REQ_CHOICE
    bne @markClosed
    rep #$20
    .a16
    lda f:textStreamPtr
    inc a
    sta f:textStreamPtr
    sep #$20
    .a8
@markClosed:
    lda f:dialogueFlags
    ora #DIALOGUE_PAGE_ENDED
    sta f:dialogueFlags
    lda a:.loword(windowKind)
    cmp #WINDOW_KIND_GOLD
    bne @restoreStream
    lda #$01
    trb a:.loword(dialogueWindowFlags)
@restoreStream:
    jsr Dialogue_RestoreStream
    rts

; Open step 0: clears uiTileStaging ($701 bytes), sets windowTilemapPtr, loads the window
; tiles and (except for the one-line window) colours, takes over the stream
; (dialogueRequests = $0F) and requests upload $20. With event flag $F8 set, forces pattern 4
; for the style (old value kept in savedWindowPattern) and jumps to step 5 (no animation).
Window_OpenStart:
    .a8
    lda #$02
    sta a:.loword(windowOpenUnused)
    .i16
    ldx #.loword(windowTilemap)
    stx a:.loword(windowTilemapPtr)
    stz a:.loword(uiTileStaging)
    rep #$20
    .a16
    lda #$06FF
    ldx #.loword(uiTileStaging)
    ldy #.loword(uiTileStaging+1)
    mvn $7E0000,$7E0000
    sep #$20
    .a8
    jsr Window_LoadTileGraphics
    lda a:.loword(windowKind)
    cmp #WINDOW_KIND_SINGLE_LINE
    beq @takeStream
    jsr Window_LoadColours
@takeStream:
    lda #$0F
    sta f:dialogueRequests
    inc a:.loword(windowOpenStep)
    lda a:.loword(eventFlags+248)
    beq @requestUpload
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    lda a:.loword(windowPatterns),x
    sta a:.loword(savedWindowPattern)
    lda #$04
    sta a:.loword(windowPatterns),x
    lda #$05
    sta a:.loword(windowOpenStep)
    jsr Window_LoadGeometry
@requestUpload:
    lda #DIALOGUE_REQ_WINDOW
    jsr Dialogue_RequestUpload
    rts

; Loads the colours of windowStyle (Window_StyleColoursA, B, A) into bgPaletteShadow entries
; 1-3, 5-7 and 9-11 (Window_LoadPaletteColours, which also sets entries 2 and 10 to the
; style colour) and sets bgPaletteShadow+$16 (entry 11) = $7C1F.
Window_LoadColours:
    .a8
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    lda f:Window_StyleColoursA,x
    rep #$20
    .a16
    asl a
    sta a:.loword(mulPartial)
    asl a
    clc
    adc a:.loword(mulPartial)
    tay
    sep #$20
    .a8
    .i16
    ldx #$0000
    phy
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
    ldx #$0008
    sep #$20
    .a8
    jsr Window_LoadPaletteColours
    ply
    ldx #$0010
    jsr Window_LoadPaletteColours
    rep #$20
    .a16
    lda #$7C1F
    sta f:bgPaletteShadow+22
    sep #$20
    .a8
    rts

; Copies the 8 border tiles of windowStyle (Gfx_SpriteWindowTiles + style * $80) and the 8
; tiles of its pattern (Gfx_TextBlendMasks + pattern * $80) to uiTileStaging, sets the last
; row of the following tile to $00FF and queues the $110 bytes for VRAM $4880.
; textRowVramStep is set to 0 and used as the gap between tiles.
Window_LoadTileGraphics:
    .i16
    ldy #$0000
    sty a:.loword(textRowVramStep)
    ldy #.loword(uiTileStaging)
    rep #$20
    .a16
    lda a:.loword(windowStyle)
    and #$00FF
    xba
    lsr a
    clc
    adc #.loword(Gfx_SpriteWindowTiles)
    tax
    lda #$0008
    sta a:.loword(windowTilesLeft)
@copyBorderTiles:
    lda #$000F
    mvn Gfx_SpriteWindowTiles,$7E0000
    tya
    clc
    adc a:.loword(textRowVramStep)
    tay
    lda a:.loword(windowTilesLeft)
    dec a
    sta a:.loword(windowTilesLeft)
    bne @copyBorderTiles
    sep #$20
    .a8
    lda #$00
    xba
    lda a:.loword(windowStyle)
    tax
    lda a:.loword(windowPatterns),x
    rep #$20
    .a16
    xba
    lsr a
    clc
    adc #.loword(Gfx_TextBlendMasks)
    tax
    lda #$0008
    sta a:.loword(windowTilesLeft)
@copyPatternTiles:
    lda #$000F
    mvn Gfx_TextBlendMasks,$7E0000
    tya
    clc
    adc a:.loword(textRowVramStep)
    tay
    lda a:.loword(windowTilesLeft)
    dec a
    sta a:.loword(windowTilesLeft)
    bne @copyPatternTiles
    tyx
    lda #$00FF
    sta a:$000E,x
    lda #$4880
    sta f:dialogueTileVram
    lda #$0110
    jsr Window_SetUploadSize
    sep #$20
    .a8
    rts

; Open step 1: draws the 2x2 seed of the window (tile $0120 in the four flips) at the open
; position from Window_LoadGeometry. The one-line window skips to step 3 with the rectangle
; at the text origin.
Window_OpenDrawSeed:
    jsr Window_LoadGeometry
    sta a:.loword(tileColumn)
    sta a:.loword(windowLeft)
    inc a
    sta a:.loword(windowRight)
    xba
    sta a:.loword(tileRow)
    sta a:.loword(windowTop)
    inc a
    sta a:.loword(windowBottom)
    .i16
    ldx #$0120
    jsr Window_PutTile
    inc a:.loword(tileRow)
    ldx #$8120
    jsr Window_PutTile
    dec a:.loword(tileRow)
    inc a:.loword(tileColumn)
    ldx #$4120
    jsr Window_PutTile
    inc a:.loword(tileRow)
    ldx #$C120
    jsr Window_PutTile
    inc a:.loword(windowOpenStep)
    lda a:.loword(windowKind)
    .a8
    cmp #WINDOW_KIND_SINGLE_LINE
    bne @done
    lda #$03
    sta a:.loword(windowOpenStep)
    lda a:.loword(windowOriginRow)
    sta a:.loword(windowTop)
    lda a:.loword(windowOriginColumn)
    dec a
    sta a:.loword(windowLeft)
@done:
    rts

; Open step 2: moves the left and right edges outwards, up to four columns per frame.
Window_OpenWiden:
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    .i16
    ldx #$0120
    jsr Window_PutTile
    inc a:.loword(tileRow)
    ldx #$8120
    jsr Window_PutTile
    dec a:.loword(tileColumn)
    lda a:.loword(tileColumn)
    sta a:.loword(windowLeft)
    dec a:.loword(loopColumns)
    beq @nextStep
    ldx #$8120
    jsr Window_PutTile
    dec a:.loword(tileRow)
    ldx #$0120
    jsr Window_PutTile
    dec a:.loword(tileColumn)
    lda a:.loword(tileColumn)
    sta a:.loword(windowLeft)
    dec a:.loword(loopColumns)
    beq @nextStep
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
    lda a:.loword(windowRight)
    sta a:.loword(tileColumn)
    ldx #$0120
    jsr Window_PutTile
    inc a:.loword(tileRow)
    ldx #$8120
    jsr Window_PutTile
    inc a:.loword(tileColumn)
    lda a:.loword(tileColumn)
    sta a:.loword(windowRight)
    dec a:.loword(loopColumns)
    beq @nextStep
    ldx #$8120
    jsr Window_PutTile
    dec a:.loword(tileRow)
    ldx #$0120
    jsr Window_PutTile
    inc a:.loword(tileColumn)
    lda a:.loword(tileColumn)
    sta a:.loword(windowRight)
    dec a:.loword(loopColumns)
    bne @done
@nextStep:
    inc a:.loword(windowOpenStep)
@done:
    rts

; Moves the two cells at (tileRow, tileColumn) and the row below one column to the left
; (Window_ClearTile returns the old entry, Window_PutTile stores it). Out: tileRow + 1,
; tileColumn - 1.
Window_ShiftCellsLeft:
    jsr Window_ClearTile
    dec a:.loword(tileColumn)
    jsr Window_PutTile
    inc a:.loword(tileColumn)
    inc a:.loword(tileRow)
    jsr Window_ClearTile
    dec a:.loword(tileColumn)
    jsr Window_PutTile
    rts

; Moves the two cells at (tileRow, tileColumn) and the row below one column to the right.
; Out: tileRow + 1, tileColumn + 1.
Window_ShiftCellsRight:
    jsr Window_ClearTile
    inc a:.loword(tileColumn)
    jsr Window_PutTile
    dec a:.loword(tileColumn)
    inc a:.loword(tileRow)
    jsr Window_ClearTile
    inc a:.loword(tileColumn)
    jsr Window_PutTile
    rts

; Open step 3: draws the full-width top and bottom edges as two adjacent rows from the
; style's edge tiles in Window_EdgeTiles (mirrored for the right half and the bottom row);
; resets windowSideTileOffset for step 4.
Window_OpenDrawEdges:
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
    lda a:.loword(windowWidth)
    inc a
    inc a
    lsr a
    bcc @leftHalfColumns
    inc a
@leftHalfColumns:
    sta a:.loword(loopColumns)
    .a8
    lda #$00
    xba
    lda a:.loword(windowStyle)
    rep #$20
    .a16
    asl a
    sta a:.loword(mulPartial)
    asl a
    asl a
    asl a
    asl a
    sec
    sbc a:.loword(mulPartial)
    tax
    sep #$20
    .a8
    phx
@topLeftHalf:
    lda f:Window_EdgeTiles,x
    xba
    inx
    lda f:Window_EdgeTiles,x
    inx
    xba
    txy
    tax
    jsr Window_PutTile
    tyx
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @topLeftHalf
    lda a:.loword(windowWidth)
    inc a
    inc a
    lsr a
    sta a:.loword(loopColumns)
    bcc @mirrorStart
    dex
    dex
@mirrorStart:
    dex
@topRightHalf:
    lda f:Window_EdgeTiles,x
    eor #$40
    xba
    dex
    lda f:Window_EdgeTiles,x
    dex
    txy
    tax
    jsr Window_PutTile
    tyx
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @topRightHalf
    lda a:.loword(windowWidth)
    inc a
    inc a
    lsr a
    bcc @bottomColumns
    inc a
@bottomColumns:
    sta a:.loword(loopColumns)
    inc a:.loword(tileRow)
    .i16
    ldx #$0000
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    plx
@bottomLeftHalf:
    lda f:Window_EdgeTiles,x
    xba
    inx
    lda f:Window_EdgeTiles,x
    inx
    eor #$80
    txy
    xba
    tax
    jsr Window_PutTile
    tyx
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @bottomLeftHalf
    lda a:.loword(windowWidth)
    inc a
    inc a
    lsr a
    sta a:.loword(loopColumns)
    bcc @bottomMirrorStart
    dex
    dex
@bottomMirrorStart:
    dex
@bottomRightHalf:
    lda f:Window_EdgeTiles,x
    eor #$C0
    xba
    dex
    lda f:Window_EdgeTiles,x
    dex
    txy
    tax
    jsr Window_PutTile
    tyx
    inc a:.loword(tileColumn)
    dec a:.loword(loopColumns)
    bne @bottomRightHalf
    stz a:.loword(windowSideTileOffset)
    stz a:.loword(windowSideTileOffset+1)
    inc a:.loword(windowOpenStep)
    rts

; Open step 4: moves the top edge up and the bottom edge down by one row per frame,
; filling the side tiles (Window_SideTiles[style * 8 + windowSideTileOffset], offset +2
; per frame) and the interior (tile $0118). loopRows counts both; if it ran out after the top
; row (an odd height; the Window_Size heights are even) the exit would leave the pushed side
; tile word on the stack.
Window_OpenGrowHeight:
    lda a:.loword(windowWidth)
    lsr a
    bcc @topColumns
    inc a
@topColumns:
    sta a:.loword(loopColumns)
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    lda a:.loword(windowTop)
    sta a:.loword(tileRow)
    .a8
    lda #$00
    xba
    lda a:.loword(windowStyle)
    rep #$20
    .a16
    asl a
    asl a
    asl a
    clc
    adc a:.loword(windowSideTileOffset)
    tax
    sep #$20
    .a8
    lda f:Window_SideTiles,x
    inx
    xba
    lda f:Window_SideTiles,x
    xba
    tax
    phx
    jsr Window_PutTile
    dec a:.loword(tileRow)
    jsr Window_PutTile
    inc a:.loword(tileColumn)
    inc a:.loword(tileRow)
@topInterior:
    .i16
    ldx #$0118
    jsr Window_PutTile
    dec a:.loword(tileRow)
    jsr Window_PutTile
    lda a:.loword(loopColumns)
    cmp #$01
    bne @topSecondCell
    lda a:.loword(windowWidth)
    lsr a
    bcs @topNextPair
@topSecondCell:
    inc a:.loword(tileColumn)
    inc a:.loword(tileRow)
    ldx #$0118
    jsr Window_PutTile
    dec a:.loword(tileRow)
    jsr Window_PutTile
@topNextPair:
    inc a:.loword(tileColumn)
    inc a:.loword(tileRow)
    dec a:.loword(loopColumns)
    bne @topInterior
    rep #$20
    .a16
    pla
    pha
    eor #$4000
    tax
    sep #$20
    .a8
    jsr Window_PutTile
    dec a:.loword(tileRow)
    jsr Window_PutTile
    lda a:.loword(tileRow)
    sta a:.loword(windowTop)
    dec a:.loword(loopRows)
    bne @growBottom
    brl @nextStep
@growBottom:
    lda a:.loword(windowWidth)
    lsr a
    bcc @bottomColumnCount
    inc a
@bottomColumnCount:
    sta a:.loword(loopColumns)
    lda a:.loword(windowBottom)
    sta a:.loword(tileRow)
    lda a:.loword(windowLeft)
    sta a:.loword(tileColumn)
    rep #$20
    .a16
    pla
    eor #$8000
    tax
    phx
    sep #$20
    .a8
    jsr Window_PutTile
    inc a:.loword(tileRow)
    jsr Window_PutTile
    inc a:.loword(tileColumn)
    dec a:.loword(tileRow)
@bottomInterior:
    ldx #$0118
    jsr Window_PutTile
    inc a:.loword(tileRow)
    jsr Window_PutTile
    inc a:.loword(tileColumn)
    dec a:.loword(tileRow)
    lda a:.loword(loopColumns)
    cmp #$01
    bne @bottomSecondCell
    lda a:.loword(windowWidth)
    lsr a
    bcs @bottomNextPair
@bottomSecondCell:
    ldx #$0118
    jsr Window_PutTile
    inc a:.loword(tileRow)
    jsr Window_PutTile
    inc a:.loword(tileColumn)
    dec a:.loword(tileRow)
@bottomNextPair:
    dec a:.loword(loopColumns)
    bne @bottomInterior
    rep #$20
    .a16
    pla
    eor #$4000
    tax
    sep #$20
    .a8
    jsr Window_PutTile
    inc a:.loword(tileRow)
    jsr Window_PutTile
    lda a:.loword(tileRow)
    sta a:.loword(windowBottom)
    dec a:.loword(loopRows)
    bne @nextSideTile
@nextStep:
    inc a:.loword(windowOpenStep)
@nextSideTile:
    inc a:.loword(windowSideTileOffset)
    inc a:.loword(windowSideTileOffset)
    rts

; Open last step: resets the print cursor, ends the code, clears dialogueFlags bits 0 and 2
; and dialogueSingleLine bits 0-1, steps the stream past the code, then
; Dialogue_RestoreStream (back to the saved stream when the gold window is current).
Window_OpenFinish:
    stz a:.loword(windowOpenStep)
    jsr Print_ResetCursor
    stz a:.loword(dialogueCode)
    lda f:dialogueFlags
    .a8
    and #$FF ^ (DIALOGUE_ROW_FULL|DIALOGUE_GOLD_PENDING)
    sta f:dialogueFlags
    lda f:dialogueSingleLine
    and #$FC
    sta f:dialogueSingleLine
    rep #$20
    .a16
    lda f:textStreamPtr
    inc a
    sta f:textStreamPtr
    sep #$20
    .a8
    jsr Dialogue_RestoreStream
    rts

; dialogueTileSize = $0100.
Window_SetRowUploadSize:
    rep #$20
    .a16
    lda #$0100
    sta f:dialogueTileSize
    sep #$20
    .a8
    rts

; Loads the geometry of windowKind from Window_Tables: windowHeight/Width (and
; loopRows/Columns), dialogueTilemapSize ($0500 for the gold window), and unless closing
; windowTextRows/Columns and windowOriginRow/Column.
; Out: A = left column, B = top row of the window (of the closed position for [close]).
; Switches DB to $C7 while reading; X and Y clobbered.
Window_LoadGeometry:
    phb
    .a8
    lda #$C7
    pha
    plb
    lda #$00
    xba
    lda f:windowKind
    asl a
    tax
    lda a:Window_Size,x
    xba
    lda a:Window_Size+1,x
    tay
    lda a:Window_TilemapSize,x
    sta f:dialogueTilemapSize
    lda a:Window_TilemapSize+1,x
    sta f:dialogueTilemapSize+1
    lda f:windowKind
    cmp #WINDOW_KIND_GOLD
    bne @checkClosing
    rep #$20
    .a16
    lda #$0500
    sta f:dialogueTilemapSize
    sep #$20
    .a8
@checkClosing:
    lda f:dialogueCode
    cmp #TEXT_CODE_CLOSE
    beq @closePosition
    rep #$20
    .a16
    lda a:Window_TextSize,x
    sta f:windowTextRows
    lda a:Window_Origin,x
    sta f:windowOriginRow
    sep #$20
    .a8
    lda a:Window_OpenPosition,x
    xba
    lda a:Window_OpenPosition+1,x
    bra @setSize
@closePosition:
    lda a:Window_ClosePosition,x
    xba
    lda a:Window_ClosePosition+1,x
@setSize:
    plb
    rep #$20
    .a16
    pha
    tya
    xba
    sta a:.loword(loopRows)
    sta a:.loword(windowHeight)
    pla
    sep #$20
    .a8
    rts

; Copies 3 colours (6 bytes) from Pal_WindowColourSets+Y to bgPaletteShadow+2+X and sets
; bgPaletteShadow entries 2 and 10 (fixed, not X-relative) to the colour of windowStyle.
; In: X, Y byte offsets; DB = $7E. Out: Y advanced by 6, X = windowStyle * 2.
Window_LoadPaletteColours:
    phb
    .a8
    lda #$D2
    pha
    plb
    lda #$06
@copyColour:
    xba
    lda a:Pal_WindowColourSets,y
    sta f:bgPaletteShadow+2,x
    xba
    inx
    iny
    dec a
    bne @copyColour
    plb
    rep #$20
    .a16
    lda a:.loword(windowStyle)
    and #$00FF
    asl a
    tax
    lda a:.loword(windowColours),x
    sta f:bgPaletteShadow+4
    sta f:bgPaletteShadow+20
    sep #$20
    .a8
    rts
