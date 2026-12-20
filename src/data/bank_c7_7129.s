; data/bank_c7_7129.s
; C7:7129-C8:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export data_C77135, data_C77136, data_C7713B, data_C7713C, data_C77141, data_C77147, data_C77148
.export data_C7714D, data_C77153, data_C77154, data_C77159, data_C77161, data_C77169, data_C7716A
.export data_C77259, data_C7725A, data_C77299, data_C774B2, data_C777E5, data_C77805
.export Text_StatusScreen, data_C778D4, data_C7795F, data_C77A28, data_C77A8E, data_C77A9A
.export data_C77AA3, data_C77AAC, data_C77AB5, data_C77AC1, data_C77ACB, data_C77AD2, data_C77ADC
.export data_C77AE2, data_C77AEC, data_C77AF3, data_C77AFC, data_C77B07, data_C77B13, data_C77B1B
.export data_C77B6A, data_C77BB7, data_C7D000, data_C7FBE0, data_C7FBE1

    .incbin "rom/C77129.bin", $0, $C

data_C77135:
    .incbin "rom/C77129.bin", $C, $1

data_C77136:
    .incbin "rom/C77129.bin", $D, $5

data_C7713B:
    .incbin "rom/C77129.bin", $12, $1

data_C7713C:
    .incbin "rom/C77129.bin", $13, $5

data_C77141:
    .incbin "rom/C77129.bin", $18, $6

data_C77147:
    .incbin "rom/C77129.bin", $1E, $1

data_C77148:
    .incbin "rom/C77129.bin", $1F, $5

data_C7714D:
    .incbin "rom/C77129.bin", $24, $6

data_C77153:
    .incbin "rom/C77129.bin", $2A, $1

data_C77154:
    .incbin "rom/C77129.bin", $2B, $5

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
    .incbin "assets/event/status_text.bin", $0, $88

data_C778D4:
    .incbin "assets/event/status_text.bin", $88, $8B

data_C7795F:
    .incbin "assets/event/status_text.bin", $113, $C9

data_C77A28:
    .incbin "assets/event/status_text.bin", $1DC, $66

data_C77A8E:
    .incbin "assets/event/status_text.bin", $242, $C

data_C77A9A:
    .incbin "assets/event/status_text.bin", $24E, $9

data_C77AA3:
    .incbin "assets/event/status_text.bin", $257, $9

data_C77AAC:
    .incbin "assets/event/status_text.bin", $260, $9

data_C77AB5:
    .incbin "assets/event/status_text.bin", $269, $C

data_C77AC1:
    .incbin "assets/event/status_text.bin", $275, $A

data_C77ACB:
    .incbin "assets/event/status_text.bin", $27F, $7

data_C77AD2:
    .incbin "assets/event/status_text.bin", $286, $A

data_C77ADC:
    .incbin "assets/event/status_text.bin", $290, $6

data_C77AE2:
    .incbin "assets/event/status_text.bin", $296, $A

data_C77AEC:
    .incbin "assets/event/status_text.bin", $2A0, $7

data_C77AF3:
    .incbin "assets/event/status_text.bin", $2A7, $9

data_C77AFC:
    .incbin "assets/event/status_text.bin", $2B0, $B

data_C77B07:
    .incbin "assets/event/status_text.bin", $2BB, $C

data_C77B13:
    .incbin "assets/event/status_text.bin", $2C7, $8

data_C77B1B:
    .incbin "assets/event/status_text.bin", $2CF, $4F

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
