; data/bank_c8_eff0.s
; C8:EFF0-C9:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C8_2"

.export Tilesets_Data_C8

    .res 16, $FF

Tilesets_Data_C8:
    .incbin "assets/maps/tilesets_C8.bin"
