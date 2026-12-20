; data/bank_cd_0000.s
; CD:0000-CE:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CD"

.export data_CD0000, data_CD0002, data_CD0004

data_CD0000:
    .incbin "rom/CD0000.bin", $0, $2

data_CD0002:
    .incbin "rom/CD0000.bin", $2, $2

data_CD0004:
    .incbin "rom/CD0000.bin", $4, $710
    .res 240, $FF
    .incbin "rom/CD0804.bin"
