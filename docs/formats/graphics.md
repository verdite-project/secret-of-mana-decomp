# Graphics data

Tiles, palettes, sprite frame tables, packed graphics and the title picture of Secret of Mana
(USA), as found by following the routines that load them. Codec: `tools/formats/gfx/`
(`cli.py extract|build|verify|manifest|list|picture`). Range table:
`tools/formats/gfx/ranges.txt` (addresses and names only). Manifest: `db/assets/gfx.txt`.
Open ends: [Not identified](#not-identified).

All addresses are SNES addresses in the canonical ROM banks (`C0`-`DF`). "Verified" below
means: read in the code at the address given, and the codec built on it reproduces the ROM
bytes. No outside documentation was used for anything in this file.

## Contents

[Codec and files](#codec-and-files) · [Tile formats](#tile-formats) ·
[Palettes](#palettes) · [Mask-and-history packing](#mask-and-history-packing) ·
[Object graphics](#object-graphics) · [Sprite frame tables](#sprite-frame-tables) ·
[Map tileset graphics](#map-tileset-graphics) · [World map](#world-map-mode-7) ·
[Menus, icons, font](#menus-icons-font) · [Packed graphics tables](#packed-graphics-tables) ·
[Title screen](#title-screen) · [Title picture](#title-picture) ·
[Range inventory](#range-inventory) · [Not identified](#not-identified)

## Codec and files

```
python tools/formats/gfx/cli.py extract [--force] [--only PREFIX]   ROM -> assets/gfx/
python tools/formats/gfx/cli.py build   [--build-dir build/x]       assets/gfx/ -> <build>/assets/gfx/*.bin
python tools/formats/gfx/cli.py verify  [--build-dir build/x]       round trip per range, built files
python tools/formats/gfx/cli.py manifest                            rewrite db/assets/gfx.txt
python tools/formats/gfx/cli.py list                                the range table with sizes
python tools/formats/gfx/cli.py picture [OUT.png] [--gain N]        preview of the title picture
```

| Kind in `ranges.txt` | Asset under `assets/gfx/` | Built file | Module |
|---|---|---|---|
| `tiles` | indexed PNG sheet | the tile bytes | `tiles.py`, `png.py` |
| `pal` | `.pal.txt`, one `R,G,B` token per colour | colour words | `palette.py` |
| `mh` | PNG sheet of the unpacked tiles (`.bin` when `fmt=bin`) | the packed stream | `maskhist.py` |
| `lz2` | PNG sheet of the tiles after LZ + mask-and-history | the *decompressed LZ blob* | `maskhist.py`, `tools/formats/lz/somlz.py` |
| `lz1` | PNG sheet of the tiles in a plain LZ blob | the *decompressed LZ blob* | `somlz.py` |
| `frames` | text, one block per frame record | pointer table + records | `frames.py` |
| `bits` | PNG sheet, 1 bit per pixel, rows of `width` pixels in strips of `rows` rows | the packed bit stream | `bitmap.py` |
| `bin` | binary slice | the same bytes | - |

`lz1` and `lz2` ranges do not claim ROM bytes: the LZ blobs belong to `db/assets/lz.txt`.
Their built files (`<build>/assets/gfx/packed/lz_XXXXXX.bin`) are the input of the LZ codec:
`tools/formats/lz/cli.py build` compresses that file instead of `assets/lz/lz_XXXXXX.bin`
when it exists, so an edited picture reaches the ROM (the two are the same bytes while
nothing is edited).

PNG files are written and read by `png.py` (standard library only; colour type 3, depth
1/2/4/8). Sheets carry a grey ramp as palette: the codec does not yet attach game palettes,
because the palette of a tile set is chosen at run time by object or map data that other
codecs own. Only the pixel indices are read back; the PNG palette is ignored.

No range needs a stored copy of original bytes to round-trip: every format is either a
bijection (tiles, palettes), or its original encoder choices are reproduced by rule
(mask-and-history, frame records). Fallback count: 0.

## Tile formats

Bytes per 8x8 tile and plane layout (`tiles.py`):

| `fmt` | Bytes | Layout | Used for |
|---|---|---|---|
| `1` | 8 | one plane, a byte per row | - (available) |
| `2` | 16 | rows of plane 0/1 byte pairs | window tiles, title text, one map tile |
| `3` | 24 | a 2bpp tile, then 8 bytes of plane 2 | map tiles at `DF:6000` |
| `3i` | 24 | planes 0, 1, 2 of row 0, then row 1, ... | menu icons, weapon tiles |
| `4` | 32 | 2bpp planes 0/1, then 2bpp planes 2/3 | sprites, map tiles, most packed graphics |
| `8` | 64 | four 2bpp quarters | - (available) |
| `n4` | 32 | 64 pixels as nibbles, low nibble first | source form of the Mode 7 world tiles |
| `m7` | 64 | one byte per pixel | Mode 7 character data (packed set `DB:0000`) |
| `f12` | 12 | one plane, 8 pixels wide, 12 rows | dialogue font |

Every format maps tile bytes to pixel values one to one, so any range whose length is a
multiple of the tile size round-trips whatever it contains. A sheet is `cols` tiles wide,
left to right, top to bottom; `block=2` lays the tiles out as 2x2 blocks (16x16 icons: tiles
0 1 on top, 2 3 below), and `block=WxH` as blocks W tiles wide and H high (`block=1x2`: each
pair of tiles drawn as one 8x16 character, the first on top).

## Palettes

Colour words are 15-bit, little-endian, red in the low five bits. The text form has one
`RR,GG,BB` token (0..31 each) per colour; a trailing `!` marks a word with bit 15 set so
every 16-bit value survives.

| Range | Content | Loader |
|---|---|---|
| `CC:93B0-E270` | 96 map palettes of 210 bytes = 7 rows of 15 colours (colour 0 of each row is not stored), numbers 24-119 | `Map_LoadBgPalettes`: `(index & $7F) * $D2 + $8000`, copied to the palette buffer from `7E:0622` |
| `C6:7E00-7FC0` | world map palette, 224 colours (colours 1-15 of rows 0-14; the loader reads 225 words, the last one at `C6:7FC0`) | `World_LoadPalette` |
| `C6:75B0-75D0` | 16 colour words; words 1-15 are copied to colours 1-15 of row 0 (`bgPaletteShadow+2`) when bit 0 of `$E8` is set; word 0 is not read | `Map_LoadBgPalettes` |
| `D2:DB80-DBB0`, `D2:DBC0-DBF6` | menu/window colours | `Menu_LoadSpriteTiles` reads 3 colours at `D2:DBF0` (`Pal_MenuColourSets+$30`) |
| `C8:1000-2DFF` | 256 sprite palettes of 15 colours (`Pal_Sprites`, `sprites/palettes_C81000`) | `Actor_LoadPaletteById`: `C8:1000 + 30 * n`; animation command `$B0`, palette cycles `$C8-$CF` |
| `D1:F600-FFFF` | 256 colour sets of 5 colours (`Anim_ColorSets`, `sprites/colorsets_D1F600`) | `Actor_LoadColorSet`, `Actor_StepPaletteCycle2`: `D1:F600 + 10 * n`; weapon byte 4, spell/item colour bytes, animation commands `$81`, `$B1-$B3`, `$C0-$C7` |

The map palette table is addressed from `CC:8000`, but numbers below 24 do not exist: the
bytes up to `CC:93B0` are compressed map data (claimed by `db/assets/maps.txt`). About 7% of
the colour words in the table have bit 15 set, usually whole rows of a palette; the PPU
ignores the bit and no reader of it was traced (the text form keeps it as `!`).

Next to `D2:7F00` lie the HUD colours `D2:7E00-7E2F` (`Pal_HudColours`, [Menus, icons,
font](#menus-icons-font)), the HUD frame rows `D2:7E30-7E6B` (`Hud_FrameRows`, misc codec,
[tables.md](tables.md)) and the tiles `D2:7E70-7EFF` that `Bg3_LoadTiles` copies 16 bytes at a
time to `bg3ShiftedTiles+16`. Object (sprite) palettes are selected by the object
set-up scripts; their lists are documented in `docs/formats/object-scripts.md`.

## Mask-and-history packing

Used for boss and large-object graphics and for Mode 7 scene data. Unpackers in bank `C2`:
`MaskHist_UnpackToRam` (to RAM), `MaskHist_UnpackToVram` (to VRAM through `$2118/$2119`), `MaskHist_UnpackToVramHigh` (to VRAM high bytes
`$2119` only).

```
stream  = group*
group   = mask byte, then one data byte for every 1 bit of the mask
```

The mask is read from bit 7 down. A 1 bit outputs the next stream byte; a 0 bit outputs the
byte that was output two positions earlier (both history bytes start as 0). The unpacker
rounds the requested size up to whole groups: `ceil(size / 8)` groups, 8 output bytes each.
For 16-bit bitplane data the two-back byte is the same plane of the previous row, which is
what makes the scheme work on tiles.

A stream's range ends after its last data byte, but the unpackers read one byte further (the
high byte of their last 16-bit read). `MaskHist_UnpackToRam` also stores 16 bits each time, so
the byte after its output gets the stream byte after the last literal: when the stream ends on
a literal, that is the first byte of the next stream. Three streams the game unpacks to RAM end
so (graphics entries 21 and 39, `SetupGfx_Block03`), and each is kept together with the byte
after it (`unit` lines in `db/seeds.txt`; the values are in `docs/original-bugs.md`).

The original packer is greedy: a byte equal to the byte two positions back is always coded
as a 0 bit. `maskhist.pack` does the same and reproduces every stream in the ROM (47 streams
including the ones inside LZ blobs, no exception).

Sources of streams:

- the 8-byte entries at `D0:BC52` ([Packed graphics tables](#packed-graphics-tables));
- twelve consecutive `$400`-byte sets `DB:DE3F-F79D`, addressed by the list at `D0:BB0C`
  (routine `Setup_UnpackSetListToRam`).

Some sources are LZ blobs (`docs/formats/lz.md`) that decompress to `7F:6000` first and are
then unpacked with the same routines: two stages. For those the editable picture is the
result of both stages and the built file is the first-stage output.

Two table entries name a size larger than their LZ blob produces (`DB:BC2C`: `$1800` asked,
`$1400` present; `DB:B31C`: `$1400` asked, `$1000` present): the game unpacks stale bytes of
the `setupGfxBuffer` buffer for the rest. The codec handles a stream as the whole groups it
contains, not by the table size.

## Object graphics

### Object type records, `D0:0000`

256 records of 16 bytes (claimed by `db/assets/vm.txt` as `Ai_TypeTable`; `Object_LoadTypeRecord` copies a
record to object fields `+$70..+$7F`). The fields that select graphics:

| Offset | Meaning |
|---|---|
| `+0` word | bits 0-9 x 64 = address of the type's first tile; bits 10-12 = bank - `$D5` |
| `+2` word | address of the type's part of the frame pointer table; bank `D2` for types `$80` and up, `D3` below (`Entity_TrySpawn`) |
| `+5` word | animation table, bank `D1` |
| `+$B`, `+$D` words | frame-index lists, bank `D1` |

Records `$57-$7F` are `$FF` filler except the word at `+9` and the byte at `+$F`.

### Tile pools

Uncompressed 4bpp tiles (32 bytes) in `D5:0000-DA:0D60` and `DC:0000-7CC0`. A frame names its
tiles relative to the type's first tile; the tiles of the pieces in view are copied to VRAM
every frame by the streaming routines at `Sprite_StreamCharacterTiles` (six variants selected through the table
at `Sprite_StreamTiles`), which run DMA from a list built in `tileStreamList`.

`ranges.txt` cuts the pools at every address some type record starts at (`sets=` lists the
types), so each sheet begins with a type's first tile. Pool limits: `D5:0000-FFFF`,
`D6:0000-FFFF`, `D7:0000-FFFF`, `D8:0000-7600`, `D8:8000-FB80`, `D9:0000-7DA0`,
`D9:8000-FBA0`, `DA:0000-0D60`, `DC:0000-0140`, `DC:01C0-0540`, `DC:0900-3120`,
`DC:3580-7CC0`; the gaps are `$FF`/`$00` filler or other data (see the inventory).

### Weapon tiles

`D4:0000-2FD0`: 510 tiles in the row-interleaved 3bpp form. `Spell_LoadEffectTiles` takes an 11-bit tile
index from the 64-byte records at `D0:2AA0`, multiplies by 24 and expands the tile to 4bpp in
`7E:2000` (expanders `Gfx_ExpandTilesForActor`, `Gfx_ExpandTilesColorSet0`, `Gfx_ExpandTilesColorSet1`, `Gfx_ExpandTilesColorSet2`).

The same expanders read three more blocks of this form:

- `D4:4D10-BFFF` (`Gfx_WeaponTiles2`, `sprites/weapons_D44D10`): tiles `$336-$7FF` of the
  `D4:0000` grid, addressed by the tile bases (`$0336-$067A`) of the weapon sets at `D4:C000`.
  Tile `$336` is the first tile of set 68; its top four rows are `$FF`. The weapon piece tables
  before it (anim codec) end at `D4:4D10`: the piece reader's last word is `D4:4B90`, then `$FF`
  fill that nothing reads.
- `D1:F100-F5AF` (`Gfx_EffectDigitTiles`, `sprites/digit_tiles_D1F100`, `block=1x2`): 50 digit
  tiles, all expanded by `Effect_LoadDigitTiles`. Tiles 0-19 are the tall digits 0-9, a top
  and a bottom tile each (`Effect_BuildNumberTiles` takes tiles 2 x digit and 2 x digit + 1),
  20-39 a second tall set, 40-49 the small digits 0-9. The sheet draws each pair as one 8x16
  character, so the two tall sets read 0-9 across; the small digits, one tile each, come out
  in pairs (0 over 1, 2 over 3, ...).
- `D0:DF00-FFCF` (`Gfx_CasterTiles`): 350 tiles, `D0:DF00 + spell * 48` (`Spell_LoadCasterTiles`).

## Sprite frame tables

`D2:0000-7D0C` (1,341 pointers, then records) and `D3:0000-6668` (851 pointers, then
records). A type's frames are a run of 16-bit pointers inside the table of its bank; the
pointers address frame records in the same bank. Parser: `Sprite_ParseFrame`.

```
+0   flags: bits 0-3 = n, the number of 16x16 pieces (0 means 1)
            $40 = hurt box present, $20 = guard box present
            $10 = boxes are 3 bytes each (otherwise 2); $80 = not read by the parser
+1   tile words until 4 * n tiles are listed (four 8x8 tiles per piece):
       0xii iiii iiii 0000   one tile, number i (source = first tile of the type + i * 32;
                             bit 14 is masked off)
       11ii iiii iiii cccc   c + 1 consecutive tiles starting at i
       10ii iiii iiii cccc   tile i repeated c + 1 times
..   n piece words: low byte = y (7 bits, signed) with $80 = one priority level up
                    when the actor's groundAttr is 1-3,
                    high byte = x (7 bits, signed) with $80 = horizontal flip
..   the boxes that the flags announce, hurt box first: 3 bytes = y offset, x offset,
     size; 2 bytes = one byte of signed nibbles * 4 (x low, y high), size; the size
     byte is two nibbles * 4 (x size low, y size high). Read only while mapEntityMode
     bit 7 is set; y is taken relative to the actor's height
```

Text form (`frames.py`): a `pointers` block listing the table in order by record label
(`none` = `$FFFF`), then one `frame LABEL flags=HH` block per record with `tiles`, `piece x y
[hflip] [alt]` and `box HEX` lines. Records are laid out in the order written and the
pointer table is regenerated from the labels, so records can be added, removed or resized.
Bytes that no pointer reaches are kept as `raw HEX` blocks in place (`D3:6433-6434`,
`D3:643E-6538`). One record in `D2` starts two bytes inside the previous one (the previous
record's last word doubles as its start); the text marks it `overlap=2`.

Option `chain=$ADDR` adds records that no pointer reaches, laid back to back from ADDR
while they fit in the range: `D2:7D0C-7DFF` (`table=$0 chain=$7D38`, 13 unused records).

## Map tileset graphics

Loader `TileGfx_LoadList` / `TileGfx_LoadRun`. A tileset's graphics are assembled from a list of runs:

| Address | Content |
|---|---|
| `CC:E270` | four 3-byte base addresses: `DF:E7E0` (2bpp), `DF:6000` (3bpp), `DC:0000` (4bpp), `DD:0000` (64 bytes per tile, the 8bpp size; no list uses it) |
| `CC:E27E` | word pointers to the run lists, one per tileset (37 used) |
| `CC:E300-EADA` | run lists; entry = word (bits 13-15 type, bits 0-12 tile index) + byte (count - 1) |

Types 0-3 read 2bpp tiles (16 bytes) and fill the upper planes from flag bits, types 4-5
read 3bpp tiles (24 bytes, format `3`) and fill plane 3, type 6 copies 4bpp tiles from
`DC:0000 + index * 32` (the 13-bit index reaches through banks `DC-DF`; five runs go past `DF:FFFF` and read the start of bank C0, see [maps.md](maps.md)), type 7 would read
`DD:0000 + index * 64`.

Because the lists address tiles by index into fixed bases, the tile data is kept as pools
(`bg/...` in `ranges.txt`), cut only where filler or another format interrupts: 4bpp
`DC:7E60-E000`, `DD:0000-FFFF`, `DE:0000-7060`, `DE:7460-FFFF`, `DF:0000-5F40`,
`DF:67A0-7720`, `DF:E520-E720`, `DF:E800-FFFF`; 3bpp `DF:6000-6798`, `DF:7728-E520`; 2bpp
`DF:E7E0-E800`. The lists and bases at `CC:E270-EADA` are not claimed (map structure; left
to the map codec).

Other map-load graphics steps:

- `TileGfx_LoadAnimatedTiles` animated tiles: byte table `C8:0400` (`TileAnim_Sets`, per tileset)
  selects 8 consecutive bytes at `C8:0441 + 2 * value` (`TileAnim_Entries`; the sets overlap); each byte names a `$200`-byte page in bank `DC` (`(b & $3F) * $200 +
  $8000`) from which `$80` bytes go to VRAM `$3600 + n * $40`.
- `Map_InitBg3`: `C6:6C00`, `$800` bytes, to VRAM `$4900` when bit 0 of `$E8` is set. That is
  inside the BG3 tile area (`BG34NBA` = 4, base `$4000`), and BG3 is 2bpp in the map's mode 1
  (`BGMODE` = `$09`), so these are 128 2bpp tiles, BG3 tiles `$120-$19F` (`Gfx_Bg3ExtraTiles`,
  `world/bg3_extra_tiles_C66C00`, `fmt=2`; BG1 and BG2 tiles start at `$0000` and do not reach
  `$4900`). With the same flag `Map_LoadBgPalettes` takes colours 1-15 of row 0 from
  `Pal_Bg3ExtraColours`.
- `Obj_LoadMirroredTiles`: `D1:F5B0`, `$50` bytes = 10 1bpp tiles expanded to VRAM `$6000` (`Gfx_MirroredObjectTiles`, `sprites/D1F5B0`).
- `Bg3_LoadTiles`: `D2:7F00`, `$300` bytes to VRAM `$4040`, after clearing `$4000-$403F` (claimed in [Menus, icons, font](#menus-icons-font)).

## World map (Mode 7)

| Range | Content | Loader |
|---|---|---|
| `C6:0000-2000` | 256 tiles, format `n4` (two pixels per byte) | `World_ExpandMode7Tiles` expands to Mode 7 character bytes |
| `C6:7D80-7E00` | 256 nibbles: the high nibble added to every pixel of a tile | `World_ExpandMode7Tiles` (misc codec `WorldMap_TileHighNibbles`) |
| `C6:2000-3000` | 128 4bpp tiles to VRAM `$4000` | `World_LoadTiles` |
| `C6:3000-4000` | 128 4bpp tiles to VRAM `$6000` (sprites) | `World_LoadSpriteTiles`, table `World_SpriteDmaParams` |
| `C6:7E00-7FC0` | palette | `World_LoadPalette` |
| `C7:FB00-FB9F` | 10 2bpp tiles (compass letters and arrows), `$A0` bytes to VRAM `$7000` | `WorldMap_UploadCompassTiles` from `WorldMap_Init` |
| `C6:8000-C7:423D` | byte-run packed 512-byte chunks, pointer words at `C6:8000`, bank bits at `C6:7FC0` | routine copied from `WorldMap_RowUnpacker` to `7E:0B00` |

The last row is the world tile map (chunks of the Mode 7 map), not graphics; it is left to
the map codec. Its packing, for whoever takes it: a byte below `$C0` is a literal; a byte
`$C0` or above repeats the following byte `(b & $3F) + 1` times; a chunk is 512 output bytes
written through `$2180`.

Packed sets `DA:1000` and `DA:37F8` ([Packed graphics tables](#packed-graphics-tables),
entries 24 and 25) unpack to 128-wide Mode 7 tile maps; they are claimed here as
mask-and-history streams kept in unpacked binary form (`fmt=bin`). The LZ blob `DB:0000`
(entry 26, script opcode `$1E`) unpacks to 112 Mode 7 characters (`lz2`, `fmt=m7`).

## Menus, icons, font

| Range | Content | Reader |
|---|---|---|
| `D2:8400-C600` | 176 icons, 4 tiles of format `3i` each (96 bytes per icon) | `Icons_Build`, `Icons_ExpandIconTile`: `icon * 96 + $8400` |
| `D2:D080-D480` | 64 2bpp tiles, expanded to 4bpp | `SpriteWindow_ExpandTilePlain` |
| `D2:D480-D880` | 64 2bpp tiles used as masks | `Text_BlendTilePair` |
| `D2:D880-DA50` | 29 2bpp tiles: the first 448 bytes copied by `Menu_CopyFrameTiles`; tiles 27-28 (`D2:DA30-DA4F`) uploaded as sprite tiles `$20-$21` by `Menu_LoadSpriteTiles` | `Menu_CopyFrameTiles`, `Menu_LoadSpriteTiles` |
| `D2:DC00-DFE4` | dialogue font: 83 glyphs, 8x12, one bit per pixel; glyph = `(code - $80) * 12` | `Text_DrawLineGlyphs` |
| `D2:7E00-7E2F` | 24 colours: BG colours 2-3 (`Map_LoadBgPalettes`, `Field_UpdateBg3Scene`), HUD gauge colours (`Party_UpdateAttackGauge`; `Character_ChargeAttack` reads `+4n`, `+4n+2`, `+4n+6`, full gauge `7E28`/`7E2A`) | `Map_LoadBgPalettes`, `Field_UpdateBg3Scene`, `Party_UpdateAttackGauge`, `Character_ChargeAttack` |
| `D2:7E70-7EFF` | 9 2bpp tiles; tiles 0-7 copied to `bg3ShiftedTiles+16` and expanded by `Bg3_ExpandShiftedTiles` (`Bg3_LoadTiles`); tile 8 (`D2:7EF0`) is read by nothing | `Bg3_LoadTiles` |
| `D2:7F00-81FF` | 48 2bpp BG3 tiles, DMA to VRAM `$4040` (`Bg3_LoadTiles`, after clearing BG3 tiles 0-7 at `$4000`); tiles 15 and 32 also by `Field_UploadMarkerTiles` | `Bg3_LoadTiles`, `Field_UploadMarkerTiles` |
| `C2:D057-D076` | 2 2bpp tiles `Field_FlashTileGraphics`, uploaded by `Field_UploadMarkerTiles` with A = 1 | `Field_UploadMarkerTiles` |
| `C7:FBE0-FBFF` | 16 menu colours to CGRAM `$20` (`Menu_LoadGraphics`; colour 0 also by `Menu_LoadPalette`) | `Menu_LoadGraphics`, `Menu_LoadPalette` |
| `C7:FC00-FFFF` | 32 4bpp menu background tiles, VRAM `$4000` (`Menu_LoadGraphics`) | `Menu_LoadGraphics` |
| `CC:FD80-FDFF` | `Pal_StatusFlagSprites` (`ui/status_flag_colours_CCFD80`): 64 colours (4 rows of 16) that `Menu_LoadCharacterSprites` copies to CGRAM `$C0` on the status screen, sprite palettes 4-7 | `Menu_LoadCharacterSprites` |
| `CC:FE00-FFFF` | `Gfx_StatusFlagSprites` (`ui/status_flag_sprites_CCFE00`, `fmt=4 block=2`): 16 4bpp sprite tiles. On the status screen `Menu_LoadCharacterSprites` DMAs them to VRAM `$4480`, after the three `$100`-byte tile blocks it sends to `$4300`; with `OBSEL` = 2 (sprite tiles from `$4000`) that is sprite tiles `$48-$57`. `Status_DrawFlagSprites` draws them as four 16x16 sprites, each four tiles in the order top-left, top-right, bottom-left, bottom-right (tile word `$1848` + 0, 4, 8 or 12; palette 4 + flag / 2), for the event flags `$90-$97` | `Menu_LoadCharacterSprites`, `Status_DrawFlagSprites` |
| `CC:0B5B-0B60`, `C9:FFDB-FFE0` | 3 colours before each copy of the credits command table | - |
| `DC:FF80-FFFF` | 4 4bpp tiles copied to `uiTileStaging` by credits command 6 (`Credits_LoadTiles`, copy `CreditsDup_LoadTiles`; coverage) | credits command 6 |

Unused but typed by shape (no static reference, no coverage read, no computed index from a
neighbouring table reaches them):

| Range | Content |
|---|---|
| `D2:C680-C8FF` | not unused: `RingMenu_FrameTiles`, the ring menu cursor and marker tiles, ten 64-byte blocks that `RingMenu_UploadFrameTiles` (D0:CDF9) DMAs to VRAM (drawn as five 16x16 4bpp sprites; the first includes the `$00` run `C6D6-C709`) |
| `D2:DFE4-E535` | 12-pixel-wide 1bpp glyph rows (kana, Latin letters, digits, some kanji), two rows packed in three bytes (`bits width=12`) |
| `D2:FDFE-FFFF` | more 12-pixel rows of the same form (kanji), cut after the title picture stream; the last row is 8 pixels short |
| `C2:B8D6-BAD5` | **not unused**: `World_MarkerTiles`, 16 4bpp tiles forming 16x16 shapes, the world map marker sprites that `World_LoadMarkerGraphics` (C2:B75E) DMAs (`$200` bytes) to VRAM word `$7800` |
| `C2:FFDC-FFFF` | 18 colours, a grey ramp up and down, after the set-up palettes |
| `C6:4840-49FF` | **not unused**: `Pal_WorldAlt`, 210 colour words and 14 zero words, the world map palette that `World_LoadPalette` copies instead of `Pal_World` (`C6:7E00`, same size) when `flightMode` bit 6 is set (`bit z:$E2` with A 16-bit tests bit 14) |

The `bits` kind: the bytes are one bit stream, most significant bit first; every `width`
bits are a pixel row. The PNG shows the rows in strips of `rows` rows side by side (2-pixel
gaps); padding in the last row must stay colour 0.

## Packed graphics tables

`D0:BC52`: 45 entries of 8 bytes, used by opcodes `$09-$12`, `$1D` and `$1E` of the object
set-up script interpreter (`Setup_RunScript`; see `docs/formats/object-scripts.md`):

| Offset | Meaning |
|---|---|
| `+0` byte | source bank |
| `+1` byte | destination bank, for the unpack to RAM (`Setup_UnpackEntryToRam`) |
| `+2` word | source address |
| `+4` word | destination: VRAM word address, or the RAM address for the unpack to RAM |
| `+6` word | size in bytes |

The source is either a mask-and-history stream or an LZ blob holding one. 17 LZ blobs and
18 direct streams are reached from the table (several entries share a source or start inside
another entry's stream; `entries=` in `ranges.txt` lists them). `Setup_UnpackSetListToRam` uses three more
lists at `D0:BAC0`, `D0:BADF` and `D0:BB0C`; the last one names the twelve `$400`-byte sets
at `DB:DE3F`. With these, `DA:1000-FFA2` and `DB:0000-F79D` are covered without gaps.

## Title screen

The boot/title program ([boot-program.md](../boot-program.md)) loads three plain LZ blobs of tiles:

| LZ blob | Decompressed | Content |
|---|---|---|
| `C7:C1C0` | 1,024 bytes | 64 2bpp tiles as the staff roll reads them (`Credits_LoadFont`, tiles at VRAM `$4800`); on the title screen the same bytes are tiles 96-127 of the 4bpp area |
| `DC:E800` | 3,072 bytes | 96 4bpp tiles: the title logo, tiles 0-95 of the 4bpp area |
| `DC:F240` | 8,192 bytes | 512 2bpp tiles, 16 per row: foliage overlay |

`C7:C1C0` and `DC:E800` land at `7E:4C00` and `7E:4000`. `Title_LoadGraphics` allocates a BG2
tile area of `$80` tiles at depth 2 (`Tile_AllocArea` with A = `$46`: layer `$44` = BG2, depth
2 = 4bpp), sends `7E:4000-4FFF` (`$1000` bytes) there in one transfer and sets `BGMODE` = 3, in
which BG2 is 4bpp; the title text pages (`Title_DrawTextPage`) use tile numbers 0-127. So on
the title screen the two blobs form one set of 128 4bpp tiles. `DC:F240` is the BG3 2bpp area of
`$200` tiles of `AltScene_LoadBackground` (A = `$49`).

They are `lz1` ranges: the PNG is the decompressed content.

## Title picture

`D2:E536-FDFE` (6,344 bytes): the 256x192 picture behind the title, a Huffman-coded
transform picture decoded by the title program (task entry `Pic_TaskMain` in the decompressed
boot program). It is lossy, so the stored asset is the stream itself (`bin`);
`tools/formats/gfx/dct.py` models the container completely (it finds the end of the
stream by decoding) and renders a preview.

### Container

```
+0      byte   start value of the luminance predictor (the byte the title task passes on
               in the high half of an argument, 7E:A027)
+1      byte   N = number of internal tree nodes
+2      N x 2  child links of node k, for bit 0 and bit 1: child = k + 1 + link; a result
               of 255 or more is leaf number (k + 1 + link - 255)
+2+2N   N+1    one symbol byte per leaf
+3N+3   ...    bit stream: big-endian 16-bit words, most significant bit first
```

In the ROM N is 129: links `D2:E538`, leaves `D2:E63A`, bit stream `D2:E6BC`. The last
word read ends at `D2:FDFE` with 14 unused bits and no pending run. Tree builder `Huff_BuildTree`,
bit reader `Huff_DecodeSymbol`.

### Symbols and values

A symbol `$80 + k` stands for `k + 1` zero values; any other symbol is a signed 7-bit value
(`Huff_ReadValue`). Runs carry over block and section boundaries.

1. Palette: three passes (red, green, blue) of 232 values; each value is a delta to the
   previous one of the pass, 8-bit wrap; the results are 5-bit components (`Pic_ReadColourComponent`,
   `Pic_ReadPalette`). The colours are sorted so that the deltas are small.
2. Picture: 12 rows of 16 macroblocks, bottom row first. A macroblock is four luminance
   blocks (top left, bottom left, bottom right, top right) and two colour blocks covering
   the whole macroblock at half resolution. A block is 64 values in zig-zag order
   (`Pic_ReadCoefficients`); the first value is a delta to the first value of the previous block of the
   same component (only the low byte is used).

### Reconstruction

- Dequantisation (`Pic_Dequantise`): each value times the table byte of its position, using the
  PPU multiplier. The 64-byte table is not in the stream: it is copied by `Pic_CopyQuantTable` from
  `7E:5FCA` (offset `$FCA` of the decompressed boot data blob `C7:B480`) to `00:1D00`.
- Transform (`Pic_InverseTransform`): an 8x8 Walsh-Hadamard transform in sequency order - additions and
  subtractions only, no cosine table - applied to columns, then rows, the second pass with
  `+4` and an arithmetic shift right by 3. Sign rows: `++++++++ ++++---- ++----++ ++--++--
  +--++--+ +--+-++- +-+--+-+ +-+-+-+-`.
- Colour (`Pic_ComputeColourOffsets`): from colour blocks C1 (fifth) and C2 (sixth): red offset `C2 / 2`,
  green offset `-(C2 / 4 + C1 / 8)`, blue offset `C1 / 2`.
- Pixels (`Pic_ConvertBlockPixels`): component = luminance / 4 + offset, as 6-bit values; if a component
  leaves 0..63 the three are pulled back together; then halved to 5 bits.
- Palette mapping (`Pic_MapColour`): the 5-bit components index a nearest-colour table at
  `7F:8000` (built by `Pic_BuildLookup` by growing regions around the 232 palette colours); the
  resulting palette indices are turned into 8bpp tiles (`Pic_EmitBlockTiles`) and queued for VRAM.

`dct.py` follows these steps up to the 5-bit components and writes them as an RGB preview;
it does not rebuild the nearest-colour table. Checked against the stream's own palette:
mean squared distance from a decoded pixel to its nearest palette colour is about 2 (in
5-bit units), and the preview shows the scene of the title screen. On screen the picture is
brighter than these values; the stage that does that was not traced (`--gain N` multiplies
the preview for viewing).

## Range inventory

`python tools/formats/gfx/cli.py list` prints every range. Summary (ROM bytes claimed by
`db/assets/gfx.txt`):

| Group | Ranges | Bytes | Format | Driven by |
|---|---|---|---|---|
| Object tile pools `D5:0000-DA:0D60`, `DC:0000-7CC0` | 123 | 355,392 | 4bpp | type records `D0:0000` |
| Weapon tiles `D4:0000-2FD0` | 1 | 12,240 | 3bpp row-interleaved | `D0:2AA0` records, `Spell_LoadEffectTiles` |
| More 3bpp tiles `D4:4D10-BFFF`, `D1:F100-F5AF`, `D0:DF00-FFCF` | 3 | 39,024 | 3bpp row-interleaved | `D4:C000` tile bases; `Effect_LoadDigitTiles`; `Spell_LoadCasterTiles` (`D0:DF00 + spell * 48`) |
| Mode 7 scene `C6:6700-6BFF`, colours `C6:75D0-75FF` | 4 | 1,328 | 4bpp, n4, colours | `Mode7Scene_LoadGraphics` |
| Ring menu icon colours `D2:C900-D07F` | 1 | 1,920 | 192 x 5 colours | `RingMenu_CopyIconColour` |
| Map tile pools `DC:7E60-DF:FFFF` | 11 | 220,176 | 4bpp, 3bpp, 2bpp | run lists `CC:E300`, bases `CC:E270` |
| World map tiles and `C6:6C00` | 4 | 18,432 | Mode 7 nibble form, 4bpp; `C6:6C00` 2bpp BG3 tiles | `World_ExpandMode7Tiles`, `World_LoadSpriteTiles`, `World_LoadTiles`, `Map_InitBg3` |
| Icons, window tiles, font | 5 | 20,388 | 3bpp row-interleaved, 2bpp, 1bpp 8x12 | `Icons_Build`, `SpriteWindow_ExpandTilePlain`, `Text_BlendTilePair`, `Menu_CopyFrameTiles`, `Text_DrawLineGlyphs` |
| Palettes | 7 | 30,982 | colour words | `Map_LoadBgPalettes`, `World_LoadPalette`, `Menu_LoadSpriteTiles`, `Actor_LoadPaletteById`, `Actor_LoadColorSet` |
| Mirrored object tiles `D1:F5B0` | 1 | 80 | 1bpp | `Obj_LoadMirroredTiles` |
| Mask-and-history streams `DA:1000-FFA2`, `DB:0000-F79D` | 30 | 87,054 | packed 4bpp / Mode 7 | `D0:BC52`, `D0:BB0C` |
| Sprite frame tables `D2:0000-7D0C`, `D3:0000-6668` | 2 | 58,228 | pointer table + records | type records, `Sprite_ParseFrame` |
| Title picture stream `D2:E536-FDFE` | 1 | 6,344 | Huffman + Walsh transform | title task `Pic_TaskMain` |
| HUD, BG3, menu, credits, world map compass, unused tiles and colours (listed under [Menus, icons, font](#menus-icons-font)); `D2:D880` extended by 16 bytes | 18 | 6,516 | 2bpp, 4bpp, colours, `bits` | see that section |
| Unused frame records `D2:7D0C` (frames, `chain`), debug hex font `Gfx_DebugHexFont` (`bits`) | 2 | 459 | frame records, 1bpp | frames: none (unused); font: `Debug_UploadHexDigit` |
| **Total claimed** (`cli.py list`, 213 claiming ranges) | | **858,563** | | |
| Second stage of LZ blobs (`lz2`) | 17 | (39,027 in `lz.txt`) | LZ + mask-and-history 4bpp | `D0:BC52` |
| Tiles in plain LZ blobs (`lz1`) | 3 | (4,382 in `lz.txt`) | LZ + 2bpp / 4bpp | title program |

## Not identified

Ranges this codec looked at and does not claim. "Reader" is the routine known to use the
data, where one was found.

| Range | Bytes | Observation |
|---|---|---|
| `C6:4840-66FF` | | now typed, readers found: colours `C6:4840-49FF` are `Pal_WorldAlt` (`World_LoadPalette`, above), the "eight 16-column maps" are the two world map sky layers `C6:4A00-53FF` / `C6:5700-64FF` (`WorldMap_ScrollSky`; misc codec, [tables.md](tables.md)), with 48 / 32 unread columns after each. Earlier: sine table `Mode7Scene_Sine` and gradient `Globe_Gradient` (misc codec), scene sprite tiles `C6:6700-69FF` and mode 7 tiles `C6:6A00-6BFF` |
| `C6:7400-75AF`, `C6:7D40-7DFF` | | now claimed (misc codec): BG3 picture tiles and attributes `C6:7400` (`Field_DrawBg3SceneColumn`), records 48-63 of `Map_SpotsD00` `C6:7D40`, tile high nibbles `C6:7D80` |
| `C6:7FC0-C7:423D` | ~49,800 | world tile map chunks, byte-run packed (see [World map](#world-map-mode-7)); map codec |
| `C7:FA22-FAFF`, `C7:FBD0-FBDF` | 238 | `FA22-FAE1`: 192 high-entropy bytes (6.8 bits/byte), then a `$FF` run; `FBD0-FBDF`: 16 bytes; no reader for either. Ruled out: tiles, an LZ header (type `$91`), a title-picture container (node count `$94` needs a 445-byte header), a copy of any other 12-byte stretch of the ROM. The rest of `C7:FA22-FFFF` is claimed: compass tiles `FB00`, scene sprite positions `FBA0`/`FBB8` (misc), menu colours `FBE0`, menu tiles `FC00`. (`C7:C4F5-FA21` = set-up object sprite frames, setup codec) |
| `CA:B57A-BDFF`, `CA:BE58-FF6F` | | now claimed: set-up object sprite frames, reader `SetupObj_BuildFrame` (coverage reads them); a frame is a count byte, a flags byte, 4-byte pieces, then optional box words (not a 16-bit count). `CA:B57C-BDFF` repeats parts of `CA:BE58` and is referenced by no script. Setup codec, [setup-sprites.md](setup-sprites.md) |
| `CC:E270-EADA` | 2,154 | tileset graphics bases and run lists ([Map tileset graphics](#map-tileset-graphics)); map codec |
| `D0:1000-4ED2` | 16,083 | holds 12-byte records per object type from `D0:1000` (`Actor_LoadAttackRecord`) and the 64-byte spell records at `D0:2AA0` (`Stats_Spells`, `Spell_LoadEffectTiles`); extents not measured |
| `D0:BAC0-BDBA` | 762 | lists of `Setup_UnpackSetListToRam` and the 45 entries at `D0:BC52` |
| `D2:7D0C-7DFF` | | now typed: 13 frame records in the `D2` format at `D2:7D38-7DFA` (piece counts 1, 2, ... 6, 6, 6, 5 ... 1; pieces rise frame by frame), reached by no pointer and read by nothing; kind `frames` with `table=$0 chain=$7D38` (option added to `frames.py`). The 44 bytes before them (piece-word-like `$78xx` words) and the 6 after (a record cut off: flags `$08`, one tile word) are `raw` blocks of that text |
| `D2:8200-8399` | | now typed (misc codec `leftovers.txt`): an older copy of `RingMenu_Entries` (`D8:FD7E`, tables codec), 205 entry words; 37 bytes differ from the table in use; no reader |
| `D2:C600-D07F` | | now claimed: icon tile words `C600` (misc), ring menu frame tiles `C680` (`RingMenu_FrameTiles`), ring menu icon colours `C900` |
| `D2:DFE4-E535`, `D2:FDFE-FFFF` | | now typed: 12-pixel 1bpp glyph rows, kind `bits`, no reader |
| `D9:FF08-FFDE` | | now typed: an 8x8 1bpp hex-digit font (reader: `Debug_UploadHexDigit`, glyph = nibble * 8) (16 glyphs `0`-`F`, 8 bytes each) and a partial copy of glyphs `5`-`F` that starts 3 rows into glyph `5` (`RingMenu_DisableEntry`); kind `bits`, width 8. The one coverage read (`RingMenu_DisableEntry` by `RingMenu_SetCentre`) is `RingMenu_SetCentre` indexing `RingMenu_Angles` (`D8:FF18`) with X = `$FFFE` when the ring has no entries, not a reader. Correction: the font does have a reader, `Debug_UploadHexDigit` (`Debug_UploadHexDigit`, called by `Debug_ShowLeaderPosition`) copies glyph `nibble * 8` from `RingMenu_DisableEntry`; label `Gfx_DebugHexFont` |
| `D3:EA04-FFFF` | | code of the same kind as the blocks below. (`D3:6668-E9FF` = effect piece lists, `D0:C0E6-C7FF` caster piece lists, `D4:3000-4D0F` and `D4:C000-FDB5` weapon piece lists: anim codec, `docs/formats/animation-scripts.md`) |
| `DB:F79D-F82D`, `DB:FF8A-FFEE`, `DC:F7FA-F7FF`, `DC:FA8F-FA90`, `DC:FF2A-FF7F` | 339 | The Fx data `DC:F800-F906`, `DC:FA91-FBE0`, `DC:FC05-FE89` is claimed by the misc codec ( [effects.md](effects.md)); `DC:F7FA-F7FF` follows the LZ blob `DC:F240` (one past-the-end read by `Lz_FetchToken`, no layout); `DC:FA8F-FA90` are bytes 4-5 of the burst block list whose start is in `system`'s code file. `DB:F79D-F82D`: structured bytes after the mask-and-history streams, no static reference, no coverage read (entries of the `D0:BB0C` pointer table point into it). `DB:FF8A-FFEE` rises slowly from `$C0` to `$FE` like the top of a sine table, no reader. `DC:FF2A-FF7F`: ten words `$00FF`, then bytes, no reader. Claimed since: `D9:7DE0-7FCE` (misc), `DC:FE8A-FF29` and `DC:FF80-FFFF`, `D8:FB80-FFCC` (tables codec), `DC:E000-E7FF` (setup codec) |
| `DC:F02F-F23F` | 529 | dense data between two title LZ blobs; not an LZ blob (first byte `$26` is no type); no static reference; the only coverage read is `Lz_FetchToken` reading one byte past the end of the stream before it. Ruled out: an LZ header anywhere inside (no `t 00 size` with a plausible size), a token stream that ends at `F240` (token walks from any of the first 40 bytes converge and run on to `F267`, inside the next blob), a copy of another part of the ROM (best match 5 of 130 12-byte chunks). Byte statistics (7.0 bits/byte) and the token walk fit the tail of an older, longer LZ stream left in the image, which cannot be proven |
| filler | ~6,000 | `$FF`/`$00` runs between tile pools: `D8:7600-77DF`, `D8:7D22-7FFF`, `DA:0D60-0FFF`, `DC:0140-01BF`, `DC:0540-08FF`, `DC:3120-357F`, `DC:7CC0-7E5F`, `DE:7060-745F`, `DF:5F40-5FFF`, `DF:E720-E7DF` |

Banks `C8`, `CB`, `CC:0000-93AF`, `CD`, `CE`, `CF` were not examined by this codec beyond the
tables named above (maps and events).
