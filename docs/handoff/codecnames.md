# Hand-off: codecnames (names for codec interior labels, type-number labels)

Agent codecnames, shared tree on main (b683fa4, then ff89db3 after the coordinator's merge). No
commits, pushes or uploads; no outside sources; no emulator runs (the existing coverage files in
`build/emu/coverage/` were read).

## Result

| | before | after |
|---|---|---|
| lint labels named / total | 13,333 / 13,880 | **13,880 / 13,880** |
| misc codec labels named | 67 of 193 | 193 of 193 |
| setup codec labels named | 876 of 1,297 | 1,297 of 1,297 |
| type-number labels (`...TypeNN`) | 285 | 134 (151 renamed to monster names) |

Gates (final tree): all ten codecs `verify` pass (misc 37 ranges / 17,141 bytes, setup 16 /
60,802, anim 16 / 120,501, tables 17, lz 22/22, vm 7, event 6, gfx 232 round trips MATCH,
maps 27/27, sound PASS); `build.py --build-dir build/codecnames/full --strict-assets` MATCH (377
codec ranges, 0 fell back); `build.py --mod` identical to baserom.sfc; `lint.py` 0 errors, 0
warnings; `codeclabels.py check` all up to date; `gfx/mkranges.py` regenerate-and-diff identical.
Fresh assets: all ten codecs extracted with `SOM_ASSETS=build/codecnames/assets`,
`build.py --mod --assets build/codecnames/assets` MOD BUILD OK, identical to baserom.sfc.

## Where the names live

- misc: `tools/formats/misc/itemnames.py` (`ITEM_NAMES`, address -> name, 126 entries), used by
  `layout.py` when it labels the items of a run; an item without an entry keeps
  `<table>_<address>`.
- setup: `tools/formats/setup/listnames.py` (`LIST_NAMES`, 450 entries: the 421 new names plus
  the 29 start/hit lists that were already named), used by `actions.py` as the text labels of
  lists and `goto` targets; the pool text uses the same labels. `actions.py` now tracks list
  starts in `Writer.list_addrs` instead of testing `"_list_" in name`.
- anim / gfx type labels: `tables/names.py` `type_label_names(rom)` reads the monster names from
  the ROM's string table at run time (so the type -> name map is not stored in any tracked
  file; `build/codecnames/typenames.tsv` is a dump). `codeclabels.py` uses it for the anim
  rules, `gfx/mkranges.py` for `pool_label`; `ranges.txt` (mkranges sections) and
  `db/assets/gfx.txt` regenerated.
- Asset files whose labels changed are versioned (old trees are not picked up by name):
  `misc/menus_v2.txt`, `misc/ring_messages_v2.txt`, `misc/worldmap_v2.txt`,
  `setup/actions_v2.txt`, `setup/boss_pool_v2.txt`. The build extracted them into the shared
  `assets/` (new files only; nothing deleted). An older text copied over a `_v2` file still
  works: `codeclabels.py` translates `<table>_XXXX`, `objN_list_XXXX`, `act_XXXX` through the two
  tables (the address in the label is the original one) and reports the new name as the codec
  text label, so `modbuild.codec_label_corr` matches old and new texts. Tested: the same edit
  (one list one byte longer, a later one one byte shorter, in record 0) in a fresh `_v2` tree and
  in an old-form tree gives MOD BUILD OK with the same SHA-1 (93eef2ab...) and identical
  generated source; `Mantis_IdleList02..05` move one byte (`actions_a.bin, $21` instead of `$20`).

## Per group: how the names were derived

Every reference to each label was collected from the generated source
(`build/codecnames/refs.py`: immediates with their routine, `.addr` words with their table,
`lda f:ScriptedObj_ConstPool+N` reads with their routine, `build/codecnames/poolreads.txt`).

