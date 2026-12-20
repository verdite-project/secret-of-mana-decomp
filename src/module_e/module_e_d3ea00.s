; module_e/module_e_d3ea00.s
; D3:EA00-D3:FFE0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D3"

.export sub_D3EA00, sub_D3EBFF, sub_D3ED09, sub_D3EE14, sub_D3EE5C, sub_D3F159, sub_D3F228
.export sub_D3F306, sub_D3F4AF, sub_D3F4F1, sub_D3F79F, sub_D3F831, sub_D3F97F, sub_D3FD0D
.export sub_D3FD3F, sub_D3FE39, sub_D3FFB9

sub_D3EA00:
    jsr sub_D3EA04
    rtl

sub_D3EA04:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0007
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda a:hdmaenShadow,y
    beq @loc_D3EA28
    phy
    jsl Fx_StartTargetBurstsFar
    plx
    stz a:hdmaenShadow,x
    bra @loc_D3EA87
@loc_D3EA28:
    sty z:$02
    .i16
    ldx #$F81E
    jsl Fx_LoadEffectFar
    stx z:$06
    txa
    ldx z:$02
    sta a:$001A,x
    lda #$0001
    sta a:hdmaenShadow,x
    lda #$0000
    sta a:paletteAltSource,x
    lda #$3711
    sta a:$001C,x
    lda #$345A
    sta a:$001E,x
    sep #$20
    .a8
    lda a:$0027,x
    sta z:$01
@loc_D3EA58:
    stx z:$04
    lda a:$0000,x
    ldx z:$06
    jsr sub_D3EB83
    lda z:$01
    sta a:fieldFramePhase,x
    rep #$20
    .a16
    txa
    ldx z:$04
    sta a:$0002,x
    lda #$2805
    sta a:$0004,x
    lda #$280A
    sta a:$0006,x
    clc
    txa
    adc #$0008
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_D3EA58
@loc_D3EA87:
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

sub_D3EA93:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$000B
    tcd
    tcs
    lda a:$0054,x
    bne @loc_D3EAAC
    lda #$8000
    sta a:$000E,y
    jmp @loc_D3EB7A
@loc_D3EAAC:
    dec a
    sta a:$0054,x
    sty z:$01
    stx z:$08
    lda a:bg3SceneState,x
    sta z:$03
    lda a:$0050,x
    sta z:$05
    lda #$0000
    sta a:$000E,y
    sep #$20
    .a8
    jsl Fx_RandomBelowFar
    and #$F0
    sta z:$07
    .i16
    ldx #$0060
    lda z:$07
    jsl Fx_ScaleBySineFar
    rep #$20
    .a16
    txa
    clc
    adc z:$05
    ldy z:$01
    sta a:$0003,y
    ldx #$0060
    lda z:$07
    jsl Fx_ScaleByCosineFar
    txa
    clc
    adc z:$03
    ldy z:$01
    sta a:$0006,y
    ldx z:$08
    lda a:$0050,x
    stz z:$0A
    sec
    sbc a:$0003,y
    bmi @loc_D3EB05
    bvc @loc_D3EB0D
    bra @loc_D3EB07
@loc_D3EB05:
    bvs @loc_D3EB0D
@loc_D3EB07:
    dec z:$0A
    eor #$FFFF
    inc a
@loc_D3EB0D:
    xba
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$D2
    sta f:WRDIVB
    rep #$20
    .a16
    pha
    pla
    pha
    pla
    lda f:RDDIVL
    lsr z:$0A
    bcc @loc_D3EB2C
    eor #$FFFF
    inc a
@loc_D3EB2C:
    sta a:$0008,y
    sep #$20
    .a8
    lda z:$0A
    sta a:$000A,y
    rep #$20
    .a16
    lda a:bg3SceneState,x
    stz z:$0A
    sec
    sbc a:$0006,y
    bmi @loc_D3EB47
    bvc @loc_D3EB4F
    bra @loc_D3EB49
@loc_D3EB47:
    bvs @loc_D3EB4F
@loc_D3EB49:
    dec z:$0A
    eor #$FFFF
    inc a
@loc_D3EB4F:
    xba
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$D2
    sta f:WRDIVB
    rep #$20
    .a16
    pha
    pla
    pha
    pla
    lda f:RDDIVL
    lsr z:$0A
    bcc @loc_D3EB6E
    eor #$FFFF
    inc a
@loc_D3EB6E:
    sta a:$000B,y
    sep #$20
    .a8
    lda z:$0A
    sta a:$000D,y
    rep #$20
    .a16
@loc_D3EB7A:
    tsc
    clc
    adc #$000B
    tcs
    plp
    pld
    rts

sub_D3EB83:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    lda $07,s
    sep #$20
    .a8
    sta z:$01
    lda a:$0018,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:$06
    ldx #$0058
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:$02
    rep #$20
    .a16
    lda #$0032
    sta a:$0054,x
    clc
    txa
    adc #$0050
    tax
    lda z:$01
    jsl Fx_GetActorPositionFar
    ldx z:$02
    lda #$0005
    sta z:$07
@loc_D3EBC6:
    stx z:$04
    lda #$000F
    jsl Fx_AllocSpriteFar
    txa
    ldy z:$04
    sta a:$0000,y
    ldx z:$02
    jsr sub_D3EA93
    lda #$0080
    jsl Fx_RandomBelowFar
    eor #$FFFF
    inc a
    ldx z:$04
    sta a:$000E,x
    clc
    txa
    adc #$0010
    tax
    dec z:$07
    bne @loc_D3EBC6
    ldx z:$02
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

sub_D3EBFF:
    jsr sub_D3EC03
    rtl

sub_D3EC03:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    stx z:$03
    txy
    lda #$0005
    sta z:$01
@loc_D3EC1F:
    sty z:$05
    ldx a:$0000,y
    jsl Fx_FreeSpriteFar
    ldy z:$05
    clc
    tya
    adc #$0010
    tay
    dec z:$01
    bne @loc_D3EC1F
    ldx z:$03
    jsl Fx_FreeFar
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

sub_D3EC44:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    lda a:$000E,y
    bpl @loc_D3EC65
    inc a
    sta a:$000E,y
    ldx a:$0000,y
    jsl Fx_HideSpriteFar
    lda #$0000
    jmp @loc_D3ECFD
@loc_D3EC65:
    stx z:$03
    sty z:$05
    inc a
    sta z:$01
@loc_D3EC6C:
    sep #$20
    .a8
    lda a:$0002,y
    clc
    adc a:$0008,y
    sta a:$0002,y
    rep #$20
    .a16
    lda a:$0003,y
    adc a:$0009,y
    sta a:$0003,y
    dec z:$01
    bne @loc_D3EC6C
    pha
    lda a:$000E,y
    inc a
    sta z:$01
