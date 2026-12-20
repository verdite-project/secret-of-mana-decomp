; module_b/module_b_c057c9.s
; C0:57C9-C0:6400
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export sub_C057C9, sub_C058AF, sub_C058B9, sub_C058C8, sub_C058DB, sub_C058F1, sub_C05907
.export sub_C05921, sub_C0595F, sub_C05990, sub_C0599D, sub_C05A87, sub_C05AFD, sub_C05B20
.export sub_C05B40, sub_C05B75, sub_C05BA4, sub_C05BB6, sub_C05BC0, sub_C05BCA, sub_C05D46

sub_C057C9:
    sep #$20
    .a8
    lda #$01
    sta a:dialogueUpdating
    jsl Jump_Dialogue_UpdateSingleLine
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    lda #$0300
    tcd
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    jsr sub_C038A0
    lda z:$80
    bmi @loc_C057FA
    lda a:dialogueRequests
    bit #$01
    beq @loc_C057F4
    jmp @loc_C05828
@loc_C057F4:
    lda z:$A0
    beq @loc_C057FE
    dec z:$A0
@loc_C057FA:
    plp
    plb
    pld
    rtl
@loc_C057FE:
    lda z:$A2
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    tay
    sep #$20
    .a8
    lda a:$FE00,y
    bne @loc_C0581E
    jmp @loc_C058A1
@loc_C0581E:
    lda a:dialogueRequestLog
    bit #$20
    bne @loc_C0582C
    jsr sub_C05BEA
@loc_C05828:
    plp
    plb
    pld
    rtl
@loc_C0582C:
    inc z:$A2
    lda z:$A2
    cmp #$0C
    bne @loc_C05836
    stz z:$A2
@loc_C05836:
    lda a:$FE00,y
    bpl @loc_C05859
    lda #$60
    sta a:$FE00,y
    lda z:$A3
    beq @loc_C05859
    rep #$20
    .a16
    lda a:$FE10,y
    tax
    lda a:$FE12,y
    bit a:$E190,x
    sep #$20
    .a8
    bne @loc_C05859
    lda #$00
    sta a:$FE01,y
@loc_C05859:
    inc z:$A3
    sep #$20
    lda #$7E
    sta a:textStreamPtr+2
    ldx #$FF69
    stx a:textStreamPtr
    phy
    lda #$1E
    sta z:$A4
@loc_C0586D:
    lda a:$FE01,y
    sta a:$0000,x
    iny
    inx
    dec z:$A4
    bne @loc_C0586D
    ply
    dec z:$9F
    lda z:$9F
    asl a
    asl a
    asl a
    eor #$FF
    sta f:WRMPYA
    lda a:$FE00,y
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta z:$A0
    lda #$00
    sta a:$FE00,y
    plp
    plb
    pld
    rtl
@loc_C058A1:
    lda a:dialogueRequestLog
    bit #$20
    beq @loc_C058AB
    jsr sub_C05BF8
@loc_C058AB:
    plp
    plb
    pld
    rtl

sub_C058AF:
    jsr sub_C05CCF
    .i16
    ldx #$62E2
    jsr sub_C05C2A
    rtl

sub_C058B9:
    phx
    jsr sub_C05CCF
    jsr sub_C05C06
    .i16
    ldx #$62F3
    jsr sub_C05C2A
    plx
    rtl

sub_C058C8:
    pha
    jsr sub_C05D08
    pla
    sta z:$D0
    stz z:$D1
    jsr sub_C05C6C
    .i16
    ldx #$6294
    jsr sub_C05C2A
    rtl

sub_C058DB:
    jsr sub_C05CCF
    .a8
    lda #$55
    sta a:$FE00,y
    iny
    lda z:$A6
    sta a:$FE00,y
    iny
    .i16
    ldx #$62A0
    jsr sub_C05C2A
    rtl

