; object/object_c27802.s
; C2:7802-C2:8817
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export sub_C27802, sub_C27831, sub_C2785D, sub_C27886, sub_C2789C, sub_C27938, sub_C27AF4
.export sub_C281B9, sub_C281C7, sub_C281D5, sub_C2820D, sub_C282A4, sub_C282AB, sub_C282B2
.export sub_C282B9, sub_C28455

sub_C27802:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    ldy a:bg1ScrollX,x
    lda a:ram_7E002B,y
    sta a:ram_7E002B,x
    lda a:ram_7E0032,y
    sta a:ram_7E0032,x
    .a16
    lda #$0140
    clc
    adc a:joypadHeld,x
    jsr SetupObj_SetAnimation
    lda #$0001
    sta a:ram_7E0000,x
    inc a:ram_7E0094,x
    lda #.loword(sub_C27938)
    sta a:tileAnimFlags,x
    clc
    rts

sub_C27831:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:ram_7E0094,y
    .a16
    cmp #$0007
    bcs @loc_C27855
    jsr sub_C278AA
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    cmp #$E600
    bne @loc_C27850
    jsr sub_C279B8
    bra @loc_C27853
@loc_C27850:
    jsr sub_C279E3
@loc_C27853:
    clc
    rts
@loc_C27855:
    lda #$0006
    sta a:ram_7E0094,x
    clc
    rts

sub_C2785D:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:ram_7E0094,y
    .a16
    cmp #$0007
    bcs @loc_C2787E
    jsr sub_C278DC
    ldx z:<setupCurObject
    lda a:joypadHeld,x
    bne @loc_C27879
    jsr sub_C279E3
    bra @loc_C2787C
@loc_C27879:
    jsr sub_C27A09
@loc_C2787C:
    clc
    rts
@loc_C2787E:
    lda #$0006
    sta a:ram_7E0094,x
    clc
    rts

sub_C27886:
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    .a16
    lda #$9811
    sta a:ram_7E0098,x
    lda #$015C
    jsr SetupObj_SetAnimation
    stz a:tileAnimVram,x
    clc
    rts

sub_C2789C:
    ldx z:<setupCurObject
    lda a:ram_7E009E,x
    bne @loc_C278A8
    stz a:ram_7E0000,x
    sec
    rts
@loc_C278A8:
    clc
    rts

sub_C278AA:
    ldy a:bg1ScrollX,x
    lda a:ram_7E002B,x
    sta z:<ram_7E0246
    lda a:ram_7E0032,x
    sta z:<ram_7E024E
    lda a:ram_7E002B,y
    sta z:<ram_7E0256
    lda a:ram_7E0032,y
    sta z:<ram_7E025E
    jsr Math_Direction4
    lda z:<ram_7E026A
    asl a
    tax
    lda f:data_DCE595,x
    sta z:<ram_7E0295
    ldx z:<setupCurObject
    lda a:ram_7E0098,x
    .a16
    and #$FF3F
    ora z:<ram_7E0295
    sta a:ram_7E0098,x
    rts

sub_C278DC:
    ldy a:bg1ScrollX,x
    lda a:ram_7E002B,x
    sta z:<ram_7E0246
    lda a:ram_7E0032,x
    sta z:<ram_7E024E
    lda a:ram_7E002B,y
    sta z:<ram_7E0256
    lda a:ram_7E0032,y
    sta z:<ram_7E025E
    jsr Math_Direction4
    lda z:<ram_7E026A
    ldx z:<setupCurObject
    sta a:cameraY1+1,x
    lda a:joypadHeld,x
    bne @loc_C27918
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE59D,x
    sta z:<ram_7E0295
    lda f:data_DCE5A5,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    bra @loc_C2792C
@loc_C27918:
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE59D,x
    sta z:<ram_7E0295
    lda f:data_DCE5AD,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
@loc_C2792C:
    lda a:ram_7E0098,x
    .a16
    and #$FF3F
    ora z:<ram_7E0295
    sta a:ram_7E0098,x
    rts

sub_C27938:
    lda a:bg2ScrollY,x
    sta a:ram_7E002B,x
    lda a:mapHeaderFlags,x
    sta a:ram_7E0032,x
    lda a:bg1ScrollY,x
    clc
    .a16
    adc #$0010
    sta a:bg1ScrollY,x
    jsr Math_Cos
    sta z:<ram_7E0246
    ldx z:<setupCurObject
    lda a:bg2ScrollX,x
    sta z:<ram_7E024E
    jsr Math_MultiplySigned16
    ldx z:<setupCurObject
    lda z:<ram_7E0257
    clc
    adc a:bg2ScrollX,x
    sta a:ram_7E0066,x
    ldy a:bg1ScrollX,x
    lda a:ram_7E002B,y
    cmp a:oamIndex,x
    bne @loc_C2797B
    lda a:ram_7E0032,y
    cmp a:ram_7E007E,x
    beq @loc_C279B7
@loc_C2797B:
    lda a:leaderActor,x
    sta a:bg2ScrollY,x
    lda a:entityCount,x
    sta a:mapHeaderFlags,x
    lda a:ram_7E00BE,x
    sta a:leaderActor,x
    lda a:row1Vram,x
    sta a:entityCount,x
    lda a:column1Vram,x
    sta a:ram_7E00BE,x
    lda a:ram_7E007A,x
    sta a:row1Vram,x
    lda a:oamIndex,x
    sta a:column1Vram,x
    lda a:ram_7E007E,x
    sta a:ram_7E007A,x
    lda a:ram_7E002B,y
    sta a:oamIndex,x
    lda a:ram_7E0032,y
    sta a:ram_7E007E,x
@loc_C279B7:
    rts

sub_C279B8:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:pendingRowFlags,x
    sta a:ram_7E0014,x
    lda a:scrollPreset,x
    sta a:pendingRowFlags,x
    lda a:bg2ScrollX,y
    sta a:scrollPreset,x
    lda z:<setupZero
    sta a:bg2ScrollX,y
    lda a:ram_7E0014,x
    .a16
    cmp #$FFFF
    bne @loc_C279E2
    lda #$013B
    jsr SetupObj_SetAnimation
@loc_C279E2:
    rts

