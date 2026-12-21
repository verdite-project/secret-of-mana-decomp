; bosses/records.s
; C2:D3F9-C2:F19C
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2_2"

.export ColorPulseTask_Update, KettleKin_Record, KettleKin_HitList, KettleKin_HitListHalfHp
.export KettleKin_IdleList01, KettleKin_IdleList02, KettleKin_IdleList03, KettleKin_IdleList04
.export KettleKin_IdleList05, KettleKin_IdleList06, KettleKin_IdleList07, KettleKin_IdleList08
.export KettleKin_AttackList01, KettleKin_AttackList02, KettleKin_AttackList03
.export KettleKin_AttackList04, KettleKin_AttackList05, KettleKin_AttackList06
.export KettleKin_AttackList07, KettleKin_AttackList08, KettleKin_AttackList09
.export KettleKin_AttackList10, KettleKin_AttackList11, KettleKin_AttackList12
.export KettleKin_AttackList13, KettleKin_AttackList14, Minotaur_Record, Minotaur_IdleList01
.export Minotaur_IdleList02, Minotaur_IdleList03, Minotaur_IdleList04, Minotaur_IdleList05
.export Minotaur_IdleList06, Minotaur_IdleList07, Minotaur_IdleList08, Minotaur_IdleList09
.export Minotaur_IdleList10, Minotaur_IdleList11, Minotaur_IdleList12, Minotaur_AttackList01
.export Minotaur_AttackList02, Minotaur_AttackList03, Minotaur_AttackList04, Minotaur_AttackList05
.export Minotaur_AttackList06, Minotaur_AttackList07, Minotaur_AttackList08, Minotaur_AttackList09
.export Minotaur_AttackList10, Minotaur_AttackList11, Minotaur_AttackList12, Minotaur_AttackList13
.export Minotaur_AttackList14, Minotaur_AttackList15, Minotaur_AttackList16, Minotaur_AttackList17
.export Minotaur_AttackList18, Minotaur_AttackList19, Minotaur_AttackList20, Minotaur_AttackList21
.export Minotaur_AttackList22, Minotaur_AttackList23, Minotaur_AttackList24, Minotaur_AttackList25
.export Minotaur_AttackList26, Minotaur_AttackList27, Aegagropilon_Record, Aegagropilon_IdleList01
.export Aegagropilon_IdleList02, Aegagropilon_AttackList01, Aegagropilon_AttackList02
.export Aegagropilon_AttackList03, Aegagropilon_AttackList04, Aegagropilon_WalkLists
.export Aegagropilon_WallAttackLists, Aegagropilon_FirstAttackListsMode1
.export Aegagropilon_HitListsByMode, SpikeyTiger_Record, SpikeyTiger_HitList, SpikeyTiger_IdleList01
.export SpikeyTiger_IdleList02, SpikeyTiger_IdleList03, SpikeyTiger_IdleList04
.export SpikeyTiger_AttackList01, SpikeyTiger_AttackList02, SpikeyTiger_AttackList03
.export SpikeyTiger_AttackList04, SpikeyTiger_AttackList05, SpikeyTiger_AttackList06
.export SpikeyTiger_AttackList07, SpikeyTiger_AttackList08, SpikeyTiger_AttackList09
.export SpikeyTiger_AttackList10, SpikeyTiger_AttackList11, SpikeyTiger_AttackList12
.export SpikeyTiger_AttackList13, SpikeyTiger_AttackList14, SpikeyTiger_AttackList15
.export BitingLizard_Record, BitingLizard_HitList, BitingLizard_HitListMode1
.export BitingLizard_HitListMode2, BitingLizard_IdleList01, BitingLizard_IdleList02
.export BitingLizard_IdleList03, BitingLizard_IdleList04, BitingLizard_IdleList05
.export BitingLizard_IdleList06, BitingLizard_IdleList07, BitingLizard_IdleList08
.export BitingLizard_IdleList09, BitingLizard_IdleList10, BitingLizard_IdleList11
.export BitingLizard_AttackList01, BitingLizard_AttackList02, BitingLizard_AttackList03
.export BitingLizard_AttackList04, BitingLizard_AttackList05, BitingLizard_AttackList06
.export BitingLizard_AttackList07, BitingLizard_AttackList08, BitingLizard_AttackList09
.export BitingLizard_AttackList10, BitingLizard_AttackList11, Gigas_Record, Gigas_IdleList01
.export Gigas_IdleList02, Gigas_IdleList03, Gigas_IdleList04, Gigas_AttackList01, Gigas_AttackList02
.export Gigas_AttackList03, Gigas_AttackList04, Gigas_AttackList05, Gigas_AttackList06
.export Gigas_AttackList07, Gigas_AttackList08, Gigas_AttackList09, Gigas_AttackList10
.export Gigas_AttackList11, Gigas_AttackList12, Gigas_AttackList13, Hexas_Record, Hexas_IdleList01
.export Hexas_IdleList02, Hexas_IdleList03, Hexas_IdleList04, Hexas_IdleList05, Hexas_AttackList01
.export Hexas_AttackList02, Hexas_AttackList03, Hexas_AttackList04, Hexas_AttackList05
.export Hexas_AttackList06, Hexas_AttackList07, Hexas_AttackList08, Hexas_AttackList09
.export Hexas_AttackList10, Hexas_AttackList11, Hexas_AttackList12, Hexas_AttackList13
.export Hexas_AttackList14, Hexas_AttackList15, Hexas_AttackList16, Hexas_AttackList17
.export Hexas_AttackList18, Hexas_AttackList19, SpringBeak_Record, SpringBeak_IdleList01
.export SpringBeak_IdleList02, SpringBeak_IdleList03, SpringBeak_IdleList04, SpringBeak_IdleList05
.export SpringBeak_IdleList06, SpringBeak_IdleList07, SpringBeak_IdleList08, SpringBeak_IdleList09
.export SpringBeak_IdleList10, SpringBeak_IdleList11, SpringBeak_IdleList12, SpringBeak_IdleList13
.export SpringBeak_IdleList14, SpringBeak_IdleList15, SpringBeak_AttackList01
.export SpringBeak_AttackList02, SpringBeak_AttackList03, SpringBeak_AttackList04
.export SpringBeak_AttackList05, SpringBeak_AttackList06, SpringBeak_AttackList07
.export SpringBeak_AttackList08, SpringBeak_AttackList09, SpringBeak_AttackList10
.export SpringBeak_AttackList11, SpringBeak_AttackList12, SpringBeak_AttackList13, Vampire_Record
.export Vampire_IdleList01, Vampire_IdleList02, Vampire_IdleList03, Vampire_IdleList04
.export Vampire_IdleList05, Vampire_IdleList06, Vampire_IdleList07, Vampire_AttackList01
.export Vampire_AttackList02, Vampire_AttackList03, Vampire_AttackList04, Vampire_AttackList05
.export Vampire_AttackList06, Vampire_AttackList07, Vampire_AttackList08, Vampire_AttackList09
.export Vampire_AttackList10, Vampire_AttackList11, Vampire_AttackList12, DarkLich_Record
.export DarkLich_HitList, DarkLich_HitListMode1, DarkLich_IdleList01, DarkLich_IdleList02
.export DarkLich_IdleList03, DarkLich_IdleList04, DarkLich_IdleList05, DarkLich_IdleList06
.export DarkLich_IdleList07, DarkLich_IdleList08, DarkLich_IdleList09, DarkLich_IdleList10
.export DarkLich_IdleList15, DarkLich_IdleList11, DarkLich_IdleList12, DarkLich_IdleList16
.export DarkLich_IdleList13, DarkLich_IdleList17, DarkLich_IdleList14, DarkLich_AttackList01
.export DarkLich_AttackList02, DarkLich_AttackList03, DarkLich_AttackList04, DarkLich_AttackList05
.export DarkLich_AttackList06, DarkLich_AttackList07, DarkLich_AttackList08, DarkLich_AttackList09
.export DarkLich_AttackList10, DarkLich_AttackList11, DarkLich_AttackList12, DarkLich_AttackList13
.export DarkLich_AttackList14, DarkLich_AttackList15, DarkLich_AttackList16, DarkLich_AttackList17
.export MechRider_Record, MechRider_IdleList01, MechRider_IdleList02, MechRider_IdleList03
.export MechRider_IdleList04, MechRider_AttackList01, MechRider_AttackList02, MechRider_StartList
.export MechRider_AttackList03, MechRider_AttackList04, MechRider_AttackList05
.export MechRider_AttackList06, MechRider_AttackList07, MechRider_AttackList08
.export MechRider_AttackList09, MechRider_AttackList10, MechRider_AttackList11, GreatViper_Record
.export GreatViper_HitList, GreatViper_HitListDir1, GreatViper_HitListDir3, GreatViper_HitListDir2
.export GreatViper_IdleList01, GreatViper_IdleList02, GreatViper_IdleList03, GreatViper_IdleList04
.export GreatViper_IdleList05, GreatViper_IdleList06, GreatViper_IdleList07, GreatViper_IdleList08
.export GreatViper_AttackList01, GreatViper_AttackList02, GreatViper_AttackList03
.export GreatViper_AttackList04, GreatViper_AttackList05, GreatViper_AttackList06
.export GreatViper_AttackList07, GreatViper_AttackList08, GreatViper_AttackList09
.export GreatViper_AttackList10, GreatViper_AttackList11, GreatViper_AttackList12
.export GreatViper_AttackList13, GreatViper_AttackList14, GreatViper_AttackList15
.export GreatViper_AttackList16, GreatViper_ReleaseTargetQuiet, WallFaceCaster_RightAttacks
.export WallFaceCaster_LeftAttacks, WallFaceOverlay_LeftEyeFrames, WallFaceOverlay_LeftAnims
.export WallFaceOverlay_RightEyeFrames, WallFaceOverlay_RightAnims, Dragon_Record, Dragon_IdleList01
.export Dragon_IdleList02, Dragon_TurnList, Dragon_IdleList03, Dragon_IdleList04, Dragon_IdleList05
.export Dragon_IdleList06, Dragon_AttackList01, Dragon_AttackList02, Dragon_AttackList03
.export Dragon_AttackList04, Dragon_AttackList05, Dragon_AttackList06, Dragon_AttackList07
.export Dragon_AttackList08, Dragon_AttackList09, Dragon_AttackList10, Dragon_AttackList11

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

