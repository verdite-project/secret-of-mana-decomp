# Record tables

Fixed-layout rows of game data: weapon, monster, spell, armour and item stats, the
character level tables, monster treasure, and the shop data. They are read by the
combat/stat code of module B (`C0:3800-5DFF`, `C8:E0B0-EFEF`, `D0:4C82-4ECF`), by the
object engine in bank `$C1`/`$C2` and by the ring menu / shop code of module C
(`C0:6400-7FFF`, `D0:C68F-DEEB`).

Codec: `tools/formats/tables/` (`cli.py extract | build | verify | manifest`). Each table
becomes one TSV file under the gitignored `assets/tables/` (shops: `shops.txt`), one
row per record, one named column per field; the build regenerates every byte, including
fillers and the addresses inside the shop data. Analysis is static only (no emulator).

Column names follow the code that reads the column. A column whose reader was not found,
or whose effect is not understood, is `unk_NN` (NN = offset in the record, hex) and kept
exact. Columns in parentheses (`(name)`, `(level)`) are informational: looked up from the
string table at extract time and ignored by the build.

Object record fields below are offsets into the `$200`-byte record at
`7E:E000 + $200 * slot` (characters in slots 0-2); the combat code addresses them as
`$E1xx,X` with X = record - `$E000` and DBR = `$7E`. See `docs/handoff/tables.md` for the
field list.

## Value formats in the TSV

| Format | Example | Meaning |
|---|---|---|
| decimal | `75` | number |
| hex | `$1600` | number (status words, flag bytes, ids) |
| flags | `earth\|fire`, `-` | set bits by name; `bitN` for unnamed bits; `-` = none |
| enum | `sword`, `$38` | a name from the column's list, else hex |
| bonus | `+5` | 2-bit stat bonus code: `0`, `+1`, `+5`, `-5` (table `C0:4B79`) |
| raw | `00 1F 3C` | opaque bytes |

## Ranges

| Range | Records | Table | File |
|---|---|---|---|
| `D0:1000-1BFF` | 256 x 12 | weapons and monster attacks | `weapons.tsv` |
| `D0:1C00-2A7F` | 128 x 29 | monster stats | `monsters.tsv` |
| `D0:2A80-2A9F` | 8 x 4 | caster colour sets and piece table per spirit | `spell_2a80.tsv` |
| `D0:2AA0-3A2F` | 42 x 64 + 1,296 x `$FF` | spells | `spells.tsv` |
| `D0:3A30-3A4F` | 16 x 2 | no reader found | `unref_3a30.tsv` |
| `D0:3A50-3CCF` | 128 x 5 | monster treasure (chest) | `drops.tsv` |
| `D0:3CD0-3ECF` | 256 x 2 | increasing words, no reader found | `unref_3cd0.tsv` |
| `D0:3ED0-414F` | 64 x 10 | armour (record 63 all `$FF`) | `armor.tsv` |
| `D0:4150-420F` | 12 x 16 | items | `items.tsv` |
| `D0:4210-4B57` | 3 x 99 x 8 | character stats by level | `levels.tsv` |
| `D0:4B58-4C81` | 99 x 3 + 1 x `$FF` | experience to the next level | `exp.tsv` |
| `D0:BDC1-C0E5` | 115 x 7 | attack stats of non-weapon attackers | `attacks.tsv` |
| `D8:FB80-FD0C` | (structured) | price groups and tables, shop lists, upgrade costs | `shops.txt` |
| `D8:FD60-FD6F` | 8 x 2 | offsets into the ring entry words | `ring_offsets.tsv` |
| `D8:FD70-FD7D` | 7 x 2 | addresses of the 6-entry spell groups, one per spirit | `ring_groups.tsv` |
| `D8:FD7E-FF17` | 204 x 2 | ring menu entry word per item id | `ring_entries.tsv` |
| `D8:FF18-FFCB` | (structured) | ring entry angles for rings of 1-12 entries | `ring_angles.tsv` |

Boundaries: the record size and index come from the readers listed below; ends are the
start of the next table read by code (`D0:1C00`, `D0:2A80`, `D0:2AA0`, `D0:3A50`,
`D0:3ED0`, `D0:4150`, `D0:4210`, `D0:4B58`, `D8:FD70`, `D8:FD7E`, `D8:FF18`), the code at
`D0:4C82`, the pointer table at `D0:C0E6` (88 words pointing into `D0:C196-C68E`; weapon piece records, read by `Actor_BuildWeaponPieces` for `effectState` `$80-$BF`, see `docs/handoff/data2.md`), and the
zero fills core types at `D8:FD0D-FD5F` and `D8:FFCC-FFFF`. `D0:0000-0FFF` (object type table) belongs to the `vm` codec.

Record order follows the string table of the `$CA` event block (`names.py`): weapon `n`
is string `$832 + n` (rows `$00-$47`), monster `n` is `$8CF + n`, spell `n` is `$800 + n`,
armour `n` is `$87A + n`, item `n` is `$8BA + n`.

