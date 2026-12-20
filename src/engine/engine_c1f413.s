; engine/engine_c1f413.s
; C1:F413-C2:0000  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export TileGfx_LoadList, TileGfx_LoadAnimatedTiles, Map_LoadBgPalettes, Map_InitBg3
.export Obj_LoadMirroredTiles, World_LoadGraphics, World_LoadPaletteFar, Party_WrapX
.export Map_SetBgRegistersFar, WorldMap_UploadCompassTiles, World_BuildOam, Screen_RestoreAfterMenu

; Loads the map's tile graphics list to VRAM from word 0: list = Map_TileGraphicsLists+14 [2 * (mapHeaderArg
; & $3F)] in bank $CC, its length = the next entry - this one; 3 bytes per run, each through TileGfx_LoadRun
; (VMAIN = $80, DMAP7 = $1801 set here). RTS.
TileGfx_LoadList:
    sep #$30
    .a8
    .i8
    lda #$80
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
    lda #$1801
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
    lda #$80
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
    lda #$80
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
; DC:8000 + (TileAnim_Entries[2 * TileAnim_Sets[mapHeaderArg] + n] & $3F) * $200 (DMA channel 7). RTS.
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
    lda #$80
    sta a:VMAIN
    lda #$DC
    sta a:A1B7
    lda #$00
    rep #$20
    .a16
    sta a:A1TL7
    lda #$1801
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
    lda #$80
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
    lda f:MapPieces_Data_CC+29696,x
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
    lda #$1809
    sta a:DMAP7
    lda #$1000
    sta a:DASL7
    ldx #$80
    stx a:VMAIN
    lda #$5800
    sta a:VMADDL
    ldx #$80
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
    lda #$1801
    sta a:DMAP7
    lda #$0800
    sta a:DASL7
    ldx #^Gfx_Bg3ExtraTiles
    stx a:A1B7
    ldx #$80
    stx a:VMAIN
    lda #$4900
    sta a:VMADDL
    ldx #$80
    stx a:MDMAEN
    rts

; Loads 10 one-plane tiles from Gfx_MirroredObjectTiles to VRAM $6000 + n * $10 as 4bpp (the other planes
; zero), each with an upside-down copy (rows reversed) $100 words higher. RTS.
Obj_LoadMirroredTiles:
    sep #$30
    .a8
    .i8
    lda #$80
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
; 8 blocks of 16 bytes of Gfx_Bg3ShiftTiles through stampTable+16 (7F:FF10) with Bg3_ExpandShiftedTiles;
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
    ldx #$80
    stx a:MDMAEN
    lda #.loword(Gfx_Bg3Tiles)
    sta a:A1TL7
    lda #$1801
    sta a:DMAP7
    ldx #^Gfx_Bg3Tiles
    stx a:A1B7
    ldx #$80
    stx a:VMAIN
    lda #$0300
    sta a:DASL7
    ldx #$80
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
    sta a:.loword(stampTable+16),y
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

; Expands one 16-byte BG3 block (at stampTable+$10) into 9 blocks and DMAs them ($90 bytes from stampTable)
; to VRAM at the current address: a copy rotated left by one bit at +$00, the source at +$10, then 7 blocks
; each shifted right (arithmetic) one more bit at +$20..+$80. Needs DB = $7F and channel 7 as Bg3_LoadTiles
; leaves it (bank $7F, high byte $FF, VRAM target). RTS.
Bg3_ExpandShiftedTiles:
    sep #$20
    .a8
    .i8
    ldx #$10
    ldy #$00
    jsr Gfx_RotateBytesLeft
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
    lda #$80
    sta f:MDMAEN
    rts

; Rotates bytes left by one bit (bit 7 into bit 0) from stampTable+X to stampTable+Y, until Y reaches a
; multiple of 16. In: X = source offset, Y = destination offset, DB = $7F, 8-bit A/index. RTS.
Gfx_RotateBytesLeft:
    lda a:.loword(stampTable),x
    sta z:rotatedByte
    lsr z:rotatedByte
    rol a
    sta a:.loword(stampTable),y
    inx
    iny
    tya
    .a8
    and #$0F
    bne Gfx_RotateBytesLeft
    rts

; Shifts bytes right by one bit, keeping the sign, from stampTable+X to stampTable+Y, until Y reaches a
; multiple of 16. In: X, Y, DB = $7F, 8-bit A/index. Out: X/Y advanced (repeated calls chain the blocks). RTS.
Gfx_ShiftBytesRightSigned:
    lda a:.loword(stampTable),x
    .a8
    cmp #$80
    ror a
    sta a:.loword(stampTable),y
    inx
    iny
    tya
    and #$0F
    bne Gfx_ShiftBytesRightSigned
    rts

