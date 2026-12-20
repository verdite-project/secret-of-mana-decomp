; module_e/module_e_c10000.s
; C1:0000-C1:100C
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export sub_C10010, sub_C10014, sub_C10018, sub_C10020, sub_C10024, sub_C10028, sub_C10030
.export sub_C10034, sub_C10038, sub_C10100, sub_C10111, sub_C10121, sub_C1012B, sub_C1014B
.export sub_C1015B, sub_C10169, sub_C10179, sub_C10187, sub_C10197, sub_C101AE, sub_C101C7
.export sub_C101DE, sub_C10213, sub_C1021B, sub_C1022E, sub_C10239, sub_C10285, sub_C1028D
.export sub_C102A0, sub_C102AB, sub_C102B7, sub_C102F8, sub_C1032E, sub_C10343, sub_C10358
.export sub_C10404, sub_C104D3, sub_C10502, sub_C1054A, sub_C1058B, sub_C105A5, sub_C105BA
.export sub_C105DA, sub_C105E4, sub_C105EE, sub_C105F8, sub_C10602, sub_C1060C, sub_C10616
.export sub_C10620, sub_C1062A, sub_C10633, sub_C1063C, sub_C10645, sub_C10655, sub_C10665
.export sub_C10675, sub_C10685, sub_C10695, sub_C106A5, sub_C106B5, sub_C106FD, sub_C10745
.export sub_C1078D, sub_C107D5, sub_C1081D, sub_C10865, sub_C10875, sub_C108AC, sub_C108BC
.export sub_C108F3, sub_C10903, sub_C1093A, sub_C1094A, sub_C10981, sub_C10991, sub_C109C8
.export sub_C10A01, sub_C10A11, sub_C10A4A, sub_C10A5A, sub_C10A93, sub_C10ADC, sub_C10AEC
.export sub_C10B23, sub_C10B33, sub_C10B6A, sub_C10B7A, sub_C10BB1, sub_C10BC1, sub_C10BF8
.export sub_C10C08, sub_C10C41, sub_C10C51, sub_C10C8A, sub_C10C9A, sub_C10CD3, sub_C10D20
.export sub_C10D63, sub_C10D7A, sub_C10DB1, sub_C10DC1, sub_C10DF8, sub_C10E08, sub_C10E3F
.export sub_C10E4F, sub_C10E86, sub_C10E96, sub_C10ECF, sub_C10EDF, sub_C10F18, sub_C10F28
.export sub_C10F61, sub_C10F71, sub_C10F90, sub_C10FAF, sub_C10FCE, sub_C10FED

    .byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $20, $40, $00, $6B

sub_C10010:
    jml Boot_Reset

sub_C10014:
    jsr Lz_Decompress
    rtl

sub_C10018:
    jml Boot_ResetToAlternate
    .byte $00, $00, $00, $00

sub_C10020:
    jsr Ai_Start
    rtl

sub_C10024:
    jsr Ai_CallReaction
    rtl

sub_C10028:
    jsr Ai_Run
    rtl
    .byte $FF, $FF, $FF, $FF

sub_C10030:
    jsr Fx_InitFieldEffect
    rtl

sub_C10034:
    jsr Fx_UpdateFieldEffect
    rtl

sub_C10038:
    jsr Fx_RunSpellEffect
    rtl
    .incbin "rom/C1003C.bin"

sub_C10085:
    jsr Ai_CommitCallDepth
    ply
    .a8
    lda #$00
    sta a:$0140,y
    lda #$00
    rts

sub_C10091:
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:$0144,y
    sta a:$0144,y
    lda #$0000
    rts

sub_C100A1:
    rep #$20
    .a16
    tyx
    inc a:$0144,x
    lda #$FFFF
    rts

sub_C100AB:
    rep #$20
    .a16
    lda a:$0144,y
    clc
    adc #$0002
    sta a:$0144,y
    lda #$FFFF
    rts

sub_C100BB:
    rep #$20
    .a16
    lda a:$0144,y
    clc
    adc #$0003
    sta a:$0144,y
    lda #$FFFF
    rts

sub_C100CB:
    rep #$20
    .a16
    lda a:$0144,y
    clc
    adc #$0004
    sta a:$0144,y
    lda #$FFFF
    rts

sub_C100DB:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:$0146,y
    and #$0F
    plp
    pld
    rts
    .byte $0B, $08, $C2, $20, $E2, $20, $B9

sub_C100F0:
    lsr z:$01
    lsr a
    lsr a
    lsr a
    lsr a
    plp
    pld
    rts
    .byte $0B, $08, $C2, $20, $E2, $20, $B9

sub_C10100:
    phy
    tyx
    lda a:$0180,y
    jsr Ai_Restart
    ply
    .a8
    lda #$00
    sta a:$0140,y
    lda #$00
    rts

sub_C10111:
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:$0144,y
    sta a:$0144,y
    lda #$0000
    rts

sub_C10121:
    rep #$20
    .a16
    tyx
    inc a:$0144,x
    lda #$FFFF
    rts

sub_C1012B:
    rep #$20
    .a16
    lda a:$0144,y
    clc
    adc #$0002
    sta a:$0144,y
    lda #$FFFF
    rts

sub_C1013B:
    rep #$20
    .a16
    lda a:$0144,y
    clc
    adc #$0003
    sta a:$0144,y
    lda #$FFFF
    rts

sub_C1014B:
    rep #$20
    .a16
    lda a:$0144,y
    clc
    adc #$0004
    sta a:$0144,y
    lda #$FFFF
    rts

