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
; In: A = count, X = bit reader, Y = destination. Locals live in the pushed A.
Pic_ReadColourComponent:
@valuesLeft = $01                       ; A at entry
@component = $02                        ; running sum of the deltas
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
    sta z:@valuesLeft
    stz z:@component
@readLoop:
    phy
    jsr Huff_ReadValue
    ply
    clc
    adc z:@component
    sta a:$0000,y
    sta z:@component
    clc
    rep #$20
    .a16
    tya
    adc #$0004
    tay
    sep #$20
    .a8
    dec z:@valuesLeft
    bne @readLoop
    pla
    pla
    plp
    pld
    rts

; Reads the 232-colour palette at the start of the picture stream: three passes, one
; per component, into picPalette. In: X = bit reader (HuffReader).
Pic_ReadPalette:
@reader = $01                           ; HuffReader (X at entry)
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
    stx z:@reader
    ldy a:.loword(picPalette)
    lda #$E8
    jsr Pic_ReadColourComponent
    ldy a:.loword(picPalette)
    iny
    ldx z:@reader
    lda #$E8
    jsr Pic_ReadColourComponent
    ldy a:.loword(picPalette)
    iny
    iny
    ldx z:@reader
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
@lookupIndex = $01                      ; built up red, green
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
    sta z:@lookupIndex
    lda a:PicColour::green,x
    and #$001E
    asl a
    asl a
    asl a
    ora z:@lookupIndex
    sta z:@lookupIndex
    lda a:PicColour::blue,x
    and #$001E
    xba
    lsr a
    ora z:@lookupIndex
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
@colourWord = $01                       ; built up red, green
@returnA = $02                          ; stack: the epilogue's PLA pulls it into A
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
    sta z:@colourWord
    lda a:PicColour::green,x
    and #$001F
    asl a
    asl a
    asl a
    asl a
    asl a
    ora z:@colourWord
    sta z:@colourWord
    lda a:PicColour::blue,x
    and #$001F
    xba
    asl a
    asl a
    ora z:@colourWord
    tax
    sep #$20
    .a8
    sta @returnA,s
    pla
    pla
    plp
    pld
    rts

; Marks the lookup entries at one offset from every palette colour: entries still
; 0 get that palette colour's number ($0F + index). A colour with a component that leaves
; 0-31 is skipped. In: X = offset (3 signed bytes). Out: A = number of entries filled.
Pic_SpreadOffset:
@coloursLeft = $01                      ; 232 down; $F7 - coloursLeft = $0F + palette index
@filledCount = $02
@shiftedColour = $04                    ; picSearchOffsets: palette colour + offset
@offset = $06                           ; X at entry
@paletteColour = $08
@returnA = $08                          ; stack: the epilogue's PLA pulls it into A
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
    stx z:@offset
    lda a:.loword(picSearchOffsets)
    sta z:@shiftedColour
    lda a:.loword(picPalette)
    sta z:@paletteColour
    stz z:@filledCount
    sep #$20
    .a8
    lda #$E8
    sta z:@coloursLeft
@colourLoop:
    ldy #$0000
    ldx #$0003
@componentLoop:
    lda (@paletteColour),y
    clc
    adc (@offset),y
    bit #$E0
    bne @nextColour
    sta (@shiftedColour),y
    iny
    dex
    bne @componentLoop
    ldx z:@shiftedColour
    jsr Pic_GetLookupIndex
    lda f:picColourLookup,x
    bne @nextColour
    lda #$F7
    sec
    sbc z:@coloursLeft
    sta f:picColourLookup,x
    inc z:@filledCount
@nextColour:
    rep #$20
    .a16
    lda z:@paletteColour
    clc
    adc #$0004
    sta z:@paletteColour
    sep #$20
    .a8
    dec z:@coloursLeft
    bne @colourLoop
    rep #$20
    .a16
    lda z:@filledCount
    sta @returnA,s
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
@listEnd = $01                          ; X at entry
@returnA = $02                          ; stack: the epilogue's PLA pulls it into A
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
    stx z:@listEnd
@scanLoop:
    cpy z:@listEnd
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
    sta @returnA,s
    pla
    pla
    plp
    pld
    rts

; Spreads an offset with every combination of component signs (8 variants), skipping
; variants already used. In: X = offset. Out: A = entries filled.
Pic_SpreadOffsetSigns:
@signMask = $01                         ; bit 0/1/2: negate red/green/blue
@filledCount = $02
@variantSlot = $04                      ; next free entry of the variant list
@offset = $06                           ; X at entry
@listStart = $08                        ; picSearchOffsets + 4
@returnA = $08                          ; stack: the epilogue's PLA pulls it into A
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
    stx z:@offset
    lda a:.loword(picSearchOffsets)
    clc
    adc #$0004
    tax
    sta z:@variantSlot
    sta z:@listStart
    stz z:@filledCount
    sep #$20
    .a8
    lda #$00
@signLoop:
    sta z:@signMask
    ldy z:@offset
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
    ldy z:@listStart
    jsr Pic_FindOffset
    cmp #$00
    beq @nextSign
    jsr Pic_SpreadOffset
    rep #$20
    .a16
    clc
    adc z:@filledCount
    sta z:@filledCount
    lda z:@variantSlot
    clc
    adc #$0004
    sta z:@variantSlot
    tax
    sep #$20
    .a8
@nextSign:
    lda z:@signMask
    inc a
    cmp #$08
    bcc @signLoop
    rep #$20
    .a16
    lda z:@filledCount
    sta @returnA,s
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
@filledCount = $02
@rotationSlot = $04                     ; list entry of the rotation being built
@offset = $06                           ; X at entry
@listStart = $08                        ; picSearchOffsets + $24
@returnA = $08                          ; stack: the epilogue's PLA pulls it into A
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
    stx z:@offset
    txy
    lda a:.loword(picSearchOffsets)
    clc
    adc #$0024
    tax
    sta z:@rotationSlot
    sta z:@listStart
    sep #$20
    .a8
    lda a:PicColour::red,y
    sta a:PicColour::red,x
    rep #$20
    .a16
    lda a:PicColour::green,y
    sta a:PicColour::green,x
    jsr Pic_SpreadOffsetSigns
    sta z:@filledCount
    lda z:@rotationSlot
    clc
    adc #$0004
    sta z:@rotationSlot
    tax
    ldy z:@offset
    lda a:PicColour::red,y
    sta a:PicColour::green,x
    sep #$20
    .a8
    lda a:PicColour::blue,y
    sta a:PicColour::red,x
    ldy z:@listStart
    jsr Pic_FindOffset
    cmp #$00
    beq @return
    jsr Pic_SpreadOffsetSigns
    rep #$20
    .a16
    clc
    adc z:@filledCount
    sta z:@filledCount
    lda z:@rotationSlot
    clc
    adc #$0004
    sta z:@rotationSlot
    tax
    ldy z:@offset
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
    adc z:@filledCount
    sta z:@filledCount
    sep #$20
    .a8
@return:
    rep #$20
    .a16
    lda z:@filledCount
    sta @returnA,s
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

; Builds the colour lookup table: clears it, then spreads the 8 offsets of picSeedOffsets
; from every palette colour, nearest first, stopping early only if $8000 entries were filled;
; that cannot happen (Pic_GetLookupIndex yields at most $1000 distinct entries, each filled
; once), so all 8 offsets always run. Out: A = 0 (the count branch is never taken).
Pic_BuildLookup:
@offsetsLeft = $01                      ; of the 8 at 7E:59E0
@filledCount = $03                      ; done at $8000
@offsetIndex = $05                      ; 3 bytes per offset
@offsetSlot = $07                       ; picSearchOffsets + $30
@returnA = $07                          ; stack: the epilogue's PLA pulls it into A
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
    sta z:@offsetSlot
    lda #$0008
    sta z:@offsetsLeft
    ldx #$0000
    stz z:@filledCount
@offsetLoop:
    stx z:@offsetIndex
    ldy z:@offsetSlot
    lda f:picSeedOffsets,x
    sta a:PicColour::red,y
    lda f:picSeedOffsets+2,x
    sta a:PicColour::blue,y
    tyx
    jsr Pic_SpreadOffsetRotations
    clc
    adc z:@filledCount
    sta z:@filledCount
    cmp #$8000
    bcs @done
    lda z:@offsetIndex
    clc
    adc #$0003
    tax
    dec z:@offsetsLeft
    bne @offsetLoop
    lda #$0000
@done:
    plb
    sta @returnA,s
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
@coloursLeft = $01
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
    sta z:@coloursLeft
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
    dec z:@coloursLeft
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
; with the caller's DB). Out: A low = colour number ($0F-$F6). The best distance is compared
; as a word but starts with only its low byte set ($FF): its high byte is whatever the stack
; held, and when no colour is nearer than that start value the entry stays 0 and A = 0.
Pic_FindNearestColour:
@coloursLeft = $01                      ; 232 down
@bestDistance = $02                     ; starts with only the low byte set to $FF
@bestColoursLeft = $04                  ; coloursLeft of the best; $F7 - it = colour number
@componentDistance = $06                ; |palette - target|, squared by the multiplier
@targetRed = $07
@targetGreen = $08
@targetBlue = $09
@distance = $0A                         ; sum of squares so far
@returnA = $0A                          ; stack: the epilogue's PLA pulls it into A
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
    sta z:@targetRed
    lda a:PicColour::green,y
    sta z:@targetGreen
    lda a:PicColour::blue,y
    sta z:@targetBlue
    phb
    lda #$7F
    pha
    plb
    lda #$F7
    sta z:@bestColoursLeft
    lda #$FF
    sta z:@bestDistance
    lda #$E8
    sta z:@coloursLeft
    ldy a:.loword(picPalette)
@colourLoop:
    lda a:PicColour::red,y
    sec
    sbc z:@targetRed
    bcs @squareRed
    eor #$FF
    inc a
@squareRed:
    sta z:@componentDistance
    rep #$20
    .a16
    php
    sei
    sep #$20
    .a8
    xba
    lda z:@componentDistance
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    plp
    sta z:@distance
    sep #$20
    .a8
    lda a:PicColour::green,y
    sec
    sbc z:@targetGreen
    bcs @squareGreen
    eor #$FF
    inc a
@squareGreen:
    sta z:@componentDistance
    rep #$20
    .a16
    php
    sei
    sep #$20
    .a8
    xba
    lda z:@componentDistance
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    plp
    clc
    adc z:@distance
    sta z:@distance
    sep #$20
    .a8
    lda a:PicColour::blue,y
    sec
    sbc z:@targetBlue
    bcs @squareBlue
    eor #$FF
    inc a
@squareBlue:
    sta z:@componentDistance
    rep #$20
    .a16
    php
    sei
    sep #$20
    .a8
    xba
    lda z:@componentDistance
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    plp
    clc
    adc z:@distance
    cmp z:@bestDistance
    bcs @nextColour
    sta z:@bestDistance
    lda z:@coloursLeft
    sta z:@bestColoursLeft
@nextColour:
    clc
    tya
    adc #$0004
    tay
    sep #$20
    .a8
    dec z:@coloursLeft
    beq @storeNearest
    jmp @colourLoop
@storeNearest:
    lda #$F7
    sec
    sbc z:@bestColoursLeft
    sta f:picColourLookup,x
    plb
    rep #$20
    .a16
    sta @returnA,s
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
