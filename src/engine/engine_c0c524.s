; engine/engine_c0c524.s
; C0:C524-C0:D1FE  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Map_LoadNpcPalettes, Map_UpdateScrollRequests, Map_UploadTilemapStrips
.export Map_DrawFirstScreenFar, Map_BuildLayers, Map_RefreshLayersFar, Map_DrawScreenFar
.export Camera_Move

; Header byte 7 (A): mapEntityMode = $80 when it is $FF, else 0; then sprite palettes 4-7 (colours
; 1-15, Y = $82 / $A2 / $C2 / $E2) from the four palette numbers at Map_NpcPaletteSets + (A & $7F) * 4
; through Map_CopySpritePalette. DB = $7E inside, restored.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts (16-bit A and index).
Map_LoadNpcPalettes:
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    pha
    cmp #$FF
    lda #$00
    ror a
    sta z:mapEntityMode
    pla
    rep #$30
    .a16
    .i16
    and #$007F
    asl a
    asl a
    tax
    lda f:Map_NpcPaletteSets,x
    ldy #$0082
    jsr Map_CopySpritePalette
    lda f:Map_NpcPaletteSets+1,x
    ldy #$00A2
    jsr Map_CopySpritePalette
    lda f:Map_NpcPaletteSets+2,x
    ldy #$00C2
    jsr Map_CopySpritePalette
    lda f:Map_NpcPaletteSets+3,x
    ldy #$00E2
    jsr Map_CopySpritePalette
    plb
    rts

; Copies sprite palette A (low byte; 15 colours, 30 bytes each, from Pal_Sprites) to
; spritePaletteShadow and spritePaletteCopy at Y (Y ^ $80, the other half, when spritePaletteShift is
; set). X preserved; uses rowColoursLeft.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts.
Map_CopySpritePalette:
    phx
    sep #$20
    .a8
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    lda #$0F
    sta z:rowColoursLeft
    stz z:rowColoursLeft+1
    rep #$20
    .a16
    lda z:spritePaletteShift
    beq @setSource
    tya
    eor #$0080
    tay
@setSource:
    lda f:RDMPYL
    tax
@copyLoop:
    lda f:Pal_Sprites,x
    sta a:spritePaletteShadow,y
    sta a:.loword(spritePaletteCopy),y
    iny
    iny
    inx
    inx
    dec z:rowColoursLeft
    bne @copyLoop
    plx
    rts

; Compares cameraX1/Y1 (and cameraX2/Y2 with layer2Present) with drawnX1..drawnY2 in 16-pixel cells
; and sets columnDrawRequest / rowDrawRequest (bits 0-1 layer 1, 2-3 layer 2: 1 = moved forward,
; 2 = back, also across the wrap to 0), then Map_BuildRequestedRows and Map_BuildRequestedColumns.
; With layer 2 and bgModeShadow bit 2 it clears both requests and returns without building.
; Entered with A 16-bit, X/Y 16-bit (traced); ends with jmp Map_BuildRequestedColumns.
Map_UpdateScrollRequests:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx #$00
    txy
    lda z:drawnX1
    bne @x1Drawn
    lda z:cameraX1
    and #$FFF0
    beq @y1
    sta z:drawnX1
    cmp #$0010
    beq @x1Forward
    bne @x1Back
@x1Drawn:
    lda z:cameraX1
    and #$FFF0
    bne @x1Compare
    lda z:drawnX1
    stz z:drawnX1
    cmp #$0010
    beq @x1Back
    bne @x1Forward
@x1Compare:
    cmp z:drawnX1
    beq @y1
    sta z:drawnX1
    bpl @x1Forward
@x1Back:
    inx
@x1Forward:
    inx
@y1:
    lda z:drawnY1
    bne @y1Drawn
    lda z:cameraY1
    and #$FFF0
    beq @layer2
    sta z:drawnY1
    cmp #$0010
    beq @y1Forward
    bne @y1Back
@y1Drawn:
    lda z:cameraY1
    and #$FFF0
    bne @y1Compare
    lda z:drawnY1
    stz z:drawnY1
    cmp #$0010
    beq @y1Back
    bne @y1Forward
@y1Compare:
    cmp z:drawnY1
    beq @layer2
    sta z:drawnY1
    bpl @y1Forward
@y1Back:
    iny
@y1Forward:
    iny
@layer2:
    stx z:columnDrawRequest
    sty z:rowDrawRequest
    ldx z:layer2Present
    beq @buildStrips
    ldx #$00
    txy
    lda z:drawnX2
    bne @x2Drawn
    lda z:cameraX2
    and #$FFF0
    beq @y2
    sta z:drawnX2
    cmp #$0010
    beq @x2Forward
    bne @x2Back
@x2Drawn:
    lda z:cameraX2
    and #$FFF0
    bne @x2Compare
    lda z:drawnX2
    stz z:drawnX2
    cmp #$0010
    beq @x2Back
    bne @x2Forward
@x2Compare:
    cmp z:drawnX2
    beq @y2
    sta z:drawnX2
    bpl @x2Forward
@x2Back:
    inx
@x2Forward:
    inx
@y2:
    lda z:drawnY2
    bne @y2Drawn
    lda z:cameraY2
    and #$FFF0
    beq @mergeLayer2
    sta z:drawnY2
    cmp #$0010
    beq @y2Forward
    bne @y2Back
@y2Drawn:
    lda z:cameraY2
    and #$FFF0
    bne @y2Compare
    lda z:drawnY2
    stz z:drawnY2
    cmp #$0010
    beq @y2Back
    bne @y2Forward
@y2Compare:
    cmp z:drawnY2
    beq @mergeLayer2
    sta z:drawnY2
    bpl @y2Forward
@y2Back:
    iny
@y2Forward:
    iny
@mergeLayer2:
    sep #$20
    .a8
    lda z:bgModeShadow
    bit #$04
    beq @storeLayer2
    stz z:columnDrawRequest
    stz z:rowDrawRequest
    rts
@storeLayer2:
    txa
    asl a
    asl a
    ora z:columnDrawRequest
    sta z:columnDrawRequest
    tya
    asl a
    asl a
    ora z:rowDrawRequest
    sta z:rowDrawRequest
@buildStrips:
    jsr Map_BuildRequestedRows
    jmp Map_BuildRequestedColumns

