# Module `object`

The set-up object engine of bank C2. It runs the bosses and scripted map objects (map entity types
`$57-$7F`): a set-up script per type starts them, then each object lives in an actor record and is
driven by its own handler routine. This module holds the engine (frame, records, allocation,
handler dispatch, hit boxes, behaviour, sprite scripts and cells, palette tasks), the set-up script
interpreter, the shared maths and helper library, the scripted-object machinery that runs boss
action lists and action scripts, the projectiles, and the palette rows of the set-up objects.
The per-boss handler code, Aegagropilon's, the boss records and action data and the bosses'
constant pool are in module `bosses` (`src/bosses/`, [bosses.md](bosses.md)).

## Files

| File | Range | What it holds |
|---|---|---|
| `src/object/engine.s` | `C2:0000-C2:0501` | the far-entry stubs and the per-frame object engine |
| `src/object/hit_boxes.s` | `C2:0501-C2:0A47` | strikes, hurt and guard boxes, distances, damage level |
| `src/object/records.s` | `C2:0A47-C2:102B` | stepping, death, spawning, allocation, update and draw of records |
| `src/object/behaviour.s` | `C2:102B-C2:1394` | BG scroll, colour commands, gravity, character contacts, self-drawn objects |
| `src/object/anim.s` | `C2:1394-C2:1A81` | the sprite script (`SetupObj_SetAnimation` .. `SetupObj_RunAnimCommand`) and its commands, nudges, map collision |
| `src/object/sprites.s` | `C2:1A81-C2:21B7` | frame cells, BG blocks, piece lists, OAM |
| `src/object/script.s` | `C2:21B7-C2:26AC` | set-up script interpreter, unpacking to RAM and VRAM |
| `src/object/palette.s` | `C2:26AC-C2:2A59` | palette rows (`Setup_LoadPaletteRow`, `Setup_SetPaletteRow`, `Setup_CopyPaletteRow`), palette tasks and fades |
| `src/object/math.s` | `C2:2A59-C2:300B` | sine, cosine, division, directions and other maths |
| `src/object/tasks.s` | `C2:300B-C2:3372` | random numbers, sound, shadow / explosion / child tasks, target search |
| `src/object/scripted.s` | `C2:3372-C2:3ADB` | scripted objects and action-script opcodes, spell targets, projectile spawn |
| `src/object/effects.s` | `C2:3ADB-C2:3D48` | bursts, canvas, hit registration, `DialogueAnchor_Update` |
| `src/object/projectiles.s` | `C2:98DA-C2:A000` | the boss projectiles |
| `src/object/palette_rows.s` | `C2:F19C-C3:0000` | the palette rows of the set-up objects, an unused grey ramp |
| `src/object/tile_blocks.s` | `DB:F900-DB:F9A8` | tile block upload of the set-up code |

Every far entry sets **DB = `$7E` and D = `$0200`**, so direct-page variables are `7E:02xx`;
M = X = 16 bits (`context.txt`). The code of other modules in `C2:A000-D057` (field, actor, party, world map) runs in mirror bank
`$02` with D = `$0000`; the boss records follow from `C2:D077` (`src/bosses/`).

## Entry points (`JSL C2:00xx`)

| Stub | Body | Caller / use |
|---|---|---|
| `C2:0000` | `Setup_RunMapObjects` | map entry (`Entity_TrySpawn`): script `$61BA`, then `Setup_StartScripts[type-$54]` per entity |
| `C2:0003` | `Setup_UpdateObjects` | per frame while `objectSetupMode` bit 7: `SetupObj_UpdateAll`, pending spell cast |
| `C2:0006` | `Setup_DrawObject` | `Object_Draw` (`actor`) for one record (X = offset from `E000`) |
| `C2:0009` | `Setup_UploadVram` | the NMI (`Sprite_StreamAltObject5`), DB = `$00`: cell DMA, BG frame map, Mode 7, graphics block |
| `C2:000C` | `Setup_DrawAll` | `Object_DrawAll`: self-drawn records (`selfDraw $8C`) |
| `C2:000F` | `Setup_InitGame` | game start: constants `setupZero` / `setupAllOnes`, `SetupRng_Seed`, `Stub_Combat_InitWorkArea` |
| `C2:0012` | `Setup_RunPhase2` | after a full-screen menu (`Screen_ReloadState`): `Setup_Phase2Scripts[type-$54]`, reload palettes, free actor slots 7 and 8 when their handler is `DialogueAnchor_Update` |
| `C2:0015` | `Setup_UpdateContacts` | records 3-5: characters blocked by solid objects |
| `C2:0018` | `Setup_FlagNumberObjects` | when a field ring closes (`ringmenu`): byte `+$61` = 1 for set-up records 3-5 whose `+$60` = `$40` |

