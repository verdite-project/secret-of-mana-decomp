# fix2: second-audit fix list applied

Agent fix2, 2026-12-20. Source: docs/handoff/audit2.md (sections 2, 5, 6, 7, 8, 9). I checked
every line against the current listing (`tools/show.py`) before applying it.

Final state: `python tools/build.py --build-dir build/fix2/full --strict-assets` prints MATCH
(SHA-1 8133041a…). `python tools/lint.py` gives `0 error(s), 0 warning(s)` (14016 labels,
2080 RAM symbols, 91 structs, 376 constants).

**Note for the merger.** We share one working tree, so scratch2's commit 3d157fe (merged as
PR #72) already contains part of my item-1 to item-5 edits: the cutscene, menu, text, object,
ai, boot, bosses, combat, magic, sound, system and data lines. The rest are still uncommitted
in the tree:
- the item-6 header corrections in actor, field, magic and party comments.txt
- some operand and ram lines

Nothing of mine was lost. I did not commit anything.

## 1. Section 8: ready-to-apply lines

Applied after checking the code. Every operand line below appears in build/fix2/full/src at its
address (checked with grep after the build).

### Comments

- **cutscene C6:4556 (Mode7Scene_DivideSine).** Result corrected to |sine| × $80 / A: the
  48-bit rol chain runs 24 steps and stops one shift short of × $100.
- **cutscene ram notes.**
  - `sdQuotient`: |value| × $80 / divisor, clamped to $7FFF.
  - `sdDividend`: its bits are shifted out into the remainder, not the quotient.
- **cutscene CC:091D.** "7E:9400" → uiTileStaging.
- **field C1:B5AD (TileAnim2_BuildVerticalWave).** tileAnimSrcFrame ends $400 past the start
  (16 frames × $40).
- **text C0:19C7 (Text_FormatGoldDigits).** Now says 7 goldDigits: up to 6 leading zeros
  blanked, and the last digit always printed.
- **party C0:EE8C (Party_FollowLeader).** The gap doubles for the second follower only when the
  first follower passed the tests this frame.
- **party C0:F124 (Party_ComputeFollowSpeed).** On the zero y-step exit, A is still 16-bit.
- **worldmap C0:8666 (WorldMap_RequestLineUploads entry).** Not pasted, because the audit's
  line is wrong:
  - It says "a new cell of 0 always gives 1". But `bmi` on new − last is tested before
    `cmp #0`, and with N = 0, C = 0 and a new cell ≠ 0 the result is 2.
  - Written instead: 2 when new − last is negative (signed 16-bit); else 1 when new ≥ last
    (unsigned) or the new cell is 0; else 2.
- **object C2:996D (ProjectileColorCycle_Update).** The header now says that the routine frees
  itself when the parent has STATUS_DEAD, and otherwise dispatches through
  ProjectileColorCycle_States by state.
- **sound C3:060A (Sound_SendEchoPreset).** Added: B is the next APUIO0 handshake value, it is
  returned advanced by 2, and the caller sets it with `inc a / xba`. Out: X, Y and P are
  described.
- **menu C7:6F15 and C7:6E91.** Rewritten for the corrected controllerButtonOrder layout.
- **ai C1:1E47 and C1:1E98.** "field $0060" → effectState; "$E0" → EFFECT_MISSILES.

### Operands (new lines)

