# Relocation (stage 2): the shifted-build proof

The source is meant to be relocatable: code and data can move, and every address the game
uses follows the link. This file says how that is checked, what the check covers, what it does
not, and what is still pinned to a fixed address. The database side (generated contexts,
pointer operands, pointer fields, seeds) is described in `docs/database.md`, section
"Relocation".

## How to run the proof

```
# 1. the default build must still be byte-identical
python tools/build.py --build-dir build/reloc --strict-assets          # MATCH

# 2. shifted builds (static check: SHIFTED BUILD OK, report in shift-report.txt)
python tools/build.py --build-dir build/reloc-rot --shift rotate       # first file of every non-fixed area moved to its end
python tools/build.py --build-dir build/reloc-pad \
    --shift pad=16,data=16,cdl=build/emu/coverage/merged.cdl           # 16-byte insertions where a bank has room

# 3. run both ROMs with the same input and compare frame by frame (video, apu, spc channels)
python tools/emu/compare.py --a baserom.sfc --b build/reloc-rot/som.sfc \
    --inputs tools/emu/inputs/play_sword.inp --frames 25592 \
    --wram-exclude build/reloc/wram_exclude.txt --keep

# 4. the WRAM channel: classify every differing WRAM byte of every frame
python tools/emu/wramptr.py decl --out build/<agent>/wram_ptrs.tsv
python tools/emu/wramptr.py record --rom baserom.sfc --inputs tools/emu/inputs/play_sword.inp --out build/<agent>/a.wd
python tools/emu/wramptr.py record --rom build/reloc-rot/som.sfc --inputs tools/emu/inputs/play_sword.inp --out build/<agent>/b.wd
python tools/emu/wramptr.py classify --a build/<agent>/a.wd --b build/<agent>/b.wd \
    --map build/reloc-rot/shift-map.tsv --decl build/<agent>/wram_ptrs.tsv \
    --exclude build/reloc/wram_exclude.txt [--used]
```

Step 2 is the static check. Every byte of the shifted ROM that differs from the original,
after mapping through the layout map, must be the operand of a symbolic reference.

Step 3 is the runtime check of what the player sees and hears. It compares three channels:
- `video`: the PPU output.
- `apu`: the stream of writes to the sound CPU ports.
- `spc`: a snapshot of the SPC700 RAM, every frame.

Step 4 is the runtime check of the game state.

For bisecting, use smaller builds such as `--shift rotate,areas=BANK_C8` (one area).

`build/reloc/wram_exclude.txt` is not in git; recreate it with these ranges:

| WRAM range | Reason |
|---|---|
| `00100-001FF` | the stack page (the harness default) |
| `08000-0D6D2` | the boot program copied to RAM: its code is relocated, so its bytes differ by design |

## The WRAM channel: `tools/emu/wramptr.py`

A relocated build legitimately differs in WRAM wherever the game keeps a ROM address: the
cell holds the relocated value. `wramptr.py classify` explains a differing byte in three cases:

- **Declared pointer cell.** The byte lies in a declared pointer cell, and the cell's value in
  run B is the layout image of its value in run A:
  - `ptr16`: the value, read as an address in one of the cell's banks, maps through
    `shift-map.tsv` to the value in B.
  - `ptr24`: the long value maps.
  - `ptrlo`: only the low byte of a pointer is left, and it matches the low byte of an image.
- **Block copy.** The byte lies in a block copy of the ROM (MVN). In both runs it is the byte
  at the copied ROM address and at its image.
- **Stack memory** (`wramstack` seed). The byte is one of:
  - part of a return address of a JSR/JSL of the database;
  - part of a long pointer that maps;
  - part of a pushed 16-bit address in one of the region's declared banks;
  - a saved status byte that differs only in N/Z.

Every other differing byte is unexplained. The exit status is 0 only if no byte of any frame
is unexplained.

`wramptr.py decl` derives the declarations from the database. The output file has the columns
cell, size, banks, stride, count and evidence per bank; `*` marks a cell that also receives
plain numbers. The rules:

