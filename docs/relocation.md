# Relocation: the shifted-build proof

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
python tools/build.py --build-dir build/reloc-pad --shift pad=16,data=16   # 16-byte insertions where a bank has room
python tools/build.py --build-dir build/reloc-datapad --shift data=16      # the same, only in front of data
python tools/build.py --build-dir build/reloc-shuffle --shift shuffle=1    # routines and tables of each bank in another order

# 3. run both ROMs with the same input and compare frame by frame (video, apu, spc, wram_safe)
python tools/emu/compare.py --a baserom.sfc --b build/reloc-rot/som.sfc \
    --inputs tools/emu/inputs/play_sword.inp --frames 25592 --keep

# 4. the WRAM channel: classify every differing WRAM byte of every frame
python tools/emu/wramptr.py decl --out build/<name>/wram_ptrs.tsv
python tools/emu/wramptr.py record --rom baserom.sfc --inputs tools/emu/inputs/play_sword.inp --out build/<name>/a.wd
python tools/emu/wramptr.py record --rom build/reloc-rot/som.sfc --inputs tools/emu/inputs/play_sword.inp --out build/<name>/b.wd
python tools/emu/wramptr.py classify --a build/<name>/a.wd --b build/<name>/b.wd \
    --map build/reloc-rot/shift-map.tsv --decl build/<name>/wram_ptrs.tsv \
    --boot-a build/reloc/boot.bin --exclude 00100-001FF [--used] [--explained-out FILE]
