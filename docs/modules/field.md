# Module `field`

The field mode: the game as it runs on a map. It holds the field main loop and its frame phases,
the NMI and IRQ handlers, pad input and attacks, doors and map changes, map loading and the
streaming of tilemap strips as the camera scrolls, the BG registers of a map, trigger tiles, spawning of map entities,
tilesets and metatiles, the two kinds of tile animation, collision tests, the HUD, layer scroll
and the display settings of the map header, palette animation, and screen effects (split screen,
tint, iris). This file also describes the frame model of the whole game: which loop, NMI and IRQ
run in each mode.

## Files

| File | Range | What it holds |
|---|---|---|
| `src/field/bg3_scene.s` | `C0:A462-C0:A5CC` | BG3 picture overlay |
| `src/field/main_loop.s` | `C0:B03F-C0:B21C` | `Field_RunMainLoop`, `Field_RunFrame`, frame phases, `Field_HandleMenuButtons` |
| `src/field/charge.s` | `C0:B31F-C0:B4FE` | `Party_ClearBarrelStatus`, `Character_ChargeAttack`: the charge gauge while the attack button is held |
| `src/field/input.s` | `C0:B4FE-C0:B9B6` | `Field_UpdateMapChange`, pads to actors, action buttons |
| `src/field/doors.s` | `C0:B9B6-C0:BCF3` | door walks and transitions, `Map_Load`, interrupt vectors |
| `src/field/ring_menu_open.s` | `C0:BEFC-C0:C059` | `Field_OpenRingMenu`, `Field_ScrollCameraForRingMenu`, `Camera_StepAndRedraw`, HUD controller marks (`Hud_DrawControllerMarks`) |
| `src/field/nmi.s` | `C0:C059-C0:C45D` | `Field_Nmi`, `Field_Irq`, HUD and tile uploads |
| `src/field/map_scroll.s` | `C0:C45D-C0:CB90` | map header, NPC palettes, scroll requests, row and column building |
| `src/field/map_pieces.s` | `C0:CB90-C0:D1FE` | map frames and pieces, piece token decoder, trigger tiles |
| `src/field/camera.s` | `C0:DA6E-C0:DCDC` | camera scrolling, layer auto-scroll |
| `src/field/spawn.s` | `C0:DCDC-C0:E1A2` | entity lists, spawn windows, object init |
| `src/field/tile_anim.s` | `C1:B033-C1:B729` | tile animation set-up (two kinds) |
| `src/field/collision.s` | `C1:B93E-C1:BFE0` | step tests against map tiles |
| `src/field/tile_anim_update.s` | `C1:BFE0-C1:C583` | tile animation update and frame building |
| `src/field/menu_call.s` | `C1:CB38-C1:CD4E` | `Field_RunRingMenu` (opening a menu from the field, sprite palette remap), camera state save and restore |
| `src/field/menu_result.s` | `C1:DB6B-C1:DC8F` | applying the result of the ring menu on the field: items, spells, equipment |
| `src/field/hud.s` | `C1:E0D7-C1:E753` | HUD rebuild and icon sprites, attack animation choice |
| `src/field/tile_graphics.s` | `C1:F403-C1:F828` | tile graphics lists, BG palettes, BG3 tiles |
| `src/field/bg_registers.s` | `C1:FD37-C1:FDB8` | `Party_WrapX`, `Map_SetBgRegisters` and its far entry |
| `src/field/tileset.s` | `C2:A000-C2:A2E8` | tileset loading and metatile unpacking |
| `src/field/layer_scroll.s` | `C2:A6C5-C2:A801` | scroll presets of the map header, layer scroll modes and waves |
| `src/field/display.s` | `C2:A943-C2:AB54` | next character selection, `Field_ResetState`, display settings of the map header, sprite palette save and restore |
| `src/field/trigger_tiles.s` | `C2:B517-C2:B59D` | copying layer 1 and layer 2 trigger tiles |
| `src/field/palette_anim.s` | `C2:BAD6-C2:BF1D` | palette animation and blend steps |
| `src/field/screen_effects.s` | `C2:C757-C2:D077` | `Field_RunDialogueFrame`, split screen, palette tint, iris effect, marker tiles and their graphics (`Field_FlashTileGraphics`) |

