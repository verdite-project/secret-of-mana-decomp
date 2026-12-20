; object/object_c2d057.s
; C2:D057-C2:D3F9  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Field_FlashTileGraphics, ScriptedObj_Data, data_C2D09E, data_C2D0A0, data_C2D0A2
.export data_C2D0A4, data_C2D0A6, data_C2D0AA, data_C2D0AC, data_C2D0B0, data_C2D0B4, data_C2D0B6
.export data_C2D0B8, data_C2D0BA, data_C2D0BD, data_C2D0BF, data_C2D0C3, data_C2D0C5, data_C2D0C7
.export Kilroy_Record, Kilroy_HitList, data_C2D228, data_C2D232, data_C2D234, data_C2D236
.export data_C2D238, data_C2D242, data_C2D244, data_C2D246, data_C2D248, data_C2D24A, data_C2D24C
.export data_C2D24E, data_C2D250, data_C2D252, data_C2D254, data_C2D256, data_C2D258, data_C2D25A
.export data_C2D25C, data_C2D25E, data_C2D260, data_C2D262, data_C2D264, data_C2D266, data_C2D268
.export data_C2D26A, data_C2D26C, data_C2D26E, data_C2D270

Field_FlashTileGraphics:
    .incbin "assets/gfx/ui/field_flash_tiles.bin"
    .incbin "rom/C2D077.bin"

ScriptedObj_Data:
    .incbin "assets/setup/actions_a.bin", $0, $4
    .addr .loword(Mantis_Init)
    .addr .loword(Mantis_ChooseIdleList)
    .addr .loword(Mantis_ChooseAttack)
    .incbin "assets/setup/actions_a.bin", $A, $2
    .addr .loword(Mantis_StartList)
    .addr .loword(Mantis_HitList)
    .addr .loword(Mantis_ActionTable)
    .incbin "assets/setup/actions_a.bin", $12, $8

Mantis_StartList:
    .incbin "assets/setup/actions_a.bin", $1A, $2

Mantis_HitList:
    .incbin "assets/setup/actions_a.bin", $1C, $2

data_C2D09E:
    .incbin "assets/setup/actions_a.bin", $1E, $2

data_C2D0A0:
    .incbin "assets/setup/actions_a.bin", $20, $2

data_C2D0A2:
    .incbin "assets/setup/actions_a.bin", $22, $2

data_C2D0A4:
    .incbin "assets/setup/actions_a.bin", $24, $2

data_C2D0A6:
    .incbin "assets/setup/actions_a.bin", $26, $4

data_C2D0AA:
    .incbin "assets/setup/actions_a.bin", $2A, $2

data_C2D0AC:
    .incbin "assets/setup/actions_a.bin", $2C, $4

data_C2D0B0:
    .incbin "assets/setup/actions_a.bin", $30, $4

data_C2D0B4:
    .incbin "assets/setup/actions_a.bin", $34, $2

data_C2D0B6:
    .incbin "assets/setup/actions_a.bin", $36, $2

data_C2D0B8:
    .incbin "assets/setup/actions_a.bin", $38, $2

data_C2D0BA:
    .incbin "assets/setup/actions_a.bin", $3A, $3

data_C2D0BD:
    .incbin "assets/setup/actions_a.bin", $3D, $2

data_C2D0BF:
    .incbin "assets/setup/actions_a.bin", $3F, $2

data_C2D0C1:
    .incbin "assets/setup/actions_a.bin", $41, $2

data_C2D0C3:
    .incbin "assets/setup/actions_a.bin", $43, $2

data_C2D0C5:
    .incbin "assets/setup/actions_a.bin", $45, $2

data_C2D0C7:
    .incbin "assets/setup/actions_a.bin", $47, $2

Mantis_ActionTable:
    .addr .loword(Mantis_Action00)
    .addr .loword(Mantis_Action01)
    .addr .loword(Mantis_Action02)
    .addr .loword(Mantis_Action03)
    .addr .loword(Mantis_Action04)
    .addr .loword(Mantis_Action05)
    .addr .loword(Mantis_Action06)
    .addr .loword(Mantis_Action07)
    .addr .loword(Mantis_Action08)
    .addr .loword(Mantis_Action09)
    .addr .loword(Mantis_Action0A)
    .addr .loword(Mantis_Action0B)
    .addr .loword(Mantis_Action0C)
    .addr .loword(Mantis_Action0D)
    .addr .loword(Mantis_Action0E)
    .addr .loword(Mantis_Action0F)
    .addr .loword(Mantis_Action10)
    .addr .loword(Mantis_Action11)
    .addr .loword(Mantis_Action12)
    .addr .loword(Mantis_Action13)
    .addr .loword(Mantis_Action14)
    .addr .loword(Mantis_Action15)
    .addr .loword(Mantis_Action16)
    .addr .loword(Mantis_Action17)
    .addr .loword(Mantis_Action18)
    .addr .loword(Mantis_Action18)
    .addr .loword(Mantis_Action18)
    .addr .loword(Mantis_Action18)
    .addr .loword(Mantis_Action18)
    .addr .loword(Mantis_Action18)
    .addr .loword(Mantis_Action18)
    .addr .loword(Mantis_Action18)

