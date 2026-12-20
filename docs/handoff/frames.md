# Hand-off: frame locals (`frames.txt`)

Branch `tools/frame-locals` (worktree E:\code\som-frames), from main `f02f1aa`. Not pushed,
no PR.

## Result

Every direct-page operand that runs on a stack frame now has a name, in all four modules:

| module | frame operands named / total | routines |
|---|---|---|
| fx | 837 / 837 | 98 |
| ai | 165 / 165 | 47 |
| system | 46 / 46 | 4 |
| boot | 945 / 945 | 127 |
| **all** | **1993 / 1993** | **276** |

The totals are higher than the 1,936 that `reloc.py --stats` reports (fx 813, boot 912).
The extra 57 operands come from hand-written `D=frame` contexts I added where the trace loses
the frame (fx: 24, boot: 33; see "Contexts added" below). `reloc.py --stats` still prints
1,936 because it counts only what regs.py derives and ignores hand-written contexts. The
lint count uses all contexts.

No routine is left: nothing in boot remains for a later agent. The full routine list is at
the end.

## The database form

`db/modules/<module>/frames.txt`, documented in docs/database.md, section "Frame locals:
`frames.txt`":

```
<routine address | range>[,<routine address | range>...]  <offset>  <size>  <name>  [# note]
```

Two real examples. The first is from `db/modules/fx/frames.txt`: one cell with two meanings,
told apart by range, plus stack arguments.

```
C1:4297-C1:42CA  $01  1  colourSpec     # A low byte at entry: first colour (bits 4-7), count - 1 (bits 0-3)
C1:42CA-C1:42E6  $01  2  coloursLeft
C1:479D  $0C  3  argDestination             # stack argument (pushed last)
C1:479D  $0F  3  argSource                  # stack argument
C1:479D  $12  2  argCount                   # stack argument (pushed first)
```

The second is from `db/modules/system/frames.txt`: a routine and the two helpers it calls with
D unchanged, so the helpers run on its frame.

```
CF:FE00,CF:FE70,CF:FF2A $01 1 multitapFlags  # bit 7 = multitap on port 1, bit 6 = on port 2 (Joy_DetectMultitap); ...
CF:FE00,CF:FF2A $0A 2 pad1Buttons  # JOY1
```

- An address means the routine that starts there, up to the next routine start. A range is
  taken as written (end exclusive). A comma list joins routines and helpers.
- The offset is the operand as written, not a RAM address. It never enters the relocation
  machinery.
- A word read through its high byte prints `name+1`. A long pointer prints `[@name],y`.
- Positions above the frame are saved registers, the return address and the caller's
  arguments. database.md has a worked example for `D=frame-$0C`: under `D=frame-$NN`,
  operand `$oo` is the byte at `S_entry + ($oo - $NN)`; position 0 is the free byte at entry;
  positions 1-2 (1-3 after JSL) are the return address; higher positions are arguments.
  `show.py --frame` prints the positions for any routine.