The C0 files run in mirror bank `$00` with D = 0 (`context.txt`), the C1 files in mirror bank
`$01`.

## The frame model

The game has one main loop per mode. Each loop does the frame's work, then sets a request bit in
`nmiRequest` (`$EC`) and spins until the NMI handler clears it. The NMI and IRQ handlers are
reached through RAM vectors: `nmiVector` (`$0100`, 4 bytes) and `$0104` each hold a `jml` that a
mode copies in when it starts. Every mode sets `NMITIMEN = $B1` (NMI, V+H IRQ, auto joypad read).

| Mode | Main loop | Installer -> trampoline (ROM copy) | NMI | IRQ | Display |
|---|---|---|---|---|---|
| Field | `Field_RunMainLoop` `C0:B03F` | `Map_InstallInterruptVectors` `C0:BC85` -> `C0:BC93` / `C0:BC97` | `Field_Nmi` `C0:C0A8` | `Field_Irq` `C0:C1CF` | BGMODE 9 (Mode 1, BG3 on top). A map with a Mode 4-7 setting in `bgModeShadow` gets it from the NMI; the IRQ puts back BGMODE 9 / TM `$14` at its line |
| World map (flight) | `WorldMap_Run` `C0:8038` | `WorldMap_InstallInterruptVectors` `C0:8350` -> `C0:835E` / `C0:8362` | `WorldMap_Nmi` `C0:88CF` | `WorldMap_Irq` `C0:8A4B` | perspective view: Mode 1 sky above the horizon, the IRQ switches to Mode 7 with HDMA matrices below; overhead view: flat Mode 7 |
| World overview, globe | `Globe_Run` `C0:A733` | `Globe_InstallNmi` `C0:A638` -> `C0:A646` | `Globe_Nmi` `C0:A64A` | (world map IRQ left in place) | Mode 7 |
| World overview, flat map | `FlatMap_Run` `C0:AC5E` | `FlatMap_InstallNmi` `C0:AC14` -> `C0:AC22` | `FlatMap_Nmi` `C0:AC26` | | BGMODE 3 |

The world map and overview screens are described in [worldmap.md](worldmap.md); the full-screen
menus have their own loop and NMI ([menu.md](menu.md)); the title and intro run in the boot
program ([boot.md](boot.md)).

**Boot to field.** `Reset_Entry` -> `Boot_ResetFar` -> the boot program (hardware init, title,
file screen). Choosing a file jumps to `Field_StartFromFileSelect` (`C0:800C`, module `system`):
S = `$01FF`, D = 0, DB = 0, `Ppu_ResetRegisters`, `Field_ResetState`, triggers the saved map's
door (`A | $0800` through `Event_TriggerFar`), and falls into the field main loop.

## Field frame (`Field_RunMainLoop`, `C0:B03F`)

Start of a map: S = `$01FF`, `sei`, `Screen_ForceBlank`, `Field_ClearDirectPage` (DP
`$02-$CF`), `Map_Load` (installs the field NMI and IRQ, loads the map),
`Party_LoadWeaponGraphics`, `Trigger_SetupForMap`; wait for vblank; `NMITIMEN = $B1`;
`nmiRequest = 2` and wait. Then every frame:

