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

## Survey tools

`tools/survey/` holds the first-pass tracer from the scoping survey (see the docstrings).
`python tools/survey/funcdis.py baserom.sfc C1E8D3 40` disassembles from an address with
traced M/X flags. They are a starting point, not the final tooling.
