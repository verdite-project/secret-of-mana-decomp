; boot/memory.s
; 7E:AF59-7E:B312
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Mem_Alloc, Mem_AllocFilled, Mem_Free, Mem_FreeOwnedBy, Msg_InitPool, Msg_FreeHeldBy
.export Msg_Alloc, Msg_Free, Msg_Take, Msg_FreeQueue, Msg_Send, Msg_SendFront, Msg_Receive

; Allocates a run of 128-byte heap blocks in bank 7F: the first run of free heapBlockRun
; entries from heapFirstFree, marked with the blocks left (n..1) and the current task in
; heapBlockOwner; updates heapPeakBlocks and, when the run starts at heapFirstFree, moves that
; past it. In: A low = number of blocks. Out: X = address, 0 when no run fits.
Mem_AllocBlocks:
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
    sta z:$02
    stz z:$03
    jsr Task_GetCurrentId
    sta z:$07
    ldx a:.loword(heapFirstFree)
    stx z:$04
    lda #$00
    sec
    sbc a:.loword(heapFirstFree)
    sta z:$01
    lda z:$02
    sta z:$06
@scanLoop:
    lda a:.loword(heapBlockRun),x
    bne @usedBlock
    dec z:$06
    beq @runFound
    bra @nextBlock
@usedBlock:
    lda z:$02
    sta z:$06
    stx z:$04
@nextBlock:
    inx
    dec z:$01
    bne @scanLoop
    ldx #$0000
    bra @return
@runFound:
    lda #$00
    sec
    sbc z:$01
    cmp a:.loword(heapPeakBlocks)
    beq @checkFirstFree
    bcc @checkFirstFree
    sta a:.loword(heapPeakBlocks)
@checkFirstFree:
    rep #$20
    .a16
    lda z:$04
    cmp a:.loword(heapFirstFree)
    bne @markRun
    clc
    adc z:$02
    tay
    sep #$20
    .a8
@findNextFree:
    lda a:.loword(heapBlockRun),y
    beq @storeFirstFree
    iny
    dec z:$01
    bne @findNextFree
    ldy #$0000
@storeFirstFree:
    sty a:.loword(heapFirstFree)
    rep #$20
    .a16
    lda z:$04
    dec a
@markRun:
    inc a
    tax
    sta z:$04
    sep #$20
    .a8
    lda z:$02
    sta z:$01
@markLoop:
    lda z:$01
    sta a:.loword(heapBlockRun),x
    lda z:$07
    sta a:.loword(heapBlockOwner),x
    inx
    dec z:$01
    bne @markLoop
    rep #$20
    .a16
    lda z:$04
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$0000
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

; Frees the heap run that starts at address X (ignored when X is 0, not 128-byte aligned or not
; the start of a run): clears its n heapBlockRun / heapBlockOwner entries, walks back over
; preceding entries whose count exceeds n, lowering them by n, and lowers heapFirstFree.
Mem_FreeBlocks:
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
    stx z:$02
    txa
    beq @return
    sec
    sbc #$0000
    and #$007F
    bne @return
    lda z:$02
    sec
    sbc #$0000
    lsr a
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
    lda a:.loword(heapBlockRun),x
    sta z:$04
    beq @notAllocated
    lda a:.loword(heapBlockRun),x
    sta z:$06
    phx
@clearLoop:
    stz a:.loword(heapBlockRun),x
    stz a:.loword(heapBlockOwner),x
    inx
    dec z:$06
    bne @clearLoop
    plx
    lda z:$04
@shortenLoop:
    dex
    lda a:.loword(heapBlockRun),x
    sec
    sbc z:$04
    beq @updateFirstFree
    bcc @updateFirstFree
    sta a:.loword(heapBlockRun),x
    bra @shortenLoop
@updateFirstFree:
    lda z:$01
    cmp a:.loword(heapFirstFree)
    bcs @notAllocated
    sta a:.loword(heapFirstFree)
@notAllocated:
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

; Allocates X bytes on the bank-7F heap, rounded up to 128-byte blocks (Mem_AllocBlocks).
; Out: X = address, 0 when no run fits.
Mem_Alloc:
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
    adc #$007F
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    jsr Mem_AllocBlocks
    plb
    plp
    pld
    rts

; Mem_Alloc then fill. In: A (low byte) = fill value, X = size. Out: X = address
; (Mem_Alloc's result, not checked before the fill). DB = $7F inside.
Mem_AllocFilled:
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
    lda #$7F
    pha
    plb
    pla
    sta z:$01
    stx z:$04
    jsr Mem_Alloc
    stx z:$02
    lda z:$01
    ldy z:$04
    jsr Util_Fill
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

; Frees the heap block at X (Mem_FreeBlocks; 0 is ignored).
Mem_Free:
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
    jsr Mem_FreeBlocks
    plb
    plp
    pld
    rts

; Frees every heap block whose heapBlockOwner is A (low byte) and lowers heapFirstFree to
; the lowest block freed. Out: X = 0 (not preserved).
Mem_FreeOwnedBy:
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
    xba
    lda #$00
    sta z:$01
    xba
    ldx #$0100
    txy
@scanLoop:
    dex
    cmp a:.loword(heapBlockOwner),x
    bne @nextBlock
    stz a:.loword(heapBlockRun),x
    stz a:.loword(heapBlockOwner),x
    txy
@nextBlock:
    dec z:$01
    bne @scanLoop
    cpy #$0100
    beq @return
    tya
    cmp a:.loword(heapFirstFree)
    bcs @return
    sta a:.loword(heapFirstFree)
@return:
    plb
    pla
    pla
    plp
    pld
    rts

; Allocates the zeroed message pool (256 records of 8 bytes, msgPool) and links all of them
; into msgFreeHead.
Msg_InitPool:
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
    ldx #$0800
    jsr Mem_AllocFilled
    stx a:.loword(msgPool)
    stx a:.loword(msgFreeHead)
    ldy #$00FF
    rep #$20
    .a16
@linkLoop:
    txa
    clc
    adc #$0008
    sta a:MsgRecord::link,x
    tax
    dey
    bne @linkLoop
    stz a:MsgRecord::link,x
    plb
    plp
    pld
    rts

; Frees the message pool. Unreferenced.
Msg_FreePool:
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
    ldx a:.loword(msgPool)
    jsr Mem_Free
    plb
    plp
    pld
    rts

; Frees every message held by a task (MsgRecord::link = its id, set by Msg_Take).
; In: A low = task id.
Msg_FreeHeldBy:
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
    rep #$20
    .a16
    and #$00FF
    sta z:$01
    ldy #$0100
    ldx a:.loword(msgPool)
@scanLoop:
    lda a:MsgRecord::link,x
    cmp z:$01
    bne @nextRecord
    jsr Msg_Free
@nextRecord:
    clc
    txa
    adc #$0008
    tax
    dey
    bne @scanLoop
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Takes a record from msgFreeHead (no check for an empty pool), with interrupts off: link 0,
; kind = the current task's id (the sender), first payload word 0. Out: X = message.
Msg_Alloc:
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
    php
    sei
    ldx a:.loword(msgFreeHead)
    lda a:MsgRecord::link,x
    sta a:.loword(msgFreeHead)
    stz a:MsgRecord::link,x
    stx z:$01
    jsr Task_GetCurrentId
    ldx z:$01
    sta a:MsgRecord::kind,x
    stz a:MsgRecord::payload,x
    plp
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Gives message X back to msgFreeHead (kind cleared); X = 0 or $FFFF is ignored.
Msg_Free:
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
    cpx #$0000
    beq @return
    cpx #$FFFF
    beq @return
    php
    sei
    lda a:.loword(msgFreeHead)
    sta a:MsgRecord::link,x
    sep #$20
    .a8
    stz a:MsgRecord::kind,x
    rep #$20
    .a16
    stx a:.loword(msgFreeHead)
    plp
@return:
    plb
    plp
    pld
    rts

; Takes the first message of a queue: marks it held by the current task (link = task id).
; In: X = queue head. Out: X = message, A = rest of the queue; X = A = 0 when the queue is
; 0 or $FFFF (empty marker).
Msg_Take:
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
    cpx #$FFFF
    beq @queueEmpty
    lda a:MsgRecord::link,x
    pha
    phx
    jsr Task_GetCurrentId
    and #$00FF
    plx
    sta a:MsgRecord::link,x
    pla
    bra @return
@queueEmpty:
    ldx #$0000
    txa
@return:
    plb
    plp
    pld
    rts

; Frees every message of a queue (Msg_Take / Msg_Free), interrupts off. In: X = queue head.
Msg_FreeQueue:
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
    php
    sei
@freeLoop:
    jsr Msg_Take
    pha
    jsr Msg_Free
    plx
    bne @freeLoop
    plp
    plb
    plp
    pld
    rts

; Appends message X to a task's queue; when the queue was empty (0 or $FFFF) it becomes the
; head and the task is woken (Task_MakeReady). Interrupts off meanwhile. In: A low = task id,
; X = message. Out: A = $FFFF when delivered, 0 when there is no such task (message not freed).
Msg_Send:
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
    rep #$20
    .a16
    php
    sei
    stz a:MsgRecord::link,x
    stx z:$01
    jsr Task_FindById
    txa
    beq @return
    ldy a:TaskBlock::messageQueue,x
    beq @firstInQueue
    cpy #$FFFF
    bne @findTail
@firstInQueue:
    lda z:$01
    sta a:TaskBlock::messageQueue,x
    jsr Task_MakeReady
    lda #$FFFF
    bra @return
@findTail:
    ldx a:MsgRecord::link,y
    beq @append
    txy
    bra @findTail
@append:
    lda z:$01
    sta a:MsgRecord::link,y
    lda #$FFFF
@return:
    plp
    plb
    sep #$20
    .a8
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; As Msg_Send but puts the message at the front of the queue (Irq_Handler, to give a
; preempted task its message back). In: A low = task id, X = message. Out: A = $FFFF / 0.
Msg_SendFront:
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
    rep #$20
    .a16
    php
    sei
    stz a:MsgRecord::link,x
    stx z:$01
    jsr Task_FindById
    txa
    beq @return
    ldy a:TaskBlock::messageQueue,x
    beq @firstInQueue
    cpy #$FFFF
    bne @prepend
@firstInQueue:
    lda z:$01
    sta a:TaskBlock::messageQueue,x
    jsr Task_MakeReady
    lda #$FFFF
    bra @return
@prepend:
    lda z:$01
    sta a:TaskBlock::messageQueue,x
    tax
    tya
    sta a:MsgRecord::link,x
    lda #$FFFF
@return:
    plp
    plb
    sep #$20
    .a8
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Waits (Task_Yield, state 4) until a message arrives. Out: X = message (never 0).
Msg_Receive:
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
@waitLoop:
    jsr Task_Yield
    txa
    beq @waitLoop
    plb
    plp
    pld
    rts
