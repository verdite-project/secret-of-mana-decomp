# module_c_1 — ring menu, shops, inventory (`C0:6400-8000`)

Named by name-g. Static analysis only; nothing was run in the emulator.
Proposed subsystem name: **`ringmenu`** (with `module_c_2`), files
`ringmenu/ringmenu_main.s` (`C0:6400-73DB`), `ringmenu/ringmenu_select.s` (`C0:73DB-7AB5`),
`ringmenu/shop.s` (`C0:7AB5-8000`); `module_c_2` would add `ringmenu/ringmenu_gfx.s`
(`D0:C68F-D66F`), `ringmenu/ringmenu_text.s` (`D0:D66F-DEEC`) and `ringmenu/ringmenu_d9.s`.

## Calling convention

Every far entry starts `PHP / PHB / PHD`, calls `RingMenu_ZeroDpAndBank` (D = 0, DB = 0) and
leaves through `RingMenu_ReturnFar` (`PLD / PLB / PLP / RTL`). State lives in bank-0 page
`$18`-`$19` (`db/modules/module_c_1/ram.txt`); the inventory in `7E:CC24-CC5B`.

## Public entry points (jump table `C0:6400`)

| Entry | Target | Callers |
|---|---|---|
| `6400` | `RingMenu_Init` | `C0:0012` from the boot program (`7E:AF20`) |
| `6403` | `RingMenu_Run` | `C0:0015` from `C1:CB38` (field, X/Y = actors, A = `$99`) |
| `6406` | `Inventory_AdjustItemCount` | none found |
| `6409` | `Icons_UploadList` (D0) | `C7:703B` (ui_2, X = VRAM `$4300`) |
| `640E` | `Icons_ExpandTile` (D0) | none (seeded t2) |
| `6411`/`6414`/`6417` | `Shop_OpenBuy` / `Sell` / `Forge` | `C0:0048/004B/004E` (event ops) |
| `641A`/`641D` | `RingMenu_DimPaletteFar` / `RestorePaletteFar` | `C1:3318`, `C1:3325` (unreferenced) |
| `6420` | `Inventory_AddItem` | `C0:0051`, `Treasure_GiveDrop` |
| `6423` | `Inventory_AddEquippedItem` | `Character_Init` (starting equipment) |
| `6426` | `Inventory_GetWeaponId` | ui_2 (`C7:6489`, `C7:65DC`, `C7:7073`) |

## The ring menu

`RingMenu_Run` sets up a session (`RingMenu_BeginSession`, `RingMenu_SetupCharacters`), opens
the screen (`RingMenu_OpenScreen`: dimmed background, frame tiles, text window) and runs
`RingMenu_MainLoop` until `ringRunning` is 0. It returns its result in `7E:19F0-19F3`
(`menuResultKind`, `Id`, `Characters`, `Target`), which `Menu_ApplyResult` (`C1:DB6B`) acts on:
0 item used, 1 spell cast, 2 equipment changed, `$80` nothing, `$C0` a full-screen menu was opened.

- **Rings** (`ringIndex`, `RING_*`): 0 items, 1 magic (characters 1 and 2), 2 settings, 3
  weapons, 4-6 armour (head / body / accessory as the armour table's first names, `Bare Head`,
  `No`, `Nothing`, say; reached through settings entry 0). Up/Down switch rings, Left/Right
  rotate, X shows the next free character, B selects, Y backs out / closes.
- **Animation** (`ringAnimState`, `RING_STATE_*`, `RingMenu_AnimationStates`): the radius grows
  (open), flies out to `$FE` and back in to `$24` (ring switch), shrinks (switch back); each frame
  `RingMenu_DrawEntry` turns every entry's angle and converts it to a screen position through
  `RingMenu_PolarToScreen` (D9). Entries are `RingEntrySprite` records at `7E:18C0`.
- **Entries**: `ringEntryWords` (icon, palette) and `ringEntryFlags` (owner, disabled) are built
  by `RingMenu_LoadEntries` (D0) from the inventory; the saved cursors (`ringCursors`,
  `spellCursors`, `ringLastRing`) put the last choice under the cursor again.
- **Selection** (`RingMenu_ConfirmSelection` -> `RingMenu_SelectHandlers`): items
  (`RingMenu_UseItem`, target choice, `Item_ApplyEffect`), spells (`RingMenu_CastSpell`,
  `RingMenu_WriteSpellCast`, `Spell_BeginCast`), settings (`RingMenu_SelectSetting`: equipment
  rings, AI target, `Menu_RunScreen` modes 1-5), equipment. Equipment works with two presses:
  the first picks (`pickedCursor`, `pickedOwner`), the second runs
  `RingMenu_EquipActions[class2 * 4 + class1]` (equip, unequip, discard via the extra discard
  entry, swap between characters with the flying-icon animation).

## Shops

`Shop_OpenBuy/Sell/Forge` set `shopMode` (`SHOP_MODE_*`), `Shop_Setup` reads the shop list
(`shopListPtr` from `Shop_Data`), and `Shop_MainLoop` reuses the ring. B goes to `Shop_Confirm`:
`Shop_Buy` (price, gold, `Shop_GiveItem`), `Shop_Sell` (2/3 of the price, `Shop_RemoveSoldItem`),
`Shop_Forge` (level < 8 and below the limit in event flags `$B8+`, cost from the upgrade table).
Messages are bank-D9 strings at `D9:FE20-FF07` ("Thank you", "not enough", "can't carry any
more", "not interested", "Let's forge it", "need more Energy Orb", "forged to its best", "Okay?").
Buying prices double when the shopkeeper's typeId is `$99` (`Shop_AdjustPrice`).

## Inventory (`7E:CC24-CC5B`)

`inventoryHead/Body/Accessory` (12 bytes each: armour index, owner + 1 in bits 6-7),
`inventoryItems` (12 bytes: item id, count 1-4 in bits 5-7), `weaponGrades` (8 bytes, per type:
grade, owner + 1 in bits 6-7). `Inventory_StoreItem` / `Inventory_AdjustItemCount` /
`Inventory_RemoveEntry` keep the lists packed; event flag `$0F` returns the add result.

## Data

`RingMenu_CharacterMasks` (`C0:6B46`), `RingMenu_NextAnimationState` (`C0:6EE9`), jump tables
`RingMenu_AnimationStates`, `RingMenu_SelectHandlers`, `RingMenu_EquipActions`,
`Shop_ConfirmHandlers`. `C0:7EDF-8000` is unreachable leftover code, rejected with `notcode`.

## Not understood

- `C2:0018` (called when a field ring closes), `7E:011F` bits 6/7 (allow items 6 and 7),
  actor byte `$1C` (blocks weapon swaps and, in `C0:BF02`, opening the menu), actor byte `$60`
  (0 or `$40` needed to cast), `controllerCharMask` bit 7 (used by `Shop_Setup`).
- `ringFlags` bit 0: which palette set the icons use; set when the caller's A (`$99`) is 0.
- `Equip_StoreForCharacter` / `Shop_RemoveSoldItem` write armour 21 into any armour slot (21 is
  the first body piece, `No`); whether that is right for head/accessory slots was not checked.
