# Hand-off: ctx4 (engine RAM placeholders), 2026-12-20

Goal: name the `ram_7Exxxx` placeholder operands left in src/engine (engine_1 … engine_7)
from the code. Build `build/ctx4/full` (--strict-assets) MATCH, `tools/lint.py` 0 errors,
`tools/dis/reloc.py` rerun (no change). Nothing committed.

## 1. Counts (uses / distinct placeholders, generated source of build/ctx4/full)

| module   | before    | after   |
|----------|-----------|---------|
| engine_1 | 46 / 17   | 2 / 2   |
| engine_2 | 133 / 32  | 8 / 8   |
| engine_3 | 126 / 17  | 4 / 3   |
| engine_4 | 68 / 7    | 0 / 0   |
| engine_5 | 30 / 9    | 2 / 2   |
| engine_6 | 142 / 22  | 9 / 5   |
| engine_7 | 79 / 25   | 6 / 6   |
| total    | 624 / 61  | 31 / 17 |

ctx3-a's table gave 48 for engine_1 and 81 for engine_7. A build of the tree as I found it
gives 46 and 79.

Outside the engine: 31 uses (boot 12, object 7, module_e 6, ui 4, module_c 2). I changed
none of them; see section 5.

## 2. What was added

- 162 new RAM lines in db/modules/engine_*/ram.txt. Nearly all are routine-local `in=` names;
  a few are buffers with sizes:
  - rowUnpackerRam 7E:0B00 $31
  - columnTileBuffer 7E:0B80 $80
  - worldTileRing 7F:0000 $10000
  - globeColourHdma 7E:1080 $30
  - globeRowScales 7E:1100 $100
  - globeColourValues 7E:1200 $30
  - flatRowBuffer 7F:E000 $2000
  - displayStateBlock 7E:0020 $10
  - savedDisplayState 7E:05F0 $10
  - worldPartyFramePieces 7E:E700 $C0 (4 piece records of 4 bytes per frame, $10 per character frame)
  - lowDirectPage 7E:0000 $CF
- 26 existing lines were edited, mostly by extending `in=` to the routine on the other side of
  a scratch argument.
- One new scope: `effectTiles` (engine_4 ram.txt: $00 expandDestOffset, $14 effectActor;
  expandTileCount now `scope=tileExpand,effectTiles`).
- 29 `scope=+name` context lines push an existing scope onto callers or callees that share
  their cells:
  - effectTiles: 15 ranges
  - mapHeader: 3
  - pieceDraw: 3
  - animScript: 3
  - worldMap: 2
  - spriteFrame: 1
  - mapFrames: 2
  - actorMove: 1 (Camera_ScrollWithParty)
- `D=$0B00` for C0:9A60-C0:9A91 (the row unpacker runs with D at its own code copy).
- `X=ptr` lines in engine_7 for indexed long operands.
- Operand overrides:
  - engine_1: C0:986A, C0:9A53
  - engine_6: C1:FCE3 `.loword(worldPartyFramePieces)`; C1:F4AA/F4AD/F4B0/F515/F518/F51B/F51E `tileGfxSource-1`

## 3. Existing names corrected

| old | new | evidence |
|---|---|---|
| flatRowsPerBlock (engine_2) | flatRowVramBase | Its only use is the subtraction that makes the VRAM row address in FlatMap_RenderBlockRow. FlatMap_RenderTopRows sets it to $1F0. It is not a row count. |
| matrixUnitTerm, size 1 | size 2 | 16-bit reads in WorldMap_SetRotationMatrix, WorldMap_CalcFlatScale and Globe_CalcMatrix |
| bg3ScrollX, size 1 | size 2 | Field_NmiSetScroll writes BG3HOFS twice, from $3E and then $3F (low byte, then high byte) |
| animFacingIndex, size 1 | size 2 | C0:F54E clears $04, and the index is added with a 16-bit adc |
| chargeLevel range | C0:B3BF-C0:B48B | the old end cut off the last uses |

## 4. Audit lines (docs/handoff/audit.md §7/§8, engine part)

Applied after checking against the code:

