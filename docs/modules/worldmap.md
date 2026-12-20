# Module `worldmap`

The world map: Flammie flight, mode 7 view, its NMI, shadow and sprites, the globe and flat maps and their markers, HDMA, roaming sprites, world-map graphics and OAM.

Files (ranges and contents: `docs/layout.md`):

- `src/worldmap/main.s` (`C0:8038-C0:882B`): world map frame, spinning, landing, Flammie control
- `src/worldmap/nmi.s` (`C0:882B-C0:8B05`): world map NMI: OAM, tiles, sky columns, PPU registers
- `src/worldmap/auto_flight.s` (`C0:8C78-C0:900A`): automatic and direct flights
- `src/worldmap/mode7.s` (`C0:900A-C0:939F`): mode 7 matrix and perspective tables
- `src/worldmap/shadow.s` (`C0:9550-C0:9A91`): shadow window and line uploads
- `src/worldmap/flammie.s` (`C0:9A91-C0:9DFC`): drawing and animating Flammie, OAM helpers
- `src/worldmap/party_sprites.s` (`C0:9DFC-C0:A462`): the party drawn on the world map
- `src/worldmap/globe.s` (`C0:A5CC-C0:ABB3`): the globe map
- `src/worldmap/flat_map.s` (`C0:ABB3-C0:B03F`): the flat map
- `src/worldmap/graphics.s` (`C1:F828-C1:FB79`): world map graphics: mode 7 tiles, sprite tiles, palettes, VRAM read-back, party sprite tiles
- `src/worldmap/oam.s` (`C1:FCF7-C1:FF3A`): world map party palettes, X wrap, BG registers, compass tiles, OAM and object sprites
- `src/worldmap/markers.s` (`C2:A801-C2:A943`): position markers on the globe and flat map, world-map music
- `src/worldmap/hdma.s` (`C2:ADAA-C2:AFD0`): world map HDMA, marker sprites and tiles, OAM buffers, horizon HDMA
- `src/worldmap/roaming.s` (`C2:B091-C2:B49C`): roaming sprites on the world map, piece lists, point projection
- `src/worldmap/marker_graphics.s` (`C2:B75E-C2:BAD6`): marker graphics loader

