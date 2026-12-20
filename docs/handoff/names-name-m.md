# Names proposed by name-m (object_1) for other modules

name-m named `object_1` (`C2:0000-27F2`). Module doc: `docs/modules/object_1.md`.

## Routines

| Address | Module | Proposed name | Evidence |
|---|---|---|---|
| `C0:001B` | (C0 stubs) | `Spell_BeginCastFar` | `Setup_UpdateObjects` calls it with X = `setupPendingCaster`; result 0 -> `Stub_Spell_CastFar` |
| `C0:002D` | (C0 stubs) | `Combat_UpdateActorFar` | `SetupObj_UpdateCombat` (`0F2F`): result 1 = show damage number, 2 = hit reaction |
| `C0:0045` | (C0 stubs) | `Combat_InitWorkAreaFar` | `Setup_InitGame` passes the game-start seed |
| `C0:006F` | (C0 stubs) | `Combat_KillMonsterFar` | `SetupObj_DeathExplosions` at frame `$18`, X = object |
| `C2:2CBF` | object_2 | `Math_Divide16` | `$56 = $46 / $4E` (`SetupObj_GetDamageLevel`) |
| `C2:2E2A` / `2E50` / `2E77` | object_2 | `Math_Direction4` / `Math_Direction8` / `Math_Angle256` | from (`$56`,`$5E`) to (`$46`,`$4E`), used by `SetupObj_GetDirection4/8ToTarget`, `GetAngleToTarget` |
| `C2:300B` | object_2 | `Random_Range` | A = range, returns a random number in 0..A (`SetupObj_SpawnAtRandomOffset` with `$40`); also called at the end of `Setup_UploadVram` |
| `C2:30C2` | object_2 | `Sound_PlayCommand` | target of set-up opcode `$08` (word operand); check the body before naming |
| `C2:30E3` | object_2 | `Sound_PlayEffect` | A = sound, X = channel/pan (`$0F` from `ObjAnim_Sound`, 0 for a guard deflect) |
| `C2:3057` | object_2 | `Setup_CopyInitTable` | copies 55 bytes to `$0306`, seed to `$033D` (from `Setup_InitGame`) |
| `C2:3438` | object_2 | `SetupObj_SpawnFromRecord` | set-up opcode `$19` (`Setup_OpSpawnMainRecord`); allocates with `LDX #$34D8` |
| `C2:3963` | object_2 | `SetupObj_RunAction` | A = action word (`$8B00`, `$8A00`, sprite command); entry to the third interpreter (`C2:377A`) |
| `C2:3197` | object_2 | `Explosion_Update` | handler of the explosions spawned by `SetupObj_SpawnAtRandomOffset` |
| `C2:31D4` | object_2 | `ChildSprite_Update` | handler of children spawned by `ObjAnim_SpawnChild*` (params = parent, dx, dy) |
| `C2:27F2+` | object_2 | palette task states | `SetupObj_PaletteTaskStates` (`27CE`) / `...Alt` (`27E4`) run on into object_2: `27F2 28FA 2913 2934 2955 29BD` |

State tables holding this module's death routines (`0AFD` CheckDefeated, `0B50` DeathFade,
`0B8B` DeathExplosions, `0BCE` DeathFadeWithCall, `0B4F` DoNothing): e.g. `C2:3504`,
`44B7`, `59E5`, `7B01`, `8463`. Type them as word tables of state routines.

## Struct / RAM

- `struct Actor` (global): appended `struckMask $5A`, `weaponBoxOffset $C0`,
  `weaponBoxSize $C2`, `hurtBoxOffset $C8`, `hurtBoxSize $CA`, `guardBoxOffset $CC`,
  `guardBoxSize $CE` (4 signed bytes per box: x, y offset, half width, half height).
- Actor `+$29` has no field name: `SetupObj_SetCharacterBlockBits` ORs bit 0 (x) / bit 1 (y)
  into a character's `+$29` to block its movement toward a solid object; engine_3 calls
  this byte the forced-move bits. Proposal for the struct owner: `$29 1 moveBlockBits`.
- `struct SetupObject` (object_1) for the set-up engine's view of records 3-11;
  object_2-4 handlers should use it (and `SETUPOBJ_*` flags).

## Hand-off corrections

- `docs/handoff/vm.md`: `$02C5` / `$02C7` are the constants 0 and `$FFFF`
  (`setupZero`/`setupAllOnes`, set by `Setup_InitGame`), not an offset and a copy.
- `C2:0E6A` is `SetupObj_LoadCellTable` (77-byte cell table from C1 into `cellSlotTiles`).

## For the tools owner

- ca65 rejects struct fields named `x` / `y` ("Invalid storage allocator" in `structs.inc`);
  lint does not catch it.
- `C2:0E21` (the return point of the `JMP ($0276)` handlers) is seeded in `trace.txt` as
  tier 2: a tier-1 seed promoted heuristic ranges in engine_4, engine_5 and object_2.
- `C2:1EE9-1EEB` is data (`SetupObj_PieceSizes`, read by `lda f:$C21EE9,x`), marked
  `notcode`; `seeds.auto.txt` still lists a seed there and `trace.py --check` warns about it.
- Overrides to a label in the same module but a different source file fail to link
  (`Setup_ZeroByte` used by `ObjAnim_ClearBgMap` / `Setup_OpClearVram` in
  `object_c2102b.s`), so `C2:19D5`, `2391`, `23F7`, `242E` keep `#$0D52`.
