; data/bank_dc_fa8f.s
; DC:FA8F-DD:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DC"

.export data_DCFC8E, data_DCFE8A, data_DCFEA8, data_DCFF80

    .incbin "rom/DCFA8F.bin"
    .res 36, $FF
    .incbin "rom/DCFC05.bin", $0, $89

data_DCFC8E:
    .incbin "rom/DCFC05.bin", $89, $1FC

data_DCFE8A:
    .incbin "rom/DCFC05.bin", $285, $1E

data_DCFEA8:
    .incbin "rom/DCFC05.bin", $2A3, $D8

data_DCFF80:
    .incbin "rom/DCFC05.bin", $37B, $80
