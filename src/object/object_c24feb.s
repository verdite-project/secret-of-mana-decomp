; object/object_c24feb.s
; C2:4FEB-C2:5FE0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export sub_C24FEB, sub_C25041, sub_C2507D, sub_C250BA, sub_C256DB

sub_C24FEB:
    ldx z:<setupCurObject
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance
    ldx z:<setupCurObject
    .a16
    cmp #$0020
    bcs @loc_C25002
    lda a:ram_7E0066,x
    cmp #$0040
    bcc @loc_C25021
@loc_C25002:
    lda a:cameraX1+1,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:cameraY1+1,x
    lda #$0002
    sta z:<ram_7E021A
    lda #$DC00
    sta z:<(setupCallVector+1)
    lda #$E663
    sta z:<setupCallVector
    jsr SetupObj_AccelerateInDirection
    clc
    rts
@loc_C25021:
    inc a:ram_7E0094,x
    stz a:column2Vram+1,x
    stz a:tileAnimFlags,x
    stz a:ram_7E0066,x
    stz a:bg1ScrollY,x
    lda #$0170
    jsr SetupObj_SetAnimation
    lda #$0048
    .i16
    ldx #$000F
    jsr Setup_SetPaletteRow
    clc
    rts

sub_C25041:
    ldx z:<setupCurObject
    lda a:bg1ScrollY,x
    bne @loc_C25053
    jsr SetupObj_RegisterHitForParent
    bcc @loc_C25053
    .a16
    lda #$0001
    sta a:bg1ScrollY,x
@loc_C25053:
    lda a:ram_7E009E,x
    bne @loc_C2507B
    lda a:bg1ScrollX,x
    tax
    lda a:joypadHeld,x
    asl a
    clc
    adc a:joypadHeld,x
    adc #$0022
    .i16
    ldx #$000F
    jsr Setup_SetPaletteRow
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    tax
    lda #$0001
    sta a:mapHeaderFlags,x
    sec
    rts
@loc_C2507B:
    clc
    rts

sub_C2507D:
    lda a:ram_7E0064,x
    clc
    adc a:layer2PixelWidth,x
    sta a:ram_7E0064,x
    lda a:ram_7E0066,x
    adc a:layer2PixelHeight,x
    bpl @loc_C250A7
    .a16
    lda #$001C
    .i16
    ldx #$000F
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
    lda a:layer2PixelHeight,x
    eor #$FFFF
    inc a
    sta a:layer2PixelHeight,x
    lda #$0000
@loc_C250A7:
    sta a:ram_7E0066,x
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    lda a:layer2PixelHeight,x
    sec
    sbc #$0001
    sta a:layer2PixelHeight,x
    rts

sub_C250BA:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C250C2),x)

data_C250C2:
    .addr .loword(sub_C250C8)
    .addr .loword(sub_C250EE)
    .addr .loword(sub_C2511F)

sub_C250C8:
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    lda a:joypadHeld,x
    asl a
    asl a
    clc
    adc a:joypadHeld,x
    clc
    .a16
    adc #$0022
    sta a:bg1ScrollX,x
    lda a:joypadHeld,x
    asl a
    asl a
    clc
    adc a:joypadHeld,x
    adc #$0020
    sta a:bg1ScrollY,x
    clc
    rts

sub_C250EE:
    ldx z:<setupCurObject
    lda a:bg2ScrollX,x
    tax
    lda a:ram_7E0094,x
    .a16
    cmp #$0004
    bcs @loc_C2511D
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    cmp #$000C
    bne @loc_C2511B
    lda a:bg1ScrollX,x
    tax
    lda #$0008
    .i16
    ldy #$000F
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
@loc_C2511B:
    clc
    rts
@loc_C2511D:
    sec
    rts

sub_C2511F:
    ldx z:<setupCurObject
    lda a:bg2ScrollX,x
    tax
    lda a:ram_7E0094,x
    .a16
    cmp #$0004
    bcs @loc_C2514E
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    cmp #$000C
    bne @loc_C2514C
    lda a:bg1ScrollY,x
    tax
    lda #$0008
    .i16
    ldy #$000F
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    dec a:ram_7E0094,x
    stz a:tileAnimVram,x
@loc_C2514C:
    clc
    rts
@loc_C2514E:
    sec
    rts

sub_C25150:
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$002A
    sta a:row2Vram+1,x
    lda #$0011
    sta a:ram_7E001E,x
    lda #$005F
    jsl Stub_Stats_LoadSpecialAttack
    ldx z:$87
    stx z:$95
    .i16
    ldx #.loword(sub_C25354)
    ldy #$3801
    jsr SetupObj_Allocate
    lda z:$95
    sta a:bg1ScrollX,x
    lda #$0000
    sta a:bg1ScrollY,x
    ldx #.loword(sub_C25354)
    ldy #$3801
    jsr SetupObj_Allocate
    lda z:$95
    sta a:bg1ScrollX,x
    lda #$0001
    sta a:bg1ScrollY,x
    rts

sub_C25193:
    lda a:ram_7E007E,x
    .a16
    and #$00FF
    asl a
    tax
    jmp (.loword(data_C2519E),x)

data_C2519E:
    .addr .loword(sub_C251A2)
    .addr .loword(sub_C251C9)

sub_C251A2:
    jsr SetupObj_TargetNearestDir4
    lda a:ram_7E007E,x
    .a16
    bit #$8000
    beq @loc_C251B1
    lda #$D902
    rts
@loc_C251B1:
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C251BD
    lda #$D902
    rts
@loc_C251BD:
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_C2DAD2,x
    rts

sub_C251C9:
    .a16
    lda #$D900
    rts

sub_C251CD:
    lda a:ram_7E007E,x
    .a16
    and #$00FF
    asl a
    tax
    jmp (.loword(data_C251D8),x)

data_C251D8:
    .addr .loword(sub_C251DC)
    .addr .loword(sub_C25248)

sub_C251DC:
    jsr SetupObj_TargetNearestDir4
    lda a:ram_7E007E,x
    .a16
    bit #$8000
    beq @loc_C251FF
    lda a:cameraY1+1,x
    cmp #$0001
    bne @loc_C251FF
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0002
    bcs @loc_C251FF
    lda #$D916
    clc
    rts
