; data/bank_db_f9a8.s
; DB:F9A8-DC:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DB"

.export data_DBF9A8

data_DBF9A8:
    .incbin "rom/DBF9A8.bin"