sub_C279E3:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:pendingRowFlags,x
    sta a:ram_7E0014,x
    lda a:scrollPreset,x
    sta a:pendingRowFlags,x
    lda a:pendingRowFlags,y
    sta a:scrollPreset,x
    lda a:ram_7E0014,x
    .a16
    cmp #$FFFF
    bne @loc_C27A08
    lda #$013B
    jsr SetupObj_SetAnimation
@loc_C27A08:
    rts

sub_C27A09:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:pendingRowFlags,x
    sta a:ram_7E0014,x
    lda a:scrollPreset,x
    sta a:pendingRowFlags,x
    lda a:pendingRowFlags,y
    sta a:scrollPreset,x
    lda a:ram_7E0014,x
    .a16
    cmp #$FFFF
    bne @loc_C27A28
@loc_C27A28:
    rts

sub_C27A29:
    ldx z:$87
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sep #$20
    .a8
    lda a:ram_7E0060,y
    bne @loc_C27A46
    lda a:ram_7E0190,x
    bmi @loc_C27A46
    lda #$0E
    sta a:ram_7E01E5,y
@loc_C27A46:
    lda #$01
    sta a:ram_7E01B4,y
    lda #$7F
    and a:ram_7E000E,y
    sta a:ram_7E000E,y
    rep #$20
    .a16
    rts

sub_C27A56:
    ldx z:$87
    lda a:ram_7E0060,x
    .a16
    and #$00FF
    bne @loc_C27A69
    inc a:ram_7E0094,x
    jsr sub_C2EFBE
    jsr SetupObj_StartDeath
@loc_C27A69:
    clc
    rts

sub_C27A6B:
    ldx z:$87
    lda a:tileAnimVram,x
    .a16
    cmp #$0018
    bcs @loc_C27A7A
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@loc_C27A7A:
    stz a:column2Vram+1,x
    inc a:ram_7E0094,x
    clc
    rts

sub_C27A82:
    ldx z:$87
    inc a:ram_7E0094,x
    .a16
    lda #$9811
    sta a:ram_7E0098,x
    lda #$015C
    jsr SetupObj_SetAnimation
    stz a:tileAnimVram,x
    jsr SetupObj_DoNothing
    lda #$8A00
    jsr Setup_RunAnimCommand
    lda #$0048
    .i16
    ldx #$000F
    jsr Setup_SetPaletteRow
    clc
    rts

sub_C27AAA:
    ldx z:$87
    lda a:ram_7E009E,x
    bne @loc_C27ABB
    stz a:ram_7E0000,x
    stz a:tileAnimVram,x
    inc a:ram_7E0094,x
    rts
@loc_C27ABB:
    clc
    rts

sub_C27ABD:
    ldx z:$87
    lda a:tileAnimVram,x
    .a16
    cmp #$0018
    bcc @loc_C27ACE
    inc a:ram_7E0094,x
    jsl sub_C0006F
@loc_C27ACE:
    clc
    rts

sub_C27AD0:
    ldx z:$87
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    .a16
    bit #$0080
    bne @loc_C27AF2
    lda a:dialogueRequests
    bit #$0020
    bne @loc_C27AF2
    lda a:ram_7E0072,x
    beq @loc_C27AF2
    jsr SetupObj_TriggerEvent
    sec
    rts
@loc_C27AF2:
    clc
    rts

sub_C27AF4:
    jsr sub_C27DE7
    ldx z:<setupCurObject
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C27B01),x)

data_C27B01:
    .addr .loword(sub_C27B0F)
    .addr .loword(sub_C27BAE)
    .addr .loword(sub_C27BC0)
    .addr .loword(sub_C27C0C)
    .addr .loword(SetupObj_CheckDefeated)
    .addr .loword(SetupObj_DeathExplosions)
    .addr .loword(sub_C27C22)

sub_C27B0F:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    inc a:ram_7E0094,x
    .a16
    lda #$0121
    jsr SetupObj_SetAnimation
    stz a:bg1ScrollX,x
    stz a:bg1ScrollY,x
    stz a:bg2ScrollX,x
    stz a:bg2ScrollY,x
    stz a:mapHeaderFlags,x
    stz a:ram_7E003C,x
    stz a:bg3ScrollY,x
    lda #$0006
    sta a:ram_7E001E,x
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:cameraX1+1,x
    jsr ScriptedObj_SetThinkDelay
    lda a:joypadHeld,x
    sta z:<ram_7E0299
    .i16
    ldy #$1801
    ldx #.loword(sub_C27EC3)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:bg1ScrollX,x
    lda z:<ram_7E0299
    sta a:joypadHeld,x
    lda #$0001
    sta a:ram_7E0182,x
    stx z:<ram_7E0295
    ldy #$1801
    ldx #.loword(sub_C28009)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:bg1ScrollX,x
    lda z:<ram_7E0299
    sta a:joypadHeld,x
    lda #$0001
    sta a:ram_7E0182,x
    stx z:<ram_7E0297
    ldy #$2A29
    ldx #.loword(sub_C28374)
    jsr SetupObj_Allocate
    lda z:<ram_7E0295
    sta a:bg1ScrollX,x
    lda z:<ram_7E0299
    sta a:joypadHeld,x
    lda z:<setupCurObject
    sta a:bg1ScrollY,x
    ldy #$2A29
    ldx #.loword(sub_C283D8)
    jsr SetupObj_Allocate
    lda z:<ram_7E0297
    sta a:bg1ScrollX,x
    lda z:<ram_7E0299
    sta a:joypadHeld,x
    lda z:<setupCurObject
    sta a:bg1ScrollY,x

sub_C27BAE:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$003C
    bcc @loc_C27BBE
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
@loc_C27BBE:
    clc
    rts

sub_C27BC0:
    sep #$20
    .a8
    lda a:combatEvents
    and #$7F
    sta a:combatEvents
    rep #$20
    .a16
    ldx z:<setupCurObject
    lda a:ram_7E0190,x
    bmi @loc_C27BFE
    lda a:cameraX1+1,x
    jsr SetupObj_GetAngleToTarget
    ldx z:<setupCurObject
    sta a:cameraY1+1,x
    lda a:cameraX2+1,x
    cmp a:ram_7E002D,x
    bcc @loc_C27BFC
    inc a:ram_7E0094,x
    stz a:cameraX2+1,x
    jsr ScriptedObj_SetThinkDelay
    lda a:bg2ScrollY,x
    bne @loc_C27BF4
