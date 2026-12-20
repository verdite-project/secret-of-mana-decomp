; boot/boot_7e8000.s
; 7E:8000-7E:8FC7
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Tile_InitAreas, Tile_AllocArea, Tile_FreeArea, Tile_AllocTile, Tile_UploadTile
.export Pic_InitColours, Pic_FreeColours, Pic_ReadPalette, Pic_BuildLookup, Pic_UploadPalette
.export Pic_MapColour, View_Init, Title_DrawRegionMessage, Title_DrawPauseMarker, Dma_Init
.export Dma_AllocHdmaChannel

; Allocates the table of the 8 tile-memory areas (TileArea, 8 bytes each, zero-filled) and
; keeps it in tileAreas. Area: +0 first VRAM allocator unit, +1 units, +2 depth
; (1 = 2bpp, 2 = 4bpp, 3 = 8bpp), +4 next tile to try, +6 tile owner map.
Tile_InitAreas:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    lda #$00
    ldx #$0040
    jsr Mem_AllocFilled
    stx a:.loword(tileAreas)
    plb
    plp
    pld
    rts

; Frees every area's owner map and VRAM units, then the area table. Unreferenced.
Tile_FreeAreas:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    ldy a:.loword(tileAreas)
    beq @noAreas
    lda #$08
    sta z:$01
@areaLoop:
    ldx a:TileArea::ownerMap,y
    beq @freeVram
    phy
    jsr Mem_Free
    ply
@freeVram:
    lda a:TileArea::vramUnit,y
    beq @nextArea
    phy
    jsr Vram_FreeUnits
    ply
@nextArea:
    clc
    rep #$20
    .a16
    tya
    adc #$0008
    tay
    sep #$20
    .a8
    dec z:$01
    bne @areaLoop
    ldx a:.loword(tileAreas)
    jsr Mem_Free
@noAreas:
    plb
    pla
    pla
    plp
    pld
    rts

; Returns the area record for a layer code. In: A = layer code ($80 objects, $40/$44/
; $48/$4C BG1-BG4; bits 0-1 ignored). Out: A = record address. No locals (D = S+1).
Tile_GetArea:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
    sep #$20
    .a8
    lsr a
    lsr a
    sta z:$01
    lsr a
    lsr a
    ora z:$01
    and #$07
    php
    sei
    xba
    lda #$08
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    plp
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(tileAreas)
    sep #$20
    .a8
    sta $01,s
    pla
    plp
    pld
    rts

; Allocates a tile area: an owner map of one byte per tile, enough VRAM units of
; 1K words (Vram_AllocUnits) for the tiles at that depth, and queues the matching
; base-address register (OBSEL size bits, BG12NBA or BG34NBA nibble).
; In: A = layer code | depth (1-3), X = number of tiles. Out: X = VRAM word address.
Tile_AllocArea:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda $05,s
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    rep #$20
    .a16
    sta z:$01
    stx z:$02
    jsr Tile_GetArea
    rep #$20
    sta z:$04
    ldx z:$02
    lda #$0000
    jsr Mem_AllocFilled
    txa
    ldx z:$04
    sta a:TileArea::ownerMap,x
    sta a:TileArea::nextTile,x
    sep #$20
    .a8
    lda z:$01
    and #$03
    sta a:TileArea::depth,x
    dec a
    jsr Util_BitMask
    rep #$20
    .a16
    txa
@sizeLoop:
    lsr a
    bcs @tilesSized
    asl z:$02
    bra @sizeLoop
@tilesSized:
    lda z:$02
    clc
    adc #$007F
    and #$FF80
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    ldx z:$04
    sta a:TileArea::unitCount,x
    xba
    lda z:$01
    and #$FC
    xba
    jsr Vram_AllocUnits
    ldx z:$04
    sta a:TileArea::vramUnit,x
    lsr a
    lsr a
    sta z:$06
    lda z:$01
    and #$FC
    cmp #$80
    beq @layerObj
    cmp #$40
    beq @layerBg1
    cmp #$44
    beq @layerBg2
    cmp #$48
    beq @layerBg3
    lda z:$06
    asl a
    asl a
    asl a
    asl a
    sta z:$06
    lda #$0C
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    and #$0F
    ora z:$06
    sta a:PpuWriteNode::value,x
    bra @queueRegister
@layerBg3:
    lda #$0C
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    and #$F0
    ora z:$06
    sta a:PpuWriteNode::value,x
    bra @queueRegister
@layerBg2:
    lda z:$06
    asl a
    asl a
    asl a
    asl a
    sta z:$06
    lda #$0B
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    and #$0F
    ora z:$06
    sta a:PpuWriteNode::value,x
    bra @queueRegister
@layerBg1:
    lda #$0B
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    and #$F0
    ora z:$06
    sta a:PpuWriteNode::value,x
    bra @queueRegister
@layerObj:
    lda z:$06
    lsr a
    sta z:$06
    lda #$01
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    and #$F8
    ora z:$06
    sta a:PpuWriteNode::value,x
@queueRegister:
    jsr Ppu_QueueWrite
    ldx z:$04
    lda a:TileArea::vramUnit,x
    asl a
    asl a
    xba
    rep #$20
    .a16
    and #$FF00
    tax
    plb
    sta $05,s
    tsc
    clc
    adc #$0004
    tcs
    pla
    plp
    pld
    rts

; Frees a tile area: its owner map and its VRAM units. In: A = layer code.
Tile_FreeArea:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    rep #$20
    .a16
    jsr Tile_GetArea
    tax
    ldy a:TileArea::ownerMap,x
    stz a:TileArea::ownerMap,x
    lda a:TileArea::vramUnit,x
    stz a:TileArea::vramUnit,x
    tyx
    pha
    jsr Mem_Free
    pla
    jsr Vram_FreeUnits
    plb
    plp
    pld
    rts

