# Module `actor`

Actors (records of 7E:E000): movement, drawing and OAM, animation and animation scripts, weapon pieces, sprite tile streaming, frame tiles and tile expansion, palette cycles, piece morphs, swing arcs, weapon trails.

Files (ranges and contents: `docs/layout.md`):

- `src/actor/movement.s` (`C0:D1FE-C0:DA6E`): object movement, Z speed, ground effects, collision moves
- `src/actor/draw.s` (`C0:E1A8-C0:EB02`): clearing and drawing objects, OAM pieces, shadows, draw-list sort
- `src/actor/weapon_pieces.s` (`C0:F1AE-C0:F4AB`): building weapon sprite pieces
- `src/actor/animation.s` (`C0:F4AB-C0:FB8F`): animation update, frame parsing, animation scripts, weapon piece decoding
- `src/actor/objects.s` (`C0:FB8F-C0:FFB0`): object update and animation per group
- `src/actor/sprite_pieces.s` (`C1:924C-C1:950D`): mirrored pieces, refresh flags
- `src/actor/sprite_stream.s` (`C1:950D-C1:A185`): sprite tile streaming for characters and object 3
- `src/actor/sprite_stream_objects.s` (`C1:A185-C1:B033`): sprite tile streaming for objects 4 to 11
- `src/actor/expand_tiles.s` (`C1:C583-C1:C9F1`): tile expansion with the three colour sets
- `src/actor/palette_cycle.s` (`C1:C9F1-C1:CB38`): character palette cycles, actor palette restore, attack reset, stopping motion, the far animation-script command entry
- `src/actor/anim_script.s` (`C1:D42A-C1:D942`): box overlap test, animation-script commands, sound pan
- `src/actor/frame_tiles.s` (`C1:FB79-C1:FCF7`): loading and DMAing the tiles of an actor's animation frame, frame pieces
- `src/actor/piece_morph.s` (`C2:A2E8-C2:A6C5`): motion reset, slot cloning, piece morphs
- `src/actor/swing_arc.s` (`C2:AB54-C2:ADAA`): mirrored piece lists, weapon swing arcs
- `src/actor/weapon_trail.s` (`C2:BF1D-C2:C757`): weapon trails (thrown and whip weapons): movement, hits

In `C0:D1FE-FFB0`: Runs in mirror bank `$00`, D = `$0000`; most routines run with DB = `$7E` (set by the field
tasks that call them). The field **actor engine**: moving, spawning, drawing and animating
the 12 actor slots (`actors`, `7E:E000 + $200 * n`; 0-2 characters, 3-11 map objects).

## Entry points

- Field frame (`Field_RunFrame`, field): `Field_MoveActors` (`C0:D5C0`), `Party_UpdateFrame`
  (`C0:EB06`: characters, followers, objects), `Object_DrawAll` (`C0:E38E`), `Camera_ApplyStep`
  (`C0:DA81`, from `C0:D1FB`), `Layer_AutoScroll` (`C0:DB1E`).
- Field phase tasks (`Field_RunPhaseTask`): `Field_AnimateParty` (`C0:F4AB`),
  `Field_AnimateObjectsGroup1-3` (`C0:FC8C/FCB5/FCDE`), `Party_BuildWeaponPiecesSlots12` (`C0:F1AE`).

- Animation: `WeaponTrail_Start` (command `$FB`), `AnimScript_SkipCommand`,
  `AnimScript_LoadSpeedTable` (fills `animSpeedTable` for commands `$8F-$AA`).
- Objects: `Object_CheckFlagCondition` (`C2:C757`, spawn condition; event VM too),
  `Object_FindFreeOrOffscreenSlot` / `Object_CloneActor` (AI executor), `Actor_ClearMotionState`.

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
  actor's `spritePieceBuffers` (`7E:C000`, `$C00`); see the hand-off.

## Animation

`Actor_UpdateAnimation` / `AnimScript_Run`: the script format and command set are in
`docs/formats/animation-scripts.md`. `Sprite_ParseFrame` (`C0:F645`) turns a frame record
(banks `$D2`/`$D3`) into OAM pieces and tile stream entries (gfx hand-off). Weapon sprites
are separate piece lists (`weaponPieceTable`, bank `$D4`) decoded by
`Actor_BuildWeaponPieces` / `Actor_DecodeWeaponPieces` (half-scale and mirrored by flags).

## Sprite streaming (D = `$4300`)

`Sprite_StreamTiles` picks one of three handler tables by map mode (`mapEntityMode`
bit 7 = 3-object maps, `$5C` bit 7 = alternate mode) and DMAs the characters' and objects'
frame and effect tiles listed in `tileStreamList`. DMA registers are bound with operand
overrides (`z:<A1TL4` etc.).

## Actor record

`actors` = `7E:E000`, 12 records of `$200` bytes (0-2 the characters). Fields with clear
evidence are in `structs.txt` (`Actor`: position, speeds, facing, screenX, animation list
and step, controller mask, type record and derived tile base/bank, palette row, AI action,
type id, HP/MP). Operand overrides turn `a:$E0xx,x` into
`.loword(actors+Actor::field)`; they are generated from the struct by
`build/name-a/genops.py` (scratch, not in git): rerun it if fields are added.
Many other offsets are used (`$0B`, `$11`, `$1C`, `$30`, `$43`, `$63`, `$83`, `$8A`,
`$8E`, `$100-$10C`, ...) but their meaning is not settled.

## Original bugs / oddities

- `C0:E37B` (`Oam_Clear`): `lda #$01` followed by `stz oamHighBit`; the load is unused.
- `C0:E1B5/E1B8` (`Object_ClearAll`): the same store twice in the clear loop.

## Not understood (left automatic)

- `C1:BC2C`: unreferenced (horizontal then vertical step test).
- `C1:CAE7`: unreferenced (menu object redraw + spell effect + OAM clear).
- `C1:C9F1`: sets palette `$8D` when `$100` bit 3 is set; caller's purpose unknown.

- Piece morph details (`C2:A407-A69C`) and the swing arc fields `+$114-$117`, `+$126`.

## Bugs / oddities noted

- `C1:CB12` (`AnimScript_ExecCmdFar`) shows as not reached although the stub `C1:8003`
  (called with jsl) jumps to it.