; NMI: DMA of the built strips, two tile lines each: columns (VMAIN $81, $40 bytes at column VRAM and
; +1) from 7F:D200 (columnDrawRequest bit 7, column1Vram) / 7F:D280 (bit 6, column2Vram); rows
; (VMAIN $80, split at the 32-tile wrap into row lengths A / B) from 7F:D000 (rowDrawRequest bit 7,
; row1Vram) / 7F:D100 (bit 6, row2Vram; the row VRAM address is moved to the second line). Clears
; both requests.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_UploadTilemapStrips:
    sep #$20
    .a8
    rep #$10
    .i16
    stz a:DASH7
    lda #$7F
    sta a:A1B7
    ldx #$1801
    stx a:DMAP7
    lda #$81
    sta a:VMAIN
    lda z:columnDrawRequest
    bpl @column2
    ldx #$D200
    stx a:A1TL7
    ldx z:column1Vram
    stx a:VMADDL
    lda #$40
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    ldx z:column1Vram
    inx
    stx a:VMADDL
    lda #$40
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
@column2:
    bit z:columnDrawRequest
    bvc @rows
    ldx #$D280
    stx a:A1TL7
    ldx z:column2Vram
    stx a:VMADDL
    lda #$40
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    ldx z:column2Vram
    inx
    stx a:VMADDL
    lda #$40
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
@rows:
    stz z:columnDrawRequest
    lda #$80
    sta a:VMAIN
    lda z:rowDrawRequest
    bpl @row2
    ldx #$D000
    stx a:A1TL7
    ldx z:row1Vram
    stx a:VMADDL
    lda z:row1LengthA
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    rep #$20
    .a16
    lda z:row1Vram
    ora #$0020
    sta z:row1Vram
    eor #$0420
    and #$FFE0
    sta a:VMADDL
    sep #$20
    .a8
    lda z:row1LengthB
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    ldx z:row1Vram
    stx a:VMADDL
    lda z:row1LengthA
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    lda z:row1LengthB
    sta a:DASL7
    rep #$20
    .a16
    lda z:row1Vram
    eor #$0400
    and #$FFE0
    sta a:VMADDL
    sep #$20
    .a8
    lda #$80
    sta a:MDMAEN
@row2:
    bit z:rowDrawRequest
    bvc @done
    ldx #$D100
    stx a:A1TL7
    ldx z:row2Vram
    stx a:VMADDL
    lda z:row2LengthA
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    rep #$20
    .a16
    lda z:row2Vram
    ora #$0020
    sta z:row2Vram
    eor #$0420
    and #$FFE0
    sta a:VMADDL
    sep #$20
    .a8
    lda z:row2LengthB
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    ldx z:row2Vram
    stx a:VMADDL
    lda z:row2LengthA
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
    lda z:row2LengthB
    sta a:DASL7
    rep #$20
    .a16
    lda z:row2Vram
    eor #$0400
    and #$FFE0
    sta a:VMADDL
    sep #$20
    .a8
    lda #$80
    sta a:MDMAEN
@done:
    stz z:rowDrawRequest
    rts

; Builds the requested rows (Map_BuildRows with DB = $7F) when rowDrawRequest is non-zero and below
; $C0; with no request, the pending row (Map_BuildPendingRow) when pendingRowFlags is set.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
Map_BuildRequestedRows:
    sep #$30
    .a8
    .i8
    lda z:rowDrawRequest
    beq Map_BuildPendingRowIfAny
    cmp #$C0
    bcc Map_BuildRowsInBank7F

; The rts shared by Map_BuildRequestedRows and the request handlers after it.
Map_BuildRowsDone:
    rts

; No row requested: builds the pending row (Map_BuildPendingRow) when pendingRowFlags is nonzero.
Map_BuildPendingRowIfAny:
    lda z:pendingRowFlags
    beq Map_BuildRowsDone
    brl Map_BuildPendingRow

; A row is requested (rowDrawRequest < $C0): Map_BuildRows with DB = $7F, A = the request.
Map_BuildRowsInBank7F:
    tax
    phb
    .a8
    lda #$7F
    pha
    plb
    txa
    jsr Map_BuildRows
    sep #$20
    plb
    rts

; Row requests in A: layer 1 (bits 0-1) Map_BuildRowLayer1 and rowDrawRequest |= $80, layer 2
; (bits 2-3 of rowDrawRequest) Map_BuildRowLayer2 and |= $40; buildEdgeOffset = $F0 (bottom edge)
; for a forward move (1), 0 (top edge) otherwise. DB = $7F.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_BuildRows:
    .a8
    and #$03
    beq @layer2
    cmp #$02
    rep #$20
    .a16
    lda #$0000
    bcs @setOffset
    lda #$00F0
@setOffset:
    sta z:buildEdgeOffset
    jsr Map_BuildRowLayer1
    sep #$20
    .a8
    lda #$80
    tsb z:rowDrawRequest
@layer2:
    sep #$30
    .i8
    lda z:rowDrawRequest
    lsr a
    lsr a
    and #$03
    beq Map_BuildRowsDone
    cmp #$02
    rep #$20
    .a16
    lda #$0000
    bcs @setOffset2
    lda #$00F0
@setOffset2:
    sta z:buildEdgeOffset
    jsr Map_BuildRowLayer2
    sep #$20
    .a8
    lda #$40
    tsb z:rowDrawRequest
    rts

; Builds the row queued in pendingRowFlags / pendingRowOffset: buildEdgeOffset = pendingRowOffset,
; which then moves up 16 pixels; bit 6 of pendingRowFlags is cleared (a second row follows next
; time), else the flags are cleared; bit 7 picks layer 2 (rowDrawRequest = $40, Map_BuildRowLayer2)
; over layer 1 ($80, Map_BuildRowLayer1). DB = $7F inside, restored.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_BuildPendingRow:
    phb
    .a8
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    lda z:pendingRowOffset
    and #$00FF
    sta z:buildEdgeOffset
    sep #$20
    .a8
    sec
    sbc #$10
    sta z:pendingRowOffset
    bit z:pendingRowFlags
    lda z:pendingRowFlags
    bvc @clearFlags
    eor #$40
    sta z:pendingRowFlags
    bra @pickLayer
@clearFlags:
    stz z:pendingRowFlags
@pickLayer:
    bmi @layer2
    lda #$80
    sta z:rowDrawRequest
    jsr Map_BuildRowLayer1
    bra @done
@layer2:
    lda #$40
    sta z:rowDrawRequest
    jsr Map_BuildRowLayer2
@done:
    sep #$20
    plb
    rts

; Builds one layer 1 row of tilemap words: the metatile row at cameraY1 + buildEdgeOffset (wrapped at
; layer1PixelHeight) from column cameraX1 / 16, 17 metatiles wrapping at layer1Width, words 0-1 of
; each metatile to the top line (layer1RowTiles, 7F:D000) and words 2-3 to the bottom line (+$44).
; Sets row1Vram ($5000 + row of bg1ScrollY + buildEdgeOffset, column of bg1ScrollX, +$400 for the
; right screen) and the split lengths row1LengthA / row1LengthB (together $44 bytes). DB = $7F.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts (16-bit A and index).
Map_BuildRowLayer1:
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:cameraY1
    clc
    adc z:buildEdgeOffset
    cmp z:layer1PixelHeight
    bcc @rowWrapped
    sbc z:layer1PixelHeight
