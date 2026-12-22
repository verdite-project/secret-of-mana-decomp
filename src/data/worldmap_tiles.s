; data/worldmap_tiles.s
; C6:0000-C6:4000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C6"

.export Gfx_WorldBgTiles, Gfx_WorldSpriteTiles

Gfx_WorldMode7Tiles:
    .incbin "assets/gfx/world/mode7_tiles.bin"

Gfx_WorldBgTiles:
    .incbin "assets/gfx/world/C62000.bin"

Gfx_WorldSpriteTiles:
    .incbin "assets/gfx/world/C63000.bin"
