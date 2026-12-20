; data/bank_da_0000.s
; DA:0000-DB:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DA"

.export SetupGfx_Entry24, SetupGfx_Entry25, SetupGfx_Entry22, SetupGfx_Entry37, SetupGfx_Entry19
.export SetupGfx_Entry13, SetupGfx_Entry03, SetupGfx_Entry04, SetupGfx_Entry01, SetupGfx_Entry02
.export SetupGfx_Entry11, SetupGfx_Entry00, SetupGfx_Entry15, SetupGfx_Entry16, SetupGfx_Entry27
.export SetupGfx_Entry30

Gfx_ObjTiles_DarkFunk:
    .incbin "assets/gfx/sprites/DA0000.bin"

Gfx_ObjTiles_TypeFA:
    .incbin "assets/gfx/sprites/DA0600.bin"

Gfx_ObjTiles_TypeFB:
    .incbin "assets/gfx/sprites/DA0900.bin"
    .res 672, $00

SetupGfx_Entry24:
    .incbin "assets/gfx/packed/mh_DA1000.bin"

SetupGfx_Entry25:
    .incbin "assets/gfx/packed/mh_DA37F8.bin"

SetupGfx_Entry22:
    .incbin "assets/gfx/packed/mh_DA652B.bin"

SetupGfx_Entry37:
    .incbin "assets/gfx/packed/mh_DA848A.bin"

SetupGfx_Entry19:
    .incbin "assets/gfx/packed/mh_DA88FB.bin"

SetupGfx_Entry13:
    .incbin "assets/gfx/packed/mh_DA9BC9.bin"

SetupGfx_Entry03:
    .incbin "assets/lz/lz_DAB63A.lz"

SetupGfx_Entry04:
    .incbin "assets/lz/lz_DABC9C.lz"

SetupGfx_Entry01:
    .incbin "assets/lz/lz_DAC294.lz"

SetupGfx_Entry02:
    .incbin "assets/lz/lz_DACEF6.lz"

SetupGfx_Entry11:
    .incbin "assets/lz/lz_DADA27.lz"

SetupGfx_Entry00:
    .incbin "assets/lz/lz_DAE598.lz"

SetupGfx_Entry15:
    .incbin "assets/gfx/packed/mh_DAF3C7.bin"

SetupGfx_Entry16:
    .incbin "assets/gfx/packed/mh_DAF593.bin"

SetupGfx_Entry27:
    .incbin "assets/gfx/packed/mh_DAF74A.bin"

SetupGfx_Entry30:
    .incbin "assets/gfx/packed/mh_DAFE0A.bin"
