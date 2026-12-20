; ui/ui_c00000.s
; C0:0000-C0:0FFA
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export sub_C00000, sub_C00003, sub_C00006, sub_C00009, sub_C0000C, sub_C0000F, sub_C00012
.export sub_C00015, sub_C00018, sub_C0001B, sub_C0001E, sub_C00021, sub_C00024, sub_C00027
.export sub_C0002A, sub_C0002D, sub_C00030, sub_C00033, sub_C00036, sub_C00039, sub_C0003C
.export sub_C0003F, sub_C00045, sub_C00048, sub_C0004B, sub_C0004E, sub_C00051, sub_C00054
.export sub_C00057, sub_C0005A, sub_C0005D, sub_C00060, sub_C00063, sub_C00066, sub_C0006C
.export sub_C0006F, sub_C00072, sub_C00075, sub_C00092, sub_C00095, sub_C00098, sub_C0009F
.export sub_C000A2, sub_C00229, sub_C00261, sub_C002BD, sub_C00348, sub_C0040F, sub_C004E2
.export sub_C00515, sub_C0054D, sub_C00583, sub_C00611, sub_C0062A, sub_C00638, sub_C006A8
.export sub_C006DA, sub_C006EA, sub_C007E0, sub_C00844, sub_C0089E, sub_C008C3, sub_C0090F
.export sub_C00968, sub_C00A34, sub_C00A8D, sub_C00B4F, sub_C00C2A, sub_C00D51, sub_C00EBF
.export sub_C00F2C, sub_C00F59, sub_C00F6C, sub_C00F87

sub_C00000:
    jmp sub_C00080

sub_C00003:
    jmp sub_C00083

sub_C00006:
    jmp sub_C00086

sub_C00009:
    jmp sub_C00089

sub_C0000C:
    jmp sub_C0008C

sub_C0000F:
    jmp sub_C0008F

sub_C00012:
    jmp sub_C06400

sub_C00015:
    jmp sub_C06403

sub_C00018:
    jmp sub_C03800

sub_C0001B:
    jmp sub_C03803

sub_C0001E:
    jmp sub_C03806

sub_C00021:
    jmp sub_C03809

sub_C00024:
    jmp sub_C0380C

sub_C00027:
    jmp sub_C0380F

sub_C0002A:
    jmp sub_C03812

sub_C0002D:
    jmp sub_C03815

sub_C00030:
    jmp sub_C03818

sub_C00033:
    jmp sub_C0381B

sub_C00036:
    jmp sub_C0381E

sub_C00039:
    jmp sub_C03821

sub_C0003C:
    jmp sub_C03824

sub_C0003F:
    jmp sub_C03827

sub_C00042:
    jmp sub_C0382A

sub_C00045:
    jmp sub_C0382D

sub_C00048:
    jmp sub_C06411

sub_C0004B:
    jmp sub_C06414

sub_C0004E:
    jmp sub_C06417

sub_C00051:
    jmp sub_C06420

sub_C00054:
    jmp sub_C0383C

sub_C00057:
    jmp sub_C0383F

sub_C0005A:
    jmp sub_C03842

sub_C0005D:
    jmp sub_C03845

sub_C00060:
    jmp sub_C03848

sub_C00063:
    jmp sub_C0384B

sub_C00066:
    jmp sub_C0384E

sub_C00069:
    jmp sub_C03851

sub_C0006C:
    jmp sub_C03854

sub_C0006F:
    jmp sub_C03857

sub_C00072:
    jmp sub_C0385A

sub_C00075:
    jmp sub_C0009B

sub_C00078:
    rtl
    .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF

sub_C00080:
    jmp sub_C00E40

sub_C00083:
    jmp sub_C0012C

sub_C00086:
    jmp sub_C01BF7

sub_C00089:
    jmp sub_C000C9

sub_C0008C:
    jmp sub_C000BA

sub_C0008F:
    jmp sub_C01D97

sub_C00092:
    jmp sub_C00113

sub_C00095:
    jmp sub_C00EBF

sub_C00098:
    jmp sub_C01063

sub_C0009B:
    jml sub_C10018

sub_C0009F:
    jmp sub_C000A5

sub_C000A2:
    jmp sub_C000B9

sub_C000A5:
    phb
    phx
    pha
    php
    rep #$10
    .i16
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    jsr sub_C01024
    plp
    pla
    plx
    plb
    rtl

sub_C000B9:
    rtl

sub_C000BA:
    php
    rep #$20
    .a16
    sta f:$7EA25A
    lda #$0007
    plp
    jml sub_C01D97

sub_C000C9:
    php
    sep #$20
    .a8
    lda #$00
    sta f:$0019FD
    sta f:eventFlags+246
    lda f:$7EA212
    ora #$10
    sta f:$7EA212
    jsr sub_C00FAA
    lda #$FF
    sta f:$00011F
    lda #$06
    jsl sub_C01D97
    rep #$20
    .a16
    lda f:$7EA213
    cmp #$0707
    beq @loc_C0010E
    jsr sub_C00FD5
    lda f:$7EA23C
    jsl sub_C2000F
    lda f:$7EA25A
    plp
    jml sub_C0800C
@loc_C0010E:
    plp
    jml sub_C10010

sub_C00113:
    php
    sep #$20
    .a8
    rep #$10
    .i16
    lda f:$7EA162
    cmp #$02
    beq loc_C00165
    lda #$01
    sta f:$7EA162
    sta f:$001D10
    bra loc_C00165

