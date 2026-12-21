# Module `cutscene`

Two self-contained screens that take over the display: the Mode 7 scene (a small rotating,
growing Mode 7 picture with a colour band and sprites, started from the field) and the staff
roll (credits text scrolled through the dialogue window engine), plus an unused byte-for-byte copy
of the staff roll code in bank C9.

## Files

| File | Range | What it holds |
|---|---|---|
| `src/cutscene/mode7_scene.s` | `C6:4000-C6:46EA` | the Mode 7 scene |
| `src/cutscene/staff_roll_unused.s` | `C9:FD80-CA:0000` | an unused copy of the staff roll, with its colours and handler tables |
| `src/cutscene/staff_roll.s` | `CC:0900-CC:0B5B` | the staff roll |

## The Mode 7 scene

**Entry.** `Mode7Scene_Run` (`C6:4000`), JSL from `Field_UpdateMapChange` (`C0:B5B3`, `field`)
when bit 2 of `mapChangeFlags` (`$E8`) is set. It saves the engine's direct page `7E:0020-004F`
to `7E:1040` with MVN (which leaves DB = `$00`) and puts it back at the end, so the scene can use
`$20-$4F` freely. It returns to the field, which sets `$E8 = $83` and restarts its loop at
`Field_RunMainLoop`.

**What it does.** NMI off, BG mode 7, a 32x32-pixel Mode 7 picture (16 tiles at
`Mode7Scene_Tiles`, two pixels per byte), a backdrop colour band made with HDMA, and sprites placed
from two tables in bank C7. It runs its own frame loop (waiting on HVBJOY) in three phases: the
band and the sprites scroll; the scroll slows down; the picture rotates (5 degrees a frame, sine
table `Mode7Scene_Sine`) and grows (the scale divisor rises, so M7A falls from `$7FFF`) until its
zoom step overflows; then the screen fades out.
Which scene of the game this is was not checked in an emulator, so the names describe the
mechanics.

| Address | Routine | Role |
|---|---|---|
| `C6:4028` | `Mode7Scene_Main` | PPU set-up and the three phases |
| `C6:41F6` | `Mode7Scene_WriteHdmaTables` | colour band: `sceneScroll` lines of the backdrop colour, then black |
| `C6:4285` | `Mode7Scene_BuildSprites` | sprite records for the frame from `Mode7Scene_StripSprites` / `Mode7Scene_Sprites` |
| `C6:438F` | `Mode7Scene_LoadGraphics` | Mode 7 map and tiles, colours, sprite tiles |
| `C6:44DB` | `Mode7Scene_SetMatrix` | M7A-M7D from angle and scales |
| `C6:4556` | `Mode7Scene_DivideSine` | signed sine / scale |
| `C6:459C` | `Mode7Scene_WaitVblank` | wait for vblank start |
| `C6:45A9` | `Mode7Scene_WaitVblankLong` | the same with long addressing (DB = `$C6`) |
| `C6:45BA` | `Mode7Scene_FadeOut` | brightness 15 to 0 |
| `C6:45D3` | `Mode7Scene_Multiply` | 16 x 8 bit multiply |
| `C6:4604` | `Mode7Scene_AddSprite` | append a 5-byte sprite record |
| `C6:462B` | `Mode7Scene_BuildOam` | records to the OAM image |
| `C6:46C5` | `Mode7Scene_UploadOam` | DMA the OAM image |

**RAM**, scoped to `mode7Scene` (`db/modules/cutscene/ram.txt`): the direct-page variables
`sceneSpriteX/High/Y/Tile` (inputs of `Mode7Scene_AddSprite`), `sceneCameraY`, `sceneScaleA`,
`sceneScaleD`, `sceneAngle`, `sceneZoomPhase`, `sceneZoomStep`, `sceneBackdropColour`,
`sceneScroll`, `sceneBgVScroll`, `sceneSpriteCount`, `sceneStepFrames` (`$2C`),
`sceneScrollSpeed` (`$2E`), `sceneMathValue` (`$30`), `sceneEntriesLeft` (`$28`); `$32-$38` carry
routine-scoped names (`sceneHighTablePtr`, `sd*` of the divide, `sm*` of the multiply). Buffers:
`sceneCgaddHdma` (`7E:1000`), `sceneColourHdma` (`7E:1020`), `sceneSavedDirectPage`
(`7E:1040`), `sceneSprites` (`7E:1100`, 5-byte records, `struct SceneSprite`), `sceneOam`
(`7E:15E0`, `$220` bytes).

