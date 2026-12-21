; object/sprites.s
; C2:1A81-C2:21B7
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export SetupObj_AllocateFrameCells, SetupObj_AllocateCellLow, SetupObj_BuildFrame
.export SetupObj_DrawPieces, SetupObj_UpdateScreenPos

; Makes sure every 16x16 cell of the current frame is in VRAM: low slots for SETUPOBJ_LOW_CELLS
; objects, high slots otherwise.
SetupObj_AllocateFrameCells:
    lda a:SetupObject::flags,x
    .a16
    bit #SETUPOBJ_LOW_CELLS
    beq @highCells
    jsr SetupObj_AllocateCellsLow
    rts
@highCells:
    jsr SetupObj_AllocateCellsHigh
    rts

; For each piece of the frame at framePtr (count byte, 4-byte pieces, tile = 9 bits), allocates the cell in
; the low slots. Out: carry set (and the rest skipped) if a cell found no free slot or the upload queue is
; full; X = setupCurObject, 16-bit A and index.
SetupObj_AllocateCellsLow:
    lda a:SetupObject::framePtr,x
    sta z:<frameDataPtr
    sep #$20
    .a8
    lda a:SetupObject::framePtr+2,x
    sta z:<(frameDataPtr+2)
    lda [<frameDataPtr]
    beq @noPieces
    sta z:<framePieceCount
    rep #$20
    .a16
    sep #$10
    .i8
    inc z:<frameDataPtr
    ldy #$03
    ldx #$00
@nextPiece:
    lda [<frameDataPtr],y
    and #$01FF
    phx
    jsr SetupObj_AllocateCellLow
    plx
    bcs @done
    tya
    clc
    adc #$0004
    tay
    inx
    cpx z:<framePieceCount
    bne @nextPiece
@noPieces:
    clc
@done:
    rep #$30
    .i16
    ldx z:<setupCurObject
    rts

; As SetupObj_AllocateCellsLow for the high slots ($30-$4C).
SetupObj_AllocateCellsHigh:
    lda a:SetupObject::framePtr,x
    sta z:<frameDataPtr
    sep #$20
    .a8
    lda a:SetupObject::framePtr+2,x
    sta z:<(frameDataPtr+2)
    lda [<frameDataPtr]
    beq @noPieces
    sta z:<framePieceCount
    rep #$20
    .a16
    sep #$10
    .i8
    inc z:<frameDataPtr
    ldy #$03
    ldx #$00
@nextPiece:
    lda [<frameDataPtr],y
    and #$01FF
    phx
    jsr SetupObj_AllocateCellHigh
    plx
    bcs @done
    tya
    clc
    adc #$0004
    tay
    inx
    cpx z:<framePieceCount
    bne @nextPiece
@noPieces:
    clc
@done:
    rep #$30
    .i16
    ldx z:<setupCurObject
    rts

; Finds the cell's slot or registers it in a free low slot. In: A = tile number (16-bit A, 8-bit X/Y).
; Out: carry set if no slot is free or the upload queue is full; X is not kept, Y is.
SetupObj_AllocateCellLow:
    jsr SetupObj_GetCellKey
    sep #$20
    .a8
    jsr SetupObj_FindCellLow
    bcc @done
    jsr SetupObj_FindFreeSlotLow
    bcs @done
    jsr SetupObj_RegisterCellLow
@done:
    rep #$20
    .a16
    rts

; Finds the cell's slot or registers it in a free high slot. In: A = tile number.
SetupObj_AllocateCellHigh:
    jsr SetupObj_GetCellKey
    sep #$20
    .a8
    jsr SetupObj_FindCellHigh
    bcc @done
    jsr SetupObj_FindFreeSlotHigh
    bcs @done
    jsr SetupObj_RegisterCellHigh
@done:
    rep #$20
    .a16
    rts

; cellKey = the 16x16 cell key of tile A ((A & $1E0) / 4 | (A & $0F) / 2); cellTile = A.
SetupObj_GetCellKey:
    sta z:<cellTile
    .a16
    and #$000F
    lsr a
    sta z:<cellKeyColumn
    lda z:<cellTile
    and #$01E0
    lsr a
    lsr a
    ora z:<cellKeyColumn
    sta z:<cellKey
    rts