sub_C0012C:
    php
    sep #$20
    .a8
    rep #$10
    .i16
    lda f:$7EA162
    cmp #$02
    beq loc_C00165
    lda #$02
    sta f:$001D13
    lda f:$001D10
    bit #$01
    beq @loc_C0015F
    lda #$00
    sta f:$001D10
    lda f:$7EA170
    cmp #$51
    beq @loc_C0015C
    lda a:$1D12
    bit #$20
    beq @loc_C0015F
@loc_C0015C:
    jsr sub_C00FE1
@loc_C0015F:
    lda #$00
    sta f:$7EA162

loc_C00165:
    phb
    phd
    .i16
    ldx #$0000
    phx
    pld
    .a8
    lda #$00
    pha
    plb
    lda z:$29
    and #$07
    sta a:$1D05
    cmp #$07
    bne @loc_C00181
    lda #$01
    sta f:$7EA162
@loc_C00181:
    lda #$00
    xba
    lda a:$1D04
    and #$02
    beq @loc_C0018E
    brl @loc_C0021F
@loc_C0018E:
    lda #$01
    tsb a:$1D04
    lda a:textStreamPtr+2
    ldy a:textStreamPtr
    pha
    plb
    lda f:$7EA170
    cmp #$7D
    bne @loc_C001A9
    jsl sub_CC0900
    bra @loc_C0021F
@loc_C001A9:
    cmp #$00
    bne @loc_C001C4
    lda a:$0000,y
    cmp #$7D
    bne @loc_C001BA
    jsl sub_CC0900
    bra @loc_C0021F
@loc_C001BA:
    cmp #$50
    bcc @loc_C001D7
    cmp #$60
    bcc @loc_C001C4
    lda #$53
@loc_C001C4:
    pha
    sec
    sbc #$50
    asl a
    tax
    lda #$7E
    pha
    plb
    pla
    sta a:$A170
    jsr (.loword(data_C010DA),x)
    bra @loc_C0021F
@loc_C001D7:
    lda #$00
    pha
    plb
    lda a:$1D04
    and #$80
    beq @loc_C001ED
    rep #$20
    .a16
    lda f:$7EA1D5
    sta a:textStreamPtr
    sep #$20
    .a8
@loc_C001ED:
    lda #$00
    sta f:$7EA15D
    lda #$01
    trb a:$1D04
    lda #$04
    trb a:$1D00
    lda #$80
    bit a:$1D00
    beq @loc_C0021F
    trb a:$1D00
    trb a:$1D04
    lda f:$7EA187
    bit #$01
    bne @loc_C0021F
    lda #$20
    trb a:$1D04
    trb a:$1D12
    lda #$01
    trb a:$1D10
@loc_C0021F:
    lda #$00
    sta f:$001D13
    pld
    plb
    plp
    rtl

sub_C00229:
    tyx
    inx
    lda f:textStreamPtr+2
    phb
    pha
    plb
    lda a:$0000,x
    plb
    .a8
    lda #$00
    xba
    lda a:$A15C
    asl a
    tax
    lda f:$001D05
    cmp #$07
    beq @loc_C0024B
    jsr (.loword(data_C010C4),x)
    bra @loc_C00260
@loc_C0024B:
    lda a:$A162
    bne @loc_C00255
    lda #$01
    sta a:$A162
@loc_C00255:
    stz a:$A16F
    jsr (.loword(data_C010A8),x)
    lda #$20
    jsr sub_C00FFA
@loc_C00260:
    rts

sub_C00261:
    jsr sub_C00D8B
    .a8
    lda #$04
    sta a:$A16E
    rep #$20
    .a16
    lda #$0100
    sta a:$A18E
    .i16
    ldx #$6480
    lda a:$A16F
    and #$00FF
    beq @loc_C0027F
    ldx #$6580
@loc_C0027F:
    stx a:$A18C
    lda a:$A24E
    and #$00FF
    asl a
    sta a:$A173
    asl a
    asl a
    asl a
    asl a
    sec
    sbc a:$A173
    sta a:$A1A2
    lda a:$A24E
    and #$00FF
    tax
    lda a:$A24F,x
    and #$00FF
    xba
    lsr a
    sta a:$A178
    sep #$20
    .a8
    jsr sub_C005C3
    lda #$49
    jsr sub_C00FFA
    stz a:$A186
    stz a:$A16D
    inc a:$A15C
    rts

sub_C002BD:
    lda a:$A16C
    lsr a
    .a8
    adc #$00
    inc a
    sta a:$A164
    ldx a:$A1A2
    stx a:$A1A0
    .i16
    ldx #$0000
    ldy #$0000
    lda a:$A162
    cmp #$01
    bne @loc_C002E4
    lda a:$A15C
    cmp #$05
    bcs @loc_C002E4
    jsr sub_C00435
@loc_C002E4:
    lda #$00
    xba
    lda a:$A15C
    cmp #$01
    beq @loc_C002F5
    cmp #$05
    beq @loc_C002F5
    lda #$02
    xba
@loc_C002F5:
    xba
    tsb a:$A186
    lda #$FF
    sta a:$A171
    jsr sub_C00478
    lda a:$A15C
    cmp #$05
    bcc @loc_C0030C
    tyx
    jsr sub_C00435
@loc_C0030C:
    jsr sub_C00D7F
    rep #$20
    .a16
    lda #$0180
    sta f:$001D18
    lda a:$A15C
    and #$00FF
    dec a
    asl a
    tax
    lda f:data_C01102,x
    sta f:$001D06
    sep #$20
    .a8
    lda #$07
    jsr sub_C00FFA
    lda a:$A15C
    cmp #$04
    bne @loc_C00344
    ldx a:$A1A0
    dex
    dex
    stx a:$A1A2
    lda #$01
    sta a:$A186
@loc_C00344:
    inc a:$A15C
    rts

