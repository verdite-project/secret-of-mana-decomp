# Hand-off: agent datanames (last automatic global labels)

Brief: name the remaining `data_`, `sub_` and `loc_` labels. Build `build/datanames`.

## Counts (from the generated `.s` files, `^(data|sub|loc)_[0-9A-F]{6}`)

| Kind | Before | After |
|---|---|---|
| `data_` | 248 | 15 |
| `sub_` | 76 | 0 |
| `loc_` | 5 | 5 |

Check: `python tools/build.py --build-dir build/datanames --strict-assets` prints MATCH (381 codec
ranges, 0 fell back). `python tools/lint.py` ends `lint: 0 error(s), 0 warning(s)`. The gfx and setup
codecs' `verify` both match. A fresh `setup` extraction (`--src build/datanames/fresh/setup`) writes
`until SetupObj_TestEntityOffsetHigh@36B8` and builds byte-identical. No other codec writes code-label
names into its asset text.

## Where each name lives

- **gfx codec ranges** (191): `label=` in `tools/formats/gfx/ranges.txt`, then
  `python tools/formats/gfx/cli.py manifest` rewrote `db/assets/gfx.txt`. Note: the
  "sprite tile pools" and "packed streams" sections of `ranges.txt` are printed by `mkranges.py`. If
  someone pastes its output in again, the labels are lost unless `mkranges.py` learns to print them.
- **lz and tables codec ranges** (20 lz, 5 tables): the manifests `db/assets/lz.txt` and
  `db/assets/tables.txt` are generated from tool code (`LABELS` in `tools/formats/lz/cli.py`, `label`
  in `tools/formats/tables/schema.py`), which I do not own. So the names are in
  `db/modules/data/labels.txt`, which overrides the manifest. To move them into the codecs, copy the
  names into those two files.
- Everything else: `labels.txt` and `comments.txt` of the owning module. New files:
  `db/modules/data/labels.txt`, `db/modules/data/comments.txt`, `db/modules/header/labels.txt`. The
  boot names went onto the existing kind-only lines in `db/boot/labels.txt`.

## Names given

### Data in code modules

| Address | Name | Reader / evidence |
|---|---|---|
| C2:B7DA | `WorldMap_RoamerPieceData` | the target of every pointer in `WorldMap_RoamerPieceLists` and `WorldMap_RoamerBlinkLists` (`WorldMap_DrawRoamingSprite`) |
| C1:FEF2 | `World_ObjectSpriteListData` | the target of `World_ObjectSpriteLists` (8 pointers) |
| C2:AD7A | `WorldMap_HdmaChannelRegs` | `WorldMap_InitHdma` copies 6 x 8 bytes to `DMAP0`..`DMAP5` |
| C1:F3C9 | `Field_DialogueWindowHdma` | copied to 7E:05D0 by C1:F2AC. **Reader found**: `Field_NmiDialogueWindow` sets `A1TL1 = $05D0` (DMAP `$42`, CGDATA, indirect) and `A1TL0 = $05DB` (CGADD) while the dialogue window is open |
| C6:5700 | `WorldMap_SkyColumns` | `WorldMap_ScrollSky`: `skyColumnSource = $5700 + skyColumnIndex * 16` (index 0-223), DMA'd from bank C6 by `WorldMap_UploadSkyColumns` |
| C8:0600 | `TileAnim2_FramePtrs` (table) | `TileAnim2_Setup` (entry n and n + 1) |
| C0:640C | `RingMenu_EntrySpritesAddr` | the word `$18C0` = address of `ringEntrySprites`, loaded by `LevelsPage_InitSprites` |
| C0:FFFC | `Header_ResetVector` | `Joy_Update` soft reset (`lda f:`, dec, push, `rtl`) |
| D8:FF16 | `RingMenu_DiscardEntryWord` | the word after `RingMenu_Entries`; `RingMenu_RotateToCursor` appends it (`@addDiscard`), `RingMenu_SetCentre` and `RingMenu_MarkSelectedEntry` compare it |
| CC:0B61 / CC:0B6F | `Credits_StepHandlers` / `Credits_CharHandlers` | `jsr (…,x)` in `Credits_Update` / `Credits_PrintLine` |
| C9:FFE1 / C9:FFEF | `CreditsDup_StepHandlers` / `CreditsDup_CharHandlers` | the same in `CreditsDup_Update` / `CreditsDup_PrintLine` |
| 7E:A60D / 7E:A6AF | `Joy_Port1ReadHandlers` / `Joy_Port2ReadHandlers` | `jsr (…,x)` in `Joy_ReadPad`: Auto, Data2, Serial, None readers |
| 7E:BCE9 | `Pal_FixedColours` | `Pal_UploadFixed` (`lda #$BCE9` as the DMA source) |
| 7E:BE5A | `Unused_PalTrailingByte` | one `$07` byte, no reader (boot-program.md) |

