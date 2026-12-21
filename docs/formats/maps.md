# Map data

Everything a map is made of, as the loader in this ROM reads it. All addresses are for the
USA ROM. Tools: `tools/formats/maps/` (`cli.py extract|build|verify|selftest|render|manifest`);
editable source: `assets/maps/` (gitignored); manifest: `db/assets/maps.txt`.

Contents: [Overview](#overview) · [Load sequence](#load-sequence) ·
[Object block: map header and entities](#object-block-map-header-and-entities) ·
[Frames: how the two layers are assembled](#frames-how-the-two-layers-are-assembled) ·
[Pieces: compressed tile rectangles](#pieces-compressed-tile-rectangles) ·
[Tilesets: metatiles and tile properties](#tilesets-metatiles-and-tile-properties) ·
[Triggers, doors and spots](#triggers-doors-and-spots) ·
[Small tables](#small-tables) · [World map](#world-map) ·
[Editable form](#editable-form) · [ROM ranges](#rom-ranges) · [How it was checked](#how-it-was-checked)

## Overview

There are 512 map numbers. A map is not stored as one block; it is put together at load
time from five independent tables, all indexed by the map number in `$DC`:

| What | Pointer table | Data | Reader |
|---|---|---|---|
| object block: 8-byte header + 8-byte entity records | `C8:7000` (words) | `C8:9000-E067` | `Map_LoadHeader`, `Entity_LoadList` |
| frames: which pieces make up layer 1 and layer 2 | `C8:5000` (words) | `C8:5402-6FAC`, `C8:7408-88F6` | `Map_LoadFrames` |
| triggers: what stepping on a trigger tile does | `C8:4000` (words) | `C8:4400-4F7D`, `C8:8A00-8FBD` | `Field_UpdateMapChange`, `Trigger_SetupForMap` |
| pieces: compressed rectangles of metatile numbers | `CD:0000` | `CD:0804-CF:FCFD`, `CC:0C00-92F0`, `CC:F000-FBA1` | `Map_DrawPiece` |
| tilesets: metatile definitions and tile properties | `CB:4000` (3 bytes) | `CB:0000-CC:08E2`, `C8:F000-FED5` | `Tileset_Load` |

All pointer words are addresses inside bank `C8` (the piece table has its own bank rule).
A layer is a grid of 8-bit metatile numbers in bank `7F`, 128 cells per row: layer 1 at
`7F:0000`, layer 2 at `7F:4000`. Metatiles are 16x16 pixels (four 8x8 BG tiles).

The data was clearly appended to during development: three of the tables have a second
data area that was added behind the first when it filled up (frames, triggers, tileset
data), the piece table has two extra areas in bank `CC`, and several areas end in a few
dozen bytes of stale data that nothing refers to. The rebuild keeps those bytes.

## Load sequence

`Map_Load` loads map `$DC` (the code runs in the mirror bank, `$00:BC0B`):

| Call | Does |
|---|---|
| `Map_InstallInterruptVectors` | installs two `JML` stubs at `$0100` / `$0104` |
| `Map_LoadHeader` | reads the map header: tile graphics, palettes, tileset, display index, NPC palettes; stores the entity list address and count |
| `Map_BuildLayers` | `Map_LoadFrames` assembles the layers from frames, `Map_NumberTriggerTiles` renumbers trigger tiles, then sets the camera from the door target and draws the first screen |
| `Map_ApplyDisplaySettingsFar` | applies the display setting record (PPU registers, backdrop colour) |
| `Map_SetBgRegistersFar` | BG mode and tilemap addresses |
| `Map_ApplyScrollPresetFar` | layer scroll preset |
| `Party_InitForMap`, `Entity_LoadList`, `Hud_RebuildFar`, `Oam_Clear` | object system reset, entity spawn, sprite set-up |

After the load, `Trigger_SetupForMap` (called from the field loop) sets the trigger tile threshold
`$4D` and runs the map's entry trigger if the header asks for one.

## Object block: map header and entities

`Map_LoadHeader`: `ptr = word at C8:7000 + 2 * map`, block at `C8:ptr`. The block is the 8-byte
header followed by 8-byte entity records; the entity count is
`(next map's pointer - ptr - 8) / 8` (stored in `entityListCount`, the list address in
`entityListPointer`). The table has 512 entries and then four words `$FFFF`.

A map whose pointer equals the next map's pointer has no block of its own: the loader
reads the next map's header, and the count comes out as `$1FFF` (the shifts are unsigned), a
value on which `Entity_LoadList` hangs (it loops for ever on 49 or more). 118 map numbers are
like that, including the last four, which point at the end of the data.

### Header

| Byte | Bits | Field in `assets/maps` | Meaning (reader) |
|---|---|---|---|
| 0 | 0-5 | `tile_graphics` | which 8x8 tile graphics list to load (`TileGfx_LoadList`, table `CC:E27E`) |
| 0 | 6 | `b0_bit6` | enables a second tile animation: index into the word table `C8:0600` (`TileAnim2_Setup`) |
| 0 | 7 | `animated_tiles` | enables tile animation: index into `C8:0400` (`TileAnim_Setup`; sets `$90`) |
| 1 | 0-6 | `palette_set` | BG palette set: 7 palettes of 15 colours at `CC:8000 + 210 * n` (`Map_LoadBgPalettes`); the sets that exist are 24-119 |
| 1 | 7 | `palette_animation` | enables palette animation, index tables at `C8:0802` (`PaletteAnim_Setup`) |
| 2 | 0-5 | `tileset` | metatile set (`Tileset_Load`) |
| 2 | 6 | `layer1_second_set` | layer 1 uses the second 192 metatiles of the tileset |
| 2 | 7 | `layer2_second_set` | layer 2 uses the second 192 metatiles |
| 3 | 0-1 | `shared_trigger_tiles` | n = how many of the ordinary tiles `$C0-n..$BF` are trigger tiles (see Triggers) |
| 3 | 2 | `entry_trigger` | the first trigger word runs when the map is entered (`Trigger_SetupForMap`) |
| 3 | 3, 4-7 | `b3_bit3`, `b3_high` | stored with the rest in `$B8`: bits 6-7 go to `dialogueBgMode` (`Event_OpText`), either of them set gives the HUD frame attribute `$24` (`Hud_DrawFrame`), and bits 3-7 all set switch the map to BG mode 7 (`Map_SetBgRegisters`) |
| 4 | 0-4 | `scroll_preset` | layer scroll preset, record at `C8:0000 + 4 * n` (`Map_ApplyScrollPreset`) |
| 4 | 5 | `remember_entry_door` | on entering such a map from one without the bit, the door number is kept in `$0108`; on leaving it is cleared (`Map_SetHeaderByte4`) |
| 4 | 6, 7 | `b4_bit6`, `b4_bit7` | kept in `$011F`: item 6 / item 7 may be used from the ring menu only on a map with bit 6 / bit 7 set (`RingMenu_UseFieldItem`) |
| 5 | 0-5 | `display_settings` | record at `C8:0100 + 9 * n` (`Map_ApplyDisplaySettings`) |
| 5 | 6-7 | `b5_high` | value 1 sets `$99 = 8` (`Map_LoadHeader`) |
| 6 | | `b6` | stored in `$94`; always 0 in this ROM |
| 7 | | `npc_palette_set` | NPC palette set at `C8:2E00 + 4 * (n & $7F)`; `$FF` sets bit 7 of `$ED` (see below) |

Byte 7 detail (`Map_LoadNpcPalettes`): `$ED` bit 7 = (byte 7 == `$FF`). The four bytes of the NPC
palette set are sprite palette numbers; palette `p` is 30 bytes at `C8:1000 + 30 * p` and is
copied to CGRAM shadow `$0700 + $82`, `+$A2`, `+$C2`, `+$E2` and to `spritePaletteCopy +` the same
offsets (`Map_CopySpritePalette`). With `$ED` bit 7 set (byte 7 = `$FF`, 275 of the 394 headers) the
entity spawner `Entity_SpawnInitial` fills three object slots instead of nine, and entity byte 4 bits
4-5 are not used as a palette slot (`Entity_TrySpawn`). Public documentation describes `$FF` as
"weapons allowed", that is a map with enemies rather than townspeople; that fits these two
effects, but nothing else about it was traced.

### Entity record

`Entity_LoadList` copies up to 48 records to `entityTable + 8 + 16 * i`; `Entity_TrySpawn` decides per entity
whether to spawn it and fills the object slot.

| Byte | Bits | Field | Meaning |
|---|---|---|---|
| 0 | | `flag` | number of an event flag byte, `eventFlags + n` |
| 1 | 4-7, 0-3 | `min`, `max` | the entity exists while `min <= flag value <= max` (`Entity_CheckFlagCondition`) |
| 2 | 0-6 | `x` | position in metatiles |
| 2 | 7 | `spawn_offscreen` | spawn whenever the flag test passes; without it the entity is spawned only while its position is inside the window the caller passes in `$04/$05` (origin; `$06/$07` for layer 2 entities) and `$08/$09` (size), with wrap at the layer size (`Entity_IsInWindow`) |
| 3 | 0-6 | `y` | |
| 3 | 7 | `y_bit7` | copied to bit 7 of the object's `+$44` (`entityFlags`); with it set the object's AI is not run (`Actor_RunAiIfIdle`) |
| 4 | 0-2 | `variant` | values 0-3 set sprite priority 2 and call `Actor_ReadGroundTileFar`; 4-7 put the low two bits into object `+$8B` bits 4-5 (`Entity_SetSpritePriority`) |
| 4 | 3 | `on_layer2` | the object moves with layer 2 (the window test uses layer 2's camera, object `+$0B` bit 7) |
| 4 | 4-5 | `palette_slot` | which of the four NPC palettes (object `+$8B` bits 1-2), only when `$ED` bit 7 is clear |
| 4 | 6-7 | `facing` | initial value of object `+$10`: 0, 1, 2 -> `$82`, 3 -> 2 |
| 5 | | `type` | object type (`Ai_TypeTable` record, `Object_LoadTypeRecord`); types `$57-$7F` are not placed as objects but handed to `Setup_RunMapObjectsFar` with a position |
| 6-7 | 0-11 | `action` | what interacting with it does: same 12-bit id as a trigger word (`Field_TryTalk`, `Spell_HandleOrbOrManaMagic`) |
| 6-7 | 12-15 | `interaction` | how it is interacted with (tested as byte 7 `& $70` in `Field_TryTalk`, `Party_TestObjectContact`) |

## Frames: how the two layers are assembled

`Map_LoadFrames`: the frame list of a map runs from `C8:[C8:5000 + 2 * map]` to the next map's
pointer (entry 512 of the table is `$FFFF`). A frame is 5 bytes, optionally preceded by a
one-byte layer marker:

```
[$FE | $FF]                     optional marker: this frame starts layer 1 / layer 2
+0  flag number                 event flag byte eventFlags + n (so never $FE or $FF)
+1  min << 4 | max              the frame is used while min <= flag value <= max
+2  piece number, low 8 bits
+3  x << 1 | piece bit 8
+4  y << 1 | piece bit 9
```

A used frame draws its piece into the current layer at cell `(x, y)` (`7F:y * 128 + x`,
plus `$4000` for layer 2). The marked frame of a layer also defines the layer: its `(x, y)`
is the layer's origin in the buffer (`$C8` / `$CA`) and the size of the first piece drawn
into the layer is the layer's size (`$9C/$9D` and `$C0/$C2` for layer 1, `$A0/$A1` and
`$C4/$C6` for layer 2; `$B9` is non-zero when there is a layer 2). The usual shape of a
list is therefore: `$FE`, one frame with the full layer 1, patches for layer 1 that depend
on flags (opened doors, removed rocks, ...), `$FF`, the full layer 2, its patches.

Quirks:

- The loop tests the end after the frame (`Map_LoadFrames`), so a map with an empty list draws
  one frame of whatever follows.
- Map `$13D` starts with a frame without a marker.
- The first data area ends with a list that belongs to no map (`C8:6FAD-6FFF`), the
  second with `C8:88F7-89FF`: both are stale copies of earlier lists.

After the frames, `Map_NumberTriggerTiles` scans both layers: every cell whose metatile has bit 15 set in
its first property word is replaced by a new tile number `$C0 + k` (k counts up per layer in
scan order) and that tile's properties and metatile are copied to slot `$C0 + k` of the
tables (`Map_AddTriggerTileLayer1` for layer 1, `Map_AddTriggerTileLayer2` for layer 2). This gives every such tile on the
map its own number, which is what the trigger lookup uses.

`Map_RefreshLayersFar` (called from `Event_OpRebuildMap` and `Event_OpDrawMapPiece`) re-runs the frames of the current map
(carry set) or draws one piece (carry clear) while the map is shown, and then redraws the
screen (`Map_DrawScreen`).

## Pieces: compressed tile rectangles

`Map_DrawPiece`, piece number 1..`$3FF` (10 bits):

```
CD:0000   word: first piece number whose data is in bank CE
CD:0002   word: first piece number whose data is in bank CF
CD:0004   word: first piece number whose data is in bank CC
CD:0004 + 2n   word: address of piece n ($FFFF = no such piece)
```

The third bank word and the address of piece 0 are the same word. Pieces 1-`$2FF` are one
continuous stream from `CD:0804` through `CE` into `CF`; `$300-$376` are at `CC:0C00` (`MapPieces_Data_CC`);
`$37F-$387` at `CC:F000`. A table entry that holds the address of the following entry has no
data (74 entries); 128 entries are `$FFFF`. 821 pieces hold data.

### Piece layout

```
+0  (width - 1) << 1 | f0        width 1..128
+1  (height - 1) << 1 | f1       height 1..128
if f0 or f1:  stamp definitions, each:
      size byte  (height - 1) << 4 | (width - 1)
      token stream of the stamp (no $F8-$FF tokens)
      one byte >= $F8: $FF after the last definition, otherwise another follows
token stream of the piece: width * height cells, row by row
```

Tokens (decoder `Map_DecodePieceTokens`); "cell" counts in row order, and "the row above" is 128 cells
back in the layer buffer:

| Byte | Operand | Cells | Meaning |
|---|---|---|---|
| `$00-$BF` | | 1 | this metatile number |
| `$C0-$DF` | | `(b & 7) + 1` | repeat the cell `((b >> 3) & 3) + 1` back |
| `$E0` | `n` | `(n & $7F) + 1` | copy from the row above (`n < $80`) or from two rows above |
| `$E1-$E7` | | `(b & 7) + 1` | copy from the row above |
| `$E8-$EF` | `n` | `(n & $7F) + 1` | copy from `((b & 7) << 1 | n >> 7) + 1` cells back (1..16) |
| `$F0` | `n` | `(n & $7F) + 1` | counting run: previous cell + 1 each time (`n < $80`) or - 1 |
| `$F1-$F7` | | `(b & 7) + 1` | counting run + 1 |
| `$F8-$FF` | | 1 | place stamp `b & 7` with its top-left corner on this cell |

The stamp tokens are the codes public documentation lists as unknown. A stamp is a small
rectangle (up to 16x16) that the piece draws several times: a house, a tree, a pillar.
The placement cell itself is skipped by the main stream (it keeps whatever is in the
buffer) and remembered in a list at `stampPlacements`; the stamp table is `stampTable` (size byte
and 24-bit address of each definition). When the main stream is done the placements are
drawn in order, each by decoding the stamp's stream at that position. Cells under a stamp
are ordinary cells of the main stream that the stamp then overwrites.

Details that matter for exactness:

- The routine keeps a column `x` and a row address. "d cells back" reads column `x - d`
  of the current row, or, if that is negative, column `x - d + width` of the row above.
  That equals "d cells back in stream order" only while `d <= width`: the routine wraps
  one row at most. The row-above copies read the buffer row above, so in the first row of
  a piece they would read whatever the layer holds above the piece; no piece in the ROM
  does that.
- A stamp stream is decoded by the same code with the stamp's own width. The original
  tool, however, compressed stamp streams with the width of the *piece* as the limit for
  `d` and as the distance of the row-above copies (see below). For all stamps but one the
  result still decodes as intended. Piece `$025` has a 2x8 stamp whose stream holds a copy
  from 10 cells back; on the console that reads cells outside the stamp, so four cells of
  that stamp depend on what the map has there (it is drawn in maps `$8B`, `$8E`, `$8F`).
  The editable form shows the stamp as the tool meant it and marks the piece
  `console_differs`; `build` refuses any other piece whose console decode differs from
  what is drawn.
- A stamp may hang over the right or bottom edge of its piece (piece `$383`).

### The compressor

The original tool's choices were recovered from the data (the method of
`docs/formats/lz.md`: decode everything, then find the rule set that reproduces every
token). The result reproduces all 821 pieces byte for byte:

At each cell, in this order of preference, compute how many cells each token could cover:

1. repeat from 1, 2, 3, 4 cells back (at most 8 cells)
2. counting run + 1, then counting run - 1 (at most 128)
3. row above, then two rows above (at most 128)
4. copy from 1..16 cells back, but never further than the piece is wide (at most 128)

Take the longest; the first in the list wins a tie. A token must cover at least 2 cells,
otherwise the cell is a literal. Two more rules: if the winner is the long copy (4) or the
counting run - 1 and it covers exactly 2 cells, two literals are written instead (same
size, and the tool evidently did not bother); the row-above copy and the counting run + 1
use their one-byte forms up to 8 cells. A stamp placement cell never matches anything and
is never covered by a token. Stamp streams use the same rules with the *piece* width as
row length and as the limit in (4).

`tilecodec.build_piece` implements this. The encoder keeps a piece's original bytes
(`original_stream` in the JSON) only if the rules do not reproduce them; in this ROM that
never happens (0 of 821).

## Tilesets: metatiles and tile properties

`Tileset_Load` (header byte 2 in `$1C`). A tileset is two sets of 192 metatiles; metatile
numbers `$C0-$FF` are the per-map copies made by `Map_NumberTriggerTiles`.

```
CB:0000   256 property records, 4 bytes (two words); 126 are used, the rest is $FF
CB:0400   tileset t, set s: 192 bytes at CB:0400 + 384 * t + 192 * s, the property record
          number of each metatile (32 tilesets)
CB:4000   33 pointers of 3 bytes: file offset of the compressed metatiles of tileset t
          (the loader ORs $C0 into the bank byte)
CB:4080   compressed data of tilesets 0-28, running on into bank CC up to CC:08E2
C8:F000   compressed data of tilesets 30 and 31
```

Pointer 29 is the end of the first data area and pointer 32 the end of the second, so
tileset 29 has property numbers but no metatiles. `CC:08E3-08FF` holds 29 stale bytes.

`Tileset_ExpandProperties` expands the property numbers into 4-byte records in `layer1TileProps` and
`layer2TileProps`. `Tileset_UnpackMetatiles` unpacks the metatiles to `layer1Metatiles` and `layer2Metatiles`
(layer 2), 8 bytes per metatile. Header bits 6 and 7 choose the set per layer; with both
clear both layers get the first set and the second is not even unpacked.

A metatile is four BG tilemap words in the order top-left, top-right, bottom-left,
bottom-right (`Map_BuildRowLayer2` copies words 0, 1 to the upper tilemap row and 2, 3 to the lower).

Property record: bit 15 of the first word marks a trigger tile (see `Map_NumberTriggerTiles` above).
`Actor_ReadGroundTile` ORs bits 0-1 of byte 0 into the actor's `layerFlags` and keeps byte 1 & 7 as
`groundAttr` (sprite priority, `Sprite_ParseFrame`). The other bits (collision, ...) are not described here.

### Metatile compression

One stream per tileset: 2 x 192 x 4 = 1,536 words. It is a bit stream, most significant
bit first; each code changes a running 16-bit value (initially 0), which is then emitted:

| Code | Effect |
|---|---|
| `00` | no change |
| `01` | low byte + 1 (no carry into the high byte) |
| `10` | low byte - 1 |
| `1100 nnnnnn` | value + n (0..63) |
| `1101 nnnnnn` | value - (64 - n) |
| `1110 0ppp nnnnnn` | bits 10-12 (palette) = ppp, then value + n (n < 32) or value - (64 - n) |
| `1110 1fff nnnnnn` | bits 13-15 (priority, flips) = fff, then the same |
| `1111` + 16 bits | value = those bits |

The original tool took the first code in this order that can produce the next value at
the smallest size; `tileset.encode` does the same and reproduces all 31 streams.

## Triggers, doors and spots

A trigger word is 16 bits; the low 12 bits go to `Event_TriggerFar` / `Event_Trigger`:

| Id | Means |
|---|---|
| `$000-$7FF` | run event script n (tables of `tools/formats/event`) |
| `$800-$BFF` | door: record `C8:3000 + 4 * (id & $3FF)` |
| `$C00-$CFF` | spot: 2-byte record `C6:7A80 + 2 * (id & $FF)`: x, y, stored times 16 in `$FA` / `$FC`; then `$E8 = 4` and `Camera_SaveState`. Skipped while bit 7 of `$FF` (`mapChangeState`) is set |
| `$D00-$D7F` | spot 2: 4-byte record `C6:7C80 + 4 * (id & $7F)`: x, y as above, a word stored in `$0110`; then `Field_RequestWorldMapLanding` (which sets `$FF = $81`). Skipped under the same condition |
| `$D80-$FFF` | nothing |

The same ids are used by entity records (bytes 6-7) and by the event VM's trigger call.
In this ROM the map trigger lists hold only events and doors, and entities only events.

Trigger list of a map: words at `C8:[C8:4000 + 2 * map]`. The list has no length; the
editable form gives a map the words up to the next map's pointer. Lookup (`Field_UpdateMapChange`): the
tile number under a party member, as renumbered by `Map_NumberTriggerTiles`, is compared with
`$4D = $C0 - shared_trigger_tiles`; from there up, word index =
`tile - $4D + (1 if entry_trigger)`. So the list is: the entry trigger if the header has
one, then one word for each shared trigger tile (`$BD-$BF`, as many as the header says),
then one word per trigger tile on the map in the order `Map_NumberTriggerTiles` numbers them (layer 1 row
by row). Maps with an empty list whose header asks for words read the next map's.

Door record (`Event_Trigger`):

| Byte | Bits | Field | Meaning |
|---|---|---|---|
| 0, 1 bit 0 | | `map` | target map (9 bits) -> `$DC` |
| 1 | 1-7 | `x` | target cell -> `$DE` |
| 2 | 1-7 | `y` | target cell -> `$DF` |
| 2 | 0 | `on_layer2` | shifted into bit 7 of `$BF` (`Map_BuildLayers`) |
| 3 | 0-4 | `transition` | -> `$E0`; 1-4 walk in a direction, `$1E` and 0 are special (`Door_StartTransition`) |
| 3 | 5-6 | `facing` | used when bit 7 is set (`Party_InitCharacter`) |
| 3 | 7 | `set_facing` | |

All 1,024 door records are in use.

## Small tables

| Range | Records | Reader | File |
|---|---|---|---|
| `C8:0000` | 32 x 4: layer scroll preset: byte 0 = four 2-bit modes (`$0A80`, `$0A90`, `$0AA0`, `$0AB0`), byte 1 = layer 1 x / y speed nibbles, byte 2 = layer 2, byte 3 = special mode nibbles; 20 used | `Map_ApplyScrollPreset` | `scroll_presets.json` |
| `C8:0100` | 64 x 9: `MOSAIC`, `TM`, `TS`, `CGADSUB`, three bytes for `$24-$26`, backdrop colour (word, to `$0600`); 25 used | `Map_ApplyDisplaySettings` | `display_settings.json` |
| `C8:2E00` | 128 x 4 sprite palette numbers; 78 used | `Map_LoadNpcPalettes` | `npc_palette_sets.json` |
| `CC:E270` | four 3-byte pool addresses, `$FFFF`, 65 list pointers (`CC:E27E`), run lists from `CC:E300`: run = word (bits 13-15 type, 0-12 tile index) + byte (count - 1); lists 0-36 hold data | `TileGfx_LoadList`, `TileGfx_LoadRun` | `tile_graphics.json` |
| `C6:7A80` | 256 x 2 | `Event_Trigger` | `world_spots.json` |
| `C6:7C80` | 48 x 4 here (the code allows 128). Records 48-63 (`C6:7D40-7D7F`) are in use too: the coverage logs show `Event_Trigger` reading record 62 (id `$D3E`); they are claimed by the misc codec as `Map_SpotsD00Tail` (kept apart so existing `world_spots.json` files stay valid). `C6:7D80` is the world tile nibble table | `Event_Trigger` | `world_spots.json` |

The tile data the run lists refer to, and the meaning of the run types, are in
`docs/formats/graphics.md` ("Map tileset graphics").

**Runs that reach past `DF:FFFF`.** Five type 6 (4bpp, `DC:0000 + index * 32`) runs end beyond
the last tile of bank DF:

| Run | List | First index | Tiles | Source | Bytes past `DF:FFFF` |
|---|---|---|---|---|---|
| `CC:E40E` | 3 | `$1FE6` | 112 | `DF:FCC0` | `$AC0` |
| `CC:E4CE` | 7 | `$1FFF` | 2 | `DF:FFE0` | `$20` |
| `CC:E6DB` | 15 | `$1FFB` | 79 | `DF:FF60` | `$940` |
| `CC:E6F9` | 16 | `$1FFF` | 2 | `DF:FFE0` | `$20` |
| `CC:E705` | 16 | `$1FF6` | 32 | `DF:FEC0` | `$2C0` |

What the code reads there: `TileGfx_LoadRun` (C1:F4D8-F505) sees that the DMA would carry out of
the bank (`A1T7L + DAS7L` sets the carry) and splits it. The first DMA runs to `DF:FFFF`; the DMA
leaves `A1T7` at `$0000`, the routine increments `A1B7` and starts the rest, so the rest is read
from `E0:0000` on, the next bank, not from `DF:0000` (no bank wrap). This cartridge is HiROM with
2 MB, so bank `E0` decodes to the same ROM bytes as `C0` (ROM offset 0, the cartridge does not
use address line 21): the rest of each run is the first `$20`-`$AC0` bytes of bank C0
(`system/far_calls_c0.s`, `text/dialogue.s`, `text/sprite_window.s` and the start of
`text/window_anim.s`), code read as 4bpp tiles. Consequences:

- The tiles a map loads there come from code bytes; an edit of that code, or a shifted build
  that moves it (the rotate build does), changes them. Whether any map shows those VRAM tiles
  was not checked.
- An editor or port that wants the same picture must take those bytes from `C0:0000`, not from a
  next tile pool: there is no tile data after `DF:FFFF`.

## World map

The overworld seen from the air is one grid of 512 x 512 tile numbers for Mode 7,
unpacked a row at a time (`WorldMap_UnpackRow`, A = row; 512 bytes go to `7F:(row & $7F) << 9`
through `WMDATA`). The unpacker itself is the 49 bytes at `WorldMap_RowUnpacker`, which run from RAM
at `$0B00` so that the routine can patch the source address into its two `lda abs,y`.

```
C6:7FC0   512 bits (LSB first): row starts in bank C7 instead of C6
C6:8000   512 words: address of the row
C6:8400   rows, continuous through C6 into C7 (to C7:423D); a row may straddle the banks
```

Row packing: a byte below `$C0` is a tile; a byte `$C0-$FF` repeats the next byte
`(b & $3F) + 1` times. The original packer used a run token for 3 or more equal tiles (at
most 64 per token) and gave a row that equals an earlier row that row's address (492
distinct rows). `worldmap.encode_row` with that rule reproduces the data. `C7:423E-4284`
is one stale packed row.

## Editable form

`python tools/formats/maps/cli.py extract` writes:

```
assets/maps/
  maps/NNN.json            one per map (NNN = map number, hex)
  pieces/NNN.json          one per piece; index.txt says which numbers are pieces / empty / none
  tilesets/NN.json         one per tileset (decimal); properties.json
  doors.json  display_settings.json  scroll_presets.json  npc_palette_sets.json
  tile_graphics.json  world_spots.json
  world/tilemap.txt        512 lines of 512 hex tile numbers
  layout.json              which map / tileset starts each second data area
  raw/*.bin, pieces/tail_*.bin, tilesets/tail_*.bin    stale bytes behind the data
```

A map file:

```
{
 "map": "$NNN",
 "header": { ...the fields of the header table... },     null = uses the next map's block
 "entities": [ {"type": "$TT", "x": .., "y": .., "flag": "$FF", "min": .., "max": .., ...,
                "action": "event $NNN", "interaction": ..}, ... ],
 "triggers": [ "event $NNN", "door $NNN", ... ],
 "frames": [ {"layer": 1, "piece": "$NNN", "x": .., "y": .., "flag": "$FF", "min": .., "max": ..}, ... ]
}
```

`layer` is 1 or 2 for a frame with a marker and 0 for a frame that continues the current
layer. Actions are `event $NNN`, `door $NNN`, `spot $NN`, `spot2 $NN` or `raw $NNNN`.
Events are referred to by the ids the event codec uses, maps and pieces by number.

A piece file has `width`, `height`, `rows` (hex metatile numbers; `S0`-`S7` = a stamp is
placed here) and `stamps` (each with its own `width`, `height`, `rows`). The cell under an
`S` marker is skipped by the game; whatever the cells under the rest of the stamp hold is
overwritten.

Pointer tables, bank words, the row bank bits and the list ends are not stored anywhere;
`build` regenerates them. Lists are written in map order; an area that grows eats into
the stale bytes behind it and then fails with a message when the ROM range is full.
`cli.py render MAP [--flags N=V,...]` assembles one map the way `Map_LoadFrames` does and writes
both layers as text grids under the build directory.

## ROM ranges

27 ranges, 410,160 bytes, all rebuilt byte-identically (`cli.py verify`). No piece,
tileset or frame list needs its original bytes kept.

| Range | Bytes | Content |
|---|---|---|
| `C6:7A80-7C7F`, `C6:7C80-7D3F` | 704 | spot tables |
| `C6:7FC0-FFFF`, `C7:0000-4FFF` | 53,312 | world map: row bank bits, row pointers, rows (free space to `C7:4FFF` included) |
| `C8:0000-007F` | 128 | scroll presets |
| `C8:0100-033F` | 576 | display settings |
| `C8:2E00-2FFF` | 512 | NPC palette sets |
| `C8:3000-3FFF` | 4,096 | doors |
| `C8:4000-4FFF`, `C8:8A00-8FFF` | 5,632 | trigger pointers and words |
| `C8:5000-6FFF`, `C8:7408-89FF` | 13,816 | frame pointers and frames |
| `C8:7000-7407`, `C8:9000-E0AF` | 21,688 | object pointers and blocks |
| `C8:F000-FFFF`, `CB:0000-FFFF`, `CC:0000-08FF` | 71,936 | tilesets |
| `CC:0C00-93AF`, `CC:F000-FD7F`, `CD:0000-CF:FDFF` | 234,288 | piece table and pieces |
| `CC:E270-EFFF` | 3,472 | tile graphics lists |

## How it was checked

- `cli.py verify`: extract from the ROM into a scratch directory, build, compare every
  range with the ROM.
- `cli.py selftest` runs the game's own routines in a small 65816 interpreter
  (`cpu816.py`) and compares their output with the Python decoders: `Map_DrawPiece` for every
  piece at two buffer positions over random buffer contents (1,642 runs), `Tileset_UnpackMetatiles` for
  every tileset, `WorldMap_UnpackRow` for every world map row. No differences.
- The frame, trigger and object lists were parsed for all 512 maps with no bytes left
  over; the only areas that are not covered by a list are the stale tails named above.
- `python tools/build.py` assembles the ROM with all 27 ranges taken from the built
  files and matches.
