; ui/ui_c75ffd.s
; C7:5FFD-C7:7129
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export sub_C75FFD, sub_C76170, sub_C76256, sub_C7626A, sub_C76292, sub_C762A5, sub_C762FD
.export sub_C76304, sub_C7633C, sub_C76401, sub_C76BB7, sub_C76BC7, sub_C76BE3, sub_C76C45
.export sub_C76CA7, sub_C76CEB, sub_C76D17, sub_C76D57, sub_C76D5C, sub_C76DAB, sub_C76DFC
.export sub_C76E17, sub_C76E8B, sub_C76E8F, sub_C76ED6, sub_C76F29, sub_C76F69, sub_C76FA7
.export sub_C76FB7

sub_C75FFD:
    .a8
    lda #$02
    sta a:$A20F
    jsl sub_C76FC2
    jsl sub_C76170
    jsl Menu_DrawScreenFar
    jsr sub_C760C7
    jsl Menu_UploadWindowPreviewFar
    jsl Menu_HideAllSpritesFar
    jsr sub_C76081
    jsr sub_C76057
    jsl Menu_UploadOamFar
    jsl Menu_ClearTimersFar
    jsr sub_C7602B
    rtl

sub_C7602B:
    lda a:$A24E
    sta a:$A222
    jsr sub_C76045
    .i16
    ldx #$0000
    ldy #$0008
@loc_C7603A:
    lda a:$A24F,x
    sta a:$A223,x
    inx
    dey
    bne @loc_C7603A
    rts

sub_C76045:
    .i16
    ldx #$0000
    .a8
    lda #$10
@loc_C7604A:
    xba
    lda a:$A23E,x
    sta a:$A136,x
    inx
    xba
    dec a
    bne @loc_C7604A
    rts

sub_C76057:
    .a8
    lda #$20
    sta a:$A159
    .i16
    ldx #$0001
    lda #$03
@loc_C76061:
    xba
    lda a:$A159
    sta a:$9C00,x
    inx
    clc
    adc #$10
    sta a:$A159
    lda #$20
    sta a:$9C00,x
    inx
    lda #$20
    sta a:$9C00,x
    inx
    inx
    xba
    dec a
    bne @loc_C76061
    rts

sub_C76081:
    rep #$20
    .a16
    lda a:$A24E
    and #$00FF
    asl a
    tax
    lda a:$A23E,x
    sep #$10
    .i8
    ldx #$00
    pha
    jsr sub_C760BA
    tay
    sty a:$9C00
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    pha
    jsr sub_C760BA
    tay
    sty a:$9C04
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    jsr sub_C760BA
    tay
    sty a:$9C08
    sep #$20
    .a8
    rep #$10
    .i16
    rts

sub_C760BA:
    .a16
    and #$001F
    sta a:$A1D1,x
    inx
    asl a
    clc
    adc #$00A7
    rts

sub_C760C7:
    jsr sub_C76125
    jsl Menu_WidenTilesFar
    jsr sub_C760D7
    .a8
    lda #$80
    tsb a:$A212
    rts

sub_C760D7:
    .a8
    lda #$00
    xba
    lda a:$A24E
    tax
    phx
    lda f:data_C77159,x
    .i16
    ldy #$0000
    jsr sub_C76106
    iny
    iny
    plx
    lda f:data_C77161,x
    phx
    jsr sub_C76106
    plx
    rep #$20
    .a16
    txa
    asl a
    tax
    lda a:$A23E,x
    sta a:$A1B0
    sta a:$A22D
    sep #$20
    .a8
    rts

sub_C76106:
    rep #$20
    .a16
    asl a
    sta a:$A173
    asl a
    clc
    adc a:$A173
    tax
    sep #$20
    .a8
    lda #$06
@loc_C76116:
    xba
    lda f:data_D2DB80,x
    sta a:$A1A6,y
    iny
    inx
    xba
    dec a
    bne @loc_C76116
    rts

sub_C76125:
    lda a:$A24E
    rep #$20
    .a16
    and #$00FF
    pha
    tax
    lda a:$A24F,x
    and #$00FF
    xba
    lsr a
    tax
    .i16
    ldy #$0000
    sep #$20
    .a8
    lda #$10
@loc_C7613F:
    xba
    lda f:data_D2D480,x
    sta a:$9000,y
    inx
    iny
    xba
    dec a
    bne @loc_C7613F
    rep #$20
    .a16
    pla
    xba
    lsr a
    tax
    sep #$20
    .a8
    lda #$08
    sta a:$A176
@loc_C7615A:
    lda #$10
@loc_C7615C:
    xba
    lda f:data_D2D080,x
    sta a:$9000,y
    inx
    iny
    xba
    dec a
    bne @loc_C7615C
    dec a:$A176
    bne @loc_C7615A
    rts

sub_C76170:
    .i16
    ldy #$0182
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
    lda #$07
    sta a:$A171
@loc_C7618F:
    lda f:data_C77169,x
    sec
    sbc #$10
    asl a
    clc
    adc #$40
    sta a:$9000,y
    sta a:$90C0,y
    lda f:data_C7716A,x
    and #$E0
    ora #$38
    sta a:$9001,y
    eor #$80
    sta a:$90C1,y
    inx
    inx
    iny
    iny
    dec a:$A171
    bne @loc_C7618F
    lda #$08
    sta a:$A171
@loc_C761BE:
    lda f:data_C77169,x
    sec
    sbc #$10
    asl a
    clc
    adc #$40
    sta a:$9000,y
    sta a:$90C0,y
    lda f:data_C7716A,x
    and #$E0
    ora #$38
    eor #$40
    pha
    sta a:$9001,y
    pla
    eor #$80
    sta a:$90C1,y
    dex
    dex
    iny
    iny
    dec a:$A171
    bne @loc_C761BE
    lda #$00
    xba
    lda a:$A24E
    asl a
    asl a
    asl a
    tax
    ldy #$01C2
    lda f:data_C77259,x
    sec
    sbc #$10
    asl a
    clc
    adc #$40
    sta a:$9000,y
    sta a:$901C,y
    sta a:$9040,y
    sta a:$905C,y
    lda f:data_C7725A,x
    and #$E0
    ora #$38
    sta a:$9001,y
    eor #$40
    sta a:$901D,y
    eor #$80
    sta a:$905D,y
    eor #$40
    sta a:$9041,y
    rep #$20
    .a16
    ldx #$01C4
    lda #$0002
    sta a:$A175
