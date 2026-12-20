# Module `boot` (RAM image `7E:8000-D6D3`)

The boot/title program: decompressed from `C7:7C00` to `7E:8000`, initialised data from LZ
blob `C7:B480` at `7E:5000-6BE5`, zero-initialised variables at `7F:0000-032D`. The
program, its task kernel and its code map are described in `docs/boot-program.md`; this
page lists what the naming pass (name-l) added.

State: 288 of 295 routines named (105 from the mapping agent in `db/boot/labels.txt`, 183
from name-l in `db/modules/boot/labels.txt`). The 7 left automatic are not routines:
`C412`, `C4A6`, `C537` are the continuations of `Util_Copy`, `Util_CopyFar` and
`Util_CopyBackward` after the `MVN`/`MVP` built on the stack returns (entered through a
computed `RTS`), and `9646`, `BA1C`, `CB54`, `D5B1` are epilogues after endless loops.

## Files

| File | Content |
|---|---|
| `db/modules/boot/labels.txt` | routine names added by name-l, grouped by module of the program |
| `db/modules/boot/comments.txt` | a header for every one of them (in/out registers, records, evidence) |
| `db/modules/boot/context.txt` | `DB=$7F` for the whole image, `DB=$00` for the picture decoder (`991C-9FA4`), `DB=?` where a routine runs with its caller's bank |
| `db/modules/boot/operands.txt` | `$0200,x` inside sprite records forced raw; long references into the data segment forced to raw addresses (the generator otherwise names them `effectTileBuffer+N`, engine_4's buffer that shares the range) |
| `db/boot/ram.txt` | variables; name-l added 30 (tile areas, picture colours, tap status, tilemaps, deferred writes, title task ids, VRAM owners, sprite flags, Huffman tree) |

## Program modules named here

| Range | Prefix | What |
|---|---|---|
| `8000-833D` | `Tile_` | tile-memory areas per layer (VRAM units, owner map per tile, upload) |
| `833E-87DE` | `Pic_` | picture palette: read the 232 colours, nearest-colour lookup at `7F:8000` grown around them, CGRAM upload |
| `87DF` | `View_Init` | origin/size store; nothing reads the variables |
| `8820-8F07` | `Title_`, `Crawl_`, `Caption_` | text lines, HDMA scroll and colour gradients of the crawl and caption tasks, pause marker |
| `8F65-91A2` | `Dma_` | group allocation and queue latch (the rest was named before) |
| `934F-964A` | `AltSeq_` | second sequence: sky gradient HDMA, 16 twinkling stars, 4 scene sprites, starts the scene, layer and shooting-star tasks |
| `964B-9715`, `991C-A060`, `BE5B-BF6D` | `Pic_` | picture task: set-up, Huffman tree, palette, 12 rows of 16 macroblocks (4 luma + 2 colour blocks; zigzag coefficients, dequantise, 8x8 Walsh-Hadamard, colour offsets, nearest-colour pixels, 8bpp tiles) |
| `A061-A1E1` | `Huff_` | tree builder, bit stream, symbol decoder, run-length coefficient reader |
| `9793-995B` | `Flyer_` | 9-piece sprite groups rising from below the screen (title stage 3) |
| `A335-A825` | `Joy_` | tap-status polling and notification, port reader table entries |
| `ABAD-AF3B` | `Task_`, `Title_`, `Boot_` | wait on the task timer, pause handling, the title's message wait |
| `B312-B42A` | `ShootStar_` | shooting star of the second sequence |
| `B51C-B948` | `Spr_` | sprite objects (16 bytes: flags, palette, y, x, tile, in use, OAM slot, type) and groups of four, OAM buffer writer, group ordering (unreferenced) |
| `B949-BB66` | `AltScene_` | second-sequence scene: background `7E:2000-3FFF` on BG3, 9 sprites, 4-frame animation |
| `BBE7-BE5A` | `Pal_` | unreferenced palette helpers: free, read back, fixed upload, rotate, save/restore |
| `C4DC-C6B0` | `Util_` | backward copy, sorted-array search/insert, rectangle intersection |
| `C6B1-C8C7` | `Tmap_` | four tilemap records (one per BG) |
| `C8C8-CA40` | `Defer_` | deferred memory writes applied in the interrupt |
| `CA41-CB56` | `AltLayer_` | BG1 layer faded in from black by colour subtraction |
| `CE62-D5C3` | `Title_` | title stages, TM band HDMA (`Title_SetLayerBand`), message handlers, exit task |
| `D5C4-D6D2` | `Vram_` | 32 units of 1K words with owner bytes |

## Not done

- Structs (review-b, `db/modules/boot/structs.txt`): `TaskRecord`, `TaskBlock`, `MsgRecord`,
  `SprObject`, `DeferNode`, `TilemapRecord`. Bound by context only where the register is
  the record for the whole range (`Task_InsertReady`, `Task_MakeReady`, `Spr_WriteOam`,
  `Defer_Apply`); the other routines still use numeric offsets. The Huffman reader, the
  DMA request, the timer and the tile area were not declared (layouts not checked).
- The data segment's tables are referenced by raw address; naming them needs a data-segment
  symbol scheme that does not clash with `effectTileBuffer` (engine_4) over `7E:2000-7FFF`.
- What the second sequence is in the game (reached from the event-script handler at
  `C1:EBEE`) was not checked in an emulator.