@loc_D3EC8E:
    sep #$20
    .a8
    lda a:$0005,y
    clc
    adc a:$000B,y
    sta a:$0005,y
    rep #$20
    .a16
    lda a:$0006,y
    adc a:$000C,y
    sta a:$0006,y
    dec z:$01
    bne @loc_D3EC8E
    pha
    lda a:$000E,y
    sep #$20
    .a8
    xba
    lda a:$000E,y
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$25
    sta f:WRDIVB
    rep #$20
    .a16
    pha
    pla
    pha
    pla
    lda f:RDDIVL
    and #$FFFE
    clc
    adc #$F82E
    sec
    sbc #$F800
    tax
    jsl Fx_SetSpriteFromFrameFar
    pla
    pla
    ldy z:$05
    lda a:$000E,y
    inc a
    sta a:$000E,y
    cmp #$0014
    bcc @loc_D3ECFA
    ldx z:$03
    jsr sub_D3EA93
@loc_D3ECFA:
    lda #$FFFF
@loc_D3ECFD:
    sta $05,s
    tsc
    clc
    adc #$0004
    tcs
    pla
    plp
    pld
    rts

sub_D3ED09:
    jsr sub_D3ED0D
    rtl

sub_D3ED0D:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0007
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    stx z:$04
    txy
    lda #$05
    sta z:$01
    stz z:$02
@loc_D3ED28:
    sty z:$06
    ldx z:$04
    jsr sub_D3EC44
    cmp #$00
    beq @loc_D3ED35
    inc z:$02
@loc_D3ED35:
    ldy z:$06
    clc
    rep #$20
    .a16
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    dec z:$01
    bne @loc_D3ED28
    ldx z:$04
    lda a:$0054,x
    ora z:$02
    beq @loc_D3ED50
    lda #$FF
@loc_D3ED50:
    plb
    rep #$20
    .a16
    sta $06,s
    tsc
    clc
    adc #$0005
    tcs
    pla
    plp
    pld
    rts

sub_D3ED5F:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0007
    tcd
    tcs
    lda $08,s
    sep #$20
    .a8
    sta z:$01
    xba
    sta z:$08
    stx z:$02
    lda a:$0018,y
    sta z:$09
    ldx #$0240
    lda #$F0
    jsl Fx_AllocFilledFar
    stx z:$04
    lda z:$01
    sta a:$023A,x
    stz a:$023B,x
    stz a:$023C,x
    stz a:$0237,x
    stz a:$0234,x
    lda z:$02
    rep #$20
    .a16
    and #$00FF
    sta a:bg3SceneState,x
    sta a:$0238,x
    lda z:$03
    and #$00FF
    sta a:$0050,x
    sta a:$0235,x
    clc
    txa
    adc #$0230
    tax
    lda z:$08
    jsl Fx_GetActorPositionFar
    lda #$000A
    sta z:$06
    sep #$20
    .a8
    lda z:$09
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:$09
    ldy z:$04
@loc_D3EDCE:
    phy
    lda #$03
    jsl Fx_AllocSpriteFar
    lda z:$09
    sta a:$0001,x
    lda #$F0
    sta a:$0002,x
    rep #$20
    .a16
    txa
    ply
    sta a:$0000,y
    ldx z:$06
    dex
    sep #$20
    .a8
    lda f:data_DCF88F,x
    sta a:$0006,y
    lda f:data_DCF899,x
    sta a:$0007,y
    clc
    rep #$20
    .a16
    tya
    adc #$0008
    tay
    sep #$20
    .a8
    dec z:$06
    bne @loc_D3EDCE
    ldx z:$04
    rep #$20
    .a16
    tsc
    clc
    adc #$0009
    tcs
    plp
    pld
    rts

sub_D3EE14:
    jsr sub_D3EE18
    rtl

sub_D3EE18:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    stx z:$03
    lda #$000A
    sta z:$01
    txa
    clc
    adc #$0000
@loc_D3EE38:
    sta z:$05
    tay
    ldx a:$0000,y
    jsl Fx_FreeSpriteFar
    lda z:$05
    clc
    adc #$0008
    dec z:$01
    bne @loc_D3EE38
    ldx z:$03
    jsl Fx_FreeFar
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

sub_D3EE5C:
    jsr sub_D3EE60
    rtl

sub_D3EE60:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    sty z:$02
    .i16
    ldx #$F8A3
    jsl Fx_LoadEffectFar
    stx z:$07
    inc a:$0012,x
    txa
    ldx z:$02
    sta a:$001A,x
    lda #$00F0
    sta a:paletteAltSource,x
    lda #$3711
    sta a:$001C,x
    lda #$345A
    sta a:$001E,x
    sep #$20
    .a8
    lda #$C0
    sta z:$06
    lda a:$0027,x
    sta z:$01
    clc
    rep #$20
    .a16
    txa
    adc #$0000
    tax
    sep #$20
    .a8
@loc_D3EEAF:
    stx z:$04
    lda a:$0000,x
    xba
    ldx z:$02
    lda a:$0024,x
    clc
    adc z:$06
    tay
    lda a:$0020,x
    xba
    lda a:tsShadow,x
    rep #$20
    .a16
    tax
    tya
    ldy z:$07
    jsr sub_D3ED5F
    txa
    ldx z:$04
    sta a:$0002,x
    lda #$2BED
    sta a:$0004,x
    lda #$2BF2
    sta a:$0006,x
    clc
    txa
    adc #$0008
    tax
    sep #$20
    .a8
    lda z:$06
    clc
    adc #$40
    sta z:$06
    dec z:$01
    bne @loc_D3EEAF
    ldx z:$02
    ldy a:$0002,x
    lda #$02
    sta a:$023D,y
    ldy a:$000A,x
    bne @loc_D3EF2C
    lda a:$0020,x
    xba
    lda a:tsShadow,x
    tay
    lda a:$0008,x
    xba
    lda a:$0024,x
    tyx
    jsr sub_D3ED5F
    rep #$20
    .a16
    txa
    ldx z:$02
    sta a:$000A,x
    tay
    lda #$2BED
    sta a:$000C,x
    lda #$2BF2
    sta a:$000E,x
    sep #$20
    .a8
@loc_D3EF2C:
    lda #$03
    sta a:$023D,y
    ldy a:$0012,x
    bne @loc_D3EF63
    lda a:$0020,x
    xba
    lda a:tsShadow,x
    tay
    lda a:$0010,x
    xba
    lda a:$0024,x
    clc
    adc #$40
    tyx
    jsr sub_D3ED5F
    rep #$20
    .a16
    txa
    ldx z:$02
    sta a:$0012,x
    tay
    lda #$2BED
    sta a:$0014,x
    lda #$2BF2
    sta a:$0016,x
    sep #$20
    .a8