@loc_C27BF4:
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:cameraX1+1,x
@loc_C27BFC:
    clc
    rts
@loc_C27BFE:
    lda #$0004
    sta a:ram_7E0094,x
    stz a:bg3ScrollX,x
    stz a:bg3ScrollY,x
    clc
    rts

sub_C27C0C:
    sep #$20
    .a8
    lda a:combatEvents
    and #$7F
    sta a:combatEvents
    rep #$20
    .a16
    ldx z:<setupCurObject
    jsr sub_C27C38
    dec a:ram_7E0094,x
    clc
    rts

sub_C27C22:
    ldx z:<setupCurObject
    stz a:bg3ScrollX,x
    jsr SetupObj_DeathFade
    bcc @loc_C27C37
    ldx z:<setupCurObject
    lda a:ram_7E0072,x
    beq @loc_C27C36
    jsr SetupObj_TriggerEvent
@loc_C27C36:
    sec
@loc_C27C37:
    rts

sub_C27C38:
    lda a:ram_7E0190,x
    bpl @loc_C27C3E
    rts
@loc_C27C3E:
    inc a:bg1ScrollX,x
    lda a:bg1ScrollX,x
    .a16
    cmp #$0003
    bcc @loc_C27C4C
    stz a:bg1ScrollX,x
@loc_C27C4C:
    lda a:bg1ScrollX,x
    xba
    asl a
    clc
    adc #$E600
    tay
    lda a:ram_7E0190,y
    bmi @loc_C27C3E
    jsr sub_C27C5F
    rts

sub_C27C5F:
    lda a:bg1ScrollX,x
    asl a
    tax
    jmp (.loword(data_C27C67),x)

data_C27C67:
    .addr .loword(sub_C27C9D)
    .addr .loword(sub_C27C6D)
    .addr .loword(sub_C27C85)

sub_C27C6D:
    .a16
    lda #$0002
    jsr SetupRng_Range
    ora #$8000
    ldx z:<setupCurObject
    sta a:bg2ScrollX,x
    lda #$012F
    jsr SetupObj_SetAnimation
    stz a:bg1ScrollY,x
    rts

sub_C27C85:
    .a16
    lda #$0001
    jsr SetupRng_Range
    ora #$4000
    ldx z:<setupCurObject
    sta a:bg2ScrollX,x
    lda #$012F
    jsr SetupObj_SetAnimation
    stz a:bg1ScrollY,x
    rts

sub_C27C9D:
    ldx z:<setupCurObject
    lda a:joypadHeld,x
    asl a
    tax
    jmp (.loword(data_C27CA7),x)

data_C27CA7:
    .addr .loword(sub_C27CAB)
    .addr .loword(sub_C27D0B)

sub_C27CAB:
    ldx z:<setupCurObject
    lda a:.loword(actors+2448)
    and a:.loword(actors+2960)
    bmi @loc_C27CEA
    lda a:.loword(actors+2448)
    bpl @loc_C27CCC
    .a16
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C27CE1
    lda #$0005
    sta z:<ram_7E0295
    jsr sub_C27DB5
    bra @loc_C27CE1
@loc_C27CCC:
    lda a:.loword(actors+2960)
    bpl @loc_C27CE1
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C27CE1
    lda #$0006
    sta z:<ram_7E0295
    jsr sub_C27DB5
@loc_C27CE1:
    ldx z:<setupCurObject
    lda #$012F
    jsr SetupObj_SetAnimation
    rts
@loc_C27CEA:
    lda a:bg1ScrollY,x
    bne @loc_C27CF3
    inc a:bg1ScrollY,x
    rts
@loc_C27CF3:
    inc a:bg1ScrollY,x
    lda a:bg1ScrollY,x
    cmp #$0003
    bne @loc_C27D0A
    lda #$0120
    jsr SetupObj_SetAnimation
    lda #$8000
    sta a:bg3ScrollX,x
@loc_C27D0A:
    rts

sub_C27D0B:
    ldx z:<setupCurObject
    lda a:.loword(actors+2448)
    and a:.loword(actors+2960)
    bmi @loc_C27D4A
    lda a:.loword(actors+2448)
    bpl @loc_C27D2C
    .a16
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C27D41
    lda #$0005
    sta z:<ram_7E0295
    jsr sub_C27DB5
    bra @loc_C27D41
@loc_C27D2C:
    lda a:.loword(actors+2960)
    bpl @loc_C27D41
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C27D41
    lda #$0006
    sta z:<ram_7E0295
    jsr sub_C27DB5
@loc_C27D41:
    ldx z:<setupCurObject
    lda #$012F
    jsr SetupObj_SetAnimation
    rts
@loc_C27D4A:
    ldx z:<setupCurObject
    lda z:<setupAllOnes
    sta a:bg2ScrollY,x
    lda #$012F
    jsr SetupObj_SetAnimation
    jsr sub_C27D5B
    rts

sub_C27D5B:
    .a16
    lda #$0001
    jsr SetupRng_Range
    bne @loc_C27D97
    ldx z:<setupCurObject
    jsr SetupObj_FindFarthestCharacter
    ldx z:<setupCurObject
    sta a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0008
    bcs @loc_C27D8B
    stz z:<ram_7E0295
    stz z:<ram_7E0297
    ldy a:cameraX1+1,x
    lda #$001C
    jsr SetupObj_SpawnProjectile
    lda #$002E
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadSpecialAttack
@loc_C27D8B:
    ldx z:<setupCurObject
    lda #$0001
    eor a:mapHeaderFlags,x
    sta a:mapHeaderFlags,x
    rts
@loc_C27D97:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    stz z:<ram_7E0295
    stz z:<ram_7E0297
    ldy a:cameraX1+1,x
    lda #$001E
    jsr SetupObj_SpawnProjectile
    lda #$002E
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadSpecialAttack
    ldx z:<setupCurObject
    rts

sub_C27DB5:
    ldx z:<setupCurObject
    sep #$20
    .a8
    lda #$21
    sta a:ram_7E0170,x
    lda #$01
    sta a:ram_7E0176,x
    stz a:ram_7E0177,x
    lda z:<ram_7E0295
    sta a:ram_7E0178,x
    stz a:ram_7E0179,x
    stz a:ram_7E017A,x
    rep #$20
    .a16
    jsl sub_C0001B
    and #$00FF
    bne @loc_C27DE6
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@loc_C27DE6:
    rts

