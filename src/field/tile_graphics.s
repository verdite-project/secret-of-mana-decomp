; field/tile_graphics.s
; C1:F403-C1:F828  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Map_LoadTileGraphics

; Loads the graphics of the current map: animated tiles, BG palettes, BG3, object
; tiles, then the tile graphics list. In: mapHeaderArg / mapHeaderByte1 = map header bytes 0 / 1. RTL.
Map_LoadTileGraphics:
    jsr TileGfx_LoadAnimatedTiles
    jsr Map_LoadBgPalettes
    jsr Map_InitBg3
    jsr Obj_LoadMirroredTiles
    jsr TileGfx_LoadList
    rtl

; Loads the map's tile graphics list to VRAM from word 0: list = Map_TileGraphicsLists+14 [2 * (mapHeaderArg
; & $3F)] in bank $CC, its length = the next entry - this one; 3 bytes per run, each through TileGfx_LoadRun
; (VMAIN = $80, DMAP7 = $1801 set here). RTS.
TileGfx_LoadList:
    sep #$30
    .a8
    .i8
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    lda #$CC
    sta z:tileGfxListPtr+2
    lda z:mapHeaderArg
    and #$3F
    asl a
    tax
    rep #$20
    .a16
    lda f:Map_TileGraphicsLists+14,x
    sta z:tileGfxListPtr
    lda f:Map_TileGraphicsLists+16,x
    sec
    sbc z:tileGfxListPtr
    sta z:tileGfxListEnd
    lda #$0000
    ldy #$00
    sta a:VMADDL
    lda #DMAP_2REGS | (<VMDATAL << 8)
    sta a:DMAP7
@nextRun:
    rep #$30
    .i16
    lda [tileGfxListPtr],y
    iny
    iny
    phy
    jsr TileGfx_LoadRun
    rep #$30
    ply
    iny
    cpy z:tileGfxListEnd
    bcc @nextRun
    rts

; Loads one run of tiles at the current VRAM address. In: A (16-bit) = run word: bits 13-15 kind, bits 0-12
; first tile; [tileGfxListPtr],y = tile count - 1 (byte). Kinds ($00-$7F) 2bpp: 16 bytes a tile from base
; entry 0 of Map_TileGraphicsLists, planes 2/3 filled with $FF when bit 14 / 13; ($80-$BF) 3bpp: 24 bytes,
; plane 3 filled per bit 13, base entry 1; ($C0-$DF) 4bpp, 32 bytes, base entry 2, and ($E0-$FF) 8bpp,
; 64 bytes, base entry 3: one DMA on channel 7, split in two when it crosses a bank. Y clobbered. RTS.
TileGfx_LoadRun:
    pha
    sep #$20
    .a8
    lda [tileGfxListPtr],y
    stz z:tileGfxTilesLeft+1
    inc a
    sta z:tileGfxTilesLeft
    bne @haveCount
    inc z:tileGfxTilesLeft+1
@haveCount:
    stz z:tileGfxSource
    xba
    and #$E0
    .i16
    ldx #$0000
    cmp #$80
    bcs @kind80Up
    pha
    and #$40
    beq @storeFillLow
    lda #$FF
@storeFillLow:
    sta z:tileGfxPlaneFill
    pla
    and #$20
    beq @storeFillHigh
    lda #$FF
@storeFillHigh:
    sta z:tileGfxPlaneFill+1
    bra @haveKind
@kind80Up:
    cmp #$C0
    bcs @kindC0Up
    and #$20
    beq @storeFill3bpp
    lda #$FF
@storeFill3bpp:
    sta z:tileGfxPlaneFill
    ldx #$0003
    bra @haveKind
@kindC0Up:
    bne @kindE0
    ldx #$0006
    bra @haveKind
@kindE0:
    ldx #$0009
@haveKind:
    rep #$20
    .a16
    pla
    and #$1FFF
    cpx #$0009
    bne @testDmaKind6
    stz z:tileGfxSource-1
    lsr a
    ror z:tileGfxSource-1
    lsr a
    ror z:tileGfxSource-1
    sta z:tileGfxSource+1
    lda z:tileGfxTilesLeft
    asl a
@dmaRun:
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:DASL7
    lda f:Map_TileGraphicsLists,x
    clc
    adc z:tileGfxSource
    sta a:A1TL7
    sep #$20
    .a8
    lda f:Map_TileGraphicsLists+2,x
    ora #$C0
    adc z:tileGfxSource+2
    sta a:A1B7
    rep #$20
    .a16
    lda a:A1TL7
    clc
    adc a:DASL7
    bcc @startDma
    beq @startDma
    pha
    sep #$20
    .a8
    lda a:A1B7
    pha
    rep #$20
    .a16
    lda a:A1TL7
    eor #$FFFF
    inc a
    sta a:DASL7
    sep #$20
    .a8
    lda #DMA_CH7
    sta a:MDMAEN
    pla
    inc a
    sta a:A1B7
    rep #$20
    .a16
    pla
    sta a:DASL7