Mantis_Action00:
    .incbin "assets/setup/actions_a.bin", $89, $8

Mantis_Action01:
    .incbin "assets/setup/actions_a.bin", $91, $8

Mantis_Action02:
    .incbin "assets/setup/actions_a.bin", $99, $8

Mantis_Action03:
    .incbin "assets/setup/actions_a.bin", $A1, $5
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_a.bin", $A8, $1

Mantis_Action04:
    .incbin "assets/setup/actions_a.bin", $A9, $8

Mantis_Action05:
    .incbin "assets/setup/actions_a.bin", $B1, $8

Mantis_Action06:
    .incbin "assets/setup/actions_a.bin", $B9, $7

Mantis_Action07:
    .incbin "assets/setup/actions_a.bin", $C0, $8

Mantis_Action08:
    .incbin "assets/setup/actions_a.bin", $C8, $A

Mantis_Action09:
    .incbin "assets/setup/actions_a.bin", $D2, $7

Mantis_Action0A:
    .incbin "assets/setup/actions_a.bin", $D9, $1

Mantis_Action0B:
    .incbin "assets/setup/actions_a.bin", $DA, $7

Mantis_Action0C:
    .incbin "assets/setup/actions_a.bin", $E1, $11
    .addr .loword(data_C2D1BA)

Mantis_Action0D:
    .incbin "assets/setup/actions_a.bin", $F4, $7

Mantis_Action0E:
    .incbin "assets/setup/actions_a.bin", $FB, $4

Mantis_Action0F:
    .incbin "assets/setup/actions_a.bin", $FF, $E

Mantis_Action10:
    .incbin "assets/setup/actions_a.bin", $10D, $1
    .addr .loword(Mantis_SpawnHomingShot)
    .incbin "assets/setup/actions_a.bin", $110, $7

Mantis_Action11:
    .incbin "assets/setup/actions_a.bin", $117, $11
    .addr .loword(data_C2D1BA)

Mantis_Action12:
    .incbin "assets/setup/actions_a.bin", $12A, $10

data_C2D1BA:
    .incbin "assets/setup/actions_a.bin", $13A, $B
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_a.bin", $147, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_a.bin", $14A, $1

Mantis_Action13:
    .incbin "assets/setup/actions_a.bin", $14B, $E

Mantis_Action14:
    .incbin "assets/setup/actions_a.bin", $159, $E

Mantis_Action15:
    .incbin "assets/setup/actions_a.bin", $167, $E

Mantis_Action16:
    .incbin "assets/setup/actions_a.bin", $175, $A

Mantis_Action17:
    .incbin "assets/setup/actions_a.bin", $17F, $A

Mantis_Action18:
    .incbin "assets/setup/actions_a.bin", $189, $1

Kilroy_Record:
    .incbin "assets/setup/actions_a.bin", $18A, $4
    .addr .loword(Kilroy_Init)
    .addr .loword(Kilroy_ChooseIdleList)
    .addr .loword(Kilroy_ChooseAttack)
    .addr .loword(Kilroy_ChooseHitList)
    .addr .loword(Kilroy_StartList)
    .addr .loword(Kilroy_HitList)
    .addr .loword(Kilroy_ActionTable)
    .incbin "assets/setup/actions_a.bin", $19C, $2
    .addr .loword(Kilroy_OnDeath)
    .incbin "assets/setup/actions_a.bin", $1A0, $4

Kilroy_StartList:
    .incbin "assets/setup/actions_a.bin", $1A4, $2

Kilroy_HitList:
    .incbin "assets/setup/actions_a.bin", $1A6, $2

data_C2D228:
    .incbin "assets/setup/actions_a.bin", $1A8, $2

data_C2D22A:
    .incbin "assets/setup/actions_a.bin", $1AA, $2

data_C2D22C:
    .incbin "assets/setup/actions_a.bin", $1AC, $2

data_C2D22E:
    .incbin "assets/setup/actions_a.bin", $1AE, $2

