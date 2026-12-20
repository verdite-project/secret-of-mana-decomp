; data/bank_d0_deec.s
; D0:DEEC-D1:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export data_D0FFD0, data_D0FFF0

    .incbin "rom/D0DEEC.bin", $0, $20E4

data_D0FFD0:
    .incbin "rom/D0DEEC.bin", $20E4, $20

data_D0FFF0:
    .incbin "rom/D0DEEC.bin", $2104, $10
