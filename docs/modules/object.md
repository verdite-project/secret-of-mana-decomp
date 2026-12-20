# Module `object`

The set-up object engine of bank C2: frame, hit boxes, records, behaviour, animation and set-up scripts, sprites and cells, palette tasks, maths, scripted objects and action scripts, projectiles, their data.

Files (ranges and contents: `docs/layout.md`):

- `src/object/engine.s` (`C2:0000-C2:0501`): entry stubs and the per-frame object engine
- `src/object/hit_boxes.s` (`C2:0501-C2:0A47`): strikes, hurt and guard boxes, distances, damage level
- `src/object/records.s` (`C2:0A47-C2:102B`): stepping, death, spawning, allocation, update and draw of records
- `src/object/behaviour.s` (`C2:102B-C2:1462`): BG scroll, colour commands, gravity, character contacts
- `src/object/anim.s` (`C2:1462-C2:1A81`): object animation commands, nudges, map collision
- `src/object/sprites.s` (`C2:1A81-C2:21B7`): frame cells, BG blocks, piece lists, OAM
- `src/object/script.s` (`C2:21B7-C2:272D`): set-up script interpreter, unpacking to RAM/VRAM
- `src/object/palette.s` (`C2:272D-C2:2A59`): palette tasks and fades
- `src/object/math.s` (`C2:2A59-C2:300B`): sine, cosine and other maths
- `src/object/tasks.s` (`C2:300B-C2:3372`): random numbers, sound, shadow/explosion/child tasks, target search
- `src/object/scripted.s` (`C2:3372-C2:3ADB`): scripted objects and action-script opcodes, spell targets
- `src/object/effects.s` (`C2:3ADB-C2:3D48`): bursts, canvas, hit registration
- `src/object/aegagropilon.s` (`C2:5150-C2:53F1`): Aegagropilon (a monster with its own behaviour code)
- `src/object/projectiles.s` (`C2:98DA-C2:A000`): projectiles
- `src/object/actions_a.s` (`C2:D057-C2:D3F9`): field flash tiles, scripted-object data (runs as bank 02)
- `src/object/actions_b.s` (`C2:D3F9-C2:EFBE`): Kettle Kin's colour pulse task, scripted-object data
- `src/object/boss_data.s` (`C2:EFBE-C3:0000`): boss records and palettes
- `src/object/tile_blocks.s` (`DB:F900-DB:F9A8`): tile block upload of the set-up code

In `C2:0000-27F2`: The **set-up object engine** of bank `$C2` (name-m). It runs the bosses and scripted map
objects for map entity types `$57-$7F`: a set-up script per type starts them, then each
object is an actor record driven by its own handler routine (in `object`). Every far entry
sets DB = `$7E` and D = `$0200`, so direct-page variables are `7E:02xx` (`ram.txt`).

In `C2:27F2-3D48`: Second part of the bank `$C2` **set-up object engine** (object is the core; see
`docs/modules/object.md`). Runs under object's far entries: D = `$0200`, DB = `$7E`,
M = X = 16 bits (`context.txt`).

The routines here are the shared library the other set-up handlers (object, object) call:
`Math_*`, `SetupRng_Range`, `Setup_PlaySfx`, `SetupObj_FindNearestCharacter`,
`SetupObj_TargetNearestDir4/8`, `SetupObj_SpawnShadow`, `SetupObj_SpawnProjectile`,
`SetupObj_AccelerateInDirection`, `SetupObj_MoveWithCollision`, `ScriptedObj_SetThinkDelay`.

Runs in mirror bank `$02`, D = `$0000` (no routine changes D). Code ends at `C2:D057`; the
rest up to `D411` is data (`Field_FlashTileGraphics` at `D057`, untraced bytes after it).
A collection of field and world-map helpers that grew at the end of bank `$C2` after the
object set-up interpreter (`C2:0000-A000`).

## Entry points (`JSL C2:00xx`)

