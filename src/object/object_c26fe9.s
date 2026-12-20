; object/object_c26fe9.s
; C2:6FE9-C2:7802
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export sub_C26FE9, sub_C27001, sub_C27003, sub_C2701A

sub_C26FE9:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:ram_7E0094,y
    .a16
    cmp #$0006
    bcc @loc_C26FFF
    lda #$0133
    jsr SetupObj_SetAnimation
    inc a:ram_7E0094,x
@loc_C26FFF:
    clc
    rts

sub_C27001:
    sec
    rts

sub_C27003:
    lda a:ram_7E007A,y
    asl a
    tax
    lda f:data_DCE4A9,x
    ldx z:<setupCurObject
    cmp a:bg2ScrollX,x
    beq @loc_C27019
    sta a:bg2ScrollX,x
    jsr SetupObj_SetAnimation
@loc_C27019:
    rts

sub_C2701A:
    lda a:tileAnimVram,x
    .a16
    bit #$0001
    beq @loc_C2703A
    lda a:tileAnim2Count,y
    beq @loc_C2703A
    lda a:tileAnim2Count,x
    cmp #$0133
    beq sub_C27081
    sec
    sbc #$00FA
    bmi @loc_C2703A
    asl a
    tax
    jmp (.loword(data_C2703B),x)
@loc_C2703A:
    rts

data_C2703B:
    .addr .loword(sub_C27041)
    .addr .loword(sub_C27041)
    .addr .loword(sub_C27081)

sub_C27041:
    ldx z:<setupCurObject
    lda a:bg1ScrollY,x
    tax
    phx
    lda f:data_C270A3,x
    .a16
    and #$00FF
    .i16
    ldx #$0006
    jsr Setup_SetPaletteRow
    plx
    phx
    lda f:data_C270A7,x
    and #$00FF
    ldx #$0007
    jsr Setup_SetPaletteRow
    plx
    lda f:data_C270AB,x
    and #$00FF
    ldx #$000D
    jsr Setup_SetPaletteRow
    ldx z:<setupCurObject
    inc a:bg1ScrollY,x
    lda a:bg1ScrollY,x
    and #$0003
    sta a:bg1ScrollY,x
    rts

sub_C27081:
    ldx z:<setupCurObject
    lda a:bg1ScrollY,x
    tax
    lda f:data_C270AF,x
    .a16
    and #$00FF
    .i16
    ldx #$000D
    jsr Setup_SetPaletteRow
    ldx z:<setupCurObject
    inc a:bg1ScrollY,x
    lda a:bg1ScrollY,x
    and #$0003
    sta a:bg1ScrollY,x
    rts

data_C270A3:
    .incbin "rom/C270A3.bin", $0, $4

data_C270A7:
    .incbin "rom/C270A3.bin", $4, $4

data_C270AB:
    .incbin "rom/C270A3.bin", $8, $4

data_C270AF:
    .incbin "rom/C270A3.bin", $C, $16

sub_C270C5:
    jsr sub_C27303
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:ram_7E0004,y
    sta z:$97
    lda a:ram_7E0002,y
    sta z:$95
    sec
    sbc a:ram_7E002B,x
    bpl @loc_C270F9
    lda a:ram_7E0032,x
    sec
    sbc z:$97
    sta z:$99
    bmi @loc_C270F5
    cmp #$0020
    bcs @loc_C270F5
    lda #$EB6F
    rts
@loc_C270F5:
    lda #$EB73
    rts
@loc_C270F9:
    lda a:ram_7E0032,x
    sec
    sbc z:$97
    sta z:$99
    bmi @loc_C2710C
    cmp #$0020
    bcs @loc_C2710C
    lda #$EB6D
    rts
@loc_C2710C:
    lda #$EB71
    rts

sub_C27110:
    jsr sub_C27303
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sty z:$95
    lda a:joypadHeld,x
    asl a
    tax
    jmp (.loword(data_C27127),x)

data_C27127:
    .addr .loword(sub_C2712D)
    .addr .loword(sub_C27172)
    .addr .loword(sub_C271F3)

sub_C2712D:
    ldx z:$87
    lda a:ram_7E0032,x
    sec
    sbc a:ram_7E0004,y
    bmi @loc_C27151
    .a16
    cmp #$0020
    bcs @loc_C27151
    lda a:ram_7E002B,x
    cmp a:ram_7E0002,y
    bcs @loc_C2714B
    lda f:data_DCE4F9
    clc
    rts
@loc_C2714B:
    lda f:data_DCE4FB
    clc
    rts
