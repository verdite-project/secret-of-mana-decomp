; data/bank_d8_0000.s
; D8:0000-D9:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D8"

.export data_D80000, data_D80004, Shop_Data, data_D8FB82, data_D8FB84, data_D8FB86, data_D8FB88
.export data_D8FD60, data_D8FD62, data_D8FD70, RingMenu_Entries, data_D8FF16, RingMenu_Angles

data_D80000:
    .incbin "assets/gfx/sprites/D80000.bin", $0, $4

data_D80004:
    .incbin "assets/gfx/sprites/D80000.bin", $4, $53C

data_D80540:
    .incbin "assets/gfx/sprites/D80540.bin"

data_D80C80:
    .incbin "assets/gfx/sprites/D80C80.bin"

data_D81240:
    .incbin "assets/gfx/sprites/D81240.bin"

data_D81800:
    .incbin "assets/gfx/sprites/D81800.bin"

data_D81B80:
    .incbin "assets/gfx/sprites/D81B80.bin"

data_D82540:
    .incbin "assets/gfx/sprites/D82540.bin"

data_D82E00:
    .incbin "assets/gfx/sprites/D82E00.bin"

data_D83A40:
    .incbin "assets/gfx/sprites/D83A40.bin"

data_D84300:
    .incbin "assets/gfx/sprites/D84300.bin"

data_D84B80:
    .incbin "assets/gfx/sprites/D84B80.bin"

data_D85180:
    .incbin "assets/gfx/sprites/D85180.bin"

data_D85640:
    .incbin "assets/gfx/sprites/D85640.bin"

data_D85D40:
    .incbin "assets/gfx/sprites/D85D40.bin"

data_D86540:
    .incbin "assets/gfx/sprites/D86540.bin"
    .res 480, $00

data_D877E0:
    .incbin "assets/lz/lz_D877E0.lz"
    .res 734, $00

data_D88000:
    .incbin "assets/gfx/sprites/D88000.bin"

data_D88B00:
    .incbin "assets/gfx/sprites/D88B00.bin"

data_D893C0:
    .incbin "assets/gfx/sprites/D893C0.bin"

data_D89BC0:
    .incbin "assets/gfx/sprites/D89BC0.bin"

data_D8AC00:
    .incbin "assets/gfx/sprites/D8AC00.bin"

data_D8B180:
    .incbin "assets/gfx/sprites/D8B180.bin"

data_D8BAC0:
    .incbin "assets/gfx/sprites/D8BAC0.bin"

data_D8C6C0:
    .incbin "assets/gfx/sprites/D8C6C0.bin"

data_D8E040:
    .incbin "assets/gfx/sprites/D8E040.bin"

data_D8EE00:
    .incbin "assets/gfx/sprites/D8EE00.bin"

data_D8F900:
    .incbin "assets/gfx/sprites/D8F900.bin"

Shop_Data:
    .incbin "assets/tables/shops.bin", $0, $2

data_D8FB82:
    .incbin "assets/tables/shops.bin", $2, $2

data_D8FB84:
    .incbin "assets/tables/shops.bin", $4, $2

data_D8FB86:
    .incbin "assets/tables/shops.bin", $6, $2

data_D8FB88:
    .incbin "assets/tables/shops.bin", $8, $185
    .res 83, $00

data_D8FD60:
    .incbin "assets/tables/ring_offsets.bin", $0, $2

data_D8FD62:
    .incbin "assets/tables/ring_offsets.bin", $2, $E

data_D8FD70:
    .incbin "assets/tables/ring_groups.bin"

RingMenu_Entries:
    .incbin "assets/tables/ring_entries.bin"

data_D8FF16:
    .incbin "rom/D8FF16.bin"

RingMenu_Angles:
    .incbin "assets/tables/ring_angles.bin"
    .res 52, $00
