# Hand-off from the `sound` agent

What `core` and the naming agents need from the audio work. The full write-up is
[`docs/formats/sound.md`](../formats/sound.md); the ranges are in `db/assets/sound.txt`.
Analysis is static only: the driver was not run in an emulator. Outside sources are in
[`docs/sources.md`](../sources.md).

`sound` owns the data from `C3:06C8` to `C5:FFFF` and the SPC700 driver source in
`src/sound/spc/`. The 65816 code and pointer lists at `C3:0000-06C7` belong to `core`;
everything below about that range is a proposal with its evidence.

## 1. Naming the 65816 side

### 1.1 Caller convention

Write the command to `$1E00` and up to three operands to `$1E01-$1E03`, then
`JSL $C30004`. The routine saves B, D, P, A, X, Y, sets B = 0 and D = `$1E00`, clears
`$1E00` when it takes the command, and returns with `RTL`. `JSL $C30000` initialises
(uploads the driver). Callers outside bank `$C3` were not surveyed.

### 1.2 Routines and tables in `C3:0000-06C7`

| Address | Proposed name | Evidence |
|---|---|---|
| `C3:0000` | `Sound_Init` (`JMP $002C`) | entry vector; the target does the IPL upload |
| `C3:0004` | `Sound_Command` (`JMP $0160`) | entry vector; the target reads `$1E00` and dispatches |
| `C3:0008` | `Sound_UploadSources` (6 words, data) | read at `C3:00A4/00AA` as the source of each boot block: `$0748, $2137, $1AE2, $20D5, $2103, $211D` |
| `C3:0014` | `Sound_UploadTargets` (6 words, data) | read at `C3:0086/008D/00EA/00F1` as the ARAM address of each block: `$0200, $2C00, $4800, $1900, $1880, $1800` |
| `C3:0020` | `Sound_TablePointers` (6 words, data) | values `$3D39, $3DF9, $3E5C, $3EE0, $3E9E, $3F22`; no reference found, the code uses long addresses instead |
| `C3:002C` | `Sound_InitBody` | waits for `$BBAA` on `$2140`; warm-start path at `C3:004F` when `$1EF8 == $1E48` and `$1E00 == $F0` (driver already running: end any open transfer, send `$F0`) |
| `C3:007E` | `Sound_UploadDriver` | IPL protocol loop over the 6 blocks (length word, then one byte per handshake on `$2141`), then starts the SPC700 at `$0200` |
| `C3:0160` | `Sound_CommandBody` | pushes the registers, sets D = `$1E00`, B = 0 |
| `C3:0175` | `Sound_Dispatch` | `LDA $00 / STZ $00`; 0 -> exit, `$01` -> play song, `$70-$7F` -> macro, everything else -> send |
| `C3:018D` | `Sound_Exit` | restores the registers, `RTL` |
| `C3:0198` | `Sound_PlaySong` | fade out with `$83`, send `$01`, echo handshakes, song transfer to ARAM `$1A00`, sample cache and compaction, tables to `$1840/$1980/$18C0` |
| `C3:059F` | `Sound_SendCommand` | operands to `$2141-$2143`, command to `$2140`, waits for the echo; on `$F0/$F1` copies the current song to `$1E09-$1E0B` and sets `$1E05 = $FF` |
| `C3:05DF` | keep `sub_C305DF` | no caller found |
| `C3:05F3` | `Sound_ExpandMacro` | copies 4 bytes from `C3:06C8 + (command & 15) * 4` to `$1E00-$1E03` and jumps back to the dispatch |
| `C3:060A` | `Sound_SendEchoPreset` | reads `C3:0708 + preset * 4`, two handshakes; forgets cached samples that lie above the new echo buffer start |
| `C3:067E` | `Sound_ReuploadSfxSequences` | transfers the block at `C3:2137` to ARAM `$2C00` again (called from `C3:020C` when `$1EF3` is set) |

### 1.3 Data labels (already in `db/assets/sound.txt`)

