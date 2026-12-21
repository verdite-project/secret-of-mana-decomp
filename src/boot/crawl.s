; boot/crawl.s
; 7E:87DF-7E:8F08
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export View_Init, Title_DrawRegionMessage, Title_DrawPauseMarker

; Stores the view parameters and allocates a 32-byte view block. In: A = two signed bytes
; (low -> 7F:0020/21, high -> 7F:001E/1F, sign-extended), X -> 7F:0024, Y -> 7F:0022; clears
; 7F:0026 and 7F:0034 and keeps the block (Mem_Alloc) in viewBufferPtr. Called with A = 0,
; X = $100, Y = $E0 (screen size) by both sequences; nothing in the program reads these.
View_Init:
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
    sta a:.loword(viewArgLowUnread)
    stz a:.loword(viewArgLowUnread+1)
    and #$80
    beq @storeSecond
    dec a:.loword(viewArgLowUnread+1)
@storeSecond:
    xba
    sta a:.loword(viewArgHighUnread)
    stz a:.loword(viewArgHighUnread+1)
    and #$80
    beq @storeSize
    dec a:.loword(viewArgHighUnread+1)
@storeSize:
    stx a:.loword(viewArgXUnread)
    sty a:.loword(viewArgYUnread)
    stz a:.loword(viewClearedByte)
    stz a:.loword(viewClearedByte2)
    ldx #$0020
    jsr Mem_Alloc
    stx a:.loword(viewBufferPtr)
    plb
    plp
    pld
    rts

; Writes one line of text from the string list titleCrawlStrings into a tilemap row: the
; first byte is the indent, then characters (space -> tile $60) up to a 0, then
; blanks to 32 tiles; low bytes only (Y += 2 per tile).
; In: X = offset in the list, Y = row address. Out: X = offset of the next line,
; 0 when the list has ended (first byte 0). Locals live in the pushed X.
Title_DrawTextLine:
@indentLeft = $01
@column = $02                           ; tiles written; padded to 32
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
    lda f:titleCrawlStrings,x
    beq @listEnded
    sta z:@indentLeft
    sta z:@column
    lda #$60
@indentLoop:
    sta a:$0000,y
    iny
    iny
    dec z:@indentLeft
    bne @indentLoop
@charLoop:
    inx
    lda f:titleCrawlStrings,x
    beq @lineEnded
    cmp #$20
    bne @putChar
    lda #$60
@putChar:
    sta a:$0000,y
    iny
    iny
    inc z:@column
    bra @charLoop
@lineEnded:
    inx
@padLoop:
    lda z:@column
    cmp #$20
    bcs @return
    lda #$60
    sta a:$0000,y
    iny
    iny
    inc z:@column
    bra @padLoop
@listEnded:
    ldx #$0000
@return:
    pla
    pla
    plp
    pld
    rts

; Copies a 52-byte HDMA table from the data section to a new heap block and starts an
; HDMA channel writing it to CGDATA (mode 2). In: X = 7F variable pair to receive
; the block and the request, Y = source in bank 7E.
Crawl_StartColourHdma:
@slot = $01                             ; HdmaTableSlot (X at entry)
@table = $03                            ; Mem_Alloc block the table is copied to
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
    stx z:@slot
    ldx #$0034
    phx
    lda #$7E
    pha
    phy
    jsr Mem_Alloc
    stx z:@table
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
    lda #$05
    jsr Dma_AllocRequest
    rep #$20
    .a16
    lda z:@table
    sta a:DmaRequest::source,x
    ldy z:@slot
    sta a:HdmaTableSlot::table,y
    txa
    sta a:HdmaTableSlot::request,y
    sep #$20
    .a8
    lda #$7F
    sta a:DmaRequest::source+2,x
    lda #$22
    sta a:DmaRequest::bbad,x
    lda #$02
    sta a:DmaRequest::dmap,x
    jsr Dma_Submit
    rep #$20
    .a16
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Stops one HDMA table: frees its DMA request and its heap block.
; In: X = 7F variable pair (block, request). No frame.
Title_StopHdmaTable:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phx
    ldy a:HdmaTableSlot::request,x
    tyx
    jsr Dma_FreeRequest
    ply
    ldx a:HdmaTableSlot::table,y
    jsr Mem_Free
    plp
    pld
    rts