KettleKin_Record:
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

KettleKin_HitListHalfHp:
    .incbin "assets/setup/actions_b.bin", $1E, $2

Unused_KettleKin_List01:
    .incbin "assets/setup/actions_b.bin", $20, $2

Unused_KettleKin_List02:
    .incbin "assets/setup/actions_b.bin", $22, $2

Unused_KettleKin_List03:
    .incbin "assets/setup/actions_b.bin", $24, $2

Unused_KettleKin_List04:
    .incbin "assets/setup/actions_b.bin", $26, $2

KettleKin_IdleList01:
    .incbin "assets/setup/actions_b.bin", $28, $2

KettleKin_IdleList02:
    .incbin "assets/setup/actions_b.bin", $2A, $2

KettleKin_IdleList03:
    .incbin "assets/setup/actions_b.bin", $2C, $2

KettleKin_IdleList04:
    .incbin "assets/setup/actions_b.bin", $2E, $2

Unused_KettleKin_List05:
    .incbin "assets/setup/actions_b.bin", $30, $2

Unused_KettleKin_List06:
    .incbin "assets/setup/actions_b.bin", $32, $2

Unused_KettleKin_List07:
    .incbin "assets/setup/actions_b.bin", $34, $2

Unused_KettleKin_List08:
    .incbin "assets/setup/actions_b.bin", $36, $2

KettleKin_IdleList05:
    .incbin "assets/setup/actions_b.bin", $38, $2

KettleKin_IdleList06:
    .incbin "assets/setup/actions_b.bin", $3A, $2

KettleKin_IdleList07:
    .incbin "assets/setup/actions_b.bin", $3C, $2

KettleKin_IdleList08:
    .incbin "assets/setup/actions_b.bin", $3E, $2

Unused_KettleKin_List09:
    .incbin "assets/setup/actions_b.bin", $40, $2

Unused_KettleKin_List10:
    .incbin "assets/setup/actions_b.bin", $42, $2

Unused_KettleKin_List11:
    .incbin "assets/setup/actions_b.bin", $44, $2

Unused_KettleKin_List12:
    .incbin "assets/setup/actions_b.bin", $46, $2

Unused_KettleKin_List13:
    .incbin "assets/setup/actions_b.bin", $48, $2

Unused_KettleKin_List14:
    .incbin "assets/setup/actions_b.bin", $4A, $2

Unused_KettleKin_List15:
    .incbin "assets/setup/actions_b.bin", $4C, $2

Unused_KettleKin_List16:
    .incbin "assets/setup/actions_b.bin", $4E, $2

KettleKin_AttackList01:
    .incbin "assets/setup/actions_b.bin", $50, $2

KettleKin_AttackList02:
    .incbin "assets/setup/actions_b.bin", $52, $2

KettleKin_AttackList03:
    .incbin "assets/setup/actions_b.bin", $54, $2

KettleKin_AttackList04:
    .incbin "assets/setup/actions_b.bin", $56, $2

Unused_KettleKin_List17:
    .incbin "assets/setup/actions_b.bin", $58, $2

Unused_KettleKin_List18:
    .incbin "assets/setup/actions_b.bin", $5A, $2

Unused_KettleKin_List19:
    .incbin "assets/setup/actions_b.bin", $5C, $2

Unused_KettleKin_List20:
    .incbin "assets/setup/actions_b.bin", $5E, $2

KettleKin_AttackList05:
    .incbin "assets/setup/actions_b.bin", $60, $2

KettleKin_AttackList06:
    .incbin "assets/setup/actions_b.bin", $62, $2

KettleKin_AttackList07:
    .incbin "assets/setup/actions_b.bin", $64, $2

Unused_KettleKin_List21:
    .incbin "assets/setup/actions_b.bin", $66, $2

KettleKin_AttackList08:
    .incbin "assets/setup/actions_b.bin", $68, $2

KettleKin_AttackList09:
    .incbin "assets/setup/actions_b.bin", $6A, $2

KettleKin_AttackList10:
    .incbin "assets/setup/actions_b.bin", $6C, $2

KettleKin_AttackList11:
    .incbin "assets/setup/actions_b.bin", $6E, $2

Unused_KettleKin_List22:
    .incbin "assets/setup/actions_b.bin", $70, $2

Unused_KettleKin_List23:
    .incbin "assets/setup/actions_b.bin", $72, $2

Unused_KettleKin_List24:
    .incbin "assets/setup/actions_b.bin", $74, $2

Unused_KettleKin_List25:
    .incbin "assets/setup/actions_b.bin", $76, $2

KettleKin_AttackList12:
    .incbin "assets/setup/actions_b.bin", $78, $2

KettleKin_AttackList13:
    .incbin "assets/setup/actions_b.bin", $7A, $2

KettleKin_AttackList14:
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

Minotaur_IdleList01:
    .incbin "assets/setup/actions_b.bin", $223, $2

Minotaur_IdleList02:
    .incbin "assets/setup/actions_b.bin", $225, $2

Minotaur_IdleList03:
    .incbin "assets/setup/actions_b.bin", $227, $2

Minotaur_IdleList04:
    .incbin "assets/setup/actions_b.bin", $229, $2

Minotaur_IdleList05:
    .incbin "assets/setup/actions_b.bin", $22B, $2

Minotaur_IdleList06:
    .incbin "assets/setup/actions_b.bin", $22D, $2

Minotaur_IdleList07:
    .incbin "assets/setup/actions_b.bin", $22F, $2

Minotaur_IdleList08:
    .incbin "assets/setup/actions_b.bin", $231, $2

Minotaur_IdleList09:
    .incbin "assets/setup/actions_b.bin", $233, $2

Minotaur_IdleList10:
    .incbin "assets/setup/actions_b.bin", $235, $2

Minotaur_IdleList11:
    .incbin "assets/setup/actions_b.bin", $237, $2

Minotaur_IdleList12:
    .incbin "assets/setup/actions_b.bin", $239, $2

Minotaur_AttackList01:
    .incbin "assets/setup/actions_b.bin", $23B, $2

Minotaur_AttackList02:
    .incbin "assets/setup/actions_b.bin", $23D, $2

Minotaur_StartList:
    .incbin "assets/setup/actions_b.bin", $23F, $3

Minotaur_AttackList03:
    .incbin "assets/setup/actions_b.bin", $242, $2

Minotaur_AttackList04:
    .incbin "assets/setup/actions_b.bin", $244, $2

Minotaur_AttackList05:
    .incbin "assets/setup/actions_b.bin", $246, $2

Minotaur_AttackList06:
    .incbin "assets/setup/actions_b.bin", $248, $2

Minotaur_AttackList07:
    .incbin "assets/setup/actions_b.bin", $24A, $2

Minotaur_AttackList08:
    .incbin "assets/setup/actions_b.bin", $24C, $2

Minotaur_AttackList09:
    .incbin "assets/setup/actions_b.bin", $24E, $2

Minotaur_AttackList10:
    .incbin "assets/setup/actions_b.bin", $250, $2

Minotaur_AttackList11:
    .incbin "assets/setup/actions_b.bin", $252, $2

Minotaur_AttackList12:
    .incbin "assets/setup/actions_b.bin", $254, $2

Minotaur_AttackList13:
    .incbin "assets/setup/actions_b.bin", $256, $2

Minotaur_AttackList14:
    .incbin "assets/setup/actions_b.bin", $258, $2

Minotaur_AttackList15:
    .incbin "assets/setup/actions_b.bin", $25A, $2

Minotaur_AttackList16:
    .incbin "assets/setup/actions_b.bin", $25C, $2

