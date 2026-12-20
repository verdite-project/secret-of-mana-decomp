; engine/engine_c1f413.s
; C1:F413-C2:0000  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export TileGfx_LoadList, TileGfx_LoadAnimatedTiles, Map_LoadBgPalettes, Map_InitBg3
.export Obj_LoadMirroredTiles, World_LoadGraphics, World_LoadPaletteFar, Party_WrapX
.export Map_SetBgRegistersFar, sub_C1FDB8, World_BuildOam, Screen_RestoreAfterMenu

; Loads the map's tile graphics list (CC:[CC:E27E + 2 * ($1C & $3F)]), 3 bytes per
; run, each through TileGfx_LoadRun.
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
@loc_C1F443:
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
    bcc @loc_C1F443
    rts

; Loads one run of tile graphics: the top 3 bits of the run select a base from
; CC:E270 and a bit depth.
TileGfx_LoadRun:
    pha
    sep #$20
    .a8
    lda [tileGfxListPtr],y
    stz z:tileGfxTilesLeft+1
    inc a
    sta z:tileGfxTilesLeft
    bne @loc_C1F464
    inc z:tileGfxTilesLeft+1
@loc_C1F464:
    stz z:tileGfxSource
    xba
    and #$E0
    .i16
    ldx #$0000
    cmp #$80
    bcs @loc_C1F484
    pha
    and #$40
    beq @loc_C1F477
    lda #$FF
@loc_C1F477:
    sta z:tileGfxPlaneFill
    pla
    and #$20
    beq @loc_C1F480
    lda #$FF
@loc_C1F480:
    sta z:tileGfxPlaneFill+1
    bra @loc_C1F49F
@loc_C1F484:
    cmp #$C0
    bcs @loc_C1F495
    and #$20
    beq @loc_C1F48E
    lda #$FF
@loc_C1F48E:
    sta z:tileGfxPlaneFill
    ldx #$0003
    bra @loc_C1F49F
@loc_C1F495:
    bne @loc_C1F49C
    ldx #$0006
    bra @loc_C1F49F
@loc_C1F49C:
    ldx #$0009
@loc_C1F49F:
    rep #$20
    .a16
    pla
    and #$1FFF
    cpx #$0009
    bne @loc_C1F510
    stz z:ram_7E0003
    lsr a
    ror z:ram_7E0003
    lsr a
    ror z:ram_7E0003
    sta z:tileGfxSource+1
    lda z:tileGfxTilesLeft
    asl a
@loc_C1F4B7:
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
    bcc @loc_C1F508
    beq @loc_C1F508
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
@loc_C1F508:
    sep #$20
    .a8
    lda #$80
    sta a:MDMAEN
    rts
@loc_C1F510:
    cpx #$0006
    bne @loc_C1F526
    stz z:ram_7E0003
    lsr a
    ror z:ram_7E0003
    lsr a
    ror z:ram_7E0003
    lsr a
    ror z:ram_7E0003
    sta z:tileGfxSource+1
    lda z:tileGfxTilesLeft
    bra @loc_C1F4B7
@loc_C1F526:
    cpx #$0000
    bne @loc_C1F56C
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
@loc_C1F547:
    ldx #$0008
@loc_C1F54A:
    lda [tileGfxSource],y
    sta a:VMDATAL
    iny
    bne @loc_C1F554
    inc z:tileGfxSource+2
@loc_C1F554:
    iny
    bne @loc_C1F559
    inc z:tileGfxSource+2
@loc_C1F559:
    dex
    bne @loc_C1F54A
    ldx #$0008
    lda z:tileGfxPlaneFill
@loc_C1F561:
    sta a:VMDATAL
    dex
    bne @loc_C1F561
    dec z:tileGfxTilesLeft
    bne @loc_C1F547
    rts
@loc_C1F56C:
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
    bcc @loc_C1F586
    inc z:tileGfxSource+2
    clc
@loc_C1F586:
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
@loc_C1F59B:
    ldx #$0008
@loc_C1F59E:
    lda [tileGfxSource],y
    sta a:VMDATAL
    iny
    bne @loc_C1F5A8
    inc z:tileGfxSource+2