### Tables and LZ codec ranges (names in `db/modules/data/labels.txt`)

| Address | Name | Reader |
|---|---|---|
| D8:FD60 | `RingMenu_EntryGroupOffsets` | `Icons_LoadEntryWords`, `RingMenu_LoadRingEntries`, `…LoadSpiritEntries`, `…LoadSettingEntries`, `RingMenu_AddEntry` |
| D8:FD70 | `RingMenu_SpiritSpellGroups` | `RingMenu_CollectEntries` |
| D0:2A80 | `Spell_SpiritCasterTable` | `Spell_StartEffect` |
| D0:3A30 | `Unused_Stats_FlagWords` | none (tables.md: 16 words, no reader) |
| D0:3CD0 | `Unused_Stats_RisingWords` | none (256 words rising 0 to $FFFF) |
| C7:C1C0 | `TitleFont_Lz` | title program; `Credits_LoadFont` |
| DC:E800 / DC:F240 | `TitleLogo_Lz` / `TitleFoliage_Lz` | title program (graphics.md, Title screen) |
| D8:77E0, DA:B63A … DB:D1FA (17) | `SetupGfx_EntryNN` | LZ blobs reached from `SetupGfx_Entries` (D0:BC52); NN = the lowest entry index that `ranges.txt` lists (`entries=`) |

### gfx codec ranges

| Range(s) | Name(s) | Reader |
|---|---|---|
| 123 object tile pools `D5:0000-DA:0D60`, `DC:0000-7CC0` | `Gfx_ObjTiles_TypeXX` | XX = the lowest object type whose record (`Ai_TypeTable`, D0:0000 +0) starts its tiles there (`sets=`). DC:0000 (`Gfx_ObjTiles_TypeDB`) is also the 4bpp base word of `Map_TileGraphicsLists` |
| 18 mask-and-history streams | `SetupGfx_EntryNN` | `SetupGfx_Entries` (lowest `entries=` index) |
| DB:DE3F … DB:F5E8 (12) | `SetupGfx_Block00`-`11` | the $400-byte blocks of the `D0:BB0C` list, `Setup_UnpackSetListToRam` |
| DC:7E60, DD:0000, DE:0000, DE:7460, DF:0000, DF:67A0, DF:E520, DF:E800 | `Gfx_MapTiles4bpp`, `…Part2` … `…Part8` | one index space from the bases at `Map_TileGraphicsLists` (CC:E270), cut only around filler. DD:0000 is also the type-7 base |
| DF:6000, DF:7728 | `Gfx_MapTiles3bpp`, `Gfx_MapTiles3bppPart2` | 3bpp base of CC:E270 |
| DF:E7E0 | `Gfx_MapTile2bpp` | 2bpp base of CC:E270 |
| D1:F118 | `Gfx_EffectDigitTiles` | `Effect_LoadDigitTiles` expands 50 tiles from D1:F100 (tile 0 sits in the anim range) |
| D2:D080 | `Gfx_SpriteWindowTiles` | `SpriteWindow_ExpandTile*`, `WindowEdit_CopyPreviewTiles` |
| D2:D480 | `Gfx_TextBlendMasks` | `Text_BlendTilePair` (AND masks), `WindowEdit_CopyPreviewTiles` |
| D2:D880 | `Gfx_MenuFrameTiles` | `Menu_CopyFrameTiles`, `Menu_LoadSpriteTiles` |
| D2:DB80 | `Pal_WindowColourSets` | `Window_LoadPaletteColours`, `Window_InitColourTable`, `WindowEdit_CopyColourTriple` |
| D2:DBC0 | `Pal_MenuColourSets` | `Menu_LoadSpriteTiles`, `Menu_LoadPalette`, `Menu_LoadModeColours`, `Menu_LoadHighlightColours` |
| D2:7E00 | `Pal_HudColours` | `Map_LoadBgPalettes`, `Field_UpdateBg3Scene`, `Party_UpdateAttackGauge`, `Character_ChargeAttack` |
| D2:7E70 / D2:7F00 | `Gfx_Bg3ShiftTiles` / `Gfx_Bg3Tiles` | `Bg3_LoadTiles` (data4) |
| C6:2000 / C6:3000 | `Gfx_WorldBgTiles` / `Gfx_WorldSpriteTiles` | `World_LoadTiles` (VRAM $4000) / `World_LoadSpriteTiles` (VRAM $6000) |
| C6:6C00 / C6:75B0 | `Gfx_Bg3ExtraTiles` / `Pal_Bg3ExtraColours` | `Map_InitBg3` / `Map_LoadBgPalettes`, both only when `mapChangeFlags` bit 0 is set |
| C7:FB00 | `Gfx_WorldMapCompassTiles` | `WorldMap_UploadCompassTiles` |
| C7:FBE0 / C7:FC00 | `Pal_Menu` / `Gfx_MenuBgTiles` | `Menu_LoadGraphics`, `Menu_LoadPalette` |
| CC:FD80 | `Pal_MenuCharacters` | `Menu_LoadCharacterSprites` |
| CC:0B5B / C9:FFDB | `Credits_Colours` / `CreditsDup_Colours` | `Credits_ClearScreen` / `CreditsDup_ClearScreen` |
| DC:FF80 | `Gfx_CreditsTiles` | `Credits_LoadTiles`, `CreditsDup_LoadTiles` |
| D9:FF08 | `Gfx_DebugHexFont` | **reader found**: `Debug_UploadHexDigit` (D0:DE94). graphics.md now says so; the `note=unused` in ranges.txt still needs correcting by the gfx owner |
| D2:C680, D2:DFE4, D2:FDFE, C2:FFDC, C6:4840, D2:7D0C | `Unused_Sprites16x16`, `Unused_Glyphs12`, `Unused_Glyphs12Kanji`, `Unused_GreyRampColours`, `Unused_ColourGradients`, `Unused_SpriteFrameRecords` | none (graphics.md "unused") |

