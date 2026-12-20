# Naming and comment audit (agent "audit", 2026-12-20)

An independent, sceptical check of names and comments against the code. Read-only: nothing
in db/ or src/ was edited. Everything can be re-run from `build/audit/` (not tracked):

| file | what |
|---|---|
| `build/audit/sample.py` | the seeded sampler (seed **20261220**), writes `sample.txt` |
| `build/audit/sample.txt` | the 160 routines, 20 RAM symbols and 10 struct fields drawn |
| `build/audit/listings/` | `show.py` output for each sampled routine, as judged |
| `build/audit/verdicts.txt` | one line per routine: the five verdicts plus a note |
| `build/audit/tally.py` | turns the verdicts into the tables below |
| `build/audit/checks.py` / `checks.txt` | the whole-tree checks |
| `build/audit/recheck/` | re-listing of every defective routine against the database at the end of the audit |

## 1. Sample

- Population: 3,648 routines in 24 modules (`show.py --list`), 1,456 RAM symbols and 731
  struct fields.
- Routines: 160, stratified over the modules in proportion to routine count (largest
  remainder, at least 4 per module).
- RAM: 20 symbols, each checked through all its users (`show.py --refs`).
- Structs: 10 fields, each checked through all its users.
- Every sampled routine was read in full. Callees were checked wherever a name or header
  claim depended on them.
- The database changed while the audit ran. At the end every defective routine was listed
  again (`build/audit/recheck/`). Two operand defects had been fixed in the meantime by other
  agents; they are marked "(fixed since)" below and are still counted, because the rate
  describes the tree as sampled.

## 2. Verdicts (n = 160 routines)

The interval is a 95% Wilson interval.

| category | right | defect breakdown | defect rate [95% CI] |
|---|---|---|---|
| name | 156 | 4 too vague (all judgement), 0 misleading, 0 wrong | 2.5% [1.0–6.3] |
| header comment | 125 | 20 incomplete, 7 with an error, 8 missing | 21.9% [16.2–28.9] |
| local labels | 93 (66 have none) | 1 misleading | 0.6% [0.1–3.5] |
| operands | 135 | 25 routines with at least one defective operand | 15.6% [10.8–22.0] |
| inline comments | 1 (158 have none besides the header) | 1 contradicts the code | 0.6% [0.1–3.5] |
| **any defect** | 106 | — | **33.8% [26.9–41.4]** |

- **Names** are good. No sampled name was proven wrong or misleading. All 4 "vague" verdicts
  are judgement calls about numbered or content-free suffixes (`…Group3`, `…Act40`,
  `…FireShot0A`, a "Glow" the code does not show).
- **Header errors** are the real issue: 7 of 160 (4.4%, CI 2.1–8.8%) headers state something
  the code does not do.
- **"Incomplete"** headers mostly lack the `In:` registers or omit a fall-through into the next
  routine. That is judged against the naming guide's "inputs, outputs, side effects".
- **Operand defects** are mostly `ram_7E…` placeholders on low direct-page scratch, and raw
  16-bit immediates that are `.loword()` of a named RAM block or label.
- **Not counted** as defects, but frequent: headers that cite a named routine or table by its
  raw address ("C1:B93E" instead of `Map_TestActorStep`). 13 of the 160 sampled headers do
  this; the tree-wide count is in §5.

### RAM and struct samples

- **RAM, 20 symbols.** All 20 names are right.
  - One note error: `mxLevelCap`, fix in §7.
  - Two scope gaps leave placeholders at single uses: `menuPollTimer` at C0:1A6F
    (Choice_Init) and 7E:1810 at D0:CBD8.
- **Structs, 10 fields.** All right: `FxRegShadows::coldata`, `MissileSlot::kind`,
  `Rect::bottom`, `FxBouquetFlower::posX`, `FxLucentBeam::segmentLength`,
  `AltScene::waitFrames`, `Actor::moveOverride`, `SaveSlot::actorHead0`,
  `FxTargetBurst::frame2`, `SprObject::yPos`.
  - Hygiene only: `SprObject` lists `$0B` before `$09`.

## 3. By module group

