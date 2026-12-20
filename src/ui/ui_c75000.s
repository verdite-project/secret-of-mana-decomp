; ui/ui_c75000.s
; C7:5000-C7:5FFD
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export sub_C75000, sub_C7503D, sub_C7507F, sub_C750E0, sub_C75119, sub_C75124, sub_C75162
.export sub_C75217, sub_C75229, sub_C75273, sub_C75278, sub_C752AF, sub_C75386, sub_C75389
.export sub_C7538D, sub_C754B0, sub_C754DB, sub_C7557A, sub_C755D6, sub_C757D5, sub_C757DC
.export sub_C7595C, sub_C75979, sub_C759E0, sub_C75A1E, sub_C75AFC, sub_C75D17, sub_C75D96
.export sub_C75D9A, sub_C75DF9, sub_C75ED0, sub_C75ED4, sub_C75EE3, sub_C75F4A

sub_C75000:
    jsr sub_C75DDC
    .a8
    lda #$03
    sta a:$A20F
    jsl Menu_DrawScreenFar
    jsr sub_C75DF9
    jsl Menu_HideAllSpritesFar
    jsl sub_C75217
    .i16
    ldx #$6013
    stx a:$A159
    jsl sub_C7503D
    jsl Menu_UploadOamFar
    jsl Menu_ClearTimersFar
    lda #$12
    sta a:$A157
    stz a:$A158
    lda #$03
    sta a:$A156
    stz a:$A162
    stz a:$A1CC
    rtl

sub_C7503D:
    ldy a:$A159
    sty a:$A173
    .i16
    ldx #$0000
    ldy #$B021
    jsr sub_C75148
    lda a:$A173
    clc
    .a8
    adc #$0E
    sta a:$A173
    ldy #$F021
    jsr sub_C75148
    lda a:$A174
    clc
    adc #$08
    sta a:$A174
    ldy #$7021
    jsr sub_C75148
    lda a:$A173
    sec
    sbc #$0E
    sta a:$A173
    ldy #$3021
    jsr sub_C75148
    lda #$04
    tsb a:$A20A
    rtl

sub_C7507F:
    lda a:$A1CC
    pha
    rep #$20
    .a16
    lda a:$A22B
    asl a
    asl a
    sta a:$A173
    asl a
    clc
    adc a:$A173
    tax
    phx
    sep #$20
    .a8
    lda #$0C
@loc_C75098:
    stz a:$CC00,x
    inx
    dec a
    bne @loc_C75098
    stz a:$A1CD
    ply
    rep #$20
    .a16
    .i16
    ldx #$00D2
@loc_C750A8:
    lda a:$9000,x
    phx
    sec
    sbc #$2058
    lsr a
    tax
    sep #$20
    .a8
    lda f:data_C774B2,x
    sta a:$CC00,y
    rep #$20
    .a16
    iny
    plx
    inx
    inx
    dec a:$A1CC
    bne @loc_C750A8
    sep #$20
    .a8
    pla
    sta a:$A1CC
    rep #$20
    .a16
    lda a:$A22B
    and #$00FF
    xba
    asl a
    tax
    sep #$20
    .a8
    php
    jsl sub_C00039
    plp
    rtl

sub_C750E0:
    .a8
    lda #$00
    xba
    lda a:$A15A
    sec
    sbc #$48
    and #$F8
    rep #$20
    .a16
    asl a
    asl a
    asl a
    sta a:$A173
    lda a:$A159
    and #$00FF
    sec
    sbc #$0010
    and #$00F8
    lsr a
    lsr a
    clc
    adc a:$A173
    tax
    lda a:$9246,x
    sec
    beq @loc_C75116
    sta a:$A1A0
    inc a
    inc a
    sta a:$A1A2
    clc
@loc_C75116:
    sep #$20
    .a8
    rtl

sub_C75119:
    rep #$20
    .a16
    lda #$0000
    sta a:$A1A0
    sta a:$A1A2

sub_C75124:
    rep #$20
    .a16
    lda a:$A156
    and #$00FF
    xba
    lsr a
    lsr a
    clc
    adc a:$A157
    tax
    lda a:$A1A0
    sta a:$9000,x
    lda a:$A1A2
    sta a:$9040,x
    sep #$20
    .a8
    lda #$02
    tsb a:$A20A
    rtl

sub_C75148:
    phy
    lda a:$A173
    sta a:$9C00,x
    inx
    lda a:$A174
    sta a:$9C00,x
    inx
    pla
    sta a:$9C00,x
    inx
    pla
    sta a:$9C00,x
    inx
    rts

sub_C75162:
    .a8
    lda #$03
    sta a:$A175
@loc_C75167:
    lda a:$A175
    dec a
    cmp a:$A22B
    beq @loc_C7517B
    stz a:$A171
    jsr sub_C75181
    lda a:$A171
    beq @loc_C75180
@loc_C7517B:
    dec a:$A175
    bne @loc_C75167
@loc_C75180:
    rtl

sub_C75181:
    rep #$20
    .a16
    lda a:$A22B
    and #$00FF
    asl a
    asl a
    sta a:$A173
    asl a
    clc
    adc a:$A173
    tax
    lda a:$A175
    and #$00FF
    dec a
    asl a
    asl a
    sta a:$A173
    asl a
    clc
    adc a:$A173
    tay
    sep #$20
    .a8
    lda #$0C
    sta a:$A1D0
@loc_C751AD:
    lda a:$CC00,y
    cmp a:$CC00,x
    beq @loc_C751BA
    lda #$01
    sta a:$A171
@loc_C751BA:
    inx
    iny
    dec a:$A1D0
    bne @loc_C751AD
    rts

sub_C751C2:
    phb
    .a8
    lda #$7E
    pha
    plb
    .i16
    ldx #$0000
    ldy #$0180