; Loads the world-map graphics: Mode 7 tiles (World_ExpandMode7Tiles, which also reads VRAM back), sprite
; tiles, palette, World_LoadMarkerGraphics, uploads the palettes (Palette_Upload) and loads the BG tiles and
; fills (World_LoadTiles). RTL.
World_LoadGraphics:
    jsr World_ExpandMode7Tiles
    jsr World_LoadSpriteTiles
    jsr World_LoadPalette
    jsl World_LoadMarkerGraphics
    jsr Palette_Upload
    jsr World_LoadTiles
    rtl

; Writes the 256 Mode 7 tiles to VRAM high bytes from word 0: 2 pixels per byte of C6:0000-C6:1FFF (low
; nibble first), each ORed with its tile's colour base from WorldMap_TileHighNibbles (unpacked first into a
; 256-byte table in bgPaletteShadow, used as scratch). Tail-jumps to World_ReadBackVram.
World_ExpandMode7Tiles:
    sep #$30
    .a8
    .i8
    ldx #$00
    txy
@buildNibbleTable:
    lda f:WorldMap_TileHighNibbles,x
    pha
    asl a
    asl a
    asl a
    asl a
    sta a:bgPaletteShadow,y
    iny
    pla
    and #$F0
    sta a:bgPaletteShadow,y
    inx
    iny
    bne @buildNibbleTable
    lda a:bgPaletteShadow
    sta z:m7TileColourBase
    lda #$00
    tay
    sta z:m7TileIndex
    sta z:m7PixelSource
    sta z:m7PixelSource+1
    sta a:VMADDL
    sta a:VMADDH
    lda #$C6
    sta z:m7PixelSource+2
    lda #$80
    sta a:VMAIN
    ldx #$20
@pixelLoop:
    lda [m7PixelSource],y
    pha
    and #$0F
    ora z:m7TileColourBase
    sta a:VMDATAH
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:m7TileColourBase
    sta a:VMDATAH
    dex
    bne @nextPixel
    inc z:m7TileIndex
    ldx z:m7TileIndex
    lda a:bgPaletteShadow,x
    sta z:m7TileColourBase
    ldx #$20
@nextPixel:
    iny
    bne @pixelLoop
    inc z:m7PixelSource+1
    lda z:m7PixelSource+1
    cmp #$20
    bcc @pixelLoop
    jmp World_ReadBackVram

; Loads the world-map sprite tiles: OBSEL = 3; when drawnX2 is non-zero and flightMode's low nibble is 0
; it tail-jumps to World_LoadPartySpriteTiles, otherwise one DMA set up from World_SpriteDmaParams (7 bytes
; into channel 7) to VRAM $6000. RTS.
World_LoadSpriteTiles:
    sep #$30
    .a8
    .i8
    lda #$03
    sta a:OBSEL
    lda z:drawnX2
    beq @loadFixed
    lda z:flightMode
    and #$0F
    bne @loadFixed
    jmp World_LoadPartySpriteTiles
@loadFixed:
    lda #$80
    sta a:VMAIN
    lda #$00
    sta a:VMADDL
    lda #$60
    sta a:VMADDH
    ldx #$00
@copyDmaParams:
    lda f:World_SpriteDmaParams,x
    sta a:DMAP7,x
    inx
    cpx #$07
    bcc @copyDmaParams
    lda #$80
    sta a:MDMAEN
    rts

World_SpriteDmaParams:
    ; DMA parameters: mode, B bus register, source, size
    .byte $01, $18, $00, $30, $C6, $00, $10

; Far entry of World_LoadPalette.
World_LoadPaletteFar:
    jsr World_LoadPalette
    rtl

; Loads the world-map palette: 15 colours a row for rows 0-14 from Pal_World (Pal_WorldAlt when
; screenEffects bit 6) into bgPaletteShadow, the same with the low 5 bits (red) cleared into bgPaletteCopy;
; colour 0 = 0. Clears frameCounter bits 6-8; with drawnX2 set and flightMode low nibble 0 also
; World_LoadPartyPalettes. Does not upload (Palette_Upload does). DB = $7E inside. RTS.
World_LoadPalette:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$000F
    sta z:rowColoursLeft
    ldx #.loword(Pal_World)
    bit z:screenEffects
    bvc @haveSource
    ldx #.loword(Pal_WorldAlt)
@haveSource:
    ldy #$0002
    stz a:bgPaletteShadow
    stz a:.loword(bgPaletteCopy)
