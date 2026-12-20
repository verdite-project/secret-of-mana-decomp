; object/object_c2102b.s
; C2:102B-C2:27F2
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export sub_C2102B, sub_C210AC, sub_C211F4, sub_C2125B, sub_C2133F, sub_C21394, sub_C213AD
.export sub_C2152B, sub_C21571, sub_C215B7, sub_C21723, sub_C217A9, sub_C21B03, sub_C21F80
.export sub_C221B7, sub_C22476, sub_C224C3, sub_C225AD, sub_C226AC, sub_C226F9, sub_C22700
.export sub_C2272D

sub_C2102B:
    lda a:$002B,x
    sta a:$0FB0
    lda a:$0066,x
    lsr a
    eor z:$C7
    inc a
    clc
    adc a:$0032,x
    sta a:$0FB2
    lda z:$8D
    .a16
    and #$0004
    eor #$0004
    tax
    lda a:$0FB0
    clc
    adc a:$0FB4
    sec
    sbc a:cameraX1
    eor #$FFFF
    inc a
    sta a:bg1ScrollX,x
    sta a:$0FBE
    lda z:$8D
    bit #$0004
    bne @loc_C21079
    lda a:$0FBE
    clc
    adc #$0110
    bmi @loc_C21073
    sec
    sbc #$01A0
    bmi @loc_C21079
@loc_C21073:
    lda #$FEF0
    sta a:bg1ScrollX,x
@loc_C21079:
    lda a:cameraY1
    sta z:$95
    lda a:layer1PixelHeight
    sec
    sbc #$00E0
    cmp z:$95
    bcs @loc_C21092
    lda a:cameraY1
    sec
    sbc a:layer1PixelHeight
    sta z:$95
@loc_C21092:
    lda a:$0FB2
    clc
    adc a:$0FB6
    sec
    sbc z:$95
    sta a:$0FBC
    eor #$FFFF
    inc a
    sta a:bg1ScrollY,x
    ldx z:$87
    jsr sub_C22005
    rts

sub_C210AC:
    sep #$20
    .a8
    lda a:nmiVector,x
    beq @loc_C210CF
    lda a:nmiVector+2,x
    beq @loc_C210C3
    xba
    lda a:nmiVector+3,x
    xba
    txy
    iny
    iny
    jsr sub_C210D2
@loc_C210C3:
    lda a:nmiVector,x
    xba
    lda a:nmiVector+1,x
    xba
    txy
    jsr sub_C210D2
@loc_C210CF:
    rep #$20
    .a16
    rts

sub_C210D2:
    .a8
    cmp #$80
    bne @loc_C210D9
    jmp @loc_C210F6
@loc_C210D9:
    cmp #$B0
    bne @loc_C210E0
    jmp @loc_C2111C
@loc_C210E0:
    cmp #$B4
    bne @loc_C210E7
    jmp sub_C21171
@loc_C210E7:
    cmp #$C0
    bne @loc_C210EE
    jmp sub_C211C7
@loc_C210EE:
    cmp #$C1
    bne @loc_C210F5
    jmp sub_C211EC
@loc_C210F5:
    rts
@loc_C210F6:
    phy
@loc_C210F7:
    lda a:$0018,x
    beq @loc_C21115
    rep #$20
    .a16
    phx
    and #$00FF
    tax
    lda a:$033F,x
    and #$00FF
    jsr sub_C226F9
    plx
    sep #$20
    .a8
    inx
    txa
    and #$04
    beq @loc_C210F7
@loc_C21115:
    plx
    stz a:nmiVector,x
    ldx z:$87
    rts
@loc_C2111C:
    phy
    xba
    sta z:$46
@loc_C21120:
    lda a:$0018,x
    beq @loc_C2112E
    jsr sub_C21135
    inx
    txa
    and #$04
    beq @loc_C21120
@loc_C2112E:
    plx
    stz a:nmiVector,x
    ldx z:$87
    rts

sub_C21135:
    phx
    sta z:$4E
    .a8
    lda #$C8
    sta z:$78
    rep #$20
    .a16
    lda z:$4E
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda z:$46
    and #$00FF
    asl a
    sta z:$4E
    asl a
    asl a
    asl a
    asl a
    sbc z:$4E
    adc #$1000
    sta z:$76
    .i16
    ldy #$0000
@loc_C2115F:
    lda [$76],y
    sta a:bgPaletteShadow+2,x
    inx
    inx
    iny
    iny
    cpy #$000E
    bne @loc_C2115F
    sep #$20
    .a8
    plx
    rts

sub_C21171:
    xba
    sta z:$46
@loc_C21174:
    lda a:$0018,x
    beq @loc_C21184
    phx
    jsr sub_C21187
    plx
    inx
    txa
    .a8
    and #$04
    beq @loc_C21174
@loc_C21184:
    ldx z:$87
    rts

sub_C21187:
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    sta z:$56
    lda z:$46
    and #$00F0
    lsr a
    lsr a
    lsr a
    adc z:$56
    sta z:$5E
    lda z:$46
    and #$000F
    asl a
    adc z:$56
    tay
    sec
    sbc #$0002
    tax
    lda a:bgPaletteShadow,y
    sta z:$95
@loc_C211B2:
    lda a:bgPaletteShadow,x
    sta a:bgPaletteShadow,y
    txy
    dex
    dex
    cpy z:$5E
    bne @loc_C211B2
    lda z:$95
    sta a:bgPaletteShadow,y
    sep #$20
    .a8
    rts

sub_C211C7:
    phy
@loc_C211C8:
    lda a:$0018,x
    beq @loc_C211E3
    rep #$20
    .a16
    phx
    and #$00FF
    tax
    lda #$0001
    jsr sub_C22700
    plx
    sep #$20
    .a8
    inx
    txa
    and #$04
    beq @loc_C211C8
@loc_C211E3:
    plx
    lda #$C1
    sta a:nmiVector,x
    ldx z:$87
    rts

sub_C211EC:
    ldx z:$87
    .a8
    lda #$80
    sta a:nmiVector,x
    rts

sub_C211F4:
    lda a:$0070,x
    .a16
    bit #$0001
    beq @loc_C211FF
    jsr sub_C21226
@loc_C211FF:
    lda f:eventFlags+255
    bit #$0001
    bne @loc_C21225
    lda a:dialogueRequests
    bit #$0040
    bne @loc_C21225
    lda a:$0060,x
    and #$00FF
    cmp #$00C0
    beq @loc_C21225
    lda a:tileAnimFlags,x
    beq @loc_C21225
    sta z:$76
    jmp ($0276)
@loc_C21225:
    rts

sub_C21226:
    lda a:layer2PixelWidth,x
    clc
    adc a:$0064,x
    sta a:$0064,x
    lda a:layer2PixelHeight,x
    adc a:$0066,x
    sta a:$0066,x
    bpl @loc_C21247
    stz a:$0064,x
    stz a:$0066,x
    stz a:layer2PixelWidth,x
    stz a:layer2PixelHeight,x
@loc_C21247:
    lda a:layer2PixelWidth,x
    clc
    adc a:$0FC0
    sta a:layer2PixelWidth,x
    lda a:layer2PixelHeight,x
    adc a:$0FC2
    sta a:layer2PixelHeight,x
    rts

sub_C2125B:
    lda a:$0098,x
    .a16
    bit #$0010
    beq @loc_C212A0
    lda a:$0066,x
    cmp #$0040
    bcs @loc_C212A0
    lda a:$002B,x
    sta z:$46
    lda a:$0032,x
    clc
    adc a:row2Vram+1,x
    sta z:$4E
    lda a:$001E,x
    beq @loc_C212A0
    asl a
    tax
    lda f:data_D97F09,x
    and #$00FF
    sta z:$48
    lda f:data_D97F0A,x
    and #$00FF
    sta z:$50
    .i16
    ldy #$0000
@loc_C21295:
    jsr sub_C212A2
    iny
    cpy #$0003
    bne @loc_C21295
    ldx z:$87
@loc_C212A0:
    clc
    rts

sub_C212A2:
    tya
    xba
    asl a
    clc
    .a16
    adc #$E000
    sta z:$95
    tax
    lda a:$0000,x
    cmp #$0001
    bne @loc_C212E1
    lda a:$0002,x
    sta z:$56
    lda a:$0004,x
    sta z:$5E
    lda a:$0006,x
    sta z:$5A
    lda a:drawnX1+1,x
    and #$0003
    inc a
    asl a
    tax
    lda f:data_D97F09,x
    and #$00FF
    sta z:$58
    lda f:data_D97F0A,x
    and #$00FF
    sta z:$60
    jsr sub_C212E2
@loc_C212E1:
    rts

sub_C212E2:
    stz z:$4A
    lda z:$46
    sec
    sbc z:$56
    bpl @loc_C212EF
    .a16
    eor #$FFFF
    inc a
