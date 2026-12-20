; sound/sound_c30000.s
; C3:0000-C3:06C8
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C3"

.export sub_C30000, sub_C30004

sub_C30000:
    jmp sub_C3002C

sub_C30003:
    nop

sub_C30004:
    jmp sub_C30160
    .incbin "rom/C30007.bin", $0, $1

data_C30008:
    .incbin "rom/C30007.bin", $1, $1

data_C30009:
    .incbin "rom/C30007.bin", $2, $B

data_C30014:
    .incbin "rom/C30007.bin", $D, $1

data_C30015:
    .incbin "rom/C30007.bin", $E, $17

sub_C3002C:
    phb
    phd
    php
    rep #$20
    .a16
    rep #$10
    .i16
    pha
    phx
    phy
    sep #$20
    .a8
    lda #$00
    pha
    plb
    ldx #$1E00
    phx
    pld
    ldx #$BBAA
    ldy #$0800
@loc_C30047:
    cpx a:APUIO0
    beq @loc_C3007E
    dey
    bne @loc_C30047
    ldy z:$F8
    beq @loc_C3007E
    cpy z:$48
    bne @loc_C3007E
    lda #$F0
    cmp z:$00
    bne @loc_C3007E
    lda #$08
    sta a:APUIO1
    lda #$00
    sta a:APUIO0
    ldx #$00F0
@loc_C3006A:
    sta a:$1DFF,x
    dex
    bne @loc_C3006A
    ldy z:$F8
    sty z:$48
    dec a
    sta z:$05
    lda #$F0
    sta z:$00
    jmp loc_C30175
@loc_C3007E:
    cpx a:APUIO0
    bne @loc_C3007E
    ldx #$0000
    lda f:data_C30014
    sta a:APUIO2
    lda f:data_C30015
    sta a:APUIO3
    lda #$CC
    sta a:APUIO1
    sta a:APUIO0
@loc_C3009C:
    cmp a:APUIO0
    bne @loc_C3009C
@loc_C300A1:
    lda #$00
    xba
    lda f:data_C30008,x
    sta z:$14
    lda f:data_C30009,x
    sta z:$15
    lda #$C3
    sta z:$16
    ldy #$0000
    lda [$14],y
    clc
    adc #$02
    sta z:$10
    iny
    lda [$14],y
    adc #$00
    sta z:$11
    iny
@loc_C300C6:
    lda [$14],y
    sta a:APUIO1
    xba
    sta a:APUIO0
@loc_C300CF:
    cmp a:APUIO0
    bne @loc_C300CF
    inc a
    xba
    iny
    cpy z:$10
    bne @loc_C300C6
    xba
    inc a
    inc a
    inc a
    bne @loc_C300E2
    inc a
@loc_C300E2:
    inx
    inx
    cpx #$000C
    beq @loc_C30106
    xba
    lda f:data_C30014,x
    sta a:APUIO2
    lda f:data_C30015,x
    sta a:APUIO3
    xba
    sta a:APUIO1
    sta a:APUIO0
@loc_C300FF:
    cmp a:APUIO0
    bne @loc_C300FF
    bra @loc_C300A1
@loc_C30106:
    ldy #$0200
    sty a:APUIO2
    xba
    lda #$00
    sta a:APUIO1
    xba
    sta a:APUIO0
@loc_C30116:
    cmp a:APUIO0
    bne @loc_C30116
    xba
    sta a:APUIO0
    ldx #$0100
@loc_C30122:
    sta a:$1DFF,x
    dex
    bne @loc_C30122
    lda #$FF
    sta z:$05
    rep #$20
    .a16
    lda f:Sound_SfxSampleBlock
    clc
    adc #$4800
    sta z:$F8
    sta z:$48
    ldx #$0800
@loc_C3013D:
    dex
    bne @loc_C3013D
    sep #$20
    .a8
    lda #$00
    sta z:$FA
    lda #$C3
    sta z:$FB
    lda #$02
    sta z:$F0
    bne @loc_C30151
    inc a
@loc_C30151:
    asl a
    asl a
    asl a
    eor #$FF
    inc a
    clc
    adc #$FA
    sta z:$F2
    stz z:$F1
    bra sub_C3018D

sub_C30160:
    phb
    phd
    php
    rep #$20
    .a16
    rep #$10
    .i16
    pha
    phx
    phy
    sep #$20
    .a8
    lda #$00
    pha
    plb
    ldx #$1E00
    phx
    pld

