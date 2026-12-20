; data/bank_c6_46ea.s
; C6:46EA-C6:7D80
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C6"

.export Mode7Scene_Sine, data_C64840, Unused_C6Map0, data_C65700, Mode7Scene_SpriteTiles
.export Mode7Scene_Tiles, data_C66C00, Bg3Scene_PictureTiles, data_C675B0, Mode7Scene_Colours
.export Mode7Scene_SpriteColours, WorldMap_LandingBits, Map_SpotsC00, Map_SpotsD00

Mode7Scene_Sine:
    .incbin "assets/misc/mode7_tables.bin"

data_C64840:
    .incbin "assets/gfx/world/unused_colours_C64840.bin"

Unused_C6Map0:
    .incbin "assets/misc/unused_c6_map0.bin"

data_C65700:
    .res 35, $00

Unused_C6Map1:
    .incbin "assets/misc/unused_c6_map1.bin"
    .res 78, $00

Unused_C6Map2:
    .incbin "assets/misc/unused_c6_map2.bin"
    .res 283, $00

Unused_C6Map3:
    .incbin "assets/misc/unused_c6_map3.bin"
    .res 127, $00

Unused_C6Map4:
    .incbin "assets/misc/unused_c6_map4.bin"
    .res 261, $00

Unused_C6Map5:
    .incbin "assets/misc/unused_c6_map5.bin"
    .res 255, $00

Unused_C6Map6:
    .incbin "assets/misc/unused_c6_map6.bin"
    .res 416, $00

Unused_C6Map7:
    .incbin "assets/misc/unused_c6_map7.bin"
    .res 72, $00

Mode7Scene_SpriteTiles:
    .incbin "assets/gfx/world/scene_sprites_C66700.bin"

Mode7Scene_Tiles:
    .incbin "assets/gfx/world/scene_mode7_C66A00.bin"

data_C66C00:
    .incbin "assets/gfx/world/C66C00.bin"

Bg3Scene_PictureTiles:
    .incbin "assets/misc/bg3_picture.bin"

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

Map_SpotsD00Tail:
    .incbin "assets/misc/world_spots_tail.bin"
