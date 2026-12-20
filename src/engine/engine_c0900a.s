; engine/engine_c0900a.s
; C0:900A-C0:A462  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export sub_C0900A, sub_C0908B, sub_C092E8, sub_C09332, sub_C09368, sub_C0939F, sub_C093B9
.export sub_C09550, sub_C095A0, sub_C0983A, sub_C09840, sub_C09985, sub_C09996, sub_C09A06
.export sub_C09AB8, sub_C09CEF, sub_C09D67, sub_C09D78

sub_C0900A:
    rep #$20
    .a16
    lda z:$84
    sta z:$00
    lda z:$F7
    lsr a
    lda z:$88
    bcc @loc_C0901B
    sta z:$00
    lda z:$84
@loc_C0901B:
    sta z:$02
    stz z:$04
@loc_C0901F:
    lda z:$00
    cmp #$0100
    bcs @loc_C0902D
    lda z:$02
    cmp #$0100
    bcc @loc_C09033
@loc_C0902D:
    lsr z:$00
    lsr z:$02
    bra @loc_C0901F
@loc_C09033:
    lda z:$00
    cmp z:$02
    bcc @loc_C09043
    pha
    lda z:$02
    sta z:$00
    pla
    sta z:$02
    dec z:$04
@loc_C09043:
    lda z:$00
    asl a
    asl a
    asl a
    asl a
    sta a:WRDIVL
    sep #$20
    .a8
    lda z:$02
    sta a:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDDIVL
    cmp #$11
    bcc @loc_C09064
    lda #$10
@loc_C09064:
    sep #$10
    .i8
    tax
    lda f:data_C0907A,x
    bit z:$04
    bpl @loc_C09071
    eor #$FF
@loc_C09071:
    sta z:$96
    sta z:$F6
    lda z:$F7
    sta z:$97
    rts

data_C0907A:
    .incbin "rom/C0907A.bin"

sub_C0908B:
    rep #$20
    .a16
    lda z:$F6
    jsr sub_C09368
    jsr sub_C09332
    sep #$30
    .a8
    .i8
    bit z:$F2
    bpl @loc_C0909E
    jmp sub_C0929C
@loc_C0909E:
    lda #$00
    sta a:WRDIVL
    lda #$0F
    sta a:WRDIVH
    lda z:$F8
    lsr a
    lsr a
    sta a:WRDIVB
    stz z:$06
    lda z:$FC
    sec
    sbc #$28
    sta z:$07
    lda z:$FD
    and #$03
    sbc #$01
    sta z:$08
    lda a:RDDIVL
    sta z:$04
    lda a:RDDIVH
    sta z:$05
    lda z:$F8
    lsr a
    lsr a
    stz a:WRDIVL
    sta a:WRDIVH
    inc a
    sta z:$00
    sta a:WRDIVB
    sec
    sbc #$18
    bcs @loc_C090E1
    lda #$00
@loc_C090E1:
    sta z:$10
    ldy #$00
    ldx #$02
    lda #$04
    bit z:$60
    rep #$20
    .a16
    bne @loc_C090F2
    jmp sub_C091C7
@loc_C090F2:
    jsr sub_C090FA
    ldx #$80
    stx z:$60
    rts

sub_C090FA:
    lda z:$07
    sta a:$1300
@loc_C090FF:
    lda z:$04
    adc z:$06
    sta z:$06
    bcc @loc_C09109
    inc z:$08
@loc_C09109:
    lda z:$07
    sta a:$1300,x
    ldy a:RDDIVL
    sty a:WRMPYA
    ldy z:$35
    sty a:WRMPYB
    inc z:$00
    ldy z:$34
    lda a:RDMPYL
    sty a:WRMPYB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:$4B
    bpl @loc_C09130
    .a16
    eor #$FFFF
@loc_C09130:
    sta a:$1000,x
    lda a:RDMPYL
    ldy z:$00
    sty a:WRDIVB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:$4B
    bvc @loc_C09154
    sta a:$1100,x
    eor #$FFFF
    sta a:$1200,x
    inx
    inx
    bne @loc_C090FF
    beq @loc_C09161
@loc_C09154:
    sta a:$1200,x
    eor #$FFFF
    sta a:$1100,x
    inx
    inx
    bne @loc_C090FF
@loc_C09161:
    lda z:$04
    adc z:$06
    sta z:$06
    bcc @loc_C0916B
    inc z:$08
@loc_C0916B:
    lda z:$07
    sta a:$0CC0,x
    ldy a:RDDIVL
    sty a:WRMPYA
    ldy z:$35
    sty a:WRMPYB
    inc z:$00
    ldy z:$34
    lda a:RDMPYL
    sty a:WRMPYB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:$4B
    bpl @loc_C09192
    eor #$FFFF
@loc_C09192:
    sta a:$0C00,x
    lda a:RDMPYL
    ldy z:$00
    sty a:WRDIVB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:$4B
    bvc @loc_C091B7
    sta a:$0C40,x
    eor #$FFFF
    sta a:$0C80,x
    inx
    inx
    cpx z:$10
    bcc @loc_C09161
    rts
@loc_C091B7:
    sta a:$0C80,x
    eor #$FFFF
    sta a:$0C40,x
    inx
    inx
    cpx z:$10
    bcc @loc_C09161
    rts

sub_C091C7:
    jsr sub_C091CF
    .i8
    ldx #$84
    stx z:$60
    rts

sub_C091CF:
    lda z:$07
    sta a:$1700
@loc_C091D4:
    lda z:$04
    adc z:$06
    sta z:$06
    bcc @loc_C091DE
    inc z:$08
