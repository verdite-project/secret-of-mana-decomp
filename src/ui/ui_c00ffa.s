; ui/ui_c00ffa.s
; C0:0FFA-C0:2010
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export sub_C00FFA, sub_C01024, sub_C01063, data_C010A4, data_C010A8, data_C010C4, data_C010D0
.export data_C010DA, data_C010FA, data_C01102, data_C01112, sub_C01663, sub_C01664, sub_C016B8
.export sub_C01936, sub_C0193F, sub_C01999, sub_C01BA5, sub_C01BAA, sub_C01BAF, sub_C01BBD
.export sub_C01BC0, sub_C01BF7, sub_C01D97, sub_C01EFD, sub_C01F36, sub_C01F5B, sub_C01F88
.export sub_C01F97

sub_C00FFA:
    phb
    xba
    .a8
    lda #$00
    pha
    plb
    xba
    pha
    tsb a:$1D12
    pla
    xba
    lda a:$1D05
    cmp #$07
    beq @loc_C0101E
    lda f:$7EA187
    bit #$01
    bne @loc_C0101E
    lda f:$7EA162
    cmp #$01
    beq @loc_C01022
@loc_C0101E:
    xba
    tsb a:$1D04
@loc_C01022:
    plb
    rts

sub_C01024:
    sep #$20
    .a8
    ldx a:$0287
    stz a:$0000,x
    rep #$20
    .a16
    txa
    sta f:$001D14
    lda a:$0289
    sta f:$001D16
    lda #$07FF
    sta a:$0022,x
    lda #$0068
    sta a:$002B,x
    stz a:$0032,x
    lda #$017A
    sta a:$009A,x
    stz a:$009C,x
    lda #$0001
    sta a:$009E,x
    sep #$20
    .a8
    sta a:$000B,x
    lda #$CA
    sta a:$00A2,x
    rts

sub_C01063:
    .a8
    lda #$00
    sta f:$001D04
    sta f:$001D00
    sta f:$001D12
    php
    sep #$20
    rep #$10
    .i16
    phb
    lda #$7E
    pha
    plb
    ldx #$0536
@loc_C0107E:
    stz a:$9BFF,x
    dex
    bne @loc_C0107E
    lda f:$001D04
    ora #$44
    sta f:$001D04
    stz a:$A187
    jsl sub_C00EBF
    plb
    plp
    rtl

data_C01098:
    .addr .loword(sub_C00261)
    .addr .loword(sub_C00348)
    .addr .loword(sub_C00348)
    .addr .loword(sub_C00348)
    .addr .loword(sub_C00348)
    .addr .loword(sub_C006A8)

data_C010A4:
    .addr .loword(sub_C006DA)
    .addr .loword(sub_C008C3)

data_C010A8:
    .addr .loword(sub_C00261)
    .addr .loword(sub_C002BD)
    .addr .loword(sub_C00348)
    .addr .loword(sub_C00348)
    .addr .loword(sub_C002BD)
    .addr .loword(sub_C002BD)
    .addr .loword(sub_C00348)
    .addr .loword(sub_C00348)
    .addr .loword(sub_C002BD)
    .addr .loword(sub_C0040F)
    .addr .loword(sub_C00D51)

data_C010BE:
    .addr .loword(sub_C0062A)
    .addr .loword(sub_C00638)
    .addr .loword(sub_C006A8)

data_C010C4:
    .addr .loword(sub_C0090F)
    .addr .loword(sub_C00A34)
    .addr .loword(sub_C00A8D)
    .addr .loword(sub_C00B4F)
    .addr .loword(sub_C00C2A)
    .addr .loword(sub_C00D51)

data_C010D0:
    .addr .loword(sub_C006EA)
    .addr .loword(sub_C007E0)
    .addr .loword(sub_C00844)
    .addr .loword(sub_C0089E)
    .addr .loword(sub_C008C3)

data_C010DA:
    .addr .loword(sub_C00229)
    .addr .loword(sub_C00611)
    .addr .loword(sub_C012FF)
    .addr .loword(sub_C0111A)
    .addr .loword(sub_C0111A)
    .addr .loword(sub_C0111A)
    .addr .loword(sub_C0111A)
    .addr .loword(sub_C0111A)
    .addr .loword(sub_C0111A)
    .addr .loword(sub_C0111A)
    .addr .loword(sub_C01A46)
    .addr .loword(sub_C0111A)
    .addr .loword(sub_C0111A)
    .addr .loword(sub_C00F6C)
    .addr .loword(sub_C00F59)
    .addr .loword(sub_C00F87)

data_C010FA:
    .addr .loword(sub_C004E2)
    .addr .loword(sub_C0054D)
    .addr .loword(sub_C00515)
    .addr .loword(sub_C00583)

data_C01102:
    .incbin "rom/C01102.bin", $0, $10

data_C01112:
    .incbin "rom/C01102.bin", $10, $8

sub_C0111A:
    lda f:$001D00
    .a8
    and #$40
    beq @loc_C01133
    lda f:$001D00
    and #$BF
    sta f:$001D00
    lda #$52
    sta a:$A170
    bra @loc_C0113E
@loc_C01133:
    lda #$00
    xba
    lda a:$A15D
    asl a
    tax
    jsr (.loword(data_C01A0C),x)
@loc_C0113E:
    rts

sub_C0113F:
    lda f:$001D04
    .a8
    ora #$01
    sta f:$001D04
    jsr sub_C016B8
    inc a:$A15D
    rts

sub_C01150:
    jsr sub_C01664
    inc a:$A15D
    rts

sub_C01157:
    jsr sub_C01663
    inc a:$A15D
    rts

sub_C0115E:
    jsr sub_C015B9
    inc a:$A15D
    rts

sub_C01165:
    jsr sub_C0162C
    .i16
    ldx #$0000
    stx a:$A191
    stx a:$A173
    inc a:$A15D
    rts

