; misc/misc_c9fd80.s
; C9:FD80-C9:FFDB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C9"

.export CreditsDup_LoadFont, CreditsDup_ClearScreen, CreditsDup_PrintLine, CreditsDup_CharColumn
.export CreditsDup_CharSkip, CreditsDup_CharEndBlock, CreditsDup_CharEndRow, CreditsDup_CharGlyph
.export CreditsDup_ScrollLine, CreditsDup_ScrollOut, CreditsDup_Finish, sub_C9FF21

; Dead duplicate of Credits_Update (CC:0900), relocated with its own tables at C9:FFE1 and
; C9:FFEF and colours at C9:FFDB; nothing in the ROM calls it.
CreditsDup_Update:
    phb
    .a8
    lda #$7E
    pha
    plb
    lda #$7D
    sta a:.loword(dialogueCode)
    lda #$01
    sta f:dialogueDmaFlags
    lda #$00
    xba
    lda a:.loword(creditsStep)
    asl a
    tax
    jsr (.loword(data_C9FFE1),x)
    plb
    rtl

; Dead duplicate of Credits_LoadFont.
CreditsDup_LoadFont:
    .a8
    lda #$7E
    xba
    lda #^data_C7C1C0
    .i16
    ldx #.loword(data_C7C1C0)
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
    stx a:.loword(creditsRowOffset)
    jsr CreditsDup_CopyBlock
    inc a:.loword(creditsStep)
    rts

; Dead duplicate of Credits_ClearScreen.
CreditsDup_ClearScreen:
    .i16
    ldx #$0800
@loc_C9FDDF:
    stz a:.loword(creditsTilemap-1),x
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
    stz a:bg3ScrollX
    lda #$001C
    sta a:bg3ScrollY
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
    inc a:.loword(creditsStep)
    rts

; Dead duplicate of Credits_PrintLine.
CreditsDup_PrintLine:
    jsr CreditsDup_ClearRow
    ldx a:.loword(creditsRowOffset)
    stx a:.loword(creditsPutOffset)
    ldy a:.loword(uiScratch)
@loc_C9FE23:
    .a8
    lda #$00
    xba
    lda a:.loword(creditsText),y
    sec
    sbc #$7C
    bcs @loc_C9FE30
    lda #$04
@loc_C9FE30:
    asl a
    tax
    jsr (.loword(data_C9FFEF),x)
    bcc @loc_C9FE23
    sty a:.loword(uiScratch)
    lda #$03
    sta a:.loword(menuNmiCount)
    lda f:dialogueRequests
    ora #$44
    sta f:dialogueRequests
    inc a:.loword(creditsStep)
    rts

; Dead duplicate of Credits_CharColumn.
CreditsDup_CharColumn:
    iny
    rep #$20
    .a16
    lda a:.loword(creditsText),y
    iny
    and #$00FF
    asl a
    clc
    adc a:.loword(creditsRowOffset)
    sta a:.loword(creditsPutOffset)
    sep #$20
    .a8
    rts

; Dead duplicate of Credits_CharSkip.
CreditsDup_CharSkip:
    iny
    stz a:.loword(creditsScrollCount)
    clc
    rts

; Dead duplicate of Credits_CharEndBlock.
CreditsDup_CharEndBlock:
    iny
    inc a:.loword(creditsStep)
    stz a:.loword(creditsScrollCount)
    jsr CreditsDup_NextRow
    sec
    rts

; Dead duplicate of Credits_CharEndRow.
CreditsDup_CharEndRow:
    iny
    jsr CreditsDup_NextRow
    sec
    rts

; Dead duplicate of Credits_CharGlyph.
CreditsDup_CharGlyph:
    ldx a:.loword(creditsPutOffset)
    lda a:.loword(creditsText),y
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
    sta a:.loword(creditsTilemap),x
    inx
    inx
    txa
    sta a:.loword(creditsPutOffset)
    sep #$20
    .a8
    clc
    rts

