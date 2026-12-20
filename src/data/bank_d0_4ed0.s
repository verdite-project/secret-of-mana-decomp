; data/bank_d0_4ed0.s
; D0:4ED0-D0:C68F
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export Ai_ReactionScripts, Ai_Scripts, data_D04F16, data_D04F17, data_D04F18, data_D0BAC0
.export data_D0BADF, data_D0BB0C, data_D0BB24, data_D0BC34, data_D0BC52, data_D0BC53, data_D0BC54
.export data_D0BC56, data_D0BC58, Stats_SpecialAttacks, data_D0BDC3, data_D0BDC4, data_D0BDC5
.export data_D0BDC7

    .incbin "rom/D04ED0.bin"

Ai_ReactionScripts:
    .incbin "assets/vm/ai_reactions.bin"

Ai_Scripts:
    .incbin "assets/vm/ai_scripts.bin", $0, $1

data_D04F16:
    .incbin "assets/vm/ai_scripts.bin", $1, $1

data_D04F17:
    .incbin "assets/vm/ai_scripts.bin", $2, $1

data_D04F18:
    .incbin "assets/vm/ai_scripts.bin", $3, $6BA8

data_D0BAC0:
    .incbin "rom/D0BAC0.bin", $0, $1F

data_D0BADF:
    .incbin "rom/D0BAC0.bin", $1F, $2D

data_D0BB0C:
    .incbin "rom/D0BAC0.bin", $4C, $18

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
    .incbin "assets/tables/attacks.bin", $0, $2

data_D0BDC3:
    .incbin "assets/tables/attacks.bin", $2, $1

data_D0BDC4:
    .incbin "assets/tables/attacks.bin", $3, $1

data_D0BDC5:
    .incbin "assets/tables/attacks.bin", $4, $2

data_D0BDC7:
    .incbin "assets/tables/attacks.bin", $6, $31F

Pieces_Caster:
    .incbin "assets/anim/pieces_d0.bin"