@loc_C76235:
    lda #$000D
    sta a:$A171
@loc_C7623B:
    lda #$3C3E
    sta a:$9000,x
    inx
    inx
    dec a:$A171
    bne @loc_C7623B
    txa
    clc
    adc #$0026
    tax
    dec a:$A175
    bne @loc_C76235
    sep #$20
    .a8
    rtl

sub_C76256:
    jsl sub_C76170
    jsr sub_C760C7
    jsr sub_C76081
    .a8
    lda #$06
    tsb a:$A20A
    jsl Ui_PlayCursorSoundFar
    rtl

sub_C7626A:
    lda a:$A222
    sta a:$A24E
    .i16
    ldx #$0000
    .a8
    lda #$10
@loc_C76275:
    xba
    lda a:$A136,x
    sta a:$A23E,x
    inx
    xba
    dec a
    bne @loc_C76275
    ldx #$0000
    ldy #$0008
@loc_C76287:
    lda a:$A223,x
    sta a:$A24F,x
    inx
    dey
    bne @loc_C76287
    rtl

sub_C76292:
    lda a:$A1D1,y
    inc a
    .a8
    cmp #$20
    beq @loc_C762A4
    sta a:$A1D1,y
    jsr sub_C762B8
    jsl Ui_PlayCursorSoundFar
@loc_C762A4:
    rtl

sub_C762A5:
    lda a:$A1D1,y
    dec a
    .a8
    cmp #$FF
    beq @loc_C762B7
    sta a:$A1D1,y
    jsr sub_C762B8
    jsl Ui_PlayCursorSoundFar
@loc_C762B7:
    rtl

sub_C762B8:
    .a8
    lda #$00
    xba
    lda a:$A24E
    asl a
    tax
    .i16
    ldy #$0000
    rep #$20
    .a16
    stz a:$A23E,x
    lda #$0003
    sta a:$A173
@loc_C762CE:
    lda #$0005
    sta a:$A1CE
    lda a:$A1D1,y
    and #$001F
@loc_C762DA:
    lsr a
    ror a:$A23E,x
    dec a:$A1CE
    bne @loc_C762DA
    iny
    dec a:$A173
    bne @loc_C762CE
    lsr a:$A23E,x
    lda a:$A23E,x
    sta a:$A22D
    sep #$20
    .a8
    jsr sub_C76081
    lda #$04
    tsb a:$A20A
    rts

sub_C762FD:
    .a8
    lda #$06
    sta a:$A20F
    bra loc_C76309

sub_C76304:
    .a8
    lda #$05
    sta a:$A20F

loc_C76309:
    jsl Menu_DrawScreenFar
    jsl Menu_DrawCharacterName
    jsl Menu_HideAllSpritesFar
    jsl sub_C7595C
    lda a:$A20F
    .a8
    cmp #$05
    beq @loc_C76328
    jsr sub_C77001
    jsr sub_C76549
    bra @loc_C7632E
@loc_C76328:
    jsr sub_C77019
    jsr sub_C765B4
@loc_C7632E:
    jsl Menu_RedrawLayoutFar
    jsl Menu_ClearTimersFar
    lda #$08
    trb a:$A212
    rtl

sub_C7633C:
    .a8
    lda #$08
    sta a:$A20F
    jsr sub_C76B55
    jsl Menu_DrawScreenFar
    jsr sub_C75DF9
    jsr sub_C76ADF
    jsr sub_C766E1
    jsr sub_C76890
    jsl Menu_HideAllSpritesFar
    jsr sub_C76AD2
    jsr sub_C76367
    jsl Menu_UploadOamFar
    jsl Menu_ClearTimersFar
    rtl

sub_C76367:
    rep #$20
    .a16
    jsr sub_C76AA4
    bne @loc_C763AA
    sep #$20
    .a8
    .i16
    ldy #$0000
    lda #$90
    sta a:$A15A
    lda #$10
    sta a:$A159
    ldx #$0100
@loc_C76380:
    lda a:$CF90,y
    beq @loc_C7639B
    dec a
    bne @loc_C76390
    stz a:$A17E
    jsr sub_C763AD
    bra @loc_C7639B
@loc_C76390:
    dec a
    bne @loc_C7639B
    lda #$08
    sta a:$A17E
    jsr sub_C763AD
@loc_C7639B:
    lda #$0C
    clc
    adc a:$A159
    sta a:$A159
    iny
    cpy #$0008
    bne @loc_C76380
@loc_C763AA:
    sep #$20
    rts

sub_C763AD:
    tya
    .a8
    and #$0E
    sta a:$A17F
    tya
    and #$01
    beq @loc_C763BA
    lda #$04
@loc_C763BA:
    clc
    adc a:$A17E
    sta a:$A17E
    jsr sub_C763C5
    rts

sub_C763C5:
    rep #$20
    .a16
    lda a:$A17E
    clc
    adc #$1848
    sta a:$9C02,x
    inc a
    sta a:$9C06,x
    inc a
    sta a:$9C0A,x
    inc a
    sta a:$9C0E,x
    lda a:$A159
    sta a:$9C00,x
    clc
    adc #$0008
    sta a:$9C04,x
    clc
    adc #$0800
    sta a:$9C0C,x
    sec
    sbc #$0008
    sta a:$9C08,x
    txa
    sec
    sbc #$0010
    tax
    sep #$20
    .a8
    rts

sub_C76401:
    lda a:$A202
    .a8
    cmp #$08
    bne @loc_C7640D
    jsr sub_C7649E
    bra @loc_C76410
@loc_C7640D:
    jsr sub_C76411
@loc_C76410:
    rtl

