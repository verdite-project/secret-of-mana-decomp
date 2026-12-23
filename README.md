# Secret of Mana (SNES, USA): disassembly

A complete, named disassembly of *Secret of Mana* for the Super NES, US release, as ca65
assembly source. Assembled and linked with ld65 from your own copy of the ROM, it gives a file
that is byte-identical to that ROM. The source is relocatable: code and data may move and every
reference the source knows follows. All game data is decoded into editable text, TSV, PNG and
WAV files, and a modified game can be built from them.

- **You need your own ROM.** The repository contains no ROM and no game data. Graphics, text,
  maps, music and tables are extracted from your ROM into the gitignored `assets/` tree on the
  first build. The source under `src/` holds code, labels and comments; data appears there as
  `.incbin` of files built from `assets/` or cut from your ROM.
- **It is assembly, not C.** The game was written in 65816 assembly by hand: routines return
  values in the carry flag and in registers, fall through into each other, switch register
  widths in the middle, and pop their caller's return address. No C compiler produced this
  code, so there is no C to recover.
- **It is not a patch, a translation or a port.**
- **Licence:** [MIT](LICENSE) for the project's own work (tools, database, documentation,
  names and comments). It grants no rights to the game.

## Requirements

- The US ROM, headerless, 2,097,152 bytes, SHA-1
  `8133041a363e3cc68cedef40b49b6d20d03c505d`. Other releases (Japan, Europe) are not supported.
- Python 3.11 or newer. The build and the codecs use only the standard library.
- A C compiler (`gcc`, `cc` or `clang`) on `PATH`, once, to build ca65 and ld65.
- `make` is optional; the Makefile only wraps the Python commands.
- Optional, for the emulator harness only: Windows, the .NET 8 desktop runtime, `numpy`, and
  Mesen 2.1.1, which `tools/emu/setup.py` downloads
  ([docs/emulator-harness.md](docs/emulator-harness.md)).

## Build and verify

