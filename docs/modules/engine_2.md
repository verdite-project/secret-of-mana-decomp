# Module `engine_2` (C0:A462-D1FE)

Runs in mirror bank `$00`, D = 0 (`context.txt`; the overview screens with `scope=worldMap`).
All 120 routines are named (name-h, finished by name-k); the stray `rts` bytes, the `jml`
trampolines and the globe tables are data. The frame model (which loop, NMI and IRQ
runs when) is in `engine_1.md`; this file covers the field routines in more detail.

| Range | Content | Proposed file |
|---|---|---|
| `A462-A5CC` | BG3 picture overlay (`Field_UpdateBg3Scene`, `bg3SceneState`) | `field/bg3_scene.s` |
| `A5CC-AB73` | world overview, globe (Mode 7): `Globe_*` | `world/globe.s` |
| `ABB3-B03F` | world overview, flat map (BGMODE 3): `FlatMap_*` | `world/flat_map.s` |
| `B03F-B136` | field main loop, frame body, phase tasks | `field/main_loop.s` |
| `B136-BC01` | menu and action buttons, pads to actors, attack start, map change and trigger tiles, door transitions | `field/input.s`, `field/map_change.s` |
| `BC01-BCF3` | map load entry, field NMI/IRQ trampolines, OAM frame start / end | `map/load.s` |
| `BCF3-BFA2` | which controller drives which character, HUD controller marks, ring-menu camera | `party/controllers.s` |
| `C0A8-C45D` | field NMI and IRQ | `field/nmi.s` |
| `C45D-C59F` | map header, NPC palettes | `map/header.s` |
| `C59F-D1FE` | tilemap streaming (rows / columns), layer assembly, piece decoder, trigger tile numbering | `map/stream.s`, `map/layers.s` |

## Field loop

See `engine_1.md`, "Field frame". `Field_RunFrame` is the fixed per-frame order;
`Field_RunPhaseTask` runs one of five slower jobs per frame (`fieldFramePhase`).
`Field_UpdateMapChange` is where a frame can leave the loop:

- `mapChangeFlags` bit 2: the Mode 7 scene at `C6:4000` runs first (jsl), then
  `mapChangeFlags = $83` and the loop restarts;
- `mapChangeState` bit 7: Flammie takes off (`flightSpin`, altitude `$44`) and the code
  jumps to `WorldMap_Run`;
- bit 6: a door, `Door_StartTransition` by `doorMode & $1F` (`$1F` restarts the loop at
  once);
- bit 5: `Door_FinishWalk` (clears `mapChangeState` and `doorWalkMode` when the walk timer
  `+$0A` of `eventTriggerActor` is 0);
- otherwise the party's trigger tiles: actor `returnTileFlag` set -> `Field_ReturnToSavedMap`
  (reloads the map saved at 7E:CE00 with its camera); else `triggerTile` >=
  `firstTriggerTile` -> trigger word from `Map_TriggerPointers` -> `Event_TriggerFar`,
  `eventTriggerActor` = the actor.

Door modes (`doorMode & $1F`, `Door_StartTransition`): 0 fade at once; 1-4 the party walks
`$20` frames in a direction (`MAP_STATE_DOOR_WALK`); 5-`$0A` sound (`Door_QueueModeSound`),
walk up, fade, then `Door_ReplaceTilesAbove` writes metatiles `$B2/$B3`/`$B6/$B7` into the
layer map above the actor and queues the row; `$0B-$1D` walk in one of six directions, fast
fade; `$1E` wait for the walk timer; `$1F` restart the loop once the fade ends.

## BG3 picture overlay

`Map_Load` copies `mapChangeFlags & 3` to `bg3SceneState` (`$52`). While it is nonzero, pads,
AI and C0:DFD4 are held. `Field_UpdateBg3Scene` scrolls BG3 (`bg3ScrollX`) 8 pixels a frame
and `Field_DrawBg3SceneColumn` draws the exposed column of a 24-column picture (tiles
C6:7400, attribute nibbles C6:7520) into 7F:FF00 for the NMI (`bg3SceneVram`). State 1
pans the camera once (`Field_ShiftPartyAndPanCamera`, only on `lastDoor = $80FF`), state 2
ends with the palette set from D2:7E00, states 3-4 scroll out and send the party to the world
map. After the Mode 7 scene the loop restarts with `mapChangeFlags = $83` (state 3). Which
scenes use it is not settled (event data).

## Attacks

`Field_HandleActionButtons`: B new press -> `Field_TryTalk` (party barrel status cleared by
`Party_ClearBarrelStatus` first); nothing to talk to -> `Character_StartSwing` /
`Actor_StartSwing` (`actionKind = $20`, `chargeGauge = 1`). B held -> `Character_ChargeAttack`
(gauge `chargeGauge` 0-`$2C` per level up to `weaponLevel` / `aiChargeLevel`, HUD gauge and
its two palette colours); released -> `Character_ReleaseCharge` -> `Actor_StartAttack`
(`actionKind = $80`, `attackLevel` = level). AI actions 2 (`Actor_StartAttackFar`) and 3 / 6
(`Actor_StartSwingFar`) reach the same routines.

## Controllers and characters