sub_C1015B:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:$0146,y
    and #$0F
    plp
    pld
    rts

sub_C10169:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:$0146,y
    lsr a
    lsr a
    lsr a
    lsr a
    plp
    pld
    rts

sub_C10179:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:$0147,y
    and #$0F
    plp
    pld
    rts

sub_C10187:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:$0147,y
    lsr a
    lsr a
    lsr a
    lsr a
    plp
    pld
    rts

sub_C10197:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    and #$0F
    pha
    lda a:$0146,y
    and #$F0
    ora $01,s
    sta a:$0146,y
    pla
    plp
    pld
    rts

sub_C101AE:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    asl a
    asl a
    asl a
    asl a
    pha
    lda a:$0146,y
    and #$0F
    ora $01,s
    sta a:$0146,y
    pla
    plp
    pld
    rts

sub_C101C7:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    and #$0F
    pha
    lda a:$0147,y
    and #$F0
    ora $01,s
    sta a:$0147,y
    pla
    plp
    pld
    rts

sub_C101DE:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    asl a
    asl a
    asl a
    asl a
    pha
    lda a:$0147,y
    and #$0F
    ora $01,s
    sta a:$0147,y
    pla
    plp
    pld
    rts

sub_C101F7:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda f:Ai_Scripts,x
    bit #$80
    bne @loc_C10206
    inx
@loc_C10206:
    inx
    rep #$20
    .a16
    txa
    sta a:$0144,y
    lda #$FFFF
    plp
    pld
    rts

sub_C10213:
    ldx a:$0144,y
    inx
    jsr sub_C101F7
    rts

sub_C1021B:
    ldx a:$0144,y
    inx
    inx
    jsr sub_C101F7
    rts

sub_C10224:
    ldx a:$0144,y
    inx
    inx
    inx
    jsr sub_C101F7
    rts

sub_C1022E:
    ldx a:$0144,y
    inx
    inx
    inx
    inx
    jsr sub_C101F7
    rts

sub_C10239:
    ldx a:$0144,y
    inx
    inx
    inx
    inx
    inx
    jsr sub_C101F7
    rts

sub_C10245:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    lda f:Ai_Scripts,x
    sep #$20
    .a8
    bit #$80
    beq @loc_C10266
    bit #$40
    bne @loc_C10261
    and #$7F
    xba
    lda #$00
    bra @loc_C1026D
@loc_C10261:
    xba
    lda #$FF
    bra @loc_C1026D
@loc_C10266:
    inx
    bit #$40
    beq @loc_C1026D
    ora #$80
@loc_C1026D:
    xba
    rep #$20
    .a16
    inc a
    stx z:$01
    clc
    adc z:$01
    sta a:$0144,y
    lda #$FFFF
    sep #$20
    .a8
    sta $02,s
    pla
    pla
    plp
    pld
    rts

sub_C10285:
    ldx a:$0144,y
    inx
    jsr sub_C10245
    rts

sub_C1028D:
    ldx a:$0144,y
    inx
    inx
    jsr sub_C10245
    rts

sub_C10296:
    ldx a:$0144,y
    inx
    inx
    inx
    jsr sub_C10245
    rts

sub_C102A0:
    ldx a:$0144,y
    inx
    inx
    inx
    inx
    jsr sub_C10245
    rts

sub_C102AB:
    ldx a:$0144,y
    inx
    inx
    inx
    inx
    inx
    jsr sub_C10245
    rts

sub_C102B7:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    lda a:$014F,y
    asl a
    and #$00FF
    clc
    adc #$0150
    sta z:$01
    lda a:$0144,y
    tax
    clc
    adc #$0003
    sta ($01),y
    lda f:data_D04F16,x
    xba
    sta a:$0144,y
    sep #$20
    .a8
    lda a:$014F,y
    inc a
    cmp #$10
    bcs @loc_C102EE
    sta a:$014F,y
    lda #$FF
    bra @loc_C102F1
@loc_C102EE:
    jsr sub_C10100
@loc_C102F1:
    sta $02,s
    pla
    pla
    plp
    pld
    rts

sub_C102F8:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    lda a:$014F,y
    dec a
    cmp #$10
    bcs @loc_C10322
    sta a:$014F,y
    asl a
    rep #$20
    .a16
    and #$00FF
    clc
    adc #$0150
    sta z:$01
    lda ($01),y
    sta a:$0144,y
    lda #$FFFF
    bra @loc_C10325
@loc_C10322:
    jsr sub_C10100
@loc_C10325:
    sep #$20
    .a8
    sta $02,s
    pla
    pla
    plp
    pld
    rts

sub_C1032E:
    phd
    php
    rep #$20
    .a16
    lda a:joypadHeld+3,y
    and #$00FF
    eor #$FFFF
    inc a
    clc
    adc a:tsShadow,y
    plp
    pld
    rts

sub_C10343:
    phd
    php
    rep #$20
    .a16
    lda a:joypadHeld+3,x
    and #$00FF
    eor #$FFFF
    inc a
    clc
    adc a:tsShadow,x
    plp
    pld
    rts

sub_C10358:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda a:$0020,x
    sec
    sbc a:$0020,y
    beq @loc_C1036E
    bcs @loc_C10372
@loc_C1036E:
    eor #$FFFF
    inc a