; Out: carry clear if cell cellKey is in a low slot (0 to cellLowNext - 1). 8-bit A.
SetupObj_FindCellLow:
    .i8
    ldx #$00
    lda z:<cellKey
@nextSlot:
    cmp a:cellSlotTiles,x
    beq @found
    inx
    cpx a:cellLowNext
    bcc @nextSlot
    rts
@found:
    clc
    rts

; Out: carry clear if cell cellKey is in a high slot ($30 to cellHighNext - 1). 8-bit A.
SetupObj_FindCellHigh:
    .i8
    ldx #$30
    lda z:<cellKey
@nextSlot:
    cmp a:cellSlotTiles,x
    beq @found
    inx
    cpx a:cellHighNext
    bcc @nextSlot
    rts
@found:
    clc
    rts

; Out: A = the first low slot from cellLowNext that is free (bit 7 set, not $80/$FE), carry
; clear; carry set if none. The scan runs on to slot $4C, through the high slots.
SetupObj_FindFreeSlotLow:
    ldx a:cellLowNext
@nextSlot:
    lda a:cellSlotTiles,x
    bpl @notFree
    .a8
    cmp #$FE
    beq @notFree
    cmp #$80
    beq @notFree
    txa
    clc
    rts
@notFree:
    inx
    .i8
    cpx #$4D
    bne @nextSlot
    sec
    rts

; Out: A = the first high slot from cellHighNext holding $80 (free), carry clear; else carry set.
SetupObj_FindFreeSlotHigh:
    ldx a:cellHighNext
@nextSlot:
    lda a:cellSlotTiles,x
    .a8
    cmp #$80
    bne @notFree
    txa
    clc
    rts
@notFree:
    inx
    .i8
    cpx #$4D
    bne @nextSlot
    sec
    rts

; Registers cell cellKey (tile cellTile) in low slot A (cellSlotOfTile, cellSlotTiles) and queues its upload: source 7F:2000 +
; tile * 32 (+$2000 more from tile $100), VRAM $6000 + SetupObj_CellVramTiles[slot] * 16; cellLowNext = slot + 1.
; Out: carry set, nothing queued and cellLowNext unchanged, if 22 uploads are already queued this frame
; (the two tables are written before that test).
SetupObj_RegisterCellLow:
    ldx z:<cellKey
    sta a:cellSlotOfTile,x
    tax
    lda z:<cellKey
    sta a:cellSlotTiles,x
    stx z:<cellSlot
    lda z:<cellUploadCount
    .a8
    cmp #$16
    bcs @queueFull
    asl a
    asl a
    tax
    stx z:<cellQueueOffset
    inc z:<cellUploadCount
    lda z:<cellSlot
    inc a
    sta a:cellLowNext
    rep #$20
    .a16
    lda z:<cellTile
    asl a
    asl a
    asl a
    asl a
    asl a
    cmp #$2000
    bcc @addBase
    clc
    adc #$2000
@addBase:
    clc
    adc #$2000
    sta a:cellUploadQueue,x
    lda z:<cellSlot
    asl a
    tax
    lda f:SetupObj_CellVramTiles,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    ldx z:<cellQueueOffset
    sta a:cellUploadQueue+2,x
    clc
    rts
@queueFull:
    sec
    rts

; As SetupObj_RegisterCellLow, for a high slot (advances cellHighNext).
SetupObj_RegisterCellHigh:
    ldx z:<cellKey
    sta a:cellSlotOfTile,x
    tax
    lda z:<cellKey
    sta a:cellSlotTiles,x
    stx z:<cellSlot
    lda z:<cellUploadCount
    .a8
    cmp #$16
    bcs @queueFull
    asl a
    asl a
    tax
    stx z:<cellQueueOffset
    inc z:<cellUploadCount
    lda z:<cellSlot
    inc a
    sta a:cellHighNext
    rep #$20
    .a16
    lda z:<cellTile
    asl a
    asl a
    asl a
    asl a
    asl a
    cmp #$2000
    bcc @addBase
    clc
    adc #$2000
@addBase:
    clc
    adc #$2000
    sta a:cellUploadQueue,x
    lda z:<cellSlot
    asl a
    tax
    lda f:SetupObj_CellVramTiles,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    ldx z:<cellQueueOffset
    sta a:cellUploadQueue+2,x
    clc
    rts
