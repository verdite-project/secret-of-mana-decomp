; worldmap/hdma.s
; C2:ADAA-C2:AEF4  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export WorldMap_InitHdma, WorldMap_InitMarkerSprites

; World-map HDMA set-up (DB = $02 while it runs): copies WorldMap_HdmaSetup ($28 bytes) to
; the four 10-byte indirect tables perspM7AdHdma, perspM7BHdma, perspM7CHdma, perspRowHdma and the 8-byte register blocks of WorldMap_HdmaChannelRegs to DMA channels 0-5.
; In: 16-bit A, 8-bit X. DB preserved. RTL.
WorldMap_InitHdma:
    phb
    .i8
    ldx #$02
    phx
    plb
    ldx #$26
@copySetup:
    lda f:WorldMap_HdmaSetup,x
    sta a:perspM7AdHdma,x
    dex
    dex
    bpl @copySetup
    ldx #$06
@copyChannels:
    lda f:WorldMap_HdmaChannelRegs,x
    sta a:DMAP0,x
    lda f:WorldMap_HdmaChannelRegs+8,x
    sta a:DMAP1,x
    lda f:WorldMap_HdmaChannelRegs+16,x
    sta a:DMAP2,x
    lda f:WorldMap_HdmaChannelRegs+24,x
    sta a:DMAP3,x
    lda f:WorldMap_HdmaChannelRegs+32,x
    sta a:DMAP4,x
    lda f:WorldMap_HdmaChannelRegs+40,x
    sta a:DMAP5,x
    dex
    dex
    bpl @copyChannels
    plb
    rtl

; Loads the globe / flat-map marker sprites during forced blank: five 4bpp tiles from WorldMap_MarkerTileRows
; written straight to VRAM (word $7E00: plane-0 tile, plane-0 tile, plane-1 tile; word $7F00: two
; plane-0 tiles), then Oam_InitBuffers and Oam_DmaBuffer. Leaves 8-bit A/X. RTL.
WorldMap_InitMarkerSprites:
    sep #$20
    .a8
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    stz a:VMADDL
    lda #$7E
    sta a:VMADDH
    .i8
    ldx #$00
    jsr WorldMap_UploadMarkerTilePlane0
    jsr WorldMap_UploadMarkerTilePlane0
    jsr WorldMap_UploadMarkerTilePlane1
    stz a:VMADDL
    lda #$7F
    sta a:VMADDH
    jsr WorldMap_UploadMarkerTilePlane0
    jsr WorldMap_UploadMarkerTilePlane0
    jsr Oam_InitBuffers
    jsr Oam_DmaBuffer
    rtl

; Writes one 4bpp tile to VRAM (VMAIN = $80 set by the caller) with only bit plane 0 used: 8 bytes of
; WorldMap_MarkerTileRows at X as the low bytes of words 0-7, then 8 zero words. Out: X + 8. RTS.
WorldMap_UploadMarkerTilePlane0:
    .i8
    ldy #$00
@rowLoop:
    lda f:WorldMap_MarkerTileRows,x
    sta a:VMDATAL
    stz a:VMDATAH
    inx
    iny
    cpy #$08
    bcc @rowLoop
@clearLoop:
    stz a:VMDATAL
    stz a:VMDATAH
    dey
    bne @clearLoop
    rts

; Same as WorldMap_UploadMarkerTilePlane0 with the 8 bytes in bit plane 1 (high bytes of words 0-7).
; Out: X + 8. RTS.
WorldMap_UploadMarkerTilePlane1:
    .i8
    ldy #$00
@rowLoop:
    stz a:VMDATAL
    lda f:WorldMap_MarkerTileRows,x
    sta a:VMDATAH
    inx
    iny
    cpy #$08
    bcc @rowLoop
@clearLoop:
    stz a:VMDATAL
    stz a:VMDATAH
    dey
    bne @clearLoop
    rts

; Sets up oamBuffer for the globe / flat-map marker: all 128 sprites hidden (x/y = $FF/$E0), oamHighBuffer
; cleared and its first byte $AA (sprites 0-3 large), sprites 0-3 = tile $E0 of the second name table,
; priority 3, palette 7, flips none / h / v / both; OBSEL = $03 (not obselShadow), CGRAM colour $81 =
; $FFFF. Leaves 8-bit A/X/Y. RTS.
Oam_InitBuffers:
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$E0FF
@hideLoop:
    sta a:oamBuffer+OamEntry::posX,x
    inx
    inx
    inx
    inx
    cpx #$0200
    bcc @hideLoop
@clearHighLoop:
    stz a:oamBuffer+OamEntry::posX,x
    inx
    cpx #$0220
    bcc @clearHighLoop
    lda #$00AA
    sta a:oamHighBuffer
    lda #$3FE0
    sta a:oamBuffer+OamEntry::tile
    lda #$7FE0
    sta a:oamBuffer+$4+OamEntry::tile
    lda #$BFE0
    sta a:oamBuffer+$8+OamEntry::tile
    lda #$FFE0
    sta a:oamBuffer+$C+OamEntry::tile
    sep #$30
    .a8
    .i8
    lda #$03
    sta a:OBSEL
    lda #$81
    sta a:CGADD
    lda #$FF
    sta a:CGDATA
    sta a:CGDATA
    rts

; DMAs oamBuffer to OAM now (channel 7, $220 bytes); for forced blank. Leaves 8-bit A/X. RTS.
Oam_DmaBuffer:
    rep #$20
    .a16
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #DMAP_1REG | (<OAMDATA << 8)
    sta a:DMAP7
    lda #$0220
    sta a:DASL7
    sep #$20
    .a8
    .i8
    ldx #$00
    stx a:A1B7
    ldx #DMA_CH7
    stx a:MDMAEN
    rts

WorldMap_MarkerTileRows:
    .incbin "rom/C2AECC.bin"
