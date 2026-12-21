# Sound: driver, protocol, sequences, samples

Everything here was read out of the game's own code: the 65816 loader at `C3:0000-06C7`
and the SPC700 driver it uploads (`src/sound/spc/`). Outside sources are listed in
`docs/sources.md`. Tools: `tools/formats/sound/` (codecs, CLI), `tools/spc700/`
(SPC700 assembler / disassembler).

    python tools/formats/sound/cli.py extract     # ROM -> assets/sound/
    python tools/formats/sound/cli.py build       # src/sound/spc + assets/sound -> build/sound/assets/sound/*.bin
    python tools/formats/sound/cli.py verify      # extract + build in build/sound/verify, compare with the ROM
    python tools/spc700/selftest.py               # assembler / disassembler round trip, all 256 opcodes

`verify` rebuilds `C3:06C8-C5:FFFF` (194,872 bytes) byte for byte. The ranges are listed in
`db/assets/sound.txt`.

`build` on a fresh checkout: if `assets/sound/` is missing or empty it is extracted from
the ROM first (no `.wav` previews). An existing `assets/sound/` is never rewritten.
The 65816 side (loader, command queue, names) is described in
[modules/sound.md](../modules/sound.md).

## 1. ROM layout

All audio data is one contiguous run from `C3:06C8` to the end of bank `$C5`. Only the
65816 code and its three pointer lists at `C3:0000-06C7` are outside it.

| Range | Bytes | Built file | Contents |
|---|---|---|---|
| `C3:06C8-0707` | 64 | `command_macros.bin` | 16 x 4 bytes: sound commands `$70-$7F` expand to these |
| `C3:0708-0747` | 64 | `echo_presets.bin` | 16 x 4 bytes: echo delay, echo volume, feedback, FIR set |
| `C3:0748-1AE1` | 5,018 | `driver.bin` | length word + SPC700 driver (5,016 bytes, ARAM `$0200`) |
| `C3:1AE2-20D4` | 1,523 | `sfx_brr.bin` | length word + 11 sound-effect samples (ARAM `$4800`) |
| `C3:20D5-2102` | 46 | `sfx_dir.bin` | length word + sample directory for slots 0-10 (ARAM `$1900`) |
| `C3:2103-211C` | 26 | `static_adsr.bin` | length word + ADSR for slots 0-11 (ARAM `$1880`) |
| `C3:211D-2136` | 26 | `static_tuning.bin` | length word + tuning for slots 0-11 (ARAM `$1800`) |
| `C3:2137-3D38` | 7,170 | `sfx_seq.bin` | length word + sound-effect pointer table and sequences (ARAM `$2C00`) |
| `C3:3D39-3DF8` | 192 | `song_pointers.bin` | 64 x 24-bit pointer to a song |
| `C3:3DF9-3E5B` | 99 | `sample_pointers.bin` | 33 x 24-bit pointer to an instrument sample |
| `C3:3E5C-3E9D` | 66 | `sample_loops.bin` | 33 words: loop start, bytes from the sample start |
| `C3:3E9E-3EDF` | 66 | `sample_tuning.bin` | 33 x 2 bytes: fine tune, scale |
| `C3:3EE0-3F21` | 66 | `sample_adsr.bin` | 33 x 2 bytes: ADSR1, ADSR2 |
| `C3:3F22-4781` | 2,144 | `song_instruments.bin` | 67 rows x 16 words: the instruments each song loads |
| `C3:4782-C4:D33C` | 101,307 | `bulk_C3.bin`, `bulk_C4.bin` | 33 instrument samples, each length word + BRR |
| `C4:D33D-C5:FF64` | 76,840 | `bulk_C4.bin`, `bulk_C5.bin` | 59 songs, each length word + header + tracks |
| `C5:FF65-FFE8` | 132 | `bulk_C5.bin` | stale sequence bytes, nothing points here (see 6.4) |
| `C5:FFE9-FFFF` | 23 | `bulk_C5.bin` | `$FF` padding |

The six "length word + data" blocks are the boot upload: the loader walks the source
pointers at `Sound_UploadSources` and the ARAM targets at `Sound_UploadTargets`. The bulk files are split at the
bank boundaries because a manifest range may not cross a bank; the songs and samples run on
over them (sample 18 from C3 into C4, song 5 from C4 into C5).

The song pointer table has 64 entries for 59 different songs: ids 59-63 point at song 56.
The instrument-list table has three more rows (64-66) than the pointer table; they repeat
the row of ids 59-63 and no song id reaches them.