- Head comments:
  - Palette_StepTint: as given.
  - TileAnim_Update: as given.
  - Field_SelectNextCharacter: as given.
  - Entity_TrySpawn, Out line: reworded. "(X = actor)" was dropped because the set-up-object path returns carry set with no actor in X. The fall-through is from the C0:DF45 path.
  - Effect_AnimateOnTarget, addition: reworded. The event is `returnDoor | $800` (ora), triggered only when returnDoor is nonzero. The line also says which fields it clears.
  - Effect_RestoreTargetState: reworded. "X is scratch" was dropped because X is pushed and pulled around the stubs. The two stubs are named.
  - Actor_CopyFramePieces: reworded. The $7F7F padding goes into the actor's own framePieces before the copy. X comes back + $10. The names framePieceOffset and worldPartyFramePieces are used.
- All 6 raw-address citations were replaced: Map_Load ×7, Actor_CheckTargetTile, TileAnim_Setup, AnimScript_ExecCmd2Byte, Item_BeginUseEffect ×2, Layer_SetWaveFromTable.
- Operand C1:FCE3: applied as `.loword(worldPartyFramePieces)`, not `$E700`, because the buffer now has a name.
- RAM names:
  - Taken as given: vramClearWord, framePiecesLeft, objSpriteX, objSpritesLeft.
  - Widened:
    - vramClearWord: also C0:AD54-C0:ADE3.
    - framePieceOffset: also World_LoadPartySpriteTilesBody.
    - flagNibble: also Event_OpIncFlag and Event_OpSetFlag.
    - tileAnimEntryIndex: also TileAnim_AddEntry.
  - oamAttrBits: applied without Object_InitPaletteAndMonster, which has no $00 use.
  - Replaced:
    - tileAnimBytesLeft → tileAnimEntriesLeft (one byte per entry).
    - objSpriteMode → objectBearing. The cell is a word angle compared with flightHeading; bit 7 picks 4 sprites.

Rejected:

- labels C0:FC8C/FCB5/FCDE `Field_AnimateSlots3To5/6To8/9To11`. When mapEntityMode bit 7 is set the three routines animate slot 3, 4 and 5 alone, so the names would be wrong in that mode. Field_AnimateObjectsGroup1-3 stay. They match the three frame phases of Field_RunFrame, and other comments and docs cite them.
- mirrorPieceCount. Sprite_AddMirroredPieces gets the count from its caller Object_DrawMorphPieces in drawPieceCount; I pushed scope pieceDraw onto C2:AB54-C2:ABCA instead. Its "Out: $02 doubled" now says drawPieceCount.

§8 doubtful items, settled:

- 7E:E700 is worldPartyFramePieces.
- z:$14 in Actor_LoadEffectColorSet is effectActor (scope effectTiles, pushed onto each caller).
- 7E:000F is flatFadeEnable.
- Gfx_ExpandTilesForActor $00-$04 are expandDestOffset, expandActor and expandActorSlot.
- 7E:0300/0302 are setupSpawnX/Y (in=Entity_TrySpawn).
- 7E:1058 stays a placeholder (see below).

I also changed In:/Out: lines that cited cells I named:

- Actor_StartAttack and Actor_StartAttackFar: useAiTarget.
- Effect_StartNumberPopup: popupNumber.
- Actor_LoadEffectColorSet and its Far entry: effectActor.
- AnimScript_ExecCmdFar: animCmdOperands.
- Menu_CallAndApply: menuArgX/menuArgY.
- Sprite_AddMirroredPieces: drawPieceCount.

## 5. What remains, and why

Engine, 31 uses. In every case the cell is only written, or I found no reader:

| placeholder | where | known |
|---|---|---|
| 7E:0001 | WorldMap_Turn | `sty` of the turn step before WorldMap_ScrollSky; ScrollSky takes it in Y and never reads $01 |
| 7E:1058 ×3 | Screen_StartFlash, AnimScript_ExecCmd2Byte ($B5), Event_OpScreenEffect | brightness saved before the flash; Screen_UpdateEffects' flash path does not restore it; no reader in any module |
| 7E:0004, 7E:0006 | Globe_BuildRowTables | stz only |
| 7E:0012 | Globe_DrawMap | stz only |
| 7E:0057 | Field_RunMainLoop | stz only, no other use anywhere |
| 7E:0009 | IrisEffect_BuildWindowTable | stz after irisStepWhole ($08); the `ldy z:irisStepWhole` runs with 8-bit index, so $09 is not read |
| 7E:0000 | Event_OpIfTrigger | A stored on entry, never read |
| 7E:0010 | Field_TryTalk | the talking character's actor offset; no reader in the routine or in Character_StartSwing |
| 7E:0094 | Map_LoadHeader | header byte 6; no reader anywhere (in the field, $94 has no other name) |
| 7E:0099 ×5 | Map_LoadHeader, Menu_CallAndApply, Event_OpShopBuy/Sell/Forge | 8 when header byte 5 bits 6-7 = 1; passed in A to the ring menu or shop stubs; the stubs' use of it was not traced, so the meaning is unproven |
| 7E:0017 | Map_LoadFrame | cleared only |
| 7E:CB00 | Object_ClearAll | cleared only ($40 bytes) |
| 7E:0012 | Party_FollowLeader | `stx` of the leader actor; no reader in it or its callees (in actorMove, $12 is moveX) |
| 7E:0006 ×3 | Sprite_ParseFrame, Actor_BuildWeaponPieces, Sprite_SetupPieceMorph | piece count (header & $0F) stored; no reader |
| 7E:0004 | TileAnim2_Update | $7F stored as if it were the bank byte of tileAnimFramePtr, but that pointer is only used with (dp),y |
| 7E:0010 | World_BuildOam | stz only |
| 7E:001F ×2 | Screen_RestoreAfterMenu | saved and restored around Screen_ReloadState, because Map_ReloadTileGraphics writes $C8 there; what the cell holds was not traced |
| 7E:0024/0025 | Map_ApplyDisplaySettings | display-settings bytes 4-6 stored; no reader |
| 7E:0003/0004 | WorldMap_DrawRoamingSprite | stored; Oam_AddPieceList does not read them |

Outside the engine, 31 uses:

- boot, 12 (7F:0004-0034): not touched. Another agent (hdr-a) is editing db/boot.
- object, 7:
  - SetupObj_Draw and SetupObj_DrawSelfDrawn store oamHighBit and $80 in 7E:0281/0283; SetupObj_DrawPieces never reads them.
  - SetupObj_Allocate does `stz a:$0018` / `$001A` with no index (probably meant as SetupObject fields).
  - 7E:02C3: one use outside the setupObj scope.
- module_e, 6:
  - Ai_Start and Ai_Restart clear Actor $14E. It is not in struct Actor and has no reader.
  - Fx_InitSprites writes FxSpriteGroup $09/$0A ((16 - n) * 4, * 8). These need fields in db/modules/module_e_2/structs.txt, which I may not edit; no reader was found.
  - 7E:8422 is cleared in Fx_InitSprites (between fxNoOamHighWrites and fxPalettes).
  - 7E:0099 is read in Fx_BeginSpellEffect (& 8 → FxSpellEffect::flags). This is the same unproven cell as the engine's 7E:0099.
- ui, 4 (7E:A158, A1CD, A221, CC70): one stz each, no reader.
- module_c, 2:
  - 7E:1830 is cleared in RingMenu_OpenScreen.
  - 7E:1810 is cleared in RingMenu_SaveIconPalettes; RingMenu_GetPaletteShadow does not read it (audit §8: still open).

## 6. Tool notes

- On this machine `python` is a batch wrapper that breaks arguments containing `|` or newlines. Put such text in files.
- Overlapping RAM symbols are accepted. 7E:E700 inside `actors` lints clean, but the absolute operand needed an operands.txt override (`.loword(worldPartyFramePieces)`) to print the new name.
- `X=ptr` is the only way to make an indexed long operand print as a plain number where a struct view would apply.
- A scratch argument is easiest to name with a `scope=+name` context on the caller's few storing instructions, rather than a second `in=` name with the same text. A name may be defined only once per address, so lint rejects a second line with the same name.
- Store-only cells were left as placeholders (stz, or a value with no reader). Naming a cell whose value is never read would only describe the writer.
