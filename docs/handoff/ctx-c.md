# ctx-c: struct contexts, scratch names and override pruning (boot, module_b, ui, module_c, module_h, misc, sound)

State at hand-back: `python tools/build.py --build-dir build/ctx-c` prints MATCH (SHA-1 8133041a...,
boot program reassembled and recompressed into C7:7C00). `python tools/lint.py` ends `lint: 0
error(s), 0 warning(s)`. Nothing is committed.

## 1. Placeholders (`ram_7Exxxx` / `ram_7Fxxxx` in the generated source)

| module | uses before | distinct before | uses after | distinct after |
|---|---|---|---|---|
| boot | 864 | 73 | 13 | 11 |
| module_b (b_1 + b_2) | 547 | 27 | 0 | 0 |
| ui (ui_1 + ui_2) | 359 | 61 | 8 | 7 |
| module_c (c_1 + c_2) | 205 | 34 | 3 | 3 |
| module_h | 87 | 16 | 0 | 0 |
| misc | 12 | 2 | 0 | 0 |
| sound | 4 | 3 | 0 | 0 |

"Before" was counted at the start of this pass (slightly below the brief's figures, which predate
the last merges).

## 2. Structs

Declared, in `db/modules/boot/structs.txt`: `DmaRequest` ($10), `TileArea` (8), `PpuWriteNode`
(4), `TimerSlot` (4), `JoyPadRecord` ($10), `PicColour` (4), `HdmaTableSlot` (4), `HuffReader` (8),
`HuffNode` (4), `ShootStar` (6), `SprGroup` ($10), `AltScene` ($18), `Rect` (8).
Fields added to review-b's structs: `SprObject` `$09 order`, `$0C group` (the `$0C` line sits
after `$0B`; reordering is cosmetic), `DeferNode` `$00 freeLink` (overlaps the first field: the
free list reuses it).

Declared elsewhere: `SwapFlight` ($10, `db/modules/module_c_1/structs.txt`: the two icons that fly
between characters during an equipment swap) and `SceneSprite` (5, `db/modules/module_h/structs.txt`).
I reused `OamEntry` (module_e_2) in module_h and module_c_2. No changes to db/global/structs.txt.

Bindings (all proved from the instruction that loads the register): about 250 `X=`/`Y=` lines in
boot (tile areas, picture colours, crawl/caption, DMA queue, controllers, PPU queue, timers,
flyers, Huffman reader, tasks, messages, shooting star, sprites, scene, palettes, rects, tilemaps,
deferred writes, title sequence); module_c_2 `SwapFlight` / `OamEntry` (D0:DD38-DE29); module_h
`SceneSprite` / `OamEntry` (C6:4604-46B8).

## 3. RAM symbols added

- db/boot/ram.txt: 27 (DMA, crawl and title HDMA tables, picture decoder buffers, colour lookup,
  HDMA channel owners, `irqWindowCount`, ...). All boot names are `scope=boot`, and boot/context.txt
  gives `7E:8000-7E:D6D3 scope=boot`, because these 7F/low-RAM locations mean other things once
  the game runs.
- module_b_1/ram.txt: 124 and module_b_2/ram.txt (new file): 47. These are per-routine scratch
  scopes over the D=$0300 work area (`$03A4-$03B9`, `$03CC-$03DF`), one scope per routine or
  routine group, each with a 2-letter prefix (`wl*` weapon level, `cd*` spell damage, `rt*` reflect
  target, ...). Where a routine passes values to `Math_MulPercent` / `Math_Mul8x16`, the names
  say so (`cdValue`, `cdPercent`, `cdResult`).
- ui_1/ram.txt: 37. The menu, dialogue and window code shares `7E:A15A-A21B` as scratch, so:
  - names that mean one thing everywhere: `labelTextPos`, `menuSpriteY`, `goldBcd`,
    `dialogueSingleLine`, `windowTilemapPtr`, `uiOrBits`, ...
  - names that differ between the existing `dialogue`, `menu` and `menuText` scopes
    (`swPatternIndex` / `uiTemp5` at A1A0, `menuBlinkTimer` / `printUnusedA` at A19F, ...)
  - generic names (`uiTemp`, `uiTemp2` ... `uiTemp6`, `uiLoopCount3`, in the style of the existing
    `uiScratch` / `uiLoopCount2`) for addresses that change meaning from routine to routine inside
    one scope. Each note lists the meanings. Splitting them properly needs per-routine scopes in
    ui_1/ui_2 context.txt, which I was not allowed to edit (section 6).
  - write-only locations are named `*Unused` and their notes say "nothing reads it".
- module_c_1/ram.txt: 14 (`equipSwap`, `inventoryRemove`, `spellList`, `ringLayout`, `spiritPulse`,
  `armorDefense`, `entryBlink`, `target` (`targetCursor`), `paletteBuild`, `spellColourCycle`,
  `shopPrice`, `nameCode` scopes, plus unscoped `equipListEntry` / `equipListSlot` at 7E:186A/186C,
  which are `polarX`/`polarY` only inside the polar scope).
- module_h/ram.txt: 7 (`sceneStripCount`, `sceneHighTablePtr`, `sceneHighSlot`, and the
  `sceneDivide` / `sceneMultiply` scopes, which are added with `scope=+...`).
- misc/ram.txt: `creditsText` (7E:9000) and `creditsTilemap` (7E:9400), scope=credits.
- sound/ram.txt: `soundPtrBias` (7E:1EFA).