1. `Field_RunFrame` (`C0:B08C`): `Field_RunDialogueFrame`; `Event_UpdateFar` (only when `eventState`
   != 0 and `fieldFramePhase` = 3); `Oam_BeginFrame`; `Field_UpdateBg3Scene` (BG3 picture
   overlay, `bg3SceneState`); `Screen_UpdateEffects` (fades, mosaic, flash); `Layer_AutoScroll`;
   `Joypad_Poll`; `Field_ApplyPads`; `Actor_MoveAll`; `Field_UpdateMapChange` (door, world-map and
   scene requests, trigger tiles); `Map_UpdateScrollRequests` (builds the tilemap strips the
   camera needs); `TileAnim_Update`; `TileAnim2_Update`; `PaletteAnim_Update`;
   `Party_UpdateFrame`; `Field_RunPhaseTask`; `Object_DrawAll`; `Oam_HideUnused`.
2. `Field_RunPhaseTask` spreads the slower jobs over five frames by `fieldFramePhase`: 0
   `Object_AnimateGroup1` + `Object_SortDrawLists`; 1 `Field_EndSpellHold` +
   `Object_AnimateGroup2`; 2 `Object_AnimateGroup3` + `Field_HandleMenuButtons`; 3
   `Actor_AnimateParty`; 4 `Palette_StepTint` (when `paletteAltSource`) +
   `Actor_BuildWeaponPiecesSlots12`.
3. `nmiRequest |= 1`, wait until the NMI clears it.
4. `fieldFramePhase = (fieldFramePhase + 1) mod 5`. A map change (`mapChangeState`) leaves
   through `Field_UpdateMapChange`, which restarts the loop (new map) or jumps to `WorldMap_Run`.

`Field_Nmi` (`C0:C0A8`), in order: save registers, D = 0, DB = 0, read RDNMI, `INIDISP = $8F`
(forced blank), `HDMAEN = 0`; if `bgModeShadow` bit 2: `BGMODE` and `TM` from the shadows; CGRAM
DMA (512 bytes, channel 7) from `bgPaletteShadow`, or from `tintedPalette` (`7E:BE00`) when
`paletteAltSource` is set, done when `nmiRequest & 5`, on the dialogue path (`dialogueRequests`
bit 5) or after `Field_NmiRestoreBgPalette`; OAM DMA (544 bytes) when `nmiRequest & 9`; when
`nmiRequest` bit 0 (a real frame): `frameCounter++`, `Map_UploadTilemapStrips`,
`Field_NmiUploadHudAndTiles` (HUD tiles, tile animation), `Sprite_StreamTiles` (`C1:950D`),
`Field_NmiSetScroll` (BG1-BG3 scroll); always `Field_NmiDialogueWindow`; `HDMAEN = hdmaenShadow`,
`INIDISP = brightness`, `nmiRequest = 0`, `rti`. The `nmiRequest` bits therefore mean: 0 a full
frame (palette, OAM, strips, HUD, scroll), 2 palette, 3 OAM; bit 1 alone just waits for one
vblank (used while loading).

`Field_Irq` (`C0:C1CF`): at the IRQ line `BGMODE = 9`, `TM = $14` (BG3 + sprites); the line is set
by `Map_Load`.

## Map changes and doors

`Field_UpdateMapChange` is where a frame can leave the loop:

- `mapChangeFlags` bit 2: the Mode 7 scene at `C6:4000` (module `cutscene`) runs first (jsl),
  then `mapChangeFlags = $83` and the loop restarts;
- `mapChangeState` bit 7: Flammie takes off (`flightSpin`, altitude `$44`) and the code jumps to
  `WorldMap_Run`;
- bit 6: a door, `Door_StartTransition` by `doorMode & $1F` (`$1F` restarts the loop once the fade
  has ended);
- bit 5: `Door_FinishWalk` (clears `mapChangeState` and `doorWalkMode` when the walk timer
  `moveTimer` of `eventTriggerActor` is 0);
- otherwise the party's trigger tiles: actor `returnTileFlag` set -> `Field_ReturnToSavedMap`
  (reloads the map saved in `cameraSaveBackup` with its camera); else `triggerTile` >= `firstTriggerTile`
  -> trigger word from `Map_TriggerPointers` -> `Event_TriggerFar`, `eventTriggerActor` = the
  actor.

Door modes (`doorMode & $1F`, `Door_StartTransition`, `DOOR_MODE_*`): 0 fade at once; 1-4 the
party walks `$20` frames in a direction (`MAP_STATE_DOOR_WALK`); 5-`$0A` sound
(`Door_QueueModeSound`), walk up, fade, then `Door_ReplaceTilesAbove` writes metatiles
`$B2/$B3` / `$B6/$B7` into the layer map above the actor and queues the row; `$0B-$1D` walk in one
of six directions, fast fade; `$1E` wait for the walk timer; `$1F` restart the loop once the fade
ends.

## Map loading and streaming

The data formats are in [maps.md](../formats/maps.md).

- `Map_Load` -> `Map_LoadHeader` (8 header bytes, one handler each) -> `Map_BuildLayers`
  (`Map_LoadFrames` -> `Map_LoadFrame` -> `Map_DrawPiece` -> `Map_DecodePieceTokens`, then
  `Map_NumberTriggerTiles`), camera on the door target, `Map_DrawFirstScreen` (16 rows, display
  off). In bank C2: `Tileset_Load` (`C2:A000`, unpacks the metatiles) and `PaletteAnim_Setup`
  (`C2:BC7E`) run from `Map_LoadHeader`, `Map_AddTriggerTileLayer1/2` (`C2:B517` / `B55A`) from
  `Map_NumberTriggerTiles`, `Map_ApplyScrollPreset` (`C2:A6C5` / `A6C9`) and `SplitScreen_Setup`
  (`C2:CEC1`) from `Map_Load`. (`Field_FlashMarkerTiles`, `C2:CFB8`, is not part of the load:
  only the debug combo in `Field_UpdateMapChange` calls it.) `Entity_LoadList` (`C0:DCDC`) spawns the map's entities;
  `Entity_SpawnScrolledIn` spawns those that scroll into view.
- Per frame `Map_UpdateScrollRequests` compares the cameras (`cameraX1/Y1`, `cameraX2/Y2`) with
  what the tilemap shows (`drawnX1`, ...) in 16-pixel steps, sets `rowDrawRequest` /
  `columnDrawRequest` and builds the strips in `7F:D000-D2FF` (`Map_BuildRowLayer1/2`,
  `Map_BuildColumnLayer1/2`); `Field_Nmi` uploads them with `Map_UploadTilemapStrips`. Request
  byte: bits 0-1 layer 1 (1 = forward, 2 = back), bits 2-3 layer 2; bits 7 / 6 are set once the
  layer 1 / layer 2 strip is built.
- `Map_RefreshLayersFar` (event ops `$0A` and `$41`): carry set rebuilds every frame of the map and
  the trigger tiles; carry clear draws one piece (the piece number and place prepared by the
  caller); then `Map_DrawScreen` redraws with the display on, one row per NMI. It saves and
  restores `$20-$2F` in `$05F0`, because the frame walker uses that area as scratch.
