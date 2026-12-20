; misc/misc_cc0900.s
; CC:0900-CC:0B5B
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CC"

.export Credits_Update, Credits_LoadFont, Credits_ClearScreen, Credits_PrintLine, Credits_CharColumn
.export Credits_CharSkip, Credits_CharEndBlock, Credits_CharEndRow, Credits_CharGlyph
.export Credits_ScrollLine, Credits_ScrollOut, Credits_Finish, sub_CC0AA1, loc_CC0AB6, loc_CC0ABD

; Staff-roll frame update, called by Dialogue_Update every frame while the roll runs: sets
; DB = $7E, dialogueCode = $7D (keeps the text engine busy), dialogueDmaFlags = 1, and runs
; step creditsStep through the table at CC:0B61: LoadFont, ClearScreen, PrintLine,
; ScrollLine, ScrollOut, Finish, and step 6 (CC:0AA1). JSL.
Credits_Update:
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
    jsr (.loword(data_CC0B61),x)
    plb
    rtl

; Step 0: decompresses the staff-roll font (C7:C1C0) to 7E:9400 (Lz_DecompressFar), queues
; it for VRAM $4800 ($400 bytes, tilemap $800 bytes, dialogueRequests bits 0-2), starts at
; row offset 2 and copies the first text block. Next step.
Credits_LoadFont:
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
    jsr Credits_CopyBlock
    inc a:.loword(creditsStep)
    rts

; Step 1: clears the tilemap buffer 7E:9400-9BFF, requests its upload, sets the scroll
; registers' shadows $3E = 0 and $40 = $1C, and loads the 3 colours at CC:0B5B into
; bgPaletteShadow + 2. Next step.
Credits_ClearScreen:
    .i16
    ldx #$0800
@loc_CC095F:
    stz a:.loword(creditsTilemap-1),x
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
    stz a:bg3ScrollX
    lda #$001C
    sta a:bg3ScrollY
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
    inc a:.loword(creditsStep)
    rts

; Step 2: clears the current row, then prints characters of the block (from offset 7E:A173
; in the copy at 7E:9000) through the table at CC:0B6F until a handler sets carry ($7E or
; $7F); requests the tilemap upload, sets the frame toggle (7E:A20C = 3). Next step.
Credits_PrintLine:
    jsr Credits_ClearRow
    ldx a:.loword(creditsRowOffset)
    stx a:.loword(creditsPutOffset)
    ldy a:.loword(uiScratch)
@loc_CC09A3:
    .a8
    lda #$00
    xba
    lda a:.loword(creditsText),y
    sec
    sbc #$7C
    bcs @loc_CC09B0
    lda #$04
@loc_CC09B0:
    asl a
    tax
    jsr (.loword(data_CC0B6F),x)
    bcc @loc_CC09A3
    sty a:.loword(uiScratch)
    lda #$03
    sta a:.loword(menuNmiCount)
    lda f:dialogueRequests
    ora #$44
    sta f:dialogueRequests
    inc a:.loword(creditsStep)
    rts

; Character $7C nn: moves the glyph position to column nn of the current row. Carry clear.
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

; Character $7E (end of the block): advances the step (to ScrollOut after ScrollLine) and
; moves to the next row. Carry set.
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
; code - $40 (letters from 1); tilemap word $2100 + 2 * glyph. Carry clear.
Credits_CharGlyph:
    ldx a:.loword(creditsPutOffset)
    lda a:.loword(creditsText),y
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
    sta a:.loword(creditsTilemap),x
    inx
    inx
    txa
    sta a:.loword(creditsPutOffset)
    sep #$20
    .a8
    clc
    rts

; Step 3: on every second frame scrolls one pixel ($40 += 1); after 16 pixels goes back to
; PrintLine for the next row.
Credits_ScrollLine:
    lda a:.loword(menuNmiCount)
    dec a
    .a8
    and #$01
    sta a:.loword(menuNmiCount)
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
    lda a:.loword(menuNmiCount)
    dec a
    .a8
    and #$01
    sta a:.loword(menuNmiCount)
    bne @loc_CC0A84
    lda f:bg3ScrollY
    inc a
    sta f:bg3ScrollY
    inc a:.loword(creditsScrollCount)
    lda a:.loword(creditsScrollCount)
    pha
    and #$0F
    bne @loc_CC0A7C
    jsr Credits_ClearRow
    jsr Credits_NextRow
    lda f:dialogueRequests
    ora #$44
    sta f:dialogueRequests
@loc_CC0A7C:
    pla
    cmp #$00
    bne Credits_Return
    inc a:.loword(creditsStep)
@loc_CC0A84:
    rts

; Step 5: ends the roll: dialogueCode = 0, creditsStep = 0, dialogueDmaFlags = 0, scroll
; shadow $40 = 0 and the tilemap upload size back to $536.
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

; Step 6 (no code in this module sets it): calls C1:0030, resets creditsStep, builds 4 x
; (32 bytes from DC:FF80 + 32 zero bytes) at 7E:9400 and queues it, skips 2 bytes of the
; text stream and clears dialogueCode. Purpose not settled, left automatic.
sub_CC0AA1:
    jsl Fx_InitFieldEffectFar
    stz a:.loword(creditsStep)
    .i16
    ldx #$0000
    ldy #$0000
    .a8
    lda #$04
    sta a:.loword(uiLoopCount)

loc_CC0AB3:
    .a8
    lda #$20

loc_CC0AB5:
    xba

loc_CC0AB6:
    lda f:data_DCFF80,x
    sta a:.loword(creditsTilemap),y

loc_CC0ABD:
    inx
    iny
    xba
    dec a
    bne loc_CC0AB5
    phx
    .a8
    lda #$00
    .i16
    ldx #$0020
@loc_CC0AC9:
    sta a:.loword(creditsTilemap),y
    iny
    dex
    bne @loc_CC0AC9
    plx
    dec a:.loword(uiLoopCount)
    bne loc_CC0AB3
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

; Copies the text stream up to and including $7E to 7E:9000 (zero-terminated), advances
; textStreamPtr past it and resets the read offset 7E:A173.
Credits_CopyBlock:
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
@loc_CC0B19:
    lda a:$0000,y
    sta f:creditsText,x
    inx
    iny
    cmp #$7E
    bne @loc_CC0B19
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
    bcc @loc_CC0B48
    lda #$0002
@loc_CC0B48:
    sta a:.loword(creditsRowOffset)
    sep #$20
    .a8
    rts

; Clears the 64 bytes of the current row in 7E:9400.
Credits_ClearRow:
    ldx a:.loword(creditsRowOffset)
    .a8
    lda #$40
@loc_CC0B53:
    stz a:.loword(creditsTilemap),x
    inx
    dec a
    bne @loc_CC0B53
    rts
