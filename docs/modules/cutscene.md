# Module `cutscene`

The mode 7 scene and the staff roll.

Files (ranges and contents: `docs/layout.md`):

- `src/cutscene/mode7_scene.s` (`C6:4000-C6:46EA`): the mode 7 scene (rotating, shrinking picture)
- `src/cutscene/staff_roll_unused.s` (`C9:FD80-CA:0000`): an unused copy of the staff roll, with its colours and handler tables
- `src/cutscene/staff_roll.s` (`CC:0900-CC:0B5B`): staff roll

## Entry point

- `Mode7Scene_Run` (C6:4000), JSL from C0:B5B3 (`Field_UpdateMapChange`, field). It saves the
  engine's direct page 7E:0020-004F to 7E:1040 with MVN (which leaves DB = $00) and puts it
  back at the end, so the scene can use $20-$4F freely.

## Routines

| Address | Name | Role |
|---|---|---|
| C6:4028 | `Mode7Scene_Main` | PPU set-up and the three phases |
| C6:41F6 | `Mode7Scene_WriteHdmaTables` | colour band: `sceneScroll` lines of the backdrop colour, then black |
| C6:4285 | `Mode7Scene_BuildSprites` | sprite records for the frame from C7:FBA0 / C7:FBB8 |
| C6:438F | `Mode7Scene_LoadGraphics` | mode 7 map and tiles, colours C6:75D0 / 75F0, sprite tiles C6:6700 |
| C6:44DB | `Mode7Scene_SetMatrix` | M7A-M7D from angle and scales |
| C6:4556 | `Mode7Scene_DivideSine` | signed sine / scale |
| C6:459C | `Mode7Scene_WaitVblank` | wait for vblank start |
| C6:45A9 | `Mode7Scene_WaitVblankLong` | same with long addressing (DB = $C6) |
| C6:45BA | `Mode7Scene_FadeOut` | brightness 15 to 0 |
| C6:45D3 | `Mode7Scene_Multiply` | 16 x 8 bit multiply |
| C6:4604 | `Mode7Scene_AddSprite` | append a 5-byte sprite record |
| C6:462B | `Mode7Scene_BuildOam` | records to the OAM image |
| C6:46C5 | `Mode7Scene_UploadOam` | DMA the OAM image |

## State

Scoped to `mode7Scene` (`db/modules/cutscene/ram.txt`): direct-page variables
`sceneSpriteX/High/Y/Tile` (inputs of `Mode7Scene_AddSprite`), `sceneCameraY`,
`sceneScaleA`, `sceneScaleD`, `sceneAngle`, `sceneZoomPhase`, `sceneZoomStep`,
`sceneBackdropColour`, `sceneScroll`, `sceneBgVScroll`, `sceneSpriteCount`; buffers
`sceneCgaddHdma` (7E:1000), `sceneColourHdma` (7E:1020), `sceneSavedDirectPage` (7E:1040),
`sceneSprites` (7E:1100, 5-byte records), `sceneOam` (7E:15E0, $220 bytes). Review-b named
$2C `sceneStepFrames`, $2E `sceneScrollSpeed` and $30 `sceneMathValue` (they showed engine names
such as `hdmaenShadow` and `displaySettingByte`); $28 and $31-$38 stay unnamed.

## What it does

Three unrelated pieces that the survey left over.

### Staff roll, CC:0900-0B5B

`Credits_Update` is called every frame by `Dialogue_Update` (C0:01A3 / 01B4) while the staff
roll runs. It sets DB = $7E, keeps the text engine busy (`dialogueCode` = $7D) and runs one
step through `Credits_StepHandlers` (CC:0B61, 7 words) indexed by `creditsStep` (7E:A161):