@loc_C751CD:
    stz a:$E180,x
    stz a:$E380,x
    stz a:$E580,x
    inx
    dey
    bne @loc_C751CD
    lda #$80
    sta a:$E180
    sta a:$E1E7
    inc a
    sta a:$E380
    sta a:$E3E7
    inc a
    sta a:$E580
    sta a:$E5E7
    stz a:$CC6A
    stz a:$CC6B
    stz a:$CC6C
    stz a:$CC70
    lda #$75
    sta a:$A25A
    stz a:$A25B
    lda #$0F
    sta a:$A257
    sta a:$A258
    sta a:$A259
    stz z:$EE
    stz z:$EF
    stz z:$F0
    plb
    rts

sub_C75217:
    .a8
    lda #$00
    xba
    lda a:$A22B
    asl a
    tax
    jsr (.loword(data_C75223),x)
    rtl

data_C75223:
    .addr .loword(sub_C75EC8)
    .addr .loword(sub_C75ECC)
    .addr .loword(sub_C75EE7)

sub_C75229:
    .a8
    lda #$08
    jsl Ui_PlaySoundEffectFar
    stz a:$A220
    lda #$00
    sta a:$A20F
    jsl Menu_DrawScreenFar
    jsl Menu_HideAllSpritesFar
    jsl Menu_UploadOamFar
    jsl sub_C7595C
    lda #$00
    sta a:$A211
    jsr sub_C75BCA
    lda a:$A215
    inc a
    beq @loc_C7525A
    inc a:$A211
    bra @loc_C75260
@loc_C7525A:
    lda #$00
    sta f:$307FFF
@loc_C75260:
    lda #$06
    sta a:$A202
    jsl sub_C757DC
    lda #$00
    sta a:$A202
    jsl Menu_ClearTimersFar
    rtl

sub_C75273:
    jsr sub_C75DDC
    bra loc_C7527B

sub_C75278:
    stz a:$A220

loc_C7527B:
    .a8
    lda #$FF
    sta a:$A20F
    lda #$02
    tsb a:$A212
    jsl Menu_DrawScreenFar
    jsl Menu_HideAllSpritesFar
    jsl Menu_UploadOamFar
    jsl sub_C7595C
    lda f:$307FFF
    cmp #$04
    bcc @loc_C7529F
    lda #$00
@loc_C7529F:
    sta f:$307FFF
    sta a:$A211
    jsl sub_C757DC
    jsl Menu_ClearTimersFar
    rtl

sub_C752AF:
    jsr sub_C75DDC
    .a8
    lda #$01
    sta a:$A20F
    jsl Menu_DrawScreenFar
    jsr sub_C7553F
    jsr sub_C75DF9
    lda a:$A215
    sta a:$A216
    lda a:$A211
    sta a:$A162
    beq @loc_C752D8
@loc_C752CF:
    lsr a:$A216
    lsr a:$A216
    dec a
    bne @loc_C752CF
@loc_C752D8:
    lda #$00
    sta a:$A177
    .i16
    ldx #$0000
@loc_C752E0:
    jsr sub_C7530C
    inc a:$A177
    lda #$03
    cmp a:$A177
    bne @loc_C752E0
    jsr sub_C75369
    lda a:$A216
    and #$03
    cmp #$03
    beq @loc_C752FC
    jsr sub_C7541E
@loc_C752FC:
    jsl Menu_HideAllSpritesFar
    jsr sub_C75E95
    jsl Menu_UploadOamFar
    jsl Menu_ClearTimersFar
    rtl

sub_C7530C:
    phx
    rep #$20
    .a16
    jsr sub_C75D00
    stx a:$A171
    lda a:$A177
    and #$00FF
    asl a
    sta a:$A173
    asl a
    clc
    adc a:$A173
    clc
    adc a:$A171
    tax
    sep #$20
    .a8
    lda f:$306283,x
    plx
    cmp #$01
    bne @loc_C7535F
    lda a:$A216
    and #$03
    cmp #$03
    beq @loc_C7535F
    jsr sub_C75394
    lda #$07
    jsr sub_C759E0
    jsr sub_C753C8
    jsr sub_C7538D
    jsr sub_C75386
    jsr sub_C753D6
    jsr sub_C7538D
    jsr sub_C75386
    jsr sub_C753EB
    jsr sub_C7538D
    bra @loc_C75368
@loc_C7535F:
    jsr sub_C7538D
    jsr sub_C7538D
    jsr sub_C7538D
@loc_C75368:
    rts

sub_C75369:
    phx
    .i16
    ldx #$70C0
    stx a:$A18C
    ldx #$0300
    stx a:$A191
    ldx #$0180
    stx a:$A199
    .a8
    lda #$09
    sta a:$A171
    plx
    jsr sub_C75D9A
    rts

sub_C75386:
    jsr sub_C75389

sub_C75389:
    .a8
    lda #$80
    bra loc_C7538F

sub_C7538D:
    .a8
    lda #$7F

loc_C7538F:
    sta a:$9C00,x
    inx
    rts

sub_C75394:
    txy
    rep #$20
    .a16
    jsr sub_C75D00
    stx a:$A171
    lda a:$A177
    and #$00FF
    asl a
    asl a
    sta a:$A173
    asl a
    clc
    adc a:$A173
    clc
    adc a:$A171
    tax
    sep #$20
    .a8
    lda #$0C
@loc_C753B6:
    xba
    lda f:$306003,x
    sta a:$9C00,y
    beq @loc_C753C6
    inx
    iny
    xba
    dec a
    bne @loc_C753B6
@loc_C753C6:
    tyx
    rts

sub_C753C8:
    .a8
    lda #$A6
    sta a:$9C00,x
    inx
    jsr sub_C75386
    dex
    jsr sub_C75AF8
    rts