**Data** (module `data`, `src/data/worldmap_data.s` and `setup_frames_c7.s`): `Mode7Scene_Sine`
(`C6:46EA`, 72 words; cosine = index + `$12`), `Mode7Scene_SpriteTiles` (`C6:6700`),
`Mode7Scene_Tiles` (`C6:6A00`, 512 bytes), `Mode7Scene_Colours` (`C6:75D0`, 16 colours),
`Mode7Scene_SpriteColours` (`C6:75F0`, 8 colours), `Mode7Scene_StripSprites` (`C7:FBA0`, 8 x (x
byte, y word) strip positions), `Mode7Scene_Sprites` (`C7:FBB8`, 8 x (x, y) sprite positions).
Formats: [graphics.md](../formats/graphics.md).

## The staff roll

`Credits_Update` is called every frame by `Dialogue_Update` (`C0:01A3` / `01B4`, `text`) while the
staff roll runs. It sets DB = `$7E`, keeps the text engine busy (`dialogueCode` = `$7D`) and runs
one step through `Credits_StepHandlers` (`CC:0B61`, 7 words) indexed by `creditsStep`
(`7E:A161`):

| Step | Routine | Work |
|---|---|---|
| 0 | `Credits_LoadFont` | decompress the font `TitleFont_Lz` (`C7:C1C0`) to `7E:9400`, queue it for VRAM `$4800`, copy the first block |
| 1 | `Credits_ClearScreen` | clear the tilemap buffer `7E:9400-9BFF`, scroll shadows, 3 colours from `Credits_Colours` (`CC:0B5B`) |
| 2 | `Credits_PrintLine` | print one row of the block through `Credits_CharHandlers` (`CC:0B6F`) |
| 3 | `Credits_ScrollLine` | scroll 1 pixel every second frame; after 16 pixels back to step 2 |
| 4 | `Credits_ScrollOut` | after the end of a block: scroll until 256 pixels have passed |
| 5 | `Credits_Finish` | back to the text engine (step 0, `dialogueCode` 0, normal upload size) |
| 6 | `Credits_LoadTiles` | see below |

The text is ASCII in the text stream (`textStreamPtr`). `Credits_CopyBlock` copies one block (up to
the end byte `$7E`) to `7E:9000`. In a block, `$7C nn` sets the column, `$7D` is ignored, `$7E`
ends the block (then step 4), `$7F` ends a row; any other byte is a glyph (space = tile 0, "." =
`$1B`, letters = code - `$40`), written as tilemap word `$2100 + 2 * glyph` at `creditsPutOffset`.
Rows are `$80` bytes apart in the buffer (`creditsRowOffset`, wraps at `$800`). The tiles and
tilemap go to VRAM through the window engine's upload requests (`dialogueRequests`,
`dialogueDmaFlags`; `text/upload.s`). RAM: `creditsStep`, `creditsScrollCount`,
`creditsRowOffset`, `creditsPutOffset` (scope `credits`, used by both copies).

Step 6 (`Credits_LoadTiles`) is the step `Ui_Init` leaves in `creditsStep`, so it runs once
before the first roll; nothing in this module sets it: it calls
`Fx_InitFieldEffectFar` (`C1:0030`), resets the step, builds 4 x (32 bytes from `Gfx_CreditsTiles`
`DC:FF80` + 32 zero bytes) at `7E:9400`, queues them, skips two bytes of the text stream and gives
control back. What the tiles are for is not settled.

## The unused copy (`C9:FD80-FFDB`)

`CreditsDup_*` is the same code byte for byte, relocated to bank C9 with its own tables at
`CreditsDup_Colours` (`C9:FFDB`), `C9:FFE1` (steps) and `C9:FFEF` (characters). Nothing in the
ROM calls `CreditsDup_Update` (`C9:FD80`); it never ran in the emulator coverage. Every routine
has the name of its CC counterpart with the prefix `CreditsDup_`.

## Not understood

- What the Mode 7 scene depicts and which story event sets bit 2 of `$E8`.
- The sound command the scene sends (`$01` with `$28 $0E $FF` in `soundCommand` /
  `soundOperands`).
- What the tiles `Credits_LoadTiles` (step 6) uploads are for.
