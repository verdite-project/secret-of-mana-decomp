; boot/boot_7ebf6e.s
; 7E:BF6E-7E:D6D3
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Ppu_InitQueue, Ppu_LoadDefaults, Ppu_GetShadow, Ppu_BeginWrite, Ppu_QueueWrite
.export Ppu_CountQueued, Ppu_FlushQueue, Ppu_CommitShadow, Rng_Below, Rng_Seed, Util_BitMask
.export Util_HighestBit, Util_Fill, Util_Copy, Util_CopyFar, Tmap_Init, Tmap_Alloc, Tmap_Free
.export Tmap_Upload, Defer_Init, Defer_RunAll, Timer_InitPool, Timer_Alloc, Timer_Free
.export Timer_FreeOwnedBy, Timer_Start, Timer_Stop, Timer_Resume, Timer_TickBeforeVblank
.export Timer_TickRemaining, Title_UpdatePauseMarker, Vram_Init, Vram_AllocUnits, Vram_FreeUnits
.export Vram_GetOwner

; Allocates ppuShadow (96 zeroed bytes; INIDISP $0F, CGWSEL $30, COLDATA $E0) and
; ppuWritePool (64 nodes of 4 bytes); nodes 1-63 go on the free list (offset 0 means end
; of list, so node 0 is never used). Both lists start empty, each tail pointing at its
; list head word, which acts as a pseudo node.
Ppu_InitQueue:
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
    lda #$0000
    ldx #$0060
    jsr Mem_AllocFilled
    stx a:.loword(ppuShadow)
    sep #$20
    .a8
    lda #$0F
    sta a:<INIDISP,x
    lda #$30
    sta a:<CGWSEL,x
    lda #$E0
    sta a:<COLDATA,x
    ldx #$0100
    jsr Mem_Alloc
    rep #$20
    .a16
    stx a:.loword(ppuWritePool)
    txa
    clc
    adc #$0004
    sta a:.loword(ppuWriteFreeHead)
    tax
    ldy #$003E
@linkLoop:
    clc
    adc #$0004
    sta a:PpuWriteNode::freeLink,x
    tax
    dey
    bne @linkLoop
    stz a:PpuWriteNode::freeLink,x
    stz a:.loword(ppuQueuedList)
    lda #$02DE
    sta a:.loword(ppuQueuedTail)
    stz a:.loword(ppuFlushList)
    lda #$02DA
    sta a:.loword(ppuFlushTail)
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Queues the 38 default register writes from the (register, value) byte pairs at
; 7E:6072 (value high byte 0).
Ppu_LoadDefaults:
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
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    ldx #$6072
    stx z:$02
    lda #$7E
    sta z:$04
    lda #$26
    sta z:$01
@defaultLoop:
    lda [$02]
    jsr Ppu_BeginWrite
    ldy #$0001
    lda [$02],y
    sta a:PpuWriteNode::value,x
    stz a:PpuWriteNode::value+1,x
    jsr Ppu_QueueWrite
    ldx z:$02
    inx
    inx
    stx z:$02
    dec z:$01
    bne @defaultLoop
    plb
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Out: X = ppuShadow.
Ppu_GetShadow:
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
    ldx a:.loword(ppuShadow)
    plb
    plp
    pld
    rts

; Takes a free write node. In: A low = register ($21xx low byte). Out: X = Y = node with
; register set and value preloaded from the shadow (at the register, or at the shadow
; offset in 7E:603E for registers written twice), A = that value; X = 0 if the pool is
; empty. The caller changes value and passes X to Ppu_QueueWrite.
Ppu_BeginWrite:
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
    ldx a:.loword(ppuWriteFreeHead)
    beq @return
    php
    sei
    and #$00FF
    pha
    lda a:PpuWriteNode::freeLink,x
    sta a:.loword(ppuWriteFreeHead)
    pla
    sta a:PpuWriteNode::register,x
    txy
    tax
    lda f:$7E603E,x
    and #$00FF
    beq @readShadow
    cmp #$0001
    beq @readShadow
    tax
@readShadow:
    txa
    clc
    adc a:.loword(ppuShadow)
    tax
    lda a:$0000,x
    sta a:PpuWriteNode::value,y
    tyx
    plp
@return:
    plb
    plp
    pld
    rts

; Returns a write node to the free list without queueing it. In: X = node (0 ignored).
; Unreferenced.
Ppu_CancelWrite:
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
    beq @return
    php
    sei
    lda a:.loword(ppuWriteFreeHead)
    sta a:PpuWriteNode::freeLink,x
    stx a:.loword(ppuWriteFreeHead)
    plp
@return:
    plb
    plp
    pld
    rts

; Appends a write node to ppuQueuedList. In: X = node (0 ignored). Y clobbered.
Ppu_QueueWrite:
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
    beq @return
    php
    sei
    sec
    sbc a:.loword(ppuWritePool)
    sep #$20
    .a8
    ldy a:.loword(ppuQueuedTail)
    sta a:PpuWriteNode::next,y
    stz a:PpuWriteNode::next,x
    rep #$20
    .a16
    stx a:.loword(ppuQueuedTail)
    plp
@return:
    plb
    plp
    pld
    rts

; Out: A = X = number of nodes on ppuFlushList and ppuQueuedList.
Ppu_CountQueued:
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
    ldx #$0000
    ldy #$02DA
@countFlushList:
    lda a:PpuWriteNode::next,y
    and #$00FF
    beq @queuedList
    clc
    adc a:.loword(ppuWritePool)
    tay
    inx
    bra @countFlushList
@queuedList:
    ldy #$02DE
@countQueuedList:
    lda a:PpuWriteNode::next,y
    and #$00FF
    beq @return
    clc
    adc a:.loword(ppuWritePool)
    tay
    inx
    bra @countQueuedList
@return:
    txa
    plb
    plp
    pld
    rts

; Writes every node of ppuFlushList and then ppuQueuedList to $21xx: the low byte to the
; register, then per 7E:603E nothing, the high byte to the next register (1) or the high
; byte to the same register (write-twice registers). Lists are left as they are.
; ppuFlushList is never filled in this program.
Ppu_FlushQueue:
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
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    lda #$2100
    sta z:$01
    lda #$0000
    sta z:$03
    ldy #$02DA
@flushListLoop:
    lda a:PpuWriteNode::next,y
    and #$00FF
    beq @queuedList
    clc
    adc a:.loword(ppuWritePool)
    tay
    pha
    lda a:PpuWriteNode::register,y
    and #$00FF
    tax
    lda a:PpuWriteNode::value,y
    sep #$20
    .a8
    txy
    sta [$01],y
    lda f:$7E603E,x
    beq @nextFlush
    cmp #$01
    bne @writeSecondByte
    iny
@writeSecondByte:
    xba
    sta [$01],y
@nextFlush:
    ply
    rep #$20
    .a16
    bra @flushListLoop
@queuedList:
    ldy #$02DE
@queuedListLoop:
    lda a:PpuWriteNode::next,y
    and #$00FF
    beq @return
    clc
    adc a:.loword(ppuWritePool)
    tay
    pha
    lda a:PpuWriteNode::register,y
    and #$00FF
    tax
    lda a:PpuWriteNode::value,y
    sep #$20
    .a8
    txy
    sta [$01],y
    lda f:$7E603E,x
    beq @nextQueued
    cmp #$01
    bne @writeQueuedSecond
    iny
@writeQueuedSecond:
    xba
    sta [$01],y
@nextQueued:
    ply
    rep #$20
    .a16
    bra @queuedListLoop
@return:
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

; After Ppu_FlushQueue: copies every queued value into ppuShadow (same layout rules,
; write-twice registers keep the whole word at their 7E:603E shadow offset), frees the
; nodes of ppuQueuedList and empties it. X clobbered.
Ppu_CommitShadow:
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
    lda a:.loword(ppuShadow)
    sta z:$01
    ldy #$02DA
@flushListLoop:
    lda a:PpuWriteNode::next,y
    and #$00FF
    beq @queuedList
    clc
    adc a:.loword(ppuWritePool)
    tax
    pha
    lda a:PpuWriteNode::register,x
    and #$00FF
    tay
    lda a:PpuWriteNode::value,x
    sep #$20
    .a8
    sta ($01),y
    tyx
    lda f:$7E603E,x
    beq @nextFlush
    cmp #$01
    bne @secondShadowByte
    iny
    xba
    sta ($01),y
    bra @nextFlush
@secondShadowByte:
    lda ($01),y
    rep #$20
    .a16
    pha
    lda f:$7E603E,x
    and #$00FF
    tay
    pla
    sta ($01),y
    sep #$20
    .a8
@nextFlush:
    ply
    rep #$20
    .a16
    bra @flushListLoop
@queuedList:
    ldy #$02DE
@queuedListLoop:
    lda a:PpuWriteNode::next,y
    and #$00FF
    beq @freeLast
    clc
    adc a:.loword(ppuWritePool)
    tax
    pha
    cpy #$02DE
    beq @storeShadow
    lda a:.loword(ppuWriteFreeHead)
    sta a:PpuWriteNode::freeLink,y
    sty a:.loword(ppuWriteFreeHead)
@storeShadow:
    lda a:PpuWriteNode::register,x
    and #$00FF
    tay
    lda a:PpuWriteNode::value,x
    sep #$20
    .a8
    sta ($01),y
    tyx
    lda f:$7E603E,x
    beq @nextQueued
    cmp #$01
    bne @queuedSecondShadow
    iny
    xba
    sta ($01),y
    bra @nextQueued
