; data/bank_cc_0b5b.s
; CC:0B5B-CD:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CC"

.export data_CC0B5B, data_CC0B61, data_CC0B6F, Pal_Maps, data_CCE270, data_CCE272, data_CCE27E
.export data_CCE280, data_CCFD80

data_CC0B5B:
    .incbin "rom/CC0B5B.bin"

data_CC0B61:
    .addr .loword(sub_CC091D)
    .addr .loword(sub_CC095C)
    .addr .loword(sub_CC0997)
    .addr .loword(sub_CC0A2B)
    .addr .loword(sub_CC0A4D)
    .addr .loword(sub_CC0A85)
    .addr .loword(sub_CC0AA1)

data_CC0B6F:
    .addr .loword(sub_CC09CD)
    .addr .loword(sub_CC09E2)
    .addr .loword(sub_CC09E8)
    .addr .loword(sub_CC09F4)
    .addr .loword(sub_CC09FA)
    .incbin "rom/CC0B79.bin"

Pal_Maps:
    .incbin "assets/gfx/bg/palettes_CC8000.bin"

data_CCE270:
    .incbin "rom/CCE270.bin", $0, $2

data_CCE272:
    .incbin "rom/CCE270.bin", $2, $C

data_CCE27E:
    .incbin "rom/CCE270.bin", $E, $2

data_CCE280:
    .incbin "rom/CCE270.bin", $10, $85A
    .res 1318, $FF
    .incbin "rom/CCF000.bin"
    .res 477, $FF

data_CCFD80:
    .incbin "rom/CCFD80.bin"
