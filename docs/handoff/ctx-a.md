# ctx-a: operand names in engine_1 … engine_7

Goal: replace placeholder RAM names (`ram_7Exxxx` / `ram_7Fxxxx`) and wrong names in the source
generated for engine_1 … engine_7 with real names, using struct contexts, scoped RAM symbols and a
small number of overrides.

Checked: `python tools/build.py --build-dir build/ctx-a` prints **MATCH** and
`python tools/lint.py` ends with `lint: 0 error(s), 0 warning(s)`. `python tools/dis/reloc.py`
changed nothing. The engine_3 context block below was checked in a private copy of the
database: MATCH there too.

## Counts (`grep -o "ram_7[EF][0-9A-F]*"` over `src/engine/*.s`)

| module | before (uses / distinct) | now | now + the engine_3 block |
|---|---|---|---|
| engine_1 | 387 / 61 | 364 / 61 | 364 / 61 |
| engine_2 | 708 / 103 | 412 / 55 | 412 / 55 |
| engine_3 | 732 / 42 | 710 / 41 | 456 / 28 |
| engine_4 | 215 / 21 | 190 / 16 | 190 / 16 |
| engine_5 | 1209 / 64 | 547 / 20 | 547 / 20 |
| engine_6 | 446 / 46 | 316 / 35 | 316 / 35 |
| engine_7 | 714 / 72 | 504 / 44 | 504 / 44 |
| **total** | **4411 / 203** | **3043 / 123** | **2789 / 116** |

The table counts placeholders only. Besides these, about 600 indexed actor operands that used to
print as `actors+41`, `.loword(actors),x` and so on now print as `Actor::` fields (see the next
section). About 100 wrong names were also fixed (listed further down).

## 1. `actors of=Actor` and pruned overrides

`db/global/ram.txt`: I added `of=Actor` to the existing `actors` line. **This edits an existing
line, not an append.** It renames nothing, and it is the mechanism `docs/database.md` documents.
With it, every operand inside 7E:E000-F7FF prints as `actors[+$N]+Actor::field`. That has three
effects:

- **2188 generated overrides removed**, because the generator now produces exactly the same
  operand without them (checked per instruction with the generator itself):

  | module | removed |
  |---|---|
  | engine_1 | 7 |
  | engine_2 | 109 |
  | engine_3 | 402 |
  | engine_4 | 1035 |
  | engine_5 | 347 |
  | engine_6 | 153 |
  | engine_7 | 135 |

  Most of these were the `build/name-*/genops.py` lines. The operands.txt headers now say so.
  Hand-written `n*.sizeof(Actor)` spellings stay: they give the same value in different text.
- Operands that no override had covered (engine_6 had none) now get field names.
- The cost: `of=` also names operands where the index register is not a record base. I checked
  every newly named site in my modules (static scan of where X/Y came from) and fixed the wrong
  ones (next section). **Sites in other modules that look wrong now** are listed under "For other
  owners".

## 2. Wrong names fixed

- **Iris effect** (C2:C976-CEC1). Its tables borrow the RAM of actor slots 8-11, so they showed as
  `actors+$1400+Actor::colorCycle` and the like. I added `scope=iris` with these names:
  - `irisHdmaTable`, `irisWindowTable`, `irisWindowBuffer`, `irisRowHalfWidths`,
    `irisCircleTable`
  - `irisSparkles of=IrisSparkle`
  - direct page: `irisRadius`, `irisShrinking`, `irisCenterX`, `irisCenterY`
  - plus overrides for the immediates and the "table-2" reads.
- **Split screen** (C2:CEC1-CFB8). `scope=splitScreen` with `splitWindowHdma`,
  `splitBgModeHdma` and `splitWindowValues`, which were showing as `actors+$E00+...`.
- **Actor_StepSwingArc** C2:ACDA/ACE0: X = actor + $D0 + 4n. Overridden to `.loword(actors)` and
  `.loword(actors+2)`.
- **AttackAnim_GetTargetRange** C1:E541-E581: Y here is a field offset, not a record. In this
  routine $E800 is actor slot 4, so the `entityListCount` name there was wrong. Fixed with
  overrides.
