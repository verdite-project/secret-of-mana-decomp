# Hand-off from the `tables` agent

Names, RAM fields and leftovers found while decoding the record tables. Formats:
[`docs/formats/tables.md`](../formats/tables.md); codec `tools/formats/tables/`. Analysis is
static only; outside facts used are logged in `docs/sources.md` ("Record tables").

Addresses are `bank:offset`. Names are proposals in the project style; the evidence column
says what the code was seen to do.

## 1. Naming hand-off

### Stat set-up (module B, bank `C0`; DBR = `$7E`, D = `$0300`, X = object record - `$E000`)

| Address | Proposed name | Evidence |
|---|---|---|
| `C0:464F` | `Stats_LoadCharacterLevel` | row `(type - $80) * 99 + level` of `D0:4210` -> `$184 $187 $188-$18C`; `D0:4B58` -> `$17D-$17F` |
| `C0:474F` | `Stats_ReloadMonsterRecord` | re-copies the combat fields of the `D0:1C00` record of `$180` (or `$1E7`) |
| `C0:55EC` | `Stats_InitMonster` | (stub `C0:3827`) clears the record (`C0:4E31`), copies the `D0:1C00` record, splits bytes `$19`/`$1A`, `D0:3A50` byte 0 -> `$1CE` |
| `C0:4E31` | `Object_ClearStatFields` | zeroes `$170-$1FF` of the record in a 9-word stride loop |
| `C0:4860` | `Stats_SetEquipPointers` | long pointers `$C0` (weapon `$1E8`/`$1E9` x 12), `$C3 $C6 $C9` (armour `$1E2 $1E1 $1E0` x 10), bank `$D0` |
| `C0:48E6` | `Stats_GetWeaponLevel` | nibble of `$1C0 + type / 2` for weapon type `$1E4` -> `$19C`; also builds `$CC76` |
| `C0:49AA` | `Stats_ApplyWeapon` | hit `$197`, attack `$198`, status `$199`, species `$194` from the weapon record |
| `C0:4A0C` | `Stats_ComputeCritical` | `$196 = 3 * $19C + weapon byte 6`, halved for weapon types 5-7 |
| `C0:4A2D` | `Stats_ApplyArmorElements` | OR of armour byte 6 -> `$1A3`, pair-swapped -> `$1A1` |
| `C0:4A53` | `Stats_ApplyMonsterElements` | `$193` -> `$1A3`, pair-swapped -> `$1A1` |
| `C0:4A75` | `Stats_ApplyArmor` | evade `$1A4`, defence `$1A5`, magic evade `$1A7`, magic defence `$1A8`, status protection `$1AA` |
| `C0:4AFF` | `Stats_ApplyWeaponBonuses` | 2-bit codes of weapon bytes 1-2 through `C0:4B79` to `$188-$18C` |
| `C0:4B79` | `Stats_BonusValues` (data) | 4 bytes `0, 1, 5, -5` |
| `C0:4B7D` / `C0:4B90` | `Stats_ApplyArmorBonuses` / `Stats_AddArmorBonusBits` | armour byte 0 bits 4-1: +5 (or -2) to `$188-$18B` |
| `C0:4BBE` | `Stats_ClampAttributes` | `$188-$18C` to 1-99; agility minus 1/16 when `$190` bit 3 |
| `C0:4BF9` | `Stats_ClampDerived` | `$1A5`, `$1A8` <= 999, `$1A4` ... <= 99 |
| `C0:45D6` | `Stats_LoadSpecialAttack` | (stub `C0:3854`) A -> `$1E3`/`$1E8`, then the `D0:BDC1` record over the weapon fields |
| `C0:4530` / `C0:457C` | (stat refresh entries) | call the routines above in two orders; not analysed further |
| `C0:3F69` | `Spell_CheckCost` | (entered by `JML` from `D0:4DC9`) `$186 - D0:2ADF[spell]`, returns `$FF` when short |
| `C0:50CA` | `Combat_CheckSpecies` | `$194` vs target `$1A2` / `$1A0` -> `$8F` = 1 / 4 / 2 |
| `C0:5119` | `Combat_RollStatus` | status `$199` not masked by target `$1AA` and random(100) < `$1F7` -> `$9A` |
| `C0:532C` | (critical roll inside) | random < `$196` (doubled when `$190` bit 4) -> `ASL $89` at `C0:537C` |
| `C0:4247` | `Monster_RollTreasureChest` | at death: type `$F9 + death_type`, chest chance from `$1CE`, chest kind by level (table `C0:430D`) -> `$1C8`, `$1CA` = type |
| `C8:E0B0` | `Treasure_Open` | agility check `D0:3A51` against `$189`, then `C8:E12C` or `C0:5907` |
| `C8:E12C` | `Treasure_GiveDrop` | picks `drop_a`/`drop_b` of `D0:3A50`, pays gold (`C0:39CF`) or gives the item (`C0:58DB`, or `$1C9` for ids >= `$80`) |
| `C8:E6D4` | (spell cast set-up) | subtracts the cost from `$186` (`C8:E711`), loads `$96` from byte `$3A` |
| `C8:E8A0` | `Spell_CheckElement` | spell byte `$3C` vs target `$1A3` / `$1A1` -> `$8F` |
| `C8:E8C0` | (spell hit rate) | byte `$3B` + `$91` / 4, at most 99 -> `$8D` |