`controllerCharMask` (`$D9-$DB`) holds the character bit each controller drives; the
actor's `controllerMask` (`+$2C`) holds the controller number (1, 2, 4); while the actor
is frozen or petrified Actor_ApplyRefreshFlags (C1:939C) moves it to `heldControllerMask` (`+$8C`), which also blocks
`Controller_TakeCharacter`. `Controller_ToggleCharacter` (Select, the multitap
change in `Joy_ReadHardware`, and `Event_OpPartyRemove`) drops or takes a character;
released characters go back to their AI (`Actor_RestartAi` -> `Ai_StartFar`).
`Hud_DrawControllerMarks` writes the controller digit (BG3 tiles `$21-$23`, `$16` = none)
above each HUD record.

## Map loading and streaming

Names follow `docs/handoff/maps.md` (checked against the code; `Map_InstallRamVectors`
there is `Map_InstallInterruptVectors` here to match the world-map installer). The
data formats are in `docs/formats/maps.md`.

- `Map_Load` -> `Map_LoadHeader` (8 header bytes, one handler each) -> `Map_BuildLayers`
  (`Map_LoadFrames` -> `Map_LoadFrame` -> `Map_DrawPiece` -> `Map_DecodePieceTokens`,
  then `Map_NumberTriggerTiles`), camera on the door target, `Map_DrawFirstScreen`
  (16 rows, display off).
- Per frame `Map_UpdateScrollRequests` compares the cameras (`cameraX1/Y1`, `cameraX2/Y2`)
  with what the tilemap shows (`drawnX1`...) in 16-pixel steps, sets `rowDrawRequest` /
  `columnDrawRequest` and builds the strips in `7F:D000-D2FF`
  (`Map_BuildRowLayer1/2`, `Map_BuildColumnLayer1/2`); `Field_Nmi` uploads them with
  `Map_UploadTilemapStrips`. Request byte: bits 0-1 layer 1 (1 = forward, 2 = back),
  bits 2-3 layer 2; bits 7 / 6 are set once the layer 1 / layer 2 strip is built.
- `Map_RefreshLayersFar` (event ops `$0A` and `$41`): carry set rebuilds every frame of
  the map and the trigger tiles; carry clear draws one piece (the piece number and place
  prepared by the caller); then `Map_DrawScreen` redraws with the display on, one row per
  NMI. It saves and restores `$20-$2F` in `$05F0`, because the frame walker uses that
  area as scratch.

## RAM

Field direct page names (unscoped, `ram.txt`): map identity and door (`mapId`,
`doorTargetX/Y`, `doorMode`, `mapChangeFlags`, `mapHeaderFlags`, `firstTriggerTile`),
layers (`layer1Width` ... `layer2Origin`), camera and scroll (`cameraX1` ..., `drawnX1`
..., `bg1ScrollX` ..., `shakeOffsetX/Y`, `cameraStepX/Y`), strip buffers (`row1Vram` ...,
`pendingRowFlags`), frame loop (`fieldFramePhase`, `paletteAltSource`, tile and palette
animation counters, `queuedSound`). The world map sets `layer1PixelHeight` (`$C2`) to
`$2000` so the shared wrap code works on the world map too, and writes `$21` to `$2A`
(`paletteAltSource`) in `WorldMap_InitDisplay`; the world map has its own NMI, so the field
meaning of `$2A` does not apply there.

## Data, constants, RAM (name-k)

- `data.txt`: the `jml` trampolines (`Globe_NmiTrampoline`, `FlatMap_NmiTrampoline`,
  `Field_NmiTrampoline`, `Field_IrqTrampoline`: opcode byte + `ptr24`), `Globe_ArcsinTable`
  (`A798`, arcsin(i/64) at 384/pi units), `Globe_ColourHdmaParams` / `Globe_ColourHdmaTable` /
  `Globe_ColourValues` (`A92A-A961`, COLDATA through indirect HDMA), `Globe_RowScaleTable`
  (`A961`, 256/sqrt(1-(i/64)^2)), `Globe_ArcsinSineIndex` (`AB73`, arcsin in sine-table
  steps), unreached `rts` at `BA8A`, `CD92`.
- `consts.txt`: `NMITIMEN_GAME`, `FIELD_PHASE_*`, `MAP_CHANGE_*`, `MAP_STATE_*` (values of
  `mapChangeState`), `DOOR_MODE_*`, `ACTION_SWING` / `ACTION_CHARGED_ATTACK`,
  `CHARGE_GAUGE_MAX`, `SFX_CHARGE_*`, `BG3_SCENE_*`.
- RAM: `bg3ScrollX/Y` (`$3E/$40`), `bg3SceneState` (`$52`), `bg3SceneVram` (`$74`),
  `doorWalkMode` (`$E1`). Actor fields added to `struct Actor`: `chargeGauge` (`$1A`),
  `returnTileFlag` (`$4A`), `heldControllerMask` (`$8C`); `actionKind` (`$1C`) and
  `triggerTile` (`$4B`) were added by others meanwhile and are used here. Actor fields are
  bound through `operands.txt`.

## Left automatic

Nothing.

## Tracer notes

Done by name-k: `notcode` for the trampolines, the globe tables `A92A-A9E1` and the stray
`rts` bytes; `trace.py --check` shows no change elsewhere.
