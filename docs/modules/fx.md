# Module `fx`

The Fx engine of bank C1 (DMA queue, heap, sprites, palettes, register writes) and the code of each spell effect in banks D3 and DC.

Files (ranges and contents: `docs/layout.md`):

- `src/fx/dma.s` (`C1:280F-C1:2C0B`): Fx DMA queue
- `src/fx/burst.s` (`C1:2C0B-C1:2EEC`): spell kind 1 bursts, far wrappers for the D3/DC effect code
- `src/fx/nmi.s` (`C1:2EEC-C1:302E`): Fx NMI handler, frame wait
- `src/fx/palette_layer.s` (`C1:302E-C1:376A`): VRAM save/clear, palette capture, palette layer
- `src/fx/spell.s` (`C1:376A-C1:3BD3`): sounds, effect loading, spell effect driver
- `src/fx/heap.s` (`C1:3BD3-C1:3D8F`): heap of 64-byte blocks
- `src/fx/sprites.s` (`C1:3D8F-C1:4161`): sprite pool and OAM
- `src/fx/palettes.s` (`C1:4161-C1:43F1`): palette slots
- `src/fx/registers.s` (`C1:43F1-C1:46B0`): queued PPU register writes
- `src/fx/util.s` (`C1:46B0-C1:4C06`): random, bit and memory helpers, field effect, sine/cosine scaling
- `src/fx/dark_force.s` (`D3:EA00-D3:ED5F`): Dark Force
- `src/fx/fireball.s` (`D3:ED5F-D3:F228`): Fireball
- `src/fx/fire_bouquet.s` (`D3:F228-D3:F4F1`): Fire Bouquet
- `src/fx/field_particles.s` (`D3:F4F1-D3:F831`): field particles
- `src/fx/lucent_beam.s` (`D3:F831-D3:FD3F`): Lucent Beam
- `src/fx/streaks.s` (`D3:FD3F-D4:0000`): streaks
- `src/fx/evil_gate.s` (`DC:F927-DC:FA8B`): Evil Gate
- `src/fx/effect_data.s` (`DC:FA8B-DD:0000`): Fx effect data: burst, Fire Bouquet, Lucent Beam and streak tables, VRAM block lists, field particle intervals, sine table, credits tiles

In `C1:280F-4C06`: Runs in mirror bank `$01`. All of it uses the frame prologue
(`PHD / PHP / REP #$20 / TSC / SEC / SBC #n / TCD / TCS`): direct-page operands are stack
locals.

In `D3:EA00-FFE0`, `DC:F927-FA8B`: Three small code islands at the ends of data banks. All of it is hand-written in the frame
style (`PHD / PHP / REP #$20 / TSC / SEC / SBC #n / TCD / TCS`): direct-page operands are
stack locals.

## The Fx engine (`C1:280F-4B64`)

A self-contained engine for spell and field visual effects. It installs its own NMI
handler for the duration of an effect (`Fx_InstallNmiHandler` patches the NMI vector
bytes with `JML Fx_Nmi`; nested installs count `fxNmiDepth`). All its variables live at
`7E:8200-8437` (`ram.txt`, prefix `fx`).

- **Heap** (`Fx_InitHeap`): 240 blocks of 64 bytes from `7E:8200`; `fxHeapRuns` holds the
  run length at each run's first block, `fxHeapOwners` the owner. The engine's own
  variables and the game's region `7E:9000-A25F` are reserved at init. `Fx_Alloc` takes a
  byte size in X and returns the address in X.
- **DMA queue**: 32 `FxDma` records (`structs.txt`). `kind` is `FX_DMA_VRAM` ...
  `FX_DMA_HDMA`, plus `FX_DMA_FREE_SOURCE` (free the source block after the transfer) and
  `FX_DMA_QUEUED`. DMAP, VMAIN and BBAD per kind come from `DC:F838/F83D/F842`. The queue
  runs in `Fx_Nmi`, or at once when `fxDmaImmediate` is set.
- **Sprites**: 64 `FxSprite` and 16 `FxSpriteGroup` (4 sprites each), written to the OAM
  buffer in priority order by `Fx_WriteSpriteToOam` and uploaded with a kind-4 DMA.
- **Palette slots**: 16 slots of 32 bytes at `fxPalettes`, saved copies at `+$200`; word 0
  bit `$8000` marks a free slot.
- **Register writes**: 64 nodes of 4 bytes (register, -, value word). The persistent list
  (`fxRegPersistentList`) and the per-frame list (`fxRegFrameList`) are written in the NMI;
  `DC:FC8E` gives per PPU register where the high byte of the value goes: 0 = nowhere
  (byte register), 1 = the next register, other = that register index.
  `Fx_CommitRegisterShadows` applies the lists to `fxRegShadows` the same way.
- **Effect slots**: an effect record starts with 4 `FxEffectSlot` (target, arg, step and
  end handler). Handlers are called through `PEA return / PHA handler-1 / RTS`; a step
  handler returns `$FF` while running and 0 when done.