sub_C058F1:
    jsr sub_C05CCF
    .a8
    lda #$55
    sta a:$FE00,y
    iny
    lda z:$A6
    sta a:$FE00,y
    iny
    .i16
    ldx #$62C6
    jsr sub_C05C2A
    rtl

sub_C05907:
    jsr sub_C05D08
    ldx z:$85
    .a8
    lda #$00
    xba
    lda a:$E1C8,x
    asl a
    tax
    rep #$20
    .a16
    lda f:data_C05DEB,x
    tax
    sep #$20
    .a8
    jsr sub_C05C2A
    rtl

sub_C05921:
    lda a:$E1E7,x
    .a8
    cmp #$83
    bcc @loc_C05929
    rtl
@loc_C05929:
    sty z:$CC
    lda #$07
    sta z:$AA
    stz z:$AB
@loc_C05931:
    clc
    rol z:$CC
    bcs @loc_C0593B
@loc_C05936:
    dec z:$AA
    bpl @loc_C05931
    rtl
@loc_C0593B:
    rep #$20
    .a16
    lda z:$AA
    asl a
    tax
    lda f:data_C05E49,x
    pha
    sep #$20
    .a8
    jsr sub_C05CCF
    dey
    lda a:$FE00,y
    lsr a
    sta a:$FE00,y
    iny
    ldx z:$85
    jsr sub_C05C06
    plx
    jsr sub_C05C2A
    bra @loc_C05936

sub_C0595F:
    .i16
    ldx #$FFE2
    .a8
    lda #$0B
    sta z:$B2
@loc_C05966:
    rep #$20
    .a16
    txa
    clc
    adc #$001E
    tax
    sep #$20
    .a8
    lda a:$FE00,x
    beq @loc_C0597D
    lda a:$FE1D,x
    cmp #$01
    bne @loc_C0597D
    rtl
@loc_C0597D:
    dec z:$B2
    bne @loc_C05966
    jsr sub_C05D08
    lda #$01
    sta a:$FE1C,y
    ldx #$62A3
    jsr sub_C05C2A
    rtl

sub_C05990:
    jsr sub_C05D08
    jsr sub_C05C06
    .i16
    ldx #$62B7
    jsr sub_C05C2A
    rtl

sub_C0599D:
    lda a:$E1E7,x
    .a8
    cmp #$83
    bcc @loc_C059A5
    rtl
@loc_C059A5:
    phy
    phx
    jsr sub_C05CCF
    jsr sub_C05A7F
    .i16
    ldx #$628C
    jsr sub_C05C2A
    ldx z:$85
    rep #$20
    .a16
    lda a:$E182,x
    sta z:$D0
    sep #$20
    .a8
    jsr sub_C05C6C
    lda #$C1
    sta a:$FE00,y
    iny
    ldx z:$85
    rep #$20
    .a16
    lda a:$E184,x
    sta z:$D0
    sep #$20
    .a8
    jsr sub_C05C6C
    jsr sub_C05CCF
    jsr sub_C05A7F
    ldx #$6290
    jsr sub_C05C2A
    ldx z:$85
    lda a:$E186,x
    sta z:$D0
    jsr sub_C05C38
    lda #$C1
    sta a:$FE00,y
    iny
    ldx z:$85
    lda a:$E1FB,x
    php
    lda a:$E187,x
    sta z:$D0
    jsr sub_C05C38
    plp
    bmi @loc_C05A36
    jsr sub_C05CCF
    jsr sub_C05A7F
    ldx #$62D2
    jsr sub_C05C2A
    ldx z:$85
    rep #$20
    .a16
    lda a:$E18D,x
    sta z:$D0
    sep #$20
    .a8
    jsr sub_C05C6C
    jsr sub_C05CCF
    jsr sub_C05A7F
    ldx z:$85
    rep #$20
    .a16
    lda a:$E1C8,x
    sta z:$D0
    sep #$20
    .a8
    jsr sub_C05C6C
    ldx #$62D7
    jsr sub_C05C2A