sub_C00348:
    .i16
    ldx #$0000
    ldy #$0000
    lda a:$A162
    .a8
    cmp #$01
    bne @loc_C0036D
    lda a:$A16F
    beq @loc_C00363
    lda a:$A15C
    cmp #$03
    bcs @loc_C0036D
    bra @loc_C0036A
@loc_C00363:
    lda a:$A15C
    cmp #$05
    bcs @loc_C0036D
@loc_C0036A:
    jsr sub_C00435
@loc_C0036D:
    ldx a:$A1A0
    phx
    lda a:$A16F
    beq @loc_C0037F
    lda a:$A15C
    cmp #$03
    bcs @loc_C00389
    bra @loc_C00386
@loc_C0037F:
    lda a:$A15C
    cmp #$05
    bcs @loc_C00389
@loc_C00386:
    jsr sub_C00413
@loc_C00389:
    lda a:$A16C
    lsr a
    adc #$00
    sta a:$A164
    ldx a:$A182
    stx a:$A1A0
    stz a:$A16D
    stz a:$A171
    jsr sub_C0044C
    lda a:$A16F
    beq @loc_C003AF
    lda a:$A15C
    cmp #$03
    bcc @loc_C003BD
    bra @loc_C003B6
@loc_C003AF:
    lda a:$A15C
    cmp #$05
    bcc @loc_C003BD
@loc_C003B6:
    jsr sub_C00413
    tyx
    jsr sub_C00435
@loc_C003BD:
    plx
    stx a:$A1A0
    jsr sub_C00D7F
    rep #$20
    .a16
    lda a:$A15C
    and #$00FF
    dec a
    asl a
    tax
    lda f:data_C01102,x
    sta f:$001D06
    sep #$20
    .a8
    lda a:$A16F
    beq @loc_C00404
    lda a:$A15C
    cmp #$02
    bne @loc_C003EA
    lda #$01
    tsb a:$A186
@loc_C003EA:
    rep #$20
    .a16
    lda a:$A15C
    and #$00FF
    dec a
    asl a
    tax
    lda f:data_C01112,x
    sta f:$001D06
    lda #$0180
    sta f:$001D18
@loc_C00404:
    sep #$20
    .a8
    lda #$07
    jsr sub_C00FFA
    inc a:$A15C
    rts

sub_C0040F:
    inc a:$A15C
    rts

sub_C00413:
    rep #$20
    .a16
    lda a:$A24E
    and #$00FF
    asl a
    asl a
    asl a
    clc
    adc #$00F0
    sta a:$A1A0
    sep #$20
    .a8
    lda #$FF
    sta a:$A171
    lda #$01
    sta a:$A164
    jsr sub_C00478
    rts

sub_C00435:
    .a8
    lda #$20
    xba
    lda a:$A162
    cmp #$03
    bne @loc_C00442
    lda #$60
    xba
@loc_C00442:
    xba
@loc_C00443:
    stz a:$9400,x
    inx
    dec a
    bne @loc_C00443
    txy
    rts

sub_C0044C:
    rep #$20
    .a16
    lda #$0400
    clc
    adc a:$A178
    tax
    sep #$20
    .a8
    jsr sub_C004D0
    lda #$00
    xba
    dec a:$A164
    beq @loc_C00477
    rep #$20
    .a16
    lda #$0400
    clc
    adc a:$A178
    tax
    sep #$20
    .a8
    jsr sub_C004D0
    dec a:$A164
    bne sub_C0044C
@loc_C00477:
    rts

sub_C00478:
    lda a:$A186
    sta a:$A16D
    ldx a:$A1A0
    lda f:data_C7716A,x
    clc
    rol a
    rol a
    rol a
    .a8
    and #$03
    eor a:$A16D
    sta a:$A16D
    lda #$00
    xba
    lda f:data_C77169,x
    pha
    lda a:$A15C
    cmp #$05
    bcs @loc_C004A4
    inx
    inx
    bra @loc_C004A6
@loc_C004A4:
    dex
    dex
@loc_C004A6:
    stx a:$A1A0
    pla
    rep #$20
    .a16
    sec
    sbc #$0010
    sta a:$A173
    lda a:$A24E
    and #$00FF
    asl a
    asl a
    asl a
    clc
    adc a:$A173
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    .a8
    jsr sub_C004D0
    dec a:$A164
    bne sub_C00478
    rts

sub_C004D0:
    .a8
    lda #$00
    xba
    lda a:$A16D
    asl a
    rep #$20
    .a16
    phx
    tax
    pla
    sep #$20
    .a8
    jsr (.loword(data_C010FA),x)
    rts

sub_C004E2:
    tax
    .a8
    lda #$08
@loc_C004E5:
    xba
    lda f:data_D2D080,x
    sta a:$9400,y
    lda f:data_D2D081,x
    sta a:$9401,y
    and a:$A171
    ora a:$9400,y
    sta a:$9410,y
    lda #$00
    sta a:$9411,y
    inx
    inx
    iny
    iny
    xba
    dec a
    bne @loc_C004E5
    clc
    rep #$20
    .a16
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    rts

sub_C00515:
    rep #$20
    .a16
    clc
    adc #$000E
    tax
    sep #$20
    .a8
    lda #$08
@loc_C00520:
    xba
    lda f:data_D2D080,x
    sta a:$9400,y
    lda f:data_D2D081,x
    sta a:$9401,y
    ora a:$9400,y
    sta a:$9410,y
    lda #$00
    sta a:$9411,y
    dex
    dex
    iny
    iny
    xba
    dec a
    bne @loc_C00520
    clc
    rep #$20
    .a16
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    rts

