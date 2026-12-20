# Module `engine_3` (C0:D1FE-C0:FFB0)

Runs in mirror bank `$00`, D = `$0000`; most routines run with DB = `$7E` (set by the field
tasks that call them). The field **actor engine**: moving, spawning, drawing and animating
the 12 actor slots (`actors`, `7E:E000 + $200 * n`; 0-2 characters, 3-11 map objects).
All 104 routines are named (name-j).

| Range | Content | Proposed file |
|---|---|---|
| `D1FE-D5C0` | object movement, height, ground effects (conveyor, event tiles, sounds), move animation | `actor/move.s` |
| `D5C0-DCDC` | party movement and collision, screen limits, camera follow and layer auto-scroll | `party/move.s`, `field/camera.s` |
| `DCDC-E324` | map entity list: load, spawn window, spawn as the camera moves, removal, slot clearing | `field/entities.s` |
| `E324-E9F4` | OAM: draw lists sorted by y, frame pieces, shadows, weapon sprites, morphs | `actor/draw.s` |
| `E9F4-EE8C` | weapon graphics, attack records, party frame update, attack gauge, palette cycles | `party/update.s` |
| `EE8C-F1AE` | following the leader, gathering the party before events | `party/follow.s` |
| `F1AE-FD22` | weapon pieces, animation scripts, sprite frame parser, object update / despawn | `actor/anim.s` |
| `FD22-FF24` | `SineQuarterTable` (257 words; also used by banks `$C1`/`$C2`) | `data/sine.s` |

## Entry points

- Field frame (`Field_RunFrame`, engine_2): `Field_MoveActors` (`D5C0`), `Party_UpdateFrame`
  (`EB06`: characters, followers, objects), `Object_DrawAll` (`E38E`), `Camera_ApplyStep`
  (`DA81`, from `C0:D1FB`), `Layer_AutoScroll` (`DB1E`).
- Field phase tasks (`Field_RunPhaseTask`): `Field_AnimateParty` (`F4AB`),
  `Field_AnimateObjectsGroup1-3` (`FC8C/FCB5/FCDE`), `Party_BuildWeaponPiecesSlots12` (`F1AE`).
- Map load: `Entity_LoadList` (`DCDC`). Event VM: `Object_Remove` (`E00C`, RTL),
  `Party_GatherToTrigger` (`F025`). Far wrappers for other banks: `Oam_AddPiecesFar`,
  `Oam_RedrawObjectsForMenuFar`, `Oam_ClearFar`, `Object_SetPaletteOffsets3To5Far`,
  `Actor_LoadWeaponGraphicsFar`, `Actor_LoadAttackRecordFar`, `Sprite_ParseFrameFar`,
  `Object_InitMonsterFar`, `Object_InitPaletteAndMonsterFar`.

## Animation

`Actor_UpdateAnimation` / `AnimScript_Run`: the script format and command set are in
`docs/formats/animation-scripts.md`. `Sprite_ParseFrame` (`F645`) turns a frame record
(banks `$D2`/`$D3`) into OAM pieces and tile stream entries (gfx hand-off). Weapon sprites
are separate piece lists (`weaponPieceTable`, bank `$D4`) decoded by
`Actor_BuildWeaponPieces` / `Actor_DecodeWeaponPieces` (half-scale and mirrored by flags).

## State

- New `struct Actor` fields (global): `slotState`, `layerFlags`, `frameChanged`,
  `displayFlags`, `hideTimer`, `animId`, `animScriptPos/Start`, `actionKind`, `frameFlags`,
  `animKey`, `entityOffset`, `shakeTimer`, `animStepActive`, `entityFlags`, `triggerTile`,
  `weaponTrailActive`, `attackAnimTable`, `weaponPieceTable`, `frameFlip`, `shadowSize`,
  `oamAttr`, `colorCycle`, `colorCycle2`, `attackRecoveryTimer`.
- RAM (`ram.txt`): `objectSetupMode` (`$5C` bit 7: map objects belong to the set-up
  interpreter at `C2:0000`, which takes over move / draw / animate through its far entries
  `C2:0003/0006/000C`), `leaderActor` (`$BA`), `entityCount`/`entityScanIndex`
  (`$BC/$BD`), `oamHighBit`/`oamHighIndex` (`$59/$5A`), `drawList`/`drawListUpper`
  (`$0500/$0540`, 31 words + count), `layerScrollState` (`$0A80`), `entityTable`
  (`7E:C800`, 16 x 48), `entityListCount`/`entityListPointer` (`7E:E800/E802`).
- `entityListCount`/`entityListPointer` lie in actor slot 4's record: the map header leaves
  them there and `Object_ClearAll` reads the pointer before it clears the slots.
- The other low-RAM block that overlaps a wider symbol: `entityTable` (`7E:C800`) is inside
  engine_4's `spritePieceBuffers` (`7E:C000`, `$C00`); see the hand-off.

## Original bugs / oddities

- `C0:E37B` (`Oam_Clear`): `lda #$01` followed by `stz oamHighBit`; the load is unused.
- `C0:E1B5/E1B8` (`Object_ClearAll`): the same store twice in the clear loop.

## Not understood

- Actor bytes used here without a name: `+$1A/$1B` (cleared at an action's end), `+$1D`,
  `+$26` (index into `weaponPieceTable`), `+$29` (forced-move bits), `+$2E` (hit mask for
  trails), `+$32` (despawn request), `+$36/$37` (frame skip; which one reloads is open),
  `+$43`, `+$48/$49` (tile kind from the collision code, and the value commands
  `$8A-$8C/$BC` write: possibly two uses), `+$63`, `+$6E`, `+$8A`, `+$114-$117`, `+$126`.
- `Party_ComputeFollowSpeed` and `Party_FollowLeader`: the exact trail of positions the
  followers use was not followed in detail.
- The ground-effect tile kinds `$20` (probably slippery) and the forced-move bits.
