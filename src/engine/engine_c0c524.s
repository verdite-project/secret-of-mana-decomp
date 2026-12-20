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
    sta z:ram_7E0000
    stz z:ram_7E0001
    rep #$20
    .a16
    lda z:spritePaletteShift
    beq @loc_C0C586
    tya
    eor #$0080
    tay
@loc_C0C586:
    lda f:RDMPYL
    tax
@loc_C0C58B:
    lda f:Pal_Sprites,x
    sta a:spritePaletteShadow,y
    sta a:.loword(spritePaletteCopy),y
    iny
    iny
    inx
    inx
    dec z:ram_7E0000
    bne @loc_C0C58B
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
    bne @loc_C0C5BA
    lda z:cameraX1
    and #$FFF0
    beq @loc_C0C5D6
    sta z:drawnX1
    cmp #$0010
    beq @loc_C0C5D5
    bne @loc_C0C5D4
@loc_C0C5BA:
    lda z:cameraX1
    and #$FFF0
    bne @loc_C0C5CC
    lda z:drawnX1
    stz z:drawnX1
    cmp #$0010
    beq @loc_C0C5D4
    bne @loc_C0C5D5
@loc_C0C5CC:
    cmp z:drawnX1
    beq @loc_C0C5D6
    sta z:drawnX1
    bpl @loc_C0C5D5
@loc_C0C5D4:
    inx
@loc_C0C5D5:
    inx
@loc_C0C5D6:
    lda z:drawnY1
    bne @loc_C0C5EA
    lda z:cameraY1
    and #$FFF0
    beq @loc_C0C606
    sta z:drawnY1
    cmp #$0010
    beq @loc_C0C605
    bne @loc_C0C604
@loc_C0C5EA:
    lda z:cameraY1
    and #$FFF0
    bne @loc_C0C5FC
    lda z:drawnY1
    stz z:drawnY1
    cmp #$0010
    beq @loc_C0C604
    bne @loc_C0C605
@loc_C0C5FC:
    cmp z:drawnY1
    beq @loc_C0C606
    sta z:drawnY1
    bpl @loc_C0C605
@loc_C0C604:
    iny
@loc_C0C605:
    iny
@loc_C0C606:
    stx z:columnDrawRequest
    sty z:rowDrawRequest
    ldx z:layer2Present
    beq @loc_C0C68C
    ldx #$00
    txy
    lda z:drawnX2
    bne @loc_C0C625
    lda z:cameraX2
    and #$FFF0
    beq @loc_C0C641
    sta z:drawnX2
    cmp #$0010
    beq @loc_C0C640
    bne @loc_C0C63F
@loc_C0C625:
    lda z:cameraX2
    and #$FFF0
    bne @loc_C0C637
    lda z:drawnX2
    stz z:drawnX2
    cmp #$0010
    beq @loc_C0C63F
    bne @loc_C0C640
@loc_C0C637:
    cmp z:drawnX2
    beq @loc_C0C641
    sta z:drawnX2
    bpl @loc_C0C640
@loc_C0C63F:
    inx
@loc_C0C640:
    inx
@loc_C0C641:
    lda z:drawnY2
    bne @loc_C0C655
    lda z:cameraY2
    and #$FFF0
    beq @loc_C0C671
    sta z:drawnY2
    cmp #$0010
    beq @loc_C0C670
    bne @loc_C0C66F
@loc_C0C655:
    lda z:cameraY2
    and #$FFF0
    bne @loc_C0C667
    lda z:drawnY2
    stz z:drawnY2
    cmp #$0010
    beq @loc_C0C66F
    bne @loc_C0C670
@loc_C0C667:
    cmp z:drawnY2
    beq @loc_C0C671
    sta z:drawnY2
    bpl @loc_C0C670
@loc_C0C66F:
    iny
@loc_C0C670:
    iny
@loc_C0C671:
    sep #$20
    .a8
    lda z:bgModeShadow
    bit #$04
    beq @loc_C0C67E
    stz z:columnDrawRequest
    stz z:rowDrawRequest
    rts
@loc_C0C67E:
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
@loc_C0C68C:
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
    bpl @loc_C0C6D2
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
@loc_C0C6D2:
    bit z:columnDrawRequest
    bvc @loc_C0C6FB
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
@loc_C0C6FB:
    stz z:columnDrawRequest
    lda #$80
    sta a:VMAIN
    lda z:rowDrawRequest
    bpl @loc_C0C761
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
@loc_C0C761:
    bit z:rowDrawRequest
    bvc @loc_C0C7C0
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
@loc_C0C7C0:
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
    beq @loc_C0C7FE
    cmp #$02
    rep #$20
    .a16
    lda #$0000
    bcs @loc_C0C7F3
    lda #$00F0