sub_C01175:
    lda f:$001D05
    .a8
    cmp #$07
    beq loc_C011B6
    lda a:$A162
    bne loc_C01197
    jsr sub_C01431
    jsr sub_C013A0
    inc a:$A15D

sub_C0118B:
    lda a:$A15D
    .a8
    cmp #$08
    beq loc_C011AA
    dec a:$A15D
    bra loc_C011AA

loc_C01197:
    jsr sub_C01479
    inc a:$A15D
@loc_C0119D:
    jsr sub_C013A0
    lda a:$A15D
    .a8
    cmp #$08
    bne @loc_C0119D
    inc a:$A15D

loc_C011AA:
    .a8
    lda #$66
    ora f:$001D04
    sta f:$001D04
    bra loc_C011CA

loc_C011B6:
    rep #$20
    .a16
    lda f:$001D14
    tax
    sep #$20
    .a8
    stz a:$0000,x
    jsr sub_C011CB
    lda #$57
    jsr sub_C00FFA

loc_C011CA:
    rts

sub_C011CB:
    .a8
    lda #$06
    xba
    lda a:$A181
    beq @loc_C011DA
    cmp #$03
    beq @loc_C011DA
    lda #$08
    xba
@loc_C011DA:
    xba
    sta a:$A175
    pha
    ldy a:$A189
    .i16
    ldx #$9400
    jsr sub_C01235
    rep #$20
    .a16
    lda a:$A189
    clc
    adc #$0010
    tay
    sep #$20
    .a8
    pla
    sta a:$A175
    jsr sub_C01235
    jsr sub_C01257
    rep #$20
    .a16
    lda a:$A181
    and #$00FF
    asl a
    tax
    lda f:data_C01A36,x
    sta f:$001D06
    lda f:data_C01A3E,x
    sta f:$001D08
    lda #$0100
    sta f:$001D18
    sep #$20
    .a8
    inc a:$A181
    lda #$04
    cmp a:$A181
    bne @loc_C01234
    stz a:$A181
    inc a:$A15D
    inc a:$A15D
@loc_C01234:
    rts

sub_C01235:
    .a8
    lda #$10
@loc_C01237:
    xba
    lda a:$0000,y
    sta a:$0000,x
    inx
    iny
    xba
    dec a
    bne @loc_C01237
    jsr sub_C014DB
    rep #$20
    .a16
    tya
    clc
    adc #$0010
    tay
    sep #$20
    .a8
    dec a:$A175
    bne sub_C01235
    rts

sub_C01257:
    rep #$20
    .a16
    lda a:$A181
    and #$00FF
    asl a
    tax
    lda f:data_C01A3E,x
    clc
    adc a:$A189
    sta a:$A189
    sep #$20
    .a8
    rts

sub_C0126F:
    stz a:$A15D
    stz a:$A16D
    .i16
    ldx #$9000
    stx a:$A189
    lda f:$001D00
    .a8
    bit #$80
    bne @loc_C0129E
    and #$01
    beq @loc_C012A8
    lda f:$001D00
    and #$FE
    sta f:$001D00
    lda a:$A16B
    lsr a
    dec a
    cmp a:$A180
    bne @loc_C012A5
    sta a:$A180
@loc_C0129E:
    lda #$09
    sta a:$A15D
    bra @loc_C012BD
@loc_C012A5:
    inc a:$A180
@loc_C012A8:
    stz a:$A170
    lda f:$001D05
    cmp #$07
    bne @loc_C012BD
    lda #$09
    sta a:$A15D
    lda #$53
    sta a:$A170
@loc_C012BD:
    rts

sub_C012BE:
    stz a:$A15F
    stz a:$A15E
    lda f:$001D00
    .a8
    ora #$50
    sta f:$001D00
    lda f:$001D00
    and #$80
    beq @loc_C012EA
    lda f:$001D00
    and #$3F
    sta f:$001D00
    lda #$5A
    sta a:$A170
    stz a:$A160
    bra @loc_C012F0
@loc_C012EA:
    stz a:$A170
    jsr sub_C00F2C
@loc_C012F0:
    lda f:$001D05
    cmp #$07
    bne @loc_C012FB
    jsr sub_C01322
@loc_C012FB:
    stz a:$A15D
    rts

sub_C012FF:
    .a8
    lda #$00
    xba
    lda f:$001D05
    cmp #$07
    beq @loc_C01314
    lda a:$A15F
    asl a
    tax
    jsr (.loword(data_C010BE),x)
    bra @loc_C01321
@loc_C01314:
    lda #$01
    sta a:$A16F
    lda a:$A15C
    asl a
    tax
    jsr (.loword(data_C01098),x)
@loc_C01321:
    rts

sub_C01322:
    lda f:$001D13
    beq @loc_C01338
    rep #$20
    .a16
    lda f:$001D14
    tax
    sep #$20
    .a8
    lda #$01
    sta a:$0000,x
    bra @loc_C0133B
@loc_C01338:
    jsr sub_C0133C
@loc_C0133B:
    rts

sub_C0133C:
    rep #$20
    .a16
    lda f:$001D14
    tax
    lda a:$0000,x
    and #$00FF
    bne @loc_C0139D
    lda f:$001D16
    tay
    sep #$20
    .a8
    .i16
    ldx #$0028
    lda #$08
@loc_C01357:
    xba
    lda a:$0001,y
    sec
    sbc #$98
    sta f:oamBuffer,x
    lda a:$0002,y
    sta f:oamBuffer+1,x
    lda a:$0003,y
    sta f:oamBuffer+2,x
    lda a:$0004,y
    sta f:oamBuffer+3,x
    iny
    iny
    iny
    iny
    dex
    dex
    dex
    dex
    xba
    dec a
    bne @loc_C01357
    lda f:oamHighBuffer
    ora #$80
    sta f:oamHighBuffer
    lda #$AA
    sta f:oamHighBuffer+1
    lda f:oamHighBuffer+2
    ora #$2A
    sta f:oamHighBuffer+2