### Spell / item objects (bank `C1`, `C2`)

| Address | Proposed name | Evidence |
|---|---|---|
| `C1:8654` | (spell graphics set-up) | index & `$7F` x 64; word 0 & `$7FF` x 24 |
| `C1:8707`, `C1:8775`, `C1:87C2` | (spell object set-ups) | copy spell bytes 0-7 and `D0:2A80` words into object `$04F $06A $0FC $0FE` |
| `C1:DC48` | (item object set-up) | item x 16 -> `C1:86C6`, `C2:B49C` (item bytes 7-`$D` into the object) |
| `C0:54E7` / `C0:551C` | `Item_ApplyEffect` / `Item_EffectHandlers` | 13-word jump table by item; `C0:5536`/`C0:555A` add item byte 2 to `$1F3`/`$1F6` |

### Menus and shops (module C)

| Address | Proposed name | Evidence |
|---|---|---|
| `C0:6AA5` | `Shop_LoadList` | `$183C` = word at `D8:[FB80] + 2 * $1840` (shop list address) |
| `C0:7CA5` | `Shop_GetPrice` | price group search from `D8:FB84`, price -> `$1822` |
| `C0:7C86` | `Shop_CheckGold` | X = 1 when the price on the stack exceeds gold `7E:CC6A` |
| `C0:7C7B` | `Shop_CheckItemPrice` | `C0:7CA5` then `C0:7C86` |
| `C0:7B95` | (upgrade purchase) | cost `D8:[FB82] + 2 * $1842`, condition on `7E:CFB0,x` < 8 and `7E:CFB8,x` |
| `C0:7A02` | `Armor_GetEquipFlags` | far; `byte0 & $80 \| (byte5 & $E0) >> 1` of `D0:3ED0[A & $3F]` |
| `D0:D9DE` | `Armor_GetDefense` | byte 1 of `D0:3ED0[A & $3F]` |
| `D0:CEBF` | `Spell_GetMenuInfo` | far; cost -> `$1843`, targeting -> `$1842` |
| `D0:C86C` | `RingMenu_LoadEntries` | 12 ids at `$18C0` -> entry words `D8:FD60 + [FD62] + 2 * id` at `$1880` |
| `D0:CF61` | `RingMenu_LoadShopEntries` | shop list bytes -> `D8:FD7E[id - 1]` at `$1880`, `$FFFF` ends |
| `C0:7134` | (ring layout) | `$180E` = `D8:FF18[count - 1]` (angle table) |

## 2. RAM

### Object record fields (offset from `7E:E000 + $200 * slot`), as the stat code uses them