## Weapons `D0:1000` (12 bytes, index = object field `$1E3` / `$1E8`)

Readers: `C0:4860` sets the long pointer `$C0` to the record of `$1E8` (or `$1E9` when
`$1E4` bit 7 is set); `C0:49AA`, `C0:4A0C`, `C0:4AFF`, `C0:456D`, `C0:45BB` read through it
with `LDY #$10nn`; `C0:EA41` (graphics) reads bytes 0, 3, 4 by `$1E3`; `C1:16A5`, `C0:4D19`,
`C0:76AA` read byte 0.

| Off | Column | Evidence |
|---|---|---|
| 0 | `weapon_type` | copied to `$1E4` for monsters (`C0:48DF`); `$1E4` selects the weapon-level nibble of `$1C0-$1C3` (`C0:48E6`) and halves the critical rate for types > 4 (`C0:4A0C`). Rows `$00-$47` are 8 groups of 9 with values 0-7, in the order of the weapon-type names of the status screen (glove, sword, axe, spear, whip, bow, boomerang, javelin) |
| 1 | `wis_bonus` `int_bonus` `con_bonus` `agi_bonus` | bits 0-1, 2-3, 4-5, 6-7: bonus codes added to `$18C`, `$18B`, `$18A`, `$189` (`C0:4AFF`) |
| 2 | `str_bonus`, `unk_02_bits` | bits 0-1 added to `$188` (`C0:4AFF`); bits 2-7 not read there |
| 3 | `gfx_set` | `Actor_LoadAttackRecord` (`C0:EA41`, `C0:EA6B`): below 4 the weapon type is used, else byte 3 + `$12`; the result picks the frame list `D0:FFD0[set]`, the weapon offsets `D1:1040 + set * $100` and the piece table `D4:C002[set * 4]` (`docs/formats/animation-scripts.md`) |
| 4 | `color_set` | `C0:EA5C`: copied to object `$069` when that is 0; `$81` in an animation script loads colour set byte 4 of the attack record (`D1:F600 + 10 * n`) |
| 5 | `species` | `$194`, one byte (`C0:49F1`); `$195` is the attack element that saber spells add (names-name-c). `C0:50CA` reads `$194` as a word against the target's `$1A2` (result 1) and `$1A0` (result 4), so it tests species and element together. Bit meanings not established |
| 6 | `critical` | `$196 = 3 * weapon level + byte 6`, halved for types 5-7 (`C0:4A0C`); `C0:5338`: a random number below `$196` doubles the damage (`ASL $89` at `C0:537C`) |
| 7 | `hit_pct` | `$197 = byte 7 + agility / 4`, at most 99 (`C0:49AA`) |
| 8 | `attack` | `$198 = byte 8 + strength` (`C0:49AA`) |
| 9-10 | `status` | `$199` (`C0:49AA`); `C0:512A`: applied to the target when not masked by its `$1AA` and a random number below 100 is under `$1F7` |
| 11 | `status_chance` | `$1F7` (`C0:456D`, `C0:45BB`), the percentage of `C0:5137` |

## Monsters `D0:1C00` (29 bytes, index = object type `$00-$7F`)

Readers: `C0:55EC` (object set-up, copies the record into the object), `C0:474F`
(re-copy of the combat fields, by `$180` or `$1E7`).