Minotaur_AttackList17:
    .incbin "assets/setup/actions_b.bin", $25E, $2

Minotaur_AttackList18:
    .incbin "assets/setup/actions_b.bin", $260, $2

Minotaur_AttackList19:
    .incbin "assets/setup/actions_b.bin", $262, $2

Minotaur_AttackList20:
    .incbin "assets/setup/actions_b.bin", $264, $2

Minotaur_AttackList21:
    .incbin "assets/setup/actions_b.bin", $266, $3

Minotaur_AttackList22:
    .incbin "assets/setup/actions_b.bin", $269, $3

Minotaur_AttackList23:
    .incbin "assets/setup/actions_b.bin", $26C, $3

Minotaur_AttackList24:
    .incbin "assets/setup/actions_b.bin", $26F, $3

Minotaur_AttackList25:
    .incbin "assets/setup/actions_b.bin", $272, $2

Minotaur_AttackList26:
    .incbin "assets/setup/actions_b.bin", $274, $3

Minotaur_AttackList27:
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
    .addr .loword(Minotaur_ActionTail1C)

Minotaur_Action1D:
    .incbin "assets/setup/actions_b.bin", $3B3, $4
    .addr .loword(Minotaur_ActionTail1C)

Minotaur_Action1E:
    .incbin "assets/setup/actions_b.bin", $3B9, $5
    .addr .loword(Minotaur_ActionTail1C)

Minotaur_Action1F:
    .incbin "assets/setup/actions_b.bin", $3C0, $4

Minotaur_ActionTail1C:
    .incbin "assets/setup/actions_b.bin", $3C4, $7
    .addr .loword(SetupObj_TestEntityOffsetHigh)
    .incbin "assets/setup/actions_b.bin", $3CD, $1

Minotaur_Action20:
    .incbin "assets/setup/actions_b.bin", $3CE, $4

Minotaur_Action21:
    .incbin "assets/setup/actions_b.bin", $3D2, $E
    .addr .loword(Minotaur_ActionTail21)

Minotaur_Action22:
    .incbin "assets/setup/actions_b.bin", $3E2, $4

Minotaur_Action23:
    .incbin "assets/setup/actions_b.bin", $3E6, $E
    .addr .loword(Minotaur_ActionTail21)

Minotaur_Action24:
    .incbin "assets/setup/actions_b.bin", $3F6, $5

Minotaur_Action25:
    .incbin "assets/setup/actions_b.bin", $3FB, $E
    .addr .loword(Minotaur_ActionTail21)

Minotaur_Action26:
    .incbin "assets/setup/actions_b.bin", $40B, $5

Minotaur_Action27:
    .incbin "assets/setup/actions_b.bin", $410, $D

Minotaur_ActionTail21:
    .incbin "assets/setup/actions_b.bin", $41D, $9
    .addr .loword(Minotaur_StepWithSlideZero)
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
    .addr .loword(Minotaur_FadeToNormalPalettes)
    .incbin "assets/setup/actions_b.bin", $470, $1

Minotaur_Action34:
    .incbin "assets/setup/actions_b.bin", $471, $4
    .addr .loword(Minotaur_EndWhenNearOrTimeout)
    .incbin "assets/setup/actions_b.bin", $477, $1

Minotaur_Action35:
    .incbin "assets/setup/actions_b.bin", $478, $1
    .addr .loword(Minotaur_FadeToGlowPalettes)
    .incbin "assets/setup/actions_b.bin", $47B, $1
    .addr .loword(Minotaur_EndAfterGlow)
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

Aegagropilon_WalkList01:
    .incbin "assets/setup/actions_b.bin", $4A5, $2

Aegagropilon_WalkList02:
    .incbin "assets/setup/actions_b.bin", $4A7, $2

Aegagropilon_WalkList03:
    .incbin "assets/setup/actions_b.bin", $4A9, $2

Aegagropilon_WalkList04:
    .incbin "assets/setup/actions_b.bin", $4AB, $2

Aegagropilon_WalkList05:
    .incbin "assets/setup/actions_b.bin", $4AD, $2

Aegagropilon_IdleList01:
    .incbin "assets/setup/actions_b.bin", $4AF, $2

Aegagropilon_IdleList02:
    .incbin "assets/setup/actions_b.bin", $4B1, $2

Aegagropilon_WalkList06:
    .incbin "assets/setup/actions_b.bin", $4B3, $2

Aegagropilon_AttackList01:
    .incbin "assets/setup/actions_b.bin", $4B5, $2

Aegagropilon_AttackList02:
    .incbin "assets/setup/actions_b.bin", $4B7, $5

Aegagropilon_WalkList07:
    .incbin "assets/setup/actions_b.bin", $4BC, $2

Aegagropilon_WalkList08:
    .incbin "assets/setup/actions_b.bin", $4BE, $2

Aegagropilon_AttackList03:
    .incbin "assets/setup/actions_b.bin", $4C0, $5

Aegagropilon_AttackList04:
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
    .addr .loword(Aegagropilon_ActionTail05)

Aegagropilon_Action06:
    .incbin "assets/setup/actions_b.bin", $53D, $4
    .addr .loword(Aegagropilon_ActionTail05)

Aegagropilon_Action07:
    .incbin "assets/setup/actions_b.bin", $543, $3

Aegagropilon_ActionTail05:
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
    .addr .loword(Aegagropilon_WalkList05)
    .addr .loword(Aegagropilon_WalkList02)
    .addr .loword(Aegagropilon_WalkList04)
    .addr .loword(Aegagropilon_WalkList03)

Aegagropilon_WallAttackLists:
    .addr .loword(Aegagropilon_IdleList02)
    .addr .loword(Aegagropilon_WalkList06)

Aegagropilon_FirstAttackListsMode1:
    .addr .loword(Aegagropilon_WalkList07)
    .addr .loword(Aegagropilon_WalkList08)
    .addr .loword(Aegagropilon_AttackList03)
    .addr .loword(Aegagropilon_AttackList03)

Aegagropilon_HitListsByMode:
    .addr .loword(Aegagropilon_HitList)
    .addr .loword(Aegagropilon_WalkList01)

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

SpikeyTiger_HitList:
    .incbin "assets/setup/actions_b.bin", $6B7, $2

SpikeyTiger_IdleList01:
    .incbin "assets/setup/actions_b.bin", $6B9, $2

SpikeyTiger_IdleList02:
    .incbin "assets/setup/actions_b.bin", $6BB, $2

SpikeyTiger_IdleList03:
    .incbin "assets/setup/actions_b.bin", $6BD, $2

SpikeyTiger_IdleList04:
    .incbin "assets/setup/actions_b.bin", $6BF, $2

SpikeyTiger_AttackList01:
    .incbin "assets/setup/actions_b.bin", $6C1, $2

SpikeyTiger_AttackList02:
    .incbin "assets/setup/actions_b.bin", $6C3, $2

SpikeyTiger_AttackList03:
    .incbin "assets/setup/actions_b.bin", $6C5, $3

SpikeyTiger_AttackList04:
    .incbin "assets/setup/actions_b.bin", $6C8, $3

SpikeyTiger_AttackList05:
    .incbin "assets/setup/actions_b.bin", $6CB, $6

SpikeyTiger_AttackList06:
    .incbin "assets/setup/actions_b.bin", $6D1, $4

SpikeyTiger_AttackList07:
    .incbin "assets/setup/actions_b.bin", $6D5, $3

SpikeyTiger_AttackList08:
    .incbin "assets/setup/actions_b.bin", $6D8, $5

SpikeyTiger_AttackList09:
    .incbin "assets/setup/actions_b.bin", $6DD, $5

SpikeyTiger_AttackList10:
    .incbin "assets/setup/actions_b.bin", $6E2, $5

SpikeyTiger_AttackList11:
    .incbin "assets/setup/actions_b.bin", $6E7, $3

SpikeyTiger_AttackList12:
    .incbin "assets/setup/actions_b.bin", $6EA, $3

SpikeyTiger_AttackList13:
    .incbin "assets/setup/actions_b.bin", $6ED, $5

SpikeyTiger_AttackList14:
    .incbin "assets/setup/actions_b.bin", $6F2, $5

SpikeyTiger_AttackList15:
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
    .addr .loword(SpikeyTiger_LandBelowHeight32)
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
    .addr .loword(BitingLizard_DeathWaitKill)
    .addr .loword(BitingLizard_DeathFlicker)
    .addr .loword(BitingLizard_DeathEnd)

BitingLizard_StartList:
    .incbin "assets/setup/actions_b.bin", $906, $3

BitingLizard_HitList:
    .incbin "assets/setup/actions_b.bin", $909, $2

BitingLizard_HitListMode1:
    .incbin "assets/setup/actions_b.bin", $90B, $2

BitingLizard_HitListMode2:
    .incbin "assets/setup/actions_b.bin", $90D, $2

BitingLizard_IdleList01:
    .incbin "assets/setup/actions_b.bin", $90F, $3

