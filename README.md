# Secret of Mana (SNES, USA): disassembly

A complete, named disassembly of *Secret of Mana* for the Super NES, US release, in ca65
assembly. Built with ld65 from your own copy of the ROM, it gives a file that is byte-identical
to that ROM. The source can be relocated: code and data may move and every reference follows.
All game data is decoded into editable text and picture files, and a modified game can be built
from them.

What this repository is not:

- **It contains no ROM and no game data.** Graphics, text, maps, music and tables are extracted
  from your ROM into the gitignored `assets/` tree on the first build. The generated assembly
  under `src/` holds code and labels only; data appears there as `.incbin` of files cut or built
  from your ROM.
- **It is not a C decompilation.** The game was written in 65816 assembly by hand: routines
  keep values in the carry flag and in registers across calls, fall through into each other,
  switch register widths in the middle, and pop their caller's return address. No C compiler
  produced this code, so there is no C to recover. The result is assembly with names, comments,
  structs and typed data.
- **It is not a patch, a translation or a port.**

## Requirements

- The US ROM, headerless, 2,097,152 bytes, SHA-1
  `8133041a363e3cc68cedef40b49b6d20d03c505d`. Other releases (Japan, Europe) are not supported.
- Python 3. The build and the codecs use only the standard library.
- A C compiler (`gcc`, `cc` or `clang`) on `PATH`, once, to build ca65 and ld65.
- `make` is optional; the Makefile only wraps the Python commands.
- Optional, for the emulator harness only: Windows, `numpy`, and Mesen 2.1.1, which
  `tools/emu/setup.py` downloads ([docs/emulator-harness.md](docs/emulator-harness.md)).

## Quick start

```
python tools/setup.py                        # once: fetch cc65 V2.19 source (pinned SHA-256), build ca65 and ld65 into tools/ext/cc65
cp /path/to/your/rom.sfc baserom.sfc         # your ROM, at the top of the tree
python tools/build.py --build-dir build/default
```

The build loads `db/`, generates the source under `build/default/src`, cuts the data slices
from `baserom.sfc`, runs each codec's build step, assembles, links `build/default/som.sfc`, and
compares it with `baserom.sfc`. The last line reads:

```
MATCH: build/default/som.sfc is byte-identical to baserom.sfc, SHA-1 8133041a... (377 codec range(s) used, 0 fell back to the ROM)
```

`MATCH` means every byte of the output equals your ROM. The exit status is 0 only on a match.
The first build also extracts `assets/` from the ROM. It never overwrites an asset file you have edited.

The Makefile has the same commands (`BUILD ?= build/default`):

| Target | Does |
|---|---|
| `make setup` | `python tools/setup.py` |
| `make` / `make build` | the build above |
| `make strict` | the build with `--strict-assets`: a codec range that cannot be rebuilt from `assets/` is an error, not a fallback to the ROM slice |
| `make lint` | `python tools/lint.py`: database problems |
| `make trace-check` | the code map in `db/` equals what the tracer produces from the seeds |
| `make check` | `trace-check`, `lint`, `build` |
| `make clean` | delete the build directory |

## Status

