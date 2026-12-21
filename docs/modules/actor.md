# Module `actor`

The actor engine of the field: moving, drawing and animating the 12 actor slots (`actors`,
`7E:E000 + $200 * n`; slots 0-2 are the characters, 3-11 map objects and monsters). It holds
movement with Z speed and ground effects, drawing into OAM with shadows and a sorted draw list,
the animation update and the animation-script interpreter, sprite frame parsing, weapon sprite
pieces, streaming of sprite tiles to VRAM, tile expansion with colour sets, palette cycles,
starting an attack or swing (for the pad and the AI alike), the per-frame combat gate that applies
the result of `Combat_UpdateActor` to an actor, type records and sprite palettes, piece morphs, weapon swing arcs and weapon trails. When `objectSetupMode` is set, map objects
belong to the set-up object engine instead (module `object`).

## Files

| File | Range | What it holds |
|---|---|---|
| `src/actor/attack.s` | `C0:B21C-C0:B31F` | `Actor_StartAttack`, `Actor_StartSwing` (far entries for the AI; the pad's `Character_ReleaseCharge` and `Character_StartSwing` fall into them), `Hud_ClearCharacterRecord`, `Actor_SetPaletteCycleOn` |
| `src/actor/movement.s` | `C0:D1FE-C0:D5ED` | `Actor_MoveAll`, object movement, Z speed, ground effects, movement animation |
| `src/actor/move_tiles.s` | `C0:D74F-C0:D962` | `Actor_CheckTargetTile` (the step against the map tiles), `Actor_ApplyMove`; used by objects and characters |
| `src/actor/draw.s` | `C0:E1A2-C0:EB06` | clearing and drawing objects (`Object_DrawAll`), OAM pieces, shadows, draw-list sort, far wrappers, `Sprite_ParseFrameFar`, `Object_SetPaletteOffsets3To5Far` |
| `src/actor/palette_cycle_step.s` | `C0:ED08-C0:EE8C` | `Actor_StepPaletteCycle`, `Actor_StepPaletteCycle2` (characters and objects), `Palette_RotateColours` |
| `src/actor/weapon_pieces.s` | `C0:F1AE-C0:F4AB` | building weapon sprite pieces |
| `src/actor/animation.s` | `C0:F4AB-C0:FB8F` | `Actor_UpdateAnimation`, `Sprite_ParseFrame`, `AnimScript_Run`, weapon piece decoding |
| `src/actor/objects.s` | `C0:FB8F-C0:FFB0` | object update and animation per group (`Object_AnimateGroup1-3`) |
| `src/actor/combat_gate.s` | `C1:8089-C1:810E` | `Actor_UpdateCombatIfActive`, `Actor_RunCombatUpdate`: the combat link (see [magic.md](magic.md#combat-link)) |
| `src/actor/sprite_pieces.s` | `C1:924C-C1:950D` | mirrored pieces, refresh flags |
| `src/actor/sprite_stream.s` | `C1:950D-C1:A185` | `Sprite_StreamTiles`: tile streaming for the characters and object 3 |
| `src/actor/sprite_stream_objects.s` | `C1:A185-C1:B033` | sprite tile streaming for objects 4 to 11 (3 to 11 on 9-object maps) |
| `src/actor/expand_tiles.s` | `C1:C583-C1:C9F1` | tile expansion with the three colour sets |
| `src/actor/palette_cycle.s` | `C1:C9F1-C1:CB38` | character palette cycles, actor palette restore, attack reset, stopping motion, `AnimScript_ExecCmdFar` |
| `src/actor/anim_script.s` | `C1:D42A-C1:D942` | box overlap test, animation-script commands, sound pan |
| `src/actor/type_records.s` | `C1:DFCF-C1:E06F` | `Object_LoadTypeRecord`, `Actor_LoadPalette` and their far entries |
| `src/actor/frame_tiles.s` | `C1:FB79-C1:FCF7` | loading and DMAing the tiles of an actor's animation frame, frame pieces |
| `src/actor/piece_morph.s` | `C2:A2E8-C2:A6C5` | motion reset, slot cloning, piece morphs |
| `src/actor/swing_arc.s` | `C2:AB54-C2:ADAA` | mirrored piece lists, weapon swing arcs |
| `src/actor/anim_speed_table.s` | `C2:AEF4-C2:AF7D` | `AnimScript_LoadSpeedTable` (called by `Party_InitForMap`) and `AnimScript_SpeedTableRom`, the speeds of the animation-script move commands |
| `src/actor/weapon_trail.s` | `C2:BF1D-C2:C757` | weapon trails (thrown and whip weapons): movement, hits |

The C0 files run in mirror bank `$00`, D = `$0000`; most routines run with DB = `$7E` (set by the
field tasks that call them).

## Entry points

- Field frame (`Field_RunFrame`, `field`): `Actor_MoveAll` (`C0:D5C0`), `Object_DrawAll`;
  `Party_UpdateFrame` (`party`) animates characters, followers and objects.
- Field phase tasks (`Field_RunPhaseTask`): `Actor_AnimateParty` (`C0:F4AB`),
  `Object_AnimateGroup1-3` (`C0:FC8C` / `FCB5` / `FCDE`, slots 3-5, 6-8, 9-11),
  `Actor_BuildWeaponPiecesSlots12` (`C0:F1AE`).
- Animation: `WeaponTrail_Start` (animation command `$FB`), `AnimScript_ExecCmdFar` (`C1:CB12`,
  through the `magic` stub `Stub_AnimScript_ExecCmdFar` `C1:8003`).
- Objects: `Object_FindFreeOrOffscreenSlot` / `Object_CloneActor` (from the AI action code,
  `Ai_RunAndApplyAction`); `Actor_ClearMotionState` (from `Party_InitCharacter`).
- Far wrappers in `draw.s` for other banks: `Oam_AddPiecesFar`, `Oam_RedrawObjectsForMenuFar`,
  `Oam_ClearFar`, `Actor_LoadWeaponGraphicsFar`, `Actor_LoadAttackRecordFar`.
- `WeaponTrail_UpdateAll` (`C2:C221`, per actor from `Party_UpdateCharacter` and `Object_UpdateOne`)
  and `WeaponTrail_DrawAll` (`C2:C3C1`, from `Object_UpdateScreenPos`).

## Animation and sprite frames

`Actor_UpdateAnimation` / `AnimScript_Run` run the animation scripts; the script format and
command set are in [animation-scripts.md](../formats/animation-scripts.md).
`AnimScript_LoadSpeedTable` (in `actor/anim_speed_table.s`) fills `animSpeedTable` (`7E:C700`) for
commands `$8F-$AA`. `Sprite_ParseFrame` (`C0:F645`) turns a frame record (banks `$D2` / `$D3`)
into OAM pieces and tile stream entries ([graphics.md](../formats/graphics.md)). Weapon sprites
are separate piece lists (`weaponPieceTable`, bank `$D4`) decoded by `Actor_BuildWeaponPieces` /
`Actor_DecodeWeaponPieces` (half-scale and mirrored by flags).

## Sprite streaming (D = `$4300`)

`Sprite_StreamTiles` picks one of three handler tables by map mode (`mapEntityMode` bit 7 =
3-object maps, `objectSetupMode` bit 7 = alternate table) and DMAs the characters' and objects' frame and
effect tiles listed in `tileStreamList`. The DMA registers are bound with operand overrides
(`z:<A1TL4` etc.). The tile pools are in the fixed banks D4-DA: the type records give the first
tile as a 64-byte unit number and a bank, so those banks cannot move
([relocation.md](../relocation.md#areas-that-stay-fixed)).

## The actor record

`actors` = `7E:E000`, 12 records of `$200` bytes. `struct Actor` (`db/global/structs.txt`) holds
the fields with clear evidence: position, speeds, facing, screen position, animation list and
step, controller mask, type record and derived tile base and bank, palette row, AI action, type
id, HP and MP, and the fields added by this module (`slotState`, `layerFlags`, `frameChanged`,
`displayFlags`, `hideTimer`, `animId`, `animScriptPos/Start`, `actionKind`, `frameFlags`,
`animKey`, `entityOffset`, `shakeTimer`, `animStepActive`, `entityFlags`, `triggerTile`,
`weaponTrailActive`, `attackAnimTable`, `weaponPieceTable`, `frameFlip`, `shadowSize`, `oamAttr`,
`colorCycle`, `colorCycle2`, `attackRecoveryTimer`). Operand overrides turn `a:$E0xx,x` into
`.loword(actors+Actor::field)`. Other offsets used here are fields too (`$0B`, `$11`, `$1C`,
`$30`, `$43`, `$63`, `$83`, `$8A`, `$8E`, `$100-$10C`: `layerFlags`, `animId`,
`actionKind`, `animKey`, `offscreen`, `dashGaugeFlags`, `framePieceCount`, `frameTile`,
`groundAttr`, `colorCycle`, `colorCycle2`, the `pendingSpell*` fields).

## RAM and structures

- `objectSetupMode` (`$5C` bit 7: map objects belong to the set-up interpreter at `C2:0000`, which
  takes over move, draw and animate through its far entries `Setup_UpdateObjectsFar` `C2:0003`,
  `Setup_DrawObjectFar` `C2:0006`, `Setup_DrawAllFar` `C2:000C`), `leaderActor` (`$BA`),
  `entityCount` / `entityScanIndex` (`$BC/$BD`), `oamHighBit` / `oamHighIndex` (`$59/$5A`),
  `drawList` / `drawListUpper` (`$0500/$0540`, 31 words + count), `layerScrollState` (`$0A80`),
  `entityTable` (`7E:C800`, 16 x 48), `entityListCount` / `entityListPointer` (`7E:E800/E802`).
- `entityListCount` / `entityListPointer` lie in actor slot 4's record: the map header leaves them
  there and `Object_ClearAll` reads the pointer before it clears the slots. `entityTable`
  (`7E:C800`) lies inside `spritePieceBuffers` (`7E:C000`, `$C00`).
- Weapon trails: `weaponTrails` (`7E:D000`, `$40` per slot: three 16-byte records + trail kind at
  `+$30`). Record (16 bytes, `7E:D000 + slot * $40 + 16 * k`): `+0` kind (0 = off, 2 and `>= 3`
  special: 3+ home on their target), `+1` direction (bits 0-1) and layer (bit 7), `+2/+4`
  position, `+6/+7` height, `+8` target, `+$0A` angle, `+$0C/+$0E` OAM piece.
- Structures (`db/modules/actor/structs.txt`): `DrawList`, `Tile3bpp`.

## Unused code

`Unused_Map_TestStepBothAxes` (`C1:BC2C`: horizontal then vertical step test) and
`Unused_Spell_RunEffectOverMenu` (`C1:CAE7`: menu object redraw + spell effect + OAM clear) have no
caller.

## Quirks of the original

- `Oam_Clear` (`C0:E37B`): `lda #$01` followed by `stz oamHighBit`; the load is unused.
- `Object_ClearAll` (`C0:E1B5/E1B8`): the same store twice in the clear loop.
- `AnimScript_SkipCommand` treats `$FB-$FE` as 4-byte commands, `AnimScript_Run` as 1 byte.

## Not understood

- `Character_LoadPalette8DIfCycling` (`C1:C9F1`, from `Party_UpdateAttackGauge` when the gauge
  step reaches `$40`) loads palette `$8D` when `colorCycle` bit 3 is set; what that palette looks
  like was not checked.
- Piece morph details (`Sprite_StepPieceMorph` and the code up to `AnimScript_SkipCommand`); the
  swing arc fields are named (`pieceAnimFlags`, `arcSourceOffset`, `pieceAnimCount`,
  `arcPiecesToAdd`, `arcRingIndex`).
