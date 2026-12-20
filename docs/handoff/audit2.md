# Second naming and comment audit (agent "audit2", 2026-12-20)

This is an independent re-measurement after the header pass, the RAM-name pass, the data-label
pass and the subsystem relayout. I did none of that work. I used the first audit's categories
and verdict definitions (docs/handoff/audit.md §2), so the numbers compare directly. The
database and `tools/show.py` were the reference; src/ was read only for whole-tree counts.

Scripts and raw results are in `build/audit2/`:

| file | contents |
|---|---|
| `sample.py`, `sample.txt` | the sampler and the sample |
| `lst/` | the 160 listings |
| `verdicts.txt` | one line per routine |
| `tally.py` | the tally |
| `divsim.py` | simulation of Mode7Scene_DivideSine |
| `checks.py`, `checks.txt` | whole-tree checks; first-audit script plus the asset data labels |
| `placement.py`, `placement.txt` | file placement |
| `docmods.py`, `docmods.txt` | module docs |
| `dups.py` | duplicate head lines |
| `owner.py`, `acttab.py`, `scrtab.py` | data-label checks |

`build/audit2/listings/` is an early, oversized dump. Deleting it was blocked, so it is left in
place. It is harmless and can be removed.

## 1. Sample

- **Seed 20261221.** 160 routines, stratified over the 19 modules that have routines (`data`
  has none). Allocation is proportional to routine count, with at least 4 per module, and the
  first audit's 160 routines are excluded. Population: 3,488 routines.
  - Per module: system 6, text 7, menu 12, combat 8, ringmenu 10, shop 4, worldmap 8, field 10,
    party 6, actor 7, ai 12, fx 9, magic 7, event 6, object 13, bosses 15, sound 4,
    cutscene 5, boot 11.
- **20 RAM symbols** (population 1,684) and **10 struct fields** (population 739), each
  checked through all of its users.
- **30 labels inside decoded data**, from `db/assets/labels/*/labels.txt` (population 1,837).
  The draw covered 1 misc, 26 setup (5 anim scripts and 21 boss action and attack lists) and
  3 anim labels.

## 2. Verdicts (n = 160 routines)

The interval is the 95% Wilson interval.

| category | now: verdicts | now: defect rate | first audit: defect rate |
|---|---|---|---|
| name | 159 R, 1 V | **0.6%** [0.1–3.5] | 2.5% [1.0–6.3] |
| header comment | 152 R, 5 E, 2 I, 1 X | **5.0%** [2.6–9.6] | 21.9% [16.2–28.9] |
| – error | 5 | 3.1% [1.3–7.1] | 4.4% |
| – incomplete | 2 | 1.2% [0.3–4.4] | 12.5% |
| – missing | 1 | 0.6% [0.1–3.5] | 5.0% |
| local labels | 80 R, 80 none | **0.0%** [0.0–2.3] | 0.6% |
| operands | 143 R, 17 D | **10.6%** [6.7–16.4] | 15.6% [10.8–22.0] |
| inline comments | 2 R, 157 none, 1 C | **0.6%** [0.1–3.5] | 0.6% |
| routine with any defect | 26 | **16.2%** [11.3–22.7] | 33.8% [26.9–41.4] |

The 17 operand defects break down as follows:

- 12 are named things printed raw:
  - 8 RAM or ROM addresses, or constants without a dedicated tag.
  - 4 flag constants (`[const]`).
- 1 is a raw bank-C0 base address, `[rom-bank]`.
- 2 are `[struct-gap]`: Actor has no field at `$13` / `$67`.
- 2 are `[struct-missing]`: there is no struct for the weapon-trail record or for the entity
  record.

Counting struct gaps and missing structs as separate work, not as operand defects: operands
are 13 = 8.1% [4.8–13.4] and any-defect routines 23 = 14.4% [9.8–20.6].

**Did the header pass introduce errors?** Yes, a few. Of the 5 header errors and 1 inline
contradiction in the sample:

