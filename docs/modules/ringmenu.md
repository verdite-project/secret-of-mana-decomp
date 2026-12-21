# Module `ringmenu`

The ring menu: the circle of icons the player opens on the field to use items, cast spells,
change equipment and settings. It holds the rings and their entries, the open, switch and close
animations, selection and equipping, the inventory lists, the icons and their palettes, the help
line, the target cursor and the rules that disable entries. Shops reuse the ring (module `shop`).

## Files

| File | Range | What it holds |
|---|---|---|
| `src/ringmenu/main.s` | `C0:6400-C0:6617` | entry table (with the shop's `Shop_Open*Entry`), init, inventory add, run and main loop |
| `src/ringmenu/ring.s` | `C0:6696-C0:73DB` | session start, opening the screen, rotate / switch / character / button input, frame waits, characters, `Shop_Setup`; ring animation states, drawing entries, switching rings, confirming |
| `src/ringmenu/select.s` | `C0:73DB-C0:7AB5` | settings, weapon and equipment selection, owners, equipping |
| `src/ringmenu/icons.s` | `D0:C800-D0:CEDF` | inventory lists, icon upload, ring palettes |
| `src/ringmenu/entries.s` | `D0:CEDF-D0:D822` | menu sounds, spirits, loading the entries of each ring, their captions (spell cost, weapon attack, armour defence) and number helpers (`RingMenu_Append*`, `Math_Divide`) |
| `src/ringmenu/target.s` | `D0:DA60-D0:DEFB` | target cursor, swap animation, the debug position display |
| `src/ringmenu/disable.s` | `D9:FC00-D9:FE12` | ring geometry (polar to screen), disabled entries |

The D0 and D9 code is called only from the C0 part (plus `Icons_UploadList` through `C0:6409`
from `menu`), with the same D = 0 / DB = 0 convention. Static analysis only for the D0/D9 part.

## Entry points (jump table `C0:6400`)

| Entry | Target | Callers |
|---|---|---|
| `C0:6400` | `RingMenu_Init` | `C0:0012`, from the boot program (`Title_WaitForMessage`) |
| `C0:6403` | `RingMenu_Run` | `C0:0015`, from `Field_RunRingMenu` (`field`; X/Y = actors, A = `mapHeaderBit8`, kept as `ringPaletteArg`) |
| `C0:6406` | `Inventory_AdjustItemCount` | none found |
| `C0:6409` | `Icons_UploadList` (D0) | `LevelsPage_FinishSprites` (`menu`, X = VRAM `$4300`) |
| `C0:640E` | `Icons_ExpandTile` (D0) | none |
| `C0:6411` / `C0:6414` / `C0:6417` | `Shop_OpenBuy` / `Shop_OpenSell` / `Shop_OpenForge` | `C0:0048` / `004B` / `004E` (event ops) |
| `C0:641A` / `C0:641D` | `RingMenu_DimPaletteFar` / `RingMenu_RestorePaletteFar` | `Unused_Fx_DimRingMenuPalette`, `Unused_Fx_RestoreRingMenuPalette` (unreferenced) |
| `C0:6420` | `Inventory_AddItem` | `C0:0051`, `Treasure_GiveDrop` |
| `C0:6423` | `Inventory_AddEquippedItem` | `Stats_InitCharacter` (starting equipment) |
| `C0:6426` | `Inventory_GetWeaponId` | `menu` (`WeaponLevels_ShowDetail`, `WeaponLevels_DrawList`, `WeaponLevels_PutIcons`) |

Every far entry starts `PHP / PHB / PHD`, calls `RingMenu_ZeroDpAndBank` (D = 0, DB = 0) and
leaves through `RingMenu_ReturnFar` (`PLD / PLB / PLP / RTL`).

## A ring menu session

`RingMenu_Run` sets up a session (`RingMenu_BeginSession`, `RingMenu_SetupCharacters`), opens the
screen (`RingMenu_OpenScreen`: dimmed background, frame tiles, text window) and runs
`RingMenu_MainLoop` until `ringRunning` is 0. It returns its result in `menuResultKind` and the three bytes after it (`7E:19F0-19F3`)
(`menuResultKind`, `menuResultId`, `menuResultCharacters`, `menuResultTarget`), which
`Field_ApplyMenuResult` (`C1:DB6B`, `field`) acts on: 0 item used, 1 spell cast, 2 equipment changed,
`$80` nothing, `$C0` a full-screen menu was opened.

- **Rings** (`ringIndex`, `RING_*`): 0 items, 1 magic (characters 1 and 2), 2 settings, 3 weapons,
  4-6 armour (head, body, accessory; reached through settings entry 0). Up/Down switch rings,
  Left/Right rotate, X shows the next free character, B selects, Y backs out or closes.
- **Animation** (`ringAnimState`, `RING_STATE_*`, `RingMenu_AnimationStates`): the radius grows
  (open), flies out to `$FE` and back in to `$24` (ring switch), shrinks (switch back). Each frame
  `RingMenu_DrawEntry` turns every entry's angle and converts it to a screen position through
  `RingMenu_PolarToScreen` (D9, sine table `Math_SineQuarterBytes` at `D9:7DE0`). Entries are
  `RingEntrySprite` records at `ringEntrySprites`.
- **Entries.** `ringEntryWords` (icon, palette) and `ringEntryFlags` (owner, disabled) are built
  by `RingMenu_LoadEntries` (D0, through `RingMenu_EntryLoaders`) from the inventory: items (ids
  below `$0D`), the spirits known by character 1 / 2 (`7E:E3C8 + n` bits 3-5 / `7E:E5C8 + n` bits
  0-2, the per-spirit known-spell bits; `Magic_FindSpiritOfSlot1/2`), the 7 settings, owned weapon
  types, armour; the spells of a spirit (`RingMenu_LoadSpellEntries`); the buy list of a shop
  (`RingMenu_LoadShopEntries`). The saved cursors (`ringCursors`, `spellCursors`, `ringLastRing`)
  put the last choice under the cursor again; `RingMenu_RotateToCursor` puts the saved entry first
  and adds the discard entry to armour rings.
- **Selection** (`RingMenu_ConfirmSelection` -> `RingMenu_SelectHandlers`): items
  (`RingMenu_UseItem`, target choice, `Item_ApplyEffect`), spells (`RingMenu_CastSpell`,
  `RingMenu_WriteSpellCast`, `Spell_BeginCast`), settings (`RingMenu_SelectSetting`: equipment
  rings, AI target, `Menu_RunScreen` modes 1-5), equipment. Equipment takes two presses: the first
  picks (`pickedCursor`, `pickedOwner`), the second runs
  `RingMenu_EquipActions[class2 * 4 + class1]` (equip, unequip, discard through the extra discard
  entry, swap between characters with the flying-icon animation `RingMenu_AnimateSwap`,
  `swapFlightA/B`).
- **Disabled entries** (D9, `RingMenu_DisableEntries`): per ring a status mask
  (`RingMenu_DisableRules`, 4-byte records handler + mask), per settings entry
  (`RingMenu_SettingStatusMasks`, `D9:FE12`), forge limits, the weapons of a busy character, Mana
  Magic.
- **Icons.** Entry word = icon (low byte, a 96-byte 3bpp icon of `Gfx_MenuIcons`) and palette
  (high byte, 5 colours at `RingMenu_IconColours` + 10 * n, `D2:C900`). `Icons_Build` /
  `Icons_ExpandIconTile` / `Icons_ConvertTile` expand to 4bpp with a colour offset of 0/5/10 (three
  icons share a palette row); `Icons_Upload` DMAs 2 x 64 bytes. `RingMenu_BuildPalettes` writes the
  colours (greys when disabled); `RingMenu_AnimatePalettes` pulses the spirit icons
  (`RingMenu_SpiritPulseColours`) and cycles the spell icons.
- **Palette dimming** (`RingMenu_DimPalette` / `RingMenu_RestorePalette`, `savedBgPalette`), and
  the sprite palette of the ring or of the shopkeeper (`RingMenu_LoadSpritePalette`).
- **Help line.** `RingMenu_UpdateHelpText` builds `ringHelpText` (`$7F $52`, a name code
  `$54-$57` from `RingMenu_NameSources`, then details: item count, MP, attack before -> after,
  defence before -> after, price, forge level) and prints it with the one-line dialogue window
  (`RingMenu_WindowCodes`). Number helpers `RingMenu_Append*`, `Math_Divide` (`entries.s`); the shop's details (price,
  forge level, wearers) are `src/shop/captions.s`.