sub_C76411:
    jsr sub_C76BCF
    .a8
    lda #$00
    xba
    lda a:$A211
    tax
    lda a:$CC54,x
    cmp #$FF
    beq @loc_C7649A
    .i16
    ldx #$0000
    jsr sub_C75389
    ldy #$7BA5
    jsr sub_C76ABE
    lda #$04
    jsr sub_C759E0
    phx
    rep #$20
    .a16
    lda a:$A211
    and #$00FF
    asl a
    tax
    lda f:data_C77BB7,x
    tay
    sep #$20
    .a8
    plx
    jsr sub_C76ABE
    jsr sub_C7538D
    lda #$04
    jsr sub_C759E0
    ldy #$7BAA
    jsr sub_C76ABE
    jsr sub_C75386
    lda #$00
    xba
    lda a:$A211
    tay
    lda a:$CFB0,y
    phy
    inc a
    tay
    jsr sub_C75AFC
    ldy #$7BB5
    jsr sub_C76ABE
    ply
    lda #$00
    xba
    lda a:$CFB8,y
    inc a
    tay
    jsr sub_C75AFC
    jsr sub_C7538D
    rep #$20
    .a16
    phx
    lda a:$A211
    and #$00FF
    tay
    jsl sub_C06426
    asl a
    tax
    lda f:data_CA0A9E,x
    tay
    plx
    sep #$20
    .a8
    jsr sub_C76AB7
@loc_C7649A:
    jsr sub_C76512
    rts

sub_C7649E:
    jsr sub_C76BCF
    lda a:$A211
    sta a:$A175
    jsr sub_C76661
    .a8
    and #$3F
    beq @loc_C7650E
    pha
    rep #$20
    .a16
    lda a:$A211
    and #$00FF
    asl a
    sta a:$A173
    asl a
    clc
    adc a:$A173
    sep #$20
    .a8
    .i16
    ldy #$0006
    ldx #$0000
    sta a:$A1D0
    pla
@loc_C764CC:
    lsr a
    bcc @loc_C76508
    pha
    lda #$56
    sta a:$9C00,x
    inx
    lda a:$A1D0
    cmp #$2A
    bcc @loc_C764E0
    sec
    sbc #$06
@loc_C764E0:
    sta a:$9C00,x
    pha
    inx
    lda #$08
    jsr sub_C759E0
    lda #$C5
    sta a:$9C00,x
    inx
    lda #$00
    xba
    pla
    rep #$20
    .a16
    asl a
    phx
    tax
    lda f:data_CA0B2E,x
    tay
    sep #$20
    .a8
    plx
    jsr sub_C76AB7
    jsr sub_C7538D
    pla
@loc_C76508:
    inc a:$A1D0
    dey
    bne @loc_C764CC
@loc_C7650E:
    jsr sub_C76512
    rts

sub_C76512:
    phx
    .i16
    ldx #$6500
    stx a:$A18C
    ldx #$03C0
    stx a:$A191
    ldx #$01E0
    stx a:$A199
    .a8
    lda #$06
    sta a:$A171
    plx
    jsr sub_C75D9A
    jsl Menu_RedrawLayoutFar
    lda a:$A202
    pha
    lda #$06
    sta a:$A202
    jsl sub_C757DC
    pla
    sta a:$A202
    lda #$40
    tsb a:$A20A
    rts

sub_C76549:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$00
    sta a:$A175
@loc_C76554:
    stx a:$A178
    jsr sub_C75386
    jsr sub_C75386
    jsr sub_C76661
    and #$3F
    beq @loc_C76582
    phy
    jsr sub_C76670
    lda #$C5
    sta a:$9C00,x
    inx
    jsr sub_C7664E
    ply
    lda a:$A175
    clc
    adc #$2A
    sta a:$9C01,x
    lda #$56
    sta a:$9C00,x
    inx
    inx
@loc_C76582:
    jsr sub_C7538D
    stx a:$A178
    ldx a:$A178
    iny
    lda a:$A175
    inc a
    sta a:$A175
    cmp #$08
    bne @loc_C76554
    phx
    ldx #$7040
    stx a:$A18C
    ldx #$0380
    stx a:$A191
    ldx #$01C0
    stx a:$A199
    lda #$08
    sta a:$A171
    plx
    jsr sub_C75D9A
    rts

sub_C765B4:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$00
    sta a:$A175
@loc_C765BF:
    stx a:$A178
    jsr sub_C75386
    jsr sub_C75386
    lda a:$CC54,y
    inc a
    beq @loc_C765EA
    phy
    jsr sub_C76679
    lda #$C5
    sta a:$9C00,x
    inx
    jsr sub_C76619
    ply
    jsl sub_C06426
    sta a:$9C01,x
    lda #$55
    sta a:$9C00,x
    inx
    inx
@loc_C765EA:
    jsr sub_C7538D
    stx a:$A178
    iny
    lda a:$A175
    inc a
    sta a:$A175
    cmp #$08
    bne @loc_C765BF
    phx
    ldx #$7040
    stx a:$A18C
    ldx #$0380
    stx a:$A191
    ldx #$01C0
    stx a:$A199
    plx
    lda #$08
    sta a:$A171
    jsr sub_C75D9A
    rts

sub_C76619:
    phx
    .i16
    ldx #$0050
    stx a:$A171
    jsr sub_C766BF
    lda a:$E180,x
    pha
    rep #$20
    .a16
    lda f:menuCharacter
    and #$00FF
    xba
    asl a
    tax
    lda a:$A175
    and #$00FF
    tay
    sep #$20
    .a8
    pla
    jsl sub_C00063
    rep #$20
    .a16
    and #$00FF
    tay
    sep #$20
    .a8
    plx
    jsr sub_C75AFC
    rts

sub_C7664E:
    phx
    .i16
    ldx #$0058
    stx a:$A171
    jsr sub_C766BF
    lda a:$E180,x
    tay
    plx
    jsr sub_C75AFC
    rts

sub_C76661:
    phx
    .i16
    ldx #$0048
    stx a:$A171
    jsr sub_C766BF
    lda a:$E180,x
    plx
    rts

sub_C76670:
    phx
    .i16
    ldx #$0044
    stx a:$A171
    bra loc_C76680

