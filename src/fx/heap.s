; fx/heap.s
; C1:3BD3-C1:3D8F
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Fx_InitHeap, Fx_Alloc, Fx_AllocFilled, Fx_Free

; Initialises the heap: clears the first X bytes at 7E:8200 (engine variables and run
; map) and reserves them, then reserves 7E:9000-A25F (blocks $38 on). In: X = byte count.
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
    sta z:$02
    stz z:$03
    lda #$01
    sta z:$07
    ldx a:.loword(fxHeapFirstFree)
    stx z:$04
    lda #$F0
    sec
    sbc a:.loword(fxHeapFirstFree)
    sta z:$01
    lda z:$02
    sta z:$06
@scan:
    lda a:.loword(fxHeapRuns),x
    bne @runUsed
    dec z:$06
    beq @foundRun
    bra @nextBlock
@runUsed:
    lda z:$02
    sta z:$06
    stx z:$04
@nextBlock:
    inx
    dec z:$01
    bne @scan
    ldx #$0000
    bra @return
@foundRun:
    lda #$F0
    sec
    sbc z:$01
    cmp a:.loword(fxHeapHighWater)
    beq @checkFirstFree
    bcc @checkFirstFree
    sta a:.loword(fxHeapHighWater)
@checkFirstFree:
    rep #$20
    .a16
    lda z:$04
    cmp a:.loword(fxHeapFirstFree)
    bne @markStart
    clc
    adc z:$02
    tay
    sep #$20
    .a8
@loop:
    lda a:.loword(fxHeapRuns),y
    beq @setFirstFree
    iny
    dec z:$01
    bne @loop
    ldy #$0000
@setFirstFree:
    sty a:.loword(fxHeapFirstFree)
    rep #$20
    .a16
    lda z:$04
    dec a
@markStart:
    inc a
    tax
    sta z:$04
    sep #$20
    .a8
    lda z:$02
    sta z:$01
@markRun:
    lda z:$01
    sta a:.loword(fxHeapRuns),x
    lda z:$07
    sta a:.loword(fxHeapOwners),x
    inx
    dec z:$01
    bne @markRun
    rep #$20
    .a16
    lda z:$04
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

; Frees the run of blocks at X: clears its run byte, shortens the run lengths of the
; free blocks before it and lowers fxHeapFirstFree. X = 0 or not on a block boundary: nothing.
Fx_FreeBlocks:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    stx z:$02
    txa
    beq @return
    sec
    sbc #$8200
    and #$003F
    bne @return
    lda z:$02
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
    sta z:$01
    rep #$20
    .a16
    and #$00FF
    tax
    sep #$20
    .a8
    lda a:.loword(fxHeapRuns),x
    sta z:$04
    beq @done
    lda a:.loword(fxHeapRuns),x
    sta z:$06
    phx
@loop1:
    stz a:.loword(fxHeapRuns),x
    stz a:.loword(fxHeapOwners),x
    inx
    dec z:$06
    bne @loop1
    plx
    lda z:$04
@loop2:
    dex
    lda a:.loword(fxHeapRuns),x
    sec
    sbc z:$04
    beq @updateFirstFree
    bcc @updateFirstFree
    sta a:.loword(fxHeapRuns),x
    bra @loop2
@updateFirstFree:
    lda z:$01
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
; Out: X = address.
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
    lda $04,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    sta z:$01
    stx z:$04
    jsr Fx_Alloc
    stx z:$02
    lda z:$01
    ldy z:$04
    jsr Fx_FillBytes
    ldx z:$02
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
