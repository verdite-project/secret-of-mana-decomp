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
    sta z:$12
    lda z:$1C
    and #$3F
    asl a
    tax
    rep #$20
    .a16
    lda f:data_CCE27E,x
    sta z:$10
    lda f:data_CCE280,x
    sec
    sbc z:$10
    sta z:$14
    lda #$0000
    ldy #$00
    sta a:VMADDL
    lda #$1801
    sta a:DMAP7
@loc_C1F443:
    rep #$30
    .i16
    lda [$10],y
    iny
    iny
    phy
    jsr TileGfx_LoadRun
    rep #$30
    ply
    iny
    cpy z:$14
    bcc @loc_C1F443
    rts

; Loads one run of tile graphics: the top 3 bits of the run select a base from
; CC:E270 and a bit depth.
TileGfx_LoadRun:
    pha
    sep #$20
    .a8
    lda [$10],y
    stz z:$09
    inc a
    sta z:$08
    bne @loc_C1F464
    inc z:$09
@loc_C1F464:
    stz z:$04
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
    sta z:$00
    pla
    and #$20
    beq @loc_C1F480
    lda #$FF
@loc_C1F480:
    sta z:$01
    bra @loc_C1F49F
@loc_C1F484:
    cmp #$C0
    bcs @loc_C1F495
    and #$20
    beq @loc_C1F48E
    lda #$FF
@loc_C1F48E:
    sta z:$00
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
    stz z:$03
    lsr a
    ror z:$03
    lsr a
    ror z:$03
    sta z:$05
    lda z:$08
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
    adc z:$04
    sta a:A1TL7
    sep #$20
    .a8
    lda f:data_CCE272,x
    ora #$C0
    adc z:$06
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
    stz z:$03
    lsr a
    ror z:$03
    lsr a
    ror z:$03
    lsr a
    ror z:$03
    sta z:$05
    lda z:$08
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
    stz z:$04
    tay
    plp
    sep #$20
    lda f:data_CCE272,x
    ora #$C0
    adc #$00
    sta z:$06
    rep #$30
    .a16
@loc_C1F547:
    ldx #$0008
@loc_C1F54A:
    lda [$04],y
    sta a:VMDATAL
    iny
    bne @loc_C1F554
    inc z:$06
@loc_C1F554:
    iny
    bne @loc_C1F559
    inc z:$06
@loc_C1F559:
    dex
    bne @loc_C1F54A
    ldx #$0008
    lda z:$00
@loc_C1F561:
    sta a:VMDATAL
    dex
    bne @loc_C1F561
    dec z:$08
    bne @loc_C1F547
    rts
@loc_C1F56C:
    asl a
    asl a
    asl a
    sta z:$04
    asl a
    pha
    sep #$20
    .a8
    lda #$00
    adc #$00
    sta z:$06
    rep #$20
    .a16
    pla
    clc
    adc z:$04
    bcc @loc_C1F586
    inc z:$06
    clc
@loc_C1F586:
    adc f:Map_TileGraphicsLists,x
    stz z:$04
    tay
    sep #$20
    .a8
    lda f:data_CCE272,x
    ora #$C0
    adc z:$06
    sta z:$06
    rep #$30
    .a16
@loc_C1F59B:
    ldx #$0008
@loc_C1F59E:
    lda [$04],y
    sta a:VMDATAL
    iny
    bne @loc_C1F5A8
    inc z:$06
@loc_C1F5A8:
    iny
    bne @loc_C1F5AD
    inc z:$06
@loc_C1F5AD:
    dex
    bne @loc_C1F59E
    ldx #$0008
    sep #$20
    .a8
    lda z:$00
    xba
@loc_C1F5B8:
    sep #$20
    lda [$04],y
    rep #$20
    .a16
    sta a:VMDATAL
    iny
    bne @loc_C1F5C6
    inc z:$06
@loc_C1F5C6:
    dex
    bne @loc_C1F5B8
    dec z:$08
    bne @loc_C1F59B
    rts

; Loads the map's 8 animated tile pages ($80 bytes each from DC:8000) to VRAM $3600.
TileGfx_LoadAnimatedTiles:
    sep #$30
    .a8
    .i8
    ldx z:$1C
    lda f:data_C80400,x
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    tax
    sep #$20
    .a8
    lda #$00
    sta z:$00
@loc_C1F5E3:
    lda f:data_C80441,x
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
    lda z:$00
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
    inc z:$00
    lda z:$00
    cmp #$08
    bcc @loc_C1F5E3
    rts

