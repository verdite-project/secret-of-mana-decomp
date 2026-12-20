; object/object_c237f8.s
; C2:37F8-C2:4FEB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export sub_C237F8, sub_C23802, sub_C2382F, sub_C23839, sub_C23843, sub_C2384D, sub_C23857
.export sub_C23866, sub_C23875, sub_C23881, sub_C2388D, sub_C23899, sub_C238A5, sub_C238AF
.export sub_C238B9, sub_C238CB, sub_C2390F, sub_C23922, sub_C23934, sub_C23940, sub_C2394F
.export sub_C2395C, sub_C23963, sub_C2396D, sub_C23A41, sub_C23A52, sub_C23A63, sub_C23A9A
.export sub_C23CE8, sub_C23D34, sub_C23F4C, sub_C23F64, sub_C2415D, sub_C241A0, sub_C244A8

sub_C237F8:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    iny
    iny
    jsr SetupObj_SetAnimation
    rts

sub_C23802:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    sta a:eventOtherActor,x
    iny
    iny
    lda [<setupScriptPtr],y
    sta a:ram_7E003C,x
    iny
    iny
    lda [<setupScriptPtr],y
    sta a:bg3ScrollX,x
    iny
    iny
    lda [<setupScriptPtr],y
    sta a:bg3ScrollY,x
    iny
    iny
    lda [<setupScriptPtr],y
    sta a:layer2PixelWidth,x
    iny
    iny
    lda [<setupScriptPtr],y
    sta a:layer2PixelHeight,x
    iny
    iny
    rts

sub_C2382F:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    sta a:tileAnimFlags,x
    iny
    iny
    rts

sub_C23839:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    sta a:textBusy,x
    iny
    iny
    rts

sub_C23843:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    sta a:ram_7E004A,x
    iny
    iny
    rts

sub_C2384D:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    sta a:ram_7E0014,x
    iny
    iny
    rts

sub_C23857:
    ldx z:<setupCurObject
    lda a:ram_7E0098,x
    .a16
    and #$FFBF
    ora #$0040
    sta a:ram_7E0098,x
    rts

sub_C23866:
    ldx z:<setupCurObject
    lda a:ram_7E0098,x
    .a16
    and #$FF7F
    ora #$0080
    sta a:ram_7E0098,x
    rts

sub_C23875:
    ldx z:<setupCurObject
    .a16
    lda #$0040
    eor a:ram_7E0098,x
    sta a:ram_7E0098,x
    rts

sub_C23881:
    ldx z:<setupCurObject
    .a16
    lda #$0080
    eor a:ram_7E0098,x
    sta a:ram_7E0098,x
    rts

sub_C2388D:
    ldx z:<setupCurObject
    lda a:ram_7E0098,x
    .a16
    and #$FFBF
    sta a:ram_7E0098,x
    rts

sub_C23899:
    ldx z:<setupCurObject
    lda a:ram_7E0098,x
    .a16
    and #$FF7F
    sta a:ram_7E0098,x
    rts

sub_C238A5:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    sta a:ram_7E01E3,x
    iny
    iny
    rts

sub_C238AF:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    sta a:column2Vram+1,x
    iny
    iny
    rts

sub_C238B9:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    iny
    iny
    phy
    jsr sub_C2396D
    .a16
    lda #$0001
    sta a:scrollPreset,x
    ply
    rts

sub_C238CB:
    ldx z:<setupCurObject
    sep #$20
    .a8
    stz z:<ram_7E0296
    stz z:<ram_7E0298
    stz z:<ram_7E029A
    lda [<setupScriptPtr],y
    sta z:<ram_7E0299
    iny
    lda [<setupScriptPtr],y
    sta z:<ram_7E0295
    bpl @loc_C238E4
    lda #$FF
    sta z:<ram_7E0296
@loc_C238E4:
    iny
    lda [<setupScriptPtr],y
    sta z:<ram_7E0297
    bpl @loc_C238EF
    lda #$FF
    sta z:<ram_7E0298
@loc_C238EF:
    iny
    rep #$20
    .a16
    phy
    ldy a:cameraX1+1,x
    lda a:ram_7E0098,x
    bit #$0040
    beq @loc_C23906
    lda z:<ram_7E0295
    eor #$FFFF
    inc a
    sta z:<ram_7E0295
@loc_C23906:
    lda z:<ram_7E0299
    jsr sub_C233BE
    ply
    ldx z:<setupCurObject
    rts

sub_C2390F:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    iny
    iny
    phy
    jsr sub_C2391D
    .byte $7A, $A6, $87, $60

sub_C2391D:
    sta z:<setupScriptArg
    jmp (setupScriptArg)

sub_C23922:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    clc
    adc z:<setupCurObject
    sta z:<setupScriptArg
    iny
    iny
    lda [<setupScriptPtr],y
    iny
    iny
    sta (<setupScriptArg)
    rts

sub_C23934:
    lda [<setupScriptPtr],y
    iny
    iny
    phy
    jsr sub_C23963
    ply
    ldx z:<setupCurObject
    rts

sub_C23940:
    lda [<setupScriptPtr],y
    iny
    iny
    phy
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadSpecialAttack
    ply
    ldx z:<setupCurObject
    rts

sub_C2394F:
    lda [<setupScriptPtr],y
    iny
    iny
    .i16
    ldx #$000F
    jsr sub_C230E3
    ldx z:<setupCurObject
    rts

sub_C2395C:
    lda [<setupScriptPtr],y
    sta z:<setupScriptPtr
    ldy z:<setupZero
    rts

sub_C23963:
    ldx a:ram_7E0362
    bmi @loc_C2396C
    jsl Stub_AnimScript_ExecCmdFar
@loc_C2396C:
    rts

sub_C2396D:
    sta z:<ram_7E0295
    sep #$20
    .a8
    lda z:<ram_7E0295
    sta a:ram_7E0170,x
    stz a:ram_7E0177,x
    stz a:ram_7E0178,x
    stz a:ram_7E0179,x
    stz a:ram_7E017A,x
    lda z:<ram_7E0296
    bit #$02
    bne @loc_C239E2
    bit #$01
    bne @loc_C2399B
    lda #$01
    sta a:ram_7E0176,x
    lda a:cameraX1+1,x
    inc a
    sta a:ram_7E0178,x
    rep #$20
    .a16
    rts
@loc_C2399B:
    rep #$20
    stz z:<ram_7E0224
    stz z:<ram_7E0226
@loc_C239A1:
    lda z:<ram_7E0226
    xba
    asl a
    adc #$E000
    tay
    lda a:ram_7E0000,y
    and #$00FF
    cmp #$0001
    bne @loc_C239D0
    lda a:ram_7E0190,y
    bit #$8000
    bne @loc_C239D0
    lda z:<setupCurObject
    clc
    adc z:<ram_7E0224
    tax
    sep #$20
    .a8
    lda z:<ram_7E0226
    inc a
    sta a:ram_7E0178,x
    rep #$20
    .a16
    inc z:<ram_7E0224
    ldx z:<setupCurObject
@loc_C239D0:
    inc z:<ram_7E0226
    lda z:<ram_7E0226
    cmp #$0003
    bcc @loc_C239A1
    sep #$20
    .a8
    lda z:<ram_7E0224
    sta a:ram_7E0176,x
    bra @loc_C23A3E
@loc_C239E2:
    bit #$01
    bne @loc_C239F5
    lda #$01
    sta a:ram_7E0176,x
    lda z:<setupCurIndex
    clc
    adc #$04
    sta a:ram_7E0178,x
    bra @loc_C23A3E
@loc_C239F5:
    rep #$20
    .a16
    stz z:<ram_7E0224
    stz z:<ram_7E0226
@loc_C239FB:
    lda z:<ram_7E0226
    xba
    asl a
    adc #$E600
    tay
    lda a:ram_7E0000,y
    and #$00FF
    cmp #$0001
    bne @loc_C23A2C
    lda a:ram_7E0190,y
    bit #$8000
    bne @loc_C23A2C
    lda z:<setupCurObject
    clc
    adc z:<ram_7E0224
    tax
    sep #$20
    .a8
    lda z:<ram_7E0226
    clc
    adc #$04
    sta a:ram_7E0178,x
    rep #$20
    .a16
    inc z:<ram_7E0224
    ldx z:<setupCurObject
@loc_C23A2C:
    inc z:<ram_7E0226
    lda z:<ram_7E0226
    cmp #$0003
    bcc @loc_C239FB
    sep #$20
    .a8
    lda z:<ram_7E0224
    sta a:ram_7E0176,x
    bra @loc_C23A3E
@loc_C23A3E:
    rep #$20
    .a16
    rts

sub_C23A41:
    ldx z:<setupCurObject
    jsr sub_C23224
    ldx z:<setupCurObject
    sta a:cameraX1+1,x
    jsr SetupObj_GetDirection8ToTarget
    sta a:cameraY1+1,x
    rts

sub_C23A52:
    ldx z:$87
    jsr sub_C23224
    ldx z:$87
    sta a:cameraX1+1,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:cameraY1+1,x
    rts

sub_C23A63:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:ram_7E0002,x
    sta z:$95
    lda a:ram_7E0004,x
    sta z:$97
    ldx z:$87
    lda a:ram_7E002B,x
    sec
    sbc z:$95
    bpl @loc_C23A85
    eor #$FFFF
    inc a
