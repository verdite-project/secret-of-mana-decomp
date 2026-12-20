# Module `data`

Banks and ranges that hold only data: almost all of it is rebuilt by the codecs (db/assets/*.txt) and appears as .incbin.

Files (ranges and contents: `docs/layout.md`):

- `src/data/setup_scripts.s` (`C1:4D80-C1:8000`): set-up object BG blocks, set-up scripts, cell tables and animation scripts
- `src/data/sound_c3.s` (`C3:06C8-C4:0000`): sound driver blob, command macros, echo presets, sample tables, song instruments, samples (bank C3)
- `src/data/sound_c4.s` (`C4:0000-C5:0000`): samples, continued (bank C4)
- `src/data/sound_c5.s` (`C5:0000-C6:0000`): song data (bank C5)
- `src/data/worldmap_tiles.s` (`C6:0000-C6:4000`): world map mode 7, BG and sprite tiles
- `src/data/worldmap_data.s` (`C6:46EA-C6:7D80`): mode 7 scene sine, world palettes, sky columns, landing bits, world spots
- `src/data/worldmap_map_c6.s` (`C6:7D80-C7:0000`): world map tile nibbles, palette, row banks and pointers, rows (bank C6)
- `src/data/worldmap_map_c7.s` (`C7:0000-C7:5000`): world map rows, continued (bank C7)
- `src/data/menu_tables.s` (`C7:7129-C7:7C00`): window tables, menu labels and layouts, status screen text, weapon level names
- `src/data/boot_program.s` (`C7:7C00-C7:C4F5`): the boot program, its data and the title font (LZ)
- `src/data/setup_frames_c7.s` (`C7:C4F5-C8:0000`): set-up object frames (bank C7), compass tiles, mode 7 scene sprites, menu palette and BG tiles
- `src/data/map_settings.s` (`C8:0000-C8:0400`): map scroll presets, display settings, split-screen tables
- `src/data/tile_anim.s` (`C8:0400-C8:0800`): tile animation sets and frames (fixed, read through the map header byte)
- `src/data/maps.s` (`C8:0800-C8:E0B0`): palette animation, sprite palettes, map doors, triggers, frames and objects
- `src/data/tilesets_c8.s` (`C8:EFF0-C9:0000`): compressed metatiles of the last two tilesets (bank C8)
- `src/data/events_c9.s` (`C9:0000-C9:FD80`): event scripts, low ids (bank C9)
- `src/data/events_ca.s` (`CA:0000-CB:0000`): event scripts, high ids; set-up frames and palette lists (bank CA)
- `src/data/tilesets_cb.s` (`CB:0000-CC:0000`): tileset properties and compressed metatiles (bank CB)
- `src/data/tilesets_cc.s` (`CC:0000-CC:0900`): compressed metatiles, continued (bank CC)
- `src/data/map_pieces_cc.s` (`CC:0B5B-CD:0000`): credits colours, map pieces, map palettes, tile graphics lists, menu character palettes (bank CC)
- `src/data/map_pieces_cd.s` (`CD:0000-CE:0000`): map piece table and pieces (bank CD)
- `src/data/map_pieces_ce.s` (`CE:0000-CF:0000`): map pieces, continued (bank CE)
- `src/data/map_pieces_cf.s` (`CF:0000-CF:FE00`): map pieces, continued (bank CF)
- `src/data/stat_tables.s` (`D0:0000-D0:4C82`): AI type table, weapon, monster, spell, armour, item and level tables
- `src/data/ai_scripts.s` (`D0:4ED0-D0:C800`): AI reaction scripts and scripts, set-up graphics sets, special attacks, caster pieces
- `src/data/caster_tiles.s` (`D0:DEFB-D1:0000`): caster tiles, animation frame list pointers
- `src/data/animation.s` (`D1:0000-D2:0000`): attack animation choices, weapon offsets, frame lists, animation scripts, effect digit tiles, colour sets
- `src/data/sprite_frames_d2.s` (`D2:0000-D3:0000`): sprite frames (bank D2), HUD, BG3, window and menu graphics, dialogue font, title picture
- `src/data/sprite_frames_d3.s` (`D3:0000-D3:EA00`): sprite frames (bank D3), effect pieces
- `src/data/weapon_sprites.s` (`D4:0000-D5:0000`): weapon tiles and piece tables, weapon trail rows
- `src/data/object_tiles_d5.s` (`D5:0000-D6:0000`): object sprite tiles (bank D5)
- `src/data/object_tiles_d6.s` (`D6:0000-D7:0000`): object sprite tiles (bank D6)
- `src/data/object_tiles_d7.s` (`D7:0000-D8:0000`): object sprite tiles (bank D7)
- `src/data/object_tiles_d8.s` (`D8:0000-D9:0000`): object sprite tiles (bank D8), shop data, ring menu entries and angles
- `src/data/object_tiles_d9.s` (`D9:0000-D9:FC00`): object sprite tiles (bank D9)
- `src/data/ring_menu_data.s` (`D9:FE12-DA:0000`): ring menu setting masks, debug hex font
- `src/data/setup_gfx_da.s` (`DA:0000-DB:0000`): object tiles and packed set-up graphics (bank DA)
- `src/data/setup_gfx_db.s` (`DB:0000-DB:F900`): packed set-up graphics and blocks (bank DB)
- `src/data/setup_anim_table.s` (`DB:F9A8-DC:0000`): set-up animation script table, set-up frames (bank DB)
- `src/data/graphics_dc.s` (`DC:0000-DC:F927`): object tiles, map tiles, set-up constant pool, title logo and foliage, Fx effect data (fixed)
- `src/data/map_tiles_dd.s` (`DD:0000-DE:0000`): map tiles (bank DD)
- `src/data/map_tiles_de.s` (`DE:0000-DF:0000`): map tiles (bank DE)
- `src/data/map_tiles_df.s` (`DF:0000-E0:0000`): map tiles (bank DF)

In `D0:C68F-C800`: `D0:C68F-C7FF` is not code: byte streams that continue the `D0:C196` streams of the
`D0:C0E6` pointer table (`docs/formats/tables.md`); left untyped.