### Routines

| Address | Name | Evidence |
|---|---|---|
| C2:051C | `SetupObj_TakeEntityOffsetHigh` | tests and clears byte +$35 (carry). Retried as asked. Every write to $34-$35 in banks C0-C2 and D0 is accounted for: Setup init clears $34-$35 (16-bit `stz` at C2:22D6), the hitReaction code at C2:0F78 and C2:5454-5565 does 8-bit writes or 16-bit read-modify-write that keeps $35, and no action script pokes $34/$35 (`poke` offsets in `actions.txt`). Nothing sets the byte for a set-up object, so it gets a name for the mechanism only |
| C2:36B8 | `SetupObj_TestEntityOffsetHigh` | the `until` end test of the action at C2:D81C |
| C0:0033, 0042, 0069 | `Stub_Combat_NoOp`, `…B`, `…C` | public-table slots -> C0:381B / 382A / 3851 -> `Combat_NoOp`; 0033 is called by `Effect_RestoreTargetState` |
| C0:381B, 382A, 3830, 3833, 3836, 3839, 3851 | `Combat_NoOpEntry`, `…B` … `…G` | `jmp Combat_NoOp` slots of module_b_1's table (named like the `…Entry` neighbours) |
| C1:F29C / C1:F2AC | `Field_InitDialogueWindowHdma` / `Field_CopyDialogueWindowHdma` | see `Field_DialogueWindowHdma` above |
| C1:FDB8 | `WorldMap_UploadCompassTiles` | DMA of C7:FB00 to VRAM $7000 from `WorldMap_Init` |
| CC:0AA1 / C9:FF21 | `Credits_LoadTiles` / `CreditsDup_LoadTiles` | credits step 6: copies `Gfx_CreditsTiles` into creditsTilemap and queues it |
| C0:266D, 267B, 2689, 26A5 | `Menu_WidgetBlock4x4`, `Menu_WidgetMagicLevelsBlock`, `Menu_WidgetWeaponLevelsBlock`, `Menu_WidgetSliderTrack` | widget kinds 4, 5, 6, 8. Uses taken from `assets/misc/menus.txt`: kind 5 appears only in the magic-levels list and kind 6 only in the weapon-levels list. Kind 8 is the 9x1 block (end, ticks, centre, end) drawn on rows 4/6/8 of the window-edit screen. `docs/formats/menus.md` updated |
| C0:2985 | `WeaponLevels_FillTopStrip` | from `Menu_RedrawLayout`, only when menuState 9 and menuCharacter 0 |
| C1:FAAF | `World_SyncArrivalBottomRows` | copies or swaps the last 64 bytes of `arrivalTiles` / `arrivalTilesShown` by `flightMode` |
| C1:0085 … C1:00DB | `Unused_OldCopy_Ai_OpEnd`, `…_Ai_AdvanceAndYield`, `…_Ai_Advance1`-`4`, `…_Ai_GetCounter0` | byte comparison: C1:0080-00FF = C1:0100-017F except the jsr operand ($26E0 instead of $263C) |
| C1:00F0 | `Unused_OldCopy_Ai_GetCounter1Part` | the old copy of `Ai_GetCounter1` starts at C1:00E9. The tracer's start at C1:00F0 is off the instruction grid (code map, see below) |
| C1:1945, 1970, 199B, 19C6 | `Unused_Ai_OpJnotSlotOrDist1/2/4/8` | `Ai_OpJnotSlotDistN` with the distance compare inverted (`beq` for `bne`); not in `Ai_OpcodeHandlers` |
| C1:2729, 276F, 27B4 | `Unused_OldCopy_Ai_HighestSetBit`, `Unused_OldCopy2_…`, `Unused_OldCopy3_…` | byte-identical to C1:2710 |
| C1:275A, 279F | `Unused_OldCopy_Ai_Random`, `Unused_OldCopy2_Ai_Random` | byte-identical to C1:26FB |
| C1:2787 | `Unused_OldCopy_Ai_CommitCallDepth` | = C1:26E3- (from the `bcs`) except the jsr operand |
| C1:286C | `Unused_Fx_FindFreeDmaGroup` | not a copy (the code right after `Fx_FreeDmaQueue`): looks for a zero count in `fxDmaGroupCounts`, but X never advances |
| C1:3312 / C1:331F | `Unused_Fx_DimRingMenuPalette` / `Unused_Fx_RestoreRingMenuPalette` | thin JSL wrappers |
| C1:479D | `Unused_Fx_CopyBytesLong` | own 6-byte frame, two 24-bit pointers and a count from the stack, byte + word copy via `[dp],y`. The old header said "works in its caller's D frame", which is not right |
| C1:BC2C | `Unused_Map_TestStepBothAxes` | `Map_TestHorizontalStep` then `Map_TestVerticalStep` |
| C1:CAE7 | `Unused_Spell_RunEffectOverMenu` | menu redraw, NMI wait, `Fx_RunSpellEffectFar`, OAM clear |
| C1:E2BC | `Unused_Hud_ClearForAiAllies` | `Hud_ClearTilemap` per present character with `controllerMask` 0 |
| C1:F1BE | `Unused_Event_SkipFiveBytes` | eventScriptPtr += 5, then `Event_StorePtrContinue` |
| C2:0A3F / C2:0A43 | `Unused_SetupObj_ReturnMinusOne` / `…B` | `lda #$FFFF / rts` |
| C2:60AD | `Unused_BitingLizard_IdleListByDir` | a fourth by-direction list (DC:E292) after the three `BitingLizard_IdleListMode1` reads |
| C3:05DF | `Unused_Sound_RebaseSrcPtr` | arithmetic on `soundSrcPtr+1` with `soundPtrBias` |

