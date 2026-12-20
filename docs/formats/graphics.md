# Graphics data

Tiles, palettes, sprite frame tables, packed graphics and the title picture of Secret of Mana
(USA), as found by following the routines that load them. Codec: `tools/formats/gfx/`
(`cli.py extract|build|verify|manifest|list|picture`). Range table:
`tools/formats/gfx/ranges.txt` (addresses and names only). Manifest: `db/assets/gfx.txt`.
Naming proposals and open ends: `docs/handoff/gfx.md`.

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
| `bin` | binary slice | the same bytes | - |

`lz1` and `lz2` ranges do not claim ROM bytes: the LZ blobs belong to `db/assets/lz.txt`.
Their built files (`<build>/assets/gfx/packed/lz_XXXXXX.bin`) are the input the LZ codec
would have to compress for an edited picture to reach the ROM (see the hand-off).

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
0 1 on top, 2 3 below).

## Palettes

Colour words are 15-bit, little-endian, red in the low five bits. The text form has one
`RR,GG,BB` token (0..31 each) per colour; a trailing `!` marks a word with bit 15 set so
every 16-bit value survives.

| Range | Content | Loader |
|---|---|---|
| `CC:93B0-E270` | 96 map palettes of 210 bytes = 7 rows of 15 colours (colour 0 of each row is not stored), numbers 24-119 | `C1:F62D`: `(index & $7F) * $D2 + $8000`, copied to the palette buffer from `7E:0622` |
| `C6:7E00-7FC0` | world map palette, 224 colours | `C1:F90A` |
| `C6:75B0-75D0` | 16 colour words; the first 15 are copied to `7E:0602` when bit 0 of `$E8` is set | `C1:F62D` |
| `D2:DB80-DBB0`, `D2:DBC0-DBF6` | menu/window colours | `C0:2010` reads `D2:DBC0` |
| `C8:1000-2DFF` | 256 sprite palettes of 15 colours (`Pal_Sprites`, `sprites/palettes_C81000`) | `Actor_LoadPaletteById` (`C1:D90D`): `C8:1000 + 30 * n`; animation command `$B0`, palette cycles `$C8-$CF` |
| `D1:F600-FFFF` | 256 colour sets of 5 colours (`Anim_ColorSets`, `sprites/colorsets_D1F600`) | `Actor_LoadColorSet` (`C1:859B`), `Actor_StepPaletteCycle2` (`C0:EDD7`): `D1:F600 + 10 * n`; weapon byte 4, spell/item colour bytes, animation commands `$81`, `$B1-$B3`, `$C0-$C7` |

The map palette table is addressed from `CC:8000`, but numbers below 24 do not exist: the
bytes up to `CC:93B0` are compressed map data (claimed by `db/assets/maps.txt`). About 7% of
the colour words in the table have bit 15 set, usually whole rows of a palette; the PPU
ignores the bit and no reader of it was traced (the text form keeps it as `!`).

