; object/object_c28817.s
; C2:8817-C2:A000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export sub_C28817, sub_C28883, sub_C289D1, sub_C28A91, sub_C28F20, sub_C28F33

sub_C28817:
    ldx z:<setupCurObject
    lda a:ram_7E0060,x
    .a16
    and #$00FF
    bne @loc_C28827
    inc a:ram_7E0094,x
    jsr SetupObj_StartDeath
@loc_C28827:
    clc
    rts

sub_C28829:
    ldx z:$87
    lda a:tileAnimVram,x
    .a16
    cmp #$0018
    bne @loc_C2883C
    jsl sub_C0006F
    ldx z:$87
    lda a:tileAnimVram,x
@loc_C2883C:
    cmp #$0030
    bcs @loc_C2884E
    and #$0003
    bne @loc_C28849
    jsr SetupObj_SpawnAtRandomWithPalette
@loc_C28849:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@loc_C2884E:
    stz a:column2Vram+1,x
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
    lda #$8A00
    jsr Setup_RunAnimCommand
    clc
    rts

sub_C2885F:
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    .a16
    bit #$0080
    bne @loc_C28881
    lda a:dialogueRequests
    bit #$0020
    bne @loc_C28881
    ldx z:$87
    lda a:ram_7E0072,x
    beq @loc_C2887F
    jsr SetupObj_TriggerEvent
@loc_C2887F:
    sec
    rts
@loc_C28881:
    clc
    rts

sub_C28883:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C2888B),x)

data_C2888B:
    .addr .loword(sub_C28891)
    .addr .loword(sub_C288D0)
    .addr .loword(sub_C28997)

sub_C28891:
    ldx z:<setupCurObject
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    inc a:ram_7E0094,x
    lda #$010F
    jsr SetupObj_SetAnimation
    stz a:bg1ScrollX,x
    stz a:bg1ScrollY,x
    lda a:mapHeaderFlags,x
    sta a:bg2ScrollX,x
    lda #$0030
    sta a:setupMode7Matrix+8
    lda #$0020
    sta a:setupMode7Matrix+10
    lda #$0030
    sta a:setupMode7Matrix+8
    lda #$0020
    sta a:setupMode7Matrix+10
    sep #$20
    .a8
    lda #$C0
    sta f:M7SEL
    rep #$20
    .a16

sub_C288D0:
    ldx z:<setupCurObject
    ldy a:bg2ScrollY,x
    lda a:ram_7E002B,y
    sta a:ram_7E002B,x
    lda a:ram_7E0032,y
    sec
    .a16
    sbc #$0010
    sta a:ram_7E0032,x
    jsr sub_C28999
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    jsr Math_Sin
    sta z:<ram_7E0246
    ldx z:<setupCurObject
    ldy a:bg2ScrollY,x
    lda a:bg1ScrollY,y
    bne @loc_C2890B
    lda a:bg1ScrollX,x
    clc
    adc #$0040
    sta a:bg1ScrollX,x
    lda #$001E
    bra @loc_C28918
@loc_C2890B:
    lda a:bg1ScrollX,x
    clc
    adc #$0100
    sta a:bg1ScrollX,x
    lda #$000F
@loc_C28918:
    sta z:<ram_7E024E
    jsr Math_DivideSigned16
    ldx z:<setupCurObject
    lda z:<ram_7E0256
    clc
    adc a:bg2ScrollX,x
    sta z:<ram_7E0295
    ldx z:<setupCurObject
    lda a:bg1ScrollY,x
    jsr Math_Sin
    sta z:<ram_7E0297
    ldx z:<setupCurObject
    lda a:bg1ScrollY,x
    jsr Math_Cos
    sta z:<ram_7E0299
    lda z:<ram_7E0299
    sta z:<ram_7E0246
    lda z:<ram_7E0295
    sta z:<ram_7E024E
    jsr Math_MultiplySigned16
    lda z:<ram_7E0257
    sta z:<ram_7E029B
    lda z:<ram_7E0297
    sta z:<ram_7E0246
    lda z:<ram_7E0295
    sta z:<ram_7E024E
    jsr Math_MultiplySigned16
    lda z:<ram_7E0257
    sta z:<ram_7E029D
    lda z:<ram_7E0297
    eor z:<setupAllOnes
    inc a
    sta z:<ram_7E0246
    lda z:<ram_7E0295
    sta z:<ram_7E024E
    jsr Math_MultiplySigned16
    lda z:<ram_7E0257
    sta z:<ram_7E029F
    lda z:<ram_7E029B
    sta a:setupMode7Matrix
    lda z:<ram_7E029D
    sta a:setupMode7Matrix+2
    lda z:<ram_7E029F
    sta a:setupMode7Matrix+4
    lda z:<ram_7E029B
    sta a:setupMode7Matrix+6
    ldx z:<setupCurObject
    ldy a:bg2ScrollY,x
    lda a:ram_7E0094,y
    cmp #$0006
    bne @loc_C28995
    inc a:ram_7E0094,x
    lda #$017B
    jsr SetupObj_SetAnimation
@loc_C28995:
    clc
    rts

sub_C28997:
    sec
    rts

sub_C28999:
    lda a:joypadHeld,x
    asl a
    tax
    jmp (.loword(data_C289A1),x)

data_C289A1:
    .addr .loword(sub_C289A5)
    .addr .loword(sub_C289BA)

sub_C289A5:
    ldx z:<setupCurObject
    lda a:bg2ScrollX,x
    cmp a:mapHeaderFlags,x
    bcs @loc_C289B3
    inc a:bg2ScrollX,x
    rts
@loc_C289B3:
    lda a:mapHeaderFlags,x
    sta a:bg2ScrollX,x
    rts

sub_C289BA:
    ldx z:<setupCurObject
    lda a:bg2ScrollX,x
    cmp a:mapHeaderFlags,x
    beq @loc_C289CA
    bcc @loc_C289CA
    dec a:bg2ScrollX,x
    rts
@loc_C289CA:
    lda a:mapHeaderFlags,x
    sta a:bg2ScrollX,x
    rts

sub_C289D1:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C289D9),x)

data_C289D9:
    .addr .loword(sub_C289E1)
    .addr .loword(sub_C289F2)
    .addr .loword(sub_C28A19)
    .addr .loword(sub_C28A53)

sub_C289E1:
    ldx z:<setupCurObject
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    inc a:ram_7E0094,x
    lda #$010C
    jsr SetupObj_SetAnimation

sub_C289F2:
    ldx z:<setupCurObject
    lda a:ram_7E009E,x
    bne @loc_C28A17
    inc a:ram_7E0094,x
    .a16
    lda #$010D
    jsr SetupObj_SetAnimation
    lda #$0010
    sta a:ram_7E0066,x
    lda #$001E
    sta a:layer2PixelHeight,x
    sta a:bg2ScrollX,x
    lda #.loword(SetupObj_MoveAndTestMap)
    sta a:tileAnimFlags,x
@loc_C28A17:
    clc
    rts

sub_C28A19:
    ldx z:<setupCurObject
    lda a:layer2PixelHeight,x
    bpl @loc_C28A34
    lda a:bg2ScrollX,x
    bmi @loc_C28A34
    ldy a:bg1ScrollY,x
    lda a:ram_7E0002,y
    sta a:ram_7E002B,x
    lda a:ram_7E0004,y
    sta a:ram_7E0032,x
@loc_C28A34:
    lda a:layer2PixelHeight,x
    sta a:bg2ScrollX,x
    lda a:ram_7E0066,x
    bne @loc_C28A51
    inc a:ram_7E0094,x
    .a16
    lda #$010E
    jsr SetupObj_SetAnimation
    stz a:ram_7E0066,x
    stz a:tileAnimFlags,x
    stz a:bg2ScrollX,x
@loc_C28A51:
    clc
    rts

sub_C28A53:
    ldx z:<setupCurObject
    lda a:bg2ScrollX,x
    bne @loc_C28A66
    jsr SetupObj_TestShotDone
    bcc @loc_C28A66
    ldx z:<setupCurObject
    lda z:<setupAllOnes
    sta a:bg2ScrollX,x
@loc_C28A66:
    ldx z:<setupCurObject
    lda a:ram_7E009E,x
    bne @loc_C28A6F
    sec
    rts
@loc_C28A6F:
    clc
    rts
    .incbin "rom/C28A71.bin"

sub_C28A91:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C28A99),x)

data_C28A99:
    .addr .loword(sub_C28A9D)
    .addr .loword(sub_C28AC6)

sub_C28A9D:
    ldx z:<setupCurObject
    .a16
    lda #$00C0
    sta a:ram_7E002B,x
    lda #$00C0
    sta a:ram_7E0032,x
    inc a:ram_7E0094,x
    lda #$0001
    sta a:ram_7E0000,x
    lda #$0173
    jsr SetupObj_SetAnimation
    stz a:bg1ScrollX,x
    lda #$0008
    sta a:ram_7E0070,x
    stz a:tsShadow,x