sub_C0054D:
    tax
    .a8
    lda #$08
@loc_C00550:
    xba
    lda f:data_D2D080,x
    jsr sub_C00E2A
    sta a:$9400,y
    lda f:data_D2D081,x
    jsr sub_C00E2A
    sta a:$9401,y
    ora a:$9400,y
    sta a:$9410,y
    lda #$00
    sta a:$9411,y
    inx
    inx
    iny
    iny
    xba
    dec a
    bne @loc_C00550
    clc
    rep #$20
    .a16
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    rts

sub_C00583:
    tax
    rep #$20
    .a16
    txa
    clc
    adc #$000E
    tax
    sep #$20
    .a8
    lda #$08
@loc_C00590:
    xba
    lda f:data_D2D080,x
    jsr sub_C00E2A
    sta a:$9400,y
    lda f:data_D2D081,x
    jsr sub_C00E2A
    sta a:$9401,y
    ora a:$9400,y
    sta a:$9410,y
    lda #$00
    sta a:$9411,y
    dex
    dex
    iny
    iny
    xba
    dec a
    bne @loc_C00590
    clc
    rep #$20
    .a16
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    rts

sub_C005C3:
    .a8
    lda #$00
    xba
    lda a:$A24E
    tax
    phx
    lda f:data_C77161,x
    rep #$20
    .a16
    asl a
    sta a:$A173
    asl a
    clc
    adc a:$A173
    tay
    .i16
    ldx #$01E0
    sep #$20
    .a8
    jsr sub_C00DFC
    lda #$00
    xba
    lda a:$A24E
    tax
    lda f:data_C77159,x
    rep #$20
    .a16
    asl a
    sta a:$A173
    asl a
    clc
    adc a:$A173
    tay
    ldx #$01E8
    sep #$20
    .a8
    jsr sub_C00DFC
    rep #$20
    .a16
    pla
    asl a
    tax
    lda a:$A23E,x
    sta f:spritePaletteShadow+228
    sep #$20
    .a8
    rts

sub_C00611:
    .a8
    lda #$00
    xba
    lda a:$A15E
    asl a
    tax
    lda f:$001D05
    cmp #$07
    beq @loc_C00626
    jsr (.loword(data_C010D0),x)
    bra @loc_C00629
@loc_C00626:
    jsr (.loword(data_C010A4),x)
@loc_C00629:
    rts

sub_C0062A:
    lda a:$A197
    sta a:$A157
    lda a:$A196
    sta a:$A156
    bra loc_C00644

sub_C00638:
    lda a:$A17D
    sta a:$A157
    lda a:$A17C
    sta a:$A156

loc_C00644:
    lda a:$A16B
    lsr a
    sta a:$A163
@loc_C0064B:
    lda a:$A16C
    lsr a
    bcc @loc_C00652
    inc a
@loc_C00652:
    sta a:$A164
@loc_C00655:
    .i16
    ldx #$0118
    lda a:$CFF8
    beq @loc_C00660
    ldx #$0000
@loc_C00660:
    jsr sub_C01BC0
    inc a:$A157
    lda a:$A164
    .a8
    cmp #$01
    bne @loc_C00673
    lda a:$A16C
    lsr a
    bcs @loc_C00681
@loc_C00673:
    ldx #$0118
    lda a:$CFF8
    beq @loc_C0067E
    ldx #$0000
@loc_C0067E:
    jsr sub_C01BC0
@loc_C00681:
    iny
    inc a:$A157
    dec a:$A164
    bne @loc_C00655
    lda a:$A197
    sta a:$A157
    inc a:$A156
    dec a:$A163
    bne @loc_C0064B
    lda a:$A157
    sta a:$A17D
    lda a:$A156
    sta a:$A17C
    inc a:$A15F
    rts

sub_C006A8:
    jsr sub_C0193F
    stz a:$A15F
    .a8
    lda #$00
    stz a:$A170
    lda f:$001D00
    and #$10
    pha
    bne @loc_C006C9
    rep #$20
    .a16
    lda f:textStreamPtr
    inc a
    sta f:textStreamPtr
    sep #$20
    .a8
@loc_C006C9:
    pla
    and #$EE
    sta f:$001D00
    stz a:$A15F
    stz a:$A15C
    stz a:$A16F
    rts

sub_C006DA:
    rep #$20
    .a16
    lda f:$001D14
    tax
    sep #$20
    .a8
    stz a:$0000,x
    inc a:$A15E
    rts

sub_C006EA:
    lda a:$A16D
    bne @loc_C00748
    lda a:$A162
    .a8
    cmp #$01
    bne @loc_C00714
    lda f:$001D11
    ora #$08
    sta f:$001D11
    lda f:$001D04
    ora #$05
    sta f:$001D04
    lda f:$001D12
    and #$DF
    sta f:$001D12
@loc_C00714:
    lda f:textStreamPtr+2
    iny
    phb
    pha
    plb
    lda a:$0000,y
    plb
    sep #$20
    jsr sub_C00D8B
    pha
    lda #$01
    sta a:$A16D
    pla
    sta a:$A166
    clc
    adc a:$A164
    sta a:$A168
    xba
    sta a:$A165
    clc
    adc a:$A163
    inc a
    sta a:$A167
    inc a:$A16C
    inc a:$A16C
@loc_C00748:
    lda a:$A16C
    sta a:$A164
    lda a:$A166
    sta a:$A157
    lda a:$A165
    sta a:$A156
@loc_C0075A:
    jsr sub_C01BBD
    inc a:$A156
    jsr sub_C01BC0
    dec a:$A156
    inc a:$A157
    dec a:$A164
    bne @loc_C0075A
    lda a:$A16C
    sta a:$A164
    dec a:$A163
    beq @loc_C007A4
    lda a:$A166
    sta a:$A157
    lda a:$A167
    sta a:$A156
