; data/caster_tiles.s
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
    .addr .loword(FrameList_Set1)
    .addr .loword(FrameList_Set2)
    .addr .loword(FrameList_Set3)
    .addr .loword(FrameList_Set4)
    .addr .loword(FrameList_Set5)
    .addr .loword(FrameList_Set6)
    .addr .loword(FrameList_Set7)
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
    .addr .loword(FrameList_Set6)
    .addr .loword(FrameList_Set6)