@loc_C212EF:
    sta z:$52
    lda z:$48
    clc
    adc z:$58
    cmp z:$52
    bcc @loc_C21330
    lda z:$4E
    sec
    sbc z:$5E
    bpl @loc_C21305
    eor #$FFFF
    inc a
@loc_C21305:
    sta z:$52
    lda z:$50
    clc
    adc z:$60
    cmp z:$52
    bcc @loc_C21330
    lda z:$46
    sec
    sbc z:$56
    eor z:$59
    bmi @loc_C21320
    lda #$0001
    ora z:$4A
    sta z:$4A
@loc_C21320:
    lda z:$4E
    sec
    sbc z:$5E
    eor z:$5A
    bmi @loc_C21330
    lda #$0002
    ora z:$4A
    sta z:$4A
@loc_C21330:
    sep #$20
    .a8
    ldx z:$95
    lda z:$4A
    ora a:bgModeShadow,x
    sta a:bgModeShadow,x
    rep #$20
    .a16
    rts

sub_C2133F:
    lda a:oamIndex
    lsr a
    lsr a
    sta z:$7F
    lda a:oamHighBit
    sta z:$81
    .a16
    lda #$0080
    sta z:$83
    .i16
    ldy #$0000
@loc_C21353:
    tya
    xba
    asl a
    clc
    adc #$E600
    sta z:$87
    tax
    lda a:drawnX2,x
    beq @loc_C21380
    lda a:mapEntityMode
    bit #$0040
    bne @loc_C21378
    lda a:drawnX2,x
    eor #$0002
    sta a:drawnX2,x
    bit #$0002
    beq @loc_C21380
@loc_C21378:
    phy
    jsr sub_C211F4
    jsr sub_C21F80
    ply
@loc_C21380:
    iny
    cpy #$0009
    bne @loc_C21353
    lda z:$7F
    asl a
    asl a
    sta a:oamIndex
    lda #$0001
    sta a:$0FAC
    rts

sub_C21394:
    sta a:tileAnim2Count,x
    .a16
    lda #$0001
    sta a:$009E,x
    stz a:layer1Width,x
    sep #$20
    .a8
    stz a:oamHighIndex,x
    lda #$CA
    sta a:$00A2,x
    rep #$20
    .a16
    rts

sub_C213AD:
    lda a:$0098,x
    bpl @loc_C213D0
    sep #$20
    .a8
    lda #$C1
    sta z:$78
    lda a:$009E,x
    beq @loc_C213C5
    dec a:$009E,x
    bne @loc_C213C5
    jsr sub_C213EB
@loc_C213C5:
    rep #$20
    .a16
    jsr sub_C21A81
    jsr sub_C21C37
    rep #$20
    rts
@loc_C213D0:
    sep #$20
    .a8
    lda #$C1
    sta z:$78
    lda a:$009E,x
    beq @loc_C213E8
    dec a:$009E,x
    bne @loc_C213E8
    jsr sub_C213EB
    rep #$20
    .a16
    jsr sub_C21C37
@loc_C213E8:
    rep #$20
    rts

sub_C213EB:
    rep #$20
    .a16
    lda a:tileAnim2Count,x
    asl a
    tax
    lda f:data_DBF9A8,x
    sta z:$76
    ldx z:$87
    sep #$20
    .a8
    ldy a:layer1Width,x
@loc_C213FF:
    lda [$76],y
    sta z:$66
    iny
    bit #$01
    beq @loc_C2140F
    jsr sub_C21425
    sep #$20
    bra @loc_C213FF
@loc_C2140F:
    sta a:layer2Width,x
    lda [$76],y
    sta a:layer2Height,x
    iny
    lda [$76],y
    sta a:$009E,x
    iny
    rep #$20
    .a16
    tya
    sta a:layer1Width,x
    rts

sub_C21425:
    rep #$20
    .a16
    and #$00FE
    tax
    jmp (.loword(data_C2142E),x)

data_C2142E:
    .addr .loword(sub_C21462)
    .addr .loword(sub_C2146E)
    .addr .loword(sub_C2147A)
    .addr .loword(sub_C21492)
    .addr .loword(sub_C21486)
    .addr .loword(sub_C2149E)
    .addr .loword(sub_C214AA)
    .addr .loword(sub_C217E4)
    .addr .loword(sub_C217E7)
    .addr .loword(sub_C217F0)
    .addr .loword(sub_C21802)
    .addr .loword(sub_C2181A)
    .addr .loword(sub_C21827)
    .addr .loword(sub_C21834)
    .addr .loword(sub_C2183A)
    .addr .loword(sub_C2186C)
    .addr .loword(sub_C218D6)
    .addr .loword(sub_C21906)
    .addr .loword(sub_C21933)
    .addr .loword(sub_C219CE)
    .addr .loword(sub_C21A06)
    .addr .loword(sub_C21A12)
    .addr .loword(sub_C21A1E)
    .addr .loword(sub_C21A2A)
    .addr .loword(sub_C21A34)
    .addr .loword(sub_C21A3E)

sub_C21462:
    ldx z:$87
    lda a:$0098,x
    .a16
    eor #$0040
    sta a:$0098,x
    rts

sub_C2146E:
    ldx z:$87
    lda a:$0098,x
    .a16
    eor #$0080
    sta a:$0098,x
    rts

sub_C2147A:
    ldx z:$87
    lda a:$0098,x
    .a16
    and #$FFBF
    sta a:$0098,x
    rts

sub_C21486:
    ldx z:$87
    lda a:$0098,x
    .a16
    and #$FF7F
    sta a:$0098,x
    rts

sub_C21492:
    ldx z:$87
    lda a:$0098,x
    .a16
    ora #$0040
    sta a:$0098,x
    rts

sub_C2149E:
    ldx z:$87
    lda a:$0098,x
    .a16
    ora #$0080
    sta a:$0098,x
    rts

sub_C214AA:
    sep #$20
    .a8
    stz z:$69
    stz z:$6B
    ldx z:$87
    lda [$76],y
    sta z:$68
    lda a:$0098,x
    bit #$40
    beq @loc_C214C4
    lda z:$68
    eor #$FF
    inc a
    sta z:$68
@loc_C214C4:
    iny
    lda [$76],y
    sta z:$6A
    lda a:$0098,x
    bit #$80
    beq @loc_C214D7
    lda z:$6A
    eor #$FF
    inc a
    sta z:$6A
@loc_C214D7:
    lda z:$68
    bpl @loc_C214DF
    lda #$FF
    sta z:$69
@loc_C214DF:
    lda z:$6A
    bpl @loc_C214E7
    lda #$FF
    sta z:$6B
@loc_C214E7:
    iny
    phy
    rep #$20
    .a16
    lda z:$68
    clc
    adc a:$002B,x
    sta a:$002B,x
    jsr sub_C215B7
    bcs @loc_C214FE
    jsr sub_C21723
    bcc @loc_C2150A
@loc_C214FE:
    lda a:$002B,x
    sec
    sbc z:$68
    sta a:$002B,x
    jsr sub_C2152B
@loc_C2150A:
    lda z:$6A
    clc
    adc a:$0032,x
    sta a:$0032,x
    jsr sub_C215B7
    bcs @loc_C2151D
    jsr sub_C21723
    bcc @loc_C21529
@loc_C2151D:
    lda a:$0032,x
    sec
    sbc z:$6A
    sta a:$0032,x
    jsr sub_C21571
@loc_C21529:
    ply
    rts

sub_C2152B:
    lda a:eventGatherPending,x
    .a16
    bit #$0002
    bne @loc_C21552
    lda a:$0032,x
    clc
    adc #$0002
    sta a:$0032,x
    jsr sub_C215B7
    bcs @loc_C21547
    jsr sub_C21723
    bcc @loc_C21551
@loc_C21547:
    lda a:$0032,x
    sec
    sbc #$0002
    sta a:$0032,x
@loc_C21551:
    rts
@loc_C21552:
    lda a:$0032,x
    clc
    adc #$FFFE
    sta a:$0032,x
    jsr sub_C215B7
    bcs @loc_C21566
    jsr sub_C21723
    bcc @loc_C21570
@loc_C21566:
    lda a:$0032,x
    sec
    sbc #$FFFE
    sta a:$0032,x
@loc_C21570:
    rts

sub_C21571:
    lda a:eventGatherPending,x
    .a16
    bit #$0001
    bne @loc_C21598
    lda a:$002B,x
    clc
    adc #$0002
    sta a:$002B,x
    jsr sub_C215B7
    bcs @loc_C2158D
    jsr sub_C21723
    bcc @loc_C21597
@loc_C2158D:
    lda a:$002B,x
    sec
    sbc #$0002
    sta a:$002B,x
@loc_C21597:
    rts
@loc_C21598:
    lda a:$002B,x
    clc
    adc #$FFFE
    sta a:$002B,x
    jsr sub_C215B7
    bcs @loc_C215AC
    jsr sub_C21723
    bcc @loc_C215B6
@loc_C215AC:
    lda a:$002B,x
    sec
    sbc #$FFFE
    sta a:$002B,x
