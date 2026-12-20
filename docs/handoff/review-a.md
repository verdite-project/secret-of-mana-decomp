# review-a: independent name review of engine_1 to engine_7

I checked the names against the code, not against the header comments. Where a summary was
not enough, I read the routine with `tools/show.py` and checked run-time facts against
`build/emu/coverage/merged.cov.tsv`. Final state: `python tools/build.py --build-dir
build/review-a` prints MATCH and `python tools/lint.py` ends `0 error(s), 0 warning(s)`.

## Tally per module

The counts are approximate. "Confirmed" means the name matches the body. Routines with a
specific claim (a formula, a state, a game concept) got a full read. Trivial helpers got a
quick read.

| Module | Confirmed | Renamed | `loc_`/`sub_` named or merged | Comments corrected or added | Could not decide |
|---|---|---|---|---|---|
| engine_1 | ~100 | 0 | 4 entries | 1 (WorldMap_HandleButtons) | 0 |
| engine_2 | ~110 | 1 | ~8 | 3 + mapFrames scope | 0 |
| engine_3 | ~115 | 1 | 4 entries | 2 | 0 |
| engine_4 | ~95 | 1 | 2 entries | 3 | 1 (C1:8380) |
| engine_5 | ~110 | 1 | 1 entry | 7 | 2 (C1:BC2C, C1:CAE7) |
| engine_6 | ~140 | 0 | 15 `sub_` names | ~8 + 6 headers on automatic names | 6 (F1BE, F29C, F2AC, FAAF, E2BC, FDB8) |
| engine_7 | ~125 | 2 | 0 | 3 + 2 operands | 0 |

## Renames (old → new: reason)

- `Map_RequestLoad` → `Field_RequestWorldMapLanding` (C0:BC01). It stores
  `$81` (MAP_STATE_FLIGHT|LANDING): the world map is entered in a landing spin, and no
  field map is loaded.
- `Object_DrawWeaponTrail` → `Spell_DrawMissileSprites` (C0:E88A). It is taken only when
  effectState = EFFECT_MISSILES, and it draws the missile records at +$110/+$120/+$130 and
  the three-part sprite. The weapon trail is WeaponTrail_Draw. This agrees with name-i.
- `Effect_OffsetThreeDigits` → `Effect_OffsetTwoDigits` (C1:8522). It is reached when the
  number has two digits (the second quotient is 0).
- `sub_C1C9F1` → `Character_LoadPalette8DIfCycling`. Party_UpdateAttackGauge calls it at
  gauge step $40. If the palette cycle is running (+$100 bit 3), it loads palette $8D and
  sets $100 = 8. This is a behaviour name: I did not check what palette $8D looks like.
- `Party_ReloadWeaponsIfFlagged` → `Party_ClearBarrelStatusFar` (C2:AFD0).
- `Actor_ReloadWeaponIfFlagged` → `Actor_ClearBarrelStatus` (C2:AFE3). It clears status+1
  bit 2 (STATUS_BARREL, module_b_1 consts), then cancels the action and reloads the weapon
  graphics. These two follow name-k's proposal. The near caller is already named
  Party_ClearBarrelStatus.
- engine_6 `sub_` names, from the code:
  - `sub_C1E40E` → `AttackAnim_Choose` (data2)
  - `sub_C1E4CC` → `AttackAnim_GetTargetRange`
  - C1:ED35 → `Event_OpScreenEffect`
  - C1:DBAE → `Menu_ReloadCharacterWeapon`
  - C1:DBC6 → `Menu_ApplyItemResult`
  - C1:DC38 → `Menu_ApplySpellResult`
  - C1:DC48 → `Menu_StartItemEffect`
  - C1:EA26 → `Event_OpToggleCharacterDisplayBit7`
  - C1:EA99 → `Event_OpRebuildMap`
  - C1:EB19 → `Event_OpTriggerSpot`
  - C1:EB2F → `Event_OpTriggerWorldSpot`
  - C1:EE83 → `Event_RunCombatUpdate`
  - C1:F10E → `Event_OpDrawMapPiece`
  - C1:E335 → `Hud_DrawNumbersFar`
  - C1:E6A4 → `Hud_LoadIconTilesFar`
