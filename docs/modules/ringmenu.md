# Module `ringmenu`

The ring menu: rings and their entries, selection, equipment and inventory, icons, the target cursor, disabled entries.

Files (ranges and contents: `docs/layout.md`):

- `src/ringmenu/main.s` (`C0:6400-C0:6ADE`): entry table, init, inventory add, main loop, shop entry, session
- `src/ringmenu/ring.s` (`C0:6ADE-C0:73DB`): ring animation states, drawing entries, switching rings, confirming
- `src/ringmenu/select.s` (`C0:73DB-C0:7AB5`): settings, weapon and equipment selection, owners, equipping
- `src/ringmenu/icons.s` (`D0:C800-D0:CEDF`): inventory lists, icon upload, ring palettes
- `src/ringmenu/entries.s` (`D0:CEDF-D0:D66F`): menu sounds, spirits, loading the entries of each ring
- `src/ringmenu/entry_text.s` (`D0:D66F-D0:DA60`): numbers, costs and prices in entry captions
- `src/ringmenu/target.s` (`D0:DA60-D0:DEFB`): target cursor, swap animation, the debug position display
- `src/ringmenu/disable.s` (`D9:FC00-D9:FE12`): ring geometry, disabled entries

In `D0:C800-DEFB`, `D9:FC00-FE12`: Static analysis only. Called only from `ringmenu` (plus `Icons_UploadList`
through `C0:6409` from menu); same D = 0 / DB = 0 convention.

## Public entry points (jump table `C0:6400`)

| Entry | Target | Callers |
|---|---|---|
| `C0:6400` | `RingMenu_Init` | `C0:0012` from the boot program (`7E:AF20`) |
| `C0:6403` | `RingMenu_Run` | `C0:0015` from `C1:CB38` (field, X/Y = actors, A = `$99`) |
| `C0:6406` | `Inventory_AdjustItemCount` | none found |
| `C0:6409` | `Icons_UploadList` (D0) | `C7:703B` (menu, X = VRAM `$4300`) |
| `C0:640E` | `Icons_ExpandTile` (D0) | none (seeded t2) |
| `C0:6411`/`C0:6414`/`C0:6417` | `Shop_OpenBuy` / `Sell` / `Forge` | `C0:0048/004B/004E` (event ops) |
| `C0:641A`/`C0:641D` | `RingMenu_DimPaletteFar` / `RestorePaletteFar` | `C1:3318`, `C1:3325` (unreferenced) |
| `C0:6420` | `Inventory_AddItem` | `C0:0051`, `Treasure_GiveDrop` |
| `C0:6423` | `Inventory_AddEquippedItem` | `Character_Init` (starting equipment) |
| `C0:6426` | `Inventory_GetWeaponId` | menu (`C7:6489`, `C7:65DC`, `C7:7073`) |

## Calling convention

Every far entry starts `PHP / PHB / PHD`, calls `RingMenu_ZeroDpAndBank` (D = 0, DB = 0) and
leaves through `RingMenu_ReturnFar` (`PLD / PLB / PLP / RTL`). State lives in bank-0 page
`$18`-`$19` (`db/modules/ringmenu/ram.txt`); the inventory in `7E:CC24-CC5B`.

## Inventory (`7E:CC24-CC5B`)

`inventoryHead/Body/Accessory` (12 bytes each: armour index, owner + 1 in bits 6-7),
`inventoryItems` (12 bytes: item id, count 1-4 in bits 5-7), `weaponGrades` (8 bytes, per type:
grade, owner + 1 in bits 6-7). `Inventory_StoreItem` / `Inventory_AdjustItemCount` /
`Inventory_RemoveEntry` keep the lists packed; event flag `$0F` returns the add result.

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

## Data

`RingMenu_CharacterMasks` (`C0:6B46`), `RingMenu_NextAnimationState` (`C0:6EE9`), jump tables
`RingMenu_AnimationStates`, `RingMenu_SelectHandlers`, `RingMenu_EquipActions`,
`Shop_ConfirmHandlers`. `C0:7EDF-8000` is unreachable leftover code, rejected with `notcode`.

`RingMenu_DisabledColours`, `RingMenu_FrameTileSlots` (rejected as code: it was a tier-2 seed),
`RingMenu_NameSources`, `RingMenu_WindowCodes` (`[open]`, `[close]`, `[gold]`),
`RingMenu_DisableRules`; jump tables `RingMenu_EntryLoaders`, `RingMenu_DetailHandlers`.
Read here but owned elsewhere: `D8:FD60` (ring offsets), `D8:FD70` (spell groups), `D8:FD7E`
(`RingMenu_Entries`), `D8:FF18` (`RingMenu_Angles`), `D9:FEF4` (10 pulse colours), `D9:FF08`
(hex digit tiles), `D2:C680` (frame tiles), `D2:C900` (icon palettes), `C8:1000` / `C8:1E6A`
(sprite palettes).