sub_C76679:
    phx
    .i16
    ldx #$0040
    stx a:$A171

loc_C76680:
    lda f:menuCharacter
    rep #$20
    .a16
    xba
    and #$FF00
    asl a
    sta a:$A173
    lda a:$A175
    and #$00FF
    lsr a
    php
    clc
    adc a:$A173
    adc a:$A171
    tax
    plp
    sep #$20
    .a8
    bcc @loc_C766AA
    lda a:$E180,x
    and #$0F
    bra @loc_C766B3
@loc_C766AA:
    lda a:$E180,x
    and #$F0
    lsr a
    lsr a
    lsr a
    lsr a
@loc_C766B3:
    sta a:$A15A
    clc
    adc #$B5
    plx
    sta a:$9C00,x
    inx
    rts

sub_C766BF:
    rep #$20
    .a16
    lda f:menuCharacter
    and #$00FF
    xba
    asl a
    sta a:$A173
    lda a:$A175
    and #$00FF
    clc
    adc a:$A173
    adc a:$A171
    tax
    lda #$0000
    sep #$20
    .a8
    rts

sub_C766E1:
    .i16
    ldx #$5898
    stx a:$A1C7
    ldx #$0000
    jsr sub_C76A95
    rep #$20
    .a16
    tya
    clc
    adc #$0008
    tay
    sep #$20
    .a8
    lda #$05
    sta a:$A177
@loc_C766FC:
    jsr sub_C767BF
    dec a:$A177
    bne @loc_C766FC
    rep #$20
    .a16
    tya
    clc
    adc #$000A
    tay
    sep #$20
    .a8
    jsr sub_C767BF
    jsr sub_C767BF
    tya
    clc
    adc #$0B
    tay
    sep #$20
    jsr sub_C767BF
    jsr sub_C767CC
    iny
    jsr sub_C767CC
    jsr sub_C767A6
    ldx #$0000
    ldy #$0000
    lda #$03
    sta a:$A178
    stz a:$A175
@loc_C76736:
    lda #$05
    sta a:$A177
@loc_C7673B:
    lda a:$A1E1,y
    xba
    lda a:$A1E0,y
    iny
    iny
    phy
    tay
    phy
    phx
    jsr sub_C767D8
    plx
    ply
    jsr sub_C75D17
    jsr sub_C75389
    jsr sub_C75A1E
    rep #$20
    .a16
    lda a:$A175
    and #$00FF
    cmp #$0002
    bne @loc_C7676B
    lda #$A8A9
    sta a:$9BFC,x
    bra @loc_C76776
@loc_C7676B:
    cmp #$0003
    bne @loc_C76776
    lda #$9F9D
    sta a:$9BFC,x
@loc_C76776:
    sep #$20
    .a8
    ply
    inc a:$A175
    dec a:$A177
    bne @loc_C7673B
    jsr sub_C7538D
    dec a:$A178
    bne @loc_C76736
    phx
    ldx #$68C0
    stx a:$A18C
    ldx #$0280
    stx a:$A191
    ldx #$0140
    stx a:$A199
    plx
    lda #$03
    sta a:$A171
    jsr sub_C75D9A
    rts

sub_C767A6:
    ldx a:$A1EA
    ldy a:$A1EC
    stx a:$A1EC
    sty a:$A1EA
    ldx a:$A1EE
    ldy a:$A1F0
    stx a:$A1F0
    sty a:$A1EE
    rts

sub_C767BF:
    lda a:$E180,y
    sta a:$A1E0,x
    inx
    stz a:$A1E0,x
    inx
    iny
    rts

sub_C767CC:
    jsr sub_C767CF

sub_C767CF:
    lda a:$E180,y
    sta a:$A1E0,x
    inx
    iny
    rts

sub_C767D8:
    lda a:$A175
    .a8
    cmp #$0A
    bcs @loc_C767E5
    jsr sub_C7684D
    jsr sub_C767E6
@loc_C767E5:
    rts

sub_C767E6:
    phb
    .a8
    lda #$00
    pha
    plb
    lda #$10
    jsr sub_C76BA5
    rep #$20
    .a16
    lda f:$7EA1C7
    pha
    sta a:VMADDL
    lda a:menuCharacter
    and #$00FF
    clc
    adc #$0003
    xba
    asl a
    asl a
    clc
    adc #$204E
    tax
    lda a:RDMPYL
    jsr sub_C7681F
    pla
    clc
    adc #$0040
    sta f:$7EA1C7
    sep #$20
    .a8
    plb
    rts

sub_C7681F:
    pha
    .i16
    cpy #$0000
    beq @loc_C7682B
@loc_C76825:
    stx a:VMDATAL
    dey
    bne @loc_C76825
@loc_C7682B:
    pla
    beq @loc_C7684C
    asl a
    sta f:uiScratch
    lda a:menuCharacter
    .a16
    and #$00FF
    clc
    adc #$0003
    xba
    asl a
    asl a
    clc
    adc f:uiScratch
    clc
    adc #$2030
    sta a:VMDATAL
@loc_C7684C:
    rts

sub_C7684D:
    phb
    .a8
    lda #$00
    pha
    plb
    lda f:uiLoopCount
    cmp #$05
    beq @loc_C76872
    cmp #$07
    beq @loc_C76862
    cmp #$09
    bne @loc_C7688E
@loc_C76862:
    lda #$00
    pha
    plb
    dey
    rep #$20
    .a16
    tya
    lsr a
    lsr a
    lsr a
    tay
    sep #$20
    .a8
    bra @loc_C7688E
@loc_C76872:
    lda #$00
    pha
    plb
    tya
    sta a:M7A
    xba
    sta a:M7A
    lda #$0A
    sta a:M7B
    ldy a:MPYL
    lda #$10
    sta a:M7B
    jsr sub_C76BA5
@loc_C7688E:
    plb
    rts

sub_C76890:
    .i16
    ldx #$0000
    jsr sub_C76A4F
    jsr sub_C76A2F
    jsr sub_C769C2
    jsr sub_C769F8
    jsr sub_C76933
    jsr sub_C7695B
    rep #$20
    .a16
    jsr sub_C76AA4
    sep #$20
    .a8
    bne @loc_C768B9
    jsr sub_C76978
    jsr sub_C7538D
    jsr sub_C76997
    bra @loc_C768BC
