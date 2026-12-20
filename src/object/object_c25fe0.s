; object/object_c25fe0.s
; C2:5FE0-C2:6FE9
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export sub_C2620D

sub_C25FE0:
    ldx z:$87
    .a16
    lda #$00AE
    jsr SetupObj_SetAnimation
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
    jsr sub_C26273
    ldx z:$87
    lda a:tileAnimVram,x
    cmp #$0024
    bne @loc_C2600D
    stz a:tileAnimVram,x
    inc a:ram_7E0094,x
    lda a:ram_7E0072,x
    jsr SetupObj_TriggerEvent
    ldx z:$87
    jsl sub_C0006F
@loc_C2600D:
    clc
    rts

sub_C2600F:
    ldx z:$87
    lda a:tileAnimVram,x
    .a16
    cmp #$0018
    bcc @loc_C2602B
    stz a:tileAnimVram,x
    inc a:ram_7E0094,x
    lda a:ram_7E0070,x
    ora #$0004
    sta a:ram_7E0070,x
    stz a:column2Vram+1,x
@loc_C2602B:
    clc
    rts

sub_C2602D:
    ldx z:$87
    lda a:tileAnimVram,x
    .a16
    cmp #$0018
    bcc @loc_C26039
    sec
    rts
@loc_C26039:
    clc
    rts

sub_C2603B:
    jsr SetupObj_SelectFrameBankC7
    lda a:joypadHeld,x
    sta a:ram_7E007E,x
    .a16
    lda #$0010
    sta a:ram_7E001E,x
    rts

sub_C2604B:
    lda a:ram_7E007E,x
    asl a
    tax
    jmp (.loword(data_C26053),x)

data_C26053:
    .addr .loword(sub_C26059)
    .addr .loword(sub_C26073)

sub_C26057:
    lda [$60],y

sub_C26059:
    ldx z:$87
    jsr SetupObj_GetDamageLevel
    .a16
    cmp #$0002
    bcs @loc_C26067
    lda #$DD60
    rts
@loc_C26067:
    ldx z:$87
    lda #$0001
    sta a:ram_7E007E,x
    lda #$DD63
    rts

sub_C26073:
    ldx z:$87
    jsr SetupObj_TargetNearestDir4
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0003
    bcs @loc_C26094
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE27A,x
    ldx z:$87
    cmp a:bg1ScrollX,x
    beq @loc_C26099
    rts
@loc_C26094:
    cmp #$0004
    bcs @loc_C260A3
@loc_C26099:
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE282,x
    rts
@loc_C260A3:
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE28A,x
    rts

sub_C260AD:
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE292,x
    rts

sub_C260B7:
    .a16
    lda #$DD77
    rts

sub_C260BB:
    lda a:ram_7E007E,x
    asl a
    tax
    jmp (.loword(data_C260C3),x)

data_C260C3:
    .addr .loword(sub_C260C9)
    .addr .loword(sub_C260CE)
    .addr .loword(sub_C26170)

sub_C260C9:
    .a16
    lda #$DD82
    clc
    rts

sub_C260CE:
    ldx z:$87
    jsr SetupObj_TargetNearestDir4
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistanceClass
    .a16
    cmp #$0002
    bcs @loc_C260FB
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C260F3
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE27A,x
    clc
    rts
@loc_C260F3:
    ldx z:$87
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistanceClass
@loc_C260FB:
    cmp #$0004
    bcs @loc_C26157
    lda a:cameraX1+1,x
    jsr SetupObj_TestAlignedWith
    bcs @loc_C26157
    lda a:ram_7E0020,x
    cmp #$0040
    bcc @loc_C26157
    cmp #$00C0
    bcs @loc_C26157
    lda a:tsShadow,x
    cmp #$0040
    bcc @loc_C26157
    cmp #$00A0
    bcs @loc_C26157
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    adc #$E000
    tay
    lda a:ram_7E000B,y
    cmp a:ram_7E000B,x
    bne @loc_C26157
    lda a:ram_7E0060,y
    bne @loc_C26157
    lda a:ram_7E000E,y
    bne @loc_C26157
    lda a:ram_7E01E5,y
    cmp #$0024
    beq @loc_C26157
    lda #$0002
    sta a:ram_7E007E,x
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE29A,x
    clc
    rts
@loc_C26157:
    jsr SetupObj_GetDamageLevel
    cmp #$0002
    bcc @loc_C2616E
    lda a:joypadHeld,x
    bne @loc_C26169
    lda #$DD84
    clc
    rts
@loc_C26169:
    lda #$DD92
    clc
    rts
@loc_C2616E:
    sec
    rts

sub_C26170:
    .a16
    lda #$DD60
    clc
    rts

sub_C26175:
    lda a:ram_7E007E,x
    asl a
    tax
    lda f:data_DCE2A2,x
    rts

sub_C2617F:
    jsr sub_C26273
    rts

sub_C26183:
    ldx z:$87
    lda a:joypadHeld,x
    bne @loc_C26192
    .a16
    lda #$0025
    jsl Stub_Stats_LoadSpecialAttack
    rts
@loc_C26192:
    lda #$0026
    jsl Stub_Stats_LoadSpecialAttack
    rts

sub_C2619A:
    lda a:joypadHeld,x
    bne @loc_C261AF
    jsr SetupObj_TargetNearestDir4
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcc @loc_C261AF
    clc
    rts
@loc_C261AF:
    sec
    rts

sub_C261B1:
    .a16
    lda #$0002
    jsr SetupRng_Range
    dec a
    sta z:$95

sub_C261BA:
    .a16
    lda #$0002
    jsr SetupRng_Range
    dec a
    sta z:$97
    ldx z:$87
    lda z:$95
    sta a:ram_7E003C,x
    lda z:$97
    sta a:bg3ScrollY,x
    rts

