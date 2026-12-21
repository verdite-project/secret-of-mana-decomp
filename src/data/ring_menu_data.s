; data/ring_menu_data.s
; D9:FE12-DA:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D9"

.export RingMenu_SettingStatusMasks, Shop_Messages, ShopMsg_NoGold, ShopMsg_NoRoom, ShopMsg_Sell
.export ShopMsg_Forge, ShopMsg_ForgeNoGold, ShopMsg_ForgeNoOrb, ShopMsg_ForgeMaxed, ShopMsg_Confirm
.export RingMenu_SpiritPulseColours, Gfx_DebugHexFont

RingMenu_SettingStatusMasks:
    .incbin "assets/misc/ring_messages.bin", $0, $E

Shop_Messages:
    .incbin "assets/misc/ring_messages.bin", $E, $D

ShopMsg_NoGold:
    .incbin "assets/misc/ring_messages.bin", $1B, $1C

ShopMsg_NoRoom:
    .incbin "assets/misc/ring_messages.bin", $37, $1C

ShopMsg_Sell:
    .incbin "assets/misc/ring_messages.bin", $53, $19

ShopMsg_Forge:
    .incbin "assets/misc/ring_messages.bin", $6C, $18

ShopMsg_ForgeNoGold:
    .incbin "assets/misc/ring_messages.bin", $84, $1F

ShopMsg_ForgeNoOrb:
    .incbin "assets/misc/ring_messages.bin", $A3, $1C

ShopMsg_ForgeMaxed:
    .incbin "assets/misc/ring_messages.bin", $BF, $1B

ShopMsg_Confirm:
    .incbin "assets/misc/ring_messages.bin", $DA, $8

RingMenu_SpiritPulseColours:
    .incbin "assets/misc/ring_messages.bin", $E2, $14

Gfx_DebugHexFont:
    .incbin "assets/gfx/ui/debug_hexfont_D9FF08.bin"
    .incbin "rom/D9FFDF.bin"
    ; bytes, 32 bytes: not listed (see docs/database.md, "Data")
    .incbin "rom/D9FFE0.bin"