@rowWrapped:
    and #$07F0
    asl a
    asl a
    asl a
    adc z:layer1Origin
    sta z:buildCellPtr
    lda z:cameraX1
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:buildCellX
    rep #$20
    .a16
    lda z:buildEdgeOffset
    clc
    adc z:bg1ScrollY
    and #$00F0
    asl a
    asl a
    ora #$5000
    sta z:row1Vram
    lda z:bg1ScrollX
    sep #$30
    .a8
    lsr a
    lsr a
    lsr a
    and #$1E
    pha
    ora z:row1Vram
    sta z:row1Vram
    pla
    asl a
    adc #$04
    sta z:row1LengthB
    sec
    sbc #$04
    eor #$3F
    inc a
    sta z:row1LengthA
    xba
    beq @startRow
    lda #$04
    tsb z:row1Vram+1
@startRow:
    ldx #$00
@cellLoop:
    sep #$30
    ldy z:buildCellX
    tya
    inc a
    sta z:buildCellX
    cmp z:layer1Width
    bcc @columnWrapped
    sbc z:layer1Width
    sta z:buildCellX
@columnWrapped:
    lda (buildCellPtr),y
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    asl a
    asl a
    tay
    lda a:.loword(layer1Metatiles),y
    sta a:.loword(layer1RowTiles),x
    lda a:.loword(layer1Metatiles+4),y
    sta a:.loword(layer1RowTiles+68),x
    inx
    inx
    lda a:.loword(layer1Metatiles+2),y
    sta a:.loword(layer1RowTiles),x
    lda a:.loword(layer1Metatiles+6),y
    sta a:.loword(layer1RowTiles+68),x
    inx
    inx
    cpx #$0044
    bcc @cellLoop
    rts

; Builds the requested columns (Map_BuildColumns with DB = $7F) when columnDrawRequest is non-zero and
; below $C0.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Map_BuildRequestedColumns:
    sep #$30
    .a8
    .i8
    lda z:columnDrawRequest
    beq Map_BuildColumnsDone
    cmp #$C0
    bcc Map_BuildColumnsInBank7F

; The rts shared by Map_BuildRequestedColumns and the request handlers after it.
Map_BuildColumnsDone:
    rts

; A column is requested (columnDrawRequest < $C0): Map_BuildColumns with DB = $7F, A = the request.
Map_BuildColumnsInBank7F:
    tax
    phb
    .a8
    lda #$7F
    pha
    plb
    txa
    jsr Map_BuildColumns
    sep #$20
    plb
    rts

; Column requests in A: layer 1 (bits 0-1) Map_BuildColumnLayer1 and columnDrawRequest |= $80,
; layer 2 (bits 2-3 of columnDrawRequest) Map_BuildColumnLayer2 and |= $40; buildEdgeOffset = $100
; (right edge) for a forward move (1), 0 (left edge) otherwise. DB = $7F.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_BuildColumns:
    .a8
    and #$03
    beq @layer2
    cmp #$02
    rep #$20
    .a16
    lda #$0000
    bcs @setOffset
    lda #$0100
@setOffset:
    sta z:buildEdgeOffset
    jsr Map_BuildColumnLayer1
    sep #$20
    .a8
    lda #$80
    tsb z:columnDrawRequest
@layer2:
    sep #$30
    .i8
    lda z:columnDrawRequest
    lsr a
    lsr a
    and #$03
    beq Map_BuildColumnsDone
    cmp #$02
    rep #$20
    .a16
    lda #$0000
    bcs @setOffset2
    lda #$0100
@setOffset2:
    sta z:buildEdgeOffset
    jsr Map_BuildColumnLayer2
    sep #$20
    .a8
    lda #$40
    tsb z:columnDrawRequest
    rts

; Builds one layer 1 column of tilemap words: the metatile column at cameraX1 + buildEdgeOffset
; (wrapped at layer1PixelWidth), 16 metatiles down from the row of cameraY1, wrapping at
; layer1PixelHeight; words 0 / 2 to the left line (layer1ColumnTiles, 7F:D200) and 1 / 3 to the right
; line (+$40), starting at the buffer position of bg1ScrollY so it lines up with the VRAM column.
; column1Vram = $5000 (or $5400 for the right screen) + column of bg1ScrollX + buildEdgeOffset.
; DB = $7F.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts (16-bit A and index).
Map_BuildColumnLayer1:
    sep #$30
    .a8
    .i8
    rep #$20
    .a16
    lda z:cameraY1
    and #$07F0
    sta z:columnTopY
    asl a
    asl a
    asl a
    adc z:layer1Origin
    sta z:buildCellPtr
    lda z:layer1PixelHeight
    sec
    sbc z:columnTopY
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:columnRowsBeforeWrap
    lda z:cameraX1
    clc
    adc z:buildEdgeOffset
    cmp z:layer1PixelWidth
    bcc @columnIndex
    sbc z:layer1PixelWidth
@columnIndex:
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:buildColumn
    sep #$20
    .a8
    ora z:buildCellPtr
    sta z:buildCellPtr
    rep #$20
    .a16
    lda z:bg1ScrollX
    clc
    adc z:buildEdgeOffset
    sep #$20
    .a8
    lsr a
    lsr a
    lsr a
    and #$1E
    sta z:column1Vram
    xba
    lsr a
    lda #$50
    bcc @storeVramHigh
    lda #$54
@storeVramHigh:
    sta z:column1Vram+1
    lda #$10
    sta z:columnCellsLeft
    stz z:columnCellsLeft+1
    lda z:bg1ScrollY
    lsr a
    lsr a
    and #$FC
    tax
    rep #$30
    .a16
    .i16
@cellLoop:
    lda (buildCellPtr)
    and #$00FF
    asl a
    asl a
    asl a
    tay
    lda z:buildCellPtr
    clc
    adc #$0080
    sta z:buildCellPtr
    dec z:columnRowsBeforeWrap
    bne @copyMetatile
    lda z:layer1Origin
    ora z:buildColumn
    sta z:buildCellPtr
@copyMetatile:
    lda a:.loword(layer1Metatiles),y
    sta a:.loword(layer1ColumnTiles),x
    lda a:.loword(layer1Metatiles+2),y
    sta a:.loword(layer1ColumnTiles+64),x
    inx
    inx
    lda a:.loword(layer1Metatiles+4),y
    sta a:.loword(layer1ColumnTiles),x
    lda a:.loword(layer1Metatiles+6),y
    sta a:.loword(layer1ColumnTiles+64),x
    inx
    inx
    cpx #$0040
    bcc @nextCell
    ldx #$0000
@nextCell:
    dec z:columnCellsLeft
    bne @cellLoop
    rts

; Far entry of Map_DrawFirstScreen (Screen_ReloadState).
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rtl.
Map_DrawFirstScreenFar:
    jsr Map_DrawFirstScreen
    rtl