- **4 were introduced by the header-check commits** (`git log -G`):
  - TileAnim2_BuildVerticalWave, Party_ComputeFollowSpeed and Party_FollowLeader, in d28619f
    "Header check: engine_3, engine_4, engine_5".
  - The WorldMap_RequestLineUploads entry comment, in fe4a428.
  - Two of these are minor (see §5).
- **2 are older and survived the pass:**
  - Mode7Scene_DivideSine, from f75f0dd.
  - Text_FormatGoldDigits, from f5823e7.

The header-error rate itself barely moved: 4.4% → 3.1%, and the intervals overlap. The big
gains are in completeness and coverage.

### RAM and struct samples

| sample | right | defective |
|---|---|---|
| 20 RAM symbols | 18 | 2 = 10% [2.8–30.1] |
| 10 struct fields | 9 | 1 = 10% [1.8–40.4] |

The first audit found 30 of 30 right. Defects:

- **`controllerButtonOrder`** (menu ram, 7E:9C00, 12 bytes) — error.
  - The note says "+4 = copy before the edit, +8 = second copy". ControllerEdit_Rotate copies
    +8..+11 into +4..+7 and then swaps inside +4, and ControllerEdit_FindConfig calls +4 "the
    edited order". So +4 is the edited order and +8 is the pre-edit copy.
  - The same bytes also carry a second name, `controllerOrderWork` (7E:9C00, 4 bytes, same
    scope). docs/database.md treats one address with two names as an error, but lint does not
    flag it because the sizes differ.
  - Its note "(indexed 1-4)" is misleading: the offsets are 0–3, and the code reads
    `controllerOrderWork+3,x` up to +7, past its declared size.
- **`uiLoopCount2`** (global ram, 7E:A176) — vague (judgement). It is a content-free numbered
  counter reused as a loop count by six or more menu draw and screen routines.
- **`Dragon::side`** (bosses structs line 136) — error. The note says "0 = target left of the
  dragon, 1 = right". Dragon_TestTurn stores 1 when mapX − target.x ≥ 0, so 1 = target left
  (or the same x) and 0 = right. The routine's own header has it right.

The other 18 RAM symbols are right:

- sky2ScrollStep, stepCellProps, cameraStepY, layer1PixelHeight
- setupOamHighBitCopy: write-only; only 2 writes, verified
- gdItem
- adHitPercent: read through Math_MulPercent's mpPercent alias
- rwCurrentType, bgPaletteShadow, shopMode, esCursorOwner, savedLastRings, windowClearStep,
  widenBytesLeft, blockColumnsLeft, choiceStartColumn, actors, irisSparkles

The other 9 struct fields are right:

- TaskRecord::priority. It is right, but no code uses the name: Task_Create copies the
  descriptor to its stack frame and reads raw `z:$07` / `z:$0C`. A `struct=TaskRecord`
  context on that frame would print it.
- ManaBeast::phase, TileAnim2WordUpload::vram2, SprGroup::inUse, Actor::statusApplied,
  Actor::statusTickCounter, TaskBlock::savedStack, FxFireball::historyIndex,
  FxLucentBeam::direction.

## 3. Per module (routines with any defect)

The modules were re-partitioned, so there is no per-module before figure to compare.

| module | n | defective | module | n | defective |
|---|---|---|---|---|---|
| system | 6 | 0 | object | 13 | 2 |
| text | 7 | 1 | bosses | 15 | 1 |
| menu | 12 | 2 | sound | 4 | 1 |
| combat | 8 | 3 | cutscene | 5 | 2 |
| ringmenu | 10 | 0 | boot | 11 | 3 |
| shop | 4 | 0 | magic | 7 | 2 |
| worldmap | 8 | 1 | event | 6 | 1 |
| field | 10 | 2 | fx | 9 | 0 |
| party | 6 | 2 | ai | 12 | 2 |
| actor | 7 | 1 | | | |

- Combat (3/8) and boot (3/11) are worst, and all of their defects are raw operands.
- Party's 2/6 are both header errors that the header pass introduced (minor).

## 4. Data-label sample (30)

**30 of 30 right** (0% [0.0–11.4]). For each label I checked the table that references it and
the code that indexes that table.

