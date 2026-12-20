; data/bank_c8_0000.s
; C8:0000-C8:0400
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C8"

.export Map_ScrollPresets, Map_DisplaySettings, SplitScreen_Tables, SplitScreen_Tiles

Map_ScrollPresets:
    .incbin "assets/maps/scroll_presets.bin"
    .res 128, $FF

Map_DisplaySettings:
    .incbin "assets/maps/display_settings.bin"

SplitScreen_Tables:
    .incbin "assets/misc/split_screen.bin", $0, $40

SplitScreen_Tiles:
    .incbin "assets/misc/split_screen.bin", $40, $60
