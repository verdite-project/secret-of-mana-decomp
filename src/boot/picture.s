; boot/picture.s
; 7E:833E-7E:87DF
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Pic_InitColours, Pic_FreeColours, Pic_ReadPalette, Pic_BuildLookup, Pic_UploadPalette
.export Pic_MapColour

; Allocates the picture colour buffers: a $34-byte list of search offsets (picSearchOffsets)
; and the $400-byte palette buffer, 4 bytes per colour (picPalette).
Pic_InitColours:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    lda #$00
    ldx #$0034
    jsr Mem_AllocFilled
    stx a:.loword(picSearchOffsets)
    lda #$00
    ldx #$0400
    jsr Mem_AllocFilled
    stx a:.loword(picPalette)
    plb
    plp
    pld
    rts

; Frees the two picture colour buffers.
Pic_FreeColours:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    ldx a:.loword(picSearchOffsets)
    jsr Mem_Free
    ldx a:.loword(picPalette)
    jsr Mem_Free
    plb
    plp
    pld
    rts

; Reads one colour component of the picture palette: A values from the Huffman
; stream (Huff_ReadValue), each added to the previous, stored every 4 bytes.
; In: A = count, X = bit reader, Y = destination. Stack frame without locals.
Pic_ReadColourComponent:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    sta z:$01
    stz z:$02
@readLoop:
    phy
    jsr Huff_ReadValue
    ply
    clc
    adc z:$02
    sta a:$0000,y
    sta z:$02
    clc
    rep #$20
    .a16
    tya
    adc #$0004
    tay
    sep #$20
    .a8
    dec z:$01
    bne @readLoop
    pla
    pla
    plp
    pld
    rts

; Reads the 232-colour palette at the start of the picture stream: three passes, one
; per component, into picPalette. In: X = bit reader (HuffReader).
Pic_ReadPalette:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    stx z:$01
    ldy a:.loword(picPalette)
    lda #$E8
    jsr Pic_ReadColourComponent
    ldy a:.loword(picPalette)
    iny
    ldx z:$01
    lda #$E8
    jsr Pic_ReadColourComponent
    ldy a:.loword(picPalette)
    iny
    iny
    ldx z:$01
    lda #$E8
    jsr Pic_ReadColourComponent
    plb
    pla
    pla
    plp
    pld
    rts

; Turns a colour (3 bytes, components 0-31) into its index in the colour lookup
; table picColourLookup: the top 4 bits of each component. In: X = colour. Out: X = index.
Pic_GetLookupIndex:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    lda a:PicColour::red,x
    and #$001E
    lsr a
    sta z:$01
    lda a:PicColour::green,x
    and #$001E
    asl a
    asl a
    asl a
    ora z:$01
    sta z:$01
    lda a:PicColour::blue,x
    and #$001E
    xba
    lsr a
    ora z:$01
    tax
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Packs a colour (3 bytes, components 0-31) into a BGR555 word.
; In: X = colour. Out: A = colour word.
Pic_PackColour:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    lda a:PicColour::red,x
    and #$001F
    sta z:$01
    lda a:PicColour::green,x
    and #$001F
    asl a
    asl a
    asl a
    asl a
    asl a
    ora z:$01
    sta z:$01
    lda a:PicColour::blue,x
    and #$001F
    xba
    asl a
    asl a
    ora z:$01
    tax
    sep #$20
    .a8
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Marks the lookup entries at one offset from every palette colour: entries still
; 0 get that palette colour's number ($0F + index). Components that leave 0-31 are
; skipped. In: X = offset (3 signed bytes). Out: A = number of entries filled.
Pic_SpreadOffset:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0009
    tcd
    tcs
    stx z:$06
    lda a:.loword(picSearchOffsets)
    sta z:$04
    lda a:.loword(picPalette)
    sta z:$08
    stz z:$02
    sep #$20
    .a8
    lda #$E8
    sta z:$01
@colourLoop:
    ldy #$0000
    ldx #$0003
@componentLoop:
    lda ($08),y
    clc
    adc ($06),y
    bit #$E0
    bne @nextColour
    sta ($04),y
    iny
    dex
    bne @componentLoop
    ldx z:$04
    jsr Pic_GetLookupIndex
    lda f:picColourLookup,x
    bne @nextColour
    lda #$F7
    sec
    sbc z:$01
    sta f:picColourLookup,x
    inc z:$02
@nextColour:
    rep #$20
    .a16
    lda z:$08
    clc
    adc #$0004
    sta z:$08
    sep #$20
    .a8
    dec z:$01
    bne @colourLoop
    rep #$20
    .a16
    lda z:$02
    sta $08,s
    tsc
    clc
    adc #$0007
    tcs
    pla
    plp
    pld
    rts