@loc_C768B9:
    jsr sub_C768E7
@loc_C768BC:
    phx
    ldx #$6C20
    stx a:$A18C
    ldx #$0380
    stx a:$A191
    ldx #$01C0
    stx a:$A199
    plx
    lda #$09
    sta a:$A171
    rep #$20
    .a16
    jsr sub_C76AA4
    sep #$20
    .a8
    beq @loc_C768E3
    lda #$0A
    sta a:$A171
@loc_C768E3:
    jsr sub_C75D9A
    rts

sub_C768E7:
    rep #$20
    .a16
    sta a:$A167
    lda #$0010
    .i16
    ldy #$0000
    sty a:$A169
@loc_C768F5:
    pha
    asl a:$A167
    bcc @loc_C76911
    phy
    phx
    tya
    asl a
    tax
    lda f:Menu_StatusTextPointers,x
    tay
    plx
    sep #$20
    .a8
    jsr sub_C76ABE
    jsr sub_C7538D
    rep #$20
    .a16
    ply
@loc_C76911:
    lda a:$A169
    cmp #$0004
    beq @loc_C7692F
    pla
    iny
    dec a
    bne @loc_C768F5
    ldy a:$A169
@loc_C76921:
    sep #$20
    .a8
    jsr sub_C7538D
    rep #$20
    .a16
    iny
    cpy #$0004
    bne @loc_C76921
    pha
@loc_C7692F:
    pla
    sep #$20
    .a8
    rts

sub_C76933:
    .i16
    ldy #$7B39
    jsr sub_C76ABE
    phx
    jsr sub_C76A95
    ldx #$0000
    .a8
    lda #$04
@loc_C76942:
    xba
    lda a:$E18D,y
    sta a:$A136,x
    inx
    iny
    xba
    dec a
    bne @loc_C76942
    jsl sub_C754DB
    plx
    jsr sub_C754B0
    jsr sub_C7538D
    rts

sub_C7695B:
    lda a:$A16E
    .a8
    cmp #$63
    beq @loc_C76974
    .i16
    ldy #$7B41
    jsr sub_C76ABE
    phx
    jsr sub_C76A7B
    jsl sub_C754DB
    plx
    jsr sub_C754B0
@loc_C76974:
    jsr sub_C7538D
    rts

sub_C76978:
    .i16
    ldy #$7B53
    jsr sub_C76ABE
    jsl Event_CountFlagsEqualOne
    jsr sub_C76986
    rts

sub_C76986:
    clc
    .a8
    adc #$B5
    sta a:$9C01,x
    lda #$80
    sta a:$9C00,x
    inx
    inx
    jsr sub_C7538D
    rts

sub_C76997:
    .i16
    ldy #$7B61
    jsr sub_C76ABE
    phx
    ldy #$0000
    .a8
    lda #$04
    ldx #$0000
@loc_C769A6:
    xba
    lda a:$CC6A,x
    sta a:$A136,y
    inx
    iny
    xba
    dec a
    bne @loc_C769A6
    jsl sub_C754DB
    plx
    jsr sub_C754B0
    ldy #$7B6A
    jsr sub_C76ABE
    rts

sub_C769C2:
    .a8
    lda #$04
    jsr sub_C759E0
    .i16
    ldy #$7B2D
    jsr sub_C76ABE
    jsr sub_C76A95
    phy
    rep #$20
    .a16
    lda a:$E182,y
    tay
    sep #$20
    .a8
    jsr sub_C75D17
    jsr sub_C75A1E
    lda #$C1
    sta a:$9C00,x
    inx
    ply
    rep #$20
    .a16
    lda a:$E184,y
    tay
    sep #$20
    .a8
    jsr sub_C75D17
    jsr sub_C75A1E
    jsr sub_C7538D
    rts

sub_C769F8:
    lda f:menuCharacter
    beq @loc_C76A2B
    .a8
    lda #$04
    jsr sub_C759E0
    .i16
    ldy #$7B33
    jsr sub_C76ABE
    jsr sub_C76A95
    phy
    lda #$00
    xba
    lda a:$E186,y
    tay
    jsr sub_C75AFC
    lda #$C1
    sta a:$9C00,x
    inx
    jsr sub_C75389
    ply
    lda #$00
    xba
    lda a:$E187,y
    tay
    jsr sub_C75AFC
@loc_C76A2B:
    jsr sub_C7538D
    rts

sub_C76A2F:
    .a8
    lda #$04
    jsr sub_C759E0
    .i16
    ldy #$7B24
    jsr sub_C76ABE
    jsr sub_C76A95
    lda #$00
    xba
    lda a:$E181,y
    inc a
    sta a:$A16E
    tay
    jsr sub_C75AFC
    jsr sub_C7538D
    rts

sub_C76A4F:
    .a8
    lda #$04
    jsr sub_C759E0
    lda #$00
    xba
    lda f:menuCharacter
    asl a
    asl a
    sta a:$A173
    asl a
    clc
    adc a:$A173
    tay
    lda #$0C
@loc_C76A68:
    xba
    lda a:$CC00,y
    beq @loc_C76A77
    sta a:$9C00,x
    inx
    iny
    xba
    dec a
    bne @loc_C76A68
@loc_C76A77:
    jsr sub_C7538D
    rts

sub_C76A7B:
    jsr sub_C76A95
    .a8
    lda #$03
    .i16
    ldx #$0000
    sec
@loc_C76A84:
    xba
    lda a:$E17D,y
    sbc a:$E18D,y
    sta a:$A136,x
    iny
    inx
    xba
    dec a
    bne @loc_C76A84
    rts

sub_C76A95:
    rep #$20
    .a16
    lda f:menuCharacter
    and #$00FF
    xba
    asl a
    tay
    sep #$20
    .a8
    rts

sub_C76AA4:
    phx
    lda f:menuCharacter
    xba
    .a16
    and #$FF00
    asl a
    tax
    lda a:$E190,x
    plx
    and #$FFFC
    rts

