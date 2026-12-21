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
python tools/build.py --build-dir build/reloc-pad \
    --shift pad=16,data=16,cdl=build/emu/coverage/merged.cdl           # 16-byte insertions where a bank has room

# 3. run both ROMs with the same input and compare frame by frame (video, apu, spc channels)
python tools/emu/compare.py --a baserom.sfc --b build/reloc-rot/som.sfc \
    --inputs tools/emu/inputs/play_sword.inp --frames 25592 \
    --wram-exclude build/reloc/wram_exclude.txt --keep

# 4. the WRAM channel: classify every differing WRAM byte of every frame
python tools/emu/wramptr.py decl --out build/<name>/wram_ptrs.tsv
python tools/emu/wramptr.py record --rom baserom.sfc --inputs tools/emu/inputs/play_sword.inp --out build/<name>/a.wd
python tools/emu/wramptr.py record --rom build/reloc-rot/som.sfc --inputs tools/emu/inputs/play_sword.inp --out build/<name>/b.wd
python tools/emu/wramptr.py classify --a build/<name>/a.wd --b build/<name>/b.wd \
    --map build/reloc-rot/shift-map.tsv --decl build/<name>/wram_ptrs.tsv \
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
  - the high byte alone of such an address whose low byte has been overwritten since (an 8-bit
    push over it: 7E:05C6, frame 999 of play_sword);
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
| field | loaded from a pointer field or table of bank B; with the emulator's ROM-read log, also a load whose runtime reads all land on pointer fields (banks: all of theirs). An indexed table read (`lda f:T,x`, `lda T,y`) takes the banks of all pointer fields of the same size that follow each other from the field it starts at (up to 8 banks within $1000 bytes): `tilesetStreamPtr` 7E:0010, loaded at C2:A078 from a list of 3-byte entries whose words point into C8 |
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

## What is proven

On the current tree:
- the default build gives MATCH (`--strict-assets`: 377 codec ranges, 0 from the ROM);
- lint ends `lint: 0 error(s), 0 warning(s)`;
- `--mod` without changes gives the base SHA-1 (`MOD BUILD OK ... (identical to baserom.sfc)`).

**Rotate build** (`--shift rotate`): 848,591 bytes moved, static check OK, 0 unexpected bytes,
`alignment ... 4 rule(s), 0 fix(es), 0 broken`. Compared with the original (the video, apu and
spc columns of play_sword, status_screens and status_party were run on the current rotate
build; those of attract and play_blind on the build before the two fixes that the job runs
below led to, which differs from the current one in 20 bytes, the fixed words; the newgame and
sword inputs are the first 7,649 and 13,592 frames of play_sword; the WRAM column comes from an
earlier rotate build; status_party starts from a battery file, `compare.py --sram
build/emu/states/party3w.srm`):

| Input | Frames | video | apu | spc | WRAM: frames with unexplained bytes |
|---|---|---|---|---|---|
| attract | 12,000 | identical | identical | identical | 0 |
| newgame | 7,649 | identical | identical | 19 frames in 1,875-2,946 (timing, below) | 9 |
| sword | 13,592 | identical | identical | the same 19 frames | 9 |
| play_blind | 19,649 | identical | identical | the same 19 frames | 9 |
| play_sword | 25,592 | identical | identical | the same 19 frames | 9 |
| status_screens | 15,156 | identical | identical | the same 19 frames | not run |
| status_party | 3,106 | identical | identical | identical | not run |

The 9 frames are the same on every input: 1,872, 1,875, 1,889-1,890, 2,919, 2,923, 2,927,
2,930-2,931; 7 bytes (7E:0000, 0001, 0002, 0004, 0008, 0014, 7F:D018). They are timing (below).

**Pad build** (`--shift pad=16,data=16,cdl=merged.cdl`). An area that has room for some but not
all of its insertions takes the ones that fit (address order), so every area with any room is
shifted: C1, 02, C8, CA, D2, D3, D9, DB and DC (57 insertions of 16 bytes), 291,223 bytes moved,
static check OK, `alignment ... 4 rule(s), 1 fix(es)` (one fill byte left out at DB:F82E). The
other areas have no free byte at all. (The video, apu and spc columns of play_sword are from
the current pad build; attract is from the build before the zero-word fix below, the WRAM
column from an earlier one.)

| Input | Frames | video | apu | spc | WRAM: frames with unexplained bytes |
|---|---|---|---|---|---|
| attract | 12,000 | identical | identical | identical | 0 |
| play_sword | 25,592 | identical | identical | identical | 0 |