@loc_C23A85:
    cmp #$0010
    bcc @loc_C23A99
    lda a:ram_7E0032,x
    sec
    sbc z:$97
    bpl @loc_C23A96
    eor #$FFFF
    inc a
@loc_C23A96:
    cmp #$0008
@loc_C23A99:
    rts

sub_C23A9A:
    lda a:ram_7E0098,x
    .a16
    bit #$0008
    bne @loc_C23AAA
    lda #$0000
    jsr SetupObj_SetAnimation
    bra @loc_C23AB0
@loc_C23AAA:
    lda #$0133
    jsr SetupObj_SetAnimation
@loc_C23AB0:
    lda a:ram_7E002B,x
    sta z:$95
    lda a:ram_7E0032,x
    clc
    adc a:ram_7E0062,x
    sta z:$97
    .i16
    ldx #.loword(sub_C23ADB)
    ldy #$2A21
    jsr SetupObj_Allocate
    lda z:$95
    sta a:ram_7E002B,x
    lda z:$97
    sta a:ram_7E0032,x
    ldx #.loword(sub_C23C78)
    ldy #$2100
    jsr SetupObj_Allocate
    rts

sub_C23ADB:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C23AE3),x)

data_C23AE3:
    .addr .loword(sub_C23AE7)
    .addr .loword(sub_C23B2A)

sub_C23AE7:
    .a16
    lda #$001F
    sta a:spritePaletteShadow+252
    lda #$7FFF
    sta a:spritePaletteShadow+254
    ldx z:<setupCurObject
    lda #$EFB4
    sta a:nmiVector,x
    lda #$000F
    sta a:ram_7E0018,x
    lda #$0001
    sta a:ram_7E0000,x
    lda #$07FF
    sta a:tsShadow,x
    lda #$0001
    jsr SetupObj_SetAnimation
    inc a:ram_7E0094,x
    jsr sub_C23B98
    lda #$0001
    sta a:setupGfxUploadPending
    lda #$0015
    .i16
    ldx #$000F
    jsr sub_C230E3
    clc
    rts

sub_C23B2A:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$004B
    bcc @loc_C23B36
    sec
    rts
@loc_C23B36:
    asl a
    asl a
    asl a
    sta z:<ram_7E021C
    asl a
    clc
    adc z:<ram_7E021C
    sta z:<ram_7E021C
    lda #$2800
    sec
    sbc z:<ram_7E021C
    sta z:<ram_7E021C
    phb
    sep #$20
    .a8
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    lda #$2000
    sta z:<ram_7E021A
@loc_C23B57:
    ldy z:<ram_7E021A
    lda a:.loword(ram_7F0004),y
    clc
    adc a:.loword(ram_7F0000),y
    cmp #$8000
    bcs @loc_C23B81
    sta a:.loword(ram_7F0000),y
    lda a:.loword(ram_7F0006),y
    clc
    adc a:.loword(ram_7F0002),y
    cmp #$4000
    bcs @loc_C23B81
    sta a:.loword(ram_7F0002),y
    sep #$20
    .a8
    lda a:.loword(ram_7F0001),y
    rep #$20
    .a16
    jsr sub_C23C0E
@loc_C23B81:
    lda z:<ram_7E021A
    clc
    adc #$0008
    sta z:<ram_7E021A
    cmp z:<ram_7E021C
    bcc @loc_C23B57
    plb
    ldx z:<setupCurObject
    lda #$0001
    sta a:setupGfxUploadPending
    clc
    rts

sub_C23B98:
    .a16
    lda #$2000
    sta z:<ram_7E021A
@loc_C23B9D:
    lda z:<setupZero
    jsr sub_C2300B
    sta z:<ram_7E0295
    jsr sub_C22A59
    sta z:<ram_7E0297
    lda z:<ram_7E0295
    jsr sub_C22A60
    sta z:<ram_7E0299
    lda z:<setupZero
    jsr sub_C2300B
    jsr sub_C22A59
    sta z:<ram_7E0246
    lda #$02C0
    sta z:<ram_7E024E
    jsr sub_C22AC3
    lda z:<ram_7E0257
    sta z:<ram_7E0295
    sta z:<ram_7E0246
    lda z:<ram_7E0297
    sta z:<ram_7E024E
    jsr sub_C22AC3
    lda z:<ram_7E0257
    sta z:<ram_7E0297
    lda z:<ram_7E0295
    sta z:<ram_7E0246
    lda z:<ram_7E0299
    sta z:<ram_7E024E
    jsr sub_C22AC3
    lda z:<ram_7E0257
    sta z:<ram_7E0299
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    ldy z:<ram_7E021A
    lda z:<setupZero
    sta a:.loword(ram_7F0000),y
    sta a:.loword(ram_7F0002),y
    lda z:<ram_7E0297
    sta a:.loword(ram_7F0004),y
    lda z:<ram_7E0299
    sta a:.loword(ram_7F0006),y
    plb
    lda z:<ram_7E021A
    clc
    adc #$0008
    sta z:<ram_7E021A
    cmp #$2800
    bcc @loc_C23B9D
    rts

sub_C23C0E:
    sta z:<ram_7E0295
    .a16
    and #$FF00
    xba
    lsr a
    lsr a
    lsr a
    xba
    asl a
    sta z:<ram_7E0297
    lda z:<ram_7E0295
    and #$00FF
    lsr a
    lsr a
    lsr a
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc z:<ram_7E0297
    sta z:<ram_7E0297
    lda z:<ram_7E0296
    and #$0007
    asl a
    clc
    adc z:<ram_7E0297
    adc #$6000
    sta z:<setupCallVector
    sep #$30
    .a8
    .i8
    lda z:<ram_7E0295
    and #$07
    tax
    lda f:data_C23C70,x
    sta z:<ram_7E0299
    lda z:<ram_7E021A
    bit #$08
    beq @loc_C23C55
    ldy #$00
    lda z:<ram_7E0299
    ora (<setupCallVector),y
    sta (<setupCallVector),y
@loc_C23C55:
    ldy #$01
    lda z:<ram_7E0299
    ora (<setupCallVector),y
    sta (<setupCallVector),y
    ldy #$10
    lda z:<ram_7E0299
    ora (<setupCallVector),y
    sta (<setupCallVector),y
    ldy #$11
    lda z:<ram_7E0299
    ora (<setupCallVector),y
    sta (<setupCallVector),y
    rep #$30
    .a16
    .i16
    rts

data_C23C70:
    .byte $80, $40, $20, $10, $08, $04, $02, $01

sub_C23C78:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C23C80),x)

data_C23C80:
    .addr .loword(sub_C23C84)
    .addr .loword(sub_C23C89)

sub_C23C84:
    ldx z:<setupCurObject
    inc a:ram_7E0094,x

sub_C23C89:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$0054
    bcs @loc_C23CA9
    phb
    sep #$20
    .a8
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    .i16
    ldx #$1FFE
@loc_C23C9F:
    stz a:.loword(ram_7F6000),x
    dex
    dex
    bpl @loc_C23C9F
    plb
    clc
    rts
@loc_C23CA9:
    sec
    rts

sub_C23CAB:
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    txa
    sec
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
    tya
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
    ldx z:$87
    rts

sub_C23CE8:
    jsr SetupObj_FindStruckCharacter
    bcc @loc_C23D30
    ldy a:bg1ScrollX,x
    sep #$20
    .a8
    ldx z:<ram_7E0224
    lda f:SetupObj_BitMasks,x
    and a:oamHighIndex,y
    bne @loc_C23D30
    lda f:SetupObj_BitMasks,x
    ora a:oamHighIndex,y
    sta a:oamHighIndex,y
    rep #$20
    .a16
    lda z:<ram_7E0224
    xba
    asl a
    clc
    adc #$E000
    tay
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    sec
    sbc #$E600
    lsr a
    xba
    tax
    lda f:SetupObj_BitMasks,x
    sep #$20
    .a8
    ora a:oamHighBit,y
    sta a:oamHighBit,y
    rep #$20
    .a16
    ldx z:<setupCurObject
    sec
    rts
@loc_C23D30:
    rep #$20
    clc
    rts

sub_C23D34:
    lda a:ram_7E0094,x
    bne @loc_C23D42
    inc a:ram_7E0094,x
    jsl Jump_Dialogue_BindWindowObjectFar
    clc
    rts
@loc_C23D42:
    jsl sub_C000A2
    clc
    rts

sub_C23D48:
    jsr SetupObj_SelectFrameBankC7
    lda a:joypadHeld,x
    bne @loc_C23D59
    .i16
    ldx #.loword(sub_C23E27)
    ldy #$2901
    jsr SetupObj_Allocate
@loc_C23D59:
    rts

sub_C23D5A:
    jsr sub_C23A41
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistanceClass
    .a16
    cmp #$0002
    bcs @loc_C23D80
    lda #$0002
    jsr sub_C2300B
    bne @loc_C23D80
    lda #$0002
    jsr sub_C2300B
    beq @loc_C23D7C
    lda #$D0AA
    rts
@loc_C23D7C:
    lda #$D09E
    rts
@loc_C23D80:
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE000,x
    rts

