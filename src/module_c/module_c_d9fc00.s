; module_c/module_c_d9fc00.s
; D9:FC00-D9:FE12
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D9"

.export sub_D9FC00, sub_D9FC90, sub_D9FCBD

sub_D9FC00:
    rep #$30
    .a16
    .i16
    lda a:$1868
    and #$03FF
    pha
    and #$00FF
    tay
    pla
    xba
    and #$00FF
    bne @loc_D9FC1F
    jsr sub_D9FC73
    jsr sub_D9FC54
    jsr sub_D9FC5C
    bra @loc_D9FC44
@loc_D9FC1F:
    dec a
    bne @loc_D9FC2D
    jsr sub_D9FC5C
    jsr sub_D9FC54
    jsr sub_D9FC73
    bra @loc_D9FC48
@loc_D9FC2D:
    dec a
    bne @loc_D9FC3B
    jsr sub_D9FC73
    jsr sub_D9FC50
    jsr sub_D9FC5C
    bra @loc_D9FC48
@loc_D9FC3B:
    jsr sub_D9FC5C
    jsr sub_D9FC50
    jsr sub_D9FC73
@loc_D9FC44:
    eor #$FFFF
    inc a
@loc_D9FC48:
    clc
    adc a:$186C
    ldy a:$186A
    rtl

sub_D9FC50:
    .a16
    eor #$FFFF
    inc a

sub_D9FC54:
    clc
    adc a:$186A
    sta a:$186A
    rts

sub_D9FC5C:
    tya
    .a16
    ora #$0000
    beq @loc_D9FC6C
    eor #$FFFF
    inc a
    and #$00FF
    tax
    bra loc_D9FC74
@loc_D9FC6C:
    lda a:$186E
    and #$00FF
    rts

sub_D9FC73:
    tyx

loc_D9FC74:
    sep #$20
    .a8
    lda f:data_D97DE0,x
    sta a:WRMPYA
    lda a:$186E
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
    rep #$20
    .a16
    and #$00FF
    rts

sub_D9FC90:
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:$1847
    beq @loc_D9FCA2
    cmp #$02
    bne @loc_D9FCBA
    ldy #$0000
    bra @loc_D9FCA5
@loc_D9FCA2:
    ldy #$000C
@loc_D9FCA5:
    ldx #$0024
@loc_D9FCA8:
    lda f:$7ECC00,x
    cmp #$FE
    bcc @loc_D9FCBA
    inx
    iny
    cpy #$0030
    bcc @loc_D9FCA8
    lda #$00
    rtl
@loc_D9FCBA:
    lda #$01
    rtl

sub_D9FCBD:
    jsr sub_D9FCC1
    rtl

sub_D9FCC1:
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:$1847
    cmp #$03
    bne @loc_D9FCF2
    ldx #$0000
    txy
@loc_D9FCD0:
    lda f:weaponGrades,x
    cmp #$FF
    beq @loc_D9FCEB
    lda f:eventFlags+176,x
    cmp #$08
    bcs @loc_D9FCE6
    cmp f:eventFlags+184,x
    bcc @loc_D9FCE9
@loc_D9FCE6:
    jsr sub_D9FDFD
@loc_D9FCE9:
    iny
    iny
@loc_D9FCEB:
    inx
    cpx #$0008
    bcc @loc_D9FCD0
    rts
@loc_D9FCF2:
    rep #$30
    .a16
    lda a:$1844
    tax
    sep #$20
    .a8
    lda f:$7E0011,x
    bit #$04
    bne loc_D9FD72
    rep #$30
    .a16
    lda a:$1809
    and #$00FF
    asl a
    asl a
    tax
    jmp (.loword(data_D9FD10),x)

data_D9FD10:
    .addr .loword(sub_D9FD46)

data_D9FD12:
    .incbin "rom/D9FD12.bin"

sub_D9FD46:
    rep #$30
    .a16
    .i16
    phx
    ldx a:$1844
    lda f:$7E0010,x
    sta a:$1820
    plx
    lda f:data_D9FD12,x
    and a:$1820
    bne @loc_D9FD69
    sep #$20
    .a8
    lda a:$1809
    cmp #$03
    beq loc_D9FD82
    jmp loc_D9FDFC
@loc_D9FD69:
    sep #$20
    lda a:$1809
    dec a
    dec a
    beq loc_D9FDE4

loc_D9FD72:
    rep #$30
    .a16
    .i16
    ldx #$0000
@loc_D9FD77:
    jsr sub_D9FE08
    inx
    inx
    cpx #$0020
    bcc @loc_D9FD77
    rts

loc_D9FD82:
    rep #$30
    .a16
    .i16
    ldx #$0000
    txy
@loc_D9FD88:
    sep #$20
    .a8
    lda f:manaMagicTimerA
    beq @loc_D9FDB1
    lda f:manaMagicTimerA
    beq @loc_D9FDB1
    lda a:$1808
    bne @loc_D9FDA2
    cpx #$0001
    beq @loc_D9FDB1
    bra @loc_D9FDD8
@loc_D9FDA2:
    cpx #$0001
    bne @loc_D9FDB1
    lda f:weaponGrades,x
    cmp #$FF
    beq @loc_D9FDDD
    bra @loc_D9FDD8
@loc_D9FDB1:
    sep #$20
    lda f:weaponGrades,x
    cmp #$FF
    beq @loc_D9FDDD
    and #$C0
    beq @loc_D9FDDB
    phx
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    sec
    sbc #$0100
    asl a
    tax
    sep #$20
    .a8
    lda f:actors+28,x
    plx
    cmp #$00
    beq @loc_D9FDDB
@loc_D9FDD8:
    jsr sub_D9FDFD
@loc_D9FDDB:
    iny
    iny
@loc_D9FDDD:
    inx
    cpx #$0008
    bcc @loc_D9FD88
    rts

loc_D9FDE4:
    rep #$30
    .a16
    .i16
    ldx #$0000
@loc_D9FDE9:
    lda f:data_D9FE12,x
    and a:$1820
    beq @loc_D9FDF5
    jsr sub_D9FE08
@loc_D9FDF5:
    inx
    inx
    cpx #$000E
    bcc @loc_D9FDE9

loc_D9FDFC:
    rts

sub_D9FDFD:
    phx
    php
    rep #$30
    .a16
    .i16
    tyx
    jsr sub_D9FE08
    plp
    plx
    rts

sub_D9FE08:
    lda a:$18A0,x
    .a16
    ora #$4000
    sta a:$18A0,x
    rts