@loc_C215B6:
    rts

sub_C215B7:
    lda a:$0098,x
    sta z:$8D
    lda a:$002B,x
    cmp a:layer1PixelWidth
    bcs @loc_C215D2
    sta z:$3C
    lda a:$0032,x
    clc
    adc a:row2Vram+1,x
    cmp a:layer1PixelHeight
    bcc @loc_C215D3
@loc_C215D2:
    rts
@loc_C215D3:
    sta z:$3E
    lda a:$001E,x
    asl a
    tax
    lda f:data_D97EE5,x
    .a16
    and #$00FF
    sta z:$40
    lda f:data_D97EE6,x
    and #$00FF
    sta z:$42
    lda #$7F00
    sta z:$7A
    sta z:$7D
    lda #$0000
    sta z:$79
    lda #$B800
    sta z:$7C
    lda z:$8D
    bit #$0002
    beq @loc_C21614
    lda #$4000
    clc
    adc z:$79
    sta z:$79
    lda #$0400
    clc
    adc z:$7C
    sta z:$7C
@loc_C21614:
    lda a:$E00B
    bpl @loc_C21629
    lda z:$79
    clc
    adc #$4000
    sta z:$79
    lda z:$7C
    clc
    adc #$0400
    sta z:$7C
@loc_C21629:
    ldx z:$87
    jsr sub_C21683
    clc
    lda z:$8D
    bit #$0400
    beq @loc_C21680
    lda #$0001
    sta z:$70
    lda z:$3C
    clc
    adc z:$40
    sta z:$6C
    lda z:$3E
    sta z:$6E
    jsr sub_C216B6
    bcs @loc_C21680
    lda #$0004
    sta z:$70
    lda z:$3C
    sec
    sbc z:$40
    sta z:$6C
    jsr sub_C216B6
    bcs @loc_C21680
    lda #$0002
    sta z:$70
    lda z:$3C
    sta z:$6C
    lda z:$3E
    clc
    adc z:$42
    sta z:$6E
    jsr sub_C216B6
    bcs @loc_C21680
    lda #$0008
    sta z:$70
    lda z:$3E
    sec
    sbc z:$42
    sta z:$6E
    jsr sub_C216B6
@loc_C21680:
    ldx z:$87
    rts

sub_C21683:
    lda z:$3E
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$46
    .a16
    lda #$0080
    sta z:$4E
    sep #$20
    .a8
    jsr sub_C22AA6
    rep #$20
    .a16
    lda z:$3C
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc z:$56
    tay
    lda [$79],y
    and #$00FF
    asl a
    asl a
    tay
    lda [$7C],y
    and #$0003
    sep #$20
    .a8
    sta a:$000B,x
    rep #$20
    .a16
    rts

sub_C216B6:
    lda z:$6E
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$46
    .a16
    lda #$0080
    sta z:$4E
    sep #$20
    .a8
    jsr sub_C22AA6
    rep #$20
    .a16
    lda z:$6C
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc z:$56
    tay
    lda [$79],y
    and #$00FF
    asl a
    asl a
    tay
    lda [$7C],y
    ora a:$000B,x
    and #$0003
    cmp #$0003
    beq @loc_C216F7
    iny
    iny
    lda [$7C],y
    and #$00F0
    cmp #$0010
    beq @loc_C216F7
    clc
    rts
@loc_C216F7:
    lda z:$70
    ora a:$005B,x
    sta a:$005B,x
    jsr sub_C21706
    ldx z:$87
    sec
    rts

sub_C21706:
    sep #$20
    .a8
    lda z:$70
    lsr a
    tax
    lda f:data_D97EE0,x
    ldx z:$87
    and a:eventGatherPending,x
    sta a:eventGatherPending,x
    rep #$20
    .a16
    lda z:$70
    ora a:eventGatherPending,x
    sta a:eventGatherPending,x
    rts

sub_C21723:
    lda a:$0098,x
    .a16
    bit #$0010
    beq @loc_C217A7
    lda a:$0066,x
    cmp #$0040
    bcs @loc_C217A7
    lda a:$002B,x
    sta z:$46
    lda a:$0032,x
    clc
    adc a:row2Vram+1,x
    sta z:$4E
    lda a:$001E,x
    asl a
    tax
    lda f:data_D97F09,x
    and #$00FF
    sta z:$48
    lda f:data_D97F0A,x
    and #$00FF
    sta z:$50
    .i16
    ldy #$0000
@loc_C2175B:
    tya
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:$0000,x
    cmp #$0001
    bne @loc_C2179F
    lda a:$0190,x
    bit #$8000
    bne @loc_C2179F
    lda a:$0002,x
    sta z:$56
    lda a:$0004,x
    sta z:$5E
    lda a:drawnX1+1,x
    and #$0003
    inc a
    asl a
    tax
    lda f:data_D97F09,x
    and #$00FF
    sta z:$58
    lda f:data_D97F0A,x
    and #$00FF
    sta z:$60
    jsr sub_C217A9
    bcc @loc_C2179F
    sec
    rts
@loc_C2179F:
    iny
    cpy #$0003
    bne @loc_C2175B
    ldx z:$87
@loc_C217A7:
    clc
    rts

sub_C217A9:
    lda z:$46
    sec
    sbc z:$56
    bpl @loc_C217B4
    .a16
    eor #$FFFF
    inc a
@loc_C217B4:
    sta z:$52
    lda z:$48
    clc
    adc z:$58
    cmp z:$52
    bcc @loc_C217E3
    lda z:$4E
    sec
    sbc z:$5E
    bpl @loc_C217CA
    eor #$FFFF
    inc a
@loc_C217CA:
    sta z:$52
    lda z:$50
    clc
    adc z:$60
    cmp z:$52
    bcc @loc_C217E3
    ldx z:$87
    tya
    asl a
    asl a
    asl a
    asl a
    ora a:$005B,x
    sta a:$005B,x
    sec
@loc_C217E3:
    rts

sub_C217E4:
    ldx z:$87
    rts

sub_C217E7:
    ldx z:$87
    lda [$76],y
    tay
    sta a:layer1Width,x
    rts

sub_C217F0:
    lda [$76],y
    clc
    adc z:$87
    tax
    iny
    iny
    lda [$76],y
    sta a:bg1ScrollX,x
    iny
    iny
    ldx z:$87
    rts

sub_C21802:
    ldx z:$87
    lda [$76],y
    sta a:tileAnim2Count,x
    stz a:layer1Width,x
    asl a
    tax
    lda f:data_DBF9A8,x
    sta z:$76
    .i16
    ldy #$0000
    ldx z:$87
    rts

sub_C2181A:
    lda [$76],y
    iny
    iny
    .i16
    ldx #$000F
    jsr sub_C230E3
    ldx z:$87
    rts

sub_C21827:
    ldx z:$87
    lda [$76],y
    iny
    sep #$20
    .a8
    sta a:$00A2,x
    rep #$20
    .a16
    rts

sub_C21834:
    ldx z:$87
    .i16
    ldy #$0000
    rts

sub_C2183A:
    ldx z:$87
    lda a:cameraX1+1,x
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:$0190,x
    and #$C568
    bne @loc_C21868
    lda a:$0060,x
    and #$00FF
    bne @loc_C21868
    lda [$76],y
    iny
    phy
    sep #$20
    .a8
    sta a:$01E5,x
    rep #$20
    .a16
    ply
    ldx z:$87
    rts
@loc_C21868:
    iny
    ldx z:$87
    rts

sub_C2186C:
    ldx z:$87
    lda a:$002B,x
    sta z:$95
    lda a:$0032,x
    sta z:$97
    sep #$20
    .a8
    stz z:$9A
    stz z:$9C
    lda [$76],y
    sta z:$99
    bpl @loc_C21888
    lda #$FF
    sta z:$9A
@loc_C21888:
    iny
    lda [$76],y
    sta z:$9B
    bpl @loc_C21893
    lda #$FF
    sta z:$9C
@loc_C21893:
    iny
    rep #$20
    .a16
    lda a:$0098,x
    bit #$0040
    beq @loc_C218A6
    lda z:$99
    eor #$FFFF
    inc a
    sta z:$99
@loc_C218A6:
    lda a:$0098,x
    bit #$0080
    beq @loc_C218B6
    lda z:$9B
    eor #$FFFF
    inc a
    sta z:$9B
@loc_C218B6:
    lda a:cameraX1+1,x
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda z:$95
    clc
    adc z:$99
    sta a:$0002,x
    lda z:$97
    clc
    adc z:$9B
    sta a:$0004,x
    ldx z:$87
    rts

sub_C218D6:
    ldx z:$87
    lda a:cameraX1+1,x
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    sep #$20
    .a8
    lda [$76],y
    iny
    sta a:bg3ScrollY,x
    lda [$76],y
    sta a:$0041,x
    asl a
    asl a
    clc
    adc [$76],y
    iny
    sta a:$000A,x
    stz a:$0006,x
    stz a:$0007,x
    rep #$20
    .a16
    ldx z:$87
    rts