Turned into locals of the routine before them (kind `local`, as review-b did for the boot epilogues):
`@unreachedRts` at C0:3F27, C1:2123, C1:2139, C1:214C, C1:2728, C1:DC37, C2:2389, C2:3E26, C2:4411,
C2:52EF, C2:63AA, C2:65DB, C2:67AC, C2:6BAC, C2:7271. `@unreachedRtl` at C0:0078 and C1:8380 (the entry
`Effect_PositionNumberPopup` that follows stays global). `@unreachedIndex16` at C0:4459, C0:457A,
C0:4BF7 (`rep #$10` that falls into the next routine). `@unreachedClearCarry` at C2:65D9.
`@unreachedTail` at C2:9FF8 (a repeat of the last three instructions before it). `@vectorPadding` at
C3:0003 (the `nop` between the two sound entry vectors).

## Proposed for removal (cutting artefacts), left automatic

- `data_C80602`: entry 1 of `TileAnim2_FramePtrs`. It exists only because `TileAnim2_Setup` (C1:B199)
  names C8:0602. Fix: operand override `C1:B199 TileAnim2_FramePtrs+2` in engine_5 `operands.txt`
  (not my file; ctx3-a owns engine operands).
- `data_D9FD12`: the status-mask column of `RingMenu_DisableRules`. It is cut by the jump table
  `D9:FD10-FD12` (module_c_2 `code.txt`) and read by `RingMenu_DisableByStatus` (D9:FD54). Fix: an
  operand override `RingMenu_DisableRules+2`, and the table typed as handler/mask pairs.