- **Boss action labels (13).**
  - Every one is referenced only from its own boss's `<Boss>_ActionTable`.
  - The number in the name is the first table index that points to it. `acttab.py` found no
    sampled label whose number disagrees.
  - Later indexes repeat the same target, which is why the table-wide "mismatch" count looks
    high.
- **Attack lists (8).**
  - Each is referenced from its own boss's list tables (in data/graphics_dc.s) or loaded
    directly in its own boss's choose routine: Minotaur_ChooseAttack,
    MechRider_ChooseAttackThird.
  - The boss routines index those tables as their headers say.
- **SetupAnim_Script027/176/177/333/371.** Entries of SetupAnim_ScriptTable. Table index i
  points to Script(i+1); entry 0 is the table base. This is consistent, but it is 1-based
  decimal while action labels are 0-based hex (style, not counted).
- **WorldMap_FlammiePart5Backward.** Entry 23 of WorldMap_FlammieFramePtrs:
  - WorldMap_DrawFlammiePart5 reads `+$28` (part 5 × 8) plus `flammiePose`.
  - `flammiePose` = 6 on the backward path.
  - So the part and the role are right.
- **Pieces_WeaponSet32.** Entry 32 of Pieces_Weapons.
- **FrameList_Iffish and FrameList_ChobinHood.** In Ai_TypeTable, next to the same monster's
  AnimTable_ and AttackTable_. In both places the record pairs `AnimTable_Mushboom` with
  `AttackTable_ChobinHood`, so check that this pairing is intended (doubtful, §9).
- **Unused_Kilroy_List07.** No reference by name anywhere in src/ or db/. Kilroy's list tables
  are all `.addr` lines that do not include it.
  - Not checked: a raw `$D23E` word inside an `.incbin` range elsewhere.

## 5. The ten most serious defects now

1. **Mode7Scene_DivideSine (C6:4556)** — the header and the `sdQuotient` note give the result
   as |sine| × $100 / A, but it is |sine| × $80 / A.
   - The 48-bit rol chain (quotient : dividend : remainder) runs 24 steps and never rotates
     the last quotient bit in.
   - `build/audit2/divsim.py` reproduces the loop: $0100/$0100 gives $0080, and $1234/$0321
     gives $02E8.
   - The `sdDividend` note "shifted out into the quotient" is backwards: the bits go into the
     remainder.
2. **Text_FormatGoldDigits (C0:19C7)** — the header says "the 6 goldDigits". The code encodes
   7 digit bytes (up to 6 leading zeros blanked, and the 7th is always printed).
   - Gold_ToDecimal (C7:54DB) writes 7 digits.
   - So `goldDigits` (text ram, 7E:A136) is declared one byte short: size 6, should be 7.
3. **TileAnim2_BuildVerticalWave (C1:B5AD)** — introduced by the header pass. The header says
   `tileAnimSrcFrame` "is left at the start of the frames".
   - The routine restores the start (pla) and then adds $40 sixteen times, so it ends at
     start + $400.
   - TileAnim2_TransposeTile does not write it.
4. **WorldMap_RequestLineUploads (entry comment at C0:8666)** — introduced by the header
   pass. The comment says "2 = it shrank (or the new cell is negative)".
   - `bmi` tests N from the `cmp`, i.e. the sign of new − last. `sta` sets no flags. Example:
     new $FFF8 after last $FFF0 gives 1.
   - A new cell of 0 always gives 1, because `ldx #$01` comes before `cmp #0`.
5. **controllerButtonOrder / controllerOrderWork (menu ram)** — the note swaps the roles of +4
   and +8, and the same bytes carry two names. See §2.
6. **Dragon::side (bosses structs)** — the note is reversed. See §2.
7. **Ai_OpCastSpell / Ai_OpCastSpellOnGroup (C1:1E47, C1:1E98)** — the headers say "field
   $0060" and "$0060 tests".
   - The operand prints `lda a:$0060,y` / `cmp #$E0`. These are `Actor::effectState` and
     `EFFECT_MISSILES`.
   - The reader has to decode the effect test by hand.
