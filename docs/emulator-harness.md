# Emulator harness

Runtime ground truth for the disassembly: what the CPU really executed and with which
register state, and proof that a rebuilt ROM still behaves like the original. Everything
lives in `tools/emu/`; everything it writes goes under `build/emu/` (gitignored: it is
derived from the ROM).

The emulator never opens a window, never plays sound and never touches the desktop's
keyboard or mouse. Controller input goes through the emulator's own input-override call.

- [Quick start](#quick-start)
- [The emulator and how it is hosted](#the-emulator-and-how-it-is-hosted)
- [run.py: one scripted run](#runpy-one-scripted-run)
- [Input scripts](#input-scripts)
- [Getting through the game: nav.py, flood.py, goexplore.py](#getting-through-the-game)
- [Coverage and register ground truth](#coverage-and-register-ground-truth)
- [compare.py: does a rebuilt ROM behave the same?](#comparepy)
- [Measured speed](#measured-speed)
- [Measured determinism](#measured-determinism)
- [Facts about the game found on the way](#facts-about-the-game-found-on-the-way)
- [Limits and things not done](#limits-and-things-not-done)

## Quick start

```
python tools/emu/setup.py                 # once: fetch Mesen 2.1.1 into tools/ext/mesen/
python tools/emu/selftest.py              # 6 checks, about 6 minutes (--quick: 3)

# a run: power-on to the hero under control, with screenshots
python tools/emu/run.py --rom baserom.sfc --inputs tools/emu/inputs/newgame.inp --shot-every 600

# the same with per-instruction coverage
python tools/emu/run.py --rom baserom.sfc --inputs tools/emu/inputs/sword.inp --trace

# does a rebuilt ROM behave like the original? (exit status 0 = yes)
python tools/emu/compare.py --a baserom.sfc --b build/x/som.sfc --inputs tools/emu/inputs/play_sword.inp

# what did the CPU do at an address?
python tools/emu/coverage.py merge        # all runs of baserom.sfc -> merged.cov.tsv
python tools/emu/coverage.py show C1BEFA
python tools/emu/coverage.py report       # against the static trace -> report.txt, findings.tsv
```

From Python:

```python
import sys; sys.path.insert(0, "tools/emu")
import coverage
cov = coverage.load()                 # build/emu/coverage/merged.cov.tsv
s = cov.get(0x01BEFA)                 # address exactly as executed (here the $01 mirror of C1)
s.flags, s.d, s.db, s.ea, s.ijmp      # {'MX'}, [0], [0x7E], [...], [...]
cov.at_rom(0xC1BEFA)                  # every mirror under which that ROM byte was executed
cov.rom_readers(0xD15C02)             # instructions that read that ROM byte as data
```

## The emulator and how it is hosted

**Mesen 2.1.1**, Windows build, from the official release page
(`https://github.com/SourMesen/Mesen2/releases/tag/2.1.1`). `setup.py` downloads
`Mesen_2.1.1_Windows.zip`, checks it against a pinned SHA-256
(`23ccc2bc…7d5cbe`), unpacks it to `tools/ext/mesen/` and writes `settings.json` next to
the exe (portable mode: nothing is written to the user's Documents folder, and Mesen's
first-run configuration window never appears). The zip holds only `Mesen.exe`; the
emulation core `MesenCore.dll` is packed inside it, so `setup.py` runs
`Mesen.exe --testrunner` once with no ROM, which unpacks the core and exits before any
user interface is created. Needs the .NET 8 desktop runtime. `setup.py --dest DIR` unpacks
somewhere else (that is how the script itself was tested).

The harness does **not** drive `Mesen.exe`. `tools/emu/mesen.py` loads `MesenCore.dll`
into the Python process with ctypes and calls the same flat C interface the Mesen front
end uses. Reasons:

- Mesen's Lua API cannot read CPU registers per instruction at a usable cost
  (`emu.getState()` serialises the whole console) and cannot switch on the trace logger.
  The C interface can, and the trace logger is native code.
- Headless is exact, not a setting: `InitializeEmu` is called with null window handles,
  and in that case the core creates no renderer, no sound device and no key manager at
  all (`InteropDLL/EmuApiWrapper.cpp` of the 2.1.1 source: all three are created inside
  `if(windowHandle != nullptr && viewerHandle != nullptr)`). Audio is mixed and dropped.
- One process per emulator, several at once, no shared state: each run gets its own
  scratch folder (`<run>/home/`).

What `mesen.py` sets up: port 1 = SNES pad, port 2 empty; RAM at power-on all zero (the
core's default is random); no battery file unless one is given; frame skipping off; no
rewind buffer, no auto-savestates, no on-screen display; maximum speed. The structs passed
in (`SnesConfig`, 10,024 bytes, and others) are laid out by hand from the 2.1.1 headers,
so the bindings are only valid for that version; `mesen.py` refuses any other core, and
`selftest.py` checks that the settings arrive (RAM really is zero, the pad really works).

Per-frame control: the core's `PpuFrameDone` notification calls back into Python on the
emulation thread once per frame, at the start of vertical blank. The callback sets the
pad state for the next frame, reads memory and may request a savestate or a screenshot.

Two things to know when writing code against `mesen.py`:

- **Call `close()`.** If the interpreter exits while the core is still loaded, the DLL's
  unload code waits for the emulation thread in a busy loop and the process stays behind
  using a whole core, in a state `taskkill` cannot end. `mesen.py` registers an exit hook
  that ends the process outright in that case (exit status 3), so a crashed script does
  not leave such a process; do not rely on it for the normal path.
- Savestates are only valid at instruction boundaries. `run()` therefore ends by asking
  the debugger to pause, and `save_state()` / `load_state()` are legal between `run()`
  calls. Inside the frame callback use `request_savestate(path)`.

## run.py: one scripted run

```
python tools/emu/run.py --rom ROM [--inputs SCRIPT] [--frames N] [--name NAME] [--out DIR]
       [--load-state FILE.mss] [--sram FILE.srm] [--trace]
       [--shot-every N] [--save-at-end] [--watch 7EE002:2,7EE004:2]
       [--no-video] [--no-apu] [--no-wram] [--no-spc]
       [--wram-exclude SPEC|FILE] [--wram-pages] [--dump-wram-at N] [--timeout S] [--quiet]
```

`--frames` defaults to the length of the script. Output directory: `build/emu/runs/NAME/`
(NAME defaults to the script's file name).

| File | Contents |
|---|---|
| `frames.tsv` | one line per frame: frame, pad (12 characters, order `BYsSUDLRAXlr`), video hash, APU-write hash, APU write count, SPC hash, WRAM hash, safe-WRAM hash (see compare.py for what each covers) |
| `inputs.inlog` | the pad state of every frame; feed it back with `--inputs` to replay the run exactly |
| `summary.json` | frames, wall time, speed, marks (`mark NAME` -> frame), files written |
| `shots/*.png` | screenshots (`shot NAME` in the script, `--shot-every N`) |
| `states/*.mss` + `.json` | savestates (`save NAME` in the script, `--save-at-end`); the `.json` says which run and frame |
| `watch.tsv` | `--watch`: the listed WRAM values at the end of every frame (hex, little-endian) |
| `wram_fNNNNNN.bin` | `--dump-wram-at N`: all 128 KB of work RAM at the end of frame N |
| `wram_pages.bin` | `--wram-pages`: one 32-bit checksum per 256-byte page per frame (512 per frame) |
| `home/` | the emulator's scratch folder; `native_stdout.log` holds what the core printed |

With `--trace`, also `build/emu/coverage/NAME.cov.tsv`, `NAME.romread.tsv`, `NAME.cdl`
(see [Coverage](#coverage-and-register-ground-truth)).

**Frame numbering and input timing.** Frame N is the N-th picture completed since
power-on (or since the loaded savestate). The pad state set at the end of frame N-1 is
polled by the console right then and is what the game reads during frame N; that is line N
of the pad log. Line 1 never reaches the game: at power-on nothing has polled yet, and a
savestate already contains the pad state for its first frame.

**Savestates carry one frame of input.** A state saved by `save NAME` at script frame K
holds the pad that the script set for frame K+1. A run continued from it must not repeat
that line: the continuation of pad log lines `1..K+1` is a log that starts with any
placeholder line followed by lines `K+2..`. (`selftest.py` check 5 does exactly this and
compares the continued run with the uninterrupted one.) States written by `nav.py`,
`flood.py` and `goexplore.py` are taken after a frame with nothing pressed where it
matters, and their logs are already in the "placeholder first" form.

## Input scripts

`tools/emu/inputs.py`; the format is documented at the top of that file. A script
(`*.inp`) is a list of commands:

```
wait N                  hold BTNS N             press BTNS [N=3] [GAP=9]
mash BTNS N [PERIOD=10] repeat K ... end        include FILE
shot NAME               save NAME               mark NAME
random N seed=S [profile=blind|explore]
```

Buttons: `A B X Y L R Up Down Left Right Select Start`, joined with `+`. A pad log
(`*.inlog`, one 12-character line per frame) is accepted wherever a script is.
`python tools/emu/inputs.py compact A.inlog B.inlog -o route.inp` turns logs into
`hold`/`wait` lines; `python tools/emu/inputs.py frames SCRIPT` prints a script's length.

`random` plays seeded pseudo-random input (`tools/emu/explore.py`): `blind` walks,
attacks, opens ring menus, confirms and cancels without looking at the game; `explore`
also reads the hero's position to notice that it is blocked and prefers ground it has not
stood on. A script with an `explore` segment depends on emulated RAM; `compare.py`
therefore records the pad log from ROM A and replays it on ROM B.

Scripts in `tools/emu/inputs/`:

| Script | Frames | What it does |
|---|---|---|
| `attract.inp` | 12,000 | no input at all: logo, title, the attract sequence, twice round |
| `newgame.inp` | 7,649 | title (Start at frame 1000) -> Game Select -> New Game -> name entry -> opening story -> the log bridge scene -> the hero under control in the pool below the waterfall (`mark control` at 7629, `save control`) |
| `sword.inp` | 13,592 | `newgame.inp`, then the walk to the sword (two text triggers on the way), the sword scene, back out of the pond and three swings through the bushes (`save sword` at 12749, `save bushes_cut` at 13572) |
| `play_blind.inp` | 19,649 | `newgame.inp` + 12,000 frames of `blind` play, seed 1 (walking around the first area before the sword) |
| `play_sword.inp` | 25,592 | `sword.inp` + 12,000 frames of `blind` play, seed 1: sword swings, ring menu, the first enemies. The default script for `compare.py` |

The name typed in `newgame.inp` is three key presses but only two letters are accepted
by the game ("CB" appears in the dialogue).

## Getting through the game

Random input alone does not get far: the first area is closed by bushes that only the
sword cuts, and the sword stands in a pond with a single way in. Three tools:

**`nav.py`** drives the hero by position and records the pad log:

```
python tools/emu/nav.py --state build/emu/runs/newgame/states/control.mss --name r1 \
       y=552 x=440 y=600 shot y=648 x=424 B*8/20 ...
```

Commands: `x=N` / `y=N` walk along an axis until the coordinate is reached or the hero is
stuck; `U30`, `DL12` hold directions; `B`, `B*8/20` press buttons; `w30` waits; `shot`.
It writes `build/emu/nav/NAME.mss` (end state), `NAME.inlog`, `NAME_k.png`, and the next
call continues from that state. `sword.inp` is five such logs joined by `inputs.py compact`.

**`flood.py`** maps where the hero can walk by trying it, breadth first, with a savestate
per reached position, and prints the walkable area as text; `--route X,Y` prints the pad
sequence to a reachable position.

```
python tools/emu/flood.py --rom baserom.sfc --state S.mss --name NAME --box 540,400,760,560 [--q 2 --step 2]
python tools/emu/flood.py --name NAME --route 648,872 --out route.inp
```

The default (`--q 8 --step 6`) is fast (about 30 moves are tried per second, 8 per
position) but can miss openings that need exact alignment; `--q 2 --step 2` visits every
position of the hero's 2-pixel lattice (about 50 moves per second). A text box
freezes the hero, so a flood stops at trigger tiles; continue from a state behind them.

**`goexplore.py`** explores by itself: an archive of savestates keyed by (map number,
x // 32, y // 32); it repeatedly picks one, plays 240-720 frames of `explore` input from
it and files every new cell reached. Score = ROM bytes newly executed or newly read
(the emulator's code/data log) + new cells + new maps; newer maps are picked more often.
Up to 3 worker processes, each with its own emulator and trace reducer.

```
python tools/emu/goexplore.py --rom baserom.sfc --name ex2 --minutes 40 --workers 3 \
       --root build/emu/runs/sword/states/bushes_cut.mss [--resume] [--no-trace]
```

Outputs: `build/emu/explore/NAME/archive.json` (cells, parent, score), `segs/segNNNNNN.json`
+ `.inlog` (every segment: parent state, seed, pad log, what it found), `states/*.mss`,
`log.txt`, and the coverage of everything executed in
`build/emu/coverage/NAME_rN_wK.cov.tsv` (N = run number, K = worker). To end a run early
create `build/emu/explore/NAME/STOP`; killing it loses that run's coverage (it is written
at the end). A segment is replayed with
`run.py --load-state <parent_state> --inputs segs/segNNNNNN.inlog`.

The map number used for the cell key is listed in `tools/emu/room_addrs.txt`
(`$7E:00DC-00DD`, see below).

## Coverage and register ground truth

### How it is recorded

The core's trace logger writes one fixed-width row per executed main-CPU instruction,
with the state before the instruction runs:

```
[ByteCode,11] [P,2h] [SP,4h] [D,4h] [DB,2h][EffectiveAddress,10][Align,45]
-> PC6, instruction bytes, P, S, D, DB, effective address (46 bytes per row)
```

10,000-13,000 rows per frame. The "file" it writes to is a Windows named pipe
(`tools/emu/tracer.py`): a worker process reads the stream, cuts it into blocks of one
million rows, reduces each block with numpy (`tools/emu/traceagg.py`, about 3.6 million
rows per second) and merges the result. Nothing is written to disk until the end. A
per-instruction Lua callback was not used: it cannot see D, DB or P, and it is much
slower than native trace rows.

What is taken from the rows:

- **M, X** from P; **E** is not in P and is rebuilt from the `XCE` instructions in the
  stream (new E = carry before), starting from the value read from the core.
- **D, DB, S** directly.
- **Effective address**, as the core computes it: for memory operands (direct page,
  absolute, indexed, indirect, stack relative) the first address read or written, resolved
  to 24 bits; for `JMP (a)`, `JMP (a,X)`, `JSR (a,X)`, `JML [a]` the destination.
- **RTS/RTL successors**: the address of the next row. Interrupt entries are excluded.
  A successor that is not the address after an executed `JSR`/`JSL` (anywhere in the
  loaded data) is a return used as a jump (`rjmp`).
- **ROM reads**: every memory operand whose effective address is in ROM, with the
  instruction that read it and the access width (from M or X).

In parallel the emulator's own code/data log is saved (`*.cdl`). It also sees DMA and
block-move reads, which have no effective address in the trace.

### Files

All in `build/emu/coverage/`; one set per traced run, mergeable.

`NAME.cov.tsv`, one line per executed address:

```
addr    count   bytes   flags   d      db     sp          ea                ijmp   ret
01BEFA  1304    A90F    MX      0000   7E     01F5-01F9   -                 -      -
```

| Column | Meaning |
|---|---|
| `addr` | 24-bit K:PC exactly as executed: `$00-$3F` mirrors are distinct from `$C0-$FF`; RAM code is `$7E/$7F:xxxx` or `$00:0000-1FFF` as the program counter had it |
| `count` | times executed |
| `bytes` | instruction bytes; several variants (RAM code that changed) joined by `\|`, at most 8 |
| `flags` | observed states: `mx`, `mX`, `Mx`, `MX` (upper case = 8-bit) and `E` (emulation mode) |
| `d`, `db` | lowest distinct values seen, at most 16; if there were more the list ends with `>HHHH`, the largest |
| `sp` | min-max of S at this instruction |
| `ea` | lowest distinct effective addresses, at most 16, then `>HHHHHH` = the largest |
| `ijmp` | observed targets of an indirect jump/call (at most 2,048) |
| `ret` | for RTS/RTL: every distinct address executed next (at most 4,096) |

Header lines (`# key value`) give the run, the ROM file name and its SHA-1, the script,
the frame count and the number of trace rows.

`NAME.romread.tsv`: `pc  width  ranges` - the ROM addresses (canonical, `$C0`-based,
inclusive ranges) that the instruction at `pc` read through a memory operand.

`NAME.cdl`: one flag byte per ROM byte (1 code, 2 data, 4 jump target, 8 subroutine
entry, `$10` X 8-bit, `$20` M 8-bit).

`python tools/emu/coverage.py merge` merges every file recorded from `baserom.sfc` into
`merged.cov.tsv` / `.romread.tsv` / `.cdl`. Runs of other ROMs (other tools trace rebuilt
ROMs with `run.py --trace` and those land in the same folder) are recognised by the ROM
SHA-1 in the header, listed and left out. Per-flag-state counts are not kept in the text
form: `count` is per address.

`python tools/emu/coverage.py report` compares with the static trace
(`tools/survey/trace.pkl`, read only) and writes `report.txt` and `findings.tsv`
(`kind  address  executed-as  detail`; kinds `notcode`, `misaligned`, `flags`,
`ijmp_target`, `rjmp`, `ram`).

### Numbers

Recorded from `baserom.sfc`, merged (`merged.cov.tsv`, 13 files):

| Run | Frames | Instructions traced |
|---|---|---|
| `attract` (no input) | 12,000 | 148 million |
| `newgame` | 7,649 | 105 million |
| `play_blind1` (12,000 frames of blind play from `control`, before the sword) | 12,000 | 170 million |
| `sword` (`sword.inp`) | 13,592 | 188 million |
| `t2_w0..2` (`goexplore.py`, 9 minutes, closed first area before the sword) | 145,732 | 2,061 million |
| `ex2_r1_w0, _w2` (`goexplore.py` from `bushes_cut`, 18 minutes; worker 1's share was lost, see Limits) | about 144,000 of 216,075 | 2,493 million |
| `ex2_r2_w0..2` (the same archive resumed, 14 minutes) | 201,099 | 2,782 million |
| `rt_base` (20 frames, recorded by another tool) | 20 | 0.2 million |
| **merged** | | **7,947 million** |

Distinct executed addresses: **42,885** (34,098 in ROM, 8,787 in RAM). By program bank:
`$00` 8,775, `$C0` 8,545, `$01` 7,926, `$C1` 1,530, `$02` 2,125, `$C2` 92, `$C7` 2,358,
`$D0` 1,460, `$C3` 739, `$C8` 310, `$D9` 164, `$CF` 74. So more than half of the code in
banks `$C0-$C2` runs through the `$00-$02` mirrors, and **no ROM byte was executed under
both of its mirrors**: every routine seen so far belongs to exactly one of the two.

Maps reached: `$080` (the first area, 205 cells of 32x32 pixels) and `$081` (the forest
east of it, 143 cells). In them: walking, wading, the sword scene, cutting bushes, fights
with the first enemies (taking and dealing damage), a treasure chest, the ring menu down to
the weapon-skill, status, controller-setup and button-assignment screens, text boxes.

Static code bytes (`tools/survey/trace.pkl`) executed, per bank:

| Bank | Static code bytes | Executed | % | of tier 1 | of tier 2 | of tier 3 |
|---|---|---|---|---|---|---|
| `$C0` | 59,321 | 37,041 | 62.4 | 63.0% of 58,834 | 0 of 389 | 0 of 98 |
| `$C1` | 51,209 | 20,087 | 39.2 | 41.7% of 48,207 | 0 of 2,639 | 0 of 363 |
| `$C2` | 49,568 | 4,586 | 9.3 | 26.6% of 17,225 | 0 of 23,791 | 0 of 8,552 |
| `$C3` | 1,698 | 1,494 | 88.0 | 90.3% of 1,367 | 0 of 20 | 83.3% of 311 |
| `$C6` | 1,770 | 0 | 0 | | | |
| `$C7` | 8,283 | 5,078 | 61.3 | 61.3% | | |
| `$C8` | 3,770 | 687 | 18.2 | 18.2% | | |
| `$C9` | 603 | 0 | 0 | | | 0 of 603 |
| `$CC` | 603 | 0 | 0 | | | |
| `$CF` | 298 | 135 | 45.3 | 45.3% | | |
| `$D0` | 6,381 | 3,126 | 49.0 | 49.9% of 6,264 | 0 of 104 | 0 of 13 |
| `$D3` | 5,592 | 0 | 0 | | 0 of 2,982 | |
| `$D9` | 492 | 339 (+10 not in the static set) | 68.9 | 67.9% of 476 | | 16 of 16 |
| `$DB`, `$DC` | 526 | 0 | 0 | | | |
| **all** | **190,114** | **72,573** | **38.2** | **48.2% of 150,096** | **0 of 30,062** | **2.8% of 9,956** |

So play so far says nothing, for or against, about the heuristically traced (tier 2) code:
none of it ran, in bank `$C2` or anywhere else. What did run in `$C2` is all tier 1.

Where the runtime disagrees with the static trace (`findings.tsv`):

- **Executed but not marked as code: 5 instructions, 10 bytes, `D9:FD2C-FD35`**
  (`REP #$30 / PHX / LDA $1844 / SEC / SBC #$0180`), reached by `JMP ($FD10,X)` at
  `D9:FD0D`. The survey's trace did not follow that table entry; the current database
  already has a routine there, so this confirms it.
- **Instruction starts inside a static operand: 0.**
- **Flag states the static trace does not have: 45 instructions**, none of them with a
  length that depends on the differing flag (no immediate operands): `C0:20A7-20E3` (32,
  runs with M=1 X=0 and partly M=0 X=0; static says M=1 X=1), `C0:8A4B-8A5B` (10) and
  `C0:C0A8` (interrupt entry: every state of the interrupted code), `C0:75C3` (`JSR`,
  seen with M=0 X=0, static M=1 X=1), `D0:D767` (`PLP`, seen M=1 X=1, static M=0 X=0).
- **Indirect jumps and calls: 24 sites executed, 182 distinct targets** (10 `JMP (a,X)`
  sites with 64 site/target pairs, 14 `JSR (a,X)` sites with 121). One target the static
  trace did not have as an instruction start: `D9:FD2C`, above. `JMP (a)` and `JML [a]`
  were never executed.
- **Returns used as jumps: 34 sites, 61 site/target pairs**, all but two in RAM code: the
  low-RAM stubs at `$00:01D7-06EA` and the RAM program at `$7E:8000` return into each
  other (`$7E:C412`, `$7E:C4A6`, `$7E:AA22`). In ROM: `C1:4CB3` (RTS to `$00:01E2/01E9`)
  and `C1:4CE4` (RTS to `C1:4CB4`).
- **Code executed from RAM: 8,787 instruction starts, 16,263 bytes.** Of the 6,481 bytes
  the static trace marks as code in the RAM program image (`$7E:8000-D6D2`), 5,539
  executed; 10,724 executed RAM bytes are outside it (other programs loaded to the same
  addresses at other times, and the low-RAM stubs at `$00:0100-0107`, `$01C9-01F6`,
  `$02C5-02D8`, `$05A7-05D8`, `$06D0-06EA`, `$0B00-0B30`). 25 RAM instruction addresses
  held more than one byte pattern. The `ram` rows of `findings.tsv` list the ranges.

Register observations over all executed addresses: 794 seen in more than one M/X/E state
(582 in ROM, 212 in RAM; for ROM the static trace has every observed state except at the 45 instructions above), 6,068 with more than one D (1,697 with more
than 16: the cap), 1,133 with more than one DB. D is `$0000` at 28,214 addresses; the next
most common are `$0300`, `$4300` (DMA registers as direct page), `$02EE`, `$01E1`. DB is
`$7E` at 19,584 addresses, `$00` at 13,307, `$7F` at 9,736. S ranges over pages
`$01-$15`. ROM bytes read through a memory operand: 201,311 (ROM offset, reading
instruction) pairs in `merged.romread.tsv`; the emulator's own log (`merged.cdl`) marks
72,583 ROM bytes as code and 333,872 as data (19.4% of the ROM touched).

## compare.py

```
python tools/emu/compare.py --a ROM_A --b ROM_B --inputs SCRIPT [--frames N]
       [--channels video,apu,spc,wram_safe] [--strict]
       [--wram-exclude SPEC|FILE] [--learn FILE] [--name NAME] [--keep] [--sequential]
```

Runs both ROMs with the same pad log and reports, per channel, the first frame that
differs. Exit status 0 = equal in the chosen channels, 1 = different, 2 = error.

| Channel | What is hashed every frame |
|---|---|
| `video` | every pixel of the finished frame |
| `apu` | running hash of every CPU write to `$2140-$2143` (port, value, order) and the write count |
| `spc` | the sound CPU's 64 KB of RAM and the DSP registers |
| `wram` | all 128 KB of work RAM |
| `wram_safe` | work RAM without the ranges in `tools/emu/wram_exclude.txt` |

Default channels: `video,apu,spc,wram_safe`. `--strict` adds `wram`.

**A ROM whose code has moved** differs in `wram` and must not differ in anything else:
return addresses on the stack and stored code pointers change. The default exclusion list
is one page, `$7E:0100-01FF`: the CPU stack of the field engine (S stays in
`$01B6-$01FF`) and the NMI/IRQ trampolines at `$0100-$0107`. It was not guessed:
`--learn FILE` records a checksum per WRAM page per frame for both ROMs and writes every
page that ever differed; for the moved-code test ROM below that was exactly this page.
If a rebuild moves code that the title/intro program calls (it runs with S up to `$07FC`)
or relocates something whose address is stored elsewhere, run `--learn` on a pair that is
equal in video/apu/spc and add what it finds.

Test ROM makers (fixtures under `build/emu/roms/`, never committed):

- `mkpatch.py baserom.sfc OUT ADDR=HEX...` pokes bytes.
- `mkmoved.py baserom.sfc OUT ADDR...` swaps adjacent routines and re-points their
  callers: same behaviour, different addresses.

### Proof

All on `tools/emu/inputs/play_sword.inp`, 25,592 frames from power-on (title, new game,
the walk to the sword, the sword scene, cutting the bushes, then 12,000 frames of seeded
blind play). Each comparison ran two emulators at once and took 162-169 seconds.

| Pair | Result | Exit |
|---|---|---|
| `baserom.sfc` against itself, `--strict` | video, apu, spc, wram, wram_safe identical for 25,592 frames | 0 |
| `baserom.sfc` against `poke_c1befc.sfc` (one byte: `C1:BEFC` `0F` -> `0E`, the operand of the `LDA #$0F` at `C1:BEFA` in the map collision test, which runs as `$01:BEFA`) | first difference: wram_safe frame 7,815, video 7,816, spc 7,818, apu 7,991 | 1 |
| `baserom.sfc` against `moved1.sfc` (8 pairs of adjacent routines swapped and their callers re-pointed: 579 bytes of code at new addresses, 586 ROM bytes differ), `--strict` | video, apu, spc and wram_safe identical for 25,592 frames; full `wram` differs from frame 1,092 (return addresses on the stack). With the default channels the verdict is "no difference", exit 0 | 1 (because of `--strict`) |

The same three were run earlier on `play_blind.inp` (19,649 frames) with the same
outcome: self identical; the poke caught at frame 10,423 (wram_safe), 10,424 (video),
10,426 (spc), 17,127 (apu); the moved ROM equal in the default channels.

```
python tools/emu/mkpatch.py baserom.sfc build/emu/roms/poke_c1befc.sfc C1BEFC=0E
python tools/emu/compare.py --a baserom.sfc --b build/emu/roms/poke_c1befc.sfc --inputs tools/emu/inputs/play_sword.inp
```

When a comparison fails, the two run directories are kept
(`build/emu/runs/NAME_a`, `NAME_b`): diff their `frames.tsv`, or rerun one side with
`--shot-every` / `--dump-wram-at N` around the reported frame.

## Measured speed

Machine: 12 cores / 24 threads; other agents' builds were running at the same time. The
console itself runs at 60.1 frames per second.

| Configuration | Speed |
|---|---|
| core with debugger, nothing recorded (first 600 frames) | 398 fps |
| the per-frame Lua helper alone: off / video hash / video hash + APU write log | 364 / 268 / 240 fps |
| `run.py` default: all five hashes every frame (`sword.inp`, 13,592 frames) | 215 fps |
| `run.py --trace` (`newgame.inp`; `sword.inp` with three other emulators running) | 100 fps; 82 fps |
| `compare.py`, two emulators at once | 150-245 fps each; `play_sword.inp` (25,592 frames) in 162-169 s |
| `goexplore.py`, 3 traced workers, including savestate loads | 210-240 fps in total |
| trace reduction (numpy) | 3.6 million rows per second; a frame is 10,000-13,000 rows |
| `flood.py` | 30 moves per second (`--step 6`), 50 (`--step 2`) |
| `selftest.py` | 5.5 minutes |
| `setup.py` (archive already downloaded) | 1.3 s |

A traced run is therefore about 1.4-1.7 times real time and an untraced one 3.5-6.5
times. The trace stream is about 0.5 MB of text per frame; it goes through the pipe and is
never stored.

## Measured determinism

Power-on state is fixed (RAM zero, no battery file, fixed configuration), so a run is a
function of the ROM and the pad log.

| Check | Result |
|---|---|
| `selftest.py` `repeat`: `play_blind.inp` in two separate processes, one after the other | every column of `frames.tsv` identical for 19,649 frames |
| `compare.py --strict`, base ROM against itself, both at once, `play_blind.inp` | video, apu, spc, wram, wram_safe identical for 19,649 frames |
| `compare.py --strict`, base ROM against itself, both at once, `play_sword.inp` | video, apu, spc, wram, wram_safe identical for 25,592 frames |
| `selftest.py` `resume`: state saved after frame 8,200, continued with the rest of the pad log | 11,449 continued frames identical to the uninterrupted run in video, SPC and WRAM |
| trace through the pipe against trace through a file (`newgame.inp`) | coverage files byte-identical |
| `sword.inp` built piecewise from savestates with `nav.py`, then run from power-on, then again with `--trace` | same hero position at the marks all three times: (504, 926) at frame 12,749 and (712, 859) at 13,572 |
| the trace does not disturb the run | `sword.inp` with `--trace` against the first 13,592 frames of an untraced `play_sword.inp` run: every column of `frames.tsv` identical |

## Facts about the game found on the way

Found by experiment with the harness unless a document is named; each is checked at run
time.

| What | Where | Evidence |
|---|---|---|
| Hero position X, Y (pixels, 16-bit) | `$7E:E002`, `$7E:E004` (object slot 0, +2 / +4); copies at `$7E:001C/001E` | the only 16-bit pair that follows the pad; walking changes it by 2 per frame |
| Hero facing | `$7E:E010`: 0 up, 1 down, 2 right, `$82` left | read after holding each direction |
| Current map number | `$7E:00DC-00DD` | named in `docs/formats/maps.md`; `$0080` in the first area, `$0081` after leaving it to the east |
| Newly pressed buttons, player 1 | `$7E:00CC`: bit 7 A, 6 X, 5 L, 4 R, 3 B, 2 Y, 1 Select, 0 Start | `C0:93ED-9411` builds it from the pad words; `C0:B7AA` tests bit 3 (B) to interact |
| Object slots | `$7E:E000 + $200 * n`; in the first map the sword is slot 3 (`$7E:E600`), position (500, 948) | dump of the slots; agrees with entity (31, 59) of map `$080` in `assets/maps` |
| Lily-pad tiles (`$82`, `$83`) block the hero; plain water tiles (`$AC`, `$B0`, `$B5`) do not | map `$080` | exact flood of the pool's east end (`flood.py --q 2`) against the tile grid from `tools/formats/maps render 80` |
| CPU stack | field engine `$01B6-$01FF`; title/intro program up to `$07FC`; sound upload code up to `$04F2` | `sp` column of the coverage |

How the sword is reached (map `$080`), since nothing in the game says so: the sword
object has interaction type 6, which `C0:B851` accepts only when the hero faces **down**
(the opposite of the object's facing, 0), is within 10 pixels horizontally and 36
vertically, and B is newly pressed. So the hero has to stand in the pond just north of
the sword. The pond is entered up a small cascade (tiles `$9E/$9F/$AE/$AF` at columns
37-38, rows 49-50) from the grass north of the "I have to find something to cut through"
trigger tile at (40, 54) on the right bank.

## Limits and things not done

- **Windows only.** The host loads a Windows DLL with ctypes, the trace goes through a
  Windows named pipe and the exit hook uses `TerminateProcess`.
- **Bindings are for Mesen 2.1.1 only** (hand-laid-out structs). `mesen.py` refuses another
  core version. One emulator per process.
- **Only the main CPU is traced.** The SPC700 sound program is not; `compare.py` covers the
  sound side by hashing SPC RAM, DSP registers and the port writes.
- **Effective address** is the first address a memory operand touches. For indirect modes
  that is the final address, not the pointer cell. Block moves (`MVN`/`MVP`) and DMA have
  no effective address in the trace: those ROM reads are only in the `.cdl`.
- **Sets are capped**: D, DB and effective addresses keep the 16 lowest values and the
  largest; `ijmp` 2,048; `ret` 4,096. Counts are per address, not per flag state.
- **E is inferred** from `XCE`; a run that starts from a savestate takes the starting value
  from the core.
- **`rjmp` is a classification, not an observation**: a return successor is a "jump" only
  as long as no loaded run saw a call in front of it. Merge before trusting it.
- **Interrupt handlers** are entered with whatever M/X the interrupted code had, so their
  first instructions show several flag states (the `flags` findings at `C0:8A4B` and
  `C0:C0A8`). That is real, not an error of the trace.
- **Coverage is what play reached.** See the numbers above for how far that is. Not
  exercised at all: loading a saved game (no battery file is ever supplied; `--sram`
  exists but no script uses it), a second controller, most of the world beyond the first
  maps, most bosses, magic, shops beyond what exploration walked into.
- **`compare.py` always starts at power-on** (no `--load-state`), so a comparison costs the
  full script length; 25,592 frames take 162-169 seconds.
- **The default `wram_safe` exclusion is one page** (`$7E:0100-01FF`). It was derived
  from one moved-code ROM (`--learn`); a rebuild that moves other code may need more
  (`--learn` again). `--learn` works on whole 256-byte pages.
- **`goexplore.py` writes coverage at the end of a run.** End it early with the `STOP`
  file; a killed run leaves the archive and states but no coverage. The same holds for a
  worker that fails: in run 1 of `ex2` one worker's trace reducer never got its pipe
  connection (a race when the pipe was re-used between segments; `tracer.py` now makes a
  new pipe per segment, and the 418 segments of run 2 went through), the worker gave up
  after its 10-minute wait, and its 7.5 minutes of coverage were lost. The archive cells it
  found were kept.
- **Exploration got two maps far** (`$080`, `$081`) in 32 minutes. The way on to the
  village was not found by the explorer and not routed by hand.
- **`flood.py` stops at text triggers** and knows nothing about enemies; `nav.py` is
  manual. Getting further through the story still means working out each gate by hand
  (which map, which trigger, which entity), as was done for the sword.
- Mesen's accuracy is taken as given; nothing here was compared with a real console.