sub_C21906:
    ldx z:$87
    lda a:cameraX1+1,x
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    sep #$20
    .a8
    lda [$76],y
    iny
    sta a:$0006,x
    lda [$76],y
    iny
    sta a:$0007,x
    lda [$76],y
    asl a
    asl a
    clc
    adc [$76],y
    iny
    sta a:$000A,x
    rep #$20
    .a16
    ldx z:$87
    rts

sub_C21933:
    stz z:$9A
    stz z:$9C
    lda [$76],y
    iny
    iny
    sta z:$97
    jsr sub_C21978
    phy
    lda a:$0098,x
    .a16
    and #$88E7
    ora #$0220
    tay
    .i16
    ldx #$31D4
    jsr sub_C20D53
    lda z:$97
    sta a:tileAnim2Count,x
    lda z:$9F
    sta a:$002B,x
    lda z:$A1
    sta a:$0032,x
    lda z:$9D
    sta a:$0066,x
    lda z:$A3
    sta a:bg1ScrollX,x
    lda z:$99
    sta a:bg1ScrollY,x
    lda z:$9B
    sta a:bg2ScrollX,x
    ldx z:$87
    ply
    rts

sub_C21978:
    sep #$20
    .a8
    lda [$76],y
    sta z:$99
    bpl @loc_C21984
    lda #$FF
    sta z:$9A
@loc_C21984:
    iny
    lda [$76],y
    sta z:$9B
    bpl @loc_C2198F
    lda #$FF
    sta z:$9C
@loc_C2198F:
    iny
    phy
    rep #$20
    .a16
    ldx z:$87
    lda a:$0098,x
    bit #$0040
    beq @loc_C219A5
    lda z:$99
    eor #$FFFF
    inc a
    sta z:$99
@loc_C219A5:
    lda a:$0098,x
    bit #$0080
    beq @loc_C219B5
    lda z:$9B
    eor #$FFFF
    inc a
    sta z:$9B
@loc_C219B5:
    lda a:$002B,x
    clc
    adc z:$99
    sta z:$9F
    lda a:$0032,x
    clc
    adc z:$9B
    sta z:$A1
    lda a:$0066,x
    sta z:$9D
    stx z:$A3
    ply
    rts

sub_C219CE:
    .a16
    lda #$BC00
    sta f:WMADDL
    lda #$0D52
    sta f:A1TL7
    lda #$0400
    sta f:DASL7
    sep #$20
    .a8
    lda #$01
    sta f:WMADDH
    lda #$08
    sta f:DMAP7
    lda #$80
    sta f:BBAD7
    lda #$C2
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    rts

sub_C21A06:
    ldx z:$87
    lda a:$0070,x
    .a16
    ora #$0004
    sta a:$0070,x
    rts

sub_C21A12:
    ldx z:$87
    lda a:$0070,x
    .a16
    and #$FFF9
    sta a:$0070,x
    rts

sub_C21A1E:
    lda [$76],y
    iny
    iny
    phy
    jsr sub_C23963
    ply
    ldx z:$87
    rts

sub_C21A2A:
    lda [$76],y
    iny
    iny
    ldx z:$87
    sta a:tsShadow,x
    rts

sub_C21A34:
    lda [$76],y
    ldx z:$87
    sta a:drawnX1,x
    iny
    iny
    rts

sub_C21A3E:
    stz z:$9A
    stz z:$9C
    lda [$76],y
    iny
    iny
    sta z:$97
    lda [$76],y
    iny
    iny
    sta z:$A5
    jsr sub_C21978
    phy
    ldy z:$A5
    .i16
    ldx #$31D4
    jsr sub_C20D53
    lda z:$97
    sta a:tileAnim2Count,x
    lda z:$9F
    sta a:$002B,x
    lda z:$A1
    sta a:$0032,x
    lda z:$9D
    sta a:$0066,x
    lda z:$A3
    sta a:bg1ScrollX,x
    lda z:$99
    sta a:bg1ScrollY,x
    lda z:$9B
    sta a:bg2ScrollX,x
    ldx z:$87
    ply
    rts

sub_C21A81:
    lda a:$0098,x
    .a16
    bit #$1000
    beq @loc_C21A8D
    jsr sub_C21A91
    rts
@loc_C21A8D:
    jsr sub_C21ACA
    rts

sub_C21A91:
    lda a:layer2Width,x
    sta z:$6E
    sep #$20
    .a8
    lda a:$00A2,x
    sta z:$70
    lda [$6E]
    beq @loc_C21AC4
    sta z:$66
    rep #$20
    .a16
    sep #$10
    .i8
    inc z:$6E
    ldy #$03
    ldx #$00
@loc_C21AAD:
    lda [$6E],y
    and #$01FF
    phx
    jsr sub_C21B03
    plx
    bcs @loc_C21AC5
    tya
    clc
    adc #$0004
    tay
    inx
    cpx z:$66
    bne @loc_C21AAD
@loc_C21AC4:
    clc
@loc_C21AC5:
    rep #$30
    .i16
    ldx z:$87
    rts

sub_C21ACA:
    lda a:layer2Width,x
    sta z:$6E
    sep #$20
    .a8
    lda a:$00A2,x
    sta z:$70
    lda [$6E]
    beq @loc_C21AFD
    sta z:$66
    rep #$20
    .a16
    sep #$10
    .i8
    inc z:$6E
    ldy #$03
    ldx #$00
@loc_C21AE6:
    lda [$6E],y
    and #$01FF
    phx
    jsr sub_C21B18
    plx
    bcs @loc_C21AFE
    tya
    clc
    adc #$0004
    tay
    inx
    cpx z:$66
    bne @loc_C21AE6
@loc_C21AFD:
    clc
@loc_C21AFE:
    rep #$30
    .i16
    ldx z:$87
    rts

sub_C21B03:
    jsr sub_C21B2D
    sep #$20
    .a8
    jsr sub_C21B41
    bcc @loc_C21B15
    jsr sub_C21B65
    bcs @loc_C21B15
    jsr sub_C21B93
@loc_C21B15:
    rep #$20
    .a16
    rts

sub_C21B18:
    jsr sub_C21B2D
    sep #$20
    .a8
    jsr sub_C21B53
    bcc @loc_C21B2A
    jsr sub_C21B7F
    bcs @loc_C21B2A
    jsr sub_C21BE5
@loc_C21B2A:
    rep #$20
    .a16
    rts

sub_C21B2D:
    sta z:$6C
    .a16
    and #$000F
    lsr a
    sta z:$6A
    lda z:$6C
    and #$01E0
    lsr a
    lsr a
    ora z:$6A
    sta z:$68
    rts

sub_C21B41:
    .i8
    ldx #$00
    lda z:$68
@loc_C21B45:
    cmp a:tileStreamList+853,x
    beq @loc_C21B51
    inx
    cpx a:$0FA8
    bcc @loc_C21B45
    rts
@loc_C21B51:
    clc
    rts

sub_C21B53:
    .i8
    ldx #$30
    lda z:$68
@loc_C21B57:
    cmp a:tileStreamList+853,x
    beq @loc_C21B63
    inx
    cpx a:$0FAA
    bcc @loc_C21B57
    rts
@loc_C21B63:
    clc
    rts

sub_C21B65:
    ldx a:$0FA8
@loc_C21B68:
    lda a:tileStreamList+853,x
    bpl @loc_C21B78
    .a8
    cmp #$FE
    beq @loc_C21B78
    cmp #$80
    beq @loc_C21B78
    txa
    clc
    rts
@loc_C21B78:
    inx
    .i8
    cpx #$4D
    bne @loc_C21B68
    sec
    rts

sub_C21B7F:
    ldx a:$0FAA
@loc_C21B82:
    lda a:tileStreamList+853,x
    .a8
    cmp #$80
    bne @loc_C21B8C
    txa
    clc
    rts
@loc_C21B8C:
    inx
    .i8
    cpx #$4D
    bne @loc_C21B82
    sec
    rts

sub_C21B93:
    ldx z:$68
    sta a:tileStreamList+725,x
    tax
    lda z:$68
    sta a:tileStreamList+853,x
    stx z:$6A
    lda z:$CA
    .a8
    cmp #$16
    bcs @loc_C21BE3
    asl a
    asl a
    tax
    stx z:$68
    inc z:$CA
    lda z:$6A
    inc a
    sta a:$0FA8
    rep #$20
    .a16
    lda z:$6C
    asl a
    asl a
    asl a
    asl a
    asl a
    cmp #$2000
    bcc @loc_C21BC5
    clc
    adc #$2000
@loc_C21BC5:
    clc
    adc #$2000
    sta a:tileStreamList+637,x
    lda z:$6A
    asl a
    tax
    lda f:data_D97F35,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    ldx z:$68
    sta a:tileStreamList+639,x
    clc
    rts