@loc_C091DE:
    lda z:$07
    sta a:$1700,x
    ldy a:RDDIVL
    sty a:WRMPYA
    ldy z:$35
    sty a:WRMPYB
    inc z:$00
    ldy z:$34
    lda a:RDMPYL
    sty a:WRMPYB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:$4B
    bpl @loc_C09205
    .a16
    eor #$FFFF
@loc_C09205:
    sta a:$1400,x
    lda a:RDMPYL
    ldy z:$00
    sty a:WRDIVB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:$4B
    bvc @loc_C09229
    sta a:$1500,x
    eor #$FFFF
    sta a:$1600,x
    inx
    inx
    bne @loc_C091D4
    beq @loc_C09236
@loc_C09229:
    sta a:$1600,x
    eor #$FFFF
    sta a:$1500,x
    inx
    inx
    bne @loc_C091D4
@loc_C09236:
    lda z:$04
    adc z:$06
    sta z:$06
    bcc @loc_C09240
    inc z:$08
@loc_C09240:
    lda z:$07
    sta a:$0DC0,x
    ldy a:RDDIVL
    sty a:WRMPYA
    ldy z:$35
    sty a:WRMPYB
    inc z:$00
    ldy z:$34
    lda a:RDMPYL
    sty a:WRMPYB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:$4B
    bpl @loc_C09267
    eor #$FFFF
@loc_C09267:
    sta a:$0D00,x
    lda a:RDMPYL
    ldy z:$00
    sty a:WRDIVB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:$4B
    bvc @loc_C0928C
    sta a:$0D40,x
    eor #$FFFF
    sta a:$0D80,x
    inx
    inx
    cpx z:$10
    bcc @loc_C09236
    rts
@loc_C0928C:
    sta a:$0D80,x
    eor #$FFFF
    sta a:$0D40,x
    inx
    inx
    cpx z:$10
    bcc @loc_C09236
    rts

sub_C0929C:
    sep #$30
    .a8
    .i8
    lda #$00
    xba
    stz z:$00
    stz z:$01
    lda z:$8C
    beq @loc_C092CB
    lda z:$E3
    bit #$06
    bne @loc_C092CB
    lda z:$90
    jsr sub_C092E8
    rep #$20
    .a16
    lda z:$36
    cmp #$8000
    ror a
    adc z:$36
    sta z:$36
    lda z:$38
    cmp #$8000
    ror a
    adc z:$38
    sta z:$38
    rts
@loc_C092CB:
    lda z:$FE
    .a8
    and #$3F
    bne @loc_C092D8
    lda z:$F8
    clc
    adc #$04
    bra sub_C092E8
@loc_C092D8:
    eor #$3F
    bit z:$FE
    bvs sub_C092E8
    lsr a
    lsr a
    sta z:$02
    lsr a
    sec
    adc z:$02
    bra sub_C092E8

sub_C092E8:
    tay
    sty a:WRMPYA
    ldx z:$32
    stx a:WRMPYB
    nop
    ldx z:$33
    beq @loc_C092F8
    sty z:$00
@loc_C092F8:
    ldx a:RDMPYH
    txa
    ldx z:$30
    stx a:WRMPYB
    rep #$20
    .a16
    clc
    adc z:$00
    bit z:$4B
    bpl @loc_C0930E
    eor #$FFFF
    inc a
@loc_C0930E:
    asl a
    sta z:$36
    .i8
    ldx #$00
    stx z:$00
    ldx z:$31
    beq @loc_C0931B
    sty z:$00
@loc_C0931B:
    ldx a:RDMPYH
    txa
    clc
    adc z:$00
    bit z:$4B
    bvs @loc_C0932A
    eor #$FFFF
    inc a
@loc_C0932A:
    asl a
    sta z:$38
    ldx #$80
    stx z:$60
    rts

sub_C09332:
    sep #$30
    .a8
    .i8
    lda #$02
    bit z:$01
    beq @loc_C09340
    lsr z:$01
    bcc @loc_C09356
    bcs @loc_C0935F
@loc_C09340:
    lsr z:$01
    bcs @loc_C0934D
    lda #$40
    sta z:$4C
    lda #$00
    sta z:$4D
    rts
@loc_C0934D:
    lda #$C0
    sta z:$4C
    lda #$80
    sta z:$4D
    rts
@loc_C09356:
    lda #$80
    sta z:$4C
    lda #$C0
    sta z:$4D
    rts
@loc_C0935F:
    lda #$00
    sta z:$4C
    lda #$40
    sta z:$4D
    rts

sub_C09368:
    rep #$30
    .a16
    .i16
    sta z:$00
    and #$00FF
    asl a
    tay
    eor #$01FE
    inc a
    inc a
    tax
    lda #$0100
    bit z:$00
    beq @loc_C09382
    phy
    phx
    ply
    plx
@loc_C09382:
    lda a:$FD22,y
    sta z:$30
    lsr a
    lsr a
    adc z:$30
    lsr a
    tay
    lda a:$FD22,x
    sta z:$32
    lsr a
    lsr a
    adc z:$32
    lsr a
    tax
    sep #$10
    .i8
    sty z:$34
    stx z:$35
    rts

sub_C0939F:
    php
    phd
    phb
    rep #$20
    .a16
    lda #$0000
    tcd
    sep #$20
    .a8
    pha
    plb
    jsr sub_C093B9
    plb
    pld
    plp
    rts

loc_C093B3:
    clc
    jsl Boot_ResetFar
    .byte $60

sub_C093B9:
    sep #$20
    .a8
    jsr sub_C0951C
    rep #$20
    .a16
    lda z:$42
    bit #$000F
    beq @loc_C093C9
    stz z:$42
@loc_C093C9:
    cmp #$3030
    beq loc_C093B3
    lda z:$44
    bit #$000F
    beq @loc_C093D7
    stz z:$44