loc_C30175:
    sep #$20
    .a8
    lda z:$00
    stz z:$00
    beq sub_C3018D
    bmi @loc_C30187
    cmp #$01
    beq loc_C30198
    cmp #$70
    bcs @loc_C3018A
@loc_C30187:
    jmp sub_C3059F
@loc_C3018A:
    jmp sub_C305F3

sub_C3018D:
    rep #$20
    .a16
    rep #$10
    .i16
    ply
    plx
    pla
    plp
    pld
    plb
    rtl

loc_C30198:
    sep #$20
    .a8
    xba
    lda z:$02
    and #$0F
    pha
    lda z:$01
    pha
    plx
    cpx z:$05
    beq sub_C3018D
    lda a:APUIO2
    beq @loc_C301CA
    lda z:$02
    and #$F0
    beq @loc_C301CA
    sta a:APUIO1
    lda #$83
@loc_C301B8:
    cmp a:APUIO0
    beq @loc_C301B8
    sta a:APUIO0
@loc_C301C0:
    cmp a:APUIO0
    bne @loc_C301C0
    lda #$00
    sta a:APUIO0
@loc_C301CA:
    lda z:$05
    bmi @loc_C301D4
    sta z:$09
    ldx z:$06
    stx z:$0A
@loc_C301D4:
    lda z:$01
    sta a:APUIO1
    sta z:$05
    lda z:$02
    sta a:APUIO2
    and #$0F
    sta z:$06
    lda z:$03
    sta a:APUIO3
    sta z:$07
@loc_C301EB:
    lda a:APUIO1
    bne @loc_C301EB
    xba
@loc_C301F1:
    cmp a:APUIO0
    beq @loc_C301F1
    sta a:APUIO0
@loc_C301F9:
    cmp a:APUIO0
    bne @loc_C301F9
    inc a
    xba
    jsr sub_C3060A
    lda #$02
    sta a:APUIO1
    lda z:$F3
    beq @loc_C3020F
    jsr sub_C3067E
@loc_C3020F:
    .i16
    ldx #$1A00
    stx a:APUIO2
    xba
    sta a:APUIO0
@loc_C30219:
    cmp a:APUIO0
    bne @loc_C30219
    rep #$20
    .a16
    lda z:$05
    and #$00FF
    pha
    asl a
    sta z:$EA
    pla
    clc
    adc z:$EA
    tax
    sep #$20
    .a8
    lda f:Sound_SongPointers,x
    sta z:$14
    lda f:data_C33D3A,x
    sta z:$15
    lda f:data_C33D3B,x
    sta z:$16
    ldy z:$14
    stz z:$14
    stz z:$15
    lda [$14],y
    xba
    iny
    bne @loc_C30250
    inc z:$16
@loc_C30250:
    lda [$14],y
    pha
    iny
    bne @loc_C30258
    inc z:$16
@loc_C30258:
    xba
    pha
    plx
    stz z:$F3
    cpx #$1200
    bcc @loc_C30264
    inc z:$F3
@loc_C30264:
    lda #$80
    xba
@loc_C30267:
    lda [$14],y
    sta a:APUIO2
    iny
    bne @loc_C30271
    inc z:$16
@loc_C30271:
    lda [$14],y
    sta a:APUIO3
    iny
    bne @loc_C3027B
    inc z:$16
@loc_C3027B:
    xba
    sta a:APUIO0
@loc_C3027F:
    cmp a:APUIO0
    bne @loc_C3027F
    inc a
    bne @loc_C30288
    inc a
@loc_C30288:
    xba
    dex
    dex
    bpl @loc_C30267
    rep #$20
    .a16
    ldx #$0000
@loc_C30292:
    stz z:$8A,x
    stz z:$CA,x
    inx
    inx
    cpx #$0020
    bne @loc_C30292
    lda z:$04
    and #$FF00
    lsr a
    lsr a
    lsr a
    tax
    clc
    adc #$0020
    sta z:$12
    lda #$1EAA
    sta z:$14
    lda #$1ECA
    sta z:$16
@loc_C302B6:
    lda f:Sound_SongInstruments,x
    sta ($14)
    inc z:$14
    inc z:$14
    ldy #$0000
@loc_C302C3:
    cmp a:$1E28,y
    beq @loc_C302D7
    iny
    iny
    cpy #$0020
    bne @loc_C302C3
    sta ($16)
    inc z:$16
    inc z:$16
    bra @loc_C302DA
@loc_C302D7:
    sta a:$1E8A,y
@loc_C302DA:
    inx
    inx
    cpx z:$12
    bne @loc_C302B6
    lda z:$CA
    bne @loc_C302E7
    jmp @loc_C304C2
@loc_C302E7:
    stz z:$17
    sep #$20
    .a8
    ldx #$0000
@loc_C302EE:
    lda z:$CA,x
    beq @loc_C30333
    phx
    dec a
    rep #$20
    .a16
    and #$00FF
    pha
    asl a
    sta z:$EA
    pla
    clc
    adc z:$EA
    tax
    sep #$20
    .a8
    lda f:Sound_SamplePointers,x
    sta z:$14
    lda f:data_C33DFA,x
    sta z:$15
    lda f:data_C33DFB,x
    sta z:$16
    ldy z:$14
    stz z:$14
    stz z:$15
    lda [$14],y
    clc
    adc z:$17
    sta z:$17
    iny
    bne @loc_C30328
    inc z:$16
@loc_C30328:
    lda [$14],y
    adc z:$18
    sta z:$18
    plx
    inx
    inx
    bra @loc_C302EE
@loc_C30333:
    ldx #$0000
    rep #$20
    .a16
@loc_C30338:
    lda z:$28,x
    beq @loc_C30340
    inx
    inx
    bra @loc_C30338
@loc_C30340:
    lda z:$48,x
    clc
    adc z:$17
    bcs @loc_C3034E
    cmp z:$F1
    bcs @loc_C3034E
    jmp @loc_C30400
@loc_C3034E:
    ldx #$001E
@loc_C30351:
    lda z:$88,x
    bne @loc_C30359
    dex
    dex
    bne @loc_C30351
@loc_C30359:
    stx z:$24
    ldx #$0000
@loc_C3035E:
    lda z:$8A,x
    beq @loc_C30369
    inx
    inx
    cpx #$0020
    bne @loc_C3035E
@loc_C30369:
    cpx z:$24
    bne @loc_C30379
@loc_C3036D:
    stz z:$28,x
    inx
    inx
    cpx #$0020
    bne @loc_C3036D
    jmp @loc_C30400
@loc_C30379:
    sep #$20
    .a8
    lda #$07
    sta a:APUIO1
    stz z:$10
    ldy #$0000
    rep #$20
    .a16
@loc_C30387:
    lda a:$1E8A,y
    beq @loc_C30394
@loc_C3038C:
    iny
    iny
    cpy z:$24
    bne @loc_C30387
    bra @loc_C303F6
@loc_C30394:
    tyx
    bra @loc_C3039B
@loc_C30397:
    lda z:$8A,x
    bne @loc_C303A3
@loc_C3039B:
    inx
    inx
    cpx z:$24
    bne @loc_C30397
    bra @loc_C303F6
@loc_C303A3:
    stz z:$28,x
    stz z:$8A,x
    sta a:$1E28,y
    lda z:$48,x
    sta a:APUIO2
    sep #$20
    .a8
    lda z:$10
    sta a:APUIO0
@loc_C303B6:
    cmp a:APUIO0
    bne @loc_C303B6
    inc z:$10
    rep #$20
    .a16
    lda a:$1E48,y
    sta a:APUIO2
    sep #$20
    .a8
    lda z:$10
    sta a:APUIO0
@loc_C303CC:
    cmp a:APUIO0
    bne @loc_C303CC
    inc z:$10
    rep #$20
    .a16
    lda z:$6A,x
    sta a:APUIO2
    sta a:$1E6A,y
    clc
    adc a:$1E48,y
    sta a:$1E4A,y
    sep #$20
    .a8
    lda z:$10
    sta a:APUIO0
@loc_C303EB:
    cmp a:APUIO0
    bne @loc_C303EB
    inc z:$10
    rep #$20
    .a16
    bra @loc_C3038C
@loc_C303F6:
    tyx
@loc_C303F7:
    stz z:$28,x
    inx
    inx
    cpx #$0020
    bne @loc_C303F7
@loc_C30400:
    sep #$20
    .a8
    lda #$03
    sta a:APUIO1
    ldx #$0000
@loc_C3040A:
    lda z:$28,x
    beq @loc_C30412
    inx
    inx
    bra @loc_C3040A
@loc_C30412:
    stx z:$24
    lda z:$48,x
    sta a:APUIO2
    lda z:$49,x
    sta a:APUIO3
    lda #$00
    sta a:APUIO0
@loc_C30423:
    cmp a:APUIO0
    bne @loc_C30423
    inc a
    sta z:$10
    ldx #$0000
@loc_C3042E:
    sep #$20
    lda z:$CA,x
    bne @loc_C30437
    jmp @loc_C304C2
@loc_C30437:
    ldy z:$24
    sta a:$1E28,y
    phx
    dec a
    rep #$20
    .a16
    and #$00FF
    pha
    asl a
    sta z:$EA
    pla
    clc
    adc z:$EA
    tax
    sep #$20
    .a8
    lda f:Sound_SamplePointers,x
    sta z:$14
    lda f:data_C33DFA,x
    sta z:$15
    lda f:data_C33DFB,x
    sta z:$16
    ldy z:$14
    stz z:$14
    stz z:$15
    lda [$14],y
    xba
    iny
    bne @loc_C3046E
    inc z:$16
@loc_C3046E:
    lda [$14],y
    iny
    bne @loc_C30475
    inc z:$16
@loc_C30475:
    xba
    rep #$20
    .a16
    pha
    ldx z:$24
    sta z:$6A,x
    clc
    adc z:$48,x
    sta z:$4A,x
    inx
    inx
    stx z:$24
    plx
    sep #$20
    .a8
@loc_C30489:
    lda [$14],y
    sta a:APUIO1
    iny
    bne @loc_C30493
    inc z:$16
@loc_C30493:
    lda [$14],y
    sta a:APUIO2
    iny
    bne @loc_C3049D
    inc z:$16
@loc_C3049D:
    lda [$14],y
    sta a:APUIO3
    iny
    bne @loc_C304A7
    inc z:$16
@loc_C304A7:
    lda z:$10
    sta a:APUIO0
@loc_C304AC:
    cmp a:APUIO0
    bne @loc_C304AC
    inc z:$10
    bne @loc_C304B7
    inc z:$10
@loc_C304B7:
    dex
    dex
    dex
    bne @loc_C30489
    plx
    inx
    inx
    brl @loc_C3042E
@loc_C304C2:
    rep #$20
    .a16
    lda z:$AA
    bne @loc_C304CB
    jmp @loc_C30592
@loc_C304CB:
    lda #$1EAA
    sta z:$14
    lda #$1F00
    sta z:$16
    lda #$1F40
    sta z:$18
    lda #$1FC0
    sta z:$1A
@loc_C304DF:
    lda ($14)
    beq @loc_C30520
    inc z:$14
    inc z:$14
    ldy #$0000
@loc_C304EA:
    cmp a:$1E28,y
    beq @loc_C304F3
    iny
    iny
    bra @loc_C304EA
@loc_C304F3:
    dec a
    asl a
    tax
    lda f:Sound_SampleTuning,x
    sta ($16)
    inc z:$16
    inc z:$16
    lda a:$1E48,y
    sta ($18)
    inc z:$18
    inc z:$18
    clc
    adc f:Sound_SampleLoopOffsets,x
    sta ($18)
    inc z:$18
    inc z:$18
    lda f:Sound_SampleAdsr,x
    sta ($1A)
    inc z:$1A
    inc z:$1A
    bra @loc_C304DF
@loc_C30520:
    sep #$20
    .a8
    lda #$02
    sta a:APUIO1
    ldx #$1F00
    phx
    pld
    ldx #$1840
    stx a:APUIO2
    lda #$00
    ldx #$FFFE
    bra @loc_C3053E
@loc_C30539:
    ldy z:$00,x
    sty a:APUIO2
@loc_C3053E:
    sta a:APUIO0
@loc_C30541:
    cmp a:APUIO0
    bne @loc_C30541
    inc a
    inx
    inx
    cpx #$0040
    bne @loc_C30539
    ldx #$1980
    stx a:APUIO2
    lda #$00
    ldx #$FFFE
    bra @loc_C30560
@loc_C3055B:
    ldy z:$40,x
    sty a:APUIO2
@loc_C30560:
    sta a:APUIO0
