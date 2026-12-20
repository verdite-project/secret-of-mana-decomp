; data/bank_c5_0000.s
; C5:0000-C6:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C5"

.export Sound_SongData_C5

Sound_SongData_C5:
    .incbin "assets/sound/bulk_C5.bin"
