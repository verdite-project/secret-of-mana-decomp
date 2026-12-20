; data/bank_dc_fa8f.s
; DC:FA8F-DD:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DC"

.export data_DCFAFD, data_DCFB0D, data_DCFB1D, data_DCFB2D, data_DCFC32, data_DCFC8E, data_DCFD4A
.export data_DCFE72, Fx_FieldSpawnIntervals, data_DCFF80

    .incbin "rom/DCFA8F.bin", $0, $6E

data_DCFAFD:
    .incbin "rom/DCFA8F.bin", $6E, $10

data_DCFB0D:
    .incbin "rom/DCFA8F.bin", $7E, $10

data_DCFB1D:
    .incbin "rom/DCFA8F.bin", $8E, $10

data_DCFB2D:
    .incbin "rom/DCFA8F.bin", $9E, $B4
    .res 36, $FF
    .incbin "rom/DCFC05.bin", $0, $2D

data_DCFC32:
    .incbin "rom/DCFC05.bin", $2D, $5C

data_DCFC8E:
    .incbin "rom/DCFC05.bin", $89, $BC

data_DCFD4A:
    .incbin "rom/DCFC05.bin", $145, $128

data_DCFE72:
    .incbin "rom/DCFC05.bin", $26D, $18

Fx_FieldSpawnIntervals:
    .incbin "assets/misc/fx_tables.bin"
    .incbin "rom/DCFF2A.bin"

data_DCFF80:
    .incbin "assets/gfx/ui/credits_tiles_DCFF80.bin"