8. **Sound_SendEchoPreset (C3:060A)** — the header omits that B, the high byte of A, is the
   next APUIO0 handshake value.
   - The routine sends it and returns it advanced by 2.
   - The caller sets it up with `inc a / xba`. Without that line the routine cannot be called
     correctly.
9. **Party_ComputeFollowSpeed (C0:F124)** — introduced by the header pass, minor.
   - The header says "Returns A/X 8-bit".
   - On the zero-y-step exit (`bmi`/`beq @done` from 16-bit code) A is still 16-bit.
   - It is harmless today because both callers do `rep #$30`.
10. **Party_FollowLeader (C0:EE8C)** — introduced by the header pass, minor.
    - The header says "The gap doubles for the second follower".
    - `@widenGap` is reached only on the first follower's path. When the first follower is
      busy, inactive or moving, the second follower keeps the $40 gap.

Runners-up:

- ProjectileColorCycle_Update (C2:996D) has a one-line header. It does not say that the
  routine frees itself when the parent is dead, or that it dispatches by state.
- The 39 raw long operands into ROM banks, unchanged since the first audit (§7).

## 6. First-audit findings: fixed or not

| item | fixed | still there | worse |
|---|---|---|---|
| §4 ten most serious | 10 | 0 | 0 |
| §7 comments.txt (13 headers) | 13 | 0 | 0 |
| §7 raw-address citations (8 sample headers) | 8 | 0 | 0 |
| §7 labels.txt (4 lines) | 1 (`checkSlot8`) | 3 (`Field_AnimateObjectsGroup1–3`, judgement "vague") | 0 |
| §7 operands.txt (20 lines) | 18 | 2: `C2:18BF`, `C1:3134` still `adc #$E000` | 0 |
| §7 ram.txt (11 names) | 11 (some under other names, e.g. `tileAnimEntriesLeft`, `objectBearing`, `drawPieceCount`, `worldPartyFramePieces`) | 0 | 0 |
| §7 mxLevelCap note | 1 | 0 | 0 |
| §7 Actor struct gaps | $01 documented (always 0, unread); $3C–$3F named (`spawnPlacement`, `spawnTypeId`, `objectEvent`) | $62–$64: 18 raw `actors+100` (src/actor/animation.s, anim_script.s) | 0 |

I re-read every rewritten top-ten header against its code. All are now right, including the
new claims that the first audit did not supply:

- Effect_RestoreTargetState: "X and Y preserved; ends A 16-bit".
- Actor_CopyFramePieces: "X and Y come back + $10".
- Aegagropilon_MarkHitOnTarget: its claim about SetupObj_MarkHitOnTarget, checked in that
  routine.

One first-audit fix line was itself wrong, and the fixers corrected it:

- §7 said 7E:B0E8 (Mem_FreeOwnedBy) has "X preserved".
- The routine pops the saved X into nothing (`pla pla`), and the scan leaves X = 0.
- The header now says "Out: X = 0 (not preserved)", which is right.

## 7. Whole-tree checks (before = first audit §5, after = `build/audit2/checks.txt`)