## 2. The 65816 side (`C3:0000-06C7`)

Two entry points, both `JSL`: `Sound_Init` (initialise: upload the driver) and `Sound_Command`
(execute a sound command). The caller puts the command in `soundCommand` (`$1E00`) and up to three
operands in `soundOperands` (`$1E01-$1E03`); the routine clears `soundCommand` when it takes the command.

| `$1E00` | Meaning |
|---|---|
| `$01` | play song `$1E01`. `$1E02`: high nibble fade-in length, low nibble echo preset. `$1E03`: high nibble start volume, low nibble target volume. Does nothing if that song with that preset is already current |
| `$02-$6F`, `$80-$FF` | sent to the driver as they are (section 3.2) |
| `$70-$7F` | replaced by the 4 bytes of command macro `n & 15` (`Sound_CommandMacros`) and processed again. All 16 macros in the ROM are "play song n, echo preset 8, volume 15" |

Loader state in the direct page at `$1E00` (the symbols are in `db/global/ram.txt` and
`db/modules/sound/ram.txt`):

| Address | Size | Meaning |
|---|---|---|
| `soundCommand` | 1 | command (0 = none) |
| `soundOperands` | 3 | operands |
| `soundCurrentSong` | 1 | current song, `$FF` = none |
| `soundCurrentEcho`, `soundCurrentVolume` | 2 | echo preset and operand 3 of the current song |
| `soundPreviousSong` | 3 | the same three bytes of the song that was replaced or stopped |
| `$1E10-$1E1B`, `$1E24`, `$1EEA` | | scratch (handshake counter, far pointer `$14-$16`, byte total `$17`) |
| `soundSlotInstrument` | 16 words | instrument number held in each sample slot (0 = free) |
| `soundSlotStart` | 17 words | ARAM address of each slot's sample; entry n+1 is the end of slot n |
| `soundSlotLength` | 16 words | length of each slot's sample |
| `soundSlotKeep` | 16 words | slots the new song still needs |
| `soundWantedInstruments` | 16 words | instrument list of the new song |
| `soundLoadList` | 16 words | instruments that have to be uploaded |
| `soundEchoDelay` | 1 | echo delay in effect |
| `soundEchoBufferStart` | 2 | start of the echo buffer = upper limit for samples |
| `soundSfxOverwritten` | 1 | the current song is `$1200` bytes or longer and has overwritten the sound-effect block |
| `soundSampleBase` | 2 | first ARAM address for song samples (`$4800` + size of the sound-effect samples = `$4DF1`) |
| `soundTuningBuffer`, `soundDirectoryBuffer`, `soundAdsrBuffer` | 64, 128, 64 | tuning, directory and ADSR tables being built for the song |

Playing a song (`Sound_PlaySong`):

1. If music is playing and the fade nibble is not 0, send `$83` (fade to volume 0 over
   that length) and wait until the driver reports the fade finished on port 1.
2. Send `$01`, then two handshakes with the echo preset (delay / volume, feedback / FIR
   set). If the echo delay changes, cached samples that would lie inside the new echo
   buffer are forgotten.
