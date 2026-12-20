; data/bank_d9_0000.s
; D9:0000-D9:FC00
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D9"

.export Math_SineQuarterBytes, SetupObj_DirKeepMasks, SetupObj_MapBoxSizes, SetupObj_BodyBoxes
.export SetupObj_OamHighBitA, SetupObj_OamHighBitB, SetupObj_CellVramTiles

Gfx_ObjTiles_Type0D:
    .incbin "assets/gfx/sprites/D90000.bin"

Gfx_ObjTiles_Type02:
    .incbin "assets/gfx/sprites/D90500.bin"

Gfx_ObjTiles_Type2D:
    .incbin "assets/gfx/sprites/D91740.bin"

Gfx_ObjTiles_Type16:
    .incbin "assets/gfx/sprites/D91DC0.bin"

Gfx_ObjTiles_Type48:
    .incbin "assets/gfx/sprites/D93140.bin"

Gfx_ObjTiles_Type03:
    .incbin "assets/gfx/sprites/D94D00.bin"

Gfx_ObjTiles_Type17:
    .incbin "assets/gfx/sprites/D95FC0.bin"

Gfx_ObjTiles_Type00:
    .incbin "assets/gfx/sprites/D96540.bin"

Gfx_ObjTiles_TypeFD:
    .incbin "assets/gfx/sprites/D96FC0.bin"

Gfx_ObjTiles_TypeFE:
    .incbin "assets/gfx/sprites/D97400.bin"

Gfx_ObjTiles_TypeFF:
    .incbin "assets/gfx/sprites/D97840.bin"
    .res 64, $00

Math_SineQuarterBytes:
    .incbin "assets/misc/setup_shapes.bin", $0, $100

SetupObj_DirKeepMasks:
    .incbin "assets/misc/setup_shapes.bin", $100, $5

SetupObj_MapBoxSizes:
    .incbin "assets/misc/setup_shapes.bin", $105, $24

SetupObj_BodyBoxes:
    .incbin "assets/misc/setup_shapes.bin", $129, $24

SetupObj_OamHighBitA:
    .incbin "assets/misc/setup_shapes.bin", $14D, $4

SetupObj_OamHighBitB:
    .incbin "assets/misc/setup_shapes.bin", $151, $4

SetupObj_CellVramTiles:
    .incbin "assets/misc/setup_shapes.bin", $155, $9A
    .res 49, $00

Gfx_ObjTiles_Type0C:
    .incbin "assets/gfx/sprites/D98000.bin"

Gfx_ObjTiles_Type24:
    .incbin "assets/gfx/sprites/D98EC0.bin"

Gfx_ObjTiles_Type32:
    .incbin "assets/gfx/sprites/D99B00.bin"

Gfx_ObjTiles_Type37:
    .incbin "assets/gfx/sprites/D99E80.bin"

Gfx_ObjTiles_Type34:
    .incbin "assets/gfx/sprites/D9A880.bin"

Gfx_ObjTiles_Type19:
    .incbin "assets/gfx/sprites/D9B480.bin"

Gfx_ObjTiles_Type1F:
    .incbin "assets/gfx/sprites/D9B880.bin"

Gfx_ObjTiles_Type1B:
    .incbin "assets/gfx/sprites/D9D3C0.bin"

Gfx_ObjTiles_Type12:
    .incbin "assets/gfx/sprites/D9E580.bin"

Gfx_ObjTiles_Type55:
    .incbin "assets/gfx/sprites/D9F680.bin"

Gfx_ObjTiles_TypeF9:
    .incbin "assets/gfx/sprites/D9F700.bin"
    .res 96, $00