| check | before | after |
|---|---|---|
| names breaking the naming guide | 2 (asset `_b` labels) | 2 (same: `ScriptedObj_Data_b`, `Pieces_Caster_b`) |
| struct fields out of offset order (no `view=`) | 3 | **0** |
| `…PartN`, code labels | 22 | 22 (unchanged: `Gfx_MapTiles*PartN`, `WorldMap_DrawFlammiePart0–5`) |
| `…PartN`, including the new data labels | — | 118 (96 more from data labels, e.g. `AegagropilonPart_AnimByActionPart0/1`, the Flammie frame parts; most are real part numbers) |
| `…Temp` / `…Scratch` RAM | 16 | 16 (unchanged: `apTemp`, `bossTemp`, `boxScratch`, `setupScratch`, `uiTemp2` …; plus `Lz_CopyLoopTemplate`, a false hit) |
| routines with no header | 189 of 3,648 (5.2%) | **17 of 3,648 (0.5%)**: system 6, menu 11; 11 are far wrappers / jump vectors; the 6 others are the `Jump_*` vector entries at C0:0083–C0:009B |
| comments naming a label that does not exist | 12 | **0 real**: the 9 hits are all prefix wildcards (`Party_EnterFrom…`, `Sprite_StreamObjectN…`, `Move_CancelIfOtherLeaves…`) |
| comments naming a constant that does not exist | 5 | 1 (C2:0F91 "non-LOW_CELLS", meaning `SETUPOBJ_LOW_CELLS`) |
| comments naming a non-existent `Struct::field` | 0 | 0 |
| header lines citing a named ROM address by number | 427 | **33** |
| `ram_7E…` placeholders in src/ | 664 operands, 163 distinct | **0** |
| raw long operands into ROM (`f:$C00000,x` …) | 39 | **39 (unchanged)**: 8 in combat/character.s, 6 in shop/shop.s, 4 in ringmenu/entries.s, 4 in worldmap/roaming.s … |
| raw bank-less absolute `$8000–$FFFF` | 7 | 2 (`lda a:$8400,y` ×2, worldmap) |
| raw `jsr $0B00` | 1 | 0 |
| 16-bit immediates next to a bank immediate (heuristic, not a defect count) | 65 | 59 |
| duplicate head lines (new check) | — | 0 |

Examples of the 33 remaining address citations:

- C0:E8D7 "C0:E903" (`active`).
- C0:3800 "C0:0018" / "C0:0072" (Stub_ entries).
- C6:5700 "C6:4A00" (WorldMap_Sky2Columns).
- C1:B1D0 "C8:0000" (Map_ScrollPresets).
- C0:266D, C0:267B, C0:2689: Menu_TileBlocks and others by address.

### File placement (new)

`placement.py` takes each routine's name prefix and finds the module that holds most routines
with that prefix (its "home", counted only when the home has at least 3). It then counts the
routines that sit in a file of a different module: 272 routines in 58 files.

The two far-call files (system/far_calls_c0.s 50/52, far_calls_c1.s 14/17) and the `…Entry`
thunks in combat/update.s are misplaced by design. Leaving those out, these are the ten files
where a reader is most likely to look in the wrong place:

| # | file | routines with another subsystem's prefix | where a reader would look |
|---|---|---|---|
| 1 | ringmenu/entry_text.s | 13/21: `Text_Append*` ×7, `Math_Divide`, Shop number helpers ×5 | text/, shop/ |
| 2 | ringmenu/main.s | 8/55: `Shop_OpenBuy/Sell/Forge`, `Shop_Close`, their `…Entry` | shop/ |
| 3 | magic/effects.s | 17/44: `Stub_Actor_*`, `Stub_Gfx_ExpandTiles*`, `Stub_AnimScript_ExecCmdFar`; also `Map_DrawScreenFarResetDP` | actor/, field/ |
| 4 | field/spawn.s | 7/17: `Object_InitPaletteAndMonster`, `Object_SetSpritePriority`, `Object_Remove`, `Object_InitMonsterFar` | actor/ |
| 5 | party/map_entry.s | 7/19: `Actor_ReadGroundTile`, `Actor_StartAiIfUncontrolled`, `Object_LoadTypeRecord` | actor/ |
| 6 | worldmap/hdma.s | 7/9: `Map_InitMarkerSprites`, `Map_UploadMarkerTilePlane0/1`, `Oam_InitBuffers`, `Oam_DmaBuffer` | field/, actor/ |
| 7 | ai/actions.s | 5/7: `Menu_ApplyResult`, `Menu_ApplyItemResult`, `Menu_ApplySpellResult`, `Menu_StartItemEffect`, `Menu_ReloadCharacterWeapon` | menu/ |
| 8 | party/frame.s | 6/10: `Hud_DivideBy10`, `Hud_ConvertPercentDigits`, `Sprite_ParseFrameFar`, `Actor_StepPaletteCycle`, `Palette_RotateColours` | field/, actor/ |
| 9 | field/main_loop.s | 6/16: `Actor_StartAttack(Far)`, `Actor_StartSwing(Far)`, `Actor_SetPaletteCycleOn` | actor/ |
| 10 | combat/items.s | 5/16: `Math_MulPercent(Far)`, `Math_Mul8x16(Far)`, `Party_InitNewGame` | object/ (Math_), party/ |

