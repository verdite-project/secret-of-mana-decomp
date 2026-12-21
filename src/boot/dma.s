; boot/dma.s
; 7E:8F08-7E:934F
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Dma_Init, Dma_AllocRequest, Dma_FreeRequest, Dma_Submit, Dma_Kick, Dma_RunQueue
.export Dma_ReleaseDone

; Sets up the DMA system: a zeroed pool of 32 requests of 16 bytes (dmaRequestPool), a zeroed
; $60-byte block holding dmaQueue ($40 bytes) and the 32 group counters after it (dmaGroups),
; a $C0-byte block nothing uses (dmaUnusedBlock); clears dmaQueuedCount.
Dma_Init:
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
    ldx #$0200
    lda #$00
    jsr Mem_AllocFilled
    stx a:.loword(dmaRequestPool)
    lda #$00
    ldx #$0060
    jsr Mem_AllocFilled
    stx a:.loword(dmaQueue)
    rep #$20
    .a16
    clc
    txa
    adc #$0040
    tax
    stx a:.loword(dmaGroups)
    ldx #$00C0
    jsr Mem_Alloc
    stx a:.loword(dmaUnusedBlock)
    stz a:.loword(dmaQueuedCount)
    plb
    plp
    pld
    rts

; Frees the three DMA blocks Dma_Init allocated. Unreferenced.
Dma_Shutdown:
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
    ldx a:.loword(dmaRequestPool)
    jsr Mem_Free
    ldx a:.loword(dmaQueue)
    jsr Mem_Free
    ldx a:.loword(dmaUnusedBlock)
    jsr Mem_Free
    plb
    plp
    pld
    rts

; Meant to claim the first free group counter in the dmaGroups block, but the scan never
; advances X: it marks counter 0 and returns A = 1 when that is free, else A = $21 with
; nothing marked. Unreferenced.
Dma_AllocGroup:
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
    ldx a:.loword(dmaGroups)
    ldy #$0020
@scanLoop:
    lda a:$0000,x
    beq @scanned
    dey
    bne @scanLoop
@scanned:
    tya
    beq @toGroupNumber
    inc a:$0000,x
@toGroupNumber:
    sec
    sbc #$20
    eor #$FF
    inc a
    inc a
    plb
    plp
    pld
    rts

; Claims a free HDMA channel for request X: scans hdmaChannelOwners from channel 7 down,
; records the current task as owner and stores the channel bit in DmaRequest::vmainOrChannel.
; Out: X = request, or X = 0 (and DmaRequest::type cleared) when all 8 are taken.
Dma_AllocHdmaChannel:
@request = $01                          ; X at entry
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
    stx z:@request
    ldx #$0008
@scanLoop:
    lda a:.loword(hdmaChannelOwners-1),x
    beq @claimChannel
    dex
    bne @scanLoop
    ldx z:@request
    stz a:DmaRequest::type,x
    ldx #$0000
    bra @return
@claimChannel:
    phx
    jsr Task_GetCurrentId
    plx
    sta a:.loword(hdmaChannelOwners-1),x
    txa
    dec a
    jsr Util_BitMask
    txa
    ldx z:@request
    sta a:DmaRequest::vmainOrChannel,x
@return:
    pla
    pla
    plp
    pld
    rts

; Takes a free request from dmaRequestPool (first with type 0). In: A low = type (1-5, + 8 to
; have Dma_ReleaseDone free the source block; the tables are indexed by bits 0-2), A high
; = group: 1-$20 also counts the request in dmaGroups, $FF means do not wait. When the pool is
; full it kicks the queue (Dma_Kick) and waits a frame until one frees, unless group is $FF.
; Sets type, group and dmap / vmainOrChannel / bbad from dmaTypeDmap / dmaTypeVmainOrChannel / dmaTypeBbad;
; type 5 (HDMA) also claims a channel (Dma_AllocHdmaChannel). Out: X = request, 0 if none.
Dma_AllocRequest:
@typeAndGroup = $02                     ; stack: A at entry: type (low byte), group (high byte; $FF = do not wait)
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
    pha
    sep #$20
    .a8
@retry:
    ldx a:.loword(dmaRequestPool)
    ldy #$0020
