# Animation data (bank `$D1`): tables, frame lists, scripts

Bank `$D1` from `D1:0000` to `D1:F101`, plus the frame-list addresses at `D0:FFD0`, holds
the animation data of the actor engine: attack animation choice tables, weapon offsets,
frame lists, animation tables, and the actor animation and effect scripts. The rest of the
bank is graphics: the rest of the digit tiles `Gfx_EffectDigitTiles` (`D1:F101-F5AF`), `D1:F5B0`
tiles and `D1:F600` colour sets, in the graphics codec from `D1:F118` on.

Codec: `tools/formats/anim/` (`cli.py extract | build | verify | manifest | report`),
manifest `db/assets/anim.txt`, text under the gitignored `assets/anim/`. The same codec
holds the sprite piece lists of banks `$D0`, `$D3`, `$D4` that the effect scripts and the
weapon frames select ([Piece lists](#piece-lists)). Own analysis
from the code; no outside source. Field names are those of `struct Actor`.

## Readers

Every way into the bank the code has; the codec follows all of them.

| Reader | Loads | Data |
|---|---|---|
| `Object_LoadTypeRecord` | type record (`D0:0000 + 16 * type`) to `typeRecord`; `+7` also to `attackAnimTable` | `+5` animation table, `+7` attack table, `+$B` / `+$D` frame lists |
| `Actor_LoadAttackRecord` | characters (slots 0-2): `attackAnimTable += weapon type * 240`; `animListPtr = D0:FFD0[set]`; `typeRecord+14 = $1040 + set * $100` (`+ $800` for slot 2; sets 8 and up use set 0). Monsters: `animListPtr` = type `+$B`, or `+$D` while `weaponType` bit 7 | attack tables, frame lists, weapon offsets |
| `Entity_TrySpawn` | `animListPtr = D0:FFF0` (`D0:FFD0[16]`) for map objects | frame list |
| `Actor_UpdateAnimation` / `Actor_RunAnimScript` | table entry to `animScriptStart`; frame list word; weapon offset byte (`typeRecord+14`) to `weaponOffset` | tables, scripts, frame lists, offsets |
| `AnimScript_Run`, `AnimScript_ExecCmd1Byte`, `AnimScript_ExecCmd2Byte`, `AnimScript_Cmd3Byte` / `AnimScript_Cmd4Byte` | commands, `$F1` sub-script calls | actor scripts |
| `Effect_StepScript`, `Effect_ExecScriptCommand` | `effectScriptPtr` / `effectScriptStart` | effect scripts |
| `Spell_StartEffect` | spell record word `+0` (caster script) | effect scripts |
| `Spell_LaunchMissiles`, `Effect_StartOnTarget` | spell block word `+4` (missiles, also the loop start) and `+6` (on the target) | effect scripts |
| item effects | item record word `+$C` (`Stats_Items`) | effect scripts |
| `Sprite_SetupPieceMorph` with `AnimScript_SkipCommand` | scans an effect script for its first frame | effect scripts |
| `AttackAnim_Choose` (callers `Actor_StartAttack`, `Actor_StartSwing`) | `D1:0000`, `D1:0240`, `D1:0480`, `D1:05C0` | attack animation choice |
| `Actor_LoadColorSet`, `Actor_StepPaletteCycle2` | `D1:F600 + 10 * n` | colour sets (graphics codec) |
| `Obj_LoadMirroredTiles` | `D1:F5B0`, `$50` bytes | 1bpp tiles (graphics codec) |

## Layout of the bank

| Range | Bytes | Content | Manifest label |
|---|---|---|---|
| `D0:FFD0-FFFF` | 48 | 24 frame-list addresses (bank `D1`): `[0-7]` character weapon sets, `[16]` map objects, `[22-23]` sets `$16` / `$17` | `Anim_FrameListPointers` |
| `D1:0000-023F` | 576 | attack choice, characters: 4 x 9 x 16 bytes | `AttackAnim_CharChoice` |
| `D1:0240-047F` | 576 | attack choice, monsters: 4 x 9 x 16 bytes | `AttackAnim_MonsterChoice` |
| `D1:0480-05BF` | 320 | animation number by weapon type: 8 x 40 bytes | `AttackAnim_ByWeaponType` |
| `D1:05C0-103F` | 2,688 | animation number by monster type: 32 bytes per type | `AttackAnim_ByMonsterType` |
| `D1:1040-203F` | 4,096 | weapon offsets, 16 tables of 256 bytes (character 1 sets 0-7, then character 2) | `Anim_WeaponOffsets` |
| `D1:2040-303F` | 4,096 | character frame lists, 8 x 256 words (`D0:FFD0[0-7]`) | `Anim_CharFrameLists` |
| `D1:3040-37BF` | 1,920 | character attack tables: 8 weapon types x 40 animations x 3 directions | `Anim_CharAttackTables` |
| `D1:37C0-3EB5` | 1,782 | animation tables of the characters and other types | (same range) |
| `D1:3EB6-3EFF` | 74 | `$FF` fill | (same range) |
| `D1:3F00-49B5` | 2,742 | frame lists of the other types (`+$B`, `+$D`, `D0:FFD0[16-23]`) | `Anim_FrameLists` |
| `D1:49B6-5B3D` | 4,488 | animation (`+5`) and attack (`+7`) tables of the monster types | `Anim_MonsterTables` |
| `D1:5B3E-5BFF` | 194 | `$FF` fill | (same range) |
| `D1:5C00-85C5` | 10,694 | actor animation scripts | `Anim_Scripts` |
| `D1:85C6-97C7` | 4,610 | effect scripts | (same range) |
| `D1:97C8-97FF` | 56 | `$FF` fill | (same range) |
| `D1:9800-F05F` | 22,624 | actor animation scripts | (same range) |
| `D1:F060-F100` | 161 | `$FF` fill | (same range) |
| `D1:F101-F5AF` | 1,199 | the rest of 50 3bpp digit tiles at `D1:F100` (`Effect_LoadDigitTiles` expands all 50; the byte at `D1:F100` is the first byte of tile 0, cut into this codec's range) | `Gfx_EffectDigitTiles` from `D1:F118` (graphics); `F101-F117` raw |
| `D1:F5B0-F5FF` | 80 | 10 1bpp tiles | `Gfx_MirroredObjectTiles` (graphics) |
| `D1:F600-FFFF` | 2,560 | 256 colour sets of 5 colours | `Anim_ColorSets` (graphics) |

Counts (USA ROM): 128 animation tables, 52 frame lists, 2,199 script labels (174 of them
effect scripts), 29 unreferenced scripts (212 bytes reached only from them), no
undecodable byte in the script section.

Extents: the code never states a length. An animation table is cut where the next table
(or a frame list, or the end of the table area) starts, a frame list where the next list
starts. Some short tables run on into the next one when indexed past their end; the codec
keeps them as consecutive pieces, so the round trip is exact whatever the true lengths are.

## Finding the script

1. When the word `facing`/`animId` (`+$10/+$11`) differs from `animKey` (`+$30`), the script
   is looked up again; `animKey = $FF` forces that (`AnimScript_Restart`). Otherwise, while
   `animDelay` (`+$12`) is non-zero it is decremented and nothing else happens; else reading
   continues at `animScriptPos` (`+$16`).
2. Direction `dir = facing & $0F`: 0 up, 1 down, 2 side (facing bit 7 = side facing left,
   frames are mirrored).
3. Table: with no action (`actionKind` `+$1C` = 0) the type's animation table (`typeRecord+5`,
   actor `+$75`). During an action `attackAnimTable` (`+$65`), or the type's table again
   when `animId` bit 7 is set (index `animId & $7F`).
4. Entry `(anim * 3 + dir) * 2` of the table is the script start (bank `$D1`); it goes to
   `animScriptStart` (`+$18`) and reading starts there.

## Frame lists

A frame entry names a frame number `n` (0-255); while `animStepActive` (`+$41`) is set,
`animStep` (`+$40`) replaces it (event op `Event_OpSetAnimStep`). Word `n` of the actor's
frame list (`animListPtr`, `+$2A`, bank `$D1`):

| Bits | Meaning |
|---|---|
| 8-15 | entry of the type's frame pointer table (type record `+2`, bank `$D2` for types `>= $80`, else `$D3`; see `graphics.md`); the record goes to `Sprite_ParseFrame` |
| 7 / 6 | `frameFlip` bits, combined with the script's flip bits (taken as they are while `animStepActive` is set) |
| 0-5 | 0 in the whole ROM |

Characters: `set` = the weapon type when the weapon record's byte 3 (`gfx_set` in
`weapons.tsv`) is below 4, else byte 3 + `$12`; `animListPtr = D0:FFD0[set]`.

## Script bytes

A byte `< $80` starts a **frame entry** (2 bytes); a byte `>= $80` is a **command**. The
same holds in both dialects (actor and effect).

### Frame entry: `b0 b1`

`frameFlags = b0 << 1`. `b1` is the frame number (effect scripts: the piece list entry,
`$FF` = no pieces).

| Bits of `b0` | Text | Meaning |
|---|---|---|
| 0-2 | `d=` | actor: 0-3 = frames to wait (`animDelay`), 4-7 = `shadowSize = d & 3` and no wait. Effect: wait `d & 3`; 4-7 no wait |
| 3-4 | `m=` | placement mode (`frameFlags` bits 4-5, `Object_DrawSprite`) |
| 5 | `h` | horizontal flip (`frameFlags` bit 6; toggled again when facing left) |
| 6 | `v` | vertical flip (`frameFlags` bit 7) |

After a frame entry the script stops for this frame; `frameChanged` (`+$0C`) counts up.

### Command lengths

| Bytes | Actor (`AnimScript_Run`) | Effect (`Effect_ExecScriptCommand`) |
|---|---|---|
| `$80-$AF` | 1 | 1 |
| `$B0-$EF` | 2 | 2 |
| `$F0-$F7` | 3 | 3 |
| `$F8`, `$FA` | 4 | 4 |
| `$F9` | 3 | 3 (`AnimScript_Cmd4Byte` steps 4, then backs up one byte for `$F9`: `dec animScriptPtr` at `C1:D4F9`) |
| `$FB-$FE` | 1 (own handlers in `AnimScript_Run`) | 4 (to `AnimScript_Cmd4Byte`, no effect) |
| `$FF` | 1 | 1 |

`AnimScript_SkipCommand` uses the effect lengths, except that it counts 4 for `$F9`; its only caller (`Sprite_SetupPieceMorph`)
scans effect scripts, so the two readers do not disagree in practice.

## Commands

Text names are those of `tools/formats/anim/script.py`. `cmd $XX ...` is written for codes
that do nothing; codes that do the same as another code keep their own byte through the
round trip (`$83` = `$82`, `$B3` = `$B2`, `$F3-$F7` = `$F2`).

| Code | Len | Effect |
|---|---|---|
| `$FF` | 1 | **end**. Actor: if a sub-script runs (`animCallActive` `+$5D`) return to `animReturnPos`; with no action restart the lookup (loop; `Actor_RunAiIfIdle` may run); attack actions clear `attackLevel` and set `attackRecoveryTimer = 50 + (100 - agility) / 2` unless a weapon trail runs; action `$30` during an event restarts at `animScriptStart`; otherwise the action ends (`actionKind`, `animId`, `animStepActive`, `scriptedActionPending`, speeds cleared). Effect: return from a sub-script, else the script has ended (carry to the caller) |
| `$FE` | 1 | actor only: hold on this byte while `status & $7B` |
| `$FD` | 1 | actor only: `effectState` 0 go on; `$20` start the spell effect (`Spell_StartEffect`) and stop; other values hold |
| `$FC` | 1 | actor only: hold while `effectState` bit 6 or `status & 3` |
| `$FB` | 1 | actor only: `WeaponTrail_Start`, go on |
| `$80` | 1 | object set-up mode (`$5C` bit 7) and slot >= 3: `colorCycle = $80`; else `Actor_RestorePalette` |
| `$81` | 1 | `baseColorSet` = byte 4 of the weapon record (`Stats_Weapons`, index `attackRecord`), `colorCycle2` off, load that colour set |
| `$82`, `$83` | 1 | `colorCycle2` off, load colour set `baseColorSet` |
| `$84` / `$85` | 1 | `displayFlags \|= 2` / `\|= 1`, `shakeTimer = 16` |
| `$86` / `$87` | 1 | `displayFlags \|= $40` / `$20` |
| `$88` | 1 | `displayFlags &= $0F` |
| `$89` | 1 | remove the actor: `slotState = 0`, `offscreen = 0` |
| `$8A` / `$8B` / `$8C` | 1 | `screenShake` (RAM `$0049`) = 0 / `$E0` / `$60` (handler runs with D = 0: not an actor field) |
| `$8D` | 1 | `colorCycle2Delay = 0`, then as `$C0` with operand `baseColorSet` |
| `$8E` | 1 | nothing |
| `$8F-$AA` | 1 | **move N**: speeds from `animSpeedTable` entry N (`7E:C700 + 4 * N`: x, y, z; x mirrored by facing; with `diagonalMove` set the x value also gives `ySpeed`; `$80` = keep) |
| `$AB-$AF` | 1 | **frameskip N**: `moveSkipDelay = moveSkipTimer = N` (N = code - `$AB`) |
| `$B0` | 2 | object set-up mode and slot >= 3: `colorCycle = $B0, op`; else `colorCycle = 0` and `Actor_LoadPaletteById` (15 colours from `Pal_Sprites + 30 * op`) |
| `$B1` | 2 | `baseColorSet = op`, `colorCycle2` off, load colour set op |
| `$B2`, `$B3` | 2 | `colorCycle2` off, load colour set op |
| `$B4` | 2 | `colorCycle` range from the two nibbles |
| `$B5` | 2 | `effectCounter = op`, `flashSavedBrightness = brightness`, `screenEffects \|= 4` |
| `$B6` / `$B7` | 2 | fade out / in: target 0 / `$0F`, `fadeDelay = fadeDelayReload = op`, `screenEffects \|= 1` |
| `$B9` | 2 | `colorCycle2Delay = op << 4` |
| `$BA` | 2 | `colorCycle2` range from the two nibbles |
| `$BC` | 2 | `screenShake = op` |
| `$B8`, `$BB`, `$BD-$BF`, `$D5-$EF` | 2 | nothing |
| `$C0-$C7` | 2 | **cycle2 N**: start `colorCycle2` over colour set op (`D1:F600`), parameters from `N = code & 7` |
| `$C8-$CF` | 2 | **cycle N**: object mode `colorCycle = code, op`; else start a palette cycle from palette op |
| `$D0` | 2 | x / y speed from the nibbles (sign-magnitude, x mirrored) |
| `$D1` / `$D2` / `$D3` | 2 | `ySpeed` / `xSpeed` (mirrored) / `zSpeed` = op (sign-magnitude) |
| `$D4` | 2 | the actor whose offset is in `animReturnPos` (the attack target `AttackAnim_Choose` stored there) takes this position, its speeds are cleared and it starts animation op (`animId = op`, `actionKind = $40`, `aiWaitAnimEnd = $80`, `animKey = $FF`) if its `effectState` is 0 or `$40` |
| `$F0` | 3 | x (low nibble of a), y (high nibble of a), z (low nibble of b) speeds |
| `$F1` | 3 | **call LABEL**: sub-script (`animCallActive = 1`, `animReturnPos` = next command); one level only |
| `$F2-$F7` | 3 | colour math: `TS = tsShadow & $F8`, `CGADSUB = (b & $80) \| $23`, `COLDATA = a`, `colourMathTimer = (b & $7F) + 1`, `screenEffects \|= $10` |
| `$F8` | 4 | y, x (mirrored), z speeds in that byte order; y and x turned into sign-magnitude |
| `$F9` | 3 | **sound a b**: sound effect a, volume b, panned by `screenX` (the handler reads a third byte into `animCmdOperands+2` but steps back over it) |
| `$FA` | 4 | nothing |

Corrections to the previous version of this page: `$8A-$8C` and `$BC` write `screenShake` (RAM `$0049`),
not actor `+$49`; `$B9` writes `colorCycle2Delay` (actor `+$47`, which `$8D` clears), not the `colorCycle2`
record; `$84` sets bit 1 and `$85` bit 0; `$B0` outside object mode loads a 15-colour
palette from `C8:1000` (now `Pal_Sprites` in the graphics codec), not a colour set; only
`$80-$AF` reach `AnimScript_ExecCmd1Byte`; in effect scripts frames are bytes `< $80` and
`$FB-$FE` are four-byte no-ops; `AnimScript_SkipCommand` and the interpreters agree once
the dialect is taken into account.

## Effect scripts

Read by `Effect_StepScript` once `animDelay` has run out, with the same bytes:

- A frame entry stores `b0 << 1` in `frameFlags`, the wait in `animDelay`, `b1 * 2` in
  `weaponPieceIndex` (entry of the piece table `weaponPieceTable`) and 0 in `weaponOffset`; `b1 = $FF` sets
  `effectPieceCount = 0`.
- `$FF` returns from a sub-script or ends the script; the caller then launches the
  missiles (cast script), loops back to `effectScriptStart` (missiles) or ends the effect.
- Starts: spell record word `+0` (caster), block words `+4` (missiles) and `+6` (target),
  item record word `+$C`. Spell blocks (8 bytes at `+8 * n`, `n` = 1-6) are chosen by cast
  level (`Spell_GetEffectBlockOffset`); see `tables.md`.

The effect scripts lie in `D1:85C6-97C7`; no byte is read in both dialects.

## Attack animation choice

`AttackAnim_Choose` returns the `animId` of an attack. Index
`i = choice * 144 + attackLevel * 16 + kind * 4 + (combatFlags & 2) + (frameCounter & 1)`, where `choice`
(0-3) and the target come from `AttackAnim_GetTargetRange`, `kind` is 1 / 2 / 3 for the target's `status` bit 0 / 1 / 4 (else 0)
and `combatFlags` is the target's (both only for a live target). The target's offset is left in the attacker's `animReturnPos`.

- Characters: `n = D1:0000[i]`, `animId = D1:0480[weapon type * 40 + n]` (an animation of
  that weapon type's attack table).
- Monsters: `n = D1:0240[i]` (`+ $10` while `weaponType` bit 7), `animId = D1:05C0[type * 32 + n]`.

The monster table has room for 84 types before `D1:1040`; the codec ends it there.

## Weapon offsets

`D1:1040 + set * $100` (character 1) and `D1:1840 + set * $100` (character 2), one byte per
frame number: low nibble x, high nibble y. `Actor_UpdateAnimation` copies the byte for the
current frame to `weaponOffset` (slots 1 and 2; every other actor gets 0), and `Actor_BuildWeaponPieces`
adds the offsets to the weapon piece positions.

## Text form

Five files under `assets/anim/`: `frame_lists.txt`, `attack_choice.txt`,
`weapon_offsets.txt`, `tables.txt`, `scripts_v2.txt` (renamed from `scripts.txt` when `$F9` became three bytes, so older asset trees keep building). One assembler-like grammar:

```
.org D1:5C00                 segment start (ROM address); segments are the manifest ranges
NAME:                        label: letters, digits, `_`, `.`
NAME = OTHER + 3             a label 3 bytes after another (a script starting inside a command)
.actor / .effect             dialect of the script lines that follow
frame 12 d=3 m=1 h v         frame entry
call NAME                    any command by its text name; `cmd $XX ...` for the rest
.byte $01 $02 / .word NAME $1234 / .fill 74 $FF
anim UP DOWN SIDE            words of an animation table (labels or $XXXX)
frames 12 12h 13v $1234      frame-list words: frame-table entry + flips, or raw
offsets 0,0 -1,2             weapon offset bytes (x,y)
# comment
```

Labels are names: the build lays everything out in file order and fills every pointer
(table entries, `call`, `D0:FFD0`) from the labels, so scripts can be edited, moved, added
or removed inside their segment; a segment that outgrows its range is an error. Generated
names: `anim_tNN` (animation table of type NN), `attack_<weapon type>` / `attack_tNN`,
`frames_setN` / `frames_tNN`, scripts after their first user
(`<table>.<anim>.<up|down|side>`, `spellNN.cast`, `spellNN.bN.missile|target`,
`itemNN.effect`, `<script>.sub` for called scripts, `unref_XXXX` for unreferenced ones).

Other codecs refer to these labels: the type table (`assets/vm/ai/types.txt` columns
`anim`, `attack`, `frame_list`, `frame_list_alt`), `spells.tsv` (`cast_script`,
`bN_missile`, `bN_target`) and `items.tsv` (`effect_script`). Renaming a label means
renaming it there too. Other codecs ask the anim codec for the labels through
`tools/formats/anim/cli.py: labels()`.

## Piece lists

Extra sprite pieces of an actor (weapon, spell and item effect pictures), built by
`Actor_BuildWeaponPieces` whenever `frameChanged` is set. The actor's
`weaponPieceTable` is the address of a word table; the word at `weaponPieceIndex` (frame byte
`* 2`: the frame number of the weapon frame or of the effect script's frame entry) is the
address of a record. The bank follows `effectState`:

| Bank | effectState | Tables | Records | Table comes from |
|---|---|---|---|---|
| `$D4` | other values | `D4:3000-4D1B` | `D4:C124-FDB2` | `D4:C000 + 4 * set` word 2 (`Actor_LoadAttackRecord`; `set` as for the frame list, 73 entries; word 0 `* 24` = tile base) |
| `$D3` | `$C0`-`$FF` | `D3:6680-7019` | `D3:701A-E905` | spell block `+2`, item `+$A` (`docs/formats/tables.md`) |
| `$D0` | `$80`-`$BF` | `D0:C0E6-C195` | `D0:C196-C7FF` | `D0:2A80 + 4 * spirit` word 2 (`Spell_StartEffect`) |

Record:

| Part | Bytes | Meaning |
|---|---|---|
| header | 1 | low nibble = piece count n (`effectPieceCount`; 11 or more = no pieces, the rest is not read); bit 4 = coordinates doubled (else used as stored); bit 5 = morph (`Sprite_StartPieceMorph`) / swing-arc form when `effectState` is `$C0`; bit 6 = tail follows; bit 7 = with both piece lists drawn, these pieces go before the frame's own (`Object_DrawSprite`). With n = 0 only the tail |
| tiles | var. | n * 4 tile numbers (four 8x8 tiles per piece, numbered from `$2000 + actor offset * 8`): byte `< $80` one tile (`$7F` = blank, `$CB00`); `$80 + k, t` = k + 1 copies of t; `$C0 + k, t` = tiles t, t + 1, ... (k + 1 of them). Reading stops as soon as n * 4 are made, even inside a run |
| coordinates | 2n | per piece a y byte and an x byte: bit 7 = flip (v for y, h for x), bits 0-6 signed, doubled then halved unless header bit 4; plus the weapon offset (`+$25`) and mirrored with the frame flips (`Actor_DecodeWeaponPieces` for `effectState` `$E0`) |
| swing arc | 1 + 2k | instead of the coordinates when header bit 5 is set and `Actor_BuildSwingArc` takes the record: a byte k, then k & `$3F` pairs; five records of bank `$D3` have this form |
| tail | 2 / 3 | header bit 6: the weapon hit box, 2 bytes (bit 4 clear: x/y nibbles * 4, then the size byte) or 3 bytes (bit 4 set: y, x, size), read only when `effectState` is 0 (`weaponBoxOffset`, `weaponBoxSize`; cleared otherwise) |

Text (`assets/anim/pieces.txt`): word tables as `.word` lines of record labels
(`pc_D4C124`; table labels `wpieces_setNN`, `epieces_spellNN_bN`, `epieces_itemNN`,
`cpieces_spiritN`), one line per record:
`pc_D3701A: piece $A4 tiles $00 $01 $7F*3 $10+4 ... at 3,-4 5,6hv [arc $0F ...] [tail $12 $34]`.
The spell, item and spirit tables of the tables codec name the piece tables by these labels
(`bN_pieces`, `pieces`). Counts: 158 named tables, 2,661 referenced records (5 in the
swing-arc form), 34 unreferenced records that fill gaps between them, 9 bytes that do not
decode (`D4:CFF1`, `D4:D000`, `D4:D00E`, 2 bytes each; `D4:FDB3-FDB5`), 24 bytes at
`D3:6668-667F` with no reader (`$0EB0` then zeros).

## Oddities in the data

- **`$F9` is three bytes, but `AnimScript_SkipCommand` counts four.** The interpreters
  step over `sound` with `AnimScript_Cmd4Byte`, which adds 4 to the script pointer and
  then, for `$F9` only, takes one back (`C1:D4F9`); an emulator trace agrees (`$F9` at
  `D1:5E92`, next command read at `D1:5E95`). Earlier versions of the codec decoded `$F9` as four
  bytes: it read the following command's first byte as a third operand, so the scripts
  that start right after a `sound` (`D1:5C39`, `D1:8467`, `D1:85C9`, `D1:86E5`) looked as
  if they began inside it, and the `$F1` calls that follow a `sound` (68 places) were never
  seen as calls. The text form is now `sound A B` and those calls are labelled calls.
  `AnimScript_SkipCommand` (used by `Sprite_SetupPieceMorph` to scan a script)
  still counts 4 for `$F9`, so that scan goes wrong after a `sound`; a game quirk, not a
  data question.
- Types `$F6-$F8` point `+7` at `D1:2B90` (inside the character frame lists) and `+$B` /
  `+$D` at `D1:0640` (inside the monster choice table): not followed; they stay numbers in
  `types.txt`.

## Open ends

- `D4:C000` word 0 (`* 24`, a tile offset): where it points was not followed.
- What the parts of the attack choice index mean in play (`AttackAnim_GetTargetRange`'s bands, `combatFlags` bit 1).
- Animation numbers have no names; the tables give structure, not meaning.