| Address | Label | Contents |
|---|---|---|
| `C3:06C8` | `Sound_CommandMacros` | 16 x 4 bytes, commands `$70-$7F` |
| `C3:0708` | `Sound_EchoPresets` | 16 x 4 bytes: EDL, echo volume, EFB, FIR set |
| `C3:0748` | `Sound_DriverBlock` | length word + SPC700 driver |
| `C3:1AE2` | `Sound_SfxSampleBlock` | length word + boot samples |
| `C3:20D5` | `Sound_SfxDirectoryBlock` | length word + sample directory |
| `C3:2103` | `Sound_StaticAdsrBlock` | length word + ADSR |
| `C3:211D` | `Sound_StaticTuningBlock` | length word + tuning |
| `C3:2137` | `Sound_SfxSequenceBlock` | length word + sound-effect table and sequences |
| `C3:3D39` | `Sound_SongPointers` | 64 x 24-bit |
| `C3:3DF9` | `Sound_SamplePointers` | 33 x 24-bit |
| `C3:3E5C` | `Sound_SampleLoopOffsets` | 33 words |
| `C3:3E9E` | `Sound_SampleTuning` | 33 x 2 bytes |
| `C3:3EE0` | `Sound_SampleAdsr` | 33 x 2 bytes |
| `C3:3F22` | `Sound_SongInstruments` | 67 rows x 16 words |
| `C3:4782` | `Sound_SampleData` | instrument samples (continue in `C4`) |
| `C4:0000` | `Sound_SampleData_C4` | samples to `C4:D33C`, songs from `C4:D33D` |
| `C5:0000` | `Sound_SongData_C5` | songs to `C5:FF64`, 132 stale bytes, `$FF` padding |

### 1.4 RAM: loader direct page at `$1E00`

| Address | Size | Proposed name | Meaning |
|---|---|---|---|
| `$1E00` | 1 | `soundCommand` | command, 0 = none |
| `$1E01` | 3 | `soundOperands` | operands 1-3 |
| `$1E05` | 1 | `soundCurrentSong` | `$FF` = none |
| `$1E06` | 1 | `soundCurrentEcho` | echo preset of the current song |
| `$1E07` | 1 | `soundCurrentVolume` | operand 3 of the current song |
| `$1E09` | 3 | `soundPreviousSong` | song, preset and operand 3 of the song that was replaced or stopped |
| `$1E10` | 1 | `soundXferCounter` | handshake counter (skips 0) |
| `$1E11` | 1 | - | temp |
| `$1E12` | 1 | - | end index |
| `$1E14` | 3 | `soundSrcPtr` | far pointer |
| `$1E17` | 2 | `soundBytesNeeded` | bytes of samples still to load |
| `$1E24` | 1 | - | slot temp |
| `$1E28` | 16 words | `soundSlotInstrument` | instrument cached in each sample slot, 0 = free |
| `$1E48` | 17 words | `soundSlotStart` | ARAM start of each slot; entry n+1 = end of slot n |
| `$1E6A` | 16 words | `soundSlotLength` | |
| `$1E8A` | 16 words | `soundSlotKeep` | slots the new song still needs |
| `$1EAA` | 16 words | `soundWantedInstruments` | instrument list of the new song |
| `$1ECA` | 16 words | `soundLoadList` | instruments to upload |
| `$1EEA` | 1 | - | temp |
| `$1EF0` | 1 | `soundEchoDelay` | EDL in effect |
| `$1EF1` | 2 | `soundEchoBufferStart` | upper limit for samples |
| `$1EF3` | 1 | `soundSfxOverwritten` | the current song is `$1200` bytes or longer |
| `$1EF8` | 2 | `soundSampleBase` | first ARAM address for song samples (`$4DF1`) |
| `$1EFA`, `$1EFB` | 1 + 1 | - | constants 0 and `$C3` |
| `$1F00` | 64 | `soundTuningBuffer` | uploaded to ARAM `$1840` |
| `$1F40` | 128 | `soundDirectoryBuffer` | uploaded to ARAM `$1980` |
| `$1FC0` | 64 | `soundAdsrBuffer` | uploaded to ARAM `$18C0` |

### 1.5 Host commands (values of `$1E00`, for naming callers' constants)

