; engine/engine_c0c524.s
; C0:C524-C0:D1FE  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Map_LoadNpcPalettes, Map_UpdateScrollRequests, Map_UploadTilemapStrips
.export Map_DrawFirstScreenFar, Map_BuildLayers, Map_RefreshLayersFar, Map_DrawScreenFar
.export Camera_Move

; Header byte 7: mapEntityMode, then four NPC palettes from Map_NpcPaletteSets.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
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

; Copies sprite palette A (30 bytes from C8:1000) to spritePaletteShadow and
; spritePaletteCopy at Y.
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

; Compares the cameras with drawn* in 16-pixel steps and sets rowDrawRequest /
; columnDrawRequest (bits 0-1 layer 1, 2-3 layer 2), then builds the strips.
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

; NMI: DMA of the built strips: columns (VMAIN $81) from 7F:D200/D280, rows
; (VMAIN $80, split at the 32-tile wrap) from 7F:D000/D100.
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

; Builds the requested rows, or a pending row when none is requested.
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

; Row requests: layer 1 row (Map_BuildRowLayer1), layer 2 row (Map_BuildRowLayer2).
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

; Builds the row queued in pendingRowFlags / pendingRowOffset.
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

; Builds one layer 1 row of tilemap words in 7F:D000 / D044 from the metatiles.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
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

; Builds the requested columns.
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

; Column requests: layer 1 and layer 2.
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

; Builds one layer 1 column of tilemap words in 7F:D200.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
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

; Assembles the layers (Map_LoadFrames, Map_NumberTriggerTiles) and centres the
; camera on the door target (or C1:CD17 when mapChangeFlags bit 7).
; Entered with A 16-bit, X/Y 16-bit (traced); falls through into the next routine.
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

; Draws the first 16 rows of both layers with the display off.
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

; Far (event ops $0A and $41): saves $20-$2F, Map_RefreshLayers, restores.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rtl.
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

; Redraws the screen with the display on, a row per NMI.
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

; Runs each 5-byte frame of map mapId from Map_FramePointers through Map_LoadFrame.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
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

; Zeroes the stamp table 7F:FF00-FFFF.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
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

; One frame: layer marker, event flag range test, destination, Map_DrawPiece.
; Entered with A 16-bit, X/Y 16-bit (traced); falls through into the next routine.
Map_LoadFrame:
    jsr Map_ClearStampTable
    sep #$30
    .a8
    .i8
    stz z:stampPlaceCount
    stz z:ram_7E0017                    ; 7E:0017: cleared here only; no reader found in any module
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

; Draws piece A (10 bits) into the current layer; the first piece sets the size.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra @stampLoop.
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

; Token decoder of the piece format (docs/formats/maps.md).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jmp @nextToken.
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

; Gives every trigger metatile on both layers its own tile number from $C0 up.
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

; Builds one layer 2 row in 7F:D100 / D144.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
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

; Builds one layer 2 column in 7F:D280.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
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

; Moves the camera by cameraStepX / cameraStepY (code at C0:DA81).
; Entered with A 8-bit, X/Y 16-bit (traced); ends with jmp Camera_ApplyStep.
Camera_Move:
    sep #$30
    .a8
    .i8
    jmp Camera_ApplyStep
