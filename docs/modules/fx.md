# Module `fx`

The Fx engine: a self-contained engine for the large visual effects of the level-8 spells and for
the falling field particles. Bank C1 holds the engine (its own NMI handler, a heap of 64-byte
blocks, a DMA queue, a sprite pool, palette slots, queued PPU register writes, effect slots with
step and end handlers); banks D3 and DC hold the code of each effect (Fireball, Evil Gate with
its rare streaks, Dark Force, Fire Bouquet, Lucent Beam, the field particles) and their data
tables. All the code uses a stack frame for its locals.

## Files

| File | Range | What it holds |
|---|---|---|
| `src/fx/dma.s` | `C1:2800-C1:2C0B` | Fx DMA queue; the far thunks of Dark Force, Fireball, Evil Gate and the target bursts |
| `src/fx/burst.s` | `C1:2C0B-C1:2EEC` | the target bursts (spell kinds 1 and 5), far wrappers for the D3/DC effect code |
| `src/fx/nmi.s` | `C1:2EEC-C1:302E` | `Fx_Nmi`, frame wait |
| `src/fx/palette_layer.s` | `C1:302E-C1:376A` | VRAM save and clear, palette capture, palette layer |
| `src/fx/spell.s` | `C1:376A-C1:3BD3` | sounds, effect loading, `Fx_RunSpellEffect` |
| `src/fx/heap.s` | `C1:3BD3-C1:3D8F` | heap of 64-byte blocks |
| `src/fx/sprites.s` | `C1:3D8F-C1:4161` | sprite pool and OAM |
| `src/fx/palettes.s` | `C1:4161-C1:43F1` | palette slots |
| `src/fx/registers.s` | `C1:43F1-C1:46B0` | queued PPU register writes |
| `src/fx/util.s` | `C1:46B0-C1:4C06` | random, bit and memory helpers, field effect, sine and cosine scaling |
| `src/fx/dark_force.s` | `D3:EA00-D3:ED5F` | Dark Force |
| `src/fx/fireball.s` | `D3:ED5F-D3:F228` | Fireball |
| `src/fx/fire_bouquet.s` | `D3:F228-D3:F4F1` | Fire Bouquet |
| `src/fx/field_particles.s` | `D3:F4F1-D3:F831` | field particles |
| `src/fx/lucent_beam.s` | `D3:F831-D3:FD3F` | Lucent Beam |
| `src/fx/streaks.s` | `D3:FD3F-D4:0000` | streaks |
| `src/fx/evil_gate.s` | `DC:F927-DC:FA8B` | Evil Gate |
| `src/fx/effect_data.s` | `DC:FA8B-DD:0000` | effect data: burst, Fire Bouquet, Lucent Beam and streak tables, VRAM block lists, field particle intervals, sine table, credits tiles |

The C1 part runs in mirror bank `$01`. All of the module uses the frame prologue
(`PHD / PHP / REP #$20 / TSC / SEC / SBC #n / TCD / TCS`): direct-page operands are stack
locals.

## Entry points

- `Fx_RunSpellEffect` (far `Fx_RunSpellEffectFar`, `C1:0038`; from `Spell_HitAllTargets`,
  `magic`): maps the caster's `spellId` `$0C $0D $24 $25 $10 $1F $28` to kind 0-6 and calls
  `Fx_SpellKindHandlers[kind]`.
- `Fx_InitFieldEffect` / `Fx_UpdateFieldEffect` (far `C1:0030` / `C1:0034`): the field particles,
  driven by `eventFlags+$F7`; record at `fxFieldEffect`. The init is called only by the staff
  roll's `Credits_LoadTiles` (and its unused copy); the update runs every frame from
  `Oam_BeginFrame`.

## The engine (`C1:280F-4B64`)

It installs its own NMI handler for the duration of an effect (`Fx_InstallNmiHandler` patches the
NMI vector bytes with `JML Fx_Nmi`; nested installs count `fxNmiDepth`). All its variables live at
`7E:8200-8437` (`db/modules/fx/ram.txt`, prefix `fx`), which is the boot program's RAM, free once
the game runs.