BitingLizard_IdleList02:
    .incbin "assets/setup/actions_b.bin", $912, $4

BitingLizard_IdleList03:
    .incbin "assets/setup/actions_b.bin", $916, $2

BitingLizard_IdleList04:
    .incbin "assets/setup/actions_b.bin", $918, $2

BitingLizard_IdleList05:
    .incbin "assets/setup/actions_b.bin", $91A, $2

BitingLizard_IdleList06:
    .incbin "assets/setup/actions_b.bin", $91C, $2

BitingLizard_IdleList07:
    .incbin "assets/setup/actions_b.bin", $91E, $2

BitingLizard_IdleList08:
    .incbin "assets/setup/actions_b.bin", $920, $2

BitingLizard_IdleList09:
    .incbin "assets/setup/actions_b.bin", $922, $2

BitingLizard_IdleList10:
    .incbin "assets/setup/actions_b.bin", $924, $2

BitingLizard_IdleList11:
    .incbin "assets/setup/actions_b.bin", $926, $3

BitingLizard_AttackList01:
    .incbin "assets/setup/actions_b.bin", $929, $2

BitingLizard_AttackList02:
    .incbin "assets/setup/actions_b.bin", $92B, $2

BitingLizard_AttackList03:
    .incbin "assets/setup/actions_b.bin", $92D, $2

BitingLizard_AttackList04:
    .incbin "assets/setup/actions_b.bin", $92F, $2

BitingLizard_AttackList05:
    .incbin "assets/setup/actions_b.bin", $931, $2

BitingLizard_AttackList06:
    .incbin "assets/setup/actions_b.bin", $933, $2

BitingLizard_AttackList07:
    .incbin "assets/setup/actions_b.bin", $935, $3

BitingLizard_AttackList08:
    .incbin "assets/setup/actions_b.bin", $938, $3

BitingLizard_AttackList09:
    .incbin "assets/setup/actions_b.bin", $93B, $3

BitingLizard_AttackList10:
    .incbin "assets/setup/actions_b.bin", $93E, $3

BitingLizard_AttackList11:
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
    .addr .loword(BitingLizard_SetRandomSpeed)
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
    .addr .loword(BitingLizard_SetRandomSpeed)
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
    .addr .loword(BitingLizard_ActionTail26)

BitingLizard_Action27:
    .incbin "assets/setup/actions_b.bin", $AE8, $11
    .addr .loword(BitingLizard_ActionTail26)

BitingLizard_Action28:
    .incbin "assets/setup/actions_b.bin", $AFB, $12
    .addr .loword(BitingLizard_ActionTail26)

BitingLizard_Action29:
    .incbin "assets/setup/actions_b.bin", $B0F, $11

BitingLizard_ActionTail26:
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

Gigas_IdleList01:
    .incbin "assets/setup/actions_b.bin", $B6B, $2

Gigas_IdleList02:
    .incbin "assets/setup/actions_b.bin", $B6D, $2

Gigas_IdleList03:
    .incbin "assets/setup/actions_b.bin", $B6F, $2

Gigas_IdleList04:
    .incbin "assets/setup/actions_b.bin", $B71, $6

Unused_Gigas_List01:
    .incbin "assets/setup/actions_b.bin", $B77, $2

Gigas_AttackList01:
    .incbin "assets/setup/actions_b.bin", $B79, $2

Gigas_AttackList02:
    .incbin "assets/setup/actions_b.bin", $B7B, $2

Gigas_AttackList03:
    .incbin "assets/setup/actions_b.bin", $B7D, $2

Gigas_AttackList04:
    .incbin "assets/setup/actions_b.bin", $B7F, $2

Gigas_AttackList05:
    .incbin "assets/setup/actions_b.bin", $B81, $2

Gigas_AttackList06:
    .incbin "assets/setup/actions_b.bin", $B83, $2

Gigas_AttackList07:
    .incbin "assets/setup/actions_b.bin", $B85, $3

Gigas_AttackList08:
    .incbin "assets/setup/actions_b.bin", $B88, $3

Gigas_AttackList09:
    .incbin "assets/setup/actions_b.bin", $B8B, $3

Gigas_AttackList10:
    .incbin "assets/setup/actions_b.bin", $B8E, $2

Gigas_AttackList11:
    .incbin "assets/setup/actions_b.bin", $B90, $2

Gigas_AttackList12:
    .incbin "assets/setup/actions_b.bin", $B92, $2

Gigas_AttackList13:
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
    .addr .loword(Gigas_ActionTail14)

Gigas_Action00:
    .incbin "assets/setup/actions_b.bin", $BFA, $1

Gigas_ActionTail14:
    .incbin "assets/setup/actions_b.bin", $BFB, $7

Gigas_Action01:
    .incbin "assets/setup/actions_b.bin", $C02, $2
    .addr .loword(Gigas_ActionTail01)

Gigas_Action02:
    .incbin "assets/setup/actions_b.bin", $C06, $1

Gigas_ActionTail01:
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
    .addr .loword(Gigas_ActionTail1A)

Gigas_Action1B:
    .incbin "assets/setup/actions_b.bin", $CB7, $4
    .addr .loword(Gigas_ActionTail1A)

Gigas_Action1C:
    .incbin "assets/setup/actions_b.bin", $CBD, $3

Gigas_ActionTail1A:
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

Hexas_IdleList01:
    .incbin "assets/setup/actions_b.bin", $CED, $2

Hexas_IdleList02:
    .incbin "assets/setup/actions_b.bin", $CEF, $2

Hexas_IdleList03:
    .incbin "assets/setup/actions_b.bin", $CF1, $2

Hexas_IdleList04:
    .incbin "assets/setup/actions_b.bin", $CF3, $2

Hexas_IdleList05:
    .incbin "assets/setup/actions_b.bin", $CF5, $2

Hexas_AttackList01:
    .incbin "assets/setup/actions_b.bin", $CF7, $2

Hexas_AttackList02:
    .incbin "assets/setup/actions_b.bin", $CF9, $2

Hexas_AttackList03:
    .incbin "assets/setup/actions_b.bin", $CFB, $2

Hexas_AttackList04:
    .incbin "assets/setup/actions_b.bin", $CFD, $2

Hexas_AttackList05:
    .incbin "assets/setup/actions_b.bin", $CFF, $2

Hexas_AttackList06:
    .incbin "assets/setup/actions_b.bin", $D01, $2

Hexas_AttackList07:
    .incbin "assets/setup/actions_b.bin", $D03, $2

Hexas_AttackList08:
    .incbin "assets/setup/actions_b.bin", $D05, $2

Hexas_AttackList09:
    .incbin "assets/setup/actions_b.bin", $D07, $2

Hexas_AttackList10:
    .incbin "assets/setup/actions_b.bin", $D09, $2

Hexas_AttackList11:
    .incbin "assets/setup/actions_b.bin", $D0B, $2

Hexas_AttackList12:
    .incbin "assets/setup/actions_b.bin", $D0D, $2

Hexas_AttackList13:
    .incbin "assets/setup/actions_b.bin", $D0F, $2

Hexas_AttackList14:
    .incbin "assets/setup/actions_b.bin", $D11, $2

Hexas_AttackList15:
    .incbin "assets/setup/actions_b.bin", $D13, $3

Hexas_AttackList16:
    .incbin "assets/setup/actions_b.bin", $D16, $3

Hexas_AttackList17:
    .incbin "assets/setup/actions_b.bin", $D19, $3

Hexas_AttackList18:
    .incbin "assets/setup/actions_b.bin", $D1C, $3

Hexas_AttackList19:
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
    .addr .loword(Hexas_ActionTail01)

Hexas_Action02:
    .incbin "assets/setup/actions_b.bin", $D99, $E
    .addr .loword(Hexas_ActionTail01)
    .incbin "assets/setup/actions_b.bin", $DA9, $3

Hexas_Action03:
    .incbin "assets/setup/actions_b.bin", $DAC, $F
    .addr .loword(Hexas_ActionTail01)

Hexas_Action04:
    .incbin "assets/setup/actions_b.bin", $DBD, $E

Hexas_ActionTail01:
    .incbin "assets/setup/actions_b.bin", $DCB, $4
    .addr .loword(Hexas_StepWithSlide)
    .incbin "assets/setup/actions_b.bin", $DD1, $4

Hexas_Action05:
    .incbin "assets/setup/actions_b.bin", $DD5, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $DDB, $1

Hexas_Action06:
    .incbin "assets/setup/actions_b.bin", $DDC, $B
    .addr .loword(Hexas_ActionTail06)

Hexas_Action07:
    .incbin "assets/setup/actions_b.bin", $DE9, $B
    .addr .loword(Hexas_ActionTail06)

Hexas_Action08:
    .incbin "assets/setup/actions_b.bin", $DF6, $B
    .addr .loword(Hexas_ActionTail06)

