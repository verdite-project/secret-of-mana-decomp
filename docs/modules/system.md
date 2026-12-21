# Module `system`

The machine-level glue of the game: the reset entry and the cartridge header with the interrupt
vectors, the far-call tables through which banks C0 and C1 are entered, joypad and multitap
reading, screen brightness, mosaic and flash, restoring the screen after a menu, and the LZ
decompressor that also loads the boot program into RAM on every reset.

## Files

| File | Range | What it holds |
|---|---|---|
| `src/system/far_calls_c0.s` | `C0:0000-C0:00A5` | JSL entry stubs and jump table of bank C0 (dialogue, menus, combat, ring menu, shops) |
| `src/system/reset.s` | `C0:8000-C0:8038` | `Reset_Entry`, `Field_StartFromFileSelect` (start of the game after the file screen) |
| `src/system/screen.s` | `C0:8B05-C0:8C78` | brightness fades, mosaic and flash effects |
| `src/system/joypad.s` | `C0:939F-C0:9550` | pad reading, button configuration and remapping |
| `src/system/header.s` | `C0:FFB0-C1:0000` (fixed) | cartridge header and interrupt vectors |
| `src/system/far_calls_c1.s` | `C1:0000-C1:0100` | JSL entry stubs of bank C1 (boot hand-over, LZ, AI, Fx), and an unused older copy of eight AI opcode handlers |
| `src/system/lz.s` | `C1:4C06-C1:4D80` | LZ decompressor, reset hand-over to the boot program and its loader |
| `src/system/screen_restore.s` | `C1:FF3A-C2:0000` | `Screen_RestoreAfterMenu`, `Screen_ReloadState` |
| `src/system/multitap.s` | `CF:FE00-D0:0000` | multitap detection and reading, with its signature strings |

## Reset and the boot program

The reset vector enters `Reset_Entry` (`C0:8004`), which jumps to `Boot_ResetFar` (`C1:0010`).
`Boot_Reset` and `Boot_ResetToAlternate` (far `C1:0010` / `C1:0018`) reset the stack, decompress
the boot program at `C7:7C00` to `7E:8000` (`Boot_LoadProgram`) and jump to `Boot_Main` /
`Boot_MainAlternate` (module `boot`, [boot-program.md](../boot-program.md)). The boot program
runs the title and intro; it leaves through `Stub_Title_RunFileSelect` (`C0:0009`), the file
screen, and `Field_StartFromFileSelect` starts the game. `Stub_Boot_ReloadProgram` (`C0:0075`,
event op `$1F` default case) reloads the boot program.

## The far-call tables

