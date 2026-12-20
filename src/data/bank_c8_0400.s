; data/bank_c8_0400.s
; C8:0400-C8:0800
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C8_2"

.export TileAnim_Sets, TileAnim_Entries, TileAnim2_FramePtrs

TileAnim_Sets:
    .incbin "assets/misc/tile_anim_sets.bin", $0, $41

TileAnim_Entries:
    .incbin "assets/misc/tile_anim_sets.bin", $41, $76
    .res 329, $FF

; 65 words: start of each generated tile animation's frames in TileAnim2_Frames. TileAnim2_Setup
; reads entry n and entry n + 1 (the second read names C8:0602 directly, hence data_C80602).
TileAnim2_FramePtrs:
    .addr .loword(TileAnim2_Frames)
    .addr .loword(TileAnim2_Frames+6)
    .addr .loword(TileAnim2_Frames+10)
    .addr .loword(TileAnim2_Frames+18)
    .addr .loword(TileAnim2_Frames+18)
    .addr .loword(TileAnim2_Frames+18)
    .addr .loword(TileAnim2_Frames+22)
    .addr .loword(TileAnim2_Frames+22)
    .addr .loword(TileAnim2_Frames+22)
    .addr .loword(TileAnim2_Frames+22)
    .addr .loword(TileAnim2_Frames+22)
    .addr .loword(TileAnim2_Frames+22)
    .addr .loword(TileAnim2_Frames+22)
    .addr .loword(TileAnim2_Frames+22)
    .addr .loword(TileAnim2_Frames+22)
    .addr .loword(TileAnim2_Frames+26)
    .addr .loword(TileAnim2_Frames+30)
    .addr .loword(TileAnim2_Frames+30)
    .addr .loword(TileAnim2_Frames+30)
    .addr .loword(TileAnim2_Frames+30)
    .addr .loword(TileAnim2_Frames+30)
    .addr .loword(TileAnim2_Frames+30)
    .addr .loword(TileAnim2_Frames+30)
    .addr .loword(TileAnim2_Frames+42)
    .addr .loword(TileAnim2_Frames+54)
    .addr .loword(TileAnim2_Frames+54)
    .addr .loword(TileAnim2_Frames+54)
    .addr .loword(TileAnim2_Frames+60)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)
    .addr .loword(TileAnim2_Frames+62)

TileAnim2_Frames:
    .incbin "assets/misc/tile_anim2_frames.bin"
    .res 318, $FF
