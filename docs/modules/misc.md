# Module `misc`: staff roll (CC:0900), its dead copy (C9:FD80), tile-block upload (DB:F900)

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
(`dialogueRequests`, `dialogueDmaFlags`; `ui_1` C0:1D52).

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

## State

`creditsStep`, `creditsScrollCount`, `creditsRowOffset`, `creditsPutOffset` (scope
`credits`, both copies). DB:F900 runs in the set-up engine's scope (`scope=setupObj`, review-b): 7E:0F55 is
`cellSlotTiles` and 7E:0E7D/0E7F the first `cellUploadQueue` entry (object_1); its direct-page
scratch at D = $0200 is `tileBlockSourceCell` / `tileBlockDestSlot` / `tileBlockRowOffset`.

## Left automatic

`Credits_LoadTiles` and its copy `CreditsDup_LoadTiles`: step 6 of the staff roll, not reached from this
module and its effect not settled (2 of 34).

## Proposed name and split

Move CC:0900-0B5B to a `credits` subsystem (`credits/staff_roll.s`) and C9:FD80-FFDB next
to it (`credits/staff_roll_unused.s`); DB:F900 belongs with the set-up code of C2 (engine
set-up phase 2), e.g. `engine/setup_tile_blocks.s`.