The tools that know nothing about this game are the toolkit [snesdis](https://github.com/verdite-project/snesdis), a git submodule at a
fixed commit. Clone with `--recursive`; GitHub's "Download ZIP" leaves `toolkit/` empty and does not build.

```
git clone --recursive https://github.com/verdite-project/secret-of-mana-disasm
cd secret-of-mana-disasm
python tools/setup.py                        # once: fetch cc65 V2.19 source (pinned SHA-256), build ca65 and ld65 into tools/ext/cc65
cp /path/to/your/rom.sfc baserom.sfc         # your ROM, at the top of the tree
python tools/build.py --build-dir build/default --strict-assets
```

When `toolkit/` is empty (a clone without `--recursive`, a new worktree), and after a pull that changed it: `git submodule update --init`.

The build loads `db/`, generates the source under `build/default/src`, extracts `assets/` from
the ROM if it is missing, runs each codec's build step, assembles, links
`build/default/som.sfc`, and compares it with `baserom.sfc`. The last line reads:

```
MATCH: build/default/som.sfc is byte-identical to baserom.sfc, SHA-1 8133041a363e3cc68cedef40b49b6d20d03c505d (377 codec range(s) used, 0 fell back to the ROM)
```

`MATCH` means every byte of the output equals your ROM; the exit status is 0 only on a match.
`--strict-assets` makes it an error when a codec range cannot be rebuilt from `assets/`
(without it such a range falls back to the ROM slice). The build never overwrites an asset
file you have edited. `python tools/lint.py` checks the database and should end with
`0 error(s), 1 warning(s)`; the one about `data/tilesets_c8.s` is known and no fault.

The moved test ROMs of the relocation proof ([docs/relocation.md](docs/relocation.md)) build
from the same tree with nothing else needed (`make moved` runs all four):

```
python tools/build.py --build-dir build/rot --shift rotate             # SHA-1 ba5fd97167d2ad1370f3d18bd86c509dc3120555
python tools/build.py --build-dir build/pad --shift pad=16,data=16     # SHA-1 3b16c2be088da41b71896fd62a9dbee978cdb3da
python tools/build.py --build-dir build/datapad --shift data=16        # SHA-1 c09ccb0d40e4ca109b1ef21c19d16c5a0b2e4f77
python tools/build.py --build-dir build/shuffle --shift shuffle=1      # SHA-1 b83339ea7cd84e108ae3df0e88bb08a032f8a857
```

## Edit data and rebuild

Edit the files under `assets/` (text, TSV, indexed PNG, WAV) and build with `--mod`:

```
python tools/build.py --build-dir build/mod --mod
```

The build reassembles the game from the edited assets, moves what follows a range that grew or
shrank, fixes the header checksum and reports what changed (`MOD BUILD OK`). Which file holds
what, what may change size, and how much room there is: [docs/modding.md](docs/modding.md).

## Documentation

Start at [docs/README.md](docs/README.md). The main pages:

| Page | Contents |
|---|---|
| [docs/database.md](docs/database.md) | the `db/` file formats, the build, `show.py`, `lint.py` |
| [docs/layout.md](docs/layout.md) | every source file with its address ranges (generated) |
| [docs/modules/](docs/modules/) | one page per subsystem |
| [docs/formats/README.md](docs/formats/README.md) | the ten codecs and every data format |
| [docs/modding.md](docs/modding.md) | `--mod` builds, free space, tested edits |
| [docs/relocation.md](docs/relocation.md) | the shifted-build proof, the areas that stay fixed |
| [docs/emulator-harness.md](docs/emulator-harness.md) | the headless Mesen harness for traces and comparisons |
| [docs/boot-program.md](docs/boot-program.md) | the compressed boot and title program |
| [docs/original-bugs.md](docs/original-bugs.md) | defects in the original game code |
| [docs/dead-code.md](docs/dead-code.md) | code the game never runs, with the evidence |
| [docs/naming-guide.md](docs/naming-guide.md) | how names and comments are chosen |
| [docs/sources.md](docs/sources.md) | public sources consulted |

## Status

| What | State |
|---|---|
| ROM rebuild | byte-identical, with every codec range rebuilt from `assets/` (`--strict-assets`) |
| Code | 3,648 routines (288 of them in the boot program), 101,532 instructions |
| Source files | 280 generated files in 20 subsystem directories (231 with code, 49 data only), plus 10 hand-maintained SPC700 driver files in `src/sound/spc/` (8 source, 2 include) |
| Labels | 14,018, all named |
| Comments | every one of the 3,648 routines has a header comment |
| Symbols | 2,103 RAM symbols, 92 structs, 423 constants; `lint.py` reports 0 errors and 1 warning, which is no fault ([docs/relocation.md](docs/relocation.md#what-is-proven)) |
| Data | 377 codec ranges in ten codecs (1,888,113 bytes; the build's "from codecs" figure, 1,840,154, leaves out the 47,959 bytes of pointer fields inside them, which are written as lines of their own); 2,464 bytes in 26 small pieces are still raw `.incbin` from the ROM, each listed with what was checked in [docs/formats/README.md](docs/formats/README.md#what-is-still-raw) |
| Relocation | shifted builds pass the static check; run-time behaviour compared in an emulator, see below |
| Modding | `--mod` builds from edited assets; size changes need free space, see below |
| Original defects | 91 entries in [docs/original-bugs.md](docs/original-bugs.md), kept byte for byte |

### What has been proven, and how

- **Byte-identical build.** `python tools/build.py --strict-assets` reproduces the ROM's SHA-1
  with all 377 codec ranges rebuilt from the extracted assets, and each codec's `verify`
  command round-trips its ranges (ROM -> text or picture -> bytes).
- **Shifted builds.** `--shift rotate` moves the first file of every movable area to its end
  (845,847 bytes moved); `--shift pad=16,data=16` inserts 16-byte gaps in the 7 areas that
  have room (46 insertions, 258,412 bytes moved). For both, every byte that differs from the
  original, mapped through the layout map, lies in a symbolic field, every one of the 43,438
  symbolic fields that name a ROM address holds the address its target moved to, the
  re-compressed boot program decodes to the linked one, and the 6 address-alignment rules hold. Tables that the code indexes as one block,
  such as the two Wall Face eye tables whose words point into two banks, are `unit` ranges:
  no insertion lands inside them. `--shift shuffle=1` puts the routines and tables of each bank in another
  order (514,383 bytes moved in 3,299 pieces, nearly every one next to another neighbour than before) and passes the same check.
- **Emulator comparison.** The original and the rotated ROM were run with the same recorded
  input, 25,592 frames of play (title, new game, the opening, the sword, then 12,000 frames of
  seeded random play), and compared frame by frame. The picture and the stream of writes to the
  sound CPU are identical in every frame. The sound chip's state differs in 19 known frames
  (1,875-2,946); instruction traces show the same code running on the same data, with the
  emulator's snapshot of the sound CPU taken a few cycles apart because moved data changes
  cycle counts (timing). The padded ROM is identical in all three channels. Two short inputs
  open the status screen (all three characters, from a saved game) and the weapon-skill detail
  screen; the base ROM's instruction trace shows the ten relocated text-caption operands of
  those screens executing, and the rotated ROM is identical in picture and sound writes on
  both (15,156 and 3,106 frames; sound chip: the same 19 timing frames, and none). The first
  run found one more relocation gap, the weapon type-name pointers, now closed.
- **Work RAM.** Every work-RAM byte that differs between the original and the rotated or padded
  ROM, in every frame of the two play inputs, attract, the two status inputs and six menu inputs, was
  classified (`tools/emu/wramptr.py`): it is a cell that holds a ROM address and holds the
  moved address, a return address or relocated boot code, or one of three traced causes (timing
  of two stream readers in 9 frames, the window editor's colour read past its table, and the
  magic level screen's delay, the last by pattern). No byte was left unexplained.
- **Forced runs.** Code the recorded play does not reach was run from poked states on the
  original and a rotated ROM: a boss fight (9,312 frames) identical in picture, sound writes and
  sound chip state; 30 spell casts (14,312 frames) identical except 6 sound-chip frames traced to
  timing; one boss area (12,812 frames) with 4 picture frames that are the original game's own
  HDMA behaviour. All three were run again on the current rotated build with the same results.
  [docs/relocation.md](docs/relocation.md) has the details.
- **Jobs on both ROMs.** To reach code the recorded play does not, 892 jobs (doors, events,
  spell casts, weapons, landings, forced boss fights; about 1.88 million frames per ROM) were run
  on the original and on moved ROMs from save states made separately for each, comparing picture,
  sound writes, sound chip state, map number, picture memory (VRAM, CGRAM, OAM) and sound port
  reads in every frame. Runs on earlier builds found eight relocation gaps, each traced to the
  instruction that read the wrong word and closed: a "no colours" zero word that had been typed
  as a pointer, three object type records whose animation pointers are stored with an offset,
  the sprite frame bank of the Shadow X and chest type records, a held frame in the set-up sprite
  scripts, a tile page and stale tile-stream words read from the end of banks DC and D9 (now
  pinned), a tool bug that let the padded build split a `unit`, and a fill run that the code
  reads as the last two burst frames (now kept in a `unit`).
- **The whole job list on the final ROMs.** All 892 jobs ran on the original and the final
  rotated ROM: 655 are identical in every channel and 237 differ, each only in kinds traced in
  [docs/relocation.md](docs/relocation.md#differences-that-are-not-gaps) (sound snapshot, late
  HDMA enable, Mode 7 split, writes landing on the other side of a frame end, a colour-math
  register write from main-line code landing a few dots apart, a sound handshake one poll
  apart), in original stray reads that the moved ROM reproduces with other bytes (tilesets read
  past bank DF, the window editor's colour triple, the pinned tile page's two pointer fields,
  bank DC data streamed as tiles, a tile stream from bank 0), in the guard box read below, or in
  a crash of the original. All 892 also ran on the padded ROM: 778 identical, 114 differing in
  the same kinds, except one job that showed one more gap: an unpacker stores the byte after its
  packed stream, which the padded build had changed; the stream and that byte are now one
  `unit`. The whole list then ran on the rebuilt padded ROM: 779 identical and 113 differ; the
  job that showed the gap is identical, and every other job gives the same result as on the
  earlier padded ROM. From a fresh clone of the repository, with tracked tools and files only,
  all 892 ran again on the original, the rotated ROM (all 892 as recorded) and the padded ROM
  (as above). No result is left untraced. 45 later jobs aimed at code
  that none of the 892 reached ran on the original and both current moved ROMs: 21 identical on
  the rotated ROM and 38 on the padded ROM, the others differing only in the kinds above, the
  guard box read and the magic level screen's delay below, and in one forced state no script
  produces; no new gap. 20 more jobs aimed at the code those still left (the roaming fortress on
  the world map, spells on all targets, a second pad, a multitap, monster type `$2D` and its
  group spell, chest traps, walks onto map triggers, the boss `$62` fight on the rebuilt padded
  ROM) gave 8 identical on the rotated ROM and 17 on the padded ROM, the others differing only in
  the kinds above, in a sound command seen one poll earlier, and in one run that falls a frame
  behind after a vertical-blank poll missed by a few dots; no new gap. 75 more jobs aimed at the
  code all of these left (spells, chests and traps, the AI, controllers and menus, boss fights
  held in particular states, the flight into the roaming fortress, a map with an empty tile
  animation set) gave 33 identical on the rotated ROM and 64 on the padded ROM, the others
  differing only in the kinds above (a forced-blank write landing a few dots apart is the
  colour-math kind on another register), in the window editor's colour triple and tilesets read
  past bank DF (now also on map `$154`), and in one forced state no door or script reaches,
  where an original build loop runs over a whole ROM bank and crashes; no new gap. The 892 jobs
  are in `tools/emu/joblists/selection.jsonl` (with their results on the rotated, the padded
  and the data-padded ROM in `selection_rot.tsv`, `selection_pad.tsv` and `selection_datapad.tsv`) and the 141 later jobs in
  `tools/emu/joblists/unexecuted.jsonl` (results in `unexecuted_rot.tsv`, `unexecuted_pad.tsv`,
  `unexecuted_datapad.tsv`);
  all can be run again from the ROM
  alone ([docs/emulator-harness.md](docs/emulator-harness.md#the-selection-892-jobs)).
  Timing differs at all
  because moved data changes cycle counts: no instruction costs a different number of cycles
  because of its own address, but a pointer into moved data carries into its high byte at a
  different read and an indexed read of a moved table can cross a page in one ROM only; the main
  loop's wait for the NMI carries the offset from frame to frame
  ([docs/relocation.md](docs/relocation.md#timing-differences-proven)).
- **Coverage.** The recorded play inputs used for the comparison (without the two status-screen
  inputs) execute 47,159 of the 190,897 code bytes (24.7 %); every run compared on the final
  ROMs together, the 892 jobs and the 141 later jobs aimed at code none of them reached included,
  178,100 (93.30 %), and none of that rests on runs of older builds. This counts bytes that ran
  at least once, not both outcomes of each branch (between 52 and 88 % of the executed conditional
  branches went both ways), and the boot program, which runs from RAM, is not in it. The other
  12,797 bytes (6.70 %) are named and checked from reading the code only. 9,452 of them cannot run on
  this cartridge: AI, event, set-up, object sprite, action and animation script opcodes that no script
  uses, routines nothing refers to (old copies, stubs, helpers, a second staff roll engine),
  routines and branches selected only by values the data never holds, such as missile kinds 3 and
  4, which no spell has, wave-scrolled layers, which no map selects, and tile animation modes no
  record has, Fx engine paths for register lists, DMA kinds and sprite groups that nothing sets
  up, and bytes after a routine's last return
  ([docs/dead-code.md](docs/dead-code.md) lists them with the evidence). The other 3,345 can run
  but no input or job reached them; they are listed exactly, by module and by routine with what
  runs each, in
  [docs/relocation.md](docs/relocation.md#code-that-can-run-and-no-comparison-executed).
  `python tools/emu/unexec.py` lists every routine by never-executed bytes.

**Comment quality.** A random sample of 198 routines found a false statement in 10 of their
headers (5 %) and a missing fact a caller needs in 9 more. After that every routine header
was read against its code again, and the false statements found (1-4 % of headers, depending
on the module) were corrected. No later sample measured what remains, so treat a header as a
careful reading, not as proof.

## The tree

```
baserom.sfc     your ROM (not in git)
db/             the database: everything known about the ROM, as text (docs/database.md)
src/            ca65 source generated from db/ + the ROM; src/sound/spc/ (SPC700 driver) is maintained by hand
tools/          build.py, show.py, lint.py, setup.py, modbuild.py, assettree.py, unrefcheck.py;
                dis/, emu/, spc700/: commands of the package snesdis/ (generator, tracer, checks, emulator harness, SPC700
                assembler), which knows nothing about this game; formats/ (codecs) and game/ (emulator plug-in) do
assets/         data extracted from your ROM by the codecs (not in git)
build/          build output (not in git)
docs/           documentation (docs/README.md)
```

The source is split by subsystem as if written from scratch, not by bank. One directory under
`src/` per subsystem; each has a page in `docs/modules/`, and
[docs/layout.md](docs/layout.md) lists every file with its address ranges.

| Subsystem | What it holds |
|---|---|
| [`system`](docs/modules/system.md) | reset, cartridge header and vectors, far-call tables, joypad and multitap, DMA helpers |
| [`text`](docs/modules/text.md) | the dialogue window engine: text stream, control codes, line building, window animation |
| [`menu`](docs/modules/menu.md) | full-screen BG mode 5 menus: file, save, naming, status, action grid, window editor |
| [`combat`](docs/modules/combat.md) | per-frame combat update, damage and hit rolls, experience, level-ups, battle messages |
| [`ringmenu`](docs/modules/ringmenu.md) | the ring menu: rings and entries, items, spells, equipment, settings |
| [`shop`](docs/modules/shop.md) | buying, selling and forging inside the ring menu |
| [`worldmap`](docs/modules/worldmap.md) | Flammie flight over the Mode 7 world map, its main loop, NMI and IRQ |
| [`field`](docs/modules/field.md) | the field main loop and frame phases, NMI/IRQ, doors, map loading, attacks, tile animation |
| [`party`](docs/modules/party.md) | controller assignment, AI takeover, followers, the party update |
| [`actor`](docs/modules/actor.md) | the 12 actor slots: movement, drawing, animation scripts, sprite frames |
| [`ai`](docs/modules/ai.md) | the AI script interpreter and its 256 opcodes, action states |
| [`event`](docs/modules/event.md) | the event script interpreter: story scripts, doors, spots |
| [`magic`](docs/modules/magic.md) | spells and the actor effect system |
| [`fx`](docs/modules/fx.md) | the Fx engine: large spell effects and field particles |
| [`object`](docs/modules/object.md) | the set-up object engine of bank C2: scripted objects, action lists |
| [`bosses`](docs/modules/bosses.md) | one file per boss under `src/bosses/`, and the bosses' records, action lists and constant pool |
| [`cutscene`](docs/modules/cutscene.md) | the Mode 7 scene and the staff roll |
| [`sound`](docs/modules/sound.md) | the 65816 side of the sound driver; the SPC700 driver source |
| [`boot`](docs/modules/boot.md) | the boot and title program, decompressed to `7E:8000` and run from RAM |
| [`data`](docs/modules/data.md) | the data-only banks, rebuilt by the codecs |

## How the database works

1. `db/` holds text files: the module map and layout, and per module labels, comments, RAM
   symbols, structs, constants, register context, operand expressions, data types and trace seeds.
2. The tracer turns seeds into a code map (`db/modules/*/code.txt`). Everything not in the code
   map is data.
3. `tools/build.py` generates the ca65 source from the ROM and the database. Each codec
   manifest (`db/assets/<codec>.txt`) replaces a ROM range with a file built from `assets/`.
4. The build must still say `MATCH`. An entry that cannot be used (a bad address, a duplicate
   name, an operand expression that does not give the ROM's bytes) is skipped, not fatal.
   `lint.py` reports it.
5. `src/` is regenerated output (`--write-src`). Change the database, not the source.

Reference: [docs/database.md](docs/database.md).

The Makefile has the same commands (`BUILD ?= build/default`):

| Target | Does |
|---|---|
| `make setup` | `python tools/setup.py` |
| `make` / `make build` | the build, without `--strict-assets` |
| `make strict` | the build with `--strict-assets` |
| `make lint` | `python tools/lint.py`: database problems |
| `make trace-check` | `python tools/dis/trace.py --check`: retraces from the seeds and prints `code map unchanged` when `db/` agrees |
| `make fill-check` | `python tools/dis/unreadfill.py --check`: `db/unread_fill.txt` lists exactly the fill runs the padded builds need the emulator's evidence for |
| `make shift-selftest` | `python tools/dis/shiftcheck.py selftest`: the check of the moved ROMs refuses each made-up fault (25 cases, needs no ROM) |
| `make edit-fields` | `python tools/formats/edited.py`: the codecs name every pointer of the ranges they write, as `db/` has them |
| `make check` | `kit-verify`, `trace-check`, `lint`, `fill-check`, `shift-selftest`, `unit-tests`, `edit-fields`, `build` |
| `make moved` | the four moved test ROMs (rotate, pad, data-pad, shuffle) into `$(BUILD)-rot`, `-pad`, `-datapad`, `-shuffle`, and the count of fields each one changed |
| `make sample` | builds the rotate, pad and shuffle ROM and plays a sample of the emulator jobs on them, compared with the original: 117 jobs chosen by the relocation faults they catch (3 to 5 minutes, a few seconds when the ROMs passed before; `tools/emu/setup.py` once) |
| `make milestone` | the same with 287 jobs, which run nearly all the code that all jobs run (about 20 minutes) |
| `make jobs` | the same with every whole job (about 40 minutes) |
| `make kit-verify` | `python tools/kit.py verify`: the toolkit in `toolkit/` is the pinned commit, unmodified |
| `make clean` | delete the build directory |

`trace.py --check` exits with status 1 when the code map would change or the trace runs into
a bad opcode, an overlapping instruction or a width conflict, so `make check` passes only when
the code map, the lint, the fill-run list and the byte-identical build all agree.

## Working with the code

Look at a routine as it appears in the source, with callers, callees and its header:

```
python tools/show.py Dialogue_Update          # by name or by address (C0:012C)
python tools/show.py 7E:1D01                  # who reads and writes a RAM address
python tools/show.py --refs Shop_Data         # only the cross-references
python tools/show.py --list combat            # routines of a subsystem
python tools/show.py --modules                # subsystems with ranges and counts
```

To make a change, edit the file under `db/modules/<module>/` that owns the address (`show.py`
prints the module), for example `labels.txt` to rename or `comments.txt` for a header. Then
check the change:

```
python tools/build.py --build-dir build/default    # must print MATCH
python tools/lint.py --module <module>             # must print 0 error(s)
```

`MATCH` alone does not prove the entry was used; `lint.py` does. Naming rules:
[docs/naming-guide.md](docs/naming-guide.md).

## Modding

- Same-size edits (stats, colours, tiles, text of equal encoded length) work everywhere.
- A range that grows moves what follows it, and the references follow. That works only where
  the codec accepts a size change (event scripts, animation scripts, LZ blobs, map pieces inside
  their area, boss action scripts and set-up sprite scripts) and only outside the fixed areas.
- The banks are almost full. Free space today (bytes at the end of the area + usable padding
  inside it): `BANK_CA` 144, `BANK_DB` 17 + 209, `BANK_C1` 0 + 110, `BANK_02` 0 + 31,
  `BANK_D3` 32, `BANK_C8` 32 (`python tools/modbuild.py --room`). Larger growth has to be paid
  for by shrinking something else in the same area.
- The build refuses an edit that does not fit and names the range and the area.

Details, tested edits and limits: [docs/modding.md](docs/modding.md).

## Limits and open points

- **No console check.** Every run-time result comes from one emulator (Mesen 2.1.1). The
  explanations of the frames in which a relocated ROM's sound-chip or work-RAM snapshot differs
  rest on that emulator's timing model (when it advances the sound CPU, where it starts a DMA).
  Checking them on a console was not possible.
- **Code never executed.** 6.70 % of the code bytes (12,797) did not run in any input or job
  that was compared on the original and a relocated ROM. 9,452 of them cannot run on this
  cartridge ([docs/dead-code.md](docs/dead-code.md)); the other 3,345 can, and no job reached
  them ([the exact list](docs/relocation.md#code-that-can-run-and-no-comparison-executed)).
  That code is named, commented and relocation-checked from the source alone. Of the code that did
  run, many branches went only one way. The gaps
  that the job runs found were all in data that earlier static scans had passed, so more gaps of
  that kind in the code that can run but was not compared are possible.
- **A moved ROM can play differently through the guard box read.** `SetupObj_TestGuardBox`
  indexes the actor table with a height difference, so for a part in the air it reads RAM bytes
  outside the table as hit flags, among them the high byte of the ring menu's name source
  pointer (`$D5` in the original, bit 0 set: the strike counts as blocked). In a relocated ROM
  that pointer holds the moved address (`$88` in the rotated build), and in two forced boss
  fights the rotated ROM takes the other branch and the fight goes differently for a while. It
  is not pinned (pinning the 14-byte table would stop the rotate build from moving a 19,586-byte
  block of bank D0 and would not cover the other bytes reached), and whether unforced play reaches
  it is not determined ([docs/original-bugs.md](docs/original-bugs.md),
  [docs/relocation.md](docs/relocation.md#differences-that-are-not-gaps)).
- **The level 8 CHANGE FORM crash.** A level 8 cast of spell `$18` on a set-up boss makes
  `SetupObj_RotateColorRange` rotate 64 KB of work RAM, and the CPU runs away about 20 frames
  later. It is an original defect that normal play can reach
  ([docs/original-bugs.md](docs/original-bugs.md)). It was seen with two boss types; which
  story bosses meet its conditions has not been enumerated, and a third crashed run was not
  reproduced.
- **Fixed areas.** These cannot move because the code computes their addresses from a bank
  start or reads past their ends: header and vectors, sound banks, world map and its tiles, the
  tile animation tables at `C8:0400-0800`, tilesets, map pieces, weapon tiles, sprite tile
  pools, map tiles and the boss constant pool. Making them movable needs code changes, which
  changes bytes.
- **Relocation, open points** (details in [docs/relocation.md](docs/relocation.md#open)):
  - `C7:6117` reads five addresses in bank D3 with an index whose high byte is left in B; they
    are not pinned by a `unit`.
  - Out-of-range ids could make one table read past its unit; none was seen.
  - Not every differing frame of the job runs was traced to an instruction. One job of each
    timing kind was traced to where the two ROMs part; the others were classified by the
    signature of their kind (for the late HDMA frames: CGRAM only, and the colours that differ
    are bytes of work RAM cells that hold addresses; for writes landing on the other side of a
    frame end: dumps of the frames around them). The traced instruction chains have gaps, listed
    in [docs/relocation.md](docs/relocation.md#timing-differences-proven).
  - A fill run that ends a table is room for the padded and `--mod` builds unless it lies in a
    `unit`; the coverage file decides what counts as unread. Every such run was checked against
    all runs and its table's reader, and the one that is read (the burst frames in bank DC) is
    now in a unit; a new table followed by fill needs the same check.
  - Some original code reads bytes it does not own (tile pages, stale tile words, a colour
    triple, a tile stream from bank 0); where those bytes are pointer words or moved data the
    picture memory differs while the picture does not. The reads that reach the screen are
    pinned in place; only the pinned tile page's two pointer fields, which rightly follow their
    targets, were seen on screen (5 frames of three door jobs).
  - The magic level detail screen's delay depends on where its text sits: the original uses a
    pointer value as a count (`MagicLevels_ShowDetail`), so in a relocated ROM that screen
    waits a different number of frames ([docs/original-bugs.md](docs/original-bugs.md)).
  - 160 zero words of the spell table's missile-script column are typed as pointers and move in
    a shifted build; the code reads them only for spell kinds that have a script (read from the
    code, not run).
  - Every object type record's frame word is typed with the bank the code reads it with
    (bank D2 for Shadow X and for type numbers with bit 7 set, except `$83`, the chest `$EA`
    and the remains `$F9-$FF`, which a bank D3 monster turns into and which keep its bank);
    the chest case is proven from the code and the AI scripts only, no run spawned one.
  - Five tileset runs read their last tiles from the start of bank C0 (code bytes), so a build
    that moves that code changes those tiles ([docs/formats/maps.md](docs/formats/maps.md)).
- **Modding gaps.**
  - The 45 graphics entries of the `D0:BC52` table keep the bank of a graphic in a byte of its own, a
    number. The address word follows a packed graphic that moves; a graphic must not change its bank.
  - The `vm`, `misc`, `sound` and `tables` codecs, and graphics tiles and palettes, keep their
    sizes.
  - `--mod` combines with `--shift rotate`, `pad` and `shuffle`, not with a fixed step (`rotate=256`, `keep=`).
- **Raw bytes.** 2,464 bytes are still raw. Most are leftovers with no reader, padding, or an
  older copy of code; one is a 514-byte sine table typed in place.
- **Not checked.**
  - Whether each defect in [docs/original-bugs.md](docs/original-bugs.md) is reached in
    normal play was decided from the code and the decoded scripts; most were not run in the
    emulator, and several say "not determined".
  - Some descriptions of what a screen or effect looks like come from reading the code alone.
    In the module pages they are marked as not understood or not checked.
  - Header statements about what a routine in another module does were compared with that
    routine's header, not always with its code.
  - The SPC700 side of the sound protocol (what each command code means to the driver) is
    documented from the driver source, not traced at run time.

## Sources

Public documentation consulted: [docs/sources.md](docs/sources.md). The analysis in this tree is
original; it was made from the ROM and the emulator harness.