@loc_C10372:
    bit #$FF00
    bne @loc_C103EC
    sta z:$01
    sep #$20
    .a8
    xba
    lda z:$01
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sta z:$03
    jsr sub_C1032E
    sta z:$01
    jsr sub_C10343
    sec
    sbc z:$01
    beq @loc_C1039B
    bcs @loc_C1039F
@loc_C1039B:
    eor #$FFFF
    inc a
@loc_C1039F:
    bit #$FF00
    bne @loc_C103EC
    sta z:$01
    sep #$20
    .a8
    xba
    lda z:$01
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    clc
    adc z:$03
    cmp #$2400
    beq @loc_C103C1
    bcs @loc_C103F6
@loc_C103C1:
    cmp #$1000
    beq @loc_C103C8
    bcs @loc_C103F1
@loc_C103C8:
    cmp #$0900
    beq @loc_C103CF
    bcs @loc_C103EC
@loc_C103CF:
    cmp #$0400
    beq @loc_C103D6
    bcs @loc_C103E7
@loc_C103D6:
    cmp #$0100
    beq @loc_C103DD
    bcs @loc_C103E2
@loc_C103DD:
    lda #$0001
    bra @loc_C103F9
@loc_C103E2:
    lda #$0002
    bra @loc_C103F9
@loc_C103E7:
    lda #$0004
    bra @loc_C103F9
@loc_C103EC:
    lda #$0008
    bra @loc_C103F9
@loc_C103F1:
    lda #$0010
    bra @loc_C103F9
@loc_C103F6:
    lda #$0030
@loc_C103F9:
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

sub_C10404:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$000E
    tcd
    tcs
    stz z:$0B
    lda a:$0020,x
    sec
    sbc a:$0020,y
    bcs @loc_C10425
    eor #$FFFF
    inc a
    pha
    lda #$0003
    sta z:$0B
    pla
@loc_C10425:
    bit #$FF00
    beq @loc_C1043A
    ora #$FF00
    eor #$FFFF
    inc a
    pha
    lda z:$0B
    eor #$0003
    sta z:$0B
    pla
@loc_C1043A:
    sta z:$01
    jsr sub_C1032E
    sta z:$0D
    jsr sub_C10343
    sec
    sbc z:$0D
    bcs @loc_C10456
    eor #$FFFF
    inc a
    pha
    lda z:$0B
    ora #$000C
    sta z:$0B
    pla
@loc_C10456:
    bit #$FF00
    beq @loc_C1046B
    ora #$FF00
    eor #$FFFF
    inc a
    pha
    lda z:$0B
    eor #$000C
    sta z:$0B
    pla
@loc_C1046B:
    cmp z:$01
    beq @loc_C10471
    bcs @loc_C10480
@loc_C10471:
    sta z:$05
    lda z:$01
    sta z:$03
    lda #$0003
    sta z:$09
    sta z:$07
    bra @loc_C1048D
@loc_C10480:
    sta z:$03
    lda z:$01
    sta z:$05
    lda #$000C
    sta z:$09
    sta z:$07
@loc_C1048D:
    lda z:$03
    sec
    sbc z:$05
    lsr a
    sta z:$01
    lsr a
    clc
    adc z:$01
    cmp z:$05
    bcs @loc_C104A2
    lda #$000F
    sta z:$09
@loc_C104A2:
    sep #$20
    .a8
    lda #$05
    eor z:$0B
    and z:$07
    sta z:$01
    lda z:$05
    and #$F0
    ora z:$01
    xba
    lda #$05
    eor z:$0B
    and z:$09
    sta z:$01
    lda #$05
    eor z:$0B
    asl a
    asl a
    asl a
    asl a
    ora z:$01
    rep #$20
    .a16
    sta $0D,s
    tsc
    clc
    adc #$000C
    tcs
    pla
    plp
    pld
    rts

sub_C104D3:
    phd
    php
    rep #$30
    .a16
    .i16
    and #$0003
    tax
    lda f:controllerCharMask,x
    and #$0007
    tax
    phy
    jsr Ai_HighestSetBit
    ply
    ldx #$0000
    sep #$20
    .a8
    cmp #$FF
    beq @loc_C104FF
    rep #$20
    .a16
    and #$0003
    xba
    asl a
    clc
    adc #$E000
    tax
    sep #$20
    .a8
@loc_C104FF:
    plp
    pld
    rts

sub_C10502:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:$0010,y
    beq @loc_C10519
    cmp #$01
    beq @loc_C1051D
    cmp #$02
    beq @loc_C10521
    lda #$02
    bra @loc_C10523
@loc_C10519:
    lda #$08
    bra @loc_C10523
@loc_C1051D:
    lda #$04
    bra @loc_C10523
@loc_C10521:
    lda #$01
@loc_C10523:
    plp
    pld
    rts

sub_C10526:
    lda a:$0000,x
    .a8
    cmp #$01
    bne @loc_C10549
    rep #$20
    .a16
    lda a:$0020,x
    cmp #$0100
    bcs @loc_C10545
    jsr sub_C10343
    cmp #$00E0
    bcs @loc_C10545
    sep #$20
    .a8
    and #$00
    bra @loc_C10549
@loc_C10545:
    sep #$20
    ora #$FF
@loc_C10549:
    rts

sub_C1054A:
    lda a:$0000,x
    .a8
    cmp #$01
    bne @loc_C1057D
    rep #$20
    .a16
    phx
    tya
    cmp $01,s
    beq @loc_C10578
    plx
    lda a:$0020,x
    cmp #$0100
    bcs @loc_C10579
    jsr sub_C10343
    cmp #$00E0
    bcs @loc_C10579
    lda a:$0190,x
    and #$8460
    bne @loc_C10579
    sep #$20
    .a8
    and #$00
    bra @loc_C1057D
@loc_C10578:
    plx
@loc_C10579:
    sep #$20
    ora #$FF
@loc_C1057D:
    rts

sub_C1057E:
    jsr sub_C10526
    bne @loc_C10589
    lda a:$0180,x
    .a8
    cmp #$80
    rts
@loc_C10589:
    sec
    rts

sub_C1058B:
    jsr sub_C1054A
    bne @loc_C10596
    lda a:$0180,x
    .a8
    cmp #$80
    rts
@loc_C10596:
    sec
    rts

sub_C10598:
    jsr sub_C1054A
    bne @loc_C105A3
    lda a:$0180,x
    .a8
    cmp #$83
    rts
@loc_C105A3:
    clc
    rts

sub_C105A5:
    lda a:$01AC,y
    .a8
    cmp #$FF
    beq @loc_C105B7
    asl a
    clc
    adc #$E0
    xba
    lda #$00
    tax
    jmp sub_C10526
@loc_C105B7:
    ora #$FF
    rts

sub_C105BA:
    lda a:$01AD,y
    .a8
    cmp #$FF
    beq @loc_C105CC
    asl a
    clc
    adc #$E0
    xba
    lda #$00
    tax
    jmp sub_C10526
@loc_C105CC:
    ora #$FF
    rts

sub_C105CF:
    rep #$20
    .a16
    txa
    sep #$20
    .a8
    xba
    sec
    sbc #$E0
    lsr a
    rts

sub_C105DA:
    jsr sub_C1015B
    inc a
    jsr sub_C10197
    jmp sub_C10121

sub_C105E4:
    jsr sub_C10169
    inc a
    jsr sub_C101AE
    jmp sub_C10121

sub_C105EE:
    jsr sub_C10179
    inc a
    jsr sub_C101C7
    jmp sub_C10121

sub_C105F8:
    jsr sub_C10187
    inc a
    jsr sub_C101DE
    jmp sub_C10121

sub_C10602:
    jsr sub_C1015B
    dec a
    jsr sub_C10197
    jmp sub_C10121

sub_C1060C:
    jsr sub_C10169
    dec a
    jsr sub_C101AE
    jmp sub_C10121

sub_C10616:
    jsr sub_C10179
    dec a
    jsr sub_C101C7
    jmp sub_C10121

sub_C10620:
    jsr sub_C10187
    dec a
    jsr sub_C101DE
    jmp sub_C10121

sub_C1062A:
    jsr sub_C1015B
    jsr sub_C101AE
    jmp sub_C10121

sub_C10633:
    jsr sub_C1015B
    jsr sub_C101C7
    jmp sub_C10121

sub_C1063C:
    jsr sub_C1015B
    jsr sub_C101DE
    jmp sub_C10121

sub_C10645:
    jsr sub_C1015B
    .a8
    cmp #$00
    bne @loc_C10651
    jsr sub_C10213
    bra @loc_C10654
@loc_C10651:
    jsr sub_C10285
@loc_C10654:
    rts

sub_C10655:
    jsr sub_C10169
    .a8
    cmp #$00
    bne @loc_C10661
    jsr sub_C10213
    bra @loc_C10664
@loc_C10661:
    jsr sub_C10285
@loc_C10664:
    rts

sub_C10665:
    jsr sub_C10179
    .a8
    cmp #$00
    bne @loc_C10671
    jsr sub_C10213
    bra @loc_C10674
@loc_C10671:
    jsr sub_C10285
@loc_C10674:
    rts

sub_C10675:
    jsr sub_C10187
    .a8
    cmp #$00
    bne @loc_C10681
    jsr sub_C10213
    bra @loc_C10684
@loc_C10681:
    jsr sub_C10285
@loc_C10684:
    rts

sub_C10685:
    jsr sub_C1015B
    .a8
    cmp #$00
    beq @loc_C10691
    jsr sub_C10213
    bra @loc_C10694
@loc_C10691:
    jsr sub_C10285
@loc_C10694:
    rts

sub_C10695:
    jsr sub_C10169
    .a8
    cmp #$00
    beq @loc_C106A1
    jsr sub_C10213
    bra @loc_C106A4
@loc_C106A1:
    jsr sub_C10285
@loc_C106A4:
    rts

sub_C106A5:
    jsr sub_C10179
    .a8
    cmp #$00
    beq @loc_C106B1
    jsr sub_C10213
    bra @loc_C106B4
@loc_C106B1:
    jsr sub_C10285
@loc_C106B4:
    rts

sub_C106B5:
    jsr sub_C10187
    .a8
    cmp #$00
    beq @loc_C106C1
    jsr sub_C10213
    bra @loc_C106C4
@loc_C106C1:
    jsr sub_C10285
@loc_C106C4:
    rts

sub_C106C5:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E000
@loc_C106D5:
    jsr sub_C1054A
    bne @loc_C106E2
    jsr sub_C10404
    xba
    bit #$F3
    beq @loc_C106F4
@loc_C106E2:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C106D5
    lda #$FF
    bra @loc_C106F7
@loc_C106F4:
    jsr sub_C105CF
@loc_C106F7:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C106FD:
    jsr sub_C106C5
    .a8
    cmp #$FF
    bne @loc_C10709
    jsr sub_C10285
    bra @loc_C1070C
@loc_C10709:
    jsr sub_C10213
@loc_C1070C:
    rts

sub_C1070D:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E000
@loc_C1071D:
    jsr sub_C1054A
    bne @loc_C1072A
    jsr sub_C10404
    xba
    bit #$FC
    beq @loc_C1073C
@loc_C1072A:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C1071D
    lda #$FF
    bra @loc_C1073F
@loc_C1073C:
    jsr sub_C105CF
@loc_C1073F:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10745:
    jsr sub_C1070D
    .a8
    cmp #$FF
    bne @loc_C10751
    jsr sub_C10285
    bra @loc_C10754
@loc_C10751:
    jsr sub_C10213
@loc_C10754:
    rts

sub_C10755:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E006
@loc_C10765:
    jsr sub_C1058B
    bcs @loc_C10772
    jsr sub_C10404
    xba
    bit #$F3
    beq @loc_C10784
@loc_C10772:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10765
    lda #$FF
    bra @loc_C10787
@loc_C10784:
    jsr sub_C105CF
@loc_C10787:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C1078D:
    jsr sub_C10755
    .a8
    cmp #$FF
    bne @loc_C10799
    jsr sub_C10285
    bra @loc_C1079C
@loc_C10799:
    jsr sub_C10213
@loc_C1079C:
    rts

sub_C1079D:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E006
@loc_C107AD:
    jsr sub_C1058B
    bcs @loc_C107BA
    jsr sub_C10404
    xba
    bit #$FC
    beq @loc_C107CC
@loc_C107BA:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C107AD
    lda #$FF
    bra @loc_C107CF
@loc_C107CC:
    jsr sub_C105CF
@loc_C107CF:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C107D5:
    jsr sub_C1079D
    .a8
    cmp #$FF
    bne @loc_C107E1
    jsr sub_C10285
    bra @loc_C107E4
@loc_C107E1:
    jsr sub_C10213
@loc_C107E4:
    rts

sub_C107E5:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #$E000
@loc_C107F5:
    jsr sub_C10598
    bcc @loc_C10802
    jsr sub_C10404
    xba
    bit #$F3
    beq @loc_C10814
@loc_C10802:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C107F5
    lda #$FF
    bra @loc_C10817
@loc_C10814:
    jsr sub_C105CF
@loc_C10817:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C1081D:
    jsr sub_C107E5
    .a8
    cmp #$FF
    bne @loc_C10829
    jsr sub_C10285
    bra @loc_C1082C
@loc_C10829:
    jsr sub_C10213
@loc_C1082C:
    rts

sub_C1082D:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #$E000
@loc_C1083D:
    jsr sub_C10598
    bcc @loc_C1084A
    jsr sub_C10404
    xba
    bit #$FC
    beq @loc_C1085C
@loc_C1084A:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C1083D
    lda #$FF
    bra @loc_C1085F
@loc_C1085C:
    jsr sub_C105CF
@loc_C1085F:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10865:
    jsr sub_C1082D
    .a8
    cmp #$FF
    bne @loc_C10871
    jsr sub_C10285
    bra @loc_C10874
@loc_C10871:
    jsr sub_C10213
@loc_C10874:
    rts

sub_C10875:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E000
@loc_C10885:
    jsr sub_C1054A
    bne @loc_C10891
    jsr sub_C10358
    cmp #$01
    beq @loc_C108A3
@loc_C10891:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10885
    lda #$FF
    bra @loc_C108A6
@loc_C108A3:
    jsr sub_C105CF
@loc_C108A6:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C108AC:
    jsr sub_C10875
    .a8
    cmp #$FF
    bne @loc_C108B8
    jsr sub_C10285
    bra @loc_C108BB
@loc_C108B8:
    jsr sub_C10213
@loc_C108BB:
    rts

sub_C108BC:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E000
@loc_C108CC:
    jsr sub_C1054A
    bne @loc_C108D8
    jsr sub_C10358
    cmp #$02
    beq @loc_C108EA
@loc_C108D8:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C108CC
    lda #$FF
    bra @loc_C108ED
@loc_C108EA:
    jsr sub_C105CF
@loc_C108ED:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C108F3:
    jsr sub_C108BC
    .a8
    cmp #$FF
    bne @loc_C108FF
    jsr sub_C10285
    bra @loc_C10902
@loc_C108FF:
    jsr sub_C10213
@loc_C10902:
    rts

sub_C10903:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E000
@loc_C10913:
    jsr sub_C1054A
    bne @loc_C1091F
    jsr sub_C10358
    cmp #$04
    beq @loc_C10931
@loc_C1091F:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10913
    lda #$FF
    bra @loc_C10934
@loc_C10931:
    jsr sub_C105CF
@loc_C10934:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C1093A:
    jsr sub_C10903
    .a8
    cmp #$FF
    bne @loc_C10946
    jsr sub_C10285
    bra @loc_C10949
@loc_C10946:
    jsr sub_C10213
@loc_C10949:
    rts

sub_C1094A:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E000
@loc_C1095A:
    jsr sub_C1054A
    bne @loc_C10966
    jsr sub_C10358
    cmp #$08
    beq @loc_C10978
@loc_C10966:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C1095A
    lda #$FF
    bra @loc_C1097B
@loc_C10978:
    jsr sub_C105CF
@loc_C1097B:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10981:
    jsr sub_C1094A
    .a8
    cmp #$FF
    bne @loc_C1098D
    jsr sub_C10285
    bra @loc_C10990
@loc_C1098D:
    jsr sub_C10213
@loc_C10990:
    rts

sub_C10991:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E000
@loc_C109A1:
    jsr sub_C1054A
    bne @loc_C109AD
    jsr sub_C10358
    bit #$10
    bne @loc_C109BF
@loc_C109AD:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C109A1
    lda #$FF
    bra @loc_C109C2
@loc_C109BF:
    jsr sub_C105CF
@loc_C109C2:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C109C8:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E000
@loc_C109D8:
    jsr sub_C1054A
    bne @loc_C109E6
    jsr sub_C10358
    cmp #$02
    beq @loc_C109F8
    bcc @loc_C109F8
@loc_C109E6:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C109D8
    lda #$FF
    bra @loc_C109FB
@loc_C109F8:
    jsr sub_C105CF
@loc_C109FB:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10A01:
    jsr sub_C109C8
    .a8
    cmp #$FF
    bne @loc_C10A0D
    jsr sub_C10285
    bra @loc_C10A10
@loc_C10A0D:
    jsr sub_C10213
@loc_C10A10:
    rts

sub_C10A11:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E000
@loc_C10A21:
    jsr sub_C1054A
    bne @loc_C10A2F
    jsr sub_C10358
    cmp #$04
    beq @loc_C10A41
    bcc @loc_C10A41
@loc_C10A2F:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10A21
    lda #$FF
    bra @loc_C10A44
@loc_C10A41:
    jsr sub_C105CF
@loc_C10A44:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10A4A:
    jsr sub_C10A11
    .a8
    cmp #$FF
    bne @loc_C10A56
    jsr sub_C10285
    bra @loc_C10A59
@loc_C10A56:
    jsr sub_C10213
@loc_C10A59:
    rts

sub_C10A5A:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E000
@loc_C10A6A:
    jsr sub_C1054A
    bne @loc_C10A78
    jsr sub_C10358
    cmp #$08
    beq @loc_C10A8A
    bcc @loc_C10A8A
@loc_C10A78:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10A6A
    lda #$FF
    bra @loc_C10A8D
@loc_C10A8A:
    jsr sub_C105CF
@loc_C10A8D:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10A93:
    jsr sub_C10A5A
    .a8
    cmp #$FF
    bne @loc_C10A9F
    jsr sub_C10285
    bra @loc_C10AA2
@loc_C10A9F:
    jsr sub_C10213
@loc_C10AA2:
    rts

sub_C10AA3:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E000
@loc_C10AB3:
    jsr sub_C1054A
    bne @loc_C10AC1
    jsr sub_C10358
    cmp #$30
    beq @loc_C10AD3
    bcc @loc_C10AD3
@loc_C10AC1:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10AB3
    lda #$FF
    bra @loc_C10AD6
@loc_C10AD3:
    jsr sub_C105CF
@loc_C10AD6:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10ADC:
    jsr sub_C10AA3
    .a8
    cmp #$FF
    bne @loc_C10AE8
    jsr sub_C10285
    bra @loc_C10AEB
@loc_C10AE8:
    jsr sub_C10213
@loc_C10AEB:
    rts

sub_C10AEC:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E600
@loc_C10AFC:
    jsr sub_C1058B
    bcs @loc_C10B08
    jsr sub_C10358
    cmp #$01
    beq @loc_C10B1A
@loc_C10B08:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10AFC
    lda #$FF
    bra @loc_C10B1D
@loc_C10B1A:
    jsr sub_C105CF
@loc_C10B1D:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10B23:
    jsr sub_C10AEC
    .a8
    cmp #$FF
    bne @loc_C10B2F
    jsr sub_C10285
    bra @loc_C10B32
@loc_C10B2F:
    jsr sub_C10213
@loc_C10B32:
    rts

sub_C10B33:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E600
@loc_C10B43:
    jsr sub_C1058B
    bcs @loc_C10B4F
    jsr sub_C10358
    cmp #$02
    beq @loc_C10B61
@loc_C10B4F:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10B43
    lda #$FF
    bra @loc_C10B64
@loc_C10B61:
    jsr sub_C105CF
@loc_C10B64:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10B6A:
    jsr sub_C10B33
    .a8
    cmp #$FF
    bne @loc_C10B76
    jsr sub_C10285
    bra @loc_C10B79
@loc_C10B76:
    jsr sub_C10213
@loc_C10B79:
    rts

sub_C10B7A:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E600
@loc_C10B8A:
    jsr sub_C1058B
    bcs @loc_C10B96
    jsr sub_C10358
    cmp #$04
    beq @loc_C10BA8
@loc_C10B96:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10B8A
    lda #$FF
    bra @loc_C10BAB
@loc_C10BA8:
    jsr sub_C105CF
@loc_C10BAB:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10BB1:
    jsr sub_C10B7A
    .a8
    cmp #$FF
    bne @loc_C10BBD
    jsr sub_C10285
    bra @loc_C10BC0
@loc_C10BBD:
    jsr sub_C10213
@loc_C10BC0:
    rts

sub_C10BC1:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E600
@loc_C10BD1:
    jsr sub_C1058B
    bcs @loc_C10BDD
    jsr sub_C10358
    cmp #$08
    beq @loc_C10BEF
@loc_C10BDD:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10BD1
    lda #$FF
    bra @loc_C10BF2
@loc_C10BEF:
    jsr sub_C105CF
@loc_C10BF2:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10BF8:
    jsr sub_C10BC1
    .a8
    cmp #$FF
    bne @loc_C10C04
    jsr sub_C10285
    bra @loc_C10C07
@loc_C10C04:
    jsr sub_C10213
@loc_C10C07:
    rts

sub_C10C08:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E600
@loc_C10C18:
    jsr sub_C1058B
    bcs @loc_C10C26
    jsr sub_C10358
    cmp #$02
    beq @loc_C10C38
    bcc @loc_C10C38
@loc_C10C26:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10C18
    lda #$FF
    bra @loc_C10C3B
@loc_C10C38:
    jsr sub_C105CF
@loc_C10C3B:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10C41:
    jsr sub_C10C08
    .a8
    cmp #$FF
    bne @loc_C10C4D
    jsr sub_C10285
    bra @loc_C10C50
@loc_C10C4D:
    jsr sub_C10213
@loc_C10C50:
    rts

sub_C10C51:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E600
@loc_C10C61:
    jsr sub_C1058B
    bcs @loc_C10C6F
    jsr sub_C10358
    cmp #$04
    beq @loc_C10C81
    bcc @loc_C10C81
@loc_C10C6F:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10C61
    lda #$FF
    bra @loc_C10C84
@loc_C10C81:
    jsr sub_C105CF
@loc_C10C84:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10C8A:
    jsr sub_C10C51
    .a8
    cmp #$FF
    bne @loc_C10C96
    jsr sub_C10285
    bra @loc_C10C99
@loc_C10C96:
    jsr sub_C10213
@loc_C10C99:
    rts

sub_C10C9A:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E600
@loc_C10CAA:
    jsr sub_C1058B
    bcs @loc_C10CB8
    jsr sub_C10358
    cmp #$08
    beq @loc_C10CCA
    bcc @loc_C10CCA
@loc_C10CB8:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10CAA
    lda #$FF
    bra @loc_C10CCD
@loc_C10CCA:
    jsr sub_C105CF
@loc_C10CCD:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10CD3:
    jsr sub_C10C9A
    .a8
    cmp #$FF
    bne @loc_C10CDF
    jsr sub_C10285
    bra @loc_C10CE2
@loc_C10CDF:
    jsr sub_C10213
@loc_C10CE2:
    rts

sub_C10CE3:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    .i16
    ldx #$E600
@loc_C10CF3:
    jsr sub_C1058B
    bcs @loc_C10D05
    jsr sub_C10358
    cmp #$20
    bmi @loc_C10D03
    bvs @loc_C10D17
    bra @loc_C10D05
@loc_C10D03:
    bvc @loc_C10D17
@loc_C10D05:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10CF3
    lda #$FF
    bra @loc_C10D1A
@loc_C10D17:
    jsr sub_C105CF
@loc_C10D1A:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10D20:
    jsr sub_C10CE3
    .a8
    cmp #$FF
    bne @loc_C10D2C
    jsr sub_C10285
    bra @loc_C10D32
@loc_C10D2C:
    sta a:$01AC,y
    jsr sub_C10213
@loc_C10D32:
    rts

sub_C10D33:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    lda #$03
    sta z:$01
    stz z:$02
    .i16
    ldx #$E600
@loc_C10D45:
    jsr sub_C10526
    bne @loc_C10D4C
    inc z:$02
@loc_C10D4C:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10D45
    lda z:$02
    sta $02,s
    pla
    pla
    plp
    pld
    rts

sub_C10D63:
    jsr sub_C10D33
    ldx a:$0144,y
    cmp f:data_D04F16,x
    beq @loc_C10D76
    bcc @loc_C10D76
    jsr sub_C1028D
    bra @loc_C10D79
@loc_C10D76:
    jsr sub_C1021B
@loc_C10D79:
    rts

sub_C10D7A:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #$E000
@loc_C10D8A:
    jsr sub_C10598
    bcc @loc_C10D96
    jsr sub_C10358
    cmp #$01
    beq @loc_C10DA8
@loc_C10D96:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10D8A
    lda #$FF
    bra @loc_C10DAB
@loc_C10DA8:
    jsr sub_C105CF
@loc_C10DAB:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10DB1:
    jsr sub_C10D7A
    .a8
    cmp #$FF
    bne @loc_C10DBD
    jsr sub_C10285
    bra @loc_C10DC0
@loc_C10DBD:
    jsr sub_C10213
@loc_C10DC0:
    rts

sub_C10DC1:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #$E000
@loc_C10DD1:
    jsr sub_C10598
    bcc @loc_C10DDD
    jsr sub_C10358
    cmp #$02
    beq @loc_C10DEF
@loc_C10DDD:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10DD1
    lda #$FF
    bra @loc_C10DF2
@loc_C10DEF:
    jsr sub_C105CF
@loc_C10DF2:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10DF8:
    jsr sub_C10DC1
    .a8
    cmp #$FF
    bne @loc_C10E04
    jsr sub_C10285
    bra @loc_C10E07
@loc_C10E04:
    jsr sub_C10213
@loc_C10E07:
    rts

sub_C10E08:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #$E000
@loc_C10E18:
    jsr sub_C10598
    bcc @loc_C10E24
    jsr sub_C10358
    cmp #$04
    beq @loc_C10E36
@loc_C10E24:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10E18
    lda #$FF
    bra @loc_C10E39
@loc_C10E36:
    jsr sub_C105CF