@loc_D3EF63:
    lda #$06
    sta a:$023D,y
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

sub_D3EF74:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
    sep #$20
    .a8
    sta z:$01
    asl a
    clc
    adc z:$01
    clc
    adc a:$0006,x
    asl a
    rep #$20
    .a16
    and #$00FF
    clc
    adc #$F859
    sec
    sbc #$F800
    txy
    tax
    lda a:$0002,y
    pha
    lda a:$0004,y
    pha
    jsl Fx_SetSpriteFromFrameFar
    pla
    pla
    sep #$20
    .a8
    pla
    plp
    pld
    rts

sub_D3EFAE:
    phd
    php
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    asl a
    phx
    clc
    adc $01,s
    clc
    adc #$0050
    ply
    tay
    plp
    pld
    rts

sub_D3EFC4:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$000A
    tcd
    tcs
    lda $0B,s
    sep #$20
    .a8
    stx z:$03
    xba
    lda a:$023A,x
    rep #$20
    .a16
    pha
    jsl Fx_ScaleByteBySineFar
    sta z:$07
    pla
    jsl Fx_ScaleByteByCosineFar
    sta z:$09
    ldx z:$03
    clc
    adc a:$0237,x
    sta a:$0237,x
    sep #$20
    .a8
    lda z:$0A
    and #$80
    beq @loc_D3EFFD
    lda #$FF
@loc_D3EFFD:
    adc a:$0239,x
    sta a:$0239,x
    rep #$20
    .a16
    lda z:$07
    clc
    adc a:$0234,x
    sta a:$0234,x
    sep #$20
    .a8
    lda z:$08
    and #$80
    beq @loc_D3F018
    lda #$FF
@loc_D3F018:
    adc a:$0236,x
    sta a:$0236,x
    lda a:$023A,x
    clc
    adc #$10
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$0B
    lda a:$023B,x
    inc a
    cmp #$78
    bcc @loc_D3F035
    lda #$00
@loc_D3F035:
    sta a:$023B,x
    jsr sub_D3EFAE
    rep #$20
    .a16
    lda a:$0238,x
    sta a:$0002,y
    lda a:$0235,x
    sta a:$0000,y
    lda #$000A
    sta z:$01
    ldx z:$03
    clc
    txa
    adc #$0000
    tax
@loc_D3F056:
    stx z:$05
    lda a:$0007,x
    and #$00FF
    bit #$0080
    bne @loc_D3F087
    ldx z:$03
    jsr sub_D3EFAE
    ldx z:$05
    lda a:$0002,y
    sta a:$0004,x
    lda a:$0000,y
    sta a:$0002,x
    lda z:$01
    cmp #$0004
    bcc @loc_D3F082
    lda #$0008
    bra @loc_D3F084
@loc_D3F082:
    lda z:$0B
@loc_D3F084:
    jsr sub_D3EF74
@loc_D3F087:
    ldx z:$05
    sep #$20
    .a8
    lda a:$0007,x
    inc a
    cmp #$78
    bcc @loc_D3F099
    bit #$80
    bne @loc_D3F099
    lda #$00
@loc_D3F099:
    sta a:$0007,x
    rep #$20
    .a16
    clc
    txa
    adc #$0008
    tax
    dec z:$01
    bne @loc_D3F056
    tsc
    clc
    adc #$000C
    tcs
    plp
    pld
    rts

sub_D3F0B1:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$000C
    tcd
    tcs
    sep #$20
    .a8
    stx z:$01
    lda a:$0238,x
    xba
    lda #$52
    jsl Fx_PlaySoundFar
    rep #$20
    .a16
    ldx z:$01
    lda a:$0230,x
    sec
    sbc a:$0235,x
    stz z:$03
    bit #$8000
    beq @loc_D3F0E2
    dec z:$03
    eor #$FFFF
    inc a
@loc_D3F0E2:
    sep #$20
    .a8
    lsr a
    xba
    lda a:$023A,x
    rep #$20
    .a16
    pha
    jsl Fx_ScaleByteBySineFar
    asl z:$03
    bcc @loc_D3F0F8
    eor #$FFFF
    inc a
@loc_D3F0F8:
    sta z:$05
    pla
    jsl Fx_ScaleByteByCosineFar
    asl z:$03
    bcc @loc_D3F107
    eor #$FFFF
    inc a
@loc_D3F107:
    sta z:$07
    ldx z:$01
    lda a:$0232,x
    sec
    sbc a:$0238,x
    stz z:$03
    bit #$8000
    beq @loc_D3F11F
    dec z:$03
    eor #$FFFF
    inc a
@loc_D3F11F:
    sep #$20
    .a8
    lsr a
    xba
    lda a:$023A,x
    rep #$20
    .a16
    pha
    jsl Fx_ScaleByteBySineFar
    asl z:$03
    bcc @loc_D3F135
    eor #$FFFF
    inc a
@loc_D3F135:
    sta z:$09
    pla
    jsl Fx_ScaleByteByCosineFar
    asl z:$03
    bcc @loc_D3F144
    eor #$FFFF
    inc a
@loc_D3F144:
    sta z:$0B
    clc
    adc z:$05
    tax
    lda z:$07
    sec
    sbc z:$09
    tay
    tsc
    clc
    adc #$000C
    tcs
    plp
    pld
    rts

sub_D3F159:
    jsr sub_D3F15D
    rtl

sub_D3F15D:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda a:$023D,x
    dec a
    sta a:$023D,x
    bne @loc_D3F180
    lda #$06
    sta a:$023D,x
    jmp @loc_D3F215
@loc_D3F180:
    cmp #$02
    bne @loc_D3F187
    jmp @loc_D3F215
@loc_D3F187:
    stx z:$01
    lda a:$023C,x
    bne @loc_D3F1D8
    jsr sub_D3F0B1
    rep #$20
    .a16
    txa
    bit #$8000
    beq @loc_D3F19D
    eor #$FFFF
    inc a
@loc_D3F19D:
    sta z:$05
    stz z:$03
    tya
    bit #$8000
    beq @loc_D3F1AD
    dec z:$03
    eor #$FFFF
    inc a
@loc_D3F1AD:
    ldx z:$01
    sta f:WRDIVL
    sep #$20
    .a8
    lda z:$06
    sta f:WRDIVB
    rep #$20
    .a16
    pha
    pla
    pha
    pla
    lda f:RDDIVL
    cmp #$0020
    sep #$20
    .a8
    bcs @loc_D3F1F0
    lda #$20
    asl z:$03
    bcs @loc_D3F1D5
    eor #$FF
    inc a
@loc_D3F1D5:
    sta a:$023C,x