; Dead duplicate of Credits_ScrollLine.
CreditsDup_ScrollLine:
    lda a:.loword(menuNmiCount)
    dec a
    .a8
    and #$01
    sta a:.loword(menuNmiCount)
    bne CreditsDup_Return
    lda f:bg3ScrollY
    inc a
    sta f:bg3ScrollY
    inc a:.loword(creditsScrollCount)
    lda a:.loword(creditsScrollCount)
    and #$0F
    bne CreditsDup_Return
    dec a:.loword(creditsStep)

CreditsDup_Return:
    rts

; Dead duplicate of Credits_ScrollOut.
CreditsDup_ScrollOut:
    lda a:.loword(menuNmiCount)
    dec a
    .a8
    and #$01
    sta a:.loword(menuNmiCount)
    bne @loc_C9FF04
    lda f:bg3ScrollY
    inc a
    sta f:bg3ScrollY
    inc a:.loword(creditsScrollCount)
    lda a:.loword(creditsScrollCount)
    pha
    and #$0F
    bne @loc_C9FEFC
    jsr CreditsDup_ClearRow
    jsr CreditsDup_NextRow
    lda f:dialogueRequests
    ora #$44
    sta f:dialogueRequests
@loc_C9FEFC:
    pla
    cmp #$00
    bne CreditsDup_Return
    inc a:.loword(creditsStep)
@loc_C9FF04:
    rts

; Dead duplicate of Credits_Finish.
CreditsDup_Finish:
    stz a:.loword(dialogueCode)
    stz a:.loword(creditsStep)
    .a8
    lda #$00
    sta f:dialogueDmaFlags
    sta f:bg3ScrollY
    rep #$20
    .a16
    lda #$0536
    sta f:dialogueTilemapSize
    sep #$20
    .a8
    rts

; Dead duplicate of CC:0AA1 (left automatic like it).
sub_C9FF21:
    jsl Fx_InitFieldEffectFar
    stz a:.loword(creditsStep)
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$04
    sta a:.loword(uiLoopCount)
@loc_C9FF33:
    lda #$20
@loc_C9FF35:
    xba
    lda f:data_DCFF80,x
    sta a:.loword(creditsTilemap),y
    inx
    iny
    xba
    dec a
    bne @loc_C9FF35
    phx
    lda #$00
    ldx #$0020
@loc_C9FF49:
    sta a:.loword(creditsTilemap),y
    iny
    dex
    bne @loc_C9FF49
    plx
    dec a:.loword(uiLoopCount)
    bne @loc_C9FF33
    sta a:.loword(creditsTilemap),y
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
    stz a:.loword(dialogueCode)
    lda #$04
    sta f:dialogueDmaFlags
    rts

; Dead duplicate of Credits_CopyBlock.
CreditsDup_CopyBlock:
    .i16
    ldx #$0000
    stx a:.loword(uiScratch)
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
    sta f:creditsText,x
    inx
    iny
    cmp #$7E
    bne @loc_C9FF99
    lda #$00
    sta f:creditsText,x
    rep #$20
    .a16
    tya
    sta f:textStreamPtr
    sep #$20
    .a8
    plb
    rts

; Dead duplicate of Credits_NextRow.
CreditsDup_NextRow:
    rep #$20
    .a16
    lda a:.loword(creditsRowOffset)
    clc
    adc #$0080
    cmp #$0800
    bcc @loc_C9FFC8
    lda #$0002
@loc_C9FFC8:
    sta a:.loword(creditsRowOffset)
    sep #$20
    .a8
    rts

; Dead duplicate of Credits_ClearRow.
CreditsDup_ClearRow:
    ldx a:.loword(creditsRowOffset)
    .a8
    lda #$40
@loc_C9FFD3:
    stz a:.loword(creditsTilemap),x
    inx
    dec a
    bne @loc_C9FFD3
    rts
