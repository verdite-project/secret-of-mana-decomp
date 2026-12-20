# Hand-off from the `boot` agent

What other agents need from the work on the LZ codec and the boot/title program that runs
from RAM. Analysis is static only; nothing here was run in an emulator, and no outside
source was used. The full write-ups are [`docs/formats/lz.md`](../formats/lz.md) and
[`docs/boot-program.md`](../boot-program.md); the machine-readable map is `db/boot/`.

Addresses are `bank:offset`. Addresses with four digits and no bank are inside the RAM
program (bank `7E`, image `7E:8000-D6D2`, 22,227 bytes, compressed at `C7:7C00`).

## 1. For `core`: changes in files `boot` does not own

### 1.1 Merge `db/boot/` into the RAM-program module

`db/modules/ramprog/code.txt` covered 98 ranges, 6,481 bytes, when this was written. All of
them lie inside code in the `boot` map, which covers the whole image:

| Category | Bytes |
|---|---|
| Proven code (10,726 instructions, 257 reachable routines) | 20,151 |
| Probable code (36 unreferenced routines, 4 unreachable epilogues) | 2,027 |
| Jump tables (`A60D`, `A6AF`, 4 words each) | 16 |
| Data (`BCE9-BD08` 16 colour words, `BE5A` one stray `$07`) | 33 |
| Unknown | 0 |

Files to merge, already in the syntax of `docs/database.md`:

| File | Content |
|---|---|
| `db/boot/trace.txt` | seeds with M/X and tier (`t1` referenced, `t2` unreferenced routine), `preserve`, `tablelen`, `notcode` |
| `db/boot/labels.txt` | 114 labels: routines, entries, tables, data, with proposed names |
| `db/boot/data.txt` | the two jump tables and the two data ranges |
| `db/boot/ram.txt` | 43 variables of the program (bank `7F` and the data segment) |

Files in `boot`'s own format, for reference: `ranges.txt` (every range with flags),
`routines.txt` (entry and exit M/X per routine), `tables.txt`, `operands.txt` (every
operand that is a pointer into the image: kinds `call`, `jump`, `far`, `ptr16`, `ptrlo`,
`ptrhi`, `ptrbank`), `dataseg.txt` (task descriptors and known objects of the data
segment). `seeds.txt` is the hand-maintained input; the generated files come from
`python tools/formats/lz/bootmap.py --write`. That tracer is not LZ-specific and sits in
`tools/formats/lz/` only because that directory was `boot`'s; move it if wanted.

Pointers into the image that are not ordinary call or jump operands (all in
`operands.txt`):

- `A1FE` / `A204` / `A20A`: the IRQ handler address `7E:A266` stored byte by byte (low,
  high, bank).
- `AA4F`: `AA22 - 1` pushed as a task's return address.
- `C3F8`, `C48C`, `C524`: `C412 - 1`, `C4A6 - 1`, `C537 - 1` pushed as return addresses
  for the stack stubs (see 1.2).
- `BD27`: address of the colour table `BCE9`.
- Data segment `7E:5000-6BE5` (blob `C7:B480`): 22 code pointers in 12 task descriptors of
  10 bytes, listed in `dataseg.txt` (`desc ADDR main exit prio`). The data segment is
  rebuilt from its binary; these pointers become labels only if the program is ever moved.

### 1.2 Tracer cases with no equivalent in `core`'s directives

