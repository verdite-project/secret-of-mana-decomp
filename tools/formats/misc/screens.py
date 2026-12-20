"""More small engine tables (data4): HUD and BG3 tables, world map tables and Flammie sprite
blocks, set-up object shape tables, Fx tables, the world map sky layers, unused tables and the
multitap strings.

Each part is a TablePart (layout.py) with its own text file under assets/misc/.  Readers and
formats: docs/formats/tables.md ("Engine tables").  No game data here: addresses, kinds,
names and the routines that read them.
"""

from misc.layout import TablePart

HUD = TablePart("hud.txt", "HUD and BG3 tables (tools/formats/misc/screens.py).  Format: docs/formats/tables.md.", [
    (0xD27E30, 0xD27E70, "hud_frame", "Hud_FrameRows",
     "HUD frame: 3 rows of 10 tilemap words (Hud_DrawFrame C1:E228 copies each row), then 4 bytes nothing reads"),
    (0xD2C600, 0xD2C680, "hud_icon_tiles", "Hud_IconTiles",
     "HUD icon tiles: 4 tile words per icon type (Hud_LoadIconForType C1:E6DA: index = type & 3, or type - $E9 for types >= $EC)"),
    (0xC67400, 0xC675B0, "bg3_picture", "Bg3Scene_PictureTiles",
     "BG3 picture (Field_DrawBg3SceneColumn C0:A4EE): 12 rows of 24 tile bytes ($20 added, >= $80 = blank tile $20), 12 rows of 12 attribute bytes (two nibbles each)"),
], {
    0xD27E30: [(0xD27E30, 0xD27E6C, "w", 10, "Hud_FrameRows", "rows at +$00, +$14, +$28"),
               (0xD27E6C, 0xD27E70, "h", 16, "Hud_FramePad", "no reader")],
    0xD2C600: [(0xD2C600, 0xD2C680, "w", 4, "Hud_IconTiles", "tile words: bits 0-10 tile (* 32 bytes), bits 12-14 bank - $D5 (Hud_DmaTile C1:E723); top-left, top-right, bottom-left, bottom-right")],
    0xC67400: [(0xC67400, 0xC67520, "b", 24, "Bg3Scene_PictureTiles", "24 x 12 tile bytes"),
               (0xC67520, 0xC675B0, "b", 12, "Bg3Scene_PictureAttrs", "12 x 12 bytes, one nibble per tile")],
})

# worldmap_v2.txt (codecnames): the items of the runs carry names (itemnames.py) instead of <table>_XXXX labels
WORLD = TablePart("worldmap_v2.txt", "World map tables and sprite blocks (tools/formats/misc/screens.py).  Format: docs/formats/tables.md.", [
    (0xC0907A, 0xC0908B, "world_arctan", "WorldMap_ArctanTable",
     "17 heading bytes for slopes 0-16/16 (WorldMap_ArctanTable, read at C0:9067)"),
    (0xC0A0B2, 0xC0A2BE, "flammie_blocks", "WorldMap_FlammieFrames",
     "Flammie sprite blocks and frame lists (WorldMap_FlammieFramePtrs C0:A082, WorldMap_PutSpriteBlock C0:9C2B)"),
    (0xC0A2EE, 0xC0A462, "overhead_blocks", "WorldMap_OverheadFrames",
     "Flammie overhead view sprite blocks and frame lists (WorldMap_OverheadFramePtrs C0:A2BE)"),
    (0xC67D40, 0xC67D80, "world_spots_tail", "Map_SpotsD00Tail",
     "records 48-63 of Map_SpotsD00 (maps codec, C6:7C80): x, y, value word; Event_Trigger C1:E849 reads them for ids $D30-$D3F"),
    (0xC67D80, 0xC67E00, "world_tile_nibbles", "WorldMap_TileHighNibbles",
     "256 nibbles, one per mode 7 world tile, added as the high nibble of every pixel (C1:F83C)"),
    (0xC7FBA0, 0xC7FBD0, "mode7_scene_sprites", "Mode7Scene_StripSprites",
     "mode 7 scene sprites (Mode7Scene_BuildSprites C6:4285): 8 strips and 8 sprites, x byte + y word each"),
], {
    0xC0907A: [(0xC0907A, 0xC0908B, "b", 17, "WorldMap_ArctanTable", "index = slope * 16 (0-16)")],
    0xC0A0B2: [(0xC0A0B2, 0xC0A2BE, "blocks", 0, "WorldMap_FlammieFrames", "blocks: header (width | rows << 4), tile words; lists: words naming blocks")],
    0xC0A2EE: [(0xC0A2EE, 0xC0A462, "blocks", 0, "WorldMap_OverheadFrames", "same form")],
    0xC67D40: [(0xC67D40, 0xC67D80, "b", 4, "Map_SpotsD00Tail", "x, y, value (little-endian word)")],
    0xC67D80: [(0xC67D80, 0xC67E00, "b", 16, "WorldMap_TileHighNibbles", "byte n: tile 2n in the low nibble, tile 2n+1 in the high nibble")],
    0xC7FBA0: [(0xC7FBA0, 0xC7FBB8, "b", 3, "Mode7Scene_StripSprites", "8 entries: x, y (word); a 32x8 strip of four 8x8 sprites from tile 4"),
               (0xC7FBB8, 0xC7FBD0, "b", 3, "Mode7Scene_Sprites", "8 entries: x, y (word); one 16x16 sprite, tile 8")],
})

