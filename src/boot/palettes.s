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
    stx z:$01
    lda #$0002
    jsr Dma_AllocRequest
    lda #$0020
    sta a:DmaRequest::byteCount,x
    lda z:$01
    sta a:DmaRequest::source,x
    lda z:$01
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
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; In: X = palette buffer. Queues a DMA that reads the buffer's 16 colours back from
; CGRAM (DMAP $80, CGDATAREAD), marks the buffer used. Out: A low = palette number.
; Unreferenced.
Pal_ReadBack:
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
    stx z:$01
    lda #$0002
    jsr Dma_AllocRequest
    lda #$0020
    sta a:DmaRequest::byteCount,x
    lda z:$01
    sta a:DmaRequest::source,x
    lda z:$01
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
    ldx z:$01
    stz a:$0000,x
    stz a:$0001,x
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

; Copies colours into a palette buffer. In: X = buffer, A low = first colour << 4 |
; (count - 1), A high = source bank, Y = source address. A, X, Y clobbered.
Pal_Load:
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
    lda #$7F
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
@copyLoop:
    lda [$03],y
    sta a:$0000,x
    iny
    iny
    inx
    inx
    dec z:$01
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
    stx z:$01
    lda #$0002
    jsr Dma_AllocRequest
    lda #$0020
    sta a:DmaRequest::byteCount,x
    lda #.loword(Pal_FixedColours)
    sta a:DmaRequest::source,x
    lda z:$01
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
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; In: X = palette buffer, A = first | last << 8. Rotates the colours first..last down
; by one place (the first moves to the last). Unreferenced.
Pal_RotateDown:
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
    lda #$7F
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
@shiftLoop:
    lda a:$0002,x
    sta a:$0000,x
    inx
    inx
    dec z:$05
    bne @shiftLoop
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

; As Pal_RotateDown in the other direction. Unreferenced.
Pal_RotateUp:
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
    lda #$7F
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
@shiftLoop:
    dex
    dex
    lda a:$0000,x
    sta a:$0002,x
    dec z:$03
    bne @shiftLoop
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
    stx z:$05
    lda #$0010
    jsr Tmap_Alloc
    stx a:.loword(picTilemap)
    clc
    txa
    adc #$0600
    tax
    lda #$000C
    sta z:$03
    lda #$0000
    sta z:$07
@blockRowLoop:
    lda #$0010
    sta z:$01
    sec
    txa
    sbc #$0080
    tax
    stx z:$09
    lda z:$07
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
    dec z:$01
    bne @blockLoop
    sta z:$07
    ldx z:$09
    dec z:$03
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
    stx z:$01
    lda #$0043
    jsr Tile_FreeArea
    lda #$0043
    ldx #$0300
    jsr Tile_AllocArea
@claimLoop:
    lda #$0043
    jsr Tile_AllocTile
    dec z:$01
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
    stx z:$01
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
    ldy z:$01
    jsr Tile_UploadTile
    plb
    pla
    pla
    plp
    pld
    rts