@scanLoop:
    lda a:DmaRequest::type,x
    beq @claimRequest
    clc
    rep #$20
    .a16
    txa
    adc #$0010
    tax
    sep #$20
    .a8
    dey
    bne @scanLoop
    lda @typeAndGroup,s
    inc a
    beq @giveUp
    jsr Dma_Kick
    ldx #$0001
    jsr Task_WaitMessage
    bra @retry
@giveUp:
    ldx #$0000
    pla
    pla
    bra @return
@claimRequest:
    rep #$20
    .a16
    pla
    sep #$20
    .a8
    sta a:DmaRequest::type,x
    xba
    sta a:DmaRequest::group,x
    phx
    cmp #$00
    beq @setRegisters
    cmp #$20
    beq @countGroup
    bcs @setRegisters
@countGroup:
    dec a
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(dmaGroups)
    tax
    sep #$20
    .a8
    inc a:$0000,x
@setRegisters:
    plx
    lda #$00
    xba
    lda a:DmaRequest::type,x
    and #$07
    dec a
    txy
    tax
    lda f:dmaTypeDmap,x
    sta a:DmaRequest::dmap,y
    lda f:dmaTypeVmainOrChannel,x
    sta a:DmaRequest::vmainOrChannel,y
    lda f:dmaTypeBbad,x
    sta a:DmaRequest::bbad,y
    tyx
    lda a:DmaRequest::type,x
    cmp #$05
    bne @return
    jsr Dma_AllocHdmaChannel
@return:
    plb
    pla
    pla
    plp
    pld
    rts

; Frees DMA request X (0 = nothing): uncounts it from its dmaGroups counter (groups 1-$20;
; note a counter that drops to 1 is stored as 0, and one that is 0 becomes $FF), for type 5 (HDMA) clears its channel bit in
; hdmaEnableShadow, its hdmaChannelOwners entry and, for channel 0, hdmaChannel0Request;
; then clears DmaRequest::type. HDMAEN itself is left to Dma_RunQueue.
Dma_FreeRequest:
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
    cpx #$0000
    beq @return
    lda a:DmaRequest::group,x
    beq @checkHdma
    cmp #$20
    beq @uncountGroup
    bcs @checkHdma
@uncountGroup:
    dec a
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(dmaGroups)
    tay
    sep #$20
    .a8
    lda a:$0000,y
    dec a
    cmp #$01
    beq @clearGroup
    bcs @storeGroup
@clearGroup:
    lda #$00
@storeGroup:
    sta a:$0000,y
@checkHdma:
    lda a:DmaRequest::type,x
    cmp #$05
    bne @freeRequest
    lda a:DmaRequest::vmainOrChannel,x
    eor #$FF
    and a:.loword(hdmaEnableShadow)
    sta a:.loword(hdmaEnableShadow)
    lda a:DmaRequest::vmainOrChannel,x
    phx
    rep #$20
    .a16
    and #$00FF
    tax
    jsr Util_HighestBit
    and #$0007
    tax
    sep #$20
    .a8
    stz a:.loword(hdmaChannelOwners),x
    plx
    lda a:DmaRequest::vmainOrChannel,x
    cmp #$01
    bne @freeRequest
    stz a:.loword(hdmaChannel0Request)
    stz a:.loword(hdmaChannel0Request+1)
@freeRequest:
    stz a:DmaRequest::type,x
@return:
    plb
    plp
    pld
    rts

; Submits DMA request X (0 = nothing). Type 5 (HDMA): programs the channel in
; vmainOrChannel from the request and enables it in hdmaEnableShadow (channel 0 also
; sets hdmaChannel0Request). Other types: sets type bit 7 and appends X to dmaQueue
; with interrupts off.
Dma_Submit:
@request = $01                          ; X at entry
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
    cpx #$0000
    bne @submit
    jmp @return
@submit:
    stx z:@request
    lda a:DmaRequest::type,x
    cmp #$05
    beq @startHdma
    ora #$80
    sta a:DmaRequest::type,x
    php
    sei
    rep #$20
    .a16
    lda a:.loword(dmaQueuedCount)
    asl a
    clc
    adc a:.loword(dmaQueue)
    tax
    lda z:@request
    sta a:$0000,x
    sep #$20
    .a8
    inc a:.loword(dmaQueuedCount)
    plp
    bra @return