@copyColor:
    lda f:$C60000,x
    sta a:bgPaletteShadow,y
    and #$FFE0
    sta a:.loword(bgPaletteCopy),y
    iny
    iny
    dec z:rowColoursLeft
    bne @nextColor
    iny
    iny
    lda #$000F
    sta z:rowColoursLeft
@nextColor:
    inx
    inx
    cpy #$01E0
    bcc @copyColor
    sep #$20
    .a8
    lda #$01
    trb z:frameCounter+1
    lda #$C0
    trb z:frameCounter
    plb
    lda z:drawnX2
    beq @done
    lda z:flightMode
    and #$0F
    bne @done
    jsr World_LoadPartyPalettes
@done:
    rts

; Uploads bgPaletteShadow and spritePaletteShadow (512 bytes) to CGRAM with DMA.
Palette_Upload:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx #$00
    stx a:CGADD
    lda #$0600
    sta a:A1TL7
    lda #$2200
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #$0200
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    rts

; Loads the world-map BG data: clears VRAM $5000 ($800 words), then fills the high bytes of the VRAM ranges in
; World_VramFills (6 entries: fill byte, VRAM address, byte count), then Gfx_WorldBgTiles ($1000 bytes) to
; VRAM $4000 (Dma_StartChannel7). RTS.
World_LoadTiles:
    rep #$20
    .a16
    sep #$10
    .i8
    ldy #$80
    sty a:VMAIN
    ldy #$00
    sty a:A1B7
    lda #$0000
    sta a:A1TL7
    lda #$1809
    sta a:DMAP7
    stz z:vramFillValue
    lda #$5000
    sta a:VMADDL
    lda #$1000
    sta a:DASL7
    ldy #$80
    sty a:MDMAEN
    lda #$1908
    sta a:DMAP7
    ldx #$00
@nextFill:
    lda f:World_VramFills,x
    sta z:vramFillValue
    lda f:World_VramFills+1,x
    sta a:VMADDL
    lda f:World_VramFills+3,x
    sta a:DASL7
    sty a:MDMAEN
    txa
    clc
    adc #$0005
    tax
    cpx #$1E
    bcc @nextFill
    sep #$20
    .a8
    lda #$80
    sta a:VMAIN
    lda #^Gfx_WorldBgTiles
    sta a:A1B7
    rep #$30
    .a16
    .i16
    lda #$4000
    sta a:VMADDL
    lda #$1801
    ldx #.loword(Gfx_WorldBgTiles)
    ldy #$1000
    jsr Dma_StartChannel7
    rts

; Starts a DMA on channel 7. In: A (16-bit) = DMAP7/BBAD7 word, X = source offset, Y = byte count; A1B7 and
; VMADD set by the caller. Returns with 8-bit A. RTS.
Dma_StartChannel7:
    sta a:DMAP7
    stx a:A1TL7
    sty a:DASL7
    sep #$20
    .a8
    lda #$80
    sta a:MDMAEN
    rts

World_VramFills:
    ; 6 entries: fill value, VRAM address, size
    .byte $0C, $00, $58, $C0, $01
    .byte $08, $E0, $58, $00, $01
    .byte $04, $60, $59, $80, $01
    .byte $0C, $00, $5C, $C0, $01
    .byte $08, $E0, $5C, $00, $01
    .byte $04, $60, $5D, $80, $01

; Reads VRAM high bytes (Mode 7 character pixels) back into WRAM for the world map: $1000 bytes from word
; $2C00 to 7E:F000, and $400 bytes each from $3C00 / $2800 to arrivalTiles and arrivalTilesShown (order swapped
; when screenEffects bit 7); patches them (World_SyncArrivalBottomRows), then writes arrivalTilesShown back to
; the high bytes at $2800. Entered with jmp from World_ExpandMode7Tiles. RTS.
World_ReadBackVram:
    sep #$30
    .a8
    .i8
    lda #$80
    sta a:VMAIN
    lda #$7E
    sta a:A1B7
    rep #$20
    .a16
    lda #$3A80
    sta a:DMAP7
    lda #$1000
    sta a:DASL7
    lda #$F000
    sta a:A1TL7
    lda #$2C00
    sta a:VMADDL
    sep #$20
    .a8
    lda a:VMDATAHREAD
    lda #$80
    sta a:MDMAEN
    rep #$20
    .a16
    lda #$0400
    sta a:DASL7
    lda #$E800
    sta a:A1TL7
    lda #$3C00
    bit z:screenEffects
    bpl @readFirstBlock
    lda #$2800
