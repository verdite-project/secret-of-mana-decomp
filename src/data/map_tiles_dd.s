; data/map_tiles_dd.s
; DD:0000-DE:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DD"

.export Gfx_MapTiles4bppPart2

Gfx_MapTiles4bppPart2:
    .incbin "assets/gfx/bg/DD0000.bin"
