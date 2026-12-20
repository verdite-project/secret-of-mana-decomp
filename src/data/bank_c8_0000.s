; data/bank_c8_0000.s
; C8:0000-C8:E0B0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C8"

.export Map_ScrollPresets, data_C80001, data_C80002, data_C80003, Map_DisplaySettings, data_C80102
.export data_C80104, data_C80105, data_C80107, data_C80340, data_C80400, data_C80401, data_C80441
.export data_C80600, data_C80602, data_C80800, data_C80802, data_C80803, data_C8087B, Pal_Sprites
.export data_C81E6A, Map_NpcPaletteSets, data_C82E01, data_C82E02, data_C82E03, Map_Doors
.export data_C83001, data_C83002, Map_TriggerPointers, Map_FramePointers, data_C85002
.export Map_ObjectPointers, data_C87002

Map_ScrollPresets:
    .incbin "assets/maps/scroll_presets.bin", $0, $1

data_C80001:
    .incbin "assets/maps/scroll_presets.bin", $1, $1

data_C80002:
    .incbin "assets/maps/scroll_presets.bin", $2, $1

data_C80003:
    .incbin "assets/maps/scroll_presets.bin", $3, $7D
    .res 128, $FF

Map_DisplaySettings:
    .incbin "assets/maps/display_settings.bin", $0, $2

data_C80102:
    .incbin "assets/maps/display_settings.bin", $2, $2

data_C80104:
    .incbin "assets/maps/display_settings.bin", $4, $1

data_C80105:
    .incbin "assets/maps/display_settings.bin", $5, $2

data_C80107:
    .incbin "assets/maps/display_settings.bin", $7, $239

data_C80340:
    .incbin "rom/C80340.bin"
    .res 33, $FF

data_C80400:
    .incbin "rom/C80400.bin", $0, $1

data_C80401:
    .incbin "rom/C80400.bin", $1, $40

data_C80441:
    .incbin "rom/C80400.bin", $41, $76
    .res 329, $FF

data_C80600:
    .incbin "rom/C80600.bin", $0, $2

data_C80602:
    .incbin "rom/C80600.bin", $2, $C0
    .res 318, $FF

data_C80800:
    .incbin "rom/C80800.bin", $0, $2

data_C80802:
    .incbin "rom/C80800.bin", $2, $1

data_C80803:
    .incbin "rom/C80800.bin", $3, $78

data_C8087B:
    .incbin "rom/C80800.bin", $7B, $483
    .res 770, $FF

Pal_Sprites:
    .incbin "assets/gfx/sprites/palettes_C81000.bin", $0, $E6A

data_C81E6A:
    .incbin "assets/gfx/sprites/palettes_C81000.bin", $E6A, $F96

Map_NpcPaletteSets:
    .incbin "assets/maps/npc_palette_sets.bin", $0, $1

data_C82E01:
    .incbin "assets/maps/npc_palette_sets.bin", $1, $1

data_C82E02:
    .incbin "assets/maps/npc_palette_sets.bin", $2, $1

data_C82E03:
    .incbin "assets/maps/npc_palette_sets.bin", $3, $1FD

Map_Doors:
    .incbin "assets/maps/doors.bin", $0, $1

data_C83001:
    .incbin "assets/maps/doors.bin", $1, $1

data_C83002:
    .incbin "assets/maps/doors.bin", $2, $FFE

Map_TriggerPointers:
    .incbin "assets/maps/trigger_pointers.bin"

Map_Triggers:
    .incbin "assets/maps/triggers_1.bin"

Map_FramePointers:
    .incbin "assets/maps/frame_pointers.bin", $0, $2

data_C85002:
    .incbin "assets/maps/frame_pointers.bin", $2, $400

Map_Frames:
    .incbin "assets/maps/frames_1.bin"

Map_ObjectPointers:
    .incbin "assets/maps/object_pointers.bin", $0, $2

data_C87002:
    .incbin "assets/maps/object_pointers.bin", $2, $406

Map_Frames_Added:
    .incbin "assets/maps/frames_2.bin"

Map_Triggers_Added:
    .incbin "assets/maps/triggers_2.bin"

Map_Objects:
    .incbin "assets/maps/objects.bin"