SHAPES = TablePart("setup_shapes.txt", "Set-up object shape tables in bank D9 (tools/formats/misc/screens.py).  Format: docs/formats/tables.md.", [
    (0xD97DE0, 0xD97FCF, "setup_shapes", "Math_SineQuarterBytes",
     "quarter-wave sine bytes, set-up object direction masks, collision boxes, OAM high-table bits, cell VRAM tiles"),
], {
    0xD97DE0: [(0xD97DE0, 0xD97EE0, "b", 16, "Math_SineQuarterBytes", "256 bytes, sine * 256 for angle 0-255 of a quarter turn (Math_SinQuarterTurn, RingMenu_SineTerm)"),
               (0xD97EE0, 0xD97EE5, "b", 5, "SetupObj_DirKeepMasks", "by direction >> 1 (1, 2, 4, 8): mask that clears the opposite direction (SetupObj_SetBlockedDir C2:1706)"),
               (0xD97EE5, 0xD97F09, "b", 2, "SetupObj_MapBoxSizes", "by sizeIndex: two bytes (SetupObj_TestMapCollision C2:15DA)"),
               (0xD97F09, 0xD97F2D, "b", 2, "SetupObj_BodyBoxes", "by sizeIndex (1-17; 1-4 also by character shadowSize + 1): half width, half height (C2:1280, C2:12CC, C2:1746, C2:1786)"),
               (0xD97F2D, 0xD97F31, "b", 4, "SetupObj_OamHighBitA", "by OAM slot & 3: bit or'ed into the OAM high table when setupScratch+5 bit 7 is set (SetupObj_SetOamAttr C2:2120)"),
               (0xD97F31, 0xD97F35, "b", 4, "SetupObj_OamHighBitB", "by OAM slot & 3: bit or'ed in when setupScratch+7 bit 5 is set (C2:213C)"),
               (0xD97F35, 0xD97FCF, "w", 8, "SetupObj_CellVramTiles", "77 tile numbers by cell slot (* 16 + $6000 = VRAM word address; SetupObj_RegisterCellLow C2:1BD0, SetupObj_SetPieceAttr, Vram_UploadTileBlock DB:F966)")],
})

FX = TablePart("fx.txt", "Fx engine tables in bank DC (tools/formats/misc/screens.py).  Format: docs/formats/tables.md.", [
    (0xDCFE8A, 0xDCFF2A, "fx_tables", "Fx_FieldSpawnIntervals",
     "field particle spawn intervals (C1:48AD, by eventFlags+$F7 & 15, minus 1) and the 65-word quarter sine of Fx_Sine (C1:48D9)"),
], {
    0xDCFE8A: [(0xDCFE8A, 0xDCFEA8, "w", 15, "Fx_FieldSpawnIntervals", "15 words"),
               (0xDCFEA8, 0xDCFF2A, "w", 13, "Fx_SineTable", "65 words, sine * 256 for 0-64 (a quarter turn of 256 steps)")],
})

