; object/object_c2efbe.s
; C2:EFBE-C3:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2_2"

.export GreatViper_ReleaseTargetQuiet, WallFaceCaster_RightAttacks, WallFaceCaster_LeftAttacks
.export WallFaceOverlay_LeftEyeFrames, WallFaceOverlay_LeftAnims, WallFaceOverlay_RightEyeFrames
.export WallFaceOverlay_RightAnims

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
    .incbin "assets/setup/actions_c.bin"

; Palette rows, 32 bytes each, addressed by the word table D0:BB24 (palette ids; reader C2:26C7 /
; C2:2720); 114 rows up to C2:FFDC. Graphics content: stays an .incbin.
Setup_PaletteRowData:
    .incbin "assets/setup/palettes.bin"

data_C2FFDC:
    .incbin "assets/gfx/sprites/unused_colours_C2FFDC.bin"