**Data-only pad build** (`--shift data=16,cdl=merged.cdl`, insertions only in front of data
ranges, 50 insertions in the same 9 areas, 293,648 bytes moved, static check OK). An earlier
build of this kind gave play_sword video, apu and spc identical and WRAM 0 frames with
unexplained bytes; the current one was not run in the emulator.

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
  (D1:05C0-2040) now runs to the end of `AttackTable_TypeE0` (D1:05C0-37CC), so the biased
  addresses and their tables keep their distance. The rotated ROM changed in exactly those 18
  bytes; the job is then identical in video and apu for 7,000 frames (spc differs in 5 frames,
  78-117, not traced). The +$B / +$D words were typed from the code that reads the column
  (`Actor_LoadAttackRecord`, actors past the three characters), not from a run: the traced
  actor was a character, which takes its frame list from `Anim_FrameListPointers`. After the
  fix no word of the columns +2, +5, +7, +$B, +$D of the 256 records is a number other than
  `$FFFF`.

### Jobs run on both ROMs

The recorded inputs execute under a third of the code. To compare code they do not reach, jobs
of `tools/emu/jobs.py` (a door, an event, a spell cast, a weapon, a landing from the flight, or
a boss fight with poked state, each started from a save state) were run on the original and on
the rotated ROM, with the per-frame hashes of the video, the writes to the sound CPU, the sound
chip state and the map number compared. A save state cannot be carried from one ROM to the
other (it holds return addresses and stored pointers), so each ROM got its own states, made by
the same steps from the same inputs. The field NMI trampoline that a job writes is taken from
the layout map of the shifted build (`jml $00:C0A8` in the original, `$00:C070` in the rotate).
The jobs were picked from the existing job lists in the order in which their coverage logs add
code that the recorded inputs do not execute.

103 jobs ran, 242,100 frames on each ROM: 40 events, 32 doors, 13 forced boss fights, 9 spell
jobs, 5 landings and flights, 2 weapon jobs, a save over an existing file and one mixed test
job. Together with the recorded inputs their original-ROM runs execute 152,909 of the 190,897
code bytes (80.1 %; the recorded inputs alone 58,355, 30.6 %).

| Result | Jobs |
|---|---|
| video, apu and spc identical in every frame | 80 |
| a relocation gap (the two entries above); identical in video and apu after the fix | 2 |
| only spc differs, in 1 to 129 single frames | 11 |
| apu differs in 11 consecutive frames, then equal again | 1 |
| video differs in single frames, apu identical | 9 |

- The first 47 jobs ran on the rotated build before the two fixes and the other 56 on the build
  between them; the current build differs from those in 20 and 18 bytes (the fixed words). Only
  the two jobs that showed the gaps were run again on the fixed builds.
- **apu, 11 frames** (event `$420`, frames 160-170): the running hash of the writes and the
  write count are equal again from frame 171 on, so both ROMs send the same bytes in the same
  order; during a transfer to the sound CPU, which waits for its replies, the same writes fall
  into different frames. spc differs in 21 frames of the same job.
- **video, single frames** (not traced to an instruction): four landings (67, 5, 92 and 7
  frames out of 5,000 each, longest run 4 frames), event `$423` (5 frames: 472, 479, 528, 535,
  549), and four forced boss fights of 10,500 frames (type `$71` map `$115`: 3 frames; `$6A` map
  `$1E9`: 1; `$5E` map `$16C`: 34, six frames apart; `$78` map `$0F4`: 3). In every one the
  writes to the sound CPU are identical in all frames and the picture is equal again in the next
  frame or a few frames later, which a wrong pointer that is kept in RAM does not do (both gaps
  above differed for hundreds of consecutive frames). One landing was run again on the current
  build with memory dumps: it then differed in 1 frame instead of 5, and at the end of that
  frame and of the frames before and after it VRAM, CGRAM and OAM were byte-identical in both
  ROMs, so the difference is in what was drawn during the frame, not in the data. That fits the
  mid-frame register timing of "Timing differences" below, but it is not proven for these
  frames: no instruction was named, and the frame set changing between two runs of the same
  job is itself unexplained.
- **spc only** (not traced): the frames are isolated, video and apu are identical; the same
  remark applies.