data_C2D230:
    .incbin "assets/setup/actions_a.bin", $1B0, $2

data_C2D232:
    .incbin "assets/setup/actions_a.bin", $1B2, $2

data_C2D234:
    .incbin "assets/setup/actions_a.bin", $1B4, $2

data_C2D236:
    .incbin "assets/setup/actions_a.bin", $1B6, $2

data_C2D238:
    .incbin "assets/setup/actions_a.bin", $1B8, $2

data_C2D23A:
    .incbin "assets/setup/actions_a.bin", $1BA, $2

data_C2D23C:
    .incbin "assets/setup/actions_a.bin", $1BC, $2

data_C2D23E:
    .incbin "assets/setup/actions_a.bin", $1BE, $2

data_C2D240:
    .incbin "assets/setup/actions_a.bin", $1C0, $2

data_C2D242:
    .incbin "assets/setup/actions_a.bin", $1C2, $2

data_C2D244:
    .incbin "assets/setup/actions_a.bin", $1C4, $2

data_C2D246:
    .incbin "assets/setup/actions_a.bin", $1C6, $2

data_C2D248:
    .incbin "assets/setup/actions_a.bin", $1C8, $2

data_C2D24A:
    .incbin "assets/setup/actions_a.bin", $1CA, $2

data_C2D24C:
    .incbin "assets/setup/actions_a.bin", $1CC, $2

data_C2D24E:
    .incbin "assets/setup/actions_a.bin", $1CE, $2

data_C2D250:
    .incbin "assets/setup/actions_a.bin", $1D0, $2

data_C2D252:
    .incbin "assets/setup/actions_a.bin", $1D2, $2

data_C2D254:
    .incbin "assets/setup/actions_a.bin", $1D4, $2

data_C2D256:
    .incbin "assets/setup/actions_a.bin", $1D6, $2

data_C2D258:
    .incbin "assets/setup/actions_a.bin", $1D8, $2

data_C2D25A:
    .incbin "assets/setup/actions_a.bin", $1DA, $2

data_C2D25C:
    .incbin "assets/setup/actions_a.bin", $1DC, $2

data_C2D25E:
    .incbin "assets/setup/actions_a.bin", $1DE, $2

data_C2D260:
    .incbin "assets/setup/actions_a.bin", $1E0, $2

data_C2D262:
    .incbin "assets/setup/actions_a.bin", $1E2, $2

data_C2D264:
    .incbin "assets/setup/actions_a.bin", $1E4, $2

data_C2D266:
    .incbin "assets/setup/actions_a.bin", $1E6, $2

data_C2D268:
    .incbin "assets/setup/actions_a.bin", $1E8, $2

data_C2D26A:
    .incbin "assets/setup/actions_a.bin", $1EA, $2

data_C2D26C:
    .incbin "assets/setup/actions_a.bin", $1EC, $2

data_C2D26E:
    .incbin "assets/setup/actions_a.bin", $1EE, $2

data_C2D270:
    .incbin "assets/setup/actions_a.bin", $1F0, $2

Kilroy_ActionTable:
    .addr .loword(Kilroy_Action00)
    .addr .loword(Kilroy_Action01)
    .addr .loword(Kilroy_Action02)
    .addr .loword(Kilroy_Action03)
    .addr .loword(Kilroy_Action04)
    .addr .loword(Kilroy_Action05)
    .addr .loword(Kilroy_Action06)
    .addr .loword(Kilroy_Action07)
    .addr .loword(Kilroy_Action08)
    .addr .loword(Kilroy_Action09)
    .addr .loword(Kilroy_Action0A)
    .addr .loword(Kilroy_Action0B)
    .addr .loword(Kilroy_Action0C)
    .addr .loword(Kilroy_Action0D)
    .addr .loword(Kilroy_Action0E)
    .addr .loword(Kilroy_Action0F)
    .addr .loword(Kilroy_Action10)
    .addr .loword(Kilroy_Action11)
    .addr .loword(Kilroy_Action12)
    .addr .loword(Kilroy_Action13)
    .addr .loword(Kilroy_Action14)
    .addr .loword(Kilroy_Action15)
    .addr .loword(Kilroy_Action16)
    .addr .loword(Kilroy_Action17)
    .addr .loword(Kilroy_Action18)
    .addr .loword(Kilroy_Action19)
    .addr .loword(Kilroy_Action1A)
    .addr .loword(Kilroy_Action1B)
    .addr .loword(Kilroy_Action1C)
    .addr .loword(Kilroy_Action1D)
    .addr .loword(Kilroy_Action1E)
    .addr .loword(Kilroy_Action1F)
    .addr .loword(Kilroy_Action20)
    .addr .loword(Kilroy_Action21)
    .addr .loword(Kilroy_Action22)
    .addr .loword(Kilroy_Action23)
    .addr .loword(Kilroy_Action24)
    .addr .loword(Kilroy_Action24)
    .addr .loword(Kilroy_Action24)
    .addr .loword(Kilroy_Action27)
    .addr .loword(Kilroy_Action28)
    .addr .loword(Kilroy_Action28)
    .addr .loword(Kilroy_Action28)
    .addr .loword(Kilroy_Action28)
    .addr .loword(Kilroy_Action28)
    .addr .loword(Kilroy_Action28)
    .addr .loword(Kilroy_Action28)
    .addr .loword(Kilroy_Action28)