@loc_C00785:
    jsr sub_C01BBD
    dec a:$A156
    jsr sub_C01BC0
    inc a:$A156
    inc a:$A157
    dec a:$A164
    bne @loc_C00785
    inc a:$A165
    dec a:$A167
    dec a:$A163
    bne @loc_C007DF
@loc_C007A4:
    stz a:$9400
    .i16
    ldx #$9400
    ldy #$9401
    rep #$20
    .a16
    lda #$001F
    mvn $7E0000,$7E0000
    lda #$00FF
    sta a:$940E
    ldx #$4900
    txa
    sta f:$001D06
    lda #$0020
    sta f:$001D08
    sep #$20
    .a8
    lda #$07
    jsr sub_C00FFA
    inc a:$A15E
    lda a:$A16C
    dec a
    dec a
    sta a:$A164
    inc a:$A168
@loc_C007DF:
    rts

sub_C007E0:
    lda a:$CFF8
    beq @loc_C007F9
    .a8
    lda #$04
    sta a:$A15E
    lda #$00
    xba
    lda a:$A24E
    tax
    lda a:$A21B
    sta a:$A24F,x
    bra @loc_C00843
@loc_C007F9:
    lda a:$A166
    sta a:$A157
    pha
    lda a:$A165
    sta a:$A156
    lda a:$A16C
    sta a:$A164
    pha
@loc_C0080D:
    .i16
    ldx #$0120
    phx
    jsr sub_C01BC0
    plx
    inc a:$A157
    dec a:$A164
    bne @loc_C0080D
    pla
    sta a:$A164
    pla
    sta a:$A157
    inc a:$A156
@loc_C00828:
    ldx #$8120
    phx
    jsr sub_C01BC0
    plx
    inc a:$A157
    dec a:$A164
    bne @loc_C00828
    inc a:$A15E
    lda a:$A16C
    dec a
    dec a
    sta a:$A164
@loc_C00843:
    rts

sub_C00844:
    lda a:$A166
    sta a:$A157
    lda a:$A165
    sta a:$A156
    jsr sub_C00B36
    inc a:$A166
    dec a:$A164
    beq @loc_C0089A
    lda a:$A168
    sta a:$A157
    dec a:$A156
    jsr sub_C00B1D
    dec a:$A168
    dec a:$A164
    beq @loc_C0089A
    lda a:$A166
    sta a:$A157
    lda a:$A165
    sta a:$A156
    jsr sub_C00B36
    inc a:$A166
    dec a:$A164
    beq @loc_C0089A
    lda a:$A168
    sta a:$A157
    dec a:$A156
    jsr sub_C00B1D
    dec a:$A168
    dec a:$A164
    bne @loc_C0089D
@loc_C0089A:
    inc a:$A15E
@loc_C0089D:
    rts

sub_C0089E:
    lda a:$A166
    sta a:$A157
    lda a:$A165
    sta a:$A156
    jsr sub_C01BBD
    inc a:$A156
    jsr sub_C01BBD
    inc a:$A157
    jsr sub_C01BBD
    dec a:$A156
    jsr sub_C01BBD
    inc a:$A15E
    rts

sub_C008C3:
    lda a:$A162
    .a8
    cmp #$02
    beq @loc_C008D7
    .i16
    ldy #$002C
    ldx #$0000
@loc_C008D0:
    stz a:$9C00,x
    inx
    dey
    bne @loc_C008D0
@loc_C008D7:
    stz a:$A15E
    stz a:$A16D
    stz a:$A170
    lda f:$001D04
    bit #$80
    bne @loc_C008F5
    rep #$20
    .a16
    lda f:textStreamPtr
    inc a
    sta f:textStreamPtr
    sep #$20
    .a8
@loc_C008F5:
    lda f:$001D00
    ora #$80
    sta f:$001D00
    lda a:$A162
    cmp #$02
    bne @loc_C0090B
    lda #$01
    trb a:$A187
@loc_C0090B:
    jsr sub_C00F2C
    rts

sub_C0090F:
    .a8
    lda #$02
    sta a:$A16E
    .i16
    ldx #$9C00
    stx a:$A19B
    stz a:$9400
    rep #$20
    .a16
    lda #$06FF
    ldx #$9400
    ldy #$9401
    mvn $7E0000,$7E0000
    sep #$20
    .a8
    jsr sub_C009BA
    lda a:$A162
    cmp #$01
    beq @loc_C0093A
    jsr sub_C00968
@loc_C0093A:
    lda #$0F
    sta f:$001D04
    inc a:$A15C
    lda a:$CFF8
    beq @loc_C00962
    lda #$00
    xba
    lda a:$A24E
    tax
    lda a:$A24F,x
    sta a:$A21B
    lda #$04
    sta a:$A24F,x
    lda #$05
    sta a:$A15C
    jsr sub_C00D8B
@loc_C00962:
    lda #$20
    jsr sub_C00FFA
    rts

sub_C00968:
    .a8
    lda #$00
    xba
    lda a:$A24E
    tax
    lda f:data_C77161,x
    rep #$20
    .a16
    asl a
    sta a:$A173
    asl a
    clc
    adc a:$A173
    tay
    sep #$20
    .a8
    .i16
    ldx #$0000
    phy
    jsr sub_C00DFC
    lda #$00
    xba
    lda a:$A24E
    tax
    lda f:data_C77159,x
    rep #$20
    .a16
    asl a
    sta a:$A173
    asl a
    clc
    adc a:$A173
    tay
    ldx #$0008
    sep #$20
    .a8
    jsr sub_C00DFC
    ply
    ldx #$0010
    jsr sub_C00DFC
    rep #$20
    .a16
    lda #$7C1F
    sta f:bgPaletteShadow+22
    sep #$20
    .a8
    rts

sub_C009BA:
    .i16
    ldy #$0000
    sty a:$A199
    ldy #$9400
    rep #$20
    .a16
    lda a:$A24E
    and #$00FF
    xba
    lsr a
    clc
    adc #$D080
    tax
    lda #$0008
    sta a:$A173
@loc_C009D8:
    lda #$000F
    mvn $D20000,$7E0000
    tya
    clc
    adc a:$A199
    tay
    lda a:$A173
    dec a
    sta a:$A173
    bne @loc_C009D8
    sep #$20
    .a8
    lda #$00
    xba
    lda a:$A24E
    tax
    lda a:$A24F,x
    rep #$20
    .a16
    xba
    lsr a
    clc
    adc #$D480
    tax
    lda #$0008
    sta a:$A173
@loc_C00A08:
    lda #$000F
    mvn $D20000,$7E0000
    tya
    clc
    adc a:$A199
    tay
    lda a:$A173
    dec a
    sta a:$A173
    bne @loc_C00A08
    tyx
    lda #$00FF
    sta a:$000E,x
    lda #$4880
    sta f:$001D06
    lda #$0110
    jsr sub_C01936
    sep #$20
    .a8
    rts

sub_C00A34:
    jsr sub_C00D8B
    sta a:$A157
    sta a:$A166
    inc a
    sta a:$A168
    xba
    sta a:$A156
    sta a:$A165
    inc a
    sta a:$A167
    .i16
    ldx #$0120
    jsr sub_C01BC0
    inc a:$A156
    ldx #$8120
    jsr sub_C01BC0
    dec a:$A156
    inc a:$A157
    ldx #$4120
    jsr sub_C01BC0
    inc a:$A156
    ldx #$C120
    jsr sub_C01BC0
    inc a:$A15C
    lda a:$A162
    .a8
    cmp #$01
    bne @loc_C00A8C
    lda #$03
    sta a:$A15C
    lda a:$A196
    sta a:$A165
    lda a:$A197
    dec a
    sta a:$A166
@loc_C00A8C:
    rts

sub_C00A8D:
    lda a:$A165
    sta a:$A156
    lda a:$A166
    sta a:$A157
    .i16
    ldx #$0120
    jsr sub_C01BC0
    inc a:$A156
    ldx #$8120
    jsr sub_C01BC0
    dec a:$A157
    lda a:$A157
    sta a:$A166
    dec a:$A164
    beq @loc_C00B19
    ldx #$8120
    jsr sub_C01BC0
    dec a:$A156
    ldx #$0120
    jsr sub_C01BC0
    dec a:$A157
    lda a:$A157
    sta a:$A166
    dec a:$A164
    beq @loc_C00B19
    lda a:$A165
    sta a:$A156
    lda a:$A168
    sta a:$A157
    ldx #$0120
    jsr sub_C01BC0
    inc a:$A156
    ldx #$8120
    jsr sub_C01BC0
    inc a:$A157
    lda a:$A157
    sta a:$A168
    dec a:$A164
    beq @loc_C00B19
    ldx #$8120
    jsr sub_C01BC0
    dec a:$A156
    ldx #$0120
    jsr sub_C01BC0
    inc a:$A157
    lda a:$A157
    sta a:$A168
    dec a:$A164
    bne @loc_C00B1C
@loc_C00B19:
    inc a:$A15C
@loc_C00B1C:
    rts

sub_C00B1D:
    jsr sub_C01BBD
    dec a:$A157
    jsr sub_C01BC0
    inc a:$A157
    inc a:$A156
    jsr sub_C01BBD
    dec a:$A157
    jsr sub_C01BC0
    rts

sub_C00B36:
    jsr sub_C01BBD
    inc a:$A157
    jsr sub_C01BC0
    dec a:$A157
    inc a:$A156
    jsr sub_C01BBD
    inc a:$A157
    jsr sub_C01BC0
    rts

sub_C00B4F:
    lda a:$A166
    sta a:$A157
    lda a:$A165
    sta a:$A156
    lda a:$A16C
    inc a
    inc a
    lsr a
    bcc @loc_C00B64
    inc a
@loc_C00B64:
    sta a:$A164
    .a8
    lda #$00
    xba
    lda a:$A24E
    rep #$20
    .a16
    asl a
    sta a:$A173
    asl a
    asl a
    asl a
    asl a
    sec
    sbc a:$A173
    tax
    sep #$20
    .a8
    phx
@loc_C00B7F:
    lda f:data_C77169,x
    xba
    inx
    lda f:data_C77169,x
    inx
    xba
    txy
    tax
    jsr sub_C01BC0
    tyx
    inc a:$A157
    dec a:$A164
    bne @loc_C00B7F
    lda a:$A16C
    inc a
    inc a
    lsr a
    sta a:$A164
    bcc @loc_C00BA6
    dex
    dex
@loc_C00BA6:
    dex
@loc_C00BA7:
    lda f:data_C77169,x
    eor #$40
    xba
    dex
    lda f:data_C77169,x
    dex
    txy
    tax
    jsr sub_C01BC0
    tyx
    inc a:$A157
    dec a:$A164
    bne @loc_C00BA7
    lda a:$A16C
    inc a
    inc a
    lsr a
    bcc @loc_C00BCB
    inc a
@loc_C00BCB:
    sta a:$A164
    inc a:$A156
    .i16
    ldx #$0000
    lda a:$A166
    sta a:$A157
    plx
