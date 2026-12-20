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