@loc_C05A36:
    ldx z:$85
    lda a:$E1A1,x
    sta z:$D8
    ldy #$5DDB
    sty z:$B4
    lda #$07
    sta z:$D0
    lda #$80
    sta z:$CC
    lda #$C0
    sta z:$B6
@loc_C05A4E:
    lda z:$CC
    bit z:$D8
    bne @loc_C05A5D
@loc_C05A54:
    dec z:$D0
    lsr z:$CC
    bne @loc_C05A4E
    ply
    plx
    rtl
@loc_C05A5D:
    lda #$00
    xba
    lda z:$D0
    asl a
    phy
    tay
    rep #$20
    .a16
    lda [$B4],y
    sep #$20
    .a8
    ply
    tax
    jsr sub_C05CCF
    jsr sub_C05A7F
    phx
    ldx z:$85
    jsr sub_C05C06
    plx
    jsr sub_C05C2A
    bra @loc_C05A54

sub_C05A7F:
    dey
    .a8
    lda #$30
    sta a:$FE00,y
    iny
    rts

sub_C05A87:
    lda a:$E1E7,x
    .a8
    cmp #$83
    bcc @loc_C05A8F
    rtl
@loc_C05A8F:
    phx
    phy
    .i16
    ldy #$5DBB
    sty z:$B4
    ldy z:$98
    sty z:$D8
    sep #$20
    lda a:$E1FB,x
    bmi @loc_C05AA7
    lda z:$D9
    and #$7F
    sta z:$D9
@loc_C05AA7:
    rep #$20
    .a16
    lda #$000F
    sta z:$D0
    lda #$8000
    sta z:$CC
    sep #$20
    .a8
    lda #$C0
    sta z:$B6
    rep #$20
    .a16
@loc_C05ABB:
    lda z:$CC
    bit z:$D8
    bne @loc_C05ACC
@loc_C05AC1:
    dec z:$D0
    lsr z:$CC
    bne @loc_C05ABB
    ply
    plx
    sep #$20
    .a8
    rtl
@loc_C05ACC:
    lda z:$D0
    asl a
    phy
    tay
    lda [$B4],y
    ply
    tax
    sep #$20
    jsr sub_C05CCF
    dey
    lda #$C0
    sta a:$FE00,y
    iny
    phx
    ldx z:$85
    rep #$20
    .a16
    txa
    sta a:$FE0F,y
    lda a:$E190,x
    sta a:$FE11,y
    sep #$20
    .a8
    jsr sub_C05C06
    plx
    jsr sub_C05C2A
    rep #$20
    .a16
    bra @loc_C05AC1

sub_C05AFD:
    jsr sub_C05D08
    .a8
    lda #$56
    sta a:$FE00,y
    iny
    ldx z:$83
    lda a:$E170,x
    sta a:$FE00,y
    iny
    .i16
    ldx #$6251
    jsr sub_C05C2A
    lda z:$9D
    jsr sub_C05C38
    lda #$00
    sta a:$FE00,y
    rtl

sub_C05B20:
    stx z:$B4
    jsr sub_C05CCF
    jsr sub_C05C06
    .i16
    ldx #$6256
    jsr sub_C05C2A
    ldx z:$B4
    lda a:$E181,x
    inc a

sub_C05B34:
    jsr sub_C05C38
    .i16
    ldx #$6263
    jsr sub_C05C2A
    ldx z:$B4
    rts

sub_C05B40:
    stx z:$B4
    jsr sub_C05CCF
    jsr sub_C05C06
    .i16
    ldx #$6265
    jsr sub_C05C2A
    jsr sub_C05CCF
    ldx z:$B4
    lda a:$E19C,x
    pha
    lda a:$E1E4,x
    rep #$20
    .a16
    and #$0007
    asl a
    tax
    lda f:data_C05DFB,x
    tax
    sep #$20
    .a8
    jsr sub_C05C2A
    ldx #$6256
    jsr sub_C05C2A
    pla
    jmp sub_C05B34

sub_C05B75:
    stx z:$B4
    jsr sub_C05CCF
    jsr sub_C05C06
    .i16
    ldx #$6279
    jsr sub_C05C2A
    jsr sub_C05CCF
    .a8
    lda #$56
    sta a:$FE00,y
    iny
    ldx z:$B4
    lda a:$E177,x
    clc
    adc #$2A
    sta a:$FE00,y
    iny
    ldx #$6256
    jsr sub_C05C2A
    lda z:$9D
    jsr sub_C05B34
    rtl

sub_C05BA4:
    asl a
    tax
    rep #$20
    .a16
    lda f:data_C05E59,x
    tax
    sep #$20
    .a8
    jsr sub_C05D08
    jsr sub_C05C2A
    rtl

sub_C05BB6:
    jsr sub_C05CCF
    .i16
    ldx #$6310
    jsr sub_C05C2A
    rtl

sub_C05BC0:
    jsr sub_C05CCF
    .i16
    ldx #$6303
    jsr sub_C05C2A
    rtl

sub_C05BCA:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    asl a
    tax
    lda #$0300
    tcd
    lda f:data_C05E0B,x
    tax
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    jsr sub_C05D08
    jsr sub_C05C2A
    plp
    plb
    pld
    rtl

sub_C05BEA:
    .i16
    ldy #$637D
    sty a:textStreamPtr
    .a8
    lda #$C0
    sta a:textStreamPtr+2
    stz z:$A3
    rts

sub_C05BF8:
    .i16
    ldy #$637F
    sty a:textStreamPtr
    .a8
    lda #$C0
    sta a:textStreamPtr+2
    stz z:$9F
    rts

sub_C05C06:
    lda a:$E1FB,x
    bmi @loc_C05C19
    .a8
    lda #$54
    sta a:$FE00,y
    iny
    lda a:$E1E7,x
    sta a:$FE00,y
    iny
    rts
@loc_C05C19:
    lda #$57
    sta a:$FE00,y
    iny
    lda a:$E1E7,x
    sec
    sbc #$80
    sta a:$FE00,y
    iny
    rts

sub_C05C2A:
    lda f:Stub_Ui_Init,x
    beq @loc_C05C37
    sta a:$FE00,y
    iny
    inx
    bra sub_C05C2A
@loc_C05C37:
    rts

sub_C05C38:
    sta z:$AC
    stz z:$A4
    stz z:$A6
@loc_C05C3E:
    sec
    .a8
    sbc #$0A
    bmi @loc_C05C47
    inc z:$A4
    bra @loc_C05C3E
@loc_C05C47:
    clc
    adc #$0A
@loc_C05C4A:
    dec a
    bmi @loc_C05C51
    inc z:$A6
    bra @loc_C05C4A
@loc_C05C51:
    lda z:$A4
    clc
    adc #$B5
    cmp #$B5
    beq @loc_C05C62
    sta z:$A4
    lda z:$A4
    sta a:$FE00,y
    iny
@loc_C05C62:
    lda z:$A6
    clc
    adc #$B5
    sta a:$FE00,y
    iny
    rts

sub_C05C6C:
    phx
    phy
    .a8
    lda #$C0
    sta z:$B6
    .i16
    ldy #$5CC5
    rep #$20
    .a16
    stz z:$B4
    ldx #$0000
    lda #$0005
    sta z:$B0
@loc_C05C81:
    lda [$B4],y
    sta z:$AC
    lda #$00B5
    sta z:$A4,x
    lda z:$D0
@loc_C05C8C:
    sec
    sbc z:$AC
    bmi @loc_C05C95
    inc z:$A4,x
    bra @loc_C05C8C
