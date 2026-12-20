# Module `sound` (C3:0000-06C8): sound driver, 65816 side

The host half of the sound driver: uploads the SPC700 program, loads songs and their
samples into ARAM, and passes commands to the driver through `APUIO0-3`. Everything
after `C3:06C8` (driver binary, samples, songs, tables) belongs to the sound codec
(`db/assets/sound.txt`, `docs/formats/sound.md`). Names come from
`docs/handoff/sound.md`, checked against the code.

Proposed subsystem name: **Sound** (keep). File split: one file is right (`sound/host.s`
would be a clearer name than `sound_c30000.s`).

## Public entry points

| Address | Name | Use |
|---|---|---|
| `C3:0000` | `Sound_Init` | `jsl` once at boot (from the title program at `7E:D560`) |
| `C3:0004` | `Sound_Command` | `jsl` after storing a command in `soundCommand` (`$1E00`) and operands in `soundOperands` (`$1E01-$1E03`); 21 callers |

Both preserve every register. The bodies set DB = `$00` and D = `$1E00`; all driver state
is reached through that direct page (context in `db/modules/sound/context.txt`).

## Flow

(review-b: `Sound_PlaySong` (`C3:0198`), reached by a branch from `Sound_Dispatch`, is now a
routine of its own; it was an entry inside the 11-byte `Sound_Exit`.)


- `Sound_InitBody`: waits for the IPL signature `$BBAA` (about `$800` polls). If it never
  comes, the driver is already running: when `soundSampleBase` still matches slot 0 and the
  last command was `STOP_ALL`, it just ends the open transfer and sends `STOP_ALL` again
  (warm start). Otherwise it sends the six blocks of `Sound_UploadSources` to the ARAM
  addresses in `Sound_UploadTargets` with the IPL protocol, starts the driver at `$0200`,
  clears `$1E00-$1EFF`, sets the sample base (after the built-in sfx samples, from
  `$4800`) and the default echo delay 2.
- `Sound_Dispatch` (`C3:0175`): command 0 = nothing, `$01` = `Sound_PlaySong`, `$70-$7F` =
  `Sound_ExpandMacro` (table `Sound_CommandMacros`, then dispatches again), everything else
  is sent as is by `Sound_SendCommand`.
- `Sound_PlaySong`: skips if the song is already playing; saves the current song to
  `soundPreviousSong`; sends the song id, the echo preset (`Sound_SendEchoPreset`), the
  song data to `$1A00` (and re-sends the sfx sequences if the previous song overran them:
  `Sound_ReuploadSfxSequences`); then manages 16 sample slots: builds the wanted
  instrument list from `Sound_SongInstruments`, keeps slots already holding a wanted
  instrument, packs them down, uploads the missing samples and stages their tuning,
  directory and ADSR entries in `$1F00/$1F40/$1FC0`, which are sent with D = `$1F00`.
- `Sound_SendCommand`: operands to `APUIO1-3`, command to `APUIO0`, waits for the echo.
  `STOP_ALL` / `STOP_MUSIC` also save the current song and mark none playing.

## State

All in `db/modules/sound/ram.txt`: command block `$1E00-$1E03`, current song
`$1E05-$1E07`, previous song `$1E09-$1E0B`, upload scratch `$1E10-$1E18` (scoped where the
meaning changes), sample-slot tables `$1E28-$1EE9`, echo `$1EF0-$1EF2`, sfx-overwritten
flag `$1EF3`, sample base `$1EF8`, staging buffers `$1F00-$1FFF`. Command ids are the
`SOUND_CMD_*` constants, ARAM addresses the `SOUND_ARAM_*` constants.

## Not understood / left automatic

- `C3:0003`: a `nop` filler between the two entry jumps.
- `C3:05DF`: no caller anywhere; adjusts `$1E15` by `$1EFA` (set to `$C300` at init).
  Probably a leftover of a bank-crossing helper.
- `$1EFA/$1EFB` are written at init (`$00`, `$C3`) and read only by `C3:05DF`.
