# loc-c: local labels in module_b, ui, module_c, boot, sound, module_h and misc

Scope: `db/modules/<module>/labels.txt` and `comments.txt` of module_b_1, module_b_2, ui_1, ui_2,
module_c_1, module_c_2, boot, sound, module_h and misc. Only one comments.txt changed (misc, one
stale name). No tool, generated file, `src/` or other hand-written file was edited.

Checks:
- `python tools/build.py --build-dir build/loc-c` prints MATCH (SHA-1 8133041a…). It was run after
  each module. The boot program assembles and recompresses into C7:7C00 (22,227 bytes, compressed
  to 14,436), and the build still matches after the boot labels.
- `python tools/lint.py` ends `lint: 0 error(s), 0 warning(s)`.
- In the generated source in build/loc-c/src/ for boot, module_b, ui, module_c, module_h, misc and
  sound (65816 side), `@loc_` now occurs 0 times.

## Method

The method is the one loc-b used. Each routine that held an `@loc_` target was read in full. Each
name says what happens at the target or why control gets there, and uses the RAM, field and
constant names the routine already has: `@caseBuy`, `@targetOutOfRange`, `@softReset` (L+R+Start+Select
in Joy_Update), `@outOfTime` (Dma_RunQueue stops before the end of vblank), `@pullDown`/`@raiseLoop`
(colour clamping in Pic_ConvertBlockPixels), `@waitTripleAck` (the APU port handshakes).

The scratch scripts are copied from build/loc-b/work into build/loc-c/work (dump.py, check.py,
apply.py) and adapted. check.py now exits non-zero when a name repeats inside one scope, which runs
from one global label (entries included) to the next. All new locals sit in one block at the end of
each labels.txt, between `# --- local labels: branch targets inside routines (loc-c)` and
`# --- end of local labels (loc-c)`. Entry labels sit in the same block. The 68 locals that
module_c_2 already had are kept.

Numbered names are used only where the number is a real index, never as a counter:
- Pic_InverseTransform (boot) has eight sign-extension targets, `@storePixel0`-`@storePixel7`. The
  number is the output pixel's position in the row.
- Mode7Scene_BuildOam (module_h) names its slot targets `@firstOfFour`, `@secondOfFour`,
  `@thirdOfFour` instead of numbers.

## Per module

| module     | automatic locals before | after | named | left automatic | entries promoted |
|------------|------------------------:|------:|------:|---------------:|-----------------:|
| module_b_1 | 250 | 0 | 250 | 0 | 2 |
| module_b_2 | 162 | 0 | 162 | 0 | 1 |
| ui_1       | 303 | 0 | 303 | 0 | 3 |
| ui_2       | 128 | 0 | 128 | 0 | 1 |
| module_c_1 | 170 | 0 | 170 | 0 | 13 (all were automatic globals) |
| module_c_2 | 140 | 0 | 140 | 0 | 10 |
| boot       | 563 | 0 | 563 | 0 | 12 (all were automatic globals) |
| sound      |  88 | 0 |  88 | 0 | 0 |
| module_h   |  38 | 0 |  38 | 0 | 0 |
| misc       |  33 | 0 |  33 | 0 | 0 |
| total      | 1,875 | 0 | 1,875 | 0 | 42 |

All ten modules are complete.

## Entries promoted

- module_b_1:
  - C0:3AC8 `Combat_UpdateActorCheckKind`: Combat_UpdateActorFull jumps back into Combat_UpdateActor's
    kindFlags tests, past the globals Combat_UpdateActorReturn and Combat_UpdateActorFull.
  - C0:5591 `Item_CureStatusDone`: the `bra Item_EffectDone` at the end of Item_CureStatus.
    Item_ToggleMoogle and Item_TogglePygmy branch here.
- module_b_2: C8:E5F2 `Combat_UpdateStatusFormDone`. Combat_SelectAttackRecord returns through this
  RTS for bosses.
- ui_1:
  - C0:11CA `Print_PlaceLineSpriteWindowDone`.
  - C0:2BF7 `WindowEdit_AdjustComponent`: the shared tail `jsr WindowEdit_AdjustColour`/`rts` with
    Y = colour component, entered from WindowEdit_AdjustWithX, WindowEdit_AdjustWithY and sub_C026A5.
  - C0:2E3C `Menu_TwoColumnCursorLeftDone`.
- ui_2: C7:6B31 `Status_MapAreaRows`: the row loop shared by Status_MapAilmentArea and
  Status_MapTextArea.
- module_c_1, 13 entries:
  - C0:6887 `RingMenu_ReopenAndWait`, C0:6894 `RingMenu_HandleButtonsDone`
  - C0:70EB `RingMenu_GetSpriteAttrDone`, C0:714C `RingMenu_CentreOnShopkeeper`,
    C0:715D `RingMenu_CountEntries`
  - C0:760D `RingMenu_EndEquipClearPick`, C0:76D5 `Inventory_FindOwnedEntryBody`
  - C0:7732 `RingMenu_SwapCancel`, C0:7735 `RingMenu_SwapPickOwnEntry`, C0:777D `RingMenu_SwapBlocked`,
    C0:777F `RingMenu_SwapExchange`
  - C0:7B0C `Shop_PlayPaidSoundDone`, C0:7EDE `RingMenu_RequestTextRedrawDone`