@readFirstBlock:
    sta a:VMADDL
    sep #$20
    .a8
    lda a:VMDATAHREAD
    lda #$80
    sta a:MDMAEN
    rep #$20
    .a16
    lda #$0400
    sta a:DASL7
    lda #$EC00
    sta a:A1TL7
    lda #$2800
    bit z:screenEffects
    bpl @readSecondBlock
    lda #$3C00
@readSecondBlock:
    sta a:VMADDL
    sep #$20
    .a8
    lda a:VMDATAHREAD
    lda #$80
    sta a:MDMAEN
    jsr World_SyncArrivalBottomRows
    rep #$20
    .a16
    lda #$1900
    sta a:DMAP7
    lda #$0400
    sta a:DASL7
    lda #$EC00
    sta a:A1TL7
    lda #$2800
    sta a:VMADDL
    sep #$20
    .a8
    lda #$80
    sta a:MDMAEN
    rts

; By flightMode: $80 / $40 copy the last 64 bytes of arrivalTiles to arrivalTilesShown, $02 copies them back,
; $84 swaps them; other values do nothing. Called by World_ReadBackVram before arrivalTilesShown is written
; back. RTS.
World_SyncArrivalBottomRows:
    lda z:flightMode
    .a8
    cmp #$80
    beq @copyForward
    cmp #$84
    beq @swap
    cmp #$02
    beq @copyBack
    cmp #$40
    bne @done
@copyForward:
    rep #$30
    .a16
    .i16
    ldx #$003E
@copyForwardLoop:
    lda f:arrivalTiles+$3C0,x
    sta f:arrivalTilesShown+$3C0,x
    dex
    dex
    bpl @copyForwardLoop
@done:
    rts
@copyBack:
    rep #$30
    ldx #$003E
@copyBackLoop:
    lda f:arrivalTilesShown+$3C0,x
    sta f:arrivalTiles+$3C0,x
    dex
    dex
    bpl @copyBackLoop
    rts
@swap:
    rep #$30
    ldx #$003E
@swapLoop:
    lda f:arrivalTilesShown+$3C0,x
    pha
    lda f:arrivalTiles+$3C0,x
    sta f:arrivalTilesShown+$3C0,x
    pla
    sta f:arrivalTiles+$3C0,x
    dex
    dex
    bpl @swapLoop
    rts

; Runs World_LoadPartySpriteTilesBody with DB = $7E (not a far entry: reached by jmp from
; World_LoadSpriteTiles, returns with RTS).
World_LoadPartySpriteTiles:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    jsr World_LoadPartySpriteTilesBody
    plb
    rts

; Loads the sprite tiles of the three characters for the world map: animStep = $86 + 4 * ((frameCounter & 15)
; mod 3), the next character 4 further (mod 12), frameTile $3A00 / $3C08 / $3E20, framePieceOffset = 0, then
; 4 rounds of Actor_LoadAnimFrameTiles on each character. RTS.
World_LoadPartySpriteTilesBody:
    rep #$10
    .i16
    lda z:frameCounter
    .a8
    and #$0F
@mod3Loop:
    cmp #$03
    bcc @haveFrame
    sbc #$03
    bra @mod3Loop
@haveFrame:
    asl a
    asl a
    pha
    clc
    adc #$86
    sta a:.loword(actors+Actor::animStep)
    pla
    clc
    adc #$04
    cmp #$0C
    bcc @storeChar1Step
    sbc #$0C
@storeChar1Step:
    pha
    clc
    adc #$86
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::animStep)
    pla
    clc
    adc #$04
    cmp #$0C
    bcc @storeChar2Step
    sbc #$0C
@storeChar2Step:
    clc
    adc #$86
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::animStep)
    rep #$20
    .a16
    lda #$3A00
    sta a:.loword(actors+Actor::frameTile)
    lda #$3C08
    sta a:.loword(actors+$200+Actor::frameTile)
    lda #$3E20
    sta a:.loword(actors+$400+Actor::frameTile)
    lda #$0004
    sta z:partyFramesLeft
    stz z:framePieceOffset
@frameLoop:
    ldx #$0000
    jsr Actor_LoadAnimFrameTiles
    ldx #$0200
    jsr Actor_LoadAnimFrameTiles
    ldx #$0400
    jsr Actor_LoadAnimFrameTiles
    sep #$20
    .a8
    dec z:partyFramesLeft
    bne @frameLoop
    rts