sub_C753D6:
    .a8
    lda #$A2
    sta a:$9C00,x
    inx
    lda #$AA
    sta a:$9C00,x
    inx
    lda #$06
    jsr sub_C759E0
    jsr sub_C759FC
    rts

sub_C753EB:
    lda a:$A177
    beq @loc_C75407
    .a8
    lda #$A7
    sta a:$9C00,x
    inx
    lda #$AA
    sta a:$9C00,x
    inx
    lda #$06
    jsr sub_C759E0
    jsr sub_C75389
    jsr sub_C75408
@loc_C75407:
    rts

sub_C75408:
    jsr sub_C75B86
    jsr sub_C75AFC
    .a8
    lda #$C1
    sta a:$9C00,x
    inx
    jsr sub_C75389
    jsr sub_C75BA8
    jsr sub_C75AFC
    rts

sub_C7541E:
    .i16
    ldx #$0000
    ldy #$0008
    .a8
    lda #$7F
@loc_C75426:
    sta a:$9C00,x
    inx
    dey
    bne @loc_C75426
    stz a:$A17A
    stz a:$A17B
@loc_C75433:
    ldx a:$A17A
    phx
    jsr (.loword(data_C75F8F),x)
    txy
    plx
    rep #$20
    .a16
    lda f:data_C75F97,x
    sta a:$A18C
    lda f:data_C75F9F,x
    sta a:$A191
    tyx
    sep #$20
    .a8
    lda #$01
    sta a:$A171
    jsr sub_C75D9A
    lda a:$A17A
    inc a
    inc a
    sta a:$A17A
    cmp #$08
    bne @loc_C75433
    rts

sub_C75464:
    .i16
    ldx #$0000
    jsr sub_C75B17
    tya
    clc
    .a8
    adc #$B5
    sta a:$9C00,x
    inx
    rts

sub_C75473:
    rep #$20
    .a16
    jsr sub_C75D00
    txa
    clc
    adc #$006D
    tax
    sep #$20
    .a8
    .i16
    ldy #$0000
    lda #$04
@loc_C75485:
    xba
    lda f:$306000,x
    sta a:$A136,y
    inx
    iny
    xba
    dec a
    bne @loc_C75485
    jsl sub_C754DB
    ldx #$0000
    ldy #$0008
    lda #$80
@loc_C7549F:
    sta a:$9C00,x
    inx
    dey
    bne @loc_C7549F
    jsr sub_C754B0
    lda #$A1
    sta a:$9C00,x
    inx
    rts

sub_C754B0:
    .i16
    ldy #$0000
    .a8
    lda #$06
@loc_C754B5:
    xba
    lda a:$A136,y
    iny
    cmp #$00
    bne @loc_C754C7
    jsr sub_C75389
    xba
    dec a
    bne @loc_C754B5
    iny
    xba
@loc_C754C7:
    xba
    dey
    inc a
@loc_C754CA:
    xba
    lda a:$A136,y
    iny
    clc
    adc #$B5
    sta a:$9C00,x
    inx
    xba
    dec a
    bne @loc_C754CA
    rts

sub_C754DB:
    .i16
    ldy #$0000
    .a8
    lda #$04
@loc_C754E0:
    xba
    lda #$00
    sta a:$A146,y
    iny
    xba
    dec a
    bne @loc_C754E0
    ldy #$0018
    sta a:$A175
    sed
@loc_C754F2:
    lda #$04
    ldx #$0000
    clc
@loc_C754F8:
    xba
    lda a:$A146,x
    adc a:$A146,x
    sta a:$A146,x
    inx
    xba
    dec a
    bne @loc_C754F8
    asl a:$A136
    rol a:$A137
    rol a:$A138
    lda #$00
    adc a:$A146
    sta a:$A146
    dey
    bne @loc_C754F2
    cld
    ldx #$0001
    ldy #$0003
    lda a:$A149
    sta a:$A136
@loc_C75528:
    lda a:$A145,y
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:$A136,x
    inx
    pla
    and #$0F
    sta a:$A136,x
    inx
    dey
    bne @loc_C75528
    rtl

sub_C7553F:
    .i16
    ldx #$008E
    rep #$20
    .a16
    lda #$0009
    sta a:$A171
    ldy #$2218
@loc_C7554D:
    lda #$000C
    sta a:$A173
    tya
    phx
@loc_C75555:
    sta a:$9000,x
    inc a
    inc a
    sta a:$9040,x
    inc a
    inc a
    inx
    inx
    dec a:$A173
    bne @loc_C75555
    tay
    pla
    clc
    adc #$0080
    tax
    tya
    dec a:$A171
    bne @loc_C7554D
    sep #$20
    .a8
    jsl Menu_UploadTilemapFar
    rts

sub_C7557A:
    lda a:$A211
    sta f:$307FFF
    jsr sub_C7583C
    lda a:$A212
    .a8
    bit #$04
    bne @loc_C755D5
    inx
    phx
    inx
    inx
    .i16
    ldy #$CC00
    jsr sub_C7587A
    ldy #$CF00
    jsr sub_C7588B
    ldy #$E180
    jsr sub_C7587A
    ldy #$E380
    jsr sub_C7587A
    ldy #$E580
    jsr sub_C7587A
    jsr sub_C758A8
    jsr sub_C758D1
    jsr sub_C758FA
    jsr sub_C75906
    jsr sub_C7592E
    jsr sub_C7591A
    jsr sub_C75948
    jsr sub_C758EB
    plx
    phx
    jsl sub_C00021
    lda #$FE
    sta f:$00011F
    plx
    jsr sub_C7593C
@loc_C755D5:
    rtl