- relayout: lines are keyed by the first address of the list, so `tools/dis/relayout.py`
  moves them like any other address-keyed line (`addr_token` splits at the comma). Tested on
  a copy of the database (`SOM_DB`) with a misfiled fx line: relayout moved it ("frames.txt
  lines moved 1"). On this branch `relayout.py --check` reports the label list identical and
  no frames lines to move. It also reports "ram moved 2" (7E:A158 tileColumnHigh and 7E:CC70
  newGameClearedByte, global to menu). That move was there before this branch and is
  unrelated.

## Source form and the ca65 evidence

Each name becomes a cheap-local constant, `@name = $NN`, emitted right after every global
label whose cheap-local scope uses it, with the note as its comment. Where the code has no
global label above it, the constant goes at the start of the region. Example (generated):

```
Joy_DetectMultitap:
@multitapFlags = $01                    ; bit 7 = multitap on port 1, ...
@port1ReleasedBits = $11                ; the next 8 bits with the latch released
    ...
    stz z:@multitapFlags
```

Tested with ca65 from tools/ext/cc65 (it reports V2.18) in build/frames/exp/ (t1.s, t2.s,
t3.s):

- `@x = $07` is accepted. Its scope ends at the next global label, exactly like a cheap
  label's. Forward references inside the scope resolve.
- A routine with global entry labels in the middle (Util_CopyMoveChunk, Util_CopyResume and
  the rest) starts a new scope at each one. That is why the names are re-emitted after every
  global label whose scope uses them.
- Defining one name twice in one scope is an error ("Symbol '@x' is already defined",
  t3.s), so the generator and lint reject a name that collides with a local label.
- `z:@n`, `(@n),y`, `[@n],y`, `@n+1,x` assemble to the same bytes as the numbers.
- `S:` cannot be used as a label (it is the register name), so it was not used.

Why this form: the names stay local without `.proc`/`.scope` (which would change symbol
names across the whole tree), and the same word (`count`, `buffer`) can be used in hundreds
of routines. The reasons are in database.md too.

## Lint and show additions

- lint (via `analysis.py _frames`):
  - errors: a code spec that is not a routine start or range; code with no `D=frame`
    instruction; intersecting bytes named twice in intersecting code; one name for two offsets
    in one routine; a name equal to a local label; operands inside one routine or range that
    run on two different frames. The last check was per line at first and is now per routine
    or range, so a comma list may join routines with different frame sizes (commit 9f933a4).
  - warnings: a line that names no operand; a line filed under the wrong module; a name that
    is not lowerCamelCase.
  - lint prints `frames: frame operands named N of M (module n/m, ...)` (one module with
    `--module`) before the final `lint:` line.
- show.py:
  - listings show the names.
  - `--frame ROUTINE` prints the frame layout: prologue, frame size, return address size,
    position bands (saved D/P/DB, pushed registers, SBC locals, caller arguments), and for
    each offset the name, use count, access widths, the instructions and what lies there.
    Helpers on the caller's frame are shown as "caller-NN".
  - `--frames MODULE` lists the module's frame routines with their named/total counts.
- tools/dis/frames.py is the new module behind `show.py --frame/--frames` and the lint
  counts.

## Contexts added (hand-written, provable)

- fx/context.txt (6 ranges): the frame after `Fx_AllocSpriteFar` → `Fx_AllocSprite`
  (C1:402F). Its group path (`fxSingleSprites = 0`) pulls two bytes more than it pushed, so
  regs.py has no summary for it. That path never runs: both callers of Fx_InitSprites set
  bit 0. The path that runs restores D.
- boot/context.txt:
  - The same pattern after `Spr_Alloc` (7E:B6D0), 4 ranges. `sprSingleObjects` is written
    only by Spr_Init from A bit 0, and both Spr_Init callers pass A = $0B01 / $0F01.
  - The `Util_Copy`, `Util_CopyFar` and `Util_CopyBackward` loops, 3 ranges. Each run
    executes an MVN/MVP stub built in the routine's own frame and comes back by RTL/RTS to
    the Resume entry. Nothing in the stub writes D, and the trace cannot follow the return.
- I did not add DB to these ranges. The DB contexts after those calls are still missing.

## Boot "conflicting" (67) and "unknown" (239) D operands

All 306 operands are accounted for, by routine:

| routine(s) | operands | what D is | frame? |
|---|---|---|---|
| AltSeq_PlaceSceneSprites 5, AltSeq_SpawnStars 7, ShootStar_Create 5, AltScene_Create 7 | 24 unknown | the routine's own frame, lost after `jsr Spr_Alloc` (no summary, see above) | yes: contexts added, now named |
| Util_Copy 3, Util_CopyFar 3, Util_CopyBackward 3 | 9 unknown | own frame, lost at the Resume/MoveChunk merge after the stub's RTL | yes: contexts added, now named |
| Pic_ReadCoefficients | 67 conflict | D = an 8x8 coefficient block ("D = block", no frame of its own) | no: an array base, wants a struct or block-offset naming |
| Pic_InverseTransform | 144 unknown | D walks the coefficient block (`tdc / inc / inc / tcd`, then `and #$FF00`) | no, same as above |
| Flyer_TaskMain 6, Flyer_Init 16, Flyer_Move 18, Flyer_PlaceObjects 9, Flyer_FreeObjects 3 | 52 unknown | the task's own direct page (`Task_SetDirectPage`) | no: a per-task record, wants struct naming |
| Joy_PollTapStatus | 6 unknown | constant D = $4000 (`sep #$20 / lda #$40 / xba / lda #$00 / tcd`); regs.py does not build C through 8-bit A + XBA | no: a constant; operands are $4016/$4017 (JOYSER0/1) |
| Task_Yield (@startExitRoutine) | 4 unknown | D = S & $FF00, the base of the task's stack page | no: runtime value |

None of these is a different prologue shape, so regs.py is unchanged. The two frame cases are
control-flow losses (a callee without a summary, a return the trace cannot follow), and the
contexts above fix them. A small regs.py addition could handle the Joy_PollTapStatus
constant (8-bit A, XBA, TCD), but that belongs to the constant-D machinery, not to frames,
so I left it.

## Other things noticed

- Lz_Decompress (system): the frame holds a copy of Lz_CopyLoopTemplate, and most of its
  named cells are operands of that copy, patched before it runs. Lz_FetchToken and the copied
  loop also run on this frame, but they are reached by RTL and have no context, so their
  `z:$03/$05/$07` are still numbers. They are not counted as frame operands.
- fx: DB contexts are also lost after Fx_AllocSpriteFar (not fixed).
- Retail quirks recorded in notes: `C1:1C24 $80 staleStackByte` (ai, an original `bit z:$80`
  slip); Spr_RebuildOam's copy loop counts down the wrong counter (`groupsLeft` /
  `wordsLeft`); Pic_FindNearestColour starts `bestDistance` with only the low byte set;
  AltLayer_Load has a dead load from a never-written cell (`unsetTileByte`).
