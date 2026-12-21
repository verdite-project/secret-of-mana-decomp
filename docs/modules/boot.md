# Module `boot`

The boot and title program. On every reset the game decompresses it from `C7:7C00` to
`7E:8000-D6D3` and runs it from RAM: it has its own task scheduler, memory and message pools, DMA
and PPU-write queues, sprite objects, tilemap records, palette allocation, a picture decoder
(Huffman + 8x8 Walsh-Hadamard), the title screen and the two intro sequences; it hands over to
the game through the file screen. The program, its task kernel, interrupts and code map are
described in [boot-program.md](../boot-program.md); this page is the module view.

Its initialised data comes from the LZ blob at `C7:B480` (unpacked to `7E:5000-6BE5`), its
zero-initialised variables are at `7F:0000-032D`. The source is assembled from the database like
the rest and then compressed into its slot by the build (`boot program: 22227 bytes assembled,
compressed into C7:7C00` in the build output).

## Files

| File | Range | What it holds |
|---|---|---|
| `src/boot/tile_areas.s` | `7E:8000-7E:833E` | tile-memory areas per layer (`Tile_`) |
| `src/boot/picture.s` | `7E:833E-7E:87DF` | picture palette: the 232 colours, nearest-colour lookup at `7F:8000`, CGRAM upload (`Pic_`) |
| `src/boot/crawl.s` | `7E:87DF-7E:8F08` | text crawl and caption HDMA, title text (`Title_`, `Crawl_`, `Caption_`) |
| `src/boot/dma.s` | `7E:8F08-7E:934F` | DMA groups and requests (`Dma_`) |
| `src/boot/alt_sequence.s` | `7E:934F-7E:964B` | the second intro sequence (`AltSeq_`): sky gradient, stars, scene sprites |
| `src/boot/picture_task.s` | `7E:964B-7E:991C` | picture decode task, title tilemap, flyer objects (`Flyer_`) |
| `src/boot/picture_decoder.s` | `7E:991C-7E:A061` | the picture decoder: macroblocks, zigzag coefficients, dequantise, inverse transform |
| `src/boot/huffman.s` | `7E:A061-7E:A1E2` | Huffman tree builder, bit stream, symbol decoder (`Huff_`) |
| `src/boot/joypad.s` | `7E:A1E2-7E:A826` | IRQ install, pad owners, tap status (`Joy_`) |
| `src/boot/scheduler.s` | `7E:A826-7E:AF59` | task scheduler, boot init (`Boot_Main`, `Boot_MainAlternate`), the hold while a multitap is in controller port 1 (`Title_HoldWhileTapInPort1`) |
| `src/boot/memory.s` | `7E:AF59-7E:B312` | memory blocks and message pool |
| `src/boot/shooting_star.s` | `7E:B312-7E:B42B` | the shooting star of the second sequence (`ShootStar_`) |
| `src/boot/sprites.s` | `7E:B42B-7E:B949` | sprite objects and groups of four, OAM (`Spr_`) |
| `src/boot/alt_scene.s` | `7E:B949-7E:BB67` | the second intro's scene (`AltScene_`) |
| `src/boot/palettes.s` | `7E:BB67-7E:BF6E` | palette allocation, picture output (`Pal_`, `Pic_`) |
| `src/boot/ppu.s` | `7E:BF6E-7E:C34D` | PPU write queue, random numbers |
| `src/boot/util.s` | `7E:C34D-7E:C6B1` | bit, fill and copy helpers, sorted-array search, rectangle intersection (`Util_`) |
| `src/boot/tilemaps.s` | `7E:C6B1-7E:CA41` | tilemap records, one per BG (`Tmap_`), deferred writes (`Defer_`) |
| `src/boot/timers.s` | `7E:CA41-7E:CD50` | the second intro's layer (`AltLayer_`), timers |
| `src/boot/title.s` | `7E:CD50-7E:D5C4` | the title screen: stages, layer-band HDMA, message handlers, exit task |
| `src/boot/vram.s` | `7E:D5C4-7E:D6D3` | VRAM allocator: 32 units of 1K words with owner bytes (`Vram_`) |

## Entry and exit

