; data/bank_c7_7129.s
; C7:7129-C8:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export data_C77159, data_C77161, data_C77169, data_C7716A, data_C77259, data_C7725A, data_C77299
.export data_C774B2, data_C777E5, data_C77805, data_C77B6A, data_C77BB7, data_C7D000, data_C7FBE0
.export data_C7FBE1

    .incbin "rom/C77129.bin", $0, $30

data_C77159:
    .incbin "rom/C77129.bin", $30, $8

data_C77161:
    .incbin "rom/C77129.bin", $38, $8

data_C77169:
    .incbin "rom/C77129.bin", $40, $1

data_C7716A:
    .incbin "rom/C77129.bin", $41, $EF

data_C77259:
    .incbin "rom/C77129.bin", $130, $1

data_C7725A:
    .incbin "rom/C77129.bin", $131, $3F

data_C77299:
    .incbin "rom/C77129.bin", $170, $7A

Text_MenuLabels:
    .incbin "assets/event/menu_labels.bin", $0, $19F

data_C774B2:
    .incbin "assets/event/menu_labels.bin", $19F, $38
    .incbin "rom/C774EA.bin", $0, $2FB

data_C777E5:
    .incbin "rom/C774EA.bin", $2FB, $20

data_C77805:
    .incbin "rom/C774EA.bin", $31B, $47

Text_StatusScreen:
    .incbin "assets/event/status_text.bin", $0, $31E

data_C77B6A:
    .incbin "assets/event/status_text.bin", $31E, $4D

data_C77BB7:
    .incbin "rom/C77BB7.bin"

BootProgram_Lz:
    .incbin "assets/lz/boot_program.lz"
    .incbin "rom/C7B464.bin"

BootData_Lz:
    .incbin "assets/lz/boot_data.lz"
    .incbin "rom/C7C1BD.bin"

data_C7C1C0:
    .incbin "assets/lz/lz_C7C1C0.lz"
    .incbin "rom/C7C4F5.bin", $0, $B0B

data_C7D000:
    .incbin "rom/C7C4F5.bin", $B0B, $2BE0

data_C7FBE0:
    .incbin "rom/C7C4F5.bin", $36EB, $1

data_C7FBE1:
    .incbin "rom/C7C4F5.bin", $36EC, $41F