@loc_C093D7:
    cmp #$3030
    beq loc_C093B3
    lda z:$46
    bit #$000F
    beq @loc_C093E5
    stz z:$46
@loc_C093E5:
    cmp #$3030
    beq loc_C093B3
    jsr sub_C09434
    lda z:$47
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:$46
    sta z:$02
    lda z:$45
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:$44
    sta z:$01
    lda z:$43
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:$42
    sta z:$00
    eor z:$E9
    and z:$00
    ora z:$CC
    sta z:$CC
    lda z:$01
    eor z:$EA
    and z:$01
    ora z:$CD
    sta z:$CD
    lda z:$02
    eor z:$EB
    and z:$02
    ora z:$CE
    sta z:$CE
    lda z:$00
    sta z:$E9
    lda z:$01
    sta z:$EA
    lda z:$02
    sta z:$EB
    rts

sub_C09434:
    sep #$30
    .a8
    .i8
    ldx z:$EE
    beq @loc_C0944B
    lda z:$43
    ora z:$42
    beq @loc_C0944B
    lda z:$43
    ldy z:$42
    jsr sub_C09476
    sta z:$43
    sty z:$42
@loc_C0944B:
    ldx z:$EF
    beq @loc_C09460
    lda z:$45
    ora z:$44
    beq @loc_C09460
    lda z:$45
    ldy z:$44
    jsr sub_C09476
    sta z:$45
    sty z:$44
@loc_C09460:
    ldx z:$F0
    beq @loc_C09475
    lda z:$47
    ora z:$46
    beq @loc_C09475
    lda z:$47
    ldy z:$46
    jsr sub_C09476
    sta z:$47
    sty z:$46
@loc_C09475:
    rts

sub_C09476:
    sta z:$02
    txa
    .a8
    and #$C0
    beq @loc_C0948E
    sta z:$03
    tya
    eor z:$02
    and z:$03
    sta z:$03
    eor z:$02
    sta z:$02
    tya
    eor z:$03
    tay
@loc_C0948E:
    txa
    and #$30
    beq @loc_C094B9
    bit #$20
    beq @loc_C094AC
    lda z:$02
    and #$C0
    beq @loc_C094A7
    cmp #$C0
    beq @loc_C094A7
    lda z:$02
    eor #$C0
    sta z:$02
@loc_C094A7:
    txa
    bit #$10
    beq @loc_C094B9
@loc_C094AC:
    tya
    and #$C0
    beq @loc_C094B9
    cmp #$C0
    beq @loc_C094B9
    tya
    eor #$C0
    tay
@loc_C094B9:
    txa
    and #$0C
    beq @loc_C094F8
    bit #$08
    beq @loc_C094E0
    tya
    bit #$40
    beq @loc_C094CD
    bit z:$02
    bmi @loc_C094DB
    bpl @loc_C094D1
@loc_C094CD:
    bit z:$02
    bpl @loc_C094DB
@loc_C094D1:
    lda z:$02
    eor #$80
    sta z:$02
    tya
    eor #$40
    tay
@loc_C094DB:
    txa
    bit #$04
    beq @loc_C094F8
@loc_C094E0:
    lda z:$02
    bit #$40
    beq @loc_C094EB
    tya
    bmi @loc_C094F8
    bpl @loc_C094EE
@loc_C094EB:
    tya
    bpl @loc_C094F8
@loc_C094EE:
    lda z:$02
    eor #$40
    sta z:$02
    tya
    eor #$80
    tay
@loc_C094F8:
    txa
    and #$03
    beq @loc_C09519
    lsr a
    bcc @loc_C0950A
    lda z:$02
    bit #$03
    beq @loc_C0950A
    eor #$03
    sta z:$02
@loc_C0950A:
    txa
    bit #$02
    beq @loc_C09519
    lda z:$02
    bit #$0C
    beq @loc_C09519
    eor #$0C
    sta z:$02
@loc_C09519:
    lda z:$02
    rts

sub_C0951C:
    php
    jsl sub_CFFE00
    plp
    .a8
    and #$FF
    beq @loc_C09527
@loc_C09526:
    rts
@loc_C09527:
    lda z:$DB
    beq @loc_C09526
    stz z:$DB
    and #$06
    xba
    phb
    lda #$7E
    pha
    plb
    rep #$10
    .i16
    lda #$00
    tax
    stz a:$E02C,x
    stz a:$E08C,x
    plb
    lda z:$DA
    ora z:$D9
    bne @loc_C09526
    sep #$30
    .i8
    ldx #$00
    jsl sub_C0BDBB
    rts

sub_C09550:
    sep #$30
    .a8
    .i8
    lda #$00
    sta z:$2D
    sta a:W12SEL
    ldx #$00
    ldy #$00
@loc_C0955D:
    lda a:$96E2,y
    sta z:$00
    ora #$80
    sta a:ringOamPtr+1,x
    lda #$80
    sec
    sbc z:$00
    sta a:ringOamPtr,x
    inx
    inx
    iny
    cpx #$20
    bcc @loc_C0955D
    lda #$01
    sta a:$1830
    sta a:$1850
    lda #$00
    sta a:$1831
    sta a:$1851
    ldx #$00
@loc_C09588:
    lda a:$9594,x
    sta a:DMAP7,x
    inx
    cpx #$08
    bcc @loc_C09588
    rts
    .byte $41, $26, $20, $18, $00, $00, $00, $00, $00, $00, $00, $00

sub_C095A0:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx z:$F2
    bpl @loc_C095A9
@loc_C095A8:
    rts
