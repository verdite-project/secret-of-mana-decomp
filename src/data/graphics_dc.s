; data/graphics_dc.s
; DC:0000-DC:E000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DC"

.export Gfx_ObjTiles_TypeDB

Gfx_ObjTiles_TypeDB:
    .incbin "assets/gfx/sprites/DC0000.bin"
    .res 128, $FF

Gfx_ObjTiles_TypeD3:
    .incbin "assets/gfx/sprites/DC01C0.bin"

Gfx_ObjTiles_TypeD2:
    .incbin "assets/gfx/sprites/DC04C0.bin"
    .res 960, $FF

Gfx_ObjTiles_TypeB9:
    .incbin "assets/gfx/sprites/DC0900.bin"

Gfx_ObjTiles_TypeBA:
    .incbin "assets/gfx/sprites/DC1280.bin"

Gfx_ObjTiles_TypeBC:
    .incbin "assets/gfx/sprites/DC1880.bin"

Gfx_ObjTiles_TypeBD:
    .incbin "assets/gfx/sprites/DC2200.bin"

Gfx_ObjTiles_TypeBE:
    .incbin "assets/gfx/sprites/DC2C80.bin"
    .res 1120, $00

Gfx_ObjTiles_TypeB4:
    .incbin "assets/gfx/sprites/DC3580.bin"

Gfx_ObjTiles_TypeE0:
    .incbin "assets/gfx/sprites/DC4700.bin"

Gfx_ObjTiles_TypeE1:
    .incbin "assets/gfx/sprites/DC4BC0.bin"

Gfx_ObjTiles_TypeE2:
    .incbin "assets/gfx/sprites/DC5240.bin"

Gfx_ObjTiles_Type88:
    .incbin "assets/gfx/sprites/DC5900.bin"

Gfx_ObjTiles_TypeEC:
    .incbin "assets/gfx/sprites/DC6100.bin"

Gfx_ObjTiles_Type54:
    .incbin "assets/gfx/sprites/DC6280.bin"

Gfx_ObjTiles_TypeCC:
    .incbin "assets/gfx/sprites/DC6640.bin"

Gfx_ObjTiles_TypeDF:
    .incbin "assets/gfx/sprites/DC69C0.bin"

Gfx_ObjTiles_TypeD4:
    .incbin "assets/gfx/sprites/DC6BC0.bin"

Gfx_ObjTiles_Type89:
    .incbin "assets/gfx/sprites/DC7880.bin"
    .res 416, $FF

Gfx_MapTiles4bpp:
    .incbin "assets/gfx/bg/DC7E60.bin"
