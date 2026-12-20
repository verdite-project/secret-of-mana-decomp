; data/bank_c7_7129.s
; C7:7129-C8:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export Window_OpenPosition, Window_ClosePosition, Window_Origin, Window_Size, Window_TextSize
.export Window_TilemapSize, Window_StyleColoursB, Window_StyleColoursA, Window_EdgeTiles
.export Window_SideTiles, Text_PairTable, Text_MenuLabels, Menu_ControllerWidgets, Menu_TileBlocks
.export Menu_WeaponLevelsBlock, Menu_MagicLevelsBlock, Menu_OptionPictureBlock, Menu_ControllerBlock
.export Menu_ControllerModeBlock, Menu_AttrBlock, Menu_SliderTrackBlock, Menu_FileTileStrip
.export Menu_EmptySlotWord, Menu_LayoutRecords, Text_StatusScreen, WeaponLevels_TypeNamePtrs
.export BootProgram_Lz, BootData_Lz, TitleFont_Lz, SetupFrames_C7, Gfx_WorldMapCompassTiles
.export Mode7Scene_StripSprites, Mode7Scene_Sprites, Pal_Menu, Gfx_MenuBgTiles

Window_Tables:
    .incbin "assets/misc/window_tables.bin", $0, $C

Window_OpenPosition:
    .incbin "assets/misc/window_tables.bin", $C, $6

Window_ClosePosition:
    .incbin "assets/misc/window_tables.bin", $12, $6

Window_Origin:
    .incbin "assets/misc/window_tables.bin", $18, $6

Window_Size:
    .incbin "assets/misc/window_tables.bin", $1E, $6

Window_TextSize:
    .incbin "assets/misc/window_tables.bin", $24, $6

Window_TilemapSize:
    .incbin "assets/misc/window_tables.bin", $2A, $6

Window_StyleColoursB:
    .incbin "assets/misc/window_tables.bin", $30, $8

Window_StyleColoursA:
    .incbin "assets/misc/window_tables.bin", $38, $8

Window_EdgeTiles:
    .incbin "assets/misc/window_tables.bin", $40, $F0

Window_SideTiles:
    .incbin "assets/misc/window_tables.bin", $130, $40

Text_PairTable:
    .incbin "assets/misc/window_tables.bin", $170, $7A

Text_MenuLabels:
    .incbin "assets/event/menu_labels.bin"

Menu_Layouts:
    .incbin "assets/misc/menu_layouts.bin", $0, $2

Menu_NamingTiles:
    .incbin "assets/misc/menu_layouts.bin", $2, $6

Menu_FileSelectTiles:
    .incbin "assets/misc/menu_layouts.bin", $8, $A

Menu_SaveTiles:
    .incbin "assets/misc/menu_layouts.bin", $12, $A

Menu_WindowEditTiles:
    .incbin "assets/misc/menu_layouts.bin", $1C, $1C

Menu_ControllerTiles:
    .incbin "assets/misc/menu_layouts.bin", $38, $16

Menu_ActionGridTiles:
    .incbin "assets/misc/menu_layouts.bin", $4E, $12

Menu_MagicLevelsTiles:
    .incbin "assets/misc/menu_layouts.bin", $60, $E

Menu_WeaponLevelsTiles:
    .incbin "assets/misc/menu_layouts.bin", $6E, $E

Menu_WidgetLists:
    .incbin "assets/misc/menu_layouts.bin", $7C, $18

Menu_SaveWidgets:
    .incbin "assets/misc/menu_layouts.bin", $94, $1D

Menu_NamingWidgets:
    .incbin "assets/misc/menu_layouts.bin", $B1, $10

Menu_WindowEditWidgets:
    .incbin "assets/misc/menu_layouts.bin", $C1, $26

Menu_ControllerWidgets:
    .incbin "assets/misc/menu_layouts.bin", $E7, $35

Menu_ActionGridWidgets:
    .incbin "assets/misc/menu_layouts.bin", $11C, $13

Menu_WeaponLevelsWidgets:
    .incbin "assets/misc/menu_layouts.bin", $12F, $31