sub_C28AC6:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$0002
    bcc @loc_C28AF4
    lda a:bg1ScrollX,x
    tax
    lda f:data_C28AF6,x
    and #$00FF
    .i16
    ldx #$000E
    jsr Setup_SetPaletteRow
    ldx z:<setupCurObject
    stz a:tileAnimVram,x
    inc a:bg1ScrollX,x
    lda a:bg1ScrollX,x
    cmp #$0006
    bcc @loc_C28AF4
    stz a:bg1ScrollX,x
@loc_C28AF4:
    clc
    rts

data_C28AF6:
    .byte $7E, $7F, $80, $81, $80, $7F, $A9, $60, $00, $9D

sub_C28B00:
    ror z:$00
    sta a:ram_7E035A
    stz a:ram_7E0358
    stz a:ram_7E035C
    stz a:ram_7E007E,x
    .a16
    lda #$0020
    sta a:row2Vram+1,x
    .i16
    ldy #$3901
    ldx #.loword(sub_C28DCA)
    jsr SetupObj_Allocate
    lda z:$87
    sta a:bg1ScrollX,x
    ldy #$2909
    ldx #.loword(sub_C28E38)
    jsr SetupObj_Allocate
    lda z:$87
    sta a:bg1ScrollX,x
    rts

sub_C28B31:
    lda a:joypadHeld,x
    asl a
    tax
    jmp (.loword(data_C28B39),x)

data_C28B39:
    .addr .loword(sub_C28B3F)
    .addr .loword(sub_C28B85)
    .addr .loword(sub_C28BCD)

sub_C28B3F:
    jsr SetupObj_FindNearestCharacter
    sta a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:ram_7E0032,x
    sec
    sbc a:ram_7E0004,y
    bpl @loc_C28B58
    eor z:$C7
    inc a
@loc_C28B58:
    cmp #$0050
    bcc @loc_C28B61
    lda #$F032
    rts
@loc_C28B61:
    lda a:ram_7E002B,x
    sec
    sbc a:ram_7E0002,y
    bpl @loc_C28B6D
    eor z:$C7
    inc a
@loc_C28B6D:
    cmp #$0020
    bcc @loc_C28B76
    lda #$F034
    rts
@loc_C28B76:
    jsr sub_C28BF7
    bcs @loc_C28B84
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE5B5,x
@loc_C28B84:
    rts

sub_C28B85:
    jsr SetupObj_FindNearestCharacter
    sta a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:ram_7E002B,x
    sec
    sbc a:ram_7E0002,y
    bpl @loc_C28B9E
    eor z:$C7
    inc a
@loc_C28B9E:
    cmp #$0050
    bcc @loc_C28BA7
    lda #$F032
    rts
@loc_C28BA7:
    lda a:ram_7E0032,x
    sec
    sbc a:ram_7E0004,y
    bpl @loc_C28BB3
    eor z:$C7
    inc a
@loc_C28BB3:
    cmp #$0020
    bcc @loc_C28BBC
    lda #$F036
    rts
@loc_C28BBC:
    ldx z:$87
    jsr sub_C28BF7
    bcs @loc_C28BCC
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE5B5,x
@loc_C28BCC:
    rts

sub_C28BCD:
    jsr SetupObj_FindNearestCharacter
    sta a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0005
    bcc @loc_C28BDF
    lda #$F032
    rts
@loc_C28BDF:
    cmp #$0002
    bcc @loc_C28BE8
    lda #$F038
    rts
@loc_C28BE8:
    jsr sub_C28BF7
    bcs @loc_C28BF6
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE5B5,x
@loc_C28BF6:
    rts

sub_C28BF7:
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:ram_7E002B,x
    sec
    sbc a:ram_7E0002,y
    bpl @loc_C28C0E
    lda z:$C5
    bra @loc_C28C11
@loc_C28C0E:
    lda #$0001
@loc_C28C11:
    cmp a:ram_7E007E,x
    beq @loc_C28C1E
    sta a:ram_7E007E,x
    lda #$F030
    sec
    rts
@loc_C28C1E:
    clc
    rts

sub_C28C20:
    lda a:joypadHeld,x
    asl a
    tax
    jmp (.loword(data_C28C28),x)

data_C28C28:
    .addr .loword(sub_C28C2E)
    .addr .loword(sub_C28C69)
    .addr .loword(sub_C28CB1)

sub_C28C2E:
    ldx z:$87
    jsr SetupObj_TargetNearestDir8
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0006
    bcs @loc_C28C67
    lda a:cameraY1+1,x
    cmp #$0001
    bcc @loc_C28C59
    cmp #$0004
    bcs @loc_C28C59
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE5D7,x
    clc
    rts
@loc_C28C59:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE5C5,x
    clc
    rts
@loc_C28C67:
    sec
    rts

sub_C28C69:
    ldx z:$87
    jsr SetupObj_TargetNearestDir8
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcs @loc_C28CAF
    lda a:cameraY1+1,x
    cmp #$0001
    bcc @loc_C28CA1
    cmp #$0004
    bcs @loc_C28CA1
    lda a:ram_7E0066,x
    cmp #$0080
    bcs @loc_C28C9C
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE5D7,x
    clc
    rts
@loc_C28C9C:
    lda #$F052
    clc
    rts
@loc_C28CA1:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE5CB,x
    clc
    rts
@loc_C28CAF:
    sec
    rts

sub_C28CB1:
    ldx z:$87
    jsr SetupObj_TargetNearestDir8
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcs @loc_C28CF7
    lda a:cameraY1+1,x
    cmp #$0001
    bcc @loc_C28CE9
    cmp #$0004
    bcs @loc_C28CE9
    lda a:ram_7E0066,x
    cmp #$0080
    bcs @loc_C28CE4
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE5D7,x
    clc
    rts
@loc_C28CE4:
    lda #$F052
    clc
    rts
@loc_C28CE9:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE5D1,x
    clc
    rts
@loc_C28CF7:
    sec
    rts

sub_C28CF9:
    rts

sub_C28CFA:
    rts

sub_C28CFB:
    lda a:ram_7E035C
    clc
    .a16
    adc #$0008
    sta a:ram_7E035C
    jsr Math_Sin
    sta z:$46
    lda #$0010
    sta z:$4E
    jsr Math_MultiplySigned16
    ldx z:$87
    lda z:$55
    and #$FF00
    clc
    adc a:ram_7E0358
    sta a:ram_7E0064,x
    lda z:$57
    adc a:ram_7E035A
    sta a:ram_7E0066,x
    rts

sub_C28D29:
    .a16
    lda #$0002
    sta z:$1A
    lda #$DC00
    sta z:$0D
    lda #$E5DB
    sta z:$0C
    jsr SetupObj_AccelerateInDirection
    jsr sub_C28CFB
    jsr SetupObj_MoveAndTestMap
    rts

sub_C28D42:
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:ram_7E002B,x
    cmp a:ram_7E0002,y
    bcc @loc_C28D5B
    lda #$FFFE
    sta a:ram_7E003C,x
    rts
@loc_C28D5B:
    lda #$0002
    sta a:ram_7E003C,x
    rts

sub_C28D62:
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:ram_7E0032,x
    cmp a:ram_7E0004,y
    bcc @loc_C28D7B
    lda #$FFFE
    sta a:bg3ScrollY,x
    rts
@loc_C28D7B:
    lda #$0002
    sta a:bg3ScrollY,x
    rts

sub_C28D82:
    jsr sub_C28CFB
    jsr SetupObj_MoveSubpixelWithCollision
    rts

sub_C28D89:
    ldx z:$87
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:ram_7E002B,x
    sec
    sbc a:ram_7E0002,y
    bpl @loc_C28DA1
    eor z:$C7
    inc a
@loc_C28DA1:
    cmp #$0030
    rts

sub_C28DA5:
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
    bpl @loc_C28DBD
    eor z:$C7
    inc a
@loc_C28DBD:
    cmp #$0030
    rts

sub_C28DC1:
    jsr sub_C28D89
    bcs @loc_C28DC9
    jsr sub_C28DA5
@loc_C28DC9:
    rts

sub_C28DCA:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C28DD2),x)

data_C28DD2:
    .addr .loword(sub_C28DD6)
    .addr .loword(sub_C28DF0)

sub_C28DD6:
    ldx z:<setupCurObject
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    lda #$0157
    jsr SetupObj_SetAnimation
    inc a:ram_7E0094,x
    lda #.loword(sub_C28E1A)
    sta a:tileAnimFlags,x
    stz a:bg1ScrollY,x

sub_C28DF0:
    ldx z:<setupCurObject
    jsr SetupObj_RegisterHitForParent
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:ram_7E0094,y
    .a16
    cmp #$0006
    bcs @loc_C28E19
    lda a:ram_7E007A,y
    asl a
    tax
    lda f:data_C28EB0,x
    ldx z:<setupCurObject
    cmp a:bg1ScrollY,x
    beq @loc_C28E18
    sta a:bg1ScrollY,x
    jsr SetupObj_SetAnimation
