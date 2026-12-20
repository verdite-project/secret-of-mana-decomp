; object/object_c2d057.s
; C2:D057-C2:D3F9  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Field_FlashTileGraphics, ScriptedObj_Data, Mantis_IdleList01, Mantis_IdleList02
.export Mantis_IdleList03, Mantis_IdleList04, Mantis_IdleList05, Mantis_IdleList06
.export Mantis_IdleList07, Mantis_IdleList08, Mantis_AttackList01, Mantis_AttackList02
.export Mantis_AttackList03, Mantis_AttackList04, Mantis_AttackList05, Mantis_AttackList06
.export Mantis_AttackList07, Mantis_AttackList08, Mantis_AttackList09, Kilroy_Record, Kilroy_HitList
.export Kilroy_HitListHalfHp, Kilroy_IdleList01, Kilroy_IdleList02, Kilroy_IdleList03
.export Kilroy_IdleList04, Kilroy_IdleList05, Kilroy_IdleList06, Kilroy_IdleList07
.export Kilroy_IdleList08, Kilroy_AttackList01, Kilroy_AttackList02, Kilroy_AttackList03
.export Kilroy_AttackList04, Kilroy_AttackList05, Kilroy_AttackList06, Kilroy_AttackList07
.export Kilroy_AttackList08, Kilroy_AttackList09, Kilroy_AttackList10, Kilroy_AttackList11
.export Kilroy_AttackList12, Kilroy_AttackList13, Kilroy_AttackList14, Kilroy_AttackList15
.export Kilroy_AttackList16, Kilroy_AttackList17, Kilroy_AttackList18, Kilroy_AttackList19
.export Kilroy_AttackList20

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

Mantis_IdleList01:
    .incbin "assets/setup/actions_a.bin", $1E, $2

Mantis_IdleList02:
    .incbin "assets/setup/actions_a.bin", $20, $2

Mantis_IdleList03:
    .incbin "assets/setup/actions_a.bin", $22, $2

Mantis_IdleList04:
    .incbin "assets/setup/actions_a.bin", $24, $2

Mantis_IdleList05:
    .incbin "assets/setup/actions_a.bin", $26, $4

Mantis_IdleList06:
    .incbin "assets/setup/actions_a.bin", $2A, $2

Mantis_IdleList07:
    .incbin "assets/setup/actions_a.bin", $2C, $4

Mantis_IdleList08:
    .incbin "assets/setup/actions_a.bin", $30, $4

Mantis_AttackList01:
    .incbin "assets/setup/actions_a.bin", $34, $2

Mantis_AttackList02:
    .incbin "assets/setup/actions_a.bin", $36, $2

Mantis_AttackList03:
    .incbin "assets/setup/actions_a.bin", $38, $2

Mantis_AttackList04:
    .incbin "assets/setup/actions_a.bin", $3A, $3

Mantis_AttackList05:
    .incbin "assets/setup/actions_a.bin", $3D, $2

Mantis_AttackList06:
    .incbin "assets/setup/actions_a.bin", $3F, $2

Unused_Mantis_List01:
    .incbin "assets/setup/actions_a.bin", $41, $2

Mantis_AttackList07:
    .incbin "assets/setup/actions_a.bin", $43, $2

Mantis_AttackList08:
    .incbin "assets/setup/actions_a.bin", $45, $2

Mantis_AttackList09:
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
    .addr .loword(Mantis_ActionTail0C)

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
    .addr .loword(Mantis_ActionTail0C)

Mantis_Action12:
    .incbin "assets/setup/actions_a.bin", $12A, $10

Mantis_ActionTail0C:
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

Kilroy_HitListHalfHp:
    .incbin "assets/setup/actions_a.bin", $1A8, $2

Unused_Kilroy_List01:
    .incbin "assets/setup/actions_a.bin", $1AA, $2

Unused_Kilroy_List02:
    .incbin "assets/setup/actions_a.bin", $1AC, $2

Unused_Kilroy_List03:
    .incbin "assets/setup/actions_a.bin", $1AE, $2

Unused_Kilroy_List04:
    .incbin "assets/setup/actions_a.bin", $1B0, $2

Kilroy_IdleList01:
    .incbin "assets/setup/actions_a.bin", $1B2, $2

Kilroy_IdleList02:
    .incbin "assets/setup/actions_a.bin", $1B4, $2

Kilroy_IdleList03:
    .incbin "assets/setup/actions_a.bin", $1B6, $2

Kilroy_IdleList04:
    .incbin "assets/setup/actions_a.bin", $1B8, $2

Unused_Kilroy_List05:
    .incbin "assets/setup/actions_a.bin", $1BA, $2

Unused_Kilroy_List06:
    .incbin "assets/setup/actions_a.bin", $1BC, $2

Unused_Kilroy_List07:
    .incbin "assets/setup/actions_a.bin", $1BE, $2

Unused_Kilroy_List08:
    .incbin "assets/setup/actions_a.bin", $1C0, $2

Kilroy_IdleList05:
    .incbin "assets/setup/actions_a.bin", $1C2, $2

Kilroy_IdleList06:
    .incbin "assets/setup/actions_a.bin", $1C4, $2

Kilroy_IdleList07:
    .incbin "assets/setup/actions_a.bin", $1C6, $2

Kilroy_IdleList08:
    .incbin "assets/setup/actions_a.bin", $1C8, $2

Kilroy_AttackList01:
    .incbin "assets/setup/actions_a.bin", $1CA, $2

Kilroy_AttackList02:
    .incbin "assets/setup/actions_a.bin", $1CC, $2

Kilroy_AttackList03:
    .incbin "assets/setup/actions_a.bin", $1CE, $2

Kilroy_AttackList04:
    .incbin "assets/setup/actions_a.bin", $1D0, $2

Kilroy_AttackList05:
    .incbin "assets/setup/actions_a.bin", $1D2, $2

Kilroy_AttackList06:
    .incbin "assets/setup/actions_a.bin", $1D4, $2

Kilroy_AttackList07:
    .incbin "assets/setup/actions_a.bin", $1D6, $2

Kilroy_AttackList08:
    .incbin "assets/setup/actions_a.bin", $1D8, $2

Kilroy_AttackList09:
    .incbin "assets/setup/actions_a.bin", $1DA, $2

Kilroy_AttackList10:
    .incbin "assets/setup/actions_a.bin", $1DC, $2

Kilroy_AttackList11:
    .incbin "assets/setup/actions_a.bin", $1DE, $2

Kilroy_AttackList12:
    .incbin "assets/setup/actions_a.bin", $1E0, $2

Kilroy_AttackList13:
    .incbin "assets/setup/actions_a.bin", $1E2, $2

Kilroy_AttackList14:
    .incbin "assets/setup/actions_a.bin", $1E4, $2

Kilroy_AttackList15:
    .incbin "assets/setup/actions_a.bin", $1E6, $2

Kilroy_AttackList16:
    .incbin "assets/setup/actions_a.bin", $1E8, $2

Kilroy_AttackList17:
    .incbin "assets/setup/actions_a.bin", $1EA, $2

Kilroy_AttackList18:
    .incbin "assets/setup/actions_a.bin", $1EC, $2

Kilroy_AttackList19:
    .incbin "assets/setup/actions_a.bin", $1EE, $2

Kilroy_AttackList20:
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