@queuedSecondShadow:
    lda ($01),y
    rep #$20
    .a16
    pha
    lda f:$7E603E,x
    and #$00FF
    tay
    pla
    sta ($01),y
    sep #$20
    .a8
@nextQueued:
    ply
    rep #$20
    .a16
    bra @queuedListLoop
@freeLast:
    cpy #$02DE
    beq @resetQueue
    lda a:.loword(ppuWriteFreeHead)
    sta a:PpuWriteNode::freeLink,y
    sty a:.loword(ppuWriteFreeHead)
@resetQueue:
    stz a:.loword(ppuQueuedList)
    lda #$02DE
    sta a:.loword(ppuQueuedTail)
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Lagged subtractive step over the 15 bytes of rngState: rngIndex moves to the next
; byte (wrapping at 15), which becomes previous - itself. Out: A = that byte (high 0),
; X = new index, Y = old index.
Rng_Step:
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
    xba
    lda a:.loword(rngIndex)
    tay
    sep #$20
    inc a
    cmp #$0F
    bcc @storeIndex
    lda #$00
@storeIndex:
    sta a:.loword(rngIndex)
    tax
    lda a:.loword(rngState),y
    sec
    sbc a:.loword(rngState),x
    sta a:.loword(rngState),x
    plb
    plp
    pld
    rts

; Random number below n. In: A low = n (0 means 256). Draws Rng_Step bytes masked to the
; bit length of n - 1 until one is below n. Out: A = 0..n-1 (high byte 0).
Rng_Below:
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
    and #$00FF
    bne @storeRange
    lda #$0100
@storeRange:
    sta z:$01
    dec a
    beq @return
    tax
    jsr Util_HighestBit
    sec
    sbc #$0008
    eor #$FFFF
    inc a
    tay
    lda #$01FF
@maskLoop:
    lsr a
    dey
    bne @maskLoop
    sta z:$03
@drawLoop:
    jsr Rng_Step
    and z:$03
    cmp z:$01
    bcs @drawLoop
@return:
    plb
    sep #$20
    .a8
    sta $04,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Seeds the generator. In: X = seed ($7524 when 0). Fills rngState's 15 bytes from a
; 16-bit LFSR (bit 0 xor bit 14 shifted in at the top; each byte waits for a set bit 0),
; repeating the fill until every bit is set in some byte; rngIndex = 0.
Rng_Seed:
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
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    txa
    bne @storeSeed
    lda #$7524
@storeSeed:
    sta z:$03
@fillLoop:
    ldx #$02E5
    sep #$20
    .a8
    lda #$0F
    sta z:$01
@byteLoop:
    rep #$20
    .a16
    lda z:$03
    and #$4001
    beq @shiftZero
    eor #$4001
    beq @shiftZero
    lda z:$03
    ora #$8000
    lsr a
    sta z:$03
    bra @checkBit
@shiftZero:
    lda z:$03
    lsr a
    sta z:$03
@checkBit:
    bit #$0001
    beq @byteLoop
    lsr a
    sep #$20
    .a8
    sta a:$0000,x
    inx
    dec z:$01
    bne @byteLoop
    sep #$20
    ldx #$02E5
    lda #$0F
    sta z:$01
    lda #$00
@orLoop:
    ora a:$0000,x
    inx
    dec z:$01
    bne @orLoop
    cmp #$FF
    bne @fillLoop
    stz a:.loword(rngIndex)
    plb
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; In: A = n (low nibble). Out: A = X = 1 << n.
Util_BitMask:
    phd
    php
    rep #$30
    .a16
    .i16
    and #$000F
    tax
    lda #$0001
    cpx #$0000
    beq @return
@shiftLoop:
    asl a
    dex
    bne @shiftLoop
@return:
    tax
    plp
    pld
    rts

; In: X = value. Out: A = number of its highest set bit (0-15), $FF if X = 0. X clobbered.
Util_HighestBit:
    phd
    php
    rep #$30
    .a16
    .i16
    txa
    ldx #$0010
@scanLoop:
    asl a
    bcs @found
    dex
    bne @scanLoop
    lda #$00FF
    bra @return
@found:
    txa
    dec a
@return:
    plp
    pld
    rts

; Fills memory in bank DB. In: A low = byte, X = address, Y = count (0 does nothing).
; Over $80 bytes it stores the first byte and lets Util_Copy smear it forward one byte at
; a time (relies on its forward MVN); shorter fills store words.
Util_Fill:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    cpy #$0000
    beq @return
    sta a:$0000,x
    cpy #$0081
    bcc @wordFill
    rep #$20
    .a16
    tya
    txy
    iny
    dec a
    sep #$20
    .a8
    beq @return
    jsr Util_Copy
    bra @return
@wordFill:
    pha
    tya
    and #$01
    beq @fillWords
    pla
    inx
    dey
    beq @return
    pha
@fillWords:
    lda $01,s
    xba
    pla
    rep #$20
    .a16
@wordLoop:
    sta a:$0000,x
    inx
    inx
    dey
    dey
    bne @wordLoop
    sep #$20
    .a8
@return:
    plp
    pld
    rts

; Copies A bytes from X to Y within bank DB, forward (lowest address first). 21 bytes or
; more go through an MVN DB,DB + RTL built in the stack frame, at most 256 bytes per run
; with interrupts off during each run; Util_CopyResume is where it returns. Out: X, Y
; past the end; A clobbered.
Util_Copy:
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
    cmp #$0000
    bne @checkSize
    jmp Util_CopyDone
@checkSize:
    cmp #$0015
    bcc Util_CopySmall
    phb
    dec a
    sta z:$05
    sep #$20
    .a8
    lda #$54
    sta z:$01
    lda $01,s
    sta z:$02
    lda $01,s
    sta z:$03
    lda #$6B
    sta z:$04
    inc z:$06

Util_CopyMoveChunk:
    php
    .a8
    lda #$7E
    pha
    rep #$20
    .a16
    lda #.loword(Util_CopyResume-1)
    pha
    sep #$20
    .a8
    lda #$00
    pha
    rep #$20
    .a16
    tdc
    clc
    adc #$0000
    pha
    sep #$20
    .a8
    lda #$00
    xba
    lda z:$05
    sei
    rtl

; Resumes Util_Copy after the MVN it built in its stack frame: that code ends with RTL to this
; address (pushed as Util_CopyResume-1), so no instruction branches here.
Util_CopyResume:
    plp
    sta z:$05
    dec z:$06
    bne Util_CopyMoveChunk
    plb
    rep #$20
    .a16
    bra Util_CopyDone

Util_CopySmall:
    .a16
    bit #$0001
    beq @wordCopy
    pha
    sep #$20
    .a8
    lda a:$0000,x
    sta a:$0000,y
    rep #$20
    .a16
    inx
    iny
    pla
    dec a
    beq Util_CopyDone
@wordCopy:
    lsr a
    sta z:$05
@wordLoop:
    lda a:$0000,x
    sta a:$0000,y
    inx
    inx
    iny
    iny
    dec z:$05
    bne @wordLoop

Util_CopyDone:
    tsc
    clc
    .a16
    adc #$0006
    tcs
    plp
    pld
    rts

; Copies between any banks. Stack arguments (the caller pushes, then drops 8 bytes):
; count word, source bank, source address, destination bank, destination address
; (pushed in that order). Over 16 bytes it runs an MVN built in the stack frame in runs of
; at most 256 bytes with interrupts off (returns at Util_CopyFarResume). A, X, Y clobbered.
Util_CopyFar:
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
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    rep #$20
    .a16
    lda z:$10
    beq Util_CopyFarDone
    cmp #$0011
    bcc Util_CopyFarSmall
    dec a
    sta z:$10
    sep #$20
    .a8
    lda #$54
    sta z:$01
    lda z:$0C
    sta z:$02
    lda z:$0F
    sta z:$03
    lda #$6B
    sta z:$04
    ldy z:$0A
    ldx z:$0D
    inc z:$11

Util_CopyFarMoveChunk:
    php
    .a8
    lda #$7E
    pha
    rep #$20
    .a16
    lda #.loword(Util_CopyFarResume-1)
    pha
    sep #$20
    .a8
    lda #$00
    pha
    rep #$20
    .a16
    tdc
    clc
    adc #$0000
    pha
    sep #$20
    .a8
    lda #$00
    xba
    lda z:$10
    sei
    rtl

; Resumes Util_CopyFar after the MVN built in its stack frame (return address pushed at 7E:C48C).
Util_CopyFarResume:
    xba
    plp
    xba
    sta z:$10
    dec z:$11
    bne Util_CopyFarMoveChunk
    rep #$20
    .a16
    bra Util_CopyFarDone

Util_CopyFarSmall:
    .i16
    ldy #$0000
    .a16
    bit #$0001
    beq @wordCopy
    sep #$20
    .a8
    lda [$0D],y
    sta [$0A],y
    rep #$20
    .a16
    iny
    dec a
    beq Util_CopyFarDone
@wordCopy:
    lsr a
    tax
@wordLoop:
    lda [$0D],y
    sta [$0A],y
    iny
    iny
    dex
    bne @wordLoop

Util_CopyFarDone:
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