sub_C23D8C:
    lda a:joypadHeld,x
    asl a
    tax
    jmp (.loword(data_C23D94),x)

data_C23D94:
    .addr .loword(sub_C23D98)
    .addr .loword(sub_C23DDB)

sub_C23D98:
    ldx z:$87
    jsr sub_C23A41
    lda a:cameraY1+1,x
    .a16
    cmp #$0006
    bne @loc_C23DA7
    sec
    rts
@loc_C23DA7:
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistanceClass
    cmp #$0004
    bcc @loc_C23DC4
    lda #$0002
    jsr sub_C2300B
    beq @loc_C23DBF
    lda #$D0BA
    clc
    rts
@loc_C23DBF:
    lda #$D0BD
    clc
    rts
@loc_C23DC4:
    cmp #$0003
    bcc @loc_C23DCE
    lda #$D0BF
    clc
    rts
@loc_C23DCE:
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE010,x
    clc
    rts

sub_C23DDB:
    ldx z:$87
    jsr sub_C23A41
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistanceClass
    .a16
    cmp #$0003
    bcc @loc_C23E06
    lda #$0002
    jsr sub_C2300B
    beq @loc_C23DF8
    lda #$D0BA
    clc
    rts
@loc_C23DF8:
    lda #$0001
    jsr sub_C2300B
    asl a
    tax
    lda f:data_DCE020,x
    clc
    rts
@loc_C23E06:
    cmp #$0002
    bcc @loc_C23E19
    lda #$0001
    jsr sub_C2300B
    asl a
    tax
    lda f:data_DCE024,x
    clc
    rts
@loc_C23E19:
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE010,x
    clc
    rts

sub_C23E26:
    rts

sub_C23E27:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C23E2F),x)

data_C23E2F:
    .addr .loword(sub_C23E37)
    .addr .loword(sub_C23E5A)
    .addr .loword(sub_C23E69)
    .addr .loword(sub_C23E7D)

sub_C23E37:
    ldx z:<setupCurObject
    .a16
    lda #$014E
    sta a:ram_7E002B,x
    lda #$013E
    sta a:ram_7E0032,x
    inc a:ram_7E0094,x
    lda #$0001
    sta a:ram_7E0000,x
    lda #$00E7
    jsr SetupObj_SetAnimation
    lda #$0001
    jsr sub_C23385

sub_C23E5A:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$0010
    bcc @loc_C23E67
    inc a:ram_7E0094,x
@loc_C23E67:
    clc
    rts

sub_C23E69:
    ldx z:<setupCurObject
    lda f:eventFlags+255
    .a16
    bit #$0001
    bne sub_C23E7D
    inc a:ram_7E0094,x
    lda #$00E6
    jsr SetupObj_SetAnimation

sub_C23E7D:
    clc
    rts

sub_C23E7F:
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
    lda f:data_DCE028,x
    sta z:$99
    lda f:data_DCE02A,x
    sta z:$9B
    .i16
    ldy #$2801
    ldx #.loword(sub_C23ED6)
    jsr SetupObj_Allocate
    bcs @loc_C23ED3
    lda z:$95
    sec
    .a16
    sbc #$000C
    sta a:ram_7E002B,x
    lda z:$97
    clc
    adc #$0004
    sta a:ram_7E0032,x
    lda z:$99
    sta a:ram_7E003C,x
    lda z:$9B
    sta a:bg3ScrollY,x
    lda z:$9D
    sta a:cameraX1+1,x
    lda z:$9F
    sta a:bg1ScrollX,x
@loc_C23ED3:
    ldx z:$87
    rts

sub_C23ED6:
    ldx z:<setupCurObject
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C23EE0),x)

data_C23EE0:
    .addr .loword(sub_C23EE4)
    .addr .loword(sub_C23F12)

sub_C23EE4:
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    .a16
    lda #$0017
    jsr SetupObj_SetAnimation
    stz a:bg1ScrollY,x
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
    lda #.loword(sub_C23F4C)
    sta a:tileAnimFlags,x

sub_C23F12:
    ldx z:<setupCurObject
    inc a:bg1ScrollY,x
    lda a:bg1ScrollY,x
    .a16
    cmp #$0003
    bcs @loc_C23F3F
    stz a:bg1ScrollY,x
    lda a:cameraX1+1,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:cameraY1+1,x
    lda #$0004
    sta z:<ram_7E021A
    lda #$DC00
    sta z:<(setupCallVector+1)
    lda #$E048
    sta z:<setupCallVector
    jsr sub_C232BC
@loc_C23F3F:
    lda a:ram_7E0032,x
    sta a:tsShadow,x
    jsr sub_C23F64
    bcs @loc_C23F4B
    rts
@loc_C23F4B:
    rts

sub_C23F4C:
    lda a:ram_7E002B,x
    clc
    adc a:ram_7E003C,x
    sta a:ram_7E002B,x
    lda a:ram_7E0032,x
    clc
    adc a:bg3ScrollY,x
    sta a:ram_7E0032,x
    jsr SetupObj_TestMapCollision
    rts

sub_C23F64:
    lda a:bg1ScrollX,x
    tax
    lda a:ram_7E0190,x
    bmi @loc_C23F76
    jsr sub_C23CE8
    bcs @loc_C23F76
    ldx z:<setupCurObject
    clc
    rts
@loc_C23F76:
    sec
    rts

sub_C23F78:
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0010
    sta a:ram_7E0066,x
    stz a:ram_7E007E,x
    .i16
    ldy #$3801
    ldx #.loword(sub_C24091)
    jsr SetupObj_Allocate
    lda z:$87
    sta a:bg1ScrollX,x
    rts

sub_C23F93:
    jsr sub_C23224
    sta a:cameraX1+1,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:cameraY1+1,x
    lda a:ram_7E007E,x
    bne @loc_C23FA7
    jsr sub_C23FB5
@loc_C23FA7:
    lda a:cameraY1+1,x
    asl a
    clc
    adc a:ram_7E007E,x
    tax
    lda f:data_DCE068,x
    rts

sub_C23FB5:
    lda a:ram_7E0184,x
    lsr a
    cmp a:ram_7E0182,x
    bcc @loc_C23FD8
    .a16
    lda #$0008
    sta a:ram_7E007E,x
    lda a:joypadHeld,x
    bne @loc_C23FD1
    lda #$0020
    sta a:ram_7E0066,x
    bra @loc_C23FD7
@loc_C23FD1:
    lda #$0020
    sta a:ram_7E0066,x
@loc_C23FD7:
    sec
@loc_C23FD8:
    rts

sub_C23FD9:
    lda a:ram_7E007E,x
    bne loc_C24033
    jsr sub_C23FB5
    bcs loc_C24033
    jsr sub_C23A52
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcc sub_C24000
    lda #$0000
    jsr sub_C2300B
    bne @loc_C23FFE
    lda #$D25C
    clc
    rts
@loc_C23FFE:
    sec
    rts

sub_C24000:
    .a16
    lda #$0002
    jsr sub_C2300B
    ldx z:$87
    and #$00FF
    bne @loc_C24018
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE078,x
    clc
    rts
@loc_C24018:
    cmp #$0001
    bne @loc_C24028
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE080,x
    clc
    rts
@loc_C24028:
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE088,x
    clc
    rts

loc_C24033:
    jsr sub_C23A52
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcc @loc_C24050
    lda #$0000
    jsr sub_C2300B
    bne @loc_C2404E
    lda #$D270
    clc
    rts
@loc_C2404E:
    sec
    rts
@loc_C24050:
    lda #$0002
    jsr sub_C2300B
    ldx z:$87
    and #$00FF
    bne @loc_C24068
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE090,x
    clc
    rts
@loc_C24068:
    cmp #$0001
    bne @loc_C24078
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE098,x
    clc
    rts
@loc_C24078:
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE0A0,x
    clc
    rts

sub_C24083:
    lda a:ram_7E007E,x
    bne @loc_C2408C
    .a16
    lda #$D226
    rts
@loc_C2408C:
    lda #$D228
    rts

sub_C24090:
    rts

sub_C24091:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C24099),x)

data_C24099:
    .addr .loword(sub_C2409D)
    .addr .loword(sub_C240C3)

sub_C2409D:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    stz a:ram_7E0066,x
    .a16
    lda #$0034
    sta a:bg2ScrollY,x
    jsr SetupObj_SetAnimation
    lda #$0001
    sta a:ram_7E0000,x
    inc a:ram_7E0094,x
    stz a:bg1ScrollY,x
    stz a:cameraY1+1,x
    lda #.loword(sub_C24143)
    sta a:tileAnimFlags,x

sub_C240C3:
    ldx z:<setupCurObject
    ldy a:bg1ScrollX,x
    lda a:ram_7E0094,y
    .a16
    cmp #$0006
    bcc @loc_C240D2
    sec
    rts
@loc_C240D2:
    lda a:ram_7E007A,y
    sta z:<ram_7E029D
    lda a:cameraY1+1,y
    sta z:<ram_7E029F
    lda z:<ram_7E029D
    cmp a:bg1ScrollY,x
    bne @loc_C240EA
    lda z:<ram_7E029F
    cmp a:cameraY1+1,x
    beq @loc_C24141
