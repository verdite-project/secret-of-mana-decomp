# Module `engine_1` (C0:8000-A462)

Runs in mirror bank `$00` (the code reaches the PPU and low RAM with absolute addresses and
D = 0). 104 of 114 routines are named; the other 10 are stray `rts` bytes and data that the
tracer took for code (see "Tracer notes"). This file also holds **the frame model of the
whole game** (field, world map, world overview screens); `engine_2.md` covers the field
loop routines in detail.

| Range | Content | Proposed file |
|---|---|---|
| `8000-8038` | reset entry, start of play from the file-select screen | `boot/reset.s` |
| `8038-8B05` | world map (Mode 7 Flammie flight): main loop, init, flight physics, NMI/IRQ | `world/flight.s`, `world/flight_nmi.s` |
| `8B05-8C78` | screen fades, mosaic, flash, colour-math timer (`Screen_UpdateEffects`) | `gfx/screen_fx.s` |
| `8C78-939F` | world map auto flight (scripted orbit / direct flight), Mode 7 matrix and perspective tables | `world/autoflight.s`, `world/mode7.s` |
| `939F-9550` | joypad: hardware read, button remap, new-press bytes | `input/joy.s` |
| `9550-9A91` | world map shadow window, tile streaming, row unpacker (RAM copy at `$0B00`) | `world/stream.s` |
| `9A91-A062` | OAM upload, Flammie and party sprites in flight | `world/flight_sprites.s` |
| `A062-A462` | data tables (not traced as code) | |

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
`$02-$CF`), `Map_Load` (installs the field NMI/IRQ, loads the map), C0:E9F8,
`Trigger_SetupForMap`; wait for vblank; `NMITIMEN = $B1`; `nmiRequest = 2` and wait.

Then every frame:

1. `Field_RunFrame` (`C0:B08C`):
   C2:C786; `Event_UpdateFar` (only when `eventState` != 0 and `fieldFramePhase` = 3);
   `Oam_BeginFrame`; the `$52` overlay (C0:A462); `Screen_UpdateEffects` (fades, mosaic,
   flash, `C0:8B5E`); C0:DB1E; `Joy_Poll`; `Field_ApplyPads`; C0:D5C0;
   `Field_UpdateMapChange` (door / world-map / scene requests, trigger tiles);
   `Map_UpdateScrollRequests` (builds the tilemap strips the camera needs); C1:B033;
   C1:BFE0; C2:BAD6; C0:EB06; `Field_RunPhaseTask`; C0:E38E; `Oam_HideUnused`.
2. `Field_RunPhaseTask` spreads the slower jobs over five frames by `fieldFramePhase`:
   0 C0:FC8C + C0:E8D7; 1 C0:B102 + C0:FCB5; 2 C0:FCDE + `Field_HandleMenuButtons`;
   3 C0:F4AB; 4 C2:C820 (when `$2A`) + C0:F1AE.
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

`WorldMap_Nmi` (`C0:88CF`): forced blank, OAM and tile uploads, the sky columns, the
requested map rows/columns (`WorldMap_NmiUploadLines`), PPU registers
(`WorldMap_NmiSetPpu`: Mode 1 at the top of the frame, scroll, window), palette and the
window HDMA (`WorldMap_NmiPaletteAndWindow`), brightness. `WorldMap_Irq` (`C0:8A4B`)
switches to BGMODE 7 at `horizonLine` in the perspective view.

Landing (`WorldMap_TryLand`, `WorldMap_LandAndEnterField`) sets the door variables
(`mapId`, `doorTargetX/Y`, `doorMode`) and jumps back into the field loop
(`Field_RestartMainLoop`).

## Other subsystems here

- **Screen effects** (`8B05-8C78`): `Fade_Out`, `Fade_In`, `Fade_OutFast` set
  `fadeTarget`, `fadeDelay`; `Screen_UpdateEffects` steps `brightness` (written to
  `INIDISP` by every NMI), mosaic, flash and the colour-math timer (`screenEffects` bits).
- **Joypad** (`939F-9550`): `Joy_ReadHardware` reads up to three pads (multitap aware,
  through CF:FE00), `Joy_RemapButtons` applies `controllerConfig`, `Joy_Poll` builds
  `joypadHeld` and `controllerNewButtons` (one byte per controller: A X L R B Y Select
  Start). A multitap change calls `Controller_ToggleCharacterFar`.
- **World map row unpacker**: `WorldMap_InstallUnpacker` copies `WorldMap_RowUnpacker`
  (`C0:9A60`, 64 bytes) to `$0B00`; `WorldMap_UnpackRow` patches its two operands and
  calls it with D = `$0B00` (formats: `docs/handoff/maps.md`).

## RAM

Unscoped names (used by every mode): `hdmaenShadow` `$2C`, `rowDrawRequest` `$2E`,
`columnDrawRequest` `$2F`, `screenEffects` `$E2`, `fadeDelay`/`fadeDelayReload`
`$E4/$E5`, `brightness` `$E6`, `fadeTarget` `$E7`, `joypadPrevious` `$E9`,
`frameCounter` `$F4`, `effectCounter` `$1057`, `colourMathTimer` `$105A`.
The flight variables (`flightX/Y`, `flightHeading`, `flightAltitude`, the Mode 7
matrix and auto-flight state, about 70 bytes of direct page) have `scope=worldMap`,
because the field uses the same bytes for other things; `context.txt` gives the world
map ranges that scope.

## Tracer notes (for the tools owner)

- `C0:96B2-983A`: shadow window shape tables, decoded as code (tier-2 routines `96B2`,
  `96B4`, `96B6`, `96B8`).
- `C0:9DC5-9DE9`: Flammie pose table, decoded as code (tier-2 `9DC5`, `9DC7`).
- `C0:87A0`, `C0:8B5D`: lone `rts` bytes reached by no code.
- `C0:835E` / `C0:8362` are `jml` data copied to RAM; they are never executed in ROM.
- `C0:A062-A462` is data.

## Left automatic

`87A0`, `8B5D` (stray `rts`), `8E91` (13 bytes in front of `WorldMap_StartDirectFlight`,
not understood), `8FF3` (copies `7E:E800` to `7E:EC00`; purpose not settled), and the six
data pseudo-routines above.

## Notes

- `C0:87D9` and `C0:87DC` both write `WOBJSEL` (the second write wins).
- `WorldMap_TryLand` uses `screenEffects` bits 7 / 6 as landing permission for the tile
  ranges `$A0-$AE` / `$AF` (landing bit table at `C6:7600`).
