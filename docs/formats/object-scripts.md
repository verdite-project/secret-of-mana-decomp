# Object set-up scripts

When a map is loaded, map objects of type `$57-$7F` are not set up by the ordinary
object code: the bank `$C2` object engine runs a short script for each of them, which
loads graphics and palettes, allocates object records with their handler routines and
pokes engine variables. A second script per type runs later (`C2:0012`). These types
have no AI record (their records in the AI type table `D0:0000` are `$FF` filler, see
[ai-scripts.md](ai-scripts.md)); they are the large multi-part objects of the engine in
bank `$C2`.

Codec: `tools/formats/vm/` (`cli.py extract | build | verify`, codec name `setup`).
Decoded scripts live only in the gitignored `assets/vm/setup/`. Analysis is static only.

## Where the data is

| Range | Size | Contents |
|---|---|---|
| `C1:61BA-6519` | 864 | scripts and palette lists, mixed |
| `C2:00EE-0145` | 88 | `start` table: 44 script addresses, index = type - `$54` |
| `C2:0146-019D` | 88 | `phase2` table: 44 script addresses, same index |
| `CA:BE00-BE57` | 88 | `palettes` table: 44 palette-list addresses (bank `$C1`), same index |
| `C2:004F` | (code) | `LDA #$61BA`: the common script run before the others (`setup_common`). It is an immediate operand in code and is not rebuilt by the codec; the main disassembler should write it as the label |

All addresses are 16-bit offsets in bank `$C1`. Entries 0-2 (types `$54-$56`) exist but
no path runs them (only types `$57-$7F` are selected). Several types share scripts, and
many `phase2` scripts start inside the matching `start` script (the start script runs
on into them). `C1:61B0-61B9` before the range is zero, `C1:651A-664D` after it is four
77-byte blocks that the scripts select with `poke $02CB, ...` (see below).

## Running scripts

`C2:21B7` (A = script address, D = `$0200`, DBR = `$7E`, M = X = 16 bits): `$30-$32` =
pointer (bank `$C1`); loop: opcode = `[$30]` (8 bits), `$FF` ends the script, otherwise
`$30` += 1 and `JMP ($21DA,X)` (handlers enter with M = X = 16 bits and return with
`RTS`). The whole script runs in one call; there is no waiting, jumping or calling.
Operands are 16-bit little-endian words read with `LDA [$30]` / `INC $30` / `INC $30`.

Callers:

- `C2:0000` -> `C2:0040` (called from `C0:DE33`): runs `setup_common`, clears the engine
  variables (`$0FAE`, `$0350-$0364`, `$02CD-$02D7`, `$0FA4`) and the palette list
  `$033F-$034E`, then for each 16-byte map object record at `entityTable + $C5` (until a
  record with type byte `+$0D` = 0): if the type is `$57-$7F` and event flag `+$08`
  (low nibble of `eventFlags + flag`) lies in the range of byte `+$09` (high nibble ..
  low nibble), sets `$0FA2` = type, `$0FA6` = record offset, runs `start[type - $54]` and
  increments `$0FA4` (the palette row base for the next object).
- `C2:0012` -> `C2:019E` (called from `C1:FFF0`): runs `phase2[$0FA2 - $54]`, reloads the
  remembered palettes (`C2:01E3`), clears two records whose `$008E` handler is `$3D34`,
  `JSL DB:F900`.

## Source language

`assets/vm/setup/scripts.oss`:

```
setup_common:
    clear_ec00
    poke $02CB, $651A
    end

start_63:    ; start[$63]              comment: which table entries use the label
    poke $0304, $0001
    spawn_main_record 0
phase2_63:   ; phase2[$63]             label in the middle of a script
    unpack_lz_vram 7
    load_palette 14, $000E
    spawn $1811, code:C256DB           address of a 65816 routine in bank $C2
    end

palettes_63: ; palettes[$63]
    pal $0D, 13                        palette list entry: row offset, palette id
    end
    ; unreferenced
    .byte $FF
```

Labels are generated (`setup_common`, `start_XX`, `phase2_XX`, `palettes_XX`, XX = the
first type using it) and can be renamed. Numbers are `$hex` or decimal. `tables.txt`
lists the three tables, one `$type label` line per entry.

`code:C2xxxx` operands are code addresses. The handlers they name are tracer seeds in
`db/seeds.txt` (`seed` lines, and the `ijump` line of `C2:0F8E` that lists them as targets of
`JMP ($0276)`); `python tools/formats/vm/cli.py seeds` prints the code operands of the scripts
with their uses.

## Opcodes

Handlers in bank `$C2`. Operands are words. Opcodes `$1F-$FE` are outside the table (31
entries) and do not occur.

