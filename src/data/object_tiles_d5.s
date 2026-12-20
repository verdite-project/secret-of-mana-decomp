; data/object_tiles_d5.s
; D5:0000-D6:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D5"

.export Gfx_ObjTiles_ShadowX1, Gfx_ObjTiles_ShadowX2

Gfx_ObjTiles_ShadowX1:
    .incbin "assets/gfx/sprites/D50000.bin"

Gfx_ObjTiles_ShadowX2:
    .incbin "assets/gfx/sprites/D58000.bin"
