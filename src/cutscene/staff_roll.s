; cutscene/staff_roll.s
; CC:0900-CC:0B5B
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CC"

.export Credits_Update, Credits_LoadFont, Credits_ClearScreen, Credits_PrintLine, Credits_CharColumn
.export Credits_CharSkip, Credits_CharEndBlock, Credits_CharEndRow, Credits_CharGlyph
.export Credits_ScrollLine, Credits_ScrollOut, Credits_Finish, Credits_LoadTiles

; Staff-roll frame update, run by Dialogue_Update while dialogueCode is $7D or the next stream
; byte is $7D: sets DB = $7E (restored on exit), dialogueCode = $7D (keeps the text engine
; busy), dialogueDmaFlags = 1, and runs step creditsStep of Credits_StepHandlers. Ui_Init
; sets the step to 6 (Credits_LoadTiles), which falls back to 0; then LoadFont, ClearScreen,
; PrintLine, ScrollLine (back to PrintLine per row), ScrollOut, Finish. JSL, 8-bit A, 16-bit X.
Credits_Update:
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
    jsr (.loword(Credits_StepHandlers),x)
    plb
    rtl

; Step 0: decompresses the staff-roll font (TitleFont_Lz) to uiTileStaging (Lz_DecompressFar), queues
; it for VRAM $4800 ($400 bytes, tilemap $800 bytes, dialogueRequests bits 0-2), starts at
; row offset 2 and copies the first text block (Credits_CopyBlock). Next step.
Credits_LoadFont:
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
    jsr Credits_CopyBlock
    inc a:.loword(creditsStep)
    rts

; Step 1: clears creditsTilemap, requests its upload (dialogueRequests bits 2 and 6), sets
; bg3ScrollX = 0 and bg3ScrollY = $1C, and loads the 3 colours of Credits_Colours into
; bgPaletteShadow + 2 (DB = 0 for those writes). Next step.
Credits_ClearScreen:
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
    lda f:Credits_Colours,x
    sta a:bgPaletteShadow+2,y
    inx
    iny
    xba
    dec a
    bne @colourLoop
    plb
    inc a:.loword(creditsStep)
    rts

; Step 2: clears the current row, then prints characters of the block from creditsTextPos in
; creditsText through Credits_CharHandlers ($7C-$7F by code, bytes below $7C as glyphs) until a
; handler returns carry set ($7E or $7F); saves the position, requests the tilemap upload
; and sets creditsScrollPhase = 3 (frame toggle of the scroll steps). Next step (4 after $7E).
Credits_PrintLine:
    jsr Credits_ClearRow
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
    jsr (.loword(Credits_CharHandlers),x)
    bcc @charLoop
    sty a:.loword(creditsTextPos)
    lda #$03
    sta a:.loword(creditsScrollPhase)
    lda f:dialogueRequests
    ora #DIALOGUE_REQ_TILEMAP|DIALOGUE_REQ_UPLOAD
    sta f:dialogueRequests
    inc a:.loword(creditsStep)
    rts

; Character $7C nn: moves the glyph position to column nn of the current row. In: Y = offset
; of the $7C in creditsText. Out: Y past the operand, carry clear.
Credits_CharColumn:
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

; Character $7D: skipped; clears creditsScrollCount. Carry clear.
Credits_CharSkip:
    iny
    stz a:.loword(creditsScrollCount)
    clc
    rts

; Character $7E (end of the block): advances creditsStep once more, so that Credits_PrintLine
; moves on to ScrollOut instead of ScrollLine, and moves to the next row. Carry set.
Credits_CharEndBlock:
    iny
    inc a:.loword(creditsStep)
    stz a:.loword(creditsScrollCount)
    jsr Credits_NextRow
    sec
    rts

; Character $7F (end of row): moves to the next row. Carry set.
Credits_CharEndRow:
    iny
    jsr Credits_NextRow
    sec
    rts

; Any other character: puts its glyph at creditsPutOffset: space = tile 0, "." = $1B, others
; code - $40 (letters from 1); tilemap word $2100 + 2 * glyph; advances creditsPutOffset.
; In: Y = offset in creditsText (advanced by 1). Out: carry clear.
Credits_CharGlyph:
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

; Step 3: on every second frame (creditsScrollPhase toggle) scrolls one pixel (bg3ScrollY += 1);
; after 16 pixels goes back to step 2 (PrintLine) for the next row.
Credits_ScrollLine:
    lda a:.loword(creditsScrollPhase)
    dec a
    .a8
    and #$01
    sta a:.loword(creditsScrollPhase)
    bne Credits_Return
    lda f:bg3ScrollY
    inc a
    sta f:bg3ScrollY
    inc a:.loword(creditsScrollCount)
    lda a:.loword(creditsScrollCount)
    and #$0F
    bne Credits_Return
    dec a:.loword(creditsStep)

; Shared return (also used by Credits_ScrollOut).
Credits_Return:
    rts

; Step 4: after the end of a block, keeps scrolling one pixel every second frame, clearing
; a row every 16 pixels, until creditsScrollCount wraps to 0; then next step.
Credits_ScrollOut:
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
    jsr Credits_ClearRow
    jsr Credits_NextRow
    lda f:dialogueRequests
    ora #DIALOGUE_REQ_TILEMAP|DIALOGUE_REQ_UPLOAD
    sta f:dialogueRequests
@checkWrapped:
    pla
    cmp #$00
    bne Credits_Return
    inc a:.loword(creditsStep)
@return:
    rts

; Step 5: ends the roll: dialogueCode = 0, creditsStep = 0, dialogueDmaFlags = 0,
; bg3ScrollY = 0 and the tilemap upload size back to $536.
Credits_Finish:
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

; Step 6, the step Ui_Init leaves: calls Fx_InitFieldEffectFar, sets creditsStep = 0, builds
; 4 x (32 bytes of Gfx_CreditsTiles + 32 zero bytes) and one more zero byte at creditsTilemap
; (7E:9400) and queues the upload (dialogueRequests bit 2, dialogueDmaFlags 5 then 4), skips
; 2 bytes of the text stream and clears dialogueCode.
Credits_LoadTiles:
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

; Copies the text stream up to and including $7E to creditsText (zero-terminated), advances
; textStreamPtr past it and resets creditsTextPos to 0. Reads with DB = the stream bank.
Credits_CopyBlock:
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

; Next row: creditsRowOffset += $80, wrapping at $800 back to 2.
Credits_NextRow:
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

; Clears the 64 bytes of the current row (creditsRowOffset) in creditsTilemap.
Credits_ClearRow:
    ldx a:.loword(creditsRowOffset)
    .a8
    lda #$40
@clearLoop:
    stz a:.loword(creditsTilemap),x
    inx
    dec a
    bne @clearLoop
    rts