- **Heap** (`Fx_InitHeap`): 240 blocks of 64 bytes from `7E:8200`; `fxHeapRuns` holds the run
  length at each run's first block, `fxHeapOwners` the owner. The engine's own variables and the
  game's region `7E:9000-A27F` (`$125F` bytes rounded up to blocks) are reserved at init. `Fx_Alloc` takes a byte size in X, divides it
  by 64 and calls `Fx_AllocBlocks`; the address is returned in X (0 when no run is free).
- **DMA queue**: 32 `FxDma` records. `kind` is `FX_DMA_VRAM` ... `FX_DMA_HDMA`, plus
  `FX_DMA_FREE_SOURCE` (free the source block after the transfer) and `FX_DMA_QUEUED`. DMAP, VMAIN
  and BBAD per kind come from `Fx_DmaKindDmap` (`DC:F838`) and the two tables after it. The queue
  runs in `Fx_Nmi`, or at once when `fxDmaImmediate` is set.
- **Sprites**: 64 `FxSprite` and 16 `FxSpriteGroup` (4 sprites each), written to the OAM buffer
  in priority order by `Fx_WriteSpriteToOam` and uploaded with a kind-4 DMA.
- **Palette slots**: 16 slots of 32 bytes at `fxPalettes`, saved copies at `+$200`; word 0 bit
  `$8000` marks a free slot. `Fx_PickSetupObjPalettes` / `Fx_PickActorPalettes` choose the slots
  that `Fx_CapturePalettes` saves.
- **Register writes**: 64 nodes of 4 bytes (register, -, value word). The persistent list
  (`fxRegPersistentList`) and the per-frame list (`fxRegFrameList`) are written in the NMI;
  `Fx_RegisterHighTargets` (`DC:FC8E`) gives per PPU register where the high byte of the value
  goes: 0 = nowhere (byte register), 1 = the next register, other = that register index.
  `Fx_CommitRegisterShadows` applies the lists to `fxRegShadows` the same way.
- **Effect slots**: an effect record starts with 4 `FxEffectSlot` (target, arg, step and end
  handler). Handlers are called through `PEA return / PHA handler-1 / RTS`; a step handler returns
  `$FF` while running and 0 when done.
- **Sine**: `Fx_Sine` reads the 8.8 table `Fx_SineTable` (`DC:FEA8`); `Fx_Cosine` is the sine of
  A + `$40`.

## Spell effects (banks D3 and DC)

`Fx_SpellKindHandlers` entries are `JSL` thunks (`Fx_Start<Effect>Thunk`) into the D3/DC start
routines (kinds 1 and 5: `Fx_StartTargetBurstsFar`, a far wrapper in bank C1), which call back into the engine through the far wrappers at `C1:2E78-2ED9`
(`Fx_AllocFilledFar`, `Fx_AllocSpriteFar`, ...). The engine runs an effect only for cast level 8:
the missile kind of the spell's effect block must be `>= 8`.

| Kind | Spell id | Spell | Start routine | Effect entry | Record | Step / end thunks (C1) |
|---|---|---|---|---|---|---|
| 0 | `$0C` | Fireball | `Fx_StartFireball` | `DC:F8A3` | `FxFireball` | `Fx_StepFireballThunk` / `Fx_FreeFireballThunk` |
| 1, 5 | `$0D`, `$1F` | target bursts | `Fx_StartTargetBurstsThunk` (bursts in C1) | `Fx_BurstEffects` | `FxTargetBurst` | |
| 2 | `$24` | Evil Gate | `Fx_StartEvilGate` | `DC:F8D7` | `FxEvilGate` | `Fx_StepEvilGateThunk` / `Fx_FreeEvilGateThunk` |
| - | | (1 in 64 of Evil Gate) | `Fx_StartStreaks` | `DC:FE72` | `FxStreaks` | `Fx_StepStreaksThunk` / `Fx_FreeStreaksThunk` |
| 3 | `$25` | Dark Force | `Fx_StartDarkForce` | `DC:F81E` | `FxDarkForce` | `Fx_StepDarkForceThunk` / `Fx_FreeDarkForceThunk` |
| 4 | `$10` | Fire Bouquet | `Fx_StartFireBouquet` | `DC:FC32` | `FxFireBouquet` | `Fx_StepFireBouquetThunk` / `Fx_FreeFireBouquetThunk` |
| 6 | `$28` | Lucent Beam | `Fx_StartLucentBeam` | `DC:FD4A` | `FxLucentBeam` | `Fx_StepLucentBeamThunk` / `Fx_FreeLucentBeamThunk` |