- `python` on this machine mangles arguments with `|` or newlines. The lint `--module`
  filter compares a forward-slash database directory against backslash paths: with
  `SOM_DB` set, use a backslash path. That quirk was there before and is unchanged.

## Checks run (final state)

- `python tools/build.py --build-dir build/frames/full --strict-assets` from fresh assets
  (build/frames/full and assets/ deleted first): MATCH, SHA-1
  8133041a363e3cc68cedef40b49b6d20d03c505d.
- `python tools/build.py --build-dir build/frames/rot --shift rotate`: SHIFTED BUILD OK
  (848591 bytes moved).
- `python tools/lint.py`: `frames: frame operands named 1993 of 1993`, `lint: 0 error(s),
  0 warning(s)`.
- `python tools/dis/relayout.py --check`: label list identical, no frames lines to move
  (only the old "ram moved 2").
- src/ regenerated with `--write-src` in its own last commit.

## Commits (oldest first)

1. 7e8bd0c Add frame-local names: frames.txt, cheap-local constants, show --frame
2. 04a3221 Name the frame locals of the fx DMA, burst, palette and sprite-list routines
3. b0e0a1a Name the frame locals of the fx engine routines in bank C1
4. 6c9ff8a Name the frame locals of the fx spell effects in banks D3 and DC
5. f222771 Document frames.txt: form, source form, stack arguments, checks
6. 3d2c540 Name the frame locals of the ai module
7. b4bca51 Name the frame locals of the system module
8. 54ed469 Give boot the frame contexts the trace loses after Spr_Alloc and the copy stubs
9. 9f933a4 Check frame consistency per routine or range, not per frames.txt line
10. 0933b2e Name the frame locals of the boot module
11. 5135ebc Give each copy routine's stub opcode its own note
12. (this file) Add the frames hand-off
13. (last) Regenerate src from the database

## What I did not check

- Nothing was run in an emulator. Every name comes from reading the code. The "dead path"
  claims behind the added contexts (fxSingleSprites, sprSingleObjects) are static proofs
  from the code.
- Only I reviewed the names, with no independent check. Some names are only partly proven,
  and their notes say so: `payloadParam` (Title_OnPictureMessage), the loop counters of
  Pic_ConvertBlockPixels (`bandsLeft` / `halvesLeft` / `rowsLeft` / `pixelsLeft`: the 4x2x4x2
  nesting is proven, the geometric meaning is not), and `layerCodeDiv4`.
- I did not merge or rebase onto the current main. My tools changes touch tools/dis/db.py,
  analysis.py, gen.py, relayout.py (one line), frames.py (new), tools/show.py (docstring, two
  options, one listing filter) and tools/lint.py (one summary line). main's tools batch also
  edits tools/show.py, so expect a small conflict there.
- `show.py --frames` output was checked by eye, not against an independent count.
- The DB contexts after Fx_AllocSpriteFar and Spr_Alloc are still missing.

## Routines done (all of them)