3. Transfer (section 3.3): the song to ARAM `$1A00` (if the previous song overwrote the
   sound-effect block, that block is uploaded again first). The loop sends one word more
   than the length word says (L + 2 bytes for an even length, L + 1 for an odd one: the start
   of the next song's length word), and it follows the source over a bank boundary: song 5 runs
   from C4:FDE4 to C5:06B8, so the two bulk files are one stream (`unit C4:FDE4-C5:06BA` in
   `db/seeds.txt`).
4. Samples are cached across songs. The song's instrument list is compared with the 16
   slots; if the missing samples do not fit below the echo buffer, the slots the song
   still needs are moved down inside ARAM (transfer mode 7) and the rest dropped. The
   missing samples are then uploaded after the last kept one.
5. Three tables are built for the song's list and uploaded: tuning to `$1840`, directory
   to `$1980`, ADSR to `$18C0`, that is instrument slots `$20`, `$21`, ... in list order.
6. The transfer is closed and the driver starts the song.

## 3. The 65816 - SPC700 protocol (ports `$2140-$2143` = `CPUIO0-3`)

### 3.1 Boot upload

Standard IPL ROM protocol (`$BBAA` ready word, `$CC` start, one byte per handshake on
port 1 with a counter on port 0, jump to `$0200`). If the IPL ROM does not answer but the
loader state looks initialised and `$1E00` holds `$F0`, the driver is assumed to be
running already: the loader ends any transfer the driver may be waiting in (mode byte 8,
see below) and sends `$F0` instead of uploading again.

### 3.2 Commands

The 65816 writes the operands to ports 1-3 and then the command to port 0. The driver
latches all four, echoes the command on port 0, and waits for the 65816 to write
something else (normally 0). Except for `$01` and `$FE`, which continue with more
handshakes, the driver then clears port 0 and runs the command. Handlers: `Host_Poll`
and `HostCmd_Handlers` in `src/sound/spc/host.s`.

| Command | Operands | Effect |
|---|---|---|
| `$01` | see section 2 | load and start a song; followed by two echo handshakes and a transfer |
| `$02` | 1: effect number. 2: high nibble pan-fade length (x 16 ticks), low nibble 0 = do not restart the effect if it is playing. 3: high nibble pan at the start, low nibble pan at the end (0 = centre, else nibble x 16) | play a sound effect |
| `$10-$1F` | | play a sequence built into the driver (3 exist: `$10-$12`) |
| `$80` | 1: high nibble fade length, low nibble volume | music master volume (nibble x 17). A fade of length n takes about n / 2 seconds |
| `$83` | as `$80` | the same; port 1 shows the fade steps left until it reaches 0 |
| `$86` | 1: high nibble fade length, low nibble speed | tempo scale: 0 or 8 normal, 1-7 faster (7 = almost double), 9-15 slower (9 = half, 15 = almost normal) |
| `$89` | as `$86` | pitch scale of the music |
| `$F0`, `$F1`, `$F2` | | stop everything / the music / the sound effects |
| `$F3`, `$F4` | | stereo / mono |
| `$F5` | 1: voice bits | silence these voices |
| `$F6`, `$F7` | | pause / resume |
| `$F8`, `$F9`, `$FA` | | fast-forward on / on / off (a sequencer tick on every pass, timer divider 1) |
| `$FB` | | signal: every music channel's next `jump_on_signal` jumps |
| `$FC` | 1: 0 = normal | swap left and right for sound effects |
| `$FE` | | data transfer (3.3) |
| `$FF` | `$FE $FD $FC` | level meter on (any other operands: off) |

All other values are ignored (`$81`, `$82`, `$84`, `$85`, `$87`, `$88`, `$8A-$8F`, `$FD`
have empty table entries).

Status the driver writes every pass (222 Hz): port 1 = music fade steps left after `$83`,
else 0; port 2 = music channels playing (bit per channel); port 3 = voices used by sound
effects. In level-meter mode ports 0-3 carry voice levels instead.

### 3.3 Data transfer

Used after `$01` and by `$FE`. A transfer is a list of blocks:

- block header: port 1 = mode, ports 2-3 = target address, port 0 = 0. Mode 0 ends the
  transfer. (Only the low 3 bits select the mode; `Host_PlaySong` also looks at bit 3 of
  the last mode byte and does not start a song if it is set.)
- units: for each unit the 65816 puts the data on ports 1-3 and changes port 0 (a counter
  that skips 0); the driver stores the unit and echoes port 0. Port 0 = 0 ends the block.

| Mode | Unit |
|---|---|
| 1 | 1 byte (port 3) |
| 2 | 2 bytes (ports 2, 3) |
| 3 | 3 bytes (ports 1, 2, 3) |
| 4-6 | nothing stored |
| 7 | memory move inside ARAM: three handshakes give source (first one comes from the block header), destination, length |

## 4. The driver (`src/sound/spc/`)

5,016 bytes at ARAM `$0200`, Square's "AKAO" engine family. Source files: `main.s` (reset,
main loop, tick), `sequence.s`, `commands.s`, `channel.s`, `host.s`, `echo.s`, `tables.s`;
`ram.inc` has every variable, `spc700.inc` the hardware names.

The source was generated from the ROM with `tools/spc700/gensrc.py` and the map
`tools/formats/sound/driver.map` (`cli.py gen-driver`). The `.s` files are what the build
assembles; regenerate only if the map is kept in step with any hand edits.

### 4.1 Memory map (ARAM)

