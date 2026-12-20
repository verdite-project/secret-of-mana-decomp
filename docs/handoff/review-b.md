# Review B — ui_1, ui_2, module_b_1/2, module_c_1/2, module_h, misc, sound, boot

Independent review of names written by other agents. I checked them against the code, not against their header comments.
Final state: `python tools/build.py --build-dir build/review-b` prints MATCH; `python tools/lint.py` ends with
`lint: 0 error(s), 0 warning(s)` (5405 labels named of 12158, 704 RAM symbols, 51 structs, 257 constants).

## Method and depth (read this first)

- About 1,417 routines/entries across the ten modules. Every routine got a header-and-size pass (index of name, refs and first
  comment lines). Full body reads covered three groups: the routines whose names make a specific claim (a formula, a game
  concept, a state or a data layout), everything a hand-off flagged, and everything touched by the required edits.
  Trivial helpers (copy/fill/alloc wrappers, task exits, no-ops) got a quick read only.
- **Not done:** a full-depth line-by-line read of every routine. Most routines in ui_1 (339 entries), ui_2 (212) and the
  remainder of module_b_1 (171) were confirmed on a quick read of the body against the name, without checking every header
  input/output claim. The tallies below count a routine as "confirmed" when I read its body and the name matched; the rest
  are counted as "quick-read".

## Tally per module (approximate)

| module | entries | confirmed (read) | quick-read only | renamed | comment corrected | could not decide / left auto |
|---|---|---|---|---|---|---|
| ui_1 | 339 | ~120 (all 34 stubs, menu state machine, save/level pages) | ~200 | 32 (stubs + 4 menu routines) + 6 new names | ~40 heads (stubs, new names) | 5 widgets/routines + 4 stubs |
| ui_2 | 212 | ~60 | ~150 | 0 labels; 2 new scoped RAM symbols | 0 | 0 |
| module_b_1 | 171 | ~70 (Stats, Spell table, Combat) | ~95 | 0 | 0 | 4 fragments + ~14 table entries |
| module_b_2 | 70 | ~45 (all spell handlers vs. the spirit spell lists) | ~25 | 0 | 2 (Lunar Magic) | 0 |
| module_c_1 | 146 | ~50 | ~95 | 0 (operands only) | 0 | 0 |
| module_c_2 | 125 | ~60 (all routines holding new locals) | ~65 | 68 locals added | 0 | 0 |
| module_h | 14 | 14 | 0 | 3 scoped scratch symbols | 0 | 0 |
| misc | 34 | 34 | 0 | 3 scoped symbols + 1 scope fix | 0 | 1 (bogus loc_ exports, see below) |
| sound | 11 | 11 | 0 | 1 kind change (entry → routine) | 1 | 1 (C3:05DF) |
| boot | 295 | ~150 (task/msg/spr/tmap/defer cores, all Alt*/ShootStar) | ~145 | 1 + 7 auto labels named | 4 heads + docs | 0 |

## Renames (old → new, reason)

### ui_1 — C0 public stub table (C0:0012-C0:0078)

**Naming choice.** The brief proposed `<target>Far` (e.g. `Spell_BeginCastFar`). Those names already exist: module_b_1 has the
JML trampolines `Spell_BeginCastFar`, `Treasure_OpenFar`, `Spell_HitTargetFar`, `Spell_HandleOrbOrManaMagicFar` and
`Treasure_TriggerTrapFar`, and there is the `Random_NextFar` wrapper. Label names must be unique, so each stub is named
`Stub_<final target name>` instead. That matches the existing `Stub_Ui_Init`, `Stub_Random_Next` and the rest. In each case
I followed the stub to its final target (through the module_b_1/module_c_1 `XEntry` tables and the `Jump_` table).