; Hands out one tile of an area: searches the owner map from the last position for
; a free byte and marks it with the current task id.
; In: A = layer code. Out: X = VRAM word address of the tile, $FFFF if full.
Tile_AllocTile:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0007
    tcd
    tcs
    lda $08,s
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    rep #$20
    .a16
    jsr Tile_GetArea
    sta z:$08
    tax
    lda a:TileArea::nextTile,x
    sta z:$04
    lda a:TileArea::ownerMap,x
    sta z:$02
    lda a:TileArea::depth,x
    and #$00FF
    tay
    lda a:TileArea::unitCount,x
    and #$00FF
    xba
@shiftByDepth:
    lsr a
    dey
    bne @shiftByDepth
    clc
    adc z:$02
    sta z:$06
    ldx z:$04
    sep #$20
    .a8
@searchLoop:
    lda a:$0000,x
    beq @found
    inx
    cpx z:$06
    bcc @checkWrapped
    ldx z:$02
@checkWrapped:
    cpx z:$04
    bne @searchLoop
    ldx #$FFFF
    bra @return
@found:
    stx z:$04
    jsr Task_GetCurrentId
    ldy z:$04
    sta a:$0000,y
    rep #$20
    .a16
    tya
    ldx z:$08
    sta a:TileArea::nextTile,x
    sec
    sbc z:$02
    asl a
    asl a
    asl a
    asl a
    asl a
    sta z:$04
    lda a:TileArea::depth,x
    cmp #$0003
    beq @addUnitBase
    lsr z:$04
    cmp #$0002
    beq @addUnitBase
    lsr z:$04
@addUnitBase:
    lda a:TileArea::vramUnit,x
    and #$00FF
    asl a
    asl a
    xba
    clc
    adc z:$04
    tax
    sep #$20
    .a8
@return:
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0009
    tcs
    plp
    pld
    rts

; Gives a tile back: clears its owner byte and restarts the search there. Unreferenced.
; In: X = VRAM word address of the tile.
Tile_FreeTile:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    stx z:$03
    jsr Vram_GetOwner
    jsr Tile_GetArea
    sta z:$01
    tax
    lda a:TileArea::depth,x
    and #$0003
    sta z:$05
    lda a:TileArea::vramUnit,x
    and #$00FF
    xba
    asl a
    asl a
    sec
    sbc z:$03
    eor #$FFFF
    inc a
    lsr a
    lsr a
    lsr a
    dec z:$05
    beq @addOwnerMap
    lsr a
    dec z:$05
    beq @addOwnerMap
    lsr a
@addOwnerMap:
    clc
    adc a:TileArea::ownerMap,x
    sta a:TileArea::nextTile,x
    tax
    sep #$20
    .a8
    stz a:$0000,x
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Queues a VRAM DMA of one tile (size from the depth of the area that owns the
; address, Vram_GetOwner).
; In: A low = source bank, A high nonzero = request type 9 instead of 1,
; X = VRAM word address, Y = source address.
Tile_UploadTile:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0005
    tcd
    tcs
    lda $06,s
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    stx z:$02
    sty z:$04
    sta z:$01
    xba
    rep #$20
    .a16
    bit #$00FF
    bne @typeNine
    lda #$0001
    bra @allocRequest
@typeNine:
    lda #$0009
@allocRequest:
    jsr Dma_AllocRequest
    stx z:$06
    ldx z:$02
    jsr Vram_GetOwner
    jsr Tile_GetArea
    tax
    lda a:TileArea::depth,x
    jsr Util_BitMask
    txa
    asl a
    asl a
    asl a
    ldx z:$06
    sta a:DmaRequest::byteCount,x
    lda z:$02
    sta a:DmaRequest::dest,x
    lda z:$04
    sta a:DmaRequest::source,x
    sep #$20
    .a8
    lda z:$01
    sta a:DmaRequest::source+2,x
    jsr Dma_Submit
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

; Allocates the picture colour buffers: a $34-byte list of search offsets (picSearchOffsets)
; and the $400-byte palette buffer, 4 bytes per colour (picPalette).
Pic_InitColours:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    lda #$00
    ldx #$0034
    jsr Mem_AllocFilled
    stx a:.loword(picSearchOffsets)
    lda #$00
    ldx #$0400
    jsr Mem_AllocFilled
    stx a:.loword(picPalette)
    plb
    plp
    pld
    rts

; Frees the two picture colour buffers.
Pic_FreeColours:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    ldx a:.loword(picSearchOffsets)
    jsr Mem_Free
    ldx a:.loword(picPalette)
    jsr Mem_Free
    plb
    plp
    pld
    rts

; Reads one colour component of the picture palette: A values from the Huffman
; stream (Huff_ReadValue), each added to the previous, stored every 4 bytes.
; In: A = count, X = bit reader, Y = destination. Stack frame without locals.
Pic_ReadColourComponent:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    sta z:$01
    stz z:$02
@readLoop:
    phy
    jsr Huff_ReadValue
    ply
    clc
    adc z:$02
    sta a:$0000,y
    sta z:$02
    clc
    rep #$20
    .a16
    tya
    adc #$0004
    tay
    sep #$20
    .a8
    dec z:$01
    bne @readLoop
    pla
    pla
    plp
    pld
    rts

; Reads the 232-colour palette at the start of the picture stream: three passes, one
; per component, into picPalette. In: X = bit reader (HuffReader).
Pic_ReadPalette:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    stx z:$01
    ldy a:.loword(picPalette)
    lda #$E8
    jsr Pic_ReadColourComponent
    ldy a:.loword(picPalette)
    iny
    ldx z:$01
    lda #$E8
    jsr Pic_ReadColourComponent
    ldy a:.loword(picPalette)
    iny
    iny
    ldx z:$01
    lda #$E8
    jsr Pic_ReadColourComponent
    plb
    pla
    pla
    plp
    pld
    rts

