; data/map_pieces_ce.s
; CE:0000-CF:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CE"

.export MapPieces_Data_CE

MapPieces_Data_CE:
    .incbin "assets/maps/pieces_CE.bin"
