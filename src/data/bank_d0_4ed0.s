; data/bank_d0_4ed0.s
; D0:4ED0-D0:C68F
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export Ai_ReactionScripts, Ai_Scripts, data_D0BAC0, data_D0BADF, data_D0BB0C, data_D0BB24
.export data_D0BC34, data_D0BC52, data_D0BC53, data_D0BC54, data_D0BC56, data_D0BC58
.export Stats_SpecialAttacks

    .incbin "rom/D04ED0.bin"

Ai_ReactionScripts:
    .incbin "assets/vm/ai_reactions.bin"

Ai_Scripts:
    .incbin "assets/vm/ai_scripts.bin"

data_D0BAC0:
    .incbin "rom/D0BAC0.bin", $0, $1F

data_D0BADF:
    .incbin "rom/D0BAC0.bin", $1F, $2D

data_D0BB0C:
    .addr .loword(data_DBDE3F)
    .addr .loword(data_DBE0A0)
    .addr .loword(data_DBE38A)
    .addr .loword(data_DBE617)
    .addr .loword(data_DBE908)
    .addr .loword(data_DBEA58)
    .addr .loword(data_DBEB4D)
    .addr .loword(data_DBEE29)
    .addr .loword(data_DBF042)
    .addr .loword(data_DBF223)
    .addr .loword(data_DBF423)
    .addr .loword(data_DBF5E8)

data_D0BB24:
    .incbin "rom/D0BAC0.bin", $64, $110

data_D0BC34:
    .incbin "rom/D0BAC0.bin", $174, $1E

data_D0BC52:
    .incbin "rom/D0BAC0.bin", $192, $1

data_D0BC53:
    .incbin "rom/D0BAC0.bin", $193, $1

data_D0BC54:
    .incbin "rom/D0BAC0.bin", $194, $2

data_D0BC56:
    .incbin "rom/D0BAC0.bin", $196, $2

data_D0BC58:
    .incbin "rom/D0BAC0.bin", $198, $169

Stats_SpecialAttacks:
    .byte $00, $00, $63
    .incbin "assets/tables/attacks.bin", $3, $322

Pieces_Caster:
    .incbin "assets/anim/pieces_d0.bin"