New names (each was an automatic label before):
- C0:0012 Stub_RingMenu_Init
- C0:0015 Stub_RingMenu_Run
- C0:001B Stub_Spell_BeginCast
- C0:001E Stub_Spell_HandleOrbOrManaMagic
- C0:0021 Stub_Party_ResetCombatState
- C0:0024 Stub_Treasure_TriggerTrap
- C0:0027 Stub_BattleMsg_QueueAttackName. The only caller is the projectile code at C2:9A01; the name is plausible there.
- C0:002A Stub_Item_ApplyEffect
- C0:002D Stub_Combat_UpdateActor
- C0:0030 Stub_Party_InitNewGame
- C0:0036 Stub_Stats_Recalculate
- C0:0039 Stub_Character_Init
- C0:003C Stub_Stats_RecalculateMonster
- C0:0045 Stub_Combat_InitWorkArea
- C0:0054 Stub_Spell_HitTarget
- C0:005A Stub_Party_ReequipWeapons
- C0:005D Stub_BattleMsg_Update
- C0:0060 Stub_Combat_ClearTransientState
- C0:0063 Stub_Stats_SkillExpPercent
- C0:0066 Stub_Treasure_Open
- C0:006F Stub_Combat_KillMonster
- C0:0072 Stub_Party_SaveTriggerPosition

Renamed stubs:
- Stub_Stats_InitMonster → **Stub_Stats_InitActor**: the target initialises any actor record, not only monsters.
- Stub_Shop_Buy / Stub_Shop_Sell / Stub_Shop_Forge → **Stub_Shop_OpenBuy / OpenSell / OpenForge**: they open the shop screen; the purchase itself happens later.
- Stub_Item_Give → **Stub_Inventory_AddItem**: renamed after the target's current name.
- Stub_Stats_LoadSpecialAttack → **Stub_Stats_LoadAttackRecord**: renamed after the target, which loads any attack record.

Other changes in the stub area:
- C0:00A2 → **Jump_Ui_NoOp**, and its target C0:00B9 → **Ui_NoOp**. The target is a bare RTL.
- Left automatic: C0:0033, C0:0042, C0:0069 (Combat_NoOp target) and C0:0078. Their targets are unnamed or trivial, and I
  found no evidence to name them. The 0033 comment records its caller, C1:8202.

### ui_1 — other

| old | new | reason |
|---|---|---|
| Menu_InitPageR (C0:2A90) | Menu_InitMagicLevels | sets up the page that lists magic (spirit) levels |
| Menu_InitPageL (C0:2A95) | Menu_InitWeaponLevels | sets up the weapon-level page |
| Menu_PageRight (C0:2D36) | Menu_PageToMagicLevels | named after what it switches to, not after the direction |
| Menu_PageLeft (C0:2D50) | Menu_PageToWeaponLevels | same |
| MENU_STATE_PAGE_R ($08) | MENU_STATE_MAGIC_LEVELS | constant renamed to match (uses in ui_1 and ui_2 operands updated) |
| MENU_STATE_PAGE_L ($09) | MENU_STATE_WEAPON_LEVELS | same |
| (auto) C0:1663 | Print_NoOp | bare RTL used as a print handler |
| (auto) C0:2697 | Menu_WidgetOptionPicture | widget handler that draws the option picture |
| (auto) C0:2A14 | Save_CountSlotFlags | counts the flags $90-$97 in SRAM 30:60CB+X; out Y = count |
| (auto) C0:2AF6 | Menu_DrawOptionPictureFar | JSL wrapper |

### boot

- AltLayer_FadeFromWhite (7E:CB2B) → **AltLayer_FadeInFromBlack**. The code writes CGADSUB = $81, which is colour
  *subtraction* on BG1, and COLDATA ramps down from $FF, so the layer fades in from black. The layer codes are $42/$10;
  bits 2-3 select BG1, not BG2 as the docs said. The heads at CA41, CA65, CAF8 and CB2B are corrected, as are
  docs/boot-program.md and docs/modules/boot.md.
- The 7 automatic labels:
  - 7E:9646, BA1C, CB54, D5B1 → local `unreachedExit`. Each is a dead tail after a routine that never returns; no branch reaches it.
  - 7E:C412, C4A6, C537 → entries **Util_CopyResume**, **Util_CopyFarResume**, **Util_CopyBackwardResume**. They are the
    re-entry points into the copy loops of Util_Copy, Util_CopyFar and Util_CopyBackward, used when a copy is resumed.
    Heads added.
- AltSeq_ / AltScene_ / AltLayer_ / ShootStar_ consistency: checked against what the code draws. They are consistent,
  apart from the BG and fade-direction error above. ShootStar_Step does move the star down-left.

### sound

