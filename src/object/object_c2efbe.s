; object/object_c2efbe.s
; C2:EFBE-C3:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2_2"

.export GreatViper_ReleaseTargetQuiet, WallFaceCaster_RightAttacks, WallFaceCaster_LeftAttacks
.export WallFaceOverlay_LeftEyeFrames, WallFaceOverlay_LeftAnims, WallFaceOverlay_RightEyeFrames
.export WallFaceOverlay_RightAnims, Dragon_Record, Setup_PaletteRowData

; Lets the swallowed character targetSlot go without a reaction: flinchTimer = 1, displayFlags bit 7
; cleared (the tail of GreatViper_ReleaseTarget). M = 8 inside, 16 on return.
GreatViper_ReleaseTargetQuiet:
    ldx z:$87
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
    .word $EF8C, $EFA6, $BE58

WallFaceOverlay_LeftAnims:
    .word $012C, $012B, $012A

WallFaceOverlay_RightEyeFrames:
    .word $EF8C, $EFA6, $BE58

WallFaceOverlay_RightAnims:
    .word $0132, $0131, $0130

; Scripted-object record 11 (13 words, docs/formats/action-scripts.md): the dragons. Its lists and action
; scripts follow (action table at C2:F056); left to the action-script codec.
Dragon_Record:
    .incbin "assets/setup/actions_c.bin", $0, $4
    .addr .loword(Dragon_Init)
    .addr .loword(Dragon_ChooseIdleList)
    .addr .loword(Dragon_ChooseAttack)
    .incbin "assets/setup/actions_c.bin", $A, $2
    .addr .loword(Dragon_Record+28)
    .addr .loword(Dragon_Record+30)
    .addr .loword(Dragon_Record+74)
    .incbin "assets/setup/actions_c.bin", $12, $2
    .addr .loword(Dragon_OnDeath)
    .incbin "assets/setup/actions_c.bin", $16, $34
    .addr .loword(Dragon_Record+170)
    .addr .loword(Dragon_Record+177)
    .addr .loword(Dragon_Record+188)
    .addr .loword(Dragon_Record+198)
    .addr .loword(Dragon_Record+208)
    .addr .loword(Dragon_Record+208)
    .addr .loword(Dragon_Record+218)
    .addr .loword(Dragon_Record+218)
    .addr .loword(Dragon_Record+228)
    .addr .loword(Dragon_Record+228)
    .addr .loword(Dragon_Record+238)
    .addr .loword(Dragon_Record+248)
    .addr .loword(Dragon_Record+258)
    .addr .loword(Dragon_Record+277)
    .addr .loword(Dragon_Record+283)
    .addr .loword(Dragon_Record+289)
    .addr .loword(Dragon_Record+302)
    .addr .loword(Dragon_Record+302)
    .addr .loword(Dragon_Record+302)
    .addr .loword(Dragon_Record+302)
    .addr .loword(Dragon_Record+302)
    .addr .loword(Dragon_Record+302)
    .addr .loword(Dragon_Record+327)
    .addr .loword(Dragon_Record+334)
    .addr .loword(Dragon_Record+344)
    .addr .loword(Dragon_Record+357)
    .addr .loword(Dragon_Record+370)
    .addr .loword(Dragon_Record+383)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .addr .loword(Dragon_Record+399)
    .incbin "assets/setup/actions_c.bin", $AA, $5
    .addr .loword(Dragon_Record+181)
    .incbin "assets/setup/actions_c.bin", $B1, $8
    .addr .loword(Dragon_Hover)
    .incbin "assets/setup/actions_c.bin", $BB, $8
    .addr .loword(Dragon_Hover)
    .incbin "assets/setup/actions_c.bin", $C5, $5
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_c.bin", $CC, $1
    .addr .loword(Dragon_Hover)
    .incbin "assets/setup/actions_c.bin", $CF, $9
    .addr .loword(Dragon_Record+265)
    .incbin "assets/setup/actions_c.bin", $DA, $8
    .addr .loword(Dragon_Record+265)
    .incbin "assets/setup/actions_c.bin", $E4, $8
    .addr .loword(Dragon_Record+265)
    .incbin "assets/setup/actions_c.bin", $EE, $8
    .addr .loword(Dragon_Record+265)
    .incbin "assets/setup/actions_c.bin", $F8, $8
    .addr .loword(Dragon_Record+265)
    .incbin "assets/setup/actions_c.bin", $102, $10
    .addr .loword(Dragon_Hover)
    .incbin "assets/setup/actions_c.bin", $114, $5
    .addr .loword(Dragon_Record+292)
    .incbin "assets/setup/actions_c.bin", $11B, $4
    .addr .loword(Dragon_Record+292)
    .incbin "assets/setup/actions_c.bin", $121, $7
    .addr .loword(Dragon_Hover)
    .incbin "assets/setup/actions_c.bin", $12A, $1A
    .addr .loword(Dragon_Hover)
    .incbin "assets/setup/actions_c.bin", $146, $5
    .addr .loword(Dragon_Hover)
    .incbin "assets/setup/actions_c.bin", $14D, $8
    .addr .loword(Dragon_MoveAccelerating)
    .incbin "assets/setup/actions_c.bin", $157, $8
    .addr .loword(Dragon_Hover)
    .incbin "assets/setup/actions_c.bin", $161, $8
    .addr .loword(Dragon_SetXSpeedToTarget)
    .incbin "assets/setup/actions_c.bin", $16B, $1
    .addr .loword(Dragon_HoverAndMove)
    .incbin "assets/setup/actions_c.bin", $16E, $1
    .addr .loword(Dragon_TestNearX)
    .incbin "assets/setup/actions_c.bin", $171, $5
    .addr .loword(Dragon_SetYSpeedToTarget)
    .incbin "assets/setup/actions_c.bin", $178, $1
    .addr .loword(Dragon_HoverAndMove)
    .incbin "assets/setup/actions_c.bin", $17B, $1
    .addr .loword(Dragon_TestNearY)
    .incbin "assets/setup/actions_c.bin", $17E, $5
    .addr .loword(Dragon_SetXSpeedToTarget)
    .incbin "assets/setup/actions_c.bin", $185, $1
    .addr .loword(Dragon_SetYSpeedToTarget)
    .incbin "assets/setup/actions_c.bin", $188, $1
    .addr .loword(Dragon_HoverAndMove)
    .incbin "assets/setup/actions_c.bin", $18B, $1
    .addr .loword(Dragon_TestNear)
    .incbin "assets/setup/actions_c.bin", $18E, $2

; Palette rows, 32 bytes each, addressed by the word table D0:BB24 (palette ids; reader C2:26C7 /
; C2:2720); 114 rows up to C2:FFDC. Graphics content: stays an .incbin.
Setup_PaletteRowData:
    .incbin "assets/setup/palettes.bin"

Unused_GreyRampColours:
    .incbin "assets/gfx/sprites/unused_colours_C2FFDC.bin"