@loc_D3F1D8:
    bit #$80
    bne @loc_D3F1E6
    sec
    sbc #$08
    sta a:$023C,x
    lda #$08
    bra @loc_D3F1F8
@loc_D3F1E6:
    clc
    adc #$08
    sta a:$023C,x
    lda #$F8
    bra @loc_D3F1F8
@loc_D3F1F0:
    lda #$08
    asl z:$03
    bcc @loc_D3F1F8
    lda #$F8
@loc_D3F1F8:
    clc
    adc a:$023A,x
    sta a:$023A,x
    rep #$20
    .a16
    .i16
    ldy #$0005
    lda z:$05
    cmp a:$023E,x
    bcc @loc_D3F20E
    ldy #$0002
@loc_D3F20E:
    sta a:$023E,x
    tya
    jsr sub_D3EFC4
@loc_D3F215:
    sep #$20
    .a8
    lda #$FF
    plb
    rep #$20
    .a16
    sta $05,s
    tsc
    clc
    adc #$0004
    tcs
    pla
    plp
    pld
    rts

sub_D3F228:
    jsr sub_D3F22C
    rtl

sub_D3F22C:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    sty z:$01
    .i16
    ldx #$FC32
    jsl Fx_LoadEffectFar
    stx z:$03
    txa
    ldx z:$01
    sta a:$001A,x
    lda #$00EB
    sta a:paletteAltSource,x
    lda #$3711
    sta a:$001C,x
    lda #$345A
    sta a:$001E,x
    lda a:$0000,x
    ldx z:$03
    jsr sub_D3F287
    txa
    ldx z:$01
    sta a:$0002,x
    lda #$2EE7
    sta a:$0004,x
    lda #$2EE2
    sta a:$0006,x
    plb
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_D3F287:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    lda $07,s
    sep #$20
    .a8
    sta z:$08
    lda a:$0018,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:$07
    ldx #$00EE
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:$05
    clc
    rep #$20
    .a16
    txa
    adc #$00E0
    tax
    sep #$20
    .a8
    lda z:$08
    jsl Fx_GetActorPositionFar
    ldx z:$05
    rep #$20
    .a16
    lda #$0008
    sta z:$03
@loc_D3F2C8:
    phx
    lda #$0002
    sta z:$01
@loc_D3F2CE:
    phx
    lda z:$07
    xba
    lda #$0004
    jsl Fx_AllocSpriteListFar
    plx
    clc
    txa
    adc #$000C
    tax
    dec z:$01
    bne @loc_D3F2CE
    plx
    clc
    txa
    adc #$001C
    tax
    dec z:$03
    bne @loc_D3F2C8
    ldx z:$05
    lda #$0001
    sta a:mapChangeFlags,x
    lda #$0010
    sta a:brightness,x
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

sub_D3F306:
    jsr sub_D3F30A
    rtl

sub_D3F30A:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    stx z:$05
    lda #$0008
    sta z:$03
@loc_D3F31C:
    phx
    lda #$0002
    sta z:$01
@loc_D3F322:
    phx
    lda #$0004
    jsl Fx_FreeSpriteListFar
    plx
    clc
    txa
    adc #$000C
    tax
    dec z:$01
    bne @loc_D3F322
    plx
    clc
    txa
    adc #$001C
    tax
    dec z:$03
    bne @loc_D3F31C
    ldx z:$05
    jsl Fx_FreeFar
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

sub_D3F34F:
    phd
    php
    rep #$30
    .a16
    .i16
    phb
    pha
    tsc
    tcd
    pla
    phx
    and #$00FF
    cmp #$0005
    bcs @loc_D3F390
    phx
    txy
    asl a
    asl a
    asl a
    clc
    adc #$FC42
    sec
    sbc #$F800
    tax
    lda a:$0008,y
    pha
    lda a:$000A,y
    pha
    sep #$20
    .a8
    lda #$04
    sta z:$01
@loc_D3F37D:
    sty z:$02
    jsl Fx_SetSpriteFromFrameFar
    ldy z:$02
    iny
    iny
    dec z:$01
    bne @loc_D3F37D
    ply
    ply
    plx
    rep #$20
    .a16
@loc_D3F390:
    sep #$20
    .a8
    pla
    pla
    pla
    plp
    pld
    rts

sub_D3F398:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0010
    tcd
    tcs
    stx z:$07
    lda #$0005
    sta a:mapChangeFlags,x
    lda a:joypadPrevious+1,x
    sta z:$03
    inc a
    cmp #$0008
    bcc @loc_D3F3E2
    lda a:nmiRequest,x
    inc a
    cmp #$0003
    bcc @loc_D3F3DC
    sep #$20
    .a8
    lda a:screenEffects,x
    xba
    lda #$49
    rep #$20
    .a16
    jsl Fx_PlaySoundFar
    ldx z:$07
    lda a:brightness,x
    eor #$FFFF
    inc a
    sta a:brightness,x
    lda #$0000
@loc_D3F3DC:
    sta a:nmiRequest,x
    lda #$0000
@loc_D3F3E2:
    sta a:joypadPrevious+1,x
    lda a:nmiRequest,x
    cmp #$0002
    bcc @loc_D3F3F0
    jmp @loc_D3F473
@loc_D3F3F0:
    lda a:fadeDelay,x
    sta z:$09
    clc
    adc a:brightness,x
    sta a:fadeDelay,x
    lda a:doorMode,x
    sta z:$0D
    lda a:screenEffects,x
    sta z:$0B
    lda #$001C
    sep #$20
    .a8
    xba
    lda z:$03
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    clc
    adc z:$07
    sta z:$03
    tax
    clc
    adc #$000C
    sta z:$05
    lda #$0001
    sta a:$0018,x
    stz a:$001A,x
    .i16
    ldx #$0030
    lda z:$09
    jsl Fx_ScaleBySineFar
    txa
    sta z:$0F
    eor #$FFFF
    inc a
    clc
    adc z:$0D
    ldx z:$05
    sta a:$0008,x
    lda z:$0F
    clc
    adc z:$0D
    ldx z:$03
    sta a:$0008,x
    ldx #$0030
    lda z:$09
    jsl Fx_ScaleByCosineFar
    txa
    sta z:$0F
    eor #$FFFF
    inc a
    clc
    adc z:$0B
    ldx z:$05
    sta a:$000A,x
    lda z:$0F
    clc
    adc z:$0B
    ldx z:$03
    sta a:$000A,x
@loc_D3F473:
    tsc
    clc
    adc #$0010
    tcs
    plp
    pld
    rts

sub_D3F47C:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    stx z:$01
    lda a:$001A,x
    jsr sub_D3F34F
    ldx z:$01
    ldy a:$001A,x
    clc
    rep #$20
    .a16
    txa
    adc #$000C
    tax
    sep #$20
    .a8
    tya
    jsr sub_D3F34F
    ldx z:$01
    inc a:$001A,x
    lda #$06
    sta a:$0018,x
    pla
    pla
    plp
    pld
    rts

