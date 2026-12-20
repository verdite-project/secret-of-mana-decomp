# Module `object_4` (C2:7802-A000, C2:D3F9-FFFF)

Boss handlers of the set-up object engine (name-p), plus the data block at the top of bank
`$C2`. Every routine runs under the far entries of `C2:0000` (D = `$0200`, DB = `$7E`,
M = X = 16), X = the record (`setupCurObject`). Mechanics of handlers, states and records:
`docs/modules/object_1.md`; scripted objects and action scripts: `docs/formats/action-scripts.md`.
239 of the 240 routine entry points are named (`C2:9FF8`, 6 dead bytes after
`Projectile_RegisterHit`, a copy of its last three instructions, left automatic).

## Identification

The set-up type that installs a handler is the monster id (`assets/tables/monsters.tsv`);
`assets/vm/setup/scripts.oss` gives the script of each type.

| Code | Installed by | Boss |
|---|---|---|
| `7802-7AF3`, `EFBE` | object_3 tables `GreatViperSegment_States` / `GreatViperTail_States`, record 10 `extraStates` (`C2:ED17`), record 10 script op `$10` (`7A29`) | Great Viper / Dragon Worm (body segments, tail ends, death states) |
| `7AF4-8454` | `spawn_main $1811, code:C27AF4` of types `$58` / `$61` | Wall Face / Doom's Wall: wall, two eyes (monster types `WallFace_EyeTypes` = Chamber's Eye / Doom's Eye), a caster per eye, an overlay per eye |
| `8455-8AFB` | `spawn_main $9C11, code:C28455` of types `$6A` / `$7C` | Lime Slime / Dread Slime: slime, Mode 7 body, thrown blobs, palette cycler |
| `8AFC-8EEF` | record 11 (`C2:F00C`) of `D0:BC34`, types `$73` / `$75` / `$77` | Snow / Red / Blue Dragon: record routines, action-script routines (ops `$02 $04 $10`), two part records |
| `8F20-98D9` | `spawn_main $180D, code:C28F33` and `run code:C28F20` of type `$7F` | Mana Beast (Mode 7) and its glow sprite |
| `98DA-9FF7` | `SetupObj_SpawnProjectile` (object_2): handler `DC:E683[kind]`, 31 kinds | projectiles of the bosses |
| `D3F9-D450` | `spawn $2000, code:C2D3F9` of type `$70` | Kettle Kin: colour pulse task |

The eight projectile handlers check the parent's `Actor::status` bit 15 first (dead parent ->
free). Kinds by handler: `994D` 0-2 4-9 16-20 25 26 (effect on the target), `995D` 10-15
(flying shot, 16 directions), `996D` 27, `997D` 21-24 (one or all characters), `998D` 3,
`999D` 28 (Doom's Wall pull), `99AD` 29, `99BD` 30 (Doom's Wall drop). Projectile params:
`struct Projectile` (parent, target record, kind, palette id `DC:E6C1[kind]`, target slot;
bit 2 of the slot = all characters in turn). Per-kind tables in bank `$DC`: sprite scripts
`DC:E6FF` / `E73D`, sounds `E77B` / `E7B9`.

## Behaviour notes

- Great Viper segments trail their leader five moves behind through a path queue and pass a
  signal word down a 3-stage delay line; `$FFFF` makes each segment play its hurt script in turn.
- Wall Face: the wall gives turns to wall / left eye / right eye in order, skipping dead parts.
  An eye's turn is an order word (`WallFace::eyeOrder`) carried out by its caster (projectile
  kinds `$0A $10 $17`, spells 6 Freeze, 8 Energy Absorb, `$13` Thunderbolt, `$0B` Cure Water on the wall; names from assets/tables/spells.tsv). The wall casts spell `$21` (Revivifier, `WallFace_ReviveEye`) on a dead
  eye (the eye returns to life when its status clears). With both eyes dead Wall Face advances;
  at `mapY >= $118` the characters' HP is set to 0. Doom's Wall instead fires kinds 28 / 30.