@loc_C21BE3:
    sec
    rts

sub_C21BE5:
    ldx z:$68
    sta a:tileStreamList+725,x
    tax
    lda z:$68
    sta a:tileStreamList+853,x
    stx z:$6A
    lda z:$CA
    .a8
    cmp #$16
    bcs @loc_C21C35
    asl a
    asl a
    tax
    stx z:$68
    inc z:$CA
    lda z:$6A
    inc a
    sta a:$0FAA
    rep #$20
    .a16
    lda z:$6C
    asl a
    asl a
    asl a
    asl a
    asl a
    cmp #$2000
    bcc @loc_C21C17
    clc
    adc #$2000
@loc_C21C17:
    clc
    adc #$2000
    sta a:tileStreamList+637,x
    lda z:$6A
    asl a
    tax
    lda f:data_D97F35,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    ldx z:$68
    sta a:tileStreamList+639,x
    clc
    rts
@loc_C21C35:
    sec
    rts

sub_C21C37:
    lda a:layer2Width,x
    sta z:$79
    lda a:$00A2,x
    sta z:$7B
    lda [$79]
    bmi @loc_C21C6F
    lda a:drawnX1,x
    sta z:$93
    lda z:$89
    sta z:$7C
    lda [$79]
    .a16
    and #$00FF
    sta ($7C)
    beq @loc_C21C69
    sta z:$85
    inc z:$79
    inc z:$79
    inc z:$7C
    stz z:$66
    lda a:$0098,x
    sta z:$8D
    jsr sub_C21E80
@loc_C21C69:
    ldx z:$87
    jsr sub_C21E06
    rts
@loc_C21C6F:
    lda a:drawnX1,x
    sta z:$93
    sep #$10
    .i8
    lda [$79]
    and #$00FF
    sta z:$66
    ldy #$02
    lda [$79],y
    sta a:$0FB4
    ldy #$04
    lda [$79],y
    sta a:$0FB6
    lda z:$79
    clc
    adc #$0006
    sta z:$79
    jsr sub_C21CA4
    rep #$10
    .i16
    ldx z:$87
    tya
    clc
    adc z:$79
    sta z:$79
    jsr sub_C21E06
    rts

sub_C21CA4:
    .i8
    ldx #$00
    ldy #$00
@loc_C21CA8:
    lda [$79],y
    sta z:$6C
    iny
    iny
    lda [$79],y
    sta z:$6E
    iny
    iny
    lda z:$6F
    .a16
    and #$00FF
    sta a:$0FBA
    lda [$79],y
    sta z:$76
    iny
    iny
    phx
    phy
    jsr sub_C21CCF
    ply
    plx
    inx
    cpx z:$66
    bne @loc_C21CA8
    rts

sub_C21CCF:
    lda z:$6C
    .a16
    and #$FF00
    lsr a
    lsr a
    sta z:$72
    lda z:$6C
    and #$00FF
    asl a
    adc z:$72
    adc #$BC00
    sta z:$7C
    sep #$20
    .a8
    lda #$C1
    sta z:$78
    lda #$7F
    sta z:$7E
    lda z:$6E
    sta z:$46
    lda z:$6F
    sta z:$4E
    jsr sub_C22AA6
    rep #$30
    .a16
    .i16
    ldx z:$87
    lda a:$0098,x
    bit #$0004
    bne @loc_C21D18
    lda z:$6E
    and #$00FF
    asl a
    sta z:$72
    lda z:$56
    asl a
    sta z:$74
    lda #$0001
    bra @loc_C21D26
@loc_C21D18:
    lda z:$6E
    and #$00FF
    sta z:$72
    lda z:$56
    sta z:$74
    lda #$0002
@loc_C21D26:
    sta a:$0FAE
    lda a:$0098,x
    and #$0004
    eor #$0004
    tax
    lda a:$0FB0
    clc
    adc a:$0FB4
    sec
    sbc a:cameraX1
    eor #$FFFF
    inc a
    sta a:bg1ScrollX,x
    sta a:$0FBE
    lda a:cameraY1
    sta z:$95
    lda a:layer1PixelHeight
    sec
    sbc #$00E0
    cmp z:$95
    bcs @loc_C21D61
    lda a:cameraY1
    sec
    sbc a:layer1PixelHeight
    sta z:$95
@loc_C21D61:
    lda a:$0FB2
    clc
    adc a:$0FB6
    sec
    sbc z:$95
    sta a:$0FBC
    eor #$FFFF
    inc a
    sta a:bg1ScrollY,x
    ldx z:$87
    jsr sub_C22005
    stz z:$95
    sep #$30
    .a8
    .i8
    lda [$76]
    bne @loc_C21DB3
    inc z:$76
    bne @loc_C21D88
    inc z:$77
@loc_C21D88:
    ldy #$00
@loc_C21D8A:
    lda [$76]
    inc z:$76
    bne @loc_C21D92
    inc z:$77
@loc_C21D92:
    sta [$7C],y
    rep #$20
    .a16
    dec z:$74
    sep #$20
    .a8
    beq @loc_C21DB0
    iny
    cpy z:$72
    bne @loc_C21D8A
    lda z:$7C
    clc
    adc #$40
    sta z:$7C
    lda z:$7D
    adc #$00
    sta z:$7D
    bra @loc_C21D88
@loc_C21DB0:
    rep #$20
    .a16
    rts
@loc_C21DB3:
    inc z:$76
    bne @loc_C21DB9
    inc z:$77
@loc_C21DB9:
    ldy #$00
@loc_C21DBB:
    lda [$76]
    sta z:$97
    inc z:$76
    bne @loc_C21DC5
    inc z:$77
@loc_C21DC5:
    ldx #$08
    stx z:$98
@loc_C21DC9:
    asl z:$97
    bcc @loc_C21DD7
    lda [$76]
    inc z:$76
    bne @loc_C21DD9
    inc z:$77
    bra @loc_C21DD9
@loc_C21DD7:
    lda z:$96
@loc_C21DD9:
    ldx z:$95
    stx z:$96
    sta z:$95
    sta [$7C],y
    rep #$20
    dec z:$74
    sep #$20
    .a8
    beq @loc_C21E03
    iny
    cpy z:$72
    bne @loc_C21DFD
    ldy #$00
    lda z:$7C
    clc
    adc #$40
    sta z:$7C
    lda z:$7D
    adc #$00
    sta z:$7D
@loc_C21DFD:
    dec z:$98
    bne @loc_C21DC9
    bra @loc_C21DBB
@loc_C21E03:
    rep #$20
    .a16
    rts

sub_C21E06:
    .i16
    ldy #$0000
    lda [$79],y
    sta a:layer2Origin,x
    beq @loc_C21E17
    iny
    iny
    lda [$79],y
    sta a:layer1Origin,x
@loc_C21E17:
    iny
    iny
    lda [$79],y
    sta a:layer1PixelHeight,x
    beq @loc_C21E27
    iny
    iny
    lda [$79],y
    sta a:layer1PixelWidth,x
@loc_C21E27:
    iny
    iny
    lda [$79],y
    sta a:controllerNewButtons+2,x
    beq @loc_C21E37
    iny
    iny
    lda [$79],y
    sta a:controllerNewButtons,x
@loc_C21E37:
    sep #$20
    .a8
    lda a:$0098,x
    bit #$40
    beq @loc_C21E5B
    lda a:layer1PixelWidth,x
    eor #$FF
    inc a
    sta a:layer1PixelWidth,x
    lda a:layer1Origin,x
    eor #$FF
    inc a
    sta a:layer1Origin,x
    lda a:controllerNewButtons,x
    eor #$FF
    inc a
    sta a:controllerNewButtons,x
@loc_C21E5B:
    lda a:$0098,x
    bit #$80
    beq @loc_C21E7D
    lda a:layer1PixelWidth+1,x
    eor #$FF
    inc a
    sta a:layer1PixelWidth+1,x
    lda a:layer1Origin+1,x
    eor #$FF
    inc a
    sta a:layer1Origin+1,x
    lda a:controllerNewButtons+1,x
    eor #$FF
    inc a
    sta a:controllerNewButtons+1,x
@loc_C21E7D:
    rep #$20
    .a16
    rts

sub_C21E80:
    lda z:$8D
    .a16
    bit #$8000
    bne @loc_C21EBE
@loc_C21E87:
    sep #$30
    .a8
    .i8
    ldy #$03
    lda [$79],y
    asl a
    asl a
    asl a
    rol a
    and #$01
    tax
    lda f:sub_C21EE9,x
    sta z:$70
    jsr sub_C21EEB
    jsr sub_C21F07
    jsr sub_C21F25
    rep #$30
    .a16
    .i16
    lda z:$79
    clc
    adc #$0004
    sta z:$79
    lda z:$7C
    clc
    adc #$0004
    sta z:$7C
    inc z:$66
    lda z:$66
    cmp z:$85
    bcc @loc_C21E87
    rts
@loc_C21EBE:
    lda #$0010
    sta z:$70