Also worth knowing:

- The `bosses` module has no `src/bosses/` directory: its files are under
  `src/object/bosses/`.
- `src/object/aegagropilon.s` belongs to module `object`, although every other boss is in
  `bosses`.
- The boss list tables (`Minotaur_NearAttackLists1` …) live in `src/data/graphics_dc.s`, which
  data.md calls the "boss constant pool".
- Other single misplacements:
  - shop/shop.s: `Inventory_RemoveEntry`, `RingMenu_RequestTextRedraw`.
  - menu/file_slots.s: `Status_DrawCharacter1Sprite`.
  - ai/interpreter.s: `Fx_*DarkForceThunk`.
  - system/joypad.s: all five `Joy_*`, whose prefix home is boot.

Either rename these to their file's subsystem or move them with db/modules.txt ranges. That is
a relayout decision, so I give no database lines.

### docs/modules/*.md (new)

The check covered all 20 module docs. Each describes the module it is named for.

- Old placeholder module names (`engine_N`, `module_x_N`, `ui_N`, `object_N`): **none**. The
  word "engine" appears only as plain English ("the Fx engine", "the dialogue window engine").
- `src/…` paths that do not exist: **none**.
- Names that do not exist: **none real**. The 14 hits are wildcards (`Ai_Find…`,
  `TileAnim2_BuildWide*`, `RingMenu_Sound*`, `<Boss>Part_Update`, `Fx_Start<Effect>Thunk`).
- Coverage gaps, minor:
  - data.md gives ranges (`map_pieces_cc.s … map_pieces_cf.s`) rather than every file.
  - object.md does not list `bosses/*.s`; bosses.md does.
  - sound.md lists the `spc/` directory, not its files.

## 8. Fix list (ready-to-apply lines)

"Replace head" means: delete the existing `head` lines at that address, then add these.

### db/modules/cutscene/comments.txt

```
# Mode7Scene_DivideSine - replace head. Evidence: 24 rol steps, last quotient bit never shifted in (build/audit2/divsim.py: $0100/$0100 -> $0080)
C6:4556 head Out: A = sceneMathValue (sine) divided by A (sign of the sine kept, positive results
C6:4556 head   capped at $7FFF); 24-step long division of |sine| * $80 by A (the 48-bit rol chain
C6:4556 head   stops one shift short of * $100). sceneMathValue kept, X = 0. A 16-bit.
```

### db/modules/cutscene/ram.txt (replace the notes of lines 31-32)

```
7E:0034 2 sdQuotient             scope=sceneDivide note=output: |value| * $80 / divisor, clamped to $7FFF
7E:0036 2 sdDividend             scope=sceneDivide note=|value|, shifted out into the remainder
```

### db/modules/field/comments.txt

```
# TileAnim2_BuildVerticalWave - replace the third head line. Evidence: pla restores the start, then 16 x adc #$40 in @transposeLoop
C1:B5AD head tileAnimSrcFrame ends $400 past the start (16 frames x $40); callers that need the start must reload it.
```

### db/modules/text/comments.txt and ram.txt

```
# Text_FormatGoldDigits - replace head. Evidence: skip loop blanks up to 6 zeros, @putDigit runs to index 6; Gold_ToDecimal writes 7
C0:19C7 head Encodes the 7 goldDigits into goldText (up to 6 leading zeros as spaces $80, the last digit
C0:19C7 head   always printed, digits $B5+) and appends the zero-terminated suffix at Text_StatusScreen+798.
```
```
# text ram.txt line 7 - size 6 -> 7. Evidence: Gold_ToDecimal C7:54DB stores 7 digits (7E:A136-7E:A13C)
7E:A136 7 goldDigits              scope=dialogue note=7 decimal digits of the gold amount, most significant first (Gold_ToDecimal)
```

### db/modules/party/comments.txt