- Three runs differed from the original from the first frames on, in a pattern that repeats
  every 24 frames, with equal instruction traces and equal VRAM, CGRAM and OAM where those were
  taken; the same jobs were identical in those frames when run again. The cause is in the
  comparison set-up, not in the ROM, and was not found. Such runs are not counted.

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
symbol). That changes bytes, so it cannot be done in a byte-identical tree.

## What it covers and what it does not

- **Coverage.** Only code and data that the inputs exercise are proven at run time.
  - The database knows 190,897 bytes of code in the ROM.
  - attract, newgame, sword and play_blind together execute 47,159 of them (24.7 %); with the
    two status-screen inputs 58,355 (30.6 %); with the 103 jobs run on both ROMs ("Jobs run on
    both ROMs") 152,909 (80.1 %). The three forced jobs of "Unreferenced labels and
    forced-state runs" are not in that figure.
  - The same inputs read 303,963 of the 1,906,255 non-code bytes as data (15.9 %).
  - The figures come from the emulator CDL logs. play_sword extends sword and has no separate
    log.
  - Code that no compared run executes is checked statically only. That is 19.9 % of the code,
    among it most of the shop and ring menus, the full-screen menus other than the status and
    weapon-skill screens, and the 11.3 % that no emulator run has reached at all.
- **What the static check sees.** It sees every operand and every pointer field the database
  knows about. It cannot see a pointer that nobody marked:
  - a raw 16-bit immediate used as an address;
  - a pointer inside a codec binary whose codec does not report it;
  - an address computed by arithmetic from a bank start.

  Those are what the runtime check finds.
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

## Control flow checked

- **PLP with an unknown pushed state** (21 sites, not 22: 7E:9361, 9648, A8D3, A992, A994, B968,
  BA1E, C412, C44B, C4A7, C4D9, C538, C580, CA53, CB54, D5B2, C0:645E, C1:00F6, C1:26F8, C1:279C,
  C1:4CBD): each is followed directly by RTS/RTL/PLP, or by a REP/SEP within at most 7
  instructions with no width-dependent immediate in between. At run time, all 6,878 executed
  width-dependent immediates (merged coverage) were decoded with the M/X the CPU had: none
  disagrees.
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
never execute.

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
Fx definitions, so three forced jobs ran on the base ROM and on a shifted ROM (an earlier
rotate build; not re-run on the current one) (power-on with
`build/emu/states/party3w.srm`, `load_slot1.inp`, the partyF pokes as late pokes, the jobs.py
event-VM warp; a savestate cannot be shared between two ROMs). Per-frame video, apu (port
writes) and SPC hashes compared:

| Job | Frames | video | apu | spc |
| --- | --- | --- | --- | --- |
| boss, warp 50 (map $0A6, set-up boss, `fight` profile, hp cuts) | 9,312 | identical | identical | identical (56 isolated frames 1,862-2,265 before the eye-table fix, below) |
| spells, warp 706 (map $169, `cast2`, 30 casts) | 14,312 | identical | identical | 6 isolated frames (5,939, 7,178, 7,836-7,838, 14,220): timing, below |
| Aegagropilon area, warp 644 (maps $06F, $076, `fight`) | 12,812 | 4 isolated frames (8,841, 8,846, 8,858, 8,876) | identical | identical |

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
- **Single-frame differences in the job runs**: nine jobs differ in single video frames and
  eleven in single spc frames ("Jobs run on both ROMs"); none of them was traced.
- **Tileset runs past DF:FFFF**: five type 6 runs of the tile graphics lists 3, 7, 15 and 16 read
  their tail from E0:0000, which on this 2 MB HiROM cartridge is C0:0000 (up to `$AC0` bytes of the
  code at the start of bank C0, [formats/maps.md](formats/maps.md)). The rotate build moves that
  code, so those VRAM tiles differ in the shifted ROM. The recorded inputs show identical video;
  whether a map displays those tiles was not checked.
- **Records used in two frame banks**: an AI spawn or transform (`aiActionArgs`) can give a
  cloned monster (frameBank $D3) a type of $80 or more; such a record's +2 word would need to
  be valid in both D2 and D3. Not checked against the AI scripts.
- **WRAM: 7 bytes in 9 frames** (the same on newgame, sword, play_blind and play_sword; attract
  and the pad builds have none): timing of the CC piece reader and the C8 tileset stream (see
  "Timing differences"). Proven by instruction traces for both windows, 7F:D018 (frame 2,927,
  full rotate build only) included.
- **Timing model.** The explanations of the SPC and WRAM frames rest on the emulator's model:
  when it advances the SPC700 and where it starts a DMA. Neither was checked on a console.
