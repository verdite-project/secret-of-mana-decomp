; fx/heap.s
; C1:3BD3-C1:3D8F
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Fx_InitHeap, Fx_Alloc, Fx_AllocFilled, Fx_Free

; Initialises the heap: clears the first X bytes at 7E:8200 (engine variables and run
; map) and reserves them, then reserves $125F bytes from block $38 (rounded up: 7E:9000-A27F),
; keeping fxHeapFirstFree as the first reservation left it. In: X = byte count.
Fx_InitHeap:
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
    phx
    txy
    .i16
    ldx #$8200
    lda #$00
    jsr Fx_FillBytes
    plx
    jsr Fx_Alloc
    ldx a:.loword(fxHeapFirstFree)
    phx
    ldx #$0038
    stx a:.loword(fxHeapFirstFree)
    ldx #$125F
    jsr Fx_Alloc
    plx
    stx a:.loword(fxHeapFirstFree)
    plb
    plp
    pld
    rts

; Allocates a run of 64-byte blocks. In: A (low byte) = number of blocks. Out: X = address,
; or X = 0 when no run is free. Marks the run with owner 1 and updates fxHeapFirstFree and
; fxHeapHighWater.
Fx_AllocBlocks:
@blocksLeft = $01                       ; blocks left to scan, then to mark
@runLength = $02                        ; A low byte at entry; high byte cleared for the word add
@runStart = $04                         ; block index of the run
@enteredA = $06                         ; stack: A at entry, the copy the prologue pushed
@freeNeeded = $06                       ; free blocks still needed for the run
@owner = $07                            ; written to fxHeapOwners (always 1)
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
    sta z:@runLength
    stz z:@runLength+1
    lda #$01
    sta z:@owner
    ldx a:.loword(fxHeapFirstFree)
    stx z:@runStart
    lda #$F0
    sec
    sbc a:.loword(fxHeapFirstFree)
    sta z:@blocksLeft
    lda z:@runLength
    sta z:@freeNeeded
@scan:
    lda a:.loword(fxHeapRuns),x
    bne @runUsed
    dec z:@freeNeeded
    beq @foundRun
    bra @nextBlock
@runUsed:
    lda z:@runLength
    sta z:@freeNeeded
    stx z:@runStart
@nextBlock:
    inx
    dec z:@blocksLeft
    bne @scan
    ldx #$0000
    bra @return
@foundRun:
    lda #$F0
    sec
    sbc z:@blocksLeft
    cmp a:.loword(fxHeapHighWater)
    beq @checkFirstFree
    bcc @checkFirstFree
    sta a:.loword(fxHeapHighWater)
@checkFirstFree:
    rep #$20
    .a16
    lda z:@runStart
    cmp a:.loword(fxHeapFirstFree)
    bne @markStart
    clc
    adc z:@runLength
    tay
    sep #$20
    .a8
@loop:
    lda a:.loword(fxHeapRuns),y
    beq @setFirstFree
    iny
    dec z:@blocksLeft
    bne @loop
    ldy #$0000
@setFirstFree:
    sty a:.loword(fxHeapFirstFree)
    rep #$20
    .a16
    lda z:@runStart
    dec a
@markStart:
    inc a
    tax
    sta z:@runStart
    sep #$20
    .a8
    lda z:@runLength
    sta z:@blocksLeft
@markRun:
    lda z:@blocksLeft
    sta a:.loword(fxHeapRuns),x
    lda z:@owner
    sta a:.loword(fxHeapOwners),x
    inx
    dec z:@blocksLeft
    bne @markRun
    rep #$20
    .a16
    lda z:@runStart
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$8200
    tax
    sep #$20
    .a8
@return:
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

; Frees the run of blocks at X: clears the run and owner bytes of every block from X to the run's
; end, shortens by that length the run bytes of the blocks before X in the same run (X inside a
; run) and lowers fxHeapFirstFree. X = 0, not on a block boundary or a free block: nothing.
Fx_FreeBlocks:
@blockIndex = $01
@address = $02                          ; X at entry
@runLength = $04
@blocksLeft = $06
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    stx z:@address
    txa
    beq @return
    sec
    sbc #$8200
    and #$003F
    bne @return
    lda z:@address
    sec
    sbc #$8200
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:@blockIndex
    rep #$20
    .a16
    and #$00FF
    tax
    sep #$20
    .a8
    lda a:.loword(fxHeapRuns),x
    sta z:@runLength
    beq @done
    lda a:.loword(fxHeapRuns),x
    sta z:@blocksLeft
    phx
@loop1:
    stz a:.loword(fxHeapRuns),x
    stz a:.loword(fxHeapOwners),x
    inx
    dec z:@blocksLeft
    bne @loop1
    plx
    lda z:@runLength
@loop2:
    dex
    lda a:.loword(fxHeapRuns),x
    sec
    sbc z:@runLength
    beq @updateFirstFree
    bcc @updateFirstFree
    sta a:.loword(fxHeapRuns),x
    bra @loop2
@updateFirstFree:
    lda z:@blockIndex
    cmp a:.loword(fxHeapFirstFree)
    bcs @done
    sta a:.loword(fxHeapFirstFree)
@done:
    rep #$20
    .a16
@return:
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Allocates memory. In: X = size in bytes (rounded up to 64-byte blocks).
; Out: X = address, or 0 when no run is free (Fx_AllocBlocks).
Fx_Alloc:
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
    adc #$003F
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    jsr Fx_AllocBlocks
    plb
    plp
    pld
    rts

; Allocates memory and fills it. In: X = size in bytes, A low byte = fill byte.
; Out: X = address.
Fx_AllocFilled:
@fillByte = $01                         ; A low byte at entry
@address = $02
@enteredA = $04                         ; stack: A at entry, the copy the prologue pushed
@size = $04                             ; X at entry
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0003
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
    sta z:@fillByte
    stx z:@size
    jsr Fx_Alloc
    stx z:@address
    lda z:@fillByte
    ldy z:@size
    jsr Fx_FillBytes
    ldx z:@address
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0005
    tcs
    plp
    pld
    rts

; Frees memory allocated with Fx_Alloc (Fx_FreeBlocks). In: X = address.
Fx_Free:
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
    jsr Fx_FreeBlocks
    plb
    plp
    pld
    rts