@loc_C251FF:
    lda a:cameraX1+1,x
    jsr SetupObj_GetDirection8ToTarget
    cmp #$0004
    bcc @loc_C2520F
    lda #$D908
    clc
    rts
@loc_C2520F:
    ldx z:$87
    lda a:ram_7E01B1,x
    bit #$0040
    bne @loc_C2521E
    lda #$D906
    clc
    rts
@loc_C2521E:
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    adc #$E000
    tay
    lda a:ram_7E0190,y
    bne @loc_C2523B
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_C2DADA,x
    clc
    rts
@loc_C2523B:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda #$D902
    clc
    rts

sub_C25248:
    ldx z:$87
    lda a:ram_7E007E,x
    .a16
    bit #$8000
    beq @loc_C25256
    lda #$D911
    rts
@loc_C25256:
    ora #$8000
    sta a:ram_7E007E,x
    lda #$0003
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_C2DADE,x
    clc
    rts

sub_C2526A:
    lda a:ram_7E007E,x
    .a16
    and #$00FF
    asl a
    tax
    lda f:data_C2DAE6,x
    rts

sub_C25277:
    rts

sub_C25278:
    lda a:layer2PixelWidth,x
    clc
    adc a:ram_7E0064,x
    sta a:ram_7E0064,x
    lda a:layer2PixelHeight,x
    adc a:ram_7E0066,x
    sta a:ram_7E0066,x
    bpl @loc_C25299
    stz a:ram_7E0064,x
    stz a:ram_7E0066,x
    stz a:layer2PixelWidth,x
    stz a:layer2PixelHeight,x
@loc_C25299:
    lda a:layer2PixelWidth,x
    clc
    adc a:setupGravity
    sta a:layer2PixelWidth,x
    lda a:layer2PixelHeight,x
    adc a:setupGravity+2
    sta a:layer2PixelHeight,x
    jsr SetupObj_MoveSubpixelWithCollision
    rts

sub_C252B0:
    lda a:ram_7E0066,x
    .a16
    cmp #$0200
    rts

sub_C252B7:
    jsr sub_C2620D
    lda a:ram_7E002B,x
    sta a:ram_7E0002,y
    lda a:ram_7E0032,x
    sta a:ram_7E0004,y
    lda a:ram_7E0190,y
    bne @loc_C252EE
    sep #$20
    .a8
    lda a:ram_7E0060,y
    bne @loc_C252EC
    lda a:ram_7E000E,y
    bne @loc_C252EC
    lda a:ram_7E01E5,y
    lda #$24
    sta a:ram_7E01E5,y
    lda #$01
    ora a:ram_7E0190,y
    sta a:ram_7E0190,y
    lda #$20
    sta a:ram_7E01B4,y
@loc_C252EC:
    rep #$20
    .a16
@loc_C252EE:
    rts

sub_C252EF:
    rts

sub_C252F0:
    lda a:cameraX1+1,x
    txy
    tax
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:oamHighBit,y
    sta a:oamHighBit,y
    rep #$20
    .a16
    ldx z:$87
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    adc #$E000
    tay
    lda z:$87
    sec
    sbc #$E600
    lsr a
    xba
    tax
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:oamHighIndex,y
    sta a:oamHighIndex,y
    rep #$20
    .a16
    ldx z:$87
    rts

sub_C25329:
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
    bne @loc_C25344
    lda a:ram_7E0190,x
    bmi @loc_C25344
    lda #$0E
    sta a:ram_7E01E5,y
@loc_C25344:
    lda #$01
    sta a:ram_7E01B4,y
    lda #$7F
    and a:ram_7E000E,y
    sta a:ram_7E000E,y
    rep #$20
    .a16
    rts

sub_C25354:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C2535C),x)

data_C2535C:
    .addr .loword(sub_C25360)
    .addr .loword(sub_C2538B)

sub_C25360:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    inc a:ram_7E0094,x
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    lda #$0087
    sta a:bg2ScrollX,x
    jsr SetupObj_SetAnimation
    lda #.loword(sub_C2539F)
    sta a:tileAnimFlags,x
    lda a:bg1ScrollY,x
    beq sub_C2538B
    lda a:ram_7E0098,x
    ora #$0040
    sta a:ram_7E0098,x

sub_C2538B:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:ram_7E0094,y
    .a16
    cmp #$0006
    bcs @loc_C2539D
    jsr sub_C253BD
    clc
    rts
@loc_C2539D:
    sec
    rts

sub_C2539F:
    ldy a:bg1ScrollX,x
    lda a:ram_7E0032,y
    clc
    .a16
    adc #$0028
    sta a:ram_7E0032,x
    lda a:ram_7E002B,y
    sta a:ram_7E002B,x
    lda a:ram_7E0066,y
    clc
    adc #$0050
    sta a:ram_7E0066,x
    rts

sub_C253BD:
    lda a:bg1ScrollY,x
    bne @loc_C253DA
    lda a:ram_7E007A,y
    asl a
    tax
    lda f:data_DCE1EA,x
    ldx z:<setupCurObject
    cmp a:bg2ScrollX,x
    beq @loc_C253F0
    sta a:bg2ScrollX,x
    jsr SetupObj_SetAnimation
    bra @loc_C253F0
@loc_C253DA:
    lda a:ram_7E007A,y
    asl a
    tax
    lda f:data_DCE21C,x
    ldx z:<setupCurObject
    cmp a:bg2ScrollX,x
    beq @loc_C253F0
    sta a:bg2ScrollX,x
    jsr SetupObj_SetAnimation
@loc_C253F0:
    rts

sub_C253F1:
    jsr SetupObj_SelectFrameBankC7
    stz a:ram_7E007E,x
    stz a:ram_7E00BE,x
    .a16
    lda #$0400
    sta a:ram_7E0066,x
    lda #$0005
    sta a:column2Vram+1,x
    lda a:joypadHeld,x
    beq @loc_C2540B
@loc_C2540B:
    rts

