# module_c_2 — ring menu helpers (`D0:C68F-DEEC`, `D9:FC00-FE12`)

Named by name-g. Static analysis only. Called only from `module_c_1` (plus `Icons_UploadList`
through `C0:6409` from ui_2); same D = 0 / DB = 0 convention. Proposed to join `module_c_1` as
subsystem `ringmenu` (see `module_c_1.md`).

`D0:C68F-C7FF` is not code: byte streams that continue the `D0:C196` streams of the
`D0:C0E6` pointer table (`docs/formats/tables.md`); left untyped.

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

## Data

`RingMenu_DisabledColours`, `RingMenu_FrameTileSlots` (rejected as code: it was a tier-2 seed),
`RingMenu_NameSources`, `RingMenu_WindowCodes` (`[open]`, `[close]`, `[gold]`),
`RingMenu_DisableRules`; jump tables `RingMenu_EntryLoaders`, `RingMenu_DetailHandlers`.
Read here but owned elsewhere: `D8:FD60` (ring offsets), `D8:FD70` (spell groups), `D8:FD7E`
(`RingMenu_Entries`), `D8:FF18` (`RingMenu_Angles`), `D9:FEF4` (10 pulse colours), `D9:FF08`
(hex digit tiles), `D2:C680` (frame tiles), `D2:C900` (icon palettes), `C8:1000` / `C8:1E6A`
(sprite palettes).

## Not understood

- `Target_CheckCandidate`'s per-item / per-spell tests (items 4 and 5, spell `$21`, typeId
  `$54`/`$55`/`$EA`, status `$73FC`) are listed but not named.
- `ringEntryFlags` bit 15 (no colour cycling, from bit 7 of a spell entry word).
