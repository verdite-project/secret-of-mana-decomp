# Module `engine_2` (C0:A462-D1FE)

Runs in mirror bank `$00`, D = 0 (`context.txt` for the field part). 105 of 125 routines
are named; 20 are left automatic (list below). The frame model (which loop, NMI and IRQ
runs when) is in `engine_1.md`; this file covers the field routines in more detail.

| Range | Content | Proposed file |
|---|---|---|
| `A462-A5CC` | the `$52` field overlay state machine (not understood) | `field/overlay.s` |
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
- bit 5: `C0:B9B6` (clears `mapChangeState` and `$E1` when the triggering actor's `+$0A`
  is 0);
- otherwise the party's trigger tiles: actor `+$4A` set -> `C0:BBD1`; else the tile under
  the actor (`+$4B`) >= `firstTriggerTile` -> trigger word from `Map_TriggerPointers`
  -> `Event_TriggerFar`, `eventTriggerActor` = the actor.

## Controllers and characters

`controllerCharMask` (`$D9-$DB`) holds the character bit each controller drives; the
actor's `controllerMask` (`+$2C`) holds the controller number (1, 2, 4), and `+$8C`
appears to hold a second, queued value (`Controller_TakeCharacter` stores it there when the
character is busy; not settled). `Controller_ToggleCharacter` (Select, the multitap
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

## Left automatic (with reason)

| Address | What is known | Why not named |
|---|---|---|
| `A462`, `A4EE` | `$52` overlay state machine (BG3 scroll, `7F:FF00` table from `C6:7400`/`C6:7520`, state 5 -> world map + fade) | which scene it is is not settled |
| `A92A` | `rti` byte: start of DMA channel 4 parameters for `Globe_InitPpu` (data) | data decoded as code |
| `B102` | clears bit 6 of `partyScriptControl` when the party actors are idle | meaning of bit 6 unclear |
| `B21C` | per button of `Field_HandleActionButtons`: clears actor `+$1A` and the HUD record, or (with `attackLevel`) falls into `Actor_StartAttack` | `+$1A` unknown |
| `B295`, `B29F`, `B2A7` | far entry (AI actions 3 / 6), entry from `Field_TryTalk`, body: actor `+$1C = $20`, `+$30 = $FF`, stop, direction, `+$1A = 1` | action `$20` unknown |
| `B313`, `B31F` | DB = `$7E` wrappers of C1:CA04 (carry set) and C2:AFD0 | callees not named |
| `B32A`, `B330` | button handler of `Field_HandleActionButtons` (462 bytes) | not read in full |
| `B9B6` | see "Field loop" | small, meaning of actor `+$0A` unclear |
| `BA8A` | stray `rts` start (data) | |
| `BAD5`, `BB27`, `BB32`, `BBD1` | door transition helpers / actor `+$4A` handler | not read in full |
| `C059` | when `lastDoor = $80FF`: `Party_WrapX`, then 128 camera steps with the party facing 8 | purpose not settled |
| `CD92` | lone `rts` | |

## Tracer notes (for the tools owner)

- `C0:A92A` (`rti`) and the tables at `A932`, `A93F`, `A961`: DMA parameters and data.
- `C0:A798-A7D8` and `C0:AB73-ABB3`: 64-byte data blocks between routines.
- `C0:BA8A`: stray `rts` start inside door transition code (tier-2).
- `C0:CD92`: lone `rts`.
- `C0:A646`, `C0:AC22`, `C0:BC93`, `C0:BC97` are `jml` instructions used as data (copied
  to `$0100` / `$0104`).