@loc_C28E18:
    clc
@loc_C28E19:
    rts

sub_C28E1A:
    ldy a:bg1ScrollX,x
    lda a:ram_7E002B,y
    clc
    .a16
    adc #$0008
    sta a:ram_7E002B,x
    lda a:ram_7E0032,y
    clc
    adc #$0038
    sta a:ram_7E0032,x
    lda a:ram_7E0066,y
    sta a:ram_7E0066,x
    rts

sub_C28E38:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C28E40),x)

data_C28E40:
    .addr .loword(sub_C28E46)
    .addr .loword(sub_C28E60)
    .addr .loword(sub_C28E90)

sub_C28E46:
    ldx z:<setupCurObject
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    lda #$015A
    jsr SetupObj_SetAnimation
    inc a:ram_7E0094,x
    lda #.loword(sub_C28E92)
    sta a:tileAnimFlags,x
    stz a:bg1ScrollY,x

sub_C28E60:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:ram_7E0094,y
    .a16
    cmp #$0006
    bcs @loc_C28E85
    lda a:ram_7E007A,y
    asl a
    tax
    lda f:data_C28EE8,x
    ldx z:<setupCurObject
    cmp a:bg1ScrollY,x
    beq @loc_C28E83
    sta a:bg1ScrollY,x
    jsr SetupObj_SetAnimation
@loc_C28E83:
    clc
    rts
@loc_C28E85:
    inc a:ram_7E0094,x
    lda #$0133
    jsr SetupObj_SetAnimation
    clc
    rts

sub_C28E90:
    sec
    rts

sub_C28E92:
    ldy a:bg1ScrollX,x
    lda a:ram_7E002B,y
    sta a:ram_7E002B,x
    lda a:ram_7E0032,y
    sta a:ram_7E0032,x
    lda a:ram_7E0066,y
    lsr a
    eor z:<setupAllOnes
    inc a
    clc
    adc a:ram_7E0032,x
    sta a:ram_7E0032,x
    rts

data_C28EB0:
    .incbin "rom/C28EB0.bin", $0, $38

data_C28EE8:
    .incbin "rom/C28EB0.bin", $38, $38

sub_C28F20:
    lda a:.loword(actors+1718)
    bne sub_C28F2C
    .a16
    lda #$0019
    jsr Setup_UnpackEntryToVramHigh
    rts

sub_C28F2C:
    .a16
    lda #$0018
    jsr Setup_UnpackEntryToVramHigh
    rts

sub_C28F33:
    .a16
    lda #$6363
    sta a:ram_7E0186,x
    sep #$20
    .a8
    lda #$C0
    sta f:M7SEL
    rep #$20
    .a16
    lda #$0002
    sta a:setupBgUploadMode
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C28F51),x)

data_C28F51:
    .addr .loword(sub_C28F7B)
    .addr .loword(sub_C28FB3)
    .addr .loword(sub_C29027)
    .addr .loword(sub_C2904E)
    .addr .loword(sub_C290AC)
    .addr .loword(sub_C2910E)
    .addr .loword(sub_C2917F)
    .addr .loword(sub_C291A4)
    .addr .loword(sub_C2924B)
    .addr .loword(sub_C292A8)
    .addr .loword(sub_C292F6)
    .addr .loword(sub_C29381)
    .addr .loword(sub_C29463)
    .addr .loword(sub_C29499)
    .addr .loword(sub_C294BE)
    .addr .loword(sub_C29539)
    .addr .loword(sub_C295BD)
    .addr .loword(sub_C2964B)
    .addr .loword(sub_C296A5)
    .addr .loword(sub_C296F8)
    .addr .loword(sub_C2977B)

sub_C28F7B:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    lda #$0008
    sta a:ram_7E0094,x
    lda #$0002
    sta a:ram_7E000B,x
    sep #$20
    .a8
    lda #$C0
    sta f:M7SEL
    rep #$20
    .a16
    jsr sub_C2979F
    .i16
    ldx #.loword(sub_C2986D)
    ldy #$3921
    jsr SetupObj_Allocate
    ldx #.loword(DialogueAnchor_Update)
    ldy #$2A20
    jsr SetupObj_Allocate
    clc
    rts

sub_C28FB3:
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    clc
    .a16
    adc #$0020
    sta a:bg1ScrollX,x
    cmp #$0800
    bcc @loc_C28FE8
    inc a:ram_7E0094,x
    stz a:ram_7E0000,x
    stz a:tileAnimVram,x
    stz a:tileAnimFlags,x
    lda #$0200
    sta a:bg1ScrollX,x
    lda #$0111
    jsr SetupObj_SetAnimation
    lda #$000E
    sta a:setupMode7Matrix+8
    lda #$000A
    sta a:setupMode7Matrix+10
@loc_C28FE8:
    jsr sub_C2979F
    clc
    rts

sub_C28FED:
    lda a:bgModeShadow,x
    clc
    adc a:eventOtherActor,x
    sta a:bgModeShadow,x
    lda a:ram_7E002B,x
    adc a:ram_7E003C,x
    sta a:ram_7E002B,x
    lda a:displaySettingByte,x
    clc
    adc a:bg3ScrollX,x
    sta a:displaySettingByte,x
    lda a:ram_7E0032,x
    adc a:bg3ScrollY,x
    sta a:ram_7E0032,x
    lda a:bg3ScrollX,x
    sec
    .a16
    sbc #$0100
    sta a:bg3ScrollX,x
    lda a:bg3ScrollY,x
    sbc #$0000
    sta a:bg3ScrollY,x
    rts

sub_C29027:
    ldx z:<setupCurObject
    lda a:ram_7E009E,x
    bne @loc_C29049
    stz a:tileAnimVram,x
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
    .a16
    lda #$0112
    jsr SetupObj_SetAnimation
    lda #$000C
    sta a:setupMode7Matrix+8
    lda #$0006
    sta a:setupMode7Matrix+10
@loc_C29049:
    jsr sub_C2979F
    clc
    rts

sub_C2904E:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$003C
    bne @loc_C290A7
    stz a:tileAnimVram,x
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
    lda #$0300
    sta a:bg1ScrollX,x
    lda #$0116
    jsr SetupObj_SetAnimation
    lda #$0018
    sta a:setupMode7Matrix+8
    lda #$0018
    sta a:setupMode7Matrix+10
    lda #$0062
    .i16
    ldx #$0004
    jsr Setup_CopyPaletteRow
    lda #$0063
    ldx #$0005
    jsr Setup_CopyPaletteRow
    lda #$0064
    ldx #$0006
    jsr Setup_CopyPaletteRow
    lda #$0065
    ldx #$0007
    jsr Setup_CopyPaletteRow
    ldx z:<setupCurObject
    lda #$00D6
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
@loc_C290A7:
    jsr sub_C2979F
    clc
    rts

sub_C290AC:
    ldx z:<setupCurObject
    lda a:bg1ScrollY,x
    clc
    .a16
    adc #$0080
    sta a:bg1ScrollY,x
    lda a:bg1ScrollX,x
    sec
    sbc #$0018
    sta a:bg1ScrollX,x
    cmp #$0010
    bcs @loc_C290DF
    lda #$0009
    sta a:ram_7E0094,x
    stz a:tileAnimVram,x
    stz a:bg1ScrollX,x
    lda #$0072
    jsl Stub_Stats_LoadSpecialAttack
    ldx z:<setupCurObject
    jsr sub_C290E4
@loc_C290DF:
    jsr sub_C2979F
    clc
    rts

sub_C290E4:
    sep #$20
    .a8
    ldx z:<setupCurIndex
    lda f:SetupObj_BitMasks,x
    sta z:<ram_7E0295
    ora a:.loword(actors+89)
    sta a:.loword(actors+89)
    lda z:<ram_7E0295
    ora a:.loword(actors+601)
    sta a:.loword(actors+601)
    lda z:<ram_7E0295
    ora a:.loword(actors+1113)
    sta a:.loword(actors+1113)
    ldx z:<setupCurObject
    lda #$07
    sta a:oamHighIndex,x
    rep #$20
    .a16
    rts

sub_C2910E:
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    sec
    .a16
    sbc #$0040
    sta a:bg1ScrollX,x
    bpl @loc_C29153
    stz a:tileAnimVram,x
    lda #$0117
    jsr SetupObj_SetAnimation
    lda #$0080
    sta a:bg1ScrollX,x
    stz a:tileAnimFlags,x
    stz a:ram_7E002B,x
    lda #$000E
    sta a:ram_7E0094,x
    lda #$001F
    jsr Setup_UnpackEntryToRam
    lda #$0001
    sta a:bg2ScrollY,x
    lda #$0071
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadSpecialAttack
    ldx z:<setupCurObject
    jsr sub_C290E4
    ldx z:<setupCurObject