| Value | Meaning | Operands (`$1E01-$1E03`) |
|---|---|---|
| `$01` | play song | 1: song id. 2: high nibble fade length, low nibble echo preset. 3: high nibble start volume, low nibble target volume |
| `$02` | play sound effect | 1: effect id. 2: high nibble pan-fade length, low nibble 0 = do not restart while playing. 3: high nibble start pan, low nibble end pan (0 = centre) |
| `$10-$12` | built-in sound effects 0-2 | |
| `$70-$7F` | macro n (`Sound_CommandMacros`); all 16 in the ROM are "play song n, preset 8, volume 15" | |
| `$80` | music volume | 1: high nibble fade length, low nibble volume |
| `$83` | music volume, fade progress reported on port 1 | as `$80` |
| `$86` | tempo scale | 1: high nibble fade length, low nibble speed (0 or 8 normal, 1-7 faster, 9-15 slower) |
| `$89` | pitch scale | as `$86` |
| `$F0`, `$F1`, `$F2` | stop everything / music / sound effects | |
| `$F3`, `$F4` | stereo / mono | |
| `$F5` | mute voices | 1: voice bits |
| `$F6`, `$F7` | pause / resume | |
| `$F8`, `$F9`, `$FA` | fast-forward on / on / off | |
| `$FB` | signal (sequence command `jump_on_signal`) | |
| `$FC` | swap sound-effect sides | 1: 0 = normal |
| `$FE` | data transfer | |
| `$FF` | level meter on | `$FE $FD $FC` (anything else: off) |

`$81`, `$82`, `$84`, `$85`, `$87`, `$88`, `$8A-$8F`, `$FD` reach empty table entries in the
driver; `$03-$0F`, `$13-$6F`, `$90-$EF` are ignored by it.

## 2. For `core`: relocation list

Every reference from `C3:0000-06C7` into the audio data. Until these are symbolic, each
range in `db/assets/sound.txt` has to keep its address and size.

### 2.1 Long-address operands

| Instruction at | Operand | Should be |
|---|---|---|
| `C3:0086`, `C3:00EA` | `$C30014` (`,X` at `00EA`) | `Sound_UploadTargets` |
| `C3:008D`, `C3:00F1` | `$C30015` | `Sound_UploadTargets+1` |
| `C3:00A4` | `$C30008,X` | `Sound_UploadSources` |
| `C3:00AA` | `$C30009,X` | `Sound_UploadSources+1` |
| `C3:012E` | `$C31AE2` | `Sound_SfxSampleBlock` (its length word) |
| `C3:0230`, `C3:0236`, `C3:023C` | `$C33D39/3A/3B,X` | `Sound_SongPointers`, `+1`, `+2` |
| `C3:02B6` | `$C33F22,X` | `Sound_SongInstruments` |
| `C3:0304`, `C3:030A`, `C3:0310` | `$C33DF9/FA/FB,X` | `Sound_SamplePointers`, `+1`, `+2` |
| `C3:044E`, `C3:0454`, `C3:045A` | `$C33DF9/FA/FB,X` | `Sound_SamplePointers`, `+1`, `+2` |
| `C3:04F6` | `$C33E9E,X` | `Sound_SampleTuning` |
| `C3:050A` | `$C33E5C,X` | `Sound_SampleLoopOffsets` |
| `C3:0514` | `$C33EE0,X` | `Sound_SampleAdsr` |
| `C3:05FB` | `$C306CA,X` | `Sound_CommandMacros+2` |
| `C3:0601` | `$C306C8,X` | `Sound_CommandMacros` |
| `C3:0618`, `C3:0651`, `C3:0663`, `C3:066A` | `$C30708/09/0A/0B,X` | `Sound_EchoPresets`, `+1`, `+2`, `+3` |
| `C3:0695`, `C3:069B` | `$C32137`, `$C32138` | `Sound_SfxSequenceBlock`, `+1` (length word) |
| `C3:06A1`, `C3:06A8` | `$C32139,X`, `$C3213A,X` | `Sound_SfxSequenceBlock+2`, `+3` (data) |

### 2.2 Pointer lists (data words inside `C3:0000-06C7`)

