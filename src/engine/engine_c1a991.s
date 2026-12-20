; engine/engine_c1a991.s
; C1:A991-C1:B93E  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export sub_C1A991, sub_C1ABC7, sub_C1ADFD, sub_C1B033, sub_C1B0EC, sub_C1B17E, sub_C1B729

sub_C1A991:
    lda f:actors+1667
    tax
    bne @loc_C1A99B
    brl @loc_C1AA4D
@loc_C1A99B:
    .a16
    lda #$6400
    sta a:VMADDL
    lda a:$0E60
    sta z:$42
    lda a:$0E62
    sta z:$52
    lda a:$0E68
    sta z:$62
    lda a:$0E6A
    sta z:$72
    lda f:actors+1666
    and #$00FF
    ora #$2000
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$6500
    sta a:VMADDL
    lda a:$0E64
    sta z:$42
    lda a:$0E66
    sta z:$52
    lda a:$0E6C
    sta z:$62
    lda a:$0E6E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1AA4D
    dex
    beq @loc_C1AA4D
    lda #$6440
    sta a:VMADDL
    lda a:$0E70
    sta z:$42
    lda a:$0E72
    sta z:$52
    lda a:$0E78
    sta z:$62
    lda a:$0E7A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6540
    sta a:VMADDL
    lda a:$0E74
    sta z:$42
    lda a:$0E76
    sta z:$52
    lda a:$0E7C
    sta z:$62
    lda a:$0E7E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C1AA4D:
    lda f:actors+2179
    tax
    bne @loc_C1AA57
    brl @loc_C1AB09
@loc_C1AA57:
    lda #$6480
    sta a:VMADDL
    lda a:$0E80
    sta z:$42
    lda a:$0E82
    sta z:$52
    lda a:$0E88
    sta z:$62
    lda a:$0E8A
    sta z:$72
    lda f:actors+2178
    and #$00FF
    ora #$2000
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    ldy #$F0
    sty a:MDMAEN
    lda #$6580
    sta a:VMADDL
    lda a:$0E84
    sta z:$42
    lda a:$0E86
    sta z:$52
    lda a:$0E8C
    sta z:$62
    lda a:$0E8E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1AB09
    dex
    beq @loc_C1AB09
    lda #$64C0
    sta a:VMADDL
    lda a:$0E90
    sta z:$42
    lda a:$0E92
    sta z:$52
    lda a:$0E98
    sta z:$62
    lda a:$0E9A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$65C0
    sta a:VMADDL
    lda a:$0E94
    sta z:$42
    lda a:$0E96
    sta z:$52
    lda a:$0E9C
    sta z:$62
    lda a:$0E9E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C1AB09:
    lda f:actors+2691
    tax
    bne @loc_C1AB13
    brl @loc_C1ABC5
@loc_C1AB13:
    lda #$6600
    sta a:VMADDL
    lda a:$0EA0
    sta z:$42
    lda a:$0EA2
    sta z:$52
    lda a:$0EA8
    sta z:$62
    lda a:$0EAA
    sta z:$72
    lda f:actors+2690
    and #$00FF
    ora #$2000
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    ldy #$F0
    sty a:MDMAEN
    lda #$6700
    sta a:VMADDL
    lda a:$0EA4
    sta z:$42
    lda a:$0EA6
    sta z:$52
    lda a:$0EAC
    sta z:$62
    lda a:$0EAE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1ABC5
    dex
    beq @loc_C1ABC5
    lda #$6640
    sta a:VMADDL
    lda a:$0EB0
    sta z:$42
    lda a:$0EB2
    sta z:$52
    lda a:$0EB8
    sta z:$62
    lda a:$0EBA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6740
    sta a:VMADDL
    lda a:$0EB4
    sta z:$42
    lda a:$0EB6
    sta z:$52
    lda a:$0EBC
    sta z:$62
    lda a:$0EBE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C1ABC5:
    pld
    rtl

sub_C1ABC7:
    lda f:actors+3203
    tax
    bne @loc_C1ABD1
    brl @loc_C1AC83
@loc_C1ABD1:
    .a16
    lda #$6680
    sta a:VMADDL
    lda a:$0EC0
    sta z:$42
    lda a:$0EC2
    sta z:$52
    lda a:$0EC8
    sta z:$62
    lda a:$0ECA
    sta z:$72
    lda f:actors+3202
    and #$00FF
    ora #$2000
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$6780
    sta a:VMADDL
    lda a:$0EC4
    sta z:$42
    lda a:$0EC6
    sta z:$52
    lda a:$0ECC
    sta z:$62
    lda a:$0ECE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1AC83
    dex
    beq @loc_C1AC83
    lda #$66C0
    sta a:VMADDL
    lda a:$0ED0
    sta z:$42
    lda a:$0ED2
    sta z:$52
    lda a:$0ED8
    sta z:$62
    lda a:$0EDA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$67C0
    sta a:VMADDL
    lda a:$0ED4
    sta z:$42
    lda a:$0ED6
    sta z:$52
    lda a:$0EDC
    sta z:$62
    lda a:$0EDE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C1AC83:
    lda f:actors+3715
    tax
    bne @loc_C1AC8D
    brl @loc_C1AD3F