- `loc_` entries given global names:
  - These are referenced from outside their routine scope, so they cannot be cheap locals:
    - C0:9BB6 `WorldMap_PickFlammieFrame`, 9BBA `WorldMap_LoadFlammieFrame`, 9FF8
      `WorldMap_PickOverheadFrame`, 9FFC `WorldMap_LoadOverheadFrame`
    - C0:BD8F `Controller_TakeCharacterFail`, BDC9 `Controller_ReturnRts`, BDCA
      `Controller_ReassignAndMark`
    - C0:C7CE `Map_BuildPendingRowIfAny`, C7D5 `Map_BuildRowsInBank7F`, C8FA
      `Map_BuildColumnsInBank7F`
    - C0:DAB6 `Camera_ApplyStepLayer2First`: the same steps as Camera_ApplyStep, with
      layer 2 first, used when $1B bit 7 is set
    - C0:F0DF/F101/F123 `Gather_Slots0And1Done` / `0And2Done` / `1And2Done`
    - C1:8DBE `Effect_RestoreGraphicsDone`
    - C1:8DBF `Effect_FlagSetupObjectRestore`
    - C1:CA49 `Character_LoadCyclePalette`
  - Merged back into their routine as locals: C0:B800 (`talkCharacter3`) and C0:BC00
    (`unreachedRts`).

## Decided disputes

- **Event_Trigger / Event_TriggerFar kept.** I rejected maps.md's Trigger_Run /
  Trigger_Dispatch. The routine dispatches event scripts, doors and spots by id range, in
  the event VM's naming. Ids $0E00 and up do nothing.
- **spritePieceBuffers (engine_4 ram) narrowed from $C00 to $600.** At run time only slots
  0-5 are written (7E:C000-C5xx). Slots 6-11 would overlap Palette_SaveSprites' copy
  (7E:C600, now `spritePaletteSave` in engine_7), animSpeedTable (C700) and entityTable
  (C800).
- **Party_LatchContactBit / C1:D107 / D12C return normally.** `phx / pla / pla` with 8-bit A
  reads X's high byte, the character bit source, and does not drop the return address. I
  rewrote the heads and the engine_5.md note. CF61/CFC3/CFD0-CFE4 are now traced as code.
  The same idiom appears inline at C1:CF71.
- **Actor fields +$24/+$25/+$26 added to db/global/structs.txt** as `weaponPieceHeader`,
  `weaponOffset` and `weaponPieceIndex`. Evidence: C0:F24F, F62F/F325, F5F3/F22D.
- **RAM $0049 = `screenShake`** (engine_2 ram):
  - bit 7: vertical; bit 6: BG1; bit 5: BG2; bits 0-4: frames left.
  - Read by Field_UpdateMapChange.
  - Set by Event_OpScreenEffect and by animation commands $8A-$8C/$BC.
- **Animation command corrections in docs/formats/animation-scripts.md** ($84 = bit 1,
  $85 = bit 0, $8A-$8C write $0049): the code confirms them. I changed no handler names.
- **Gather_Require\* `pla / pla`** (C0:F0DD) does drop the return address. A is 8-bit, so
  two bytes are popped, and Party_GatherToTrigger returns early from its caller as its
  header says. This is correct. It is the opposite case from Party_LatchContactBit.

## Comment corrections of substance

- **WorldMap_HandleButtons:** Start opens Globe_Show, not the ring menu. Select is ignored.
- **C1:D107 / D12C / Party_LatchContactBit:** they return normally (see above).
- **TileAnim2 shifters (engine_5).** The names were right, but four headers described the
  wrong routine:
  - ShiftEvenRowsRight (C1:B32A) and ShiftOddRowsLeft (B35F)
  - WideShiftEvenRowsRight (C1:C23E) and WideShiftOddRowsLeft (C28B)
  - I fixed them from the rol / lsr-ror bodies.
- **AnimScript_DropCaller (C2:A699).** `ply` (16-bit Y) drops the return address of the
  SkipCommand call, then `sec / rts`, so Sprite_SetupPieceMorph returns with carry set.
  Coverage shows SP moving from 01EF to 01F1.
- **C1:ED35 head:** sub-ops 5-8 end the frame. Sub-op 8 sets screenEffects bit 3.
- **mapHeaderFlags note (engine_2 ram):** bits 6-7 are the dialogue window background mode.
- **engine_2 context:** added `C0:CB90-C0:D037 scope=mapFrames` with the scratch symbols
  frameListPtr/frameListEnd/stampIndex, so that tmShadow/tsShadow are no longer shown for
  scratch $20-$26 in Map_LoadFrames.