- module_c_2, 10 entries:
  - D0:C868 `Icons_UploadListDone`, D0:CB2F `RingMenu_BuildPalettesFrom`,
    D0:CC78 `RingMenu_PulseSpiritColoursDone`, D0:CDB2 `RingMenu_LoadShopkeeperPalette`
  - D0:D127 `RingMenu_LoadItemEntriesDone`, D0:D7A5 `Text_PutCharAndEnd`, D0:D7B1 `Text_AppendEnd`,
    D0:DC12 `Target_WaitReleaseDone`
  - D9:FC74 `RingMenu_SineTermAt`
  - D9:FD69 `RingMenu_DisableStatusBlocked`: the character's status matches the ring's mask. The
    settings ring goes to RingMenu_DisableSettingsByStatus; any other ring falls into
    RingMenu_DisableAll. RingMenu_DisableSpellsByState enters it from D9:FD44.
- boot, 12 entries:
  - Scheduler:
    - 7E:A948 `Task_SwitchNext` picks the next ready task and creates the idle task if there is
      none. Task_Yield and Task_ReturnTrampoline reach it.
    - 7E:A961 `Task_Resume` switches to task X. The scheduler start (7E:A8BB) enters it here.
    - 7E:AC3F `Task_WaitMessageDone` is the exit shared by Task_WaitOnTimer and Task_WaitMessage.
  - Block copies: each copy routine has a ...MoveChunk entry (run one MVN/MVP chunk that the routine
    built on the stack), a ...Small entry (byte and word loop under $15 or $11 bytes) and a ...Done
    entry (exit). These must stay global because the `Util_Copy*Resume` labels sit between them and
    their routine.
    - 7E:C3F2 `Util_CopyMoveChunk`, 7E:C41E `Util_CopySmall`, 7E:C445 `Util_CopyDone`
    - 7E:C486 `Util_CopyFarMoveChunk`, 7E:C4B3 `Util_CopyFarSmall`, 7E:C4D2 `Util_CopyFarDone`
    - 7E:C521 `Util_CopyBackwardMoveChunk`, 7E:C545 `Util_CopyBackwardSmall`,
      7E:C57A `Util_CopyBackwardDone`

## Automatic globals left, and why

- module_b_1:
  - sub_C0381B, sub_C0382A, sub_C03830, sub_C03833, sub_C03836, sub_C03839, sub_C03851 are public
    jump-table slots that only `jmp Combat_NoOp`. There is nothing to name. sub_C0381B is also
    reached from a ui_1 stub.
  - sub_C03F27 is a lone unreferenced RTS.
  - sub_C04459, sub_C0457A and sub_C04BF7 are unreferenced 2-byte `rep #$10` fragments in front of a
    routine.
- ui_1:
  - sub_C00033, sub_C00042, sub_C00069 are public stubs to the Combat_NoOp slots.
  - sub_C00078 is a lone RTL followed by $FF fill.
  - sub_C0266D, sub_C0267B, sub_C02689, sub_C026A5 are Menu_WidgetHandlers entries. Each draws a
    fixed Menu_Layouts tile block, and which picture each block shows was not established.
  - sub_C02985 fills 20 cells of two rows with tile $14 on the weapon-levels page for character 0.
    The purpose of the overwrite is not proven.
- sound:
  - sub_C30003 is a single NOP filler between the two entry vectors.
  - sub_C305DF is unreferenced. It adds `(soundSrcPtr+1 & $FF80) - soundPtrBias` to the pointer, but
    its purpose is unclear.
- misc:
  - sub_C9FF21 and sub_CC0AA1 are left automatic on purpose; their header says why.
  - loc_DBF91B, loc_DBF93C, loc_DBF95B, loc_DBF97C, loc_DBF99A are "entered from outside" only by
    the words at D0:BBDE-D0:BBEA. Those lie inside the D0:BB0C/D0:BB24 word tables, which hold
    data pointers used with other banks, not jumps. The references look false. They need a fix in
    the analysis (operand or data typing of those tables), which is outside my files, so they are
    left.
- module_b_2, ui_2, module_c_1, module_c_2, boot, module_h: no automatic globals left.

## Header comments corrected

- misc DB:F900 (Vram_UploadTileBlocks): "called once by sub_C2019E" became "called once by
  Setup_RunPhase2", the routine's current name.

## Notes for others

- Menu_DrawScreen (ui_1, C0:21E3) has a `bne` to the next instruction, so the compare with
  MENU_STATE_NAMING does nothing. The local there is `@drawHelp`.
- Spr_SetGroupOrder (boot): the header says it stores the order in the group (+B), but the code
  stores to SprGroup::kind and SprObject::kind. Either the struct field names or the comment is off.
  I left both alone; the structs are not in my files.
- No routine names looked wrong.

## Not done

Nothing in scope is left: all ten modules are complete. Nothing was committed or pushed.