| Range | Contents |
|---|---|
| `$0000-$00EF` | driver variables (cleared at reset) |
| `$00F0-$00FF` | I/O ports |
| `$0100-$0180` | per-channel variables reached with `SETP`; the stack grows down from `$01FF` |
| `$0200-$1597` | driver |
| `$1598-$17FF` | unused |
| `$1800-$187F` | instrument tuning, 2 bytes per slot (slots 0-11 from boot, `$20`+ from the song) |
| `$1880-$18FF` | instrument ADSR, 2 bytes per slot |
| `$1900-$19FF` | S-DSP sample directory, 4 bytes per slot |
| `$1A00-$1A13` | song header |
| `$1A14-...` | song tracks. A song longer than `$1200` bytes (header included) runs into the next area |
| `$2C00-$2FFF` | sound-effect table: 256 x 2 voice pointers |
| `$3000-$47FF` | sound-effect sequences |
| `$4800-$4DF0` | sound-effect samples |
| `$4DF1-...` | song samples (up to 16 cached) |
| `...-$F9FF` | echo buffer, `delay x $800` bytes ending at `$FA00` |
| `$FC00-$FEBF` | per-channel variables, 16 channels x 2 bytes each |
| `$FEC0-$FF7F` | loop stack: 64 counters, 64 start addresses |
| `$FF80-$FF88` | sound-effect number per voice; group-volume exempt instrument |

### 4.2 Channels, voices, timing

- 16 channels, indexed by `X = channel * 2`: 8 music channels (`X` 0-`$0E`) and 8
  sound-effect channels (`X` `$10`-`$1E`). Channel n of either set drives voice n; while a
  sound effect uses a voice the music channel keeps running silently.
- The main loop runs once per timer 0 tick: 8000 / 36 = 222 Hz. Each pass adds the tempo
  to an 8-bit accumulator and a carry is one sequencer tick, so ticks per second =
  222.2 x tempo / 256. A quarter note is 48 ticks: BPM = tempo x 1.085.
  Sound effects have their own accumulator with a fixed tempo of 120 (104 ticks/s).
- A note is keyed off 2 ticks before its end unless the next note is a tie
  (`Seq_PeekNextNote` looks ahead through jumps and loops).
- Voice volume = channel volume (with tremolo) x music master volume x group volume, or
  x `$90` for sound effects, then split by pan (0 left, `$80` centre, `$FF` right) and
  halved for `VOLL`/`VOLR`.
- Pitch = table pitch of the semitone x instrument tuning, shifted by the octave, plus
  the vibrato offset, times the host's pitch scale (music only).
  Note number = octave x 12 + pitch + transpose - 10; note number 59 ("a" in octave 5 with
  no transpose) plays a sample with tuning 1.0 at its recorded rate (`$1000`).
- Tuning bytes `fine` (signed) and `scale`: ratio = `1 + fine/256 x (1 + scale/256)` for
  `fine >= 0`, and `(256 + fine)/256 x (1 + scale/256)` for `fine < 0`
  (`Note_CalcPitch`; `instruments.txt` shows the ratio as a comment).

### 4.3 Things the code does that look unintended

- `Seq_PeekNextNote` handles `jump_on_pass` with the wrong index register (`$05C6`): it
  predicts the jump correctly only on channel 0 outside loops. Only the key-off / tie
  decision before such a jump is affected.
- `pan` on a sound-effect channel with an operand below `$80` (`SeqCmd_PanSfx`) sets the
  pan to 0 unless the addition overflows. No sound effect in the ROM uses `pan`.
- Song 50 (6,654 bytes) is the only song of `$1200` bytes or more; it overwrites the
  sound-effect table and sequences up to `$33FD` while it is loaded, so most sound effects
  cannot play correctly during it. The loader notes this (`soundSfxOverwritten`, tested in `Sound_PlaySong`) and
  uploads the sound-effect block again before the next song.

## 5. Sequence format

Shared by songs and sound effects. Decoder / encoder: `tools/formats/sound/seq.py`.

### 5.1 Notes: `$00-$D1`

`byte = pitch * 15 + length`.

- pitch 0-11: `c c+ d d+ e f f+ g g+ a a+ b`; 12: tie (`^`, hold the previous note);
  13: rest (`r`).
- length 0-14, in ticks: 192, 144, 96, 64, 72, 48, 32, 36, 24, 16, 12, 8, 6, 4, 3.
  Text: `1 2. 2 3 4. 4 6 8. 8 12 16 24 32 48 64` (MML style: `4` quarter, `8.` dotted
  eighth, `12` eighth triplet).

### 5.2 Commands: `$D2-$FF`

Operand counts are the driver's own table (`SeqCmd_OperandCounts`); the codec checks its
table against the driver at every extract and build. "Music only" = the handler returns
without doing anything on a sound-effect channel (the operands are still consumed).

