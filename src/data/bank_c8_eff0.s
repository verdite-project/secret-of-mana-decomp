; data/bank_c8_eff0.s
; C8:EFF0-C9:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C8"

    .incbin "rom/C8EFF0.bin"
    .res 298, $FF
