# Module `magic`

Spells and the actor effect system. It holds the bank C1 far-entry table, the two spell steps
that run in the combat bank (the MP cost check of a cast, an orb or Mana Magic spell ending on its
target), the effect state machine of an actor (casting, number pop-up, cast animation, effect on target, missiles),
the effect scripts, colour sets and effect tiles, and the spell code proper: beginning a cast,
hitting a target, applying a spell, magic experience. The large level-8 spell effects (Fireball,
Lucent Beam, ...) are drawn by the Fx engine (module `fx`).

## Files

| File | Range | What it holds |
|---|---|---|
| `src/magic/mp_and_mana_magic.s` | `C0:3F69-C0:4004` | `Spell_CheckMpCost` (second half of `Spell_BeginCast`), `Spell_HandleOrbOrManaMagic`, their shared epilogue `Spell_RestoreAndReturnFar`; run in bank C0 with the combat conventions |
| `src/magic/entry.s` | `C1:8000-C1:8089` | the C1 entry stubs and the far bodies they reach (`Actor_ShowNumberFar`, `Spell_CastFar`, ...) |
| `src/magic/effects.s` | `C1:810E-C1:8898` | number pop-ups, effect animation and scripts, effect tiles and colour sets, starting spell effects |
| `src/magic/missiles.s` | `C1:8898-C1:924C` | casting (`Spell_StartCasting`), missiles and their sprites |
| `src/magic/spell_apply.s` | `C8:E6D4-C8:EFF0` | `Spell_ApplyToTarget` and the per-spell effect handlers |
| `src/magic/spell_cast.s` | `D0:4C82-D0:4ED0` | `Spell_HitTarget`, `Spell_BeginCast`, magic experience |

`C1:8000-924C` runs in mirror bank `$01` (`C1:8089-810E` of it is `actor/combat_gate.s`). The C8 and D0 parts use the conventions of `combat`
(D = `$0300`, DB = `$7E`, actors by offset).

## Entry points

The stub table at `C1:8000`:

| Stub | Target | Callers |
|---|---|---|
| `C1:8000` | `Event_TriggerFarResetDP` (`C1:E753`, `event`) | orb and Mana magic (`Spell_HandleOrbOrManaMagic`), `SetupObj_TriggerEvent`, treasure (`Treasure_GiveWeaponOrb`) |
| `C1:8003` | `AnimScript_ExecCmdFar` (`C1:CB12`, `actor`) | `Setup_RunAnimCommand` (`object`) |
| `C1:8006` | `Gfx_ExpandTilesForActor` (`C1:C599`) | none found |
| `C1:8009` | `Gfx_ExpandTilesWithColorSet` (`C1:C583`) | `Fx_ExpandEffectTiles` (`fx`) |
| `C1:800C` | `Actor_StartActionAnim` (`C1:8052`) | none found |
| `C1:800F` | `Spell_CastFar` (`C1:806F`) | `Setup_UpdateObjects` and boss code (Tropicallo, Wall Face, Lime Slime, Mana Beast) |
| `C1:8012` | `Map_DrawScreenFarResetDP` (`C1:803D`) | none found |

The stubs are named `Stub_<target>`, as in the bank C0 table of `system`.

Spell entry points reached through `combat`'s table: `Spell_BeginCast` (`C0:001B`, D0: MP check,
cast level) and `Spell_HitTarget` (`C0:0054`, D0: Wall reflection, then `Spell_ApplyToTarget`
(C8), which charges MP and magic experience on the first target and dispatches through
`Spell_EffectHandlers`: 42 entries, one per spell id, named after the spell names of the string
table, for example `Spell_FlameSaber`).

## Combat link

In `actor/combat_gate.s` (module `actor`), between the stubs and the effect code:
`Actor_UpdateCombatIfActive` (from `Actor_UpdateAnimation`) gates and falls into
`Actor_RunCombatUpdate`, which calls `Combat_UpdateActor` (`C0:002D`) and handles its codes: 1
number pop-up, 2 hit reaction, 3 HUD numbers, 4 refresh flags (`Actor_ApplyRefreshFlags`: bit 0
type change, bit 1 status change including the party-down event `$7FF`, bit 2 weapon tile
reload).

## Effect system