sub_C755D6:
    jsr sub_C757C6
    phx
    inx
    inx
    inx
    .i16
    ldy #$CC00
    jsr sub_C756E1
    ldy #$CF00
    jsr sub_C756F6
    ldy #$E180
    jsr sub_C756E1
    ldy #$E380
    jsr sub_C756E1
    ldy #$E580
    jsr sub_C756E1
    jsr sub_C7571E
    jsr sub_C75731
    jsr sub_C7574F
    jsr sub_C7576F
    jsr sub_C7579F
    jsr sub_C75787
    jsr sub_C75618
    jsr sub_C756D0
    plx
    jsr sub_C756A9
    rtl

sub_C75618:
    lda a:$A211
    sta a:$A178
    jsr sub_C75682
    lda a:$A175
    inc a
    .a8
    cmp #$64
    bcc @loc_C7562B
    lda #$01
@loc_C7562B:
    sta a:$A175
    pha
    lda a:$A178
    sta a:$A211
    jsr sub_C757C6
    pla
    sta f:$3062B7,x
    sta f:$3072B7,x
    sta f:$3062B8,x
    sta f:$3072B8,x
    jsr sub_C75653
    lda a:$A178
    sta a:$A211
    rts

sub_C75653:
    phx
    .i16
    ldy #$0004
    stz a:$A211
@loc_C7565A:
    jsr sub_C7583C
    .a8
    lda #$04
    bit a:$A212
    bne @loc_C75675
    jsr sub_C757C6
    lda a:$A175
    sta f:$3062B8,x
    sta f:$3072B8,x
    jsr sub_C756A9
@loc_C75675:
    lda #$04
    trb a:$A212
    inc a:$A211
    dey
    bne @loc_C7565A
    plx
    rts

sub_C75682:
    stz a:$A211
@loc_C75685:
    jsr sub_C7583C
    .a8
    lda #$04
    bit a:$A212
    beq @loc_C756A1
    trb a:$A212
    lda a:$A211
    inc a
    sta a:$A211
    cmp #$04
    bne @loc_C75685
    lda #$00
    bra @loc_C756A5
@loc_C756A1:
    lda f:$3062B8,x
@loc_C756A5:
    sta a:$A175
    rts

sub_C756A9:
    .a8
    lda #$C5
    sta f:$306000,x
    sta f:$307000,x
    lda #$3A
    sta f:$3062BB,x
    sta f:$3072BB,x
    jsr sub_C75CDC
    rep #$20
    .a16
    lda a:$A173
    sta f:$306001,x
    sta f:$307001,x
    sep #$20
    .a8
    rts

sub_C756D0:
    rep #$20
    .a16
    lda f:returnDoor
    sta f:$3062B9,x
    sta f:$3072B9,x
    sep #$20
    .a8
    rts

sub_C756E1:
    .a8
    lda #$80
@loc_C756E3:
    xba
    lda a:$0000,y
    sta f:$306000,x
    sta f:$307000,x
    inx
    iny
    xba
    dec a
    bne @loc_C756E3
    rts

sub_C756F6:
    .a8
    lda #$80
    sta a:$A175
@loc_C756FB:
    lda a:$0000,y
    asl a
    asl a
    asl a
    asl a
    sta a:$A1CB
    lda a:$0001,y
    and #$0F
    ora a:$A1CB
    sta f:$306000,x
    sta f:$307000,x
    iny
    iny
    inx
    dec a:$A175
    bne @loc_C756FB
    rts

sub_C7571E:
    .i16
    ldy #$E000
    jsr sub_C757B1
    ldy #$E200
    jsr sub_C757B1
    ldy #$E400
    jsr sub_C757B1
    rts

sub_C75731:
    phb
    .a8
    lda #$00
    pha
    plb
    lda #$03
    .i16
    ldy #$0000
@loc_C7573B:
    xba
    lda a:$00EE,y
    sta f:$306000,x
    sta f:$307000,x
    inx
    iny
    xba
    dec a
    bne @loc_C7573B
    plb
    rts

sub_C7574F:
    lda z:$D9
    .a8
    bit #$80
    bne @loc_C75763
    lda z:$DA
    bit #$80
    bne @loc_C75763
    lda z:$DB
    bit #$80
    bne @loc_C75763
    lda #$01
@loc_C75763:
    and #$0F
    sta f:$306000,x
    sta f:$307000,x
    inx
    rts

sub_C7576F:
    .i16
    ldy #$0000
    .a8
    lda #$11
@loc_C75774:
    xba
    lda a:$A23E,y
    sta f:$306000,x
    sta f:$307000,x
    inx
    iny
    xba
    dec a
    bne @loc_C75774
    rts

sub_C75787:
    .i16
    ldy #$0000
    .a8
    lda #$0C
@loc_C7578C:
    xba
    lda a:$A24F,y
    sta f:$306000,x
    sta f:$307000,x
    inx
    iny
    xba
    dec a
    bne @loc_C7578C
    rts

sub_C7579F:
    rep #$20
    .a16
    lda a:$A25A
    sta f:$306000,x
    sta f:$307000,x
    inx
    inx
    sep #$20
    .a8
    rts

sub_C757B1:
    .a8
    lda #$06
@loc_C757B3:
    xba
    lda a:$0000,y
    sta f:$306000,x
    sta f:$307000,x
    iny
    inx
    xba
    dec a
    bne @loc_C757B3
    rts

sub_C757C6:
    rep #$20
    .a16
    lda a:$A211
    and #$00FF
    xba
    asl a
    asl a
    tax
    sep #$20
    .a8
    rts

sub_C757D5:
    .a8
    lda #$00
    sta a:$A1CB
    bra loc_C757E1

sub_C757DC:
    .a8
    lda #$18
    sta a:$A1CB