@loc_C1AC8D:
    lda #$6800
    sta a:VMADDL
    lda a:$0EE0
    sta z:$42
    lda a:$0EE2
    sta z:$52
    lda a:$0EE8
    sta z:$62
    lda a:$0EEA
    sta z:$72
    lda f:actors+3714
    and #$00FF
    ora #$2000
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    ldy #$F0
    sty a:MDMAEN
    lda #$6900
    sta a:VMADDL
    lda a:$0EE4
    sta z:$42
    lda a:$0EE6
    sta z:$52
    lda a:$0EEC
    sta z:$62
    lda a:$0EEE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1AD3F
    dex
    beq @loc_C1AD3F
    lda #$6840
    sta a:VMADDL
    lda a:$0EF0
    sta z:$42
    lda a:$0EF2
    sta z:$52
    lda a:$0EF8
    sta z:$62
    lda a:$0EFA
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6940
    sta a:VMADDL
    lda a:$0EF4
    sta z:$42
    lda a:$0EF6
    sta z:$52
    lda a:$0EFC
    sta z:$62
    lda a:$0EFE
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C1AD3F:
    lda f:actors+4227
    tax
    bne @loc_C1AD49
    brl @loc_C1ADFB
@loc_C1AD49:
    lda #$6880
    sta a:VMADDL
    lda a:$0F00
    sta z:$42
    lda a:$0F02
    sta z:$52
    lda a:$0F08
    sta z:$62
    lda a:$0F0A
    sta z:$72
    lda f:actors+4226
    and #$00FF
    ora #$2000
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    ldy #$F0
    sty a:MDMAEN
    lda #$6980
    sta a:VMADDL
    lda a:$0F04
    sta z:$42
    lda a:$0F06
    sta z:$52
    lda a:$0F0C
    sta z:$62
    lda a:$0F0E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1ADFB
    dex
    beq @loc_C1ADFB
    lda #$68C0
    sta a:VMADDL
    lda a:$0F10
    sta z:$42
    lda a:$0F12
    sta z:$52
    lda a:$0F18
    sta z:$62
    lda a:$0F1A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$69C0
    sta a:VMADDL
    lda a:$0F14
    sta z:$42
    lda a:$0F16
    sta z:$52
    lda a:$0F1C
    sta z:$62
    lda a:$0F1E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C1ADFB:
    pld
    rtl

sub_C1ADFD:
    lda f:actors+4739
    tax
    bne @loc_C1AE07
    brl @loc_C1AEB9
@loc_C1AE07:
    .a16
    lda #$6A00
    sta a:VMADDL
    lda a:$0F20
    sta z:$42
    lda a:$0F22
    sta z:$52
    lda a:$0F28
    sta z:$62
    lda a:$0F2A
    sta z:$72
    lda f:actors+4738
    and #$00FF
    ora #$2000
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    .i8
    ldy #$F0
    sty a:MDMAEN
    lda #$6B00
    sta a:VMADDL
    lda a:$0F24
    sta z:$42
    lda a:$0F26
    sta z:$52
    lda a:$0F2C
    sta z:$62
    lda a:$0F2E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1AEB9
    dex
    beq @loc_C1AEB9
    lda #$6A40
    sta a:VMADDL
    lda a:$0F30
    sta z:$42
    lda a:$0F32
    sta z:$52
    lda a:$0F38
    sta z:$62
    lda a:$0F3A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6B40
    sta a:VMADDL
    lda a:$0F34
    sta z:$42
    lda a:$0F36
    sta z:$52
    lda a:$0F3C
    sta z:$62
    lda a:$0F3E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C1AEB9:
    lda f:actors+5251
    tax
    bne @loc_C1AEC3
    brl @loc_C1AF75
@loc_C1AEC3:
    lda #$6A80
    sta a:VMADDL
    lda a:$0F40
    sta z:$42
    lda a:$0F42
    sta z:$52
    lda a:$0F48
    sta z:$62
    lda a:$0F4A
    sta z:$72
    lda f:actors+5250
    and #$00FF
    ora #$2000
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    ldy #$F0
    sty a:MDMAEN
    lda #$6B80
    sta a:VMADDL
    lda a:$0F44
    sta z:$42
    lda a:$0F46
    sta z:$52
    lda a:$0F4C
    sta z:$62
    lda a:$0F4E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1AF75
    dex
    beq @loc_C1AF75
    lda #$6AC0
    sta a:VMADDL
    lda a:$0F50
    sta z:$42
    lda a:$0F52
    sta z:$52
    lda a:$0F58
    sta z:$62
    lda a:$0F5A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6BC0
    sta a:VMADDL
    lda a:$0F54
    sta z:$42
    lda a:$0F56
    sta z:$52
    lda a:$0F5C
    sta z:$62
    lda a:$0F5E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C1AF75:
    lda f:actors+5763
    tax
    bne @loc_C1AF7F
    brl @loc_C1B031
