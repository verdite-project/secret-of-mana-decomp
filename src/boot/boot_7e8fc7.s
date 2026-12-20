; boot/boot_7e8fc7.s
; 7E:8FC7-7E:9FA4
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Dma_AllocRequest, Dma_FreeRequest, Dma_Submit, Dma_Kick, Dma_RunQueue, Dma_ReleaseDone
.export Title_InitTilemapAndPalettes, Pic_CopyTilemapRows, Pic_DecodeMacroblock
.export Pic_ConvertMacroblock

; Takes a free request from dmaRequestPool (first with type 0). In: A low = type (1-5), A high
; = group: 1-$20 also counts the request in dmaGroups, $FF means do not wait. When the pool is
; full it kicks the queue (Dma_Kick) and waits a frame until one frees, unless group is $FF.
; Sets type, group and dmap / vmainOrChannel / bbad from the per-type tables at 7E:5EB4/5EB9/5EBE;
; type 5 (HDMA) also claims a channel (Dma_AllocHdmaChannel). Out: X = request, 0 if none.
Dma_AllocRequest:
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
    lda $02,s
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
    lda f:$7E5EB4,x
    sta a:DmaRequest::dmap,y
    lda f:$7E5EB9,x
    sta a:DmaRequest::vmainOrChannel,y
    lda f:$7E5EBE,x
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
; note a counter that drops to 1 is stored as 0), for type 5 (HDMA) clears its channel bit in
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
    stx z:$01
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
    lda z:$01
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
    ldy z:$01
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
; In: A = $106 - scanline limit ($0107 = no limit). Out: dmaActiveCount = transfers done.
; Re-submits hdmaChannel0Request (channel 0 was borrowed) and restores HDMAEN from
; hdmaEnableShadow.
Dma_RunQueue:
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
    sbc $01,s
    sta $01,s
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
    cmp $07,s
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
    lda #$01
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
    bit #$0080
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
    bit #$80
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
    sta z:$01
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
    dec z:$01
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

; Main of the second sequence's task (record 7E:5EC3, started by Boot_MainAlternate):
; AltSeq_Init, then AltSeq_TwinkleStars, which never returns.
AltSeq_TaskMain:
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
    jsr AltSeq_Init
    jsr AltSeq_TwinkleStars
    plb
    plp
    pld
    rtl

; Exit routine of the second sequence's task: does nothing. RTL.
AltSeq_TaskExit:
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

; Places 4 sprite objects (type $0B, list altSceneSprites) from one of three 12-byte sets of
; the table at 7E:5EEE chosen by Rng_Below(3), 3 bytes per sprite: y (+ $38), x,
; tile (bits 0-5) | flags (bits 6-7); shows each (Spr_Update).
AltSeq_PlaceSceneSprites:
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
    lda #$0004
    sta z:$01
    lda a:.loword(altSceneSprites)
    sta z:$05
    lda #$0003
    jsr Rng_Below
    sta z:$03
    asl a
    clc
    adc z:$03
    asl a
    asl a
    sta z:$03
@spriteLoop:
    lda #$000B
    jsr Spr_Alloc
    txa
    ldy z:$05
    sta a:$0000,y
    iny
    iny
    sty z:$05
    stz a:SprObject::flags,x
    stz a:SprObject::yPos,x
    stz a:SprObject::xPos,x
    stz a:SprObject::tile,x
    txy
    ldx z:$03
    sep #$20
    .a8
    lda f:$7E5EEE,x
    clc
    adc #$38
    sta a:SprObject::yPos,y
    inx
    lda f:$7E5EEE,x
    sta a:SprObject::xPos,y
    inx
    lda f:$7E5EEE,x
    and #$3F
    sta a:SprObject::tile,y
    lda f:$7E5EEE,x
    and #$C0
    sta a:SprObject::flags,y
    inx
    stx z:$03
    tyx
    jsr Spr_Update
    rep #$20
    .a16
    dec z:$01
    bne @spriteLoop
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Allocates $2E 4bpp object tiles and queues the DMA of 7E:5200 ($5C0 bytes) to them, loads
; and uploads a palette from 7E:5160 and allocates the zeroed object lists altStarList (16
; entries) and altSceneSprites (4).
AltSeq_LoadSpriteGraphics:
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
    lda #$0082
    ldx #$002E
    jsr Tile_AllocArea
    stx z:$03
    lda #$0001
    jsr Dma_AllocRequest
    lda z:$03
    sta a:DmaRequest::dest,x
    lda #$5200
    sta a:DmaRequest::source,x
    lda #$05C0
    sta a:DmaRequest::byteCount,x
    sep #$20
    .a8
    lda #$7E
    sta a:DmaRequest::source+2,x
    jsr Dma_Submit
    lda #$08
    jsr Pal_Alloc
    phx
    lda #$7E
    xba
    lda #$1E
    ldy #$5160
    jsr Pal_Load
    plx
    jsr Pal_Upload
    ldx #$0020
    lda #$00
    jsr Mem_AllocFilled
    stx a:.loword(altStarList)
    ldx #$0008
    lda #$00
    jsr Mem_AllocFilled
    stx a:.loword(altSceneSprites)
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Creates 16 small sprite objects of type $0B (stars): x random 0-255, y $38-$9F, tile
; $1C-$1F at random; keeps them in the list altStarList.
AltSeq_SpawnStars:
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
    lda #$0010
    sta z:$01
