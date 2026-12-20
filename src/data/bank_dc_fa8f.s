; data/bank_dc_fa8f.s
; DC:FA8F-DD:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DC"

.export data_DCFC8E, Fx_FieldSpawnIntervals, data_DCFF80

    .incbin "rom/DCFA8F.bin"
    .res 36, $FF
    .incbin "rom/DCFC05.bin", $0, $89

data_DCFC8E:
    .incbin "rom/DCFC05.bin", $89, $1FC

Fx_FieldSpawnIntervals:
    .incbin "assets/misc/fx_tables.bin"
    .incbin "rom/DCFF2A.bin"

data_DCFF80:
    .incbin "assets/gfx/ui/credits_tiles_DCFF80.bin"