- Lime Slime changes element after each blob (absorb/element word from `LimeSlime_Elements`,
  colour row 13, sound `$86`); its Mode 7 body grows as HP falls. Dread Slime shrinks, and casts
  back a spell id found in byte `+$0A` (`LimeSlime_CounterSpells`; the writer is outside this module).
- Mana Beast states (index: routine): 0 Start -> 8 StartFlyIn -> 1 ZoomOutOfView -> 2 WaitTurnAnim
  -> 3 StartDive -> 4 DiveAtParty (hits all) -> 9 RecoverFromDive -> 10 StartFall -> 5 ShrinkAway
  (hits all) -> 14 ShowRisingForm -> 6 DescendFromTop / 13 AscendFromBottom -> 11 Hover (spells)
  -> 12 ShrinkToRise -> 15 ShowFlyByForm -> 7 FlyAcross -> 17 RestartFlyIn -> 1 ...; death:
  11 -> 18 CheckDefeated -> 19 DeathBurst -> 16 FinalZoom (frees). State 20 is not reached by
  the code read. The Mode 7 matrix is written to `setupMode7Matrix` by `ManaBeast_UpdateMatrix(XY)`.

## Data in the module

| Range | Content | Status |
|---|---|---|
| `C2:D451-F0xx` | scripted-object records 6, 1, 14, 12, 5, 3, 9, 13, 4, 8, 7, 10, 11 (13 words each, at `D451 D658 D8D8 DAEA DD35 DF9E E120 E2F5 E5AD E82E EB49 ECFD F00C`), each followed by its action lists, action table and scripts | raw; for the action-script codec (data3). `Dragon_Record` label at `F00C` only |
| `C2:EFBE-EFDB` | `GreatViper_ReleaseTargetQuiet` (code inside record 10's area) | code |
| `C2:EFDC-EFF3` | caster attack jump tables | jump tables (tracer) |
| `C2:EFF4-F00B` | eye-overlay frame / script word tables | typed `words` |
| `C2:F19C-FFDB` | 114 palette rows of 32 bytes, addressed by `D0:BB24` (read by `C2:26C7`/`2720`) | raw `.incbin` (graphics content); label `Setup_PaletteRowData` |
| `C2:8A71-8A90` | 8 (x, y) unit words, no reader found (no static reference, no coverage read) | raw, automatic |

Code operands inside the action scripts that point at this module (evidence for script use):
record 10 op `$10` -> `7A29`; record 11 ops `$02` -> `8CFB` (6x), `8D29`, `8D82` (3x); op `$10`
-> `8D42`, `8D62`; op `$04` -> `8D89`, `8DA5`, `8DC1`. Record 11's `idle`/`decide`/`init`/`death`
words -> `8B31`, `8C20`, `8AFC`, `8CFA`. Record 10's `extraStates` table `C2:ED17` -> `7A56 7A6B 7A82
7AAA 7ABD 7AD0`.

## Structures

`structs.txt`: `ViperSegment`, `WallFace`, `WallFaceEye`, `WallFaceCaster`, `WallFaceOverlay`,
`LimeSlime`, `LimeSlimeBody`, `LimeSlimeBlob`, `LimeSlimeFlash`, `Dragon`, `DragonPart`,
`ManaBeast`, `Projectile`. Common fields come from `SetupObject` through `X=`/`Y=` contexts; the
545 operand overrides (`operands.txt`) give the per-object fields, `Actor` fields, and
character-record operands (generated by a scratch script, checked by hand).

## Proposed split

`object/viper_parts.s` (7802-7AF4), `object/wall_face.s` (7AF4-8455), `object/lime_slime.s`
(8455-8AFC), `object/dragon.s` (8AFC-8F20), `object/mana_beast.s` (8F20-98DA),
`object/projectile.s` (98DA-A000), `object/boss_data.s` (D3F9-FFFF, with the colour pulse code
moved next to Kettle Kin in object_2 if the coordinator wants).

## Not understood

- Actor byte `+$0A` (Dread Slime counter spell; `WallFace_PushCharacters` writes 5 there), `+$92`
  (`$3000` in the eye start), bytes `$46 $47 $74` cleared by the eye start: left raw.
- The head's params+4 word that feeds the Great Viper signal line (written in object_3).
- Spell ids are numbers only (no spell table names applied).
