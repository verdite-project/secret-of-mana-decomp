; data/bank_c6_0000.s
; C6:0000-C6:4000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C6"

.export Gfx_WorldMode7Tiles, data_C60001

Gfx_WorldMode7Tiles:
    .incbin "assets/gfx/world/mode7_tiles.bin", $0, $1

data_C60001:
    .incbin "assets/gfx/world/mode7_tiles.bin", $1, $1FFF

data_C62000:
    .incbin "assets/gfx/world/C62000.bin"

data_C63000:
    .incbin "assets/gfx/world/C63000.bin"