`Boot_Reset` / `Boot_ResetToAlternate` (`system`) decompress the program and jump to `Boot_Main`
(`7E:AF0B`) or `Boot_MainAlternate` (`7E:AF28`, the second sequence, reached from the event op
`$1F` handler `Event_OpSystem`). The program calls `Sound_Init`, `Lz_DecompressFar` and the
`Ui_Init` and `RingMenu_Init` stubs, and leaves through `Stub_Title_RunFileSelect` (`C0:0009`)
([system.md](system.md#reset-and-the-boot-program)).

## Database

The boot program has its own database directory besides the module one:

| File | Content |
|---|---|
| `db/boot/` | the program's code map, ranges, data segment, the first routine names (`labels.txt`, `routines.txt`), RAM variables (`ram.txt`) |
| `db/modules/boot/labels.txt` | the rest of the routine names, grouped by program module |
| `db/modules/boot/comments.txt` | routine headers (in/out registers, records, evidence) |
| `db/modules/boot/context.txt` | `DB=$7F` for the whole image, `DB=$00` for the picture decoder (`991C-9FA4`), `DB=?` where a routine runs with its caller's bank |
| `db/modules/boot/operands.txt` | `$0200,x` inside sprite records forced raw; long references into the data segment forced to raw addresses |
| `db/modules/boot/structs.txt` | `TaskRecord`, `TaskBlock`, `MsgRecord`, `SprObject`, `SprGroup`, `DeferNode`, `TilemapRecord`, `DmaRequest`, `TileArea`, `PpuWriteNode`, `TimerSlot`, `JoyPadRecord`, `PicColour`, `HdmaTableSlot`, `HuffReader`, `HuffNode`, `ShootStar`, `AltScene`, `Rect`, `TaskCreateFrame`, `FlyerVars`, `TaskStackPage` |

All 288 routines of the image are named. `Util_CopyResume`, `Util_CopyFarResume` and
`Util_CopyBackwardResume` (`7E:C412`, `C4A6`, `C537`) are `entry` labels: the continuations of the
copy routines after the `MVN` / `MVP` built on the stack returns (entered through a computed
`RTS`).

## Program modules

| Range | Prefix | What |
|---|---|---|
| `8000-833D` | `Tile_` | tile-memory areas per layer (VRAM units, owner map per tile, upload) |
| `833E-87DE` | `Pic_` | picture palette: read the 232 colours, nearest-colour lookup at `7F:8000` grown around them, CGRAM upload |
| `87DF` | `View_Init` | origin and size store; nothing reads the variables |
| `8820-8F07` | `Title_`, `Crawl_`, `Caption_` | text lines, HDMA scroll and colour gradients of the crawl and caption tasks, adapter error notice |
| `8F65-91A2` | `Dma_` | group allocation and queue latch |
| `934F-964A` | `AltSeq_` | second sequence: sky gradient HDMA, 16 twinkling stars, 4 scene sprites, starts the scene, layer and shooting-star tasks |
| `964B-9715`, `991C-A060`, `BE5B-BF6D` | `Pic_` | picture task: set-up, Huffman tree, palette, 12 rows of 16 macroblocks (4 luma + 2 colour blocks; zigzag coefficients, dequantise, 8x8 Walsh-Hadamard, colour offsets, nearest-colour pixels, 8bpp tiles) |
| `A061-A1E1` | `Huff_` | tree builder, bit stream, symbol decoder, run-length coefficient reader |
| `9793-991B` | `Flyer_` | 9-piece sprite groups rising from below the screen (title stage 3) |
| `A335-A825` | `Joy_` | tap-status polling and notification, port reader table entries |
| `ABAD-AF3B` | `Task_`, `Title_`, `Boot_` | wait on the task timer, the hold while a multitap is in port 1, the title's message wait |
| `B312-B42A` | `ShootStar_` | shooting star of the second sequence |
| `B51C-B948` | `Spr_` | sprite objects (16 bytes: flags, palette, y, x, tile, in use, OAM slot, type) and groups of four, OAM buffer writer, group ordering (unreferenced) |
| `B949-BB66` | `AltScene_` | second-sequence scene: background `7E:2000-3FFF` on BG3, 9 sprites, 4-frame animation |
| `BBE7-BE5A` | `Pal_` | unreferenced palette helpers: free, read back, fixed upload, rotate, save and restore |
| `C4DC-C6B0` | `Util_` | backward copy, sorted-array search and insert, rectangle intersection |
| `C6B1-C8C7` | `Tmap_` | four tilemap records (one per BG) |
| `C8C8-CA40` | `Defer_` | deferred memory writes applied in the interrupt |
| `CA41-CB56` | `AltLayer_` | BG1 layer faded in from black by colour subtraction |
| `CE62-D5C3` | `Title_` | title stages, TM band HDMA (`Title_SetLayerBand`), message handlers, exit task |
| `D5C4-D6D2` | `Vram_` | 32 units of 1K words with owner bytes |

## Data and formats

- The compressed program and its data: `BootProgram_Lz` (`C7:7C00`, slot grown by the build if the
  program compresses longer), the data blob at `C7:B480`, the title font `TitleFont_Lz`
  (`C7:C1C0`): [lz.md](../formats/lz.md).
- The title picture (Huffman-coded stream in bank D2, `Gfx_TitlePictureStream`):
  [graphics.md](../formats/graphics.md).

## Open

- The structures are bound by context only where the register is the record for the whole range
  (`Task_InsertReady`, `Task_MakeReady`, `Spr_WriteOam`, `Defer_Apply`, ...); other routines still
  use numeric offsets.
- The data segment's tables (`7E:5000-6BE5`) are referenced by raw address (immediates such as `#$5ECD`):
  naming them needs a data-segment symbol scheme that does not clash with `effectTileBuffer`
  (`magic`), which shares `7E:2000-7FFF` once the game runs.
- What the second sequence is in the game was not checked in an emulator.
