; data/menu_tables.s
; C7:7129-C7:7C00
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export Window_OpenPosition, Window_ClosePosition, Window_Origin, Window_Size, Window_TextSize
.export Window_TilemapSize, Window_StyleColoursB, Window_StyleColoursA, Window_EdgeTiles
.export Window_SideTiles, Text_PairTable, Text_MenuLabels, Menu_ControllerWidgets, Menu_TileBlocks
.export Menu_WeaponLevelsBlock, Menu_MagicLevelsBlock, Menu_OptionPictureBlock, Menu_ControllerBlock
.export Menu_ControllerModeBlock, Menu_AttrBlock, Menu_SliderTrackBlock, Menu_FileTileStrip
.export Menu_EmptySlotWord, Menu_LayoutRecords, Text_StatusScreen, WeaponLevels_TypeNamePtrs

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
    .addr .loword(Text_StatusScreen+801)
    .addr .loword(Text_StatusScreen+808)
    .addr .loword(Text_StatusScreen+814)
    .addr .loword(Text_StatusScreen+818)
    .addr .loword(Text_StatusScreen+824)
    .addr .loword(Text_StatusScreen+829)
    .addr .loword(Text_StatusScreen+839)
    .addr .loword(Text_StatusScreen+849)

Unused_OldTypeNamePtrs:
    .incbin "assets/misc/weapon_type_ptrs.bin", $10, $D

Unused_OldTypeNames:
    .incbin "assets/misc/weapon_type_ptrs.bin", $1D, $2C
