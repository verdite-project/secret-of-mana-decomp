; data/bank_c6_46ea.s
; C6:46EA-C7:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C6"

.export data_C646EA, data_C64780, data_C67400, data_C67520, data_C675B0, data_C67600, data_C67780
.export data_C67781, data_C67782, Map_SpotsC00, Map_SpotsD00, data_C67C82, data_C67D80
.export WorldMap_RowBanks, WorldMap_RowPointers

data_C646EA:
    .incbin "rom/C646EA.bin", $0, $96

data_C64780:
    .incbin "rom/C646EA.bin", $96, $F80
    .res 35, $00
    .incbin "rom/C65723.bin"
    .res 78, $00
    .incbin "rom/C65B41.bin"
    .res 283, $00
    .incbin "rom/C65E00.bin"
    .res 127, $00
    .incbin "rom/C65F70.bin"
    .res 261, $00
    .incbin "rom/C66166.bin"
    .res 255, $00
    .incbin "rom/C66356.bin"
    .res 416, $00
    .incbin "rom/C665C7.bin"
    .res 80, $00
    .incbin "rom/C66708.bin"
    .res 33, $00
    .incbin "rom/C66906.bin"

data_C66C00:
    .incbin "assets/gfx/world/C66C00.bin"

data_C67400:
    .res 33, $FF
    .incbin "rom/C67421.bin", $0, $FF

data_C67520:
    .incbin "rom/C67421.bin", $FF, $90

data_C675B0:
    .incbin "assets/gfx/world/C675B0.bin"
    .incbin "rom/C675D0.bin", $0, $30

data_C67600:
    .incbin "rom/C675D0.bin", $30, $180

data_C67780:
    .incbin "rom/C675D0.bin", $1B0, $1

data_C67781:
    .incbin "rom/C675D0.bin", $1B1, $1

data_C67782:
    .incbin "rom/C675D0.bin", $1B2, $2FE

Map_SpotsC00:
    .incbin "assets/maps/world_spots_1.bin"

Map_SpotsD00:
    .incbin "assets/maps/world_spots_2.bin", $0, $2

data_C67C82:
    .incbin "assets/maps/world_spots_2.bin", $2, $BE
    .incbin "rom/C67D40.bin", $0, $40

data_C67D80:
    .incbin "rom/C67D40.bin", $40, $80

Pal_World:
    .incbin "assets/gfx/world/palette.bin"

WorldMap_RowBanks:
    .incbin "assets/maps/world_row_banks.bin"

WorldMap_RowPointers:
    .incbin "assets/maps/world_row_pointers.bin"

WorldMap_Rows:
    .incbin "assets/maps/world_rows_C6.bin"
