# Module `module_e_3` (CF:FE00-FFA0, D3:EA00-FFE0, DC:F927-FA8F)

Three small code islands at the ends of data banks. All of it is hand-written in the frame
style (`PHD / PHP / REP #$20 / TSC / SEC / SBC #n / TCD / TCS`): direct-page operands are
stack locals. 73 of 73 routines are named.

| Range | Content | Proposed subsystem / file |
|---|---|---|
| `CF:FE00-FFA0` | multitap reader | `input/multitap.s` |
| `D3:EA00-ED5F` | Dark Force | `fx/spell_dark_force.s` |
| `D3:ED5F-F228` | Fireball | `fx/spell_fireball.s` |
| `D3:F228-F4F1` | Fire Bouquet | `fx/spell_fire_bouquet.s` |
| `D3:F4F1-F831` | field particles | `fx/field_particles.s` |
| `D3:F831-FD3F` | Lucent Beam | `fx/spell_lucent_beam.s` |
| `D3:FD3F-FFE0` | streaks (rare Evil Gate variant) | `fx/spell_streaks.s` |
| `DC:F927-FA8F` | Evil Gate | `fx/spell_evil_gate.s` |

## Multitap (`CF:FE00`)

`Joy_ReadMultitap` is called with `JSL` from `Joy_ReadHardware` (`engine_1`).
`Joy_DetectMultitap` reads data line 2 of both ports with the latch held and released (a
multitap answers `$FF` then not `$FF`); with a multitap on port 2, `Joy_ReadMultitapPort2`
reads pads 1-3 from `JOY1`/`JOY2`/`JOY4` and pads 4-5 serially with `WRIO` bit 7 low. Only
pads 1-3 are stored (`joypadHeld`, `+2`, `+4`); A returns `$FFFF` when a multitap is present.
The two helpers use the caller's frame.

## Spell effects (banks D3, DC)

The effect engine `Fx_*` (`module_e_2`, bank `C1`) runs a spell's visual effect with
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

## Not done

- Tier: the step/end handlers and everything below them (`D3:EBFF-ED5F`, `EE14-EE5C`,
  `EF74-F228`, `F306-F4F1`, `F97F-FD3F`, `FE39-FFE0`, `DC:FA04-FA8F`) were tier 2. The
  pointer chain is proven (immediate -> `FxEffectSlot` -> `Fx_RunSpellEffect` -> `C1` thunk
  -> here), but `t1` seeds for them also promote the `C1` far wrappers in `module_e_2`, so
  they were proposed to the coordinator; review-c applied them (only tiers and range splits change; generated source identical).
- The handler immediates (`lda #$2805` ...) and the palette layer handlers (`#$3711`,
  `#$345A`) are now written as labels (`.loword(Fx_StepDarkForceThunk)` ...; overrides added by review-c, they link now). Before: the thunks were in another file and not exported, so an override
  naming them fails to link.
- The effect entries (`ldx #$F81E` ...) and frame tables (`adc #$F82E / sbc #$F800`) point
  into the `DC:F800` table, owned by the data module; they stay numbers. Byte `$18` of a
  loaded effect (palette) is not named.
- `FxSpellEffect::heading` (was `flipBits`, renamed by review-c): a 256-step angle ($00 = +x, $40 = +y);
  Fireball and Lucent Beam start from it (`+$C0`, `+$40` per target).
