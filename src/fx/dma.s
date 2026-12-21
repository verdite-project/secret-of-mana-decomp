; fx/dma.s
; C1:2800-C1:2C0B
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Fx_StartDarkForceThunk, Fx_StepDarkForceThunk, Fx_FreeDarkForceThunk, Fx_InitDmaQueue
.export Fx_AllocDmaDescriptor, Fx_SubmitDmaDescriptor, Fx_KickDmaQueue, Fx_ExecuteDmaQueue
.export Fx_RetireDmaQueue, Fx_StartFireballThunk, Fx_StepFireballThunk, Fx_FreeFireballThunk
.export Fx_StartEvilGateThunk, Fx_FreeEvilGateThunk, Fx_StepEvilGateThunk, Fx_StartTargetBurstsThunk

; JSL Fx_StartDarkForceFar, RTS: a bank-C1 entry for the effect code; Fx_SpellKindHandlers kind 3.
Fx_StartDarkForceThunk:
    jsl Fx_StartDarkForceFar
    rts

; JSL Fx_StepDarkForceFar, RTS: a bank-C1 entry for the effect code; step handler stored by Fx_StartDarkForce.
Fx_StepDarkForceThunk:
    jsl Fx_StepDarkForceFar
    rts

; JSL Fx_FreeDarkForceFar, RTS: a bank-C1 entry for the effect code; end handler stored by Fx_StartDarkForce.
Fx_FreeDarkForceThunk:
    jsl Fx_FreeDarkForceFar
    rts

; Allocates the Fx DMA queue on the Fx heap: the descriptor array (32 x 16 bytes, zeroed),
; fxDmaPending ($60 bytes zeroed; fxDmaGroupCounts = its last $20 bytes) and fxDmaSpareBlock
; ($C0 bytes); fxDmaPendingCount = 0. HDMA channel use is not touched.
Fx_InitDmaQueue:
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
    .i16
    ldx #$0200
    lda #$00
    jsr Fx_AllocFilled
    stx a:.loword(fxDmaDescriptors)
    lda #$00
    ldx #$0060
    jsr Fx_AllocFilled
    stx a:.loword(fxDmaPending)
    rep #$20
    .a16
    clc
    txa
    adc #$0040
    tax
    stx a:.loword(fxDmaGroupCounts)
    ldx #$00C0
    jsr Fx_Alloc
    stx a:.loword(fxDmaSpareBlock)
    stz a:.loword(fxDmaPendingCount)
    plb
    plp
    pld
    rts

; Frees the descriptor array, fxDmaPending and fxDmaSpareBlock.
; Never runs: nothing references it.
Fx_FreeDmaQueue:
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
    ldx a:.loword(fxDmaDescriptors)
    jsr Fx_Free
    ldx a:.loword(fxDmaPending)
    jsr Fx_Free
    ldx a:.loword(fxDmaSpareBlock)
    jsr Fx_Free
    plb
    plp
    pld
    rts

; Unreferenced: scans fxDmaGroupCounts for a group with no live descriptor (up to 32), counts it as
; used and returns its number in A. The loop never advances X, so only the first group is tested:
; A = 1 when it is free, else $21 and nothing is counted.
Unused_Fx_FindFreeDmaGroup:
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
    ldx a:.loword(fxDmaGroupCounts)
    .i16
    ldy #$0020
@scan:
    lda a:$0000,x
    beq @stop
    dey
    bne @scan
@stop:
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

; Claims a free DMA descriptor (kind 0) of the 32; when none is free it kicks the queue
; (Fx_KickDmaQueue), waits a frame and searches again. In: A low byte = kind, high byte = group
; (1-$20 counted in fxDmaGroupCounts). Out: X = descriptor with kind, group and the kind's
; default dmap / vmain / bbad (Fx_DmaKindDmap / Fx_DmaKindVmain / Fx_DmaKindBbad).
Fx_AllocDmaDescriptor:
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
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    pha
    sep #$20
    .a8
@searchAgain:
    ldx a:.loword(fxDmaDescriptors)
    ldy #$0020
@searchLoop:
    lda a:FxDma::kind,x
    beq @found
    clc
    rep #$20
    .a16
    txa
    adc #$0010
    tax
    sep #$20
    .a8
    dey
    bne @searchLoop
    jsr Fx_KickDmaQueue
    jsr Fx_WaitFrame
    bra @searchAgain
@found:
    rep #$20
    .a16
    pla
    sep #$20
    .a8
    sta a:FxDma::kind,x
    xba
    sta a:FxDma::group,x
    phx
    cmp #$00
    beq @setDefaults
    cmp #$20
    beq @countInGroup
    bcs @setDefaults