@queueFull:
    sec
    rts

; Builds the current frame from framePtr. If bit 7 of the frame's second byte is clear, a sprite frame: the
; count byte and the pieces become the piece list at setupCurPieces (SetupObj_BuildPieceList). Otherwise a
; BG frame: block count byte, setupBgFrameX/Y words, then the blocks (SetupObj_DrawBgFrameBlocks). Then the
; frame's boxes that follow (SetupObj_LoadFrameBoxes). In: X = object.
SetupObj_BuildFrame:
    lda a:SetupObject::framePtr,x
    sta z:<setupSrcPtr
    lda a:SetupObject::framePtr+2,x
    sta z:<(setupSrcPtr+2)
    lda [<setupSrcPtr]
    bmi @bgFrame
    lda a:SetupObject::pieceXOffset,x
    sta z:<setupPieceOffset
    lda z:<setupCurPieces
    sta z:<setupDestPtr
    lda [<setupSrcPtr]
    .a16
    and #$00FF
    sta (<setupDestPtr)
    beq @loadBoxes
    sta z:<setupPieceCount
    inc z:<setupSrcPtr
    inc z:<setupSrcPtr
    inc z:<setupDestPtr
    stz z:<pieceIndex
    lda a:SetupObject::flags,x
    sta z:<setupCurFlags
    jsr SetupObj_BuildPieceList
@loadBoxes:
    ldx z:<setupCurObject
    jsr SetupObj_LoadFrameBoxes
    rts
@bgFrame:
    lda a:SetupObject::pieceXOffset,x
    sta z:<setupPieceOffset
    sep #$10
    .i8
    lda [<setupSrcPtr]
    and #$00FF
    sta z:<bgBlockCount
    ldy #$02
    lda [<setupSrcPtr],y
    sta a:setupBgFrameX
    ldy #$04
    lda [<setupSrcPtr],y
    sta a:setupBgFrameY
    lda z:<setupSrcPtr
    clc
    adc #$0006
    sta z:<setupSrcPtr
    jsr SetupObj_DrawBgFrameBlocks
    rep #$10
    .i16
    ldx z:<setupCurObject
    tya
    clc
    adc z:<setupSrcPtr
    sta z:<setupSrcPtr
    jsr SetupObj_LoadFrameBoxes
    rts

; Draws bgBlockCount BG blocks (6 bytes each: column/row word, width/height word, data pointer in C1).
SetupObj_DrawBgFrameBlocks:
    .i8
    ldx #$00
    ldy #$00
@nextBlock:
    lda [<setupSrcPtr],y
    sta z:<bgBlockPos
    iny
    iny
    lda [<setupSrcPtr],y
    sta z:<bgBlockSize
    iny
    iny
    lda z:<(bgBlockSize+1)
    .a16
    and #$00FF
    sta a:setupBgBlockHeight
    lda [<setupSrcPtr],y
    sta z:<bgBlockDataPtr
    iny
    iny
    phx
    phy
    jsr SetupObj_DrawBgBlock
    ply
    plx
    inx
    cpx z:<bgBlockCount
    bne @nextBlock
    rts

; Draws one BG block into the frame map 7F:BC00 ($40-byte rows): copied raw (first byte 0) or
; unpacked with the mask-and-history scheme; Mode 7 objects use 1-byte cells (upload mode 2),
; others 2-byte (mode 1). Also sets the BG scroll and screen position like SetupObj_ScrollBgToObject.
SetupObj_DrawBgBlock:
    lda z:<bgBlockPos
    .a16
    and #$FF00
    lsr a
    lsr a
    sta z:<bgBlockRowOffset
    lda z:<bgBlockPos
    and #$00FF
    asl a
    adc z:<bgBlockRowOffset
    adc #$BC00
    sta z:<setupDestPtr
    sep #$20
    .a8
    lda #$C1
    sta z:<(bgBlockDataPtr+2)
    lda #$7F
    sta z:<(setupDestPtr+2)
    lda z:<bgBlockSize
    sta z:<mathOperandA
    lda z:<(bgBlockSize+1)
    sta z:<mathOperandB
    jsr Math_Multiply8
    rep #$30
    .a16
    .i16
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_MODE7
    bne @mode7Cells
    lda z:<bgBlockSize
    and #$00FF
    asl a
    sta z:<bgBlockRowBytes
    lda z:<mathResult
    asl a
    sta z:<bgBlockBytesLeft
    lda #$0001
    bra @setUploadMode