@loc_C0139D:
    sep #$20
    rts

sub_C013A0:
    jsr sub_C013FD
    inc a:$A181
    inc a:$A1D0
    lda a:$A16A
    cmp a:$A181
    beq sub_C013CD
    lda a:$A1CE
    .a8
    bit #$80
    beq @loc_C013C1
    and #$7F
    cmp a:$A1D0
    beq sub_C013CD
    bra loc_C013FC
@loc_C013C1:
    and #$7F
    cmp a:$A1D0
    bne loc_C013FC
    inc a:$A15D
    bra loc_C013FC

sub_C013CD:
    lda f:$001D00
    .a8
    ora #$01
    sta f:$001D00
    lda a:$A197
    sta a:$A17D
    lda a:$A17C
    inc a
    inc a
    sta a:$A17C
    inc a:$A15D
    rep #$20
    .a16
    lda a:$A17E
    asl a
    asl a
    asl a
    clc
    adc #$4000
    sta a:$A18C
    sep #$20
    .a8
    jsr sub_C0197C

loc_C013FC:
    rts

sub_C013FD:
    lda a:$A17D
    sta a:$A157
    lda a:$A17C
    sta a:$A156
    ldx a:$A17E
    phx
    jsr sub_C01BC0
    plx
    inx
    inc a:$A156
    phx
    jsr sub_C01BC0
    plx
    dec a:$A156
    inc a:$A157
    inx
    stx a:$A17E
    lda a:$A157
    sta a:$A17D
    lda a:$A156
    sta a:$A17C
    rts

sub_C01431:
    jsr sub_C0146A
    jsr sub_C01450
    rep #$20
    .a16
    lda a:$A18C
    sta f:$001D06
    lda a:$A18E
    and #$00FF
    clc
    adc a:$A18C
    sta a:$A18C
    sep #$20
    .a8
    rts

sub_C01450:
    rep #$20
    .a16
    lda a:$A189
    clc
    adc #$0020
    sta a:$A189
    lda #$0020
    sep #$20
    .a8
    jsr sub_C01936
    lda #$10
    sta a:$A18E
    rts

sub_C0146A:
    .a8
    lda #$02
    sta a:$A171
    ldy a:$A189
    .i16
    ldx #$9400
    jsr sub_C014C6
    rts

sub_C01479:
    .a8
    lda #$38
    sta a:$A171
    .i16
    ldy #$9000
    ldx #$9400
    jsr sub_C014C6
    rep #$20
    .a16
    lda #$4910
    sta f:$001D06
    clc
    adc #$01C0
    sta a:$A18C
    lda #$0000
    sta a:$A18E
    lda #$0380
    jsr sub_C01936
    lda #$9000
    sta a:$A189
    lda a:$A162
    and #$00FF
    cmp #$0002
    bne @loc_C014C0
    ldx #$4F00
    stx a:$1D06
    lda #$0200
    jsr sub_C01936
@loc_C014C0:
    sep #$20
    .a8
    stz a:$A181
    rts

sub_C014C6:
    .a8
    lda #$10
@loc_C014C8:
    xba
    lda a:$0000,y
    sta a:$0000,x
    inx
    iny
    xba
    dec a
    bne @loc_C014C8
    dec a:$A171
    bne sub_C014C6
    rts

sub_C014DB:
    rep #$20
    .a16
    lda #$0008
@loc_C014E0:
    stz a:$0000,x
    inx
    inx
    dec a
    bne @loc_C014E0
    sep #$20
    .a8
    rts

sub_C014EB:
    lda f:$001D05
    .a8
    cmp #$07
    bne @loc_C014F9
    jsr sub_C0040F
    dec a:$A15C
@loc_C014F9:
    jsr sub_C0159E
    jsr sub_C0151A
    jsr sub_C01521
    inc a:$A15D
    lda a:$A162
    cmp #$01
    bne @loc_C01519
    jsr sub_C00968
    lda f:$001D04
    ora #$20
    sta f:$001D04
@loc_C01519:
    rts

sub_C0151A:
    .i16
    ldy #$0000
    .a8
    lda #$0E
    bra loc_C01526

sub_C01521:
    .i16
    ldy #$0010
    .a8
    lda #$0E

loc_C01526:
    pha
    jsr sub_C01539
    rep #$20
    .a16
    tya
    clc
    adc #$0010
    tay
    sep #$20
    .a8
    pla
    dec a
    bne loc_C01526
    rts

sub_C01539:
    .a8
    lda #$08
    sta a:$A175
    ldx a:$A182
@loc_C01541:
    lda #$FF
    sec
    sbc a:$9400,y
    pha
    and f:data_D2D480,x
    ora a:$9400,y
    sta a:$9000,y
    inx
    iny
    pla
    and f:data_D2D480,x
    ora a:$9400,y
    sta a:$9000,y
    inx
    iny
    dec a:$A175
    bne @loc_C01541
    lda #$08
    sta a:$A175
    rep #$20
    .a16
    tya
    clc
    adc #$0010
    tay
    sep #$20
    .a8
    ldx a:$A182
@loc_C01578:
    lda #$FF
    sec
    sbc a:$9400,y
    pha
    and f:data_D2D480,x
    ora a:$9400,y
    sta a:$9000,y
    iny
    inx
    pla
    and f:data_D2D480,x
    ora a:$9400,y
    sta a:$9000,y
    iny
    inx
    dec a:$A175
    bne @loc_C01578
    rts

sub_C0159E:
    .i16
    ldy #$9400
    .a8
    lda #$00
    xba
    lda f:$7EA24E
    tax
    lda f:$7EA24F,x
    xba
    lda #$00
    rep #$20
    .a16
    lsr a
    sta a:$A182
    sep #$20
    .a8
    rts

sub_C015B9:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$20
    sta a:$A176