| Address | Words | Should be |
|---|---|---|
| `C3:0008` | `$0748, $2137, $1AE2, $20D5, $2103, $211D` | `.addr Sound_DriverBlock, Sound_SfxSequenceBlock, Sound_SfxSampleBlock, Sound_SfxDirectoryBlock, Sound_StaticAdsrBlock, Sound_StaticTuningBlock` |
| `C3:0014` | `$0200, $2C00, $4800, $1900, $1880, $1800` | ARAM addresses, not ROM: constants (they match the `.org` of the driver and `ram.inc` in `src/sound/spc/`) |
| `C3:0020` | `$3D39, $3DF9, $3E5C, $3EE0, $3E9E, $3F22` | `.addr Sound_SongPointers, Sound_SamplePointers, Sound_SampleLoopOffsets, Sound_SampleAdsr, Sound_SampleTuning, Sound_SongInstruments` |

Entry i of `C3:0008` is uploaded to entry i of `C3:0014`. The bank byte of the source
pointers is the immediate `#$C3` at `C3:00B0` (`^Sound_DriverBlock`). The `#$C3` at
`C3:0146` is stored to `$1EFB` (with `$1EFA` = 0) and read by `sub_C305DF`.

The pointer tables that live inside the audio ranges (`Sound_SongPointers`,
`Sound_SamplePointers`, the sound-effect table, the song headers) are rebuilt by
`tools/formats/sound/cli.py build` from the layout it computes; `core` has nothing to do
for them.

### 2.3 Immediates tied to the ARAM layout (not ROM addresses)

Listed so they get names rather than being mistaken for ROM offsets.

| Instruction at | Value | Meaning |
|---|---|---|
| `C3:0106` | `#$0200` | SPC700 start address after the upload (driver: `Driver_Reset`, the `.org` of `driver.s`) |
| `C3:0133` | `#$4800` | ARAM address of the boot samples; `$1EF8` = this + their length |
| `C3:0158`, `C3:0631` | `#$FA` | high byte of the end of the echo buffer (driver: `ECHO_BUFFER_END`) |
| `C3:020F` | `#$1A00` | ARAM address a song is loaded to (driver: `songHeader`) |
| `C3:025D` | `#$1200` | song size from which `$1EF3` is set (`$1A00 + $1200 = $2C00`, the sound-effect table) |
| `C3:052C`, `C3:054E`, `C3:0570` | `#$1840`, `#$1980`, `#$18C0` | ARAM targets of the per-song tuning, directory and ADSR tables (slot `$20` of `instrumentTuning`, `sampleDirectory`, `instrumentAdsr`) |
| `C3:0681` | `#$2C00` | ARAM address of the sound-effect block (driver: `sfxTable`) |
| `C3:04D0`, `C3:04D5`, `C3:04DA`, `C3:0527` | `#$1F00`, `#$1F40`, `#$1FC0`, `#$1F00` | the three table buffers in WRAM (section 1.4); at `C3:0527` as the direct page for their upload |

## 3. Build prerequisite and caveats

- `db/assets/sound.txt` has `!build {python} tools/formats/sound/cli.py build --build-dir {build}`.
  It assembles `src/sound/spc/driver.s` and encodes `assets/sound/` into
  `{build}/assets/sound/*.bin` (17 files), silently.
- **Fresh checkout:** if `assets/sound/` is missing or empty, `build` extracts it from
  `baserom.sfc` first (without `.wav` previews; into a private directory that is renamed
  into place, so concurrent builds are safe). An existing `assets/sound/` is never
  rewritten; to start over, delete it or run `cli.py extract`. This is the one case where
  the build step writes outside `{build}`.
- `python tools/formats/sound/cli.py verify` is the proof: it extracts into
  `build/sound/verify/`, builds from that copy and compares all 17 ranges with the ROM
  (194,872 bytes, `C3:06C8-C5:FFFF`).
- Every manifest range has a fixed address and size. Songs and samples may change size
  inside `C3:4782-C5:FFFF` (the builder lays them out again and rewrites the pointer
  tables and song headers); a driver, boot block or table of a different size needs
  section 2 done first.
- `src/sound/spc/*.s` is what the build assembles. The files were generated from
  `tools/formats/sound/driver.map` (`cli.py gen-driver`); running that again overwrites
  hand edits unless the map is kept in step.
- A full `tools/build.py` run with this manifest was not exercised by `sound`; only the
  manifest command itself was run and its outputs compared.
- Songs and sound effects are numbered, not named: titles need game-side evidence of
  which id is played where (callers of `Sound_Command` with `$01` / `$02`).
- The `.wav` previews are for listening only and were not checked against hardware.