- `data_DBF7BC`, `…F7DC`, `…F7FC`, `…F81C`, `…F83C`, `…F85C`, `…F87C`, `…F89C`, `…F8BC`, `…F8DC`,
  `…F8FC`, `data_DBFF9C`, `data_DBFFBC` and the five `loc_DBF91B`, `…93C`, `…95B`, `…97C`, `…99A`:
  all come from `D0:BB0C +$128 ptr16 bank=DB` in `db/modules/data/data.auto.txt`, which types the whole
  `SetupGfx_Sets` tail as pointers into bank DB (data4.md, loc-c.md). Left for the relocation owner.

## Data5 proposals checked

`Window_*` (C7:7135..), `Text_PairTable` (C7:7299), `Menu_FileTileStrip` (C7:77E5),
`Menu_EmptySlotWord` (C7:7805), `Menu_LayoutRecords` (C7:780A), `RingMenu_SpiritPulseColours` (D9:FEF4),
`Fx_DmaKind*` (DC:F838/3D/42), `Fx_RegisterHighTargets` (DC:FC8E), `Fx_RegisterInitTable` (DC:FCC2) and
`Aegagropilon_WalkLists` (C2:DAD2) are **not automatic labels**. They are offsets inside misc and setup
codec ranges, and the code reaches them as `Window_Tables+N`, `Menu_Layouts+N`, `Fx_EffectData+N`,
`Fx_EffectData2+N`, `ScriptedObj_Data+N`. Some already exist as labels inside the asset texts
(`menus.txt`). To make them assembler labels, the codec ranges would have to be split. That is outside
this brief and not done. `RingMenu_SettingStatusMasks` (D9:FE12) and `WeaponLevels_TypeNamePtrs`
(C7:7BB7) are already applied as range labels.

## Findings for other owners

1. **`Unused_C6Map0` / `Unused_C6Map1` (misc codec, `db/assets/misc.txt`) are not unused.** They are
   the two world-map sky layers. `WorldMap_ScrollSky` sets `sky2ColumnSource = Unused_C6Map0 + index * 16`
   (index < $A0) and `skyColumnSource = C6:5700 + index * 16` (index < $E0).
   `WorldMap_UploadSkyColumns` DMAs 16 bytes per column from bank C6. The second range starts at
   C6:5723, 35 bytes inside the first layer's data (C6:5700-64FF). The misc owner should rename them and
   cut them at C6:5700. I named C6:5700 `WorldMap_SkyColumns` and did not touch the misc names (rule:
   never rename a real name).
2. `Gfx_DebugHexFont` (D9:FF08) has a reader (`Debug_UploadHexDigit`). The `note=unused` in `ranges.txt`
   and the README "unused hex font" wording should be corrected.
3. Stale text in files I may not edit: `db/modules/sound/ram.txt` (note of `soundPtrBias` cites
   `sub_C305DF`), `db/modules/module_e_2/context.txt` line 161 (`sub_C12787`), the module_e_1 comment at
   C1:003C ("keep their automatic names"), `docs/modules/misc.md` (`sub_CC0AA1`, `sub_C9FF21`) and
   `docs/modules/object_2.md` (`sub_C2051C`).
4. Code map (`module_e_1/code.txt`): the old copy of `Ai_GetCounter1` is C1:00E9-00F8, but the tracer
   starts it at C1:00F0, two bytes into an instruction. C1:00E9-00EF is emitted as `.byte`.

## Not done

- The 15 `data_` and 5 `loc_` labels above are left automatic, for the reasons given.
- I did not open the tile and palette pictures to name the pools by monster. The object pools are
  named by type number, the setup streams by entry number.
- The lz and tables names are not in their codecs' generators (see "Where each name lives").