; In: X = source, Y = destination, A = bytes, bank DB. Copies from the end backwards
; (safe for overlapping blocks with the destination higher); 21 bytes or more through an
; MVP built in the stack frame, entered and left with RTS (returns at
; Util_CopyBackwardResume). Out: X, Y at the block starts.
Util_CopyBackward:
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
    cmp #$0000
    bne @checkSize
    jmp Util_CopyBackwardDone
@checkSize:
    cmp #$0015
    bcc Util_CopyBackwardSmall
    phb
    dec a
    sta z:$05
    sep #$20
    .a8
    lda #$44
    sta z:$01
    lda $01,s
    sta z:$02
    lda $01,s
    sta z:$03
    lda #$60
    sta z:$04
    clc
    rep #$20
    .a16
    txa
    adc z:$05
    tax
    sep #$20
    .a8
    clc
    rep #$20
    .a16
    tya
    adc z:$05
    tay
    sep #$20
    .a8
    inc z:$06

Util_CopyBackwardMoveChunk:
    php
    rep #$20
    .a16
    lda #.loword(Util_CopyBackwardResume-1)
    pha
    tdc
    clc
    adc #$0000
    pha
    sep #$20
    .a8
    lda #$00
    xba
    lda z:$05
    sei
    rts

; Resumes Util_CopyBackward after the MVP built in its stack frame (return address pushed at 7E:C524).
Util_CopyBackwardResume:
    xba
    plp
    xba
    sta z:$05
    dec z:$06
    bne Util_CopyBackwardMoveChunk
    plb
    rep #$20
    .a16
    bra Util_CopyBackwardDone

Util_CopyBackwardSmall:
    sta z:$05
    clc
    txa
    adc z:$05
    tax
    clc
    tya
    adc z:$05
    tay
    lda z:$05
    .a16
    bit #$0001
    beq @wordCopy
    dex
    dey
    sep #$20
    .a8
    lda a:$0000,x
    sta a:$0000,y
    rep #$20
    .a16
    lda z:$05
    dec a
    beq Util_CopyBackwardDone
@wordCopy:
    lsr a
    sta z:$05
@wordLoop:
    dex
    dex
    dey
    dey
    lda a:$0000,x
    sta a:$0000,y
    dec z:$05
    bne @wordLoop

Util_CopyBackwardDone:
    tsc
    clc
    .a16
    adc #$0006
    tcs
    plp
    pld
    rts

; In: X = sorted word array, A = count, Y = value. Binary search (unsigned). Out: X =
; position of the value or where it would be inserted, Y = the value if found, else 0.
Util_SearchSorted:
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
    stx z:$01
    asl a
    beq @notFound
    clc
    adc z:$01
    sta z:$03
    clc
    adc z:$01
@searchLoop:
    ror a
    and #$FFFE
    tax
    tya
    cmp a:$0000,x
    beq @return
    bcc @lowerHalf
    inx
    inx
    stx z:$01
    txa
    cmp z:$03
    beq @notFound
    clc
    adc z:$03
    bra @searchLoop
@lowerHalf:
    stx z:$03
    txa
    cmp z:$01
    beq @notFound
    clc
    adc z:$01
    bra @searchLoop
@notFound:
    ldy #$0000
@return:
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; In: X = sorted word array, A = count, Y = value. Inserts the value in order, moving
; the tail up one word (Util_CopyBackward). Out: A = value, X = its position.
; Unreferenced.
Util_InsertSorted:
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
    sty z:$03
    sta z:$05
    cmp #$0000
    beq @store
    jsr Util_SearchSorted
    txa
    sec
    sbc z:$01
    lsr a
    sec
    sbc z:$05
    beq @store
    eor #$FFFF
    inc a
    asl a
    txy
    iny
    iny
    phx
    jsr Util_CopyBackward
    plx
@store:
    lda z:$03
    sta a:$0000,x
    plb
    sta $05,s
    tsc
    clc
    adc #$0004
    tcs
    pla
    plp
    pld
    rts

; In: X, Y = rectangles (+0 left, +2 top, +4 right, +6 bottom), A = result. Writes
; their intersection and returns 1, or zeroes and 0 when they do not overlap. Unreferenced.
Util_IntersectRects:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0008
    tcd
    tcs
    lda $09,s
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
    sta z:$01
    lda a:Rect::right,x
    cmp a:Rect::right,y
    bcc @storeRight
    lda a:Rect::right,y
@storeRight:
    sta z:$07
    lda a:Rect::bottom,x
    cmp a:Rect::bottom,y
    bcc @storeBottom
    lda a:Rect::bottom,y
@storeBottom:
    sta z:$09
    lda a:Rect::left,x
    cmp a:Rect::left,y
    bcs @checkWidth
    lda a:Rect::left,y
@checkWidth:
    cmp z:$07
    bcs @noOverlap
    sta z:$03
    lda a:Rect::top,x
    cmp a:Rect::top,y
    bcs @checkHeight
    lda a:Rect::top,y
@checkHeight:
    cmp z:$09
    bcs @noOverlap
    sta z:$05
    ldx z:$01
    lda z:$03
    sta a:Rect::left,x
    lda z:$05
    sta a:Rect::top,x
    lda z:$07
    sta a:Rect::right,x
    lda z:$09
    sta a:Rect::bottom,x
    lda #$0001
    bra @return
@noOverlap:
    ldx z:$01
    stz a:Rect::left,x
    stz a:Rect::top,x
    stz a:Rect::right,x
    stz a:Rect::bottom,x
    lda #$0000
@return:
    plb
    sta $09,s
    tsc
    clc
    adc #$0008
    tcs
    pla
    plp
    pld
    rts

; Allocates tmapRecords: 4 zeroed records of 8 bytes, one per BG.
Tmap_Init:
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
    ldx #$0020
    jsr Mem_AllocFilled
    stx a:.loword(tmapRecords)
    plb
    plp
    pld
    rts

; Frees every tilemap buffer and its VRAM units, then the records. Unreferenced.
Tmap_Shutdown:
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
    ldy a:.loword(tmapRecords)
    beq @return
    lda #$04
    sta z:$01
@recordLoop:
    ldx a:TilemapRecord::buffer,y
    beq @freeVram
    phy
    jsr Mem_Free
    ply
@freeVram:
    lda a:TilemapRecord::vramUnit,y
    beq @nextRecord
    phy
    jsr Vram_FreeUnits
    ply
@nextRecord:
    clc
    rep #$20
    .a16
    tya
    adc #$0008
    tay
    sep #$20
    .a8
    dec z:$01
    bne @recordLoop
    ldx a:.loword(tmapRecords)
    jsr Mem_Free
@return:
    plb
    pla
    pla
    plp
    pld
    rts

; In: A low = layer code. Out: A = tmapRecords + 8 * BG number (bits 2-3); uses the
; hardware multiplier with interrupts off.
Tmap_GetRecord:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lsr a
    lsr a
    and #$03
    php
    sei
    xba
    lda #$08
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    plp
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(tmapRecords)
    plp
    pld
    rts

; In: X = buffer. Out: X = the tilemap record using it, 0 if none.
Tmap_FindByBuffer:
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
    lda #$0004
    sta z:$01
    stx z:$03
    ldx a:.loword(tmapRecords)
@scanLoop:
    lda a:TilemapRecord::buffer,x
    cmp z:$03
    beq @return
    clc
    txa
    adc #$0008
    tax
    dec z:$01
    bne @scanLoop
    ldx #$0000
@return:
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; In: A = layer code | size (bits 0-1: 0 = 32x32, 1/2 = 64x32 or 32x64, 3 = 64x64).
; Allocates a zeroed buffer ($800/$1000/$2000 bytes) and VRAM units, queues the BGnSC
; register and zero scroll registers. Out: X = buffer.
Tmap_Alloc:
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
    sta z:$01
    jsr Tmap_GetRecord
    sta z:$02
    sep #$20
    .a8
    lda z:$01
    and #$03
    ldx #$0800
    cmp #$00
    beq @allocBuffer
    ldx #$1000
    cmp #$01
    beq @allocBuffer
    cmp #$02
    beq @allocBuffer
    ldx #$2000
@allocBuffer:
    phx
    lda #$00
    jsr Mem_AllocFilled
    rep #$20
    .a16
    txa
    ldx z:$02
    sta a:TilemapRecord::buffer,x
    stz a:.loword(ram_7F0004),x
    stz a:.loword(ram_7F0006),x
    pla
    xba
    sep #$20
    .a8
    sta a:TilemapRecord::sizeCode,x
    lsr a
    lsr a
    lsr a
    xba
    lda z:$01
    and #$FC
    xba
    jsr Vram_AllocUnits
    ldx z:$02
    sta a:TilemapRecord::vramUnit,x
    asl a
    asl a
    sta z:$06
    lda z:$01
    and #$03
    ora z:$06
    sta z:$06
    lda z:$01
    lsr a
    lsr a
    and #$03
    sta z:$04
    clc
    adc #$07
    jsr Ppu_BeginWrite
    lda z:$06
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda z:$04
    asl a
    clc
    adc #$0D
    jsr Ppu_BeginWrite
    rep #$20
    .a16
    stz a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda z:$04
    asl a
    clc
    adc #$000E
    jsr Ppu_BeginWrite
    stz a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    ldy z:$02
    ldx a:TilemapRecord::buffer,y
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; In: X = buffer. Frees a tilemap buffer and its VRAM units.
Tmap_Free:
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
    jsr Tmap_FindByBuffer
    stx z:$01
    ldy a:TilemapRecord::buffer,x
    stz a:TilemapRecord::buffer,x
    tyx
    jsr Mem_Free
    ldx z:$01
    lda a:TilemapRecord::vramUnit,x
    stz a:TilemapRecord::vramUnit,x
    jsr Vram_FreeUnits
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Meant to return the BG's tilemap buffer, but reads the record at X, not the record
; Tmap_GetRecord returns in A. In: A = layer code. Out: X = buffer of record X.
; Unreferenced.
Tmap_GetBuffer:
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
    jsr Tmap_GetRecord
    ldy a:TilemapRecord::buffer,x
    tyx
    plb
    plp
    pld
    rts