; Sets up the text crawl's raster effects: initialises crawlScrollTable and starts its HDMA to
; BG2VOFS, three CGDATA gradients (7E:5C93/5CC7/5CFB) with their CGADD table (7E:5C75) under
; SEI, heap copies of the TS (7E:5C64) and WH1 (7E:5C53) tables with their HDMAs, and queues
; WH0, WH1, CGWSEL, CGADSUB, TMW and W12SEL.
Crawl_StartHdma:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda #$78
    sta a:.loword(crawlScrollTable)
    lda #$1F
    sta a:.loword(crawlScrollTable+3)
    lda #$38
    sta a:.loword(crawlScrollTable+6)
    lda #$01
    sta a:.loword(crawlScrollTable+9)
    stz a:.loword(crawlScrollTable+12)
    rep #$20
    .a16
    stz a:.loword(crawlScrollTable+1)
    stz a:.loword(crawlScrollTable+4)
    stz a:.loword(crawlScrollFine)
    stz a:.loword(crawlScrollTable+10)
    lda #$0005
    jsr Dma_AllocRequest
    stx a:.loword(crawlScrollHdma)
    lda #$0056
    sta a:DmaRequest::source,x
    sep #$20
    .a8
    lda #$7F
    sta a:DmaRequest::source+2,x
    lda #$10
    sta a:DmaRequest::bbad,x
    lda #$02
    sta a:DmaRequest::dmap,x
    jsr Dma_Submit
    php
    sei
    ldy #$5CFB
    ldx #$004A
    jsr Crawl_StartColourHdma
    ldy #$5CC7
    ldx #$0046
    jsr Crawl_StartColourHdma
    ldy #$5C93
    ldx #$0042
    jsr Crawl_StartColourHdma
    lda #$05
    jsr Dma_AllocRequest
    stx a:.loword(titleCgaddHdma)
    rep #$20
    .a16
    lda #$5C75
    sta a:DmaRequest::source,x
    sep #$20
    .a8
    lda #$7E
    sta a:DmaRequest::source+2,x
    lda #$21
    sta a:DmaRequest::bbad,x
    lda #$00
    sta a:DmaRequest::dmap,x
    jsr Dma_Submit
    plp
    ldx #$0011
    phx
    lda #$7E
    pha
    ldy #$5C64
    phy
    jsr Mem_Alloc
    stx a:.loword(crawlSubScreenTable)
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
    lda #$05
    jsr Dma_AllocRequest
    stx a:.loword(crawlSubScreenHdma)
    rep #$20
    .a16
    lda a:.loword(crawlSubScreenTable)
    sta a:DmaRequest::source,x
    sep #$20
    .a8
    lda #$7F
    sta a:DmaRequest::source+2,x
    lda #$2D
    sta a:DmaRequest::bbad,x
    lda #$00
    sta a:DmaRequest::dmap,x
    jsr Dma_Submit
    ldx #$0011
    phx
    lda #$7E
    pha
    ldy #$5C53
    phy
    jsr Mem_Alloc
    stx a:.loword(crawlWindowTable)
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
    lda #$05
    jsr Dma_AllocRequest
    stx a:.loword(crawlWindowHdma)
    rep #$20
    .a16
    lda a:.loword(crawlWindowTable)
    sta a:DmaRequest::source,x
    sep #$20
    .a8
    lda #$7F
    sta a:DmaRequest::source+2,x
    lda #$27
    sta a:DmaRequest::bbad,x
    lda #$00
    sta a:DmaRequest::dmap,x
    jsr Dma_Submit
    lda #<WH0
    jsr Ppu_BeginWrite
    lda #$00
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #<WH1
    jsr Ppu_BeginWrite
    lda #$FF
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #<CGWSEL
    jsr Ppu_BeginWrite
    lda #$02
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #<CGADSUB
    jsr Ppu_BeginWrite
    lda #$31
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #<TMW
    jsr Ppu_BeginWrite
    lda #$02
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #<W12SEL
    jsr Ppu_BeginWrite
    lda #$30
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    plp
    pld
    rts