; Loads the tiles of the actor's next animation frame: frame id = high byte of the word at D1:(animListPtr +
; 2 * animStep), frameFlip = its low byte & $C0; frame pointer = frameBank:(typeRecord+2 + 2 * id), parsed
; by Sprite_ParseFrameFar (spriteActor = X) and DMAed (Actor_DmaFrameTiles). Then animStep++, frameTile += $28
; (+$10 more when that sets bit 4). Also sets Actor +$6F = $0E and clears +$8E. In: X = actor. RTS.
Actor_LoadAnimFrameTiles:
    sep #$20
    .a8
    lda #$0E
    sta a:.loword(actors+111),x
    stz a:.loword(actors+Actor::groundAttr),x
    lda #$D1
    sta z:animStepFramePtr+2
    lda a:.loword(actors+Actor::animStep),x
    rep #$20
    .a16
    and #$00FF
    asl a
    adc a:.loword(actors+Actor::animListPtr),x
    sta z:animStepFramePtr
    lda [animStepFramePtr]
    pha
    xba
    and #$00FF
    asl a
    sta z:animStepFramePtr
    pla
    sep #$20
    .a8
    and #$C0
    sta a:.loword(actors+Actor::frameFlip),x
    lda a:.loword(actors+Actor::frameBank),x
    sta z:animStepFramePtr+2
    sta z:spriteFramePtr+2
    rep #$20
    .a16
    lda a:.loword(actors+Actor::typeRecord+2),x
    clc
    adc z:animStepFramePtr
    sta z:animStepFramePtr
    lda [animStepFramePtr]
    stx z:spriteActor
    jsl Sprite_ParseFrameFar
    jsr Actor_DmaFrameTiles
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:spriteActor
    inc a:.loword(actors+Actor::animStep),x
    lda a:.loword(actors+Actor::frameTile),x
    clc
    adc #$28
    bit #$10
    beq @storeTileSlot
    adc #$10
@storeTileSlot:
    sta a:.loword(actors+Actor::frameTile),x
    rts

; DMAs the parsed frame's tile rows of spriteActor to VRAM $6000 + (frameTile & $1FF) * 16 and the next
; row $100 words on (Dma_TileRowsTo8Channels twice; Y = Actor +$6E row list, +4 the second time), all 8
; channels set to bank tileBank, DMAP $1801. DB = $00 inside. Tail-jumps to Actor_CopyFramePieces.
Actor_DmaFrameTiles:
    rep #$30
    .a16
    .i16
    ldx z:spriteActor
    ldy a:.loword(actors+110),x
    lda a:.loword(actors+Actor::frameTile),x
    and #$01FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    sta z:frameTileVramAddr
    lda a:.loword(actors+Actor::tileBank),x
    sep #$20
    .a8
    xba
    lda #$00
    phb
    pha
    plb
    xba
    sta a:A1B0
    sta a:A1B1
    sta a:A1B2
    sta a:A1B3
    sta a:A1B4
    sta a:A1B5
    sta a:A1B6
    sta a:A1B7
    lda #$80
    sta a:VMAIN
    rep #$20
    .a16
    lda #$1801
    sta a:DMAP0
    sta a:DMAP1
    sta a:DMAP2
    sta a:DMAP3
    sta a:DMAP4
    sta a:DMAP5
    sta a:DMAP6
    sta a:DMAP7
    jsr Dma_TileRowsTo8Channels
    inc z:frameTileVramAddr+1
    iny
    iny
    iny
    iny
    jsr Dma_TileRowsTo8Channels
    plb
    jmp Actor_CopyFramePieces

; DMAs 8 tile rows of 32 bytes at once (channels 0-7, one each) to VRAM frameTileVramAddr onward: the
; source offsets are the words at Y+0, +2, +8, +$0A, +$10, +$12, +$18, +$1A (read with DB = $00). Channel
; banks and DMAP are set by the caller. In: Y = row list. Returns with 8-bit A. RTS.
Dma_TileRowsTo8Channels:
    rep #$30
    .a16
    .i16
    lda z:frameTileVramAddr
    sta a:VMADDL
    lda a:$0000,y
    sta a:A1TL0
    lda a:$0002,y
    sta a:A1TL1
    lda a:$0008,y
    sta a:A1TL2
    lda a:$000A,y
    sta a:A1TL3
    lda a:$0010,y
    sta a:A1TL4
    lda a:$0012,y
    sta a:A1TL5
    lda a:$0018,y
    sta a:A1TL6
    lda a:$001A,y
    sta a:A1TL7
    lda #$0020
    sta a:DASL0
    sta a:DASL1
    sta a:DASL2
    sta a:DASL3
    sta a:DASL4
    sta a:DASL5
    sta a:DASL6
    sta a:DASL7
    sep #$20
    .a8
    lda #$FF
    sta a:MDMAEN
    rts