@loc_C1F5A8:
    iny
    bne @loc_C1F5AD
    inc z:tileGfxSource+2
@loc_C1F5AD:
    dex
    bne @loc_C1F59E
    ldx #$0008
    sep #$20
    .a8
    lda z:tileGfxPlaneFill
    xba
@loc_C1F5B8:
    sep #$20
    lda [tileGfxSource],y
    rep #$20
    .a16
    sta a:VMDATAL
    iny
    bne @loc_C1F5C6
    inc z:tileGfxSource+2
@loc_C1F5C6:
    dex
    bne @loc_C1F5B8
    dec z:tileGfxTilesLeft
    bne @loc_C1F59B
    rts

; Loads the map's 8 animated tile pages ($80 bytes each from DC:8000) to VRAM $3600.
TileGfx_LoadAnimatedTiles:
    sep #$30
    .a8
    .i8
    ldx z:ram_7E001C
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
    sta z:ram_7E0000
@loc_C1F5E3:
    lda f:TileAnim_Sets+65,x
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
    lda z:ram_7E0000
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
    inc z:ram_7E0000
    lda z:ram_7E0000
    cmp #$08
    bcc @loc_C1F5E3
    rts

; Loads the map's 7 BG palettes (15 colours each, CC:8000 + ($1B & $7F) * 210) into
; bgPaletteShadow from $0622.
Map_LoadBgPalettes:
    sep #$30
    .a8
    .i8
    lda z:ram_7E001B
    and #$7F
    sta a:WRMPYA
    lda #$D2
    sta a:WRMPYB
    rep #$20
    .a16
    lda #$0000
    tax
@loc_C1F641:
    sta a:bgPaletteShadow,x
    inx
    inx
    cpx #$20
    bcc @loc_C1F641
    rep #$10
    .i16
    ldy #$0022
    lda #$000F
    sta z:ram_7E0000
    ldx a:RDMPYL
@loc_C1F657:
    lda f:MapPieces_Data_CC+29696,x
    sta a:bgPaletteShadow,y
    inx
    inx
    iny
    iny
    dec z:ram_7E0000
    bne @loc_C1F657
    lda #$000F
    sta z:ram_7E0000
    iny
    iny
    cpy #$0100
    bcc @loc_C1F657
    lda z:mapChangeFlags
    lsr a
    bcc @loc_C1F686
    ldx #$001E
@loc_C1F67A:
    lda f:data_C675B0,x
    sta a:bgPaletteShadow,x
    dex
    dex
    bne @loc_C1F67A
    rts
@loc_C1F686:
    lda a:lastDoor
    beq @loc_C1F69A
    ldx #$0002
@loc_C1F68E:
    lda f:data_D27E00,x
    sta a:bgPaletteShadow+4,x
    dex
    dex
    bpl @loc_C1F68E
    rts
@loc_C1F69A:
    rts

; Sets up BG3: clears its tilemap at VRAM $5800, loads its tiles (Bg3_LoadTiles),
; and the extra tiles from C6:6C00 when $E8 bit 0 is set.
Map_InitBg3:
    sep #$30
    .a8
    .i8
    rep #$20
    .a16
    lda #$0000
    sta z:ram_7E0000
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
    bcs @loc_C1F6D6
    rts
@loc_C1F6D6:
    sep #$10
    rep #$20
    .a16
    lda #.loword(data_C66C00)
    sta a:A1TL7
    lda #$1801
    sta a:DMAP7
    lda #$0800
    sta a:DASL7
    ldx #^data_C66C00
    stx a:A1B7
    ldx #$80
    stx a:VMAIN
    lda #$4900
    sta a:VMADDL
    ldx #$80
    stx a:MDMAEN
    rts

; Loads object tiles from D1:F5B0 to VRAM $6000, adding mirrored copies.
Obj_LoadMirroredTiles:
    sep #$30
    .a8
    .i8
    lda #$80
    sta a:VMAIN
    rep #$20
    .a16
    lda #$6000
    sta z:ram_7E0002
    sep #$10
    ldx #$00
    txy
@loc_C1F715:
    lda z:ram_7E0002
    sta a:VMADDL
    ldy #$08