; Loads the map's 7 BG palettes (15 colours each, CC:8000 + ($1B & $7F) * 210) into
; bgPaletteShadow from $0622.
Map_LoadBgPalettes:
    sep #$30
    .a8
    .i8
    lda z:$1B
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
    sta z:$00
    ldx a:RDMPYL
@loc_C1F657:
    lda f:data_CC8000,x
    sta a:bgPaletteShadow,y
    inx
    inx
    iny
    iny
    dec z:$00
    bne @loc_C1F657
    lda #$000F
    sta z:$00
    iny
    iny
    cpy #$0100
    bcc @loc_C1F657
    lda z:$E8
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
    sta z:$00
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
    lda z:$E8
    lsr a
    bcs @loc_C1F6D6
    rts
@loc_C1F6D6:
    sep #$10
    rep #$20
    .a16
    lda #$6C00
    sta a:A1TL7
    lda #$1801
    sta a:DMAP7
    lda #$0800
    sta a:DASL7
    ldx #$C6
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
    sta z:$02
    sep #$10
    ldx #$00
    txy
@loc_C1F715:
    lda z:$02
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
    lda z:$02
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
    lda z:$02
    clc
    adc #$0010
    sta z:$02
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
    lda #$7F00
    sta a:A1TL7
    lda #$1801
    sta a:DMAP7
    ldx #$D2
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
    sty z:$02
    ldx #$00
@loc_C1F7B1:
    rep #$20
    ldy #$00
@loc_C1F7B5:
    lda f:data_D27E70,x
    sta a:$FF10,y
    inx
    inx
    iny
    iny
    cpy #$10
    bcc @loc_C1F7B5
    phx
    jsr Bg3_ExpandShiftedTiles
    plx
    dec z:$02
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
    lda a:$FF00,x
    sta z:$00
    lsr z:$00
    rol a
    sta a:$FF00,y
    inx
    iny
    tya
    .a8
    and #$0F
    bne Gfx_RotateBytesLeft
    rts

; Shifts a run of bytes right by one bit, keeping the sign.
Gfx_ShiftBytesRightSigned:
    lda a:$FF00,x
    .a8
    cmp #$80
    ror a
    sta a:$FF00,y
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
    lda f:data_C67D80,x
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
    sta z:$04
    lda #$00
    tay
    sta z:$03
    sta z:$00
    sta z:$01
    sta a:VMADDL
    sta a:VMADDH
    lda #$C6
    sta z:$02
    lda #$80
    sta a:VMAIN
    ldx #$20
@loc_C1F877:
    lda [$00],y
    pha
    and #$0F
    ora z:$04
    sta a:VMDATAH
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:$04
    sta a:VMDATAH
    dex
    bne @loc_C1F899
    inc z:$03
    ldx z:$03
    lda a:bgPaletteShadow,x
    sta z:$04
    ldx #$20
@loc_C1F899:
    iny
    bne @loc_C1F877
    inc z:$01
    lda z:$01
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
    lda z:$8C
    beq @loc_C1F8BB
    lda z:$E3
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
    sta z:$00
    ldx #$7E00
    bit z:$E2
    bvc @loc_C1F901
    ldx #$4840
@loc_C1F901:
    ldy #$0002
    stz a:bgPaletteShadow
    stz a:$DE00
@loc_C1F90A:
    lda f:Gfx_WorldMode7Tiles,x
    sta a:bgPaletteShadow,y
    and #$FFE0
    sta a:$DE00,y
    iny
    iny
    dec z:$00
    bne @loc_C1F924
    iny
    iny
    lda #$000F
    sta z:$00
@loc_C1F924:
    inx
    inx
    cpy #$01E0
    bcc @loc_C1F90A
    sep #$20
    .a8
    lda #$01
    trb z:$F5
    lda #$C0
    trb z:$F4
    plb
    lda z:$8C
    beq @loc_C1F943
    lda z:$E3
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
    stz z:$00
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
    sta z:$00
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
    lda #$C6
    sta a:A1B7
    rep #$30
    .a16
    .i16
    lda #$4000
    sta a:VMADDL
    lda #$1801
    ldx #$2000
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
    .byte $0C

data_C1F9F3:
    .byte $00, $58

data_C1F9F5:
    .byte $C0, $01, $08, $E0, $58
    .byte $00, $01, $04, $60, $59
    .byte $80, $01, $0C, $00, $5C
    .byte $C0, $01, $08, $E0, $5C
    .byte $00, $01, $04, $60, $5D
    .byte $80, $01

