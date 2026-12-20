# module_b_2 — chests, status application, spell effects (`C8:E0B0-EFF0`, `D0:4C82-4ED0`)

Named by name-c. Same conventions as `module_b_1` (D = $0300, DB = $7E, actors by offset).
Proposed: merge into the `combat` subsystem (see `module_b_1.md`).

## Entry points

- `Treasure_Open` (`C0:0066`), `Treasure_TriggerTrap` (`C0:0024`): chest opening, drop, the
  agility trap check, and the nine trap / orb handlers (`Treasure_TrapHandlers`, index =
  `Actor::reward` byte 0, set at death from `Treasure_TrapByLevelBand`).
- `Combat_ApplyStatus` (JSL from module_b_1): applies `inflictStatus`, resolves conflicting
  statuses, sets the status timers, updates the displayed type (`Combat_UpdateStatusForm`) and
  attack record (`Combat_SelectAttackRecord`), queues the status messages.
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

## Not understood

- Object type `$EA` (magic-locked object opened by Analyzer, also checked by Spell_ApplyToTarget).
- `Spell_LunarMagicHalveMaxMp` sits where the message table says "MP recovered" — the code
  halves the caster's mpMax. It is entry 8 of `Spell_LunarMagicEffects`, but `Spell_LunarMagic`
  draws its index with `Random_Below(8)` (0-7), so it is never run (review-b).
- `C1:0020` (AI restart with `$80 + slot`) and `C1:8000`.
