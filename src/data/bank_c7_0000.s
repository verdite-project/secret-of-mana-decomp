; data/bank_c7_0000.s
; C7:0000-C7:5000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export WorldMap_Rows_C7, data_C70001, data_C70002, data_C70003

WorldMap_Rows_C7:
    .incbin "assets/maps/world_rows_C7.bin", $0, $1

data_C70001:
    .incbin "assets/maps/world_rows_C7.bin", $1, $1

data_C70002:
    .incbin "assets/maps/world_rows_C7.bin", $2, $1

data_C70003:
    .incbin "assets/maps/world_rows_C7.bin", $3, $4FFD
