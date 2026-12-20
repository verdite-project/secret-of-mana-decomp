; boot/boot_7eaf59.s
; 7E:AF59-7E:BF6E
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Mem_Alloc, Mem_AllocFilled, Mem_Free, Mem_FreeOwnedBy, Msg_InitPool, Msg_FreeHeldBy
.export Msg_Alloc, Msg_Free, Msg_Take, Msg_FreeQueue, Msg_Send, Msg_SendFront, Msg_Receive, Spr_Init
.export Spr_Alloc, Spr_Free, Spr_Update, Spr_QueueOamUpload, Pal_Init, Pal_Alloc, Pal_Upload
.export Pal_Load, Pic_InitOutput, Pic_StartRowTiles, Pic_FreeOutput, Pic_UploadBlockTiles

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

; Main of task record 7E:6014 (started by AltSeq_TwinkleStars): creates a sprite,
; runs it to the end and frees it. RTL.
ShootStar_TaskMain:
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
    jsr ShootStar_Create
    stx z:$01
    jsr ShootStar_Run
    ldx z:$01
    jsr ShootStar_Free
    plb
    pla
    pla
    plp
    pld
    rtl

; Exit routine of task 7E:6014: does nothing. RTL.
ShootStar_TaskExit:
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

; Allocates the 6-byte star record (+0 sprite object, +2 phase, +4 hold counter) and a
; sprite object of type $0B: palette byte 8 (Spr_WriteOam uses bits 0-2, so palette 0),
; tile $20, y $38-$67, x $80-$EF, hold 1-16. Out: X = record.
ShootStar_Create:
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
    ldx #$0006
    lda #$00
    jsr Mem_AllocFilled
    stx z:$01
    lda #$0B
    jsr Spr_Alloc
    stx z:$03
    lda #$08
    sta a:SprObject::palette,x
    stz a:SprObject::flags,x
    lda #$30
    jsr Rng_Below
    rep #$20
    .a16
    clc
    adc #$0038
    ldx z:$03
    sta a:SprObject::yPos,x
    lda #$0070
    jsr Rng_Below
    clc
    adc #$0080
    ldx z:$03
    sta a:SprObject::xPos,x
    lda #$0020
    sta a:SprObject::tile,x
    txa
    ldx z:$01
    sta a:ShootStar::sprite,x
    lda #$0010
    jsr Rng_Below
    ldx z:$01
    inc a
    sta a:ShootStar::holdCount,x
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; In: X = star record. Once a frame: Spr_Update, ShootStar_Step, until phase $0F.
ShootStar_Run:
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
@frameLoop:
    ldy a:ShootStar::sprite,x
    tyx
    jsr Spr_Update
    ldx #$0001
    jsr Task_WaitMessage
    ldx z:$01
    jsr ShootStar_Step
    ldx z:$01
    lda a:ShootStar::phase,x
    cmp #$0F
    bcc @frameLoop
    pla
    pla
    plp
    pld
    rts

; One step of the star: phases 0-6 move it down-left by one pixel and advance its tile;
; phase 7 keeps moving until the hold counter runs out; phases 8-$0E step the tile back.
ShootStar_Step:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:ShootStar::phase,x
    cmp #$07
    bcc @moveAndGrow
    beq @hold
    inc a:ShootStar::phase,x
    txy
    ldx a:ShootStar::sprite,y
    dec a:SprObject::tile,x
    bra @return
@moveAndGrow:
    inc a:ShootStar::phase,x
    txy
    ldx a:ShootStar::sprite,y
    inc a:SprObject::yPos,x
    dec a:SprObject::xPos,x
    inc a:SprObject::tile,x
    bra @return
@hold:
    txy
    ldx a:ShootStar::sprite,y
    inc a:SprObject::yPos,x
    dec a:SprObject::xPos,x
    tyx
    dec a:ShootStar::holdCount,x
    bne @return
    inc a:ShootStar::phase,x
@return:
    plp
    pld
    rts

; Frees the star's sprite object and record.
ShootStar_Free:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phx
    ldy a:ShootStar::sprite,x
    tyx
    jsr Spr_Free
    plx
    jsr Mem_Free
    plp
    pld
    rts

