; boot/tile_areas.s
; 7E:8000-7E:833E
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Tile_InitAreas, Tile_AllocArea, Tile_FreeArea, Tile_AllocTile, Tile_UploadTile

; Allocates the table of the 8 tile-memory areas (TileArea, 8 bytes each, zero-filled) and
; keeps it in tileAreas. Area: vramUnit first VRAM allocator unit, unitCount units, depth
; (1 = 2bpp, 2 = 4bpp, 3 = 8bpp), nextTile next tile to try, ownerMap tile owner map.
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
@areasLeft = $01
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
    sta z:@areasLeft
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
    dec z:@areasLeft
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
; Reads tileAreas through DB, which it does not set: the caller's DB must be $7F.
Tile_GetArea:
@layerCodeDiv4 = $01                    ; ored with layer code >> 4 for the area index
@returnA = $01                          ; stack: the epilogue's PLA pulls it into A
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
    sta z:@layerCodeDiv4
    lsr a
    lsr a
    ora z:@layerCodeDiv4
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
    sta @returnA,s
    pla
    plp
    pld
    rts

; Allocates a tile area: an owner map of one byte per tile, enough VRAM units of
; 1K words (Vram_AllocUnits) for the tiles at that depth, and queues the matching
; base-address register (OBSEL name-base bits 0-2, BG12NBA or BG34NBA nibble).
; In: A = layer code | depth (1-3), X = number of tiles. Out: X = VRAM word address.
Tile_AllocArea:
@layerAndDepth = $01                    ; A low at entry: layer code | depth
@sizeIn2bppTiles = $02                  ; tileCount doubled per depth step (16-byte units)
@tileCount = $02                        ; X at entry
@area = $04                             ; Tile_GetArea
@enteredA = $05                         ; stack: A at entry, the copy the prologue pushed
@returnA = $05                          ; stack: the epilogue's PLA pulls it into A
@baseNibble = $06                       ; VRAM unit / 4, moved to the register's nibble (OBSEL: / 8)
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
    lda @enteredA,s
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
    sta z:@layerAndDepth
    stx z:@tileCount
    jsr Tile_GetArea
    rep #$20
    sta z:@area
    ldx z:@tileCount
    lda #$0000
    jsr Mem_AllocFilled
    txa
    ldx z:@area
    sta a:TileArea::ownerMap,x
    sta a:TileArea::nextTile,x
    sep #$20
    .a8
    lda z:@layerAndDepth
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
    asl z:@sizeIn2bppTiles
    bra @sizeLoop
@tilesSized:
    lda z:@sizeIn2bppTiles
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
    ldx z:@area
    sta a:TileArea::unitCount,x
    xba
    lda z:@layerAndDepth
    and #$FC
    xba
    jsr Vram_AllocUnits
    ldx z:@area
    sta a:TileArea::vramUnit,x
    lsr a
    lsr a
    sta z:@baseNibble
    lda z:@layerAndDepth
    and #$FC
    cmp #$80
    beq @layerObj
    cmp #$40
    beq @layerBg1
    cmp #$44
    beq @layerBg2
    cmp #$48
    beq @layerBg3
    lda z:@baseNibble
    asl a
    asl a
    asl a
    asl a
    sta z:@baseNibble
    lda #<BG34NBA
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    and #$0F
    ora z:@baseNibble
    sta a:PpuWriteNode::value,x
    bra @queueRegister
@layerBg3:
    lda #<BG34NBA
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    and #$F0
    ora z:@baseNibble
    sta a:PpuWriteNode::value,x
    bra @queueRegister
@layerBg2:
    lda z:@baseNibble
    asl a
    asl a
    asl a
    asl a
    sta z:@baseNibble
    lda #<BG12NBA
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    and #$0F
    ora z:@baseNibble
    sta a:PpuWriteNode::value,x
    bra @queueRegister
