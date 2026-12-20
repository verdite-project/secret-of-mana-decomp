# Names and notes from name-n (object_2, C2:27F2-4FEB)

Module doc: `docs/modules/object_2.md`. Format doc: `docs/formats/action-scripts.md`
(the "third interpreter" at C2:377A runs **action scripts** for scripted boss objects).

## Result

- 224 of 228 routines named (4 routine starts are new: `2B68`, `3C78`, `3C84`, `3C89`).
  Left automatic: `36B8` (calls object_1's `sub_C2051C`, itself automatic), `3E26`, `4411`
  (stray RTS), `4535` (unreferenced spawner of a `C2:50BA` child).
- Interpreter `ScriptedObj_RunAction` (377A), dispatch `ScriptedObj_DispatchOp`, table
  `ActionOp_Handlers` (37CC), 22 handlers `ActionOp_*`.
- Build `build/name-n`: MATCH (after PR #25 sync). `python tools/lint.py`: 1 error, not mine:
  `db/modules/object_4/context.txt:1: bad range '\ufeff#'` (a UTF-8 BOM at the start of
  object_4's file; owner of object_4). Before that file appeared lint was 0 errors.
- `trace.py --check`: code map unchanged, no warnings about object_2 seeds.

## Checks of name-m's proposals for object_2

| Address | name-m proposal | Applied as | Note |
|---|---|---|---|
| `2CBF` | `Math_Divide16` | `Math_Divide16` | agrees |
| `2E2A/2E50/2E77` | `Math_Direction4/8`, `Math_Angle256` | same | agrees |
| `300B` | `Random_Range` | `SetupRng_Range` | a separate 55-entry XOR generator, not the C0 one |
| `30E3` | `Sound_PlayEffect` | `Setup_PlaySfx` | |
| `30C2` | `Sound_PlayCommand` | `Setup_PlaySong` | it sends the play-song command |
| `3057` | `Setup_CopyInitTable` | `SetupRng_Seed` | the 55 bytes are the generator's table |
| `3438` | `SetupObj_SpawnFromRecord` | same | |
| `3963` | `SetupObj_RunAction` | `Setup_RunAnimCommand` | **disagree**: runs an engine_3 animation command (`Stub_AnimScript_ExecCmdFar`) on actor `setupAnimCommandActor`; the action interpreter is `C2:377A` |
| `3197` | `Explosion_Update` | `SetupExplosion_Update` | |
| `31D4` | `ChildSprite_Update` | `SetupChild_Update` | |

## Code-map corrections

- trace.txt seeds (tier 2): `C2:2B68` (Math_MultiplySigned8, was incbin), `C2:3635`,
  `C2:3660`, `C2:3919` (continuations after JSRs to routines ending in `JMP ($0230)` /
  `JMP ($0233)`), `C2:3C78` (canvas handler); `notcode C2:3C70-3C78` (pixel-mask table).
- `3CAB` (tier 3) confirmed as code: its address appears as a routine word in action scripts.

## Added

- RAM (object_2/ram.txt): `mathOperandA/B`, `mathResult`, `mathRemainder`, `mathQuadrant`,
  `mathSector`, `actionListNext` (scope setupObj); `setupRngTable`, `setupRngIndexA/B`,
  `setupAnimCommandActor`; `burstParticles` (7F:2000), `setupGfxBuffer` (7F:6000).
- Structs: `BossObject` (20 fields), `PaletteTask` (7 fields); appended to `SetupObject`
  (object_1/structs.txt, permitted): `$62 centerYOffset`, `$A7 shadowSize`.
- Constants: `ACTION_LIST_ATTACK/IDLE/HIT/END`, `SPELL_TARGETS_ALL/OBJECTS`,
  `SETUP_RNG_SIZE`, `SETUP_RNG_LAG`.
- Tables (data.txt): `SetupRng_SeedTable`, `SetupShadow_Anims`, `SetupBurst_PixelMasks`,
  `Tropicallo_BramblerSpots`, `Tropicallo_SpellWords`, `Tropicallo_ReappearSpots`,
  `Brambler_DeathTiles`.

## Proposals for other modules

- object_1: `C2:051C` — carry = Actor `+$35` set, then cleared; used as an action end test
  (name once `+$35` is known). Raw operands `$62` / `$A7` in object_1 can use the new
  `SetupObject` fields. The palette task reuses `SetupObject` `$9A-$A3` as `PaletteTask`
  fields; object_1's overrides at `C2:273C-27C1` use `anim*` names there.
- C0 stubs: `C0:00A2` jumps to a bare RTL at `C0:00B9` (called every frame by
  `DialogueAnchor_Update`): e.g. `Stub_NoOpFar`.
- object_3 (name-o): `C2:4FEB`, `C2:5041` are states of `TropicalloShot_Update` (table
  `C2:4F8B`), `C2:507D` its action handler; `C2:50BA` is spawned by `sub_C24535`. The
  scripted-object records (`D0:BC34`) give init / idle / decide / hit / death routine
  addresses in object_3 and object_4 (word order in the format doc).
- object_4 and later: action lists and scripts live in `C2:D080-FFFF`; list tables in
  `DC:E000-E1D9`; projectile tables `DC:E683` / `DC:E6C1`; sine table `D9:7DE0`.

## Uncertain names (for the independent review)

- `MantisProp_*`: companion object of Mantis Ant; what it shows is unknown.
- `Tropicallo_*Limb*` (ThrowLimb, MoveLimb, RaiseLimb, SwingLimb, OrbitLimb, PullLimbBack,
  MoveLimbFast, WaitLimb): the code moves pieces 3-4 of the frame; "limb" is a guess.
- `Brambler_*` vine names: segment pieces grown toward the target; "vine" from the look.
- `SetupObj_FindStunnedCharacter`: status bits `$12`; no caller found.
- `SetupObj_FadeToGlowPalettes` / `FadeToNormalPalettes` / `EndAfterGlow` /
  `EndWhenNearOrTimeout`: "glow" is a guess.
- `BlinkTask_*`, `ColorRotateTask_*`: behaviour clear, visual effect not checked.
- `SetupShadow_*`: "shadow" from placement at the parent's ground point; not seen in game.
- `SetupBurst_*`, `SetupCanvas_*`, `DialogueAnchor_Update`, `KilroyTop_*`.

## Tool notes

- The static tracer stops after a `JSR` to a routine that ends in `JMP (abs)`, leaving the
  caller's rest as bytes (seeded by hand here).
- Action-list immediates (`lda #$D0AA`, ...) point into another source file; left numeric
  because overrides naming another file's label failed at link before PR #25.
- My ~800 operand overrides predate PR #25's generated relocation; not pruned against the new
  operands.auto.txt (they still win and the build matches).

## Not done / not verified

- No names checked in a running game (no emulator per brief); "limb", "vine", "shadow",
  "glow" names rest on code only.
- Operand overrides not pruned for duplicates of the new generated ones.
- Action-list address immediates stay numeric.
- No public wiki used, so docs/sources.md is unchanged.