@loc_C1AF7F:
    lda #$6C00
    sta a:VMADDL
    lda a:$0F60
    sta z:$42
    lda a:$0F62
    sta z:$52
    lda a:$0F68
    sta z:$62
    lda a:$0F6A
    sta z:$72
    lda f:actors+5762
    and #$00FF
    ora #$2000
    sta z:$44
    sta z:$54
    sta z:$64
    sta z:$74
    ldy #$F0
    sty a:MDMAEN
    lda #$6D00
    sta a:VMADDL
    lda a:$0F64
    sta z:$42
    lda a:$0F66
    sta z:$52
    lda a:$0F6C
    sta z:$62
    lda a:$0F6E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    dex
    beq @loc_C1B031
    dex
    beq @loc_C1B031
    lda #$6C40
    sta a:VMADDL
    lda a:$0F70
    sta z:$42
    lda a:$0F72
    sta z:$52
    lda a:$0F78
    sta z:$62
    lda a:$0F7A
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
    lda #$6D40
    sta a:VMADDL
    lda a:$0F74
    sta z:$42
    lda a:$0F76
    sta z:$52
    lda a:$0F7C
    sta z:$62
    lda a:$0F7E
    sta z:$72
    ldy #$20
    sty z:$45
    sty z:$55
    sty z:$65
    sty z:$75
    ldy #$F0
    sty a:MDMAEN
@loc_C1B031:
    pld
    rtl

sub_C1B033:
    sep #$30
    .a8
    .i8
    bit z:$90
    bvs @loc_C1B03A
    rtl
@loc_C1B03A:
    lda z:$F4
    and #$07
    asl a
    asl a
    asl a
    tax
    phb
    lda #$7F
    pha
    plb
    jsr sub_C1B052
    sep #$20
    plb
    lda #$C0
    sta z:$90
    rtl

sub_C1B052:
    lda a:$8003,x
    bmi @loc_C1B05C
    stz z:$92
    stz z:$93
    rts
@loc_C1B05C:
    lda a:$8000,x
    bmi @loc_C1B0A8
    asl a
    bmi @loc_C1B084
@loc_C1B064:
    rep #$20
    .a16
    lda a:$8006,x
    clc
    adc #$0080
@loc_C1B06D:
    and #$01FF
    sta a:$8006,x
@loc_C1B073:
    clc
    adc a:$8002,x
    sta z:$92
    lda a:$8004,x
    ora #$0000
    sta z:$96
    sep #$20
    .a8
    rts
@loc_C1B084:
    lda a:$8001,x
    tay
    inc a
    cmp #$06
    bcc @loc_C1B08F
    lda #$00
@loc_C1B08F:
    sta a:$8001,x
    tya
    cmp #$04
    bcc @loc_C1B09F
    bne @loc_C1B09D
    lda #$02
    bra @loc_C1B09F
@loc_C1B09D:
    lda #$01
@loc_C1B09F:
    rep #$20
    .a16
    and #$0003
    xba
    lsr a
    bra @loc_C1B073
@loc_C1B0A8:
    asl a
    bmi @loc_C1B0C8
    lda a:$8001,x
    tay
    inc a
    .a8
    cmp #$03
    bcc @loc_C1B0B6
    lda #$00
@loc_C1B0B6:
    sta a:$8001,x
    .i8
    cpy #$02
    bne @loc_C1B064
    rep #$20
    .a16
    lda a:$8006,x
    sec
    sbc #$0080
    bra @loc_C1B06D
@loc_C1B0C8:
    rep #$20
    lda a:$8006,x
    bne @loc_C1B064
    sep #$20
    .a8
    lda a:$8001,x
    bpl @loc_C1B0E1
    lda z:$F4
    adc z:$F5
    and #$7F
    sta a:$8001,x
    bra @loc_C1B064
@loc_C1B0E1:
    dec a
    sta a:$8001,x
    rep #$20
    .a16
    lda #$0000
    bra @loc_C1B073

sub_C1B0EC:
    sep #$30
    .a8
    .i8
    ldx z:$1C
    txa
    bmi @loc_C1B0F6
    stz z:$90
    rtl
@loc_C1B0F6:
    lda #$40
    sta z:$90
    txa
    and #$3F
    tax
    lda f:data_C80401,x
    sec
    sbc f:data_C80400,x
    asl a
    bne @loc_C1B10C
    lda #$02
@loc_C1B10C:
    sta z:$01
    stz z:$00
    lda f:data_C80400,x
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    tax
    ldy #$0000
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    stz a:$8013
    stz a:$801B
    stz a:$8023
    stz a:$802B
    stz a:$8033
    stz a:$803B
