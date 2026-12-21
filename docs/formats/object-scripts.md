# Object set-up scripts

When a map is loaded, map objects of type `$57-$7F` are not set up by the ordinary
object code: the bank `$C2` object engine runs a short script for each of them, which
loads graphics and palettes, allocates object records with their handler routines and
pokes engine variables. A second script per type runs later (`Setup_RunPhase2Far`). These types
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
| `C2:004F` | (code) | `LDA #$61BA`: the common script run before the others (`setup_common`). It is an immediate operand in code and is not rebuilt by the codec; the generated source writes it as `.loword(Setup_Scripts)` |

All addresses are 16-bit offsets in bank `$C1`. Entries 0-2 (types `$54-$56`) exist but
no path runs them (only types `$57-$7F` are selected). Several types share scripts, and
many `phase2` scripts start inside the matching `start` script (the start script runs
on into them). `C1:61B0-61B9` before the range is zero, `C1:651A-664D` after it is four
77-byte blocks that the scripts select with `poke $02CB, ...` (see below).

## Running scripts

`Setup_RunScript` (A = script address, D = `$0200`, DBR = `$7E`, M = X = 16 bits): `setupScriptPtr` =
pointer (bank `$C1`); loop: opcode = `[setupScriptPtr]` (8 bits), `$FF` ends the script, otherwise
the pointer += 1 and `JMP (Setup_OpcodeHandlers,X)` (handlers enter with M = X = 16 bits and return with
`RTS`). The whole script runs in one call; there is no waiting, jumping or calling.
Operands are 16-bit little-endian words read with `LDA [setupScriptPtr]` and two `INC`s.

Callers:

- `Setup_RunMapObjectsFar` -> `Setup_RunMapObjects` (called from `Entity_TrySpawn`): runs `setup_common`, clears the engine
  variables (`setupBgUploadMode`, `$0350-$0364`, `setupMode7Matrix`, `setupPaletteBase`) and the palette list
  `paletteRowIds`, then for each 16-byte map object record of `entityTable` (until a
  record with type byte `+$0D` = 0): if the type is `$57-$7F` and event flag `+$08`
  (low nibble of `eventFlags + flag`) lies in the range of byte `+$09` (high nibble ..
  low nibble), sets `setupObjectType` = type, `setupEntityOffset` = record offset, runs `start[type - $54]` and
  increments `setupPaletteBase` (the palette row base for the next object).
- `Setup_RunPhase2Far` -> `Setup_RunPhase2` (called from `Screen_ReloadState`): runs `phase2[setupObjectType - $54]`, reloads the
  remembered palettes (`Setup_ReloadPalettes`), clears records 7 and 8 when their `updateHandler` is `DialogueAnchor_Update`,
  `JSL Vram_UploadTileBlocks`.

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
`db/seeds.txt` (`seed` lines, and the `ijump` line of `C2:0F8E` in `SetupObj_CallHandler` that lists them as targets of
`JMP ($0276)`); `python tools/formats/vm/cli.py seeds` prints the code operands of the scripts
with their uses.

## Opcodes

Handlers in bank `$C2`. Operands are words. Opcodes `$1F-$FE` are outside the table (31
entries) and do not occur.