; Copies the 8 framePieces words of actor X (4 pieces) to worldPartyFramePieces + framePieceOffset,
; after padding the pieces beyond framePieceCount (0/1-3) in the actor with $7F7F, and adds $10 to
; framePieceOffset. In: X = actor. X and Y come back + $10. RTS.
Actor_CopyFramePieces:
    rep #$20
    .a16
    lda #$0008
    sta z:framePiecesLeft
    ldy z:framePieceOffset
    lda a:.loword(actors+Actor::framePieceCount),x
    and #$000F
    cmp #$0004
    bcs @copyLoop
    cmp #$0003
    beq @threePieces
    cmp #$0002
    beq @twoPieces
    lda #$7F7F
    sta a:.loword(actors+Actor::framePieces+4),x
    sta a:.loword(actors+Actor::framePieces+8),x
    sta a:.loword(actors+Actor::framePieces+12),x
    bra @copyLoop
@twoPieces:
    lda #$7F7F
    sta a:.loword(actors+Actor::framePieces+8),x
    sta a:.loword(actors+Actor::framePieces+12),x
    bra @copyLoop
@threePieces:
    lda #$7F7F
    sta a:.loword(actors+Actor::framePieces+12),x
@copyLoop:
    lda a:.loword(actors+Actor::framePieces),x
    sta a:.loword(worldPartyFramePieces),y
    inx
    inx
    iny
    iny
    dec z:framePiecesLeft
    bne @copyLoop
    lda z:framePieceOffset
    clc
    adc #$0010
    sta z:framePieceOffset
    rts

; Loads the world-map palettes of the three characters: sprite palettes $80 / $81 / $82 into sprite rows 5 / 6
; / 7 (offsets $A2 / $C2 / $E2); falls through into Palette_LoadSpriteRow for the last.
World_LoadPartyPalettes:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$80
    ldy #$00A2
    jsr Palette_LoadSpriteRow
    lda #$81
    ldy #$00C2
    jsr Palette_LoadSpriteRow
    lda #$82
    ldy #$00E2

; Loads 15 colours of sprite palette A (Pal_Sprites + A * 30) into spritePaletteShadow from offset Y.
; In: A (8-bit) = palette id, Y = byte offset. X clobbered; returns with 8-bit A. RTS.
Palette_LoadSpriteRow:
    sep #$20
    .a8
    sta a:WRMPYA
    lda #$1E
    sta a:WRMPYB
    lda #$0F
    sta z:rowColoursLeft
    stz z:rowColoursLeft+1
    rep #$20
    .a16
    ldx a:RDMPYL
@copyLoop:
    lda f:Pal_Sprites,x
    sta a:spritePaletteShadow,y
    iny
    iny
    inx
    inx
    dec z:rowColoursLeft
    bne @copyLoop
    sep #$20
    .a8
    rts

; Moves the party $400 pixels left: character 0's xPos - $400 is stored in all three characters' xPos
; (Field_ShiftPartyAndPanCamera). RTL.
Party_WrapX:
    rep #$20
    .a16
    lda f:actors+Actor::xPos
    sec
    sbc #$0400
    sta f:actors+Actor::xPos
    sta f:actors+1*.sizeof(Actor)+Actor::xPos
    sta f:actors+2*.sizeof(Actor)+Actor::xPos
    rtl

; Far entry of Map_SetBgRegisters.
Map_SetBgRegistersFar:
    jsr Map_SetBgRegisters
    rtl

; Sets the BG registers for a map: BGMODE 9 (mode 1, BG3 priority; bgModeShadow too), BG1SC $51, BG2SC
; $39, BG3SC $58 ($5C with mapChangeFlags bit 0), BG4SC 0, BG12NBA 0, BG34NBA 4. When mapHeaderFlags bits
; 3-7 are all set it switches to mode 7 with the identity matrix and enables interrupts (cli). RTS.
Map_SetBgRegisters:
    sep #$30
    .a8
    .i8
    lda #$09
    sta z:bgModeShadow
    sta a:BGMODE
    lda #$51
    sta a:BG1SC
    lda #$39
    sta a:BG2SC
    lda z:mapChangeFlags
    lsr a
    lda #$58
    bcc @storeBg3Sc
    lda #$5C
@storeBg3Sc:
    sta a:BG3SC
    stz a:BG4SC
    lda #$00
    and #$F0
    sta z:bgTileBaseNibble
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:bgTileBaseNibble
    sta a:BG12NBA
    lda #$40
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:BG34NBA
    lda z:mapHeaderFlags
    and #$F8
    cmp #$F8
    beq @mode7
    rts
@mode7:
    lda #$07
    sta z:bgModeShadow
    sta a:BGMODE
    lda #$01
    stz a:M7A
    sta a:M7A
    stz a:M7B
    stz a:M7B
    stz a:M7C
    stz a:M7C
    stz a:M7D
    sta a:M7D
    cli
    rts