@loc_C1F71C:
    lda f:Gfx_MirroredObjectTiles,x
    and #$00FF
    sta a:VMDATAL
    inx
    dey
    bne @loc_C1F71C
    dex
    ldy #$08
@loc_C1F72D:
    stz a:VMDATAL
    dey
    bne @loc_C1F72D
    lda z:ram_7E0002
    clc
    adc #$0100
    sta a:VMADDL
    ldy #$08
@loc_C1F73E:
    lda f:Gfx_MirroredObjectTiles,x
    and #$00FF
    sta a:VMDATAL
    dex
    dey
    bne @loc_C1F73E
    ldy #$08
@loc_C1F74E:
    stz a:VMDATAL
    dey
    bne @loc_C1F74E
    txa
    clc
    adc #$0009
    tax
    lda z:ram_7E0002
    clc
    adc #$0010
    sta z:ram_7E0002
    cpx #$50
    bcc @loc_C1F715
    rts

; Loads the BG3 tiles (D2:7F00 to VRAM $4000, D2:7E70 to 7F:FF10).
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
    lda #.loword(data_D27F00)
    sta a:A1TL7
    lda #$1801
    sta a:DMAP7
    ldx #^data_D27F00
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
    sty z:ram_7E0002
    ldx #$00
@loc_C1F7B1:
    rep #$20
    ldy #$00
@loc_C1F7B5:
    lda f:data_D27E70,x
    sta a:.loword(stampTable+16),y
    inx
    inx
    iny
    iny
    cpy #$10
    bcc @loc_C1F7B5
    phx
    jsr Bg3_ExpandShiftedTiles
    plx
    dec z:ram_7E0002
    bne @loc_C1F7B1
    plb
    rts

; Expands BG3 tiles into shifted copies.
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

; Rotates a run of bytes left by one bit.
Gfx_RotateBytesLeft:
    lda a:.loword(stampTable),x
    sta z:ram_7E0000
    lsr z:ram_7E0000
    rol a
    sta a:.loword(stampTable),y
    inx
    iny
    tya
    .a8
    and #$0F
    bne Gfx_RotateBytesLeft
    rts

; Shifts a run of bytes right by one bit, keeping the sign.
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

; Loads the world-map graphics: mode 7 tiles, sprites, palette.
World_LoadGraphics:
    jsr World_ExpandMode7Tiles
    jsr World_LoadSpriteTiles
    jsr World_LoadPalette
    jsl World_LoadMarkerGraphics
    jsr Palette_Upload
    jsr World_LoadTiles
    rtl

; Expands the 4-bit world-map tiles to mode 7 (8-bit) format.
World_ExpandMode7Tiles:
    sep #$30
    .a8
    .i8
    ldx #$00
    txy
@loc_C1F841:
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
    bne @loc_C1F841
    lda a:bgPaletteShadow
    sta z:ram_7E0004
    lda #$00
    tay
    sta z:ram_7E0003
    sta z:ram_7E0000
    sta z:ram_7E0001
    sta a:VMADDL
    sta a:VMADDH
    lda #$C6
    sta z:ram_7E0002
    lda #$80
    sta a:VMAIN
    ldx #$20
@loc_C1F877:
    lda [ram_7E0000],y
    pha
    and #$0F
    ora z:ram_7E0004
    sta a:VMDATAH
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:ram_7E0004
    sta a:VMDATAH
    dex
    bne @loc_C1F899
    inc z:ram_7E0003
    ldx z:ram_7E0003
    lda a:bgPaletteShadow,x
    sta z:ram_7E0004
    ldx #$20
@loc_C1F899:
    iny
    bne @loc_C1F877
    inc z:ram_7E0001
    lda z:ram_7E0001
    cmp #$20
    bcc @loc_C1F877
    jmp World_ReadBackVram

; Loads the world-map sprite tiles (DMA set-up from World_SpriteDmaParams).
World_LoadSpriteTiles:
    sep #$30
    .a8
    .i8
    lda #$03
    sta a:OBSEL
    lda z:drawnX2
    beq @loc_C1F8BB
    lda z:flightMode
    and #$0F
    bne @loc_C1F8BB
    jmp World_LoadPartySpriteTiles