; Assembles the layers: layer widths and layer2Present cleared, Map_LoadFrames,
; Map_NumberTriggerTiles, layer1Origin = 0, layer2Origin = $4000. With mapChangeFlags bit 7 the
; camera comes from Camera_RestoreSaved (bra Map_DrawFirstScreen); else it is centred on the door
; target: cameraX1 = doorTargetX (bits 0-6) * 16 - $78, cameraY1 = (doorTargetY >> 1) * 16 - $68
; (bit 0 of doorTargetY -> doorOnLayer2 bit 7), both wrapped, layer 2 cameras wrapped to its size,
; drawnX1..drawnY2 = the cameras & $FFF0.
; Entered with A 16-bit, X/Y 16-bit (traced); falls through into Map_DrawFirstScreen.
Map_BuildLayers:
    sep #$20
    .a8
    stz z:layer1Width
    stz z:layer2Width
    stz z:layer2Present
    jsr Map_LoadFrames
    jsr Map_NumberTriggerTiles
    rep #$20
    .a16
    sep #$10
    .i8
    lda #$0000
    sta z:layer1Origin
    lda #$4000
    sta z:layer2Origin
    ldx z:mapChangeFlags
    bpl @centreOnDoor
    jsl Camera_RestoreSaved
    bra Map_DrawFirstScreen
@centreOnDoor:
    lda z:doorTargetX
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sec
    sbc #$0078
    bpl @storeCameraX
    adc z:layer1PixelWidth
@storeCameraX:
    sta z:cameraX1
    pha
    and #$FFF0
    sta z:drawnX1
    pla
    ldx z:layer2Present
    beq @cameraY
@wrapX2:
    cmp z:layer2PixelWidth
    bcc @storeCameraX2
    sbc z:layer2PixelWidth
    bra @wrapX2
@storeCameraX2:
    sta z:cameraX2
    and #$FFF0
    sta z:drawnX2
@cameraY:
    sep #$20
    .a8
    lda z:doorTargetY
    lsr a
    ror z:doorOnLayer2
    rep #$20
    .a16
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sec
    sbc #$0068
    bpl @storeCameraY
    adc z:layer1PixelHeight
@storeCameraY:
    sta z:cameraY1
    pha
    and #$FFF0
    sta z:drawnY1
    pla
    ldx z:layer2Present
    beq Map_DrawFirstScreen
@wrapY2:
    cmp z:layer2PixelHeight
    bcc @storeCameraY2
    sbc z:layer2PixelHeight
    bra @wrapY2
@storeCameraY2:
    sta z:cameraY2
    and #$FFF0
    sta z:drawnY2

; Draws the first 16 metatile rows of layer 1 (and layer 2 with layer2Present) straight to VRAM, no
; NMI wait (the display is off during Map_Load): bg scroll = camera & $0F, then per row
; Map_BuildRequestedRows, Map_UploadTilemapStrips, Map_AdvanceDrawRow; camera Y and bg Y scroll are
; restored afterwards.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
Map_DrawFirstScreen:
    rep #$20
    .a16
    sep #$10
    .i8
    lda z:cameraX1
    and #$000F
    sta z:bg1ScrollX
    lda z:cameraX2
    and #$000F
    sta z:bg2ScrollX
    lda z:cameraY1
    pha
    and #$000F
    sta z:bg1ScrollY
    pha
    lda z:cameraY2
    pha
    and #$000F
    sta z:bg2ScrollY
    pha
    ldx #$10
@rowLoop:
    phx
    ldx #$02
    ldy z:layer2Present
    beq @requestRows
    ldx #$0A
@requestRows:
    stx z:rowDrawRequest
    ldx #$00
    stx z:columnDrawRequest
    jsr Map_BuildRequestedRows
    jsr Map_UploadTilemapStrips
    jsr Map_AdvanceDrawRow
    sep #$10
    plx
    dex
    bne @rowLoop
    rep #$20
    sep #$10
    pla
    sta z:bg2ScrollY
    pla
    sta z:cameraY2
    pla
    sta z:bg1ScrollY
    pla
    sta z:cameraY1
    rts

; Moves the row being drawn 16 pixels down (both layers).
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Map_AdvanceDrawRow:
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:cameraY1
    clc
    adc #$0010
    cmp z:layer1PixelHeight
    bcc @storeY1
    sbc z:layer1PixelHeight
@storeY1:
    sta z:cameraY1
    lda z:bg1ScrollY
    clc
    adc #$0010
    sta z:bg1ScrollY
    sep #$20
    .a8
    lda z:layer2Present
    beq @done
    rep #$20
    .a16
    lda z:cameraY2
    clc
    adc #$0010
    cmp z:layer2PixelHeight
    bcc @storeY2
    sbc z:layer2PixelHeight
@storeY2:
    sta z:cameraY2
    lda z:bg2ScrollY
    clc
    adc #$0010
    sta z:bg2ScrollY
@done:
    rts

; Far (Event_OpRebuildMap, Event_OpDrawMapPiece): DB = 0 (not restored), saves displayStateBlock
; ($20-$2F) to savedDisplayState, Map_RefreshLayers with the caller's carry, restores.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rtl (16-bit A and index).
Map_RefreshLayersFar:
    sep #$20
    .a8
    lda #$00
    pha
    plb
    rep #$30
    .a16
    .i16
    php
    ldx #$000E
@saveLoop:
    lda z:displayStateBlock,x
    sta a:savedDisplayState,x
    dex
    dex
    bpl @saveLoop
    plp
    jsr Map_RefreshLayers
    rep #$30
    ldx #$000E
@restoreLoop:
    lda a:savedDisplayState,x
    sta z:displayStateBlock,x
    dex
    dex
    bpl @restoreLoop
    rtl

; Carry set: rebuilds the layers of the map; carry clear: draws one piece. Then
; Map_DrawScreen.
; Entered with A 16-bit, X/Y 16-bit (traced); falls through into the next routine.
Map_RefreshLayers:
    sep #$20
    .a8
    bcc @onePiece
    jsr Map_LoadFrames
    jsr Map_NumberTriggerTiles
    bra Map_DrawScreen
@onePiece:
    phb
    lda #$7F
    pha
    plb
    jsr Map_ClearStampTable
    rep #$20
    .a16
    stz z:stampPlaceCount
    jsr Map_DrawPiece
    plb

; Redraws the 16 metatile rows of the screen with the display on: per row Map_BuildRequestedRows,
; an NMI wait (NMI_REQUEST_WAIT), Map_UploadTilemapStrips and Map_AdvanceDrawRow; camera Y and bg Y
; scroll are restored afterwards.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_DrawScreen:
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:cameraY1
    pha
    lda z:bg1ScrollY
    pha
    lda z:cameraY2
    pha
    lda z:bg2ScrollY
    pha
    ldx #$10
@rowLoop:
    phx
    ldx #$02
    ldy z:layer2Present
    beq @requestRows
    ldx #$0A
@requestRows:
    stx z:rowDrawRequest
    ldx #$00
    stx z:columnDrawRequest
    jsr Map_BuildRequestedRows
    sep #$20
    .a8
    lda #NMI_REQUEST_WAIT
    tsb z:nmiRequest
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi
    jsr Map_UploadTilemapStrips
    jsr Map_AdvanceDrawRow
    sep #$10
    plx
    dex
    bne @rowLoop
    rep #$20
    .a16
    pla
    sta z:bg2ScrollY
    pla
    sta z:cameraY2
    pla
    sta z:bg1ScrollY
    pla
    sta z:cameraY1
    rts