sub_C27DE7:
    lda a:bg3ScrollX,x
    beq @loc_C27E07
    jsr sub_C27E08
    ldx z:<setupCurObject
    lda a:ram_7E0032,x
    .a16
    cmp #$0118
    bcc @loc_C27E07
    lda a:ram_7E0190,x
    bmi @loc_C27E07
    stz a:.loword(actors+386)
    stz a:.loword(actors+898)
    stz a:.loword(actors+1410)
@loc_C27E07:
    rts

sub_C27E08:
    lda a:displaySettingByte,x
    clc
    adc a:bg3ScrollX,x
    sta a:displaySettingByte,x
    lda a:ram_7E0032,x
    adc a:bg3ScrollY,x
    sta a:ram_7E0032,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C27E25
    jsr sub_C27E39
    bcc @loc_C27E38
@loc_C27E25:
    lda a:displaySettingByte,x
    sec
    sbc a:bg3ScrollX,x
    sta a:displaySettingByte,x
    lda a:ram_7E0032,x
    sbc a:bg3ScrollY,x
    sta a:ram_7E0032,x
@loc_C27E38:
    rts

sub_C27E39:
    stz z:<ram_7E0264
    lda a:ram_7E002B,x
    sta z:<ram_7E0246
    lda a:ram_7E0032,x
    clc
    adc a:row2Vram+1,x
    sta z:<ram_7E024E
    lda a:ram_7E001E,x
    asl a
    tax
    lda f:data_D97F09,x
    .a16
    and #$00FF
    sta z:<ram_7E0248
    lda f:data_D97F0A,x
    and #$00FF
    sta z:<ram_7E0250
    .i16
    ldy #$0000
@loc_C27E63:
    tya
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:ram_7E0000,x
    cmp #$0001
    bne @loc_C27EB3
    lda a:ram_7E0002,x
    sta z:<ram_7E0256
    lda a:ram_7E0004,x
    sta z:<ram_7E025E
    lda a:drawnX1+1,x
    and #$0003
    inc a
    asl a
    tax
    lda f:data_D97F09,x
    and #$00FF
    sta z:<ram_7E0258
    lda f:data_D97F0A,x
    and #$00FF
    sta z:<ram_7E0260
    jsr SetupObj_TestCharacterOverlap
    bcc @loc_C27EB3
    tya
    xba
    asl a
    clc
    adc #$E000
    tax
    sep #$20
    .a8
    lda #$05
    sta a:ram_7E0007,x
    sta a:ram_7E000A,x
    rep #$20
    .a16
    sta z:<ram_7E0264
@loc_C27EB3:
    iny
    cpy #$0003
    bne @loc_C27E63
    ldx z:<setupCurObject
    lda z:<ram_7E0264
    beq @loc_C27EC1
    sec
    rts
@loc_C27EC1:
    clc
    rts

sub_C27EC3:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C27ECB),x)

data_C27ECB:
    .addr .loword(sub_C27ED5)
    .addr .loword(sub_C27F3C)
    .addr .loword(sub_C27F54)
    .addr .loword(sub_C27F8A)
    .addr .loword(sub_C27FB5)

sub_C27ED5:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    lda #$3000
    sta a:tileAnimSource,x
    lda #$0000
    jsr SetupObj_SetAnimation
    stz a:ram_7E0066,x
    inc a:ram_7E0094,x
    sep #$20
    .a8
    stz a:joypadHeld+4,x
    stz a:joypadHeld+5,x
    stz a:bg3SceneVram,x
    lda #$01
    sta a:ram_7E0010,x
    rep #$20
    .a16
    lda a:bg1ScrollX,x
    sta z:<ram_7E0295
    lda a:joypadHeld,x
    sta z:<ram_7E0297
    .i16
    ldy #$3901
    ldx #.loword(sub_C28138)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:bg1ScrollX,x
    lda z:<ram_7E0295
    sta a:bg1ScrollY,x
    lda z:<ram_7E0297
    sta a:joypadHeld,x
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:joypadHeld,y
    tax
    lda f:data_C28136,x
    and #$00FF
    ldx z:<setupCurObject
    jsl Stub_Stats_InitMonster

sub_C27F3C:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$003C
    bcc @loc_C27F52
    lda #$011A
    jsr SetupObj_SetAnimation
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
@loc_C27F52:
    clc
    rts

sub_C27F54:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:ram_7E0094,y
    .a16
    cmp #$0006
    beq @loc_C27F88
    jsr sub_C27FE5
    bcs @loc_C27F86
    lda a:ram_7E002B,y
    sec
    sbc #$0040
    sta a:ram_7E002B,x
    lda a:ram_7E0032,y
    clc
    adc #$0010
    sta a:ram_7E0032,x
    lda a:cameraX1+1,y
    sta a:cameraX1+1,x
    lda a:cameraY1+1,y
    sta a:cameraY1+1,x
@loc_C27F86:
    clc
    rts
@loc_C27F88:
    sec
    rts

sub_C27F8A:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$0018
    bcc @loc_C27FB3
    lda a:ram_7E0190,x
    bmi @loc_C27FA7
    dec a:ram_7E0094,x
    lda #$0118
    jsr SetupObj_SetAnimation
    stz a:tileAnimVram,x
    clc
    rts
@loc_C27FA7:
    inc a:ram_7E0094,x
    lda #$0000
    jsr SetupObj_SetAnimation
    stz a:tileAnimVram,x
@loc_C27FB3:
    clc
    rts

sub_C27FB5:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:ram_7E002B,y
    sec
    .a16
    sbc #$0040
    sta a:ram_7E002B,x
    lda a:ram_7E0032,y
    clc
    adc #$0010
    sta a:ram_7E0032,x
    lda a:ram_7E0094,y
    cmp #$0006
    beq @loc_C27FE3
    lda a:ram_7E0190,x
    bmi @loc_C27FE1
    lda #$0001
    sta a:ram_7E0094,x
@loc_C27FE1:
    clc
    rts
@loc_C27FE3:
    sec
    rts

sub_C27FE5:
    jsr sub_C2051C
    jsr SetupObj_TakeHitReaction
    bcc @loc_C28008
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    .a16
    lda #$012E
    jsr SetupObj_SetAnimation
    stz a:tileAnimVram,x
    sep #$20
    .a8
    lda a:combatEvents
    and #$7F
    sta a:combatEvents
    rep #$20
    .a16
    sec
@loc_C28008:
    rts

sub_C28009:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C28011),x)

data_C28011:
    .addr .loword(sub_C2801B)
    .addr .loword(sub_C2808B)
    .addr .loword(sub_C280A3)
    .addr .loword(sub_C280D9)
    .addr .loword(sub_C28106)

sub_C2801B:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    lda #$3000
    sta a:tileAnimSource,x
    lda a:ram_7E0098,x
    ora #$0040
    sta a:ram_7E0098,x
    lda #$0000
    jsr SetupObj_SetAnimation
    stz a:ram_7E0066,x
    inc a:ram_7E0094,x
    sep #$20
    .a8
    stz a:joypadHeld+4,x
    stz a:joypadHeld+5,x
    stz a:bg3SceneVram,x
    lda #$01
    sta a:ram_7E0010,x
    rep #$20
    .a16
    lda a:bg1ScrollX,x
    sta z:<ram_7E0295
    lda a:joypadHeld,x
    sta z:<ram_7E0297
    .i16
    ldy #$3901
    ldx #.loword(sub_C2821B)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:bg1ScrollX,x
    lda z:<ram_7E0295
    sta a:bg1ScrollY,x
    lda z:<ram_7E0297
    sta a:joypadHeld,x
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:joypadHeld,y
    tax
    lda f:data_C28136,x
    and #$00FF
    ldx z:<setupCurObject
    jsl Stub_Stats_InitMonster

sub_C2808B:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$003C
    bcc @loc_C280A1
    lda #$011A
    jsr SetupObj_SetAnimation
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
@loc_C280A1:
    clc
    rts

sub_C280A3:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:ram_7E0094,y
    .a16
    cmp #$0006
    beq @loc_C280D7
    jsr sub_C27FE5
    bcs @loc_C280D5
    lda a:ram_7E002B,y
    clc
    adc #$0040
    sta a:ram_7E002B,x
    lda a:ram_7E0032,y
    clc
    adc #$0010
    sta a:ram_7E0032,x
    lda a:cameraX1+1,y
    sta a:cameraX1+1,x
    lda a:cameraY1+1,y
    sta a:cameraY1+1,x
@loc_C280D5:
    clc
    rts
@loc_C280D7:
    sec
    rts

sub_C280D9:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$0018
    bcc @loc_C28104
    lda a:ram_7E0190,x
    bmi @loc_C280F6
    dec a:ram_7E0094,x
    lda #$0118
    jsr SetupObj_SetAnimation
    stz a:tileAnimVram,x
    clc
    rts
@loc_C280F6:
    inc a:ram_7E0094,x
    lda #$0000
    jsr SetupObj_SetAnimation
    stz a:tileAnimVram,x
    clc
    rts
@loc_C28104:
    clc
    rts

sub_C28106:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:ram_7E002B,y
    clc
    .a16
    adc #$0040
    sta a:ram_7E002B,x
    lda a:ram_7E0032,y
    clc
    adc #$0010
    sta a:ram_7E0032,x
    lda a:ram_7E0094,y
    cmp #$0006
    beq @loc_C28134
    lda a:ram_7E0190,x
    bmi @loc_C28132
    lda #$0001
    sta a:ram_7E0094,x
@loc_C28132:
    clc
    rts
@loc_C28134:
    sec
    rts

data_C28136:
    .byte $6C, $7E

sub_C28138:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C28140),x)

data_C28140:
    .addr .loword(sub_C28146)
    .addr .loword(sub_C2815D)
    .addr .loword(sub_C28191)

sub_C28146:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    lda #$011B
    jsr SetupObj_SetAnimation
    stz a:ram_7E0066,x
    inc a:ram_7E0094,x

sub_C2815D:
    ldx z:<setupCurObject
    jsr sub_C28322
    ldy a:bg1ScrollY,x
    lda a:ram_7E0094,y
    .a16
    cmp #$0006
    beq @loc_C2818F
    ldy a:bg1ScrollY,x
    lda a:bg2ScrollX,y
    bit #$8000
    beq @loc_C2818D
    and #$00FF
    sta a:bg2ScrollX,x
    inc a:ram_7E0094,x
    lda #$011C
    jsr SetupObj_SetAnimation
    lda #$0000
    sta a:bg2ScrollX,y
@loc_C2818D:
    clc
    rts
@loc_C2818F:
    sec
    rts

sub_C28191:
    ldx z:<setupCurObject
    lda a:ram_7E009E,x
    bne @loc_C281A7
    dec a:ram_7E0094,x
    .a16
    lda #$011D
    jsr SetupObj_SetAnimation
    lda a:bg2ScrollX,x
    jsr sub_C281A9
@loc_C281A7:
    clc
    rts

sub_C281A9:
    asl a
    sta z:<ram_7E0295
    lda a:joypadHeld,x
    asl a
    asl a
    asl a
    clc
    adc z:<ram_7E0295
    tax
    jmp (.loword(data_C2EFE4),x)

sub_C281B9:
    .a16
    lda #$0018
    sta z:<ram_7E0295
    stz z:<ram_7E0297
    lda #$0017
    jsr sub_C282C0
    rts

sub_C281C7:
    .a16
    lda #$0018
    sta z:<ram_7E0295
    stz z:<ram_7E0297
    lda #$000A
    jsr sub_C282C0
    rts

sub_C281D5:
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    sta z:<ram_7E0295
    tax
    sep #$20
    .a8
    lda #$0B
    sta a:ram_7E0170,x
    lda #$01
    sta a:ram_7E0176,x
    stz a:ram_7E0177,x
    lda #$04
    sta a:ram_7E0178,x
    stz a:ram_7E0179,x
    stz a:ram_7E017A,x
    rep #$20
    .a16
    jsl sub_C0001B
    and #$00FF
    bne @loc_C2820C
    lda z:<ram_7E0295
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@loc_C2820C:
    rts

sub_C2820D:
    .a16
    lda #$0018
    sta z:<ram_7E0295
    stz z:<ram_7E0297
    lda #$0010
    jsr sub_C282C0
    rts