@loc_C1F8BB:
    lda #$80
    sta a:VMAIN
    lda #$00
    sta a:VMADDL
    lda #$60
    sta a:VMADDH
    ldx #$00
@loc_C1F8CC:
    lda f:World_SpriteDmaParams,x
    sta a:DMAP7,x
    inx
    cpx #$07
    bcc @loc_C1F8CC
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

; Loads the world-map palettes into the palette shadows and uploads them.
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
    sta z:ram_7E0000
    ldx #.loword(Pal_World)
    bit z:screenEffects
    bvc @loc_C1F901
    ldx #.loword(data_C64840)
@loc_C1F901:
    ldy #$0002
    stz a:bgPaletteShadow
    stz a:.loword(bgPaletteCopy)
@loc_C1F90A:
    lda f:$C60000,x
    sta a:bgPaletteShadow,y
    and #$FFE0
    sta a:.loword(bgPaletteCopy),y
    iny
    iny
    dec z:ram_7E0000
    bne @loc_C1F924
    iny
    iny
    lda #$000F
    sta z:ram_7E0000
@loc_C1F924:
    inx
    inx
    cpy #$01E0
    bcc @loc_C1F90A
    sep #$20
    .a8
    lda #$01
    trb z:frameCounter+1
    lda #$C0
    trb z:frameCounter
    plb
    lda z:drawnX2
    beq @loc_C1F943
    lda z:flightMode
    and #$0F
    bne @loc_C1F943
    jsr World_LoadPartyPalettes
@loc_C1F943:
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

; Loads the world-map tiles and fills the VRAM areas in World_VramFills.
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
    stz z:ram_7E0000
    lda #$5000
    sta a:VMADDL
    lda #$1000
    sta a:DASL7
    ldy #$80
    sty a:MDMAEN
    lda #$1908
    sta a:DMAP7
    ldx #$00
@loc_C1F99F:
    lda f:World_VramFills,x
    sta z:ram_7E0000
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
    bcc @loc_C1F99F
    sep #$20
    .a8
    lda #$80
    sta a:VMAIN
    lda #^data_C62000
    sta a:A1B7
    rep #$30
    .a16
    .i16
    lda #$4000
    sta a:VMADDL
    lda #$1801
    ldx #.loword(data_C62000)
    ldy #$1000
    jsr Dma_StartChannel7
    rts

; Starts the DMA set up on channel 7.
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

; Reads VRAM back into WRAM for the world map: $2C00 (4 KB, high bytes) to 7E:F000, the two
; $400-byte tile-number blocks at VRAM $2800 / $3C00 to arrivalTiles (7E:E800) and arrivalTilesShown
; (7E:EC00), order swapped by screenEffects bit 7; patches them (sub_C1FAAF), then writes 7E:EC00
; back to VRAM $2800 (high bytes). Entered with jmp from World_ExpandMode7Tiles.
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
    bpl @loc_C1FA58
    lda #$2800
@loc_C1FA58:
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
    bpl @loc_C1FA7D
    lda #$3C00
@loc_C1FA7D:
    sta a:VMADDL
    sep #$20
    .a8
    lda a:VMDATAHREAD
    lda #$80
    sta a:MDMAEN
    jsr sub_C1FAAF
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

; By flightMode ($E3): $80 / $40 copy the 64 bytes at 7E:EBC0 to 7E:EFC0, $02 the other way, $84
; swaps them; other values do nothing. Left automatic: what the last 64 bytes of each block hold was
; not established.
sub_C1FAAF:
    lda z:flightMode
    .a8
    cmp #$80
    beq @loc_C1FAC1
    cmp #$84
    beq @loc_C1FAE5
    cmp #$02
    beq @loc_C1FAD3
    cmp #$40
    bne @loc_C1FAD2
@loc_C1FAC1:
    rep #$30
    .a16
    .i16
    ldx #$003E
@loc_C1FAC6:
    lda f:actors+$A00+Actor::weaponLevels,x
    sta f:actors+$E00+Actor::weaponLevels,x
    dex
    dex
    bpl @loc_C1FAC6
