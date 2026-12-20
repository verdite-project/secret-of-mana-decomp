# Module `object_2` (C2:27F2-C2:4FEB)

Second part of the bank `$C2` **set-up object engine** (object_1 is the core; see
`docs/modules/object_1.md`). Runs under object_1's far entries: D = `$0200`, DB = `$7E`,
M = X = 16 bits (`context.txt`). 224 of 228 routines are named (name-n); the four left
automatic are listed at the end.

| Range | Content | Proposed file |
|---|---|---|
| `27F2-2A59` | states of object_1's palette task: fade a palette row / one colour to a palette in steps (`PaletteFade_*`) | `object/palette.s` (with object_1's `26AC-27F2`) |
| `2A59-300B` | maths on the engine's scratch (`mathOperandA/B`, `mathResult`, `mathRemainder`): sine/cosine, 8/16/32-bit multiply and divide (signed, CPU or PPU multiplier), square root, direction 4/8, angle 256, unit vector, distance | `object/math.s` |
| `300B-311D` | a 55-entry XOR lagged-Fibonacci random generator (`SetupRng_*`), sound helpers | `object/rng.s`, `object/sound.s` |
| `311D-3224` | helper objects: shadow, explosion, child sprite | `object/helpers.s` |
| `3224-34D8` | target search, acceleration and aiming, shadow / projectile / scripted-object spawning | `object/boss_core.s` |
| `34D8-3A9A` | **scripted objects**: action lists and the action-script interpreter (`C2:377A`, 22 opcodes), spell targets | `object/action.s` |
| `3A9A-3D34` | death burst (particles drawn into a 4bpp canvas in bank `$7F`), hit bookkeeping for projectiles | `object/burst.s` |
| `3D34-44A8` | boss routines: Mantis Ant / Metal Mantis, Kilroy, Kettle Kin, Minotaur / Gorgon Bull (init / idle / decide / hit routines of their records), Kilroy's upper part, colour tasks, action-script helper routines | `boss/mantis.s`, `boss/kilroy.s`, `boss/minotaur.s` |
| `44A8-4FEB` | Tropicallo / Boreal Face (17-state handler), its Brambler children (growing vines), its shot (continues in object_3) | `boss/tropicallo.s` |

The routines here are the shared library the other set-up handlers (object_3, object_4) call:
`Math_*`, `SetupRng_Range`, `Setup_PlaySfx`, `SetupObj_FindNearestCharacter`,
`SetupObj_TargetNearestDir4/8`, `SetupObj_SpawnShadow`, `SetupObj_SpawnProjectile`,
`SetupObj_AccelerateInDirection`, `SetupObj_MoveWithCollision`, `ScriptedObj_SetThinkDelay`.

## Scripted objects and action scripts

`SetupObj_SpawnFromRecord` (`3438`) creates a boss from a 13-word record (`D0:BC34`):
routines (init, idle, decide, hit), start and hit lists, action table, shadow, death routine,
centre offset, extra states. Its handler `ScriptedObj_Update` steps through **action lists**
(bytes, `$FF` end); each action number selects an **action script** that
`ScriptedObj_RunAction` (`377A`) runs at once to set up the action. Full format:
`docs/formats/action-scripts.md` (data in `C2:D080-FFFF`, module object_4 and on).
Fields: `struct BossObject` (`structs.txt`, an overlay of the set-up record);
`SetupObject` got `centerYOffset $62` and `shadowSize $A7`.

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

## Code-map corrections (trace.txt)

- `C2:2B68` seeded: `Math_MultiplySigned8` (was an `.incbin`). Its negation is written for
  16-bit A but runs with M=8 (retail quirk, harmless for the callers' ranges as far as seen).
- `C2:3635`, `C2:3660`, `C2:3919`: continuations after `JSR`s to routines that leave through
  `JMP ($0230)` / `JMP ($0233)`; the tracer had stopped there and left bytes.
- `C2:3C70-3C78` is an 8-byte table (`notcode`), `C2:3C78` a handler (seeded; its 2-entry
  state table at `3C80` is found by the tracer). `3CAB` (tier 3) is real code: its address
  is used as an action-script routine.

## Neighbours

object_1 (allocation, drawing, animation, death states, palette tasks), C0 stubs
(`Stub_Stats_LoadAttackRecord`, `Stub_Stats_InitActor`, `Stub_Spell_BeginCast`,
`Stub_Spell_CastFar`), C1 (`Stub_AnimScript_ExecCmdFar` for `Setup_RunAnimCommand`),
sound commands, bank `$DC` tables (`DC:E000-E6FF`: list tables, flip bits, vine tiles,
projectile handlers), `D9:7DE0` sine table.

## Not understood / left automatic

- `36B8` (wraps object_1's `SetupObj_TakeEntityOffsetHigh`; used as an end test; review-c kept both automatic), `3E26` and `4411` (stray RTS),
  `4535` (spawns a C2:50BA child; no reference found).
- The Mantis companion object (`MantisProp_*`, waits for event flag `$FF` bit 0) and the
  Tropicallo pieces 3-4 of its frame (name-n's "limb"; review-c renamed the routines `Tropicallo_*Pieces*`) are named by what the code does; what they
  show in the game was not checked.
- Actor bytes `$46`, `$47`, `$74`, `$92` cleared by `Brambler_Start` stay numeric.
- List addresses (`lda #$D0AA` etc.) are immediates into another source file and stay numeric
  (generator limit at the time; may be solvable with the new pointer-field relocation).