| `boot` directive | Address | What happens there | What `trace.txt` contains |
|---|---|---|---|
| `rtlto C411 C412` | `C3BF` routine | block copy: builds `MVN x,y / RTL` on the stack, the `RTL` at `C411` enters the stub, and the stub returns to `C412` | `seed 7E:C412 ... entry` |
| `rtlto C4A5 C4A6` | `C44E` routine | far block copy, same trick | `seed 7E:C4A6 ... entry` |
| `rtlto C536 C537` | `C4DC` routine (unreferenced) | same trick | `seed 7E:C537 ... entry` |
| `rtlout A74A` | `Joy_Update` (`A740`) | soft reset: pushes the word at `00:FFFC` minus one and `RTL`s to it. Not a return of the routine | nothing; the `RTL` must not count as an exit with the flags of that path |
| `skipbranch B856` | unreferenced routine `B840` | original bug: the branch at `B856` reaches `B8C6` with 8-bit A, where `ADC #$0008` is assembled with a 16-bit operand | nothing; expect one flag conflict at `B8C6` unless the branch is ignored |
| `preserve A911`, `preserve A88F` | context switch, scheduler | leave through another task's saved state; treat as flag-preserving | `preserve` lines |

Three calls never return because the callee is an endless task loop: `935D` -> `95E8`,
`B960` -> `BA01`, `CA4F` -> `CB2B`. A `PLP` at `A994` (in `A88F`) has no matching `PHP` in
the routine; it pops a saved task state.

### 1.3 Entry flags of the IRQ handler

`db/seeds.txt` has `seed 7E:A266 m8 x8 t1`; `db/boot/trace.txt` has `m8 x16`. The same
difference shows at `A2E9`, which is only where `core`'s ranges split: `A2E8 PLP`,
`A2E9 PLD`, `A2EA RTI`. The handler begins `PHD / PHP / REP #$30 / SEP #$20`, and the two
instructions after the `PLP` take no immediate operand, so both seeds decode the same
bytes. `x16` is what the interrupted program runs with; either value is fine.

### 1.4 Build step for the program

1. Assemble the program source at run address `$7E:8000` to a flat binary of 22,227 bytes.
2. Compress it:
   `python tools/formats/lz/cli.py compress <prog.bin> <out.lz> --parser greedy`
   The type is chosen automatically (smallest output, lowest type on a tie) and comes out
   as 1. The result must equal ROM `C7:7C00-C7:B463` (14,436 bytes).
3. The data segment is separate: blob `C7:B480`, decompressed to `7E:5000`, 7,142 bytes,
   parser `greedy`, type 4. It is rebuilt from `assets/lz/boot_data.bin` by the manifest.

For the other 20 blobs nothing is needed beyond the manifest `db/assets/lz.txt`, whose
`!build` line is `{python} tools/formats/lz/cli.py build --build-dir {build}`. `build`
compresses `assets/lz/*.bin` and, since the follow-up change, first extracts from
`baserom.sfc` any of those files that are missing (existing files are never overwritten),
so the line works on a fresh checkout. If the generated program replaces
`boot_program.lz`, drop the `C7:7C00` line from the manifest or let the later step
overwrite that file.

Check: `python tools/formats/lz/cli.py verify --build-dir <dir>` prints `MATCH` or
`MISMATCH` per blob; the result was 22 of 22.

### 1.5 Manifest label names

`db/assets/lz.txt` uses `label=BootProgram_Lz` (`C7:7C00`) and `label=BootData_Lz`
(`C7:B480`). The example in `docs/database.md` is `RamProgram_Compressed`. Rename on
either side; the labels come from `tools/formats/lz/cli.py` (`cmd_manifest`).

### 1.6 Survey

`docs/survey.md` calls the 22 blobs a lower bound. Following every caller and pointer
table gives the same 22, so the set is complete.

## 2. How the program hands control back to ROM code

- Entry: `00:8004` -> `JML C1:0010` -> `C1:4CE5`, which decompresses `C7:7C00` to
  `7E:8000` (`C1:4D0F`) and does `JML 7E:AF0B` (at `C1:4CF6`).
- `Boot_Main` (`AF0B`) initialises everything, spawns the title task (descriptor
  `7E:6488`, main `CD50`) and runs the scheduler (`A88F`) until no task is left. Then:
  `JSL C0:0000` (-> `C0:0E40`), `JSL C0:0012` (-> `C0:6433`), `JML C0:0009`
  (-> `C0:00C9`).
