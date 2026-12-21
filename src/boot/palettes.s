; boot/palettes.s
; 7E:BB67-7E:BF6E
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Pal_Init, Pal_Alloc, Pal_Upload, Pal_Load, Pic_InitOutput, Pic_StartRowTiles, Pic_FreeOutput
.export Pic_UploadBlockTiles

; Allocates palBuffers ($400 zeroed bytes: 16 buffers of 32 bytes, save copies at +$200)
; and marks the 16 buffers free (first word $8000).
Pal_Init:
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
    rep #$20
    .a16
    ldx #$0400
    lda #$0000
    jsr Mem_AllocFilled
    stx a:.loword(palBuffers)
    ldy #$0010
@markLoop:
    lda #$8000
    sta a:$0000,x
    clc
    txa
    adc #$0020
    tax
    dey
    bne @markLoop
    plb
    plp
    pld
    rts

; Frees the palBuffers block. Unreferenced.
Pal_Shutdown:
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
    ldx a:.loword(palBuffers)
    jsr Mem_Free
    plb
    plp
    pld
    rts

; Claims a free palette buffer. In: A low = first palette to try (low nibble; 0 = BG
; palettes, 8 = sprite palettes); the 8 buffers from there are scanned. Out: X = buffer
; (first word cleared = used), 0 if all 8 are taken.
Pal_Alloc:
    phd
    php
    rep #$30
    .a16
    .i16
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
    and #$000F
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:.loword(palBuffers)
    tax
    ldy #$0008
@scanLoop:
    lda #$8000
    bit a:$0000,x
    bne @claim
    clc
    txa
    adc #$0020
    tax
    dey
    bne @scanLoop
    ldx #$0000
    bra @return
@claim:
    stz a:$0000,x
@return:
    plb
    plp
    pld
    rts

; Marks a palette buffer free (first word $8000). Unreferenced.
Pal_Free:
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
    rep #$20
    .a16
    lda #$8000
    sta a:$0000,x
    plb
    plp
    pld
    rts

; Queues a CGRAM DMA (type 2) of the 32 bytes of a palette buffer to its slot.
; In: X = buffer. Out: A low = palette number 0-15; X, Y clobbered.
Pal_Upload:
@buffer = $01                           ; X at entry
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
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    stx z:@buffer
    lda #$0002
    jsr Dma_AllocRequest
    lda #$0020
    sta a:DmaRequest::byteCount,x
    lda z:@buffer
    sta a:DmaRequest::source,x
    lda z:@buffer
    sec
    sbc a:.loword(palBuffers)
    lsr a
    sep #$20
    .a8
    pha
    sta a:DmaRequest::dest,x
    lda #$7F
    sta a:DmaRequest::source+2,x
    jsr Dma_Submit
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

; In: X = palette buffer. Queues a DMA that reads the buffer's 16 colours back from
; CGRAM (DMAP $80, CGDATAREAD), marks the buffer used. Out: A low = palette number.
; Unreferenced.
Pal_ReadBack:
@buffer = $01                           ; X at entry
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
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    stx z:@buffer
    lda #$0002
    jsr Dma_AllocRequest
    lda #$0020
    sta a:DmaRequest::byteCount,x
    lda z:@buffer
    sta a:DmaRequest::source,x
    lda z:@buffer
    sec
    sbc a:.loword(palBuffers)
    lsr a
    sep #$20
    .a8
    pha
    sta a:DmaRequest::dest,x
    lda #$7F
    sta a:DmaRequest::source+2,x
    lda #$80
    sta a:DmaRequest::dmap,x
    lda #$3B
    sta a:DmaRequest::bbad,x
    jsr Dma_Submit
    ldx z:@buffer
    stz a:$0000,x
    stz a:$0001,x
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