sub_C261D0:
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
    bne @loc_C26202
    lda a:ram_7E000E,y
    bne @loc_C26202
    lda a:ram_7E01E5,y
    cmp #$24
    beq @loc_C26202
    lda #$24
    sta a:ram_7E01E5,y
    lda #$01
    ora a:ram_7E0190,y
    sta a:ram_7E0190,y
    lda #$20
    sta a:ram_7E01B4,y
    rep #$20
    .a16
    rts
@loc_C26202:
    rep #$20
    inc z:$36
    lda #$0001
    sta a:ram_7E007E,x
    rts

sub_C2620D:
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
    bne @loc_C2623F
    lda a:ram_7E0011,y
    cmp #$A4
    bne @loc_C2623F
    lda a:ram_7E000E,y
    bne @loc_C2623F
    lda #$80
    ora a:ram_7E000E,y
    sta a:ram_7E000E,y
    lda #$01
    ora a:ram_7E0190,y
    sta a:ram_7E0190,y
    lda #$20
    sta a:ram_7E01B4,y
@loc_C2623F:
    rep #$20
    .a16
    rts

sub_C26242:
    .a16
    lda #$0001
    sta a:ram_7E007E,x
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    adc #$E000
    tay
    sep #$20
    .a8
    lda a:ram_7E0060,y
    bne @loc_C26263
    lda a:ram_7E0190,x
    bmi @loc_C26263
    lda #$0E
    sta a:ram_7E01E5,y
@loc_C26263:
    lda #$01
    sta a:ram_7E01B4,y
    lda #$7F
    and a:ram_7E000E,y
    sta a:ram_7E000E,y
    rep #$20
    .a16
    rts

sub_C26273:
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sep #$20
    .a8
    lda #$01
    sta a:ram_7E01B4,y
    lda #$7F
    and a:ram_7E000E,y
    sta a:ram_7E000E,y
    rep #$20
    .a16
    jsr sub_C2629C
    rts

sub_C26292:
    ldx z:$87
    .a16
    lda #$007A
    jsl Stub_Stats_InitMonster
    rts

sub_C2629C:
    ldx z:$87
    lda a:ram_7E0018,x
    .a16
    and #$00FF
    tay
    lda a:joypadHeld,x
    asl a
    clc
    adc #$0031
    tyx
    jsr Setup_SetPaletteRow
    lda #$0004
    jsr Setup_PlaySong
    rts

sub_C262B8:
    .a16
    lda #$0001
    sta a:ram_7E007A,x
    stz a:ram_7E007E,x
    rts

sub_C262C2:
    lda a:ram_7E007E,x
    beq @loc_C262D2
    stz a:ram_7E007E,x
    .a16
    lda #$0001
    jsr SetupRng_Range
    beq @loc_C262DA
@loc_C262D2:
    lda #$0004
    jsr SetupRng_Range
    bne @loc_C262E9
@loc_C262DA:
    lda #$0002
    jsr SetupRng_Range
    ldx z:$87
    sta a:cameraX1+1,x
    lda #$DFC2
    rts
@loc_C262E9:
    ldx z:$87
    jsr SetupObj_FindNearestCharacter
    ldx z:$87
    sta a:cameraX1+1,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:cameraY1+1,x
    bit #$0001
    beq @loc_C26302
    lda #$DFBC
    rts
@loc_C26302:
    bit #$0002
    bne @loc_C2630B
    lda #$DFBE
    rts
@loc_C2630B:
    lda #$DFC0
    rts

sub_C2630F:
    ldx z:$87
    lda z:$C7
    sta a:ram_7E007E,x
    jsr SetupObj_FindNearestCharacter
    ldx z:$87
    sta a:cameraX1+1,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:cameraY1+1,x
    .a16
    cmp #$0001
    bne @loc_C26341
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistanceClass
    cmp #$0003
    bcs @loc_C26341
    ldx z:$87
    lda a:joypadHeld,x
    asl a
    tax
    lda f:data_DCE2BD,x
    clc
    rts
@loc_C26341:
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C26356
    ldx z:$87
    lda a:joypadHeld,x
    asl a
    tax
    lda f:data_DCE2B7,x
    clc
    rts
@loc_C26356:
    ldx z:$87
    lda a:joypadHeld,x
    bne @loc_C2636B
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE2A9,x
    clc
    rts
@loc_C2636B:
    cmp #$0002
    beq @loc_C2637E
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE2AD,x
    clc
    rts
@loc_C2637E:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE2B1,x
    cmp #$DFD4
    bne @loc_C263A3
    ldx z:$87
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    adc #$E000
    tay
    lda a:ram_7E0190,y
    bne @loc_C263A5
    lda #$DFD4
@loc_C263A3:
    clc
    rts
@loc_C263A5:
    stz a:ram_7E007E,x
    sec
    rts

sub_C263AA:
    rts

sub_C263AB:
    rts

sub_C263AC:
    jsr SetupObj_FindNearestCharacter
    ldx z:$87
    sta a:cameraX1+1,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:$87
    sta a:cameraY1+1,x
    .a16
    lda #$0004
    sta z:$1A
    lda #$DC00
    sta z:$0D
    lda #$E2F3
    sta z:$0C
    jsr SetupObj_AccelerateInDirection
    lda z:$C5
    jsr SetupObj_StepWithSlide
    rts

sub_C263D4:
    lda z:$87
    sta z:$95
    .a16
    lda #$0000
    sta z:$1A
@loc_C263DD:
    .i16
    ldy #$A901
    ldx #.loword(sub_C2641D)
    jsr SetupObj_Allocate
    bcs @loc_C2641C
    txy
    lda z:$1A
    asl a
    asl a
    tax
    lda f:data_DCE2C3,x
    sta a:bg2ScrollY,y
    lda f:data_DCE2C5,x
    sta a:mapHeaderFlags,y
    lda z:$1A
    asl a
    tax
    lda f:data_DCE2DB,x
    sta a:bg1ScrollX,y
    lda f:data_DCE2E7,x
    sta a:bg1ScrollY,y
    lda z:$95
    sta a:leaderActor,y
    inc z:$1A
    lda z:$1A
    cmp #$0006
    bne @loc_C263DD
@loc_C2641C:
    rts

sub_C2641D:
    ldy a:leaderActor,x
    lda a:ram_7E0190,y
    bmi @loc_C2642D
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C2642F),x)
@loc_C2642D:
    sec
    rts

data_C2642F:
    .addr .loword(sub_C26437)
    .addr .loword(sub_C2644B)
    .addr .loword(sub_C2646C)
    .addr .loword(sub_C26483)

sub_C26437:
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    .a16
    lda #$00C0
    jsr SetupObj_SetAnimation
    lda #$0001
    sta a:ram_7E0000,x
    sta a:bg2ScrollX,x

sub_C2644B:
    ldx z:<setupCurObject
    jsr sub_C2649D
    ldx z:<setupCurObject
    lda a:bg2ScrollX,x
    clc
    .a16
    adc #$0004
    cmp #$0050
    bcs @loc_C26466
    sta a:bg2ScrollX,x
    jsr sub_C264BE
    clc
    rts
@loc_C26466:
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x

sub_C2646C:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$0050
    bcs @loc_C26480
    jsr sub_C2649D
    ldx z:<setupCurObject
    jsr sub_C264BE
    clc
    rts
@loc_C26480:
    inc a:ram_7E0094,x

sub_C26483:
    ldx z:<setupCurObject
    jsr sub_C2649D
    ldx z:<setupCurObject
    lda a:bg2ScrollX,x
    sec
    .a16
    sbc #$0004
    bmi @loc_C2649B
    sta a:bg2ScrollX,x
    jsr sub_C264BE
    clc
    rts
@loc_C2649B:
    sec
    rts

sub_C2649D:
    lda a:bg1ScrollX,x
    clc
    .a16
    adc #$002A
    sta a:bg1ScrollX,x
    jsr Math_Sin
    sta z:<ram_7E0295
    ldx z:<setupCurObject
    lda a:bg1ScrollY,x
    clc
    adc #$0020
    sta a:bg1ScrollY,x
    jsr Math_Cos
    sta z:<ram_7E0297
    rts

sub_C264BE:
    lda a:leaderActor,x
    tax
    lda a:ram_7E002B,x
    sta z:<ram_7E0299
    lda a:ram_7E0032,x
    sta z:<ram_7E029B
    ldx z:<setupCurObject
    lda a:bg2ScrollX,x
    sta z:<ram_7E0246
    lda z:<ram_7E0295
    sta z:<ram_7E024E
    jsr Math_MultiplySigned16
    lda z:<ram_7E0257
    ldx z:<setupCurObject
    clc
    adc a:bg2ScrollY,x
    adc z:<ram_7E0299
    sta a:ram_7E002B,x
    lda a:bg2ScrollX,x
    sta z:<ram_7E0246
    lda z:<ram_7E0297
    sta z:<ram_7E024E
    jsr Math_MultiplySigned16
    lda z:<ram_7E0257
    ldx z:<setupCurObject
    clc
    adc a:mapHeaderFlags,x
    adc z:<ram_7E029B
    sta a:ram_7E0032,x
    rts

sub_C26501:
    .a16
    lda #$003F
    sta a:ram_7E0066,x
    .i16
    ldy #$B901
    ldx #.loword(sub_C26610)
    jsr SetupObj_Allocate
    lda z:$87
    sta a:bg1ScrollX,x
    stz a:ram_7E007E,x
    lda #$0064
    jsl Stub_Stats_LoadSpecialAttack
    rts

sub_C26520:
    jsr SetupObj_TargetNearestDir8
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0006
    bcs @loc_C26538
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE314,x
    rts
@loc_C26538:
    cmp #$0008
    bcc @loc_C26547
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE31C,x
    rts
@loc_C26547:
    lda #$E146
    rts

sub_C2654B:
    jsr SetupObj_TargetNearestDir8
    .a16
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C2657C
    ldx z:$87
    lda a:ram_7E007E,x
    bit #$8000
    beq @loc_C2657C
    lda a:ram_7E007E,x
    and #$00FF
    sta z:$00
    lda #$0004
    jsr SetupRng_Range
    ldx z:$87
    cmp z:$00
    beq @loc_C2657C
    asl a
    tax
    lda f:data_DCE324,x
    clc
    rts
@loc_C2657C:
    ldx z:$87
    lda a:ram_7E007E,x
    and #$00FF
    asl a
    tax
    jmp (.loword(data_C26589),x)

data_C26589:
    .addr .loword(sub_C26593)
    .addr .loword(sub_C265A1)
    .addr .loword(sub_C265AF)
    .addr .loword(sub_C265BD)
    .addr .loword(sub_C265CB)

sub_C26593:
    .a16
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE32E,x
    clc
    rts

sub_C265A1:
    .a16
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE332,x
    clc
    rts

sub_C265AF:
    .a16
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE338,x
    clc
    rts

sub_C265BD:
    .a16
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE33E,x
    clc
    rts

sub_C265CB:
    .a16
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE344,x
    clc
    rts

sub_C265D9:
    clc
    rts

sub_C265DB:
    rts

sub_C265DC:
    rts

sub_C265DD:
    .a16
    lda #$0038
    .i16
    ldx #$000F
    jsr Setup_SetPaletteRow
    rts

sub_C265E7:
    lda z:$C5
    jsr SetupObj_StepWithSlide
    rts

sub_C265ED:
    lda a:ram_7E007E,x
    clc
    .a16
    adc #$0078
    .i16
    ldx #$000E
    sep #$20
    .a8
    sta a:paletteRowIds,x
    rep #$20
    .a16
    txy
    tax
    lda #$0020
    jsr SetupObj_SpawnPaletteTask
    lda #$0086
    ldx #$000F
    jsr Setup_PlaySfx
    rts

sub_C26610:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C26618),x)

data_C26618:
    .addr .loword(sub_C2661C)
    .addr .loword(sub_C26630)

sub_C2661C:
    ldx z:<setupCurObject
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    lda #$00C7
    jsr SetupObj_SetAnimation
    stz a:ram_7E0066,x
    inc a:ram_7E0094,x

sub_C26630:
    ldx z:<setupCurObject
    jsr SetupObj_RegisterHitForParent
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    tax
    lda a:ram_7E0094,x
    .a16
    cmp #$0006
    bcs @loc_C26676
    lda a:ram_7E002B,x
    sta z:<ram_7E0295
    lda a:ram_7E0032,x
    sta z:<ram_7E0297
    lda a:drawnX1,x
    sta z:<ram_7E0299
    lda a:ram_7E0098,x
    and #$00C0
    sta z:<ram_7E029B
    ldx z:<setupCurObject
    lda z:<ram_7E0295
    sta a:ram_7E002B,x
    lda z:<ram_7E0297
    sta a:ram_7E0032,x
    lda a:ram_7E0098,x
    and #$FF3F
    ora z:<ram_7E029B
    sta a:ram_7E0098,x
    jsr sub_C26678
    clc
    rts
@loc_C26676:
    sec
    rts

sub_C26678:
    sep #$30
    .a8
    .i8
    ldx #$00
@loc_C2667C:
    lda f:data_DCE34A,x
    cmp z:<ram_7E0299
    beq @loc_C2668D
    inx
    cpx #$04
    bne @loc_C2667C
    rep #$30
    .a16
    .i16
    sec
    rts
@loc_C2668D:
    txa
    rep #$30
    and #$00FF
    asl a
    tax
    lda f:data_DCE34E,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    clc
    rts

sub_C266A0:
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0080
    sta a:ram_7E0066,x
    stz a:ram_7E007E,x
    stx z:$95
    .i16
    ldy #$3821
    ldx #.loword(sub_C26A11)
    jsr SetupObj_Allocate
    lda z:$95
    sta a:bg1ScrollX,x
    stz a:bg1ScrollY,x
    ldy #$3821
    ldx #.loword(sub_C26A11)
    jsr SetupObj_Allocate
    lda z:$95
    sta a:bg1ScrollX,x
    lda #$0001
    sta a:bg1ScrollY,x
    lda z:$C7
    sta a:setupAnimCommandActor
    rts

sub_C266D9:
    lda a:ram_7E007E,x
    lsr a
    lsr a
    lsr a
    lsr a
    asl a
    tax
    jmp (.loword(data_C266E5),x)

data_C266E5:
    .addr .loword(sub_C266EB)
    .addr .loword(sub_C26713)
    .addr .loword(sub_C2673D)

sub_C266EB:
    ldx z:$87
    jsr SetupObj_TargetNearestDir8
    .a16
    lda #$0001
    jsr SetupRng_Range
    bne @loc_C26704
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE356,x
    rts
@loc_C26704:
    ldx z:$87
    lda #$0005
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE366,x
    rts

sub_C26713:
    ldx z:$87
    jsr SetupObj_TargetNearestDir8
    .a16
    lda #$0001
    jsr SetupRng_Range
    bne @loc_C2672C
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE356,x
    rts
@loc_C2672C:
    ldx z:$87
    lda a:ram_7E007E,x
    and #$000F
    asl a
    tax
    lda f:data_DCE372,x
    ldx z:$87
    rts

sub_C2673D:
    ldx z:$87
    jsr SetupObj_TargetNearestDir8
    .a16
    lda #$0001
    jsr SetupRng_Range
    bne @loc_C26756
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE356,x
    rts
@loc_C26756:
    lda #$E347
    rts

sub_C2675A:
    jsr SetupObj_TargetNearestDir8
    lda a:joypadHeld,x
    asl a
    tax
    jmp (.loword(data_C26765),x)

data_C26765:
    .addr .loword(sub_C26769)
    .addr .loword(sub_C2679E)

sub_C26769:
    .a16
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C26790
    ldx z:$87
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    adc #$E000
    tay
    lda a:ram_7E0190,y
    bne @loc_C26790
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE386,x
    clc
    rts
@loc_C26790:
    lda #$0003
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE37E,x
    clc
    rts

sub_C2679E:
    .a16
    lda #$0006
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE38A,x
    clc
    rts

sub_C267AC:
    rts

sub_C267AD:
    rts

sub_C267AE:
    lda a:spritePaletteShadow+206
    sta z:$95
    lda a:spritePaletteShadow+208
    sta a:spritePaletteShadow+206
    lda a:spritePaletteShadow+210
    sta a:spritePaletteShadow+208
    lda a:spritePaletteShadow+212
    sta a:spritePaletteShadow+210
    lda a:spritePaletteShadow+214
    sta a:spritePaletteShadow+212
    lda z:$95
    sta a:spritePaletteShadow+214
    rts

sub_C267D1:
    lda a:ram_7E002B,x
    sta z:$95
    lda a:ram_7E0032,x
    sta z:$99
    jsr sub_C267E5
    jsr Math_UnitVector
    jsr sub_C26877
    rts

