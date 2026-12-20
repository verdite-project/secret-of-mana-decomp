; data/bank_cc_0000.s
; CC:0000-CC:0900
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CC"

    .incbin "rom/CC0000.bin"
    .res 33, $00
    .incbin "rom/CC08BB.bin"
