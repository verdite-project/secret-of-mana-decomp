# Hand-off: tail (last RAM placeholders and leftover items)

Agent `tail`, 2026-12-20, on main 2083de5 (after PR #68), uncommitted. Database only: no tools/,
src/, db/assets/ or generated files edited by hand (`db/modules/text/context.auto.txt` was
rewritten by `reloc.py`). Builds in `build/tail/`.

## Verification

- `python tools/dis/trace.py`: code map unchanged (exit 1 only for the usual heuristic-seed warnings).
- `python tools/dis/reloc.py`: changed `text/context.auto.txt` only.
- `python tools/build.py --build-dir build/tail/full --strict-assets`: MATCH, 377 codec ranges, 0 fell back.
- `python tools/lint.py`: 0 errors, 0 warnings; 14,013 of 14,013 labels named; 1,738 RAM symbols.
- `--shift rotate`: SHIFTED BUILD OK. `--mod`: MOD BUILD OK, identical to baserom.sfc.
- `ram_7E…`/`ram_7F…` in the generated source: **21 before, 0 after** (and 0 in `ram.inc`).

## 1. Last RAM placeholders: done

| Address | Name | Evidence |
|---|---|---|
| 7F:001E, 0020, 0022, 0024 (2 each) | `viewArgHighUnread`, `viewArgLowUnread`, `viewArgYUnread`, `viewArgXUnread` (scope=boot) | only View_Init writes them (A's bytes sign-extended, Y, X); no other reference in the program |
| 7F:0026, 7F:0034 (1 each) | `viewClearedByte`, `viewClearedByte2` | 8-bit `stz` in View_Init only |
| TilemapRecord +$04/+$06 (`7F:0004/6` placeholders came from the `X=TilemapRecord` context) | fields `clearedWord`, `clearedWord2` | Tmap_Alloc writes 0; no Tmap_* routine reads them |
| Actor +$14E | field `aiClearedByte` | Ai_Start / Ai_Restart `sta` 0 (8-bit, with aiCallDepth); no reader |
| 7E:1830 (2) | `ringOpenClearedWord` | 16-bit `stz` in RingMenu_OpenScreen; nothing in the ring menu reads it (shadowWindowLines keeps the world-map scope) |
| 7E:8422 | `fxSpriteClearedByte` | cleared by Fx_InitSprites; the boot copy of this sprite code has sprOrderDirty there, the Fx copy has no routine that sets or reads it |
| 7E:A158 | `tileColumnHigh` | cleared by NameEntry_Init; NameEntry_PutPickedChar and the choice highlight read `tileColumn` as a word |
| 7E:A1CD | `nameLengthHigh` | cleared by NameEntry_StoreName so its loop can `dec nameLength` as a word |
| 7E:A221 | `menuCharacterControllerHigh` | cleared by Menu_FindCharacterController; ControllerEdit_* read menuCharacterController with a 16-bit `ldx` |
| 7E:CC70 | `newGameClearedByte` | inside the saved block CC00-CC7F; cleared by NewGame_InitState, no other static reference |

Note for the tools owner: `show.py <RAM address>` lists the boot program's code instead of the RAM
references for game-RAM addresses inside 7E:8000-D6D3 (7E:8422, A1CD, A221, CC70 ...); `show.py
<name>` works.

## 2. Names reported as wrong or misleading

- `mxLevelCap`: **name kept, note fixed.** In Spell_GainMagicExp a level *below* the value gains
  experience (`cmp / bcc`), so the old note ("highest level that still gains") was off by one, and the
  value is the byte eventFlags+252 with 8 raised to 9. Stats_ClassifyActor gives the same byte to the
  characters as damageBonus: one progress value read two ways; the local copy at 7E:03A6 is the cap
  only inside Spell_GainMagicExp, so the name is true there. eventFlags+252 itself stays unnamed (its
  game meaning is not proven).
- `aiGridCell`: **rejected.** The value is the action-grid cell (ActionGrid_Apply stores
  `ActionGrid_CellIndex[cell]`, an identity table 0-15); Stats_LoadCharacterLevel indexes it with the
  character slot and uses the cell to index Stats_AllyAttributeBonus. The header of
  Stats_LoadCharacterLevel said `[aiGridCell + statsSlot]`: corrected to `[aiGridCell[statsSlot]]`;
  the note says how it is indexed.
- `RingMenu_CastSpell`: **done.** Routine-local `castMpLeftUnread` (7E:185B: A from
  RingMenu_CheckSpellCost = mp - menuSpellCost) and `castMpFieldUnread` (7E:182C: X = the caster's
  mp field offset); neither is read on the spell path.
- Generic `uiTemp`/`uiTemp2`/`uiTemp3`/`uiScratch`/`uiOrBits`: counted **174 operand uses in 75
  routines** (text and both menu banks C0/C7, not ~30): **0 left.** Each use got a routine-local
  `in=` name from what the code puts there: `mulPartial` (global: n*2 added to a further shifted n,
  16 routines), `renderRowsLeft`, `savedSlotOffset`, `saveChecksum`, `checksumBytesLeft`,
  `charFieldOffset`, `charRecordOffset`, `levelsIconListPtr`, `levelsIconTile`, `barVramAddr`,
  `barRowPattern`, `barTileOffset`, `oamEntryXY`, `namesDiffer`, `itemPaletteBits`,
  `packedHighNibble`, `swapMaskBits`, `mapRowsLeft`, `mapRowWidth`, `mapCellsLeft`,
  `locationIdHigh`, `tileColumnsLeft`, `buttonListIndex`, `keptTileAttr`, `cellBehaviourBits`,
  `tilemapRowPos`, `cursorRowOffset`, `previewTilesLeft`, `colourComponentsLeft`, `savedMenuCursor`,
  `listTextPos`, `attrRowsLeft` (db/modules/menu/ram.txt), `borderTileIndex`, `glyphRowsPartial`
  (text), and Print_OutlineGlyphs joined `textBufferPos` (it clears it). Headers that cited the
  generic names were updated. Also `uiTemp4`/`uiTemp6` in ControllerEdit_FindConfig →
  `configTriesLeft`, `swapMaskIndex`. Still generic: `uiTemp4` in ControllerEdit_RedrawOption (one
  `stz`, its reader not traced).
- `jabberNeckHistory`: **done.** Size $300 with the note: $100 bytes per head at + $200 * headIndex,
  head 0 = F500-F5FF (upper half of actor slot 10), head 1 = F700-F7FF (upper half of slot 11),
  F600-F6FF not touched; the iris effect's irisRowHalfWidths / irisCircleTable use the same RAM in
  another scene (scope=iris, no conflict in the source).
- `Tropicallo_RaisePieces` → **`Tropicallo_LowerPieces`.** It adds 2 / 1 to the offsetY bytes of
  pieces 4 and 3 (piece list: count byte, then 4-byte pieces x, y, tile word; offsetY of piece n at
  2 + 4n = +18 / +14) until piece 4's y is $D8 or more: screen y grows downward, so the pieces move
  down; the header already said so. Renamed with apply_label_renames (map
  build/tail/renames.tsv) over db/ and docs/ except docs/handoff/: only the label line referred to it.

## 3. Operands

- `ldx #$19FD` (C0:73DD, RingMenu_SelectSetting) → `menuController` (operand override).
- C0:1E8C `jsl` → **`jsl MENU_LEAVE_HOOK`**, a constant `$C7D000` in db/modules/menu/consts.txt with
  the reason; Menu_RunScreen's header says it is a fixed address, not a label (C7:D000 is sprite frame
  data inside SetupFrames_C7 in this build). A constant keeps the bytes in shifted builds; the rotate
  build's static check is OK with it (the old `SetupFrames_C7+2827` would have followed the data).
  The `skipcall C7:D000` in db/seeds.txt stays.
- C0:0155 `lda a:$1D12` → `dialogueRequestLog`: context `C0:012C-C0:0165 DB=$7E` (text
  context.txt). Dialogue_Update is reached only from Dialogue_RunFrame (C2:C79A, DB=$7E by the field
  hand context) through Stub_Dialogue_Update / Jump_Dialogue_Update, and nothing before C0:0165
  changes DB. Dialogue_UpdateSingleLine (C0:0113-012C) keeps DB=?.
- SRAM: no RAM symbols in bank $30, but the SRAM constants and `SaveSlot` cover it: C0:2E8E and
  C0:2EAF → `SRAM_LAST_SLOT` (the slot number the other save code reads there), C0:2A1A →
  `SRAM_SLOTS+SaveSlot::packedFlags+$48` (flags $90-$97). Headers updated.
- `jsr $0B00`: already `jsr .loword(rowUnpackerRam)` (nothing to do).
- C1:E640/E650/E660 fixed-slot overrides: **kept.** `framePieces` has `view=frame`; per
  docs/database.md a fixed-slot operand into a view field needs an override, so they cannot go
  without a generator change.
- hdr-i's overrides for `flatLowerHalf`, `globeViewX`, `globeViewY` (C2:A8CA-A905): **removed**;
  FlatMap_GetMarkerPosition added to the three names' `in=` lists; the source prints the same names.

## 4. Struct fields

- Actor `slotState` is now 2 bytes (read as a byte, often written as a word with high byte 0;
  nothing reads +$01). No raw `$0001,x` on an actor was printed anywhere.
- Actor +$46: field `initClearedByte` (only written 0: Setup_InitMainObject, Brambler_Start,
  WallFaceEye_StartLeft/Right, Actor_ClearMotionState). No raw `a:$0046,x` prints now.
- `a:$0092,x = $3000` in Setup_InitMainObject, Brambler_Start, WallFaceEye_StartLeft/Right →
  `Actor::framePieces+2` (operand overrides; the effect pieces and digits take their priority bits
  from it). The three single-instruction `X=…|ptr` contexts at those stores in bosses/context.txt
  were removed (they changed nothing any more).
- Out-of-order fields from the first audit: already fixed before this pass (`SprObject::order` is
  in order; `DeferNode::freeLink` and `PpuWriteNode::freeLink` carry `view=freeList`).
- Actor $3C-$3F (Entity_TrySpawn copies entity record bytes 12-15 there): `spawnPlacement`
  (bits 0-2 priority select, bit 3 layer, bits 6-7 facing), `spawnTypeId` (type for
  Stub_Stats_InitActor / Ai_StartFar; AI clone/transform write the new type there; bit 7 tested by the
  talk scan), `objectEvent` (word: bits 0-11 event run by Event_TriggerFar, bits 12-14 contact kind,
  bit 15 pushable). `actors+60..63` no longer print; field/party headers updated. Actor $3A/$3B
  ("push direction in actors+58/59") are still raw offsets: not looked at.

## 5. Whole-tree name hygiene

- `…PartN`: 14 remain (the `Gfx_MapTiles4bppPart2-8` names were already gone):
  `WorldMap_DrawFlammiePart0-5`, `WorldMap_DrawOverheadPart0-5` (+ `…Part5Frames` data) and the codec
  labels `AegagropilonPart_AnimByActionPart0/1`. **Kept**: each Flammie/overhead routine draws sprite
  block n of the six blocks indexed by flammieAnim / flammieOffset (the header of
  WorldMap_DrawFlammie says so). What each block shows (head, wings, ...) is not in the code and was
  not looked at in graphics; the Aegagropilon ones are indices of the boss's two part objects and live
  in the setup codec (tools/formats).
- Asset label style: `ScriptedObj_Data_b` (C2:D451) and `Pieces_Caster_b` (D0:C68F). Fix for the
  tools owner: rename in tools/formats/setup/actions.py:213 and tools/formats/anim/pieces.py:52 and
  the matching `label=` in db/assets/setup.txt and db/assets/anim.txt (e.g. `ScriptedObj_DataB`,
  `Pieces_CasterB`), then the comments in db/modules/object/comments.txt that cite
  `ScriptedObj_Data_b+$689/+$695`.
- `…Temp`/`…Scratch` outside the ui code: done for `clTemp` (`levelRowStride`, `wantedCharBit`,
  `allyBonusBits`, ranges of Stats_LoadCharacterLevel) and `soundTemp` (`songMulPartial` in
  Sound_PlaySong). **Not done**: `setupScratch` (778 uses), `setupTemp` (100), `ringTemp` (78),
  `bossTemp` (74), `boxScratch` (32), `apTemp` (4, two meanings, already in its note).

## 6. $B4-$BA routine fields (static)

Proven symbolic. The readers are BossObject::initRoutine / idleRoutine / decideRoutine /
hitRoutine in ScriptedObj_* (setupCurObject of an object with handler ScriptedObj_Update). Every
store into $B4-$BB in the source (script build/tail/br2.py over the generated source) was
classified: the only one on a ScriptedObj_Update object is SetupObj_SpawnFromRecord, which copies
record words 2-5 of `ScriptedObj_Records`. All other stores are on objects with other handlers
(parts, Brambler, Gigas orbs, Great Viper segments, Tropicallo, shots, SetupChild_Update children of
ObjAnim_SpawnChild, KilroyTop) where params are plain numbers; ObjAnim_SetParam (`param`) is used by
no sprite script. Of the 15 records' 60 routine words (build/tail/chkrec.py, ROM + every
data.auto.txt/data.txt pointer field), all 52 non-zero words are ptr16 fields from the setup codec
feed; the 8 zero words (hitRoutine = none) stay numbers. `ScriptedObj_Records` itself is a codec
range with its own label feed.

## Files changed

db/boot/ram.txt, db/global/{ram,structs}.txt, db/modules/boot/structs.txt,
db/modules/bosses/{context,labels,operands,ram}.txt, db/modules/combat/{comments,ram}.txt,
db/modules/field/comments.txt, db/modules/fx/ram.txt, db/modules/magic/ram.txt,
db/modules/menu/{comments,consts,operands,ram}.txt, db/modules/object/operands.txt,
db/modules/party/comments.txt, db/modules/ringmenu/{comments,operands,ram}.txt,
db/modules/sound/ram.txt, db/modules/text/{comments,context,ram}.txt (+ context.auto.txt by reloc),
db/modules/worldmap/{operands,ram}.txt, docs/handoff/tail.md.