| file | address | operand |
|---|---|---|
| ai | C1:1E58, C1:1E9D | Actor::effectState |
| ai | C1:1E5B, C1:1EA0 | EFFECT_MISSILES |
| boot | 7E:8DB2, 8DB8, 8DBE | titleGradientSlots +8 / +4 / +0 |
| boot | 7E:8CB2, 8CB8, 8CBE | the same titleGradientSlots lines for Crawl_StopHdma (extra; same pattern) |
| boot | 7E:C2F5, 7E:C32D | rngState |
| boot | 7E:D15C | SOUND_CMD_MUSIC_VOLUME |
| bosses | C2:8739 | SETUPOBJ_DRAW_GRAVITY |
| combat | C0:4588 | ACTOR_KIND_ORB_OR_CHEST\|ACTOR_KIND_NONCOMBAT |
| combat | C0:459A, C0:48AF | ACTOR_KIND_BOSS |
| combat | C0:45CA | .hibyte(STATUS_MOOGLE\|STATUS_PYGMY) |
| cutscene | CC:0925 | .loword(uiTileStaging) |
| magic | C8:EB10 | ~(BUFF_EVADE_UP\|BUFF_EVADE_DOWN\|BUFF_HIT_UP\|BUFF_HIT_DOWN)&$FF |
| magic | C8:EFC0 | .hibyte(STATUS_TRANSFORMED) |
| menu | C7:6E01, C7:6F2C | .loword(controllerButtonOrder-1) |
| object | C2:2802 | .loword(bgPaletteShadow) |

### RAM

- **text `goldDigits` 6 → 7.** The 7th byte, 7E:A13C, had no name in the dialogue scope and no
  references, so nothing overlaps now.
- **menu `controllerOrderWork` deleted.** Every use now reads `controllerButtonOrder+N`. The
  `controllerButtonOrder` note is corrected:
  - +0–3: the picture shown at each position (built by ControllerEdit_BuildOrder).
  - +4: the order being edited (ControllerEdit_Rotate).
  - +8: the copy taken before the edit (ControllerEdit_CopyOrder).

### Structs

- **bosses `Dragon::side`.** 1 = target left of the dragon (or the same x), 0 = right.
- **bosses C2:8BF7 header.** "A = $F030" → `.loword(Dragon_TurnList)`.

### Rejected

- **ai label C1:1153 → `...Copy` (judgement "vague").** Not applied. There are three parallel
  copies (B/C/D), and renaming one would break the set. Left as is.
- **object C2:2841 `.loword(setupScratch)`.** Not applied. scratch2 has since named the cell
  `fadeTargetColours` and the operand already reads that.
- **combat C0:5C2A BattleMsg operand.** Not applied: it is in struct2's lane, and struct2 has
  since added it.

## 2. Section 5 and section 2: coverage

