; data/bank_c7_0000.s
; C7:0000-C7:5000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export WorldMap_Rows_C7

WorldMap_Rows_C7:
    .incbin "assets/maps/world_rows_C7.bin"
