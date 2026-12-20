; data/bank_cf_ffa0.s
; CF:FFA0-D0:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CF"

Multitap_Signature2:
    .incbin "assets/misc/multitap_str2.bin"
    .incbin "rom/CFFFD3.bin"
