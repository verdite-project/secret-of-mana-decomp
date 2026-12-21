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

### Stats_ReloadMonsterRecord never writes constitution (C0:474F)

- **What the code does.** It reloads a monster's attributes from its record. Record words +4 and
  +6 go to strength/agility and intelligence/wisdom; constitution (actor byte `$18A`) is never
  written.
- **Probably meant.** All five attributes reloaded.
- **In normal play.** Yes, whenever the routine runs; constitution keeps its earlier value.

### Stats_AddArmorBonusBits tests a RAM cell instead of a mask (C0:4B90)

- **What the code does.** It runs with DB = $7E (set by `Stats_SelectActor`). The test is
  `BIT $0040` (absolute), so it reads RAM `7E:0040` (`bg3ScrollY`). The bonus bits therefore
  depend on the BG3 scroll value, not on the armour.
- **Probably meant.** `BIT #$40`, a test of armour bit 6.
- **In normal play.** Yes, whenever the routine runs and bit 6 of bg3ScrollY differs from the armour bit.

### Combat_OnRevive compares the characters with constants (C8:E441)

- **What the code does.** The test should compare the revived character's bit (1, 2 or 4) with
  each controller's character mask (`controllerCharMask`, 7E:00D9-00DB) & 7. The code loads the
  immediates `#$D9`, `#$DA` and `#$DB`, the low bytes of those addresses, instead of the bytes
  stored there. & 7 gives 1, 2 and 3. Slots 0 and 1 therefore never match, and slot 2 always does.
- **Probably meant.** `LDA $D9` / `$DA` / `$DB`, the masks themselves.
- **In normal play.** Yes, on every revive.

### Status_DrawAttributes prints 15 values but copies 10 (C7:66E1)

- **What the code does.** It copies ten words of attributes but prints fifteen in three rows of
  five, so words 10-14 show whatever the buffer already holds. Bars are drawn only for words 0-9
  (`Status_DrawAttributeBar` tests `cmp #$0A`).
- **Probably meant.** Fifteen words copied.
- **In normal play.** The status screen runs this every time it opens. Whether words 10-14 already
  hold the right values from earlier code is not determined.

### RingMenu_FindController never reads controller 2's mask (C0:6A73)

- **What the code does.** It compares `controllerCharMask` bytes 0 and 1 with the character. When
  neither matches it returns controller 2 without reading byte 2.
- **Probably meant.** All three bytes compared.
- **In normal play.** Yes: a character with no controller gets controller 2.

## Field, actors and text

### Ui_Init clears 256 bytes instead of $30 (C0:0E40)

- **What the code does.** `LDA #$30` loads the count, and the next instruction, `LDA #$00`,
  overwrites it. The `DEC A / BNE` loop then clears 256 bytes from `dialogueFlags`+X.
- **Probably meant.** $30 bytes cleared.
- **In normal play.** Yes, every time the dialogue state is initialised.

### Oam_Clear clears oamHighBit instead of setting it (C0:E355)

- **What the code does.** It loads `LDA #$01` at C0:E37B, then clears `oamHighBit` with `STZ`. The
  loaded value is never used.
- **Probably meant.** `STA`, which stores 1.
- **In normal play.** Yes, on every call.

### Field_DrawBg3SceneColumn builds 18 rows but uploads 12 (C0:A4EE)

- **What the code does.** It builds 18 tilemap words for the picture column. The DMA writes only
  `DASL7` = $18 bytes, so 12 words are uploaded. `DASH7` is 0 at that point: the OAM DMA earlier in
  `Field_Nmi` leaves the count at 0, and `Map_UploadTilemapStrips` only clears `DASH7`. Rows 12-17
  never reach VRAM.
- **Probably meant.** $24 bytes, the full column.
- **In normal play.** Yes, whenever the BG3 scene picture is drawn.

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

- **What the code does.** Opcode E3 tests the speed signs with `BIT z:$80`, which reads a byte of
  the stack frame, not the sign of the speed.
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

### Ai_OpJchargeLevel reads the wrong entry for slots 4 and 5 (C1:2226)

- **What the code does.** The index into `aiChargeLevel` is (Y & $0600) >> 9, so slots 4 and 5
  read entries 0 and 1.
- **Probably meant.** The acting actor's own slot.
- **In normal play.** Whenever a monster in slot 4 or 5 runs this opcode.

### Ai_RunAndApplyAction contains an RTS on a JSL path (C1:DADC)

- **What the code does.** The routine is entered with `JSL` (action `$C0` path), but the code at
  C1:DADC returns with `RTS`. If taken, it pulls a 2-byte return address from a 3-byte one.
- **Probably meant.** `RTL`.
- **In normal play.** Not determined.

### AnimScript_GetSoundPan reads X where Y was loaded (C1:D503)