sub_C2540C:
    jsr SetupObj_TargetNearestDir4
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0003
    bcs @loc_C25424
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE24E,x
    rts
@loc_C25424:
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE256,x
    rts

sub_C2542E:
    jsr SetupObj_TargetNearestDir4
    lda a:joypadHeld,x
    asl a
    tax
    jmp (.loword(data_C25439),x)

data_C25439:
    .addr .loword(sub_C2543D)
    .addr .loword(sub_C254C7)

sub_C2543D:
    ldx z:$87
    lda a:ram_7E007E,x
    bne @loc_C25497
    .a16
    lda #$0003
    jsr SetupRng_Range
    bne @loc_C25465
    ldx z:$87
    lda a:ram_7E0034,x
    and #$FF0F
    sta a:ram_7E0034,x
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE262,x
    clc
    rts
@loc_C25465:
    ldx z:$87
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0003
    bcs @loc_C25489
    ldx z:$87
    lda a:cameraX1+1,x
    jsr SetupObj_GetDirection8ToTarget
    cmp #$0003
    bcc @loc_C25484
    cmp #$0007
    bcc @loc_C25489
@loc_C25484:
    lda #$DB26
    clc
    rts
@loc_C25489:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE25E,x
    clc
    rts
@loc_C25497:
    lda #$0002
    jsr SetupRng_Range
    beq @loc_C254B7
    ldx z:$87
    lda a:ram_7E0034,x
    bit #$0060
    bne @loc_C254B7
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE266,x
    clc
    rts
@loc_C254B7:
    ldx z:$87
    lda a:ram_7E0034,x
    and #$FF0F
    sta a:ram_7E0034,x
    lda #$DB29
    clc
    rts

sub_C254C7:
    ldx z:$87
    lda a:ram_7E00BE,x
    bne @loc_C254E3
    jsr SetupObj_GetDamageLevel
    ldx z:$87
    .a16
    cmp #$0003
    bcc @loc_C254E3
    lda #$0001
    sta a:ram_7E00BE,x
    lda #$DB38
    clc
    rts
@loc_C254E3:
    ldx z:$87
    lda a:ram_7E007E,x
    bne @loc_C2553D
    lda #$0003
    jsr SetupRng_Range
    bne @loc_C2550B
    ldx z:$87
    lda a:ram_7E0034,x
    and #$FF0F
    sta a:ram_7E0034,x
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE270,x
    clc
    rts
@loc_C2550B:
    ldx z:$87
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0003
    bcs @loc_C2552F
    ldx z:$87
    lda a:cameraX1+1,x
    jsr SetupObj_GetDirection8ToTarget
    cmp #$0003
    bcc @loc_C2552A
    cmp #$0007
    bcc @loc_C2552F
@loc_C2552A:
    lda #$DB26
    clc
    rts
@loc_C2552F:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE26C,x
    clc
    rts
@loc_C2553D:
    lda #$0002
    jsr SetupRng_Range
    beq @loc_C2555D
    ldx z:$87
    lda a:ram_7E0034,x
    bit #$0060
    bne @loc_C2555D
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:data_DCE274,x
    clc
    rts
@loc_C2555D:
    ldx z:$87
    lda a:ram_7E0034,x
    and #$FF0F
    sta a:ram_7E0034,x
    lda #$DB48
    clc
    rts

sub_C2556D:
    .a16
    lda #$DB08
    rts

sub_C25571:
    rts

sub_C25572:
    jsr SetupObj_StartDeath
    rts

sub_C25576:
    lda a:tileAnimVram,x
    .a16
    and #$0003
    bne @loc_C25581
    jsr SetupObj_SpawnAtRandomWithPalette
@loc_C25581:
    jsr SetupObj_CyclePaletteRows
    clc
    rts

sub_C25586:
    stz a:ram_7E0060,x
    .a16
    lda #$8A00
    jsr Setup_RunAnimCommand
    lda #$002F
    .i16
    ldx #$000D
    jsr Setup_SetPaletteRow
    lda #$002F
    ldx #$000E
    jsr Setup_SetPaletteRow
    rts

sub_C255A2:
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:ram_7E0190,y
    and #$C568
    bne @loc_C255E0
    sep #$20
    .a8
    lda a:ram_7E0060,y
    bne @loc_C255E0
    lda #$07
    sta a:ram_7E01E5,y
    lda #$01
    ora a:ram_7E0190,y
    sta a:ram_7E0190,y
    lda #$20
    sta a:ram_7E01B4,y
    rep #$20
    .a16
    lda a:ram_7E002B,x
    clc
    adc #$0010
    sta a:ram_7E0002,y
    lda a:ram_7E0032,x
    inc a
    sta a:ram_7E0004,y
@loc_C255E0:
    rep #$20
    rts

sub_C255E3:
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
    bne @loc_C25603
    lda #$0E
    sta a:ram_7E01E5,y
@loc_C25603:
    lda #$01
    sta a:ram_7E01B4,y
    rep #$20
    .a16
    rts

sub_C2560B:
    .a16
    lda #$000C
    jsr SetupObj_AimVelocityAtTarget
    rts

sub_C25612:
    lda a:ram_7E002B,x
    clc
    adc a:ram_7E003C,x
    sta a:ram_7E002B,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C25626
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C2563A
@loc_C25626:
    lda a:ram_7E002B,x
    sec
    sbc a:ram_7E003C,x
    sta a:ram_7E002B,x
    lda a:ram_7E003C,x
    .a16
    eor #$FFFF
    inc a
    sta a:ram_7E003C,x
@loc_C2563A:
    lda a:ram_7E0032,x
    clc
    adc a:bg3ScrollY,x
    sta a:ram_7E0032,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C2564E
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C25662
@loc_C2564E:
    lda a:ram_7E0032,x
    sec
    sbc a:bg3ScrollY,x
    sta a:ram_7E0032,x
    lda a:bg3ScrollY,x
    eor #$FFFF
    inc a
    sta a:bg3ScrollY,x
@loc_C25662:
    rts

