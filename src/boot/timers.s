; boot/timers.s
; 7E:CA41-7E:CD50
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Timer_InitPool, Timer_Alloc, Timer_Free, Timer_FreeOwnedBy, Timer_Start, Timer_Stop
.export Timer_Resume, Timer_TickBeforeVblank, Timer_TickRemaining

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
; ($220 bytes), colours 1-15 of a BG palette from the 15 words at 7E:51A0 (Pal_Load
; spec $1E: first colour 1, count 15), and a 32x32 tilemap whose
; first 29 rows take their tile numbers from altLayerTileNumbers (attribute =
; palette, priority).
AltLayer_Load:
@rowsLeft = $01
@tilemap = $03                          ; Tmap_Alloc buffer
@unsetTileByte = $05                    ; never written; its one load is overwritten at once (dead)
@tileAttribute = $06                    ; palette << 2 | priority
@tileVram = $07                         ; Tile_AllocArea
@tilesLeft = $09                        ; in the row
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
    stx z:@tileVram
    lda #$0001
    jsr Dma_AllocRequest
    lda z:@tileVram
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
    sta z:@tileAttribute
    rep #$20
    .a16
    lda #$0010
    jsr Tmap_Alloc
    stx z:@tilemap
    txy
    ldx #$0000
    sep #$20
    .a8
    lda #$1D
    sta z:@rowsLeft
@rowLoop:
    lda #$20
    sta z:@tilesLeft
    lda z:@unsetTileByte
@tileLoop:
    lda f:altLayerTileNumbers,x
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
    ldx z:@tilemap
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
    lda #<CGWSEL
    jsr Ppu_BeginWrite
    lda #$00
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #<CGADSUB
    jsr Ppu_BeginWrite
    lda #$81
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    lda #<COLDATA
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
    lda #<COLDATA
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
; Out: X = slot (owner set, state 1 = stopped), 0 if all are taken; A low = owner task id
; (ownerId sits in the first pushed DB byte, which the last pla returns).
Timer_Alloc:
@ownerId = $01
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
    sta z:@ownerId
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
    lda z:@ownerId
    sta a:TimerSlot::owner,x
    lda #TIMER_STOPPED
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
@taskId = $01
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
    sta z:@taskId
    ldy #$0020
    ldx a:.loword(timerPool)
    php
    sei
@scanLoop:
    lda z:@taskId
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
@framesHigh = $01                       ; high byte of Y, to test Y = 0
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
    sta z:@framesHigh
    lda #TIMER_COUNTING
    sta a:TimerSlot::state,x
    tya
    ora z:@framesHigh
    bne @return
    lda #TIMER_STOPPED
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
    lda #TIMER_STOPPED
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
    lda #TIMER_COUNTING
    sta a:TimerSlot::state,x
    lda a:TimerSlot::frames,x
    ora a:TimerSlot::frames+1,x
    bne @return
    lda #TIMER_STOPPED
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
    lda #TIMER_STOPPED
    sta a:TimerSlot::state,x
    plb
    plp
    pld
    rts

; A counting timer ran out: sends its owner a message of kind $FF carrying the slot
; address at payload+1, and sets state 1. In: X = slot. Out: X preserved (the tick loops
; rely on it).
Timer_Expire:
@slot = $01                             ; X at entry
    phd
    php
    rep #$30
    .a16
    .i16
    phx
    tsc
    tcd
    ldx z:@slot
    jsr Msg_Alloc
    lda z:@slot
    sta a:MsgRecord::payload+1,x
    tay
    sep #$20
    .a8
    lda #$FF
    sta a:MsgRecord::kind,x
    lda a:TimerSlot::owner,y
    jsr Msg_Send
    ldx z:@slot
    lda #TIMER_STOPPED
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
@slotsLeft = $01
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
    sta z:@slotsLeft
@slotLoop:
    lda f:SLHV
    lda f:OPVCT
    xba
    lda f:OPVCT
    xba
    cmp #$DE
    bcs @saveRemaining
    lda a:TimerSlot::state,x
    cmp #TIMER_COUNTING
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
    dec z:@slotsLeft
    bne @slotLoop
@saveRemaining:
    lda z:@slotsLeft
    sta a:.loword(timerTickRemaining)
    plb
    pla
    plp
    pld
    rts

; Interrupt tick, second part: steps the last timerTickRemaining slots that
; Timer_TickBeforeVblank did not reach (timerTickRemaining is not cleared).
Timer_TickRemaining:
@slotsLeft = $01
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
    sta z:@slotsLeft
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
    cmp #TIMER_COUNTING
    bne @nextSlot
    dec a:TimerSlot::frames,x
    bne @nextSlot
    jsr Timer_Expire
@nextSlot:
    clc
    txa
    adc #$0004
    tax
    dec z:@slotsLeft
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