- **fx**: Fx_SubmitDmaDescriptor, Fx_RetireDmaQueue, Fx_StartTargetBursts, Fx_AllocTargetBurst, Fx_FreeTargetBurst, Fx_DrawBurstFrame, Fx_RandomizeBurst, Fx_StepTargetBurst, Fx_SetSpriteFromFrameFar, Fx_QueueVramBlocks, Fx_FreePalettesByMask, Fx_PickSetupObjPalettes, Fx_PickActorPalettes, Fx_CapturePalettes, Fx_StartPaletteLayer, Fx_EndPaletteLayer, Fx_StepPaletteFrames5, Fx_StepPaletteFrames3, Fx_StepRotatePalette, Fx_StepPulseRed, Fx_RotateLayerPalettes, Fx_StepPaletteLayer, Fx_LoadEffect, Fx_SetSpriteFromFrame, Fx_GetActorPosition, Fx_AllocSpriteList, Fx_FreeSpriteList, Fx_EndSpellEffectRound, Fx_RunSpellEffect, Fx_AllocBlocks, Fx_FreeBlocks, Fx_AllocFilled, Fx_InitSprites, Fx_WriteSpriteToOam, Fx_FindFreeSprite, Fx_FindFreeSpriteGroup, Fx_AllocSprite, Fx_FreeSprite, Fx_UploadPalette, Fx_ReadPaletteFromCgram, Fx_LoadColours, Fx_RotateColoursBackward, Fx_RotateColoursForward, Fx_WriteRegisterTable, Fx_WriteQueuedRegisters, Fx_CommitRegisterShadows, Fx_RandomBelow, Fx_CopyBytes, Unused_Fx_CopyBytesLong, Fx_Sine, Fx_ScaleByteBySine, Fx_ScaleByteByCosine, Fx_ScaleBySine, Fx_ScaleByCosine, Fx_StartDarkForce, Fx_RespawnDarkForceParticle, Fx_AllocDarkForce, Fx_FreeDarkForce, Fx_StepDarkForceParticle, Fx_StepDarkForce, Fx_AllocFireball, Fx_FreeFireball, Fx_StartFireball, Fx_DrawFireballTrailSprite, Fx_MoveFireball, Fx_GetFireballTargetOffset, Fx_StepFireball, Fx_StartFireBouquet, Fx_AllocFireBouquet, Fx_FreeFireBouquet, Fx_DrawBouquetFlower, Fx_LaunchBouquetFlowers, Fx_AnimateBouquetFlowers, Fx_StepFireBouquet, Fx_InitFieldParticles, Fx_AccelerateFieldDrift, Fx_DampFieldDrift, Fx_UpdateFieldDrift, Fx_SpawnFieldParticle, Fx_UpdateFieldParticles, Fx_StartLucentBeam, Fx_AllocLucentBeam, Fx_FreeLucentBeam, Fx_AnimateLucentBeam, Fx_TurnLucentBeam, Fx_SetLucentBeamVelocity, Fx_AdvanceLucentBeam, Fx_EndLucentBeam, Fx_LucentBeamTravel, Fx_StartStreaks, Fx_AllocStreaks, Fx_FreeStreaks, Fx_MoveStreaks, Fx_SpawnStreak, Fx_StartEvilGate, Fx_AllocEvilGate, Fx_FreeEvilGate, Fx_DrawEvilGateFrame
- **ai**: Ai_TakeBranch, Ai_OpCall, Ai_OpReturn, Ai_GetDistanceClass, Ai_GetDirection, Ai_FindPartyInColumn, Ai_FindPartyInRow, Ai_FindMonsterInColumn, Ai_FindMonsterInRow, Ai_FindSpecialInColumn, Ai_FindSpecialInRow, Ai_FindPartyDist1, Ai_FindPartyDist2, Ai_FindPartyDist4, Ai_FindPartyDist8, Ai_FindPartyDistGe10, Ai_FindPartyDistLe2, Ai_FindPartyDistLe4, Ai_FindPartyDistLe8, Ai_FindPartyDistLe30, Ai_FindMonsterDist1, Ai_FindMonsterDist2, Ai_FindMonsterDist4, Ai_FindMonsterDist8, Ai_FindMonsterDistLe2, Ai_FindMonsterDistLe4, Ai_FindMonsterDistLe8, Ai_FindMonsterDistLt20, Ai_CountActiveMonsters, Ai_FindSpecialDist1, Ai_FindSpecialDist2, Ai_FindSpecialDist4, Ai_FindSpecialDist8, Ai_FindSpecialDistLe2, Ai_FindSpecialDistLe4, Ai_FindSpecialDistLe8, Ai_RandomUpToOperand, Ai_OpMoveAlongVelocity, Ai_OpJmonsterAndPartyNear, Ai_OpJnoMonsterOrPartyFar, Ai_GetObjectOperand, Ai_CheckPartyControl, Ai_ReverseActionDirection, Ai_Run, Ai_Start, Ai_Restart, Ai_CallReaction
- **system**: Lz_Decompress, Joy_ReadMultitap, Joy_DetectMultitap, Joy_ReadMultitapPort2
- **boot**: Tile_FreeAreas, Tile_GetArea, Tile_AllocArea, Tile_AllocTile, Tile_FreeTile, Tile_UploadTile, Pic_ReadColourComponent, Pic_ReadPalette, Pic_GetLookupIndex, Pic_PackColour, Pic_SpreadOffset, Pic_FindOffset, Pic_SpreadOffsetSigns, Pic_SpreadOffsetRotations, Pic_BuildLookup, Pic_UploadPalette, Pic_FindNearestColour, Title_DrawTextLine, Crawl_StartColourHdma, Caption_StartColourHdma, Crawl_SetColourStep, Caption_SetColourStep, Crawl_ScrollLine, Crawl_TaskMain, Caption_TaskMain, Title_DrawRegionMessage, Dma_AllocHdmaChannel, Dma_Submit, Dma_ReleaseDone, AltSeq_PlaceSceneSprites, AltSeq_LoadSpriteGraphics, AltSeq_SpawnStars, AltSeq_StartGradientHdma, AltSeq_TwinkleStars, Pic_TaskMain, Title_InitTilemapAndPalettes, Pic_EmitBlockTiles, Pic_ComputeColourOffsets, Pic_ConvertBlockPixels, Pic_RequestRow, Pic_Decode, Huff_BuildTree, Huff_DecodeSymbol, Joy_Claim, Joy_Release, Joy_SetMask, Joy_SetSecondMask, Joy_ReadPort1Auto, Joy_ReadPort1Serial, Joy_ReadPort2Auto, Joy_ReadPort2Serial, Joy_Update, Task_InsertReady, Task_ReapDead, Task_AllocSlot, Task_Create, Task_FindById, Title_HandlePause, Mem_AllocBlocks, Mem_FreeBlocks, Mem_AllocFilled, Mem_FreeOwnedBy, Msg_FreeHeldBy, Msg_Alloc, Msg_Send, Msg_SendFront, ShootStar_TaskMain, ShootStar_Create, ShootStar_Run, Spr_Init, Spr_WriteOam, Spr_FindFreeObject, Spr_FindFreeGroup, Spr_Alloc, Spr_Free, Spr_SetGroupKind, Spr_RebuildOam, Spr_ApplyOrder, AltScene_TaskMain, AltScene_Create, AltScene_Run, AltScene_Animate, AltScene_LoadBackground, Pal_Upload, Pal_ReadBack, Pal_Load, Pal_UploadFixed, Pal_RotateDown, Pal_RotateUp, Pic_InitOutput, Pic_StartRowTiles, Pic_UploadBlockTiles, Ppu_LoadDefaults, Ppu_FlushQueue, Ppu_CommitShadow, Rng_Below, Rng_Seed, Util_Copy, Util_CopyFar, Util_CopyBackward, Util_SearchSorted, Util_InsertSorted, Util_IntersectRects, Tmap_Shutdown, Tmap_FindByBuffer, Tmap_Alloc, Tmap_Free, Tmap_Upload, Defer_Apply, AltLayer_Load, Timer_Alloc, Timer_FreeOwnedBy, Timer_Start, Timer_Expire, Timer_TickBeforeVblank, Timer_TickRemaining, Title_DrawTextPage, Title_SetLayerBand, Title_OnPictureMessage, Title_OnFlyerDone, Title_StartFlyers, Title_OpenBand, Title_WidenBand, Title_StopChildren, Title_RunSequence, Vram_AllocUnits, Vram_FreeUnits