| Op | Handler | Source form | Effect |
|---|---|---|---|
| `00`, `01` | `2218` | `load_palette.0 id, row`, `load_palette id, row` | `C2:26AC`: DMA 32 bytes from bank `$C2` at `D0:BB24[id]` to the colour buffer `bgPaletteShadow + 32 * (row & 15)`; remembers id in `$033F + row` |
| `02`, `03` | `222A` | `nop_02`, `nop_03` | nothing |
| `04` | `222B` | `spawn flags, code:C2xxxx` | `C2:0D53`: allocates one of nine records (`$0E60` busy bytes; records `7E:E600 + $200 * n`; flags bit 13 selects the upper six), `$0098` = flags, `$008E` = handler routine, clears the record's state words |
| `05`, `06` | `223C` | `nop_05`, `nop_06` | nothing |
| `07` | `223D` | `clear_objects` | `C2:0CEA`: DMA-fills `7E:E600` (`$1200` bytes), `$0800` (`$220`) and `$0E60` (`$200`) with zero |
| `08` | `2240` | `sound n` | `C2:30C2`: sound command 1 with the low byte of n (`$1E00-$1E03` = 1, n, 4, `$0F`; `JSL C3:0004`) |
| `09-10`, `11` | `2249` | `unpack_ram.9` ... `unpack_ram.10`, `unpack_ram g` | `C2:24C3`: unpacks entry g of the graphics table `D0:BC52` with the mask-and-history unpacker to RAM (`C2:24F1`; table format in [graphics.md](graphics.md#packed-graphics-tables)) |
| `12` | `2252` | `unpack_vram g` | `C2:2534`: the same to VRAM (`$2118`/`$2119`) |
| `13` | `225B` | `poke addr, value` | word at `7E:addr` = value |
| `14`, `15` | `226C`, `2275` | `nop_14 n`, `nop_15 n` | nothing (the handler is an `RTS` at `C2:272C`) |
| `16` | `227E` | `spawn_main flags, code:C2xxxx` | as `spawn`, then `C2:2293`: initialises the record from the map object record (`7E:C800 + $0FA6`: position bytes `+$0A`/`+$0B` * 16, `+$0E`), `JSL C0:003F` with the type, and loads the type's palette list (`C2:2309`) |
| `17` | `234B` | `clear_bg_map` | fills `7F:BC00` (`$400` bytes) and VRAM words `$3800-$3FFF` with `$0300` |
| `18` | `238A` | `clear_ec00` | DMA-fills `7E:EC00` (`$1080` bytes) and `7E:0E60` (`$200`) with zero |
| `19` | `23DA` | `spawn_main_record n` | `C2:3438`: allocates a record with handler `C2:34D8` and fills it from the 26-byte record n of the table at `D0:BC34` (pointers into bank `$C2`); then as `spawn_main` |
| `1A` | `23E7` | `unpack_vram_hi g` | `C2:25AD`: unpacks entry g to VRAM high bytes (`C2:25D7`) |
| `1B` | `23F0` | `clear_vram` | zero-fills `7F:BC00` (`$400` bytes) and VRAM words `$0000-$3FFF` (32 KB) |
| `1C` | `2459` | `run code:C2xxxx` | calls the routine (`$33` = address, `JMP ($0233)`); it returns to the interpreter |
| `1D` | `2464` | `unpack_lz_vram g` | `C2:2614`: LZ-decompresses entry g to `setupGfxBuffer` (`JSL C1:0014`), then unpacks that to VRAM |
| `1E` | `246D` | `unpack_lz_vram_hi g` | `C2:2660`: the same to the VRAM high bytes |
| `FF` | - | `end` | ends the script |

## Palette lists

`C2:2309` (from `spawn_main`, `spawn_main_record`): pointer = `CA:BE00[$0FA2 - $54]`
(bank `$C1`). Pairs of bytes until a first byte `$FF`: row = first byte + `$0FA4`, stored
in the record at `$0018 + i`; palette id = second byte, loaded into that row with
`C2:26AC`. In the source a pair is `pal $row, id`; the terminator is `end`. One label can
serve as a script and as a palette list (a lone `$FF`).

## Facts about the data (measured)

- 114 distinct entry labels: 77 script starts (both script tables and `setup_common`) and
  37 palette lists; 321 instructions and list entries.
- Opcodes in use: `01 04 11 12 13 16 17 18 19 1B 1C 1D 1E`.
- 9 distinct code addresses (8 in `spawn`/`spawn_main`, 1 in `run`).
- 2 unreferenced bytes (stray `$FF` after a palette list).
