# Outside sources

One entry per use: URL, what was taken, how it was checked against the ROM (CLAUDE.md, "Own analysis").
Append; do not rewrite other entries.

## Sound

- `https://raw.githubusercontent.com/SourMesen/Mesen2/master/Core/SNES/Debugger/SpcDisUtils.cpp`
  (Mesen2 SPC700 disassembler). Taken: nothing copied; its opcode template table was used
  as a cross-check of the SPC700 instruction set in `toolkit/snesdis/spc700/opcodes.py` (mnemonic,
  operand shape and operand byte order of all 256 opcodes: 0 differences). Checked against
  the ROM by the driver round trip: `src/sound/spc/` assembles back to the 5,016 bytes at
  `C3:074A`.
- `https://raw.githubusercontent.com/bsnes-emu/bsnes/master/bsnes/processor/spc700/disassembler.cpp`
  (bsnes SPC700 disassembler). Read for the same purpose; it uses a different mnemonic
  style and nothing was taken from it.
- General SNES audio knowledge used from memory, no page fetched: the SPC700 instruction
  set and Sony mnemonics, S-DSP register names and numbers (`src/sound/spc/spc700.inc`), the
  I/O port and timer registers `$F0-$FF`, the BRR sample format, the IPL ROM upload
  handshake, and the fact that Square's SNES sound drivers are known as "AKAO". Each is
  checked by this ROM: the driver source reassembles byte-identically and only uses those
  registers in ways consistent with the names; the loader at `C3:007E` implements the
  handshake; every sample passes the BRR structure check in `toolkit/snesdis/codec/brr.py`.
- Not used: vgmtrans source, wiki.superfamicom.org pages, and any Secret of Mana
  disassembly. The sequence command set, the 65816 - SPC700 protocol and all table layouts
  in `docs/formats/sound.md` were read out of `C3:0000-06C7` and the driver itself.

## Disassembly core

- `https://github.com/cc65/cc65/archive/refs/tags/V2.19.tar.gz` (cc65 project, official
  release tag). Taken: the assembler and linker themselves; `tools/setup.py` downloads the
  tarball (SHA-256 pinned in the script), compiles `ca65` and `ld65` with the local gcc
  into the gitignored `tools/ext/cc65`. Nothing of it is committed.
- General 65816 / SNES knowledge used from memory, no page fetched: the 65816 instruction
  set and addressing modes (`toolkit/snesdis/c816.py`), the HiROM address map and its mirrors,
  the names of the PPU/CPU/DMA registers (`toolkit/snesdis/hardware.py`). Checked by this ROM:
  the generated source reassembles to the identical 2,097,152 bytes.
- Not used: any Secret of Mana disassembly, bank listing or symbol file. The code map comes
  from `tools/dis/trace.py` and `tools/dis/discover.py` run on the ROM; the starting point
  was the project's own scoping tracer (no longer in the repository).

## Record tables

