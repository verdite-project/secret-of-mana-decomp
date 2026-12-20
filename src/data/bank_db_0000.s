; data/bank_db_0000.s
; DB:0000-DB:F900
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DB"

.export data_DBDE3F, data_DBE0A0, data_DBE38A, data_DBE617, data_DBE908, data_DBEA58, data_DBEB4D
.export data_DBEE29, data_DBF042, data_DBF223, data_DBF423, data_DBF5E8, data_DBF7BC, data_DBF7DC
.export data_DBF7FC, data_DBF81C, data_DBF83C, data_DBF85C, data_DBF87C, data_DBF89C, data_DBF8BC
.export data_DBF8DC, data_DBF8FC

data_DB0000:
    .incbin "assets/lz/lz_DB0000.lz"

data_DB0BE4:
    .incbin "assets/gfx/packed/mh_DB0BE4.bin"

data_DB2B7A:
    .incbin "assets/gfx/packed/mh_DB2B7A.bin"

data_DB35B1:
    .incbin "assets/gfx/packed/mh_DB35B1.bin"

data_DB44B2:
    .incbin "assets/gfx/packed/mh_DB44B2.bin"

data_DB5B9E:
    .incbin "assets/gfx/packed/mh_DB5B9E.bin"

data_DB7750:
    .incbin "assets/gfx/packed/mh_DB7750.bin"

data_DB8E86:
    .incbin "assets/lz/lz_DB8E86.lz"

data_DB9B69:
    .incbin "assets/lz/lz_DB9B69.lz"

data_DBA467:
    .incbin "assets/lz/lz_DBA467.lz"

data_DBA683:
    .incbin "assets/lz/lz_DBA683.lz"

data_DBADA1:
    .incbin "assets/lz/lz_DBADA1.lz"

data_DBB31C:
    .incbin "assets/lz/lz_DBB31C.lz"

data_DBBC2C:
    .incbin "assets/lz/lz_DBBC2C.lz"

data_DBC64A:
    .incbin "assets/lz/lz_DBC64A.lz"

data_DBD1FA:
    .incbin "assets/lz/lz_DBD1FA.lz"

data_DBD846:
    .incbin "assets/gfx/packed/mh_DBD846.bin"

data_DBD989:
    .incbin "assets/gfx/packed/mh_DBD989.bin"

data_DBDE3F:
    .incbin "assets/gfx/packed/mh_DBDE3F.bin"

data_DBE0A0:
    .incbin "assets/gfx/packed/mh_DBE0A0.bin"

data_DBE38A:
    .incbin "assets/gfx/packed/mh_DBE38A.bin"

data_DBE617:
    .incbin "assets/gfx/packed/mh_DBE617.bin"

data_DBE908:
    .incbin "assets/gfx/packed/mh_DBE908.bin"

data_DBEA58:
    .incbin "assets/gfx/packed/mh_DBEA58.bin"

data_DBEB4D:
    .incbin "assets/gfx/packed/mh_DBEB4D.bin"

data_DBEE29:
    .incbin "assets/gfx/packed/mh_DBEE29.bin"

data_DBF042:
    .incbin "assets/gfx/packed/mh_DBF042.bin"

data_DBF223:
    .incbin "assets/gfx/packed/mh_DBF223.bin"

data_DBF423:
    .incbin "assets/gfx/packed/mh_DBF423.bin"

data_DBF5E8:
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