| Offset | Size | Meaning | Written by |
|---|---|---|---|
| `$17D` | 3 | experience for the next level | `C0:464F` |
| `$180` | 1 | object type (index of `D0:0000`, `D0:1C00`) | `C0:55EC` |
| `$181` | 1 | level | `C0:55EC` |
| `$182` / `$184` | 2 / 2 | HP current / maximum | `C0:55EC`, `C0:464F` (max) |
| `$186` / `$187` | 1 / 1 | MP current / maximum | `C0:55EC`, `C0:464F` (max) |
| `$188-$18C` | 5 | strength, agility, constitution, intelligence, wisdom | `C0:464F`, `C0:55EC` (no constitution for monsters) |
| `$18D` | 2 | experience given (monsters) | `C0:55EC` |
| `$190` | 2 | status bits (bit 3 lowers agility, bit 4 doubles the critical rate) | |
| `$192` / `$193` | 1 / 1 | monster byte `$0E` (bit 5 tested by HP absorption) / elements | `C0:55EC` |
| `$194` | 2 | species bits of the attack | `C0:49AA`, `C0:45D6` |
| `$196` | 1 | critical rate | `C0:4A0C` |
| `$197` | 1 | hit % | `C0:49AA` |
| `$198` | 1 | attack power | `C0:49AA` |
| `$199` | 2 | status inflicted by the attack | `C0:49AA` |
| `$19C` | 1 | weapon level of the current weapon | `C0:48E6` |
| `$1A0` / `$1A2` | 2 / 2 | species masks tested by `C0:50CA` | |
| `$1A1` / `$1A3` | 1 / 1 | opposite-element mask / element mask | `C0:4A2D`, `C0:4A53` |
| `$1A4` | 1 | evade % | `C0:4A75` |
| `$1A5` | 2 | defence | `C0:4A75` |
| `$1A7` | 1 | magic evade % | `C0:4A75` |
| `$1A8` | 2 | magic defence | `C0:4A75` |
| `$1AA` | 2 | status protection | `C0:4A75` |
| `$1B1` | 1 | flags from monster byte `$19` (bits 0-2) | `C0:5697` |
| `$1C0-$1C3` | 4 | weapon / magic level nibbles | `C0:56C3` |
| `$1C4` | 1 | monster weapon level | `C0:56C3` |
| `$1C8` | 2 | gold (monsters); chest kind after death | `C0:55EC`, `C0:42FD` |
| `$1C9` | 1 | item drop `>= $80`, minus `$80` | `C8:E19E` |
| `$1CA` | 1 | monster byte `$19`; the type after death (index of `D0:3A50`) | `C0:55EC`, `C0:4303` |
| `$1CE` | 1 | treasure byte 0 | `C0:56FE` |
| `$1E0` / `$1E1` / `$1E2` | 1 each | equipped head / body / accessory (armour index) | |
| `$1E3` | 1 | attack record (weapon table / `D0:BDC1`) | `C0:45D6`, `C0:56DA` |
| `$1E4` | 1 | weapon type (bit 7: use `$1E9`) | `C0:48DF` |
| `$1E7` | 1 | object type copy (characters `$80-$82`) | `C0:55EC` |
| `$1E8` / `$1E9` | 1 / 1 | weapon record, near / far | `C0:55EC` |
| `$1F3` / `$1F6` | 2 / 1 | HP / MP recovery accumulators | `C0:5536`, `C0:555A`, `C0:51A4` |
| `$1F7` | 1 | status chance % | `C0:456D`, `C0:45D6` |
| `$1FB` | 1 | object kind flags (bit 7 monster, bit 6 skips equipment) | |
| `$1FD` | 2 | monster bytes `$12-$13` | `C0:474F` |

### Other RAM

| Address | Size | Meaning |
|---|---|---|
| `$00C0-$00CB` (D = `$0300`, so `7E:03C0`) | 12 | long pointers to the weapon and three armour records (`C0:4860`) |
| `7E:CC6A` | 3 | gold (compared by `C0:7C86`) |
| `7E:CC76` | 1 | value built by `C0:48E6` from the level nibbles (status "mana power"?) |
| `7E:CFB0` / `7E:CFB8` | 8 / 8 | per-weapon values read by the upgrade purchase (`C0:7B95`) and `C8:E1AB` |
| `7E:1840` | 1 | shop id |
| `7E:1842` / `7E:1843` | 1 / 1 | spell targeting / cost for the menu (`D0:CEBF`); `$1842` also the upgrade index |
| `7E:183C` | 2 | address (bank `$D8`) of the current shop list |
| `7E:1822` | 2 | price being checked |
| `7E:1880-` / `7E:18C0-` | 24 / 12 | ring entries / ids (`D0:C86C`) |
| `7E:180E`, `7E:1816` | 2, 2 | ring angle table address, ring rotation |