; In: X = buffer. Queues the VRAM DMA (type 1) of a tilemap buffer to its VRAM units
; (record size byte * $100 bytes).
Tmap_Upload:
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
    stx z:$03
    jsr Tmap_FindByBuffer
    lda a:TilemapRecord::vramUnit,x
    and #$00FF
    xba
    asl a
    asl a
    sta z:$01
    lda a:TilemapRecord::sizeCode,x
    and #$00FF
    xba
    sta z:$05
    lda #$0001
    jsr Dma_AllocRequest
    lda z:$01
    sta a:DmaRequest::dest,x
    lda z:$03
    sta a:DmaRequest::source,x
    lda z:$05
    sta a:DmaRequest::byteCount,x
    sep #$20
    .a8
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

; Allocates deferPool (32 nodes of 8 bytes; nodes 1-31 go on deferFreeHead, offset 0
; means end of list) and empties the persistent (deferPersistentHead) and one-shot
; (deferOnceHead) lists, each tail pointing at its head word. Links are byte offsets into
; the node block. Nothing in this program adds to the persistent list.
Defer_Init:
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
    ldx #$0100
    jsr Mem_Alloc
    stx a:.loword(deferPool)
    txa
    clc
    adc #$0008
    sta a:.loword(deferFreeHead)
    tax
    ldy #$001E
@linkLoop:
    clc
    adc #$0008
    sta a:DeferNode::freeLink,x
    tax
    dey
    bne @linkLoop
    stz a:DeferNode::freeLink,x
    stz a:.loword(deferOnceHead)
    lda #$02FE
    sta a:.loword(deferOnceTail)
    stz a:.loword(deferPersistentHead)
    lda #$02FA
    sta a:.loword(deferPersistentTail)
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Out: X = a free node, 0 if none (dest bank preset to $7F and count to 0 = 256).
Defer_AllocNode:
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
    ldx a:.loword(deferFreeHead)
    beq @return
    php
    sei
    lda a:DeferNode::freeLink,x
    sta a:.loword(deferFreeHead)
    lda #$007F
    sta a:DeferNode::dest+2,x
    plp
@return:
    plb
    plp
    pld
    rts

; In: X = node. Returns it to the free list.
Defer_FreeNode:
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
    beq @return
    php
    sei
    lda a:.loword(deferFreeHead)
    sta a:DeferNode::freeLink,x
    stx a:.loword(deferFreeHead)
    plp
@return:
    plb
    plp
    pld
    rts

; In: X = node. Appends it to the one-shot list.
Defer_Queue:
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
    beq @return
    php
    sei
    sec
    sbc a:.loword(deferPool)
    sep #$20
    .a8
    ldy a:.loword(deferOnceTail)
    sta a:DeferNode::link,y
    stz a:DeferNode::link,x
    rep #$20
    .a16
    stx a:.loword(deferOnceTail)
    plp
@return:
    plb
    plp
    pld
    rts

; In: X = node: +1 24-bit destination, +4 count (0 = 256); counts 1-3 store the bytes
; held in the node from +5, larger counts copy from the 24-bit source at +5
; (Util_CopyFar). A, X, Y clobbered.
Defer_Apply:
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
    lda a:DeferNode::count,x
    and #$00FF
    bne @checkSize
    lda #$0100
@checkSize:
    cmp #$0004
    bcs @copyBlock
    sta z:$01
    lda a:DeferNode::dest,x
    sta z:$02
    sep #$20
    .a8
    lda a:DeferNode::dest+2,x
    sta z:$04
    ldy #$0000
@byteLoop:
    lda a:DeferNode::data,x
    sta [$02],y
    inx
    iny
    dec z:$01
    bne @byteLoop
    bra @return
@copyBlock:
    pha
    ldy a:DeferNode::data,x
    phy
    sep #$20
    lda a:DeferNode::data+2,x
    pha
    ldy a:DeferNode::dest,x
    phy
    lda a:DeferNode::dest+2,x
    pha
    jsr Util_CopyFar
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    sep #$20
    .a8
@return:
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Applies every node of the persistent list, then every node of the one-shot list,
; freeing those. Called from the interrupt.
Defer_RunAll:
    phd
    php
    rep #$30
    .a16
    .i16
    phb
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
    ldx #$02FA
@persistentLoop:
    lda a:DeferNode::link,x
    and #$00FF
    beq @onceList
    clc
    adc a:.loword(deferPool)
    tax
    phx
    jsr Defer_Apply
    plx
    bra @persistentLoop
@onceList:
    ldx #$02FE
    lda a:DeferNode::link,x
    and #$00FF
    beq @resetOnceList
@onceLoop:
    clc
    adc a:.loword(deferPool)
    tax
    phx
    jsr Defer_Apply
    plx
    lda a:DeferNode::link,x
    pha
    jsr Defer_FreeNode
    pla
    and #$00FF
    bne @onceLoop
@resetOnceList:
    stz a:.loword(deferOnceHead)
    lda #$02FE
    sta a:.loword(deferOnceTail)
    plb
    sep #$20
    .a8
    pla
    pla
    pla
    plp
    pld
    rts

; Main of task record 7E:60BE (started by AltSeq_Init): loads a BG1 layer and fades
; it in from black; does not return.
AltLayer_TaskMain:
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
    jsr AltLayer_Init
    jsr AltLayer_FadeInFromBlack
    plb
    plp
    pld
    rtl

; Exit routine of task 7E:60BE: does nothing. RTL.
AltLayer_TaskExit:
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
    plb
    plp
    pld
    rtl

; Loads the alternative scene's BG1 layer: a 4bpp tile area of 17 tiles from 7E:57C0
; ($220 bytes), colours 1-15 of a BG palette from 7E:51A0, and a 32x32 tilemap whose
; first 29 rows take their tile numbers from the bytes at 7E:60C8 (attribute =
; palette, priority).
AltLayer_Load:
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
    lda #$0042
    ldx #$0011
    jsr Tile_AllocArea
    stx z:$07
    lda #$0001
    jsr Dma_AllocRequest
    lda z:$07
    sta a:DmaRequest::dest,x
    lda #$57C0
    sta a:DmaRequest::source,x
    lda #$0220
    sta a:DmaRequest::byteCount,x
    sep #$20
    .a8
    lda #$7E
    sta a:DmaRequest::source+2,x
    jsr Dma_Submit
    lda #$00
    jsr Pal_Alloc
    phx
    lda #$7E
    xba
    lda #$1E
    ldy #$51A0
    jsr Pal_Load
    plx
    jsr Pal_Upload
    asl a
    asl a
    ora #$20
    sta z:$06
    rep #$20
    .a16
    lda #$0010
    jsr Tmap_Alloc
    stx z:$03
    txy
    ldx #$0000
    sep #$20
    .a8
    lda #$1D
    sta z:$01
@rowLoop:
    lda #$20
    sta z:$09
    lda z:$05
@tileLoop:
    lda f:$7E60C8,x
    inx
    sta a:$0000,y
    iny
    lda z:$06
    sta a:$0000,y
    iny
    dec z:$09
    bne @tileLoop
    dec z:$01
    bne @rowLoop
    ldx z:$03
    jsr Tmap_Upload
    rep #$20
    .a16
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

; Loads the layer and sets colour math: CGWSEL 0 (fixed colour), CGADSUB $81 (bit 7 =
; subtract, bit 0 = BG1), COLDATA $FF (all three channels at intensity 31): BG1 starts black.
AltLayer_Init:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr AltLayer_Load
    lda #$30
    jsr Ppu_BeginWrite
    lda #$00
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$31
    jsr Ppu_BeginWrite
    lda #$81
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$32
    jsr Ppu_BeginWrite
    lda #$FF
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    plp
    pld
    rts

; Waits 360 frames, then lowers the COLDATA intensity by one every 4 frames, for ever: with
; CGADSUB in subtract mode this fades BG1 in from black (AltSeq_Init enables TM = BG1, BG3, OBJ).
AltLayer_FadeInFromBlack:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    ldx #$0168
    jsr Task_WaitMessage
@stepLoop:
    lda #$32
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    and #$1F
    beq @queueWrite
    dec a
    ora #$E0
    sta a:PpuWriteNode::value,x
@queueWrite:
    jsr Ppu_QueueWrite
    ldx #$0004
    jsr Task_WaitMessage
    bra @stepLoop
@unreachedExit:
    plp
    pld
    rts

; Allocates timerPool: 32 zeroed TimerSlots.
Timer_InitPool:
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
    ldx #$0080
    jsr Mem_AllocFilled
    stx a:.loword(timerPool)
    plb
    plp
    pld
    rts