| Off | Column | Object field | Evidence |
|---|---|---|---|
| `00` | `level` | `$181` | the field the character level table is indexed by (`C0:466D`); `C0:42C2` compares it with 10/15/25/30/36 |
| `01` | `hp` | `$182`, `$184` | current and maximum (`$184` also = level table word 0; `Event_OpRestore` copies `$184` to `$182`) |
| `03` | `mp` | `$186`, `$187` | current and maximum; spell cost is subtracted from `$186` (`C8:E711`, `C0:3F78`) |
| `04` `05` `06` `07` | `strength` `agility` `intelligence` `wisdom` | `$188` `$189` `$18B` `$18C` | the stat fields of the character records (see the level table); used by the formulas of `C0:49AA` / `C0:4A75` |
| `08` | `evade_pct` | `$1A4` | the field `C0:4A75` builds from agility / 4 + armour byte 2 |
| `09` | `defense` (word) | `$1A5` | constitution + armour byte 1 for characters (`C0:4A75`); capped at 999 (`C0:4BF9`) |
| `0B` | `magic_evade_pct` | `$1A7` | wisdom / 4 + armour byte 4 for characters |
| `0C` | `magic_defense` (word) | `$1A8` | wisdom + armour byte 3; capped at 999 |
| `0E` | `absorb_flags` | `$192` (`absorbFlags`) | bit 5 `reverse_hp_absorb` (`C0:51A4`, `C8:EB61`), bit 6 `reverse_mp_absorb`; other bits kept as numbers |
| `0F` | `elements` | `$193` -> `$1A3`, `$1A1` | `C0:4A53`; the same masks armour byte 6 builds; spell byte `$3C` is tested against them (`C8:E8A0`) |
| `10` | `exp` (word) | `$18D` | |
| `12` `13` | `spell_power_lo`, `spell_power_hi` | `$1FD`, `$1FE` (`spellPower`) | byte 0 for the spells of the first three spirits, byte 1 for the rest (`db/global/structs.txt`) |
| `14` | `status_protect` (word) | `$1AA` | the mask `C0:512A` tests the inflicted status against (armour bytes 7-8 for characters) |
| `16` | `unk_16` | - | not read by either copier; 0 in every record |
| `17` | `weapon` | `$1E8`, `$1E3` | weapon-table record used for the monster's attack (`C0:4860`) |
| `18` | `weapon_far` | `$1E9` | used instead of `$17` when `$1E4` bit 7 is set (`C0:48B6`, read at `C0:48BC`) |
| `19` | `flag_0` `death_type` `unk_19_bit5` `flag_6` `flag_7` | `$1CA`, `$1B1` | bit 0 -> `$1B1` bit 0, bit 7 -> `$1B1` bit 1, bit 6 -> `$1B1` bit 2 (`C0:5697`); at death bits 1-4 give the object type `$F9 + n` the monster turns into (`C0:426F`) |
| `1A` | `magic_level`, `weapon_level` | `$1C4`, `$1C0` | low / high nibble (`C0:56C3`). The high nibble goes to `$1C0`, which `Stats_GetWeaponLevel` (`C0:48E6`) reads for monsters; the low nibble goes to `$1C4`, read by `Spell_GetMagicLevel` (`D0:4E6E`). (The two columns were swapped before; correction from names-name-c) |
| `1B` | `gold` (word) | `$1C8` | |

The actor kind byte `$1FB` (`kindFlags`) is not in the record; `Stats_ClassifyActor`
(`C0:4841`) sets it from the type: bit 7 playable character (types `$80-$82`), bit 6 types
`$57`+ (bosses), bit 5 types `$83`+, bit 4 types `$55`/`$56`, bit 0 the three Shadow X
(names-name-c). Readers that test bit 7 therefore pick out characters, not monsters.

## Spells `D0:2AA0` (64 bytes, index & `$7F`)

Readers: `C1:8654`, `C1:8707`, `C1:8775`, `C1:87C2`, `C1:8B82` (bytes 0-7, the spell
object), `D0:CEBF` (bytes `$38`, `$3F` for the menu), `C0:3F69`, `C8:E6D4-EB04` (through the
pointer `$DC`, `LDY #$2ADn`). 42 records (`EARTH SLIDE` - `LUCID BARRIER`), then `$FF` to
`D0:3A2F`.

| Off | Column | Evidence |
|---|---|---|
| `00` | `cast_script` (word) | effect script of the caster, bank `$D1` (`Spell_StartEffect` `C1:8707`); a label of the anim codec |
| `02` | `tiles` (word) | effect tiles for cast levels 0-7 (`Spell_LoadEffectTiles` `C1:8654`; low 11 bits x 24 used by `C1:8682`) |
| `04` | `tiles_l8` (word) | the same for level 8 on one target |
| `06` | `tiles_l8_multi` (word) | the same for level 8 on several targets |
| `08-37` | `bN_colors` `bN_kind` `bN_pieces` `bN_missile` `bN_target` | six 8-byte blocks, N = 1-6, picked by `Spell_GetEffectBlockOffset` (`C1:86DA`): offset `(level & $0E) * 4 + 8`, level 8 on several targets `$30`, so levels 0-1 -> block 1, 2-3 -> 2, 4-5 -> 3, 6-7 -> 4, 8 -> 5, 8 multi -> 6. In a block: `+0` colour set (`effectColorSet`, `C1:879A`, `C1:8802`), `+1` missile kind (object `$110/$120/$130`, `C1:8BB6`), `+2` piece table (object `$06A`, `C1:87A8`, `C1:885A`), `+4` missile effect script (object `$0FC/$0FE`, `C1:87AF`), `+6` effect script on the target (`Effect_StartOnTarget`, `C1:8853`); scripts are anim labels |
| `38` | `targeting` | `7E:1842` (`D0:CED4`), menu target selection; values `$81` `$01` `$80` `$A0` `$40` `$00` |
| `39` | `unk_39` | |
| `3A` | `char_power` | `effectPower` `$96` (`C8:E7CF`-`E7D4`) when the caster is a character (`$1FB` bit 7; earlier read as "monster") |
| `3B` | `hit_pct` | `$8D` = byte `$3B` + `$91` / 4, at most 99 (`C8:E8C0`), the same shape as the weapon hit rate |
| `3C` | `element` | tested against the target's `$1A3` (result 1) and `$1A1` (result 4) (`C8:E8A0`). Bit n is the element of the spells of one spirit, which fixes the bit names: earth wind water fire dark light moon tree |
| `3D` | `status` (word) | OR-ed into the target's `$199` (`C8:EADF`), and `$9A` (`C8:E88E`) |
| `3F` | `mp_cost` | subtracted from `$186` (`C8:E711`); compared with it (`C0:3F78`, `C1:1E42`) |

