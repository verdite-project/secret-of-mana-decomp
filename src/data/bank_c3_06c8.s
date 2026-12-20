; data/bank_c3_06c8.s
; C3:06C8-C4:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C3_2"

.export Sound_CommandMacros, Sound_EchoPresets, Sound_DriverBlock, Sound_SfxSampleBlock
.export Sound_SfxDirectoryBlock, Sound_StaticAdsrBlock, Sound_StaticTuningBlock
.export Sound_SfxSequenceBlock, Sound_SongPointers, Sound_SamplePointers, Sound_SampleLoopOffsets
.export Sound_SampleTuning, Sound_SampleAdsr, Sound_SongInstruments

Sound_CommandMacros:
    .incbin "assets/sound/command_macros.bin"

Sound_EchoPresets:
    .incbin "assets/sound/echo_presets.bin"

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
    .incbin "assets/sound/sfx_seq.bin"

Sound_SongPointers:
    .faraddr Sound_SampleData_C4+54077
    .faraddr Sound_SongData_C5+3907
    .faraddr Sound_SongData_C5+38463
    .faraddr Sound_SongData_C5+64598
    .faraddr Sound_SampleData_C4+61560
    .faraddr Sound_SampleData_C4+64996
    .faraddr Sound_SongData_C5+1720
    .faraddr Sound_SongData_C5+2635
    .faraddr Sound_SongData_C5+2915
    .faraddr Sound_SampleData_C4+55215
    .faraddr Sound_SongData_C5+8127
    .faraddr Sound_SongData_C5+8922
    .faraddr Sound_SongData_C5+12067
    .faraddr Sound_SongData_C5+14283
    .faraddr Sound_SongData_C5+16921
    .faraddr Sound_SongData_C5+18278
    .faraddr Sound_SongData_C5+19425
    .faraddr Sound_SongData_C5+21370
    .faraddr Sound_SongData_C5+23173
    .faraddr Sound_SongData_C5+23652
    .faraddr Sound_SampleData_C4+57083
    .faraddr Sound_SampleData_C4+59309
    .faraddr Sound_SongData_C5+26354
    .faraddr Sound_SongData_C5+27443
    .faraddr Sound_SongData_C5+27718
    .faraddr Sound_SongData_C5+27902
    .faraddr Sound_SongData_C5+28050
    .faraddr Sound_SongData_C5+28482
    .faraddr Sound_SongData_C5+41597
    .faraddr Sound_SongData_C5+29010
    .faraddr Sound_SongData_C5+29738
    .faraddr Sound_SongData_C5+29955
    .faraddr Sound_SongData_C5+31463
    .faraddr Sound_SongData_C5+33097
    .faraddr Sound_SongData_C5+41284
    .faraddr Sound_SongData_C5+33806
    .faraddr Sound_SongData_C5+33233
    .faraddr Sound_SongData_C5+34076
    .faraddr Sound_SongData_C5+36298
    .faraddr Sound_SongData_C5+39742
    .faraddr Sound_SongData_C5+44032
    .faraddr Sound_SongData_C5+40682
    .faraddr Sound_SongData_C5+43020
    .faraddr Sound_SongData_C5+44360
    .faraddr Sound_SongData_C5+44693
    .faraddr Sound_SongData_C5+47083
    .faraddr Sound_SongData_C5+47192
    .faraddr Sound_SongData_C5+47401
    .faraddr Sound_SongData_C5+47619
    .faraddr Sound_SongData_C5+47824
    .faraddr Sound_SongData_C5+50608
    .faraddr Sound_SongData_C5+50269
    .faraddr Sound_SongData_C5+57264
    .faraddr Sound_SongData_C5+57627
    .faraddr Sound_SongData_C5+57829
    .faraddr Sound_SongData_C5+58978
    .faraddr Sound_SongData_C5+59618
    .faraddr Sound_SongData_C5+59896
    .faraddr Sound_SongData_C5+63840
    .faraddr Sound_SongData_C5+59618
    .faraddr Sound_SongData_C5+59618
    .faraddr Sound_SongData_C5+59618
    .faraddr Sound_SongData_C5+59618
    .faraddr Sound_SongData_C5+59618

Sound_SamplePointers:
    .faraddr Sound_SampleData
    .faraddr Sound_SampleData+1766
    .faraddr Sound_SampleData+3010
    .faraddr Sound_SampleData+3894
    .faraddr Sound_SampleData+6668
    .faraddr Sound_SampleData+10072
    .faraddr Sound_SampleData+13449
    .faraddr Sound_SampleData+13892
    .faraddr Sound_SampleData+14929
    .faraddr Sound_SampleData+18963
    .faraddr Sound_SampleData+22880
    .faraddr Sound_SampleData+29452
    .faraddr Sound_SampleData+33468
    .faraddr Sound_SampleData+34073
    .faraddr Sound_SampleData+34822
    .faraddr Sound_SampleData+39945
    .faraddr Sound_SampleData+43961
    .faraddr Sound_SampleData+44341
    .faraddr Sound_SampleData+46152
    .faraddr Sound_SampleData_C4+5638
    .faraddr Sound_SampleData_C4+7845
    .faraddr Sound_SampleData_C4+8972
    .faraddr Sound_SampleData_C4+14599
    .faraddr Sound_SampleData_C4+16284
    .faraddr Sound_SampleData_C4+18419
    .faraddr Sound_SampleData_C4+22921
    .faraddr Sound_SampleData_C4+25173
    .faraddr Sound_SampleData_C4+27875
    .faraddr Sound_SampleData_C4+36373
    .faraddr Sound_SampleData_C4+38220
    .faraddr Sound_SampleData_C4+40922
    .faraddr Sound_SampleData_C4+45145
    .faraddr Sound_SampleData_C4+48009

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