@loc_C1FAD2:
    rts
@loc_C1FAD3:
    rep #$30
    ldx #$003E
@loc_C1FAD8:
    lda f:actors+$E00+Actor::weaponLevels,x
    sta f:actors+$A00+Actor::weaponLevels,x
    dex
    dex
    bpl @loc_C1FAD8
    rts
@loc_C1FAE5:
    rep #$30
    ldx #$003E
@loc_C1FAEA:
    lda f:actors+$E00+Actor::weaponLevels,x
    pha
    lda f:actors+$A00+Actor::weaponLevels,x
    sta f:actors+$E00+Actor::weaponLevels,x
    pla
    sta f:actors+$A00+Actor::weaponLevels,x
    dex
    dex
    bpl @loc_C1FAEA
    rts

; Far entry of World_LoadPartySpriteTilesBody.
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

; Loads the sprite tiles of the three characters for the world map.
World_LoadPartySpriteTilesBody:
    rep #$10
    .i16
    lda z:frameCounter
    .a8
    and #$0F
@loc_C1FB13:
    cmp #$03
    bcc @loc_C1FB1B
    sbc #$03
    bra @loc_C1FB13
@loc_C1FB1B:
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
    bcc @loc_C1FB2E
    sbc #$0C
@loc_C1FB2E:
    pha
    clc
    adc #$86
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::animStep)
    pla
    clc
    adc #$04
    cmp #$0C
    bcc @loc_C1FB3F
    sbc #$0C
@loc_C1FB3F:
    clc
    adc #$86
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::animStep)
    rep #$20
    .a16
    lda #$3A00
    sta a:.loword(actors+138)
    lda #$3C08
    sta a:.loword(actors+650)
    lda #$3E20
    sta a:.loword(actors+1162)
    lda #$0004
    sta z:ram_7E001E
    stz z:ram_7E001C
@loc_C1FB60:
    ldx #$0000
    jsr Actor_LoadAnimFrameTiles
    ldx #$0200
    jsr Actor_LoadAnimFrameTiles
    ldx #$0400
    jsr Actor_LoadAnimFrameTiles
    sep #$20
    .a8
    dec z:ram_7E001E
    bne @loc_C1FB60
    rts

; Loads the tiles of the actor's next animation frame: frame id from
; animListPtr[animStep], frame pointer from typeRecord+2 in frameBank.
; In: X = actor.
Actor_LoadAnimFrameTiles:
    sep #$20
    .a8
    lda #$0E
    sta a:.loword(actors+111),x
    stz a:.loword(actors+142),x
    lda #$D1
    sta z:ram_7E0002
    lda a:.loword(actors+Actor::animStep),x
    rep #$20
    .a16
    and #$00FF
    asl a
    adc a:.loword(actors+Actor::animListPtr),x
    sta z:ram_7E0000
    lda [ram_7E0000]
    pha
    xba
    and #$00FF
    asl a
    sta z:ram_7E0000
    pla
    sep #$20
    .a8
    and #$C0
    sta a:.loword(actors+Actor::frameFlip),x
    lda a:.loword(actors+Actor::frameBank),x
    sta z:ram_7E0002
    sta z:ram_7E0012
    rep #$20
    .a16
    lda a:.loword(actors+Actor::typeRecord+2),x
    clc
    adc z:ram_7E0000
    sta z:ram_7E0000
    lda [ram_7E0000]
    stx z:ram_7E0014
    jsl Sprite_ParseFrameFar
    jsr Actor_DmaFrameTiles
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:ram_7E0014
    inc a:.loword(actors+Actor::animStep),x
    lda a:.loword(actors+138),x
    clc
    adc #$28
    bit #$10
    beq @loc_C1FBD8
    adc #$10
@loc_C1FBD8:
    sta a:.loword(actors+138),x
    rts

; DMAs the frame's tile rows to the actor's VRAM slot.
Actor_DmaFrameTiles:
    rep #$30
    .a16
    .i16
    ldx z:ram_7E0014
    ldy a:.loword(actors+110),x
    lda a:.loword(actors+138),x
    and #$01FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    sta z:ram_7E0000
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
    inc z:ram_7E0001
    iny
    iny
    iny
    iny
    jsr Dma_TileRowsTo8Channels
    plb
    jmp Actor_CopyFramePieces