```
# Party_ComputeFollowSpeed - replace the last head line. Evidence: bmi/beq @done taken from 16-bit code when the y step is 0
C0:F124 head Out: followSpeed (x byte, y byte, sign-magnitude), carry set. X 8-bit; A 8-bit except on the zero y-step exit (A still 16-bit).
# Party_FollowLeader - replace the last sentence of the 8th head line. Evidence: @widenGap is reached only from the first follower's path
C0:EE8C head it steers instead (Actor_SteerAroundObstacle). The gap doubles for the second follower only when the first follower took a follow step this frame.
```

### db/modules/worldmap/comments.txt

```
# WorldMap_RequestLineUploads - replace head lines 2-3. Evidence: bmi after cmp tests the sign of new - last; ldx #$01 precedes cmp #0
C0:8666 head lastCellY (and updates those): 2 when new - last cell is negative as a signed 16-bit value, else 1 (a new
C0:8666 head cell of 0 always gives 1). In: X = Y = 0 (stored unchanged when the cell is the same). Out: X = column request,
```

### db/modules/object/comments.txt

```
# ProjectileColorCycle_Update - add to head (judgement: incomplete). Evidence: status bit 15 test -> Projectile_FreeOrphan; state dispatch table
C2:996D head In: X = self. Frees itself (Projectile_FreeOrphan) when the parent's status bit 15 (dead) is set; otherwise
C2:996D head runs ProjectileColorCycle_States by state.
```

### db/modules/sound/comments.txt

```
# Sound_SendEchoPreset - add to head. Evidence: caller sets B with inc a / xba; B sent as the APUIO0 handshake at each send
C3:060A head In: B (high byte of A) = next APUIO0 handshake value; returned advanced by 2. Out: X = preset index * 4.
```

### db/modules/menu/comments.txt

```
# Menu_RenderTextLineFar - add (no header). Evidence: jsr Menu_RenderTextLine / rtl; caller MenuText_Render jsl
C0:2ADB head Far wrapper (jsl) of Menu_RenderTextLine.
```

### db/modules/ai/comments.txt

```
# Ai_OpCastSpell - replace head line 2. Evidence: lda a:$0060,y / cmp #$E0 = Actor::effectState / EFFECT_MISSILES
C1:1E47 head not confused and its effectState is not EFFECT_MISSILES: aiAction = AI_ACTION_CAST, aiActionArgs
# Ai_OpCastSpellOnGroup - replace head line 3 (same evidence)
C1:1E98 head enough MP the confusion / effectState tests are skipped, without enough MP the cast
```

### db/modules/ai/operands.txt

```
C1:1E58 Actor::effectState
C1:1E5B EFFECT_MISSILES
C1:1E9D Actor::effectState
C1:1EA0 EFFECT_MISSILES
```

### db/modules/ai/labels.txt (judgement: vague)

```
# Evidence: identical copy of Ai_OpJnotTargetBHorizontal; the header already explains the pairing
C1:1153 routine Ai_OpJnotTargetBHorizontalCopy
```

### db/modules/boot/operands.txt

```
7E:8DB2 .loword(titleGradientSlots+8)
7E:8DB8 .loword(titleGradientSlots+4)
7E:8DBE .loword(titleGradientSlots)
7E:C2F5 .loword(rngState)
7E:C32D .loword(rngState)
7E:D15C SOUND_CMD_MUSIC_VOLUME
```

### db/modules/bosses/operands.txt

```
C2:8739 SETUPOBJ_DRAW_GRAVITY
```

### db/modules/combat/operands.txt

```
C0:4588 ACTOR_KIND_ORB_OR_CHEST|ACTOR_KIND_NONCOMBAT
C0:459A ACTOR_KIND_BOSS
C0:45CA .hibyte(STATUS_MOOGLE|STATUS_PYGMY)
C0:48AF ACTOR_KIND_BOSS
```

The `|` in these lines must go into the file directly: the `python` wrapper mangles it on a
command line.

BattleMsg_PutString C0:5C2A (`lda f:$C00000,x`) wants a base label for its string bank, or a
comment. I did not trace which table the X offsets point into, so I give no expression.