- `https://wiki.superfamicom.org/seiken-densetsu-2` (struct notes for monsters, weapons,
  armour, items, magic, level tables, chest drops). Taken: the table start addresses as
  leads (`D0:1000`, `D0:1C00`, `D0:2AA0`, `D0:3A50`, `D0:3ED0`, `D0:4150`, `D0:4210`,
  `D0:4B58`; the page gives file offsets `10xxxx`, which are the USA ROM's), and field
  names as hypotheses. Checked: every boundary and record size against the code that
  indexes the table, every column name against the code that reads the column (reader
  addresses in `docs/formats/tables.md`). Where the page disagreed with the code the code
  won: the magic record is 64 bytes, not 40 (byte `$3F` = cost, `C1:1E42`); armour byte 0
  has four bonus bits read (`C0:4B90`), not five; the weapon table is 256 records, not 190;
  the page's item price address (`0A7E1C`) is dialogue text in this ROM, the prices were
  found at `D8:FB9C` from the shop code (`C0:7CA5`). Element and race bit orders on the
  page were not used; element bits were fixed from the spell records.

## Maps

- `https://hackofmana.com/maps` (map format notes of a hacking site). Taken: the fact
  that there are 512 maps; the bank-`C8` table addresses (trigger pointers `C8:4000`,
  display settings `C8:0100` as 64 x 9 bytes, frame pointers `C8:5000`, object pointers
  `C8:7000`, object data `C8:9000`, door table `C8:3000` as 4-byte records); the sizes of
  the records (5-byte frames, 8-byte header, 8-byte entities, 2-byte triggers); and the
  page's bit-field names for the header, entity and door records as a cross-check.
  Checked against the ROM: every table address and record size is the operand of a
  loader instruction (`C0:C481`, `C0:CB90`, `C0:B630`, `C2:AA60`, `C1:E77B`; listed in
  `docs/formats/maps.md`), and all tables round-trip. Field names in
  `tools/formats/maps/maptables.py` follow what the code does with each bit; where the
  page names a bit that I did not trace (header byte 3 bits 3-7, byte 4 bits 6-7, entity
  byte 3 bit 7) the field has a neutral name (`b3_bit3`, `b3_high`, `b4_bit6`, `b4_bit7`,
  `y_bit7` in [formats/maps.md](formats/maps.md)) and the page's reading is not used. Differences found: entity byte 4 is facing (bits 6-7), palette
  slot (4-5), layer (3) and a 3-bit variant, not "orientation / layer type" nibbles; the
  trigger list order and the per-map renumbering of trigger tiles (`C0:D037`) are not on
  the page; the US ROM's second data areas (`C8:7408`, `C8:8A00`) are not on the page.
- `https://wiki.superfamicom.org/seiken-densetsu-2` (ROM notes, mixing JP and US
  addresses). Taken: the piece table at `CD:0000` / `CD:0006` and the idea of three piece
  areas; the two header bytes of a piece; the token table for `$00-$F7` (the page lists
  `$F8-$FF` as unknown); the bit codes of the 16x16 tileset compression and the tileset
  pointer table at `CB:4000`; RAM notes for `$DC-$E8`. Checked against the ROM: the
  Python decoders were compared with the game's own routines run in an interpreter
  (`cli.py selftest`: `C0:CC72` for all pieces, `C2:A069` for all tilesets, no
  differences), and every range rebuilds byte-identically. Beyond the page: `$F8-$FF`
  are stamp placements with stamp definitions in the piece header; the exact rules of
  the original compressor; the bank words at `CD:0000-0005`; which set each layer gets
  from header byte 2 bits 6-7.
- Not used: any Secret of Mana disassembly or the Data Crystal bank listings. The world
  map packing (`C0:99F3`), the tile graphics run lists and the scroll presets were read
  from the code only (the run-list description in `docs/formats/graphics.md` comes from
  the code too).

## Emulator harness

- `https://github.com/SourMesen/Mesen2/releases/download/2.1.1/Mesen_2.1.1_Windows.zip`
  (Mesen 2.1.1, the emulator itself; fetched by `tools/emu/setup.py`, pinned by SHA-256,
  kept in the gitignored `tools/ext/`). Nothing from it is in the repository.
- `https://github.com/SourMesen/Mesen2/archive/refs/tags/2.1.1.zip` (Mesen 2.1.1 source).
  Taken: the layout of the settings structs and the enum values that `toolkit/snesdis/emu/mesen.py`
  passes to `MesenCore.dll` (`Core/Shared/SettingTypes.h`, `Core/SNES/SnesCpuTypes.h`,
  `Core/Shared/MemoryType.h`, `Core/Debugger/DebugTypes.h`, `Core/Debugger/ITraceLogger.h`;
  `InteropDLL/*.cpp` for the exported function signatures),
  the trace logger's format tags, and the fact that the core creates no window, sound
  device or key manager when it is initialised without window handles. No emulator code
  was copied. Checked by `tools/emu/selftest.py` against the running core (version, RAM
  fill setting, pad input, trace rows) - this is about the emulator, not the ROM.
- `https://github.com/SourMesen/Mesen2` at tag 2.1.1: `Core/SNES/Spc.cpp`,
  `Core/SNES/Spc.Instructions.cpp`, `Core/SNES/SnesConsole.cpp`, `Core/SNES/SnesPpu.cpp`,
  `Core/SNES/SnesMemoryManager.cpp` (read 2026-12-20). Taken: when the emulator advances the
  SPC700 (`Spc::Run` runs it up to the main CPU's master clock; it is called on an APU port
  access and by `ProcessEndFrame`, which runs after the main CPU instruction that was
  executing when the frame ended), and that the frame-done event is sent before that call.
  Used in `docs/relocation.md` ("Timing differences") to explain why a per-frame snapshot of
  the SPC state can differ between two ROMs whose SPC700 executes identically. No emulator
  code was copied; this is about the emulator, not the ROM. The 8-master-clock alignment of
  a DMA start described on the same page was measured in the emulator (master clock at each
  `$420B` write), not taken from a document.
- `https://en.wikibooks.org/wiki/Secret_of_Mana/Walkthrough/Chapter_1` (player
  walkthrough, read once through a summarising fetch). Taken: that the sword at the start
  is pulled by standing "in front of it" and pressing B, and that the bushes are then cut
  with B. The hint was not enough and partly misleading (the hero has to stand north of
  the sword, facing down); the actual conditions were read from the ROM (`C0:B851`, the
  entity and trigger tables of map `$080` via `tools/formats/maps`, event `$103` via
  `tools/formats/event`) and proved by the run `tools/emu/inputs/sword.inp`. Two web
  searches for the same question returned nothing that was used.
- Not used: any Secret of Mana disassembly, RAM map or TAS input file. The RAM addresses
  in `docs/emulator-harness.md` were found by experiment or are quoted from this
  project's own format documents.

## Boss names

- 2026-12-20: one web search ("Secret of Mana Tropicallo boss arms Brambler vine
  attack"; result snippets from wikiofmana.com/wiki/Brambler and a strategy guide). Taken:
  nothing used for a name. The snippets say the Tropicallo fight has pumpkin attacks and
  Bramblers that grow; they do not say what the moving pieces 3-4 of Tropicallo's frame
  are, so its "limb" routines were renamed by behaviour (`Tropicallo_*Pieces*`). One
  fetch of manawiki.net failed (host not found).