| Step | Routine | Work |
|---|---|---|
| 0 | `Credits_LoadFont` | decompress the font C7:C1C0 to 7E:9400, queue it for VRAM $4800, copy the first block |
| 1 | `Credits_ClearScreen` | clear the tilemap buffer 7E:9400-9BFF, scroll shadows, 3 colours from CC:0B5B |
| 2 | `Credits_PrintLine` | print one row of the block through `Credits_CharHandlers` (CC:0B6F) |
| 3 | `Credits_ScrollLine` | scroll 1 pixel every second frame; after 16 pixels back to step 2 |
| 4 | `Credits_ScrollOut` | after the end of a block: scroll until 256 pixels have passed |
| 5 | `Credits_Finish` | back to the text engine (step 0, `dialogueCode` 0, normal upload size) |
| 6 | `Credits_LoadTiles` | see below |

The text is ASCII in the text stream (`textStreamPtr`). `Credits_CopyBlock` copies one block
(up to the end byte $7E) to 7E:9000. In a block, `$7C nn` sets the column, `$7D` is
ignored, `$7E` ends the block (then step 4), `$7F` ends a row; any other byte is a glyph
(space = tile 0, "." = $1B, letters = code - $40), written as tilemap word $2100 + 2 * glyph
at `creditsPutOffset`. Rows are $80 bytes apart in the buffer (`creditsRowOffset`, wraps
at $800). The tiles and tilemap go to VRAM through the window engine's upload requests
(`dialogueRequests`, `dialogueDmaFlags`; `text` C0:1D52).

Step 6 (`Credits_LoadTiles`) is in the table but nothing in this module sets it: it calls C1:0030,
resets the step, builds 4 x (32 bytes from DC:FF80 + 32 zero bytes) at 7E:9400, queues
them, skips two bytes of the text stream and gives control back. Its purpose is not
settled, so it stays automatic.

### Dead copy, C9:FD80-FFDB

`CreditsDup_*` is the same code byte for byte, relocated to bank C9 with its own tables at
C9:FFDB (colours), C9:FFE1 (steps) and C9:FFEF (characters). Nothing in the ROM calls
C9:FD80. Every routine has the name of its CC counterpart with the prefix `CreditsDup_`;
C9:FF21 stays automatic like CC:0AA1.

### Tile-block upload, DB:F900-F9A8

`Vram_UploadTileBlocks` is called once by `Setup_RunPhase2` (C2:01DB). For each of the $4D
bytes at 7E:0F55 without bit 7 it calls `Vram_UploadTileBlock`, which DMAs a 16x16 cell
(two 64-byte rows) of a sheet in bank 7F at $2000 to VRAM word address $6000 + 16 *
D9:7F35[index] and +$100, using DMA channels 6 and 7. What the $4D entries are (7E:0F55
and the table D9:7F35) belongs to the set-up code that fills them.

One self-contained scene that takes over the PPU: NMI off, BG mode 7, a 32x32-pixel mode 7
picture (16 tiles at C6:6A00, two pixels per byte), a backdrop colour band made with HDMA,
and sprites placed from two tables in bank C7. It runs its own frame loop (waiting on
HVBJOY) in three phases: the band and the sprites scroll; the scroll slows down; the
picture rotates (5 degrees a frame, sine table C6:46EA) and shrinks until its zoom step
overflows; then the screen fades out. It returns to the engine, which sets `$E8 = $83`
and continues at C0:B03F. Which scene of the game this is was not checked in an
emulator (bit 2 of `$E8` triggers it; bit 0 of `$E8` is the world-map palette flag, see
`docs/handoff/gfx.md`), so the names describe the mechanics.

## Data it reads (owned by the data module)

C6:46EA sine table (72 words; cosine = index + $12), C6:6700 sprite tiles, C6:6A00 mode 7
tiles (512 bytes), C6:75D0 16 colours, C6:75F0 8 sprite colours, C7:FBA0 8 x (x byte, y
word) strip positions, C7:FBB8 8 x (x, y) sprite positions. Proposed labels are in
`docs/handoff/names-name-e.md`.

## Left automatic

`Credits_LoadTiles` and its copy `CreditsDup_LoadTiles`: step 6 of the staff roll, not reached from this
module and its effect not settled (2 of 34).

None (14/14 named).

## Not understood

- What the scene depicts and which story event sets bit 2 of `$E8`.
- The sound command it sends ($01 with $28 $0E $FF in `soundCommand`/`soundOperands`).