@loc_C1B137:
    lda f:data_C80441,x
    jsr sub_C1B147
    inx
    inc z:$00
    dec z:$01
    bne @loc_C1B137
    plb
    rtl

sub_C1B147:
    sta a:$8000,y
    iny
    pha
    .a8
    lda #$00
    sta a:$8000,y
    pla
    iny
    and #$3F
    asl a
    ora #$80
    xba
    lda #$00
    rep #$20
    .a16
    sta a:$8000,y
    iny
    iny
    lda z:$00
    and #$0007
    xba
    lsr a
    lsr a
    clc
    adc #$3600
    sta a:$8000,y
    iny
    iny
    lda #$0000
    sta a:$8000,y
    iny
    iny
    sep #$20
    .a8
    rts

sub_C1B17E:
    sep #$30
    .a8
    .i8
    ldx z:$1C
    txa
    and #$40
    bne @loc_C1B18A
    stz z:$9A
    rtl
@loc_C1B18A:
    stz z:$12
    phb
    lda #$7F
    pha
    plb
    txa
    rep #$30
    .a16
    .i16
    and #$003F
    asl a
    tax
    lda f:data_C80602,x
    sec
    sbc f:data_C80600,x
    lsr a
    cmp #$0011
    bcc @loc_C1B1AB
    lda #$0010
@loc_C1B1AB:
    sta z:$10
    sep #$20
    .a8
    sta z:$9A
    rep #$20
    .a16
    lda f:data_C80600,x
    tax
    lda #$8400
    sta z:$06
    stz z:$14
@loc_C1B1BF:
    phx
    jsr sub_C1B1D0
    rep #$30
    plx
    inx
    inx
    dec z:$10
    bne @loc_C1B1BF
    sep #$30
    .a8
    .i8
    plb
    rtl

sub_C1B1D0:
    lda f:Map_ScrollPresets,x
    pha
    ldx z:$14
    .a16
    and #$03FF
    asl a
    asl a
    asl a
    asl a
    ora #$0000
    sta a:$8206,x
    pla
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    and #$0F00
    sta a:$8200,x
    pla
    lsr a
    lsr a
    and #$0300
    sep #$20
    .a8
    bne @loc_C1B203
    lda #$01
    xba
    lda z:$12
    and #$01
    bra @loc_C1B218
@loc_C1B203:
    xba
    cmp #$03
    bne @loc_C1B211
    sec
    rol a
    xba
    lda z:$12
    and #$07
    bra @loc_C1B218
@loc_C1B211:
    sec
    rol a
    xba
    lda z:$12
    and #$03
@loc_C1B218:
    inc z:$12
    rep #$20
    .a16
    sta a:$8208,x
    lda z:$06
    sta a:$8202,x
    lda #$0000
    sta a:$8204,x
    lda z:$14
    clc
    adc #$0010
    sta z:$14
    lda a:$8206,x
    sep #$20
    .a8
    pha
    lda #$00
    pha
    plb
    lda #$80
    sta a:VMAIN
    pla
    rep #$20
    .a16
    sta a:VMADDL
    lda #$3981
    sta a:DMAP7
    lda z:$06
    sta a:A1TL7
    lda #$00C0
    sta a:DASL7
    lda a:VMDATALREAD
    sep #$30
    .a8
    .i8
    lda #$7F
    sta a:A1B7
    lda #$80
    sta a:MDMAEN
    lda #$7F
    pha
    plb
    lda a:$8201,x
    cmp #$08
    bcc @loc_C1B275
    jmp sub_C1C1A1
@loc_C1B275:
    bra @loc_C1B2AD
@loc_C1B277:
    sep #$30
    ldx #$08
@loc_C1B27B:
    jsr sub_C1B2F7
    jsr sub_C1B35F
    dex
    bne @loc_C1B27B
    rts
@loc_C1B285:
    sep #$30
    ldx #$08
@loc_C1B289:
    jsr sub_C1B32A
    jsr sub_C1B392
    dex
    bne @loc_C1B289
    rts
@loc_C1B293:
    sep #$30
    ldx #$07
@loc_C1B297:
    jsr sub_C1B3C7
    dex
    bne @loc_C1B297
    jmp sub_C1B406
@loc_C1B2A0:
    sep #$30
    ldx #$07
@loc_C1B2A4:
    jsr sub_C1B3E6
    dex
    bne @loc_C1B2A4
    jmp sub_C1B406
@loc_C1B2AD:
    cmp #$04
    bcs @loc_C1B2BF
    cmp #$00
    beq @loc_C1B277
    cmp #$01
    beq @loc_C1B285
    cmp #$02
    beq @loc_C1B293
    bra @loc_C1B2A0
@loc_C1B2BF:
    beq @loc_C1B2CB
    cmp #$05
    beq @loc_C1B2CE
    cmp #$06
    beq @loc_C1B2D1
    bra @loc_C1B2E4
@loc_C1B2CB:
    jmp sub_C1B687