sub_C25663:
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
    lda f:data_C256A3,x
    sta z:$95
    lda f:data_C256A5,x
    sta z:$97
    ldx z:$87
    lda z:$95
    sta a:ram_7E003C,x
    lda z:$97
    sta a:bg3ScrollY,x
    jsr SetupObj_MoveWithCollision
    rts

data_C256A3:
    .incbin "rom/C256A3.bin", $0, $2

data_C256A5:
    .incbin "rom/C256A3.bin", $2, $36

sub_C256DB:
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0020
    sta a:mapHeaderFlags,x
    lda a:joypadHeld,x
    bne @loc_C256EB
    bra @loc_C256F7
@loc_C256EB:
    lda a:ram_7E0098,x
    and #$FFFC
    ora #$0002
    sta a:ram_7E0098,x
@loc_C256F7:
    jsr sub_C25920
    jsr ScriptedObj_SetThinkDelay
    stz a:ram_7E0066,x
    stz a:row2Vram+1,x
    lda #$0004
    sta a:column2Vram+1,x
    sta a:ram_7E001E,x
    lda #$0001
    sta a:ram_7E0000,x
    .i16
    ldy #$3801
    ldx #.loword(SetupShadow_Update)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:bg1ScrollX,x
    lda #$0004
    sta a:column2Vram+1,x
    lda #$0001
    sta z:<ram_7E0202
@loc_C2572B:
    ldx #.loword(sub_C259F7)
    ldy #$3821
    jsr SetupObj_Allocate
    lda z:<ram_7E0202
    sta a:ram_7E007A,x
    lda #$07FF
    sta a:tsShadow,x
    lda #$0001
    sta a:ram_7E000B,x
    lda z:<setupCurObject
    sta a:bg1ScrollX,x
    lda z:<ram_7E0202
    asl a
    clc
    adc z:<setupCurObject
    tay
    txa
    sta a:bg1ScrollX,y
    dec z:<ram_7E0202
    bpl @loc_C2572B
    ldx z:<setupCurObject
    lda #$0018
    jsr SetupObj_SetAnimation
    ldx z:<setupCurObject
    lda #.loword(sub_C25775)
    sta a:drawnY2,x
    inc a:ram_7E0094,x
    lda #$0060
    jsl Stub_Stats_LoadSpecialAttack
    clc
    rts

sub_C25775:
    jsr sub_C2579E
    jsr sub_C2578A
    bcs @loc_C25788
    jsr sub_C2581D
    jsr sub_C2578A
    bcs @loc_C25788
    jsr sub_C25951
@loc_C25788:
    clc
    rts

sub_C2578A:
    ldy a:bg1ScrollX,x
    lda a:ram_7E0081,y
    bne @loc_C2579C
    ldy a:bg1ScrollY,x
    lda a:ram_7E0081,y
    bne @loc_C2579C
    clc
    rts
@loc_C2579C:
    sec
    rts

sub_C2579E:
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:cameraX1+1,x
    lda a:ram_7E0190,x
    .a16
    bit #$8003
    bne @loc_C257C5
    lda a:ram_7E0060,x
    bit #$00E0
    bne @loc_C257C5
    lda a:mapHeaderFlags,x
    bne @loc_C257D1
    lda a:ram_7E002D,x
    lsr a
    lsr a
    cmp a:ram_7E002D,x
    bcc @loc_C257D6
@loc_C257C5:
    lda #$0018
    cmp a:tileAnim2Count,x
    beq @loc_C257D0
    jsr SetupObj_SetAnimation
@loc_C257D0:
    rts
@loc_C257D1:
    dec a:mapHeaderFlags,x
    bra @loc_C257C5
@loc_C257D6:
    lda a:cameraX1+1,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:cameraY1+1,x
    asl a
    tax
    lda f:data_C2580D,x
    ldx z:<setupCurObject
    sta z:<ram_7E0200
    and #$000F
    clc
    adc #$0018
    cmp a:tileAnim2Count,x
    beq @loc_C2580C
    jsr SetupObj_SetAnimation
    lda a:ram_7E0098,x
    and #$FF3F
    sta z:<ram_7E0202
    lda z:<ram_7E0201
    and #$00C0
    ora z:<ram_7E0202
    sta a:ram_7E0098,x
@loc_C2580C:
    rts

data_C2580D:
    .byte $04, $00, $03, $00, $01, $00, $03, $40, $04, $40, $02, $00, $02, $00, $02, $00

sub_C2581D:
    ldx z:<setupCurObject
    lda a:ram_7E002D,x
    cmp a:cameraX2+1,x
    bcc @loc_C25828
    rts
@loc_C25828:
    stz a:cameraX2+1,x
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    ldx z:<setupCurObject
    .a16
    cmp #$0008
    bcs @loc_C2588F
    lda #$0007
    jsr SetupRng_Range
    ldx z:<setupCurObject
    cmp #$0000
    beq @loc_C2588F
    lda #$0008
    sta a:mapHeaderFlags,x
    lda #$0003
    jsr SetupRng_Range
    clc
    adc #$0060
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadSpecialAttack
    ldx z:<setupCurObject
    lda a:cameraX1+1,x
    asl a
    xba
    clc
    adc #$E000
    tay
    lda a:ram_7E0002,y
    cmp a:ram_7E002B,x
    bcc @loc_C2587F
    ldy a:bg1ScrollY,x
    lda #$0003
    sta a:ram_7E0081,y
    lda a:cameraX1+1,x
    sta a:cameraX1+1,y
    rts
@loc_C2587F:
    ldy a:bg1ScrollX,x
    lda #$0003
    sta a:ram_7E0081,y
    lda a:cameraX1+1,x
    sta a:cameraX1+1,y
    rts
@loc_C2588F:
    lda #$0020
    sta a:mapHeaderFlags,x
    ldy a:bg1ScrollX,x
    lda #$0005
    sta a:ram_7E0081,y
    ldy a:bg1ScrollY,x
    sta a:ram_7E0081,y
    lda #$0002
    jsr SetupRng_Range
    sta z:<ram_7E0200
    ldx z:<setupCurObject
    cmp #$0000
    beq @loc_C258D7
    lda #$0004
    sta a:cameraX1+1,x
    lda a:joypadHeld,x
    bne @loc_C258C5
    lda #$0009
    jsr sub_C258EF
    rts