; Frees timerPool. Unreferenced.
Timer_FreePool:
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
    ldx a:.loword(timerPool)
    jsr Mem_Free
    plb
    plp
    pld
    rts

; Claims a free TimerSlot (state 0), with interrupts off. In: A low = owner task id.
; Out: X = slot (owner set, state 1 = stopped), 0 if all are taken; A low = entry DB.
Timer_Alloc:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    sta z:$01
    ldy #$0020
    ldx a:.loword(timerPool)
    php
    sei
@scanLoop:
    lda a:TimerSlot::state,x
    beq @claim
    clc
    rep #$20
    .a16
    txa
    adc #$0004
    tax
    sep #$20
    .a8
    dey
    bne @scanLoop
    ldx #$0000
    bra @return
@claim:
    lda z:$01
    sta a:TimerSlot::owner,x
    lda #$01
    sta a:TimerSlot::state,x
@return:
    plp
    plb
    pla
    plp
    pld
    rts

; Frees a timer (state 0). In: X = slot.
Timer_Free:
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
    stz a:TimerSlot::state,x
    plb
    plp
    pld
    rts

; Frees every timer owned by a task, with interrupts off. In: A low = task id.
; A, X, Y clobbered.
Timer_FreeOwnedBy:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    sta z:$01
    ldy #$0020
    ldx a:.loword(timerPool)
    php
    sei
@scanLoop:
    lda z:$01
    cmp a:TimerSlot::owner,x
    bne @nextSlot
    stz a:TimerSlot::state,x
@nextSlot:
    clc
    rep #$20
    .a16
    txa
    adc #$0004
    tax
    sep #$20
    .a8
    dey
    bne @scanLoop
    plp
    plb
    pla
    plp
    pld
    rts

; Starts a timer. In: X = slot, Y = frames. State 2 (counting), or 1 at once when Y = 0
; (no message is sent then). A clobbered.
Timer_Start:
    phd
    php
    rep #$30
    .a16
    .i16
    phb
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
    tya
    sta a:TimerSlot::frames,x
    sep #$20
    .a8
    xba
    sta z:$01
    lda #$02
    sta a:TimerSlot::state,x
    tya
    ora z:$01
    bne @return
    lda #$01
    sta a:TimerSlot::state,x
@return:
    plb
    pla
    plp
    pld
    rts

; Stops a timer (state 1). In: X = slot.
Timer_Stop:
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
    lda #$01
    sta a:TimerSlot::state,x
    plb
    plp
    pld
    rts

; Restarts a stopped timer with the frames it has left: state 2, or 1 if none are left.
; In: X = slot.
Timer_Resume:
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
    lda #$02
    sta a:TimerSlot::state,x
    lda a:TimerSlot::frames,x
    ora a:TimerSlot::frames+1,x
    bne @return
    lda #$01
    sta a:TimerSlot::state,x
@return:
    plb
    plp
    pld
    rts

; Same as Timer_Stop (state 1). In: X = slot. Unreferenced.
Timer_StopAlt:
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
    lda #$01
    sta a:TimerSlot::state,x
    plb
    plp
    pld
    rts

; A counting timer ran out: sends its owner a message of kind $FF carrying the slot
; address at payload+1, and sets state 1. In: X = slot. Out: X preserved (the tick loops
; rely on it).
Timer_Expire:
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    ldx z:$01
    jsr Msg_Alloc
    lda z:$01
    sta a:MsgRecord::payload+1,x
    tay
    sep #$20
    .a8
    lda #$FF
    sta a:MsgRecord::kind,x
    lda a:TimerSlot::owner,y
    jsr Msg_Send
    ldx z:$01
    lda #$01
    sta a:TimerSlot::state,x
    pla
    pla
    plp
    pld
    rts

; Interrupt tick, first part: steps the 32 timers in order while the V counter (low byte)
; is below $DE; counting timers lose a frame and expire at 0 (Timer_Expire). Leaves the
; number of slots not reached in timerTickRemaining (0 when all were done).
Timer_TickBeforeVblank:
    phd
    php
    rep #$30
    .a16
    .i16
    phb
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    ldx a:.loword(timerPool)
    lda #$20
    sta z:$01
@slotLoop:
    lda f:SLHV
    lda f:OPVCT
    xba
    lda f:OPVCT
    xba
    cmp #$DE
    bcs @saveRemaining
    lda a:TimerSlot::state,x
    cmp #$02
    rep #$20
    .a16
    bne @nextSlot
    dec a:TimerSlot::frames,x
    bne @nextSlot
    jsr Timer_Expire
@nextSlot:
    clc
    txa
    adc #$0004
    tax
    sep #$20
    .a8
    dec z:$01
    bne @slotLoop
@saveRemaining:
    lda z:$01
    sta a:.loword(timerTickRemaining)
    plb
    pla
    plp
    pld
    rts

; Interrupt tick, second part: steps the last timerTickRemaining slots that
; Timer_TickBeforeVblank did not reach (timerTickRemaining is not cleared).
Timer_TickRemaining:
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
    lda a:.loword(timerTickRemaining)
    beq @return
    sta z:$01
    sec
    sbc #$0020
    eor #$FFFF
    inc a
    asl a
    asl a
    clc
    adc a:.loword(timerPool)
    tax
@slotLoop:
    lda a:TimerSlot::state,x
    and #$00FF
    cmp #$0002
    bne @nextSlot
    dec a:TimerSlot::frames,x
    bne @nextSlot
    jsr Timer_Expire
@nextSlot:
    clc
    txa
    adc #$0004
    tax
    dec z:$01
    bne @slotLoop
@return:
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Main of the title task: sprite system (Spr_Init with A = $0F01), view, graphics
; (Title_LoadGraphics), becomes the tap-status receiver, runs Title_RunSequence, then
; clears the receiver and returns (RTL), ending the task.
Title_TaskMain:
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
    lda #$0F01
    jsr Spr_Init
    lda #$0000
    ldx #$0100
    ldy #$00E0
    jsr View_Init
    jsr Title_LoadGraphics
    jsr Title_EmptyHook
    jsr Joy_SetNotifyTask
    jsr Title_RunSequence
    jsr Joy_ClearNotifyTask
    plb
    plp
    pld
    rtl

; Writes a text page into titleTilemap and uploads it: 29 rows of 32 tile numbers from
; 7E:64A6 + X, attribute titleTextAttribute. In: X = offset of the page in that table.
Title_DrawTextPage:
    phd
    php
    rep #$30
    .a16
    .i16
    phb
    phx
    tsc
    tcd
    sep #$20
    .a8
    lda a:.loword(titleTextAttribute)
    sta z:$03
    ldy a:.loword(titleTilemap)
    lda #$1D
    sta z:$02
@rowLoop:
    lda #$20
    sta z:$01
@tileLoop:
    lda f:$7E64A6,x
    inx
    sta a:$0000,y
    iny
    lda z:$03
    sta a:$0000,y
    iny
    dec z:$01
    bne @tileLoop
    dec z:$02
    bne @rowLoop
    ldx a:.loword(titleTilemap)
    jsr Tmap_Upload
    pla
    pla
    pla
    plp
    pld
    rts

; Title graphics: a BG2 4bpp tile area of $80 tiles with 7E:4000-4FFF uploaded at its
; first tile (titleGraphicsVram), titlePalette (colours 1-14 from 7E:5120;
; titleTextAttribute = its palette, priority), a 32x32 BG2 tilemap (titleTilemap, rows 29 on
; from Title_InitTilemapAndPalettes), TM |= BG2, BGMODE = 3, and the 9-byte zeroed
; titleBandHdmaTable.
Title_LoadGraphics:
    phd
    php
    rep #$30
    .a16
    .i16
    phb
    phx
    tsc
    tcd
    sep #$20
    .a8
    lda #$46
    ldx #$0080
    jsr Tile_AllocArea
    lda #$46
    jsr Tile_AllocTile
    stx a:.loword(titleGraphicsVram)
    rep #$20
    .a16
    lda #$0001
    jsr Dma_AllocRequest
    lda #$4000
    sta a:DmaRequest::source,x
    lda a:.loword(titleGraphicsVram)
    sta a:DmaRequest::dest,x
    lda #$1000
    sta a:DmaRequest::byteCount,x
    sep #$20
    .a8
    lda #$7E
    sta a:DmaRequest::source+2,x
    jsr Dma_Submit
    lda #$00
    jsr Pal_Alloc
    stx a:.loword(titlePalette)
    lda #$7E
    ldy #$5120
    xba
    lda #$1D
    jsr Pal_Load
    ldx a:.loword(titlePalette)
    jsr Pal_Upload
    asl a
    asl a
    ora #$20
    sta a:.loword(titleTextAttribute)
    lda #$14
    jsr Tmap_Alloc
    stx a:.loword(titleTilemap)
    rep #$20
    .a16
    lda a:.loword(titleTilemap)
    clc
    adc #$0740
    tax
    jsr Title_InitTilemapAndPalettes
    sep #$20
    .a8
    lda #$2C
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    ora #$02
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$05
    jsr Ppu_BeginWrite
    lda #$03
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    ldx #$0009
    lda #$00
    jsr Mem_AllocFilled
    stx a:.loword(titleBandHdmaTable)
    pla
    pla
    pla
    plp
    pld
    rts