@loc_C1B2CE:
    jmp sub_C1B5AD
@loc_C1B2D1:
    sep #$30
    ldx #$07
@loc_C1B2D5:
    jsr sub_C1B411
    jsr sub_C1B478
    dex
    bne @loc_C1B2D5
    jsr sub_C1B411
    jmp sub_C1B406
@loc_C1B2E4:
    sep #$30
    ldx #$07
@loc_C1B2E8:
    jsr sub_C1B4DF
    jsr sub_C1B546
    dex
    bne @loc_C1B2E8
    jsr sub_C1B4DF
    jmp sub_C1B406

sub_C1B2F7:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$08
    sep #$30
    .a8
    .i8
    ldy #$00
@loc_C1B305:
    lda ($06),y
    cmp #$80
    rol a
    sta ($08),y
    iny
    lda ($06),y
    cmp #$80
    rol a
    sta ($08),y
    iny
    rep #$20
    .a16
    lda ($06),y
    sta ($08),y
    sep #$20
    .a8
    iny
    iny
    cpy #$20
    bcc @loc_C1B305
    rep #$20
    .a16
    lda z:$08
    sta z:$06
    rts

sub_C1B32A:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$08
    sep #$30
    .a8
    .i8
    ldy #$00
@loc_C1B338:
    lda ($06),y
    pha
    lsr a
    pla
    ror a
    sta ($08),y
    iny
    lda ($06),y
    pha
    lsr a
    pla
    ror a
    sta ($08),y
    iny
    rep #$20
    .a16
    lda ($06),y
    sta ($08),y
    sep #$20
    .a8
    iny
    iny
    cpy #$20
    bcc @loc_C1B338
    rep #$20
    .a16
    lda z:$08
    sta z:$06
    rts

sub_C1B35F:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$08
    sep #$30
    .a8
    .i8
    ldy #$00
@loc_C1B36D:
    rep #$20
    .a16
    lda ($06),y
    sta ($08),y
    sep #$20
    .a8
    iny
    iny
    lda ($06),y
    cmp #$80
    rol a
    sta ($08),y
    iny
    lda ($06),y
    cmp #$80
    rol a
    sta ($08),y
    iny
    cpy #$20
    bcc @loc_C1B36D
    rep #$20
    .a16
    lda z:$08
    sta z:$06
    rts

sub_C1B392:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$08
    sep #$30
    .a8
    .i8
    ldy #$00
@loc_C1B3A0:
    rep #$20
    .a16
    lda ($06),y
    sta ($08),y
    sep #$20
    .a8
    iny
    iny
    lda ($06),y
    pha
    lsr a
    pla
    ror a
    sta ($08),y
    iny
    lda ($06),y
    pha
    lsr a
    pla
    ror a
    sta ($08),y
    iny
    cpy #$20
    bcc @loc_C1B3A0
    rep #$20
    .a16
    lda z:$08
    sta z:$06
    rts

sub_C1B3C7:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$08
    sep #$30
    .a8
    .i8
    ldy #$1F
@loc_C1B3D5:
    lda ($06),y
    cmp #$80
    rol a
    sta ($08),y
    dey
    bpl @loc_C1B3D5
    rep #$20
    .a16
    lda z:$08
    sta z:$06
    rts

sub_C1B3E6:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$08
    sep #$30
    .a8
    .i8
    ldy #$1F
@loc_C1B3F4:
    lda ($06),y
    pha
    lsr a
    pla
    ror a
    sta ($08),y
    dey
    bpl @loc_C1B3F4
    rep #$20
    .a16
    lda z:$08
    sta z:$06
    rts

sub_C1B406:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$06
    rts

sub_C1B411:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$08
    .i8
    ldy #$00
    lda ($06),y
    and #$5555
    sta z:$0A
@loc_C1B424:
    iny
    iny
    lda ($06),y
    and #$5555
    sta z:$0C
    dey
    dey
    lda ($06),y
    and #$AAAA
    ora z:$0C
    sta ($08),y
    iny
    iny
    cpy #$0E
    bcc @loc_C1B424
    lda ($06),y
    and #$AAAA
    ora z:$0A
    sta ($08),y
    iny
    iny
    lda ($06),y
    and #$5555
    sta z:$0A
@loc_C1B450:
    iny
    iny
    lda ($06),y
    and #$5555
    sta z:$0C
    dey
    dey
    lda ($06),y
    and #$AAAA
    ora z:$0C
    sta ($08),y
    iny
    iny
    cpy #$1E
    bcc @loc_C1B450
    lda ($06),y
    and #$AAAA
    ora z:$0A
    sta ($08),y
    lda z:$08
    sta z:$06
    rts

sub_C1B478:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$08
    .i8
    ldy #$00
    lda ($06),y
    and #$AAAA
    sta z:$0A
