# Hand-off: agent sweep (leftovers of the earlier hand-offs)

Brief: go through the "for other owners / proposed / not applied / not done" items of
`docs/handoff/*.md` and fix the ones the code proves. Private work list and scripts:
`build/sweep/` (`leftovers.txt`, `stale.py`, `mx2.py`, `mx_detail.txt`).

Checks at hand-back: `python tools/dis/trace.py` (code map unchanged), `python tools/dis/reloc.py`
(changed: nothing), `python tools/build.py --build-dir build/sweep/full --strict-assets` **MATCH**
(377 codec ranges, 0 fell back), `python tools/lint.py` **0 error(s), 0 warning(s)**
(12,042 labels named of 12,061; 1,463 RAM symbols, was 1,456).

## 1. Automatic labels: partly done (20 → 19 now, 1 after two lines in data6's files)

- **D0:BB0C (13 `data_DBxxxx` + 5 `loc_DBF9xx`).** The reader is `Setup_UnpackSetListToRam`
  (C2:2476): `lda f:D0:BB0C,x` with X = 2 * block index from the lists at D0:BADF. Every index in
  those lists is 0-$0B, so the table has **12 entries (D0:BB0C-BB24)**; D0:BB24 starts the next
  table (palette addresses in bank C2, `Setup_LoadPaletteRow` C2:26C7). reloc's `_table` runs on
  past BB24 because nothing stops it (the targets are in another bank, and there is no label at
  BB24). A `data.txt` line cannot fix it (the range is a setup codec range: a typed range there
  makes the manifest line fall back), and no seed shortens a pointer table. **What fixes it**: a
  label at D0:BB24. Tested with a copy of the db (`SOM_DB`): the line
  `D0:BB24 table   SetupGfx_PaletteAddrs` in `db/modules/data/labels.txt` makes reloc write
  `D0:BB0C +$18 ptr16 bank=DB`, and all 18 labels disappear (build MATCH, lint clean). That file
  belongs to data6, so it is **not applied**; data6 may instead put the label into the setup
  manifest. Rerun `reloc.py` afterwards.
- **`data_C80602`: not in a codec range** (misc ranges end at C8:04B7 and start again at C8:0682).
  The label exists because `TileAnim2_Setup` (C1:B199) reads `C8:0602` directly and C8:0600 is an
  untyped range with only pointer fields. An operand override does not remove it (tested). What
  does (tested, MATCH, lint clean, 12,042 of 12,043 named): `C8:0600 +$82 ptr16 bank=C8` in
  `db/modules/data/data.txt`. Left to data6 as the brief says, because data6 is reworking the
  misc ranges next to it.
- **`data_D9FD12`: named `RingMenu_DisableRuleMasks`** (module_c_2). The tracer's jump table at
  D9:FD10-FD12 (`jmp (D9:FD10,x)`, stride 2, one entry) cuts the 4-byte records, so FD12 is a range
  start and a reference to it always gets a label; `RingMenu_DisableByStatus` reads the column
  there with X = ring * 4. Override `D9:FD54 RingMenu_DisableRules+2` removed (the label says it).

## 2. M/X differences: classified; documented, not fixable with the database

`python tools/emu/coverage.py report --out build/sweep/cov` (offline; note: one run without
`--out` rewrote `build/emu/coverage/dbreport.txt`, `dbfindings.tsv`, `entries.tsv` against the same
database, same sizes). 1,556 instructions in 463 routines:

| | instructions | routines |
|---|---|---|
| observed set includes the database state (entered in several widths) | 1,225 | 365 |
| database state never observed ("never-seen") | 331 | 98 |
| of all: the instruction depends on the differing flag (A op with M, index op / indexed mode with X) | **22** | **11** |
| of all: the flag does not change what the instruction does (only the margin / `.a`/`.i` state) | 1,534 | 452 |

The 22 that matter: 11 where the database state is also observed, 11 never-seen. Reading the
code, 18 of the 22 are in routines really entered in several widths (including Menu_Nmi and
RingMenu_Discard, whose other width the runs did not hit) and 4 are database states that are
simply wrong (Dialogue_BindWindowObjectFar 2, Object_SortDrawLists 2). Header lines `M/X: ...` added to the 11 routines: `Menu_Nmi` (NMI, interrupted widths),
`Menu_DrawFrameMiddle` (@rightEdge 8- or 16-bit), `RingMenu_Discard` (@removeEntry),
`RingMenu_PlaySound`, `RingMenu_SoundRefuse/Confirm/SwitchRing` (caller widths),
`RingMenu_UpdateHelpText`, `RingMenu_SetNameCode` (@storeIndex), and the two wrong ones:
`Dialogue_BindWindowObjectFar` (entered 16/16 only; heuristic seed says 8/8) and
`Object_SortDrawLists` (@active C0:E903 is 8-bit; the listing follows an impossible fall-through).

