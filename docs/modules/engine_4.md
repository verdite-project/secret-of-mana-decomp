# Module `engine_4` (C1:8000-A991)

Runs in mirror bank `$01`. It starts with the bank's far entry stubs and holds the actor
effect system (number pop-ups, spell casting, missiles, effect on target), effect colour
sets and tiles, and the first half of the sprite-tile streaming handlers. 75 of 76 routines
are named.

| Range | Content | Proposed subsystem / file |
|---|---|---|
| `8000-8015` | entry stubs `Stub_*` (7 `jmp`s, called with `jsl $C180xx`) | `bank_c1/stubs.s` |
| `8015-810E` | far entries; combat update gate and event codes (`Actor_RunCombatUpdate`) | `actor/combat_link.s` |
| `810E-8707` | effect state machine, effect scripts, number pop-ups, colour sets, effect tiles | `effect/effect.s`, `effect/number_popup.s` |
| `8707-924C` | spells: start, casting, missiles, steering, hits, missile sprites | `spell/spell_fx.s` |
| `924C-950D` | mirrored sprite pieces, refresh flags (`Actor_ApplyRefreshFlags`) | `actor/refresh.s` |
| `950D-A991` | sprite-tile streaming to VRAM (DMA, D = `$4300`), continued in engine_5 | `gfx/sprite_stream.s` |

## Entry stubs (`C1:8000`)

| Stub | Target | Callers |
|---|---|---|
| `8000` | `Event_TriggerFarResetDP` (`C1:E753`) | orb / mana magic (`C0:3FB8`), `C2:0C16`, treasure (`C8:E2FC`) |
| `8003` | `AnimScript_ExecCmdFar` (`C1:CB12`) | animation code in other banks |
| `8006` | `Gfx_ExpandTilesForActor` (`C1:C599`) | none found |
| `8009` | `Gfx_ExpandTilesWithColorSet` (`C1:C583`) | module_e_1 / weapon tile code |
| `800C` | `Actor_StartActionAnim` (`C1:8052`) | none found |
| `800F` | `Spell_CastFar` (`C1:806F`) | spell code |
| `8012` | `Map_DrawScreenFarResetDP` (`C1:803D`) | none found |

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

## Combat link

`Actor_UpdateCombatIfActive` (from the actor update `C0:F4CB`) gates and falls into
`Actor_RunCombatUpdate`, which calls `Combat_UpdateActor` (`C0:002D`) and handles its
codes: 1 number pop-up, 2 hit reaction, 3 HUD numbers, 4 refresh flags
(`Actor_ApplyRefreshFlags`: bit 0 type change, bit 1 status change incl. the party-down
event `$7FF`, bit 2 weapon tile reload).

## Sprite streaming (D = `$4300`)

`Sprite_StreamTiles` picks one of three handler tables by map mode (`mapEntityMode`
bit 7 = 3-object maps, `$5C` bit 7 = alternate mode) and DMAs the characters' and objects'
frame and effect tiles listed in `tileStreamList`. DMA registers are bound with operand
overrides (`z:<A1TL4` etc.).

## RAM

`tileStreamList` (`7E:0C00`), `effectTileBuffer` (`7E:2000`, `$1000` per actor slot),
`spritePieceBuffers` (`7E:C000`, `$100` per slot; the range overlaps the boot code image,
which is overwritten at run time).

## Not understood (left automatic)

- `C1:8380`: a lone `rtl` nobody reaches.

## Operand overrides

`operands.txt` is generated from show.py dumps by `build/name-i/genops.py` (scratch; binds
`a:$E0xx,x` to `.loword(actors+Actor::field)` and the DMA registers), plus
`operands.hand.txt` (the `EFFECT_*` immediates). Rerun it when Actor fields are added.
