; data/bank_d3_0000.s
; D3:0000-D3:EA00
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D3"

SpriteFrames_D3:
    .incbin "assets/gfx/frames/D30000.bin"

Pieces_Effects:
    .incbin "assets/anim/pieces_d3.bin"