sub_C76AB7:
    phb
    .a8
    lda #$CA
    pha
    plb
    bra loc_C76AC3

sub_C76ABE:
    phb
    .a8
    lda #$C7
    pha
    plb

loc_C76AC3:
    lda a:$0000,y
    beq @loc_C76AD0
    sta f:$7E9C00,x
    inx
    iny
    bra loc_C76AC3
@loc_C76AD0:
    plb
    rts

sub_C76AD2:
    .a8
    lda #$00
    xba
    lda f:menuCharacter
    asl a
    tax
    jsr (.loword(data_C76BDD),x)
    rts

sub_C76ADF:
    rep #$20
    .a16
    lda #$2050
    .i16
    ldx #$00E2
    ldy #$0005
    jsr sub_C76B2B
    ldx #$00EC
    ldy #$0002
    jsr sub_C76B2B
    jsr sub_C76AA4
    beq @loc_C76B1C
    ldx #$0402
    ldy #$000E
    lda a:$9000,x
    ora #$1400
    jsr sub_C76B23
    lda #$2022
    sta a:$9500
    sta a:$9540
    lda #$6022
    sta a:$951E
    sta a:$955E
@loc_C76B1C:
    sep #$20
    .a8
    jsl Menu_UploadTilemapFar
    rts

sub_C76B23:
    sty a:$A173
    .i16
    ldy #$0004
    bra loc_C76B31

sub_C76B2B:
    sty a:$A173
    .i16
    ldy #$000A

loc_C76B31:
    sty a:$A171
@loc_C76B34:
    ldy a:$A173
    phx
@loc_C76B38:
    sta a:$9000,x
    inc a
    inc a
    sta a:$9040,x
    inx
    inx
    inc a
    inc a
    dey
    bne @loc_C76B38
    tay
    pla
    clc
    .a16
    adc #$0080
    tax
    tya
    dec a:$A171
    bne @loc_C76B34
    rts

sub_C76B55:
    .a8
    lda #$10
    sta a:$A175
    .i16
    ldx #$0000
    ldy #$0080
    sty a:$A1C7
@loc_C76B63:
    lda a:$A1C7
    jsr sub_C76B96
    lda #$00
    jsr sub_C76B96
    lda a:$A1C8
    jsr sub_C76B96
    lda #$00
    jsr sub_C76B96
    sec
    ror a:$A1C7
    ror a:$A1C8
    dec a:$A175
    bne @loc_C76B63
    ldx #$0200
    stx a:$A191
    ldx #$6180
    stx a:$A18C
    jsl Menu_UploadTilesFar
    rts

sub_C76B96:
    .i16
    ldy #$0004
@loc_C76B99:
    sta a:$9400,x
    inx
    sta a:$9400,x
    inx
    dey
    bne @loc_C76B99
    rts

sub_C76BA5:
    sty a:WRDIVL
    sta a:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    ldy a:RDDIVL
    rts

sub_C76BB7:
    rep #$20
    .a16
    and #$00FF
    xba
    asl a
    tax
    sep #$20
    .a8
    lda f:actors,x
    dec a
    rtl

sub_C76BC7:
    inc a
    .a8
    cmp #$03
    bne @loc_C76BCE
    lda #$00
@loc_C76BCE:
    rtl

sub_C76BCF:
    .i16
    ldx #$0000
    .a8
    lda #$06
@loc_C76BD4:
    xba
    jsr sub_C7538D
    xba
    dec a
    bne @loc_C76BD4
    rts

data_C76BDD:
    .addr .loword(sub_C75ED0)
    .addr .loword(sub_C75ED4)
    .addr .loword(sub_C75EE3)

sub_C76BE3:
    .a8
    lda #$04
    sta a:$A20F
    lda #$00
    xba
    lda f:menuCharacter
    sta a:$A22B
    tax
    lda a:$A257,x
    sta a:$A136
    jsl Menu_DrawScreenFar
    jsr sub_C76C58
    jsl Menu_UploadTilemapFar
    jsl Menu_HideAllSpritesFar
    jsr sub_C75DF9
    lda a:$A15A
    sta a:$A175
    lda #$00
    xba
    lda a:$A22B
    tax
    lda a:$CC7D,x
    cmp a:$A175
    bcc @loc_C76C23
    lda a:$A175
@loc_C76C23:
    sta a:$A211
    jsl sub_C76C45
    jsl sub_C7503D
    jsl sub_C75217
    jsl Menu_UploadOamFar
    jsl Menu_ClearTimersFar
    lda #$0A
    sta a:$A19F
    lda #$20
    trb a:$A212
    rtl

sub_C76C45:
    lda a:$A211
    asl a
    asl a
    asl a
    asl a
    clc
    .a8
    adc #$30
    sta a:$A15A
    lda #$E3
    sta a:$A159
    rtl

sub_C76C58:
    jsr sub_C76C92
    .i16
    ldx #$0000
    jsr sub_C76679
    rep #$20
    .a16
    lda a:$9C00
    sec
    sbc #$00B5
    inc a
    and #$00FF
    sta a:$A200
    sta a:$A175
    ldx #$01BA
    lda #$2180
@loc_C76C7A:
    sta a:$9000,x
    inc a
    inc a
    sta a:$9040,x
    pha
    txa
    clc
    adc #$0080
    tax
    pla
    inc a
    inc a
    dec a:$A175
    bne @loc_C76C7A
    rts

sub_C76C92:
    lda f:menuCharacter
    rep #$20
    .a16
    xba
    and #$FF00
    asl a
    tax
    sep #$20
    .a8
    lda a:$E1E4,x
    sta a:$A175
    rts

sub_C76CA7:
    .a8
    lda #$00
    xba
    lda a:$A22B
    tay
    lda a:$A136
    sta a:$A257,y
    tax
    phx
    lda f:data_C76D8B,x
    sta a:$A173
    lda a:$CC73,y
    and #$80
    ora a:$A173
    sta a:$CC73,y
    plx
    lda f:data_C76D9B,x
    sta a:$CC7A,y
    lda a:$A211
    sta a:$CC7D,y
    rep #$20
    .a16
    tya
    xba
    asl a
    clc
    adc #$E000
    tax
    tya
    sep #$20
    .a8
    clc
    adc #$80
    jsl sub_C10020
    rtl