@loc_C29153:
    jsr sub_C2979F
    clc
    rts

sub_C29158:
    lda a:displaySettingByte,x
    clc
    adc a:bg3ScrollX,x
    sta a:displaySettingByte,x
    lda a:ram_7E0032,x
    adc a:bg3ScrollY,x
    sta a:ram_7E0032,x
    lda a:bg3ScrollX,x
    sec
    .a16
    sbc #$0100
    sta a:bg3ScrollX,x
    lda a:bg3ScrollY,x
    sbc #$0000
    sta a:bg3ScrollY,x
    rts

sub_C2917F:
    ldx z:<setupCurObject
    lda a:ram_7E0032,x
    clc
    .a16
    adc #$0002
    sta a:ram_7E0032,x
    lda #$0160
    cmp a:ram_7E0032,x
    bcs @loc_C2919F
    stz a:tileAnimVram,x
    lda #$000B
    sta a:ram_7E0094,x
    stz a:tileAnimVram,x
@loc_C2919F:
    jsr sub_C2979F
    clc
    rts

sub_C291A4:
    ldx z:<setupCurObject
    lda a:bg2ScrollX,x
    bne @loc_C291D4
    lda a:ram_7E002B,x
    .a16
    cmp #$0128
    bcs @loc_C291D4
    lda z:<setupAllOnes
    sta a:bg2ScrollX,x
    sep #$20
    .a8
    lda #$01
    sta a:.loword(actors+89)
    lda #$01
    sta a:.loword(actors+601)
    lda #$01
    sta a:.loword(actors+1113)
    rep #$20
    .a16
    lda #$006F
    jsl Stub_Stats_LoadSpecialAttack
    ldx z:<setupCurObject
@loc_C291D4:
    lda #$0028
    cmp a:ram_7E002B,x
    bcc @loc_C291EE
    stz a:tileAnimVram,x
    lda #$0011
    sta a:ram_7E0094,x
    stz a:tileAnimFlags,x
    lda #$0080
    sta a:bg1ScrollX,x
@loc_C291EE:
    jsr sub_C2979F
    clc
    rts

sub_C291F3:
    .a16
    lda #$00BB
    .i16
    ldx #$0066
    ldy #$0004
    jsr SetupObj_SpawnPaletteTask
    lda #$00BB
    ldx #$0066
    ldy #$0005
    jsr SetupObj_SpawnPaletteTask
    lda #$00BB
    ldx #$0066
    ldy #$0006
    jsr SetupObj_SpawnPaletteTask
    lda #$00BB
    ldx #$0066
    ldy #$0007
    jsr SetupObj_SpawnPaletteTask
    rts

sub_C29224:
    lda a:bgModeShadow,x
    clc
    adc a:eventOtherActor,x
    sta a:bgModeShadow,x
    lda a:ram_7E002B,x
    adc a:ram_7E003C,x
    sta a:ram_7E002B,x
    lda a:displaySettingByte,x
    clc
    adc a:bg3ScrollX,x
    sta a:displaySettingByte,x
    lda a:ram_7E0032,x
    adc a:bg3ScrollY,x
    sta a:ram_7E0032,x
    rts

sub_C2924B:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$003C
    bcc @loc_C292A6
    lda #$0108
    sta a:ram_7E002B,x
    lda #$0160
    sta a:ram_7E0032,x
    stz a:bg1ScrollY,x
    stz a:bg2ScrollY,x
    lda #$0114
    jsr SetupObj_SetAnimation
    stz a:bg1ScrollX,x
    lda #$0001
    sta a:ram_7E0094,x
    lda #$3000
    sta a:eventOtherActor,x
    stz a:ram_7E003C,x
    lda #$8000
    sta a:bg3ScrollX,x
    stz a:bg3ScrollY,x
    lda #.loword(sub_C28FED)
    sta a:tileAnimFlags,x
    lda #$0030
    sta a:setupMode7Matrix+8
    lda #$0018
    sta a:setupMode7Matrix+10
    jsr sub_C291F3
    jsr sub_C2979F
    lda #$00D6
    jsr Setup_PlaySfx
@loc_C292A6:
    clc
    rts

sub_C292A8:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$000C
    bcc @loc_C292F4
    stz a:tileAnimVram,x
    inc a:ram_7E0094,x
    lda #$0200
    sta a:bg1ScrollX,x
    lda #$0112
    jsr SetupObj_SetAnimation
    lda #$000C
    sta a:setupMode7Matrix+8
    lda #$0006
    sta a:setupMode7Matrix+10
    lda #$0066
    .i16
    ldx #$0004
    jsr Setup_CopyPaletteRow
    lda #$0066
    ldx #$0005
    jsr Setup_CopyPaletteRow
    lda #$0066
    ldx #$0006
    jsr Setup_CopyPaletteRow
    lda #$0066
    ldx #$0007
    jsr Setup_CopyPaletteRow
@loc_C292F4:
    clc
    rts

sub_C292F6:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$003C
    bne @loc_C2937C
    stz a:tileAnimVram,x
    lda #$0005
    sta a:ram_7E0094,x
    lda #$0001
    sta a:ram_7E0000,x
    stz a:tileAnimVram,x
    lda #$0800
    sta a:bg1ScrollX,x
    stz a:bg1ScrollY,x
    lda #$0113
    jsr SetupObj_SetAnimation
    stz a:eventOtherActor,x
    stz a:ram_7E003C,x
    lda #$C000
    sta a:bg3ScrollX,x
    stz a:bg3ScrollY,x
    lda #.loword(sub_C29158)
    sta a:tileAnimFlags,x
    lda #$0030
    sta a:setupMode7Matrix+8
    lda #$0020
    sta a:setupMode7Matrix+10
    lda #$005D
    .i16
    ldx #$0062
    ldy #$0004
    jsr SetupObj_SpawnPaletteTask
    lda #$005D
    ldx #$0063
    ldy #$0005
    jsr SetupObj_SpawnPaletteTask
    lda #$005D
    ldx #$0064
    ldy #$0006
    jsr SetupObj_SpawnPaletteTask
    lda #$005D
    ldx #$0065
    ldy #$0007
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    lda #$00D6
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
@loc_C2937C:
    jsr sub_C2979F
    clc
    rts

sub_C29381:
    ldx z:<setupCurObject
    lda a:ram_7E0190,x
    bmi @loc_C293A8
    lda a:cameraX2+1,x
    cmp a:ram_7E002D,x
    bcc @loc_C29399
    jsr ScriptedObj_SetThinkDelay
    stz a:cameraX2+1,x
    jsr sub_C293CB
@loc_C29399:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$00F0
    bcc @loc_C293A6
    inc a:ram_7E0094,x
@loc_C293A6:
    clc
    rts
@loc_C293A8:
    lda #$0012
    sta a:ram_7E0094,x
    stz a:tileAnimVram,x
    .i16
    ldx #$0084
    ldy #$000D
    lda #$0078
    jsr SetupObj_SpawnPaletteTask
    ldx #$0085
    ldy #$000E
    lda #$0078
    jsr SetupObj_SpawnPaletteTask
    clc
    rts

sub_C293CB:
    jsr SetupObj_TargetNearestDir8
    ldx z:<setupCurObject
    lda a:ram_7E01B1,x
    .a16
    bit #$0040
    bne loc_C293EE
    lda #$0000
    bra loc_C29411

sub_C293DD:
    lda a:ram_7E01B0,x
    .a16
    and #$00FF
    bne loc_C293EE
    lda #$0003
    jsr SetupRng_Range
    inc a
    bra loc_C29411

loc_C293EE:
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:ram_7E01B1,y
    bit #$0040
    bne @loc_C2940E
    lda #$0002
    jsr SetupRng_Range
    beq @loc_C29409
    rts
@loc_C29409:
    lda #$0006
    bra loc_C29411
@loc_C2940E:
    lda #$0005

loc_C29411:
    asl a
    tax
    jmp (.loword(data_C29416),x)

data_C29416:
    .addr .loword(sub_C29424)
    .addr .loword(sub_C29429)
    .addr .loword(sub_C2942E)
    .addr .loword(sub_C29433)
    .addr .loword(sub_C29438)
    .addr .loword(sub_C2943D)
    .addr .loword(sub_C29442)

sub_C29424:
    .a16
    lda #$0222
    bra loc_C29445

sub_C29429:
    .a16
    lda #$0205
    bra loc_C29445

sub_C2942E:
    .a16
    lda #$021C
    bra loc_C29445

sub_C29433:
    .a16
    lda #$0204
    bra loc_C29445

sub_C29438:
    .a16
    lda #$0229
    bra loc_C29445

sub_C2943D:
    .a16
    lda #$0026
    bra loc_C29445

sub_C29442:
    .a16
    lda #$0028