; Far entry of Map_DrawScreen.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rtl.
Map_DrawScreenFar:
    jsr Map_DrawScreen
    rtl

; Runs each 5-byte frame record of map mapId (bank $C8, Map_FramePointers[mapId] up to the next map's
; pointer) through Map_LoadFrame, with DB = $7F (restored).
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts (8-bit A and index).
Map_LoadFrames:
    rep #$30
    .a16
    .i16
    lda z:mapId
    asl a
    tax
    lda f:Map_FramePointers,x
    sta z:frameListPtr
    lda f:Map_FramePointers+2,x
    sta z:frameListEnd
    sep #$30
    .a8
    .i8
    lda #$C8
    sta z:frameListPtr+2
    phb
    lda #$7F
    pha
    plb
@frameLoop:
    jsr Map_LoadFrame
    rep #$30
    .a16
    .i16
    lda z:frameListPtr
    clc
    adc #$0005
    sta z:frameListPtr
    cmp z:frameListEnd
    bcc @frameLoop
    sep #$30
    .a8
    .i8
    plb
    rts

; Zeroes the stamp table 7F:FF00-FFFF (256 bytes; needs DB = $7F).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts (16-bit A).
Map_ClearStampTable:
    rep #$20
    .a16
    sep #$10
    .i8
    ldx #$00
    txa
@clearLoop:
    sta a:.loword(stampTable),x
    inx
    inx
    bne @clearLoop
    rts

; One frame record at frameListPtr (DB = $7F): clears the stamp table and stampPlaceCount; a first
; byte $FE / $FF is a layer 1 / layer 2 marker (skipped; record bytes 3-4 after it halved give the
; layer's origin column / row -> layer1Origin or layer2Origin, the latter + $4000 and
; layer2Present++). Then the event flag range test: event flag [byte 0] must lie between the high
; and low nibble of byte 1, else rts. Then drawPieceId = byte 2 + bit 0 of byte 3 * $100 + bit 0
; of byte 4 * $200, and pieceRowAddr = row (byte 4 >> 1) * $80 + column (byte 3 >> 1), + $4000 on
; layer 2.
; Entered with A 16-bit, X/Y 16-bit (traced); falls through into Map_DrawPiece.
Map_LoadFrame:
    jsr Map_ClearStampTable
    sep #$30
    .a8
    .i8
    stz z:stampPlaceCount
    stz z:stampPlaceCountHi
    ldy #$00
    lda [frameListPtr],y
    cmp #$FE
    bcc @frame
    inc z:frameListPtr
    bne @layerMarker
    inc z:frameListPtr+1
@layerMarker:
    cmp #$FF
    beq @layer2Marker
    ldy #$03
    lda [frameListPtr],y
    lsr a
    sta z:layer1OriginCol
    iny
    lda [frameListPtr],y
    lsr a
    sta z:layer1OriginRow
    xba
    lda z:layer1OriginCol
    asl a
    rep #$20
    .a16
    lsr a
    sta z:layer1Origin
    sep #$20
    .a8
    stz z:pieceRowAddr+1
    bra @readFlag
@layer2Marker:
    lda #$40
    sta z:pieceRowAddr+1
    ldy #$03
    lda [frameListPtr],y
    lsr a
    sta z:layer2OriginCol
    iny
    lda [frameListPtr],y
    lsr a
    sta z:layer2OriginRow
    ora #$80
    xba
    lda z:layer2OriginCol
    asl a
    rep #$20
    .a16
    lsr a
    sta z:layer2Origin
    sep #$20
    .a8
    inc z:layer2Present
@readFlag:
    ldy #$00
    lda [frameListPtr],y
@frame:
    tax
    lda f:eventFlags,x
    sta z:frameFlagValue
    iny
    lda [frameListPtr],y
    pha
    and #$0F
    sta z:frameFlagMax
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:frameFlagMin
    lda z:frameFlagValue
    cmp z:frameFlagMin
    bcs @testMax
@outOfRange:
    rts
@testMax:
    cmp z:frameFlagMax
    beq @inRange
    bcs @outOfRange
@inRange:
    iny
    lda z:pieceRowAddr+1
    and #$40
    sta z:pieceRowAddr+1
    lda [frameListPtr],y
    sta z:drawPieceId
    iny
    lda [frameListPtr],y
    lsr a
    ror z:drawPieceId+1
    asl a
    sta z:pieceRowAddr
    iny
    lda [frameListPtr],y
    lsr a
    rol z:drawPieceId+1
    rol z:drawPieceId+1
    lsr a
    ora z:pieceRowAddr+1
    sta z:pieceRowAddr+1
    ror z:pieceRowAddr

; Draws piece drawPieceId (10 bits) at pieceRowAddr (bank $7F): the piece's bank ($CD, $CE, $CF or
; $CC by the limits in the first three words of MapPieces_TableAndData) and address (word table at
; MapPieces_TableAndData + 4); header bytes 0-1 = width - 1 / height - 1 (* 2, bit 0 = stamp flags);
; the first piece of a layer sets the layer's size (layerNWidth / Height and pixel sizes). With
; stamp flags, the stamp definitions (size byte, then tokens up to $F8-$FE, list ended by $FF) go
; into stampTable first. Then Map_DecodePieceTokens, then each stamp placed by tokens $F8-$FF
; (stampPlacements) is decoded at its position.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts once the placements end.
Map_DrawPiece:
    rep #$20
    .a16
    lda z:drawPieceId
    and #$03FF
    .i8
    ldx #$CD
    cmp f:MapPieces_TableAndData
    bcc @haveBank
    inx
    cmp f:MapPieces_TableAndData+2
    bcc @haveBank
    inx
    cmp f:MapPieces_TableAndData+4
    bcc @haveBank
    ldx #$CC
@haveBank:
    stx z:pieceDataPtr+2
    rep #$10
    .i16
    asl a
    tax
    lda f:MapPieces_TableAndData+4,x
    sta z:pieceDataPtr
    sep #$30
    .a8
    .i8
    ldy #$00
    lda [pieceDataPtr],y
    lsr a
    ror z:pieceStampFlags
    inc a
    sta z:pieceWidth
    iny
    lda [pieceDataPtr],y
    iny
    lsr a
    rol z:pieceStampFlags
    rol z:pieceStampFlags
    inc a
    sta z:pieceRowsLeft
    lda z:layer2Present
    bne @layer2Size
    lda z:layer1Width
    bne @sizeSet
    lda z:pieceWidth
    sta z:layer1Width
    lda z:pieceRowsLeft
    sta z:layer1Height
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:layer1PixelHeight
    lda z:layer1Width
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:layer1PixelWidth
    sep #$20
    .a8
    bra @sizeSet
@layer2Size:
    lda z:layer2Width
    bne @sizeSet
    lda z:pieceWidth
    sta z:layer2Width
    lda z:pieceRowsLeft
    sta z:layer2Height
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:layer2PixelHeight
    lda z:layer2Width
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:layer2PixelWidth
    sep #$20
    .a8
@sizeSet:
    rep #$10
    .i16
    lda z:pieceStampFlags
    and #$03
    beq @decodePiece
    ldx #$0000
