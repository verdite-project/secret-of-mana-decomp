# Defects in the original game code

The source reproduces the ROM byte for byte, so these defects are kept as they are. Each entry
gives the routine, what the code does, what was probably meant, and whether it can happen in
normal play when the code shows that. Where the page says "not determined", the code alone does
not show whether normal play reaches the case. The routine headers in `db/modules/*/comments.txt`
describe the same behaviour.

Contents: [combat and menus](#combat-and-menus), [field, actors and text](#field-actors-and-text),
[world map](#world-map), [AI scripts](#ai-scripts), [set-up objects and bosses](#set-up-objects-and-bosses),
[boot program and Fx engine](#boot-program-and-fx-engine).

## Combat and menus

### Combat_RollDefense drops the 5/4 product (C0:52E7)

- **What the code does.** When the evade roll fails, the code computes defence + defence / 4 in
  A, then loads `hitEvade` and calls `Math_MulPercent`. `Math_MulPercent` reads `rdValue`, which
  still holds the plain defence, so the 5/4 product is never used.
- **Probably meant.** Defence * 5/4, scaled by the evade percentage.
- **In normal play.** Yes: on every defence roll that takes this path.

### Stats_AddArmorBonusBits tests a RAM cell instead of a mask (C0:4B90)

- **What the code does.** It runs with DB = $7E (set by `Stats_SelectActor`). The test is
  `BIT $0040` (absolute), so it reads RAM `7E:0040` (`bg3ScrollY`). The bonus bits therefore
  depend on the BG3 scroll value, not on the armour.
- **Probably meant.** `BIT #$40`, a test of armour bit 6.
- **In normal play.** Yes, whenever the routine runs: the -2 case is taken when the armour byte
  shares any set bit with `bg3ScrollY`, so the result differs from the intended test whenever that
  does not agree with armour bit 6.

### Combat_OnRevive compares the characters with constants (C8:E441)

- **What the code does.** The test should compare the revived character's bit (1, 2 or 4) with
  each controller's character mask (`controllerCharMask`, 7E:00D9-00DB) & 7. The code loads the
  immediates `#$D9`, `#$DA` and `#$DB`, the low bytes of those addresses, instead of the bytes
  stored there. & 7 gives 1, 2 and 3. Slots 0 and 1 (bits 1 and 2) therefore always match, so their AI is never
  restarted, and slot 2 (bit 4) never matches, so its AI is always restarted, even when a controller
  drives it.
- **Probably meant.** `LDA $D9` / `$DA` / `$DB`, the masks themselves.
- **In normal play.** Yes, on every revive.

### Status_DrawAttributes prints 15 values but copies 10 (C7:66E1)

- **What the code does.** It copies ten words of attributes but prints fifteen in three rows of
  five, so words 10-14 show whatever the bytes after the 20-byte `statusValues` hold: the same RAM
  is `menuFrameList`, where `Menu_WidgetFrame` records the position and size of menu frames, so
  those words are frame-list bytes $14-$1D. Bars are drawn only for words 0-9
  (`Status_DrawAttributeBar` tests `cmp #$0A`).
- **Probably meant.** Not determined: either fifteen words copied or two rows printed.
- **In normal play.** The status screen runs this every time it opens. Whether the third row is
  visible on that screen is not determined.

### Save_CheckChecksums overwrites the result of Save_CompareCopies (C7:5C1F)

- **What the code does.** `Save_CheckAllSlots` runs `Save_CompareCopies`, which shifts two bits per
  slot into `saveSlotStatus` (8 bits), then `Save_CheckChecksums`, whose `Save_CheckSlotChecksums`
  shifts one bit per copy into it with `ROR` (8 more). The second set pushes the whole first one
  out, so the comparison of the two copies never reaches `saveSlotStatus`.
- **Probably meant.** Both results combined in the status.
- **In normal play.** Yes, whenever the file screen checks the slots (`FileMenu_Init`,
  `FileMenu_DrawSlotList`): the copy comparison has no effect.

## Field, actors and text

### Ui_Init clears 256 bytes instead of $30 (C0:0E40)

- **What the code does.** `LDA #$30` loads the count, and the next instruction, `LDA #$00`,
  overwrites it. The `DEC A / BNE` loop then clears 256 bytes from `dialogueFlags`+X.
- **Probably meant.** $30 bytes cleared.
- **In normal play.** Yes, at every start of the game code from the boot program (`Boot_Main` ->
  `Stub_Ui_Init`, the only caller). X is whatever the boot program left, so where the 256 cleared
  bytes start is not fixed by `Ui_Init`.

### Oam_Clear clears oamHighBit instead of setting it (C0:E355)

- **What the code does.** It loads `LDA #$01` at C0:E37B, then clears `oamHighBit` with `STZ`. The
  loaded value is never used.
- **Probably meant.** `STA`, which stores 1.
- **In normal play.** The wrong value is stored on every call, but no effect was found: the drawing
  paths read reset `oamHighBit` to 1 before adding sprites (`Oam_BeginFrame` in the field frame and
  in `Camera_StepAndRedraw`; `Oam_RedrawObjectsForMenu` sets it itself). What follows the far calls
  (`Oam_ClearFar` from `Spell_HitAllTargets` and `Event_EndShopMenu`) was not followed.

### Field_DrawBg3SceneColumn builds 18 rows of a 12-row picture (C0:A4EE)

- **What the code does.** The picture is 12 rows high: 12 rows of 24 tile bytes, then the
  attribute bytes, which the attribute loop reads for 12 rows. The tile loop builds 18 tilemap
  words, so rows 12-17 take attribute bytes as tile numbers. `Field_NmiUploadHudAndTiles` writes
  only `DASL7` = $18 bytes, so 12 words are uploaded and rows 12-17 never reach VRAM; that count is
  right only because `DASH7` is 0 at that point (the OAM DMA earlier in `Field_Nmi` leaves the count
  at 0, and `Map_UploadTilemapStrips` only clears `DASH7`).
- **Probably meant.** A 12-row column, with the DMA count's high byte set.
- **In normal play.** The extra rows are built whenever the BG3 scene picture is drawn, with no
  visible effect.

### TileAnim2_Update runs 256 times with 16 records (C1:BFE0)

- **What the code does.** `TileAnim2_Setup` caps the record count at 16 and stores it in
  `tileAnim2Count`. `TileAnim2_Update` loops `tileAnim2Count & $0F` times, so a count of 16 gives 0,
  and the `DEC / BNE` loop runs 256 times; the 8-bit record offset wraps every 16, so each record
  would be stepped 16 times a frame.
- **Probably meant.** The count masked with `$1F`, or capped at 15.
- **In normal play.** No: no set in `TileAnim2_FramePtrs` has more than 6 records.

## World map

### WorldMap_NmiSetPpu never points channel 2's tail at buffer 1 (C0:890B)

- **What the code does.** In the perspective view it computes the page of the last part of each
  indirect HDMA table, (hdmaState >> 2) | $0C (page $0C for buffer 0, $0D for buffer 1), and
  stores it into byte 8 of `perspM7AdHdma` (C0:8996), of `perspM7BHdma` twice (C0:8999 and
  C0:899C) and of `perspRowHdma` (C0:899F). Byte 8 of `perspM7CHdma` (channel 2, M7C) is never
  written, so it keeps $0C from `WorldMap_HdmaSetup`: that table's last entry (32 lines, $A0)
  always reads `perspM7CTail0`. Its other entries do follow the buffer (bytes 2 and 5, C0:89B6 and
  C0:89B9), and `WorldMap_FillPerspectiveTables1` fills `perspM7CTail1`, which is never shown.
- **Probably meant.** The second store at C0:899C to `perspM7CHdma`+8.
- **In normal play.** `WorldMap_UpdateMode7` switches buffers on every perspective frame, so on
  the frames that show buffer 1 the M7C value of the tail lines is the one buffer 0 got on the
  frame before. The tail starts after the first count (76 + (altitude / 8 ^ $1F)) + 127 lines,
  so it reaches the 224 visible lines only when altitude / 8 is 11 or more. How visible the
  difference is on screen is not determined.

## AI scripts

### Ai_GetDistanceClass wraps on large distances (C1:0358)

- **What the code does.** An axis difference of 256 or more gives `AI_DIST_WITHIN_64`. The sum
  dx² + dy² is kept in 16 bits, so a sum of 65536 or more wraps and gives a nearer class.
- **Probably meant.** `AI_DIST_FAR` for both cases.
- **In normal play.** It happens whenever two records are that far apart on screen coordinates.
  How often scripts test such pairs is not determined.

### Ai_FindMonsterInColumn / Ai_FindMonsterInRow scan the wrong records (C1:0755, C1:079D)

- **What the code does.** The loop starts at `actors`+6 instead of slot 3 and steps by $200. It
  tests the addresses `actors`+6, +$206 and +$406 as records, using byte 6 of slots 0-2 as the
  active byte, and a match returns slot 0-2.
- **Probably meant.** Monster slots 3-5.
- **In normal play.** Not determined.

### Ai_OpMoveAlongVelocity tests a stack byte (C1:1C24)

- **What the code does.** Opcode E3 tests the speed signs with `BIT z:$80`, which reads a stack byte
  above the routine's frame, not the sign of the speed.
- **Probably meant.** `BIT #$80`.
- **In normal play.** Whenever a script uses opcode E3.

### Ai_OpCastSpellOnGroup: wrong test wiring and a loop that does not advance (C1:1E98)

- **What the code does.** Opcode EA has two defects:
  - With enough MP, the confusion and `effectState` tests are skipped. Without enough MP, the
    cast still goes ahead unless one of those tests fails.
  - The target loop never advances X. It tests the group's first record three times, so either
    all three targets are taken or none.
- **Probably meant.** All three tests applied, and each group member tested.
- **In normal play.** Whenever a script uses opcode EA.

### Ai_RunAndApplyAction contains an RTS on a JSL path (C1:DADC)

- **What the code does.** The routine is entered with `JSL` (action `$C0` path), but the code at
  C1:DADC returns with `RTS`. If taken, it pulls a 2-byte return address from a 3-byte one.
- **Probably meant.** `RTL`.
- **In normal play.** No: action `$C0` is set only by AI opcode EB (`Ai_OpPlaySound`), which no AI
  script in the ROM uses.

### AnimScript_GetSoundPan reads X where Y was loaded (C1:D503)

- **What the code does.** On the non-zero path it loads `pendingSpellCaster` into Y. It then
  reads `screenX,x` again, and restores Y at once. Both paths give the acting actor's pan.
- **Probably meant.** `screenX,y`, the caster's position.
- **In normal play.** Yes, but with no visible effect beyond the pan always following the actor.

## Set-up objects and bosses

### A level 8 CHANGE FORM on a set-up object rotates 64 KB of RAM (SetupObj_RotateColorRange, C2:1187)

- **What the code does.** The effect command `cycle_range` (`$B4 nn`) names two colours of a
  row as nibbles. For an ordinary actor `AnimScript_ExecCmd2Byte` (C1:D6EF) takes them in either
  order. For a set-up object it only stores the command in `Actor::colorCycle`, and
  `SetupObj_DoColorCommand` (C2:10D2) passes it through `SetupObj_RotateRowColors` (C2:1171) to
  `SetupObj_RotateColorRange` with first = high nibble, last = low nibble. The loop at
  C2:11B2-11BD copies words downwards from `last` and ends only when the index equals `first`
  (`cpy rotateFirstOffset / bne`). With first above last it never gets there on the way down:
  the index runs through 0 and `$FFFE`, and every word of 7E:0600-7F:05FF moves up two bytes
  (about 32,760 iterations, some 20 frames). The object's record is then two bytes out of place;
  its `state` holds another field (`$3000` in the runs seen), `ScriptedObj_Update` jumps through
  `ScriptedObj_States` with it (C2:3501, the word at C2:9504 = `$0007`) and the CPU runs away.
  One script has such an operand: the target script of spell `$18` (CHANGE FORM in the spell
  table) for spell level 8, at D1:916B, `cycle_range $B2`. `$B2` is also the sound id of the
  `sound` command that follows it. The other 93 `cycle_range` commands have first below last
  (`$2F` 90 times, `$05`, `$15`, `$1E`); the same spell's script for the lower levels has `$2F`.
- **Probably meant.** `cycle_range $2F`, as in the lower-level script.
- **In normal play.** Yes. It needs the spell's element at level 8 (the level cap,
  `eventFlags+252`, reaches 8 when event `$594` has run eight times), a cast that comes out at
  level 8 (`Spell_SetCastLevel`: chance (skill exp - 1) / 128, otherwise level 7), and a set-up
  object with a colour row as the target. Seen in the emulator with set-up types `$72` (map
  `0ED`) and `$66` (map `077`), cast from the ring menu; the crash comes about 20 frames after
  the effect starts. An ordinary monster hit by the same script is not affected. With the one
  byte D1:916E changed to `$2F` the same run does not crash. The state numbers themselves stay
  in range: the routines that write `SetupObject::state` of a scripted object count 0-6, and the
  three `extraStates` tables cover the states their own handlers reach.

### SetupObj_FindNearestCharacter leaves X at a character (C2:3224)

- **What the code does.** When slot 2 is skipped, the last `TAX` leaves X = 7E:E400 (the third
  character's record) instead of `setupCurObject`. Five callers then store
  `BossObject::targetSlot,x` at once, which writes into that actor record:
  - `Kilroy_ChooseIdleList` and `KettleKin_ChooseIdleList` (C2:3F96, C2:4216), which go on using X;
  - `Dragon_ChooseIdleSnow`, `Dragon_ChooseIdleRed` and `Dragon_ChooseIdleBlue` (C2:8B42, 8B88,
    8BD0).
  The other callers reload X from `setupCurObject` first. `SetupObj_FindFarthestCharacter` (C2:325A)
  ends the same way, but its three callers all reload X.
- **Probably meant.** X = `setupCurObject` on exit.
- **In normal play.** Whenever slot 2 is skipped during those bosses' target choice.

### SetupObj_MeasureCharacterOffsets leaves character 2's flags (C2:0E9B)

- **What the code does.** Only the flag bytes at +2 and +5 are cleared with `STZ`. A character to
  the right stores $80 into its byte, which clears it; while character 2 is not to the right, its
  byte at +8 keeps the previous call's bits 7 and 6.
- **Probably meant.** All three bytes cleared.
- **In normal play.** Yes, on every call; whether stale bits change a later test is not
  determined.

### Math_MultiplySigned8 negates with an 8-bit A (C2:2B68)

- **What the code does.** The negation of the product is written for a 16-bit A but runs with
  M = 8 (`SEP #$20` at the start, no `REP`).
- **Probably meant.** A 16-bit negation.
- **In normal play.** No: the routine is unreferenced.

### Tropicallo_SpawnBramblers looks up the second spot with a stale X (C2:4596)

- **What the code does.** After the first spawn a `TAX` leaves X = 1, so `Tropicallo_GetBramblerSpot`
  reads the second Brambler's `spawnParam` from the word at 7E:0043 (`joypadHeld`+1: the high byte of
  pad 1 and the low byte of pad 2), and the spot comes from `Tropicallo_BramblerSpots` + that word * 8
  + 4.
- **Probably meant.** X = `setupCurObject`, the entry at the Tropicallo's own `spawnParam` * 8 + 4.
- **In normal play.** Yes, whenever the second Brambler is spawned. With no button held in those
  bytes the word is 0, which gives the right spot for a Tropicallo with `spawnParam` 0; with one held
  the spot is read from elsewhere in bank C2.

### Brambler_Rest runs the parent's hit test (C2:4D20)

- **What the code does.** X still holds the parent when `Brambler_TestHit` is called, so the hit
  test, and the hit reaction it takes, are the parent's. Its parent test then reads the parent's
  `params`+0 (the Tropicallo's spawn count, 1 or 2) as a record address and compares the byte at
  7E:0094 + count (`state` of that "record") with the parent's death state.
- **Probably meant.** The Brambler's own hit test.
- **In normal play.** Yes, in every state 8.

### Jabberwocky_CheckDamage reads an x position without the actors base (C2:5951)

- **What the code does.** The x position compared is read at 7E:0002 + $200 * `targetSlot`. The
  `actors` base is never added.
- **Probably meant.** `Actor::xPos` of the target.
- **In normal play.** Yes, whenever an hp threshold is reached and a head withers.

### JabberHead_Wither clears the wrong word (C2:5A66)

- **What the code does.** When a `JABBERHEAD_DIE` command is pending, it calls
  `JabberHead_TakeCommand`, which leaves X = 2 * command (8), and then does `stz command,x` with that
  X: the store clears 7E:0089 (`setupCurPieces`) instead.
- **Probably meant.** The head's own `command` field cleared (`JabberHead_TakeCommand` has already
  cleared it).
- **In normal play.** Whenever the body dies while a head is withering.

### GreatViper_ReleaseTarget tests confusion instead of death (C2:7A29)

- **What the code does.** The test is an 8-bit `LDA Actor::status,x / BMI`, which reads bit 7 of
  the low byte: `STATUS_CONFUSED`.
- **Probably meant.** `STATUS_DEAD` (bit 15).
- **In normal play.** The test gives a different result only when the Great Viper is confused (the
  release is skipped) or dead (it goes ahead). Whether either happens while it holds a character is
  not determined.

## Boot program and Fx engine

### Joy_ReadPort1Auto / Joy_ReadPort2Auto return with P = 0 (7E:A573, 7E:A615)

- **What the code does.** The 16-bit `STZ` of the frame cell at $04 also clears the saved P byte
  above it, so the final `PLP` sets P = 0. The 0 is stored to `00:0094`, not to `joyForcedBits`
  (7F:0094).
- **Probably meant.** P preserved, and the store to `joyForcedBits`.
- **In normal play.** Yes: these are the boot program's pad readers.

### Title_ExitTaskMain / Title_FadeOut / Title_FadeIn leak a write node (7E:D0CC, 7E:D1DA, 7E:D20D)

- **What the code does.** When the brightness is already at its end value, or the exit task's
  fade-down reaches 0, the `Ppu_BeginWrite` node is neither queued nor returned. One write node
  leaks each time, and the exit task's fade-down stops at brightness 1.
- **Probably meant.** The node always queued or freed.
- **In normal play.** The exit task's case happens whenever a button is pressed before the title is
  up (`titleShown` clear). Whether `Title_FadeOut` or `Title_FadeIn` is ever called at its end value
  is not determined.

### Spr_Alloc's group path pulls too many bytes (7E:B6D0)

- **What the code does.** The group path ends with an unpaired `PLX` at 7E:B72A. X gets the saved
  DB byte and the spent counter, and the exit pulls 2 bytes too many, so the routine would crash.
- **Probably meant.** Balanced pushes and pulls.
- **In normal play.** No: both `Spr_Init` callers select single objects (A bit 0 set).

### Defer_Apply pushes the far-copy arguments in the wrong order (7E:C985)

- **What the code does.** For counts above 3 it calls `Util_CopyFar`, but it pushes each address
  before its bank, the reverse of `Util_CopyFar`'s order, so both pointers come out scrambled.
- **Probably meant.** Bank pushed first.
- **In normal play.** No: every node queued has a count of 1-3.

### Spr_RebuildOam counts down the wrong counter (7E:B840)

- **What the code does.**
  - The copy loop counts down the group counter `z:$01` instead of `z:$03`.
  - The branch at 7E:B856, taken when an allocation fails, reaches 7E:B8C6 with an 8-bit A.
    The `ADC #$0008` there was assembled for a 16-bit A.
- **Probably meant.** A rewrite of the OAM buffer in group order.
- **In normal play.** No: it is reached only from `Spr_ApplyOrder`, which is unreferenced.

### Credits_PrintLine indexes past its handler table for codes $81 and up (CC:0997)

- **What the code does.** Codes $7C-$7F select handlers 0-3, and bytes below $7C select the
  glyph handler (4). A byte of $80 also lands on handler 4. A byte of $81 or higher indexes past
  the five-entry `Credits_CharHandlers` table.
- **Probably meant.** Codes $80 and up treated as glyphs, or never used.
- **In normal play.** Not determined. That would need the staff-roll text, which this page does
  not reproduce.

### Fx_FreeSprites frees a buffer that is not a heap block (C1:3E7B)

- **What the code does.** It passes `fxOamBuffer` (`oamBuffer`, $0800) to `Fx_Free` along with
  the real blocks.
- **Probably meant.** Only `fxSprites` and `fxSpriteGroups` freed.
- **In normal play.** No: the routine is unreferenced.

### Fx_AllocStreaks clears posY's low byte (D3:FDBD)

- **What the code does.** Its 16-bit palette store also clears the low byte of the field after
  it, `posY`.
- **Probably meant.** An 8-bit store.
- **In normal play.** Yes, on every streaks record, with no visible effect: `Fx_MoveStreaks` places
  each visible streak's sprite through `Fx_SetSpriteFromFrameFar`, which writes `posY` before the
  sprite is drawn.