Nothing was appended to db/global/ram.txt.

## 4. Overrides

Pruned: 1,119 operand overrides that the generator now reproduces exactly (mostly after
`actors of=Actor`): module_b_1 682, module_b_2 369, sound 28, module_c_1 18, module_c_2 17, ui_2 5.
Rule: a line was removed only when the generated instruction text at its address is identical
without it. The check ran the generator before and after (build/ctx-c/work/prune.py) and showed
0 changed lines. I also replaced three module_h overrides with a `scope=+sceneMultiply` range
(identical output) and dropped my three ui_2 overrides at C7:6623/6658/666B in favour of the
`X=offset` lines that are now in ui_2/context.txt.

Added: raw-offset overrides (`$0000,x`, `z:$01,x`, `f:$7E0000,x`) where the index register holds a
full RAM address (OAM walks, colour buffers, HDMA tables, target candidates, save buffers). Each
block has a header comment. With PR #35's `X=ptr`/`Y=ptr` most of them could become context lines.
I did not convert them because `ptr` would also turn the label/RAM operands in the same routines
into numbers, so it would need one range per instruction.

Wrong names fixed: ui C7:51CD, 66A3, 66AA, 67BF, 67CF (`Actor::typeId` where the index is a
stat-block offset; they now read `.loword(actors)+$180`), C7:6097/60A5/60B2 (now `menuOam`,
`menuOam+4`, `menuOam+8`: slider X positions), Dialogue_BindWindowObject C0:103D/104C/104F (showed
`tsShadow`, `tileAnim2Count`, `layer1Width`; X is an object record, so they are now raw offsets),
boot BEA2-BEAE (`titleCgaddHdma`/`titleGradientSlots` leaking into tilemap offsets), boot BF8E-BF98
and AE4C (PPU shadow offsets). C0:7777 (coordinator note) is correct as it stands:
`RingMenu_FindOwnerEntry` returns X = owner * $200, an actor offset.

## 5. Context block for the coordinator (ui_1 / ui_2 / sound context.txt)

The only proposed lines are for ui_2. Each one would make one of my overrides redundant; delete
the override when you apply the line (the output should be identical apart from `.loword(...)` vs
`.loword(actors)+$180` spelling):

```
# ctx-c: index = actor offset + stats-block field offset, not a record base
C7:51CD-C7:51D0 X=offset
C7:66A3-C7:66AD X=offset
C7:67BF-C7:67C2 Y=offset
C7:67CF-C7:67D2 Y=offset
```

There is nothing for ui_1 or sound: everything there was solved with RAM names and operand
overrides.

## 6. Tool limits hit (all lifted or worked around since PR #35)

- One scope per range, so an inner range hid the outer scope's names. Example: in module_h
  `C6:4556-C6:459C scope=sceneDivide` lost `sceneMathValue`. Now `scope=+sceneDivide`.
- `X=Struct` only covers operands smaller than the struct, so four OAM entries in a row
  (`sta z:$0D,x` with X = oamBuffer+$38) cannot use `OamEntry`. I used raw offsets.
- Routine-list keys: labels inside routines (`RingMenu_LoadSpellEntries`, `loc_C0777F`) are not
  routines, so scopes for them need explicit address ranges.
- I could not edit ui context.txt, so the ui scratch area has no per-routine scopes (see
  section 3).

## 7. What remains, and why

- boot (13 uses): `View_Init` writes 7F:001E-0034 and nothing reads them. `TilemapRecord` +4/+6 at
  C7B6/C7B9 are not understood yet. 7F:0004/0006 and 7F:0030/0034 are single uses I could not
  pin down. Also, `viewBuffer` (7F:0032) is wrong: View_Init stores its block at 7F:0030, and the
  View_Init header comment is off (Y goes to $0022, not $0026; the block is at $0030, not $0032).
  Proposed: rename or remove `viewBuffer`.
- ui (8 uses): 7E:A161 (Ui_Init stores 6), A158, A1CD, A201, A221 are stored once and never read
  in ui. 7E:011F is the engine's (7E:011E word, $FE/$FF before loading). I left them unnamed.
- module_c (3 uses): 7E:011F (same as above), 7E:1830 (RingMenu_OpenScreen clears it), 7E:1810 in
  RingMenu_SaveIconPalettes (cleared only).
- Generic ui temporaries (`uiTemp`..`uiTemp6`, `uiLoopCount3`, `uiOrBits`): correct but not
  specific. The fix is per-routine scopes in ui_1/ui_2 context.txt.
- Proposed renames (not done, by the rules): `goldWork` (7E:03D0) is a generic number/multiplicand
  scratch in module_b (my scoped names override it inside routines). `nameEntryCursor` (7E:A159) is
  the generic menu sprite X (pairs with `menuSpriteY`). `swTileFlags` doubles as the "collapse
  started" flag of Window_CloseCollapseRows.
- Observations: existing unscoped boot names in bank 7F leak into game code (e.g.
  FlatMap_RenderBlockRow `rol $0010,x`). `Spr_ApplyOrder` walks sprObjects 32 times using
  group-like fields (possibly an original bug). `Stats_AddArmorBonusBits` `bit $0040` shows
  `bg3ScrollY` (not verified).

Helper scripts (untracked) are in build/ctx-c/work/: count.sh, dump.py, summ.py, uses.py,
around.py, rawop.py, scratch.py (spec files spec_b1-b6, spec_c1), prune.py, chk.sh (before/after
diff of one module's generated text).
