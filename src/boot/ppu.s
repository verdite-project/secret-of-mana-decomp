; boot/ppu.s
; 7E:BF6E-7E:C34D
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Ppu_InitQueue, Ppu_LoadDefaults, Ppu_GetShadow, Ppu_BeginWrite, Ppu_QueueWrite
.export Ppu_CountQueued, Ppu_FlushQueue, Ppu_CommitShadow, Rng_Below, Rng_Seed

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
    lda #INIDISP_BRIGHTNESS_MAX
    sta a:<INIDISP,x
    lda #CGWSEL_MATH_NEVER
    sta a:<CGWSEL,x
    lda #COLDATA_RED|COLDATA_GREEN|COLDATA_BLUE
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

; Queues the 38 default register writes from the (register, value) byte pairs of
; ppuDefaultWrites (value high byte 0).
Ppu_LoadDefaults:
@writesLeft = $01                       ; of the 38 defaults
@defaultPair = $02                      ; ppuDefaultWrites + 2 per write: register, value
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
    ldx #.loword(ppuDefaultWrites)
    stx z:@defaultPair
    lda #^ppuDefaultWrites
    sta z:@defaultPair+2
    lda #$26
    sta z:@writesLeft
@defaultLoop:
    lda [@defaultPair]
    jsr Ppu_BeginWrite
    ldy #$0001
    lda [@defaultPair],y
    sta a:PpuWriteNode::value,x
    stz a:PpuWriteNode::value+1,x
    jsr Ppu_QueueWrite
    ldx z:@defaultPair
    inx
    inx
    stx z:@defaultPair
    dec z:@writesLeft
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
; offset in ppuRegWriteKind for registers written twice), A = that value; X = 0 if the pool is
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
    lda f:ppuRegWriteKind,x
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
; register, then per ppuRegWriteKind nothing, the high byte to the next register (1) or the high
; byte to the same register (write-twice registers). Lists are left as they are.
; ppuFlushList is never filled in this program.
Ppu_FlushQueue:
@registerBase = $01                     ; 00:2100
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
    sta z:@registerBase
    lda #$0000
    sta z:@registerBase+2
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
    sta [@registerBase],y
    lda f:ppuRegWriteKind,x
    beq @nextFlush
    cmp #$01
    bne @writeSecondByte
    iny
@writeSecondByte:
    xba
    sta [@registerBase],y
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
    sta [@registerBase],y
    lda f:ppuRegWriteKind,x
    beq @nextQueued
    cmp #$01
    bne @writeQueuedSecond
    iny
@writeQueuedSecond:
    xba
    sta [@registerBase],y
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
; write-twice registers keep the whole word at their ppuRegWriteKind shadow offset), frees the
; nodes of ppuQueuedList and empties it. X clobbered.
Ppu_CommitShadow:
@shadow = $01                           ; ppuShadow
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
    sta z:@shadow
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
    sta (@shadow),y
    tyx
    lda f:ppuRegWriteKind,x
    beq @nextFlush
    cmp #$01
    bne @storeTwiceWord
    iny
    xba
    sta (@shadow),y
    bra @nextFlush
@storeTwiceWord:
    lda (@shadow),y
    rep #$20
    .a16
    pha
    lda f:ppuRegWriteKind,x
    and #$00FF
    tay
    pla
    sta (@shadow),y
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
    sta (@shadow),y
    tyx
    lda f:ppuRegWriteKind,x
    beq @nextQueued
    cmp #$01
    bne @storeQueuedTwiceWord
    iny
    xba
    sta (@shadow),y
    bra @nextQueued
@storeQueuedTwiceWord:
    lda (@shadow),y
    rep #$20
    .a16
    pha
    lda f:ppuRegWriteKind,x
    and #$00FF
    tay
    pla
    sta (@shadow),y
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
; bit length of n - 1 until one is below n. Out: A = 0..n-1 (high byte 0). X, Y clobbered.
Rng_Below:
@limit = $01                            ; n; 256 when A low was 0
@drawMask = $03                         ; bit length of n - 1, as a mask
@enteredA = $03                         ; stack: A at entry, the copy the prologue pushed
@returnA = $04                          ; stack: the epilogue's PLA pulls it into A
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
    and #$00FF
    bne @storeRange
    lda #$0100
@storeRange:
    sta z:@limit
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
    sta z:@drawMask
@drawLoop:
    jsr Rng_Step
    and z:@drawMask
    cmp z:@limit
    bcs @drawLoop
@return:
    plb
    sep #$20
    .a8
    sta @returnA,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Seeds the generator. In: X = seed ($7524 when 0). Fills rngState's 15 bytes from a
; 15-bit LFSR (bit 0 xor bit 14 enters at bit 14; each byte is the low byte of the state
; shifted right once, taken when bit 0 is set),
; repeating the fill until every bit is set in some byte; rngIndex = 0.
Rng_Seed:
@bytesLeft = $01                        ; of the 15 rngState bytes
@lfsr = $03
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
    sta z:@lfsr
@fillLoop:
    ldx #.loword(rngState)
    sep #$20
    .a8
    lda #$0F
    sta z:@bytesLeft
@byteLoop:
    rep #$20
    .a16
    lda z:@lfsr
    and #$4001
    beq @shiftZero
    eor #$4001
    beq @shiftZero
    lda z:@lfsr
    ora #$8000
    lsr a
    sta z:@lfsr
    bra @checkBit
@shiftZero:
    lda z:@lfsr
    lsr a
    sta z:@lfsr
@checkBit:
    bit #$0001
    beq @byteLoop
    lsr a
    sep #$20
    .a8
    sta a:$0000,x
    inx
    dec z:@bytesLeft
    bne @byteLoop
    sep #$20
    ldx #.loword(rngState)
    lda #$0F
    sta z:@bytesLeft
    lda #$00
@orLoop:
    ora a:$0000,x
    inx
    dec z:@bytesLeft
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
