; boot/boot_7e8000.s
; 7E:8000-7E:8FC7
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Tile_InitAreas, Tile_AllocArea, Tile_FreeArea, Tile_AllocTile, Tile_UploadTile
.export Pic_InitColours, Pic_FreeColours, Pic_ReadPalette, Pic_BuildLookup, Pic_UploadPalette
.export Pic_MapColour, View_Init, Title_DrawRegionMessage, Title_DrawPauseMarker, Dma_Init
.export Dma_AllocHdmaChannel

; Allocates the table of the 8 tile-memory areas (8 bytes each, zero-filled) and
; keeps it in 7F:0016. Area: +0 first VRAM allocator unit, +1 units, +2 depth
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
    beq @loc_7E8059
    lda #$08
    sta z:$01
@loc_7E8031:
    ldx a:.loword(ram_7F0006),y
    beq @loc_7E803B
    phy
    jsr Mem_Free
    ply
@loc_7E803B:
    lda a:.loword(ram_7F0000),y
    beq @loc_7E8045
    phy
    jsr Vram_FreeUnits
    ply
@loc_7E8045:
    clc
    rep #$20
    .a16
    tya
    adc #$0008
    tay
    sep #$20
    .a8
    dec z:$01
    bne @loc_7E8031
    ldx a:.loword(tileAreas)
    jsr Mem_Free
@loc_7E8059:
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
    sta a:.loword(ram_7F0006),x
    sta a:.loword(ram_7F0004),x
    sep #$20
    .a8
    lda z:$01
    and #$03
    sta a:.loword(ram_7F0002),x
    dec a
    jsr Util_BitMask
    rep #$20
    .a16
    txa
@loc_7E80E0:
    lsr a
    bcs @loc_7E80E7
    asl z:$02
    bra @loc_7E80E0
@loc_7E80E7:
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
    sta a:.loword(ram_7F0001),x
    xba
    lda z:$01
    and #$FC
    xba
    jsr Vram_AllocUnits
    ldx z:$04
    sta a:.loword(ram_7F0000),x
    lsr a
    lsr a
    sta z:$06
    lda z:$01
    and #$FC
    cmp #$80
    beq @loc_7E8178
    cmp #$40
    beq @loc_7E8167
    cmp #$44
    beq @loc_7E814E
    cmp #$48
    beq @loc_7E813D
    lda z:$06
    asl a
    asl a
    asl a
    asl a
    sta z:$06
    lda #$0C
    jsr Ppu_BeginWrite
    lda a:.loword(ram_7F0002),x
    and #$0F
    ora z:$06
    sta a:.loword(ram_7F0002),x
    bra @loc_7E818C
@loc_7E813D:
    lda #$0C
    jsr Ppu_BeginWrite
    lda a:.loword(ram_7F0002),x
    and #$F0
    ora z:$06
    sta a:.loword(ram_7F0002),x
    bra @loc_7E818C
@loc_7E814E:
    lda z:$06
    asl a
    asl a
    asl a
    asl a
    sta z:$06
    lda #$0B
    jsr Ppu_BeginWrite
    lda a:.loword(ram_7F0002),x
    and #$0F
    ora z:$06
    sta a:.loword(ram_7F0002),x
    bra @loc_7E818C
@loc_7E8167:
    lda #$0B
    jsr Ppu_BeginWrite
    lda a:.loword(ram_7F0002),x
    and #$F0
    ora z:$06
    sta a:.loword(ram_7F0002),x
    bra @loc_7E818C
@loc_7E8178:
    lda z:$06
    lsr a
    sta z:$06
    lda #$01
    jsr Ppu_BeginWrite
    lda a:.loword(ram_7F0002),x
    and #$F8
    ora z:$06
    sta a:.loword(ram_7F0002),x
@loc_7E818C:
    jsr Ppu_QueueWrite
    ldx z:$04
    lda a:.loword(ram_7F0000),x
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
    ldy a:.loword(ram_7F0006),x
    stz a:.loword(ram_7F0006),x
    lda a:.loword(ram_7F0000),x
    stz a:.loword(ram_7F0000),x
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
    lda a:.loword(ram_7F0004),x
    sta z:$04
    lda a:.loword(ram_7F0006),x
    sta z:$02
    lda a:.loword(ram_7F0002),x
    and #$00FF
    tay
    lda a:.loword(ram_7F0001),x
    and #$00FF
    xba
@loc_7E820D:
    lsr a
    dey
    bne @loc_7E820D
    clc
    adc z:$02
    sta z:$06
    ldx z:$04
    sep #$20
    .a8
@loc_7E821A:
    lda a:.loword(ram_7F0000),x
    beq @loc_7E822F
    inx
    cpx z:$06
    bcc @loc_7E8226
    ldx z:$02
@loc_7E8226:
    cpx z:$04
    bne @loc_7E821A
    ldx #$FFFF
    bra @loc_7E826B
@loc_7E822F:
    stx z:$04
    jsr Task_GetCurrentId
    ldy z:$04
    sta a:.loword(ram_7F0000),y
    rep #$20
    .a16
    tya
    ldx z:$08
    sta a:.loword(ram_7F0004),x
    sec
    sbc z:$02
    asl a
    asl a
    asl a
    asl a
    asl a
    sta z:$04
    lda a:.loword(ram_7F0002),x
    cmp #$0003
    beq @loc_7E825C
    lsr z:$04
    cmp #$0002
    beq @loc_7E825C
    lsr z:$04
@loc_7E825C:
    lda a:.loword(ram_7F0000),x
    and #$00FF
    asl a
    asl a
    xba
    clc
    adc z:$04
    tax
    sep #$20
    .a8
@loc_7E826B:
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
    lda a:.loword(ram_7F0002),x
    and #$0003
    sta z:$05
    lda a:.loword(ram_7F0000),x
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
    beq @loc_7E82BB
    lsr a
    dec z:$05
    beq @loc_7E82BB
    lsr a
@loc_7E82BB:
    clc
    adc a:.loword(ram_7F0006),x
    sta a:.loword(ram_7F0004),x
    tax
    sep #$20
    .a8
    stz a:.loword(ram_7F0000),x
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
    bne @loc_7E82FE
    lda #$0001
    bra @loc_7E8301
@loc_7E82FE:
    lda #$0009
@loc_7E8301:
    jsr Dma_AllocRequest
    stx z:$06
    ldx z:$02
    jsr Vram_GetOwner
    jsr Tile_GetArea
    tax
    lda a:.loword(ram_7F0002),x
    jsr Util_BitMask
    txa
    asl a
    asl a
    asl a
    ldx z:$06
    sta a:.loword(ram_7F0005),x
    lda z:$02
    sta a:.loword(ram_7F000A),x
    lda z:$04
    sta a:.loword(ram_7F0002),x
    sep #$20
    .a8
    lda z:$01
    sta a:.loword(ram_7F0004),x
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

; Allocates the picture colour buffers: a $34-byte list of search offsets (7F:0018)
; and the 232-entry palette, 4 bytes per colour (7F:001A).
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
; In: A = count, Y = destination. Stack frame without locals.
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
@loc_7E838D:
    phy
    jsr Huff_ReadValue
    ply
    clc
    adc z:$02
    sta a:.loword(ram_7F0000),y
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
    bne @loc_7E838D
    pla
    pla
    plp
    pld
    rts

; Reads the 232-colour palette at the start of the picture stream: three passes,
; one per component, into the palette buffer (7F:001A).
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
; table at 7F:8000: the top 4 bits of each component. In: X = colour. Out: X = index.
Pic_GetLookupIndex:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    lda a:.loword(ram_7F0000),x
    and #$001E
    lsr a
    sta z:$01
    lda a:.loword(ram_7F0001),x
    and #$001E
    asl a
    asl a
    asl a
    ora z:$01
    sta z:$01
    lda a:.loword(ram_7F0002),x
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
    lda a:.loword(ram_7F0000),x
    and #$001F
    sta z:$01
    lda a:.loword(ram_7F0001),x
    and #$001F
    asl a
    asl a
    asl a
    asl a
    asl a
    ora z:$01
    sta z:$01
    lda a:.loword(ram_7F0002),x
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
@loc_7E8463:
    ldy #$0000
    ldx #$0003
