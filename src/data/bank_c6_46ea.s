; data/bank_c6_46ea.s
; C6:46EA-C6:7D80
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C6"

.export Mode7Scene_Sine, data_C64840, Mode7Scene_SpriteTiles, Mode7Scene_Tiles, data_C66C00
.export data_C67400, data_C67520, data_C675B0, Mode7Scene_Colours, Mode7Scene_SpriteColours
.export WorldMap_LandingBits, Map_SpotsC00, Map_SpotsD00

Mode7Scene_Sine:
    .incbin "assets/misc/mode7_tables.bin"

data_C64840:
    .incbin "rom/C64840.bin"
    .res 35, $00
    .incbin "rom/C65723.bin"
    .res 78, $00
    .incbin "rom/C65B41.bin"
    .res 283, $00
    .incbin "rom/C65E00.bin"
    .res 127, $00
    .incbin "rom/C65F70.bin"
    .res 261, $00
    .incbin "rom/C66166.bin"
    .res 255, $00
    .incbin "rom/C66356.bin"
    .res 416, $00
    .incbin "rom/C665C7.bin"
    .res 72, $00

Mode7Scene_SpriteTiles:
    .incbin "assets/gfx/world/scene_sprites_C66700.bin"

Mode7Scene_Tiles:
    .incbin "assets/gfx/world/scene_mode7_C66A00.bin"

data_C66C00:
    .incbin "assets/gfx/world/C66C00.bin"

data_C67400:
    .res 33, $FF
    .incbin "rom/C67421.bin", $0, $FF

data_C67520:
    .incbin "rom/C67421.bin", $FF, $90

data_C675B0:
    .incbin "assets/gfx/world/C675B0.bin"

Mode7Scene_Colours:
    .incbin "assets/gfx/world/scene_C675D0.bin"

Mode7Scene_SpriteColours:
    .incbin "assets/gfx/world/scene_sprites_C675F0.bin"

WorldMap_LandingBits:
    .incbin "assets/misc/world_landing.bin"

Map_SpotsC00:
    .incbin "assets/maps/world_spots_1.bin"

Map_SpotsD00:
    .incbin "assets/maps/world_spots_2.bin"
    .incbin "rom/C67D40.bin"
