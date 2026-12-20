# Hand-off: reloc4 (stage 2d, branch `reloc/stage2d`)

Work list from the coordinator after PR #53. Details and proofs are in `docs/relocation.md`
("What is proven", "Found and fixed (stage 2d)", "Timing differences", "Control flow checked in
stage 2d", "Open").

## Per task

### 1. Sub-table immediates as labels: done

- Most named immediates (`#$F81E...#$FE72` module_e Fx tables, shop `ldx #$FE20...#$FEEC`, ui
  `#$7703`, `#$780A`) were already symbolic on main; their spelling now uses the interior label
  (`analysis.anchor`: nearest database label at or before the target inside the range, e.g.
  `Fx_BurstData+124` -> `Fx_BurstEffects+16`, C7:6E1F -> interior label instead of
  `Menu_Layouts+232`).
- Newly symbolic, by rule: 8 operands (C2:19D5/2391/23F7/242E `.loword(Setup_ZeroByte)` and their
  bank bytes C2:19F7/23B3/2419/244A, rule "DMA registers written with long addressing" in
  `ptrs.py`); 4 more through the `ptrarg C0:2AEE $A194 bank=A.lo` seed (C7:5E3B, 5E04, 5E16, 5E22,
  `Menu_DmaVramFar`; the bank immediate before each call is now `#^Label`).
- After merging main (25770b5): main had meanwhile hand-written the same 8 C2:19D5... operands
  in db/modules/object_1/operands.txt, so the rule's auto lines for them are dropped (hand lines
  win); the result is identical and the rule still covers new sites of the same pattern.
- By seed: 2 `ptrimm` (C2:638A bank=C2, 7E:BD27 bank=7E), plus the `ptrarg` above.
- Rejected candidates: imm-data 6 (C2:927F, C2:967C, C7:5E16 as imm-data, C6:4593, C8:EFA0,
  C8:EFB6); long-rom 39 (bank-start bases indexed by full pointers); abs-rom? 7 (C0:17C3, C0:2A03,
  C1:8056/8064/8069, C0:9A60/9A76); `jsr $0B00` 1 (RAM copy of the world-map row unpacker); audit
  immediate candidates: all the rest (VRAM addresses, DMA parameters, text codes, sprite piece
  bytes, palette index, fixed-area targets). Reasons per class in relocation.md.
- Proof (`--mod`, assets copy under build/): shop texts "Thanks, friends!!" / "Sorry, not
  enough." and a menu tile list + tile block size change. The six affected immediates follow
  (listed in modding.md row g); the shop shows the edited texts in the emulator (event jobs from
  E:\code\som-decomp\build\emu\batch\events1, state party3w); shop jobs: video differs only while
  the box is open, apu identical; newgame: video and apu identical for 7,649 frames; negative
  control (C0:2674 patched back): video differs from 1,105.
- Tool fixes found on the way: `tools/modbuild.py` (a `setup` module shadowing
  `tools/formats/setup` in codec_label_corr; remap of a reference into an edited range whose bytes
  up to the target are unchanged), `tools/dis/reloc.py` (a data-flow table inside a codec feed of
  the same bank is not emitted twice, D0:BB24).

### 2. The 12 unexplained WRAM bytes: done (7 left, proven timing)

| Byte | Result |
|---|---|
| 7E:000D | explained: two `wramptr ... ptrlo` seeds (C8 entity list pointer copy, D1 colour-set source), store sites traced |
| 7E:0013 | explained: `wramptr 7E:0013 ptrlo bank=C8` (16-bit read of a bank byte at C2:A07E) |
| 7E:0010 `tilesetStreamPtr` | explained by rule: an indexed table read takes the banks of all same-size fields that follow (C8), and a source walk crosses a fall-through into `Sprite_ParseFrame` (D2) |
| 7E:05C6 | explained by rule: stack high byte of a pushed address whose low byte was overwritten |
| 7E:0000, 0001, 0002, 0004, 0008, 0014, 7F:D018 | left, 9 frames: timing. CC window (1,872-1,890) and C8 window (2,918-2,931) attributed by area-limited rotate builds and proven by instruction traces (only the pointer carry `inc/bne` pairs and loop iteration counts differ). 7F:D018 not traced byte by byte |

Frames with unexplained bytes, rotate build (84 declarations):

| Input | Frames | before | now |
|---|---|---|---|
| attract | 12,000 | not run | 0 |
| newgame | 7,649 | not run | 9 |
| sword | 13,592 | not run | 9 |
| play_blind | 19,649 | not run | 9 |
| play_sword | 25,592 | 1,651 | 9 |
| pad build (larger), play_sword | 25,592 | 27 | 0 |
| pad build (larger), attract | 12,000 | not run | 0 (after the end-pointer rule for 7F:0080) |
| data-only pad build, play_sword | 25,592 | not run | 0 |

### 3. Unchecked control flow: done (one part not proven store by store)

- PLPs: 21 unknown-state sites (not 22) checked statically; runtime: 6,878 executed
  width-dependent immediates, 0 decoded with the wrong width.
- `JMP (abs)` through RAM: 11 sites (not 12), 4 cells; the code addresses come from symbolic
  immediates, typed tables, boss record `.addr` fields and set-up script words. Not proven store by
  store: routine fields copied from object parameters ($B4-$BA).
- Boot DB disagreement 7E:83E9/86FE: caller's DB in `Pic_GetLookupIndex` /
  `Pic_FindNearestColour`; operands are record offsets, no relocation effect.