- C3:0198 Sound_PlaySong changed from entry to routine. It is reached by a branch from Sound_Dispatch (C3:0181), not
  through the dispatch fall-through, and leaves through Sound_Exit. Sound_Exit is now 11 bytes. A head line was added.

### module_c_2 — 68 local labels (previously none)

68 local labels were added, all in address order. Examples:
- headRing, bodyRing, accessoryRing (D0:C821/C82B/C835)
- loop names: hideLoop, nextId, copyRows, nextSpirit, rotateLoop, frameLoop
- `done` labels at the routine exits
- fullRadius (D9:FC6C), scanLoop / found (FCA8/FCBA), disableLoop (FD77), nextSetting (FDE9)

The full list is in labels.txt and is summarised in docs/modules/module_c_2.md.

## RAM symbols and operands added (to stop wrong names leaking)

- **db/global/ram.txt**: `7E:CC00 $24 characterNames`, three 12-byte name records. It is read by Text_CodeName (text code
  $57 nn) and written by NameEntry, and is the first part of the saved block CC00-CC7F. It is placed in global because
  ui_1, module_b_1 and module_c_* all touch it.
  - Side effect: inventory-offset operands such as `CC24-$24` started to resolve as characterNames.
  - Fix: pinned them to `inventoryHead-$24` / `-$25`. In module_c_1 that covers 24 sites plus C0:7E1E/7E26 (the
    spritePieceBuffers fallout). In module_c_2 it covers 11 sites.
- **ui_1 operands**:
  - C0:0FBD `.loword(actors-1)` and C0:0FC6 `.loword(characterNames-1)`. Both were raw after review-a narrowed spritePieceBuffers.
  - C0:1A55 `controllerCharMask-1`.
- **module_b_1 operands**: C0:5754 `.loword(characterNames)`.
- **ui_2**:
  - Scoped symbols (scope=controllerEdit): `controllerConfigEdit` at 7E:A22F and `controllerConfigSaved` at 7E:A237. These
    are the working and saved copies of the controller config used by the controller-edit screen.
  - Operand overrides at C7:6DCF-6FCF. Three of those sites used to show `mapEntityMode`; they are `controllerConfig-1`.
- **module_c_2 operands**: D0:CAFB/CAFE/CB01/CB04 are now raw `$20/$21/$30/$31`. They are byte offsets into a tile and used
  to resolve as tmShadow/displaySettingByte.
- **module_h** (scope=mode7Scene): `sceneStepFrames` 7E:002C, `sceneScrollSpeed` 002E and `sceneMathValue` 0030. They
  replace the leaking engine names hdmaenShadow, rowDrawRequest and displaySettingByte.