; DMAs tile rows using up to 8 channels at once.
Dma_TileRowsTo8Channels:
    rep #$30
    .a16
    .i16
    lda z:ram_7E0000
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

; Copies the pieces of a frame into place.
Actor_CopyFramePieces:
    rep #$20
    .a16
    lda #$0008
    sta z:ram_7E0000
    ldy z:ram_7E001C
    lda a:.loword(actors+Actor::framePieceCount),x
    and #$000F
    cmp #$0004
    bcs @loc_C1FCE0
    cmp #$0003
    beq @loc_C1FCDA
    cmp #$0002
    beq @loc_C1FCCF
    lda #$7F7F
    sta a:.loword(actors+148),x
    sta a:.loword(actors+152),x
    sta a:.loword(actors+156),x
    bra @loc_C1FCE0
@loc_C1FCCF:
    lda #$7F7F
    sta a:.loword(actors+152),x
    sta a:.loword(actors+156),x
    bra @loc_C1FCE0
@loc_C1FCDA:
    lda #$7F7F
    sta a:.loword(actors+156),x
@loc_C1FCE0:
    lda a:.loword(actors+144),x
    sta a:.loword(actors+$600+Actor::colorCycle),y
    inx
    inx
    iny
    iny
    dec z:ram_7E0000
    bne @loc_C1FCE0
    lda z:ram_7E001C
    clc
    adc #$0010
    sta z:ram_7E001C
    rts

; Loads the palettes of the three characters for the world map.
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

; Loads one sprite palette row.
Palette_LoadSpriteRow:
    sep #$20
    .a8
    sta a:WRMPYA
    lda #$1E
    sta a:WRMPYB
    lda #$0F
    sta z:ram_7E0000
    stz z:ram_7E0001
    rep #$20
    .a16
    ldx a:RDMPYL
@loc_C1FD25:
    lda f:Pal_Sprites,x
    sta a:spritePaletteShadow,y
    iny
    iny
    inx
    inx
    dec z:ram_7E0000
    bne @loc_C1FD25
    sep #$20
    .a8
    rts

; Wraps the party's X positions around the world map.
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

; Sets BGMODE, BG1SC-BG3SC (BG3 at $58 or $5C by $E8 bit 0) and BG12NBA for a map.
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
    bcc @loc_C1FD6E
    lda #$5C
@loc_C1FD6E:
    sta a:BG3SC
    stz a:BG4SC
    lda #$00
    and #$F0
    sta z:ram_7E0002
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:ram_7E0002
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
    beq @loc_C1FD95
    rts
@loc_C1FD95:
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

; From WorldMap_Init: DMA of $A0 bytes from C7:FB00 to VRAM $7000 (VMAIN $80, both bytes). RTL.
; Left automatic: what the bytes are was not identified.
sub_C1FDB8:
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
    ldx #.loword(data_C7FB00)
    stx a:A1TL7
    lda #^data_C7FB00
    sta a:A1B7
    ldx #$00A0
    stx a:DASL7
    lda #$80
    sta a:MDMAEN
    rtl

; Builds oamBuffer for the world map.
World_BuildOam:
    rep #$30
    .a16
    .i16
    ldy #$0100
    lda z:partyScriptControl
    bmi @loc_C1FE3D
    lda z:drawnX2
    bne @loc_C1FE3D
    stz z:ram_7E0010
    stz z:ram_7E0012
    stz a:oamHighBuffer+16
    stz a:oamHighBuffer+18
    ldx z:ram_7E0012
@loc_C1FDFD:
    rep #$20
    lda f:World_ObjectSpriteLists,x
    tax
    lda f:$010000,x
    sta z:ram_7E0000
    sec
    sbc z:ram_7E00F6
    bcc @loc_C1FE19
    cmp #$0200
    bcc @loc_C1FE21
    sbc #$0400
    bra @loc_C1FE21
@loc_C1FE19:
    cmp #$FE00
    bcs @loc_C1FE21
    adc #$0400