- **Event_OpSetActorByte / Event_OpIfActorByte** C1:F047, C1:F218: X = actor + $100 + n. The
  operand is now the plain base.
- **Index register used as a pointer** (62 sites): `sta a:ram_7E0004,y` with Y holding an
  address now prints `a:$0004,y`. Sites: Effect_ClearStreamEntries, Effect_BuildNumberTiles,
  Dma_TileRowsTo8Channels, Sprite_CopyPiecesToBuffer, WeaponTrail_LoadTiles, WeaponTrail_Draw,
  Oam_AddPieces, Sprite_ParseFrame, Actor_BuildWeaponPieces, Actor_DecodeWeaponPieces.
- **Tile expanders**: `lda $0001,y` reads the source tile through Y with DB set to its bank, so it
  is not low RAM. It now prints `Tile3bpp::row0+1,y`.
- **Object_SortDrawLists**, in the engine_3 block below. D stays at the draw list through
  C0:E936-E9F3, so `tsShadow`, `hdmaenShadow`, `bg3ScrollX` and others were wrong there.
- **Comment fix**: the header comment of Tileset_UnpackMetatiles said "bits 6 / 7 of $1C". The
  code tests $1B; $1C holds the tileset number.

## 3. Structs declared (fields named from the code; gaps left out)

| struct | file | fields | used by |
|---|---|---|---|
| `Tile3bpp` ($18) | engine_5/structs.txt | row0-row7, 3 planes each | `Y=Tile3bpp` over C1:C5D1-C9F1 |
| `TileAnim2Record` ($10) | engine_5 | uploadPending, mode, framesAddr, frameOffset, vramAddr, delayCounter, delay, uploadSource, uploadVram | `tileAnim2Records` 7F:8200 |
| `TileAnim2WordUpload` ($10) | engine_5 | vram0-3, data0-3 | `tileAnim2WordUploads` 7F:8300 |
| `TileAnimEntry` (8) | engine_5 | kind, phase, framesAddr, vramAddr, frameOffset | `tileAnimEntries` 7F:8000 |
| `IrisSparkle` (8) | engine_7/structs.txt | radius, pulsePhase, pulseSpeed, angle, animCounter, oamTileAttr | `irisSparkles` |
| `DrawList` ($40) | engine_3/structs.txt | actors, sortKeys, entryBytes | `drawList` / `drawListUpper` (added `of=DrawList`), `D=DrawList` in the engine_3 block |

**Actor: no fields added.** The unnamed ranges that are used most are unions:

- $110-$13F: spell missiles, number pop-up, swing arc, piece morph
- $D0-$DA: swing-arc ring, number digits, piece morph

An overlapping field would turn `Actor` into a `.scope`. The name-i list ($0A, $1F, $29, $4E,
$47, $85) is already in the struct ($0A, $29) or still needs its own evidence pass.

## 4. RAM symbols added (scoped unless noted)

- **engine_2**
  - `scope=mapFrames`: pieceColumn, pieceRowAddr, pieceWidth, pieceRowsLeft, stampPlaceCount,
    pieceDataPtr, layer1OriginCol/Row, layer2OriginCol/Row.
  - Unscoped: `stampTable` 7F:FF00, `stampPlacements` 7F:FF20, `layer1TileProps` /
    `layer2TileProps` 7F:B800 / BC00, `layer1Metatiles` / `layer2Metatiles` 7F:C000 / C800,
    `layer1RowTiles` / `layer2RowTiles` 7F:D000 / D100, `layer1ColumnTiles` /
    `layer2ColumnTiles` 7F:D200 / D280.
  - `scope=worldMap`: flatMapBits012/345/67 (7F:D800-DAFF).
  - `scope=mapBuild`: buildCellPtr, buildColumn.
  - `scope=triggerTiles`: triggerRowPtr, triggerRowWidth, triggerRowsLeft, triggerCopyOffset.
  - `scope=mapHeader`: mapHeaderByte1, mapHeaderArg, mapHeaderPtr.
