; worldmap/graphics.s
; C1:F828-C1:FB79  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export World_LoadGraphics, World_LoadPaletteFar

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

; Writes the 256 Mode 7 tiles to VRAM high bytes from word 0: 2 pixels per byte of Gfx_WorldMode7Tiles ($2000 bytes; low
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
    lda #VMAIN_INCREMENT_HIGH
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

; Loads the world-map sprite tiles: OBSEL = 3; when autoFlightActive is non-zero and flightMode's low nibble is 0
; it tail-jumps to World_LoadPartySpriteTiles, otherwise one DMA set up from World_SpriteDmaParams (7 bytes
; into channel 7) to VRAM $6000. RTS.
World_LoadSpriteTiles:
    sep #$30
    .a8
    .i8
    lda #$03
    sta a:OBSEL
    lda z:autoFlightActive
    beq @loadFixed
    lda z:flightMode
    and #$0F
    bne @loadFixed
    jmp World_LoadPartySpriteTiles
@loadFixed:
    lda #VMAIN_INCREMENT_HIGH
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
    lda #DMA_CH7
    sta a:MDMAEN
    rts

World_SpriteDmaParams:
    ; DMA parameters: mode, B bus register, source, size
    .byte $01, $18
    .faraddr Gfx_WorldSpriteTiles
    .word $1000

; Far entry of World_LoadPalette.
World_LoadPaletteFar:
    jsr World_LoadPalette
    rtl

; Loads the world-map palette: 15 colours a row for rows 0-14 from Pal_World (Pal_WorldAlt when
; flightMode bit 6) into bgPaletteShadow, the same with the low 5 bits (red) cleared into bgPaletteCopy;
; colour 0 of row 0 = 0 (the other rows' colour 0 is not written). Clears frameCounter bits 6-8; with autoFlightActive set and flightMode low nibble 0 also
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
    bit z:flightMode-1                  ; 16-bit bit: V = flightMode bit 6
    bvc @haveSource
    ldx #.loword(Pal_WorldAlt)
@haveSource:
    ldy #$0002
    stz a:bgPaletteShadow
    stz a:.loword(bgPaletteCopy)
@copyColor:
    lda f:^Pal_World << 16,x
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
    lda z:autoFlightActive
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
    lda #bgPaletteShadow
    sta a:A1TL7
    lda #DMAP_1REG | (<CGDATA << 8)
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #$0200
    sta a:DASL7
    ldx #DMA_CH7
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
    ldy #VMAIN_INCREMENT_HIGH
    sty a:VMAIN
    ldy #$00
    sty a:A1B7
    lda #$0000
    sta a:A1TL7
    lda #DMAP_2REGS|DMAP_FIXED | (<VMDATAL << 8)
    sta a:DMAP7
    stz z:vramFillValue
    lda #$5000
    sta a:VMADDL
    lda #$1000
    sta a:DASL7
    ldy #DMA_CH7
    sty a:MDMAEN
    lda #DMAP_1REG|DMAP_FIXED | (<VMDATAH << 8)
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
    lda #VMAIN_INCREMENT_HIGH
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
    lda #DMA_CH7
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
; when flightMode bit 7); patches them (World_SyncArrivalLastTile), then writes arrivalTilesShown back to
; the high bytes at $2800. Entered with jmp from World_ExpandMode7Tiles. RTS.
World_ReadBackVram:
    sep #$30
    .a8
    .i8
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    lda #$7E
    sta a:A1B7
    rep #$20
    .a16
    lda #DMAP_1REG|DMAP_B_TO_A | (<VMDATAHREAD << 8)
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
    lda #DMA_CH7
    sta a:MDMAEN
    rep #$20
    .a16
    lda #$0400
    sta a:DASL7
    lda #$E800
    sta a:A1TL7
    lda #$3C00
    bit z:flightMode-1                  ; 16-bit bit: N = flightMode bit 7
    bpl @readFirstBlock
    lda #$2800
@readFirstBlock:
    sta a:VMADDL
    sep #$20
    .a8
    lda a:VMDATAHREAD
    lda #DMA_CH7
    sta a:MDMAEN
    rep #$20
    .a16
    lda #$0400
    sta a:DASL7
    lda #$EC00
    sta a:A1TL7
    lda #$2800
    bit z:flightMode-1                  ; 16-bit bit: N = flightMode bit 7
    bpl @readSecondBlock
    lda #$3C00
@readSecondBlock:
    sta a:VMADDL
    sep #$20
    .a8
    lda a:VMDATAHREAD
    lda #DMA_CH7
    sta a:MDMAEN
    jsr World_SyncArrivalLastTile
    rep #$20
    .a16
    lda #DMAP_1REG | (<VMDATAH << 8)
    sta a:DMAP7
    lda #$0400
    sta a:DASL7
    lda #$EC00
    sta a:A1TL7
    lda #$2800
    sta a:VMADDL
    sep #$20
    .a8
    lda #DMA_CH7
    sta a:MDMAEN
    rts

; By flightMode: $80 / $40 copy the last 64 bytes (the 16th Mode 7 tile, +$3C0) of arrivalTiles to arrivalTilesShown, $02 copies them back,
; $84 swaps them; other values do nothing. Called by World_ReadBackVram before arrivalTilesShown is written
; back. RTS.
World_SyncArrivalLastTile:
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