**Shop messages (8)**, `ShopMsg_*`: the module_c_1 routine that loads each address (`ldx #`)
before `Shop_ShowMessage`: `Shop_RefuseNoGold` -> `ShopMsg_NoGold`, `Shop_RefuseNoRoom` ->
`ShopMsg_NoRoom`, `Shop_Sell` -> `ShopMsg_Sell`, `Shop_Forge` -> `ShopMsg_Forge`,
`Shop_RefuseForgeNoGold` / `NoOrb` / `Maxed` -> `ShopMsg_ForgeNoGold` / `ForgeNoOrb` /
`ForgeMaxed`, `Shop_AskConfirm` -> `ShopMsg_Confirm`.

**Menu tile lists (8) and widget lists (9)**: `Menu_LayoutRecords` (record index = `menuState`,
`MENU_STATE_*` in ui_1/consts.txt): `Menu_<State>Tiles` / `Menu_<State>Widgets` by the first
record naming them (`Menu_SaveWidgets` also serves state 2).

**Menu tile blocks (7)**: the widget handler that loads each (`ldy #`):
`Menu_WeaponLevelsBlock`, `Menu_MagicLevelsBlock`, `Menu_OptionPictureBlock`,
`Menu_ControllerBlock`, `Menu_ControllerModeBlock` (the alternative when the character's
controller has `controllerConfig` bits 0-1 set), `Menu_AttrBlock` (`Menu_WidgetBlockWithAttr`),
`Menu_SliderTrackBlock`.

**Flammie and overhead frames (47 + 47)**, systematic by index: entry e of
`WorldMap_FlammieFramePtrs` / `WorldMap_OverheadFramePtrs` names `WorldMap_<View>Part<e/4><Pose>`;
the part drawers read the table at `+8 * part` indexed by `flammiePose` (0 straight, 2 turning
left, 4 turning right, 6 backwards; engine_1 ram note), so e = part * 4 + pose. Word j of a frame
list is `...FrameJ` (part 1/2 lists switch every 8 frames, part 5 lists go through
`WorldMap_*Part5Frames`).

**Boss action lists (385)**: owner = the boss whose block holds the list; role from the first
routine that hands it to `ScriptedObj_PickList`: idle routine -> `<Boss>_IdleListNN`, decide
routine -> `<Boss>_AttackListNN`, `Aegagropilon_WalkLists` -> `Aegagropilon_WalkListNN`.
**336 are systematic owner + role + number** (NN in ROM order per owner and role; most are entries
of pool tables indexed by `targetDir`, mode or a random number, so the index is what tells them
apart). 10 have specific names from their reader's header: `Kilroy_HitListHalfHp`,
`KettleKin_HitListHalfHp`, `SpikeyTiger_HitList` (record 12 has `hitList` 0, this is its only hit
list), `BitingLizard_HitListMode1/2` (pool `+$2A2[mode]`), `DarkLich_HitListMode1`,
`Dragon_TurnList` (`Dragon_TestTurn`), `GreatViper_HitListDir1/2/3` (`GreatViper_HitLists`
C2:76DB by `targetDir`: `$ED27, $ED2B, $ED29`). **39 are `Unused_<Boss>_ListNN`** (systematic):
no immediate, no pool or table word, no raw `$XXXX` word in any object/data source file, no read
in the merged emulator coverage (the coverage read of C2:ED27 is what led to the GreatViper table;
it was the only "unreferenced" list with a coverage read). 25 of them are Kettle Kin one-action
lists (its block has a list per action), 8 Kilroy, 3 Dark Lich, 1 each Mantis, Gigas, Dragon
(`C2:F026`, the start of the list area, runs `0, 0` into the next list), and none for Great Viper
after the table was found. `BitingLizard_IdleList11` is reached only from
`Unused_BitingLizard_IdleListByDir`.

**Shared script tails (36)**, systematic: `<Boss>_ActionTailNN`, NN = the lowest action number
whose script `goto`s there (no action-table entry reaches them).

## Type-number labels renamed by monster

Rule: a label named after the lowest object type using a table/pool gets that type's monster name
when the type is below `$80` and its name string ($8CF + type) is unique and has letters
(`Mantis Ant` -> `MantisAnt`, `Doom's Wall` -> `DoomsWall`, `LA Funk` -> `LAFunk`).

