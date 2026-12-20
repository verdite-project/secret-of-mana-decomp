; data/map_tiles_de.s
; DE:0000-DF:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DE"

Gfx_MapTiles4bppPart3:
    .incbin "assets/gfx/bg/DE0000.bin"
    .res 1024, $FF

Gfx_MapTiles4bppPart4:
    .incbin "assets/gfx/bg/DE7460.bin"
