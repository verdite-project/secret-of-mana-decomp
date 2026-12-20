; data/bank_d0_defb.s
; D0:DEFB-D1:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export Gfx_CasterTiles, Anim_FrameListPointers

    .incbin "rom/D0DEFB.bin"

Gfx_CasterTiles:
    .incbin "assets/gfx/sprites/caster_D0DF00.bin"

Anim_FrameListPointers:
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists+512)
    .addr .loword(Anim_CharFrameLists+1024)
    .addr .loword(Anim_CharFrameLists+1536)
    .addr .loword(Anim_CharFrameLists+2048)
    .addr .loword(Anim_CharFrameLists+2560)
    .addr .loword(Anim_CharFrameLists+3072)
    .addr .loword(Anim_CharFrameLists+3584)
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists+3072)
    .addr .loword(Anim_CharFrameLists+3072)