**Bank C0** (`C0:0000-0077` JSL stubs, `C0:0080-00A4` JMPs to the bodies). Entries
`C0:0012-0072` lead on through the tables of `combat` (`C0:3800`, see
[combat.md](combat.md#entry-points)) and `ringmenu` (`C0:6400`). Each stub whose final target is
a routine is named `Stub_<final target>` (for example `C0:001B` `Stub_Spell_BeginCast` ->
`C0:3803` -> `JML C0:3862` -> `D0:4D9E`); the JMP entries are `Jump_<target>`. `Stub_` is the
convention of this table and of the `C1:8000` table of `magic`; the `...Far` names belong to the
JML trampolines and JSL wrappers of the target modules.

| Stub | Body | What |
|---|---|---|
| `C0:0000` | `Ui_Init` | clears UI RAM, default window colours and patterns (boot, once) |
| `C0:0003` | `Dialogue_Update` | one frame of the dialogue engine |
| `C0:0006` | `Dialogue_UploadVram` | vblank uploads |
| `C0:0009` | `Title_RunFileSelect` | JML from the boot program: file screen, then start the game |
| `C0:000C` | `Menu_RunSaveScreen` | A = entrance (event op `$1F` `$06`) |
| `C0:000F` | `Menu_RunScreen` | A = mode, X = argument (naming: event op `$1F` `$00-$02`; ring menu: `C0:7406`) |
| `C0:0012`, `C0:0015` | `RingMenu_Init`, `RingMenu_Run` | the ring menu |
| `C0:0048-004E` | `Shop_OpenBuy`, `Shop_OpenSell`, `Shop_OpenForge` | shops, from event scripts |
| `C0:0051` | `Inventory_AddItem` | |
| `C0:0075` | `Stub_Boot_ReloadProgram` | JML `C1:0018`: reload the boot program |
| `C0:0092` | `Dialogue_UpdateSingleLine` | one-line window (battle messages, shop and ring-menu text) |
| `C0:0095` / `C0:0098` | `Dialogue_ResetState` / `Dialogue_Reset` | |
| `C0:009F` | `Dialogue_BindWindowObjectFar` | object engine `C2:3D3C` |
| `C0:00A2` | `Jump_Ui_NoOp` -> `Ui_NoOp` (`C0:00B9`, RTL) | called every frame by `DialogueAnchor_Update` |

The `combat` entries are listed in [combat.md](combat.md#entry-points). `Stub_Combat_NoOp`,
`Stub_Combat_NoOpB` and `Stub_Combat_NoOpC` (`C0:0033`, `C0:0042`, `C0:0069`) lead to
`Combat_NoOp`, a bare RTL; the last two have no caller. `C0:0078` is a bare RTL
(`unreachedRtl`), followed by `$FF` padding.

**Bank C1** (`C1:0000-0100`):

| Stub | Target | Callers |
|---|---|---|
| `Boot_ResetFar` (`C1:0010`) | `jml Boot_Reset` | `Reset_Entry`, `Joypad_SoftReset` (L + R + Select + Start), `Title_RunFileSelect` (file-screen idle timeout) |
| `Lz_DecompressFar` (`C1:0014`) | `Lz_Decompress` | `Setup_UnpackLzEntryToVram` / `Setup_UnpackLzEntryToVramHigh`, `Credits_LoadFont` and its copy `CreditsDup_LoadFont`, the boot program |
| `Boot_ResetToAlternateFar` (`C1:0018`) | `jml Boot_ResetToAlternate` | `Jump_Boot_ReloadProgram` (`C0:009B`) |
| `Ai_StartFar` (`C1:0020`) | `Ai_Start` (A = type, X = actor) | object set-up, `Combat_OnRevive`, ... (9 call sites) |
| `Ai_CallReactionFar` (`C1:0024`) | `Ai_CallReaction` (A = 0-2) | `Combat_SendStatusReaction`, `Combat_ClearTransientState`, `RingMenu_SelectSetting` |
| `Ai_RunFar` (`C1:0028`) | `Ai_Run` (X = actor) | `Ai_RunAndApplyAction` |
| `Fx_InitFieldEffectFar`, `Fx_UpdateFieldEffectFar`, `Fx_RunSpellEffectFar` (`C1:0030-0038`) | the Fx engine | `Credits_LoadTiles` and its copy; `Oam_BeginFrame`; `Spell_HitAllTargets` and an unused caller |

`C1:0080-00FF` is an older copy of `C1:0100-017F` (the first AI opcode handlers); nothing
references it, and its routines are named `Unused_OldCopy_Ai_*`. Everything from `C1:0100` on is
reached only through `Ai_OpcodeHandlers` (`C1:2257`, module `ai`) or from the handlers themselves.

## Joypad and multitap

- `Joypad_ReadHardware` reads up to three pads (multitap aware, through `Joypad_ReadMultitap`),
  `Joypad_RemapButtons` applies `controllerConfig`, and `Joypad_Poll` builds `joypadHeld` and
  `controllerNewButtons` (one byte per controller: A X L R B Y Select Start). Without a multitap,
  a third controller that drove characters is dropped, and if controllers 1 and 2 then drive
  nobody it calls `Controller_ToggleCharacterFar` (`party`).
- `Joypad_ReadMultitap` is called with JSL from `Joypad_ReadHardware`. `Joypad_DetectMultitap` reads data
  line 2 of both ports with the latch held and released (a multitap answers `$FF`, then not
  `$FF`). With a multitap on port 2, `Joypad_ReadMultitapPort2` reads pads 1-3 from
  `JOY1`/`JOY2`/`JOY4` and pads 4-5 serially with `WRIO` bit 7 low. Only pads 1-3 are stored
  (`joypadHeld`, `+2`, `+4`); A returns `$FFFF` when a multitap is present. The two helpers use
  the caller's frame.

## Screen effects

`Fade_Out`, `Fade_In` and `Fade_OutFast` set `fadeTarget` and `fadeDelay`;
`Screen_UpdateEffects` steps `brightness` (written to `INIDISP` by every NMI), mosaic, flash and
the colour-math timer (`screenEffects` bits). `Screen_RestoreAfterMenu` and `Screen_ReloadState`
rebuild the field screen after a full-screen menu.

## LZ decompressor

Format: [lz.md](../formats/lz.md). `Lz_Decompress` copies `Lz_CopyLoopTemplate`
(`C1:4C06-4C2F`, never executed in place) to the stack, patches its `MVN` bank operands and
returns through `Lz_Exit` (pushed as `Lz_Exit-1`). `Lz_FetchToken` reads the control bits.

## RAM

`joypadHeld`, `controllerNewButtons`, `controllerConfig`, `brightness`, `fadeTarget`,
`fadeDelay` and `screenEffects` are in `db/global/ram.txt`. `db/modules/system/ram.txt` holds only
scoped scratch: `remapPadHigh`, `remapSwapMask` (scope `joyRemap`), `packedPads`
(`Joypad_Poll`), `keptRingCameraShift` (`Screen_RestoreAfterMenu`).
