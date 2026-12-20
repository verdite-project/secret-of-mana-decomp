; data/bank_d9_fe12.s
; D9:FE12-DA:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D9"

.export RingMenu_SettingStatusMasks, Gfx_DebugHexFont

RingMenu_SettingStatusMasks:
    .incbin "assets/misc/ring_messages.bin"

Gfx_DebugHexFont:
    .incbin "assets/gfx/ui/unused_hexfont_D9FF08.bin"