@loc_C1B48B:
    iny
    iny
    lda ($06),y
    and #$AAAA
    sta z:$0C
    dey
    dey
    lda ($06),y
    and #$5555
    ora z:$0C
    sta ($08),y
    iny
    iny
    cpy #$0E
    bcc @loc_C1B48B
    lda ($06),y
    and #$5555
    ora z:$0A
    sta ($08),y
    iny
    iny
    lda ($06),y
    and #$AAAA
    sta z:$0A
@loc_C1B4B7:
    iny
    iny
    lda ($06),y
    and #$AAAA
    sta z:$0C
    dey
    dey
    lda ($06),y
    and #$5555
    ora z:$0C
    sta ($08),y
    iny
    iny
    cpy #$1E
    bcc @loc_C1B4B7
    lda ($06),y
    and #$5555
    ora z:$0A
    sta ($08),y
    lda z:$08
    sta z:$06
    rts

sub_C1B4DF:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$08
    .i8
    ldy #$1E
    lda ($06),y
    and #$5555
    sta z:$0A
@loc_C1B4F2:
    dey
    dey
    lda ($06),y
    and #$5555
    sta z:$0C
    iny
    iny
    lda ($06),y
    and #$AAAA
    ora z:$0C
    sta ($08),y
    dey
    dey
    cpy #$12
    bcs @loc_C1B4F2
    lda ($06),y
    and #$AAAA
    ora z:$0A
    sta ($08),y
    dey
    dey
    lda ($06),y
    and #$5555
    sta z:$0A
@loc_C1B51E:
    dey
    dey
    lda ($06),y
    and #$5555
    sta z:$0C
    iny
    iny
    lda ($06),y
    and #$AAAA
    ora z:$0C
    sta ($08),y
    dey
    dey
    cpy #$02
    bcs @loc_C1B51E
    lda ($06),y
    and #$AAAA
    ora z:$0A
    sta ($08),y
    lda z:$08
    sta z:$06
    rts

sub_C1B546:
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0020
    sta z:$08
    .i8
    ldy #$1E
    lda ($06),y
    and #$AAAA
    sta z:$0A
@loc_C1B559:
    dey
    dey
    lda ($06),y
    and #$AAAA
    sta z:$0C
    iny
    iny
    lda ($06),y
    and #$5555
    ora z:$0C
    sta ($08),y
    dey
    dey
    cpy #$12
    bcs @loc_C1B559
    lda ($06),y
    and #$5555
    ora z:$0A
    sta ($08),y
    dey
    dey
    lda ($06),y
    and #$AAAA
    sta z:$0A
@loc_C1B585:
    dey
    dey
    lda ($06),y
    and #$AAAA
    sta z:$0C
    iny
    iny
    lda ($06),y
    and #$5555
    ora z:$0C
    sta ($08),y
    dey
    dey
    cpy #$02
    bcs @loc_C1B585
    lda ($06),y
    and #$5555
    ora z:$0A
    sta ($08),y
    lda z:$08
    sta z:$06
    rts

sub_C1B5AD:
    rep #$20
    .a16
    lda z:$06
    pha
    jsr sub_C1B5D4
    jsr sub_C1B687
    rep #$20
    pla
    sta z:$06
    sep #$30
    .a8
    .i8
    ldx #$10
@loc_C1B5C1:
    jsr sub_C1B5D4
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0040
    sta z:$06
    sep #$20
    .a8
    dex
    bne @loc_C1B5C1
    rts

sub_C1B5D4:
    sep #$30
    .a8
    .i8
    ldy #$00
    jsr sub_C1B609
    iny
    jsr sub_C1B609
    tya
    clc
    adc #$0F
    tay
    jsr sub_C1B609
    iny
    jsr sub_C1B609
    tya
    clc
    adc #$0F
    tay
    jsr sub_C1B609
    iny
    jsr sub_C1B609
    tya
    clc
    adc #$0F
    tay
    jsr sub_C1B609
    iny
    jsr sub_C1B609
    tya
    sec
    sbc #$31
    tay
    rts

sub_C1B609:
    lda ($06),y
    jsr sub_C1B66E
    iny
    iny
    lda ($06),y
    jsr sub_C1B66E
    iny
    iny
    lda ($06),y
    jsr sub_C1B66E
    iny
    iny
    lda ($06),y
    jsr sub_C1B66E
    iny
    iny
    lda ($06),y
    jsr sub_C1B66E
    iny
    iny
    lda ($06),y
    jsr sub_C1B66E
    iny
    iny
    lda ($06),y
    jsr sub_C1B66E
    iny
    iny
    lda ($06),y
    jsr sub_C1B66E
    lda z:$0F
    sta ($06),y
    dey
    dey
    lda z:$0E
    sta ($06),y
    dey
    dey
    lda z:$0D
    sta ($06),y
    dey
    dey
    lda z:$0C
    sta ($06),y
    dey
    dey
    lda z:$0B
    sta ($06),y
    dey
    dey
    lda z:$0A
    sta ($06),y
    dey
    dey
    lda z:$09
    sta ($06),y
    dey
    dey
    lda z:$08
    sta ($06),y
    rts