| group | n | name | header | labels | operands | inline | routines with any defect |
|---|---|---|---|---|---|---|---|
| engine (1–7) | 42 | 1 | 19 | 0 | 14 | 0 | **26 (62%)** |
| boot | 9 | 0 | 6 | 0 | 0 | 0 | **6 (67%)** |
| module_c | 13 | 0 | 2 | 0 | 2 | 0 | 4 (31%) |
| ui | 18 | 0 | 0 | 0 | 5 | 0 | 5 (28%) |
| object (1–4) | 31 | 2 | 3 | 1 | 3 | 1 | 7 (23%) |
| module_e | 22 | 1 | 3 | 0 | 1 | 0 | 4 (18%) |
| module_b | 12 | 0 | 2 | 0 | 0 | 0 | 2 (17%) |
| misc, module_h, sound | 13 | 0 | 0 | 0 | 0 | 0 | 0 |

Weakest areas:

- **engine_3 to engine_7**: headers and placeholders. 5 of the 7 header errors and 12 of the
  25 operand defects are here. The whole-tree placeholder count agrees (§5).
- **boot**: missing headers. 5 of the 9 sampled boot routines have none; tree-wide it is 105
  of 288.
- The object and module_e modules, which were named most recently, are the cleanest.

## 4. The ten most serious defects

Each one is a comment or name that would mislead a reader. Fix lines are in §7.

1. **Setup_RunPhase2 (C2:019E)**: the header and the label `@checkRecord11` say "records
   10/11". The code tests actor slots 7 and 8 (`lda actors+$E00/+$1000 + updateHandler`, stz
   there).
   - The operands print as `actors+3726` and `actors+4238`.
   - The handler compare prints as `cmp #$3D34`, which is `.loword(DialogueAnchor_Update)`.
2. **Aegagropilon_MarkHitOnTarget (C2:52F0)**: the header says the target's bit goes into the
   *target's* `pendingHits`. The code does `txy` at entry, so `pendingHits,y` is *self's*.
3. **Effect_RestoreTargetState (C1:81F2)**: the header says it restores graphics and clears
   `effectState`. It does neither. The caller Effect_AnimateOnTarget does `stz effectState`
   and calls Effect_RestoreActorGraphics.
4. **Palette_StepTint (C2:C820)**: the header gives colours 16–255, all 256 with bit 6. The
   code:
   - X starts at `$00FE` (colours 16–127), or `$01FE` with bit 6 (16–255).
   - Colours 1–15 are copied untinted.
   - Colour 0 gets the tinted colour 16.
5. **Fx_AllocBlocks (C1:3C04)**: the header has two errors.
   - It says "A = size in bytes". A is a count of 64-byte blocks: Fx_Alloc divides by 64
     before calling.
   - It says "carry set on failure". On failure the routine returns X = 0, and `plp` restores
     the caller's carry.
6. **TileAnim_Update (C1:B033)**: the header says it "steps every entry of the list". It steps
   one entry per frame, X = (frameCounter & 7) * 8, then sets `tileAnimFlags = $C0`.
7. **Field_SelectNextCharacter (C2:A943)**: the header names the caller as
   Field_HandleActionButtons. The only caller is Field_HandleMenuButtons (C0:B215 jsl).
   - The `Out:` line also omits what the carry means: clear = found.
8. **Actor_CopyFramePieces (C1:FCA3)**: the store prints as
   `actors+$600+Actor::colorCycle,y`. It is a buffer at 7E:E700 indexed by a running byte
   offset (`z:$1C`, +$10 per call), not actor 3's `colorCycle`.
   - The header gives no destination or inputs.
   - It also has `ram_7E0000` and `ram_7E001C` placeholders.
9. **DarkLichPart_CyclePalettes (C2:701A)**: the table comment at C2:703B says "$FA, $FB, $FC
   (all three rows)". The `$FC` entry is DarkLichPart_CycleRow13.
10. **Entity_TrySpawn (C0:DDE3)**: the header has no `Out:` (carry set = spawned) and does not
    say the routine falls through into Object_InitPaletteAndMonster.
    - It applies the flag test to all types; the header says "Others:".
    - It has 4 placeholders, plus raw `actors+1/+60/+61/+62` because Actor has no fields at
      `$01` and `$3C–$3F`.