; Turns a colour (3 bytes, components 0-31) into its index in the colour lookup
; table picColourLookup: the top 4 bits of each component. In: X = colour. Out: X = index.
Pic_GetLookupIndex:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    lda a:PicColour::red,x
    and #$001E
    lsr a
    sta z:$01
    lda a:PicColour::green,x
    and #$001E
    asl a
    asl a
    asl a
    ora z:$01
    sta z:$01
    lda a:PicColour::blue,x
    and #$001E
    xba
    lsr a
    ora z:$01
    tax
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Packs a colour (3 bytes, components 0-31) into a BGR555 word.
; In: X = colour. Out: A = colour word.
Pic_PackColour:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    lda a:PicColour::red,x
    and #$001F
    sta z:$01
    lda a:PicColour::green,x
    and #$001F
    asl a
    asl a
    asl a
    asl a
    asl a
    ora z:$01
    sta z:$01
    lda a:PicColour::blue,x
    and #$001F
    xba
    asl a
    asl a
    ora z:$01
    tax
    sep #$20
    .a8
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Marks the lookup entries at one offset from every palette colour: entries still
; 0 get that palette colour's number ($0F + index). Components that leave 0-31 are
; skipped. In: X = offset (3 signed bytes). Out: A = number of entries filled.
Pic_SpreadOffset:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0009
    tcd
    tcs
    stx z:$06
    lda a:.loword(picSearchOffsets)
    sta z:$04
    lda a:.loword(picPalette)
    sta z:$08
    stz z:$02
    sep #$20
    .a8
    lda #$E8
    sta z:$01
@colourLoop:
    ldy #$0000
    ldx #$0003
@componentLoop:
    lda ($08),y
    clc
    adc ($06),y
    bit #$E0
    bne @nextColour
    sta ($04),y
    iny
    dex
    bne @componentLoop
    ldx z:$04
    jsr Pic_GetLookupIndex
    lda f:picColourLookup,x
    bne @nextColour
    lda #$F7
    sec
    sbc z:$01
    sta f:picColourLookup,x
    inc z:$02
@nextColour:
    rep #$20
    .a16
    lda z:$08
    clc
    adc #$0004
    sta z:$08
    sep #$20
    .a8
    dec z:$01
    bne @colourLoop
    rep #$20
    .a16
    lda z:$02
    sta $08,s
    tsc
    clc
    adc #$0007
    tcs
    pla
    plp
    pld
    rts

; Checks whether an offset is already in a list. In: X = offset, Y = list start
; (scanned up to X, 4 bytes per entry). Out: A = 0 if found.
Pic_FindOffset:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    stx z:$01
@scanLoop:
    cpy z:$01
    bcs @notFound
    lda a:PicColour::red,y
    cmp a:PicColour::red,x
    bne @nextEntry
    lda a:PicColour::green,y
    cmp a:PicColour::green,x
    bne @nextEntry
    lda a:PicColour::blue,y
    sec
    sbc a:PicColour::blue,x
    beq @storeResult
@nextEntry:
    clc
    rep #$20
    .a16
    tya
    adc #$0004
    tay
    sep #$20
    .a8
    bra @scanLoop
@notFound:
    lda #$01
@storeResult:
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Spreads an offset with every combination of component signs (8 variants), skipping
; variants already used. In: X = offset. Out: A = entries filled.
Pic_SpreadOffsetSigns:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0009
    tcd
    tcs
    stx z:$06
    lda a:.loword(picSearchOffsets)
    clc
    adc #$0004
    tax
    sta z:$04
    sta z:$08
    stz z:$02
    sep #$20
    .a8
    lda #$00
@signLoop:
    sta z:$01
    ldy z:$06
    xba
    lda a:PicColour::red,y
    xba
    bit #$01
    beq @storeRed
    xba
    eor #$FF
    inc a
    xba
@storeRed:
    xba
    sta a:PicColour::red,x
    lda a:PicColour::green,y
    xba
    bit #$02
    beq @storeGreen
    xba
    eor #$FF
    inc a
    xba
@storeGreen:
    xba
    sta a:PicColour::green,x
    lda a:PicColour::blue,y
    xba
    bit #$04
    beq @storeBlue
    xba
    eor #$FF
    inc a
    xba
@storeBlue:
    xba
    sta a:PicColour::blue,x
    ldy z:$08
    jsr Pic_FindOffset
    cmp #$00
    beq @nextSign
    jsr Pic_SpreadOffset
    rep #$20
    .a16
    clc
    adc z:$02
    sta z:$02
    lda z:$04
    clc
    adc #$0004
    sta z:$04
    tax
    sep #$20
    .a8
@nextSign:
    lda z:$01
    inc a
    cmp #$08
    bcc @signLoop
    rep #$20
    .a16
    lda z:$02
    sta $08,s
    tsc
    clc
    adc #$0007
    tcs
    pla
    plp
    pld
    rts

; Spreads an offset and its two rotations (components shifted by one and two places),
; each with all signs; the rotations are skipped when the first is already listed.
; In: X = offset. Out: A = entries filled.
Pic_SpreadOffsetRotations:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0009
    tcd
    tcs
    stx z:$06
    txy
    lda a:.loword(picSearchOffsets)
    clc
    adc #$0024
    tax
    sta z:$04
    sta z:$08
    sep #$20
    .a8
    lda a:PicColour::red,y
    sta a:PicColour::red,x
    rep #$20
    .a16
    lda a:PicColour::green,y
    sta a:PicColour::green,x
    jsr Pic_SpreadOffsetSigns
    sta z:$02
    lda z:$04
    clc
    adc #$0004
    sta z:$04
    tax
    ldy z:$06
    lda a:PicColour::red,y
    sta a:PicColour::green,x
    sep #$20
    .a8
    lda a:PicColour::blue,y
    sta a:PicColour::red,x
    ldy z:$08
    jsr Pic_FindOffset
    cmp #$00
    beq @return
    jsr Pic_SpreadOffsetSigns
    rep #$20
    .a16
    clc
    adc z:$02
    sta z:$02
    lda z:$04
    clc
    adc #$0004
    sta z:$04
    tax
    ldy z:$06
    lda a:PicColour::green,y
    sta a:PicColour::red,x
    sep #$20
    .a8
    lda a:PicColour::red,y
    sta a:PicColour::blue,x
    rep #$20
    .a16
    jsr Pic_SpreadOffsetSigns
    clc
    adc z:$02
    sta z:$02
    sep #$20
    .a8
@return:
    rep #$20
    .a16
    lda z:$02
    sta $08,s
    tsc
    clc
    adc #$0007
    tcs
    pla
    plp
    pld
    rts

