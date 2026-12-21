; field/map_pieces.s
; C0:CB90-C0:D1FE  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Map_LoadFrames, Map_ClearStampTable, Map_DrawPiece, Map_NumberTriggerTiles
.export Map_BuildRowLayer2, Map_BuildColumnLayer2, Camera_Move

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

; Zeroes stampTable (256 bytes; needs DB = $7F).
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
    stz z:stampPlacementOffset
@stampLoop:
    ldx z:stampPlacementOffset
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
    lda z:stampPlacementOffset
    clc
    adc #$04
    sta z:stampPlacementOffset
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