; As Crawl_StartColourHdma for a 13-byte table (the captions).
Caption_StartColourHdma:
@slot = $01                             ; HdmaTableSlot (X at entry)
@table = $03                            ; Mem_Alloc block the table is copied to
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
    stx z:@slot
    ldx #$000D
    phx
    lda #$7E
    pha
    phy
    jsr Mem_Alloc
    stx z:@table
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
    lda #$05
    jsr Dma_AllocRequest
    rep #$20
    .a16
    lda z:@table
    sta a:DmaRequest::source,x
    ldy z:@slot
    sta a:HdmaTableSlot::table,y
    txa
    sta a:HdmaTableSlot::request,y
    sep #$20
    .a8
    lda #$7F
    sta a:DmaRequest::source+2,x
    lda #$22
    sta a:DmaRequest::bbad,x
    lda #$02
    sta a:DmaRequest::dmap,x
    jsr Dma_Submit
    rep #$20
    .a16
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Sets up the captions' CGDATA gradients (7E:5D6C/5D79/5D86) and CGADD table
; (7E:5D63), with interrupts disabled.
Caption_StartHdma:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    php
    sei
    ldy #$5D86
    ldx #$004A
    jsr Caption_StartColourHdma
    ldy #$5D79
    ldx #$0046
    jsr Caption_StartColourHdma
    ldy #$5D6C
    ldx #$0042
    jsr Caption_StartColourHdma
    lda #$05
    jsr Dma_AllocRequest
    stx a:.loword(titleCgaddHdma)
    rep #$20
    .a16
    lda #$5D63
    sta a:DmaRequest::source,x
    sep #$20
    .a8
    lda #$7E
    sta a:DmaRequest::source+2,x
    lda #$21
    sta a:DmaRequest::bbad,x
    lda #$00
    sta a:DmaRequest::dmap,x
    jsr Dma_Submit
    plp
    plp
    pld
    rts

; Waits X frames (Task_WaitMessage); first waits while bit 6 of the controller
; status (Joy_GetTapStatus) is set, which is the pause.
Title_WaitFramesWhilePaused:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phx
@waitUnpaused:
    jsr Joy_GetTapStatus
    and #$40
    bne @waitUnpaused
    plx
    jsr Task_WaitMessage
    plp
    pld
    rts

; Sets the colour of one crawl fade step: word +4 of each of the four titleGradientSlots
; tables from the step tables at 7E:5DA0/5DE0/5E20/5E60 (32 words each); a slot whose table
; is 0 (the fourth is never started) is skipped. In: X = step * 2. X preserved.
Crawl_SetColourStep:
@stepOffset = $01                       ; X at entry: step * 2
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    stx z:@stepOffset
    lda f:crawlFadeSteps,x
    ldx a:.loword(titleGradientSlots+HdmaTableSlot::table)
    beq @secondTable
    sta a:$0004,x
@secondTable:
    ldx z:@stepOffset
    lda f:crawlFadeSteps+64,x
    ldx a:.loword(titleGradientSlots+$4+HdmaTableSlot::table)
    beq @thirdTable
    sta a:$0004,x
@thirdTable:
    ldx z:@stepOffset
    lda f:crawlFadeSteps+128,x
    ldx a:.loword(titleGradientSlots+$8+HdmaTableSlot::table)
    beq @fourthTable
    sta a:$0004,x
@fourthTable:
    ldx z:@stepOffset
    lda f:crawlFadeSteps+192,x
    ldx a:.loword(titleGradientSlots+$C+HdmaTableSlot::table)
    beq @done
    sta a:$0004,x
@done:
    ldx z:@stepOffset
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; As Crawl_SetColourStep for the captions: word +7 of each gradient table, same step
; tables. In: X = step * 2. X preserved.
Caption_SetColourStep:
@stepOffset = $01                       ; X at entry: step * 2
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    stx z:@stepOffset
    lda f:crawlFadeSteps,x
    ldx a:.loword(titleGradientSlots+HdmaTableSlot::table)
    beq @secondTable
    sta a:$0007,x
@secondTable:
    ldx z:@stepOffset
    lda f:crawlFadeSteps+64,x
    ldx a:.loword(titleGradientSlots+$4+HdmaTableSlot::table)
    beq @thirdTable
    sta a:$0007,x
@thirdTable:
    ldx z:@stepOffset
    lda f:crawlFadeSteps+128,x
    ldx a:.loword(titleGradientSlots+$8+HdmaTableSlot::table)
    beq @fourthTable
    sta a:$0007,x
@fourthTable:
    ldx z:@stepOffset
    lda f:crawlFadeSteps+192,x
    ldx a:.loword(titleGradientSlots+$C+HdmaTableSlot::table)
    beq @done
    sta a:$0007,x
@done:
    ldx z:@stepOffset
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Scrolls the crawl by one text line (crawlLineCount += 1): crawlScrollFine from -8 up to 0,
; 8 frames a pixel. Lines $26-$2A instead draw string $1A0 into the row at X + $80 and fade
; every gradient in (Crawl_SetColourStep, 32 steps), or once faded in open the window and
; scroll normally; line $2B closes the window, fades out and draws string $19E.
; In: X = tilemap row buffer. All waits go through Title_WaitFramesWhilePaused.
Crawl_ScrollLine:
@stepsLeft = $01                        ; of the 32 fade steps
@rowBuffer = $03                        ; X at entry
@stepOffset = $05                       ; step * 2 for Crawl_SetColourStep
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
    stx z:@rowBuffer
    lda a:.loword(crawlLineCount)
    inc a
    sta a:.loword(crawlLineCount)
    cmp #$26
    bcc @normalLine
    cmp #$2B
    bcc @fadeInLines
    bne @normalLine
    jmp @lastLine
@openWindow:
    sep #$20
    ldx a:.loword(crawlWindowTable)
    lda #$FF
    sta a:$0003,x
    ldx a:.loword(crawlSubScreenTable)
    stz a:$0003,x
@normalLine:
    rep #$20
    .a16
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    lda #$FFF8
    sta a:.loword(crawlScrollFine)
@scrollLoop:
    ldx #$0008
    jsr Title_WaitFramesWhilePaused
    inc a:.loword(crawlScrollFine)
    bne @scrollLoop
    jmp @return
@fadeInLines:
    rep #$20
    ldx a:.loword(titleGradientSlots+$4+HdmaTableSlot::table)
    lda a:$0004,x
    cmp f:crawlFadeSteps+126
    beq @openWindow
    lda z:@rowBuffer
    clc
    adc #$0080
    tay
    ldx #$01A0
    jsr Title_DrawTextLine
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    lda #$FFF8
    sta a:.loword(crawlScrollFine)
    lda #$0020
    sta z:@stepsLeft
    stz z:@stepOffset
@fadeInLoop:
    ldx #$0002
    jsr Title_WaitFramesWhilePaused
    ldx z:@stepOffset
    jsr Crawl_SetColourStep
    inx
    inx
    stx z:@stepOffset
    lda z:@stepsLeft
    and #$0003
    dec a
    bne @nextFadeInStep
    inc a:.loword(crawlScrollFine)
@nextFadeInStep:
    dec z:@stepsLeft
    bne @fadeInLoop
    bra @return
@lastLine:
    ldx a:.loword(crawlWindowTable)
    stz a:$0003,x
    ldx a:.loword(crawlSubScreenTable)
    .a8
    lda #$02
    sta a:$0003,x
    rep #$20
    .a16
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    lda #$FFF8
    sta a:.loword(crawlScrollFine)
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    lda #$FFF8
    sta a:.loword(crawlScrollFine)
    lda #$0020
    sta z:@stepsLeft
    asl a
    sta z:@stepOffset
@fadeOutLoop:
    ldx #$0002
    jsr Title_WaitFramesWhilePaused
    ldx z:@stepOffset
    dex
    dex
    jsr Crawl_SetColourStep
    stx z:@stepOffset
    lda z:@stepsLeft
    and #$0003
    dec a
    bne @nextFadeOutStep
    inc a:.loword(crawlScrollFine)
@nextFadeOutStep:
    dec z:@stepsLeft
    bne @fadeOutLoop
    lda z:@rowBuffer
    clc
    adc #$0080
    tay
    ldx #$019E
    jsr Title_DrawTextLine
