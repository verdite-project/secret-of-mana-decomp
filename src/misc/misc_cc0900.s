; misc/misc_cc0900.s
; CC:0900-CC:0B5B
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CC"

.export sub_CC0900, sub_CC091D, sub_CC095C, sub_CC0997, sub_CC09CD, sub_CC09E2, sub_CC09E8
.export sub_CC09F4, sub_CC09FA, sub_CC0A2B, sub_CC0A4D, sub_CC0A85, sub_CC0AA1

sub_CC0900:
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
    jsr (.loword(data_CC0B61),x)
    plb
    rtl

sub_CC091D:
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
    jsr sub_CC0B00
    inc a:$A161
    rts

sub_CC095C:
    .i16
    ldx #$0800
@loc_CC095F:
    stz a:$93FF,x
    dex
    bne @loc_CC095F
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
@loc_CC0984:
    xba
    lda f:data_CC0B5B,x
    sta a:bgPaletteShadow+2,y
    inx
    iny
    xba
    dec a
    bne @loc_CC0984
    plb
    inc a:$A161
    rts

sub_CC0997:
    jsr sub_CC0B4E
    ldx a:$A18F
    stx a:$A19B
    ldy a:$A173
@loc_CC09A3:
    .a8
    lda #$00
    xba
    lda a:$9000,y
    sec
    sbc #$7C
    bcs @loc_CC09B0
    lda #$04
@loc_CC09B0:
    asl a
    tax
    jsr (.loword(data_CC0B6F),x)
    bcc @loc_CC09A3
    sty a:$A173
    lda #$03
    sta a:$A20C
    lda f:dialogueRequests
    ora #$44
    sta f:dialogueRequests
    inc a:$A161
    rts

sub_CC09CD:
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

sub_CC09E2:
    iny
    stz a:$A171
    clc
    rts

sub_CC09E8:
    iny
    inc a:$A161
    stz a:$A171
    jsr sub_CC0B37
    sec
    rts

sub_CC09F4:
    iny
    jsr sub_CC0B37
    sec
    rts

sub_CC09FA:
    ldx a:$A19B
    lda a:$9000,y
    iny
    .a8
    cmp #$20
    beq @loc_CC0A0E
    cmp #$2E
    beq @loc_CC0A12
    sec
    sbc #$40
    bra @loc_CC0A14
@loc_CC0A0E:
    lda #$00
    bra @loc_CC0A14
@loc_CC0A12:
    lda #$1B
@loc_CC0A14:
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

sub_CC0A2B:
    lda a:$A20C
    dec a
    .a8
    and #$01
    sta a:$A20C
    bne loc_CC0A4C
    lda f:$000040
    inc a
    sta f:$000040
    inc a:$A171
    lda a:$A171
    and #$0F
    bne loc_CC0A4C
    dec a:$A161

loc_CC0A4C:
    rts

sub_CC0A4D:
    lda a:$A20C
    dec a
    .a8
    and #$01
    sta a:$A20C
    bne @loc_CC0A84
    lda f:$000040
    inc a
    sta f:$000040
    inc a:$A171
    lda a:$A171
    pha
    and #$0F
    bne @loc_CC0A7C
    jsr sub_CC0B4E
    jsr sub_CC0B37
    lda f:dialogueRequests
    ora #$44
    sta f:dialogueRequests
@loc_CC0A7C:
    pla
    cmp #$00
    bne loc_CC0A4C
    inc a:$A161
@loc_CC0A84:
    rts

sub_CC0A85:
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

sub_CC0AA1:
    jsl Fx_InitFieldEffectFar
    stz a:$A161
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$04
    sta a:$A175
@loc_CC0AB3:
    lda #$20
@loc_CC0AB5:
    xba
    lda f:data_DCFF80,x
    sta a:$9400,y
    inx
    iny
    xba
    dec a
    bne @loc_CC0AB5
    phx
    lda #$00
    ldx #$0020
@loc_CC0AC9:
    sta a:$9400,y
    iny
    dex
    bne @loc_CC0AC9
    plx
    dec a:$A175
    bne @loc_CC0AB3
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

sub_CC0B00:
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
@loc_CC0B19:
    lda a:$0000,y
    sta f:$7E9000,x
    inx
    iny
    cmp #$7E
    bne @loc_CC0B19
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

sub_CC0B37:
    rep #$20
    .a16
    lda a:$A18F
    clc
    adc #$0080
    cmp #$0800
    bcc @loc_CC0B48
    lda #$0002
@loc_CC0B48:
    sta a:$A18F
    sep #$20
    .a8
    rts

sub_CC0B4E:
    ldx a:$A18F
    .a8
    lda #$40
@loc_CC0B53:
    stz a:$9400,x
    inx
    dec a
    bne @loc_CC0B53
    rts
