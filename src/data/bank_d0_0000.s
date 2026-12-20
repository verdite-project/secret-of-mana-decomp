; data/bank_d0_0000.s
; D0:0000-D0:4C82
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export Ai_TypeTable, data_D00001, data_D00009, data_D0000F, data_D01000, data_D01003, data_D01004
.export data_D01C00, data_D01C01, data_D01C03, data_D01C04, data_D01C06, data_D01C08, data_D01C09
.export data_D01C0A, data_D01C0B, data_D01C0C, data_D01C0E, data_D01C10, data_D01C12, data_D01C14
.export data_D01C17, data_D01C19, data_D01C1A, data_D01C1B, data_D02A80, data_D02A82, data_D02AA0
.export data_D02AA1, data_D02AA2, data_D02AA4, data_D02AA6, data_D02AD8, data_D02ADF, data_D03A50
.export data_D03A51, data_D03A52, data_D03A53, data_D03A54, data_D03ED0, data_D03ED1, data_D03ED5
.export data_D04152, data_D04157, data_D04158, data_D0415A, data_D0415C, data_D04210, data_D04212
.export data_D04213, data_D04214, data_D04215, data_D04216, data_D04217, data_D04B58, data_D04B5A

Ai_TypeTable:
    .incbin "assets/vm/ai_types.bin", $0, $1

data_D00001:
    .incbin "assets/vm/ai_types.bin", $1, $8

data_D00009:
    .incbin "assets/vm/ai_types.bin", $9, $6

data_D0000F:
    .incbin "assets/vm/ai_types.bin", $F, $FF1

data_D01000:
    .incbin "rom/D01000.bin", $0, $3

data_D01003:
    .incbin "rom/D01000.bin", $3, $1

data_D01004:
    .incbin "rom/D01000.bin", $4, $BFC

data_D01C00:
    .incbin "rom/D01000.bin", $C00, $1

data_D01C01:
    .incbin "rom/D01000.bin", $C01, $2

data_D01C03:
    .incbin "rom/D01000.bin", $C03, $1

data_D01C04:
    .incbin "rom/D01000.bin", $C04, $2

data_D01C06:
    .incbin "rom/D01000.bin", $C06, $2

data_D01C08:
    .incbin "rom/D01000.bin", $C08, $1

data_D01C09:
    .incbin "rom/D01000.bin", $C09, $1

data_D01C0A:
    .incbin "rom/D01000.bin", $C0A, $1

data_D01C0B:
    .incbin "rom/D01000.bin", $C0B, $1

data_D01C0C:
    .incbin "rom/D01000.bin", $C0C, $2

data_D01C0E:
    .incbin "rom/D01000.bin", $C0E, $2

data_D01C10:
    .incbin "rom/D01000.bin", $C10, $2

data_D01C12:
    .incbin "rom/D01000.bin", $C12, $2

data_D01C14:
    .incbin "rom/D01000.bin", $C14, $3

data_D01C17:
    .incbin "rom/D01000.bin", $C17, $2

data_D01C19:
    .incbin "rom/D01000.bin", $C19, $1

data_D01C1A:
    .incbin "rom/D01000.bin", $C1A, $1

data_D01C1B:
    .incbin "rom/D01000.bin", $C1B, $E65

data_D02A80:
    .incbin "rom/D01000.bin", $1A80, $2

data_D02A82:
    .incbin "rom/D01000.bin", $1A82, $1E

data_D02AA0:
    .incbin "rom/D01000.bin", $1AA0, $1

data_D02AA1:
    .incbin "rom/D01000.bin", $1AA1, $1

data_D02AA2:
    .incbin "rom/D01000.bin", $1AA2, $2

data_D02AA4:
    .incbin "rom/D01000.bin", $1AA4, $2

data_D02AA6:
    .incbin "rom/D01000.bin", $1AA6, $32

data_D02AD8:
    .incbin "rom/D01000.bin", $1AD8, $7

data_D02ADF:
    .incbin "rom/D01000.bin", $1ADF, $A41
    .res 1296, $FF
    .incbin "rom/D03A30.bin", $0, $20

data_D03A50:
    .incbin "rom/D03A30.bin", $20, $1

data_D03A51:
    .incbin "rom/D03A30.bin", $21, $1

data_D03A52:
    .incbin "rom/D03A30.bin", $22, $1

data_D03A53:
    .incbin "rom/D03A30.bin", $23, $1

data_D03A54:
    .incbin "rom/D03A30.bin", $24, $1A0
    .res 220, $FF
    .incbin "rom/D03CD0.bin", $0, $200

data_D03ED0:
    .incbin "rom/D03CD0.bin", $200, $1

data_D03ED1:
    .incbin "rom/D03CD0.bin", $201, $4

data_D03ED5:
    .incbin "rom/D03CD0.bin", $205, $27D

data_D04152:
    .incbin "rom/D03CD0.bin", $482, $5

data_D04157:
    .incbin "rom/D03CD0.bin", $487, $1

data_D04158:
    .incbin "rom/D03CD0.bin", $488, $2

data_D0415A:
    .incbin "rom/D03CD0.bin", $48A, $2

data_D0415C:
    .incbin "rom/D03CD0.bin", $48C, $B4

data_D04210:
    .incbin "rom/D03CD0.bin", $540, $2

data_D04212:
    .incbin "rom/D03CD0.bin", $542, $1

data_D04213:
    .incbin "rom/D03CD0.bin", $543, $1

data_D04214:
    .incbin "rom/D03CD0.bin", $544, $1

data_D04215:
    .incbin "rom/D03CD0.bin", $545, $1

data_D04216:
    .incbin "rom/D03CD0.bin", $546, $1

data_D04217:
    .incbin "rom/D03CD0.bin", $547, $941

data_D04B58:
    .incbin "rom/D03CD0.bin", $E88, $2

data_D04B5A:
    .incbin "rom/D03CD0.bin", $E8A, $128
