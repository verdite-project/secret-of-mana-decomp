; data/worldmap_data.s
; C6:46EA-C6:7D80
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C6"

.export Mode7Scene_Sine, Globe_Gradient, Pal_WorldAlt, WorldMap_Sky2Columns, WorldMap_SkyColumns
.export Mode7Scene_SpriteTiles, Mode7Scene_Tiles, Gfx_Bg3ExtraTiles, Bg3Scene_PictureTiles
.export Bg3Scene_PictureAttrs, Pal_Bg3ExtraColours, Mode7Scene_Colours, Mode7Scene_SpriteColours
.export WorldMap_LandingBits, WorldMap_Destinations, Map_SpotsC00, Map_SpotsD00

Mode7Scene_Sine:
    .incbin "assets/misc/mode7_tables.bin", $0, $96

Globe_Gradient:
    .incbin "assets/misc/mode7_tables.bin", $96, $C0

Pal_WorldAlt:
    .incbin "assets/gfx/world/world_alt_colours_C64840.bin"

WorldMap_Sky2Columns:
    .incbin "assets/misc/world_sky2_columns.bin"

Unused_WorldMap_Sky2ExtraColumns:
    .incbin "assets/misc/unused_sky2_columns.bin"

; Sky layer columns, 16 bytes each: WorldMap_ScrollSky sets skyColumnSource = this + skyColumnIndex
; * 16 (index 0-223, so C6:5700-64FF), WorldMap_UploadSkyColumns DMAs the column to VRAM. The second
; sky layer is WorldMap_Sky2Columns (sky2ColumnSource, index 0-159).
WorldMap_SkyColumns:
    .incbin "assets/misc/world_sky_columns.bin"

Unused_WorldMap_SkyExtraColumns:
    .incbin "assets/misc/unused_sky_columns.bin"

Mode7Scene_SpriteTiles:
    .incbin "assets/gfx/world/scene_sprites_C66700.bin"

Mode7Scene_Tiles:
    .incbin "assets/gfx/world/scene_mode7_C66A00.bin"

Gfx_Bg3ExtraTiles:
    .incbin "assets/gfx/world/bg3_extra_tiles_C66C00.bin"

Bg3Scene_PictureTiles:
    .incbin "assets/misc/bg3_picture.bin", $0, $120

Bg3Scene_PictureAttrs:
    .incbin "assets/misc/bg3_picture.bin", $120, $90

Pal_Bg3ExtraColours:
    .incbin "assets/gfx/world/C675B0.bin"

Mode7Scene_Colours:
    .incbin "assets/gfx/world/scene_C675D0.bin"

Mode7Scene_SpriteColours:
    .incbin "assets/gfx/world/scene_sprites_C675F0.bin"

WorldMap_LandingBits:
    .incbin "assets/misc/world_landing.bin", $0, $180

WorldMap_Destinations:
    .incbin "assets/misc/world_landing.bin", $180, $300

Map_SpotsC00:
    .incbin "assets/maps/world_spots_1.bin"

Map_SpotsD00:
    .incbin "assets/maps/world_spots_2.bin"

Map_SpotsD00Tail:
    .incbin "assets/misc/world_spots_tail.bin"
