# Modding: building a changed game

The disassembly decodes almost all of the ROM's data into editable text and pictures (the codecs
in `tools/formats/`, index in [formats/README.md](formats/README.md)). The normal build only
proves that the decoding is exact: it uses a codec's output only when it is byte-identical to the
ROM. `python tools/build.py --mod` builds a game from an *edited* asset tree.

Contents: [Quick start](#quick-start) · [Extract and edit](#extract-and-edit) ·
[Build](#build-with---mod) · [The report](#the-report) · [What can grow](#what-can-grow-and-what-cannot) ·
[How references follow](#how-references-follow-an-edit) · [Checksum](#the-header-checksum) ·
[Testing in the emulator](#testing-in-the-emulator) · [Limits](#limits) ·
[Proof](#proof-edits-in-the-emulator)

## Quick start

```
python tools/build.py --build-dir build/mine --strict-assets        # once: extracts assets/, prints MATCH
cp -r assets build/mine/assets-edit                                 # work on a copy (optional); the copy takes .extracted/ along: keep it
# ... edit files under build/mine/assets-edit ...
python tools/build.py --build-dir build/mine-mod --mod --assets build/mine/assets-edit
python tools/emu/run.py --rom build/mine-mod/som.sfc --inputs tools/emu/inputs/newgame.inp --shot-every 300
```

Everything under `assets/` and `build/` is game content and stays out of git (both are in `.gitignore`).

## Extract and edit

The first build extracts every codec's files into `assets/` (the build writes any file that is
missing, and after a codec change replaces the files you did not edit, see
[When the tools change](#when-the-tools-change-under-your-edits); an edited file is never
overwritten; `python tools/formats/<codec>/cli.py extract` does it by hand). What is where:

| Change | Files | Format page |
|---|---|---|
| dialogue, story text | `assets/event/c9/*.evs`, `assets/event/ca/*.evs` (`text "..."` lines) | [event-script.md](formats/event-script.md), [text.md](formats/text.md) |
| monster, weapon, armour, spell, item stats | `assets/tables/*.tsv` | [tables.md](formats/tables.md) |
| tiles, fonts, sprites (indexed PNG; the PNG palette is ignored) | `assets/gfx/**/*.png` | [graphics.md](formats/graphics.md) |
| colours | `assets/gfx/**/*.pal.txt` (R,G,B 0..31) | [graphics.md](formats/graphics.md) |
| packed pictures | `assets/gfx/packed/*.png` (`mh_*`: mask-and-history; `lz_*`: recompressed by the `lz` codec too). Not `assets/lz/*.bin`: those bytes are built from the pictures, and a `--mod` build refuses an edit there | [lz.md](formats/lz.md) |
| maps: pieces (metatile rectangles), frames, entities, doors | `assets/maps/pieces/NNN.json`, `assets/maps/maps/NNN.json` | [maps.md](formats/maps.md) |
| actor animation and effect scripts | `assets/anim/scripts_v2.txt` | [animation-scripts.md](formats/animation-scripts.md) |
| AI, object set-up, boss action scripts, sprite frames | `assets/vm/`, `assets/setup/` | [ai-scripts.md](formats/ai-scripts.md), [action-scripts.md](formats/action-scripts.md) |

`python tools/formats/<codec>/cli.py verify` checks that a codec still reads its own files.

## When the tools change under your edits

Your tree remembers what was extracted into it (`.extracted/` at its top; copy it along with the
tree). After a `git pull` that changes a codec, the next build re-extracts every file you did not
edit and keeps every edited file that the codec still reads the same way. An edited file that the
codec now writes differently stops the `--mod` build:

```
asset tree build/mine/assets-edit does not fit the codecs any more:
  1 file(s) edited since extraction, which the codecs now extract differently (...):
      setup/actions_v2.txt
  Nothing was changed in those files. Then one of:
    python tools/assettree.py migrate --assets build/mine/assets-edit   ...
MOD BUILD FAILED: the asset tree needs migrating; no ROM was written
```

`python tools/assettree.py migrate --assets DIR` merges your edits onto the new extraction (a copy of
the original goes to `.extracted/backup/`); where an edit and the codec change touch the same lines
it writes the merged text with conflict markers to `.extracted/merge/` for you to resolve, then
`python tools/assettree.py adopt --assets DIR FILE`. `reextract FILE` drops an edit; `status` lists
what differs. A tree extracted before these records existed cannot tell an edit from an old format:
the `--mod` build lists every differing file; `reextract` the ones you did not edit and `migrate`
the others.

## Build with `--mod`

```
python tools/build.py --build-dir build/<name> --mod [--assets DIR]
```

- Runs every codec's build step on the asset tree (`assets/`, or `DIR`) with the environment
  variables `SOM_ASSETS=<tree>` and `SOM_MOD=1`. A codec that cannot build the tree stops the
  build with its message (there is no fallback to the ROM: an edit is never dropped silently).
- Takes every built file as it is. A range whose bytes equal the ROM is used as in the normal
  build; a range that differs is *changed*, in content, size or both.
- Lays out the ROM: each memory area (one per ROM bank, `fixed` files start their own) is filled
  in order, so everything after a range that grew or shrank moves, and the free space at the end
  of the area absorbs the difference. Every reference the database knows as symbolic (labels,
  pointer operands, pointer tables, pointer fields in data and codec ranges) follows the link.
- Recomputes the SNES header checksum, writes `<build>/som.sfc` and prints the report.
- Does not compare the SHA-1; prints `MOD BUILD OK` (with "identical to baserom.sfc" when no
  edit is present) or `MOD BUILD FAILED` with the reasons. On failure no ROM is left behind.

Use a build directory of its own for modified builds: the codec outputs under `<build>/assets/`
are thrown away and rebuilt whenever `--assets` names another tree (some codecs cache by file
time), and the normal build of the same directory would then rebuild everything.

The normal build is not affected: without `--mod` the codec steps run without `SOM_ASSETS` and
`SOM_MOD` (even if they are set in the shell), and the ranges of an edited codec come from the ROM
slice, with one summary line (`warning: 10 codec range(s) come from the ROM because the asset tree
is edited (misc: menus_v2.txt); build the edits with --mod`); `--strict-assets` refuses it
(`MISMATCH: --strict-assets and 10 codec range(s) could not be used`). So a modified tree can never
produce a build that claims `MATCH` with your edits in it. A codec range that differs from the ROM
while its codec's files are *not* edited, a built file that is missing, a failed codec step of an
unedited codec and an extraction conflict stop every build (`BUILD FAILED`): those are tool bugs
or a tree that needs `tools/assettree.py migrate`, not edits.

## The report

```
changed ranges: 1
  EventScripts_High            CA:0000-CA:B57C  46460 -> 46470 bytes (+10), now at CA:0000; edited part CA:0C48-CA:0C48 -> 10 bytes
areas with changes (bytes free at the end of the area, before -> after):
  BANK_CA         : 144 -> 134
unchanged codec ranges that moved: 3: CA:B57C -> CA:B586 (+10), CA:BE00 -> CA:BE0A (+10), CA:BE58 -> CA:BE62 (+10)
boot program: 22227 bytes assembled, compressed into C7:7C00 (14436 bytes)
header checksum: $51FC -> $4CD7 (complement $B328)
MOD BUILD OK: build/modbuild/b/som.sfc, 1 changed codec range(s), SHA-1 a9f95549...
```

- One line per changed range: name (the manifest label), original range, old and new size, the
  address it now starts at (from the link; `(moved)` when it differs), and either the number of
  differing bytes (same size) or the edited part (the bytes between the common beginning and the
  common end of old and new, pointer words not counted).
- The areas touched: free bytes at the end of the area before and after, and how much was taken
  from padding runs inside it.
- The codec ranges that did not change but moved, with the distance.
- Warnings: a pointer the edit set to something that is not a ROM address; ranges that moved
  although nothing in the database refers to them (see [Limits](#limits)).

## What can grow and what cannot

**Same-size edits work everywhere**, `fixed` areas included: nothing moves. Most edits are of
this kind: stats, colours, tiles, a word replaced by one of the same encoded length.

**Size changes** need two things:

1. **The codec must accept them.** Under `SOM_MOD=1`:
   - `event`: a script block (`C9:0000`, `CA:0000`) may grow past its range; a shorter block is
     still padded with zeros to the range (nothing moves). The text tables keep their size.
   - `anim`: each range may end early or run on past its end, unless it runs into the next range
     of the codec (the assembler then reports a byte written twice).
   - `lz` (the pictures `gfx/packed/lz_*.png`): a blob that recompresses shorter is padded with
     `$FF` to its slot (nothing moves); one that recompresses longer grows.
   - `gfx`, the pictures `gfx/packed/mh_*.png`: a stream that packs longer grows and one that packs
     shorter shrinks. Tested on `SetupGfx_Entry12` (DB:7750): +3, +16 and -625 bytes built, and every
     pointer after it follows; +3012 is refused, `BANK_DB` has no room.
   - `maps`: pieces and tilesets may change size *inside* the codec's ranges: the codec lays the
     piece stream out anew and rewrites the piece table and the bank words. The ranges themselves
     keep their size (they are `fixed`), so a map edit only fails when the stale bytes behind the
     piece stream are used up (`piece area A: N bytes, room for M`).
   - `setup`: a range may grow or shrink (an action list or script made longer or shorter); the
     build step writes each range from its start to where its assembled bytes end. Lists, scripts
     and the records, action tables and constant-pool tables that point at them follow, because the
     codec writes those words as labels and reports them as pointer fields. Tested: one Mantis list
     one byte longer (`actions_a` +1, built, one padding byte of `BANK_02` taken, the pool and the
     record table follow) and one byte shorter. The constant pool `DC:E000` lies in a `fixed` file, and
     the graphics entries follow the record table `D0:BC34` without a gap (the build step refuses the
     overlap), so these two cannot grow.
   - `misc`: a range may end early (`Hud_FrameRows` made 2 bytes shorter: built, what follows moves
     -2); one that grows past its end is refused (`a table grew past the end of its range`).
   - `sound`: songs and samples may change length inside the codec's ranges, which keep their size:
     the codec lays them out anew (rules and room: [sound.md](formats/sound.md), "Editing rules").
   - `tables`, `gfx` tiles and palettes, `vm`: fixed-size records and blocks; their build steps
     refuse a size change.
   - The boot program (assembled from the database, compressed into `C7:7C00`): when it
     compresses to more bytes than its slot, the build starts again with the slot grown.
2. **The place must be movable and have room.**
   - Not in a `fixed` file of `db/modules.txt`. These are addressed as bank start + computed
     offset, so nothing in them may move: the header and vectors `C0:FFB0`, the sound blobs
     `C3:06C8-C4:FFFF`, world map tiles `C6:0000-4000`, the world map `C6:7D80-C7:5000`, the
     tile animation tables `C8:0400-0800`, the tileset stream `CB:0000-CC:0900`, map pieces
     `CD:0000-CF:FE00`, weapon/effect sprite tiles `D4`, the sprite tile pools `D5:0000-D9:FC00` and
     `DA`, bank `DC` up to `DC:F927` (map tiles, constant pool, title pictures) and the map tiles
     `DD:0000-DF:FFFF`. `DC:FC05-DD:0000` and `D9:FFE0-DA:0000` are pinned the same way by
     `align ... $10000` lines in `db/seeds.txt`. The reasons are in the comment at the top of
     `db/modules.txt` and in [relocation.md](relocation.md#areas-that-stay-fixed).
   - Not inside a `unit` (`db/seeds.txt`): a range that moves only as one piece.
   - The area must have room: free space at its end, then `$00`/`$FF` padding runs inside it that
     end a file or are followed by code (the runs the shifted build always may take; it also takes
     the unread runs of `db/unread_fill.txt`, `--mod` does not). Almost every bank
     is full. Free space today (bytes at the end of the area + usable padding): `BANK_CA` 144,
     `BANK_DB` 17 + 209, `BANK_C1` 0 + 110, `BANK_02` 0 + 31, `BANK_D3` 32, `BANK_C8` 32 (the
     area `BANK_C8` holds no range whose codec accepts a size change). The `fixed` areas `BANK_D8`
     (52) and `BANK_DA` (94) end in free bytes too, but nothing in them may change size. Every
     other area has none, so growth there must be paid for by shrinking something
     else in the same area (an edit may remove bytes too, for example an unreferenced script; the
     codec reports which ones are unreferenced). A `--mod` build that does not fit prints the
     room of the area (`free: N at the end of the area + M in padding runs`).
     `python tools/modbuild.py --room` prints these figures for every area from the current tree.

A size change that breaks one of these rules stops the build:

```
error: TitleLogo_Lz (DC:E800-DC:F02F, db/assets/lz.txt:27): size change of +19 bytes in area BANK_DC, but the file
       data/graphics_dc.s is `fixed` in db/modules.txt (its contents are addressed by computed offsets, see the
       comment there): an edit here must keep the range at 2095 bytes
error: area BANK_C7 has no room: the changed ranges (TitleFont_Lz +28) need 28 more byte(s); free: 0 at the end of
       the area + 0 in padding runs = 0
MOD BUILD FAILED: 1 problem(s); no ROM was written
```

## How references follow an edit

The build knows a changed range only as old bytes and new bytes. For everything that points
into it, it needs to know where the old byte ended up:

- **The codec's own pointers.** A pointer word inside a codec range that points into a range of
  the same codec (the event script table, the anim label words, the map piece table) was written
  by the codec for its new layout: it becomes `Label+N` of the range it points into, with `N` from
  the new value. The same holds for a pointer another codec changed because it asked this codec
  for its labels (the `tables` codec writes anim script addresses). These pointers also tell where
  the targets went (old offset -> new offset).
- **The codec's interior labels** (`db/assets/labels/<codec>/labels.txt`, codecs `misc`, `setup`,
  `anim`): the build assembles the codec's texts from the edited tree with the same label providers
  that write those files (`tools/formats/codeclabels.py`), and each text label gives the old and the
  new position of the bytes it names. Labels inside the edited part are placed this way too.
- **Everything else** (code operands, pointer tables, pointer fields of other codecs) holds an
  address in the original layout. Its target is mapped: before the edited part an offset stays,
  after it it moves by the size change, a target the codec's own pointers place is placed there.
  `Label+N` operands are rewritten with the new `N`. An operand that points into a codec range is written against the
  nearest label at or before its target inside the range (an interior label: `#.loword(Menu_SliderTrackBlock)`,
  the shop message immediates `#.loword(...)` of bank D9), so a sub-table that moves inside an edited
  range is followed through its label.
- A reference to the start of a picture (`lz`, `gfx`) stays at its start, also when its first bytes
  change.
- Any other reference, label or pointer field that lands *inside* the edited part, where no codec pointer
  says where it went, stops the build (`... points into the edited part; its new position is
  unknown`). For a same-size range whose own pointers show no movement the edit is taken as made
  in place (a stat changed inside a record), and offsets are kept.

## The header checksum

The SNES header at `C0:FFB0` (HiROM) holds a 16-bit checksum at `C0:FFDE` and its complement at
`C0:FFDC`. The header is raw ROM bytes in the source, so the normal build reproduces the original
values. After a modified build has been linked, `tools/modbuild.py` (`fix_checksum`) sets the two
words to `$FFFF`/`$0000`, adds up every byte of the 2 MiB image modulo `$10000`, and writes the sum
and its complement. On the unmodified ROM this gives the stored `$51FC` / `$AE03` again (the build
of an unedited tree reports `$51FC -> $51FC`). Emulators and flash carts that check the header
accept the result; the game itself never reads it.

## Testing in the emulator

The harness ([emulator-harness.md](emulator-harness.md)) runs headless and silent:

```
python tools/emu/run.py --rom build/<name>/som.sfc --inputs tools/emu/inputs/newgame.inp --shot-every 100 --name m1
python tools/emu/compare.py --a baserom.sfc --b build/<name>/som.sfc --inputs tools/emu/inputs/newgame.inp --keep
python tools/emu/run.py --rom ... --inputs tools/emu/inputs/play_sword.inp --watch 7EE780:4,7EE784:2   # RAM values per frame
python tools/emu/run.py --rom ... --inputs ... --frames N --dump-wram-at N                          # all of WRAM at frame N
```

`compare.py` gives the first differing frame per channel; with `--keep`, the two `frames.tsv` files
give every differing frame. A good test: the edit shows where it should (screenshot, RAM value,
APU writes), every other difference is explained by it (the frames the edited text or picture is on
screen; a longer text delays what follows by one frame per character; a moved range changes RAM
cells that hold its address), and the attract mode (no input) is identical unless the edit is on
screen there.

## Limits

- **The build is as right as the database's pointer knowledge.** A reference the database does
  not know (a raw immediate, a pointer inside a codec binary that its codec does not report, an
  address computed from a bank start) keeps the old address when its target moves, exactly as in
  a shifted build ([relocation.md](relocation.md)). The report warns about moved ranges that
  nothing in the database refers to; that is where such a pointer is most likely. Same-size edits
  are never affected. The static check of the shifted builds (every symbolic field against its moved
  target) runs on `--mod --shift rotate`, which builds the edited tree and moves it besides. Play that ROM and the one of `--mod`
  alone with the same inputs: a pointer that nobody told the build about shows as a difference (below).
- **A bank byte of its own does not follow.** Where the game keeps the bank of a pointer in a byte
  apart from the address word, the word follows the link and the bank byte is what the codec's text
  says: the 45 graphics entries at `D0:BC52` (bank at +0, address at +2; `setup/palettes.txt`) are such
  a case. No edit can make it wrong today: every memory area lies in one bank, starts at its
  address and refuses growth past its end, so a blob never leaves its bank. `--move` must not be used on such a blob. If a
  layout ever puts a blob in another bank, those bytes need to be made symbolic first.
- Size changes only where the codec allows them ([above](#what-can-grow-and-what-cannot)). The `vm` and
  `tables` codecs keep fixed sizes, `misc` ranges can only shrink, and maps, songs and samples are laid
  out anew inside ranges that keep their size.
- Growth needs free space in the same bank: almost none is free. Nothing is moved to another bank
  unless you ask for it with `--move`.
- The ROM can be made larger and whole source files moved to the new banks with `--expand` and `--move`
  ([database.md](database.md#a-larger-rom)); the files whose bank the game holds in a number or a
  16-bit table are refused or listed.
- `--mod` does not go with `--write-src` or `--no-assets`, nor with `--shift rotate=256` or `keep=`: what follows a changed size moves by another distance.

## Proof: edits in the emulator

Built with `--mod` from scratch copies of `assets/` (2026-12-20), run headless; frame numbers
are from power-on. "Identical" = video, APU writes, SPC RAM and WRAM (outside the stack page) equal
for the whole input.

| Edit | Build report | Seen in the emulator | Everything else (compare.py against the original) |
|---|---|---|---|
| **a.** same-size text: event `$400` (opening story), one 5-letter word replaced by another of the same length | `EventScripts_High` CA:0000, same size, 4 bytes differ | newgame frame 1600: the edited line | newgame: video differs only in frames 1488-1794 (that text box on screen), WRAM 1470-1506 (the line being drawn); APU, SPC identical. attract identical |
| **b.** longer text: two words inserted into one line of event `$400` (+10 bytes) | `EventScripts_High` 46,460 -> 46,470 (+10), edited part = insertion at CA:0C48; `BANK_CA` free 144 -> 134; `CA:B57C`, `CA:BE00`, `CA:BE58` moved +10 | newgame frame 1700: the longer line | newgame: video 1548-1794 (the longer line), then the picture equals the original **10 frames later** (one frame per added character) through the story; in the bridge scene (5400-6934) the input script's button presses land at other moments of the delayed scene (same dialogue, other animation phase); from 6935 video identical again. APU writes differ only 4173-4182 and 5302-5349 (the same commands, 10 frames later); WRAM also holds the event VM pointer (+10). attract identical |
| **c.** stat: Rabite (monster `$00`) HP 20 -> 77 | `Stats_Monsters` D0:1C00, same size, 1 byte | play_sword frame 13892, actor slot 3 (`7E:E600`): type `$00`, level 1, `$182` HP `$0014` -> `$004D`, `$184` max `$0014` -> `$004D` (slots 4, 5 the same) | newgame and attract identical (no Rabite before frame 7649) |
| **d1.** tile: dialogue font glyph "a" -> a filled block | `Gfx_DialogueFont` D2:DC00, same size, 6 bytes | newgame frame 1600: every "a" a block | newgame: video and WRAM differ exactly in the frames with dialogue on screen (1498-1795, 1942-2304, ...); APU, SPC identical. attract identical |
| **d2.** palette: `D2:DB80` colour 2 (white) -> red | `Pal_WindowColourSets`, same size, 2 bytes | newgame frame 1600: the story text red | newgame: video/WRAM in the text frames only; APU, SPC identical. attract identical |
| **d3.** LZ picture: title font (`lz_C7C1C0`) glyph "A" -> a block | `TitleFont_Lz` C7:C1C0: recompressed shorter than its 821-byte slot, padded with `$FF` (802 bytes differ) | title screen (attract 1000, 4500): a block in place of every "A" | attract: video differs while that text is on screen (630-4201, 4219-5767, 6529-10100, 10118-11666), identical in between (logo); APU writes 26-52 only (the boot program's decompression takes another number of cycles: the same writes in other frames), SPC RAM from 26 (the same shift on the sound CPU's clock), WRAM from 21 (the decompressed font) |
| **d4.** packed picture that grows | title font with noise: +28 bytes in `BANK_C7` -> **refused**, no room; title logo `DC:E800` +19 -> **refused**, `fixed`; `SetupGfx_Entry05` (`gfx/packed/lz_DBD1FA.png`, 5 pixels changed) 1612 -> 1626 (+14) -> built, `BANK_DB` 17 -> 3, 16 ranges moved +14, no warning. In the built ROM the address words of the `D0:BC52` entries 35, 39 and 43 are `$D854`, `$D997`, `$D854`: the moved `SetupGfx_Entry35`, `SetupGfx_Entry39` and `SetupGfx_Entry35`; all 45 entries equal their labels, the bank bytes are unchanged (`$DB`) and right, and the twelve words at `D0:BB0C` are +14 | no script unpacks entry 5 itself, so the edited picture is never on screen. The moved ones are: entry 39 (types `$59`, `$68`), entry 35 (`$6A`, `$7C`); boss jobs `bosses2_t59_m122_f0_s1`, `bosses2r_t68_m04F_f0_s1`, `bosses2_t6A_m1E9_f0_s2`, `bosses2_t7C_m1E8_f0_s1`, the first 3,000 frames each, read every byte of both streams | newgame (7,649 frames) and attract (12,000) identical, all of WRAM included; the four boss jobs identical in video, APU, SPC, VRAM/CGRAM/OAM and sound port reads. Negative control, the same ROM with the three words put back to the old addresses: video differs in all four (157, 380, 2,906 and 2,906 frames), and not in a fifth job without these entries (`bosses2_t57_m104_f0_s1`) |
| **e.** map: piece `$007` (map `$080`, where the hero first gets control), row 31 cells 22-23 `$AC` -> `$18` | the maps codec lays the piece stream out anew: `MapPieces_*` CD:0000, CE:0000, CF:0000 same size, most bytes differ; nothing moves | newgame frame 7640: the two cells show the other metatile | newgame: video from 6972 (map `$080` on screen); SPC 13 single frames during that map load (timing); WRAM at 2376-2378 and 3408-3413 one byte, `7E:001D` (`$7C` -> `$7E`, the low byte of the piece read pointer: the piece moved 2 bytes), and from 6948 on. attract identical |
| **f.** animation script: `sound $8B $0F` added to `anim_t20.00.up` (D1:5C02), the unreferenced script `unref_5DF9` (5 bytes) removed to make room | `Anim_Scripts` 38,145 -> 38,143 (-2), `BANK_D1` free 0 -> 2; the anim codec rewrote its tables (`Anim_CharAttackTables`, `Anim_MonsterTables`), the tables codec its script columns (`Stats_Spells`, `Stats_Items`); the graphics ranges after it (`D1:F118`, `D1:F5B0`, `D1:F600` in the layout of that build) moved -2. Without the removal (+3): **refused**, `BANK_D1` has no room | newgame: 5 more APU writes (the sound command) each time the animation plays: frames 1896, 2403, 2937, 3447 (story scenes) and every 20 frames from 6617 (bridge scene) | video identical over all 7,649 frames; WRAM 1395-1886 = animation pointers in actor records (relocated); the cumulative APU hash and count differ from 1896 by the added commands only. attract identical. Static: the anim and tables files re-extracted from the built ROM equal the edited ones (names derived from addresses aside); all 851 named anim pointers of the vm type table `D0:0000` point at the moved scripts |
| **g.** sub-tables addressed by immediates: two shop messages, one made 7 bytes longer and one 7 bytes shorter (`misc/ring_messages_v2.txt`); a run added to `Menu_FileSelectTiles` and a block of `Menu_SliderTrackBlock` cut from 9 to 7 words (`misc/menus_v2.txt`) | `RingMenu_SettingStatusMasks` D9:FE12 and `Menu_Layouts` the same size, bytes inside moved; the immediates follow: C0:7B0D `#$FE2D` -> `#$FE34`, C0:2673 `#$76AF` -> `#$76B3`, C0:2648 `#$7703` -> `#$7707`, C0:26AB `#$77D1` -> `#$77D5`, C0:2630 `#$77C7` -> `#$77CB`, C7:6E1F `#$75D2` -> `#$75D6` | the shop (event jobs started from a party state) shows both edited messages | shop jobs: video differs only while the text box is open, APU identical; newgame (name entry): video and APU identical for 7,649 frames. The same ROM with C0:2674 patched back to the old `$76AF` (as if the reference had not followed): video differs from 1,105 |

**Several edits of one tree, moved as well (2026-12-23).** One tree held an edit of each kind that brings pointers along: a line of event `$400`
11 bytes longer (b), the two animation scripts (f), the menus and shop messages (g), two set-up sprite scripts 2 bytes longer each and map piece `$007` (e). 13 codec
ranges change.

- `--mod`: built. Without the set-up scripts and the map piece (8 changed ranges) the ROM is, byte for byte, the one an older version of the build made that found the pointers by
  comparing old and new bytes.
- `--mod --shift rotate` and, for the 8 ranges, also `pad=16,data=16` and `shuffle=1`: built, each byte and each pointer the build knows checked.
- newgame (7,649 frames), the edited ROM against the edited and rotated one: picture, sound writes (131,344) and all 3,147,465 port reads
  identical; sound snapshots differ in 16 frames and picture memory in 2,743, the two kinds that the unedited rotated ROM shows there too
  ([relocation.md](relocation.md#differences-that-are-not-gaps)).