`D0:2A80` (8 x 4, `spell_2a80.tsv`), index `spellSpirit` (object `$177 & 7`), read by
`Spell_StartEffect` (`C1:8707`): byte 0 low nibble = caster colour set for characters 0-1,
high nibble for character 2 (used as `n | $F0`), byte 1 not read, word 2 = piece table
(object `$06A`) of the cast animation.

## Monster treasure `D0:3A50` (5 bytes, index = object type)

Readers: `C0:56FE` (byte 0 -> `$1CE`, by `$1E7`), `C8:E0B0` and `C8:E12C` (bytes 1-4, by
`$1CA`, which `C0:4300` sets to `$1E7` when the monster dies).

| Off | Column | Evidence |
|---|---|---|
| 0 | `chest_chance` (bits 0-5), `chest_always` (bit 6), `unk_00_bit7` | `C0:4292`: a chest appears when bit 6 is set or `chance >= random(1..64)`; bit 7 decrements `$182` |
| 1 | `unk_01_lo`, `agility_check` (bits 4-7) | `C8:E0FD`: `value * 8` compared with `$189` (agility) of the object |
| 2 | `unk_02_lo`, `drop_b_chance` (bits 3-5), `kind` (bits 6-7) | `C8:E12C`: random(0..63) < chance picks `drop_b`, else `drop_a`; `kind` decides which pick is paid as gold (`C0:39CF`) and which is an item: `gold`, `item`, `a_gold_b_item`, `a_item_b_gold` |
| 3 | `drop_a` | gold amount or item id (items: `< $80` -> `C0:58DB` with id + `$48`; `>= $80` -> `$1C9`) |
| 4 | `drop_b` | same |

## Armour `D0:3ED0` (10 bytes, index & `$3F`)

Readers: `C0:4860` sets `$C9`, `$C6`, `$C3` to the records of `$1E0`, `$1E1`, `$1E2`
(head, body, accessory); `C0:4A2D`, `C0:4A75`, `C0:4B7D` read the three with
`LDY #$3EDn`; `C0:7A02` (bytes 0, 5) and `D0:D9DE` (byte 1) for the menu. Index 0 is
`Bare Head`, 21 `No`, 42 `Nothing` (all zero), 63 is `$FF` filler.

| Off | Column | Evidence |
|---|---|---|
| 0 | `flags` | bits 4, 3, 2, 1: +5 to `$188`, `$189`, `$18A`, `$18B` (`C0:4B90`, -2 instead when RAM `$0040` bit 6 is set: the routine uses `BIT $0040`, an absolute address); bit 7 returned by `C0:7A02`; others not read |
| 1 | `defense` | summed into `$1A5` with constitution (`C0:4A75`) |
| 2 | `evade_pct` | summed into `$1A4` with agility / 4 |
| 3 | `magic_defense` | summed into `$1A8` with wisdom |
| 4 | `magic_evade_pct` | summed into `$1A7` with wisdom / 4 |
| 5 | `unk_05_lo` (bits 0-4), `wearers` (bits 5-7) | `C0:7A02` returns `byte0 & $80 | (byte5 & $E0) >> 1` to the equip menu; the per-character bit is not established |
| 6 | `elements` | OR of the three pieces -> `$1A3`, opposite-element mask -> `$1A1` (`C0:4A2D`) |
| 7-8 | `status_protect` | OR of the three pieces, `| $0800`, -> `$1AA` (`C0:4A75`) |
| 9 | `unk_09` | |

## Items `D0:4150` (16 bytes, index x 16)

Readers: `C1:DC48` / `C1:86C6` / `C2:B49C` (item object: bytes 7, 8, `$A`, `$C`) and the
effect handlers `C0:551C` table (`C0:5536`, `C0:555A`: byte 2).

| Off | Column | Evidence |
|---|---|---|
| 2 | `amount` | added to `$1F3` (`C0:5536`, items 0-1) or `$1F6` (`C0:555A`) |
| 7 | `color_set` | `effectColorSet`, object `$04F` (`C2:B49E`) |
| 8 | `tiles` (word) | effect tiles (`Item_LoadEffectTiles` `C1:86C6`) |
| `A` | `pieces` (word) | piece table, object `$06A` (`C2:B4F6`) |
| `C` | `effect_script` (word) | effect script, object `$0FC` (`C2:B4EF`); an anim label |

Other bytes: no reader found.