- **misc**:
  - Context DB:F900-DB:F9A8 is now `DB=$00 scope=setupObj`, so 7E:0F55 shows as cellSlotTiles and 0E7D/0E7F as
    cellUploadQueue (object_1's names, which match what the code does).
  - New scope=tileBlocks symbols: tileBlockSourceCell 7E:0268, tileBlockDestSlot 026A and tileBlockRowOffset 026C. Their
    `<name` overrides at F926-F962 stop object_2's mathQuadrant/mathSector from appearing there.

## Boot record structs (new db/modules/boot/structs.txt)

Declared from the code (allocation sizes and field uses agree):
- TaskRecord ($0A): mainRoutine (3), priority, exitRoutine (2), unused (2), privateSize (2)
- TaskBlock ($10): link (2), state, priority, id, creatorId, savedStack (2), privateBlock (2), messageQueue (2), timer (2)
- MsgRecord (8): link (2), kind, payload (5)
- SprObject ($10): flags, palette, yPos (2), xPos (2), tile, tilePage, inUse at $08, oamSlot at $0A, kind at $0B
- DeferNode (8): link, dest (3), count, data (3)
- TilemapRecord (8): vramUnit, sizeCode, buffer (2)

Bindings were added in boot/context.txt:
- Task_InsertReady: X=TaskBlock
- Task_MakeReady: X and Y = TaskBlock
- Spr_WriteOam: Y=SprObject
- Defer_Apply: X=DeferNode

Not declared: the Tile/Pic/Dma/Timer record layouts. Their field use is less clear, and I left them to whoever works on boot next.

## Comment corrections of substance

- **C8:EEF5 Spell_LunarMagic**: the index is `Random_Below(8)`, which returns 0-7, so the ninth table entry is never chosen.
- **C8:EFE6 Spell_LunarMagicHalveMaxMp**: that ninth entry. It is unreachable, and the comment and docs/modules/module_b_2.md now say so.
- **ui_1 shop stubs**: in = X shopkeeper actor, Y = shop id. The old comment said the kind came from the dialogue.
- **boot AltLayer heads** (CA41/CA65/CAF8/CB2B): BG1, colour subtraction, fade in from black (see above).
- **sound C3:0198**: entered by a branch (see above).

## Confirmed by reading (where the name makes a specific claim)

- Stats_ComputeCritical (formula), Stats_AwardWeaponExp and Random_Below.
- The module_b_2 spell handler table: its order matches the spirits' spell lists, so every handler name is right.
- BattleMsg_QueueAttackName at its projectile caller.
- The sound names, the misc Credits_* names, Mode7Scene_DivideSine and Mode7Scene_Multiply.
- The boot Task_/Msg_/Spr_/Tmap_/Defer_/Timer_ cores.
- The menu state machine in ui_1.

## Could not decide (left automatic, and why)

| item | why |
|---|---|
| ui_1 widgets C0:266D, 267B, 2689, 26A5 and routine C0:2985 | the widget kind depends on menu data I could not tie to a screen without a run |
| ui_1 stubs C0:0033, 0042, 0069, 0078 | targets unnamed or trivial |
| module_b_1 fragments C0:3F27, 4459, 457A, 4BF7 | shared tails; no single behaviour |
| module_b_1 table entries C0:381B, 382A, 3830-3839, 3851 | jump-table slots whose targets are unnamed |
| sub_CC0AA1, sub_C9FF21 | purpose unsettled. The index shows "entered from outside" via CD:000E/014E, which is probably data in bank CD misdecoded as code |
| sound C3:05DF | no caller found in the traced code |
| 7E:1851 | used both as the end of the inventory list and as swap scratch; left unnamed |

## Observations (not changed)

- textNameCopy (7E:A22F) is reused as a digit buffer by Menu_FormatNumber (C7:5D17). In the controller-edit code the same
  address is the config copy (now scoped there). A global name for it will always be wrong somewhere.
- textRowVramStep (7E:A199) is used as scratch by Text_CodeName.
- misc DB:F900 has exported `loc_` labels whose only references come from bank CD data, so the references are bogus. This
  is a trace issue, not a naming one.
- show.py crashes on the last boot routine with "offset 2056D3 outside the image". This is a tools issue, already reported by name-l.

## Register contexts

I did not touch ui_1/context.txt, ui_2/context.txt or sound/context.txt, and I found no wrong lines in them while reviewing.
In the files I was allowed to edit, I changed two contexts: misc DB:F900 got `scope=setupObj`, and boot got the struct
bindings listed above.

## Needs applying elsewhere (comment text only; nothing breaks the build)

- Stub_Stats_InitMonster → **Stub_Stats_InitActor**: named in the comments of engine_3 (C0:E038), object_1 (C2:2293),
  object_3 (C2:6292) and object_4 (C2:7ED5).
- Stub_Stats_LoadSpecialAttack → **Stub_Stats_LoadAttackRecord**: named in the comments of object_2 (C2:3940) and object_4
  (C2:82C0, C2:86E4), in docs/formats/action-scripts.md:134 and in docs/modules/object_2.md:63.
- object_4 cites "C0:006F, Combat_KillMonsterFar"; it is now **Stub_Combat_KillMonster**.
- object_1 cites `Stub_Spell_CastFar`; the stub is **Stub_Spell_BeginCast** (C0:001B).
- docs/handoff/names-name-e.md mentions MENU_STATE_PAGE_R/L; these are now MENU_STATE_MAGIC_LEVELS / MENU_STATE_WEAPON_LEVELS.

## Shared symbols that should move to db/global

- `controllerConfig` (defined in ui_2; also used by ui_1 and module_b_1).
- `controllerCharMask` (ui_1; used by ui_2).
- The inventory lists (`inventoryHead` and the rest), `gold` and `weaponGrades`: used by module_c_1, module_c_2, ui_1 and module_b_1.
- `characterNames` is already placed in global (above).