sub_D3F4AF:
    jsr sub_D3F4B3
    rtl

sub_D3F4B3:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stx z:$03
    dec a:mapChangeFlags,x
    bne @loc_D3F4C8
    jsr sub_D3F398
@loc_D3F4C8:
    lda #$0008
    sta z:$01
    ldx z:$03
@loc_D3F4CF:
    dec a:$0018,x
    bne @loc_D3F4D9
    phx
    jsr sub_D3F47C
    plx
@loc_D3F4D9:
    clc
    txa
    adc #$001C
    tax
    dec z:$01
    bne @loc_D3F4CF
    lda #$00FF
    sep #$20
    .a8
    sta $04,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_D3F4F1:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda $05,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    ldx #$0112
    lda #$0000
    jsl Fx_AllocFilledFar
    stx z:$03
    lda #$FFFF
    sta a:fadeTargetColour,x
    lda #$0001
    sta a:$0110,x
    stx z:$05
    lda #$0028
    sta z:$01
@loc_D3F529:
    lda #$000F
    jsl Fx_AllocSpriteFar
    dec z:$01
    bne @loc_D3F529
    lda #$0018
    sta z:$01
@loc_D3F539:
    lda #$000F
    jsl Fx_AllocSpriteFar
    lda #$0000
    sta a:$0000,x
    txa
    ldx z:$05
    sta a:$0000,x
    clc
    txa
    adc #$000A
    tax
    stx z:$05
    dec z:$01
    bne @loc_D3F539
    ldx z:$03
    plb
    sta $05,s
    tsc
    clc
    adc #$0004
    tcs
    pla
    plp
    pld
    rtl

sub_D3F567:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    sep #$20
    .a8
    lda #$01
    sta z:$04
    lda a:$0000,y
    sta z:$03
    rep #$20
    .a16
    lda a:$0000,x
    clc
    adc z:$03
    sta a:$0000,x
    sep #$20
    .a8
    bcc @loc_D3F58F
    stz a:$0002,x
@loc_D3F58F:
    lda a:$0003,y
    sta z:$01
    stz z:$02
    bit #$80
    beq @loc_D3F59C
    dec z:$02
@loc_D3F59C:
    rep #$20
    .a16
    lda a:$0003,x
    clc
    adc z:$01
    sta a:$0003,x
    sep #$20
    .a8
    lda a:$0005,x
    adc z:$02
    sta a:$0005,x
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_D3F5B8:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    lda $09,s
    and #$00FF
    sta z:$09
    lda a:$0003,x
    bpl @loc_D3F5D4
    eor #$FFFF
    inc a
@loc_D3F5D4:
    sta z:$01
    lda a:$0000,x
    bpl @loc_D3F5DF
    eor #$FFFF
    inc a
@loc_D3F5DF:
    sta z:$03
    cmp z:$01
    bcs @loc_D3F5ED
    sta z:$07
    lda z:$01
    sta z:$05
    bra @loc_D3F5F3
@loc_D3F5ED:
    sta z:$05
    lda z:$01
    sta z:$07
@loc_D3F5F3:
    lda z:$07
    lsr a
    clc
    adc z:$05
    lsr a
    sep #$20
    .a8
    sta f:M7A
    xba
    sta f:M7A
    lda z:$09
    sta f:M7B
    sta f:M7B
    rep #$20
    .a16
    lda f:MPYL
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    eor #$FFFF
    inc a
    and #$007F
    sta z:$09
    lda a:$0003,x
    asl a
    sep #$20
    .a8
    sta f:M7A
    xba
    sta f:M7A
    lda z:$09
    sta f:M7B
    sta f:M7B
    rep #$20
    .a16
    lda f:MPYL
    lda f:MPYM
    bne @loc_D3F64C
    stz a:$0004,x
@loc_D3F64C:
    sta a:$0003,x
    lda a:$0000,x
    asl a
    sep #$20
    .a8
    sta f:M7A
    xba
    sta f:M7A
    lda z:$09
    sta f:M7B
    sta f:M7B
    rep #$20
    .a16
    lda f:MPYL
    lda f:MPYM
    bne @loc_D3F677
    stz a:$0001,x
@loc_D3F677:
    sta a:$0000,x
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

sub_D3F683:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:$0003,y
    clc
    adc a:$0005,x
    sta a:$0005,x
    rep #$20
    .a16
    lda a:$0004,y
    adc a:$0006,x
    sta a:$0006,x
    sep #$20
    .a8
    lda a:$0000,y
    clc
    adc a:$0002,x
    sta a:$0002,x
    rep #$20
    .a16
    lda a:$0001,y
    adc a:$0003,x
    sta a:$0003,x
    ldy a:$0000,x
    sta a:$0002,y
    lda a:$0006,x
    sta a:$0004,y
    tyx
    jsl Fx_DrawSpriteFar
    plp
    pld
    rts

sub_D3F6C9:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    sep #$20
    .a8
    dec a:$0110,x
    bne @loc_D3F73E
    stx z:$03
    lda #$10
    jsl Fx_RandomBelowFar
    ldx z:$03
    inc a
    sta a:$0110,x
    lda #$00
    jsl Fx_RandomBelowFar
    ldx z:$03
    sta a:$0105,x
    lda #$00
    jsl Fx_RandomBelowFar
    ldx z:$03
    sta a:nmiVector+2,x
    txy
    rep #$20
    .a16
    clc
    tya
    adc #$0102
    tay
    clc
    txa
    adc #$00F0
    tax
    lda #$0003
    sta z:$01
@loc_D3F713:
    jsr sub_D3F567
    clc
    txa
    adc #$0006
    tax
    dec z:$01
    bne @loc_D3F713
    ldx z:$03
    clc
    txa
    adc #$00F0
    tax
    lda #$0003
    sta z:$01
@loc_D3F72D:
    lda z:$01
    inc a
    inc a
    jsr sub_D3F5B8
    clc
    txa
    adc #$0006
    tax
    dec z:$01
    bne @loc_D3F72D
@loc_D3F73E:
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_D3F747:
    phd
    php
    rep #$30
    .a16
    .i16
    phb
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    stx z:$01
    lda #$FF
    sta a:$0004,x
    rep #$20
    .a16
    lda #$F000
    sta a:$0002,x
    lda #$0000
    jsl Fx_RandomBelowFar
    ldx z:$01
    sta a:$0006,x
    lda #$0004
    jsl Fx_RandomBelowFar
    pha
    asl a
    clc
    adc #$0144
    ldx z:$01
    ldy a:$0000,x
    sta a:$0006,y
    pla
    cmp #$0003
    bcc @loc_D3F792
    lda #$0003
    jsl Fx_RandomBelowFar
    ldx z:$01
@loc_D3F792:
    sta a:$0008,x
    sep #$20
    .a8
    sta $03,s
    pla
    pla
    pla
    plp
    pld
    rts

sub_D3F79F:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    stx z:$03
    dec a:fadeTargetColour,x
    bne @loc_D3F7F7
    lda a:lastDoor,x
    sta a:fadeTargetColour,x
    lda a:returnDoor,x
    cmp #$0018
    bcs @loc_D3F7CC
    inc a
    sta a:returnDoor,x
@loc_D3F7CC:
    lda a:tintColour,x
    cmp a:returnDoor,x
    bcc @loc_D3F7DA
    lda #$0000
    sta a:tintColour,x
@loc_D3F7DA:
    sep #$20
    .a8
    xba
    lda #$0A
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    clc
    adc z:$03
    tax
    jsr sub_D3F747
    ldx z:$03
    inc a:tintColour,x
@loc_D3F7F7:
    jsr sub_D3F6C9
    ldx z:$03
    txa
    clc
    adc #$00F0
    sta z:$07
    lda a:returnDoor,x
    beq @loc_D3F827
    sta z:$01
@loc_D3F80A:
    stx z:$05
    lda a:$0008,x
    asl a
    clc
    adc a:$0008,x
    asl a
    clc
    adc z:$07
    tay
    jsr sub_D3F683
    lda z:$05
    clc
    adc #$000A
    tax
    dec z:$01
    bne @loc_D3F80A
@loc_D3F827:
    plb
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rtl

sub_D3F831:
    jsr sub_D3F835
    rtl

sub_D3F835:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$000A
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    sty z:$02
    .i16
    ldx #$FD4A
    jsl Fx_LoadEffectFar
    stx z:$07
    txa
    ldx z:$02
    sta a:$001A,x
    lda #$0000
    sta a:paletteAltSource,x
    lda #$3711
    sta a:$001C,x
    lda #$345A
    sta a:$001E,x
    sep #$20
    .a8
    lda a:$0027,x
    sta z:$01
    lda a:$0024,x
    sta z:$06
    lda a:tsShadow,x
    sta z:$09
    lda a:$0020,x
    sta z:$0A
@loc_D3F882:
    stx z:$04
    lda z:$06
    clc
    adc #$40
    sta z:$06
    xba
    lda a:$0000,x
    ldx z:$07
    ldy z:$09
    jsr sub_D3F8C2
    rep #$20
    .a16
    txa
    ldx z:$04
    sta a:$0002,x
    lda #$480B
    sta a:$0004,x
    lda #$4806
    sta a:$0006,x
    clc
    txa
    adc #$0008
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_D3F882
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

sub_D3F8C2:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0007
    tcd
    tcs
    lda $08,s
    sep #$20
    .a8
    sta z:$01
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$05
    sty z:$06
    lda a:$0018,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:$04
    ldx #$0156
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:$02
    clc
    rep #$20
    .a16
    txa
    adc #$0140
    tax
    sep #$20
    .a8
    lda z:$01
    jsl Fx_GetActorPositionFar
    ldx z:$02
    lda z:$06
    sta a:$0146,x
    lda z:$07
    sta a:$0144,x
    lda #$01
    sta a:$0152,x
    lda #$04
    jsl Fx_RandomBelowFar
    inc a
    inc a
    ldx z:$02
    sta a:$014E,x
    lda z:$05
    sta a:$014C,x
    rep #$20
    .a16
    and #$00FF
    beq @loc_D3F93D
    dec a
    beq @loc_D3F945
    dec a
    beq @loc_D3F94D
    lda #$FFF0
    sta a:$0148,x
    bra @loc_D3F953
@loc_D3F93D:
    lda #$0010
    sta a:$014A,x
    bra @loc_D3F953
@loc_D3F945:
    lda #$0010
    sta a:$0148,x
    bra @loc_D3F953
@loc_D3F94D:
    lda #$FFF0
    sta a:$014A,x
@loc_D3F953:
    lda #$0014
    sta z:$08
@loc_D3F958:
    phx
    lda #$000F
    jsl Fx_AllocSpriteFar
    lda z:$04
    sta a:$0001,x
    txa
    plx
    sta a:$0000,x
    clc
    txa
    adc #$0010
    tax
    dec z:$08
    bne @loc_D3F958
    ldx z:$02
    tsc
    clc
    adc #$0009
    tcs
    plp
    pld
    rts

sub_D3F97F:
    jsr sub_D3F983
    rtl

sub_D3F983:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stx z:$03
    txy
    lda #$0014
    sta z:$01
@loc_D3F996:
    ldx a:$0000,y
    phy
    jsl Fx_FreeSpriteFar
    ply
    clc
    tya
    adc #$0010
    tay
    dec z:$01
    bne @loc_D3F996
    ldx z:$03
    jsl Fx_FreeFar
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_D3F9B8:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    stz z:$05
    lda #$0014
    sta z:$01
@loc_D3F9CA:
    dec a:$0008,x
    bne @loc_D3FA04
    inc z:$05
    txy
    ldx a:$0006,y
    lda a:$0002,y
    pha
    lda a:$0004,y
    pha
    sty z:$03
    jsl Fx_SetSpriteFromFrameFar
    txa
    ldx z:$03
    sta a:$0006,x
    ply
    ply
    dec a:$000C,x
    beq @loc_D3FA04
    lda #$0001
    sta a:$0008,x
    lda a:$000C,x
    cmp #$0003
    bne @loc_D3FA04
    lda #$0020
    sta a:$0008,x
@loc_D3FA04:
    clc
    txa
    adc #$0010
    tax
    tax
    dec z:$01
    bne @loc_D3F9CA
    lda z:$05
    sta $05,s
    tsc
    clc
    adc #$0004
    tcs
    pla
    plp
    pld
    rts

sub_D3FA1D:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    lda a:$014C,x
    and #$0003
    sta z:$01
    and #$0001
    beq @loc_D3FA49
    lda a:$0142,x
    cmp a:$0146,x
    bmi @loc_D3FA3D
    bvs @loc_D3FA44
    bra @loc_D3FA3F
@loc_D3FA3D:
    bvc @loc_D3FA44
@loc_D3FA3F:
    lda #$0000
    bra @loc_D3FA5F
@loc_D3FA44:
    lda #$0002
    bra @loc_D3FA5F
@loc_D3FA49:
    lda a:$0140,x
    cmp a:$0144,x
    bmi @loc_D3FA55
    bvs @loc_D3FA5C
    bra @loc_D3FA57
@loc_D3FA55:
    bvc @loc_D3FA5C
@loc_D3FA57:
    lda #$0001
    bra @loc_D3FA5F
@loc_D3FA5C:
    lda #$0003
@loc_D3FA5F:
    asl z:$01
    asl z:$01
    ora z:$01
    sta a:$014C,x
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_D3FA6F:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda $05,s
    stz z:$03
    stz z:$05
    phx
    lda #$0004
    jsl Fx_RandomBelowFar
    inc a
    inc a
    plx
    sta a:$014E,x
    asl a
    asl a
    asl a
    asl a
    sta z:$01
    lda a:$014C,x
    and #$0003
    beq @loc_D3FB09
    dec a
    beq @loc_D3FAC5
    dec a
    beq @loc_D3FAE7
    lda #$FFF0
    sta z:$05
    clc
    adc a:$0144,x
    sec
    sbc a:$0140,x
    bcs @loc_D3FAD8
    eor #$FFFF
    inc a
@loc_D3FAB6:
    cmp #$0020
    bcs @loc_D3FB29
    cmp #$0010
    bcc @loc_D3FB29
    inc a:$014E,x
    bra @loc_D3FB29
@loc_D3FAC5:
    lda #$0010
    sta z:$05
    clc
    adc a:$0144,x
    sec
    sbc a:$0140,x
    bcs @loc_D3FAB6
    eor #$FFFF
    inc a
@loc_D3FAD8:
    cmp #$0020
    bcs @loc_D3FB29
    cmp #$0010
    bcc @loc_D3FB29
    dec a:$014E,x
    bra @loc_D3FB29
@loc_D3FAE7:
    lda #$FFF0
    sta z:$03
    clc
    adc a:$0146,x
    sec
    sbc a:$0142,x
    bcs @loc_D3FB1C
    eor #$FFFF
    inc a
@loc_D3FAFA:
    cmp #$0020
    bcs @loc_D3FB29
    cmp #$0010
    bcc @loc_D3FB29
    inc a:$014E,x
    bra @loc_D3FB29
@loc_D3FB09:
    lda #$0010
    sta z:$03
    clc
    adc a:$0146,x
    sec
    sbc a:$0142,x
    bcs @loc_D3FAFA
    eor #$FFFF
    inc a
@loc_D3FB1C:
    cmp #$0020
    bcs @loc_D3FB29
    cmp #$0010
    bcc @loc_D3FB29
    dec a:$014E,x
@loc_D3FB29:
    lda z:$03
    sta a:$014A,x
    lda z:$05
    sta a:$0148,x
    sta $05,s
    tsc
    clc
    adc #$0004
    tcs
    pla
    plp
    pld
    rts

sub_D3FB3F:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    stx z:$01
    lda a:$014C,x
    and #$0003
    sta z:$03
    lda a:$0150,x
    inc a
    cmp #$0014
    bcc @loc_D3FB60
    lda #$0000
@loc_D3FB60:
    sta a:$0150,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$01
    sta z:$05
    dec a:$014E,x
    bne @loc_D3FB83
    jsr sub_D3FA1D
    lda a:$014C,x
    ldy z:$05
    sta a:$000A,y
    sta z:$03
    jsr sub_D3FA6F
    bra @loc_D3FB90
@loc_D3FB83:
    lda z:$03
    asl a
    asl a
    ora z:$03
    sta z:$03
    ldy z:$05
    sta a:$000A,y
@loc_D3FB90:
    lda z:$03
    asl a
    clc
    adc z:$03
    asl a
    asl a
    clc
    adc #$FD5A
    sec
    sbc #$F800
    ldy z:$05
    sta a:$0006,y
    lda #$0006
    sta a:$000C,y
    ldx z:$01
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

sub_D3FBB6:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    stx z:$01
    .i16
    ldy #$FE3A
    lda a:$014C,x
    bit #$0001
    beq @loc_D3FBD7
    lda a:$0144,x
    sec
    sbc a:$0140,x
    bra @loc_D3FBDE
@loc_D3FBD7:
    lda a:$0146,x
    sec
    sbc a:$0142,x
@loc_D3FBDE:
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    xba
    eor a:$014C,x
    and #$0002
    bne @loc_D3FBF0
    ldy #$FE1A
@loc_D3FBF0:
    sty z:$07
    lda a:$014C,x
    and #$0003
    asl a
    asl a
    asl a
    clc
    adc z:$07
    sta z:$07
    lda a:$0150,x
    inc a
    cmp #$0014
    bcc @loc_D3FC0C
    lda #$0000
@loc_D3FC0C:
    sta a:$0150,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$01
    tay
    lda a:$014C,x
    sta a:$000A,y
    lda z:$07
    sec
    sbc #$F800
    sta a:$0006,y
    lda #$0004
    sta a:$000C,y
    stz a:$014A,x
    stz a:$0148,x
    lda #$0078
    sta a:$0152,x
    inc a:$0154,x
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

sub_D3FC44:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    tyx
    stz z:$01
    lda a:$0146,x
    clc
    adc a:$014A,x
    sta a:$0146,x
    sec
    sbc a:$0142,x
    bcs @loc_D3FC62
    eor #$FFFF
    inc a
@loc_D3FC62:
    cmp #$0010
    bcs @loc_D3FC69
    inc z:$01
@loc_D3FC69:
    lda a:$0144,x
    clc
    adc a:$0148,x
    sta a:$0144,x
    sec
    sbc a:$0140,x
    bcs @loc_D3FC7D
    eor #$FFFF
    inc a
@loc_D3FC7D:
    cmp #$0010
    bcs @loc_D3FC8B
    ldy z:$01
    beq @loc_D3FC8B
    jsr sub_D3FBB6
    bra @loc_D3FC8E
@loc_D3FC8B:
    jsr sub_D3FB3F
@loc_D3FC8E:
    lda a:$0146,x
    sta a:$0004,y
    lda a:$0144,x
    sta a:$0002,y
    lda #$0001
    sta a:$0008,y
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

sub_D3FCA7:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phy
    lda a:$0142,x
    xba
    lda #$C1
    jsl Fx_PlaySoundFar
    lda #$31
    jsl Fx_NewRegisterWriteFar
    lda #$03
    sta a:$0002,x
    jsl Fx_SubmitRegisterWriteFar
    plx
    lda #$01
    sta a:$0152,x
    inc a:$0154,x
    plp
    pld
    rts

sub_D3FCD3:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phy
    lda #$31
    jsl Fx_NewRegisterWriteFar
    lda #$83
    sta a:$0002,x
    jsl Fx_SubmitRegisterWriteFar
    plx
    lda #$01
    sta a:$0152,x
    inc a:$0154,x
    plp
    pld
    rts

sub_D3FCF5:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    tyx
    stz a:$0152,x
    inc a:$0154,x
    plp
    pld
    rts