```

Step 2 is the static check (`tools/dis/shiftcheck.py`; the rules are in
[database.md](database.md#shifted-builds)). It accounts for every byte: each original byte is
placed or is filler that was left out, and a byte that differs, after mapping through the layout
map, lies in a symbolic field, in codec ranges too. It checks the value of every symbolic field,
changed or not: the original value is resolved to the byte it addresses, that byte is looked up in
the map, and the field must hold the address found there. The re-compressed boot program must
decode to the linked image, which is held to the same rules. `make moved` builds all four and
prints which fields each build changed. The builds need nothing beyond the tracked tree and give SHA-1 `ba5fd97167d2ad1370f3d18bd86c509dc3120555`
(rotate), `3b16c2be088da41b71896fd62a9dbee978cdb3da` (pad), `c09ccb0d40e4ca109b1ef21c19d16c5a0b2e4f77` (data-pad) and
`b83339ea7cd84e108ae3df0e88bb08a032f8a857` (shuffle).

**The checksum in the header.** These builds once kept the original's checksum words; now they get their own. The ROMs
were `291838f1df9fc882114a128f3a72ff64c601623b`, `cd9d5e329090868f26a8b98389a61569de97d579` and
`a6cf85e39ec822cef3998abf2eea8c0de7c159d6` before (`6dfc2f8120928b7771233a834a24264c01fee6bd` with `cdl=none`), and
differ from today's in the bytes C0:FFDC-FFDF only (compared byte by byte; the layout maps are equal). Every run
described on this page before the section "Rotation by whole pages" was made on the ROMs with the old
words; it is named here by today's SHA-1. Played again on today's ROMs: the 114 jobs of the sample and the 286 of the milestone list (353
different jobs), on the rotated and the padded ROM, each with its recorded result (`make sample`, `make milestone`). Not played again: the other rows of
`tools/emu/joblists/*.tsv` and all of the data-padded ROM. No run of the coverage log (`merged.cdl`, below) ever read the four bytes.

**Where the padding's room comes from.** A padded build takes the room for its insertions from
the free space at the end of each area, then from fill runs inside it (32 or more bytes of one
`$00`/`$FF` value). A run that ends its file or is followed by code is padding and may always be
taken. A run that ends an object (a label or a typed or codec range starts right after it) may be
the tail of a table read with computed offsets, so it is taken only when the emulator never read
or executed a byte of it while the comparison runs played the original. That is the only thing
the emulator's evidence decides in a shifted build, and it is tracked in `db/unread_fill.txt`:
the 4 such runs, 3 `unread` (C1:4B64-4C00, C8:0080-0100, D2:839A-8400) and 1 `read`
(C8:0CFE-1000). The padded builds read that file. `cdl=FILE` in the `--shift` spec decides from a
Mesen code/data log of the original instead, and `cdl=none` takes none of these runs (the pad
build is then `2caa224e...`, 224,892 bytes moved). The file was made with
`python tools/dis/unreadfill.py --write --cdl build/emu/coverage/merged.cdl` (the merged log of
every traced run, `coverage.py merge`); the OR of the per-worker logs of a full selection run gives
the same file:

```
python tools/emu/jobcmp.py run tools/emu/joblists/selection.jsonl OUT --states DIR --b rot=...
python tools/emu/jobcmp.py cdl OUT build/x/sel.cdl
python tools/dis/unreadfill.py --check --cdl build/x/sel.cdl      # 0 problem(s): the same decisions
```

`python tools/dis/unreadfill.py --check` (part of `make check`) fails when the database no longer
has exactly those runs, for example after a layout change; a log from part of the selection is not
enough (one worker's log alone marks more runs as read and gives another pad ROM).

Step 3 is the runtime check of what the player sees and hears. It compares four channels:
- `video`: the PPU output.
- `apu`: the stream of writes to the sound CPU ports.
- `spc`: a snapshot of the SPC700 RAM, every frame.
- `wram_safe`: work RAM without the bytes listed in `tools/emu/wram_exclude.txt`: the stack page
  and every byte that step 4 explained on the rotate and pad builds (return addresses, cells that
  hold ROM addresses, relocated operands of the boot program's RAM copy). It is a quick check;
  step 4 is the exact one (it checks that each such cell holds the moved address). On the
  b7e0364 builds `wram_safe` of play_sword differs on the rotate build in 92 frames (the 7
  timing frames 1,872, 1,875, 1,890, 2,919, 2,927, 2,930-2,931 and the 85 frames of the colour
  triple read, 25,044-25,101 and 25,112-25,138) and on the pad build in those 85 only; attract
  is identical on both.

Step 4 is the runtime check of the game state.

For bisecting, use smaller builds such as `--shift rotate,areas=BANK_C8` (one area).

`record` takes `--sram FILE.srm` for the inputs that start from a battery file. `--boot-a` is the
`boot.bin` of a build that gives MATCH (step 1); run B's is taken from beside the shift map.
`--exclude 00100-001FF` leaves out the field engine's stack page, whose return addresses the
classifier does not follow.

## The WRAM channel: `tools/emu/wramptr.py`

A relocated build legitimately differs in WRAM wherever the game keeps a ROM address: the
cell holds the relocated value. `wramptr.py classify` explains a differing byte in these cases:

- **Declared pointer cell.** The byte lies in a declared pointer cell, and the cell's value in
  run B is the layout image of its value in run A:
  - `ptr16`: the value, read as an address in one of the cell's banks, maps through
    `shift-map.tsv` to the value in B.
  - `ptr24`: the long value maps.
  - `ptrlo`: only the low byte of a pointer is left, and it matches the low byte of an image.
- **Block copy.** The byte lies in a block copy of the ROM (MVN). In both runs it is the byte
  at the copied ROM address and at its image.
- **Boot program.** The byte lies in the boot program's RAM copy (7E:8000, `--boot-a` /
  `--boot-b`), and in both runs it is still the assembled byte of its own build: a relocated
  operand of the boot code (7E:96AA, the title picture's stream address, frames 4-1,060 of
  play_sword; 7E:AD98-AF26 and D169-D562, persistent). A byte of that range that has been
  overwritten since (the field and the menus reuse 7E:9000-D6FF) is checked like any other.
- **Half-written cell.** The byte lies in a declared cell whose value does not map in this frame,
  keeps its value into the next frame in both runs, and the cell maps there: a cell caught at the
  frame end between the writes of its two bytes (`inn_save.inp` frame 1,727: the record copy at
  C1:DFEC has written Actor+$7A-7B, the low byte of the +$7B pointer, and not yet +$7C).
- **Stack memory** (`wramstack` seed). The byte is one of:
  - part of a return address of a JSR/JSL of the database;
  - part of a long pointer that maps;
  - part of a pushed 16-bit address in one of the region's declared banks;
  - the high byte alone of such an address whose low byte has been overwritten since (an 8-bit
    push over it: 7E:05C6, frame 999 of play_sword);
  - the low byte alone of such an address, pushed by an 8-bit PHA (7E:05C5, frame 656 of the
    inputs that start with `load_slot1.inp`: the boot program's interrupt handler at 7E:A266
    saves A while it holds the low byte of the Huffman reader's D2 stream address, `$1E` of
    D2:EE1E, `$12` of its image D2:7112 in the rotate build);
  - a saved status byte that differs only in N/Z.

An address equal to the start of a layout piece is also accepted as one past the end of the
piece before it (a stream pointer left at the end of the stream: `HuffReader::pointer` 7F:0080
holds D2:FDFE, the end of `Gfx_TitlePictureStream`, which the next piece starts at).

Every other differing byte is unexplained. The exit status is 0 only if no byte of any frame
is unexplained.

`wramptr.py decl` derives the declarations from the database. The output file has the columns
cell, size, banks, stride, count and evidence per bank; `*` marks a cell that also receives
plain numbers. The rules:

| Rule | A WRAM cell is a pointer of bank B when the code stores into it a value that was |
|---|---|
| imm | an immediate the database writes as a label of bank B, or `ADC/SBC #label` (table base + index) |
| field | loaded from a pointer field or table of bank B, or an offset plus a base read from a pointer field (`adc f:PaletteAnim_Data` at C2:BD16: `PaletteAnimEntry::dataPtr` 7E:D208, 16 entries); with the emulator's ROM-read log, also a load whose runtime reads all land on pointer fields (banks: all of theirs). An indexed table read (`lda f:T,x`, `lda T,y`) takes the banks of all pointer fields of the same size that follow each other from the field it starts at (up to 8 banks within $1000 bytes): `tilesetStreamPtr` 7E:0010, loaded at C2:A078 from a list of 3-byte entries whose words point into C8 |
| copy | loaded from another declared cell (fixpoint; ADC/SBC/INC in between allowed); a direct-page scratch cell is followed to its last store before the load. The walk back crosses a routine or entry label that is entered by falling through from the instruction before it (not after RTS/RTL/RTI/JMP/JML/BRA/BRL): `lda [$00]` at C0:F643 falls into `Sprite_ParseFrame` (C0:F645), which stores $10 |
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
| `wramptr 7E:000D ptrlo bank=C8` | `Entity_LoadList` (C0:DCEC/DCEF) and `Object_ClearAll` (C0:E1AA/E1AD) copy `entityListPtr` (7E:E802) to $0D-$0F; $0E/$0F are reused at once (C1:CD5A `stz $0E`, C0:E78F, C0:E7A1), the low byte stays (traced frames 1,387-1,392) |
| `wramptr 7E:000D ptrlo bank=D1` | `Actor_StepPaletteCycle2` (C0:EE65-EE73) puts the colour-set source `Anim_ColorSets+n` in $0C-$0D (from frame 12,096) |
| `wramptr 7E:0013 ptrlo bank=C8` | `Tileset_UnpackMetatiles` (C2:A07E) reads the bank byte of a 3-byte C8 list entry with 16-bit A: the next entry's low byte lands in $13 (frames 2,918-2,923) |
| `wramptr 7E:A1D1 ptr24` | `textSavedStream`: the text reader saves its stream address and bank before a sub-string (`Text_CodeName` C0:1831/1836, `Text_EnterTableString`) and before the gold window (`Dialogue_SaveStream`); C9:28B6 at play_sword frame 5,376 |
| `wramptr 7E:A1D5 ptr16 bank=C9`, `bank=CA` | `choiceSlotPtr`: `Text_CodeChoose` stores Y, the stream address after `[choose]` (C9:CCAC, shop_buy_sell frame 2,718); the name codes store plain RAM offsets |
| `wramptr 7E:A21C ptr24` | `menuSavedNmiVector`+1: `Menu_InitScreen` copies the field NMI trampoline's target (00:C0A8 in the original, 00:C070 in the rotate build) and restores it on leaving the menu |

## What is proven

On the current tree:
- the default build gives MATCH (`--strict-assets`: 377 codec ranges, 0 from the ROM);
- lint ends `lint: 0 error(s), 1 warning(s)`. The warning asks for `run=08` for `data/tilesets_c8.s`, because three pointers
  (CB:405A on) hold bank `$08`, which shows only the upper half of a bank. They are read through bank `$C8`:
  `Tileset_UnpackMetatiles` sets the bits of `$C0` in the bank byte before it stores it (C2:A07E-A085; `bank_without_base` in
  `game.toml`), so the file may lie in the lower half. It does in the rotated ROM (C8:1740) and in the one rotated by whole pages (C8:6DF0);
- `--mod` without changes gives the base SHA-1 (`MOD BUILD OK ... (identical to baserom.sfc)`).

**Rotate build** (`--shift rotate`): 845,847 bytes moved, static check OK, 0 unexpected bytes,
`alignment ... 6 rule(s), 0 fix(es), 0 broken`. Compared with the original on the rotate build
of b7e0364 (SHA-1 `ba5fd971...`; the current rotate build is that ROM but for the header's checksum, and
play_sword run again on it gives the row below), with the `ppu` and `spcio` channels too (status_party starts from a battery file, `compare.py --sram build/emu/states/party3w.srm`):

| Input | Frames | video | apu | spc | ppu | spcio (port reads) |
|---|---|---|---|---|---|---|
| attract | 12,000 | identical | identical | identical | identical | identical, 5,648,118 |
| play_blind | 19,649 | identical | identical | 19 frames in 1,875-2,946 (timing, below) | 1,895-4,637 | identical, 7,902,398 |
| play_sword | 25,592 | identical | identical | the same 19 frames | 1,895-4,637 and 25,044-25,151 | identical, 10,143,570 |
| status_screens | 15,156 | identical | identical | the same 19 frames | 1,895-4,637 | identical, 6,197,042 |
| status_party | 3,106 | identical | identical | identical | identical | identical, 1,427,357 |

The ppu frames are original stray reads with the picture identical ("Original stray reads"
below: slot 6 streamed from `00:CB00` in the opening, the colour triple read past
`Pal_WindowColourSets`).

**Pad build** (`--shift pad=16,data=16`). An area that has room for some but not
all of its insertions takes the ones that fit (address order), so every area with any room is
shifted: C1, 02, C8, CA, D2, D3 and DB (46 insertions of 16 bytes), 258,412 bytes moved,
static check OK, `alignment ... 6 rule(s), 1 fix(es)` (one fill byte left out at DB:F82E). The
other areas have no free byte that may be taken: D9 has room only in front of the pinned
`D9:FFE0`, and the only fill run of `BANK_DC_3` lies in the burst-frame unit (gap "A fill run
read as burst frames" below; until then the pad build also padded DC, 48 insertions, 259,114
bytes moved). On the current pad build (SHA-1 `3b16c2be...`; DB's insertion that had gone to
DB:5B9E now goes to DB:C64A, gap "The byte after a packed stream" below) play_sword is identical
in video, apu and spc, with spcio identical (10,143,570 reads) and ppu differing only in frames
25,044-25,151, the colour triple read below; `wram_safe` differs in those 85 frames only. The
pad build of b7e0364 (`cbbb7f81...`), on which the work RAM table below was made, gave the same.

**Jobs** ("Jobs run on both ROMs"): all 892 jobs ran on the original and the rotated ROM: 655
identical in every channel, 237 differing, each only in traced kinds of "Differences that are not
gaps", original stray reads (the guard box read among them) or an original crash. All 892 ran on the padded ROM of the tree before the last gap
above: 778 identical, 114 differing, one of them by that gap. All 892 then ran on the current
padded ROM: 779 identical, 113 differing; the gap's job is identical and every other job gives the
same result as on the earlier padded ROM.

**Work RAM** (`wramptr.py classify`, b7e0364 rotate and pad builds against the original, with
`--boot-a` and `--exclude 00100-001FF`): frames in which a differing byte is not a declared
pointer cell holding its target's moved address (nor one of the other explained kinds of "The
WRAM channel"), and what those bytes are:

| Input | Frames | rotate | pad |
|---|---|---|---|
| attract | 12,000 | 0 | 0 |
| play_blind | 19,649 | 9 (timing) | 0 |
| play_sword | 25,592 | 94: 9 (timing) + 85 (colour triple) | 85 (colour triple) |
| status_screens | 15,156 | 9 (timing) | 0 |
| status_party | 3,106 | 0 | 0 |
| ring_party | 6,008 | 0 | 0 |
| menu_settings | 6,020 | 513 (4,599-5,111, colour triple) | the same 513 |
| magic_forced | 6,341 | 1,264 from 5,072 (kind 4) | 7 single frames (kind 4) |
| shop_buy_sell | 11,047 | 0 | 0 |
| inn_save | 4,802 | 0 | 0 |
| name_entry | 2,250 | 0 | 0 |

- Timing: frames 1,872, 1,875, 1,889-1,890, 2,919, 2,923, 2,927 and 2,930-2,931; 7 bytes
  (7E:0000, 0001, 0002, 0004, 0008, 0014, 7F:D018), traced under "Timing differences".
- Colour triple: 7E:A1AE-A1B3 (`windowEditColours` +8..+$D), written by
  `WindowEdit_CopyColourTriple` from the bytes past `Pal_WindowColourSets` (C7:6117; frames
  25,044-25,101 and 25,112-25,138 of play_sword, 4,599-5,111 of menu_settings).
- Kind 4: the magic level detail screen finishes about 2 frames later in the rotated build. With
  the original's frames compared at the best offset (mostly 2 frames earlier) what is left
  differing is pointer cells only (7E:A201, A20B-A20C, 1D01-1D02). The 7 pad frames (5,072,
  5,311, 5,318, 5,321-5,323, 5,334; bytes 7E:970E-970F, 969A, 18EC, 18C2-18C3, 18E4, 18F6, 9641)
  are single frames equal before and after; 5,311 equals the original one frame off. Classified
  by this pattern, not traced to an instruction.

**Data-only pad build** (`--shift data=16`, insertions only in front of data
ranges, 39 insertions in the same 7 areas, 261,424 bytes moved, static check OK; SHA-1
`c09ccb0d...`). All 892 jobs of the selection and the 141 later jobs ran on it: 879 identical, 154
differ, all of known kinds, no relocation gap ([The data-padded ROM](#the-data-padded-rom)).

**Fields the builds test.** 43,438 symbolic fields hold a ROM address or a part of one. Rotate
changes the value of 27,386, pad of 7,797, data-pad of 7,950, shuffle of 14,438, together 27,452; every one is
checked against its moved target. No build changes the other 15,986
(`python tools/dis/shiftcheck.py coverage DIR DIR DIR DIR --list FILE` lists them): of 9,454 the target does move, but they are
relative branches that move together with it (9,391) or bank bytes (63; nothing changes bank), and the
targets of 6,532 never move: they lie in fixed files, in the boot program and in a few files that
no build shifts. For those the check shows only that they still hold the original value.

**Modified builds** (`--mod`, docs/modding.md):

| Edit | Result |
|---|---|
| two shop messages, one +7 bytes and one -7 bytes (same range, `RingMenu_SettingStatusMasks` D9:FE12 the same size); a run added to `Menu_FileSelectTiles` and a block of `Menu_SliderTrackBlock` cut from 9 to 7 words (`Menu_Layouts` the same size) | the immediates that address sub-tables follow: C0:7B0D `#$FE2D` -> `#$FE34`, C0:2673 `#$76AF` -> `#$76B3`, C0:2648 `#$7703` -> `#$7707`, C0:26AB `#$77D1` -> `#$77D5`, C0:2630 `#$77C7` -> `#$77CB`, C7:6E1F `#$75D2` -> `#$75D6`. In the emulator (event jobs started from a party state) the shop shows the edited texts; against the base, video differs only while the text box is open (frames 268-306 and 401-441), apu identical. newgame (name entry uses the edited menu layout): video and apu identical for 7,649 frames. Negative control: the same ROM with C0:2674 patched back to `$76AF`: video differs from 1,105 |
| event text `$400`: two words inserted into one line (+10 bytes in bank CA) | newgame: video differs 1,548-1,804 (the longer line), then equals the original 10 frames later through the story (3,235 frames at lag 10; still screens equal at lag 0); scattered frames 4,600-5,180 and the bridge scene 5,808-6,934 differ (the script's presses land at other moments of the delayed scene); identical from 6,935 to 7,649. attract identical in all channels |

### Relocation gaps found and closed

The emulator comparisons found these gaps; each is closed, by a symbolic reference or, for
bank C8, by keeping the area `fixed`.

- **Sub-table immediates.** Operands that address a table inside a codec range are written
  against the interior label (`analysis.anchor` picks the nearest database label at or before
  the target inside the range, so `Fx_BurstData+124` becomes `Fx_BurstEffects+16`). New
  pointers: C2:19D5/2391/23F7/242E and their bank bytes (`Setup_ZeroByte` as DMA source, stored
  with `sta f:A1TL7`, a rule in `ptrs.py`), C7:5E3B and C7:5E04/5E16/5E22 (`ptrarg C0:2AEE $A194
  bank=A.lo`, `Menu_DmaVramFar`), C2:638A (`ptrimm`, compared with a pointer field), 7E:BD27
  (`ptrimm`, a DMA source inside the boot program). `tools/modbuild.py` remaps a reference into
  an edited range when the bytes from the range start to the target are unchanged.
- **D1:F100**: the digit tiles are one codec range and their base is written against it (below).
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
    a nearby bank immediate). The label at D2:C680 is `RingMenu_FrameTiles`
    (`tools/formats/gfx/ranges.txt`).
- **Bank DC, Fx tables, and bank D9, shop texts.** `ptrarg`/`ptrimm` seeds for the
  `adc #base` / `sbc #$F800` arithmetic, plus `ptrimm C7:6E1F`.
- **Misc codec ranges.** They now feed their label words as pointer fields (39 runs).
- **Status screen and weapon-skill detail (bank C7).** The two screens are reached by
  `tools/emu/inputs/status_screens.inp` (status screen, weapon-skill page, detail of the sword)
  and `status_party.inp` (status screen of the second and third character, with their MP line).
  The base ROM's instruction trace of the two runs executes all ten caption operands
  (`ldy #.loword(Text_StatusScreen+$xxx)` at C7:6428, 6451, 646A in `WeaponLevels_ShowDetail`,
  and C7:6933, 6962, 6978, 6997, 69BB, 69C7, 6A03 in the `Status_Put*` routines; 6A03 only for the
  second and third character). With those operands symbolic, the first comparison of
  status_screens still differed in video from frame 14,843 to the end (314 frames): the detail
  showed its first caption but no type name and none of the text after it. Cause: the type name comes
  from `WeaponLevels_TypeNamePtrs` (C7:7BB7, `lda f:WeaponLevels_TypeNamePtrs,x` at C7:643E, then
  `MenuText_PutMenuString` in bank C7), 8 words into `Text_StatusScreen` that the misc codec
  range held as numbers; `Text_StatusScreen` moves by -$E0 in the rotate. Fix: `ptrfield C7:7BB7
  ptr16 bank=C7 count=8` (db/seeds.txt); the rotated ROM changed in exactly those 16 bytes, and
  both inputs are now identical in video and apu.
- **A null word typed as a pointer (bank DC, the target-burst definitions).** Found by a forced
  boss job (type `$68` on map `$04F`, 7,000 frames; "Jobs run on both ROMs" below): video differed
  in frames 1,840-2,053 (214 frames), spc from 1,835, apu identical. The instruction traces of
  both ROMs first differ in `Fx_StartPaletteLayer` at C1:33CB (`lda f:Fx_EffectData+12,x`): the
  colours word of the third target-burst definition (DC:FB29) is `$0000` in the original, which
  the routine tests (`ldy @targetColours / beq`), and was `$02E0` in the rotated ROM, so that
  build loaded colours for a burst that has none. Cause: `ptrfield DC:FB09 ptr16 bank=C8
  stride=16 count=4` typed all four words, and a `ptrfield` with an explicit ROM bank types a
  zero too (C8:0000 is a ROM address: the word became `Map_ScrollPresets`, which moves by +$2E0
  in the rotate and by +16 in the pad build). Fix: the run is `count=2` and the fourth word has a
  line of its own; DC:FB29 stays a number. The rotated ROM changed in exactly those 2 bytes; the
  job is then identical in video, apu and spc for 7,000 frames. The other typed words whose value
  is 0 were listed (168): the six `Ai_TypeTable` frame words and one `SetupGfx_Entries` word
  that point at a bank start are pointers; the 160 zero words of the missile-script column of
  `Stats_Spells` are still typed (see "Open").
- **Biased pointers in the type records `$F6`-`$F8` (D0:0F60).** Found by a forced boss job
  (type `$7B` on map `$0CC`, 7,000 frames): apu differed from frame 5,736 to the end, video in
  670 frames from 5,753. The traces first differ in `Actor_RunAnimScript` at C0:F587
  (`lda [animTableEntryPtr]`): both ROMs read D1:37CA, the sixth entry of `AttackTable_TypeE0`,
  which the rotate moves to D1:358A. `Actor_LoadAttackRecord` (C0:EA41) gives a character
  `attackAnimTable = typeRecord+7 + attackWeaponKind * 240`; the three records hold
  `AttackTable_TypeE0 - 13 * 240` (D1:2B90, an address inside the character frame lists) in +7
  and `Anim_CharFrameLists - 13 * $200` (D1:0640, inside `AttackAnim_ByMonsterType`) in +$B and
  +$D. The codec feed types a column only where the value is an animation label, so these nine
  words stayed numbers. Fix: `ptrfield D0:0F67 / D0:0F6B / D0:0F6D ptr16 bank=D1 stride=16
  count=3`, and the `unit` that held `AttackAnim_ByMonsterType` and `Anim_WeaponOffsets`
  (D1:05C0-2040) now runs to the end of `AttackTable_TypeE0` (D1:05C0-37CC; today from D1:0480, below), so the biased
  addresses and their tables keep their distance. The rotated ROM changed in exactly those 18
  bytes; the job is then identical in video and apu for 7,000 frames (spc differs in 5 frames,
  78-117, sound snapshot frames: kind 1 of "Differences that are not gaps"). The +$B / +$D words were typed from the code that reads the column
  (`Actor_LoadAttackRecord`, actors past the three characters), not from a run: the traced
  actor was a character, which takes its frame list from `Anim_FrameListPointers`. After the
  fix no word of the columns +2, +5, +7, +$B, +$D of the 256 records is a number other than
  `$FFFF`.
- **The frame bank of the type records (`Ai_TypeTable` +2, D0:0000).** Found by a door job (door
  `$304`, map `$048`) and a monster job on the same map: video from frame 167, apu from 243. The
  traces first differ at C0:F657 (`lda [spriteFramePtr]`, `Sprite_ParseFrame`): the record copy at
  C1:DFEC had taken the +2 word of type `$2E` (D0:02E2, `$0000`) as `$15E0` in the rotated ROM,
  the image of D3:0000, but the actor reads it in bank D2. The word is read in the bank
  `Actor::frameBank` holds, and the code that sets it decides the bank of every record:
  `Entity_TrySpawn` gives `$D2` to a type with bit 7 and `$D3` to the others (C0:DE83),
  `Party_InitCharacter` gives `$D2`, and `Stats_InitActor` gives `$D2` to an actor that
  `Stats_ClassifyActor` marks `ACTOR_KIND_SHADOW_X`: types `$20`, `$2E` and `$3F` (C0:5712). Every
  other change of `typeId` keeps the bank: the status forms of `Combat_UpdateStatusForm`
  (characters: `$E4`-`$E6`, `$EC`-`$EF`, `$F0`-`$F5`, `$F6`-`$F8`; monsters: `$83` and the
  `Combat_TransformTypes` `$00`-`$17`), the remains of `Monster_HandleDefeat` (`$F9`-`$FF`,
  `$00`-`$07`), and the AI's clones (`act_43`) and type changes (`act_81`). The decoded AI scripts
  were walked from every type's entry: all 31 `act_43` and 19 `act_81` are reached from monster
  types (bank D3) or from the remains, whose script turns a remains object with
  `COMBAT_FLAG_CHEST` into the chest, type `$EA` (`act_81 $05, $EA`). So `$EA` is read in bank
  D3 too (its word `$0582` lies in the D3 table, next to the remains'), while it had been typed
  D2 with the other records from `$84` on; no map list spawns `$EA`. Shadow X cannot become `$83`
  or a transform type: their `statusProtect` is `$7FFF` and `Combat_ApplyStatus` strips protected
  statuses. Type `$56` shares the Shadow X AI script but is not classified as Shadow X and no map
  spawns it; it stays D3. Fix: the `D0:0002` run is split around `$20`, `$2E` and `$3F` (bank D2)
  and the `D0:0842` run around `$EA` (bank D3). The rotated ROM changed in those 8 bytes. Both
  jobs are then identical in video, apu, spc, map and the `ppu` channel. The pad build moves D2
  and D3 by the same amount and cannot show this gap.
- **A held frame in the set-up sprite scripts (bank C1).** Found by a forced boss job (type `$66`
  on map `$077`): the rotated ROM crashed at frame 6,959; video differed from 5,896. Both ROMs read
  C7:D86E at C2:1A9D (`SetupObj_BuildFrame`); the word came from the sprite script at C1:6AA8,
  which the set-up codec had not reported as a pointer. A frame entry with delay 0 holds its frame
  (`SetupObj_UpdateAnimation` steps no further while `animDelay` is 0), and the codec took it for
  the end of the script; but an action script can set `animDelay` again (`poke $009E, $0003`,
  C2:3931 in the trace), and the script goes on with the next entry. The codec now walks on after
  a delay-0 entry while the next byte lies before the next script start of the table
  (docs/formats/setup-sprites.md): of the 211 delay-0 entries, 207 stand right before another
  script and one after the last script, three are holds inside a script, and the three words after
  them (C1:6A38, C1:6AA8, C1:6B14, all bank C7) are now label words of the codec and pointer
  fields. The rotated ROM changed in those 6 bytes.
- **Tile pages read past the fixed part of bank DC.** Found by a forced boss job (type `$65` on map
  `$13D`) and a door job (door `$19F`): VRAM `$6C00-$6FFF` differed (video in single frames
  92-96). `TileGfx_LoadAnimatedTiles` DMAs page n from DC:8000 + (n & $3F) * $200, with n read from
  the fixed `TileAnim_Entries` through the unmasked map header byte (original-bugs.md). Of the
  pages past the fixed file (DC:F927), only `$3F` can be requested (all 256 header values checked
  against C8:0400-0646): the `$FF` fill of the list-mode maps gives DC:FE00-FE7F, inside the Fx
  tables of `fx/effect_data.s`, which the rotate moved. The original reads those bytes as tiles
  too. Fix: the bank from the codec range `Fx_EffectData2` (DC:FC05) to its end keeps its address
  in every shifted build (`align DC:FC05-DD:0000 $10000` with a `unit`, below).
- **Tile-stream words of a previous type (`<tile bank>:FFE0`).** Found by an item job on map `$0F9`
  with the `ppu` channel: 86 VRAM bytes differed from frame 3,126, picture identical.
  `Sprite_StreamCharacterTiles` streamed actor 1 (tile bank `$DC`, tileBase `$4BC0`) from DC:FFE0,
  the last tile of `Gfx_CreditsTiles`. `Sprite_ParseFrame` makes a stream address tileBase +
  (word & `$3FF0`) * 2, at most tileBase + `$7FE0`, which cannot reach `$FFE0` from `$4BC0`; so the
  word was left in `tileStreamList` by the actor's previous type, tile `$3FF` of a pool at `$8000`,
  and streamed with the new bank. The banks `tileBank` can hold are D5-DA and DC
  (`Object_LoadTypeRecord`: `$D5` + bits 2-4 of record byte 1; no record uses DB; in the opening
  slot 6 copies slot 4's, which can be 0, below). D5-D8 and DA are fixed whole. D9:FFE0-FFFF is the
  trailing fill of its area, which a padded build fills with the moved ring menu data, and types
  `$0C` and `$11` (tileBase `$8000`) stream it as their tile `$3FF`; DC:FFE0 lies in the movable
  `fx/effect_data.s`. Fix: `align D9:FFE0-DA:0000 $10000` (the 32 bytes typed, so they are no
  longer free space) and the DC range above. The other bytes this job streamed (DC:F920-F9C0, the
  code of `fx/evil_gate.s`) are stale words too, read as tiles in the original as well; they are not
  pinned. It is not an "absent piece" marker: the `cmp #$FFE0` in `Object_DrawShadow` and
  `Object_FindFreeOrOffscreenSlot` compare screen coordinates (-32).
- **A `unit` split by the padded builds (tool bug).** Found with the `ppu` channel in
  `magic_forced.inp` on the pad build: 10 CGRAM bytes differed in frames 4,510-5,891, picture
  identical. `RingMenu_BuildPalettes` reads past `RingMenu_IconColours` for an empty ring entry
  (D2:E180-E1A9, original-bugs.md); `unit D2:C900-D2:E536` should have kept the table and those
  bytes together, but the pad build moved D2:C900-DAB0 by +$B0 and D2:DB80-E536 by -$20. The
  insertions respected the unit; the room for them did not: `plan_layout` (toolkit/snesdis/source/gen.py) took
  fill bytes from a run inside the unit (D2:DAB0-DB80). Fill runs that overlap a `unit` are now
  never shrunk (also in the alignment step). Of the 15 units this was the only one split, in the
  pad build and in the data-pad build of the previous tree; none is split in the current rotate,
  pad and data-pad builds (checked byte by byte through each shift map). The same fill selection
  in `tools/modbuild.py` (`--mod` growth) now skips fill runs inside a unit too. Shown with a
  temporary `unit C1:4C06-C1:5000` and the set-up animation scripts grown by 4 bytes: before the
  change `Lz_Decompress` stayed at C1:4C30 while `SetupBg_Blocks` moved by -4 (the unit split,
  the room taken from a fill run inside it); after it the whole unit moves by -4 and the room
  comes from the fill at C1:27CC. In bank D2 `--mod` has no room to take at all (its fill runs
  are followed by data, which `--mod` does not take from), so that unit cannot be split there.
  With the fix the pad build
  puts 6 insertions into D2 instead of 13 and moves the whole unit by one amount;
  `magic_forced.inp` is then identical in video, apu and `ppu` for 6,341 frames, and spc
  differs in 144 frames from 5,079 (kind 4 of "Differences that are not gaps", 16 more idle
  passes).
- **A fill run read as burst frames (bank DC, padded build only).** Found by a forced boss job
  (type `$66` on map `$077`, from frame 6,541) and the spell job at level 8 on map `$169` (from
  frame 3,192): OAM differed in runs of frames, and the picture with it.
  - Cause: `Fx_DrawBurstFrame` (C1:2D63) draws a target burst's frame from `Fx_BurstFrames`
    (DC:FB3D): 10 frames of 10 sprite words, read by `Fx_SetSpriteFromFrame` (C1:386F, `lda
    f:Fx_EffectData,x`), where a low byte `$FF` hides the sprite. `Fx_StepTargetBurst` draws only
    frames 0-9 (C1:2E33-2E37: `bmi` skips the start delay and the parked `$80`, `cmp #$0A / bcc`;
    a frame of 10 or more restarts the burst), so the bytes read are DC:FB3D-FC04 and nothing past
    them. The last 36 of those bytes, DC:FBE1-FC04 (words 2-9 of frame 8 and all of frame 9), are
    `$FF`: the burst's last two frames are hidden sprites by design, not a read past the table.
    The codec range `Fx_BurstData` ends at DC:FBE1, so those 36 bytes were emitted as a fill run
    (`.res 36, $FF`) that ends an object and that no recorded input reads, and the padded build's
    room rule (an unread fill run that ends an object) took 16 bytes out of it: DC:F927-FBE1 moved by +16 while `Fx_EffectData2`
    (DC:FC05) stays pinned, so frame 9 overlapped the start of `Fx_EffectData2`.
  - Proof: instruction traces of both ROMs. In the boss job at frame 6,539 the original's
    C1:3880 `LDA $DCF800,X` with X = `$03F5` reads DC:FBF5 = `$FFFF` (hidden); the padded ROM's
    C1:3956 with X = `$0405` reads DC:FC05 = `$FF00`, and a sprite is drawn. In the spell job the
    original reads up to DC:FC03 (inside the fill) where the padded ROM reads DC:FC0D-FC13.
  - Fix: `unit DC:FA8B-DC:FC05` (was `DC:FA8B-DC:FBE1`): the unit's fill run is never shrunk.
    `BANK_DC_3` then has no room left, so the padded build no longer pads it: 46 insertions in 7
    areas instead of 48 in 8, 258,412 bytes moved instead of 259,114; the data-only pad build
    plans 39 insertions instead of 40 (its insertion there was at DC:FC05, paid for by the same
    fill run, so its ROM does not change); the rotate build is unchanged (it never rotated
    `BANK_DC_3`). On the fixed padded ROM the boss job is identical in video, apu, spc, map,
    `ppu` and `spcio` for 7,000 frames; the spell job is identical in every channel up to frame
    14,764, then differs in `ppu` from 14,765 and video at 14,767, inside the original's own
    runaway (both ROMs end at frame 14,768, PC 00:FFFF; the level 8 crash of original-bugs.md),
    with apu, spc, map and `spcio` identical to the end. The spell job was run twice, with the
    same frames. The rotated ROM gives what it gave before: the boss job identical in every channel,
    the spell job 4 sound-snapshot frames from 4,952, then differences from 14,765 inside the
    runaway, which ends later there (frame 14,852).
  - The same shape elsewhere: every fill run that a padded, data-padded or `--mod` build can
    take as room (the trailing free space of an area, a run that ends its file or is followed by
    code, and a run that ends an object and is unread), 13 in all, was checked
    against what precedes it, against the CDL logs of every base-ROM run (the recorded inputs,
    the forced runs and the job runs) and against the code that reads the object before it. Only
    DC:FBE1 is read. Of the others, those that follow a table lie outside its reader's reach:
    C8:0080-00FF after `Map_ScrollPresets` (`Map_ApplyScrollPreset` indexes it with (map header
    byte 4 & `$1F`) * 4, at most C8:007F); C8:03E0-03FF after `SplitScreen_Tiles` (one DMA of
    `$60` bytes, C8:0380-03DF); CA:FF70-FFFF after `SetupFrames_CA` (frames are read by their
    own counts; no run reads past CA:FF6F); D2:839A-83FF after `Unused_OldRingEntries` (no
    reader); DB:F82E-F8FF after the packed `SetupGfx_Block11` (unpacked to a fixed size, read up
    to DB:F79D) and 144 bytes that nothing reads; DB:FFEF-FFFF after a raw byte run at
    DB:FF8A-FFEE (rising `$C0`-`$FF`) that has no static reference and no read in any run. The
    rest follow code (C1:27CC, C1:4B64, C1:4D44, C2:BEFD, D3:FFE0), and D2:DA80-DB80 lies in a
    unit.
- **The byte after a packed stream (bank DB, padded build only).** Found by a forced boss job
  (type `$62` on map `$198`, `bosses2_t62_m198_f7_s2`): `ppu` differed from frame 4,177 and video
  from 4,178 to the end (2,294 and 2,079 frames), apu, spc and spcio identical. VRAM
  `$7E84-7E87` / `$7EC4-7EC7` (a BG2 column) held the tilemap words `4412 0412 0768 0769` in the
  original and `B0B0` four times in the padded ROM.
  - Cause: `MaskHist_UnpackToRam` (C2:24F1) reads every literal with a 16-bit `lda
    [setupSrcPtr]` and stores it with a 16-bit `sta [setupDestPtr]`; the high byte is the next
    stream byte, overwritten by the following store except after the last one. Graphics entry 21
    (`SetupGfx_Entry21`, DB:44B2-5B9E, unpacked by `unpack_ram 21` to 7F:2000, size `$2000`)
    ends on a literal, so its last store, at 7F:3FFF, puts DB:5B9E, the first byte of the next
    stream (`SetupGfx_Entry14`), in 7F:4000: cell 0 of the layer map (the skip over 7F:4000-5FFF
    comes after that store). The padded build inserted 16 fill bytes at DB:5B9E, so 7F:4000 got
    `$FF` instead of `$02`, and `Map_BuildColumnLayer2` (C0:D1B5 `lda (buildCellPtr)`) built that
    column from metatile `$FF`.
  - Proof: instruction traces of both ROMs; the only differing input is the byte the last store
    of the unpack takes. Then the game's unpackers were run in a 65816 interpreter
    (`tools/formats/maps/cpu816.py`) for every graphics entry on the path the game uses for it
    (`unpack_ram`, `unpack_vram`, `unpack_vram_hi`, `unpack_lz_vram`, `unpack_lz_vram_hi` in the
    set-up scripts and the boss routines' direct calls) and for the set lists of
    `Setup_UnpackSetListToRam`, on the original, rotated and padded ROMs. Every stream reads
    exactly one byte past its end (the high byte of the last 16-bit read). That byte reaches the
    output only where the stream ends on a literal and goes to RAM: entry 21 (7F:4000), entry
    39 (`SetupGfx_Entry39`, DB:D989-DE3F, to 7F:7000: DB:DE3F, `$00`, in 7F:7800) and
    `SetupGfx_Block03` (DB:E617-E908, list position 1 of sets 7-9: DB:E908, `$00`, in 7F:7800,
    the first byte of sheet cell `$70`). Where the stream ends on a repeat the extra store is 0;
    the VRAM unpackers store 8 bits; the LZ entries read one byte past their blob (the token fetch
    before the end test) and do not use it, and their mask-and-history stage reads RAM. Only entry
    21 differed on the padded ROM; the other two were equal there only because DB ran out of room
    before DB:D989. Entry 17 (`DB:2B7A`, size `$2400`) would run through two more streams, but no
    script or routine unpacks it.
  - Fix: `unit DB:44B2-DB:5B9F`, `unit DB:D989-DB:DE40` and `unit DB:E617-DB:E909` (each stream
    and the byte after it). Cost: no insertion at DB:5B9E, DB:DE3F or DB:E908; in the current
    padded and data-padded builds DB's insertion that went to DB:5B9E goes to DB:C64A (still 14
    insertions in DB, 258,412 and 261,424 bytes moved); the rotated build is unchanged (it moves
    the whole file). With `--mod`, a size change of any of those six streams is refused.
  - The same shape elsewhere: every decoder whose input could run past its asset was run on
    every stream (the game routine in the interpreter where it is long: tile-layer pieces
    C0:CC72, tilesets C2:A069, world map rows; simulations of the same termination test where
    it is short: LZ, frame boxes, map frame lists, song upload), and the byte-code and text
    families were checked through their codecs' flow analysis. One more case is a real
    dependency: the song upload (`Sound_PlaySong`, C3:0230-028B) sends song 5 (C4:FDE4-C5:06B8)
    as one run over the bank boundary, plus one word past its length; the bulk data of bank C4 is
    `fixed` but that of C5 is not, so a build with room in C5 could insert at C5:0000. Fix: `unit
    C4:FDE4-C5:06BA` (no current build changes; song size changes are refused by the sound codec
    already). Runs that cross a range end into a `fixed` file need nothing: sample 18 (C3 into
    C4), world map row 357 (C6 into C7), tileset 27 (CB into CC), pieces `$0A2` and `$205` (CD
    into CE into CF). Runs that only an unused number reaches need nothing either: pieces `$2FF`
    (into the code at CF:FE00) and `$376` (into `Pal_Maps`), tileset 29 (no data: the
    stale bytes and the staff roll code), the frame lists of the headerless maps `$0F3` (into
    `Map_ObjectPointers`) and `$1FF` (to C8:FFFF: its end pointer is the `$FFFF` sentinel), and
    frame CA:BDE4 of the unused frames (its boxes run into `Setup_PaletteLists`). No map frame,
    event script (`op_41` draws a single piece; no script uses it) or sprite script names them,
    and no door or warp leads to those maps.
  - Map trigger lists need nothing. Two routines read them, one word per call and with no loop:
    `Trigger_SetupForMap` reads word 0 (C0:BEF0) when the header asks for an entry trigger, and
    `Field_UpdateMapChange` reads word (tile - `firstTriggerTile`) + 1 if there is an entry
    trigger (C0:B66F), with the tile number under a party member; the list has no length. The
    tile numbers that reach the read are the shared tiles `$BD`-`$BF` (as many as the header
    says) and the numbers `$C0 + k` that `Map_NumberTriggerTiles` gives the trigger tiles of each
    layer, counting from `$C0` again for layer 2. For each of the 394 maps with a header the cells
    of all its frames (every flag variant together, stamps included) were counted: at most 32
    trigger tiles on one layer, and no cell holds a number of `$C0` or more before the numbering.
    So the furthest word any map can read ends at C8:4F7D in `Map_Triggers` and at C8:8F99 in
    `Map_Triggers_Added`, inside the used part of each list area. 45 maps can read past their
    own list into the next map's list in the same range, as the original does. Even with any tile
    number up to `$FF` every read stays inside `Map_Triggers`; in `Map_Triggers_Added` only maps
    `$1BC`-`$1BE`, `$1C0`, `$1C1`, `$1E8`, `$1E9` and `$1EF` could read past C8:9000, and only with 48
    or more trigger tiles on a layer; they have at most 3. All of `data/maps.s` (C8:0800-E0B0,
    the pointer table, both list areas and `Map_Objects`) moves as one piece in the rotated,
    padded and data-padded builds, and the words up to tile `$FF` of every map (25,427), read
    through each ROM's own pointer table, are equal in the original and the three moved ROMs.
    The coverage logs agree: the furthest words read at C0:B66F and C0:BEF0 start at C8:4F74 in
    the first area and C8:8F94 in the second.
  - Result: on the fixed padded ROM (`3b16c2be...`) the job is identical in video, apu, spc,
    map, `ppu` and spcio (3,271 blocks) for 7,000 frames; the same harness on the old padded ROM
    reproduces the difference (video 2,079 frames from 4,178, `ppu` 2,294 from 4,177). The
    other two runs of the same fight (7,000 and 10,500 frames) are identical in every channel.
    The 114 jobs that differed on the old padded ROM give the same per-frame result on the
    fixed one, except this fight, which is now identical. A further 60 jobs that were
    identical before stay identical (47 of them boss fights whose code coverage reaches bank
    DB).

- **Four ranges read past their own name.** Rotation and padding never parted them, so nothing showed; `shuffle=1` does.
  - `World_LoadSpriteTiles` copies the 7 bytes of `World_SpriteDmaParams` (C1:F8DE-F8E4) through one base into the registers of DMA
    channel 7. They are typed as 2 bytes, a pointer and a word.
  - `World_LoadPalette` copies 15 rows of 15 colours, 450 bytes; `Pal_WorldAlt` (C6:4840) has 448. The last colour is
    the first word of `WorldMap_Sky2Columns` (C6:4A00).
  - `JabberHead_Return` and `JabberHead_PickSwayTarget` read `JabberHead_RestOffsetX` with index headIndex * 4: x of the second
    head is at C2:5A3D, inside the range named `JabberHead_RestOffsetY`.
  - `AttackAnim_Choose` (C1:E4C5) reads `AttackAnim_ByWeaponType` at weapon kind * 40 + choice. The table has 8 weapon types; a character
    with one of the type records `$F6`-`$F8` has kind 13 and reads D1:0688-06AF, inside `AttackAnim_ByMonsterType`.
  - Fix: `unit C1:F8DE-C1:F8E5`, `unit C6:4840-C6:5400`, `unit C2:5A39-C2:5A41`, and the unit from D1:05C0 now begins at D1:0480. The rotated,
    padded and data-padded ROM are the same with and without the lines.
  - Seen with each line taken out again (`world_dma_params`, `world_palette_tail`, `jabber_rest_offsets` and `attack_choice_kind_13` in
    `tools/emu/joblists/faults.tsv`), one at a time, on the shuffled ROM:

    | Fault | Job | What differs, apart from the recorded result |
    |---|---|---|
    | `world_dma_params` | `flight2_drum_s1_c960` | wrong sprite tiles on the world map: picture in 162 frames from 753 instead of 30 single ones |
    | `world_palette_tail` | `fly_auto_1F04_c1150` | one wrong colour of the sky, CGRAM from frame 1,113 |
    | `jabber_rest_offsets` | `bosses2_t5C_m08F_f1_s1_c570` | a head in the wrong place, picture in 299 frames from 160 |
    | `attack_choice_kind_13` | `bosses3b_t69_m145_f0_s3_c1230` | another attack animation: sound from frame 1,165, picture from 1,166 |

    The last one also changed `boss_greatviper_kill` (from 5,622) and `t2D_idle_c3240` (from 3,179). With the lines all of these give
    picture and sound like the original, less the recorded single frames.

### Jobs run on both ROMs

The recorded inputs execute under a third of the code. To compare code they do not reach, jobs
of `toolkit/snesdis/emu/jobs.py` (a door, an event, a spell cast, a weapon, a landing from the flight, or
a boss fight with poked state, each started from a save state) were run on the original and on
a moved ROM, with per-frame hashes of the video, the writes to the sound CPU, the sound chip
state, the map number, the picture memory (`ppu`: VRAM, CGRAM and OAM at each frame end) and a
log of the sound port reads (`spcio`) compared. A save state cannot be carried from one ROM to
the other (it holds return addresses and stored pointers), so each ROM got its own states, made
by the same steps from the same inputs. The field NMI trampoline that a job writes is taken from
the layout map of the shifted build (`jml $00:C0A8` in the original, `$00:C070` in the rotate).
The 892 jobs of the selection were picked from the existing job lists in the order in which
their coverage logs add code that the recorded inputs do not execute; 45 more were made later
for code that none of them executes ("Jobs aimed at code no comparison had executed", below),
20 more for code that those 45 still left unexecuted ("Jobs aimed at the code still not
executed"), and 75 more for code that all of these left ("Jobs aimed at the remaining code").
The 892 jobs are in `tools/emu/joblists/selection.jsonl` and their results on the rotated and the
padded ROM in `tools/emu/joblists/selection_rot.tsv` and `selection_pad.tsv` (on the data-padded
ROM in `selection_datapad.tsv`); [emulator-harness.md](emulator-harness.md#the-selection-892-jobs)
describes the list and gives the commands that make the states, run it on the original and a moved
ROM and compare the results with the recorded ones. The 141 later jobs are in
`tools/emu/joblists/unexecuted.jsonl` (results in `unexecuted_rot.tsv`, `unexecuted_pad.tsv` and
`unexecuted_datapad.tsv`);
[emulator-harness.md](emulator-harness.md#jobcmppy-a-job-list-on-the-original-and-a-moved-rom)
gives the same for them. With tracked tools and files only, from a fresh clone, all 892 ran on the
original, the rotated ROM (all 892 as recorded) and the padded ROM (779 identical, 113 differing,
the rows of `selection_pad.tsv`). All 141 later jobs ran with tracked tools on the same three
ROMs, from states rebuilt with `mkstate.py`, and gave every recorded row. The counts in this section
are those of the first runs; the jobs changed since, and the counts now, are under
[What the jobs did, checked](#what-the-jobs-did-checked).

**Earlier runs.** The first 103 jobs (242,100 frames on each ROM: 40 events, 32 doors, 13 forced
boss fights, 9 spell jobs, 5 landings and flights, 2 weapon jobs, a save over an existing file
and one mixed test job) ran on rotated builds before the fixes; two of them showed the gaps "A
null word typed as a pointer" and "Biased pointers in the type records" above. All 892 jobs
(about 1.88 million frames per ROM) then ran on the rotated ROM of f4f02b1 and 58 on padded
ROMs; these runs found the gaps "tile pages", "tile-stream words", "frame bank", "held frame" and
"unit split" above. Every result below comes from the final ROMs.

**The whole job list on the final ROMs.**
- Rotated ROM (SHA-1 `ba5fd971...`, the current rotate build): all 892 jobs, with every channel.
  207 of them had been run on this ROM before, when the differences of the earlier runs were
  checked; the other 685 (1,113,300 frames) were run on it afterwards. The rotate states were
  checked with the opening play run (`sword.inp`, 13,592 frames): video and apu identical, spc
  differing only in the timing frames of "Timing differences".
- Padded ROM of the tree before the gap "The byte after a packed stream": all 892 jobs, in two
  sets of 446 (911,000 and 973,600 frames defined; both ROMs end the runs of three jobs at the
  original's own crash). Its states were checked with the same opening run: identical in video,
  apu and spc in all 13,592 frames. This ROM differs from the current padded ROM only in bank DB,
  where one insertion moved from DB:5B9E to DB:C64A.
- Current padded ROM (SHA-1 `3b16c2be...`): all 892 jobs, with every channel: 779 identical, 113
  differing (`tools/emu/joblists/selection_pad.tsv`). The job that showed the gap
  (`bosses2_t62_m198_f7_s2`) is identical, run twice; every other job gives the same per-channel
  counts and first frames as on the padded ROM before it, `spcio` is identical in all 892 and no
  run length differs. Before that whole run, the 114 jobs that differed before and 60 identical
  ones (47 boss fights) had been run on it with the same results.

Each job that differed in the new rotate runs and in both padded sets was run a second time and
gave the same frames in every channel. Each kind that rests on picture memory was checked byte
by byte in dumps at the start of the differing stretches (each VRAM run located in each ROM's own
bytes, each CGRAM-only frame against the late HDMA signature below).

| Result (a job counts in every row whose kind it shows; kinds of "Differences that are not gaps") | Rotated ROM | Padded ROM |
|---|---|---|
| identical in every channel, `ppu` and `spcio` included | 654 | 778 |
| differ | 238 | 114 |
| sound snapshot (kind 1; `spcio` identical) | 83, and the spc frames of the three jobs below | 8 |
| tilesets read past bank DF (VRAM = each ROM's own C0:0000 bytes) | 68 | 51 (one ends in the original's crash) |
| late HDMA enable (kind 3: single CGRAM-only frames) | 43 | 39 |
| a write on the other side of the frame end (kind 5) | 28 | 0 |
| the window editor's colour triple (CGRAM colours `$1D`/`$1F` only) | 14 | 14 |
| Mode 7 split on the flight screens (kind 2) | 12, and door `$080` (below) | 0 |
| the pinned tile page's pointer bytes | 12 | 0 |
| a sound handshake one poll apart (kind 7) | 7, and boss `$78` map `$0F4` (below) | 0 |
| DC effect data or code streamed as sprite tiles, relocated bytes only | 3 | 2 |
| the guard box read | 2 | 0 |
| slot 6 streamed from `00:CB00` (code), in the credits | 1 | 0 |
| a colour-math write from main-line code landing on another dot (kind 6) | 1 (the monster job on map `$0FA`, below) | 4 (the same monster job and three boss `$78` jobs) |
| the original crashes too | 3 | 3 |
| the gap "The byte after a packed stream" | 0 | 1 (now identical) |

On the current padded ROM, 113 of the 114 jobs give the same per-frame result as before in
every channel, and the forced fight with boss type `$62` on map `$198` that showed the gap is
identical in every channel for 7,000 frames; the 60 identical jobs stay identical. No result is
left untraced. The four that were traced last:

- The monster job on map `$0FA` (six picture frames, 2,529 to 2,560, on both moved ROMs) and the
  boss `$78` map `$0F4` frames on the padded ROM are mid-frame writes from main-line code (kind 6).
  - `AnimScript_Cmd3Byte` (colour-math commands `$F2`-`$F7` of the animation scripts, called
    from `Effect_ExecScriptCommand` in the main loop) writes TS, CGADSUB and COLDATA (C1:D59F,
    D5A9, D5AF) during the display; in one frame `Screen_UpdateEffects` (C0:8B5E, called by
    `Field_RunFrame`) does. Neither is an interrupt handler.
  - The writes have the same values in the same order in both ROMs; the main line runs a few
    dots apart (in the monster job on the rotated ROM 7.5, 6.5, -3, 1, -4.5 and -3.5 at the main
    loop's exit from its wait for the NMI), so the writes land that many dots apart.
  - The differing pixels are exactly the non-black pixels of that line between the two COLDATA
    write dots; `ppu` is identical in those frames.
  - In the monster job on the rotated ROM the main line is apart from frame 2,493 on, where the carry pair of
    `Actor_BuildWeaponPieces` (C0:F249) runs in one ROM only: its frame header pointer is D3:88FF
    in the original and D3:9EDF in the rotated ROM, and only the original wraps. The job's 21
    spc frames, from 2,495 on, are kind 1 (the SPC cycle count differs in each). Where the
    offset of the padded ROM's boss job comes from was not traced.
- The ten picture frames behind door `$080` are the Mode 7 split on the flight screen (the door
  leads through map `$0F8` to map `$0FF`).
  - The IRQ handler's `sta BGMODE` (C0:8A69) lands 1-3 dots apart, or about 45 when the line's
    HDMA comes first; pixel 254 or 255 of the line below the split differs. In every differing
    frame the offset at the IRQ entry equals the difference in write dots; `ppu` and `spcio` are
    identical, and the 130 spc frames are kind 1 (the SPC cycle count differs in each).
  - On that screen two indexed reads cross a page in one ROM only: `lda (spriteBlockPtr),y` at
    C0:9C65 reads `WorldMap_FlammiePart4TurnLeft` across `$A1FF`/`$A200` in the original, and
    `lda ($0E),y` at C0:9679 reads the last row of `WorldMap_ShadowWidthTables` across
    `$97FF`/`$9800` in the rotated ROM ("Timing differences").
- The sound port reads of boss `$78` map `$0F4` on the rotated ROM, which part from frame 221 on,
  are the same 3,208,636 reads in both ROMs, with the same values in the same order; only two run
  lengths of port 0 reading `$00` differ (46 against 47 in frame 220, 26 against 25 in frame 221).
  - `Sound_SendCommand` (C3:05B7) writes the command 22 master clocks later in the rotated ROM,
    because the NMI hit the main loop's wait one instruction apart.
  - One poll of the driver (port 0 at SPC `$0CB1`) falls between the command's two writes to
    port 0, so the driver sees the command one poll later; the rotated ROM's echo wait
    (C3:05D2) then loops 10 more times.
  - The 3,263 port writes are identical in port, value, order and frame; the 12 spc frames are
    kind 1.

The late HDMA kind (kind 3) was checked in the job runs by dumps: single frames, CGRAM only,
VRAM and OAM equal, CGRAM equal again in the frames before and after. In eight short jobs on the
rotated ROM (boss `$5C` in a second state, `$61`, `$5E` map `$16C`, `$78`, `$6B`, `$72`, the
monster job on map `$193` and the spell job at level 8, each run twice on each ROM with a log of
every write to `HDMAEN` and its scanline) it was checked in full, for every differing frame:
`HDMAEN` is written in that frame on scanline 0 to 3 (by `Field_Nmi`, at the same scanline in
both ROMs), and in no frame with equal video is it written late; at the dumped frame only 4 to 7
colours differ; each differing colour is, in each ROM, either its normal colour (the frames
before and after) or a word of that ROM's own 7E:0000-00FF, or the same stray value as the other
ROM at another colour number; and the direct-page bytes that differ are only declared pointer
cells (`eventReturnPtr` 7E:00D6, and 7E:000D, 0010-0011 or 00D1-00D2). Two colours do not fit
the word check: colour `$30` in boss `$5C` (`$31C0`) and in the monster job (`$37E6`) holds in
the original a value that is not in page 0 at the frame end; the channel writes page 0 during
the frame, so those bytes changed before the frame ended. In one padded job (boss type `$7C`,
frame 2,751) a write log shows `HDMAEN` written at scanline 1 dot 206 in both ROMs and the
per-line CGRAM writes differing in 2 bytes only, from 7E:0010, which holds `$8D2C` in the
original and `$8D4C` in the padded ROM (an address that moved by `$20`). In event `$423` the two
ROMs run with no offset at all and `STA HDMAEN` falls at the same master clock in both: the
lateness is the original's own.

A job that forces the chest chance of the monsters on map `$023` was made to spawn type `$EA`; no
monster died in 4,000 frames. The chest jobs of the last set below spawn chests (type `$EA`)
from defeated monsters and open them; on both moved ROMs they are identical or differ only in
frames of the timing kinds 1, 3 and 7, so the chest record is read correctly there.

**Jobs aimed at code no comparison had executed.** 45 further jobs (185,600 frames per ROM) force
states that neither the recorded inputs nor the 892 jobs reach. They were picked from about 160
candidates, each run on the original ROM first, in the order in which they add code bytes that
no compared run had executed. What they force:

- Flammie's automatic flight (event opcode `$1F`, sub-operations 3 and 4), and free flight alone
  and with two characters;
- random input on a second pad (`pad2_1`, `pad2_3`; in their first runs nothing was plugged into
  port 2, so that input never reached the game; now a pad is);
- the ring menu's settings screens, with inputs that cancel and revert;
- boss fights poked into particular states: Doom's Wall and Wall Face with their eyes killed,
  the Mana Beast's death and the staff roll after it, Mech Rider with buffs, Great Viper killed,
  Aegagropilon, and boss types `$72` and `$6E`;
- the forge (event opcode `$0F`) with gold and at the highest level, buying with gold, selling
  with a full inventory and selling;
- monsters on seven maps, three of them with a monster status set late in the run;
- level-ups and weapon and magic skill levels, at and below their caps, Lunar Magic and the Mana
  Sword;
- items used on characters with status ailments and on a dead party member, and a chest;
- the two RAM states of [dead-code.md](dead-code.md#runs-only-with-hardware-or-state-outside-normal-play)
  (event flag `$F5`, the marker-tile count at `$27`);
- event opcodes that no script uses (`$33`, `$3A`, `$3B`, `$3C`, `$41`, `$43`, `$48`), injected
  into a script.

They ran on the original, the rotated ROM (`ba5fd971...`) and the current padded ROM
(`3b16c2be...`). The padded ROM's save states were made again on it by the same steps; its
opening run (`sword.inp`) is identical to the original's in video, apu, sound chip and work RAM.
Each job that differed on either ROM (24 jobs, 117,900 frames) was run a second time on all
three ROMs and gave the same frames in every channel.

| Result (a job counts in every row whose kind it shows) | Rotated ROM | Padded ROM |
|---|---|---|
| identical in every channel, `ppu` and `spcio` included | 21 | 38 |
| differ | 24 | 7 |
| a write on the other side of the frame end (kind 5) | 10 | 0 |
| sound snapshot (kind 1; `spcio` identical) | 5, and the spc frames of the jobs in other rows | 1 |
| late HDMA enable (kind 3: single CGRAM-only frames) | 3 | 3 |
| tilesets read past bank DF (VRAM = each ROM's own C0:0000 bytes) | 2 | 2 |
| Mode 7 split on the flight screens (kind 2) | 2 | 0 |
| a sound handshake one poll apart (kind 7) | 2 | 0 |
| a pointer used as a count (kind 4) | 1 | 0 |
| the window editor's colour triple (CGRAM colours `$1D`/`$1F` only) | 0 | 1 |
| slot 6 streamed from `00:CB00` (code), in the credits | 1 | 0 |
| the guard box read | 1 | 0 |
| event opcode `$41` with piece 0 (below) | 1 | 0 |

No new relocation gap was found. The checks behind the rows: the tileset jobs (Great Viper on
map `$145`, the monster job on map `$045`) hold each ROM's own C0:0000 bytes in the differing VRAM
over the whole run; in the staff roll after the Mana Beast every differing 32-byte block of VRAM
equals each ROM's own C0:CB00 bytes at the same offset; five of the kind 5 jobs were dumped
around the differing frames, and in each the moved ROM's frame holds the bytes the original
reaches one frame later; in the flight jobs exactly one pixel (x 254 or 255) of the row below
the split differs, `ppu` is identical, and the IRQ handler's `sta BGMODE` lands at another dot.
The settings job on the padded ROM differs only in the window editor's two colours, which equal
each ROM's own bytes past `Pal_WindowColourSets`. Three results were traced to an instruction:

- **The settings job: a pointer used as a count again.** In a trace of frames 895-928 of both
  ROMs the first and only difference in control flow is the loop of `MagicLevels_ShowDetail`
  (C7:64CC-650C, rotated C7:63EC-642C): Y holds `$0001` in the original and `$49F5` in the
  rotated ROM, the count left there by the text routine being an address. The rotated ROM's
  dump at frame 927 equals the original's at frame 926 (448 of 448 bytes); everything after that
  is the menu inputs landing in other frames. This is kind 4 of "Differences that are not gaps".
- **Boss type `$72` on map `$0ED`: the guard box read again.** In a trace of frames 8,398-8,414
  the first difference is `SetupObj_TestGuardBox`'s `and $005A,y` (C2:063C, rotated C2:013B)
  reading 7E:185A: `$01` in the original, `$00` in the rotated ROM. The fight goes another way
  from there (spc from frame 8,411, video from 8,414, apu from 8,545). The padded ROM does not
  part. This is the known way described under "Differences that are not gaps".
- **Event opcode `$41` with piece 0.** The job injects `41 00 00 00 00`: `Event_OpDrawMapPiece`
  draws piece 0, then `Map_RefreshLayersFar` runs. Map pieces are numbered from 1; the address the
  code forms for piece 0 is the third bank-limit word, CD:0004 = `$0300`
  ([formats/maps.md](formats/maps.md)), so the decoder reads the piece pointer table itself, from
  CD:0300 on, as tile data. The first difference (about frame 20) is `Map_DecodePieceTokens`'s
  `lda [$1D],y` (C0:CD2D, rotated C0:CCF5) reading CD:063E: `$F9` in the original, `$9E` in the
  rotated ROM. CD:063E is entry 29 of the pointer table of the bank CC pieces
  (`ptrfield CD:0604 ptr16 bank=CC count=256`): `$1DF9` in the original, `$1B9E` in the rotated
  ROM, which is where the shift map moves CC:1DF9; CD:0300-0603 is identical in the two ROMs. The
  moved ROM reads the moved pointers, which rightly follow their targets, as tiles. It is a state
  no script produces (opcode `$41` occurs in no event script, and 0 is outside the piece range),
  and the moved ROM shows the original's own behaviour with other bytes. The padded ROM is
  identical on this job.

The five kind 5 results that this set first classified by the frame pattern alone (the status
job on flag `$0008`, Lunar Magic, the two skill-cap jobs at frames 72-74, boss type `$6E`) were
dumped later: in each, every differing byte of the moved ROM's frame equals the original's one
frame later (boss type `$6E`: one frame earlier), and the frame after is equal; their spc frames
are kind 1. The kind 7 frames of the two flight jobs were checked by the program counter at each
frame end: every differing frame ends inside the upload poll loop of `Sound_PlaySong` (C3:049D-04BB
in the original, the same loop at C3:047D-049C in the rotated ROM), the write counts differ by
exactly 1 there and are equal the frame after.

Not checked in this set:
- The spc frames of the flight screens were not traced to an origin.
- The late HDMA frames were classified by the signature: one CGRAM-only frame, equal before and
  after, in which both ROMs overwrite about 80 colours and differ in where one word lands.
- No map frame record was scanned for a piece number 0.

**Jobs aimed at the code still not executed.** 20 further jobs (143,400 frames per ROM) were made
for code that the 45 left unexecuted, each after reading the condition that runs it. What they
force:

- the roaming Mana Fortress on the world map: hooks keep its position near Flammie after the
  automatic flight, so the perspective view draws it (`roamv_sv`, `roamv_n`, `roam_drift`);
- spells cast on all targets from the ring menu, at levels 2 and 8 (`cast_lv2_all5`,
  `cast_lv8_all10`);
- a second pad (`port2_pad`: a character taken and driven from controller 2) and a multitap in
  port 2 (`port2_multitap`: `Joypad_DetectMultitap`, `Joypad_ReadMultitap` and
  `Joypad_ReadMultitapPort2`);
- monster type `$2D` and its group spell (AI opcode `$EA`, `Ai_OpCastSpellOnGroup`): an armed
  chest with trap kind 7 turns into type `$2D` (`t2D_idle`, `t2D_blind`, `chest2D_5`);
- chests and their traps, opened through the game's own chest event (event `$001`) with the trap
  kind and the opener's agility poked so the trap arms: trap kinds 1, 3, 4, 5 and 8 (`trap_k*`; for
  kind 8 the chest script ends without a trap), and an opening with a full inventory (`chestopen_k7`,
  through the event's system opcode alone);
- walking onto map triggers: the leader is placed next to a trigger tile once the door transition
  has ended and walks onto it. On map `$010` the tile is an ordinary door (`trig_m010_door`, door
  `$003` to map `$083`); map `$14F` has an empty trigger list and shared trigger tiles, so its
  tile `$BF` reads the third word of map `$150`'s list, door `$252`, and the party goes to map
  `$112` (`trig_m14F_nextlist`). This is the reading past a map's own list described under the
  trigger lists above, run in play;
- the forced fight with boss type `$62` on map `$198` (`boss_t62`), the fight that showed the gap
  "The byte after a packed stream", now run on the current padded ROM.

They ran on the original, the rotated ROM (`ba5fd971...`) and the current padded ROM
(`3b16c2be...`), from the same states as the 45. Each job that differed was run a second time on
all three ROMs and gave the same frames in every channel and the same port read log.

| Result (a job counts in every row whose kind it shows) | Rotated ROM | Padded ROM |
|---|---|---|
| identical in every channel, `ppu` and `spcio` included | 8 | 17 |
| differ | 12 | 3 |
| sound snapshot (kind 1; `spcio` identical) | 5, and the spc frames of the jobs in other rows | 1 (`boss_t62`, one frame), and the spc frames of `cast_lv2_all5` |
| a write on the other side of the frame end (kind 5) | 3 | 0 |
| a sound handshake one poll apart (kind 7) | 4 | 0 |
| Mode 7 split on the flight screens (kind 2) | 2 | 0 |
| late HDMA enable (kind 3: single CGRAM-only frames) | 1 | 1 |
| a colour-math write from main-line code landing on another dot (kind 6) | 0 | 1 |
| the main line one frame behind after a missed vertical-blank poll (below) | 1 | 0 |

No new relocation gap was found. The checks behind the rows:

- Both trigger walks are identical on all three ROMs. The multitap and second-pad jobs are
  identical on the padded ROM and differ on the rotated ROM only in kind 1 spc frames. The fight
  with boss type `$62` on the padded ROM is identical for 7,000 frames apart from one spc frame
  of kind 1.
- Kind 5: dumps of frames 70-74 of the two spell jobs (the rotated ROM's frame 72 equals the
  original's 73 in all 12 differing bytes, its 73 the original's 74 in all 62, equal from 74) and
  of frame 1,896 of `roamv_sv` (one VRAM byte, the original's value one frame later).
- Kind 3: `t2D_blind`, frames 6,938 and 6,948, on both moved ROMs: CGRAM only, in a frame where
  both ROMs overwrite about 87 colours; the differing colours come from the event pointer at
  7E:00D2 and the saved display state at 7E:05F5-05F7.
- Kind 2: in the two roaming-fortress jobs one or two pixels (x 254 or 255) of the row below the
  split differ, `ppu` is identical, and `sta BGMODE` lands on line 86 at master clock 1,114 of the
  line in the original and 1,106 in the rotated ROM.
- Kind 6 (`cast_lv2_all5` on the padded ROM, frames 8,469 and 8,479): `AnimScript_Cmd3Byte`'s
  writes of TS, CGADSUB and COLDATA land 4 dots earlier on line 46, with the same values in the
  same order; 5 pixels of the rows below differ and `ppu` is identical. The mechanism is the one
  of the monster job on map `$0FA`, here in a spell job.
- Kind 7, the frame-end form: the three roaming-fortress jobs differ in apu in frames 1,089-1,106,
  the song upload at the start of the flight, checked by the frame-end program counter as above.
- Kind 7, the one-poll form (`trap_k3_7714`): a log of every sound CPU port read and every write
  to `$2140-$2143` over frames 6,760-6,780 shows the main CPU's write of command `$02` to port 0 in
  frame 6,770 landing one sound driver poll earlier in the rotated ROM, so the driver sees it one
  read sooner. The values and their order are the same, the read counts are equal again from read
  3,356,030 and at the end of the job (3,467,209 in both); apu is identical in every frame and the
  sound CPU's RAM and DSP registers are equal from frame 6,780. The running hash of the read log
  stays different because the reads parted once.
- The missed vertical-blank poll (`roam_drift` on the rotated ROM): the two ROMs run to the dot
  until about frame 405; from there `lda ($00),y` in `WorldMap_PutSpriteBlock` (C0:9C65, rotated
  C0:9C2D) reads the same value from a table that moved with the code, across a page in the
  original only (`$A0EF` + `$11`), and such page-crossing cycles add up while Flammie flies (the
  mechanism of "Timing differences"). By frame 2,036 the original leaves `Globe_Show` at dot 271
  of line 261, the rotated ROM at dot 333; `Globe_Run` then polls RDNMI (C0:A735): the original
  still sees the vertical-blank flag and enables the NMI in that frame, the rotated ROM arrives
  at line 0 dot 3, after the flag was cleared, and waits a whole frame. From frame 2,037 on the
  rotated ROM is one game frame behind (`frameCounter` 146 against 145), the job's random input
  lands in other game frames, and the run goes another way (`ppu` from 2,037, apu in frame 6,016,
  `spcio` from 6,019; the picture frames from 419 are the Mode 7 split above). The bytes read are the right relocated bytes; the later differences were not
  traced one by one.

The forced states of these jobs are not states play produces as they are: the roaming fortress
is held in place by writes every frame, the trap jobs poke the trap kind and the opener's agility,
the chests are opened by starting the chest event from a hook, the opening with a full inventory
runs the event's system opcode without the rest of the event, and the leader is put next to a
trigger by a position write before the last step. Type `$2D` and the traps themselves occur in
play (dead-code.md, "AI opcodes no script uses"); the code they ran is the game's own.

**Jobs aimed at the remaining code.** 75 further jobs (288,200 frames per ROM) were made for code
that every run above left unexecuted, each after reading the condition that runs it. What they
force:

- spells cast from the ring menu on targets with poked state: Dispel Magic at levels 2 and 5 and
  on a monster under Wall, Magic Absorb on a target with absorb flag bit 6, the Moon element
  against absorb flag bit 5, the fireball on one and on two targets, Lunar Magic (60 casts, and
  with the random generator held at zero), Mana Magic with both of its timers set, Analyzer on a
  monster held at the chest type, and a spell on a monster that carries the orb flag;
- chests opened through the game's chest event: the Doom trap (trap kind 6), survived and, with the
  random generator held at zero, fatal; the drop records of four monster types, with and without
  the generator held; the weapon orb drop from a safely opened chest, with the orb count below and
  at its limit; and a monster of level 48 that leaves a chest;
- the AI: script positions set to instructions that occur once each in the scripts of four types,
  AI-controlled characters charging, and the group spell of type `$2D` with a monster as target (it
  is refused; the cast itself is in `ai_group_monsters_slot4`, added later);
- event opcodes injected into a script: the re-equip operation (`1F 08`), the soft reset
  (`1F 07`), and party removals and additions in an order that leaves the first character out;
  and a shop sale with the gold just below its cap;
- controllers: the button configuration held at five values while every button is pressed, a
  third controller through a multitap in port 2 (`port2: multitap`), and the third controller's
  mask without one;
- menus and screen effects: Select inside the window and controller editors before the changed
  configuration remaps the buttons (`settings_select_revert.inp`), the status screen of the three
  characters with status flags set (`status_flags.inp`), and the mosaic bit of the screen effects;
- boss fights with the think timer held and the party placed by hooks: Mech Rider in its three
  forms, left and right of the boss, with buffs, Wall and low hp; Mantis Ant and Metal Mantis
  (boss type `$63`) with the party 110-120 pixels away; Hexas with the party in a ring around it
  (637 hooks), with its mode held at `$8004`, and with its projectiles aimed at all three
  characters (649 hooks); and a javelin throw in a fight;
- the world map: flying into the roaming Mana Fortress, the whole chain to the map change and the
  shift of the party (`roam_contact`), and parts of it from other sides and distances; the
  picture scene of layer 3 entered on two maps and written directly;
- map `$1F0` (door `$0CB`), whose header selects an empty tile animation set: 900 and 6,000
  frames, and with the mode bytes of the record slots held at 13 and 14.

They ran on the original, the rotated ROM (`ba5fd971...`) and the current padded ROM
(`3b16c2be...`), from the same states as the 45 and the 20. Each of the 42 jobs that differed was
run a second time on all three ROMs and gave the same counts and first frames in every channel.

| Result (a job counts in every row whose kind it shows) | Rotated ROM | Padded ROM |
|---|---|---|
| identical in every channel, `ppu` and `spcio` included | 33 | 64 |
| differ | 42 | 11 |
| a write on the other side of the frame end (kind 5) | 26 | 0 |
| sound snapshot (kind 1; `spcio` identical) | 4, and the spc frames of the jobs in other rows | 3 |
| Mode 7 split on the flight screens (kind 2) | 4 | 0 |
| a sound handshake one poll apart (kind 7) | 4 | 0 |
| the window editor's colour triple (CGRAM colours `$1D`/`$1F` only) | 4 | 4 |
| late HDMA enable (kind 3: single CGRAM-only frames) | 2 | 2 |
| tilesets read past bank DF (VRAM = each ROM's own C0:0000 bytes) | 2 | 2 |
| a pointer used as a count (kind 4) | 1 | 0 |
| a colour-math write from main-line code landing on another dot (kind 6) | 1 | 1 |
| the forced-blank write landing on another dot (kind 6, INIDISP) | 1 | 0 |
| the build loop of an empty animation set reading bank C8 (map `$1F0`, below) | 1 | 0 |

No new relocation gap was found. The checks behind the rows:

- Kind 5: 23 of the jobs start with the warp to map `$0D3` and differ on the rotated ROM in the
  `ppu` frames 72-73. In the dump of one of them (frames 71-75) the rotated ROM's frame 72 equals
  the original's 73 in all 12 differing VRAM bytes and its 73 the original's 74 in all 62, and the
  frames are equal from 74. The layer-3 scene jobs differ in one VRAM byte at frame 94 (the
  original's 94 is the rotated ROM's 95), and the roaming-fortress contact job in 9 bytes at frames
  1,434 and 2,505, each time the other ROM's value one frame later or earlier.
- Kind 1: in every frame in which only the sound chip state differs, the SPC cycle count at the
  snapshot differs and `spcio` is identical.
- Kind 3: the Metal Mantis job (frames 1,446 and 2,469) and the second layer-3 scene job (9 single
  frames from 1,346), on both moved ROMs: CGRAM only, in frames where 68 to 100 colours are
  rewritten and restored in the next frame; VRAM and OAM equal.
- The window editor's colour triple: the button configuration job, two chest jobs whose random
  input opens the window editor, and the Select job, on both moved ROMs: CGRAM differs only in
  bytes `$3A-$3B` and `$3E-$3F`, which equal 7E:A1AE / 7E:A1B2, each ROM's own bytes past
  `Pal_WindowColourSets`.
- Tilesets read past bank DF, **map `$154`**: the two Mech Rider jobs on that map differ in `ppu`
  from frame 64 to the end on both moved ROMs. VRAM `$1D40-$27FF` (`$AC0` bytes, run `CC:E40E` of
  list 3) holds each ROM's own C0:0000-0ABF: 2,659 bytes differ on the rotated ROM and 2 on the
  padded ROM, exactly the bytes in which that range of each ROM differs from the original's. The
  forced boss state has no part in it; it is the map's own tileset.
- Kind 2: in the four flight jobs one or two pixels (x 254-255) of the row below the split differ,
  `ppu` is identical, and `sta BGMODE` (C0:8A6C, rotated C0:8A34) lands at master clock 1,114
  against 1,106 of line 86 in frame 457; probed in 7 frames.
- Kind 7, the frame-end form: the four flight jobs differ in apu in frames 1,089 and 1,094, the song
  upload, with write counts 230 / 229 and 2,021 / 2,020 that are equal the frame after.

Five results have their own trace:

- **The Select job: a pointer used as a count again.** In a trace of frames 915-928 of both ROMs
  the only difference in control flow is the loop of `MagicLevels_ShowDetail` (C7:64CC-650C,
  rotated C7:63EC-642C), with Y = `$0001` in the original and `$49F5` in the rotated ROM; the
  rotated ROM's frame 927 equals the original's 926 (448 of 448 bytes). The apu writes then lie in
  other frames (1,075-1,468) with the same count at the end, and the menu inputs land in other
  frames. This is kind 4, as in the settings job of the 45.
- **The forced blank a few dots apart.** In the roaming-fortress contact job video frame 2,597
  differs on the rotated ROM in 3 pixels (x 229-231 of row 23). `Screen_ForceBlank` (C0:87CB,
  rotated C0:8793) writes `$8F` to INIDISP on line 17 at master clock 998 in the original and
  1,012 in the rotated ROM; the value and every other write of the frame are the same, and `ppu`
  is identical. It is the mechanism of kind 6 on another register; no ROM byte is read
  differently.
- **The colour-math write.** In the Mana Sword job video frame 3,025 differs on both moved ROMs
  in 6 pixels (x 0-5 of row 172): `AnimScript_Cmd3Byte` writes TS, CGADSUB and COLDATA on line
  166 at master clocks 72, 166 and 228 in the original and 110, 204 and 266 in the rotated ROM, with
  the same values; VRAM, CGRAM and OAM are equal (kind 6).
- **The sound handshake one poll apart.** In the roaming-fortress contact job `spcio` differs on
  the rotated ROM from frame 2,627. A log of the port reads and writes of frames 2,620-2,640 shows
  the main CPU writing the same 1,583 (port, value) pairs in the same order; the sound CPU reads
  port 0 = `$03` once more in the rotated ROM before it sees `$04` (5,999 reads against 5,998), and
  with that read removed the two read sequences are identical. The sound state then stays one
  poll apart for the remaining 866 frames, with apu identical (kind 7).
- **Map `$1F0`.** The job of 6,000 frames runs the build loop of the empty animation set over bank
  C8, whose bytes the rotate build rearranges: the original and the padded ROM crash at frame
  1,541, the rotated ROM is still in the loop at frame 6,000 ("Original stray reads that a moved
  ROM reproduces with other bytes" below, and
  [original-bugs.md](original-bugs.md#tileanim2_setup-runs-its-build-loop-65536-times-for-an-empty-set-c1b1c8)).

The forced states: play produces the low Dispel Magic level and a monster under Wall, one or two
fireball targets, Lunar Magic's results 0 and 4 (one draw in eight each; the generator held at
zero is forced), the Doom trap and the drop records (real types), the orb drop from a safely
opened chest, chests from monsters of high level, gold above the cap from a sale, the AI
instructions of the types' own scripts, AI-controlled characters charging, the soft reset, Select
in the editors, status flags on the status screen, a third controller with a multitap, Mech
Rider's choices by the party's side, the mantises' far attacks, Hexas modes 1 and 3, the javelin
throw and the flight into the roaming fortress (the hooks only shorten the wait). Play cannot
produce: the party without its first character (no `party_remove` in the event scripts names
it), the third controller's mask without a multitap, and map `$1F0`: no door trigger and no
event warp leads to maps `$1F0-$1FF` (door `$0CB`, the only door to them, is in none of the 845
door triggers and none of the 182 warp operands of the event scripts). Not established: Analyzer
on a chest, the absorb flags 5 and 6 on a target, both Mana Magic timers set at once, type `$2D`
targeting a monster, the re-equip operation (no census of event opcode `1F` sub-operations 8-11),
single-bit button configurations (the settings screen writes that byte), the mosaic bit, buffs and
Wall on Mech Rider, Hexas mode `$8004`, and projectiles aimed at all three characters.

Not checked one by one in this set (classified by the frames and channels of the dumped job):
- the kind 5 frames of 22 of the 23 warp jobs to map `$0D3` and of the directly written layer-3
  scene job;
- 8 of the 9 kind 3 frames of the second layer-3 scene job;
- the kind 2 frames of the flight jobs other than the seven probed;
- roaming-fortress contact video frame 2,721 (in the stretch where the sound state is one poll
  apart; `ppu` identical);
- which write destroys the stack page in the original's crash on map `$1F0` (frame 1,532).

### The data-padded ROM

All 892 jobs of the selection and the 141 later jobs ran on the data-padded ROM, and every job
met its requirement. 760 and 119 are identical in every channel; 132 and 22 differ
(`tools/emu/joblists/selection_datapad.tsv`, `unexecuted_datapad.tsv`). All differences are of known
kinds; no relocation gap was found. 109 of the 154 differing jobs have the padded ROM's row.

A job counts in every row whose kind it shows (kinds of "Differences that are not gaps").

| Kind | Selection | Later list | All |
|---|---|---|---|
| carry pair on a moved pointer (cause; below) | 36 | 5 | 41 |
| whole-frame lag | 5 | 3 | 8 |
| sound snapshot (kind 1) | 40 | 11 | 51 |
| BGMODE/TM split of the display IRQ (kind 2) | 6 | 1 | 7 |
| write on the other side of the frame end (kind 5) | 5 | 0 | 5 |
| colour-math write from the main line (kind 6) | 22 | 6 | 28 |
| sound handshake one poll apart (kind 7) | 28 | 5 | 33 |
| window colour triple, CGRAM `$1D`/`$1F` | 14 | 5 | 19 |
| tileset past DF: each ROM's own C0:0080/C0:0100 bytes in 2 VRAM bytes | 51 | 4 | 55 |
| late HDMA (kind 3) | 24 | 1 | 25 |
| DC:F980 (code) streamed as sprite tiles, 3 VRAM bytes | 2 | 0 | 2 |
| the original's crash | 3 | 1 | 4 |

**The carry pair.** This layout moves `SetupBg_Blocks` (C1:4D80 to C1:4D50, not moved in the padded
ROM). `SetupObj_DrawBgBlock` (C2:1CCF) steps its read pointer `bgBlockDataPtr` with
`inc / bne / inc`, the low byte wraps at another read of the same block (C1:5E2F, read at C1:5DFF,
for the blocks of maps `$0A6` and `$197`), and the main line is 32 or 54 master clocks apart from
there. In 39 jobs this is the first difference in an instruction trace; in the two boss `$78` jobs
it is the carry pair of `Actor_BuildWeaponPieces` (C0:F249; D3:88FF in the original, D3:891F here).

**The whole-frame lag.** In eight of these jobs the offset later puts the main loop's
`TSB nmiRequest` (C0:B077) on the other side of the NMI, and one ROM runs a game frame one video
frame later. The recorded input then falls into other game frames and the fight goes another way
(`bosses2_t58_m0A6_f15_s2` from frame 390, 5,293 picture frames). With the input given by game
frame, all eight hold the original's work RAM state to the end of the job, moved pointers aside.

Classified by the pattern of the differing channels, not traced to an instruction: the kind 1 and
kind 7 frames of 36 of the carry-pair jobs, and the picture frames beyond the first 14 of a job.
The 24 VRAM bytes in `bosses3_t7D_m0E2_f0_s3`, three frames before the original's own crash, are work RAM copied
there ("Rotation by whole pages", traced on that ROM). Not traced to a source: 9 bytes in `spells3_L8_m169_s1` at the
same place (the padded ROM differs in the same frames), and why
the late HDMA frames of 15 jobs are absent on this ROM.

### Rotation by whole pages

`--shift rotate=256` turns the areas like `rotate`, but every piece moves by a multiple of 256, so the low byte of
every address stays what it was. A pointer then carries into its high byte in the same places, the code takes the
same cycles, and most of the timing kinds (1, 2, 5, 6, 7 above) do not occur. The ROM is
`52f168063470b3b7f7cfbe51506a3fda1cca861f`, 749,855 bytes moved, static check OK.

The sample and the milestone list were played on it (`cut_r256.tsv`, `selection_r256.tsv` and `unexecuted_r256.tsv` hold the
rows; `python tools/emu/movedcheck.py DIR --layout r256=rotate=256 --list tools/emu/joblists/milestone.txt`): 99 of 114
and 241 of 286 jobs are identical in every channel, against 77 and 174 on the plain rotation. Every job met its
requirement. All 60 differences were traced, and **none is a relocation gap**. Counted for the milestone list
(three jobs show two kinds; the 15 of the sample are of the same rows):

| Kind | Jobs | Proof |
|---|---:|---|
| tileset past DF | 22 | the DMA log of both ROMs names the same source, and each differing VRAM byte is that ROM's own byte there, in E0:0001-0ABF |
| pointer bytes on tile page `$3F` (DC:FE7B, FE7F) | 5 | the same; in two states of boss `$65` also DC:F98F and F995 |
| slot 6 from `00:CB00` | 3 | the same |
| window colour triple (CGRAM `$3A`-`$3B`, `$3E`-`$3F`) | 3 | each ROM's own bytes past `Pal_WindowColourSets` at the index the code had |
| late HDMA (kind 3) | 9 | `HDMAEN` is written inside the picture at the same master clock in both; the colour port writes that differ are the high bytes of addresses at 7E:0011, 00D2, 00D7 and 05F3 |
| empty tile animation set, map `$1F0` | 3 | the first branch that goes another way tests the word `TileAnim2_Setup` read at C8:0802; the bytes it reads before C8:0800 are the same in both ROMs |
| address in work RAM copied to VRAM (`bosses3_t7D_m0E2_f0_s3`) | 1 | below |
| event opcode `$41` with piece 0 | 1 | first differing read CD:0703, in the pointer table of the pieces, from the stream piece 0 leads to; with pieces 1, `$2D0` and `$300` every channel is identical |
| a pointer used as a count (kind 4) | 1 | below |

Three were taken a step further, because their picture or sound differs:

- `menu_select_revert` (picture from frame 927, sound from 1,075) is kind 4: the descriptions in bank CA move by `$4200`, and
  the loop of `MagicLevels_ShowDetail` idles that many times more. With the loop ended at the same count in both ROMs
  picture, sound, sound CPU, map and port reads are identical; the colour triple is left. The same input shows
  the gap `unit_split` when that is put back, so its difference has to be told apart from it by this test, not by the picture.
- Doors `$1A3`, `$19D` and `$112` differ on the screen for 3, 5 and 1 frames. With the original's VRAM bytes written over the
  differing ones (16, 16 and 2,301 bytes in all) at the frame ends the picture is identical, so nothing else is wrong there.
  Door `$112` is the first place where the tail of a tileset is seen on the screen.
- `bosses3_t7D_m0E2_f0_s3`: three frames before the original's own crash `C0:1C71` starts a DMA of length 0, which is 65,536 bytes, from
  7E:9C00 to VRAM `$5820`: the length word 7E:1D1A is 0. It fills VRAM with work RAM, addresses included.
  All 92 work RAM bytes that differ then are bytes of an address that maps through the layout. This is also the source of the
  "24 VRAM bytes" of that job named under "The data-padded ROM".

**Should it replace `rotate` in `make sample` and `make milestone`? No.** It moves fewer pointers, and it loses
faults that plain rotation or the padding shows. Of the 26,665 address fields a person or a rule has to find, `rotate` changes
the value of 21,679 and `rotate=256` of 19,079; it changes none that `rotate` does not. The 2,600 it leaves alone lie mostly in
the banks C9 (1,024) and C2 (about 990), then DC and D0. The faults of `tools/emu/joblists/faults.tsv`, built on this ROM and played
with both lists:

| Caught by | known (14) | made up, to choose by (29) | made up, to measure with (28) |
|---|---:|---:|---:|
| the sample, `rotate=256` alone | 9 | 20 | 14 |
| the sample, `rotate` and `pad` | 14 | 22 | 17 |
| the milestone list, `rotate=256` alone | 9 | 20 | 19 |
| the milestone list, `rotate` and `pad` | 14 | 22 | 22 |

- Every fault that can exist on this ROM and that the lists catch on the others is caught here too, and none that they miss.
- Five known gaps cannot be put back: the change of `db/` gives the very same ROM, because this layout does not cut there
  (`tile_page_3F` on the rotated ROM; `tile_word_FFE0`, `unit_split`, `burst_fill` and `packed_stream_end` on the padded one).
- Six made-up ones have an address that does not move here: `rot_base_object_C2086D`, `rot_base_sound_C300F2`,
  `rot_code_cutscene_C9FFEF`, `rot_table_bosses_DCE489`, `rot_word_bosses_C2E896` and `pad_imm_actor_C2AEF8`. All but the third
  are caught on the other layouts.
- An address of which only the low byte is missing in `db/` is right by luck here, always.

What it is good for: a difference on it is hardly ever timing, so each one can be read as "other bytes" at once. It suits a first run
after a large change of `db/`, and as a third layout when a job differs on `rotate` and the question is "fault or timing?".

### Another order: shuffle

Rotation and padding leave nearly every piece next to its old neighbours, so a table read past its end still finds the right
bytes. `--shift shuffle=1` puts the pieces of each bank in another order: `b83339ea7cd84e108ae3df0e88bb08a032f8a857`, 514,383 bytes
moved in 3,299 pieces, 3,249 of which no longer have the same piece behind them (44 of 287 on the rotated ROM); static check OK. `shuffle=1,keep=256` does the same with pieces
that move by whole pages, so the timing stays: `51cab335807a90e468450c6a6a62dbf97b296b35`, 311,296 bytes in 161 pieces.

This is what found "Four ranges read past their own name" above. With them closed, the sample and the milestone list
were played on it (`cut_shuffle.tsv`, `selection_shuffle.tsv`, `unexecuted_shuffle.tsv`): 85 of 117 and 202 of 287 jobs are identical in every
channel, and every job met its requirement. The two lists together are 355 jobs; 106 differ, in ways known from the other layouts:

| Kind | Jobs | How it was told |
|---|---:|---|
| a write or a picture on the other side of a line or a frame end (kinds 2, 3, 5, 6) | 40 | the picture differs in single frames, mostly by 1 to 6 pixels, or one VRAM or CGRAM write shows a frame earlier or later. Nine jobs without a like row on another layout were looked at write by write: the same registers get the same values, some clocks apart |
| tileset past DF | 27 | each differing VRAM byte is that ROM's own byte at 000001-000ABF; up to 15 bytes a job were not placed by this search |
| sound CPU alone, or one poll of the handshake (kinds 1, 7) | 20 | picture and picture memory identical |
| tile page `$3F` | 6 | the same search: DC:FE7B, FE7F; for boss `$65` also DC:F980-F99F |
| whole-frame lag | 3 | `bosses2_t58_m0A6_f15_s2` and `manabeast_dead` leave the original at the frame recorded on the data-padded ROM (390, 480), `roam_drift` at that of the rotated one (2,037) |
| window colour triple | 3 | CGRAM `$3A`, `$3B`, `$3E`, `$3F` only |
| guard box read | 2 | `bosses2_t70_m02E`, `bosses3b_t65_m13D` |
| slot 6 from `00:CB00`; event opcode `$41` with piece 0; empty tile animation set of map `$1F0`; the original's crash | 1 each | the rows of the other layouts |
| second Brambler spot | 1 | below |

- **The second Brambler spot** (`bosses2_t68_m04F_f15_s2`, picture from frame 711) shows on no other layout. `Tropicallo_SpawnBramblers` looks the
  second spot up with the pad's buttons as index ([original-bugs.md](original-bugs.md)); in this job the word is `$xx80` and the read goes to C2:4A47,
  code of another routine. There the shuffled ROM has other code, so the Brambler comes up elsewhere. Nothing to enter in `db/`: any address in reach may be read.
- **`shuffle=1,keep=256`** played the sample: 102 of 117 identical. The 15 others show stray reads of the kinds above and the event opcode `$41`. Of the four
  gaps it shows only `world_palette_tail`, because it parts far fewer neighbours.
- **The recorded inputs** ran on it too: `attract` (12,000 frames) is identical in every channel, sound CPU state and sound port reads included; `play_sword` (25,592) and
  `status_screens` (15,156) are identical but for `ppu` in the frames recorded for the rotated ROM (slot 6, from 1,895). `shuffle=1,keep=256` and
  `rotate=256` ran these and `play_blind` with the same result.

**Which layouts are played every day.** `make sample` and `make milestone` play `rotate`, `pad` and `shuffle=1`. The first two catch the
pointers that are missing, the third the neighbours that belong together. The two layouts with whole pages catch less and are kept for the question
"fault or timing?"; their rows are there (`*_r256.tsv`, `*_k256.tsv`, the latter for the sample).

### What the jobs did, checked

Counts now: of the 141 later jobs 64 are identical and 77 differ on the rotated ROM, 119 and 22 on the
padded ROM; of the 892 jobs 655 and 237 on the rotated, 779 and 113 on the padded ROM. The new differences
are of the known kinds. `pad2_3` differs only in the window editor's two colours (dumped on both
ROMs), and `manasword`, which equips its weapons since the repair of the `weapons` profile, in single
CGRAM-only frames (kind 3, one of 16 dumped). `weapons2_w_m028` on the rotated ROM shows the pattern of
kinds 1 and 7: single sound chip frames, equal sound writes and the same number of port reads (not
traced).

Two ROMs that agree prove something about a piece of code only if the job really ran it. Every job
of both lists says in `require` what it must have done (map reached, script started, instruction
executed, boss type present, spell cast), `jobcmp.py` checks it on each ROM, and a job that misses
it has failed ([emulator-harness.md](emulator-harness.md#what-a-job-must-have-done)). The first check
on the original ROM found these jobs that did not do what they were made for or what their name or the
text above says. "Repaired" jobs were changed until the original ROM did it, then run again on all
three ROMs; their rows in the result files are the new ones.

| Job | What was wrong | Now |
|---|---|---|
| `pad2_1`, `pad2_3`, `misc1_pad2_s0`, `_s1`, `_s2` | input for a second pad with nothing in controller port 2 | repaired: a pad is plugged in, and its buttons are seen in the game's own pad word |
| `trap_doom_a`, `trap_doom_c` | the chest opened without a trap: no Doom | repaired (seed) |
| `chest2D_5` | trap kind 7 never armed, so no type `$2D` appeared | repaired (seed) |
| `chest3_k1_m0D3`, `trap_k8_7719`, `trap_orb_b` | no chest was opened | repaired (seed; for the first also the hooks that start the chest event) |
| `trap_orb_c` | the chest opened without a trap | repaired (seed) |
| `drop_rand0_t3D` | the chest was armed, so nothing dropped | repaired (the monsters' hpMax makes the chest safe) |
| `defeat_lv48` | no chest was rolled | repaired (chest chance and trap kind held) |
| `moon_absorb` | the absorb branch was not reached | repaired (seed) |
| `lumina_girl`, `manamagic` | the girl's spells asked for were not cast: the bytes of known spells left out one of her three, and `lumina_girl` picked the ring entry of Undine | repaired (all known, right entry, seed) |
| `rare2_lumina`, `spells2_door_08E` | the third Lumina spell, any spell at all: not cast | repaired (seed) |
| `flight3_land_s4` | Flammie had not landed when the job ended | repaired (7,000 frames) |
| `weapons2_w_m028` | the ring entry was picked once, which only marks it: no weapon was ever equipped | repaired (`tools/game/play2.py` presses twice) |
| `ai_group_monsters` | the group spell was not cast (below) | kept as the negative control of `ai_group_monsters_slot4` |
| `trap_k8_7719`, `trap_orb_b`, `trap_orb_c`, `trap_orb_hpFF` | trap kind 8 does not give the weapon orb: the chest script ends without a trap | relabelled; `orb_drop_safe` runs `Treasure_GiveWeaponOrb` |
| `orb_drop_incomplete` | the chest is armed, nothing drops | relabelled; `orb_drop_safe` does it |
| `drop_rand0_t05` | the second drop is not possible with the data | relabelled |
| `menu_settings` | the editors are left without reverting | relabelled; `menu_select_revert` reverts |
| `roam_frozen` | the frozen flag is held during cannon travel, where nothing reads it | relabelled; `roam_contact` counts it down |
| `roam_side`, `roam_far` | the overhead view of the roaming fortress is not drawn | relabelled (table below) |
| `spells1_*` (11 of 13), `mtest_play_s1` | random presses in the ring menu, no spell cast | relabelled: they claim the ring menu only |

**The group spell on monsters.** `Ai_OpCastSpellOnGroup` (C1:1E98) tests slot 3 for each of the three
members of the monster group and refuses the caster as its own target. With the caster in slot 3
(`ai_group_monsters`, with target B = 3 or 4) the branch at C1:1ED2 is taken
every time, C1:1ED4 is not executed and the script goes on without a cast. With the caster in slot
4, target B = 3, the script on the group spell of type `$2D` and 99 MP (`ai_group_monsters_slot4`),
C1:1ED4 is executed; before the dispatch `spellTargetCount` is 3 and `spellTargets` is `04 05 06`,
the slots 3, 4 and 5 stored as slot + 1. The spell costs 8 MP and sets its status bit on all three.
The original, the rotated and the padded ROM do the same.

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

**Where the cycles come from.** Thirteen pairs of instruction traces, about 878,000 instructions
aligned through the shift map (the map loads of five jobs, the flight screen behind door `$080`,
the monster job on map `$0FA` and boss `$78` map `$0F4`), were compared by the emulator's count of
CPU cycles:
- No instruction takes a different number of cycles because of its own address. The game runs
  in native mode, where a branch costs nothing extra for crossing a page, and moved code stays in
  its bank, so every fetch has the same access speed.
- The cycle count changes only through data addresses, in two ways:
  1. Carry pairs. `inc ptr / bne / inc ptr+1` over a pointer into moved data runs the
     `inc ptr+1` at a different read, 22 to 54 master clocks. Besides the tileset stream reader
     above, two readers do it in the traces: the map piece reader (C0:CD9D-CDA3 and C0:CDE8,
     pointer `$1D` into bank CC), where the two ROMs first part in all five jobs traced to their
     origin (the first frames after a map load), and `Actor_BuildWeaponPieces` (C0:F249,
     pointer `$10` into bank D3), where the monster job on map `$0FA` parts at frame 2,493.
  2. Page crossings of indexed reads. `lda (dp),y` with an 8-bit index takes one more cycle when
     the base address plus Y crosses a page, so a moved table row that straddles a page in one
     ROM only costs 6 to 8 master clocks per read: `lda (spriteBlockPtr),y` in
     `WorldMap_PutSpriteBlock` (C0:9C65; `WorldMap_FlammiePart4TurnLeft` at `$A1FE` + 3 in the
     original, `$A1C6` + 3 in the rotated ROM) and `lda ($0E),y` in
     `WorldMap_UpdateShadowWindow` (C0:9679; the last row of `WorldMap_ShadowWidthTables` at
     `$982A` + `$0E` in the original, `$97F2` + `$0E` in the rotated ROM). These are the only
     instructions whose cycle count differs in the traces: 3, 3 and 40 of them in the three
     flight-screen traces (40 of 516,563 aligned instructions in frames 1,161-1,200), none in
     the other ten.
- The main loop's wait for the NMI carries the offset from frame to frame. `bit nmiRequest /
  bne` (C0:B079 in `Field_RunMainLoop`, C0:808D in `WorldMap_Run`) takes 46 master clocks a
  turn; the offset at the end of a frame's work decides which of its instructions the NMI
  interrupts, so the two ROMs leave the loop up to one `bne` (22 master clocks) apart. An offset
  of up to about one turn of the loop (-48 to +42 master clocks seen) therefore lasts until another carry
  pair or page crossing changes it, or the two phases meet again (door `$0CF`: from frame 73,
  0 again from frame 124). DMA and HDMA starts (in steps of 8 master clocks), interrupt latency
  (an IRQ waits for the end of the current instruction, and a line's HDMA can push a write about
  40 dots later) and the sound handshakes (a write that misses one poll of the sound driver is
  seen one poll, about 1,130 master clocks, later) reshape it; they work the same in both ROMs.
  A loop that polls the vertical-blank flag in RDNMI instead of waiting for the NMI turns an
  offset of a few dots into a whole frame when one ROM reaches it after the flag was cleared:
  `Globe_Run` (C0:A735) in the job `roam_drift`, after the page crossings of
  `WorldMap_PutSpriteBlock` above ("Jobs run on both ROMs").
- The late HDMA enable (kind 3 below) is not such an offset but the original's own lateness. In
  event `$423` the offset is 0 at all 600 exits from the NMI wait, and `STA HDMAEN` (C0:C15C)
  falls on scanline 1 at the same master clock in both ROMs (frames 472 and 479); CGRAM differs
  only through the work RAM words holding addresses that the stray HDMA reads.
- One job of each timing kind was traced back to where the ROMs part: kind 1 (door `$0CF`), a
  sound handshake (kind 7, event `$420`), kind 5 (event `$426`) and kind 2 (door
  `$080`) all part at a carry pair of the piece reader during the map load, with no difference
  in cycle count; the offset then lasts through the differing frames.
- Limits: the chains are not traced instruction by instruction from end to end. Boss `$78` map
  `$0F4` is traced at its origin (frame 78), by the NMI-wait offset from frame 119 and in full
  in frames 219-220, not in frames 79-218; the monster job on map `$0FA` by offsets only in frames
  2,496-2,528; door `$080` not in frames 77-879; in event `$426` the cut at frame 94 itself was not
  traced, and the offset of boss `$78` on the padded ROM was not traced to its origin. Cycle
  counts, DMA and HDMA alignment and interrupt latency are those of the emulator (Mesen 2.1.1);
  none of them was checked on a console.

What differs in the SPC state in those frames, from dumps of both ROMs at three of them:

| Frame | Bytes that differ at the frame end (original / rotated) |
|---|---|
| 1,875 | DSP register `$49` (voice 4 `OUTX`): `$EF` / `$F1` |
| 1,881 | SPC RAM `$0035`: `$00` / `$03` |
| 2,935 | SPC RAM `$BD2C-$BD2F`, one stereo sample of the echo buffer |

Nothing else differs in those dumps, and the dumps of 1,874 and 1,876 are equal.

The SPC700 itself runs identically. A log of every SPC-side event of frames 1,860-1,924 (23,278
reads of the ports `$F4-$F7` and 4,649 writes to `$F0-$FF`, of them 1,963 DSP register writes
through `$F2`/`$F3`) is the same in both ROMs entry for entry, with the same SPC cycle count and
SPC program counter at each event. The main CPU writes no APU port in either window: the count of
port writes stands at 104,524 from frame 1,859 to frame 2,947. So the DSP gets the same writes at
the same SPC cycles and the sound is the same.

What differs is the moment of the snapshot. The emulator (Mesen 2.1.1) advances the SPC700 when
the main CPU touches a port and at the end of a frame, and then up to the master clock the main
CPU has reached, which at a frame end is the end of the instruction that was executing. The two
main CPUs are some master clocks apart there (the carry pairs above), that instruction ends at a
different master clock, and the SPC is stopped 1-4 of its cycles earlier or later: at the end of
frame 1,875 its cycle counter reads 63,935,712 against 63,935,710 and the DSP is at step 16
against 15, with the same main CPU master clock; the SPC position differs like that in 31 of the
frames 1,873-1,919. The hash differs in those of them where something visible falls into the gap
(an `OUTX` update, a driver RAM write, an echo sample). One frame later both sides have passed it
and the states are equal again.

The 9 WRAM frames are the same mechanism, traced:
- 1,872-1,890 come from bank CC alone (a rotate of every area but CC has none of them; a CC-only
  rotate has them). An instruction trace of frames 1,866-1,890 in both ROMs differs only in the
  carry pairs of the piece reader (C0:CDA1/CDA3 and C0:CDE8/CDEA: 18 vs 14 `inc / bne` falls
  through) and in one extra iteration of `Gfx_ExpandTilesColorSet2` (C1:C8A9-C9ED) in the
  original before the frame end. The differing bytes are direct-page scratch of the decoder,
  sampled at different points.
- 2,918-2,931 come from `BANK_C8_2` alone (a rotate of only that area reproduces them). The trace
  of frames 2,917-2,918 differs in one `inc $11 / bne` pair at C2:A0B3/A0B5 (the tileset stream
  pointer crossing C8:F0FF -> F100 in one ROM only) and one extra instruction at the frame end.
- 7F:D018 at 2,927 is the same mechanism with one more step, traced write by write. The cell
  is a word of `layer1RowTiles`. Its writer is `Map_BuildRowLayer1`
  (`sta a:.loword(layer1RowTiles),x` at C0:C8D0, value from `lda layer1Metatiles,y`): RAM copied
  to RAM, with no ROM address in it. Over frames 2,900-2,935 the 1,024 byte writes to
  7F:D000-D03F are the same in both ROMs in address, value, registers and order. One of them, the
  word `$0D98` to 7F:D018, falls on the other side of a frame end: scanline 225 dot 108 in the
  original (after the snapshot of frame 2,927), scanline 224 dot 323 in the rotated ROM (before
  it). The dump of 2,927 therefore holds the old `$0D90` in the original and `$0D98` in the
  rotated ROM; from 2,928 on they are equal. The 126 dots have two sources:
  1. Carry pairs. In frames 2,914-2,925 the instruction streams differ only in 13
     `inc / bne / inc +1` pairs: 8 of the tileset stream reader (C2:A0AF, A126, A23A, A25A;
     pointer `$10` into bank C8) and 5 of the map piece reader (C0:CD9D, C0:CE2C; pointer `$1D`
     into bank CC), 7 extra in the original and 6 in the rotated ROM. From frame 2,925 on the
     original is 54 master clocks behind. Both banks take part, which is why only the full
     rotate shows this byte.
  2. The start of a DMA. The map rows are then built with NMI off, one row in 26.3 scanlines,
     with 8 DMAs per row (`sta MDMAEN` at C0:C71B, C739, C795, C7A4, C7BD and on). A DMA starts on
     a multiple of 8 master clocks, so the instruction that starts one takes up to 8 clocks
     longer depending on where its write to `$420B` falls. Measured by master clock: for 4 of
     the 8 DMAs of a row the write falls on a multiple of 8 in the original and 2 past one in the
     rotated ROM, and the original's instruction is 8 clocks longer; for the other 4 (4 and 6
     past) both take the same time. The gap grows by 32 clocks per row: 54, 86, 118, ... 502 at
     the row built at the end of frame 2,926, which is the 126 dots (4 master clocks to a dot).
  The DMA alignment is the emulator's model of the hardware, measured in the emulator; it was
  not checked on a console.

## Differences that are not gaps

A shifted ROM differs from the original in single frames or short stretches in seven ways, all
traced; the fifth, traced for one byte under "Timing differences", is found in the job runs by a
dump check. The opt-in channels of `compare.py` tell them apart: `spcio` (every value the sound
CPU reads from its ports) and `ppu` (VRAM, CGRAM and OAM at the frame end) separate "the same data
at another moment" from "other data".

1. **Sound snapshot.** The `spc` channel hashes the sound CPU's memory at the frame end; the main
   CPU reaches that point a few cycles earlier or later, so the snapshot catches the sound
   program 2 to 8 of its cycles off. Every differing frame has a different SPC cycle count at the
   snapshot, and `spcio` is identical: 10,143,570 reads in `play_sword.inp`. Mechanism: "Timing
   differences" above.
2. **Mode 7 split.** On the flight screens the IRQ handler at C0:8A4B writes BGMODE near the end
   of a scanline. It is entered a few dots earlier or later with the main line's offset and the
   instruction it interrupts, so the write falls before or after the last pixels of the line: one
   or two pixels (x 254-255) differ, VRAM, CGRAM and OAM are identical. Traced in the flight with
   the drum (BGMODE written at dot 269 against 272 on scanline 95) and behind door `$080` (the
   offset at the IRQ entry equals the difference in write dots in every differing frame).
   The same happens on maps with a status band: `Field_Irq` (C0:C1CF) writes BGMODE (C0:C1DC) and
   TM (C0:C1E1) on line 196, and 1 to 6 pixels of row 202 (x 244-254) differ, in thousands of
   frames of the Mana Beast map `$0FD` on the data-padded ROM; `ppu` is identical.
3. **Late HDMA enable.** In frames where the original enables HDMA after the frame has begun
   (`STA HDMAEN` at C0:C15C on scanline 0 or 1), its tables write work RAM bytes that hold
   addresses (the event script pointers at 7E:00D0, the saved display state at 7E:05F0) into
   CGRAM. The colours differ in that frame because the addresses do (traced in boss `$5C` map
   `$08F`, 53 single frames from 651, and in the Aegagropilon frames under "Forced-state runs";
   in the padded ROM also from 7E:0010, a cell that holds an address).
4. **A pointer used as a count.** `MagicLevels_ShowDetail` (C7:649E) counts its spell loop with
   Y, which each printed row overwrites with the address where its description ended
   (original-bugs.md). The loop then idles that many times: 36,558 passes in the original, 55,490
   in the rotated build (the descriptions move by `$49F4`), 16 more in the padded build. The
   magic-level detail screen is complete about 2 frames later in the rotated build; the later
   differences of `magic_forced.inp` follow from the lost frames (held presses seen in another
   frame). Data is equal before and after (VRAM, CGRAM, OAM at frames 5,060-6,110). The settings
   jobs of "Jobs run on both ROMs" show the same loop in a trace (Y = `$0001` against `$49F5`).
5. **A write on the other side of the frame end.** 1 to 19 VRAM bytes differ in one frame and
   are equal before and after; in the dumps of the frame and the next one, one ROM already holds
   the value the other reaches a frame later. The same data reaches picture memory one frame
   apart because the instruction that writes it ends just before the frame-end snapshot in one
   ROM and just after it in the other, as traced for 7F:D018 under "Timing differences" (28 jobs
   of the job list on the rotated ROM, among them boss `$5C` map `$08F`, boss `$75` map `$0E7`,
   door `$243` and five flight runs; classified by this lag check on dumps, not each traced).
6. **A colour-math write from main-line code.** `AnimScript_Cmd3Byte` (C1:D59F, D5A9, D5AF) and
   `Screen_UpdateEffects` (C0:8B5E) write TS, CGADSUB and COLDATA during the display. With the
   main line a few dots apart the writes land a few dots apart, and the non-black pixels of that
   line between the two COLDATA write dots differ; VRAM, CGRAM and OAM are identical (the monster
   job on map `$0FA`, the boss `$78` jobs, the spell job `cast_lv2_all5` on the padded ROM and the
   Mana Sword job on both moved ROMs; "Jobs run on both ROMs"). `Screen_ForceBlank` (C0:87CB)
   writes INIDISP during the display in the same way: in the roaming-fortress contact job its
   forced blank (`$8F`) lands 14 master clocks later on line 17 in the rotated ROM and 3 pixels of
   one row differ, with the same value written and VRAM, CGRAM and OAM identical.
7. **A sound handshake one poll apart.** While the main CPU waits for the sound CPU's replies,
   the same writes can fall into other frames (event `$420`, frames 160-170: the running hash of
   the writes and the write count are equal again from frame 171), or a command written a few
   master clocks later is seen one poll of the sound driver later, so the log of port reads parts
   while the reads are the same values in the same order (boss `$78` map `$0F4`, traced; boss
   `$64` map `$064` by the same signature; in `trap_k3_7714` a command is seen one poll earlier,
   logged read by read; in the roaming-fortress contact job `roam_contact` one poll later, and the
   sound state stays one poll apart for the 866 frames left of the job, with apu identical). In
   the song upload at the start of a flight every differing frame ends
   inside the upload poll loop of `Sound_PlaySong`, and the write counts differ by 1 there.

**Original stray reads that a moved ROM reproduces with other bytes.** The original reads bytes
that are not meant for the reader; a moved ROM reads the same addresses, or the same objects, and
gets the bytes that are there now. The `ppu` channel shows them; only the tile page's pointer
bytes (below) were seen on screen, in 5 frames of three door jobs.

- Tilesets past the end of bank DF read `C0:0000` (docs/formats/maps.md): map `$16C` (`DF`/`E0`
  DMA of $940 bytes at C1:F50F), map `$0E0` after the flight landing, the map behind door
  `$118` (run `CC:E6DB`, list 15), and map `$154` (run `CC:E40E`, list 3: VRAM `$1D40-$27FF`
  holds each ROM's own C0:0000-0ABF, in two Mech Rider jobs).
- The build loop of an empty tile animation set (original-bugs.md): maps `$1F0-$1FF` select set
  63, which has no records (they have no header record: their pointers all lead to the `$FF`
  filler at C8:E068, where the map object data ends, so header byte 0 is `$FF`), and `TileAnim2_Setup` then runs its build loop 65,536 times, reading
  bank C8 as record words two bytes at a time from C8:06C0 through the whole bank and building
  frames over bank `$7F`. The pointer table (C8:0600) and the records keep their addresses in all
  builds; the rotate build rearranges the rest of bank C8 (60,936 bytes differ), so its work RAM
  bank `$7F` differs in 64,096 bytes by frame 148, and where the original crashes (the job stops at
  frame 1,541 with the program counter at `00:FFFF`) the rotated ROM is still in the loop at frame
  6,000; the padded ROM moves 433 bytes of the bank and is identical to the original for the whole
  run. No door trigger or event warp leads to those maps (door `$0CB`, the only door to them, is
  used by none of the 845 door triggers and none of the 182 warp operands of the event scripts),
  so it is a forced state play cannot reach. It is not a relocation gap: what differs is the rest
  of a bank the loop was never meant to read, which no `seeds.txt` line short of pinning the whole
  bank would hold.
- `Sprite_StreamObjects6To8Tiles` (C1:ABC7) streams slot 6 from `00:CB00`, code, in the opening
  (`Trigger_SetupForMap`, original-bugs.md).
- `WindowEdit_CopyColourTriple` (C7:6106) reads 6 bytes up to `$FFFF` past `Pal_WindowColourSets`
  with a stale high byte (D3:8D80 in `play_sword.inp`, frames 25,044-25,151); the padded build
  differs there too (original-bugs.md). `menu_settings.inp`, which uses the window editor,
  differs in the same way in frames 4,599-4,962 on the rotate and the pad build (ppu channel
  only). Dumped at frames 4,598-4,600 and 4,700 (rotate and pad build of b7e0364): VRAM and OAM
  equal, CGRAM differs only in bytes `$3A-$3B` and `$3E-$3F` (colours `$1D` and `$1F`), which
  equal the work RAM words 7E:A1AE and 7E:A1B2 (`windowEditColours` +`$A`/+`$E`). Their writer is
  `sta $A1A6,y` at C7:611B after `lda Pal_WindowColourSets,x` at C7:6117 with X = `$B200` (high
  byte `$73` left in A, the same X in all three ROMs): the original reads D3:8D80-8D85, the
  rotate build D3:1074-1079 (its table is at D2:5E74), the pad build D3:8D80-8D85, which hold
  the original's D3:8D60-8D65 (bank D3 moved by `$20` there). The work RAM cells differ in frames 4,599-5,111 on both builds.
- `RingMenu_BuildPalettes` (D0:CB1F) reads D2:E180-E1A9 for an empty ring entry; the bytes are in
  the same `unit` as the table and follow it.
- Tile page `$3F` (DC:FE00-FE7F, pinned) holds the two pointer words of the Fx definition at
  DC:FE72: DC:FE7A (`ptrfield` bank D1) and DC:FE7E (bank C8). They rightly follow their
  targets (original `30 FD` / `C2 20`, rotated `F0 FA` / `12 40`), so in each `$80`-byte copy of
  the page in VRAM `$6C00`-`$6FFF` the bytes at `$7A`-`$7B` and `$7E`-`$7F` differ and nothing
  else (dumps; boss type `$65` map `$13D` in three states, doors `$19F`, `$187`, `$182`, `$19D`,
  `$1A1`, `$1A3`). In doors `$19D`, `$1A1` and `$1A3` these bytes are on screen in frames 82-86.
  The padded build does not move them.
- Effect data and code of bank DC streamed as sprite tiles by stale tile-stream words (other than
  `$FFE0`): they differ only at the bytes the move changes. Boss `$65` map `$13D` streams
  DC:F980 (code of `fx/evil_gate.s`) to VRAM `$F9E0`-`$F9FF`, differing at its relocated operand
  bytes DC:F98F and DC:F995; the item job on map `$0F9` streams DC:F8DF, a pointer field of the
  fixed Fx data, on the rotated ROM, and DC:F927-F93F, the start of `fx/evil_gate.s`, on the
  padded ROM of b7e0364 (moved by +16 there; the 22 differing VRAM bytes are exactly the 22 ROM
  bytes that differ). The current padded build no longer moves that file.
- `SetupObj_TestGuardBox` (C2:062D) indexes the actor table with a height difference
  (original-bugs.md): for a part in the air it reads and sets bits in bytes 7E:xx5A outside the
  table. With a difference of `$1C` it reads 7E:185A, the high byte of `ncSourcePtr`, which holds
  `$D5` in the original and the padded build and `$88` in the rotated build (the ring menu's
  `RingMenu_NameSources` moved from D0:D564 to D0:88E2); bit 0 decides whether a strike counts as
  blocked. In two forced boss fights (type `$65` on map `$13D` from frame 5,447, type `$70` on map
  `$02E` from 5,681) the rotated ROM takes the other branch and the fight goes differently for a
  while (video, apu, spc; in the second fight equal again later). It can also reach 7E:AE5A (the
  operand of a `JSL` into bank C3 in the RAM code, `$04` against `$B8`) and 7E:8E5A (an Fx heap
  word), which differ between the ROMs too. This is a known way in which a moved ROM can play
  differently. It is not pinned: pinning the 14 bytes of `RingMenu_NameSources` (`align
  D0:D564-D0:D572 $10000`) would stop the rotate build from moving its 19,586-byte block of bank
  D0 and would not cover the other bytes. Whether unforced play reaches it is not determined.

The `<tile bank>:FFE0` reads and the rest of page `$3F` keep their addresses (gaps above).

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
| `DC:FC05-DD:0000` | not `fixed` but pinned (`align ... $10000` and a `unit`): tile animation page `$3F` (DC:FE00-FE7F) and tile `$3FF` of a pool at `$8000` (DC:FFE0) are read as bank + computed offset. The area `BANK_DC_3` is therefore not rotated |
| `D9:FFE0-DA:0000` | pinned the same way: tile `$3FF` of the D9 pool for tileBase `$8000`. The 32 bytes are typed, so the area `BANK_D9` has no free space left and is neither rotated nor padded |

Making any of these movable means changing the code that computes the address (adding a base
symbol). That changes bytes, so it cannot be done in a byte-identical tree.

## What it covers and what it does not

- **Coverage.** Only code and data that the inputs exercise are proven at run time. These are
  the coverage figures; the rest of this page and README refer to them.
  - The database knows 190,897 bytes of code in the ROM.
  - attract, newgame, sword and play_blind together execute 47,159 of them (24.7 %); with the
    two status-screen inputs 58,355 (30.6 %).
  - Every run compared on the final ROMs (the rotated ROM `ba5fd971...` and the padded ROMs of
    "Jobs run on both ROMs": the recorded inputs, the forced runs, the 892 jobs, the 45, 20 and 75
    jobs aimed at code no comparison had executed, their second runs and dumps, and the repaired
    jobs) executes 178,100 (93.30 %). Before the repairs it was 178,067 (93.28 %), without the 75 jobs
    175,381 (91.87 %), without the 20 173,792 (91.04 %), without the 45 168,233 (88.1 %). That is
    also every code byte that any comparison has
    executed, on older builds included, so nothing rests on runs of older builds.
  - **This counts bytes executed, not outcomes.** A branch counts as covered when it ran once,
    whichever way it went. Of the 7,922 conditional branches in the ROM's code the two job lists
    execute 7,263; 3,789 of those are seen both taken and not taken for certain and 6,413 at most (52
    to 88 %), 446 were always taken and 404 never.
    (`jobcmp.py branches` on the code/data log, which marks where a taken branch arrives and not the
    branch itself, hence the range; an exact count needs an instruction trace of both lists.)
  - The boot program is not in it. It runs from RAM (7E:8000 on), and the 190,897 bytes and the logs
    are of the ROM; nor are the two routines that run only as copies in RAM (dead-code.md).
  - The recorded inputs and the 892 jobs read 303,963 of the 1,906,255 non-code bytes as data
    (15.9 %).
  - Before the 45 jobs, all emulator runs together, compared or not, had executed 88.7 % of the
    code bytes (story-order play and actions started through the game's own event script engine
    74.7 %, the forced runs the rest).
  - The figures come from the emulator CDL logs of the original ROM's side. play_sword extends
    sword and has no separate log.
  - Code that no compared run executes is checked statically only: 12,797 bytes (6.70 %).
    - 9,452 of them cannot run on this cartridge: 7,991 in 301 routines that nothing can reach
      (opcode and command handlers no script uses, routines with no reference, routines selected
      only by values the data never holds) and 1,461 in parts of live routines that only such
      values reach (missile kinds, tile animation modes, Fx engine paths, animation commands,
      wave-scrolled layers, AI actions) or that follow their last return. They are listed, with
      the evidence, in [dead-code.md](dead-code.md).
    - 3,345 can run but no input or job reached them. They are listed exactly in
      [Code that can run and no comparison executed](#code-that-can-run-and-no-comparison-executed)
      below; they include the two routines that run only from RAM (dead-code.md).
- **What the static check sees.** It sees every operand and every pointer field the database
  knows about, and proves its value. It cannot see a pointer that nobody marked, or a wrong bank:
  - a raw 16-bit immediate used as an address;
  - a pointer inside a codec binary whose codec does not report it;
  - an address computed by arithmetic from a bank start;
  - a wrong bank: a 16-bit field does not say its bank. For 25,663 fields (pointer words, jump
    tables, 16-bit immediates) the bank comes from the database; for 142 of the immediates
    nothing next to them in the code confirms it (`imm16-bank` lines of `shift-report.txt`).

  Those are what the runtime check finds.
- **Room taken from fill runs.** The padded builds take room from a fill run that ends an object
  when the coverage of the comparison runs shows it unread (`db/unread_fill.txt`, or `cdl=FILE`).
  A run that the code reads only in situations the coverage lacks is then taken as room although it is data: the last two
  burst frames (gap "A fill run read as burst frames"). Every fill run that a padded,
  data-padded or `--mod` build can take was checked against the reads of all base-ROM runs and
  against the reader of the object before it (same entry); a fill run that a reader can reach
  belongs in a `unit` with its table.
- **`Gfx_EffectDigitTiles` (D1:F100).** `Effect_LoadDigitTiles` (C1:85F1) has the expanders
  C1:C5D1/C731/C8A9 read 50 tiles of 24 bytes from D1:F100: the two halves of the digits 0-9 in
  two tall sizes (tiles 0-19 and 20-39) and the small digits (40-49). `Effect_BuildNumberTiles`
  takes tiles 2 x digit and 2 x digit + 1, so tile 0 is the top of the tall 0, drawn in any
  number of 200 or more that has a zero in it. The block is D1:F100-F5AF and belongs to the tiles
  alone: the animation scripts end at D1:F05F, D1:F060-F0FF is `$FF` fill that no run reads, and
  the only readers of D1:F100 in the coverage are the three expanders. The codec ranges are cut
  there: `Anim_Scripts` ends at D1:F0FF (160 fill bytes) and the graphics range
  `Gfx_EffectDigitTiles` holds all 50 tiles from D1:F100. The base (C1:85FF/8602) is written as
  `.loword(Gfx_EffectDigitTiles)` / `^Gfx_EffectDigitTiles` (magic operand override), so it
  follows the tiles; the tiles are one codec range, so no `unit` is needed. (Until the cut was
  moved, the anim range ended with the tile's first byte, D1:F101-F117 was a ROM slice and the
  label sat on tile 1, written as `Gfx_EffectDigitTiles-24`.) The same holds for weapon tile
  `$336` at D4:4D10, the first tile of `Gfx_WeaponTiles2` (graphics.md, "Weapon tiles"); bank D4
  is fixed.
- **`SetupFrames_CA_Unused` (CA:B57C-BE00).** It has no static reference and no runtime read in
  the merged coverage, so it is unreferenced. The only reads near it are by C2:2314, which reads
  `Setup_PaletteLists` (CA:BE00 on).

### Code that can run and no comparison executed

This is the exact remainder of the coverage figures above: the 3,345 code bytes that are not on
[dead-code.md](dead-code.md) and that no run compared on the original and a moved ROM executed. It
is what the comparison does not prove at run time; those bytes are named, commented and
relocation-checked from the source alone. `python tools/emu/unexec.py` lists routines by
never-executed bytes.

By module:

| Module | Not executed | Cannot run | Can run |
|---|---:|---:|---:|
| `ai` | 3,868 | 3,804 | 64 |
| `fx` | 1,338 | 1,051 | 287 |
| `object` | 1,206 | 1,052 | 154 |
| `magic` | 1,033 | 855 | 178 |
| `actor` | 997 | 384 | 613 |
| `field` | 970 | 686 | 284 |
| `bosses` | 958 | 533 | 425 |
| `cutscene` | 636 | 603 | 33 |
| `system` | 292 | 172 | 120 |
| `party` | 256 | 0 | 256 |
| `worldmap` | 270 | 0 | 270 |
| `ringmenu` | 228 | 155 | 73 |
| `combat` | 218 | 25 | 193 |
| `event` | 188 | 111 | 77 |
| `menu` | 148 | 0 | 148 |
| `text` | 73 | 0 | 73 |
| `sound` | 70 | 21 | 49 |
| `shop` | 48 | 0 | 48 |
| **Total** | **12,797** | **9,452** | **3,345** |

The 33 routines with 24 or more such bytes (1,298 bytes together), with what runs the bytes. No
job was made for them:

| Routine | Bytes | What runs them (from the code) |
|---|---:|---|
| `Sprite_ParseFrame` | 91 | a frame header with bit 4 and bit 6 (hurt box) or bit 5 (guard box): explicit offset bytes (C0:F7A9, C0:F83D); a piece count of 0 |
| `Sprite_SetupPieceMorph`, `Actor_CopyFramePieces` | 54, 30 | a morph between frames whose piece counts differ; a frame of fewer than 3 pieces (C1:FCBA) |
| `Party_StrikeMapTile` | 63 | tile strike nibble 9, 10 or 11 (C1:D3B5-D3EE); a strike position that wraps past the layer edge (C1:D32F, C1:D34B); a layer 2 row (C1:D401) |
| `Actor_ApplyGroundEffects` | 61 | ground attribute high nibble `$D` under an actor whose type record byte 1 has bit 7, with no event running (C0:D364-D36F) |
| `Object_DrawShadow` | 57 | shadow sizes 2 and 3 (C0:E7AD-E7B1, C0:E7D3-E806; dead-code.md, "Not decided") |
| `Object_DrawPiecesAt` | 41 | `drawJitter` non-zero (C0:E616-E63E; dead-code.md, "Not decided") |
| `PaletteAnim_StepEntry` | 49 | palette animation record kind 2 (C2:BB1D) and one more branch |
| `Fx_PickActorPalettes` | 42 | an effect argument of `$C0` or more (C1:321F) |
| `Fx_ScaleBySine`, `Fx_ScaleByCosine` | 40, 40 | a value of magnitude `$100` or more (C1:4A54, C1:4B10) |
| `Object_DrawSprite` | 38 | the other placement, with bit 4 clear (`@placeAtScreenCentre`, C0:E57E) |
| `Party_TestFacingContact`, `Party_TestObjectContact` | 37, 30 | an object with contact flags & `$70` = `$30`, which must be faced (C1:CFA7) |
| `Menu_DrawHelpText` | 36 | `menuFlags` bit 4, two-column help (C0:22F1) |
| `Fx_StepFadeInWhiteHalf` | 35 | entry 4 of `Fx_ColourStepHandlers` |
| `WorldMap_PollLeaderPads`, `WorldMap_CalcTargetDistance`, `WorldMap_DrawPartyMembers` | 35, 33, 31 | a second or third pad on the flight screen; distances that wrap at the map edge (C2:B2A3, B2AD, B2BE, B2C8) |
| `Joypad_ApplyButtonConfigs` | 34 | a non-default button configuration for controllers 2 and 3 (C0:944D, C0:9462) |
| `Effect_MoveOnTarget`, `Spell_GetMissileSprite` | 34, 33 | `effectSpeedX` non-zero (C1:91F1); a missile kind of 4 or more (C1:915D) |
| `WallFace_WallTurnDoomsWall`, `DarkLichPart_WaitParentDeath`, `Tropicallo_ReleaseShot`, `LimeSlime_Attack` | 34, 24, 30, 30 | boss states no forced fight held: the parent dying (state 4 or more, C2:6FCE), Dread Slime taking the counter spell (C2:8622), a Tropicallo throw with params+14 set (C2:46FC) |
| `Map_DecodePieceTokens` | 33 | piece tokens of the count-down form (C0:CEE2) |
| `Party_StartEntryWalk` | 31 | the entry walk branches at C1:DD83 and C1:DDC5 (door kinds) |
| `Text_PutChar` | 28 | a line full inside a substring (`dialogueFlags` bit 3, C0:17E5) |
| `Object_SortDrawLists` | 28 | 11 or more objects in one draw list (C0:E96F-E976) |
| `Character_ChargeAttack` | 25 | the branches at C0:B365-B37A and C0:B438 |
| `WorldMap_RowUnpacker`, `Lz_CopyLoopTemplate` | 49, 42 | they run only as copies in RAM, which a coverage file of the ROM cannot mark (dead-code.md, "Runs from RAM") |

The other 321 routines have under 24 such bytes each, 2,047 bytes together, almost all single
branches. For five conditions a job was made and the code still did not run that way:

| Code | Bytes | Condition | What blocked it |
|---|---:|---|---|
| `WorldMap_DrawRoamingSprite` C2:B1F3-B1F6 | 4 | the roaming sprite on screen in the overhead view (`flightView` bit 7) | the only caller, `World_BuildOam`, tests the same bit and returns before the call (C1:FDE9-FDEB), so the routine is never entered in that view |
| `Treasure_GiveDrop` C8:E1D5-E1D8 | 4 | drop kind 0 taking the second drop | no drop record of types `$00`-`$7F` selects it (dead-code.md, "Not decided") |
| `Hud_DrawFrames` C1:E15C-E15D | 2 | character 1 present, character 0 absent and character 2's slot state exactly 0 | a removed character's slot holds `$80`, never 0 |
| `TileAnim2_MirrorWide`, `TileAnim2_WideShiftColumnsUp` without held mode bytes | - | the build loop of map `$1F0` reading modes 13 and 14 by itself | the frames it builds overwrite the record slots, and in the original neither mode came up before the crash; the code ran with the mode bytes held, so it is not in the remainder |
| `Treasure_GiveWeaponOrb` through the trap kind | - | a chest with trap kind 8 | the chest script returns for kind 8 and a safe opening clears the reward byte; the routine ran after an orb drop instead, so it is not in the remainder |

## Remaining raw address-like operands

`shift-report.txt` of the rotate build lists every raw value that looks like a ROM address,
by category:

- `long-rom`: `f:$xx0000,x` bank-start operands indexed by a full pointer.
- `imm-bank` / `mvn-rom`: bank bytes. They only matter if a range moves to another bank.
- `abs-rom?`, `imm-code`, `imm-data`, `data-ptr`: the values executed in the runs are counts,
  masks and VRAM addresses.

The unexecuted ones are unproven.

The remaining hits of the raw-ROM heuristics, classified:
- `imm-data` (12 sites): 6 were pointers and are now symbolic (C2:19D5/2391/23F7/242E by rule,
  DMA registers written with long addressing; C2:638A and 7E:BD27 by `ptrimm`). The rest are not:
  C2:927F/967C and C7:5E16 (fixed-area targets, C7:5E16 now symbolic anyway), C6:4593 (fixed
  area), C8:EFA0/EFB6 (`ldy #$0400/#$0600` -> actor record offsets).
- the 39 raw long operands `f:$BB0000,x`: bank-start bases indexed by a full pointer (X from a
  declared pointer table or symbolic immediate, or a fixed area): not pointers.
- the 7 bank-less `$8000+` operands: C0:17C3 (7E:A1D0) and C0:2A03 (7E:CF90) run with DB = $7E
  (RAM); C1:8056/8064/8069 are actor RAM (and not executed); C0:9A60/9A76 `$8400,y` are in the
  world-map unpacker copied to RAM, reading the fixed C6 area: not pointers.
- `jsr $0B00`: the RAM copy of the world-map row unpacker (a fixed RAM address).
- the 65 immediate candidates (130 with a looser filter): VRAM addresses, DMA parameters, text
  codes, sprite piece bytes (C2:4994), a palette index (C7:5E6A), fixed-area targets.

**From the running game.** `tools/emu/audit.py` follows every byte from the ROM into the addresses the original uses.
With `play_sword`, `status_screens`, `attract` and `menu_settings` and `--moved` a `rotate=256` build it finds no code and no width the
database lacks, and four targets that move there and are numbers in its eyes: two pairs of words in the packed boot program, which
are symbols in its source (`BootData_Lz`, `Gfx_TitlePictureStream`) and packed anew by every build, the slot 6 word `$CB00`
(C1:DC9C) and the colour triple (C7:6117), both under "Original stray reads". Its other findings point into files that never move
(DC:8000 on, DC:E800, C6:3000); the last, in `World_SpriteDmaParams`, is a label now.

## Control flow checked

- **PLP with an unknown pushed state** (21 sites, not 22: 7E:9361, 9648, A8D3, A992, A994, B968,
  BA1E, C412, C44B, C4A7, C4D9, C538, C580, CA53, CB54, D5B2, C0:645E, C1:00F6, C1:26F8, C1:279C,
  C1:4CBD): each is followed directly by RTS/RTL/PLP, or by a REP/SEP within at most 7
  instructions with no width-dependent immediate in between. At run time, all 6,878 executed
  width-dependent immediates (merged coverage) were decoded with the M/X the CPU had: none
  disagrees.
- **Every jump whose target comes from elsewhere**: `python tools/dis/dispatch.py` lists 141 of them, all with
  their targets in `db/` (`ijump`, `immslot`, `immarg`, `hook`, jump tables), none open. The 16 that
  were open last are settled in `db/seeds.txt`, each with its evidence: eight routine fields and script operands of
  the scripted objects (all 15 records and every action script they reach, decoded), the two slot handlers of
  the spell effects (every store takes a constant), and six jumps into or out of code copied to RAM. None of the
  targets was new code, and none was written as a plain number: the generated source did not change.
- **`JMP (abs)` through RAM** (11 sites): `setupCallVector` $020C (C2:0BCB, 34F9, 35C8, 3613,
  361E, 3629), `setupWorkPtr` $0276 (C2:0F8E, 1222), `setupScriptArg` $0233 (C2:2461, 391F),
  `setupScriptPtr` $0230 (C2:36B5). The code addresses stored there come from: immediates of
  `immslot`/`immarg` seeds; `SetupObject` handler/routine fields filled from the `.addr` fields
  of the boss records (`ScriptedObj_Records`, D0:BC34 -> e.g. `Minotaur_Record`), from typed
  tables (`JabberHead_CommandHandlers`) or from set-up script words (setup codec label words);
  every store of a handler field was listed (130): the non-immediate ones copy another field or
  read those tables. The routine fields at $B4-$BB (shared with plain numbers on other object
  kinds) were then classified store by store: the only store on an object run by
  `ScriptedObj_Update` is `SetupObj_SpawnFromRecord`, which copies words 2-5 of the
  `ScriptedObj_Records` entry, and all 52 non-zero routine words of the 15 records are pointer
  fields. Every other store is on an object kind that reads the cell as a number.
- **Boot DB disagreement (7E:83E9 / 86FE)**: `Pic_GetLookupIndex` (7E:83E2) and the first part
  of `Pic_FindNearestColour` (7E:86F1-8712, 87BB-87DF) run with the caller's DB ($00 inside the
  picture decoder's stretch) while the hand context says $7F for the whole program. Their
  absolute operands are record offsets `a:PicColour::red,y` (Y/X hold full addresses) and
  `.loword(picPalette)` read after `lda #$7F / pha / plb`: nothing depends on DB, no
  relocation effect.
- **C1:00E9**: the old copy of `Ai_GetCounter1` is now traced from its start (`seed C1:00E9
  m8 x16 t2`, label `Unused_OldCopy_Ai_GetCounter1`), not from C1:00F0 inside `lda $0146,y`.

## Unreferenced labels and forced-state runs

A movable range that nothing references is either dead or reached through an address the
database still writes as a number. `tools/unrefcheck.py` lists them for the whole tree:

```
python tools/unrefcheck.py              # the unreferenced labels, one line each, with evidence
python tools/unrefcheck.py --summary    # counts per class only
python tools/unrefcheck.py --all        # every label in a non-fixed file, with its class
python tools/unrefcheck.py --write-allow  # rewrite db/unreferenced.txt from the current state
```

It takes every global label in a non-`fixed` file and looks for a reference into the label's
span (up to the next label) from outside that span: operands and pointer fields of the
program (`prog.refs`) and operand-override expressions. Left out: code entered only by
fall-through from the routine above it (counted as its own class), labels inside a `unit` that
is referenced, and the interior labels of a referenced codec or typed range. Each line carries
the evidence for the dead/alive question: CDL data and code bytes (merged and forced coverage)
and the instructions that read it (`merged*.romread.tsv`). A second section lists unlabelled
insertion points (typed/codec/table starts after data, where `--shift data=N` inserts bytes)
that nothing references.

`db/unreferenced.txt` holds the known list (address, kind, name; written once with
`python tools/unrefcheck.py --write-allow` from the 103 labels below), and `tools/lint.py` runs
the same test against it: an unreferenced label that is not listed is a **warning** (a new
relocation gap, or a dead label to add with its reason), a listed label that is referenced now,
or no longer exists, is a **note** (remove the line). So the signal is the change in the list.

**Current state** (`python tools/unrefcheck.py --summary`): 5,593 referenced, 419 in `fixed`
files, 45 interior labels of referenced codec ranges, 20 inside referenced units, 1 fall-through
(`Controller_TakeCharacterFinish`, executed), 103 unreferenced, 2 unlabelled insertion points:
the C1:0000 fill and the C1:000C stub bytes (never read). All 103 are dead by both tests: no code label among them executes, no data
label is read by an instruction in either coverage set. 79 are code (`Unused_*`, old AI copies,
stubs, free-list helpers, maths helpers, unreached boss branches); 24 are data: the unused
status names, sky columns, stat words, old ring entries, kanji glyphs, direction vectors, grey
ramp, frames `SetupFrames_CA_Unused`, `Sound_TablePointers` (a symbolic list nothing reads),
`Window_Tables` (its first 12 bytes; the readers start at C7:7135), `Pieces_Effects`, the
multitap signatures, and six one-to-five-byte `rts`/filler typed entries. The two
`Stub_Combat_NoOp*` stubs carry 3 CDL data bytes each but no instruction reads them and they
never execute. [dead-code.md](dead-code.md) lists all code that cannot run, including the
routines that only dead code or unused script opcodes reach.

**Gaps closed (all in `db/seeds.txt`, block "Relocation gaps found by tools/unrefcheck.py", unless named):**

| Range | How its address was formed | Now |
| --- | --- | --- |
| `Setup_CellTables` C1:651A | `poke $02CB, value` in the set-up scripts (C2:2269 `sta ($33)`), read at C2:0E7D/0E85 through `setupCellTableSource` | 9 `ptrfield` (the poke values), operand C2:0E6A `^Setup_CellTables` (object/operands.txt) |
| `Anim_WeaponOffsets` D1:1040 | `adc #$1040` at C0:EAEF (Actor_LoadAttackRecord), read at C0:F62D with bank D1 | `ptrimm C0:EAEF bank=D1`; `unit D1:05C0-D1:2040` (AttackAnim_Choose C1:E4A1 reads past `AttackAnim_ByMonsterType`) |
| `Pal_Maps` CC:93B0 | C1:F657 `lda f:$CC8000,x`, X = n * 210, n >= 24 | operand `Pal_Maps-24*210` (field/operands.txt); `unit CC:93B0-CC:F000` (index $7F reads into `Map_TileGraphicsLists`) |
| `Map_SpotsD00Tail` C6:7D40 | the run-on of `Map_SpotsD00` (C1:E849 indexes (id & $7F) * 4) | `unit C6:7C80-C6:7D80` |
| D3 piece tables, D0 caster/spirit tables | pointer columns of the tables codec (`Stats_Spells`, `Items`, `Spell_SpiritCasterTable`) written as numbers | `ptrfield` runs with stride/count per column |
| Fx definitions DC:F81E-FE8A | `.fxeffect` frameColours (D1) and colours (C8) words, the `list=$FA8B` word | `ptrfield` per definition; label `Fx_BurstBlocks` (fx/labels.txt), `unit DC:FA8B-DC:FBE1` |
| jml trampolines C0:835E, BC93, A646, AC22 | `jml` pairs a data pad could split | `unit` each |
| D2:C900-E536 | out-of-bounds reads into `Unused_Glyphs12` (D0:CBA2 reads D2:E182-E198, C7:6117 reads D2:E380) | `unit D2:C900-D2:E536` |
| `RingMenu_DisableRules` D9:FD10 | 2+2-byte rows a pad could split | `unit D9:FD10-D9:FD2C` |
| `WallFaceOverlay_LeftEyeFrames` C2:EFF4, `_RightEyeFrames` C2:F000 | three words read as one table (`lda f:..EyeFrames,x`, X = 0, 2, 4, at C2:83BC / C2:8439); the third word is typed on its own (bank CA, the first two bank C7), so a data pad could insert bytes in front of it | `unit C2:EFF4-C2:EFFA`, `unit C2:F000-C2:F006`. A `--shift data=16` build now plans 8 insertions in `BANK_C2_2` instead of 10 (the two in front of C2:EFF8 and C2:F004 are gone), and `tools/unrefcheck.py` no longer lists them |
| `BitingLizard_ExtraStates` C2:DD51 | state 5 = `BitingLizard_DeathWaitKill`, an `entry` label; the set-up codec named only `routine` labels and wrote `$5FF1` | `tools/formats/setup/actions.py` `code_symbols()` takes `entry` labels too; the word is a codec pointer field now |
| `Ai_TypeTable` records $83, $F9-$FF | +2 frame-table words declared bank D2 (type >= $80); monsters keep frameBank $D3 when frozen ($83, Combat_UpdateStatusForm) and when defeated ($F9 + (deathInfo & $1E) / 2, Monster_HandleDefeat) | `ptrfield D0:0802` split: $80-$82 and $84-$F8 D2, $83 and $F9-$FF D3 |

The Aegagropilon list tables C2:DADA/DADE/DAE6 now have labels from their readers
(`Aegagropilon_WallAttackLists` C2:5235, `Aegagropilon_FirstAttackListsMode1` C2:5264,
`Aegagropilon_HitListsByMode` C2:5272; `LIST_TABLE_SPLITS` in
`tools/formats/setup/pooltables.py`).

The heuristic "16-bit immediate next to a bank immediate" (58 hits on the current tree) has no
missed pointer left: all 58 are numbers
(counts, VRAM addresses, DMA parameters, RAM destinations, offsets added to a symbolic base,
field values). Some bank immediates beside them stay raw (`lda #$C2` in
World_LoadMarkerGraphics, `ldx #$C6`, `lda #$C8`); they matter only for a move to another bank.

**Forced-state runs.** The recorded inputs never reach the set-up engine, spells, items or the
Fx definitions, so three forced jobs ran on the base ROM and on a shifted ROM (power-on with
`build/emu/states/party3w.srm`, `load_slot1.inp`, the partyF pokes as late pokes, the jobs.py
event-VM warp; a savestate cannot be shared between two ROMs). Per-frame video, apu (port
writes) and SPC hashes compared:

| Job | Frames | video | apu | spc |
| --- | --- | --- | --- | --- |
| boss, warp 50 (map $0A6, set-up boss, `fight` profile, hp cuts) | 9,312 | identical | identical | identical (56 isolated frames 1,862-2,265 before the eye-table fix, below) |
| spells, warp 706 (map $169, `cast2`, 30 casts) | 14,312 | identical | identical | 6 isolated frames (5,939, 7,178, 7,836-7,838, 14,220): timing, below |
| Aegagropilon area, warp 644 (maps $06F, $076, `fight`) | 12,812 | 4 isolated frames (8,841, 8,846, 8,858, 8,876) | identical | identical |

Run again on the rotate build of b7e0364 (field NMI stub `$00:C070` from its shift map), with
the `ppu` channel too, the three rows are as above: boss identical in video, apu, spc and ppu;
spells the same 6 spc frames, ppu identical; Aegagropilon the same 4 video frames, and ppu
differs in those 4 and in 5 more single frames with the picture equal (12,478, 12,483, 12,488,
12,493, 12,498). At 8,841 and 12,478 the CGRAM bytes that differ are the same four (`$4C`,
`$4D`, `$74`, `$1B9`), the bytes of `eventScriptPtr` and `eventReturnPtr` in each ROM (late
HDMA, below); VRAM and OAM are equal and CGRAM is equal again one frame later.

The boss and spells rows are from the full rotate build. The two SPC results have different
causes:

- **Boss job: a relocation gap, fixed.** The 56 SPC frames had video and apu identical and were
  taken for timing. An instruction trace of frames 1,855-1,866 of both ROMs showed otherwise: the
  streams first part at `WallFaceOverlay_MatchEyeLeft` (`cmp z:<eyeFramePtr` at C2:83C0), where
  the original finds the eye's frame in `WallFaceOverlay_LeftEyeFrames` and the shifted ROM did
  not, twice a frame (left and right overlay, about 100 dots each). The eye runs sprite script 0
  while it waits for the intro, which shows the empty first frame of the default bank CA
  (`framePtr` = CA:BE58; CA:08DC in the shifted ROM). The table's third word `$BE58` had been
  typed as an address in bank C7 (sprite script `$119` ends on that number with bank `$C7`
  selected), so it had moved to `$BD78`. No code names script `$119` and no run has read its
  bytes (C1:77F8-7802); the word that is compared in play is the bank CA one. The third word of
  both tables (C2:EFF8, C2:F004) is now `ptr16 bank=CA`. With that the job is identical in all
  three channels for 9,312 frames and the traces of 1,855-1,866 are equal instruction for
  instruction. The old typing changed more than timing. During the intro the overlays ran
  sprite script `$12C` / `$132` where the original runs `$12A` / `$130`, with no effect on the
  picture (VRAM dumps at frames 1,900 and 1,990 equal). A dead eye also runs script 0, and there
  it showed: in a variant of the job that sends the left eye through its own death branch
  (`WallFaceEye_HitPauseLeft` with the status bit poked, 1,000 frames after the warp) the old
  words kept the overlay on `$12C`, and video differed in 934 of 4,000 frames, from 3,067 on
  (15 bytes of VRAM). With the fix the same variant is identical in video, apu and spc for
  4,000 frames.
- **Spells job: timing.** Traces of all four windows (5,932-5,940, 7,170-7,179, 7,828-7,839,
  14,212-14,221) differ only in one carry pair, `inc spriteFramePtr / bne / inc spriteFramePtr+1`
  in `Actor_BuildWeaponPieces` (C0:F249): the frame header it reads is at D3:981F in the original
  and at D3:ADFF in the shifted ROM, so the high byte is incremented in the shifted ROM only, and
  in the position of the NMI in the wait loop that follows from it. The effect on the SPC
  snapshot is the one described under "Timing differences".

The 4 video frames of the Aegagropilon row (full rotate build; a rotate without `BANK_C7` gives
the same 4) are the original game's own behaviour, not a relocation gap. In exactly those
frames the field NMI runs long (`Sprite_StreamCharacterTiles` DMAs up to scanline 260) and
`Field_Nmi` writes `HDMAEN` from `hdmaenShadow` (C0:C15C) on scanline 0 (frame 8,841) or 1
(8,846, 8,858, 8,876) instead of in vertical blank (lines 229-260 in the other 42 frames of
8,835-8,880; the same lines in both ROMs). The frame's HDMA start has then passed with HDMA
off (`stz HDMAEN`, C0:C0BF), so channels 0 and 1, which `Field_NmiDialogueWindow` sets up for
the dialogue box (channel 0: `CGADD` from table 00:05DB; channel 1: `CGDATA` twice per line,
indirect, table 00:05D0, data bank $7E), are not reloaded and run on from where the previous
frame left them, past the tables' terminators. In the emulator (Mesen 2.1.1) they then have
line counter 0 (decremented to $FF: repeat, 127 lines) and indirect address $0000, so line n
(1-127) writes the byte at 00:05EF+n to `CGADD` and the two bytes at 7E:0000+2(n-1) to
`CGDATA`: all of 7E:0000-00FD goes to CGRAM, a colour per line. Line 105 writes
7E:00D0-00D1 to colour 220, line 106 7E:00D2-00D3 to colour 58, line 108 7E:00D6-00D7 to
colour 38: bytes of `eventScriptPtr` ($D1) and `eventReturnPtr` ($D6), ROM addresses of event
scripts, which differ legitimately. In the original ROM the CGRAM bytes at the end of frame
8,841 are its own pointer bytes ($1B9 = $1B = $D1, $74 = $92 = $D2, $4C/$4D = $1A/$12 =
$D6/$D7 with bit 7 dropped); in the shifted ROM $0F, $DC, $0E/$5C. Other page-0 bytes that
differ at that moment (7E:0010-0011 on line 9, frame 8,841) land in colour 0 and are overwritten
before the frame ends; the next NMI's palette DMA (C0:C0F2) restores CGRAM. Everything this path uses is RAM (tables 00:05D0/05DB, bank $7E,
page 0); no ROM address of the source takes part. Found by logging every write to $2121/$2122
(CPU, DMA and HDMA) with its scanline and the state of all eight DMA channels. The jobs read (base ROM CDL): the set-up scripts and
`Setup_CellTables`, `Anim_WeaponOffsets`, `Pal_Maps`, `Stats_Spells`, `Spell_SpiritCasterTable`,
the Fx definitions and `Fx_BurstBlocks`, trampoline C0:BC93, `RingMenu_DisableRules`,
`BitingLizard_ExtraStates`, `SetupFrames_C7`.

Without the last two entries of the table of closed gaps (`BitingLizard_ExtraStates`,
`Ai_TypeTable`) the same runs fail: in the spells job Biting Lizard's state 5
jumped to the old `$5FF1`, the middle of a moved routine (video from frame 9,686), and the
Aegagropilon job drew a defeated monster from the D2 frame table (video from frame 8,608).
`Pal_Maps`, `Map_SpotsD00Tail` and trampolines C0:835E/BC93 are also read by newgame and
sword (play_sword compare). Read by neither, so proven statically only: the `Items`
piece/missile columns, trampolines C0:A646/AC22, the out-of-bounds D2 bytes, and the three
Aegagropilon tables (the forced coverage has their readers C2:5235/5264/5272, from boss
jobs started from `partyF.mss`; this job did not trigger them).

## Address bits with a meaning: `align`

A relocated range keeps its contents, but its address changes by the shift. Where the code takes
meaning from the low bits of an address, the shift must keep those bits.

**The rule found.** `SetupObj_StepAnimScript` (C2:13EB) reads a sprite script byte by byte:
`lda [spriteScriptPtr],y / sta animScriptByte / iny / bit #$01 / beq @frameEntry` (C2:13FF-1406).
An odd byte is a command (`SetupObj_RunAnimCommand`); an even byte is the low byte of a frame
address: it and the next byte go to `SetupObject::framePtr`, the third is the delay. The frame is read
by `SetupObj_BuildFrame` (C2:1C37) from `framePtr` in the bank in `framePtr+2` (default `$CA`,
script command `bank` for another). So every frame address a script names must be even: the frames
of banks C7 (`SetupFrames_C7`), CA (`SetupFrames_CA`) and DB (`SetupFrames_DB`), and the one address
a script names inside `BootData_Lz` (below). The set-up codec already refuses an odd `show` address
in its own layout; the ranges themselves must move by even amounts. The full rotate moved `BANK_C7`
by 553 bytes: the forced boss job ran a frame word's low byte as a command (crash at frame 1,877)
while the static check said `SHIFTED BUILD OK`.

**The form.** `align <range> <n>` in `db/seeds.txt` (docs/database.md, "Directives" and "Shifted
builds"): rotation candidates that keep every aligned range are preferred, then fill bytes in front
are left out or padding is inserted; shifted and `--mod` builds fail when a rule is broken (checked
against the layout map and the linked marker symbols). The current lines:

| Range | n | Why |
|---|---|---|
| `C7:C4F5-C7:FA22` | 2 | `SetupFrames_C7` |
| `CA:BE58-CA:FF70` | 2 | `SetupFrames_CA` |
| `DB:FCA0-DB:FF8A` | 2 | `SetupFrames_DB` |
| `C7:B480-C7:C1BD` | 2 | `BootData_Lz`: sprite script `anim_281` (a Wall Face eye) selects bank `$C7` and shows `$BE58`, the address of the first frame of the default bank CA; in bank C7 that is a byte of the compressed blob, drawn as a frame (a slip in the original). The script word (C1:7800, a `ptrfield`) follows the blob. Nothing in the code names that script (`$119`). The eye tables `WallFaceOverlay_LeftEyeFrames` / `_RightEyeFrames` (C2:EFF4, C2:F000, compared with `framePtr`) hold the same number as their third word, but there it stands for the empty frame CA:BE58 that sprite script 0 shows, and it follows bank CA (their first two words are `ptr16 bank=C7`) |

`SetupFrames_CA_Unused` has no reader and no rule.

**Other address arithmetic, searched in the whole generated source** (`and #$FFFE/$FE/$FFF0/$FFE0/
$FF00`, `bit #$01/#$0001`, `and/ora #$01`, `lsr`/`ror`/`xba` right after a load through a pointer or
from a ROM table, an 8-bit immediate stored as the high byte of a pointer):

| Where | What | Verdict |
|---|---|---|
| C2:1404 `SetupObj_StepAnimScript` | bit 0 of a script byte: command or frame address | the rule above (`align`) |
| C2:83B1 / C2:842E `WallFaceOverlay_MatchEyeLeft/Right` | `cmp` of `framePtr` with words of `WallFaceOverlay_*EyeFrames` | were numbers, a relocation gap: now `ptr16`, words 1-2 `bank=C7`, word 3 `bank=CA` |
| `TileAnim2_Setup`: `TileAnim2_FramePtrs+2,x - TileAnim2_FramePtrs,x`, `lsr`; `Map_LoadHeader`: end of the entity list minus `entityListPointer`, `lsr` x3 | differences of two pointers into one table or list: a length | safe: nothing is inserted inside a codec or typed range, and both move together |
| map piece stream (`lda [frameListPtr],y` / `[pieceDataPtr],y` then `lsr`), tile animation (`ror`), picture decoder (`lda (@block),y` / `lsr`), `lda [..]` / `xba` in the event, sound and set-up readers | data bytes (piece fields, pixels, operands), not addresses | not an address rule |
| `and #$F0` / `lsr` / `bit #$01` on stat tables, actor fields, flags (`Stats_Monsters+25`, `Window_EdgeTiles+1`, `Map_ScrollPresets`, ...) | values read from tables | not an address rule |
| `sbc #.loword(actors)` / `sbc palBuffers` / `sbc fxPalettes`, then `lsr` | RAM record or buffer index | RAM, does not move |
| `lda #$0E / sta Actor::frameStreamPtr+1` (C1 `Actor_LoadAnimFrameTiles`), `lda #$66 / sta irqVector+1` (boot) | high byte of a RAM address (OAM buffer, RAM code) | RAM, does not move |
| `inc pointer / bne / inc pointer+1` (map piece reader, tileset stream) | carry into the high byte | timing only (section "Timing differences") |
| bank-start reads `lda f:$BB0000,x` | page or bank base + computed offset | `fixed` areas and units (above); no page alignment rule was found |

No other reader that takes meaning from address bits was found: no DMA or HDMA table in ROM has to be
page aligned (DMA source addresses wrap only at a bank end, and an area never crosses a bank).

**Proof** (rotate build with the rules, `BANK_C7` cut after 224 bytes of `menu/naming.s` instead of
the whole 553-byte file): `SHIFTED BUILD OK`, `alignment ... 4 rule(s), 0 fix(es), 0 broken`;
`play_sword` 25,592 frames: video and apu identical, spc the 19 timing frames; the
forced boss job (warp 50): video, apu, apu writes and spc identical for 9,312 frames; spells job:
video/apu identical, spc 6 frames; Aegagropilon job: the same 4 video frames. Controls for the eye
tables: with their words left raw, a `BANK_C7`-only rotate diverged at frame 2,214 (the eye took
another script: `animScript` $2B / $2A, video from 2,903); with all three words typed as bank C7
the boss job had 56 isolated spc frames 1,862-2,265, also with a rotate of `BANK_C7` alone; with
the third word typed as bank CA it is identical ("Forced-state runs" above). Tests of the machinery: `--shift
pad=3,data=3` (odd insertions) keeps `SetupFrames_DB` even by leaving 1 byte out of the fill run at
DB:F82E; a test rule on C8:0340 with n=4 got 3 bytes of padding; a `--mod` tree with a 3-byte
shorter `Menu_Layouts` gets 1 byte of padding before `SetupFrames_C7`; forcing the old rotation
reports `alignment broken` and `SHIFTED BUILD FAILED`.

## Open

- **C7:6117** reads D3:0780, 8D80, 9B80, A180 and D180 with an index whose high byte is left in
  B: not pinned by a unit.
- **Run-on reads past units**: `Map_SpotsD00` ids $D40 and up would read the fixed C6:7D80.
  None seen. (`AttackAnim_ByMonsterType` with type ids above about $B3 reads
  `Anim_CharFrameLists`, which is in the same `unit` since it runs to D1:37CC.)
- **Zero words typed as pointers**: a `ptrfield` with a ROM bank types a zero word as a pointer
  to the bank start. The 160 zero words in the missile-script column of `Stats_Spells`
  (`ptrfield D0:2AAC ...`, bank D1) are written as `AttackAnim_CharChoice` and move with it.
  `Spell_LaunchMissiles` (C1:87AF) takes the word only after `Spell_SetupMissiles` accepted the
  spell's kind; that no spell with a zero word gets there was read from the code, not run, and
  the records were not checked one by one.
- **Classified by signature, not traced one by one**: no result of the job runs is untraced,
  but not every frame was traced to an instruction. One job of each timing kind was traced to
  where the two ROMs part ("Where the cycles come from"); the others carry the signature of
  their kind: the late HDMA frames (kind 3) by dumps (CGRAM only, colours from page 0 whose
  differing bytes are pointer cells; in full with a log of `HDMAEN` in eight short jobs), the
  sound snapshot frames (kind 1) by the SPC cycle count and identical port reads, the writes on
  the other side of a frame end (kind 5) by dumps of the frames around them, and the sound
  handshakes (kind 7) by equal writes and equal read values, or by the frame-end program counter
  in the upload poll loop.
- **The guard box read** ("Original stray reads"): a moved ROM can play differently where
  `SetupObj_TestGuardBox` reads `ncSourcePtr` or other RAM bytes that hold addresses; seen in two
  forced boss fights on the rotated ROM, not pinned. Whether unforced play reaches it is not
  determined.
- **Tileset runs past DF:FFFF**: five type 6 runs of the tile graphics lists 3, 7, 15 and 16 read
  their tail from E0:0000, which on this 2 MB HiROM cartridge is C0:0000 (up to `$AC0` bytes of the
  code at the start of bank C0, [formats/maps.md](formats/maps.md)). The rotate build moves that
  code, so those VRAM tiles differ in the shifted ROM. The recorded inputs show identical video;
  whether a map displays those tiles was not checked. On the ROM rotated by whole pages one frame of door `$112`
  shows them ("Rotation by whole pages").
- **Records used in two frame banks**: checked against the AI scripts (gap entry "The frame bank
  of the type records"): the clones and type changes of the scripts reach only `$00`-`$4F`
  targets and the records `$EA`, `$FB`, `$FC`, `$FE`, all from bank-D3 actors, and no record
  is read in both banks. Not run: a Shadow X entity spawned while `mapEntityMode` bit 7 is clear
  would keep `$D3` until `Entity_InitMonster` runs; the only map that spawns them (`$048`) was
  traced with `$D2`.
- **WRAM** (b7e0364 builds, "What is proven"): 7 bytes in 9 frames on play_blind, play_sword and
  status_screens with the rotate build (attract, the other menu inputs and the pad build have
  none): timing of the CC piece reader and the C8 tileset stream (see "Timing differences"),
  proven by instruction traces for both windows, 7F:D018 (frame 2,927, full rotate build only)
  included. The colour triple bytes of the window editor (original stray read). The
  `magic_forced` frames (kind 4) are classified by their pattern (pointer cells only at the best
  frame offset), not traced; neither are the 7 single pad frames of that input.
- **Timing model.** The explanations of the timing frames rest on the emulator's model: when it
  advances the SPC700, where it starts a DMA or HDMA, how long the CPU waits for an interrupt
  and what each instruction costs. None of it was checked on a console, and the instruction
  chains have the gaps listed under "Where the cycles come from".
