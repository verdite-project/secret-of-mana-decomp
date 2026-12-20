# hdr-c hand-off: header check of module_b_1, module_b_2 and module_c_1

Scope: every routine header and entry label of **module_b_1** (combat, damage, status), **module_b_2**
(magic, chests) and **module_c_1** (ring menu, shops, inventory), checked against its code in address order.
Driver, listings and per-routine verdicts are in build/hdr-c/ (dump.py, chunks/, progress.txt, patches in p/).

Build: `python tools/build.py --build-dir build/hdr-c/full --strict-assets` prints MATCH (SHA-1 8133041a…);
`python tools/lint.py` ends `lint: 0 error(s), 0 warning(s)`.

## Counts

| module | routines + entries (tool) | header true and complete | corrected | written from nothing |
|---|---|---|---|---|
| module_b_1 | 167 + 9 = 176 | 69 | 67 | 40 |
| module_b_2 | 70 + 3 = 73 | 41 | 25 | 7 |
| module_c_1 | 146 + 44 = 190 | 86 | 54 | 50 |

That makes 439 checked, the brief's count. "Corrected" covers raw addresses swapped for names, In/Out/width/fall-through/
tail-jump notes added, and false statements removed. "Written from nothing" is almost all
entry labels and jump-table or stub slots that had no header (module_b_1 C0:3803-386E slots and
trampolines, the module_c_1 jump table C0:6403-6426, and entry points inside routines such as
RingMenu_EndLoop, Shop_Close, RingMenu_HandleSelect, Shop_Refuse*), plus five saber one-liners
(C8:EAA8-EABC).

## Headers with a false statement: 35 (12 module_b_1, 5 module_b_2, 18 module_c_1)

Ten worst:
- C8:E1ED Treasure_TriggerTrap: In registers reversed (X = opener / AI target, Y = chest); the victim fallback is the opener.
- C0:3F94 Spell_HandleOrbOrManaMagic: In X/Y swapped (X = target, Y = caster); event 8 left out.
- C8:E855 Spell_GetCasterMagicStats: the test is spellId mod 6 < 3 (RDMPYL after the divide is the remainder), not spellId / 6 ("first three spirits").
- C0:70A3 RingMenu_SetOwnerMarker: marker OAM is oamBuffer + $2C + 4 * (owner - 1), not $082E + 2 * (owner - 1); the owner is bits 0-1, not a nibble.
- C0:6EF0 RingMenu_StepRingIndex: the character-0 rule is a backward step onto ring 1 (lands on 0), not "going back from ring 1".
- C0:79F9 Armor_IsUnremovable: BIT # does not set N; the result is the zero flag (callers use BNE).
- C0:76C7 Inventory_FindOwnedEntry: the list starts at equipListEntry, not ringArgX; the owner bits returned in A (used by RingMenu_EquipPicked) were missing.
- C0:4177 Combat_KillMonster: Y is ignored; X = the monster (moved with TXY).
- C0:7DB1 Shop_RemoveSoldItem: works on the entry at ringArgX, not inventoryEntry.
- C0:5D46 Combat_ClearTransientState: spaced-out is not cleared; it clears all of 7E:FE00-FFFF (triggerPositions too).

The rest: C0:3800 (NoOp slots are named), C0:38CE (clears only the first $C6 bytes of battleMessages), C0:4315
(a weaponHitBy match writes lastHitBy), C0:4B90 (BIT abs tests armour & memory, not "$0040 bit 6"), C0:4C28 (caller
is Save_LoadSlot), C0:514B (moon saber does not move the damage), C0:532C (+5 only for other characters),
C0:5921 (name is subjectActor's), C0:5C06 ($57 is followed by baseType - $80), C8:E0B0 (weaponHitBy set on
the opener), C8:E487 (the immobile mask clears immobile itself), C8:E9FC (combatFlags bit 2 only on the
shortening path), C0:6481 (callers: WeaponLevels screens and Shop_Forge, not "ui_2 status"), C0:65D7
(window and palette are not always restored), C0:663E (sell with nothing to sell still runs Shop_Close),
C0:6740 (it checks the spell list and drops a pick, not "not during a pick"), C0:6961 (Out was a
placeholder "A = X = ..."), C0:6AA5 (shopListPtr is a double lookup), C0:6ADE (fallback is mask
ringLastCharacter + 2), C0:6C6D (cursor below the centre in the buy shop; repeat-delay path), C0:6D74
(entries blink / animate, they do not bob), C0:6E9F (state 6 skips the palette animation), C0:7922 (only
the state words are cleared), C0:794A (named a nonexistent RingMenu_Entries), C0:7B95 (cost is indexed by
grade).

## Renames

None. No routine name was wrong or content-free once its code was read.

## Other fixes

- module_b_1/operands.txt: C0:38F2 and C0:5D57 `.loword(battleMessages)`, C0:5862 `.loword(battleMessageText)`.
- module_c_1/operands.txt: C0:74A3 `.loword(actors+Actor::typeId)` (audit §7), and the same
  expression at C0:6A4C and C0:7151 (same immediate $E180, same meaning). All three give MATCH.

## Audit §7 / §8

§7: one line in my modules, C0:74A3, applied (MATCH). Nothing else in §7 or §8 falls in these modules.

## For other owners / open points (not edited)

- Shared names: `mxLevelCap` names a scratch byte, but Stats_ClassifyActor reads eventFlags+252 as the
  character's damage bonus (Spell_GainMagicExp uses it as the magic-level cap); `aiGridCell` (7E:CC7A) is
  used as a per-slot index by Stats_AllyAttributeBonus, so the name may be wrong. Both are in db/global or
  other modules: reported, not changed.
- Possible retail bugs (headers describe what the code does): Party_ResetCombatState clears $CE78 / $D078
  as words; Combat_OnRevive has an immediate load where a memory load looks intended;
  Stats_AddArmorBonusBits uses BIT abs $0040; Equip_StoreForCharacter and Shop_RemoveSoldItem put armour
  21 (the body "none" piece) in whatever slot, head and accessory included.
- RingMenu_CastSpell keeps the spell's A / X in shopkeeperType / inventoryEntry (scratch reuse; names fit
  the shop use only). RingMenu_SelectSetting `ldx #$19FD` could take an operand `menuController` (ui_1 RAM).

## Not checked

Nothing in scope was skipped. Claims about callees outside these modules (Icons_UploadList,
RingMenu_GetInventoryList slot range $60-$63, RingMenu_GetEntryItemId, Menu_ApplyResult use of the result,
the setting-ring screen modes) were left as written where the callee was not opened.