@loc_7E8469:
    lda ($08),y
    clc
    adc ($06),y
    bit #$E0
    bne @loc_7E848E
    sta ($04),y
    iny
    dex
    bne @loc_7E8469
    ldx z:$04
    jsr Pic_GetLookupIndex
    lda f:tileAnimEntries+TileAnimEntry::kind,x
    bne @loc_7E848E
    lda #$F7
    sec
    sbc z:$01
    sta f:tileAnimEntries+TileAnimEntry::kind,x
    inc z:$02
@loc_7E848E:
    rep #$20
    .a16
    lda z:$08
    clc
    adc #$0004
    sta z:$08
    sep #$20
    .a8
    dec z:$01
    bne @loc_7E8463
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
@loc_7E84B9:
    cpy z:$01
    bcs @loc_7E84E2
    lda a:.loword(ram_7F0000),y
    cmp a:.loword(ram_7F0000),x
    bne @loc_7E84D6
    lda a:.loword(ram_7F0001),y
    cmp a:.loword(ram_7F0001),x
    bne @loc_7E84D6
    lda a:.loword(ram_7F0002),y
    sec
    sbc a:.loword(ram_7F0002),x
    beq @loc_7E84E4
@loc_7E84D6:
    clc
    rep #$20
    .a16
    tya
    adc #$0004
    tay
    sep #$20
    .a8
    bra @loc_7E84B9
@loc_7E84E2:
    lda #$01
@loc_7E84E4:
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
@loc_7E850A:
    sta z:$01
    ldy z:$06
    xba
    lda a:.loword(ram_7F0000),y
    xba
    bit #$01
    beq @loc_7E851C
    xba
    eor #$FF
    inc a
    xba
@loc_7E851C:
    xba
    sta a:.loword(ram_7F0000),x
    lda a:.loword(ram_7F0001),y
    xba
    bit #$02
    beq @loc_7E852D
    xba
    eor #$FF
    inc a
    xba
@loc_7E852D:
    xba
    sta a:.loword(ram_7F0001),x
    lda a:.loword(ram_7F0002),y
    xba
    bit #$04
    beq @loc_7E853E
    xba
    eor #$FF
    inc a
    xba
@loc_7E853E:
    xba
    sta a:.loword(ram_7F0002),x
    ldy z:$08
    jsr Pic_FindOffset
    cmp #$00
    beq @loc_7E8560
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
@loc_7E8560:
    lda z:$01
    inc a
    cmp #$08
    bcc @loc_7E850A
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
; each with all signs. In: X = offset. Out: A = entries filled.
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
    lda a:.loword(ram_7F0000),y
    sta a:.loword(ram_7F0000),x
    rep #$20
    .a16
    lda a:.loword(ram_7F0001),y
    sta a:.loword(ram_7F0001),x
    jsr Pic_SpreadOffsetSigns
    sta z:$02
    lda z:$04
    clc
    adc #$0004
    sta z:$04
    tax
    ldy z:$06
    lda a:.loword(ram_7F0000),y
    sta a:.loword(ram_7F0001),x
    sep #$20
    .a8
    lda a:.loword(ram_7F0002),y
    sta a:.loword(ram_7F0000),x
    ldy z:$08
    jsr Pic_FindOffset
    cmp #$00
    beq @loc_7E85F7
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
    lda a:.loword(ram_7F0001),y
    sta a:.loword(ram_7F0000),x
    sep #$20
    .a8
    lda a:.loword(ram_7F0000),y
    sta a:.loword(ram_7F0002),x
    rep #$20
    .a16
    jsr Pic_SpreadOffsetSigns
    clc
    adc z:$02
    sta z:$02
    sep #$20
    .a8
