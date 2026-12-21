; fx/palettes.s
; C1:4161-C1:43F1
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Fx_InitPalettePool, Fx_AllocPalette, Fx_FreePalette, Fx_UploadPalette
.export Fx_ReadPaletteFromCgram, Fx_LoadColours, Fx_RotateColoursForward, Fx_SavePalette
.export Fx_RestorePalette

; Allocates fxPalettes ($400 bytes zeroed: 16 slots of 16 colours, then their saved copies) and
; marks the 16 slots free (colour0 = $8000).
Fx_InitPalettePool:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    .i16
    ldx #$0400
    lda #$0000
    jsr Fx_AllocFilled
    stx a:.loword(fxPalettes)
    ldy #$0010
@loop:
    lda #$8000
    sta a:FxPalette::colour0,x
    clc
    txa
    adc #$0020
    tax
    dey
    bne @loop
    plb
    plp
    pld
    rts

; Frees fxPalettes.
; Never runs: nothing references it.
Fx_FreePalettePool:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    ldx a:.loword(fxPalettes)
    jsr Fx_Free
    plb
    plp
    pld
    rts

; Claims the first free palette slot (colour0 bit 15 set; set to 0) among the 8 from slot A on.
; In: A low byte bits 0-3 = first slot. Out: X = slot, or 0 when none is free.
Fx_AllocPalette:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    and #$000F
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:.loword(fxPalettes)
    tax
    ldy #$0008
@loop:
    lda #$8000
    bit a:FxPalette::colour0,x
    bne @claim
    clc
    txa
    adc #$0020
    tax
    dey
    bne @loop
    ldx #$0000
    bra @return
@claim:
    stz a:FxPalette::colour0,x
@return:
    plb
    plp
    pld
    rts

; Frees a palette slot. In: X = slot.
Fx_FreePalette:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda #$8000
    sta a:FxPalette::colour0,x
    plb
    plp
    pld
    rts

; Queues a CGRAM DMA of a palette slot's 32 bytes to its 16 colours (slot n -> colours 16n-16n+15);
; sets colour0 = 0 first. In: X = slot. Out: A low byte = n; X is not kept.
Fx_UploadPalette:
@palette = $01                          ; X at entry: the slot
@returnA = $02                          ; stack: the epilogue's PLA pulls it into A
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    stx z:@palette
    stz a:FxPalette::colour0,x
    lda #FX_DMA_CGRAM
    jsr Fx_AllocDmaDescriptor
    lda #$0020
    sta a:FxDma::size,x
    lda z:@palette
    sta a:FxDma::source,x
    lda z:@palette
    sec
    sbc a:.loword(fxPalettes)
    lsr a
    sep #$20
    .a8
    pha
    sta a:FxDma::dest,x
    lda #$7E
    sta a:FxDma::source+2,x
    jsr Fx_SubmitDmaDescriptor
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    plb
    sta @returnA,s
    pla
    pla
    plp
    pld
    rts

; Queues a CGRAM read (dmap $80, CGDATAREAD) of the slot's 16 colours into the slot and sets
; colour0 = 0 at once (before the queued read runs). In: X = slot. Out: A low byte = slot number.
Fx_ReadPaletteFromCgram:
@palette = $01                          ; X at entry: the slot
@returnA = $02                          ; stack: the epilogue's PLA pulls it into A
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    stx z:@palette
    lda #FX_DMA_CGRAM
    jsr Fx_AllocDmaDescriptor
    lda #$0020
    sta a:FxDma::size,x
    lda z:@palette
    sta a:FxDma::source,x
    lda z:@palette
    sec
    sbc a:.loword(fxPalettes)
    lsr a
    sep #$20
    .a8
    pha
    sta a:FxDma::dest,x
    lda #$7E
    sta a:FxDma::source+2,x
    lda #$80
    sta a:FxDma::dmap,x
    lda #$3B
    sta a:FxDma::bbad,x
    jsr Fx_SubmitDmaDescriptor
    ldx z:@palette
    stz a:FxPalette::colour0,x
    stz a:FxPalette::colour0+1,x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    plb
    sta @returnA,s
    pla
    pla
    plp
    pld
    rts