loc_C29445:
    ldx z:<setupCurObject
    jsr SetupObj_SetSpellTargets
    jsl sub_C0001B
    .a16
    and #$00FF
    bne @loc_C29462
    ldx z:<setupCurObject
    stz a:ram_7E0060,x
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@loc_C29462:
    rts

sub_C29463:
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    sec
    .a16
    sbc #$0008
    sta a:bg1ScrollX,x
    bpl @loc_C29494
    stz a:tileAnimVram,x
    lda #$0080
    sta a:bg1ScrollX,x
    stz a:ram_7E002B,x
    lda #$0117
    jsr SetupObj_SetAnimation
    lda #$000F
    sta a:ram_7E0094,x
    lda #$0020
    jsr Setup_UnpackEntryToRam
    stz a:bg2ScrollY,x
    ldx z:<setupCurObject
@loc_C29494:
    jsr sub_C2979F
    clc
    rts

sub_C29499:
    ldx z:<setupCurObject
    lda a:ram_7E0032,x
    sec
    .a16
    sbc #$0002
    sta a:ram_7E0032,x
    lda #$0160
    cmp a:ram_7E0032,x
    bcc @loc_C294B9
    stz a:tileAnimVram,x
    lda #$000B
    sta a:ram_7E0094,x
    stz a:tileAnimVram,x
@loc_C294B9:
    jsr sub_C2979F
    clc
    rts

sub_C294BE:
    lda a:setupPhase2Flag
    beq @loc_C294CC
    .a16
    lda #$001F
    jsr Setup_UnpackEntryToRam
    stz a:setupPhase2Flag
@loc_C294CC:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    cmp #$0009
    bcc @loc_C29534
    stz a:tileAnimVram,x
    lda #$0080
    sta a:bg1ScrollX,x
    lda #$0110
    jsr SetupObj_SetAnimation
    lda #$0002
    sta a:ram_7E000B,x
    lda #$0001
    sta a:bg2ScrollY,x
    lda #$0040
    sta a:setupMode7Matrix+8
    lda #$0040
    sta a:setupMode7Matrix+10
    lda #$0010
    jsr SetupRng_Range
    cmp #$0007
    bcs @loc_C2951E
    ldx z:<setupCurObject
    lda #$0006
    sta a:ram_7E0094,x
    lda #$0128
    sta a:ram_7E002B,x
    lda #$0070
    sta a:ram_7E0032,x
    bra @loc_C29537
@loc_C2951E:
    ldx z:<setupCurObject
    lda #$000D
    sta a:ram_7E0094,x
    lda #$0128
    sta a:ram_7E002B,x
    lda #$0250
    sta a:ram_7E0032,x
    bra @loc_C29537
@loc_C29534:
    jsr sub_C295A0
@loc_C29537:
    clc
    rts

sub_C29539:
    lda a:setupPhase2Flag
    beq @loc_C29547
    .a16
    lda #$0020
    jsr Setup_UnpackEntryToRam
    stz a:setupPhase2Flag
@loc_C29547:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    cmp #$0009
    bcc @loc_C2959B
    stz a:tileAnimVram,x
    lda #.loword(sub_C29224)
    sta a:tileAnimFlags,x
    lda #$0080
    sta a:bg1ScrollX,x
    lda #$0115
    jsr SetupObj_SetAnimation
    stz a:bg2ScrollY,x
    stz a:bg2ScrollX,x
    lda #$0007
    sta a:ram_7E0094,x
    lda #$0228
    sta a:ram_7E002B,x
    lda #$FFF8
    sta a:ram_7E003C,x
    stz a:eventOtherActor,x
    stz a:bg3ScrollY,x
    stz a:bg3ScrollX,x
    lda #$0038
    sta a:setupMode7Matrix+8
    lda #$0020
    sta a:setupMode7Matrix+10
    lda #$00D6
    jsr Setup_PlaySfx
    bra @loc_C2959E
@loc_C2959B:
    jsr sub_C295A0
@loc_C2959E:
    clc
    rts

sub_C295A0:
    .a16
    lda #$0001
    sta a:setupMapUploadPending
    lda a:tileAnimVram,x
    dec a
    xba
    asl a
    asl a
    asl a
    sta z:<ram_7E0295
    clc
    adc #$4000
    sta a:setupMapUploadSource
    lda z:<ram_7E0295
    sta a:setupMapUploadDest
    rts

sub_C295BD:
    ldx z:<setupCurObject
    .a16
    lda #$0003
    clc
    adc a:entityCount,x
    cmp #$0020
    bcc @loc_C295CE
    lda #$0020
@loc_C295CE:
    sta a:entityCount,x
    lda a:bg2ScrollX,x
    clc
    adc a:entityCount,x
    sta a:bg2ScrollX,x
    lda a:bg2ScrollY,x
    bne @loc_C2961D
    lda #$0001
    sta a:mapHeaderFlags,x
    lda a:bg1ScrollX,x
    sec
    sbc a:mapHeaderFlags,x
    bpl @loc_C295F1
    lda z:<setupZero
@loc_C295F1:
    sta a:bg1ScrollX,x
    lda #$0003
    clc
    adc a:leaderActor,x
    sta a:leaderActor,x
    lda a:bg1ScrollY,x
    clc
    adc a:leaderActor,x
    cmp #$1000
    sta a:bg1ScrollY,x
    bcc @loc_C29646
    lda z:<setupAllOnes
    sta a:bg2ScrollY,x
    stz a:mapHeaderFlags,x
    lda #$8000
    sta a:bg1ScrollY,x
    bra @loc_C29646
@loc_C2961D:
    lda #$0003
    clc
    adc a:mapHeaderFlags,x
    sta a:mapHeaderFlags,x
    clc
    adc a:bg1ScrollX,x
    cmp #$1000
    bcc @loc_C29643
    lda #$8000
    sta a:bg1ScrollX,x
    lda a:ram_7E0072,x
    jsr SetupObj_TriggerEvent
    ldx z:<setupCurObject
    jsr sub_C297FD
    sec
    rts
@loc_C29643:
    sta a:bg1ScrollX,x
@loc_C29646:
    jsr sub_C297FD
    clc
    rts

sub_C2964B:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$000C
    bcc @loc_C296A3
    lda #$0001
    sta a:ram_7E0094,x
    stz a:tileAnimVram,x
    stz a:bg1ScrollX,x
    lda #$0114
    jsr SetupObj_SetAnimation
    lda #$0108
    sta a:ram_7E002B,x
    lda #$0160
    sta a:ram_7E0032,x
    lda #$3000
    sta a:eventOtherActor,x
    stz a:ram_7E003C,x
    lda #$8000
    sta a:bg3ScrollX,x
    stz a:bg3ScrollY,x
    lda #.loword(sub_C28FED)
    sta a:tileAnimFlags,x
    jsr sub_C291F3
    lda #$0030
    sta a:setupMode7Matrix+8
    lda #$0018
    sta a:setupMode7Matrix+10
    jsr sub_C2979F
    lda #$00D6
    jsr Setup_PlaySfx
@loc_C296A3:
    clc
    rts

sub_C296A5:
    ldx z:<setupCurObject
    lda a:ram_7E0060,x
    .a16
    and #$00FF
    bne @loc_C296BB
    inc a:ram_7E0094,x
    jsr sub_C296BD
    lda #$00F0
    jsr Setup_SetMusicVolume
@loc_C296BB:
    clc
    rts

sub_C296BD:
    sep #$20
    .a8
    lda #$20
    sta a:ram_7E0060,x
    rep #$20
    .a16
    stz a:tileAnimVram,x
    .i16
    ldy #$0000
@loc_C296CC:
    lda a:ram_7E0018,x
    and #$00FF
    beq @loc_C296E6
    phx
    phy
    tax
    lda #$0087
    jsr Setup_SetPaletteRow
    ply
    plx
    inx
    iny
    cpy #$0004
    bcc @loc_C296CC
@loc_C296E6:
    lda #$0027
    jsr Setup_UnpackEntryToRam
    lda #$8B00
    jsr Setup_RunAnimCommand
    jsr SetupObj_DoNothing
    ldx z:<setupCurObject
    rts

sub_C296F8:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$0018
    bne @loc_C2970D
    ldx z:<setupCurObject
    jsl sub_C0006F
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
@loc_C2970D:
    cmp #$0034
    bcs @loc_C2971F
    and #$0003
    bne @loc_C2971A
    jsr SetupObj_SpawnAtRandomWithPalette