Hexas_Action09:
    .incbin "assets/setup/actions_b.bin", $E03, $B
    .addr .loword(Hexas_ActionTail06)

Hexas_Action0A:
    .incbin "assets/setup/actions_b.bin", $E10, $A

Hexas_ActionTail06:
    .incbin "assets/setup/actions_b.bin", $E1A, $1
    .addr .loword(Hexas_StartRowFade)
    .incbin "assets/setup/actions_b.bin", $E1D, $4

Hexas_Action0B:
    .incbin "assets/setup/actions_b.bin", $E21, $4
    .addr .loword(Hexas_ActionTail0B)

Hexas_Action0C:
    .incbin "assets/setup/actions_b.bin", $E27, $4
    .addr .loword(Hexas_ActionTail0B)

Hexas_Action0D:
    .incbin "assets/setup/actions_b.bin", $E2D, $4
    .addr .loword(Hexas_ActionTail0B)

Hexas_Action0E:
    .incbin "assets/setup/actions_b.bin", $E33, $4
    .addr .loword(Hexas_ActionTail0B)

Hexas_Action0F:
    .incbin "assets/setup/actions_b.bin", $E39, $3

Hexas_ActionTail0B:
    .incbin "assets/setup/actions_b.bin", $E3C, $4

Hexas_Action10:
    .incbin "assets/setup/actions_b.bin", $E40, $4
    .addr .loword(Hexas_ActionTail10)

Hexas_Action11:
    .incbin "assets/setup/actions_b.bin", $E46, $4
    .addr .loword(Hexas_ActionTail10)

Hexas_Action12:
    .incbin "assets/setup/actions_b.bin", $E4C, $4
    .addr .loword(Hexas_ActionTail10)

Hexas_Action13:
    .incbin "assets/setup/actions_b.bin", $E52, $3

Hexas_ActionTail10:
    .incbin "assets/setup/actions_b.bin", $E55, $4

Hexas_Action14:
    .incbin "assets/setup/actions_b.bin", $E59, $4
    .addr .loword(Hexas_ActionTail14)

Hexas_Action15:
    .incbin "assets/setup/actions_b.bin", $E5F, $4
    .addr .loword(Hexas_ActionTail14)

Hexas_Action16:
    .incbin "assets/setup/actions_b.bin", $E65, $4
    .addr .loword(Hexas_ActionTail14)

Hexas_Action17:
    .incbin "assets/setup/actions_b.bin", $E6B, $3

Hexas_ActionTail14:
    .incbin "assets/setup/actions_b.bin", $E6E, $4

Hexas_Action18:
    .incbin "assets/setup/actions_b.bin", $E72, $4
    .addr .loword(Hexas_ActionTail18)

Hexas_Action19:
    .incbin "assets/setup/actions_b.bin", $E78, $4
    .addr .loword(Hexas_ActionTail18)

Hexas_Action1A:
    .incbin "assets/setup/actions_b.bin", $E7E, $4
    .addr .loword(Hexas_ActionTail18)

Hexas_Action1B:
    .incbin "assets/setup/actions_b.bin", $E84, $3

Hexas_ActionTail18:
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

SpringBeak_IdleList01:
    .incbin "assets/setup/actions_b.bin", $EC2, $2

SpringBeak_IdleList02:
    .incbin "assets/setup/actions_b.bin", $EC4, $2

SpringBeak_IdleList03:
    .incbin "assets/setup/actions_b.bin", $EC6, $4

SpringBeak_IdleList04:
    .incbin "assets/setup/actions_b.bin", $ECA, $4

SpringBeak_IdleList05:
    .incbin "assets/setup/actions_b.bin", $ECE, $4

SpringBeak_IdleList06:
    .incbin "assets/setup/actions_b.bin", $ED2, $4

SpringBeak_IdleList07:
    .incbin "assets/setup/actions_b.bin", $ED6, $4

SpringBeak_IdleList08:
    .incbin "assets/setup/actions_b.bin", $EDA, $4

SpringBeak_IdleList09:
    .incbin "assets/setup/actions_b.bin", $EDE, $4

SpringBeak_IdleList10:
    .incbin "assets/setup/actions_b.bin", $EE2, $4

SpringBeak_IdleList11:
    .incbin "assets/setup/actions_b.bin", $EE6, $4

SpringBeak_IdleList12:
    .incbin "assets/setup/actions_b.bin", $EEA, $4

SpringBeak_IdleList13:
    .incbin "assets/setup/actions_b.bin", $EEE, $4

SpringBeak_IdleList14:
    .incbin "assets/setup/actions_b.bin", $EF2, $4

SpringBeak_IdleList15:
    .incbin "assets/setup/actions_b.bin", $EF6, $4

SpringBeak_AttackList01:
    .incbin "assets/setup/actions_b.bin", $EFA, $2

SpringBeak_AttackList02:
    .incbin "assets/setup/actions_b.bin", $EFC, $2

SpringBeak_AttackList03:
    .incbin "assets/setup/actions_b.bin", $EFE, $2

SpringBeak_AttackList04:
    .incbin "assets/setup/actions_b.bin", $F00, $2

SpringBeak_AttackList05:
    .incbin "assets/setup/actions_b.bin", $F02, $2

SpringBeak_AttackList06:
    .incbin "assets/setup/actions_b.bin", $F04, $2

SpringBeak_AttackList07:
    .incbin "assets/setup/actions_b.bin", $F06, $2

SpringBeak_AttackList08:
    .incbin "assets/setup/actions_b.bin", $F08, $2

SpringBeak_AttackList09:
    .incbin "assets/setup/actions_b.bin", $F0A, $2

SpringBeak_AttackList10:
    .incbin "assets/setup/actions_b.bin", $F0C, $8

SpringBeak_AttackList11:
    .incbin "assets/setup/actions_b.bin", $F14, $8

SpringBeak_AttackList12:
    .incbin "assets/setup/actions_b.bin", $F1C, $8

SpringBeak_AttackList13:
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
    .addr .loword(SpringBeak_ActionTail04)

SpringBeak_Action05:
    .incbin "assets/setup/actions_b.bin", $FBE, $4
    .addr .loword(SpringBeak_ActionTail04)

SpringBeak_Action06:
    .incbin "assets/setup/actions_b.bin", $FC4, $4
    .addr .loword(SpringBeak_ActionTail04)

SpringBeak_Action07:
    .incbin "assets/setup/actions_b.bin", $FCA, $4
    .addr .loword(SpringBeak_ActionTail07)

SpringBeak_Action08:
    .incbin "assets/setup/actions_b.bin", $FD0, $4
    .addr .loword(SpringBeak_ActionTail04)

SpringBeak_Action09:
    .incbin "assets/setup/actions_b.bin", $FD6, $4
    .addr .loword(SpringBeak_ActionTail04)

SpringBeak_Action0A:
    .incbin "assets/setup/actions_b.bin", $FDC, $3

SpringBeak_ActionTail07:
    .incbin "assets/setup/actions_b.bin", $FDF, $7
    .addr .loword(SpringBeak_RotateColors)
    .incbin "assets/setup/actions_b.bin", $FE8, $4

SpringBeak_ActionTail04:
    .incbin "assets/setup/actions_b.bin", $FEC, $A

SpringBeak_Action0B:
    .incbin "assets/setup/actions_b.bin", $FF6, $8
    .addr .loword(SpringBeak_ActionTail0B)

SpringBeak_Action0C:
    .incbin "assets/setup/actions_b.bin", $1000, $7

SpringBeak_ActionTail0B:
    .incbin "assets/setup/actions_b.bin", $1007, $A

SpringBeak_Action0D:
    .incbin "assets/setup/actions_b.bin", $1011, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_b.bin", $1017, $1

SpringBeak_Action0E:
    .incbin "assets/setup/actions_b.bin", $1018, $6
    .addr .loword(SpringBeak_ActionTail0E)

SpringBeak_Action0F:
    .incbin "assets/setup/actions_b.bin", $1020, $6
    .addr .loword(SpringBeak_ActionTail0E)

SpringBeak_Action10:
    .incbin "assets/setup/actions_b.bin", $1028, $6
    .addr .loword(SpringBeak_ActionTail0E)

SpringBeak_Action11:
    .incbin "assets/setup/actions_b.bin", $1030, $6
    .addr .loword(SpringBeak_ActionTail0E)

SpringBeak_Action12:
    .incbin "assets/setup/actions_b.bin", $1038, $6
    .addr .loword(SpringBeak_ActionTail0E)

SpringBeak_Action13:
    .incbin "assets/setup/actions_b.bin", $1040, $5

SpringBeak_ActionTail0E:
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
    .addr .loword(SpringBeak_ActionTail0E)

SpringBeak_Action23:
    .incbin "assets/setup/actions_b.bin", $1153, $6
    .addr .loword(SpringBeak_ActionTail0E)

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

Vampire_IdleList01:
    .incbin "assets/setup/actions_b.bin", $1179, $3

Vampire_IdleList02:
    .incbin "assets/setup/actions_b.bin", $117C, $3

