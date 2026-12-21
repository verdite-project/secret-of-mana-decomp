; field/map_scroll.s
; C0:C45D-C0:CB90  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Map_ReloadTileGraphics, Map_LoadHeader, Map_UpdateScrollRequests, Map_UploadTilemapStrips
.export Map_DrawFirstScreenFar, Map_BuildLayers, Map_RefreshLayersFar, Map_DrawScreenFar

; Handler of map header byte 3 (empty).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_HeaderByte3Stub:
    rts

; Far: reloads the tile graphics of map mapId (Screen_ReloadState).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rtl.
Map_ReloadTileGraphics:
    rep #$30
    .a16
    .i16
    lda z:mapId
    asl a
    tax
    lda f:Map_ObjectPointers,x
    sta z:mapHeaderPtr
    sep #$30
    .a8
    .i8
    lda #$C8
    sta z:mapHeaderPtr+2
    ldy #$01
    lda [mapHeaderPtr],y
    sta z:mapHeaderByte1
    ldy #$00
    lda [mapHeaderPtr],y
    sta z:mapHeaderArg
    jsl Map_LoadTileGraphics
    rtl

; Reads the 8-byte header of map mapId (bank $C8 at Map_ObjectPointers[mapId]): byte 3 ->
; mapHeaderFlags; bytes 0-1 -> Map_LoadTileGraphics, TileAnim_Setup, TileAnim2_Setup; byte 1 ->
; PaletteAnim_Setup; byte 2 -> Tileset_Load; byte 3 -> Map_HeaderByte3Stub; byte 4 ->
; Map_SetHeaderByte4; byte 5 -> displaySettingByte, and mapHeaderBit8 = 8 when its bits 6-7 are %01;
; byte 6 -> mapHeaderByte6; byte 7 -> Map_LoadNpcPalettes. The entity records follow the header:
; entityListPointer = header + 8, entityListCount = (next map's pointer - that) / 8.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts (16-bit A and index).
Map_LoadHeader:
    rep #$30
    .a16
    .i16
    lda z:mapId
    asl a
    tax
    lda f:Map_ObjectPointers,x
    sta z:mapHeaderPtr
    lda f:Map_ObjectPointers+2,x
    pha
    sep #$30
    .a8
    .i8
    lda #$C8
    sta z:mapHeaderPtr+2
    ldy #$03
    lda [mapHeaderPtr],y
    sta z:mapHeaderFlags
    ldy #$01
    lda [mapHeaderPtr],y
    sta z:mapHeaderByte1
    ldy #$00
    lda [mapHeaderPtr],y
    sta z:mapHeaderArg
    jsl Map_LoadTileGraphics
    jsl TileAnim_Setup
    jsl TileAnim2_Setup
    sep #$30
    ldy #$01
    lda [mapHeaderPtr],y
    sta z:mapHeaderArg
    jsl PaletteAnim_Setup
    sep #$30
    ldy #$02
    lda [mapHeaderPtr],y
    sta z:mapHeaderArg
    jsl Tileset_Load
    sep #$30
    ldy #$03
    lda [mapHeaderPtr],y
    jsr Map_HeaderByte3Stub
    sep #$30
    ldy #$04
    lda [mapHeaderPtr],y
    jsl Map_SetHeaderByte4
    sep #$30
    ldy #$05
    lda [mapHeaderPtr],y
    sta z:displaySettingByte
    and #$C0
    cmp #$40
    bne @readByte6
    lda #$08
    sta z:mapHeaderBit8
@readByte6:
    sep #$30
    ldy #$06
    lda [mapHeaderPtr],y
    sta z:mapHeaderByte6
    sep #$30
    ldy #$07
    lda [mapHeaderPtr],y
    jsr Map_LoadNpcPalettes
    rep #$20
    .a16
    lda z:mapHeaderPtr
    clc
    adc #$0008
    sta f:entityListPointer
    lda z:mapHeaderPtr+2
    sta f:entityListPointer+2
    pla
    sec
    sbc f:entityListPointer
    lsr a
    lsr a
    lsr a
    sta f:entityListCount
    rts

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
; +1) from layer1ColumnTiles (columnDrawRequest bit 7, column1Vram) / layer2ColumnTiles (bit 6,
; column2Vram); rows (VMAIN $80, split at the 32-tile wrap into row lengths A / B) from layer1RowTiles
; (rowDrawRequest bit 7, row1Vram) / layer2RowTiles (bit 6, row2Vram; the row VRAM address is moved to
; the second line). Clears both requests. Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_UploadTilemapStrips:
    sep #$20
    .a8
    rep #$10
    .i16
    stz a:DASH7
    lda #$7F
    sta a:A1B7
    ldx #DMAP_2REGS | (<VMDATAL << 8)
    stx a:DMAP7
    lda #VMAIN_STEP_32|VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    lda z:columnDrawRequest
    bpl @column2
    ldx #$D200
    stx a:A1TL7
    ldx z:column1Vram
    stx a:VMADDL
    lda #$40
    sta a:DASL7
    lda #DMA_CH7
    sta a:MDMAEN
    ldx z:column1Vram
    inx
    stx a:VMADDL
    lda #$40
    sta a:DASL7
    lda #DMA_CH7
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
    lda #DMA_CH7
    sta a:MDMAEN
    ldx z:column2Vram
    inx
    stx a:VMADDL
    lda #$40
    sta a:DASL7
    lda #DMA_CH7
    sta a:MDMAEN
@rows:
    stz z:columnDrawRequest
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    lda z:rowDrawRequest
    bpl @row2
    ldx #$D000
    stx a:A1TL7
    ldx z:row1Vram
    stx a:VMADDL
    lda z:row1LengthA
    sta a:DASL7
    lda #DMA_CH7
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
    lda #DMA_CH7
    sta a:MDMAEN
    ldx z:row1Vram
    stx a:VMADDL
    lda z:row1LengthA
    sta a:DASL7
    lda #DMA_CH7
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
    lda #DMA_CH7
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
    lda #DMA_CH7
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
    lda #DMA_CH7
    sta a:MDMAEN
    ldx z:row2Vram
    stx a:VMADDL
    lda z:row2LengthA
    sta a:DASL7
    lda #DMA_CH7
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
    lda #DMA_CH7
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
; Never runs: its only caller is Map_DrawScreenFarResetDP, which is never reached.
Map_DrawScreenFar:
    jsr Map_DrawScreen
    rtl
