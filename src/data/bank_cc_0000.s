; data/bank_cc_0000.s
; CC:0000-CC:0900
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CC"

.export Tilesets_Data_CC

Tilesets_Data_CC:
    .incbin "assets/maps/tilesets_CC.bin"