Vampire_IdleList03:
    .incbin "assets/setup/actions_b.bin", $117F, $3

Vampire_IdleList04:
    .incbin "assets/setup/actions_b.bin", $1182, $3

Vampire_IdleList05:
    .incbin "assets/setup/actions_b.bin", $1185, $3

Vampire_IdleList06:
    .incbin "assets/setup/actions_b.bin", $1188, $3

Vampire_IdleList07:
    .incbin "assets/setup/actions_b.bin", $118B, $2

Vampire_AttackList01:
    .incbin "assets/setup/actions_b.bin", $118D, $2

Vampire_AttackList02:
    .incbin "assets/setup/actions_b.bin", $118F, $2

Vampire_AttackList03:
    .incbin "assets/setup/actions_b.bin", $1191, $2

Vampire_AttackList04:
    .incbin "assets/setup/actions_b.bin", $1193, $2

Vampire_AttackList05:
    .incbin "assets/setup/actions_b.bin", $1195, $2

Vampire_AttackList06:
    .incbin "assets/setup/actions_b.bin", $1197, $2

Vampire_AttackList07:
    .incbin "assets/setup/actions_b.bin", $1199, $2

Vampire_AttackList08:
    .incbin "assets/setup/actions_b.bin", $119B, $4

Vampire_AttackList09:
    .incbin "assets/setup/actions_b.bin", $119F, $5

Vampire_AttackList10:
    .incbin "assets/setup/actions_b.bin", $11A4, $2

Vampire_AttackList11:
    .incbin "assets/setup/actions_b.bin", $11A6, $2

Vampire_AttackList12:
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
    .addr .loword(Vampire_ActionTail00)

Vampire_Action01:
    .incbin "assets/setup/actions_b.bin", $121E, $11
    .addr .loword(Vampire_ActionTail00)

Vampire_Action02:
    .incbin "assets/setup/actions_b.bin", $1231, $10

Vampire_ActionTail00:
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
    .addr .loword(Vampire_ActionTail07)

Vampire_Action08:
    .incbin "assets/setup/actions_b.bin", $12C0, $1

Vampire_ActionTail07:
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

DarkLich_HitListMode1:
    .incbin "assets/setup/actions_b.bin", $13FB, $2

DarkLich_IdleList01:
    .incbin "assets/setup/actions_b.bin", $13FD, $2

DarkLich_IdleList02:
    .incbin "assets/setup/actions_b.bin", $13FF, $2

DarkLich_IdleList03:
    .incbin "assets/setup/actions_b.bin", $1401, $2

DarkLich_IdleList04:
    .incbin "assets/setup/actions_b.bin", $1403, $2

DarkLich_IdleList05:
    .incbin "assets/setup/actions_b.bin", $1405, $2

DarkLich_IdleList06:
    .incbin "assets/setup/actions_b.bin", $1407, $2

DarkLich_IdleList07:
    .incbin "assets/setup/actions_b.bin", $1409, $2

DarkLich_IdleList08:
    .incbin "assets/setup/actions_b.bin", $140B, $4

DarkLich_IdleList09:
    .incbin "assets/setup/actions_b.bin", $140F, $4

DarkLich_IdleList10:
    .incbin "assets/setup/actions_b.bin", $1413, $2

DarkLich_IdleList15:
    .incbin "assets/setup/actions_b.bin", $1415, $2

DarkLich_IdleList11:
    .incbin "assets/setup/actions_b.bin", $1417, $2

DarkLich_IdleList12:
    .incbin "assets/setup/actions_b.bin", $1419, $2

DarkLich_IdleList16:
    .incbin "assets/setup/actions_b.bin", $141B, $2

DarkLich_IdleList13:
    .incbin "assets/setup/actions_b.bin", $141D, $2

DarkLich_IdleList17:
    .incbin "assets/setup/actions_b.bin", $141F, $2

DarkLich_IdleList14:
    .incbin "assets/setup/actions_b.bin", $1421, $2

DarkLich_AttackList01:
    .incbin "assets/setup/actions_b.bin", $1423, $2

DarkLich_AttackList02:
    .incbin "assets/setup/actions_b.bin", $1425, $2

DarkLich_AttackList03:
    .incbin "assets/setup/actions_b.bin", $1427, $2

DarkLich_AttackList04:
    .incbin "assets/setup/actions_b.bin", $1429, $2

DarkLich_AttackList05:
    .incbin "assets/setup/actions_b.bin", $142B, $2

DarkLich_AttackList06:
    .incbin "assets/setup/actions_b.bin", $142D, $2

DarkLich_AttackList07:
    .incbin "assets/setup/actions_b.bin", $142F, $2

DarkLich_AttackList08:
    .incbin "assets/setup/actions_b.bin", $1431, $2

DarkLich_AttackList09:
    .incbin "assets/setup/actions_b.bin", $1433, $2

DarkLich_AttackList10:
    .incbin "assets/setup/actions_b.bin", $1435, $2

DarkLich_AttackList11:
    .incbin "assets/setup/actions_b.bin", $1437, $2

DarkLich_AttackList12:
    .incbin "assets/setup/actions_b.bin", $1439, $2

DarkLich_AttackList13:
    .incbin "assets/setup/actions_b.bin", $143B, $2

DarkLich_AttackList14:
    .incbin "assets/setup/actions_b.bin", $143D, $2

DarkLich_AttackList15:
    .incbin "assets/setup/actions_b.bin", $143F, $2

DarkLich_AttackList16:
    .incbin "assets/setup/actions_b.bin", $1441, $2

DarkLich_AttackList17:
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

MechRider_IdleList01:
    .incbin "assets/setup/actions_b.bin", $171C, $2

MechRider_IdleList02:
    .incbin "assets/setup/actions_b.bin", $171E, $2

MechRider_IdleList03:
    .incbin "assets/setup/actions_b.bin", $1720, $2

MechRider_IdleList04:
    .incbin "assets/setup/actions_b.bin", $1722, $2

MechRider_AttackList01:
    .incbin "assets/setup/actions_b.bin", $1724, $3

MechRider_AttackList02:
    .incbin "assets/setup/actions_b.bin", $1727, $3

MechRider_StartList:
    .incbin "assets/setup/actions_b.bin", $172A, $3

MechRider_AttackList03:
    .incbin "assets/setup/actions_b.bin", $172D, $3

MechRider_AttackList04:
    .incbin "assets/setup/actions_b.bin", $1730, $7

MechRider_AttackList05:
    .incbin "assets/setup/actions_b.bin", $1737, $7

MechRider_AttackList06:
    .incbin "assets/setup/actions_b.bin", $173E, $2

MechRider_AttackList07:
    .incbin "assets/setup/actions_b.bin", $1740, $2

MechRider_AttackList08:
    .incbin "assets/setup/actions_b.bin", $1742, $3

MechRider_AttackList09:
    .incbin "assets/setup/actions_b.bin", $1745, $3

MechRider_AttackList10:
    .incbin "assets/setup/actions_b.bin", $1748, $2

MechRider_AttackList11:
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
    .addr .loword(MechRider_ActionTail00)

MechRider_Action01:
    .incbin "assets/setup/actions_b.bin", $17B0, $1

MechRider_ActionTail00:
    .incbin "assets/setup/actions_b.bin", $17B1, $7

MechRider_Action02:
    .incbin "assets/setup/actions_b.bin", $17B8, $C
    .addr .loword(MechRider_ActionTail02)

MechRider_Action03:
    .incbin "assets/setup/actions_b.bin", $17C6, $B

MechRider_ActionTail02:
    .incbin "assets/setup/actions_b.bin", $17D1, $7
    .addr .loword(MechRider_StepWithSlide)
    .incbin "assets/setup/actions_b.bin", $17DA, $4

MechRider_Action04:
    .incbin "assets/setup/actions_b.bin", $17DE, $5

MechRider_Action05:
    .incbin "assets/setup/actions_b.bin", $17E3, $5

MechRider_Action06:
    .incbin "assets/setup/actions_b.bin", $17E8, $7
    .addr .loword(MechRider_ActionTail06)

MechRider_Action07:
    .incbin "assets/setup/actions_b.bin", $17F1, $6

MechRider_ActionTail06:
    .incbin "assets/setup/actions_b.bin", $17F7, $4
    .addr .loword(MechRider_StepWithSlide)
    .incbin "assets/setup/actions_b.bin", $17FD, $7

MechRider_Action08:
    .incbin "assets/setup/actions_b.bin", $1804, $4
    .addr .loword(MechRider_ActionTail08)

MechRider_Action09:
    .incbin "assets/setup/actions_b.bin", $180A, $3

MechRider_ActionTail08:
    .incbin "assets/setup/actions_b.bin", $180D, $7

MechRider_Action0A:
    .incbin "assets/setup/actions_b.bin", $1814, $8
    .addr .loword(MechRider_ActionTail0A)

MechRider_Action0B:
    .incbin "assets/setup/actions_b.bin", $181E, $C