@loc_C21EC3:
    sep #$30
    .a8
    .i8
    jsr sub_C21EEB
    jsr sub_C21F07
    jsr sub_C21F25
    rep #$30
    .a16
    .i16
    lda z:$79
    clc
    adc #$0004
    sta z:$79
    lda z:$7C
    clc
    adc #$0004
    sta z:$7C
    inc z:$66
    lda z:$66
    cmp z:$85
    bcc @loc_C21EC3
    rts

sub_C21EE9:
    bpl loc_C21F0B

sub_C21EEB:
    lda [$79]
    clc
    adc z:$93
    sta z:$6C
    lda z:$8D
    .a8
    bit #$40
    beq @loc_C21F02
    lda z:$70
    clc
    adc z:$6C
    eor #$FF
    inc a
    sta z:$6C
@loc_C21F02:
    lda z:$6C
    sta ($7C)
    rts

sub_C21F07:
    .i8
    ldy #$01
    lda [$79],y

loc_C21F0B:
    clc
    adc z:$94
    sta z:$6C
    lda z:$8D
    .a8
    bit #$80
    beq @loc_C21F20
    lda z:$70
    clc
    adc z:$6C
    eor #$FF
    inc a
    sta z:$6C
@loc_C21F20:
    lda z:$6C
    sta ($7C),y
    rts

sub_C21F25:
    lda z:$8E
    .a8
    bit #$80
    bne @loc_C21F35
    rep #$20
    .a16
    .i8
    ldy #$02
    lda [$79],y
    sta z:$6C
    bra @loc_C21F61
@loc_C21F35:
    rep #$20
    ldy #$02
    lda [$79],y
    sta z:$6E
    and #$000F
    lsr a
    sta z:$6A
    lda z:$6E
    and #$01E0
    lsr a
    lsr a
    ora z:$6A
    tax
    lda a:tileStreamList+725,x
    asl a
    tax
    lda z:$6E
    and #$FE00
    sta z:$6E
    lda f:data_D97F35,x
    ora z:$6E
    sta z:$6C
@loc_C21F61:
    rep #$10
    .i16
    ldx z:$87
    lda a:$00A3,x
    sep #$10
    .i8
    xba
    asl a
    clc
    adc z:$6C
    sta z:$6C
    lda z:$8D
    xba
    and #$C000
    eor z:$6C
    ldy #$02
    sta ($7C),y
    sep #$20
    .a8
    rts

sub_C21F80:
    ldx z:$87
    jsr sub_C22005
    lda z:$87
    sec
    .a16
    sbc #$E600
    lsr a
    lsr a
    clc
    adc #$F800
    sta z:$79
    lda ($79)
    and #$00FF
    beq @loc_C21FB4
    sta z:$85
    inc z:$79
    stz z:$66
    lda a:$0098,x
    sta z:$8D
    lda z:$7F
    sta z:$95
    jsr sub_C21FB5
    lda z:$7F
    clc
    adc z:$85
    sta z:$7F
    rts
@loc_C21FB4:
    rts

sub_C21FB5:
    lda a:$0066,x
    lsr a
    .a16
    eor #$FFFF
    clc
    adc z:$91
    sta z:$91
    lda z:$85
    dec a
    sta z:$97
    asl a
    asl a
    clc
    adc z:$79
    sta z:$79
    lda a:$0070,x
    bit #$0008
    bne @loc_C21FED
@loc_C21FD5:
    jsr sub_C2206D
    bcs @loc_C21FDE
    inc z:$95
    inc z:$66
@loc_C21FDE:
    lda z:$79
    sec
    sbc #$0004
    sta z:$79
    lda z:$66
    cmp z:$85
    bcc @loc_C21FD5
    rts
@loc_C21FED:
    jsr sub_C22081
    bcs @loc_C21FF6
    inc z:$95
    inc z:$66
@loc_C21FF6:
    lda z:$79
    sec
    sbc #$0004
    sta z:$79
    lda z:$66
    cmp z:$85
    bcc @loc_C21FED
    rts

sub_C22005:
    lda a:$002B,x
    sta z:$8F
    sta a:$0002,x
    lda z:$8D
    .a16
    and #$0003
    beq @loc_C22020
    dec a
    asl a
    asl a
    tay
    lda z:$8F
    sec
    sbc a:cameraX1,y
    sta z:$8F
@loc_C22020:
    lda z:$8F
    sta a:$0020,x
    lda a:$0032,x
    sta z:$91
    sta a:$0004,x
    lda z:$8D
    and #$0003
    beq @loc_C22054
    dec a
    asl a
    asl a
    tay
    lda z:$91
    sec
    sbc a:cameraY1,y
    sta z:$91
    lda a:layer1PixelHeight,y
    sec
    sbc #$0070
    cmp a:cameraY1,y
    bcs @loc_C22054
    lda z:$91
    clc
    adc a:layer1PixelHeight,y
    sta z:$91
@loc_C22054:
    lda a:$0098,x
    bit #$0020
    bne @loc_C22061
    lda z:$91
    sta a:tsShadow,x
@loc_C22061:
    lda a:$0066,x
    lsr a
    sep #$20
    .a8
    sta a:joypadHeld+3,x
    rep #$20
    .a16
    rts

sub_C2206D:
    lda z:$95
    asl a
    asl a
    tax
    jsr sub_C22095
    bcs @loc_C22080
    jsr sub_C220C0
    bcs @loc_C22080
    jsr sub_C220ED
    clc
@loc_C22080:
    rts

sub_C22081:
    lda z:$95
    asl a
    asl a
    tax
    jsr sub_C22095
    bcs @loc_C22094
    jsr sub_C220C0
    bcs @loc_C22094
    jsr sub_C22150
    clc
@loc_C22094:
    rts

sub_C22095:
    lda ($79)
    .a16
    and #$00FF
    bit #$0080
    beq @loc_C220A2
    ora #$FF00
@loc_C220A2:
    clc
    adc z:$8F
    sta z:$97
    clc
    adc #$0020
    bmi @loc_C220BC
    sec
    sbc #$0120
    bpl @loc_C220BC
    lda z:$97
    sta a:oamBuffer,x
    sta z:$99
    clc
    rts
@loc_C220BC:
    dec z:$85
    sec
    rts

sub_C220C0:
    lda ($79)
    .a16
    and #$FF00
    bpl @loc_C220CA
    ora #$00FF
@loc_C220CA:
    xba
    clc
    adc z:$91
    sta z:$97
    clc
    adc #$0020
    bmi @loc_C220E3
    sec
    sbc #$0100
    bpl @loc_C220E3
    lda z:$97
    sta a:oamBuffer+1,x
    clc
    rts
@loc_C220E3:
    lda #$00E0
    sta a:oamBuffer+1,x
    dec z:$85
    sec
    rts

sub_C220ED:
    .i16
    ldy #$0002
    lda ($79),y
    sta z:$9B
    .a16
    ora #$2000
    sta z:$97
    lda z:$97
    sta a:oamBuffer+2,x
    sep #$30
    .a8
    .i8
    lda z:$95
    and #$03
    tax
    lda f:data_C221B3,x
    tay
    lda z:$95
    lsr a
    lsr a
    tax
    tya
    and a:oamHighBuffer,x
    sta a:oamHighBuffer,x
    lda z:$9A
    asl a
    bcc @loc_C22131
    lda z:$95
    and #$03
    tax
    lda f:data_D97F2D,x
    tay
    lda z:$95
    lsr a
    lsr a
    tax
    tya
    ora a:oamHighBuffer,x
    sta a:oamHighBuffer,x
@loc_C22131:
    lda z:$9C
    bit #$20
    beq @loc_C2214D
    lda z:$95
    and #$03
    tax
    lda f:data_D97F31,x
    tay
    lda z:$95
    lsr a
    lsr a
    tax
    tya
    ora a:oamHighBuffer,x
    sta a:oamHighBuffer,x
@loc_C2214D:
    rep #$30
    .a16
    .i16
    rts

sub_C22150:
    .i16
    ldy #$0002
    lda ($79),y
    sta z:$9B
    .a16
    and #$DFFF
    sta z:$97
    lda z:$97
    sta a:oamBuffer+2,x
    sep #$30
    .a8
    .i8
    lda z:$95
    and #$03
    tax
    lda f:data_C221B3,x
    tay
    lda z:$95
    lsr a
    lsr a
    tax
    tya
    and a:oamHighBuffer,x
    sta a:oamHighBuffer,x
    lda z:$9A
    asl a
    bcc @loc_C22194
    lda z:$95
    and #$03
    tax
    lda f:data_D97F2D,x
    tay
    lda z:$95
    lsr a
    lsr a
    tax
    tya
    ora a:oamHighBuffer,x
    sta a:oamHighBuffer,x
@loc_C22194:
    lda z:$9C
    bit #$20
    beq @loc_C221B0
    lda z:$95
    and #$03
    tax
    lda f:data_D97F31,x
    tay
    lda z:$95
    lsr a
    lsr a
    tax
    tya
    ora a:oamHighBuffer,x
    sta a:oamHighBuffer,x