| Byte | Text | Operands | Effect |
|---|---|---|---|
| `$D2` | `volume v` | 1 | channel volume 0-255 |
| `$D3` | `volume_fade t, v` | 2 | fade to `v` over `t` ticks (`t` = 0: set) |
| `$D4` | `pan p` | 1 | music: 0 left, 128 centre, 255 right. Sound effects: move the pan by `p - 128` |
| `$D5` | `pan_fade t, p` | 2 | fade to `p` over `t` ticks |
| `$D6` | `pitch_slide t, n` | 2 | at the next note or tie, glide by `n` semitones (signed) over `t + 1` ticks |
| `$D7` | `vibrato delay, period, depth` | 3 | see below |
| `$D8` | `vibrato_off` | 0 | |
| `$D9` | `tremolo delay, period, depth` | 3 | the same oscillator on the volume |
| `$DA` | `tremolo_off` | 0 | |
| `$DB` | `pan_sweep period, depth` | 2 | pan swings back and forth; bit 7 of the depth picks the first direction |
| `$DC` | `pan_sweep_off` | 0 | |
| `$DD` | `noise_clock n` | 1 | noise frequency 0-31 (music and sound effects each have one; the sound-effect one wins while a sound effect has noise on) |
| `$DE`, `$DF` | `noise_on`, `noise_off` | 0 | |
| `$E0`, `$E1` | `pitch_mod_on`, `pitch_mod_off` | 0 | |
| `$E2`, `$E3` | `echo_on`, `echo_off` | 0 | |
| `$E4` | `octave n` | 1 | |
| `$E5`, `$E6` | `>`, `<` | 0 | octave up / down (written inline with the notes) |
| `$E7` | `transpose n` | 1 | semitones, signed |
| `$E8` | `transpose_add n` | 1 | added to the current transpose |
| `$E9` | `detune n` | 1 | signed, added to the instrument's fine tune |
| `$EA` | `instrument n` | 1 | instrument slot: 0-10 boot samples, 32 + k = entry k of the song's list |
| `$EB` | `attack n` | 1 | 0-15 |
| `$EC` | `decay n` | 1 | 0-7 |
| `$ED` | `sustain_level n` | 1 | 0-7 |
| `$EE` | `sustain_rate n` | 1 | 0-31 |
| `$EF` | `adsr_default` | 0 | back to the instrument's ADSR |
| `$F0` | `loop n` | 1 | start of a loop played `n + 1` times; 0 = for ever. 4 levels per channel |
| `$F1` | `loop_end` | 0 | |
| `$F2` | `end` | 0 | stop the channel |
| `$F3` | `tempo n` | 1 | music only |
| `$F4` | `tempo_fade t, n` | 2 | music only (on a sound-effect channel the handler still stores `t` in `tempoFadeTicks` before the test) |
| `$F5` | `unused_f5 a` | 1 | handler is a bare `RET` |
| `$F6` | `unused_f6 a, b` | 2 | handler only skips the operands |
| `$F7` | `unused_f7 a, b` | 2 | handler only skips the operands |
| `$F8` | `group_volume v` | 1 | volume factor for every music channel whose instrument is not the exempt one |
| `$F9` | `jump_on_pass n, label` | 3 | counts how often it is reached and jumps the `n`-th time. Music only |
| `$FA` | `jump label` | 2 | music only |
| `$FB` | `jump_on_signal label` | 2 | jumps once after the game sent command `$FB`. Music only |
| `$FC` | `pass_reset` | 0 | clears the counter of `jump_on_pass`. Music only |
| `$FD` | `group_volume_except n` | 1 | instrument slot that ignores `group_volume` (`$FF` at song start). Music only |
| `$FE`, `$FF` | `end_fe`, `end_ff` | 0 | same handler as `end` |

All 46 commands are understood from their handlers; three of them (`$F5-$F7`) do nothing.
Not used by any song or sound effect in the ROM: `$F4-$F7`, `$FB`, `$FE`, `$FF`.

Vibrato and tremolo (`Lfo_Step`): a two-level wave. `delay` = sequencer ticks before it
starts on each note; a non-zero delay also makes the first three steps use 1/4, 1/2 and
3/4 of the amplitude. `period + 1` = main-loop passes (4.5 ms) between level changes.
`depth`: amplitude = (low 6 bits) x 2 + 1; bits 7-6 = `11`: alternate between +amplitude
and -amplitude; otherwise alternate between 0 and the amplitude, upward if bit 6 is set,
downward if clear. Vibrato offset = pitch x 15/256 x 2 x amplitude/256.