sub_C76CEB:
    lda a:$A202
    .a8
    cmp #$04
    bne @loc_C76D16
    lda a:$A136
    pha
    and #$03
    asl a
    asl a
    clc
    adc #$06
    sta a:$A15A
    pla
    and #$FC
    clc
    adc #$06
    sta a:$A159
    lda a:$A22B
    cmp #$02
    bne @loc_C76D16
    dec a:$A15A
    inc a:$A159
@loc_C76D16:
    rts

sub_C76D17:
    jsr sub_C76D30
    inc a:$A15A
    jsr sub_C76D30
    dec a:$A15A
    inc a:$A159
    jsr sub_C76D30
    inc a:$A15A
    jsr sub_C76D30
    rts

sub_C76D30:
    lda a:$A15A
    asl a
    asl a
    asl a
    sta a:$9C00,y
    iny
    lda a:$A159
    asl a
    asl a
    asl a
    sta a:$9C00,y
    iny
    lda f:WorldMap_Rows_C7,x
    sta a:$9C00,y
    iny
    inx
    lda f:WorldMap_Rows_C7,x
    sta a:$9C00,y
    iny
    inx
    rts

sub_C76D57:
    .i16
    ldx #$2090
    bra loc_C76D5F

sub_C76D5C:
    .i16
    ldx #$2108

loc_C76D5F:
    rep #$20
    .a16
    lda #$001D
    sta a:$A171
    phx
    .i16
    ldx #$0042
    pla
@loc_C76D6C:
    sta a:$9000,x
    inc a
    inc a
    sta a:$9040,x
    inx
    inx
    inc a
    inc a
    dec a:$A171
    bne @loc_C76D6C
    stz a:$9000,x
    stz a:$9040,x
    sep #$20
    .a8
    lda #$02
    tsb a:$A20A
    rtl

data_C76D8B:
    .incbin "rom/C76D8B.bin", $0, $10

data_C76D9B:
    .incbin "rom/C76D8B.bin", $10, $10

sub_C76DAB:
    .a8
    lda #$07
    sta a:$A20F
    jsl sub_C76FC2
    jsl Menu_DrawScreenFar
    jsl Menu_HideAllSpritesFar
    jsl Menu_UploadOamFar
    jsl sub_C7595C
    jsl sub_C76DFC
    jsl sub_C76F29
    ldx a:$A220
    lda a:$A22F,x
    and #$03
    beq @loc_C76DDA
    jsl sub_C76F74
@loc_C76DDA:
    jsl Menu_UploadTilemapFar
    stz a:$A211
    stz a:$A180
    jsl Menu_ClearTimersFar
    .i16
    ldx #$0006
@loc_C76DEB:
    stz a:$A202,x
    dex
    bne @loc_C76DEB
    lda #$04
    sta a:$A1D8
    lda #$80
    trb a:$A212
    rtl

sub_C76DFC:
    .a8
    lda #$03
    .i16
    ldx #$0004
@loc_C76E01:
    sta a:$9BFF,x
    dec a
    dex
    bne @loc_C76E01
    ldx a:$A220
    lda a:$A22F,x
    lsr a
    lsr a
    jsr sub_C76F39
    jsr sub_C76E36
    rtl

sub_C76E17:
    stz a:$A198
    phb
    .a8
    lda #$C7
    pha
    plb
    .i16
    ldy #$75D2
    jsl sub_C02AF6
    plb
    ldx a:$A220
    lda a:$A22F,x
    and #$03
    beq @loc_C76E35
    jsl sub_C76F74
@loc_C76E35:
    rtl

sub_C76E36:
    rep #$20
    .a16
    lda #$0000
    sta a:$A171
@loc_C76E3E:
    lda a:$A171
    asl a
    asl a
    tax
    lda a:$A1E0,x
    clc
    adc #$0042
    pha
    lda a:$A171
    tax
    lda a:$9C00,x
    and #$00FF
    asl a
    tax
    lda f:data_C76FE1,x
    .i16
    ldy #$0007
    plx
    pha
    lda a:$9000,x
    and #$1C00
    sta a:$A173
    pla
    ora a:$A173
@loc_C76E6E:
    sta a:$9000,x
    inc a
    inc a
    sta a:$9040,x
    inc a
    inc a
    inx
    inx
    dey
    bne @loc_C76E6E
    inc a:$A171
    lda #$0004
    cmp a:$A171
    bne @loc_C76E3E
    sep #$20
    .a8
    rts

sub_C76E8B:
    .a8
    lda #$01
    bra loc_C76E91

sub_C76E8F:
    .a8
    lda #$FF

loc_C76E91:
    sta a:$A175
    .i16
    ldx #$0004
@loc_C76E97:
    lda a:$9C07,x
    sta a:$9C03,x
    dex
    bne @loc_C76E97
    .a8
    lda #$00
    xba
    lda a:$A211
    tax
    lda a:$9C00,x
    clc
    adc a:$A175
    and #$03
    sta a:$9C00,x
    pha
    txy
    ldx #$FFFF
@loc_C76EB8:
    inx
    cmp a:$9C04,x
    bne @loc_C76EB8
    lda a:$9C04,y
    sta a:$9C04,x
    pla
    sta a:$9C04,y
    jsr sub_C76E36
    lda #$02
    tsb a:$A20A
    lda #$80
    tsb a:$A212
    rtl

sub_C76ED6:
    .i16
    ldx #$0000
    stx a:$A1A2
    .a8
    lda #$18
    sta a:$A198
@loc_C76EE1:
    lda a:$A198
    beq @loc_C76F14
    ldx a:$A1A2
    lda f:data_C76FE9,x
    sta a:$A1CB
    inx
    stx a:$A1A2
    ldx a:$A220
    lda a:$A22F,x
    and #$03
    ora a:$A1CB
    sta a:$A22F,x
    jsl sub_C76DFC
    jsr sub_C76F15
    php
    dec a:$A198
    plp
    bne @loc_C76EE1
    jsl sub_C76F29
