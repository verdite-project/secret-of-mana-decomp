; data/bank_d0_deec.s
; D0:DEEC-D1:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export Gfx_CasterTiles, Anim_FrameListPointers

    .incbin "rom/D0DEEC.bin"

Gfx_CasterTiles:
    .incbin "assets/gfx/sprites/caster_D0DF00.bin"

Anim_FrameListPointers:
    .incbin "assets/anim/frame_list_ptrs.bin"