- C1:00E9: traced from its start (`seed C1:00E9 m8 x16 t2` in db/seeds.txt; label moved).

### 4. Robustness: done

- Larger pad build: `gen.py` now lets an area with room for only some insertions take those that
  fit: 9 areas padded (was 4), 297,478 bytes moved. play_sword and attract: video, apu, spc
  identical; WRAM 0 unexplained. Data-only pad build: the same on play_sword. Areas with no free
  byte (most) still cannot be padded.
- Event text +10 in bank CA (" strong..." -> " strong and proud..."): MOD BUILD OK (same SHA-1 as
  modding.md row b). newgame: video differs 1,548-1,804, then 3,235 frames equal the original
  delayed by exactly 10 frames, the bridge scene 5,808-6,934 differs (presses land elsewhere),
  identical 6,935-7,649; attract identical in all channels.
- D1:F118: C1:85FF/8602 written `Gfx_EffectDigitTiles-24` (operand override), `unit
  D1:F101-D1:F5B0` in db/seeds.txt. `gen.py` rotation: a unit now only stops a rotation cut that
  would split it (before, any unit in an area stopped its rotation, which would have left D1
  unrotated). Left: tile 0's first byte is the last byte of `Anim_Scripts` ($FF).

### 5. D2:C680: done

`Unused_Sprites16x16` -> `RingMenu_FrameTiles`, file `ui/ring_menu_frame_tiles_D2C680`
(`tools/formats/gfx/ranges.txt`, regenerated `db/assets/gfx.txt`, docs/formats/graphics.md rows
updated). Old hand-off files (docs/handoff/datanames.md) keep the old name as history.

## Emulator results (headless, silent; build/ only)

| ROM | Input | Frames | video | apu | spc | WRAM unexplained frames |
|---|---|---|---|---|---|---|
| rotate (final, after the merge of main, 25770b5) | play_sword | 25,592 | identical | identical | 19 frames from 1,875 (timing) | 9 (the same 7 bytes); compare.py wram_safe with the harness default exclude list first differs at frame 4 (26 at c41c05d): all those bytes are explained by wramptr.py |
| rotate (c41c05d) | attract / newgame / sword / play_blind | 12,000 / 7,649 / 13,592 / 19,649 | identical | identical | 0 / 19 / 19 / 19 frames | 0 / 9 / 9 / 9 |
| pad=16,data=16,cdl (larger) | play_sword | 25,592 | identical | identical | identical | 0 |
| pad=16,data=16,cdl (larger) | attract | 12,000 | identical | identical | identical | 0 |
| data=16,cdl | play_sword | 25,592 | identical | identical | identical | 0 |
| mod: shop + menu | newgame | 7,649 | identical | identical | 83 frames from 1,113 (timing of the extra run) | - |
| mod: shop + menu | shop event jobs 301 / 313 | job length | differ only 268-306 / 401-441 (text box) | identical | - | - |
| mod: event text +10 | newgame | 7,649 | see task 4 | differs from 4,173 (same commands 10 frames later) | from 1,551 | - |
| mod: event text +10 | attract | 12,000 | identical | identical | identical | wram_safe identical |

## Hand-written lines changed under db/modules (re-apply after the re-layout)

| File | Address | Line (new) | Was |
|---|---|---|---|
| db/modules/module_e_1/labels.txt | C1:00E9 | `C1:00E9 routine Unused_OldCopy_Ai_GetCounter1` | `C1:00F0 routine Unused_OldCopy_Ai_GetCounter1Part` |
| db/modules/module_e_1/comments.txt | C1:00E9 | `C1:00E9 head Older copy of Ai_GetCounter1 (C1:0080-00FF repeats C1:0100-017F); unreferenced.` | two `C1:00F0 head Unreachable bytes of the older copy ...` lines (removed) |
| db/modules/module_e_1/context.txt | C1:0085 | `C1:0085-C1:00F9 Y=Actor` | `C1:0085-C1:00F0 Y=Actor` |
| db/modules/engine_4/operands.txt | C1:85FF | `C1:85FF .loword(Gfx_EffectDigitTiles-24)` (with a 3-line `# (reloc4)` comment above) | (new) |
| db/modules/engine_4/operands.txt | C1:8602 | `C1:8602 ^(Gfx_EffectDigitTiles-24)` | (new) |

No line of db/global/ or db/modules.txt was changed. Everything else is in db/seeds.txt,
tools/, docs/ and generated files.

## Not done

- 7F:D018 (frame 2,927) is attributed to the CC/C8 timing windows but not traced byte by byte.
- The `SetupObject` routine fields copied from object parameters ($B4-$BA) are not proven
  symbolic store by store.
- Areas without a single free byte (most banks) cannot be padded; only `rotate` moves them.
- `jsr $0B00` (RAM copy of the world-map unpacker) has no RAM label.

## Commits (branch `reloc/stage2d`, not pushed)

- c41c05d reloc: DMA long stores, cell+A.lo ptrarg, interior-label anchors, two seeds
- 8d8f982 wramptr: field-table banks, fall-through sources, stack high bytes, end pointers
- a6c2a1f reloc: C1:00E9 old copy traced, D1:F100 tiles as a real reference, RingMenu_FrameTiles (also the WRAM seeds)
- docs commit (stage 2d proof, hand-off)
- 25770b5 merge of origin/main (clean except a generated src file, regenerated)
- this hand-off update