@starLoop:
    lda #$000B
    jsr Spr_Alloc
    stx z:$03
    lda #$0000
    jsr Rng_Below
    ldx z:$03
    sta a:SprObject::xPos,x
    lda #$0068
    jsr Rng_Below
    clc
    adc #$0038
    ldx z:$03
    sta a:SprObject::yPos,x
    lda #$0004
    jsr Rng_Below
    clc
    adc #$001C
    ldx z:$03
    sta a:SprObject::tile,x
    stz a:SprObject::flags,x
    jsr Spr_Update
    lda z:$01
    dec a
    asl a
    clc
    adc a:.loword(altStarList)
    tax
    lda z:$03
    sta a:$0000,x
    dec z:$01
    bne @starLoop
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Builds a 16-entry HDMA table (line count from every other byte of the CGADD table at
; 7E:5ECD, colour word from 7E:51C0) in a new heap block and starts two HDMA channels:
; CGDATA from that block (mode 2) and CGADD from 7E:5ECD, i.e. a per-band background colour.
AltSeq_StartGradientHdma:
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
    ldx #$0031
    jsr Mem_Alloc
    stx z:$03
    ldy #$5ECD
    sty z:$05
    lda #$7E
    sta z:$07
    ldy #$51C0
    sty z:$08
    lda #$7E
    sta z:$0A
    ldy #$0000
    lda #$10
    sta z:$01
@tableLoop:
    lda [$05],y
    sta a:$0000,x
    rep #$20
    .a16
    lda [$08],y
    sta a:$0001,x
    sep #$20
    .a8
    inx
    inx
    inx
    iny
    iny
    dec z:$01
    bne @tableLoop
    lda #$00
    sta a:$0000,x
    lda #$00
    xba
    lda #$05
    jsr Dma_AllocRequest
    lda #$02
    sta a:DmaRequest::dmap,x
    lda #$22
    sta a:DmaRequest::bbad,x
    lda #$7F
    sta a:DmaRequest::source+2,x
    php
    sei
    rep #$20
    .a16
    lda z:$03
    sta a:DmaRequest::source,x
    jsr Dma_Submit
    lda #$0005
    jsr Dma_AllocRequest
    lda #$5ECD
    sta a:DmaRequest::source,x
    sep #$20
    .a8
    lda #$00
    sta a:DmaRequest::dmap,x
    lda #$21
    sta a:DmaRequest::bbad,x
    lda #$7E
    sta a:DmaRequest::source+2,x
    jsr Dma_Submit
    plp
    rep #$20
    .a16
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

; Set-up of the second sequence: Spr_Init, View_Init (X=$100, Y=$E0), the gradient,
; sprite graphics, 16 random sprites, the scene sprites; starts tasks 7E:601E and,
; one frame later, 7E:60BE; queues PPU writes to registers $05 (=$09) and $2C (=$15).
AltSeq_Init:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$000C
    tcd
    tcs
    lda #$0B01
    jsr Spr_Init
    lda #$0000
    ldx #$0100
    ldy #$00E0
    jsr View_Init
    jsr AltSeq_StartGradientHdma
    jsr AltSeq_LoadSpriteGraphics
    jsr AltSeq_SpawnStars
    jsr AltSeq_PlaceSceneSprites
    lda #$007E
    ldx #$601E
    jsr Task_Spawn
    ldx #$0001
    jsr Task_WaitMessage
    lda #$007E
    ldx #$60BE
    jsr Task_Spawn
    lda #$0005
    jsr Ppu_BeginWrite
    lda #$0009
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$002C
    jsr Ppu_BeginWrite
    lda #$0015
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    tsc
    clc
    adc #$000C
    tcs
    plp
    pld
    rts

; Raises the brightness (INIDISP shadow) by one every 4 frames up to $0F.
AltSeq_FadeIn:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
@stepLoop:
    ldx #$0004
    jsr Task_WaitMessage
    lda #$00
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    cmp #$0F
    bcs @done
    inc a
    sta a:PpuWriteNode::value,x
    pha
    jsr Ppu_QueueWrite
    pla
    cmp #$0F
    bcc @stepLoop
@done:
    plp
    pld
    rts

; Endless loop, once a frame: puts back the star hidden last frame and hides one of the
; 16 at random (Rng_Below(0) < $10) by setting the high byte of its y (+3); on value
; $10, one time in 8 starts a shooting star (task 7E:6014).
AltSeq_TwinkleStars:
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
    jsr AltSeq_FadeIn
    stz z:$01
    stz z:$02
@frameLoop:
    ldx #$0001
    jsr Task_WaitMessage
    ldx z:$01
    beq @pickStar
    stz a:SprObject::yPos+1,x
    jsr Spr_Update
    stz z:$01
    stz z:$02