- **What the code does.** On the non-zero path it loads `pendingSpellCaster` into Y. It then
  reads `screenX,x` again, and restores Y at once. Both paths give the acting actor's pan.
- **Probably meant.** `screenX,y`, the caster's position.
- **In normal play.** Yes, but with no visible effect beyond the pan always following the actor.

## Set-up objects and bosses

### Scripted objects can jump past their state table (ScriptedObj_Update, C2:34D8)

- **What the code does.** States 0-3 run the action list and 4-6 are the death states, through
  `JMP (ScriptedObj_States,X)` at C2:3501. A state of 4 or higher goes through
  `BossObject::extraStates` only when that field is set. With the field clear, a state of 7 or
  higher reads past the seven-entry table. In the case seen, the CPU jumped to C2:0007, inside an
  instruction, and ran away.
- **Probably meant.** States beyond 6 only for objects with `extraStates`.
- **In normal play.** Not determined. The crash has been seen only with forced states: the party
  kept alive and boss maps entered out of story order (Mech Rider on map `0ED`, set-up type `$66`
  on map `077`).

### SetupObj_FindNearestCharacter / SetupObj_FindFarthestCharacter leave X at a character (C2:3224, C2:325A)

- **What the code does.** When slot 2 is skipped, the last `TAX` leaves X = 7E:E400 (the third
  character's record) instead of `setupCurObject`. Several callers then store
  `BossObject::targetSlot,x` at once, which writes into that actor record:
  - Kilroy, Kettle Kin and Gigas ChooseIdleList;
  - `Dragon_ChooseIdleSnow`, `Dragon_ChooseIdleRed` and `Dragon_ChooseIdleBlue` (C2:8B42, 8B88,
    8BD0);
  - `Brambler_FindTarget` (C2:4BEC).
- **Probably meant.** X = `setupCurObject` on exit.
- **In normal play.** Whenever slot 2 is skipped during those bosses' target choice.

### SetupObj_MeasureCharacterOffsets leaves character 2's flags (C2:0E9B)

- **What the code does.** Only the flag bytes at +2 and +5 are cleared with `STZ`. Character 2's
  byte at +8 keeps stale bits.
- **Probably meant.** All three bytes cleared.
- **In normal play.** Yes, on every call; whether stale bits change a later test is not
  determined.

### Math_MultiplySigned8 negates with an 8-bit A (C2:2B68)

- **What the code does.** The negation of the product is written for a 16-bit A but runs with
  M = 8 (`SEP #$20` at the start, no `REP`).
- **Probably meant.** A 16-bit negation.
- **In normal play.** No: the routine is unreferenced.

### Tropicallo_SpawnBramblers looks up the second spot with a stale X (C2:4596)

- **What the code does.** After the first spawn X = 1, so the second Brambler's spot is looked up
  with the byte at 7E:0043 (`joypadHeld`+1) as its `spawnParam`.
- **Probably meant.** Spot 4 of `Tropicallo_BramblerSpots`.
- **In normal play.** Yes, whenever the second Brambler is spawned.

### Brambler_Rest runs the parent's hit test (C2:4D20)

- **What the code does.** X still holds the parent when `Brambler_TestHit` is called, so the hit
  test, and the hit reaction it takes, are the parent's.
- **Probably meant.** The Brambler's own hit test.
- **In normal play.** Yes, in every state 8.

### Jabberwocky_CheckDamage reads an x position without the actors base (C2:5951)

- **What the code does.** The x position compared is read at 7E:0002 + $200 * `targetSlot`. The
  `actors` base is never added.
- **Probably meant.** `Actor::xPos` of the target.
- **In normal play.** Yes, whenever an hp threshold is reached and a head withers.

### JabberHead_Wither clears the wrong word (C2:5A66)

- **What the code does.** After `JabberHead_TakeCommand`, X = 2 * command, and the routine does
  `stz command,x` with that X.
- **Probably meant.** The head's own `command` field cleared.
- **In normal play.** Yes, whenever a head withers.

### GreatViper_ReleaseTarget tests confusion instead of death (C2:7A29)

- **What the code does.** The test is an 8-bit `LDA Actor::status,x / BMI`, which reads bit 7 of
  the low byte: `STATUS_CONFUSED`.
- **Probably meant.** `STATUS_DEAD` (bit 15).
- **In normal play.** Yes, whenever the routine runs.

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
- **In normal play.** Yes, on the title screen.

### Mem_FreeBlocks accepts an address inside a run (7E:B00F)

- **What the code does.** An address inside a run is not rejected. It frees that run's tail.
- **Probably meant.** Only run start addresses accepted.
- **In normal play.** Not determined: it depends on the callers' addresses.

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
- **In normal play.** Yes, on every streaks record. Whether a later write sets `posY` again is
  not determined.
