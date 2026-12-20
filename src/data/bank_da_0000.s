; data/bank_da_0000.s
; DA:0000-DB:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DA"

data_DA0000:
    .incbin "assets/gfx/sprites/DA0000.bin"

data_DA0600:
    .incbin "assets/gfx/sprites/DA0600.bin"

data_DA0900:
    .incbin "assets/gfx/sprites/DA0900.bin"
    .res 672, $00

data_DA1000:
    .incbin "assets/gfx/packed/mh_DA1000.bin"

data_DA37F8:
    .incbin "assets/gfx/packed/mh_DA37F8.bin"

data_DA652B:
    .incbin "assets/gfx/packed/mh_DA652B.bin"

data_DA848A:
    .incbin "assets/gfx/packed/mh_DA848A.bin"

data_DA88FB:
    .incbin "assets/gfx/packed/mh_DA88FB.bin"

data_DA9BC9:
    .incbin "assets/gfx/packed/mh_DA9BC9.bin"

data_DAB63A:
    .incbin "assets/lz/lz_DAB63A.lz"

data_DABC9C:
    .incbin "assets/lz/lz_DABC9C.lz"

data_DAC294:
    .incbin "assets/lz/lz_DAC294.lz"

data_DACEF6:
    .incbin "assets/lz/lz_DACEF6.lz"

data_DADA27:
    .incbin "assets/lz/lz_DADA27.lz"

data_DAE598:
    .incbin "assets/lz/lz_DAE598.lz"

data_DAF3C7:
    .incbin "assets/gfx/packed/mh_DAF3C7.bin"

data_DAF593:
    .incbin "assets/gfx/packed/mh_DAF593.bin"

data_DAF74A:
    .incbin "assets/gfx/packed/mh_DAF74A.bin"

data_DAFE0A:
    .incbin "assets/gfx/packed/mh_DAFE0A.bin"
    .res 94, $FF