@return:
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Stops the crawl's HDMA channels (scroll, three gradients, CGADD, TS, WH1) and resets
; WH0, CGWSEL, CGADSUB, TMW and W12SEL. The heap copies crawlSubScreenTable and
; crawlWindowTable are not freed.
Crawl_StopHdma:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    ldx a:.loword(crawlScrollHdma)
    jsr Dma_FreeRequest
    ldx #.loword(titleGradientSlots+8)
    jsr Title_StopHdmaTable
    ldx #.loword(titleGradientSlots+4)
    jsr Title_StopHdmaTable
    ldx #.loword(titleGradientSlots)
    jsr Title_StopHdmaTable
    ldx a:.loword(titleCgaddHdma)
    jsr Dma_FreeRequest
    ldx a:.loword(crawlSubScreenHdma)
    jsr Dma_FreeRequest
    ldx a:.loword(crawlWindowHdma)
    jsr Dma_FreeRequest
    lda #<WH0
    jsr Ppu_BeginWrite
    lda #$00
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #<CGWSEL
    jsr Ppu_BeginWrite
    lda #$30
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #<CGADSUB
    jsr Ppu_BeginWrite
    lda #$00
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #<TMW
    jsr Ppu_BeginWrite
    lda #$00
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #<W12SEL
    jsr Ppu_BeginWrite
    lda #$00
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    plp
    pld
    rts

; Main routine of the text crawl task (descriptor 7E:5EA0). Reports to its creator
; (message type 1), receives the tilemap buffer in its first message, sets up the
; raster effects and scrolls in line after line until the string list ends, then
; stops them and reports again (type 2). Ends with RTL.
Crawl_TaskMain:
@parentTaskId = $01                     ; Task_GetParentId: receives the reports
@tilemap = $02                          ; buffer from the first message (payload + 1)
@stringOffset = $04                     ; next line of the string list (Title_DrawTextLine)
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
    stz a:.loword(crawlLineCount)
    jsr Task_GetParentId
    sta z:@parentTaskId
    jsr Msg_Alloc
    lda #$01
    sta a:MsgRecord::payload,x
    lda z:@parentTaskId
    jsr Msg_Send
    jsr Msg_Receive
    rep #$20
    .a16
    lda a:MsgRecord::payload+1,x
    sta z:@tilemap
    jsr Msg_Free
    jsr Crawl_StartHdma
    ldx #$0000
    stx z:@stringOffset
@lineLoop:
    lda z:@tilemap
    clc
    adc #$0480
    tay
    lda z:@tilemap
    clc
    adc #$04C0
    tax
    lda #$0200
    jsr Util_Copy
    ldx z:@tilemap
    jsr Tmap_Upload
    lda z:@tilemap
    clc
    adc #$0680
    tay
    ldx z:@stringOffset
    jsr Title_DrawTextLine
    stx z:@stringOffset
    ldx z:@tilemap
    jsr Crawl_ScrollLine
    lda z:@stringOffset
    bne @lineLoop
    ldx z:@tilemap
    jsr Tmap_Upload
    jsr Crawl_StopHdma
    jsr Msg_Alloc
    lda #$0002
    sta a:MsgRecord::payload,x
    lda z:@parentTaskId
    jsr Msg_Send
    tsc
    clc
    adc #$0005
    tcs
    plp
    pld
    rtl

; Exit routine of the text crawl task: stops the HDMA. Ends with RTS although Task_Resume
; enters exit routines with a far return address on the stack: the RTS still lands in
; Task_ReturnTrampoline, which is in this bank, and leaves the bank byte on the task stack.
Crawl_TaskExit:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    jsr Crawl_StopHdma
    plp
    pld
    rts

; Stops the captions' HDMA channels.
Caption_StopHdma:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    ldx #.loword(titleGradientSlots+8)
    jsr Title_StopHdmaTable
    ldx #.loword(titleGradientSlots+4)
    jsr Title_StopHdmaTable
    ldx #.loword(titleGradientSlots)
    jsr Title_StopHdmaTable
    ldx a:.loword(titleCgaddHdma)
    jsr Dma_FreeRequest
    plp
    pld
    rts

