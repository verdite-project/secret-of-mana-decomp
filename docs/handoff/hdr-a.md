# hdr-a hand-off: header check of boot, ui_2, module_h and sound

Scope: every routine header of **boot** (288 routines by the tool's count; the brief said 198), **ui_2**
(212; the brief said 224), **module_h** (14) and **sound** (11; the brief said 12) checked against its
code, in address order. Driver, listings and verdict files are in build/hdr-a/ (dump.py, compact.py,
apply_heads.py, progress.txt for boot, progress_ui_2.txt, patches boot/ui_2/module_h/sound.patch).

Build: `python tools/build.py --build-dir build/hdr-a/full --strict-assets` prints MATCH;
`python tools/lint.py` ends `lint: 0 error(s), 0 warning(s)`.

## Counts

| module | routines | true and complete | corrected | false statement fixed | written from nothing |
|---|---|---|---|---|---|
| boot | 288 | 96 | 68 | 19 | 105 |
| ui_2 | 212 | 119 | 85 | 8 | 0 |
| module_h | 14 | 8 | 6 | 0 | 0 |
| sound | 11 | 8 | 2 | 1 | 0 |

"Corrected" = raw addresses replaced by names, In/Out/width/fall-through/clobbers added, vague parts
made exact. Three ui_2 secondary entries (C7:57E1, C7:5EED, C7:6680) were corrected as well.

## Headers with a false statement: 28 (boot 19, ui_2 8, sound 1)

Ten worst:
- 7E:8F65 Dma_AllocGroup: said it returns the first free byte; the scan never advances X.
- 7E:C858 Tmap_GetBuffer: described as using record A; it indexes with X, so it returns another buffer.
- 7E:B840 Spr_RebuildOam / 7E:B8CF Spr_ApplyOrder: claimed working reorder; the copy loop counts the wrong counter and ApplyOrder indexes by oamSlot/4 over 32 objects.
- 7E:8B15 Crawl_SetColourStep: "3 gradients + window table, range 5DA0-5E1F"; it is 4 gradient slots (5DA0/5DE0/5E20/5E60).
- 7E:9E3D Pic_ConvertBlockPixels: pixels are written in place over the luma block (no Y output), values 0-31.
- 7E:9FA4 Pic_RequestRow: row * $20; it is row * $40.
- 7E:A4E9 Joy_PollTapStatus: bits 5/6 are really 6/7; the WRIO write is the $4016 latch.
- 7E:9808 Flyer_Init / 7E:98AF Flyer_TaskMain: x/y swapped; the flyer starts right of the screen and moves left, not up.
- C7:68E7 Status_PutAilments: "up to four ailments"; windowTextRows is never counted up, so every set bit is listed, then four empty rows.
- C7:6ADF/6B23/6B2B Status_MapTextAreas and helpers: rows/cells swapped (10 rows of 5 and of 2 cells; ailment area 4 rows of 14 cells).

Others: Crawl_ScrollLine, Title_DrawRegionMessage (rows 15/17/19, not 30/34/38), Title_DrawPauseMarker,
Pic_ConvertMacroblock (no buffer at 1C00), Title_HandlePause (no X input), ShootStar_Create (palette),
AltScene_LoadBackground, Title_SetLayerBand (Y = centre line), Title_ShowPicture (30-frame wait, A = 0
exits the task), Save_UpdateCounters (X unused; first usable slot), Menu_LoadCharacterSprites (colour 0
junk), Status_PutSprite16x16 (menuOam+X), ActionGrid_PlaceCharacterSprite (character 2 goes one left and
one down), Sound_PlaySong (dropping and packing happen only when the missing samples do not fit; "already
playing" means same song and same echo preset).

## Headers written from nothing: 105 (all boot)

Dma_*, Irq_*, Joy_*, Task_*, Mem_*, Msg_*, Pal_*, Ppu_*, Defer_*, Rng_*, Util_*, Timer_*, Vram_* and
Title_* routines of the boot program. Two noted facts: ppuFlushList and the deferPersistent list are
never filled in boot.

## Renames (local labels, boot)

- 7E:9890 addXHigh -> addYPosHigh, 7E:98A9 addYHigh -> addXPosHigh (Flyer_Move: the branches add the high byte of Y and X position respectively).
- 7E:A9A4 startFramed -> startExitRoutine (Task_Resume: the branch starts the task's exit routine).

No routine renames.

## Other fixes

- db/boot/ram.txt notes: picColourOffsets ($100, 64 x 4 bytes), joyForcedBits, joyTapStatus bits 6/7.
- db/modules/boot/structs.txt: SprObject `$09 order` moved into offset order; TilemapRecord sizeCode
  comment was false (it holds size / $100: $08, $10, $20).
- db/modules/ui_2/operands.txt: C7:5F68 `.loword(eventFlags-1)` (was cameraSaveBackup+255);
  C7:6FAA/6FAD/6FAF Menu_StoreControllerConfig now `controllerConfigEdit-1`, `controllerConfig-1`,
  `controllerConfigCopy-1` (were windowPreviewColour+1, mapEntityMode, gold+2). All reproduce the bytes.
- Status screen captions in headers now named Text_StatusScreen+offset instead of C7:7Bxx.
- module_h file comment: raw C6:6A00 / C7:FBA0 replaced by Mode7Scene_Tiles / Mode7Scene_StripSprites.
- sound C3:004F inline comment: STOP_ALL -> SOUND_CMD_STOP_ALL.

## Audit items

- §7 applied after checking: boot 7E:8F8F, 7E:90DA, 7E:A6FF, 7E:B0A1; 7E:B0E8 Mem_FreeOwnedBy applied
  except "X preserved" (rejected: X ends 0); Status_PutLevel "7E:A16E" -> statusLevelShown; operand
  C7:6A34 `.loword(Text_StatusScreen+$2D8)` (MATCH); sound const names at C3:004F, C3:0198, C3:059F.
- §8 settled: DeferNode and PpuWriteNode `$00 2 freeLink view=freeList` overlay confirmed by
  Ppu_InitQueue/Ppu_BeginWrite and Defer_Init/Defer_AllocNode; generated source unchanged.

## Not checked / open

- menuSpriteX/menuSpriteY (7E:A159/A15A): in the Menu_PutSprite* and LevelsPage helpers A15A is the
  column (OAM x) and A159 the row, so the names are swapped there and the ui_1 ram.txt notes are false.
  Not my module; the ui_2 headers state the real use.
- The song number claimed in the FileMenu_Init header was not verified against the song list.
- What the module_h mode 7 scene shows in the game (no emulator use allowed).
- Sound_PlaySong was read in full, but the SPC700 side of its protocol (driver code in ARAM) was not.