- **Targets.** `Target_FindCandidates` (allies at `7E:E000` or enemies at `7E:E600`, up to three,
  on screen, present, fitting the spell or item), `Target_Choose` (cursor sprites, "all"
  blinking).
- **Sounds.** `RingMenu_Sound*` (`$0C`, `$0D`, `$0E`, `$29`, `$2A`, `$2B`, `$2C`, `$4B`, `$28`,
  `$A3`).
- **Position display.** `Debug_ShowLeaderPosition` shows actor 0's `xPos` / `yPos` in hex when
  event flag `$F5` is set (digit tiles `Gfx_DebugHexFont`, `D9:FF08`); it is called when the ring
  menu opens.

## Inventory (`inventoryHead`, `7E:CC24-CC5B`)

`inventoryHead/Body/Accessory` (12 bytes each: armour index, owner + 1 in bits 6-7),
`inventoryItems` (12 bytes: item id, count 1-4 in bits 5-7), `weaponGrades` (8 bytes, one per
weapon type: grade, owner + 1 in bits 6-7). `Inventory_StoreItem`, `Inventory_AdjustItemCount`
and `Inventory_RemoveEntry` keep the lists packed; event flag `$0F` returns the result of an add.
Inventory offsets count from `7E:CC00` (`characterNames`, the start of the saved block) and are
written `inventoryHead-$24` so that they do not read as names.