; Reads VRAM back into WRAM for the world map.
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
    bit z:$E2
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
    bit z:$E2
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

sub_C1FAAF:
    lda z:$E3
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
    lda f:actors+3008,x
    sta f:actors+4032,x
    dex
    dex
    bpl @loc_C1FAC6
@loc_C1FAD2:
    rts
@loc_C1FAD3:
    rep #$30
    ldx #$003E
@loc_C1FAD8:
    lda f:actors+4032,x
    sta f:actors+3008,x
    dex
    dex
    bpl @loc_C1FAD8
    rts
@loc_C1FAE5:
    rep #$30
    ldx #$003E
@loc_C1FAEA:
    lda f:actors+4032,x
    pha
    lda f:actors+3008,x
    sta f:actors+4032,x
    pla
    sta f:actors+3008,x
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
    lda z:$F4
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
    sta a:$E08A
    lda #$3C08
    sta a:$E28A
    lda #$3E20
    sta a:$E48A
    lda #$0004
    sta z:$1E
    stz z:$1C
@loc_C1FB60:
    ldx #$0000
    jsr Actor_LoadAnimFrameTiles
    ldx #$0200
    jsr Actor_LoadAnimFrameTiles
    ldx #$0400
    jsr Actor_LoadAnimFrameTiles
    sep #$20
    .a8
    dec z:$1E
    bne @loc_C1FB60
    rts

; Loads the tiles of the actor's next animation frame: frame id from
; animListPtr[animStep], frame pointer from typeRecord+2 in frameBank.
; In: X = actor.
Actor_LoadAnimFrameTiles:
    sep #$20
    .a8
    lda #$0E
    sta a:$E06F,x
    stz a:$E08E,x
    lda #$D1
    sta z:$02
    lda a:.loword(actors+Actor::animStep),x
    rep #$20
    .a16
    and #$00FF
    asl a
    adc a:.loword(actors+Actor::animListPtr),x
    sta z:$00
    lda [$00]
    pha
    xba
    and #$00FF
    asl a
    sta z:$00
    pla
    sep #$20
    .a8
    and #$C0
    sta a:$E088,x
    lda a:.loword(actors+Actor::frameBank),x
    sta z:$02
    sta z:$12
    rep #$20
    .a16
    lda a:.loword(actors+Actor::typeRecord+2),x
    clc
    adc z:$00
    sta z:$00
    lda [$00]
    stx z:$14
    jsl Sprite_ParseFrameFar
    jsr Actor_DmaFrameTiles
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:$14
    inc a:.loword(actors+Actor::animStep),x
    lda a:$E08A,x
    clc
    adc #$28
    bit #$10
    beq @loc_C1FBD8
    adc #$10
@loc_C1FBD8:
    sta a:$E08A,x
    rts

; DMAs the frame's tile rows to the actor's VRAM slot.
Actor_DmaFrameTiles:
    rep #$30
    .a16
    .i16
    ldx z:$14
    ldy a:$E06E,x
    lda a:$E08A,x
    and #$01FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    sta z:$00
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
    inc z:$01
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
    lda z:$00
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
    sta z:$00
    ldy z:$1C
    lda a:$E083,x
    and #$000F
    cmp #$0004
    bcs @loc_C1FCE0
    cmp #$0003
    beq @loc_C1FCDA
    cmp #$0002
    beq @loc_C1FCCF
    lda #$7F7F
    sta a:$E094,x
    sta a:$E098,x
    sta a:$E09C,x
    bra @loc_C1FCE0
@loc_C1FCCF:
    lda #$7F7F
    sta a:$E098,x
    sta a:$E09C,x
    bra @loc_C1FCE0
@loc_C1FCDA:
    lda #$7F7F
    sta a:$E09C,x
@loc_C1FCE0:
    lda a:$E090,x
    sta a:$E700,y
    inx
    inx
    iny
    iny
    dec z:$00
    bne @loc_C1FCE0
    lda z:$1C
    clc
    adc #$0010
    sta z:$1C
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
    sta z:$00
    stz z:$01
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
    dec z:$00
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
    sta z:$29
    sta a:BGMODE
    lda #$51
    sta a:BG1SC
    lda #$39
    sta a:BG2SC
    lda z:$E8
    lsr a
    lda #$58
    bcc @loc_C1FD6E
    lda #$5C