@countInGroup:
    ; Never runs: no caller passes a group of 1-$20 in the high byte of A (four pass 0, Fx_QueueOamUpload $FF, Fx_Nmi a heap address byte of $84 or more).
    dec a
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(fxDmaGroupCounts)
    tax
    sep #$20
    .a8
    inc a:$0000,x
@setDefaults:
    plx
    lda #$00
    xba
    lda a:FxDma::kind,x
    and #$07
    dec a
    txy
    tax
    lda f:Fx_DmaKindDmap,x
    sta a:FxDma::dmap,y
    lda f:Fx_DmaKindVmain,x
    sta a:FxDma::vmain,y
    lda f:Fx_DmaKindBbad,x
    sta a:FxDma::bbad,y
    tyx
    lda a:FxDma::kind,x
    cmp #FX_DMA_HDMA
    bne @done
@done:
    plb
    pla
    pla
    plp
    pld
    rts

; Releases DMA descriptor X (0 = nothing): uncounts its group (a count that would drop to 1 or
; 0 becomes 0; a count of 0 wraps to $FF); for FX_DMA_HDMA removes the channel mask (held in vmain) from fxHdmaChannels,
; clears its fxHdmaChannelUse byte and, for mask $80, fxHdmaChannel7Desc; then kind = 0.
; Frees no memory.
Fx_ReleaseDmaDescriptor:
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
    .i16
    cpx #$0000
    beq @done
    lda a:FxDma::group,x
    beq @checkHdma
    cmp #$20
    beq @uncountGroup
    bcs @checkHdma
@uncountGroup:
    ; Never runs: no descriptor gets a group of 1-$20 (see Fx_AllocDmaDescriptor).
    dec a
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(fxDmaGroupCounts)
    tay
    sep #$20
    .a8
    lda a:$0000,y
    dec a
    cmp #$01
    beq @clampZero
    bcs @storeCount
@clampZero:
    lda #$00
@storeCount:
    sta a:$0000,y
@checkHdma:
    lda a:FxDma::kind,x
    cmp #FX_DMA_HDMA
    bne @clearType
    ; Never runs: no descriptor of kind FX_DMA_HDMA is allocated (the callers pass kinds 1, 2 and 4 only).
    lda a:FxDma::vmain,x
    eor #$FF
    and a:.loword(fxHdmaChannels)
    sta a:.loword(fxHdmaChannels)
    lda a:FxDma::vmain,x
    phx
    rep #$20
    .a16
    and #$00FF
    tax
    jsr Fx_HighestSetBit
    and #$0007
    tax
    sep #$20
    .a8
    stz a:.loword(fxHdmaChannelUse),x
    plx
    lda a:FxDma::vmain,x
    cmp #$80
    bne @clearType
    stz a:.loword(fxHdmaChannel7Desc)
    stz a:.loword(fxHdmaChannel7Desc+1)
@clearType:
    stz a:FxDma::kind,x
@done:
    plb
    plp
    pld
    rts

; Queues a filled-in DMA descriptor X (0 = nothing): sets FX_DMA_QUEUED and appends it to
; fxDmaPending (fxDmaPendingCount + 1). FX_DMA_HDMA descriptors are programmed at once instead:
; DMAP / BBAD / source written at DMAP7 + 16 * (highest set bit of the channel mask in vmain),
; the mask ORed into fxHdmaChannels, fxHdmaChannel7Desc = X for mask $80. The register address is
; $4370 + 16 * bit number, so only mask $01 addresses a channel (channel 7); a higher mask writes
; above the DMA registers (mask $80: $43E0-$43E5). The stores are 16-bit, so the low byte of size
; also lands in DASL. Nothing in the engine allocates an FX_DMA_HDMA descriptor. X is not kept.
Fx_SubmitDmaDescriptor:
@descriptor = $01                       ; X at entry (pushed X)
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    .i16
    cpx #$0000
    bne @haveDescriptor
    jmp @done
@haveDescriptor:
    stx z:@descriptor
    lda a:FxDma::kind,x
    cmp #FX_DMA_HDMA
    beq @programHdma
    ora #FX_DMA_QUEUED
    sta a:FxDma::kind,x
    rep #$20
    .a16
    lda a:.loword(fxDmaPendingCount)
    asl a
    clc
    adc a:.loword(fxDmaPending)
    tax
    lda z:@descriptor
    sta a:$0000,x
    sep #$20
    .a8
    inc a:.loword(fxDmaPendingCount)
    bra @done