- **Spell effects**: `Fx_RunSpellEffect` (far `C1:0038`, from `C1:8CAD` and `C1:CAFD`)
  maps the caster's `spellId` `$0C $0D $24 $25 $10 $1F $28` to kind 0-6 and calls
  `Fx_SpellKindHandlers[kind]`; the entries are `JSL` thunks into D3/DC effect code that
  calls back through the far wrappers at `C1:2E78-2ED9`. `FxSpellEffect` holds the slots,
  the caster position (`Fx_GetActorPosition`: screenX, screenY - height), heading (256-step angle of the caster's facing, `Fx_FacingToHeading`),
  targets and a repeat count.
- **Field effect**: `Fx_InitFieldEffect` / `Fx_UpdateFieldEffect` (far `C1:0030` /
  `C1:0034`), driven by `eventFlags+$F7`; record at `fxFieldEffect`.
- **Sine**: `Fx_Sine` reads the 8.8 table at `DC:FEA8`; `Fx_Cosine` is sine of A + `$40`.

## Spell effects (banks D3, DC)

The effect engine `Fx_*` (`fx`, bank `C1`) runs a spell's visual effect with
`Fx_RunSpellEffect`: it maps the caster's `spellId` to a kind and calls
`Fx_SpellKindHandlers[kind]`, a `JSL` thunk to one of the start routines here:

| Kind | Spell id | Spell | Start routine | Effect entry | Record | Step / end thunks (C1) |
|---|---|---|---|---|---|---|
| 0 | `$0C` | Fireball | `Fx_StartFireball` | `DC:F8A3` | `FxFireball` | `2BED` / `2BF2` |
| 1, 5 | `$0D`, `$1F` | Exploder, Burst | (bursts in `C1`) | | | |
| 2 | `$24` | Evil Gate | `Fx_StartEvilGate` | `DC:F8D7` | `FxEvilGate` | `2C01` / `2BFC` |
| - | | (1 in 64 of Evil Gate) | `Fx_StartStreaks` | `DC:FE72` | `FxStreaks` | `481A` / `4815` |
| 3 | `$25` | Dark Force | `Fx_StartDarkForce` | `DC:F81E` | `FxDarkForce` | `2805` / `280A` |
| 4 | `$10` | Fire Bouquet | `Fx_StartFireBouquet` | `DC:FC32` | `FxFireBouquet` | `2EE7` / `2EE2` |
| 6 | `$28` | Lucent Beam | `Fx_StartLucentBeam` | `DC:FD4A` | `FxLucentBeam` | `480B` / `4806` |

Spell names are the names of the `spellId` rows of the spell table (`docs/formats/tables.md`).

A start routine gets `Y` = the `FxSpellEffect`. It loads its effect entry from the
`DC:F800` table (`Fx_LoadEffectFar`), puts the palette layer (`Fx_StepPaletteLayer` /
`Fx_EndPaletteLayer`) into effect slot 3 with the loaded effect as its argument, sets the
frame limit, and for each target slot allocates a per-target record and stores it as the
slot argument, with the step and end handlers. The handler addresses are bank-`C1` thunks
(`JSL` + `RTS`) that jump to the `...Far` wrappers here; the routines behind them are traced
as tier 1 since review-c applied name-l's 12 seeds (`trace.txt`). Every service of the engine is called through
the far wrappers at `C1:2E78-2ED9` (`Fx_AllocFilledFar`, `Fx_AllocSpriteFar`, ...).

- **Dark Force**: per target five particles start at a random angle `$60` pixels out and
  converge in 20 frames (velocity added 1, 2, ... 20 times; 210 = `$D2` is the divisor),
  then respawn, 50 times. A second round (`repeat`) starts the target bursts of kind 1.
- **Fireball**: three homing fireballs (always three, slot targets reused) with a trail of
  10 sprites that replay a 120-entry position history; steering in
  `Fx_StepFireball`/`Fx_GetFireballTargetOffset`, motion in `Fx_MoveFireball`.
- **Fire Bouquet**: on slot 0's target, eight groups of two flowers, launched every 5 frames
  at an advancing angle, mirrored through the centre; two rounds, the third reverses.
- **Lucent Beam**: a beam head moves in 16-pixel steps, turning 90 degrees toward the target
  after runs of 2-5 steps, laying a ring of 20 animated segments; at the target it ends,
  waits 120 frames, then flashes with colour math (`CGADSUB` `$03`, then `$83`) through the
  four phase handlers `Fx_LucentBeamPhaseHandlers`.
- **Evil Gate**: a 16-sprite picture on each target with two frames alternating each frame;
  one time in 64 the streaks effect runs instead: 20 streaks fly right to left across the
  target's row (`fxStreakOffset` staggers the last streak of each target).

## Tables

`Ai_OpcodeHandlers` (`C1:2257`, 256), `Fx_PaletteStepHandlers` (`C1:36BC`, 4),
`Fx_ColourStepHandlers` (`C1:36C4`, 8) and `Fx_SpellKindHandlers` (`C1:3B2E`, 7) are jump
tables found by the tracer. `data.txt` types `Fx_ZeroWord` (`C1:302C`, words) and
`Lz_TypeMasks` (`C1:4C00`, 6 bytes). `C1:27CC-2800` and `C1:4B64-4C00` are `$FF` fill.

## Field particles

`Fx_InitFieldEffect` / `Fx_UpdateFieldEffect` (`C1:0030` / `C1:0034`) call
`Fx_InitFieldParticles` and `Fx_UpdateFieldParticles` with `JSL`: up to 24 particles fall
from y = -16 at random x, moved by one of three drift velocities that change at random every
1-16 frames and are damped with the Mode 7 multiplier. The spawn interval comes from
`DC:FE8A` by the low nibble of `eventFlags+$F7`.

## Data structures

`structs.txt`: `FxDarkForce` (+ `FxDarkForceParticle`), `FxFireball` (+ `FxFireballTrail`,
`FxPosition`), `FxFireBouquet` (+ `FxBouquetGroup`, `FxBouquetFlower`), `FxFieldParticles`
(+ `FxFieldParticle`, `FxFieldDrift`), `FxLucentBeam` (+ `FxBeamSegment`), `FxStreaks`
(+ `FxStreak`), `FxEvilGate`. Absolute `,x`/`,y` operands are bound to them with operand
contexts (`context.txt`, ctx-b / ctx2-b); without them the generator had printed low-RAM
names (`hdmaenShadow`, `brightness`, ...) for 44 record fields. The overrides left are the
nested slot expressions (`FxSpellEffect::slots+n*.sizeof(FxEffectSlot)+FxEffectSlot::arg`) and
handler addresses. RAM: `fxStreakOffset` (`7E:8434`).

## Not understood / left automatic

| Address | Why |
|---|---|
| `C1:2728 C1:2729 C1:275A C1:276F C1:2787 C1:279F C1:27B4` | unreferenced stale copies of `C1:2710`/`C1:26FB`/`C1:26E0` (tier 2/3) |
| `C1:286C` | unreferenced; its loop never advances X |
| `C1:2800 C1:2BE8 C1:2BF7 C1:2C06 C1:2EDD C1:4801` | `Fx_SpellKindHandlers` entries: `JSL` into D3/DC (`fx`, unanalysed) |
| `C1:2805 C1:280A C1:2BED C1:2BF2 C1:2BFC C1:2C01 C1:2EE2 C1:2EE7 C1:4806 C1:480B C1:4810 C1:4815 C1:481A` | unreferenced `JSL` thunks into D3/DC; probably handler addresses stored by D3 code as immediates |
| `C1:3007` | calls `C1:8009` -> `C1:C583`, not analysed |
| `C1:3113`, `C1:31E4` | palette-slot selection for `Fx_CapturePalettes`, not fully traced |
| `C1:3312`, `C1:331F` | unreferenced tier 2; `JSL C0:641A` / `C0:641D` |
| `C1:479D` | unreferenced; uses the caller's D frame |

Also open: the four 77-byte blocks at `C1:651A-664D` (codec data region), `7E:8218` and
`7E:8422` (written but purpose unclear), and the record layout of the burst (`C1:2CC7`,
fields `$14-$18`) and field-effect records. `Fx_DrawBurstFrame`, `Fx_RandomizeBurst`,
`Fx_StepTargetBurst` and the burst handlers are tier-2 code reached only from the burst
slot handlers; their decoding is consistent.

## Not done

- Tier: the step/end handlers and everything below them (`D3:EBFF-ED5F`, `D3:EE14-EE5C`,
  `D3:EF74-F228`, `D3:F306-F4F1`, `F97F-FD3F`, `FE39-FFE0`, `DC:FA04-FA8F`) were tier 2. The
  pointer chain is proven (immediate -> `FxEffectSlot` -> `Fx_RunSpellEffect` -> `C1` thunk
  -> here), but `t1` seeds for them also promote the `C1` far wrappers in `fx`, so
  they were proposed to the coordinator; review-c applied them (only tiers and range splits change; generated source identical).
- The handler immediates (`lda #$2805` ...) and the palette layer handlers (`#$3711`,
  `#$345A`) are now written as labels (`.loword(Fx_StepDarkForceThunk)` ...; overrides added by review-c, they link now). Before: the thunks were in another file and not exported, so an override
  naming them fails to link.
- The effect entries (`ldx #$F81E` ...) and frame tables (`adc #$F82E / sbc #$F800`) point
  into the `DC:F800` table, owned by the data module; they stay numbers. Byte `$18` of a
  loaded effect (palette) is not named.
- `FxSpellEffect::heading` (was `flipBits`, renamed by review-c): a 256-step angle ($00 = +x, $40 = +y);
  Fireball and Lucent Beam start from it (`+$C0`, `+$40` per target).