@loc_C258C5:
    dec z:<ram_7E0200
    lda z:<ram_7E0200
    beq @loc_C258D0
    lda #$0000
    bra @loc_C258D3
@loc_C258D0:
    lda #$001B
@loc_C258D3:
    jsr sub_C258EF
    rts
@loc_C258D7:
    lda a:ram_7E0184,x
    lsr a
    lsr a
    cmp a:ram_7E0182,x
    bcs @loc_C258E8
    lda #$0107
    jsr sub_C25906
    rts
@loc_C258E8:
    lda #$020B
    jsr sub_C25906
    rts

sub_C258EF:
    sta z:<ram_7E0200
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadSpecialAttack
    ldx z:<setupCurObject
    ldy a:cameraX1+1,x
    stz z:<ram_7E0295
    stz z:<ram_7E0297
    lda z:<ram_7E0200
    jsr SetupObj_SpawnProjectile
    rts

sub_C25906:
    ldx z:<setupCurObject
    sta z:<ram_7E0200
    sep #$20
    .a8
    lda a:ram_7E0186,x
    rep #$20
    .a16
    beq @loc_C2591E
    lda z:<ram_7E0200
    jsr SetupObj_SetSpellTargets
    lda z:<setupCurObject
    sta a:setupPendingCaster
    rts
@loc_C2591E:
    pla
    rts

sub_C25920:
    lda a:ram_7E0184,x
    sta f:WRDIVL
    sep #$20
    .a8
    lda a:joypadHeld,x
    bne @loc_C25932
    lda #$02
    bra @loc_C25934
@loc_C25932:
    lda #$06
@loc_C25934:
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    rep #$20
    .a16
    lda a:ram_7E0182,x
    sec
    sbc f:RDDIVL
    bpl @loc_C2594D
    lda #$0000
@loc_C2594D:
    sta a:ram_7E00BE,x
    rts

sub_C25951:
    ldx z:<setupCurObject
    lda a:ram_7E00BE,x
    beq @loc_C259A6
    cmp a:ram_7E0182,x
    bcc @loc_C259A6
    jsr sub_C25920
    lda a:leaderActor,x
    sta a:entityCount,x
    ldx z:<setupCurObject
    lda a:cameraX1+1,x
    asl a
    xba
    tay
    lda a:ram_7E0002,y
    cmp a:ram_7E002B,x
    bcc @loc_C25986
    ldy a:bg1ScrollX,x
    lda a:pendingRowOffset,y
    bmi @loc_C25986
    .a16
    lda #$0006
    sta a:ram_7E0081,y
    bra @loc_C259BC
@loc_C25986:
    ldy a:bg1ScrollY,x
    lda a:pendingRowOffset,y
    bmi @loc_C25996
    lda #$0006
    sta a:ram_7E0081,y
    bra @loc_C259BC
@loc_C25996:
    ldy a:bg1ScrollX,x
    lda a:pendingRowOffset,y
    bmi @loc_C259A6
    lda #$0006
    sta a:ram_7E0081,y
    bra @loc_C259BC
@loc_C259A6:
    jsr SetupObj_TakeHitReaction
    bcc @loc_C259BC
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda #$0002
    sta a:ram_7E0081,y
    ldy a:bg1ScrollY,x
    sta a:ram_7E0081,y
@loc_C259BC:
    ldx z:<setupCurObject
    lda a:ram_7E0190,x
    bmi @loc_C259C4
    rts
@loc_C259C4:
    ldy a:bg1ScrollX,x
    lda #$0004
    sta a:ram_7E0081,y
    ldy a:bg1ScrollY,x
    sta a:ram_7E0081,y
    lda #.loword(sub_C259DD)
    sta a:drawnY2,x
    stz a:ram_7E0094,x
    rts

sub_C259DD:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C259E5),x)

data_C259E5:
    .addr .loword(SetupObj_CheckDefeated)
    .addr .loword(SetupObj_DeathExplosions)

data_C259E9:
    .addr .loword(SetupObj_DeathFade)
    .addr .loword(sub_C25CC8)
    .addr .loword(sub_C25AFC)
    .addr .loword(sub_C25B86)
    .addr .loword(sub_C25B74)
    .addr .loword(sub_C25C61)
    .addr .loword(sub_C25A41)

sub_C259F7:
    stz a:ram_7E009E,x
    stz a:pendingRowOffset,x
    stz a:entityCount,x
    stz a:ram_7E00BE,x
    stz a:layer1PixelWidth,x
    stz a:layer1PixelHeight,x
    stz a:mapHeaderFlags,x
    stz a:leaderActor,x
    stz a:bg2ScrollY,x
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    lda #.loword(sub_C25CC8)
    sta a:drawnY2,x
    .i16
    ldy #$0080

sub_C25A21:
    lda a:ram_7E007A,x
    xba
    asl a
    tax
    .a16
    lda #$0000
@loc_C25A2A:
    sta a:.loword(actors+5376),x
    inx
    inx
    dey
    bne @loc_C25A2A
    ldx z:<setupCurObject
    jsr sub_C25F60
    clc
    rts

data_C25A39:
    .byte $00, $FC

data_C25A3B:
    .byte $00, $E8, $00, $04, $00, $E8

sub_C25A41:
    dec a:pendingRowOffset,x
    stz a:tileAnimFlags,x
    stz a:ram_7E0049,x
    .a16
    lda #.loword(sub_C25A66)
    sta a:drawnY2,x
    ldy a:bg1ScrollX,x
    lda a:joypadHeld,y
    bne sub_C25A60
    lda #$FFFF
    sta a:ram_7E0015,x
    bra sub_C25A66

sub_C25A60:
    .a16
    lda #$0040
    sta a:ram_7E0015,x

sub_C25A66:
    .a16
    lda #$1AA4
    clc
    adc a:ram_7E0049,x
    sta z:<ram_7E0200
    lda z:<setupCurPieces
    clc
    adc #$0014
    tax
    .i16
    ldy #$0006
@loc_C25A79:
    lda z:<ram_7E0200
    and #$01FF
    cmp #$00AA
    bcc @loc_C25A88
    lda #$1AAA
    bra @loc_C25A8A
@loc_C25A88:
    lda z:<ram_7E0200
@loc_C25A8A:
    sta a:ram_7E0003,x
    lda z:<ram_7E0200
    sec
    sbc #$0002
    sta z:<ram_7E0200
    and #$01FF
    cmp #$00A4
    bcc @loc_C25AAC
    dex
    dex
    dex
    dex
    dey
    bne @loc_C25A79
    ldx z:<setupCurObject
    lda #.loword(sub_C25ACF)
    sta a:drawnY2,x
@loc_C25AAC:
    ldx z:<setupCurObject
    inc a:ram_7E0049,x
    inc a:ram_7E0049,x
    lda #$0015
    ldx #$000F
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
    lda a:ram_7E0081,x
    cmp #$0004
    bne @loc_C25ACA
    jsr sub_C25E9D
@loc_C25ACA:
    stz a:ram_7E0081,x
    clc
    rts

sub_C25ACF:
    ldy z:<setupCurPieces
    .a16
    lda #$0000
    sta a:ram_7E0000,y
    dec a:ram_7E0015,x
    bne @loc_C25AEC
    lda #.loword(sub_C259F7)
    sta a:drawnY2,x
    stz a:pendingRowOffset,x
    lda a:bg1ScrollX,x
    tax
    jsr sub_C25920
@loc_C25AEC:
    lda a:ram_7E0081,x
    cmp #$0004
    bne @loc_C25AF7
    jsr sub_C25E9D
@loc_C25AF7:
    stz a:ram_7E0081,x
    clc
    rts

sub_C25AFC:
    .a16
    lda #.loword(sub_C25B10)
    sta a:tileAnimFlags,x
    stz a:ram_7E0049,x
    lda #.loword(sub_C25B0E)
    sta a:drawnY2,x
    stz a:tileAnimVram,x

sub_C25B0E:
    clc
    rts

sub_C25B10:
    lda a:tileAnimVram,x
    .a16
    cmp #$0040
    beq @loc_C25B23
    ldy a:bg1ScrollX,x
    lda a:ram_7E0190,y
    bit #$0003
    bne @loc_C25B3D
@loc_C25B23:
    ldy a:bg1ScrollX,x
    lda a:ram_7E002D,y
    lsr a
    cmp a:cameraX2+1,y
    bcs @loc_C25B37
    lda #.loword(sub_C25B86)
    sta a:drawnY2,x
    bra @loc_C25B3D
@loc_C25B37:
    lda #.loword(sub_C25CC8)
    sta a:drawnY2,x
@loc_C25B3D:
    lda a:ram_7E0049,x
    bit #$001F
    bne @loc_C25B54
    jsr sub_C25DEF
    lda a:row1Vram,x
    sta a:entityCount,x
    lda a:column1Vram,x
    sta a:ram_7E00BE,x
@loc_C25B54:
    lda a:ram_7E0049,x
    inc a
    sta a:ram_7E0049,x
    lsr a
    and #$000E
    tax
    lda f:data_C25DDF,x
    ldx z:<setupCurObject
    sta a:bg2ScrollX,x
    jsr sub_C25CF1
    jsr sub_C25E44
    jsr sub_C25E7B
    clc
    rts

sub_C25B74:
    stz a:tileAnimFlags,x
    ldy a:bg1ScrollX,x
    lda a:ram_7E0094,y
    .a16
    cmp #$0002
    bne @loc_C25B84
    sec
    rts
@loc_C25B84:
    clc
    rts

sub_C25B86:
    lda a:cameraX1+1,x
    asl a
    xba
    clc
    .a16
    adc #$E000
    tay
    lda a:ram_7E0002,y
    sta z:<ram_7E0246
    lda a:ram_7E0004,y
    sta z:<ram_7E024E
    lda a:mapHeaderFlags,x
    php
    xba
    and #$00FF
    plp
    bpl @loc_C25BA8
    ora #$FF00
@loc_C25BA8:
    clc
    adc a:ram_7E002B,x
    sta z:<ram_7E0256
    lda a:leaderActor,x
    php
    xba
    and #$00FF
    plp
    bpl @loc_C25BBC
    ora #$FF00
@loc_C25BBC:
    clc
    adc a:ram_7E0032,x
    sta z:<ram_7E025E
    jsr Math_Angle256
    asl a
    asl a
    sta z:<ram_7E0202
    jsr Math_Cos
    pha
    ldx z:<setupCurObject
    asl a
    asl a
    asl a
    sta a:row1Vram,x
    pla
    eor #$FFFF
    inc a
    asl a
    asl a
    sta a:entityCount,x
    lda z:<ram_7E0202
    jsr Math_Sin
    ldx z:<setupCurObject
    pha
    asl a
    asl a
    asl a
    sta a:column1Vram,x
    pla
    eor #$FFFF
    inc a
    asl a
    asl a
    sta a:ram_7E00BE,x
    lda #.loword(sub_C25C0B)
    sta a:tileAnimFlags,x
    lda #.loword(sub_C25C06)
    sta a:drawnY2,x
    stz a:tileAnimVram,x

sub_C25C06:
    jsr sub_C25D87
    clc
    rts

sub_C25C0B:
    lda a:bg2ScrollY,x
    inc a
    .a16
    and #$000F
    sta a:bg2ScrollY,x
    jsr sub_C25D5C
    jsr sub_C25EC9
    jsr sub_C25F60
    jsr sub_C25E7B
    jsr sub_C25E5D
    jsr sub_C25D2D
    .i16
    ldy #$0002
@loc_C25C2A:
    lda a:mapHeaderFlags,x
    bpl @loc_C25C33
    eor #$FFFF
    inc a
@loc_C25C33:
    cmp #$3800
    bcs @loc_C25C43
    inx
    inx
    dey
    bne @loc_C25C2A
    ldx z:<setupCurObject
    jsr sub_C25E9D
    rts