@pickStar:
    lda #$00
    jsr Rng_Below
    cmp #$10
    beq @maybeShootingStar
    bcs @frameLoop
    asl a
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(altStarList)
    tay
    sep #$20
    .a8
    ldx a:$0000,y
    stx z:$01
    lda #$01
    sta a:SprObject::yPos+1,x
    jsr Spr_Update
    bra @frameLoop
@maybeShootingStar:
    lda #$08
    jsr Rng_Below
    cmp #$00
    bne @frameLoop
    lda #$7E
    ldx #$6014
    jsr Task_Spawn
    bra @frameLoop
@unreachedExit:
    pla
    pla
    plp
    pld
    rts

; Picture task set-up: output tile area and tilemap (Pic_InitOutput), Huffman tree
; memory, colour lookup (Pic_InitColours) and the quantisation table.
Pic_BeginDecode:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Pic_InitOutput
    jsr Huff_AllocTree
    jsr Pic_InitColours
    jsr Pic_CopyQuantTable
    plp
    pld
    rts

; Picture task clean-up, the reverse of Pic_BeginDecode.
Pic_EndDecode:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Pic_EndQuantTable
    jsr Pic_FreeColours
    jsr Huff_FreeTree
    jsr Pic_FreeOutput
    plp
    pld
    rts

; Exit routine of the picture task (record 7E:5F12): waits one frame, Pic_EndDecode. RTL.
Pic_TaskExit:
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
    ldx #$0001
    jsr Task_WaitMessage
    jsr Pic_EndDecode
    plb
    plp
    pld
    rtl

; Main of the picture task: builds the Huffman tree from Gfx_TitlePictureStream, opens the
; bit stream after it (state at X = $80), reads the 232-colour palette, builds the
; nearest-colour lookup and uploads the palette, tells its creator (message type 2) and
; waits for the reply, decodes the picture (Pic_Decode), reports again (type 4), waits for
; the reply and cleans up. RTL.
Pic_TaskMain:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0005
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
    jsr Task_GetParentId
    sta z:$03
    jsr Pic_BeginDecode
    ldx #.loword(Gfx_TitlePictureStream)
    lda #^Gfx_TitlePictureStream
    jsr Huff_BuildTree
    sta z:$04
    xba
    and #$00FF
    inc a
    sta z:$01
    asl a
    clc
    adc z:$01
    clc
    adc #.loword(Gfx_TitlePictureStream)
    tay
    lda #^Gfx_TitlePictureStream
    ldx #$0080
    jsr Huff_InitStream
    ldy #$00E8
    jsr Pic_ReadPalette
    jsr Pic_BuildLookup
    jsr Pic_UploadPalette
    jsr Msg_Alloc
    lda #$0002
    sta a:MsgRecord::payload,x
    lda z:$03
    jsr Msg_Send
    jsr Msg_Receive
    jsr Msg_Free
    lda z:$03
    ldx #$0080
    jsr Pic_Decode
    jsr Msg_Alloc
    lda #$0004
    sta a:MsgRecord::payload,x
    lda z:$03
    jsr Msg_Send
    jsr Msg_Receive
    jsr Msg_Free
    jsr Pic_EndDecode
    plb
    tsc
    clc
    adc #$0005
    tcs
    plp
    pld
    rtl

; In: X = tilemap. Copies $C0 bytes from 7E:5000 into the tilemap, allocates 8
; palettes and loads the last one from 7E:5140. Called by Title_LoadGraphics.
Title_InitTilemapAndPalettes:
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
    ldy #$00C0
    phy
    lda #$7E
    pha
    ldy #$5000
    phy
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
    lda #$08
    sta z:$01
@paletteLoop:
    lda #$08
    jsr Pal_Alloc
    dec z:$01
    bne @paletteLoop
    phx
    lda #$7E
    ldy #$5140
    xba
    lda #$87
    jsr Pal_Load
    plx
    jsr Pal_Upload
    plb
    pla
    pla
    plp
    pld
    rts

; In: X = address in bank $7F. Copies the $100 bytes at 7E:50C0 there (the bottom rows of
; the picture's tilemap).
Pic_CopyTilemapRows:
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
    ldy #$0100
    phy
    lda #$7E
    pha
    ldy #$50C0
    phy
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
    plb
    pla
    pla
    plp
    pld
    rts

; Positions the group's 9 sprite objects: frame (z:$01) selects a 9-entry list of 2-byte
; pieces at 7E:5F26 (6-bit y/x offsets plus flip bits, XORed with z:$00) added to the
; group's y (z:$07) and x (z:$0A). Runs on the Flyer task's direct page (Task_SetDirectPage).
Flyer_PlaceObjects:
    php
    rep #$20
    .a16
    lda z:$01
    and #$00FF
    asl a
    tax
    lda f:$7E5F26,x
    tay
    .i16
    ldx #$0000
    lda #$0009
    sta z:$20
@pieceLoop:
    stx z:$22
    lda z:$0C,x
    tyx
    tay
    lda f:$7E5F26,x
    and #$003F
    clc
    adc z:$07
    sta a:SprObject::yPos,y
    sep #$20
    .a8
    lda f:$7E5F26,x
    inx
    eor f:$7E5F26,x
    eor z:$00
    and #$C0
    sta a:SprObject::flags,y
    rep #$20
    .a16
    lda f:$7E5F26,x
    inx
    and #$003F
    clc
    adc z:$0A
    sta a:SprObject::xPos,y
    phx
    tyx
    jsr Spr_Update
    ply
    ldx z:$22
    inx
    inx
    dec z:$20
    bne @pieceLoop
    plp
    rts

; Frees the group's 9 sprite objects (z:$0C-$1D of the Flyer task's direct page).
Flyer_FreeObjects:
    php
    sep #$20
    .a8
    .i16
    ldy #$0000
    lda #$09
    sta z:$01