@loc_C095A9:
    lda z:$8C
    bne @loc_C095A8
    ldx z:$2D
    bne @loc_C095A8
    lda #$1830
    sta a:ringTemp+1
    sta a:ringTurnSpeed
    lda #$1832
    sta a:ringRunning+1
    lda #$96E2
    sta z:$12
    sep #$20
    .a8
    lda z:$43
    and #$03
    bne @loc_C095E3
    lda z:$43
    and #$0C
    beq @loc_C095E3
    rep #$20
    .a16
    lda z:$F4
    asl a
    asl a
    and #$0020
    clc
    adc z:$12
    sta z:$12
    sep #$20
    .a8
@loc_C095E3:
    lda z:$F8
    cmp #$70
    bcs @loc_C095A8
    lsr a
    lsr a
    sec
    sbc #$04
    tax
    cpx #$18
    bcc @loc_C095F5
    ldx #$17
@loc_C095F5:
    lda a:$9722,x
    sta z:$4E
    txa
    cmp #$10
    bcc @loc_C09602
    lda #$0F
    tax
@loc_C09602:
    asl a
    asl a
    asl a
    asl a
    rep #$20
    .a16
    and #$00FF
    adc #$973A
    sta z:$0E
    sep #$20
    .a8
    lda #$00
    sta z:$4F
    lda #$00
    sta a:ringEntryGroup+1
    lda #$91
    sta a:ringRunning
    lda #$7F
    sta a:ringTemp
    lda z:$4E
    sec
    sbc #$8F
    sta a:$1823
    lda #$20
    sta a:A1TL7
    lda #$01

loc_C09634:
    sta z:$2D

loc_C09636:
    sep #$30
    .a8
    .i8

loc_C09638:
    lda z:$43

loc_C0963A:
    tay
    .a8
    and #$03
    tax
    lda z:$5F
    cmp #$04
    bne @loc_C0964E
    rep #$20
    .a16
    lda z:$12
    clc
    adc #$0010
    sta z:$12
@loc_C0964E:
    rep #$20
    lda #$96B2
    .i8
    cpx #$00
    beq @loc_C09661
    lda #$96C2
    cpx #$02
    beq @loc_C09661
    lda #$96D2
@loc_C09661:
    sta z:$10
    lda #$1832
    sta z:$0C
    lda #$0001
    ldy #$20
@loc_C0966D:
    sta ($0C),y
    dey
    dey
    bpl @loc_C0966D
    stz z:$06
    sep #$20
    .a8
@loc_C09677:
    ldy z:$06
    lda ($0E),y
    beq @loc_C096A9
    tax
    lda ($12),y
    sta a:WRMPYA
    stx a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYL
    asl a
    lda a:RDMPYH
    rol a
    sta z:$00
    clc
    adc ($10),y
    xba
    lda ($10),y
    sec
    sbc z:$00
    rep #$20
    .a16
    ldy #$00
    sta ($0C),y
    sep #$20
    .a8
    inc z:$0C
    inc z:$0C
@loc_C096A9:
    inc z:$06
    lda z:$06
    cmp #$10
    bcc @loc_C09677
    rts

sub_C096B2:
    bra loc_C09634

sub_C096B4:
    bra loc_C09636

sub_C096B6:
    bra loc_C09638

sub_C096B8:
    bra loc_C0963A
    .incbin "rom/C096BA.bin"

sub_C0983A:
    jsr sub_C098E4
    jmp sub_C0993C

sub_C09840:
    sep #$20
    .a8
    bit z:$EC
    bpl @loc_C0984C
    jsr sub_C0984D
    jmp sub_C09881
@loc_C0984C:
    rts

sub_C0984D:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx z:$2F
    bmi @loc_C09856
    rts
@loc_C09856:
    ldx #$00
    stx z:$2F
    ldx #$03
    stx a:VMAIN
    lda #$1800
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #$0B80
    sta a:A1TL7
    lda z:$78
    sta a:VMADDL
    lda #$0080
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    rts

sub_C09881:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx z:$2E
    bmi @loc_C0988A
    rts
@loc_C0988A:
    ldx #$00
    stx z:$2E
    ldx #$00
    stx a:VMAIN
    lda #$1800
    sta a:DMAP7
    ldx #$7F
    stx a:A1B7
    lda z:$74
    sta a:A1TL7
    lda z:$76
    sta a:VMADDL
    and #$007F
    eor #$007F
    inc a
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    cmp #$0080
    bne @loc_C098BD
    rts
@loc_C098BD:
    eor #$007F
    inc a
    sta a:DASL7
    lda z:$76
    and #$3F80
    sta a:VMADDL
    lda z:$74
    and #$01FF
    cmp #$0180
    bcc @loc_C098DE
    lda z:$74
    and #$FE00
    sta a:A1TL7
@loc_C098DE:
    ldx #$80
    stx a:MDMAEN
    rts

sub_C098E4:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx z:$2E
    bne @loc_C098ED
@loc_C098EC:
    rts
@loc_C098ED:
    bmi @loc_C098EC
    cpx #$01
    bne @loc_C09931
    lda z:$FC
    lsr a
    lsr a
    lsr a
    clc
    adc #$003F
@loc_C098FC:
    pha
    jsr sub_C099F3
    rep #$20
    pla
    xba
    asl a
    and #$FE00
    sta z:$74
    lda z:$FA
    lsr a
    lsr a
    lsr a
    sec
    sbc #$0040
    and #$01FF
    ora z:$74
    sta z:$74
    and #$007F
    sta z:$76
    lda z:$74
    lsr a
    lsr a
    and #$3F80
    ora z:$76
    sta z:$76
    sep #$10
    ldx #$FF
    stx z:$2E
    rts
@loc_C09931:
    lda z:$FC
    lsr a
    lsr a
    lsr a
    sec
    sbc #$0040
    bra @loc_C098FC

sub_C0993C:
    rep #$20
    .a16
    sep #$10
    .i8
    ldx z:$2F
    bne @loc_C09945
@loc_C09944:
    rts
@loc_C09945:
    bmi @loc_C09944
    cpx #$01
    bne @loc_C09956
    lda z:$FA
    lsr a
    lsr a
    lsr a
    clc
    adc #$003F
    bra @loc_C0995F
@loc_C09956:
    lda z:$FA
    lsr a
    lsr a
    lsr a
    sec
    sbc #$0040
@loc_C0995F:
    and #$01FF
    sta z:$00
    and #$007F
    sta z:$78
    sep #$30
    .a8
    lda #$7F
    sta z:$02
    ldx #$00
@loc_C09971:
    lda [$00]
    sta a:$0B80,x
    lda z:$01
    clc
    adc #$02
    sta z:$01
    inx
    bpl @loc_C09971
    ldx #$FF
    stx z:$2F
    rts

sub_C09985:
    rep #$20
    .a16
    sep #$10
    .i8
    ldx #$3E
@loc_C0998B:
    lda a:$9A60,x
    sta a:$0B00,x
    dex
    dex
    bpl @loc_C0998B
    rts

sub_C09996:
    rep #$20
    .a16
    sep #$10
    .i8
    jsr sub_C09985
    ldx #$80
    lda z:$FC
    pha
@loc_C099A2:
    phx
    ldy #$02
    sty z:$2E
    jsr sub_C098E4
    jsr sub_C09881
    rep #$20
    sep #$10
    plx
    lda z:$FC
    clc
    adc #$0008
    sta z:$FC
    dex
    bne @loc_C099A2
    pla
    sta z:$FC
    lda z:$F6
    sec
    sbc #$0100
    and #$03FF
    sta z:$F6
    ldx #$40
    stx z:$11
@loc_C099CF:
    rep #$20
    sep #$10
    lda #$0004
    clc
    adc z:$F6
    and #$03FF
    sta z:$F6
    ldy #$04
    ldx #$00
    jsr sub_C08455
    rep #$20
    sep #$10
    jsr sub_C08890
    sep #$20
    .a8
    dec z:$11
    bne @loc_C099CF
    rts

sub_C099F3:
    rep #$30
    .a16
    .i16
    and #$01FF
    tay
    lda #$0B00
    tcd
    tya
    xba
    asl a
    and #$FE00
    sta a:WMADDL

sub_C09A06:
    tya
    asl a
    tax
    lda f:WorldMap_RowPointers,x
    tax
    .a16
    and #$FF00
    sta z:$01
    sta z:$17
    txa
    and #$00FF
    sta z:$3A
    tya
    lsr a
    lsr a
    lsr a
    tax
    sep #$30
    .a8
    .i8
    lda #$01
    sta a:WMADDH
    lda f:WorldMap_RowBanks,x
    sta z:$3C
    tya
    and #$07
    tax
    bne @loc_C09A37
    lda z:$3C
    bra @loc_C09A3D
@loc_C09A37:
    lda z:$3C
@loc_C09A39:
    lsr a
    dex
    bne @loc_C09A39
@loc_C09A3D:
    and #$01
    ora #$C6
    sta z:$3E
    sep #$30
    lda z:$3E
    phb
    pha
    plb
    rep #$10
    .i16
    ldy z:$3A
    ldx #$01FF
    stz z:$3B
    jsr $0B00
    sep #$20
    plb
    rep #$20
    .a16
    lda #$0000
    tcd
    rts

sub_C09A60:
    lda a:$8400,y
    .a8
    cmp #$C0
    bcs @loc_C09A71
    sta f:WMDATA
    iny
    dex
    bpl sub_C09A60
    bmi @loc_C09A90
@loc_C09A71:
    and #$3F
    sta z:$3A
    iny
    lda a:$8400,y
    iny
    phy
    ldy z:$3A
@loc_C09A7D:
    sta f:WMDATA
    dey
    bpl @loc_C09A7D
    ply
    rep #$20
    .a16
    txa
    clc
    sbc z:$3A
    tax
    sep #$20
    .a8
    bpl sub_C09A60
@loc_C09A90:
    rts

sub_C09A91:
    sep #$10
    .i8
    rep #$20
    .a16
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #$0400
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #$0220
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    rts

sub_C09AB8:
    sep #$30
    .a8
    .i8
    lda z:$8C
    beq @loc_C09AD0
    lda z:$E3
    bit #$06
    bne @loc_C09AD0
    lsr a
    bcs @loc_C09ACA
    jmp sub_C09DFC
@loc_C09ACA:
    rts
@loc_C09ACB:
    stz z:$7C
    brl sub_C09DE9
@loc_C09AD0:
    lda z:$BF
    bne @loc_C09ACB
    ldx z:$7A
    cpx z:$7B
    beq @loc_C09AE1
    stx z:$7B
    jsr sub_C09D78
    bra @loc_C09AE4
@loc_C09AE1:
    jsr sub_C09D0A
@loc_C09AE4:
    lda z:$F2
    bpl @loc_C09AEB
    jmp sub_C09F02
@loc_C09AEB:
    lda z:$5F
    and #$04
    beq @loc_C09AF3
    bra @loc_C09B27
@loc_C09AF3:
    lda z:$7A
    beq @loc_C09AFB
    bpl @loc_C09B03
    bmi @loc_C09AFF
@loc_C09AFB:
    lda #$00
    bra @loc_C09B05
@loc_C09AFF:
    lda #$02
    bra @loc_C09B05
@loc_C09B03:
    lda #$04
@loc_C09B05:
    sta z:$10
    lda z:$F4
    lsr a
    bcs @loc_C09B1E
    lda #$00
    sta z:$7C
    sta z:$7D
    jsr sub_C09BEE
    jsr sub_C09B6B
    jsr sub_C09B5B
    jmp sub_C09B9A