**Why nothing was fixed in the code map**: the generator decodes widths linearly from each
`code.txt` range start, and a hand seed does not split a range or override an earlier state.
Tested in a db copy: `seed 00:E903 m8 x16 t1 entry` (engine_3) and `seed 00:009F m16 x16 t1`
(ui_1) both leave the code map unchanged. Fixing these needs a tools change (a way to force a
width at an address, or to drop one edge). The 320 agnostic never-seen instructions are mostly
the return state the tracer assumes after a call whose real exit width fails its plausibility
check (example: after `RingMenu_GetInventoryEntry`, which returns 16/16).

## 3. Stale names: done

Checker `build/sweep/stale.py` (`--camel` adds lowerCamelCase tokens): every
`sub_/loc_/data_/ram_` token whose address now has a name, every `Subsystem_Name` and
`Struct::field` token, and camelCase tokens, in `db/**/comments.txt`, `note=` and `#` text of the
other hand-written db files, `docs/modules/*.md` and `docs/*.md` (database.md and naming-guide.md
left out: illustrative examples), checked against labels, asset labels, RAM, structs, fields,
views, scopes, constants, hardware names, SPC driver and asset-text identifiers.

**73 hits at HEAD → 32 now, 0 of them stale.** The 32 left: 13 `d$A6`-style tokens in module_b_1
comments (not names), 10 deliberate history notes ("was flipBits", "Was Map_RequestLoad", "called
Stats_InitMonster in tables.md", "was linkedSlot", `BossVars::mode` history), 3 pattern words
(`layerNOrigin`, `Map_AddTriggerTileLayerN`), 1 bit pattern (`vhoopppN`), 4 emulator-harness words
that are not database names. Fixed: the five named in the brief (sound/ram.txt `sub_C305DF`,
module_e_2 context `sub_C12787`, module_e_1 C1:003C, misc.md, object_2.md) and the rest
(`sub_7EA009`, `data_C2AD7A`, `sub_C1FAAF`, `sub_C1F2AC`, `ram_7E0295`, 3x `sub_C2051C`,
`sub_C20F83`, `data_DCF800`, `sub_C0B4FE`, `sub_C2019E`, `Stub_Stats_InitMonster`,
`Joy_ReadPadsFar`, `RingMenu_RingOffsets` x2, `RingMenu_SpellGroups`,
`ScriptedObj_IsActionDone`, `Object_Allocate`, `Map_RequestLoad` in emulator-harness.md,
`paletteBuffer` x6 (bgPaletteShadow / spritePaletteShadow), `actorHead`, `displaySetting`,
`animList`, `chargeProduct`, `actionState`, `aiMode`, `cameraX/Y drawnX/Y`).

## 4. ui_2 context lines from ctx-c: done

`C7:51CD-C7:51D6 X=offset` (widened from 51CD-51D0: the loop clears actors 0-2's stats blocks with
three stores, now `actors+$180/$380/$580,x`), `C7:66A3-C7:66AD X=offset`,
`C7:67BF-C7:67C2 Y=offset`, `C7:67CF-C7:67D2 Y=offset`; the five `.loword(actors)+$180` overrides
they replace were removed.

## 5. Renames

Applied (everywhere: labels, comments, notes, docs):

| old | new | evidence |
|---|---|---|
| `goldWork` (7E:03D0) | `numberWork` | also the exp sum of `Stats_AwardPartyExp` (clamped by Gold_ClampWork) and the number of BattleMsg_PutNumber16 |
| (7E:03D0 in Spell_GetMagicLevel) | `mxLevelPair` (scope magicExp) | magicLevels byte, shifted by 4 for one spirit |
| `nameEntryCursor` (7E:A159) | `menuSpriteX` | x of every Menu_PutSprite* helper, pairs with menuSpriteY |
| `viewBuffer` (7F:0032) | `viewBufferPtr` (7F:0030) | View_Init stores the Mem_Alloc result at 7F:0030; nothing uses 7F:0032 |
| `Party_SetEntryDirection` | `Party_SetEntryWalkSpeeds` | sets xSpeed/ySpeed of the three characters per walk-in mode |
| `Spr_SetGroupOrder` | `Spr_SetGroupKind` | stores to SprGroup::kind and SprObject::kind (+$0B), not the order (+$09) |
| `SetupObject::linkedSlot` | `SetupObject::targetSlot` | same byte and use as BossObject::targetSlot (ObjAnim_SetLinkedReaction acts on it, bosses set it to the nearest character) |
| uiLoopCount3 / uiTemp5 / uiTemp6 in save list and naming code | `savedCharIndex`, `pickedCharTopTile`, `pickedCharBottomTile` (`in=`) | one meaning in those routines |

Rejected / not done: `swTileFlags` (doubles as the collapse flag; both uses are in its note, no
better single name); `BossObject::currentAction` vs Tropicallo $7A (not reread); the other generic
`uiTemp`, `uiTemp2-4`, `uiScratch`, `uiOrBits` (57 + 49 + ~30 routines, too many meanings per
name for this pass); object tile pools by monster (gfx codec `ranges.txt`, data6's lane, needs
the pictures); the engine_7 x/y local swap of Actor_BuildSwingArc (ctx3-a) and
`C2:0DB2 $0E69` (object_1) were not checked.

## 6. Code-map leftovers (report only)

- C1:00E9 old copy of `Ai_GetCounter1`: **still open** (`module_e_1/code.txt` starts it at C1:00F0;
  C1:00E9-00EF is `.byte`).
- DC:FA8B-FA8E: **done** (code ends at DC:FA8B; FA8B-FA90 is data before `Fx_BurstData`).
- C0:7EDF-7FFF: **done** (`notcode C0:7EDF-C0:8000` in module_c_1 trace.txt).

## 7. Header comments corrected

View_Init (Y -> 7F:0022, clears 7F:0026, block address at 7F:0030), Spr_SetGroupKind,
Map_SetHeaderByte4 (was "keeps the door number"), Window_LoadPaletteColours (entries 2 and 10 are
fixed), Camera_RestoreSaved, the ui_1 window palette headers, plus the 11 M/X lines above.

## 8. RAM "not proven" (ctx3-a)

| RAM | result |
|---|---|
| 7E:0099 | not named. Only writer Map_LoadHeader (8 when byte 5 & $C0 = $40), no clear anywhere; A of RingMenu_Run / shops ends in ringTemp (RingMenu_SetPaletteBank: 0 selects the second icon palette set), Fx copies bit 3 to FxSpellEffect::flags but no reader of that bit was found. eol comment at C0:C4F1 |
| 7E:009E bit 4 | `lowFlightViewSwitch` (`in=WorldMap_UpdateAltitude`): set when a descent below $2B in the perspective view starts the switch to overhead; at $32 on the way up it re-queues R ($10) |
| 7E:011E / 011F | `prevMapHeaderByte4` / `mapHeaderByte4` (engine_7): Map_SetHeaderByte4 shifts the byte in; RingMenu_UseFieldItem tests bits 7/6 for items 7/6; $FF / $FE after file select / load |
| 7E:CB00 | not named: only the clear in Object_ClearAll ($40 bytes after entityTable) |
| 7E:0017 | not named: only `stz` in Map_LoadFrame (eol comment there) |
| Actor +$48 / +$4D | `groundEffect` / `lastGroundEffect` (global Actor): Actor_ApplyMove latches 7E:0004 into +$48 when it differs from +$4D; Actor_ApplyGroundEffects reads and clears +$48 |
| Actor +$01, +$46, +$85, +$8E, +$14E | not named: +$01 written 0/1/2 (Entity_TrySpawn, Effect_EndNumberPopup, Effect_FlagSetupObjectRestore), no reader found; +$46 only cleared; +$85 set $80 / cleared, read once in Ai_RunAndApplyAction (not reread); +$8E six users not read; +$14E no operand left |

## Changes needed in files I do not own

1. data6 / `db/modules/data/labels.txt` (or the setup manifest): `D0:BB24 table SetupGfx_PaletteAddrs`
   (removes 18 automatic labels), then `python tools/dis/reloc.py`.
2. data6 / `db/modules/data/data.txt`: `C8:0600 +$82 ptr16 bank=C8` (removes `data_C80602`).
3. tools/dis: a way to force M/X at an address (or drop a fall-through edge) for the 11 wrong
   never-seen states; see item 2.
4. Edited outside `db/modules`: `db/boot/ram.txt` (viewBufferPtr, sprOrderDirty note), the file
   that holds those boot RAM names.

Nothing committed or pushed.
