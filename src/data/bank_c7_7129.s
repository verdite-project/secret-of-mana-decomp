; data/bank_c7_7129.s
; C7:7129-C8:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export data_C77135, data_C77136, data_C7713B, data_C7713C, data_C77141, data_C77147, data_C77148
.export data_C7714D, data_C77153, data_C77154, data_C77159, data_C77161, data_C77169, data_C7716A
.export data_C77259, data_C7725A, data_C77299, Text_MenuLabels, data_C776AF, data_C776D1
.export data_C776E3, data_C776F5, data_C77765, data_C777C7, data_C777D1, data_C777E5, data_C77805
.export Text_StatusScreen, data_C77BB7, BootProgram_Lz, BootData_Lz, data_C7C1C0, SetupFrames_C7
.export data_C7FB00, Mode7Scene_StripSprites, data_C7FBE0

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
    .incbin "assets/event/menu_labels.bin"
    .incbin "rom/C774EA.bin", $0, $1C5

data_C776AF:
    .incbin "rom/C774EA.bin", $1C5, $22

data_C776D1:
    .incbin "rom/C774EA.bin", $1E7, $12

data_C776E3:
    .incbin "rom/C774EA.bin", $1F9, $12

data_C776F5:
    .incbin "rom/C774EA.bin", $20B, $70

data_C77765:
    .incbin "rom/C774EA.bin", $27B, $62

data_C777C7:
    .incbin "rom/C774EA.bin", $2DD, $A

data_C777D1:
    .incbin "rom/C774EA.bin", $2E7, $14

data_C777E5:
    .incbin "rom/C774EA.bin", $2FB, $20

data_C77805:
    .incbin "rom/C774EA.bin", $31B, $47

Text_StatusScreen:
    .incbin "assets/event/status_text.bin"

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

SetupFrames_C7:
    .incbin "assets/setup/frames_c7.bin"
    .incbin "rom/C7FA22.bin"

data_C7FB00:
    .incbin "assets/gfx/world/compass_tiles_C7FB00.bin"

Mode7Scene_StripSprites:
    .incbin "assets/misc/mode7_scene_sprites.bin"
    .incbin "rom/C7FBD0.bin"

data_C7FBE0:
    .incbin "assets/gfx/ui/menu_colours_C7FBE0.bin"

data_C7FC00:
    .incbin "assets/gfx/ui/menu_bg_C7FC00.bin"