@loc_C10E39:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10E3F:
    jsr sub_C10E08
    .a8
    cmp #$FF
    bne @loc_C10E4B
    jsr sub_C10285
    bra @loc_C10E4E
@loc_C10E4B:
    jsr sub_C10213
@loc_C10E4E:
    rts

sub_C10E4F:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #$E000
@loc_C10E5F:
    jsr sub_C10598
    bcc @loc_C10E6B
    jsr sub_C10358
    cmp #$08
    beq @loc_C10E7D
@loc_C10E6B:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10E5F
    lda #$FF
    bra @loc_C10E80
@loc_C10E7D:
    jsr sub_C105CF
@loc_C10E80:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10E86:
    jsr sub_C10E4F
    .a8
    cmp #$FF
    bne @loc_C10E92
    jsr sub_C10285
    bra @loc_C10E95
@loc_C10E92:
    jsr sub_C10213
@loc_C10E95:
    rts

sub_C10E96:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #$E000
@loc_C10EA6:
    jsr sub_C10598
    bcc @loc_C10EB4
    jsr sub_C10358
    cmp #$02
    beq @loc_C10EC6
    bcc @loc_C10EC6
@loc_C10EB4:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10EA6
    lda #$FF
    bra @loc_C10EC9
@loc_C10EC6:
    jsr sub_C105CF
@loc_C10EC9:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10ECF:
    jsr sub_C10E96
    .a8
    cmp #$FF
    bne @loc_C10EDB
    jsr sub_C10285
    bra @loc_C10EDE
@loc_C10EDB:
    jsr sub_C10213
@loc_C10EDE:
    rts

sub_C10EDF:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #$E000
@loc_C10EEF:
    jsr sub_C10598
    bcc @loc_C10EFD
    jsr sub_C10358
    cmp #$04
    beq @loc_C10F0F
    bcc @loc_C10F0F
@loc_C10EFD:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10EEF
    lda #$FF
    bra @loc_C10F12
@loc_C10F0F:
    jsr sub_C105CF
@loc_C10F12:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10F18:
    jsr sub_C10EDF
    .a8
    cmp #$FF
    bne @loc_C10F24
    jsr sub_C10285
    bra @loc_C10F27
@loc_C10F24:
    jsr sub_C10213
@loc_C10F27:
    rts

sub_C10F28:
    phd
    php
    rep #$20
    .a16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0C
    sta z:$01
    .i16
    ldx #$E000
@loc_C10F38:
    jsr sub_C10598
    bcc @loc_C10F46
    jsr sub_C10358
    cmp #$08
    beq @loc_C10F58
    bcc @loc_C10F58
@loc_C10F46:
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_C10F38
    lda #$FF
    bra @loc_C10F5B
@loc_C10F58:
    jsr sub_C105CF
@loc_C10F5B:
    sta $01,s
    pla
    plp
    pld
    rts

sub_C10F61:
    jsr sub_C10F28
    .a8
    cmp #$FF
    bne @loc_C10F6D
    jsr sub_C10285
    bra @loc_C10F70
@loc_C10F6D:
    jsr sub_C10213
@loc_C10F70:
    rts

sub_C10F71:
    jsr sub_C105A5
    bne @loc_C10F87
    jsr sub_C10404
    xba
    .a8
    bit #$F3
    bne @loc_C10F87
    jsr sub_C10358
    cmp #$08
    beq @loc_C10F8C
    bcc @loc_C10F8C
@loc_C10F87:
    jsr sub_C10285
    bra @loc_C10F8F
@loc_C10F8C:
    jsr sub_C10213
@loc_C10F8F:
    rts

sub_C10F90:
    jsr sub_C105A5
    bne @loc_C10FA6
    jsr sub_C10404
    xba
    .a8
    bit #$F3
    bne @loc_C10FA6
    jsr sub_C10358
    cmp #$04
    beq @loc_C10FAB
    bcc @loc_C10FAB
@loc_C10FA6:
    jsr sub_C10285
    bra @loc_C10FAE
@loc_C10FAB:
    jsr sub_C10213
@loc_C10FAE:
    rts

sub_C10FAF:
    jsr sub_C105A5
    bne @loc_C10FC5
    jsr sub_C10404
    xba
    .a8
    bit #$F3
    bne @loc_C10FC5
    jsr sub_C10358
    cmp #$30
    beq @loc_C10FCA
    bcc @loc_C10FCA
@loc_C10FC5:
    jsr sub_C10285
    bra @loc_C10FCD
@loc_C10FCA:
    jsr sub_C10213
@loc_C10FCD:
    rts

sub_C10FCE:
    jsr sub_C105A5
    bne @loc_C10FE4
    jsr sub_C10404
    xba
    .a8
    bit #$FC
    bne @loc_C10FE4
    jsr sub_C10358
    cmp #$08
    beq @loc_C10FE9
    bcc @loc_C10FE9
@loc_C10FE4:
    jsr sub_C10285
    bra @loc_C10FEC
@loc_C10FE9:
    jsr sub_C10213
@loc_C10FEC:
    rts

sub_C10FED:
    jsr sub_C105A5
    bne @loc_C11003
    jsr sub_C10404
    xba
    .a8
    bit #$FC
    bne @loc_C11003
    jsr sub_C10358
    cmp #$04
    beq @loc_C11008
    bcc @loc_C11008
@loc_C11003:
    jsr sub_C10285
    bra @loc_C1100B
@loc_C11008:
    jsr sub_C10213
@loc_C1100B:
    rts