@loc_C015C4:
    lda #$0C
@loc_C015C6:
    xba
    lda a:$9000,y
    sta a:$9404,x
    sta a:$9405,x
    inx
    inx
    iny
    xba
    dec a
    bne @loc_C015C6
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    dec a:$A176
    bne @loc_C015C4
    ldx #$0000
    ldy #$0000
    lda #$20
    sta a:$A176
@loc_C015EF:
    rep #$20
    .a16
    lda #$0000
    sta a:$9400,x
    sta a:$9402,x
    sta a:$941C,x
    sta a:$941E,x
    sep #$20
    .a8
    lda #$0C
@loc_C01604:
    xba
    lda a:$9000,y
    ora a:$9402,x
    sta a:$9402,x
    lda a:$9000,y
    ora a:$9406,x
    sta a:$9406,x
    inx
    inx
    iny
    xba
    dec a
    bne @loc_C01604
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    dec a:$A176
    bne @loc_C015EF
    rts

sub_C0162C:
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$20
    sta a:$A176
@loc_C01637:
    lda #$0C
@loc_C01639:
    xba
    lda a:$9000,y
    rol a
    ora a:$9404,x
    sta a:$9404,x
    lda a:$9000,y
    lsr a
    ora a:$9404,x
    sta a:$9404,x
    inx
    inx
    iny
    xba
    dec a
    bne @loc_C01639
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    dec a:$A176
    bne @loc_C01637
    rts

sub_C01663:
    rts

sub_C01664:
    lda a:$A1CE
    .a8
    and #$7F
    bne @loc_C0167D
    lda f:$001D05
    cmp #$05
    beq @loc_C0167D
    jsr sub_C013CD
    lda #$07
    sta a:$A15D
    bra @loc_C016B7
@loc_C0167D:
    lda #$20
    sta a:$A176
    .i16
    ldx #$0000
    txy
@loc_C01686:
    lda a:$A1A4,x
    inx
    phx
    rep #$20
    .a16
    and #$00FF
    sec
    sbc #$0080
    asl a
    asl a
    sta a:$A1C7
    asl a
    clc
    adc a:$A1C7
    tax
    sep #$20
    .a8
    lda #$0C
@loc_C016A3:
    xba
    lda f:Gfx_DialogueFont,x
    sta a:$9000,y
    iny
    inx
    xba
    dec a
    bne @loc_C016A3
    plx
    dec a:$A176
    bne @loc_C01686
@loc_C016B7:
    rts

sub_C016B8:
    .i16
    ldx #$0000
    .a8
    lda #$80
@loc_C016BD:
    sta a:$A1A4,x
    inx
    cpx #$0021
    bne @loc_C016BD
    lda a:$A16A
    sec
    sbc a:$A181
    sta a:$A1CA
    stz a:$A1CE
    lda a:textStreamPtr+2
    ldy a:textStreamPtr
    phb
    pha
    plb
    ldx #$0000
@loc_C016DF:
    lda f:$001D00
    and #$80
    beq @loc_C016EA
    brl loc_C017B0
@loc_C016EA:
    lda a:$0000,y
    iny
    cmp #$7F
    bne @loc_C016F5
    brl loc_C017B0
@loc_C016F5:
    cmp #$D3
    bcs @loc_C0170D
    cmp #$80
    bcs @loc_C0172B
    cmp #$5F
    bcc @loc_C01730
    phx
    rep #$20
    .a16
    and #$00FF
    sec
    sbc #$0060
    bra @loc_C01717
@loc_C0170D:
    phx
    rep #$20
    and #$00FF
    sec
    sbc #$00C3
@loc_C01717:
    asl a
    tax
    lda f:data_C77299,x
    sta f:$7EA173
    plx
    sep #$20
    .a8
    jsr sub_C017C7
    lda f:$7EA174
@loc_C0172B:
    jsr sub_C017C7
    bra @loc_C016DF
@loc_C01730:
    pha
    lda f:$7EA212
    ora #$01
    sta f:$7EA212
    pla
    sec
    sbc #$53
    bcc @loc_C01772
    cmp #$0A
    bcs @loc_C01772
    pha
    cmp #$05
    bcs @loc_C01754
    lda f:$001D00
    ora #$08
    sta f:$001D00
@loc_C01754:
    pla
    rep #$20
    .a16
    pha
    txa
    sta f:$7EA173
    pla
    and #$00FF
    asl a
    tax
    jsr (.loword(data_C01A22),x)
    rep #$20
    lda f:$7EA173
    tax
    sep #$20
    .a8
    brl @loc_C016DF
@loc_C01772:
    lda f:$001D00
    bit #$08
    beq @loc_C0179B
    and #$F7
    sta f:$001D00
    lda f:$7EA1D3
    sta f:textStreamPtr+2
    pha
    plb
    rep #$20
    .a16
    lda f:$7EA1D1
    inc a
    sta f:textStreamPtr
    tay
    sep #$20
    .a8
    brl @loc_C016DF
@loc_C0179B:
    dey
    bra loc_C017BA

sub_C0179E:
    plx
    lda f:$7EA1C6
    bne loc_C017BA
    .a8
    lda #$00
    sta f:$7EA1C5
    inc a
    sta f:$7EA1C6

loc_C017B0:
    lda f:$7EA1CE
    .a8
    ora #$80
    sta f:$7EA1CE

loc_C017BA:
    plb
    rep #$20
    .a16
    tya
    sta a:textStreamPtr
    sep #$20
    .a8
    stz a:$A1D0
    rts

sub_C017C7:
    phb
    pha
    .a8
    lda #$7E
    pha
    plb
    pla
    sta a:$A1A4,x
    inx
    inc a:$A1CE
    lda a:$A1CA
    dec a:$A1CA
    plb
    dec a
    bne @loc_C01803
    lda f:$001D00
    bit #$08
    beq sub_C0179E
    ora #$01
    and #$F7
    sta f:$001D00
    rep #$20
    .a16
    lda f:$7EA1D1
    inc a
    tay
    sep #$20
    .a8
    lda f:$7EA1D3
    sta f:textStreamPtr+2
    bra sub_C0179E
@loc_C01803:
    rts

sub_C01804:
    rep #$20
    .a16
    lda #$099E
    sta f:$7EA1D5
    jsr sub_C0190A
    rts

sub_C01811:
    rep #$20
    .a16
    lda #$0864
    sta f:$7EA1D5
    jsr sub_C0190A
    rts

sub_C0181E:
    rep #$20
    .a16
    lda #$0800
    sta f:$7EA1D5
    jsr sub_C0190A
    rts

sub_C0182B:
    rep #$20
    .a16
    lda f:textStreamPtr+1
    sta f:$7EA1D2
    tya
    sta f:$7EA1D1
    lda a:$0000,y
    pha
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    pla
    and #$00FF
    asl a
    asl a
    sta a:$A199
    asl a
    clc
    adc a:$A199
    tax
    lda #$A22F
    sta f:textStreamPtr
    tay
    sep #$20
    .a8
    phy
    lda #$0C
    .i16
    ldy #$0000
@loc_C01865:
    xba
    lda a:$CC00,x
    sta a:$A22F,y
    inx
    iny
    xba
    dec a
    bne @loc_C01865
    sta a:$A22F,y
    ply
    rts

sub_C01877:
    rts

sub_C01878:
    sep #$20
    .a8
    lda #$00
    sta f:$7EA1D4
    rep #$20
    .a16
    rts

sub_C01883:
    lda a:$0000,y
    iny
    .a16
    and #$00FF
    sta f:$7EA1CE
    sta f:$7EA173
    rts

sub_C01893:
    sep #$20
    .a8
    lda a:$0000,y
    iny
    jsr sub_C018FB
    rts

sub_C0189D:
    sep #$20
    .a8
    lda a:$0000,y
    iny
    pha
    jsr sub_C018FB
    lda #$00
    xba
    lda f:$7EA1D4
    tax
    inc a
    sta f:$7EA1D4
    pla
    sta f:$7EA1D7,x
    rts

sub_C018BA:
    tya
    sta f:$7EA1D5
    lda f:$001D00
    .a16
    ora #$0080
    sta f:$001D00
    phx
    phy
    lda f:$7EA1D4
    and #$00FF
    tay
    lda f:$7EA1CE
    and #$00FF
    pha
    dec a
    tax
    lda f:$7EA1A4,x
    and #$00FF
    cmp #$00CC
    beq @loc_C018ED
    pla
    bra @loc_C018EF
@loc_C018ED:
    pla
    dec a
@loc_C018EF:
    sep #$20
    .a8
    tyx
    sta f:$7EA1D7,x
    rep #$20
    .a16
    ply
    plx
    rts

sub_C018FB:
    phb
    pha
    .a8
    lda #$7E
    pha
    plb
    pla
    sta a:$A1CE
    sta a:$A173
    plb
    rts

sub_C0190A:
    rep #$20
    .a16
    lda f:textStreamPtr+1
    sta f:$7EA1D2
    tya
    sta f:$7EA1D1
    lda a:$0000,y
    and #$00FF
    asl a
    clc
    adc f:$7EA1D5
    tax
    lda f:EventScripts_High,x
    sta f:textStreamPtr
    tay
    sep #$20
    .a8
    lda #$CA
    pha
    plb
    rts

sub_C01936:
    php
    rep #$20
    .a16
    sta f:$001D08
    plp
    rts

sub_C0193F:
    .i16
    ldx #$4910
    lda f:$001D05
    .a8
    cmp #$07
    bne @loc_C01957
    ldx #$65A0
    lda a:$A162
    cmp #$01
    beq @loc_C01957
    ldx #$6590
@loc_C01957:
    stx a:$A18C
    ldx #$0122
    lda a:$A162
    cmp #$02
    bne @loc_C01967
    ldx #$01E0
@loc_C01967:
    stx a:$A17E
    lda a:$A197
    sta a:$A17D
    lda a:$A196
    sta a:$A17C
    stz a:$A180
    stz a:$A15D

sub_C0197C:
    stz a:$A181
    stz a:$A186
    .i16
    ldx #$9000
    stx a:$A189
    lda a:$A16C
    sta a:$A193
    .a8
    lda #$68
    sta a:$A15B
    lda #$48
    sta a:$A19F
    rts

sub_C01999:
    .i16
    ldy #$0000
    .a8
    lda #$04
    ldx #$0000
@loc_C019A1:
    xba
    lda a:$CC6A,x
    sta a:$A136,y
    inx
    iny
    xba
    dec a
    bne @loc_C019A1
    jsl sub_C754DB
    jsr sub_C019C7
    rep #$20
    .a16
    lda #$A1E0
    sta f:textStreamPtr
    sep #$20
    .a8
    lda #$7E
    sta f:textStreamPtr+2
    rts

sub_C019C7:
    .i16
    ldy #$0000
    ldx #$0000
    .a8
    lda #$06
@loc_C019CF:
    xba
    lda a:$A136,y
    iny
    cmp #$00
    bne @loc_C019E4
    lda #$80
    sta a:$A1E0,x
    inx
    xba
    dec a
    bne @loc_C019CF
    iny
    xba
@loc_C019E4:
    xba
    dey
    inc a
@loc_C019E7:
    xba
    lda a:$A136,y
    iny
    clc
    adc #$B5
    sta a:$A1E0,x
    inx
    xba
    dec a
    bne @loc_C019E7
    stz a:$A1E0,x
    txy
    ldx #$0000
@loc_C019FE:
    lda f:data_C77B6A,x
    sta a:$A1E0,y
    php
    inx
    iny
    plp
    bne @loc_C019FE
    rts

data_C01A0C:
    .addr .loword(sub_C0113F)
    .addr .loword(sub_C01150)
    .addr .loword(sub_C01157)
    .addr .loword(sub_C0115E)
    .addr .loword(sub_C01165)
    .addr .loword(sub_C014EB)
    .addr .loword(sub_C01175)
    .addr .loword(sub_C0118B)
    .addr .loword(sub_C0126F)
    .addr .loword(sub_C012BE)
    .addr .loword(sub_C012FF)

data_C01A22:
    .addr .loword(sub_C01877)
    .addr .loword(sub_C01804)
    .addr .loword(sub_C01811)
    .addr .loword(sub_C0181E)
    .addr .loword(sub_C0182B)
    .addr .loword(sub_C01878)
    .addr .loword(sub_C01883)
    .addr .loword(sub_C0189D)
    .addr .loword(sub_C018BA)
    .addr .loword(sub_C01893)

data_C01A36:
    .byte $A0, $65, $00, $67, $80, $69, $00, $6B

data_C01A3E:
    .byte $C0, $00, $00, $01, $00, $01, $C0, $00

sub_C01A46:
    .a8
    lda #$00
    xba
    lda a:$A160
    asl a
    tax
    jsr (.loword(data_C01BB7),x)
    rts

sub_C01A52:
    .i16
    ldx #$0003
@loc_C01A55:
    lda z:$D8,x
    .a8
    and #$80
    bne @loc_C01A5F
    dex
    bne @loc_C01A55
    inx
@loc_C01A5F:
    dex
    lda #$00
    xba
    txa
    asl a
    tax
    stx a:$A182
    stz a:$A200
    jsr sub_C01B55
    stz a:$A201
    inc a:$A160
    rts

sub_C01A76:
    jsr sub_C01A96
    rts

sub_C01A7A:
    phb
    .a8
    lda #$00
    pha
    plb
    lda #$80
    tsb a:$1D04
    plb
    lda #$02
    trb a:$A187
    stz a:$A160
    stz a:$A170
    lda #$51
    sta a:$A170
    rts

sub_C01A96:
    sep #$10
    .i8
    jsl sub_C08000
    rep #$10
    .i16
    ldx a:$A182
    lda z:$43,x
    bne @loc_C01AAC
    .a8
    lda #$02
    trb a:$A187
    bra @loc_C01ACE
@loc_C01AAC:
    xba
    lda a:$A187
    bit #$02
    bne @loc_C01ACE
    xba
    cmp #$80
    jsr sub_C01ACF
    cmp #$40
    jsr sub_C01AF1
    cmp #$02
    jsr sub_C01B20
    cmp #$01
    jsr sub_C01B3B
    lda #$02
    tsb a:$A187
@loc_C01ACE:
    rts

sub_C01ACF:
    bne @loc_C01AF0
    pha
    rep #$20
    .a16
    lda a:$A200
    and #$00FF
    inc a
    asl a
    clc
    adc a:$A1D5
    sta a:$A1D5
    sta f:textStreamPtr
    sep #$20
    .a8
    inc a:$A160
    jsr sub_C01BA5
    pla
@loc_C01AF0:
    rts

sub_C01AF1:
    bne @loc_C01B1F
    pha
    ldx a:$A1D5
    phb
    lda a:textStreamPtr+2
    pha
    plb
    lda a:$0000,x
    ora a:$0001,x
    beq @loc_C01B1D
    rep #$20
    .a16
    lda f:$7EA1D5
    sta f:textStreamPtr
    sep #$20
    .a8
    lda f:$7EA160
    inc a
    sta f:$7EA160
    jsr sub_C01BAF
@loc_C01B1D:
    plb
    pla
@loc_C01B1F:
    rts

sub_C01B20:
    bne @loc_C01B3A
    pha
    jsr sub_C01B55
    lda a:$A200
    dec a
    .a8
    cmp #$FF
    bne @loc_C01B32
    lda a:$A1D4
    dec a
@loc_C01B32:
    sta a:$A200
    tay
    jsr sub_C01B55
    pla
@loc_C01B3A:
    rts

sub_C01B3B:
    bne @loc_C01B54
    pha
    jsr sub_C01B55
    lda a:$A200
    inc a
    cmp a:$A1D4
    bcc @loc_C01B4C
    .a8
    lda #$00
@loc_C01B4C:
    sta a:$A200
    tay
    jsr sub_C01B55
    pla
@loc_C01B54:
    rts

sub_C01B55:
    jsr sub_C01BAA
    .a8
    lda #$00
    xba
    lda a:$A200
    tax
    lda a:$A1D7,x
    sta a:$A173
    lda a:$A1D8,x
    sec
    sbc a:$A173
    tay
    stz a:$A174
    lda a:$A180
    rep #$20
    .a16
    xba
    lsr a
    clc
    adc #$0044
    clc
    adc a:$A173
    adc a:$A173
    tax
    sep #$20
    .a8
@loc_C01B85:
    lda a:$9C01,x
    eor #$08
    sta a:$9C01,x
    lda a:$9C41,x
    eor #$08
    sta a:$9C41,x
    inx
    inx
    dey
    bne @loc_C01B85
    lda f:$001D04
    ora #$44
    sta f:$001D04
    rts

sub_C01BA5:
    pha
    .a8
    lda #$06
    bra loc_C01BB2

sub_C01BAA:
    pha
    .a8
    lda #$04
    bra loc_C01BB2

sub_C01BAF:
    pha
    .a8
    lda #$05

loc_C01BB2:
    jsr sub_C029D2
    pla
    rts

data_C01BB7:
    .addr .loword(sub_C01A52)
    .addr .loword(sub_C01A76)
    .addr .loword(sub_C01A7A)

sub_C01BBD:
    .i16
    ldx #$0000

sub_C01BC0:
    phb
    phy
    .a8
    lda #$7E
    pha
    plb
    lda #$00
    xba
    lda a:$A156
    dec a
    rep #$20
    .a16
    asl a
    asl a
    asl a
    asl a
    asl a
    adc a:$A157
    asl a
    clc
    adc #$9C00
    tay
    lda a:$0000,y
    pha
    txa
    eor #$2000
    sta a:$0000,y
    pla
    and #$DFFF
    tax
    sep #$20
    .a8
    ply
    plb
    lda #$44
    jsr sub_C00FFA
    rts

sub_C01BF7:
    php
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$00
    pha
    plb
    jsr sub_C01CBE
    jsr sub_C01C1A
    lda a:$1D05
    cmp #$07
    bne @loc_C01C12
    lda #$5A
    bra @loc_C01C14
@loc_C01C12:
    lda #$5E
@loc_C01C14:
    trb a:$1D04
    plb
    plp
    rtl

sub_C01C1A:
    lda a:$1D05
    .a8
    cmp #$07
    beq @loc_C01C74
    lda a:$1D11
    and #$08
    beq @loc_C01C2B
    jsr sub_C01C75
@loc_C01C2B:
    lda a:$1D04
    and #$40
    beq @loc_C01C74
    .i16
    ldx #$5820
    lda a:$1D11
    and #$01
    beq @loc_C01C47
    ldx #$5800
    stx a:VMADDL
    ldx #$9400
    bra @loc_C01C4D
@loc_C01C47:
    stx a:VMADDL
    ldx #$9C00
@loc_C01C4D:
    stx a:A1TL7
    ldx a:$1D1A
    stx a:DASL7
    sep #$20
    lda #$01
    sta a:DMAP7
    lda #$18
    sta a:BBAD7
    lda #$7E
    sta a:A1B7
    lda a:$1D04
    and #$BD
    sta a:$1D04
    lda #$80
    sta a:MDMAEN
@loc_C01C74:
    rts

sub_C01C75:
    lda f:$7EA187
    .a8
    and #$01
    bne @loc_C01C82
    lda #$60
    trb a:$1D04
@loc_C01C82:
    lda #$40
    trb a:$1D04
    lda #$08
    trb a:$1D11
    rep #$20
    .a16
    .i16
    ldx #$5820
    stx a:VMADDL
    lda #$0000
    sta f:$7E9000
    lda #$9000
    sta a:A1TL7
    lda a:$1D1A
    sta a:DASL7
    sep #$20
    .a8
    lda #$09
    sta a:DMAP7
    lda #$18
    sta a:BBAD7
    lda #$7E
    sta a:A1B7
    lda #$80
    sta a:MDMAEN
    rts

sub_C01CBE:
    lda a:$1D11
    .a8
    and #$04
    beq @loc_C01CC8
    jsr sub_C01D52
@loc_C01CC8:
    lda a:$1D04
    and #$02
    beq @loc_C01CDD
    jsr sub_C01CDE
    jsr sub_C01D24
    lda a:$1D04
    and #$F5
    sta a:$1D04
@loc_C01CDD:
    rts

sub_C01CDE:
    lda a:$1D05
    .a8
    cmp #$07
    bne @loc_C01D23
    .i16
    ldy #$9400
    ldx a:$1D06
    lda #$02
@loc_C01CED:
    pha
    phx
    stx a:VMADDL
    ldx a:$1D08
    stx a:DASL7
    lda #$01
    sta a:DMAP7
    lda #$18
    sta a:BBAD7
    sty a:A1TL7
    lda #$7E
    sta a:A1B7
    lda #$80
    sta a:MDMAEN
    rep #$20
    .a16
    pla
    clc
    adc a:$1D18
    tax
    tya
    clc
    adc a:$1D08
    tay
    sep #$20
    .a8
    pla
    dec a
    bne @loc_C01CED
@loc_C01D23:
    rts

sub_C01D24:
    lda a:$1D05
    .a8
    cmp #$07
    beq @loc_C01D51
    ldx a:$1D06
    stx a:VMADDL
    ldx a:$1D08
    stx a:DASL7
    lda #$01
    sta a:DMAP7
    lda #$18
    sta a:BBAD7
    .i16
    ldx #$9400
    stx a:A1TL7
    lda #$7E
    sta a:A1B7
    lda #$80
    sta a:MDMAEN
@loc_C01D51:
    rts

sub_C01D52:
    lda f:$001D11
    .a8
    and #$FB
    sta f:$001D11
    .i16
    ldx #$7440
    stx a:VMADDL
    lda #$01
    sta a:DMAP7
    ldx #$9400
    stx a:A1TL7
    jsr sub_C01D81
    ldx #$7540
    stx a:VMADDL
    lda #$09
    sta a:DMAP7
    ldx #$9500
    stx a:A1TL7

sub_C01D81:
    .i16
    ldx #$0100
    stx a:DASL7
    .a8
    lda #$18
    sta a:BBAD7
    lda #$7E
    sta a:A1B7
    lda #$80
    sta a:MDMAEN
    rts

sub_C01D97:
    php
    phb
    phd
    sep #$20
    .a8
    rep #$10
    .i16
    phx
    pha
    ldy #$0000
    phy
    pld
    lda f:$0019FE
    sta f:$7EA21F
    jsr sub_C02910
    jsr sub_C02955
    jsl sub_C00EBF
    pla
    pha
    jsr sub_C0281E
    pla
    rep #$20
    .a16
    and #$00FF
    sep #$20
    .a8
    tax
    lda f:data_C02A60,x
    ply
@loc_C01DCA:
    sta f:$7EA202
    sty a:$A22B
    pha
    jsr sub_C02910
    lda #$10
    trb a:$A212
    jsr sub_C028A6
    lda #$00
    xba
    pla
    asl a
    tax
    jsr (.loword(data_C02A7A),x)
    lda #$81
    sta f:NMITIMEN
    jsr sub_C02930
@loc_C01DEF:
    lda f:HVBJOY
    and #$80
    bne @loc_C01DEF
@loc_C01DF7:
    lda f:HVBJOY
    and #$80
    beq @loc_C01DF7
    jsr sub_C01E94
    jsr sub_C028D9
    jsr sub_C01ED1
    lda a:$A201
    inc a
    sta a:$A201
    cmp #$04
    bne @loc_C01E1C
    stz a:$A201
    jsr sub_C02BD9
    jsr sub_C02B06
@loc_C01E1C:
    lda a:$A20A
    and #$01
    beq @loc_C01DEF
    lda a:$A210
    cmp #$FF
    beq @loc_C01E30
    sta a:$A202
    jmp @loc_C01DCA
@loc_C01E30:
    jsr sub_C02910
    lda a:$A202
    cmp #$0A
    beq @loc_C01E43
    cmp #$03
    beq @loc_C01E43
    lda #$01
    jsr sub_C029D2
@loc_C01E43:
    lda #$80
    tsb a:$A20A
    jsr sub_C02781
    jsr sub_C025AD
    lda #$80
    trb a:$A20A
    lda #$01
    sta f:NMITIMEN
    rep #$20
    .a16
    lda a:$A21D
    sta f:$000102
    lda a:$A21B
    sta f:$000100
    sep #$20
    .a8
    lda #$01
    sta f:$001D05
    lda #$00
    sta f:$7EA162
    sta f:$001D04
    sta f:$001D00
    lda a:$A21F
    sta f:$0019FE
    lda f:eventFlags+246
    beq @loc_C01E90
    jsl data_C7D000
@loc_C01E90:
    pld
    plb
    plp
    rtl

sub_C01E94:
    .a8
    lda #$02
    bit a:$A20A
    beq @loc_C01EAD
    lda a:$A202
    cmp #$05
    bne @loc_C01EAA
    jsr sub_C02082
    jsr sub_C0279E
    bra @loc_C01EAD
@loc_C01EAA:
    jsr sub_C025AD
@loc_C01EAD:
    lda #$04
    bit a:$A20A
    beq @loc_C01ECB
    jsr sub_C01F5B
    lda #$1E
    sta f:CGADD
    lda a:$A22D
    sta f:CGDATA
    lda a:$A22E
    sta f:CGDATA
@loc_C01ECB:
    lda #$06
    trb a:$A20A
    rts

sub_C01ED1:
    lda a:$A202
    .a8
    cmp #$04
    bne @loc_C01EFC
    dec a:$A19F
    bne @loc_C01EFC
    lda #$00
    xba
    jsr sub_C01F18
@loc_C01EE3:
    lda a:$9C03,x
    eor #$30
    sta a:$9C03,x
    inx
    inx
    inx
    inx
    dey
    bne @loc_C01EE3
    lda #$0A
    sta a:$A19F
    lda #$04
    tsb a:$A20A
@loc_C01EFC:
    rts

sub_C01EFD:
    .a8
    lda #$00
    xba
    jsr sub_C01F18
@loc_C01F03:
    lda a:$9C03,x
    ora #$30
    sta a:$9C03,x
    inx
    inx
    inx
    inx
    dey
    bne @loc_C01F03
    lda #$04
    tsb a:$A20A
    rts

sub_C01F18:
    lda a:$A212
    .a8
    bit #$20
    beq @loc_C01F23
    lda #$03
    bra @loc_C01F27
@loc_C01F23:
    lda f:$0019FE
@loc_C01F27:
    asl a
    tax
    lda f:data_C02A58,x
    pha
    lda f:data_C02A59,x
    tay
    pla
    tax
    rts

sub_C01F36:
    .i16
    ldx #$0000
    ldy #$0080
    rep #$20
    .a16
    lda #$F8F8
@loc_C01F41:
    sta a:$9C00,x
    inx
    inx
    stz a:$9C00,x
    inx
    inx
    dey
    bne @loc_C01F41
    sep #$20
    .a8
    ldy #$0020
@loc_C01F53:
    stz a:$9C00,x
    inx
    dey
    bne @loc_C01F53
    rts

sub_C01F5B:
    phb
    .a8
    lda #$00
    pha
    plb
    .i16
    ldx #$0000
    stx a:OAMADDL
    lda #$00
    sta a:DMAP7
    lda #$04
    sta a:BBAD7
    ldx #$9C00
    stx a:A1TL7
    lda #$7E
    sta a:A1B7
    ldx #$0220
    stx a:DASL7
    lda #$80
    sta a:MDMAEN
    plb
    rts

sub_C01F88:
    .a8
    lda #$80
    trb a:$A20A
    lda #$00
    sta a:$A20C
    xba
    stz a:$A201
    rts

sub_C01F97:
    rep #$20
    .a16
    lda #$4000
    sta f:VMADDL
    lda #$0400
    sta a:$A191
    lda #$FC00
    sta a:$A194
    sep #$20
    .a8
    jsr sub_C025C8
    lda #$20
    sta f:CGADD
    .i16
    ldx #$FBE0
    stx a:$A194
    ldx #$0020
    stx a:$A191
    jsr sub_C025F7
    ldy #$0000
    lda #$08
    sta a:$A176
@loc_C01FCE:
    lda #$08
    sta a:$A171
@loc_C01FD3:
    phy
    jsr sub_C0205A
    rep #$20
    .a16
    pla
    clc
    adc #$0008
    tay
    sep #$20
    .a8
    dec a:$A171
    bne @loc_C01FD3
    rep #$20
    .a16
    tya
    clc
    adc #$00C0
    tay
    sep #$20
    .a8
    dec a:$A176
    bne @loc_C01FCE
    rep #$20
    .a16
    lda #$4800
    sta f:VMADDL
    lda #$0800
    sta a:$A191
    lda #$9000
    sta a:$A194
    sep #$20
    .a8
    jsr sub_C025CC
    rts