; Copies colours into a palette slot. In: X = slot, Y = source address, A low byte = first colour
; (bits 4-7) and count - 1 (bits 0-3), A high byte = source bank.
Fx_LoadColours:
@colourSpec = $01                       ; A low byte at entry: first colour (bits 4-7), count - 1 (bits 0-3)
@coloursLeft = $01
@source = $03                           ; Y at entry, bank from A high byte
@enteredA = $06                         ; stack: A at entry, the copy the prologue pushed
@palette = $06                          ; X at entry: the slot
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0005
    tcd
    tcs
    lda @enteredA,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    sta z:@colourSpec
    xba
    sta z:@source+2
    xba
    sty z:@source
    stx z:@palette
    rep #$20
    .a16
    and #$00F0
    lsr a
    lsr a
    lsr a
    clc
    adc z:@palette
    tax
    lda z:@colourSpec
    and #$000F
    inc a
    sta z:@coloursLeft
    ldy #$0000
@loop:
    lda [@source],y
    sta a:$0000,x
    iny
    iny
    inx
    inx
    dec z:@coloursLeft
    bne @loop
    plb
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

; Rotates colours first..last of a slot one place down (colour first moves to last); nothing
; unless last > first. In: X = slot, A low byte = first, A high byte = last.
; Never runs: nothing references it.
Fx_RotateColoursBackward:
@palette = $01                          ; X at entry: the slot
@firstOffset = $03                      ; first colour, doubled to a byte offset
@savedColour = $03                      ; colour first, written back at last
@coloursLeft = $05                      ; last - first
@enteredA = $05                         ; stack: A at entry, the copy the prologue pushed
@firstLast = $05                        ; A at entry: first (low byte), last (high byte)
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda @enteredA,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    stx z:@palette
    sta z:@firstLast
    and #$00FF
    sta z:@firstOffset
    lda z:@firstLast
    xba
    and #$00FF
    sec
    sbc z:@firstOffset
    beq @return
    bcc @return
    sta z:@coloursLeft
    asl z:@firstOffset
    clc
    txa
    adc z:@firstOffset
    tax
    lda a:$0000,x
    sta z:@savedColour
@loop:
    lda a:$0002,x
    sta a:$0000,x
    inx
    inx
    dec z:@coloursLeft
    bne @loop
    lda z:@savedColour
    sta a:$0000,x
@return:
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Rotates colours first..last of a slot one place up (colour last moves to first); nothing
; unless last > first. In: X = slot, A low byte = first, A high byte = last.
Fx_RotateColoursForward:
@palette = $01                          ; X at entry: the slot
@coloursLeft = $03                      ; last - first
@firstColour = $03
@enteredA = $05                         ; stack: A at entry, the copy the prologue pushed
@firstLast = $05                        ; A at entry: first (low byte), last (high byte)
@lastOffset = $05                       ; last colour, doubled to a byte offset
@savedColour = $05                      ; colour last, written back at first
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    lda @enteredA,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    stx z:@palette
    sta z:@firstLast
    and #$00FF
    sta z:@firstColour
    lda z:@firstLast
    xba
    and #$00FF
    sta z:@lastOffset
    sec
    sbc z:@firstColour
    beq @return
    bcc @return
    sta z:@coloursLeft
    asl z:@lastOffset
    clc
    txa
    adc z:@lastOffset
    tax
    lda a:$0000,x
    sta z:@savedColour
@loop:
    dex
    dex
    lda a:$0000,x
    sta a:$0002,x
    dec z:@coloursLeft
    bne @loop
    lda z:@savedColour
    sta a:$0000,x
@return:
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Returns the number of palette slot X, masked to 0-7 (slots 8-15 come back as 0-7). Out: A.
; Never runs: nothing references it.
Fx_GetPaletteSlotIndex:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    txa
    sec
    sbc a:.loword(fxPalettes)
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    and #$0007
    plb
    plp
    pld
    rts

; Copies a palette slot's 32 bytes to its saved copy at +$200. In: X = slot.
Fx_SavePalette:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    txa
    clc
    adc #$0200
    tay
    lda #$0020
    jsr Fx_CopyBytes
    plb
    plp
    pld
    rts

; Copies a palette slot's saved copy (+$200) back into the slot. In: X = slot.
Fx_RestorePalette:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    txa
    clc
    adc #$0200
    txy
    tax
    lda #$0020
    jsr Fx_CopyBytes
    plb
    plp
    pld
    rts
