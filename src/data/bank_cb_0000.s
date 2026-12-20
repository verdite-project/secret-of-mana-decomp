; data/bank_cb_0000.s
; CB:0000-CC:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CB"

.export data_CB0000, data_CB0002, data_CB0400, data_CB4000, data_CB4002

data_CB0000:
    .incbin "rom/CB0000.bin", $0, $2

data_CB0002:
    .incbin "rom/CB0000.bin", $2, $1F6
    .res 520, $FF

data_CB0400:
    .incbin "rom/CB0400.bin"
    .res 194, $00
    .incbin "rom/CB0700.bin"
    .res 195, $00
    .incbin "rom/CB1000.bin"
    .res 194, $00
    .incbin "rom/CB1600.bin"
    .res 195, $00
    .incbin "rom/CB1D80.bin"
    .res 92, $00
    .incbin "rom/CB2090.bin"
    .res 194, $00
    .incbin "rom/CB2200.bin"
    .res 202, $00
    .incbin "rom/CB2380.bin"
    .res 192, $00
    .incbin "rom/CB2500.bin"
    .res 194, $00
    .incbin "rom/CB2680.bin"
    .res 194, $00
    .incbin "rom/CB2800.bin"
    .res 196, $00
    .incbin "rom/CB2981.bin"
    .res 192, $00
    .incbin "rom/CB2C80.bin"
    .res 383, $00
    .incbin "rom/CB303F.bin"
    .res 192, $00
    .incbin "rom/CB3100.bin"
    .res 195, $00
    .res 3072, $FF

data_CB4000:
    .incbin "rom/CB4000.bin", $0, $2

data_CB4002:
    .incbin "rom/CB4000.bin", $2, $3457
    .res 49, $00
    .incbin "rom/CB748A.bin"
    .res 121, $00
    .incbin "rom/CB969D.bin"
    .res 33, $00
    .incbin "rom/CBB65A.bin"
    .res 47, $00
    .incbin "rom/CBFC32.bin"