@loc_C30563:
    cmp a:APUIO0
    bne @loc_C30563
    inc a
    inx
    inx
    cpx #$0080
    bne @loc_C3055B
    ldx #$18C0
    stx a:APUIO2
    lda #$00
    ldx #$FFFE
    bra @loc_C30582
@loc_C3057D:
    ldy z:$C0,x
    sty a:APUIO2
@loc_C30582:
    sta a:APUIO0
@loc_C30585:
    cmp a:APUIO0
    bne @loc_C30585
    inc a
    inx
    inx
    cpx #$0040
    bne @loc_C3057D
@loc_C30592:
    sep #$20
    lda #$00
    sta a:APUIO1
    sta a:APUIO0
    jmp sub_C3018D

sub_C3059F:
    sep #$20
    .a8
    xba
    lda z:$03
    sta a:APUIO3
    lda z:$02
    sta a:APUIO2
    lda z:$01
    sta a:APUIO1
    xba
@loc_C305B2:
    cmp a:APUIO0
    beq @loc_C305B2
    sta a:APUIO0
    cmp #$F0
    bcc @loc_C305D2
    cmp #$F2
    bcs @loc_C305D2
    xba
    lda z:$05
    bmi @loc_C305CD
    sta z:$09
    ldx z:$06
    stx z:$0A
@loc_C305CD:
    lda #$FF
    sta z:$05
    xba
@loc_C305D2:
    cmp a:APUIO0
    bne @loc_C305D2
    lda #$00
    sta a:APUIO0
    jmp sub_C3018D

sub_C305DF:
    php
    rep #$20
    .a16
    pha
    lda z:$15
    and #$FF80
    sec
    sbc z:$FA
    clc
    adc z:$15
    sta z:$15
    pla
    plp
    rts

sub_C305F3:
    rep #$20
    .a16
    and #$000F
    asl a
    asl a
    tax
    lda f:data_C306CA,x
    sta z:$02
    lda f:Sound_CommandMacros,x
    sta z:$00
    jmp loc_C30175

sub_C3060A:
    php
    sep #$20
    .a8
    lda #$00
    pha
    lda z:$02
    and #$0F
    asl a
    asl a
    pha
    plx
    lda f:Sound_EchoPresets,x
    sta a:APUIO2
    cmp z:$F0
    beq @loc_C30651
    sta z:$F0
    lda z:$F0
    bne @loc_C3062A
    inc a
@loc_C3062A:
    asl a
    asl a
    asl a
    eor #$FF
    inc a
    clc
    adc #$FA
    sta z:$F2
    txy
    .i16
    ldx #$0000
@loc_C30639:
    lda z:$4B,x
    cmp z:$F2
    bcs @loc_C30648
    inx
    inx
    cpx #$0020
    bne @loc_C30639
    bra @loc_C30650
@loc_C30648:
    stz z:$28,x
    inx
    cpx #$0020
    bne @loc_C30648
@loc_C30650:
    tyx
@loc_C30651:
    lda f:data_C30709,x
    sta a:APUIO3
    xba
    sta a:APUIO0
@loc_C3065C:
    cmp a:APUIO0
    bne @loc_C3065C
    inc a
    xba
    lda f:data_C3070A,x
    sta a:APUIO2
    lda f:data_C3070B,x
    sta a:APUIO3
    xba
    sta a:APUIO0
@loc_C30675:
    cmp a:APUIO0
    bne @loc_C30675
    inc a
    xba
    plp
    rts

sub_C3067E:
    php
    sep #$20
    .a8
    .i16
    ldx #$2C00
    stx a:APUIO2
    xba
    sta a:APUIO0
@loc_C3068B:
    cmp a:APUIO0
    bne @loc_C3068B
    inc a
    xba
    ldx #$0000
    lda f:Sound_SfxSequenceBlock
    sta z:$10
    lda f:data_C32138
    sta z:$11
@loc_C306A1:
    lda f:data_C32139,x
    sta a:APUIO2
    lda f:data_C3213A,x
    sta a:APUIO3
    inx
    inx
    xba
    sta a:APUIO0
@loc_C306B5:
    cmp a:APUIO0
    bne @loc_C306B5
    inc a
    bne @loc_C306BE
    inc a
@loc_C306BE:
    xba
    cpx z:$10
    bne @loc_C306A1
    lda #$00
    xba
    plp
    rts
