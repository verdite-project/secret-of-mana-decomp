# Naming a module

How one or more code modules are named. `CLAUDE.md` has the hard rules and the naming
style; `docs/database.md` has the file formats. This file is the method and the bar.

## What "done" means for a module

1. Every routine is either named for what it does, or deliberately left automatic
   (`sub_C0xxxx`) with a one-line reason ("reached only from a table whose index could not
   be traced", "does three unrelated writes, caller unknown") in the module page's "Not
   understood" section or the pull request.
2. Every named routine has a header comment in `comments.txt`: one or two lines saying what
   it does, then inputs and outputs (registers, carry/zero flag results, memory it expects
   set up), and anything a caller must know (does not return, pops its caller's return
   address, expects D or DB to be something specific, 8- or 16-bit entry).
3. Local labels inside a named routine are named where the meaning is clear (`@loop`,
   `@noCarry`, `@nextObject`); the rest stay automatic.
4. RAM variables, record fields and constants the module uses are named where the code
   shows their meaning, with size and context.
5. Jump tables, state tables and small data tables in the module are typed and labelled.
6. `python tools/build.py --build-dir build/<name>` prints MATCH and
   `python tools/lint.py` is clean for your modules.

## Method

- Read first: `docs/survey.md`, the `docs/formats/` pages that touch your area, and
  `docs/modules/<module>.md` (what is known and what is not understood). A name proposed there is a
  proposal: apply it when the code agrees.
- List the module (`python tools/show.py --list <module>`, `--unnamed <module>`) and plan the
  order: entry stubs and tables first (they show the module's public surface), then leaf
  routines, then their callers. A routine is far easier to name once its callees are.
- For each routine read the code and its callers (`show.py` prints both). Look for anchors:
  hardware registers, calls into already-named routines, tables with a known format,
  constants that are obviously screen sizes, counts, masks.
- State the evidence to yourself before writing the name. If the best you can say is "it
  is called from the menu code", that is a location, not a behaviour: leave it automatic or
  give it the narrowest true name (`Menu_CopyRowToBuffer` is fine if that is what the code
  does; `Menu_Helper3` is not).
- Hand-written 65816 idioms to expect: results in the carry flag, arguments in A/X/Y,
  fallthrough into the next routine, routines that pop their caller's return address,
  direct page repointed at a record (`TCD`) so that `lda $0C` is a field, data bank
  switched for a block of code, frame prologue
  `PHD / PHP / REP #$20 / TSC / SEC / SBC #n / TCD / TCS` (locals on the stack).
  Say so in the header comment when a routine does any of these.

## Name prefix and file

A routine's prefix names its subsystem, the module whose directory holds its file: a routine in
`src/shop/` is `Shop_*`. When the prefix and the file disagree, decide from the code which is
wrong. A run of routines that does another subsystem's work becomes a file of that subsystem
(`db/layout.txt`; at least about 3 routines or 100 bytes, or a clear unit such as a table and
its accessor); a routine that does its file's work under a misleading prefix is renamed. Left as
they are, by design:

- helper prefixes that are not a subsystem (`Math_`, `Oam_`, `Palette_`, `Dma_`, `Gfx_`,
  `Vram_`, `Ppu_`, `Screen_`, `Ui_`): such a helper belongs to the file that holds it; the
  original program keeps several copies near their users (`Math_Divide` in
  `ringmenu/entries.s`, `Math_MulPercent` in `combat/items.s`, `Math_DivideBy10` in
  `field/hud.s`);
- far-call stubs and thunks (`Stub_*`, `Jump_*`, `*Entry`, `*Far`, `*Thunk`), which sit in the
  entry table of the bank or beside their caller, and `Unused_*` copies;
- the boot program (module `boot`) is a separate program with its own `Joy_`, `Title_`,
  `Boot_` routines; the game's joypad routines are `Joypad_*`.

The number of files is not limited: ld65 takes at most 255 input files, so above 240 source files
the build assembles runs of consecutive files as one object (`docs/database.md`, "Many source
files"), and a new file needs no merge elsewhere. Cut where the code changes owner, not to save
files; a routine that falls through into the next one, or an 8-bit branch, keeps the two in one
file (`relayout.py` refuses such a cut).

## RAM, fields, constants

- Before naming a RAM address, check whether it already has a name anywhere in the
  database (`python tools/show.py --refs <address>`, and grep `db/`). Reuse it. If the
  existing name looks wrong, rename it only with the evidence written down (in the header
  comment or the pull request); a name used across modules is worth a change of its own.
- New RAM names go in your module's `ram.txt` with size and scope; a variable used by many
  modules goes to `db/global/ram.txt`.
- When the direct page or an index register points at a record (sound state at `$1E00`, a
  task block), define or extend a struct in your module's `structs.txt` and bind it with a
  context entry, rather than naming raw direct-page offsets.
- The actor/object record (`7E:E000 + $200*n`) is shared: it is `struct Actor` in
  `db/global/structs.txt`, with `actors` in `db/global/ram.txt`. Fields are added in offset
  order. Rename or remove an existing field only with evidence that it is wrong, written
  down where the change is reviewed.
- Bit masks, state numbers, command ids and the like become constants in `consts.txt` when
  the code shows what they select.

## Names outside your modules

You will understand routines in other modules (your callees, your callers). Name them when
the evidence is as good as for your own; when it is weaker, add the proposal (address,
name, one line of evidence) to the "Not understood" section of that module's page.

## Per-module overview

Keep `docs/modules/<module>.md` up to date (short, at most about 150 lines): what the
module does, its public entry points, its main data structures and state, how it connects
to its neighbours, and what is still not understood. A better file split is a change to
`db/layout.txt` (`docs/database.md`, "The layout").

## The bar for a name

A reader who has only the routine and its header comment must be able to see from them why
the name is right. If they cannot, the name or the header is not done.

## Pull request

Say what changed: routines named / left automatic (with reasons) / total; RAM symbols,
structs, constants added; tables typed; build and lint result; names proposed for other
modules; anything in the generated source that looks wrong (a code range that is really
data, a wrong M/X state, a table cut short), with addresses.