loc_C757E1:
    rep #$20
    .a16
    lda a:$A211
    and #$00FF
    asl a
    asl a
    tax
    lda a:$A1E0,x
    pha
    lda a:$A1E2,x
    sta a:$A16B
    sep #$20
    .a8
    lda a:$A16B
    inc a
    inc a
    sta a:$A163
    plx
@loc_C75801:
    lda a:$A16C
    inc a
    inc a
    sta a:$A164
    phx
@loc_C7580A:
    lda a:$9001,x
    and #$E3
    ora a:$A1CB
    sta a:$9001,x
    inx
    inx
    dec a:$A164
    bne @loc_C7580A
    rep #$20
    .a16
    pla
    clc
    adc #$0040
    tax
    sep #$20
    .a8
    dec a:$A163
    bne @loc_C75801
    lda a:$A202
    cmp #$06
    beq @loc_C75836
    jsl Ui_PlayCursorSoundFar
@loc_C75836:
    lda #$02
    tsb a:$A20A
    rtl

sub_C7583C:
    lda a:$A215
    sta a:$A216
    lda a:$A211
    pha
    rep #$20
    .a16
    and #$00FF
    xba
    asl a
    asl a
    tax
    sep #$20
    .a8
    pla
    beq @loc_C7585D
@loc_C75854:
    lsr a:$A216
    lsr a:$A216
    dec a
    bne @loc_C75854
@loc_C7585D:
    lda a:$A216
    bit #$01
    beq @loc_C75879
    bit #$02
    bne @loc_C75874
    rep #$20
    .a16
    txa
    clc
    adc #$1000
    tax
    sep #$20
    .a8
    bra @loc_C75879
@loc_C75874:
    lda #$04
    tsb a:$A212
@loc_C75879:
    rts

sub_C7587A:
    .a8
    lda #$80
@loc_C7587C:
    xba
    lda f:$306000,x
    sta a:$0000,y
    inx
    iny
    xba
    dec a
    bne @loc_C7587C
    rts

sub_C7588B:
    .a8
    lda #$80
@loc_C7588D:
    xba
    lda f:$306000,x
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:$0000,y
    iny
    pla
    and #$0F
    sta a:$0000,y
    iny
    inx
    xba
    dec a
    bne @loc_C7588D
    rts

sub_C758A8:
    .i16
    ldy #$E000
    .a8
    lda #$03
    sta a:$A175
@loc_C758B0:
    lda #$06
    phy
@loc_C758B3:
    xba
    lda f:$306000,x
    sta a:$0000,y
    inx
    iny
    xba
    dec a
    bne @loc_C758B3
    rep #$20
    .a16
    pla
    clc
    adc #$0200
    tay
    sep #$20
    .a8
    dec a:$A175
    bne @loc_C758B0
    rts

sub_C758D1:
    phb
    .a8
    lda #$00
    pha
    plb
    .i16
    ldy #$0000
    lda #$03
@loc_C758DB:
    xba
    lda f:$306000,x
    sta a:$00EE,y
    inx
    iny
    xba
    dec a
    bne @loc_C758DB
    plb
    rts

sub_C758EB:
    inx
    inx
    rep #$20
    .a16
    lda f:$306000,x
    sta f:returnDoor
    sep #$20
    .a8
    rts

sub_C758FA:
    lda f:$306000,x
    inx
    sta z:$D9
    stz z:$DA
    stz z:$DB
    rts

sub_C75906:
    .i16
    ldy #$0000
    .a8
    lda #$11
@loc_C7590B:
    xba
    lda f:$306000,x
    sta a:$A23E,y
    inx
    iny
    xba
    dec a
    bne @loc_C7590B
    rts

sub_C7591A:
    .i16
    ldy #$0000
    .a8
    lda #$08
@loc_C7591F:
    xba
    lda f:$306000,x
    sta a:$A24F,y
    inx
    iny
    xba
    dec a
    bne @loc_C7591F
    rts

sub_C7592E:
    rep #$20
    .a16
    lda f:$306000,x
    sta a:$A25A
    sep #$20
    .a8
    inx
    inx
    rts

sub_C7593C:
    rep #$20
    .a16
    lda f:$306000,x
    sta a:$A23C
    sep #$20
    .a8
    rts

sub_C75948:
    .i16
    ldy #$0000
    .a8
    lda #$03
@loc_C7594D:
    xba
    lda f:$306000,x
    sta a:$A257,y
    inx
    iny
    xba
    dec a
    bne @loc_C7594D
    rts

sub_C7595C:
    .a8
    lda #$19
    sta f:CGADD
    lda #$00
    xba
    lda #$30
    tax
    lda #$06
@loc_C7596A:
    xba
    lda f:data_D2DBC0,x
    sta f:CGDATA
    inx
    xba
    dec a
    bne @loc_C7596A
    rtl

sub_C75979:
    .a8
    lda #$00
    sta a:$A162
    jsr sub_C75BCA
    lda a:$A215
    sta a:$A216
@loc_C75987:
    stz a:$A1D4
    jsr sub_C759EC
    jsr sub_C75AAB
    jsr sub_C7538D
    jsr sub_C75386
    jsr sub_C75389
    stz a:$A177
    jsr sub_C759FC
    .i16
    ldy #$0000
    sty a:$A199
    jsr sub_C75D68
    ldx #$0000
    lda #$05
    jsr sub_C759E0
    jsr sub_C75A32
    jsr sub_C7538D
    lda #$03
    jsr sub_C759E0
    jsr sub_C75389
    jsr sub_C75A8A
    ldy #$02A0
    sty a:$A199
    jsr sub_C75D68
    lsr a:$A216
    lsr a:$A216
    inc a:$A162
    lda #$04
    cmp a:$A162
    bne @loc_C75987
    lda #$02
    trb a:$A20A
    rtl

sub_C759E0:
    asl a
    sta a:$9C01,x
    .a8
    lda #$5C
    sta a:$9C00,x
    inx
    inx
    rts