@mode7Cells:
    lda z:<bgBlockSize
    and #$00FF
    sta z:<bgBlockRowBytes
    lda z:<mathResult
    sta z:<bgBlockBytesLeft
    lda #$0002
@setUploadMode:
    sta a:setupBgUploadMode
    lda a:SetupObject::flags,x
    and #SETUPOBJ_MODE7
    eor #SETUPOBJ_MODE7
    tax
    lda a:setupBgOriginX
    clc
    adc a:setupBgFrameX
    sec
    sbc a:cameraX1
    eor #$FFFF
    inc a
    sta a:bg1ScrollX,x
    sta a:setupBgScreenX
    lda a:cameraY1
    sta z:<bgCameraY
    lda a:layer1PixelHeight
    sec
    sbc #$00E0
    cmp z:<bgCameraY
    bcs @haveCameraY
    lda a:cameraY1
    sec
    sbc a:layer1PixelHeight
    sta z:<bgCameraY
@haveCameraY:
    lda a:setupBgOriginY
    clc
    adc a:setupBgFrameY
    sec
    sbc z:<bgCameraY
    sta a:setupBgScreenY
    eor #$FFFF
    inc a
    sta a:bg1ScrollY,x
    ldx z:<setupCurObject
    jsr SetupObj_UpdateScreenPos
    stz z:<historyLast
    sep #$30
    .a8
    .i8
@copyBlock:
    lda [<bgBlockDataPtr]
    bne @unpackBlock
    inc z:<bgBlockDataPtr
    bne @rowStart
    inc z:<(bgBlockDataPtr+1)
@rowStart:
    ldy #$00
@copyByte:
    lda [<bgBlockDataPtr]
    inc z:<bgBlockDataPtr
    bne @storeRaw
    inc z:<(bgBlockDataPtr+1)
@storeRaw:
    sta [<setupDestPtr],y
    rep #$20
    .a16
    dec z:<bgBlockBytesLeft
    sep #$20
    .a8
    beq @copyDone
    iny
    cpy z:<bgBlockRowBytes
    bne @copyByte
    lda z:<setupDestPtr
    clc
    adc #$40
    sta z:<setupDestPtr
    lda z:<(setupDestPtr+1)
    adc #$00
    sta z:<(setupDestPtr+1)
    bra @rowStart
@copyDone:
    rep #$20
    .a16
    rts
@unpackBlock:
    inc z:<bgBlockDataPtr
    bne @unpackStart
    inc z:<(bgBlockDataPtr+1)
@unpackStart:
    ldy #$00
@nextMask:
    lda [<bgBlockDataPtr]
    sta z:<maskBits
    inc z:<bgBlockDataPtr
    bne @startMaskBits
    inc z:<(bgBlockDataPtr+1)
@startMaskBits:
    ldx #$08
    stx z:<maskBitsLeft
@nextBit:
    asl z:<maskBits
    bcc @repeatHistory
    lda [<bgBlockDataPtr]
    inc z:<bgBlockDataPtr
    bne @storeUnpacked
    inc z:<(bgBlockDataPtr+1)
    bra @storeUnpacked
@repeatHistory:
    lda z:<historyPrev
@storeUnpacked:
    ldx z:<historyLast
    stx z:<historyPrev
    sta z:<historyLast
    sta [<setupDestPtr],y
    rep #$20
    dec z:<bgBlockBytesLeft
    sep #$20
    .a8
    beq @unpackDone
    iny
    cpy z:<bgBlockRowBytes
    bne @countBit
    ldy #$00
    lda z:<setupDestPtr
    clc
    adc #$40
    sta z:<setupDestPtr
    lda z:<(setupDestPtr+1)
    adc #$00
    sta z:<(setupDestPtr+1)
@countBit:
    dec z:<maskBitsLeft
    bne @nextBit
    bra @nextMask
@unpackDone:
    rep #$20
    .a16
    rts