`D2:7E00`, `D2:7E28`, `D2:7E30` and `D2:7E70` (8 x 16 bytes copied to `7F:FF10` by
`C1:F767`) are small colour tables next to `D2:7F00`; not claimed (see
[Not identified](#not-identified)). Object (sprite) palettes are selected by the object
set-up scripts; their lists are documented in `docs/formats/object-scripts.md`.

## Mask-and-history packing

Used for boss and large-object graphics and for Mode 7 scene data. Unpackers in bank `C2`:
`C2:24F1` (to RAM), `C2:255E` (to VRAM through `$2118/$2119`), `C2:25D7` (to VRAM high bytes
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

The original packer is greedy: a byte equal to the byte two positions back is always coded
as a 0 bit. `maskhist.pack` does the same and reproduces every stream in the ROM (47 streams
including the ones inside LZ blobs, no exception).

Sources of streams:

- the 8-byte entries at `D0:BC52` ([Packed graphics tables](#packed-graphics-tables));
- twelve consecutive `$400`-byte sets `DB:DE3F-F79D`, addressed by the list at `D0:BB0C`
  (routine `C2:2476`).

Some sources are LZ blobs (`docs/formats/lz.md`) that decompress to `7F:6000` first and are
then unpacked with the same routines: two stages. For those the editable picture is the
result of both stages and the built file is the first-stage output.

Two table entries name a size larger than their LZ blob produces (`DB:BC2C`: `$1800` asked,
`$1400` present; `DB:B31C`: `$1400` asked, `$1000` present): the game unpacks stale bytes of
the `7F:6000` buffer for the rest. The codec handles a stream as the whole groups it
contains, not by the table size.

## Object graphics

### Object type records, `D0:0000`

256 records of 16 bytes (claimed by `db/assets/vm.txt` as `Ai_TypeTable`; `C1:DFD3` copies a
record to object fields `+$70..+$7F`). The fields that select graphics:

| Offset | Meaning |
|---|---|
| `+0` word | bits 0-9 x 64 = address of the type's first tile; bits 10-12 = bank - `$D5` |
| `+2` word | address of the type's part of the frame pointer table; bank `D2` for types `$80` and up, `D3` below (`C0:DE83`) |
| `+5` word | animation table, bank `D1` |
| `+$B`, `+$D` words | frame-index lists, bank `D1` |

Records `$57-$7F` are `$FF` filler.

### Tile pools

Uncompressed 4bpp tiles (32 bytes) in `D5:0000-DA:0D60` and `DC:0000-7CC0`. A frame names its
tiles relative to the type's first tile; the tiles of the pieces in view are copied to VRAM
every frame by the streaming routines at `C1:95BC` (six variants selected through the table
at `C1:954E`), which run DMA from a list built at `7E:0C00`.

`ranges.txt` cuts the pools at every address some type record starts at (`sets=` lists the
types), so each sheet begins with a type's first tile. Pool limits: `D5:0000-FFFF`,
`D6:0000-FFFF`, `D7:0000-FFFF`, `D8:0000-7600`, `D8:8000-FB80`, `D9:0000-7DA0`,
`D9:8000-FBA0`, `DA:0000-0D60`, `DC:0000-0140`, `DC:01C0-0540`, `DC:0900-3120`,
`DC:3580-7CC0`; the gaps are `$FF`/`$00` filler or other data (see the inventory).

### Weapon tiles

`D4:0000-2FD0`: 510 tiles in the row-interleaved 3bpp form. `C1:8654` takes an 11-bit tile
index from the 64-byte records at `D0:2AA0`, multiplies by 24 and expands the tile to 4bpp in
`7E:2000` (expanders `C1:C599`, `C1:C5D1`, `C1:C731`, `C1:C8A9`).

## Sprite frame tables

`D2:0000-7D0C` (1,341 pointers, then records) and `D3:0000-6668` (851 pointers, then
records). A type's frames are a run of 16-bit pointers inside the table of its bank; the
pointers address frame records in the same bank. Parser: `C0:F645`.

```
+0   flags: bits 0-3 = n, the number of 16x16 pieces (0 means 1)
            $40 = first box present, $20 = second box present
            $10 = boxes are 3 bytes each (otherwise 2); $80 = not traced
+1   tile words until 4 * n tiles are listed (four 8x8 tiles per piece):
       0iii iiii iiii 0000   one tile, number i (source = first tile of the type + i * 32)
       11ii iiii iiii cccc   c + 1 consecutive tiles starting at i
       10ii iiii iiii cccc   tile i repeated c + 1 times
..   n piece words: low byte = y (7 bits, signed) with $80 = "alternate" flag,
                    high byte = x (7 bits, signed) with $80 = horizontal flip
..   the boxes that the flags announce (2 or 3 bytes each; meaning not traced)
```

Text form (`frames.py`): a `pointers` block listing the table in order by record label
(`none` = `$FFFF`), then one `frame LABEL flags=HH` block per record with `tiles`, `piece x y
[hflip] [alt]` and `box HEX` lines. Records are laid out in the order written and the
pointer table is regenerated from the labels, so records can be added, removed or resized.
Bytes that no pointer reaches are kept as `raw HEX` blocks in place (`D3:6433-6434`,
`D3:643E-6538`). One record in `D2` starts two bytes inside the previous one (the previous
record's last word doubles as its start); the text marks it `overlap=2`.

## Map tileset graphics

Loader `C1:F413` / `C1:F456`. A tileset's graphics are assembled from a list of runs:

| Address | Content |
|---|---|
| `CC:E270` | four 3-byte base addresses: `DF:E7E0` (2bpp), `DF:6000` (3bpp), `DC:0000` (4bpp), `DD:0000` (4bpp, 64-byte step; no list uses it) |
| `CC:E27E` | word pointers to the run lists, one per tileset (37 used) |
| `CC:E300-EADA` | run lists; entry = word (bits 13-15 type, bits 0-12 tile index) + byte (count - 1) |

Types 0-3 read 2bpp tiles (16 bytes) and fill the upper planes from flag bits, types 4-5
read 3bpp tiles (24 bytes, format `3`) and fill plane 3, type 6 copies 4bpp tiles from
`DC:0000 + index * 32` (the 13-bit index reaches through banks `DC-DF`), type 7 would read
`DD:0000 + index * 64`.

Because the lists address tiles by index into fixed bases, the tile data is kept as pools
(`bg/...` in `ranges.txt`), cut only where filler or another format interrupts: 4bpp
`DC:7E60-E000`, `DD:0000-FFFF`, `DE:0000-7060`, `DE:7460-FFFF`, `DF:0000-5F40`,
`DF:67A0-7720`, `DF:E520-E720`, `DF:E800-FFFF`; 3bpp `DF:6000-6798`, `DF:7728-E520`; 2bpp
`DF:E7E0-E800`. The lists and bases at `CC:E270-EADA` are not claimed (map structure; left
to the map codec).

Other map-load graphics steps:

- `C1:F5CE` animated tiles: byte table `C8:0400` (per tileset) selects an 8-byte entry at
  `C8:0441`; each entry byte names a `$200`-byte page in bank `DC` (`(b & $3F) * $200 +
  $8000`) from which `$80` bytes go to VRAM `$3600 + n * $40`.
- `C1:F69B`: `C6:6C00`, `$800` bytes 4bpp, to VRAM `$4900` when bit 0 of `$E8` is set.
- `C1:F702` (`Obj_LoadMirroredTiles`): `D1:F5B0`, `$50` bytes = 10 1bpp tiles expanded to VRAM `$6000` (`Gfx_MirroredObjectTiles`, `sprites/D1F5B0`).
- `C1:F767`: `D2:7F00`, `$300` bytes to VRAM `$4000` (not claimed).

## World map (Mode 7)

| Range | Content | Loader |
|---|---|---|
| `C6:0000-2000` | 256 tiles, format `n4` (two pixels per byte) | `C1:F83C` expands to Mode 7 character bytes |
| `C6:7D80-7E00` | 256 nibbles: the high nibble added to every pixel of a tile | `C1:F83C` (not claimed) |
| `C6:2000-3000` | 128 4bpp tiles to VRAM `$4000` | `C1:F96A` |
| `C6:3000-4000` | 128 4bpp tiles to VRAM `$6000` (sprites) | `C1:F8A7`, table `C1:F8DE` |
| `C6:7E00-7FC0` | palette | `C1:F90A` |
| `C6:8000-C7:423D` | byte-run packed 512-byte chunks, pointer words at `C6:8000`, bank bits at `C6:7FC0` | routine copied from `C0:9A60` to `7E:0B00` |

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
| `D2:8400-C600` | 176 icons, 4 tiles of format `3i` each (96 bytes per icon) | `D0:CA6E`, `D0:CA8B`: `icon * 96 + $8400` |
| `D2:D080-D480` | 64 2bpp tiles, expanded to 4bpp | `C0:04E2` |
| `D2:D480-D880` | 64 2bpp tiles used as masks | `C0:1548` |
| `D2:D880-DA40` | 448 bytes of 2bpp tiles | `C0:21BE` |
| `D2:DC00-DFE4` | dialogue font: 83 glyphs, 8x12, one bit per pixel; glyph = `(code - $80) * 12` | `C0:16A4` |

`D2:DFE4-E535` and `D2:FE00-FFFF` look like a second, 12-pixel-wide glyph set; the reader
was not found (not claimed).

## Packed graphics tables

`D0:BC52`: 45 entries of 8 bytes, used by opcodes `$09-$12`, `$1D` and `$1E` of the object
set-up script interpreter (`C2:21BE`; see `docs/formats/object-scripts.md`):

| Offset | Meaning |
|---|---|
| `+0` word | source bank (low byte) |
| `+2` word | source address |
| `+4` word | VRAM word address |
| `+6` word | size in bytes |

The source is either a mask-and-history stream or an LZ blob holding one. 17 LZ blobs and
18 direct streams are reached from the table (several entries share a source or start inside
another entry's stream; `entries=` in `ranges.txt` lists them). `C2:2476` uses three more
lists at `D0:BAC0`, `D0:BADF` and `D0:BB0C`; the last one names the twelve `$400`-byte sets
at `DB:DE3F`. With these, `DA:1000-FFA2` and `DB:0000-F79D` are covered without gaps.

## Title screen

The boot/title program (`docs/handoff/boot.md`) loads three plain LZ blobs of tiles:

| LZ blob | Decompressed | Content |
|---|---|---|
| `C7:C1C0` | 1,024 bytes | 64 2bpp tiles: text font of the title and credits |
| `DC:E800` | 3,072 bytes | 96 4bpp tiles: the title logo |
| `DC:F240` | 8,192 bytes | 512 2bpp tiles, 16 per row: foliage overlay |

They are `lz1` ranges: the PNG is the decompressed content.

## Title picture

`D2:E536-FDFE` (6,344 bytes): the 256x192 picture behind the title, a Huffman-coded
transform picture decoded by the title program (task entry `7E:968D` in the decompressed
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
word read ends at `D2:FDFE` with 14 unused bits and no pending run. Tree builder `7E:A090`,
bit reader `7E:A14E`.

### Symbols and values

A symbol `$80 + k` stands for `k + 1` zero values; any other symbol is a signed 7-bit value
(`7E:A1A7`). Runs carry over block and section boundaries.

1. Palette: three passes (red, green, blue) of 232 values; each value is a delta to the
   previous one of the pass, 8-bit wrap; the results are 5-bit components (`7E:837E`,
   `7E:83AD`). The colours are sorted so that the deltas are small.
2. Picture: 12 rows of 16 macroblocks, bottom row first. A macroblock is four luminance
   blocks (top left, bottom left, bottom right, top right) and two colour blocks covering
   the whole macroblock at half resolution. A block is 64 values in zig-zag order
   (`7E:995C`); the first value is a delta to the first value of the previous block of the
   same component (only the low byte is used).

### Reconstruction

- Dequantisation (`7E:9AA4`): each value times the table byte of its position, using the
  PPU multiplier. The 64-byte table is not in the stream: it is copied by `7E:991C` from
  `7E:5FCA` (offset `$FCA` of the decompressed boot data blob `C7:B480`) to `00:1D00`.
- Transform (`7E:9AD4`): an 8x8 Walsh-Hadamard transform in sequency order - additions and
  subtractions only, no cosine table - applied to columns, then rows, the second pass with
  `+4` and an arithmetic shift right by 3. Sign rows: `++++++++ ++++---- ++----++ ++--++--
  +--++--+ +--+-++- +-+--+-+ +-+-+-+-`.
- Colour (`7E:9DF5`): from colour blocks C1 (fifth) and C2 (sixth): red offset `C2 / 2`,
  green offset `-(C2 / 4 + C1 / 8)`, blue offset `C1 / 2`.
- Pixels (`7E:9E3D`): component = luminance / 4 + offset, as 6-bit values; if a component
  leaves 0..63 the three are pulled back together; then halved to 5 bits.
- Palette mapping (`7E:87C9`): the 5-bit components index a nearest-colour table at
  `7F:8000` (built by `7E:8621` by growing regions around the 232 palette colours); the
  resulting palette indices are turned into 8bpp tiles (`7E:9D1E`) and queued for VRAM.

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
| Weapon tiles `D4:0000-2FD0` | 1 | 12,240 | 3bpp row-interleaved | `D0:2AA0` records, `C1:8654` |
| More 3bpp tiles `D4:4D28-BFFF`, `D1:F118-F5AF`, `D0:DF00-FFCF` (data3) | 3 | 39,032 | 3bpp row-interleaved | `D4:C000` tile bases; `C1:85FF`; `Spell_LoadCasterTiles` `C1:860A` (`D0:DF00 + spell * 48`) |
| Mode 7 scene `C6:6700-6BFF`, colours `C6:75D0-75FF` (data3) | 4 | 1,328 | 4bpp, n4, colours | `Mode7Scene_LoadGraphics` `C6:438F` |
| Ring menu icon colours `D2:C900-D07F` (data3) | 1 | 1,920 | 192 x 5 colours | `RingMenu_CopyIconColour` `D0:CBA2` |
| Map tile pools `DC:7E60-DF:FFFF` | 11 | 220,176 | 4bpp, 3bpp, 2bpp | run lists `CC:E300`, bases `CC:E270` |
| World map tiles and `C6:6C00` | 4 | 18,432 | Mode 7 nibble form, 4bpp | `C1:F83C`, `C1:F8A7`, `C1:F96A`, `C1:F69B` |
| Icons, window tiles, font | 5 | 20,388 | 3bpp row-interleaved, 2bpp, 1bpp 8x12 | `D0:CA6E`, `C0:04E2`, `C0:1548`, `C0:21BE`, `C0:16A4` |
| Palettes | 7 | 30,982 | colour words | `C1:F62D`, `C1:F90A`, `C0:2010`, `C1:D90D`, `C1:859B` |
| Mirrored object tiles `D1:F5B0` | 1 | 80 | 1bpp | `C1:F702` |
| Mask-and-history streams `DA:1000-FFA2`, `DB:0000-F79D` | 30 | 87,054 | packed 4bpp / Mode 7 | `D0:BC52`, `D0:BB0C` |
| Sprite frame tables `D2:0000-7D0C`, `D3:0000-6668` | 2 | 58,228 | pointer table + records | type records, `C0:F645` |
| Title picture stream `D2:E536-FDFE` | 1 | 6,344 | Huffman + Walsh transform | title task `7E:968D` |
| **Total claimed** | **185** | **809,316** | | |
| Second stage of LZ blobs (`lz2`) | 17 | (39,027 in `lz.txt`) | LZ + mask-and-history 4bpp | `D0:BC52` |
| Tiles in plain LZ blobs (`lz1`) | 3 | (4,382 in `lz.txt`) | LZ + 2bpp / 4bpp | title program |

## Not identified

Ranges this codec looked at and does not claim. "Reader" is the routine known to use the
data, where one was found.

| Range | Bytes | Observation |
|---|---|---|
| `C6:4840-66FF` | ~7,900 | no reader found (zero runs between blocks). Claimed since (data3): sine table `C6:46EA` and gradient `C6:4780` (misc codec, `tables.md`), scene sprite tiles `C6:6700-69FF` and mode 7 tiles `C6:6A00-6BFF` (above) |
| `C6:7400-75AF`, `C6:75D0-7DFF` | 2,528 | tables next to the world map data; `C6:7D80` = per-tile high nibbles (128 bytes) |
| `C6:7FC0-C7:423D` | ~49,800 | world tile map chunks, byte-run packed (see [World map](#world-map-mode-7)); map codec |
| `C7:FA22-FFFF` | 1,502 | high-entropy bytes, `$FF` run, small tables (`C7:FBA0`/`FBB8` strip and sprite positions of the mode 7 scene, `Mode7Scene_BuildSprites`); not decoded. (`C7:C4F5-FA21` = set-up object sprite frames, setup codec, [setup-sprites.md](setup-sprites.md)) |
| `CA:B57A-BDFF`, `CA:BE58-FF6F` | | now claimed (data3): set-up object sprite frames, reader `SetupObj_BuildFrame` `C2:1C37` (coverage reads them); a frame is a count byte, a flags byte, 4-byte pieces, then optional box words (not a 16-bit count). `CA:B57C-BDFF` repeats parts of `CA:BE58` and is referenced by no script. Setup codec, [setup-sprites.md](setup-sprites.md) |
| `CC:E270-EADA` | 2,154 | tileset graphics bases and run lists ([Map tileset graphics](#map-tileset-graphics)); map codec |
| `D0:1000-4ED2` | 16,083 | holds 12-byte records per object type from `D0:1000` (`C0:EA5C`) and the 64-byte weapon records at `D0:2AA0` (`C1:8654`); extents not measured |
| `D0:BAC0-BDBA` | 762 | lists of `C2:2476` and the 45 entries at `D0:BC52` |
| `D1:F101-F117` | 23 | the rest of tile 0 of the 50 row-interleaved 3bpp tiles at `D1:F100` (expanded by `C1:C5D1`/`C731`/`C8A9`, base `D1:F100` loaded at `C1:85FF`); its first byte is the last byte of the anim range. Tiles 1-49 `D1:F118-F5AF` are claimed above (data3) |
| `D2:7D0C-7DFF` | 244 | more frame records, reached by no pointer of the `D2` table |
| `D2:7E00-83FF` | 1,536 | colour tables `7E00/7E28/7E30/7E70`, `$300` bytes of tiles at `7F00` (`C1:F767`); rest not traced |
| `D2:C600-D07F` | 2,688 | follows the icons; not traced |
| `D2:DFE4-E535`, `D2:FDFE-FFFF` | 1,876 | looks like 12-pixel-wide glyphs; reader not found |
| `D3:EA04-FFFF` | | code of the same kind as the blocks below. (`D3:6668-E9FF` = effect piece lists, `D0:C0E6-C7FF` caster piece lists, `D4:3000-4D1B` and `D4:C000-FDB5` weapon piece lists: anim codec, `docs/formats/animation-scripts.md`) |
| `D4:4D1C-4D27` | 12 | the end of weapon tile `$336`, whose start overlaps the piece tables (anim codec). `D4:4D28-BFFF` = weapon tiles `$337-$7FF` on the `D4:0000` grid (tile bases `$0336-$067A` of `D4:C000`), claimed above (data3) |
| `D8:FB80-FFCC`, `D9:7DE0-7FCF`, `DB:F79D-FFFF`, `DC:E000-E7FF`, `DC:F7FA-FFFF` | ~7,000 | tables followed by code at the ends of these banks (`D9:FC00`, `DB:F936`, `DC:F92B` are code that calls the `JSL` entries at `C1:2E78-2ED1`); the tables were not traced |
| `DC:F02F-F23F` | 529 | dense data between two title LZ blobs; not traced |
| filler | ~6,000 | `$FF`/`$00` runs between tile pools: `D8:7600-77DF`, `D8:7D22-7FFF`, `DA:0D60-0FFF`, `DC:0140-01BF`, `DC:0540-08FF`, `DC:3120-357F`, `DC:7CC0-7E5F`, `DE:7060-745F`, `DF:5F40-5FFF`, `DF:E720-E7DF` |

Banks `C8`, `CB`, `CC:0000-93AF`, `CD`, `CE`, `CF` were not examined by this codec beyond the
tables named above (maps and events).