sub_C267E5:
    lda a:joypadHeld,x
    asl a
    tax
    jmp (.loword(data_C267ED),x)

data_C267ED:
    .addr .loword(sub_C267F1)
    .addr .loword(sub_C26834)

sub_C267F1:
    ldx z:$87
    lda a:ram_7E007E,x
    bne @loc_C26805
    lda f:data_DCE398
    sta z:$9D
    lda f:data_DCE39A
    sta z:$A1
    rts
@loc_C26805:
    .a16
    bit #$0020
    bne @loc_C2681F
    and #$000F
    asl a
    asl a
    tax
    lda f:data_DCE3A0,x
    sta z:$9D
    lda f:data_DCE3A2,x
    sta z:$A1
    ldx z:$87
    rts
@loc_C2681F:
    and #$000F
    asl a
    asl a
    tax
    lda f:data_DCE3D0,x
    sta z:$9D
    lda f:data_DCE3D2,x
    sta z:$A1
    ldx z:$87
    rts

sub_C26834:
    ldx z:$87
    lda a:ram_7E007E,x
    bne @loc_C26848
    lda f:data_DCE39C
    sta z:$9D
    lda f:data_DCE39E
    sta z:$A1
    rts
@loc_C26848:
    .a16
    bit #$0020
    bne @loc_C26862
    and #$000F
    asl a
    asl a
    tax
    lda f:data_DCE3B8,x
    sta z:$9D
    lda f:data_DCE3BA,x
    sta z:$A1
    ldx z:$87
    rts
@loc_C26862:
    and #$000F
    asl a
    asl a
    tax
    lda f:data_DCE3D8,x
    sta z:$9D
    lda f:data_DCE3DA,x
    sta z:$A1
    ldx z:$87
    rts

sub_C26877:
    stz z:$46
    lda z:$AD
    sta z:$48
    .a16
    lda #$003C
    sta z:$4E
    stz z:$50
    jsr Math_Divide32
    lda z:$56
    sta z:$1A
    sta z:$46
    lda z:$58
    sta z:$1C
    sta z:$48
    lda z:$A5
    sta z:$4E
    lda z:$A7
    sta z:$50
    jsr Math_MultiplySigned32
    ldx z:$87
    lda z:$58
    sta a:eventOtherActor,x
    lda z:$5A
    sta a:ram_7E003C,x
    lda z:$1A
    sta z:$46
    lda z:$1C
    sta z:$48
    lda z:$A9
    sta z:$4E
    lda z:$AB
    sta z:$50
    jsr Math_MultiplySigned32
    ldx z:$87
    lda z:$58
    sta a:bg3ScrollX,x
    lda z:$5A
    sta a:bg3ScrollY,x
    lda a:setupGravity
    sta z:$46
    lda a:setupGravity+2
    sta z:$48
    lda z:$48
    bpl @loc_C268E4
    sec
    lda z:$C5
    sbc z:$46
    sta z:$46
    lda z:$C5
    sbc z:$48
    sta z:$48
@loc_C268E4:
    lda #$001E
    sta z:$4E
    stz z:$50
    jsr Math_Multiply32
    ldx z:$87
    lda z:$56
    sta a:layer2PixelWidth,x
    lda z:$58
    sta a:layer2PixelHeight,x
    rts

sub_C268FB:
    lda a:joypadHeld,x
    asl a
    tax
    jmp (.loword(data_C26903),x)

data_C26903:
    .addr .loword(sub_C26907)
    .addr .loword(sub_C26960)

sub_C26907:
    ldx z:$87
    lda a:ram_7E007E,x
    bne @loc_C2691D
    lda f:data_DCE398
    sta a:ram_7E002B,x
    lda f:data_DCE39A
    sta a:ram_7E0032,x
    rts
@loc_C2691D:
    .a16
    bit #$0020
    bne @loc_C26941
    and #$000F
    asl a
    asl a
    tax
    lda f:data_DCE3A0,x
    sta z:$95
    lda f:data_DCE3A2,x
    sta z:$97
    ldx z:$87
    lda z:$95
    sta a:ram_7E002B,x
    lda z:$97
    sta a:ram_7E0032,x
    rts
@loc_C26941:
    and #$000F
    asl a
    asl a
    tax
    lda f:data_DCE3D0,x
    sta z:$95
    lda f:data_DCE3D2,x
    sta z:$97
    ldx z:$87
    lda z:$95
    sta a:ram_7E002B,x
    lda z:$97
    sta a:ram_7E0032,x
    rts

sub_C26960:
    ldx z:$87
    lda a:ram_7E007E,x
    bne @loc_C26976
    lda f:data_DCE39C
    sta a:ram_7E002B,x
    lda f:data_DCE39E
    sta a:ram_7E0032,x
    rts
@loc_C26976:
    .a16
    bit #$0020
    bne @loc_C2699A
    and #$000F
    asl a
    asl a
    tax
    lda f:data_DCE3B8,x
    sta z:$95
    lda f:data_DCE3BA,x
    sta z:$97
    ldx z:$87
    lda z:$95
    sta a:ram_7E002B,x
    lda z:$97
    sta a:ram_7E0032,x
    rts
@loc_C2699A:
    and #$000F
    asl a
    asl a
    tax
    lda f:data_DCE3D8,x
    sta z:$95
    lda f:data_DCE3DA,x
    sta z:$97
    ldx z:$87
    lda z:$95
    sta a:ram_7E002B,x
    lda z:$97
    sta a:ram_7E0032,x
    rts