| Stub | Body | Caller / use |
|---|---|---|
| `C2:0000` | `Setup_RunMapObjects` | map entry (`Entity_TrySpawn`): script `$61BA`, then `Setup_StartScripts[type-$54]` per entity |
| `C2:0003` | `Setup_UpdateObjects` | per frame while `objectSetupMode` bit 7: `SetupObj_UpdateAll`, pending spell cast |
| `C2:0006` | `Setup_DrawObject` | `Object_Draw` (actor) for one record (X = offset from E000) |
| `C2:0009` | `Setup_UploadVram` | NMI (name-i), DB = `$00`: cell DMA, BG frame map, Mode 7, graphics block |
| `C2:000C` | `Setup_DrawAll` | `Object_DrawAll`: self-drawn records (`selfDraw $8C`) |
| `C2:000F` | `Setup_InitGame` | game start: constants `setupZero`/`setupAllOnes`, C2:3057, C0:0045 |
| `C2:0012` | `Setup_RunPhase2` | menu (name-e): `Setup_Phase2Scripts[type-$54]`, reload palettes |
| `C2:0015` | `Setup_UpdateContacts` | records 3-5: characters blocked by solid objects |
| `C2:0018` | `Setup_FlagNumberObjects` | when a field ring closes (ringmenu): byte +$61 = 1 for set-up records 3-5 whose +$60 = `$40` |

## Neighbours

actor / field (draw and frame callers), the NMI (name-i), menu (`C2:0012`), ringmenu
(`C2:0018`), C0 stubs (`Stub_Spell_BeginCast`, `Stub_Combat_UpdateActor`, `Stub_Combat_InitWorkArea`, `Stub_Combat_KillMonster`), and object helpers
(`2CBF` divide, `2E2A/2E50/2E77` directions, `300B` random, `30C2/30E3` sound, `3438`,
`3963`, `3A9A`).

object (allocation, drawing, animation, death states, palette tasks), C0 stubs
(`Stub_Stats_LoadAttackRecord`, `Stub_Stats_InitActor`, `Stub_Spell_BeginCast`,
`Stub_Spell_CastFar`), C1 (`Stub_AnimScript_ExecCmdFar` for `Setup_RunAnimCommand`),
sound commands, bank `$DC` tables (`DC:E000-E6FF`: list tables, flip bits, vine tiles,
projectile handlers), `D9:7DE0` sine table.

## Handlers: assignment and dispatch

- `SetupObj_Allocate` (`C2:0D53`): X = handler, Y = flags; writes `updateHandler`. Callers
  supply the handler from: set-up script opcodes `spawn` (`C2:222B`) and `spawn_main`
  (`C2:227E`, operands in the C1 scripts); immediates `LDX #$3197` (`C2:0C62`, explosion),
  `LDX #$31D4` (`C2:194B`, `C2:1A54`, child sprite), `LDX #$274C` (`C2:2730`, palette task),
  `LDX #$34D8` (`C2:3438`, object).
- `SetupObj_CallHandler` (`C2:0F83`): `lda updateHandler,x / sta $0276 / jmp ($0276)`; the
  handler returns by RTS to `C2:0E21` (traced as a seed): carry set frees the record.
- `SetupObj_RunActionHandler` (`C2:11F4`): same with `actionHandler $90` (from `Draw` and
  `DrawSelfDrawn`), skipped during events/dialogue or effectState `$C0`.
- `SetupObj_CallVector` (`C2:0BC9`): `JMP ($020C)` for `deathRoutine $78`.
- Handlers switch on `state` through their own tables (in object); this module's death
  routines `C2:0AFD`, `C2:0B50`, `C2:0B8B`, `C2:0BCE`, `C2:0B4F` are entries of those tables.
- Observed targets (coverage): from `C2:0F8E` 274C 3D34 44A8 7AF4 7EC3 8009 8138 821B 8374
  83D8 8455 8883 89D1 8A91 995D; from `C2:1222` 3F4C 9C20.

## Sprite script

`SetupObj_StepAnimScript`: scripts at `DB:F9A8[animScript]` in bank C1. An even byte starts a
frame entry (frame pointer word, delay byte); an odd byte is a command, dispatched through
`ObjAnim_CommandHandlers` (`C2:142E`, by byte & `$FE`): flips, move, jump, params, sound, frame
bank, linked actor control, child spawn, flicker, actor animation command on an actor (Setup_RunAnimCommand, C2:3963).

## Data in the module

| Range | Content | Status |
|---|---|---|
| `C2:D451-F0xx` | scripted-object records 6, 1, 14, 12, 5, 3, 9, 13, 4, 8, 7, 10, 11 (13 words each, at `C2:D451 C2:D658 C2:D8D8 C2:DAEA C2:DD35 C2:DF9E C2:E120 C2:E2F5 C2:E5AD C2:E82E C2:EB49 C2:ECFD C2:F00C`), each followed by its action lists, action table and scripts | raw; for the action-script codec (data3). `Dragon_Record` label at `C2:F00C` only |
| `C2:EFBE-EFDB` | `GreatViper_ReleaseTargetQuiet` (code inside record 10's area) | code |
| `C2:EFDC-EFF3` | caster attack jump tables | jump tables (tracer) |
| `C2:EFF4-F00B` | eye-overlay frame / script word tables | typed `words` |
| `C2:F19C-FFDB` | 114 palette rows of 32 bytes, addressed by `D0:BB24` (read by `C2:26C7`/`2720`) | raw `.incbin` (graphics content); label `Setup_PaletteRowData` |
| `C2:8A71-8A90` | 8 (x, y) unit words, no reader found (no static reference, no coverage read) | raw, automatic |

Code operands inside the action scripts that point at this module (evidence for script use):
record 10 op `$10` -> `C2:7A29`; record 11 ops `$02` -> `C2:8CFB` (6x), `C2:8D29`, `C2:8D82` (3x); op `$10`
-> `C2:8D42`, `C2:8D62`; op `$04` -> `C2:8D89`, `C2:8DA5`, `C2:8DC1`. Record 11's `idle`/`decide`/`init`/`death`
words -> `C2:8B31`, `C2:8C20`, `C2:8AFC`, `C2:8CFA`. Record 10's `extraStates` table `C2:ED17` -> `7A56 7A6B 7A82
7AAA 7ABD 7AD0`.

## State and data

- RAM (`ram.txt`): maths scratch `$0246-$026D` (scope `setupMath`, ctx-b), `setupRngTable` /
  `setupRngIndexA/B` (`$0306-$033E`), `setupAnimCommandActor` (`$0362`), `actionListNext`
  (`$0236`), bank `$7F`: `burstParticles` (`7F:2000`), `setupGfxBuffer` (`7F:6000`).
- Structs: `BossObject` (view `tropicallo`: Tropicallo keeps saved piece x offsets at `$7A`/`$7B`, where the scripted objects keep `currentAction`), `PaletteTask` (overlay for the palette task's fade states), `BurstParticle`.
- Constants: `ACTION_LIST_*`, `SPELL_TARGETS_*`, `SETUP_RNG_*`.
- Tables typed (`data.txt`): `SetupRng_SeedTable`, `SetupShadow_Anims`, `SetupBurst_PixelMasks`,
  Tropicallo spots / spell words / reappear spots, `Brambler_DeathTiles`; state tables found
  by the tracer are labelled `*_States`.
- Record-field operands are written `SetupObject::` / `BossObject::` / `PaletteTask::` /
  `Actor::` through `X=`/`Y=` struct contexts (lists such as `BossObject|SetupObject|Actor`,
  ctx-b / ctx2-b); about 17 overrides are left (pointer walks and `targetSlot` reads).

## Identification

The set-up type that installs a handler is the monster id (`assets/tables/monsters.tsv`);
`assets/vm/setup/scripts.oss` gives the script of each type.

| Code | Installed by | Boss |
|---|---|---|
| `C2:7802-7AF3`, `C2:EFBE` | bosses tables `GreatViperSegment_States` / `GreatViperTail_States`, record 10 `extraStates` (`C2:ED17`), record 10 script op `$10` (`C2:7A29`) | Great Viper / Dragon Worm (body segments, tail ends, death states) |
| `C2:7AF4-8454` | `spawn_main $1811, code:C27AF4` of types `$58` / `$61` | Wall Face / Doom's Wall: wall, two eyes (monster types `WallFace_EyeTypes` = Chamber's Eye / Doom's Eye), a caster per eye, an overlay per eye |
| `C2:8455-8AFB` | `spawn_main $9C11, code:C28455` of types `$6A` / `$7C` | Lime Slime / Dread Slime: slime, Mode 7 body, thrown blobs, palette cycler |
| `C2:8AFC-8EEF` | record 11 (`C2:F00C`) of `D0:BC34`, types `$73` / `$75` / `$77` | Snow / Red / Blue Dragon: record routines, action-script routines (ops `$02 $04 $10`), two part records |
| `C2:8F20-98D9` | `spawn_main $180D, code:C28F33` and `run code:C28F20` of type `$7F` | Mana Beast (Mode 7) and its glow sprite |
| `C2:98DA-9FF7` | `SetupObj_SpawnProjectile` (object): handler `DC:E683[kind]`, 31 kinds | projectiles of the bosses |
| `C2:D3F9-D450` | `spawn $2000, code:C2D3F9` of type `$70` | Kettle Kin: colour pulse task |

The eight projectile handlers check the parent's `Actor::status` bit 15 first (dead parent ->
free). Kinds by handler: `C2:994D` 0-2 4-9 16-20 25 26 (effect on the target), `C2:995D` 10-15
(flying shot, 16 directions), `C2:996D` 27, `C2:997D` 21-24 (one or all characters), `C2:998D` 3,
`C2:999D` 28 (Doom's Wall pull), `C2:99AD` 29, `C2:99BD` 30 (Doom's Wall drop). Projectile params:
`struct Projectile` (parent, target record, kind, palette id `DC:E6C1[kind]`, target slot;
bit 2 of the slot = all characters in turn). Per-kind tables in bank `$DC`: sprite scripts
`DC:E6FF` / `C2:E73D`, sounds `C2:E77B` / `C2:E7B9`.

## Scripted objects and action scripts

`SetupObj_SpawnFromRecord` (`C2:3438`) creates a boss from a 13-word record (`D0:BC34`):
routines (init, idle, decide, hit), start and hit lists, action table, shadow, death routine,
centre offset, extra states. Its handler `ScriptedObj_Update` steps through **action lists**
(bytes, `$FF` end); each action number selects an **action script** that
`ScriptedObj_RunAction` (`C2:377A`) runs at once to set up the action. Full format:
`docs/formats/action-scripts.md` (data in `C2:D080-FFFF`, module object and on).
Fields: `struct BossObject` (`structs.txt`, an overlay of the set-up record);
`SetupObject` got `centerYOffset $62` and `shadowSize $A7`.

## State

`creditsStep`, `creditsScrollCount`, `creditsRowOffset`, `creditsPutOffset` (scope
`credits`, both copies). DB:F900 runs in the set-up engine's scope (`scope=setupObj`, review-b): 7E:0F55 is
`cellSlotTiles` and 7E:0E7D/0E7F the first `cellUploadQueue` entry (object); its direct-page
scratch at D = $0200 is `tileBlockSourceCell` / `tileBlockDestSlot` / `tileBlockRowOffset`.

## Records

Objects live in actor records 3-11 (`7E:E600 + $200*n`, n = 0-8); busy bytes
`setupObjectBusy` (`7E:0E60`, 9). Records 3-5 are real actors (`Stats_InitActor`,
`Combat_UpdateActor`), so the record shares the `Actor` layout where both use a field; the
set-up engine's own fields are `struct SetupObject` (`structs.txt`): map position
(`mapX/mapY` with sub-pixels, `z`), speeds, `updateHandler $8E`, `actionHandler $90`,
`state $94`, `stateTimer $96`, `flags $98` (`SETUPOBJ_*` in `consts.txt`), sprite script
(`animScript $9A`, `animPos $9C`, `animDelay $9E`, `framePtr $A0`), `paletteRows $18`,
`params $B0`, and the three hit boxes `$C0-$CE` (also added to `Actor`). Per-object piece
lists are at `7E:F800 + $80*n`.

## Unknowns

- Automatic: `C2:051C` (clears Actor `+$35`, set only outside bank C2; used by 5 state
  routines; review-c: what writes the byte is still unknown), `C2:0A3F`, `C2:0A43` (two `$FFFF` stubs; HP
  fraction, status class, attack level, constant `$FFFF` x2, sub-pixel step), `C2:2389`
  (stray RTS).
- Original oddities: `C2:0D53` clears `7E:0018/001A` (no `,x`), apparently meant for
  `paletteRows`; `SetupObj_BitMasks` (8 bytes) is indexed by object index up to 8;
  `C2:0DB2` clears `7E:0E69`, the byte after the busy bytes.
- Raw operands left: `C2:0BB8 $A7`, `C2:0DA0 $62`, `C2:18F8/192B $0A`, `C2:22DC $92`, `22E4/22E7
  $46/$47` (actor bytes without a field name), `1336/1339` Actor `+$29` (block bits).

## Code-map corrections (trace.txt)

- `C2:2B68` seeded: `Math_MultiplySigned8` (was an `.incbin`). Its negation is written for
  16-bit A but runs with M=8 (retail quirk, harmless for the callers' ranges as far as seen).
- `C2:3635`, `C2:3660`, `C2:3919`: continuations after `JSR`s to routines that leave through
  `JMP ($0230)` / `JMP ($0233)`; the tracer had stopped there and left bytes.
- `C2:3C70-3C78` is an 8-byte table (`notcode`), `C2:3C78` a handler (seeded; its 2-entry
  state table at `C2:3C80` is found by the tracer). `C2:3CAB` (tier 3) is real code: its address
  is used as an action-script routine.

## Not understood

- Where `C2:D077-D411` is read (no static reference found).