; Sets up the sprite system: sprKeepHighTable = A bit 1, sprSingleObjects = A bit 0; zeroed
; pools of 128 objects (sprObjects, 16 bytes each, hidden at y $FFF0, OAM slot = index, kind =
; A high >> 2, each written to OAM), the OAM buffer (sprOamBuffer, $220) and 32 groups of four
; consecutive objects (sprGroups; order i*4, index i*8, kind = A high). In: A (16-bit).
Spr_Init:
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
    pha
    and #$02
    sta a:.loword(sprKeepHighTable)
    pla
    and #$01
    sta a:.loword(sprSingleObjects)
    xba
    sta z:$03
    stz a:.loword(sprOrderDirty)
    lda #$00
    ldx #$0800
    jsr Mem_AllocFilled
    stx a:.loword(sprObjects)
    ldx #$0220
    lda #$00
    jsr Mem_AllocFilled
    stx a:.loword(sprOamBuffer)
    lda #$00
    ldx #$0200
    jsr Mem_AllocFilled
    stx a:.loword(sprGroups)
    ldx a:.loword(sprObjects)
    lda #$80
    sta z:$01
@objectLoop:
    phx
    rep #$20
    .a16
    lda #$FFF0
    sta a:SprObject::yPos,x
    stz a:SprObject::xPos,x
    sep #$20
    .a8
    lda #$80
    sec
    sbc z:$01
    sta a:SprObject::oamSlot,x
    lda z:$03
    lsr a
    lsr a
    sta a:SprObject::kind,x
    stz a:SprObject::inUse,x
    jsr Spr_WriteOam
    plx
    clc
    rep #$20
    .a16
    txa
    adc #$0010
    tax
    sep #$20
    .a8
    dec z:$01
    bne @objectLoop
    ldx a:.loword(sprGroups)
    ldy a:.loword(sprObjects)
    rep #$20
    .a16
    lda #$0020
    sta z:$01
@groupLoop:
    tya
    sta a:SprGroup::objects,x
    tay
    txa
    sta a:SprObject::group,y
    clc
    tya
    adc #$0010
    tay
    sta a:SprGroup::objects+2,x
    txa
    sta a:SprObject::group,y
    clc
    tya
    adc #$0010
    tay
    sta a:SprGroup::objects+4,x
    txa
    sta a:SprObject::group,y
    clc
    tya
    adc #$0010
    tay
    sta a:SprGroup::objects+6,x
    txa
    sta a:SprObject::group,y
    clc
    tya
    adc #$0010
    tay
    sep #$20
    .a8
    lda #$20
    sec
    sbc z:$01
    asl a
    asl a
    sta a:SprGroup::order,x
    asl a
    sta a:SprGroup::index,x
    lda z:$03
    sta a:SprGroup::kind,x
    rep #$20
    .a16
    clc
    txa
    adc #$0010
    tax
    dec z:$01
    bne @groupLoop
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

; Frees the three sprite pools (objects, groups, OAM buffer). Unreferenced.
Spr_Shutdown:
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
    ldx a:.loword(sprObjects)
    jsr Mem_Free
    ldx a:.loword(sprGroups)
    jsr Mem_Free
    ldx a:.loword(sprOamBuffer)
    jsr Mem_Free
    plb
    plp
    pld
    rts

; In: X = sprite object. Writes it to its OAM buffer entry (SprObject::oamSlot): y, x, tile
; and attributes (flags bits 6-7 flip, palette bits 0-2, tilePage bit 0, kind bits 0-1
; priority); hidden (y $F0) if not in use or off screen. Unless sprKeepHighTable is set, also
; updates the entry's two bits in the high table (flags bit 1 size, x bit 8).
Spr_WriteOam:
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
    txy
    lda a:SprObject::oamSlot,x
    sta z:$01
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    clc
    adc a:.loword(sprOamBuffer)
    tax
    lda a:SprObject::inUse,y
    and #$00FF
    beq @hide
    lda a:SprObject::yPos,y
    clc
    adc #$0010
    cmp #$00F0
    bcs @hide
    lda a:SprObject::xPos,y
    clc
    adc #$0010
    cmp #$0110
    bcc @visible
@hide:
    sep #$20
    .a8
    lda #$F0
    sta a:OamEntry::posY,x
    jmp @return