@loc_C09B1E:
    jsr sub_C09B7B
    jsr sub_C09B4B
    jmp sub_C09DE9
@loc_C09B27:
    lda #$06
    sta z:$10
    lda z:$F4
    lsr a
    bcc @loc_C09B3C
    lda #$00
    sta z:$7C
    sta z:$7D
    jsr sub_C09B4B
    jmp sub_C09B7B
@loc_C09B3C:
    jsr sub_C09B9A
    jsr sub_C09B5B
    jsr sub_C09B6B
    jsr sub_C09BEE
    jmp sub_C09DE9

sub_C09B4B:
    rep #$20
    .a16
    lda #$F0F4
    sta z:$08
    ldy z:$10
    lda a:$A082,y
    .i8
    ldy #$00
    bra loc_C09BBD

sub_C09B5B:
    rep #$20
    .a16
    lda #$F8F8
    sta z:$08
    ldy z:$10
    lda a:$A09A,y
    .i8
    ldy #$03
    bra loc_C09BBD

sub_C09B6B:
    rep #$20
    .a16
    lda #$F8F8
    sta z:$08
    ldy z:$10
    lda a:$A0A2,y
    .i8
    ldy #$04
    bra loc_C09BBD

sub_C09B7B:
    rep #$20
    .a16
    lda #$F6F0
    ldx z:$5F
    .i8
    cpx #$04
    bne @loc_C09B89
    lda #$F0F0
@loc_C09B89:
    sta z:$08
    ldy z:$10
    lda a:$A08A,y
    ldx #$01
    sta z:$00
    lda z:$F4
    lsr a
    lsr a
    bra loc_C09BB6

sub_C09B9A:
    rep #$20
    .a16
    lda #$F0F0
    sta z:$08
    ldy z:$10
    lda a:$A092,y
    .i8
    ldx #$02
    sta z:$00
    txy
    lda z:$43
    and #$000C
    beq loc_C09BBA
    lda z:$F4
    lsr a
    lsr a

loc_C09BB6:
    .a16
    and #$0002
    tay

loc_C09BBA:
    lda ($00),y
    txy

loc_C09BBD:
    sta z:$00
    sep #$20
    .a8
    ldx a:$0A40,y
    lda a:$9CD9,x
    clc
    adc #$50
    sec
    sbc z:$CF
    clc
    adc z:$09
    sta z:$09
    lda a:$0A46,y
    ldx z:$5F
    .i8
    cpx #$04
    bne @loc_C09BE4
    sec
    sbc #$80
    cmp #$80
    ror a
    clc
    adc #$80
@loc_C09BE4:
    clc
    adc z:$08
    sta z:$08
    stz z:$12
    jmp sub_C09C2B

sub_C09BEE:
    rep #$20
    .a16
    ldy z:$10
    lda a:$A0AA,y
    sta z:$00
    ldx a:$0A45
    lda a:$9C1B,x
    asl a
    and #$0007
    tay
    lda #$F4FC
    .i8
    cpy #$00
    beq @loc_C09C13
    lda #$FCFC
    cpy #$02
    beq @loc_C09C13
    lda #$FCFC
@loc_C09C13:
    sta z:$08
    lda ($00),y
    ldy #$05
    bra loc_C09BBD
    .byte $02, $01, $01, $01, $00, $00, $00, $00, $00, $01, $01, $01, $02, $02, $02, $02

sub_C09C2B:
    sep #$30
    .a8
    .i8
    stz z:$13
    ldy #$00
    lda z:$08
    sta z:$0D
    lda z:$09
    sta z:$0E
    lda ($00),y
    pha
    and #$0F
    sta z:$0A
    sta z:$0C
    cmp #$04
    bne @loc_C09C54
    lda z:$12
    sta z:$13
    asl a
    eor #$FF
    sec
    adc z:$09
    sta z:$09
    sta z:$0E
@loc_C09C54:
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$0B
    iny
    ldx z:$7C
@loc_C09C5E:
    rep #$20
    .a16
    lda z:$08
    sta a:oamBuffer,x
    lda ($00),y
    sta a:oamBuffer+2,x
    inx
    inx
    inx
    inx
    sep #$20
    .a8
    iny
    iny
    lda z:$08
    clc
    adc #$08
    sta z:$08
    lda z:$13
    beq @loc_C09C8F
    clc
    adc z:$09
    sta z:$09
    lda z:$0C
    cmp #$03
    bne @loc_C09C8F
    lda z:$13
    clc
    adc z:$09
    sta z:$09
@loc_C09C8F:
    dec z:$0C
    bne @loc_C09C5E
    lda z:$0D
    sta z:$08
    lda z:$0A
    sta z:$0C
    lda z:$0E
    clc
    adc #$08
    sta z:$0E
    sta z:$09
    dec z:$0B
    bne @loc_C09C5E
    stx z:$7C
    rts

sub_C09CAB:
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$E0FF
@loc_C09CB3:
    sta a:oamBuffer,x
    inx
    inx
    inx
    inx
    cpx #$0200
    bcc @loc_C09CB3
    sep #$30
    .a8
    .i8
    ldx #$3F
    lda #$00
@loc_C09CC5:
    sta a:oamHighBuffer,x
    dex
    bpl @loc_C09CC5
    jsr sub_C09A91
    sep #$20
    lda #$00
    sta z:$7C
    sta z:$7D
    jmp sub_C09D67
    .incbin "rom/C09CD9.bin"

sub_C09CEF:
    jsr sub_C09CAB
    sep #$10
    .i8
    rep #$20
    .a16
    ldx #$00
@loc_C09CF8:
    lda a:$9CE9,x
    sta a:$0A40,x
    inx
    inx
    cpx #$06
    bcc @loc_C09CF8
    lda #$0000
    sta z:$7A
    rts

sub_C09D0A:
    sep #$30
    .a8
    .i8
    lda z:$F4
    sta a:WRDIVL
    stz a:WRDIVH
    ldx #$04
    lda z:$43
    and #$0C
    bne @loc_C09D1E
    ldx #$06
@loc_C09D1E:
    stx a:WRDIVB
    ldx #$05

loc_C09D23:
    lda a:$0A46,x
    cmp a:$0A4C,x
    beq @loc_C09D46
    bcc @loc_C09D39
    .a8
    sbc #$02
    cmp a:$0A4C,x
    bcs @loc_C09D43
    lda a:$0A4C,x
    bra @loc_C09D43
@loc_C09D39:
    adc #$02
    cmp a:$0A4C,x
    bcc @loc_C09D43
    lda a:$0A4C,x
@loc_C09D43:
    sta a:$0A46,x
@loc_C09D46:
    dex

loc_C09D47:
    bpl loc_C09D23

loc_C09D49:
    lda a:RDMPYL
    beq @loc_C09D4F
    rts
@loc_C09D4F:
    lda a:$0A40
    inc a
    .a8
    and #$0F
    sta a:$0A40
    .i8
    ldx #$05
@loc_C09D5A:
    lda a:$0A40,x
    dec a
    and #$0F
    sta a:$0A40,x
    dex
    bne @loc_C09D5A
    rts

sub_C09D67:
    jsr sub_C09D78
    sep #$30
    .a8
    .i8
    ldx #$05
@loc_C09D6E:
    lda a:$0A4C,x
    sta a:$0A46,x
    dex
    bpl @loc_C09D6E
    rts

sub_C09D78:
    sep #$30
    .a8
    .i8
    ldx z:$7B
    cpx #$00
    beq @loc_C09D8F
    lda z:$5F
    and #$04
    cmp #$04
    txa
    bcc @loc_C09D8B
    eor #$FE
@loc_C09D8B:
    bmi @loc_C09DB9
    bra @loc_C09DAD
@loc_C09D8F:
    sep #$30
    ldx #$05
    lda z:$F2
    bpl @loc_C09D99
    ldx #$17
@loc_C09D99:
    ldy #$05
@loc_C09D9B:
    lda a:$9DC5,x
    sta a:$0A4C,y
    bit z:$F2
    bpl @loc_C09DA8
    sta a:$0A46,y
@loc_C09DA8:
    dex
    dey
    bpl @loc_C09D9B
    rts
@loc_C09DAD:
    sep #$30
    ldx #$0B
    lda z:$F2
    bpl @loc_C09D99
    ldx #$1D
    bra @loc_C09D99
@loc_C09DB9:
    sep #$30
    ldx #$11
    lda z:$F2
    bpl @loc_C09D99
    ldx #$23
    bra @loc_C09D99

sub_C09DC5:
    bra loc_C09D47

sub_C09DC7:
    bra loc_C09D49
    .incbin "rom/C09DC9.bin"

sub_C09DE9:
    rep #$20
    .a16
    sep #$10
    .i8
    ldx z:$7C
@loc_C09DEF:
    lda #$E0FF
    sta a:oamBuffer,x
    inx
    inx
    inx
    inx
    bne @loc_C09DEF
    rts

sub_C09DFC:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda z:$F4
    and #$03
    bne @loc_C09E18
    lda z:$9C
    clc
    adc #$30
    cmp #$C0
    bcc @loc_C09E16
    lda #$00
@loc_C09E16:
    sta z:$9C
@loc_C09E18:
    lda #$E7
    sta z:$9D
    stz z:$7C
    stz z:$7D
    jsr sub_C09E25
    plb
    rts

sub_C09E25:
    lda a:$E000
    beq @loc_C09E45
    bmi @loc_C09E45
    lda a:$E200
    beq @loc_C09E3C
    bmi @loc_C09E3C
    lda a:$E400
    beq @loc_C09E61
    bmi @loc_C09E61
    bra @loc_C09E76
@loc_C09E3C:
    lda a:$E400
    beq @loc_C09E55
    bmi @loc_C09E55
    bra @loc_C09E68
@loc_C09E45:
    lda a:$E200
    beq @loc_C09E5D
    bmi @loc_C09E5D
    lda a:$E400
    beq @loc_C09E59
    bmi @loc_C09E59
    bra @loc_C09E6F
@loc_C09E55:
    .a8
    lda #$00
    bra sub_C09E9C
@loc_C09E59:
    lda #$10
    bra sub_C09E9C
@loc_C09E5D:
    lda #$20
    bra sub_C09E9C
@loc_C09E61:
    lda #$10
    xba
    lda #$00
    bra @loc_C09E78
@loc_C09E68:
    lda #$20
    xba
    lda #$00
    bra @loc_C09E78
@loc_C09E6F:
    lda #$20
    xba
    lda #$10
    bra @loc_C09E78
@loc_C09E76:
    bra sub_C09EB8
@loc_C09E78:
    rep #$20
    .a16
    pha
    jsr sub_C09E9C
    rep #$20
    pla
    xba
    and #$00FF
    clc
    adc z:$9C
    .i16
    ldx #$0080
    ldy #$0090
    jsr sub_C09EF5
    sep #$20
    .a8
    lda a:oamHighBuffer+1
    ora #$AA
    sta a:oamHighBuffer+1
    rts

sub_C09E9C:
    rep #$20
    .a16
    and #$00FF
    clc
    adc z:$9C
    .i16
    ldx #$0080
    ldy #$0070
    jsr sub_C09EF5
    sep #$20
    .a8
    lda a:oamHighBuffer
    ora #$AA
    sta a:oamHighBuffer
    rts

