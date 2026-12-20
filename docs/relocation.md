# Relocation (stage 2): the shifted-build proof

The source is meant to be relocatable: code and data can move, and every address the game
uses follows the link. This file says how that is checked, what the check covers, what it does
not, and what is still pinned to a fixed address. The database side (generated contexts,
pointer operands, pointer fields, seeds) is described in `docs/database.md`, section
"Relocation".

## How to run the proof

```
# 1. the default build must still be byte-identical
python tools/build.py --build-dir build/reloc --strict-assets          # MATCH

# 2. a shifted build: every area that is not `fixed` has its first file moved to its end
python tools/build.py --build-dir build/reloc-rot --shift rotate       # SHIFTED BUILD OK, report in shift-report.txt

# 3. run both ROMs with the same input and compare frame by frame
python tools/emu/compare.py --a baserom.sfc --b build/reloc-rot/som.sfc \
    --inputs tools/emu/inputs/play_sword.inp --frames 25592 \
    --wram-exclude build/reloc/wram_exclude.txt --keep
```

Step 2 is the static check: every byte of the shifted ROM that differs from the original,
after mapping through the layout map, must be the operand of a symbolic reference. Step 3 is
the runtime check (channels: video, APU writes, SPC RAM snapshot, WRAM outside the excluded
cells).

Smaller builds for bisecting: `--shift rotate,areas=BANK_C8` (one area) or
`--shift pad=16,data=16,cdl=FILE` (padding; only a few banks have room, see below).

`build/reloc/wram_exclude.txt` (not in git; recreate it) holds:

| WRAM range | Reason |
|---|---|
| `00100-001FF` | the stack page (the harness default) |
| `08000-0D6D2` | the boot program copied to RAM: its code is relocated, so its bytes differ by design |

With these only, the `wram_safe` channel still differs from frame ~26 on, because many cells
hold ROM addresses (script pointers, animation pointers in actor records, palette animation
sources, the menu stream pointers, ...). Those cells legitimately hold the relocated value. The
proof treats a WRAM difference as explained when the differing word is the layout-map image of
the original word (the original value, read as an address in its bank, maps through
`shift-map.tsv` to the shifted value). Cells seen this way during the play_sword run include
the actor records (`7E:E000` + `$200` * n: `Actor::animListPtr` `$2A`, `animReturnPos` `$5E`,
`attackAnimTable` `$65`, `typeRecord` `$70-$7F`) and `paletteAnimEntries` + 8 (`7E:D208`,
`7E:D218`). They are not added to the exclude file one by one because the set depends on what
the game does; check a new difference with a WRAM dump (`run.py --dump-wram-at N`) of both
runs.

## What it covers and what it does not

- Only code and data that the input actually exercises are proven at run time. play_sword
  covers boot, the title, a new game, the first maps, menus, fights with the sword and a few
  map changes; the other input files add the attract mode and a blind play-through. Code never
  executed (most spells, most bosses, later maps, the world map flight, most of the shop and
  ring menus) is checked statically only.
- The static check sees every operand and every pointer field the database knows about. It
  cannot see a pointer that nobody marked: a raw 16-bit immediate used as an address, a
  pointer inside a codec binary whose codec does not report it, or an address computed by
  arithmetic from a bank start. Those are what the runtime check finds.
- Moving code or data changes cycle counts (page crossings of indexed reads, branch targets).
  The SNES schedules NMI and the SPC700 by the clock, so a shifted build can never be expected
  to be cycle-identical. Differences that come from timing only show up as short video windows
  during loads or fades that re-converge, and as SPC snapshot differences while the APU write
  stream stays identical; they are listed below as timing, not as relocation bugs.

## Areas that stay fixed

Marked `fixed` in `db/modules.txt` (the reasons are in the comment at its top):

| Range | Why it cannot move |
|---|---|
| `C0:FFB0-C1:0000` | the cartridge header and vectors |
| `C3:06C8-C4:FFFF` | sound codec blobs, one per bank; the last sample of C3 runs on into C4 (the driver steps the bank at the wrap, C3:0489) |
| `C6:0000-4000` | world map tiles, read as bank `$C6` + computed offset (C1:F83C) |
| `C6:7D80-C7:5000` | world map: pointer words at C6:8000 with bank bits at C6:7FC0, read by RAM code copied from C0:9A60 |
| `CB:0000-CC:0900` | compressed tileset stream: tileset 27 starts at CB:FC32 and crosses into CC |
| `CD:0000-CF:FE00` | the map piece stream CD:0804 -> CE -> CF crosses bank ends; the bank of a piece comes from its number (C0:CC72) |
| `D4:0000-D5:0000` | weapon / effect sprite tiles: `Gfx_ExpandTilesForActor` gets bank `$D4` and Y = tile number * 24 from the bank start (C1:86C6, C0:EA31) |
| `D5:0000-DA:FFFF` | sprite tile pools: type records give the first tile as a 64-byte unit number and bank - `$D5` |
| `DC:0000-DF:FFFF` | map tiles: type 6 run lists address DC:0000 + index * 32 through banks DC-DF; tile animation DMAs from bank `$DC` at `$8000 + n * $200` |

Making any of these movable means changing the code that computes the address (adding a base
symbol), which changes bytes; that is a stage-3 decision.

## Remaining raw address-like operands

`shift-report.txt` of the rotate build lists every raw value that looks like a ROM address.
Current counts and what they are:

| Category | Count | What they are |
|---|---|---|
| `long-rom` | 39 | `f:$xx0000,x` bank-start operands indexed by a full pointer in X (C0, D0, C2: the table is the whole bank); correct as long as the index is relocated |
| `abs-rom?` | 7 | absolute operands whose DB is unknown statically and that are in fact hardware / RAM (C0:17C3, C1:8056...) |
| `imm-code` | 59 | 16-bit immediates equal to a code address in the bank: counts, masks and VRAM addresses that coincide (checked by hand for the ones the runtime reaches) |
| `imm-data` | 10 | 16-bit immediates equal to a data address; the ones executed in the runs are VRAM / offsets |
| `imm-bank` | 198 | 8-bit bank immediates (`lda #$C7 / pha / plb`, `lda #$C8 / sta ptr+2`); these only need changing if a range moves to another bank |
| `mvn-rom` | 8 | MVN bank operands, same as above |
| `data-ptr` | 51 | words in data that happen to equal a code address (inside tables of counts / tile numbers) |

None of the executed ones is a missing relocation as far as the runs show; the unexecuted
ones are unproven.

## Status (2026-12-20, branch reloc/stage2b)

Full rotate build (`--shift rotate`, 849,647 bytes moved, static check OK), compared over all
25,592 frames of play_sword:

| Channel | Result |
|---|---|
| video | identical to frame 14,510 except frames 6,972-6,977 (timing, below); differs from 14,511 (3 frames), then from 14,996 on |
| apu (writes to the SPC) | identical to frame 14,993; differs from 14,994 on |
| spc (SPC RAM snapshot) | 14 scattered single frames 1,875-2,946 (timing), then from 14,994 on |
| wram_safe | differs from frame 26: relocated pointer cells (see above); not yet separated automatically from real differences |

The other input files, same build (final commit): attract (12,000 frames) identical in video,
apu and spc. newgame (7,649), sword (13,592) and play_blind (19,649): apu identical over the
whole run; video differs only in frames 6,972-6,977 and spc only in the same 14 timing frames
1,875-2,946 as play_sword.

**Timing differences, not relocation bugs.** Frames 6,972-6,977: with only bank C8 rotated,
WRAM (both banks, 128 KiB dumps at 6,971 and 6,972) is identical except two palette-animation
source pointers that hold the relocated value, yet for 6 frames the tile animation DMA
(`tileAnimSource`, NMI at C0:C30A) uploads tiles from DC:CC00 that the original never reads;
the picture then re-converges. The NMI lands at a different point of the map-load code
because moved data changes page-crossing cycles. The SPC snapshots at 1,875-2,946 differ while
the APU write stream is identical: the same effect on the SPC700 clock.

**Open:** the divergence at 14,511 / 14,994. Next step: bisect by area with
`--shift rotate,areas=...` to 15,100 frames, then trace both ROMs and diff their ROM reads
through `shift-map.tsv`.

Pad builds: only banks C1, CA, D2 and D9 have room for `pad=16,data=16` (with
`cdl=merged.cdl`: 15 + 4 + 10 + 1 insertions of 16 bytes). That build over play_sword: apu
and spc identical for all 25,592 frames, video differs from frame 15,023, close to the
divergence of the rotate build, so the open bug is probably in one of those four banks.
