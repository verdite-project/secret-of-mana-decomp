; data/bank_d9_0000.s
; D9:0000-D9:FC00
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D9"

.export data_D97DE0, data_D97EE0, data_D97EE5, data_D97EE6, data_D97F09, data_D97F0A, data_D97F2D
.export data_D97F31, data_D97F35

data_D90000:
    .incbin "assets/gfx/sprites/D90000.bin"

data_D90500:
    .incbin "assets/gfx/sprites/D90500.bin"

data_D91740:
    .incbin "assets/gfx/sprites/D91740.bin"

data_D91DC0:
    .incbin "assets/gfx/sprites/D91DC0.bin"

data_D93140:
    .incbin "assets/gfx/sprites/D93140.bin"

data_D94D00:
    .incbin "assets/gfx/sprites/D94D00.bin"

data_D95FC0:
    .incbin "assets/gfx/sprites/D95FC0.bin"

data_D96540:
    .incbin "assets/gfx/sprites/D96540.bin"

data_D96FC0:
    .incbin "assets/gfx/sprites/D96FC0.bin"

data_D97400:
    .incbin "assets/gfx/sprites/D97400.bin"

data_D97840:
    .incbin "assets/gfx/sprites/D97840.bin"
    .res 64, $00

data_D97DE0:
    .res 1, $00
    .incbin "rom/D97DE1.bin", $0, $FF

data_D97EE0:
    .incbin "rom/D97DE1.bin", $FF, $5

data_D97EE5:
    .incbin "rom/D97DE1.bin", $104, $1

data_D97EE6:
    .incbin "rom/D97DE1.bin", $105, $23

data_D97F09:
    .incbin "rom/D97DE1.bin", $128, $1

data_D97F0A:
    .incbin "rom/D97DE1.bin", $129, $23

data_D97F2D:
    .incbin "rom/D97DE1.bin", $14C, $4

data_D97F31:
    .incbin "rom/D97DE1.bin", $150, $4

data_D97F35:
    .incbin "rom/D97DE1.bin", $154, $9A
    .res 49, $00

data_D98000:
    .incbin "assets/gfx/sprites/D98000.bin"

data_D98EC0:
    .incbin "assets/gfx/sprites/D98EC0.bin"

data_D99B00:
    .incbin "assets/gfx/sprites/D99B00.bin"

data_D99E80:
    .incbin "assets/gfx/sprites/D99E80.bin"

data_D9A880:
    .incbin "assets/gfx/sprites/D9A880.bin"

data_D9B480:
    .incbin "assets/gfx/sprites/D9B480.bin"

data_D9B880:
    .incbin "assets/gfx/sprites/D9B880.bin"

data_D9D3C0:
    .incbin "assets/gfx/sprites/D9D3C0.bin"

data_D9E580:
    .incbin "assets/gfx/sprites/D9E580.bin"

data_D9F680:
    .incbin "assets/gfx/sprites/D9F680.bin"

data_D9F700:
    .incbin "assets/gfx/sprites/D9F700.bin"
    .res 96, $00
