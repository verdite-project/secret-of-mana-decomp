; data/bank_df_0000.s
; DF:0000-E0:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DF"

.export Gfx_MapTiles3bpp, Gfx_MapTile2bpp

Gfx_MapTiles4bppPart5:
    .incbin "assets/gfx/bg/DF0000.bin"
    .res 192, $FF

Gfx_MapTiles3bpp:
    .incbin "assets/gfx/bg/DF6000_3bpp.bin"
    .res 8, $00

Gfx_MapTiles4bppPart6:
    .incbin "assets/gfx/bg/DF67A0.bin"
    .res 8, $FF

Gfx_MapTiles3bppPart2:
    .incbin "assets/gfx/bg/DF7728_3bpp.bin"

Gfx_MapTiles4bppPart7:
    .incbin "assets/gfx/bg/DFE520.bin"
    .res 192, $FF

Gfx_MapTile2bpp:
    .incbin "assets/gfx/bg/DFE7E0_2bpp.bin"

Gfx_MapTiles4bppPart8:
    .incbin "assets/gfx/bg/DFE800.bin"