@loc_C05C95:
    clc
    adc z:$AC
    sta z:$D0
    iny
    iny
    inx
    dec z:$B0
    bne @loc_C05C81
    sep #$20
    .a8
    lda #$04
    sta z:$B2
    ldx #$0000
@loc_C05CAA:
    lda z:$A4,x
    cmp #$B5
    bne @loc_C05CB5
    inx
    dec z:$B2
    bne @loc_C05CAA
@loc_C05CB5:
    inc z:$B2
    ply
@loc_C05CB8:
    lda z:$A4,x
    sta a:$FE00,y
    iny
    inx
    dec z:$B2
    bne @loc_C05CB8
    plx
    rts
    .byte $10, $27, $E8, $03, $64, $00, $0A, $00, $01, $00

sub_C05CCF:
    lda z:$9F
    .a8
    cmp #$0C
    bne @loc_C05CD8
    .i16
    ldy #$0186
@loc_C05CD8:
    lda z:$A1
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    rep #$20
    .a16
    nop
    nop
    nop
    lda f:RDMPYL
    tay
    jsr sub_C05D33
    sep #$20
    .a8
    lda #$60
    sta a:$FE00,y
    iny
    inc z:$9F
    inc z:$A1
    lda z:$A1
    cmp #$0C
    bne @loc_C05D07
    lda #$00
    sta z:$A1
@loc_C05D07:
    rts

sub_C05D08:
    lda z:$A2
    dec a
    bpl @loc_C05D0F
    .a8
    lda #$0B
@loc_C05D0F:
    sta z:$A2
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    rep #$20
    .a16
    nop
    nop
    nop
    lda f:RDMPYL
    tay
    jsr sub_C05D33
    sep #$20
    .a8
    lda #$60
    sta a:$FE00,y
    iny
    inc z:$9F
    rts

sub_C05D33:
    phx
    phy
    .i16
    ldx #$000F
    .a16
    lda #$0000
@loc_C05D3B:
    sta a:$FE00,y
    iny
    iny
    dex
    bne @loc_C05D3B
    ply
    plx
    rts

sub_C05D46:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    lda #$0300
    tcd
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    ldx #$FE00
    lda #$0000
    ldy #$0100
@loc_C05D60:
    sta a:$0000,x
    inx
    inx
    dey
    bne @loc_C05D60
    lda #$0400
    sta z:$B4
@loc_C05D6D:
    ldx z:$B4
    rep #$20
    stz a:$E1F1,x
    stz a:$E1F3,x
    stz a:$E1F5,x
    lda a:$E190,x
    and #$F7EC
    sta a:$E190,x
    sep #$20
    .a8
    stz a:$E059,x
    lda a:$E02C,x
    beq @loc_C05D9B
    rep #$20
    .a16
    lda a:$E190,x
    bit #$4160
    sep #$20
    .a8
    bne @loc_C05D9B
    bra @loc_C05DA1
@loc_C05D9B:
    lda #$01
    jsl sub_C10024
@loc_C05DA1:
    dec z:$B5
    dec z:$B5
    bpl @loc_C05D6D
    lda #$00
    sta z:$A0
    sta z:$9F
    sta z:$A2
    sta z:$A1
    sta z:$A3
    jsl Jump_Dialogue_Reset
    plp
    plb
    pld
    rtl
    .incbin "rom/C05DBB.bin", $0, $30

data_C05DEB:
    .incbin "rom/C05DBB.bin", $30, $10

data_C05DFB:
    .incbin "rom/C05DBB.bin", $40, $10

data_C05E0B:
    .incbin "rom/C05DBB.bin", $50, $3E

data_C05E49:
    .incbin "rom/C05DBB.bin", $8E, $10

data_C05E59:
    .incbin "rom/C05DBB.bin", $9E, $12

Text_BattleMessages:
    .incbin "assets/event/battle_messages.bin"
    .incbin "rom/C0637D.bin"
