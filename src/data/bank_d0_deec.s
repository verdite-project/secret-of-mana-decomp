; data/bank_d0_deec.s
; D0:DEEC-D1:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export Anim_FrameListPointers, data_D0FFF0

    .incbin "rom/D0DEEC.bin"

Anim_FrameListPointers:
    .incbin "assets/anim/frame_list_ptrs.bin", $0, $20

data_D0FFF0:
    .incbin "assets/anim/frame_list_ptrs.bin", $20, $10
