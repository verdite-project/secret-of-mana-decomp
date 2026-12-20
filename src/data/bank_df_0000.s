; data/bank_df_0000.s
; DF:0000-E0:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DF"

.export data_DF6000, data_DFE7E0

data_DF0000:
    .incbin "assets/gfx/bg/DF0000.bin"
    .res 192, $FF

data_DF6000:
    .incbin "assets/gfx/bg/DF6000_3bpp.bin"
    .res 8, $00

data_DF67A0:
    .incbin "assets/gfx/bg/DF67A0.bin"
    .res 8, $FF

data_DF7728:
    .incbin "assets/gfx/bg/DF7728_3bpp.bin"

data_DFE520:
    .incbin "assets/gfx/bg/DFE520.bin"
    .res 192, $FF

data_DFE7E0:
    .incbin "assets/gfx/bg/DFE7E0_2bpp.bin"

data_DFE800:
    .incbin "assets/gfx/bg/DFE800.bin"
