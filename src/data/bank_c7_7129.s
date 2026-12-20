; data/bank_c7_7129.s
; C7:7129-C8:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export data_C77135, data_C77136, data_C7713B, data_C7713C, data_C77141, data_C77147, data_C77148
.export data_C7714D, data_C77153, data_C77154, data_C77159, data_C77161, data_C77169, data_C7716A
.export data_C77259, data_C7725A, data_C77299, Text_MenuLabels, data_C776AF, data_C776D1
.export data_C776E3, data_C776F5, data_C77703, data_C77765, data_C777C7, data_C777D1, data_C777E5
.export data_C77805, data_C7780A, Text_StatusScreen, data_C77BB7, BootProgram_Lz, BootData_Lz
.export data_C7C1C0, SetupFrames_C7, data_C7FB00, Mode7Scene_StripSprites, data_C7FBE0, data_C7FC00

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

data_C774EA:
    .incbin "rom/C774EA.bin", $0, $2

data_C774EC:
    .incbin "rom/C774EA.bin", $2, $6

data_C774F2:
    .incbin "rom/C774EA.bin", $8, $A

data_C774FC:
    .incbin "rom/C774EA.bin", $12, $A

data_C77506:
    .incbin "rom/C774EA.bin", $1C, $1C

data_C77522:
    .incbin "rom/C774EA.bin", $38, $16

data_C77538:
    .incbin "rom/C774EA.bin", $4E, $12

data_C7754A:
    .incbin "rom/C774EA.bin", $60, $E

data_C77558:
    .incbin "rom/C774EA.bin", $6E, $E

data_C77566:
    .incbin "rom/C774EA.bin", $7C, $18

data_C7757E:
    .incbin "rom/C774EA.bin", $94, $1D

data_C7759B:
    .incbin "rom/C774EA.bin", $B1, $10

data_C775AB:
    .incbin "rom/C774EA.bin", $C1, $26

data_C775D1:
    .incbin "rom/C774EA.bin", $E7, $35

data_C77606:
    .incbin "rom/C774EA.bin", $11C, $13

data_C77619:
    .incbin "rom/C774EA.bin", $12F, $31

data_C7764A:
    .incbin "rom/C774EA.bin", $160, $31

data_C7767B:
    .incbin "rom/C774EA.bin", $191, $15

data_C77690:
    .incbin "rom/C774EA.bin", $1A6, $1F

data_C776AF:
    .incbin "rom/C774EA.bin", $1C5, $22

data_C776D1:
    .incbin "rom/C774EA.bin", $1E7, $12

data_C776E3:
    .incbin "rom/C774EA.bin", $1F9, $12

data_C776F5:
    .incbin "rom/C774EA.bin", $20B, $E

data_C77703:
    .incbin "rom/C774EA.bin", $219, $62

data_C77765:
    .incbin "rom/C774EA.bin", $27B, $62

data_C777C7:
    .incbin "rom/C774EA.bin", $2DD, $A

data_C777D1:
    .incbin "rom/C774EA.bin", $2E7, $14

data_C777E5:
    .incbin "rom/C774EA.bin", $2FB, $20

data_C77805:
    .incbin "rom/C774EA.bin", $31B, $5