sub_C269B9:
    lda a:layer2PixelWidth,x
    clc
    adc a:ram_7E0064,x
    sta a:ram_7E0064,x
    lda a:layer2PixelHeight,x
    adc a:ram_7E0066,x
    sta a:ram_7E0066,x
    .a16
    cmp #$0080
    bcs @loc_C269E0
    stz a:ram_7E0064,x
    lda #$0080
    sta a:ram_7E0066,x
    stz a:layer2PixelWidth,x
    stz a:layer2PixelHeight,x
@loc_C269E0:
    lda a:layer2PixelWidth,x
    clc
    adc a:setupGravity
    sta a:layer2PixelWidth,x
    lda a:layer2PixelHeight,x
    adc a:setupGravity+2
    sta a:layer2PixelHeight,x
    jsr SetupObj_MoveSubpixelWithCollision
    rts

sub_C269F7:
    lda a:ram_7E0066,x
    bmi @loc_C26A01
    .a16
    cmp #$0081
    bcs @loc_C26A0F
@loc_C26A01:
    stz a:tileAnimFlags,x
    stz a:ram_7E0064,x
    lda #$0080
    sta a:ram_7E0066,x
    sec
    rts
@loc_C26A0F:
    clc
    rts

sub_C26A11:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C26A19),x)

data_C26A19:
    .addr .loword(sub_C26A1D)
    .addr .loword(sub_C26A37)

sub_C26A1D:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    inc a:ram_7E0094,x
    lda #$014A
    jsr SetupObj_SetAnimation
    lda #.loword(sub_C26A98)
    sta a:tileAnimFlags,x

sub_C26A37:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:ram_7E0094,y
    .a16
    cmp #$0006
    bcs @loc_C26A88
    ldy a:bg1ScrollX,x
    lda a:ram_7E0098,y
    and #$0040
    sta z:<ram_7E0295
    lda a:ram_7E0098,x
    and #$FFBF
    ora z:<ram_7E0295
    sta a:ram_7E0098,x
    sep #$20
    .a8
    lda a:drawnX1+1,y
    cmp a:bg2ScrollX,x
    beq @loc_C26A84
    sta a:bg2ScrollX,x
    .i16
    ldx #$0000
@loc_C26A6A:
    cmp f:data_C26A8A,x
    beq @loc_C26A76
    inx
    cpx #$0004
    bcc @loc_C26A6A
@loc_C26A76:
    rep #$20
    .a16
    txa
    asl a
    tax
    lda f:data_C26A8E,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
@loc_C26A84:
    rep #$20
    clc
    rts
@loc_C26A88:
    sec
    rts

data_C26A8A:
    .byte $00, $06, $0C, $12

data_C26A8E:
    .byte $50, $01, $4F, $01, $4E, $01, $4D, $01, $00, $00

sub_C26A98:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:bg1ScrollY,x
    asl a
    asl a
    tax
    lda a:ram_7E002B,y
    sta z:<ram_7E0295
    lda a:ram_7E0032,y
    sta z:<ram_7E0297
    lda a:ram_7E0066,y
    sta z:<ram_7E0299
    lda a:tsShadow,y
    sta z:<ram_7E029B
    lda f:data_C26B13,x
    sta z:<ram_7E029D
    lda f:data_C26B15,x
    sta z:<ram_7E029F
    lda a:ram_7E0098,y
    .a16
    bit #$0040
    beq @loc_C26AD2
    lda z:<ram_7E029D
    eor z:<setupAllOnes
    inc a
    sta z:<ram_7E029D
@loc_C26AD2:
    ldx z:<setupCurObject
    sep #$20
    .a8
    stz z:<ram_7E02A2
    lda a:drawnX1+1,y
    sta z:<ram_7E02A1
    rep #$20
    .a16
    lda z:<ram_7E0295
    clc
    adc z:<ram_7E029D
    sta a:ram_7E002B,x
    lda z:<ram_7E0297
    clc
    adc z:<ram_7E029F
    adc z:<ram_7E02A1
    sta a:ram_7E0032,x
    lda z:<ram_7E0299
    sta a:ram_7E0066,x
    lda a:ram_7E000B,y
    sta a:ram_7E000B,x
    lda a:bg1ScrollY,x
    bne @loc_C26B09
    lda z:<ram_7E029B
    clc
    adc #$0008
    bra @loc_C26B0F
@loc_C26B09:
    lda z:<ram_7E029B
    sec
    sbc #$0008
@loc_C26B0F:
    sta a:tsShadow,x
    rts

data_C26B13:
    .incbin "rom/C26B13.bin", $0, $2

data_C26B15:
    .incbin "rom/C26B13.bin", $2, $1E

sub_C26B33:
    jsr SetupObj_TargetNearestDir4
    lda a:ram_7E007E,x
    bne @loc_C26B53
    .a16
    lda #$0002
    jsr SetupRng_Range
    beq @loc_C26B4F
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE3E0,x
    rts
@loc_C26B4F:
    lda #$E5D6
    rts
@loc_C26B53:
    lda #$0003
    jsr SetupRng_Range
    beq @loc_C26B5F
    lda #$E5DC
    rts
@loc_C26B5F:
    lda #$E5D9
    rts

sub_C26B63:
    jsr SetupObj_TargetNearestDir4
    lda a:ram_7E007E,x
    bne @loc_C26B8B
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcs @loc_C26B86
    lda a:cameraY1+1,x
    cmp #$0003
    beq @loc_C26B86
    asl a
    tax
    lda f:data_DCE3E8,x
    clc
    rts
@loc_C26B86:
    lda #$E5F0
    clc
    rts
@loc_C26B8B:
    lda a:joypadHeld,x
    bne @loc_C26B9E
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE3EE,x
    clc
    rts
@loc_C26B9E:
    lda #$0005
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE3F4,x
    clc
    rts

sub_C26BAC:
    rts

sub_C26BAD:
    rts

sub_C26BAE:
    lda a:ram_7E002B,x
    sta z:$95
    lda a:ram_7E0032,x
    sta z:$97
    lda a:cameraX1+1,x
    sta z:$9D
    stx z:$9F
    lda a:cameraY1+1,x
    asl a
    asl a
    tax
    lda f:data_DCE440,x
    sta z:$99
    lda f:data_DCE442,x
    sta z:$9B
    .i16
    ldy #$A901
    ldx #.loword(sub_C26D6F)
    jsr SetupObj_Allocate
    bcs @loc_C26BFE
    lda z:$95
    sta a:ram_7E002B,x
    lda z:$97
    sec
    .a16
    sbc #$0020
    sta a:ram_7E0032,x
    lda z:$99
    sta a:ram_7E003C,x
    lda z:$9B
    sta a:bg3ScrollY,x
    lda z:$9D
    sta a:cameraX1+1,x
    lda z:$9F
    sta a:bg1ScrollX,x
@loc_C26BFE:
    rts

sub_C26BFF:
    lda a:ram_7E002B,x
    sta z:$95
    lda a:ram_7E0032,x
    sta z:$97
    lda a:ram_7E0066,x
    sta z:$99
    stx z:$9B
    lda a:ram_7E0098,x
    .a16
    and #$0003
    ora #$A920
    tay
    .i16
    ldx #.loword(sub_C26C9F)
    jsr SetupObj_Allocate
    lda z:$95
    sta a:ram_7E002B,x
    lda z:$97
    sta a:ram_7E0032,x
    lda z:$99
    sta a:ram_7E0066,x
    lda z:$9B
    sta a:bg1ScrollX,x
    rts

sub_C26C35:
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:ram_7E0190,y
    and #$C568
    bne @loc_C26C74
    sep #$20
    .a8
    lda a:ram_7E0060,y
    bne @loc_C26C74
    lda #$19
    sta a:ram_7E01E5,y
    lda #$01
    ora a:ram_7E0190,y
    sta a:ram_7E0190,y
    lda #$20
    sta a:ram_7E01B4,y
    lda #$18
    sta a:joypadHeld+3,y
    rep #$20
    .a16
    lda a:ram_7E002B,x
    sta a:ram_7E0002,y
    lda a:ram_7E0032,x
    inc a
    sta a:ram_7E0004,y
@loc_C26C74:
    rep #$20
    rts

sub_C26C77:
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:ram_7E0004,y
    clc
    adc #$0002
    sta a:ram_7E0004,y
    sep #$20
    .a8
    lda a:ram_7E0060,y
    bne @loc_C26C97
    lda #$0E
    sta a:ram_7E01E5,y
@loc_C26C97:
    lda #$01
    sta a:ram_7E01B4,y
    rep #$20
    .a16
    rts

sub_C26C9F:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C26CA7),x)

data_C26CA7:
    .addr .loword(sub_C26CAB)
    .addr .loword(sub_C26CC2)

sub_C26CAB:
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    .a16
    lda #$00D9
    jsr SetupObj_SetAnimation
    lda #$0001
    sta a:ram_7E0000,x
    lda #$07FF
    sta a:tsShadow,x

sub_C26CC2:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$0026
    rts

sub_C26CCB:
    lda a:layer2PixelHeight,x
    clc
    adc a:ram_7E0066,x
    sta a:ram_7E0066,x
    jsr SetupObj_MoveWithCollision
    rts

sub_C26CD9:
    lda a:ram_7E0066,x
    .a16
    cmp #$0060
    rts

sub_C26CE0:
    lda a:cameraX1+1,x
    jsr SetupObj_GetDirection4ToTarget
    ldx z:$87
    sta a:cameraY1+1,x
    asl a
    asl a
    asl a
    tax
    lda f:data_DCE400,x
    sta z:$95
    lda f:data_DCE402,x
    sta z:$97
    lda f:data_DCE404,x
    sta z:$99
    lda f:data_DCE406,x
    sta z:$9B
    ldx z:$87
    lda a:eventOtherActor,x
    clc
    adc z:$95
    sta a:eventOtherActor,x
    lda a:ram_7E003C,x
    adc z:$97
    sta a:ram_7E003C,x
    lda a:bg3ScrollX,x
    clc
    adc z:$99
    sta a:bg3ScrollX,x
    lda a:bg3ScrollY,x
    adc z:$9B
    sta a:bg3ScrollY,x
    jsr SetupObj_MoveWithCollision
    rts

sub_C26D2F:
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:ram_7E0002,y
    sta z:$46
    lda a:ram_7E0004,y
    sta z:$4E
    lda a:ram_7E002B,x
    sta z:$56
    lda a:ram_7E0032,x
    sta z:$5E
    jsr Math_Direction8
    asl a
    asl a
    tax
    lda f:data_DCE420,x
    sta z:$95
    lda f:data_DCE422,x
    sta z:$97
    ldx z:$87
    lda z:$95
    sta a:ram_7E003C,x
    lda z:$97
    sta a:bg3ScrollY,x
    jsr SetupObj_MoveWithCollision
    rts

sub_C26D6F:
    ldx z:<setupCurObject
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C26D79),x)

data_C26D79:
    .addr .loword(sub_C26D7D)
    .addr .loword(sub_C26DAE)

sub_C26D7D:
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    .a16
    lda #$00E5
    jsr SetupObj_SetAnimation
    stz a:bg1ScrollY,x
    stz a:ram_7E0066,x
    lda #$0001
    sta a:ram_7E0000,x
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    adc #$E000
    tay
    sep #$20
    .a8
    lda a:ram_7E000B,y
    sta a:ram_7E000B,x
    rep #$20
    .a16
    lda #.loword(SetupObj_MoveAndTestMap)
    sta a:tileAnimFlags,x