## What it does

- **Inventory list of a ring** (`RingMenu_GetInventoryList`) and the **entry lists**
  (`RingMenu_LoadEntries` -> `RingMenu_EntryLoaders`): items (ids below `$0D`), spirits known by
  character 1 / 2 (`7E:E3C8 + n` bits 3-5 / `7E:E5C8 + n` bits 0-2, the per-spirit known-spell
  bits; `Magic_FindSpiritOfSlot1/2`), the 7 settings, owned weapon types, armour; spell lists of a
  spirit (`RingMenu_LoadSpellEntries`); the buy shop list (`RingMenu_LoadShopEntries`).
  `RingMenu_RotateToCursor` puts the saved entry first and adds the discard entry to armour rings.
- **Disabled entries** (D9, `RingMenu_DisableEntries`): per ring a status mask
  (`RingMenu_DisableRules`, 4-byte records handler + mask), per settings entry
  (`RingMenu_SettingStatusMasks`, in module `data` at `D9:FE12`), forge limits, weapons of a busy
  character, Mana Magic.
- **Icons**: entry word = icon (low byte, 96-byte 3bpp icon of `Gfx_MenuIcons`) and palette (high
  byte, 5 colours at `D2:C900 + 10 * n`). `Icons_Build` / `Icons_ExpandIconTile` /
  `Icons_ConvertTile` expand to 4bpp with a colour offset of 0/5/10 (three icons share a palette
  row), `Icons_Upload` DMAs 2 x 64 bytes. `RingMenu_BuildPalettes` writes the colours (greys when
  disabled); `RingMenu_AnimatePalettes` pulses the spirit icons and cycles spell icons.
- **Palette dimming** (`RingMenu_DimPalette` / `RingMenu_RestorePalette`, `savedBgPalette`),
  sprite palette of the ring or of the shopkeeper (`RingMenu_LoadSpritePalette`).
- **Help line**: `RingMenu_UpdateHelpText` builds `ringHelpText` (`$7F $52`, a name code `$54-$57`
  from `RingMenu_NameSources`, then details: item count, MP, attack before -> after, defence
  before -> after, price, forge level) and prints it with the one-line dialogue window.
  Number helpers `Text_Append*`, `Math_Divide`.
- **Targets**: `Target_FindCandidates` (allies `7E:E000` or enemies `7E:E600`, up to three, on
  screen, present, fitting the spell / item), `Target_Choose` (cursor sprites, 'all' blinking).
- **Swap animation**: `RingMenu_AnimateSwap` flies the two icons between characters
  (`swapFlightA/B`).
- **Sounds**: `RingMenu_Sound*` (`$0C`, `$0D`, `$0E`, `$29`, `$2A`, `$2B`, `$2C`, `$4B`, `$28`, `$A3`).
- **Polar coordinates** (D9): `RingMenu_PolarToScreen` with the sine table `D9:7DE0`.
- **Position display**: `Debug_ShowLeaderPosition` shows actor 0's xPos / yPos in hex when event
  flag `$F5` is set (digit tiles `D9:FF08`), called when the ring menu opens.

## Local labels and operands (review-b)

68 local labels named (loops, exits, ring cases); about 140 conditional branch targets inside
long routines (`RingMenu_SetNameCode`, `Target_CheckCandidate`, `Shop_GetSelectedPrice`, ...)
stay automatic. Inventory offsets count from 7E:CC00 (`characterNames`, the start of the saved
block); they are written `inventoryHead-$24` so they do not read as names. In
`Icons_ConvertTile` the X-indexed direct-page operands are byte offsets in a tile, written raw.

## Not understood

- `C2:0018` (called when a field ring closes), `7E:011F` bits 6/7 (allow items 6 and 7),
  actor byte `$1C` (blocks weapon swaps and, in `C0:BF02`, opening the menu), actor byte `$60`
  (0 or `$40` needed to cast), `controllerCharMask` bit 7 (used by `Shop_Setup`).
- `ringFlags` bit 0: which palette set the icons use; set when the caller's A (`$99`) is 0.
- `Equip_StoreForCharacter` / `Shop_RemoveSoldItem` write armour 21 into any armour slot (21 is
  the first body piece, `No`); whether that is right for head/accessory slots was not checked.

- `Target_CheckCandidate`'s per-item / per-spell tests (items 4 and 5, spell `$21`, typeId
  `$54`/`$55`/`$EA`, status `$73FC`) are listed but not named.
- `ringEntryFlags` bit 15 (no colour cycling, from bit 7 of a spell entry word).
