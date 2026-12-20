; data/bank_d9_fe12.s
; D9:FE12-DA:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D9"

.export RingMenu_SettingStatusMasks, Shop_Messages, data_D9FE2D, data_D9FE49, data_D9FE65
.export data_D9FE7E, data_D9FE96, data_D9FEB5, data_D9FED1, data_D9FEEC, RingMenu_SpiritPulseColours
.export Gfx_DebugHexFont

RingMenu_SettingStatusMasks:
    .incbin "assets/misc/ring_messages.bin", $0, $E

Shop_Messages:
    .incbin "assets/misc/ring_messages.bin", $E, $D

data_D9FE2D:
    .incbin "assets/misc/ring_messages.bin", $1B, $1C

data_D9FE49:
    .incbin "assets/misc/ring_messages.bin", $37, $1C

data_D9FE65:
    .incbin "assets/misc/ring_messages.bin", $53, $19

data_D9FE7E:
    .incbin "assets/misc/ring_messages.bin", $6C, $18

data_D9FE96:
    .incbin "assets/misc/ring_messages.bin", $84, $1F

data_D9FEB5:
    .incbin "assets/misc/ring_messages.bin", $A3, $1C

data_D9FED1:
    .incbin "assets/misc/ring_messages.bin", $BF, $1B

data_D9FEEC:
    .incbin "assets/misc/ring_messages.bin", $DA, $8

RingMenu_SpiritPulseColours:
    .incbin "assets/misc/ring_messages.bin", $E2, $14

Gfx_DebugHexFont:
    .incbin "assets/gfx/ui/debug_hexfont_D9FF08.bin"