MechRider_ActionTail0A:
    .incbin "assets/setup/actions_b.bin", $182A, $7

MechRider_Action0C:
    .incbin "assets/setup/actions_b.bin", $1831, $7

MechRider_Action0E:
    .incbin "assets/setup/actions_b.bin", $1838, $2
    .addr .loword(MechRider_ActionTail0E)

MechRider_Action0F:
    .incbin "assets/setup/actions_b.bin", $183C, $1

MechRider_ActionTail0E:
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
    .addr .loword(MechRider_ActionTail13)

MechRider_Action14:
    .incbin "assets/setup/actions_b.bin", $1860, $B

MechRider_ActionTail13:
    .incbin "assets/setup/actions_b.bin", $186B, $4
    .addr .loword(MechRider_TestNearTargetX)
    .incbin "assets/setup/actions_b.bin", $1871, $4
    .addr .loword(MechRider_StepWithSlide)
    .incbin "assets/setup/actions_b.bin", $1877, $4

MechRider_Action15:
    .incbin "assets/setup/actions_b.bin", $187B, $C
    .addr .loword(MechRider_ActionTail15)

MechRider_Action16:
    .incbin "assets/setup/actions_b.bin", $1889, $B

MechRider_ActionTail15:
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

GreatViper_HitListDir1:
    .incbin "assets/setup/actions_b.bin", $18D6, $2

GreatViper_HitListDir3:
    .incbin "assets/setup/actions_b.bin", $18D8, $2

GreatViper_HitListDir2:
    .incbin "assets/setup/actions_b.bin", $18DA, $2

GreatViper_IdleList01:
    .incbin "assets/setup/actions_b.bin", $18DC, $2

GreatViper_IdleList02:
    .incbin "assets/setup/actions_b.bin", $18DE, $2

GreatViper_IdleList03:
    .incbin "assets/setup/actions_b.bin", $18E0, $2

GreatViper_IdleList04:
    .incbin "assets/setup/actions_b.bin", $18E2, $2

GreatViper_IdleList05:
    .incbin "assets/setup/actions_b.bin", $18E4, $2

GreatViper_IdleList06:
    .incbin "assets/setup/actions_b.bin", $18E6, $2

GreatViper_IdleList07:
    .incbin "assets/setup/actions_b.bin", $18E8, $2

GreatViper_IdleList08:
    .incbin "assets/setup/actions_b.bin", $18EA, $2

GreatViper_AttackList01:
    .incbin "assets/setup/actions_b.bin", $18EC, $2

GreatViper_AttackList02:
    .incbin "assets/setup/actions_b.bin", $18EE, $2

GreatViper_AttackList03:
    .incbin "assets/setup/actions_b.bin", $18F0, $2

GreatViper_AttackList04:
    .incbin "assets/setup/actions_b.bin", $18F2, $2

GreatViper_AttackList05:
    .incbin "assets/setup/actions_b.bin", $18F4, $2

GreatViper_AttackList06:
    .incbin "assets/setup/actions_b.bin", $18F6, $2

GreatViper_AttackList07:
    .incbin "assets/setup/actions_b.bin", $18F8, $2

GreatViper_AttackList08:
    .incbin "assets/setup/actions_b.bin", $18FA, $3

GreatViper_AttackList09:
    .incbin "assets/setup/actions_b.bin", $18FD, $3

GreatViper_AttackList10:
    .incbin "assets/setup/actions_b.bin", $1900, $3

GreatViper_AttackList11:
    .incbin "assets/setup/actions_b.bin", $1903, $3

GreatViper_AttackList12:
    .incbin "assets/setup/actions_b.bin", $1906, $3

GreatViper_AttackList13:
    .incbin "assets/setup/actions_b.bin", $1909, $3

GreatViper_AttackList14:
    .incbin "assets/setup/actions_b.bin", $190C, $3

GreatViper_AttackList15:
    .incbin "assets/setup/actions_b.bin", $190F, $3

GreatViper_AttackList16:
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
    .addr .loword(GreatViper_ActionTail04)

GreatViper_Action05:
    .incbin "assets/setup/actions_b.bin", $19FB, $5
    .addr .loword(GreatViper_ActionTail04)

GreatViper_Action07:
    .incbin "assets/setup/actions_b.bin", $1A02, $5
    .addr .loword(GreatViper_ActionTail04)

GreatViper_Action08:
    .incbin "assets/setup/actions_b.bin", $1A09, $4

GreatViper_ActionTail04:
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

