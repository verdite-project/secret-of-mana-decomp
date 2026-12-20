; data/bank_c4_0000.s
; C4:0000-C5:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C4"

.export Sound_SampleData_C4

Sound_SampleData_C4:
    .incbin "assets/sound/bulk_C4.bin"
