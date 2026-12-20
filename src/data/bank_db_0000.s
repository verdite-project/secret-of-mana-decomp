; data/bank_db_0000.s
; DB:0000-DB:F900
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DB"

.export SetupGfx_Entry26, SetupGfx_Entry08, SetupGfx_Entry17, SetupGfx_Entry34, SetupGfx_Entry21
.export SetupGfx_Entry14, SetupGfx_Entry12, SetupGfx_Entry07, SetupGfx_Entry06, SetupGfx_Entry09
.export SetupGfx_Entry10, SetupGfx_Entry28, SetupGfx_Entry29, SetupGfx_Entry20, SetupGfx_Entry23
.export SetupGfx_Entry05, SetupGfx_Entry35, SetupGfx_Entry39, SetupGfx_Block00, SetupGfx_Block01
.export SetupGfx_Block02, SetupGfx_Block03, SetupGfx_Block04, SetupGfx_Block05, SetupGfx_Block06
.export SetupGfx_Block07, SetupGfx_Block08, SetupGfx_Block09, SetupGfx_Block10, SetupGfx_Block11
.export data_DBF7BC, data_DBF7DC, data_DBF7FC, data_DBF81C, data_DBF83C, data_DBF85C, data_DBF87C
.export data_DBF89C, data_DBF8BC, data_DBF8DC, data_DBF8FC

SetupGfx_Entry26:
    .incbin "assets/lz/lz_DB0000.lz"

SetupGfx_Entry08:
    .incbin "assets/gfx/packed/mh_DB0BE4.bin"

SetupGfx_Entry17:
    .incbin "assets/gfx/packed/mh_DB2B7A.bin"

SetupGfx_Entry34:
    .incbin "assets/gfx/packed/mh_DB35B1.bin"

SetupGfx_Entry21:
    .incbin "assets/gfx/packed/mh_DB44B2.bin"

SetupGfx_Entry14:
    .incbin "assets/gfx/packed/mh_DB5B9E.bin"

SetupGfx_Entry12:
    .incbin "assets/gfx/packed/mh_DB7750.bin"

SetupGfx_Entry07:
    .incbin "assets/lz/lz_DB8E86.lz"

SetupGfx_Entry06:
    .incbin "assets/lz/lz_DB9B69.lz"

SetupGfx_Entry09:
    .incbin "assets/lz/lz_DBA467.lz"

SetupGfx_Entry10:
    .incbin "assets/lz/lz_DBA683.lz"

SetupGfx_Entry28:
    .incbin "assets/lz/lz_DBADA1.lz"

SetupGfx_Entry29:
    .incbin "assets/lz/lz_DBB31C.lz"

SetupGfx_Entry20:
    .incbin "assets/lz/lz_DBBC2C.lz"

SetupGfx_Entry23:
    .incbin "assets/lz/lz_DBC64A.lz"

SetupGfx_Entry05:
    .incbin "assets/lz/lz_DBD1FA.lz"

SetupGfx_Entry35:
    .incbin "assets/gfx/packed/mh_DBD846.bin"

SetupGfx_Entry39:
    .incbin "assets/gfx/packed/mh_DBD989.bin"

SetupGfx_Block00:
    .incbin "assets/gfx/packed/mh_DBDE3F.bin"

SetupGfx_Block01:
    .incbin "assets/gfx/packed/mh_DBE0A0.bin"

SetupGfx_Block02:
    .incbin "assets/gfx/packed/mh_DBE38A.bin"

SetupGfx_Block03:
    .incbin "assets/gfx/packed/mh_DBE617.bin"

SetupGfx_Block04:
    .incbin "assets/gfx/packed/mh_DBE908.bin"

SetupGfx_Block05:
    .incbin "assets/gfx/packed/mh_DBEA58.bin"

SetupGfx_Block06:
    .incbin "assets/gfx/packed/mh_DBEB4D.bin"

SetupGfx_Block07:
    .incbin "assets/gfx/packed/mh_DBEE29.bin"

SetupGfx_Block08:
    .incbin "assets/gfx/packed/mh_DBF042.bin"

SetupGfx_Block09:
    .incbin "assets/gfx/packed/mh_DBF223.bin"

SetupGfx_Block10:
    .incbin "assets/gfx/packed/mh_DBF423.bin"

SetupGfx_Block11:
    .incbin "assets/gfx/packed/mh_DBF5E8.bin"
    .incbin "rom/DBF79D.bin", $0, $1F

data_DBF7BC:
    .incbin "rom/DBF79D.bin", $1F, $20

data_DBF7DC:
    .incbin "rom/DBF79D.bin", $3F, $20

data_DBF7FC:
    .incbin "rom/DBF79D.bin", $5F, $20

data_DBF81C:
    .incbin "rom/DBF79D.bin", $7F, $12
    .res 14, $FF

data_DBF83C:
    .res 32, $FF

data_DBF85C:
    .res 32, $FF

data_DBF87C:
    .res 32, $FF

data_DBF89C:
    .res 32, $FF

data_DBF8BC:
    .res 32, $FF

data_DBF8DC:
    .res 32, $FF

data_DBF8FC:
    .res 4, $FF
