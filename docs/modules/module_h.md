# Module `module_h` (C6:4000-46EA): mode 7 scene

## What it does

One self-contained scene that takes over the PPU: NMI off, BG mode 7, a 32x32-pixel mode 7
picture (16 tiles at C6:6A00, two pixels per byte), a backdrop colour band made with HDMA,
and sprites placed from two tables in bank C7. It runs its own frame loop (waiting on
HVBJOY) in three phases: the band and the sprites scroll; the scroll slows down; the
picture rotates (5 degrees a frame, sine table C6:46EA) and shrinks until its zoom step
overflows; then the screen fades out. It returns to the engine, which sets `$E8 = $83`
and continues at C0:B03F. Which scene of the game this is was not checked in an
emulator (bit 2 of `$E8` triggers it; bit 0 of `$E8` is the world-map palette flag, see
`docs/handoff/gfx.md`), so the names describe the mechanics.

## Entry point

- `Mode7Scene_Run` (C6:4000), JSL from C0:B5B3 (`Field_UpdateMapChange`, engine_2). It saves the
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

Scoped to `mode7Scene` (`db/modules/module_h/ram.txt`): direct-page variables
`sceneSpriteX/High/Y/Tile` (inputs of `Mode7Scene_AddSprite`), `sceneCameraY`,
`sceneScaleA`, `sceneScaleD`, `sceneAngle`, `sceneZoomPhase`, `sceneZoomStep`,
`sceneBackdropColour`, `sceneScroll`, `sceneBgVScroll`, `sceneSpriteCount`; buffers
`sceneCgaddHdma` (7E:1000), `sceneColourHdma` (7E:1020), `sceneSavedDirectPage` (7E:1040),
`sceneSprites` (7E:1100, 5-byte records), `sceneOam` (7E:15E0, $220 bytes). Review-b named
$2C `sceneStepFrames`, $2E `sceneScrollSpeed` and $30 `sceneMathValue` (they showed engine names
such as `hdmaenShadow` and `displaySettingByte`); $28 and $31-$38 stay unnamed.

## Data it reads (owned by the data module)

C6:46EA sine table (72 words; cosine = index + $12), C6:6700 sprite tiles, C6:6A00 mode 7
tiles (512 bytes), C6:75D0 16 colours, C6:75F0 8 sprite colours, C7:FBA0 8 x (x byte, y
word) strip positions, C7:FBB8 8 x (x, y) sprite positions. Proposed labels are in
`docs/handoff/names-name-e.md`.

## Left automatic

None (14/14 named).

## Not understood

- What the scene depicts and which story event sets bit 2 of `$E8`.
- The sound command it sends ($01 with $28 $0E $FF in `soundCommand`/`soundOperands`).

## Proposed name and split

Subsystem name `mode7_scene`; one file is right for 14 routines.