@loc_C0C7F3:
    sta z:ram_7E0000
    jsr Map_BuildRowLayer1
    sep #$20
    .a8
    lda #$80
    tsb z:rowDrawRequest
@loc_C0C7FE:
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
    bcs @loc_C0C814
    lda #$00F0
@loc_C0C814:
    sta z:ram_7E0000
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
    sta z:ram_7E0000
    sep #$20
    .a8
    sec
    sbc #$10
    sta z:pendingRowOffset
    bit z:pendingRowFlags
    lda z:pendingRowFlags
    bvc @loc_C0C841
    eor #$40
    sta z:pendingRowFlags
    bra @loc_C0C843
@loc_C0C841:
    stz z:pendingRowFlags
@loc_C0C843:
    bmi @loc_C0C84E
    lda #$80
    sta z:rowDrawRequest
    jsr Map_BuildRowLayer1
    bra @loc_C0C855
@loc_C0C84E:
    lda #$40
    sta z:rowDrawRequest
    jsr Map_BuildRowLayer2
@loc_C0C855:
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
    adc z:ram_7E0000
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
    sta z:ram_7E0004
    rep #$20
    .a16
    lda z:ram_7E0000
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
    ldy z:ram_7E0004
    tya
    inc a
    sta z:ram_7E0004
    cmp z:layer1Width
    bcc @columnWrapped
    sbc z:layer1Width
    sta z:ram_7E0004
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
    beq @loc_C0C923
    cmp #$02
    rep #$20
    .a16
    lda #$0000
    bcs @loc_C0C918
    lda #$0100
@loc_C0C918:
    sta z:ram_7E0000
    jsr Map_BuildColumnLayer1
    sep #$20
    .a8
    lda #$80
    tsb z:columnDrawRequest
@loc_C0C923:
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
    bcs @loc_C0C939
    lda #$0100
@loc_C0C939:
    sta z:ram_7E0000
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
    sta z:ram_7E0004
    asl a
    asl a
    asl a
    adc z:layer1Origin
    sta z:buildCellPtr
    lda z:layer1PixelHeight
    sec
    sbc z:ram_7E0004
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:ram_7E0004
    lda z:cameraX1
    clc
    adc z:ram_7E0000
    cmp z:layer1PixelWidth
    bcc @loc_C0C96D
    sbc z:layer1PixelWidth
@loc_C0C96D:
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
    adc z:ram_7E0000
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
    bcc @loc_C0C991
    lda #$54
@loc_C0C991:
    sta z:column1Vram+1
    lda #$10
    sta z:ram_7E0000
    stz z:ram_7E0001
    lda z:bg1ScrollY
    lsr a
    lsr a
    and #$FC
    tax
    rep #$30
    .a16
    .i16
@loc_C0C9A2:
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
    dec z:ram_7E0004
    bne @loc_C0C9BD
    lda z:layer1Origin
    ora z:buildColumn
    sta z:buildCellPtr
@loc_C0C9BD:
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
    bcc @loc_C0C9E1
    ldx #$0000
@loc_C0C9E1:
    dec z:ram_7E0000
    bne @loc_C0C9A2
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
    bpl @loc_C0CA10
    jsl Camera_RestoreSaved
    bra Map_DrawFirstScreen
@loc_C0CA10:
    lda z:doorTargetX
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sec
    sbc #$0078
    bpl @loc_C0CA21
    adc z:layer1PixelWidth
@loc_C0CA21:
    sta z:cameraX1
    pha
    and #$FFF0
    sta z:drawnX1
    pla
    ldx z:layer2Present
    beq @loc_C0CA3D
@loc_C0CA2E:
    cmp z:layer2PixelWidth
    bcc @loc_C0CA36
    sbc z:layer2PixelWidth
    bra @loc_C0CA2E
@loc_C0CA36:
    sta z:cameraX2
    and #$FFF0
    sta z:drawnX2
@loc_C0CA3D:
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
    bpl @loc_C0CA55
    adc z:layer1PixelHeight
