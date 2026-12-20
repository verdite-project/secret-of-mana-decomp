# Hand-off: data2 (animation data, piece lists, codec corrections)

Agent `data2`. Codecs: `tools/formats/anim/` (new: bank `$D1` animation data and the sprite
piece lists of banks `$D0/$D3/$D4`), corrections in `tools/formats/tables/`,
`tools/formats/vm/` (type table columns), `tools/formats/lz/` (build input),
`tools/formats/gfx/` (three new ranges). Format references: `docs/formats/animation-scripts.md`,
`docs/formats/tables.md`, `docs/formats/graphics.md`.

## Names a naming agent can use (evidence in the format docs)

| Address | Proposed | Evidence |
|---|---|---|
| `sub_C1E40E` | `AttackAnim_Choose` | returns `animId` for `Actor_StartAttack` / `Actor_StartSwing` from `D1:0000`/`0240` -> `D1:0480`/`05C0` (`animation-scripts.md`, Attack animation choice) |
| `sub_C1E4CC` | (attack choice 0-3) | its result times 144 indexes the choice tables |
| `D1:0000`, `D1:0240`, `D1:0480`, `D1:05C0` | `AttackAnim_CharChoice`, `AttackAnim_MonsterChoice`, `AttackAnim_ByWeaponType`, `AttackAnim_ByMonsterType` | manifest labels in `db/assets/anim.txt` |
| `D1:1040` | `Anim_WeaponOffsets` | `typeRecord+14 = $1040 + set * $100` (`Actor_LoadAttackRecord`), byte copied to actor `+$25` |
| actor `+$25` (`$E025`) | `weaponOffset` | x / y nibbles added to the weapon piece positions (`Actor_BuildWeaponPieces` `C0:F325`) |
| actor `+$26` (`$E026`) | `pieceEntry` | frame byte * 2: index into `weaponPieceTable` (`C0:F22D`, effect frames `Effect_StepScript`) |
| actor `+$24` (`$E024`) | `pieceHeader` | the piece record's header byte (`C0:F24F`) |
| actor `+$6C` (`effectStreamPtr`) | | destination of the piece tile words (`C0:F240`) |
| `D4:C000` (`data_D4C000`) | `Pieces_WeaponSets` | 73 x (tile base word, piece table address), index = weapon type or weapon byte 3 + `$12` (`C0:EAB2`) |
| `D4:3000`, `D3:6680`, `D0:C0E6` | piece tables (weapons / effects / caster) | `Actor_BuildWeaponPieces` picks the bank by `effectState` (`C0:F1F0`) |
| `D0:FFD0`, `D0:FFF0` (`data_D0FFF0`) | `Anim_FrameListPointers`, default list for map objects | `Actor_LoadAttackRecord` (`C0:EAFD`), `Entity_TrySpawn` |
| RAM `$0049` | (written by animation commands) | `$8A`/`$8B`/`$8C` store 0 / `$E0` / `$60`, `$BC` stores the operand; the handlers run with D = 0, so this is RAM `$0049`, not an actor field |
| actor `+$47` | (palette cycle 2 delay?) | command `$B9` stores `op << 4`, `$8D` clears it |
| actor `+$36/$37` | (frame skip) | commands `$AB-$AF` store N in both |
| `typeRecord+4` | | bits 0-6 subtracted from piece y (`C0:F261`, `C0:F31E`); bit 7 tested at `C0:D29C`; meaning not established |
| spell byte `$3A` | `char_power` (was `unk_3A`) | `effectPower` when the caster is a character (`$1FB` bit 7 = character, per names-name-c) |

## Corrections to earlier hand-offs

- `docs/formats/animation-scripts.md` (name-j): `$8A-$8C`/`$BC` write RAM `$0049`; `$B9`
  writes actor `+$47`; `$84` = bit 1, `$85` = bit 0; `$B0` loads a 15-colour palette from
  `C8:1000` (`Actor_LoadPaletteById`) outside object mode; effect-dialect frames are bytes
  `< $80` and `$FB-$FE` are 4-byte no-ops there; `AnimScript_SkipCommand` is consistent with
  the effect dialect (its only caller scans effect scripts).
- `$F9` (sound) consumes 4 bytes; four scripts start at the fourth byte of a `$F9` command
  (`D1:5C39`, `8467`, `85C9`, `86E5`): data laid out as if `$F9` took 3. In the game the
  script with the sound reads one byte out of step (e.g. the cast animation of spells
  `$06-$0B`).
- `docs/handoff/gfx.md` / `graphics.md` "Not identified": `D0:FFD0`, `D1:0000-F100`,
  `D1:F5B0`, `D1:F600`, `C8:1000-2DFF`, `D3:6668-E9FF`, `D4:3000-4D1B`, `D4:C000-FDB5`,
  `D0:C0E6-C7FF` are now claimed (anim / gfx codecs). `docs/handoff/maps.md` lists
  `C8:1000-2DFF` sprite palettes as open: now `Pal_Sprites` in the graphics codec.
- `docs/handoff/tables.md` said `D0:C0E6` holds 88 words pointing into `D0:C196-C68E`: the
  records run to `D0:C7FF` (the module_c_2 file starts at `D0:C68F`, so the anim manifest
  splits that range in two).
- Types `$F6-$F8`: type record `+7 = $2B90` and `+$B/+$D = $0640` point into the middle of
  other data; probably unused types.

## Open

- `D1:F101-F5AF` (1,199 bytes): no reader found.
- `D4:C000` word 0 (`* 24`): a tile offset; its target was not followed.
- `C8:0400`/`C8:0600` tile animation, `C8:0800-0CFD` palette animation, `C1:651A-664D`,
  `D0:BAC0-BDB9`, `D0:BB24`, `D0:BC34`, `D0:DEEC-FFCF` (code tail, then data): not done.
- Animation numbers and piece records have no names; the tables give structure only.