@freeLoop:
    phy
    ldx z:$0C,y
    jsr Spr_Free
    ply
    iny
    iny
    dec z:$01
    bne @freeLoop
    plp
    rts

; Creates the 9 sprite objects of a group (type 1, palette 7, tiles $F2-$F0 then $BF-$BA)
; and starts it right of the screen (x $100, y $20-$5F) with a random velocity: y -0.5..0,
; x -4..-2 pixels per frame (8.8 fixed point in z:$02-$03 and z:$04-$05). D = task page.
Flyer_Init:
    php
    sep #$20
    .a8
    .i16
    ldy #$0012
    lda #$09
    sta z:$20
    lda #$F3
    sta z:$22
@objectLoop:
    phy
    lda #$01
    jsr Spr_Alloc
    lda z:$22
    dec a
    sta a:SprObject::tile,x
    cmp #$F0
    bne @storeTile
    lda #$C0
@storeTile:
    sta z:$22
    lda #$07
    sta a:SprObject::palette,x
    ply
    dey
    dey
    stx z:$0C,y
    dec z:$20
    bne @objectLoop
    stz z:$06
    stz z:$09
    stz z:$00
    stz z:$01
    lda #$80
    jsr Rng_Below
    ora #$80
    sta z:$02
    lda #$FF
    sta z:$03
    lda #$00
    jsr Rng_Below
    sta z:$04
    lda #$02
    jsr Rng_Below
    clc
    adc #$FC
    sta z:$05
    lda #$40
    jsr Rng_Below
    rep #$20
    .a16
    and #$00FF
    clc
    adc #$0020
    sta z:$07
    lda #$0100
    sta z:$0A
    plp
    rts

; Places the group, then moves it by its velocity: y (24-bit at z:$06-$08) += z:$02-$03,
; x (z:$09-$0B) += z:$04-$05, both sign-extended. D = the Flyer task's page.
Flyer_Move:
    php
    sep #$20
    .a8
    jsr Flyer_PlaceObjects
    lda z:$02
    clc
    adc z:$06
    sta z:$06
    lda z:$03
    adc z:$07
    sta z:$07
    lda z:$03
    and #$80
    beq @addYPosHigh
    lda #$FF
@addYPosHigh:
    adc z:$08
    sta z:$08
    lda z:$04
    clc
    adc z:$09
    sta z:$09
    lda z:$05
    adc z:$0A
    sta z:$0A
    lda z:$05
    and #$80
    beq @addXPosHigh
    lda #$FF
@addXPosHigh:
    adc z:$0B
    sta z:$0B
    plp
    rts

; Main of task record 7E:5F1C (ten at a time from Title_StartFlyers): on its own direct page,
; waits a random 0-255 frames, creates a 9-piece sprite group and moves it every other
; frame, stepping its frame 0-9 every 4 moves, until it is past the left edge (x < -$28);
; then frees it and sends its creator a message. RTL.
Flyer_TaskMain:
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
    jsr Task_SetDirectPage
    lda #$0000
    jsr Rng_Below
    tax
    jsr Task_WaitMessage
    jsr Flyer_Init
    stz z:$1E
@moveLoop:
    jsr Flyer_Move
    ldx #$0002
    jsr Task_WaitMessage
    lda z:$1E
    inc a
    sta z:$1E
    and #$0003
    bne @checkAbove
    sep #$20
    .a8
    lda z:$01
    inc a
    cmp #$0A
    bcc @storeFrame
    lda #$00
@storeFrame:
    sta z:$01
    rep #$20
    .a16
@checkAbove:
    lda z:$0A
    clc
    adc #$0028
    and #$8000
    beq @moveLoop
    jsr Flyer_FreeObjects
    jsr Task_GetParentId
    pha
    jsr Msg_Alloc
    pla
    jsr Msg_Send
    plb
    plp
    pld
    rtl

; Exit routine of task 7E:5F1C: frees the sprite group. RTL.
Flyer_TaskExit:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Task_SetDirectPage
    jsr Flyer_FreeObjects
    plp
    pld
    rtl

; Copies the 64-byte quantisation table from 7E:5FCA to picQuantTable (DB = 0 inside) and
; clears the byte after it, the terminator Pic_Dequantise stops at.
Pic_CopyQuantTable:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    ldx #$0040
    phx
    lda #$7E
    pha
    ldx #$5FCA
    phx
    lda #$00
    pha
    ldx #$1D00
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
    stz a:picQuantTable+64
    plb
    plp
    pld
    rts

