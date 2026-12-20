; object/object_c2d3f9.s
; C2:D3F9-C2:EFBE
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2_2"

.export ColorPulseTask_Update, ScriptedObj_Data_b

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
    .addr .loword(ScriptedObj_Data_b+26)
    .addr .loword(ScriptedObj_Data_b+28)
    .addr .loword(ScriptedObj_Data_b+126)
    .incbin "assets/setup/actions_b.bin", $12, $2
    .addr .loword(KettleKin_OnDeath)
    .incbin "assets/setup/actions_b.bin", $16, $68
    .addr .loword(ScriptedObj_Data_b+254)
    .addr .loword(ScriptedObj_Data_b+261)
    .addr .loword(ScriptedObj_Data_b+268)
    .addr .loword(ScriptedObj_Data_b+276)
    .addr .loword(ScriptedObj_Data_b+284)
    .addr .loword(ScriptedObj_Data_b+291)
    .addr .loword(ScriptedObj_Data_b+298)
    .addr .loword(ScriptedObj_Data_b+306)
    .addr .loword(ScriptedObj_Data_b+314)
    .addr .loword(ScriptedObj_Data_b+321)
    .addr .loword(ScriptedObj_Data_b+328)
    .addr .loword(ScriptedObj_Data_b+336)
    .addr .loword(ScriptedObj_Data_b+344)
    .addr .loword(ScriptedObj_Data_b+351)
    .addr .loword(ScriptedObj_Data_b+358)
    .addr .loword(ScriptedObj_Data_b+366)
    .addr .loword(ScriptedObj_Data_b+374)
    .addr .loword(ScriptedObj_Data_b+374)
    .addr .loword(ScriptedObj_Data_b+374)
    .addr .loword(ScriptedObj_Data_b+374)
    .addr .loword(ScriptedObj_Data_b+374)
    .addr .loword(ScriptedObj_Data_b+374)
    .addr .loword(ScriptedObj_Data_b+374)
    .addr .loword(ScriptedObj_Data_b+374)
    .addr .loword(ScriptedObj_Data_b+374)
    .addr .loword(ScriptedObj_Data_b+381)
    .addr .loword(ScriptedObj_Data_b+388)
    .addr .loword(ScriptedObj_Data_b+396)
    .addr .loword(ScriptedObj_Data_b+374)
    .addr .loword(ScriptedObj_Data_b+381)
    .addr .loword(ScriptedObj_Data_b+388)
    .addr .loword(ScriptedObj_Data_b+396)
    .addr .loword(ScriptedObj_Data_b+404)
    .addr .loword(ScriptedObj_Data_b+414)
    .addr .loword(ScriptedObj_Data_b+424)
    .addr .loword(ScriptedObj_Data_b+431)
    .addr .loword(ScriptedObj_Data_b+438)
    .addr .loword(ScriptedObj_Data_b+438)
    .addr .loword(ScriptedObj_Data_b+438)
    .addr .loword(ScriptedObj_Data_b+448)
    .addr .loword(ScriptedObj_Data_b+458)
    .addr .loword(ScriptedObj_Data_b+465)
    .addr .loword(ScriptedObj_Data_b+472)
    .addr .loword(ScriptedObj_Data_b+480)
    .addr .loword(ScriptedObj_Data_b+458)
    .addr .loword(ScriptedObj_Data_b+465)
    .addr .loword(ScriptedObj_Data_b+472)
    .addr .loword(ScriptedObj_Data_b+480)
    .addr .loword(ScriptedObj_Data_b+488)
    .addr .loword(ScriptedObj_Data_b+498)
    .addr .loword(ScriptedObj_Data_b+508)
    .addr .loword(ScriptedObj_Data_b+518)
    .addr .loword(ScriptedObj_Data_b+518)
    .addr .loword(ScriptedObj_Data_b+518)
    .addr .loword(ScriptedObj_Data_b+518)
    .addr .loword(ScriptedObj_Data_b+518)
    .addr .loword(ScriptedObj_Data_b+518)
    .addr .loword(ScriptedObj_Data_b+518)
    .addr .loword(ScriptedObj_Data_b+518)
    .addr .loword(ScriptedObj_Data_b+518)
    .addr .loword(ScriptedObj_Data_b+518)
    .addr .loword(ScriptedObj_Data_b+518)
    .addr .loword(ScriptedObj_Data_b+518)
    .addr .loword(ScriptedObj_Data_b+518)
    .incbin "assets/setup/actions_b.bin", $FE, $AE
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1AE, $5
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1B5, $56
    .addr .loword(Minotaur_Init)
    .addr .loword(Minotaur_ChooseIdleList)
    .addr .loword(Minotaur_ChooseAttack)
    .incbin "assets/setup/actions_b.bin", $211, $2
    .addr .loword(ScriptedObj_Data_b+575)
    .addr .loword(ScriptedObj_Data_b+545)
    .addr .loword(ScriptedObj_Data_b+633)
    .incbin "assets/setup/actions_b.bin", $219, $2
    .addr .loword(Minotaur_OnDeath)
    .incbin "assets/setup/actions_b.bin", $21D, $5C
    .addr .loword(ScriptedObj_Data_b+761)
    .addr .loword(ScriptedObj_Data_b+768)
    .addr .loword(ScriptedObj_Data_b+775)
    .addr .loword(ScriptedObj_Data_b+783)
    .addr .loword(ScriptedObj_Data_b+791)
    .addr .loword(ScriptedObj_Data_b+798)
    .addr .loword(ScriptedObj_Data_b+805)
    .addr .loword(ScriptedObj_Data_b+813)
    .addr .loword(ScriptedObj_Data_b+821)
    .addr .loword(ScriptedObj_Data_b+828)
    .addr .loword(ScriptedObj_Data_b+835)
    .addr .loword(ScriptedObj_Data_b+843)
    .addr .loword(ScriptedObj_Data_b+851)
    .addr .loword(ScriptedObj_Data_b+851)
    .addr .loword(ScriptedObj_Data_b+851)
    .addr .loword(ScriptedObj_Data_b+851)
    .addr .loword(ScriptedObj_Data_b+851)
    .addr .loword(ScriptedObj_Data_b+858)
    .addr .loword(ScriptedObj_Data_b+865)
    .addr .loword(ScriptedObj_Data_b+873)
    .addr .loword(ScriptedObj_Data_b+881)
    .addr .loword(ScriptedObj_Data_b+888)
    .addr .loword(ScriptedObj_Data_b+895)
    .addr .loword(ScriptedObj_Data_b+903)
    .addr .loword(ScriptedObj_Data_b+911)
    .addr .loword(ScriptedObj_Data_b+918)
    .addr .loword(ScriptedObj_Data_b+925)
    .addr .loword(ScriptedObj_Data_b+933)
    .addr .loword(ScriptedObj_Data_b+941)
    .addr .loword(ScriptedObj_Data_b+947)
    .addr .loword(ScriptedObj_Data_b+953)
    .addr .loword(ScriptedObj_Data_b+960)
    .addr .loword(ScriptedObj_Data_b+974)
    .addr .loword(ScriptedObj_Data_b+978)
    .addr .loword(ScriptedObj_Data_b+994)
    .addr .loword(ScriptedObj_Data_b+998)
    .addr .loword(ScriptedObj_Data_b+1014)
    .addr .loword(ScriptedObj_Data_b+1019)
    .addr .loword(ScriptedObj_Data_b+1035)
    .addr .loword(ScriptedObj_Data_b+1040)
    .addr .loword(ScriptedObj_Data_b+1065)
    .addr .loword(ScriptedObj_Data_b+1069)
    .addr .loword(ScriptedObj_Data_b+1073)
    .addr .loword(ScriptedObj_Data_b+1078)
    .addr .loword(ScriptedObj_Data_b+1083)
    .addr .loword(ScriptedObj_Data_b+1087)
    .addr .loword(ScriptedObj_Data_b+1091)
    .addr .loword(ScriptedObj_Data_b+1098)
    .addr .loword(ScriptedObj_Data_b+1105)
    .addr .loword(ScriptedObj_Data_b+1112)
    .addr .loword(ScriptedObj_Data_b+1119)
    .addr .loword(ScriptedObj_Data_b+1130)
    .addr .loword(ScriptedObj_Data_b+1137)
    .addr .loword(ScriptedObj_Data_b+1144)
    .addr .loword(ScriptedObj_Data_b+1151)
    .addr .loword(ScriptedObj_Data_b+1158)
    .addr .loword(ScriptedObj_Data_b+1158)
    .addr .loword(ScriptedObj_Data_b+1158)
    .addr .loword(ScriptedObj_Data_b+1158)
    .addr .loword(ScriptedObj_Data_b+1158)
    .addr .loword(ScriptedObj_Data_b+1158)
    .addr .loword(ScriptedObj_Data_b+1158)
    .addr .loword(ScriptedObj_Data_b+1158)
    .addr .loword(ScriptedObj_Data_b+1158)
    .incbin "assets/setup/actions_b.bin", $2F9, $B8
    .addr .loword(ScriptedObj_Data_b+964)
    .incbin "assets/setup/actions_b.bin", $3B3, $4
    .addr .loword(ScriptedObj_Data_b+964)
    .incbin "assets/setup/actions_b.bin", $3B9, $5
    .addr .loword(ScriptedObj_Data_b+964)
    .incbin "assets/setup/actions_b.bin", $3C0, $B
    .addr .loword(SetupObj_TestEntityOffsetHigh)
    .incbin "assets/setup/actions_b.bin", $3CD, $13
    .addr .loword(ScriptedObj_Data_b+1053)
    .incbin "assets/setup/actions_b.bin", $3E2, $12
    .addr .loword(ScriptedObj_Data_b+1053)
    .incbin "assets/setup/actions_b.bin", $3F6, $13
    .addr .loword(ScriptedObj_Data_b+1053)
    .incbin "assets/setup/actions_b.bin", $40B, $1B
    .addr .loword(SetupObj_StepWithSlideZero)
    .incbin "assets/setup/actions_b.bin", $428, $1F
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $449, $25
    .addr .loword(SetupObj_FadeToNormalPalettes)
    .incbin "assets/setup/actions_b.bin", $470, $5
    .addr .loword(SetupObj_EndWhenNearOrTimeout)
    .incbin "assets/setup/actions_b.bin", $477, $2
    .addr .loword(SetupObj_FadeToGlowPalettes)
    .incbin "assets/setup/actions_b.bin", $47B, $1
    .addr .loword(SetupObj_EndAfterGlow)
    .incbin "assets/setup/actions_b.bin", $47E, $D
    .addr .loword(Aegagropilon_Init)
    .addr .loword(Aegagropilon_ChooseIdleList)
    .addr .loword(Aegagropilon_ChooseAttack)
    .addr .loword(Aegagropilon_ChooseHitList)
    .addr .loword(ScriptedObj_Data_b+1185)
    .addr .loword(ScriptedObj_Data_b+1187)
    .addr .loword(ScriptedObj_Data_b+1225)
    .incbin "assets/setup/actions_b.bin", $499, $2
    .addr .loword(Aegagropilon_OnDeath)
    .incbin "assets/setup/actions_b.bin", $49D, $2C
    .addr .loword(ScriptedObj_Data_b+1321)
    .addr .loword(ScriptedObj_Data_b+1321)
    .addr .loword(ScriptedObj_Data_b+1321)
    .addr .loword(ScriptedObj_Data_b+1321)
    .addr .loword(ScriptedObj_Data_b+1328)
    .addr .loword(ScriptedObj_Data_b+1335)
    .addr .loword(ScriptedObj_Data_b+1341)
    .addr .loword(ScriptedObj_Data_b+1347)
    .addr .loword(ScriptedObj_Data_b+1357)
    .addr .loword(ScriptedObj_Data_b+1364)
    .addr .loword(ScriptedObj_Data_b+1376)
    .addr .loword(ScriptedObj_Data_b+1401)
    .addr .loword(ScriptedObj_Data_b+1408)
    .addr .loword(ScriptedObj_Data_b+1444)
    .addr .loword(ScriptedObj_Data_b+1460)
    .addr .loword(ScriptedObj_Data_b+1489)
    .addr .loword(ScriptedObj_Data_b+1501)
    .addr .loword(ScriptedObj_Data_b+1526)
    .addr .loword(ScriptedObj_Data_b+1562)
    .addr .loword(ScriptedObj_Data_b+1566)
    .addr .loword(ScriptedObj_Data_b+1573)
    .addr .loword(ScriptedObj_Data_b+1588)
    .addr .loword(ScriptedObj_Data_b+1598)
    .addr .loword(ScriptedObj_Data_b+1614)
    .addr .loword(ScriptedObj_Data_b+1626)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .addr .loword(ScriptedObj_Data_b+1635)
    .incbin "assets/setup/actions_b.bin", $529, $B
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $536, $5
    .addr .loword(ScriptedObj_Data_b+1350)
    .incbin "assets/setup/actions_b.bin", $53D, $4
    .addr .loword(ScriptedObj_Data_b+1350)
    .incbin "assets/setup/actions_b.bin", $543, $30
    .addr .loword(Aegagropilon_MoveWithGravity)
    .incbin "assets/setup/actions_b.bin", $575, $1
    .addr .loword(Aegagropilon_TestHigh)
    .incbin "assets/setup/actions_b.bin", $578, $2
    .addr .loword(SetupObj_SteerTowardTarget)
    .incbin "assets/setup/actions_b.bin", $57C, $22
    .addr .loword(Aegagropilon_MoveWithGravity)
    .incbin "assets/setup/actions_b.bin", $5A0, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_b.bin", $5A3, $5
    .addr .loword(SetupObj_AimAtTargetSpeed12)
    .incbin "assets/setup/actions_b.bin", $5AA, $4
    .addr .loword(SetupObj_MoveRebounding)
    .incbin "assets/setup/actions_b.bin", $5B0, $15
    .addr .loword(SetupObj_AimAtTargetSpeed12)
    .incbin "assets/setup/actions_b.bin", $5C7, $4
    .addr .loword(SetupObj_MoveRebounding)
    .incbin "assets/setup/actions_b.bin", $5CD, $23
    .addr .loword(Aegagropilon_MoveWithGravity)
    .incbin "assets/setup/actions_b.bin", $5F2, $1
    .addr .loword(Aegagropilon_TestHigh)
    .incbin "assets/setup/actions_b.bin", $5F5, $1F
    .addr .loword(Aegagropilon_MoveWithGravity)
    .incbin "assets/setup/actions_b.bin", $616, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_b.bin", $619, $9
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $624, $A
    .addr .loword(Aegagropilon_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $630, $8
    .addr .loword(Aegagropilon_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $63A, $5
    .addr .loword(Aegagropilon_MarkHitOnTarget)
    .incbin "assets/setup/actions_b.bin", $641, $4
    .addr .loword(SetupObj_MarkHitOnTarget)
    .incbin "assets/setup/actions_b.bin", $647, $1
    .addr .loword(Aegagropilon_ReleaseTarget)
    .incbin "assets/setup/actions_b.bin", $64A, $37
    .addr .loword(ScriptedObj_Data_b+1197)
    .addr .loword(ScriptedObj_Data_b+1191)
    .addr .loword(ScriptedObj_Data_b+1195)
    .addr .loword(ScriptedObj_Data_b+1193)
    .addr .loword(ScriptedObj_Data_b+1201)
    .addr .loword(ScriptedObj_Data_b+1203)
    .addr .loword(ScriptedObj_Data_b+1212)
    .addr .loword(ScriptedObj_Data_b+1214)
    .addr .loword(ScriptedObj_Data_b+1216)
    .addr .loword(ScriptedObj_Data_b+1216)
    .addr .loword(ScriptedObj_Data_b+1187)
    .addr .loword(ScriptedObj_Data_b+1189)
    .incbin "assets/setup/actions_b.bin", $699, $4
    .addr .loword(SpikeyTiger_Init)
    .addr .loword(SpikeyTiger_ChooseIdleList)
    .addr .loword(SpikeyTiger_ChooseAttack)
    .addr .loword(SpikeyTiger_ChooseHitList)
    .addr .loword(ScriptedObj_Data_b+1715)
    .incbin "assets/setup/actions_b.bin", $6A7, $2
    .addr .loword(ScriptedObj_Data_b+1788)
    .incbin "assets/setup/actions_b.bin", $6AB, $2
    .addr .loword(SpikeyTiger_OnDeath)
    .incbin "assets/setup/actions_b.bin", $6AF, $4D
    .addr .loword(ScriptedObj_Data_b+1884)
    .addr .loword(ScriptedObj_Data_b+1892)
    .addr .loword(ScriptedObj_Data_b+1900)
    .addr .loword(ScriptedObj_Data_b+1913)
    .addr .loword(ScriptedObj_Data_b+1921)
    .addr .loword(ScriptedObj_Data_b+1929)
    .addr .loword(ScriptedObj_Data_b+1933)
    .addr .loword(ScriptedObj_Data_b+1944)
    .addr .loword(ScriptedObj_Data_b+1955)
    .addr .loword(ScriptedObj_Data_b+1959)
    .addr .loword(ScriptedObj_Data_b+1992)
    .addr .loword(ScriptedObj_Data_b+1999)
    .addr .loword(ScriptedObj_Data_b+2006)
    .addr .loword(ScriptedObj_Data_b+2013)
    .addr .loword(ScriptedObj_Data_b+2020)
    .addr .loword(ScriptedObj_Data_b+2027)
    .addr .loword(ScriptedObj_Data_b+2031)
    .addr .loword(ScriptedObj_Data_b+2035)
    .addr .loword(ScriptedObj_Data_b+2066)
    .addr .loword(ScriptedObj_Data_b+2099)
    .addr .loword(ScriptedObj_Data_b+2114)
    .addr .loword(ScriptedObj_Data_b+2130)
    .addr .loword(ScriptedObj_Data_b+2140)
    .addr .loword(ScriptedObj_Data_b+2150)
    .addr .loword(ScriptedObj_Data_b+2169)
    .addr .loword(ScriptedObj_Data_b+2188)
    .addr .loword(ScriptedObj_Data_b+2207)
    .addr .loword(ScriptedObj_Data_b+2218)
    .addr .loword(ScriptedObj_Data_b+2237)
    .addr .loword(ScriptedObj_Data_b+2256)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .addr .loword(ScriptedObj_Data_b+2275)
    .incbin "assets/setup/actions_b.bin", $75C, $14
    .addr .loword(SpikeyTiger_StartDeath)
    .incbin "assets/setup/actions_b.bin", $772, $1
    .addr .loword(SpikeyTiger_DeathStep)
    .incbin "assets/setup/actions_b.bin", $775, $4D
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $7C4, $1D
    .addr .loword(SpikeyTiger_EndEffect)
    .incbin "assets/setup/actions_b.bin", $7E3, $5
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $7EA, $22
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $80E, $1
    .addr .loword(SetupObj_LandBelowHeight32)
    .incbin "assets/setup/actions_b.bin", $811, $2B
    .addr .loword(SetupObj_SteerTowardTarget)
    .incbin "assets/setup/actions_b.bin", $83E, $8
    .addr .loword(SetupObj_AimAtTargetSpeed12)
    .incbin "assets/setup/actions_b.bin", $848, $4
    .addr .loword(SetupObj_MoveRebounding)
    .incbin "assets/setup/actions_b.bin", $84E, $B
    .addr .loword(SpikeyTiger_PinTarget)
    .incbin "assets/setup/actions_b.bin", $85B, $2
    .addr .loword(SpikeyTiger_ReleaseTarget)
    .incbin "assets/setup/actions_b.bin", $85F, $1
    .addr .loword(SetupObj_MarkHitOnTarget)
    .incbin "assets/setup/actions_b.bin", $862, $86
    .addr .loword(BitingLizard_Init)
    .addr .loword(BitingLizard_ChooseIdleList)
    .addr .loword(BitingLizard_ChooseAttack)
    .addr .loword(BitingLizard_ChooseHitList)
    .addr .loword(ScriptedObj_Data_b+2310)
    .addr .loword(ScriptedObj_Data_b+2313)
    .addr .loword(ScriptedObj_Data_b+2371)
    .incbin "assets/setup/actions_b.bin", $8F6, $2
    .addr .loword(BitingLizard_OnDeath)
    .incbin "assets/setup/actions_b.bin", $8FA, $2
    .addr .loword(ScriptedObj_Data_b+2302)
    .addr .loword(BitingLizard_DeathStart)
    .incbin "assets/setup/actions_b.bin", $900, $2
    .addr .loword(BitingLizard_DeathFlicker)
    .addr .loword(BitingLizard_DeathEnd)
    .incbin "assets/setup/actions_b.bin", $906, $3D
    .addr .loword(ScriptedObj_Data_b+2467)
    .addr .loword(ScriptedObj_Data_b+2477)
    .addr .loword(ScriptedObj_Data_b+2481)
    .addr .loword(ScriptedObj_Data_b+2512)
    .addr .loword(ScriptedObj_Data_b+2519)
    .addr .loword(ScriptedObj_Data_b+2536)
    .addr .loword(ScriptedObj_Data_b+2543)
    .addr .loword(ScriptedObj_Data_b+2550)
    .addr .loword(ScriptedObj_Data_b+2558)
    .addr .loword(ScriptedObj_Data_b+2566)
    .addr .loword(ScriptedObj_Data_b+2573)
    .addr .loword(ScriptedObj_Data_b+2580)
    .addr .loword(ScriptedObj_Data_b+2588)
    .addr .loword(ScriptedObj_Data_b+2596)
    .addr .loword(ScriptedObj_Data_b+2596)
    .addr .loword(ScriptedObj_Data_b+2596)
    .addr .loword(ScriptedObj_Data_b+2596)
    .addr .loword(ScriptedObj_Data_b+2596)
    .addr .loword(ScriptedObj_Data_b+2603)
    .addr .loword(ScriptedObj_Data_b+2610)
    .addr .loword(ScriptedObj_Data_b+2618)
    .addr .loword(ScriptedObj_Data_b+2626)
    .addr .loword(ScriptedObj_Data_b+2633)
    .addr .loword(ScriptedObj_Data_b+2640)
    .addr .loword(ScriptedObj_Data_b+2648)
    .addr .loword(ScriptedObj_Data_b+2656)
    .addr .loword(ScriptedObj_Data_b+2656)
    .addr .loword(ScriptedObj_Data_b+2656)
    .addr .loword(ScriptedObj_Data_b+2656)
    .addr .loword(ScriptedObj_Data_b+2656)
    .addr .loword(ScriptedObj_Data_b+2666)
    .addr .loword(ScriptedObj_Data_b+2673)
    .addr .loword(ScriptedObj_Data_b+2686)
    .addr .loword(ScriptedObj_Data_b+2699)
    .addr .loword(ScriptedObj_Data_b+2709)
    .addr .loword(ScriptedObj_Data_b+2743)
    .addr .loword(ScriptedObj_Data_b+2750)
    .addr .loword(ScriptedObj_Data_b+2760)
    .addr .loword(ScriptedObj_Data_b+2773)
    .addr .loword(ScriptedObj_Data_b+2792)
    .addr .loword(ScriptedObj_Data_b+2811)
    .addr .loword(ScriptedObj_Data_b+2831)
    .addr .loword(ScriptedObj_Data_b+2865)
    .addr .loword(ScriptedObj_Data_b+2882)
    .addr .loword(ScriptedObj_Data_b+2892)
    .addr .loword(ScriptedObj_Data_b+2892)
    .addr .loword(ScriptedObj_Data_b+2892)
    .addr .loword(ScriptedObj_Data_b+2892)
    .incbin "assets/setup/actions_b.bin", $9A3, $7
    .addr .loword(BitingLizard_TestNearTarget)
    .incbin "assets/setup/actions_b.bin", $9AC, $16
    .addr .loword(SetupObj_SetRandomSpeed)
    .incbin "assets/setup/actions_b.bin", $9C4, $6
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $9CC, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_b.bin", $9CF, $5
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $9D6, $5
    .addr .loword(BitingLizard_LoadLizardStats)
    .incbin "assets/setup/actions_b.bin", $9DD, $4B
    .addr .loword(BitingLizard_GrabTarget)
    .incbin "assets/setup/actions_b.bin", $A2A, $5
    .addr .loword(BitingLizard_GrabTarget)
    .incbin "assets/setup/actions_b.bin", $A31, $6
    .addr .loword(BitingLizard_GrabTarget)
    .incbin "assets/setup/actions_b.bin", $A39, $6
    .addr .loword(BitingLizard_GrabTarget)
    .incbin "assets/setup/actions_b.bin", $A41, $5
    .addr .loword(SetupObj_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $A48, $5
    .addr .loword(SetupObj_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $A4F, $6
    .addr .loword(SetupObj_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $A57, $6
    .addr .loword(SetupObj_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $A5F, $F
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $A70, $8
    .addr .loword(BitingLizard_LoadAttack)
    .incbin "assets/setup/actions_b.bin", $A7A, $1
    .addr .loword(SetupObj_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $A7D, $5
    .addr .loword(BitingLizard_SpitTarget)
    .incbin "assets/setup/actions_b.bin", $A84, $1
    .addr .loword(SetupObj_MarkHitOnTarget)
    .incbin "assets/setup/actions_b.bin", $A87, $1
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $A8A, $5
    .addr .loword(BitingLizard_ReleaseTarget)
    .incbin "assets/setup/actions_b.bin", $A91, $15
    .addr .loword(SetupObj_SetRandomSpeed)
    .incbin "assets/setup/actions_b.bin", $AA8, $6
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $AB0, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_b.bin", $AB3, $F
    .addr .loword(BitingLizard_LoadLizardStats)
    .incbin "assets/setup/actions_b.bin", $AC4, $1
    .addr .loword(BitingLizard_RestorePalette)
    .incbin "assets/setup/actions_b.bin", $AC7, $5
    .addr .loword(BitingLizard_SpitTarget)
    .incbin "assets/setup/actions_b.bin", $ACE, $1
    .addr .loword(SetupObj_MarkHitOnTarget)
    .incbin "assets/setup/actions_b.bin", $AD1, $15
    .addr .loword(ScriptedObj_Data_b+2848)
    .incbin "assets/setup/actions_b.bin", $AE8, $11
    .addr .loword(ScriptedObj_Data_b+2848)
    .incbin "assets/setup/actions_b.bin", $AFB, $12
    .addr .loword(ScriptedObj_Data_b+2848)
    .incbin "assets/setup/actions_b.bin", $B0F, $1C
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $B2D, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_b.bin", $B30, $2
    .addr .loword(BitingLizard_LoadLizardStats)
    .incbin "assets/setup/actions_b.bin", $B34, $1
    .addr .loword(BitingLizard_RestorePalette)
    .incbin "assets/setup/actions_b.bin", $B37, $1A
    .addr .loword(Gigas_Init)
    .addr .loword(Gigas_ChooseIdleList)
    .addr .loword(Gigas_ChooseAttack)
    .incbin "assets/setup/actions_b.bin", $B57, $2
    .addr .loword(ScriptedObj_Data_b+2919)
    .addr .loword(ScriptedObj_Data_b+2921)
    .addr .loword(ScriptedObj_Data_b+2966)
    .incbin "assets/setup/actions_b.bin", $B5F, $2
    .addr .loword(Gigas_OnDeath)
    .incbin "assets/setup/actions_b.bin", $B63, $33
    .addr .loword(ScriptedObj_Data_b+3066)
    .addr .loword(ScriptedObj_Data_b+3074)
    .addr .loword(ScriptedObj_Data_b+3078)
    .addr .loword(ScriptedObj_Data_b+3086)
    .addr .loword(ScriptedObj_Data_b+3090)
    .addr .loword(ScriptedObj_Data_b+3104)
    .addr .loword(ScriptedObj_Data_b+3123)
    .addr .loword(ScriptedObj_Data_b+3143)
    .addr .loword(ScriptedObj_Data_b+3150)
    .addr .loword(ScriptedObj_Data_b+3157)
    .addr .loword(ScriptedObj_Data_b+3157)
    .addr .loword(ScriptedObj_Data_b+3157)
    .addr .loword(ScriptedObj_Data_b+3164)
    .addr .loword(ScriptedObj_Data_b+3171)
    .addr .loword(ScriptedObj_Data_b+3182)
    .addr .loword(ScriptedObj_Data_b+3193)
    .addr .loword(ScriptedObj_Data_b+3193)
    .addr .loword(ScriptedObj_Data_b+3200)
    .addr .loword(ScriptedObj_Data_b+3200)
    .addr .loword(ScriptedObj_Data_b+3209)
    .addr .loword(ScriptedObj_Data_b+3062)
    .addr .loword(ScriptedObj_Data_b+3220)
    .addr .loword(ScriptedObj_Data_b+3220)
    .addr .loword(ScriptedObj_Data_b+3227)
    .addr .loword(ScriptedObj_Data_b+3234)
    .addr .loword(ScriptedObj_Data_b+3245)
    .addr .loword(ScriptedObj_Data_b+3249)
    .addr .loword(ScriptedObj_Data_b+3255)
    .addr .loword(ScriptedObj_Data_b+3261)
    .addr .loword(ScriptedObj_Data_b+3271)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .addr .loword(ScriptedObj_Data_b+3278)
    .incbin "assets/setup/actions_b.bin", $BF6, $2
    .addr .loword(ScriptedObj_Data_b+3067)
    .incbin "assets/setup/actions_b.bin", $BFA, $A
    .addr .loword(ScriptedObj_Data_b+3079)
    .incbin "assets/setup/actions_b.bin", $C06, $31
    .addr .loword(Gigas_ChaseTarget)
    .incbin "assets/setup/actions_b.bin", $C39, $44
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $C7F, $2
    .addr .loword(Gigas_SpawnOrbs)
    .incbin "assets/setup/actions_b.bin", $C83, $32
    .addr .loword(ScriptedObj_Data_b+3264)
    .incbin "assets/setup/actions_b.bin", $CB7, $4
    .addr .loword(ScriptedObj_Data_b+3264)
    .incbin "assets/setup/actions_b.bin", $CBD, $16
    .addr .loword(Hexas_Init)
    .addr .loword(Hexas_ChooseIdleList)
    .addr .loword(Hexas_ChooseAttack)
    .incbin "assets/setup/actions_b.bin", $CD9, $2
    .addr .loword(ScriptedObj_Data_b+3305)
    .addr .loword(ScriptedObj_Data_b+3307)
    .addr .loword(ScriptedObj_Data_b+3362)
    .incbin "assets/setup/actions_b.bin", $CE1, $2
    .addr .loword(Hexas_OnDeath)
    .incbin "assets/setup/actions_b.bin", $CE5, $3D
    .addr .loword(ScriptedObj_Data_b+3458)
    .addr .loword(ScriptedObj_Data_b+3465)
    .addr .loword(ScriptedObj_Data_b+3481)
    .addr .loword(ScriptedObj_Data_b+3500)
    .addr .loword(ScriptedObj_Data_b+3517)
    .addr .loword(ScriptedObj_Data_b+3541)
    .addr .loword(ScriptedObj_Data_b+3548)
    .addr .loword(ScriptedObj_Data_b+3561)
    .addr .loword(ScriptedObj_Data_b+3574)
    .addr .loword(ScriptedObj_Data_b+3587)
    .addr .loword(ScriptedObj_Data_b+3600)
    .addr .loword(ScriptedObj_Data_b+3617)
    .addr .loword(ScriptedObj_Data_b+3623)
    .addr .loword(ScriptedObj_Data_b+3629)
    .addr .loword(ScriptedObj_Data_b+3635)
    .addr .loword(ScriptedObj_Data_b+3641)
    .addr .loword(ScriptedObj_Data_b+3648)
    .addr .loword(ScriptedObj_Data_b+3654)
    .addr .loword(ScriptedObj_Data_b+3660)
    .addr .loword(ScriptedObj_Data_b+3666)
    .addr .loword(ScriptedObj_Data_b+3673)
    .addr .loword(ScriptedObj_Data_b+3679)
    .addr .loword(ScriptedObj_Data_b+3685)
    .addr .loword(ScriptedObj_Data_b+3691)
    .addr .loword(ScriptedObj_Data_b+3698)
    .addr .loword(ScriptedObj_Data_b+3704)
    .addr .loword(ScriptedObj_Data_b+3710)
    .addr .loword(ScriptedObj_Data_b+3716)
    .addr .loword(ScriptedObj_Data_b+3723)
    .addr .loword(ScriptedObj_Data_b+3737)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .addr .loword(ScriptedObj_Data_b+3747)
    .incbin "assets/setup/actions_b.bin", $D82, $15
    .addr .loword(ScriptedObj_Data_b+3531)
    .incbin "assets/setup/actions_b.bin", $D99, $E
    .addr .loword(ScriptedObj_Data_b+3531)
    .incbin "assets/setup/actions_b.bin", $DA9, $12
    .addr .loword(ScriptedObj_Data_b+3531)
    .incbin "assets/setup/actions_b.bin", $DBD, $12
    .addr .loword(Hexas_StepWithSlide)
    .incbin "assets/setup/actions_b.bin", $DD1, $8
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $DDB, $C
    .addr .loword(ScriptedObj_Data_b+3610)
    .incbin "assets/setup/actions_b.bin", $DE9, $B
    .addr .loword(ScriptedObj_Data_b+3610)
    .incbin "assets/setup/actions_b.bin", $DF6, $B
    .addr .loword(ScriptedObj_Data_b+3610)
    .incbin "assets/setup/actions_b.bin", $E03, $B
    .addr .loword(ScriptedObj_Data_b+3610)
    .incbin "assets/setup/actions_b.bin", $E10, $B
    .addr .loword(Hexas_StartRowFade)
    .incbin "assets/setup/actions_b.bin", $E1D, $8
    .addr .loword(ScriptedObj_Data_b+3644)
    .incbin "assets/setup/actions_b.bin", $E27, $4
    .addr .loword(ScriptedObj_Data_b+3644)
    .incbin "assets/setup/actions_b.bin", $E2D, $4
    .addr .loword(ScriptedObj_Data_b+3644)
    .incbin "assets/setup/actions_b.bin", $E33, $4
    .addr .loword(ScriptedObj_Data_b+3644)
    .incbin "assets/setup/actions_b.bin", $E39, $B
    .addr .loword(ScriptedObj_Data_b+3669)
    .incbin "assets/setup/actions_b.bin", $E46, $4
    .addr .loword(ScriptedObj_Data_b+3669)
    .incbin "assets/setup/actions_b.bin", $E4C, $4
    .addr .loword(ScriptedObj_Data_b+3669)
    .incbin "assets/setup/actions_b.bin", $E52, $B
    .addr .loword(ScriptedObj_Data_b+3694)
    .incbin "assets/setup/actions_b.bin", $E5F, $4
    .addr .loword(ScriptedObj_Data_b+3694)
    .incbin "assets/setup/actions_b.bin", $E65, $4
    .addr .loword(ScriptedObj_Data_b+3694)
    .incbin "assets/setup/actions_b.bin", $E6B, $B
    .addr .loword(ScriptedObj_Data_b+3719)
    .incbin "assets/setup/actions_b.bin", $E78, $4
    .addr .loword(ScriptedObj_Data_b+3719)
    .incbin "assets/setup/actions_b.bin", $E7E, $4
    .addr .loword(ScriptedObj_Data_b+3719)
    .incbin "assets/setup/actions_b.bin", $E84, $16
    .addr .loword(Hexas_SetPaletteRow15)
    .incbin "assets/setup/actions_b.bin", $E9C, $C
    .addr .loword(SpringBeak_Init)
    .addr .loword(SpringBeak_ChooseIdleList)
    .addr .loword(SpringBeak_ChooseAttack)
    .incbin "assets/setup/actions_b.bin", $EAE, $2
    .addr .loword(ScriptedObj_Data_b+3774)
    .addr .loword(ScriptedObj_Data_b+3776)
    .addr .loword(ScriptedObj_Data_b+3884)
    .incbin "assets/setup/actions_b.bin", $EB6, $2
    .addr .loword(SpringBeak_OnDeath)
    .incbin "assets/setup/actions_b.bin", $EBA, $72
    .addr .loword(ScriptedObj_Data_b+3980)
    .addr .loword(ScriptedObj_Data_b+3991)
    .addr .loword(ScriptedObj_Data_b+4002)
    .addr .loword(ScriptedObj_Data_b+4013)
    .addr .loword(ScriptedObj_Data_b+4024)
    .addr .loword(ScriptedObj_Data_b+4030)
    .addr .loword(ScriptedObj_Data_b+4036)
    .addr .loword(ScriptedObj_Data_b+4042)
    .addr .loword(ScriptedObj_Data_b+4048)
    .addr .loword(ScriptedObj_Data_b+4054)
    .addr .loword(ScriptedObj_Data_b+4060)
    .addr .loword(ScriptedObj_Data_b+4086)
    .addr .loword(ScriptedObj_Data_b+4096)
    .addr .loword(ScriptedObj_Data_b+4113)
    .addr .loword(ScriptedObj_Data_b+4120)
    .addr .loword(ScriptedObj_Data_b+4128)
    .addr .loword(ScriptedObj_Data_b+4136)
    .addr .loword(ScriptedObj_Data_b+4144)
    .addr .loword(ScriptedObj_Data_b+4152)
    .addr .loword(ScriptedObj_Data_b+4160)
    .addr .loword(ScriptedObj_Data_b+4178)
    .addr .loword(ScriptedObj_Data_b+4178)
    .addr .loword(ScriptedObj_Data_b+4178)
    .addr .loword(ScriptedObj_Data_b+4178)
    .addr .loword(ScriptedObj_Data_b+4178)
    .addr .loword(ScriptedObj_Data_b+4178)
    .addr .loword(ScriptedObj_Data_b+4196)
    .addr .loword(ScriptedObj_Data_b+4208)
    .addr .loword(ScriptedObj_Data_b+4222)
    .addr .loword(ScriptedObj_Data_b+4257)
    .addr .loword(ScriptedObj_Data_b+4298)
    .addr .loword(ScriptedObj_Data_b+4336)
    .addr .loword(ScriptedObj_Data_b+4351)
    .addr .loword(ScriptedObj_Data_b+4389)
    .addr .loword(ScriptedObj_Data_b+4427)
    .addr .loword(ScriptedObj_Data_b+4435)
    .addr .loword(ScriptedObj_Data_b+4443)
    .addr .loword(ScriptedObj_Data_b+4443)
    .addr .loword(ScriptedObj_Data_b+4443)
    .addr .loword(ScriptedObj_Data_b+4443)
    .addr .loword(ScriptedObj_Data_b+4443)
    .addr .loword(ScriptedObj_Data_b+4443)
    .addr .loword(ScriptedObj_Data_b+4443)
    .addr .loword(ScriptedObj_Data_b+4443)
    .addr .loword(ScriptedObj_Data_b+4443)
    .addr .loword(ScriptedObj_Data_b+4443)
    .addr .loword(ScriptedObj_Data_b+4443)
    .addr .loword(ScriptedObj_Data_b+4443)
    .incbin "assets/setup/actions_b.bin", $F8C, $30
    .addr .loword(ScriptedObj_Data_b+4076)
    .incbin "assets/setup/actions_b.bin", $FBE, $4
    .addr .loword(ScriptedObj_Data_b+4076)
    .incbin "assets/setup/actions_b.bin", $FC4, $4
    .addr .loword(ScriptedObj_Data_b+4076)
    .incbin "assets/setup/actions_b.bin", $FCA, $4
    .addr .loword(ScriptedObj_Data_b+4063)
    .incbin "assets/setup/actions_b.bin", $FD0, $4
    .addr .loword(ScriptedObj_Data_b+4076)
    .incbin "assets/setup/actions_b.bin", $FD6, $4
    .addr .loword(ScriptedObj_Data_b+4076)
    .incbin "assets/setup/actions_b.bin", $FDC, $A
    .addr .loword(SpringBeak_RotateColors)
    .incbin "assets/setup/actions_b.bin", $FE8, $16
    .addr .loword(ScriptedObj_Data_b+4103)
    .incbin "assets/setup/actions_b.bin", $1000, $15
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1017, $7
    .addr .loword(ScriptedObj_Data_b+4165)
    .incbin "assets/setup/actions_b.bin", $1020, $6
    .addr .loword(ScriptedObj_Data_b+4165)
    .incbin "assets/setup/actions_b.bin", $1028, $6
    .addr .loword(ScriptedObj_Data_b+4165)
    .incbin "assets/setup/actions_b.bin", $1030, $6
    .addr .loword(ScriptedObj_Data_b+4165)
    .incbin "assets/setup/actions_b.bin", $1038, $6
    .addr .loword(ScriptedObj_Data_b+4165)
    .incbin "assets/setup/actions_b.bin", $1040, $9
    .addr .loword(SpringBeak_StartLeap)
    .incbin "assets/setup/actions_b.bin", $104B, $1
    .addr .loword(SpringBeak_Fly)
    .incbin "assets/setup/actions_b.bin", $104E, $1
    .addr .loword(SpringBeak_TestLanded)
    .incbin "assets/setup/actions_b.bin", $1051, $A
    .addr .loword(SpringBeak_StartLeap)
    .incbin "assets/setup/actions_b.bin", $105D, $1
    .addr .loword(SpringBeak_Fly)
    .incbin "assets/setup/actions_b.bin", $1060, $1
    .addr .loword(SpringBeak_TestLanded)
    .incbin "assets/setup/actions_b.bin", $1063, $A
    .addr .loword(SpringBeak_SnapToLeapPoint)
    .incbin "assets/setup/actions_b.bin", $106F, $2C
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $109D, $27
    .addr .loword(SpringBeak_Fly)
    .incbin "assets/setup/actions_b.bin", $10C6, $1
    .addr .loword(SpringBeak_TestLanded)
    .incbin "assets/setup/actions_b.bin", $10C9, $21
    .addr .loword(SpringBeak_Fly)
    .incbin "assets/setup/actions_b.bin", $10EC, $1
    .addr .loword(SpringBeak_TestLanded)
    .incbin "assets/setup/actions_b.bin", $10EF, $30
    .addr .loword(SpringBeak_Fly)
    .incbin "assets/setup/actions_b.bin", $1121, $1
    .addr .loword(SpringBeak_TestLanded)
    .incbin "assets/setup/actions_b.bin", $1124, $21
    .addr .loword(SpringBeak_Fly)
    .incbin "assets/setup/actions_b.bin", $1147, $1
    .addr .loword(SpringBeak_TestLanded)
    .incbin "assets/setup/actions_b.bin", $114A, $7
    .addr .loword(ScriptedObj_Data_b+4165)
    .incbin "assets/setup/actions_b.bin", $1153, $6
    .addr .loword(ScriptedObj_Data_b+4165)
    .incbin "assets/setup/actions_b.bin", $115B, $5
    .addr .loword(Vampire_Init)
    .addr .loword(Vampire_ChooseIdleList)
    .addr .loword(Vampire_ChooseAttack)
    .incbin "assets/setup/actions_b.bin", $1166, $2
    .addr .loword(ScriptedObj_Data_b+4470)
    .addr .loword(ScriptedObj_Data_b+4471)
    .addr .loword(ScriptedObj_Data_b+4523)
    .incbin "assets/setup/actions_b.bin", $116E, $2
    .addr .loword(Vampire_OnDeath)
    .incbin "assets/setup/actions_b.bin", $1172, $39
    .addr .loword(ScriptedObj_Data_b+4619)
    .addr .loword(ScriptedObj_Data_b+4638)
    .addr .loword(ScriptedObj_Data_b+4657)
    .addr .loword(ScriptedObj_Data_b+4690)
    .addr .loword(ScriptedObj_Data_b+4702)
    .addr .loword(ScriptedObj_Data_b+4751)
    .addr .loword(ScriptedObj_Data_b+4786)
    .addr .loword(ScriptedObj_Data_b+4796)
    .addr .loword(ScriptedObj_Data_b+4800)
    .addr .loword(ScriptedObj_Data_b+4808)
    .addr .loword(ScriptedObj_Data_b+4812)
    .addr .loword(ScriptedObj_Data_b+4831)
    .addr .loword(ScriptedObj_Data_b+4831)
    .addr .loword(ScriptedObj_Data_b+4831)
    .addr .loword(ScriptedObj_Data_b+4839)
    .addr .loword(ScriptedObj_Data_b+4847)
    .addr .loword(ScriptedObj_Data_b+4855)
    .addr .loword(ScriptedObj_Data_b+4863)
    .addr .loword(ScriptedObj_Data_b+4871)
    .addr .loword(ScriptedObj_Data_b+4885)
    .addr .loword(ScriptedObj_Data_b+4899)
    .addr .loword(ScriptedObj_Data_b+4906)
    .addr .loword(ScriptedObj_Data_b+4910)
    .addr .loword(ScriptedObj_Data_b+4914)
    .addr .loword(ScriptedObj_Data_b+4947)
    .addr .loword(ScriptedObj_Data_b+4957)
    .addr .loword(ScriptedObj_Data_b+4995)
    .addr .loword(ScriptedObj_Data_b+5007)
    .addr .loword(ScriptedObj_Data_b+5038)
    .addr .loword(ScriptedObj_Data_b+5047)
    .addr .loword(ScriptedObj_Data_b+5056)
    .addr .loword(ScriptedObj_Data_b+5070)
    .addr .loword(ScriptedObj_Data_b+5074)
    .addr .loword(ScriptedObj_Data_b+5084)
    .addr .loword(ScriptedObj_Data_b+5084)
    .addr .loword(ScriptedObj_Data_b+5084)
    .addr .loword(ScriptedObj_Data_b+5084)
    .addr .loword(ScriptedObj_Data_b+5084)
    .addr .loword(ScriptedObj_Data_b+5084)
    .addr .loword(ScriptedObj_Data_b+5084)
    .addr .loword(ScriptedObj_Data_b+5084)
    .addr .loword(ScriptedObj_Data_b+5084)
    .addr .loword(ScriptedObj_Data_b+5084)
    .addr .loword(ScriptedObj_Data_b+5084)
    .addr .loword(ScriptedObj_Data_b+5084)
    .addr .loword(ScriptedObj_Data_b+5084)
    .addr .loword(ScriptedObj_Data_b+5084)
    .addr .loword(ScriptedObj_Data_b+5084)
    .incbin "assets/setup/actions_b.bin", $120B, $11
    .addr .loword(ScriptedObj_Data_b+4673)
    .incbin "assets/setup/actions_b.bin", $121E, $11
    .addr .loword(ScriptedObj_Data_b+4673)
    .incbin "assets/setup/actions_b.bin", $1231, $1B
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $124E, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_b.bin", $1251, $38
    .addr .loword(Vampire_Rise)
    .incbin "assets/setup/actions_b.bin", $128B, $1
    .addr .loword(Vampire_TestRisen)
    .incbin "assets/setup/actions_b.bin", $128E, $21
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $12B1, $5
    .addr .loword(Vampire_AccelerateTowardTarget)
    .incbin "assets/setup/actions_b.bin", $12B8, $6
    .addr .loword(ScriptedObj_Data_b+4801)
    .incbin "assets/setup/actions_b.bin", $12C0, $13
    .addr .loword(Vampire_SpawnEffect)
    .incbin "assets/setup/actions_b.bin", $12D5, $1
    .addr .loword(Vampire_GrabTarget)
    .incbin "assets/setup/actions_b.bin", $12D8, $1
    .addr .loword(Vampire_GrabTarget)
    .incbin "assets/setup/actions_b.bin", $12DB, $4C
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1329, $24
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $134F, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_b.bin", $1352, $2
    .addr .loword(Vampire_ReleaseTarget)
    .incbin "assets/setup/actions_b.bin", $1356, $1
    .addr .loword(SetupObj_MarkHitOnTarget)
    .incbin "assets/setup/actions_b.bin", $1359, $24
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $137F, $A
    .addr .loword(Vampire_SteerTowardTarget)
    .incbin "assets/setup/actions_b.bin", $138B, $1D
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $13AA, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_b.bin", $13AD, $29
    .addr .loword(Vampire_SpawnShot)
    .incbin "assets/setup/actions_b.bin", $13D8, $9
    .addr .loword(DarkLich_Init)
    .addr .loword(DarkLich_ChooseIdleList)
    .addr .loword(DarkLich_ChooseAttack)
    .addr .loword(DarkLich_ChooseHitList)
    .addr .loword(ScriptedObj_Data_b+5111)
    .addr .loword(ScriptedObj_Data_b+5113)
    .addr .loword(ScriptedObj_Data_b+5189)
    .incbin "assets/setup/actions_b.bin", $13EF, $2
    .addr .loword(DarkLich_OnDeath)
    .incbin "assets/setup/actions_b.bin", $13F3, $52
    .addr .loword(ScriptedObj_Data_b+5285)
    .addr .loword(ScriptedObj_Data_b+5292)
    .addr .loword(ScriptedObj_Data_b+5300)
    .addr .loword(ScriptedObj_Data_b+5308)
    .addr .loword(ScriptedObj_Data_b+5331)
    .addr .loword(ScriptedObj_Data_b+5354)
    .addr .loword(ScriptedObj_Data_b+5378)
    .addr .loword(ScriptedObj_Data_b+5402)
    .addr .loword(ScriptedObj_Data_b+5409)
    .addr .loword(ScriptedObj_Data_b+5416)
    .addr .loword(ScriptedObj_Data_b+5423)
    .addr .loword(ScriptedObj_Data_b+5430)
    .addr .loword(ScriptedObj_Data_b+5437)
    .addr .loword(ScriptedObj_Data_b+5444)
    .addr .loword(ScriptedObj_Data_b+5451)
    .addr .loword(ScriptedObj_Data_b+5458)
    .addr .loword(ScriptedObj_Data_b+5472)
    .addr .loword(ScriptedObj_Data_b+5486)
    .addr .loword(ScriptedObj_Data_b+5500)
    .addr .loword(ScriptedObj_Data_b+5514)
    .addr .loword(ScriptedObj_Data_b+5528)
    .addr .loword(ScriptedObj_Data_b+5542)
    .addr .loword(ScriptedObj_Data_b+5556)
    .addr .loword(ScriptedObj_Data_b+5570)
    .addr .loword(ScriptedObj_Data_b+5584)
    .addr .loword(ScriptedObj_Data_b+5607)
    .addr .loword(ScriptedObj_Data_b+5630)
    .addr .loword(ScriptedObj_Data_b+5652)
    .addr .loword(ScriptedObj_Data_b+5675)
    .addr .loword(ScriptedObj_Data_b+5698)
    .addr .loword(ScriptedObj_Data_b+5720)
    .addr .loword(ScriptedObj_Data_b+5730)
    .addr .loword(ScriptedObj_Data_b+5756)
    .addr .loword(ScriptedObj_Data_b+5768)
    .addr .loword(ScriptedObj_Data_b+5775)
    .addr .loword(ScriptedObj_Data_b+5801)
    .addr .loword(ScriptedObj_Data_b+5813)
    .addr .loword(ScriptedObj_Data_b+5820)
    .addr .loword(ScriptedObj_Data_b+5827)
    .addr .loword(ScriptedObj_Data_b+5853)
    .addr .loword(ScriptedObj_Data_b+5879)
    .addr .loword(ScriptedObj_Data_b+5879)
    .addr .loword(ScriptedObj_Data_b+5879)
    .addr .loword(ScriptedObj_Data_b+5879)
    .addr .loword(ScriptedObj_Data_b+5879)
    .addr .loword(ScriptedObj_Data_b+5879)
    .addr .loword(ScriptedObj_Data_b+5879)
    .addr .loword(ScriptedObj_Data_b+5879)
    .incbin "assets/setup/actions_b.bin", $14A5, $2B
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $14D2, $15
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $14E9, $16
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $1501, $16
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $1519, $5
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1520, $BE
    .addr .loword(DarkLich_FadeRowsToZero)
    .incbin "assets/setup/actions_b.bin", $15E0, $1
    .addr .loword(DarkLich_BlendLayer2)
    .incbin "assets/setup/actions_b.bin", $15E3, $12
    .addr .loword(DarkLich_FadeRowsToGlow)
    .incbin "assets/setup/actions_b.bin", $15F7, $1
    .addr .loword(DarkLich_BlendLayer2)
    .incbin "assets/setup/actions_b.bin", $15FA, $14
    .addr .loword(DarkLich_RestoreLayers)
    .incbin "assets/setup/actions_b.bin", $1610, $12
    .addr .loword(DarkLich_FadeRowsToZero)
    .incbin "assets/setup/actions_b.bin", $1624, $1
    .addr .loword(DarkLich_BlendLayer2)
    .incbin "assets/setup/actions_b.bin", $1627, $12
    .addr .loword(DarkLich_FadeRowsToNormal)
    .incbin "assets/setup/actions_b.bin", $163B, $1
    .addr .loword(DarkLich_BlendLayer2)
    .incbin "assets/setup/actions_b.bin", $163E, $14
    .addr .loword(DarkLich_RestoreLayers)
    .incbin "assets/setup/actions_b.bin", $1654, $1F
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $1675, $2B
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $16A2, $1E
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $16C2, $12
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $16D6, $18
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_b.bin", $16F0, $C
    .addr .loword(MechRider_Init)
    .addr .loword(MechRider_ChooseIdleList)
    .addr .loword(MechRider_ChooseAttack)
    .incbin "assets/setup/actions_b.bin", $1702, $2
    .addr .loword(ScriptedObj_Data_b+5930)
    .addr .loword(ScriptedObj_Data_b+5914)
    .addr .loword(ScriptedObj_Data_b+5964)
    .incbin "assets/setup/actions_b.bin", $170A, $2
    .addr .loword(MechRider_OnDeath)
    .incbin "assets/setup/actions_b.bin", $170E, $2
    .addr .loword(ScriptedObj_Data_b+5906)
    .addr .loword(MechRider_DeathStart)
    .addr .loword(MechRider_DeathExplosions)
    .addr .loword(MechRider_DeathFade)
    .addr .loword(MechRider_DeathFade)
    .incbin "assets/setup/actions_b.bin", $171A, $32
    .addr .loword(ScriptedObj_Data_b+6060)
    .addr .loword(ScriptedObj_Data_b+6064)
    .addr .loword(ScriptedObj_Data_b+6072)
    .addr .loword(ScriptedObj_Data_b+6086)
    .addr .loword(ScriptedObj_Data_b+6110)
    .addr .loword(ScriptedObj_Data_b+6115)
    .addr .loword(ScriptedObj_Data_b+6120)
    .addr .loword(ScriptedObj_Data_b+6129)
    .addr .loword(ScriptedObj_Data_b+6148)
    .addr .loword(ScriptedObj_Data_b+6154)
    .addr .loword(ScriptedObj_Data_b+6164)
    .addr .loword(ScriptedObj_Data_b+6174)
    .addr .loword(ScriptedObj_Data_b+6193)
    .addr .loword(ScriptedObj_Data_b+6193)
    .addr .loword(ScriptedObj_Data_b+6200)
    .addr .loword(ScriptedObj_Data_b+6204)
    .addr .loword(ScriptedObj_Data_b+6212)
    .addr .loword(ScriptedObj_Data_b+6212)
    .addr .loword(ScriptedObj_Data_b+6219)
    .addr .loword(ScriptedObj_Data_b+6226)
    .addr .loword(ScriptedObj_Data_b+6240)
    .addr .loword(ScriptedObj_Data_b+6267)
    .addr .loword(ScriptedObj_Data_b+6281)
    .addr .loword(ScriptedObj_Data_b+6308)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .addr .loword(ScriptedObj_Data_b+6315)
    .incbin "assets/setup/actions_b.bin", $17AC, $2
    .addr .loword(ScriptedObj_Data_b+6065)
    .incbin "assets/setup/actions_b.bin", $17B0, $14
    .addr .loword(ScriptedObj_Data_b+6097)
    .incbin "assets/setup/actions_b.bin", $17C6, $12
    .addr .loword(MechRider_StepWithSlide)
    .incbin "assets/setup/actions_b.bin", $17DA, $15
    .addr .loword(ScriptedObj_Data_b+6135)
    .incbin "assets/setup/actions_b.bin", $17F1, $A
    .addr .loword(MechRider_StepWithSlide)
    .incbin "assets/setup/actions_b.bin", $17FD, $B
    .addr .loword(ScriptedObj_Data_b+6157)
    .incbin "assets/setup/actions_b.bin", $180A, $12
    .addr .loword(ScriptedObj_Data_b+6186)
    .incbin "assets/setup/actions_b.bin", $181E, $1C
    .addr .loword(ScriptedObj_Data_b+6205)
    .incbin "assets/setup/actions_b.bin", $183C, $5
    .addr .loword(MechRider_AlignWithTargetRow)
    .incbin "assets/setup/actions_b.bin", $1843, $5
    .addr .loword(MechRider_SpawnShot)
    .incbin "assets/setup/actions_b.bin", $184A, $14
    .addr .loword(ScriptedObj_Data_b+6251)
    .incbin "assets/setup/actions_b.bin", $1860, $F
    .addr .loword(MechRider_TestNearTargetX)
    .incbin "assets/setup/actions_b.bin", $1871, $4
    .addr .loword(MechRider_StepWithSlide)
    .incbin "assets/setup/actions_b.bin", $1877, $10
    .addr .loword(ScriptedObj_Data_b+6292)
    .incbin "assets/setup/actions_b.bin", $1889, $F
    .addr .loword(MechRider_StartBob)
    .incbin "assets/setup/actions_b.bin", $189A, $4
    .addr .loword(MechRider_Bob)
    .incbin "assets/setup/actions_b.bin", $18A0, $5
    .addr .loword(MechRider_SetShotPalette)
    .incbin "assets/setup/actions_b.bin", $18A7, $9
    .addr .loword(GreatViper_Init)
    .addr .loword(GreatViper_ChooseIdleList)
    .addr .loword(GreatViper_ChooseAttack)
    .addr .loword(GreatViper_ChooseHitList)
    .addr .loword(ScriptedObj_Data_b+6354)
    .addr .loword(ScriptedObj_Data_b+6356)
    .addr .loword(ScriptedObj_Data_b+6420)
    .incbin "assets/setup/actions_b.bin", $18BE, $6
    .addr .loword(ScriptedObj_Data_b+6342)
    .addr .loword(GreatViper_CheckDefeated)
    .addr .loword(GreatViper_DeathCyclePalettes)
    .addr .loword(GreatViper_StartBurst)
    .addr .loword(GreatViper_WaitBurstEnd)
    .addr .loword(GreatViper_KillAfterBurst)
    .addr .loword(GreatViper_TriggerDefeatEvent)
    .incbin "assets/setup/actions_b.bin", $18D2, $42
    .addr .loword(ScriptedObj_Data_b+6516)
    .addr .loword(ScriptedObj_Data_b+6548)
    .addr .loword(ScriptedObj_Data_b+6580)
    .addr .loword(ScriptedObj_Data_b+6612)
    .addr .loword(ScriptedObj_Data_b+6644)
    .addr .loword(ScriptedObj_Data_b+6651)
    .addr .loword(ScriptedObj_Data_b+6644)
    .addr .loword(ScriptedObj_Data_b+6658)
    .addr .loword(ScriptedObj_Data_b+6665)
    .addr .loword(ScriptedObj_Data_b+6679)
    .addr .loword(ScriptedObj_Data_b+6703)
    .addr .loword(ScriptedObj_Data_b+6727)
    .addr .loword(ScriptedObj_Data_b+6751)
    .addr .loword(ScriptedObj_Data_b+6775)
    .addr .loword(ScriptedObj_Data_b+6783)
    .addr .loword(ScriptedObj_Data_b+6791)
    .addr .loword(ScriptedObj_Data_b+6799)
    .addr .loword(ScriptedObj_Data_b+6807)
    .addr .loword(ScriptedObj_Data_b+6818)
    .addr .loword(ScriptedObj_Data_b+6829)
    .addr .loword(ScriptedObj_Data_b+6836)
    .addr .loword(ScriptedObj_Data_b+6871)
    .addr .loword(ScriptedObj_Data_b+6906)
    .addr .loword(ScriptedObj_Data_b+6941)
    .addr .loword(ScriptedObj_Data_b+6979)
    .addr .loword(ScriptedObj_Data_b+6989)
    .addr .loword(ScriptedObj_Data_b+6995)
    .addr .loword(ScriptedObj_Data_b+7001)
    .addr .loword(ScriptedObj_Data_b+7007)
    .addr .loword(ScriptedObj_Data_b+7013)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .addr .loword(ScriptedObj_Data_b+7020)
    .incbin "assets/setup/actions_b.bin", $1974, $17
    .addr .loword(GreatViper_MoveWeavingMirrored)
    .incbin "assets/setup/actions_b.bin", $198D, $1E
    .addr .loword(GreatViper_MoveWeaving)
    .incbin "assets/setup/actions_b.bin", $19AD, $1E
    .addr .loword(GreatViper_MoveWeavingMirrored)
    .incbin "assets/setup/actions_b.bin", $19CD, $1E
    .addr .loword(GreatViper_MoveWeaving)
    .incbin "assets/setup/actions_b.bin", $19ED, $C
    .addr .loword(ScriptedObj_Data_b+6669)
    .incbin "assets/setup/actions_b.bin", $19FB, $5
    .addr .loword(ScriptedObj_Data_b+6669)
    .incbin "assets/setup/actions_b.bin", $1A02, $5
    .addr .loword(ScriptedObj_Data_b+6669)
    .incbin "assets/setup/actions_b.bin", $1A09, $20
    .addr .loword(GreatViper_MoveWeavingMirrored)
    .incbin "assets/setup/actions_b.bin", $1A2B, $16
    .addr .loword(GreatViper_MoveWeaving)
    .incbin "assets/setup/actions_b.bin", $1A43, $16
    .addr .loword(GreatViper_MoveWeavingMirrored)
    .incbin "assets/setup/actions_b.bin", $1A5B, $16
    .addr .loword(GreatViper_MoveWeaving)
    .incbin "assets/setup/actions_b.bin", $1A73, $9
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1A7E, $6
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1A86, $6
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1A8E, $6
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1A96, $38
    .addr .loword(GreatViper_MoveWeavingMirrored)
    .incbin "assets/setup/actions_b.bin", $1AD0, $1
    .addr .loword(GreatViper_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $1AD3, $1E
    .addr .loword(GreatViper_MoveWeaving)
    .incbin "assets/setup/actions_b.bin", $1AF3, $1
    .addr .loword(GreatViper_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $1AF6, $1E
    .addr .loword(GreatViper_MoveWeavingMirrored)
    .incbin "assets/setup/actions_b.bin", $1B16, $1
    .addr .loword(GreatViper_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $1B19, $1E
    .addr .loword(GreatViper_MoveWeaving)
    .incbin "assets/setup/actions_b.bin", $1B39, $1
    .addr .loword(GreatViper_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $1B3C, $8
    .addr .loword(GreatViper_ReleaseTarget)
    .incbin "assets/setup/actions_b.bin", $1B46, $1
    .addr .loword(SetupObj_MarkHitOnTarget)
    .incbin "assets/setup/actions_b.bin", $1B49, $8
    .addr .loword(ScriptedObj_Data_b+6839)
    .incbin "assets/setup/actions_b.bin", $1B53, $4
    .addr .loword(ScriptedObj_Data_b+6874)
    .incbin "assets/setup/actions_b.bin", $1B59, $4
    .addr .loword(ScriptedObj_Data_b+6909)
    .incbin "assets/setup/actions_b.bin", $1B5F, $4
    .addr .loword(ScriptedObj_Data_b+6944)
    .incbin "assets/setup/actions_b.bin", $1B65, $8