| Rule | A WRAM cell is a pointer of bank B when the code stores into it a value that was |
|---|---|
| imm | an immediate the database writes as a label of bank B, or `ADC/SBC #label` (table base + index) |
| field | loaded from a pointer field or table of bank B; with the emulator's ROM-read log, also a load whose runtime reads all land on pointer fields (banks: all of theirs) |
| copy | loaded from another declared cell (fixpoint; ADC/SBC/INC in between allowed); a direct-page scratch cell is followed to its last store before the load |
| long copy | the low word of a direct-page long pointer whose bank byte the same routine sets to `#$BB` |
| record copy | copied by an `lda f:T,x / sta a:D,y / inx inx iny iny / dec / bne` loop: pointer fields of T at offset k declare D + k |
| long | stored to a cell whose byte +2 receives a bank immediate `C0-DF`; the bank is then read from the cell |
| block copy | copied by `ldx #src / ldy #dst / lda #n / mvn` from the ROM into WRAM (checked byte for byte) |
| seeds | declared by `wramptr` / `wramstack` lines in `db/seeds.txt`, each with its evidence |

All seeds were traced in the emulator. Their store sites are in the comments in
`db/seeds.txt`:

| Seed | Evidence |
|---|---|
| `wramstack 7E:0100-7E:14FF banks=D2` | the boot program's 20 task stacks (`Task_AllocSlot` 7E:AAB7: stack = (id-1)*$100 + $1F6); the Huffman reader pushes its D2 stream address (7E:A26D) |
| `wramptr 7F:0080 ptr24` | `HuffReader::pointer` of the picture decoder's reader (`Huff_InitStream` 7E:A13B/A141) |
| `wramptr 7E:E05E ptr16 bank=D1 stride=$200 count=12` | `Actor::animReturnPos`: the `$F1` call of the animation script VM (C1:D591) saves `animScriptPtr` (bank #$D1, C0:F532) |
| `wramptr 7E:E07D ptrlo bank=D1 stride=$200 count=12` | low byte of the record's +$D animation pointer (record copy C1:DFEC from the D0 type records); C0:EAF2 overwrites +$7E-7F |

## What is proven (2026-12-20, branch `reloc/stage2c`, main a573a1d merged)

On the final commit:
- the default build gives MATCH;
- lint ends `lint: 0 error(s)`;
- `--mod` without changes gives the base SHA-1.

**Rotate build** (`--shift rotate`): 848,591 bytes moved, static check OK, 0 unexpected bytes.
Compared with the original:

| Input | Frames | video | apu | spc |
|---|---|---|---|---|
| attract | 12,000 | identical | identical | identical |
| newgame | 7,649 | identical | identical | 19 frames in 1,875-2,946 (timing, below) |
| sword | 13,592 | identical | identical | the same 19 frames |
| play_blind | 19,649 | identical | identical | the same 19 frames |
| play_sword | 25,592 | identical | identical | the same 19 frames |

WRAM over play_sword (25,592 frames, 82 declarations): 1,651 frames still have unexplained
bytes. They are 12 WRAM bytes, all in short runs (see "Open" below). Before this work every
frame from 26 on differed.

**Pad build** (`--shift pad=16,data=16,cdl=merged.cdl`): banks C1, C8, CA and D2 have room
(15 + 3 + 4 + 20 insertions of 16 bytes), 157,020 bytes moved, static check OK. Over all
25,592 frames of play_sword:
- video, apu and spc are identical;
- WRAM has unexplained bytes in 27 single frames between 19,655 and 21,433, all in one cell:
  `7E:0010`, the same scratch cell listed under "Open".

### Bugs found and fixed on this branch

- **Bank C8 (video 6,972-6,977, 14,511-14,513, 25,154).**
  - Cause: `TileGfx_LoadAnimatedTiles` (C1:F5D0) indexes `TileAnim_Sets` with the unmasked map
    header byte. For list-mode maps it reads past the table, into the `$FF` fill and the pointer
    words at C8:0600, and uses them as tile page numbers (header `$C2`: C8:04C2, then
    C8:063F-0646).
  - Effect: in a moved build those words are relocated, so a different tile page was DMA'd to
    VRAM `$6C00-$7000`. These are the earlier "DC:CC00" reads.
  - Proof: an instruction trace of both ROMs. Before the VRAM divergence, the only difference
    is the byte read at C1:F5E3 (`lda f:TileAnim_Sets+65,x`, X=$1FE): 06 vs 26.
  - Fix: C8:0400-0800 is `fixed`. The game's out-of-bounds read is part of its behaviour.
- **Bank D0 (apu from 14,994).** The field menu printed text from the old address.
  `RingMenu_WindowCodes` is reached through `RingMenu_PrintBankD0` with immediates the data flow
  did not reach. Fix: `ptrimm` D0:D594/D59B/D5AF.
- **Bank D2 (video from 15,023 in a D2-only build).**
  - Cause: `RingMenu_UploadFrameTiles` DMAs from `lda #$C680 ... lda #$D2`.
  - Fix: `ptrimm D0:CE08 bank=D2`. The static check now reports this pattern (`imm-data` with
    a nearby bank immediate).
  - The label at D2:C680 is currently named `Unused_Sprites16x16`. It is not unused: the ring
    menu DMAs it.
- **Bank DC, Fx tables, and bank D9, shop texts.** `ptrarg`/`ptrimm` seeds for the
  `adc #base` / `sbc #$F800` arithmetic, plus `ptrimm C7:6E1F`.
- **Misc codec ranges (PR #36).** They now feed their label words as pointer fields (39 runs).

### Timing differences (proven)

The 19 SPC frames come from bank CC alone: a CC-only rotate gives the same SPC frames, with
video and apu identical.

The mechanism comes from instruction traces of both ROMs around frame 1,867:
1. The map piece reader at C0:CD9B does `lda [pieceDataPtr]`, then
   `inc pieceDataPtr / bne / inc pieceDataPtr+1`.
2. The piece stream moved by -$25B, so the low byte wraps at different reads: CC:5AFF in the
   shifted ROM, CC:5D5A in the original.
3. So the extra `inc pieceDataPtr+1` runs at different reads in the two ROMs.
4. Otherwise the CPU executes the same instructions on the same data, and the APU write stream
   is identical. The SPC700, clocked independently, is caught at a different point at the
   frame-end snapshot.

Data alignment changes cycle counts; a moved build cannot avoid it.

## Areas that stay fixed

These ranges are marked `fixed` in `db/modules.txt`; the reasons are also in the comment at
its top.

| Range | Why it cannot move |
|---|---|
| `C0:FFB0-C1:0000` | the cartridge header and vectors |
| `C3:06C8-C5:0000` | sound codec blobs, one per bank; the last sample of C3 runs on into C4 (the driver steps the bank at the wrap, C3:0489) |
| `C6:0000-4000` | world map tiles, read as bank `$C6` + computed offset (C1:F83C) |
| `C6:7D80-C7:5000` | world map: pointer words at C6:8000 with bank bits at C6:7FC0, read by RAM code copied from C0:9A60 |
| `C8:0400-0800` | `TileAnim_Sets` is read past its end with the map header byte (above): the fill and the pointer words at C8:0600 must keep their values |
| `CB:0000-CC:0900` | compressed tileset stream: tileset 27 starts at CB:FC32 and crosses into CC |
| `CD:0000-CF:FE00` | the map piece stream CD:0804 -> CE -> CF crosses bank ends; the bank of a piece comes from its number (C0:CC72) |
| `D4:0000-D5:0000` | weapon / effect sprite tiles: `Gfx_ExpandTilesForActor` gets bank `$D4` and Y = tile number * 24 from the bank start (C1:86C6, C0:EA31) |
| `D5:0000-D9:FC00`, `DA` | sprite tile pools: type records give the first tile as a 64-byte unit number and bank - `$D5` |
| `DC:0000-DC:F927`, `DD-DF` | map tiles: type 6 run lists address DC:0000 + index * 32 through banks DC-DF; tile animation DMAs from bank `$DC` at `$8000 + n * $200` |

Making any of these movable means changing the code that computes the address (adding a base
symbol). That changes bytes, so it is a stage-3 decision.

## What it covers and what it does not

- **Coverage.** Only code and data that the inputs exercise are proven at run time.
  - The database knows 190,890 bytes of code in the ROM.
  - attract, newgame, sword and play_blind together execute 47,159 of them (24.7 %).
  - The same inputs read 303,963 non-code bytes as data (15.9 %).
  - The figures come from the emulator CDL logs. play_sword extends sword and has no separate
    log.
  - Code never executed is checked statically only. That includes most spells, most bosses,
    later maps, the world map flight, and most of the shop and ring menus.
- **What the static check sees.** It sees every operand and every pointer field the database
  knows about. It cannot see a pointer that nobody marked:
  - a raw 16-bit immediate used as an address;
  - a pointer inside a codec binary whose codec does not report it;
  - an address computed by arithmetic from a bank start.

  Those are what the runtime check finds.
- **`Gfx_EffectDigitTiles` (D1:F118).** The expanders C1:C5D1/C731/C8A9 read 50 tiles from
  D1:F100, which is the last byte of the animation scripts (`Anim_Scripts+38144`, operands
  C1:85FF/8602). This works as long as the scripts and the tiles stay in one piece, as they do
  now: D1 is one file and has no room for padding. It would break with either:
  - a `--mod` build that changes the size of the animation scripts;
  - padding between the two ranges.
- **`SetupFrames_CA_Unused` (CA:B57C-BE00).** It has no static reference and no runtime read in
  the merged coverage, so it is unreferenced. The only reads near it are by C2:2314, which reads
  `Setup_PaletteLists` (CA:BE00 on).

## Remaining raw address-like operands

`shift-report.txt` of the rotate build lists every raw value that looks like a ROM address,
by category:

- `long-rom`: `f:$xx0000,x` bank-start operands indexed by a full pointer.
- `imm-bank` / `mvn-rom`: bank bytes. They only matter if a range moves to another bank.
- `abs-rom?`, `imm-code`, `imm-data`, `data-ptr`: the values executed in the runs are counts,
  masks and VRAM addresses.

The unexecuted ones are unproven.

## Open

- **WRAM, 12 unexplained bytes** (play_sword, rotate build):
  - **7E:000D**: 1,609 frames, in runs of at most 9 frames from frame 1,392 on (value `$08` vs
    `$58`). No CPU instruction reads or writes $0C/$0D in the first differing frame of a window
    (traced at frame 2,400 in both ROMs). It is probably written by DMA or through WMDATA; the
    source is not found yet.
  - **7E:0000-0014 and 7F:D018**: single frames 1,872-2,927, all inside the CC timing window
    above. They are direct-page scratch of the map piece decoder, sampled in the middle of its
    work: traced at 1,872, the decoder at C0:CC2A-CFC9 is running at the frame end in both
    runs, at different points. This is timing, but not proven byte by byte.
  - **7E:0010**: 28 frames from 2,924 in the rotate build; 27 frames in the pad build.
    - In the rotate build the shifted value is a C8 address, held in `tilesetStreamPtr`.
    - Its load, C2:A078, reads a table whose entries the runtime-read rule does not see as
      pointer fields of C8.
  - **7E:05C6**: frame 999. The Huffman reader (7E:A26D) pushes this byte in 8-bit mode; the
    stack rule only knows 16-bit pushes.
- **Not looked at on this branch:**
  - the 22 PLPs with unknown pushed state;
  - the 12 `JMP (abs)` through RAM;
  - the boot-module DB disagreement at 7E:83E9 / 86FE.
- **Not done:**
  - turning the sub-table immediates (`ldx #$F81E`, `ldy #$7703`, `adc #$780A`, shop messages
    `#$FE20...`) into `.loword(Label)` operands, now that interior codec labels exist;
  - the C1:00E9 M/X start.
- **WRAM classification ran for play_sword only.** The other inputs were checked on video, apu
  and spc only.