@loc_C240EA:
    lda z:<ram_7E029D
    sta a:bg1ScrollY,x
    lda z:<ram_7E029F
    sta a:cameraY1+1,x
    lda a:joypadHeld,y
    bne @loc_C24103
    lda a:bg1ScrollY,x
    tax
    lda f:data_DCE0A8,x
    bra @loc_C2410B
@loc_C24103:
    lda a:bg1ScrollY,x
    tax
    lda f:data_DCE0D0,x
@loc_C2410B:
    and #$00FF
    beq @loc_C24141
    cmp #$00FF
    bne @loc_C2411C
    ldx z:<setupCurObject
    stz a:ram_7E0000,x
    clc
    rts
@loc_C2411C:
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    lda a:bg1ScrollY,x
    tax
    lda f:data_DCE103,x
    and #$00C0
    sta z:<ram_7E0295
    ldx z:<setupCurObject
    lda a:ram_7E0098,x
    and #$FF3F
    ora z:<ram_7E0295
    sta a:ram_7E0098,x
    lda #$0001
    sta a:ram_7E0000,x
@loc_C24141:
    clc
    rts

sub_C24143:
    ldy a:bg1ScrollX,x
    lda a:ram_7E002B,y
    sta a:ram_7E002B,x
    lda a:ram_7E0032,y
    sta a:ram_7E0032,x
    lda a:tsShadow,y
    sec
    .a16
    sbc #$0008
    sta a:tsShadow,x
    rts

sub_C2415D:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C24165),x)

data_C24165:
    .addr .loword(sub_C24169)
    .addr .loword(sub_C24173)

sub_C24169:
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
    clc
    rts

sub_C24173:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$0001
    bne @loc_C2419E
    lda a:spritePaletteShadow+216
    sta z:<ram_7E0295
    lda a:spritePaletteShadow+222
    sta a:spritePaletteShadow+216
    lda a:spritePaletteShadow+220
    sta a:spritePaletteShadow+222
    lda a:spritePaletteShadow+218
    sta a:spritePaletteShadow+220
    lda z:<ram_7E0295
    sta a:spritePaletteShadow+218
    ldx z:<setupCurObject
    stz a:tileAnimVram,x
@loc_C2419E:
    clc
    rts

sub_C241A0:
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C241A8),x)

data_C241A8:
    .addr .loword(sub_C241AE)
    .addr .loword(sub_C241B8)
    .addr .loword(sub_C241D8)

sub_C241AE:
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
    clc
    rts

sub_C241B8:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$0006
    bne @loc_C241D6
    lda #$0003
    .i16
    ldx #$0015
    ldy #$8F0D
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
@loc_C241D6:
    clc
    rts

sub_C241D8:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$0006
    bne @loc_C241F6
    lda #$0003
    .i16
    ldx #$0012
    ldy #$8F0D
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    dec a:ram_7E0094,x
    stz a:tileAnimVram,x
@loc_C241F6:
    clc
    rts

sub_C241F8:
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0010
    sta a:ram_7E0066,x
    stz a:ram_7E007E,x
    .i16
    ldy #$3801
    ldx #.loword(sub_C24091)
    jsr SetupObj_Allocate
    lda z:$87
    sta a:bg1ScrollX,x
    rts

sub_C24213:
    jsr sub_C23224
    sta a:cameraX1+1,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:cameraY1+1,x
    lda a:ram_7E007E,x
    bne @loc_C24227
    jsr sub_C23FB5
@loc_C24227:
    lda a:cameraY1+1,x
    asl a
    clc
    adc a:ram_7E007E,x
    tax
    lda f:data_DCE136,x
    rts

sub_C24235:
    lda a:ram_7E007E,x
    bne @loc_C24289
    jsr sub_C23FB5
    bcs @loc_C24289
    jsr sub_C23A52
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcc @loc_C2425C
    lda #$0000
    jsr sub_C2300B
    bne @loc_C2425A
    lda #$D4B3
    clc
    rts
@loc_C2425A:
    sec
    rts
@loc_C2425C:
    lda #$0002
    jsr sub_C2300B
    ldx z:$87
    and #$00FF
    bne @loc_C24274
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE146,x
    clc
    rts
@loc_C24274:
    cmp #$0001
    bne @loc_C24284
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE14E,x
    clc
    rts
@loc_C24284:
    lda #$D4B5
    clc
    rts
@loc_C24289:
    jsr sub_C23A52
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0004
    bcc @loc_C242A6
    lda #$0000
    jsr sub_C2300B
    bne @loc_C242A4
    lda #$D4CB
    clc
    rts
@loc_C242A4:
    sec
    rts
@loc_C242A6:
    lda #$0002
    jsr sub_C2300B
    ldx z:$87
    and #$00FF
    bne @loc_C242BE
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE156,x
    clc
    rts
@loc_C242BE:
    cmp #$0001
    bne @loc_C242CE
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE15E,x
    clc
    rts
@loc_C242CE:
    lda #$D4CD
    clc
    rts

sub_C242D3:
    lda a:ram_7E007E,x
    bne @loc_C242DC
    .a16
    lda #$D46D
    rts
@loc_C242DC:
    lda #$D46F
    rts

sub_C242E0:
    rts

sub_C242E1:
    jsr SetupObj_SelectFrameBankC7
    stz a:ram_7E007E,x
    rts

sub_C242E8:
    jsr sub_C23224
    ldx z:$87
    sta a:cameraX1+1,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:cameraY1+1,x
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistanceClass
    .a16
    cmp #$0002
    bcs @loc_C24318
    lda #$0002
    jsr sub_C2300B
    ldx z:$87
    and #$00FF
    beq @loc_C24324
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE166,x
    rts
@loc_C24318:
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE176,x
    rts
@loc_C24324:
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    tax
    lda f:data_DCE16E,x
    rts

sub_C24330:
    lda a:ram_7E0184,x
    lsr a
    cmp a:ram_7E0182,x
    bcc @loc_C24340
    .a16
    lda #$0008
    sta a:ram_7E007E,x
    sec
@loc_C24340:
    rts

sub_C24341:
    lda a:ram_7E007E,x
    bne @loc_C24356
    jsr sub_C24330
    bcc @loc_C24356
    lda a:joypadHeld,x
    asl a
    tax
    lda f:data_DCE17E,x
    clc
    rts
@loc_C24356:
    lda a:joypadHeld,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:ram_7E007E,x
    sta a:ram_7E0358
    jsr sub_C23224
    ldx z:$87
    sta a:cameraX1+1,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:cameraY1+1,x
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistanceClass
    .a16
    cmp #$0001
    bcs @loc_C2439F
    lda #$0001
    jsr sub_C2300B
    bne @loc_C2439F
    lda #$0001
    jsr sub_C2300B
    asl a
    sta z:$1A
    ldx z:$87
    lda a:joypadHeld,x
    asl a
    asl a
    clc
    adc z:$1A
    tax
    lda f:data_DCE182,x
    clc
    rts
@loc_C2439F:
    cmp #$0002
    bcs @loc_C243CE
    lda #$0001
    jsr sub_C2300B
    beq @loc_C243BD
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    clc
    adc a:ram_7E0358
    tax
    lda f:data_DCE18A,x
    clc
    rts
@loc_C243BD:
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    clc
    adc a:ram_7E0358
    tax
    lda f:data_DCE1AA,x
    clc
    rts
@loc_C243CE:
    lda a:cameraX1+1,x
    jsr sub_C23A63
    bcs @loc_C243E9
    ldx z:$87
    lda a:cameraY1+1,x
    asl a
    clc
    adc a:ram_7E0358
    tax
    lda f:data_DCE1CA,x
    beq @loc_C243E9
    clc
    rts
@loc_C243E9:
    lda #$0010
    jsr sub_C2300B
    bne @loc_C2440F
    lda #$0002
    jsr sub_C2300B
    bne @loc_C243FE
    lda #$D6A3
    clc
    rts
@loc_C243FE:
    ldx z:$87
    lda a:joypadHeld,x
    bne @loc_C2440A
    lda #$D6A5
    clc
    rts
@loc_C2440A:
    lda #$D6C8
    clc
    rts
@loc_C2440F:
    sec
    rts

sub_C24411:
    rts

sub_C24412:
    rts

sub_C24413:
    lda a:joypadHeld,x
    beq @loc_C24433
    lda a:tileAnimVram,x
    .a16
    cmp #$0018
    bcc @loc_C24435
    cmp #$003C
    bcs @loc_C24433
    jsr sub_C23A52
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0005
    bcs @loc_C24435
@loc_C24433:
    sec
    rts
@loc_C24435:
    clc
    rts

sub_C24437:
    lda a:joypadHeld,x
    beq @loc_C24466
    sep #$20
    .a8
    .i16
    ldx #$000D
    lda #$1C
    sta a:paletteRowIds,x
    inx
    lda #$1D
    sta a:paletteRowIds,x
    rep #$20
    .a16
    ldx #$001C
    ldy #$000D
    lda #$0010
    jsr SetupObj_SpawnPaletteTask
    ldx #$001D
    ldy #$000E
    lda #$0010
    jsr SetupObj_SpawnPaletteTask
@loc_C24466:
    rts

sub_C24467:
    lda a:joypadHeld,x
    beq @loc_C24475
    lda a:tileAnimVram,x
    .a16
    cmp #$0010
    bcs @loc_C24475
    rts
@loc_C24475:
    sec
    rts

sub_C24477:
    sep #$20
    .a8
    .i16
    ldx #$000D
    lda #$1E
    sta a:paletteRowIds,x
    inx
    lda #$1F
    sta a:paletteRowIds,x
    rep #$20
    .a16
    ldx #$001E
    ldy #$000D
    lda #$0016
    jsr SetupObj_SpawnPaletteTask
    ldx #$001E
    ldy #$000E
    lda #$0016
    jsr SetupObj_SpawnPaletteTask
    rts

sub_C244A2:
    lda z:$C5
    jsr SetupObj_StepWithSlide
    rts

sub_C244A8:
    lda z:<setupCurPieces
    sec
    .a16
    sbc #$F800
    tay
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C244B7),x)

data_C244B7:
    .addr .loword(sub_C244D9)
    .addr .loword(sub_C24517)
    .addr .loword(sub_C2454E)
    .addr .loword(sub_C24596)
    .addr .loword(sub_C24653)
    .addr .loword(sub_C24682)
    .addr .loword(sub_C246ED)
    .addr .loword(sub_C2478F)
    .addr .loword(sub_C247BD)
    .addr .loword(sub_C247D2)
    .addr .loword(sub_C248F1)
    .addr .loword(sub_C249AF)
    .addr .loword(sub_C24A63)
    .addr .loword(sub_C24AD6)
    .addr .loword(SetupObj_CheckDefeated)
    .addr .loword(SetupObj_DeathExplosions)
    .addr .loword(sub_C24AEA)

sub_C244D9:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    stz a:bg1ScrollX,x
    stz a:leaderActor,x
    stz a:entityCount,x
    stz a:ram_7E00BE,x
    .a16
    lda #$0003
    sta a:ram_7E001E,x
    lda #$0000
    jsr SetupObj_SetAnimation
    lda #$000B
    sta a:ram_7E0094,x
    lda #$FFF0
    sta a:ram_7E0062,x
    eor z:<setupAllOnes
    inc a
    sta a:joypadHeld+3,x
    lda #$001C
    clc
    adc a:joypadHeld,x
    jsl Stub_Stats_LoadSpecialAttack
    ldx z:<setupCurObject
    clc
    rts

sub_C24517:
    ldx z:<setupCurObject
    lda a:ram_7E009E,x
    bne @loc_C24533
    .a16
    lda #$0002
    sta a:ram_7E0094,x
    lda #$0003
    sta a:ram_7E001E,x
    stz a:tileAnimVram,x
    stz a:bg1ScrollY,x
    stz a:row1Vram,x
@loc_C24533:
    clc
    rts

sub_C24535:
    lda a:joypadHeld,x
    sta z:$95
    .i16
    ldy #$2000
    ldx #.loword(sub_C250BA)
    jsr SetupObj_Allocate
    lda z:$95
    sta a:joypadHeld,x
    lda z:$87
    sta a:bg2ScrollX,x
    rts

sub_C2454E:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$000C
    bcc @loc_C24594
    lda a:bg1ScrollY,x
    beq @loc_C2458B
    jsr sub_C23224
    ldx z:<setupCurObject
    sta a:cameraX1+1,x
    jsr SetupObj_GetDirection8ToTarget
    asl a
    tax
    lda f:data_DCE5FB,x
    sta z:<ram_7E0295
    ldx z:<setupCurObject
    lda a:ram_7E0098,x
    and #$FF3F
    ora z:<ram_7E0295
    sta a:ram_7E0098,x
    lda #$0004
    sta a:ram_7E0094,x
    lda #$0072
    jsr SetupObj_SetAnimation
    bra @loc_C24594
@loc_C2458B:
    lda #$0003
    sta a:ram_7E0094,x
    stz a:leaderActor,x
@loc_C24594:
    clc
    rts

sub_C24596:
    ldx z:<setupCurObject
    lda a:joypadHeld,x
    bne @loc_C245AD
    lda a:bg1ScrollX,x
    .a16
    cmp #$0002
    bcc @loc_C245AD
    lda #$0001
    sta a:ram_7E00BE,x
    bra @loc_C24615
@loc_C245AD:
    lda a:.loword(entityListCount)
    bit #$0001
    bne @loc_C245E0
    lda #$0000
    jsr sub_C24628
    inc a:bg1ScrollX,x
    .i16
    ldy #$1811
    ldx #.loword(sub_C24AFB)
    jsr SetupObj_Allocate
    lda z:<ram_7E0295
    sta a:ram_7E002B,x
    lda z:<ram_7E0297
    sta a:ram_7E0032,x
    stz a:cameraX1+1,x
    lda z:<setupCurObject
    sta a:bg1ScrollX,x
    lda #$0001
    sta a:ram_7E0182,x
    tax
@loc_C245E0:
    lda a:.loword(actors+2560)
    bit #$0001
    bne @loc_C24615
    lda #$0004
    jsr sub_C24628
    inc a:bg1ScrollX,x
    ldy #$1911
    ldx #.loword(sub_C24AFB)
    jsr SetupObj_Allocate
    lda z:<ram_7E0295
    sta a:ram_7E002B,x
    lda z:<ram_7E0297
    sta a:ram_7E0032,x
    lda #$0001
    sta a:cameraX1+1,x
    lda z:<setupCurObject
    sta a:bg1ScrollX,x
    lda #$0001
    sta a:ram_7E0182,x
@loc_C24615:
    ldx z:<setupCurObject
    lda #$0002
    sta a:ram_7E0094,x
    lda #$0001
    sta a:bg1ScrollY,x
    stz a:tileAnimVram,x
    clc
    rts

sub_C24628:
    sta z:<ram_7E0295
    lda a:joypadHeld,x
    asl a
    asl a
    asl a
    clc
    adc z:<ram_7E0295
    tax
    lda f:data_C24643,x
    sta z:<ram_7E0295
    lda f:data_C24645,x
    sta z:<ram_7E0297
    ldx z:<setupCurObject
    rts

data_C24643:
    .byte $58, $01

data_C24645:
    .byte $50, $02, $B8, $01, $50, $02, $B8, $00, $00, $01, $48, $01, $00, $01

sub_C24653:
    ldx z:<setupCurObject
    lda a:ram_7E009E,x
    bne @loc_C24680
    inc a:ram_7E0094,x
    sep #$20
    .a8
    lda #$A0
    sta a:.loword(ram_7EF812),y
    lda #$D0
    sta a:.loword(ram_7EF80E),y
    rep #$20
    .a16
    stz a:tileAnimVram,x
    stz a:ram_7E003C,x
    stz a:bg3ScrollY,x
    lda #$A000
    sta a:bg2ScrollX,x
    lda #$D000
    sta a:bg2ScrollY,x
@loc_C24680:
    clc
    rts

sub_C24682:
    ldx z:<setupCurObject
    jsr sub_C2496C
    bcs @loc_C246B2
    lda a:tileAnimVram,x
    .a16
    cmp #$0006
    bne @loc_C246AF
    lda #$000C
    sta a:ram_7E0094,x
    stz a:tileAnimVram,x
    sep #$20
    .a8
    lda #$C1
    sta a:.loword(ram_7EF812),y
    lda #$DE
    sta a:.loword(ram_7EF80E),y
    lda #$40
    sta a:.loword(ram_7EF813),y
    rep #$20
    .a16
    clc
    rts
@loc_C246AF:
    jsr sub_C246B4
@loc_C246B2:
    clc
    rts

sub_C246B4:
    lda a:ram_7E003C,x
    clc
    .a16
    adc #$02C0
    sta a:ram_7E003C,x
    lda a:bg3ScrollY,x
    clc
    adc #$0160
    sta a:bg3ScrollY,x
    lda a:bg2ScrollX,x
    clc
    adc a:ram_7E003C,x
    sta a:bg2ScrollX,x
    lda a:bg2ScrollY,x
    clc
    adc a:bg3ScrollY,x
    sta a:bg2ScrollY,x
    sep #$20
    .a8
    lda a:bg2ScrollX+1,x
    sta a:.loword(ram_7EF812),y
    lda a:bg2ScrollY+1,x
    sta a:.loword(ram_7EF80E),y
    rep #$20
    .a16
    rts

sub_C246ED:
    ldx z:<setupCurObject
    jsr sub_C24965
    bcs @loc_C24717
    lda a:ram_7E009E,x
    bne @loc_C2473A
    lda a:ram_7E00BE,x
    beq @loc_C24719
    .a16
    lda #$000C
    sta a:ram_7E0094,x
    sep #$20
    .a8
    lda #$C1
    sta a:.loword(ram_7EF812),y
    lda #$DE
    sta a:.loword(ram_7EF80E),y
    lda #$40
    sta a:.loword(ram_7EF813),y
    rep #$20
    .a16
@loc_C24717:
    clc
    rts
@loc_C24719:
    lda #$000C
    sta a:ram_7E0094,x
    sep #$20
    .a8
    lda a:row1Vram,x
    beq @loc_C24729
    inc a:ram_7E0094,x