@visible:
    sep #$20
    lda a:SprObject::kind,y
    and #$03
    asl a
    asl a
    asl a
    pha
    lda a:SprObject::palette,y
    and #$07
    ora $01,s
    asl a
    sta $01,s
    lda a:SprObject::tilePage,y
    and #$01
    ora $01,s
    sta $01,s
    lda a:SprObject::flags,y
    and #$C0
    ora $01,s
    sta a:OamEntry::attr,x
    lda a:SprObject::tile,y
    sta a:OamEntry::tile,x
    lda a:SprObject::yPos,y
    sta a:OamEntry::posY,x
    lda a:SprObject::xPos,y
    sta a:OamEntry::posX,x
    lda a:.loword(sprKeepHighTable)
    bne @dropAttr
    lda a:SprObject::flags,y
    and #$02
    sta $01,s
    lda a:SprObject::xPos+1,y
    and #$01
    ora $01,s
    sta $01,s
    lda z:$01
    and #$03
    inc a
    sta z:$02
    lda #$03
    sta z:$03
    pla
@shiftLoop:
    dec z:$02
    beq @writeHighTable
    asl a
    asl a
    asl z:$03
    asl z:$03
    bra @shiftLoop
@writeHighTable:
    pha
    lda z:$03
    eor #$FF
    sta z:$03
    lda z:$01
    lsr a
    lsr a
    rep #$20
    .a16
    and #$001F
    clc
    adc a:.loword(sprOamBuffer)
    tax
    sep #$20
    .a8
    lda a:$0200,x
    and z:$03
    ora $01,s
    sta a:$0200,x
@dropAttr:
    pla
@return:
    pla
    pla
    pla
    plp
    pld
    rts

; In: A = type. Returns a free sprite object, preferring one last used with that type;
; X = 0 if none of the 128 is free.
Spr_FindFreeObject:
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
    ldx a:.loword(sprObjects)
    beq @return
    sta z:$01
    clc
    rep #$20
    .a16
    txa
    adc #$0800
    tax
    sep #$20
    .a8
    ldy #$0080
@sameKindLoop:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:SprObject::inUse,x
    bne @nextSameKind
    lda a:SprObject::kind,x
    cmp z:$01
    beq @return
@nextSameKind:
    dey
    bne @sameKindLoop
    clc
    rep #$20
    .a16
    txa
    adc #$0800
    tax
    sep #$20
    .a8
    ldy #$0080
@anyFreeLoop:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:SprObject::inUse,x
    beq @return
    dey
    bne @anyFreeLoop
    ldx #$0000
@return:
    pla
    plp
    pld
    rts

; As Spr_FindFreeObject for the 32 groups of four objects.
Spr_FindFreeGroup:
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
    ldx a:.loword(sprGroups)
    beq @return
    sta z:$01
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    ldy #$0020
@sameKindLoop:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:SprGroup::inUse,x
    bne @nextSameKind
    lda a:SprGroup::kind,x
    cmp z:$01
    beq @return
@nextSameKind:
    dey
    bne @sameKindLoop
    clc
    rep #$20
    .a16
    txa
    adc #$0200
    tax
    sep #$20
    .a8
    ldy #$0020
@anyFreeLoop:
    sec
    rep #$20
    .a16
    txa
    sbc #$0010
    tax
    sep #$20
    .a8
    lda a:SprGroup::inUse,x
    beq @return
    dey
    bne @anyFreeLoop
    ldx #$0000
@return:
    pla
    plp
    pld
    rts

; In: A low = type. Allocates a sprite object (when sprSingleObjects) or a group of four
; objects and marks it (and its objects) in use with that type. Out: X = object or group, 0 if none.
Spr_Alloc:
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
    sta z:$02
    lda a:.loword(sprSingleObjects)
    beq @allocGroup
    lda z:$02
    jsr Spr_FindFreeObject
    cpx #$0000
    beq @return
    lda #$01
    sta a:SprObject::inUse,x
    lda z:$02
    sta a:SprObject::kind,x
    bra @return
@allocGroup:
    lda z:$02
    jsr Spr_FindFreeGroup
    cpx #$0000
    beq @return
    lda #$01
    sta a:SprGroup::inUse,x
    lda z:$02
    sta a:SprGroup::kind,x
    lda #$04
    sta z:$01