; Empty routine called by Title_TaskMain.
Title_EmptyHook:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    plp
    pld
    rts

; In: X = band height, Y = centre line. Builds the TM HDMA table at titleBandHdmaTable
; through deferred writes (applied at the next interrupt): BG1 and objects (TM bits $11)
; off above and below the band, on inside it, and queues the matching TM write; starts the
; HDMA channel (titleBandHdma) the first time. Out: X = top line, Y = bottom line.
Title_SetLayerBand:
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
    tya
    asl a
    tay
    stx z:$05
    sec
    sbc z:$05
    bcs @storeTop
    lda #$0000
@storeTop:
    lsr a
    sta z:$01
    tya
    clc
    adc z:$05
    cmp #$01C0
    bcc @storeBottom
    lda #$01BF
@storeBottom:
    lsr a
    sta z:$03
    sec
    sbc z:$01
    sta z:$05
    lda #$002C
    jsr Ppu_BeginWrite
    stx z:$07
    ldy a:.loword(titleBandHdmaTable)
    sep #$20
    .a8
    lda z:$01
    beq @noLinesAbove
    cmp #$80
    bcc @aboveRemainder
    phy
    lda a:PpuWriteNode::value,x
    and #$EE
    pha
    jsr Defer_AllocNode
    lda #$7F
    sta a:DeferNode::data,x
    pla
    sta a:DeferNode::data+1,x
    lda #$02
    sta a:DeferNode::count,x
    rep #$20
    .a16
    lda $01,s
    sta a:DeferNode::dest,x
    sep #$20
    .a8
    jsr Defer_Queue
    ldx z:$07
    ply
    iny
    iny
    lda z:$01
    sec
    sbc #$7F
@aboveRemainder:
    phy
    pha
    lda a:PpuWriteNode::value,x
    and #$EE
    pha
    sta a:PpuWriteNode::value,x
    jsr Defer_AllocNode
    pla
    sta a:DeferNode::data+1,x
    pla
    sta a:DeferNode::data,x
    lda #$02
    sta a:DeferNode::count,x
    rep #$20
    .a16
    lda $01,s
    sta a:DeferNode::dest,x
    sep #$20
    .a8
    jsr Defer_Queue
    ldx z:$07
    ply
    iny
    iny
    lda z:$03
    cmp #$DF
    bcc @bandLines
    lda z:$05
    beq @bandLines
    dec z:$05
    dec z:$03
    bra @bandLines
@noLinesAbove:
    lda a:PpuWriteNode::value,x
    ora #$11
    sta a:PpuWriteNode::value,x
@bandLines:
    lda z:$05
    beq @belowBand
    cmp #$80
    bcc @bandRemainder
    phy
    lda a:PpuWriteNode::value,x
    ora #$11
    pha
    jsr Defer_AllocNode
    pla
    sta a:DeferNode::data+1,x
    lda #$7F
    sta a:DeferNode::data,x
    lda #$02
    sta a:DeferNode::count,x
    rep #$20
    .a16
    lda $01,s
    sta a:DeferNode::dest,x
    sep #$20
    .a8
    jsr Defer_Queue
    ldx z:$07
    ply
    iny
    iny
    lda z:$05
    sec
    sbc #$7F
@bandRemainder:
    phy
    pha
    lda a:PpuWriteNode::value,x
    ora #$11
    pha
    jsr Defer_AllocNode
    pla
    sta a:DeferNode::data+1,x
    pla
    sta a:DeferNode::data,x
    lda #$02
    sta a:DeferNode::count,x
    rep #$20
    .a16
    lda $01,s
    sta a:DeferNode::dest,x
    sep #$20
    .a8
    jsr Defer_Queue
    ply
    iny
    iny
@belowBand:
    phy
    jsr Defer_AllocNode
    ldy z:$07
    lda #$01
    sta a:DeferNode::data,x
    lda a:PpuWriteNode::value,y
    sta a:DeferNode::data+1,x
    stz a:DeferNode::data+2,x
    lda #$03
    sta a:DeferNode::count,x
    rep #$20
    .a16
    lda $01,s
    sta a:DeferNode::dest,x
    sep #$20
    .a8
    jsr Defer_Queue
    ply
    ldx z:$07
    jsr Ppu_QueueWrite
    ldx a:.loword(titleBandHdma)
    bne @return
    rep #$20
    .a16
    lda #$0005
    jsr Dma_AllocRequest
    stx a:.loword(titleBandHdma)
    lda a:.loword(titleBandHdmaTable)
    sta a:DmaRequest::source,x
    sep #$20
    .a8
    lda #$00
    sta a:DmaRequest::dmap,x
    lda #$2C
    sta a:DmaRequest::bbad,x
    lda #$7F
    sta a:DmaRequest::source+2,x
    jsr Dma_Submit
@return:
    ldx z:$01
    ldy z:$03
    rep #$20
    .a16
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

; Picture task message (X, freed here): types 1, 2 and 4 (payload byte 0) are returned in
; A; any other type (3 = row request) is answered with a new message whose payload byte 0
; is 1 when payload byte 1 was 4, else 0, and A = 0. X clobbered.
Title_OnPictureMessage:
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
    lda a:MsgRecord::payload,x
    sta z:$01
    lda a:MsgRecord::payload+1,x
    sta z:$02
    jsr Msg_Free
    lda z:$01
    cmp #$01
    beq @return
    cmp #$02
    beq @return
    cmp #$04
    beq @return
    jsr Msg_Alloc
    lda z:$02
    cmp #$04
    bne @reply
    lda #$01
    sta a:MsgRecord::payload,x
@reply:
    lda a:.loword(titlePictureTaskId)
    jsr Msg_Send
    lda #$00
@return:
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; A flyer task ended: frees message X and clears its sender's id in titleChildTasks.
Title_OnFlyerDone:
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
    lda a:MsgRecord::kind,x
    sta z:$02
    jsr Msg_Free
    ldx #$0318
    lda #$14
    sta z:$01
    lda z:$02
@scanLoop:
    cmp a:$0000,x
    beq @clearSlot
    inx
    dec z:$01
    bne @scanLoop
    bra @return
@clearSlot:
    stz a:$0000,x
@return:
    pla
    pla
    plp
    pld
    rts

; Starts 10 flyer tasks (descriptor 7E:5F1C) and enters their ids in free slots of
; titleChildTasks.
Title_StartFlyers:
    phd
    php
    rep #$30
    .a16
    .i16
    phb
    tsc
    tcd
    sep #$20
    .a8
    lda #$0A
    sta z:$01
    ldx #$0318
@spawnLoop:
    phx
    lda #$7E
    ldx #$5F1C
    jsr Task_Spawn
    plx
    xba
@findFreeSlot:
    lda a:$0000,x
    beq @storeId
    inx
    bra @findFreeSlot
@storeId:
    xba
    sta a:$0000,x
    inx
    dec z:$01
    bne @spawnLoop
    pla
    plp
    pld
    rts

; Caption task message (X, freed here): payload type 1 is answered with titleTilemap at
; payload+1; any other type clears titleCaptionTaskId.
Title_OnCaptionMessage:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:MsgRecord::payload,x
    pha
    jsr Msg_Free
    pla
    cmp #$01
    beq @sendTilemap
    stz a:.loword(titleCaptionTaskId)
    bra @return
@sendTilemap:
    jsr Msg_Alloc
    rep #$20
    .a16
    lda a:.loword(titleTilemap)
    sta a:MsgRecord::payload+1,x
    sep #$20
    .a8
    lda a:.loword(titleCaptionTaskId)
    jsr Msg_Send
@return:
    plp
    pld
    rts

; The sound task is ready: frees message X, claims all pads, press mask $F0F0 on them,
; sets titleSoundReady.
Title_OnSoundTaskReady:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Msg_Free
    lda #$05
    jsr Joy_Claim
    lda #$05
    ldx #$F0F0
    jsr Joy_SetMask
    lda #$01
    sta a:.loword(titleSoundReady)
    plp
    pld
    rts

; Main of the exit task (descriptor 7E:6492, started on a button press): unless titleShown,
; lowers the brightness one step per frame, draws text page 0, raises it to 15 one step
; per frame and waits 30 frames; then fades out one step every 4 frames, sends its creator
; a message and ends (RTL).
Title_ExitTaskMain:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:.loword(titleShown)
    bne @fadeOutLoop
@fadeDownLoop:
    lda #$00
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    beq @drawPage
    dec a:PpuWriteNode::value,x
    beq @drawPage
    jsr Ppu_QueueWrite
    ldx #$0001
    jsr Task_WaitMessage
    bra @fadeDownLoop
@drawPage:
    ldx #$0000
    jsr Title_DrawTextPage
@fadeUpLoop:
    lda #$00
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    cmp #$0F
    beq @holdPage
    lda a:PpuWriteNode::value,x
    inc a
    sta a:PpuWriteNode::value,x
    pha
    jsr Ppu_QueueWrite
    pla
    cmp #$0F
    beq @holdPage
    ldx #$0001
    jsr Task_WaitMessage
    bra @fadeUpLoop
@holdPage:
    ldx #$001E
    jsr Task_WaitMessage
@fadeOutLoop:
    lda #$00
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    beq @notifyCreator
    dec a:PpuWriteNode::value,x
    beq @notifyCreator
    jsr Ppu_QueueWrite
    ldx #$0004
    jsr Task_WaitMessage
    bra @fadeOutLoop
