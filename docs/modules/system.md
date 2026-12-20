# Module `system`

Reset, interrupt vectors and header, joypad and multitap, screen fades and restore, the far-call tables of banks C0 and C1, the LZ decompressor.

Files (ranges and contents: `docs/layout.md`):

- `src/system/far_calls_c0.s` (`C0:0000-C0:00A5`): JSL entry stubs and jump table of bank C0 (dialogue, menus, combat, ring menu, shops)
- `src/system/reset.s` (`C0:8000-C0:8038`): reset vector entry, start of the game from the file select
- `src/system/screen.s` (`C0:8B05-C0:8C78`): brightness fades, mosaic and flash effects
- `src/system/joypad.s` (`C0:939F-C0:9550`): pad reading, button configuration and remapping
- `src/system/header.s` (`C0:FFB0-C1:0000`): cartridge header and interrupt vectors (fixed at C0:FFB0)
- `src/system/far_calls_c1.s` (`C1:0000-C1:0100`): JSL entry stubs of bank C1 (boot hand-over, LZ, AI, Fx)
- `src/system/lz.s` (`C1:4C06-C1:4D80`): LZ decompressor, reset hand-over to the boot program and its loader
- `src/system/screen_restore.s` (`C1:FF3A-C2:0000`): restoring the screen after a menu, reloading the screen state
- `src/system/multitap.s` (`CF:FE00-D0:0000`): multitap detection and reading, with its signature strings

## What it does

1. **Bank C0 public stub tables** at `C0:0000-0077` (JSL entry points) and `C0:0080-00A4`
   (JMPs to the bodies). Entries `C0:0012-0072` lead through the stub tables of
   `combat` (`C0:3800`) and `ringmenu` (`C0:6400`).

## Public entry points

| Stub | Body | What |
|---|---|---|
| `C0:0000` | `Ui_Init` | clears UI RAM, default window colours/patterns (boot, once) |
| `C0:0003` | `Dialogue_Update` | one frame of the dialogue engine |
| `C0:0006` | `Dialogue_UploadVram` | vblank uploads |
| `C0:0009` | `Title_RunFileSelect` | JML from the boot program: file screen, then start the game |
| `C0:000C` | `Menu_RunSaveScreen` | A = entrance (event op_1F $06) |
| `C0:000F` | `Menu_RunScreen` | A = mode, X = argument (naming: event op_1F $00-$02; ring menu: `C0:7406`) |
| `C0:0092` | `Dialogue_UpdateSingleLine` | one-line window (battle messages) |
| `C0:0095` / `C0:0098` | `Dialogue_ResetState` / `Dialogue_Reset` | |
| `C0:009F` | `Dialogue_BindWindowObjectFar` | object engine `C2:3D3C` |
| `C0:0075` | JML `C1:0018` | reload the boot program (event op_1F default) |

Stubs into other modules: every entry of `C0:0012-0072` whose final target is a routine is
named `Stub_<final target>` (review-b; e.g. `C0:001B` `Stub_Spell_BeginCast` -> `C0:3803` ->
`JML C0:3862` -> `D0:4D9E`). The `<target>Far` form proposed in the hand-offs was not used:
names such as `Spell_BeginCastFar`, `Random_NextFar` and `Treasure_OpenFar` already belong to
the JML trampolines and JSL wrappers of `combat`, and `Stub_` is the table convention of
this table and of magic's `C1:8000` table. `C0:0033`, `C0:0042`, `C0:0069` lead to `Combat_NoOp`
(a bare RTL) and stay automatic. `C0:00A2` is `Jump_Ui_NoOp` -> `Ui_NoOp` (`C0:00B9`, RTL),
called every frame by `DialogueAnchor_Update`.

| Stub | Target | Callers |
|---|---|---|
| `Boot_ResetFar` (`C1:0010`) | `jml Boot_Reset` | reset vector code, soft reset, title return |
| `Lz_DecompressFar` (`C1:0014`) | `Lz_Decompress` | set-up opcodes `C2:2614`/`2660`, `CC:0928`, the boot program |
| `Boot_ResetToAlternateFar` (`C1:0018`) | `jml Boot_ResetToAlternate` | `C0:009B` |
| `Ai_StartFar` (`C1:0020`) | `Ai_Start` (A = type, X = actor) | object set-up, `Combat_OnRevive`, ... (8) |
| `Ai_CallReactionFar` (`C1:0024`) | `Ai_CallReaction` (A = 0-2) | combat (`C0:3F1E`, `C0:5D9D`, `C0:73E8`) |
| `Ai_RunFar` (`C1:0028`) | `Ai_Run` (X = actor) | `Ai_RunAndApplyAction` |
| `Fx_InitFieldEffectFar`, `Fx_UpdateFieldEffectFar`, `Fx_RunSpellEffectFar` (`C1:0030-0038`) | effect engine | engine, effect code |

Everything from `C1:0100` on is reached only through `Ai_OpcodeHandlers` (`C1:2257`, ai) or
from the handlers themselves.

## Other subsystems here

- **Screen effects** (`C0:8B05-8C78`): `Fade_Out`, `Fade_In`, `Fade_OutFast` set
  `fadeTarget`, `fadeDelay`; `Screen_UpdateEffects` steps `brightness` (written to
  `INIDISP` by every NMI), mosaic, flash and the colour-math timer (`screenEffects` bits).
- **Joypad** (`C0:939F-9550`): `Joy_ReadHardware` reads up to three pads (multitap aware,
  through CF:FE00), `Joy_RemapButtons` applies `controllerConfig`, `Joy_Poll` builds
  `joypadHeld` and `controllerNewButtons` (one byte per controller: A X L R B Y Select
  Start). A multitap change calls `Controller_ToggleCharacterFar`.
- **Overview screens** (`worldmap`, `C0:A5CC-B03F`): they use the flight variables (heading
  through `WorldMap_Turn`, velocity through `WorldMap_CalcVelocity`, `m7Cos`/`m7Sin`, position),
  so their context is `D = 0`, `scope=worldMap`.
- **World map row unpacker**: `WorldMap_InstallUnpacker` copies `WorldMap_RowUnpacker`
  (`C0:9A60`, 64 bytes) to `$0B00`; `WorldMap_UnpackRow` patches its two operands and
  calls it with D = `$0B00` (formats: `docs/handoff/maps.md`).

## Multitap (`CF:FE00`)

`Joy_ReadMultitap` is called with `JSL` from `Joy_ReadHardware` (`system`).
`Joy_DetectMultitap` reads data line 2 of both ports with the latch held and released (a
multitap answers `$FF` then not `$FF`); with a multitap on port 2, `Joy_ReadMultitapPort2`
reads pads 1-3 from `JOY1`/`JOY2`/`JOY4` and pads 4-5 serially with `WRIO` bit 7 low. Only
pads 1-3 are stored (`joypadHeld`, `+2`, `+4`); A returns `$FFFF` when a multitap is present.
The two helpers use the caller's frame.

## LZ and reset (`C1:4C00-4D44`)

See [`lz.md`](../formats/lz.md) and [`handoff/boot.md`](../handoff/boot.md).
`Lz_Decompress` copies `Lz_CopyLoopTemplate` (`C1:4C06-4C2F`, never executed in place) to
the stack, patches its `MVN` bank operands and returns through `Lz_Exit` (pushed as
`Lz_Exit-1`). `Boot_Reset` / `Boot_ResetToAlternate` (far `C1:0010` / `C1:0018`) reset the
stack, decompress the boot program `C7:7C00` to `7E:8000` (`Boot_LoadProgram`) and jump to
`Boot_Main` / `Boot_MainAlternate`.