## 3. Constants worth defining

- Element bits (spell byte `$3C`, armour byte 6, monster byte `$0F`): `ELEMENT_EARTH = $01`,
  `WIND = $02`, `WATER = $04`, `FIRE = $08`, `DARK = $10`, `LIGHT = $20`, `MOON = $40`,
  `TREE = $80` (fixed by the spells of each spirit; pairs 0/1, 2/3, 4/5 are opposites in
  `C0:4A2D`).
- Weapon types (weapon byte 0, `$1E4`): `GLOVE 0`, `SWORD 1`, `AXE 2`, `SPEAR 3`, `WHIP 4`,
  `BOW 5`, `BOOMERANG 6`, `JAVELIN 7`.
- Character types `$80-$82`; monster types `$00-$7F`; death objects `$F9 + n`.
- Shop/inventory item ids: `$7B + n` armour `n`, `$BA + n` item `n`.
- Caps: stats 1-99 (`C0:4BBE`), defence / magic defence 999 (`C0:4BF9`).

Status bits (`$199`, `$1AA`) are not named: the spell records show `$0004` slow (Speed
Down), `$0040` petrify (Stone Saber), `$0080` (Silence), `$0010` sleep (Sleep Flower),
`$0100` (Balloon), `$0800` (Change Form; also OR-ed into every armour protection by
`C0:4AF6`), `$2000` (Acid Storm), `$4000` (Flame Saber, Blaze Wall), `$8000`
(Revivifier), `$0020` (Ice Saber); confirm with the status code before naming.

## 4. Tracer seeds

None new: the code tables met here (`C0:551C`, `C0:7ACB`, `C8:E801`) are already traced.

## 5. Identified but not decoded

| Range | What | Evidence |
|---|---|---|
| `D0:0000-0FFF` | object type table (vm codec): the record is copied whole to object `$070-$07F` (`C1:DFD3`); word 0 & `$3FF` x 64 -> `$080`; `$077` -> `$065`; bytes 9-10 the AI script | named columns not added: object fields `$070-$07F` not understood |
| `D0:BAC0-BB23` | 3 tables of `C2:2476` (`BAC0` index -> byte list at `BADF` -> word table `BB0C`), graphics loads to `7F:7000` | |
| `D0:BB24-BC33` | palette source words (bank `$C2`), `C2:26C7` | vm hand-off |
| `D0:BC34-BC51` | 15 addresses of 26-byte object records (bank `$C2`), `C2:343F` | vm hand-off |
| `D0:BC52-BDB9` | 45 x 8-byte unpack descriptors (bank, bank, source, destination, size) read by `C2:24C3`, `C2:2534`, `C2:25AD`, `C2:2614`, `C2:2660` | |
| `D0:C0E6-C68E` | 88-word pointer table into byte streams `D0:C196-C68E` | no reader found yet (probably `D0:C68F` code with a computed base) |
| `D1:0000-07FF` | four tables read by `C1:E40E` (`D1:0000 0240 0480 05C0`), sprite animation | |
| `D1:F5B0-F5FF`, `D1:F600-` | VRAM upload bytes (`C1:F702`), 10-byte records copied to `$0700` (`C1:859B`) | |
| `C1:651A-664D` | four 77-byte blocks copied to `7E:0F55` (`C2:0E6A`), `$FF/$FE/$80` patterns | vm hand-off |
| `D0:3A30-3A4F`, `D0:3CD0-3ECF` | claimed as `unref_*`, no reader found (the second is a 256-word increasing curve) | |
| item prices | the outside source's address (`0A7E1C`) is text in this ROM; the real prices are in `shops.txt` | |

## 6. Notes for other agents

- `core`: `D8:FF16` is labelled as data because `C0:719D` / `C0:7965` compare with it; it is
  the last word of the ring entry table `D8:FD7E`, used as a constant there.
- `vm`: nothing changed in `tools/formats/vm/`.