sub_C2821B:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C28223),x)

data_C28223:
    .addr .loword(sub_C28229)
    .addr .loword(sub_C28249)
    .addr .loword(sub_C2827D)

sub_C28229:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    lda #$011B
    jsr SetupObj_SetAnimation
    lda a:ram_7E0098,x
    ora #$0040
    sta a:ram_7E0098,x
    stz a:ram_7E0066,x
    inc a:ram_7E0094,x

sub_C28249:
    ldx z:<setupCurObject
    jsr sub_C28322
    ldy a:bg1ScrollY,x
    lda a:ram_7E0094,y
    .a16
    cmp #$0006
    beq @loc_C2827B
    ldy a:bg1ScrollY,x
    lda a:bg2ScrollX,y
    bit #$4000
    beq @loc_C28279
    and #$00FF
    sta a:bg2ScrollX,x
    inc a:ram_7E0094,x
    lda #$011C
    jsr SetupObj_SetAnimation
    lda #$0000
    sta a:bg2ScrollX,y
@loc_C28279:
    clc
    rts
@loc_C2827B:
    sec
    rts

sub_C2827D:
    ldx z:<setupCurObject
    lda a:ram_7E009E,x
    bne @loc_C28293
    dec a:ram_7E0094,x
    .a16
    lda #$011D
    jsr SetupObj_SetAnimation
    lda a:bg2ScrollX,x
    jsr sub_C28295
@loc_C28293:
    clc
    rts

sub_C28295:
    asl a
    sta z:<ram_7E0295
    lda a:joypadHeld,x
    asl a
    asl a
    clc
    adc z:<ram_7E0295
    tax
    jmp (.loword(data_C2EFDC),x)

sub_C282A4:
    .a16
    lda #$0008
    jsr sub_C282E4
    rts

sub_C282AB:
    .a16
    lda #$0006
    jsr sub_C282E4
    rts

sub_C282B2:
    .a16
    lda #$0013
    jsr sub_C282E4
    rts

sub_C282B9:
    .a16
    lda #$0008
    jsr sub_C282E4
    rts

sub_C282C0:
    sta z:<ram_7E0246
    ldx z:<setupCurObject
    sep #$20
    .a8
    stz a:oamHighIndex,x
    rep #$20
    .a16
    lda a:bg1ScrollX,x
    tax
    lda z:<ram_7E0246
    jsl Stub_Stats_LoadSpecialAttack
    ldx z:<setupCurObject
    ldy a:cameraX1+1,x
    lda a:bg1ScrollX,x
    tax
    lda z:<ram_7E0246
    jsr SetupObj_SpawnProjectile
    rts

sub_C282E4:
    sta z:<ram_7E0297
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    sta z:<ram_7E0295
    tax
    sep #$20
    .a8
    lda z:<ram_7E0297
    sta a:ram_7E0170,x
    lda #$01
    sta a:ram_7E0176,x
    stz a:ram_7E0177,x
    lda a:cameraX1+1,x

sub_C28300:
    inc a
    sta a:ram_7E0178,x
    stz a:ram_7E0179,x
    stz a:ram_7E017A,x
    rep #$20
    .a16
    ldx z:<ram_7E0295
    jsl sub_C0001B
    and #$00FF
    bne @loc_C28321
    lda z:<ram_7E0295
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@loc_C28321:
    rts

sub_C28322:
    ldy a:bg1ScrollX,x
    lda a:ram_7E0098,y
    .a16
    bit #$0040
    bne @loc_C28339
    lda a:ram_7E002B,y
    clc
    adc #$0018
    sta a:ram_7E002B,x
    bra @loc_C28343
@loc_C28339:
    lda a:ram_7E002B,y
    sec
    sbc #$0018
    sta a:ram_7E002B,x
@loc_C28343:
    lda a:ram_7E0032,y
    clc
    adc #$0012
    sta a:ram_7E0032,x
    lda a:cameraX1+1,y
    sta a:cameraX1+1,x
    lda a:cameraY1+1,y
    sta a:cameraY1+1,x
    asl a
    asl a
    jsr Math_Cos
    sta z:<ram_7E0246
    lda #$0020
    sta z:<ram_7E024E
    jsr Math_DivideSigned16
    ldx z:<setupCurObject
    lda a:ram_7E002B,x
    clc
    adc z:<ram_7E0256
    sta a:ram_7E002B,x
    rts

sub_C28374:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C2837C),x)

data_C2837C:
    .addr .loword(sub_C28380)
    .addr .loword(sub_C2839D)

sub_C28380:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    lda #$012C
    jsr SetupObj_SetAnimation
    stz a:ram_7E0066,x
    lda #$07FF
    sta a:tsShadow,x
    inc a:ram_7E0094,x

sub_C2839D:
    ldx z:<setupCurObject
    ldy a:bg1ScrollY,x
    lda a:ram_7E0094,y
    .a16
    cmp #$0006
    beq @loc_C283AF
    jsr sub_C283B1
    clc
    rts
@loc_C283AF:
    sec
    rts

sub_C283B1:
    ldy a:bg1ScrollX,x
    lda a:layer2Width,y
    sta z:<ram_7E0295
    .i16
    ldx #$0000
@loc_C283BC:
    lda f:data_C2EFF4,x
    cmp z:<ram_7E0295
    beq @loc_C283CD
    inx
    inx
    cpx #$0006
    bne @loc_C283BC
    sec
    rts
@loc_C283CD:
    lda f:data_C2EFFA,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    clc
    rts

sub_C283D8:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C283E0),x)

data_C283E0:
    .addr .loword(sub_C283E6)
    .addr .loword(sub_C28403)
    .addr .loword(sub_C2842C)

sub_C283E6:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    lda #$0132
    jsr SetupObj_SetAnimation
    stz a:ram_7E0066,x
    lda #$07FF
    sta a:tsShadow,x
    inc a:ram_7E0094,x

sub_C28403:
    ldx z:<setupCurObject
    ldy a:bg1ScrollY,x
    lda a:ram_7E0094,y
    .a16
    cmp #$0006
    beq @loc_C28421
    lda a:ram_7E002B,y
    sta a:ram_7E002B,x
    lda a:ram_7E0032,y
    sta a:ram_7E0032,x
    jsr sub_C2842E
    clc
    rts
