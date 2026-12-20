; data/bank_c6_46ea.s
; C6:46EA-C6:7D80
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C6"

.export Mode7Scene_Sine, Unused_ColourGradients, Unused_C6Map0, WorldMap_SkyColumns
.export Mode7Scene_SpriteTiles, Mode7Scene_Tiles, Gfx_Bg3ExtraTiles, Bg3Scene_PictureTiles
.export Pal_Bg3ExtraColours, Mode7Scene_Colours, Mode7Scene_SpriteColours, WorldMap_LandingBits
.export Map_SpotsC00, Map_SpotsD00

Mode7Scene_Sine:
    .incbin "assets/misc/mode7_tables.bin"

Unused_ColourGradients:
    .incbin "assets/gfx/world/unused_colours_C64840.bin"

Unused_C6Map0:
    .incbin "assets/misc/unused_c6_map0.bin"

; Sky layer columns, 16 bytes each: WorldMap_ScrollSky sets skyColumnSource = this + skyColumnIndex
; * 16 (index 0-223, so C6:5700-64FF), WorldMap_UploadSkyColumns DMAs the column to VRAM. The misc
; range Unused_C6Map1 (C6:5723) begins inside these rows, and Unused_C6Map0 is the second sky layer
; (sky2ColumnSource); see docs/handoff/datanames.md.
WorldMap_SkyColumns:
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

Gfx_Bg3ExtraTiles:
    .incbin "assets/gfx/world/C66C00.bin"

Bg3Scene_PictureTiles:
    .incbin "assets/misc/bg3_picture.bin"

Pal_Bg3ExtraColours:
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