sub_C1B66E:
    asl a
    rol z:$08
    asl a
    rol z:$09
    asl a
    rol z:$0A
    asl a
    rol z:$0B
    asl a
    rol z:$0C
    asl a
    rol z:$0D
    asl a
    rol z:$0E
    asl a
    rol z:$0F
    rts

sub_C1B687:
    rep #$30
    .a16
    .i16
    lda z:$06
    tax
    clc
    adc #$0040
    tay
    lda #$03C0
    mvn $7F0000,$7F0000
    sep #$30
    .a8
    .i8
    ldx #$00
@loc_C1B69B:
    jsr sub_C1B6B4
    phx
    txa
    clc
    adc #$08
    cmp #$10
    bcc @loc_C1B6A9
    and #$0F
@loc_C1B6A9:
    tax
    jsr sub_C1B6B4
    plx
    inx
    cpx #$10
    bcc @loc_C1B69B
    rts

sub_C1B6B4:
    phx
    jsr sub_C1B6BF
    plx
    phx
    jsr sub_C1B6BF
    plx
    rts

sub_C1B6BF:
    .i8
    ldy #$00
@loc_C1B6C1:
    lda ($06),y
    jsr sub_C1B6E9
    sta ($06),y
    iny
    lda ($06),y
    jsr sub_C1B6E9
    sta ($06),y
    inx
    cpx #$10
    bcc @loc_C1B6D7
    ldx #$00
@loc_C1B6D7:
    iny
    cpy #$10
    bcc @loc_C1B6C1
    rep #$20
    .a16
    lda z:$06
    clc
    adc #$0010
    sta z:$06
    sep #$20
    .a8
    rts

sub_C1B6E9:
    sta z:$00
    .i8
    cpx #$08
    bcs @loc_C1B70D
    cpx #$00
    beq @loc_C1B70C
    cpx #$01
    bne @loc_C1B6FB
@loc_C1B6F7:
    lsr z:$00
    ror a
    rts
@loc_C1B6FB:
    cpx #$07
    beq @loc_C1B6F7
    cpx #$04
    bne @loc_C1B706
    lsr z:$00
    ror a
@loc_C1B706:
    lsr z:$00
    ror a
    lsr z:$00
    ror a
@loc_C1B70C:
    rts
@loc_C1B70D:
    beq @loc_C1B70C
    cpx #$09
    bne @loc_C1B717
@loc_C1B713:
    .a8
    cmp #$80
    rol a
    rts
@loc_C1B717:
    cpx #$0F
    beq @loc_C1B713
    cpx #$0C
    bne @loc_C1B722
    cmp #$80
    rol a
@loc_C1B722:
    cmp #$80
    rol a
    cmp #$80
    rol a
    rts

sub_C1B729:
    tyx
    stx z:$10
    sep #$20
    .a8
    lda a:$E00B,x
    cmp #$80
    and #$03
    sta z:$04
    rep #$20
    .a16
    bcs @loc_C1B747
    lda #$0000
    sta z:$0A
    lda #$B800
    sta z:$0D
    bra @loc_C1B751
@loc_C1B747:
    lda #$4000
    sta z:$0A
    lda #$BC00
    sta z:$0D
@loc_C1B751:
    lda a:$E006,x
    sta z:$06
    beq @loc_C1B780
    lda a:$E002,x
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$08
    lda a:$E004,x
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:$08
    sta z:$08
    sep #$20
    .a8
    lda #$7F
    sta z:$0C
    sta z:$0F
    lda z:$06
    beq @loc_C1B785
    lda z:$07
    beq @loc_C1B781
    bne @loc_C1B789
@loc_C1B780:
    rtl
@loc_C1B781:
    jsr sub_C1B877
    rtl
@loc_C1B785:
    jsr sub_C1B78D
    rtl
@loc_C1B789:
    jsr sub_C1B929
    rtl

sub_C1B78D:
    sep #$20
    .a8
    lda z:$08
    asl a
    sta z:$02
    lda z:$09
    rol a
    bit z:$07
    bmi @loc_C1B7A4
    inc a
    cmp z:$9D
    bcc @loc_C1B7AA
    sbc z:$9D
    bra @loc_C1B7AA
@loc_C1B7A4:
    dec a
    bpl @loc_C1B7AA
    clc
    adc z:$9D
@loc_C1B7AA:
    lsr a
    sta z:$03
    ror z:$02
    lda #$01
    sta z:$05
    lda a:$E02E,x
    eor #$01
    sta a:$E02E,x
    lsr a
    bcs @loc_C1B7DF
    jsr sub_C1B81E
    bcc @loc_C1B7D9
    inc z:$05
    jsr sub_C1B81E
    bcc @loc_C1B7D9
    inc z:$05
    jsr sub_C1B81E
    bcc @loc_C1B7D9
    inc z:$05
    jsr sub_C1B81E
    bcc @loc_C1B7D9
    rts