@loc_C00BDB:
    lda f:data_C77169,x
    xba
    inx
    lda f:data_C77169,x
    inx
    eor #$80
    txy
    xba
    tax
    jsr sub_C01BC0
    tyx
    inc a:$A157
    dec a:$A164
    bne @loc_C00BDB
    lda a:$A16C
    inc a
    inc a
    lsr a
    sta a:$A164
    bcc @loc_C00C04
    dex
    dex
@loc_C00C04:
    dex
@loc_C00C05:
    lda f:data_C77169,x
    eor #$C0
    xba
    dex
    lda f:data_C77169,x
    dex
    txy
    tax
    jsr sub_C01BC0
    tyx
    inc a:$A157
    dec a:$A164
    bne @loc_C00C05
    stz a:$A171
    stz a:$A172
    inc a:$A15C
    rts

sub_C00C2A:
    lda a:$A16C
    lsr a
    bcc @loc_C00C31
    inc a
@loc_C00C31:
    sta a:$A164
    lda a:$A166
    sta a:$A157
    lda a:$A165
    sta a:$A156
    .a8
    lda #$00
    xba
    lda a:$A24E
    rep #$20
    .a16
    asl a
    asl a
    asl a
    clc
    adc a:$A171
    tax
    sep #$20
    .a8
    lda f:data_C77259,x
    inx
    xba
    lda f:data_C77259,x
    xba
    tax
    phx
    jsr sub_C01BC0
    dec a:$A156
    jsr sub_C01BC0
    inc a:$A157
    inc a:$A156
@loc_C00C6E:
    .i16
    ldx #$0118
    jsr sub_C01BC0
    dec a:$A156
    jsr sub_C01BC0
    lda a:$A164
    cmp #$01
    bne @loc_C00C87
    lda a:$A16C
    lsr a
    bcs @loc_C00C99
@loc_C00C87:
    inc a:$A157
    inc a:$A156
    ldx #$0118
    jsr sub_C01BC0
    dec a:$A156
    jsr sub_C01BC0
@loc_C00C99:
    inc a:$A157
    inc a:$A156
    dec a:$A164
    bne @loc_C00C6E
    rep #$20
    .a16
    pla
    pha
    eor #$4000
    tax
    sep #$20
    .a8
    jsr sub_C01BC0
    dec a:$A156
    jsr sub_C01BC0
    lda a:$A156
    sta a:$A165
    dec a:$A163
    bne @loc_C00CC5
    brl @loc_C00D47
@loc_C00CC5:
    lda a:$A16C
    lsr a
    bcc @loc_C00CCC
    inc a
@loc_C00CCC:
    sta a:$A164
    lda a:$A167
    sta a:$A156
    lda a:$A166
    sta a:$A157
    rep #$20
    .a16
    pla
    eor #$8000
    tax
    phx
    sep #$20
    .a8
    jsr sub_C01BC0
    inc a:$A156
    jsr sub_C01BC0
    inc a:$A157
    dec a:$A156
@loc_C00CF4:
    ldx #$0118
    jsr sub_C01BC0
    inc a:$A156
    jsr sub_C01BC0
    inc a:$A157
    dec a:$A156
    lda a:$A164
    cmp #$01
    bne @loc_C00D13
    lda a:$A16C
    lsr a
    bcs @loc_C00D25
@loc_C00D13:
    ldx #$0118
    jsr sub_C01BC0
    inc a:$A156
    jsr sub_C01BC0
    inc a:$A157
    dec a:$A156
@loc_C00D25:
    dec a:$A164
    bne @loc_C00CF4
    rep #$20
    .a16
    pla
    eor #$4000
    tax
    sep #$20
    .a8
    jsr sub_C01BC0
    inc a:$A156
    jsr sub_C01BC0
    lda a:$A156
    sta a:$A167
    dec a:$A163
    bne @loc_C00D4A
@loc_C00D47:
    inc a:$A15C
@loc_C00D4A:
    inc a:$A171
    inc a:$A171
    rts

sub_C00D51:
    stz a:$A15C
    jsr sub_C0193F
    stz a:$A170
    lda f:$001D00
    .a8
    and #$FA
    sta f:$001D00
    lda f:$001D10
    and #$FC
    sta f:$001D10
    rep #$20
    .a16
    lda f:textStreamPtr
    inc a
    sta f:textStreamPtr
    sep #$20
    .a8
    jsr sub_C00F2C
    rts

sub_C00D7F:
    rep #$20
    .a16
    lda #$0100
    sta f:$001D08
    sep #$20
    .a8
    rts

sub_C00D8B:
    phb
    .a8
    lda #$C7
    pha
    plb
    lda #$00
    xba
    lda f:$7EA162
    asl a
    tax
    lda a:$7147,x
    xba
    lda a:$7148,x
    tay
    lda a:$7153,x
    sta f:$001D1A
    lda a:$7154,x
    sta f:$001D1B
    lda f:$7EA162
    cmp #$02
    bne @loc_C00DC2
    rep #$20
    .a16
    lda #$0500
    sta f:$001D1A
    sep #$20
    .a8
@loc_C00DC2:
    lda f:$7EA170
    cmp #$51
    beq @loc_C00DE5
    rep #$20
    .a16
    lda a:$714D,x
    sta f:$7EA169
    lda a:$7141,x
    sta f:$7EA196
    sep #$20
    .a8
    lda a:$7135,x
    xba
    lda a:$7136,x
    bra @loc_C00DEC
@loc_C00DE5:
    lda a:$713B,x
    xba
    lda a:$713C,x