; Clears the colour lookup table (picColourLookup, $8000 bytes).
Pic_ClearLookup:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    lda #$00
    ldx #$8000
    ldy #$8000
    jsr Util_Fill
    plb
    plp
    pld
    rts

; Builds the colour lookup table: clears it, then spreads the 8 offsets listed at
; 7E:59E0 from every palette colour, nearest first, until all $8000 entries are set.
; Out: A = 0 when the offsets ran out first, else the count.
Pic_BuildLookup:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    jsr Pic_ClearLookup
    lda a:.loword(picSearchOffsets)
    clc
    adc #$0030
    sta z:$07
    lda #$0008
    sta z:$01
    ldx #$0000
    stz z:$03
@offsetLoop:
    stx z:$05
    ldy z:$07
    lda f:$7E59E0,x
    sta a:PicColour::red,y
    lda f:$7E59E2,x
    sta a:PicColour::blue,y
    tyx
    jsr Pic_SpreadOffsetRotations
    clc
    adc z:$03
    sta z:$03
    cmp #$8000
    bcs @done
    lda z:$05
    clc
    adc #$0003
    tax
    dec z:$01
    bne @offsetLoop
    lda #$0000
@done:
    plb
    sta $07,s
    tsc
    clc
    adc #$0006
    tcs
    pla
    plp
    pld
    rts

; Packs the 232 palette colours into a $200-byte buffer (picPackedPalette) and queues a
; CGRAM DMA (type $0A) of it to colours $0F-$F6.
Pic_UploadPalette:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    lda #$0000
    ldx #$0200
    jsr Mem_AllocFilled
    stx a:.loword(picPackedPalette)
    txy
    lda #$00E8
    sta z:$01
    ldx a:.loword(picPalette)