@loc_7E85F7:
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

; Clears the colour lookup table (7F:8000, $8000 bytes).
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
@loc_7E864B:
    stx z:$05
    ldy z:$07
    lda f:$7E59E0,x
    sta a:.loword(ram_7F0000),y
    lda f:$7E59E2,x
    sta a:.loword(ram_7F0002),y
    tyx
    jsr Pic_SpreadOffsetRotations
    clc
    adc z:$03
    sta z:$03
    cmp #$8000
    bcs @loc_7E8679
    lda z:$05
    clc
    adc #$0003
    tax
    dec z:$01
    bne @loc_7E864B
    lda #$0000
@loc_7E8679:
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

; Packs the 232 palette colours into a buffer (7F:001C) and queues a CGRAM DMA of
; it to colours $0F-$F6.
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
@loc_7E86AF:
    phx
    phy
    jsr Pic_PackColour
    ply
    sta a:.loword(ram_7F0000),y
    iny
    iny
    pla
    clc
    adc #$0004
    tax
    dec z:$01
    bne @loc_7E86AF
    lda #$000A
    jsr Dma_AllocRequest
    lda a:.loword(picPackedPalette)
    sta a:.loword(ram_7F0002),x
    lda #$01D0
    sta a:.loword(ram_7F0005),x
    sep #$20
    .a8
    lda #$0F
    sta a:.loword(ram_7F000A),x
    lda #$7F
    sta a:.loword(ram_7F0004),x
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
; and stores its number in the lookup table. In: X = lookup index, Y = colour.
; Out: A = colour number.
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
    lda a:.loword(ram_7F0000),y
    sta z:$07
    lda a:.loword(ram_7F0001),y
    sta z:$08
    lda a:.loword(ram_7F0002),y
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
@loc_7E8721:
    lda a:.loword(ram_7F0000),y
    sec
    sbc z:$07
    bcs @loc_7E872C
    eor #$FF
    inc a
@loc_7E872C:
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
    lda a:.loword(ram_7F0001),y
    sec
    sbc z:$08
    bcs @loc_7E8753
    eor #$FF
    inc a
@loc_7E8753:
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
    lda a:.loword(ram_7F0002),y
    sec
    sbc z:$09
    bcs @loc_7E877D
    eor #$FF
    inc a
@loc_7E877D:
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
    bcs @loc_7E87A2
    sta z:$02
    lda z:$01
    sta z:$04
@loc_7E87A2:
    clc
    tya
    adc #$0004
    tay
    sep #$20
    .a8
    dec z:$01
    beq @loc_7E87B1
    jmp @loc_7E8721
@loc_7E87B1:
    lda #$F7
    sec
    sbc z:$04
    sta f:tileAnimEntries+TileAnimEntry::kind,x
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
    lda f:tileAnimEntries+TileAnimEntry::kind,x
    bne @loc_7E87DC
    jsr Pic_FindNearestColour
@loc_7E87DC:
    plp
    pld
    rts

; In: A = two signed bytes (low -> 7F:0020/21, high -> 7F:001E/1F), X -> 7F:0024,
; Y -> 7F:0026; clears 7F:0034 and allocates a 32-byte block into 7F:0032. Called with
; A = 0, X = $100, Y = $E0 (screen size) by both sequences; nothing else in the program
; reads these variables.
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
    beq @loc_7E87F9
    dec a:.loword(ram_7F0021)
@loc_7E87F9:
    xba
    sta a:.loword(ram_7F001E)
    stz a:.loword(ram_7F001F)
    and #$80
    beq @loc_7E8807
    dec a:.loword(ram_7F001F)
@loc_7E8807:
    stx a:.loword(ram_7F0024)
    sty a:.loword(ram_7F0022)
    stz a:.loword(ram_7F0026)
    stz a:.loword(ram_7F0034)
    ldx #$0020
    jsr Mem_Alloc
    stx a:.loword(ram_7F0030)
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
    beq @loc_7E8866
    sta z:$01
    sta z:$02
    lda #$60