- From that point the program is gone. The ROM code at `C0:00C9` uses `7E:A212`,
  `7E:A213`, `7E:A23C`, `7E:A25A` and `7E:CFF6`, all inside the old image, as ordinary
  variables. A disassembly of bank `C0` must treat them as RAM, not as references to the
  program's labels.
- `C0:00C9`: if the word at `7E:A213` is `$0707` it does `JML C1:0010`, which decompresses
  the program again and shows the title; otherwise `JML $00800C`.
- Second entry `AF28`: `C1:0018` is `JML C1:4CFA`, which decompresses the program and does
  `JML 7E:AF28` (at `C1:4D0B`). The chain into it is `JML` at `C1:EBEE` (a handler of the
  event-script interpreter) -> `C0:0075` -> `C0:009B` -> `C1:0018`. `AF28` first runs the
  task described at `7E:5EC3` (main `934F`) to completion and then falls into `Boot_Main`.
- No other `JSL` or `JML` in the ROM targets `7E:8000-D6D2`.
- Two exits that do not go through the hand-off: `Joy_Update` (`A740`) soft-resets when a
  controller reads `$3030` (L+R+Select+Start); `Title_CheckRegion` (`D445`) loops forever
  on a text screen when bit 4 of `$213F` is set (50 Hz console).

## 3. Other decompression routines

None of these was taken further than what is written here. The LZ routine itself
(`C1:4C30`, far entry `C1:0014`) is finished; see `docs/formats/lz.md`.

### 3.1 Byte-run unpacker, `C0:9A60`, runs from RAM `$0B00`

- `C0:9985` copies 64 bytes from `C0:9A60` to `$0B00`. The only call is `JSR $0B00` at
  `C0:9A53`; the caller starts at `C0:9A06` with `Y` = index.
- Source: word table `C6:8000`. The high byte is the page of the source address and is
  patched into the operands of the RAM copy at `$0B01` and `$0B17`; the low byte is the
  start offset. Bit table `C6:7FC0`, one bit per index, selects bank `C6` or `C7`.
- Output: WRAM through `$2180`, address set in `$2181-$2183` (bank 1). `X` = `$01FF`
  counts 512 output bytes.
- Format: a byte below `$C0` is a literal; a byte `$C0` or above repeats the next byte
  `(b & $3F) + 1` times.

### 3.2 Mask-and-history unpacker, bank `C2`

| Routine | Output |
|---|---|
| `C2:24F1` | RAM |
| `C2:255E` | VRAM, `$2118` and `$2119` alternating |
| `C2:25D7` | VRAM, `$2119` only (high bytes) |

- Format: groups of one mask byte and up to 8 data bytes. For each mask bit, most
  significant first: 1 = take the next input byte, 0 = repeat the byte from two positions
  back. The size in bytes is rounded up to a multiple of 8.
- Source table `D0:BC52`, entries of 8 bytes. Indices 0-44 are well-formed; the scripts
  use 0-39.

  ```
  +0  source bank (low byte); high byte is $7F on the entries that are not LZ
  +2  source address
  +4  VRAM word address (RAM address for opcodes $09-$11)
  +6  size in bytes of the final data
  ```

- The table is used by script opcodes of the bank `C2` object engine: interpreter
  `C2:21B7`, opcode table `C2:21DA`, scripts in bank `C1`. The script pointer tables are
  `C2:00EE` and `C2:0146`, 44 entries each, indexed by `$0FA2 - $54`; one more script,
  `C1:61BA`, is reached from `C2:0052`.

  | Opcode | Handler | Effect |
  |---|---|---|
  | `$1D` | `C2:2614` | LZ-decompress the source to `7F:6000` (`JSL $C10014` at `C2:263E`), then `C2:255E` over `7F:6000` to VRAM |
  | `$1E` | `C2:2660` | the same (`JSL $C10014` at `C2:268A`), then `C2:25D7` |
  | `$09-$11` | `C2:24C3` | the same table without LZ |
  | `$12` | `C2:2534` | the same table without LZ |

