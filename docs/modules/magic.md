# Module `magic`

Spells: the effect system (number pop-ups, effect tiles), missiles, casting and spell application.

Files (ranges and contents: `docs/layout.md`):

- `src/magic/effects.s` (`C1:8000-C1:8898`): C1 entry stubs, number pop-ups, effect tiles, starting spell effects
- `src/magic/missiles.s` (`C1:8898-C1:924C`): casting, missiles and their sprites
- `src/magic/spell_apply.s` (`C8:E6D4-C8:EFF0`): applying a spell to its target
- `src/magic/spell_cast.s` (`D0:4C82-D0:4ED0`): hitting a target, beginning a cast, magic experience

In `C1:8000-924C`: Runs in mirror bank `$01`. It starts with the bank's far entry stubs and holds the actor
effect system (number pop-ups, spell casting, missiles, effect on target), effect colour
sets and tiles, and the first half of the sprite-tile streaming handlers.

In `C8:E6D4-EFF0`, `D0:4C82-4ED0`: Same conventions as `combat` (D = $0300, DB = $7E, actors by offset).

## Entry stubs (`C1:8000`)

| Stub | Target | Callers |
|---|---|---|
| `C1:8000` | `Event_TriggerFarResetDP` (`C1:E753`) | orb / mana magic (`C0:3FB8`), `C2:0C16`, treasure (`C8:E2FC`) |
| `C1:8003` | `AnimScript_ExecCmdFar` (`C1:CB12`) | animation code in other banks |
| `C1:8006` | `Gfx_ExpandTilesForActor` (`C1:C599`) | none found |
| `C1:8009` | `Gfx_ExpandTilesWithColorSet` (`C1:C583`) | ai / weapon tile code |
| `C1:800C` | `Actor_StartActionAnim` (`C1:8052`) | none found |
| `C1:800F` | `Spell_CastFar` (`C1:806F`) | spell code |
| `C1:8012` | `Map_DrawScreenFarResetDP` (`C1:803D`) | none found |

## Combat link

`Actor_UpdateCombatIfActive` (from the actor update `C0:F4CB`) gates and falls into
`Actor_RunCombatUpdate`, which calls `Combat_UpdateActor` (`C0:002D`) and handles its
codes: 1 number pop-up, 2 hit reaction, 3 HUD numbers, 4 refresh flags
(`Actor_ApplyRefreshFlags`: bit 0 type change, bit 1 status change incl. the party-down
event `$7FF`, bit 2 weapon tile reload).

## Effect system (`Actor::effectState`, `consts.txt` `EFFECT_*`)

- `effectState` bits 5-7: `$20` casting, `$40` number pop-up, `$80` character cast
  animation, `$C0` effect on target, `$E0` missiles. `Effect_UpdateAnimation` (jsl from
  `C0:F1EC`) and `Effect_UpdateMotion` dispatch on it.
- Effect scripts live in bank `$D1`: `effectScriptPtr` (`$FC`), loop start
  `effectScriptStart` (`$FE`), delay `animDelay` (`$12`), sub-script return
  `animCallActive` / `animReturnPos` (`$5D`/`$5E`). Bytes `< $F0` are frames, `$F0-$FF`
  commands (`Effect_ExecScriptCommand`).
- Spells read their 64-byte record from `Stats_Spells` (`D0:2AA0`). Missiles use three
  16-byte records at actor `$110/$120/$130` (a union; target in `+6`, left unnamed).
  Hits on a target are recorded in `pendingSpellHit/Kind/Id/Flags/Caster` (`$108-$10D`).
- The effect on target saves the target's state at `$121-$135` and restores it in
  `Effect_RestoreTargetState`.
- Colour sets: 10-byte records (5 colours) at `D1:F600`, copied by `Actor_LoadColorSet`
  to `spritePaletteShadow` at `colorSetOffset` (`$FA`). `effectColorSet` (`$4F`) is used
  while an effect runs, `baseColorSet` (`$69`) otherwise.
- Number pop-ups: digits split with the hardware divider (`Effect_SplitNumberDigits`),
  3 pieces (`effectPieceCount`), tile entries in `tileStreamList` at `effectStreamPtr`.

## Entry points

- `Spell_BeginCast` (`C0:001B`, D0): MP check, cast level; `Spell_HitTarget` (`C0:0054`, D0):
  Wall reflection, then `Spell_ApplyToTarget` (C8), which charges MP and magic experience on
  the first target and dispatches through `Spell_EffectHandlers` (42 entries, one per spell id;
  the handler names follow the spell names of the string table, e.g. `Spell_FlameSaber`).

## Spell model

The 64-byte spell record is reached through `spellRecordPtr` with `Y = $2AA0 + byte`
(`$3A` monster power, `$3B` hit, `$3C` element, `$3D` status, `$3F` MP cost). Damage:
`(effectPower + casterMagicStat) * (skillLevel + 2) / 2`, the weapon hit-rate roll, the element
factor, divided by `spellTargetCount`. Status duration (`statusDuration`) = damage / 4 or
effectPower / 4 - magicDefense / 2 (at least 20).

## RAM

`tileStreamList` (`7E:0C00`), `effectTileBuffer` (`7E:2000`, `$1000` per actor slot),
`spritePieceBuffers` (`7E:C000`, `$100` per slot; the range overlaps the boot code image,
which is overwritten at run time).

## Operand overrides

`operands.txt` is generated from show.py dumps by `build/name-i/genops.py` (scratch; binds
`a:$E0xx,x` to `.loword(actors+Actor::field)` and the DMA registers), plus
`operands.hand.txt` (the `EFFECT_*` immediates). Rerun it when Actor fields are added.

## Not understood

- Object type `$EA` (magic-locked object opened by Analyzer, also checked by Spell_ApplyToTarget).
- `Spell_LunarMagicHalveMaxMp` sits where the message table says "MP recovered" — the code
  halves the caster's mpMax. It is entry 8 of `Spell_LunarMagicEffects`, but `Spell_LunarMagic`
  draws its index with `Random_Below(8)` (0-7), so it is never run (review-b).
- `C1:0020` (AI restart with `$80 + slot`) and `C1:8000`.

- `C1:8380`: a lone `rtl` nobody reaches.
