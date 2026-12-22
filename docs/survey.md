# Initial structural survey of the ROM (historical)

> **Historical note (added 2026-12-20).** This is the first survey of the ROM, written before
> the code map, the names and the codecs existed. It is kept as it was written. It is not
> maintained, and several of its estimates and open questions have since been settled. For
> current facts use the top-level [README](../README.md), [layout.md](layout.md) and
> [modules/](modules/) for the code, [formats/README.md](formats/README.md) for the data, and
> [modding.md](modding.md) for free space. Points settled since:
>
> | Survey statement | Current state |
> |---|---|
> | 190,114 bytes of code; estimate 3,000-3,500 routines | 190,897 code bytes in the ROM and 3,648 routines, 288 of them in the boot program ([README](../README.md#status)) |
> | RAM program about 21 KB of code, 6,481 bytes traced; estimate 210-214 KB and about 100K instructions in all | the boot program holds 22,178 bytes of instructions; with the ROM code 213,075 bytes, 101,532 instructions ([boot-program.md](boot-program.md)) |
> | `C9:FD80-FFDA` looks like a dead duplicate of `CC:0900` | confirmed: an unused copy of the staff roll ([modules/cutscene.md](modules/cutscene.md)) |
> | `D0:C68F-DEEB` listed as a code region | `D0:C68F-C7FF` is data (sprite piece streams, `anim` codec); the code starts at `D0:C800` ([modules/data.md](modules/data.md), [modules/ringmenu.md](modules/ringmenu.md)) |
> | Module clusters A-H | replaced by the 20 subsystems ([layout.md](layout.md)) |
> | 256-opcode VM at `C1:251A`, purpose unknown | the AI script interpreter ([modules/ai.md](modules/ai.md), [formats/ai-scripts.md](formats/ai-scripts.md)) |
> | End of the `CA` event scripts not determined | settled by the `event` codec ([formats/event-script.md](formats/event-script.md), [formats/README.md](formats/README.md#codecs)) |
> | Bank `C2` interpreter scripts probably at `C1:4D80-7FFF` | set-up object scripts and sprite scripts ([formats/object-scripts.md](formats/object-scripts.md), [formats/setup-sprites.md](formats/setup-sprites.md)) |
> | Sound blocks "sound-effect sequences?", "sound-effect BRR?" | [formats/sound.md](formats/sound.md) |
> | About 230 KB of dense data in formats not yet determined | every data range is decoded by a codec except 2,464 raw bytes ([formats/README.md](formats/README.md#what-is-still-raw)) |
> | 39,586 bytes of `$FF`/`$00` padding | most of it lies in fixed areas or is not usable; usable free space is a few hundred bytes ([modding.md](modding.md#what-can-grow-and-what-cannot)) |

Results of the static survey made with an early tracer that is no longer in the repository. Numbers are measured by
that tracer unless marked "estimate" or "inferred". Treat roles as hypotheses to verify.

## Boot and interrupts

- Emulation RESET vector `$8004` -> `JML $C1:0010` -> `$C1:4CE5`, which decompresses the
  LZ blob at `$C7:7C00` (14,436 bytes) to `$7E:8000` (22,227 bytes) and does `JML $7E:AF0B`.
  That RAM program is about 21 KB of code (only 6,481 bytes of it traced statically).
- Native NMI/IRQ vectors point at RAM `$0100` / `$0104`; the game installs `JML`
  trampolines there:
  - `$C0:835E` -> NMI `$00:88CF`, IRQ `$00:8A4B`
  - `$C0:BC93` -> NMI `$00:C0A8`, IRQ `$00:C1CF`
  - `$C0:A646` -> NMI `$00:A64A`; `$C0:AC22` -> NMI `$00:AC26`
  - direct stores: NMI `$C0:20A7` (at `$C0:2893`), NMI `$C1:2F5E` (at `$C1:2F12`),
    IRQ `$7E:A266` (RAM program)

## Code

- 190,114 bytes traced as code in ROM (tier 1 solid 150,096; tier 2 +30,062 and tier 3
  +9,956 heuristic). Estimate including the RAM program: 210-214 KB, about 100K instructions.
- 2,376 distinct call targets in ROM (1,974 JSR, 402 JSL), 105 jump tables with 1,205
  entries. Estimate 3,000-3,500 routines.
- Hand-written. 2,654 REP / 2,536 SEP; 2,275 instructions are reached in more than one
  M/X state; PHD 301, TCD 201 (direct page is repointed constantly), PHB 335, PLB 566.
- Code regions:
  `C0:0000-3296`, `C0:3800-5DBA`, `C0:6400-A061`, `C0:A462-FD21`,
  `C1:0010-4D43`, `C1:8000-FFFF`, `C2:0000-D450`,
  `C3:0000-06C7`, `C6:4000-46E9`, `C7:5000-7128`, `C8:E0B0-EFEF`,
  `C9:FD80-FFDA` (no static reference; looks like a dead duplicate of `CC:0900`),
  `CC:0900-0B5A`, `CF:FE00-FF9F`, `D0:4C82-4ECF`, `D0:C68F-DEEB`, `D3:EA00-FFDF`,
  `D9:FC00-FE11`, `DB:F900-F9A7`, `DC:F927-FA8E`.
- 65% of bank `$C2` code is only heuristically traced: its routines are reached through
  RAM pointers (`JMP ($0276)`, `JMP ($020C)`), handler addresses stored as immediates
  (`LDA #$5775 / STA $008E,X`) and threaded scripts.
- `C0:8000-FFFF`, `C1:8000-FFFF`, `C2:A800-D4FF` execute in the mirror banks `$00/$01/$02`.
- A 64-byte RLE unpacker is copied from `C0:9A60` to RAM `$0B00`. The LZ decompressor at
  `C1:4C30` copies a 42-byte MVN loop from `C1:4C06` onto the stack and runs it there.

## Module clusters (roles inferred from the call graph)

| Cluster | Regions | Notes |
|---|---|---|
| A text/window/menu | `C0:0000-32FF`, `C7:5000-71FF` | JMP stub table at `C0:0000` |
| B combat/stats (?) | `C0:3800-5DFF`, `C8:E000-EFFF`, `D0:4C00` | stub table at `C0:3800` |
| C (?) | `C0:6400-7FFF`, `D0:C600-DEFF`, `D9:FC00` | stub table at `C0:6400` |
| D main field engine | `C0:8000-FFFF`, `C1:8000-FFFF`, `C2:A800-D4FF` | mirror banks; reset, NMI/IRQ, event VM, most PPU/DMA |
| E frame-macro family | `C1:0010-4D43`, `D3:EA00-FFFF`, `DC:F900`, `CF:FE00`, RAM program | LZ decompressor, 256-opcode VM |
| F object/AI engine | `C2:0000-A7FF` | stub table at `C2:0000`; 82% 16-bit A and index |
| G sound interface | `C3:0000-06C7` | `C3:0004` is the common entry |
| H self-contained | `C6:4000-46E9` | PPU-heavy |

Cluster E routines open with a frame prologue
(`PHD / PHP / REP #$20 / TSC / SEC / SBC #n / TCD / TCS`): locals are direct page on the stack.

## Interpreters

1. Event script VM at `$C1:E8D3` (runs as `$01:E8D3`). Fetch `LDA [$D1]`; opcodes `$00-$4F`
   via `JMP ($E922,X)` (81 entries, 57 handlers); `$50+` goes to the text engine. Second
   16-entry table at `$01:E902` indexed by `$D0` when negative. Scripts: `$C9:0000` = 1,024
   16-bit offsets then script for events `$000-$3FF` (setup at `C1:E77B`); `$CA:0000` same
   layout for `$400+`. End of the `$CA` script not determined.
2. Dialogue/window engine at `$C0:012C`. Stream pointer `$1D01-$1D03`; control codes
   `$50-$5F` via `JSR ($10DA,X)`; master table `C0:1098-1101`; state tables `C0:1A0C`, `C0:1A22`.
   Text encoding: `$80` space, `$81-$9A` a-z, `$9B-$B4` A-Z. Menu strings near `C0:33F0`.
3. 256-opcode VM at `$C1:251A`: `LDX $0144,Y / LDA $D04F15,X / ... / JSR ($2257,X)`; table
   `C1:2257` (217 distinct handlers); bytecode from `$D0:4F15` (about 28 KB). Purpose unknown.
4. Bank `$C2` object engine: 31-opcode interpreter at `C2:21BE` (`LDA [$30]`,
   `JMP ($21DA,X)`, script bank `$C1`, probably `C1:4D80-7FFF`), with direct-threaded calls
   and about 25 state tables (`C2:142E`, `C2:37CC`, `C2:8F51`, `C2:99CF`...).
5. Smaller dispatchers: `C8:E801` (42), `C0:3297` (132, button x menu-state matrix),
   `C1:36BC`, `CC:0B61`.

## Sound (bank `$C3`)

- Upload routine `C3:007E` (entry `C3:0000 JMP $002C`): 6 blocks, source pointers at
  `C3:0008`, ARAM destinations at `C3:0014`, each source prefixed by a 2-byte length.
- SPC700 driver `C3:0748`, 5,016 bytes -> ARAM `$0200`. Blocks `C3:2137` (7,168 bytes ->
  `$2C00`, sound-effect sequences?) and `C3:1AE2` (1,521 bytes -> `$4800`, sound-effect BRR?),
  three small tables (44, 24, 24 bytes).
- 33 instrument samples: 24-bit pointer table `C3:3DF9`, data `C3:4782-C4:D33C` (101,307 bytes).
- 64 songs: 24-bit pointer table `C3:3D39`, data `C4:D33D-C5:FF64` (76,840 bytes).
- Driver family: Square AKAO SNES v3 (vgmtrans calls it `AKAOSNES_V3_SD2`).

## Compression

- LZ format of `C1:4C30`: header `[type 0-5][00][size, big-endian]`, then literal runs and
  back-references. `tools/formats/lz/somlz.py` decodes it. Strict scan confirms 22 blobs
  (61,234 -> 86,011 bytes) in `$C7` (3), `$D8` (1), `$DA` (6), `$DB` (10), `$DC` (2). Following the callers confirms this is the complete set (see `docs/formats/lz.md`).
- About 230 KB of other dense data (`$CB`, `$CC`, `$CD`, `$CF`, `$CE`, `$D2`, `$DA`...) in
  formats not yet determined (maps, graphics).

## Padding

Runs of 32+ bytes of `$FF`/`$00` outside code total 39,586 bytes. Largest: `C7:4285-4FFF`,
`CB:3400-3FFF`, `CC:EADA-EFFF`, `D0:3520-3A2F`.