- `Actor::effectState` bits 5-7 (`consts.txt`, `EFFECT_*`): `$20` casting, `$40` number pop-up,
  `$80` character cast animation, `$C0` effect on target, `$E0` missiles.
  `Effect_UpdateAnimation` (jsl from `Actor_BuildWeaponPieces`) and `Effect_UpdateMotion`
  (from `Party_UpdateCharacter` and `Object_UpdateOne`) dispatch on it.
- Effect scripts live in bank D1: `effectScriptPtr` (`$FC`), loop start `effectScriptStart`
  (`$FE`), delay `animDelay` (`$12`), sub-script return `animCallActive` / `animReturnPos`
  (`$5D/$5E`). Bytes `< $F0` are frames, `$F0-$FF` commands (`Effect_ExecScriptCommand`). Format:
  [animation-scripts.md](../formats/animation-scripts.md).
- Spells read their 64-byte record from `Stats_Spells` (`D0:2AA0`). Missiles use three 16-byte
  records at actor `$110/$120/$130` (a union; `struct MissileSlot`, view `missiles`, target in `+6`). Hits on a target are
  recorded in `pendingSpellHit/Kind/Id/Flags/Caster` (`$108-$10D`).
- The effect on target saves the target's state at `$122-$135` (`effectItemId` at `$121`); `Effect_RestoreTargetState`
  restores those fields and the colour set, and `Effect_AnimateOnTarget` clears `effectState`
  and reloads the graphics.
- Colour sets: 10-byte records (5 colours) at `Anim_ColorSets` (`D1:F600`), copied by
  `Actor_LoadColorSet` to `spritePaletteShadow` at `colorSetOffset` (`$FA`). `effectColorSet`
  (`$4F`) is used while an effect runs, `baseColorSet` (`$69`) otherwise.
- Number pop-ups: digits split with the hardware divider (`Effect_SplitNumberDigits`), 3 pieces
  (`effectPieceCount`), tile entries in `tileStreamList` at `effectStreamPtr`; the digit tiles are
  `Gfx_EffectDigitTiles` (`D1:F100`, 50 tiles).
- The Fx engine (module `fx`) runs a spell's full-screen effect only when the missile kind of the
  spell's effect block is `>= 8`, which in the spell records happens only at cast level 8.

## Spell model

The 64-byte spell record is reached through `spellRecordPtr` with `Y = $2AA0 + byte` (`$3A`
power for a character caster, `$3B` hit, `$3C` element, `$3D` status, `$3F` MP cost). Damage:
`(effectPower + casterMagicStat) * (skillLevel + 2) / 2`, the weapon hit-rate roll, the element
factor, divided by `spellTargetCount`. Status duration (`statusDuration`) = damage / 4 or
effectPower / 4 - magicDefense / 2 (at least 20).

## RAM

`tileStreamList` (`7E:0C00`), `effectTileBuffer` (`7E:2000`, `$1000` per actor slot),
`spritePieceBuffers` (`7E:C000`, `$100` per slot; the range overlaps the boot program image,
which is overwritten at run time); the scoped work bytes of the C8/D0 code in
`db/modules/magic/ram.txt`. Operand overrides bind `a:$E0xx,x` to `.loword(actors+Actor::field)`
and the DMA registers (`operands.txt`); `operands.hand.txt` holds the `EFFECT_*` immediates.

## Data and formats

- Spell records `Stats_Spells` (`D0:2AA0`): [tables.md](../formats/tables.md).
- Effect scripts, colour sets, effect digit tiles (bank D1): [animation-scripts.md](../formats/animation-scripts.md),
  [graphics.md](../formats/graphics.md).

## Not understood

- Object type `$EA` (a magic-locked object opened by Analyzer, also checked by
  `Spell_ApplyToTarget`).
- `Spell_LunarMagicHalveMaxMp` halves the caster's `mpMax` where the message table suggests an MP
  recovery. It is entry 8 of `Spell_LunarMagicEffects`, but `Spell_LunarMagic` draws its index
  with `Random_Below(8)` (0-7), so it never runs.
- The ids `Event_TriggerFarResetDP` (`C1:8000`) is given by its callers (orb entity id, `8`,
  `$05xx`), and `Ai_StartFar` (`C1:0020`) called with `$80 + slot` (AI restart).
- `C1:8380` (`unreachedRtl`): a lone `rtl` inside `Effect_UpdateMotion` that nothing reaches.
