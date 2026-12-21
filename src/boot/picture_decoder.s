; boot/picture_decoder.s
; 7E:991C-7E:A061
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Pic_CopyQuantTable, Pic_EndQuantTable, Pic_Decode

; Copies the 64-byte quantisation table from 7E:5FCA to picQuantTable (DB = 0 inside) and
; clears the byte after it, the terminator Pic_Dequantise stops at.
Pic_CopyQuantTable:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    ldx #$0040
    phx
    lda #$7E
    pha
    ldx #$5FCA
    phx
    lda #$00
    pha
    ldx #$1D00
    phx
    jsr Util_CopyFar
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    sep #$20
    .a8
    stz a:picQuantTable+64
    plb
    plp
    pld
    rts

; Pushes the data bank, sets it to 0 and pulls the old one again: no net effect.
Pic_EndQuantTable:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    plb
    plp
    pld
    rts

; Reads 64 values with Huff_ReadValue in zigzag order into the block (16-bit words at D);
; the first is a DC delta added to A. In: A (16-bit) = previous DC value, X = bit stream,
; D = block. Out: A = this block's DC value. No frame of its own.
Pic_ReadCoefficients:
    sta z:$00
    jsr Huff_ReadValue
    clc
    adc z:$00
    sta z:$00
    jsr Huff_ReadValue
    sta z:$02
    jsr Huff_ReadValue
    sta z:$10
    jsr Huff_ReadValue
    sta z:$20
    jsr Huff_ReadValue
    sta z:$12
    jsr Huff_ReadValue
    sta z:$04
    jsr Huff_ReadValue
    sta z:$06
    jsr Huff_ReadValue
    sta z:$14
    jsr Huff_ReadValue
    sta z:$22
    jsr Huff_ReadValue
    sta z:$30
    jsr Huff_ReadValue
    sta z:$40
    jsr Huff_ReadValue
    sta z:$32
    jsr Huff_ReadValue
    sta z:$24
    jsr Huff_ReadValue
    sta z:$16
    jsr Huff_ReadValue
    sta z:$08
    jsr Huff_ReadValue
    sta z:$0A
    jsr Huff_ReadValue
    sta z:$18
    jsr Huff_ReadValue
    sta z:$26
    jsr Huff_ReadValue
    sta z:$34
    jsr Huff_ReadValue
    sta z:$42
    jsr Huff_ReadValue
    sta z:$50
    jsr Huff_ReadValue
    sta z:$60
    jsr Huff_ReadValue
    sta z:$52
    jsr Huff_ReadValue
    sta z:$44
    jsr Huff_ReadValue
    sta z:$36
    jsr Huff_ReadValue
    sta z:$28
    jsr Huff_ReadValue
    sta z:$1A
    jsr Huff_ReadValue
    sta z:$0C
    jsr Huff_ReadValue
    sta z:$0E
    jsr Huff_ReadValue
    sta z:$1C
    jsr Huff_ReadValue
    sta z:$2A
    jsr Huff_ReadValue
    sta z:$38
    jsr Huff_ReadValue
    sta z:$46
    jsr Huff_ReadValue
    sta z:$54
    jsr Huff_ReadValue
    sta z:$62
    jsr Huff_ReadValue
    sta z:$70
    jsr Huff_ReadValue
    sta z:$72
    jsr Huff_ReadValue
    sta z:$64
    jsr Huff_ReadValue
    sta z:$56
    jsr Huff_ReadValue
    sta z:$48
    jsr Huff_ReadValue
    sta z:$3A
    jsr Huff_ReadValue
    sta z:$2C
    jsr Huff_ReadValue
    sta z:$1E
    jsr Huff_ReadValue
    sta z:$2E
    jsr Huff_ReadValue
    sta z:$3C
    jsr Huff_ReadValue
    sta z:$4A
    jsr Huff_ReadValue
    sta z:$58
    jsr Huff_ReadValue
    sta z:$66
    jsr Huff_ReadValue
    sta z:$74
    jsr Huff_ReadValue
    sta z:$76
    jsr Huff_ReadValue
    sta z:$68
    jsr Huff_ReadValue
    sta z:$5A
    jsr Huff_ReadValue
    sta z:$4C
    jsr Huff_ReadValue
    sta z:$3E
    jsr Huff_ReadValue
    sta z:$4E
    jsr Huff_ReadValue
    sta z:$5C
    jsr Huff_ReadValue
    sta z:$6A
    jsr Huff_ReadValue
    sta z:$78
    jsr Huff_ReadValue
    sta z:$7A
    jsr Huff_ReadValue
    sta z:$6C
    jsr Huff_ReadValue
    sta z:$5E
    jsr Huff_ReadValue
    sta z:$6E
    jsr Huff_ReadValue
    sta z:$7C
    jsr Huff_ReadValue
    sta z:$7E
    lda z:$00
    rts

