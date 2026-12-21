; boot/title.s
; 7E:CD50-7E:D5C4
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Title_ShowAdapterError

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
; titleTextPages + X, attribute titleTextAttribute. In: X = offset of the page in that table.
Title_DrawTextPage:
@tilesLeft = $01                        ; in the row
@rowsLeft = $02
@tileAttribute = $03                    ; titleTextAttribute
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
    sta z:@tileAttribute
    ldy a:.loword(titleTilemap)
    lda #$1D
    sta z:@rowsLeft
@rowLoop:
    lda #$20
    sta z:@tilesLeft
@tileLoop:
    lda f:titleTextPages,x
    inx
    sta a:$0000,y
    iny
    lda z:@tileAttribute
    sta a:$0000,y
    iny
    dec z:@tilesLeft
    bne @tileLoop
    dec z:@rowsLeft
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
; first tile (titleGraphicsVram), titlePalette (colours 1-14 from the 14 words at 7E:5120,
; Pal_Load spec $1D;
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
    lda #<TM
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    ora #$02
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #<BGMODE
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
; off above and below the band, on inside it (when the band starts at line 0 they stay on
; below it too), and queues the matching TM write; starts the
; HDMA channel (titleBandHdma) the first time. Out: X = top line, Y = bottom line.
Title_SetLayerBand:
@tableEntry = $01                       ; stack: Y: address of the HDMA table entry the deferred write fills
@topLine = $01
@bottomLine = $03
@bandHeight = $05                       ; X at entry
@linesInBand = $05                      ; bottomLine - topLine
@tmWrite = $07                          ; PpuWriteNode of the TM write (Ppu_BeginWrite $2C)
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
    stx z:@bandHeight
    sec
    sbc z:@bandHeight
    bcs @storeTop
    lda #$0000
@storeTop:
    lsr a
    sta z:@topLine
    tya
    clc
    adc z:@bandHeight
    cmp #$01C0
    bcc @storeBottom
    lda #$01BF
@storeBottom:
    lsr a
    sta z:@bottomLine
    sec
    sbc z:@topLine
    sta z:@linesInBand
    lda #<TM
    jsr Ppu_BeginWrite
    stx z:@tmWrite
    ldy a:.loword(titleBandHdmaTable)
    sep #$20
    .a8
    lda z:@topLine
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
    lda @tableEntry,s
    sta a:DeferNode::dest,x
    sep #$20
    .a8
    jsr Defer_Queue
    ldx z:@tmWrite
    ply
    iny
    iny
    lda z:@topLine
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
    lda @tableEntry,s
    sta a:DeferNode::dest,x
    sep #$20
    .a8
    jsr Defer_Queue
    ldx z:@tmWrite
    ply
    iny
    iny
    lda z:@bottomLine
    cmp #$DF
    bcc @bandLines
    lda z:@linesInBand
    beq @bandLines
    dec z:@linesInBand
    dec z:@bottomLine
    bra @bandLines
@noLinesAbove:
    lda a:PpuWriteNode::value,x
    ora #$11
    sta a:PpuWriteNode::value,x
@bandLines:
    lda z:@linesInBand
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
    lda @tableEntry,s
    sta a:DeferNode::dest,x
    sep #$20
    .a8
    jsr Defer_Queue
    ldx z:@tmWrite
    ply
    iny
    iny
    lda z:@linesInBand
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
    lda @tableEntry,s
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
    ldy z:@tmWrite
    lda #$01
    sta a:DeferNode::data,x
    lda a:PpuWriteNode::value,y
    sta a:DeferNode::data+1,x
    stz a:DeferNode::data+2,x
    lda #$03
    sta a:DeferNode::count,x
    rep #$20
    .a16
    lda @tableEntry,s
    sta a:DeferNode::dest,x
    sep #$20
    .a8
    jsr Defer_Queue
    ply
    ldx z:@tmWrite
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
    ldx z:@topLine
    ldy z:@bottomLine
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
; is 1 when payload byte 1 was 4, else 0 (Msg_Alloc clears the first payload word), and
; A = 0. X clobbered.
Title_OnPictureMessage:
@messageType = $01                      ; payload byte 0
@payloadParam = $02                     ; payload byte 1; the reply carries 1 when it is 4
@returnA = $02                          ; stack: the epilogue's PLA pulls it into A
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
    sta z:@messageType
    lda a:MsgRecord::payload+1,x
    sta z:@payloadParam
    jsr Msg_Free
    lda z:@messageType
    cmp #$01
    beq @return
    cmp #$02
    beq @return
    cmp #$04
    beq @return
    jsr Msg_Alloc
    lda z:@payloadParam
    cmp #$04
    bne @reply
    lda #$01
    sta a:MsgRecord::payload,x
@reply:
    lda a:.loword(titlePictureTaskId)
    jsr Msg_Send
    lda #$00
@return:
    sta @returnA,s
    pla
    pla
    plp
    pld
    rts

; A flyer task ended: frees message X and clears its sender's id in titleChildTasks.
Title_OnFlyerDone:
@slotsLeft = $01                        ; of the 20 titleChildTasks bytes
@senderTaskId = $02                     ; MsgRecord::kind of the message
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
    sta z:@senderTaskId
    jsr Msg_Free
    ldx #$0318
    lda #$14
    sta z:@slotsLeft
    lda z:@senderTaskId
@scanLoop:
    cmp a:$0000,x
    beq @clearSlot
    inx
    dec z:@slotsLeft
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
@flyersLeft = $01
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
    sta z:@flyersLeft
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
    dec z:@flyersLeft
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
    lda #<INIDISP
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
    lda #<INIDISP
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
    lda #<INIDISP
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

; A button was pressed: once only (titleExitTaskId), sound command SOUND_CMD_MUSIC_VOLUME
; with operand $20 when the sound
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
    lda #SOUND_CMD_MUSIC_VOLUME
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
    lda #<INIDISP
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
    lda #<INIDISP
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
; task, sound command SOUND_CMD_PLAY_SONG 2D 0B 0F, waits for the picture task's report and replies, waits
; 270 frames, fades out, text page 0, waits 30 frames, sound command SOUND_CMD_PLAY_SONG
; 2C 0F 0F, fades in,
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
    lda #SOUND_CMD_PLAY_SONG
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
    lda #SOUND_CMD_PLAY_SONG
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
@bandHeight = $02
@returnA = $03                          ; stack: the epilogue's PLA pulls it into A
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
    lda #<BG1VOFS
    jsr Ppu_BeginWrite
    lda #$2F
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    ldx #$5EA0
    lda #$7E
    jsr Task_Spawn
    sta a:.loword(titleCaptionTaskId)
    ldx #$0000
    stx z:@bandHeight
@openLoop:
    ldx z:@bandHeight
    inx
    inx
    cpx #$0040
    beq @setBand
    bcs @return
@setBand:
    stx z:@bandHeight
    ldy #$0070
    jsr Title_SetLayerBand
    ldx #$0003
    jsr Title_WaitFrames
    cmp #$00
    bne @openLoop
@return:
    sta @returnA,s
    pla
    pla
    pla
    plp
    pld
    rts

; Moves the BG1 picture down the screen one line every 8 frames (BG1VOFS - 1) until
; BG1VOFS = -16: from the $2F Title_OpenBand sets, 63 lines. Out: A = 0 when the exit
; task ended it.
Title_SlideBg1Down:
    phd
    php
    rep #$30
    .a16
    .i16
@scrollLoop:
    lda #<BG1VOFS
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
@bandHeight = $02
@returnA = $03                          ; stack: the epilogue's PLA pulls it into A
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
    stx z:@bandHeight
@widenLoop:
    ldx z:@bandHeight
    inx
    stx z:@bandHeight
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
    sta @returnA,s
    pla
    pla
    pla
    plp
    pld
    rts

; Frees the band's HDMA request, hides BG1 (TM bit 0) and kills the tasks listed in
; titleChildTasks, clearing the list.
Title_StopChildren:
@slotsLeft = $01                        ; of the 20 titleChildTasks bytes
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
    lda #<TM
    jsr Ppu_BeginWrite
    lda a:PpuWriteNode::value,x
    and #$FE
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #$14
    sta z:@slotsLeft
    ldx #$0318
@killLoop:
    phx
    lda a:$0000,x
    jsr Task_Kill
    plx
    stz a:$0000,x
    inx
    dec z:@slotsLeft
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
@returnA = $01                          ; stack: the epilogue's PLA pulls it into A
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
    sta @returnA,s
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
    lda #<INIDISP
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
; repeats rounds (Title_ShowPicture, 1380 frames, Title_OpenBand, 240, Title_SlideBg1Down,
; 198, Title_WidenBand, 2 waves of 3 x (Title_StartFlyers, 300 frames) + 300 frames,
; Title_EndRound) until a step returns 0 (the exit task reported). Then kills the sound task
; if ready, fades out, waits until the sound task is ready, kills it and, when
; titlePictureTaskId is set, the picture and caption tasks, Title_StopChildren.
Title_RunSequence:
@wavesLeft = $01
@flyerRoundsLeft = $02                  ; Title_StartFlyers calls left in the wave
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
    jsr Title_SlideBg1Down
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
    sta z:@wavesLeft
@waveLoop:
    lda #$03
    sta z:@flyerRoundsLeft
@flyerLoop:
    jsr Title_StartFlyers
    ldx #$012C
    jsr Title_WaitFrames
    cmp #$00
    beq @finish
    dec z:@flyerRoundsLeft
    bne @flyerLoop
    ldx #$012C
    jsr Title_WaitFrames
    cmp #$00
    beq @finish
    dec z:@wavesLeft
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

; In: A = 0 hide / non-zero show. Draws or removes the adapter error notice in the title
; tilemap and uploads it.
Title_ShowAdapterError:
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
    jsr Title_DrawAdapterError
    ldx a:.loword(titleTilemap)
    jsr Tmap_Upload
    plb
    plp
    pld
    rts

; Main of the sound task (descriptor 7E:649C): Sound_Init with soundCommand
; SOUND_CMD_STOP_ALL, tells its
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
    lda #SOUND_CMD_STOP_ALL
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