; Checks whether an offset is already in a list. In: X = offset, Y = list start
; (scanned up to X, 4 bytes per entry). Out: A = 0 if found.
Pic_FindOffset:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    sep #$20
    .a8
    stx z:$01
@scanLoop:
    cpy z:$01
    bcs @notFound
    lda a:PicColour::red,y
    cmp a:PicColour::red,x
    bne @nextEntry
    lda a:PicColour::green,y
    cmp a:PicColour::green,x
    bne @nextEntry
    lda a:PicColour::blue,y
    sec
    sbc a:PicColour::blue,x
    beq @storeResult
@nextEntry:
    clc
    rep #$20
    .a16
    tya
    adc #$0004
    tay
    sep #$20
    .a8
    bra @scanLoop
@notFound:
    lda #$01
@storeResult:
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Spreads an offset with every combination of component signs (8 variants), skipping
; variants already used. In: X = offset. Out: A = entries filled.
Pic_SpreadOffsetSigns:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0009
    tcd
    tcs
    stx z:$06
    lda a:.loword(picSearchOffsets)
    clc
    adc #$0004
    tax
    sta z:$04
    sta z:$08
    stz z:$02
    sep #$20
    .a8
    lda #$00
@signLoop:
    sta z:$01
    ldy z:$06
    xba
    lda a:PicColour::red,y
    xba
    bit #$01
    beq @storeRed
    xba
    eor #$FF
    inc a
    xba
@storeRed:
    xba
    sta a:PicColour::red,x
    lda a:PicColour::green,y
    xba
    bit #$02
    beq @storeGreen
    xba
    eor #$FF
    inc a
    xba
@storeGreen:
    xba
    sta a:PicColour::green,x
    lda a:PicColour::blue,y
    xba
    bit #$04
    beq @storeBlue
    xba
    eor #$FF
    inc a
    xba
@storeBlue:
    xba
    sta a:PicColour::blue,x
    ldy z:$08
    jsr Pic_FindOffset
    cmp #$00
    beq @nextSign
    jsr Pic_SpreadOffset
    rep #$20
    .a16
    clc
    adc z:$02
    sta z:$02
    lda z:$04
    clc
    adc #$0004
    sta z:$04
    tax
    sep #$20
    .a8
@nextSign:
    lda z:$01
    inc a
    cmp #$08
    bcc @signLoop
    rep #$20
    .a16
    lda z:$02
    sta $08,s
    tsc
    clc
    adc #$0007
    tcs
    pla
    plp
    pld
    rts

; Spreads an offset and its two rotations (components shifted by one and two places),
; each with all signs; the rotations are skipped when the first is already listed.
; In: X = offset. Out: A = entries filled.
Pic_SpreadOffsetRotations:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0009
    tcd
    tcs
    stx z:$06
    txy
    lda a:.loword(picSearchOffsets)
    clc
    adc #$0024
    tax
    sta z:$04
    sta z:$08
    sep #$20
    .a8
    lda a:PicColour::red,y
    sta a:PicColour::red,x
    rep #$20
    .a16
    lda a:PicColour::green,y
    sta a:PicColour::green,x
    jsr Pic_SpreadOffsetSigns
    sta z:$02
    lda z:$04
    clc
    adc #$0004
    sta z:$04
    tax
    ldy z:$06
    lda a:PicColour::red,y
    sta a:PicColour::green,x
    sep #$20
    .a8
    lda a:PicColour::blue,y
    sta a:PicColour::red,x
    ldy z:$08
    jsr Pic_FindOffset
    cmp #$00
    beq @return
    jsr Pic_SpreadOffsetSigns
    rep #$20
    .a16
    clc
    adc z:$02
    sta z:$02
    lda z:$04
    clc
    adc #$0004
    sta z:$04
    tax
    ldy z:$06
    lda a:PicColour::green,y
    sta a:PicColour::red,x
    sep #$20
    .a8
    lda a:PicColour::red,y
    sta a:PicColour::blue,x
    rep #$20
    .a16
    jsr Pic_SpreadOffsetSigns
    clc
    adc z:$02
    sta z:$02
    sep #$20
    .a8
@return:
    rep #$20
    .a16
    lda z:$02
    sta $08,s
    tsc
    clc
    adc #$0007
    tcs
    pla
    plp
    pld
    rts

; Clears the colour lookup table (picColourLookup, $8000 bytes).
Pic_ClearLookup:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    lda #$00
    ldx #$8000
    ldy #$8000
    jsr Util_Fill
    plb
    plp
    pld
    rts