sub_C759EC:
    .i16
    ldx #$0000
    lda a:$A216
    .a8
    and #$03
    cmp #$03
    beq @loc_C759FB
    jsr sub_C75AED
@loc_C759FB:
    rts

sub_C759FC:
    lda a:$A216
    .a8
    and #$03
    cmp #$03
    beq @loc_C75A1D
    jsr sub_C75B48
    jsr sub_C75D17
    jsr sub_C75A1E
    lda #$C1
    sta a:$9C00,x
    inx
    jsr sub_C75B67
    jsr sub_C75D17
    jsr sub_C75A1E
@loc_C75A1D:
    rts

sub_C75A1E:
    lda a:$A237
    bne @loc_C75A2A
    .a8
    lda #$80
    sta a:$9C00,x
    bra @loc_C75A2D
@loc_C75A2A:
    sta a:$9C00,x
@loc_C75A2D:
    inx
    jsr sub_C75AFF
    rts

sub_C75A32:
    lda a:$A216
    .a8
    and #$03
    cmp #$03
    beq loc_C75A86

sub_C75A3B:
    phx
    rep #$20
    .a16
    jsr sub_C75D00
    sep #$20
    .a8
    lda #$00
    xba
    lda f:$306101,x
    and #$0F
    asl a
    asl a
    asl a
    asl a
    sta a:$A173
    lda f:$306102,x
    and #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc a:$A173
    asl a
    tay
    plx
    phb
    lda #$CA
    pha
    plb
    rep #$20
    .a16
    lda a:$0B82,y
    tay
    sep #$20
    .a8
    lda #$80
    sta f:$7E9C00,x
    inx
@loc_C75A78:
    lda a:$0000,y
    beq @loc_C75A85
    sta f:$7E9C00,x
    inx
    iny
    bra @loc_C75A78
@loc_C75A85:
    plb

loc_C75A86:
    rts

sub_C75A87:
    .i16
    ldx #$0000

sub_C75A8A:
    lda a:$A216
    .a8
    and #$03
    cmp #$03
    beq @loc_C75AAA
    phx
    rep #$20
    .a16
    jsr sub_C75D00
    lda f:$3062B7,x
    and #$007F
    tay
    sep #$20
    .a8
    plx
    jsr sub_C75389
    jsr sub_C75AFC
@loc_C75AAA:
    rts

sub_C75AAB:
    .a8
    lda #$05
    jsr sub_C759E0
    lda a:$A216
    and #$03
    cmp #$03
    bne @loc_C75AD0
    txy
    .i16
    ldx #$0000
    lda #$05
@loc_C75ABF:
    xba
    lda f:data_C77805,x
    sta a:$9C00,y
    iny
    inx
    xba
    dec a
    bne @loc_C75ABF
    tyx
    bra @loc_C75AEC
@loc_C75AD0:
    rep #$20
    .a16
    phx
    jsr sub_C75D00
    sep #$20
    .a8
    ply
    lda #$0C
@loc_C75ADB:
    xba
    lda f:$306003,x
    beq @loc_C75AEB
    sta a:$9C00,y
    inx
    iny
    xba
    dec a
    bne @loc_C75ADB
@loc_C75AEB:
    tyx
@loc_C75AEC:
    rts

sub_C75AED:
    jsr sub_C75389
    .a8
    lda #$A6
    sta a:$9C00,x
    stz a:$A177

sub_C75AF8:
    inx
    jsr sub_C75B25

sub_C75AFC:
    jsr sub_C75D17

sub_C75AFF:
    lda a:$A238
    bne @loc_C75B0B
    .a8
    lda #$80
    sta a:$9C00,x
    bra @loc_C75B0E
@loc_C75B0B:
    sta a:$9C00,x
@loc_C75B0E:
    inx
    lda a:$A239
    sta a:$9C00,x
    inx
    rts

sub_C75B17:
    rep #$20
    .a16
    phx
    jsr sub_C75D00
    sep #$20
    .a8
    jsl sub_C02A14
    plx
    rts

sub_C75B25:
    rep #$20
    .a16
    phx
    jsr sub_C75D00
    stx a:$A171
    lda a:$A177
    and #$00FF
    xba
    lsr a
    clc
    adc a:$A171
    tax
    lda f:$306104,x
    inc a
    and #$00FF
    plx
    tay
    sep #$20
    .a8
    rts

sub_C75B48:
    rep #$20
    .a16
    phx
    jsr sub_C75D00
    stx a:$A171
    lda a:$A177
    and #$00FF
    xba
    lsr a
    clc
    adc a:$A171
    tax
    lda f:$306105,x
    plx
    tay
    sep #$20
    .a8
    rts

sub_C75B67:
    rep #$20
    .a16
    phx
    jsr sub_C75D00
    stx a:$A171
    lda a:$A177
    and #$00FF
    xba
    lsr a
    clc
    adc a:$A171
    tax
    lda f:$306107,x
    plx
    tay
    sep #$20
    .a8
    rts

sub_C75B86:
    rep #$20
    .a16
    phx
    jsr sub_C75D00
    stx a:$A171
    lda a:$A177
    and #$00FF
    xba
    lsr a
    clc
    adc a:$A171
    tax
    lda f:$306109,x
    and #$00FF
    plx
    tay
    sep #$20
    .a8
    rts

sub_C75BA8:
    rep #$20
    .a16
    phx
    jsr sub_C75D00
    stx a:$A171
    lda a:$A177
    and #$00FF
    xba
    lsr a
    clc
    adc a:$A171
    tax
    lda f:$30610A,x
    and #$00FF
    plx
    tay
    sep #$20
    .a8
    rts

sub_C75BCA:
    stz a:$A215
    stz a:$A216
    jsr sub_C75BDA
    jsr sub_C75C74
    jsr sub_C75C1F
    rts