| # | defect | how it was covered |
|---|---|---|
| 1 | Mode7Scene_DivideSine | fixed in item 1 |
| 2 | goldDigits | fixed in item 1 |
| 3 | TileAnim2_BuildVerticalWave | fixed in item 1 |
| 4 | WorldMap_RequestLineUploads | fixed in item 1, with a corrected rule (the audit's own text was wrong) |
| 5 | controllerButtonOrder | fixed in item 1 |
| 6 | Dragon::side | fixed in item 1 |
| 7 | Ai_OpCastSpell | fixed in item 1 |
| 8 | Sound_SendEchoPreset | fixed in item 1 |
| 9 | Party_ComputeFollowSpeed | fixed in item 1 |
| 10 | Party_FollowLeader | fixed in item 1 |
| runner-up | ProjectileColorCycle_Update | fixed in item 1 |
| §2 | uiLoopCount2, TaskRecord context | done in item 5 |
| §2 | struct gaps, missing structs, 39 raw long operands | struct2's lane; not touched |

## 3. Section 6 leftovers

- **C2:18BF `adc #$E000`.** Now `.loword(actors)` (object operands).
- **C1:3134 `adc #$E000`.** Now `.loword(actors)`. The line is in fx operands, because C1:3134
  belongs to the fx module.
- **Field_AnimateObjectsGroup1–3: names kept.** In normal mode they animate object slots 3–5,
  6–8 and 9–11. In mapEntityMode bit 7 each animates only slot 3, 4 or 5 respectively, through
  Object_AnimateOne. So a slot-range name would be false in one of the two modes; ctx4
  rejected such names for that reason. What separates the three is only the field phase they
  run in, and "Group1/2/3" says exactly that.

## 4. Section 7: whole-tree leftovers

- **17 routines with no header: all done.** NOHEAD is now empty.
  - menu: 10 JSL wrappers at C0:2ACB, 2ACF, 2AD3, 2AD7, 2ADB, 2ADF, 2AF2, 2AFA, 2AFE and
    2B02 ("JSL wrapper of X (jsr, rtl); registers as X takes them."), plus C0:2AEA (wrapper of
    Ui_WaitForVblank).
  - system: jump-vector entries C0:0083, 0086, 0089, 008C and 008F ("-> X (reached from
    Stub_X)."), plus C0:009B ("-> Boot_ResetToAlternateFar by jml; does not return").
- **Named ROM addresses cited by number: replaced with names in 18 header lines.**
  - C2:27CE → PaletteFade_StartRow; C2:27E4 → PaletteFade_StepsColors0To3
  - C2:F00C → Dragon_ActionTable; C2:F19C → SetupGfx_PaletteAddrs, Setup_LoadPaletteRow,
    Setup_CopyPaletteRow, Unused_GreyRampColours
  - C0:266D, 267B, 2689, 26A5 → Menu_TileBlocks, Menu_MagicLevelsBlock,
    Menu_WeaponLevelsBlock, Menu_SliderTrackBlock
  - C7:5DF9 → Gfx_ObjTiles_ShadowX1–3; C1:F83C → Gfx_WorldMode7Tiles
  - D9:FD12 → RingMenu_DisableRules; C0:190A "(CA:0000)" → "(bank $CA)"
  - C6:5700: the stray "C6:4A00" dropped; CC:091D → uiTileStaging
  - plus C1:85F1 and the stale `actors+NN` offsets (item 6)
- **15 citations left on purpose** (`build/fix2/audit/checks.py` → checks.txt):
  - C0:E8D7 "C0:E903": a M/X trace note, so the address is the point.
  - C0:3800 "C0:0018–C0:0072": a byte range, not a label.
  - C1:B1D0 "C8:0000 + X": a bank-base read. Map_ScrollPresets is only $80 bytes, and the raw
    long operand is struct2's.
  - C1:003C…C1:00E9 → "C1:0100/0091/0111": the old-copy ranges of the AI interpreter, where
    the number is the point.
- **C2:0F91.** "non-LOW_CELLS objects" → "objects without SETUPOBJ_LOW_CELLS".
- **The 9 prefix wildcards** were left alone, as asked.

## 5. Section 9: doubtful items

- **Ai_TypeTable: the sharing is intended, so no label is wrong.** `AnimTable_Mushboom`
  (D1:4A34) is the byte-5 word of 15 type records (D0:0025, D0:0035, D0:0065, …). Each of those
  records keeps its own attack table (byte 7) and frame lists. The readers use typeRecord+5
  (animation) and +7 (attack) independently. docs/formats/README.md names a shared table after
  its lowest type. I added a `head` comment at D1:4A34 (data/comments.txt) that states the
  sharing.
- **Unused_Kilroy_List07 (C2:D23E): no static reference.**
  - I searched the whole ROM, `.incbin` ranges included, for the bytes 3E D2. There are 14
    hits, none in bank C2 or in the boss list tables (data/graphics_dc.s, bank DC):
    - C1:55A9, C1:55C1 (SetupBg_Blocks tilemap words)
    - C3:4B33, C3:4E0A, C3:4FB2, C3:A143, C3:A73C
    - C4:5220, C4:560C, C5:B013, C5:F841, C5:F858, CF:91AE, CF:923B
  - The Kilroy list tables do not contain List07.
  - This rules out a static reference only; an address computed at run time is not ruled out.
- **`uiLoopCount2` (7E:A176): split into routine-local names.** I deleted the global name and
  added routine-local `in=` names, one per counted thing. Zero uses remain in src.
  - text: `lineGlyphsLeft` (Text_ConvertGlyphsTo2bpp, Text_AddOutline, Text_DrawLineGlyphs)
  - menu: `stripBandsLeft` (Menu_LoadGraphics), `widenTilesLeft` (Menu_WidenTiles),
    `glyphPairsLeft` (Menu_ConvertGlyphsTo2bpp), `cellColumnsLeft` (Menu_FillTileCell),
    `blockRowsLeft` (Menu_DrawTileBlock), `borderTilesLeft` (WindowEdit_CopyPreviewTiles)
- **TaskRecord context: done with a documented form.** The documented `D=Struct` context binds
  the direct page to a struct, which is all this needed; no tool change.
  - New struct `TaskCreateFrame` (boot/structs.txt, size $0E): `$02 newTask` and
    `$04 descriptor of=TaskRecord`.
  - New context `7E:AB0A-7E:AB87 D=TaskCreateFrame` (boot/context.txt).
  - The source now prints `z:TaskCreateFrame::descriptor+TaskRecord::priority` and
    `…::privateSize` instead of `z:$07` / `z:$0C`.

## 6. Recheck of commit d28619f's headers

- **Scope.** I took every `head` line that `git show d28619f -- db/modules` adds or changes:
  301 addresses, mapped to the current routines by address. That makes **267 routines or
  entry groups**, checked one by one against the current listing:
  - In/Out registers and widths
  - flag meanings
  - RAM left at exit
  - caller claims (checked against show.py's caller list)
  - callee claims (checked in the callee)
- **Progress file.** build/fix2/recheck.tsv has one row per group: index, address, routine,
  verdict and what was wrong. All 267 are logged.
- **Result.** **16 of 267 had a false statement.** 3 of these were the audit's own finds,
  fixed in item 1: Party_FollowLeader, Party_ComputeFollowSpeed and
  TileAnim2_BuildVerticalWave. 13 are new. All 16 are corrected.
- **Wording-only fixes.** About 12 more headers were true but cited raw offsets for which a
  field name now exists. I renamed those in place; these are not counted as false:
  - `actors+46` → trailHitMask; `actors+$8D` → trailRestream
  - `actors+19/103` → diagonalMove / aiMoveActive; `actors+99` → dashGaugeFlags
  - `actors+100/98` → aiWaitAnimEnd / aiMoveFrames
  - `actors+78/80/58/59/91/192/104` → contactLatches, charOffsets, pushSpeedX/Y, pushedBy,
    weaponBoxOffset, attackWeaponKind
  - Anim_Scripts+38144 → Gfx_EffectDigitTiles-24

The ten worst corrections:

1. **Actor_SelectMoveAnimation (C0:D482).** The status speed caps were off by one: bit 15
   turns a speed of 3+ into 2 (the header said 3), and bit 2 / bit 10 turn 2+ into 1 (it said
   2). With bit 10 the animation is always 4.
2. **Map_TestActorStep (C1:B93E).** "Property bit 3 = free" holds only when bit 12 is clear.
   With bit 12 set, the `and #$08` sees the zero busy test, so the step always goes to
   Map_TestStepByAxes.
3. **Party_TestObjectContactInRange (C1:CE72).** A solid object blocks only when both gaps are
   0. A pushable one is pushed while a gap remains. An event already recorded this frame blocks
   instead of returning.
4. **Actor_RunAnimScript (C0:F52D).** The text read as "attackAnimTable when actionKind and
   animId bit 7 are both clear". The code uses attackAnimTable when actionKind is set and
   animId bit 7 is clear (and any actionKind also clears diagonalMove).
5. **Object_UpdateScreenPos (C0:E40E).** The shake bits are displayFlags bits 0–1 (bit 0 = x,
   bit 1 = y), not bits 1–2.
6. **Actor_ApplyGroundEffects (C0:D2E0).** The roles were inverted: bits 0/1 zero moveSpeedX/Y
   and cancel bits 2/3 for that axis, and bits 2/3 force the speeds from +$3A/+$3B.
7. **Character_SetPaletteCycle (C1:CA04).** colorCycle+2 gets base+2 and colorCycle+3 gets
   base+1; the header had them swapped.
8. **Party_CheckCharacterContacts (C1:CDCD).** Only the battle-map path shifts
   contactCharacterBit. Skipped slots and the normal-map path return without the shift.
9. **Party_LimitToScreen (C0:D6C8).** "Ends A 8-bit, X 16-bit" is false. X stays 8-bit on the
   path where no margin test runs, and the Move_CancelIfOtherLeavesY tail leaves A 16-bit.
10. **Map_TestTileShapeVertical (C1:BC37).** In the left cells, sub-shapes 5 and 7 block with
    no x/y comparison. The 8/9 slide direction is reversed between the probe tile and the left
    cell.

The others:
- **Sprite_ParseFrame (C0:F645) and the Actor_BuildWeaponPieces box sentence.** The size byte
  is nibble-packed in both forms, not explicit when bit 4 is set.
- **AnimScript_Run (C0:F90B).** Only actionKind $80+ clears chargeGauge.
- **Effect_LoadDigitTiles (C1:85F1).** It cited a stale label expression.

## Renames

- **Labels:** none.
- **RAM:**
  - `controllerOrderWork` (7E:9C00, 4 bytes) removed; its uses now read
    `controllerButtonOrder+N`.
  - `uiLoopCount2` (global, 7E:A176) removed and replaced by the routine-local names
    `lineGlyphsLeft`, `stripBandsLeft`, `widenTilesLeft`, `glyphPairsLeft`, `cellColumnsLeft`,
    `blockRowsLeft` and `borderTilesLeft`.
  - Neither old name appears in db/ or in docs/ (outside the historical hand-offs).
- **Structs:** new `TaskCreateFrame`.

## Database files I changed

- db/global/ram.txt
- db/modules/actor/comments.txt
- db/modules/ai/comments.txt, operands.txt
- db/modules/boot/context.txt, operands.txt, structs.txt
- db/modules/bosses/comments.txt, operands.txt, structs.txt
- db/modules/combat/operands.txt
- db/modules/cutscene/comments.txt, operands.txt, ram.txt
- db/modules/data/comments.txt
- db/modules/field/comments.txt
- db/modules/fx/operands.txt
- db/modules/magic/comments.txt, operands.txt
- db/modules/menu/comments.txt, operands.txt, ram.txt
- db/modules/object/comments.txt, operands.txt
- db/modules/party/comments.txt
- db/modules/ringmenu/comments.txt
- db/modules/sound/comments.txt
- db/modules/system/comments.txt
- db/modules/text/comments.txt, ram.txt
- db/modules/worldmap/comments.txt

Also docs/handoff/fix2.md (this file).

## What I did not check

- **Partly checked in the recheck:**
  - Map_TestTileShapeHorizontal: only the shape constants and the span setup, not every
    branch.
  - The sprite-streaming handlers (C1:95BC–C1:ADFD): the VRAM addresses, counts and repeat
    logic, not every DMA source word.
  - Gfx_ExpandTilesColorSet1/2: only that they do what their vague headers claim; the exact
    bit mappings were not derived.
  - TileAnim2 column shifts going down, and the odd-row mirror: checked by symmetry with the
    up / even variants, which I read in full.
- **Two-tile frame layout.** Some headers describe the frame as side by side (16-pixel rows)
  and others as stacked (an 8×16 column). Which is right depends on the tilemap, which I did
  not trace.
- **Unused_Kilroy_List07.** Only static references are ruled out.
- **The audit's other sampled routines.** I took the audit's word for those that it marked
  right.
- **Other agents' edits.** I did not look at struct2's or scratch2's concurrent edits beyond
  what lint and the build check.