- Which entries are LZ is decided by the scripts, not by the table. Parsing the scripts
  gives LZ entries 0, 1, 2, 3, 4, 6, 7, 9, 10, 18, 20, 23, 26, 28, 29, 36, 38 (26 is the
  only user of `$1E`). Entry 5 (`DB:D1FA`) is a valid LZ blob that no script uses; entry
  11 points at the same blob as 18, and 44 at the same blob as 36.
- So the 17 table blobs in `assets/lz/lz_*.bin` are still packed with this second stage.
  What they contain was not looked at.
- A second source: `C2:2476` walks the lists at `D0:BAC0` and `D0:BADF` with pointers
  from `D0:BB0C` (source bank `DB`, `$400` bytes each, destination `7F:7000` upward).

### 3.3 Huffman + 8x8 inverse-DCT picture decoder, inside the RAM program

Task main `7E:968D` (descriptor `7E:5F12`, exit routine `9675`). Source data starts at
`D2:E536`.

| Address | What it does |
|---|---|
| `A090` | builds the Huffman tree from the table at `D2:E536`: first word, high byte = number of nodes minus one (`n`); then two bytes per node (child links); then one value byte per node |
| `A12E` | sets up the bit reader; the bit stream starts at `D2:E536 + 3n` |
| `A14E` | reads one symbol (bits most significant first, 16 at a time) |
| `A1A7` | turns symbols into values: `$80+k` = `k+1` zeros, otherwise a 7-bit signed value |
| `83AD` | palette at the start of the stream: 232 values, three passes (one per colour component), each value a delta from the previous one |
| `A009` | picture loop: 12 rows of 16 blocks of 16x16 pixels (256x192) |
| `9DB6` | one block: 4 luma and 2 chroma 8x8 blocks, running DC value per component |
| `995C` | stores 64 coefficients in zig-zag order |
| `9AA4` | multiplies by the table at `$00:1D00` with the PPU multiplier (`$211B`/`$211C`) |
| `9AD4` | inverse transform |
| `9DF5`, `9E3D` | conversion to RGB |
| `87C9` | maps each pixel to a palette entry |
| `9D1E` | packs 8x8 pixels into 8 bitplanes |

### 3.4 Graphics the LZ blobs hold (for the graphics agent)

| Blob | Decompressed to | Content |
|---|---|---|
| `DC:E800` | `7E:4000`, 3,072 bytes | 192 2bpp tiles: logo pieces and letters |
| `C7:C1C0` | `7E:4C00`, 1,024 bytes | 64 2bpp tiles. `7E:CDBF` sends `7E:4000-4FFF` to VRAM in one transfer, so the two blobs form one set of 256 tiles. Also loaded in the game by `CC:0928` to `7E:9400` (a dead copy of that code is at `C9:FDA8`) |
| `DC:F240` | `7E:2000`, 8,192 bytes | 512 2bpp tiles of one picture 16 tiles wide, sent to VRAM by `7E:BA7F` |
| data segment | `7E:64A6`, `7E:6846` | two text pages, 29 rows of 32 tiles |

No PNG or other editable form was written; the blobs extract as `.bin` only.

## 4. Open questions

- Where the picture stream at `D2:E536` ends in bank `D2`, and the exact entropy coding.
- What the second sequence shows (entry `AF28`, task `934F`, reached from the event-script
  handler at `C1:EBEE`).
- Content of the 17 `D0:BC52` blobs after the second-stage unpacker.
- The data segment `7E:5000-6BE5` beyond the objects in `db/boot/dataseg.txt` (palettes,
  sprite and tile tables of the tasks).
- Tasks `8D1A`, `8DCD`, `CA41`, `D0CC`, the sprite internals (`B53D-B803`), the tilemap
  module and the picture colour mapping were not read routine by routine; their routines
  keep automatic names.
- The 36 unreferenced routines are classed as probable code on form alone (prologue and
  epilogue, clean decode); no caller exists in the image or the ROM.
- Nothing was checked in an emulator.
