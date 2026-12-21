; cutscene/staff_roll_unused.s
; C9:FD80-CA:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C9"

; Dead duplicate of Credits_Update, relocated with its own CreditsDup_StepHandlers,
; CreditsDup_CharHandlers and CreditsDup_Colours (the code differs from the CC copy only in
; relocated addresses); nothing in the ROM refers to it.
CreditsDup_Update:
    phb
    .a8
    lda #$7E
    pha
    plb
    lda #TEXT_CODE_CREDITS
    sta a:.loword(dialogueCode)
    lda #DIALOGUE_DMA_STAGING_TILEMAP
    sta f:dialogueDmaFlags
    lda #$00
    xba
    lda a:.loword(creditsStep)
    asl a
    tax
    jsr (.loword(CreditsDup_StepHandlers),x)
    plb
    rtl

; Dead duplicate of Credits_LoadFont.
CreditsDup_LoadFont:
    .a8
    lda #$7E
    xba
    lda #^TitleFont_Lz
    .i16
    ldx #.loword(TitleFont_Lz)
    ldy #.loword(uiTileStaging)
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
    ora #DIALOGUE_REQ_STREAM|DIALOGUE_REQ_TILES|DIALOGUE_REQ_UPLOAD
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
@clearLoop:
    stz a:.loword(creditsTilemap-1),x
    dex
    bne @clearLoop
    phb
    .a8
    lda #$00
    pha
    plb
    lda #DIALOGUE_REQ_TILEMAP|DIALOGUE_REQ_UPLOAD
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
@colourLoop:
    xba
    lda f:CreditsDup_Colours,x
    sta a:bgPaletteShadow+2,y
    inx
    iny
    xba
    dec a
    bne @colourLoop
    plb
    inc a:.loword(creditsStep)
    rts

; Dead duplicate of Credits_PrintLine.
CreditsDup_PrintLine:
    jsr CreditsDup_ClearRow
    ldx a:.loword(creditsRowOffset)
    stx a:.loword(creditsPutOffset)
    ldy a:.loword(creditsTextPos)
@charLoop:
    .a8
    lda #$00
    xba
    lda a:.loword(creditsText),y
    sec
    sbc #$7C
    bcs @callHandler
    lda #$04
@callHandler:
    asl a
    tax
    jsr (.loword(CreditsDup_CharHandlers),x)
    bcc @charLoop
    sty a:.loword(creditsTextPos)
    lda #$03
    sta a:.loword(creditsScrollPhase)
    lda f:dialogueRequests
    ora #DIALOGUE_REQ_TILEMAP|DIALOGUE_REQ_UPLOAD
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
    beq @space
    cmp #$2E
    beq @fullStop
    sec
    sbc #$40
    bra @storeGlyph
@space:
    lda #$00
    bra @storeGlyph
@fullStop:
    lda #$1B
@storeGlyph:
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
    lda a:.loword(creditsScrollPhase)
    dec a
    .a8
    and #$01
    sta a:.loword(creditsScrollPhase)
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
    lda a:.loword(creditsScrollPhase)
    dec a
    .a8
    and #$01
    sta a:.loword(creditsScrollPhase)
    bne @return
    lda f:bg3ScrollY
    inc a
    sta f:bg3ScrollY
    inc a:.loword(creditsScrollCount)
    lda a:.loword(creditsScrollCount)
    pha
    and #$0F
    bne @checkWrapped
    jsr CreditsDup_ClearRow
    jsr CreditsDup_NextRow
    lda f:dialogueRequests
    ora #DIALOGUE_REQ_TILEMAP|DIALOGUE_REQ_UPLOAD
    sta f:dialogueRequests
@checkWrapped:
    pla
    cmp #$00
    bne CreditsDup_Return
    inc a:.loword(creditsStep)
@return:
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

; Dead duplicate of Credits_LoadTiles in the duplicate credits engine.
CreditsDup_LoadTiles:
    jsl Fx_InitFieldEffectFar
    stz a:.loword(creditsStep)
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$04
    sta a:.loword(uiLoopCount)
@rowLoop:
    lda #$20
@copyLoop:
    xba
    lda f:Gfx_CreditsTiles,x
    sta a:.loword(creditsTilemap),y
    inx
    iny
    xba
    dec a
    bne @copyLoop
    phx
    lda #$00
    ldx #$0020
@zeroLoop:
    sta a:.loword(creditsTilemap),y
    iny
    dex
    bne @zeroLoop
    plx
    dec a:.loword(uiLoopCount)
    bne @rowLoop
    sta a:.loword(creditsTilemap),y
    lda #DIALOGUE_DMA_STAGING_TILEMAP|DIALOGUE_DMA_CREDITS_TILES
    sta a:dialogueDmaFlags
    lda f:dialogueRequests
    ora #DIALOGUE_REQ_UPLOAD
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
    lda #DIALOGUE_DMA_CREDITS_TILES
    sta f:dialogueDmaFlags
    rts

; Dead duplicate of Credits_CopyBlock.
CreditsDup_CopyBlock:
    .i16
    ldx #$0000
    stx a:.loword(creditsTextPos)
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
@copyLoop:
    lda a:$0000,y
    sta f:creditsText,x
    inx
    iny
    cmp #$7E
    bne @copyLoop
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
    bcc @storeRow
    lda #$0002
@storeRow:
    sta a:.loword(creditsRowOffset)
    sep #$20
    .a8
    rts

; Dead duplicate of Credits_ClearRow.
CreditsDup_ClearRow:
    ldx a:.loword(creditsRowOffset)
    .a8
    lda #$40
@clearLoop:
    stz a:.loword(creditsTilemap),x
    inx
    dec a
    bne @clearLoop
    rts

CreditsDup_Colours:
    .incbin "assets/gfx/ui/credits_colours_C9FFDB.bin"

; Step handlers by creditsStep of the duplicate credits engine (CreditsDup_Update).
CreditsDup_StepHandlers:
    .addr .loword(CreditsDup_LoadFont)
    .addr .loword(CreditsDup_ClearScreen)
    .addr .loword(CreditsDup_PrintLine)
    .addr .loword(CreditsDup_ScrollLine)
    .addr .loword(CreditsDup_ScrollOut)
    .addr .loword(CreditsDup_Finish)
    .addr .loword(CreditsDup_LoadTiles)

; Text code handlers of the duplicate credits engine (CreditsDup_PrintLine).
CreditsDup_CharHandlers:
    .addr .loword(CreditsDup_CharColumn)
    .addr .loword(CreditsDup_CharSkip)
    .addr .loword(CreditsDup_CharEndBlock)
    .addr .loword(CreditsDup_CharEndRow)
    .addr .loword(CreditsDup_CharGlyph)
    .byte $C8, $0E, $C0, $AB, $28, $6B, $FF