@stampHeader:
    lda [pieceDataPtr],y
    sta a:.loword(stampTable),x
    iny
    inx
    tya
    clc
    adc z:pieceDataPtr
    sta a:.loword(stampTable),x
    inx
    lda z:pieceDataPtr+1
    adc #$00
    sta a:.loword(stampTable),x
    inx
    lda z:pieceDataPtr+2
    adc #$00
    sta a:.loword(stampTable),x
    inx
@skipStampTokens:
    lda [pieceDataPtr],y
    iny
    cmp #$F8
    bcc @skipStampTokens
    cmp #$FF
    bne @stampHeader
@decodePiece:
    rep #$20
    .a16
    tya
    clc
    adc z:pieceDataPtr
    sta z:pieceDataPtr
    sep #$30
    .a8
    .i8
    bcc @noBankCarry
    inc z:pieceDataPtr+2
@noBankCarry:
    jsr Map_DecodePieceTokens
    sep #$30
    stz z:stampIndex
@stampLoop:
    ldx z:stampIndex
    lda a:.loword(stampPlacements),x
    bne @drawStamp
    rts
@drawStamp:
    pha
    lda a:.loword(stampPlacements+2),x
    sta z:pieceRowAddr
    lda a:.loword(stampPlacements+3),x
    sta z:pieceRowAddr+1
    pla
    asl a
    asl a
    tax
    lda a:.loword(stampTable),x
    pha
    and #$0F
    inc a
    sta z:pieceWidth
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    inc a
    sta z:pieceRowsLeft
    lda a:.loword(stampTable+1),x
    sta z:pieceDataPtr
    lda a:.loword(stampTable+2),x
    sta z:pieceDataPtr+1
    lda a:.loword(stampTable+3),x
    sta z:pieceDataPtr+2
    jsr Map_DecodePieceTokens
    sep #$30
    lda z:stampIndex
    clc
    adc #$04
    sta z:stampIndex
    bra @stampLoop

Map_UnreachedRts:
    .byte $60

; Token decoder of the piece format (docs/formats/maps.md): writes cells of pieceWidth columns into
; rows of $80 bytes at pieceRowAddr for pieceRowsLeft rows. Tokens: below $C0 one cell; $C0-$DF
; repeat the cell 1-4 back ((t >> 3 & 3) + 1), (t & 7) + 1 times; $E0 n: copy (n & $7F) + 1 cells
; from the row above (two rows up with n bit 7); $E1-$E7: copy (t & 7) + 1 cells from the row above;
; $E8-$EF n: copy (n & $7F) + 1 cells from ((t & 7) * 2 + n bit 7) + 1 back; $F0 n: (n & $7F) + 1
; cells counting from the previous cell, down with n bit 7, else up; $F1-$F7: (t & 7) + 1 cells
; counting up; $F8-$FF: records stamp t & 7 at this cell in stampPlacements and skips the cell.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts after the last row.
Map_DecodePieceTokens:
    sep #$30
    .a8
    .i8
    lda #$00
    sta z:pieceColumn
@rowStart:
    ldy z:pieceColumn
@nextToken:
    lda [pieceDataPtr]
    inc z:pieceDataPtr
    bne @haveToken
    inc z:pieceDataPtr+1
    bne @haveToken
    inc z:pieceDataPtr+2
@haveToken:
    ldy z:pieceColumn
    cmp #$C0
    bcs @tokenRepeat
    sta (pieceRowAddr),y
@nextCell:
    iny
    sty z:pieceColumn
    cpy z:pieceWidth
    bcc @nextToken
    tya
    sbc z:pieceWidth
    sta z:pieceColumn
    rep #$20
    .a16
    lda z:pieceRowAddr
    clc
    adc #$0080
    sta z:pieceRowAddr
    sep #$20
    .a8
    dec z:pieceRowsLeft
    bne @rowStart
    rts
@tokenRepeat:
    cmp #$E0
    bcs @tokenE0
    pha
    and #$07
    tax
    pla
    lsr a
    lsr a
    lsr a
    and #$03
    inc a
    sta z:pieceCopyDistance
    jmp @repeatBack
@tokenE0:
    bne @tokenCopyAbove
    lda [pieceDataPtr]
    inc z:pieceDataPtr
    bne @haveCopyArg
    inc z:pieceDataPtr+1
    bne @haveCopyArg
    inc z:pieceDataPtr+2
@haveCopyArg:
    ldy z:pieceColumn
    pha
    and #$80
    sta z:copyRowBack
    stz z:copyRowBack+1
    pla
    and #$7F
    tax
    rep #$20
    .a16
    lda z:pieceRowAddr
    sec
    sbc z:copyRowBack
    sbc #$0080
    sta z:pieceSourceRow
    sep #$20
    .a8
    jmp @copyFromAbove
@tokenCopyAbove:
    cmp #$E8
    bcs @tokenCopyBack
    and #$07
    tax
    rep #$20
    .a16
    lda z:pieceRowAddr
    sec
    sbc #$0080
    sta z:pieceSourceRow
    sep #$20
    .a8
    jmp @copyFromAbove
@tokenCopyBack:
    cmp #$F0
    bcs @tokenF0
    and #$07
    sta z:pieceCopyDistance
    lda [pieceDataPtr]
    inc z:pieceDataPtr
    bne @haveBackArg
    inc z:pieceDataPtr+1
    bne @haveBackArg
    inc z:pieceDataPtr+2
@haveBackArg:
    ldy z:pieceColumn
    cmp #$80
    rol z:pieceCopyDistance
    inc z:pieceCopyDistance
    and #$7F
    tax
    lda z:pieceRowAddr
    sta z:pieceSourceRow
    lda z:pieceRowAddr+1
    sta z:pieceSourceRow+1
    jmp @copyBack
@tokenF0:
    bne @tokenCountUp
    lda [pieceDataPtr]
    inc z:pieceDataPtr
    bne @haveCountArg
    inc z:pieceDataPtr+1
    bne @haveCountArg
    inc z:pieceDataPtr+2
@haveCountArg:
    ldy z:pieceColumn
    cmp #$80
    php
    and #$7F
    bra @countingRun
@tokenCountUp:
    cmp #$F8
    bcs @tokenStamp
    and #$07
    clc
    php
    bra @countingRun
@tokenStamp:
    and #$07
    pha
    asl a
    asl a
    tax
    lda a:.loword(stampTable),x
    lda z:stampPlaceCount
    inc z:stampPlaceCount
    asl a
    asl a
    tax
    lda z:pieceRowAddr
    clc
    adc z:pieceColumn
    sta a:.loword(stampPlacements+2),x
    lda z:pieceRowAddr+1
    sta a:.loword(stampPlacements+3),x
    pla
    ora #$80
    sta a:.loword(stampPlacements),x
    jmp @nextCell
@countingRun:
    tax
    dey
    lda (pieceRowAddr),y
    cpy #$80
    bcc @haveRunStart
    tya
    clc
    adc z:pieceWidth
    tay
    rep #$20
    .a16
    lda z:pieceRowAddr
    sec
    sbc #$0080
    sta z:pieceSourceRow
    sep #$20
    .a8
    lda (pieceSourceRow),y
@haveRunStart:
    ldy z:pieceColumn
    plp
    bcs @countDownLoop
@countUpLoop:
    inc a
    sta (pieceRowAddr),y
    iny
    cpy z:pieceWidth
    bcc @nextCountUp
    pha
    tya
    sbc z:pieceWidth
    tay
    sta z:pieceColumn
    rep #$20
    .a16
    lda z:pieceRowAddr
    clc
    adc #$0080
    sta z:pieceRowAddr
    sep #$20
    .a8
    pla
    dec z:pieceRowsLeft
    bne @nextCountUp
    rts
@nextCountUp:
    dex
    bpl @countUpLoop
    sty z:pieceColumn
    jmp @nextToken
@countDownLoop:
    dec a
    sta (pieceRowAddr),y
    iny
    cpy z:pieceWidth
    bcc @nextCountDown
    pha
    tya
    sbc z:pieceWidth
    tay
    sta z:pieceColumn
    rep #$20
    .a16
    lda z:pieceRowAddr
    clc
    adc #$0080
    sta z:pieceRowAddr
    sep #$20
    .a8
    pla
    dec z:pieceRowsLeft
    bne @nextCountDown
    rts
@nextCountDown:
    dex
    bpl @countDownLoop
    sty z:pieceColumn
    jmp @nextToken
@copyFromAbove:
    txa
    stx z:pieceCopyCount
    sec
    adc z:pieceColumn
    cmp z:pieceWidth
    bcs @copyWraps
    sta z:pieceColumn
    rep #$30
    .a16
    .i16
    tya
    clc
    adc z:pieceSourceRow
    tax
    tya
    clc
    adc z:pieceRowAddr
    tay
    lda z:pieceCopyCount
    and #$007F
    mvn $7F0000,$7F0000
    sep #$30
    .a8
    .i8
    ldy z:pieceColumn
    jmp @nextToken
@copyWraps:
    sbc z:pieceWidth
    sta z:pieceColumn
    eor #$FF
    inc a
    clc
    adc z:pieceCopyCount
    sta z:pieceCopyCount
    rep #$30
    .a16
    .i16
    tya
    clc
    adc z:pieceSourceRow
    tax
    tya
    clc
    adc z:pieceRowAddr
    tay
    lda z:pieceCopyCount
    and #$007F
@copyRowLoop:
    mvn $7F0000,$7F0000
    lda z:pieceSourceRow
    clc
    adc #$0080
    sta z:pieceSourceRow
    lda z:pieceRowAddr
    clc
    adc #$0080
    sta z:pieceRowAddr
    sep #$30
    .a8
    .i8
    dec z:pieceRowsLeft
    bne @nextCopyRow
    rts
@nextCopyRow:
    ldy z:pieceColumn
    beq @copyDone
    tya
    cmp z:pieceWidth
    bcc @copyRowTail
    sbc z:pieceWidth
    sta z:pieceColumn
    rep #$30
    .a16
    .i16
    ldx z:pieceSourceRow
    ldy z:pieceRowAddr
    lda z:pieceWidth
    and #$007F
    dec a
    bra @copyRowLoop
@copyRowTail:
    rep #$30
    ldx z:pieceSourceRow
    ldy z:pieceRowAddr
    lda z:pieceColumn
    and #$007F
    dec a
    mvn $7F0000,$7F0000
    sep #$30
    .a8
    .i8
    ldy z:pieceColumn
@copyDone:
    jmp @nextToken
@copyBack:
    lda z:pieceColumn
    sec
    sbc z:pieceCopyDistance
    sta z:pieceSourceColumn
    bcs @copyBackLoop
    adc z:pieceWidth
    sta z:pieceSourceColumn
    rep #$20
    .a16
    lda z:pieceSourceRow
    sec
    sbc #$0080
    sta z:pieceSourceRow
    sep #$20
    .a8
@copyBackLoop:
    ldy z:pieceSourceColumn
    lda (pieceSourceRow),y
    ldy z:pieceColumn
    sta (pieceRowAddr),y
    inc z:pieceSourceColumn
    lda z:pieceSourceColumn
    cmp z:pieceWidth
    bcc @storeBackCell
    sbc z:pieceWidth
    sta z:pieceSourceColumn
    rep #$20
    .a16
    lda z:pieceSourceRow
    clc
    adc #$0080
    sta z:pieceSourceRow
    sep #$20
    .a8
@storeBackCell:
    iny
    sty z:pieceColumn
    cpy z:pieceWidth
    bcc @nextBackCell
    tya
    sbc z:pieceWidth
    tay
    sta z:pieceColumn
    rep #$20
    .a16
    lda z:pieceRowAddr
    clc
    adc #$0080
    sta z:pieceRowAddr
    sep #$20
    .a8
    dec z:pieceRowsLeft
    bne @nextBackCell
    rts
@nextBackCell:
    dex
    bpl @copyBackLoop
    jmp @nextToken
@repeatBack:
    lda z:pieceColumn
    sec
    sbc z:pieceCopyDistance
    tay
    lda (pieceRowAddr),y
    bcs @haveRepeatTile
    tya
    adc z:pieceWidth
    tay
    rep #$20
    .a16
    lda z:pieceRowAddr
    sec
    sbc #$0080
    sta z:pieceSourceRow
    sep #$20
    .a8
    lda (pieceSourceRow),y
@haveRepeatTile:
    sta z:pieceRepeatTile
    ldy z:pieceColumn
@repeatLoop:
    sta (pieceRowAddr),y
    iny
    cpy z:pieceWidth
    bcc @nextRepeat
    tya
    sbc z:pieceWidth
    tay
    rep #$20
    .a16
    lda z:pieceRowAddr
    clc
    adc #$0080
    sta z:pieceRowAddr
    sep #$20
    .a8
    dec z:pieceRowsLeft
    bne @reloadRepeatTile
    rts
@reloadRepeatTile:
    lda z:pieceRepeatTile
@nextRepeat:
    dex
    bpl @repeatLoop
    sty z:pieceColumn
    jmp @nextToken

; Gives every trigger metatile (properties word bit 15 in layer1TileProps / layer2TileProps) on
; layer 1, then layer 2 (when layer2Width is set), its own tile number from $C0 up, numbering again
; from $C0 on each layer: each such cell goes through Map_AddTriggerTileLayer1 / Layer2, which
; copies the metatile and rewrites the cell. DB = $7F inside, restored.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_NumberTriggerTiles:
    sep #$30
    .a8
    .i8
    phb
    lda #$7F
    pha
    plb
    lda z:layer1Width
    sta z:triggerRowWidth
    lda z:layer1Height
    sta z:triggerRowsLeft
    stz z:triggerRowWidth+1
    stz z:triggerRowsLeft+1
    rep #$30
    .a16
    .i16
    lda z:layer1Origin
    sta z:triggerRowPtr
    ldx #$0000
    stx z:triggerCopyOffset
    txy