GreatViper_ActionTail19:
    .incbin "assets/setup/actions_b.bin", $1AB7, $17
    .addr .loword(GreatViper_MoveWeavingMirrored)
    .incbin "assets/setup/actions_b.bin", $1AD0, $1
    .addr .loword(GreatViper_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $1AD3, $4

GreatViper_Action15:
    .incbin "assets/setup/actions_b.bin", $1AD7, $3

GreatViper_ActionTail1A:
    .incbin "assets/setup/actions_b.bin", $1ADA, $17
    .addr .loword(GreatViper_MoveWeaving)
    .incbin "assets/setup/actions_b.bin", $1AF3, $1
    .addr .loword(GreatViper_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $1AF6, $4

GreatViper_Action16:
    .incbin "assets/setup/actions_b.bin", $1AFA, $3

GreatViper_ActionTail1B:
    .incbin "assets/setup/actions_b.bin", $1AFD, $17
    .addr .loword(GreatViper_MoveWeavingMirrored)
    .incbin "assets/setup/actions_b.bin", $1B16, $1
    .addr .loword(GreatViper_SwallowTarget)
    .incbin "assets/setup/actions_b.bin", $1B19, $4

GreatViper_Action17:
    .incbin "assets/setup/actions_b.bin", $1B1D, $3

GreatViper_ActionTail1C:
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
    .addr .loword(GreatViper_ActionTail19)

GreatViper_Action1A:
    .incbin "assets/setup/actions_b.bin", $1B53, $4
    .addr .loword(GreatViper_ActionTail1A)

GreatViper_Action1B:
    .incbin "assets/setup/actions_b.bin", $1B59, $4
    .addr .loword(GreatViper_ActionTail1B)

GreatViper_Action1C:
    .incbin "assets/setup/actions_b.bin", $1B5F, $4
    .addr .loword(GreatViper_ActionTail1C)

GreatViper_Action1D:
    .incbin "assets/setup/actions_b.bin", $1B65, $7

GreatViper_Action1E:
    .incbin "assets/setup/actions_b.bin", $1B6C, $1

; Lets the swallowed character targetSlot go without a reaction: flinchTimer = 1, displayFlags bit 7
; cleared (the tail of GreatViper_ReleaseTarget). M = 8 inside, 16 on return.
GreatViper_ReleaseTargetQuiet:
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sep #$20
    .a8
    lda #$01
    sta a:Actor::flinchTimer,y
    lda #$7F
    and a:Actor::displayFlags,y
    sta a:Actor::displayFlags,y
    rep #$20
    .a16
    rts

; Attack routines of WallFaceCaster_UpdateRight: 2 per spawnParam (Wall Face, Doom's Wall).
WallFaceCaster_RightAttacks:
    .addr .loword(WallFaceCaster_CastEnergyAbsorb)
    .addr .loword(WallFaceCaster_CastFreeze)
    .addr .loword(WallFaceCaster_CastThunderbolt)
    .addr .loword(WallFaceCaster_CastEnergyAbsorbDoom)

; Attack routines of WallFaceCaster_UpdateLeft: 4 per spawnParam; the 4th entry (0) is never used (attack 0-2).
WallFaceCaster_LeftAttacks:
    .addr .loword(WallFaceCaster_FireShot17)
    .addr .loword(WallFaceCaster_FireShot0A)
    .addr .loword(WallFaceCaster_CureWall)
    .addr .loword(Setup_RunMapObjectsFar) ; the word is 0, not a pointer (C2:0000 is Setup_RunMapObjectsFar)
    .addr .loword(WallFaceCaster_FireShot17)
    .addr .loword(WallFaceCaster_FireShot10)
    .addr .loword(WallFaceCaster_CureWall)
    .addr .loword(Setup_RunMapObjectsFar) ; 0 again

; Eye frame pointers (words) the left overlay looks for; WallFaceOverlay_LeftAnims holds the matching scripts.
WallFaceOverlay_LeftEyeFrames:
    .addr .loword(SetupFrames_C7+10903)
    .addr .loword(SetupFrames_C7+10929)
    .addr .loword(SetupFrames_CA)

WallFaceOverlay_LeftAnims:
    .word $012C, $012B, $012A

WallFaceOverlay_RightEyeFrames:
    .addr .loword(SetupFrames_C7+10903)
    .addr .loword(SetupFrames_C7+10929)
    .addr .loword(SetupFrames_CA)

WallFaceOverlay_RightAnims:
    .word $0132, $0131, $0130

; Scripted-object record 11 (13 words, docs/formats/action-scripts.md): the dragons. Its lists and action
; scripts follow (Dragon_ActionTable); left to the action-script codec.
Dragon_Record:
    .incbin "assets/setup/actions_c.bin", $0, $4
    .addr .loword(Dragon_Init)
    .addr .loword(Dragon_ChooseIdleList)
    .addr .loword(Dragon_ChooseAttack)
    .incbin "assets/setup/actions_c.bin", $A, $2
    .addr .loword(Dragon_StartList)
    .addr .loword(Dragon_HitList)
    .addr .loword(Dragon_ActionTable)
    .incbin "assets/setup/actions_c.bin", $12, $2
    .addr .loword(Dragon_OnDeath)
    .incbin "assets/setup/actions_c.bin", $16, $4

Unused_Dragon_List01:
    .incbin "assets/setup/actions_c.bin", $1A, $2

Dragon_StartList:
    .incbin "assets/setup/actions_c.bin", $1C, $2

Dragon_HitList:
    .incbin "assets/setup/actions_c.bin", $1E, $2

Dragon_IdleList01:
    .incbin "assets/setup/actions_c.bin", $20, $2

Dragon_IdleList02:
    .incbin "assets/setup/actions_c.bin", $22, $2

Dragon_TurnList:
    .incbin "assets/setup/actions_c.bin", $24, $2

Dragon_IdleList03:
    .incbin "assets/setup/actions_c.bin", $26, $2

Dragon_IdleList04:
    .incbin "assets/setup/actions_c.bin", $28, $2

Dragon_IdleList05:
    .incbin "assets/setup/actions_c.bin", $2A, $2

Dragon_IdleList06:
    .incbin "assets/setup/actions_c.bin", $2C, $2

Dragon_AttackList01:
    .incbin "assets/setup/actions_c.bin", $2E, $3

Dragon_AttackList02:
    .incbin "assets/setup/actions_c.bin", $31, $3

Dragon_AttackList03:
    .incbin "assets/setup/actions_c.bin", $34, $3

Dragon_AttackList04:
    .incbin "assets/setup/actions_c.bin", $37, $3

Dragon_AttackList05:
    .incbin "assets/setup/actions_c.bin", $3A, $3

Dragon_AttackList06:
    .incbin "assets/setup/actions_c.bin", $3D, $3

Dragon_AttackList07:
    .incbin "assets/setup/actions_c.bin", $40, $2

Dragon_AttackList08:
    .incbin "assets/setup/actions_c.bin", $42, $2

Dragon_AttackList09:
    .incbin "assets/setup/actions_c.bin", $44, $2

Dragon_AttackList10:
    .incbin "assets/setup/actions_c.bin", $46, $2

Dragon_AttackList11:
    .incbin "assets/setup/actions_c.bin", $48, $2

Dragon_ActionTable:
    .addr .loword(Dragon_Action00)
    .addr .loword(Dragon_Action01)
    .addr .loword(Dragon_Action02)
    .addr .loword(Dragon_Action03)
    .addr .loword(Dragon_Action04)
    .addr .loword(Dragon_Action04)
    .addr .loword(Dragon_Action06)
    .addr .loword(Dragon_Action06)
    .addr .loword(Dragon_Action08)
    .addr .loword(Dragon_Action08)
    .addr .loword(Dragon_Action0A)
    .addr .loword(Dragon_Action0B)
    .addr .loword(Dragon_Action0C)
    .addr .loword(Dragon_Action0D)
    .addr .loword(Dragon_Action0E)
    .addr .loword(Dragon_Action0F)
    .addr .loword(Dragon_Action10)
    .addr .loword(Dragon_Action10)
    .addr .loword(Dragon_Action10)
    .addr .loword(Dragon_Action10)
    .addr .loword(Dragon_Action10)
    .addr .loword(Dragon_Action10)
    .addr .loword(Dragon_Action16)
    .addr .loword(Dragon_Action17)
    .addr .loword(Dragon_Action18)
    .addr .loword(Dragon_Action19)
    .addr .loword(Dragon_Action1A)
    .addr .loword(Dragon_Action1B)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)
    .addr .loword(Dragon_Action1C)

Dragon_Action00:
    .incbin "assets/setup/actions_c.bin", $AA, $5
    .addr .loword(Dragon_ActionTail00)

Dragon_Action01:
    .incbin "assets/setup/actions_c.bin", $B1, $4

Dragon_ActionTail00:
    .incbin "assets/setup/actions_c.bin", $B5, $4
    .addr .loword(Dragon_Hover)
    .incbin "assets/setup/actions_c.bin", $BB, $1

Dragon_Action02:
    .incbin "assets/setup/actions_c.bin", $BC, $7
    .addr .loword(Dragon_Hover)
    .incbin "assets/setup/actions_c.bin", $C5, $1

Dragon_Action03:
    .incbin "assets/setup/actions_c.bin", $C6, $4
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_c.bin", $CC, $1
    .addr .loword(Dragon_Hover)
    .incbin "assets/setup/actions_c.bin", $CF, $1

Dragon_Action04:
    .incbin "assets/setup/actions_c.bin", $D0, $8
    .addr .loword(Dragon_ActionTail04)

Dragon_Action06:
    .incbin "assets/setup/actions_c.bin", $DA, $8
    .addr .loword(Dragon_ActionTail04)

Dragon_Action08:
    .incbin "assets/setup/actions_c.bin", $E4, $8
    .addr .loword(Dragon_ActionTail04)

Dragon_Action0A:
    .incbin "assets/setup/actions_c.bin", $EE, $8
    .addr .loword(Dragon_ActionTail04)

Dragon_Action0B:
    .incbin "assets/setup/actions_c.bin", $F8, $8
    .addr .loword(Dragon_ActionTail04)

Dragon_Action0C:
    .incbin "assets/setup/actions_c.bin", $102, $7

Dragon_ActionTail04:
    .incbin "assets/setup/actions_c.bin", $109, $9
    .addr .loword(Dragon_Hover)
    .incbin "assets/setup/actions_c.bin", $114, $1

Dragon_Action0D:
    .incbin "assets/setup/actions_c.bin", $115, $4
    .addr .loword(Dragon_ActionTail0D)

Dragon_Action0E:
    .incbin "assets/setup/actions_c.bin", $11B, $4
    .addr .loword(Dragon_ActionTail0D)

Dragon_Action0F:
    .incbin "assets/setup/actions_c.bin", $121, $3

Dragon_ActionTail0D:
    .incbin "assets/setup/actions_c.bin", $124, $4
    .addr .loword(Dragon_Hover)
    .incbin "assets/setup/actions_c.bin", $12A, $4

Dragon_Action10:
    .incbin "assets/setup/actions_c.bin", $12E, $16
    .addr .loword(Dragon_Hover)
    .incbin "assets/setup/actions_c.bin", $146, $1

Dragon_Action16:
    .incbin "assets/setup/actions_c.bin", $147, $4
    .addr .loword(Dragon_Hover)
    .incbin "assets/setup/actions_c.bin", $14D, $1

Dragon_Action17:
    .incbin "assets/setup/actions_c.bin", $14E, $7
    .addr .loword(Dragon_MoveAccelerating)
    .incbin "assets/setup/actions_c.bin", $157, $1

Dragon_Action18:
    .incbin "assets/setup/actions_c.bin", $158, $7
    .addr .loword(Dragon_Hover)
    .incbin "assets/setup/actions_c.bin", $161, $4

Dragon_Action19:
    .incbin "assets/setup/actions_c.bin", $165, $4
    .addr .loword(Dragon_SetXSpeedToTarget)
    .incbin "assets/setup/actions_c.bin", $16B, $1
    .addr .loword(Dragon_HoverAndMove)
    .incbin "assets/setup/actions_c.bin", $16E, $1
    .addr .loword(Dragon_TestNearX)
    .incbin "assets/setup/actions_c.bin", $171, $1

Dragon_Action1A:
    .incbin "assets/setup/actions_c.bin", $172, $4
    .addr .loword(Dragon_SetYSpeedToTarget)
    .incbin "assets/setup/actions_c.bin", $178, $1
    .addr .loword(Dragon_HoverAndMove)
    .incbin "assets/setup/actions_c.bin", $17B, $1
    .addr .loword(Dragon_TestNearY)
    .incbin "assets/setup/actions_c.bin", $17E, $1

Dragon_Action1B:
    .incbin "assets/setup/actions_c.bin", $17F, $4
    .addr .loword(Dragon_SetXSpeedToTarget)
    .incbin "assets/setup/actions_c.bin", $185, $1
    .addr .loword(Dragon_SetYSpeedToTarget)
    .incbin "assets/setup/actions_c.bin", $188, $1
    .addr .loword(Dragon_HoverAndMove)
    .incbin "assets/setup/actions_c.bin", $18B, $1
    .addr .loword(Dragon_TestNear)
    .incbin "assets/setup/actions_c.bin", $18E, $1

Dragon_Action1C:
    .incbin "assets/setup/actions_c.bin", $18F, $1
