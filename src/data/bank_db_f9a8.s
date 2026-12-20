; data/bank_db_f9a8.s
; DB:F9A8-DC:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DB"

.export SetupAnim_ScriptTable, SetupFrames_DB, data_DBFF9C, data_DBFFBC

SetupAnim_ScriptTable:
    .incbin "assets/setup/script_table.bin"

SetupFrames_DB:
    .incbin "assets/setup/frames_db.bin"
    .incbin "rom/DBFF8A.bin", $0, $12

data_DBFF9C:
    .incbin "rom/DBFF8A.bin", $12, $20

data_DBFFBC:
    .incbin "rom/DBFF8A.bin", $32, $33