@loc_7E8835:
    sta a:.loword(ram_7F0000),y
    iny
    iny
    dec z:$01
    bne @loc_7E8835
@loc_7E883E:
    inx
    lda f:$7E59F8,x
    beq @loc_7E8854
    cmp #$20
    bne @loc_7E884B
    lda #$60
@loc_7E884B:
    sta a:.loword(ram_7F0000),y
    iny
    iny
    inc z:$02
    bra @loc_7E883E
@loc_7E8854:
    inx
@loc_7E8855:
    lda z:$02
    cmp #$20
    bcs @loc_7E8869
    lda #$60
    sta a:.loword(ram_7F0000),y
    iny
    iny
    inc z:$02
    bra @loc_7E8855
@loc_7E8866:
    ldx #$0000
@loc_7E8869:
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
    sta a:.loword(ram_7F0002),x
    ldy z:$01
    sta a:.loword(ram_7F0000),y
    txa
    sta a:.loword(ram_7F0002),y
    sep #$20
    .a8
    lda #$7F
    sta a:.loword(ram_7F0004),x
    lda #$22
    sta a:.loword(ram_7F0001),x
    lda #$02
    sta a:.loword(ram_7F0000),x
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
    ldy a:.loword(ram_7F0002),x
    tyx
    jsr Dma_FreeRequest
    ply
    ldx a:.loword(ram_7F0000),y
    jsr Mem_Free
    plp
    pld
    rts

; Sets up the text crawl's raster effects: an HDMA of BG2VOFS from 7F:0056, three
; CGDATA gradients (7E:5C93/5CC7/5CFB) with their CGADD table (7E:5C75), TS
; (7E:5C64) and window (7E:5C53) tables, and window / colour math registers.
Crawl_StartHdma:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda #$78
    sta a:.loword(ram_7F0056)
    lda #$1F
    sta a:.loword(ram_7F0059)
    lda #$38
    sta a:.loword(ram_7F005C)
    lda #$01
    sta a:.loword(ram_7F005F)
    stz a:.loword(ram_7F0062)
    rep #$20
    .a16
    stz a:.loword(ram_7F0057)
    stz a:.loword(ram_7F005A)
    stz a:.loword(ram_7F005D)
    stz a:.loword(ram_7F0060)
    lda #$0005
    jsr Dma_AllocRequest
    stx a:.loword(ram_7F003A)
    lda #$0056
    sta a:.loword(ram_7F0002),x
    sep #$20
    .a8
    lda #$7F
    sta a:.loword(ram_7F0004),x
    lda #$10
    sta a:.loword(ram_7F0001),x
    lda #$02
    sta a:.loword(ram_7F0000),x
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
    stx a:.loword(ram_7F0040)
    rep #$20
    .a16
    lda #$5C75
    sta a:.loword(ram_7F0002),x
    sep #$20
    .a8
    lda #$7E
    sta a:.loword(ram_7F0004),x
    lda #$21
    sta a:.loword(ram_7F0001),x
    lda #$00
    sta a:.loword(ram_7F0000),x
    jsr Dma_Submit
    plp
    ldx #$0011
    phx
    lda #$7E
    pha
    ldy #$5C64
    phy
    jsr Mem_Alloc
    stx a:.loword(ram_7F0054)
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
    stx a:.loword(ram_7F003E)
    rep #$20
    .a16
    lda a:.loword(ram_7F0054)
    sta a:.loword(ram_7F0002),x
    sep #$20
    .a8
    lda #$7F
    sta a:.loword(ram_7F0004),x
    lda #$2D
    sta a:.loword(ram_7F0001),x
    lda #$00
    sta a:.loword(ram_7F0000),x
    jsr Dma_Submit
    ldx #$0011
    phx
    lda #$7E
    pha
    ldy #$5C53
    phy
    jsr Mem_Alloc
    stx a:.loword(ram_7F0052)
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
    stx a:.loword(ram_7F003C)
    rep #$20
    .a16
    lda a:.loword(ram_7F0052)
    sta a:.loword(ram_7F0002),x
    sep #$20
    .a8
    lda #$7F
    sta a:.loword(ram_7F0004),x
    lda #$27
    sta a:.loword(ram_7F0001),x
    lda #$00
    sta a:.loword(ram_7F0000),x
    jsr Dma_Submit
    lda #$26
    jsr Ppu_BeginWrite
    lda #$00
    sta a:.loword(ram_7F0002),x
    jsr Ppu_QueueWrite
    lda #$27
    jsr Ppu_BeginWrite
    lda #$FF
    sta a:.loword(ram_7F0002),x
    jsr Ppu_QueueWrite
    lda #$30
    jsr Ppu_BeginWrite
    lda #$02
    sta a:.loword(ram_7F0002),x
    jsr Ppu_QueueWrite
    lda #$31
    jsr Ppu_BeginWrite
    lda #$31
    sta a:.loword(ram_7F0002),x
    jsr Ppu_QueueWrite
    lda #$2E
    jsr Ppu_BeginWrite
    lda #$02
    sta a:.loword(ram_7F0002),x
    jsr Ppu_QueueWrite
    lda #$23
    jsr Ppu_BeginWrite
    lda #$30
    sta a:.loword(ram_7F0002),x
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
    sta a:.loword(ram_7F0002),x
    ldy z:$01
    sta a:.loword(ram_7F0000),y
    txa
    sta a:.loword(ram_7F0002),y
    sep #$20
    .a8
    lda #$7F
    sta a:.loword(ram_7F0004),x
    lda #$22
    sta a:.loword(ram_7F0001),x
    lda #$02
    sta a:.loword(ram_7F0000),x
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
    stx a:.loword(ram_7F0040)
    rep #$20
    .a16
    lda #$5D63
    sta a:.loword(ram_7F0002),x
    sep #$20
    .a8
    lda #$7E
    sta a:.loword(ram_7F0004),x
    lda #$21
    sta a:.loword(ram_7F0001),x
    lda #$00
    sta a:.loword(ram_7F0000),x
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
@loc_7E8B07:
    jsr Joy_GetTapStatus
    and #$40
    bne @loc_7E8B07
    plx
    jsr Task_WaitMessage
    plp
    pld
    rts