@loc_C24729:
    lda #$C1
    sta a:.loword(ram_7EF812),y
    lda #$DE
    sta a:.loword(ram_7EF80E),y
    lda #$40
    sta a:.loword(ram_7EF813),y
    rep #$20
    .a16
@loc_C2473A:
    lda a:tileAnimVram,x
    cmp #$0003
    bne @loc_C2478D
    ldx z:<setupCurObject
    lda #$001C
    clc
    adc a:joypadHeld,x
    jsl Stub_Stats_LoadSpecialAttack
    ldx z:<setupCurObject
    lda a:cameraX1+1,x
    sta z:<ram_7E029B
    stz a:mapHeaderFlags,x
    lda a:ram_7E002B,x
    sta z:<ram_7E0295
    lda a:ram_7E0032,x
    sta z:<ram_7E0297
    stx z:<ram_7E0299
    .i16
    ldy #$A801
    ldx #.loword(sub_C24F7D)
    jsr SetupObj_Allocate
    bcs @loc_C2478D
    lda z:<ram_7E0295
    sta a:ram_7E002B,x
    lda z:<ram_7E0297
    sta a:ram_7E0032,x
    lda z:<ram_7E0299
    sta a:bg1ScrollX,x
    lda z:<ram_7E029B
    sta a:cameraX1+1,x
    lda #$003D
    ldx #$000F
    jsr sub_C230E3
@loc_C2478D:
    clc
    rts

sub_C2478F:
    ldx z:<setupCurObject
    sep #$20
    .a8
    lda a:.loword(ram_7EF812),y
    clc
    adc #$02
    sta a:.loword(ram_7EF812),y
    lda a:.loword(ram_7EF80E),y
    clc
    adc #$01
    sta a:.loword(ram_7EF80E),y
    rep #$20
    .a16
    lda a:.loword(ram_7EF811),y
    cmp #$D800
    bcc @loc_C247BB
    lda #$0008
    sta a:ram_7E0094,x
    lda #$0073
    jsr SetupObj_SetAnimation
@loc_C247BB:
    clc
    rts

sub_C247BD:
    ldx z:<setupCurObject
    lda a:ram_7E009E,x
    bne @loc_C247D0
    .a16
    lda #$000B
    sta a:ram_7E0094,x
    stz a:ram_7E001E,x
    stz a:tileAnimVram,x
@loc_C247D0:
    clc
    rts

sub_C247D2:
    ldx z:<setupCurObject
    jsr sub_C24965
    bcs @loc_C24810
    lda a:tileAnimVram,x
    .a16
    cmp #$0018
    bcc @loc_C2480D
    jsr sub_C24812
    ldx z:<setupCurObject
    lda #$000C
    sta a:ram_7E0094,x
    stz a:tileAnimVram,x
    lda z:<setupCurPieces
    sec
    sbc #$F800
    tay
    sep #$20
    .a8
    lda a:ram_7E007A,x
    sta a:.loword(ram_7EF811),y
    lda a:ram_7E007B,x
    sta a:.loword(ram_7EF80D),y
    lda #$40
    sta a:.loword(ram_7EF813),y
    rep #$20
    .a16
    clc
    rts
@loc_C2480D:
    jsr sub_C24865
@loc_C24810:
    clc
    rts

sub_C24812:
    jsr SetupObj_GetDamageLevel
    .a16
    cmp #$0002
    bcs @loc_C2483A
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    adc #$E000
    tay
    lda a:ram_7E0190,y
    bne @loc_C24832
    lda #$0001
    jsr sub_C2300B
    inc a
    bra @loc_C24840
@loc_C24832:
    lda #$0001
    jsr sub_C2300B
    bra @loc_C24840
@loc_C2483A:
    lda #$0002
    jsr sub_C2300B
@loc_C24840:
    asl a
    tax
    lda f:data_C2485F,x
    ldx z:<setupCurObject
    jsr sub_C2396D
    jsl sub_C0001B
    and #$00FF
    bne @loc_C2485E
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@loc_C2485E:
    rts

data_C2485F:
    .byte $0B, $03, $1F, $01, $1E, $01

sub_C24865:
    .a16
    lda #$0014
    sta z:<ram_7E0299
    lda a:ram_7E0098,x
    bit #$0040
    beq @loc_C24877
    lda #$000C
    sta z:<ram_7E0299
@loc_C24877:
    lda a:bg2ScrollX,x
    jsr sub_C22A60
    sta z:<ram_7E0295
    ldx z:<setupCurObject
    lda a:bg2ScrollX,x
    clc
    adc #$0200
    jsr sub_C22A60
    sta z:<ram_7E0297
    lda z:<ram_7E0295
    sta z:<ram_7E0246
    lda #$0003
    sta z:<ram_7E024E
    jsr sub_C22B94
    lda z:<ram_7E0257
    sec
    sbc #$0008
    sta z:<ram_7E0295
    lda z:<ram_7E0297
    sta z:<ram_7E0246
    lda #$0002
    sta z:<ram_7E024E
    jsr sub_C22B94
    lda z:<ram_7E0257
    sec
    sbc z:<ram_7E0299
    sta z:<ram_7E0297
    ldx z:<setupCurObject
    lda a:bg2ScrollX,x
    clc
    adc #$0040
    sta a:bg2ScrollX,x
    sep #$20
    .a8
    lda z:<ram_7E0297
    sta a:.loword(ram_7EF811),y
    lda z:<ram_7E0295
    sta a:.loword(ram_7EF80D),y
    rep #$20
    .a16
    lda a:tileAnimVram,x
    and #$0003
    bne @loc_C248DF
    sep #$20
    .a8
    lda #$44
    sta a:.loword(ram_7EF813),y
    rep #$20
    .a16
@loc_C248DF:
    lda a:tileAnimVram,x
    and #$0007
    bne @loc_C248F0
    sep #$20
    .a8
    lda #$44
    sta a:.loword(ram_7EF813),y
    rep #$20
    .a16
@loc_C248F0:
    rts

sub_C248F1:
    ldx z:<setupCurObject
    lda a:.loword(ram_7EF811),y
    .a16
    cmp #$C200
    bcc @loc_C24927
    lda #$0007
    sta a:ram_7E0094,x
    sta a:row1Vram,x
    stz a:tileAnimVram,x
    sep #$20
    .a8
    lda #$C1
    sta a:.loword(ram_7EF812),y
    lda #$DE
    sta a:.loword(ram_7EF80E),y
    lda #$40
    sta a:.loword(ram_7EF813),y
    rep #$20
    .a16
    lda a:ram_7E0190,x
    bpl @loc_C24925
    lda #$000E
    sta a:ram_7E0094,x
@loc_C24925:
    clc
    rts
@loc_C24927:
    jsr sub_C2492C
    clc
    rts

sub_C2492C:
    lda a:ram_7E003C,x
    clc
    .a16
    adc #$0600
    sta a:ram_7E003C,x
    lda a:bg3ScrollY,x
    clc
    adc #$0400
    sta a:bg3ScrollY,x
    lda a:bg2ScrollX,x
    clc
    adc a:ram_7E003C,x
    sta a:bg2ScrollX,x
    lda a:bg2ScrollY,x
    clc
    adc a:bg3ScrollY,x
    sta a:bg2ScrollY,x
    sep #$20
    .a8
    lda a:bg2ScrollX+1,x
    sta a:.loword(ram_7EF812),y
    lda a:bg2ScrollY+1,x
    sta a:.loword(ram_7EF80E),y
    rep #$20
    .a16
    rts

sub_C24965:
    lda a:ram_7E0190,x
    bmi loc_C24974
    clc
    rts

sub_C2496C:
    jsr sub_C2051C
    jsr SetupObj_TakeHitReaction
    bcc loc_C249AE

loc_C24974:
    ldx z:<setupCurObject
    .a16
    lda #$000A
    sta a:ram_7E0094,x
    stz a:tileAnimVram,x
    stz a:ram_7E009E,x
    lda #$EB00
    sta a:ram_7E003C,x
    lda #$F200
    sta a:bg3ScrollY,x
    lda #$C100
    sta a:bg2ScrollX,x
    lda #$DE00
    sta a:bg2ScrollY,x
    sep #$20
    .a8
    lda #$C1
    sta a:.loword(ram_7EF812),y
    lda #$DE
    sta a:.loword(ram_7EF80E),y
    lda #$80
    sta a:.loword(ram_7EF813),y
    rep #$20
    .a16
    sec

loc_C249AE:
    rts

sub_C249AF:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$0018
    bne @loc_C249F1
    lda #$0001
    sta a:ram_7E0094,x
    lda #$0074
    jsr SetupObj_SetAnimation
    lda a:joypadHeld,x
    xba
    lsr a
    lsr a
    sta z:<ram_7E0295
    lda #$000B
    jsr sub_C2300B
    asl a
    asl a
    clc
    adc z:<ram_7E0295
    tax
    lda f:data_C249F3,x
    sta z:<ram_7E0295
    lda f:data_C249F5,x
    sta z:<ram_7E0297
    ldx z:<setupCurObject
    lda z:<ram_7E0295
    sta a:ram_7E002B,x
    lda z:<ram_7E0297
    sta a:ram_7E0032,x
@loc_C249F1:
    clc
    rts

data_C249F3:
    .incbin "rom/C249F3.bin", $0, $2