; Loads the frame's hurt, weapon and guard boxes (size word, then offset word if the size is
; non-zero) and mirrors the offsets for SETUPOBJ_HFLIP / SETUPOBJ_VFLIP.
SetupObj_LoadFrameBoxes:
    .i16
    ldy #$0000
    lda [<setupSrcPtr],y
    sta a:SetupObject::hurtBoxSize,x
    beq @weaponBox
    iny
    iny
    lda [<setupSrcPtr],y
    sta a:SetupObject::hurtBoxOffset,x
@weaponBox:
    iny
    iny
    lda [<setupSrcPtr],y
    sta a:SetupObject::weaponBoxSize,x
    beq @guardBox
    iny
    iny
    lda [<setupSrcPtr],y
    sta a:SetupObject::weaponBoxOffset,x
@guardBox:
    iny
    iny
    lda [<setupSrcPtr],y
    sta a:SetupObject::guardBoxSize,x
    beq @mirror
    iny
    iny
    lda [<setupSrcPtr],y
    sta a:SetupObject::guardBoxOffset,x
@mirror:
    sep #$20
    .a8
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_HFLIP
    beq @noHflip
    lda a:SetupObject::weaponBoxOffset,x
    eor #$FF
    inc a
    sta a:SetupObject::weaponBoxOffset,x
    lda a:SetupObject::hurtBoxOffset,x
    eor #$FF
    inc a
    sta a:SetupObject::hurtBoxOffset,x
    lda a:SetupObject::guardBoxOffset,x
    eor #$FF
    inc a
    sta a:SetupObject::guardBoxOffset,x
@noHflip:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_VFLIP
    beq @done
    lda a:SetupObject::weaponBoxOffset+1,x
    eor #$FF
    inc a
    sta a:SetupObject::weaponBoxOffset+1,x
    lda a:SetupObject::hurtBoxOffset+1,x
    eor #$FF
    inc a
    sta a:SetupObject::hurtBoxOffset+1,x
    lda a:SetupObject::guardBoxOffset+1,x
    eor #$FF
    inc a
    sta a:SetupObject::guardBoxOffset+1,x
@done:
    rep #$20
    .a16
    rts

; Converts setupPieceCount frame pieces to the piece list (x, y, tile, attr); piece size 16 or 32
; (SetupObj_PieceSizes) from bit 13 of the attribute word, or always 16 for SETUPOBJ_CELL_TILES.
SetupObj_BuildPieceList:
    lda z:<setupCurFlags
    .a16
    bit #SETUPOBJ_CELL_TILES
    bne @fixedSize
@nextPiece:
    sep #$30
    .a8
    .i8
    ldy #$03
    lda [<setupSrcPtr],y
    asl a
    asl a
    asl a
    rol a
    and #$01
    tax
    lda f:SetupObj_PieceSizes,x
    sta z:<pieceSize
    jsr SetupObj_SetPieceX
    jsr SetupObj_SetPieceY
    jsr SetupObj_SetPieceAttr
    rep #$30
    .a16
    .i16
    lda z:<setupSrcPtr
    clc
    adc #$0004
    sta z:<setupSrcPtr
    lda z:<setupDestPtr
    clc
    adc #$0004
    sta z:<setupDestPtr
    inc z:<pieceIndex
    lda z:<pieceIndex
    cmp z:<setupPieceCount
    bcc @nextPiece
    rts
@fixedSize:
    lda #$0010
    sta z:<pieceSize
@nextFixedPiece:
    sep #$30
    .a8
    .i8
    jsr SetupObj_SetPieceX
    jsr SetupObj_SetPieceY
    jsr SetupObj_SetPieceAttr
    rep #$30
    .a16
    .i16
    lda z:<setupSrcPtr
    clc
    adc #$0004
    sta z:<setupSrcPtr
    lda z:<setupDestPtr
    clc
    adc #$0004
    sta z:<setupDestPtr
    inc z:<pieceIndex
    lda z:<pieceIndex
    cmp z:<setupPieceCount
    bcc @nextFixedPiece
    rts

SetupObj_PieceSizes:
    .byte $10, $20

; Piece x = frame x + pieceXOffset, mirrored (-(x + size)) for SETUPOBJ_HFLIP. 8-bit A/X/Y.
SetupObj_SetPieceX:
    lda [<setupSrcPtr]
    clc
    adc z:<setupPieceOffset
    sta z:<pieceCoord
    lda z:<setupCurFlags
    .a8
    bit #SETUPOBJ_HFLIP
    beq @store
    lda z:<pieceSize
    clc
    adc z:<pieceCoord
    eor #$FF
    inc a
    sta z:<pieceCoord