@loc_C28421:
    lda #$0133
    jsr SetupObj_SetAnimation
    inc a:ram_7E0094,x
    clc
    rts

sub_C2842C:
    sec
    rts

sub_C2842E:
    ldy a:bg1ScrollX,x
    lda a:layer2Width,y
    sta z:<ram_7E0295
    .i16
    ldx #$0000
@loc_C28439:
    lda f:data_C2F000,x
    cmp z:<ram_7E0295
    beq @loc_C2844A
    inx
    inx
    cpx #$0006
    bne @loc_C28439
    sec
    rts
@loc_C2844A:
    lda f:data_C2F006,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    clc
    rts

sub_C28455:
    .a16
    lda #$6363
    sta a:ram_7E0186,x
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C28463),x)

data_C28463:
    .addr .loword(sub_C28471)
    .addr .loword(sub_C284FC)
    .addr .loword(sub_C285EB)
    .addr .loword(sub_C2874A)
    .addr .loword(sub_C28817)
    .addr .loword(SetupObj_DeathExplosions)
    .addr .loword(SetupObj_DeathFade)

sub_C28471:
    ldx z:<setupCurObject
    sep #$20
    .a8
    lda #$FF
    sta a:ram_7E000A,x
    rep #$20
    .a16
    inc a:ram_7E0094,x
    lda #$010B
    jsr SetupObj_SetAnimation
    lda #$0008
    sta a:ram_7E0070,x
    lda #$0008
    sta a:ram_7E001E,x
    jsr ScriptedObj_SetThinkDelay
    stz a:cameraX2+1,x
    stz a:bg1ScrollX,x
    stz a:bg2ScrollY,x
    lda #$FFF4
    sta a:ram_7E0062,x
    eor z:<setupAllOnes
    inc a
    sta a:joypadHeld+3,x
    lda z:<setupAllOnes
    sta a:setupAnimCommandActor
    lda a:ram_7E002B,x
    sta z:<ram_7E0295
    lda a:ram_7E0032,x
    sec
    sbc #$0010
    sta z:<ram_7E0297
    lda a:joypadHeld,x
    sta z:<ram_7E0299
    txa
    sta z:<ram_7E029B
    .i16
    ldx #.loword(sub_C28883)
    ldy #$290D
    jsr SetupObj_Allocate
    lda z:<ram_7E0295
    sta a:ram_7E002B,x
    lda z:<ram_7E0297
    sta a:ram_7E0032,x
    lda z:<ram_7E0299
    sta a:joypadHeld,x
    lda z:<ram_7E029B
    sta a:bg2ScrollY,x
    txa
    ldx z:<setupCurObject
    sta a:bg2ScrollX,x
    jsr sub_C2876C
    ldx #.loword(sub_C28A91)
    ldy #$B821
    jsr SetupObj_Allocate
    ldx #.loword(DialogueAnchor_Update)
    ldy #$2A20
    jsr SetupObj_Allocate

sub_C284FC:
    ldx z:<setupCurObject
    jsr sub_C2857D
    bcs @loc_C28523
    lda a:cameraX2+1,x
    cmp a:ram_7E002D,x
    bcc @loc_C28510
    inc a:ram_7E0094,x
    clc
    rts
@loc_C28510:
    lda a:joypadHeld,x
    bne @loc_C28523
    lda a:bg2ScrollY,x
    .a16
    cmp #$0001
    bcc @loc_C28523
    stz a:bg2ScrollY,x
    jsr sub_C28528
@loc_C28523:
    jsr sub_C28597
    clc
    rts

sub_C28528:
    stz a:tileAnimVram,x
    .a16
    lda #$0003
    jsr SetupRng_Range
    ldx z:<setupCurObject
    cmp a:bg1ScrollX,x
    beq @loc_C28574
    sta a:bg1ScrollX,x
    asl a
    tax
    lda f:data_C28575,x
    ldx z:<setupCurObject
    sta a:ram_7E0192,x
    lda a:bg1ScrollX,x
    clc
    adc #$005B
    .i16
    ldx #$0007
    sep #$20
    .a8
    sta a:paletteRowIds,x
    rep #$20
    .a16
    txy
    tax
    lda #$0010
    jsr SetupObj_SpawnPaletteTask
    lda #$0086
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    clc
    adc #$005B
    ldx #$000D
    jsr Setup_SetPaletteRow
@loc_C28574:
    rts

data_C28575:
    .byte $10, $01, $10, $00, $10, $08, $10, $04

sub_C2857D:
    jsr sub_C2051C
    jsr SetupObj_TakeHitReaction
    bcc @loc_C28596
    ldx z:<setupCurObject
    .a16
    lda #$0003
    sta a:ram_7E0094,x
    lda z:<setupAllOnes
    sta a:bg1ScrollY,x
    stz a:tileAnimVram,x
    sec
@loc_C28596:
    rts

sub_C28597:
    jsr SetupObj_FindFarthestCharacter
    ldx z:<setupCurObject
    sta a:cameraX1+1,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:cameraY1+1,x
    asl a
    asl a
    tax
    lda f:data_C285CB,x
    sta z:<ram_7E0295
    lda f:data_C285CD,x
    sta z:<ram_7E0297
    ldx z:<setupCurObject
    lda z:<ram_7E0295
    clc
    adc a:ram_7E002B,x
    sta a:ram_7E002B,x
    lda z:<ram_7E0297
    clc
    adc a:ram_7E0032,x
    sta a:ram_7E0032,x
    rts

data_C285CB:
    .incbin "rom/C285CB.bin", $0, $2

data_C285CD:
    .incbin "rom/C285CB.bin", $2, $1E

sub_C285EB:
    ldx z:<setupCurObject
    jsr ScriptedObj_SetThinkDelay
    stz a:cameraX2+1,x
    jsr SetupObj_FindFarthestCharacter
    ldx z:<setupCurObject
    sta a:cameraX1+1,x
    lda a:joypadHeld,x
    bne @loc_C2861F
    .a16
    lda #$0003
    jsr SetupRng_Range
    bne @loc_C28612
    jsr sub_C286B3
    ldx z:<setupCurObject
    dec a:ram_7E0094,x
    clc
    rts
@loc_C28612:
    jsr sub_C286E4
    ldx z:<setupCurObject
    inc a:bg2ScrollY,x
    dec a:ram_7E0094,x
    clc
    rts
