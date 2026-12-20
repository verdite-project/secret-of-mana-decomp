; data/bank_cb_0000.s
; CB:0000-CC:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CB"

.export Tilesets_PropertiesAndData

Tilesets_PropertiesAndData:
    .incbin "assets/maps/tilesets_CB.bin"