@store:
    lda z:<pieceCoord
    sta (<setupDestPtr)
    rts

; Piece y = frame y + pieceYOffset, mirrored for SETUPOBJ_VFLIP. 8-bit A/X/Y.
SetupObj_SetPieceY:
    .i8
    ldy #$01
    lda [<setupSrcPtr],y
    clc
    adc z:<(setupPieceOffset+1)
    sta z:<pieceCoord
    lda z:<setupCurFlags
    .a8
    bit #SETUPOBJ_VFLIP
    beq @store
    lda z:<pieceSize
    clc
    adc z:<pieceCoord
    eor #$FF
    inc a
    sta z:<pieceCoord
@store:
    lda z:<pieceCoord
    sta (<setupDestPtr),y
    rts

; Piece attribute word: the frame's tile/attr, or for SETUPOBJ_CELL_TILES the tile of the cell's VRAM
; slot (cellSlotOfTile -> SetupObj_CellVramTiles) with the attribute bits 9-15 kept; plus paletteBase added
; to the palette field (bits 9-11); the object's flip flags are XORed into bits 14-15. Enters with 8-bit A/X/Y, returns
; 8-bit A and index.
SetupObj_SetPieceAttr:
    lda z:<(setupCurFlags+1)
    .a8
    bit #$80
    bne @cellTile
    rep #$20
    .a16
    .i8
    ldy #$02
    lda [<setupSrcPtr],y
    sta z:<pieceAttrWord
    bra @addPalette
@cellTile:
    rep #$20
    ldy #$02
    lda [<setupSrcPtr],y
    sta z:<frameTileAttr
    and #$000F
    lsr a
    sta z:<cellKeyColumn
    lda z:<frameTileAttr
    and #$01E0
    lsr a
    lsr a
    ora z:<cellKeyColumn
    tax
    lda a:cellSlotOfTile,x
    asl a
    tax
    lda z:<frameTileAttr
    and #$FE00
    sta z:<frameTileAttr
    lda f:SetupObj_CellVramTiles,x
    ora z:<frameTileAttr
    sta z:<pieceAttrWord
@addPalette:
    rep #$10
    .i16
    ldx z:<setupCurObject
    lda a:SetupObject::paletteBase,x
    sep #$10
    .i8
    xba
    asl a
    clc
    adc z:<pieceAttrWord
    sta z:<pieceAttrWord
    lda z:<setupCurFlags
    xba
    and #$C000
    eor z:<pieceAttrWord
    ldy #$02
    sta (<setupDestPtr),y
    sep #$20
    .a8
    rts

; Emits the current object's piece list (setupPieceLists + $80 per object) into OAM from setupOamSlot
; and advances setupOamSlot by the pieces drawn.
SetupObj_DrawPieces:
    ldx z:<setupCurObject
    jsr SetupObj_UpdateScreenPos
    lda z:<setupCurObject
    sec
    .a16
    sbc #.loword(actors+3*.sizeof(Actor))
    lsr a
    lsr a
    clc
    adc #.loword(setupPieceLists)
    sta z:<setupSrcPtr
    lda (<setupSrcPtr)
    and #$00FF
    beq @done
    sta z:<setupPieceCount
    inc z:<setupSrcPtr
    stz z:<piecesEmitted
    lda a:SetupObject::flags,x
    sta z:<setupCurFlags
    lda z:<setupOamSlot
    sta z:<pieceOamSlot
    jsr SetupObj_EmitPieces
    lda z:<setupOamSlot
    clc
    adc z:<setupPieceCount
    sta z:<setupOamSlot
    rts
@done:
    rts

; Emits the pieces last to first at the screen position less z/2 + 1 (setupScreenY += z/2 XOR $FFFF);
; SETUPOBJ_DRAW_LOW_PRIORITY
; uses the low-priority attribute. Off-screen pieces are dropped.
SetupObj_EmitPieces:
    lda a:SetupObject::z,x
    lsr a
    .a16
    eor #$FFFF
    clc
    adc z:<setupScreenY
    sta z:<setupScreenY
    lda z:<setupPieceCount
    dec a
    sta z:<lastPieceIndex
    asl a
    asl a
    clc
    adc z:<setupSrcPtr
    sta z:<setupSrcPtr
    lda a:SetupObject::drawFlags,x
    bit #SETUPOBJ_DRAW_LOW_PRIORITY
    bne @nextPieceLow