data_D3FD05:
    .addr .loword(sub_D3FC44)
    .addr .loword(sub_D3FCA7)
    .addr .loword(sub_D3FCD3)
    .addr .loword(sub_D3FCF5)

sub_D3FD0D:
    jsr sub_D3FD11
    rtl

sub_D3FD11:
    phd
    php
    rep #$20
    .a16
    dec a:$0152,x
    bne @loc_D3FD29
    lda #$0002
    sta a:$0152,x
    txy
    lda a:$0154,x
    asl a
    tax
    jsr (.loword(data_D3FD05),x)
@loc_D3FD29:
    phx
    jsr sub_D3F9B8
    plx
    lda a:$0154,x
    and #$0004
    beq @loc_D3FD39
    lda #$FFFF
@loc_D3FD39:
    eor #$FFFF
    plp
    pld
    rts

sub_D3FD3F:
    jsr sub_D3FD43
    rtl

sub_D3FD43:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda #$0001
    sta a:$8434
    sty z:$02
    .i16
    ldx #$FE72
    jsl Fx_LoadEffectFar
    stx z:$07
    txa
    ldx z:$02
    sta a:$001A,x
    lda #$0000
    sta a:paletteAltSource,x
    lda #$3711
    sta a:$001C,x
    lda #$345A
    sta a:$001E,x
    sep #$20
    .a8
    lda a:$0027,x
    sta z:$01
@loc_D3FD87:
    stx z:$04
    lda a:$0000,x
    ldx z:$07
    jsr sub_D3FDBD
    rep #$20
    .a16
    txa
    ldx z:$04
    sta a:$0002,x
    lda #$481A
    sta a:$0004,x
    lda #$4815
    sta a:$0006,x
    clc
    txa
    adc #$0008
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_D3FD87
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

sub_D3FDBD:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0005
    tcd
    tcs
    lda $06,s
    sep #$20
    .a8
    sta z:$03
    lda a:$0018,x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$07
    sta z:$06
    ldx #$014A
    lda #$00
    jsl Fx_AllocFilledFar
    stx z:$04
    clc
    rep #$20
    .a16
    txa
    adc #$0140
    tax
    sep #$20
    .a8
    lda z:$03
    jsl Fx_GetActorPositionFar
    ldx z:$04
    stz z:$07
    rep #$20
    .a16
    lda #$0014
    sta z:$01
@loc_D3FE00:
    phx
    lda #$000F
    jsl Fx_AllocSpriteFar
    lda z:$06
    sta a:$0001,x
    txa
    plx
    sta a:$0000,x
    lda #$FFFF
    sta a:$000C,x
    clc
    txa
    adc #$0010
    tax
    dec z:$01
    bne @loc_D3FE00
    ldx z:$04
    lda #$0001
    sta a:$0148,x
    lda #$0014
    sta a:$0146,x
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

sub_D3FE39:
    jsr sub_D3FE3D
    rtl

sub_D3FE3D:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stx z:$03
    txy
    lda #$0014
    sta z:$01
@loc_D3FE50:
    ldx a:$0000,y
    phy
    jsl Fx_FreeSpriteFar
    pla
    clc
    adc #$0010
    tay
    dec z:$01
    bne @loc_D3FE50
    ldx z:$03
    jsl Fx_FreeFar
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_D3FE71:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stz z:$03
    lda #$0014
    sta z:$01
@loc_D3FE83:
    lda a:$000C,x
    inc a
    beq @loc_D3FEE4
    dec a:$000E,x
    bne @loc_D3FE9F
    cmp #$0004
    bcc @loc_D3FE96
    lda #$0000
@loc_D3FE96:
    sta a:$000C,x
    lda #$0004
    sta a:$000E,x
@loc_D3FE9F:
    lda a:$000C,x
    asl a
    and #$00FF
    clc
    adc #$FE82
    sec
    sbc #$F800
    txy
    phx
    tax
    lda a:$0002,y
    pha
    sep #$20
    .a8
    lda a:$000A,y
    clc
    adc a:$0006,y
    sta a:$0006,y
    rep #$20
    .a16
    lda a:$0004,y
    adc a:$0008,y
    pha
    sta a:$0004,y
    clc
    adc #$0008
    bpl @loc_D3FEDB
    lda #$FFFF
    sta a:$000C,y
    bra @loc_D3FEE1
@loc_D3FEDB:
    inc z:$03
    jsl Fx_SetSpriteFromFrameFar
@loc_D3FEE1:
    ply
    ply
    plx
@loc_D3FEE4:
    clc
    txa
    adc #$0010
    tax
    dec z:$01
    bne @loc_D3FE83
    lda z:$03
    sep #$20
    .a8
    sta $04,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_D3FEFB:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    stx z:$01
    lda a:$0144,x
    inc a
    cmp #$0014
    bcc @loc_D3FF14
    lda #$0000
@loc_D3FF14:
    sta a:$0144,x
    sep #$20
    .a8
    xba
    lda #$10
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    clc
    adc z:$01
    tay
    lda a:$000C,y
    inc a
    bne @loc_D3FFAE
    sta a:$000C,y
    lda #$0110
    sta a:$0004,y
    lda #$0001
    sta a:$000E,y
    sty z:$03
    sep #$20
    .a8
    lda #$00
    jsl Fx_RandomBelowFar
    ldy z:$03
    sta a:$000A,y
    lda #$01
    jsl Fx_RandomBelowFar
    rep #$20
    .a16
    ldy z:$03
    clc
    adc #$0001
    eor #$FFFF
    sta a:$0008,y
    lda #$0040
    jsl Fx_RandomBelowFar
    sec
    sbc #$0020
    ldx z:$01
    ldy z:$03
    clc
    adc a:$0140,x
    sta a:$0002,y
    lda #$0020
    jsl Fx_RandomBelowFar
    clc
    adc #$0004
    ldx z:$01
    sta a:$0148,x
    dec a:$0146,x
    bne @loc_D3FFAE
    stz a:$0148,x
    ldy z:$03
    lda a:$8434
    clc
    adc #$0110
    sta a:$0004,y
    lda a:$8434
    asl a
    asl a
    asl a
    asl a
    sta a:$8434
    lda #$0000
    sta a:$000A,y
@loc_D3FFAE:
    ldx z:$01
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

sub_D3FFB9:
    jsr sub_D3FFBD
    rtl

sub_D3FFBD:
    phd
    php
    rep #$20
    .a16
    dec a:$0148,x
    bne @loc_D3FFCF
    lda #$0001
    sta a:$0148,x
    jsr sub_D3FEFB
@loc_D3FFCF:
    phx
    jsr sub_D3FE71
    plx
    clc
    adc a:$0146,x
    beq @loc_D3FFDD
    lda #$FFFF
@loc_D3FFDD:
    plp
    pld
    rts
