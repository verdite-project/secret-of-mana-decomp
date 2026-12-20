; data/bank_c8_0000.s
; C8:0000-C8:E0B0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C8"

.export data_C80000, data_C80001, data_C80002, data_C80003, data_C80100, data_C80102, data_C80104
.export data_C80105, data_C80107, data_C80340, data_C80400, data_C80401, data_C80441, data_C80600
.export data_C80602, data_C80800, data_C80802, data_C80803, data_C8087B, data_C81000, data_C81E6A
.export data_C82E00, data_C82E01, data_C82E02, data_C82E03, data_C83000, data_C83001, data_C83002
.export data_C84000, data_C85000, data_C85002, data_C87000, data_C87002

data_C80000:
    .incbin "rom/C80000.bin", $0, $1

data_C80001:
    .incbin "rom/C80000.bin", $1, $1

data_C80002:
    .incbin "rom/C80000.bin", $2, $1

data_C80003:
    .incbin "rom/C80000.bin", $3, $4D
    .res 176, $FF

data_C80100:
    .incbin "rom/C80100.bin", $0, $2

data_C80102:
    .incbin "rom/C80100.bin", $2, $2

data_C80104:
    .incbin "rom/C80100.bin", $4, $1

data_C80105:
    .incbin "rom/C80100.bin", $5, $2

data_C80107:
    .incbin "rom/C80100.bin", $7, $DA
    .res 351, $FF

data_C80340:
    .incbin "rom/C80340.bin"
    .res 33, $FF

data_C80400:
    .incbin "rom/C80400.bin", $0, $1

data_C80401:
    .incbin "rom/C80400.bin", $1, $40

data_C80441:
    .incbin "rom/C80400.bin", $41, $76
    .res 329, $FF

data_C80600:
    .incbin "rom/C80600.bin", $0, $2

data_C80602:
    .incbin "rom/C80600.bin", $2, $C0
    .res 318, $FF

data_C80800:
    .incbin "rom/C80800.bin", $0, $2

data_C80802:
    .incbin "rom/C80800.bin", $2, $1

data_C80803:
    .incbin "rom/C80800.bin", $3, $78

data_C8087B:
    .incbin "rom/C80800.bin", $7B, $483
    .res 770, $FF

data_C81000:
    .incbin "rom/C81000.bin"
    .res 210, $FF
    .incbin "rom/C81D98.bin", $0, $D2

data_C81E6A:
    .incbin "rom/C81D98.bin", $D2, $F96

data_C82E00:
    .incbin "rom/C81D98.bin", $1068, $1

data_C82E01:
    .incbin "rom/C81D98.bin", $1069, $1

data_C82E02:
    .incbin "rom/C81D98.bin", $106A, $1

data_C82E03:
    .incbin "rom/C81D98.bin", $106B, $135
    .res 200, $FF

data_C83000:
    .incbin "rom/C83000.bin", $0, $1

data_C83001:
    .incbin "rom/C83000.bin", $1, $1

data_C83002:
    .incbin "rom/C83000.bin", $2, $FFE

data_C84000:
    .incbin "rom/C83000.bin", $1000, $D98
    .res 32, $00
    .incbin "rom/C84DB8.bin"
    .res 130, $FF

data_C85000:
    .incbin "rom/C85000.bin", $0, $2

data_C85002:
    .incbin "rom/C85000.bin", $2, $1FFE

data_C87000:
    .incbin "rom/C85000.bin", $2000, $2

data_C87002:
    .incbin "rom/C85000.bin", $2002, $1FBC
    .res 66, $FF
    .incbin "rom/C89000.bin"
    .res 72, $FF