| Op | Handler | Source form | Effect |
|---|---|---|---|
| `00`, `01` | `Setup_OpLoadPalette` | `load_palette.0 id, row`, `load_palette id, row` | `Setup_LoadPaletteRow`: DMA 32 bytes from bank `$C2` at `SetupGfx_PaletteAddrs[id]` to the colour buffer `bgPaletteShadow + 32 * (row & 15)`; remembers id in `paletteRowIds + row` |
| `02`, `03` | `Setup_OpNop` | `nop_02`, `nop_03` | nothing |
| `04` | `Setup_OpSpawn` | `spawn flags, code:C2xxxx` | `SetupObj_Allocate`: allocates one of nine records (`setupObjectBusy` bytes; records `7E:E600 + $200 * n`; flags bit 13 selects the upper six), `flags` (`$0098`) = flags, `updateHandler` (`$008E`) = handler routine, clears the record's state words |
| `05`, `06` | `Setup_OpNopAlt` | `nop_05`, `nop_06` | nothing |
| `07` | `Setup_OpClearObjects` | `clear_objects` | `SetupObj_ClearAll`: DMA-fills `7E:E600` (`$1200` bytes), `$0800` (`$220`) and `$0E60` (`$200`) with zero |
| `08` | `Setup_OpSound` | `sound n` | `Setup_PlaySong`: sound command 1 with the low byte of n (`soundCommand`, `soundOperands` = 1, n, 4, `$0F`; `JSL Sound_Command`) |
| `09-10`, `11` | `Setup_OpUnpackRam` | `unpack_ram.9` ... `unpack_ram.10`, `unpack_ram g` | `Setup_UnpackEntryToRam`: unpacks entry g of the graphics table `SetupGfx_Entries` with the mask-and-history unpacker to RAM (`MaskHist_UnpackToRam`; table format in [graphics.md](graphics.md#packed-graphics-tables)) |
| `12` | `Setup_OpUnpackVram` | `unpack_vram g` | `Setup_UnpackEntryToVram`: the same to VRAM (`$2118`/`$2119`) |
| `13` | `Setup_OpPoke` | `poke addr, value` | word at `7E:addr` = value |
| `14`, `15` | `Setup_OpSkipWord`, `Setup_OpSkipWordAlt` | `nop_14 n`, `nop_15 n` | nothing (the word is read and dropped, then `Setup_DoNothing`) |
| `16` | `Setup_OpSpawnMain` | `spawn_main flags, code:C2xxxx` | as `spawn`, then `Setup_InitMainObject`: initialises the record from the map object record (`entityTable + setupEntityOffset`: position bytes `+$0A`/`+$0B` * 16, `+$0E`), `JSL Stub_Stats_InitActor` with the type, and loads the type's palette list (`Setup_LoadPaletteList`) |
| `17` | `Setup_OpClearBgMap` | `clear_bg_map` | fills `7F:BC00` (`$400` bytes) and VRAM words `$3800-$3FFF` with `$0300` |
| `18` | `Setup_OpClearUpperObjects` | `clear_ec00` | DMA-fills `7E:EC00` (`$1080` bytes) and `7E:0E60` (`$200`) with zero |
| `19` | `Setup_OpSpawnMainRecord` | `spawn_main_record n` | `SetupObj_SpawnFromRecord`: allocates a record with handler `ScriptedObj_Update` and fills it from the 26-byte record n of `ScriptedObj_Records` (`D0:BC34`) (pointers into bank `$C2`); then as `spawn_main` |
| `1A` | `Setup_OpUnpackVramHigh` | `unpack_vram_hi g` | `Setup_UnpackEntryToVramHigh`: unpacks entry g to VRAM high bytes (`MaskHist_UnpackToVramHigh`) |
| `1B` | `Setup_OpClearVram` | `clear_vram` | zero-fills `7F:BC00` (`$400` bytes) and VRAM words `$0000-$3FFF` (32 KB) |
| `1C` | `Setup_OpRun` | `run code:C2xxxx` | calls the routine (`setupScriptArg` = address, `JMP (setupScriptArg)`); it returns to the interpreter |
| `1D` | `Setup_OpUnpackLzVram` | `unpack_lz_vram g` | `Setup_UnpackLzEntryToVram`: LZ-decompresses entry g to `setupGfxBuffer` (`JSL Lz_DecompressFar`), then unpacks that to VRAM |
| `1E` | `Setup_OpUnpackLzVramHigh` | `unpack_lz_vram_hi g` | `Setup_UnpackLzEntryToVramHigh`: the same to the VRAM high bytes |
| `FF` | - | `end` | ends the script |

## Palette lists

`Setup_LoadPaletteList` (from `spawn_main`, `spawn_main_record`): pointer = `Setup_PaletteLists[setupObjectType - $54]`
(bank `$C1`). Pairs of bytes until a first byte `$FF`: row = first byte + `setupPaletteBase`, stored
in the record at `paletteRows + i`; palette id = second byte, loaded into that row with
`Setup_LoadPaletteRow`. In the source a pair is `pal $row, id`; the terminator is `end`. One label can
serve as a script and as a palette list (a lone `$FF`).

## Facts about the data (measured)

- 114 distinct entry labels: 77 script starts (both script tables and `setup_common`) and
  37 palette lists; 321 instructions and list entries.
- Opcodes in use: `01 04 11 12 13 16 17 18 19 1B 1C 1D 1E`.
- 9 distinct code addresses (8 in `spawn`/`spawn_main`, 1 in `run`).
- 2 unreferenced bytes (stray `$FF` after a palette list).
