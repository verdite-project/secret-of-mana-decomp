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
; sets colour0 = 0 first. In: X = slot. Out: A low byte = n.
Fx_UploadPalette:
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
    stx z:$01
    stz a:FxPalette::colour0,x
    lda #FX_DMA_CGRAM
    jsr Fx_AllocDmaDescriptor
    lda #$0020
    sta a:FxDma::size,x
    lda z:$01
    sta a:FxDma::source,x
    lda z:$01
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
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Queues a CGRAM read (dmap $80, CGDATAREAD) of the slot's 16 colours into the slot and sets
; colour0 = 0 at once (before the queued read runs). In: X = slot. Out: A low byte = slot number.
Fx_ReadPaletteFromCgram:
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
    stx z:$01
    lda #FX_DMA_CGRAM
    jsr Fx_AllocDmaDescriptor
    lda #$0020
    sta a:FxDma::size,x
    lda z:$01
    sta a:FxDma::source,x
    lda z:$01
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
    ldx z:$01
    stz a:FxPalette::colour0,x
    stz a:FxPalette::colour0+1,x
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Copies colours into a palette slot. In: X = slot, Y = source address, A low byte = first colour
; (bits 4-7) and count - 1 (bits 0-3), A high byte = source bank.
Fx_LoadColours:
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
    lda $06,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    sta z:$01
    xba
    sta z:$05
    xba
    sty z:$03
    stx z:$06
    rep #$20
    .a16
    and #$00F0
    lsr a
    lsr a
    lsr a
    clc
    adc z:$06
    tax
    lda z:$01
    and #$000F
    inc a
    sta z:$01
    ldy #$0000
@loop:
    lda [$03],y
    sta a:$0000,x
    iny
    iny
    inx
    inx
    dec z:$01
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
Fx_RotateColoursBackward:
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
    lda $05,s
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
    stx z:$01
    sta z:$05
    and #$00FF
    sta z:$03
    lda z:$05
    xba
    and #$00FF
    sec
    sbc z:$03
    beq @return
    bcc @return
    sta z:$05
    asl z:$03
    clc
    txa
    adc z:$03
    tax
    lda a:$0000,x
    sta z:$03
@loop:
    lda a:$0002,x
    sta a:$0000,x
    inx
    inx
    dec z:$05
    bne @loop
    lda z:$03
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
    lda $05,s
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
    stx z:$01
    sta z:$05
    and #$00FF
    sta z:$03
    lda z:$05
    xba
    and #$00FF
    sta z:$05
    sec
    sbc z:$03
    beq @return
    bcc @return
    sta z:$03
    asl z:$05
    clc
    txa
    adc z:$05
    tax
    lda a:$0000,x
    sta z:$05
@loop:
    dex
    dex
    lda a:$0000,x
    sta a:$0002,x
    dec z:$03
    bne @loop
    lda z:$05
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