@loc_C25C43:
    ldx z:<setupCurObject
    jsr sub_C25E8C
    stz a:column1Vram,x
    stz a:row1Vram,x
    stz a:entityCount,x
    stz a:ram_7E00BE,x
    lda #.loword(sub_C25C61)
    sta a:drawnY2,x
    jsr sub_C25E9D
    stz a:layer1PixelHeight,x
    rts

sub_C25C61:
    .a16
    lda #.loword(sub_C25C80)
    sta a:tileAnimFlags,x
    lda #.loword(sub_C25C70)
    sta a:drawnY2,x
    stz a:tileAnimVram,x

sub_C25C70:
    lda a:tileAnimVram,x
    .a16
    cmp #$0010
    bcc @loc_C25C7E
    lda #.loword(sub_C25CC8)
    sta a:drawnY2,x
@loc_C25C7E:
    clc
    rts

sub_C25C80:
    jsr sub_C25E44
    ldx z:<setupCurObject
    lda a:ram_7E007A,x
    asl a
    asl a
    tax
    lda f:data_C25A39,x
    sta z:<ram_7E0202
    lda f:data_C25A3B,x
    sta z:<ram_7E0200
    ldx z:<setupCurObject
    lda z:<ram_7E0202
    sec
    sbc a:mapHeaderFlags,x
    jsr sub_C25EC3
    jsr sub_C25EC3
    jsr sub_C25EC3
    jsr sub_C25EC3
    sta a:entityCount,x
    lda z:<ram_7E0200
    sec
    sbc a:leaderActor,x
    jsr sub_C25EC3
    jsr sub_C25EC3
    jsr sub_C25EC3
    jsr sub_C25EC3
    sta a:ram_7E00BE,x
    jsr sub_C25CF1
    clc
    rts

sub_C25CC8:
    inc a:mapHeaderFlags,x
    .a16
    lda #.loword(sub_C25CD9)
    sta a:tileAnimFlags,x
    lda #.loword(sub_C25CD7)
    sta a:drawnY2,x

sub_C25CD7:
    clc
    rts

sub_C25CD9:
    dec a:ram_7E0015,x
    lda a:ram_7E0015,x
    .a16
    bit #$001F
    bne @loc_C25CE7
    jsr sub_C25DEF
@loc_C25CE7:
    jsr sub_C25D87
    jsr sub_C25E44
    jsr sub_C25D2D
    rts

sub_C25CF1:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:ram_7E0060,y
    .a16
    and #$00FF
    cmp #$0040
    beq @loc_C25D07
    bit #$00E0
    beq @loc_C25D07
    rts
@loc_C25D07:
    ldx z:<setupCurObject
    .i16
    ldy #$0002
@loc_C25D0C:
    lda a:entityCount,x
    clc
    adc a:mapHeaderFlags,x
    sta z:<ram_7E0200
    bpl @loc_C25D1B
    eor #$FFFF
    inc a
@loc_C25D1B:
    cmp #$5000
    bcs @loc_C25D25
    lda z:<ram_7E0200
    sta a:mapHeaderFlags,x
@loc_C25D25:
    inx
    inx
    dey
    bne @loc_C25D0C
    ldx z:<setupCurObject
    rts

sub_C25D2D:
    ldx z:<setupCurObject
    .i16
    ldy #$0002
@loc_C25D32:
    lda a:row1Vram,x
    sec
    sbc a:entityCount,x
    jsr sub_C25EC3
    jsr sub_C25EC3
    jsr sub_C25EC3
    jsr sub_C25EC3
    jsr sub_C25EC3
    sta z:<ram_7E0200
    lda a:entityCount,x
    clc
    adc z:<ram_7E0200
    sta a:entityCount,x
    inx
    inx
    dey
    bne @loc_C25D32
    jsr sub_C25CF1
    rts

sub_C25D5C:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:ram_7E007A,x
    bne @loc_C25D72
    lda a:ram_7E002B,y
    sec
    .a16
    sbc #$0006
    sta a:ram_7E002B,x
    bra @loc_C25D7C
@loc_C25D72:
    lda a:ram_7E002B,y
    clc
    adc #$0006
    sta a:ram_7E002B,x
@loc_C25D7C:
    lda a:ram_7E0032,y
    sec
    sbc #$0020
    sta a:ram_7E0032,x
    rts

sub_C25D87:
    ldx z:<setupCurObject
    lda a:ram_7E002B,x
    pha
    lda a:ram_7E0032,x
    pha
    lda a:mapHeaderFlags,x
    php
    xba
    .a16
    and #$00FF
    plp
    bpl @loc_C25D9F
    ora #$FF00
@loc_C25D9F:
    clc
    adc a:ram_7E002B,x
    sta a:ram_7E002B,x
    lda a:leaderActor,x
    php
    xba
    and #$00FF
    plp
    bpl @loc_C25DB4
    ora #$FF00
@loc_C25DB4:
    clc
    adc a:ram_7E0032,x
    sta a:ram_7E0032,x
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:cameraX1+1,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:cameraY1+1,x
    asl a
    tax
    lda f:data_C25DDF,x
    ldx z:<setupCurObject
    sta a:bg2ScrollX,x
    pla
    sta a:ram_7E0032,x
    pla
    sta a:ram_7E002B,x
    rts

data_C25DDF:
    .byte $28, $3A, $24, $3A, $20, $3A, $24, $7A, $28, $7A, $24, $7A, $20, $7A, $24, $3A

sub_C25DEF:
    .a16
    lda #$007F
    jsr SetupRng_Range
    sec
    sbc #$0040
    sta z:<ram_7E0200
    ldy z:<setupCurObject
    lda a:ram_7E007A,y
    asl a
    asl a
    tax
    lda f:data_C25A39,x
    sta z:<ram_7E0246
    lda f:data_C25A3B,x
    sta z:<ram_7E024E
    lda a:mapHeaderFlags,y
    sta z:<ram_7E0256
    lda a:leaderActor,y
    sta z:<ram_7E025E
    jsr Math_Angle256
    asl a
    asl a
    clc
    adc z:<ram_7E0200
    ldx z:<setupCurObject
    sta z:<ram_7E0200
    jsr Math_Cos
    asl a
    ldx z:<setupCurObject
    sta a:row1Vram,x
    lda z:<ram_7E0200
    jsr Math_Sin
    sta z:<ram_7E0200
    lda #$007F
    jsr SetupRng_Range
    clc
    adc z:<ram_7E0200
    ldx z:<setupCurObject
    sta a:column1Vram,x
    rts

