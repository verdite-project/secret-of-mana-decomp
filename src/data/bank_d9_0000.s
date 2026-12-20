; data/bank_d9_0000.s
; D9:0000-D9:FC00
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D9"

.export Math_SineQuarterBytes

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

Math_SineQuarterBytes:
    .incbin "assets/misc/setup_shapes.bin"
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