; Sets the colour of the crawl's three gradients and window table for one step:
; word +4 of each table from four tables at 7E:5DA0-5E1F. In: X = step * 2.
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
    ldx a:.loword(ram_7F0042)
    beq @loc_7E8B2A
    sta a:.loword(ram_7F0004),x
@loc_7E8B2A:
    ldx z:$01
    lda f:$7E5DE0,x
    ldx a:.loword(ram_7F0046)
    beq @loc_7E8B38
    sta a:.loword(ram_7F0004),x
@loc_7E8B38:
    ldx z:$01
    lda f:$7E5E20,x
    ldx a:.loword(ram_7F004A)
    beq @loc_7E8B46
    sta a:.loword(ram_7F0004),x
@loc_7E8B46:
    ldx z:$01
    lda f:$7E5E60,x
    ldx a:.loword(ram_7F004E)
    beq @loc_7E8B54
    sta a:.loword(ram_7F0004),x
@loc_7E8B54:
    ldx z:$01
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; The same for the captions (word +7 of each table). In: X = step * 2.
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
    ldx a:.loword(ram_7F0042)
    beq @loc_7E8B72
    sta a:.loword(ram_7F0007),x
@loc_7E8B72:
    ldx z:$01
    lda f:$7E5DE0,x
    ldx a:.loword(ram_7F0046)
    beq @loc_7E8B80
    sta a:.loword(ram_7F0007),x
@loc_7E8B80:
    ldx z:$01
    lda f:$7E5E20,x
    ldx a:.loword(ram_7F004A)
    beq @loc_7E8B8E
    sta a:.loword(ram_7F0007),x