@loc_C0CA55:
    sta z:cameraY1
    pha
    and #$FFF0
    sta z:drawnY1
    pla
    ldx z:layer2Present
    beq Map_DrawFirstScreen
@loc_C0CA62:
    cmp z:layer2PixelHeight
    bcc @loc_C0CA6A
    sbc z:layer2PixelHeight
    bra @loc_C0CA62
@loc_C0CA6A:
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
@loc_C0CA97:
    phx
    ldx #$02
    ldy z:layer2Present
    beq @loc_C0CAA0
    ldx #$0A
@loc_C0CAA0:
    stx z:rowDrawRequest
    ldx #$00
    stx z:columnDrawRequest
    jsr Map_BuildRequestedRows
    jsr Map_UploadTilemapStrips
    jsr Map_AdvanceDrawRow
    sep #$10
    plx
    dex
    bne @loc_C0CA97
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
    bcc @loc_C0CAD6
    sbc z:layer1PixelHeight
@loc_C0CAD6:
    sta z:cameraY1
    lda z:bg1ScrollY
    clc
    adc #$0010
    sta z:bg1ScrollY
    sep #$20
    .a8
    lda z:layer2Present
    beq @loc_C0CAFE
    rep #$20
    .a16
    lda z:cameraY2
    clc
    adc #$0010
    cmp z:layer2PixelHeight
    bcc @loc_C0CAF4
    sbc z:layer2PixelHeight
@loc_C0CAF4:
    sta z:cameraY2
    lda z:bg2ScrollY
    clc
    adc #$0010
    sta z:bg2ScrollY
@loc_C0CAFE:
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
@loc_C0CB0B:
    lda z:ram_7E0020,x
    sta a:ram_7E05F0,x
    dex
    dex
    bpl @loc_C0CB0B
    plp
    jsr Map_RefreshLayers
    rep #$30
    ldx #$000E
@loc_C0CB1D:
    lda a:ram_7E05F0,x
    sta z:ram_7E0020,x
    dex
    dex
    bpl @loc_C0CB1D
    rtl

; Carry set: rebuilds the layers of the map; carry clear: draws one piece. Then
; Map_DrawScreen.
; Entered with A 16-bit, X/Y 16-bit (traced); falls through into the next routine.
Map_RefreshLayers:
    sep #$20
    .a8
    bcc @loc_C0CB33
    jsr Map_LoadFrames
    jsr Map_NumberTriggerTiles
    bra Map_DrawScreen
@loc_C0CB33:
    phb
    lda #$7F
    pha
    plb
    jsr Map_ClearStampTable
    rep #$20
    .a16
    stz z:ram_7E0016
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
@loc_C0CB55:
    phx
    ldx #$02
    ldy z:layer2Present
    beq @loc_C0CB5E
    ldx #$0A
@loc_C0CB5E:
    stx z:rowDrawRequest
    ldx #$00
    stx z:columnDrawRequest
    jsr Map_BuildRequestedRows
    sep #$20
    .a8
    lda #NMI_REQUEST_WAIT
    tsb z:nmiRequest
@loc_C0CB6D:
    bit z:nmiRequest
    bne @loc_C0CB6D
    jsr Map_UploadTilemapStrips
    jsr Map_AdvanceDrawRow
    sep #$10
    plx
    dex
    bne @loc_C0CB55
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
@loc_C0CBAD:
    jsr Map_LoadFrame
    rep #$30
    .a16
    .i16
    lda z:frameListPtr
    clc
    adc #$0005
    sta z:frameListPtr
    cmp z:frameListEnd
    bcc @loc_C0CBAD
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
@loc_C0CBC9:
    sta a:.loword(stampTable),x
    inx
    inx
    bne @loc_C0CBC9
    rts

; One frame: layer marker, event flag range test, destination, Map_DrawPiece.
; Entered with A 16-bit, X/Y 16-bit (traced); falls through into the next routine.
Map_LoadFrame:
    jsr Map_ClearStampTable
    sep #$30
    .a8
    .i8
    stz z:stampPlaceCount
    stz z:ram_7E0017
    ldy #$00
    lda [frameListPtr],y
    cmp #$FE
    bcc @loc_C0CC2C
    inc z:frameListPtr
    bne @loc_C0CBE8
    inc z:frameListPtr+1
@loc_C0CBE8:
    cmp #$FF
    beq @loc_C0CC08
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
    bra @loc_C0CC28
@loc_C0CC08:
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
@loc_C0CC28:
    ldy #$00
    lda [frameListPtr],y
