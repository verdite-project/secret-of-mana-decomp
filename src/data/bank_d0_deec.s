; data/bank_d0_deec.s
; D0:DEEC-D1:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export data_D0DF00, Anim_FrameListPointers

    .incbin "rom/D0DEEC.bin", $0, $14

data_D0DF00:
    .incbin "rom/D0DEEC.bin", $14, $20D0

Anim_FrameListPointers:
    .incbin "assets/anim/frame_list_ptrs.bin"
