; object/object_c2d3f9.s
; C2:D3F9-C2:EFBE
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2_2"

.export ColorPulseTask_Update, ScriptedObj_Data_b, KettleKin_HitList, data_C2D46F, data_C2D479
.export data_C2D47B, data_C2D47D, data_C2D47F, data_C2D489, data_C2D48B, data_C2D48D, data_C2D48F
.export data_C2D4A1, data_C2D4A3, data_C2D4A5, data_C2D4A7, data_C2D4B1, data_C2D4B3, data_C2D4B5
.export data_C2D4B9, data_C2D4BB, data_C2D4BD, data_C2D4BF, data_C2D4C9, data_C2D4CB, data_C2D4CD
.export Minotaur_Record, data_C2D674, data_C2D676, data_C2D678, data_C2D67A, data_C2D67C
.export data_C2D67E, data_C2D680, data_C2D682, data_C2D684, data_C2D686, data_C2D688, data_C2D68A
.export data_C2D68C, data_C2D68E, data_C2D693, data_C2D695, data_C2D697, data_C2D699, data_C2D69B
.export data_C2D69D, data_C2D69F, data_C2D6A1, data_C2D6A3, data_C2D6A5, data_C2D6A7, data_C2D6A9
.export data_C2D6AB, data_C2D6AD, data_C2D6AF, data_C2D6B1, data_C2D6B3, data_C2D6B5, data_C2D6B7
.export data_C2D6BA, data_C2D6BD, data_C2D6C0, data_C2D6C3, data_C2D6C5, data_C2D6C8
.export Aegagropilon_Record, data_C2D900, data_C2D902, data_C2D906, data_C2D908, data_C2D911
.export data_C2D916, Aegagropilon_WalkLists, SpikeyTiger_Record, data_C2DB08, data_C2DB0A
.export data_C2DB0C, data_C2DB0E, data_C2DB10, data_C2DB12, data_C2DB14, data_C2DB16, data_C2DB19
.export data_C2DB1C, data_C2DB22, data_C2DB26, data_C2DB29, data_C2DB2E, data_C2DB33, data_C2DB38
.export data_C2DB3B, data_C2DB3E, data_C2DB43, data_C2DB48, BitingLizard_Record
.export BitingLizard_HitList, data_C2DD5C, data_C2DD5E, data_C2DD60, data_C2DD63, data_C2DD67
.export data_C2DD69, data_C2DD6B, data_C2DD6D, data_C2DD6F, data_C2DD71, data_C2DD73, data_C2DD75
.export data_C2DD77, data_C2DD7A, data_C2DD7C, data_C2DD7E, data_C2DD80, data_C2DD82, data_C2DD84
.export data_C2DD86, data_C2DD89, data_C2DD8C, data_C2DD8F, data_C2DD92, Gigas_Record, data_C2DFBC
.export data_C2DFBE, data_C2DFC0, data_C2DFC2, data_C2DFCA, data_C2DFCC, data_C2DFCE, data_C2DFD0
.export data_C2DFD2, data_C2DFD4, data_C2DFD6, data_C2DFD9, data_C2DFDC, data_C2DFDF, data_C2DFE1
.export data_C2DFE3, data_C2DFE5, Hexas_Record, data_C2E13E, data_C2E140, data_C2E142, data_C2E144
.export data_C2E146, data_C2E148, data_C2E14A, data_C2E14C, data_C2E14E, data_C2E150, data_C2E152
.export data_C2E154, data_C2E156, data_C2E158, data_C2E15A, data_C2E15C, data_C2E15E, data_C2E160
.export data_C2E162, data_C2E164, data_C2E167, data_C2E16A, data_C2E16D, data_C2E170
.export SpringBeak_Record, data_C2E313, data_C2E315, data_C2E317, data_C2E31B, data_C2E31F
.export data_C2E323, data_C2E327, data_C2E32B, data_C2E32F, data_C2E333, data_C2E337, data_C2E33B
.export data_C2E33F, data_C2E343, data_C2E347, data_C2E34B, data_C2E34D, data_C2E34F, data_C2E351
.export data_C2E353, data_C2E355, data_C2E357, data_C2E359, data_C2E35B, data_C2E35D, data_C2E365
.export data_C2E36D, data_C2E375, Vampire_Record, data_C2E5CA, data_C2E5CD, data_C2E5D0, data_C2E5D3
.export data_C2E5D6, data_C2E5D9, data_C2E5DC, data_C2E5DE, data_C2E5E0, data_C2E5E2, data_C2E5E4
.export data_C2E5E6, data_C2E5E8, data_C2E5EA, data_C2E5EC, data_C2E5F0, data_C2E5F5, data_C2E5F7
.export data_C2E5F9, DarkLich_Record, DarkLich_HitList, data_C2E84C, data_C2E84E, data_C2E850
.export data_C2E852, data_C2E854, data_C2E856, data_C2E858, data_C2E85A, data_C2E85C, data_C2E860
.export data_C2E864, data_C2E868, data_C2E86A, data_C2E86E, data_C2E872, data_C2E874, data_C2E876
.export data_C2E878, data_C2E87A, data_C2E87C, data_C2E87E, data_C2E880, data_C2E882, data_C2E884
.export data_C2E886, data_C2E888, data_C2E88A, data_C2E88C, data_C2E88E, data_C2E890, data_C2E892
.export data_C2E894, MechRider_Record, data_C2EB6D, data_C2EB6F, data_C2EB71, data_C2EB73
.export data_C2EB75, data_C2EB78, MechRider_StartList, data_C2EB7E, data_C2EB81, data_C2EB88
.export data_C2EB8F, data_C2EB91, data_C2EB93, data_C2EB96, data_C2EB99, data_C2EB9B
.export GreatViper_Record, data_C2ED2D, data_C2ED2F, data_C2ED31, data_C2ED33, data_C2ED35
.export data_C2ED37, data_C2ED39, data_C2ED3B, data_C2ED3D, data_C2ED3F, data_C2ED41, data_C2ED43
.export data_C2ED45, data_C2ED47, data_C2ED49, data_C2ED4B, data_C2ED4E, data_C2ED51, data_C2ED54
.export data_C2ED57, data_C2ED5A, data_C2ED5D, data_C2ED60, data_C2ED63

; Handler spawned by the set-up script of type $70 (Kettle Kin, `spawn $2000, code:C2D3F9`):
; ColorPulseTask_States[state].
ColorPulseTask_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ColorPulseTask_States),x)

ColorPulseTask_States:
    .addr .loword(ColorPulseTask_Start)
    .addr .loword(ColorPulseTask_FadeUp)
    .addr .loword(ColorPulseTask_FadeDown)

; State 0: state 1, stateTimer 0.
ColorPulseTask_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    clc
    rts

; State 1: at frame 6 fades colour 15 of row 13 to palette $19 in 3 steps (palette task, Y = $8F0D:
; one colour), state 2, stateTimer 0.
ColorPulseTask_FadeUp:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0006
    bne @done
    lda #$0003
    .i16
    ldx #$0019
    ldy #$8F0D
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@done:
    clc
    rts

; State 2: at frame 6 fades the colour back to palette $16, state 1.
ColorPulseTask_FadeDown:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0006
    bne @done
    lda #$0003
    .i16
    ldx #$0016
    ldy #$8F0D
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    dec a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@done:
    clc
    rts

ScriptedObj_Data_b:
    .incbin "assets/setup/actions_b.bin", $0, $4
    .addr .loword(KettleKin_Init)
    .addr .loword(KettleKin_ChooseIdleList)
    .addr .loword(KettleKin_ChooseAttack)
    .addr .loword(KettleKin_ChooseHitList)
    .addr .loword(KettleKin_StartList)
    .addr .loword(KettleKin_HitList)
    .addr .loword(KettleKin_ActionTable)
    .incbin "assets/setup/actions_b.bin", $12, $2
    .addr .loword(KettleKin_OnDeath)
    .incbin "assets/setup/actions_b.bin", $16, $4

KettleKin_StartList:
    .incbin "assets/setup/actions_b.bin", $1A, $2

KettleKin_HitList:
    .incbin "assets/setup/actions_b.bin", $1C, $2

data_C2D46F:
    .incbin "assets/setup/actions_b.bin", $1E, $2

data_C2D471:
    .incbin "assets/setup/actions_b.bin", $20, $2

data_C2D473:
    .incbin "assets/setup/actions_b.bin", $22, $2

data_C2D475:
    .incbin "assets/setup/actions_b.bin", $24, $2

data_C2D477:
    .incbin "assets/setup/actions_b.bin", $26, $2

data_C2D479:
    .incbin "assets/setup/actions_b.bin", $28, $2

data_C2D47B:
    .incbin "assets/setup/actions_b.bin", $2A, $2

data_C2D47D:
    .incbin "assets/setup/actions_b.bin", $2C, $2

data_C2D47F:
    .incbin "assets/setup/actions_b.bin", $2E, $2

data_C2D481:
    .incbin "assets/setup/actions_b.bin", $30, $2

data_C2D483:
    .incbin "assets/setup/actions_b.bin", $32, $2

data_C2D485:
    .incbin "assets/setup/actions_b.bin", $34, $2

data_C2D487:
    .incbin "assets/setup/actions_b.bin", $36, $2

data_C2D489:
    .incbin "assets/setup/actions_b.bin", $38, $2

data_C2D48B:
    .incbin "assets/setup/actions_b.bin", $3A, $2

data_C2D48D:
    .incbin "assets/setup/actions_b.bin", $3C, $2

data_C2D48F:
    .incbin "assets/setup/actions_b.bin", $3E, $2

data_C2D491:
    .incbin "assets/setup/actions_b.bin", $40, $2

data_C2D493:
    .incbin "assets/setup/actions_b.bin", $42, $2

data_C2D495:
    .incbin "assets/setup/actions_b.bin", $44, $2

data_C2D497:
    .incbin "assets/setup/actions_b.bin", $46, $2

data_C2D499:
    .incbin "assets/setup/actions_b.bin", $48, $2

data_C2D49B:
    .incbin "assets/setup/actions_b.bin", $4A, $2

data_C2D49D:
    .incbin "assets/setup/actions_b.bin", $4C, $2

data_C2D49F:
    .incbin "assets/setup/actions_b.bin", $4E, $2

data_C2D4A1:
    .incbin "assets/setup/actions_b.bin", $50, $2

data_C2D4A3:
    .incbin "assets/setup/actions_b.bin", $52, $2

data_C2D4A5:
    .incbin "assets/setup/actions_b.bin", $54, $2

data_C2D4A7:
    .incbin "assets/setup/actions_b.bin", $56, $2

data_C2D4A9:
    .incbin "assets/setup/actions_b.bin", $58, $2

data_C2D4AB:
    .incbin "assets/setup/actions_b.bin", $5A, $2

data_C2D4AD:
    .incbin "assets/setup/actions_b.bin", $5C, $2

data_C2D4AF:
    .incbin "assets/setup/actions_b.bin", $5E, $2

data_C2D4B1:
    .incbin "assets/setup/actions_b.bin", $60, $2

data_C2D4B3:
    .incbin "assets/setup/actions_b.bin", $62, $2

data_C2D4B5:
    .incbin "assets/setup/actions_b.bin", $64, $2

data_C2D4B7:
    .incbin "assets/setup/actions_b.bin", $66, $2

data_C2D4B9:
    .incbin "assets/setup/actions_b.bin", $68, $2

data_C2D4BB:
    .incbin "assets/setup/actions_b.bin", $6A, $2

data_C2D4BD:
    .incbin "assets/setup/actions_b.bin", $6C, $2

data_C2D4BF:
    .incbin "assets/setup/actions_b.bin", $6E, $2

data_C2D4C1:
    .incbin "assets/setup/actions_b.bin", $70, $2

data_C2D4C3:
    .incbin "assets/setup/actions_b.bin", $72, $2

data_C2D4C5:
    .incbin "assets/setup/actions_b.bin", $74, $2

data_C2D4C7:
    .incbin "assets/setup/actions_b.bin", $76, $2

data_C2D4C9:
    .incbin "assets/setup/actions_b.bin", $78, $2

data_C2D4CB:
    .incbin "assets/setup/actions_b.bin", $7A, $2

data_C2D4CD:
    .incbin "assets/setup/actions_b.bin", $7C, $2

KettleKin_ActionTable:
    .addr .loword(KettleKin_Action00)
    .addr .loword(KettleKin_Action01)
    .addr .loword(KettleKin_Action02)
    .addr .loword(KettleKin_Action03)
    .addr .loword(KettleKin_Action04)
    .addr .loword(KettleKin_Action05)
    .addr .loword(KettleKin_Action06)
    .addr .loword(KettleKin_Action07)
    .addr .loword(KettleKin_Action08)
    .addr .loword(KettleKin_Action09)
    .addr .loword(KettleKin_Action0A)
    .addr .loword(KettleKin_Action0B)
    .addr .loword(KettleKin_Action0C)
    .addr .loword(KettleKin_Action0D)
    .addr .loword(KettleKin_Action0E)
    .addr .loword(KettleKin_Action0F)
    .addr .loword(KettleKin_Action10)
    .addr .loword(KettleKin_Action10)
    .addr .loword(KettleKin_Action10)
    .addr .loword(KettleKin_Action10)
    .addr .loword(KettleKin_Action10)
    .addr .loword(KettleKin_Action10)
    .addr .loword(KettleKin_Action10)
    .addr .loword(KettleKin_Action10)
    .addr .loword(KettleKin_Action10)
    .addr .loword(KettleKin_Action19)
    .addr .loword(KettleKin_Action1A)
    .addr .loword(KettleKin_Action1B)
    .addr .loword(KettleKin_Action10)
    .addr .loword(KettleKin_Action19)
    .addr .loword(KettleKin_Action1A)
    .addr .loword(KettleKin_Action1B)
    .addr .loword(KettleKin_Action20)
    .addr .loword(KettleKin_Action21)
    .addr .loword(KettleKin_Action22)
    .addr .loword(KettleKin_Action23)
    .addr .loword(KettleKin_Action24)
    .addr .loword(KettleKin_Action24)
    .addr .loword(KettleKin_Action24)
    .addr .loword(KettleKin_Action27)
    .addr .loword(KettleKin_Action28)
    .addr .loword(KettleKin_Action29)
    .addr .loword(KettleKin_Action2A)
    .addr .loword(KettleKin_Action2B)
    .addr .loword(KettleKin_Action28)
    .addr .loword(KettleKin_Action29)
    .addr .loword(KettleKin_Action2A)
    .addr .loword(KettleKin_Action2B)
    .addr .loword(KettleKin_Action30)
    .addr .loword(KettleKin_Action31)
    .addr .loword(KettleKin_Action32)
    .addr .loword(KettleKin_Action33)
    .addr .loword(KettleKin_Action33)
    .addr .loword(KettleKin_Action33)
    .addr .loword(KettleKin_Action33)
    .addr .loword(KettleKin_Action33)
    .addr .loword(KettleKin_Action33)
    .addr .loword(KettleKin_Action33)
    .addr .loword(KettleKin_Action33)
    .addr .loword(KettleKin_Action33)
    .addr .loword(KettleKin_Action33)
    .addr .loword(KettleKin_Action33)
    .addr .loword(KettleKin_Action33)
    .addr .loword(KettleKin_Action33)

KettleKin_Action00:
    .incbin "assets/setup/actions_b.bin", $FE, $7

KettleKin_Action01:
    .incbin "assets/setup/actions_b.bin", $105, $7

KettleKin_Action02:
    .incbin "assets/setup/actions_b.bin", $10C, $8

KettleKin_Action03:
    .incbin "assets/setup/actions_b.bin", $114, $8

KettleKin_Action04:
    .incbin "assets/setup/actions_b.bin", $11C, $7

KettleKin_Action05:
    .incbin "assets/setup/actions_b.bin", $123, $7

KettleKin_Action06:
    .incbin "assets/setup/actions_b.bin", $12A, $8

KettleKin_Action07:
    .incbin "assets/setup/actions_b.bin", $132, $8

KettleKin_Action08:
    .incbin "assets/setup/actions_b.bin", $13A, $7

