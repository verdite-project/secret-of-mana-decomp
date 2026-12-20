# Outside sources

One entry per use: URL, what was taken, how it was checked against the ROM (CLAUDE.md, "Own analysis").
Append; do not rewrite other entries.

## Sound (agent `sound`)

- `https://raw.githubusercontent.com/SourMesen/Mesen2/master/Core/SNES/Debugger/SpcDisUtils.cpp`
  (Mesen2 SPC700 disassembler). Taken: nothing copied; its opcode template table was used
  as a cross-check of the SPC700 instruction set in `tools/spc700/opcodes.py` (mnemonic,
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
  handshake; every sample passes the BRR structure check in `tools/formats/sound/brr.py`.
- Not used: vgmtrans source, wiki.superfamicom.org pages, and any Secret of Mana
  disassembly. The sequence command set, the 65816 - SPC700 protocol and all table layouts
  in `docs/formats/sound.md` were read out of `C3:0000-06C7` and the driver itself.

## Disassembly core (agent `core`)

- `https://github.com/cc65/cc65/archive/refs/tags/V2.19.tar.gz` (cc65 project, official
  release tag). Taken: the assembler and linker themselves; `tools/setup.py` downloads the
  tarball (SHA-256 pinned in the script), compiles `ca65` and `ld65` with the local gcc
  into the gitignored `tools/ext/cc65`. Nothing of it is committed.
- General 65816 / SNES knowledge used from memory, no page fetched: the 65816 instruction
  set and addressing modes (`tools/dis/c816.py`), the HiROM address map and its mirrors,
  the names of the PPU/CPU/DMA registers (`tools/dis/hardware.py`). Checked by this ROM:
  the generated source reassembles to the identical 2,097,152 bytes.
- Not used: any Secret of Mana disassembly, bank listing or symbol file. The code map comes
  from `tools/dis/trace.py` and `tools/dis/discover.py` run on the ROM; the starting point
  was the project's own scoping tracer in `tools/survey/`.