## RAM and structures

- Bank-0 page `$18-$19` (`db/modules/ringmenu/ram.txt`): `ringRunning`, `ringIndex`,
  `ringAnimState`, `ringFlags`, `ringEntryWords`, `ringEntryFlags`, `ringCursors`, `spellCursors`,
  `pickedCursor`, `pickedOwner`, `ringHelpText`, the result bytes, `shopMode`, `shopListPtr`.
- Structures (`db/modules/ringmenu/structs.txt`): `RingEntrySprite` (one per entry, `ringEntrySprites`),
  `SwapFlight` (the two flying icons).
- In `Icons_ConvertTile` the X-indexed direct-page operands are byte offsets in a tile and are
  written raw.

## Data and formats

- Owned here (typed in the code): `RingMenu_CharacterMasks` (`C0:6B46`),
  `RingMenu_NextAnimationState` (`C0:6EE9`), the jump tables `RingMenu_AnimationStates`,
  `RingMenu_SelectHandlers`, `RingMenu_EquipActions`, `Shop_ConfirmHandlers`,
  `RingMenu_EntryLoaders`, `RingMenu_DetailHandlers`; `RingMenu_DisabledColours`,
  `RingMenu_FrameTileSlots`, `RingMenu_NameSources`, `RingMenu_WindowCodes`,
  `RingMenu_DisableRules`.
- Read here, decoded by codecs (module `data`): `RingMenu_EntryGroupOffsets` (`D8:FD60`),
  `RingMenu_SpiritSpellGroups` (`D8:FD70`), `RingMenu_Entries` (`D8:FD7E`), `RingMenu_Angles`
  (`D8:FF18`), `RingMenu_SettingStatusMasks` and the shop messages (`D9:FE12`),
  `RingMenu_FrameTiles` (`D2:C680`), `RingMenu_IconColours` (`D2:C900`), `Pal_Sprites`
  (`C8:1000`). Formats: [tables.md](../formats/tables.md), [graphics.md](../formats/graphics.md),
  [formats/README.md](../formats/README.md) (`misc`).
- `C0:7EDF-8000` (end of `shop.s`) is unreachable leftover code, marked `notcode`.

## Not understood

- `mapHeaderByte4` bits 6/7 (allow items 6 and 7): which maps set them. `Setup_FlagNumberObjectsFar`
  (`C2:0018`, called when a field ring closes) asks set-up objects showing a number (`effectState`
  `$40`) to stream their effect tiles again. A running action (`actionKind`) blocks weapon swaps
  and, in `Field_OpenRingMenu`, opening the menu; casting needs `effectState` 0 or `$40`. (`controllerCharMask` bit 7, used by `Shop_Setup`, marks the
  controller of the actor that started the running script: set by `Event_Trigger`, cleared by
  `Event_OpEnd`.)
- `ringFlags` bit 0: which palette set the icons use; set when the caller's A (`mapHeaderBit8`) is 0.
- `Equip_StoreForCharacter` and `Shop_RemoveSoldItem` write armour 21 (the first body piece) into
  any armour slot; whether that is right for head and accessory slots was not checked.
- The per-item and per-spell tests of `Target_CheckCandidate` (items 4 and 5, spell `$21`, typeId
  `$54` / `$55` / `$EA`, status `$73FC`) are listed but not named.
- `ringEntryFlags` bit 15 (no colour cycling, from bit 7 of a spell entry word).