data_C249F5:
    .incbin "rom/C249F3.bin", $2, $6E

sub_C24A63:
    ldx z:<setupCurObject
    jsr sub_C2496C
    bcs @loc_C24AD4
    lda a:cameraX2+1,x
    cmp a:ram_7E002D,x
    bcc @loc_C24AD4
    jsr sub_C23372
    stz a:cameraX2+1,x
    stz a:tileAnimVram,x
    jsr sub_C23224
    ldx z:<setupCurObject
    sta a:cameraX1+1,x
    lda a:joypadHeld,x
    beq @loc_C24AC6
    lda a:cameraX1+1,x
    jsr SetupObj_GetTargetDistance16
    ldx z:<setupCurObject
    .a16
    cmp #$0006
    bcc @loc_C24AC6
    lda #$0002
    jsr sub_C2300B
    bne @loc_C24AC6
    ldx z:<setupCurObject
    lda #$0009
    sta a:ram_7E0094,x
    stz a:bg2ScrollX,x
    lda z:<setupCurPieces
    sec
    sbc #$F800
    tay
    sep #$20
    .a8
    lda a:.loword(ram_7EF811),y
    sta a:ram_7E007A,x
    lda a:.loword(ram_7EF80D),y
    sta a:ram_7E007B,x
    lda #$44
    sta a:.loword(ram_7EF813),y
    rep #$20
    .a16
    clc
    rts
@loc_C24AC6:
    ldx z:<setupCurObject
    lda #$0006
    sta a:ram_7E0094,x
    lda #$0076
    jsr SetupObj_SetAnimation
@loc_C24AD4:
    clc
    rts

sub_C24AD6:
    ldx z:<setupCurObject
    jsr sub_C2496C
    bcs @loc_C24AE8
    lda a:mapHeaderFlags,x
    beq @loc_C24AE8
    .a16
    lda #$0007
    sta a:ram_7E0094,x
@loc_C24AE8:
    clc
    rts

sub_C24AEA:
    ldx z:<setupCurObject
    jsr SetupObj_DeathFade
    bcc @loc_C24AFA
    ldx z:<setupCurObject
    lda a:ram_7E0072,x
    jsr SetupObj_TriggerEvent
    sec
@loc_C24AFA:
    rts

sub_C24AFB:
    lda a:bg1ScrollX,x
    tax
    inc a:leaderActor,x
    lda z:<setupCurPieces
    sec
    .a16
    sbc #$F800
    tay
    ldx z:<setupCurObject
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C24B13),x)

data_C24B13:
    .addr .loword(sub_C24B27)
    .addr .loword(sub_C24B7F)
    .addr .loword(sub_C24BC5)
    .addr .loword(sub_C24BF0)
    .addr .loword(sub_C24C0D)
    .addr .loword(sub_C24C43)
    .addr .loword(sub_C24C74)
    .addr .loword(sub_C24CEF)
    .addr .loword(sub_C24D20)
    .addr .loword(sub_C24D4C)

sub_C24B27:
    ldx z:<setupCurObject
    .a16
    lda #$0001
    sta a:ram_7E0000,x
    stz a:row2Vram+1,x
    lda a:ram_7E0032,x
    sta a:tsShadow,x
    lda #$0003
    sta a:ram_7E0094,x
    lda #$0000
    jsr SetupObj_SetAnimation
    lda #$0002
    sta a:ram_7E001E,x
    lda #$3000
    sta a:tileAnimSource,x
    stz a:ram_7E0066,x
    stz a:ram_7E003C,x
    stz a:bg3ScrollY,x
    sep #$20
    .a8
    stz a:joypadHeld+4,x
    stz a:joypadHeld+5,x
    stz a:bg3SceneVram,x
    lda #$01
    sta a:ram_7E0010,x
    rep #$20
    .a16
    lda #$0067
    jsl Stub_Stats_InitMonster
    ldx z:<setupCurObject
    lda #$001E
    jsl Stub_Stats_LoadSpecialAttack
    ldx z:<setupCurObject
    clc
    rts

sub_C24B7F:
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    tax
    inc a:entityCount,x
    ldx z:<setupCurObject
    lda a:ram_7E009E,x
    bne @loc_C24BC3
    .a16
    lda #$0004
    sta a:ram_7E0094,x
    lda #$0002
    sta a:ram_7E001E,x
    stz a:tileAnimVram,x
    stz a:bg1ScrollY,x
    stz a:bg2ScrollX,x
    stz a:bg2ScrollY,x
    tya
    clc
    adc #$F803
    sta a:mapHeaderFlags,x
    lda #$0006
    sta a:leaderActor,x
    stz a:entityCount,x
    jsr sub_C24BEC
    ldx z:<setupCurObject
    sta a:cameraX1+1,x
    stz a:oamHighBit,x
@loc_C24BC3:
    clc
    rts

sub_C24BC5:
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    tax
    inc a:entityCount,x
    ldx z:<setupCurObject
    lda a:ram_7E009E,x
    bne @loc_C24BEA
    inc a:ram_7E0094,x
    stz a:tileAnimVram,x
    stz a:ram_7E003C,x
    stz a:bg3ScrollY,x
    .a16
    lda #$0000
    jsr SetupObj_SetAnimation
    stz a:ram_7E001E,x
@loc_C24BEA:
    clc
    rts

sub_C24BEC:
    jsr sub_C23224
    rts

sub_C24BF0:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$0024
    bcc @loc_C24C0B
    lda #$0001
    sta a:ram_7E0094,x
    lda #$0077
    jsr SetupObj_SetAnimation
    stz a:tileAnimVram,x
    clc
    rts
@loc_C24C0B:
    clc
    rts

sub_C24C0D:
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    tax
    inc a:entityCount,x
    ldx z:<setupCurObject
    jsr sub_C24DB9
    bcs @loc_C24C33
    lda a:tileAnimVram,x
    .a16
    cmp #$0004
    bne @loc_C24C33
    lda a:bg1ScrollY,x
    cmp #$000C
    bcs @loc_C24C35
    stz a:tileAnimVram,x
    jsr sub_C24DDE
@loc_C24C33:
    clc
    rts
@loc_C24C35:
    stz a:layer1PixelHeight,x
    lda #$0005
    sta a:ram_7E0094,x
    stz a:tileAnimVram,x
    clc
    rts

sub_C24C43:
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    tax
    inc a:entityCount,x
    ldx z:<setupCurObject
    jsr sub_C24DB9
    bcs @loc_C24C72
    lda a:tileAnimVram,x
    .a16
    cmp #$0006
    bne @loc_C24C72
    stz a:tileAnimVram,x
    lda #$0006
    sta a:ram_7E0094,x
    lda a:bg1ScrollY,x
    asl a
    asl a
    clc
    adc #$0003
    adc z:<setupCurPieces
    sta a:mapHeaderFlags,x
@loc_C24C72:
    clc
    rts

sub_C24C74:
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    tax
    inc a:entityCount,x
    ldx z:<setupCurObject
    jsr sub_C24DB9
    bcs @loc_C24CCF
    lda a:bg1ScrollY,x
    beq @loc_C24CD1
    lda a:tileAnimVram,x
    .a16
    cmp #$0004
    bne @loc_C24CCF
    sep #$20
    .a8
    lda a:.loword(ram_7EF804),y
    eor #$40
    sta a:.loword(ram_7EF804),y
    rep #$20
    .a16
    lda a:mapHeaderFlags,x
    sec
    sbc #$0004
    sta a:mapHeaderFlags,x
    tay
    lda a:ram_7E0000,y
    and #$000F
    sep #$20
    .a8
    cmp #$02
    beq @loc_C24CBD
    lsr a
    tax
    lda f:data_DCE637,x
    sta a:ram_7E0000,y
@loc_C24CBD:
    rep #$20
    .a16
    ldx z:<setupCurObject
    dec a:bg1ScrollY,x
    stz a:tileAnimVram,x
    lda z:<setupCurIndex
    xba
    lsr a
    tax
    dec a:.loword(ram_7EF800),x
@loc_C24CCF:
    clc
    rts
@loc_C24CD1:
    lda a:entityCount,x
    beq @loc_C24CE4
    lda #$0078
    jsr SetupObj_SetAnimation
    lda #$0002
    sta a:ram_7E0094,x
    clc
    rts
@loc_C24CE4:
    lda #$0008
    sta a:ram_7E0094,x
    stz a:tileAnimVram,x
    clc
    rts

sub_C24CEF:
    ldx z:<setupCurObject
    jsr sub_C234B9
    bcc @loc_C24D1E
    .a16
    lda #$0006
    sta a:ram_7E0094,x
    sta a:entityCount,x
    stz a:tileAnimVram,x
    jsr sub_C234B0
    bcs @loc_C24D13
    lda a:bg1ScrollX,x
    tax
    lda a:ram_7E0094,x
    cmp #$000F
    bne @loc_C24D1E
@loc_C24D13:
    ldx z:<setupCurObject
    stz a:tileAnimVram,x
    lda #$0009
    sta a:ram_7E0094,x
@loc_C24D1E:
    clc
    rts