data_C7780A:
    .addr .loword(Text_MenuLabels)
    .addr .loword(data_C77566)
    .addr .loword(data_C774F2)
    .addr .loword(Text_MenuLabels+45)
    .addr .loword(data_C7757E)
    .addr .loword(data_C774FC)
    .addr .loword(Text_MenuLabels+45)
    .addr .loword(data_C7757E)
    .addr .loword(data_C774FC)
    .addr .loword(Text_MenuLabels+410)
    .addr .loword(data_C7759B)
    .addr .loword(data_C774EC)
    .addr .loword(Text_MenuLabels+204)
    .addr .loword(data_C77606)
    .addr .loword(data_C77538)
    .addr .loword(Text_MenuLabels+169)
    .addr .loword(data_C775AB)
    .addr .loword(data_C77506)
    .addr .loword(Text_MenuLabels+237)
    .addr .loword(data_C775D1)
    .addr .loword(data_C77522)
    .addr .loword(data_C774EA)
    .addr .loword(data_C7767B)
    .addr .loword(data_C774EA)
    .addr .loword(Text_MenuLabels+369)
    .addr .loword(data_C7764A)
    .addr .loword(data_C7754A)
    .addr .loword(Text_MenuLabels+328)
    .addr .loword(data_C77619)
    .addr .loword(data_C77558)
    .addr .loword(Text_MenuLabels+60)
    .addr .loword(data_C77690)
    .addr .loword(data_C774EA)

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
    .incbin "assets/setup/frames_c7.bin", $0, $1C8D
    .addr .loword(SetupBg_Blocks)
    .incbin "assets/setup/frames_c7.bin", $1C8F, $12
    .addr .loword(SetupBg_Blocks+80)
    .incbin "assets/setup/frames_c7.bin", $1CA3, $14
    .addr .loword(SetupBg_Blocks+159)
    .incbin "assets/setup/frames_c7.bin", $1CB9, $12
    .addr .loword(SetupBg_Blocks+238)
    .incbin "assets/setup/frames_c7.bin", $1CCD, $12
    .addr .loword(SetupBg_Blocks+320)
    .incbin "assets/setup/frames_c7.bin", $1CE1, $12
    .addr .loword(SetupBg_Blocks+411)
    .incbin "assets/setup/frames_c7.bin", $1CF5, $12
    .addr .loword(SetupBg_Blocks+490)
    .incbin "assets/setup/frames_c7.bin", $1D09, $12
    .addr .loword(SetupBg_Blocks+582)
    .incbin "assets/setup/frames_c7.bin", $1D1D, $12
    .addr .loword(SetupBg_Blocks+664)
    .incbin "assets/setup/frames_c7.bin", $1D31, $12
    .addr .loword(SetupBg_Blocks+749)
    .incbin "assets/setup/frames_c7.bin", $1D45, $12
    .addr .loword(SetupBg_Blocks+832)
    .incbin "assets/setup/frames_c7.bin", $1D59, $12
    .addr .loword(SetupBg_Blocks)
    .incbin "assets/setup/frames_c7.bin", $1D6D, $BDE
    .addr .loword(SetupBg_Blocks+3237)
    .incbin "assets/setup/frames_c7.bin", $294D, $12
    .addr .loword(SetupBg_Blocks+3410)
    .incbin "assets/setup/frames_c7.bin", $2961, $12
    .addr .loword(SetupBg_Blocks+3575)
    .incbin "assets/setup/frames_c7.bin", $2975, $12
    .addr .loword(SetupBg_Blocks+4200)
    .incbin "assets/setup/frames_c7.bin", $2989, $4
    .addr .loword(SetupBg_Blocks+3832)
    .incbin "assets/setup/frames_c7.bin", $298F, $10
    .addr .loword(SetupBg_Blocks+4200)
    .incbin "assets/setup/frames_c7.bin", $29A1, $4
    .addr .loword(SetupBg_Blocks+3868)
    .incbin "assets/setup/frames_c7.bin", $29A7, $10
    .addr .loword(SetupBg_Blocks+4200)
    .incbin "assets/setup/frames_c7.bin", $29B9, $4
    .addr .loword(SetupBg_Blocks+3875)
    .incbin "assets/setup/frames_c7.bin", $29BF, $10
    .addr .loword(SetupBg_Blocks+4200)
    .incbin "assets/setup/frames_c7.bin", $29D1, $4
    .addr .loword(SetupBg_Blocks+3884)
    .incbin "assets/setup/frames_c7.bin", $29D7, $10
    .addr .loword(SetupBg_Blocks+4200)
    .incbin "assets/setup/frames_c7.bin", $29E9, $4
    .addr .loword(SetupBg_Blocks+3897)
    .incbin "assets/setup/frames_c7.bin", $29EF, $10
    .addr .loword(SetupBg_Blocks+4200)
    .incbin "assets/setup/frames_c7.bin", $2A01, $4
    .addr .loword(SetupBg_Blocks+3906)
    .incbin "assets/setup/frames_c7.bin", $2A07, $10
    .addr .loword(SetupBg_Blocks+4200)
    .incbin "assets/setup/frames_c7.bin", $2A19, $4
    .addr .loword(SetupBg_Blocks+3915)
    .incbin "assets/setup/frames_c7.bin", $2A1F, $10
    .addr .loword(SetupBg_Blocks+4200)
    .incbin "assets/setup/frames_c7.bin", $2A31, $4
    .addr .loword(SetupBg_Blocks+3922)
    .incbin "assets/setup/frames_c7.bin", $2A37, $10
    .addr .loword(SetupBg_Blocks+4200)
    .incbin "assets/setup/frames_c7.bin", $2A49, $4
    .addr .loword(SetupBg_Blocks+3929)
    .incbin "assets/setup/frames_c7.bin", $2A4F, $10
    .addr .loword(SetupBg_Blocks+4200)
    .incbin "assets/setup/frames_c7.bin", $2A61, $4
    .addr .loword(SetupBg_Blocks+4002)
    .incbin "assets/setup/frames_c7.bin", $2A67, $10
    .addr .loword(SetupBg_Blocks+4200)
    .incbin "assets/setup/frames_c7.bin", $2A79, $4
    .addr .loword(SetupBg_Blocks+4064)
    .incbin "assets/setup/frames_c7.bin", $2A7F, $10
    .addr .loword(SetupBg_Blocks+4200)
    .incbin "assets/setup/frames_c7.bin", $2A91, $210
    .addr .loword(SetupBg_Blocks+4233)
    .incbin "assets/setup/frames_c7.bin", $2CA3, $4
    .addr .loword(SetupBg_Blocks+4850)
    .incbin "assets/setup/frames_c7.bin", $2CA9, $A
    .addr .loword(SetupBg_Blocks+4233)
    .incbin "assets/setup/frames_c7.bin", $2CB5, $4
    .addr .loword(SetupBg_Blocks+4883)
    .incbin "assets/setup/frames_c7.bin", $2CBB, $A
    .addr .loword(SetupBg_Blocks+4233)
    .incbin "assets/setup/frames_c7.bin", $2CC7, $4
    .addr .loword(SetupBg_Blocks+4916)
    .incbin "assets/setup/frames_c7.bin", $2CCD, $A
    .addr .loword(SetupBg_Blocks+4949)
    .incbin "assets/setup/frames_c7.bin", $2CD9, $A
    .addr .loword(SetupBg_Blocks+4982)
    .incbin "assets/setup/frames_c7.bin", $2CE5, $A
    .addr .loword(SetupBg_Blocks+5015)
    .incbin "assets/setup/frames_c7.bin", $2CF1, $A
    .addr .loword(SetupBg_Blocks+5048)
    .incbin "assets/setup/frames_c7.bin", $2CFD, $830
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