@loc_C1B7D9:
    sep #$20
    lda #$03
    bra @loc_C1B7FE
@loc_C1B7DF:
    jsr sub_C1B810
    bcc @loc_C1B7FA
    inc z:$05
    jsr sub_C1B810
    bcc @loc_C1B7FA
    inc z:$05
    jsr sub_C1B810
    bcc @loc_C1B7FA
    inc z:$05
    jsr sub_C1B810
    bcc @loc_C1B7FA
    rts
@loc_C1B7FA:
    sep #$20
    lda #$83
@loc_C1B7FE:
    sta a:$E006,x
    lda z:$05
    asl a
    sta z:$05
    asl a
    adc z:$05
    clc
    adc #$02
    sta a:$E00A,x
    rts

sub_C1B810:
    sep #$20
    .a8
    lda z:$08
    and #$7F
    dec a
    bpl loc_C1B82B
    clc
    adc z:$9C
    bra loc_C1B82B

sub_C1B81E:
    sep #$20
    .a8
    lda z:$08
    and #$7F
    inc a
    cmp z:$9C
    bcc loc_C1B82B
    sbc z:$9C

loc_C1B82B:
    bit z:$08
    bpl @loc_C1B831
    .a8
    ora #$80
@loc_C1B831:
    sta z:$08
    and #$7F
    bit z:$02
    bpl @loc_C1B83B
    ora #$80
@loc_C1B83B:
    sta z:$02

loc_C1B83D:
    rep #$20
    .a16
    ldy z:$02
    jsr sub_C1B84B
    bcc @loc_C1B847
    rts
@loc_C1B847:
    rep #$20
    ldy z:$08

sub_C1B84B:
    lda [$0A],y
    .a16
    and #$00FF
    asl a
    asl a
    tay
    sep #$20
    .a8
    lda [$0D],y
    and #$07
    beq @loc_C1B869
    cmp #$04
    bcs @loc_C1B869
    cmp #$03
    beq @loc_C1B875
    eor z:$04
    cmp #$03
    beq @loc_C1B875
@loc_C1B869:
    iny
    iny
    lda [$0D],y
    and #$F0
    cmp #$10
    beq @loc_C1B875
    clc
    rts
@loc_C1B875:
    sec
    rts

sub_C1B877:
    sep #$20
    .a8
    lda z:$08
    and #$7F
    bit z:$06
    bmi @loc_C1B88A
    inc a
    cmp z:$9C
    bcc @loc_C1B890
    sbc z:$9C
    bra @loc_C1B890
@loc_C1B88A:
    dec a
    bpl @loc_C1B890
    clc
    adc z:$9C
@loc_C1B890:
    bit z:$08
    bpl @loc_C1B896
    ora #$80
@loc_C1B896:
    sta z:$02
    lda #$01
    sta z:$05
    lda a:$E02E,x
    eor #$01
    sta a:$E02E,x
    lsr a
    bcs @loc_C1B8C8
    jsr sub_C1B90A
    bcc @loc_C1B8C2
    inc z:$05
    jsr sub_C1B90A
    bcc @loc_C1B8C2
    inc z:$05
    jsr sub_C1B90A
    bcc @loc_C1B8C2
    inc z:$05
    jsr sub_C1B90A
    bcc @loc_C1B8C2
    rts
@loc_C1B8C2:
    sep #$20
    lda #$03
    bra @loc_C1B8E7
@loc_C1B8C8:
    jsr sub_C1B8F9
    bcc @loc_C1B8E3
    inc z:$05
    jsr sub_C1B8F9
    bcc @loc_C1B8E3
    inc z:$05
    jsr sub_C1B8F9
    bcc @loc_C1B8E3
    inc z:$05
    jsr sub_C1B8F9
    bcc @loc_C1B8E3
    rts
@loc_C1B8E3:
    sep #$20
    lda #$83
@loc_C1B8E7:
    sta a:$E007,x
    lda z:$05
    asl a
    sta z:$05
    asl a
    adc z:$05
    clc
    adc #$08
    sta a:$E00A,x
    rts

sub_C1B8F9:
    sep #$20
    .a8
    asl z:$02
    asl z:$08
    lda z:$09
    rol a
    dec a
    bpl loc_C1B91A
    clc
    adc z:$9D
    bra loc_C1B91A

sub_C1B90A:
    sep #$20
    .a8
    asl z:$02
    asl z:$08
    lda z:$09
    rol a
    inc a
    cmp z:$9D
    bcc loc_C1B91A
    sbc z:$9D

loc_C1B91A:
    lsr a
    sta z:$09
    sta z:$03
    ror z:$08
    lda z:$08
    asl a
    ror z:$02
    brl loc_C1B83D

sub_C1B929:
    sep #$20
    .a8
    lda #$00
    sta a:$E02D,x
    lda a:$E007,x
    eor #$80
    sta a:$E007,x
    lda #$20
    sta a:$E00A,x
    rts