; Builds the colour lookup table: clears it, then spreads the 8 offsets listed at
; 7E:59E0 from every palette colour, nearest first, until all $8000 entries are set.
; Out: A = 0 when the offsets ran out first, else the count.
Pic_BuildLookup:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    jsr Pic_ClearLookup
    lda a:.loword(picSearchOffsets)
    clc
    adc #$0030
    sta z:$07
    lda #$0008
    sta z:$01
    ldx #$0000
    stz z:$03
@offsetLoop:
    stx z:$05
    ldy z:$07
    lda f:$7E59E0,x
    sta a:PicColour::red,y
    lda f:$7E59E2,x
    sta a:PicColour::blue,y
    tyx
    jsr Pic_SpreadOffsetRotations
    clc
    adc z:$03
    sta z:$03
    cmp #$8000
    bcs @done
    lda z:$05
    clc
    adc #$0003
    tax
    dec z:$01
    bne @offsetLoop
    lda #$0000
@done:
    plb
    sta $07,s
    tsc
    clc
    adc #$0006
    tcs
    pla
    plp
    pld
    rts

; Packs the 232 palette colours into a $200-byte buffer (picPackedPalette) and queues a
; CGRAM DMA (type $0A) of it to colours $0F-$F6.
Pic_UploadPalette:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    lda #$0000
    ldx #$0200
    jsr Mem_AllocFilled
    stx a:.loword(picPackedPalette)
    txy
    lda #$00E8
    sta z:$01
    ldx a:.loword(picPalette)
@packLoop:
    phx
    phy
    jsr Pic_PackColour
    ply
    sta a:$0000,y
    iny
    iny
    pla
    clc
    adc #$0004
    tax
    dec z:$01
    bne @packLoop
    lda #$000A
    jsr Dma_AllocRequest
    lda a:.loword(picPackedPalette)
    sta a:DmaRequest::source,x
    lda #$01D0
    sta a:DmaRequest::byteCount,x
    sep #$20
    .a8
    lda #$0F
    sta a:DmaRequest::dest,x
    lda #$7F
    sta a:DmaRequest::source+2,x
    jsr Dma_Submit
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Finds the palette colour nearest to a colour (sum of squared component distances)
; and stores its number in picColourLookup. In: X = lookup index, Y = colour (read
; with the caller's DB). Out: A low = colour number ($0F-$F6).
Pic_FindNearestColour:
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
    lda a:PicColour::red,y
    sta z:$07
    lda a:PicColour::green,y
    sta z:$08
    lda a:PicColour::blue,y
    sta z:$09
    phb
    lda #$7F
    pha
    plb
    lda #$F7
    sta z:$04
    lda #$FF
    sta z:$02
    lda #$E8
    sta z:$01
    ldy a:.loword(picPalette)
@colourLoop:
    lda a:PicColour::red,y
    sec
    sbc z:$07
    bcs @squareRed
    eor #$FF
    inc a
@squareRed:
    sta z:$06
    rep #$20
    .a16
    php
    sei
    sep #$20
    .a8
    xba
    lda z:$06
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    plp
    sta z:$0A
    sep #$20
    .a8
    lda a:PicColour::green,y
    sec
    sbc z:$08
    bcs @squareGreen
    eor #$FF
    inc a
@squareGreen:
    sta z:$06
    rep #$20
    .a16
    php
    sei
    sep #$20
    .a8
    xba
    lda z:$06
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    plp
    clc
    adc z:$0A
    sta z:$0A
    sep #$20
    .a8
    lda a:PicColour::blue,y
    sec
    sbc z:$09
    bcs @squareBlue
    eor #$FF
    inc a
@squareBlue:
    sta z:$06
    rep #$20
    .a16
    php
    sei
    sep #$20
    .a8
    xba
    lda z:$06
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    plp
    clc
    adc z:$0A
    cmp z:$02
    bcs @nextColour
    sta z:$02
    lda z:$01
    sta z:$04
@nextColour:
    clc
    tya
    adc #$0004
    tay
    sep #$20
    .a8
    dec z:$01
    beq @storeNearest
    jmp @colourLoop
@storeNearest:
    lda #$F7
    sec
    sbc z:$04
    sta f:picColourLookup,x
    plb
    rep #$20
    .a16
    sta $0A,s
    tsc
    clc
    adc #$0009
    tcs
    pla
    plp
    pld
    rts

; Maps a decoded colour to a palette colour number through the lookup table,
; computing the nearest colour when the entry is still empty.
; In: X = colour (3 bytes). Out: A = colour number.
Pic_MapColour:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    txy
    jsr Pic_GetLookupIndex
    lda f:picColourLookup,x
    bne @done
    jsr Pic_FindNearestColour
@done:
    plp
    pld
    rts
