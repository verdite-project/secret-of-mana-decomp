; data/bank_d5_0000.s
; D5:0000-D6:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D5"

.export Gfx_ObjTiles_Type2E, Gfx_ObjTiles_Type3F

Gfx_ObjTiles_Type2E:
    .incbin "assets/gfx/sprites/D50000.bin"

Gfx_ObjTiles_Type3F:
    .incbin "assets/gfx/sprites/D58000.bin"