@nextPiece:
    jsr SetupObj_EmitPiece
    bcs @prevPiece
    inc z:<pieceOamSlot
    inc z:<piecesEmitted
@prevPiece:
    lda z:<setupSrcPtr
    sec
    sbc #$0004
    sta z:<setupSrcPtr
    lda z:<piecesEmitted
    cmp z:<setupPieceCount
    bcc @nextPiece
    rts
@nextPieceLow:
    jsr SetupObj_EmitPieceLowPriority
    bcs @prevPieceLow
    inc z:<pieceOamSlot
    inc z:<piecesEmitted
@prevPieceLow:
    lda z:<setupSrcPtr
    sec
    sbc #$0004
    sta z:<setupSrcPtr
    lda z:<piecesEmitted
    cmp z:<setupPieceCount
    bcc @nextPieceLow
    rts

; Copies mapX/mapY to xPos/yPos and computes screenX/screenY by subtracting the camera chosen
; by SETUPOBJ_CAMERA_MASK (with vertical wrap); SETUPOBJ_FIXED_SCREEN_Y keeps screenY; height
; = z / 2.
SetupObj_UpdateScreenPos:
    lda a:SetupObject::mapX,x
    sta z:<setupScreenX
    sta a:Actor::xPos,x
    lda z:<setupCurFlags
    .a16
    and #SETUPOBJ_CAMERA_MASK
    beq @storeScreenX
    dec a
    asl a
    asl a
    tay
    lda z:<setupScreenX
    sec
    sbc a:cameraX1,y
    sta z:<setupScreenX
@storeScreenX:
    lda z:<setupScreenX
    sta a:Actor::screenX,x
    lda a:SetupObject::mapY,x
    sta z:<setupScreenY
    sta a:Actor::yPos,x
    lda z:<setupCurFlags
    and #SETUPOBJ_CAMERA_MASK
    beq @storeScreenY
    dec a
    asl a
    asl a
    tay
    lda z:<setupScreenY
    sec
    sbc a:cameraY1,y
    sta z:<setupScreenY
    lda a:layer1PixelHeight,y
    sec
    sbc #$0070
    cmp a:cameraY1,y
    bcs @storeScreenY
    lda z:<setupScreenY
    clc
    adc a:layer1PixelHeight,y
    sta z:<setupScreenY
@storeScreenY:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_FIXED_SCREEN_Y
    bne @storeHeight
    lda z:<setupScreenY
    sta a:Actor::screenY,x
@storeHeight:
    lda a:SetupObject::z,x
    lsr a
    sep #$20
    .a8
    sta a:Actor::height,x
    rep #$20
    .a16
    rts

; Writes one piece to OAM slot pieceOamSlot. Out: carry set if it is off screen (not written).
SetupObj_EmitPiece:
    lda z:<pieceOamSlot
    asl a
    asl a
    tax
    jsr SetupObj_SetOamX
    bcs @done
    jsr SetupObj_SetOamY
    bcs @done
    jsr SetupObj_SetOamAttr
    clc
@done:
    rts

; As SetupObj_EmitPiece with priority bit 13 cleared.
SetupObj_EmitPieceLowPriority:
    lda z:<pieceOamSlot
    asl a
    asl a
    tax
    jsr SetupObj_SetOamX
    bcs @done
    jsr SetupObj_SetOamY
    bcs @done
    jsr SetupObj_SetOamAttrLowPriority
    clc
@done:
    rts

; OAM x of the piece (signed byte + setupScreenX). Out: carry set (and setupPieceCount
; decremented) if outside -32..255.
SetupObj_SetOamX:
    lda (<setupSrcPtr)
    .a16
    and #$00FF
    bit #$0080
    beq @addScreenX
    ora #$FF00
