; data/bank_c7_0000.s
; C7:0000-C7:5000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export data_C70000

data_C70000:
    .incbin "rom/C70000.bin"
    .res 3451, $FF
