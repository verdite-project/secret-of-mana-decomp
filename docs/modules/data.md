# Module `data`

`data` holds the ROM ranges that contain no code: maps, tilesets, event scripts, sprite and
map graphics, sound, the stat tables, AI scripts, animation data and the world map. It has no
routines. Almost every byte here is rebuilt by one of the ten codecs from text and picture
files under the gitignored `assets/` tree; in the generated source each codec range is one
`.incbin` of a built file, preceded by its label. Data that sits next to the code that reads it
(small tables, pointer tables) lives in that code's subsystem instead.

## Files

`src/data/` has 43 files, cut at bank boundaries and at changes of content. Ranges and contents
of every file: [docs/layout.md](../layout.md).

| Files | Banks | Contents | Codecs |
|---|---|---|---|
| `setup_scripts.s`, `setup_frames_c7.s`, `setup_gfx_da.s`, `setup_gfx_db.s`, `setup_anim_table.s` | C1, C7, DA, DB | set-up object sprite scripts, frames, BG blocks, cell tables, packed graphics | `setup`, `gfx`, `lz` |
| `sound_c3.s`, `sound_c4.s`, `sound_c5.s` | C3-C5 | SPC700 driver block, sequences, instruments, BRR samples | `sound` |
| `worldmap_tiles.s`, `worldmap_data.s`, `worldmap_map_c6.s`, `worldmap_map_c7.s` | C6-C7 | world map and Mode 7 tiles, palettes, sky layers, rows, spots | `gfx`, `misc`, `maps` |
| `menu_tables.s` | C7 | window tables, menu labels and layouts, status screen text | `misc`, `event` |
| `boot_program.s` | C7 | the compressed boot program, its data, the title font | `lz` |
| `map_settings.s`, `tile_anim.s`, `maps.s` | C8 | scroll presets, split-screen tables, tile and palette animation, map headers, doors, triggers, objects | `misc`, `maps`, `gfx` |
| `tilesets_c8.s`, `tilesets_cb.s`, `tilesets_cc.s` | C8, CB, CC | tileset properties and compressed metatiles | `maps` |
| `events_c9.s`, `events_ca.s` | C9, CA | event scripts and their pointer tables, the string table | `event`, `setup`, `vm` |
| `map_pieces_cc.s` ... `map_pieces_cf.s` | CC-CF | map piece table and pieces, map palettes, tile graphics lists | `maps`, `gfx` |
| `stat_tables.s` | D0 | AI type table; weapon, monster, spell, armour, item and level records | `vm`, `tables` |
| `ai_scripts.s`, `caster_tiles.s` | D0 | AI scripts, special attacks, set-up graphics sets, caster pieces and tiles | `vm`, `tables`, `setup`, `anim`, `gfx` |
| `animation.s` | D1 | attack animation choices, weapon offsets, frame lists, animation scripts | `anim`, `gfx` |
| `sprite_frames_d2.s`, `sprite_frames_d3.s` | D2-D3 | sprite frame tables; HUD, window, menu and font tiles; title picture; effect pieces | `gfx`, `anim`, `misc` |
| `weapon_sprites.s` | D4 | weapon tiles, piece tables, weapon trail rows | `gfx`, `anim`, `misc` |
| `object_tiles_d5.s` ... `object_tiles_d9.s`, `ring_menu_data.s` | D5-D9 | object sprite tile pools; shops and ring menu tables in D8; ring menu masks and the debug hex font in D9 | `gfx`, `tables`, `misc` |
| `graphics_dc.s`, `title_and_fx_dc.s` | DC | object and map tiles; title logo and foliage, Fx effect data (the boss constant pool between them is `src/bosses/constant_pool.s`) | `gfx`, `lz`, `misc` |
| `map_tiles_dd.s`, `map_tiles_de.s`, `map_tiles_df.s` | DD-DF | map tile graphics | `gfx` |

Which codec claims which range, with byte counts: [docs/formats/README.md](../formats/README.md#codecs).

## How the data is reached

Code reads these banks through long pointers, bank bytes in immediates and pointer tables. The
database records each such reference so that the data can move when its size changes; the
build checks this with the shifted test ROMs. Some ranges are still read at fixed addresses
(bank-relative tables, tile pools addressed by tile number, the `C8:0400` tile animation sets
reached through a map header byte). Those ranges are listed as fixed in
[docs/relocation.md](../relocation.md); a modified build must keep them in place
([docs/modding.md](../modding.md)).

## Raw bytes

A few small ranges in these banks are not claimed by any codec and are cut from the ROM as
`.incbin "rom/..."`. Each one, with what was checked: [docs/formats/README.md](../formats/README.md#what-is-still-raw).

`D0:C68F-C7FF` is not a separate table: it is the tail of the sprite piece streams of the
`D0:C0E6` pointer table and belongs to the `anim` codec range `D0:C0E6-C7FF`
([docs/formats/animation-scripts.md](../formats/animation-scripts.md)).

## Data and formats

- Index of all formats and codecs: [docs/formats/README.md](../formats/README.md)
- Maps, tilesets, world map: [maps.md](../formats/maps.md)
- Event scripts and text: [event-script.md](../formats/event-script.md), [text.md](../formats/text.md)
- AI and object scripts: [ai-scripts.md](../formats/ai-scripts.md), [object-scripts.md](../formats/object-scripts.md)
- Set-up sprites and boss action scripts: [setup-sprites.md](../formats/setup-sprites.md), [action-scripts.md](../formats/action-scripts.md)
- Animation: [animation-scripts.md](../formats/animation-scripts.md)
- Stat records, shops, engine tables: [tables.md](../formats/tables.md)
- Graphics and LZ: [graphics.md](../formats/graphics.md), [lz.md](../formats/lz.md)
- Menus and effects: [menus.md](../formats/menus.md), [effects.md](../formats/effects.md)
- Sound: [sound.md](../formats/sound.md)
