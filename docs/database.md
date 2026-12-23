# The database (`db/`)

Everything that is known about the ROM is kept in plain text under `db/`. The assembly
source is *generated* from `baserom.sfc` plus this database: nobody edits `src/` by hand.
To name a routine, add a comment or type a table you edit a file in `db/`, rebuild, and the
change appears in the source. The build must still be byte-identical afterwards.

Contents: [Quick start](#quick-start) · [Layout](#layout) · [Addresses](#addresses) ·
[Module map](#module-map-dbmodulestxt) · [Labels](#labels-labelstxt) ·
[Comments](#comments-commentstxt) · [RAM symbols](#ram-symbols-ramtxt) ·
[Structs](#structs-structstxt) · [Constants](#constants-conststxt) ·
[Register context](#register-context-contexttxt) ·
[Operand overrides](#operand-overrides-operandstxt) · [Frame locals](#frame-locals-framestxt) ·
[Data](#data-datatxt) ·
[Tracing](#tracing) · [Asset manifests](#asset-manifests-dbassetscodectxt) ·
[Build and check](#build-and-check) ·
[What the generated source looks like](#what-the-generated-source-looks-like) ·
[Working in parallel](#working-in-parallel)

## Quick start

```
python tools/setup.py                                   # once: builds ca65/ld65 into tools/ext/cc65
python tools/build.py --build-dir build/<name>         # generate + assemble + link + compare (about 2 s)
python tools/show.py --unnamed <module>                 # what is left to name, most-called first
python tools/show.py C0:012C                            # a routine as it will appear, callers, callees
python tools/show.py 7E:1D01                            # who reads and writes a RAM address
python tools/lint.py --module <module>                  # problems in your module's files
```

The loop for naming a routine:

1. `show.py` the routine, read it, follow callers/callees and the RAM it touches.
2. Write what you proved into your module's files (`db/modules/<module>/labels.txt`,
   `comments.txt`, `ram.txt`, ...).
3. `python tools/build.py --build-dir build/<name>` must print `MATCH`.
4. `python tools/lint.py --module <module>` must print `0 error(s)`.

A mistake in the database never breaks the build: an entry that cannot be used (bad
address, a name that already exists, an operand expression that does not give the bytes in
the ROM) is skipped, the raw form is generated, and `lint.py` tells you what was skipped
and why. So `MATCH` alone does not mean your entries were accepted; `lint.py` does.

## Layout

```
db/
  modules.txt                 module map: address range -> module, source file   (written by tools/dis/relayout.py)
  layout.txt                  the source layout: first address, module, file      (shared)
  seeds.txt                   trace seeds and overrides for the whole ROM        (shared)
  unreferenced.txt            labels known to be unreferenced (lint checks it; docs/relocation.md)
  unread_fill.txt             fill runs the padded shifted builds may take (tools/dis/unreadfill.py)
  global/
    ram.txt structs.txt consts.txt   symbols shared by every module             (shared)
  modules/<module>/           one directory per module (subsystem)
    labels.txt                names and kinds of labels                          hand-written
    comments.txt              routine headers and line comments                  hand-written
    ram.txt                   RAM variables                                      hand-written
    structs.txt               struct layouts                                     hand-written
    consts.txt                named constants                                    hand-written
    context.txt               register context (D, DB, X, Y) per code range      hand-written
    operands.txt              per-instruction operand expressions                hand-written
    frames.txt                names of stack-frame locals and stack cells        hand-written
    data.txt                  types of data ranges                               hand-written
    trace.txt                 extra trace seeds / overrides for this module      hand-written
    code.txt                  code map (ranges, M/X, tier, jump tables)          written by tools/dis/trace.py
    seeds.auto.txt            heuristic seeds                                    written by tools/dis/discover.py
  assets/<codec>.txt          ROM ranges rebuilt by a data codec                 written by the codec's manifest command
  boot/                       analysis of the boot/title program (docs/boot-program.md); four of
                              its files are read as part of module `boot` (see `extra`)
```

Every file is optional; a missing file is an empty file. All files are UTF-8 text, one
entry per line, fields separated by spaces or tabs. `#` starts a comment at the start of a
line or after whitespace (in `comments.txt` only at the start of a line, so the text may
contain `#`). Keep entries sorted by address; it keeps diffs and merges small.

An entry belongs in the directory of the module that contains its address
(`python tools/show.py <address>` prints the module). `lint.py` reports misfiled entries.
RAM symbols, structs and constants have no address in the ROM: put them in the module that
owns the code they belong to; widely used ones go to `db/global/`.

## Addresses

- ROM addresses are **canonical**: bank `C0`-`DF` in this game, the banks of
  [game-profile.md](game-profile.md#addresses) in another, written `C0:1234`, `C01234` or
  `$C01234`. Code in the upper half of banks `C0`-`C2` runs through the mirror banks
  `00`-`02`, but the database key is still `C0:8004`, not `00:8004`. The only exception is
  the trace files, which use run addresses (see [Tracing](#tracing)).
- The boot/title program runs from RAM at `7E:8000-7E:D6D2` (decompressed from `C7:7C00`).
  Its code is addressed by its RAM address, `7E:AF0B`.
- RAM addresses are `7E:xxxx` / `7F:xxxx`. `00:1D01` and `7E:1D01` are the same byte and
  either spelling is accepted.
- Ranges are `start-end` with `end` **exclusive**; the bank may be left out of the end
  (`C0:0000-3297`); `start +len` is accepted too (`C0:3297 +$108`).
  With 32 KB banks (LoROM) the end of a bank is the first address of the next (`80:8000-81:8000`).
- Numbers: `$1F`, `0x1F`, `%00011111` or decimal.

## Module map: `db/modules.txt`

```
# <range, end exclusive>  <module>  <source file under src/>  [run=BB] [image=NAME] [fixed]
C0:00A5-C0:0261  text         text/dialogue.s
C0:8038-C0:882B  worldmap     worldmap/main.s                    run=00
C0:FFB0-C1:0000  system       system/header.s                    run=00  fixed
7E:8000-7E:833E  boot         boot/tile_areas.s                  image=boot
extra boot boot/trace.txt boot/labels.txt boot/data.txt boot/ram.txt
```

- Every ROM byte belongs to exactly one line. A line is one **source file**; consecutive
  lines of one module make up the module. The directory part of the file is the subsystem.
- `module` is the unit of work and the name of the directory under `db/modules/`. There is
  one module per directory of `src/` (module `field` holds the names of every file under
  `src/field/`). `docs/layout.md` lists them all.
- `run=BB`: the bank the code executes in when it is not the bank of the range. The files
  are assembled with that bank, so `jsr`, `jmp` and absolute data references inside them
  resolve at the address the code runs at.
- `image=NAME`: the range is not part of the ROM layout but of a program that runs from RAM
  (linked into `<build>/NAME.bin` and compared with the decompressed blob).
- `extra <module> <file under db/> ...`: more database files of that module, kept outside
  its directory. The file name decides how a file is read (`trace.txt`, `labels.txt`, ...).
- A range may not cross a bank. Files are split at routine starts that nothing falls into.
- Do not edit the ranges, modules or files here: they are generated from `db/layout.txt` by
  `tools/dis/relayout.py` (next section). The options (`run=`, `image=`, `fixed`, `extra`
  lines) are kept from this file when it is regenerated, so an option may be edited here.

### The layout: `db/layout.txt` and `tools/dis/relayout.py`

Which file holds which part of the ROM, and which module owns it, is written once in
`db/layout.txt`, as the **first address** of every source file:

```
# <start>  <module>  <file under src/>  [extra db/modules.txt options]  [# what the file holds]
module text      The dialogue window engine: control codes, text printing and glyphs, ...
C0:00A5  text      text/dialogue.s       # dialogue engine frame, control codes that open windows, ...
C0:0261  text      text/sprite_window.s  # windows drawn with sprites: open, edges, interior tiles
C0:8000  system    system/reset.s        # reset vector entry, start of the game from the file select
7E:8000  boot      boot/tile_areas.s     # tile areas
```

A file runs from its start to the next line's start (or to the end of the block of the module
map it starts in: the ROM, or the boot image). Comment lines above an entry are copied into
`db/modules.txt` above the same file; the comment block at the top of the file is not. The
comment after an entry says what the file holds and a `module <name> <text>` line describes a
module: both are for `docs/layout.md`, which `python tools/dis/layoutdoc.py` writes from this
file and `db/modules.txt` (`--check` tells whether it is up to date).

`python tools/dis/relayout.py` combines `db/layout.txt` with the current `db/modules.txt` and
re-partitions the database:

1. **Module map.** Writes `db/modules.txt`: one line per layout entry; `run=`, `image=` and any
   other option come from the old line the file starts in, `fixed` only when the file starts
   exactly where a `fixed` line starts; options written on the layout line are added or
   replace the inherited one. `extra` lines are kept, with the module of the old one's
   successor. The header comment of the old file is kept.
2. **Checks** (nothing is written when one fails, and the message says what to change):
   every `fixed` line and the start of every block of the old map must start a file; a file
   may not cross a bank or swallow a `fixed` area or join old lines with different options;
   a file that starts where no old line started must start at a routine start that nothing
   falls into, or in data outside every typed range, codec range, jump table and `unit`, and
   no 8-bit branch may cross it.
3. **Address-keyed files.** Every line of `labels`, `comments`, `data`, `operands`, `context`,
   `frames` (by the first address of its list), `trace`, `code.txt`, `seeds.auto.txt`, `*.auto.txt` (and any other `*.txt` of a module
   directory whose lines start with an address) goes to the directory of the module that now
   owns its address (`trace.txt` and `seeds.auto.txt` are read with run addresses). Comment
   lines go with the entry below them, a file's trailing comments with its last entry; lines
   from several old files are merged in address order, each keeping its own order. A range
   (context, data) goes by its start. Generated files keep one copy of their header.
4. **Symbols.** RAM symbols, structs and constants are placed by their users. A `scope=` name
   goes to the module whose code declares the scope (the one with most of it, when the scope
   spans modules); an `in=` name to the module of that code (`db/global/` when it names code
   of two modules); every other name to the one module whose generated source uses it, to
   `db/global/` when several do, and otherwise stays where it was (in the successor of its old
   module). A constant group (third field) moves as one. Struct users also count through
   `of=`, `include=`, `struct of=` data and `X=`/`Y=`/`D=` contexts. Identical duplicates
   (same name and address for RAM, same name and value for constants) are unified; their
   comments are kept. Names are never changed.
5. **Docs and text are left alone**: they are the next step (below). The *successor* of an old
   module, used there, is the new module that received most of its routines.
6. **Proof.** The work is done on a copy in `build/relayout/db`; the copy is loaded and the
   label list (name and address of every label, locals included) is compared with the one
   before; the loader may report no error that was not there before. Only then is the copy
   written back. The summary lists the lines moved per file kind and the modules created and
   removed.

```
python tools/dis/relayout.py --check    # everything on the copy in build/relayout/, nothing written
python tools/dis/relayout.py            # apply (refuses when db/, docs/ or CLAUDE.md has uncommitted changes)
python tools/dis/relayout.py --force    # apply on a dirty tree
python tools/dis/relayout.py --table    # old module -> successor, with the bytes each new module took
```

Running it again changes nothing. After it, when modules were renamed or removed:
`python tools/dis/relayout_text.py --from HEAD` (HEAD = the commit before the relayout, which
leaves its result uncommitted). It reads the old module map and the old `docs/modules/*.md` from
that revision, cuts the old docs into sections (and, where a section's subject is split, into
paragraphs, list items and table rows) and gives each to the new module whose code it names
(addresses, routine and table names inside the old module's ranges); the new
`docs/modules/<module>.md` gets a title, the description and file list from `db/layout.txt`, the
moved paragraphs (each opening paragraph marked with the range it was about) and the moved sections
in address order. Corrections (a forced target for a section, a paragraph to drop, text to cut)
are in `db/relayout_docs.txt`. It then rewrites every mention of an old module or old source
file in `db/`, `docs/`, `tools/` and `CLAUDE.md` to the module or file that holds
what the line talks about (the addresses and names on the line, then in its paragraph or
database entry, then the module of the file the line is in, then the successor).

Then `python tools/dis/trace.py`, `python tools/dis/reloc.py` (code and context ranges are cut
at file boundaries, so both rewrite their files), the build with `--write-src`, `python
tools/lint.py` and `python tools/dis/layoutdoc.py --from HEAD`. `python tools/dis/relayout_verify.py`
proves that only the places changed (a snapshot before, a compare after: label list, label
definitions and source text). The whole tested sequence, with what to do when a step stops, is
`docs/relayout.md`.

To change the layout (split a file that has grown, rename one, move a boundary), edit
`db/layout.txt` and run the sequence above. When `db/modules.txt` gained a `fixed` line or
a new block, relayout stops and names the address that needs a layout line.

## Labels: `labels.txt`

```
# <address> <kind> [name]
C0:012C routine Dialogue_Update
C0:0165 entry   Dialogue_UpdateBody
C0:015F local   clearState
C0:10DA table   Dialogue_CodeHandlers
C3:0748 data    Sound_DriverBlock
C0:2B9A routine
```

| Kind | Meaning | Automatic name | Style |
|---|---|---|---|
| `routine` | start of a routine (callable; shown as a unit by `show.py`) | `sub_C0012C` | `Subsystem_VerbNoun` |
| `entry` | a global label inside a routine: second entry point, jump target from another routine | `loc_C00165` | `Subsystem_VerbNoun` |
| `local` | branch target inside one routine; becomes a ca65 cheap local `@name` | `@loc_C0015F` | lower case, written without the `@` |
| `data` | start of a data item | `data_C30748` | `PascalCase`, optionally `Subsystem_Name` |
| `table` | start of a pointer / jump table | `data_C010DA` | as `data` |

- The generator creates a label for every branch, call and jump target, every jump-table
  entry and every referenced data address without being asked. You only write a line to
  give a label a **name**, to change its **kind**, or to create a label nothing refers to.
- A line without a name sets only the kind. Use it to mark a routine start the analysis
  missed, or (`entry`/`local`) to say that an address the analysis took for a routine start
  is in fact inside the previous routine.
- A name must be unique among all global labels, RAM symbols, constants, structs and
  hardware register names. Local names must be unique between two global labels.
- A `local` that is referenced from outside its routine cannot be a cheap local; `lint.py`
  says so, and the fix is kind `entry` with a global name.
- One line per address. The address must be the first byte of an instruction or lie in
  data. A label in the middle of a pointer-table entry is written as `name = * + 1`.
- Do not write automatic-looking names (`sub_C0012C`) into the file, and do not put the
  address into a name once the thing is understood (CLAUDE.md, "Naming style").
- Ranges rebuilt by a codec get their label from the manifest (`label=` in
  `db/assets/<codec>.txt`); a line here overrides it.
- Labels *inside* codec ranges (sub-tables, lists, records the code refers to) come from
  `db/assets/labels/<codec>/labels.txt`, same format, written by
  `python tools/formats/codeclabels.py write` from the codecs' text labels (never edit them).
  They have the lowest precedence: an address or a name that a module's `labels.txt`, a RAM
  symbol, a constant, a struct or a manifest `label=` already has is left out (the loader warns;
  a module label at such an address simply wins). They belong to no module (no filing check),
  their style and uniqueness are checked, and `lint.py` reports an error when a file is not what
  `codeclabels.py write` would write now (a codec change, or a module label added at one of their
  addresses: rerun `write`). A line without a name gets the automatic name (`data_D9FE2D`).

## Comments: `comments.txt`

```
# <address> head|pre|eol <text>
C0:012C head Runs the dialogue engine for one frame.
C0:012C head   In: A = window index. Out: carry set when the text is finished.
C0:0131 eol  current engine state
C0:0139 pre  not state 2: request it
```

| Tag | Where it goes |
|---|---|
| `head` | comment block above the label at the address (routine header). Several lines with the same address make a block, in file order. |
| `pre` | a comment line of its own, directly above the instruction or data line. Several lines allowed. |
| `eol` | at the end of the instruction or data line. One per address. |

The address must be the start of an instruction, a pointer-table entry, or the start of a
data line. `lint.py` lists comments that did not attach to anything (the usual cause: the
address is inside an instruction, or in the middle of a data row).

## RAM symbols: `ram.txt`

```
# <address> <size in bytes> <name> [part] [scope=NAME[,NAME...] | in=WHERE[,WHERE...]] [of=Struct] [note=free text]
7E:1D01 3 textStreamPtr
7E:A162 1 dialogueState
7E:0006 2 tileCount        scope=mapLoader
7E:0010 2 boxLeft          scope=hitBox,bodyBox
7E:0002 1 stepBlockShape   in=Map_TestVerticalStep,Map_TestTileShapeVertical
7E:0004 2 stepTargetY      in=C1:BAE2-C1:BB4D
7F:0064 2 dmaRequestPool   note=32 requests of 16 bytes
```

- The symbol is used for every operand whose address is known to fall inside
  `address ... address+size-1`: `lda a:textStreamPtr+2`, `sta f:dialogueState`.
- Save RAM is named the same way, at its first bank (`30:6000` with HiROM, `70:0000` with LoROM; the size
  is `[sram]` in `game.toml`).
- Names are `lowerCamelCase` and unique in the whole database. The same address with the
  same name in two files is fine; the same address with two names is an error: use the
  name that is already there.
- `part` after the name says that it lies inside a larger symbol of the same scope on purpose. The innermost name
  wins; without the word `lint.py` warns and names both.
- `scope=NAME` restricts a symbol to code ranges that declare `scope=NAME` in
  `context.txt`. Use it for scratch locations that mean different things in different
  routines (most of the low direct page). A scoped symbol wins over an unscoped one at the
  same address inside its scope. `scope=a,b` makes one symbol visible in several scopes
  (a variable shared by two routine families).
- `in=WHERE` makes a **routine-local** name: the symbol is visible only in that code and
  wins there over every scoped and unscoped name at the address. `WHERE` is a routine name
  or address (the routine from its start to the next routine start), or a range
  (`C1:BAE2-C1:BB4D`, `C1:BAE2+$6B`, end exclusive); several are separated by commas. Use it
  for the direct-page temporaries of one routine (or of a routine and the helper it calls)
  inside a family scope, instead of inventing a scope per routine. The name is still a global
  symbol (unique in the database); two meanings of one address in one routine get two lines
  with ranges. `in=` and `scope=` do not go together.
- **When is an operand's address known?**
  - Long operands (`lda f:$7EA162`): always.
  - Absolute operands (`lda a:$1D01`): when the range has a `DB=` context. Without one the
    operand is assumed to mean bank-0 low RAM (`$0000-$1FFF`) or a hardware register
    (`$2100-$43FF`), which is what those addresses mean with every data bank below `$40`
    and, for low RAM, with `$7E`. Other absolute operands stay raw until a `DB=` context
    says which bank they are in.
  - Direct-page operands (`lda z:$12`): only where the range has a `D=` context. The game
    moves D constantly (object records, stack frames), so nothing is assumed.
- Hardware registers have their standard names built in (`INIDISP`, `NMITIMEN`, `A1T0L`,
  ...; `toolkit/snesdis/hardware.py`). Do not define them.
- `python tools/show.py 7E:1D01` (or the name) lists every instruction that reads or writes
  the address under those rules; `python tools/show.py --dp 12 --module <module>` lists
  direct-page uses of `$12` regardless of context, to help find the context.

In the generated `ram.inc` a symbol below `$7E:2000` has a 16-bit value (`$1D01`) and
everything else a 24-bit value (`$7EA162`); the generator writes `.loword(name)`,
`$7E0000+name` or `<name` where an instruction needs the other form.

## Structs: `structs.txt`

```
struct Actor size=$E0
  $00 2 xPos
  $02 2 yPos
  $8E 2 handler            # field lines: <offset> <size> <name>
end
```

Generates `.struct Actor` in `structs.inc` (padding between fields is filled in; a struct
with overlapping fields and no views is written as a `.scope` of offsets instead, which has
no `.sizeof`). Field references are written `Actor::handler`. `size=` is optional (default:
end of the last field). Struct names are `PascalCase`, fields `lowerCamelCase`; names ca65
reserves (`a`, `x`, `y`, `s`) are errors. A struct is used through a register context (next
section but one), a `struct` data definition, or an operand override.

**Views (unions).** Bytes that hold different things in different code get fields with
`view=NAME`:

```
# illustration of the syntax (only statBlock is in the database)
struct Actor size=$200
  $110 2 targetX
  $114 2 arcState      view=swingArc
  $114 1 missileState  view=missile
  $180 1 typeId
  $180 $80 statBlock   view=stats
end
```

A field line may end with `of=Struct`: the field holds records of that struct
(`$110 $30 missileSlots view=missiles of=MissileSlot`). Operands inside it are written
`Actor::missileSlots+$10+MissileSlot::kind` (record 1), and a context may name the inner
struct's views too (`X=Actor:missiles:trail`). `structs.inc` is not changed by it.

A field with a view is used for operands only where a register context selects the view
(`X=Actor:swingArc`, see [Register context](#register-context-contexttxt)); there the
view's fields win over the plain fields wherever they cover the offset. Without a view the
plain fields apply as before (when two plain fields start at the same offset the one listed
first wins; give the other one a view to make it selectable). In an operand override every
field can be written by name. A struct with views is generated as a `.struct` in which every
overlapping byte range is a `.union` of anonymous `.struct`s, one per view, so `.sizeof()`
still works.

## Constants: `consts.txt`

```
# <NAME> <value> [group]
DIALOGUE_STATE_ACTIVE $02 DialogueState
JOY_START             $1000 Joypad
```

Generates `NAME = value` in `constants.inc`, grouped by the optional third field. A
constant is never applied automatically (the same number means different things
everywhere): it appears in the source where an operand override uses it.

## Register context: `context.txt`

```
# <range> [D=..] [DB=..] [X=..] [Y=..] [scope=..]
C0:012C-C0:0229 DB=$7E D=$0000 scope=dialogue
C2:0F60-C2:1240 DB=$7E D=$0200
C2:3000-C2:3040 X=Actor
C0:0165-C0:0170 DB=?
C1:B17E-C1:B1D0 scope=tileAnim2,mapHeader
C2:1200-C2:1280 scope=+setupHitBox
C2:7802-C2:A000 X=SetupObject|Actor Y=SetupObject|Actor
C1:8425-C1:84C9 Y=ptr
C7:6623-C7:6626 X=offset
C1:2045-C1:204B X=Actor:stats
```

What the code in the range runs with. This is what lets the generator turn `lda z:$29`
into a name: it is the piece of information static analysis does not have.

| Field | Value | Effect |
|---|---|---|
| `DB=` | `$7E`, `$00`, ... | absolute operands are RAM/ROM addresses in that bank |
| `D=` | `$0000`, `$0200`, ... | direct-page operand `$nn` is the RAM address `D+$nn` |
| `D=` | a struct name | direct-page operand `$nn` is `Struct::field` (D points at a record) |
| `X=`, `Y=` | a struct name | `operand,x` / `operand,y` with an operand smaller than the struct is a field of the record X/Y points at |
| `X=`, `Y=`, `D=` | `A\|B\|...` | a list of views tried left to right: the first struct with a field at the offset wins (`SetupObject\|Actor`: a set-up record is also an actor record) |
| `X=`, `Y=`, `D=` | `Struct:view` | the struct with the fields of that view (see [Structs](#structs-structstxt)); `Struct:v1:v2` for two views. For `X=`/`Y=` the views also apply to an indexed operand into an `of=Struct` RAM array of that struct (`actors+Actor::pieceAnimFlags,x` under `X=Actor:pieceAnim`) |
| `X=`, `Y=` | `ptr` | the register holds an address: an indexed operand is a displacement and is written as a plain number (`sta a:$0004,y`), never as a RAM name |
| `X=`, `Y=` | `offset` | the register is a plain offset: the operand names the table it indexes, so an `of=Struct` RAM array is written `actors+$1500,x`, without record fields |
| `scope=` | a name | RAM symbols with the same `scope=` are visible here |
| `scope=` | `a,b` | the scopes are searched in that order (then the unscoped symbols) |
| `scope=` | `+a` / `+a,b` | pushed in front of the scopes the wider ranges give: the inner names win, the outer scope's names still resolve |
| any | `?` | unknown: cancels a value inherited from a wider range |

Ranges may nest; the narrowest range that sets a field wins (for `scope=+...` the narrower
range adds to the wider one instead). Give the range of a whole routine, and a narrower
range where the routine changes the register (`phd / pea $0200 / pld ... pld`). Only write a
context you have proved from the code (`lda #$7E / pha / plb`, the caller's state, or runtime
evidence from the emulator harness).

**View lists.** `ptr` and `offset` end a list (`X=Actor|ptr`: Actor fields where one covers
the offset, a plain number otherwise). A struct in the list applies when the operand is
smaller than the struct and a field covers it; when nothing in the list applies the operand
is written as without the context (RAM name, label). `ptr` is never applied to an operand
that refers to a ROM label (a table indexed by a pointer-sized register is a table): lint
reports it as an error. A direct-page indexed operand (`sta z:$95,x`) is a record field only
where the context also says `D=$0000`: with another direct page the record offset would be
D + operand, so it keeps its RAM name.

## Operand overrides: `operands.txt`

```
# <address of the instruction> <ca65 expression for the value of its operand>
C0:0135 DIALOGUE_STATE_ACTIVE
C0:0167 .loword(Dialogue_CodeHandlers)
C0:0210 <Text_TitleHelp
C0:0214 >Text_TitleHelp
C0:0218 ^Text_TitleHelp
C0:0230 Actor::handler
C0:0240 .sizeof(Actor)
C0:0250 JOY_START | JOY_SELECT
C0:0260 sub_C25775-1
```

For the cases nothing else covers: this immediate is a constant, the low/high/bank byte of
a label, a struct size, a pushed return address (`label-1`). The expression replaces only
the **value**; the generator keeps the instruction, the addressing mode and its size
prefix. Do not write `#`, `a:` or `,x`.

- The generator evaluates the expression and uses it **only if it gives exactly the
  operand bytes in the ROM**; otherwise `lint.py` reports
  `operand override at C0:0147: X = $2 but the ROM has $0` and the raw operand is written.
- Allowed: numbers, names of labels / RAM symbols / constants / hardware registers,
  `Struct::field`, `.sizeof(Struct)`, unary `< > ^ - ~`, `.loword() .hiword() .lobyte()
  .hibyte() .bankbyte()`, binary `+ - * / & | ^ << >>`, parentheses. An expression that
  starts with a parenthesis (`(RingMenu_NameSources & $FF0000)+1`) is written `0+(...)` in a
  memory operand, because ca65 reads `lda f:(X)+1,x` as indirect addressing.
- You may refer to a label by its automatic name (`sub_C25775`, `loc_...`, `data_...`):
  a label is created there if needed, and the reference follows the label when it is named
  later.
- 16-bit immediates that the tracer proved to be code addresses (handler addresses stored
  into object fields) are already written as `#.loword(label)`; no override needed.

## Frame locals: `frames.txt`

```
# <routine address | range>[,<routine address | range>...]  <offset>  <size>  <name>  [# note]
C1:3D48          $01  1  fillByte          # A low byte at entry
C1:3D48          $02  2  address
C1:4297-C1:42CA  $01  1  colourSpec        # A low byte at entry: first colour, count - 1
C1:42CA-C1:42E6  $01  2  coloursLeft
C1:2E94          $08  2  argPosX           # stack argument: posX the far caller pushed last
```

Names for the direct-page operands of code that runs on a stack frame (a `D=frame-$NN`
context, see [Contexts](#contexts-contextautotxt)). Every direct-page operand under
`D=frame` inside the line's code whose value lies in `offset ... offset+size-1` is written
with the name: `sta z:@fillByte`, `lda z:@address+1` (the high byte of the word at `$02`),
`lda [@source],y`, `sta z:@buffer+3,x`.

- **Code.** An address is the routine that starts there (its start to the next routine
  start, like `in=` in `ram.txt`); a range (`start-end`, end exclusive, or `start+len`) is
  taken as written. Several, separated by commas, name one offset in a routine and the helper
  that runs on its frame (a routine called with `JSR` that does not set D: `show.py --frame`
  says "on the caller's frame" for it). Only addresses, not routine names, so that
  `tools/dis/relayout.py` can move the line with its code (it keys the line by the first
  address of the list).
- **Offset** is the direct-page operand as written in the code (`$07` for `lda z:$07`), not a
  RAM address: frame offsets are numbers, they never enter the relocation machinery and never
  become RAM symbols.
- **Size** in bytes: 1, 2 (a word: an access to its high byte is written `name+1`), 3 (a long
  pointer), more for a buffer.
- **Name**: `lowerCamelCase`, by what the cell holds (`spritesLeft`, `paletteLayer`,
  `savedColour`), never by position (`local7`) and never `temp`. A cell that is pure scratch
  for one computation is named after the value (`lowProduct`). Names are local to the
  routine: the same word may be used in every routine. Inside one routine a name stands for one
  offset, and it must not be the name of one of the routine's local labels (`@loop`).
- **Note**: the text after `#` is copied into the source as the comment of the definition.
- **Two meanings of one cell** in one routine: two lines whose ranges do not intersect (as
  above for `$01` at `C1:4297`). A range boundary is the address of the first instruction of
  the new meaning (the store that starts it).
- **Stack arguments, saved registers.** Offsets above the frame are not locals: under
  `D=frame-$NN` the operand `$oo` is the byte at `S at routine entry + ($oo - $NN)`. Position
  0 is the byte S pointed at on entry, 1-2 the return address (1-3 after `JSL`), higher
  positions are the caller's: the arguments it pushed before the call (pushed last = lowest
  position). Positions 0, -1, ... are what the routine pushed, in push order (the `PHD` of the
  prologue first, at 0 and -1, then `PHP`, ...), then the locals the `SBC #n` reserved.
  `python tools/show.py --frame <routine>` prints this layout for the routine's prologue
  (with `phd / php / pha / tsc / sec / sbc #7 / tcd / tcs`: saved D at -1..0, saved P at -2,
  pushed A at -4..-3, locals at -11..-5, so `D=frame-$0C` puts the locals at `$01-$07`, A at
  `$08-$09`, the return address at `$0D-$0E` and the first stack argument at `$0F`). Name
  stack arguments `arg...` by meaning (`argPosX`, `argCount`); a slot the prologue pushed
  (`pushed A`, `saved DB`) that the body uses as a local gets a local's name, with the
  register it starts with in the note (`# A low byte at entry`).

- **Stack cells** (`$nn,s`, `($nn,s),y`). An offset written `s+N` or `s-N` (decimal, or
  `s-$0A`) names a stack *position*, counted as above from S at routine entry, instead of a
  direct-page offset:

  ```
  C0:7C86          s-1   2  price        # A at entry
  7E:C3BF          s-9   1  savedDB      # DB at entry, pushed: both bank operands of the MVN stub
  7E:91B8-7E:91E2  s-5   2  lineLimit    # A at entry ($106 - scanline limit), then the limit
  ```

  The stack-relative operand `$nn,s` at an instruction where S = S at entry + k is the byte at
  position k + nn; every such operand in the line's code whose byte lies in the position range
  is written with the name (`sbc @price,s`, `(@name,s),y` for a pointer, `@price+1,s` for the high
  byte). S is tracked from the routine's start along its flow by the register analysis
  (`toolkit/snesdis/model/regs.py`: pushes, pulls, `TSC/SBC #n/TCS`, `PLD`; a call keeps S), so one line
  covers the routine although the same cell is `$01,s` after one push and `$03,s` after two.
  An instruction whose S is not known (reached with two depths, after a `TCS` of an unknown
  value, or not reached from the routine's start) is never named; the line reports it.
  The constant is the operand for the cell's first byte, so its value depends on the depth:
  inside one cheap-local scope (the routine part up to the next global label) all uses of a
  name must be at one depth (lint error otherwise: give the uses at the other depth a range and
  a name of their own, as `lineLimitInLoop` in `Dma_RunQueue`). Its comment in the source
  starts with `stack:`, so that `@price = $01` is not read as a direct-page offset.
  Names follow the rules above. Two names recur: `enteredA` for the copy of A that the prologue
  pushed (`pha` before `tsc / sbc / tcd / tcs`) when the body reads it back, and `returnA`
  for a slot the epilogue's `PLA` pulls (the pushed A, the high byte of a pushed X, the saved
  DB slot), stored on purpose so that the routine returns a value in A. A saved register read on
  purpose is named after the register (`savedDB`, `savedP`).

**Source form.** A name becomes a ca65 cheap-local constant, defined after the routine's
label (and after every global label inside the routine whose part uses it, because a
cheap-local scope ends at each global label, exactly as for `@loop`):

```
Fx_AllocFilled:
@fillByte = $01                         ; A low byte at entry
@address = $02
@size = $04                             ; X at entry
    phd
    ...
    sta z:@fillByte
```

Why this form (tested with the ca65 of `tools/ext/cc65`, V2.18): `@name = expr` is accepted
and defines a constant whose scope is that of the cheap-local labels: from the previous global
label to the next one, so it is private to the routine part without `.proc`/`.scope` (which
would change the scope of every global label inside the routine) and without prefixes
(`Fx_AllocFilled_fillByte`). The same name in two routines does not collide; a second
definition of one name in one scope, or a name equal to a local label of that scope, is an
assembler error (`Symbol '@x' is already defined`), which `lint.py` reports first. `z:@name`,
`(@name),y`, `[@name],y` and `@name+1` assemble to the same bytes as the number.

**Checks** (`lint.py`): a code spec that is not a routine start or range (error), code with no
instruction under `D=frame` (error), two lines naming intersecting bytes in intersecting code
(error), one name for two offsets in one routine or a name equal to a local label (error), a
line that names no operand (warning), a line filed under the wrong module (warning), a name
that is not `lowerCamelCase` (warning), and operands inside one routine or range of a line
that run on two different frames (error: split the range; the routines of a comma list may
each have their own frame size, since the name stands for the D offset). For stack cells: code
with no stack-relative instruction (error), a line that names no operand (warning, with the
instructions whose S is unknown), one name at two depths in one scope (error).
`lint.py` prints `frames: frame operands named N of M` and `frames: stack-relative operands named
N of M` (per module, or for `--module`).

**Helpers.** `python tools/show.py --frames <module>` lists the routines with frame operands:
frame value (`frame-12`; `caller-23` for a helper on its caller's frame), named / total, the
offsets still unnamed. `python tools/show.py --frame <routine>` prints the prologue, the
position of every pushed register, and for every offset used: its position, its name, the
number of uses and the access widths (`r8` read byte, `w16` word write, `ptr24` used as a long
pointer), what the byte is (local, saved register, return address, argument) and the
addresses of the instructions; then every stack-relative operand with S at the instruction
(from the entry), the operand, the position of its byte, its name and what was pushed there.

## Data: `data.txt`

Everything that is not code is data. Untyped data is generated as `.incbin` of a slice cut
from `baserom.sfc` at build time. A line in `data.txt` gives a range a type:

```
# <range | start +len> <type> [key=value ...]
C0:3297-C0:339F ptr16 to=code
C1:E000-C1:E090 ptr16 bank=C9
C2:D440-C2:D446 ptr24
C0:33C2-C0:33CA bytes cols=4
C0:33CA +$10    words
C8:E000 +$400   struct of=Actor
C0:33E0-C0:33F0 fill
D8:0000-D8:1000 text
CA:1000-CA:1400 asset path={build}/assets/foo/bar.bin
```

| Type | Generated as | Options |
|---|---|---|
| `ptr16` | `.addr .loword(Label)` per entry; creates labels at the targets | `bank=BB` bank the pointers point into (default: the bank the table runs in); `to=code` targets are code (they become routine starts and count as callers in `show.py`) |
| `ptr24` | `.faraddr Label` per entry | `to=code` |
| `bytes` | `.byte` rows | `cols=N` values per line (default 16) |
| `words` | `.word` rows | `cols=N` (default 8) |
| `longs` | `.faraddr` rows of 24-bit values | `cols=N` (default 4) |
| `struct` | one `.byte` row per record | `of=StructName` (required) |
| `fill` | `.res N, $xx` (the bytes must all be equal) | |
| `text` | `.incbin` (a marker for the text codec; text never goes into the source) | |
| `asset` | `.incbin` of a built file, with the same checks as a manifest line | `path=` |

- **No game content in git.** `bytes`, `words`, `longs` and `struct` are listed in the
  source only for small tables next to code: at most 256 bytes per definition, in a file
  that contains code. Anything larger stays an `.incbin` (the type is still recorded and
  the labels and comments still apply). Pointer tables are layout, not content, and are
  always written out.
- A range must lie inside one source file, must not overlap code, and its length must be a
  multiple of the element size. `ptr16`/`ptr24` over a jump table the tracer found replaces
  it; other overlaps between definitions are errors.
- A pointer whose target is not in the ROM or the boot program is written as a number.
- Jump tables at `jmp (table,x)` / `jsr (table,x)` are found by the tracer and need no
  line. If the tracer got the length wrong, fix it with `tablelen` (see [Tracing](#tracing)).
- Rows break at labels, so to name or comment the third entry of a table put a label at
  its address.
- Whole formats (maps, graphics, scripts, sound) belong to a codec and its manifest, not
  here.

## Relocation: generated contexts, operands and pointer fields

The source is relocatable: operands and data words that are addresses are written as
label / RAM-symbol references, so code and data can move. Most of that is derived
automatically by `python tools/dis/reloc.py` (run after the tracer; it is the owner of
the files below) into three **generated** files per module. Never edit them; a
hand-written line always wins over a generated one.

| Generated file | Hand-written counterpart | Written by |
|---|---|---|
| `context.auto.txt` | `context.txt` | `toolkit/snesdis/model/regs.py`: static propagation of D and DB |
| `operands.auto.txt` | `operands.txt` | `toolkit/snesdis/model/ptrs.py`: pointer immediates, with the evidence after `#` |
| `data.auto.txt` | `data.txt` | `toolkit/snesdis/model/ptrs.py`: pointer tables inside data / codec ranges |

```
python tools/dis/reloc.py            # regenerate the three files in every module
python tools/dis/reloc.py --stats    # also print D/DB known / conflicting / unknown counts
python tools/dis/reloc.py --romread build/emu/coverage/merged.romread.tsv   # also the runtime rule below
```

### Contexts (`context.auto.txt`)

Same format as `context.txt`. `regs.py` follows `PHK/PLB`, `LDA #imm/PHA/PLB`,
`PEA/PLB/PLB`, `PHB..PLB`, `LDA #imm/TCD`, `PHD..PLD`, `TDC/TCD` copies, the frame prologue
and entry states that all callers agree on. Extra value:

- `D=frame-$0D`: the direct page is the routine's stack frame (D = S at entry - `$0D`, from
  `PHD / TSC / SEC / SBC #n / TCD / TCS`). Direct-page operands there are frame locals and
  never get a RAM symbol (never `ram_` names): they are written `z:$nn`, or `z:@name` where
  `frames.txt` names the offset ([Frame locals](#frame-locals-framestxt)). A hand-written
  `context.txt` line may say `D=frame-$NN` too, where the analysis loses the frame for a
  reason the code proves (the comment says why).

Where a hand-written context and the runtime disagree, the hand-written one is wrong
(the generator follows it anyway). The emulator harness's coverage file
(`tools/emu/coverage.py`) gives the runtime D/DB per executed instruction to check against.

**Struct binding.** `X=Struct` / `Y=Struct` / `D=Struct` in `context.txt` make
`lda a:$0010,x` (operand smaller than the struct) `Actor::field`; struct contexts win over
RAM symbols for indexed operands (`z:$95,x` only under `D=$0000`). `X=offset` switches the
record naming of an `of=` array off where the index is not a record base. A RAM symbol with `of=Struct` in `ram.txt`
(`7E:E000 $1600 actors of=Actor`) makes every operand inside it `actors+$N+Actor::field`
(`$N` = record start), so fixed-slot references need no per-operand override. An indexed
operand into such an array takes the views an `X=`/`Y=Struct:view` context selects
(`lda a:.loword(actors+Actor::missileSlots+MissileSlot::kind),x` under `X=Actor:missiles`); a
fixed-slot operand with no index register needs an operand override for a view field.
A struct can include another one with the same layout from offset 0:
`struct SetupObject size=$200 include=Actor` names the offsets SetupObject defines with its own
fields and every other offset with the Actor field that covers it (`Actor::hp`).

**Unnamed RAM.** An operand whose RAM address is known but has no symbol in any `ram.txt`
is written with an automatic name `ram_7E1234` (defined in `ram.inc`); it becomes the
real name when somebody adds a `ram.txt` line. Field and RAM names that ca65 reserves
(`a`, `x`, `y`, `s`) are rejected by lint.

### Pointer immediates (`operands.auto.txt`)

Same format as `operands.txt`. Each line was proven by data flow (the rule is named after
`#`): `retaddr` (`PEA`/`LDA #/PHA` of a return address, `label-1`; also `pea next-1 : jml [cell]`, a call
through a pointer, which the tracer follows like a call), `upper` (the immediate with bits 8-23 of a code
address stored in a `hook` cell), `ptrarg` (routine
arguments, below), `mvn` (MVN source bank + `LDX #` source), `ptr24` (`LDA #lo / STA cell`
with `LDA #bank / STA cell+2` where `cell` is dereferenced as `[cell]`), `xptr`
(`LDX/LDY #addr` used as the index of a bank-start operand `lda f:$C20000,x`). An immediate
that only *looks* like an address is left alone. Also: `ptr24 base (+ADC offset)` (`lda #base /
clc / adc offset / sta cell`), and `banktable runtime` (`lda f:$D00000,x` with a 16-bit index is
a table at the bank start, not a pointer in X, when every ROM address the emulator saw it read lies
inside the object at the bank start; needs `--romread`, and without it `reloc.py` keeps the
committed `banktable` lines). More rules, each named after `#`:

- `xcell`: a RAM cell that is loaded into X/Y as the index of a bank-start read; immediates
  stored to it (`lda #`, `ldx #`, `adc #`) are pointers when the target is data.
- `xptr adc`: `clc / adc #base / tax` feeding a bank-start read.
- `ybase`: `ldy #imm` (>= $100) before `lda [cell],y` within 8 instructions, where the cell's
  low word never comes from an immediate and its bank is one immediate (the table base is the
  Y immediate, e.g. the stat tables).
- `jmlstub`: `lda #$5C / sta C`, `lda #lo16 / sta C+1`, `lda #bank / sta C+3` builds a `JML` in
  RAM; the immediates are the target.
- `retptr`: `lda #imm / [clc|sec|rep|sep] / rts` returning an address inside a range of the
  set-up object codec in the code's bank (the action-list choosers of the object code).
- `ptrimm`: a hand seed (below) for an operand whose bank data flow cannot reach.

To mark one by hand, write an `operands.txt` line (`.loword(Label)`, `^Label`) or a `ptrimm`
seed.

### Pointer fields (`data.auto.txt`)

```
C8:4000 +$400 ptr16 bank=C8  # loaded at C0:BEEB, used as the index of C0:BEF0
CC:E270 +$C ptr24            # loaded at C1:F586/C1:F58F as address and bank
```

Words / longs inside **untyped data or codec (asset) ranges** that are pointers. Unlike
`data.txt` types they do not change how the range is generated: the generator splices
`.addr .loword(Label)` / `.faraddr Label` into the middle of the `.incbin`, so a codec range
can hold pointers into code that follow the link (the object set-up scripts' handler
words at `C1:61F7...` are done this way). Out-of-ROM values stay raw, and a `ptr16`
value `$FFFF` is taken as an end marker. A zero word is not exempt: with a ROM bank (`bank=C8`)
offset 0 is a ROM address, so the word is written against the label at the bank start and moves
with it. Where 0 means "none" to the reader, leave that entry out of the run (the colours word
DC:FB29 of the target-burst definitions was such a case, [relocation.md](relocation.md)).

**Codec link feed.** `reloc.py` also asks the codecs for the pointer words inside their own
binaries and writes them as pointer fields (the `why` comment says which feed): the animation
codec's label and `call` operands (`tools/formats/anim/bank.py` `pointer_fields`), the columns
of the vm type table `D0:0000` (16-byte records, words at +5/+7/+$B/+$D) that hold animation
labels in bank `$D1`, and the set-up codec's `*_ptrfields` report (`tools/formats/setup/`). The
static shift check cannot see a pointer inside a codec binary, so these must come from the
codec; a codec whose text form names its own internal targets but does not offer such a feed
breaks shifted builds silently. The misc codec (`tools/formats/misc`, HUD, world map sprite
blocks and frame lists, Fx tables) has no such report; `reloc.py` assembles its text form and
takes every `.word` with a label argument and every `.fxeffect list=` operand as a pointer
field (`why` = "misc codec label words").

### Directives in `db/seeds.txt` / `trace.txt` used by relocation

| Line | Use |
|---|---|
| `ptrarg <routine> X\|Y\|A\|$cell bank=A.lo\|A.hi\|BB\|$addr` | the routine takes a ROM pointer in that register (or RAM cell: the last `ld? #imm / st? $cell` before the call); the immediate loaded into it before each call (or jump into it) is a pointer, the bank comes from A's low/high byte, a constant bank or the last store to `$addr` (with `$cell` and `bank=A.lo`, the `lda #BB` before the call is written `#^Label` too); the walk back stops where the register is changed otherwise |
| `ptrimm <site> bank=BB` | the 16-bit operand of the instruction at `site` (immediate or absolute) is an address in bank `BB`; write the data flow that proves the bank in the comment; `BB` = `7E`/`7F` names an address inside the boot program (overlay) |
| `ptrfield <addr> ptr16\|ptr24 [bank=BB\|bankat=+N\|bankat=-N] [base=BB\|lin=BB] [flags=MASK] [stride=N count=K]` | pointer fields found by hand (written to `data.auto.txt`); `bankat=-2` takes each entry's bank from the ROM byte 2 before the word (records that keep bank and address apart, e.g. `SetupGfx_Entries` D0:BC52). For a `ptr24` that does not hold the address itself: `base=BB`, its third byte is the bank minus `BB`; `lin=BB`, it counts banks of 32 KB from `BB`; `flags=$800000`, these bits are no part of the address. This game has none |
| `notptr <range>` | nothing in the range is a pointer: `reloc.py` guesses no table there |
| `wramptr <ram> ptr16\|ptr24\|ptrlo bank=BB [stride=N count=K]` | a WRAM cell that holds a ROM address in bank `BB` (`ptr24`: bank from the cell, write `bank=00`; `ptrlo`: only the low byte is left). Not used by the build: input of `tools/emu/wramptr.py decl` for copies its data-flow rules cannot follow; evidence (store sites, trace) in the comment |
| `wramstack <ram>-<ram> [banks=BB,..]` | stack memory for `tools/emu/wramptr.py`: return addresses, long pointers, pushed addresses in the listed banks and saved flags are accepted there |
| `entry <addr> [D=..] [DB=..]` | documented entry convention (interrupts, VM handlers) |
| `ijump <site> [slot=$off] <targets...>` | known targets of a jump whose address comes from elsewhere: a `JMP (abs)` through RAM, an RTS/RTL that enters a pushed address, a jump into a copy in RAM (the target is then the ROM code of the copy or where it comes back). Without targets the jump only counts as settled by its `slot` |
| `immarg <routine> X slot=$off m16 x16 [bank=A]` | immediates passed in X (or A, Y) are handler addresses; `bank=` is the register that holds their bank (without it: the bank of the caller) |
| `hook <cell> m8 x16` | a RAM cell (`$0125` or `7E:0125`) that holds a 16-bit or 24-bit code address: immediates stored in it are entry points with these widths. The bank is the one stored in the third byte, or in the upper half of a 16-bit store to the second (`ldx #low : lda #upper : sta $0126 : stx $0125`), else that of the code that stores the address |
| `unit <range>` | addressed by computed arithmetic (index * size), moves only as one piece: the shift test inserts nothing inside, a rotation cut never splits it, and a `--mod` size change inside it is refused |
| `align <range> <n>` | a reader takes meaning from the low bits of addresses inside the range (the set-up sprite scripts tell a frame address from a command byte by bit 0): the range keeps its address modulo `n`. A shifted or modified build moves it only by a multiple of `n` (next section); the normal build is not changed. The start must be an item start (an instruction, a label, a typed, table or codec range) and the range must lie in one source file (lint) |

### Layout

Each bank is one memory area; the files of a bank follow each other with no fixed start,
and the free space at the end of the bank (and long fill runs) absorbs growth. A line in
`db/modules.txt` with `fixed` starts an area of its own at its address (the header, and the
graphics/tile pools that are addressed by bank + computed offset; the reasons are in the
comment at the top of `db/modules.txt`).

### Shifted builds

```
python tools/build.py --build-dir build/<name>-shift --shift pad=16            # 16 bytes before the first routine of every code region
python tools/build.py --build-dir build/<name>-shift --shift pad=16,data=16    # also between data ranges
python tools/build.py ... --shift pad=16,areas=BANK_C1+BANK_C2      # only these areas (names from shift-report.txt)
python tools/build.py ... --shift pad=16,at=C6:4000                 # only before these addresses
python tools/build.py ... --shift rotate                            # move the first file of each area to its end
python tools/build.py ... --shift rotate=256                        # the same, every distance a multiple of 256
python tools/build.py ... --shift shuffle=1                         # the routines and tables of each bank in another order (the number picks the order)
python tools/build.py ... --shift shuffle=1,keep=256                # the same, every distance a multiple of 256
python tools/build.py ... --shift pad=16,cdl=FILE                  # fill-run evidence from this CDL, see below
```

The padding needs room in the bank: free space at its end, or runs of `$00`/`$FF` that end a file
or are followed by code. A run that ends an object (a label or range starts right after it) also
counts when the emulator never read or executed it while running the original: the padded builds
take that decision from `db/unread_fill.txt` (written and checked by `tools/dis/unreadfill.py`;
docs/relocation.md, "How to run the proof"). `cdl=FILE` (a Mesen code/data log of the original
ROM) decides from that log instead, `cdl=none` takes no such run. Most banks are
full, so `pad` reaches only some areas (the report says `no room` for those without a free byte;
an area with room for only some insertions takes the ones that fit, in address order); `rotate`
needs no room and moves something in every area that is not `fixed`. `shuffle` needs none either, and it is
the one that parts neighbours: a table read past its end, or from the address of the one before it, needs a `unit` line to stay whole there.

A ROM of a shifted or modified build is called `som.unchecked.sfc`, its map `shift-map.unchecked.tsv`, until the build has passed,
and they keep these names when it has not. `--moved [NAME=SPEC ...]` builds several in one call, in `<build-dir>-NAME`.

A shifted build is checked statically (`tools/dis/shiftcheck.py`, report in
`<build>/shift-report.txt`) and prints `SHIFTED BUILD OK` only when:

- every original byte is placed in the ROM or is filler the layout leaves out, no two pieces
  overlap, and every new byte no piece covers is filler;
- every byte that differs from the original lies in a symbolic field; codec ranges have no exception;
- every symbolic field, changed or not, holds its moved target. The expected value comes from the
  original bytes and the layout map, not from the expression the generator wrote: the original value is
  resolved to the byte it addresses (program bank, data bank of the register context, its own bank
  byte, or the bank the database names), that byte is looked up in the map, and the emitted field is
  compared with the address found, by width, displacement, bias or bank / high / low part;
- the re-compressed boot program decodes to the linked image, and that image passes the same two rules;
- every label in the linker's label file is where the map has it;
- a value it cannot resolve is a failure, never a pass.

The report has a table of the fields by kind (`KINDS` in `shiftcheck.py`): how many there are, how many targets
moved, how many values changed; and what the bytes alone do not prove: the fields whose bank comes from
the database, bases below their table, operands pinned by a constant. `<build>/shift-fields.tsv` lists every
field, and `python tools/dis/shiftcheck.py coverage DIR...` adds builds up and counts the fields no build
changed (`--list FILE` names them). `python tools/dis/shiftcheck.py selftest` (part of `make check`) runs
the check on a made-up program with one fault at a time (`shiftcheck_test.py`); every fault must be refused.

The build can also be run against the original with `tools/emu/compare.py`. A raw operand that breaks a
shifted build is a missing context, override or pointer field. The report's `imm-data` class
also lists 16-bit immediates equal to a data label of a bank that a nearby instruction loads as
a bank immediate (`lda #$D2` within 48 bytes): `lda #$C680 ... lda #$D2` is a DMA source that
needs a `ptrimm`. The runtime check of the WRAM of a shifted build is `tools/emu/wramptr.py`
(see `docs/relocation.md`).

**Alignment.** Every `align <range> <n>` line (table above) is honoured by the shifted and the
modified builds, in this order: `rotate` takes the first rotation candidate of an area that moves
every aligned range of the area by a multiple of its `n` (the whole first file, a cut inside it, or
the first two or more files; an area with no such candidate is not rotated); then, for a range that
would still move by a wrong amount, `n - k` bytes are left out of a fill run that the layout places
in front of the range (after the aligned range before it), or else `k` bytes of `$FF` padding go in
front of it (`.res k, $FF ; alignment padding`), taken from the free space at the end of the area or
from fill runs after it. In a `--mod` build the size changes of the edited codec ranges count as
well, and a size change of a codec range strictly inside an aligned range by a non-multiple of `n` is
an error. Each aligned range gets an exported marker `__align_XXXXXX` in those builds; after the
link the check compares the marker's address in the label file and every layout piece that overlaps
the range with the original: a broken rule is `alignment broken: ...` in `shift-report.txt` and
`SHIFTED BUILD FAILED` (a `--mod` build fails and writes no ROM). The report line
`alignment (align lines in db/seeds.txt): N rule(s), K fix(es)...` lists what was done.

The boot program is built in two passes: the assembled program (`<build>/boot.bin`) is
LZ-compressed into the slot at `C7:7C00`, so changes to the boot module reach the ROM. An edit of
`assets/lz/boot_program.bin` does not: a `--mod` build refuses it.

## Tracing

Which bytes are code, and with which register widths they are decoded, is decided by the
tracer (`tools/dis/trace.py`), a pure function of the ROM and the seed files. It follows
control flow from the seeds, tracks the M and X flags through `REP`/`SEP`/`PHP`/`PLP` and
across calls, and reads jump tables at indexed jumps. The result is
`db/modules/<module>/code.txt`:

```
code C0:0000-C0:000C m8 x16 t1
jumptable C0:3297-C0:32BB site=C0:2BA0 bank=C0 m8 x16 call
immptr C2:1234 C2:59F7
```

`code.txt` and `seeds.auto.txt` are generated: never edit them. Change the inputs.

### Tiers

| Tier | Margin in `show.py` | Meaning |
|---|---|---|
| `t1` | (none) | reached from an interrupt vector or a hand-verified seed by static tracing |
| `t2` | `?` | heuristic: follows traced code directly and decodes cleanly, or a hand seed without proof |
| `t3` | `??` | heuristic: found inside a data gap by decode statistics |

Tier 2/3 code is *probably* code. It builds byte-identically either way (an instruction
and its bytes are the same thing), but its labels, widths and extents can be wrong. Bank
`C2` is mostly tier 2/3: its routines are reached through handler addresses stored in
object records and through script interpreters, which static tracing cannot follow.
Runtime evidence from the emulator harness (`tools/emu/`) will confirm or reject it.

### Seed files: `db/seeds.txt` and `db/modules/<module>/trace.txt`

Addresses in these files are **run addresses**: the bank says where the code executes
(`00:8004` for the reset vector target, `7E:AF0B` for the boot program).

```
seed 00:8004 m8 x8 t1 entry      # start tracing here with 8-bit A and index, tier 1
seed C9:FD80 m8 x16 t3           # orphan code found by hand, not proven
notcode C2:ED00-C2:EE00          # never decode these bytes as code
tablelen C0:1763 10              # the jump table read at this dispatch site has 10 entries
hook $0125 m8 x16                # code addresses stored in this RAM cell are entry points
preserve C1:4C30                 # calls to this routine return with the caller's M/X
skipcall C7:D000                 # do not trace into this call target; continue after the call
nobranch 7E:B856                 # do not follow the taken edge of this conditional branch
setmx 00:E903 m8 x16             # decode this instruction with 8-bit A, 16-bit index whatever path reaches it
noexit 7E:A74A                   # this RTS/RTL is not a return of its routine
immslot C2:0000-C2:A000 $008E m16 x16
overlay 7E:8000 lz C7:7C00
```

| Line | Use |
|---|---|
| `seed <addr> m8\|m16 x8\|x16 tN [entry]` | Start of code. `entry` = not a routine start (a continuation). Use `t1` only with proof written in a comment on the line (a vector, an installed handler, a pointer you followed); otherwise `t2`. |
| `notcode <range>` | The tracer and the heuristics stay out of the range. The way to reject wrong tier 2/3 code. |
| `tablelen <site> <n>` | Fixes the length of the jump table used by the `jmp (abs,x)` / `jsr (abs,x)` at `site`; a `$0000` word inside that length is an empty entry (without the line it ends the table). |
| `preserve <addr>` | The routine leaves M/X as the caller had them (context switches, routines that return through several paths with different flags but restore P). |
| `skipcall <addr>` | A call target that is data or outside the game; the call is treated as returning with unchanged flags. |
| `setmx <addr> m8\|m16 [x8\|x16]` | The instruction at `addr` is decoded with this A and/or index width whatever path reaches it, and the code map starts a range there. For a width the propagation gets wrong (a fall-through that never happens, a heuristic seed with the wrong state); give the proof in a comment. |
| `nobranch <addr>` | The taken edge of this branch is not followed (an original bug that reaches code with the wrong register width). |
| `noexit <addr>` | An `RTS`/`RTL` used as a jump to a pushed address: not a return, its flags do not count as the routine's exit state. |
| `immslot <range> <operand> m16 x16` | Inside `range`, a 16-bit immediate that is stored to this operand (`lda #imm / sta $008E,x`) is the address of code in the same bank, entered with the given widths. Records that a variable holds handler addresses. |
| `overlay <ram addr> <packing> <rom addr>` | A packed program that runs from RAM (only in `db/seeds.txt`). The packings (`lz` here) are a plug-in of the game ([game-profile.md](game-profile.md#plug-ins)). |

### Running the tracer

```
python tools/dis/trace.py --check            # retrace, say which modules would change, write nothing
python tools/dis/trace.py --module <module>  # retrace, rewrite only that module's code.txt
python tools/dis/trace.py --set-run          # also write run=BB for files whose code runs in another bank (a new game)
python tools/dis/trace.py                    # rewrite every module's code.txt
python tools/dis/trace.py --accept-drop      # the same when much code is lost on purpose
python tools/dis/discover.py                 # redo the heuristic search (every module's seeds.auto.txt, ~1 min)
```

When the trace finds clearly less code than the recorded map (more than `[trace] max_drop` percent, 1 by
default), it prints `CODE LOST` with the calls it could not follow and writes nothing.

After adding a `seed`, `notcode` or `tablelen` line to a module's `trace.txt`, run
`trace.py --module <module>` and then the build. If `--check` says that other modules
change too (the seed reaches code in another module), run the full `trace.py` and commit
the changed `code.txt` files with the seed. The tracer prints a summary line; `operand-width
conflicts` must stay 0 (an instruction reached with two different immediate sizes), and it
reports any instruction that overlaps another.

`discover.py` finds tier 2/3 code and writes it as `seed ... n=<order>` lines into
`seeds.auto.txt`. To **reject** one of its finds, add `notcode <range>` to `trace.txt`; to
**confirm** one, add a `t1` seed with the evidence. Do not edit `seeds.auto.txt`.
A seed that starts in a `notcode` range, or inside the operand of an instruction traced from
another seed, is not traced: `trace.py` lists it as "not traced" and the next `discover.py`
run leaves it out. Neither counts as an error. `trace.py` exits with status 1 when the trace
does damage (a bad opcode, an overlapping instruction, an operand-width conflict, a call
into the I/O area, the same bytes running in two banks, code running into `notcode`) and,
with `--check`, when the code map would change.

## Asset manifests: `db/assets/<codec>.txt`

A codec that can rebuild a ROM range from files under `assets/` claims the range with a
manifest. One manifest per codec, plain text, one range per line:

```
# db/assets/lz.txt
# start    end(exclusive)  path of the built binary          optional key=value fields
C7:7C00    C7:B464         {build}/assets/lz/C77C00.lz       label=BootProgram_Lz
DB:8000    +$1A31          {build}/assets/lz/DB8000.lz       note=free text to the end of the line
```

- `start` and `end` are SNES addresses in the canonical ROM bank, written
  `C7:7C00`, `C77C00` or `$C77C00`. `end` is exclusive. A range may not cross a bank or a
  source-file boundary of `db/modules.txt`. `+len` is accepted in place of `end`.
- `path` is the file `build.py` will `.incbin` in place of the ROM slice. `{build}` is
  replaced by the active build directory (`build/<name>`), so concurrent builds do not
  share outputs. A path without `{build}` is taken relative to the repository root
  (use this for a binary that already sits under the gitignored `assets/`).
  Never point at a file that is tracked by git.
- Optional fields: `label=Name` gives the range a label (otherwise `data_C77C00`);
  `note=...` is free text to the end of the line.
- `#` starts a comment. Blank lines are ignored.

Optional build step, at most one per manifest:

```
!build {python} tools/formats/lz/cli.py build --build-dir {build}
```

`build.py` runs the command from the repository root before assembling (`{python}` is the
interpreter running the build, `{build}` the build directory). The command must create
every `{build}` path listed in the manifest, must be quiet on success, must only write
under `{build}` and must be safe to run at the same time as another build with a
different `{build}`. If the binaries are produced some other way (already in `assets/`),
leave the `!build` line out.

What `build.py` does with a manifest line:

1. If the file exists, its size equals `end - start` **and its bytes equal the ROM range**,
   the range is assembled from the file.
2. Otherwise (missing file, wrong size, different bytes, failed `!build`) it depends on
   whether the asset tree holds edits of that codec, that is files that differ from their
   extraction record (next section):
   - **edited codec**: the difference comes from the edit; the range falls back to the ROM
     slice, so that the normal build still gives the original ROM. The build prints one
     summary line (`warning: 10 codec range(s) come from the ROM because the asset tree is
     edited (misc: menus_v2.txt); build the edits with --mod`) and the message of a failed
     `!build` step (an edit can make it fail: the misc build refuses a text shorter than its
     range); the result line says how many ranges fell back. `--strict-assets` turns this
     into `MISMATCH`. Build the edits with `--mod` ([modding.md](modding.md)).
   - **unedited codec**: the extraction record keeps an unedited tree in the form the codecs
     write, so the difference can only be a tool bug. It is an error in every build:
     `error: <manifest line>: <file> differs from the ROM at +$1C (C7:7506), and the misc files
     are not edited` (or `was not built`, `is N bytes, the range ... is M`, `build step
     failed`), then `BUILD FAILED: ... (no ROM was built)`, exit status 2.
3. Ranges may not overlap each other, typed data, or traced code; an overlapping line is
   ignored and reported by `python tools/lint.py`.

`--no-assets` ignores all manifests (every data range from the ROM): the quickest way to
tell a codec problem from a database problem.

### Modified builds: `--mod`

```
python tools/build.py --build-dir build/<name>-mod --mod [--assets DIR]
```

The opposite of rule 1 above: the codec build steps run on the asset tree as it is (`assets/`,
or `DIR`; the codecs read `SOM_ASSETS` and accept size changes under `SOM_MOD=1`, which
`--mod` sets), every built file is used even when its content or size differs from the ROM,
the SHA-1 is not compared, the SNES header checksum is recomputed, and a report lists the
ranges that changed, their size change, where they ended up and the free space of each area
touched. What follows a range that grew or shrank moves (the linker lays out each area in
order) and every reference the database knows follows it; references *into* a changed range
(`Label+N`, pointer fields, labels inside it) are written with the new offset; the codec labels
of `db/assets/labels/` are placed where the codec puts them in the edited tree (the label
providers of `tools/formats/codeclabels.py` run on the edited texts). An operand that points into
a codec range is written against the nearest label at or before its target inside the range
(an interior codec label, `Menu_TileBlocks_77D1+4`, not `Menu_Layouts+n`), so it follows that
label; a reference whose bytes from the range start to the target are unchanged by the edit is
remapped by that offset. A size change
in a `fixed` file or inside a `unit`, or growth beyond the free space of the area (free space
at its end, then `$00`/`$FF` padding runs inside it), stops the build with a message naming
the range, the area and the byte counts; no ROM is written then. A normal build (no `--mod`)
never sees `SOM_MOD`, sees `SOM_ASSETS` only when `--assets` is given, and behaves as
described above. Where the pointers of an edited range are, the codecs say themselves
(`edited_fields` in `tools/formats/plugin.py`, `tools/formats/edited.py`): the text form names them. `make edit-fields`, a part of
`make check`, compares what they say about the unedited data with the database. For the other codecs the build compares old and new bytes, and
stops when a pointer lies between two edits of one range. The manual for modders,
with what can grow and what cannot: [modding.md](modding.md).

### The extraction record: `<tree>/.extracted/`

When a codec changes the text it writes (its format, a label name, a comment), a tree extracted
before the change no longer fits it. Every asset tree therefore carries a record of what was
extracted into it: `<tree>/.extracted/<codec>.json` (the *tools stamp*, a SHA-1 over every file the
codec plug-in lists as its sources: `tools/formats/` and the code the codecs share, `tools/spc700/`, and the SHA-1 of each file as extracted) and a pristine copy of each file under
`<tree>/.extracted/pristine/`. `build.py` checks it before the codec steps (`tools/assettree.py`):

- stamp unchanged: nothing to do;
- stamp changed: the ten codecs are extracted afresh into `<build>/fresh-assets/` (about 5 s, once per
  build directory) and each file of the tree is compared with the record and the new extraction:

| file | the codecs now write | what happens |
|---|---|---|
| unedited | the same | nothing |
| unedited | something else | replaced by the new extraction |
| edited | the same as before | kept: it is your edit, still in the current form |
| edited | something else | **conflict**: the file is not touched |
| missing | | extracted |
| no record (tree older than records), differs | | normal build: moved to `.extracted/backup/<time>/` and re-extracted; `--mod`: conflict |

A conflict stops every build (`--mod`: `MOD BUILD FAILED`, `--strict-assets`: `MISMATCH`, a plain
build: `BUILD FAILED: the asset tree needs migrating`); no ROM is written. The message names each
file and the way out:

```
python tools/assettree.py status    [--assets DIR]          what differs, per file
python tools/assettree.py migrate   [--assets DIR] [FILE]   carry the edits over: three-way merge onto the
                                                            new extraction (label renames only for a tree
                                                            without records); originals in .extracted/backup/
python tools/assettree.py reextract [--assets DIR] FILE...  drop the edits, take the new extraction
python tools/assettree.py adopt     [--assets DIR] FILE...  keep the files as they are
```

A merge that conflicts leaves your file as it was and writes the merged text with conflict markers to
`.extracted/merge/`. Nothing in the tree is ever deleted. Codec authors no longer rename a text file
(`_v2`, `_v3`) when its form changes; a renamed label should still be listed with its old name where
the codec has a rename table (`setup/listnames.py` `LIST_RENAMES`: the set-up codec accepts either name).

`--assets DIR` also works without `--mod`: a normal build of another tree, still compared with the ROM.

## Build and check

### `python tools/build.py [--build-dir build/<name>]`

Loads the database, generates the source into `<build>/src`, cuts the data slices into
`<build>/rom`, runs the codec build steps, assembles what changed (in parallel), links
`<build>/som.sfc` (and `<build>/boot.bin`, the RAM program) and compares with
`baserom.sfc`:

```
MATCH: build/core/som.sfc is byte-identical to baserom.sfc, SHA-1 8133041a... (226 codec range(s) used, 0 fell back to the ROM)
```

or `MISMATCH` followed by the first differing offsets, each with its SNES address, source
file and nearest label. Exit status is 0 only on `MATCH`.

| Option | |
|---|---|
| `--build-dir DIR` | where everything goes (default `build/default`). Use a directory of your own (`build/<name>`); builds with different directories can run at the same time. |
| `--clean` | delete the build directory first |
| `--strict-assets` | a codec range that cannot be used is a failure (also the fallback of an edited codec) |
| `--no-assets` | ignore `db/assets/*.txt` |
| `--map` | also write `som.map` and `som.labels` (ld65 map, VICE label file) |
| `--jobs N` | assembler processes (default: CPU count) |
| `-q` | print only the result line |
| `--write-src` | also write the source tree to top-level `src/`, the committed copy of the generated source (refresh it with a change to the database); a normal build never touches `src/`. |
| `--mod` | modified build from the asset tree as it is, not compared with `baserom.sfc` ([Modified builds](#modified-builds---mod), [modding.md](modding.md)) |
| `--shift SPEC` | a build with moved code and data, checked against the original ([relocation.md](relocation.md)); `none` moves nothing (for `--move`). With `--mod` the edited game is moved too |
| `--moved [NAME=SPEC ...]` | several shifted builds in one call, in `<build-dir>-NAME`; the last line and the exit status speak for all |
| `--expand SIZE` | with `--shift` or `--mod`: an output ROM of this size, a larger one the mapping allows (`0x400000`). The size byte and the checksum of the header are set |
| `--move FILE=BANK` | put a source file into one of the added banks (`data/maps.s=E0`; repeatable). Without `--expand` the size is `[output] expand` of `game.toml` ([below](#a-larger-rom)) |
| `--assets DIR` | the asset tree to build from (default `assets/`); with `--mod` the tree to build the changed game from |

#### A larger ROM

```
python tools/build.py --build-dir build/<name> --mod --expand 0x400000 --move data/scripts.s=E0
```

`--move` takes a whole source file out of its bank; the space it leaves goes to the files that stay.
Everything the database knows to be an address in the file follows it. The build refuses:

- a `fixed` file, and a bank the larger size does not add (a file with `run=` runs in the same mirror of its new bank);
- a move after which a 16-bit pointer or operand would need two banks: a table with `bank=` of a file
  that stays, code that reads the file with its own data bank.

A bank byte written as a plain number cannot be proved either way. The build lists every immediate
equal to the bank the file left (`warning: ... loads #$C9, the bank a moved file left, as a number`) and
ends with `NOT PROVED`; a number that is such a bank has to become `^Label` in `operands.txt`. Bank
bytes that are computed or stand in data are not found, and every build with `--move` says so: test a
moved file in the emulator.

**Many source files.** ld65 (cc65 V2.19) takes at most 255 input files: `src/ld65/main.c` keeps
its command-line inputs in an array of `MAX_INPUTFILES` (256) entries and stops with "Too many input
files" when the count reaches it (a hard array size; the object and debug formats have no such
limit). The build therefore links one object per source file only while there are at most 240 files;
above that it assembles runs of consecutive files (in the order of `db/modules.txt`, which is the
order of every segment's contents) as one object, through a generated wrapper
`<build>/groups/gNNN.s` that `.include`s them. The bytes do not change: `common.inc` has an include
guard, a global label between the parts ends the cheap-local scope of the part before (as the end
of a file does), every part sets its own `.segment`, the generator restates `.a8`/`.i16` before the
first width-dependent immediate of each part, and the symbols of sibling parts resolve as they did
through `.autoimport`. Tested with 260 files (eight test splits): MATCH, lint clean, `--shift rotate`
OK; the same tree linked file by file fails with "Too many input files". `SOM_MAX_OBJECTS=N` sets
the threshold (a low value exercises the grouped link on the normal tree). Adding a source file needs
no merge elsewhere.

A build takes about 2 s (incremental; only files whose source changed are reassembled) and
about 3-4 s from clean. If the assembler or linker reports an error the build prints it
with the file and line of the generated source: that is a generator bug in `toolkit/snesdis/source/gen.py`
(the generator is supposed to reject anything in the database that cannot assemble).

To try database changes without touching the shared `db/`, copy it and point `SOM_DB` at
the copy: `SOM_DB=build/<name>/db python tools/build.py --build-dir build/<name>`
(all tools honour `SOM_DB`).

### `python tools/show.py`

```
python tools/show.py C0:012C            routine around the address: listing, callers, callees
python tools/show.py Dialogue_Update -n 200   by name; -n = number of lines to print
python tools/show.py C0:0165 --at       start exactly at the address
python tools/show.py --refs C0:10DA     only the cross-references
python tools/show.py 7E:1D01            RAM / hardware address or name: who reads, writes, modifies it
python tools/show.py --dp 12 --module text   direct-page operand $12 in a module
python tools/show.py --list text        routines of a module: address, size, callers, name
python tools/show.py --unnamed text     routines with automatic names, most-called first
python tools/show.py --modules          modules: files, code bytes, heuristic bytes, routines, named, ranges
python tools/show.py --frame C1:3D48    stack-frame layout of a routine (frames.txt)
python tools/show.py --frames fx        routines with frame operands: named / total, unnamed offsets
```

The listing is the generated source with a margin: address, `?` for tier 2 code and `??`
for tier 3 code (see [Tiers](#tiers); nothing for tier 1), A/index width in bits, the
instruction bytes.

```
; routine Dialogue_Update   C0:012C-C0:0229 (253 bytes, 113 instructions)   module text   file text/dialogue.s
; referenced by 1 routine(s):
;   Jump_Dialogue_Update             C0:0083 jmp
; calls/jumps to: Dialogue_ForceReopen, Credits_Update
; Dialogue_UpdateBody is entered from outside: C0:011E, C0:012A
                                  Dialogue_Update:
C0:012C    8/16 08            php
C0:012D    8/16 E220          sep #$20
                                      .a8
C0:0131    8/16 AF62A17E      lda f:dialogueState                 ; current engine state
```

"no static references" on a routine means it is reached through a pointer nobody typed
yet (a handler address in RAM, a script opcode table) or not at all.

### `python tools/lint.py [--module NAME] [--errors]`

Prints every problem in the database as `file:line: error|warning: text` and a summary
line. Errors: unparsable lines, duplicate or conflicting names, overlapping ranges, entries
at addresses that do not exist or are not what the entry needs, operand overrides that do
not evaluate to the ROM bytes, names ca65 reserves (`a`, `x`, `y`, `s`) for fields, RAM
symbols, labels, structs and constants, an `in=` that is not a routine or range, a view a
struct does not have, `X=ptr` on an operand that refers to a label, the frames.txt errors
([Frame locals](#frame-locals-framestxt)). Warnings: style
(CLAUDE.md, "Naming style"), entries filed under the wrong module, comments that did not
attach, a context view list (`A|B`, `Struct:view`, `ptr`, `offset`) that changes no operand
in its range, a `scope=` name that no RAM symbol uses. Also an error: a
`db/assets/labels/<codec>/labels.txt` that `tools/formats/codeclabels.py write` would change.
Exit status 1 when there are errors.
`--module` limits the output to the files of one module.

## What the generated source looks like

- One file per line of `db/modules.txt`, starting with `.include "common.inc"`
  (`.p816`, no `.smart`) and its segment. The widths are stated explicitly:
  `.a8/.a16/.i8/.i16` appear after every `REP`/`SEP` and before any immediate whose width
  the assembler could not know (after a global label the state is unknown until restated).
- Every memory operand carries its size: `z:` direct page, `a:` absolute, `f:` long.
- Labels are 24-bit values. A long reference to a `C0`-`C2` upper-half label through its
  mirror is written `Label & $3FFFFF`; a `C0+` reference to code assembled in a mirror
  bank is written `Label | $C00000`.
- `BRK`, `COP` and `WDM` are written as `.byte` with the mnemonic in a comment; `MVN`/`MVP`
  as `mvn $7E0000,$7F0000` (source, destination).
- Includes generated from the database: `ram.inc`, `structs.inc`, `constants.inc`;
  fixed: `common.inc`, `macros.inc`, `hardware.inc`. The linker configuration is
  `som.cfg`.
- Data: `.incbin "rom/C30748.bin"` for untyped ranges, `.incbin "assets/..."` for codec
  ranges, `.res` for padding, `.addr .loword(Label)` for pointer tables.

## Working in parallel

- Keep a change to the module directories it is about. Changes to `db/modules.txt`,
  `db/seeds.txt`, `db/global/` or `db/assets/` touch everyone: make them on their own, with
  the reason in the commit.
- Never edit `code.txt` or `seeds.auto.txt` by hand. `discover.py` and a full `trace.py`
  rewrite files in every module: run them on a tree of their own and commit the result alone.
- Global names (labels, RAM symbols, constants, structs) share one namespace. Prefix
  routine and data names with the subsystem. If `lint.py` says a name or a RAM address is
  already taken, use the existing entry instead of adding yours.
- A RAM variable used by several modules: define it once, in `db/global/ram.txt`.
- Build in a directory of your own (`build/<name>/`). `src/` is regenerated with
  `--write-src` and committed together with the database change.
- Keep the evidence with the name: a `head` comment that says what the routine does and
  how you know, in terms of the code (CLAUDE.md, "Evidence before names").