@loc_C221B0:
    rep #$30
    .a16
    .i16
    rts

data_C221B3:
    .byte $FC, $F3, $CF, $3F

sub_C221B7:
    sta z:$30
    .a16
    lda #$00C1
    sta z:$32
@loc_C221BE:
    sep #$30
    .a8
    .i8
    lda [$30]
    cmp #$FF
    beq @loc_C221CF
    rep #$30
    .a16
    .i16
    inc z:$30
    jsr sub_C221D2
    bra @loc_C221BE
@loc_C221CF:
    rep #$30
    rts

sub_C221D2:
    .a16
    and #$00FF
    asl a
    tax
    jmp (.loword(data_C221DA),x)

data_C221DA:
    .addr .loword(sub_C22218)
    .addr .loword(sub_C22218)
    .addr .loword(sub_C2222A)
    .addr .loword(sub_C2222A)
    .addr .loword(sub_C2222B)
    .addr .loword(sub_C2223C)
    .addr .loword(sub_C2223C)
    .addr .loword(sub_C2223D)
    .addr .loword(sub_C22240)
    .addr .loword(sub_C22249)
    .addr .loword(sub_C22249)
    .addr .loword(sub_C22249)
    .addr .loword(sub_C22249)
    .addr .loword(sub_C22249)
    .addr .loword(sub_C22249)
    .addr .loword(sub_C22249)
    .addr .loword(sub_C22249)
    .addr .loword(sub_C22249)
    .addr .loword(sub_C22252)
    .addr .loword(sub_C2225B)
    .addr .loword(sub_C2226C)
    .addr .loword(sub_C22275)
    .addr .loword(sub_C2227E)
    .addr .loword(sub_C2234B)
    .addr .loword(sub_C2238A)
    .addr .loword(sub_C223DA)
    .addr .loword(sub_C223E7)
    .addr .loword(sub_C223F0)
    .addr .loword(sub_C22459)
    .addr .loword(sub_C22464)
    .addr .loword(sub_C2246D)

sub_C22218:
    lda [$30]
    inc z:$30
    inc z:$30
    tay
    lda [$30]
    inc z:$30
    inc z:$30
    tax
    tya
    jmp sub_C226AC

sub_C2222A:
    rts

sub_C2222B:
    lda [$30]
    inc z:$30
    inc z:$30
    tay
    lda [$30]
    inc z:$30
    inc z:$30
    tax
    jmp sub_C20D53

sub_C2223C:
    rts

sub_C2223D:
    jmp sub_C20CEA

sub_C22240:
    lda [$30]
    inc z:$30
    inc z:$30
    jmp sub_C230C2

sub_C22249:
    lda [$30]
    inc z:$30
    inc z:$30
    jmp sub_C224C3

sub_C22252:
    lda [$30]
    inc z:$30
    inc z:$30
    jmp sub_C22534

sub_C2225B:
    lda [$30]
    inc z:$30
    inc z:$30
    sta z:$33
    lda [$30]
    inc z:$30
    inc z:$30
    sta ($33)
    rts

sub_C2226C:
    lda [$30]
    inc z:$30
    inc z:$30
    jmp sub_C2272C

sub_C22275:
    lda [$30]
    inc z:$30
    inc z:$30
    jmp sub_C2272C

sub_C2227E:
    lda [$30]
    inc z:$30
    inc z:$30
    tay
    lda [$30]
    inc z:$30
    inc z:$30
    tax
    jsr sub_C20D53
    jsr sub_C22293
    rts

sub_C22293:
    stx z:$87
    ldy a:$0FA6
    lda a:$C80A,y
    .a16
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sta a:$002B,x
    lda a:$C80B,y
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sta a:$0032,x
    lda a:$C80E,y
    and #$0FFF
    sta a:$0072,x
    lda a:$0304
    sta a:joypadHeld,x
    lda #$0001
    sta a:$0000,x
    stz a:bgModeShadow,x
    stz a:displaySettingByte,x
    stz a:row2Vram+1,x
    lda a:$0032,x
    sta a:tsShadow,x
    stz a:$0034,x
    lda #$3000
    sta a:tileAnimSource,x
    stz a:$0060,x
    sep #$20
    .a8
    stz a:joypadHeld+4,x
    stz a:joypadHeld+5,x
    stz a:bg3SceneVram,x
    lda #$01
    sta a:$0010,x
    rep #$20
    .a16
    lda a:$0FA2
    jsl Stub_Stats_InitMonster
    lda a:$0FA2
    ldx z:$87
    jsr sub_C22309
    ldx z:$87
    jsr sub_C215B7
    rts

sub_C22309:
    sec
    .a16
    sbc #$0054
    asl a
    tax
    lda #$C100
    sta z:$34
    lda f:Setup_PaletteLists,x
    sta z:$33
    ldx z:$87
    lda a:$0FA4
    sta a:$00A3,x
    sta z:$24
@loc_C22324:
    lda [$33]
    inc z:$33
    and #$00FF
    cmp #$00FF
    beq @loc_C2234A
    sep #$20
    .a8
    clc
    adc z:$24
    sta a:$0018,x
    rep #$20
    .a16
    inx
    phx
    tax
    lda [$33]
    inc z:$33
    and #$00FF
    jsr sub_C226AC
    plx
    bra @loc_C22324
@loc_C2234A:
    rts

sub_C2234B:
    .a16
    lda #$BC00
    sta f:WMADDL
    sep #$20
    .a8
    lda #$01
    sta f:WMADDH
    .i16
    ldx #$0000
@loc_C2235D:
    lda #$00
    sta f:WMDATA
    lda #$03
    sta f:WMDATA
    inx
    cpx #$0200
    bne @loc_C2235D
    rep #$20
    .a16
    lda #$3800
    sta f:VMADDL
    ldx #$0000
    lda #$0300
@loc_C2237E:
    sta f:VMDATAL
    inx
    cpx #$0800
    bne @loc_C2237E
    rts

sub_C22389:
    rts

sub_C2238A:
    .a16
    lda #$EC00
    sta f:WMADDL
    lda #$0D52
    sta f:A1TL7
    lda #$1080
    sta f:DASL7
    sep #$20
    .a8
    lda #$00
    sta f:WMADDH
    lda #$08
    sta f:DMAP7
    lda #$80
    sta f:BBAD7
    lda #$C2
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    lda #$0E60
    sta f:WMADDL
    lda #$0200
    sta f:DASL7
    sep #$20
    .a8
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    rts

sub_C223DA:
    lda [$30]
    inc z:$30
    inc z:$30
    jsr sub_C23438
    jsr sub_C22293
    rts

sub_C223E7:
    lda [$30]
    inc z:$30
    inc z:$30
    jmp sub_C225AD

sub_C223F0:
    .a16
    lda #$BC00
    sta f:WMADDL
    lda #$0D52
    sta f:A1TL7
    lda #$0400
    sta f:DASL7
    sep #$20
    .a8
    lda #$01
    sta f:WMADDH
    lda #$08
    sta f:DMAP7
    lda #$80
    sta f:BBAD7
    lda #$C2
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    lda #$0000
    sta f:VMADDL
    lda #$0D52
    sta f:A1TL7
    lda #$8000
    sta f:DASL7
    sep #$20
    .a8
    lda #$09
    sta f:DMAP7
    lda #$18
    sta f:BBAD7
    lda #$C2
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    rts

sub_C22459:
    lda [$30]
    inc z:$30
    inc z:$30
    sta z:$33
    jmp ($0233)

sub_C22464:
    lda [$30]
    inc z:$30
    inc z:$30
    jmp sub_C22614

sub_C2246D:
    lda [$30]
    inc z:$30
    inc z:$30
    jmp sub_C22660

sub_C22476:
    tax
    lda f:data_D0BAC0,x
    .a16
    and #$00FF
    asl a
    asl a
    sta z:$46
@loc_C22482:
    ldx z:$46
    lda f:data_D0BADF,x
    and #$00FF
    cmp #$00FF
    beq @loc_C224C2
    asl a
    tax
    lda f:data_D0BB0C,x
    sta z:$79
    lda #$0400
    sta z:$68
    lda z:$46
    and #$0003
    xba
    asl a
    asl a
    clc
    adc #$7000
    sta z:$7C
    sep #$20
    .a8
    lda #$DB
    sta z:$7B
    lda #$7F
    sta z:$7E
    rep #$20
    .a16
    stz z:$6A
    stz z:$6C
    jsr sub_C224F1
    inc z:$46
    bra @loc_C22482
@loc_C224C2:
    rts

