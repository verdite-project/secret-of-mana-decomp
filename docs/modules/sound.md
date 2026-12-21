# Module `sound`

The 65816 half of the sound driver: it uploads the SPC700 program, loads songs and their samples
into ARAM, and passes commands to the driver through `APUIO0-3`. Everything after `C3:06C8` (the
driver binary, command macros, echo presets, sample tables, samples, songs) is data, rebuilt by
the `sound` codec (`db/assets/sound.txt`, [sound.md](../formats/sound.md)). The SPC700 driver
itself is hand-maintained source under `src/sound/spc/`, not generated from the database.

## Files

| File | Range | What it holds |
|---|---|---|
| `src/sound/driver.s` | `C3:0000-C3:06C8` | sound driver, 65816 side: init, commands, transfers |
| `src/sound/spc/` | (ARAM) | the SPC700 driver, hand-maintained |

## Entry points

| Address | Name | Use |
|---|---|---|
| `C3:0000` | `Sound_Init` | `jsl` once at boot (from the title program, `Title_SoundTaskMain`) |
| `C3:0004` | `Sound_Command` | `jsl` after storing a command in `soundCommand` (`$1E00`) and operands in `soundOperands` (`$1E01-$1E03`); 23 call sites |

Both preserve every register. The bodies set DB = `$00` and D = `$1E00`; all driver state is
reached through that direct page (`db/modules/sound/context.txt`). `C3:0003` is a `nop` filler
between the two entry jumps.

## Flow

- `Sound_InitBody`: waits for the IPL signature `$BBAA` (about `$800` polls). If it never comes,
  the driver is already running: when `soundSampleBase` still matches slot 0 and `soundCommand`
  holds "stop all" at the call (the caller stores it), it ends the open transfer, clears `$1E00-$1EEF` and sends "stop all" again
  (warm start).
  Otherwise it sends the six blocks of `Sound_UploadSources` to the ARAM addresses in
  `Sound_UploadTargets` with the IPL protocol, starts the driver at `$0200`, clears
  `$1E00-$1EFF`, sets the sample base (after the built-in sfx samples, from `$4800`) and the
  default echo delay 2.
- `Sound_Dispatch` (`C3:0175`): command 0 = nothing, `$01` = `Sound_PlaySong`, `$70-$7F` =
  `Sound_ExpandMacro` (table `Sound_CommandMacros`, then dispatches again), everything else is sent
  as is by `Sound_SendCommand`.
- `Sound_PlaySong` (`C3:0198`): skips if the song and the echo preset both equal the current ones; saves the current song to
  `soundPreviousSong`; sends the song id, the echo preset (`Sound_SendEchoPreset`), the song data
  to `$1A00` (and re-sends the sfx sequences if the previous song overran them:
  `Sound_ReuploadSfxSequences`); then manages 16 sample slots: builds the wanted instrument list
  from `Sound_SongInstruments`, keeps slots already holding a wanted instrument, packs them down,
  uploads the missing samples and stages their tuning, directory and ADSR entries in
  `$1F00/$1F40/$1FC0`, which are sent with D = `$1F00`.
- `Sound_SendCommand`: operands to `APUIO1-3`, command to `APUIO0`, waits for the echo. The "stop
  all" and "stop music" commands also save the current song and mark none playing.

## RAM and constants

All in `db/modules/sound/ram.txt`: command block `$1E00-$1E03`, current song `$1E05-$1E07`,
previous song `$1E09-$1E0B`, upload scratch `$1E10-$1E1B` and `$1E24` (scoped where the meaning changes),
sample-slot tables `$1E28-$1EE9`, echo `$1EF0-$1EF2`, sfx-overwritten flag `$1EF3`, sample base
`$1EF8`, staging buffers `$1F00-$1FFF`. Command ids are the `SOUND_CMD_*` constants, ARAM
addresses the `SOUND_ARAM_*` constants.

## Data and formats

The driver blob, samples, songs and tables in `C3:06C8-C6:0000` (`data/sound_c3.s`,
`sound_c4.s`, `sound_c5.s`): [sound.md](../formats/sound.md). The samples of C3 run on into C4 (the
driver steps the bank at the wrap, `C3:0489`), so `C3:06C8-C5:0000` is `fixed`.

## Unused code

`Unused_Sound_RebaseSrcPtr` (`C3:05DF`) has no caller: it adds (`soundSrcPtr+1` & `$FF80`) minus
`soundPtrBias` to `soundSrcPtr+1` (`soundPtrBias` is set to `$C300` at init and read nowhere else). Probably a leftover of a bank-crossing
helper.

## Not checked

The SPC700 side of the protocol (the driver code in ARAM) was not read against `Sound_PlaySong`.
