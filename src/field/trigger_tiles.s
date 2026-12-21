; field/trigger_tiles.s
; C2:B517-C2:B59D  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Map_AddTriggerTileLayer1, Map_AddTriggerTileLayer2

; Gives a layer 1 trigger tile its own number for Map_NumberTriggerTiles: copies the 4-byte property entry
; (layer1TileProps + X) and the 8-byte metatile (layer1Metatiles + 2X) to entry $C0 + n (n =
; triggerCopyOffset / 4), writes $C0 + n to the map cell (triggerRowPtr),Y and adds 4 to triggerCopyOffset.
; In: X = tile number * 4 (16-bit), Y = cell; DB = $7F. Leaves 16-bit A, X doubled. RTL.
Map_AddTriggerTileLayer1:
    phy
    ldy z:triggerCopyOffset
    lda a:.loword(layer1TileProps),x
    sta a:.loword(layer1TileProps+768),y
    lda a:.loword(layer1TileProps+2),x
    sta a:.loword(layer1TileProps+770),y
    txa
    asl a
    tax
    tya
    asl a
    tay
    lda a:.loword(layer1Metatiles),x
    sta a:.loword(layer1Metatiles+1536),y
    lda a:.loword(layer1Metatiles+2),x
    sta a:.loword(layer1Metatiles+1538),y
    lda a:.loword(layer1Metatiles+4),x
    sta a:.loword(layer1Metatiles+1540),y
    lda a:.loword(layer1Metatiles+6),x
    sta a:.loword(layer1Metatiles+1542),y
    ply
    sep #$20
    .a8
    lda z:triggerCopyOffset
    lsr a
    lsr a
    ora #$C0
    sta (triggerRowPtr),y
    rep #$20
    .a16
    lda z:triggerCopyOffset
    clc
    adc #$0004
    sta z:triggerCopyOffset
    rtl

; Layer 2 version of Map_AddTriggerTileLayer1 (layer2TileProps, layer2Metatiles). RTL.
Map_AddTriggerTileLayer2:
    phy
    ldy z:triggerCopyOffset
    lda a:.loword(layer2TileProps),x
    sta a:.loword(layer2TileProps+768),y
    lda a:.loword(layer2TileProps+2),x
    sta a:.loword(layer2TileProps+770),y
    txa
    asl a
    tax
    tya
    asl a
    tay
    lda a:.loword(layer2Metatiles),x
    sta a:.loword(layer2Metatiles+1536),y
    lda a:.loword(layer2Metatiles+2),x
    sta a:.loword(layer2Metatiles+1538),y
    lda a:.loword(layer2Metatiles+4),x
    sta a:.loword(layer2Metatiles+1540),y
    lda a:.loword(layer2Metatiles+6),x
    sta a:.loword(layer2Metatiles+1542),y
    ply
    sep #$20
    .a8
    lda z:triggerCopyOffset
    lsr a
    lsr a
    ora #$C0
    sta (triggerRowPtr),y
    rep #$20
    .a16
    lda z:triggerCopyOffset
    clc
    adc #$0004
    sta z:triggerCopyOffset
    rtl
