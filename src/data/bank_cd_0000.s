; data/bank_cd_0000.s
; CD:0000-CE:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CD"

.export MapPieces_TableAndData, data_CD0002, data_CD0004

MapPieces_TableAndData:
    .incbin "assets/maps/pieces_CD.bin", $0, $2

data_CD0002:
    .incbin "assets/maps/pieces_CD.bin", $2, $2

data_CD0004:
    .incbin "assets/maps/pieces_CD.bin", $4, $FFFC