@loc_C0CC2C:
    tax
    lda f:eventFlags,x
    sta z:ram_7E0000
    iny
    lda [frameListPtr],y
    pha
    and #$0F
    sta z:ram_7E0001
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:ram_7E0002
    lda z:ram_7E0000
    cmp z:ram_7E0002
    bcs @loc_C0CC49
@loc_C0CC48:
    rts
@loc_C0CC49:
    cmp z:ram_7E0001
    beq @loc_C0CC4F
    bcs @loc_C0CC48
@loc_C0CC4F:
    iny
    lda z:pieceRowAddr+1
    and #$40
    sta z:pieceRowAddr+1
    lda [frameListPtr],y
    sta z:ram_7E0000
    iny
    lda [frameListPtr],y
    lsr a
    ror z:ram_7E0001
    asl a
    sta z:pieceRowAddr
    iny
    lda [frameListPtr],y
    lsr a
    rol z:ram_7E0001
    rol z:ram_7E0001
    lsr a
    ora z:pieceRowAddr+1
    sta z:pieceRowAddr+1
    ror z:pieceRowAddr

; Draws piece A (10 bits) into the current layer; the first piece sets the size.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra @loc_C0CD4D.
Map_DrawPiece:
    rep #$20
    .a16
    lda z:ram_7E0000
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
    ror z:ram_7E0000
    inc a
    sta z:pieceWidth
    iny
    lda [pieceDataPtr],y
    iny
    lsr a
    rol z:ram_7E0000
    rol z:ram_7E0000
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
    lda z:ram_7E0000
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
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jmp @loc_C0CD9B.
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
    bne @loc_C0CDEE
    inc z:pieceDataPtr+1
    bne @loc_C0CDEE
    inc z:pieceDataPtr+2
@loc_C0CDEE:
    ldy z:pieceColumn
    pha
    and #$80
    sta z:ram_7E0000
    stz z:ram_7E0001
    pla
    and #$7F
    tax
    rep #$20
    .a16
    lda z:pieceRowAddr
    sec
    sbc z:ram_7E0000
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
    bne @loc_C0CE36
    inc z:pieceDataPtr+1
    bne @loc_C0CE36
    inc z:pieceDataPtr+2
@loc_C0CE36:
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
    bne @loc_C0CE5A
    inc z:pieceDataPtr+1
    bne @loc_C0CE5A
    inc z:pieceDataPtr+2
@loc_C0CE5A:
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
    bcc @loc_C0CEAE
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
@loc_C0CEAE:
    ldy z:pieceColumn
    plp
    bcs @loc_C0CEDC
@loc_C0CEB3:
    inc a
    sta (pieceRowAddr),y
    iny
    cpy z:pieceWidth
    bcc @loc_C0CED4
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
    bne @loc_C0CED4
    rts
@loc_C0CED4:
    dex
    bpl @loc_C0CEB3
    sty z:pieceColumn
    jmp @nextToken
@loc_C0CEDC:
    dec a
    sta (pieceRowAddr),y
    iny
    cpy z:pieceWidth
    bcc @loc_C0CEFD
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
    bne @loc_C0CEFD
    rts
@loc_C0CEFD:
    dex
    bpl @loc_C0CEDC
    sty z:pieceColumn
    jmp @nextToken
@copyFromAbove:
    txa
    stx z:pieceCopyCount
    sec
    adc z:pieceColumn
    cmp z:pieceWidth
    bcs @loc_C0CF2C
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
@loc_C0CF2C:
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
@loc_C0CF49:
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
    bne @loc_C0CF63
    rts
@loc_C0CF63:
    ldy z:pieceColumn
    beq @loc_C0CF91
    tya
    cmp z:pieceWidth
    bcc @loc_C0CF7E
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
    bra @loc_C0CF49
@loc_C0CF7E:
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
@loc_C0CF91:
    jmp @nextToken
@copyBack:
    lda z:pieceColumn
    sec
    sbc z:pieceCopyDistance
    sta z:pieceSourceColumn
    bcs @loc_C0CFAD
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
@loc_C0CFAD:
    ldy z:pieceSourceColumn
    lda (pieceSourceRow),y
    ldy z:pieceColumn
    sta (pieceRowAddr),y
    inc z:pieceSourceColumn
    lda z:pieceSourceColumn
    cmp z:pieceWidth
    bcc @loc_C0CFCD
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
@loc_C0CFCD:
    iny
    sty z:pieceColumn
    cpy z:pieceWidth
    bcc @loc_C0CFEB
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
    bne @loc_C0CFEB
    rts