; Pushes the data bank, sets it to 0 and pulls the old one again: no net effect.
Pic_EndQuantTable:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    plb
    plp
    pld
    rts

; Reads 64 values with Huff_ReadValue in zigzag order into the block (16-bit words at D);
; the first is a DC delta added to A. In: A (16-bit) = previous DC value, X = bit stream,
; D = block. Out: A = this block's DC value. No frame of its own.
Pic_ReadCoefficients:
    sta z:$00
    jsr Huff_ReadValue
    clc
    adc z:$00
    sta z:$00
    jsr Huff_ReadValue
    sta z:$02
    jsr Huff_ReadValue
    sta z:$10
    jsr Huff_ReadValue
    sta z:$20
    jsr Huff_ReadValue
    sta z:$12
    jsr Huff_ReadValue
    sta z:$04
    jsr Huff_ReadValue
    sta z:$06
    jsr Huff_ReadValue
    sta z:$14
    jsr Huff_ReadValue
    sta z:$22
    jsr Huff_ReadValue
    sta z:$30
    jsr Huff_ReadValue
    sta z:$40
    jsr Huff_ReadValue
    sta z:$32
    jsr Huff_ReadValue
    sta z:$24
    jsr Huff_ReadValue
    sta z:$16
    jsr Huff_ReadValue
    sta z:$08
    jsr Huff_ReadValue
    sta z:$0A
    jsr Huff_ReadValue
    sta z:$18
    jsr Huff_ReadValue
    sta z:$26
    jsr Huff_ReadValue
    sta z:$34
    jsr Huff_ReadValue
    sta z:$42
    jsr Huff_ReadValue
    sta z:$50
    jsr Huff_ReadValue
    sta z:$60
    jsr Huff_ReadValue
    sta z:$52
    jsr Huff_ReadValue
    sta z:$44
    jsr Huff_ReadValue
    sta z:$36
    jsr Huff_ReadValue
    sta z:$28
    jsr Huff_ReadValue
    sta z:$1A
    jsr Huff_ReadValue
    sta z:$0C
    jsr Huff_ReadValue
    sta z:$0E
    jsr Huff_ReadValue
    sta z:$1C
    jsr Huff_ReadValue
    sta z:$2A
    jsr Huff_ReadValue
    sta z:$38
    jsr Huff_ReadValue
    sta z:$46
    jsr Huff_ReadValue
    sta z:$54
    jsr Huff_ReadValue
    sta z:$62
    jsr Huff_ReadValue
    sta z:$70
    jsr Huff_ReadValue
    sta z:$72
    jsr Huff_ReadValue
    sta z:$64
    jsr Huff_ReadValue
    sta z:$56
    jsr Huff_ReadValue
    sta z:$48
    jsr Huff_ReadValue
    sta z:$3A
    jsr Huff_ReadValue
    sta z:$2C
    jsr Huff_ReadValue
    sta z:$1E
    jsr Huff_ReadValue
    sta z:$2E
    jsr Huff_ReadValue
    sta z:$3C
    jsr Huff_ReadValue
    sta z:$4A
    jsr Huff_ReadValue
    sta z:$58
    jsr Huff_ReadValue
    sta z:$66
    jsr Huff_ReadValue
    sta z:$74
    jsr Huff_ReadValue
    sta z:$76
    jsr Huff_ReadValue
    sta z:$68
    jsr Huff_ReadValue
    sta z:$5A
    jsr Huff_ReadValue
    sta z:$4C
    jsr Huff_ReadValue
    sta z:$3E
    jsr Huff_ReadValue
    sta z:$4E
    jsr Huff_ReadValue
    sta z:$5C
    jsr Huff_ReadValue
    sta z:$6A
    jsr Huff_ReadValue
    sta z:$78
    jsr Huff_ReadValue
    sta z:$7A
    jsr Huff_ReadValue
    sta z:$6C
    jsr Huff_ReadValue
    sta z:$5E
    jsr Huff_ReadValue
    sta z:$6E
    jsr Huff_ReadValue
    sta z:$7C
    jsr Huff_ReadValue
    sta z:$7E
    lda z:$00
    rts

; Multiplies every word of the block at D by the quantisation byte at its position
; (picQuantTable, up to its 0 terminator) with the PPU multiplier (M7A x M7B). DB = 0.
Pic_Dequantise:
    phd
    tdc
    sec
    .a16
    sbc #$2100
    tax
    .i16
    ldy #$1D00
    lda #$2100
    tcd
    sep #$20
    .a8
@valueLoop:
    lda a:$0000,y
    beq @tableEnd
    iny
    sta z:<M7A
    lda #$00
    sta z:<M7A
    lda z:<INIDISP,x
    sta z:<M7B
    sta z:<M7B
    lda z:<MPYL
    sta z:<INIDISP,x
    inx
    lda z:<MPYM
    sta z:<INIDISP,x
    inx
    bra @valueLoop
@tableEnd:
    pld
    rts