@addScreenX:
    clc
    adc z:<setupScreenX
    sta z:<pieceScreenPos
    clc
    adc #$0020
    bmi @offscreen
    sec
    sbc #$0120
    bpl @offscreen
    lda z:<pieceScreenPos
    sta a:oamBuffer+OamEntry::posX,x
    sta z:<pieceOamX
    clc
    rts
@offscreen:
    dec z:<setupPieceCount
    sec
    rts

; OAM y of the piece. Out: carry set (y = $E0, setupPieceCount decremented) if off screen.
SetupObj_SetOamY:
    lda (<setupSrcPtr)
    .a16
    and #$FF00
    bpl @addScreenY
    ora #$00FF
@addScreenY:
    xba
    clc
    adc z:<setupScreenY
    sta z:<pieceScreenPos
    clc
    adc #$0020
    bmi @offscreen
    sec
    sbc #$0100
    bpl @offscreen
    lda z:<pieceScreenPos
    sta a:oamBuffer+OamEntry::posY,x
    clc
    rts
@offscreen:
    lda #$00E0
    sta a:oamBuffer+OamEntry::posY,x
    dec z:<setupPieceCount
    sec
    rts

; OAM attribute word (with priority bit 13 set) and the high-table bits: x bit 8 and the size
; bit (attribute bit 13 of the source).
SetupObj_SetOamAttr:
    .i16
    ldy #$0002
    lda (<setupSrcPtr),y
    sta z:<pieceSourceAttr
    .a16
    ora #$2000
    sta z:<pieceAttr
    lda z:<pieceAttr
    sta a:oamBuffer+OamEntry::tile,x
    sep #$30
    .a8
    .i8
    lda z:<pieceOamSlot
    and #$03
    tax
    lda f:SetupObj_OamHighMasks,x
    tay
    lda z:<pieceOamSlot
    lsr a
    lsr a
    tax
    tya
    and a:oamHighBuffer,x
    sta a:oamHighBuffer,x
    lda z:<(pieceOamX+1)
    asl a
    bcc @testSize
    lda z:<pieceOamSlot
    and #$03
    tax
    lda f:SetupObj_OamHighBitA,x
    tay
    lda z:<pieceOamSlot
    lsr a
    lsr a
    tax
    tya
    ora a:oamHighBuffer,x
    sta a:oamHighBuffer,x
@testSize:
    lda z:<(pieceSourceAttr+1)
    bit #$20
    beq @done
    lda z:<pieceOamSlot
    and #$03
    tax
    lda f:SetupObj_OamHighBitB,x
    tay
    lda z:<pieceOamSlot
    lsr a
    lsr a
    tax
    tya
    ora a:oamHighBuffer,x
    sta a:oamHighBuffer,x
@done:
    rep #$30
    .a16
    .i16
    rts

; As SetupObj_SetOamAttr with priority bit 13 cleared.
SetupObj_SetOamAttrLowPriority:
    .i16
    ldy #$0002
    lda (<setupSrcPtr),y
    sta z:<pieceSourceAttr
    .a16
    and #$DFFF
    sta z:<pieceAttr
    lda z:<pieceAttr
    sta a:oamBuffer+OamEntry::tile,x
    sep #$30
    .a8
    .i8
    lda z:<pieceOamSlot
    and #$03
    tax
    lda f:SetupObj_OamHighMasks,x
    tay
    lda z:<pieceOamSlot
    lsr a
    lsr a
    tax
    tya
    and a:oamHighBuffer,x
    sta a:oamHighBuffer,x
    lda z:<(pieceOamX+1)
    asl a
    bcc @testSize
    lda z:<pieceOamSlot
    and #$03
    tax
    lda f:SetupObj_OamHighBitA,x
    tay
    lda z:<pieceOamSlot
    lsr a
    lsr a
    tax
    tya
    ora a:oamHighBuffer,x
    sta a:oamHighBuffer,x
@testSize:
    lda z:<(pieceSourceAttr+1)
    bit #$20
    beq @done
    lda z:<pieceOamSlot
    and #$03
    tax
    lda f:SetupObj_OamHighBitB,x
    tay
    lda z:<pieceOamSlot
    lsr a
    lsr a
    tax
    tya
    ora a:oamHighBuffer,x
    sta a:oamHighBuffer,x
@done:
    rep #$30
    .a16
    .i16
    rts

SetupObj_OamHighMasks:
    .byte $FC, $F3, $CF, $3F