KettleKin_Action09:
    .incbin "assets/setup/actions_b.bin", $141, $7

KettleKin_Action0A:
    .incbin "assets/setup/actions_b.bin", $148, $8

KettleKin_Action0B:
    .incbin "assets/setup/actions_b.bin", $150, $8

KettleKin_Action0C:
    .incbin "assets/setup/actions_b.bin", $158, $7

KettleKin_Action0D:
    .incbin "assets/setup/actions_b.bin", $15F, $7

KettleKin_Action0E:
    .incbin "assets/setup/actions_b.bin", $166, $8

KettleKin_Action0F:
    .incbin "assets/setup/actions_b.bin", $16E, $8

KettleKin_Action10:
    .incbin "assets/setup/actions_b.bin", $176, $7

KettleKin_Action19:
    .incbin "assets/setup/actions_b.bin", $17D, $7

KettleKin_Action1A:
    .incbin "assets/setup/actions_b.bin", $184, $8

KettleKin_Action1B:
    .incbin "assets/setup/actions_b.bin", $18C, $8

KettleKin_Action20:
    .incbin "assets/setup/actions_b.bin", $194, $A

KettleKin_Action21:
    .incbin "assets/setup/actions_b.bin", $19E, $A

KettleKin_Action22:
    .incbin "assets/setup/actions_b.bin", $1A8, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1AE, $1

KettleKin_Action23:
    .incbin "assets/setup/actions_b.bin", $1AF, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1B5, $1

KettleKin_Action24:
    .incbin "assets/setup/actions_b.bin", $1B6, $A

KettleKin_Action27:
    .incbin "assets/setup/actions_b.bin", $1C0, $A

KettleKin_Action28:
    .incbin "assets/setup/actions_b.bin", $1CA, $7

KettleKin_Action29:
    .incbin "assets/setup/actions_b.bin", $1D1, $7

KettleKin_Action2A:
    .incbin "assets/setup/actions_b.bin", $1D8, $8

KettleKin_Action2B:
    .incbin "assets/setup/actions_b.bin", $1E0, $8

KettleKin_Action30:
    .incbin "assets/setup/actions_b.bin", $1E8, $A

KettleKin_Action31:
    .incbin "assets/setup/actions_b.bin", $1F2, $A

KettleKin_Action32:
    .incbin "assets/setup/actions_b.bin", $1FC, $A

KettleKin_Action33:
    .incbin "assets/setup/actions_b.bin", $206, $1

Minotaur_Record:
    .incbin "assets/setup/actions_b.bin", $207, $4
    .addr .loword(Minotaur_Init)
    .addr .loword(Minotaur_ChooseIdleList)
    .addr .loword(Minotaur_ChooseAttack)
    .incbin "assets/setup/actions_b.bin", $211, $2
    .addr .loword(Minotaur_StartList)
    .addr .loword(Minotaur_HitList)
    .addr .loword(Minotaur_ActionTable)
    .incbin "assets/setup/actions_b.bin", $219, $2
    .addr .loword(Minotaur_OnDeath)
    .incbin "assets/setup/actions_b.bin", $21D, $4

Minotaur_HitList:
    .incbin "assets/setup/actions_b.bin", $221, $2

data_C2D674:
    .incbin "assets/setup/actions_b.bin", $223, $2

data_C2D676:
    .incbin "assets/setup/actions_b.bin", $225, $2

data_C2D678:
    .incbin "assets/setup/actions_b.bin", $227, $2

data_C2D67A:
    .incbin "assets/setup/actions_b.bin", $229, $2

data_C2D67C:
    .incbin "assets/setup/actions_b.bin", $22B, $2

data_C2D67E:
    .incbin "assets/setup/actions_b.bin", $22D, $2

data_C2D680:
    .incbin "assets/setup/actions_b.bin", $22F, $2

data_C2D682:
    .incbin "assets/setup/actions_b.bin", $231, $2

data_C2D684:
    .incbin "assets/setup/actions_b.bin", $233, $2

data_C2D686:
    .incbin "assets/setup/actions_b.bin", $235, $2

data_C2D688:
    .incbin "assets/setup/actions_b.bin", $237, $2

data_C2D68A:
    .incbin "assets/setup/actions_b.bin", $239, $2

data_C2D68C:
    .incbin "assets/setup/actions_b.bin", $23B, $2

data_C2D68E:
    .incbin "assets/setup/actions_b.bin", $23D, $2

Minotaur_StartList:
    .incbin "assets/setup/actions_b.bin", $23F, $3

data_C2D693:
    .incbin "assets/setup/actions_b.bin", $242, $2

data_C2D695:
    .incbin "assets/setup/actions_b.bin", $244, $2

data_C2D697:
    .incbin "assets/setup/actions_b.bin", $246, $2

data_C2D699:
    .incbin "assets/setup/actions_b.bin", $248, $2

data_C2D69B:
    .incbin "assets/setup/actions_b.bin", $24A, $2

data_C2D69D:
    .incbin "assets/setup/actions_b.bin", $24C, $2

data_C2D69F:
    .incbin "assets/setup/actions_b.bin", $24E, $2

data_C2D6A1:
    .incbin "assets/setup/actions_b.bin", $250, $2

data_C2D6A3:
    .incbin "assets/setup/actions_b.bin", $252, $2

data_C2D6A5:
    .incbin "assets/setup/actions_b.bin", $254, $2

data_C2D6A7:
    .incbin "assets/setup/actions_b.bin", $256, $2

data_C2D6A9:
    .incbin "assets/setup/actions_b.bin", $258, $2

data_C2D6AB:
    .incbin "assets/setup/actions_b.bin", $25A, $2

data_C2D6AD:
    .incbin "assets/setup/actions_b.bin", $25C, $2

data_C2D6AF:
    .incbin "assets/setup/actions_b.bin", $25E, $2

data_C2D6B1:
    .incbin "assets/setup/actions_b.bin", $260, $2

data_C2D6B3:
    .incbin "assets/setup/actions_b.bin", $262, $2

data_C2D6B5:
    .incbin "assets/setup/actions_b.bin", $264, $2

data_C2D6B7:
    .incbin "assets/setup/actions_b.bin", $266, $3

data_C2D6BA:
    .incbin "assets/setup/actions_b.bin", $269, $3

data_C2D6BD:
    .incbin "assets/setup/actions_b.bin", $26C, $3

data_C2D6C0:
    .incbin "assets/setup/actions_b.bin", $26F, $3

data_C2D6C3:
    .incbin "assets/setup/actions_b.bin", $272, $2

data_C2D6C5:
    .incbin "assets/setup/actions_b.bin", $274, $3

data_C2D6C8:
    .incbin "assets/setup/actions_b.bin", $277, $2

Minotaur_ActionTable:
    .addr .loword(Minotaur_Action00)
    .addr .loword(Minotaur_Action01)
    .addr .loword(Minotaur_Action02)
    .addr .loword(Minotaur_Action03)
    .addr .loword(Minotaur_Action04)
    .addr .loword(Minotaur_Action05)
    .addr .loword(Minotaur_Action06)
    .addr .loword(Minotaur_Action07)
    .addr .loword(Minotaur_Action08)
    .addr .loword(Minotaur_Action09)
    .addr .loword(Minotaur_Action0A)
    .addr .loword(Minotaur_Action0B)
    .addr .loword(Minotaur_Action0C)
    .addr .loword(Minotaur_Action0C)
    .addr .loword(Minotaur_Action0C)
    .addr .loword(Minotaur_Action0C)
    .addr .loword(Minotaur_Action0C)
    .addr .loword(Minotaur_Action11)
    .addr .loword(Minotaur_Action12)
    .addr .loword(Minotaur_Action13)
    .addr .loword(Minotaur_Action14)
    .addr .loword(Minotaur_Action15)
    .addr .loword(Minotaur_Action16)
    .addr .loword(Minotaur_Action17)
    .addr .loword(Minotaur_Action18)
    .addr .loword(Minotaur_Action19)
    .addr .loword(Minotaur_Action1A)
    .addr .loword(Minotaur_Action1B)
    .addr .loword(Minotaur_Action1C)
    .addr .loword(Minotaur_Action1D)
    .addr .loword(Minotaur_Action1E)
    .addr .loword(Minotaur_Action1F)
    .addr .loword(Minotaur_Action20)
    .addr .loword(Minotaur_Action21)
    .addr .loword(Minotaur_Action22)
    .addr .loword(Minotaur_Action23)
    .addr .loword(Minotaur_Action24)
    .addr .loword(Minotaur_Action25)
    .addr .loword(Minotaur_Action26)
    .addr .loword(Minotaur_Action27)
    .addr .loword(Minotaur_Action28)
    .addr .loword(Minotaur_Action29)
    .addr .loword(Minotaur_Action2A)
    .addr .loword(Minotaur_Action2B)
    .addr .loword(Minotaur_Action2C)
    .addr .loword(Minotaur_Action2D)
    .addr .loword(Minotaur_Action2E)
    .addr .loword(Minotaur_Action2F)
    .addr .loword(Minotaur_Action30)
    .addr .loword(Minotaur_Action31)
    .addr .loword(Minotaur_Action32)
    .addr .loword(Minotaur_Action33)
    .addr .loword(Minotaur_Action34)
    .addr .loword(Minotaur_Action35)
    .addr .loword(Minotaur_Action36)
    .addr .loword(Minotaur_Action37)
    .addr .loword(Minotaur_Action37)
    .addr .loword(Minotaur_Action37)
    .addr .loword(Minotaur_Action37)
    .addr .loword(Minotaur_Action37)
    .addr .loword(Minotaur_Action37)
    .addr .loword(Minotaur_Action37)
    .addr .loword(Minotaur_Action37)
    .addr .loword(Minotaur_Action37)

Minotaur_Action00:
    .incbin "assets/setup/actions_b.bin", $2F9, $7

Minotaur_Action01:
    .incbin "assets/setup/actions_b.bin", $300, $7

Minotaur_Action02:
    .incbin "assets/setup/actions_b.bin", $307, $8

Minotaur_Action03:
    .incbin "assets/setup/actions_b.bin", $30F, $8

Minotaur_Action04:
    .incbin "assets/setup/actions_b.bin", $317, $7

Minotaur_Action05:
    .incbin "assets/setup/actions_b.bin", $31E, $7

Minotaur_Action06:
    .incbin "assets/setup/actions_b.bin", $325, $8

Minotaur_Action07:
    .incbin "assets/setup/actions_b.bin", $32D, $8

Minotaur_Action08:
    .incbin "assets/setup/actions_b.bin", $335, $7

Minotaur_Action09:
    .incbin "assets/setup/actions_b.bin", $33C, $7

Minotaur_Action0A:
    .incbin "assets/setup/actions_b.bin", $343, $8

Minotaur_Action0B:
    .incbin "assets/setup/actions_b.bin", $34B, $8

Minotaur_Action0C:
    .incbin "assets/setup/actions_b.bin", $353, $7

Minotaur_Action11:
    .incbin "assets/setup/actions_b.bin", $35A, $7

Minotaur_Action12:
    .incbin "assets/setup/actions_b.bin", $361, $8

Minotaur_Action13:
    .incbin "assets/setup/actions_b.bin", $369, $8

Minotaur_Action14:
    .incbin "assets/setup/actions_b.bin", $371, $7

Minotaur_Action15:
    .incbin "assets/setup/actions_b.bin", $378, $7

Minotaur_Action16:
    .incbin "assets/setup/actions_b.bin", $37F, $8

Minotaur_Action17:
    .incbin "assets/setup/actions_b.bin", $387, $8

Minotaur_Action18:
    .incbin "assets/setup/actions_b.bin", $38F, $7

Minotaur_Action19:
    .incbin "assets/setup/actions_b.bin", $396, $7

Minotaur_Action1A:
    .incbin "assets/setup/actions_b.bin", $39D, $8

Minotaur_Action1B:
    .incbin "assets/setup/actions_b.bin", $3A5, $8

Minotaur_Action1C:
    .incbin "assets/setup/actions_b.bin", $3AD, $4
    .addr .loword(data_C2D815)

Minotaur_Action1D:
    .incbin "assets/setup/actions_b.bin", $3B3, $4
    .addr .loword(data_C2D815)

Minotaur_Action1E:
    .incbin "assets/setup/actions_b.bin", $3B9, $5
    .addr .loword(data_C2D815)

Minotaur_Action1F:
    .incbin "assets/setup/actions_b.bin", $3C0, $4

data_C2D815:
    .incbin "assets/setup/actions_b.bin", $3C4, $7
    .addr .loword(SetupObj_TestEntityOffsetHigh)
    .incbin "assets/setup/actions_b.bin", $3CD, $1

Minotaur_Action20:
    .incbin "assets/setup/actions_b.bin", $3CE, $4

Minotaur_Action21:
    .incbin "assets/setup/actions_b.bin", $3D2, $E
    .addr .loword(data_C2D86E)

Minotaur_Action22:
    .incbin "assets/setup/actions_b.bin", $3E2, $4

Minotaur_Action23:
    .incbin "assets/setup/actions_b.bin", $3E6, $E
    .addr .loword(data_C2D86E)

Minotaur_Action24:
    .incbin "assets/setup/actions_b.bin", $3F6, $5

Minotaur_Action25:
    .incbin "assets/setup/actions_b.bin", $3FB, $E
    .addr .loword(data_C2D86E)

Minotaur_Action26:
    .incbin "assets/setup/actions_b.bin", $40B, $5

Minotaur_Action27:
    .incbin "assets/setup/actions_b.bin", $410, $D

data_C2D86E:
    .incbin "assets/setup/actions_b.bin", $41D, $9
    .addr .loword(SetupObj_StepWithSlideZero)
    .incbin "assets/setup/actions_b.bin", $428, $1

Minotaur_Action28:
    .incbin "assets/setup/actions_b.bin", $429, $4

Minotaur_Action29:
    .incbin "assets/setup/actions_b.bin", $42D, $4

Minotaur_Action2A:
    .incbin "assets/setup/actions_b.bin", $431, $5

Minotaur_Action2B:
    .incbin "assets/setup/actions_b.bin", $436, $5

Minotaur_Action2C:
    .incbin "assets/setup/actions_b.bin", $43B, $4

Minotaur_Action2D:
    .incbin "assets/setup/actions_b.bin", $43F, $4

Minotaur_Action2E:
    .incbin "assets/setup/actions_b.bin", $443, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $449, $1

Minotaur_Action2F:
    .incbin "assets/setup/actions_b.bin", $44A, $7

Minotaur_Action30:
    .incbin "assets/setup/actions_b.bin", $451, $7

Minotaur_Action31:
    .incbin "assets/setup/actions_b.bin", $458, $7

Minotaur_Action32:
    .incbin "assets/setup/actions_b.bin", $45F, $B

Minotaur_Action33:
    .incbin "assets/setup/actions_b.bin", $46A, $4
    .addr .loword(SetupObj_FadeToNormalPalettes)
    .incbin "assets/setup/actions_b.bin", $470, $1

Minotaur_Action34:
    .incbin "assets/setup/actions_b.bin", $471, $4
    .addr .loword(SetupObj_EndWhenNearOrTimeout)
    .incbin "assets/setup/actions_b.bin", $477, $1

Minotaur_Action35:
    .incbin "assets/setup/actions_b.bin", $478, $1
    .addr .loword(SetupObj_FadeToGlowPalettes)
    .incbin "assets/setup/actions_b.bin", $47B, $1
    .addr .loword(SetupObj_EndAfterGlow)
    .incbin "assets/setup/actions_b.bin", $47E, $1

Minotaur_Action36:
    .incbin "assets/setup/actions_b.bin", $47F, $7

Minotaur_Action37:
    .incbin "assets/setup/actions_b.bin", $486, $1

Aegagropilon_Record:
    .incbin "assets/setup/actions_b.bin", $487, $4
    .addr .loword(Aegagropilon_Init)
    .addr .loword(Aegagropilon_ChooseIdleList)
    .addr .loword(Aegagropilon_ChooseAttack)
    .addr .loword(Aegagropilon_ChooseHitList)
    .addr .loword(Aegagropilon_StartList)
    .addr .loword(Aegagropilon_HitList)
    .addr .loword(Aegagropilon_ActionTable)
    .incbin "assets/setup/actions_b.bin", $499, $2
    .addr .loword(Aegagropilon_OnDeath)
    .incbin "assets/setup/actions_b.bin", $49D, $4