sub_C24D20:
    ldx z:<setupCurObject
    lda a:bg1ScrollX,x
    tax
    inc a:entityCount,x
    jsr sub_C24DB9
    bcs @loc_C24D4A
    .a16
    lda #$0020
    sta z:<ram_7E0295
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    cmp z:<ram_7E0295
    bcc @loc_C24D4A
    jsr sub_C24BEC
    ldx z:<setupCurObject
    sta a:cameraX1+1,x
    lda #$0001
    sta a:ram_7E0094,x
@loc_C24D4A:
    clc
    rts

sub_C24D4C:
    ldx z:<setupCurObject
    lda a:tileAnimVram,x
    .a16
    cmp #$0007
    bcs @loc_C24D9A
    asl a
    tax
    ldy z:<setupCurPieces
    lda a:ram_7E0000,y
    and #$00FF
    beq @loc_C24D98
    sta z:<ram_7E0295
    tya
    clc
    adc #$0003
    tay
    phy
    lda f:data_C24DAB,x
    sta z:<ram_7E0297
    sep #$10
    .i8
    and #$01FF
    jsr SetupObj_AllocateCellLow
    rep #$10
    .i16
    lda z:<ram_7E0297
    and #$FE00
    ora #$000A
    sta z:<ram_7E0297
    ply
    ldx z:<setupZero
@loc_C24D88:
    lda z:<ram_7E0297
    sta a:ram_7E0000,y
    tya
    clc
    adc #$0004
    tay
    inx
    cpx z:<ram_7E0295
    bcc @loc_C24D88
@loc_C24D98:
    clc
    rts
@loc_C24D9A:
    stz a:ram_7E0000,x
    sep #$20
    .a8
    lda a:combatEvents
    and #$7F
    sta a:combatEvents
    rep #$20
    .a16
    sec
    rts

data_C24DAB:
    .byte $AA, $1D, $AA, $1D, $AC, $1D, $AE, $1D, $AE, $9D, $AC, $9D, $AA, $9D

sub_C24DB9:
    jsr sub_C2051C
    jsr SetupObj_TakeHitReaction
    bcs @loc_C24DCD
    lda a:bg1ScrollX,x
    tax
    lda a:ram_7E0094,x
    .a16
    cmp #$000F
    bne @loc_C24DDA
@loc_C24DCD:
    ldx z:<setupCurObject
    lda #$0007
    sta a:ram_7E0094,x
    stz a:tileAnimVram,x
    sec
    rts
@loc_C24DDA:
    ldx z:<setupCurObject
    clc
    rts

sub_C24DDE:
    ldy a:mapHeaderFlags,x
    jsr sub_C24E35
    jsr sub_C24E4F
    phy
    jsr sub_C24E98
    ply
    lda z:<setupCurIndex
    xba
    lsr a
    tax
    inc a:.loword(ram_7EF800),x
    sep #$20
    .a8
    lda a:.loword(ram_7EF804),x
    eor #$40
    sta a:.loword(ram_7EF804),x
    lda z:<ram_7E0297
    sta a:ram_7E0002,y
    lda z:<ram_7E0299
    sta a:ram_7E0003,y
    ldx z:<setupCurObject
    lda z:<ram_7E0297
    clc
    adc #$08
    sta a:layer1PixelWidth,x
    lda z:<ram_7E0299
    clc
    adc #$08
    sta a:layer1PixelWidth+1,x
    lda #$02
    sta a:layer1PixelHeight,x
    sta a:layer1PixelHeight+1,x
    rep #$20
    .a16
    lda z:<ram_7E0295
    sta a:ram_7E0004,y
    tya
    clc
    adc #$0004
    sta a:mapHeaderFlags,x
    inc a:bg1ScrollY,x
    rts

sub_C24E35:
    lda a:bg1ScrollY,x
    beq @loc_C24E4E
    sep #$20
    .a8
    lda a:ram_7E0000,y
    and #$0F
    lsr a
    tax
    lda f:data_DCE633,x
    sta a:ram_7E0000,y
    rep #$20
    .a16
    ldx z:<setupCurObject
@loc_C24E4E:
    rts

sub_C24E4F:
    lda a:ram_7E0000,y
    .a16
    and #$000F
    asl a
    tax
    lda f:data_DCE643,x
    sta z:<ram_7E0295
    lda f:data_DCE645,x
    sta z:<ram_7E0297
    lda a:ram_7E0000,y
    bit #$4000
    beq @loc_C24E73
    lda z:<ram_7E0295
    eor #$FFFF
    inc a
    sta z:<ram_7E0295
@loc_C24E73:
    lda a:ram_7E0000,y
    bit #$8000
    beq @loc_C24E83
    lda z:<ram_7E0297
    eor #$FFFF
    inc a
    sta z:<ram_7E0297
@loc_C24E83:
    ldx z:<setupCurObject
    lda a:bg2ScrollX,x
    clc
    adc z:<ram_7E0295
    sta a:bg2ScrollX,x
    lda a:bg2ScrollY,x
    clc
    adc z:<ram_7E0297
    sta a:bg2ScrollY,x
    rts

sub_C24E98:
    lda a:ram_7E002B,x
    clc
    adc a:bg2ScrollX,x
    sta z:<ram_7E0256
    lda a:ram_7E0032,x
    clc
    adc a:bg2ScrollY,x
    sta z:<ram_7E025E
    lda a:cameraX1+1,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tax
    lda a:ram_7E0002,x
    sta z:<ram_7E0246
    lda a:ram_7E0004,x
    sta z:<ram_7E024E
    jsr sub_C22E50
    jsr sub_C24F22
    sta a:leaderActor,x
    tax
    sep #$20
    .a8
    lda f:data_DCE62B,x
    sta z:<ram_7E0295
    lda f:data_DCE63B,x
    sta z:<ram_7E0296
    lda z:<ram_7E0295
    and #$0F
    asl a
    tax
    rep #$20
    .a16
    lda f:data_DCE653,x
    sta z:<ram_7E0297
    lda f:data_DCE655,x
    sta z:<ram_7E0299
    lda z:<ram_7E0295
    bit #$4000
    beq @loc_C24EF9
    lda #$FFF0
    sec
    sbc z:<ram_7E0297
    sta z:<ram_7E0297
@loc_C24EF9:
    lda z:<ram_7E0295
    bit #$8000
    beq @loc_C24F08
    lda #$FFF0
    sec
    sbc z:<ram_7E0299
    sta z:<ram_7E0299
@loc_C24F08:
    lda z:<ram_7E0295
    ora #$1C00
    sta z:<ram_7E0295
    ldx z:<setupCurObject
    lda z:<ram_7E0297
    clc
    adc a:bg2ScrollX,x
    sta z:<ram_7E0297
    lda z:<ram_7E0299
    clc
    adc a:bg2ScrollY,x
    sta z:<ram_7E0299
    rts

sub_C24F22:
    ldx z:<setupCurObject
    sta z:<ram_7E0295
    lda a:leaderActor,x
    sta z:<ram_7E0297
    lda z:<ram_7E0295
    sec
    sbc z:<ram_7E0297
    beq @loc_C24F5D
    bmi @loc_C24F45
    .a16
    cmp #$0004
    beq @loc_C24F61
    bcc @loc_C24F54
    lda z:<ram_7E0297
    clc
    adc #$0008
    sta z:<ram_7E0297
    bra @loc_C24F54
@loc_C24F45:
    cmp #$FFFC
    beq @loc_C24F61
    bcs @loc_C24F54
    lda z:<ram_7E0295
    clc
    adc #$0008
    sta z:<ram_7E0295
@loc_C24F54:
    lda z:<ram_7E0295
    sec
    sbc z:<ram_7E0297
    bmi @loc_C24F69
    bra @loc_C24F73
@loc_C24F5D:
    lda a:leaderActor,x
    rts
@loc_C24F61:
    lda #$0001
    jsr sub_C2300B
    beq @loc_C24F73
@loc_C24F69:
    ldx z:<setupCurObject
    lda a:leaderActor,x
    dec a
    and #$0007
    rts
@loc_C24F73:
    ldx z:<setupCurObject
    lda a:leaderActor,x
    inc a
    and #$0007
    rts

sub_C24F7D:
    lda a:ram_7E0032,x
    sta a:tsShadow,x
    lda a:ram_7E0094,x
    asl a
    tax
    jmp (.loword(data_C24F8B),x)

data_C24F8B:
    .addr .loword(sub_C24F91)
    .addr .loword(sub_C24FEB)
    .addr .loword(sub_C25041)

sub_C24F91:
    ldx z:<setupCurObject
    inc a:ram_7E0094,x
    .a16
    lda #$0080
    sta a:ram_7E0066,x
    lda #$0001
    sta a:ram_7E0000,x
    lda a:ram_7E0032,x
    sta a:tsShadow,x
    lda #$0075
    jsr SetupObj_SetAnimation
    stz a:column2Vram+1,x
    lda #.loword(sub_C2507D)
    sta a:tileAnimFlags,x
    stz a:eventOtherActor,x
    stz a:ram_7E003C,x
    stz a:bg3ScrollX,x
    stz a:bg3ScrollY,x
    stz a:layer2PixelWidth,x
    lda #$0010
    sta a:layer2PixelHeight,x
    lda #$0001
    jsr sub_C23385
    ldx z:<setupCurObject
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
    clc
    rts