; 8x8 inverse Walsh-Hadamard transform of the block at D (page-aligned), in place: columns
; into $80-$FF of the page as scratch, then rows back, rounded (+4) and divided by 8.
Pic_InverseTransform:
    rep #$20
    .a16
    .i16
    ldx #$0000
@columnLoop:
    lda z:$00
    clc
    adc z:$10
    clc
    adc z:$20
    clc
    adc z:$30
    clc
    adc z:$40
    clc
    adc z:$50
    clc
    adc z:$60
    clc
    adc z:$70
    sta z:$80,x
    lda z:$00
    clc
    adc z:$10
    clc
    adc z:$20
    clc
    adc z:$30
    sec
    sbc z:$40
    sec
    sbc z:$50
    sec
    sbc z:$60
    sec
    sbc z:$70
    sta z:$82,x
    lda z:$00
    clc
    adc z:$10
    sec
    sbc z:$20
    sec
    sbc z:$30
    sec
    sbc z:$40
    sec
    sbc z:$50
    clc
    adc z:$60
    clc
    adc z:$70
    sta z:$84,x
    lda z:$00
    clc
    adc z:$10
    sec
    sbc z:$20
    sec
    sbc z:$30
    clc
    adc z:$40
    clc
    adc z:$50
    sec
    sbc z:$60
    sec
    sbc z:$70
    sta z:$86,x
    lda z:$00
    sec
    sbc z:$10
    sec
    sbc z:$20
    clc
    adc z:$30
    clc
    adc z:$40
    sec
    sbc z:$50
    sec
    sbc z:$60
    clc
    adc z:$70
    sta z:$88,x
    lda z:$00
    sec
    sbc z:$10
    sec
    sbc z:$20
    clc
    adc z:$30
    sec
    sbc z:$40
    clc
    adc z:$50
    clc
    adc z:$60
    sec
    sbc z:$70
    sta z:$8A,x
    lda z:$00
    sec
    sbc z:$10
    clc
    adc z:$20
    sec
    sbc z:$30
    sec
    sbc z:$40
    clc
    adc z:$50
    sec
    sbc z:$60
    clc
    adc z:$70
    sta z:$8C,x
    lda z:$00
    sec
    sbc z:$10
    clc
    adc z:$20
    sec
    sbc z:$30
    clc
    adc z:$40
    sec
    sbc z:$50
    clc
    adc z:$60
    sec
    sbc z:$70
    sta z:$8E,x
    txa
    clc
    adc #$000E
    tax
    tdc
    inc a
    inc a
    tcd
    and #$000F
    beq @rowPass
    jmp @columnLoop
@rowPass:
    tdc
    and #$FF00
    tcd
    ldx #$0000
@rowLoop:
    lda #$0004
    clc
    adc z:$80
    clc
    adc z:$90
    clc
    adc z:$A0
    clc
    adc z:$B0
    clc
    adc z:$C0
    clc
    adc z:$D0
    clc
    adc z:$E0
    clc
    adc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @storePixel0
    ora #$F000
@storePixel0:
    sta z:$00,x
    lda #$0004
    clc
    adc z:$80
    clc
    adc z:$90
    clc
    adc z:$A0
    clc
    adc z:$B0
    sec
    sbc z:$C0
    sec
    sbc z:$D0
    sec
    sbc z:$E0
    sec
    sbc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @storePixel1
    ora #$F000
@storePixel1:
    sta z:$02,x
    lda #$0004
    clc
    adc z:$80
    clc
    adc z:$90
    sec
    sbc z:$A0
    sec
    sbc z:$B0
    sec
    sbc z:$C0
    sec
    sbc z:$D0
    clc
    adc z:$E0
    clc
    adc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @storePixel2
    ora #$F000
@storePixel2:
    sta z:$04,x
    lda #$0004
    clc
    adc z:$80
    clc
    adc z:$90
    sec
    sbc z:$A0
    sec
    sbc z:$B0
    clc
    adc z:$C0
    clc
    adc z:$D0
    sec
    sbc z:$E0
    sec
    sbc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @storePixel3
    ora #$F000
@storePixel3:
    sta z:$06,x
    lda #$0004
    clc
    adc z:$80
    sec
    sbc z:$90
    sec
    sbc z:$A0
    clc
    adc z:$B0
    clc
    adc z:$C0
    sec
    sbc z:$D0
    sec
    sbc z:$E0
    clc
    adc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @storePixel4
    ora #$F000
@storePixel4:
    sta z:$08,x
    lda #$0004
    clc
    adc z:$80
    sec
    sbc z:$90
    sec
    sbc z:$A0
    clc
    adc z:$B0
    sec
    sbc z:$C0
    clc
    adc z:$D0
    clc
    adc z:$E0
    sec
    sbc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @storePixel5
    ora #$F000
@storePixel5:
    sta z:$0A,x
    lda #$0004
    clc
    adc z:$80
    sec
    sbc z:$90
    clc
    adc z:$A0
    sec
    sbc z:$B0
    sec
    sbc z:$C0
    clc
    adc z:$D0
    sec
    sbc z:$E0
    clc
    adc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @storePixel6
    ora #$F000