Calls out: the C0 stubs (`Stub_Spell_BeginCast`, `Stub_Combat_UpdateActor`,
`Stub_Combat_InitWorkArea`, `Stub_Combat_KillMonster`, `Stub_Stats_LoadAttackRecord`,
`Stub_Stats_InitActor`, `Stub_Spell_CastFar`), `Stub_AnimScript_ExecCmdFar` (for
`Setup_RunAnimCommand`), sound commands, `Lz_DecompressFar`.

## Records

Objects live in actor records 3-11 (`7E:E600 + $200*n`, n = 0-8); busy bytes `setupObjectBusy`
(`7E:0E60`, 9). Records 3-5 are real actors (`Stats_InitActor`, `Combat_UpdateActor`), so the
record shares the `Actor` layout where both use a field. The engine's own fields are
`struct SetupObject` (`db/global/structs.txt`): map position (`mapX/mapY` with sub-pixels, `z`),
speeds, `updateHandler $8E`, `actionHandler $90`, `state $94`, `stateTimer $96`, `flags $98`
(`SETUPOBJ_*`), sprite script (`animScript $9A`, `animPos $9C`, `animDelay $9E`, `framePtr $A0`),
`paletteRows $18`, `params $B0`, `centerYOffset $62`, `shadowSize $A7`, and the three hit boxes
`$C0-$CE` (also in `Actor`). Per-object piece lists are at `setupPieceLists + $80*n`. Bosses overlay
`struct BossObject` on the record.

## Handlers: assignment and dispatch

- `SetupObj_Allocate` (`C2:0D53`): X = handler, Y = flags; writes `updateHandler`. The handler
  comes from the set-up script opcodes `spawn` (`Setup_OpSpawn`) and `spawn_main`
  (`Setup_OpSpawnMain`, operands in the scripts at `C1:61BA`), or from immediates:
  `SetupExplosion_Update` (`SetupObj_SpawnAtRandomOffset`), `SetupChild_Update`
  (`ObjAnim_SpawnChild` and one other site), `SetupObj_PaletteTaskHandler`
  (`SetupObj_SpawnPaletteTask`), `ScriptedObj_Update` (`SetupObj_SpawnFromRecord`).
- `SetupObj_CallHandler` (`C2:0F83`): `lda updateHandler,x / sta $0276 / jmp ($0276)`; the handler
  returns by RTS into `SetupObj_UpdateAll` (`C2:0E21`, traced as a seed): carry set frees the
  record.
- `SetupObj_RunActionHandler` (`C2:11F4`): the same with `actionHandler $90` (from the draw
  routines), skipped during events and dialogue or with `effectState` `$C0`.
- `SetupObj_CallVector` (`C2:0BC9`): `JMP ($020C)` for `deathRoutine $78`.
- Handlers switch on `state` through their own tables (`*_States`, found by the tracer); the
  death routines `SetupObj_CheckDefeated`, `SetupObj_DeathFade`, `SetupObj_DeathExplosions`,
  `SetupObj_DeathFadeWithCall` and `SetupObj_DoNothing` are entries of those tables.
- The eleven `JMP (abs)` sites through RAM (`setupCallVector` `$020C`, `setupWorkPtr` `$0276`,
  `setupScriptArg` `$0233`, `setupScriptPtr` `$0230`) and where their targets come from are listed
  in [relocation.md](../relocation.md#control-flow-checked-in-stage-2d).

## Sprite script

`SetupObj_StepAnimScript`: scripts from `SetupAnim_ScriptTable` (`DB:F9A8`, entry `animScript`).
An even byte starts a frame entry (frame pointer word, delay byte); an odd byte is a command,
dispatched through `ObjAnim_CommandHandlers` (`C2:142E`, by byte & `$FE`): flips, move, jump,
params, sound, frame bank, linked actor control, child spawn, flicker, an actor animation command
on an actor (`Setup_RunAnimCommand`, `C2:3963`).

## Scripted objects and action scripts

`SetupObj_SpawnFromRecord` (`C2:3438`) creates a boss from a 13-word record of
`ScriptedObj_Records` (`D0:BC34`): routines (init, idle, decide, hit), start and hit lists, action
table, shadow, death routine, centre offset, extra states. Its handler `ScriptedObj_Update` steps
through **action lists** (bytes, `$FF` end); each action number selects an **action script** that
`ScriptedObj_RunAction` (`C2:377A`) runs at once to set up the action. The format is in
[action-scripts.md](../formats/action-scripts.md). The lists are named `<Boss>_IdleListNN`,
`<Boss>_AttackListNN`, `<Boss>_HitList...`; lists nothing reads are `Unused_<Boss>_ListNN`.

In the coverage runs `ScriptedObj_Update` (`JMP (ScriptedObj_States,X)` at `C2:3501`) jumped
into `C2:0007`. The state number was not set by any script: a level 8 cast of spell `$18` had
made `SetupObj_RotateColorRange` (`C2:1187`) rotate all of 7E:0600-7F:05FF, which moved the
object's record by two bytes ([original-bugs.md](../original-bugs.md)). The unmodified game can
reach it.

## Tile-block upload (`DB:F900-F9A8`)

`Vram_UploadTileBlocks` is called once by `Setup_RunPhase2` (`C2:01DB`). For each of the `$4D`
bytes of `cellSlotTiles` (`7E:0F55`) without bit 7 it calls `Vram_UploadTileBlock`, which DMAs a
16x16 cell (two 64-byte rows) of a sheet in bank `$7F` at `$2000` to VRAM word address
`$6000 + 16 * SetupObj_CellVramTiles[index]` (`D9:7F35`) and `+$100`, using DMA channels 6 and 7.

## Projectiles

`SetupObj_SpawnProjectile` installs the handler `Projectile_HandlersByKind[kind]` (`DC:E683`, 31
kinds). The eight handlers check the parent's `Actor::status` bit 15 first (dead parent -> free).
Kinds by handler: `ProjectileEffect_Update` 0-2 4-9 16-20 25 26 (effect on the target),
`ProjectileShot_Update` 10-15 (flying shot, 16 directions), `ProjectileColorCycle_Update` 27,
`ProjectileAllEffect_Update` 21-24 (one or all characters), `ProjectileFlash_Update` 3,
`ProjectilePull_Update` 28 (Doom's Wall pull), `ProjectileNoCellTiles_Update` 29,
`ProjectileDrop_Update` 30 (Doom's Wall drop). Parameters:
`struct Projectile` (parent, target record, kind, palette id `Projectile_PaletteIds[kind]`, target
slot; bit 2 of the slot = all characters in turn). Per-kind tables in bank DC:
`Projectile_StartAnims` / `Projectile_HitAnims`, `Projectile_StartSounds` /
`Projectile_HitSounds`.

## Boss identification

The set-up type that installs a handler is the monster id (`assets/tables/monsters.tsv`);
`assets/vm/setup/scripts.oss` gives the script of each type.

| Code | Installed by | Boss |
|---|---|---|
| `bosses/great_viper.s`, `GreatViper_ReleaseTargetQuiet` (`C2:EFBE`) | `GreatViperSegment_States` / `GreatViperTail_States`, record 10 `extraStates` (`GreatViper_ExtraStates`, `C2:ED17`), record 10 script op `$10` (`C2:7A29`) | Great Viper / Dragon Worm (body segments, tail ends, death states) |
| `bosses/wall_face.s` | `spawn_main $1811, code:C27AF4` of types `$58` / `$61` | Wall Face / Doom's Wall: wall, two eyes (`WallFace_EyeTypes`), a caster per eye, an overlay per eye |
| `bosses/lime_slime.s` | `spawn_main $9C11, code:C28455` of types `$6A` / `$7C` | Lime Slime / Dread Slime: slime, Mode 7 body, thrown blobs, palette cycler |
| `bosses/dragon.s` | record 11 (`Dragon_Record`, `C2:F00C`) of `ScriptedObj_Records`, types `$73` / `$75` / `$77` | the three dragons: record routines, action-script routines (ops `$02 $04 $10`), two part records |
| `bosses/mana_beast.s` | `spawn_main $180D, code:C28F33` and `run code:C28F20` of type `$7F` | Mana Beast (Mode 7) and its glow sprite |
| `projectiles.s` | `SetupObj_SpawnProjectile` | the boss projectiles |
| `ColorPulseTask_Update` (`C2:D3F9`) | `spawn $2000, code:C2D3F9` of type `$70` | Kettle Kin: colour pulse task |

Code operands inside the action scripts that point at the boss code (evidence for script use):
record 10 op `$10` -> `GreatViper_ReleaseTarget`; record 11 ops `$02` -> `Dragon_Hover` (6x),
`Dragon_MoveAccelerating`, `Dragon_HoverAndMove` (3x); op `$10` -> `Dragon_SetXSpeedToTarget`,
`Dragon_SetYSpeedToTarget`; op `$04` -> `Dragon_TestNearX`, `Dragon_TestNearY`, `Dragon_TestNear`.
Record 11's `idle` / `decide` / `init` / `death` words -> `Dragon_ChooseIdleList`,
`Dragon_ChooseAttack`, `Dragon_Init`, `Dragon_OnDeath`. Record 10's
`extraStates` table -> `7A56 7A6B 7A82 7AAA 7ABD 7AD0`.

## RAM, structures, constants

- `db/modules/object/ram.txt`: maths scratch `$0246-$026D` (scope `setupMath`), `setupRngTable` /
  `setupRngIndexA/B` (`$0306-$033E`), `setupAnimCommandActor` (`$0362`), `actionListNext`
  (`$0236`), `setupObjectBusy`, `cellSlotTiles` (`7E:0F55`), the `cellUploadQueue`
  (`7E:0E7D`), bank `$7F`: `burstParticles` (`7F:2000`), `setupGfxBuffer` (`7F:6000`).
  `tile_blocks.s` runs in the engine's scope (`scope=setupObj`); its direct-page scratch at
  D = `$0200` is `tileBlockSourceCell` / `tileBlockDestSlot` / `tileBlockRowOffset`.
- Structures: `SetupObject`, `BossObject` (`db/global/structs.txt`; view `tropicallo`: Tropicallo
  keeps saved piece x offsets at `$7A/$7B`, where the scripted objects keep `currentAction`);
  `PaletteTask` (overlay for the palette task's fade states), `BurstParticle`, `Projectile`
  (`db/modules/object/structs.txt`).
- Constants: `ACTION_LIST_*`, `SPELL_TARGETS_*`, `SETUP_RNG_*`, `SETUPOBJ_*`.
- Record-field operands are written `SetupObject::` / `BossObject::` / `PaletteTask::` / `Actor::`
  through `X=` / `Y=` struct contexts (lists such as `BossObject|SetupObject|Actor`); about 17
  overrides are left (pointer walks and `targetSlot` reads).

## Data and formats

- Set-up scripts (`Setup_Scripts`, `C1:61BA-651A` in `data/setup_scripts.s`) and the script
  tables `Setup_StartScripts` / `Setup_Phase2Scripts` (`C2:00EE-019E`): `vm` codec,
  [object-scripts.md](../formats/object-scripts.md).
- Scripted-object records, action lists, action tables and action scripts (`C2:D451-F0xx`, records
  6, 1, 14, 12, 5, 3, 9, 13, 4, 8, 7, 10, 11 in that order) and the constant pool
  `ScriptedObj_ConstPool` (`DC:E000`): `setup` codec,
  [action-scripts.md](../formats/action-scripts.md).
- Set-up sprites, frames and graphics: [setup-sprites.md](../formats/setup-sprites.md).
- `Setup_PaletteRowData` (`C2:F19C-FFDB`): 114 palette rows of 32 bytes, addressed through
  `SetupGfx_PaletteAddrs` (`D0:BB24`), read by `Setup_LoadPaletteRow` / `Setup_CopyPaletteRow`.
- Typed tables: `SetupRng_SeedTable`, `SetupShadow_Anims`, `SetupBurst_PixelMasks`, Tropicallo
  spots, spell words and reappear spots, `Brambler_DeathTiles`, `WallFaceCaster_RightAttacks`
  (`C2:EFDC`, caster attack jump tables), `WallFaceOverlay_LeftEyeFrames` (`C2:EFF4`, eye-overlay
  frame and script words). `Unused_DirectionVectors` (`C2:8A71-8A90`): 8 (x, y) unit words with no
  reader (no static reference, no coverage read).

## Code-map notes

- `Math_MultiplySigned8` (`C2:2B68`) was seeded (it had been an `.incbin`). Its negation is written
  for 16-bit A but runs with M = 8 (a quirk of the original, harmless for the callers' ranges as
  far as seen).
- `C2:3635`, `C2:3660` (`ScriptedObj_TestActionDone`), `C2:3919` (`ActionOp_Call`): continuations
  after `JSR`s to routines that leave through `JMP ($0230)` / `JMP ($0233)`.
- `SetupBurst_PixelMasks` (`C2:3C70-3C78`) is an 8-byte table (`notcode`); `SetupCanvas_Update`
  (`C2:3C78`) is a handler with its 2-entry state table `SetupCanvas_States`.
  `SetupObj_MarkHitOnTarget` (`C2:3CAB`, tier 3) is real code: its address is used as an
  action-script routine.

## Quirks of the original

- `SetupObj_Allocate` clears `7E:0018/001A` (no `,x`), apparently meant for `paletteRows`.
- `SetupObj_BitMasks` (8 bytes) is indexed by object index up to 8.
- `SetupObj_UpdateAll` (`C2:0DB2`) clears `7E:0E69`, the byte after the busy bytes.

## Not understood

- `SetupObj_TakeEntityOffsetHigh` (`C2:051C`) tests and clears byte `+$35` (`Actor::entityOffset`
  high byte; for a set-up object the byte after `hitReaction`), used by 5 routines; no code sets it
  non-zero for a set-up object, so what it would signal is unknown.
- `Unused_SetupObj_ReturnMinusOne` / `Unused_SetupObj_ReturnMinusOneB` (`C2:0A3F`, `C2:0A43`): two
  `$FFFF` stubs.