| Family | before | renamed | kept by number |
|---|---|---|---|
| `AnimTable_Type*` (anim) | 76 | 22 | 54 |
| `AttackTable_Type*` (anim) | 43 | 42 | 1 (`TypeE0`) |
| `FrameList_Type*` (anim) | 43 | 41 | 2 (`TypeEA`, `TypeF9`) |
| `Gfx_ObjTiles_Type*` (gfx manifest) | 123 | 46 | 77 |

Kept: type `$54` (name `?`), the three `Mech Rider` types `$60/$64/$72` (same name; none was the
lowest type of a renamed table anyway) and all types `$80-$FF` (characters `$80-$82`, NPCs and
objects: no name table). No other codec label family is named by type number.

## Renames and stale references

`build/codecnames/renames.tsv`: 1,247 lines (old -> new): the 547 automatic names
(`data_C2D0A2` -> `Mantis_IdleList03`), the old codec text labels of the same items (547,
`obj0_list_D0A2`, `Menu_TileBlocks_76E3`, for docs that quote them), 105 anim and 47 gfx labels
(46 pools + `Unused_Sprites16x16`, which the relocation branch renamed to `RingMenu_FrameTiles`
too; main's asset path `ui/ring_menu_frame_tiles_D2C680` is the one in the tree).

Reusable script: `python tools/formats/apply_label_renames.py MAP PATH... [--check] [--exclude GLOB]`
(whole identifiers only, each file re-read right before writing, line ends kept).

Applied: 75 references in db/modules/{module_c_1,module_c_2,object_2,object_3,ui_1}/comments.txt,
docs/formats/README.md and graphics.md; object_4, engine_1, engine_2 (after the coordinator's go)
had none left, nor engine_3-engine_5 after hdr-h merged (main e828a18). The `operands.auto.txt` files already carried the new names (reloc output
regenerated in the shared tree). `--check` over all of db/, docs/formats and docs/modules:
**0 stale references**, including db/modules/engine_3-engine_7 (nothing left for the coordinator
to apply there as of this hand-off; re-run `--check` after hdr-h / hdr-i finish).

Outside my lane, left: `docs/modding.md` quotes `Menu_TileLists_74F2` and
`Menu_TileBlocks_77D1` (3 places, now `Menu_FileSelectTiles` / `Menu_SliderTrackBlock`) and the
file names `misc/ring_messages.txt` / `misc/menus.txt` (now `_v2`); docs/database.md's example
automatic name `data_D9FE2D` is now named `ShopMsg_NoGold` (an example only); docs/handoff files
are historical and were not touched.

## Found while reading

- **`--mod` builds with an edited misc or setup text crashed** (`ImportError: cannot import name
  'parts' from 'setup'`): tools/build.py imports tools/setup.py as `setup`, and
  `codeclabels.py`'s providers then found it instead of the codec package. Fixed in
  codeclabels.py (`_with_codec_packages` swaps the module in only while a provider runs). gen2's
  mod test had used an anim edit, which does not import `setup`.
- `GreatViper_HitLists` (C2:76DB, object_3) is typed `words` (data.txt says "bank C2"); its
  header comment says "action-list addresses (bank DC)" - they are bank C2 lists. Typing it as
  `ptr16` bank C2 would print `GreatViper_HitListDir1...` and let the lists move (object_3
  owner).
- Growing a setup list in a `--mod` tree fails with "pointer field ... lies in the edited part"
  for every routine word up to the range end (the range is fixed-size and full of pointer
  fields); a same-size edit works. A modbuild limitation, not a codec one.
- db/assets/setup.txt says `label=SetupPal_Rows` for C2:F19C while `setup/cli.py manifest`
  prints `Setup_PaletteRowData` (= the object_4 module label, which wins). Pre-existing; I left
  the manifest as it is.
- The pool tables of `ScriptedObj_ConstPool` (DC:E000) carry no labels; the code reads them as
  `ScriptedObj_ConstPool+N`. Labelling them (about 95 list tables, by reader) would be the next
  step for readability; not done.