@loc_C2971A:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@loc_C2971F:
    stz a:column2Vram+1,x
    lda #$0010
    sta a:ram_7E0094,x
    stz a:tileAnimVram,x
    lda #$0080
    sta a:bg1ScrollX,x
    sta a:bg1ScrollY,x
    stz a:bg2ScrollX,x
    stz a:bg2ScrollY,x
    stz a:mapHeaderFlags,x
    stz a:leaderActor,x
    stz a:entityCount,x
    .i16
    ldx #$0086
    ldy #$0004
    lda #$01E0
    jsr SetupObj_SpawnPaletteTask
    ldx #$0086
    ldy #$0005
    lda #$01E0
    jsr SetupObj_SpawnPaletteTask
    ldx #$0086
    ldy #$0006
    lda #$01E0
    jsr SetupObj_SpawnPaletteTask
    ldx #$0086
    ldy #$0007
    lda #$01E0
    jsr SetupObj_SpawnPaletteTask
    lda #$8A00
    jsr Setup_RunAnimCommand
    clc
    rts

sub_C2977B:
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    .a16
    bit #$0080
    bne @loc_C2979D
    lda a:dialogueRequests
    bit #$0020
    bne @loc_C2979D
    ldx z:<setupCurObject
    lda a:ram_7E0072,x
    beq @loc_C2979B
    jsr SetupObj_TriggerEvent
@loc_C2979B:
    sec
    rts
@loc_C2979D:
    clc
    rts

sub_C2979F:
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    sta z:<ram_7E0295
    lda a:bg1ScrollY,x
    jsr Math_Sin
    sta z:<ram_7E0297
    ldx z:<setupCurObject
    lda a:bg1ScrollY,x
    jsr Math_Cos
    sta z:<ram_7E0299
    lda z:<ram_7E0299
    sta z:<ram_7E0246
    lda z:<ram_7E0295
    sta z:<ram_7E024E
    jsr Math_MultiplySigned16
    lda z:<ram_7E0257
    sta z:<ram_7E029B
    lda z:<ram_7E0297
    sta z:<ram_7E0246
    lda z:<ram_7E0295
    sta z:<ram_7E024E
    jsr Math_MultiplySigned16
    lda z:<ram_7E0257
    sta z:<ram_7E029D
    lda z:<ram_7E0297
    eor z:<setupAllOnes
    inc a
    sta z:<ram_7E0246
    lda z:<ram_7E0295
    sta z:<ram_7E024E
    jsr Math_MultiplySigned16
    lda z:<ram_7E0257
    sta z:<ram_7E029F
    lda z:<ram_7E029B
    sta a:setupMode7Matrix
    lda z:<ram_7E029D
    sta a:setupMode7Matrix+2
    lda z:<ram_7E029F
    sta a:setupMode7Matrix+4
    lda z:<ram_7E029B
    sta a:setupMode7Matrix+6
    rts

sub_C297FD:
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    sta z:<ram_7E0295
    lda a:bg1ScrollY,x
    sta z:<ram_7E0297
    lda a:bg2ScrollX,x
    jsr Math_Sin
    sta z:<ram_7E0299
    ldx z:<setupCurObject
    lda a:bg2ScrollX,x
    jsr Math_Cos
    sta z:<ram_7E029B
    sta z:<ram_7E0246
    lda z:<ram_7E0295
    sta z:<ram_7E024E
    jsr Math_MultiplySigned16
    lda z:<ram_7E0257
    sta z:<ram_7E029D
    lda z:<ram_7E0299
    sta z:<ram_7E0246
    lda z:<ram_7E0295
    sta z:<ram_7E024E
    jsr Math_MultiplySigned16
    lda z:<ram_7E0257
    sta z:<ram_7E029F
    lda z:<ram_7E0299
    eor z:<setupAllOnes
    inc a
    sta z:<ram_7E0246
    lda z:<ram_7E0297
    sta z:<ram_7E024E
    jsr Math_MultiplySigned16
    lda z:<ram_7E0257
    sta z:<ram_7E02A1
    lda z:<ram_7E029B
    sta z:<ram_7E0246
    lda z:<ram_7E0297
    sta z:<ram_7E024E
    jsr Math_MultiplySigned16
    lda z:<ram_7E0257
    sta z:<ram_7E02A3
    lda z:<ram_7E029D
    sta a:setupMode7Matrix
    lda z:<ram_7E029F
    sta a:setupMode7Matrix+2
    lda z:<ram_7E02A1
    sta a:setupMode7Matrix+4
    lda z:<ram_7E02A3
    sta a:setupMode7Matrix+6
    rts

sub_C2986D:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C29875),x)

data_C29875:
    .addr .loword(sub_C29879)
    .addr .loword(sub_C2989C)

sub_C29879:
    ldx z:<setupCurObject
    .a16
    lda #$0128
    sta a:ram_7E002B,x
    lda #$0190
    sta a:ram_7E0032,x
    inc a:ram_7E0094,x
    lda #$0001
    sta a:ram_7E0000,x
    lda #$0172
    jsr SetupObj_SetAnimation
    stz a:bg1ScrollX,x
    stz a:tsShadow,x

sub_C2989C:
    jsr sub_C298A1
    clc
    rts

sub_C298A1:
    lda a:spritePaletteShadow+190
    sta z:<ram_7E0295
    lda a:spritePaletteShadow+188
    sta a:spritePaletteShadow+190
    lda a:spritePaletteShadow+186
    sta a:spritePaletteShadow+188
    lda a:spritePaletteShadow+184
    sta a:spritePaletteShadow+186
    lda z:<ram_7E0295
    sta a:spritePaletteShadow+184
    lda a:spritePaletteShadow+222
    sta z:<ram_7E0295
    lda a:spritePaletteShadow+220
    sta a:spritePaletteShadow+222
    lda a:spritePaletteShadow+218
    sta a:spritePaletteShadow+220
    lda a:spritePaletteShadow+216
    sta a:spritePaletteShadow+218
    lda z:<ram_7E0295
    sta a:spritePaletteShadow+216
    rts

sub_C298DA:
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    stz a:bgModeShadow,x
    stz a:displaySettingByte,x
    stz a:ram_7E0064,x
    stz a:ram_7E0066,x
    sep #$20
    .a8
    lda #$01
    sta a:ram_7E000B,x
    rep #$20
    .a16
    rts

sub_C298F6:
    ldy a:bg1ScrollY,x
    lda a:ram_7E0190,y
    .a16
    and #$C568
    bne @loc_C2990F
    sep #$20
    .a8
    lda a:ram_7E0060,y
    bne @loc_C2990D
    lda #$19
    sta a:ram_7E01E5,y
@loc_C2990D:
    rep #$20
    .a16
@loc_C2990F:
    rts

sub_C29910:
    ldy a:bg1ScrollY,x
    lda a:ram_7E0190,y
    .a16
    and #$C568
    bne @loc_C2992C
    sep #$20
    .a8
    lda #$01
    ora a:ram_7E0190,y
    sta a:ram_7E0190,y
    lda #$20
    sta a:ram_7E01B4,y
    rep #$20
    .a16
@loc_C2992C:
    rts

sub_C2992D:
    ldy a:bg1ScrollY,x
    sep #$20
    .a8
    lda #$FE
    and a:ram_7E0190,y
    sta a:ram_7E0190,y
    rep #$20
    .a16
    rts

sub_C2993D:
    ldy a:bg1ScrollY,x
    lda a:ram_7E0002,y
    sta a:ram_7E002B,x
    lda a:ram_7E0004,y
    sta a:ram_7E0032,x
    rts

sub_C2994D:
    ldy a:bg1ScrollX,x
    lda a:ram_7E0190,y
    bmi loc_C299CD
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C299CF),x)

sub_C2995D:
    ldy a:bg1ScrollX,x
    lda a:ram_7E0190,y
    bmi loc_C299CD
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C299D5),x)

sub_C2996D:
    ldy a:bg1ScrollX,x
    lda a:ram_7E0190,y
    bmi loc_C299CD
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C299DB),x)

sub_C2997D:
    ldy a:bg1ScrollX,x
    lda a:ram_7E0190,y
    bmi loc_C299CD
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C299E1),x)

sub_C2998D:
    ldy a:bg1ScrollX,x
    lda a:ram_7E0190,y
    bmi loc_C299CD
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C299E7),x)

sub_C2999D:
    ldy a:bg1ScrollX,x
    lda a:ram_7E0190,y
    bmi loc_C299CD
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C299ED),x)

sub_C299AD:
    ldy a:bg1ScrollX,x
    lda a:ram_7E0190,y
    bmi loc_C299CD
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C299F5),x)

sub_C299BD:
    ldy a:bg1ScrollX,x
    lda a:ram_7E0190,y
    bmi loc_C299CD
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C299FB),x)

loc_C299CD:
    sec
    rts

data_C299CF:
    .addr .loword(sub_C29A01)
    .addr .loword(sub_C29A3F)
    .addr .loword(sub_C29A54)

data_C299D5:
    .addr .loword(sub_C29A01)
    .addr .loword(sub_C29AE5)
    .addr .loword(sub_C29C47)

data_C299DB:
    .addr .loword(sub_C29A01)
    .addr .loword(sub_C29C55)
    .addr .loword(sub_C29C74)

data_C299E1:
    .addr .loword(sub_C29A01)
    .addr .loword(sub_C29CB6)
    .addr .loword(sub_C29D26)