Aegagropilon_StartList:
    .incbin "assets/setup/actions_b.bin", $4A1, $2

Aegagropilon_HitList:
    .incbin "assets/setup/actions_b.bin", $4A3, $2

data_C2D8F6:
    .incbin "assets/setup/actions_b.bin", $4A5, $2

data_C2D8F8:
    .incbin "assets/setup/actions_b.bin", $4A7, $2

data_C2D8FA:
    .incbin "assets/setup/actions_b.bin", $4A9, $2

data_C2D8FC:
    .incbin "assets/setup/actions_b.bin", $4AB, $2

data_C2D8FE:
    .incbin "assets/setup/actions_b.bin", $4AD, $2

data_C2D900:
    .incbin "assets/setup/actions_b.bin", $4AF, $2

data_C2D902:
    .incbin "assets/setup/actions_b.bin", $4B1, $2

data_C2D904:
    .incbin "assets/setup/actions_b.bin", $4B3, $2

data_C2D906:
    .incbin "assets/setup/actions_b.bin", $4B5, $2

data_C2D908:
    .incbin "assets/setup/actions_b.bin", $4B7, $5

data_C2D90D:
    .incbin "assets/setup/actions_b.bin", $4BC, $2

data_C2D90F:
    .incbin "assets/setup/actions_b.bin", $4BE, $2

data_C2D911:
    .incbin "assets/setup/actions_b.bin", $4C0, $5

data_C2D916:
    .incbin "assets/setup/actions_b.bin", $4C5, $4

Aegagropilon_ActionTable:
    .addr .loword(Aegagropilon_Action00)
    .addr .loword(Aegagropilon_Action00)
    .addr .loword(Aegagropilon_Action00)
    .addr .loword(Aegagropilon_Action00)
    .addr .loword(Aegagropilon_Action04)
    .addr .loword(Aegagropilon_Action05)
    .addr .loword(Aegagropilon_Action06)
    .addr .loword(Aegagropilon_Action07)
    .addr .loword(Aegagropilon_Action08)
    .addr .loword(Aegagropilon_Action09)
    .addr .loword(Aegagropilon_Action0A)
    .addr .loword(Aegagropilon_Action0B)
    .addr .loword(Aegagropilon_Action0C)
    .addr .loword(Aegagropilon_Action0D)
    .addr .loword(Aegagropilon_Action0E)
    .addr .loword(Aegagropilon_Action0F)
    .addr .loword(Aegagropilon_Action10)
    .addr .loword(Aegagropilon_Action11)
    .addr .loword(Aegagropilon_Action12)
    .addr .loword(Aegagropilon_Action13)
    .addr .loword(Aegagropilon_Action14)
    .addr .loword(Aegagropilon_Action15)
    .addr .loword(Aegagropilon_Action16)
    .addr .loword(Aegagropilon_Action17)
    .addr .loword(Aegagropilon_Action18)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)
    .addr .loword(Aegagropilon_Action19)

Aegagropilon_Action00:
    .incbin "assets/setup/actions_b.bin", $529, $7

Aegagropilon_Action04:
    .incbin "assets/setup/actions_b.bin", $530, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $536, $1

Aegagropilon_Action05:
    .incbin "assets/setup/actions_b.bin", $537, $4
    .addr .loword(data_C2D997)

Aegagropilon_Action06:
    .incbin "assets/setup/actions_b.bin", $53D, $4
    .addr .loword(data_C2D997)

Aegagropilon_Action07:
    .incbin "assets/setup/actions_b.bin", $543, $3

data_C2D997:
    .incbin "assets/setup/actions_b.bin", $546, $7

Aegagropilon_Action08:
    .incbin "assets/setup/actions_b.bin", $54D, $7

Aegagropilon_Action09:
    .incbin "assets/setup/actions_b.bin", $554, $C

Aegagropilon_Action0A:
    .incbin "assets/setup/actions_b.bin", $560, $13
    .addr .loword(Aegagropilon_MoveWithGravity)
    .incbin "assets/setup/actions_b.bin", $575, $1
    .addr .loword(Aegagropilon_TestHigh)
    .incbin "assets/setup/actions_b.bin", $578, $1

Aegagropilon_Action0B:
    .incbin "assets/setup/actions_b.bin", $579, $1
    .addr .loword(SetupObj_SteerTowardTarget)
    .incbin "assets/setup/actions_b.bin", $57C, $4

Aegagropilon_Action0C:
    .incbin "assets/setup/actions_b.bin", $580, $1E
    .addr .loword(Aegagropilon_MoveWithGravity)
    .incbin "assets/setup/actions_b.bin", $5A0, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_b.bin", $5A3, $1

Aegagropilon_Action0D:
    .incbin "assets/setup/actions_b.bin", $5A4, $4
    .addr .loword(SetupObj_AimAtTargetSpeed12)
    .incbin "assets/setup/actions_b.bin", $5AA, $4
    .addr .loword(SetupObj_MoveRebounding)
    .incbin "assets/setup/actions_b.bin", $5B0, $4

Aegagropilon_Action0E:
    .incbin "assets/setup/actions_b.bin", $5B4, $11
    .addr .loword(SetupObj_AimAtTargetSpeed12)
    .incbin "assets/setup/actions_b.bin", $5C7, $4
    .addr .loword(SetupObj_MoveRebounding)
    .incbin "assets/setup/actions_b.bin", $5CD, $4

Aegagropilon_Action0F:
    .incbin "assets/setup/actions_b.bin", $5D1, $C

Aegagropilon_Action10:
    .incbin "assets/setup/actions_b.bin", $5DD, $13
    .addr .loword(Aegagropilon_MoveWithGravity)
    .incbin "assets/setup/actions_b.bin", $5F2, $1
    .addr .loword(Aegagropilon_TestHigh)
    .incbin "assets/setup/actions_b.bin", $5F5, $1

Aegagropilon_Action11:
    .incbin "assets/setup/actions_b.bin", $5F6, $1E
    .addr .loword(Aegagropilon_MoveWithGravity)
    .incbin "assets/setup/actions_b.bin", $616, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_b.bin", $619, $1

Aegagropilon_Action12:
    .incbin "assets/setup/actions_b.bin", $61A, $4

Aegagropilon_Action13:
    .incbin "assets/setup/actions_b.bin", $61E, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $624, $1

