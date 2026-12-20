# hdr-d hand-off: header check of module_c_2, module_e_2, module_e_3

Scope: every routine header of **module_c_2** (125 routines by the tool's count; the brief said about 147),
**module_e_2** (178; brief about 179) and **module_e_3** (73) checked against its code in address order
(driver, listings and progress files in build/hdr-d/: dump.py, chunks/, progress.txt, progress_e2.txt,
progress_e3.txt, patches c2_a.patch / e2_a.patch / e3_a.patch). Plus the menuSpriteX / menuSpriteY fix in
ui_1 / ui_2.

Build: `python tools/build.py --build-dir build/hdr-d/full --strict-assets` prints MATCH; `python tools/lint.py`
ends `lint: 0 error(s), 0 warning(s)`.

## Counts

| module | routines | header true and complete | corrected | written from nothing |
|---|---|---|---|---|
| module_c_2 | 125 | 44 | 80 | 1 |
| module_e_2 | 178 | 47 | 131 | 0 |
| module_e_3 | 73 | 28 | 45 | 0 |

"Corrected" covers raw addresses replaced by names, In/Out/widths/fall-throughs added and false statements
removed. module_e_2 also: 19 JSL thunk headers lost their raw "JSL D3:xxxx" / "(D3:xxxx)" addresses after
the "stored by" claims were checked in module_e_3. New header: D0:D6BF RingMenu_AppendNothing.

## Headers with a false statement: 52 (16 module_c_2, 29 module_e_2, 7 module_e_3)

Ten worst:
- C1:402F Fx_AllocSprite: "Out: X = FxSprite". With fxSingleSprites = 0 it allocates a group, and that path
  pulls 2 bytes more than it pushed (plx) and cannot return; both callers of Fx_InitSprites set single mode.
- C1:4514 Fx_SubmitRegisterWrite: "persistent or per-frame list"; it always appends to the frame list.
  C1:45E0 Fx_CommitRegisterShadows: "copies to the game's shadow bytes"; it writes fxRegShadows and frees the
  frame list (C1:453C Fx_WriteQueuedRegisters, said to free it, frees nothing).
- C1:3E9C Fx_WriteSpriteToOam: "writes the active sprites in priority order"; it writes one sprite (X).
  C1:4118 Fx_DrawSprite: no Fx_QueueOamUpload call.
- C1:2457 Ai_CheckPartyControl: logic reversed; the caller's test is slot < 3, not the type.
- C1:3C04 Fx_AllocBlocks: "A = size in bytes, carry on failure"; A = number of blocks, failure is X = 0 (audit §7).
- C1:48D9 Fx_Sine: not two's-complement 8.8 but sign-magnitude (high byte $00 / $FF, $0100 / $FF00 = +1 / -1).
  The 16-bit scalers (C1:49EC / C1:4AA8) drop the value's sign at sine +1 / -1 (now stated).
- D3:FCA7 Fx_LucentBeamColourAdd: "In: X = beam"; X = 2 (phase * 2) on entry, so the sound's pan byte comes
  from 7E:0144, not the target x.
- D3:F398 Fx_LaunchBouquetFlowers: "from round 2 on nothing more is launched"; round 2 is a pause, then
  sound $49, angleStep negated (only then, not every round) and launching resumes (struct notes fixed too).
- D0:CB1F RingMenu_BuildPalettes: shadow offsets +$100 / +$180; really +$02 / +$82.
- D0:D7B8 Text_AppendSmallNumber: 0-999 / 0-99 cases reversed.

The rest: module_c_2 D0:C856, D0:CAD6, D0:CBBF, D0:CD2A (bit-0 rule reversed), D0:CD35, D0:CD8E, D0:D0DA,
D0:D397, D0:D66F, D0:D7FD, D0:DB58, D0:DD44, D0:DE29, D9:FD82 inline (Mana Magic rule reversed);
module_e_2 C1:2698 / C1:2C19 / C1:38EA (wrong In registers), C1:280F, C1:2923, C1:2997, C1:2A80, C1:2DB0,
C1:2EEC, C1:302E, C1:356D, C1:36D4, C1:3711 (always returns 0), C1:37E7, C1:386F (no palette), C1:3D8F (OAM
buffer is the fixed oamBuffer), C1:4398 (0-7), C1:4720 (reads X, $FFFF), C1:4761 (registers, no MVN),
C1:4848 (only the first 24 OAM entries, and it reserves them); module_e_3 D3:EB83 (palette computed, never
used), D3:F4F1 (A is not the record), D3:F9B8 (hold when 3 frames are left), D3:FA6F (run length judged
along the new direction, not the other axis), D3:FCD3 (X not the beam on entry).

## Other fixes

- Structs: FxSpriteGroup gains $09 firstOamIndex / $0A groupTimes8 (written by Fx_InitSprites, never read;
  replaces the placeholders ram_7E0009,x / ram_7E000A,x); FxEffectSlot comment (step handlers get Y = the
  slot, end handlers Y = the effect); module_e_3 file header said step handlers get Y = the effect (wrong).
  Raw addresses in struct and ram notes replaced by names; history tags "(was flipBits, review-c)",
  "(ctx-b)" removed.
- Operands: module_e_2 fxRegFrameList / fxRegPersistentList immediates (9 lines); module_c_2 RAM block
  immediates (ringEntrySprites, ringEntryWords, spritePaletteShadow+$80, ringHelpText, esPickedOwner,
  esCursorOwner, spColour).
- Renames: none.

## menuSpriteX / menuSpriteY (ui_1 ram.txt, ui_2 comments.txt)

7E:A159 / 7E:A15A keep the global names menuSpriteX / menuSpriteY for the pixel users (naming cursor, status
flag sprites, action-grid level cursor: the word (x, y)). Routine-local names: menuSpriteRow (A159) /
menuSpriteColumn (A15A) in the 8x8-cell helpers (C7:5EEB-5F4A, ActionGrid_PlaceCharacterSprite,
Menu_PutSprite16x16, Menu_PutSprite8x8, LevelsPage_InitSprites / NextIconPosition / PutIcon);
windowSliderY (A159 as OAM y) in WindowEdit_PlaceSliders; shownSkillNibble (A15A as a value) in
WeaponLevels_PutLevel / ActionGrid_Init. The headers that explained the swap now use the new names.

## Audit items

- §7: C1:3C04 Fx_AllocBlocks applied after checking; D0:CBA2 / D0:CD8E fall-through lines, D0:C8AA / D0:C8E4
  operands and the D0:CEDF "RingMenu_Sound" wildcard applied.
- §8: 7E:1810 at D0:CBD8 settled as spColour (operand). Fx_StepLucentBeam X clobber settled: every phase
  handler leaves X = the beam, so Fx_AnimateLucentBeam gets the right X (but see Fx_LucentBeamColourAdd).

## For others (not my files)

- db/assets: `Unused_Sprites16x16` (D2:C680) is read by RingMenu_UploadFrameTiles; the name is wrong.
- module_c_1 ram note of savedIconPalettes says spritePaletteShadow+$100 / +$180; the copies are at +$00 / +$80.

## Not checked

Data tables between routines were not reviewed beyond the headers they carry (C1:3B2E Fx_SpellKindHandlers
and D3:FD05 Fx_LucentBeamPhaseHandlers were). Nothing was run in an emulator.
