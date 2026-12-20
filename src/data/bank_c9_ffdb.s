; data/bank_c9_ffdb.s
; C9:FFDB-CA:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C9"

.export data_C9FFDB, data_C9FFE1, data_C9FFEF

data_C9FFDB:
    .incbin "rom/C9FFDB.bin"

data_C9FFE1:
    .addr .loword(sub_C9FD9D)
    .addr .loword(sub_C9FDDC)
    .addr .loword(sub_C9FE17)
    .addr .loword(sub_C9FEAB)
    .addr .loword(sub_C9FECD)
    .addr .loword(sub_C9FF05)
    .addr .loword(sub_C9FF21)

data_C9FFEF:
    .addr .loword(sub_C9FE4D)
    .addr .loword(sub_C9FE62)
    .addr .loword(sub_C9FE68)
    .addr .loword(sub_C9FE74)
    .addr .loword(sub_C9FE7A)
    .incbin "rom/C9FFF9.bin"
