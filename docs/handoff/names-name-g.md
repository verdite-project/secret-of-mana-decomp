# Names proposed by name-g (ring menu, shops) for other modules

Static evidence only. Owners apply them when the code agrees.

## Routines

| Address | Module | Proposed name | Evidence |
|---|---|---|---|
| `C0:0012` | ui_1 | `Stub_RingMenu_Init` | `JMP C0:6400` -> `RingMenu_Init` |
| `C0:0015` | ui_1 | `Stub_RingMenu_Run` | `JMP C0:6403` -> `RingMenu_Run` |
| `C1:CB38` | engine_5 | `RingMenu_CallAndApply` (name-a: `Menu_CallAndApply`) | `JSL C0:0015` (the ring menu, A = `$99`, X/Y actors), then `Menu_ApplyResult` |
| `C1:3312` / `C1:331F` | module_e | (palette dim / restore thunks) | `JSL C0:641A` (`RingMenu_DimPaletteFar`) / `JSL C0:641D` (`RingMenu_RestorePaletteFar`); unreferenced |
| `C7:702F` | ui_2 | (upload the 12 icons) | `$FF` at `[A178]`, then `Icons_UploadListFar` with X = VRAM `$4300` |
| `C7:6411`, `C7:65B4`, `C7:7067` | ui_2 | - | call `Inventory_GetWeaponIdEntry` (`C0:6426`): Y = weapon type -> A = weapon record |

## Corrections / additions to other hand-offs

- **Entry words** (`D8:FD7E`, `docs/formats/tables.md`): low byte = icon number (96-byte icon of
  `Gfx_MenuIcons`, `Icons_Build`), high byte = icon palette (5 colours at `D2:C900 + 10 * n`,
  `RingMenu_BuildPalettes`). Bit 7 of the low byte of a spell entry word is moved to the flags
  (`RingMenu_AddSpellEntry`). `D8:FD62` (second word of the ring offsets) is the group used for
  the 12 icon ids of `Icons_UploadList`. `D8:FD70` holds one group per spirit (spell lists).
- `D0:CA10` (gfx.md): now traced (t2 seed); it is `Icons_ExpandTile`, one 3bpp tile of
  `Gfx_WeaponTiles` to 4bpp at `7E:Y`, reached only from the unreferenced stub `C0:640E`.
- `D0:CE53` was a tier-2 seed; it is a 10-byte table (`RingMenu_FrameTileSlots`), now `notcode`.
- `D0:C68F-C7FF` is data (byte streams continuing `D0:C196-C68E`), not code of module C.
- `D9:FD10` holds 4-byte records (handler, mask), so the jump table at `D9:FD0D` has stride 4;
  `D9:FD2C` (the ring-1 handler) was untraced: now seeded t1.

## Actor fields and RAM seen here (for `db/global`)

| Address / field | Meaning | Evidence |
|---|---|---|
| actor `$1C8-$1CF` of characters 1 and 2 (`7E:E3C8`, `7E:E5C8`) | known-spell bits per spirit (character 1 bits 3-5, character 2 bits 0-2) | `Magic_FindSpiritOfSlot1/2`, `RingMenu_LoadSpellEntries`; overlaps `Actor::reward` (monsters), so not added to the struct |
| actor byte `$1C` | non-zero blocks weapon swaps (`C0:776E`) and opening the ring (`C0:BF02`, with byte `$60`) | |
| actor byte `$60` | must be 0 or `$40` to cast (`RingMenu_CheckSpellCost`); bits 5-7 disable the magic ring (`D9:FD2C`) | |
| `7E:CC24`, `CC30`, `CC3C`, `CC48` | `inventoryHead/Body/Accessory/Items` (module_c_1 ram.txt) | `Inventory_StoreItem` |
| `7E:011F` bits 6 / 7 | items 6 / 7 may be used only when set | `RingMenu_UseItem` |
| event flags `$B0-$B7` (`7E:CFB0`) | forge level per weapon type (max 8) | `Shop_Forge`, ui_2 `C7:6461` |
| event flags `$B8-$BF` (`7E:CFB8`) | forge limit per weapon type ("need more Energy Orb") | `Shop_Forge` |
| event flag `$0F` | result of an inventory add (0 stored, 1 armour full, 2 items full) | `Inventory_StoreItem` |
| event flag `$F5` | shows the leader's coordinates in hex in the ring menu | `Debug_ShowLeaderPosition` |
| `7E:19F0-19F3` | `menuResultKind/Id/Characters/Target`, read by `Menu_ApplyResult` | `RingMenu_Run` |

## For the tools owner

- An operand override whose expression starts with `(` (`(Label & $FF0000)+1`) is written as
  `lda f:(...)+1,x`, which ca65 reads as indirect: the build failed with "Illegal addressing
  mode" instead of lint rejecting the entry. Worked around with `1+(...)`.
- `D0:CA10`, `C0:640E` / `C0:642E` and `D9:FD2C` are new seeds in `module_c_2/trace.txt` and
  `module_c_1/trace.txt`; `C0:7EDF-8000` and `D0:CE53-CE5D` are new `notcode` ranges. Only
  module_c_1 and module_c_2 code maps changed (`trace.py --check` reports no other module).