@layer1Cell:
    lda (triggerRowPtr),y
    and #$00FF
    asl a
    asl a
    tax
    lda a:.loword(layer1TileProps),x
    bpl @nextLayer1Cell
    jsl Map_AddTriggerTileLayer1
@nextLayer1Cell:
    iny
    cpy z:triggerRowWidth
    bcc @layer1Cell
    lda z:triggerRowPtr
    clc
    adc #$0080
    sta z:triggerRowPtr
    ldy #$0000
    dec z:triggerRowsLeft
    bne @layer1Cell
    sep #$30
    .a8
    .i8
    lda z:layer2Width
    beq @done
    lda z:layer2Width
    sta z:triggerRowWidth
    lda z:layer2Height
    sta z:triggerRowsLeft
    stz z:triggerRowWidth+1
    stz z:triggerRowsLeft+1
    rep #$30
    .a16
    .i16
    lda z:layer2Origin
    sta z:triggerRowPtr
    ldx #$0000
    stx z:triggerCopyOffset
    txy
@layer2Cell:
    lda (triggerRowPtr),y
    and #$00FF
    asl a
    asl a
    tax
    lda a:.loword(layer2TileProps),x
    bpl @nextLayer2Cell
    jsl Map_AddTriggerTileLayer2
@nextLayer2Cell:
    iny
    cpy z:triggerRowWidth
    bcc @layer2Cell
    lda z:triggerRowPtr
    clc
    adc #$0080
    sta z:triggerRowPtr
    ldy #$0000
    dec z:triggerRowsLeft
    bne @layer2Cell
@done:
    sep #$30
    .a8
    .i8
    plb
    rts

; Builds one layer 2 row as Map_BuildRowLayer1 does for layer 1: cameraY2 / cameraX2, layer2Width,
; layer2Metatiles to layer2RowTiles (7F:D100, bottom line + $44), row2Vram from $3800 with
; bg2ScrollX/Y, row2LengthA / row2LengthB. DB = $7F.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts (16-bit A and index).
Map_BuildRowLayer2:
    sep #$10
    .i8
    rep #$20
    .a16
    lda z:cameraY2
    clc
    adc z:buildEdgeOffset
    cmp z:layer2PixelHeight
    bcc @rowAddress
    sbc z:layer2PixelHeight
@rowAddress:
    and #$07F0
    asl a
    asl a
    asl a
    adc z:layer2Origin
    sta z:buildCellPtr
    lda z:cameraX2
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:buildCellX
    rep #$20
    .a16
    lda z:buildEdgeOffset
    clc
    adc z:bg2ScrollY
    and #$00F0
    asl a
    asl a
    ora #$3800
    sta z:row2Vram
    lda z:bg2ScrollX
    sep #$30
    .a8
    lsr a
    lsr a
    lsr a
    and #$1E
    pha
    ora z:row2Vram
    sta z:row2Vram
    pla
    asl a
    adc #$04
    sta z:row2LengthB
    sec
    sbc #$04
    eor #$3F
    inc a
    sta z:row2LengthA
    xba
    beq @startRow
    lda #$04
    tsb z:row2Vram+1
@startRow:
    ldx #$00
@cellLoop:
    sep #$30
    ldy z:buildCellX
    tya
    inc a
    sta z:buildCellX
    cmp z:layer2Width
    bcc @copyMetatile
    sbc z:layer2Width
    sta z:buildCellX
@copyMetatile:
    lda (buildCellPtr),y
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    asl a
    asl a
    tay
    lda a:.loword(layer2Metatiles),y
    sta a:.loword(layer2RowTiles),x
    lda a:.loword(layer2Metatiles+4),y
    sta a:.loword(layer2RowTiles+68),x
    inx
    inx
    lda a:.loword(layer2Metatiles+2),y
    sta a:.loword(layer2RowTiles),x
    lda a:.loword(layer2Metatiles+6),y
    sta a:.loword(layer2RowTiles+68),x
    inx
    inx
    cpx #$0044
    bcc @cellLoop
    rts

; Builds one layer 2 column as Map_BuildColumnLayer1 does for layer 1: cameraX2 / cameraY2,
; layer2Metatiles to layer2ColumnTiles (7F:D280, right line + $40), column2Vram $3800 / $3C00 with
; bg2ScrollX/Y. DB = $7F.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts (16-bit A and index).
Map_BuildColumnLayer2:
    sep #$30
    .a8
    .i8
    rep #$20
    .a16
    lda z:cameraY2
    and #$07F0
    sta z:columnTopY
    asl a
    asl a
    asl a
    adc z:layer2Origin
    sta z:buildCellPtr
    lda z:layer2PixelHeight
    sec
    sbc z:columnTopY
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:columnRowsBeforeWrap
    lda z:cameraX2
    clc
    adc z:buildEdgeOffset
    cmp z:layer2PixelWidth
    bcc @columnIndex
    sbc z:layer2PixelWidth
@columnIndex:
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:buildColumn
    sep #$20
    .a8
    ora z:buildCellPtr
    sta z:buildCellPtr
    rep #$20
    .a16
    lda z:bg2ScrollX
    clc
    adc z:buildEdgeOffset
    sep #$20
    .a8
    lsr a
    lsr a
    lsr a
    and #$1E
    sta z:column2Vram
    xba
    lsr a
    lda #$38
    bcc @storeVramHigh
    lda #$3C
@storeVramHigh:
    sta z:column2Vram+1
    lda #$10
    sta z:columnCellsLeft
    stz z:columnCellsLeft+1
    lda z:bg2ScrollY
    lsr a
    lsr a
    and #$FC
    tax
    rep #$30
    .a16
    .i16
@cellLoop:
    lda (buildCellPtr)
    and #$00FF
    asl a
    asl a
    asl a
    tay
    lda z:buildCellPtr
    clc
    adc #$0080
    sta z:buildCellPtr
    dec z:columnRowsBeforeWrap
    bne @copyMetatile
    lda z:layer2Origin
    ora z:buildColumn
    sta z:buildCellPtr
@copyMetatile:
    lda a:.loword(layer2Metatiles),y
    sta a:.loword(layer2ColumnTiles),x
    lda a:.loword(layer2Metatiles+2),y
    sta a:.loword(layer2ColumnTiles+64),x
    inx
    inx
    lda a:.loword(layer2Metatiles+4),y
    sta a:.loword(layer2ColumnTiles),x
    lda a:.loword(layer2Metatiles+6),y
    sta a:.loword(layer2ColumnTiles+64),x
    inx
    inx
    cpx #$0040
    bcc @nextCell
    ldx #$0000
@nextCell:
    dec z:columnCellsLeft
    bne @cellLoop
    rts

; Moves the camera by cameraStepX / cameraStepY: 8-bit A and index, then jmp Camera_ApplyStep.
; Entered with A 8-bit, X/Y 16-bit (traced).
Camera_Move:
    sep #$30
    .a8
    .i8
    jmp Camera_ApplyStep