@startDma:
    sep #$20
    .a8
    lda #DMA_CH7
    sta a:MDMAEN
    rts
@testDmaKind6:
    cpx #$0006
    bne @testKind2bpp
    stz z:tileGfxSource-1
    lsr a
    ror z:tileGfxSource-1
    lsr a
    ror z:tileGfxSource-1
    lsr a
    ror z:tileGfxSource-1
    sta z:tileGfxSource+1
    lda z:tileGfxTilesLeft
    bra @dmaRun
@testKind2bpp:
    cpx #$0000
    bne @kind3bpp
    asl a
    asl a
    asl a
    asl a
    php
    clc
    adc f:Map_TileGraphicsLists,x
    stz z:tileGfxSource
    tay
    plp
    sep #$20
    lda f:Map_TileGraphicsLists+2,x
    ora #$C0
    adc #$00
    sta z:tileGfxSource+2
    rep #$30
    .a16
@tile2bppLoop:
    ldx #$0008
@planes01Loop2bpp:
    lda [tileGfxSource],y
    sta a:VMDATAL
    iny
    bne @secondByte2bpp
    inc z:tileGfxSource+2
@secondByte2bpp:
    iny
    bne @countWord2bpp
    inc z:tileGfxSource+2
@countWord2bpp:
    dex
    bne @planes01Loop2bpp
    ldx #$0008
    lda z:tileGfxPlaneFill
@fillPlanes23Loop:
    sta a:VMDATAL
    dex
    bne @fillPlanes23Loop
    dec z:tileGfxTilesLeft
    bne @tile2bppLoop
    rts
@kind3bpp:
    asl a
    asl a
    asl a
    sta z:tileGfxSource
    asl a
    pha
    sep #$20
    .a8
    lda #$00
    adc #$00
    sta z:tileGfxSource+2
    rep #$20
    .a16
    pla
    clc
    adc z:tileGfxSource
    bcc @addListBase
    inc z:tileGfxSource+2
    clc
@addListBase:
    adc f:Map_TileGraphicsLists,x
    stz z:tileGfxSource
    tay
    sep #$20
    .a8
    lda f:Map_TileGraphicsLists+2,x
    ora #$C0
    adc z:tileGfxSource+2
    sta z:tileGfxSource+2
    rep #$30
    .a16
@tile3bppLoop:
    ldx #$0008
@planes01Loop3bpp:
    lda [tileGfxSource],y
    sta a:VMDATAL
    iny
    bne @secondByte3bpp
    inc z:tileGfxSource+2
@secondByte3bpp:
    iny
    bne @countWord3bpp
    inc z:tileGfxSource+2
@countWord3bpp:
    dex
    bne @planes01Loop3bpp
    ldx #$0008
    sep #$20
    .a8
    lda z:tileGfxPlaneFill
    xba
@plane2Loop:
    sep #$20
    lda [tileGfxSource],y
    rep #$20
    .a16
    sta a:VMDATAL
    iny
    bne @countPlane2Byte
    inc z:tileGfxSource+2
@countPlane2Byte:
    dex
    bne @plane2Loop
    dec z:tileGfxTilesLeft
    bne @tile3bppLoop
    rts

; Loads the map's 8 animated tile pages to VRAM $3600 + page * $40 words: page n is $80 bytes from
; DC:8000 + (TileAnim_Entries[2 * TileAnim_Sets[mapHeaderArg] + n] & $3F) * $200 (DMA channel 7). The index
; is the whole header byte, flag bits 6-7 included (TileAnim_Setup masks it with $3F). RTS.
TileGfx_LoadAnimatedTiles:
    sep #$30
    .a8
    .i8
    ldx z:mapHeaderArg
    lda f:TileAnim_Sets,x
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    tax
    sep #$20
    .a8
    lda #$00
    sta z:animTilePage
@nextPage:
    lda f:TileAnim_Entries,x
    and #$3F
    asl a
    ora #$80
    xba
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    lda #$DC
    sta a:A1B7
    lda #$00
    rep #$20
    .a16
    sta a:A1TL7
    lda #DMAP_2REGS | (<VMDATAL << 8)
    sta a:DMAP7
    lda #$0080
    sta a:DASL7
    lda z:animTilePage
    and #$0007
    xba
    lsr a
    lsr a
    clc
    adc #$3600
    ora #$0000
    sta a:VMADDL
    sep #$20
    .a8
    lda #DMA_CH7
    sta a:MDMAEN
    inx
    inc z:animTilePage
    lda z:animTilePage
    cmp #$08
    bcc @nextPage
    rts