@loc_C1FD6E:
    sta a:BG3SC
    stz a:BG4SC
    lda #$00
    and #$F0
    sta z:$02
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:$02
    sta a:BG12NBA
    lda #$40
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:BG34NBA
    lda z:$B8
    and #$F8
    cmp #$F8
    beq @loc_C1FD95
    rts
@loc_C1FD95:
    lda #$07
    sta z:$29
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
    ldx #$FB00
    stx a:A1TL7
    lda #$C7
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
    lda z:$F1
    bmi @loc_C1FE3D
    lda z:$8C
    bne @loc_C1FE3D
    stz z:$10
    stz z:$12
    stz a:oamHighBuffer+16
    stz a:oamHighBuffer+18
    ldx z:$12
@loc_C1FDFD:
    rep #$20
    lda f:World_ObjectSpriteLists,x
    tax
    lda f:$010000,x
    sta z:$00
    sec
    sbc z:$F6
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
    ldx z:$12
    inx
    inx
    stx z:$12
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
    sta z:$02
    .a16
    cmp #$8000
    ror a
    clc
    adc z:$02
    eor #$FFFF
    sec
    adc #$0080
    sta z:$02
    lda #$0080
    bit z:$00
    beq @loc_C1FE7D
    lda #$0004
    sta z:$04
    lda #$FFF0
    bra @loc_C1FE85
@loc_C1FE7D:
    lda #$0003
    sta z:$04
    lda #$FFF4
@loc_C1FE85:
    clc
    adc z:$02
    sta z:$02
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
    dec z:$04
    bne @loc_C1FE85
    rts

World_ObjectSpriteLists:
    ; 8 pointers to sprite lists
    .addr .loword(data_C1FEF2)
    .addr .loword(data_C1FEFA)
    .addr .loword(data_C1FF04)
    .addr .loword(data_C1FF0C)
    .addr .loword(data_C1FF16)
    .addr .loword(data_C1FF1E)
    .addr .loword(data_C1FF28)
    .addr .loword(data_C1FF30)

data_C1FEF2:
    .word $0000, $3104, $3100, $7104

data_C1FEFA:
    .word $0080, $3104, $3100, $3101, $7104

data_C1FF04:
    .word $0100, $3104, $3101, $7104

data_C1FF0C:
    .word $0180, $3104, $3102, $3101, $7104

data_C1FF16:
    .word $0200, $3104, $3102, $7104

data_C1FF1E:
    .word $0280, $3104, $3102, $3103, $7104

data_C1FF28:
    .word $0300, $3104, $3103, $7104

data_C1FF30:
    .word $0380, $3104, $3100, $3103, $7104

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
    lda z:$1F
    pha
    jsr Screen_ReloadState
    rep #$20
    .a16
    lda #$0F00
    sta z:$E6
    lda #$0101
    sta z:$E4
    sep #$20
    .a8
    lda #$01
    tsb z:$E2
    lda #$B1
    sta a:NMITIMEN
    pla
    sta z:$1F
    plb
    rts

; Reloads the screen state (graphics and registers).
Screen_ReloadState:
    stz a:HDMAEN
    stz z:$2C
    lda z:$20
    sta a:MOSAIC
    stz a:W34SEL
    stz a:WOBJSEL
    stz a:WBGLOG
    stz a:WOBJLOG
    lda z:$21
    sta a:TM
    lda z:$22
    sta a:TS
    stz a:TMW
    stz a:TSW
    .a8
    lda #$02
    sta a:CGWSEL
    lda z:$23
    sta a:CGADSUB
    stz a:COLDATA
    lda #$00
    sta a:WH0
    sta a:WH2
    lda #$FF
    sta a:WH1
    sta a:WH3
    lda z:$91
    sta a:OBSEL
    lda #$0F
    trb z:$E3
    lda z:$B0
    sta a:BG1HOFS
    stz a:BG1HOFS
    lda z:$B2
    sta a:BG1VOFS
    stz a:BG1VOFS
    lda #$B8
    sta a:HTIMEL
    stz a:HTIMEH
    lda #$C4
    sta a:VTIMEL
    stz a:VTIMEH
    stz z:$E8
    jsr Map_SetBgRegisters
    jsl Map_ReloadTileGraphics
    jsl Map_DrawFirstScreenFar
    jsl Hud_RebuildFar
    sep #$20
    bit z:$5C
    bpl @loc_C1FFF4
    rep #$20
    .a16
    jsl Setup_RunPhase2Far
@loc_C1FFF4:
    rep #$20
    lda z:$27
    sta a:bgPaletteShadow
    sta f:bgPaletteCopy
    rts
