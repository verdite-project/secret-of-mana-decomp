; data/bank_dd_0000.s
; DD:0000-DE:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DD"

.export data_DD0000

data_DD0000:
    .incbin "assets/gfx/bg/DD0000.bin"
