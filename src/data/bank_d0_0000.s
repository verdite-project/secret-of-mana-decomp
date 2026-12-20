; data/bank_d0_0000.s
; D0:0000-D0:4C82
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export Ai_TypeTable, data_D00001, data_D00009, data_D0000F, Stats_Weapons, data_D01003, data_D01004
.export Stats_Monsters, data_D01C01, data_D01C03, data_D01C04, data_D01C06, data_D01C08, data_D01C09
.export data_D01C0A, data_D01C0B, data_D01C0C, data_D01C0E, data_D01C10, data_D01C12, data_D01C14
.export data_D01C17, data_D01C19, data_D01C1A, data_D01C1B, data_D02A80, data_D02A82, Stats_Spells
.export data_D02AA1, data_D02AA2, data_D02AA4, data_D02AA6, data_D02AD8, data_D02ADF
.export Stats_MonsterDrops, data_D03A51, data_D03A52, data_D03A53, data_D03A54, Stats_Armor
.export data_D03ED1, data_D03ED5, data_D04152, data_D04157, data_D04158, data_D0415A, data_D0415C
.export Stats_CharacterLevels, data_D04212, data_D04213, data_D04214, data_D04215, data_D04216
.export data_D04217, Stats_ExpToNextLevel, data_D04B5A

Ai_TypeTable:
    .incbin "assets/vm/ai_types.bin", $0, $1

data_D00001:
    .incbin "assets/vm/ai_types.bin", $1, $8

data_D00009:
    .incbin "assets/vm/ai_types.bin", $9, $6

data_D0000F:
    .incbin "assets/vm/ai_types.bin", $F, $FF1

Stats_Weapons:
    .incbin "assets/tables/weapons.bin", $0, $3

data_D01003:
    .incbin "assets/tables/weapons.bin", $3, $1

data_D01004:
    .incbin "assets/tables/weapons.bin", $4, $BFC

Stats_Monsters:
    .incbin "assets/tables/monsters.bin", $0, $1

data_D01C01:
    .incbin "assets/tables/monsters.bin", $1, $2

data_D01C03:
    .incbin "assets/tables/monsters.bin", $3, $1

data_D01C04:
    .incbin "assets/tables/monsters.bin", $4, $2

data_D01C06:
    .incbin "assets/tables/monsters.bin", $6, $2

data_D01C08:
    .incbin "assets/tables/monsters.bin", $8, $1

data_D01C09:
    .incbin "assets/tables/monsters.bin", $9, $1

data_D01C0A:
    .incbin "assets/tables/monsters.bin", $A, $1

data_D01C0B:
    .incbin "assets/tables/monsters.bin", $B, $1

data_D01C0C:
    .incbin "assets/tables/monsters.bin", $C, $2

data_D01C0E:
    .incbin "assets/tables/monsters.bin", $E, $2

data_D01C10:
    .incbin "assets/tables/monsters.bin", $10, $2

data_D01C12:
    .incbin "assets/tables/monsters.bin", $12, $2

data_D01C14:
    .incbin "assets/tables/monsters.bin", $14, $3

data_D01C17:
    .incbin "assets/tables/monsters.bin", $17, $2

data_D01C19:
    .incbin "assets/tables/monsters.bin", $19, $1

data_D01C1A:
    .incbin "assets/tables/monsters.bin", $1A, $1

data_D01C1B:
    .incbin "assets/tables/monsters.bin", $1B, $E65

data_D02A80:
    .incbin "assets/tables/spell_2a80.bin", $0, $2

data_D02A82:
    .incbin "assets/tables/spell_2a80.bin", $2, $1E

Stats_Spells:
    .incbin "assets/tables/spells.bin", $0, $1

data_D02AA1:
    .incbin "assets/tables/spells.bin", $1, $1

data_D02AA2:
    .incbin "assets/tables/spells.bin", $2, $2

data_D02AA4:
    .incbin "assets/tables/spells.bin", $4, $2

data_D02AA6:
    .incbin "assets/tables/spells.bin", $6, $32

data_D02AD8:
    .incbin "assets/tables/spells.bin", $38, $7

data_D02ADF:
    .incbin "assets/tables/spells.bin", $3F, $F51

data_D03A30:
    .incbin "assets/tables/unref_3a30.bin"

Stats_MonsterDrops:
    .incbin "assets/tables/drops.bin", $0, $1

data_D03A51:
    .incbin "assets/tables/drops.bin", $1, $1

data_D03A52:
    .incbin "assets/tables/drops.bin", $2, $1

data_D03A53:
    .incbin "assets/tables/drops.bin", $3, $1

data_D03A54:
    .incbin "assets/tables/drops.bin", $4, $27C

data_D03CD0:
    .incbin "assets/tables/unref_3cd0.bin"

Stats_Armor:
    .incbin "assets/tables/armor.bin", $0, $1

data_D03ED1:
    .incbin "assets/tables/armor.bin", $1, $4

data_D03ED5:
    .incbin "assets/tables/armor.bin", $5, $27B

Stats_Items:
    .incbin "assets/tables/items.bin", $0, $2

data_D04152:
    .incbin "assets/tables/items.bin", $2, $5

data_D04157:
    .incbin "assets/tables/items.bin", $7, $1

data_D04158:
    .incbin "assets/tables/items.bin", $8, $2

data_D0415A:
    .incbin "assets/tables/items.bin", $A, $2

data_D0415C:
    .incbin "assets/tables/items.bin", $C, $B4

Stats_CharacterLevels:
    .incbin "assets/tables/levels.bin", $0, $2

data_D04212:
    .incbin "assets/tables/levels.bin", $2, $1

data_D04213:
    .incbin "assets/tables/levels.bin", $3, $1

data_D04214:
    .incbin "assets/tables/levels.bin", $4, $1

data_D04215:
    .incbin "assets/tables/levels.bin", $5, $1

data_D04216:
    .incbin "assets/tables/levels.bin", $6, $1

data_D04217:
    .incbin "assets/tables/levels.bin", $7, $941

Stats_ExpToNextLevel:
    .incbin "assets/tables/exp.bin", $0, $2

data_D04B5A:
    .incbin "assets/tables/exp.bin", $2, $128
