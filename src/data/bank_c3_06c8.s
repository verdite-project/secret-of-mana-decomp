; data/bank_c3_06c8.s
; C3:06C8-C4:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C3"

.export Sound_CommandMacros, data_C306CA, Sound_EchoPresets, data_C30709, data_C3070A, data_C3070B
.export Sound_DriverBlock, Sound_SfxSampleBlock, Sound_SfxDirectoryBlock, Sound_StaticAdsrBlock
.export Sound_StaticTuningBlock, Sound_SfxSequenceBlock, data_C32138, data_C32139, data_C3213A
.export Sound_SongPointers, data_C33D3A, data_C33D3B, Sound_SamplePointers, data_C33DFA, data_C33DFB
.export Sound_SampleLoopOffsets, Sound_SampleTuning, Sound_SampleAdsr, Sound_SongInstruments

Sound_CommandMacros:
    .incbin "assets/sound/command_macros.bin", $0, $2

data_C306CA:
    .incbin "assets/sound/command_macros.bin", $2, $3E

Sound_EchoPresets:
    .incbin "assets/sound/echo_presets.bin", $0, $1

data_C30709:
    .incbin "assets/sound/echo_presets.bin", $1, $1

data_C3070A:
    .incbin "assets/sound/echo_presets.bin", $2, $1

data_C3070B:
    .incbin "assets/sound/echo_presets.bin", $3, $3D

Sound_DriverBlock:
    .incbin "assets/sound/driver.bin"

Sound_SfxSampleBlock:
    .incbin "assets/sound/sfx_brr.bin"

Sound_SfxDirectoryBlock:
    .incbin "assets/sound/sfx_dir.bin"

Sound_StaticAdsrBlock:
    .incbin "assets/sound/static_adsr.bin"

Sound_StaticTuningBlock:
    .incbin "assets/sound/static_tuning.bin"

Sound_SfxSequenceBlock:
    .incbin "assets/sound/sfx_seq.bin", $0, $1

data_C32138:
    .incbin "assets/sound/sfx_seq.bin", $1, $1

data_C32139:
    .incbin "assets/sound/sfx_seq.bin", $2, $1

data_C3213A:
    .incbin "assets/sound/sfx_seq.bin", $3, $1BFF

Sound_SongPointers:
    .incbin "assets/sound/song_pointers.bin", $0, $1

data_C33D3A:
    .incbin "assets/sound/song_pointers.bin", $1, $1

data_C33D3B:
    .incbin "assets/sound/song_pointers.bin", $2, $BE

Sound_SamplePointers:
    .incbin "assets/sound/sample_pointers.bin", $0, $1

data_C33DFA:
    .incbin "assets/sound/sample_pointers.bin", $1, $1

data_C33DFB:
    .incbin "assets/sound/sample_pointers.bin", $2, $61

Sound_SampleLoopOffsets:
    .incbin "assets/sound/sample_loops.bin"

Sound_SampleTuning:
    .incbin "assets/sound/sample_tuning.bin"

Sound_SampleAdsr:
    .incbin "assets/sound/sample_adsr.bin"

Sound_SongInstruments:
    .incbin "assets/sound/song_instruments.bin"

Sound_SampleData:
    .incbin "assets/sound/bulk_C3.bin"
