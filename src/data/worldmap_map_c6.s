; data/worldmap_map_c6.s
; C6:7D80-C7:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C6_2"

.export WorldMap_TileHighNibbles, Pal_World, WorldMap_RowBanks, WorldMap_RowPointers

WorldMap_TileHighNibbles:
    .incbin "assets/misc/world_tile_nibbles.bin"

Pal_World:
    .incbin "assets/gfx/world/palette.bin"

WorldMap_RowBanks:
    .incbin "assets/maps/world_row_banks.bin"

WorldMap_RowPointers:
    .incbin "assets/maps/world_row_pointers.bin"

WorldMap_Rows:
    .incbin "assets/maps/world_rows_C6.bin"