data_C299E7:
    .addr .loword(sub_C29A01)
    .addr .loword(sub_C29A3F)
    .addr .loword(sub_C29D64)

data_C299ED:
    .addr .loword(sub_C29D93)
    .addr .loword(sub_C29DC6)
    .addr .loword(sub_C29DDF)
    .addr .loword(sub_C29E44)

data_C299F5:
    .addr .loword(sub_C29EDA)
    .addr .loword(sub_C29F0D)
    .addr .loword(sub_C29F26)

data_C299FB:
    .addr .loword(sub_C29F3C)
    .addr .loword(sub_C29F85)
    .addr .loword(sub_C29FA0)

sub_C29A01:
    ldx z:$87
    lda a:bg2ScrollX,x
    jsl sub_C00027
    ldx z:$87
    lda a:bg2ScrollX,x
    asl a
    tax
    lda f:data_DCE6FF,x
    ldx z:$87
    jsr SetupObj_SetAnimation
    jsr sub_C29A2B
    inc a:ram_7E0094,x
    .a16
    lda #$07FF
    sta a:tsShadow,x
    jsr sub_C298DA
    clc
    rts

sub_C29A2B:
    lda a:bg2ScrollX,x
    asl a
    tax
    lda f:data_DCE77B,x
    beq @loc_C29A3C
    .i16
    ldx #$000F
    jsr Setup_PlaySfx
@loc_C29A3C:
    ldx z:$87
    rts

sub_C29A3F:
    ldx z:$87
    lda a:ram_7E009E,x
    bne @loc_C29A52
    inc a:ram_7E0094,x
    .a16
    lda #.loword(sub_C2993D)
    sta a:tileAnimFlags,x
    jsr sub_C29A67
@loc_C29A52:
    clc
    rts

sub_C29A54:
    ldx z:$87
    jsr sub_C29910
    lda a:ram_7E009E,x
    bne @loc_C29A65
    jsr sub_C29FBD
    jsr sub_C29A74
    rts
@loc_C29A65:
    clc
    rts

sub_C29A67:
    inc a:mapHeaderFlags,x
    stz a:tileAnimVram,x
    jsr sub_C298DA
    jsr sub_C29AAF
    rts

sub_C29A74:
    ldx z:$87
    lda a:mapHeaderFlags,x
    .a16
    bit #$0004
    beq @loc_C29AAD
    cmp #$0007
    bcs @loc_C29AAD
    and #$0003
    xba
    asl a
    clc
    adc #$E000
    sta a:bg1ScrollY,x
    inc a:mapHeaderFlags,x
    tax
    lda a:ram_7E0000,x
    cmp #$0001
    bne sub_C29A74
    lda a:ram_7E0190,x
    bmi sub_C29A74
    ldx z:$87
    stz a:tileAnimVram,x
    jsr sub_C298DA
    jsr sub_C29AAF
    clc
    rts
@loc_C29AAD:
    sec
    rts

sub_C29AAF:
    ldx z:$87
    lda a:bg2ScrollX,x
    asl a
    tax
    lda f:data_DCE73D,x
    ldx z:$87
    jsr SetupObj_SetAnimation
    jsr sub_C29AD1
    jsr sub_C2993D
    lda a:bg2ScrollY,x
    sta a:entityCount,x
    jsr sub_C298F6
    ldx z:$87
    rts

sub_C29AD1:
    lda a:bg2ScrollX,x
    asl a
    tax
    lda f:data_DCE7B9,x
    beq @loc_C29AE2
    .i16
    ldx #$000F
    jsr Setup_PlaySfx
@loc_C29AE2:
    ldx z:$87
    rts

sub_C29AE5:
    ldx z:$87
    lda a:ram_7E009E,x
    bne @loc_C29AF5
    inc a:ram_7E0094,x
    stz a:ram_7E000B,x
    jsr sub_C29AF7
@loc_C29AF5:
    clc
    rts

sub_C29AF7:
    lda a:mapHeaderFlags,x
    jsr SetupObj_GetAngleToTarget
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$95
    asl a
    tax
    lda f:data_C29B60,x
    sta z:$97
    lda f:data_C29B80,x
    sta z:$99
    txa
    asl a
    asl a
    tax
    lda f:data_C29BA0,x
    sta z:$9B
    lda f:data_C29BA2,x
    sta z:$9D
    lda f:data_C29BA4,x
    sta z:$9F
    lda f:data_C29BA6,x
    sta z:$A1
    ldx z:$87
    lda z:$9B
    sta a:eventOtherActor,x
    lda z:$9D
    sta a:ram_7E003C,x
    lda z:$9F
    sta a:bg3ScrollX,x
    lda z:$A1
    sta a:bg3ScrollY,x
    lda a:ram_7E0098,x
    .a16
    and #$FF3F
    ora z:$99
    sta a:ram_7E0098,x
    lda z:$97
    jsr SetupObj_SetAnimation
    lda #.loword(sub_C29C20)
    sta a:tileAnimFlags,x
    stz a:tileAnimVram,x
    jsr sub_C29AD1
    rts

data_C29B60:
    .incbin "rom/C29B60.bin", $0, $20

data_C29B80:
    .incbin "rom/C29B60.bin", $20, $20

data_C29BA0:
    .incbin "rom/C29B60.bin", $40, $2

data_C29BA2:
    .incbin "rom/C29B60.bin", $42, $2

data_C29BA4:
    .incbin "rom/C29B60.bin", $44, $2

data_C29BA6:
    .incbin "rom/C29B60.bin", $46, $7A

sub_C29C20:
    lda a:bgModeShadow,x
    clc
    adc a:eventOtherActor,x
    sta a:bgModeShadow,x
    lda a:ram_7E002B,x
    adc a:ram_7E003C,x
    sta a:ram_7E002B,x
    lda a:displaySettingByte,x
    clc
    adc a:bg3ScrollX,x
    sta a:displaySettingByte,x
    lda a:ram_7E0032,x
    adc a:bg3ScrollY,x
    sta a:ram_7E0032,x
    rts

sub_C29C47:
    ldx z:$87
    jsr SetupObj_RegisterHitForParent
    bcs @loc_C29C54
    lda a:tileAnimVram,x
    .a16
    cmp #$0024
@loc_C29C54:
    rts

sub_C29C55:
    ldx z:$87
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
    .a16
    lda #.loword(sub_C29C93)
    sta a:tileAnimFlags,x
    stz a:leaderActor,x
    stz a:tsShadow,x
    lda #.loword(sub_C2993D)
    sta a:tileAnimFlags,x
    jsr sub_C29A67
    clc
    rts

sub_C29C74:
    ldx z:$87
    jsr sub_C29910
    lda a:tileAnimVram,x
    .a16
    cmp #$000C
    bcc @loc_C29C92
    jsr sub_C29FBD
    ldx z:$87
    lda #.loword(sub_C29C93)
    sta a:tileAnimFlags,x
    stz a:leaderActor,x
    jsr sub_C29A74
@loc_C29C92:
    rts

sub_C29C93:
    inc a:leaderActor,x
    lda a:leaderActor,x
    .a16
    bit #$0001
    bne @loc_C29CB5
    lda a:spritePaletteShadow+254
    sta z:<ram_7E0295
    .i16
    ldx #$001C
@loc_C29CA6:
    lda a:spritePaletteShadow+224,x
    sta a:spritePaletteShadow+226,x
    dex
    dex
    bne @loc_C29CA6
    lda z:<ram_7E0295
    sta a:spritePaletteShadow+226
@loc_C29CB5:
    rts

sub_C29CB6:
    ldx z:$87
    lda a:ram_7E009E,x
    bne @loc_C29CCC
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
    .a16
    lda #$0000
    jsr SetupObj_SetAnimation
    jsr sub_C29CCE
@loc_C29CCC:
    clc
    rts

sub_C29CCE:
    lda a:mapHeaderFlags,x
    .a16
    bit #$0004
    bne @loc_C29CDA
    jsr sub_C298F6
    rts
@loc_C29CDA:
    lda #$E000
    sta a:bg1ScrollY,x
    jsr sub_C298F6
    ldx z:$87
    lda #$E200
    sta a:bg1ScrollY,x
    jsr sub_C298F6
    ldx z:$87
    lda #$E400
    sta a:bg1ScrollY,x
    jsr sub_C298F6
    rts

sub_C29CFA:
    lda a:mapHeaderFlags,x
    .a16
    bit #$0004
    bne @loc_C29D06
    jsr sub_C29910
    rts
@loc_C29D06:
    lda #$E000
    sta a:bg1ScrollY,x
    jsr sub_C29910
    ldx z:$87
    lda #$E200
    sta a:bg1ScrollY,x
    jsr sub_C29910
    ldx z:$87
    lda #$E400
    sta a:bg1ScrollY,x
    jsr sub_C29910
    rts