@objectLoop:
    ldy a:SprGroup::objects,x
    lda #$01
    sta a:SprObject::inUse,y
    lda z:$02
    sta a:SprObject::kind,y
    inx
    inx
    dec z:$01
    bne @objectLoop
    plx
@return:
    plb
    pla
    pla
    plp
    pld
    rts

; Hides a sprite object (y -16, x 0, OAM y $F0) without freeing it. Unreferenced.
Spr_Hide:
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
    lda #$FFF0
    sta a:SprObject::yPos,x
    stz a:SprObject::xPos,x
    lda a:SprObject::oamSlot,x
    and #$00FF
    asl a
    asl a
    clc
    adc a:.loword(sprOamBuffer)
    tax
    sep #$20
    .a8
    lda #$F0
    sta a:OamEntry::posY,x
    plb
    plp
    pld
    rts

; Hides a sprite object (y $FFF0, x 0, OAM y $F0) and marks it free; the 16-bit store to
; inUse also clears SprObject::order.
Spr_ReleaseObject:
    phd
    php
    rep #$30
    .a16
    .i16
    lda #$FFF0
    sta a:SprObject::yPos,x
    stz a:SprObject::xPos,x
    stz a:SprObject::inUse,x
    lda a:SprObject::oamSlot,x
    and #$00FF
    asl a
    asl a
    clc
    adc a:.loword(sprOamBuffer)
    tax
    sep #$20
    .a8
    lda #$F0
    sta a:OamEntry::posY,x
    plp
    pld
    rts

; Frees a sprite object or, in group mode, a group and its four objects.
Spr_Free:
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
    lda a:.loword(sprSingleObjects)
    beq @freeGroup
    jsr Spr_ReleaseObject
    bra @return
@freeGroup:
    stz a:SprGroup::inUse,x
    txy
    lda #$04
    sta z:$01
@objectLoop:
    phy
    ldx a:SprGroup::objects,y
    jsr Spr_ReleaseObject
    ply
    iny
    iny
    dec z:$01
    bne @objectLoop
@return:
    plb
    pla
    plp
    pld
    rts

; In: X = sprite object. Writes it to the OAM buffer (Spr_WriteOam) with DB = $7F.
Spr_Update:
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
    jsr Spr_WriteOam
    plb
    plp
    pld
    rts

; In: A = value, X = group. When A differs from SprGroup::kind: stores A there, A / 4 in
; SprObject::kind (bits 0-1 = OAM priority) of the group's four objects, and sets
; sprOrderDirty. The order fields are not written here. Unreferenced.
Spr_SetGroupKind:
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
    cmp a:SprGroup::kind,x
    beq @return
    sta a:SprGroup::kind,x
    xba
    lda #$04
    sta z:$01
    xba
    lsr a
    lsr a
@objectLoop:
    ldy a:SprGroup::objects,x
    sta a:SprObject::kind,y
    inx
    inx
    dec z:$01
    bne @objectLoop
    lda #$01
    sta a:.loword(sprOrderDirty)
@return:
    plb
    pla
    plp
    pld
    rts

; Queues the OAM upload: a type-4 request (group $FF: no waiting) of the $220-byte
; sprOamBuffer to OAM address 0. Nothing when the buffer or a request is missing.
Spr_QueueOamUpload:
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
    ldx a:.loword(sprOamBuffer)
    beq @return
    lda #$FF
    xba
    lda #$04
    jsr Dma_AllocRequest
    cpx #$0000
    beq @return
    lda #$7F
    sta a:DmaRequest::source+2,x
    rep #$20
    .a16
    lda a:.loword(sprOamBuffer)
    sta a:DmaRequest::source,x
    lda #$0220
    sta a:DmaRequest::byteCount,x
    stz a:DmaRequest::dest,x
    sep #$20
    .a8
    jsr Dma_Submit
@return:
    plb
    plp
    pld
    rts

; Meant to rewrite the OAM buffer in group order (a copy, then each group's four entries
; and high-table byte moved to SprGroup::order), but the copy loop counts down the group
; counter z:$01 instead of z:$03, so it does not work as written. Reached only from the
; unreferenced Spr_ApplyOrder.
Spr_RebuildOam:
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
    ldx #$0220
    jsr Mem_Alloc
    cpx #$0000
    beq @return
    stx z:$05
    txy
    ldx a:.loword(sprOamBuffer)
    rep #$20
    .a16
    lda #$0220
    jsr Util_Copy
    ldx a:.loword(sprGroups)
    lda #$0020
    sta z:$01
@groupLoop:
    phx
    ldy a:SprGroup::objects,x
    lda a:SprObject::oamSlot,y
    and #$007F
    pha
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$05
    tay
    lda a:SprGroup::order,x
    pha
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:.loword(sprOamBuffer)
    tax
    lda #$0008
    sta z:$03
@copyLoop:
    lda a:$0000,y
    sta a:$0000,x
    inx
    inx
    iny
    iny
    dec z:$01
    bne @copyLoop
    pla
    clc
    adc a:.loword(sprOamBuffer)
    tay
    pla
    clc
    adc z:$05
    tax
    sep #$20
    .a8
    lda a:$0200,y
    sta a:$0200,x
    rep #$20
    .a16
    plx
    clc
    txa
    adc #$0010
    tax
    dec z:$01
    bne @groupLoop
    ldx z:$05
    jsr Mem_Free
@return:
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

; When sprOrderDirty: indexes a temporary table by (16-bit oamSlot) / 4 of the first 32
; objects, hands out SprObject::order values $7C, $78 ... 0 in table order, then calls
; Spr_RebuildOam. Unreferenced; the indexing looks unfinished.
Spr_ApplyOrder:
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
    lda a:.loword(sprOrderDirty)
    beq @return
    stz a:.loword(sprOrderDirty)
    ldx #$0100
    lda #$00
    jsr Mem_AllocFilled
    cpx #$0000
    beq @return
    stx z:$03
    rep #$20
    .a16
    lda #$0020
    sta z:$01
    ldx a:.loword(sprObjects)
@slotLoop:
    lda a:SprObject::oamSlot,x
    lsr a
    lsr a
    clc
    adc z:$03
    tay
    txa
    sta a:$0000,y
    clc
    adc #$0010
    tax
    dec z:$01
    bne @slotLoop
    sep #$20
    .a8
    ldx z:$03
    dex
    dex
    lda #$80
    sta z:$01
@orderLoop:
    inx
    inx
    ldy a:$0000,x
    beq @orderLoop
    lda z:$01
    sec
    sbc #$04
    sta a:SprObject::order,y
    sta z:$01
    bne @orderLoop
    ldx z:$03
    jsr Mem_Free
    jsr Spr_RebuildOam
@return:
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

; Main of task record 7E:601E (started by AltSeq_Init): builds the scene and animates
; it for ever (AltScene_Run does not return).
AltScene_TaskMain:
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
    jsr AltScene_Create
    stx z:$01
    ldx z:$01
    jsr AltScene_Run
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rtl

; Exit routine of task 7E:601E: does nothing. RTL.
AltScene_TaskExit:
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

; Loads the background (AltScene_LoadBackground), allocates the 24-byte scene record
; (+0 nine sprite objects, +$12 frame, +$14 frames to wait, +$16 palette) and creates
; its 9 sprite objects with the palette from 7E:5180 at the positions of the table at
; 7E:6028 (y + $86, x + $60). Out: X = record.
AltScene_Create:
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
    jsr AltScene_LoadBackground
    ldx #$0018
    lda #$00
    jsr Mem_AllocFilled
    stx z:$03
    lda #$08
    jsr Pal_Alloc
    phx
    lda #$7E
    xba
    lda #$1E
    ldy #$5180
    jsr Pal_Load
    plx
    jsr Pal_Upload
    ldx z:$03
    sta a:AltScene::palette,x
    sta z:$05
    lda #$09
    sta z:$01
    stz z:$07
    stz z:$08
@spriteLoop:
    stx z:$09
    jsr Spr_Alloc
    lda z:$05
    sta a:SprObject::palette,x
    stz a:SprObject::yPos+1,x
    txy
    ldx z:$07
    lda f:$7E6028,x
    inx
    clc
    adc #$86
    sta a:SprObject::yPos,y
    lda f:$7E6028,x
    rep #$20
    .a16
    and #$00FF
    inx
    clc
    adc #$0060
    sta a:SprObject::xPos,y
    stx z:$07
    ldx z:$09
    tya
    sta a:AltScene::sprites,x
    inx
    inx
    sep #$20
    .a8
    dec z:$01
    bne @spriteLoop
    ldx z:$03
    rep #$20
    .a16
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

; In: X = scene record. Endless: AltScene_Animate, then wait +$14 frames.
AltScene_Run:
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
@frameLoop:
    ldx z:$01
    jsr AltScene_Animate
    ldx z:$01
    ldy a:AltScene::waitFrames,x
    tyx
    jsr Task_WaitMessage
    bra @frameLoop
@unreachedExit:
    pla
    pla
    plp
    pld
    rts

; Steps the scene's frame 0-3; after the last it goes back to 0 and picks a wait of 8
; (one time in 4) or 16 frames. Object n gets tile (table at 7E:603A)[frame] + n.
AltScene_Animate:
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
    stx z:$03
    lda a:AltScene::frame,x
    inc a
    cmp #$0004
    bcc @storeFrame
    lda #$0004
    jsr Rng_Below
    tax
    beq @storeWait
    lda #$0008
@storeWait:
    clc
    adc #$0008
    ldx z:$03
    sta a:AltScene::waitFrames,x
    lda #$0000
@storeFrame:
    sta a:AltScene::frame,x
    tax
    lda #$0009
    sta z:$01
    lda f:$7E603A,x
    and #$00FF
    ldx z:$03
@spriteLoop:
    ldy a:AltScene::sprites,x
    sta a:SprObject::tile,y
    phx
    pha
    tyx
    jsr Spr_Update
    pla
    plx
    inc a
    inx
    inx
    dec z:$01
    bne @spriteLoop
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Background of the alternative scene: a BG3 2bpp tile area of $200 tiles filled from
; 7E:2000-3FFF, colours 1-3 of a BG palette from 7E:5150, and a 64x32 BG3 tilemap whose
; first 14 rows count up 16 tiles per row (left half; the right half the same tiles + $100),
; the rest $210F; uploads it and queues BG3VOFS = $FFC8, BG3HOFS = 0.
AltScene_LoadBackground:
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
    lda #$0049
    ldx #$0200
    jsr Tile_AllocArea
    stx z:$07
    lda #$0001
    jsr Dma_AllocRequest
    lda z:$07
    sta a:DmaRequest::dest,x
    lda #$2000
    sta a:DmaRequest::source,x
    lda #$1000
    sta a:DmaRequest::byteCount,x
    sep #$20
    .a8
    lda #$7E
    sta a:DmaRequest::source+2,x
    rep #$20
    .a16
    jsr Dma_Submit
    lda #$0001
    jsr Dma_AllocRequest
    lda z:$07
    clc
    adc #$0800
    sta a:DmaRequest::dest,x
    lda #$3000
    sta a:DmaRequest::source,x
    lda #$1000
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
    lda #$12
    ldy #$5150
    jsr Pal_Load
    plx
    jsr Pal_Upload
    asl a
    asl a
    ora #$20
    xba
    lda #$00
    rep #$20
    .a16
    sta z:$05
    lda #$0019
    jsr Tmap_Alloc
    stx z:$03
    lda #$000E
    sta z:$01
@rowLoop:
    ldy #$0010
    lda z:$05
@tileLoop:
    sta a:$0000,x
    eor #$0100
    sta a:$0020,x
    eor #$0100
    inx
    inx
    inc a
    dey
    bne @tileLoop
    sta z:$05
    clc
    txa
    adc #$0020
    tax
    dec z:$01
    bne @rowLoop
    ldy #$0640
    lda #$210F
@fillLoop:
    sta a:$0000,x
    inx
    inx
    dey
    bne @fillLoop
    ldx z:$03
    jsr Tmap_Upload
    lda #$0012
    jsr Ppu_BeginWrite
    lda #$FFC8
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$0011
    jsr Ppu_BeginWrite
    lda #$0000
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    tsc
    clc
    adc #$0008
    tcs
    plp
    pld
    rts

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
