# Emulator harness

Runtime ground truth for the disassembly: what the CPU really executed and with which
register state, and proof that a rebuilt ROM still behaves like the original. Everything
lives in `tools/emu/`; everything it writes goes under `build/emu/` (gitignored: it is
derived from the ROM).

The emulator never opens a window, never plays sound and never touches the desktop's
keyboard or mouse. Controller input goes through the emulator's own input-override call.

- [Quick start](#quick-start)
- [What belongs to the game](#what-belongs-to-the-game)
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
python tools/emu/selftest.py              # 13 checks, about 5 minutes (--quick: 3)

# everyday check of the moved ROMs: build them, make their start states, run the sample of jobs
make sample BUILD=build/x                 # `python tools/emu/movedcheck.py build/x` leaves out the shuffled ROM

# a run: power-on to the hero under control, with screenshots
python tools/emu/run.py --rom baserom.sfc --inputs tools/emu/inputs/newgame.inp --shot-every 600

# the same with per-instruction coverage
python tools/emu/run.py --rom baserom.sfc --inputs tools/emu/inputs/sword.inp --trace

# does a rebuilt ROM behave like the original? (exit status 0 = yes)
python tools/emu/compare.py --a baserom.sfc --b build/x/som.sfc --inputs tools/emu/inputs/play_sword.inp

# what did the CPU do at an address?
python tools/emu/coverage.py merge        # all runs of baserom.sfc -> merged.cov.tsv
python tools/emu/coverage.py show C1BEFA
python tools/emu/coverage.py report       # against the database code map -> dbreport.txt, dbfindings.tsv

# reach the rest of the game: one job per door record, traced on 3 emulators, merged as it goes
python tools/emu/mkjobs.py doors doors1 --state build/emu/runs/sword/states/bushes_cut.mss --frames 1200
python tools/emu/batch.py run doors1 --workers 3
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

## What belongs to the game

The tools of `tools/emu/` know no game. What this one adds is in one module that `game.toml` names
(`[plugins] emulator = "tools/game/emu.py"`): an instance of a subclass of `snesdis.emu.game.EmuGame`.

| Member of `EmuGame` | For this game | Without it |
|---|---|---|
| `ready`, `compile_action`, `start` | actions `warp`, `event`, `trigger`, `script` through the event VM, when the field is idle | the generic action: RAM writes when RAM holds given values |
| `use_rom` | the field NMI trampoline of a moved ROM | nothing |
| `room` | the map number, channel `map` | 0: the channel is always equal |
| `requirements` | `door`, `map`, `event`, `actor`, `cast`, `input2` | `exec`, `not_exec`, `ram` |
| `profiles` | seeded play: `tools/game/play.py`, `play2.py` | `buttons`: seeded presses |
| `job_fields`, `job_frame` | `monster_hp` | none |
| `boot`, `recipes`, `confirm`, `step_action`, `settled` | the five start states | `[emulator] boot` of the profile: input scripts whose `save NAME` lines make the states |
| `lint_job`, `result`, `selftest`, `wild_from` | checks of a job, extra result fields, facts for `selftest.py`, where a crashed run ends up | defaults |

A game without the module has everything else: runs with recorded, scripted or seeded input,
`compare.py` on all channels, coverage and traces, and job lists. Tools that are this game's alone, and
use the generic ones: `nav.py`, `flood.py`, `goexplore.py`, `mkjobs.py`, `mkcover2.py`, `reach.py`.

`GAME_PROFILE` names another game's `game.toml`; its `[emulator]` section has `boot` (input scripts),
`wram_exclude` (a file of WRAM ranges) and `sample` (a sample of jobs).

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

The harness does **not** drive `Mesen.exe`. `toolkit/snesdis/emu/mesen.py` loads `MesenCore.dll`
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
- **A second `load()` in one process** (another ROM, or the same ROM again) unloads the ROM that
  is there first (the core's `Stop`), then loads the new one as if it were the first. Two things
  depend on that. The new ROM stops at its first instruction only if the core reports "paused"
  when `LoadRom` samples it; with no ROM loaded `Pause()` sets a plain flag, while with a
  debugger it is a one-instruction step that clears the report for a millisecond or two.
  `run()` refuses to start (`RuntimeError`) if the emulator is not stopped. See
  [Measured determinism](#measured-determinism) for what that race looked like. And the core's
  `LoadRom` writes the old ROM's save RAM to `Saves/<ROM file name>.srm` before it reads the new
  ROM's from there: with the same file name (both moved ROMs are `som.sfc`), or the same ROM
  again, the new run started with the old run's save RAM, even when a battery file was given.
  `load()` now starts every ROM with save RAM all zero, or the battery file given, and with an
  empty code/data log (`Debugger/<ROM file name>.cdl` was carried over the same way).
- **While the emulator is stopped** (between `load()` / `run()` and the next `run()`) the
  emulation thread is held in `mesen.py`'s callback, and scripts may be loaded and removed freely.
  A program that calls the core directly has to do the same ([The selection](#the-selection-892-jobs),
  "Crashed workers").

## run.py: one scripted run

```
python tools/emu/run.py --rom ROM [--inputs SCRIPT] [--frames N] [--name NAME] [--out DIR]
       [--load-state FILE.mss] [--sram FILE.srm] [--trace]
       [--shot-every N] [--save-at-end] [--watch 7EE002:2,7EE004:2]
       [--no-video] [--no-apu] [--no-wram] [--no-spc] [--ppu] [--spcio]
       [--wram-exclude SPEC|FILE] [--wram-pages] [--dump-wram-at N] [--timeout S] [--quiet]
```

`--frames` defaults to the length of the script. Output directory: `build/emu/runs/NAME/`
(NAME defaults to the script's file name).

| File | Contents |
|---|---|
| `frames.tsv` | one line per frame: frame, pad (12 characters, order `BYsSUDLRAXlr`), video hash, APU-write hash, APU write count, SPC hash, WRAM hash, safe-WRAM hash (see compare.py for what each covers); with `--ppu` one more column, the hash of video RAM, palette RAM and sprite RAM |
| `spcio.txt` | `--spcio`: one line per 1,024 reads of the sound CPU from its ports `$F4-$F7`: read count, running hash of (port, value), and the frame it fell in (a hint, not compared); last line `end COUNT HASH FRAME` |
| `inputs.inlog` | the pad state of every frame; feed it back with `--inputs` to replay the run exactly |
| `summary.json` | frames, wall time, speed, marks (`mark NAME` -> frame), files written |
| `shots/*.png` | screenshots (`shot NAME` in the script, `--shot-every N`) |
| `states/*.mss` + `.json` | savestates (`save NAME` in the script, `--save-at-end`); the `.json` says which run and frame |
| `watch.tsv` | `--watch`: the listed WRAM values at the end of every frame (hex, little-endian) |
| `wram_fNNNNNN.bin` | `--dump-wram-at N`: all 128 KB of work RAM at the end of frame N |
| `wram_pages.bin` | `--wram-pages`: one 32-bit checksum per 256-byte page per frame (512 per frame) |
| `home/` | the emulator's scratch folder; `native_stdout.log` holds what the core printed |

The video and APU-write columns come from the Lua helper, which writes one line per
frame; `run.py` rejects the run if the number of lines is not the number of frames (a
helper that saw frames the frame callback did not, or the reverse, would put its hashes
on the wrong lines).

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

`random` plays seeded pseudo-random input (`tools/game/play.py`; `buttons`, for any game, in `toolkit/snesdis/emu/explore.py`): `blind` walks,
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
| `status_screens.inp` | 15,156 | `sword.inp`, then the ring menu's settings ring: the status screen (`mark status` at 13,992), back to the field, the weapon-skill page and the detail of the sword (`mark detail` at 15,006) |
| `status_party.inp` | 3,106 | `load_slot1.inp` with a battery file whose slot 1 holds a party of three (`build/emu/states/party3w.srm`), then the status screen of the second and third character, which also draws their MP (`mark status2` at 2,879, `status3` at 3,046). Needs `--sram` |
| `load_slot1.inp` | 2,312 | power-on with a battery file (`run.py --sram`): title, Game Select, Game File, slot 1, the saved game under control |
| `save_slot1.inp` | 388 | on the save screen: save into slot 1, back to the field |
| `ring_party.inp` | 6,008 | `load_slot1.inp` with `party3w.srm`, then the ring menu: the weapon ring turned and a weapon equipped (`mark weapons` at 2,592), the item ring and an item used on a character (`items` 2,892, `used` 3,136), the second character's rings and a weapon equipped for it, the third character's rings, the settings ring turned once round (`settings` 4,612), the armour rings with a piece taken off and put back, the targeting entry (`targeting` 5,576). Needs `--sram` |
| `menu_settings.inp` | 6,020 | `load_slot1.inp` with `party3w.srm`, then the settings ring's full-screen menus: the weapon-level page of the second character (`weapon_levels` 2,806) and its magic-level page (`magic_levels` 2,973), the action grid with a cell and a gauge level set (`action_grid` 4,066), the window editor (`window_edit` 4,736), the controller editor with two assignments and the controller type changed, set with Start (`controller_edit` 5,319). Needs `--sram` |
| `magic_forced.inp` | 6,341 | **forced**: `load_slot1.inp` with a battery file saved from `partyF` (`mkstate.py --from build/emu/states/partyF.mss --out S.mss script:1F0600 sram:FILE.srm`): the second character's spirit and spell rings and a spell cast on the first character (`spirits` 2,686, `cast` 3,268), the third character's spirit and spell rings, the magic-level page with the detail of two spirits (`magic_levels` 4,809, `spell_detail` 5,220), the detail of a weapon at level 8 (`weapon_detail` 5,875). Needs `--sram` |
| `shop_buy_sell.inp` | 11,047 | `load_slot1.inp` with a battery file saved in the item shop of map `$101` (`mkstate.py --from build/emu/states/party3w.mss --out S.mss warp:059 script:1F0600 sram:FILE.srm`): the shop's Buy / Sell choice (`choice` 2,956), the buy ring with no gold (`buy` 3,145), the sell ring: items sold, one refused, the second sell ring (`sell` 6,520), buying with the gold: an item several times (`rebuy` 9,692) and two pieces of armour, leaving the shop (`field` 10,987). Needs `--sram` |
| `inn_save.inp` | 4,802 | `load_slot1.inp` with a battery file saved in the inn of map `$103` with gold (the end of `shop_buy_sell.inp`, `run.py --save-at-end`, then `mkstate.py --from END.mss --out S.mss warp:05C script:1F0600 sram:FILE.srm`): the price and its Yes / No choice (`choice` 2,638), the night, the save choice (`save_choice` 3,622), the save screen (`save_screen` 3,950) with the cursor moved, the confirmation with the summary of the saved game, saving over slot 1. Needs `--sram` |
| `inn_nogold.inp` | 3,134 | `load_slot1.inp` with a battery file saved in the inn of map `$103` by `party3w` (no gold; door `$05C` as above): Yes, the "not enough" text (`nogold` 2,826), back to the field. Needs `--sram` |
| `settings_revert.inp` | 5,771 | for a job on the field with a party of three (job `menu_settings` of `joblists/unexecuted.jsonl`): `settings_body.inp` (the menus of `menu_settings.inp` without its load screen), then the cancel and Select-revert paths of the action grid, the window editor and the controller editor |
| `settings_select_revert.inp` | 3,663 | for a job on the field with a party of three (job `menu_select_revert`): the weapon- and magic-level pages of the second character, the action grid, then Select inside the window editor and the controller editor before a changed configuration remaps the buttons |
| `status_flags.inp` | 794 | the status screen of each of the three characters, for a job whose status words are poked (job `status_flags`) |
| `buttons_all.inp` | 1,280 | every button alone and four pairs, 5 frames each, six times over, for a job that holds the button configuration at five values in turn (job `remap`) |
| `ring_debug.inp` | 514 | the ring menu opened, turned and left a few times; with event flag `$F5` poked it shows the leader's position (job `debug_pos`) |
| `debug_combo.inp` | 460 | R held alone, then A+L+R with R pressed twice: the marker-tile combination, for a job with the count poked to `$27` (job `debug_combo`) |
| `name_entry.inp` | 2,250 | power-on, New Game, the name entry screen (`name_entry` 1,246): letters with the cursor moved in all four directions, the name filled past its limit of six (`full` 1,518), two letters deleted with Y, every other button, Start (`named` 1,950), the opening story |
| `status_body.inp` | 1,564 | `status_screens.inp` without its start, for a job that begins at `bushes_cut` (job `status_body`) |
| `reset_load.inp` | 2,600 | from a state with a saved game in the battery RAM: the soft reset (L + R + Start + Select), logo, title, Game Select, Game File, slot 1, the saved game under control (job `reset_load`) |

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

## Reaching the whole game: jobs, states and batches

Exploration from the start reaches two maps. Everything else is reached directly, by making
the game run its own map changes and event scripts from a savestate in the field:

| Tool | What it does |
|---|---|
| `jobs.py` | one bounded job: load a state (or power on with a battery file), optional WRAM pokes, make the event VM run an action, play seeded input |
| `batch.py` | runs a list of jobs on up to 3 traced emulators, writes coverage chunks and merges them into the merged files as it goes, survives crashed workers, resumable |
| `mkjobs.py` | writes a batch's job list: one job per door record, per event, per spot trigger, or plain play |
| `mkstate.py` | builds a savestate by running events, raw VM scripts, warps and pokes in order (party members, weapons, items, spells), and dumps the battery RAM; `--rom ROM --states DIR` builds the five job start states below for any ROM |
| `jobcmp.py` | runs a job list on the original and on moved ROMs, each ROM from its own states, and compares video, sound writes, sound chip, map, picture memory and sound port reads frame by frame |
| `reach.py` | what the batches reached (maps, doors, events, failures), as markdown for the findings document |
| `dbreport.py` | compares the coverage with the database code map (`coverage.py report`) |

### How an action is started: the event VM

`jobs.py` writes a short event VM script to WRAM `$7E:0140` (below the field engine's stack,
which stays in `$01B6-$01FF`) and, on the first frame where the field is idle, points the
VM at it: `$D1-$D3` = `$7E:0140`, triggering actor `$D4` = 0 (the hero), state `$D0` = 1.
"Field idle" = `nmiVector` (`$0100`) holds the field trampoline `jml $00:C0A8`, `$D0` = 0,
`$FF` = 0 (no map change pending), `$E8` bit 2 clear, `$52` = 0. The next `Event_Update`
then runs the script with the game's own handlers:

| Action | VM bytes | What the game does |
|---|---|---|
| `{"warp": n}` (door record n, `C8:3000`) | `18+(n>>8)` `n`, `00` | `Event_OpWarp` -> `Event_Trigger` `$800+n`: door record to `mapId` / `doorTargetX/Y` / `doorMode`, `Camera_SaveStateAndBackup`, `mapChangeState = $40`; the field loop runs the door transition and `Map_Load` (header, layers, entity spawn, the map's entry trigger) |
| `{"event": n}` (`$000-$7FF`) | `10+(n>>8)` `n` | `Event_OpJump` -> `Event_Trigger` n: the script table lookup (`C9:0000` / `CA:0000`); the VM continues in the ROM script |
| `{"trigger": t}` | `$800+`: as warp; `$C00+`: `1C t`; `$D00+`: `1D t&$3F`, `00` | spot triggers: `$C00+` sets `mapChangeFlags = 4` (the Mode 7 scene at `C6:4000`), `$D00+` calls `Field_RequestWorldMapLanding` (`mapChangeState = $81`: Flammie and the world map) |
| `{"script": "hex"}` | the bytes | anything else, e.g. `1E80` = `give_item $80`, `2B01` = `party_add 1` |

After the action the job plays `frames` frames of seeded input (`explore.py` profiles:
`blind`, `explore`, `magic`, `cast`, `none`), optionally after `input_after` frames, and
optionally on a second pad (`pad2`; it reaches the game only with something in controller port
2: `batch.py --port2`, or the job's own `port2`, `"pad"` or `"multitap"`, in `jobcmp.py`, whose
`lint` refuses a job that has the one without the other). `hooks`
write or copy WRAM at frames counted from the action, under conditions on live RAM (below). A job can instead power on
with a battery file (`sram`) and play an input script first (`inputs`), which is how the
load screen is reached. The result line (`results.jsonl`) lists the maps in which the field
was idle (`idle_maps`), the end map and the VM state at the end.

Proof that a warp really loads and plays the map: door `$012` from `bushes_cut` (map `$080`)
sets `mapId = $017` on the frame the script runs, the hero walks out of the old map for 200
frames (door transition 1), the new map loads and the field is idle in map `$017` from about
frame 260; a screenshot at frame 300 shows the new map with the party HUD, and blind input
moves the hero there (`build/emu/cover/probe_012/`).

### Coverage sets: legit and forced

`merged.cov.tsv` (the set other tools import) holds only runs from **legitimate states**:
states the game produced itself, plus actions started through the event VM as above. Door
warps, events, spot triggers and `give_item` / `party_add` scripts run out of story order,
but every instruction executed is the game's own code entered through its own mechanism.
Runs from states with **pokes** (WRAM writes that set game state directly: hit points,
weapon and magic levels, known spells, gold) are kept apart in `merged_forced.cov.tsv`: they
can take paths the real game never takes. A coverage file says which set it belongs to in
its `# set legit|forced` header; `coverage.py merge` rebuilds both merged files from the
per-run files, `coverage.py sync` adds per-run files a merged file does not list yet.
`mkstate.py` marks a state built with pokes as forced in its `.json` sidecar and `mkjobs.py`
gives every job on such a state the `forced` set.

### States used

| State | Built by | Set | Contents |
|---|---|---|---|
| `build/emu/runs/sword/states/bushes_cut.mss` | `sword.inp` | legit | the hero alone with the sword, map `$080` |
| `build/emu/states/party3.mss` | `mkstate.py --from bushes_cut event:040 event:041` | legit | events `$040` / `$041`: the girl and the sprite named (naming screens) and added (`party_add`) |
| `build/emu/states/party3w.mss` | `party3` + `script:1E80 1F08 1E89 1F08 ... 2F44` + `script:1E40 ... 1E4C` | legit | `give_item $80+9t` for the eight weapon types (each followed by `op_1F $08`, as the scripts do), `restore $44`, `give_item $40-$4C` |
| `build/emu/states/partyF.mss` | `party3w` + pokes | forced | hp / hpMax 999 (`+$182`), weapon levels 8 (`+$1C0`), magic levels 8 (`+$1C4`), MP 99 (`+$186`), every spell known (`7E:E3C8+n` bits 3-5, `7E:E5C8+n` bits 0-2), gold 999,999 |
| `build/emu/states/party3w_saved.mss` | `party3w` + `script:1F0600` | legit | the save screen (event VM `1F 06 00`) confirmed with its defaults: the game saved, so the battery RAM in the state holds a used slot (for the job that saves over it) |

The exact steps are `RECIPES` in `mkstate.py` (and each state's `.json` sidecar).
`python tools/emu/mkstate.py --rom ROM --states DIR` makes all five in `DIR` for any ROM, from the
ROM and the tracked input scripts alone: `sword.inp` for `bushes_cut`, then the four recipes (about
one minute per ROM). A shifted build gets the field NMI trampoline from the `shift-map.tsv` beside
it. Rebuilt for the original and the rotate build, all five states are byte-identical from one
build to the next and to the states the recorded job results were run from.

### jobcmp.py: a job list on the original and a moved ROM

The jobs that were compared on the original and on moved ROMs ([relocation.md](relocation.md#jobs-run-on-both-roms))
for code that no other comparison executed are in `tools/emu/joblists/unexecuted.jsonl` (141 jobs:
RAM addresses, values, frame numbers, event numbers and input names; the 45, 20 and 75 jobs of
relocation.md in that order, and one that casts the group spell). Their recorded results on the two moved ROMs are
`tools/emu/joblists/unexecuted_rot.tsv` (64 identical, 77 differ) and `unexecuted_pad.tsv` (119
identical, 22 differ); `unexecuted_datapad.tsv` holds those on the data-padded ROM (119 identical,
22 differ). All are in the form `summary --expect` compares (see [The selection](#the-selection-892-jobs)).
From a clean tree, with the original ROM as `baserom.sfc`:

```
python tools/build.py --build-dir build/x/rot --shift rotate             # SHA-1 ba5fd971...
python tools/build.py --build-dir build/x/pad --shift pad=16,data=16     # SHA-1 3b16c2be...
python tools/emu/mkstate.py --rom baserom.sfc --states build/x/states/base
python tools/emu/mkstate.py --rom build/x/rot/som.sfc --states build/x/states/rot
python tools/emu/mkstate.py --rom build/x/pad/som.sfc --states build/x/states/pad
python tools/emu/jobcmp.py run tools/emu/joblists/unexecuted.jsonl build/x/jobs \
       --states build/x/states --b rot=build/x/rot/som.sfc --b pad=build/x/pad/som.sfc
python tools/emu/jobcmp.py summary build/x/jobs --b rot --expect tools/emu/joblists/unexecuted_rot.tsv
python tools/emu/jobcmp.py summary build/x/jobs --b pad --expect tools/emu/joblists/unexecuted_pad.tsv
```

`--b` may be given more than once (another moved ROM, with its states made the same way in
`build/x/states/<name>`); `--ids` runs a subset; `--keep-frames` keeps the per-frame arrays of
identical jobs too. A job's `state` is looked up by file name in `DIR/<rom name>/` (`base` for
ROM A). A job with `port2` runs with a pad or a multitap in controller port 2. `--workers`
emulator processes run at once (default: the number of processors less two), each with about 200 MB;
they take one job on one ROM at a time, the longest first, so a long job is played on both moved ROMs at once. The docstring lists the output files. All 141 jobs were run this way with tracked tools and files only, from states rebuilt
with `mkstate.py`, on the original, the rotate and the pad ROM built as above: every job gave its
row of `unexecuted_rot.tsv` and of `unexecuted_pad.tsv`, channel for channel (frame counts, first
frames, `spcio` block and run length). With 22 workers and nothing stored it takes 13 minutes.

### What a job must have done

A job that is identical on two ROMs proves nothing if it never reached what it was made for. Every
job of both lists therefore has a `require` list, and `jobcmp.py` checks it on the original and on
every moved ROM, where the addresses go through that ROM's shift map and the door and event tables
are read from the ROM that runs. A job that asks for an action must also have fired it. A job that
misses any of this is recorded with `unmet` and is **FAILED** in `summary`, whatever its channels
say; it does not count as differing.

| Requirement | Met when | Jobs of `unexecuted.jsonl` | Jobs of `selection.jsonl` |
|---|---|---:|---:|
| `exec` | the instruction at the address was executed | 128 | 40 |
| `not_exec` | it was not (a job that shows a test refusing) | 8 | - |
| `door` | the field ran in the map the door record leads to | 104 | 447 |
| `map` | the field ran in the map | 7 | - |
| `event` | the event script was started | - | 422 |
| `actor` | an actor of the type was live in slots 3-15 | 34 | 122 |
| `cast` | the character had an effect with that spell running | 16 | 32 |
| `ram` | the bytes had the values at one frame end | 2 | - |
| `input2` | a button of the second controller was down in the game's own pad word | 5 | 3 |

A requirement may carry a `why`, and a job a `note` where its name says something else than what it
does; neither changes a run. `python tools/emu/jobcmp.py lint LIST` checks a list without an
emulator (unique ids, known kinds, every action has a requirement, a `door` or `event` requirement
names the action's own number, `pad2` has a `port2`). `run` applies the same check first, so a list
of your own needs a `require` for every job with an action; the message names the jobs and gives an
example.

**Which results belong together.** `OUT/manifest.json` holds the SHA-1 of every ROM and shift map,
job, input script, start state, of the emulator core and of the harness files that decide what a job
does or what is recorded: `mesen.py`, `jobs.py`, `game.py`, `explore.py`, `inputs.py`,
`wramptr.py`, the two Lua scripts, the plug-in with its `sources`, and of `jobcmp.py` only the parts that make a result. Python
files are hashed by their syntax tree without docstrings, so a comment changes nothing; `note` and
`why` do not count either. `run` resumes a folder only when all of that is the same, and otherwise
stops and names what differs (a ROM, a job, a state, a file); a worker that finds other harness
files than the manifest's stops as well. New jobs may be added to a folder. Everything else in the
tree (documents, `summary`, `lint`, messages, `mkstate.py`, `batch.py`, ...) is not hashed, so
editing it invalidates nothing. Two options avoid a needless full run: `--redo` drops the records
of jobs that are now defined otherwise and runs only those (their old coverage stays in the
code/data log), and `--adopt FILE,...` accepts named harness files whose change cannot alter a
result (a moved function, a renamed variable); that is a claim of the person who gives it, it is
kept in the manifest and `summary` prints it.

**The original is played once.** Its result of a job is kept in `build/emu/base_store/` (another place:
`SOM_BASE_STORE`), under a key made of the ROM, the job with the files it names, its start state, the
emulator core and the harness files, that is of everything in the manifest it can depend on. A later
run takes it from there and plays the moved ROMs only: with two moved ROMs a third less to play. Every
record says whether the original was `played` or `stored`. `--fresh-base` plays it all the same and
fails when any value of any frame, port read or code/data-log byte is not the stored one; `--no-store`
leaves the store alone; `jobcmp.py store --clear` empties it. `jobcmp.py diff OUT OUT2` compares the
records of two folders.

**What `summary` accepts.** It wants exactly one successful record for every wanted job on every
wanted ROM. The wanted jobs are those of `--list`, or without it those of the manifest. It names the
jobs and exits 1 when one is missing, has only an error, has two records, was not asked for, was run
from another definition, or failed. With `--expect` the ids of the expected file must be exactly
the wanted ones and the ROM must be the one its `# rom` line names. A part of a run is accepted
only when asked for (`--ids`, or `--partial` for the jobs that have a record), and the output then
says `PARTIAL`.

### The sample

Two choices of jobs are played on the rotate, the pad and the shuffle ROM (`shuffle=1`) instead of all jobs:

| | Jobs | Frames per ROM | Time | File |
|---|---:|---:|---|---|
| `make sample`, for every day | 117 | 86,602 | 320 s with 6 workers in a new build directory; about half with 12 | `tools/emu/joblists/sample.txt` |
| `make milestone` | 287 | 515,104 | about 20 minutes with 12 workers, from 783 and 829 s on two ROMs | `tools/emu/joblists/milestone.txt` |

Each command builds the three ROMs, makes the start states, plays the jobs and compares them with the recorded results
(`tools/emu/movedcheck.py`; the times include all of that). The original's results and its start states are kept from one call to the next. It prints
`SAMPLE`: it says nothing about the other jobs. `WORKERS=N` sets the number of emulators, which is the number of processors less two
without it.

**What passed is not played again.** A change of names, comments or documents leaves the moved ROMs as they were. The command always builds
them; when they and everything else the verdict depends on (shift maps, the lists with every job, input script and recorded
result, every file of `toolkit/snesdis/`, the plug-in, the profile, Python, the emulator core) are those of a run that passed, it says
`PASSED BEFORE, NOTHING PLAYED` and ends after about 10 seconds. `FORCE=1` plays all the same. The notes are in `build/emu/passed/`.

**The lists.** The jobs come from four files, each with its results on the moved ROMs beside it:

- `selection.jsonl` (892 jobs) and `unexecuted.jsonl` (141 jobs): below and above.
- `extra.jsonl` (6 jobs): places no job of those two reached. `power_attract`, `power_name` and `power_sword` begin at power-on, which none did;
  `reset_load` makes the soft reset and loads a saved game; `status_body` opens the status screen and the detail of the sword, which reads the
  names of the weapon types; `evilgate_streaks` shows the 1 in 64 variant of Evil Gate in 1,200 frames (the random state is zeroed once) where
  `rare2_evilgate` needs 13,500. Five are identical on every moved ROM. `power_sword` differs on the rotate ROM in `ppu` in the 2,743 frames from
  1,896 (VRAM `$CD00-$CDFF` and `$CF00-$CFFF`, picture identical): slot 6 streamed from `00:CB00`, code, in the opening
  ([original-bugs.md](original-bugs.md)); and in 17 sound snapshots.
- `cut.jsonl` (318 jobs): the first part of a job of the other lists, named `ID_cFRAMES`. Its results are from runs of their own (rotate, pad and shuffle ROM), and
  each is what the whole job's result says about those frames. The whole job stays in its list.

#### How the jobs were chosen: faults put back

A list that runs much code need not notice a wrong pointer in it. So the lists were chosen by what they catch.
`tools/emu/joblists/faults.tsv` holds 75 relocation faults:

- 18 **known** ones: the gaps of [relocation.md](relocation.md) that had passed the static check of their time, each
  put back alone on the current tree. The shifted builds still accept the 17 that a change of `db/`
  brings back (`held_frame` would need one in a codec, so it is only patched into the ROM); `make check` notices four: `tile_anim_moved` (`unreadfill.py --check`), and
  `unit_split`, `ring_window_texts` and `ring_frame_tiles` (a lint warning, a label nothing refers to);
- 57 **made-up** ones of the same kinds (an address left at its old value in a register, a table, a long operand or a script; a wrong bank; a
  number taken for an address), picked at random (seed 20261221) and spread over the subsystems: 29 to choose the jobs by and 28 to measure with, which
  were not looked at when choosing.

A job **catches** a fault when it does not give its recorded result on the ROM with that fault. A job that never reads the bytes of
a fault cannot catch it, so only the others are played. How often a job that reads them does catch it: in 414 of 463 runs.
Most are seen at once: 85 % within 30 frames of the first read. That is why a job can be cut soon after it has read
something new, and why the rest of each list was filled with the starts of jobs that read the most address fields nothing before them reads.

| Caught by | known (18) | made up, to choose by (29) | made up, to measure with (28) |
|---|---:|---:|---:|
| the sample | 18 | 22 | 17 |
| the milestone list | 18 | 22 | 22 |
| any job of the four lists | 18 | 22 | 23 |
| no job | 0 | 7 | 5 |
| for comparison: the 40 jobs chosen before by features and code, 158,900 frames | 9 | 17 | 12 |

Four of the known ones, `world_dma_params`, `world_palette_tail`, `jabber_rest_offsets` and `attack_choice_kind_13`, exist on the shuffled ROM only; `fly_auto_1F04_c1150`,
`bosses2_t5C_m08F_f1_s1_c570` and `bosses3b_t69_m145_f0_s3_c1230` are in the sample for them. The made-up ones were made for the rotate and the pad ROM and not
measured on the shuffled one. The last row is from before the four.

The last column is the honest one: of the 23 faults that any job catches and that played no part in the choice, the sample catches 17
and the milestone list 22. The sample misses `rot_imm_fx_DCF994`, `rot_word_data_C8418C`, `pad_code_fx_C136CE`, `pad_imm_field_C2CED1`,
`pad_table_data_D0322A` and `pad_word_data_D20606`; the milestone list misses `rot_word_data_C8418C` (read by one job of all, the flight
`flight2_spotD06`).

**What no job can show.** Ten of the twelve faults in the last row lie in bytes that no job reads; one of them is an interrupt vector
the hardware never uses (C0:FFEC). Two are read without effect (C2:D8E6, C7:FA7C). In all, the address fields that change in a moved ROM and that a person or a rule had to
find are 21,680; the sample reads 6,993 of them, the milestone list 11,095, all jobs 12,710 (`faults.py fields`). The
other 8,970 rest on the static check alone. No layout moves anything into another bank, so a wrong bank byte cannot show in any of these ROMs;
the made-up bank faults are words taken for an address in the wrong bank. The counts are those of the rotate and the pad ROM. The data-padded ROM is not played by either command
(`selection`, `unexecuted` and `extra` have results for it).

The commands (`build/x/rot`, `build/x/pad` and `build/x/states` as for the 141 jobs above):

```
python tools/emu/faults.py build tools/emu/joblists/faults.tsv build/x/f --rom rot=build/x/rot --rom pad=build/x/pad --rom shuffle=build/x/shuffle \
       --shift rot=rotate --shift pad=pad=16,data=16 --shift shuffle=shuffle=1    # 75 ROMs with their start states: a quarter of an hour
python tools/emu/faults.py record tools/emu/joblists/{extra,selection,unexecuted,cut}.jsonl --states build/x/states      # what each job reads: 36 minutes
python tools/emu/faults.py play tools/emu/joblists/faults.tsv tools/emu/joblists/sample.txt \
       --dir build/x/play --roms build/x/f --states build/x/states --first # one catch for each fault
python tools/emu/faults.py table tools/emu/joblists/faults.tsv tools/emu/joblists/sample.txt --dir build/x/play
```

To choose anew, `play` is run with the three whole lists (`--max 15`: the 15 shortest jobs that read a fault), then `faults.py choose ... --frames 100000` for the sample
and `--frames 550000 --code 0.02` for the milestone; the toolkit's docs/emulator.md ("Faults put back") describes it. A new gap that is found and closed
belongs in `faults.tsv`, with a job that catches it in the sample.

`rotate=256` was measured with the same faults: it catches fewer ([relocation.md](relocation.md#rotation-by-whole-pages)), so it is not
part of the two commands, and neither is `shuffle=1,keep=256` ([relocation.md](relocation.md#another-order-shuffle); rows of the sample in `*_k256.tsv`). Its rows are in `cut_r256.tsv`, `selection_r256.tsv` and `unexecuted_r256.tsv`, for the jobs of the sample and the milestone list only:
`python tools/emu/movedcheck.py build/x --layout r256=rotate=256 --list tools/emu/joblists/milestone.txt`.

The rows of the three standard layouts were recorded on ROMs that still had the original's checksum in the header; the `# rom` lines name today's ROMs, which differ
in those four bytes only. The rows of the sample and of the milestone list were played again on today's rotated and padded ROM, the others were not (relocation.md, "The checksum in the header").

If the rebuilt moved ROM is not the one the results were recorded on (its SHA-1 is in the `# rom` line),
`movedcheck.py` says so: a row that changed then needs a look, and is not always a fault.

### The selection: 892 jobs

The main job comparison of [relocation.md](relocation.md#jobs-run-on-both-roms) ("The whole job
list on the final ROMs") is `tools/emu/joblists/selection.jsonl`: 892 jobs, 1,886,600 frames per
ROM. Its fields, all of them numbers or names:

| Field | Jobs | What it holds |
|---|---|---|
| `id` | 892 | the job's name: the batch it was written for, the target (door, event, boss type and map, spell level and map, landing seed) and the seed number |
| `state` | 892 | the start state, by file name: `bushes_cut` 277, `party3w` 445, `partyF` 169, `party3w_saved` 1 ([States used](#states-used)); the directory part is not used by `jobcmp.py` |
| `pokes` | 892 | WRAM writes before the first frame, `[address, hex bytes]`: event flags `7E:CF00+n` (boss and monster jobs: the flag of the map entity that places the monster), magicExp `7E:E3D8`/`7E:E5D8` = `$FF` (level 8 casts really at level 8), magic levels `7E:E3C4`/`7E:E5C4` (spell jobs at levels 4 and 8). Longest value: 8 bytes |
| `action` | 892 | `warp` 447 (door record), `event` 422 (event script), `trigger` 9 (spot triggers `$D00+`: the flight to a place on the world map), `script` 1 (event VM bytes `1F0600`, the save screen), `null` 13 (play only) |
| `frames`, `seed` | 892 | frames to run after the state is loaded; the seed of the random input |
| `profile` | 892 | `blind` 701, `fight` 122, `cast` 25, `magic` 14, `drum` 12, `fly` 9, `cast2` 5, `items` 2, `weapons` 1, `none` 1 (`tools/game/play.py`, `play2.py`) |
| `profile_opt` | 167 | profile options: `fight_cast` (share of casts in `fight`), `entry` and `land` (`drum`: item-ring entry, share of long B holds), `rounds` and `combos` (`cast2`: rounds, and character / spirit / spell triples), `per` (`weapons`: frames per weapon) |
| `input_after` | 887 | frames after the action fired before the random input starts |
| `set` | 892 | `legit` 723, `forced` 169: the coverage set ([Coverage sets](#coverage-sets-legit-and-forced)) |
| `repoke` | 130 | WRAM writes every frame after the action: hp 999 of the three characters, MP 99 of the two casters |
| `monster_hp` | 98 | `[frame, percent]`: the hp of every live monster cut to that share at that frame (boss jobs) |
| `pad2`, `port2` | 3 | random input on a second pad, and `"pad"`: the second controller plugged into port 2 for it |
| `inputs` | 1 | `tools/emu/inputs/save_slot1.inp`, played first (the save over a used slot) |
| `require` | 892 | what the run must have done ([below](#what-a-job-must-have-done)), taken from the action and the batch: the map of the door record reached (447), the event script started (422), an actor of the boss type or of a monster type present (122), a spell cast (32), code executed (40), the second pad's buttons seen by the game (3) |

By set (the first part of the id): events 420 (`events1`), doors 276 (`doors1`, `t1`), boss fights
98 (`bosses2`, `bosses2r`, `bosses3`, `bosses3b`), spells 43 (`spells1`, `spells2`, `spells3`,
`spells3b`, `rare2`), landings and flights 21 (`flight2`, `flight3`), monsters 24 (`monsters2`),
weapons and items 3 (`weapons2`), other 7 (`misc1`: the staff roll, three jobs with `pad2`;
`misc2`: the save over a used slot, a naming screen; `mtest`).

**Where the list comes from.** Every job is a line of a batch list written by `mkjobs.py` or
`mkcover2.py`, copied unchanged but for these things: `state` is written as `build/emu/states/<name>.mss`
for all jobs, `require` is added, and so is `port2` in the three jobs with `pad2`. Three more were
changed because they did not do what they were made for ([relocation.md](relocation.md#what-the-jobs-did-checked)):
`rare2_lumina` and `spells2_door_08E` have another seed, `flight3_land_s4` runs 7,000 frames. (Those generators still write the same lines: `mkjobs.py doors doors1 --state
.../bushes_cut.mss --frames 1200`, `mkcover2.py bosses bosses2 --seeds 2`, `mkcover2.py monsters
monsters2 --frames 4000 --seeds 2` and `mkcover2.py weapons weapons2` give their batch lists line
for line.) The 892 were then picked from the batch runs in groups (the jobs whose traced coverage
`batch.py` wrote as one chunk): each time the group that adds the most code bytes, beyond the
recorded inputs and the groups already picked, per frame of run time, until no group adds any.
That step needs the traced coverage of every batch run, which is not part of the repository, so
the list is kept as data: a reader checks it by reading it, not by regenerating it.

**Running it.** From a clean tree, with the original ROM as `baserom.sfc` (the ROMs and states
as for the 141 jobs above):

```
python tools/build.py --build-dir build/x/rot --shift rotate             # SHA-1 ba5fd971...
python tools/build.py --build-dir build/x/pad --shift pad=16,data=16     # SHA-1 3b16c2be...
python tools/emu/mkstate.py --rom baserom.sfc --states build/x/states/base
python tools/emu/mkstate.py --rom build/x/rot/som.sfc --states build/x/states/rot
python tools/emu/mkstate.py --rom build/x/pad/som.sfc --states build/x/states/pad
python tools/emu/jobcmp.py run tools/emu/joblists/selection.jsonl build/x/sel \
       --states build/x/states --b rot=build/x/rot/som.sfc --b pad=build/x/pad/som.sfc
python tools/emu/jobcmp.py summary build/x/sel --list tools/emu/joblists/selection.jsonl \
       --b rot --expect tools/emu/joblists/selection_rot.tsv
python tools/emu/jobcmp.py summary build/x/sel --list tools/emu/joblists/selection.jsonl \
       --b pad --expect tools/emu/joblists/selection_pad.tsv
```

With one ROM B, leave out its `--b` (and `--b` on `summary`); with two, `summary --expect` needs
`--b NAME` and refuses to run without it. `summary` ends with `rot: 655 identical, 237 differ`
(`pad: 779 identical, 113 differ`) and, with `--expect`, the number of jobs whose result is not the
recorded one (exit status 1 if there is any). `tools/emu/joblists/selection_rot.tsv` and
`selection_pad.tsv` hold the recorded result of every job on the rotate and the pad ROM
(`selection_datapad.tsv` on the data-pad ROM: 760 identical, 132 differ), in the form `summary` compares: per
channel `=` or the number of differing frames and the first one (`spcio`: the first differing block
of 1,024 port reads and its frame), and the run length (`A/B` for the three jobs whose runs end at
the original's own crash in different frames on the two ROMs). Which kind of difference each of
the 237 shows, and how each kind was checked, is the table under "The whole job list on the final
ROMs" in [relocation.md](relocation.md#jobs-run-on-both-roms) and the kinds of
[Differences that are not gaps](relocation.md#differences-that-are-not-gaps). `--ids @FILE` runs a
subset (one id per line); the run resumes where it stopped.

**Time.** The list is 1,886,600 frames per ROM. With 22 workers (12 cores, 24 threads) `jobcmp.py` plays
2,100 to 2,350 frames per second in all, so two moved ROMs take about half an hour once the original's results are
stored. The longest jobs are `rare2_evilgate` (42,000 frames
per ROM) and the staff roll (30,000).

**Crashed workers.** If a worker's process dies, `run` recovers by itself: a worker
whose process ends with a non-zero status is started again, up to `--respawns` times (default 10), and
the job it had taken goes back to the others, so no job is lost or run twice. Workers enable Python's
`faulthandler`, so the Python stack of a crash is in the worker's `log_<i>.txt`. A worker that
gives up is named with its exit status, `run` lists the jobs without a result and exits 1; the
same command runs the rest. A job that raises a Python error is recorded as `{"id", "error"}`: it
counts as not done, `summary` prints it as `ERROR` and exits 1, and the next `run` with the same
arguments retries it (a later result replaces the error).

One cause of such deaths is known and removed. The core died at random with an access violation
(exit status `0xC0000005`), 7 times in one run of the whole list on three ROMs. When the core
stops at the end of a run, its emulation thread first marks the emulator as stopped, then sends
the `CodeBreak` notification, and then walks the list of loaded Lua scripts, without a lock, to
hand each one its `codeBreak` event. `RemoveScript` and `LoadScript` only wait for the stopped
mark and change that list from the calling thread. `run()` returned at the mark, so
`remove_script()` could take a script away during the walk. The fault is on the emulation thread;
the Python stack in the log only shows what the main thread was doing by then (`remove_script`,
or a later call such as `load`). `mesen.py` now keeps the emulation thread inside its own
`CodeBreak` callback for as long as the emulator is stopped (`Mesen._hold`) and lets it go on only
when `run()` resumes or the ROM is unloaded, so it cannot be in the walk while Python changes the
list. Any delay in the walk shows the fault: with a script whose `codeBreak` handler takes 5 ms,
a process without that change dies within the first few script removals, and `selftest.py` check
13 (`reload`) removes 60 such scripts. The code/data-log calls and the choice of ROM have nothing
to do with it.

All 892 jobs were run this way from a fresh clone of the repository, with tracked tools and
files only and states rebuilt with `mkstate.py`, on the original, the rotate and the pad ROM: all
892 gave their row of `selection_rot.tsv`, and the pad ROM gave 779 identical and 113 differing,
the rows of `selection_pad.tsv` (every job as on the padded ROM before the last relocation gap
was closed, except the job that showed that gap, now identical).

**The coverage the padded builds use.** Each worker ORs the original ROM's code/data log over
its jobs into `OUT/cdl_base_<i>.bin`; `python tools/emu/jobcmp.py cdl OUT FILE` ORs those
into one file. For the whole selection that log gives exactly the fill-run decisions tracked in
`db/unread_fill.txt` (`python tools/dis/unreadfill.py --check --cdl FILE`; relocation.md, "How to
run the proof").

### batch.py

```
python tools/emu/mkjobs.py doors doors1 --state build/emu/runs/sword/states/bushes_cut.mss --frames 1200
python tools/emu/batch.py run doors1 --workers 3 --flush-every 15
python tools/emu/batch.py status doors1
```

Each worker process owns one emulator and one trace reducer. Every `--flush-every` jobs it
ends the reducer and writes the trace of those jobs as one chunk
(`build/emu/coverage/NAME_kGGG_cNNN.cov.tsv`, `.romread.tsv`, `.cdl`; `GGG` = worker
generation, a restarted worker gets a new one), and the driver merges the chunk at once into
`merged.cov.tsv` or `merged_forced.cov.tsv` by its set. The merged files are written under
new names in `build/emu/coverage/tmp/` and renamed into place (retrying while a reader has
them open), so they are complete at every moment. A worker that dies, or whose job runs over
`--job-timeout`, is ended (with its trace reducer) and replaced; its unflushed jobs go back in
the queue, the job it was running counts an attempt, and a job that kills two workers goes
to `failed.txt`. `done.txt` lists the jobs whose coverage has been merged: running the same
command again resumes; `build/emu/batch/NAME/STOP` ends a batch cleanly.

## Coverage and register ground truth

### How it is recorded

The core's trace logger writes one fixed-width row per executed main-CPU instruction,
with the state before the instruction runs:

```
[ByteCode,11] [P,2h] [SP,4h] [D,4h] [DB,2h][EffectiveAddress,10][Align,45]
-> PC6, instruction bytes, P, S, D, DB, effective address (46 bytes per row)
```

10,000-13,000 rows per frame. The "file" it writes to is a Windows named pipe
(`toolkit/snesdis/emu/tracer.py`): a worker process reads the stream, cuts it into blocks of one
million rows, reduces each block with numpy (`toolkit/snesdis/emu/traceagg.py`, about 3.6 million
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
`merged.cov.tsv` / `.romread.tsv` / `.cdl` (files with `# set forced`: into
`merged_forced.*`, see [Coverage sets](#coverage-sets-legit-and-forced)). Runs of other ROMs
(other tools trace rebuilt ROMs with `run.py --trace` and those land in the same folder) are
recognised by the ROM SHA-1 in the header, listed and left out. `coverage.py sync` adds the
per-run files a merged file does not list yet (its `# merged from:` header). All merged files
are written under temporary names and renamed into place. Per-flag-state counts are not
kept in the text form: `count` is per address.

`python tools/emu/coverage.py report [--findings FILE --reach FRAGMENT]` (`dbreport.py`)
compares both sets with the **current database code map** (`db/modules/*/code.txt` read
through `toolkit/snesdis/db.py`: ranges, tiers, M/X; instruction starts are decoded from each
range's entry state, following `REP`/`SEP`) and writes to `build/emu/coverage/`:
`dbreport.txt` (per module: static bytes by tier, executed in the legit set and in legit +
forced, executed bytes that are not code, and summaries), `dbfindings.tsv` (`kind  address
set  detail`; kinds `confirm` = tier 2/3 range with executed bytes, `notcode`, `misaligned`,
`flags`, `dataread` = database code read as data and never executed, `ijmp`, `rjmp`) and
`entries.tsv` (M/X, D, DB at every executed routine entry: call targets, indirect-jump
targets, database routine labels). With `--findings FILE` it also writes a findings document
in markdown (per module and per finding; `build/emu/coverage/findings.md` is a good place);
`--reach` inserts the batch summary that `reach.py` writes.

### Numbers

**Current** (`python tools/emu/coverage.py report`, merged files of 2026-12-20, against the
current code map). Legit set (`merged.cov.tsv`): 76,335 executed addresses, 39,455 million
trace rows; forced set (`merged_forced.cov.tsv`): 66,103 addresses, 25,931 million rows. Of the
190,897 database code bytes, **142,505 executed in the legit set (74.7%), 169,300 in legit +
forced (88.7%)**; 21,597 bytes (11.3%) never executed. Tier 2: 6,177 of 13,586 bytes executed in
the legit set, 10,758 with forced; tier 3: 2,394 of 6,611 (5,003). Findings:

- **Code-map errors: none.** 79,417 instruction starts executed; none is on a byte the
  database does not mark as code, none starts inside a database instruction.
- **Tier 2/3 code never executed: 103 ranges, 2,923 bytes** (`python tools/emu/unexec.py
  --ranges`), none of it data-like: code already named `Unused_*` and padding, far-entry stubs
  with no caller and the routines behind them, Fx, AI and set-up helpers with no static
  reference, and routines reached from object records and state tables whose trigger did not
  happen in the runs (Mech Rider's shot, Dark Lich being hit, Tropicallo's blink, the Mana
  Beast's buff check).
- **M/X:** 1,818 instructions ran with a flag state the database does not give them; for
  none of them does the instruction length depend on that flag.
- **Crashes:** three forced boss runs (Mech Rider in map `0ED`, type `$66` in map `077`) ran
  away after a level 8 cast of spell `$18` on the boss: an original defect of
  `SetupObj_RotateColorRange` ([original-bugs.md](original-bugs.md)), reachable in normal play.
  Two of the three were reproduced; their chunks are left out of the merge.

The job sets (`build/emu/batch/NAME/`; what each reached: `reach.py`):

| Batch | Set | Jobs | Results | What |
|---|---|---|---|---|
| `doors1` | legit | 1,024 | 1,024 | warp to every door record from `bushes_cut`, 1,200 frames of `explore` play; 394 maps |
| `events1` | legit | 1,428 | 1,416 | every non-trivial event id from `bushes_cut` (12 not run) |
| `misc1` | legit | 8 | 8 | staff roll (event `$4FD`, 30,000 frames), second controller (x4, `--port2`), save screen, load of slot 0/1 through the real load screen |
| `spells1`, `spells2` | forced | 384 | 116 | `partyF` (poked party, spells, MP) warped to maps, `cast` profile |
| `t1`, `mtest` | legit, forced | 5 | 5 | tests |
| `spells3`, `rare2` | forced | 11 | 11 | `cast2` through the ring menu at magic level 8 with magicExp `$FF` (the only level whose effect blocks run the Fx engine); 100 Evil Gates for the 1-in-64 Streaks variant |
| `bosses2`, `bosses2r`, `bosses3`, `bosses3b` | forced | 155 | 155 | every boss type `$57-$7F` in its map, entity flag poked into range, party kept alive, `fight`, monster hp cut in steps (3 crashed runs left out) |
| `monsters2` | forced | 50 | 50 | 25 maps placing every monster type, `fight` |
| `weapons2` | forced | 6 | 6 | every weapon-ring entry equipped, charged attacks; item ring |
| `flight2`, `flight3` | legit | 34 | 34 | Flammie Drum from `party3w`, free flight, globe / flat map, landing; spot-2 auto flights |
| `misc2` | legit | 6 | 6 | save over an occupied slot, naming screens, game over |

Still not reached: monster AI opcode handlers that no script uses (42% of the `ai` module's
code bytes never ran), spells cast on all targets (`Spell_SetupSpreadMissiles`, `Spell_SteerMissilesStep`,
`Spell_RotateMissiles`) and spell levels other than 4, 7 and 8, several boss attacks that
need conditions the `fight` profile did not create (the Mana Beast's death sequence, Mech
Rider's shot, Wall Face's push, Doom's Wall's shot, the pull and drop projectiles,
Aegagropilon's swallow, Mantis's homing shot), `WorldMap_ProjectPoint` and
`WorldMap_OrbitStep`, the ending beyond the staff roll, and some menu paths
(treasure traps, shop refusals, name-entry deletes).

### Tools and job fields for forced and directed runs

- `mkcover2.py bosses|spells|monsters|weapons|flight|list-bosses NAME` writes these job
  lists (door records and map entities are read at generation time; see its docstring).
- `tools/game/play2.py`: profiles `cast2` (ring menu caster that polls `ringRunning` / `ringAnimState`
  / `ringModeFlags` every frame; `profile_opt` `chars`, `spirits`, `spells`, `combos`,
  `rounds`), `fight` (walk to the nearest live monster actor, attack, charge to a gauge level,
  occasional casts), `weapons`, `items`, `fly` (`land` = share of long B holds), `drum`
  (item-ring entry `entry`, then `fly`), and for the jobs of `joblists/unexecuted.jsonl`: `menu`
  (random buttons held 6-10 frames, 10-40 frames apart, for menus that poll the pad every few
  frames), `idle` (no input, usable as a phase of `seq`), `chest` (`fight`, but first walk to the
  nearest chest actor and press A facing it), `castall` (as `cast2`, with the target "all" when
  the spell offers it, then `fight`), `seq` (other profiles one after another, each for a number
  of frames) and `press` (a fixed list of presses, repeated). `tools/game/emu.py` registers them.
- `hooks` (`jobs.py` `parse_hooks`): each hook runs from frame `at` to `until` after the action
  (every `every`-th frame), when all its `if` tests (`[addr, mask, value]` on live bytes) hold,
  and ends for good when its `stop` tests hold or after one run with `once`. It writes bytes
  (`write`), or sets a word to another word plus a constant under a mask (`copy`) or a byte to
  another byte plus a constant (`copy8`). Hooks run after the other writes of the frame and
  before its input is set. The jobs use them to keep the roaming fortress near Flammie, to open a
  chest through the game's chest event when one is present, to place the leader next to a
  map trigger once the door transition has ended, to hold a boss's think timer and place the
  party around it, to hold monster, spell and random-generator state, and to hold the mode bytes
  of tile animation records.
- `port2` (`"pad"`, `"multitap"`): `mesen.Mesen(port2=...)` plugs a second SNES pad, or a
  multitap with four pads, into controller port 2 (`batch.py --port2` = `"pad"`).
- Job fields (`jobs.py`): `repoke` (WRAM writes every frame after the action fired),
  `late_pokes` (`[frame, addr, hex]`, once), `monster_hp` (`[frame, percent]`: hp of every live
  monster actor in slots 3-15 set to that share of hpMax). A job whose program counter is in
  `$00:FF00-FFFF` at a frame end stops and its result gets `"crash"`; leave its coverage chunk
  out of the merge.
- `SOM_COV_MERGED_DIR=DIR` makes `coverage.py`, `batch.py` and `dbreport.py` read and write
  the merged sets in `DIR` (per-run files stay in `build/emu/coverage/`): new runs can be
  merged beside the published files and replace them once at the end. `batch.py` allows up to
  6 workers.
- `probe.py JOB` runs one job untraced and lists which routines ran (from the emulator's
  code/data log; note it marks operand bytes as code too); `unexec.py` lists database
  routines by never-executed bytes, `--ranges` the tier-2/3 ranges never executed.

The tables below are the first runs (recorded play and exploration only), measured against
the old survey pickle; kept for the record.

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

Static code bytes (of the first survey's tracer) executed, per bank:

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
       [--channels video,apu,spc,wram_safe] [--strict] [--list]
       [--wram-exclude SPEC|FILE] [--learn FILE] [--sram FILE.srm] [--name NAME] [--keep] [--sequential]
```

Runs both ROMs with the same pad log and reports, per channel, the first frame that
differs. Exit status 0 = equal in the chosen channels, 1 = different, 2 = error. `--sram`
gives both runs the same battery file (each run works on its own copy). `--list` also
prints, per channel, how many frames differ and which (as ranges).

| Channel | What is hashed every frame |
|---|---|
| `video` | every pixel of the finished frame |
| `apu` | running hash of every CPU write to `$2140-$2143` (port, value, order) and the write count |
| `spc` | the sound CPU's 64 KB of RAM and the DSP registers |
| `wram` | all 128 KB of work RAM |
| `wram_safe` | work RAM without the ranges in `tools/emu/wram_exclude.txt` |
| `ppu` (on request) | video RAM (64 KB), palette RAM and sprite RAM at the end of the frame |
| `spcio` (on request) | not per frame: every value the sound CPU reads from its ports `$F4-$F7`, in order, in blocks of 1,024 reads |

Default channels: `video,apu,spc,wram_safe`. `--strict` adds `wram`. `ppu` and `spcio`
are only run when named in `--channels`.

**What the two extra channels are for.** A ROM whose code has moved runs a few CPU cycles
differently (a branch or an indexed read that now crosses a page, an interrupt that lands
on a longer instruction). The game hides that by waiting for the next frame, but two of
the default channels look at something that is cut at the frame boundary:

- `spc` is a snapshot of the sound CPU's memory at the end of the frame. The sound
  program reads a command a few cycles earlier or later, so its counters and the DSP
  registers are a step ahead or behind at the snapshot in single frames, and equal again
  afterwards. `spcio` takes the frame out of it: the sound CPU's only inputs are its four
  ports, so if the sequence of values it reads is the same, it computed the same thing.
  A real difference in what the game sends shows in `apu` and in `spcio`; a snapshot
  difference shows in `spc` alone. `spcio` does differ when a command arrives on the other
  side of one of the sound program's port reads, which changes what that read returns; that
  is still timing, but timing the sound program can see, and it needs a look.
- `video` is the rendered picture, so it shows a register written a few dots earlier or
  later in a line. `ppu` is the memory the picture is drawn from. A frame that differs
  in `video` but not in `ppu` differs only in when something was written during the
  frame. `ppu` is also *more* sensitive than `video` in one way: it sees tiles and
  colours that were loaded differently but are not on screen. It is still a snapshot, so
  an upload that the frame boundary cuts at a different point shows as a single frame.

Neither replaces a default channel: `ppu` cannot see a mid-frame register write that is
wrong, and `spcio` does not look at the main CPU's side at all.

**A ROM whose code has moved** differs in `wram` and must not differ in anything else:
return addresses on the stack and stored code pointers change. `tools/emu/wram_exclude.txt`
lists the bytes left out of `wram_safe`. The first entry is one page, `$7E:0100-01FF`: the CPU
stack of the field engine (S stays in `$01B6-$01FF`) and the NMI/IRQ trampolines at
`$0100-$0107`; `--learn FILE` (a checksum per WRAM page per frame for both ROMs, every page that
ever differed) found exactly this page for a test ROM with eight pairs of routines swapped. A shifted build
(docs/relocation.md) moves data as well, and its ROM addresses sit in many more cells: the rest
of the list is every byte that `tools/emu/wramptr.py classify` explained on the rotate and pad
builds with `play_sword.inp`, `attract.inp`, `play_blind.inp` and the menu inputs (`--explained-out`):
relocated operands of the boot program's RAM copy, pointer cells (event script and text
pointers, the fields of the actor records and palette animation entries that hold ROM
addresses), and bytes of the title program's task stacks. The fields of a record array are
listed for every record. With that list `wram_safe` of `play_sword.inp` differs on the rotate
build only in 7 timing frames (1,872, 1,875, 1,890, 2,919, 2,927, 2,930-2,931, direct-page
scratch and one map row word, docs/relocation.md "Timing differences") and in the 85 frames of
the window editor's stray read (7E:A1AE-A1B3, 25,044-25,138), and on the pad build only in
those 85. `wram_safe` only leaves those cells out of the hash; whether each holds the moved
address is checked by `wramptr.py classify`. If a build or input reaches other cells, run
`classify --explained-out` on it and add what it explains.

Test ROM makers (fixtures under `build/emu/roms/`, never committed):

- `mkpatch.py baserom.sfc OUT ADDR=HEX...` pokes bytes.
- `python tools/build.py --shift rotate` and the other shifted builds (docs/relocation.md): the same
  program at other addresses.

### Proof

All on `tools/emu/inputs/play_sword.inp`, 25,592 frames from power-on (title, new game,
the walk to the sword, the sword scene, cutting the bushes, then 12,000 frames of seeded
blind play). Each comparison ran two emulators at once and took 162-169 seconds.

| Pair | Result | Exit |
|---|---|---|
| `baserom.sfc` against itself, `--strict` | video, apu, spc, wram, wram_safe identical for 25,592 frames | 0 |
| `baserom.sfc` against `poke_c1befc.sfc` (one byte: `C1:BEFC` `0F` -> `0E`, the operand of the `LDA #$0F` at `C1:BEFA` in the map collision test, which runs as `$01:BEFA`) | first difference: wram_safe frame 7,815, video 7,816, spc 7,818, apu 7,991 | 1 |
| `baserom.sfc` against a test ROM (8 pairs of adjacent routines swapped and their callers re-pointed: 579 bytes of code at new addresses, 586 ROM bytes differ), `--strict` | video, apu, spc and wram_safe identical for 25,592 frames; full `wram` differs from frame 1,092 (return addresses on the stack). With the default channels the verdict is "no difference", exit 0 | 1 (because of `--strict`) |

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

Machine: 12 cores / 24 threads; other builds were running at the same time. The
console itself runs at 60.1 frames per second.

| Configuration | Speed |
|---|---|
| core with debugger, nothing recorded (first 600 frames) | 398 fps |
| the per-frame Lua helper alone: off / video hash / video hash + APU write log | 364 / 268 / 240 fps |
| `run.py` default: all five hashes every frame (`sword.inp`, 13,592 frames) | 215 fps |
| `run.py --trace` (`newgame.inp`; `sword.inp` with three other emulators running) | 100 fps; 82 fps |
| `compare.py`, two emulators at once | 150-245 fps each; `play_sword.inp` (25,592 frames) in 162-169 s |
| `jobcmp.py`, 47 jobs of `unexecuted.jsonl` on three ROMs, 608,780 frames, 14 workers | 1,943 fps in total (313 s); at commit 3609ce3 1,338 fps (455 s), with the same records |
| `jobcmp.py`, all 141 jobs of `unexecuted.jsonl` on three ROMs, 1,847,480 frames, 22 workers | 2,355 fps in total (784 s) |
| `make sample` (114 jobs, 167,304 frames on two moved ROMs, 12 workers, the original stored) | 131 s; 178 s while other work ran on the machine: 13 s for the ROMs, then the jobs, with the start states of the moved ROMs made beside them; the first time in a new build directory 45 s more; 10 s when nothing changed |
| `make sample` (117 jobs on three moved ROMs, 259,806 frames, 6 workers, new build directory) | 320 s, of them 60 s for the ROMs and the start states of the original |
| `make milestone` (286 jobs, 1,027,832 frames on two moved ROMs, 12 workers) | 783 s; 829 s with the start states made anew |
| `goexplore.py`, 3 traced workers, including savestate loads | 210-240 fps in total |
| trace reduction (numpy) | 3.6 million rows per second; a frame is 10,000-13,000 rows |
| `flood.py` | 30 moves per second (`--step 6`), 50 (`--step 2`) |
| `selftest.py` | 5 minutes |
| `setup.py` (archive already downloaded) | 1.3 s |

What a job run gains its speed from: Windows slows a busy process without a window after a few seconds (322 to 217 fps
for one emulator), and `mesen.py` turns that off for its own process; the longest jobs come first and a worker takes the
next one when it is free; the original's results are stored.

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
| two ROMs loaded one after the other in one process, each run from its own savestate for 40 frames, 40 times, the savestate file rewritten before every load (so that opening it is slow) | all 40 runs of each ROM identical to each other in every column; no helper line count off |

The last row is the check for a fault that was in `mesen.py` before: on every `load()`
after the first in a process, the new ROM was running from power-on while the Lua helper
and the savestate were being loaded (see "A second `load()`" under
[The emulator and how it is hosted](#the-emulator-and-how-it-is-hosted)). Measured on the
old code: the cycle counter was at about 300,000 twenty milliseconds after such a load,
and with a freshly written savestate file 66 of 80 runs had completed a black power-on
frame before the state went in. The Lua helper logged that frame, so its video and
APU-write hashes were one line late for the whole run, while the SPC and WRAM hashes,
which Python takes itself, were on the right lines. Compared with a good run this looks
like differences in most frames that repeat with the period of whatever animates on
screen, with equal memory wherever one looks. With the savestate file in the file cache
the window was missed in 480 of 480 runs, which is why it showed only now and then. A run
that starts from power-on in a fresh process (`run.py`, `compare.py`) never had it.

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
- **Coverage is what play reached.** See [Numbers](#numbers) for how far that is and what is
  still missing. The spell effects of the `fx` module were reached only from poked states (13%
  of the module's code ran in the legit set, 90% with the forced runs). Door target maps never
  reached: `032`, `0D2`, `1AD`; 341 events still running at the end of their frames (list in
  `build/emu/coverage/reach.md`, written by `reach.py`).
- **`compare.py` always starts at power-on** (no `--load-state`), so a comparison costs the
  full script length; 25,592 frames take 162-169 seconds.
- **The `wram_safe` exclusion list is learned** from the rotate and pad builds and the inputs
  named under compare.py; another build or input can reach pointer cells it does not list
  (`wramptr.py classify --explained-out` finds them). `--learn` works on whole 256-byte pages.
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