sub_C25E44:
    ldx z:<setupCurObject
    lda a:bg2ScrollY,x
    inc a
    .a16
    and #$000F
    sta a:bg2ScrollY,x
    jsr sub_C25E9D
    jsr sub_C25D5C
    jsr sub_C25EC9
    jsr sub_C25F60
    rts

sub_C25E5D:
    ldx z:<setupCurObject
    sep #$20
    .a8
    lda a:layer2Present,x
    sta a:layer1PixelWidth,x
    lda a:leaderActor+1,x
    sta a:layer1PixelWidth+1,x
    lda #$10
    sta a:layer1PixelHeight,x
    sta a:layer1PixelHeight+1,x
    rep #$20
    .a16
    jsr SetupObj_RegisterHitForParent
    rts

sub_C25E7B:
    lda z:<setupCurPieces
    clc
    .a16
    adc #$0015
    tay
    lda a:ram_7E0002,y
    ora #$0040
    sta a:ram_7E0002,y
    rts

sub_C25E8C:
    lda z:<setupCurPieces
    clc
    .a16
    adc #$0015
    tay
    lda a:ram_7E0002,y
    and #$FFBF
    sta a:ram_7E0002,y
    rts

sub_C25E9D:
    ldy z:<setupCurObject
    lda a:ram_7E0081,y
    bne @loc_C25EA6
    clc
    rts
@loc_C25EA6:
    stz a:layer1PixelHeight,x
    stz a:tileAnimFlags,x
    asl a
    tax
    .a16
    lda #$0000
    sta a:ram_7E0081,y
    lda f:data_C259E9,x
    sta a:drawnY2,y
    sta a:ram_7E0094,y
    jsr sub_C25E8C
    clc
    rts

sub_C25EC3:
    rol a
    php
    ror a
    plp
    ror a
    rts

sub_C25EC9:
    ldx z:<setupCurObject
    lda a:ram_7E007A,x
    xba
    asl a
    sta z:<ram_7E0206
    lda a:bg2ScrollY,x
    dec a
    bpl @loc_C25EDB
    .a16
    lda #$000F
@loc_C25EDB:
    asl a
    asl a
    sta z:<ram_7E0208
    lda a:mapHeaderFlags,x
    sta z:<ram_7E0200
    lda a:leaderActor,x
    sta z:<ram_7E0202
    stz z:<ram_7E020A
    bra @loc_C25F03
@loc_C25EED:
    lda z:<ram_7E020A
    dec a
    xba
    lsr a
    lsr a
    clc
    adc z:<ram_7E0206
    adc z:<ram_7E0208
    tay
    lda a:.loword(actors+5376),y
    sta z:<ram_7E0200
    lda a:.loword(actors+5378),y
    sta z:<ram_7E0202
@loc_C25F03:
    lda z:<ram_7E020A
    inc a
    cmp #$0004
    bne @loc_C25F1B
    lda z:<ram_7E0200
    jsr sub_C25EC3
    sta z:<ram_7E0200
    lda z:<ram_7E0202
    jsr sub_C25EC3
    sta z:<ram_7E0202
    bra @loc_C25F3A
@loc_C25F1B:
    xba
    lsr a
    lsr a
    clc
    adc z:<ram_7E0206
    adc z:<ram_7E0208
    tay
    lda a:.loword(actors+5376),y
    clc
    adc z:<ram_7E0200
    jsr sub_C25EC3
    sta z:<ram_7E0200
    lda a:.loword(actors+5378),y
    clc
    adc z:<ram_7E0202
    jsr sub_C25EC3
    sta z:<ram_7E0202
@loc_C25F3A:
    lda z:<ram_7E020A
    xba
    lsr a
    lsr a
    sta z:<ram_7E0204
    lda a:bg2ScrollY,x
    asl a
    asl a
    clc
    adc z:<ram_7E0204
    adc z:<ram_7E0206
    tay
    lda z:<ram_7E0200
    sta a:.loword(actors+5376),y
    lda z:<ram_7E0202
    sta a:.loword(actors+5378),y
    inc z:<ram_7E020A
    lda z:<ram_7E020A
    cmp #$0004
    bne @loc_C25EED
    rts

sub_C25F60:
    ldy z:<setupCurObject
    lda a:ram_7E007A,y
    xba
    asl a
    sta z:<ram_7E0206
    ldx z:<setupCurPieces
    .a16
    lda #$0006
    sta a:ram_7E0000,x
    inx
    lda #$F7F8
    sta a:ram_7E0000,x
    lda #$1AA0
    sta a:ram_7E0002,x
    inx
    inx
    inx
    inx
    lda #$0003
    sta z:<ram_7E0208
@loc_C25F87:
    ldy z:<setupCurObject
    lda a:bg2ScrollY,y
    asl a
    asl a
    sta z:<ram_7E0204
    lda z:<ram_7E0208
    xba
    lsr a
    lsr a
    clc
    adc z:<ram_7E0204
    adc z:<ram_7E0206
    tay
    sep #$20
    .a8
    lda a:.loword(actors+5377),y
    sec
    sbc #$08
    sta a:ram_7E0000,x
    lda a:.loword(actors+5379),y
    sec
    sbc #$08
    sta a:ram_7E0001,x
    rep #$20
    .a16
    lda #$1AA0
    sta a:ram_7E0002,x
    inx
    inx
    inx
    inx
    dec z:<ram_7E0208
    bpl @loc_C25F87
    ldy z:<setupCurObject
    sep #$20
    .a8
    lda a:layer2Present,y
    sec
    sbc #$10
    sta a:ram_7E0000,x
    lda a:leaderActor+1,y
    sec
    sbc #$10
    sta a:ram_7E0001,x
    rep #$20
    .a16
    lda a:bg2ScrollX,y
    sta a:ram_7E0002,x
    ldx z:<setupCurObject
    rts
