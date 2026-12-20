# Module `engine_7` (C2:A000-C2:D411)

Runs in mirror bank `$02`, D = `$0000` (no routine changes D). Code ends at `C2:D057`; the
rest up to `D411` is data (`Field_FlashTileGraphics` at `D057`, untraced bytes after it).
A collection of field and world-map helpers that grew at the end of bank `$C2` after the
object set-up interpreter (`C2:0000-A000`). All 118 routines are named (name-j).

| Range | Content | Proposed file |
|---|---|---|
| `A000-A2E8` | tileset unpacking (`Tileset_*`; format in `docs/formats/maps.md`) | `map/tileset.s` |
| `A2E8-A6C5` | actor state clear, slot search and clone, piece morphs, `AnimScript_SkipCommand` | `actor/slots.s` |
| `A6C5-A801` | scroll presets and wave scroll | `field/scroll_preset.s` |
| `A801-A943` | globe / flat-map markers, world-map music | `world/markers.s` |
| `A943-AB54` | character selection tests, start-up state, display settings, sprite palette save | `field/state.s` |
| `AB54-AD52` | mirrored pieces, swing arc pieces | `actor/pieces.s` |
| `AD52-AFD0` | world-map HDMA, marker sprites, OAM init, animation speed table, horizon curve | `world/hdma.s` |
| `AFD0-B091` | weapon reload, attack charge reset, `Party_StopIfIdle` | `party/state.s` |
| `B091-B49C` | the roaming world-map sprite, 3-D projection, OAM piece lists | `world/roamer.s` |
| `B49C-BAD6` | item effect start, trigger tiles, controller tests, PPU reset, dash, marker graphics | `field/misc.s` |
| `BAD6-BF1D` | map palette animation (cycles, blends) | `map/palette_anim.s` |
| `BF1D-C757` | weapon trails: start, move, hit test, homing, tile triggers, drawing | `actor/weapon_trail.s` |
| `C757-C976` | entity flag condition, per-frame dialogue call, tint fades | `field/fade.s` |
| `C976-CEC1` | circle-window ("iris") effect with sparkles | `fx/iris.s` |
| `CEC1-D057` | split-screen map set-up, marker tile flash on map change | `map/split_screen.s` |

## Entry points

- Reset / file load: `Ppu_ResetRegisters` (`B5E7`), `Field_ResetState` (`AA17`).
- Field frame: `Dialogue_RunFrame` (`C786`), `PaletteAnim_Update` (`BAD6`),
  `Party_HandleDashInput` (`B665`), `WeaponTrail_UpdateAll` (`C221`), `WeaponTrail_DrawAll`
  (`C3C1`); phase task `Palette_StepTint` (`C820`).
- Map load: `Tileset_Load` (`A000`), `Map_ApplyScrollPreset` (`A6C5/A6C9`),
  `PaletteAnim_Setup` (`BC7E`), `Map_AddTriggerTileLayer1/2` (`B517/B55A`),
  `SplitScreen_Setup` (`CEC1`), `Field_FlashMarkerTiles` (`CFB8`).
- Animation: `WeaponTrail_Start` (command `$FB`), `AnimScript_SkipCommand`,
  `AnimScript_LoadSpeedTable` (fills `animSpeedTable` for commands `$8F-$AA`).
- Objects: `Object_CheckFlagCondition` (`C757`, spawn condition; event VM too),
  `Object_FindFreeOrOffscreenSlot` / `Object_CloneActor` (AI executor), `Actor_ClearMotionState`.
- World map: `WorldMap_OrbitRoamingSprite` (`WorldMap_Run`), `WorldMap_PushRoamingSprite`
  (`WorldMap_HandleButtons`), `WorldMap_DrawRoamingSprite` (`World_BuildOam`),
  `World_LoadMarkerGraphics`, `WorldMap_PlayMusic`.
- Event VM: `IrisEffect_Run` (from `Event_OpIncFlag`), `Palette_SaveForFade` (`C1:ED35`).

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

## Original oddities

- `C2:C7A1-C7A4` (`Dialogue_RunFrame`): `lda lastDoor / bne` to the next instruction.
- `AnimScript_SkipCommand` treats `$FB-$FE` as 4-byte commands, `AnimScript_Run` as 1 byte.

## Not understood

- What the roaming world-map sprite is in the game (only seen in code: it orbits Flammie
  while `flightMode` bit 6 and contact at low altitude enters destination `$0A`).
- Piece morph details (`A407-A69C`) and the swing arc fields `+$114-$117`, `+$126`.
- Palette animation entry layout beyond the counters at `+2/+3` (`BB0F`, `BD8D`).
- `Item_BeginUseEffect`: the saved action state at `+$128-$135` and what restores it.
- Where `C2:D077-D411` is read (no static reference found).