@notifyCreator:
    jsr Ppu_QueueWrite
    jsr Task_GetParentId
    pha
    jsr Msg_Alloc
    pla
    jsr Msg_Send
    plp
    pld
    rtl

; A button was pressed: once only (titleExitTaskId), sound command $80 $20 when the sound
; task is ready, starts the exit task (descriptor 7E:6492), releases the pads.
Title_OnButtonPress:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:.loword(titleExitTaskId)
    bne @return
    lda a:.loword(titleSoundReady)
    beq @startExitTask
    lda #$80
    sta f:soundCommand
    lda #$20
    sta f:soundOperands
    jsl Sound_Command
@startExitTask:
    lda #$7E
    ldx #$6492
    jsr Task_Spawn
    sta a:.loword(titleExitTaskId)
    lda #$05
    jsr Joy_Release
@return:
    plp
    pld
    rts

; Waits X frames (Title_WaitForMessage), handling messages meanwhile: caption, sound and
; flyer messages by their handlers, a button press by Title_OnButtonPress (the wait goes on).
; Out: A = 1 when the frames ran out; A = 0 when the exit task reported (X = its message,
; not freed, titleExitTaskId cleared); A = picture message type 1, 2 or 4 with X = 0.
Title_WaitFrames:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    bra @waitLoop
@waitAgain:
    ldx #$0000
@waitLoop:
    jsr Title_WaitForMessage
    cpx #$0000
    beq @noMessage
    lda a:MsgRecord::kind,x
    cmp a:.loword(titleCaptionTaskId)
    beq @fromCaption
    cmp a:.loword(titleExitTaskId)
    beq @fromExitTask
    cmp a:.loword(titleSoundTaskId)
    beq @fromSoundTask
    cmp a:.loword(titlePictureTaskId)
    beq @fromPicture
    jsr Title_OnFlyerDone
    bra @waitAgain
@fromPicture:
    jsr Title_OnPictureMessage
    cmp #$00
    beq @waitAgain
    ldx #$0000
    bra @return
@fromCaption:
    jsr Title_OnCaptionMessage
    bra @waitAgain
@fromExitTask:
    stz a:.loword(titleExitTaskId)
    lda #$00
    bra @return
@fromSoundTask:
    jsr Title_OnSoundTaskReady
    bra @waitAgain
@noMessage:
    cmp #$00
    bne @return
    jsr Title_OnButtonPress
    lda a:.loword(titleExitTaskId)
    bne @waitAgain
@return:
    plp
    pld
    rts

; Fades the brightness down one step every 4 frames (Title_WaitFrames), not while the
; exit task runs. Out: A = 1 when at 0, A = 0 when the exit task's report ended it.
Title_FadeOut:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
@stepLoop:
    ldx #$0004
    jsr Title_WaitFrames
    cmp #$00
    beq @return
    lda a:.loword(titleExitTaskId)
    bne @stepLoop
    lda #$00
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    cmp #$00
    beq @faded
    dec a
    sta a:PpuWriteNode::value,x
    pha
    jsr Ppu_QueueWrite
    pla
    cmp #$00
    bne @stepLoop
@faded:
    lda #$01
@return:
    plp
    pld
    rts

; Fades the brightness up to 15 one step every 4 frames, not while the exit task runs.
; Out: A nonzero when done, 0 when the exit task's report ended it.
Title_FadeIn:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
@stepLoop:
    ldx #$0004
    jsr Title_WaitFrames
    cmp #$00
    beq @return
    lda a:.loword(titleExitTaskId)
    bne @stepLoop
    lda #$00
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    cmp #$0F
    bcs @return
    inc a
    sta a:PpuWriteNode::value,x
    pha
    jsr Ppu_QueueWrite
    pla
    cmp #$0F
    bcc @stepLoop
@return:
    plp
    pld
    rts

; Stage 1: starts the picture task, draws text page $3A0, fades in, waits for the sound
; task, sound command 01 2D 0B 0F, waits for the picture task's report and replies, waits
; 270 frames, fades out, text page 0, waits 30 frames, sound command 01 2C 0F 0F, fades in,
; sets titleShown and starts the caption task. Out: A = 0 when the exit task ended it.
Title_ShowPicture:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    ldx #$5F12
    lda #$7E
    jsr Task_Spawn
    sta a:.loword(titlePictureTaskId)
    ldx #$03A0
    jsr Title_DrawTextPage
    jsr Title_FadeIn
    cmp #$00
    bne @waitSound
@abort:
    jmp @return
@waitSound:
    lda a:.loword(titleSoundReady)
    bne @startMusic
@soundWaitLoop:
    ldx #$0001
    jsr Title_WaitFrames
    cmp #$00
    beq @abort
    lda a:.loword(titleSoundReady)
    beq @soundWaitLoop
@startMusic:
    lda #$01
    sta f:soundCommand
    lda #$2D
    sta f:soundOperands
    lda #$0B
    sta f:soundOperands+1
    lda #$0F
    sta f:soundOperands+2
    jsl Sound_Command
    ldx #$7FFF
    jsr Title_WaitFrames
    cmp #$00
    beq @return
    jsr Msg_Free
    jsr Msg_Alloc
    lda a:.loword(titlePictureTaskId)
    jsr Msg_Send
    ldx #$010E
    jsr Title_WaitFrames
    cmp #$00
    beq @return
    jsr Title_FadeOut
    cmp #$00
    beq @return
    ldx #$0000
    jsr Title_DrawTextPage
    ldx #$001E
    jsr Title_WaitFrames
    cmp #$00
    beq @return
    lda #$01
    sta f:soundCommand
    lda #$2C
    sta f:soundOperands
    lda #$0F
    sta f:soundOperands+1
    lda #$0F
    sta f:soundOperands+2
    jsl Sound_Command
    jsr Title_FadeIn
    cmp #$00
    beq @return
    lda #$01
    sta a:.loword(titleShown)
    ldx #$5EAA
    lda #$7E
    jsr Task_Spawn
    sta a:.loword(titleCaptionTaskId)
@return:
    plp
    pld
    rts

; Sets BG1VOFS to $2F, starts the crawl task (in titleCaptionTaskId), then opens the TM
; band (centre line $70) from 2 to $40 lines, 2 lines every 3 frames. Out: A = 0 when the
; exit task ended it.
Title_OpenBand:
    phd
    php
    rep #$30
    .a16
    .i16
    phb
    phx
    tsc
    tcd
    sep #$20
    .a8
    lda #$0E
    jsr Ppu_BeginWrite
    lda #$2F
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    ldx #$5EA0
    lda #$7E
    jsr Task_Spawn
    sta a:.loword(titleCaptionTaskId)
    ldx #$0000
    stx z:$02
@openLoop:
    ldx z:$02
    inx
    inx
    cpx #$0040
    beq @setBand
    bcs @return
@setBand:
    stx z:$02
    ldy #$0070
    jsr Title_SetLayerBand
    ldx #$0003
    jsr Title_WaitFrames
    cmp #$00
    bne @openLoop
@return:
    sta $03,s
    pla
    pla
    pla
    plp
    pld
    rts

; Scrolls BG1 up one line every 8 frames until BG1VOFS = -16. Out: A = 0 when the exit
; task ended it.
Title_ScrollBg1Up:
    phd
    php
    rep #$30
    .a16
    .i16
@scrollLoop:
    lda #$000E
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    dec a
    sta a:PpuWriteNode::value,x
    pha
    jsr Ppu_QueueWrite
    pla
    cmp #$FFF0
    beq @return
    ldx #$0008
    jsr Title_WaitFrames
    and #$00FF
    bne @scrollLoop
    lda #$0080
@return:
    eor #$0080
    plp
    pld
    rts

; Makes the band one line taller every 3 frames until its top is line $10. Out: A = 1
; when done, 0 when the exit task ended it.
Title_WidenBand:
    phd
    php
    rep #$30
    .a16
    .i16
    phb
    phx
    tsc
    tcd
    sep #$20
    .a8
    ldx #$0040
    stx z:$02
@widenLoop:
    ldx z:$02
    inx
    stx z:$02
    ldy #$0070
    jsr Title_SetLayerBand
    lda #$01
    cpx #$0010
    beq @return
    ldx #$0003
    jsr Title_WaitFrames
    cmp #$00
    bne @widenLoop
@return:
    sta $03,s
    pla
    pla
    pla
    plp
    pld
    rts

; Frees the band's HDMA request, hides BG1 (TM bit 0) and kills the tasks listed in
; titleChildTasks, clearing the list.
Title_StopChildren:
    phd
    php
    rep #$30
    .a16
    .i16
    phb
    tsc
    tcd
    sep #$20
    .a8
    ldx a:.loword(titleBandHdma)
    jsr Dma_FreeRequest
    stz a:.loword(titleBandHdma)
    stz a:.loword(titleBandHdma+1)
    lda #$2C
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    and #$FE
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$14
    sta z:$01
    ldx #$0318
@killLoop:
    phx
    lda a:$0000,x
    jsr Task_Kill
    plx
    stz a:$0000,x
    inx
    dec z:$01
    bne @killLoop
    pla
    plp
    pld
    rts