| What | State |
|---|---|
| ROM rebuild | byte-identical, with every codec range rebuilt from `assets/` (`--strict-assets`) |
| Code | 3,648 routines, 101,532 instructions, in 280 source files (236 with code, 44 data-only) |
| Labels | 14,017, all named |
| Comments | every one of the 3,648 routines has a header comment |
| Symbols | 2,103 RAM symbols, 92 structs, 423 constants; `lint.py` reports 0 errors and 0 warnings |
| Data | 377 codec ranges in ten codecs; 2,431 bytes in 24 small pieces are still raw `.incbin` from the ROM, each listed with what was checked in [docs/formats/README.md](docs/formats/README.md#what-is-still-raw) |
| Relocation | proven in an emulator for the inputs run, see below |
| Modding | `--mod` builds from edited assets; size changes need free space, see below |
| Licence | [MIT](LICENSE) for the project's own work (tools, database, documentation, names and comments). It grants no rights to the game: no ROM or game data is included |

**Relocation.** The build can produce shifted test ROMs (`--shift rotate`, `--shift pad=...`)
in which code and data sit at other addresses. A static check compares every differing byte
with the layout map. A runtime check runs the original and the shifted ROM with the same
recorded input and compares the picture, the writes to the sound CPU, the SPC700 RAM and the
work RAM frame by frame.
- The rotate build moves 848,591 bytes. On five inputs (12,000 to 25,592 frames each), video
  and sound-port writes are identical. 19 SPC frames and 7 work-RAM bytes on 9 frames differ
  by timing, and that timing is traced to loop counts.
- The pad build (297,478 bytes moved) is identical on every channel.
- Limit: those inputs execute only 24.7 % of the 190,890 code bytes. The rest is checked
  statically only.

Details and open points: [docs/relocation.md](docs/relocation.md).

**Run-time coverage.** Separate coverage runs reached 74.7 % of the code bytes in normal play.
With forced states (spells, bosses, AI types started directly) they reached 88.7 %. Not reached:
- most AI opcode handlers (147 of 256 opcodes are not used by any script);
- multi-target spells and some boss attacks;
- the world map projection and orbit, and cannon travel;
- the ending.

Code that was never executed is named from reading the code alone.

**Comment quality.** Two sampled audits of 160 routines each were made, the second after every
header had been checked against the code. The second found 1 vague name and none wrong, an
error in 5 headers, a gap in 3 more, and an operand printed as a raw number where a name exists
in 17 routines. Treat a header as a careful reading, not as proof.

## The tree

```
baserom.sfc     your ROM (not in git)
db/             the database: everything known about the ROM, as text (docs/database.md)
src/            ca65 source generated from db/ + the ROM; src/sound/spc/ (SPC700 driver) is hand-written
tools/          build.py, show.py, lint.py, setup.py; dis/ (generator, tracer), formats/ (codecs), emu/ (harness)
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
5. `src/` is regenerated output. Change the database, not the source.

Reference: [docs/database.md](docs/database.md).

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

Edit the files under `assets/` (text, TSV, indexed PNG, WAV) and build with `--mod`:

```
python tools/build.py --build-dir build/mod --mod
```

The build reassembles the game from the edited assets, fixes the header checksum and reports
what changed.
- Same-size edits (stats, colours, tiles, text of equal encoded length) work everywhere.
- A range that grows moves what follows it, and the references follow. That works only where
  the codec accepts a size change (event scripts, animation, LZ blobs, map pieces inside their
  area, boss action scripts) and only outside the fixed areas.
- The banks are almost full. The free space is 144 bytes in bank CA, 51 in C1, 31 in the `C2:A000` area,
  32 in D3 and 17 in DB, plus 179 bytes in fixed areas (D8, D9, DA). Larger growth has to be
  paid for by shrinking something else in the same bank.
- The build refuses an edit that does not fit and names the range and the area.

Details, tested edits and limits: [docs/modding.md](docs/modding.md).

## Documentation

Start at [docs/README.md](docs/README.md). The main pages:

| Page | Contents |
|---|---|
| [docs/database.md](docs/database.md) | the `db/` file formats, the build, `show.py`, `lint.py` |
| [docs/layout.md](docs/layout.md) | every source file with its address ranges (generated) |
| [docs/modules/](docs/modules/) | one page per subsystem |
| [docs/formats/README.md](docs/formats/README.md) | the ten codecs and every data format |
| [docs/relocation.md](docs/relocation.md) | the shifted-build proof, fixed areas |
| [docs/modding.md](docs/modding.md) | `--mod` builds |
| [docs/emulator-harness.md](docs/emulator-harness.md) | the headless Mesen harness for traces and comparisons |
| [docs/boot-program.md](docs/boot-program.md) | the compressed boot and title program |
| [docs/original-bugs.md](docs/original-bugs.md) | defects in the original game code |
| [docs/naming-guide.md](docs/naming-guide.md) | how names and comments are chosen |
| [docs/sources.md](docs/sources.md) | public sources consulted |

## Not done and known limits

- **Coverage.** About a quarter of the code is not run by the relocation proof inputs, and
  11 % of the code bytes were never executed in any run. That code is named and checked
  statically only.
- **Relocation, open points:**
  - The frames in which the relocated ROM's sound-chip or work-RAM snapshot differs are traced to
    instructions and are timing; the explanation rests on the emulator's timing model and was not
    checked on a console.
  - Five tileset runs read their last tiles from the start of bank C0 (code bytes), so a build
    that moves that code changes those tiles ([docs/formats/maps.md](docs/formats/maps.md)).
- **Fixed areas.** These cannot move because the code computes their addresses from a bank
  start: header and vectors, sound banks, world map, tilesets, map pieces, weapon tiles,
  sprite tile pools, map tiles. Making them movable needs code changes, which changes bytes.
- **Modding gaps.**
  - The 45 graphics entries of the `D0:BC52` table are not pointer fields. A packed set-up
    graphic that moves leaves them pointing at the old address; the build warns.
  - The `setup`, `vm`, `misc`, `sound` and `tables` codecs, and graphics tiles and palettes,
    keep their sizes.
  - `--mod` does not combine with `--shift`.
- **Raw bytes.** 2,431 bytes are still raw. Most are leftovers with no reader, padding, or an
  older copy of code. One is a 514-byte sine table typed in place.
- **Names and comments.**
  - In the second sampled check of 160 routines, one header in twenty was wrong or incomplete, and one routine
    in ten had a raw operand. Expect about the same rates in the rest of the tree.
- **Not checked in the game.** Some descriptions of what a screen or effect looks like come
  from reading the code alone. In the module pages they are marked as not understood or not
  checked.
- **One crash found by forced runs is an original bug.** A level 8 cast of spell `$18` on a set-up
  boss makes `SetupObj_RotateColorRange` rotate 64 KB of work RAM, and the CPU runs away about 20
  frames later. The unmodified game can reach it ([docs/original-bugs.md](docs/original-bugs.md)).

## Sources

Public documentation consulted: [docs/sources.md](docs/sources.md). The analysis in this tree is
original; it was made from the ROM and the emulator harness.