@loc_C00DEC:
    plb
    rep #$20
    .a16
    pha
    tya
    xba
    sta a:$A163
    sta a:$A16B
    pla
    sep #$20
    .a8
    rts

sub_C00DFC:
    phb
    .a8
    lda #$D2
    pha
    plb
    lda #$06
@loc_C00E03:
    xba
    lda a:$DB80,y
    sta f:bgPaletteShadow+2,x
    xba
    inx
    iny
    dec a
    bne @loc_C00E03
    plb
    rep #$20
    .a16
    lda a:$A24E
    and #$00FF
    asl a
    tax
    lda a:$A23E,x
    sta f:bgPaletteShadow+4
    sta f:bgPaletteShadow+20
    sep #$20
    .a8
    rts

sub_C00E2A:
    xba
    pha
    stz a:$A198
    .a8
    lda #$08
@loc_C00E31:
    xba
    asl a
    ror a:$A198
    xba
    dec a
    bne @loc_C00E31
    pla
    xba
    lda a:$A198
    rts

sub_C00E40:
    php
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$00
    pha
    plb
    lda #$30
    lda #$00
@loc_C00E4E:
    stz a:$1D00,x
    inx
    dec a
    bne @loc_C00E4E
    lda #$01
    sta a:$1D1A
    lda #$7E
    pha
    plb
    ldy #$1260
    ldx #$0000
@loc_C00E64:
    stz a:$9000,x
    inx
    dey
    bne @loc_C00E64
    jsr sub_C00E8D
    ldx #$9C00
    stx a:$A19B
    lda #$01
    sta a:$A1C6
    lda #$06
    sta a:$A161
    ldx #$0008
    lda #$07
@loc_C00E83:
    sta a:$A24E,x
    dec a
    dex
    bne @loc_C00E83
    plb
    plp
    rtl

sub_C00E8D:
    .a8
    lda #$08
    sta a:$A175
    .i16
    ldx #$0000
    ldy #$0000
@loc_C00E98:
    phx
    lda #$00
    xba
    lda f:data_C77161,x
    asl a
    sta a:$A173
    asl a
    clc
    adc a:$A173
    tax
    rep #$20
    .a16
    lda f:data_D2DB82,x
    sta a:$A23E,y
    plx
    sep #$20
    .a8
    iny
    iny
    inx
    dec a:$A175
    bne @loc_C00E98
    rts

sub_C00EBF:
    pha
    phb
    php
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$7E
    pha
    plb
    lda a:$A196
    sta a:$A17C
    lda a:$A197
    sta a:$A17D
    ldx #$0122
    stx a:$A17E
    stz a:$A15C
    stz a:$A15D
    stz a:$A15E
    stz a:$A15F
    stz a:$A16D
    stz a:$A160
    stz a:$A170
    stz a:$A181
    stz a:$A1D0
    stz a:$A1A4
    lda f:$001D10
    and #$FE
    sta f:$001D10
    plp
    plb
    pla
    rtl

sub_C00F08:
    lda f:$7EA162
    .a8
    cmp #$02
    beq @loc_C00F2B
    rep #$20
    .a16
    lda f:textStreamPtr
    inc a
    sta a:$A1D1
    sep #$20
    .a8
    lda f:textStreamPtr+2
    sta a:$A1D3
    lda f:$7EA162
    sta f:$7EA188
@loc_C00F2B:
    rts

sub_C00F2C:
    phb
    .a8
    lda #$7E
    pha
    plb
    lda a:$A162
    cmp #$02
    bne @loc_C00F57
    lda a:$A188
    sta f:$7EA162
    jsr sub_C00D8B
    jsr sub_C0193F
    rep #$20
    .a16
    lda a:$A1D1
    sta f:textStreamPtr
    sep #$20
    .a8
    lda a:$A1D3
    sta f:textStreamPtr+2
@loc_C00F57:
    plb
    rts

sub_C00F59:
    .a8
    lda #$51
    sta a:$A170
    lda a:$A187
    and #$01
    bne loc_C00F7D
    lda #$04
    sta a:$A15E
    bra loc_C00F86

sub_C00F6C:
    .a8
    lda #$50
    sta a:$A170
    lda a:$A187
    and #$01
    bne loc_C00F86
    lda #$01
    tsb a:$A187

loc_C00F7D:
    jsr sub_C00F08
    .a8
    lda #$02
    sta f:$7EA162

loc_C00F86:
    rts

sub_C00F87:
    jsr sub_C00F08
    .a8
    lda #$02
    sta a:$A162
    jsr sub_C01999
    jsr sub_C00D8B
    jsr sub_C0193F
    lda #$53
    sta a:$A170
    lda f:$001D00
    ora #$04
    and #$BF
    sta f:$001D00
    rts

sub_C00FAA:
    .i16
    ldx #$0000
@loc_C00FAD:
    stz z:$00,x
    inx
    cpx #$0100
    bne @loc_C00FAD
    phb
    .a8
    lda #$7E
    pha
    plb
    ldx #$0600
@loc_C00FBD:
    stz a:$DFFF,x
    dex
    bne @loc_C00FBD
    ldx #$0080
@loc_C00FC6:
    stz a:$CBFF,x
    dex
    bne @loc_C00FC6
    lda #$01
    sta z:$D9
    sta a:$E000
    plb
    rts

sub_C00FD5:
    .a16
    lda #$2080
    sta f:soundCommand
    jsl Sound_Command
    rts

sub_C00FE1:
    phb
    .a8
    lda #$7E
    pha
    plb
    jsl sub_C00EBF
    lda #$00
    sta a:$A162
    lda #$50
    sta a:$A170
    jsl sub_C01063
    plb
    rts