@startHdma:
    lda a:DmaRequest::vmainOrChannel,x
    rep #$20
    .a16
    and #$00FF
    tax
    jsr Util_HighestBit
    asl a
    asl a
    asl a
    asl a
    tax
    ldy z:@request
    lda a:DmaRequest::dmap,y
    sta f:DMAP0,x
    lda a:DmaRequest::bbad,y
    sta f:BBAD0,x
    lda a:DmaRequest::source+2,y
    sta f:A1B0,x
    rep #$20
    lda a:DmaRequest::source,y
    sta f:A1TL0,x
    sep #$20
    .a8
    lda a:DmaRequest::vmainOrChannel,y
    ora a:.loword(hdmaEnableShadow)
    sta a:.loword(hdmaEnableShadow)
    lda a:DmaRequest::vmainOrChannel,y
    cmp #$01
    bne @return
    sty a:.loword(hdmaChannel0Request)
@return:
    plb
    pla
    pla
    plp
    pld
    rts

; With interrupts off: when the pool exists and requests are queued, runs them at once
; (Dma_RunQueueNow) if dmaRunImmediately, else latches them for the IRQ (Dma_LatchQueue).
; Then lets a pending IRQ in (plp) with irqWindowCount raised around it.
Dma_Kick:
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
    php
    sei
    ldx a:.loword(dmaRequestPool)
    beq @done
    lda a:.loword(dmaQueuedCount)
    beq @done
    lda a:.loword(dmaRunImmediately)
    bne @runNow
    jsr Dma_LatchQueue
    bra @done
@runNow:
    jsr Dma_RunQueueNow
@done:
    inc a:.loword(irqWindowCount)
    plp
    dec a:.loword(irqWindowCount)
    plb
    plp
    pld
    rts

; Latches the number of queued DMA requests for the frame (dmaQueuedCount ->
; dmaActiveCount), 8-bit.
Dma_LatchQueue:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:.loword(dmaQueuedCount)
    sta a:.loword(dmaActiveCount)
    plp
    pld
    rts

; Latches the queue and runs it at once (Dma_RunQueue with A = $0107), then frees the
; finished requests.
Dma_RunQueueNow:
    phd
    php
    rep #$30
    .a16
    .i16
    lda a:.loword(dmaQueuedCount)
    sta a:.loword(dmaActiveCount)
    lda #$0107
    jsr Dma_RunQueue
    jsr Dma_ReleaseDone
    plp
    pld
    rts

; Runs the latched requests (dmaActiveCount of them, from dmaQueue) on DMA channel 0 with
; HDMA off: per type sets VMADD (1), CGADD (2), WMADD (3) or OAMADD (others) and VMAIN.
; Stops early when a transfer would end at or past the scanline limit or vblank is over.
; In: A = $106 - scanline limit ($0107 = no limit). Out: dmaActiveCount = transfers done (one
; after which vblank is over is not counted and runs again; for the last one only when
; dmaRunImmediately is 0).
; Re-submits hdmaChannel0Request (channel 0 was borrowed) and restores HDMAEN from
; hdmaEnableShadow.
Dma_RunQueue:
@lineLimit = $01                        ; stack: A at entry ($106 - scanline limit), then the scanline limit
@lineLimitInLoop = $07                  ; stack: lineLimit, reached from inside the request loop (saved D, a word and Y pushed since)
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
    pha
    lda a:.loword(dmaActiveCount)
    bne @runQueue
    jmp @return
@runQueue:
    sep #$20
    .a8
    lda #$00
    sta f:HDMAEN
    rep #$20
    .a16
    lda #$0106
    sec
    sbc @lineLimit,s
    sta @lineLimit,s
    phd
    lda #$4300
    tcd
    lda a:.loword(dmaActiveCount)
    ldy a:.loword(dmaQueue)
@requestLoop:
    pha
    phy
    ldx a:$0000,y
    sep #$20
    .a8
    lda f:SLHV
    lda f:OPVCT
    xba
    lda f:OPVCT
    lsr a
    xba
    ror a
    xba
    ror a
    and #$80
    rep #$20
    .a16
    clc
    adc a:DmaRequest::byteCount,x
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    cmp @lineLimitInLoop,s
    bcc @fitsInTime
    ply
    jmp @outOfTime