Spell names are those of the `spellId` rows of the spell table ([tables.md](../formats/tables.md)).

A start routine gets Y = the `FxSpellEffect` (slots, caster position from
`Fx_GetActorPosition`: screenX, screenY - height - 8; `heading`, a 256-step angle of the caster's
facing from `Fx_FacingToHeading`, `$00` = +x, `$40` = +y; targets; a repeat count). It loads its
effect entry from the `Fx_EffectData` table (`DC:F800`, `Fx_LoadEffectFar`), puts the palette layer
(`Fx_StepPaletteLayer` / `Fx_EndPaletteLayer`) into effect slot 3 with the loaded effect as its
argument, sets the frame limit, and for each target slot allocates a per-target record and stores
it as the slot argument, with the step and end handlers. The handler immediates and the effect
entry offsets are written against labels (`.loword(Fx_StepDarkForceThunk)`,
`.loword(Fx_BurstEffects+16)`, `sbc #.loword(Fx_EffectData)`), so they follow a relocation.

- **Dark Force**: per target five particles start at a random angle `$60` pixels out and converge
  in 20 frames (velocity added 1, 2, ... 20 times; 210 = `$D2` is the divisor), then respawn, 50
  times. A second round (`repeat`) starts the target bursts of kind 1.
- **Fireball**: three homing fireballs (always three; a slot the cast did not fill keeps target
  byte 0, so its fireball homes on actor slot 0) with a trail of 10 sprites that replay a 120-entry
  position history; steering in `Fx_StepFireball` / `Fx_GetFireballTargetOffset`, motion in
  `Fx_MoveFireball`. It starts from `heading + $C0`.
- **Fire Bouquet**: on slot 0's target, eight groups of two flowers, launched every 5 frames at an
  advancing angle, mirrored through the centre; two rounds, the third reverses.
- **Lucent Beam**: a beam head moves in 16-pixel steps (target n, 1-3, starts at
  `heading + n * $40`), turning 90 degrees toward the target after runs of 2-5 steps, laying a
  ring of 20 animated segments; at the target it ends, waits 120 frames, then flashes with colour
  math (`CGADSUB` `$03`, then `$83`) through the four phase handlers `Fx_LucentBeamPhaseHandlers`.
- **Evil Gate**: a 16-sprite picture on each target with two frames alternating each frame; one
  time in 64 the streaks effect runs instead: 20 streaks fly right to left across the target's row
  (`fxStreakOffset`, `7E:8434`, staggers the last streak of each target).
- **Field particles**: `Fx_InitFieldParticles` / `Fx_UpdateFieldParticles` (JSL from the field
  effect entries): up to 24 particles fall from y = -16 at random x, moved by one of three drift
  velocities that change at random every 1-16 frames and are damped with the Mode 7 multiplier.
  The spawn interval comes from `Fx_FieldSpawnIntervals` (`DC:FE8A`) by the low nibble of
  `eventFlags+$F7`.

## Structures

`db/modules/fx/structs.txt` (27 structures): the engine's `FxDma`, `FxSprite`, `FxSpriteGroup`,
`FxPalette`, `FxPaletteLayer`, `FxRegWrite`, `FxRegShadows`, `FxEffectSlot`, `FxSpellEffect`; the
effects' `FxDarkForce` (+ `FxDarkForceParticle`), `FxFireball` (+ `FxFireballTrail`,
`FxPosition`), `FxFireBouquet` (+ `FxBouquetGroup`, `FxBouquetFlower`), `FxFieldParticles` (+
`FxFieldParticle`, `FxFieldDrift`), `FxLucentBeam` (+ `FxBeamSegment`), `FxStreaks` (+
`FxStreak`), `FxEvilGate`, `FxTargetBurst`, `FxBurstHalf`. Absolute `,x` / `,y` operands are bound
to them with operand contexts (`context.txt`); without them the generator would print low-RAM names
(`hdmaenShadow`, `brightness`, ...) for record fields. The overrides left are the nested slot
expressions (`FxSpellEffect::slots+n*.sizeof(FxEffectSlot)+FxEffectSlot::arg`) and handler
addresses.

## Data and formats

- `Fx_EffectData` (`DC:F800`), `Fx_BurstData`, `Fx_EffectData2`, `Fx_FieldSpawnIntervals`: decoded
  by the `misc` codec ([effects.md](../formats/effects.md)). The labels inside and between these
  ranges (`Fx_BurstEffects`, `Fx_BurstFrames`, `Fx_SineTable`, `Fx_RegisterHighTargets`, ...) are
  what the code addresses.
- Typed in the C1 part: `Fx_ZeroWord` (`C1:302C`, words); `Lz_TypeMasks` (`C1:4C00`, 6 bytes,
  read by the LZ decompressor of `system`). `C1:27CC-2800` and `C1:4B64-4C00` are `$FF` fill.
- Jump tables found by the tracer: `Fx_PaletteStepHandlers` (`C1:36BC`, 4),
  `Fx_ColourStepHandlers` (`C1:36C4`, 8), `Fx_SpellKindHandlers` (`C1:3B2E`, 7).

## Unused code

- Unreferenced older copies of AI helpers at the end of `ai/interpreter.s` (`C1:2729-27CB`:
  `Unused_OldCopy_Ai_HighestSetBit`, `Unused_OldCopy_Ai_Random`, `Unused_OldCopy2_*`,
  `Unused_OldCopy3_*`, `Unused_OldCopy_Ai_CommitCallDepth`).
- `Unused_Fx_FindFreeDmaGroup` (`C1:286C`; its loop never advances X), `Unused_Fx_CopyBytesLong`
  (`C1:479D`; own 6-byte frame, arguments on the stack), `Unused_Fx_DimRingMenuPalette` /
  `Unused_Fx_RestoreRingMenuPalette` (`C1:3312` / `331F`, `JSL C0:641A` / `C0:641D`).
- Helpers with no static reference that never ran in the emulator: `Fx_FreeDmaQueue`,
  `Fx_FreeSprites`, `Fx_FreePalettePool`, `Fx_GetPaletteSlotIndex`, `Fx_WriteRegisterTable`,
  `Fx_FreeRegisterWrite`, `Fx_BitMask` (library code of the engine).
- Branches of live routines that nothing the engine sets up reaches, and the two routines only
  they call (`Fx_FindFreeSpriteGroup`, `Fx_RunDmaQueueNow`): the persistent register list and
  registers with a high byte, the DMA kinds HDMA, WRAM and free-source, DMA group counting,
  sprite groups and the immediate DMA run ([dead-code.md](../dead-code.md#dead-branches-inside-live-routines)).

## Not understood

- `fxSpriteClearedByte` (written, no reader found) and `fxDmaSpareBlock` (read only by the
  unreferenced `Fx_FreeDmaQueue`).
- `Fx_DrawBurstFrame`, `Fx_RandomizeBurst`, `Fx_StepTargetBurst` and the burst handlers
  are tier-2 code reached only from the burst slot handlers; their decoding is consistent.
- Byte `$18` of a loaded effect (palette) is not named.