@storePixel6:
    sta z:$0C,x
    lda #$0004
    clc
    adc z:$80
    sec
    sbc z:$90
    clc
    adc z:$A0
    sec
    sbc z:$B0
    clc
    adc z:$C0
    sec
    sbc z:$D0
    clc
    adc z:$E0
    sec
    sbc z:$F0
    lsr a
    lsr a
    lsr a
    bit #$1000
    beq @storePixel7
    ora #$F000
@storePixel7:
    sta z:$0E,x
    txa
    clc
    adc #$000E
    tax
    tdc
    inc a
    inc a
    tcd
    and #$000F
    beq @done
    jmp @rowLoop
@done:
    rts

; In: X = previous DC value, D = block. Reads, dequantises and transforms one block.
; Out: X = the block's DC value (the next block's base).
Pic_DecodeBlock:
    txa
    ldx a:picBitReader
    jsr Pic_ReadCoefficients
    pha
    jsr Pic_Dequantise
    jsr Pic_InverseTransform
    plx
    rts

; Maps the 64 pixels (4 bytes each) of a converted block to palette numbers (Pic_MapColour),
; storing them over the start of the buffer, turns the 8x8 numbers into an 8bpp tile at
; buffer + $C0 and uploads it (Pic_UploadBlockTiles). In: X = buffer (a luminance block).
Pic_EmitBlockTiles:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$000B
    tcd
    tcs
    sep #$20
    .a8
    stx z:$02
    txy
    lda #$40
    sta z:$01
@mapLoop:
    phx
    phy
    jsr Pic_MapColour
    ply
    plx
    sta a:$0000,y
    clc
    rep #$20
    .a16
    txa
    adc #$0004
    tax
    sep #$20
    .a8
    iny
    dec z:$01
    bne @mapLoop
    ldx z:$02
    txy
    lda #$08
    sta z:$09
@rowLoop:
    stx z:$04
    sty z:$06
    lda #$04
    sta z:$08
@planePairLoop:
    ldx z:$04
    lda #$08
    sta z:$0A
@lowPlaneLoop:
    lsr a:$0000,x
    rol a
    inx
    dec z:$0A
    bne @lowPlaneLoop
    sta a:$00C0,y
    iny
    ldx z:$04
    lda #$08
    sta z:$0A
@highPlaneLoop:
    lsr a:$0000,x
    rol a
    inx
    dec z:$0A
    bne @highPlaneLoop
    sta a:$00C0,y
    clc
    rep #$20
    .a16
    tya
    adc #$000F
    tay
    sep #$20
    .a8
    dec z:$08
    bne @planePairLoop
    rep #$20
    .a16
    lda z:$04
    clc
    adc #$0008
    tax
    ldy z:$06
    iny
    iny
    sep #$20
    .a8
    dec z:$09
    bne @rowLoop
    lda z:$02
    clc
    adc #$C0
    tax
    lda #$00
    jsr Pic_UploadBlockTiles
    rep #$20
    .a16
    tsc
    clc
    adc #$000B
    tcs
    plp
    pld
    rts

; Decodes one macroblock: four luminance blocks into 00:1600-19FF (DC chain picDcLuma) and
; the two colour blocks picBlockCb and picBlockCr (DC chains picDcCb, picDcCr). DB = 0.
Pic_DecodeMacroblock:
    phd
    .a16
    lda #$1600
    tcd
    ldx a:picDcLuma
    jsr Pic_DecodeBlock
    lda #$1700
    tcd
    jsr Pic_DecodeBlock
    lda #$1800
    tcd
    jsr Pic_DecodeBlock
    lda #$1900
    tcd
    jsr Pic_DecodeBlock
    stx a:picDcLuma
    lda #$1A00
    tcd
    ldx a:picDcCb
    jsr Pic_DecodeBlock
    stx a:picDcCb
    lda #$1B00
    tcd
    ldx a:picDcCr
    jsr Pic_DecodeBlock
    stx a:picDcCr
    pld
    rts

; Turns the two colour blocks into the 64 per-2x2-pixel offsets of picColourOffsets (4 bytes
; each): red = Cr/2, green = -(Cr/4 + Cb/8), blue = Cb/2. DB = 0.
Pic_ComputeColourOffsets:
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
    ldy #$0000
    tyx
    lda #$0040
    sta z:$01
@pixelLoop:
    lda a:picBlockCr,x
    lsr a
    sta a:picColourOffsets,y
    lsr a
    sta z:$03
    lda a:picBlockCb,x
    lsr a
    lsr a
    lsr a
    clc
    adc z:$03
    eor #$FFFF
    inc a
    sta a:picColourOffsets+1,y
    lda a:picBlockCb,x
    lsr a
    sta a:picColourOffsets+2,y
    inx
    inx
    iny
    iny
    iny
    iny
    dec z:$01
    bne @pixelLoop
    sep #$20
    .a8
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Converts a luminance block in place into 64 pixels of 4 bytes: luminance/4 plus the colour
; offsets of its quadrant; when a sum leaves 0-$3F all three components are shifted by the
; excess, then halved to 0-31. Then emits the 8x8 tile (Pic_EmitBlockTiles).
; In: X = luminance block, Y = its quadrant in picColourOffsets (only the low byte + $70 is used).
Pic_ConvertBlockPixels:
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$000B
    tcd
    tcs
    sep #$20
    .a8
    stx z:$06
    sty z:$08
    ldy #$0100
    lda z:$08
    clc
    adc #$70
    sta z:$08
    lda #$04
    sta z:$01