; Multiplies every word of the block at D (only its low byte, signed) by the quantisation
; byte at its position (picQuantTable, up to its 0 terminator) with the PPU multiplier
; (M7A x M7B). DB = 0.
Pic_Dequantise:
    phd
    tdc
    sec
    .a16
    sbc #$2100
    tax
    .i16
    ldy #$1D00
    lda #$2100
    tcd
    sep #$20
    .a8
@valueLoop:
    lda a:$0000,y
    beq @tableEnd
    iny
    sta z:<M7A
    lda #$00
    sta z:<M7A
    lda z:<INIDISP,x
    sta z:<M7B
    sta z:<M7B
    lda z:<MPYL
    sta z:<INIDISP,x
    inx
    lda z:<MPYM
    sta z:<INIDISP,x
    inx
    bra @valueLoop
@tableEnd:
    pld
    rts

; 8x8 inverse Walsh-Hadamard transform of the block at D (page-aligned), in place: columns
; into $80-$FF of the page as scratch, then rows back, rounded (+4) and divided by 8.
Pic_InverseTransform:
    rep #$20
    .a16
    .i16
    ldx #$0000
@columnLoop:
    lda z:$00
    clc
    adc z:$10
    clc
    adc z:$20
    clc
    adc z:$30
    clc
    adc z:$40
    clc
    adc z:$50
    clc
    adc z:$60
    clc
    adc z:$70
    sta z:$80,x
    lda z:$00
    clc
    adc z:$10
    clc
    adc z:$20
    clc
    adc z:$30
    sec
    sbc z:$40
    sec
    sbc z:$50
    sec
    sbc z:$60
    sec
    sbc z:$70
    sta z:$82,x
    lda z:$00
    clc
    adc z:$10
    sec
    sbc z:$20
    sec
    sbc z:$30
    sec
    sbc z:$40
    sec
    sbc z:$50
    clc
    adc z:$60
    clc
    adc z:$70
    sta z:$84,x
    lda z:$00
    clc
    adc z:$10
    sec
    sbc z:$20
    sec
    sbc z:$30
    clc
    adc z:$40
    clc
    adc z:$50
    sec
    sbc z:$60
    sec
    sbc z:$70
    sta z:$86,x
    lda z:$00
    sec
    sbc z:$10
    sec
    sbc z:$20
    clc
    adc z:$30
    clc
    adc z:$40
    sec
    sbc z:$50
    sec
    sbc z:$60
    clc
    adc z:$70
    sta z:$88,x
    lda z:$00
    sec
    sbc z:$10
    sec
    sbc z:$20
    clc
    adc z:$30
    sec
    sbc z:$40
    clc
    adc z:$50
    clc
    adc z:$60
    sec
    sbc z:$70
    sta z:$8A,x
    lda z:$00
    sec
    sbc z:$10
    clc
    adc z:$20
    sec
    sbc z:$30
    sec
    sbc z:$40
    clc
    adc z:$50
    sec
    sbc z:$60
    clc
    adc z:$70
    sta z:$8C,x
    lda z:$00
    sec
    sbc z:$10
    clc
    adc z:$20
    sec
    sbc z:$30
    clc
    adc z:$40
    sec
    sbc z:$50
    clc
    adc z:$60
    sec
    sbc z:$70
    sta z:$8E,x
    txa
    clc
    adc #$000E
    tax
    tdc
    inc a
    inc a
    tcd
    and #$000F
    beq @rowPass
    jmp @columnLoop
@rowPass:
    tdc
    and #$FF00
    tcd
    ldx #$0000
@rowLoop:
    lda #$0004
    clc
    adc z:$80
    clc
    adc z:$90
    clc
    adc z:$A0
    clc
    adc z:$B0
    clc
    adc z:$C0
    clc
    adc z:$D0
    clc
    adc z:$E0
    clc
    adc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @storePixel0
    ora #$F000
@storePixel0:
    sta z:$00,x
    lda #$0004
    clc
    adc z:$80
    clc
    adc z:$90
    clc
    adc z:$A0
    clc
    adc z:$B0
    sec
    sbc z:$C0
    sec
    sbc z:$D0
    sec
    sbc z:$E0
    sec
    sbc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @storePixel1
    ora #$F000
@storePixel1:
    sta z:$02,x
    lda #$0004
    clc
    adc z:$80
    clc
    adc z:$90
    sec
    sbc z:$A0
    sec
    sbc z:$B0
    sec
    sbc z:$C0
    sec
    sbc z:$D0
    clc
    adc z:$E0
    clc
    adc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @storePixel2
    ora #$F000
@storePixel2:
    sta z:$04,x
    lda #$0004
    clc
    adc z:$80
    clc
    adc z:$90
    sec
    sbc z:$A0
    sec
    sbc z:$B0
    clc
    adc z:$C0
    clc
    adc z:$D0
    sec
    sbc z:$E0
    sec
    sbc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @storePixel3
    ora #$F000
@storePixel3:
    sta z:$06,x
    lda #$0004
    clc
    adc z:$80
    sec
    sbc z:$90
    sec
    sbc z:$A0
    clc
    adc z:$B0
    clc
    adc z:$C0
    sec
    sbc z:$D0
    sec
    sbc z:$E0
    clc
    adc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @storePixel4
    ora #$F000
@storePixel4:
    sta z:$08,x
    lda #$0004
    clc
    adc z:$80
    sec
    sbc z:$90
    sec
    sbc z:$A0
    clc
    adc z:$B0
    sec
    sbc z:$C0
    clc
    adc z:$D0
    clc
    adc z:$E0
    sec
    sbc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @storePixel5
    ora #$F000
@storePixel5:
    sta z:$0A,x
    lda #$0004
    clc
    adc z:$80
    sec
    sbc z:$90
    clc
    adc z:$A0
    sec
    sbc z:$B0
    sec
    sbc z:$C0
    clc
    adc z:$D0
    sec
    sbc z:$E0
    clc
    adc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @storePixel6
    ora #$F000
@storePixel6:
    sta z:$0C,x
    lda #$0004
    clc
    adc z:$80
    sec
    sbc z:$90
    clc
    adc z:$A0
    sec
    sbc z:$B0
    clc
    adc z:$C0
    sec
    sbc z:$D0
    clc
    adc z:$E0
    sec
    sbc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @storePixel7
    ora #$F000
@storePixel7:
    sta z:$0E,x
    txa
    clc
    adc #$000E
    tax
    tdc
    inc a
    inc a
    tcd
    and #$000F
    beq @done
    jmp @rowLoop
@done:
    rts

; In: X = previous DC value, D = block. Reads, dequantises and transforms one block.
; Out: X = the block's DC value (the next block's base).
Pic_DecodeBlock:
    txa
    ldx a:picBitReader
    jsr Pic_ReadCoefficients
    pha
    jsr Pic_Dequantise
    jsr Pic_InverseTransform
    plx
    rts

; Maps the 64 pixels (4 bytes each) of a converted block to palette numbers (Pic_MapColour),
; storing them over the start of the buffer, turns the 8x8 numbers into an 8bpp tile at
; buffer + $C0 and uploads it (Pic_UploadBlockTiles). In: X = buffer (a luminance block).
Pic_EmitBlockTiles:
@pixelsLeft = $01
@buffer = $02                           ; X at entry
@rowPixels = $04                        ; palette numbers of the row being packed
@rowTile = $06                          ; tile bytes of the row (+ $C0)
@planePairsLeft = $08
@rowsLeft = $09
@bitsLeft = $0A
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$000B
    tcd
    tcs
    sep #$20
    .a8
    stx z:@buffer
    txy
    lda #$40
    sta z:@pixelsLeft
@mapLoop:
    phx
    phy
    jsr Pic_MapColour
    ply
    plx
    sta a:$0000,y
    clc
    rep #$20
    .a16
    txa
    adc #$0004
    tax
    sep #$20
    .a8
    iny
    dec z:@pixelsLeft
    bne @mapLoop
    ldx z:@buffer
    txy
    lda #$08
    sta z:@rowsLeft
@rowLoop:
    stx z:@rowPixels
    sty z:@rowTile
    lda #$04
    sta z:@planePairsLeft
@planePairLoop:
    ldx z:@rowPixels
    lda #$08
    sta z:@bitsLeft
@lowPlaneLoop:
    lsr a:$0000,x
    rol a
    inx
    dec z:@bitsLeft
    bne @lowPlaneLoop
    sta a:$00C0,y
    iny
    ldx z:@rowPixels
    lda #$08
    sta z:@bitsLeft
@highPlaneLoop:
    lsr a:$0000,x
    rol a
    inx
    dec z:@bitsLeft
    bne @highPlaneLoop
    sta a:$00C0,y
    clc
    rep #$20
    .a16
    tya
    adc #$000F
    tay
    sep #$20
    .a8
    dec z:@planePairsLeft
    bne @planePairLoop
    rep #$20
    .a16
    lda z:@rowPixels
    clc
    adc #$0008
    tax
    ldy z:@rowTile
    iny
    iny
    sep #$20
    .a8
    dec z:@rowsLeft
    bne @rowLoop
    lda z:@buffer
    clc
    adc #$C0
    tax
    lda #$00
    jsr Pic_UploadBlockTiles
    rep #$20
    .a16
    tsc
    clc
    adc #$000B
    tcs
    plp
    pld
    rts

; Decodes one macroblock: four luminance blocks into 00:1600-19FF (DC chain picDcLuma) and
; the two colour blocks picBlockCb and picBlockCr (DC chains picDcCb, picDcCr). DB = 0.
Pic_DecodeMacroblock:
    phd
    .a16
    lda #$1600
    tcd
    ldx a:picDcLuma
    jsr Pic_DecodeBlock
    lda #$1700
    tcd
    jsr Pic_DecodeBlock
    lda #$1800
    tcd
    jsr Pic_DecodeBlock
    lda #$1900
    tcd
    jsr Pic_DecodeBlock
    stx a:picDcLuma
    lda #$1A00
    tcd
    ldx a:picDcCb
    jsr Pic_DecodeBlock
    stx a:picDcCb
    lda #$1B00
    tcd
    ldx a:picDcCr
    jsr Pic_DecodeBlock
    stx a:picDcCr
    pld
    rts

; Turns the two colour blocks into the 64 per-2x2-pixel offsets of picColourOffsets (4 bytes
; each): red = Cr/2, green = -(Cr/4 + Cb/8), blue = Cb/2. DB = 0.
Pic_ComputeColourOffsets:
@pixelsLeft = $01
@crQuarter = $03                        ; Cr / 4
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    ldy #$0000
    tyx
    lda #$0040
    sta z:@pixelsLeft
@pixelLoop:
    lda a:picBlockCr,x
    lsr a
    sta a:picColourOffsets,y
    lsr a
    sta z:@crQuarter
    lda a:picBlockCb,x
    lsr a
    lsr a
    lsr a
    clc
    adc z:@crQuarter
    eor #$FFFF
    inc a
    sta a:picColourOffsets+1,y
    lda a:picBlockCb,x
    lsr a
    sta a:picColourOffsets+2,y
    inx
    inx
    iny
    iny
    iny
    iny
    dec z:@pixelsLeft
    bne @pixelLoop
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Converts a luminance block in place into 64 pixels of 4 bytes: luminance/4 plus the colour
; offsets of its quadrant; when a sum leaves 0-$3F, components past that limit move back by the
; excess and the others move the opposite way by it (stopping at the limit); then all are
; halved to 0-31. Then emits the 8x8 tile (Pic_EmitBlockTiles).
; In: X = luminance block, Y = its quadrant in picColourOffsets (only the low byte + $70 is used).
Pic_ConvertBlockPixels:
@bandsLeft = $01                        ; loop counters: 4 x 2 x 4 x 2 = 64 pixels
@halvesLeft = $02
@rowsLeft = $03
@pixelsLeft = $04
@componentsLeft = $05
@block = $06                            ; X at entry; pixels written through (block),y
@offsetPointer = $08                    ; picColourOffsets entry (low byte stepped, Y low + $70)
@lumaQuarter = $0A                      ; luminance / 4
@extreme = $0B                          ; out-of-range component: a lower negative or higher over-$3F one replaces it (both kinds: the later wins); then the excess
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$000B
    tcd
    tcs
    sep #$20
    .a8
    stx z:@block
    sty z:@offsetPointer
    ldy #$0100
    lda z:@offsetPointer
    clc
    adc #$70
    sta z:@offsetPointer
    lda #$04
    sta z:@bandsLeft
@blockRowLoop:
    lda #$02
    sta z:@halvesLeft
@blockHalfLoop:
    lda #$04
    sta z:@rowsLeft
@rowLoop:
    lda #$02
    sta z:@pixelsLeft
@pixelLoop:
    rep #$20
    .a16
    lda a:$007E,x
    dex
    dex
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:@lumaQuarter
    stz z:@extreme
    lda #$03
    sta z:@componentsLeft
    dec z:@offsetPointer
    dey
@componentLoop:
    dec z:@offsetPointer
    lda (@offsetPointer)
    clc
    adc z:@lumaQuarter
    dey
    sta (@block),y
    bit #$80
    beq @checkHigh
    cmp z:@extreme
    bmi @lessThanExtreme
    bvc @checkHigh
    bra @newMinimum
@lessThanExtreme:
    bvs @checkHigh
@newMinimum:
    sta z:@extreme
@checkHigh:
    cmp #$3F
    beq @nextComponent
    bmi @belowMax
    bvs @nextComponent
    bra @overMax
@belowMax:
    bvc @nextComponent
@overMax:
    cmp z:@extreme
    beq @nextComponent
    bmi @lessThanMaximum
    bvs @nextComponent
    bra @newMaximum
@lessThanMaximum:
    bvc @nextComponent
@newMaximum:
    sta z:@extreme
@nextComponent:
    dec z:@componentsLeft
    bne @componentLoop
    iny
    iny
    iny
    lda #$03
    sta z:@componentsLeft
    lda z:@extreme
    beq @halveLoop
    cmp #$3F
    bmi @extremeBelowMax
    bvs @raiseLoop
    bra @pullDown
@extremeBelowMax:
    bvc @raiseLoop
@pullDown:
    sec
    sbc #$3F
    sta z:@extreme
@pullDownLoop:
    dey
    lda (@block),y
    cmp #$3F
    beq @addExcess
    bmi @componentBelowMax
    bvs @addExcess
    bra @subtractExcess
@componentBelowMax:
    bvc @addExcess
@subtractExcess:
    sec
    sbc z:@extreme
    bra @storeHalved
@addExcess:
    clc
    adc z:@extreme
    cmp #$3F
    beq @storeHalved
    bmi @sumBelowMax
    bvs @storeHalved
    bra @clampHigh
@sumBelowMax:
    bvc @storeHalved
@clampHigh:
    lda #$3F
@storeHalved:
    lsr a
    sta (@block),y
    dec z:@componentsLeft
    bne @pullDownLoop
    bra @nextPixel
@raiseLoop:
    dey
    lda (@block),y
    cmp #$00
    bmi @componentNegative
    bvc @addShortfall
    bra @subtractShortfall
@componentNegative:
    bvs @addShortfall
@subtractShortfall:
    sec
    sbc z:@extreme
    bra @storeRaised
@addShortfall:
    clc
    adc z:@extreme
    cmp #$00
    bmi @sumNegative
    bvc @storeRaised
    bra @clampLow
@sumNegative:
    bvs @storeRaised
@clampLow:
    lda #$00
@storeRaised:
    lsr a
    sta (@block),y
    dec z:@componentsLeft
    bne @raiseLoop
    bra @nextPixel
@halveLoop:
    dey
    lda (@block),y
    lsr a
    sta (@block),y
    dec z:@componentsLeft
    bne @halveLoop
@nextPixel:
    lda z:@offsetPointer
    clc
    adc #$04
    sta z:@offsetPointer
    dec z:@pixelsLeft
    beq @pixelsDone
    jmp @pixelLoop
@pixelsDone:
    sec
    sbc #$04
    sta z:@offsetPointer
    dec z:@rowsLeft
    beq @rowsDone
    jmp @rowLoop
@rowsDone:
    clc
    adc #$10
    sta z:@offsetPointer
    dec z:@halvesLeft
    beq @halvesDone
    jmp @blockHalfLoop
@halvesDone:
    sec
    sbc #$20
    sta z:@offsetPointer
    dec z:@bandsLeft
    beq @emitTiles
    jmp @blockRowLoop
@emitTiles:
    ldx z:@block
    jsr Pic_EmitBlockTiles
    rep #$20
    .a16
    tsc
    clc
    adc #$000B
    tcs
    plp
    pld
    rts

; Converts the decoded macroblock: colour offsets (Pic_ComputeColourOffsets), then each of the
; four luminance blocks with its quadrant of picColourOffsets into pixels and tiles
; (Pic_ConvertBlockPixels).
Pic_ConvertMacroblock:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Pic_ComputeColourOffsets
    ldx #$1600
    ldy #$1C00
    jsr Pic_ConvertBlockPixels
    ldx #$1700
    ldy #$1C80
    jsr Pic_ConvertBlockPixels
    ldx #$1800
    ldy #$1C90
    jsr Pic_ConvertBlockPixels
    ldx #$1900
    ldy #$1C10
    jsr Pic_ConvertBlockPixels
    plp
    pld
    rts

; Asks the creator for the next block row: sends message type 3 with the row and waits for
; the reply; if its payload is non-zero, re-uploads the palette and restarts the output tiles
; at block row * $40 (Pic_StartRowTiles). In: A = block row, X = task to ask.
Pic_RequestRow:
@creatorTaskId = $01                    ; X at entry
@blockRow = $03                         ; A at entry
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0002
    tcd
    tcs
    lda $03,s
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    rep #$20
    .a16
    sta z:@blockRow
    stx z:@creatorTaskId
    jsr Msg_Alloc
    lda #$0003
    sta a:MsgRecord::payload,x
    lda z:@blockRow
    sta a:MsgRecord::payload+1,x
    lda z:@creatorTaskId
    jsr Msg_Send
    jsr Msg_Receive
    lda a:MsgRecord::payload,x
    beq @freeReply
    phx
    jsr Pic_UploadPalette
    lda z:@blockRow
    asl a
    php
    sei
    sep #$20
    .a8
    xba
    lda #$20
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    plp
    tax
    jsr Pic_StartRowTiles
    plx
@freeReply:
    jsr Msg_Free
    plb
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Decodes the picture: 12 rows of 16 macroblocks, asking the creator before each row
; (Pic_RequestRow). In: A = creator task, X = bit stream (kept in picBitReader). The high byte
; of A seeds picDcLuma; picDcCb and picDcCr start at 0. DB = 0 inside.
Pic_Decode:
@macroblocksLeft = $01                  ; of the 16 in the row
@blockRow = $03
@creatorTaskId = $05                    ; A at entry (low byte)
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
    lda #$00
    pha
    plb
    pla
    rep #$20
    .a16
    sta z:@creatorTaskId
    stx a:picBitReader
    xba
    and #$00FF
    sta a:picDcLuma
    stz a:picDcCb
    stz a:picDcCr
    stz z:@blockRow
    lda #$0000
@rowLoop:
    ldx z:@creatorTaskId
    jsr Pic_RequestRow
    lda #$0010
    sta z:@macroblocksLeft
@macroblockLoop:
    jsr Pic_DecodeMacroblock
    jsr Pic_ConvertMacroblock
    dec z:@macroblocksLeft
    bne @macroblockLoop
    lda z:@blockRow
    inc a
    sta z:@blockRow
    cmp #$000C
    bne @rowLoop
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts
