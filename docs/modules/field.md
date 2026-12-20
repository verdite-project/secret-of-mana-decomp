# Module `field`

The field (map) mode: main loop, pad input, doors, NMI/IRQ, map scrolling and pieces, trigger tiles, camera, spawning, tilesets, tile animation, collision, HUD, layer scroll and display settings, palette animation, screen effects, opening menus from the field.

Files (ranges and contents: `docs/layout.md`):

- `src/field/bg3_scene.s` (`C0:A462-C0:A5CC`): BG3 picture overlay
- `src/field/main_loop.s` (`C0:B03F-C0:B4FE`): field main loop and frame phases, attack charge
- `src/field/input.s` (`C0:B4FE-C0:B9B6`): map change, pads to actors, action buttons
- `src/field/doors.s` (`C0:B9B6-C0:BCF3`): door walks and transitions, map load, interrupt vectors
- `src/field/nmi.s` (`C0:C059-C0:C45D`): field NMI and IRQ, HUD and tile uploads
- `src/field/map_scroll.s` (`C0:C45D-C0:CB90`): map header, NPC palettes, scroll requests, row and column building
- `src/field/map_pieces.s` (`C0:CB90-C0:D1FE`): map frames and pieces, piece token decoder, trigger tiles
- `src/field/camera.s` (`C0:DA6E-C0:DCDC`): camera scrolling, layer auto-scroll
- `src/field/spawn.s` (`C0:DCDC-C0:E1A8`): entity lists, spawn windows, object init
- `src/field/tile_anim.s` (`C1:B033-C1:B729`): tile animation set-up (two kinds)
- `src/field/collision.s` (`C1:B729-C1:BFE0`): sidestepping, step tests against map tiles
- `src/field/tile_anim_update.s` (`C1:BFE0-C1:C583`): tile animation update and frame building
- `src/field/menu_call.s` (`C1:CB38-C1:CD4E`): opening a menu from the field (sprite palette remap), camera state save and restore
- `src/field/hud.s` (`C1:E0D7-C1:E753`): HUD rebuild and icon sprites, attack animation choice
- `src/field/tile_graphics.s` (`C1:F403-C1:F828`): tile graphics lists, BG palettes, BG3 tiles
- `src/field/tileset.s` (`C2:A000-C2:A2E8`): tileset loading and metatile unpacking
- `src/field/layer_scroll.s` (`C2:A6C5-C2:A801`): scroll presets of the map header, layer scroll modes and waves
- `src/field/display.s` (`C2:A943-C2:AB54`): next character selection, field state reset, display settings of the map header, sprite palette save/restore
- `src/field/trigger_tiles.s` (`C2:B517-C2:B59D`): copying layer 1 and layer 2 trigger tiles
- `src/field/palette_anim.s` (`C2:BAD6-C2:BF1D`): palette animation and blend steps
- `src/field/screen_effects.s` (`C2:C757-C2:D057`): split screen, palette tint, iris effect, marker tiles

In `C0:A462-D1FE`: Runs in mirror bank `$00`, D = 0 (`context.txt`; the overview screens with `scope=worldMap`). The frame model (which loop, NMI and IRQ
runs when) is in `worldmap.md`; this file covers the field routines in more detail.

In `C1:B033-CD4E`: Runs in mirror bank `$01`.

## BG3 picture overlay

`Map_Load` copies `mapChangeFlags & 3` to `bg3SceneState` (`$52`). While it is nonzero, pads,
AI and C0:DFD4 are held. `Field_UpdateBg3Scene` scrolls BG3 (`bg3ScrollX`) 8 pixels a frame
and `Field_DrawBg3SceneColumn` draws the exposed column of a 24-column picture (tiles
C6:7400, attribute nibbles C6:7520) into 7F:FF00 for the NMI (`bg3SceneVram`). State 1
pans the camera once (`Field_ShiftPartyAndPanCamera`, only on `lastDoor = $80FF`), state 2
ends with the palette set from D2:7E00, states 3-4 scroll out and send the party to the world
map. After the Mode 7 scene the loop restarts with `mapChangeFlags = $83` (state 3). Which
scenes use it is not settled (event data).

## Field loop

See `worldmap.md`, "Field frame". `Field_RunFrame` is the fixed per-frame order;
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

## Attacks

`Field_HandleActionButtons`: B new press -> `Field_TryTalk` (party barrel status cleared by
`Party_ClearBarrelStatus` first); nothing to talk to -> `Character_StartSwing` /
`Actor_StartSwing` (`actionKind = $20`, `chargeGauge = 1`). B held -> `Character_ChargeAttack`
(gauge `chargeGauge` 0-`$2C` per level up to `weaponLevel` / `aiChargeLevel`, HUD gauge and
its two palette colours); released -> `Character_ReleaseCharge` -> `Actor_StartAttack`
(`actionKind = $80`, `attackLevel` = level). AI actions 2 (`Actor_StartAttackFar`) and 3 / 6
(`Actor_StartSwingFar`) reach the same routines.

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

## Entry points

- Map load: `Entity_LoadList` (`C0:DCDC`). Event VM: `Object_Remove` (`C0:E00C`, RTL),
  `Party_GatherToTrigger` (`C0:F025`). Far wrappers for other banks: `Oam_AddPiecesFar`,
  `Oam_RedrawObjectsForMenuFar`, `Oam_ClearFar`, `Object_SetPaletteOffsets3To5Far`,
  `Actor_LoadWeaponGraphicsFar`, `Actor_LoadAttackRecordFar`, `Sprite_ParseFrameFar`,
  `Object_InitMonsterFar`, `Object_InitPaletteAndMonsterFar`.

