; worldmap/marker_graphics.s
; C2:B75E-C2:BAD6  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export World_LoadMarkerGraphics, WorldMap_RoamerPieceLists, WorldMap_RoamerBlinkLists
.export WorldMap_RoamerPieceData

; Loads the world-map marker sprite graphics unless autoFlightActive with flightMode bits 1-2 clear:
; DMA of World_MarkerTiles ($200 bytes) to VRAM word $7800 (channel 7), and 16 words from
; World_MarkerPalette to spritePaletteShadow+$E2 (colours 1-15 of sprite palette 7; the 16th word,
; the first word after the palette, lands on oamBuffer+0). Leaves 16-bit X. RTL.
World_LoadMarkerGraphics:
    sep #$20
    .a8
    lda z:autoFlightActive
    beq @load
    lda z:flightMode
    and #$06
    beq @done
@load:
    rep #$10
    .i16
    lda #VMAIN_INCREMENT_HIGH
    sta a:VMAIN
    ldx #$7800
    stx a:VMADDL
    ldx #DMAP_2REGS | (<VMDATAL << 8)
    stx a:DMAP7
    ldx #.loword(World_MarkerTiles)
    stx a:A1TL7
    lda #^(World_MarkerTiles) | $C0
    sta a:A1B7
    ldx #$0200
    stx a:DASL7
    lda #DMA_CH7
    sta a:MDMAEN
    ldx #$001E
    rep #$20
    .a16
@copyPalette:
    lda f:World_MarkerPalette,x
    sta a:spritePaletteShadow+226,x
    dex
    dex
    bpl @copyPalette
@done:
    rtl

WorldMap_RoamerPieceLists:
    .addr .loword(WorldMap_RoamerPieceData)
    .addr .loword(WorldMap_RoamerPieceData+5)
    .addr .loword(WorldMap_RoamerPieceData+22)
    .addr .loword(WorldMap_RoamerPieceData+39)
    .addr .loword(WorldMap_RoamerPieceData+56)
    .addr .loword(WorldMap_RoamerPieceData+97)
    .addr .loword(WorldMap_RoamerPieceData+138)
    .addr .loword(WorldMap_RoamerPieceData+179)

WorldMap_RoamerBlinkLists:
    .addr .loword(WorldMap_RoamerPieceData+220)
    .addr .loword(WorldMap_RoamerPieceData+228)
    .addr .loword(WorldMap_RoamerPieceData+236)
    .addr .loword(WorldMap_RoamerPieceData+244)

World_MarkerPalette:
    .word $001C, $31CA, $2907, $1CC8, $4F5C, $42B6, $3A30, $31AB
    .word $02B7, $5B35, $466F, $2DAC, $18A6, $7761, $267B

; Piece records of the roaming world-map sprites, addressed by WorldMap_RoamerPieceLists and
; WorldMap_RoamerBlinkLists (WorldMap_DrawRoamingSprite).
WorldMap_RoamerPieceData:
    .byte $01, $FC, $FC, $80
    .byte $3F, $04, $FA, $FF
    .byte $8C, $3F, $FA, $FA
    .byte $8B, $3F, $FF, $FE
    .byte $8E, $3F, $FF, $FA
    .byte $8D, $3F, $04, $F9
    .byte $FF, $8C, $3F, $F9
    .byte $F9, $8B, $3F, $FF
    .byte $FF, $8E, $3F, $FF
    .byte $F9, $8D, $3F, $04
    .byte $00, $00, $8E, $3F
    .byte $00, $F8, $8D, $3F
    .byte $F8, $00, $8C, $3F
    .byte $F8, $F8, $8B, $3F
    .byte $0A, $FA, $FA, $84
    .byte $3F, $FA, $FF, $85
    .byte $3F, $FF, $02, $8A
    .byte $3F, $FF, $F6, $87
    .byte $3F, $FA, $F6, $83
    .byte $3F, $FA, $02, $86
    .byte $3F, $FF, $FA, $88
    .byte $3F, $FF, $FF, $89
    .byte $3F, $F5, $00, $82
    .byte $3F, $F5, $F8, $81
    .byte $3F, $0A, $00, $04
    .byte $8A, $3F, $00, $F4
    .byte $87, $3F, $FA, $04
    .byte $86, $3F, $FA, $F4
    .byte $83, $3F, $00, $FA
    .byte $88, $3F, $00, $FF
    .byte $89, $3F, $FA, $FF
    .byte $85, $3F, $FA, $FA
    .byte $84, $3F, $F4, $00
    .byte $82, $3F, $F4, $F8
    .byte $81, $3F, $0A, $F9
    .byte $06, $86, $3F, $F9
    .byte $FE, $85, $3F, $F9
    .byte $FA, $84, $3F, $F9
    .byte $F2, $83, $3F, $00
    .byte $06, $8A, $3F, $00
    .byte $FE, $89, $3F, $00
    .byte $FA, $88, $3F, $00
    .byte $F2, $87, $3F, $F2
    .byte $00, $82, $3F, $F2
    .byte $F8, $81, $3F, $0A
    .byte $F0, $00, $82, $3F
    .byte $F0, $F8, $81, $3F
    .byte $F8, $08, $86, $3F
    .byte $F8, $00, $85, $3F
    .byte $F8, $F8, $84, $3F
    .byte $F8, $F0, $83, $3F
    .byte $00, $08, $8A, $3F
    .byte $00, $00, $89, $3F
    .byte $00, $F8, $88, $3F
    .byte $00, $F0, $87, $3F
    .byte $F8, $00, $8F, $7F
    .byte $F8, $F8, $8F, $3F
    .byte $F9, $F8, $8F, $3F
    .byte $F9, $00, $8F, $7F
    .byte $F9, $F8, $8F, $BF
    .byte $F9, $00, $8F, $FF
    .byte $F8, $F8, $8F, $BF
    .byte $F8, $00, $8F, $FF

World_MarkerTiles:
    .incbin "assets/gfx/world/marker_tiles_C2B8D6.bin"