; From WorldMap_Init: DMA of the $A0 bytes of Gfx_WorldMapCompassTiles to VRAM $7000 (VMAIN $80). RTL.
WorldMap_UploadCompassTiles:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$80
    sta a:VMAIN
    ldx #$7000
    stx a:VMADDL
    ldx #$1801
    stx a:DMAP7
    ldx #.loword(Gfx_WorldMapCompassTiles)
    stx a:A1TL7
    lda #^Gfx_WorldMapCompassTiles
    sta a:A1B7
    ldx #$00A0
    stx a:DASL7
    lda #$80
    sta a:MDMAEN
    rtl

; Builds the world-map object sprites from OAM entry 64 on: unless partyScriptControl bit 7 or
; autoFlightActive, for each of the 8 World_ObjectSpriteLists entries (lists in bank $01) whose bearing is
; within -$80..$7F of flightHeading (wrapped at $400) it calls World_AddObjectSprites, then
; WorldMap_DrawRoamingSprite; the rest of entries 64-83 are hidden (y = $E0). Clears oamHighBuffer bytes
; 16-19 and worldOamClearedWord. RTL.
World_BuildOam:
    rep #$30
    .a16
    .i16
    ldy #$0100
    lda z:partyScriptControl
    bmi @hideRest
    lda z:autoFlightActive
    bne @hideRest
    stz z:worldOamClearedWord
    stz z:objectListOffset
    stz a:oamHighBuffer+16
    stz a:oamHighBuffer+18
    ldx z:objectListOffset
@nextObject:
    rep #$20
    lda f:World_ObjectSpriteLists,x
    tax
    lda f:$010000,x
    sta z:objectBearing
    sec
    sbc z:flightHeading
    bcc @leftOfCamera
    cmp #$0200
    bcc @testOnScreen
    sbc #$0400
    bra @testOnScreen
@leftOfCamera:
    cmp #$FE00
    bcs @testOnScreen
    adc #$0400
@testOnScreen:
    cmp #$0080
    bcc @addSprites
    cmp #$FF80
    bcc @skipObject
@addSprites:
    jsr World_AddObjectSprites
@skipObject:
    ldx z:objectListOffset
    inx
    inx
    stx z:objectListOffset
    cpx #$0010
    bcc @nextObject
    jsl WorldMap_DrawRoamingSprite
@hideRest:
    rep #$20
    tya
    eor #$FFFF
    sec
    adc #$0150
    lsr a
    lsr a
    tax
@hideLoop:
    lda #$E0FF
    sta a:oamBuffer,y
    iny
    iny
    iny
    iny
    dex
    bne @hideLoop
    rtl

; Adds one world-map object's sprites (3, or 4 when objectBearing bit 7) 8 pixels apart around screen x
; $80 - 1.5 * the relative bearing, at y = $10; tile words follow in the list. Sprites 1-8 pixels off the
; left edge get their x high bit in oamHighBuffer; those further off are skipped.
; In: A = relative bearing, X = list offset (bank $01) at the bearing word, Y = OAM offset. Out: Y advanced. RTS.
World_AddObjectSprites:
    inx
    inx
    sta z:objSpriteX
    .a16
    cmp #$8000
    ror a
    clc
    adc z:objSpriteX
    eor #$FFFF
    sec
    adc #$0080
    sta z:objSpriteX
    lda #$0080
    bit z:objectBearing
    beq @threeSprites
    lda #$0004
    sta z:objSpritesLeft
    lda #$FFF0
    bra @nextSprite
@threeSprites:
    lda #$0003
    sta z:objSpritesLeft
    lda #$FFF4
@nextSprite:
    clc
    adc z:objSpriteX
    sta z:objSpriteX
    cmp #$0100
    bcc @storeSprite
    cmp #$FFF8
    bcc @skipSprite
    and #$00FF
    pha
    phy
    tya
    lsr a
    lsr a
    lsr a
    lsr a
    pha
    tya
    sep #$20
    .a8
    and #$0C
    beq @firstInByte
    cmp #$04
    beq @secondInByte
    cmp #$08
    beq @thirdInByte
    lda #$40
    bra @setXHighBit
@thirdInByte:
    lda #$10
    bra @setXHighBit
@secondInByte:
    lda #$04
    bra @setXHighBit
@firstInByte:
    lda #$01
@setXHighBit:
    ply
    ora a:oamHighBuffer,y
    sta a:oamHighBuffer,y
    rep #$20
    .a16
    ply
    pla