@loc_C27151:
    lda a:ram_7E01B0,x
    and #$00FF
    bne @loc_C2715E
    lda #$EB99
    clc
    rts
@loc_C2715E:
    lda a:ram_7E002B,x
    cmp a:ram_7E0002,y
    bcs @loc_C2716C
    lda f:data_DCE4FD
    clc
    rts
@loc_C2716C:
    lda f:data_DCE4FF
    clc
    rts

sub_C27172:
    ldx z:$87
    lda a:ram_7E0032,x
    sec
    sbc a:ram_7E0004,y
    bmi @loc_C271A6
    .a16
    cmp #$0020
    bcs @loc_C271A6
    lda a:ram_7E002B,x
    cmp a:ram_7E0002,y
    bcs @loc_C27198
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE501,x
    clc
    rts
@loc_C27198:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE507,x
    clc
    rts
@loc_C271A6:
    lda a:ram_7E01B0,x
    and #$00FF
    bne @loc_C271B3
    lda #$EB99
    clc
    rts
@loc_C271B3:
    lda a:ram_7E002B,x
    cmp a:ram_7E0002,y
    bcs @loc_C271D7
    jsr SetupObj_GetDamageLevel
    cmp #$0002
    bcc @loc_C271D1
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE50D,x
    clc
    rts
@loc_C271D1:
    lda f:data_DCE50D
    clc
    rts
@loc_C271D7:
    jsr SetupObj_GetDamageLevel
    cmp #$0002
    bcc @loc_C271ED
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE511,x
    clc
    rts
@loc_C271ED:
    lda f:data_DCE511
    clc
    rts

sub_C271F3:
    ldx z:$87
    lda a:ram_7E0032,x
    sec
    sbc a:ram_7E0004,y
    bmi @loc_C27227
    .a16
    cmp #$0020
    bcs @loc_C27227
    lda a:ram_7E002B,x
    cmp a:ram_7E0002,y
    bcs @loc_C27219
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE515,x
    clc
    rts
@loc_C27219:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE519,x
    clc
    rts
@loc_C27227:
    lda a:ram_7E01B1,x
    bit #$0040
    bne @loc_C27234
    lda #$EB9B
    clc
    rts
@loc_C27234:
    lda a:ram_7E01B0,x
    and #$00FF
    bne @loc_C27241
    lda #$EB99
    clc
    rts
@loc_C27241:
    lda a:ram_7E002B,x
    cmp a:ram_7E0002,y
    bcs @loc_C2725D
    jsr SetupObj_GetDamageLevel
    cmp #$0002
    bcc @loc_C27257
    lda f:data_DCE51F
    clc
    rts
@loc_C27257:
    lda f:data_DCE51D
    clc
    rts
@loc_C2725D:
    jsr SetupObj_GetDamageLevel
    cmp #$0002
    bcc @loc_C2726B
    lda f:data_DCE523
    clc
    rts
@loc_C2726B:
    lda f:data_DCE521
    clc
    rts

sub_C27271:
    rts

sub_C27272:
    rts

sub_C27273:
    .i16
    ldx #$000F
    .a16
    lda #$0058
    jsr Setup_SetPaletteRow
    rts

sub_C2727D:
    ldx z:$87
    lda a:ram_7E0060,x
    .a16
    and #$00FF
    bne @loc_C272BF
    inc a:ram_7E0094,x
    lda #$010A
    jsr SetupObj_SetAnimation
    lda a:ram_7E007E,x
    bne @loc_C272A0
    lda a:ram_7E0098,x
    and #$FB3F
    sta a:ram_7E0098,x
    bra @loc_C272AC
@loc_C272A0:
    lda a:ram_7E0098,x
    and #$FB3F
    ora #$0040
    sta a:ram_7E0098,x
@loc_C272AC:
    sep #$20
    .a8
    lda a:ram_7E0019,x
    sta a:ram_7E0018,x
    stz a:ram_7E0019,x
    stz a:ram_7E001A,x
    rep #$20
    .a16
    jsr SetupObj_StartDeath
@loc_C272BF:
    clc
    rts

sub_C272C1:
    ldx z:$87
    lda a:tileAnimVram,x
    .a16
    cmp #$0018
    bne @loc_C272DC
    lda #$07F8
    jsr SetupObj_TriggerEvent
    ldx z:$87
    jsl sub_C0006F
    ldx z:$87
    lda a:tileAnimVram,x
@loc_C272DC:
    cmp #$0030
    bcs @loc_C272EE
    and #$0003
    bne @loc_C272E9
    jsr SetupObj_SpawnAtRandomOffset