sub_C224C3:
    asl a
    asl a
    asl a
    tax
    sep #$20
    .a8
    lda f:data_D0BC52,x
    sta z:$7B
    lda f:data_D0BC53,x
    sta z:$7E
    rep #$20
    .a16
    lda f:data_D0BC54,x
    sta z:$79
    lda f:data_D0BC56,x
    sta z:$7C
    lda f:data_D0BC58,x
    sta z:$68
    stz z:$6A
    stz z:$6C
    jsr sub_C224F1
    rts

sub_C224F1:
    sep #$10
    .i8
    clc
    lda z:$68
    .a16
    adc #$0007
    lsr a
    lsr a
    lsr a
    sta z:$68
@loc_C224FE:
    lda [$79]
    xba
    sta z:$6E
    inc z:$79
    ldx #$08
@loc_C22507:
    asl z:$6E
    bcc @loc_C22511
    lda [$79]
    inc z:$79
    bra @loc_C22513
@loc_C22511:
    lda z:$6C
@loc_C22513:
    ldy z:$6A
    sty z:$6C
    sta z:$6A
    sta [$7C]
    inc z:$7C
    dex
    bne @loc_C22507
    lda z:$7C
    cmp #$4000
    bne @loc_C2252D
    clc
    adc #$2000
    sta z:$7C
@loc_C2252D:
    dec z:$68
    bne @loc_C224FE
    rep #$10
    .i16
    rts

sub_C22534:
    asl a
    asl a
    asl a
    tax
    sep #$20
    .a8
    lda f:data_D0BC52,x
    sta z:$7B
    rep #$20
    .a16
    lda f:data_D0BC54,x
    sta z:$79
    lda f:data_D0BC56,x
    sta f:VMADDL
    lda f:data_D0BC58,x
    sta z:$68
    stz z:$6A
    stz z:$6C
    jsr sub_C2255E
    rts

sub_C2255E:
    sep #$10
    .i8
    phb
    ldx #$00
    phx
    plb
    stz z:$70
    clc
    lda z:$68
    .a16
    adc #$0007
    lsr a
    lsr a
    lsr a
    sta z:$68
@loc_C22572:
    lda [$79]
    xba
    sta z:$6E
    inc z:$79
    ldx #$08
@loc_C2257B:
    asl z:$6E
    bcc @loc_C22585
    lda [$79]
    inc z:$79
    bra @loc_C22587
@loc_C22585:
    lda z:$6C
@loc_C22587:
    ldy z:$6A
    sty z:$6C
    sta z:$6A
    lda z:$70
    eor #$0001
    sta z:$70
    beq @loc_C2259D
    ldy z:$6A
    sty a:VMDATAL
    bra @loc_C225A2
@loc_C2259D:
    ldy z:$6A
    sty a:VMDATAH
@loc_C225A2:
    dex
    bne @loc_C2257B
    dec z:$68
    bne @loc_C22572
    plb
    rep #$10
    .i16
    rts

sub_C225AD:
    asl a
    asl a
    asl a
    tax
    lda f:data_D0BC56,x
    sta f:VMADDL
    lda f:data_D0BC54,x
    sta z:$79
    lda f:data_D0BC58,x
    sta z:$68
    stz z:$6A
    stz z:$6C
    sep #$20
    .a8
    lda f:data_D0BC52,x
    sta z:$7B
    rep #$20
    .a16
    jsr sub_C225D7
    rts

sub_C225D7:
    sep #$10
    .i8
    phb
    ldx #$00
    phx
    plb
    clc
    lda z:$68
    .a16
    adc #$0007
    lsr a
    lsr a
    lsr a
    sta z:$68
@loc_C225E9:
    lda [$79]
    xba
    sta z:$6E
    inc z:$79
    ldx #$08
@loc_C225F2:
    asl z:$6E
    bcc @loc_C225FC
    lda [$79]
    inc z:$79
    bra @loc_C225FE
@loc_C225FC:
    lda z:$6C
@loc_C225FE:
    ldy z:$6A
    sty z:$6C
    sta z:$6A
    ldy z:$6A
    sty a:VMDATAH
    dex
    bne @loc_C225F2
    dec z:$68
    bne @loc_C225E9
    plb
    rep #$10
    .i16
    rts

sub_C22614:
    asl a
    asl a
    asl a
    tax
    lda f:data_D0BC52,x
    sta z:$95
    sta z:$9D
    lda f:data_D0BC54,x
    sta z:$97
    lda f:data_D0BC56,x
    sta z:$99
    lda f:data_D0BC58,x
    sta z:$9B
    .i16
    ldy #$6000
    ldx z:$97
    .a16
    lda #$007F
    sta z:$9E
    lda z:$9D
    jsl Lz_DecompressFar
    sep #$20
    .a8
    lda #$7F
    sta z:$7B
    rep #$20
    .a16
    lda #$6000
    sta z:$79
    lda z:$99
    sta f:VMADDL
    lda z:$9B
    sta z:$68
    stz z:$6A
    stz z:$6C
    jmp sub_C2255E

sub_C22660:
    asl a
    asl a
    asl a
    tax
    lda f:data_D0BC52,x
    sta z:$95
    sta z:$9D
    lda f:data_D0BC54,x
    sta z:$97
    lda f:data_D0BC56,x
    sta z:$99
    lda f:data_D0BC58,x
    sta z:$9B
    .i16
    ldy #$6000
    ldx z:$97
    .a16
    lda #$007F
    sta z:$9E
    lda z:$9D
    jsl Lz_DecompressFar
    sep #$20
    .a8
    lda #$7F
    sta z:$7B
    rep #$20
    .a16
    lda #$6000
    sta z:$79
    lda z:$99
    sta f:VMADDL
    lda z:$9B
    sta z:$68
    stz z:$6A
    stz z:$6C
    jmp sub_C225D7

sub_C226AC:
    sep #$20
    .a8
    sta a:$033F,x
    rep #$20
    .a16
    tay
    txa
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    sta f:WMADDL
    tya
    asl a
    tax
    lda f:data_D0BB24,x
    sta f:A1TL7
    lda #$0020
    sta f:DASL7
    sep #$20
    .a8
    lda #$00
    sta f:WMADDH
    lda #$00
    sta f:DMAP7
    lda #$80
    sta f:BBAD7
    lda #$C2
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    rts

sub_C226F9:
    sep #$20
    .a8
    sta a:$033F,x
    rep #$20
    .a16

sub_C22700:
    tay
    txa
    .a16
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    sta z:$79
    lda #$C200
    sta z:$77
    tya
    asl a
    tax
    lda f:data_D0BB24,x
    sta z:$76
    .i16
    ldy #$0000
@loc_C22720:
    lda [$76],y
    sta ($79),y
    iny
    iny
    cpy #$0020
    bcc @loc_C22720
    rts

sub_C2272C:
    rts

sub_C2272D:
    pha
    phx
    phy
    .i16
    ldx #$274C
    ldy #$6000
    jsr sub_C20D53
    bcs @loc_C22748
    pla
    sta a:$009E,x
    pla
    sta a:layer1Width,x
    pla
    sta a:tileAnim2Count,x
    rts
@loc_C22748:
    ply
    plx
    pla
    rts

sub_C2274C:
    lda a:tileAnim2Count,x
    beq @loc_C22754
    jmp @loc_C227C1
@loc_C22754:
    lda a:$009E,x
    bpl @loc_C22790
    .a16
    and #$0F00
    xba
    asl a
    sta z:$66
    lda a:layer1Width,x
    asl a
    tax
    lda z:$66
    clc
    adc f:data_D0BB24,x
    sta z:$76
    ldx z:$87
    lda a:$009E,x
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    adc z:$66
    sta z:$79
    sep #$20
    .a8
    lda #$C2
    sta z:$78
    rep #$20
    .a16
    lda [$76]
    sta ($79)
    sec
    rts
@loc_C22790:
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    sta z:$76
    lda a:layer1Width,x
    asl a
    tax
    lda #$C200
    sta z:$7A
    lda f:data_D0BB24,x
    sta z:$79
    .i16
    ldy #$0000
@loc_C227B0:
    lda [$79],y
    sta ($76),y
    iny
    iny
    cpy #$0020
    bne @loc_C227B0
    ldx z:$87
    rep #$20
    sec
    rts
@loc_C227C1:
    lda a:$009E,x
    bmi loc_C227DC
    lda a:$0094,x
    asl a
    tax
    jmp (.loword(data_C227CE),x)

data_C227CE:
    .addr .loword(sub_C227F2)
    .addr .loword(sub_C228FA)
    .addr .loword(sub_C22913)
    .addr .loword(sub_C22934)
    .addr .loword(sub_C22955)
    .addr .loword(sub_C229BD)
    .addr .loword(sub_C22A57)

loc_C227DC:
    lda a:$0094,x
    asl a
    tax
    jmp (.loword(data_C227E4),x)

data_C227E4:
    .addr .loword(sub_C2285B)
    .addr .loword(sub_C22976)
    .addr .loword(sub_C22992)
    .addr .loword(sub_C22992)
    .addr .loword(sub_C22992)
    .addr .loword(sub_C229EA)
    .addr .loword(sub_C22A57)
