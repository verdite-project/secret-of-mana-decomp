; data/bank_d9_fe12.s
; D9:FE12-DA:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D9"

.export data_D9FE12, data_D9FEF4, data_D9FF08

data_D9FE12:
    .incbin "rom/D9FE12.bin", $0, $E2

data_D9FEF4:
    .incbin "rom/D9FE12.bin", $E2, $14

data_D9FF08:
    .incbin "rom/D9FE12.bin", $F6, $D7
    .res 33, $00