; Exit routine of the title task: Title_StopChildren if the band HDMA runs, kills the
; caption/crawl and picture tasks. RTL.
Title_TaskCleanup:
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
    ldx a:.loword(titleBandHdma)
    beq @killTasks
    jsr Title_StopChildren
@killTasks:
    lda a:.loword(titleCaptionTaskId)
    jsr Task_Kill
    lda a:.loword(titlePictureTaskId)
    jsr Task_Kill
    plb
    plp
    pld
    rtl

; Stage 4: fades out, waits 4 frames, tells the picture task, clears the caption and
; picture task ids, Title_StopChildren, waits 180 frames. Out: A = 0 when the exit task
; ended it.
Title_EndRound:
    phd
    php
    rep #$30
    .a16
    .i16
    phb
    tsc
    tcd
    sep #$20
    .a8
    jsr Title_FadeOut
    cmp #$00
    beq @return
    ldx #$0004
    jsr Title_WaitFrames
    cmp #$00
    beq @return
    jsr Msg_Alloc
    lda a:.loword(titlePictureTaskId)
    jsr Msg_Send
    stz a:.loword(titleCaptionTaskId)
    stz a:.loword(titlePictureTaskId)
    jsr Title_StopChildren
    ldx #$00B4
    jsr Title_WaitFrames
@return:
    sta $01,s
    pla
    plp
    pld
    rts

; On a PAL console (STAT78 bit 4): full brightness, Title_DrawRegionMessage into
; titleTilemap, upload, and halts for ever. Otherwise returns.
Title_CheckRegion:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda f:STAT78
    and #$10
    cmp #$00
    beq @return
    lda #$00
    jsr Ppu_BeginWrite
    lda #$0F
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    ldx a:.loword(titleTilemap)
    jsr Title_DrawRegionMessage
    ldx a:.loword(titleTilemap)
    jsr Tmap_Upload
@haltForever:
    bra @haltForever
@return:
    plp
    pld
    rts

; The title sequence: starts the sound task (descriptor 7E:649C), Title_CheckRegion, then
; repeats rounds (Title_ShowPicture, 1380 frames, Title_OpenBand, 240, Title_ScrollBg1Up,
; 198, Title_WidenBand, 2 waves of 3 x (Title_StartFlyers, 300 frames) + 300 frames,
; Title_EndRound) until a step returns 0 (the exit task reported). Then kills the sound task
; if ready, fades out, waits until the sound task is ready, kills it and the picture and
; caption tasks, Title_StopChildren.
Title_RunSequence:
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
    lda #$7E
    ldx #$649C
    jsr Task_Spawn
    sta a:.loword(titleSoundTaskId)
    stz a:.loword(titleSoundReady)
    jsr Title_CheckRegion
@roundLoop:
    jsr Title_ShowPicture
    cmp #$00
    beq @finish
    ldx #$0564
    jsr Title_WaitFrames
    cmp #$00
    beq @finish
    jsr Title_OpenBand
    cmp #$00
    beq @finish
    ldx #$00F0
    jsr Title_WaitFrames
    cmp #$00
    beq @finish
    jsr Title_ScrollBg1Up
    cmp #$00
    beq @finish
    ldx #$00C6
    jsr Title_WaitFrames
    cmp #$00
    beq @finish
    jsr Title_WidenBand
    cmp #$00
    beq @finish
    lda #$02
    sta z:$01
@waveLoop:
    lda #$03
    sta z:$02
@flyerLoop:
    jsr Title_StartFlyers
    ldx #$012C
    jsr Title_WaitFrames
    cmp #$00
    beq @finish
    dec z:$02
    bne @flyerLoop
    ldx #$012C
    jsr Title_WaitFrames
    cmp #$00
    beq @finish
    dec z:$01
    bne @waveLoop
    jsr Title_EndRound
    cmp #$00
    bne @roundLoop
@finish:
    lda a:.loword(titleSoundReady)
    beq @fadeOut
    lda a:.loword(titleSoundTaskId)
    jsr Task_Kill
    stz a:.loword(titleSoundTaskId)
@fadeOut:
    jsr Title_FadeOut
@waitSoundReady:
    lda a:.loword(titleSoundReady)
    bne @killTasks
    ldx #$0001
    jsr Title_WaitFrames
    bra @waitSoundReady
@killTasks:
    lda a:.loword(titleSoundTaskId)
    jsr Task_Kill
    lda a:.loword(titlePictureTaskId)
    beq @stopChildren
    jsr Task_Kill
    lda a:.loword(titleCaptionTaskId)
    jsr Task_Kill
@stopChildren:
    jsr Title_StopChildren
    pla
    pla
    plp
    pld
    rts

; In: A = 0 hide / non-zero show. Draws or removes the pause marker in the title
; tilemap and uploads it.
Title_UpdatePauseMarker:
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
    ldx a:.loword(titleTilemap)
    jsr Title_DrawPauseMarker
    ldx a:.loword(titleTilemap)
    jsr Tmap_Upload
    plb
    plp
    pld
    rts

; Main of the sound task (descriptor 7E:649C): Sound_Init with soundCommand $F0, tells its
; creator (which sets titleSoundReady), waits for titlePalette, then for ever every 6 frames
; queues the upload of its colours 8-11 to CGRAM colours 8-11 (assumes palette 0).
Title_SoundTaskMain:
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
    lda #$00F0
    sta f:soundCommand
    jsl Sound_Init
    jsr Task_GetParentId
    pha
    jsr Msg_Alloc
    pla
    jsr Msg_Send
@waitPalette:
    ldx a:.loword(titlePalette)
    bne @uploadLoop
    ldx #$0001
    jsr Task_WaitMessage
    bra @waitPalette
@uploadLoop:
    ldx a:.loword(titlePalette)
    lda #$0B08
    lda #$0002
    jsr Dma_AllocRequest
    lda a:.loword(titlePalette)
    clc
    adc #$0010
    sta a:DmaRequest::source,x
    lda #$0008
    sta a:DmaRequest::byteCount,x
    sep #$20
    .a8
    lda #$08
    sta a:DmaRequest::dest,x
    lda #$7F
    sta a:DmaRequest::source+2,x
    rep #$20
    .a16
    jsr Dma_Submit
    ldx #$0006
    jsr Task_WaitMessage
    bra @uploadLoop
@unreachedExit:
    plb
    plp
    pld
    rtl

; Exit routine of the sound task (7E:649C): does nothing. RTL.
Title_SoundTaskExit:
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
    plb
    plp
    pld
    rtl

; Allocates vramOwners: 32 zeroed owner bytes, one per 1K-word VRAM unit.
Vram_Init:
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
    ldx #$0020
    jsr Mem_AllocFilled
    stx a:.loword(vramOwners)
    plb
    plp
    pld
    rts

; Frees the owner bytes. Unreferenced.
Vram_Shutdown:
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
    ldx a:.loword(vramOwners)
    jsr Mem_Free
    plb
    plp
    pld
    rts

; In: A low = units, A high = owner (layer code; its high nibble is the alignment step in
; units: 4 for BG, 8 for OBJ). Finds that many free consecutive units at an aligned start and
; marks them with the owner. Out: A low = first unit, $FF if none.
Vram_AllocUnits:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    lda $07,s
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    sta z:$02
    xba
    sta z:$04
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$05
    stz z:$06
    lda #$20
    sta z:$01
    lda z:$05
    ldx a:.loword(vramOwners)
@alignLoop:
    lsr a
    bcs @scanLoop
    lsr z:$01
    bra @alignLoop
@scanLoop:
    lda a:$0000,x
    bne @nextCandidate
    stx z:$07
    lda z:$02
    sta z:$03
@runLoop:
    dec z:$03
    beq @runFound
    inx
    lda a:$0000,x
    beq @runLoop
    ldx z:$07
@nextCandidate:
    clc
    rep #$20
    .a16
    txa
    adc z:$05
    tax
    sep #$20
    .a8
    dec z:$01
    bne @scanLoop
    lda #$FF
    bra @return
@runFound:
    lda z:$02
    sta z:$01
    ldx z:$07
    lda z:$04
@markLoop:
    sta a:$0000,x
    inx
    dec z:$01
    bne @markLoop
    rep #$20
    .a16
    lda z:$07
    sec
    sbc a:.loword(vramOwners)
    sep #$20
    .a8
@return:
    plb
    rep #$20
    .a16
    sta $07,s
    tsc
    clc
    adc #$0006
    tcs
    pla
    plp
    pld
    rts

; In: A low = unit. Frees every unit whose owner byte equals that unit's (all VRAM of the
; same layer code). A, X clobbered.
Vram_FreeUnits:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    inc a
    tcd
    pla
    phb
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
    and #$00FF
    clc
    adc a:.loword(vramOwners)
    tax
    sep #$20
    .a8
    lda #$20
    sta z:$01
    lda a:$0000,x
    ldx a:.loword(vramOwners)
@scanLoop:
    cmp a:$0000,x
    bne @nextUnit
    stz a:$0000,x
@nextUnit:
    inx
    dec z:$01
    bne @scanLoop
    plb
    pla
    plp
    pld
    rts

; In: X = VRAM word address. Out: A = the owner byte of its 1K-word unit.
Vram_GetOwner:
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
    and #$FC00
    xba
    lsr a
    lsr a
    clc
    adc a:.loword(vramOwners)
    tax
    lda a:$0000,x
    plb
    plp
    pld
    rts
