; data/bank_c6_7d80.s
; C6:7D80-C7:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C6_2"

.export data_C67D80, WorldMap_RowBanks, WorldMap_RowPointers

data_C67D80:
    .incbin "rom/C67D80.bin"

Pal_World:
    .incbin "assets/gfx/world/palette.bin"

WorldMap_RowBanks:
    .incbin "assets/maps/world_row_banks.bin"

WorldMap_RowPointers:
    .incbin "assets/maps/world_row_pointers.bin"

WorldMap_Rows:
    .incbin "assets/maps/world_rows_C6.bin"