## Character levels `D0:4210` and experience `D0:4B58`

`C0:464F`: record = `D0:4210 + (type - $80) * $318 + level * 8` (type `$1E7`, level
`$181`): word 0 -> `$184` (`max_hp`), byte 2 -> `$187` (`max_mp`), bytes 3-7 -> `$188-$18C`
(`strength agility constitution intelligence wisdom`, the order of the status-screen
labels at `C7:784C` and of the bonus bits). Experience: `D0:4B58 + level * 3`, 24-bit,
-> `$17D-$17F` (`exp_next`). The three characters are rows 0-98, 99-197, 198-296
(`char0-2` = types `$80-$82`).

## Attack stats `D0:BDC1` (7 bytes, index = `$1E3`)

`C0:45D6` (stub `C0:3854`, A = id stored to `$1E3` and `$1E8`) loads these over the weapon
fields: byte 0 -> `$194` (`species`), byte 1 -> `$195` (`element`, bit names as the spell byte `$3C`), 2 -> `$197` (`hit_pct`), 3 + strength -> `$198`
(`attack`), word 4 -> `$199` (`status`), 6 -> `$1F7` (`status_chance`).

## Shop data `D8:FB80-FD0C`

| Address | Contents | Reader |
|---|---|---|
| `D8:FB80` | address of the shop list pointer table | `C0:6AD1`, index shop id `$1840` |
| `D8:FB82` | address of the upgrade cost table | `C0:7B95`, index `$1842` |
| `D8:FB84` | 4 price groups of 6 bytes: first id, `unk_02`, address of the price table; highest first id first | `C0:7CA5` |
| `D8:FB9C-FC31` | price tables (words) | `C0:7CA5`, compared with gold `7E:CC6A` (`C0:7C86`) |
| `D8:FC32` | 16 shop list addresses | `C0:6AD1` -> `$183C` |
| `D8:FC52-FCFA` | shop lists, item ids ending in `$FF` | `C0:7AD1` (`$183C + $180A`) |
| `D8:FCFB-FD0C` | 9 upgrade costs (the last `$FFFF`) | `C0:7B95` |

Item ids in this data: `$7B + n` = armour `n`, `$BA + n` = item `n`. The groups start at
`$BA` (items), `$A5` (accessories), `$90` (body), `$7B` (head), and their `unk_02` words are
0, `$2A`, `$15`, 0: the armour index of each group's first id (`C0:7CA5` itself does not
read them). Text form:

```
[prices $BA $0000]     first id, unk_02; one `name<TAB>price` per line (memory order)
[shop $00]             one item per line: name, or $id
[upgrade_costs]        one cost per line
```

All addresses are regenerated from the section order and sizes; the total must stay
397 bytes (`D8:FD0D` onward is in use).

## Ring menu data `D8:FD60-FFCB`

