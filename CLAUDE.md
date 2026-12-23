# Secret of Mana (USA) disassembly

Goal: a byte-identical, fully named, relocatable ca65/ld65 source reconstruction of
Secret of Mana (USA), SNES, organised by subsystem as if it had been written that way.
The game is hand-written 65816 assembly, so the deliverable is assembly source plus
decoded, editable data, not C.

Base ROM: `baserom.sfc` in the repository root (gitignored). 2,097,152 bytes, HiROM,
SHA-1 `8133041a363e3cc68cedef40b49b6d20d03c505d`. File offset = `(bank & $3F) << 16 | addr`.

## Hard rules

1. **No game content in git.** The ROM, anything cut out of it, and every decoded asset
   (graphics, maps, music, samples, dialogue, event scripts, stat tables) live only in
   gitignored `assets/` and `build/`. They are produced from `baserom.sfc` by the extract
   tools. What is committed: assembly for the code, the tools, format descriptions, the
   database of names and types.
2. **Own analysis.** Do not open, read or copy from other Secret of Mana disassembly
   repositories (`cidwel/som-decomp`, `MatthewCallis/ess-dee-too`, the Data Crystal bank
   listings). Public format documentation (wiki.superfamicom.org, Data Crystal ROM/RAM
   maps, hackofmana.com, source of tools such as vgmtrans) may be used for facts; record
   each use in `docs/sources.md` (URL, what was taken). Verify every borrowed fact against
   the ROM before relying on it.
3. **Byte-identical is the gate.** `python tools/build.py` must reproduce the ROM SHA-1.
   A change that breaks it is not done. Codecs prove themselves by round trip
   (decode, encode, compare with the ROM range).
4. **Evidence before names.** Name a routine, variable or field only when the code shows
   what it does; name behaviour, not position. Anything not understood keeps its
   automatic name (`sub_C0xxxx`, `data_C0xxxx`, `ram_7Exxxx`). A wrong name is worse than
   an automatic one. Do not guess game meaning from one use.
5. **Stay in your lane.** Each agent owns the files named in its brief. Do not edit files
   another agent owns, and do not edit shared tools unless your brief says you own them;
   list the change you need in your final report instead.
6. **No git commits, no pushes, no network uploads.** The coordinator commits. Never send
   ROM bytes or derived data to any external service.
7. **Build in your own directory.** Never write into `build/` top level or `src/` from a
   parallel agent; use `build/<your-agent-name>/`. Scratch files go there too.
8. **Emulator runs are headless and silent.** No window, no audio, no input injection into
   the desktop. Stop only processes you started, by PID.

## Naming style

- Routines: `Subsystem_VerbNoun` (`Event_FetchOpcode`, `Dialogue_DrawWindow`).
- Local labels inside a routine: ca65 cheap locals `@loop`, `@done`, named for what they do.
- RAM variables: `lowerCamelCase`; structs `PascalCase` with `lowerCamelCase` fields.
- Constants and enums: `UPPER_SNAKE`.
- Hardware registers: the standard names (`INIDISP`, `NMITIMEN`, `APUIO0`, ...).
- No address in a name once the thing is understood.

## Reporting

End with a report the coordinator can act on: what was done, how it was verified (with
numbers), what is not done, and any change you need in a file you do not own.

## How the source is made

The assembly under `src/` is generated from the database in `db/` plus the ROM. Edit the
database, never `src/` (the exception is `src/sound/spc/`, the hand-maintained SPC700
driver). `docs/database.md` is the manual: file formats, how to add a name, a comment, a
RAM symbol, a struct, a data type, a register context.

The source is organised by subsystem: one directory of `src/` per area of the game
(`system`, `text`, `menu`, `combat`, `ringmenu`, `shop`, `worldmap`, `field`, `party`,
`actor`, `ai`, `event`, `magic`, `fx`, `object`, `bosses`, `cutscene`, `sound`,
`boot`, `data`), and each directory is one module (`db/modules/<module>/`, notes in
`docs/modules/<module>.md`). `docs/layout.md` says what
every file holds. Which file holds which range is written in `db/layout.txt`; to change it,
edit that file and run the sequence in `docs/relayout.md` (coordinator;
`docs/database.md`, "The layout").

```
python tools/setup.py                              # once: fetch cc65 into tools/ext/
python tools/build.py --build-dir build/<agent>    # generate, assemble, link, compare SHA-1
python tools/show.py <address|name> [-n N]         # a routine as it will appear, callers, refs
python tools/lint.py [--module M]                  # database problems; a bad entry is skipped
                                                   # by the build, so always run this too
make check BUILD=build/<agent>                     # trace.py --check, lint, unreadfill.py --check, shiftcheck self-test, build
```