sub_C26DAE:
    ldx z:<setupCurObject
    inc a:bg1ScrollY,x
    lda a:bg1ScrollY,x
    .a16
    cmp #$0003
    bcs @loc_C26DDB
    stz a:bg1ScrollY,x
    lda a:cameraX1+1,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:cameraY1+1,x
    lda #$0002
    sta z:<ram_7E021A
    lda #$DC00
    sta z:<(setupCallVector+1)
    lda #$E440
    sta z:<setupCallVector
    jsr SetupObj_AccelerateInDirection
@loc_C26DDB:
    lda a:ram_7E0032,x
    sta a:tsShadow,x
    jsr SetupObj_TestShotDone
    bcs @loc_C26DE6
@loc_C26DE6:
    rts

sub_C26DE7:
    stx z:$95
    .i16
    ldx #.loword(sub_C26F9C)
    ldy #$2909
    jsr SetupObj_Allocate
    lda z:$95
    sta a:bg1ScrollX,x
    stz a:ram_7E007E,x
    rts

sub_C26DFB:
    lda a:ram_7E007E,x
    .a16
    bit #$0001
    bne @loc_C26E33
    lda #$0004
    jsr SetupRng_Range
    beq @loc_C26E2F
    ldx z:$87
    jsr SetupObj_TargetNearestDir4
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0008
    bcs @loc_C26E25
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE461,x
    rts
@loc_C26E25:
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE469,x
    rts
@loc_C26E2F:
    lda #$E85C
    rts
@loc_C26E33:
    ldx z:$87
    jsr SetupObj_TargetNearestDir4
    lda a:ram_7E007E,x
    bit #$8000
    bne @loc_C26E67
    lda #$0004
    jsr SetupRng_Range
    beq @loc_C26E63
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE479,x
    beq @loc_C26E56
    rts
@loc_C26E56:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE471,x
    rts
@loc_C26E63:
    lda #$E860
    rts
@loc_C26E67:
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE481,x
    beq @loc_C26E75
    rts
@loc_C26E75:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE475,x
    rts

sub_C26E82:
    lda a:ram_7E007E,x
    .a16
    bit #$0001
    bne @loc_C26EAE
    eor #$8000
    sta a:ram_7E007E,x
    bmi @loc_C26EA0
    lda #$0006
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE489,x
    clc
    rts
@loc_C26EA0:
    lda #$0008
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE497,x
    clc
    rts
@loc_C26EAE:
    bit #$8000
    bne @loc_C26EB8
    lda #$E894
    clc
    rts
@loc_C26EB8:
    sec
    rts

sub_C26EBA:
    lda a:ram_7E007E,x
    .a16
    bit #$0001
    bne @loc_C26EC6
    lda #$E84A
    rts
@loc_C26EC6:
    lda #$E84C
    rts

sub_C26ECA:
    rts

sub_C26ECB:
    sep #$20
    .a8
    lda a:tmShadow
    and #$FD
    sta f:TM
    lda a:tsShadow
    ora #$02
    sta f:TS
    lda a:cgadsubShadow
    ora #$01
    sta f:CGADSUB
    rep #$20
    .a16
    rts

sub_C26EEB:
    sep #$20
    .a8
    lda a:tmShadow
    sta f:TM
    lda a:tsShadow
    sta f:TS
    lda a:cgadsubShadow
    sta f:CGADSUB
    rep #$20
    .a16
    rts

sub_C26F05:
    sep #$20
    .a8
    lda #$00
    .i16
    ldx #$0006
    sta a:paletteRowIds,x
    inx
    sta a:paletteRowIds,x
    rep #$20
    .a16
    ldx #$0000
    ldy #$0006
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    ldx #$0000
    ldy #$0007
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    rts

sub_C26F2E:
    .a16
    lda #$0044
    .i16
    ldx #$000D
    jsr Setup_SetPaletteRow
    sep #$20
    .a8
    lda #$44
    ldx #$0006
    sta a:paletteRowIds,x
    lda #$44
    inx
    sta a:paletteRowIds,x
    rep #$20
    .a16
    ldx #$0044
    ldy #$0006
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    ldx #$003F
    ldy #$0007
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    lda #$0025
    jsr Setup_UnpackEntryToRam
    rts

sub_C26F68:
    .a16
    lda #$003C
    .i16
    ldx #$000D
    jsr Setup_SetPaletteRow
    sep #$20
    .a8
    lda #$42
    ldx #$0006
    sta a:paletteRowIds,x
    lda #$3F
    inx
    sta a:paletteRowIds,x
    rep #$20
    .a16
    ldx #$0042
    ldy #$0006
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    ldx #$003F
    ldy #$0007
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    rts

sub_C26F9C:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C26FA4),x)

data_C26FA4:
    .addr .loword(sub_C26FAC)
    .addr .loword(sub_C26FC3)
    .addr .loword(sub_C26FE9)
    .addr .loword(sub_C27001)

sub_C26FAC:
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    .a16
    lda #$00FA
    jsr SetupObj_SetAnimation
    lda #$0001
    sta a:ram_7E0000,x
    stz a:bg1ScrollY,x
    stz a:bg2ScrollX,x

sub_C26FC3:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:ram_7E0094,y
    .a16
    cmp #$0004
    bcs @loc_C26FE4
    lda a:ram_7E002B,y
    sta a:ram_7E002B,x
    lda a:ram_7E0032,y
    sta a:ram_7E0032,x
    jsr sub_C27003
    jsr sub_C2701A
    clc
    rts
@loc_C26FE4:
    inc a:ram_7E0094,x
    clc
    rts
