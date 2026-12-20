# hdr-b hand-off: header check of ui_1 and misc

Scope: every routine header of **ui_1** (338 routines by the tool's count, C0:0000-C0:3296; the brief said
364) and **misc** (34 routines: C9:FD80-FFCE, CC:0900-0B4E, DB:F900-F936; the brief said 36) checked
against its code, in address order (driver and progress file in build/hdr-b/: dump.py, progress.txt,
notes.txt, patches ui*.patch / misc.patch).

Build: `python tools/build.py --build-dir build/hdr-b/full --strict-assets` prints MATCH; `python tools/lint.py`
ends `lint: 0 error(s)`.

## Counts

| module | routines | header true and complete | corrected | written from nothing |
|---|---|---|---|---|
| ui_1 | 338 | 104 | 234 | 0 |
| misc | 34 | 19 | 15 | 0 |

"Corrected" covers raw addresses replaced by names, In/Out/width/fall-through added and false statements
removed. No routine of either module was without a header; two secondary entry labels got one
(C0:25FD Menu_DmaCgram, C0:3230 NameEntry_StoreCursor).

## Headers with a false statement: 20 (18 ui_1, 2 misc)

Ten worst:
- C0:0E40 Ui_Init: said it clears page $1D; it clears 256 bytes from $1D00+X with X not set by the routine.
- C0:0B1D / C0:0B36: named and described as moving a tile up/down; they move the cells one column left/right (renamed).
- C0:2CBE FileMenu_CursorUp: said Up/Select move the cursor; the Select entry never does (Select is in the $F0 mask tested first).
- C0:30CA ControllerEdit_PickButton: "the same button picked twice selects it"; it acts while the held button matches the first pick (controllerEditPick+1, 4 = none).
- CC:0AA1 Credits_LoadTiles: wrong owner of step 6 (Ui_Init sets it, so this step runs first).
- DB:F936 Vram_UploadTileBlock: wrong skipped range (7F:4000-5FFF) and channel/offset details.
- C0:1663 Print_NoOp: print step 2, not 9.
- C0:20E4 Menu_LoadPalette: "64 colours"; it DMAs $40 bytes = 32 colours, so only colour sets 1-8 reach CGRAM.
- C0:2955 Menu_FindCharacterController: the mask must equal the character's bit, not contain it.
- C0:2697 Menu_WidgetOptionPicture: widget 7, not 6 (Menu_WidgetHandlers checked in the ROM).

The rest: C0:04E2 (offset in A, not X), C0:05C3 (+$E2/+$EA), C0:062A (branches, does not fall through),
C0:06A8 (clears all dialogueFlags), C0:1539 (Y += 3 tiles), C0:1F97 and C0:2082 (colour counts),
C0:2366 (64 glyphs, $800 bytes), C0:2642 (controllerConfig bits 0-1). Unsupported claims dropped:
C0:28D9 (Title_RunFileSelect restart), C0:2F15 ("cursor stops blinking"), C0:003F / C0:006C (names that do
not exist, audit §7).

## Renames

- C0:0B1D Window_ShiftTileUp -> Window_ShiftCellsLeft, C0:0B36 Window_ShiftTileDown -> Window_ShiftCellsRight:
  each clears the cell at (row, column) with Window_ClearTile and puts the returned entry at column - 1 / + 1
  with Window_PutTile, for both rows; used by Window_CloseShrinkBar. No other references in db/ or docs/.

## Other fixes

- operands.txt (ui_1): C0:0E7B .loword(creditsStep); C0:147E, C0:14A3, C0:1C9B .loword(textGlyphRows);
  C0:1481, C0:1C42, C0:1CE5, C0:1D41, C0:1D67, C0:23C3 .loword(uiTileStaging); C0:1C4A .loword(windowTilemap);
  C0:1A6F .loword(menuPollTimer); C0:2004, C0:211F, C0:25BC .loword(menuTilemap); C0:27A9
  .loword(menuTilemap+$182); C0:1E3A MENU_STATE_NAMING; C0:1E73 windowKind (was printing ui_2's scoped
  fileListSlot); C0:2A03 .loword(eventFlags+$90).
- context.txt (ui_1): C0:17BA-C0:17C7 DB=$7E (after plb in Text_EndLine): turns `sta a:$1D01` into
  textStreamPtr and the audit's `stz a:$A1D0` into textCharsPlaced.
- misc ram.txt: creditsTextPos (7E:A173, scope=credits); creditsStep note corrected.
- Generic RAM names in ui_1 replaced with routine-local `in=` names (db/modules/ui_1/ram.txt, block
  "hdr-b"): swPlane1Mask, windowSideTileOffset, copyBlockCount, bitReverseAcc, windowTilesLeft,
  textPairChars, textBufferPos, choiceStartColumn, tileStripsLeft, paletteSetsLeft, widenBytesLeft,
  frameTilesLeft, menuBlockAttr, menuWidgetTileBase, helpLineCount, labelTextWidth, gridCellsLeft,
  gridRowsLeft, blockWidth, blockHeight, blockColumnsLeft, previewVramAddr, targetCharMask, nameCheckResult.
  Uses in the ui_1 source files (ui_c00000/c00ffa/c02010.s), before -> after: uiScratch 56 -> 29,
  uiTemp 27 -> 2, uiTemp2 2 -> 0, uiTemp3 7 -> 2, uiTemp4 7 -> 0, uiTemp5 5 -> 0 (uiTemp6, uiOrBits: 0).
  What is left is anonymous: multiply temporaries (x2, x3, x6, x11), a dead clear in Print_OutlineGlyphs,
  and uiTemp = 1 passed to MenuText_RenderFar (bank C7, not my module).

## Audit items

§7 ui_1 operands all applied after checking (C0:147E, 1481, 14A3, 1C42, 1C4A, 1A6F, 25BC); C0:003F and
C0:006C nonexistent names removed; C0:16B8 Text_PairTable now exists (no change); `stz a:$A1D0` fixed via
the context range. §8 has no item in these modules.

## For other owners / tools

- jsl at C0:1E8C targets C7:D000, inside the data label SetupFrames_C7 (+$B0B): probably code typed as data.
- `lda a:$1D12` at C0:0155 stays raw (DB not known there).
- SRAM 30:7FFF (written by SaveMenu_ConfirmSave / SaveMenu_CancelConfirm) and 30:60CB+X have no names.
- ControllerEdit_HandleDpad (C0:314B) pulls X twice when Left is not held; harmless, documented.

## Not checked

The data tables in these modules beyond what a header states (only C0:2A34 sound commands, C0:2A58,
C0:2A60 and the handler matrices were looked at); the bank-C7 callees (ui_2, hdr-a's) beyond the names
they carry; runtime behaviour (no emulator).
