; data/bank_cf_0000.s
; CF:0000-CF:FE00
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CF"

.export MapPieces_Data_CF

MapPieces_Data_CF:
    .incbin "assets/maps/pieces_CF.bin"
