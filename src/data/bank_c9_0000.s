; data/bank_c9_0000.s
; C9:0000-C9:FD80
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C9"

.export EventScripts_Low

EventScripts_Low:
    .incbin "assets/event/event_c9.bin"