Runners-up: Status_PutLevel's raw ROM pointer `ldy #$7B24` (C7:6A34), which is
`.loword(Text_StatusScreen+$2D8)` and would break relocation if the text moved. Also the
`mxLevelCap` note (§7).

## 5. Whole-tree checks (`build/audit/checks.py`, output in `checks.txt`)

| check | count | notes and examples |
|---|---|---|
| routine/entry names breaking `Subsystem_VerbNoun` | 0 | — |
| locals not lowerCamel / RAM not lowerCamel / consts not UPPER_SNAKE / structs and fields | 0 / 0 / 0 / 0 | — |
| data/table names not PascalCase | 2 | `ScriptedObj_Data_b` (C2:D451), `Pieces_Caster_b` (D0:C68F), both from asset labels |
| address inside a name | 0 | — |
| struct fields out of offset order (no `view=`) | 3 | `SprObject::order` ($09 after $0B), `DeferNode::freeLink`, `PpuWriteNode::freeLink`. The last two may be intended overlays and need a `view=` |
| `…PartN` | 22 | `Gfx_MapTiles4bppPart2…8` and `WorldMap_DrawFlammiePart0…3`. The Gfx ones are unrolled chunks of one loop, so arguably acceptable; Flammie part names need the part they draw |
| `…Helper` / `Unknown…` / `Misc` | 0 / 0 / 0 | — |
| `…Temp…` / `…Scratch` | 16 | all RAM: `apTemp`, `bossTemp`, `boxScratch`, `clTemp`, `ringTemp`, `setupScratch`, `setupTemp`, `soundTemp`, `uiScratch`, `uiTemp`, `uiTemp2`… These are content-free names for multi-use scratch; each wants a per-use `in=` name where one use dominates |
| numbered sibling groups (stem + digits) | 96 groups, 427 names | Most are honest (`Ai_FindPartyDist1/2/4/8` are distances; `…Mode0/1` and `Ai_GetCounter0–3` are indices). Content-free cases: `Ai_Advance1–4`, `Field_AnimateObjectsGroup1–3`, `Actor_StepPaletteCycle2`, `uiTemp2` |
| routines with no header comment | **189 of 3,648 (5.2%)** | boot 105/288, module_b_1 27, ui_1 19, engine_3 12, module_c_1 12, engine_7 5, module_b_2 5, engine_6 3, module_c_2 1. 64 of the 189 are far wrappers or jump-vector entries; 125 are real code (e.g. `Gather_RequireSlot1WithSlot0`…, `Event_OpStall45`, most of boot's DMA, heap and joypad code) |
| comments naming a label that does not exist | 12 | C0:BC01 `Map_RequestLoad`, C0:DA6E `Camera_ScrollLayer`, C0:F025 `Gather_Require`, C0:F90B `AnimScript_Cmd`, C1:DE27/C1:DEF3 `Party_EnterFrom`, D0:CEDF `RingMenu_Sound`, C2:1A1E `ObjAnim_RunAnimScriptCommand`, C2:9AF7 `ProjectileShot_Dir`, C0:003F `Stats_InitMonster`, C0:006C `Stats_LoadSpecialAttack`, C0:16B8 `Text_PairTable`. Some are prefixes used as wildcards (`Gather_Require…`); the rest are stale renames |
| comments naming a constant that does not exist | 5 | C2:0F91 `LOW_CELLS`; C3:004F, C3:0198, C3:059F `STOP_ALL`, `PLAY_SONG`, `STOP_MUSIC` (sound command names with no consts entry) |
| comments naming a non-existent `Struct::field` | 0 | — |
| comment lines citing a named ROM address by number | **427** (all in headers) | e.g. C0:800C cites "C2:B5E7" = `Ppu_ResetRegisters` and "C2:AA17" = `Field_ResetState`; C0:8255 "C0:B03F" = `Field_RunMainLoop`. Each of these is a name that will not follow a rename |
| `ram_7E…`/`ram_7F…` placeholders printed in src/ | **664 operands, 163 distinct** | engine_6 142 (22), engine_2 133 (32), engine_3 126 (17), engine_7 81 (27), engine_4 68 (7), engine_1 48 (18), engine_5 30 (9), boot 13 (11), module_e_2 6, object_1 6, ui_1 4, ui_2 4, module_c_1 2, module_c_2 1. 97% are in the engine modules, mostly direct-page `$00–$1F` scratch |
| raw long operand into a ROM bank (`f:$C80000,x` …) | 39 | table bases in banks C2, C6 and C8 read as `bank<<16` + index. They should be `f:Map_ScrollPresets,x`-style or carry a comment |
| raw bank-less absolute `$8000–$FFFF` | 7 | `lda a:$8400,y` ×2 (engine_1), `sta a:$E011/$E01C/$E064,x` (engine_4: these are actor RAM under DB=$7E, so they should print as actor fields), `stz a:$A1D0` (ui_1) |
| raw `jsr $0B00` | 1 | engine_1: a call into RAM-resident code; needs a label or comment |
| 16-bit immediates next to a ROM-bank immediate (heuristic) | 65 | mostly boot `ldy #$5000` / `lda #$007E`-style DMA set-up. The heuristic is noisy; reviewing these by hand is worthwhile but this count is not a defect count |

src/ was generated about one build behind the database, so the placeholder counts can lag
slightly.

## 6. What is good

- Routine names: 156 of 160 right, none wrong.
- Local labels: 1 misleading label in about 94 routines that have them.
- Struct and RAM names: 30 of 30 right.
- The naming guide is followed almost perfectly tree-wide: 2 asset-label exceptions.

The remaining work is header accuracy, `In:` lines, and DP scratch names, not renaming.

## 7. Fix list (ready-to-apply lines)

`comments.txt` lines go into `db/modules/<module>/comments.txt`, or `db/boot/comments.txt` for
boot. "Replace" means delete all existing `head` lines at that address and add these.
Evidence is one line per fix.

### comments.txt

```
# Setup_RunPhase2 (object_1) - replace head. Evidence: C2:01C5/01D0 read 7E:EE8E/7E:F08E = slots 7/8 + SetupObject::updateHandler
C2:019E head Sets setupPhase2Flag and runs Setup_Phase2Scripts[setupObjectType - $54], reloads the
C2:019E head palettes, frees actor slots 7 and 8 when their updateHandler is DialogueAnchor_Update,
C2:019E head and uploads the tile blocks.

# Aegagropilon_MarkHitOnTarget (object_3) - replace head. Evidence: txy at entry; ora pendingHits,y with Y = self
C2:52F0 head Marks a hit on the target (BossObject::targetSlot): ORs the target slot's bit into self's
C2:52F0 head pendingHits and self's bit (record index from actors+$600) into the target actor's struckMask.
C2:52F0 head Same as SetupObj_MarkHitOnTarget without its tests. In: X = self.

# Effect_RestoreTargetState (engine_4) - replace head. Evidence: no stz effectState / graphics call in C1:81F2-8245; caller C1:81D2 does both
C1:81F2 head Ends the on-target effect for actor Y: calls the item/spell end stub, restores the actor
C1:81F2 head fields saved at $121-$135 and the colour set (Actor_RestorePalettesOfY). Does not clear
C1:81F2 head effectState or reload graphics: Effect_AnimateOnTarget does that. X is scratch.

# Palette_StepTint (engine_7) - replace head. Evidence: X = $00FE or $01FE (bit 6); colours 1-15 copied, colour 0 = tinted 16
C2:C820 head Field phase task: builds tintedPalette = bgPaletteShadow + tintColour (or minus, when
C2:C820 head fadeTargetColour bit 15) for colours 16-127 (16-255 when paletteAltSource bit 6); colours
C2:C820 head 1-15 are copied untinted and colour 0 takes tinted colour 16. Steps tintColour toward
C2:C820 head fadeTargetColour; with paletteAltSource bit 7 it steps back to 0 and clears paletteAltSource there. RTL.

# Fx_AllocBlocks (module_e_2) - replace head. Evidence: Fx_Alloc C1:3D41 divides the size by 64 first; failure path ldx #0 then plp
C1:3C04 head Allocates a run of 64-byte blocks. In: A (low byte) = number of blocks. Out: X = address,
C1:3C04 head or X = 0 when no run is free (carry is the caller's, restored by plp). Marks the run with
C1:3C04 head owner 1 and updates fxHeapFirstFree and fxHeapHighWater.

# TileAnim_Update (engine_5) - replace head. Evidence: X = (frameCounter & 7) * 8 at C1:B03x, one jsr TileAnim_StepEntry
C1:B033 head Per-frame map tile animation: steps one entry of the list at 7F:8000 per frame, entry
C1:B033 head (frameCounter & 7), then sets tileAnimFlags = $C0. Skipped unless tileAnimFlags bit 6.
C1:B033 head Entered with jsl (Field_RunFrame); D = $0000.

# Field_SelectNextCharacter (engine_7) - replace head. Evidence: only caller Field_HandleMenuButtons C0:B215 jsl
C2:A943 head Picks the next character controller X can switch to (Field_HandleMenuButtons).
C2:A943 head Out: carry clear = found, X = actor; carry set = none available.

# DarkLichPart_CyclePalettes (object_3) - replace the table pre comment at C2:703B. Evidence: third entry = DarkLichPart_CycleRow13
C2:703B pre Indexed by animation - $FA: $FA and $FB cycle all three rows, $FC row 13 only.

# Entity_TrySpawn (engine_3) - add to head. Evidence: sec/rts at C0:DE39 vs clc path; no rts before Object_InitPaletteAndMonster
C0:DDE3 head Out: carry set = spawned (X = actor), clear = not. Falls through into Object_InitPaletteAndMonster.

# Actor_CopyFramePieces (engine_6) - replace head. Evidence: sta $E700,y with Y = z:$1C, 8 words, $7F7F fill, z:$1C += $10
C1:FCA3 head Copies the 8 piece words of actor X's current frame into the piece buffer at 7E:E700 + z:$1C,
C1:FCA3 head padding missing pieces with $7F7F, and advances z:$1C by $10.

# Effect_AnimateOnTarget (engine_4) - add to head
C1:81AF head Skips the step for effectKind 5 with pieceAnimFlags. At the end of item effect 6 it triggers
C1:81AF head the returnDoor event (Event_TriggerFar, +$800) and clears doorMode.

# RingMenu_CopyIconColour / RingMenu_LoadSpritePalette (module_c_2) - add to head
D0:CBA2 head Falls through into RingMenu_StoreColour.
D0:CD8E head Falls through into Palette_RequestUpload.

# Missing headers (boot) - add
7E:8F8F head Claims a free HDMA channel for request X: scans hdmaChannelOwners from channel 7 down,
7E:8F8F head records the current task as owner and stores the channel bit in DmaRequest::vmainOrChannel.
7E:8F8F head Out: X = request, or X = 0 (and DmaRequest::type cleared) when all 8 are taken.
7E:90DA head Submits DMA request X (0 = nothing). Type 5 (HDMA): programs the channel in
7E:90DA head vmainOrChannel from the request and enables it in hdmaEnableShadow (channel 0 also
7E:90DA head sets hdmaChannel0Request). Other types: sets type bit 7 and appends X to dmaQueue
7E:90DA head with interrupts off.
7E:A6FF head Reads the 5 pads (when nmitimenShadow bit 0): updates JoyPadRecord held, pressed,
7E:A6FF head released and connected, and sends a $FE message (1 = pressed, 2 = released) to the
7E:A6FF head pad's owner task for bits in pressMask / releaseMask. L+R+Select+Start soft-resets
7E:A6FF head through Header_ResetVector.
7E:B0A1 head Mem_Alloc then fill. In: A (low byte) = fill value, X = size. Out: X = address
7E:B0A1 head (Mem_Alloc's result, not checked before the fill). DB = $7F inside.
7E:B0E8 head Frees every heap block whose heapBlockOwner is A (low byte) and lowers heapFirstFree to
7E:B0E8 head the lowest block freed. X preserved.
```

Also replace the raw-address citations in these headers, as samples of the 427:

- Map_Load (C0:BC0B): 7 callees by address.
- Actor_CheckTargetTile (C0:D74F): "C1:B93E" → `Map_TestActorStep`.
- TileAnim_Setup (C1:B0EC): "C0:C481" → `Map_LoadHeader`.
- AnimScript_ExecCmd2Byte (C1:D6EF): "C1:CB30" → `AnimScript_ExecCmdFar`.
- Item_BeginUseEffect (C2:B49C): "D0:4157" → `Stats_Items+7`, "C1:DC48" → `Menu_StartItemEffect`.
- Layer_SetWaveFromTable (C2:A7AD): "C8:0000" → `Map_ScrollPresets`.
- RingMenu_CopyIconColour: "D2:C900".
- Status_PutLevel (C7:6A2F): "7E:A16E" → `statusLevelShown`.

### labels.txt

```
# engine_3 - content-free group numbers. Evidence: headers / loops cover slots 3-5, 6-8, 9-11 (judgement: vague, not wrong)
C0:FC8C routine Field_AnimateSlots3To5
C0:FCB5 routine Field_AnimateSlots6To8
C0:FCDE routine Field_AnimateSlots9To11
# object_1 - Setup_RunPhase2. Evidence: the label is the slot-8 test
C2:01D0 local   checkSlot8
```

### operands.txt

The expression is the operand value, with no `#` (docs/database.md). Each line is applied only if it reproduces the bytes, so a wrong line cannot break the build.

```
C2:01C5 .loword(actors+7*.sizeof(Actor)+SetupObject::updateHandler)
C2:01C8 .loword(DialogueAnchor_Update)
C2:01D0 .loword(actors+8*.sizeof(Actor)+SetupObject::updateHandler)
C2:01D3 .loword(DialogueAnchor_Update)
C2:18BF .loword(actors)
C1:3134 .loword(actors)
C2:530B .loword(actors)
C2:5312 .loword(actors+$600)
C0:74A3 .loword(actors+Actor::typeId)
C7:6A34 .loword(Text_StatusScreen+$2D8)
D0:C8AA .loword(ringEntryWords)
D0:C8E4 .loword(spritePaletteShadow+$80)
C0:147E .loword(textGlyphRows)
C0:1481 .loword(uiTileStaging)
C0:14A3 .loword(textGlyphRows)
C0:1C42 .loword(uiTileStaging)
C0:1C4A .loword(windowTilemap)
C0:25BC .loword(menuTilemap)
C0:1A6F .loword(menuPollTimer)
C1:FCE3 $E700
```

Notes on these lines:

- C2:01C5/01D0 need `actors+$E00`/`+$1000` to equal slot 7/8 × `.sizeof(Actor)` + the field,
  i.e. `SetupObject::updateHandler = $8E`. That is checked: 7E:EE8E − 7E:E000 = $E8E = 7×$200 + $8E.
- C1:FCE3 is a stop-gap until the 7E:E700 buffer gets a ram.txt name; see doubtful items.

### ram.txt (low direct-page scratch; each name is scoped to the routine that owns it)

```
7E:0000 2 vramClearWord       in=FlatMap_ClearVram note=zero word used as the fixed DMA source (A1T7 = $0000 bank 0) to clear VRAM
7E:0000 1 oamAttrBits         in=Entity_TrySpawn,Object_InitPaletteAndMonster,Object_SetSpritePriority note=bits merged into Actor::oamAttr (palette bits & $0E, priority bits & $30)
7E:0000 1 flagNibble          in=Event_OpDecFlag,Event_StoreFlagNibble note=new low-nibble value stored into eventFlags,x
7E:0000 1 tileAnimEntryIndex  in=TileAnim_Setup note=index of the entry being set up
7E:0001 1 tileAnimBytesLeft   in=TileAnim_Setup note=bytes left to copy
7E:0000 2 framePiecesLeft     in=Actor_CopyFramePieces note=pieces still to copy (of 8)
7E:001C 2 framePieceOffset    in=Actor_CopyFramePieces note=running byte offset into the 7E:E700 piece buffer, +$10 per call
7E:0000 1 objSpriteMode       in=World_AddObjectSprites note=bit 7: 4 sprites, else 3
7E:0002 2 objSpriteX          in=World_AddObjectSprites note=x of the current sprite
7E:0004 2 objSpritesLeft      in=World_AddObjectSprites note=sprites left to add
7E:0002 1 mirrorPieceCount    in=Sprite_AddMirroredPieces note=number of pieces (doubled to a word offset)
```

Also fix this existing note:

```
# mxLevelCap - replace note. Evidence: the cap is read from eventFlags+252 and raised to 9 only when it equals 8
note=level cap = eventFlags+252; a value of 8 is raised to 9 when the extra-orb flag is set
```

### structs.txt (Actor)

Actor has no fields at `$01`, `$3C`, `$3E` (words copied from `entityTable+12/+14` at spawn),
`$3D` or `$64`. Entity_TrySpawn, Object_SetSpritePriority and AnimScript_ExecCmd2Byte print
them as `actors+1/60/61/62/100`. Add the fields once their readers are traced. I did not
trace them, so I give no names here.

Fixed since sampling, no action needed:

- WorldMap_UpdateAltitude `ram_7E009E` (now `lowFlightViewSwitch`).
- Sprite_StreamCharacterTiles `actors+141`.

## 8. Doubtful (could not prove within reasonable reading)

| item | doubt | what would settle it |
|---|---|---|
| 7E:E700 buffer (Actor_CopyFramePieces) | written by a running offset, so not actor 3's `colorCycle`; its reader is unknown | `show.py --refs 7E:E700`–`7E:E7FF`, or an emulator write-watch |
| 7E:0300 / 7E:0302 (Entity_TrySpawn) | `entityTable+10/+11` & $7F × 16: probably spawn x/y in pixels, but the readers are elsewhere | trace the readers, then name e.g. `spawnPixelX/Y` |
| 7E:1058 | 3 writers (Screen_StartFlash, AnimScript cmd $B5, Event_OpScreenEffect), no static reader: a screen brightness/flash level | find the reader (likely the NMI brightness path) |
| 7E:1810 at D0:CBD8 | which of the three scoped names (`iconPaletteOffset`, `rlEntryFlags`, `spColour`) RingMenu_SaveIconPalettes clears | read RingMenu_GetPaletteShadow |
| z:$14 in Actor_LoadEffectColorSet | 6 callers in different scopes; the value is an actor offset, but which scope variable | check what each caller left in z:$14 |
| 7E:000F in FlatMap_ClearVram | set to $FF after the VRAM-clear DMA; `flatNmiWait` is z:$0E, 1 byte | if the NMI reads $0F, widen `flatNmiWait` or name $0F |
| Gfx_ExpandTilesForActor z:$00–$04 | 5 placeholders; roles not established | read the expand loop |
| Fx_StepLucentBeam | X may be clobbered by the phase handler before Fx_AnimateLucentBeam | follow each phase handler's X |
| `mapEntityMode` bit 7 | doubles magic exp in Spell_GainMagicExp, which conflicts with its stated meaning | find the writers of bit 7 |
| Sprite_StreamCharacterTiles extra-tiles loop | would not end if `actors+$8E` were nonzero | check the writers of $8E |
| `DeferNode::freeLink` / `PpuWriteNode::freeLink` | listed at $0 after higher offsets: an overlay or a mistake | add `view=` if it is an overlay |

## 9. What was not checked

- Sound_PlaySong (C3:0198) was read only partly. Its verdict covers the parts read.
- Callee claims were followed only as far as a sampled verdict needed. Callees were not
  audited themselves.
- About 50 sampled routines are tier-2/3 heuristic code. Whether they are code at all was not
  re-checked.
- Data labels and tables were not sampled, only routines, RAM and struct fields. Nor were the
  asset definitions (`db/assets`), consts values, or context.txt D/DB claims, except where a
  listing depended on them.
- The whole-tree raw-ROM checks are heuristics. Their counts are candidates, not defects.
- No build was run. src/ placeholder counts can lag the database by one build.
