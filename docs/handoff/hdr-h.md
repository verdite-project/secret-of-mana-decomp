# hdr-h: header check of engine_3, engine_4, engine_5

Every routine and entry header in the three modules was checked against the code and rewritten where needed.
Final checks: `python tools/build.py --build-dir build/hdr-h/full --strict-assets` printed MATCH
(SHA-1 8133041a363e3cc68cedef40b49b6d20d03c505d), and `python tools/lint.py` printed `lint: 0 error(s), 0 warning(s)`.

## Coverage

| module | routines | entries | checked | header changed | written from nothing |
|---|---|---|---|---|---|
| engine_3 | 104 | 15 | 119 | 98 | 20 |
| engine_4 | 75 | 12 | 87 | 79 | 4 |
| engine_5 | 95 | 8 | 103 | 100 | 0 |

The few headers left as they were had been checked and found correct (for example TileAnim_Update, Actor_RestorePalettesOfY,
Unused_Spell_RunEffectOverMenu). Most of the changes complete the header (In/Out registers, M/X widths, RTS/RTL, tail
jumps, named RAM in place of raw addresses).

## False statements

About 60 headers had a false statement (counted from my notes, so this is approximate). The worst:

- Object_SetPaletteOffsets3To5 (was Party_SetPaletteOffsets): said it set "the three characters"; it writes object slots 3-5.
- Menu_CallAndApply: said it "calls the menu (C2:C7DD)"; C2:C7DD is Palette_SwapFadeCopy, and the menu is Stub_RingMenu_Run.
- TileAnim2_Setup: said it "reads records at 7F:8200"; it builds them there from bank C8.
- TileAnim2_BuildWideRight: wrong loop note. The loop ends only when the frame address wraps to $0000, which overwrites bank $7F.
- Spell_LaunchMissiles: said fields are set "on the missile actor"; they are set on the caster.
- Spell_GetEffectBlockOffset: said "tile offset in z:$18 and bank selector"; it returns the offset of a Stats_Spells sub-record.
- Actor_StartActionAnim: said it sets D and DB; it does not.
- Gfx_ExpandTilesForActor: said it picks "by colour set"; it picks by slot (0/3 → Set0, 1/4 → Set1, others → Set2).
- AnimScript_ExecCmdFar: said "A = command, stacked operand"; the high byte of A is the command and the low byte the operand.
- Actor_SidestepHorizontally: said it "tests left and right"; it tests one side and alternates the side with actors+46 bit 0.

Other corrected errors of the same kinds: Oam_AddPieces (y, x → x, y); Actor_SteerAroundObstacle (In X → Y); Map_IsTileSolid
(it returns the complement); Hud_ConvertPercentDigits (three digits, not two); Object_ClearAll (jumps only when mapEntityMode
bit 7 is set); AnimScript_Run (it never returns carry clear); Effect_ExecScriptCommand / Effect_StepScript (command ranges);
Effect_AnimateOnTarget and Effect_MoveOnTarget (they move by their own speed and do not move the target);
Spell_SteerMissilesStep (it takes no Y input; it moves a chain link); Spell_HitAllTargets (that is the path with no
missiles); Gfx_LoadEffectTilesByWord (wrong raw address); Sprite_StreamObjects3To5/6To8/9To11 (frame tiles only);
TileAnim_StepEntry and TileAnim2_StepRecord (what they do in a step); TileAnim2_TransposeTile/TransposePlane (counts);
Menu_RemapSpritePalettes (it does not restore DB); Entity_StorePosition (it stores a layer bit, not facing);
Party_TestObjectContactNear (it branches to the InRange entry; it does not fall into Party_TestObjectContact);
Party_LatchContactBit (narration about an earlier comment removed).

## Renames (engine_3 labels.txt)

- Entity_ClampSpawnWindow → Entity_PositionSpawnWindow (C0:E111): the window wraps; it is not clamped.
- Party_SetPaletteOffsetsFar → Object_SetPaletteOffsets3To5Far (C0:E1A2), and Party_SetPaletteOffsets → Object_SetPaletteOffsets3To5
  (C0:E2A8): both write object slots 3-5, not the characters.
- Locals: C0:DF45 entityModeSkipAi → initPaletteAndMonster; C0:EBE4 showZero → showFull; C0:F6EA paletteFromTile →
  priorityFromValue; C0:F6F2 applyPalette → applyPriority (the bits written are priority bits).

## RAM and operands

- engine_3 ram.txt: added pieceCountUnread (7E:0006, the piece count written by Sprite_ParseFrame / Actor_BuildWeaponPieces /
  Sprite_SetupPieceMorph; no reader found), followLeaderUnread (7E:0012, Party_FollowLeader), mapLoadClearedBlock (7E:CB00, $40 bytes).
  The engine_3 build output has no `ram_7E…` placeholders left.
- engine_5 ram.txt: tileAnimBankUnread (7E:0004, set to $7F before the record loop; TileAnim2_StepRecord reads through DB = $7F).
  7E:0099 now resolves to mapHeaderBit8, defined by hdr-g in engine_2. The engine_5 output has no placeholders left.
- engine_4 operands.txt: C1:8056/8064/8069 now print actor field names (`actors+Actor::animId`, `actors+Actor::actionKind`, `actors+100`).
- mxLevelCap and aiGridCell are defined and mainly used outside these modules, so I left them alone.

## Audit section 8

- ctx4 had already settled 7E:E700, $14 effectActor, 7E:0300/0302 and the Gfx_ExpandTilesForActor $00-$04 items.
- Sprite_StreamCharacterTiles: rejected the audit's doubt that the extra-tiles loop "would not end if actors+$8E were
  nonzero". TAX with 8-bit X tests only the low byte (actors+$8D), and that byte is cleared, so the loop runs once more
  (it streams the last pair again) and ends.
- TileAnim_Update: the header was correct; only the raw 7F:8000 was replaced by tileAnimEntries.

## Not done here / needed in other files

- db/global/ram.txt line 11 (spritePaletteShift): its note names `Party_SetPaletteOffsets` and says "party's sprite palettes".
  It should name Object_SetPaletteOffsets3To5 and say "object slots 3-5".
- docs/modules/engine_3.md line 28 names `Party_SetPaletteOffsetsFar`; it should be Object_SetPaletteOffsets3To5Far.
- The remaining `ram_7E…` placeholders in the generated engine output are in C2 (engine_6/engine_7), outside these modules.