@packLoop:
    phx
    phy
    jsr Pic_PackColour
    ply
    sta a:$0000,y
    iny
    iny
    pla
    clc
    adc #$0004
    tax
    dec z:$01
    bne @packLoop
    lda #$000A
    jsr Dma_AllocRequest
    lda a:.loword(picPackedPalette)
    sta a:DmaRequest::source,x
    lda #$01D0
    sta a:DmaRequest::byteCount,x
    sep #$20
    .a8
    lda #$0F
    sta a:DmaRequest::dest,x
    lda #$7F
    sta a:DmaRequest::source+2,x
    jsr Dma_Submit
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Finds the palette colour nearest to a colour (sum of squared component distances)
; and stores its number in picColourLookup. In: X = lookup index, Y = colour (read
; with the caller's DB). Out: A low = colour number ($0F-$F6).
Pic_FindNearestColour:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$000B
    tcd
    tcs
    sep #$20
    .a8
    lda a:PicColour::red,y
    sta z:$07
    lda a:PicColour::green,y
    sta z:$08
    lda a:PicColour::blue,y
    sta z:$09
    phb
    lda #$7F
    pha
    plb
    lda #$F7
    sta z:$04
    lda #$FF
    sta z:$02
    lda #$E8
    sta z:$01
    ldy a:.loword(picPalette)
@colourLoop:
    lda a:PicColour::red,y
    sec
    sbc z:$07
    bcs @squareRed
    eor #$FF
    inc a
@squareRed:
    sta z:$06
    rep #$20
    .a16
    php
    sei
    sep #$20
    .a8
    xba
    lda z:$06
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    plp
    sta z:$0A
    sep #$20
    .a8
    lda a:PicColour::green,y
    sec
    sbc z:$08
    bcs @squareGreen
    eor #$FF
    inc a
@squareGreen:
    sta z:$06
    rep #$20
    .a16
    php
    sei
    sep #$20
    .a8
    xba
    lda z:$06
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    plp
    clc
    adc z:$0A
    sta z:$0A
    sep #$20
    .a8
    lda a:PicColour::blue,y
    sec
    sbc z:$09
    bcs @squareBlue
    eor #$FF
    inc a
@squareBlue:
    sta z:$06
    rep #$20
    .a16
    php
    sei
    sep #$20
    .a8
    xba
    lda z:$06
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    plp
    clc
    adc z:$0A
    cmp z:$02
    bcs @nextColour
    sta z:$02
    lda z:$01
    sta z:$04
@nextColour:
    clc
    tya
    adc #$0004
    tay
    sep #$20
    .a8
    dec z:$01
    beq @storeNearest
    jmp @colourLoop
@storeNearest:
    lda #$F7
    sec
    sbc z:$04
    sta f:picColourLookup,x
    plb
    rep #$20
    .a16
    sta $0A,s
    tsc
    clc
    adc #$0009
    tcs
    pla
    plp
    pld
    rts

; Maps a decoded colour to a palette colour number through the lookup table,
; computing the nearest colour when the entry is still empty.
; In: X = colour (3 bytes). Out: A = colour number.
Pic_MapColour:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    txy
    jsr Pic_GetLookupIndex
    lda f:picColourLookup,x
    bne @done
    jsr Pic_FindNearestColour
@done:
    plp
    pld
    rts

; Stores the view parameters and allocates a 32-byte view block. In: A = two signed bytes
; (low -> 7F:0020/21, high -> 7F:001E/1F, sign-extended), X -> 7F:0024, Y -> 7F:0022; clears
; 7F:0026 and 7F:0034 and keeps the block (Mem_Alloc) in viewBufferPtr. Called with A = 0,
; X = $100, Y = $E0 (screen size) by both sequences; nothing in the program reads these.
View_Init:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    sta a:.loword(ram_7F0020)
    stz a:.loword(ram_7F0021)
    and #$80
    beq @storeSecond
    dec a:.loword(ram_7F0021)
@storeSecond:
    xba
    sta a:.loword(ram_7F001E)
    stz a:.loword(ram_7F001F)
    and #$80
    beq @storeSize
    dec a:.loword(ram_7F001F)
@storeSize:
    stx a:.loword(ram_7F0024)
    sty a:.loword(ram_7F0022)
    stz a:.loword(ram_7F0026)
    stz a:.loword(ram_7F0034)
    ldx #$0020
    jsr Mem_Alloc
    stx a:.loword(viewBufferPtr)
    plb
    plp
    pld
    rts

; Writes one line of text from the string list at 7E:59F8 into a tilemap row: the
; first byte is the indent, then characters (space -> tile $60) up to a 0, then
; blanks to 32 tiles; low bytes only (Y += 2 per tile).
; In: X = offset in the list, Y = row address. Out: X = offset of the next line,
; 0 when the list has ended (first byte 0). Stack frame without locals.
Title_DrawTextLine:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    lda f:$7E59F8,x
    beq @listEnded
    sta z:$01
    sta z:$02
    lda #$60
@indentLoop:
    sta a:$0000,y
    iny
    iny
    dec z:$01
    bne @indentLoop
@charLoop:
    inx
    lda f:$7E59F8,x
    beq @lineEnded
    cmp #$20
    bne @putChar
    lda #$60
@putChar:
    sta a:$0000,y
    iny
    iny
    inc z:$02
    bra @charLoop
@lineEnded:
    inx
@padLoop:
    lda z:$02
    cmp #$20
    bcs @return
    lda #$60
    sta a:$0000,y
    iny
    iny
    inc z:$02
    bra @padLoop
@listEnded:
    ldx #$0000
@return:
    pla
    pla
    plp
    pld
    rts

; Copies a 52-byte HDMA table from the data section to a new heap block and starts an
; HDMA channel writing it to CGDATA (mode 2). In: X = 7F variable pair to receive
; the block and the request, Y = source in bank 7E.
Crawl_StartColourHdma:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    sep #$20
    .a8
    stx z:$01
    ldx #$0034
    phx
    lda #$7E
    pha
    phy
    jsr Mem_Alloc
    stx z:$03
    lda #$7F
    pha
    phx
    jsr Util_CopyFar
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    sep #$20
    .a8
    lda #$05
    jsr Dma_AllocRequest
    rep #$20
    .a16
    lda z:$03
    sta a:DmaRequest::source,x
    ldy z:$01
    sta a:HdmaTableSlot::table,y
    txa
    sta a:HdmaTableSlot::request,y
    sep #$20
    .a8
    lda #$7F
    sta a:DmaRequest::source+2,x
    lda #$22
    sta a:DmaRequest::bbad,x
    lda #$02
    sta a:DmaRequest::dmap,x
    jsr Dma_Submit
    rep #$20
    .a16
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Stops one HDMA table: frees its DMA request and its heap block.
; In: X = 7F variable pair (block, request). No frame.
Title_StopHdmaTable:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phx
    ldy a:HdmaTableSlot::request,x
    tyx
    jsr Dma_FreeRequest
    ply
    ldx a:HdmaTableSlot::table,y
    jsr Mem_Free
    plp
    pld
    rts

; Sets up the text crawl's raster effects: initialises crawlScrollTable and starts its HDMA to
; BG2VOFS, three CGDATA gradients (7E:5C93/5CC7/5CFB) with their CGADD table (7E:5C75) under
; SEI, heap copies of the TS (7E:5C64) and WH1 (7E:5C53) tables with their HDMAs, and queues
; WH0, WH1, CGWSEL, CGADSUB, TMW and W12SEL.
Crawl_StartHdma:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda #$78
    sta a:.loword(crawlScrollTable)
    lda #$1F
    sta a:.loword(crawlScrollTable+3)
    lda #$38
    sta a:.loword(crawlScrollTable+6)
    lda #$01
    sta a:.loword(crawlScrollTable+9)
    stz a:.loword(crawlScrollTable+12)
    rep #$20
    .a16
    stz a:.loword(crawlScrollTable+1)
    stz a:.loword(crawlScrollTable+4)
    stz a:.loword(crawlScrollFine)
    stz a:.loword(crawlScrollTable+10)
    lda #$0005
    jsr Dma_AllocRequest
    stx a:.loword(crawlScrollHdma)
    lda #$0056
    sta a:DmaRequest::source,x
    sep #$20
    .a8
    lda #$7F
    sta a:DmaRequest::source+2,x
    lda #$10
    sta a:DmaRequest::bbad,x
    lda #$02
    sta a:DmaRequest::dmap,x
    jsr Dma_Submit
    php
    sei
    ldy #$5CFB
    ldx #$004A
    jsr Crawl_StartColourHdma
    ldy #$5CC7
    ldx #$0046
    jsr Crawl_StartColourHdma
    ldy #$5C93
    ldx #$0042
    jsr Crawl_StartColourHdma
    lda #$05
    jsr Dma_AllocRequest
    stx a:.loword(titleCgaddHdma)
    rep #$20
    .a16
    lda #$5C75
    sta a:DmaRequest::source,x
    sep #$20
    .a8
    lda #$7E
    sta a:DmaRequest::source+2,x
    lda #$21
    sta a:DmaRequest::bbad,x
    lda #$00
    sta a:DmaRequest::dmap,x
    jsr Dma_Submit
    plp
    ldx #$0011
    phx
    lda #$7E
    pha
    ldy #$5C64
    phy
    jsr Mem_Alloc
    stx a:.loword(crawlSubScreenTable)
    lda #$7F
    pha
    phx
    jsr Util_CopyFar
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    sep #$20
    .a8
    lda #$05
    jsr Dma_AllocRequest
    stx a:.loword(crawlSubScreenHdma)
    rep #$20
    .a16
    lda a:.loword(crawlSubScreenTable)
    sta a:DmaRequest::source,x
    sep #$20
    .a8
    lda #$7F
    sta a:DmaRequest::source+2,x
    lda #$2D
    sta a:DmaRequest::bbad,x
    lda #$00
    sta a:DmaRequest::dmap,x
    jsr Dma_Submit
    ldx #$0011
    phx
    lda #$7E
    pha
    ldy #$5C53
    phy
    jsr Mem_Alloc
    stx a:.loword(crawlWindowTable)
    lda #$7F
    pha
    phx
    jsr Util_CopyFar
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    sep #$20
    .a8
    lda #$05
    jsr Dma_AllocRequest
    stx a:.loword(crawlWindowHdma)
    rep #$20
    .a16
    lda a:.loword(crawlWindowTable)
    sta a:DmaRequest::source,x
    sep #$20
    .a8
    lda #$7F
    sta a:DmaRequest::source+2,x
    lda #$27
    sta a:DmaRequest::bbad,x
    lda #$00
    sta a:DmaRequest::dmap,x
    jsr Dma_Submit
    lda #$26
    jsr Ppu_BeginWrite
    lda #$00
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$27
    jsr Ppu_BeginWrite
    lda #$FF
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$30
    jsr Ppu_BeginWrite
    lda #$02
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$31
    jsr Ppu_BeginWrite
    lda #$31
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$2E
    jsr Ppu_BeginWrite
    lda #$02
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$23
    jsr Ppu_BeginWrite
    lda #$30
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    plp
    pld
    rts

; As Crawl_StartColourHdma for a 13-byte table (the captions).
Caption_StartColourHdma:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    sep #$20
    .a8
    stx z:$01
    ldx #$000D
    phx
    lda #$7E
    pha
    phy
    jsr Mem_Alloc
    stx z:$03
    lda #$7F
    pha
    phx
    jsr Util_CopyFar
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    sep #$20
    .a8
    lda #$05
    jsr Dma_AllocRequest
    rep #$20
    .a16
    lda z:$03
    sta a:DmaRequest::source,x
    ldy z:$01
    sta a:HdmaTableSlot::table,y
    txa
    sta a:HdmaTableSlot::request,y
    sep #$20
    .a8
    lda #$7F
    sta a:DmaRequest::source+2,x
    lda #$22
    sta a:DmaRequest::bbad,x
    lda #$02
    sta a:DmaRequest::dmap,x
    jsr Dma_Submit
    rep #$20
    .a16
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Sets up the captions' CGDATA gradients (7E:5D6C/5D79/5D86) and CGADD table
; (7E:5D63), with interrupts disabled.
Caption_StartHdma:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    php
    sei
    ldy #$5D86
    ldx #$004A
    jsr Caption_StartColourHdma
    ldy #$5D79
    ldx #$0046
    jsr Caption_StartColourHdma
    ldy #$5D6C
    ldx #$0042
    jsr Caption_StartColourHdma
    lda #$05
    jsr Dma_AllocRequest
    stx a:.loword(titleCgaddHdma)
    rep #$20
    .a16
    lda #$5D63
    sta a:DmaRequest::source,x
    sep #$20
    .a8
    lda #$7E
    sta a:DmaRequest::source+2,x
    lda #$21
    sta a:DmaRequest::bbad,x
    lda #$00
    sta a:DmaRequest::dmap,x
    jsr Dma_Submit
    plp
    plp
    pld
    rts

; Waits X frames (Task_WaitMessage); first waits while bit 6 of the controller
; status (Joy_GetTapStatus) is set, which is the pause.
Title_WaitFramesWhilePaused:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phx
@waitUnpaused:
    jsr Joy_GetTapStatus
    and #$40
    bne @waitUnpaused
    plx
    jsr Task_WaitMessage
    plp
    pld
    rts

; Sets the colour of one crawl fade step: word +4 of each of the four titleGradientSlots
; tables from the step tables at 7E:5DA0/5DE0/5E20/5E60 (32 words each); a slot whose table
; is 0 (the fourth is never started) is skipped. In: X = step * 2. X preserved.
Crawl_SetColourStep:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    stx z:$01
    lda f:$7E5DA0,x
    ldx a:.loword(titleGradientSlots+HdmaTableSlot::table)
    beq @secondTable
    sta a:$0004,x
@secondTable:
    ldx z:$01
    lda f:$7E5DE0,x
    ldx a:.loword(titleGradientSlots+$4+HdmaTableSlot::table)
    beq @thirdTable
    sta a:$0004,x
@thirdTable:
    ldx z:$01
    lda f:$7E5E20,x
    ldx a:.loword(titleGradientSlots+$8+HdmaTableSlot::table)
    beq @fourthTable
    sta a:$0004,x
@fourthTable:
    ldx z:$01
    lda f:$7E5E60,x
    ldx a:.loword(titleGradientSlots+$C+HdmaTableSlot::table)
    beq @done
    sta a:$0004,x
@done:
    ldx z:$01
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; As Crawl_SetColourStep for the captions: word +7 of each gradient table, same step
; tables. In: X = step * 2. X preserved.
Caption_SetColourStep:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    stx z:$01
    lda f:$7E5DA0,x
    ldx a:.loword(titleGradientSlots+HdmaTableSlot::table)
    beq @secondTable
    sta a:$0007,x
@secondTable:
    ldx z:$01
    lda f:$7E5DE0,x
    ldx a:.loword(titleGradientSlots+$4+HdmaTableSlot::table)
    beq @thirdTable
    sta a:$0007,x
@thirdTable:
    ldx z:$01
    lda f:$7E5E20,x
    ldx a:.loword(titleGradientSlots+$8+HdmaTableSlot::table)
    beq @fourthTable
    sta a:$0007,x
@fourthTable:
    ldx z:$01
    lda f:$7E5E60,x
    ldx a:.loword(titleGradientSlots+$C+HdmaTableSlot::table)
    beq @done
    sta a:$0007,x
@done:
    ldx z:$01
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Scrolls the crawl by one text line (crawlLineCount += 1): crawlScrollFine from -8 up to 0,
; 8 frames a pixel. Lines $26-$2A instead draw string $1A0 into the row at X + $80 and fade
; every gradient in (Crawl_SetColourStep, 32 steps), or once faded in open the window and
; scroll normally; line $2B closes the window, fades out and draws string $19E.
; In: X = tilemap row buffer. All waits go through Title_WaitFramesWhilePaused.
Crawl_ScrollLine:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    sep #$20
    .a8
    stx z:$03
    lda a:.loword(crawlLineCount)
    inc a
    sta a:.loword(crawlLineCount)
    cmp #$26
    bcc @normalLine
    cmp #$2B
    bcc @fadeInLines
    bne @normalLine
    jmp @lastLine
@openWindow:
    sep #$20
    ldx a:.loword(crawlWindowTable)
    lda #$FF
    sta a:$0003,x
    ldx a:.loword(crawlSubScreenTable)
    stz a:$0003,x
@normalLine:
    rep #$20
    .a16
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    lda #$FFF8
    sta a:.loword(crawlScrollFine)
@scrollLoop:
    ldx #$0008
    jsr Title_WaitFramesWhilePaused
    inc a:.loword(crawlScrollFine)
    bne @scrollLoop
    jmp @return
@fadeInLines:
    rep #$20
    ldx a:.loword(titleGradientSlots+$4+HdmaTableSlot::table)
    lda a:$0004,x
    cmp f:$7E5E1E
    beq @openWindow
    lda z:$03
    clc
    adc #$0080
    tay
    ldx #$01A0
    jsr Title_DrawTextLine
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    lda #$FFF8
    sta a:.loword(crawlScrollFine)
    lda #$0020
    sta z:$01
    stz z:$05
@fadeInLoop:
    ldx #$0002
    jsr Title_WaitFramesWhilePaused
    ldx z:$05
    jsr Crawl_SetColourStep
    inx
    inx
    stx z:$05
    lda z:$01
    and #$0003
    dec a
    bne @nextFadeInStep
    inc a:.loword(crawlScrollFine)
@nextFadeInStep:
    dec z:$01
    bne @fadeInLoop
    bra @return
@lastLine:
    ldx a:.loword(crawlWindowTable)
    stz a:$0003,x
    ldx a:.loword(crawlSubScreenTable)
    .a8
    lda #$02
    sta a:$0003,x
    rep #$20
    .a16
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    lda #$FFF8
    sta a:.loword(crawlScrollFine)
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    lda #$FFF8
    sta a:.loword(crawlScrollFine)
    lda #$0020
    sta z:$01
    asl a
    sta z:$05
@fadeOutLoop:
    ldx #$0002
    jsr Title_WaitFramesWhilePaused
    ldx z:$05
    dex
    dex
    jsr Crawl_SetColourStep
    stx z:$05
    lda z:$01
    and #$0003
    dec a
    bne @nextFadeOutStep
    inc a:.loword(crawlScrollFine)
@nextFadeOutStep:
    dec z:$01
    bne @fadeOutLoop
    lda z:$03
    clc
    adc #$0080
    tay
    ldx #$019E
    jsr Title_DrawTextLine
@return:
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Stops the crawl's HDMA channels (scroll, three gradients, CGADD, TS, WH1) and resets
; WH0, CGWSEL, CGADSUB, TMW and W12SEL. The heap copies crawlSubScreenTable and
; crawlWindowTable are not freed.
Crawl_StopHdma:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    ldx a:.loword(crawlScrollHdma)
    jsr Dma_FreeRequest
    ldx #$004A
    jsr Title_StopHdmaTable
    ldx #$0046
    jsr Title_StopHdmaTable
    ldx #$0042
    jsr Title_StopHdmaTable
    ldx a:.loword(titleCgaddHdma)
    jsr Dma_FreeRequest
    ldx a:.loword(crawlSubScreenHdma)
    jsr Dma_FreeRequest
    ldx a:.loword(crawlWindowHdma)
    jsr Dma_FreeRequest
    lda #$26
    jsr Ppu_BeginWrite
    lda #$00
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$30
    jsr Ppu_BeginWrite
    lda #$30
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$31
    jsr Ppu_BeginWrite
    lda #$00
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$2E
    jsr Ppu_BeginWrite
    lda #$00
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$23
    jsr Ppu_BeginWrite
    lda #$00
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    plp
    pld
    rts

; Main routine of the text crawl task (descriptor 7E:5EA0). Reports to its creator
; (message type 1), receives the tilemap buffer in its first message, sets up the
; raster effects and scrolls in line after line until the string list ends, then
; stops them and reports again (type 2). Ends with RTL.
Crawl_TaskMain:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0005
    tcd
    tcs
    sep #$20
    .a8
    stz a:.loword(crawlLineCount)
    jsr Task_GetParentId
    sta z:$01
    jsr Msg_Alloc
    lda #$01
    sta a:MsgRecord::payload,x
    lda z:$01
    jsr Msg_Send
    jsr Msg_Receive
    rep #$20
    .a16
    lda a:MsgRecord::payload+1,x
    sta z:$02
    jsr Msg_Free
    jsr Crawl_StartHdma
    ldx #$0000
    stx z:$04
@lineLoop:
    lda z:$02
    clc
    adc #$0480
    tay
    lda z:$02
    clc
    adc #$04C0
    tax
    lda #$0200
    jsr Util_Copy
    ldx z:$02
    jsr Tmap_Upload
    lda z:$02
    clc
    adc #$0680
    tay
    ldx z:$04
    jsr Title_DrawTextLine
    stx z:$04
    ldx z:$02
    jsr Crawl_ScrollLine
    lda z:$04
    bne @lineLoop
    ldx z:$02
    jsr Tmap_Upload
    jsr Crawl_StopHdma
    jsr Msg_Alloc
    lda #$0002
    sta a:MsgRecord::payload,x
    lda z:$01
    jsr Msg_Send
    tsc
    clc
    adc #$0005
    tcs
    plp
    pld
    rtl

; Exit routine of the text crawl task: stops the HDMA.
Crawl_TaskExit:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Crawl_StopHdma
    plp
    pld
    rts

; Stops the captions' HDMA channels.
Caption_StopHdma:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    ldx #$004A
    jsr Title_StopHdmaTable
    ldx #$0046
    jsr Title_StopHdmaTable
    ldx #$0042
    jsr Title_StopHdmaTable
    ldx a:.loword(titleCgaddHdma)
    jsr Dma_FreeRequest
    plp
    pld
    rts

; Main routine of the caption task (descriptor 7E:5EAA). Like Crawl_TaskMain, but
; shows one line at a time from string $1BE on: fades it in over 31 steps, holds 240
; frames, fades out; ends with string $19E. Ends with RTL.
Caption_TaskMain:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0009
    tcd
    tcs
    sep #$20
    .a8
    jsr Task_GetParentId
    sta z:$01
    jsr Msg_Alloc
    lda #$01
    sta a:MsgRecord::payload,x
    lda z:$01
    jsr Msg_Send
    jsr Msg_Receive
    rep #$20
    .a16
    lda a:MsgRecord::payload+1,x
    sta z:$02
    clc
    adc #$0440
    sta z:$04
    jsr Msg_Free
    ldx #$003C
    jsr Title_WaitFramesWhilePaused
    jsr Caption_StartHdma
    sep #$20
    .a8
    ldx #$01BE
    stx z:$08
@captionLoop:
    ldy z:$04
    jsr Title_DrawTextLine
    cpx #$0000
    beq @finished
    stx z:$08
    ldx z:$02
    jsr Tmap_Upload
    lda #$1F
    sta z:$06
@fadeInLoop:
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    lda #$20
    sec
    sbc z:$06
    asl a
    rep #$20
    .a16
    and #$00FF
    tax
    jsr Caption_SetColourStep
    sep #$20
    .a8
    dec z:$06
    bne @fadeInLoop
    ldx #$00F0
    jsr Title_WaitFramesWhilePaused
    lda #$1F
    sta z:$06
@fadeOutLoop:
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    lda z:$06
    dec a
    asl a
    rep #$20
    .a16
    and #$00FF
    tax
    jsr Caption_SetColourStep
    sep #$20
    .a8
    dec z:$06
    bne @fadeOutLoop
    ldx z:$08
    bne @captionLoop
@finished:
    ldx #$019E
    ldy z:$04
    jsr Title_DrawTextLine
    ldx z:$02
    jsr Tmap_Upload
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    jsr Caption_StopHdma
    jsr Msg_Alloc
    lda #$02
    sta a:MsgRecord::payload,x
    lda z:$01
    jsr Msg_Send
    rep #$20
    .a16
    tsc
    clc
    adc #$0009
    tcs
    plp
    pld
    rtl

; Exit routine of the caption task: stops the HDMA (sets DB itself).
Caption_TaskExit:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    jsr Caption_StopHdma
    plb
    plp
    pld
    rtl

; Draws the 50 Hz warning: three text lines from string $215 on into tilemap rows 15, 17
; and 19 (offsets $3C0/$440/$4C0) of a buffer. In: X = buffer.
Title_DrawRegionMessage:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    txa
    sta z:$01
    clc
    adc #$03C0
    tay
    ldx #$0215
    jsr Title_DrawTextLine
    lda z:$01
    clc
    adc #$0440
    tay
    jsr Title_DrawTextLine
    lda z:$01
    clc
    adc #$04C0
    tay
    jsr Title_DrawTextLine
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Draws or clears the pause marker: string $1A2 (A low nonzero) or the blank line $19E
; into tilemap row 15 (offset $3C0) of a buffer. In: A = shown, X = buffer.
Title_DrawPauseMarker:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    rep #$20
    .a16
    txy
    ldx #$01A2
    and #$00FF
    bne @drawLine
    ldx #$019E
@drawLine:
    clc
    tya
    adc #$03C0
    tay
    jsr Title_DrawTextLine
    plb
    plp
    pld
    rts

; Sets up the DMA system: a zeroed pool of 32 requests of 16 bytes (dmaRequestPool), a zeroed
; $60-byte block holding dmaQueue ($40 bytes) and the 32 group counters after it (dmaGroups),
; a $C0-byte block nothing uses (dmaUnusedBlock); clears dmaQueuedCount.
Dma_Init:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    ldx #$0200
    lda #$00
    jsr Mem_AllocFilled
    stx a:.loword(dmaRequestPool)
    lda #$00
    ldx #$0060
    jsr Mem_AllocFilled
    stx a:.loword(dmaQueue)
    rep #$20
    .a16
    clc
    txa
    adc #$0040
    tax
    stx a:.loword(dmaGroups)
    ldx #$00C0
    jsr Mem_Alloc
    stx a:.loword(dmaUnusedBlock)
    stz a:.loword(dmaQueuedCount)
    plb
    plp
    pld
    rts

; Frees the three DMA blocks Dma_Init allocated. Unreferenced.
Dma_Shutdown:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    ldx a:.loword(dmaRequestPool)
    jsr Mem_Free
    ldx a:.loword(dmaQueue)
    jsr Mem_Free
    ldx a:.loword(dmaUnusedBlock)
    jsr Mem_Free
    plb
    plp
    pld
    rts

; Meant to claim the first free group counter in the dmaGroups block, but the scan never
; advances X: it marks counter 0 and returns A = 1 when that is free, else A = $21 with
; nothing marked. Unreferenced.
Dma_AllocGroup:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    ldx a:.loword(dmaGroups)
    ldy #$0020
@scanLoop:
    lda a:$0000,x
    beq @scanned
    dey
    bne @scanLoop
@scanned:
    tya
    beq @toGroupNumber
    inc a:$0000,x
@toGroupNumber:
    sec
    sbc #$20
    eor #$FF
    inc a
    inc a
    plb
    plp
    pld
    rts

; Claims a free HDMA channel for request X: scans hdmaChannelOwners from channel 7 down,
; records the current task as owner and stores the channel bit in DmaRequest::vmainOrChannel.
; Out: X = request, or X = 0 (and DmaRequest::type cleared) when all 8 are taken.
Dma_AllocHdmaChannel:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    stx z:$01
    ldx #$0008
@scanLoop:
    lda a:.loword(hdmaChannelOwners-1),x
    beq @claimChannel
    dex
    bne @scanLoop
    ldx z:$01
    stz a:DmaRequest::type,x
    ldx #$0000
    bra @return
@claimChannel:
    phx
    jsr Task_GetCurrentId
    plx
    sta a:.loword(hdmaChannelOwners-1),x
    txa
    dec a
    jsr Util_BitMask
    txa
    ldx z:$01
    sta a:DmaRequest::vmainOrChannel,x
@return:
    pla
    pla
    plp
    pld
    rts