sub_C75BDA:
    .a8
    lda #$04
    sta a:$A175
    .i16
    ldx #$0000
@loc_C75BE2:
    phx
    phx
    jsr sub_C75C04
    rep #$20
    .a16
    pla
    clc
    adc #$1000
    tax
    sep #$20
    .a8
    jsr sub_C75C04
    rep #$20
    .a16
    pla
    clc
    adc #$0400
    tax
    sep #$20
    .a8
    dec a:$A175
    bne @loc_C75BE2
    rts

sub_C75C04:
    lda f:$306000,x
    .a8
    cmp #$C5
    bne @loc_C75C14
    lda f:$3062BB,x
    cmp #$3A
    beq @loc_C75C1A
@loc_C75C14:
    sec
    ror a:$A216
    bra @loc_C75C1E
@loc_C75C1A:
    clc
    ror a:$A216
@loc_C75C1E:
    rts

sub_C75C1F:
    .i16
    ldx #$0000
    .a8
    lda #$04
    sta a:$A175
@loc_C75C27:
    phx
    jsr sub_C75C3B
    rep #$20
    .a16
    pla
    clc
    adc #$0400
    tax
    sep #$20
    .a8
    dec a:$A175
    bne @loc_C75C27
    rts

sub_C75C3B:
    .a8
    lda #$02
@loc_C75C3D:
    pha
    ror a:$A216
    bcs @loc_C75C5B
    jsr sub_C75CDC
    lda a:$A173
    cmp f:$306001,x
    bne @loc_C75C5B
    lda a:$A174
    cmp f:$306002,x
    bne @loc_C75C5B
    clc
    bra @loc_C75C61
@loc_C75C5B:
    sec
    ror a:$A215
    bra @loc_C75C65
@loc_C75C61:
    clc
    ror a:$A215
@loc_C75C65:
    rep #$20
    .a16
    txa
    clc
    adc #$1000
    tax
    sep #$20
    .a8
    pla
    dec a
    bne @loc_C75C3D
    rts

sub_C75C74:
    lda a:$A216
    pha
    phb
    .a8
    lda #$30
    pha
    plb
    .i16
    ldx #$0000
    lda #$04
    sta f:uiLoopCount
@loc_C75C86:
    phx
    lda f:$7EA216
    ror a
    bcs @loc_C75CB0
    ror a
    sta f:$7EA216
    bcs @loc_C75CB5
    ldy #$02BB
@loc_C75C98:
    lda a:$6000,x
    cmp a:$7000,x
    bne @loc_C75CB5
    inx
    dey
    bne @loc_C75C98
    lda f:$7EA215
    ror a
    ror a
    sta f:$7EA215
    bra @loc_C75CC1
@loc_C75CB0:
    ror a
    sta f:$7EA216
@loc_C75CB5:
    lda f:$7EA215
    sec
    ror a
    sec
    ror a
    sta f:$7EA215
@loc_C75CC1:
    rep #$20
    .a16
    pla
    clc
    adc #$0400
    tax
    sep #$20
    .a8
    lda f:uiLoopCount
    dec a
    sta f:uiLoopCount
    bne @loc_C75C86
    plb
    pla
    sta a:$A216
    rts

sub_C75CDC:
    phx
    rep #$20
    .a16
    lda #$02B8
    sta a:$A171
    stz a:$A173
@loc_C75CE8:
    lda f:$306003,x
    and #$00FF
    clc
    adc a:$A173
    sta a:$A173
    inx
    dec a:$A171
    bne @loc_C75CE8
    sep #$20
    .a8
    plx
    rts

sub_C75D00:
    lda a:$A162
    .a16
    and #$00FF
    xba
    asl a
    asl a
    tax
    lda a:$A216
    lsr a
    bcc @loc_C75D16
    txa
    clc
    adc #$1000
    tax
@loc_C75D16:
    rts

sub_C75D17:
    phx
    .i16
    ldx #$0000
    .a8
    lda #$0D
@loc_C75D1D:
    stz a:$A22F,x
    inx
    dec a
    bne @loc_C75D1D
    phb
    lda #$00
    pha
    plb
    cpy #$0000
    beq @loc_C75D5F
    ldx #$000B
    lda #$05
@loc_C75D33:
    xba
    sty a:WRDIVL
    lda #$0A
    sta a:WRDIVB
    dex
    lda #$B5
    cpy #$0000
    beq @loc_C75D65
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    clc
    adc a:RDMPYL
    sta f:textNameCopy,x
    ldy a:RDDIVL
    xba
    dec a
    bne @loc_C75D33
    bra @loc_C75D65
@loc_C75D5F:
    lda #$B5
    sta f:textNameCopy+10
@loc_C75D65:
    plb
    plx
    rts

sub_C75D68:
    rep #$20
    .a16
    phx
    lda a:$A162
    and #$00FF
    asl a
    tax
    lda f:data_C75F87,x
    clc
    adc a:$A199
    sta a:$A18C
    sep #$20
    .a8
    .i16
    ldx #$0380
    stx a:$A191
    ldx #$01C0
    stx a:$A199
    lda #$02
    sta a:$A171
    plx
    jsr sub_C75D9A
    rts

sub_C75D96:
    jsr sub_C75D9A
    rtl

sub_C75D9A:
    stz a:$9C00,x
    .a8
    lda #$7E
    sta f:textStreamPtr+2
    rep #$20
    .a16
    lda #$9C00
    sta f:textStreamPtr
    sep #$20
    .a8
    stz a:$A1C5
    lda #$01
    trb a:$A212
    lda #$00
    sta f:dialogueFlags