@loc_C272E9:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@loc_C272EE:
    stz a:column2Vram+1,x
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
    lda #$8A00
    jsr Setup_RunAnimCommand
    clc
    rts

sub_C272FF:
    jsr SetupObj_DeathFadeWithCall
    rts

sub_C27303:
    lda a:ram_7E0032,x
    sta z:$95
    .a16
    lda #$07FF
    sta z:$97
    stz z:$99
    .i16
    ldy #$0000
@loc_C27312:
    tya
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:ram_7E0000,x
    and #$00FF
    cmp #$0001
    bne @loc_C2733D
    lda a:ram_7E0190,x
    bmi @loc_C2733D
    lda a:ram_7E0004,x
    sec
    sbc z:$95
    bpl @loc_C27335
    eor z:$C7
    inc a
@loc_C27335:
    cmp z:$97
    bcs @loc_C2733D
    sta z:$97
    sty z:$99
@loc_C2733D:
    iny
    cpy #$0003
    bcc @loc_C27312
    ldx z:$87
    lda z:$99
    sta a:cameraX1+1,x
    rts

sub_C2734B:
    ldx z:$87
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:ram_7E0032,x
    sec
    sbc a:ram_7E0004,y
    bmi @loc_C27365
    cmp #$0020
    bcc @loc_C27386
@loc_C27365:
    lda a:ram_7E0004,y
    sec
    sbc a:ram_7E0032,x
    bmi @loc_C27376
    lda #$0002
    sta a:bg3ScrollY,x
    bra @loc_C2737C
@loc_C27376:
    lda #$FFFE
    sta a:bg3ScrollY,x
@loc_C2737C:
    lda z:$C5
    jsr SetupObj_StepWithSlide
    stz a:bg3ScrollY,x
    clc
    rts
@loc_C27386:
    sec
    rts

sub_C27388:
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:ram_7E0002,y
    sec
    sbc a:ram_7E002B,x
    bpl @loc_C2739E
    eor z:$C7
    inc a
@loc_C2739E:
    cmp #$0040
    bcc @loc_C273A5
    clc
    rts
@loc_C273A5:
    sec
    rts

sub_C273A7:
    lda z:$C5
    jsr SetupObj_StepWithSlide
    rts

sub_C273AD:
    lda a:ram_7E0032,x
    sta a:ram_7E035C
    stz a:ram_7E0358
    rts

sub_C273B7:
    lda a:ram_7E0358
    jsr Math_Sin
    sta z:$46
    .a16
    lda #$0020
    sta z:$4E
    jsr Math_MultiplySigned16
    ldx z:$87
    lda z:$57
    clc
    adc a:ram_7E035C
    sec
    sbc a:ram_7E0032,x
    sta a:bg3ScrollY,x
    lda z:$C5
    jsr SetupObj_StepWithSlide
    lda a:ram_7E0358
    clc
    adc #$0020
    sta a:ram_7E0358
    rts

sub_C273E6:
    lda a:ram_7E002B,x
    sta z:$95
    lda a:ram_7E0032,x
    sta z:$97
    lda a:cameraX1+1,x
    sta z:$9D
    stx z:$9F
    .a16
    lda #$001E
    sta z:$99
    lda #$0004
    sta z:$A1
    lda #$FFFC
    sta z:$A3
    lda a:ram_7E0098,x
    bit #$0040
    beq @loc_C2741C
    lda z:$99
    eor z:$C7
    inc a
    sta z:$99
    lda z:$A1
    eor z:$C7
    inc a
    sta z:$A1
@loc_C2741C:
    lda #$FFD8
    sta z:$9B
    .i16
    ldy #$B801
    ldx #.loword(sub_C27456)
    jsr SetupObj_Allocate
    bcs @loc_C27453
    lda z:$95
    clc
    adc z:$99
    sta a:ram_7E002B,x
    lda z:$97
    clc
    adc z:$9B
    sta a:ram_7E0032,x
    lda z:$9D
    sta a:cameraX1+1,x
    lda z:$A1
    sta a:ram_7E003C,x
    lda z:$A3
    sta a:bg3ScrollY,x
    lda z:$9F
    sta a:bg1ScrollX,x
    jsr sub_C27273
@loc_C27453:
    ldx z:$87
    rts

sub_C27456:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C2745E),x)

data_C2745E:
    .addr .loword(sub_C27464)
    .addr .loword(sub_C27480)
    .addr .loword(sub_C274EE)