Jump operands are 16-bit addresses relative to the base word of the song header: the
driver adds `$1A14 - base` (`songAddrDelta`).

### 5.3 Song

In the ROM: `length word`, then a 20-byte header, then track data.

| Header word | Meaning |
|---|---|
| 0 | base: the address of the first track byte as the pointers see it |
| 1-8 | start of tracks 0-7. A pointer equal to word 9 = no track |
| 9 | end: base + size of the track data |

In all 59 songs the base is the low 16 bits of the ROM address of the track data, so the
encoder derives base and end from where it places the song. (One song crosses the
`C4/C5` boundary; the 16-bit addresses simply wrap.)

### 5.4 Sound-effect block

7,168 bytes at ARAM `$2C00`: 256 entries of two pointers (absolute ARAM addresses, 0 =
none), then the sequences, in effect order, padded with `$FF`. 193 effects are defined.
An effect with two pointers plays on two neighbouring voices. A voice sequence may fall
through into the next one (shared tail).

## 6. Asset files (`assets/sound/`, gitignored)

| File | Contents |
|---|---|
| `songs/index.txt` | one line per song id: sequence file and instrument list; then `order` lines: the order of the files in the ROM |
| `songs/song_NN.txt` | one song: `tracks:` line (8 labels, `-` = unused) and the tracks |
| `songs/trailing.txt` | the bytes after the last song, and the fill byte |
| `sfx/index.txt` | block size, fill byte, one line per defined effect |
| `sfx/sfx_NNN.txt` | one effect: `voices:` line (2 labels, `-` = none) and the sequences |
| `sfx/samples.txt`, `sfx/sample_NN.brr` | the boot samples: slot, file, loop offset, tuning, ADSR |
| `instruments.txt`, `samples/inst_NN.brr` | the 33 song instruments: file, loop offset, tuning, ADSR |
| `command_macros.txt`, `echo_presets.txt` | the two 16 x 4 byte tables |
| `*.wav` | previews of the `.brr` files (32 kHz, no loop); never read by the build |

### 6.1 Sequence text

```
; comment
tracks: track0 track1 - - - - - -
track0:
    tempo 155
    instrument 36
    octave 5
    g8 g8 r2 > c4. < ^8
    loop 3
    c16 d16
    loop_end
track0_1:
    ...
    jump track0_1
```

One command per line; notes, `>` and `<` may share a line. Labels are needed only for the
header and for jump targets. `.byte $xx, ...` inserts raw bytes (the extractor uses it for
bytes no track reaches: two stray `end` bytes in the sound-effect block).

### 6.2 Editing rules

- Songs can change size freely: the builder lays the samples and songs out again from
  `Sound_SampleData`, rewrites both pointer tables and every header, and pads to the end of bank
  `$C5` with the fill byte. The build fails if they no longer fit (deleting
  `songs/trailing.txt`'s bytes frees 132).
- A song of more than 4,608 bytes (`$1200`, header included) overwrites the sound-effect
  block in ARAM while it plays (4.3).
- The sound-effect block has a fixed size (`size` in `sfx/index.txt`); the build fails
  if the sequences outgrow it. The ROM has 3 bytes to spare.
- Sample files must be a multiple of 9 bytes (BRR blocks). `loop=` is the byte offset the
  directory's loop pointer gets; for a sample without the loop flag it is unused.
- An instrument list holds at most 16 instruments; `instrument 32 + k` selects entry k.
- The sizes of the driver and the boot blocks are fixed by the ranges in
  `db/assets/sound.txt` and by the loader's pointer lists at `C3:0008` / `C3:0014`
  (65816 code, not built here).

### 6.3 Driver edits

Edit `src/sound/spc/*.s` and run `cli.py build`. The assembler chooses direct-page
operands by value like ca65; see the docstring of `tools/spc700/asm.py` for the syntax.
A driver of a different size needs the manifest range and the 65816 pointer list changed
with it.

### 6.4 The stale bytes at `C5:FF65`

The last song in the ROM (id 3) ends at `C5:FF64`. The 132 bytes after it are sequence
data that no pointer reaches; they end in an `end` command and contain jumps to `$FF14`
and `$FF3F`, addresses inside song 3 (`$FC6C-$FF64`), and their first 9 bytes are the
bytes song 3 ends with before its last jump operand. They read as what was left of an
earlier build of that song that lay slightly further on. They are kept as raw bytes.