@loc_C75DBC:
    jsl Menu_RenderTextLineFar
    jsl Ui_WaitForVblankFar
    jsl Menu_UploadTilesFar
    rep #$20
    .a16
    lda a:$A18C
    clc
    adc a:$A199
    sta a:$A18C
    sep #$20
    .a8
    dec a:$A171
    bne @loc_C75DBC
    rts

sub_C75DDC:
    .i16
    ldx #$0000
@loc_C75DDF:
    .a8
    lda #$80
    and f:controllerCharMask,x
    bne @loc_C75DF0
    inx
    cpx #$0003
    bne @loc_C75DDF
    ldx #$0000
@loc_C75DF0:
    txa
    sta a:$A220
    sta f:menuController
    rts

sub_C75DF9:
    rep #$20
    .a16
    lda #$4300
    sta f:VMADDL
    sep #$20
    .a8
    .i16
    ldx #$0000
    stx a:$A194
    ldx #$0100
    stx a:$A191
    lda #$D5
    jsl Menu_DmaVramFar
    ldx #$8000
    stx a:$A194
    lda #$D5
    jsl Menu_DmaVramFar
    ldx #$0000
    stx a:$A194
    lda #$D6
    jsl Menu_DmaVramFar
    lda a:$A202
    cmp #$07
    bne @loc_C75E5F
    ldx #$0200
    stx a:$A191
    ldx #$FE00
    stx a:$A194
    lda #$CC
    jsl Menu_DmaVramFar
    lda #$C0
    sta f:CGADD
    ldy #$0080
    ldx #$0000
@loc_C75E53:
    lda f:data_CCFD80,x
    sta f:CGDATA
    inx
    dey
    bne @loc_C75E53
@loc_C75E5F:
    lda #$03
    sta a:$A175
    lda #$90
    sta f:CGADD
    ldx #$0F00
    phb
    lda #$C8
    pha
    plb
@loc_C75E72:
    ldy #$001E
    sta f:CGDATA
    sta f:CGDATA
@loc_C75E7D:
    lda a:$1000,x
    sta f:CGDATA
    inx
    dey
    bne @loc_C75E7D
    lda f:uiLoopCount
    dec a
    sta f:uiLoopCount
    bne @loc_C75E72
    plb
    rts

sub_C75E95:
    lda a:$A216
    .a8
    and #$03
    eor #$03
    beq @loc_C75EC7
    rep #$20
    .a16
    jsr sub_C75D00
    sep #$20
    .a8
    lda f:$306283,x
    phx
    dec a
    bne @loc_C75EB0
    jsr sub_C75ED8
@loc_C75EB0:
    plx
    lda f:$306289,x
    phx
    dec a
    bne @loc_C75EBC
    jsr sub_C75EDC
@loc_C75EBC:
    plx
    lda f:$30628F,x
    dec a
    bne @loc_C75EC7
    jsr sub_C75EEB
@loc_C75EC7:
    rts

sub_C75EC8:
    .a8
    lda #$00
    bra loc_C75EDE

sub_C75ECC:
    .a8
    lda #$01
    bra loc_C75EDE

sub_C75ED0:
    .a8
    lda #$08
    bra loc_C75EDE

sub_C75ED4:
    .a8
    lda #$09
    bra loc_C75EDE

sub_C75ED8:
    .a8
    lda #$04
    bra loc_C75EDE

sub_C75EDC:
    .a8
    lda #$05

loc_C75EDE:
    jsr sub_C75F20
    bra sub_C75F13

sub_C75EE3:
    .a8
    lda #$0A
    bra loc_C75EED

sub_C75EE7:
    .a8
    lda #$02
    bra loc_C75EED

sub_C75EEB:
    .a8
    lda #$06

loc_C75EED:
    jsr sub_C75F20
    lda a:$A159
    pha
    .i16
    ldx #$5FC7
    jsr sub_C75F13
    pla
    sta a:$A159
    inc a:$A15A
    jsr sub_C75F13
    .a8
    lda #$F8
    sta a:$9C69
    sta a:$9C6D
    sta a:$9C89
    sta a:$9C8D
    rts

sub_C75F13:
    jsr sub_C76D17
    inc a:$A159
    dec a:$A15A
    jsr sub_C76D17
    rts

sub_C75F20:
    rep #$20
    .a16
    and #$00FF
    pha
    asl a
    tax
    lda f:data_C75FE7,x
    sta a:$A159
    pla
    and #$0003
    asl a
    pha
    asl a
    asl a
    asl a
    clc
    adc #$5FA7
    tax
    pla
    inc a
    asl a
    asl a
    asl a
    asl a
    tay
    sep #$20
    .a8
    jsr sub_C76CEB
    rts

sub_C75F4A:
    jsr sub_C751C2
    lda f:$307FFF
    .a8
    cmp #$04
    bcc @loc_C75F5B
    lda #$00
    sta f:$307FFF
@loc_C75F5B:
    lda #$02
    xba
    lda a:$A211
    bne @loc_C75F7A
    .i16
    ldx #$0100
    lda #$00
@loc_C75F68:
    sta a:$CEFF,x
    dex
    bne @loc_C75F68
    php
    jsl sub_C00030
    plp
    ldy #$0000
    lda #$03
    xba
@loc_C75F7A:
    xba
    sta a:$A210
    stz a:$A211
    lda #$01
    tsb a:$A20A
    rtl

data_C75F87:
    .byte $80, $63, $C0, $68, $00, $6E, $40, $73

data_C75F8F:
    .addr .loword(sub_C75A3B)
    .addr .loword(sub_C75473)
    .addr .loword(sub_C75A87)
    .addr .loword(sub_C75464)

data_C75F97:
    .incbin "rom/C75F97.bin", $0, $8

data_C75F9F:
    .incbin "rom/C75F97.bin", $8, $48

data_C75FE7:
    .incbin "rom/C75F97.bin", $50, $16