Other tools (each has a docstring):

```
python tools/build.py --build-dir build/<agent>-rot --shift rotate          # moved ROM, SHA-1 ba5fd971...
python tools/build.py --build-dir build/<agent>-pad --shift pad=16,data=16  # SHA-1 3b16c2be...
python tools/build.py --build-dir build/<agent>-dpad --shift data=16        # SHA-1 c09ccb0d...
python tools/build.py --build-dir build/<agent>-mod --mod                   # build from edited assets/
python tools/modbuild.py --room                    # room for growth of every memory area
python tools/dis/unreadfill.py --check [--cdl F]   # db/unread_fill.txt: the fill runs the padded
                                                   # builds may take (the only emulator evidence a
                                                   # build uses); --write --cdl F regenerates it
python tools/dis/reloc.py --check                  # relocation contexts
python tools/dis/dispatch.py                       # jumps whose targets no line of db/ gives (none are open)
python tools/emu/selftest.py                       # emulator harness checks (headless, 13 checks)
python tools/emu/mkstate.py --rom ROM --states DIR # the five start states for any ROM
python tools/emu/audit.py --inputs FILE [--moved DIR]   # addresses a recorded run uses that db/ does not know
make sample BUILD=build/<agent>                    # moved ROMs against the original: the sample of jobs,
                                                   # about 3 minutes (make milestone: 286 jobs, 13)
python tools/emu/jobcmp.py run LIST OUT --states DIR --b NAME=ROM ...   # job list on original + moved ROMs
python tools/emu/jobcmp.py summary OUT --b NAME --expect FILE           # compare with recorded results
```

Job lists with recorded results (`tools/emu/joblists/`): `selection.jsonl` (892 jobs;
`selection_rot.tsv`, `selection_pad.tsv`, `selection_datapad.tsv`) and `unexecuted.jsonl` (141 jobs;
`unexecuted_rot.tsv`, `unexecuted_pad.tsv`, `unexecuted_datapad.tsv`), `extra.jsonl` (6 jobs) and `cut.jsonl` (316 first parts
of other jobs, for the sample and the milestone list). `faults.tsv` holds relocation faults to put back: add each new gap. `docs/emulator-harness.md` has the commands.

**Every proof must be rerunnable from tracked files.** A figure written in a doc (a SHA-1, a job
count, a coverage figure) must come from a command a reader can run on a fresh clone plus the ROM.
If it depends on a local file (coverage logs, states, scratch results), track the decision it
feeds in a readable text file (as `db/unread_fill.txt`) or the input it is made from (as the job
lists), and document the command; never track ROM bytes or anything derived from them.

A database entry that is wrong is skipped by the generator and reported only by
`tools/lint.py`: a change is not done until the build prints MATCH **and** lint is clean
for your module.

## What is already known

Read before naming anything in an area: `docs/layout.md` and `docs/modules/<module>.md` (what
each file and module holds, and what the agents that named it found), `docs/survey.md`
(structure), `docs/dead-code.md` (code the game never runs, with the evidence),
`docs/original-bugs.md` (defects kept byte for byte), `docs/relocation.md` (the moved-ROM proof),
`docs/formats/*.md`
(event scripts, text, AI scripts, object set-up scripts, sound, LZ, and others as they
land), `docs/boot-program.md`, and the working reports `docs/handoff/*.md` (local files, gitignored, not in the repository; names, RAM variables and record
fields proposed by the data agents, with evidence; they name the placeholder modules of
the time; the table "Old module names" in `docs/layout.md` maps them to today's). Hand-off names are proposals: apply
one when the code you read agrees with it.

Before naming a RAM address, search the whole database for an existing name for it
(`python tools/show.py --refs <address>` and grep `db/`) and reuse it. The direct page
and data bank are repointed constantly, so a RAM name needs its context.

The tools that know nothing about this game are the package `toolkit/snesdis/`, in the git submodule
`toolkit/` (github.com/verdite-project/snesdis, a fixed commit); the files at `tools/*.py`,
`tools/dis/`, `tools/spc700/` and most of `tools/emu/` only call it (`python tools/snesdis.py` lists the
commands). Do not edit it here: `python tools/kit.py verify`, part of `make check`, fails when it
differs from the pinned commit. Change the toolkit in its own repository, then `python tools/kit.py
sync`. In a new worktree run `git submodule update --init`. The toolkit's manuals are in
`toolkit/docs/`; for this game read `docs/game-profile.md` (its `profile.md`) and
`docs/emulator-harness.md` (its `emulator.md`). What belongs to this game is
in `tools/formats/`, `tools/game/`, `tools/emu/{joblists,inputs}/` and the scripts beside them.
