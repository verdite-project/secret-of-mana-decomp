; data/bank_dc_0000.s
; DC:0000-DC:F927
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DC"

.export data_DC0000, ScriptedObj_ConstPool, data_DCE800, data_DCF240, data_DCF800, data_DCF801
.export data_DCF802, data_DCF803, data_DCF804, data_DCF806, data_DCF807, data_DCF808, data_DCF80A
.export data_DCF80B, data_DCF80C, data_DCF80E, data_DCF838, data_DCF83D, data_DCF842, data_DCF88F
.export data_DCF899

data_DC0000:
    .incbin "assets/gfx/sprites/DC0000.bin"
    .res 128, $FF

data_DC01C0:
    .incbin "assets/gfx/sprites/DC01C0.bin"

data_DC04C0:
    .incbin "assets/gfx/sprites/DC04C0.bin"
    .res 960, $FF

data_DC0900:
    .incbin "assets/gfx/sprites/DC0900.bin"

data_DC1280:
    .incbin "assets/gfx/sprites/DC1280.bin"

data_DC1880:
    .incbin "assets/gfx/sprites/DC1880.bin"

data_DC2200:
    .incbin "assets/gfx/sprites/DC2200.bin"

data_DC2C80:
    .incbin "assets/gfx/sprites/DC2C80.bin"
    .res 1120, $00

data_DC3580:
    .incbin "assets/gfx/sprites/DC3580.bin"

data_DC4700:
    .incbin "assets/gfx/sprites/DC4700.bin"

data_DC4BC0:
    .incbin "assets/gfx/sprites/DC4BC0.bin"

data_DC5240:
    .incbin "assets/gfx/sprites/DC5240.bin"

data_DC5900:
    .incbin "assets/gfx/sprites/DC5900.bin"

data_DC6100:
    .incbin "assets/gfx/sprites/DC6100.bin"

data_DC6280:
    .incbin "assets/gfx/sprites/DC6280.bin"

data_DC6640:
    .incbin "assets/gfx/sprites/DC6640.bin"

data_DC69C0:
    .incbin "assets/gfx/sprites/DC69C0.bin"

data_DC6BC0:
    .incbin "assets/gfx/sprites/DC6BC0.bin"

data_DC7880:
    .incbin "assets/gfx/sprites/DC7880.bin"
    .res 416, $FF

data_DC7E60:
    .incbin "assets/gfx/bg/DC7E60.bin"

ScriptedObj_ConstPool:
    .incbin "assets/setup/boss_pool.bin"

data_DCE800:
    .incbin "assets/lz/lz_DCE800.lz"
    .incbin "rom/DCF02F.bin"

data_DCF240:
    .incbin "assets/lz/lz_DCF240.lz"
    .incbin "rom/DCF7FA.bin", $0, $6

data_DCF800:
    .incbin "rom/DCF7FA.bin", $6, $1

data_DCF801:
    .incbin "rom/DCF7FA.bin", $7, $1

data_DCF802:
    .incbin "rom/DCF7FA.bin", $8, $1

data_DCF803:
    .incbin "rom/DCF7FA.bin", $9, $1

data_DCF804:
    .incbin "rom/DCF7FA.bin", $A, $2

data_DCF806:
    .incbin "rom/DCF7FA.bin", $C, $1

data_DCF807:
    .incbin "rom/DCF7FA.bin", $D, $1

data_DCF808:
    .incbin "rom/DCF7FA.bin", $E, $2

data_DCF80A:
    .incbin "rom/DCF7FA.bin", $10, $1

data_DCF80B:
    .incbin "rom/DCF7FA.bin", $11, $1

data_DCF80C:
    .incbin "rom/DCF7FA.bin", $12, $2

data_DCF80E:
    .incbin "rom/DCF7FA.bin", $14, $2A

data_DCF838:
    .incbin "rom/DCF7FA.bin", $3E, $5

data_DCF83D:
    .incbin "rom/DCF7FA.bin", $43, $5

data_DCF842:
    .incbin "rom/DCF7FA.bin", $48, $4D

data_DCF88F:
    .incbin "rom/DCF7FA.bin", $95, $A

data_DCF899:
    .incbin "rom/DCF7FA.bin", $9F, $6E
    .res 32, $FF