; Loads the map's BG palettes into bgPaletteShadow: row 0 cleared, rows 1-7 colours 1-15 from CC:8000 +
; (mapHeaderByte1 & $7F) * 210. Then with mapChangeFlags bit 0 row 0 colours 1-15 come from
; Pal_Bg3ExtraColours; otherwise, when lastDoor is non-zero, row 0 colours 2-3 from Pal_HudColours. RTS.
Map_LoadBgPalettes:
    sep #$30
    .a8
    .i8
    lda z:mapHeaderByte1
    and #$7F
    sta a:WRMPYA
    lda #$D2
    sta a:WRMPYB
    rep #$20
    .a16
    lda #$0000
    tax
@clearRow0:
    sta a:bgPaletteShadow,x
    inx
    inx
    cpx #$20
    bcc @clearRow0
    rep #$10
    .i16
    ldy #$0022
    lda #$000F
    sta z:rowColoursLeft
    ldx a:RDMPYL
@copyColor:
    lda f:Pal_Maps-24*210,x
    sta a:bgPaletteShadow,y
    inx
    inx
    iny
    iny
    dec z:rowColoursLeft
    bne @copyColor
    lda #$000F
    sta z:rowColoursLeft
    iny
    iny
    cpy #$0100
    bcc @copyColor
    lda z:mapChangeFlags
    lsr a
    bcc @testDoor
    ldx #$001E
@copyFlagRow0:
    lda f:Pal_Bg3ExtraColours,x
    sta a:bgPaletteShadow,x
    dex
    dex
    bne @copyFlagRow0
    rts
@testDoor:
    lda a:lastDoor
    beq @done
    ldx #$0002
@copyDoorColors:
    lda f:Pal_HudColours,x
    sta a:bgPaletteShadow+4,x
    dex
    dex
    bpl @copyDoorColors
    rts
@done:
    rts

; Sets up BG3: clears its tilemap ($800 words at VRAM $5800, fixed-source DMA of vramFillValue), loads its
; tiles (Bg3_LoadTiles), and with mapChangeFlags bit 0 also Gfx_Bg3ExtraTiles ($800 bytes) to VRAM $4900. RTS.
Map_InitBg3:
    sep #$30
    .a8
    .i8
    rep #$20
    .a16
    lda #$0000
    sta z:vramFillValue
    lda #$0000
    sta a:A1TL7
    ldx #$00
    stx a:A1B7
    lda #DMAP_2REGS|DMAP_FIXED | (<VMDATAL << 8)
    sta a:DMAP7
    lda #$1000
    sta a:DASL7
    ldx #VMAIN_INCREMENT_HIGH
    stx a:VMAIN
    lda #$5800
    sta a:VMADDL
    ldx #DMA_CH7
    stx a:MDMAEN
    jsr Bg3_LoadTiles
    sep #$20
    .a8
    lda z:mapChangeFlags
    lsr a
    bcs @loadExtraTiles
    rts
@loadExtraTiles:
    sep #$10
    rep #$20
    .a16
    lda #.loword(Gfx_Bg3ExtraTiles)
    sta a:A1TL7
    lda #DMAP_2REGS | (<VMDATAL << 8)
    sta a:DMAP7
    lda #$0800
    sta a:DASL7
    ldx #^Gfx_Bg3ExtraTiles
    stx a:A1B7
    ldx #VMAIN_INCREMENT_HIGH
    stx a:VMAIN
    lda #$4900
    sta a:VMADDL
    ldx #DMA_CH7
    stx a:MDMAEN
    rts

; Loads 10 one-plane tiles from Gfx_MirroredObjectTiles to VRAM $6000 + n * $10 as 4bpp (the other planes
; zero), each with an upside-down copy (rows reversed) $100 words higher. RTS.
Obj_LoadMirroredTiles:
    sep #$30
    .a8
    .i8
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    rep #$20
    .a16
    lda #$6000
    sta z:mirroredTileVram
    sep #$10
    ldx #$00
    txy
@nextTile:
    lda z:mirroredTileVram
    sta a:VMADDL
    ldy #$08
@copyRow:
    lda f:Gfx_MirroredObjectTiles,x
    and #$00FF
    sta a:VMDATAL
    inx
    dey
    bne @copyRow
    dex
    ldy #$08
@clearUpper:
    stz a:VMDATAL
    dey
    bne @clearUpper
    lda z:mirroredTileVram
    clc
    adc #$0100
    sta a:VMADDL
    ldy #$08
@copyMirroredRow:
    lda f:Gfx_MirroredObjectTiles,x
    and #$00FF
    sta a:VMDATAL
    dex
    dey
    bne @copyMirroredRow
    ldy #$08
