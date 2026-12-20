# Hand-off: name-p, module `object_4` (C2:7802-A000, C2:D3F9-FFFF)

Module doc: `docs/modules/object_4.md` (bosses, state flows, data map, proposed split).

## Result

- Routines: 239 of 240 named (`Subsystem_VerbNoun`), each with a header comment that gives
  the evidence, inputs and outputs. Left automatic: `sub_C29FF8`, a 6-byte unreferenced copy of
  the tail of `Projectile_RegisterHit` (dead bytes that the tracer decodes).
- Families: `GreatViperTail_` / `GreatViperSegment_` / `GreatViper_` (7802-7AF3, EFBE),
  `WallFace_`, `WallFaceEye_`, `WallFaceCaster_`, `WallFaceOverlay_` (7AF4-8454), `LimeSlime_`,
  `LimeSlimeBody_`, `LimeSlimeBlob_`, `LimeSlimeFlash_` (8455-8AFB), `Dragon_`, `DragonLowPart_`,
  `DragonOverlay_` (8AFC-8EEF), `ManaBeast_`, `ManaBeastGlow_` (8F20-98D9), `Projectile*_`
  (98DA-9FF7), `ColorPulseTask_` (D3F9-D450, Kettle Kin).
- Bosses identified by their set-up type / `spawn_main` sites / `D0:BC34` records (table in the
  module doc): Great Viper segments, Wall Face / Doom's Wall, Lime Slime / Dread Slime,
  Snow / Red / Blue Dragon, Mana Beast, Kettle Kin colour pulse. The boss projectiles are the
  31 `SetupObj_SpawnProjectile` kinds (`DC:E683`).

## Code-map corrections

- `trace.txt`: `seed C2:8AFC m16 x16 t2` (record 11 `init`, the Dragon). It replaces the
  misaligned heuristic start at 8B00. `trace.py --check` changed only object_4. `reloc.py`:
  nothing changed.
- The coordinator's tracer update already covers the handler tables at 7EC3, 89D1, 8138, 8A91
  and 8F20. I did not need any notcode lines.
- `context.txt`: `D=$0200 DB=$7E X=SetupObject Y=SetupObject` for 7802-A000 and D3F9-D451.

## Data

- Typed (`data.txt`): `WallFace_EyeTypes` 8136, the Lime Slime tables (8575, 85CB, 86A5, 86AF,
  86DD, 8746), 8AF6, the dragon part tables 8EB0/8EE8 (56 words each), projectile tables 9B60,
  9B80 and 9BA0, and the overlay word tables EFF4/EFFA/F000/F006. The state tables are jump
  tables from the tracer, and each entry is a label.
- Left raw, as instructed: the action-script area C2:D451-F19B (scripted-object records 6, 1,
  14, 12, 5, 3, 9, 13, 4, 8, 7, 10, 11, with their lists, tables and scripts). Only
  `Dragon_Record` (F00C) is labelled. The module doc lists the record starts, the action-table
  addresses and every code operand that points into this module, for data3's codec.
- Left raw: `Setup_PaletteRowData` C2:F19C-FFDB (114 rows of 32 bytes, addressed by
  `D0:BB24`, read in object_1 at C2:26C7-2832). This is graphics content, for a palette codec.
- Left raw: C2:8A71-8A90, 8 direction words. There is no reader (no static reference and no
  coverage read).

## Added

- Structs (module): ViperSegment, WallFace, WallFaceEye, WallFaceCaster, WallFaceOverlay,
  LimeSlime, LimeSlimeBody, LimeSlimeBlob, LimeSlimeFlash, Dragon, DragonPart, ManaBeast,
  Projectile.
- 545 operand overrides (`operands.txt`), written with a scratch script
  (`build/name-p/genops.py` + `writeops.py`, not committed). They cover per-object fields, the
  Actor fields of character records, and the `$A9`/`$AB` BossObject fields.
- Not added: no new global RAM symbols, Actor / SetupObject fields or constants. Spell ids,
  sound ids and projectile kinds are still numbers in comments.

## Uncertain names (review targets)

- `WallFaceOverlay_*`: role inferred from its drawing only.
- `WallFace_CastOnPart`: the spell `$21` revive is inferred.
- `DragonLowPart_*` and `DragonOverlay_*`: which body part each one is was not confirmed.
- `ProjectileRainbow_` / `ProjectileTouch_` / `ProjectileFlash_` / `ProjectileAllEffect_`:
  behaviour names from code only.
- `LimeSlimeFlash_*`.
- `LimeSlime::counterSpell` (+$0A): its writer is outside this module.
- The ManaBeast state names (flow in the module doc; state 20 not reached).
- `GreatViper_ReleaseTarget(Quiet)`.
- The `*Unused` routines (`LimeSlime_DeathBurstUnused`, `LimeSlime_TriggerDefeatEventUnused`,
  `Dragon_ReturnUnused`). No reference and no coverage was found.

## Proposals for other modules

- object_2 `SetupObj_SpawnProjectile` writes the params under BossObject names. They are
  `Projectile::parent/target/kind/paletteId/targetSlot` (+0..+8).
- C0:0027 is called from here and is unnamed.
- Actor fields: byte `$0A` (counter-spell id / pushed state 5), `$46`/`$47`/`$74` (cleared when
  an eye starts), `$92` (set to `$3000` when an eye starts). Their meaning is not settled, so I
  appended nothing.
- `$0358`/`$035A`/`$035C` (setupWork*) serve the dragon as its hover base and hover phase.
- data3: label the `D0:BC34` record starts listed above. The script code operands that point at
  this module are `7A29` and `8CFB` / `8D29` / `8D42` / `8D62` / `8D82` / `8D89` / `8DA5` / `8DC1`.

## Tool notes

- `X=SetupObject` does not fall back to `Actor`: offsets that exist only in Actor come out as
  `ram_7E0xxx`. This is why the override script exists.
- PowerShell `Set-Content -Encoding utf8` writes a BOM, and the lint then fails with
  `bad range '\ufeff#'`. This happened in my context.txt and is fixed.

## Not done / not verified

- Only some local labels are named. Branch targets inside routines keep many automatic `@`
  names.
- Almost all of this code is tier 2. Coverage shows the handlers listed in the brief running;
  the rest (Dragon, Mana Beast late states, most projectile kinds) has not been seen executing.
- Creature identification for the part records (eye/caster/overlay, dragon parts) comes from
  code paths, not from viewing the graphics.
- Checks at hand-back: build `MATCH` in `build/name-p`, `lint: 0 error(s)`.