@loc_7E8B8E:
    ldx z:$01
    lda f:$7E5E60,x
    ldx a:.loword(ram_7F004E)
    beq @loc_7E8B9C
    sta a:.loword(ram_7F0007),x
@loc_7E8B9C:
    ldx z:$01
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Scrolls the crawl by one text line: BG2 scroll steps of 8 pixels with frame waits,
; fading the bottom gradient in and out (Crawl_SetColourStep); special handling at
; lines $26-$2B (last line) and a closing line from string $19E/$1A0.
; In: X = tilemap buffer.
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
    lda a:.loword(ram_7F0063)
    inc a
    sta a:.loword(ram_7F0063)
    cmp #$26
    bcc @loc_7E8BD8
    cmp #$2B
    bcc @loc_7E8BF4
    bne @loc_7E8BD8
    jmp @loc_7E8C42
@loc_7E8BC8:
    sep #$20
    ldx a:.loword(ram_7F0052)
    lda #$FF
    sta a:.loword(ram_7F0003),x
    ldx a:.loword(ram_7F0054)
    stz a:.loword(ram_7F0003),x
@loc_7E8BD8:
    rep #$20
    .a16
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    lda #$FFF8
    sta a:.loword(ram_7F005D)
@loc_7E8BE6:
    ldx #$0008
    jsr Title_WaitFramesWhilePaused
    inc a:.loword(ram_7F005D)
    bne @loc_7E8BE6
    jmp @loc_7E8C9D
@loc_7E8BF4:
    rep #$20
    ldx a:.loword(ram_7F0046)
    lda a:.loword(ram_7F0004),x
    cmp f:$7E5E1E
    beq @loc_7E8BC8
    lda z:$03
    clc
    adc #$0080
    tay
    ldx #$01A0
    jsr Title_DrawTextLine
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    lda #$FFF8
    sta a:.loword(ram_7F005D)
    lda #$0020
    sta z:$01
    stz z:$05
@loc_7E8C22:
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
    bne @loc_7E8C3C
    inc a:.loword(ram_7F005D)
@loc_7E8C3C:
    dec z:$01
    bne @loc_7E8C22
    bra @loc_7E8C9D
@loc_7E8C42:
    ldx a:.loword(ram_7F0052)
    stz a:.loword(ram_7F0003),x
    ldx a:.loword(ram_7F0054)
    .a8
    lda #$02
    sta a:.loword(ram_7F0003),x
    rep #$20
    .a16
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    lda #$FFF8
    sta a:.loword(ram_7F005D)
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    lda #$FFF8
    sta a:.loword(ram_7F005D)
    lda #$0020
    sta z:$01
    asl a
    sta z:$05
@loc_7E8C72:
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
    bne @loc_7E8C8C
    inc a:.loword(ram_7F005D)
@loc_7E8C8C:
    dec z:$01
    bne @loc_7E8C72
    lda z:$03
    clc
    adc #$0080
    tay
    ldx #$019E
    jsr Title_DrawTextLine
@loc_7E8C9D:
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Stops the crawl's HDMA channels and resets the window and colour math registers.
Crawl_StopHdma:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    ldx a:.loword(ram_7F003A)
    jsr Dma_FreeRequest
    ldx #$004A
    jsr Title_StopHdmaTable
    ldx #$0046
    jsr Title_StopHdmaTable
    ldx #$0042
    jsr Title_StopHdmaTable
    ldx a:.loword(ram_7F0040)
    jsr Dma_FreeRequest
    ldx a:.loword(ram_7F003E)
    jsr Dma_FreeRequest
    ldx a:.loword(ram_7F003C)
    jsr Dma_FreeRequest
    lda #$26
    jsr Ppu_BeginWrite
    lda #$00
    sta a:.loword(ram_7F0002),x
    jsr Ppu_QueueWrite
    lda #$30
    jsr Ppu_BeginWrite
    lda #$30
    sta a:.loword(ram_7F0002),x
    jsr Ppu_QueueWrite
    lda #$31
    jsr Ppu_BeginWrite
    lda #$00
    sta a:.loword(ram_7F0002),x
    jsr Ppu_QueueWrite
    lda #$2E
    jsr Ppu_BeginWrite
    lda #$00
    sta a:.loword(ram_7F0002),x
    jsr Ppu_QueueWrite
    lda #$23
    jsr Ppu_BeginWrite
    lda #$00
    sta a:.loword(ram_7F0002),x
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
    stz a:.loword(ram_7F0063)
    jsr Task_GetParentId
    sta z:$01
    jsr Msg_Alloc
    lda #$01
    sta a:.loword(ram_7F0003),x
    lda z:$01
    jsr Msg_Send
    jsr Msg_Receive
    rep #$20
    .a16
    lda a:.loword(ram_7F0004),x
    sta z:$02
    jsr Msg_Free
    jsr Crawl_StartHdma
    ldx #$0000
    stx z:$04