@storeSprite:
    ora #$1000
    sta a:oamBuffer,y
    lda f:$010000,x
    sta a:oamBuffer+2,y
    iny
    iny
    iny
    iny
@skipSprite:
    inx
    inx
    lda #$0008
    dec z:objSpritesLeft
    bne @nextSprite
    rts

World_ObjectSpriteLists:
    ; 8 pointers to sprite lists
    .addr .loword(World_ObjectSpriteListData)
    .addr .loword(World_ObjectSpriteListData+8)
    .addr .loword(World_ObjectSpriteListData+18)
    .addr .loword(World_ObjectSpriteListData+26)
    .addr .loword(World_ObjectSpriteListData+36)
    .addr .loword(World_ObjectSpriteListData+44)
    .addr .loword(World_ObjectSpriteListData+54)
    .addr .loword(World_ObjectSpriteListData+62)

; Sprite lists of the world-map objects, addressed by World_ObjectSpriteLists (World_AddObjectSprites).
World_ObjectSpriteListData:
    .word $0000, $3104, $3100, $7104, $0080, $3104, $3100, $3101
    .word $7104, $0100, $3104, $3101, $7104, $0180, $3104, $3102
    .word $3101, $7104, $0200, $3104, $3102, $7104, $0280, $3104
    .word $3102, $3103, $7104, $0300, $3104, $3103, $7104, $0380
    .word $3104, $3100, $3103, $7104

; Restores the screen after a menu: with DB = $00, NMI off and forced blank, runs Screen_ReloadState, then
; starts a fade-in (brightness 0, fadeTarget 15, delay 1, screenEffects bit 0) and NMITIMEN = $B1. Keeps
; z:$1F (keptRingCameraShift) across the reload, which overwrites it. RTS.
Screen_RestoreAfterMenu:
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    stz a:NMITIMEN
    lda #$8F
    sta a:INIDISP
    lda z:keptRingCameraShift
    pha
    jsr Screen_ReloadState
    rep #$20
    .a16
    lda #$0F00
    sta z:brightness
    lda #$0101
    sta z:fadeDelay
    sep #$20
    .a8
    lda #$01
    tsb z:screenEffects
    lda #$B1
    sta a:NMITIMEN
    pla
    sta z:keptRingCameraShift
    plb
    rts

; Reloads the field screen after a menu: stops HDMA, rewrites the PPU registers from their shadows (MOSAIC, TM,
; TS, CGADSUB, OBSEL, BG1 scroll low bytes), clears the windows and COLDATA, CGWSEL = 2, HTIME $B8, VTIME $C4,
; clears flightMode's low nibble and mapChangeFlags, then Map_SetBgRegisters, Map_ReloadTileGraphics,
; Map_DrawFirstScreenFar, Hud_RebuildFar, Setup_RunPhase2Far (objectSetupMode bit 7), and puts backdropColour
; in colour 0 of bgPaletteShadow and bgPaletteCopy. RTS (the last byte of bank $C1).
Screen_ReloadState:
    stz a:HDMAEN
    stz z:hdmaenShadow
    lda z:mosaicShadow
    sta a:MOSAIC
    stz a:W34SEL
    stz a:WOBJSEL
    stz a:WBGLOG
    stz a:WOBJLOG
    lda z:tmShadow
    sta a:TM
    lda z:tsShadow
    sta a:TS
    stz a:TMW
    stz a:TSW
    .a8
    lda #$02
    sta a:CGWSEL
    lda z:cgadsubShadow
    sta a:CGADSUB
    stz a:COLDATA
    lda #$00
    sta a:WH0
    sta a:WH2
    lda #$FF
    sta a:WH1
    sta a:WH3
    lda z:obselShadow
    sta a:OBSEL
    lda #$0F
    trb z:flightMode
    lda z:bg1ScrollX
    sta a:BG1HOFS
    stz a:BG1HOFS
    lda z:bg1ScrollY
    sta a:BG1VOFS
    stz a:BG1VOFS
    lda #$B8
    sta a:HTIMEL
    stz a:HTIMEH
    lda #$C4
    sta a:VTIMEL
    stz a:VTIMEH
    stz z:mapChangeFlags
    jsr Map_SetBgRegisters
    jsl Map_ReloadTileGraphics
    jsl Map_DrawFirstScreenFar
    jsl Hud_RebuildFar
    sep #$20
    bit z:objectSetupMode
    bpl @restoreBackdrop
    rep #$20
    .a16
    jsl Setup_RunPhase2Far
@restoreBackdrop:
    rep #$20
    lda z:backdropColour
    sta a:bgPaletteShadow
    sta f:bgPaletteCopy
    rts