In `C0:8038-A462`: Runs in mirror bank `$00` (the code reaches the PPU and low RAM with absolute addresses and
D = 0).txt` `notcode`, typed in `data.txt`). This file also holds **the frame model of the
whole game** (field, world map, world overview screens); `worldmap.md` covers the field
loop routines in detail.

## How a frame runs

The game has one main loop per mode. Each loop does the frame's work, then sets a
request bit in `nmiRequest` (`$EC`) and spins until the NMI handler clears it. The NMI and IRQ
handlers are reached through RAM vectors: `nmiVector` (`$0100`, 4 bytes) and `$0104`
each hold a `jml` that a mode copies in when it starts. Every mode sets `NMITIMEN = $B1`
(NMI, V+H IRQ, auto joypad read).

| Mode | Main loop | Installer -> trampoline (ROM copy) | NMI | IRQ | Display |
|---|---|---|---|---|---|
| Field | `Field_RunMainLoop` `C0:B03F` | `Map_InstallInterruptVectors` `C0:BC85` -> `C0:BC93` / `C0:BC97` | `Field_Nmi` `C0:C0A8` | `Field_Irq` `C0:C1CF` | BGMODE 9 (Mode 1, BG3 on top). A map with a Mode 4-7 setting in `bgModeShadow` gets it from the NMI; the IRQ puts back BGMODE 9 / TM `$14` at its line |
| World map (flight) | `WorldMap_Run` `C0:8038` | `WorldMap_InstallInterruptVectors` `C0:8350` -> `C0:835E` / `C0:8362` | `WorldMap_Nmi` `C0:88CF` | `WorldMap_Irq` `C0:8A4B` | perspective view: Mode 1 sky above the horizon, IRQ switches to Mode 7 with HDMA matrices below; overhead view: flat Mode 7 |
| World overview, globe | `Globe_Run` `C0:A733` | `Globe_InstallNmi` `C0:A638` -> `C0:A646` | `Globe_Nmi` `C0:A64A` | (world map IRQ left in place) | Mode 7 |
| World overview, flat map | `FlatMap_Run` `C0:AC5E` | `FlatMap_InstallNmi` `C0:AC14` -> `C0:AC22` | `FlatMap_Nmi` `C0:AC26` | | BGMODE 3 |

The two overview screens are entered from the flight (Start, `WorldMap_HandleButtons`
`C0:8796`); L/R switch between them and B returns. Both keep the flight's `nmiVector`
on the stack and put it back on exit.

### Boot to field

`Reset_Entry` (`$00:8004`, emulation-mode RESET) -> `Boot_ResetFar` (bank `$C1`, boot
program: hardware init, title, file select). Choosing a file jumps to
`Field_StartFromFileSelect` (`C0:800C`): S = `$01FF`, D = 0, DB = 0, C2:B5E7, C2:AA17,
triggers the saved map's door (`A | $0800` through `Event_TriggerFar`), and falls into the
field main loop.

### Field frame (`Field_RunMainLoop`, `C0:B03F`)

Start of a map: S = `$01FF`, `sei`, `Screen_ForceBlank`, `Field_ClearDirectPage` (DP
`$02-$CF`), `Map_Load` (installs the field NMI/IRQ, loads the map), `Party_LoadWeaponGraphics`,
`Trigger_SetupForMap`; wait for vblank; `NMITIMEN = $B1`; `nmiRequest = 2` and wait.

Then every frame:

1. `Field_RunFrame` (`C0:B08C`): `Dialogue_RunFrame`; `Event_UpdateFar` (only when
   `eventState` != 0 and `fieldFramePhase` = 3); `Oam_BeginFrame`; `Field_UpdateBg3Scene`
   (BG3 picture overlay, `bg3SceneState`); `Screen_UpdateEffects` (fades, mosaic, flash);
   `Layer_AutoScroll`; `Joy_Poll`; `Field_ApplyPads`; `Field_MoveActors`;
   `Field_UpdateMapChange` (door / world-map / scene requests, trigger tiles);
   `Map_UpdateScrollRequests` (builds the tilemap strips the camera needs); `TileAnim_Update`;
   `TileAnim2_Update`; `PaletteAnim_Update`; `Party_UpdateFrame`; `Field_RunPhaseTask`;
   `Object_DrawAll`; `Oam_HideUnused`.
2. `Field_RunPhaseTask` spreads the slower jobs over five frames by `fieldFramePhase`:
   0 `Field_AnimateObjectsGroup1` + `Object_SortDrawLists`; 1 `Field_EndSpellHold` +
   `Field_AnimateObjectsGroup2`; 2 `Field_AnimateObjectsGroup3` + `Field_HandleMenuButtons`;
   3 `Field_AnimateParty`; 4 `Palette_StepTint` (when `paletteAltSource`) +
   `Party_BuildWeaponPiecesSlots12`.
3. `nmiRequest |= 1`, wait until the NMI clears it.
4. `fieldFramePhase = (fieldFramePhase + 1) mod 5`. A map change (`mapChangeState`) leaves
   through `Field_UpdateMapChange`, which restarts the loop (new map) or jumps to
   `WorldMap_Run`.

`Field_Nmi` (`C0:C0A8`), in order: save registers, D = 0, DB = 0, read RDNMI,
`INIDISP = $8F` (forced blank), `HDMAEN = 0`; if `bgModeShadow` bit 2: `BGMODE` and `TM`
from the shadows; CGRAM DMA (512 bytes, channel 7) from `bgPaletteShadow` or `7E:BE00`
when `paletteAltSource` is set — done when `nmiRequest & 5`, or on the dialogue path
(`dialogueRequests` bit 5), or after `Field_NmiRestoreBgPalette`; OAM DMA (544 bytes) when
`nmiRequest & 9`; when `nmiRequest` bit 0 (a real frame): `frameCounter++`,
`Map_UploadTilemapStrips`, `Field_NmiUploadHudAndTiles` (HUD tiles, tile animation),
C1:950D, `Field_NmiSetScroll` (BG1-BG3 scroll); always `Field_NmiDialogueWindow`;
`HDMAEN = hdmaenShadow`, `INIDISP = brightness`, `nmiRequest = 0`, `rti`.
`nmiRequest` bits therefore mean: 0 a full frame (palette, OAM, strips, HUD, scroll),
2 palette, 3 OAM; bit 1 alone just waits for one vblank (used while loading).

`Field_Irq` (`C0:C1CF`): at the IRQ line `BGMODE = 9`, `TM = $14` (BG3 + sprites); the
line is set by `Map_Load`.

### World map frame (`WorldMap_Run`, `C0:8038`)

Entered from `Field_UpdateMapChange` when `mapChangeState` bit 7 is set (`C0:B5E3`).
`WorldMap_Init` clears DP, sets the BG registers, the IRQ position, loads graphics
(`World_LoadGraphics`), draws the first view (`WorldMap_DrawInitialView` through the RAM
unpacker), installs the NMI/IRQ trampolines, the shadow window, and fades in. Every frame:

`Screen_UpdateEffects`; `WorldMap_UpdateFlight` (turning, altitude, speed, movement);
`WorldMap_PrepareLineUploads`; `WorldMap_UpdateMode7` (matrix and perspective HDMA
tables); `WorldMap_UpdateShadowWindow`; `WorldMap_DrawFlammie`; `World_BuildOam`;
`Joy_PollForLeader`; `WorldMap_UpdateViewFade`; `WorldMap_UpdateSpinAndSound`; then
`nmiRequest = $81` and wait.

`WorldMap_Nmi` (`C0:88CF`): INIDISP = brightness, OAM and tile uploads, the sky columns, the
requested map rows/columns (`WorldMap_NmiUploadLines`), PPU registers
(`WorldMap_NmiSetPpu`: Mode 1 at the top of the frame, scroll, window), palette and the
window HDMA (`WorldMap_NmiPaletteAndWindow`), brightness. `WorldMap_Irq` (`C0:8A4B`)
switches to BGMODE 7 at `horizonLine` in the perspective view.

Landing (`WorldMap_TryLand`, `WorldMap_LandAndEnterField`) sets the door variables
(`mapId`, `doorTargetX/Y`, `doorMode`) and jumps back into the field loop
(`Field_RestartMainLoop`).

## Entry points

- World map: `WorldMap_OrbitRoamingSprite` (`WorldMap_Run`), `WorldMap_PushRoamingSprite`
  (`WorldMap_HandleButtons`), `WorldMap_DrawRoamingSprite` (`World_BuildOam`),
  `World_LoadMarkerGraphics`, `WorldMap_PlayMusic`.

## Notes

- `C0:87D9` and `C0:87DC` both write `WOBJSEL` (the second write wins).
- `WorldMap_TryLand` uses `screenEffects` bits 7 / 6 as landing permission for the tile
  ranges `$A0-$AE` / `$AF` (landing bit table at `C6:7600`).

## Data (name-k)

All in `data.txt`, read through `.loword(Label)` overrides (`operands.txt`), because the
world-map ranges have no `DB=` context:

| Label | Range | Reader |
|---|---|---|
| `WorldMap_NmiTrampoline` / `WorldMap_IrqTrampoline` | `C0:835E-8366` | `jml` opcode byte + `ptr24`; copied to `nmiVector` |
| `WorldMap_WindowHdmaParams`, `WorldMap_ShadowHdmaParams` | `C0:8AF8`, `C0:9594` | 8 bytes each to DMAP7 (4-5 unused bytes follow each) |
| `WorldMap_ShadowCentreTables` (3 x 16), `ShadowScaleTables` (4 x 16), `ShadowLineByAltitude` (24), `ShadowWidthTables` (16 x 16) | `C0:96B2-983A` | `WorldMap_UpdateShadowWindow` |
| `WorldMap_FlammiePart5Frames`, `FlammieBobTable`, `FlammieAnimStart`, `FlammiePoseTable` (6 x 6) | `C0:9C1B`, `C0:9CD9`, `C0:9CE9`, `C0:9DC5` | Flammie sprite routines |
| `WorldMap_OverheadPart5Frames`, `OverheadSwayTable`, `FlammieFramePtrs`, `FlammieFrames`, `OverheadFramePtrs`, `OverheadFrames` | `C0:A062-A462` | perspective / overhead part drawers |
| unreached `rts` bytes | `C0:87A0`, `C0:8B5D`, `C0:8E91` | none |

New world-map RAM (scope `worldMap`): `shadowWindowState` (`$2D`), `matrixSigns2` (`$4D`),
`shadowLineHigh` (`$4F`), `shadowHdmaTable` (`$1820`), `shadowWindowLines` (`$1830`),
`arrivalTiles` (`7E:E800`) / `arrivalTilesShown` (`7E:EC00`, `DB = $7E` context for
`WorldMap_RevealArrivalByte`). The field names at `$2A` (`paletteAltSource`) and `$9D`
(`layer1Height`) are written raw where the world map writes those bytes (`$21` and `$E7`; no
reader found in the world map). `$C2` keeps `layer1PixelHeight`: the world map sets the wrap
height `$2000` for shared code.

Constants (`consts.txt`): `SCREEN_FX_*` (screenEffects bits), `NMI_REQUEST_*` (nmiRequest
bits; `$81` of the world map is left raw: bit 7's reader is not found).

## Data, constants, RAM (name-k)

- `data.txt`: the `jml` trampolines (`Globe_NmiTrampoline`, `FlatMap_NmiTrampoline`,
  `Field_NmiTrampoline`, `Field_IrqTrampoline`: opcode byte + `ptr24`), `Globe_ArcsinTable`
  (`C0:A798`, arcsin(i/64) at 384/pi units), `Globe_ColourHdmaParams` / `Globe_ColourHdmaTable` /
  `Globe_ColourValues` (`C0:A92A-A961`, COLDATA through indirect HDMA), `Globe_RowScaleTable`
  (`C0:A961`, 256/sqrt(1-(i/64)^2)), `Globe_ArcsinSineIndex` (`C0:AB73`, arcsin in sine-table
  steps), unreached `rts` at `C0:BA8A`, `C0:CD92`.
- `consts.txt`: `NMITIMEN_GAME`, `FIELD_PHASE_*`, `MAP_CHANGE_*`, `MAP_STATE_*` (values of
  `mapChangeState`), `DOOR_MODE_*`, `ACTION_SWING` / `ACTION_CHARGED_ATTACK`,
  `CHARGE_GAUGE_MAX`, `SFX_CHARGE_*`, `BG3_SCENE_*`.
- RAM: `bg3ScrollX/Y` (`$3E/$40`), `bg3SceneState` (`$52`), `bg3SceneVram` (`$74`),
  `doorWalkMode` (`$E1`). Actor fields added to `struct Actor`: `chargeGauge` (`$1A`),
  `returnTileFlag` (`$4A`), `heldControllerMask` (`$8C`); `actionKind` (`$1C`) and
  `triggerTile` (`$4B`) were added by others meanwhile and are used here. Actor fields are
  bound through `operands.txt`.

## RAM

Unscoped names (used by every mode): `hdmaenShadow` `$2C`, `rowDrawRequest` `$2E`,
`columnDrawRequest` `$2F`, `screenEffects` `$E2`, `fadeDelay`/`fadeDelayReload`
`$E4/$E5`, `brightness` `$E6`, `fadeTarget` `$E7`, `joypadPrevious` `$E9`,
`frameCounter` `$F4`, `effectCounter` `$1057`, `colourMathTimer` `$105A`.
The flight variables (`flightX/Y`, `flightHeading`, `flightAltitude`, the Mode 7
matrix and auto-flight state, about 70 bytes of direct page) have `scope=worldMap`,
because the field uses the same bytes for other things; `context.txt` gives the world
map ranges that scope.

## Tracer notes

Done by name-k: `notcode` for the trampolines, the globe tables `C0:A92A-A9E1` and the stray
`rts` bytes; `trace.py --check` shows no change elsewhere.

## Not understood (left automatic)

- `C1:FAAF`, `C1:FDB8` (`C7:FB00` to VRAM `$7000`): world-map helpers, content not identified.

## Left automatic

Nothing.