sub_C09EB8:
    rep #$20
    .a16
    lda #$0000
    jsr sub_C09E9C
    rep #$20
    lda z:$9C
    clc
    adc #$0010
    .i16
    ldx #$0060
    ldy #$0080
    jsr sub_C09EF5
    rep #$20
    lda z:$9C
    clc
    adc #$0020
    ldx #$00A0
    ldy #$0080
    jsr sub_C09EF5
    sep #$20
    .a8
    lda a:oamHighBuffer+1
    ora #$AA
    sta a:oamHighBuffer+1
    lda a:oamHighBuffer+2
    ora #$AA
    sta a:oamHighBuffer+2
    rts

sub_C09EF5:
    stx z:$04
    sty z:$06
    tax
    .a16
    lda #$0004
    sta z:$02
    jmp sub_C0E640

sub_C09F02:
    sep #$30
    .a8
    .i8
    stz z:$12
    lda z:$5F
    and #$04
    beq @loc_C09F0E
    bra @loc_C09F4A
@loc_C09F0E:
    lda z:$7A
    beq @loc_C09F16
    bpl @loc_C09F22
    bmi @loc_C09F1A
@loc_C09F16:
    lda #$00
    bra @loc_C09F28
@loc_C09F1A:
    lda #$FF
    sta z:$12
    lda #$02
    bra @loc_C09F28
@loc_C09F22:
    lda #$01
    sta z:$12
    lda #$04
@loc_C09F28:
    sta z:$10
    lda z:$F4
    lsr a
    bcs @loc_C09F41
    lda #$00
    sta z:$7C
    sta z:$7D
    jsr sub_C0A02C
    jsr sub_C09F81
    jsr sub_C09F68
    jmp sub_C09FD3
@loc_C09F41:
    jsr sub_C09FA6
    jsr sub_C09F4E
    jmp sub_C09DE9
@loc_C09F4A:
    lda #$06
    bra @loc_C09F28

sub_C09F4E:
    rep #$20
    .a16
    lda #$E0F8
    ldx z:$5F
    .i8
    cpx #$04
    bne @loc_C09F5C
    lda #$08F8
@loc_C09F5C:
    sta z:$08
    ldy z:$10
    lda a:$A2BE,y
    ldy #$00
    brl loc_C09FFF

sub_C09F68:
    rep #$20
    .a16
    lda #$08FC
    ldx z:$5F
    .i8
    cpx #$04
    bne @loc_C09F76
    lda #$F0FC
@loc_C09F76:
    sta z:$08
    ldy z:$10
    lda a:$A2D6,y
    ldy #$03
    bra loc_C09FFF

sub_C09F81:
    rep #$20
    .a16
    lda #$0CFC
    ldx z:$5F
    .i8
    cpx #$04
    bne @loc_C09F91
    lda #$ECFC
    bra @loc_C09F9B
@loc_C09F91:
    ldx z:$7A
    beq @loc_C09F9B
    bmi @loc_C09F9A
    inc a
    bra @loc_C09F9B
@loc_C09F9A:
    dec a
@loc_C09F9B:
    sta z:$08
    ldy z:$10
    lda a:$A2DE,y
    ldy #$04
    bra loc_C09FFF

sub_C09FA6:
    rep #$20
    .a16
    lda #$00F0
    ldx z:$5F
    .i8
    cpx #$04
    beq @loc_C09FC2
    lda #$F0F0
    ldx z:$7A
    beq @loc_C09FC2
    bmi @loc_C09FBF
    lda #$F0F1
    bra @loc_C09FC2
@loc_C09FBF:
    lda #$F0EF
@loc_C09FC2:
    sta z:$08
    ldy z:$10
    lda a:$A2C6,y
    ldx #$01
    sta z:$00
    lda z:$F4
    lsr a
    lsr a
    bra loc_C09FF8

sub_C09FD3:
    rep #$20
    .a16
    lda #$FCF0
    ldx z:$5F
    .i8
    cpx #$04
    bne @loc_C09FE1
    lda #$F4F0
@loc_C09FE1:
    sta z:$08
    ldy z:$10
    lda a:$A2CE,y
    ldx #$02
    sta z:$00
    txy
    lda z:$43
    and #$000C
    beq loc_C09FFC
    lda z:$F4
    lsr a
    lsr a

loc_C09FF8:
    .a16
    and #$0002
    tay

loc_C09FFC:
    lda ($00),y
    txy

loc_C09FFF:
    sta z:$00
    sep #$20
    .a8
    ldx a:$0A40,y
    lda a:$A072,x
    ldx z:$5F
    .i8
    cpx #$04
    beq @loc_C0A018
    ldx z:$7A
    beq @loc_C0A018
    bpl @loc_C0A018
    eor #$FF
    inc a
@loc_C0A018:
    clc
    adc a:$0A46,y
    clc
    adc z:$08
    sta z:$08
    lda #$70
    clc
    adc z:$09
    sta z:$09
    clc
    jmp sub_C09C2B

sub_C0A02C:
    rep #$20
    .a16
    ldy z:$10
    lda a:$A2E6,y
    sta z:$00
    ldx a:$0A45
    lda a:$A062,x
    asl a
    and #$0007
    tay
    lda #$10FC
    ldx z:$5F
    .i8
    cpx #$04
    bne @loc_C0A04E
    lda #$E8FC
    bra @loc_C0A05A
@loc_C0A04E:
    ldx z:$7A
    beq @loc_C0A05A
    bmi @loc_C0A058
    inc a
    inc a
    bra @loc_C0A05A
@loc_C0A058:
    dec a
    dec a
@loc_C0A05A:
    sta z:$08
    lda ($00),y
    ldy #$05
    bra loc_C09FFF
    .incbin "rom/C0A062.bin"