@layerBg1:
    lda #<BG12NBA
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    and #$F0
    ora z:@baseNibble
    sta a:PpuWriteNode::value,x
    bra @queueRegister
@layerObj:
    lda z:@baseNibble
    lsr a
    sta z:@baseNibble
    lda #<OBSEL
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    and #$F8
    ora z:@baseNibble
    sta a:PpuWriteNode::value,x
@queueRegister:
    jsr Ppu_QueueWrite
    ldx z:@area
    lda a:TileArea::vramUnit,x
    asl a
    asl a
    xba
    rep #$20
    .a16
    and #$FF00
    tax
    plb
    sta @returnA,s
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
@ownerMap = $02
@position = $04                         ; owner map byte being tried; starts at TileArea::nextTile
@tileWordOffset = $04                   ; (position - ownerMap) * 32 >> (3 - depth)
@ownerMapEnd = $06
@area = $08                             ; Tile_GetArea
@enteredA = $08                         ; stack: A at entry, the copy the prologue pushed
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
    lda @enteredA,s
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
    sta z:@area
    tax
    lda a:TileArea::nextTile,x
    sta z:@position
    lda a:TileArea::ownerMap,x
    sta z:@ownerMap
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
    adc z:@ownerMap
    sta z:@ownerMapEnd
    ldx z:@position
    sep #$20
    .a8
@searchLoop:
    lda a:$0000,x
    beq @found
    inx
    cpx z:@ownerMapEnd
    bcc @checkWrapped
    ldx z:@ownerMap
@checkWrapped:
    cpx z:@position
    bne @searchLoop
    ldx #$FFFF
    bra @return
@found:
    stx z:@position
    jsr Task_GetCurrentId
    ldy z:@position
    sta a:$0000,y
    rep #$20
    .a16
    tya
    ldx z:@area
    sta a:TileArea::nextTile,x
    sec
    sbc z:@ownerMap
    asl a
    asl a
    asl a
    asl a
    asl a
    sta z:@tileWordOffset
    lda a:TileArea::depth,x
    cmp #$0003
    beq @addUnitBase
    lsr z:@tileWordOffset
    cmp #$0002
    beq @addUnitBase
    lsr z:@tileWordOffset
@addUnitBase:
    lda a:TileArea::vramUnit,x
    and #$00FF
    asl a
    asl a
    xba
    clc
    adc z:@tileWordOffset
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
@area = $01                             ; Tile_GetArea; stored, never read back
@vramAddress = $03                      ; X at entry
@depthSteps = $05                       ; depth, counted down to pick the shift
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
    stx z:@vramAddress
    jsr Vram_GetOwner
    jsr Tile_GetArea
    sta z:@area
    tax
    lda a:TileArea::depth,x
    and #$0003
    sta z:@depthSteps
    lda a:TileArea::vramUnit,x
    and #$00FF
    xba
    asl a
    asl a
    sec
    sbc z:@vramAddress
    eor #$FFFF
    inc a
    lsr a
    lsr a
    lsr a
    dec z:@depthSteps
    beq @addOwnerMap
    lsr a
    dec z:@depthSteps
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
@sourceBank = $01                       ; A low at entry
@vramAddress = $02
@sourceAddress = $04
@enteredA = $06                         ; stack: A at entry, the copy the prologue pushed
@request = $06                          ; Dma_AllocRequest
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
    lda @enteredA,s
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    stx z:@vramAddress
    sty z:@sourceAddress
    sta z:@sourceBank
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
    stx z:@request
    ldx z:@vramAddress
    jsr Vram_GetOwner
    jsr Tile_GetArea
    tax
    lda a:TileArea::depth,x
    jsr Util_BitMask
    txa
    asl a
    asl a
    asl a
    ldx z:@request
    sta a:DmaRequest::byteCount,x
    lda z:@vramAddress
    sta a:DmaRequest::dest,x
    lda z:@sourceAddress
    sta a:DmaRequest::source,x
    sep #$20
    .a8
    lda z:@sourceBank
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