; Main routine of the caption task (descriptor 7E:5EAA). Like Crawl_TaskMain, but
; shows one line at a time from string $1BE on: fades it in over 31 steps, holds 240
; frames, fades out; ends with string $19E. Ends with RTL.
Caption_TaskMain:
@parentTaskId = $01                     ; Task_GetParentId: receives the reports
@tilemap = $02                          ; buffer from the first message (payload + 1)
@captionRow = $04                       ; tilemap + $440
@fadeStepsLeft = $06                    ; 31 down
@stringOffset = $08                     ; next line of the string list (Title_DrawTextLine)
    phd
    php
    rep #$30
    .a16
    .i16
    tsc
    sec
    sbc #$0009
    tcd
    tcs
    sep #$20
    .a8
    jsr Task_GetParentId
    sta z:@parentTaskId
    jsr Msg_Alloc
    lda #$01
    sta a:MsgRecord::payload,x
    lda z:@parentTaskId
    jsr Msg_Send
    jsr Msg_Receive
    rep #$20
    .a16
    lda a:MsgRecord::payload+1,x
    sta z:@tilemap
    clc
    adc #$0440
    sta z:@captionRow
    jsr Msg_Free
    ldx #$003C
    jsr Title_WaitFramesWhilePaused
    jsr Caption_StartHdma
    sep #$20
    .a8
    ldx #$01BE
    stx z:@stringOffset
@captionLoop:
    ldy z:@captionRow
    jsr Title_DrawTextLine
    cpx #$0000
    beq @finished
    stx z:@stringOffset
    ldx z:@tilemap
    jsr Tmap_Upload
    lda #$1F
    sta z:@fadeStepsLeft
@fadeInLoop:
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    lda #$20
    sec
    sbc z:@fadeStepsLeft
    asl a
    rep #$20
    .a16
    and #$00FF
    tax
    jsr Caption_SetColourStep
    sep #$20
    .a8
    dec z:@fadeStepsLeft
    bne @fadeInLoop
    ldx #$00F0
    jsr Title_WaitFramesWhilePaused
    lda #$1F
    sta z:@fadeStepsLeft
@fadeOutLoop:
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    lda z:@fadeStepsLeft
    dec a
    asl a
    rep #$20
    .a16
    and #$00FF
    tax
    jsr Caption_SetColourStep
    sep #$20
    .a8
    dec z:@fadeStepsLeft
    bne @fadeOutLoop
    ldx z:@stringOffset
    bne @captionLoop
@finished:
    ldx #$019E
    ldy z:@captionRow
    jsr Title_DrawTextLine
    ldx z:@tilemap
    jsr Tmap_Upload
    ldx #$0001
    jsr Title_WaitFramesWhilePaused
    jsr Caption_StopHdma
    jsr Msg_Alloc
    lda #$02
    sta a:MsgRecord::payload,x
    lda z:@parentTaskId
    jsr Msg_Send
    rep #$20
    .a16
    tsc
    clc
    adc #$0009
    tcs
    plp
    pld
    rtl

; Exit routine of the caption task: stops the HDMA (sets DB itself).
Caption_TaskExit:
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
    jsr Caption_StopHdma
    plb
    plp
    pld
    rtl

; Draws the 50 Hz warning: three text lines from string $215 on into tilemap rows 15, 17
; and 19 (offsets $3C0/$440/$4C0) of a buffer. In: X = buffer.
Title_DrawRegionMessage:
@buffer = $01                           ; X at entry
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
    txa
    sta z:@buffer
    clc
    adc #$03C0
    tay
    ldx #$0215
    jsr Title_DrawTextLine
    lda z:@buffer
    clc
    adc #$0440
    tay
    jsr Title_DrawTextLine
    lda z:@buffer
    clc
    adc #$04C0
    tay
    jsr Title_DrawTextLine
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Draws or clears the pause marker: string $1A2 (A low nonzero) or the blank line $19E
; into tilemap row 15 (offset $3C0) of a buffer. In: A = shown, X = buffer.
Title_DrawPauseMarker:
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
    txy
    ldx #$01A2
    and #$00FF
    bne @drawLine
    ldx #$019E
@drawLine:
    clc
    tya
    adc #$03C0
    tay
    jsr Title_DrawTextLine
    plb
    plp
    pld
    rts