@blockRowLoop:
    lda #$02
    sta z:$02
@blockHalfLoop:
    lda #$04
    sta z:$03
@rowLoop:
    lda #$02
    sta z:$04
@pixelLoop:
    rep #$20
    .a16
    lda a:$007E,x
    dex
    dex
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:$0A
    stz z:$0B
    lda #$03
    sta z:$05
    dec z:$08
    dey
@componentLoop:
    dec z:$08
    lda ($08)
    clc
    adc z:$0A
    dey
    sta ($06),y
    bit #$80
    beq @checkHigh
    cmp z:$0B
    bmi @lessThanExtreme
    bvc @checkHigh
    bra @newMinimum
@lessThanExtreme:
    bvs @checkHigh
@newMinimum:
    sta z:$0B
@checkHigh:
    cmp #$3F
    beq @nextComponent
    bmi @belowMax
    bvs @nextComponent
    bra @overMax
@belowMax:
    bvc @nextComponent
@overMax:
    cmp z:$0B
    beq @nextComponent
    bmi @lessThanMaximum
    bvs @nextComponent
    bra @newMaximum
@lessThanMaximum:
    bvc @nextComponent
@newMaximum:
    sta z:$0B
@nextComponent:
    dec z:$05
    bne @componentLoop
    iny
    iny
    iny
    lda #$03
    sta z:$05
    lda z:$0B
    beq @halveLoop
    cmp #$3F
    bmi @extremeBelowMax
    bvs @raiseLoop
    bra @pullDown
@extremeBelowMax:
    bvc @raiseLoop
@pullDown:
    sec
    sbc #$3F
    sta z:$0B
@pullDownLoop:
    dey
    lda ($06),y
    cmp #$3F
    beq @addExcess
    bmi @componentBelowMax
    bvs @addExcess
    bra @subtractExcess
@componentBelowMax:
    bvc @addExcess
@subtractExcess:
    sec
    sbc z:$0B
    bra @storeHalved
@addExcess:
    clc
    adc z:$0B
    cmp #$3F
    beq @storeHalved
    bmi @sumBelowMax
    bvs @storeHalved
    bra @clampHigh
@sumBelowMax:
    bvc @storeHalved
@clampHigh:
    lda #$3F
@storeHalved:
    lsr a
    sta ($06),y
    dec z:$05
    bne @pullDownLoop
    bra @nextPixel
@raiseLoop:
    dey
    lda ($06),y
    cmp #$00
    bmi @componentNegative
    bvc @addShortfall
    bra @subtractShortfall
@componentNegative:
    bvs @addShortfall
@subtractShortfall:
    sec
    sbc z:$0B
    bra @storeRaised
@addShortfall:
    clc
    adc z:$0B
    cmp #$00
    bmi @sumNegative
    bvc @storeRaised
    bra @clampLow
@sumNegative:
    bvs @storeRaised
@clampLow:
    lda #$00
@storeRaised:
    lsr a
    sta ($06),y
    dec z:$05
    bne @raiseLoop
    bra @nextPixel
@halveLoop:
    dey
    lda ($06),y
    lsr a
    sta ($06),y
    dec z:$05
    bne @halveLoop
@nextPixel:
    lda z:$08
    clc
    adc #$04
    sta z:$08
    dec z:$04
    beq @pixelsDone
    jmp @pixelLoop
@pixelsDone:
    sec
    sbc #$04
    sta z:$08
    dec z:$03
    beq @rowsDone
    jmp @rowLoop
@rowsDone:
    clc
    adc #$10
    sta z:$08
    dec z:$02
    beq @halvesDone
    jmp @blockHalfLoop
@halvesDone:
    sec
    sbc #$20
    sta z:$08
    dec z:$01
    beq @emitTiles
    jmp @blockRowLoop
@emitTiles:
    ldx z:$06
    jsr Pic_EmitBlockTiles
    rep #$20
    .a16
    tsc
    clc
    adc #$000B
    tcs
    plp
    pld
    rts

; Converts the decoded macroblock: colour offsets (Pic_ComputeColourOffsets), then each of the
; four luminance blocks with its quadrant of picColourOffsets into pixels and tiles
; (Pic_ConvertBlockPixels).
Pic_ConvertMacroblock:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Pic_ComputeColourOffsets
    ldx #$1600
    ldy #$1C00
    jsr Pic_ConvertBlockPixels
    ldx #$1700
    ldy #$1C80
    jsr Pic_ConvertBlockPixels
    ldx #$1800
    ldy #$1C90
    jsr Pic_ConvertBlockPixels
    ldx #$1900
    ldy #$1C10
    jsr Pic_ConvertBlockPixels
    plp
    pld
    rts