; Copies colours into a palette buffer. In: X = buffer, A low = first colour << 4 |
; (count - 1), A high = source bank, Y = source address. A, X, Y clobbered.
Pal_Load:
@colourSpec = $01                       ; A low at entry: first colour << 4 | count - 1
@coloursLeft = $01
@source = $03                           ; Y, A high at entry
@buffer = $06                           ; X at entry
@enteredA = $06                         ; stack: A at entry, the copy the prologue pushed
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
    lda #$7F
    pha
    plb
    pla
    sta z:@colourSpec
    xba
    sta z:@source+2
    xba
    sty z:@source
    stx z:@buffer
    rep #$20
    .a16
    and #$00F0
    lsr a
    lsr a
    lsr a
    clc
    adc z:@buffer
    tax
    lda z:@colourSpec
    and #$000F
    inc a
    sta z:@coloursLeft
    ldy #$0000
@copyLoop:
    lda [@source],y
    sta a:$0000,x
    iny
    iny
    inx
    inx
    dec z:@coloursLeft
    bne @copyLoop
    plb
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

; 16 colours (colour 1 white, the rest black), uploaded by the unreferenced Pal_UploadFixed.
Pal_FixedColours:
    .word $0000, $7FFF, $0000, $0000, $0000, $0000, $0000, $0000
    .word $0000, $0000, $0000, $0000, $0000, $0000, $0000, $0000

; Queues a CGRAM DMA of Pal_FixedColours to the slot of the palette buffer at X (the
; buffer itself is not changed). Out: A low = palette number. Unreferenced.
Pal_UploadFixed:
@buffer = $01                           ; X at entry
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
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    stx z:@buffer
    lda #$0002
    jsr Dma_AllocRequest
    lda #$0020
    sta a:DmaRequest::byteCount,x
    lda #.loword(Pal_FixedColours)
    sta a:DmaRequest::source,x
    lda z:@buffer
    sec
    sbc a:.loword(palBuffers)
    lsr a
    sep #$20
    .a8
    pha
    sta a:DmaRequest::dest,x
    lda #$7E
    sta a:DmaRequest::source+2,x
    jsr Dma_Submit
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

; In: X = palette buffer, A = first | last << 8. Rotates the colours first..last down
; by one place (the first moves to the last). Unreferenced.
Pal_RotateDown:
@buffer = $01                           ; X at entry; not read back
@firstColour = $03                      ; A low at entry, doubled into a byte offset
@savedColour = $03                      ; the first colour, stored at the end
@colourRange = $05                      ; A at entry: first | last << 8
@enteredA = $05                         ; stack: A at entry, the copy the prologue pushed
@shiftsLeft = $05                       ; last - first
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
    lda #$7F
    pha
    plb
    pla
    rep #$20
    .a16
    stx z:@buffer
    sta z:@colourRange
    and #$00FF
    sta z:@firstColour
    lda z:@colourRange
    xba
    and #$00FF
    sec
    sbc z:@firstColour
    beq @return
    bcc @return
    sta z:@shiftsLeft
    asl z:@firstColour
    clc
    txa
    adc z:@firstColour
    tax
    lda a:$0000,x
    sta z:@savedColour
@shiftLoop:
    lda a:$0002,x
    sta a:$0000,x
    inx
    inx
    dec z:@shiftsLeft
    bne @shiftLoop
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

; As Pal_RotateDown in the other direction. Unreferenced.
Pal_RotateUp:
@buffer = $01                           ; X at entry; not read back
@firstColour = $03                      ; A low at entry
@shiftsLeft = $03                       ; last - first
@colourRange = $05                      ; A at entry: first | last << 8
@enteredA = $05                         ; stack: A at entry, the copy the prologue pushed
@lastColour = $05                       ; doubled into a byte offset
@savedColour = $05                      ; the last colour, stored at the start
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
    lda #$7F
    pha
    plb
    pla
    rep #$20
    .a16
    stx z:@buffer
    sta z:@colourRange
    and #$00FF
    sta z:@firstColour
    lda z:@colourRange
    xba
    and #$00FF
    sta z:@lastColour
    sec
    sbc z:@firstColour
    beq @return
    bcc @return
    sta z:@shiftsLeft
    asl z:@lastColour
    clc
    txa
    adc z:@lastColour
    tax
    lda a:$0000,x
    sta z:@savedColour
@shiftLoop:
    dex
    dex
    lda a:$0000,x
    sta a:$0002,x
    dec z:@shiftsLeft
    bne @shiftLoop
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