sub_C27464:
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    .a16
    lda #$0104
    jsr SetupObj_SetAnimation
    stz a:bg1ScrollY,x
    lda #$0001
    sta a:ram_7E0000,x
    lda #.loword(SetupObj_MoveAndTestMap)
    sta a:tileAnimFlags,x
    clc
    rts

sub_C27480:
    ldx z:<setupCurObject
    lda a:cameraX1+1,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:cameraY1+1,x
    .a16
    lda #$0004
    sta z:<ram_7E021A
    lda #$DC00
    sta z:<(setupCallVector+1)
    lda #$E545
    sta z:<setupCallVector
    jsr SetupObj_AccelerateInDirection
    lda a:ram_7E003C,x
    sta z:<ram_7E0246
    lda a:bg3ScrollY,x
    sta z:<ram_7E024E
    stz z:<ram_7E0256
    stz z:<ram_7E025E
    jsr Math_Direction8
    asl a
    tax
    lda f:data_DCE535,x
    sta z:<ram_7E0297
    lda f:data_DCE525,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    lda a:ram_7E0098,x
    and #$FF3F
    ora z:<ram_7E0297
    sta a:ram_7E0098,x
    lda a:ram_7E0032,x
    sta a:tsShadow,x
    jsr SetupObj_TestShotDone
    bcs @loc_C274D8
    rts
@loc_C274D8:
    lda #$015C
    jsr SetupObj_SetAnimation
    lda #$0027
    jsr Setup_UnpackEntryToRam
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    stz a:tileAnimFlags,x
    clc
    rts

sub_C274EE:
    ldx z:<setupCurObject
    lda a:ram_7E009E,x
    bne @loc_C274F7
    sec
    rts
@loc_C274F7:
    clc
    rts

sub_C274F9:
    jsr SetupObj_SelectFrameBankC7
    lda a:ram_7E002B,x
    sta a:ram_7E0358
    lda a:ram_7E0032,x
    sta a:ram_7E035C
    .a16
    lda #$0002
    sta a:ram_7E001E,x
    sta a:ram_7E000B,x
    stz a:ram_7E0066,x
    .i16
    ldy #$1801
    ldx #$77A7
    jsr SetupObj_Allocate
    lda z:$87
    sta a:bg1ScrollX,x
    lda #$0000
    sta a:bg1ScrollY,x
    lda #$0001
    sta a:bg2ScrollX,x
    stx z:$95
    ldy #$1801
    ldx #$77A7
    jsr SetupObj_Allocate
    lda z:$95
    sta a:bg1ScrollX,x
    lda #$00CC
    sta a:bg1ScrollY,x
    lda #$0002
    sta a:bg2ScrollX,x
    stx z:$95
    ldy #$3801
    ldx #$77A7
    jsr SetupObj_Allocate
    lda z:$95
    sta a:bg1ScrollX,x
    lda #$0198
    sta a:bg1ScrollY,x
    lda #$0004
    sta a:bg2ScrollX,x
    stx z:$95
    ldy #$3801
    ldx #$77A7
    jsr SetupObj_Allocate
    lda z:$95
    sta a:bg1ScrollX,x
    lda #$0264
    sta a:bg1ScrollY,x
    lda #$0008
    sta a:bg2ScrollX,x
    stx z:$95
    ldy #$3801
    ldx #$77A7
    jsr SetupObj_Allocate
    lda z:$95
    sta a:bg1ScrollX,x
    lda #$0330
    sta a:bg1ScrollY,x
    lda #$0008
    sta a:bg2ScrollX,x
    stx z:$95
    ldx z:$87
    lda a:joypadHeld,x
    bne @loc_C275C3
    ldy #$3801
    ldx #$77A7
    jsr SetupObj_Allocate
    lda z:$95
    sta a:bg1ScrollX,x
    lda #$03FC
    sta a:bg1ScrollY,x
    lda #$0008
    sta a:bg2ScrollX,x
    stx z:$95
@loc_C275C3:
    ldy #$3801
    ldx #.loword(sub_C277BF)
    jsr SetupObj_Allocate
    lda z:$95
    sta a:bg1ScrollX,x
    lda #$04C8
    sta a:bg1ScrollY,x
    lda #$0008
    sta a:bg2ScrollX,x
    stz a:joypadHeld,x
    stx z:$95
    ldy #$3801
    ldx #.loword(sub_C277BF)
    jsr SetupObj_Allocate
    lda z:$95
    sta a:bg1ScrollX,x
    lda #$0594
    sta a:bg1ScrollY,x
    lda #$0008
    sta a:bg2ScrollX,x
    lda #$0001
    sta a:joypadHeld,x
    stx z:$95
    rts