@loc_7E8D51:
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
    bne @loc_7E8D51
    ldx z:$02
    jsr Tmap_Upload
    jsr Crawl_StopHdma
    jsr Msg_Alloc
    lda #$0002
    sta a:.loword(ram_7F0003),x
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
    ldx a:.loword(ram_7F0040)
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
    sta a:.loword(ram_7F0003),x
    lda z:$01
    jsr Msg_Send
    jsr Msg_Receive
    rep #$20
    .a16
    lda a:.loword(ram_7F0004),x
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
@loc_7E8E0F:
    ldy z:$04
    jsr Title_DrawTextLine
    cpx #$0000
    beq @loc_7E8E66
    stx z:$08
    ldx z:$02
    jsr Tmap_Upload
    lda #$1F
    sta z:$06
@loc_7E8E24:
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
    bne @loc_7E8E24
    ldx #$00F0
    jsr Title_WaitFramesWhilePaused
    lda #$1F
    sta z:$06
@loc_7E8E49:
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
    bne @loc_7E8E49
    ldx z:$08
    bne @loc_7E8E0F
@loc_7E8E66:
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
    sta a:.loword(ram_7F0003),x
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

; Draws the 50 Hz warning: three text lines from string $215 on into rows 30, 34
; and 38 of a tilemap buffer. In: X = buffer.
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

; Draws or clears the pause marker: string $1A2 (A nonzero) or the blank line $19E
; into row 30 of a tilemap buffer. In: A = shown, X = buffer.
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
    bne @loc_7E8EFB
    ldx #$019E
@loc_7E8EFB:
    clc
    tya
    adc #$03C0
    tay
    jsr Title_DrawTextLine
    plb
    plp
    pld
    rts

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
    stx a:.loword(ram_7F006A)
    stz a:.loword(dmaQueuedCount)
    plb
    plp
    pld
    rts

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
    ldx a:.loword(ram_7F006A)
    jsr Mem_Free
    plb
    plp
    pld
    rts

; Allocates a DMA group: the first free byte of the 32-byte table at 7F:0068.
; Out: A = group number. Unreferenced.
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
@loc_7E8F76:
    lda a:.loword(ram_7F0000),x
    beq @loc_7E8F7E
    dey
    bne @loc_7E8F76
@loc_7E8F7E:
    tya
    beq @loc_7E8F84
    inc a:.loword(ram_7F0000),x
@loc_7E8F84:
    sec
    sbc #$20
    eor #$FF
    inc a
    inc a
    plb
    plp
    pld
    rts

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
@loc_7E8F9D:
    lda a:.loword(ram_7F0071),x
    beq @loc_7E8FAF
    dex
    bne @loc_7E8F9D
    ldx z:$01
    stz a:.loword(ram_7F000F),x
    ldx #$0000
    bra @loc_7E8FC2
@loc_7E8FAF:
    phx
    jsr Task_GetCurrentId
    plx
    sta a:.loword(ram_7F0071),x
    txa
    dec a
    jsr Util_BitMask
    txa
    ldx z:$01
    sta a:.loword(ram_7F0009),x
@loc_7E8FC2:
    pla
    pla
    plp
    pld
    rts
