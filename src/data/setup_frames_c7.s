; data/setup_frames_c7.s
; C7:C4F5-C8:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export SetupFrames_C7, Gfx_WorldMapCompassTiles, Mode7Scene_StripSprites, Mode7Scene_Sprites
.export Pal_Menu, Gfx_MenuBgTiles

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

Gfx_WorldMapCompassTiles:
    .incbin "assets/gfx/world/compass_tiles_C7FB00.bin"

Mode7Scene_StripSprites:
    .incbin "assets/misc/mode7_scene_sprites.bin", $0, $18

Mode7Scene_Sprites:
    .incbin "assets/misc/mode7_scene_sprites.bin", $18, $18
    .incbin "rom/C7FBD0.bin"

Pal_Menu:
    .incbin "assets/gfx/ui/menu_colours_C7FBE0.bin"

Gfx_MenuBgTiles:
    .incbin "assets/gfx/ui/menu_bg_C7FC00.bin"
