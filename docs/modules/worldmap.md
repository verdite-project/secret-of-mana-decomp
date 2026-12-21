# Module `worldmap`

The world map: flying Flammie over the Mode 7 world, in the perspective view (Mode 1 sky above
the horizon, Mode 7 below) or the overhead view, with its own main loop, NMI and IRQ; the
shadow, the party and Flammie sprites; automatic flights; landing; the two overview screens
(the globe and the flat map) with their position markers; the roaming sprite; and the world-map
graphics, palettes and HDMA. The world map data itself (tiles, rows, landing bits) is in the
fixed banks C6/C7 (module `data`). The frame model shared with the field is described in
[field.md](field.md#the-frame-model).

## Files

| File | Range | What it holds |
|---|---|---|
| `src/worldmap/main.s` | `C0:8038-C0:882B` | `WorldMap_Run`, world map frame, spinning, landing, Flammie control |
| `src/worldmap/nmi.s` | `C0:882B-C0:8B05` | `WorldMap_Nmi`, `WorldMap_Irq`: OAM, tiles, sky columns, PPU registers |
| `src/worldmap/auto_flight.s` | `C0:8C78-C0:900A` | automatic and direct flights |
| `src/worldmap/mode7.s` | `C0:900A-C0:939F` | Mode 7 matrix and perspective tables |
| `src/worldmap/shadow.s` | `C0:9550-C0:9A91` | shadow window and line uploads, the RAM row unpacker |
| `src/worldmap/flammie.s` | `C0:9A91-C0:9DFC` | drawing and animating Flammie, OAM helpers |
| `src/worldmap/party_sprites.s` | `C0:9DFC-C0:A462` | the party drawn on the world map |
| `src/worldmap/globe.s` | `C0:A5CC-C0:ABB3` | the globe overview screen |
| `src/worldmap/flat_map.s` | `C0:ABB3-C0:B03F` | the flat-map overview screen |
| `src/worldmap/graphics.s` | `C1:F828-C1:FB79` | Mode 7 tiles, sprite tiles, palettes, VRAM read-back, party sprite tiles |
| `src/worldmap/party_palettes.s` | `C1:FCF7-C1:FD37` | `World_LoadPartyPalettes`, `Palette_LoadSpriteRow` |
| `src/worldmap/oam.s` | `C1:FDB8-C1:FF3A` | compass tiles, OAM and object sprites |
| `src/worldmap/markers.s` | `C2:A801-C2:A943` | position markers on the globe and flat map, world-map music |
| `src/worldmap/hdma.s` | `C2:ADAA-C2:AEF4` | world map HDMA, marker sprites and tiles, OAM buffers |
| `src/worldmap/horizon_hdma.s` | `C2:AF7D-C2:AFD0` | `WorldMap_BuildHorizonHdma`, `Math_SquareDiv144` |
| `src/worldmap/roaming.s` | `C2:B091-C2:B49C` | the roaming sprite, piece lists, point projection |
| `src/worldmap/marker_graphics.s` | `C2:B75E-C2:BAD6` | marker graphics loader |

The C0 files run in mirror bank `$00`: the code reaches the PPU and low RAM with absolute
addresses and D = 0. The world map ranges have no `DB=` context, so their data is read through
`.loword(Label)` operand overrides (`operands.txt`).

## Entry and exit

- Entered from `Field_UpdateMapChange` (`field`) when `mapChangeState` bit 7 is set (Flammie
  takes off). `WorldMap_Init` clears the direct page, sets the BG registers and the IRQ position,
  loads graphics (`World_LoadGraphics`), draws the first view (`WorldMap_DrawInitialView` through
  the RAM unpacker), installs the NMI and IRQ trampolines (`WorldMap_InstallInterruptVectors`),
  the shadow window, and fades in.
- Landing (`WorldMap_TryLand`, `WorldMap_LandAndEnterField`) sets the door variables (`mapId`,
  `doorTargetX/Y`, `doorMode`) and enters the field main loop (`Field_RunMainLoop`;
  `WorldMap_UpdateSpinAndSound` jumps to `Field_RestartMainLoop`). `WorldMap_TryLand` uses
  `flightMode` bits 7 / 6 as landing permission for the tile ranges `$A0-$AE` / `$AF` (`WorldMap_LandingBits`, `C6:7600`).
- Other entry points: `WorldMap_PlaceRoamingSprite` (`C2:B0D7`, once from `WorldMap_Run`),
  `WorldMap_PushRoamingSprite` (`WorldMap_HandleButtons`), `WorldMap_DrawRoamingSprite`
  (`World_BuildOam`), `World_LoadMarkerGraphics`, `WorldMap_PlayMusic`.

## World map frame (`WorldMap_Run`, `C0:8038`)

Every frame: `Screen_UpdateEffects`; `WorldMap_UpdateFlight` (turning, altitude, speed,
movement); `WorldMap_PrepareLineUploads`; `WorldMap_UpdateMode7` (matrix and perspective HDMA
tables); `WorldMap_UpdateShadowWindow`; `WorldMap_DrawFlammie`; `World_BuildOam`;
`WorldMap_PollLeaderPads`; `WorldMap_UpdateViewFade`; `WorldMap_UpdateSpinAndSound`; then
`nmiRequest = $81` and wait.

`WorldMap_Nmi` (`C0:88CF`): `INIDISP` = brightness, OAM and tile uploads, the sky columns, the
requested map rows and columns (`WorldMap_NmiUploadLines`), PPU registers (`WorldMap_NmiSetPpu`:
Mode 1 at the top of the frame, scroll, window), palette and the window HDMA
(`WorldMap_NmiPaletteAndWindow`), brightness. `WorldMap_Irq` (`C0:8A4B`) switches to BGMODE 7 at
`horizonLine` in the perspective view.

## Overview screens

The globe (`Globe_Run`) and the flat map (`FlatMap_Run`) are entered from the flight (Start,
`WorldMap_HandleButtons`); L/R switch between them and B returns. Both keep the flight's
`nmiVector` on the stack and put it back on exit. They use the flight variables (heading through
`WorldMap_Turn`, velocity through `WorldMap_CalcVelocity`, `m7Cos` / `m7Sin`, position), so their
context is `D = 0`, `scope=worldMap`. Their position markers are drawn by `markers.s` and
`hdma.s`.

## The world map rows

The map is stored as byte-RLE rows (the high tile nibbles come from `WorldMap_TileHighNibbles`) in the fixed area `C6:7D80-C7:5000`: pointer
words at `C6:8000` with bank bits at `C6:7FC0` (format: [maps.md](../formats/maps.md)).
`WorldMap_InstallUnpacker` copies `WorldMap_RowUnpacker` (`C0:9A60`, 64 bytes) to `$0B00`;
`WorldMap_UnpackRow` patches its two operands and calls it with D = `$0B00` (the raw `jsr $0B00`
in the source). Because the rows are read by this RAM code through computed addresses, the area
cannot move ([relocation.md](../relocation.md#areas-that-stay-fixed)).

## RAM

- The flight variables (`flightX/Y`, `flightHeading`, `flightAltitude`, the Mode 7 matrix and
  auto-flight state, about 70 bytes of direct page) have `scope=worldMap`, because the field uses
  the same bytes for other things; `context.txt` gives the world map ranges that scope
  (`db/modules/worldmap/ram.txt`).
- Also scoped `worldMap`: `shadowWindowState` (`$2D`), `matrixSigns2` (`$4D`), `shadowLineHigh`
  (`$4F`), `shadowHdmaTable` (`$1820`), `shadowWindowLines` (`$1830`), and the roaming sprite's
  `roamerPhase/X/Y` (`$0126-$012B`), `roamerDriftTimer/Seed` (`$C6/$C7`), `roamerContact` (`$CF`).
- `arrivalTiles` (`7E:E800`) / `arrivalTilesShown` (`7E:EC00`), with a `DB = $7E` context for
  `WorldMap_RevealArrivalByte`.
- The field name at `$2A` (`paletteAltSource`) is written raw where the world map writes that
  byte (`$21`; no reader found in the world map); `$9D` is `partyFramePtr+1` there. `$C2`
  keeps `layer1PixelHeight`: the world map sets the wrap height `$2000` for shared code.
- Constants: `SCREEN_FX_*`, `NMI_REQUEST_*`; the world map's `$81` is
  `NMI_REQUEST_MODE7_LINES|NMI_REQUEST_FRAME`.

## Data and formats

Typed in `data.txt` and marked `notcode`:

| Label | Range | Reader |
|---|---|---|
| `WorldMap_NmiTrampoline` / `WorldMap_IrqTrampoline` | `C0:835E-8366` | `jml` opcode byte + `ptr24`; copied to `nmiVector` |
| `WorldMap_WindowHdmaParams`, `WorldMap_ShadowHdmaParams` | `C0:8AF8`, `C0:9594` | 8 bytes each to DMAP7 (4-5 unused bytes follow each) |
| `WorldMap_ShadowCentreTables` (3 x 16), `WorldMap_ShadowScaleTables` (4 x 16), `WorldMap_ShadowLineByAltitude` (24), `WorldMap_ShadowWidthTables` (16 x 16) | `C0:96B2-983A` | `WorldMap_UpdateShadowWindow` |
| `WorldMap_FlammiePart5Frames`, `WorldMap_FlammieBobTable`, `WorldMap_FlammieAnimStart`, `WorldMap_FlammiePoseTable` (6 x 6) | `C0:9C1B`, `C0:9CD9`, `C0:9CE9`, `C0:9DC5` | Flammie sprite routines |
| `WorldMap_OverheadPart5Frames`, `WorldMap_OverheadSwayTable`, `WorldMap_FlammieFramePtrs`, `WorldMap_FlammieFrames`, `WorldMap_OverheadFramePtrs`, `WorldMap_OverheadFrames` | `C0:A062-A462` | perspective and overhead part drawers (`misc` codec) |
| `Globe_NmiTrampoline`, `FlatMap_NmiTrampoline` | `C0:A646`, `C0:AC22` | `jml` + `ptr24` |
| `Globe_ArcsinTable` | `C0:A798` | arcsin(i/64) in 384/pi units |
| `Globe_ColourHdmaParams` / `Globe_ColourHdmaTable` / `Globe_ColourValues` | `C0:A92A-A961` | COLDATA through indirect HDMA |
| `Globe_RowScaleTable` | `C0:A961` | 256/sqrt(1-(i/64)^2) |
| `Globe_ArcsinSineIndex` | `C0:AB73` | arcsin in sine-table steps |
| `WorldMap_UnusedRts1`, `Screen_UnusedRts`, `WorldMap_UnusedRts3` | `C0:87A0`, `C0:8B5D`, `C0:8E91` | none (stray `rts` bytes) |

The Flammie frame entries are named by index: entry e of `WorldMap_FlammieFramePtrs` /
`WorldMap_OverheadFramePtrs` is `WorldMap_<View>Part<e/4><Pose>`, because the part drawers read
the table at `+8 * part` indexed by `flammiePose` (0 straight, 2 turning left, 4 turning right, 6
backwards).

World map tiles, rows, palettes and the compass tiles (`Gfx_WorldMapCompassTiles`, `C7:FB00`,
uploaded by `WorldMap_UploadCompassTiles`): [maps.md](../formats/maps.md),
[graphics.md](../formats/graphics.md).

## Notes

- `Screen_ForceBlank` writes `WOBJSEL` twice (`C0:87D9` and `C0:87DC`; the second write wins).
- What the roaming sprite is in the game is not settled from the code: it is placed once relative to
  Flammie when the map starts (`WorldMap_PlaceRoamingSprite`), it is drawn and drifts only while
  `flightMode` bit 6 is set, and contact at low altitude enters destination `$0A`.
- `WorldMap_ProjectPoint` and `WorldMap_OrbitStep` never ran in the emulator coverage runs.