sub_C27605:
    .a16
    lda #$0003
    jsr SetupRng_Range
    bne @loc_C27619
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE56F,x
    rts
@loc_C27619:
    jsr SetupObj_FindNearestCharacter
    ldx z:$87
    sta a:cameraX1+1,x
    jsr SetupObj_GetDirection4ToTarget
    lda z:$6A
    sta z:$95
    ldx z:$87
    sec
    sbc a:cameraY1+1,x
    bpl @loc_C27633
    eor z:$C7
    inc a
@loc_C27633:
    cmp #$0002
    bne @loc_C27652
    lda #$0001
    jsr SetupRng_Range
    bne @loc_C2764A
    lda z:$95
    inc a
    and #$0003
    sta z:$95
    bra @loc_C27652
@loc_C2764A:
    lda z:$95
    dec a
    and #$0003
    sta z:$95
@loc_C27652:
    lda z:$95
    ldx z:$87
    sta a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE567,x
    clc
    rts

sub_C27661:
    jsr SetupObj_FindNearestCharacter
    ldx z:$87
    sta a:cameraX1+1,x
    jsr SetupObj_GetDirection4ToTarget
    lda z:$6A
    ldx z:$87
    sta a:cameraY1+1,x
    lda a:joypadHeld,x
    bne @loc_C276AD
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0003
    bcs @loc_C2768E
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE585,x
    clc
    rts
@loc_C2768E:
    cmp #$0006
    bcc @loc_C276A0
    lda #$0007
    jsr SetupRng_Range
    bne @loc_C276A0
    lda #$ED63
    clc
    rts
@loc_C276A0:
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE577,x
    clc
    rts
@loc_C276AD:
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0003
    bcs @loc_C276C3
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE58D,x
    clc
    rts
@loc_C276C3:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE57F,x
    clc
    rts

sub_C276D1:
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_C276DB,x
    rts

data_C276DB:
    .incbin "rom/C276DB.bin"

sub_C27716:
    jsr sub_C2773E
    lda a:ram_7E007E,x
    clc
    .a16
    adc #$0020
    sta a:ram_7E007E,x
    jsr sub_C27753
    jsr sub_C2776F
    rts

sub_C2772A:
    jsr sub_C2773E
    lda a:ram_7E007E,x
    clc
    .a16
    adc #$0020
    sta a:ram_7E007E,x
    jsr sub_C27753
    jsr sub_C2778B
    rts

sub_C2773E:
    lda a:ram_7E0358
    clc
    adc a:ram_7E003C,x
    sta a:ram_7E0358
    lda a:ram_7E035C
    clc
    adc a:bg3ScrollY,x
    sta a:ram_7E035C
    rts

sub_C27753:
    lda a:ram_7E007E,x
    jsr Math_Sin
    sta z:$46
    .a16
    lda #$0008
    sta z:$4E
    jsr Math_MultiplySigned16
    ldx z:$87
    lda z:$57
    clc
    adc a:ram_7E0358
    sta a:ram_7E002B,x
    rts

sub_C2776F:
    lda a:ram_7E007E,x
    jsr Math_Sin
    sta z:$46
    .a16
    lda #$0008
    sta z:$4E
    jsr Math_MultiplySigned16
    ldx z:$87
    lda a:ram_7E035C
    clc
    adc z:$57
    sta a:ram_7E0032,x
    rts

sub_C2778B:
    lda a:ram_7E007E,x
    jsr Math_Sin
    sta z:$46
    .a16
    lda #$0008
    sta z:$4E
    jsr Math_MultiplySigned16
    ldx z:$87
    lda a:ram_7E035C
    sec
    sbc z:$57
    sta a:ram_7E0032,x
    rts

sub_C277A7:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C277AF),x)

data_C277AF:
    .byte $D7, $77, $31, $78, $86, $78, $86, $78, $86, $78, $86, $78, $86, $78, $9C, $78

sub_C277BF:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C277C7),x)

data_C277C7:
    .addr .loword(sub_C27802)
    .addr .loword(sub_C2785D)
    .addr .loword(sub_C27886)
    .addr .loword(sub_C27886)
    .addr .loword(sub_C27886)
    .addr .loword(sub_C27886)
    .addr .loword(sub_C27886)
    .addr .loword(sub_C2789C)
    .addr .loword(sub_C287A6)
    .incbin "rom/C277D9.bin"
