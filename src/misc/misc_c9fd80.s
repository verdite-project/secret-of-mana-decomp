; misc/misc_c9fd80.s
; C9:FD80-C9:FFDB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C9"

.export sub_C9FD9D, sub_C9FDDC, sub_C9FE17, sub_C9FE4D, sub_C9FE62, sub_C9FE68, sub_C9FE74
.export sub_C9FE7A, sub_C9FEAB, sub_C9FECD, sub_C9FF05, sub_C9FF21

sub_C9FD80:
    phb
    .a8
    lda #$7E
    pha
    plb
    lda #$7D
    sta a:$A170
    lda #$01
    sta f:dialogueDmaFlags
    lda #$00
    xba
    lda a:$A161
    asl a
    tax
    jsr (.loword(data_C9FFE1),x)
    plb
    rtl

sub_C9FD9D:
    .a8
    lda #$7E
    xba
    lda #$C7
    .i16
    ldx #$C1C0
    ldy #$9400
    jsl Lz_DecompressFar
    rep #$20
    .a16
    lda #$4800
    sta f:dialogueTileVram
    lda #$0400
    sta f:dialogueTileSize
    lda #$0800
    sta f:dialogueTilemapSize
    sep #$20
    .a8
    lda f:dialogueRequests
    ora #$07
    sta f:dialogueRequests
    ldx #$0002
    stx a:$A18F
    jsr sub_C9FF80
    inc a:$A161
    rts

sub_C9FDDC:
    .i16
    ldx #$0800
@loc_C9FDDF:
    stz a:$93FF,x
    dex
    bne @loc_C9FDDF
    phb
    .a8
    lda #$00
    pha
    plb
    lda #$44
    tsb a:dialogueRequests
    rep #$20
    .a16
    stz a:$003E
    lda #$001C
    sta a:$0040
    ldy #$0000
    ldx #$0000
    sep #$20
    .a8
    lda #$06
@loc_C9FE04:
    xba
    lda f:data_C9FFDB,x
    sta a:bgPaletteShadow+2,y
    inx
    iny
    xba
    dec a
    bne @loc_C9FE04
    plb
    inc a:$A161
    rts

sub_C9FE17:
    jsr sub_C9FFCE
    ldx a:$A18F
    stx a:$A19B
    ldy a:$A173
@loc_C9FE23:
    .a8
    lda #$00
    xba
    lda a:$9000,y
    sec
    sbc #$7C
    bcs @loc_C9FE30
    lda #$04
@loc_C9FE30:
    asl a
    tax
    jsr (.loword(data_C9FFEF),x)
    bcc @loc_C9FE23
    sty a:$A173
    lda #$03
    sta a:$A20C
    lda f:dialogueRequests
    ora #$44
    sta f:dialogueRequests
    inc a:$A161
    rts

sub_C9FE4D:
    iny
    rep #$20
    .a16
    lda a:$9000,y
    iny
    and #$00FF
    asl a
    clc
    adc a:$A18F
    sta a:$A19B
    sep #$20
    .a8
    rts

sub_C9FE62:
    iny
    stz a:$A171
    clc
    rts

sub_C9FE68:
    iny
    inc a:$A161
    stz a:$A171
    jsr sub_C9FFB7
    sec
    rts

sub_C9FE74:
    iny
    jsr sub_C9FFB7
    sec
    rts

sub_C9FE7A:
    ldx a:$A19B
    lda a:$9000,y
    iny
    .a8
    cmp #$20
    beq @loc_C9FE8E
    cmp #$2E
    beq @loc_C9FE92
    sec
    sbc #$40
    bra @loc_C9FE94
@loc_C9FE8E:
    lda #$00
    bra @loc_C9FE94
@loc_C9FE92:
    lda #$1B
@loc_C9FE94:
    rep #$20
    .a16
    and #$00FF
    asl a
    clc
    adc #$2100
    sta a:$9400,x
    inx
    inx
    txa
    sta a:$A19B
    sep #$20
    .a8
    clc
    rts

sub_C9FEAB:
    lda a:$A20C
    dec a
    .a8
    and #$01
    sta a:$A20C
    bne loc_C9FECC
    lda f:$000040
    inc a
    sta f:$000040
    inc a:$A171
    lda a:$A171
    and #$0F
    bne loc_C9FECC
    dec a:$A161

loc_C9FECC:
    rts

sub_C9FECD:
    lda a:$A20C
    dec a
    .a8
    and #$01
    sta a:$A20C
    bne @loc_C9FF04
    lda f:$000040
    inc a
    sta f:$000040
    inc a:$A171
    lda a:$A171
    pha
    and #$0F
    bne @loc_C9FEFC
    jsr sub_C9FFCE
    jsr sub_C9FFB7
    lda f:dialogueRequests
    ora #$44
    sta f:dialogueRequests
@loc_C9FEFC:
    pla
    cmp #$00
    bne loc_C9FECC
    inc a:$A161
@loc_C9FF04:
    rts

sub_C9FF05:
    stz a:$A170
    stz a:$A161
    .a8
    lda #$00
    sta f:dialogueDmaFlags
    sta f:$000040
    rep #$20
    .a16
    lda #$0536
    sta f:dialogueTilemapSize
    sep #$20
    .a8
    rts

sub_C9FF21:
    jsl Fx_InitFieldEffectFar
    stz a:$A161
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$04
    sta a:$A175
@loc_C9FF33:
    lda #$20
@loc_C9FF35:
    xba
    lda f:data_DCFF80,x
    sta a:$9400,y
    inx
    iny
    xba
    dec a
    bne @loc_C9FF35
    phx
    lda #$00
    ldx #$0020
@loc_C9FF49:
    sta a:$9400,y
    iny
    dex
    bne @loc_C9FF49
    plx
    dec a:$A175
    bne @loc_C9FF33
    sta a:$9400,y
    lda #$05
    sta a:dialogueDmaFlags
    lda f:dialogueRequests
    ora #$04
    sta f:dialogueRequests
    rep #$20
    .a16
    lda f:textStreamPtr
    inc a
    inc a
    sta f:textStreamPtr
    sep #$20
    .a8
    stz a:$A170
    lda #$04
    sta f:dialogueDmaFlags
    rts

sub_C9FF80:
    .i16
    ldx #$0000
    stx a:$A173
    rep #$20
    .a16
    lda f:textStreamPtr
    tay
    sep #$20
    .a8
    lda f:textStreamPtr+2
    phb
    pha
    plb
    ldx #$0000
@loc_C9FF99:
    lda a:$0000,y
    sta f:$7E9000,x
    inx
    iny
    cmp #$7E
    bne @loc_C9FF99
    lda #$00
    sta f:$7E9000,x
    rep #$20
    .a16
    tya
    sta f:textStreamPtr
    sep #$20
    .a8
    plb
    rts

sub_C9FFB7:
    rep #$20
    .a16
    lda a:$A18F
    clc
    adc #$0080
    cmp #$0800
    bcc @loc_C9FFC8
    lda #$0002
@loc_C9FFC8:
    sta a:$A18F
    sep #$20
    .a8
    rts

sub_C9FFCE:
    ldx a:$A18F
    .a8
    lda #$40
@loc_C9FFD3:
    stz a:$9400,x
    inx
    dec a
    bne @loc_C9FFD3
    rts