; In: X = palette buffer. Out: A = its number 0-7. Unreferenced.
Pal_GetNumber:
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
    rep #$20
    .a16
    txa
    sec
    sbc a:.loword(palBuffers)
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

; Copies the 32 bytes of the palette buffer at X to X + $200. Unreferenced.
Pal_SaveCopy:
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
    rep #$20
    .a16
    txa
    clc
    adc #$0200
    tay
    lda #$0020
    jsr Util_Copy
    plb
    plp
    pld
    rts

; Copies X + $200 back to the palette buffer at X. Unreferenced.
Pal_RestoreCopy:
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
    rep #$20
    .a16
    txa
    clc
    adc #$0200
    txy
    tax
    lda #$0020
    jsr Util_Copy
    plb
    plp
    pld
    rts

; One byte $07 after the palette helpers; no reader.
Unused_PalTrailingByte:
    .byte $07

; Picture output set-up: the BG1 8bpp tile area ($180 tiles) and a 32x32 tilemap
; (picTilemap) whose top 24 rows hold 12 rows of 16 2x2 blocks numbered upwards from the
; bottom (each block TL, BL, BR, TR = n..n+3); the rows below come from
; Pic_CopyTilemapRows; uploads it.
Pic_InitOutput:
@blocksLeft = $01                       ; of the 16 in the block row
@blockRowsLeft = $03
@tileVram = $05                         ; Tile_AllocArea; not read back
@tileNumber = $07                       ; next block's first tile
@blockRowStart = $09                    ; tilemap address of the block row
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$000A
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
    lda #$0043
    ldx #$0180
    jsr Tile_AllocArea
    stx z:@tileVram
    lda #$0010
    jsr Tmap_Alloc
    stx a:.loword(picTilemap)
    clc
    txa
    adc #$0600
    tax
    lda #$000C
    sta z:@blockRowsLeft
    lda #$0000
    sta z:@tileNumber
@blockRowLoop:
    lda #$0010
    sta z:@blocksLeft
    sec
    txa
    sbc #$0080
    tax
    stx z:@blockRowStart
    lda z:@tileNumber
@blockLoop:
    sta a:$0000,x
    inc a
    sta a:$0040,x
    inc a
    sta a:$0042,x
    inc a
    sta a:$0002,x
    inc a
    inx
    inx
    inx
    inx
    dec z:@blocksLeft
    bne @blockLoop
    sta z:@tileNumber
    ldx z:@blockRowStart
    dec z:@blockRowsLeft
    bne @blockRowLoop
    lda a:.loword(picTilemap)
    clc
    adc #$0600
    tax
    jsr Pic_CopyTilemapRows
    ldx a:.loword(picTilemap)
    jsr Tmap_Upload
    plb
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

; In: X = tiles (nonzero). Frees the picture's BG1 tile area, re-allocates it with
; $300 tiles and claims the first X of them, so Tile_AllocTile continues after them.
Pic_StartRowTiles:
@tilesLeft = $01                        ; X at entry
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
    rep #$20
    .a16
    stx z:@tilesLeft
    lda #$0043
    jsr Tile_FreeArea
    lda #$0043
    ldx #$0300
    jsr Tile_AllocArea
@claimLoop:
    lda #$0043
    jsr Tile_AllocTile
    dec z:@tilesLeft
    bne @claimLoop
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Frees the picture's tilemap and tile area.
Pic_FreeOutput:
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
    ldx a:.loword(picTilemap)
    jsr Tmap_Free
    lda #$43
    jsr Tile_FreeArea
    plb
    plp
    pld
    rts

; In: A low = bank, X = address of a 64-byte 8bpp tile. Copies it to a heap block,
; claims the next picture tile and queues its upload with request type 9 (the heap
; block is freed after the transfer).
Pic_UploadBlockTiles:
@tileCopy = $01                         ; Mem_Alloc block the tile is copied to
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
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    ldy #$0040
    phy
    pha
    phx
    tyx
    jsr Mem_Alloc
    stx z:@tileCopy
    lda #$7F
    pha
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
    lda #$43
    jsr Tile_AllocTile
    lda #$FF
    xba
    lda #$7F
    ldy z:@tileCopy
    jsr Tile_UploadTile
    plb
    pla
    pla
    plp
    pld
    rts