@fitsInTime:
    phx
    sep #$20
    .a8
    lda #$00
    sta f:MDMAEN
    lda a:DmaRequest::dmap,x
    sta z:<DMAP0
    rep #$20
    .a16
    lda a:DmaRequest::bbad,x
    sta z:<BBAD0
    lda a:DmaRequest::source+1,x
    sta z:<A1TH0
    lda a:DmaRequest::byteCount,x
    sta z:<DASL0
    plx
    lda #$2100
    tcd
    sep #$20
    .a8
    lda a:DmaRequest::vmainOrChannel,x
    sta z:<VMAIN
    lda a:DmaRequest::type,x
    and #$07
    dec a
    beq @destVram
    dec a
    beq @destCgram
    dec a
    beq @destWram
    rep #$20
    .a16
    lda a:DmaRequest::dest,x
    sta z:<OAMADDL
    sep #$20
    .a8
    bra @startTransfer
@destWram:
    lda a:DmaRequest::dest,x
    sta z:<WMADDL
    lda a:DmaRequest::dest+1,x
    sta z:<WMADDM
    lda a:DmaRequest::dest+2,x
    sta z:<WMADDH
    bra @startTransfer
@destCgram:
    lda a:DmaRequest::dest,x
    sta z:<CGADD
    bra @startTransfer
@destVram:
    rep #$20
    .a16
    lda a:DmaRequest::dest,x
    sta z:<VMADDL
    sep #$20
    .a8
@startTransfer:
    lda #DMA_CH0
    sta f:MDMAEN
    nop
    nop
    nop
    nop
    rep #$20
    .a16
    ply
    iny
    iny
    lda #$4300
    tcd
    lda f:HVBJOY
    bit #HVBJOY_VBLANK
    beq @outOfTime
    lda z:<DASL0
    bne @outOfTime
    pla
    dec a
    beq @queueDone
    jmp @requestLoop
@queueDone:
    pld
    sep #$20
    .a8
    lda f:HVBJOY
    bit #HVBJOY_VBLANK
    bne @resubmitHdma0
    lda a:.loword(dmaRunImmediately)
    bne @resubmitHdma0
    dec a:.loword(dmaActiveCount)
    lda #$00
    sta f:MDMAEN
    bra @resubmitHdma0
@outOfTime:
    stz z:<DASL0
    pla
    sec
    sbc a:.loword(dmaActiveCount)
    .a16
    eor #$FFFF
    inc a
    sta a:.loword(dmaActiveCount)
    pld
    sep #$20
    .a8
@resubmitHdma0:
    ldx a:.loword(hdmaChannel0Request)
    beq @enableHdma
    jsr Dma_Submit
@enableHdma:
    lda a:.loword(hdmaEnableShadow)
    sta f:HDMAEN
@return:
    plx
    plb
    plp
    pld
    rts

; Releases the transfers Dma_RunQueue completed: for each of the first dmaActiveCount
; queue entries frees the source block when type bit 3 is set (Mem_Free) and the request
; (Dma_FreeRequest); then moves the rest of dmaQueue down, lowers dmaQueuedCount and clears
; dmaActiveCount.
Dma_ReleaseDone:
@requestsLeft = $01                     ; dmaActiveCount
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
    lda a:.loword(dmaActiveCount)
    beq @done
    sta z:@requestsLeft
    ldy a:.loword(dmaQueue)
@requestLoop:
    phy
    ldx a:$0000,y
    lda a:DmaRequest::type,x
    and #$0008
    beq @freeRequest
    ldy a:DmaRequest::source,x
    tyx
    jsr Mem_Free
    ply
    phy
    ldx a:$0000,y
@freeRequest:
    jsr Dma_FreeRequest
    ply
    iny
    iny
    dec z:@requestsLeft
    bne @requestLoop
    lda a:.loword(dmaActiveCount)
    asl a
    rep #$20
    and #$00FF
    clc
    adc a:.loword(dmaQueue)
    tax
    lda a:.loword(dmaQueuedCount)
    sec
    sbc a:.loword(dmaActiveCount)
    sta a:.loword(dmaQueuedCount)
    asl a
    ldy a:.loword(dmaQueue)
    jsr Util_Copy
    stz a:.loword(dmaActiveCount)
@done:
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts
