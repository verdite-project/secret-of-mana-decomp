# Defects in the original game code

The source reproduces the ROM byte for byte, so these defects are kept as they are. Each entry
gives the routine, what the code does, what was probably meant, and whether it can happen in
normal play when the code shows that. Where the page says "not determined", the code alone does
not show whether normal play reaches the case. The routine headers in `db/modules/*/comments.txt`
describe the same behaviour.

Contents: [combat and menus](#combat-and-menus), [ring menu and shop](#ring-menu-and-shop),
[field, actors and text](#field-actors-and-text), [world map](#world-map),
[event scripts](#event-scripts), [sound](#sound), [AI scripts](#ai-scripts), [magic](#magic),
[set-up objects and bosses](#set-up-objects-and-bosses),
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

### Combat_RollHit adds the status byte to the hit chance (C0:5076)

- **What the code does.** The hit-chance buff delta is taken as A / 4. Without `STATUS_TANGLED`
  nothing reloads A after the status test, so A still holds the low byte of the status word and the
  delta is status / 4. With `STATUS_TANGLED` A holds the adjusted hit chance, and the delta is that
  value / 4.
- **Probably meant.** `LDA hitChance` before the shifts on both paths.
- **In normal play.** Yes, on every hit roll by an actor without `STATUS_TANGLED`.

### Combat_CheckSpecies reads the target's attack word (C0:50CC)

- **What the code does.** The routine takes X = target and Y = attacker. It loads the word
  `attackSpecies` / `attackElement` with X and tests it against the target's `resistMask` and
  `weakMask`, so the target's own attack bits are compared with its own resistances. The
  attacker's word, at the same offset with Y, is never read; Y is used only for the saber count
  that follows.
- **Probably meant.** `LDA attackSpecies,y`, the attacker's word against the target's masks.
- **In normal play.** Yes, on every hit that runs this routine: `damageMultiplier` comes out 1, 2
  or 4 from the target's own fields, whatever the attacker's weapon or saber element.

### Combat_ForgetSlot clears lastHitBy where weaponHitBy matched (C0:434C)

- **What the code does.** For each of slots 0-5 it forgets the removed slot: a matching
  `aiTargetA` / `aiTargetB` becomes `$FF` and a matching `lastHitBy` `$0F`. When `weaponHitBy`
  matches, the `$FF` is stored into `lastHitBy` instead, so `weaponHitBy` keeps the removed slot.
- **Probably meant.** `STA weaponHitBy,y`.
- **In normal play.** Yes, whenever an actor whose slot is held in another record's `weaponHitBy`
  reaches 0 HP (`Combat_OnHpZero`, the only caller). What a stale `weaponHitBy` changes later is not
  determined.

### Combat_ResetPartyState clears the Mana Magic timers through the character offset (C0:4C46)

- **What the code does.** Inside the loop over the three characters (X = 0, `$200`, `$400`) a
  16-bit `STA manaMagicTimerA,x` clears the timer pair for X = 0, and the words at 7E:CE78 and
  7E:D078 for the other two characters.
- **Probably meant.** The two timers cleared once, outside the per-character loop.
- **In normal play.** Yes, on every load (`Save_LoadSlot`). No reference to 7E:CE78 or 7E:D078 is
  known, so no effect was found.

### The battle message queue does not handle twelve records (C0:5CD5, C0:5962)

- **What the code does.** The queue has twelve 30-byte records.
  - `BattleMsg_NewAtTail` loads `Y = $0186` when `battleMsgCount` is 12, and the next instruction
    overwrites Y with the tail record's offset. A full queue therefore overwrites the record at
    the tail, and the count goes on to 13.
  - `BattleMsg_QueueMagicRepelled` scans for a waiting copy of its message with a count of `$0B`,
    so record 11 is never checked.
- **Probably meant.** A full queue refused or handled at the `$0186` load, and twelve records
  scanned.
- **In normal play.** Not determined: it needs twelve messages waiting at once, or the waiting
  copy in record 11.

### Treasure_GiveDrop adds gold with X not loaded (C8:E1E0)

- **What the code does.** `Gold_AddOrSubtract` subtracts when X = `GOLD_SUBTRACT` (`$37`) and adds
  otherwise. `Treasure_GiveDrop` calls it with X still holding monster type * 5, so a drop of
  type 11 (11 * 5 = `$37`) would take the gold away.
- **Probably meant.** X loaded with a value other than `$37` before the call.
- **In normal play.** No: the drop record of type 11 has kind bits 6-7 = 1 (two items), so it never
  reaches the gold path.

### Save_StoreLatestCounter reseals a slot from the primary copy only (C7:5653)

- **What the code does.** For each usable slot `Save_LocateCursorSlot` picks the copy that is good
  (primary or backup), but `Save_GetCursorSlotOffset` then reloads X with the plain slot offset.
  `Save_SealSlot` (C7:56A9) computes the checksum of the primary copy at that X and writes it into
  both copies.
- **Probably meant.** The checksum of the good copy, or a copy of the good copy over the bad one
  first.
- **In normal play.** Only with a damaged primary copy: after the next save the slot's backup gets
  the bad primary's checksum, so the backup no longer passes the check either.

### Status_PutAilments never counts its rows (C7:68E7)

- **What the code does.** `ailmentRowCount` is cleared at the start and never incremented, so the
  cap of four rows never applies and the padding loop always adds four empty rows. The clear is a
  16-bit `STY`, which also zeroes the byte after it, `windowTextColumns` (7E:A16A), and the later
  16-bit reads of `ailmentRowCount` take that byte as the high byte.
- **Probably meant.** `ailmentRowCount` + 1 per row printed, in an 8-bit cell.
- **In normal play.** Yes, every time the status screen lists ailments. `Menu_RenderTextLine` sets
  `windowTextColumns` again; whether anything reads the cleared value first is not determined.

### Menu_WidgetControllerBlock compares the controller mask with a slot number (C0:2650)

- **What the code does.** It looks for the controller that drives the menu's character by comparing
  each `controllerCharMask` byte with `menuCharacter` + 1 (1, 2 or 3). The masks hold the character
  bit (1, 2 or 4), so character 2 never matches, and X runs on to 3, which reads
  `controllerConfig`+3, the byte after the three controller entries.
- **Probably meant.** The character bit (1 << `menuCharacter`).
- **In normal play.** Yes, whenever this block is drawn for the third character.

### WindowEdit_CopyColourTriple indexes with a stale high byte (C7:6106)

- **What the code does.** `WindowEdit_LoadPreviewColours` (C7:60D7) calls it twice with the triple
  number in A. It clears the high byte of A (`lda #$00 / xba`) only before the first call. The
  routine does `REP #$20 / ASL`, so it uses all 16 bits of A, and its copy loop leaves the last
  colour byte it copied in the high byte (`xba` around each `lda f:Pal_WindowColourSets,x`). The
  second call therefore takes (last byte * 256 + triple) * 6 as the index, truncated to 16 bits,
  and reads its 6 bytes up to $FFFF past `Pal_WindowColourSets` (D2:DB80), into bank D3: with a
  last byte of $73 the index is $B200 and the read is D3:8D80, sprite frame data. The bytes go to
  `windowEditColours`+8 and on, and from there four of them to the colours $1D and $1F of the
  window preview.
- **Probably meant.** The high byte cleared before the second call too, or an 8-bit index.
- **In normal play.** Yes, on the window edit screen, whenever the first triple's last byte is not
  0. Whether the wrong colours are visible there is not determined.

### MagicLevels_ShowDetail counts its loop with the register it overwrites (C7:649E)

- **What the code does.** The loop over the six spells of a spirit counts with Y (`ldy #$0006 ...
  dey / bne @nextSpell`). Each known spell's row loads its description address into Y (`lda
  f:EventScripts_High+2862,x / tay / jsr MenuText_PutScriptString`), and the print leaves Y at the
  end of that string. After the last known spell the loop therefore runs on until Y reaches 0,
  through the remaining bits of the known-spell byte (which are 0, so it only counts): about $8ECE
  = 36,558 idle passes in the original (traced).
- **Probably meant.** The counter saved around the row (`phy` / `ply`) or kept in memory.
- **In normal play.** Yes, every time the detail is shown for a spirit with a known spell whose
  bit is not the last one. The effect is a delay of a few frames before the screen is complete;
  nothing is printed wrongly. The delay depends on where the description text lies in bank CA, so
  a build that moves that text changes it (docs/relocation.md).

## Ring menu and shop

### Shop_OpenSell tests the inventory before it sets the sell mode (C0:6644)

- **What the code does.** `Shop_OpenSell` calls `Inventory_HasEntries` to find something to sell,
  and only afterwards stores `shopMode` = `SHOP_SELL`. `Inventory_HasEntries` picks its rule from
  `shopMode`: with the 0 that `RingMenu_Run` stores, it counts armour only; with the 1 or 3 left by
  an earlier buy or forge screen it always reports entries.
- **Probably meant.** `shopMode` = `SHOP_SELL` stored before the test.
- **In normal play.** Yes, on every sell screen. When the sell screen is the first one opened since
  the ring menu cleared `shopMode`, a party with items but no armour gets the screen closed at
  once; after a buy or forge screen the test never closes it.

### Equip_ApplyWeaponType indexes the weapon table by item * 4 (C0:76A5)

- **What the code does.** It builds item * 12 for the 12-byte `Stats_Weapons` records, but a `PLA`
  then reloads the item * 4 it had pushed, so the weapon type is read from the record at item * 4.
- **Probably meant.** The item * 12 sum as the index.
- **In normal play.** Yes, on every equip change, with no effect found: both callers
  (`RingMenu_RecordEquipChange`, C0:75A9; `Equip_StoreForCharacter`, C0:7858) are followed by a
  stats recalculation that writes `weaponType` again from the right record.

### RingMenu_LoadShopkeeperPalette scales the palette index by $200 (D0:CDDF)

- **What the code does.** `RingMenu_GetPaletteIndex` returns 0, or 4 when `ringFlags` bit 0 is
  clear. The code turns it into an offset with `XBA / ASL` (* `$200`) where the 32-byte palette rows
  need * 32, so index 4 writes to 7E:0F02-0F21, outside the palette shadow. It copies 16 colours
  from records that are 30 bytes apart, and no palette upload is requested on that path.
- **Probably meant.** Index * 32, 15-colour records, and an upload request.
- **In normal play.** Index 0 lands on the intended row. Whether the index-4 case (`ringFlags`
  bit 0 clear) reaches this routine is not determined.

### RingMenu_SetNameCode puts the byte after typeId into the help text (D0:D43B)

- **What the code does.** On the monster path it reloads `typeId` as a 16-bit word without the
  `AND #$00FF` used a few instructions before, so the byte that follows `typeId` in the record is
  stored into `ringHelpText`+4 with it. The `$EA` case stores 0 there with `STZ`.
- **Probably meant.** The masked byte, so that +4 holds 0 as in the `$EA` case.
- **In normal play.** Yes, whenever the ring help names a monster. Whether that byte is non-zero
  and what the text code does with it is not determined.

### RingMenu_AppendItemCount ends the string one byte late (D0:D66C)

- **What the code does.** `RingMenu_AppendDigit` returns with X past the last digit (+8), and the
  end marker is stored with `STA $01,x`, at +9. The byte at +8 keeps what the buffer held before.
- **Probably meant.** The end marker at +8 (`STA $00,x`).
- **In normal play.** Yes, whenever an item count is appended. What the stale byte at +8 shows is
  not determined.

### RingMenu_DisableUnusableWeapons tests Mana Magic timer A twice (D9:FD90)

- **What the code does.** The Mana Sword needs both Mana Magic timers running
  (`Stats_CheckManaSwordTimers`, C0:499A, tests B and A). This routine tests `manaMagicTimerA`
  twice and never `manaMagicTimerB`.
- **Probably meant.** The second test on `manaMagicTimerB`.
- **In normal play.** It differs from the intended test only while timer A runs and timer B does
  not. Whether that state occurs while the ring menu is open is not determined.

### RingMenu_BuildPalettes copies colours for an empty entry from past its table (D0:CB1F)

- **What the code does.** For each ring entry it sets X to the colours of the entry's icon
  (`RingMenu_IconColours` + 10 * the high byte of the entry word). For an empty entry (`$FFFF`) it
  skips that, but still calls `RingMenu_CopyIconColour` five times, with X still holding the RAM
  address of the entry word (`ringEntryWords` + 2 * entry, `$1880`-`$18A9`). D0:CBA2 `lda
  f:RingMenu_IconColours,x` then reads D2:E180-E1A9, $1880 bytes past the table (inside
  `Unused_Glyphs12`), into the empty entry's palette.
- **Probably meant.** The colours skipped (or zeroed) for an empty entry.
- **In normal play.** Yes, whenever a ring has an empty entry. The colours belong to a palette
  slot whose entry draws no icon; in the run that showed it (the magic ring, frames 4,510-5,891
  of `magic_forced.inp`) nothing on screen changed.

## Field, actors and text

### Trigger_SetupForMap streams slot 6 from bank 0 (C0:BEAA)

- **What the code does.** While event flag 0 is clear and `mapEntityMode` bit 7 is set (the
  opening), it copies `tileBank` of actor slot 4 to slot 6 and sets slot 6's `framePieceCount` to
  4. Slot 6's tile-stream words are still the `$CB00` that `Party_InitForMap` fills the whole
  `tileStreamList` with (the address of a buffer in bank `$7E`), and `tileBank` is written only by
  `Object_LoadTypeRecord`, so with slot 4 not set up it is 0. `Sprite_StreamObjects6To8Tiles`
  (C1:ABC7) then DMAs four pieces from `00:CB00`, code of `Map_RefreshLayersFar`, into the sprite
  tiles of slot 6.
- **Probably meant.** Not determined: the copy looks like set-up for an object that slot 6 would
  show; with no frame parsed for it the stream words are only the fill.
- **In normal play.** Yes, in the opening (traced in `play_sword.inp` frames 1,895-4,637: 496 VRAM
  bytes hold those code bytes until the slot is streamed again). Whether those tiles are drawn is
  not determined; the picture of the run shows nothing of them.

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

### TileAnim2_Setup runs its build loop 65,536 times for an empty set (C1:B1C8)

- **What the code does.** The record count of set n is (word n + 1 - word n) / 2 of
  `TileAnim2_FramePtrs` (C8:0600), capped at 16. For an empty set it is 0, and the loop
  `dec tileAnimRecordsLeft / bne` decrements before it tests, so it builds 65,536 records. It
  reads them as words of bank C8, two bytes apart from the set's start, wrapping at the bank end; it
  writes each record with a 16-bit index into bank `$7F` from 7F:8200 on and its frames from
  `tileAnimSrcFrame` on, both of which run on through the bank, and it reads the record's mode
  back with an 8-bit index from slots that by then hold frame data. In an emulator run that
  enters map `$1F0` the original crashes within 1,541 frames (program counter at `00:FFFF`).
  `tileAnim2Count` is stored as 0, so the per-frame and NMI code see no record.
- **Probably meant.** No build when the count is 0 (a test before the loop).
- **In normal play.** No: the only maps that reach it are `$1F0-$1FF`, and no door trigger or
  event warp leads there (door `$0CB`, the only door to them, is in none of the map trigger lists
  and is the operand of no `warp` in the event scripts). Those 16 maps have no header record in
  the map data: their words in `Map_ObjectPointers` (C8:73E0-73FF) all hold `$E068`, the address
  where the map object data ends, so `Map_LoadHeader` reads their 8 header bytes from
  C8:E068-E06F, the start of the run of `$FF` filler bytes at C8:E068-E0AF (code follows at
  C8:E0B0). Header byte 0 = `$FF` has bit 6 set and selects set `$3F` = 63, whose two words in
  `TileAnim2_FramePtrs` are both `$06C0`: no records. Every other map whose header byte 0 has
  bit 6 (its own header, or for a map without a block of its own the next map's) selects one of
  the ten sets that have records (0, 1, 2, 5, 14, 15, 22, 23, 26 and 27).

### Controller_ReassignCharacter turns character bit 4 into slot 4 (C0:BDD4)

- **What the code does.** To test whether the character a controller would take is busy, it turns
  the character mask into a slot with `DEC / CMP #3 / BNE / LDA #4`. That is the slot-to-bit
  conversion of `@takeFirstFree` (slot 2 -> bit 4) run in the wrong direction: mask 4 becomes 3 and
  then 4, so character 2's test reads the record at `actors`+`$800`, monster slot 4.
- **Probably meant.** Mask 4 -> slot 2.
- **In normal play.** Whenever a controller is reassigned toward the third character. The result
  then depends on monster slot 4's record; how often that changes the choice is not determined.

### Party_TestObjectContactInRange branches into 8-bit code with a 16-bit A (C1:CFD6)

- **What the code does.** When `contactEvent` is already recorded, the `BNE @blockMovement` at
  C1:CFD6 is taken after the `REP #$20` at C1:CFD2, but the code at C1:D017 was assembled for an
  8-bit A. The 16-bit loads and stores there take the next byte as well, and an immediate such as
  the `AND #$80` at C1:D022 takes one more operand byte, so the bytes after it run as other
  instructions.
- **Probably meant.** `SEP #$20` before the branch.
- **In normal play.** Not determined: the stores of A are harmless while the `xSpeed` / `ySpeed`
  words are 0, and whether the immediate path is reached with A 16-bit was not traced to the end.

### Party_StrikeMapTile and Entity_IsInWindow wrap with the other layer's size (C1:D40F, C0:DFBC)

- **What the code does.**
  - `Party_StrikeMapTile`: on the layer 1 path the wrap adds `layer2PixelHeight` (`z:$C6`) instead
    of `layer1PixelHeight` (`z:$C2`).
  - `Entity_IsInWindow`: the layer 2 window wraps with `layer1Width` / `layer1Height` (`$9C` /
    `$9D`, C0:DFBC and C0:DFCC) instead of `layer2Width` / `layer2Height` (`$A0` / `$A1`).
- **Probably meant.** Each layer wrapped with its own size.
- **In normal play.** It matters only on maps whose two layers differ in size and only when the
  position wraps. How often that happens is not determined.

### AttackAnim_GetTargetRange reads the wrong records and keeps the wrong distance (C1:E4CC)

- **What the code does.**
  - On the monster branch the candidate positions are read from `actors`+`$200`+`charOffsets`+3,x
    and `actors`+`$400`+`charOffsets`+6,x (C1:E5CC, C1:E5E8), which adds a record size to an offset
    table that already holds the record offsets.
  - On both nearest-target branches, when the third candidate wins (C1:E59B, C1:E60A), A still holds
    the distance of the first or second candidate, and that value is returned.
- **Probably meant.** `actors`+`charOffsets`+3 / +6,x, and the third candidate's own distance.
- **In normal play.** The monster branch never runs: only a character attacker enters with carry
  clear ([dead-code.md](dead-code.md#dead-branches-inside-live-routines)). On the character
  branch (C1:E59B) the wrong distance is returned when the third candidate (object 5) wins; the
  range feeds the attack animation's reach, and whether that is visible is not determined.

### TileGfx_LoadAnimatedTiles indexes the tile sets without the $3F mask (C1:F5D0)

- **What the code does.** It indexes the `$41`-byte records of `TileAnim_Sets` (C8:0400) with the
  map header byte as it is, flag bits 6-7 included. `TileAnim_Setup` and `TileGfx_LoadList` mask
  the same byte with `$3F`. Most map headers have bit 6 or 7 set, so the first pages are loaded from
  a record 64, 128 or 192 sets further on.
- **Probably meant.** `AND #$3F` before the index.
- **In normal play.** Yes, on every map whose header byte has bit 6 or 7 set. Whether the uploads of
  `TileAnim` replace those pages before they are seen is not determined.

### TileAnim2_BuildWideRight has no counter in its loop (C1:C195)

- **What the code does.** The loop `JSR TileAnim2_WideShiftRight / BNE` has no `DEX`; it ends only
  when the address it steps wraps, so it writes over bank `$7F`.
- **Probably meant.** A counted loop.
- **In normal play.** No: the routine serves mode 11, and no record of the TileAnim2 sets uses that
  mode (the modes used are 1, 4, 6, 7, 9 and 12).

### Layer_SetScrollMode mode 2 falls into the next case (C2:A788)

- **What the code does.** Mode 1 stores `$55` at +6 and returns. Mode 2 stores `$80` at +6 but has
  no `RTS`, so it falls through to the store at +7 with A still `$80`. `Layer_AutoScrollConstant`
  then steps by the high byte of fraction + speed, `$80` or `$81`, which `Camera_ScrollLayer1X` and
  its siblings read as sign and magnitude: a step of 1 pixel backward every other frame (mode 10
  takes the same path after its store at +5).
- **Probably meant.** `RTS` after the mode 2 store, as in mode 1.
- **In normal play.** Yes, wherever a map selects a scroll preset with mode 2 on a layer that is
  present: preset 7 (layer 2) is selected by 5 map headers and preset 8 (layer 1) by 10.

### Layer_SetWaveFromTable stores its modes one record late (C2:A7CD)

- **What the code does.** The two mode stores use Y after it has already been advanced, so they land
  one record late; for layer 2 the second lands at `layerScrollState`+`$42`. The A * 2 computed
  before them is not used.
- **Probably meant.** The stores before Y is advanced.
- **In normal play.** No: it runs only when byte 3 of the scroll preset has a non-zero nibble.
  Presets 0-19 have 0 there; only the `$FF` filler presets 20-31 do, and no map header selects them.

### Palette_BuildBlendSteps skips the index reset for a colour with bit 15 (C2:BDCB)

- **What the code does.** A colour word with bit 15 set branches to `@storeStep` past the `LDY #$00`,
  so Y keeps the low byte of the caller's colour offset (index registers 8-bit) and the copies of
  that colour land past their slots.
- **Probably meant.** Y reset on both paths.
- **In normal play.** The caller is `PaletteAnim_SetupEntry`, kinds 3 and 4; kind 4 is used by 11
  entries. Whether any colour they blend has bit 15 set is not determined.

### PaletteAnim_SetupEntry kind 3 blends toward a table in the wrong bank (C2:BD3C)

- **What the code does.** Kind 3 points the blend target at 01:BEFD, which reads C1:BEFD, code in
  bank `$C1`. C2:BEFD holds 32 zero bytes, 16 black colours.
- **Probably meant.** Bank `$C2`, a blend toward black.
- **In normal play.** No: no palette animation entry has kind 3.

### Oam_HideUnused writes the high table when OAM is full (C0:BCC3)

- **What the code does.** Its closing store runs even when `oamIndex` is `$200` (all 128 sprites
  used; `Oam_AddPieces` stops there), and writes `$E0FF` to `oamHighBuffer`+0/+1, the size and x
  high bits of sprites 0-7.
- **Probably meant.** The store skipped when no sprite is left to hide.
- **In normal play.** Only on frames that fill all 128 sprites. How often that happens is not
  determined.

### Camera_StepAndRedraw clears the sprites it has just drawn (C0:C04A)

- **What the code does.** After `Object_DrawAll` and `Oam_HideUnused` it calls `Oam_BeginFrame` a
  second time before waiting for NMI. That clears the OAM high table (`oamBuffer`+`$200`-`$21F`),
  resets `oamIndex`, and runs `Fx_UpdateFieldEffectFar` again when event flag `$F7` is set. The
  sibling `Field_ShiftPartyAndPanCamera` (C0:C080-C09B) has no second call.
- **Probably meant.** One `Oam_BeginFrame` before the drawing.
- **In normal play.** Yes, on every step of `Field_ScrollCameraForRingMenu`, its caller. The effect
  on screen is not determined.

### Sprite_SetupPieceMorph overwrites the extra start pieces (C2:A5E9)

- **What the code does.** When the start shape has more pieces than the target, the extra pieces are
  copied into the buffer from entry 0 (X and Y are restored by `PLX` / `PLY`), and the step loop
  that follows writes over those entries. Entries target..start-1 keep raw target offsets, while
  +`$60` holds the actor's piece count.
- **Probably meant.** The extra pieces copied after the target's entries.
- **In normal play.** Not determined: it needs a morph whose start shape has more pieces than the
  target.

### WeaponTrail_Update's up step is one pixel too long (C2:C39D)

- **What the code does.** The up step negates the advance with `EOR #$FFFF / ADC` while the carry is
  clear (bit 0 shifted out by the `LSR` before it), so it computes posY - advance - 1. The left step
  (C2:C371) runs with the carry set and is exact.
- **Probably meant.** `SEC` before the add, as on the left step.
- **In normal play.** Yes, on every trail segment that moves up: one pixel more than the other
  directions.

### Unused_Hud_ClearForAiAllies never advances its record (C1:E2BC)

- **What the code does.** The loop adds `.sizeof(Actor)` to A but never moves the sum to X, so every
  iteration works on the same record.
- **Probably meant.** `TAX` after the add.
- **In normal play.** No: the routine is unreferenced.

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

### WorldMap_PushRoamingSprite pushes across Flammie when the gap wraps (C2:B091)

- **What the code does.** The gap is flightX - roamerX on the 4096-wide map. When the sprite comes
  within 128 on its own side, it is moved 128 further out on that side. In the two wrapped cases
  (gap below -`$7FF`, or `$800` and above) the gap is unwrapped but the side is not swapped, so the
  sprite is placed on the side opposite the one it came from: across Flammie.
- **Probably meant.** The side taken from the unwrapped gap.
- **In normal play.** Only near the x seam of the map. What it looks like is not determined.

### World_LoadMarkerGraphics copies one colour too many (C2:B793)

- **What the code does.** It copies 16 words (`LDX #$1E`) to `spritePaletteShadow`+`$E2`, colours
  1-15 of sprite palette 7. The 16th word, read from just past `World_MarkerPalette`, lands on
  `oamBuffer`+0, the x and y of sprite 0.
- **Probably meant.** 15 words (`LDX #$1C`).
- **In normal play.** Yes, whenever the marker graphics load. Whether sprite 0 is rewritten before
  the next OAM upload is not determined.

## Event scripts

### Event_OpIfController loops for ever on a controller byte with bit 7 (C1:F085)

- **What the code does.** With operand high nibble 0, opcode `$3B` checks whether
  `controllerCharMask` byte 0 or 1 has bit 7 set, and in that case branches back to
  `@storeTestMask` (C1:F085, C1:F089). That path stores the byte as the test mask, reloads the same
  operand and comes to the same test again, so the script engine never returns.
- **Probably meant.** A branch past the test, to a "busy" result.
- **In normal play.** No: no event script uses opcode `$3B`.

### Event_OpCombineFlags retries one byte into its instruction (C1:F1EA)

- **What the code does.** Opcode `$48` steps the script pointer by 1 before it branches into
  `Event_CombineFlag`, which steps 3 more on a non-zero result and none on a zero result. A zero
  result is meant to retry the opcode next frame, but the 1-byte step stays, so the retry starts at
  the operand byte.
- **Probably meant.** The extra byte stepped only together with the other three.
- **In normal play.** No: no event script uses opcode `$48`.

### Event_OpWait has no test for a trigger actor without a controller (C1:EC26)

- **What the code does.** For a wait for a button, it takes the controller index as the trigger
  actor's `controllerMask` - 1. A mask of 0 gives index `$FF`, and the clear of
  `controllerNewButtons,x` goes to 7E:01CB. `Event_WaitButton` (C1:F31C) has the test and uses
  controller 0 in that case.
- **Probably meant.** The same test as in `Event_WaitButton`.
- **In normal play.** Not determined: it needs a `wait_button` in a script started by an actor that
  no controller drives.

## Sound

### Sound_PlaySong never tests the last sample slot's keep word (C3:034E)

- **What the code does.** To find the last kept sample slot, the loop starts at X = `$1E` and reads
  `soundSlotKeep`-2,x, so the first word tested is slot 14's; slot 15's keep word is never read.
- **Probably meant.** X = `$20` at the start.
- **In normal play.** Not determined: it matters only when slot 15 holds a kept sample while a new
  song does not fit.

### Sound_PlaySong sends one word past the song (C3:0230)

- **What the code does.** The song is sent to the sound CPU a word at a time with X = the length
  from the song's length word: `dex / dex / bpl` runs the loop once more after X reaches 0 (or 1),
  so L + 2 bytes are sent for an even length L and L + 1 for an odd one. The extra bytes are the
  start of the next song's length word (for the last song, the first stale byte at C5:FF65) and
  land in sound RAM right after the song. The run follows the source over a bank boundary (`iny /
  bne / inc`): song 5 lies at C4:FDE4-C5:06B8.
- **Probably meant.** `bne` after the decrement, or the count taken as L - 2.
- **In normal play.** Yes, on every song upload; nothing was seen to read the extra word.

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
    all three targets are taken or none. For the monster group that record is slot 3, and a caster
    is refused as its own target: a caster in slot 3 never casts, and one in slot 4 or 5 casts on
    slots 3-5, itself and empty slots included, when slot 3 is a valid target.
- **Probably meant.** All three tests applied, and each group member tested.
- **In normal play.** Whenever a script uses opcode EA (type `$2D`). Seen in the emulator both
  ways: with the caster in slot 4 the spell runs with the target bytes `04 05 06` (slot + 1), and
  with the caster in slot 3 nothing is cast (`ai_group_monsters_slot4` and `ai_group_monsters` in
  `tools/emu/joblists/unexecuted.jsonl`).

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

### Ai_OpJchargeLevel and Ai_OpAct06 read the character charge levels for any slot (C1:2226, C1:1DCD)

- **What the code does.** `aiChargeLevel` (7E:CC7D) holds one byte per character, slots 0-2. Opcode
  F2 (`Ai_OpJchargeLevel`) indexes it with bits 9-10 of the running record's address: slot 3 reads
  7E:CC80, the byte after the array, and slots 4 and 5 read the entries of characters 0 and 1.
  Opcode F3 (`Ai_OpAct06`) indexes it with the whole slot number, so slots 3-5 read 7E:CC80-CC82.
  The two opcodes agree only for slots 0-2.
- **Probably meant.** Either the opcodes kept to character slots, or one index for both.
- **In normal play.** Not determined. Types `$80-$82` share one script, run by the characters.
  Types `$E0-$E2` share another, which holds F2 and F3 instructions in its subroutines; type `$E2`
  is placed as a map entity on one map, and map entities spawn into slots 3-11
  (`Entity_SpawnInitial`, C0:DD8B). Whether that entity reaches its F2 / F3 instructions is not
  determined.

### Signed tests after CMP read a stale overflow flag (C1:0CFB, C1:21A1, C1:21EA)

- **What the code does.** `CMP` does not change V, but these routines branch on V (`BVS` / `BVC`)
  after a compare, as if it had been a subtraction:
  - `Ai_FindMonsterDistLt20`, after `Ai_GetDistanceClass` (C1:0CFB);
  - `Ai_OpJoffscreen` (C1:21A1-21D2) and `Ai_OpJonscreen` (C1:21EA-221B).
  V is whatever an earlier instruction left, so the tests act as meant only while V is clear.
- **Probably meant.** `SEC / SBC`, or tests that do not need V.
- **In normal play.** The AI scripts use `joffscreen` 89 times and `jonscreen` once; no script
  uses the distance test. Where V is set when these opcodes run is not determined.

## Magic

### Spell_SetupSpreadMissiles loses the clear of a repeated target (C1:8A61)

- **What the code does.** When the target of missile slot 1 or 2 equals slot 0's, the code zeroes
  that slot's kind, but the copy of the kind word at C1:8A79 that follows writes it again, so the
  clear has no effect.
- **Probably meant.** The clear made after the copy, or the copy skipped for a repeated target.
- **In normal play.** Not determined: it needs a spread spell with the same target in two slots,
  and what a missile of kind 0 would have done instead was not followed.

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
    8BD0). `Dragon_ChooseIdleSnow` reads every later field through that X (the object's `mapY` and
    `mapX`, and the fields read by `Dragon_TestTurn`), and `Dragon_ChooseIdleRed` its two distance
    tests.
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

### JabberHead_Wither and JabberHead_WaitRegrow clear the wrong word (C2:5ACA, C2:5AF7)

- **What the code does.** `JabberHead_TakeCommand` leaves X = 2 * command when it takes a command
  (and has already cleared the head's own `command` field). The callers go on using that X:
  - `JabberHead_Wither` (C2:5ACA) and `JabberHead_WaitRegrow` (C2:5AF7) take only
    `JABBERHEAD_DIE` (4), so X = 8, and `STZ $0081,x`, an absolute store with DB = `$7E`, clears the
    word at 7E:0089-008A: the high byte of `drawnX1` (7E:0088) and the byte after it.
  - `JabberHead_Lunge` (C2:5C5D) does `STZ weaponBoxSize,x` with the same X, which clears the word at
    7E:00C2 + 2 * command; the head's own box was already cleared by `JabberHead_TakeCommand`.
  - On the frame `JabberHead_WaitRegrow` regrows the head, X is the body (`LDA body,x / TAX` before
    `Jabberwocky_SetHpThreshold`), so its command test and clear use the body's byte `$81`.
- **Probably meant.** The head's own fields, through X = `setupCurObject`.
- **In normal play.** Whenever the body dies while a head is withering or waiting to regrow, and on
  every lunge. Whether the cleared bytes are read before they are written again is not determined.

### Three release routines test confusion instead of death (C2:7A29, C2:533A, C2:6259)

- **What the code does.** The test is an 8-bit `LDA Actor::status,x / BMI`, which reads bit 7 of
  the low byte: `STATUS_CONFUSED`. `GreatViper_ReleaseTarget` (C2:7A29), `Aegagropilon_ReleaseTarget`
  (C2:533A) and `BitingLizard_SpitTarget` (C2:6259) have the same test.
- **Probably meant.** `STATUS_DEAD` (bit 15).
- **In normal play.** The test gives a different result only when the boss is confused (the
  release is skipped) or dead (it goes ahead). Whether either happens while it holds a character is
  not determined. `Aegagropilon_ReleaseTarget` never runs: its attack list is never chosen
  ([dead-code.md](dead-code.md#aegagropilons-swallow-attack)).

### Routines that go on using X after a callee has changed it (C2:9140 and five more)

- **What the code does.** Each of these calls a routine that leaves X at something other than the
  object, and then reads or writes object fields through X:
  - `ManaBeast_ShrinkAway` (`STA phase,x` at C2:9140) and `ManaBeast_ShrinkToRise` (`STZ phase,x`
    at C2:948F): `Setup_UnpackEntryToRam` / `MaskHist_UnpackToRam` end with an 8-bit X loop that
    leaves X = 0, so the store goes to 7E:00B6 (`bg2ScrollY`) and `phase` keeps its old value.
  - `Tropicallo_CastSpell` (C2:481A): `SetupObj_GetDamageLevel` (through `Math_Divide16`) returns
    X = 0, so the target slot is read from the word at 7E:00A9.
  - `BitingLizard_AttackMode1` (C2:615F): X = 0 again, so `spawnParam` is read at 7E:0042
    (`joypadHeld`, controller 1).
  - `TropicalloShot_Burst` (C2:5053, C2:5058): on its "already struck" return,
    `SetupObj_RegisterHitForParent` leaves X = `hitCharacter` (0-2), so `animDelay` and `params`
    are read at 7E:009E / 7E:00B0 + X.
  - `Jabberwocky_Update` (C2:5780): after a shot (`Jabberwocky_FireAtTarget` ->
    `SetupObj_SpawnProjectile`, which ends in `Setup_CopyPaletteRow`) X is no longer the body, so
    the second `Jabberwocky_TestHeadsBusy` reads `head0` / `head1` through it.
  The other callers of `SetupObj_GetDamageLevel` and `SetupObj_GetAngleToTarget` reload X first.
- **Probably meant.** X reloaded from `setupCurObject` after the call.
- **In normal play.** Yes, on each of those paths; the values read come from the RAM named above.
  What each one changes on screen is not determined.

### 16-bit tests of one-byte fields (C2:612C, C2:1614)

- **What the code does.**
  - `BitingLizard_AttackMode1` (C2:612C-6141) tests `layerFlags`, `effectState`, `displayFlags`
    and `reaction` with a 16-bit A, so each test also takes the byte after the field
    (`frameChanged`, `weaponTrailActive`, the byte after `displayFlags`, `damageBonus`). A non-zero
    `damageBonus` makes the "reaction is not `$24`" test pass whatever the reaction.
    `BitingLizard_GrabTarget` (C2:61D0) makes the same tests with an 8-bit A.
  - `SetupObj_TestMapCollision` (C2:1614) loads `actors`+`layerFlags` with a 16-bit A before `BPL`,
    so it tests bit 7 of the next byte, `frameChanged`, instead of the layer bit that
    `Party_StrikeMapTile` reads from `layerFlags` bit 7.
- **Probably meant.** 8-bit tests, as in `BitingLizard_GrabTarget`.
- **In normal play.** Yes, whenever those tests run. How often the extra byte changes the result is
  not determined.

### Vampire_SpawnShot indexes an 8-way table with a 4-way direction (C2:6BBF)

- **What the code does.** `VampireShot_SpeedByDirection` (DC:E440) has eight entries (0 right,
  1 down-right, 2 down, 3 down-left, ...). The index is `targetDir`, which
  `SetupObj_TargetNearestDir4` sets to 0-3 (right, down, left, up), so down, left and up start the
  shot down-right, down and down-left.
- **Probably meant.** `targetDir` * 2.
- **In normal play.** Yes, on every shot whose target is not to the right; `VampireShot_Home`
  turns the shot toward the target afterwards.

### HomingShot_Home and VampireShot_Home re-aim every frame (C2:3F1D, C2:6DB9)

- **What the code does.** Both do `INC params+2 / CMP #3 / BCS skip`, then clear the counter and
  re-aim. The counter is cleared every time it is below 3, so it never reaches 3: the shot re-aims
  and speeds up on every frame.
- **Probably meant.** `BCC skip`, a re-aim every third frame.
- **In normal play.** Yes, on every frame of every such shot.

### Setup_PlaySfx called with X not loaded (C2:90A2, C2:8562)

- **What the code does.** `Setup_PlaySfx` passes X as operands 2 and 3 of the sound command
  (restart rule and pan; the other callers load `$000F`, restart allowed, centre, no fade). These
  callers do not load it:
  - `ManaBeast` code at C2:90A2, C2:9377 and C2:9596 (X = the object), and at C2:92A3 and C2:96A0
    (after `ManaBeast_UpdateMatrix`);
  - `LimeSlime_ChangeElement` (C2:8562), where X is the palette task record.
- **Probably meant.** `LDX #$000F` before the call.
- **In normal play.** Yes, every time those sounds play: the low byte of X picks the restart rule
  and pan fade, the high byte the pan. How they sound is not determined.

### Palette row ids that do not match their fades (C2:4477, C2:6F2E)

- **What the code does.**
  - `Minotaur_FadeToNormalPalettes` sets row ids `$1E` / `$1F` for rows 13 / 14, but fades both rows
    to `$1E`. The handler at C2:4437 sets the ids equal to its fade targets (`$1C` / `$1D`).
  - `DarkLich_FadeRowsToGlow` sets the ids of rows 6 and 7 both to `$44`, but fades row 7 to `$3F`.
- **Probably meant.** Ids equal to the fade targets.
- **In normal play.** Yes, whenever those fades run. What the mismatched id changes later is not
  determined.

### Tropicallo_SwingPieces stores the same tile on both beats (C2:48D8, C2:48E9)

- **What the code does.** The every-fourth-frame and every-eighth-frame branches both store tile
  `$44`, the tile `Tropicallo_Idle` has already written, so the piece never changes.
- **Probably meant.** A second tile on one of the branches.
- **In normal play.** Yes, whenever the routine runs: the alternation it is built for never shows.

### SetupObj_FindCharacterStrike passes a height difference as the character (C2:0575)

- **What the code does.** `SetupObj_TestGuardBox` takes the character index in A. At the call A
  still holds |`hurtBoxZ` - `weaponBoxZ`| (at most `$80` unless the layer flags invert the reach
  test), left by `SetupObj_CheckHeightReach`, so
  the `struckMask` record it tests and marks is `actors` + `$200` * that difference.
- **Probably meant.** The character index loaded into A.
- **Which bytes.** `SetupObj_TestGuardBox` (C2:062D) forms Y = `actors` (`$E000`) + dz * `$200`
  (`xba / asl`, 16 bits, so the sum wraps), dz = |part z (`hurtBoxZ`) - character height * 2
  (`weaponBoxZ`)|, then tests the object's bit (`SetupObj_BitMasks[setupCurIndex]`) with
  `and a:Actor::struckMask,y` (C2:0638/063C, `struckMask` = +`$5A`) and, when the weapon box
  touches the guard box, sets it there (`ora / sta`). With dz 0 to `$80` that is one of the 128
  bytes 7E:xx5A with xx even; dz 0, 1 and 2 give the three characters' records and dz up to `$B`
  another actor's (12 records from 7E:E000). So for a part in the air the routine reads and writes
  outside the actor table. Seen in two forced boss fights (type `$65` on map `$13D`, type `$70` on
  map `$02E`), all for part z `$20`: dz `$1C` (character height 2) reads 7E:185A, the high byte of
  `ncSourcePtr` (7E:1859, the ring menu's name source pointer, `RingMenu_NameSources` + 2 * ring
  index, stored by `RingMenu_SetNameCode`); a character on the ground (dz `$20`) reads 7E:205A,
  height 7 (dz `$12`) 7E:045A, height 10 (dz `$0C`) 7E:F85A, and a part at z `$10` with a
  character on the ground 7E:005A. Further bytes in reach: dz `$67` gives 7E:AE5A, the low byte of
  the operand of a `JSL $C30004` in the RAM code, and dz `$57` 7E:8E5A, a word of the Fx heap.
- **What the original does with them (for a port).** In the original `RingMenu_NameSources` is
  at D0:D564, so after the ring menu has shown a name `ncSourcePtr` is `$D564`-`$D572` and the
  byte read at 7E:185A is `$D5` (bits 0, 2, 4, 6, 7 set). In both fights above the object's bit
  was bit 0: set, so that character's strike counts as blocked (carry set, no hurt box test, no
  guard sound) and the next character is tested. Where the RAM holds other bytes the outcome
  changes: in a relocated ROM `ncSourcePtr` holds the moved table's address (`$88E4` in the
  rotated build: `$88`, bit 0 clear) and the strike goes on to the box tests. To play the same, the
  read must return what the original's
  RAM holds at `$E000` + dz * `$200` + `$5A` (with `$D5` for dz `$1C` once the ring menu was used),
  and a touch must set that bit there. The ring menu itself is not disturbed by the write:
  `RingMenu_SetNameCode` stores `ncSourcePtr` before each read of it.
- **In normal play.** Yes, whenever a character's strike reaches the guard test. Which records get
  tested and marked depends on the height difference. Reading outside the actor table is routine
  whenever a part is in the air (7E:205A 52 times in one fight); dz `$1C` needs only a part at z
  `$20` and a character at height 2. Both fights were forced (poked party, hit points), and the
  forcing does not touch part z or character heights, but no unforced recording reaches these
  bosses, so how often the 7E:185A case happens in normal play is not determined; neither is the
  effect of a touch that sets a bit in the `JSL` operand at 7E:AE5A.

### MaskHist_UnpackToRam writes one byte past its output (C2:24F1)

- **What the code does.** Each literal is read with a 16-bit `lda [setupSrcPtr]` and stored with a
  16-bit `sta [setupDestPtr]`, a repeat stores the 16-bit `unpackPrevByte` (high byte 7E:026D,
  always 0). Each store writes the byte after the current one too; the next store overwrites it,
  except after the last store of the run and after the store at 7F:3FFF, whose skip to 7F:6000
  comes only after it. So the byte after the output gets the stream byte after the last literal
  (the first byte of the next stream when the run ends on a literal) or 0, and an unpack that
  passes 7F:3FFF writes one byte into 7F:4000-5FFF, the layer map the skip is meant to spare.
  Values in the original, per graphics entry (`SetupGfx_Entries`): entry 21 (to 7F:2000-3FFF)
  writes `$02` (DB:5B9E, the first byte of `SetupGfx_Entry14`) to 7F:4000; entries 8, 12, 13, 14
  and 22 (to 7F:2000, `$2400`-`$3000` bytes) write their own next stream byte or 0 to 7F:4000 in
  the middle of the run: `$1F`, `$00`, `$00`, `$EF`, `$00`; entry 39 (to 7F:7000-77FF) writes
  `$00` (DB:DE3F, first byte of `SetupGfx_Block00`) to 7F:7800, and `SetupGfx_Block03` in list
  position 1 (graphics sets 7-9, to 7F:7400-77FF) writes `$00` (DB:E908) to 7F:7800. Every other
  entry the game unpacks to RAM ends on a repeat and writes 0 one past its output. 7F:4000 is cell
  0 of the layer map at layer2Origin's default; `Map_BuildColumnLayer2` reads it (C0:D1B5), so in
  the boss fight of type `$62` on map `$198` the layer 2 cell at row 0, column 0 shows metatile
  `$02` after the unpack.
- **Probably meant.** 8-bit stores (or the size not rounded and the last byte stored alone), and
  the 7F:4000 test made before the store.
- **In normal play.** Yes: entry 21 is unpacked by the set-up scripts of types `$62` and `$78`,
  entries 8, 12, 13, 14 and 22 by other boss scripts. A port reproduces the original by writing
  those values.

### Graphics unpacks read past their data (C2:24F1, C2:255E, C2:25D7, C1:4C30)

- **What the code does.** Every mask-and-history unpack reads one byte past its stream: the
  high byte of the last 16-bit read (a literal, or the mask of a group without literals). It is
  used only as described above. The LZ decompressor fetches the next token byte before it tests
  the end (`Lz_FetchToken`), so it reads one byte past each blob and does not use it. Entries 20
  and 29 ask the mask-and-history stage for more than their LZ blob produces (`$1800` for `$AEC`
  bytes, `$1400` for `$9BA`), so 128 bytes of each come from whatever `setupGfxBuffer` held past
  the decompressed data. Entry 17 (no script or routine uses it) asks `$2400` bytes of the stream
  at DB:2B7A, which ends at DB:35B1; the run would go on through `SetupGfx_Entry34` to DB:44B2.
- **Probably meant.** Sizes that match the data.
- **In normal play.** Entries 20 and 29: yes, whenever they are unpacked; the stale bytes depend
  on what was unpacked before. Entry 17: no.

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

### AltSeq_FadeIn leaks a write node at full brightness (7E:95D6)

- **What the code does.** As in the title entry above: when the brightness is already `$0F`,
  `BCS @done` leaves the `Ppu_BeginWrite` node neither queued nor returned.
- **Probably meant.** The node always queued or freed.
- **In normal play.** Not determined: whether it is called once the brightness has reached `$0F`
  was not traced.

### Fx_AllocFireBouquet loses the sprite palette (D3:F2D2)

- **What the code does.** `Fx_AllocSpriteList` takes A low = sprite count and A high = palette. The
  code puts the palette in the high byte with `XBA`, then a 16-bit `LDA #$0004` replaces the whole of
  A, so the palette passed is always 0. The other caller, `Fx_AllocTargetBurst` (C1:2D11), loads the
  count with an 8-bit A and keeps the palette.
- **Probably meant.** An 8-bit `LDA #$04`.
- **In normal play.** Yes, on every fire bouquet effect: its sprite lists get palette 0. How that
  looks on screen is not determined.

### Pic_FindNearestColour sets only the low byte of its best distance (7E:8716)

- **What the code does.** The best distance found so far is a word in the routine's frame, but only
  its low byte is set (`LDA #$FF` with an 8-bit A at 7E:8716). It is compared as a word at 7E:8798,
  so its high byte is whatever the stack held.
- **Probably meant.** `$FFFF` stored as a word.
- **In normal play.** Yes, on every call (`Pic_MapColour`). Whether the stale high byte ever makes the
  first candidates lose is not determined.