Menu_MagicLevelsWidgets:
    .incbin "assets/misc/menu_layouts.bin", $160, $31

Menu_StatusWidgets:
    .incbin "assets/misc/menu_layouts.bin", $191, $15

Menu_SaveConfirmWidgets:
    .incbin "assets/misc/menu_layouts.bin", $1A6, $1F

Menu_TileBlocks:
    .incbin "assets/misc/menu_layouts.bin", $1C5, $22

Menu_WeaponLevelsBlock:
    .incbin "assets/misc/menu_layouts.bin", $1E7, $12

Menu_MagicLevelsBlock:
    .incbin "assets/misc/menu_layouts.bin", $1F9, $12

Menu_OptionPictureBlock:
    .incbin "assets/misc/menu_layouts.bin", $20B, $E

Menu_ControllerBlock:
    .incbin "assets/misc/menu_layouts.bin", $219, $62

Menu_ControllerModeBlock:
    .incbin "assets/misc/menu_layouts.bin", $27B, $62

Menu_AttrBlock:
    .incbin "assets/misc/menu_layouts.bin", $2DD, $A

Menu_SliderTrackBlock:
    .incbin "assets/misc/menu_layouts.bin", $2E7, $14

Menu_FileTileStrip:
    .incbin "assets/misc/menu_layouts.bin", $2FB, $20

Menu_EmptySlotWord:
    .incbin "assets/misc/menu_layouts.bin", $31B, $5

Menu_LayoutRecords:
    .addr .loword(Text_MenuLabels)
    .addr .loword(Menu_WidgetLists)
    .addr .loword(Menu_FileSelectTiles)
    .addr .loword(Text_MenuLabels+45)
    .addr .loword(Menu_SaveWidgets)
    .addr .loword(Menu_SaveTiles)
    .addr .loword(Text_MenuLabels+45)
    .addr .loword(Menu_SaveWidgets)
    .addr .loword(Menu_SaveTiles)
    .addr .loword(Text_MenuLabels+410)
    .addr .loword(Menu_NamingWidgets)
    .addr .loword(Menu_NamingTiles)
    .addr .loword(Text_MenuLabels+204)
    .addr .loword(Menu_ActionGridWidgets)
    .addr .loword(Menu_ActionGridTiles)
    .addr .loword(Text_MenuLabels+169)
    .addr .loword(Menu_WindowEditWidgets)
    .addr .loword(Menu_WindowEditTiles)
    .addr .loword(Text_MenuLabels+237)
    .addr .loword(Menu_ControllerWidgets)
    .addr .loword(Menu_ControllerTiles)
    .addr .loword(Menu_Layouts)
    .addr .loword(Menu_StatusWidgets)
    .addr .loword(Menu_Layouts)
    .addr .loword(Text_MenuLabels+369)
    .addr .loword(Menu_MagicLevelsWidgets)
    .addr .loword(Menu_MagicLevelsTiles)
    .addr .loword(Text_MenuLabels+328)
    .addr .loword(Menu_WeaponLevelsWidgets)
    .addr .loword(Menu_WeaponLevelsTiles)
    .addr .loword(Text_MenuLabels+60)
    .addr .loword(Menu_SaveConfirmWidgets)
    .addr .loword(Menu_Layouts)

Text_StatusScreen:
    .incbin "assets/event/status_text.bin"

WeaponLevels_TypeNamePtrs:
    .incbin "assets/misc/weapon_type_ptrs.bin", $0, $10

Unused_OldTypeNamePtrs:
    .incbin "assets/misc/weapon_type_ptrs.bin", $10, $D

Unused_OldTypeNames:
    .incbin "assets/misc/weapon_type_ptrs.bin", $1D, $2C

BootProgram_Lz:
    .incbin "assets/lz/boot_program.lz"
    .incbin "rom/C7B464.bin"

BootData_Lz:
    .incbin "assets/lz/boot_data.lz"
    .incbin "rom/C7C1BD.bin"

; LZ blob: 64 2bpp tiles, the text font of the title and of the staff roll (Credits_LoadFont).
TitleFont_Lz:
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