### db/modules/cutscene/operands.txt

```
CC:0925 .loword(uiTileStaging)
```

### db/modules/magic/operands.txt

```
C8:EB10 ~(BUFF_EVADE_UP|BUFF_EVADE_DOWN|BUFF_HIT_UP|BUFF_HIT_DOWN)&$FF
C8:EFC0 .hibyte(STATUS_TRANSFORMED)
```

### db/modules/menu/operands.txt

```
C0:2EAF SRAM_LAST_SLOT
```

### db/modules/object/operands.txt

```
C2:2802 .loword(bgPaletteShadow)
C2:2841 .loword(setupScratch)
C2:18BF .loword(actors)
C1:3134 .loword(actors)
```

The last two are the first audit's still-open lines. Check that C1:3134 belongs to a module
whose operands file the build reads.

### db/modules/menu/ram.txt

```
# controllerButtonOrder - replace note (line 81). Evidence: ControllerEdit_Rotate copies +8..+11 to +4..+7 then swaps in +4; ControllerEdit_FindConfig: +4 = edited order
7E:9C00 12 controllerButtonOrder scope=controllerEdit note=+0-3 button picture (0-3) shown at each of the 4 positions (built by ControllerEdit_BuildOrder); +4 = the order being edited; +8 = copy before the edit
# controllerOrderWork (line 49) - delete: same address, same scope; the code reads it as controllerButtonOrder+0..+7
```

### db/modules/bosses/structs.txt

```
# Dragon line 136 - replace note. Evidence: Dragon_TestTurn: mapX - target.x >= 0 -> 1
  $7E 2 side                  # 1 = target left of the dragon (or same x), 0 = right; a change returns the turn list (Dragon_TestTurn)
```

### Structural work (no ready lines: readers not traced)

- **Actor fields:**
  - `$13`: Event_OpWalk C1:EF0F.
  - `$62–$64`: 18 raw `actors+100`.
  - `$67`: Event_OpWalk C1:EF23; Party_FollowLeader C0:EF62 and C0:EFD8.
- **A struct for the 16-byte weapon-trail record:** every WeaponTrail_* prints
  `weaponTrails+N`.
- **A struct for the entity record:** Entity_StorePosition and Entity_TrySpawn print
  `entityTable+N`. Entity_TrySpawn's header already documents bytes 2, 7, 10–15.
- **`uiLoopCount2`:** split it into per-routine `in=` names (judgement).

## 9. Doubtful items

| item | doubt |
|---|---|
| Ai_OpJnotTargetBHorizontalB "vague" | A judgement. The header explains it, and any rename is cosmetic. |
| ProjectileColorCycle_Update "incomplete" | A judgement. "Handler of kind 27" is short, but the omitted facts are a self-free and a state dispatch, not a register input. |
| Ai_TypeTable record pairing `AnimTable_Mushboom` with `AttackTable_ChobinHood` | Could be intended (shared animations) or a mislabelled table. I did not trace the reader. |
| Unused_Kilroy_List07 | Unreferenced by name. A raw word inside an `.incbin` elsewhere was not searched. |
| Party_ComputeFollowSpeed / Party_FollowLeader errors | Real but minor: no caller is affected today. |
| 39 raw ROM long operands | Most are `bank<<16 + X` reads of whole-bank tables. Whether each needs a label or only a comment is a policy question. |
| TaskRecord fields | Right, but unused by name (no struct context on Task_Create's frame). |

## 10. What I did not check

- Routines outside the sample, except for the whole-tree counts.
- Inline comments: 157 of 160 sampled routines have none, so that rate has little power.
- Whether the header pass's 2,200 completions are complete in every case. I measured only
  the sample.
- Callers of sampled routines beyond what each verdict needed.
- The fx and ringmenu modules had no sampled defects, but n = 9 and n = 10 are small.
- I did not build, so src/ may lag the database by one build.
- I did not verify that every ready-to-apply operand line reproduces the bytes. The build
  applies a line only if it does.
- RAM names and placement of the SPC driver (`src/sound/spc/`, hand-maintained).