| Range | Contents | Reader |
|---|---|---|
| `D8:FD60` | 8 words: offsets from `D8:FD60` into the entry words, the last `$FFFF` | `D0:C893` (word +2 = base for the ids at `$18C0`), `D0:CFA5` (word `$1809`) |
| `D8:FD70` | 7 words: addresses of the 6-entry spell groups of the entry words, one per spirit (the menu's spirit index) | `D0:D047` |
| `D8:FD7E` | 204 words, index item id - 1: the ring entry word of each id | `D0:CF61` (shop lists); bit 7 split off by `D0:D058` |
| `D8:FF18` | 12 words: address of the angle table for a ring of n entries, index n - 1 | `C0:717B` -> `$180E` |
| `D8:FF30` | 12 tables of n words (n = 1-12): angle of entry k, `$400` = full circle | `C0:7086` adds the rotation `$1816`, `AND #$3FF` |

The entry word: low byte = icon number (96-byte icons of `Gfx_MenuIcons`, `Icons_Build`),
high byte = icon palette (5 colours at `D2:C900 + 10 * n`); columns `icon`, `icon_palette`. The angle tables are
`k * $400 / n` rounded down; `ring_angles.tsv` holds one row per ring size and the address
words are regenerated. `D8:FF16` (the last entry word) is also compared with ring list
entries as a constant by `C0:719D` and `C0:7965`.

## Engine tables (`tools/formats/misc/`, agent data3)

Small fixed-layout tables of the engine, each written as rows of numbers under a label
(`assets/misc/tables.txt`, manifest `db/assets/misc.txt`, same listing syntax and cli as the
set-up codec: `python tools/formats/misc/cli.py extract|build|verify|manifest|report`).
The `PaletteAnim_ColourBase` word is a label reference to `PaletteAnim_Colours`.

| Range | Label | Layout | Reader |
|---|---|---|---|
| `C8:0340-037F` | `SplitScreen_Lines` | 64 bytes; the first is read as a count (`lda f:C8:0340` ... `asl` x 5) | `SplitScreen_Setup` `C2:CEF7`, `C2:CF3E` |
| `C8:0380-03DF` | `SplitScreen_Tiles` | 96 bytes DMA'd to VRAM (`A1T7 = C8:0380`, size `$60`) | `SplitScreen_Setup` `C2:CED0` |
| `C8:0400-0440` | `TileAnim_SetOffsets` | 65 bytes: map set n (header byte 0 & `$3F`) uses entries `2*[n]` to `2*[n+1]` (at least 2) | `TileAnim_Setup` `C1:B0FE` |
| `C8:0441-04B6` | `TileAnim_Entries` | one byte per entry, passed to `TileAnim_AddEntry` `C1:B147` | `TileAnim_Setup` `C1:B137`, `TileGfx_LoadAnimatedTiles` `C1:F5E3` |
| `C8:0682-06C1` | `TileAnim2_FrameWords` | words addressed by the pointer table at `C8:0600` (typed data of the `data` module) | `TileAnim2_Setup` `C1:B17E` |
| `C8:0800-0801` | `PaletteAnim_ColourBase` | address of the colour rows; an entry's row = base + row * 30 | `PaletteAnim_SetupEntry` `C2:BD16` |
| `C8:0802-087A` | `PaletteAnim_Offsets` | map n (header byte 0 & `$7F`) uses entries `[n]` to `[n+1]` | `PaletteAnim_Setup` `C2:BCA7` |
| `C8:087B-08E3` | `PaletteAnim_Entries` | entry byte: bits 0-2 colour row in the palette (`* 32`), bits 3-4 speed/step, bits 5-6 kind (0-2 colour range, 3 and 4 special); bit 7 set = a second byte follows, the row number (`* 30` via the multiplier) | `PaletteAnim_SetupEntry` `C2:BCD9` |
| `C8:08E4-0CFD` | `PaletteAnim_Colours` | colour rows of 15 words | `PaletteAnim_*` |
| `C6:46EA-477F` | `Mode7Scene_SineWords` | 75 signed words, sin * 256 in 5-degree steps (72 + 3; cosine = index + 18) | `Mode7Scene_SetMatrix` `C6:44DB` |
| `C6:4780-483F` | `Globe_Gradient` | 192 bytes | `Globe_InitPpu` `C0:A885`, `FlatMap_InitPpu` `C0:AD95` |
| `C6:7600-777F` | `WorldMap_LandingBitmap` | 384 bytes, one bit per position: byte = row base + `(n >> 3)`, bit `n & 7` | `WorldMap_TryLand` `C0:81B8` |
| `C6:7780-7A7F` | `WorldMap_Destinations` | 256 records of 3 bytes: map id = word & `$1FF`, door x = byte 1 >> 1, door y = byte 2 | `WorldMap_SetDestination` `C0:8223` |

The bit split of the palette entry byte is read from `PaletteAnim_SetupEntry` (`and #$07`
x 32 -> `+4`; `lsr x3`, `and #$03` -> `+2/+3`; `lsr x2` -> kind `+0`, compared with 3 and 4);
what the kinds look like on screen was not checked.

### More engine tables (agent data4)

Same codec and syntax; one text file per group under `assets/misc/` (`hud.txt`,
`worldmap_v2.txt`, `setup_shapes.txt`, `fx.txt`, `weapon_trail.txt`, `unused.txt`), defined in
`tools/formats/misc/screens.py` with the generic writer `tools/formats/misc/layout.py`
(kinds `b sb w sw p h a blocks`, see its docstring). Inner labels exist only in the text.

| Range | Label | Layout | Reader |
|---|---|---|---|
| `D2:7E30-7E6B` | `Hud_FrameRows` | 3 rows of 10 tilemap words (`+$00`, `+$14`, `+$28`); `7E6C-7E6F` 4 bytes nothing reads | `Hud_DrawFrame` `C1:E238` / `E24F` / `E266` |
| `D2:C600-C67F` | `Hud_IconTiles` | 16 icon types x 4 tile words (top-left, top-right, bottom-left, bottom-right); a word is a tile number (bits 0-10, * 32 bytes) and a bank (bits 12-14, + `$D5`) | `Hud_LoadIconForType` `C1:E6DA` (index = type & 3, or type - `$E9` for types `>= $EC`), `Hud_DmaTile` `C1:E723` |
| `C6:7400-751F` | `Bg3Scene_PictureTiles` | 12 rows of 24 tile bytes; `$20` is added, `>= $80` = blank tile `$20` | `Field_DrawBg3SceneColumn` `C0:A56C` |
| `C6:7520-75AF` | `Bg3Scene_PictureAttrs` | 12 rows of 12 bytes, one attribute nibble per tile | `Field_DrawBg3SceneColumn` `C0:A599` |
| `C0:907A-908A` | `WorldMap_ArctanTable` | 17 heading bytes, index = slope * 16 (0-16) | `C0:9067` |
| `C0:A0B2-A2BD` | `WorldMap_FlammieFrames` | sprite blocks and frame lists (below) | `WorldMap_FlammieFramePtrs` `C0:A082`, `WorldMap_PutSpriteBlock` `C0:9C2B` |
| `C0:A2EE-A461` | `WorldMap_OverheadFrames` | the same for the overhead view | `WorldMap_OverheadFramePtrs` `C0:A2BE` |
| `C6:7D40-7D7F` | `Map_SpotsD00Tail` | records 48-63 of `Map_SpotsD00` (`C6:7C80`, maps codec, which stops at record 47): x, y, value word | `Event_Trigger` `C1:E849` / `E863` (coverage reads record 62, id `$D3E`) |
| `C6:7D80-7DFF` | `WorldMap_TileHighNibbles` | 256 nibbles, tile 2n low, 2n+1 high: added as the high nibble of every pixel of the mode 7 tile | `C1:F83C` / `F841` |
| `C7:FBA0-FBB7` | `Mode7Scene_StripSprites` | 8 x (x byte, y word): 32x8 strips of four 8x8 sprites from tile 4 | `Mode7Scene_BuildSprites` `C6:42F2` |
| `C7:FBB8-FBCF` | `Mode7Scene_Sprites` | 8 x (x byte, y word): one 16x16 sprite, tile 8 | `Mode7Scene_BuildSprites` `C6:4354` |
| `D9:7DE0-7EDF` | `Math_SineQuarterBytes` | 256 bytes, sine * 256 over a quarter turn | `Math_SinQuarterTurn` (object_2), `RingMenu_SineTerm`, `D9:FC76` |
| `D9:7EE0-7EE4` | `SetupObj_DirKeepMasks` | by direction >> 1 (directions 1, 2, 4, 8): the mask that clears the opposite direction | `SetupObj_SetBlockedDir` `C2:170C` |
| `D9:7EE5-7F08` | `SetupObj_MapBoxSizes` | 18 x 2 bytes by `sizeIndex` | `SetupObj_TestMapCollision` `C2:15DA` |
| `D9:7F09-7F2C` | `SetupObj_BodyBoxes` | 18 x (half width, half height) by `sizeIndex` (entry 0 unused: `sizeIndex` 0 skips); entries 1-4 also by character `shadowSize & 3` + 1 | `C2:1280`, `C2:12CC`, `C2:1746`, `C2:1786` |
| `D9:7F2D-7F30` | `SetupObj_OamHighBitA` | by OAM slot & 3: bit or'ed into the OAM high table when `setupScratch+5` bit 7 is set | `SetupObj_SetOamAttr` `C2:2120`, `...LowPriority` `C2:2183` |
| `D9:7F31-7F34` | `SetupObj_OamHighBitB` | by OAM slot & 3: bit or'ed in when `setupScratch+7` bit 5 is set | `C2:213C`, `C2:219F` |
| `D9:7F35-7FCE` | `SetupObj_CellVramTiles` | 77 words by cell slot: tile number, `* 16 + $6000` = VRAM word address | `SetupObj_RegisterCellLow` `C2:1BD0`, `...High` `C2:1C22`, `SetupObj_SetPieceAttr` `C2:1F59`, `Vram_UploadTileBlock` `DB:F966` |
| `DC:FE8A-FEA7` | `Fx_FieldSpawnIntervals` | 15 words by (`eventFlags+$F7` & 15) - 1 | `C1:48AD` (`Fx_UpdateFieldEffect`) |
| `DC:FEA8-FF29` | `Fx_SineTable` | 65 words, sine * 256 for 0-64 of a 256-step turn | `Fx_Sine` `C1:48D9` (`Fx_Cosine` = sine of A + `$40`) |
| `D4:FFC8-FFFF` | `WeaponTrail_TileRows` | 7 rows of 8 tile bytes, row `$FFC8 + 8n` chosen by trail kind and facing; byte -> word byte * 32 + `$2000` + 8 * X; `$FF` -> `$CB00` | `WeaponTrail_LoadTiles` `C2:BF83` (`lda f:$D40000,x`) |

**World map sprite blocks.** A block is a header byte (width in the low nibble, rows in the
high nibble, both at least 1) followed by width * rows OAM tile/attribute words, drawn left to
right, top to bottom in 8x8 steps by `WorldMap_PutSpriteBlock` (width 4 skews the rows). A
frame list is a run of words naming blocks of the same area; it ends where its lowest target
starts (2 or 3 words here: `WorldMap_DrawFlammiePart2` picks word 0 or 2 by the frame counter;
the overhead parts index 3-word lists by `WorldMap_OverheadPart5Frames`). The text writes lists
as `.word` of labels, so blocks can be resized and the lists follow; the external pointer
tables at `C0:A082` / `C0:A2BE` belong to `engine_1` and address the items by their original
offsets, so moving an item that one of them names needs those tables to follow (not automatic
yet). The items are labelled by the pointer-table entry that names them (codecnames,
`tools/formats/misc/itemnames.py`): entry = part * 4 + `flammiePose` / 2 (the part drawers read
the table at `+8 * part`, indexed by `flammiePose`: 0 straight, 2 turning left, 4 turning right,
6 backwards), so `WorldMap_FlammiePart<k><Pose>` / `WorldMap_OverheadPart<k><Pose>` (pose
`Straight`, `TurnLeft`, `TurnRight`, `Backward`), and word j of a frame list `...FrameJ`
(`WorldMap_FlammiePart5TurnLeftFrame2`); the entry for part 0 straight is the range label.

**World map sky layers** (`world_sky.txt`, data6; data4 had typed them as eight unused 16-column
maps by shape). `WorldMap_ScrollSky` keeps one column index per layer and, when a new BG column
comes into view, sets `skyColumnSource = C6:5700 + skyColumnIndex * 16` (index wraps at `$E0`)
and `sky2ColumnSource = C6:4A00 + sky2ColumnIndex * 16` (wraps at `$A0`; `WorldMap_InitSkyColumns`
starts both from the heading); `WorldMap_UploadSkyColumns` DMAs 16 bytes per column from bank
`C6` with VRAM increment 32, so a row of the table is one column of 8 tilemap words, top to
bottom.

| Range | Label | Content |
|---|---|---|
| `C6:4A00-53FF` | `WorldMap_Sky2Columns` | second layer, 160 columns (every column ends in tile `$51`) |
| `C6:5400-56FF` | `Unused_WorldMap_Sky2ExtraColumns` | 48 more columns of the same shape; past the wrap at `$A0`, read by nothing |
| `C6:5700-64FF` | `WorldMap_SkyColumns` | first layer, 224 columns: clouds whose tile numbers count down the columns (`$10+row`, `$20+row`, ...), `$00` columns between them |
| `C6:6500-66FF` | `Unused_WorldMap_SkyExtraColumns` | 32 more columns of clouds; past the wrap at `$E0`, read by nothing |

**Unused, typed by shape** (no static reference, no coverage read, no computed index reaches
them; `unused_v2.txt`, renamed from `unused.txt` when the sky layers left it):

| Range | Label | Shape |
|---|---|---|
| `C2:8A71-8A90` | `Unused_DirectionVectors` | 8 (dx, dy) signed word pairs: (1,0) (1,1) (0,1) (-1,1) (-1,0) (-1,-1) (0,-1) (1,-1) (object_4's file; object_4 found no reader either) |
| `CF:FE53-FE6F`, `CF:FED1-FF29`, `CF:FFA0-FFD2` | `Multitap_Signature0-2` | ASCII signatures of the multitap (MULTI5) library in `module_e_3`; written as bytes with the text in a comment |

### Engine tables and text added by data5

New misc parts, same listing syntax plus the statements of `tools/formats/misc/statements.py`
(`.text` / `.textz` in the dialogue notation, `.tile` / `.run` / `.widget` / `.end` for menu
layouts, `.vblock` / `.piece` / `.fxeffect` for effect data). The codec now rejects a table that
grows past the end of its range.

| File (`assets/misc/`) | Ranges | Contents | Format page |
|---|---|---|---|
| `menus_v2.txt` | `C7:7129-7312`, `C7:74EA-784B` | window geometry and style tables, letter pairs, menu layouts, widget tile blocks | [menus.md](menus.md) |
| `fx_effects.txt` | `DC:F800-F906`, `DC:FA91-FBE0`, `DC:FC05-FE89` | effect definitions, VRAM block lists, sprite frame pieces, DMA kind and register tables | [effects.md](effects.md) |
| `ring_messages_v2.txt` | `D9:FE12-FF07` | `RingMenu_SettingStatusMasks` (7 words by settings entry, `RingMenu_DisableSettingsByStatus` `D9:FDE4`), the shop messages, `RingMenu_SpiritPulseColours` (10 colours, `RingMenu_PulseSpiritColours` `D0:CC35`) | [text.md](text.md) |
| `leftovers.txt` | `C0:36A2-37AC`, `C0:637D-63FF`, `C7:7BB7-7BFF`, `CC:0B79-0BF2`, `D2:8200-8399` | battle window codes and weapon type name pointers (read), old status names, old help text, strings in an older encoding, an older copy of `RingMenu_Entries` (unused) | [text.md](text.md) |

`C7:7BB7` (`WeaponLevels_TypeNamePtrs`): 8 words by weapon type, addresses of the type names in
`status_text` (`WeaponLevels_ShowDetail` `C7:643E`). `D2:8200` (`Unused_OldRingEntries`): 205
words laid out like `RingMenu_Entries` (icon, icon palette); byte for byte the table in use
except 37 bytes (mostly icon numbers of the first 40 entries); no reader.