- Reset / file load: `Ppu_ResetRegisters` (`C2:B5E7`), `Field_ResetState` (`C2:AA17`).
- Field frame: `Dialogue_RunFrame` (`C2:C786`), `PaletteAnim_Update` (`C2:BAD6`),
  `Party_HandleDashInput` (`C2:B665`), `WeaponTrail_UpdateAll` (`C2:C221`), `WeaponTrail_DrawAll`
  (`C2:C3C1`); phase task `Palette_StepTint` (`C2:C820`).
- Map load: `Tileset_Load` (`C2:A000`), `Map_ApplyScrollPreset` (`C2:A6C5/A6C9`),
  `PaletteAnim_Setup` (`C2:BC7E`), `Map_AddTriggerTileLayer1/2` (`C2:B517/B55A`),
  `SplitScreen_Setup` (`C2:CEC1`), `Field_FlashMarkerTiles` (`C2:CFB8`).

- Event VM: `IrisEffect_Run` (from `Event_OpIncFlag`), `Palette_SaveForFade` (`C1:ED35`).

## Tile animation

- Map header byte 0 bit 7: a list at `7F:8000` built by `TileAnim_Setup` / `TileAnim_AddEntry`,
  stepped each frame by `TileAnim_Update`.
- Bit 6: generated animations. Records at `7F:8200`, frames built once into `7F:8400` by
  `TileAnim2_Setup` / `TileAnim2_BuildFrames`, played by `TileAnim2_Update`. Modes 0-7 work on
  8px tiles (row/column shifts, waves via transpose), 8-15 on two-tile 16px frames
  (`TileAnim2_BuildWide*`, mirroring via `TileAnim2_ReverseBits16`).

## Movement

- `Map_TestActorStep` (jsl from `C0:D74F`) splits a move into horizontal, vertical or
  diagonal tests; `Map_TestTileShape*` handle tile shapes. Out: carry set = blocked.
- `Actor_SteerAroundObstacle` (jsl from `C0:EE8C` after 6 blocked frames, counter `$2D`)
  sidesteps along the other axis using `Map_TestSidestep*` / `Map_IsTileSolid`; timer `$0A`.

## State

- RAM: `tintColour` (`$010A`), `tintedPalette` (`7E:BE00`, uploaded by the NMI while
  `paletteAltSource`), `animSpeedTable` (`7E:C700`), `weaponTrails` (`7E:D000`, `$40` per slot:
  three 16-byte records + trail kind at `+$30`), `paletteAnimEntries` (`7E:D200`), and in
  scope `worldMap`: `roamerPhase/X/Y` (`$0126-$012B`), `roamerDriftTimer/Seed` (`$C6/$C7`),
  `roamerContact` (`$CF`).
- Weapon trail record (16 bytes, `7E:D000 + slot * $40 + 16 * k`): `+0` kind (0 = off, 2 and
  `>= 3` special: 3+ home on their target), `+1` direction (bits 0-1) and layer (bit 7),
  `+2/+4` position, `+6/+7` height, `+8` target, `+$0A` angle, `+$0C/+$0E` OAM piece.
- The iris effect uses scratch inside actor slots 7-11 (`7E:F020-F7FF`): window table, circle
  table, 20 sparkle records at `7E:F640`. The split-screen set-up uses `7E:EF00-EFFF`.

## RAM

`cameraSaveState` (`7E:CD00`: camera X1/Y1/X2/Y2, map id) and `cameraSaveBackup`
(`7E:CE00`). Contexts give DB = `$7E` inside the camera routines.

Field direct page names (unscoped, `ram.txt`): map identity and door (`mapId`,
`doorTargetX/Y`, `doorMode`, `mapChangeFlags`, `mapHeaderFlags`, `firstTriggerTile`),
layers (`layer1Width` ... `layer2Origin`), camera and scroll (`cameraX1` ..., `drawnX1`
..., `bg1ScrollX` ..., `shakeOffsetX/Y`, `cameraStepX/Y`), strip buffers (`row1Vram` ...,
`pendingRowFlags`), frame loop (`fieldFramePhase`, `paletteAltSource`, tile and palette
animation counters, `queuedSound`). The world map sets `layer1PixelHeight` (`$C2`) to
`$2000` so the shared wrap code works on the world map too, and writes `$21` to `$2A`
(`paletteAltSource`) in `WorldMap_InitDisplay`; the world map has its own NMI, so the field
meaning of `$2A` does not apply there.

## Bugs / oddities noted

- `TileAnim2_BuildWideRight` (`C1:C195`): the `jsr C1:C357 / bne` loop has no `dex`.

## Not understood

- What the roaming world-map sprite is in the game (only seen in code: it orbits Flammie
  while `flightMode` bit 6 and contact at low altitude enters destination `$0A`).

- Palette animation entry layout beyond the counters at `+2/+3` (`C2:BB0F`, `C2:BD8D`).

## Original oddities

- `C2:C7A1-C7A4` (`Dialogue_RunFrame`): `lda lastDoor / bne` to the next instruction.
- `AnimScript_SkipCommand` treats `$FB-$FE` as 4-byte commands, `AnimScript_Run` as 1 byte.

## Left automatic

Nothing.