Aegagropilon_Action14:
    .incbin "assets/setup/actions_b.bin", $625, $9
    .addr .loword(Aegagropilon_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $630, $4

Aegagropilon_Action15:
    .incbin "assets/setup/actions_b.bin", $634, $4
    .addr .loword(Aegagropilon_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $63A, $4

Aegagropilon_Action16:
    .incbin "assets/setup/actions_b.bin", $63E, $1
    .addr .loword(Aegagropilon_MarkHitOnTarget)
    .incbin "assets/setup/actions_b.bin", $641, $4
    .addr .loword(SetupObj_MarkHitOnTarget)
    .incbin "assets/setup/actions_b.bin", $647, $1
    .addr .loword(Aegagropilon_ReleaseTarget)
    .incbin "assets/setup/actions_b.bin", $64A, $4

Aegagropilon_Action17:
    .incbin "assets/setup/actions_b.bin", $64E, $C

Aegagropilon_Action18:
    .incbin "assets/setup/actions_b.bin", $65A, $9

Aegagropilon_Action19:
    .incbin "assets/setup/actions_b.bin", $663, $1E

Aegagropilon_WalkLists:
    .addr .loword(data_C2D8FE)
    .addr .loword(data_C2D8F8)
    .addr .loword(data_C2D8FC)
    .addr .loword(data_C2D8FA)
    .addr .loword(data_C2D902)
    .addr .loword(data_C2D904)
    .addr .loword(data_C2D90D)
    .addr .loword(data_C2D90F)
    .addr .loword(data_C2D911)
    .addr .loword(data_C2D911)
    .addr .loword(Aegagropilon_HitList)
    .addr .loword(data_C2D8F6)

SpikeyTiger_Record:
    .incbin "assets/setup/actions_b.bin", $699, $4
    .addr .loword(SpikeyTiger_Init)
    .addr .loword(SpikeyTiger_ChooseIdleList)
    .addr .loword(SpikeyTiger_ChooseAttack)
    .addr .loword(SpikeyTiger_ChooseHitList)
    .addr .loword(SpikeyTiger_StartList)
    .incbin "assets/setup/actions_b.bin", $6A7, $2
    .addr .loword(SpikeyTiger_ActionTable)
    .incbin "assets/setup/actions_b.bin", $6AB, $2
    .addr .loword(SpikeyTiger_OnDeath)
    .incbin "assets/setup/actions_b.bin", $6AF, $4

SpikeyTiger_StartList:
    .incbin "assets/setup/actions_b.bin", $6B3, $4

data_C2DB08:
    .incbin "assets/setup/actions_b.bin", $6B7, $2

data_C2DB0A:
    .incbin "assets/setup/actions_b.bin", $6B9, $2

data_C2DB0C:
    .incbin "assets/setup/actions_b.bin", $6BB, $2

data_C2DB0E:
    .incbin "assets/setup/actions_b.bin", $6BD, $2

data_C2DB10:
    .incbin "assets/setup/actions_b.bin", $6BF, $2

data_C2DB12:
    .incbin "assets/setup/actions_b.bin", $6C1, $2

data_C2DB14:
    .incbin "assets/setup/actions_b.bin", $6C3, $2

data_C2DB16:
    .incbin "assets/setup/actions_b.bin", $6C5, $3

data_C2DB19:
    .incbin "assets/setup/actions_b.bin", $6C8, $3

data_C2DB1C:
    .incbin "assets/setup/actions_b.bin", $6CB, $6

data_C2DB22:
    .incbin "assets/setup/actions_b.bin", $6D1, $4

data_C2DB26:
    .incbin "assets/setup/actions_b.bin", $6D5, $3

data_C2DB29:
    .incbin "assets/setup/actions_b.bin", $6D8, $5

data_C2DB2E:
    .incbin "assets/setup/actions_b.bin", $6DD, $5

data_C2DB33:
    .incbin "assets/setup/actions_b.bin", $6E2, $5

data_C2DB38:
    .incbin "assets/setup/actions_b.bin", $6E7, $3

data_C2DB3B:
    .incbin "assets/setup/actions_b.bin", $6EA, $3

data_C2DB3E:
    .incbin "assets/setup/actions_b.bin", $6ED, $5

data_C2DB43:
    .incbin "assets/setup/actions_b.bin", $6F2, $5

data_C2DB48:
    .incbin "assets/setup/actions_b.bin", $6F7, $5

SpikeyTiger_ActionTable:
    .addr .loword(SpikeyTiger_Action00)
    .addr .loword(SpikeyTiger_Action01)
    .addr .loword(SpikeyTiger_Action02)
    .addr .loword(SpikeyTiger_Action03)
    .addr .loword(SpikeyTiger_Action04)
    .addr .loword(SpikeyTiger_Action05)
    .addr .loword(SpikeyTiger_Action06)
    .addr .loword(SpikeyTiger_Action07)
    .addr .loword(SpikeyTiger_Action08)
    .addr .loword(SpikeyTiger_Action09)
    .addr .loword(SpikeyTiger_Action0A)
    .addr .loword(SpikeyTiger_Action0B)
    .addr .loword(SpikeyTiger_Action0C)
    .addr .loword(SpikeyTiger_Action0D)
    .addr .loword(SpikeyTiger_Action0E)
    .addr .loword(SpikeyTiger_Action0F)
    .addr .loword(SpikeyTiger_Action10)
    .addr .loword(SpikeyTiger_Action11)
    .addr .loword(SpikeyTiger_Action12)
    .addr .loword(SpikeyTiger_Action13)
    .addr .loword(SpikeyTiger_Action14)
    .addr .loword(SpikeyTiger_Action15)
    .addr .loword(SpikeyTiger_Action16)
    .addr .loword(SpikeyTiger_Action17)
    .addr .loword(SpikeyTiger_Action18)
    .addr .loword(SpikeyTiger_Action19)
    .addr .loword(SpikeyTiger_Action1A)
    .addr .loword(SpikeyTiger_Action1B)
    .addr .loword(SpikeyTiger_Action1C)
    .addr .loword(SpikeyTiger_Action1D)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)
    .addr .loword(SpikeyTiger_Action1E)

SpikeyTiger_Action00:
    .incbin "assets/setup/actions_b.bin", $75C, $8

SpikeyTiger_Action01:
    .incbin "assets/setup/actions_b.bin", $764, $8

SpikeyTiger_Action02:
    .incbin "assets/setup/actions_b.bin", $76C, $4
    .addr .loword(SpikeyTiger_StartDeath)
    .incbin "assets/setup/actions_b.bin", $772, $1
    .addr .loword(SpikeyTiger_DeathStep)
    .incbin "assets/setup/actions_b.bin", $775, $4

SpikeyTiger_Action03:
    .incbin "assets/setup/actions_b.bin", $779, $8

SpikeyTiger_Action04:
    .incbin "assets/setup/actions_b.bin", $781, $8

SpikeyTiger_Action05:
    .incbin "assets/setup/actions_b.bin", $789, $4

SpikeyTiger_Action06:
    .incbin "assets/setup/actions_b.bin", $78D, $B

SpikeyTiger_Action07:
    .incbin "assets/setup/actions_b.bin", $798, $B

SpikeyTiger_Action08:
    .incbin "assets/setup/actions_b.bin", $7A3, $4

SpikeyTiger_Action09:
    .incbin "assets/setup/actions_b.bin", $7A7, $1B
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $7C4, $4

SpikeyTiger_Action0A:
    .incbin "assets/setup/actions_b.bin", $7C8, $7

SpikeyTiger_Action0B:
    .incbin "assets/setup/actions_b.bin", $7CF, $7

SpikeyTiger_Action0C:
    .incbin "assets/setup/actions_b.bin", $7D6, $7

SpikeyTiger_Action0D:
    .incbin "assets/setup/actions_b.bin", $7DD, $4
    .addr .loword(SpikeyTiger_EndEffect)
    .incbin "assets/setup/actions_b.bin", $7E3, $1

SpikeyTiger_Action0E:
    .incbin "assets/setup/actions_b.bin", $7E4, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $7EA, $1

SpikeyTiger_Action0F:
    .incbin "assets/setup/actions_b.bin", $7EB, $4

SpikeyTiger_Action10:
    .incbin "assets/setup/actions_b.bin", $7EF, $4

SpikeyTiger_Action11:
    .incbin "assets/setup/actions_b.bin", $7F3, $19
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $80E, $1
    .addr .loword(SetupObj_LandBelowHeight32)
    .incbin "assets/setup/actions_b.bin", $811, $1

SpikeyTiger_Action12:
    .incbin "assets/setup/actions_b.bin", $812, $21

SpikeyTiger_Action13:
    .incbin "assets/setup/actions_b.bin", $833, $9
    .addr .loword(SetupObj_SteerTowardTarget)
    .incbin "assets/setup/actions_b.bin", $83E, $4

SpikeyTiger_Action14:
    .incbin "assets/setup/actions_b.bin", $842, $4
    .addr .loword(SetupObj_AimAtTargetSpeed12)
    .incbin "assets/setup/actions_b.bin", $848, $4
    .addr .loword(SetupObj_MoveRebounding)
    .incbin "assets/setup/actions_b.bin", $84E, $4

SpikeyTiger_Action15:
    .incbin "assets/setup/actions_b.bin", $852, $7
    .addr .loword(SpikeyTiger_PinTarget)
    .incbin "assets/setup/actions_b.bin", $85B, $1

SpikeyTiger_Action16:
    .incbin "assets/setup/actions_b.bin", $85C, $1
    .addr .loword(SpikeyTiger_ReleaseTarget)
    .incbin "assets/setup/actions_b.bin", $85F, $1
    .addr .loword(SetupObj_MarkHitOnTarget)
    .incbin "assets/setup/actions_b.bin", $862, $4

SpikeyTiger_Action17:
    .incbin "assets/setup/actions_b.bin", $866, $13

SpikeyTiger_Action18:
    .incbin "assets/setup/actions_b.bin", $879, $13

SpikeyTiger_Action19:
    .incbin "assets/setup/actions_b.bin", $88C, $13

SpikeyTiger_Action1A:
    .incbin "assets/setup/actions_b.bin", $89F, $B

SpikeyTiger_Action1B:
    .incbin "assets/setup/actions_b.bin", $8AA, $13

SpikeyTiger_Action1C:
    .incbin "assets/setup/actions_b.bin", $8BD, $13

SpikeyTiger_Action1D:
    .incbin "assets/setup/actions_b.bin", $8D0, $13

SpikeyTiger_Action1E:
    .incbin "assets/setup/actions_b.bin", $8E3, $1

BitingLizard_Record:
    .incbin "assets/setup/actions_b.bin", $8E4, $4
    .addr .loword(BitingLizard_Init)
    .addr .loword(BitingLizard_ChooseIdleList)
    .addr .loword(BitingLizard_ChooseAttack)
    .addr .loword(BitingLizard_ChooseHitList)
    .addr .loword(BitingLizard_StartList)
    .addr .loword(BitingLizard_HitList)
    .addr .loword(BitingLizard_ActionTable)
    .incbin "assets/setup/actions_b.bin", $8F6, $2
    .addr .loword(BitingLizard_OnDeath)
    .incbin "assets/setup/actions_b.bin", $8FA, $2
    .addr .loword(BitingLizard_ExtraStates)

BitingLizard_ExtraStates:
    .addr .loword(BitingLizard_DeathStart)
    .incbin "assets/setup/actions_b.bin", $900, $2
    .addr .loword(BitingLizard_DeathFlicker)
    .addr .loword(BitingLizard_DeathEnd)

BitingLizard_StartList:
    .incbin "assets/setup/actions_b.bin", $906, $3

BitingLizard_HitList:
    .incbin "assets/setup/actions_b.bin", $909, $2

data_C2DD5C:
    .incbin "assets/setup/actions_b.bin", $90B, $2

data_C2DD5E:
    .incbin "assets/setup/actions_b.bin", $90D, $2

data_C2DD60:
    .incbin "assets/setup/actions_b.bin", $90F, $3

data_C2DD63:
    .incbin "assets/setup/actions_b.bin", $912, $4

data_C2DD67:
    .incbin "assets/setup/actions_b.bin", $916, $2

data_C2DD69:
    .incbin "assets/setup/actions_b.bin", $918, $2

data_C2DD6B:
    .incbin "assets/setup/actions_b.bin", $91A, $2

data_C2DD6D:
    .incbin "assets/setup/actions_b.bin", $91C, $2

data_C2DD6F:
    .incbin "assets/setup/actions_b.bin", $91E, $2

data_C2DD71:
    .incbin "assets/setup/actions_b.bin", $920, $2

data_C2DD73:
    .incbin "assets/setup/actions_b.bin", $922, $2

data_C2DD75:
    .incbin "assets/setup/actions_b.bin", $924, $2

data_C2DD77:
    .incbin "assets/setup/actions_b.bin", $926, $3

data_C2DD7A:
    .incbin "assets/setup/actions_b.bin", $929, $2

data_C2DD7C:
    .incbin "assets/setup/actions_b.bin", $92B, $2

data_C2DD7E:
    .incbin "assets/setup/actions_b.bin", $92D, $2

data_C2DD80:
    .incbin "assets/setup/actions_b.bin", $92F, $2

data_C2DD82:
    .incbin "assets/setup/actions_b.bin", $931, $2

data_C2DD84:
    .incbin "assets/setup/actions_b.bin", $933, $2

data_C2DD86:
    .incbin "assets/setup/actions_b.bin", $935, $3

data_C2DD89:
    .incbin "assets/setup/actions_b.bin", $938, $3

data_C2DD8C:
    .incbin "assets/setup/actions_b.bin", $93B, $3

data_C2DD8F:
    .incbin "assets/setup/actions_b.bin", $93E, $3

data_C2DD92:
    .incbin "assets/setup/actions_b.bin", $941, $2

BitingLizard_ActionTable:
    .addr .loword(BitingLizard_Action00)
    .addr .loword(BitingLizard_Action01)
    .addr .loword(BitingLizard_Action02)
    .addr .loword(BitingLizard_Action03)
    .addr .loword(BitingLizard_Action04)
    .addr .loword(BitingLizard_Action05)
    .addr .loword(BitingLizard_Action06)
    .addr .loword(BitingLizard_Action07)
    .addr .loword(BitingLizard_Action08)
    .addr .loword(BitingLizard_Action09)
    .addr .loword(BitingLizard_Action0A)
    .addr .loword(BitingLizard_Action0B)
    .addr .loword(BitingLizard_Action0C)
    .addr .loword(BitingLizard_Action0D)
    .addr .loword(BitingLizard_Action0D)
    .addr .loword(BitingLizard_Action0D)
    .addr .loword(BitingLizard_Action0D)
    .addr .loword(BitingLizard_Action0D)
    .addr .loword(BitingLizard_Action12)
    .addr .loword(BitingLizard_Action13)
    .addr .loword(BitingLizard_Action14)
    .addr .loword(BitingLizard_Action15)
    .addr .loword(BitingLizard_Action16)
    .addr .loword(BitingLizard_Action17)
    .addr .loword(BitingLizard_Action18)
    .addr .loword(BitingLizard_Action19)
    .addr .loword(BitingLizard_Action19)
    .addr .loword(BitingLizard_Action19)
    .addr .loword(BitingLizard_Action19)
    .addr .loword(BitingLizard_Action19)
    .addr .loword(BitingLizard_Action1E)
    .addr .loword(BitingLizard_Action1F)
    .addr .loword(BitingLizard_Action20)
    .addr .loword(BitingLizard_Action21)
    .addr .loword(BitingLizard_Action22)
    .addr .loword(BitingLizard_Action23)
    .addr .loword(BitingLizard_Action24)
    .addr .loword(BitingLizard_Action25)
    .addr .loword(BitingLizard_Action26)
    .addr .loword(BitingLizard_Action27)
    .addr .loword(BitingLizard_Action28)
    .addr .loword(BitingLizard_Action29)
    .addr .loword(BitingLizard_Action2A)
    .addr .loword(BitingLizard_Action2B)
    .addr .loword(BitingLizard_Action2C)
    .addr .loword(BitingLizard_Action2C)
    .addr .loword(BitingLizard_Action2C)
    .addr .loword(BitingLizard_Action2C)

BitingLizard_Action00:
    .incbin "assets/setup/actions_b.bin", $9A3, $7
    .addr .loword(BitingLizard_TestNearTarget)
    .incbin "assets/setup/actions_b.bin", $9AC, $1

BitingLizard_Action01:
    .incbin "assets/setup/actions_b.bin", $9AD, $4

BitingLizard_Action02:
    .incbin "assets/setup/actions_b.bin", $9B1, $11
    .addr .loword(SetupObj_SetRandomSpeed)
    .incbin "assets/setup/actions_b.bin", $9C4, $6
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $9CC, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_b.bin", $9CF, $1

BitingLizard_Action03:
    .incbin "assets/setup/actions_b.bin", $9D0, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $9D6, $1

BitingLizard_Action04:
    .incbin "assets/setup/actions_b.bin", $9D7, $4
    .addr .loword(BitingLizard_LoadLizardStats)
    .incbin "assets/setup/actions_b.bin", $9DD, $B

BitingLizard_Action05:
    .incbin "assets/setup/actions_b.bin", $9E8, $7

BitingLizard_Action06:
    .incbin "assets/setup/actions_b.bin", $9EF, $7

BitingLizard_Action07:
    .incbin "assets/setup/actions_b.bin", $9F6, $8

BitingLizard_Action08:
    .incbin "assets/setup/actions_b.bin", $9FE, $8

BitingLizard_Action09:
    .incbin "assets/setup/actions_b.bin", $A06, $7

BitingLizard_Action0A:
    .incbin "assets/setup/actions_b.bin", $A0D, $7

BitingLizard_Action0B:
    .incbin "assets/setup/actions_b.bin", $A14, $8

BitingLizard_Action0C:
    .incbin "assets/setup/actions_b.bin", $A1C, $8

BitingLizard_Action0D:
    .incbin "assets/setup/actions_b.bin", $A24, $4
    .addr .loword(BitingLizard_GrabTarget)
    .incbin "assets/setup/actions_b.bin", $A2A, $1

BitingLizard_Action12:
    .incbin "assets/setup/actions_b.bin", $A2B, $4
    .addr .loword(BitingLizard_GrabTarget)
    .incbin "assets/setup/actions_b.bin", $A31, $1

BitingLizard_Action13:
    .incbin "assets/setup/actions_b.bin", $A32, $5
    .addr .loword(BitingLizard_GrabTarget)
    .incbin "assets/setup/actions_b.bin", $A39, $1

BitingLizard_Action14:
    .incbin "assets/setup/actions_b.bin", $A3A, $5
    .addr .loword(BitingLizard_GrabTarget)
    .incbin "assets/setup/actions_b.bin", $A41, $1

BitingLizard_Action15:
    .incbin "assets/setup/actions_b.bin", $A42, $4
    .addr .loword(SetupObj_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $A48, $1

BitingLizard_Action16:
    .incbin "assets/setup/actions_b.bin", $A49, $4
    .addr .loword(SetupObj_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $A4F, $1

BitingLizard_Action17:
    .incbin "assets/setup/actions_b.bin", $A50, $5
    .addr .loword(SetupObj_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $A57, $1

BitingLizard_Action18:
    .incbin "assets/setup/actions_b.bin", $A58, $5
    .addr .loword(SetupObj_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $A5F, $1

BitingLizard_Action19:
    .incbin "assets/setup/actions_b.bin", $A60, $A

BitingLizard_Action1E:
    .incbin "assets/setup/actions_b.bin", $A6A, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $A70, $1

BitingLizard_Action1F:
    .incbin "assets/setup/actions_b.bin", $A71, $7
    .addr .loword(BitingLizard_LoadAttack)
    .incbin "assets/setup/actions_b.bin", $A7A, $1
    .addr .loword(SetupObj_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $A7D, $1

BitingLizard_Action20:
    .incbin "assets/setup/actions_b.bin", $A7E, $4
    .addr .loword(BitingLizard_SpitTarget)
    .incbin "assets/setup/actions_b.bin", $A84, $1
    .addr .loword(SetupObj_MarkHitOnTarget)
    .incbin "assets/setup/actions_b.bin", $A87, $1
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $A8A, $1

BitingLizard_Action21:
    .incbin "assets/setup/actions_b.bin", $A8B, $4
    .addr .loword(BitingLizard_ReleaseTarget)
    .incbin "assets/setup/actions_b.bin", $A91, $4

BitingLizard_Action22:
    .incbin "assets/setup/actions_b.bin", $A95, $11
    .addr .loword(SetupObj_SetRandomSpeed)
    .incbin "assets/setup/actions_b.bin", $AA8, $6
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $AB0, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_b.bin", $AB3, $4

BitingLizard_Action23:
    .incbin "assets/setup/actions_b.bin", $AB7, $7

BitingLizard_Action24:
    .incbin "assets/setup/actions_b.bin", $ABE, $4
    .addr .loword(BitingLizard_LoadLizardStats)
    .incbin "assets/setup/actions_b.bin", $AC4, $1
    .addr .loword(BitingLizard_RestorePalette)
    .incbin "assets/setup/actions_b.bin", $AC7, $1

BitingLizard_Action25:
    .incbin "assets/setup/actions_b.bin", $AC8, $4
    .addr .loword(BitingLizard_SpitTarget)
    .incbin "assets/setup/actions_b.bin", $ACE, $1
    .addr .loword(SetupObj_MarkHitOnTarget)
    .incbin "assets/setup/actions_b.bin", $AD1, $4

BitingLizard_Action26:
    .incbin "assets/setup/actions_b.bin", $AD5, $11
    .addr .loword(data_C2DF71)

BitingLizard_Action27:
    .incbin "assets/setup/actions_b.bin", $AE8, $11
    .addr .loword(data_C2DF71)

BitingLizard_Action28:
    .incbin "assets/setup/actions_b.bin", $AFB, $12
    .addr .loword(data_C2DF71)

BitingLizard_Action29:
    .incbin "assets/setup/actions_b.bin", $B0F, $11

data_C2DF71:
    .incbin "assets/setup/actions_b.bin", $B20, $B
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $B2D, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_b.bin", $B30, $1

BitingLizard_Action2A:
    .incbin "assets/setup/actions_b.bin", $B31, $1
    .addr .loword(BitingLizard_LoadLizardStats)
    .incbin "assets/setup/actions_b.bin", $B34, $1
    .addr .loword(BitingLizard_RestorePalette)
    .incbin "assets/setup/actions_b.bin", $B37, $B

BitingLizard_Action2B:
    .incbin "assets/setup/actions_b.bin", $B42, $A

BitingLizard_Action2C:
    .incbin "assets/setup/actions_b.bin", $B4C, $1

Gigas_Record:
    .incbin "assets/setup/actions_b.bin", $B4D, $4
    .addr .loword(Gigas_Init)
    .addr .loword(Gigas_ChooseIdleList)
    .addr .loword(Gigas_ChooseAttack)
    .incbin "assets/setup/actions_b.bin", $B57, $2
    .addr .loword(Gigas_StartList)
    .addr .loword(Gigas_HitList)
    .addr .loword(Gigas_ActionTable)
    .incbin "assets/setup/actions_b.bin", $B5F, $2
    .addr .loword(Gigas_OnDeath)
    .incbin "assets/setup/actions_b.bin", $B63, $4

Gigas_StartList:
    .incbin "assets/setup/actions_b.bin", $B67, $2

Gigas_HitList:
    .incbin "assets/setup/actions_b.bin", $B69, $2

data_C2DFBC:
    .incbin "assets/setup/actions_b.bin", $B6B, $2

data_C2DFBE:
    .incbin "assets/setup/actions_b.bin", $B6D, $2

data_C2DFC0:
    .incbin "assets/setup/actions_b.bin", $B6F, $2

data_C2DFC2:
    .incbin "assets/setup/actions_b.bin", $B71, $6

data_C2DFC8:
    .incbin "assets/setup/actions_b.bin", $B77, $2

data_C2DFCA:
    .incbin "assets/setup/actions_b.bin", $B79, $2

data_C2DFCC:
    .incbin "assets/setup/actions_b.bin", $B7B, $2

data_C2DFCE:
    .incbin "assets/setup/actions_b.bin", $B7D, $2

data_C2DFD0:
    .incbin "assets/setup/actions_b.bin", $B7F, $2

data_C2DFD2:
    .incbin "assets/setup/actions_b.bin", $B81, $2

data_C2DFD4:
    .incbin "assets/setup/actions_b.bin", $B83, $2

data_C2DFD6:
    .incbin "assets/setup/actions_b.bin", $B85, $3

data_C2DFD9:
    .incbin "assets/setup/actions_b.bin", $B88, $3

data_C2DFDC:
    .incbin "assets/setup/actions_b.bin", $B8B, $3

data_C2DFDF:
    .incbin "assets/setup/actions_b.bin", $B8E, $2

data_C2DFE1:
    .incbin "assets/setup/actions_b.bin", $B90, $2

data_C2DFE3:
    .incbin "assets/setup/actions_b.bin", $B92, $2

data_C2DFE5:
    .incbin "assets/setup/actions_b.bin", $B94, $2

Gigas_ActionTable:
    .addr .loword(Gigas_Action00)
    .addr .loword(Gigas_Action01)
    .addr .loword(Gigas_Action02)
    .addr .loword(Gigas_Action03)
    .addr .loword(Gigas_Action04)
    .addr .loword(Gigas_Action05)
    .addr .loword(Gigas_Action06)
    .addr .loword(Gigas_Action07)
    .addr .loword(Gigas_Action08)
    .addr .loword(Gigas_Action09)
    .addr .loword(Gigas_Action09)
    .addr .loword(Gigas_Action09)
    .addr .loword(Gigas_Action0C)
    .addr .loword(Gigas_Action0D)
    .addr .loword(Gigas_Action0E)
    .addr .loword(Gigas_Action0F)
    .addr .loword(Gigas_Action0F)
    .addr .loword(Gigas_Action11)
    .addr .loword(Gigas_Action11)
    .addr .loword(Gigas_Action13)
    .addr .loword(Gigas_Action14)
    .addr .loword(Gigas_Action15)
    .addr .loword(Gigas_Action15)
    .addr .loword(Gigas_Action17)
    .addr .loword(Gigas_Action18)
    .addr .loword(Gigas_Action19)
    .addr .loword(Gigas_Action1A)
    .addr .loword(Gigas_Action1B)
    .addr .loword(Gigas_Action1C)
    .addr .loword(Gigas_Action1D)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)
    .addr .loword(Gigas_Action1E)

Gigas_Action14:
    .incbin "assets/setup/actions_b.bin", $BF6, $2
    .addr .loword(data_C2E04C)

Gigas_Action00:
    .incbin "assets/setup/actions_b.bin", $BFA, $1

data_C2E04C:
    .incbin "assets/setup/actions_b.bin", $BFB, $7

Gigas_Action01:
    .incbin "assets/setup/actions_b.bin", $C02, $2
    .addr .loword(data_C2E058)

Gigas_Action02:
    .incbin "assets/setup/actions_b.bin", $C06, $1

data_C2E058:
    .incbin "assets/setup/actions_b.bin", $C07, $7

Gigas_Action03:
    .incbin "assets/setup/actions_b.bin", $C0E, $4

Gigas_Action04:
    .incbin "assets/setup/actions_b.bin", $C12, $E

Gigas_Action05:
    .incbin "assets/setup/actions_b.bin", $C20, $13

Gigas_Action06:
    .incbin "assets/setup/actions_b.bin", $C33, $4
    .addr .loword(Gigas_ChaseTarget)
    .incbin "assets/setup/actions_b.bin", $C39, $E

Gigas_Action07:
    .incbin "assets/setup/actions_b.bin", $C47, $7

Gigas_Action08:
    .incbin "assets/setup/actions_b.bin", $C4E, $7

Gigas_Action09:
    .incbin "assets/setup/actions_b.bin", $C55, $7

Gigas_Action0C:
    .incbin "assets/setup/actions_b.bin", $C5C, $7

Gigas_Action0D:
    .incbin "assets/setup/actions_b.bin", $C63, $B

Gigas_Action0E:
    .incbin "assets/setup/actions_b.bin", $C6E, $B

Gigas_Action0F:
    .incbin "assets/setup/actions_b.bin", $C79, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $C7F, $1

Gigas_Action11:
    .incbin "assets/setup/actions_b.bin", $C80, $1
    .addr .loword(Gigas_SpawnOrbs)
    .incbin "assets/setup/actions_b.bin", $C83, $6

Gigas_Action13:
    .incbin "assets/setup/actions_b.bin", $C89, $B

Gigas_Action15:
    .incbin "assets/setup/actions_b.bin", $C94, $7

Gigas_Action17:
    .incbin "assets/setup/actions_b.bin", $C9B, $7

Gigas_Action18:
    .incbin "assets/setup/actions_b.bin", $CA2, $B

Gigas_Action19:
    .incbin "assets/setup/actions_b.bin", $CAD, $4

Gigas_Action1A:
    .incbin "assets/setup/actions_b.bin", $CB1, $4
    .addr .loword(data_C2E111)

Gigas_Action1B:
    .incbin "assets/setup/actions_b.bin", $CB7, $4
    .addr .loword(data_C2E111)

Gigas_Action1C:
    .incbin "assets/setup/actions_b.bin", $CBD, $3

data_C2E111:
    .incbin "assets/setup/actions_b.bin", $CC0, $7

Gigas_Action1D:
    .incbin "assets/setup/actions_b.bin", $CC7, $7

Gigas_Action1E:
    .incbin "assets/setup/actions_b.bin", $CCE, $1

Hexas_Record:
    .incbin "assets/setup/actions_b.bin", $CCF, $4
    .addr .loword(Hexas_Init)
    .addr .loword(Hexas_ChooseIdleList)
    .addr .loword(Hexas_ChooseAttack)
    .incbin "assets/setup/actions_b.bin", $CD9, $2
    .addr .loword(Hexas_StartList)
    .addr .loword(Hexas_HitList)
    .addr .loword(Hexas_ActionTable)
    .incbin "assets/setup/actions_b.bin", $CE1, $2
    .addr .loword(Hexas_OnDeath)
    .incbin "assets/setup/actions_b.bin", $CE5, $4

Hexas_StartList:
    .incbin "assets/setup/actions_b.bin", $CE9, $2

Hexas_HitList:
    .incbin "assets/setup/actions_b.bin", $CEB, $2

data_C2E13E:
    .incbin "assets/setup/actions_b.bin", $CED, $2

data_C2E140:
    .incbin "assets/setup/actions_b.bin", $CEF, $2

data_C2E142:
    .incbin "assets/setup/actions_b.bin", $CF1, $2

data_C2E144:
    .incbin "assets/setup/actions_b.bin", $CF3, $2

data_C2E146:
    .incbin "assets/setup/actions_b.bin", $CF5, $2

data_C2E148:
    .incbin "assets/setup/actions_b.bin", $CF7, $2

data_C2E14A:
    .incbin "assets/setup/actions_b.bin", $CF9, $2

data_C2E14C:
    .incbin "assets/setup/actions_b.bin", $CFB, $2

data_C2E14E:
    .incbin "assets/setup/actions_b.bin", $CFD, $2

data_C2E150:
    .incbin "assets/setup/actions_b.bin", $CFF, $2

data_C2E152:
    .incbin "assets/setup/actions_b.bin", $D01, $2

data_C2E154:
    .incbin "assets/setup/actions_b.bin", $D03, $2

data_C2E156:
    .incbin "assets/setup/actions_b.bin", $D05, $2

data_C2E158:
    .incbin "assets/setup/actions_b.bin", $D07, $2

data_C2E15A:
    .incbin "assets/setup/actions_b.bin", $D09, $2

data_C2E15C:
    .incbin "assets/setup/actions_b.bin", $D0B, $2

data_C2E15E:
    .incbin "assets/setup/actions_b.bin", $D0D, $2

data_C2E160:
    .incbin "assets/setup/actions_b.bin", $D0F, $2

data_C2E162:
    .incbin "assets/setup/actions_b.bin", $D11, $2

data_C2E164:
    .incbin "assets/setup/actions_b.bin", $D13, $3

data_C2E167:
    .incbin "assets/setup/actions_b.bin", $D16, $3

data_C2E16A:
    .incbin "assets/setup/actions_b.bin", $D19, $3

data_C2E16D:
    .incbin "assets/setup/actions_b.bin", $D1C, $3

data_C2E170:
    .incbin "assets/setup/actions_b.bin", $D1F, $3

Hexas_ActionTable:
    .addr .loword(Hexas_Action00)
    .addr .loword(Hexas_Action01)
    .addr .loword(Hexas_Action02)
    .addr .loword(Hexas_Action03)
    .addr .loword(Hexas_Action04)
    .addr .loword(Hexas_Action05)
    .addr .loword(Hexas_Action06)
    .addr .loword(Hexas_Action07)
    .addr .loword(Hexas_Action08)
    .addr .loword(Hexas_Action09)
    .addr .loword(Hexas_Action0A)
    .addr .loword(Hexas_Action0B)
    .addr .loword(Hexas_Action0C)
    .addr .loword(Hexas_Action0D)
    .addr .loword(Hexas_Action0E)
    .addr .loword(Hexas_Action0F)
    .addr .loword(Hexas_Action10)
    .addr .loword(Hexas_Action11)
    .addr .loword(Hexas_Action12)
    .addr .loword(Hexas_Action13)
    .addr .loword(Hexas_Action14)
    .addr .loword(Hexas_Action15)
    .addr .loword(Hexas_Action16)
    .addr .loword(Hexas_Action17)
    .addr .loword(Hexas_Action18)
    .addr .loword(Hexas_Action19)
    .addr .loword(Hexas_Action1A)
    .addr .loword(Hexas_Action1B)
    .addr .loword(Hexas_Action1C)
    .addr .loword(Hexas_Action1D)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)
    .addr .loword(Hexas_Action1E)

Hexas_Action00:
    .incbin "assets/setup/actions_b.bin", $D82, $7

Hexas_Action01:
    .incbin "assets/setup/actions_b.bin", $D89, $E
    .addr .loword(data_C2E21C)

Hexas_Action02:
    .incbin "assets/setup/actions_b.bin", $D99, $E
    .addr .loword(data_C2E21C)
    .incbin "assets/setup/actions_b.bin", $DA9, $3

Hexas_Action03:
    .incbin "assets/setup/actions_b.bin", $DAC, $F
    .addr .loword(data_C2E21C)

Hexas_Action04:
    .incbin "assets/setup/actions_b.bin", $DBD, $E

data_C2E21C:
    .incbin "assets/setup/actions_b.bin", $DCB, $4
    .addr .loword(Hexas_StepWithSlide)
    .incbin "assets/setup/actions_b.bin", $DD1, $4

Hexas_Action05:
    .incbin "assets/setup/actions_b.bin", $DD5, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $DDB, $1

Hexas_Action06:
    .incbin "assets/setup/actions_b.bin", $DDC, $B
    .addr .loword(data_C2E26B)

Hexas_Action07:
    .incbin "assets/setup/actions_b.bin", $DE9, $B
    .addr .loword(data_C2E26B)

Hexas_Action08:
    .incbin "assets/setup/actions_b.bin", $DF6, $B
    .addr .loword(data_C2E26B)

Hexas_Action09:
    .incbin "assets/setup/actions_b.bin", $E03, $B
    .addr .loword(data_C2E26B)

Hexas_Action0A:
    .incbin "assets/setup/actions_b.bin", $E10, $A

data_C2E26B:
    .incbin "assets/setup/actions_b.bin", $E1A, $1
    .addr .loword(Hexas_StartRowFade)
    .incbin "assets/setup/actions_b.bin", $E1D, $4

Hexas_Action0B:
    .incbin "assets/setup/actions_b.bin", $E21, $4
    .addr .loword(data_C2E28D)

Hexas_Action0C:
    .incbin "assets/setup/actions_b.bin", $E27, $4
    .addr .loword(data_C2E28D)

Hexas_Action0D:
    .incbin "assets/setup/actions_b.bin", $E2D, $4
    .addr .loword(data_C2E28D)

Hexas_Action0E:
    .incbin "assets/setup/actions_b.bin", $E33, $4
    .addr .loword(data_C2E28D)

Hexas_Action0F:
    .incbin "assets/setup/actions_b.bin", $E39, $3

data_C2E28D:
    .incbin "assets/setup/actions_b.bin", $E3C, $4

Hexas_Action10:
    .incbin "assets/setup/actions_b.bin", $E40, $4
    .addr .loword(data_C2E2A6)

Hexas_Action11:
    .incbin "assets/setup/actions_b.bin", $E46, $4
    .addr .loword(data_C2E2A6)

Hexas_Action12:
    .incbin "assets/setup/actions_b.bin", $E4C, $4
    .addr .loword(data_C2E2A6)

Hexas_Action13:
    .incbin "assets/setup/actions_b.bin", $E52, $3

data_C2E2A6:
    .incbin "assets/setup/actions_b.bin", $E55, $4

Hexas_Action14:
    .incbin "assets/setup/actions_b.bin", $E59, $4
    .addr .loword(data_C2E2BF)

Hexas_Action15:
    .incbin "assets/setup/actions_b.bin", $E5F, $4
    .addr .loword(data_C2E2BF)

Hexas_Action16:
    .incbin "assets/setup/actions_b.bin", $E65, $4
    .addr .loword(data_C2E2BF)

Hexas_Action17:
    .incbin "assets/setup/actions_b.bin", $E6B, $3

data_C2E2BF:
    .incbin "assets/setup/actions_b.bin", $E6E, $4

Hexas_Action18:
    .incbin "assets/setup/actions_b.bin", $E72, $4
    .addr .loword(data_C2E2D8)

Hexas_Action19:
    .incbin "assets/setup/actions_b.bin", $E78, $4
    .addr .loword(data_C2E2D8)

Hexas_Action1A:
    .incbin "assets/setup/actions_b.bin", $E7E, $4
    .addr .loword(data_C2E2D8)

Hexas_Action1B:
    .incbin "assets/setup/actions_b.bin", $E84, $3

data_C2E2D8:
    .incbin "assets/setup/actions_b.bin", $E87, $4

Hexas_Action1C:
    .incbin "assets/setup/actions_b.bin", $E8B, $E

Hexas_Action1D:
    .incbin "assets/setup/actions_b.bin", $E99, $1
    .addr .loword(Hexas_SetPaletteRow15)
    .incbin "assets/setup/actions_b.bin", $E9C, $7

Hexas_Action1E:
    .incbin "assets/setup/actions_b.bin", $EA3, $1

SpringBeak_Record:
    .incbin "assets/setup/actions_b.bin", $EA4, $4
    .addr .loword(SpringBeak_Init)
    .addr .loword(SpringBeak_ChooseIdleList)
    .addr .loword(SpringBeak_ChooseAttack)
    .incbin "assets/setup/actions_b.bin", $EAE, $2
    .addr .loword(SpringBeak_StartList)
    .addr .loword(SpringBeak_HitList)
    .addr .loword(SpringBeak_ActionTable)
    .incbin "assets/setup/actions_b.bin", $EB6, $2
    .addr .loword(SpringBeak_OnDeath)
    .incbin "assets/setup/actions_b.bin", $EBA, $4

SpringBeak_StartList:
    .incbin "assets/setup/actions_b.bin", $EBE, $2

SpringBeak_HitList:
    .incbin "assets/setup/actions_b.bin", $EC0, $2

data_C2E313:
    .incbin "assets/setup/actions_b.bin", $EC2, $2

data_C2E315:
    .incbin "assets/setup/actions_b.bin", $EC4, $2

data_C2E317:
    .incbin "assets/setup/actions_b.bin", $EC6, $4

data_C2E31B:
    .incbin "assets/setup/actions_b.bin", $ECA, $4

data_C2E31F:
    .incbin "assets/setup/actions_b.bin", $ECE, $4

data_C2E323:
    .incbin "assets/setup/actions_b.bin", $ED2, $4

data_C2E327:
    .incbin "assets/setup/actions_b.bin", $ED6, $4

data_C2E32B:
    .incbin "assets/setup/actions_b.bin", $EDA, $4

data_C2E32F:
    .incbin "assets/setup/actions_b.bin", $EDE, $4

data_C2E333:
    .incbin "assets/setup/actions_b.bin", $EE2, $4

data_C2E337:
    .incbin "assets/setup/actions_b.bin", $EE6, $4

data_C2E33B:
    .incbin "assets/setup/actions_b.bin", $EEA, $4

data_C2E33F:
    .incbin "assets/setup/actions_b.bin", $EEE, $4

data_C2E343:
    .incbin "assets/setup/actions_b.bin", $EF2, $4

data_C2E347:
    .incbin "assets/setup/actions_b.bin", $EF6, $4

data_C2E34B:
    .incbin "assets/setup/actions_b.bin", $EFA, $2

data_C2E34D:
    .incbin "assets/setup/actions_b.bin", $EFC, $2

data_C2E34F:
    .incbin "assets/setup/actions_b.bin", $EFE, $2

data_C2E351:
    .incbin "assets/setup/actions_b.bin", $F00, $2

data_C2E353:
    .incbin "assets/setup/actions_b.bin", $F02, $2

data_C2E355:
    .incbin "assets/setup/actions_b.bin", $F04, $2

data_C2E357:
    .incbin "assets/setup/actions_b.bin", $F06, $2

data_C2E359:
    .incbin "assets/setup/actions_b.bin", $F08, $2

data_C2E35B:
    .incbin "assets/setup/actions_b.bin", $F0A, $2

data_C2E35D:
    .incbin "assets/setup/actions_b.bin", $F0C, $8

data_C2E365:
    .incbin "assets/setup/actions_b.bin", $F14, $8

data_C2E36D:
    .incbin "assets/setup/actions_b.bin", $F1C, $8

data_C2E375:
    .incbin "assets/setup/actions_b.bin", $F24, $8

SpringBeak_ActionTable:
    .addr .loword(SpringBeak_Action00)
    .addr .loword(SpringBeak_Action01)
    .addr .loword(SpringBeak_Action02)
    .addr .loword(SpringBeak_Action03)
    .addr .loword(SpringBeak_Action04)
    .addr .loword(SpringBeak_Action05)
    .addr .loword(SpringBeak_Action06)
    .addr .loword(SpringBeak_Action07)
    .addr .loword(SpringBeak_Action08)
    .addr .loword(SpringBeak_Action09)
    .addr .loword(SpringBeak_Action0A)
    .addr .loword(SpringBeak_Action0B)
    .addr .loword(SpringBeak_Action0C)
    .addr .loword(SpringBeak_Action0D)
    .addr .loword(SpringBeak_Action0E)
    .addr .loword(SpringBeak_Action0F)
    .addr .loword(SpringBeak_Action10)
    .addr .loword(SpringBeak_Action11)
    .addr .loword(SpringBeak_Action12)
    .addr .loword(SpringBeak_Action13)
    .addr .loword(SpringBeak_Action14)
    .addr .loword(SpringBeak_Action14)
    .addr .loword(SpringBeak_Action14)
    .addr .loword(SpringBeak_Action14)
    .addr .loword(SpringBeak_Action14)
    .addr .loword(SpringBeak_Action14)
    .addr .loword(SpringBeak_Action1A)
    .addr .loword(SpringBeak_Action1B)
    .addr .loword(SpringBeak_Action1C)
    .addr .loword(SpringBeak_Action1D)
    .addr .loword(SpringBeak_Action1E)
    .addr .loword(SpringBeak_Action1F)
    .addr .loword(SpringBeak_Action20)
    .addr .loword(SpringBeak_Action21)
    .addr .loword(SpringBeak_Action22)
    .addr .loword(SpringBeak_Action23)
    .addr .loword(SpringBeak_Action24)
    .addr .loword(SpringBeak_Action24)
    .addr .loword(SpringBeak_Action24)
    .addr .loword(SpringBeak_Action24)
    .addr .loword(SpringBeak_Action24)
    .addr .loword(SpringBeak_Action24)
    .addr .loword(SpringBeak_Action24)
    .addr .loword(SpringBeak_Action24)
    .addr .loword(SpringBeak_Action24)
    .addr .loword(SpringBeak_Action24)
    .addr .loword(SpringBeak_Action24)
    .addr .loword(SpringBeak_Action24)

SpringBeak_Action00:
    .incbin "assets/setup/actions_b.bin", $F8C, $B

SpringBeak_Action01:
    .incbin "assets/setup/actions_b.bin", $F97, $B

SpringBeak_Action02:
    .incbin "assets/setup/actions_b.bin", $FA2, $B

SpringBeak_Action03:
    .incbin "assets/setup/actions_b.bin", $FAD, $B

SpringBeak_Action04:
    .incbin "assets/setup/actions_b.bin", $FB8, $4
    .addr .loword(data_C2E43D)

SpringBeak_Action05:
    .incbin "assets/setup/actions_b.bin", $FBE, $4
    .addr .loword(data_C2E43D)

SpringBeak_Action06:
    .incbin "assets/setup/actions_b.bin", $FC4, $4
    .addr .loword(data_C2E43D)

SpringBeak_Action07:
    .incbin "assets/setup/actions_b.bin", $FCA, $4
    .addr .loword(data_C2E430)

SpringBeak_Action08:
    .incbin "assets/setup/actions_b.bin", $FD0, $4
    .addr .loword(data_C2E43D)

SpringBeak_Action09:
    .incbin "assets/setup/actions_b.bin", $FD6, $4
    .addr .loword(data_C2E43D)

SpringBeak_Action0A:
    .incbin "assets/setup/actions_b.bin", $FDC, $3

data_C2E430:
    .incbin "assets/setup/actions_b.bin", $FDF, $7
    .addr .loword(SpringBeak_RotateColors)
    .incbin "assets/setup/actions_b.bin", $FE8, $4

data_C2E43D:
    .incbin "assets/setup/actions_b.bin", $FEC, $A

SpringBeak_Action0B:
    .incbin "assets/setup/actions_b.bin", $FF6, $8
    .addr .loword(data_C2E458)

SpringBeak_Action0C:
    .incbin "assets/setup/actions_b.bin", $1000, $7

data_C2E458:
    .incbin "assets/setup/actions_b.bin", $1007, $A

SpringBeak_Action0D:
    .incbin "assets/setup/actions_b.bin", $1011, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1017, $1

SpringBeak_Action0E:
    .incbin "assets/setup/actions_b.bin", $1018, $6
    .addr .loword(data_C2E496)

SpringBeak_Action0F:
    .incbin "assets/setup/actions_b.bin", $1020, $6
    .addr .loword(data_C2E496)

SpringBeak_Action10:
    .incbin "assets/setup/actions_b.bin", $1028, $6
    .addr .loword(data_C2E496)

SpringBeak_Action11:
    .incbin "assets/setup/actions_b.bin", $1030, $6
    .addr .loword(data_C2E496)

SpringBeak_Action12:
    .incbin "assets/setup/actions_b.bin", $1038, $6
    .addr .loword(data_C2E496)

SpringBeak_Action13:
    .incbin "assets/setup/actions_b.bin", $1040, $5

data_C2E496:
    .incbin "assets/setup/actions_b.bin", $1045, $4
    .addr .loword(SpringBeak_StartLeap)
    .incbin "assets/setup/actions_b.bin", $104B, $1
    .addr .loword(SpringBeak_Fly)
    .incbin "assets/setup/actions_b.bin", $104E, $1
    .addr .loword(SpringBeak_TestLanded)
    .incbin "assets/setup/actions_b.bin", $1051, $1

SpringBeak_Action14:
    .incbin "assets/setup/actions_b.bin", $1052, $9
    .addr .loword(SpringBeak_StartLeap)
    .incbin "assets/setup/actions_b.bin", $105D, $1
    .addr .loword(SpringBeak_Fly)
    .incbin "assets/setup/actions_b.bin", $1060, $1
    .addr .loword(SpringBeak_TestLanded)
    .incbin "assets/setup/actions_b.bin", $1063, $1

SpringBeak_Action1A:
    .incbin "assets/setup/actions_b.bin", $1064, $9
    .addr .loword(SpringBeak_SnapToLeapPoint)
    .incbin "assets/setup/actions_b.bin", $106F, $1

SpringBeak_Action1B:
    .incbin "assets/setup/actions_b.bin", $1070, $E

SpringBeak_Action1C:
    .incbin "assets/setup/actions_b.bin", $107E, $1D
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $109D, $4

SpringBeak_Action1D:
    .incbin "assets/setup/actions_b.bin", $10A1, $23
    .addr .loword(SpringBeak_Fly)
    .incbin "assets/setup/actions_b.bin", $10C6, $1
    .addr .loword(SpringBeak_TestLanded)
    .incbin "assets/setup/actions_b.bin", $10C9, $1

SpringBeak_Action1E:
    .incbin "assets/setup/actions_b.bin", $10CA, $20
    .addr .loword(SpringBeak_Fly)
    .incbin "assets/setup/actions_b.bin", $10EC, $1
    .addr .loword(SpringBeak_TestLanded)
    .incbin "assets/setup/actions_b.bin", $10EF, $1

SpringBeak_Action1F:
    .incbin "assets/setup/actions_b.bin", $10F0, $F

SpringBeak_Action20:
    .incbin "assets/setup/actions_b.bin", $10FF, $20
    .addr .loword(SpringBeak_Fly)
    .incbin "assets/setup/actions_b.bin", $1121, $1
    .addr .loword(SpringBeak_TestLanded)
    .incbin "assets/setup/actions_b.bin", $1124, $1

SpringBeak_Action21:
    .incbin "assets/setup/actions_b.bin", $1125, $20
    .addr .loword(SpringBeak_Fly)
    .incbin "assets/setup/actions_b.bin", $1147, $1
    .addr .loword(SpringBeak_TestLanded)
    .incbin "assets/setup/actions_b.bin", $114A, $1

SpringBeak_Action22:
    .incbin "assets/setup/actions_b.bin", $114B, $6
    .addr .loword(data_C2E496)

SpringBeak_Action23:
    .incbin "assets/setup/actions_b.bin", $1153, $6
    .addr .loword(data_C2E496)

SpringBeak_Action24:
    .incbin "assets/setup/actions_b.bin", $115B, $1

Vampire_Record:
    .incbin "assets/setup/actions_b.bin", $115C, $4
    .addr .loword(Vampire_Init)
    .addr .loword(Vampire_ChooseIdleList)
    .addr .loword(Vampire_ChooseAttack)
    .incbin "assets/setup/actions_b.bin", $1166, $2
    .addr .loword(Vampire_StartList)
    .addr .loword(Vampire_HitList)
    .addr .loword(Vampire_ActionTable)
    .incbin "assets/setup/actions_b.bin", $116E, $2
    .addr .loword(Vampire_OnDeath)
    .incbin "assets/setup/actions_b.bin", $1172, $4

Vampire_StartList:
    .incbin "assets/setup/actions_b.bin", $1176, $1

Vampire_HitList:
    .incbin "assets/setup/actions_b.bin", $1177, $2

data_C2E5CA:
    .incbin "assets/setup/actions_b.bin", $1179, $3

data_C2E5CD:
    .incbin "assets/setup/actions_b.bin", $117C, $3

data_C2E5D0:
    .incbin "assets/setup/actions_b.bin", $117F, $3

data_C2E5D3:
    .incbin "assets/setup/actions_b.bin", $1182, $3

data_C2E5D6:
    .incbin "assets/setup/actions_b.bin", $1185, $3

data_C2E5D9:
    .incbin "assets/setup/actions_b.bin", $1188, $3

data_C2E5DC:
    .incbin "assets/setup/actions_b.bin", $118B, $2

data_C2E5DE:
    .incbin "assets/setup/actions_b.bin", $118D, $2

data_C2E5E0:
    .incbin "assets/setup/actions_b.bin", $118F, $2

data_C2E5E2:
    .incbin "assets/setup/actions_b.bin", $1191, $2

data_C2E5E4:
    .incbin "assets/setup/actions_b.bin", $1193, $2

data_C2E5E6:
    .incbin "assets/setup/actions_b.bin", $1195, $2

data_C2E5E8:
    .incbin "assets/setup/actions_b.bin", $1197, $2

data_C2E5EA:
    .incbin "assets/setup/actions_b.bin", $1199, $2

data_C2E5EC:
    .incbin "assets/setup/actions_b.bin", $119B, $4

data_C2E5F0:
    .incbin "assets/setup/actions_b.bin", $119F, $5

data_C2E5F5:
    .incbin "assets/setup/actions_b.bin", $11A4, $2

data_C2E5F7:
    .incbin "assets/setup/actions_b.bin", $11A6, $2

data_C2E5F9:
    .incbin "assets/setup/actions_b.bin", $11A8, $3

Vampire_ActionTable:
    .addr .loword(Vampire_Action00)
    .addr .loword(Vampire_Action01)
    .addr .loword(Vampire_Action02)
    .addr .loword(Vampire_Action03)
    .addr .loword(Vampire_Action04)
    .addr .loword(Vampire_Action05)
    .addr .loword(Vampire_Action06)
    .addr .loword(Vampire_Action07)
    .addr .loword(Vampire_Action08)
    .addr .loword(Vampire_Action09)
    .addr .loword(Vampire_Action0A)
    .addr .loword(Vampire_Action0B)
    .addr .loword(Vampire_Action0B)
    .addr .loword(Vampire_Action0B)
    .addr .loword(Vampire_Action0E)
    .addr .loword(Vampire_Action0F)
    .addr .loword(Vampire_Action10)
    .addr .loword(Vampire_Action11)
    .addr .loword(Vampire_Action12)
    .addr .loword(Vampire_Action13)
    .addr .loword(Vampire_Action14)
    .addr .loword(Vampire_Action15)
    .addr .loword(Vampire_Action16)
    .addr .loword(Vampire_Action17)
    .addr .loword(Vampire_Action18)
    .addr .loword(Vampire_Action19)
    .addr .loword(Vampire_Action1A)
    .addr .loword(Vampire_Action1B)
    .addr .loword(Vampire_Action1C)
    .addr .loword(Vampire_Action1D)
    .addr .loword(Vampire_Action1E)
    .addr .loword(Vampire_Action1F)
    .addr .loword(Vampire_Action20)
    .addr .loword(Vampire_Action21)
    .addr .loword(Vampire_Action21)
    .addr .loword(Vampire_Action21)
    .addr .loword(Vampire_Action21)
    .addr .loword(Vampire_Action21)
    .addr .loword(Vampire_Action21)
    .addr .loword(Vampire_Action21)
    .addr .loword(Vampire_Action21)
    .addr .loword(Vampire_Action21)
    .addr .loword(Vampire_Action21)
    .addr .loword(Vampire_Action21)
    .addr .loword(Vampire_Action21)
    .addr .loword(Vampire_Action21)
    .addr .loword(Vampire_Action21)
    .addr .loword(Vampire_Action21)

Vampire_Action00:
    .incbin "assets/setup/actions_b.bin", $120B, $11
    .addr .loword(data_C2E692)

Vampire_Action01:
    .incbin "assets/setup/actions_b.bin", $121E, $11
    .addr .loword(data_C2E692)

Vampire_Action02:
    .incbin "assets/setup/actions_b.bin", $1231, $10

data_C2E692:
    .incbin "assets/setup/actions_b.bin", $1241, $B
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $124E, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_b.bin", $1251, $1

Vampire_Action03:
    .incbin "assets/setup/actions_b.bin", $1252, $C

Vampire_Action04:
    .incbin "assets/setup/actions_b.bin", $125E, $2B
    .addr .loword(Vampire_Rise)
    .incbin "assets/setup/actions_b.bin", $128B, $1
    .addr .loword(Vampire_TestRisen)
    .incbin "assets/setup/actions_b.bin", $128E, $1

Vampire_Action05:
    .incbin "assets/setup/actions_b.bin", $128F, $20
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $12B1, $1

Vampire_Action06:
    .incbin "assets/setup/actions_b.bin", $12B2, $4
    .addr .loword(Vampire_AccelerateTowardTarget)
    .incbin "assets/setup/actions_b.bin", $12B8, $4

Vampire_Action07:
    .incbin "assets/setup/actions_b.bin", $12BC, $2
    .addr .loword(data_C2E712)

Vampire_Action08:
    .incbin "assets/setup/actions_b.bin", $12C0, $1

data_C2E712:
    .incbin "assets/setup/actions_b.bin", $12C1, $7

Vampire_Action09:
    .incbin "assets/setup/actions_b.bin", $12C8, $4

Vampire_Action0A:
    .incbin "assets/setup/actions_b.bin", $12CC, $7
    .addr .loword(Vampire_SpawnEffect)
    .incbin "assets/setup/actions_b.bin", $12D5, $1
    .addr .loword(Vampire_GrabTarget)
    .incbin "assets/setup/actions_b.bin", $12D8, $1
    .addr .loword(Vampire_GrabTarget)
    .incbin "assets/setup/actions_b.bin", $12DB, $4

Vampire_Action0B:
    .incbin "assets/setup/actions_b.bin", $12DF, $8

Vampire_Action0E:
    .incbin "assets/setup/actions_b.bin", $12E7, $8

Vampire_Action0F:
    .incbin "assets/setup/actions_b.bin", $12EF, $8

Vampire_Action10:
    .incbin "assets/setup/actions_b.bin", $12F7, $8

Vampire_Action11:
    .incbin "assets/setup/actions_b.bin", $12FF, $8

Vampire_Action12:
    .incbin "assets/setup/actions_b.bin", $1307, $E

Vampire_Action13:
    .incbin "assets/setup/actions_b.bin", $1315, $E

Vampire_Action14:
    .incbin "assets/setup/actions_b.bin", $1323, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1329, $1

Vampire_Action15:
    .incbin "assets/setup/actions_b.bin", $132A, $4

Vampire_Action16:
    .incbin "assets/setup/actions_b.bin", $132E, $4

Vampire_Action17:
    .incbin "assets/setup/actions_b.bin", $1332, $1B
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $134F, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_b.bin", $1352, $1

Vampire_Action18:
    .incbin "assets/setup/actions_b.bin", $1353, $1
    .addr .loword(Vampire_ReleaseTarget)
    .incbin "assets/setup/actions_b.bin", $1356, $1
    .addr .loword(SetupObj_MarkHitOnTarget)
    .incbin "assets/setup/actions_b.bin", $1359, $4

Vampire_Action19:
    .incbin "assets/setup/actions_b.bin", $135D, $20
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $137F, $4

Vampire_Action1A:
    .incbin "assets/setup/actions_b.bin", $1383, $6
    .addr .loword(Vampire_SteerTowardTarget)
    .incbin "assets/setup/actions_b.bin", $138B, $4

Vampire_Action1B:
    .incbin "assets/setup/actions_b.bin", $138F, $19
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $13AA, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_b.bin", $13AD, $1

Vampire_Action1C:
    .incbin "assets/setup/actions_b.bin", $13AE, $9

Vampire_Action1D:
    .incbin "assets/setup/actions_b.bin", $13B7, $9

Vampire_Action1E:
    .incbin "assets/setup/actions_b.bin", $13C0, $E

Vampire_Action1F:
    .incbin "assets/setup/actions_b.bin", $13CE, $4

Vampire_Action20:
    .incbin "assets/setup/actions_b.bin", $13D2, $4
    .addr .loword(Vampire_SpawnShot)
    .incbin "assets/setup/actions_b.bin", $13D8, $4

Vampire_Action21:
    .incbin "assets/setup/actions_b.bin", $13DC, $1

DarkLich_Record:
    .incbin "assets/setup/actions_b.bin", $13DD, $4
    .addr .loword(DarkLich_Init)
    .addr .loword(DarkLich_ChooseIdleList)
    .addr .loword(DarkLich_ChooseAttack)
    .addr .loword(DarkLich_ChooseHitList)
    .addr .loword(DarkLich_StartList)
    .addr .loword(DarkLich_HitList)
    .addr .loword(DarkLich_ActionTable)
    .incbin "assets/setup/actions_b.bin", $13EF, $2
    .addr .loword(DarkLich_OnDeath)
    .incbin "assets/setup/actions_b.bin", $13F3, $4

DarkLich_StartList:
    .incbin "assets/setup/actions_b.bin", $13F7, $2

DarkLich_HitList:
    .incbin "assets/setup/actions_b.bin", $13F9, $2

data_C2E84C:
    .incbin "assets/setup/actions_b.bin", $13FB, $2

data_C2E84E:
    .incbin "assets/setup/actions_b.bin", $13FD, $2

data_C2E850:
    .incbin "assets/setup/actions_b.bin", $13FF, $2

data_C2E852:
    .incbin "assets/setup/actions_b.bin", $1401, $2

data_C2E854:
    .incbin "assets/setup/actions_b.bin", $1403, $2

data_C2E856:
    .incbin "assets/setup/actions_b.bin", $1405, $2

data_C2E858:
    .incbin "assets/setup/actions_b.bin", $1407, $2

data_C2E85A:
    .incbin "assets/setup/actions_b.bin", $1409, $2

data_C2E85C:
    .incbin "assets/setup/actions_b.bin", $140B, $4

data_C2E860:
    .incbin "assets/setup/actions_b.bin", $140F, $4

data_C2E864:
    .incbin "assets/setup/actions_b.bin", $1413, $2

data_C2E866:
    .incbin "assets/setup/actions_b.bin", $1415, $2

data_C2E868:
    .incbin "assets/setup/actions_b.bin", $1417, $2

data_C2E86A:
    .incbin "assets/setup/actions_b.bin", $1419, $2

data_C2E86C:
    .incbin "assets/setup/actions_b.bin", $141B, $2

data_C2E86E:
    .incbin "assets/setup/actions_b.bin", $141D, $2

data_C2E870:
    .incbin "assets/setup/actions_b.bin", $141F, $2

data_C2E872:
    .incbin "assets/setup/actions_b.bin", $1421, $2

data_C2E874:
    .incbin "assets/setup/actions_b.bin", $1423, $2

data_C2E876:
    .incbin "assets/setup/actions_b.bin", $1425, $2

data_C2E878:
    .incbin "assets/setup/actions_b.bin", $1427, $2

data_C2E87A:
    .incbin "assets/setup/actions_b.bin", $1429, $2

data_C2E87C:
    .incbin "assets/setup/actions_b.bin", $142B, $2

data_C2E87E:
    .incbin "assets/setup/actions_b.bin", $142D, $2

data_C2E880:
    .incbin "assets/setup/actions_b.bin", $142F, $2

data_C2E882:
    .incbin "assets/setup/actions_b.bin", $1431, $2

data_C2E884:
    .incbin "assets/setup/actions_b.bin", $1433, $2

data_C2E886:
    .incbin "assets/setup/actions_b.bin", $1435, $2

data_C2E888:
    .incbin "assets/setup/actions_b.bin", $1437, $2

data_C2E88A:
    .incbin "assets/setup/actions_b.bin", $1439, $2

data_C2E88C:
    .incbin "assets/setup/actions_b.bin", $143B, $2

data_C2E88E:
    .incbin "assets/setup/actions_b.bin", $143D, $2

data_C2E890:
    .incbin "assets/setup/actions_b.bin", $143F, $2

data_C2E892:
    .incbin "assets/setup/actions_b.bin", $1441, $2

data_C2E894:
    .incbin "assets/setup/actions_b.bin", $1443, $2

DarkLich_ActionTable:
    .addr .loword(DarkLich_Action00)
    .addr .loword(DarkLich_Action01)
    .addr .loword(DarkLich_Action02)
    .addr .loword(DarkLich_Action03)
    .addr .loword(DarkLich_Action04)
    .addr .loword(DarkLich_Action05)
    .addr .loword(DarkLich_Action06)
    .addr .loword(DarkLich_Action07)
    .addr .loword(DarkLich_Action08)
    .addr .loword(DarkLich_Action09)
    .addr .loword(DarkLich_Action0A)
    .addr .loword(DarkLich_Action0B)
    .addr .loword(DarkLich_Action0C)
    .addr .loword(DarkLich_Action0D)
    .addr .loword(DarkLich_Action0E)
    .addr .loword(DarkLich_Action0F)
    .addr .loword(DarkLich_Action10)
    .addr .loword(DarkLich_Action11)
    .addr .loword(DarkLich_Action12)
    .addr .loword(DarkLich_Action13)
    .addr .loword(DarkLich_Action14)
    .addr .loword(DarkLich_Action15)
    .addr .loword(DarkLich_Action16)
    .addr .loword(DarkLich_Action17)
    .addr .loword(DarkLich_Action18)
    .addr .loword(DarkLich_Action19)
    .addr .loword(DarkLich_Action1A)
    .addr .loword(DarkLich_Action1B)
    .addr .loword(DarkLich_Action1C)
    .addr .loword(DarkLich_Action1D)
    .addr .loword(DarkLich_Action1E)
    .addr .loword(DarkLich_Action1F)
    .addr .loword(DarkLich_Action20)
    .addr .loword(DarkLich_Action21)
    .addr .loword(DarkLich_Action22)
    .addr .loword(DarkLich_Action23)
    .addr .loword(DarkLich_Action24)
    .addr .loword(DarkLich_Action25)
    .addr .loword(DarkLich_Action26)
    .addr .loword(DarkLich_Action27)
    .addr .loword(DarkLich_Action28)
    .addr .loword(DarkLich_Action28)
    .addr .loword(DarkLich_Action28)
    .addr .loword(DarkLich_Action28)
    .addr .loword(DarkLich_Action28)
    .addr .loword(DarkLich_Action28)
    .addr .loword(DarkLich_Action28)
    .addr .loword(DarkLich_Action28)

DarkLich_Action00:
    .incbin "assets/setup/actions_b.bin", $14A5, $7

DarkLich_Action01:
    .incbin "assets/setup/actions_b.bin", $14AC, $8

DarkLich_Action02:
    .incbin "assets/setup/actions_b.bin", $14B4, $8

DarkLich_Action03:
    .incbin "assets/setup/actions_b.bin", $14BC, $14
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $14D2, $1

DarkLich_Action04:
    .incbin "assets/setup/actions_b.bin", $14D3, $14
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $14E9, $1

DarkLich_Action05:
    .incbin "assets/setup/actions_b.bin", $14EA, $15
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $1501, $1

DarkLich_Action06:
    .incbin "assets/setup/actions_b.bin", $1502, $15
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $1519, $1

DarkLich_Action07:
    .incbin "assets/setup/actions_b.bin", $151A, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1520, $1

DarkLich_Action08:
    .incbin "assets/setup/actions_b.bin", $1521, $7

DarkLich_Action09:
    .incbin "assets/setup/actions_b.bin", $1528, $7

DarkLich_Action0A:
    .incbin "assets/setup/actions_b.bin", $152F, $7

DarkLich_Action0B:
    .incbin "assets/setup/actions_b.bin", $1536, $7

DarkLich_Action0C:
    .incbin "assets/setup/actions_b.bin", $153D, $7

DarkLich_Action0D:
    .incbin "assets/setup/actions_b.bin", $1544, $7

DarkLich_Action0E:
    .incbin "assets/setup/actions_b.bin", $154B, $7

DarkLich_Action0F:
    .incbin "assets/setup/actions_b.bin", $1552, $E

DarkLich_Action10:
    .incbin "assets/setup/actions_b.bin", $1560, $E

DarkLich_Action11:
    .incbin "assets/setup/actions_b.bin", $156E, $E

DarkLich_Action12:
    .incbin "assets/setup/actions_b.bin", $157C, $E

DarkLich_Action13:
    .incbin "assets/setup/actions_b.bin", $158A, $E

DarkLich_Action14:
    .incbin "assets/setup/actions_b.bin", $1598, $E

DarkLich_Action15:
    .incbin "assets/setup/actions_b.bin", $15A6, $E

DarkLich_Action16:
    .incbin "assets/setup/actions_b.bin", $15B4, $E

DarkLich_Action17:
    .incbin "assets/setup/actions_b.bin", $15C2, $E

DarkLich_Action18:
    .incbin "assets/setup/actions_b.bin", $15D0, $E
    .addr .loword(DarkLich_FadeRowsToZero)
    .incbin "assets/setup/actions_b.bin", $15E0, $1
    .addr .loword(DarkLich_BlendLayer2)
    .incbin "assets/setup/actions_b.bin", $15E3, $4

DarkLich_Action19:
    .incbin "assets/setup/actions_b.bin", $15E7, $E
    .addr .loword(DarkLich_FadeRowsToGlow)
    .incbin "assets/setup/actions_b.bin", $15F7, $1
    .addr .loword(DarkLich_BlendLayer2)
    .incbin "assets/setup/actions_b.bin", $15FA, $4

DarkLich_Action1A:
    .incbin "assets/setup/actions_b.bin", $15FE, $10
    .addr .loword(DarkLich_RestoreLayers)
    .incbin "assets/setup/actions_b.bin", $1610, $4

DarkLich_Action1B:
    .incbin "assets/setup/actions_b.bin", $1614, $E
    .addr .loword(DarkLich_FadeRowsToZero)
    .incbin "assets/setup/actions_b.bin", $1624, $1
    .addr .loword(DarkLich_BlendLayer2)
    .incbin "assets/setup/actions_b.bin", $1627, $4

DarkLich_Action1C:
    .incbin "assets/setup/actions_b.bin", $162B, $E
    .addr .loword(DarkLich_FadeRowsToNormal)
    .incbin "assets/setup/actions_b.bin", $163B, $1
    .addr .loword(DarkLich_BlendLayer2)
    .incbin "assets/setup/actions_b.bin", $163E, $4

DarkLich_Action1D:
    .incbin "assets/setup/actions_b.bin", $1642, $10
    .addr .loword(DarkLich_RestoreLayers)
    .incbin "assets/setup/actions_b.bin", $1654, $4

DarkLich_Action1E:
    .incbin "assets/setup/actions_b.bin", $1658, $A

DarkLich_Action1F:
    .incbin "assets/setup/actions_b.bin", $1662, $11
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $1675, $7

DarkLich_Action20:
    .incbin "assets/setup/actions_b.bin", $167C, $C

DarkLich_Action21:
    .incbin "assets/setup/actions_b.bin", $1688, $7

DarkLich_Action22:
    .incbin "assets/setup/actions_b.bin", $168F, $11
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $16A2, $7

DarkLich_Action23:
    .incbin "assets/setup/actions_b.bin", $16A9, $C

DarkLich_Action24:
    .incbin "assets/setup/actions_b.bin", $16B5, $7

DarkLich_Action25:
    .incbin "assets/setup/actions_b.bin", $16BC, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $16C2, $1

DarkLich_Action26:
    .incbin "assets/setup/actions_b.bin", $16C3, $11
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $16D6, $7

DarkLich_Action27:
    .incbin "assets/setup/actions_b.bin", $16DD, $11
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $16F0, $7

DarkLich_Action28:
    .incbin "assets/setup/actions_b.bin", $16F7, $1

MechRider_Record:
    .incbin "assets/setup/actions_b.bin", $16F8, $4
    .addr .loword(MechRider_Init)
    .addr .loword(MechRider_ChooseIdleList)
    .addr .loword(MechRider_ChooseAttack)
    .incbin "assets/setup/actions_b.bin", $1702, $2
    .addr .loword(MechRider_StartList)
    .addr .loword(MechRider_HitList)
    .addr .loword(MechRider_ActionTable)
    .incbin "assets/setup/actions_b.bin", $170A, $2
    .addr .loword(MechRider_OnDeath)
    .incbin "assets/setup/actions_b.bin", $170E, $2
    .addr .loword(MechRider_ExtraStates)

MechRider_ExtraStates:
    .addr .loword(MechRider_DeathStart)
    .addr .loword(MechRider_DeathExplosions)
    .addr .loword(MechRider_DeathFade)
    .addr .loword(MechRider_DeathFade)

MechRider_HitList:
    .incbin "assets/setup/actions_b.bin", $171A, $2

data_C2EB6D:
    .incbin "assets/setup/actions_b.bin", $171C, $2

data_C2EB6F:
    .incbin "assets/setup/actions_b.bin", $171E, $2

data_C2EB71:
    .incbin "assets/setup/actions_b.bin", $1720, $2

data_C2EB73:
    .incbin "assets/setup/actions_b.bin", $1722, $2

data_C2EB75:
    .incbin "assets/setup/actions_b.bin", $1724, $3

data_C2EB78:
    .incbin "assets/setup/actions_b.bin", $1727, $3

MechRider_StartList:
    .incbin "assets/setup/actions_b.bin", $172A, $3

data_C2EB7E:
    .incbin "assets/setup/actions_b.bin", $172D, $3

data_C2EB81:
    .incbin "assets/setup/actions_b.bin", $1730, $7

data_C2EB88:
    .incbin "assets/setup/actions_b.bin", $1737, $7

data_C2EB8F:
    .incbin "assets/setup/actions_b.bin", $173E, $2

data_C2EB91:
    .incbin "assets/setup/actions_b.bin", $1740, $2

data_C2EB93:
    .incbin "assets/setup/actions_b.bin", $1742, $3

data_C2EB96:
    .incbin "assets/setup/actions_b.bin", $1745, $3

data_C2EB99:
    .incbin "assets/setup/actions_b.bin", $1748, $2

data_C2EB9B:
    .incbin "assets/setup/actions_b.bin", $174A, $2

MechRider_ActionTable:
    .addr .loword(MechRider_Action00)
    .addr .loword(MechRider_Action01)
    .addr .loword(MechRider_Action02)
    .addr .loword(MechRider_Action03)
    .addr .loword(MechRider_Action04)
    .addr .loword(MechRider_Action05)
    .addr .loword(MechRider_Action06)
    .addr .loword(MechRider_Action07)
    .addr .loword(MechRider_Action08)
    .addr .loword(MechRider_Action09)
    .addr .loword(MechRider_Action0A)
    .addr .loword(MechRider_Action0B)
    .addr .loword(MechRider_Action0C)
    .addr .loword(MechRider_Action0C)
    .addr .loword(MechRider_Action0E)
    .addr .loword(MechRider_Action0F)
    .addr .loword(MechRider_Action10)
    .addr .loword(MechRider_Action10)
    .addr .loword(MechRider_Action12)
    .addr .loword(MechRider_Action13)
    .addr .loword(MechRider_Action14)
    .addr .loword(MechRider_Action15)
    .addr .loword(MechRider_Action16)
    .addr .loword(MechRider_Action17)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)
    .addr .loword(MechRider_Action18)

MechRider_Action00:
    .incbin "assets/setup/actions_b.bin", $17AC, $2
    .addr .loword(data_C2EC02)

MechRider_Action01:
    .incbin "assets/setup/actions_b.bin", $17B0, $1

data_C2EC02:
    .incbin "assets/setup/actions_b.bin", $17B1, $7

MechRider_Action02:
    .incbin "assets/setup/actions_b.bin", $17B8, $C
    .addr .loword(data_C2EC22)

MechRider_Action03:
    .incbin "assets/setup/actions_b.bin", $17C6, $B

data_C2EC22:
    .incbin "assets/setup/actions_b.bin", $17D1, $7
    .addr .loword(MechRider_StepWithSlide)
    .incbin "assets/setup/actions_b.bin", $17DA, $4

MechRider_Action04:
    .incbin "assets/setup/actions_b.bin", $17DE, $5

MechRider_Action05:
    .incbin "assets/setup/actions_b.bin", $17E3, $5

MechRider_Action06:
    .incbin "assets/setup/actions_b.bin", $17E8, $7
    .addr .loword(data_C2EC48)

MechRider_Action07:
    .incbin "assets/setup/actions_b.bin", $17F1, $6

data_C2EC48:
    .incbin "assets/setup/actions_b.bin", $17F7, $4
    .addr .loword(MechRider_StepWithSlide)
    .incbin "assets/setup/actions_b.bin", $17FD, $7

MechRider_Action08:
    .incbin "assets/setup/actions_b.bin", $1804, $4
    .addr .loword(data_C2EC5E)

MechRider_Action09:
    .incbin "assets/setup/actions_b.bin", $180A, $3

data_C2EC5E:
    .incbin "assets/setup/actions_b.bin", $180D, $7

MechRider_Action0A:
    .incbin "assets/setup/actions_b.bin", $1814, $8
    .addr .loword(data_C2EC7B)

MechRider_Action0B:
    .incbin "assets/setup/actions_b.bin", $181E, $C

data_C2EC7B:
    .incbin "assets/setup/actions_b.bin", $182A, $7

MechRider_Action0C:
    .incbin "assets/setup/actions_b.bin", $1831, $7

MechRider_Action0E:
    .incbin "assets/setup/actions_b.bin", $1838, $2
    .addr .loword(data_C2EC8E)

MechRider_Action0F:
    .incbin "assets/setup/actions_b.bin", $183C, $1

data_C2EC8E:
    .incbin "assets/setup/actions_b.bin", $183D, $4
    .addr .loword(MechRider_AlignWithTargetRow)
    .incbin "assets/setup/actions_b.bin", $1843, $1

MechRider_Action10:
    .incbin "assets/setup/actions_b.bin", $1844, $4
    .addr .loword(MechRider_SpawnShot)
    .incbin "assets/setup/actions_b.bin", $184A, $1

MechRider_Action12:
    .incbin "assets/setup/actions_b.bin", $184B, $7

MechRider_Action13:
    .incbin "assets/setup/actions_b.bin", $1852, $C
    .addr .loword(data_C2ECBC)

MechRider_Action14:
    .incbin "assets/setup/actions_b.bin", $1860, $B

data_C2ECBC:
    .incbin "assets/setup/actions_b.bin", $186B, $4
    .addr .loword(MechRider_TestNearTargetX)
    .incbin "assets/setup/actions_b.bin", $1871, $4
    .addr .loword(MechRider_StepWithSlide)
    .incbin "assets/setup/actions_b.bin", $1877, $4

MechRider_Action15:
    .incbin "assets/setup/actions_b.bin", $187B, $C
    .addr .loword(data_C2ECE5)

MechRider_Action16:
    .incbin "assets/setup/actions_b.bin", $1889, $B

data_C2ECE5:
    .incbin "assets/setup/actions_b.bin", $1894, $4
    .addr .loword(MechRider_StartBob)
    .incbin "assets/setup/actions_b.bin", $189A, $4
    .addr .loword(MechRider_Bob)
    .incbin "assets/setup/actions_b.bin", $18A0, $4

MechRider_Action17:
    .incbin "assets/setup/actions_b.bin", $18A4, $1
    .addr .loword(MechRider_SetShotPalette)
    .incbin "assets/setup/actions_b.bin", $18A7, $4

MechRider_Action18:
    .incbin "assets/setup/actions_b.bin", $18AB, $1

GreatViper_Record:
    .incbin "assets/setup/actions_b.bin", $18AC, $4
    .addr .loword(GreatViper_Init)
    .addr .loword(GreatViper_ChooseIdleList)
    .addr .loword(GreatViper_ChooseAttack)
    .addr .loword(GreatViper_ChooseHitList)
    .addr .loword(GreatViper_StartList)
    .addr .loword(GreatViper_HitList)
    .addr .loword(GreatViper_ActionTable)
    .incbin "assets/setup/actions_b.bin", $18BE, $6
    .addr .loword(GreatViper_ExtraStates)

GreatViper_ExtraStates:
    .addr .loword(GreatViper_CheckDefeated)
    .addr .loword(GreatViper_DeathCyclePalettes)
    .addr .loword(GreatViper_StartBurst)
    .addr .loword(GreatViper_WaitBurstEnd)
    .addr .loword(GreatViper_KillAfterBurst)
    .addr .loword(GreatViper_TriggerDefeatEvent)

GreatViper_StartList:
    .incbin "assets/setup/actions_b.bin", $18D2, $2

GreatViper_HitList:
    .incbin "assets/setup/actions_b.bin", $18D4, $2

data_C2ED27:
    .incbin "assets/setup/actions_b.bin", $18D6, $2

data_C2ED29:
    .incbin "assets/setup/actions_b.bin", $18D8, $2

data_C2ED2B:
    .incbin "assets/setup/actions_b.bin", $18DA, $2

data_C2ED2D:
    .incbin "assets/setup/actions_b.bin", $18DC, $2

data_C2ED2F:
    .incbin "assets/setup/actions_b.bin", $18DE, $2

data_C2ED31:
    .incbin "assets/setup/actions_b.bin", $18E0, $2

data_C2ED33:
    .incbin "assets/setup/actions_b.bin", $18E2, $2

data_C2ED35:
    .incbin "assets/setup/actions_b.bin", $18E4, $2

data_C2ED37:
    .incbin "assets/setup/actions_b.bin", $18E6, $2

data_C2ED39:
    .incbin "assets/setup/actions_b.bin", $18E8, $2

data_C2ED3B:
    .incbin "assets/setup/actions_b.bin", $18EA, $2

data_C2ED3D:
    .incbin "assets/setup/actions_b.bin", $18EC, $2

data_C2ED3F:
    .incbin "assets/setup/actions_b.bin", $18EE, $2

data_C2ED41:
    .incbin "assets/setup/actions_b.bin", $18F0, $2

data_C2ED43:
    .incbin "assets/setup/actions_b.bin", $18F2, $2

data_C2ED45:
    .incbin "assets/setup/actions_b.bin", $18F4, $2

data_C2ED47:
    .incbin "assets/setup/actions_b.bin", $18F6, $2

data_C2ED49:
    .incbin "assets/setup/actions_b.bin", $18F8, $2

data_C2ED4B:
    .incbin "assets/setup/actions_b.bin", $18FA, $3

data_C2ED4E:
    .incbin "assets/setup/actions_b.bin", $18FD, $3

data_C2ED51:
    .incbin "assets/setup/actions_b.bin", $1900, $3

data_C2ED54:
    .incbin "assets/setup/actions_b.bin", $1903, $3

data_C2ED57:
    .incbin "assets/setup/actions_b.bin", $1906, $3

data_C2ED5A:
    .incbin "assets/setup/actions_b.bin", $1909, $3

data_C2ED5D:
    .incbin "assets/setup/actions_b.bin", $190C, $3

data_C2ED60:
    .incbin "assets/setup/actions_b.bin", $190F, $3

data_C2ED63:
    .incbin "assets/setup/actions_b.bin", $1912, $2

GreatViper_ActionTable:
    .addr .loword(GreatViper_Action00)
    .addr .loword(GreatViper_Action01)
    .addr .loword(GreatViper_Action02)
    .addr .loword(GreatViper_Action03)
    .addr .loword(GreatViper_Action04)
    .addr .loword(GreatViper_Action05)
    .addr .loword(GreatViper_Action04)
    .addr .loword(GreatViper_Action07)
    .addr .loword(GreatViper_Action08)
    .addr .loword(GreatViper_Action09)
    .addr .loword(GreatViper_Action0A)
    .addr .loword(GreatViper_Action0B)
    .addr .loword(GreatViper_Action0C)
    .addr .loword(GreatViper_Action0D)
    .addr .loword(GreatViper_Action0E)
    .addr .loword(GreatViper_Action0F)
    .addr .loword(GreatViper_Action10)
    .addr .loword(GreatViper_Action11)
    .addr .loword(GreatViper_Action12)
    .addr .loword(GreatViper_Action13)
    .addr .loword(GreatViper_Action14)
    .addr .loword(GreatViper_Action15)
    .addr .loword(GreatViper_Action16)
    .addr .loword(GreatViper_Action17)
    .addr .loword(GreatViper_Action18)
    .addr .loword(GreatViper_Action19)
    .addr .loword(GreatViper_Action1A)
    .addr .loword(GreatViper_Action1B)
    .addr .loword(GreatViper_Action1C)
    .addr .loword(GreatViper_Action1D)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)
    .addr .loword(GreatViper_Action1E)

GreatViper_Action00:
    .incbin "assets/setup/actions_b.bin", $1974, $17
    .addr .loword(GreatViper_MoveWeavingMirrored)
    .incbin "assets/setup/actions_b.bin", $198D, $7

GreatViper_Action01:
    .incbin "assets/setup/actions_b.bin", $1994, $17
    .addr .loword(GreatViper_MoveWeaving)
    .incbin "assets/setup/actions_b.bin", $19AD, $7

GreatViper_Action02:
    .incbin "assets/setup/actions_b.bin", $19B4, $17
    .addr .loword(GreatViper_MoveWeavingMirrored)
    .incbin "assets/setup/actions_b.bin", $19CD, $7

GreatViper_Action03:
    .incbin "assets/setup/actions_b.bin", $19D4, $17
    .addr .loword(GreatViper_MoveWeaving)
    .incbin "assets/setup/actions_b.bin", $19ED, $7

GreatViper_Action04:
    .incbin "assets/setup/actions_b.bin", $19F4, $5
    .addr .loword(data_C2EE5E)

GreatViper_Action05:
    .incbin "assets/setup/actions_b.bin", $19FB, $5
    .addr .loword(data_C2EE5E)

GreatViper_Action07:
    .incbin "assets/setup/actions_b.bin", $1A02, $5
    .addr .loword(data_C2EE5E)

GreatViper_Action08:
    .incbin "assets/setup/actions_b.bin", $1A09, $4

data_C2EE5E:
    .incbin "assets/setup/actions_b.bin", $1A0D, $A

GreatViper_Action09:
    .incbin "assets/setup/actions_b.bin", $1A17, $12
    .addr .loword(GreatViper_MoveWeavingMirrored)
    .incbin "assets/setup/actions_b.bin", $1A2B, $4

GreatViper_Action0A:
    .incbin "assets/setup/actions_b.bin", $1A2F, $12
    .addr .loword(GreatViper_MoveWeaving)
    .incbin "assets/setup/actions_b.bin", $1A43, $4

GreatViper_Action0B:
    .incbin "assets/setup/actions_b.bin", $1A47, $12
    .addr .loword(GreatViper_MoveWeavingMirrored)
    .incbin "assets/setup/actions_b.bin", $1A5B, $4

GreatViper_Action0C:
    .incbin "assets/setup/actions_b.bin", $1A5F, $12
    .addr .loword(GreatViper_MoveWeaving)
    .incbin "assets/setup/actions_b.bin", $1A73, $4

GreatViper_Action0D:
    .incbin "assets/setup/actions_b.bin", $1A77, $5
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1A7E, $1

GreatViper_Action0E:
    .incbin "assets/setup/actions_b.bin", $1A7F, $5
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1A86, $1

GreatViper_Action0F:
    .incbin "assets/setup/actions_b.bin", $1A87, $5
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1A8E, $1

GreatViper_Action10:
    .incbin "assets/setup/actions_b.bin", $1A8F, $5
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1A96, $1

GreatViper_Action11:
    .incbin "assets/setup/actions_b.bin", $1A97, $B

GreatViper_Action12:
    .incbin "assets/setup/actions_b.bin", $1AA2, $B

GreatViper_Action13:
    .incbin "assets/setup/actions_b.bin", $1AAD, $7

GreatViper_Action14:
    .incbin "assets/setup/actions_b.bin", $1AB4, $3

data_C2EF08:
    .incbin "assets/setup/actions_b.bin", $1AB7, $17
    .addr .loword(GreatViper_MoveWeavingMirrored)
    .incbin "assets/setup/actions_b.bin", $1AD0, $1
    .addr .loword(GreatViper_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $1AD3, $4

GreatViper_Action15:
    .incbin "assets/setup/actions_b.bin", $1AD7, $3

data_C2EF2B:
    .incbin "assets/setup/actions_b.bin", $1ADA, $17
    .addr .loword(GreatViper_MoveWeaving)
    .incbin "assets/setup/actions_b.bin", $1AF3, $1
    .addr .loword(GreatViper_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $1AF6, $4

GreatViper_Action16:
    .incbin "assets/setup/actions_b.bin", $1AFA, $3

data_C2EF4E:
    .incbin "assets/setup/actions_b.bin", $1AFD, $17
    .addr .loword(GreatViper_MoveWeavingMirrored)
    .incbin "assets/setup/actions_b.bin", $1B16, $1
    .addr .loword(GreatViper_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $1B19, $4

GreatViper_Action17:
    .incbin "assets/setup/actions_b.bin", $1B1D, $3

data_C2EF71:
    .incbin "assets/setup/actions_b.bin", $1B20, $17
    .addr .loword(GreatViper_MoveWeaving)
    .incbin "assets/setup/actions_b.bin", $1B39, $1
    .addr .loword(GreatViper_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $1B3C, $7

GreatViper_Action18:
    .incbin "assets/setup/actions_b.bin", $1B43, $1
    .addr .loword(GreatViper_ReleaseTarget)
    .incbin "assets/setup/actions_b.bin", $1B46, $1
    .addr .loword(SetupObj_MarkHitOnTarget)
    .incbin "assets/setup/actions_b.bin", $1B49, $4

GreatViper_Action19:
    .incbin "assets/setup/actions_b.bin", $1B4D, $4
    .addr .loword(data_C2EF08)

GreatViper_Action1A:
    .incbin "assets/setup/actions_b.bin", $1B53, $4
    .addr .loword(data_C2EF2B)

GreatViper_Action1B:
    .incbin "assets/setup/actions_b.bin", $1B59, $4
    .addr .loword(data_C2EF4E)

GreatViper_Action1C:
    .incbin "assets/setup/actions_b.bin", $1B5F, $4
    .addr .loword(data_C2EF71)

GreatViper_Action1D:
    .incbin "assets/setup/actions_b.bin", $1B65, $7

GreatViper_Action1E:
    .incbin "assets/setup/actions_b.bin", $1B6C, $1