- **Actor_ResetAttackCharge (C2:B021/B024):** added operand overrides binding
  `Actor::chargeGauge` / `+1`.
- **docs/modules/engine_6.md:** rewrote the "Not understood" list for the new names.

## Could not decide

- C1:8380 (`sub_C18380`): a lone `rtl` that is never traced and has no reference. Left
  automatic.
- C1:BC2C (`sub_C1BC2C`): unreferenced, heuristic code (horizontal then vertical step
  test). Left automatic, header accurate.
- C1:CAE7 (`sub_C1CAE7`): unreferenced (menu redraw, spell effect, OAM clear). Left
  automatic.
- engine_6 F1BE, F29C, F2AC, FAAF, E2BC, FDB8: the effect is known and stated in their
  headers, but the purpose is not, so no name.
- Actor +$85 (cleared by Actor_ResetAttackCharge) and +$01 for set-up objects
  (Effect_FlagSetupObjectRestore stores 2, Effect_EndNumberPopup stores 1): their meaning
  is not settled, so no field names.
- C1:D503 bug claim in engine_6.md (`,x` probably meant `,y`): not rechecked.

## Needs applying elsewhere (other owners' files; I did not edit these)

- **`Map_RequestLoad` → `Field_RequestWorldMapLanding`.** Update the mentions in
  docs/emulator-harness.md:267, docs/handoff/maps.md:19 and docs/handoff/names-name-a.md:18
  (the docs only; no db file uses it).
- **`sub_C1E40E` / `sub_C1E4CC` → `AttackAnim_Choose` / `AttackAnim_GetTargetRange`.**
  Update the mentions in db/assets/anim.txt lines 9-12 (notes) and
  docs/formats/animation-scripts.md lines 32, 205, 207 and 305.
- **engine_3/context.txt (reloc2):** names-name-k's Object_SortDrawLists D-context item
  belongs there. I did not touch the file.
- **spritePieceBuffers narrowing:** the operands in Title_ClearPartyRam (ui_1, C0:0FC6) and
  Inventory_RemoveEntry (module_c_1, C0:7E1E/7E26) that reached into C600-CBFF now show as
  `ram_7ECBFF`-style addresses. Their owners may want overrides naming the real target.
- **db/assets/misc.txt** (asset agent): `Math_SineTable_C0` at C0:FD22 overlapped engine_3's
  `SineQuarterTable` data definition earlier in this run. It no longer reports as an error,
  but its note ("256-entry signed sine words") disagrees with the code. The callers treat it
  as a 257-word quarter wave and mirror the index with `eor #$01FE`.

## Shared RAM symbols that should move to db/global/ram.txt

These are used across many modules but defined in one engine module:
- `screenShake` (engine_2)
- `controllerCharMask`, `nmiRequest`, `partyScriptControl` (engine_6)
- `mapEntityMode` (engine_2)
- `objectSetupMode` (engine_3 and object_1)
- `bgPaletteShadow` (engine_2, engine_6, engine_7 and module_c_1)
- `spritePaletteShadow` (engine_6, engine_7 and module_c_1)

The last three are defined in several modules' ram.txt files: check them for duplicates or
scoped variants when consolidating. I did not move any of them: the move needs one owner to
delete the per-module lines.

## Not done

- **Operand-override pruning (step 4):** not attempted. I added only the two chargeGauge
  overrides. Many engine_6 Actor operands stay raw (`actors+14`, ...) because there is no
  `X=Actor` context there. That is for the consolidation.
- **Context check (step 3):** I fixed nothing outside engine_2's new scope and found no
  contradicting lines elsewhere. I did not audit every context line.
- **Depth of the routine review:** about 1,100 routines were reviewed from per-routine
  summaries, with full reads only for the specific-claim names named above. Trivial helpers
  (stubs, `Far` wrappers, DMA streamers) got a quick read only, and their headers'
  register claims were not checked one by one.
- **Unchecked proposals:** name-h's C0:E640 `Oam_PutBlock4` is already `Oam_AddPieces`,
  which is better. The name-i actor-field list ($0A, $1F, $29, $4E, $47, $85) was not
  turned into struct fields, apart from +$24-$26.
