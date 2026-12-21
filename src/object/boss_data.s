; object/boss_data.s
; C2:EFBE-C3:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2_2"

.export GreatViper_ReleaseTargetQuiet, WallFaceCaster_RightAttacks, WallFaceCaster_LeftAttacks
.export WallFaceOverlay_LeftEyeFrames, WallFaceOverlay_LeftAnims, WallFaceOverlay_RightEyeFrames
.export WallFaceOverlay_RightAnims, Dragon_Record, Dragon_IdleList01, Dragon_IdleList02
.export Dragon_TurnList, Dragon_IdleList03, Dragon_IdleList04, Dragon_IdleList05, Dragon_IdleList06
.export Dragon_AttackList01, Dragon_AttackList02, Dragon_AttackList03, Dragon_AttackList04
.export Dragon_AttackList05, Dragon_AttackList06, Dragon_AttackList07, Dragon_AttackList08
.export Dragon_AttackList09, Dragon_AttackList10, Dragon_AttackList11, Setup_PaletteRowData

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
    .addr .loword(Setup_RunMapObjectsFar)
    .addr .loword(WallFaceCaster_FireShot17)
    .addr .loword(WallFaceCaster_FireShot10)
    .addr .loword(WallFaceCaster_CureWall)
    .addr .loword(Setup_RunMapObjectsFar)

; Eye frame pointers (words) the left overlay looks for; WallFaceOverlay_LeftAnims holds the matching scripts.
WallFaceOverlay_LeftEyeFrames:
    .addr .loword(SetupFrames_C7+10903)
    .addr .loword(SetupFrames_C7+10929)
    .addr .loword(BootData_Lz+2520)

WallFaceOverlay_LeftAnims:
    .word $012C, $012B, $012A

WallFaceOverlay_RightEyeFrames:
    .addr .loword(SetupFrames_C7+10903)
    .addr .loword(SetupFrames_C7+10929)
    .addr .loword(BootData_Lz+2520)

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

; Palette rows, 32 bytes each, addressed by the word table SetupGfx_PaletteAddrs (palette ids; readers
; Setup_LoadPaletteRow / Setup_CopyPaletteRow); 114 rows, up to Unused_GreyRampColours. Graphics content: stays an .incbin.
Setup_PaletteRowData:
    .incbin "assets/setup/palettes.bin"

Unused_GreyRampColours:
    .incbin "assets/gfx/sprites/unused_colours_C2FFDC.bin"