Kilroy_Action00:
    .incbin "assets/setup/actions_a.bin", $252, $7

Kilroy_Action01:
    .incbin "assets/setup/actions_a.bin", $259, $7

Kilroy_Action02:
    .incbin "assets/setup/actions_a.bin", $260, $8

Kilroy_Action03:
    .incbin "assets/setup/actions_a.bin", $268, $8

Kilroy_Action04:
    .incbin "assets/setup/actions_a.bin", $270, $7

Kilroy_Action05:
    .incbin "assets/setup/actions_a.bin", $277, $7

Kilroy_Action06:
    .incbin "assets/setup/actions_a.bin", $27E, $8

Kilroy_Action07:
    .incbin "assets/setup/actions_a.bin", $286, $8

Kilroy_Action08:
    .incbin "assets/setup/actions_a.bin", $28E, $7

Kilroy_Action09:
    .incbin "assets/setup/actions_a.bin", $295, $7

Kilroy_Action0A:
    .incbin "assets/setup/actions_a.bin", $29C, $8

Kilroy_Action0B:
    .incbin "assets/setup/actions_a.bin", $2A4, $8

Kilroy_Action0C:
    .incbin "assets/setup/actions_a.bin", $2AC, $7

Kilroy_Action0D:
    .incbin "assets/setup/actions_a.bin", $2B3, $7

Kilroy_Action0E:
    .incbin "assets/setup/actions_a.bin", $2BA, $8

Kilroy_Action0F:
    .incbin "assets/setup/actions_a.bin", $2C2, $8

Kilroy_Action10:
    .incbin "assets/setup/actions_a.bin", $2CA, $7

Kilroy_Action11:
    .incbin "assets/setup/actions_a.bin", $2D1, $7

Kilroy_Action12:
    .incbin "assets/setup/actions_a.bin", $2D8, $8

Kilroy_Action13:
    .incbin "assets/setup/actions_a.bin", $2E0, $8

Kilroy_Action14:
    .incbin "assets/setup/actions_a.bin", $2E8, $7

Kilroy_Action15:
    .incbin "assets/setup/actions_a.bin", $2EF, $7

Kilroy_Action16:
    .incbin "assets/setup/actions_a.bin", $2F6, $8

Kilroy_Action17:
    .incbin "assets/setup/actions_a.bin", $2FE, $8

Kilroy_Action18:
    .incbin "assets/setup/actions_a.bin", $306, $7

Kilroy_Action19:
    .incbin "assets/setup/actions_a.bin", $30D, $7

Kilroy_Action1A:
    .incbin "assets/setup/actions_a.bin", $314, $8

Kilroy_Action1B:
    .incbin "assets/setup/actions_a.bin", $31C, $8

Kilroy_Action1C:
    .incbin "assets/setup/actions_a.bin", $324, $7

Kilroy_Action1D:
    .incbin "assets/setup/actions_a.bin", $32B, $7

Kilroy_Action1E:
    .incbin "assets/setup/actions_a.bin", $332, $8

Kilroy_Action1F:
    .incbin "assets/setup/actions_a.bin", $33A, $8

Kilroy_Action20:
    .incbin "assets/setup/actions_a.bin", $342, $A

Kilroy_Action21:
    .incbin "assets/setup/actions_a.bin", $34C, $A

Kilroy_Action22:
    .incbin "assets/setup/actions_a.bin", $356, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_a.bin", $35C, $1

Kilroy_Action23:
    .incbin "assets/setup/actions_a.bin", $35D, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_a.bin", $363, $1

Kilroy_Action24:
    .incbin "assets/setup/actions_a.bin", $364, $A

Kilroy_Action27:
    .incbin "assets/setup/actions_a.bin", $36E, $A

Kilroy_Action28:
    .incbin "assets/setup/actions_a.bin", $378, $1