- **engine_5**
  - `scope=actorMove` (C1:B729-BFE0, plus engine_3 once the block is applied): moveLayerCells,
    moveTileProps, moveActor, moveX, moveY, moveCameraX/Y, moveFootprint, moveLayerFlags,
    moveDeflectedX/Y, moveSpeedX/Y.
  - `scope=tileExpand`: expandTileCount, expandPlaneMask.
  - `scope=tileAnim2`: tileAnimSrcFrame, tileAnimDstFrame, tileAnimRecordsLeft,
    tileAnimRecordIndex, tileAnimRecordOffset.
  - `scope=partyContact`: contactEvent, contactHalfWidth/Height, contactActor, contactObject,
    contactObjectBit, contactCharacterBit, boxAOffset/Size, boxBOffset/Size.
  - Unscoped: tileAnim2Records, tileAnim2WordUploads, tileAnimEntries.
- **engine_6**
  - `scope=animScript`: animScriptPtr, animCmdOperands, animFacingBit.
  - `scope=attackRange`: targetDistances.
- **engine_7**
  - The iris and split-screen names above.
  - `scope=tilesetUnpack`: tilesetCodeBits, tilesetPrevWord, tilesetStreamPtr,
    tilesetDestFirst/Second, tilesetWordsBeforeSplit.
  - `scope=selectCharacter`: otherCharactersFree.
  - Unscoped: `characterSwitchToggle` 7E:00BE (the world map has its own scoped name there).
- **engine_1**, `scope=joyRemap`: remapPadHigh, remapSwapMask.
- **engine_3** (take effect with the block): `scope=spriteFrame` spriteFramePtr, spriteActor.
- **db/global/ram.txt** (appended): `spritePaletteShift` 7E:0098. It is read by engine_2, 3, 5
  and 6 as a sprite-palette half selector. I found no writer in these modules, so the name rests
  on its five readers.

## 5. engine_3 context block (for the coordinator)

Apply it to db/modules/engine_3/context.txt **and delete the existing line
`C0:E911-C0:E933 D=?`**. The new `D=DrawList` line replaces it; if the old line stays, its
narrower range wins. The names it uses are already in engine_5/ram.txt, engine_6/ram.txt and
engine_3/{ram,structs,operands}.txt.

```
# Movement of one actor: Object_Move / Party_MoveCharacter load the actor's position, speeds,
# footprint, layer and the map pointers into $0A-$1F; Actor_ApplyGroundEffects,
# Actor_CheckTargetTile (-> C1:B93E collision, engine_5 scope actorMove), Party_LimitToScreen,
# Actor_ApplyMove and the Move_* screen-edge tests use them (scope actorMove, names in
# engine_5/ram.txt; ctx-a).
C0:D229-C0:DA6E scope=actorMove
# AnimScript_Run reads the script through [$00] like the command handlers C1:D48D-D8F3 (scope
# animScript, names in engine_6/ram.txt; ctx-a).
C0:F90B-C0:F9F1 scope=animScript
# Object_SortDrawLists keeps D at the draw list from the tcd at C0:E911 through the insert code at
# C0:E936-E9F3 (reached from the compare loop with D unchanged, back to @loc_C0E927); only the
# early exit restores it (pld at C0:E933). REPLACES the line "C0:E911-C0:E933 D=?" (ctx-a).
C0:E911-C0:E9F4 D=DrawList
# Actor animation and sprite building: Actor_UpdateAnimation / Actor_BuildWeaponPieces store the actor
# in $14 and the parsers read the frame data through [$10] (bank in $12 from frameBank); scope
# spriteFrame, names in engine_3/ram.txt (ctx-a).
C0:F1CF-C0:F8B3 scope=spriteFrame
C0:F9F1-C0:FB8F scope=spriteFrame
C0:FD07-C0:FD1F scope=spriteFrame
```

## 6. Tool limits hit

1. **An instruction has one scope; scopes do not stack, and a name lives in one scope only.**
   - A variable read by routines in different scopes can be named in one of them only. Example:
     the map header byte in $1C is named in `mapHeader`, but `ldx z:$1C` in TileAnim2_Setup
     (C1:B17E, scope tileAnim2) still prints `ram_7E001C`.
   - Per-routine temporaries inside a family scope (worldMap, eventVm, mapFrames, actorMove)
     cannot get names: `Map_TestTileShapeVertical` $02-$08 (inside actorMove), and every
     WorldMap_* temporary.
   - Wish: `scope=a,b`, or a narrower scope that falls back to the wider one.
2. **`of=Struct` names every operand inside the array, whatever the index holds.** Example:
   `sta $F500,x` (C2:CA28, X = a line counter) printed `actors+$1400+Actor::colorCycle,x`. It
   needed a scoped symbol and overrides. Same problem with byte-offset loops and the swing-arc
   ring at actor+$D0+4n.
3. **No "index register is a pointer" form.** `sta $0004,y` with Y = an address defaults to
   `ram_7E0004` (assumed bank-0 RAM). I needed 62 `$00NN` overrides. A context such as `Y=ptr`
   would print it raw.
4. **Overlapping fields** make a struct a `.scope`, so the Actor unions ($110-$13F, $D0-$DA)
   cannot get per-use names. Example: +$114 means swing-arc state in Actor_BuildSwingArc and
   missile state in Spell_SetupMissiles.
5. `X=` / `Y=Struct` only apply to operands smaller than the struct. Record access through a base
   address (`$E0xx,x`) needs `of=` on the RAM symbol instead (which brings back limit 2).

## 7. For other owners (not edited)

- **Wrong names that `of=Actor` now shows in other modules.** All of these were raw `actors+N`
  before.
  - object (ctx-b): C2:5A2A-5FA6 `actors+$1400+Actor::colorCycle,x/y`. This is 7E:F500, which
    the iris effect also uses as a table; probably a borrowed buffer, so it needs a scoped name.
  - ui (review-b): C7:6623, C7:6658, C7:666B `actors+Actor::typeId,x` with X = $50 / $58 / $48.
    X is a field offset there: $E180+$50 is weaponExp, $E180+$58 is magicExp.
  - Worth a look: C0:7777 (X from 7E:184F), C2:0EB1 / C2:0EE2. The other ~30 listed sites look
    right (X/Y loaded from actor variables).
- **`entityListCount` / `entityListPointer` (engine_3, 7E:E800 / E802) sit inside actor slot 4.**
  AttackAnim_GetTargetRange uses $E800 as slot 4's slotState. One of the two meanings depends on
  the mode; worth checking before anything else relies on those names. I did not rename them.
- The boot program's `picColourLookup` (7F:8000 $8000) was unscoped for a while and leaked into
  field code. Someone has since added `scope=boot`; that settles it.

## 8. What is left, and why

About 2,800 placeholders remain (with the block applied). Almost all are per-routine
temporaries at direct page $00-$1F that mean something different in each routine:

- **Inside an existing family scope.** These cannot get per-routine names (limit 1):
  - world map routines (most of engine_1's 364, and WorldMap_* in engine_2 and engine_7)
  - Map_TestTileShapeVertical/Horizontal (132)
  - Map_DecodePieceTokens $00/$02 (41)
  - event VM handlers
- **Outside any scope, not yet read closely.** Each would need its own scope and reading:
  Spell_SteerTowardTarget (50), Sprite_SetupPieceMorph (53), TileGfx_LoadRun (42),
  Palette_BuildBlendSteps (38), Party_TestObjectContact temporaries (54), Effect_* and
  Spell_* in engine_4, WeaponTrail_SteerToTarget, Palette_StepTint, and others. They average
  10-20 uses per routine, so the return per routine is falling.
- Actor_BuildWeaponPieces, Sprite_ParseFrame and Actor_DecodeWeaponPieces temporaries $00-$0D
  (about 150 uses): their meanings change inside these routines.
- Real variables still unnamed because one use does not show their meaning: 7E:0099 (set by
  Map_LoadHeader, read by the shop opcodes and Menu_CallAndApply), 7E:00E3 (`flightMode` in the
  world map; meaning in the field not proved), 7E:0FD8-0FFE (world map NMI), 7E:0118-0120,
  7E:00FA-00FE.