@loc_C1FE21:
    cmp #$0080
    bcc @loc_C1FE2B
    cmp #$FF80
    bcc @loc_C1FE2E
@loc_C1FE2B:
    jsr World_AddObjectSprites
@loc_C1FE2E:
    ldx z:ram_7E0012
    inx
    inx
    stx z:ram_7E0012
    cpx #$0010
    bcc @loc_C1FDFD
    jsl WorldMap_DrawRoamingSprite
@loc_C1FE3D:
    rep #$20
    tya
    eor #$FFFF
    sec
    adc #$0150
    lsr a
    lsr a
    tax
@loc_C1FE4A:
    lda #$E0FF
    sta a:oamBuffer,y
    iny
    iny
    iny
    iny
    dex
    bne @loc_C1FE4A
    rtl

; Adds the sprites of the world-map objects (World_ObjectSpriteLists).
World_AddObjectSprites:
    inx
    inx
    sta z:ram_7E0002
    .a16
    cmp #$8000
    ror a
    clc
    adc z:ram_7E0002
    eor #$FFFF
    sec
    adc #$0080
    sta z:ram_7E0002
    lda #$0080
    bit z:ram_7E0000
    beq @loc_C1FE7D
    lda #$0004
    sta z:ram_7E0004
    lda #$FFF0
    bra @loc_C1FE85
@loc_C1FE7D:
    lda #$0003
    sta z:ram_7E0004
    lda #$FFF4
@loc_C1FE85:
    clc
    adc z:ram_7E0002
    sta z:ram_7E0002
    cmp #$0100
    bcc @loc_C1FEC7
    cmp #$FFF8
    bcc @loc_C1FED8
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
    beq @loc_C1FEBA
    cmp #$04
    beq @loc_C1FEB6
    cmp #$08
    beq @loc_C1FEB2
    lda #$40
    bra @loc_C1FEBC
@loc_C1FEB2:
    lda #$10
    bra @loc_C1FEBC
@loc_C1FEB6:
    lda #$04
    bra @loc_C1FEBC
@loc_C1FEBA:
    lda #$01
@loc_C1FEBC:
    ply
    ora a:oamHighBuffer,y
    sta a:oamHighBuffer,y
    rep #$20
    .a16
    ply
    pla
@loc_C1FEC7:
    ora #$1000
    sta a:oamBuffer,y
    lda f:$010000,x
    sta a:oamBuffer+2,y
    iny
    iny
    iny
    iny
@loc_C1FED8:
    inx
    inx
    lda #$0008
    dec z:ram_7E0004
    bne @loc_C1FE85
    rts

World_ObjectSpriteLists:
    ; 8 pointers to sprite lists
    .addr .loword(data_C1FEF2)
    .addr .loword(data_C1FEF2+8)
    .addr .loword(data_C1FEF2+18)
    .addr .loword(data_C1FEF2+26)
    .addr .loword(data_C1FEF2+36)
    .addr .loword(data_C1FEF2+44)
    .addr .loword(data_C1FEF2+54)
    .addr .loword(data_C1FEF2+62)

data_C1FEF2:
    .word $0000, $3104, $3100, $7104, $0080, $3104, $3100, $3101
    .word $7104, $0100, $3104, $3101, $7104, $0180, $3104, $3102
    .word $3101, $7104, $0200, $3104, $3102, $7104, $0280, $3104
    .word $3102, $3103, $7104, $0300, $3104, $3103, $7104, $0380
    .word $3104, $3100, $3103, $7104

; Restores the screen after a menu.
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
    lda z:ram_7E001F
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
    sta z:ram_7E001F
    plb
    rts

; Reloads the screen state (graphics and registers).
Screen_ReloadState:
    stz a:HDMAEN
    stz z:hdmaenShadow
    lda z:ram_7E0020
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
    lda z:ram_7E0091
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
    bpl @loc_C1FFF4
    rep #$20
    .a16
    jsl Setup_RunPhase2Far
@loc_C1FFF4:
    rep #$20
    lda z:ram_7E0027
    sta a:bgPaletteShadow
    sta f:bgPaletteCopy
    rts