@loc_C76F14:
    rtl

sub_C76F15:
    .a8
    lda #$04
    .i16
    ldx #$0000
@loc_C76F1A:
    xba
    lda a:$9C00,x
    cmp a:$9C04,x
    bne @loc_C76F28
    inx
    xba
    dec a
    bne @loc_C76F1A
@loc_C76F28:
    rts

sub_C76F29:
    .i16
    ldx #$0004
@loc_C76F2C:
    lda a:$9BFF,x
    sta a:$9C03,x
    sta a:$9C07,x
    dex
    bne @loc_C76F2C
    rtl

sub_C76F39:
    xba
    .i16
    ldy #$0000
    .a8
    lda #$00
    xba
@loc_C76F40:
    lsr a
    bcc @loc_C76F62
    pha
    phy
    tya
    asl a
    tax
    lda f:data_C76FD5,x
    tay
    lda f:data_C76FD6,x
    tax
    lda a:$9C00,x
    pha
    lda a:$9C00,y
    sta a:$9C00,x
    pla
    sta a:$9C00,y
    ply
    pla
@loc_C76F62:
    iny
    cpy #$0007
    bne @loc_C76F40
    rts

sub_C76F69:
    ldx a:$A220
    .a8
    lda #$03
    eor a:$A22F,x
    sta a:$A22F,x

sub_C76F74:
    .i16
    ldx #$006C
    ldy #$00B0
    rep #$20
    .a16
    lda #$0003
    sta a:$A171
@loc_C76F82:
    lda a:$9000,x
    pha
    lda a:$9000,y
    eor #$C000
    sta a:$9000,x
    pla
    eor #$C000
    sta a:$9000,y
    inx
    inx
    dey
    dey
    dec a:$A171
    bne @loc_C76F82
    sep #$20
    .a8
    lda #$02
    tsb a:$A20A
    rtl

sub_C76FA7:
    .i16
    ldx #$0003
@loc_C76FAA:
    lda a:$A22E,x
    sta z:$ED,x
    sta f:$7ECC6C,x
    dex
    bne @loc_C76FAA
    rtl

sub_C76FB7:
    .i16
    ldx #$0003
@loc_C76FBA:
    lda a:$A236,x
    sta z:$ED,x
    dex
    bne @loc_C76FBA

sub_C76FC2:
    .i16
    ldx #$0003
@loc_C76FC5:
    lda z:$ED,x
    sta a:$A22E,x
    sta a:$A236,x
    .a8
    and #$03
    sta z:$ED,x
    dex
    bne @loc_C76FC5
    rtl

data_C76FD5:
    .incbin "rom/C76FD5.bin", $0, $1

data_C76FD6:
    .incbin "rom/C76FD5.bin", $1, $B

data_C76FE1:
    .incbin "rom/C76FD5.bin", $C, $8

data_C76FE9:
    .incbin "rom/C76FD5.bin", $14, $18

sub_C77001:
    jsr sub_C77040
    .a8
    lda #$AA
    sta a:$9E00
    lda #$2A
    sta a:$9E01
    jsr sub_C77092
    jsr sub_C7702F
    jsl Menu_UploadOamFar
    rts

sub_C77019:
    jsr sub_C77040
    .a8
    lda #$AA
    sta a:$9E00
    sta a:$9E01
    jsr sub_C77067
    jsr sub_C7702F
    jsl Menu_UploadOamFar
    rts

sub_C7702F:
    .a8
    lda #$FF
    ldx a:$A178
    sta f:$000000,x
    .i16
    ldx #$4300
    jsl sub_C06409
    rts

sub_C77040:
    .a8
    lda #$04
    sta a:$A159
    lda #$01
    sta a:$A15A
    lda #$00
    sta a:$A15B
    stz a:$A185
    stz a:$A184
    rep #$20
    .a16
    lda f:data_C0640C
    sta a:$A178
    sep #$20
    .a8
    .i16
    ldx #$3030
    stx a:$A1C7
    rts

sub_C77067:
    .i16
    ldx #$0008
    ldy #$0000
@loc_C7706D:
    lda a:$CC54,y
    inc a
    beq @loc_C7708A
    jsl sub_C06426
    clc
    .a8
    adc #$08
    phx
    ldx a:$A178
    sta f:$000000,x
    inx
    stx a:$A178
    jsr sub_C770D9
    plx
@loc_C7708A:
    jsr sub_C770BA
    iny
    dex
    bne @loc_C7706D
    rts

sub_C77092:
    stz a:$A175
    .i16
    ldy #$0008
@loc_C77098:
    jsr sub_C76661
    .a8
    and #$3F
    beq @loc_C770B0
    lda a:$A175
    ldx a:$A178
    sta f:$000000,x
    inx
    stx a:$A178
    jsr sub_C770D9
@loc_C770B0:
    jsr sub_C770BA
    inc a:$A175
    dey
    bne @loc_C77098
    rts

sub_C770BA:
    .a8
    lda #$11
    sta a:$A15A
    lda a:$A185
    bit #$01
    beq @loc_C770D5
    lda #$01
    sta a:$A15A
    lda a:$A159
    inc a
    inc a
    inc a
    inc a
    sta a:$A159
@loc_C770D5:
    inc a:$A185
    rts

sub_C770D9:
    lda a:$A184
    sta f:WRDIVL
    .a8
    lda #$00
    sta f:WRDIVH
    xba
    lda #$03
    sta f:WRDIVB
    lda a:$A15B
    asl a
    asl a
    tax
    lda a:$A15A
    asl a
    asl a
    asl a
    sta a:$9C00,x
    inx
    lda a:$A159
    asl a
    asl a
    asl a
    sta a:$9C00,x
    inx
    rep #$20
    .a16
    lda f:RDDIVL
    xba
    asl a
    adc #$0800
    ora a:$A1C7
    sta a:$9C00,x
    inc a:$A1C7
    inc a:$A1C7
    inx
    inx
    sep #$20
    .a8
    inc a:$A184
    inc a:$A15B
    rts