- The tile animation sets (`C8:0400-0800`) are read past their end with the unmasked map header
  byte; the bytes there must keep their values, so that range is `fixed`
  ([relocation.md](../relocation.md#areas-that-stay-fixed)).

## BG3 picture overlay

`Map_Load` copies `mapChangeFlags & 3` to `bg3SceneState` (`$52`). While it is nonzero, pads, AI
and `Entity_SpawnScrolledIn` are held. `Field_UpdateBg3Scene` scrolls BG3 (`bg3ScrollX`) 8 pixels
a frame and `Field_DrawBg3SceneColumn` draws the exposed column of a 24-column picture (tiles
`Bg3Scene_PictureTiles` `C6:7400`, attribute nibbles `Bg3Scene_PictureAttrs` `C6:7520`) into
`bg3SceneColumn` (over `stampTable`) for the NMI (`bg3SceneVram`). State 1 pans the camera once
(`Field_ShiftPartyAndPanCamera`, only on `lastDoor = $80FF`), state 2 ends with the palette set
from `Pal_HudColours` (`D2:7E00`), states 3-4 scroll out and send the party to the world map.
After the Mode 7 scene the loop restarts with `mapChangeFlags = $83` (state 3). Which scenes use it
is not settled (event data).

## Attacks

`Field_HandleActionButtons`: B new press -> `Field_TryTalk` (party barrel status cleared by
`Party_ClearBarrelStatus` first); nothing to talk to -> `Character_StartSwing` /
`Actor_StartSwing` (`actionKind = $20`, `chargeGauge = 1`). B held -> `Character_ChargeAttack`
(gauge `chargeGauge` 0-`$2C` per level up to `weaponLevel` / `aiChargeLevel`, HUD gauge and its
two palette colours); released -> `Character_ReleaseCharge` -> `Actor_StartAttack`
(`actionKind = $80`, `attackLevel` = level). AI actions 2 (`Actor_StartAttackFar`) and 3 / 6
(`Actor_StartSwingFar`) reach the same routines.

## Tile animation

- Map header byte 0 bit 7: a list at `tileAnimEntries` built by `TileAnim_Setup` / `TileAnim_AddEntry`;
  `TileAnim_Update` steps one entry per frame (entry `frameCounter & 7`).
- Bit 6: generated animations. Records in `tileAnim2Records` (`TileAnim2Record`), frames built once into
  `7F:8400` by `TileAnim2_Setup` / `TileAnim2_BuildFrames`, played by `TileAnim2_Update`. Modes
  0-7 are built on 8-pixel tiles by `TileAnim2_BuildFrames` (row and column shifts, waves via
  transpose; modes 4-5 step two tiles), 8-15 on two-tile 16-pixel frames by
  `TileAnim2_BuildWideFrames` (mirroring via `TileAnim2_ReverseBits16`). The records in
  `TileAnim2_FramePtrs` use modes 1, 4, 6, 7, 9 and 12 only, so the per-frame and NMI cases of
  the other modes never run ([dead-code.md](../dead-code.md#dead-branches-inside-live-routines)).

## Movement tests

- `Map_TestActorStep` (jsl from `Actor_CheckTargetTile`, `actor`) splits a move into horizontal,
  vertical or diagonal tests; `Map_TestTileShape*` handle tile shapes. Out: carry set = blocked.
- A blocked follower's sidestep (`Party_SteerFollowerAroundObstacle` and its helpers) is in `party`
  (`src/party/follow_sidestep.s`).

## Screen effects and palettes

- `Palette_StepTint` (`C2:C820`, phase task) builds `tintedPalette` from `bgPaletteShadow` and
  `tintColour`; `PaletteAnim_Update` (`C2:BAD6`) runs the palette animation entries
  (`paletteAnimEntries`, `7E:D200`).
- `IrisEffect_Run` (from `Event_OpIncFlag`) uses scratch inside actor slots 7-11
  (`7E:F020-F7FF`): window table, circle table, 20 sparkle records (`IrisSparkle`) at `7E:F640`.
  The split-screen set-up uses `7E:EF00-EFFF`. `Palette_SaveForFade` (`C2:C806`) is called by
  the event VM (`Event_OpScreenEffect`).

## Other entry points

- Reset and file load: `Field_ResetState` (`C2:AA17`); `Ppu_ResetRegisters` (`C2:B5E7`) is in
  `party/dash.s`.
- Event VM: `Entity_RemoveObject` (`C0:E00C`, RTL), `IrisEffect_Run`, `Palette_SaveForFade`,
  `Map_RefreshLayersFar`.
- Far wrappers for other banks: `Entity_InitMonsterFar`, `Entity_InitPaletteAndMonsterFar`
  (`spawn.s`), `Object_SetPaletteOffsets3To5Far` (`actor/draw.s`).

## RAM and structures

- Direct page (unscoped, `db/global/ram.txt` and `db/modules/field/ram.txt`): map identity and door (`mapId`,
  `doorTargetX/Y`, `doorMode`, `mapChangeFlags`, `mapHeaderFlags`, `firstTriggerTile`), layers
  (`layer1Width` ... `layer2Origin`), camera and scroll (`cameraX1` ..., `drawnX1` ...,
  `bg1ScrollX` ..., `shakeOffsetX/Y`, `cameraStepX/Y`), strip buffers (`row1Vram` ...,
  `pendingRowFlags`), frame loop (`fieldFramePhase`, `paletteAltSource`, tile and palette
  animation counters, `queuedSound`); `bg3ScrollX/Y` (`$3E/$40`), `bg3SceneState` (`$52`),
  `bg3SceneVram` (`$74`), `doorWalkMode` (`$E1`).
- Shared by every mode (`db/global/ram.txt`): `nmiRequest`, `nmiVector`, `hdmaenShadow` `$2C`,
  `rowDrawRequest` `$2E`, `columnDrawRequest` `$2F`, `screenEffects` `$E2`, `fadeDelay` /
  `fadeDelayReload` `$E4/$E5`, `brightness` `$E6`, `fadeTarget` `$E7`, `joypadPrevious` `$E9`,
  `frameCounter` `$F4`, `effectCounter` `$1057`, `colourMathTimer` `$105A`.
- Elsewhere in WRAM: `tintColour` (`$010A`), `tintedPalette` (`7E:BE00`), `animSpeedTable`
  (`7E:C700`), `paletteAnimEntries` (`7E:D200`), `cameraSaveState` (`7E:CD00`: camera X1/Y1/X2/Y2,
  map id) and `cameraSaveBackup` (`7E:CE00`); the contexts give DB = `$7E` inside the camera
  routines.
- The world map reuses part of the field direct page: it sets `layer1PixelHeight` (`$C2`) to
  `$2000` so that the shared wrap code works there too, and writes `$21` to `$2A`
  (`paletteAltSource`) in `WorldMap_InitDisplay` (the world map has its own NMI, so the field
  meaning of `$2A` does not apply).
- Structures (`db/modules/field/structs.txt`): `TileAnimEntry`, `TileAnim2Record`,
  `TileAnim2WordUpload`, `IrisSparkle`, `PaletteAnimEntry`, `SavedEntityPos`. Constants: `NMITIMEN_GAME`, `FIELD_PHASE_*`,
  `MAP_CHANGE_*`, `MAP_STATE_*` (values of `mapChangeState`), `DOOR_MODE_*`, `ACTION_SWING` /
  `ACTION_CHARGED_ATTACK`, `CHARGE_GAUGE_MAX`, `SFX_CHARGE_*`, `BG3_SCENE_*`, `SCREEN_FX_*`,
  `NMI_REQUEST_*`.

## Data and formats

- Maps, pieces, tilesets, doors, triggers, entity lists: [maps.md](../formats/maps.md) (`maps`
  codec, banks C8 and CB-CF).
- Map tiles and tile graphics lists: [graphics.md](../formats/graphics.md).
- Typed tables in the code: the `jml` trampolines (`Field_NmiTrampoline`, `Field_IrqTrampoline`:
  opcode byte + `ptr24`); `Map_UnreachedRts` (`C0:CD92`) is a stray `rts` byte.

## Quirks of the original

- `TileAnim2_BuildWideRight` (`C1:C195`): the `jsr TileAnim2_WideShiftRight / bne` loop has no
  `dex`.
- `C2:C7A1-C7A4` (`Field_RunDialogueFrame`): `lda lastDoor / bne` to the next instruction.

## Not understood

- Nothing listed: the palette animation entry is now described field by field
  (`PaletteAnimEntry`).