SKY = TablePart("world_sky.txt", "World map sky layers in bank C6 (tools/formats/misc/screens.py).  Format: docs/formats/tables.md.", [
    (0xC64A00, 0xC65400, "world_sky2_columns", "WorldMap_Sky2Columns",
     "second sky layer: 160 columns of 16 bytes (WorldMap_ScrollSky C0:8557: sky2ColumnSource = C6:4A00 + sky2ColumnIndex * 16, index 0-$9F; WorldMap_UploadSkyColumns C0:88B7 DMAs 16 bytes from bank C6 to VRAM, increment 32)"),
    (0xC65400, 0xC65700, "unused_sky2_columns", "Unused_WorldMap_Sky2ExtraColumns",
     "unused: 48 more columns of the second sky layer's shape after column $9F; sky2ColumnIndex wraps at $A0 (WorldMap_ScrollSky, WorldMap_InitSkyColumns), so nothing reads them"),
    (0xC65700, 0xC66500, "world_sky_columns", "WorldMap_SkyColumns",
     "first sky layer: 224 columns of 16 bytes (WorldMap_ScrollSky C0:84D8: skyColumnSource = C6:5700 + skyColumnIndex * 16, index 0-$DF; WorldMap_UploadSkyColumns C0:88A0)"),
    (0xC66500, 0xC66700, "unused_sky_columns", "Unused_WorldMap_SkyExtraColumns",
     "unused: 32 more columns of the first sky layer's shape after column $DF; skyColumnIndex wraps at $E0, so nothing reads them"),
], {
    0xC64A00: [(0xC64A00, 0xC65400, "b", 16, "WorldMap_Sky2Columns", "one column a row: 16 bytes = 8 tilemap words, top to bottom")],
    0xC65400: [(0xC65400, 0xC65700, "b", 16, "Unused_WorldMap_Sky2ExtraColumns", "16 bytes a row")],
    0xC65700: [(0xC65700, 0xC66500, "b", 16, "WorldMap_SkyColumns", "one column a row: 16 bytes = 8 tilemap words, top to bottom")],
    0xC66500: [(0xC66500, 0xC66700, "b", 16, "Unused_WorldMap_SkyExtraColumns", "16 bytes a row")],
})

# unused_v2.txt: the eight C6 "maps" of unused.txt were the sky layers (now SKY above); a new
# file name, so that an older assets/misc/unused.txt is not assembled over them.
UNUSED = TablePart("unused_v2.txt", "Tables with no reader (tools/formats/misc/screens.py).  Format: docs/formats/tables.md.", [
    (0xC28A71, 0xC28A91, "unused_dir_vectors", "Unused_DirectionVectors",
     "unused: 8 (dx, dy) word pairs, the 8 directions from +x turning toward +y (screen axes); no reader (object_4 file)"),
    (0xCFFE53, 0xCFFE70, "multitap_str0", "Multitap_Signature0", "ASCII signature inside the multitap library (module_e_3), read by nothing"),
    (0xCFFED1, 0xCFFF2A, "multitap_str1", "Multitap_Signature1", "ASCII signature inside the multitap library, read by nothing"),
    (0xCFFFA0, 0xCFFFD3, "multitap_str2", "Multitap_Signature2", "ASCII signature at the end of bank CF, read by nothing"),
], {
    0xC28A71: [(0xC28A71, 0xC28A91, "sw", 2, "Unused_DirectionVectors", "dx, dy")],
    0xCFFE53: [(0xCFFE53, 0xCFFE70, "a", 16, "Multitap_Signature0", "text")],
    0xCFFED1: [(0xCFFED1, 0xCFFF2A, "a", 16, "Multitap_Signature1", "text")],
    0xCFFFA0: [(0xCFFFA0, 0xCFFFD3, "a", 16, "Multitap_Signature2", "text")],
})

TRAIL = TablePart("weapon_trail.txt", "Weapon trail tile rows in bank D4 (tools/formats/misc/screens.py).  Format: docs/formats/tables.md.", [
    (0xD4FFC8, 0xD50000, "weapon_trail_rows", "WeaponTrail_TileRows",
     "weapon trail tiles (WeaponTrail_LoadTiles C2:BF83): 7 rows of 8 tile bytes, row by trail kind and facing ($FFC8 + 8 * n)"),
], {
    0xD4FFC8: [(0xD4FFC8, 0xD50000, "b", 8, "WeaponTrail_TileRows", "tile byte n -> word n * 32 + $2000 + 8 * X (the X argument of WeaponTrail_LoadTiles); $FF -> word $CB00")],
})

PARTS = [HUD, WORLD, SHAPES, FX, SKY, UNUSED, TRAIL]