@loc_C0CFEB:
    dex
    bpl @loc_C0CFAD
    jmp @nextToken
@repeatBack:
    lda z:pieceColumn
    sec
    sbc z:pieceCopyDistance
    tay
    lda (pieceRowAddr),y
    bcs @loc_C0D00D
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
@loc_C0D00D:
    sta z:pieceRepeatTile
    ldy z:pieceColumn
@loc_C0D011:
    sta (pieceRowAddr),y
    iny
    cpy z:pieceWidth
    bcc @loc_C0D02F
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
    bne @loc_C0D02D
    rts
@loc_C0D02D:
    lda z:pieceRepeatTile
@loc_C0D02F:
    dex
    bpl @loc_C0D011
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
@loc_C0D056:
    lda (triggerRowPtr),y
    and #$00FF
    asl a
    asl a
    tax
    lda a:.loword(layer1TileProps),x
    bpl @loc_C0D067
    jsl Map_AddTriggerTileLayer1
@loc_C0D067:
    iny
    cpy z:triggerRowWidth
    bcc @loc_C0D056
    lda z:triggerRowPtr
    clc
    adc #$0080
    sta z:triggerRowPtr
    ldy #$0000
    dec z:triggerRowsLeft
    bne @loc_C0D056
    sep #$30
    .a8
    .i8
    lda z:layer2Width
    beq @loc_C0D0BE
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
@loc_C0D099:
    lda (triggerRowPtr),y
    and #$00FF
    asl a
    asl a
    tax
    lda a:.loword(layer2TileProps),x
    bpl @loc_C0D0AA
    jsl Map_AddTriggerTileLayer2
@loc_C0D0AA:
    iny
    cpy z:triggerRowWidth
    bcc @loc_C0D099
    lda z:triggerRowPtr
    clc
    adc #$0080
    sta z:triggerRowPtr
    ldy #$0000
    dec z:triggerRowsLeft
    bne @loc_C0D099
@loc_C0D0BE:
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
    adc z:ram_7E0000
    cmp z:layer2PixelHeight
    bcc @loc_C0D0D1
    sbc z:layer2PixelHeight
@loc_C0D0D1:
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
    sta z:ram_7E0004
    rep #$20
    .a16
    lda z:ram_7E0000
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
    beq @loc_C0D119
    lda #$04
    tsb z:row2Vram+1
@loc_C0D119:
    ldx #$00
@loc_C0D11B:
    sep #$30
    ldy z:ram_7E0004
    tya
    inc a
    sta z:ram_7E0004
    cmp z:layer2Width
    bcc @loc_C0D12B
    sbc z:layer2Width
    sta z:ram_7E0004
@loc_C0D12B:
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
    bcc @loc_C0D11B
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
    sta z:ram_7E0004
    asl a
    asl a
    asl a
    adc z:layer2Origin
    sta z:buildCellPtr
    lda z:layer2PixelHeight
    sec
    sbc z:ram_7E0004
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:ram_7E0004
    lda z:cameraX2
    clc
    adc z:ram_7E0000
    cmp z:layer2PixelWidth
    bcc @loc_C0D180
    sbc z:layer2PixelWidth
@loc_C0D180:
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
    adc z:ram_7E0000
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
    bcc @loc_C0D1A4
    lda #$3C
@loc_C0D1A4:
    sta z:column2Vram+1
    lda #$10
    sta z:ram_7E0000
    stz z:ram_7E0001
    lda z:bg2ScrollY
    lsr a
    lsr a
    and #$FC
    tax
    rep #$30
    .a16
    .i16
@loc_C0D1B5:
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
    dec z:ram_7E0004
    bne @loc_C0D1D0
    lda z:layer2Origin
    ora z:buildColumn
    sta z:buildCellPtr
@loc_C0D1D0:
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
    bcc @loc_C0D1F4
    ldx #$0000
@loc_C0D1F4:
    dec z:ram_7E0000
    bne @loc_C0D1B5
    rts

; Moves the camera by cameraStepX / cameraStepY (code at C0:DA81).
; Entered with A 8-bit, X/Y 16-bit (traced); ends with jmp Camera_ApplyStep.
Camera_Move:
    sep #$30
    .a8
    .i8
    jmp Camera_ApplyStep
