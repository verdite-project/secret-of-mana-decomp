; data/bank_de_0000.s
; DE:0000-DF:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DE"

data_DE0000:
    .incbin "assets/gfx/bg/DE0000.bin"
    .res 1024, $FF

data_DE7460:
    .incbin "assets/gfx/bg/DE7460.bin"