@loc_C2861F:
    jsr sub_C2867A
    bcs @loc_C28642
    and #$00FF
    ora #$0000
    jsr SetupObj_SetSpellTargets
    jsl sub_C0001B
    and #$00FF
    bne @loc_C28673
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
    bra @loc_C28673
@loc_C28642:
    lda #$0001
    jsr SetupRng_Range
    bne @loc_C28673
    lda #$0003
    jsr SetupRng_Range
    tax
    lda f:data_C286AF,x
    and #$00FF
    ora #$0000
    ldx z:<setupCurObject
    jsr SetupObj_SetSpellTargets
    jsl sub_C0001B
    and #$00FF
    bne @loc_C28673
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@loc_C28673:
    ldx z:<setupCurObject
    dec a:ram_7E0094,x
    clc
    rts

sub_C2867A:
    lda a:ram_7E000A,x
    sep #$30
    .a8
    .i8
    sta z:<ram_7E0295
    ldx #$00
@loc_C28683:
    lda f:data_C286A5,x
    cmp z:<ram_7E0295
    beq @loc_C28696
    inx
    cpx #$0A
    bcc @loc_C28683
    rep #$30
    .a16
    .i16
    ldx z:<setupCurObject
    sec
    rts
@loc_C28696:
    rep #$10
    ldx z:<setupCurObject
    .a8
    lda #$FF
    sta a:ram_7E000A,x
    lda z:<ram_7E0295
    rep #$20
    .a16
    clc
    rts

data_C286A5:
    .byte $01, $00, $06, $08, $0D, $0C, $13, $12, $1F, $28

data_C286AF:
    .byte $07, $07, $07, $07

sub_C286B3:
    .a16
    lda #$0006
    jsr SetupRng_Range
    tax
    lda f:data_C286DD,x
    and #$00FF
    ora #$0000
    ldx z:<setupCurObject
    jsr SetupObj_SetSpellTargets
    jsl sub_C0001B
    and #$00FF
    bne @loc_C286DC
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@loc_C286DC:
    rts

data_C286DD:
    .byte $24, $24, $24, $25, $25, $25, $26

sub_C286E4:
    ldx z:<setupCurObject
    sep #$20
    .a8
    stz a:oamHighIndex,x
    rep #$20
    .a16
    lda a:bg1ScrollX,x
    tax
    lda f:data_C28746,x
    and #$00FF
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadSpecialAttack
    ldx z:<setupCurObject
    lda a:ram_7E002B,x
    sta z:<ram_7E0295
    lda a:ram_7E0032,x
    sta z:<ram_7E0297
    lda a:cameraX1+1,x
    sta z:<ram_7E0299
    xba
    asl a
    clc
    adc #$E000
    sta z:<ram_7E029B
    .i16
    ldx #.loword(sub_C289D1)
    ldy #$AA01
    jsr SetupObj_Allocate
    lda z:<ram_7E0295
    sta a:ram_7E002B,x
    lda z:<ram_7E0297
    sta a:ram_7E0032,x
    lda z:<ram_7E0299
    sta a:cameraX1+1,x
    lda z:<setupCurObject
    sta a:bg1ScrollX,x
    lda z:<ram_7E029B
    sta a:bg1ScrollY,x
    lda #$0001
    sta a:ram_7E0070,x
    stz a:ram_7E003C,x
    stz a:bg3ScrollY,x
    rts

data_C28746:
    .byte $53, $54, $55, $56

sub_C2874A:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$000C
    bcc @loc_C2876A
    jsr SetupObj_TestDead
    bcc @loc_C2875E
    inc a:ram_7E0094,x
    clc
    rts
@loc_C2875E:
    lda #$0001
    sta a:ram_7E0094,x
    stz a:bg1ScrollY,x
    jsr sub_C2876C
@loc_C2876A:
    clc
    rts

sub_C2876C:
    lda a:joypadHeld,x
    asl a
    tax
    jmp (.loword(data_C28774),x)

data_C28774:
    .addr .loword(sub_C28778)
    .addr .loword(sub_C287C1)

sub_C28778:
    ldx z:<setupCurObject
    stz z:<ram_7E0246
    stz z:<ram_7E0248
    stz z:<ram_7E0250
    lda a:ram_7E0184,x
    sta z:<ram_7E024E
    sec
    sbc a:ram_7E0182,x
    sta z:<ram_7E0247
    jsr Math_Divide32
    lda z:<ram_7E0256
    clc
    .a16
    adc #$0080
    sta z:<ram_7E0295
    ldx z:<setupCurObject
    lda a:bg2ScrollX,x
    tax
    lda z:<ram_7E0295
    sta a:mapHeaderFlags,x
    lda #$0004
    sta z:<ram_7E0246
    lda z:<ram_7E0256
    sta z:<ram_7E024E
    jsr Math_Multiply16
    lda z:<ram_7E0257
    cmp #$0004
    bcc @loc_C287B7
    lda #$0004
@loc_C287B7:
    ldx z:<setupCurObject
    clc
    adc #$0008
    sta a:ram_7E001E,x
    rts

sub_C287C1:
    ldx z:<setupCurObject
    stz z:<ram_7E0246
    stz z:<ram_7E0248
    stz z:<ram_7E0250
    lda a:ram_7E0182,x
    sta z:<ram_7E0247
    lda a:ram_7E0184,x
    sta z:<ram_7E024E
    jsr Math_Divide32
    lda z:<ram_7E0256
    sta z:<ram_7E0295
    sta z:<ram_7E0246
    .a16
    lda #$00CC
    sta z:<ram_7E024E
    jsr Math_Multiply16
    lda z:<ram_7E0257
    clc
    adc #$0033
    sta z:<ram_7E0295
    ldx z:<setupCurObject
    lda a:bg2ScrollX,x
    tax
    lda z:<ram_7E0295
    sta a:mapHeaderFlags,x
    lda #$0004
    sta z:<ram_7E0246
    lda z:<ram_7E0295
    sta z:<ram_7E024E
    jsr Math_Multiply16
    lda z:<ram_7E0257
    cmp #$0004
    bcc @loc_C2880D
    lda #$0004
@loc_C2880D:
    ldx z:<setupCurObject
    clc
    adc #$000C
    sta a:ram_7E001E,x
    rts