@clearMirroredUpper:
    stz a:VMDATAL
    dey
    bne @clearMirroredUpper
    txa
    clc
    adc #$0009
    tax
    lda z:mirroredTileVram
    clc
    adc #$0010
    sta z:mirroredTileVram
    cpx #$50
    bcc @nextTile
    rts

; Loads the BG3 tiles: first clears $40 words at VRAM $4000 (re-running channel 7 as Map_InitBg3 left it:
; fixed source, so it must run right after that clear), then Gfx_Bg3Tiles ($300 bytes) from $4040, then expands
; 8 blocks of 16 bytes of Gfx_Bg3ShiftTiles through bg3ShiftedTiles+16 (7F:FF10) with Bg3_ExpandShiftedTiles;
; DB = $7F during that. RTS.
Bg3_LoadTiles:
    sep #$10
    .i8
    rep #$20
    .a16
    lda #$0080
    sta a:DASL7
    lda #$4000
    sta a:VMADDL
    ldx #DMA_CH7
    stx a:MDMAEN
    lda #.loword(Gfx_Bg3Tiles)
    sta a:A1TL7
    lda #DMAP_2REGS | (<VMDATAL << 8)
    sta a:DMAP7
    ldx #^Gfx_Bg3Tiles
    stx a:A1B7
    ldx #VMAIN_INCREMENT_HIGH
    stx a:VMAIN
    lda #$0300
    sta a:DASL7
    ldx #DMA_CH7
    stx a:MDMAEN
    lda #$FF00
    sta a:A1TL7
    ldx #$7F
    stx a:A1B7
    phb
    phx
    plb
    ldy #$08
    sty z:bg3BlocksLeft
    ldx #$00
@nextBlock:
    rep #$20
    ldy #$00
@copyWord:
    lda f:Gfx_Bg3ShiftTiles,x
    sta a:.loword(bg3ShiftedTiles+16),y
    inx
    inx
    iny
    iny
    cpy #$10
    bcc @copyWord
    phx
    jsr Bg3_ExpandShiftedTiles
    plx
    dec z:bg3BlocksLeft
    bne @nextBlock
    plb
    rts

; Expands one 16-byte BG3 block (at bg3ShiftedTiles+$10) into 9 blocks and DMAs them ($90 bytes from 7F:FF00)
; to VRAM at the current address: a copy shifted left by one bit (bit 0 kept) at +$00, the source
; at +$10, then 7 blocks each shifted right (arithmetic) one more bit at +$20..+$80. Needs DB = $7F and channel 7 as Bg3_LoadTiles
; leaves it (bank $7F, high byte $FF, VRAM target). RTS.
Bg3_ExpandShiftedTiles:
    sep #$20
    .a8
    .i8
    ldx #$10
    ldy #$00
    jsr Gfx_ShiftBytesLeftKeepBit0
    ldx #$10
    ldy #$20
    jsr Gfx_ShiftBytesRightSigned
    jsr Gfx_ShiftBytesRightSigned
    jsr Gfx_ShiftBytesRightSigned
    jsr Gfx_ShiftBytesRightSigned
    jsr Gfx_ShiftBytesRightSigned
    jsr Gfx_ShiftBytesRightSigned
    jsr Gfx_ShiftBytesRightSigned
    lda #$00
    sta f:A1TL7
    lda #$90
    sta f:DASL7
    lda #DMA_CH7
    sta f:MDMAEN
    rts

; Shifts bytes left by one bit, keeping bit 0 (bit 7 is lost: (b << 1) | (b & 1)), from
; bg3ShiftedTiles+X to bg3ShiftedTiles+Y, until Y reaches a multiple of 16. In: X = source offset, Y = destination offset, DB = $7F, 8-bit A/index. RTS.
Gfx_ShiftBytesLeftKeepBit0:
    lda a:.loword(bg3ShiftedTiles),x
    sta z:shiftBit0Copy
    lsr z:shiftBit0Copy
    rol a
    sta a:.loword(bg3ShiftedTiles),y
    inx
    iny
    tya
    .a8
    and #$0F
    bne Gfx_ShiftBytesLeftKeepBit0
    rts

; Shifts bytes right by one bit, keeping the sign, from bg3ShiftedTiles+X to bg3ShiftedTiles+Y, until Y reaches a
; multiple of 16. In: X, Y, DB = $7F, 8-bit A/index. Out: X/Y advanced (repeated calls chain the blocks). RTS.
Gfx_ShiftBytesRightSigned:
    lda a:.loword(bg3ShiftedTiles),x
    .a8
    cmp #$80
    ror a
    sta a:.loword(bg3ShiftedTiles),y
    inx
    iny
    tya
    and #$0F
    bne Gfx_ShiftBytesRightSigned
    rts
