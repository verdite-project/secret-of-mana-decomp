# Naming a module

How a naming pass over one or more code modules is done. `CLAUDE.md` has the hard rules
and the naming style; `docs/database.md` has the file formats. This file is the method
and the bar.

## What "done" means for a module

1. Every routine is either named for what it does, or deliberately left automatic
   (`sub_C0xxxx`) with a one-line reason in your report ("reached only from a table whose
   index I could not trace", "does three unrelated writes, caller unknown").
2. Every named routine has a header comment in `comments.txt`: one or two lines saying what
   it does, then inputs and outputs (registers, carry/zero flag results, memory it expects
   set up), and anything a caller must know (does not return, pops its caller's return
   address, expects D or DB to be something specific, 8- or 16-bit entry).
3. Local labels inside a named routine are named where the meaning is clear (`@loop`,
   `@noCarry`, `@nextObject`); the rest stay automatic.
4. RAM variables, record fields and constants the module uses are named where the code
   shows their meaning, with size and context.
5. Jump tables, state tables and small data tables in the module are typed and labelled.
6. `python tools/build.py --build-dir build/<agent>` prints MATCH and
   `python tools/lint.py` is clean for your modules.

## Method

- Read first: `docs/survey.md`, the `docs/formats/` and `docs/handoff/` files that touch
  your area, and any `docs/handoff/names-*.md` (names other agents proposed for routines
  in your modules). A hand-off name is a proposal: apply it when the code agrees.
- List the module (`python tools/show.py --list <module>`, `--unnamed <module>`) and plan a
  pass: entry stubs and tables first (they show the module's public surface), then leaf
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

## RAM, fields, constants

- Before naming a RAM address, check whether it already has a name anywhere in the
  database (`python tools/show.py --refs <address>`, and grep `db/`). Reuse it. If the
  existing name looks wrong, do not rename it: say so in your report with the evidence.
- New RAM names go in your module's `ram.txt` with size and scope. Shared variables used
  by many modules still go there; the coordinator consolidates into `db/global/`.
- When the direct page or an index register points at a record (sound state at `$1E00`, a
  task block), define or extend a struct in your module's `structs.txt` and bind it with a
  context entry, rather than naming raw direct-page offsets.
- The actor/object record (`7E:E000 + $200*n`) is shared: it is `struct Actor` in
  `db/global/structs.txt`, with `actors` in `db/global/ram.txt`. Any naming agent may
  append fields there, in offset order, re-reading the file right before each edit. Never
  rename or remove a field someone else added; report the disagreement instead.
- Bit masks, state numbers, command ids and the like become constants in `consts.txt` when
  the code shows what they select.

## Names outside your modules

You will understand routines in modules you do not own (your callees, your callers). Do
not edit their files. Write them to `docs/handoff/names-<agent>.md`: address, proposed
name, one line of evidence. The owner of that module applies them.

## Per-module overview

Write `docs/modules/<module>.md` (short, at most about 150 lines): what the module does,
its public entry points, its main data structures and state, how it connects to its
neighbours, and what is still not understood. Propose a real subsystem name for the module
and a file split if the automatic one is poor; the coordinator applies renames.

## Review

Names are reviewed independently against the code afterwards. A reviewer who cannot see
from the routine and its header comment why the name is right will mark it.

## Report

Routines named / left automatic (with reasons) / total; RAM symbols, structs, constants
added; tables typed; build and lint result; names proposed for other modules; anything in
the generated source that looks wrong (a code range that is really data, a wrong M/X
state, a table cut short) with addresses, for the tools owner.