@programHdma:
    ; Never runs: no descriptor of kind FX_DMA_HDMA is allocated (the callers pass kinds 1, 2 and 4 only).
    lda a:FxDma::vmain,x
    rep #$20
    .a16
    and #$00FF
    tax
    jsr Fx_HighestSetBit
    asl a
    asl a
    asl a
    asl a
    tax
    ldy z:@descriptor
    lda a:FxDma::dmap,y
    sta f:DMAP7,x
    lda a:FxDma::bbad,y
    sta f:BBAD7,x
    lda a:FxDma::source+2,y
    sta f:A1B7,x
    rep #$20
    lda a:FxDma::source,y
    sta f:A1TL7,x
    sep #$20
    .a8
    lda a:FxDma::vmain,y
    ora a:.loword(fxHdmaChannels)
    sta a:.loword(fxHdmaChannels)
    lda a:FxDma::vmain,y
    cmp #$80
    bne @done
    sty a:.loword(fxHdmaChannel7Desc)
@done:
    plb
    pla
    pla
    plp
    pld
    rts

; When the queue exists and has pending descriptors: runs it now if fxDmaImmediate is set,
; else schedules it for the NMI (Fx_ScheduleDmaQueue). Interrupts are off meanwhile.
Fx_KickDmaQueue:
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
    php
    sei
    ldx a:.loword(fxDmaDescriptors)
    beq @done
    lda a:.loword(fxDmaPendingCount)
    beq @done
    lda a:.loword(fxDmaImmediate)
    bne @runNow
    jsr Fx_ScheduleDmaQueue
    bra @done
@runNow:
    ; Never runs: fxDmaImmediate (7E:8210) is cleared by Fx_InitHeap and never written.
    jsr Fx_RunDmaQueueNow
@done:
    inc a:.loword(fxFramesPending)
    plp
    dec a:.loword(fxFramesPending)
    plb
    plp
    pld
    rts

; Marks the queue to run at the next NMI: fxDmaRunCount = fxDmaPendingCount.
Fx_ScheduleDmaQueue:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    lda a:.loword(fxDmaPendingCount)
    sta a:.loword(fxDmaRunCount)
    plp
    pld
    rts

; Runs the queue at once (outside the NMI) and releases the descriptors.
; Never runs: its only caller is Fx_KickDmaQueue's @runNow, and fxDmaImmediate is never set.
Fx_RunDmaQueueNow:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    sep #$20
    .a8
    lda a:.loword(fxDmaPendingCount)
    sta a:.loword(fxDmaRunCount)
    jsr Fx_ExecuteDmaQueue
    jsr Fx_RetireDmaQueue
    rep #$20
    .a16
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Executes the first fxDmaRunCount descriptors of fxDmaPending on DMA channel 7, each with the
; dmap / bbad / vmain / source / size stored in it and the destination register chosen by kind
; (1 VRAM address, 2 CGRAM, 3 WRAM 24-bit, others OAM address); D = $4300 / $2100 meanwhile.
; After each transfer it stops once the vertical blank is over (scanline below $E0, HVBJOY bit 7
; clear or DASL7 not 0) and stores in fxDmaRunCount the number run before that last transfer (the
; last one stays counted as not run); when the whole queue ran but the blank is over (and
; fxDmaImmediate is 0) fxDmaRunCount is lowered by 1 the same way. HDMA descriptors never reach this queue.
Fx_ExecuteDmaQueue:
    phd
    php
    rep #$20
    .a16
    phb
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda a:.loword(fxDmaRunCount)
    bne @haveQueue
    jmp @done
@haveQueue:
    phd
    lda #$4300
    tcd
    lda a:.loword(fxDmaRunCount)
    ldy a:.loword(fxDmaPending)
@nextDescriptor:
    pha
    phy
    ldx a:$0000,y
    phx
    sep #$20
    .a8
    lda #$00
    sta f:MDMAEN
    lda a:FxDma::dmap,x
    sta z:<DMAP7
    rep #$20
    .a16
    lda a:FxDma::bbad,x
    sta z:<BBAD7
    lda a:FxDma::source+1,x
    sta z:<A1TH7
    lda a:FxDma::size,x
    sta z:<DASL7
    plx
    lda #$2100
    tcd
    sep #$20
    .a8
    lda a:FxDma::vmain,x
    sta z:<VMAIN
    lda a:FxDma::kind,x
    and #$07
    dec a
    beq @setVramAddress
    dec a
    beq @setCgramAddress
    dec a
    beq @setWramAddress
    rep #$20
    .a16
    lda a:FxDma::dest,x
    sta z:<OAMADDL
    sep #$20
    .a8
    bra @startTransfer
@setWramAddress:
    ; Never runs: no descriptor of kind FX_DMA_WRAM is allocated (the callers pass kinds 1, 2 and 4 only).
    lda a:FxDma::dest,x
    sta z:<WMADDL
    lda a:FxDma::dest+1,x
    sta z:<WMADDM
    lda a:FxDma::dest+2,x
    sta z:<WMADDH
    bra @startTransfer
@setCgramAddress:
    lda a:FxDma::dest,x
    sta z:<CGADD
    bra @startTransfer
@setVramAddress:
    rep #$20
    .a16
    lda a:FxDma::dest,x
    sta z:<VMADDL
    sep #$20
    .a8
@startTransfer:
    lda #DMA_CH7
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
    sep #$20
    .a8
    lda f:SLHV
    lda f:OPVCT
    xba
    lda f:OPVCT
    rep #$20
    .a16
    cmp #$E000
    bcc @outOfVblank
    lda f:HVBJOY
    bit #HVBJOY_VBLANK
    beq @outOfVblank
    lda z:<DASL7
    bne @outOfVblank
    pla
    dec a
    beq @queueDone
    jmp @nextDescriptor
@queueDone:
    pld
    sep #$20
    .a8
    lda f:HVBJOY
    bit #HVBJOY_VBLANK
    bne @done
    lda a:.loword(fxDmaImmediate)
    bne @done
    dec a:.loword(fxDmaRunCount)
    lda #$00
    sta f:MDMAEN
    bra @done
@outOfVblank:
    stz z:<DASL7
    pla
    sec
    sbc a:.loword(fxDmaRunCount)
    .a16
    eor #$FFFF
    inc a
    sta a:.loword(fxDmaRunCount)
    pld
@done:
    rep #$20
    plb
    sep #$20
    .a8
    pla
    pla
    pla
    plp
    pld
    rts

; Retires the fxDmaRunCount descriptors that have run: frees the source block of those with
; FX_DMA_FREE_SOURCE (Fx_Free), releases each (Fx_ReleaseDmaDescriptor), moves the rest of
; fxDmaPending to its start, fxDmaPendingCount -= fxDmaRunCount and fxDmaRunCount = 0.
Fx_RetireDmaQueue:
@descriptorsLeft = $01                  ; counts fxDmaRunCount down
    phd
    php
    rep #$20
    .a16
    phb
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda a:.loword(fxDmaRunCount)
    beq @done
    sta z:@descriptorsLeft
    ldy a:.loword(fxDmaPending)
@nextDescriptor:
    phy
    ldx a:$0000,y
    lda a:FxDma::kind,x
    and #FX_DMA_FREE_SOURCE
    beq @release
    ; Never runs: no descriptor is allocated with FX_DMA_FREE_SOURCE (the callers pass kinds 1, 2 and 4 only).
    ldy a:FxDma::source,x
    tyx
    jsr Fx_Free
    ply
    phy
    ldx a:$0000,y
@release:
    jsr Fx_ReleaseDmaDescriptor
    ply
    iny
    iny
    dec z:@descriptorsLeft
    bne @nextDescriptor
    lda a:.loword(fxDmaRunCount)
    asl a
    rep #$20
    and #$00FF
    clc
    adc a:.loword(fxDmaPending)
    tax
    lda a:.loword(fxDmaPendingCount)
    sec
    sbc a:.loword(fxDmaRunCount)
    sta a:.loword(fxDmaPendingCount)
    asl a
    ldy a:.loword(fxDmaPending)
    jsr Fx_CopyBytes
    stz a:.loword(fxDmaRunCount)
@done:
    plb
    sep #$20
    .a8
    pla
    pla
    pla
    plp
    pld
    rts

; JSL Fx_StartFireballFar, RTS: a bank-C1 entry for the effect code; Fx_SpellKindHandlers kind 0.
Fx_StartFireballThunk:
    jsl Fx_StartFireballFar
    rts

; JSL Fx_StepFireballFar, RTS: a bank-C1 entry for the effect code; step handler stored by Fx_StartFireball.
Fx_StepFireballThunk:
    jsl Fx_StepFireballFar
    rts

; JSL Fx_FreeFireballFar, RTS: a bank-C1 entry for the effect code; end handler stored by Fx_StartFireball.
Fx_FreeFireballThunk:
    jsl Fx_FreeFireballFar
    rts

; JSL Fx_StartEvilGateFar, RTS: a bank-C1 entry for the effect code; Fx_SpellKindHandlers kind 2.
Fx_StartEvilGateThunk:
    jsl Fx_StartEvilGateFar
    rts

; JSL Fx_FreeEvilGateFar, RTS: a bank-C1 entry for the effect code; end handler stored by Fx_StartEvilGate.
Fx_FreeEvilGateThunk:
    jsl Fx_FreeEvilGateFar
    rts

; JSL Fx_StepEvilGateFar, RTS: a bank-C1 entry for the effect code; step handler stored by Fx_StartEvilGate.
Fx_StepEvilGateThunk:
    jsl Fx_StepEvilGateFar
    rts

; JSL Fx_StartTargetBurstsFar, RTS: a bank-C1 entry for the effect code; Fx_SpellKindHandlers kinds 1 and 5.
Fx_StartTargetBurstsThunk:
    jsl Fx_StartTargetBurstsFar
    rts
