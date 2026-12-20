; data/bank_cb_0000.s
; CB:0000-CC:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CB"

.export Tilesets_PropertiesAndData, data_CB0002, data_CB0400, data_CB4000, data_CB4002

Tilesets_PropertiesAndData:
    .incbin "assets/maps/tilesets_CB.bin", $0, $2

data_CB0002:
    .incbin "assets/maps/tilesets_CB.bin", $2, $3FE

data_CB0400:
    .incbin "assets/maps/tilesets_CB.bin", $400, $3C00

data_CB4000:
    .incbin "assets/maps/tilesets_CB.bin", $4000, $2

data_CB4002:
    .incbin "assets/maps/tilesets_CB.bin", $4002, $BFFE
