# struct2: raw operands, missing struct fields and structs

Agent struct2, 2026-12-20. The work covers raw numeric operands outside stack-frame locals:
missing Actor fields, missing record structs, raw long operands into ROM and RAM, and
pointer-relative operands. It started from main f02f1aa. Part of the work was committed along
the way, inside the shared-tree commits 3d157fe (PR #72) and the later merges up to 73067da.
The rest is still uncommitted in the tree.

Gates, all run on the final tree:
- `python tools/dis/reloc.py` has been run.
- `python tools/build.py --build-dir build/struct2/full --strict-assets` printed MATCH (376 codec ranges, 0 fell back).
- `python tools/lint.py` gave 0 errors and 0 warnings; it also reported "frame operands named 1993 of 1993".
- `--build-dir build/struct2/shift --shift rotate` printed SHIFTED BUILD OK. That run was before the last few boot, ringmenu and system edits and was not repeated.

## 1. Counts

The counting script is `build/struct2/count.py`, run over the generated source. Results are in
`build/struct2/count_base.txt` (database of f02f1aa), `count_main.txt` (main 73067da) and
`count_after.txt` (the final tree).
- (a) counts operands `a:$…`, `f:$…`, `z:$…` and bare `$…` (not immediates) that contain no symbol.
  - "frame" means the range has a `D=frame` context.
  - "stack" means `$nn,s`. These have no database form and are counted apart.
- (b) counts `name+N` operands into an array or block that has no `of=` struct.

| subsystem | frame before | frame after | stack | (a) other before | (a) other after | (b) before | (b) after |
|---|---|---|---|---|---|---|---|
| boot | 874 | 0 | 82 | 515 | 326 | 0 | 0 |
| object | 0 | 0 | 0 | 0 | 0 | 494 | 3 |
| object/bosses | 0 | 0 | 0 | 14 | 14 | 309 | 5 |
| actor | 0 | 0 | 0 | 43 | 20 | 278 | 98 |
| field | 0 | 0 | 0 | 3 | 0 | 190 | 73 |
| menu | 0 | 0 | 0 | 42 | 37 | 104 | 74 |
| ringmenu | 0 | 0 | 70 | 125 | 73 | 1 | 1 |
| fx | 794 | 0 | 56 | 100 | 52 | 0 | 0 |
| text | 0 | 0 | 0 | 38 | 29 | 34 | 34 |
| party | 0 | 0 | 0 | 1 | 0 | 57 | 6 |
| cutscene | 0 | 0 | 0 | 52 | 52 | 0 | 0 |
| magic | 0 | 0 | 0 | 25 | 25 | 13 | 10 |
| combat | 0 | 0 | 0 | 16 | 7 | 21 | 17 |
| ai | 162 | 0 | 57 | 18 | 10 | 17 | 0 |
| worldmap | 0 | 0 | 0 | 19 | 12 | 3 | 3 |
| event | 0 | 0 | 0 | 0 | 0 | 12 | 7 |
| system | 46 | 0 | 4 | 12 | 6 | 0 | 0 |
| shop | 0 | 0 | 5 | 6 | 0 | 0 | 0 |
| sound | 0 | 0 | 0 | 0 | 0 | 4 | 4 |
| TOTAL | 1876 | 0 | 274 | 1029 | 663 | 1537 | 335 |

Who did what:
- **Frame column.** The frame-locals agent (PR #73) took it to 0. I did not touch frame locals.
  I added two `D=frame-$36` contexts and four frames.txt entries in system, at the frames agent's request (see 5.4).
- **Stack column.** Unchanged.
- **(a) other.** Mine is the whole drop in boot, actor, field, ringmenu, party, combat, shop and worldmap.
  - In ai I did 3 of the 8.
  - In fx I did 5. The rest of fx's drop (100 → 52) came when the frames agent's `D=frame` contexts landed.
  - In system I did 6 (Lz).
  - The difference between main 73067da (698) and the final tree (663) is my uncommitted part.
- **(b).** The table compares symbol totals before and after (`bsym_*.txt`).
  - Mine: actors 201 → 27, weaponTrails 106 → 0, paletteAnimEntries 46 → 0, entityTable 43 → 0, setupPieceLists 41 → 0, cameraSaveState 14 → 0, menuOam 22 → 2. That is 444 operands, plus about 10 menu `actors+$180` operands.
  - scratch2's: setupScratch 481 and setupWorkArea 266.
  - The (b) that remains is mostly not struct cases:
    - spritePieceBuffers 99: mixed use, pieces plus the morph count and modulus at +96/+97.
    - menuTilemap 51, uiTileStaging 26, eventFlags 21, bgPaletteCopy 17, layer metatiles 26: byte offsets into tilemaps, palettes and flag arrays. These are legitimate `name+N`.
    - actors+N 27: untraced Actor bytes $02 (gap), $14, $1E, $38; fixed character rows in field/hud.s `actors+$600..$A01,y` (scratch2 / fix2 area); and party/map_entry `actors+30/542/1054` (= $1E).

## 2. Structs and fields added

### Actor (db/global/structs.txt)

Every field below was traced through `show.py` readers and writers and a grep of the source under Actor bindings.

| off | name | evidence |
|---|---|---|
| $0D | drawJitter | Object_DrawPiecesAt jitter. The high nibble is a countdown, which is the only writer found. |
| $13 | diagonalMove | Values 0 / 1 / $80. Read by AnimScript_ExecCmd1Byte C1:D6AD. Set by Ai_DirectionToFacing C1:DB3C/DB54. Cleared by Event_OpWalk C1:EF0F, Controller_TakeCharacter, Actor_StopMotion and the AI stop action. |
| $1D | padButtons | Written by Field_PadToActor; bit 7 = dash button. Read by Actor_SelectMoveAnimation (bits 4-5 keep the facing). Cleared by Actor_StartAttack and Event_ResetActorState. |
| $2F | forcedAnimId | Read by Actor_SelectMoveAnimation, Object_DrawSprite and Actor_BuildWeaponPieces. Menu_ApplyItemResult sets 5; Party_InitCharacter clears it. |
| $36 / $37 | moveSkipDelay / moveSkipTimer | Used by Object_Move and Party_MoveCharacter. Animation commands $AB-$AF set them. Effect_StepScript copies them into effectMoveDelay. |
| $3A / $3B | pushSpeedX / pushSpeedY | Written by Party_TestObjectContact. Read by Actor_ApplyGroundEffects through moveOverride bits 2/3. |
| $49 | groundEventHigh | Written by Actor_ApplyMove. The event path of Actor_ApplyGroundEffects reads groundEffect as a word. |
| $4E | contactLatches | Party_LatchContactBit and Party_TestObjectContactInRange. |
| $50 (9 bytes) | charOffsets | Per character: x gap, y gap, side bits. Same layout as SetupObject::charOffsets. |
| $5B (2 bytes) | pushedBy | Written by Party_TestObjectContact; becomes eventTriggerActor (C0:D453). |
| $62 | aiMoveFrames | Set by Ai_RunAndApplyAction action $C1, operand 3. Counted down by Party_UpdateCharacter and Object_UpdateOne. Read by Actor_UpdateAnimation. |
| $63 | dashGaugeFlags | Bit 0 is set by Party_TryStartDash and read by Field_PadToActor. The high nibble steps +$10 in Party_UpdateAttackGauge. Cleared by Actor_ResetAttackState and Event_ResetActorState. |
| $64 | aiWaitAnimEnd | Bit 7 is set by the attack, swing, cast, play-animation and move actions, by AnimScript_ExecCmd2Byte and by Actor_StartActionAnim (C1:8069). Read by AnimScript_Restart, Actor_UpdateAnimation and the countdown. Cleared first in Ai_RunAndApplyAction. |
| $67 | aiMoveActive | $80 is set by AI action $C1. Read by Actor_SelectMoveAnimation, Party_FollowLeader (C0:EF62, C0:EFD8) and AI action 1. Cleared by Field_PadToActor, Event_OpWalk (C1:EF23), Actor_StopMotion, Actor_RunAiIfIdle and Actor_ApplyRefreshFlags. |
| $68 | attackWeaponKind | Actor_LoadAttackRecord stores attack record byte 0. Read by Party_StrikeMapTile and AttackAnim_Choose. |
| $6E (2 bytes) | frameStreamPtr | Party_InitForMap writes $0C00/$0C20/$0C40; Object_ClearAll also writes it. Read by Sprite_ParseFrame and Actor_DmaFrameTiles. Actor_LoadAnimFrameTiles stores $0E in the high byte. |
| $1FC | castPoseFrames | Combat_UpdateActor counts it while EFFECT_CASTING. Stats_ClearCombatFields stores $FF. |

Not traced: $14, $1E and $38. Party_InitForMap writes 8/4/0 to $1E, so it is probably a size index, but this is not proven.

### New structs and `of=` declarations

| struct (file) | layout | evidence |
|---|---|---|
| WeaponTrail (actor) | kindAndDelay, direction, posX(2), posY(2), height, lingerTimer, advancePhase, risePhase, phaseStep, startHeightUnread ($0B), piece ($0C, of=SpritePiece) | WeaponTrail_Update, Draw, CheckHits, CheckTileTrigger. $0B is written only at C2:C086. |
| WeaponTrailSlot (actor) | records ($30, of=WeaponTrail), kind ($30), doublePieces ($38, 8 bytes, of=SpritePiece) | WeaponTrail_Draw builds two pieces at (Y & $3C0) + $38. `weaponTrails of=WeaponTrailSlot`. |
| EntityRecord (field) | state, actorOffset(2) $02, flags $07, flagIndex $08, flagRange $09, tileX $0A, tileY $0B, placement $0C, typeId $0D, event(2) $0E | Entity_TrySpawn and the map entity code. `entityTable of=EntityRecord`. |
| PaletteAnimEntry (field) | kind, direction, delay, delayReload, rowOffset(2), step(2), dataPtr(2), firstColour, lastColour, colourSpan | The palette animation setup and step code. `paletteAnimEntries of=PaletteAnimEntry`. |
| CameraSaveState / SavedEntityPos (field) | cameraX1/Y1/X2/Y2, mapId, layerFlags $0A, entityPositions $70 (of=SavedEntityPos: tileX, tileY, placement) | Save and restore copy loops (X=offset at C1:CBDE, C1:CD04). `cameraSaveState of=CameraSaveState`. |
| OamBuffer (global) | entries $200 of=OamEntry, highTable $20 | `menuOam`, `sceneOam` of=OamBuffer. `oamBuffer` (7E:0800) is now of=OamEntry. Also used for the high-table reads in boot and fx sprites and the ring menu cursor stores. |
| PieceList.pieces (bosses) | `$01 $7C pieces of=SpritePiece` | `setupPieceLists of=PieceList`. |
| StartingEquipment (combat, new file) | armor (3), weapon | Character_StartingEquipment reads (C0:4DC9-4E14). |
| ShopPriceGroup (shop, new file) | firstId(2), priceTable(2) $04 | C0:7CAD-7CC2. |
| FlyerVars (boot) | pieceFlipBits, frame, velocityY/X, posYFrac/posY, posXFrac/posX, objects ($12), moveCount, piecesLeft, pieceIndexOrTile | Flyer_* run with D = the task's stack page (Task_SetDirectPage). `D=FlyerVars` covers 7E:9793-991C. pieceFlipBits is cleared by Flyer_Init and never set. Flyer_FreeObjects reuses `frame` as its loop count. |
| TaskStackPage (boot) | entryReturn $F7, trampolineReturn $FA, exitReturn $FD (RTL addresses) | Task_InitStack builds them (X=TaskStackPage, Y=TaskRecord). Task_Yield's ending path copies exitReturn to entryReturn (D=TaskStackPage). |

### RAM names (db/boot/ram.txt, scope=boot)

These cover the initialised boot data segment 7E:5000-6BE5. They replace 37 raw `$7E5xxx` overrides in db/modules/boot/operands.txt:
- picSeedOffsets 59E0
- titleCrawlStrings 59F8 (size up to 5C53 is assumed)
- crawlFadeSteps 5DA0 (4 × $40)
- dmaTypeDmap, dmaTypeVmainOrChannel, dmaTypeBbad 5EB4/5EB9/5EBE (indexed by type - 1)
- altSpriteSets 5EEE
- flyerFrames 5F26
- altSceneSpritePos 6028
- altSceneFrameTiles 603A
- ppuRegWriteKind 603E
- altLayerTileNumbers 60C8
- titleTextPages 64A6

Each note gives its reader.

## 3. The 39 raw long operands into ROM

Every one now prints a symbol and reproduces its bytes; lint reports none skipped. The bank-fixed note comes from docs/relocation.md. Bank-base expressions are written `field + (^Label << 16)`. An expression that starts with `(` does not assemble (generator issue, see 7).

| address | file | X holds | expression | bank fixed? |
|---|---|---|---|---|
| C0:4DC9, 4DD0, 4DD7, 4DDE, 4DEA, 4DF8, 4E06, 4E14 (8) | combat/character.s | Character_StartingEquipment + 4 × character | `StartingEquipment::armor[+1/+2]` / `::weapon + (^Character_StartingEquipment << 16)` | follows the label |
| C0:5C2A | combat/battle_messages.s | message address in the table's bank | `^Text_BattleMessages << 16` | follows the label |
| C0:7AE3, 7BC2, 7CCB | shop/shop.s | address inside Shop_Data | `^Shop_Data << 16` | follows |
| C0:7CAD, 7CBC, 7CC2 | shop/shop.s | ShopPriceGroup record | `ShopPriceGroup::firstId` / `::priceTable + (^Shop_Data << 16)` | follows |
| C0:6AD6, D0:CF76, D0:D457, D0:D90A, D0:D970, D0:D9AB | ringmenu | address in Shop_Data's bank | `^Shop_Data << 16` | follows |
| C0:7080 | ringmenu/ring.s | RingMenu_Angles entry | `^RingMenu_Angles << 16` | follows |
| D0:D074, D0:D080 | ringmenu/entries.s | RingMenu_Entries entry | `^RingMenu_Entries << 16` | follows |
| D0:CA28, CA30, CA38 | ringmenu/icons.s | offset into Gfx_WeaponTiles | `Gfx_WeaponTiles` | D4 is a fixed area (D4:0000-D5:0000) |
| C0:B66F | field | Map_TriggerPointers entry | `^Map_TriggerPointers << 16` | C8 table, in the fixed C8:0400-0800 window? not checked per table |
| C1:B1D0 | field | TileAnim2_FramePtrs entry | `^TileAnim2_FramePtrs << 16` | follows |
| C2:BB66 | field | PaletteAnim_Data entry | `^PaletteAnim_Data << 16` | follows |
| C0:BEF0 | party | Map_TriggerPointers entry | `^Map_TriggerPointers << 16` | as C0:B66F |
| C1:F90A | worldmap | Pal_World colour | `^Pal_World << 16` | follows |
| C1:FE04, C1:FECD | worldmap | World_ObjectSpriteLists entry (run=01 label) | `$3FFFFF & (^World_ObjectSpriteLists << 16)` | mirror bank |
| C2:B1F9, B249, B25C (+1), B273 (+2) | worldmap/roaming.s | WorldMap_RoamerPieceData record (run=02 label) | `[1 + / 2 +] ($C00000 \| (^WorldMap_RoamerPieceData << 16))` | mirror bank |
| C2:BFDB | actor/weapon_trail.s | WeaponTrail_TileRows entry | `^WeaponTrail_TileRows << 16` | D4, fixed |
| C7:6D44, C7:6D4D | menu | Menu_SpriteTiles address | `^Menu_SpriteTiles << 16` | follows; plus the immediate C7:5EF4 = `.loword(Menu_SpriteTiles+$20)` |

Raw long operands into RAM:
- **Bank 7F tile tests** (C2:C195, C1AB, C1B0, C20B, C21A): X is a property record in layer1TileProps / layer2TileProps, or a cell of the layer cell map. They are written `[n +] (^layer1TileProps << 16)` with eol comments. The cell map at 7F:0000 / 7F:4000 has no RAM name yet.
- **savedIconPalettes** (D0:CC48-CD09, 13 operands): `[n +] (^savedIconPalettes << 16)`, plus the immediates `.loword(savedIconPalettes[+2])`.
- **Ring menu `$7E0000+Actor::field` forms**: C0:69B3, 6B22, 73B8, D0:DA3F, DAC3, D9:FD39, plus the immediates `.loword(actors)` and `.loword(Actor::effectState-Actor::typeId)`, and `Actor::typeId` at D9:FD33.

## 4. Other operand work

- **Actor fields reached by removing raw overrides.**
  - Text C0:1026-1063 `X=SetupObject|Actor`: 9 overrides removed.
  - ai C1:1D5C/1D74/1D8E `$01ED` → `Actor::attackRecoveryTimer`: 3 overrides removed.
  - magic C1:8069 → `Actor::aiWaitAnimEnd`.
  - menu `actors+$180` (stats-block base + offset) → `actors+Actor::statBlock`, 10 operands. The X=/Y=offset lines they made redundant were removed.
- **WeaponTrail_Draw** pieces: `[.sizeof(SpritePiece)+]SpritePiece::field`, 14 operands. Immediates `WeaponTrail::piece`, `.loword(weaponTrails)` and `.loword(weaponTrails+WeaponTrailSlot::doublePieces)`. The X=ptr lines are removed.
- **Oam_AddPieces**: `X=SpritePiece`.
- **Boot and fx OAM high table**: `OamBuffer::highTable` at 7E:B601/B608/B8AE/B8B1 and C1:3F60/3F67.
- **fx Fx_UpdateFieldEffect**: `X=FxFieldParticles` (was X=ptr).
- **Ring menu.**
  - Cursor and switch sprites: `X=OamBuffer` at C0:6CAA-6CBD, 6FC8-6FE2 and 6FF2-701D; 17 raw overrides removed.
  - DrawEntry Y=OAM entry: OamEntry fields.
  - Immediates for oamBuffer+$2C/$38/$48, ringEntrySprites, ringLastRing and ringCursors+n.
- **menu Status_WriteBarTiles**: `DB=$00`. Its only caller runs with DB = 0, so `$2118` → VMDATAL and `$19FE` → menuCharacter.
- **Boot.**
  - Pic_Decode stores → picBitReader / picDcLuma / picDcCb / picDcCr (overrides).
  - Joy_PollTapStatus `D=$4000`: z:$16/$17 now print `<JOYSER0/1`.
  - The two serial reads → JOYSER0/1 (overrides).
- **Lz.** Lz_CopyLoopTemplate and Lz_FetchToken get `D=frame-$36`. frames.txt now lists them on Lz_Decompress's lines, and `backRefDistance` ($03) is added.

## 5. What stays raw (663) and why

1. **Zero-offset pointer walks, about 297** (`a:$0000,x/y`, `z:$00,x`, `(…)` / `[…],y` through pointers). The index walks a byte or word array: tile streams, text, tile owner maps, colour lists, HDMA tables, target candidate words. Offset 0 is "the element X points at". No field would add anything; naming the array base is the job of the load (see 7).
2. **Small offsets into pointer-walked data, about 113.**
   - boot crawl `a:$0003/4/7,x` (gradient slot HDMA rows), palettes `$0002/$0040,x`, magic damage-number tile words (`$0004…$0014,y` and the 16 tileStreamList words), Mode7Scene HDMA tables (cutscene, 23 + 19 dp), ringmenu icon bitplane rows (`$01/$10/$20/$30`), worldmap flat map row ROL chain, actor frame_tiles stream words, text window_anim.
   - The offsets are row and plane positions inside unstructured buffers. A struct would only give positional names.
3. **Picture decoder, 211 (Pic_ReadCoefficients 67, Pic_InverseTransform 144).** D walks an 8x8 block of coefficient words (tdc / inc / tcd). The operand is row × 16 + column × 2 in zigzag order. Field names would be positional (`c00…c77`). A generator form for "D = element of a 2-D array" would be the right fix, not a struct.
4. **Data-dependent or unmodelled.**
   - `a:$8400,y` × 2 (worldmap): self-modified placeholder, already commented.
   - `f:$306001`…`$306C01` × 4: SRAM bytes XORed into the RNG seed. No SRAM symbols exist in the database.
   - boot joypad `a:$0094` × 4: 00:0094 written under DB = 0 where 7F:0094 joyForcedBits was meant (see its note). There is no low-RAM name in boot scope; it should be a `…Unread` name after its readers are checked.
   - menu level_icons `f:$000000,x` × 3: X = levelsIconListPtr, base not traced.
   - ringmenu D0:CA58 `f:$7E0000,x`: X = iconExpandDest.
5. **Direct-page names that do not apply here.**
   - worldmap `z:$2A` (C0:8385) and `z:$9D` (C0:9E1A): field names, but the world map has its own use. The world-map readers were not traced, so these may be write-only.
   - text `z:$D9` (C0:0FCE): the routine has `D=?`; the comment says controllerCharMask when D = 0, but D is not proven.
6. **Stack-relative `$nn,s` (274):** no database form.

## 6. Database files changed

- **global:** db/global/structs.txt, db/global/ram.txt
- **boot:** db/boot/ram.txt, db/modules/boot/{structs,context,operands}.txt
- **actor:** db/modules/actor/{structs,operands,context,comments}.txt
- **field:** db/modules/field/{structs,ram,context,operands}.txt
- **bosses:** db/modules/bosses/{structs,ram}.txt
- **combat:** db/modules/combat/{structs (new),operands}.txt
- **shop:** db/modules/shop/{structs (new),operands}.txt
- **ringmenu:** db/modules/ringmenu/{operands,context}.txt
- **menu:** db/modules/menu/{ram,context,operands}.txt
- **others:** db/modules/cutscene/ram.txt, db/modules/party/operands.txt, db/modules/worldmap/operands.txt, db/modules/text/{context,operands}.txt, db/modules/ai/operands.txt, db/modules/magic/operands.txt, db/modules/fx/{context,operands}.txt
- **system:** db/modules/system/{context,frames}.txt. In frames.txt, three Lz lines got extra code ranges and one line was added.

Helper scripts, kept untracked under build/struct2/: count.py, count_fl.py, classify.py, cl2.py, fieldrefs.py, rawov.py, rmlines.py, progress.md.

## 7. Docs and comments that should be updated (not edited by me)

**Docs pages:**
- docs/boot-program.md:118, 120, 122, 123, 267, 294 cite `7E:59F8`, `7E:5F26`, `7E:6028`, `7E:60C8`, `7E:603E`, `7E:64A6`. They could add the new names (titleCrawlStrings, flyerFrames, altSceneSpritePos, altLayerTileNumbers, ppuRegWriteKind, titleTextPages).
- docs/modules pages for actor, field and party (not grepped line by line) describe Actor bytes $13/$62-$64/$67 and weapon-trail / entity record bytes by offset.

**Routine headers in the database** (owners' files):
- ai/comments.txt 536-542 say "field $01ED"; it is attackRecoveryTimer.
- Entity_TrySpawn's header cites entityTable+12-15.
- WeaponTrail headers cite +7, +8, +9, +12..15.
- The field and party comments cite actors+58/59.
- combat/ram.txt's ciEquipEntry note says "table offset"; the cell holds the entry address.

**Overlap:** menuOam and controllerButtonOrder both sit at 7E:9C00 (different scopes).

**Generator issue (tools owner):** an operands.txt expression that starts with `(` makes ca65 fail ("Illegal addressing mode"), for example `f:(^X << 16) + Y,x`. The workaround is to put the field first.

**Context pitfall:** a hand-written context line that starts at a branch target can stop reloc's D propagation past it. My first joypad `DB=$00` lines dropped the `D=frame` of the rest of the loop. Those lines were replaced by operand overrides, and the auto file is back to the frame contexts.

**How to find the remaining immediates (item 5):**
- 16-bit immediates loaded into X/Y right before an indexed access, whose value falls inside a declared RAM block (`ldx #$8100` → savedIconPalettes) or a ROM table's low word.
- `cmp #` / `and #` against a field that has a consts.txt family.
- A script over `g.insn_text` that joins "ldx/ldy/lda/adc #imm" with the next indexed operand in the same basic block would list them. I fixed only those I met.

## 8. What I did not check

- Actor $14, $1E and $38, and the actors+N rows in field/hud.s and party/map_entry.
- The extent of titleCrawlStrings and of the flyer piece data after flyerFrames' 10 words (sizes are assumed and noted).
- Whether the table behind each bank-base expression sits in a fixed area. I checked only D4 and the mirror banks. The rest follow their label, so they relocate.
- Mode7Scene_WriteHdmaTables (34 overrides), the boot palette and crawl HDMA rows, and the ringmenu icon converter, beyond classifying them as pointer data.
- No emulator run. Correctness rests on byte-identical builds plus one rotate-shift build, which was taken before the last edits.
- docs/modules line numbers for the actor, field and party pages.