sub_C29D26:
    ldx z:$87
    jsr sub_C29CFA
    lda a:tileAnimVram,x
    .a16
    cmp #$0003
    bcc @loc_C29D37
    jsr sub_C29D38
    sec
@loc_C29D37:
    rts

sub_C29D38:
    lda a:mapHeaderFlags,x
    .a16
    bit #$0004
    bne @loc_C29D44
    jsr sub_C29FBD
    rts
@loc_C29D44:
    lda #$E000
    sta a:bg1ScrollY,x
    jsr sub_C29FBD
    ldx z:$87
    lda #$E200
    sta a:bg1ScrollY,x
    jsr sub_C29FBD
    ldx z:$87
    lda #$E400
    sta a:bg1ScrollY,x
    jsr sub_C29FBD
    rts

sub_C29D64:
    ldx z:$87
    jsr sub_C29910
    lda a:ram_7E009E,x
    bne @loc_C29D75
    jsr sub_C29FBD
    jsr sub_C29A74
    rts
@loc_C29D75:
    lda a:bg2ScrollY,x
    inc a
    inc a
    sta z:$95
    lda a:entityCount,x
    inc a
    cmp z:$95
    bcc @loc_C29D88
    lda a:bg2ScrollY,x
    dec a
@loc_C29D88:
    sta a:entityCount,x
    .i16
    ldx #$000F
    jsr Setup_SetPaletteRow
    clc
    rts

sub_C29D93:
    ldx z:$87
    ldy a:bg1ScrollX,x
    lda a:mapHeaderFlags,y
    sta a:ram_7E00BE,x
    lda a:bg2ScrollX,x
    asl a
    tax
    lda f:data_DCE6FF,x
    ldx z:$87
    jsr SetupObj_SetAnimation
    jsr sub_C29A2B
    inc a:ram_7E0094,x
    .a16
    lda #$07FF
    sta a:tsShadow,x
    lda a:ram_7E0098,x
    and #$7FFF
    sta a:ram_7E0098,x
    jsr sub_C298DA
    clc
    rts

sub_C29DC6:
    ldx z:$87
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
    stz a:leaderActor,x
    stz a:tsShadow,x
    .a16
    lda #.loword(sub_C2993D)
    sta a:tileAnimFlags,x
    jsr sub_C29A67
    clc
    rts

sub_C29DDF:
    ldx z:$87
    jsr sub_C29910
    jsr sub_C29E6F
    lda a:tileAnimVram,x
    .a16
    cmp #$003C
    bcs @loc_C29E34
    lda a:ram_7E00BE,x
    bne @loc_C29E15
    ldy a:bg1ScrollY,x
    lda a:bg1ScrollX,x
    tax
    lda a:ram_7E0004,y
    sec
    sbc #$0028
    cmp a:ram_7E0032,x
    bcc @loc_C29E34
    lda a:ram_7E0002,y
    clc
    adc #$0050
    cmp a:ram_7E002B,x
    bcc @loc_C29E34
    bra @loc_C29E42
@loc_C29E15:
    ldy a:bg1ScrollY,x
    lda a:bg1ScrollX,x
    tax
    lda a:ram_7E0004,y
    sec
    sbc #$0028
    cmp a:ram_7E0032,x
    bcc @loc_C29E34
    lda a:ram_7E0002,y
    sec
    sbc #$0050
    cmp a:ram_7E002B,x
    bcc @loc_C29E42
@loc_C29E34:
    ldx z:$87
    lda #$0124
    jsr SetupObj_SetAnimation
    inc a:ram_7E0094,x
    jsr sub_C29E55
@loc_C29E42:
    clc
    rts

sub_C29E44:
    ldx z:$87
    lda a:ram_7E009E,x
    bne @loc_C29E50
    jsr sub_C29FBD
    sec
    rts
@loc_C29E50:
    jsr sub_C29910
    clc
    rts

sub_C29E55:
    ldy a:bg1ScrollY,x
    lda a:ram_7E0190,y
    .a16
    and #$C568
    bne @loc_C29E6E
    sep #$20
    .a8
    lda a:ram_7E0060,y
    bne @loc_C29E6C
    lda #$24
    sta a:ram_7E01E5,y
@loc_C29E6C:
    rep #$20
    .a16
@loc_C29E6E:
    rts

sub_C29E6F:
    ldx z:$87
    ldy a:bg1ScrollY,x
    lda a:ram_7E0002,y
    sta z:$95
    lda a:ram_7E0004,y
    sta z:$99
    lda a:ram_7E00BE,x
    bne @loc_C29E9A
    ldy a:bg1ScrollX,x
    lda a:ram_7E002B,y
    sec
    .a16
    sbc #$0050
    sta z:$9D
    lda a:ram_7E0032,y
    clc
    adc #$0028
    sta z:$A1
    bra @loc_C29EAF
@loc_C29E9A:
    ldy a:bg1ScrollX,x
    lda a:ram_7E002B,y
    clc
    adc #$0050
    sta z:$9D
    lda a:ram_7E0032,y
    clc
    adc #$0028
    sta z:$A1
@loc_C29EAF:
    jsr Math_UnitVector
    asl z:$A5
    rol z:$A7
    asl z:$A5
    rol z:$A7
    asl z:$A9
    rol z:$AB
    asl z:$A9
    rol z:$AB
    ldx z:$87
    ldy a:bg1ScrollY,x
    lda z:$A7
    clc
    adc a:ram_7E0002,y
    sta a:ram_7E0002,y
    lda z:$AB
    clc
    adc a:ram_7E0004,y
    sta a:ram_7E0004,y
    rts

sub_C29EDA:
    ldx z:$87
    lda a:bg2ScrollX,x
    jsl sub_C00027
    ldx z:$87
    lda a:bg2ScrollX,x
    asl a
    tax
    lda f:data_DCE6FF,x
    ldx z:$87
    jsr SetupObj_SetAnimation
    jsr sub_C29A2B
    inc a:ram_7E0094,x
    .a16
    lda #$07FF
    sta a:tsShadow,x
    lda a:ram_7E0098,x
    and #$7FFF
    sta a:ram_7E0098,x
    jsr sub_C298DA
    clc
    rts

sub_C29F0D:
    ldx z:$87
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
    stz a:leaderActor,x
    stz a:tsShadow,x
    .a16
    lda #.loword(sub_C2993D)
    sta a:tileAnimFlags,x
    jsr sub_C29A67
    clc
    rts

sub_C29F26:
    ldx z:$87
    jsr sub_C29910
    lda a:ram_7E009E,x
    bne @loc_C29F3B
    jsr sub_C29FBD
    ldx z:$87
    stz a:leaderActor,x
    jsr sub_C29A74
@loc_C29F3B:
    rts

sub_C29F3C:
    ldx z:$87
    lda a:bg2ScrollX,x
    jsl sub_C00027
    ldx z:$87
    .a16
    lda #$0126
    jsr SetupObj_SetAnimation
    inc a:ram_7E0094,x
    lda #$0200
    sta a:ram_7E0066,x
    lda #$07FF
    sta a:tsShadow,x
    lda a:ram_7E0098,x
    and #$7FFF
    sta a:ram_7E0098,x
    lda #$0001
    sta a:ram_7E0070,x
    lda #$0001
    sta a:ram_7E0000,x
    sep #$20
    .a8
    lda #$01
    sta a:ram_7E000B,x
    rep #$20
    .a16
    jsr sub_C29AD1
    lda #$8B00
    jsr Setup_RunAnimCommand
    clc
    rts

sub_C29F85:
    ldx z:$87
    lda a:ram_7E0066,x
    bne @loc_C29F95
    inc a:ram_7E0094,x
    .a16
    lda #$0127
    jsr SetupObj_SetAnimation
@loc_C29F95:
    jsr sub_C298F6
    jsr sub_C29910
    jsr sub_C2993D
    clc
    rts

sub_C29FA0:
    ldx z:$87
    lda a:ram_7E009E,x
    bne @loc_C29FB2
    jsr sub_C29FBD
    .a16
    lda #$8A00
    jsr Setup_RunAnimCommand
    sec
    rts
@loc_C29FB2:
    jsr sub_C298F6
    jsr sub_C29910
    jsr sub_C2993D
    clc
    rts

sub_C29FBD:
    jsr sub_C2992D
    ldy a:bg1ScrollY,x
    lda a:bg1ScrollX,x
    sec
    .a16
    sbc #$E600
    lsr a
    xba
    tax
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:oamHighBit,y
    sta a:oamHighBit,y
    rep #$20
    .a16
    ldx z:$87
    lda a:bg1ScrollY,x
    sec
    sbc #$E000
    lsr a
    xba
    tax
    ldy z:$87
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:oamHighIndex,y
    sta a:oamHighIndex,y
    rep #$20
    .a16
    rts

sub_C29FF8:
    sta a:oamHighIndex,y
    rep #$20
    .a16
    rts
    .byte $FF, $00
