; boot/boot_7e9fa4.s
; 7E:9FA4-7E:AF59
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Pic_Decode, Huff_AllocTree, Huff_FreeTree, Huff_BuildTree, Huff_InitStream, Huff_ReadValue
.export Joy_Claim, Joy_Release, Joy_SetMask, Joy_SetNotifyTask, Joy_ClearNotifyTask
.export Joy_GetTapStatus, Task_Yield, Task_Spawn, Task_WaitMessage, Task_MakeReady, Task_Kill
.export Task_GetParentId, Task_GetCurrentId, Task_FindById, Task_SetDirectPage, Title_WaitForMessage
.export Boot_Main, Boot_MainAlternate

; Asks the creator for the next block row: sends message type 3 with the row and waits for
; the reply; if its payload is non-zero, re-uploads the palette and restarts the output tiles
; at tile row * $40 (Pic_StartRowTiles). In: A = block row, X = task to ask.
Pic_RequestRow:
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
    sta z:$03
    stx z:$01
    jsr Msg_Alloc
    lda #$0003
    sta a:MsgRecord::payload,x
    lda z:$03
    sta a:MsgRecord::payload+1,x
    lda z:$01
    jsr Msg_Send
    jsr Msg_Receive
    lda a:MsgRecord::payload,x
    beq @freeReply
    phx
    jsr Pic_UploadPalette
    lda z:$03
    asl a
    php
    sei
    sep #$20
    .a8
    xba
    lda #$20
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    plp
    tax
    jsr Pic_StartRowTiles
    plx
@freeReply:
    jsr Msg_Free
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

; Decodes the picture: 12 rows of 16 macroblocks, asking the creator before each row
; (Pic_RequestRow). In: A = creator task, X = bit stream (kept in picBitReader). The high byte
; of A seeds picDcLuma; picDcCb and picDcCr start at 0. DB = 0 inside.
Pic_Decode:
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
    lda #$00
    pha
    plb
    pla
    rep #$20
    .a16
    sta z:$05
    stx a:$0116
    xba
    and #$00FF
    sta a:$0110
    stz a:$0112
    stz a:$0114
    stz z:$03
    lda #$0000
@rowLoop:
    ldx z:$05
    jsr Pic_RequestRow
    lda #$0010
    sta z:$01
@macroblockLoop:
    jsr Pic_DecodeMacroblock
    jsr Pic_ConvertMacroblock
    dec z:$01
    bne @macroblockLoop
    lda z:$03
    inc a
    sta z:$03
    cmp #$000C
    bne @rowLoop
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Allocates $600 zeroed bytes for the Huffman tree (huffTree).
Huff_AllocTree:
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
    ldx #$0600
    jsr Mem_AllocFilled
    stx a:.loword(huffTree)
    plb
    plp
    pld
    rts

; Frees the Huffman tree.
Huff_FreeTree:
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
    ldx a:.loword(huffTree)
    jsr Mem_Free
    plb
    plp
    pld
    rts

; Builds the Huffman tree in huffTree from a description. In: A = bank, X = address. The
; first word's high byte n is the node count; then n pairs of child bytes, each c pointing
; c + 1 nodes past the current one (4 bytes per node) or, past the node area, to a leaf slot
; at huffTree + $3FC; then n + 1 leaf values (stored as words). Out: A = the first word.
Huff_BuildTree:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$000B
    tcd
    tcs
    lda $0C,s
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
    sta z:$03
    stx z:$01
    ldy #$0000
    lda [$01],y
    xba
    and #$00FF
    inc a
    sta z:$06
    dec a
    sta z:$04
    iny
    iny
    ldx a:.loword(huffTree)
    txa
    clc
    adc #$03FC
    sta z:$0A
@nodeLoop:
    stx z:$08
    lda [$01],y
    iny
    iny
    sta z:$0C
    and #$00FF
    inc a
    asl a
    asl a
    clc
    adc z:$08
    cmp z:$0A
    bcc @storeZeroChild
    sec
    sbc z:$0A
    lsr a
    clc
    adc z:$0A
@storeZeroChild:
    sta a:HuffNode::zeroChild,x
    lda z:$0D
    and #$00FF
    inc a
    asl a
    asl a
    clc
    adc z:$08
    cmp z:$0A
    bcc @storeOneChild
    sec
    sbc z:$0A
    lsr a
    clc
    adc z:$0A
@storeOneChild:
    sta a:HuffNode::oneChild,x
    clc
    txa
    adc #$0004
    tax
    dec z:$04
    bne @nodeLoop
    lda z:$06
    sta z:$04
    ldx z:$0A
@leafLoop:
    lda [$01],y
    iny
    and #$00FF
    sta a:$0000,x
    inx
    inx
    dec z:$04
    bne @leafLoop
    lda [$01]
    plb
    sta $0C,s
    tsc
    clc
    adc #$000B
    tcs
    pla
    plp
    pld
    rts

; In: A = bank, Y = address, X = 8-byte reader. Opens a bit stream: +0 address, +2 bank,
; +4 bit buffer, +6 bits left.
Huff_InitStream:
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
    sta a:HuffReader::pointer+2,x
    rep #$20
    .a16
    tya
    sta a:HuffReader::pointer,x
    stz a:HuffReader::bitBuffer,x
    stz a:HuffReader::bitsLeft,x
    plb
    plp
    pld
    rts

; In: X = bit reader. Walks the Huffman tree from the root one bit at a time (refilling
; 16 bits at a time) until a leaf. Out: A = leaf value.
Huff_DecodeSymbol:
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
    lda a:HuffReader::pointer,x
    sta z:$01
    lda a:HuffReader::pointer+2,x
    sta z:$03
    ldy a:.loword(huffTree)
@bitLoop:
    lda a:HuffReader::bitsLeft,x
    bit #$00FF
    bne @takeBit
    clc
    adc #$0010
    sta a:HuffReader::bitsLeft,x
    lda [$01]
    xba
    sta a:HuffReader::bitBuffer,x
    inc z:$01
    inc z:$01
@takeBit:
    dec a:HuffReader::bitsLeft,x
    asl a:HuffReader::bitBuffer,x
    bcc @followChild
    iny
    iny
@followChild:
    lda a:$0000,y
    tay
    lda a:$0000,y
    bit #$FF00
    bne @bitLoop
    tay
    lda z:$01
    sta a:HuffReader::pointer,x
    tya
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

; In: X = bit reader. Returns the next coefficient: a pending zero run (+7 of the reader,
; bit 7 set) gives 0; otherwise decodes a symbol: bit 7 set = run of (n & $7F) + 1 zeros,
; else a 7-bit signed value (sign in bit 6).
Huff_ReadValue:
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
    lda a:HuffReader::pendingRun,x
    bit #$80
    bne @checkRun
    jsr Huff_DecodeSymbol
    sta a:HuffReader::pendingRun,x
@checkRun:
    bit #$80
    beq @literal
    dec a
    sta a:HuffReader::pendingRun,x
    lda #$00
    xba
    lda #$00
    bra @return
@literal:
    bit #$40
    beq @positive
    ora #$80
    xba
    lda #$FF
    xba
    bra @return
@positive:
    xba
    lda #$00
    xba
@return:
    plb
    plp
    pld
    rts

; Installs the frame IRQ: V-IRQ at line $C0 (VTIME), irqVector = JML Irq_Handler, the NMI
; vector's first byte = RTI; counts irqUseCount up, acknowledges TIMEUP/RDNMI, waits for
; the start of a vblank and enables the V-IRQ (nmitimenShadow bit 5).
Irq_Install:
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
    lda #$00C0
    sta f:VTIMEL
    sep #$20
    .a8
    lda #$5C
    sta f:irqVector
    lda #$66
    sta f:irqVector+1
    lda #$A2
    sta f:irqVector+2
    lda #$7E
    sta f:irqVector+3
    lda #$40
    sta f:nmiVector
    inc a:.loword(irqUseCount)
    lda f:TIMEUP
    lda f:RDNMI
@waitVblankEnd:
    lda f:HVBJOY
    bit #$80
    bne @waitVblankEnd
@waitVblank:
    lda f:HVBJOY
    bit #$80
    beq @waitVblank
    lda a:.loword(nmitimenShadow)
    ora #$20
    sta a:.loword(nmitimenShadow)
    sta f:NMITIMEN
    plb
    plp
    pld
    rts

; Releases the frame IRQ: lowers irqUseCount and, when it reaches 0 (or was 0), clears the
; V-IRQ enable (nmitimenShadow bit 5) in NMITIMEN.
Irq_Release:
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
    lda a:.loword(irqUseCount)
    beq @disableIrq
    dec a:.loword(irqUseCount)
    bne @return
@disableIrq:
    lda a:.loword(nmitimenShadow)
    and #$DF
    sta a:.loword(nmitimenShadow)
    sta f:NMITIMEN
@return:
    plb
    plp
    pld
    rts

; Frame IRQ (line $C0; JML from irqVector), saving A/X/Y/D/DB/P: does nothing while
; irqUseCount is 0. Otherwise queues the OAM upload, kicks the DMA queue, ticks timers, waits
; for vblank (RDNMI, with NMITIMEN bit 7 set meanwhile), runs the DMA queue with a scanline
; limit from Ppu_CountQueued, flushes the PPU write queue, runs deferred calls, releases
; finished DMAs, commits shadows, ticks timers, reads the pads, reaps dead tasks; then
; Task_Preempt, and when it returns a task (X) sends it a front message from the current one. RTI.
Irq_Handler:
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
    phx
    phy
    lda #$4200
    tcd
    sep #$20
    .a8
    lda a:.loword(irqUseCount)
    bne @serviceIrq
    jmp @return
@serviceIrq:
    lda z:<TIMEUP
    lda a:.loword(nmitimenShadow)
    ora #$80
    sta a:.loword(nmitimenShadow)
    sta z:<NMITIMEN
    jsr Spr_QueueOamUpload
    jsr Dma_Kick
    jsr Ppu_CountQueued
    pha
    jsr Timer_TickBeforeVblank
@waitNmi:
    lda z:<RDNMI
    and #$80
    beq @waitNmi
    lda z:<RDNMI
    lda #$00
    xba
    pla
    asl a
    jsr Dma_RunQueue
    jsr Ppu_FlushQueue
    jsr Defer_RunAll
    jsr Dma_ReleaseDone
    jsr Ppu_CommitShadow
    jsr Timer_TickRemaining
    jsr Joy_Update
    jsr Task_ReapDead
    lda z:<RDNMI
    lda z:<TIMEUP
    lda a:.loword(nmitimenShadow)
    and #$7F
    sta a:.loword(nmitimenShadow)
    sta z:<NMITIMEN
    jsr Task_Preempt
    cpx #$0000
    beq @return
    phx
    jsr Task_GetCurrentId
    plx
    jsr Msg_SendFront
@return:
    rep #$20
    .a16
    ply
    plx
    pla
    plb
    plp
    pld
    rti

; Allocates the 5 zeroed pad records ($10 bytes each, joyPads), polls the multitap
; (Joy_PollTapStatus) and enables auto-joypad reading (nmitimenShadow bit 0).
Joy_Init:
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
    ldx #$0050
    jsr Mem_AllocFilled
    stx a:.loword(joyPads)
    jsr Joy_PollTapStatus
    lda a:.loword(nmitimenShadow)
    ora #$01
    sta a:.loword(nmitimenShadow)
    sta f:NMITIMEN
    plb
    plp
    pld
    rts

; Frees the pad records and disables auto-joypad reading. Unreferenced.
Joy_Shutdown:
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
    ldx a:.loword(joyPads)
    jsr Mem_Free
    lda a:.loword(nmitimenShadow)
    and #$FE
    sta a:.loword(nmitimenShadow)
    sta f:NMITIMEN
    plb
    plp
    pld
    rts

; In: A = pad (0-7). Makes the current task the pad's owner (+1). Unreferenced.
Joy_SetPadOwner:
    phd
    php
    rep #$30
    .a16
    .i16
    and #$0007
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:.loword(joyPads)
    pha
    sep #$20
    .a8
    jsr Task_GetCurrentId
    plx
    sta a:JoyPadRecord::owner,x
    plp
    pld
    rts

; Makes the current task the owner of a pad. In: A low = pad 0-4, or 5 and up for all 5.
Joy_Claim:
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
    pha
    jsr Task_GetCurrentId
    sta z:$02
    pla
    cmp #$05
    bcs @claimAll
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:.loword(joyPads)
    tax
    sep #$20
    .a8
    lda z:$02
    sta a:JoyPadRecord::owner,x
    bra @return
@claimAll:
    lda #$05
    sta z:$01
    ldx a:.loword(joyPads)
@claimLoop:
    lda z:$02
    sta a:JoyPadRecord::owner,x
    clc
    rep #$20
    .a16
    txa
    adc #$0010
    tax
    sep #$20
    .a8
    dec z:$01
    bne @claimLoop
@return:
    plb
    pla
    pla
    plp
    pld
    rts

; Clears a pad's owner. In: A low = pad 0-4, or 5 and up for every pad the current task owns.
Joy_Release:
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
    pha
    jsr Task_GetCurrentId
    sta z:$02
    pla
    cmp #$05
    bcs @releaseAll
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:.loword(joyPads)
    tax
    sep #$20
    .a8
    stz a:JoyPadRecord::owner,x
    bra @return
@releaseAll:
    lda #$05
    sta z:$01
    ldx a:.loword(joyPads)
@releaseLoop:
    lda z:$02
    cmp a:JoyPadRecord::owner,x
    bne @nextPad
    stz a:JoyPadRecord::owner,x
@nextPad:
    clc
    rep #$20
    .a16
    txa
    adc #$0010
    tax
    sep #$20
    .a8
    dec z:$01
    bne @releaseLoop
@return:
    plb
    pla
    pla
    plp
    pld
    rts

; Sets JoyPadRecord::pressMask (the buttons whose presses are sent to the owner as messages).
; In: A low = pad 0-4, or 5 and up for every pad the current task owns; X = mask (16-bit).
Joy_SetMask:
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
    stx z:$01
    and #$00FF
    cmp #$0005
    bcs @ownedPads
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:.loword(joyPads)
    tax
    lda z:$01
    sta a:JoyPadRecord::pressMask,x
    bra @return
@ownedPads:
    jsr Task_GetCurrentId
    and #$00FF
    sta z:$03
    ldy #$0005
    ldx a:.loword(joyPads)
@padLoop:
    lda a:JoyPadRecord::owner,x
    and #$00FF
    cmp z:$03
    bne @nextPad
    lda z:$01
    sta a:JoyPadRecord::pressMask,x
@nextPad:
    clc
    txa
    adc #$0010
    tax
    dey
    bne @padLoop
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

; As Joy_SetMask for JoyPadRecord::releaseMask: A low = pad 0-4, or 5 and up for every pad
; the current task owns; X = mask. Unreferenced.
Joy_SetSecondMask:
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
    stx z:$01
    and #$00FF
    cmp #$0005
    bcs @ownedPads
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:.loword(joyPads)
    tax
    lda z:$01
    sta a:JoyPadRecord::releaseMask,x
    bra @return
@ownedPads:
    jsr Task_GetCurrentId
    and #$00FF
    sta z:$03
    ldy #$0005
    ldx a:.loword(joyPads)
@padLoop:
    lda a:JoyPadRecord::owner,x
    and #$00FF
    cmp z:$03
    bne @nextPad
    lda z:$01
    sta a:JoyPadRecord::releaseMask,x
@nextPad:
    clc
    txa
    adc #$0010
    tax
    dey
    bne @padLoop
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

; Makes the current task the receiver of tap-status messages (joyNotifyTask).
Joy_SetNotifyTask:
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
    jsr Task_GetCurrentId
    sta a:.loword(joyNotifyTask)
    plb
    plp
    pld
    rts

; Clears the receiver of tap-status messages.
Joy_ClearNotifyTask:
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
    stz a:.loword(joyNotifyTask)
    plb
    plp
    pld
    rts

; Polls the multitap detection line (bit 1 of JOYSER0 / JOYSER1, up to 8 reads each) with
; the latch ($4016) high, then low; D = $4000 inside. Port 1 gives bit 6, port 2 bit 7 of the
; status. When it changed, stores it in joyTapStatus and, if joyNotifyTask is set, sends
; that task message kind $FE with payload+1 = 3; payload+2 is read from the stack after the
; status was pulled, so it gets the saved P byte, not the status. Out: A = new status.
Joy_PollTapStatus:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda #$40
    xba
    lda #$00
    tcd
    lda #$FF
    sta f:WRIO
    sta z:$16
    ldy #$0008
@pollPort1High:
    lda z:$16
    and #$02
    beq @port1HighDone
    dey
    bne @pollPort1High
@port1HighDone:
    pha
    ldy #$0008
@pollPort2High:
    lda z:$17
    and #$02
    beq @combineHigh
    dey
    bne @pollPort2High
@combineHigh:
    asl a
    ora $01,s
    sta $01,s
    stz z:$16
    ldy #$0008
@pollPort1Low:
    lda z:$16
    and #$02
    beq @port1LowDone
    dey
    bne @pollPort1Low
    eor #$FF
    and $01,s
    sta $01,s
@port1LowDone:
    ldy #$0008
@pollPort2Low:
    lda z:$17
    and #$02
    beq @storeStatus
    dey
    bne @pollPort2Low
    asl a
    eor #$FF
    and $01,s
    sta $01,s
@storeStatus:
    pla
    asl a
    asl a
    asl a
    asl a
    asl a
    cmp a:.loword(joyTapStatus)
    beq @return
    sta a:.loword(joyTapStatus)
    lda a:.loword(joyNotifyTask)
    beq @return
    jsr Msg_Alloc
    lda #$FE
    sta a:MsgRecord::kind,x
    lda #$03
    sta a:MsgRecord::payload+1,x
    lda $01,s
    sta a:MsgRecord::payload+2,x
    lda a:.loword(joyNotifyTask)
    jsr Msg_Send
    lda a:.loword(joyTapStatus)
@return:
    plp
    pld
    rts

; Port-1 reader for a plain pad: Out: A = JOY1 (auto-read). Also stores 0 to 00:0094 (DB = 0),
; not to joyForcedBits (7F:0094). Entry 0 of Joy_Port1ReadHandlers.
Joy_ReadPort1Auto:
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
    stz z:$02
    stz z:$04
    lda f:JOY1L
    sta z:$02
    lda z:$04
    sta a:$0094
    lda z:$02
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

; Port-1 reader for the second pad of a multitap: Out: A = JOY3 | joyForcedBits. Entry 1 of
; Joy_Port1ReadHandlers.
Joy_ReadPort1Data2:
    phd
    php
    rep #$30
    .a16
    .i16
    lda f:JOY3L
    ora a:.loword(joyForcedBits)
    plp
    pld
    rts

; Port-1 reader for the multitap's other pads: with WRIO bit 6 low clocks 16 bits from
; JOYSER0, data line 1 into A and line 2 into 00:0094 (DB = 0; joyForcedBits is 7F:0094).
; Out: A = the line-1 pad word. Entry 2 of Joy_Port1ReadHandlers.
Joy_ReadPort1Serial:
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
    lda #$00
    pha
    plb
    rep #$20
    .a16
    stz z:$02
    stz z:$04
    sep #$20
    .a8
    lda #$BF
    sta f:WRIO
    lda #$10
    sta z:$01
@bitLoop:
    lda a:$4016
    ror a
    rep #$20
    .a16
    rol z:$02
    ror a
    rol z:$04
    sep #$20
    .a8
    dec z:$01
    bne @bitLoop
    lda #$FF
    sta f:WRIO
    rep #$20
    .a16
    lda z:$04
    sta a:$0094
    lda z:$02
    plb
    sta $04,s
    tsc
    clc
    adc #$0003
    tcs
    pla
    plp
    pld
    rts

; Port-1 reader for no pad: Out: A = joyForcedBits. Entry 3 of Joy_Port1ReadHandlers.
Joy_ReadPort1None:
    phd
    php
    rep #$30
    .a16
    .i16
    lda a:.loword(joyForcedBits)
    plp
    pld
    rts

; Readers of port 1 by multitap mode (Joy_ReadPad): auto, data 2, serial, none.
Joy_Port1ReadHandlers:
    .addr .loword(Joy_ReadPort1Auto)
    .addr .loword(Joy_ReadPort1Data2)
    .addr .loword(Joy_ReadPort1Serial)
    .addr .loword(Joy_ReadPort1None)

; Port-2 reader for a plain pad: Out: A = JOY2 (auto-read). Also stores 0 to 00:0094 (DB = 0),
; not to joyForcedBits. Entry 0 of Joy_Port2ReadHandlers.
Joy_ReadPort2Auto:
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
    stz z:$02
    stz z:$04
    lda f:JOY2L
    sta z:$02
    lda z:$04
    sta a:$0094
    lda z:$02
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

; Port-2 reader for the second pad of a multitap: Out: A = JOY4 | joyForcedBits. Entry 1 of
; Joy_Port2ReadHandlers.
Joy_ReadPort2Data2:
    phd
    php
    rep #$30
    .a16
    .i16
    lda f:JOY4L
    ora a:.loword(joyForcedBits)
    plp
    pld
    rts

; Port-2 reader for the multitap's other pads: with WRIO bit 7 low clocks 16 bits from
; JOYSER1, data line 1 into A and line 2 into 00:0094 (DB = 0). Out: A = the line-1 pad word.
; Entry 2 of Joy_Port2ReadHandlers.
Joy_ReadPort2Serial:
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
    lda #$00
    pha
    plb
    rep #$20
    .a16
    stz z:$02
    stz z:$04
    sep #$20
    .a8
    lda #$7F
    sta f:WRIO
    lda #$10
    sta z:$01
@bitLoop:
    lda a:$4017
    ror a
    rep #$20
    .a16
    rol z:$02
    ror a
    rol z:$04
    sep #$20
    .a8
    dec z:$01
    bne @bitLoop
    lda #$FF
    sta f:WRIO
    rep #$20
    .a16
    lda z:$04
    sta a:$0094
    lda z:$02
    plb
    sta $04,s
    tsc
    clc
    adc #$0003
    tcs
    pla
    plp
    pld
    rts

; Port-2 reader for no pad: Out: A = joyForcedBits. Entry 3 of Joy_Port2ReadHandlers.
Joy_ReadPort2None:
    phd
    php
    rep #$30
    .a16
    .i16
    lda a:.loword(joyForcedBits)
    plp
    pld
    rts

; Readers of port 2 by multitap mode (Joy_ReadPad): auto, data 2, serial, none.
Joy_Port2ReadHandlers:
    .addr .loword(Joy_ReadPort2Auto)
    .addr .loword(Joy_ReadPort2Data2)
    .addr .loword(Joy_ReadPort2Serial)
    .addr .loword(Joy_ReadPort2None)

; Reads pad X/2 (0-4). With a port-1 multitap (joyTapStatus bit 6) pads 0-3 use
; Joy_Port1ReadHandlers and pad 4 moves to port 2; with a port-2 multitap (bit 7) pads 1-4
; use Joy_Port2ReadHandlers; otherwise pad 0 = JOY1, pad 1 = JOY2, others $0001 (absent).
; In: X = pad * 2. Out: A (16-bit) = pad bits; bits 0-3 nonzero = no pad.
Joy_ReadPad:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    lda a:.loword(joyTapStatus)
    bit #$40
    beq @checkPort2Tap
    cpx #$0008
    bcs @pastPort1Tap
    jsr (.loword(Joy_Port1ReadHandlers),x)
    bra @return
@pastPort1Tap:
    sec
    rep #$20
    .a16
    txa
    sbc #$0006
    tax
    sep #$20
    .a8
@checkPort2Tap:
    cpx #$0000
    beq @plainPad
    bit #$80
    beq @plainPad
    dex
    dex
    jsr (.loword(Joy_Port2ReadHandlers),x)
    bra @return
@plainPad:
    rep #$20
    .a16
    cpx #$0002
    beq @readJoyRegister
    bcs @noPad
@readJoyRegister:
    lda f:JOY1L,x
    bra @restoreWidth
@noPad:
    lda #$0001
@restoreWidth:
    sep #$20
    .a8
@return:
    plp
    pld
    rts

; Reads the 5 pads (when nmitimenShadow bit 0): updates JoyPadRecord held, pressed,
; released and connected, and sends a $FE message (payload+1: 1 = pressed, 2 = released;
; +2 pad number; +3 the bits) to the pad's owner (task id 2 or more) for bits in pressMask /
; releaseMask. L+R+Select+Start soft-resets through Header_ResetVector.
Joy_Update:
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
    lda a:.loword(nmitimenShadow)
    and #$0001
    bne @pollPads
    jmp @return
@pollPads:
    jsr Joy_PollTapStatus
    lda #$0005
    sta z:$01
    ldx #$0000
    ldy a:.loword(joyPads)
@padLoop:
    stx z:$07
    sty z:$09
    jsr Joy_ReadPad
    cmp #$3030
    beq @softReset
    bit #$000F
    beq @padPresent
    jmp @noPad
@softReset:
    lda #$0000
    pha
    lda f:Header_ResetVector
    dec a
    pha
    rtl
@padPresent:
    sta z:$05
    eor #$FFF0
    sta z:$03
    lda a:JoyPadRecord::held,y
    eor z:$05
    and z:$05
    sta a:JoyPadRecord::pressed,y
    and a:JoyPadRecord::pressMask,y
    beq @checkReleased
    lda a:JoyPadRecord::owner,y
    and #$00FF
    cmp #$0002
    bcc @checkReleased
    jsr Msg_Alloc
    sep #$20
    .a8
    lda #$FE
    sta a:MsgRecord::kind,x
    lda #$01
    sta a:MsgRecord::payload+1,x
    lda #$05
    sec
    sbc z:$01
    sta a:MsgRecord::payload+2,x
    rep #$20
    .a16
    ldy z:$09
    lda a:JoyPadRecord::pressed,y
    and a:JoyPadRecord::pressMask,y
    sta a:MsgRecord::payload+3,x
    lda a:JoyPadRecord::owner,y
    jsr Msg_Send
    ldy z:$09
@checkReleased:
    lda a:JoyPadRecord::held,y
    eor z:$05
    and z:$03
    sta a:JoyPadRecord::released,y
    and a:JoyPadRecord::releaseMask,y
    beq @markConnected
    lda a:JoyPadRecord::owner,y
    and #$00FF
    cmp #$0002
    bcc @markConnected
    jsr Msg_Alloc
    sep #$20
    .a8
    lda #$FE
    sta a:MsgRecord::kind,x
    lda #$02
    sta a:MsgRecord::payload+1,x
    lda #$05
    sec
    sbc z:$01
    sta a:MsgRecord::payload+2,x
    rep #$20
    .a16
    ldy z:$09
    lda a:JoyPadRecord::released,y
    and a:JoyPadRecord::releaseMask,y
    sta a:MsgRecord::payload+3,x
    lda a:JoyPadRecord::owner,y
    jsr Msg_Send
    ldy z:$09
@markConnected:
    sep #$20
    .a8
    lda #$01
    sta a:JoyPadRecord::connected,y
    rep #$20
    .a16
    bra @storeHeld
@noPad:
    stz z:$05
    sep #$20
    .a8
    lda #$00
    sta a:JoyPadRecord::connected,y
    rep #$20
    .a16
@storeHeld:
    lda z:$05
    sta a:JoyPadRecord::held,y
    ldx z:$07
    inx
    inx
    clc
    tya
    adc #$0010
    tay
    dec z:$01
    beq @return
    jmp @padLoop
@return:
    plb
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

; Out: A = joyTapStatus (bit 6 is the pause condition, see Title_HandlePause).
Joy_GetTapStatus:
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
    lda a:.loword(joyTapStatus)
    plb
    plp
    pld
    rts

; Sets up the task system: a zeroed pool of 20 task blocks of $10 bytes (taskPool) linked
; into taskFreeHead; clears taskSlotInUse, the ready and yielded lists and taskCurrent.
Task_InitPool:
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
    ldx #$0140
    lda #$0000
    jsr Mem_AllocFilled
    stx a:.loword(taskPool)
    stx a:.loword(taskFreeHead)
    ldy #$0013
@linkLoop:
    txa
    clc
    adc #$0010
    sta a:TaskBlock::link,x
    tax
    dey
    bne @linkLoop
    stz a:.loword(taskReadyHead)
    stz a:.loword(taskYieldedHead)
    stz a:.loword(taskSlotInUse)
    ldx #$00AA
    ldy #$00AB
    lda #$0013
    jsr Util_Copy
    stz a:.loword(taskCurrent)
    stz a:.loword(taskReadyHead)
    stz a:.loword(taskYieldedHead)
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Frees the task pool. Unreferenced.
Task_FreePool:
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
    ldx a:.loword(taskPool)
    jsr Mem_Free
    plb
    plp
    pld
    rts

; Runs the task system until every spawned task has ended: installs the frame IRQ, keeps S
; in schedCallerStack, creates the idle task (descriptor 7E:600A) in front of the ready list
; and jumps into Task_Resume. Control comes back through Task_IdleMain, which returns from
; here once taskLiveCount is 0 (after releasing the IRQ).
Task_RunScheduler:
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
    jsr Irq_Install
    tsc
    sta a:.loword(schedCallerStack)
    sep #$20
    .a8
    ldx #$600A
    lda #$7E
    jsr Task_Create
    lda a:TaskBlock::id,x
    sta a:.loword(taskIdleId)
    rep #$20
    .a16
    lda a:.loword(taskReadyHead)
    sta a:TaskBlock::link,x
    jmp Task_Resume

; Idle task: yields (Task_WaitMessage with X = 0) until taskLiveCount is 0, then restores
; schedCallerStack, releases the IRQ and returns from Task_RunScheduler.
Task_IdleMain:
    rep #$20
    .a16
@waitLoop:
    .i16
    ldx #$0000
    jsr Task_WaitMessage
    lda a:.loword(taskLiveCount)
    bne @waitLoop
    lda a:.loword(schedCallerStack)
    tcs
    jsr Irq_Release
    plb
    plp
    pld
    rts

; Inserts task block X into the ready list (taskReadyHead) in ascending TaskBlock::priority,
; after the tasks of equal priority. X preserved.
Task_InsertReady:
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
    lda a:TaskBlock::priority,x
    phx
    ldx #$00A0
@findLoop:
    stx z:$01
    ldy a:TaskBlock::link,x
    beq @insert
    tyx
    cmp a:TaskBlock::priority,x
    bcs @findLoop
@insert:
    rep #$20
    .a16
    ldx z:$01
    lda a:TaskBlock::link,x
    sta z:$01
    pla
    sta a:TaskBlock::link,x
    tax
    lda z:$01
    sta a:TaskBlock::link,x
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Far wrapper of Task_Yield. Unreferenced.
Task_YieldFar:
    jsr Task_Yield
    rtl

; Suspends the current task (interrupts off; S saved in its block): with messages queued it
; goes back into the ready list (state 2), else onto taskYieldedHead (state 4, waiting).
; Falls into Task_SwitchNext / Task_Resume, which start the head of the ready list.
; Out, when the task runs again: X = the message taken from its queue (Msg_Take).
Task_Yield:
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
    ldx a:.loword(taskCurrent)
    tsc
    sta a:TaskBlock::savedStack,x
    sep #$20
    .a8
    ldy a:TaskBlock::messageQueue,x
    beq @noMessages
    lda #$02
    sta a:TaskBlock::state,x
    jsr Task_InsertReady
    bra Task_SwitchNext
@noMessages:
    lda #$04
    sta a:TaskBlock::state,x
    rep #$20
    .a16
    lda a:.loword(taskYieldedHead)
    sta a:TaskBlock::link,x
    stx a:.loword(taskYieldedHead)

; Takes the head of the ready list, creating a new idle task (7E:600A) when it is empty.
Task_SwitchNext:
    rep #$20
    .a16
    ldx a:.loword(taskReadyHead)
    bne Task_Resume
    sep #$20
    .a8
    .i16
    ldx #$600A
    lda #$7E
    jsr Task_Create
    lda a:TaskBlock::id,x
    sta a:.loword(taskIdleId)
    rep #$20
    .a16

; Makes task X current and switches to its stack. State 8 (new): starts its entry by RTL
; (stack from Task_InitStack); state $10 (ending): resets D and S to its stack page and
; starts its exit routine by RTL; otherwise state 1 and returns from its Task_Yield with X =
; the next queued message.
Task_Resume:
    lda a:TaskBlock::link,x
    sta a:.loword(taskReadyHead)
    stz a:TaskBlock::link,x
    stx a:.loword(taskCurrent)
    lda a:TaskBlock::savedStack,x
    tcs
    sep #$20
    .a8
    lda a:TaskBlock::state,x
    cmp #$08
    beq @startEntry
    cmp #$10
    beq @startExitRoutine
    lda #$01
    sta a:TaskBlock::state,x
    rep #$20
    .a16
    ldy a:TaskBlock::messageQueue,x
    tyx
    jsr Msg_Take
    ldy a:.loword(taskCurrent)
    sta a:TaskBlock::messageQueue,y
    plp
    plb
    plp
    pld
    rts
@startEntry:
    .a8
    lda #$01
    sta a:TaskBlock::state,x
    inc a:.loword(irqWindowCount)
    cli
    dec a:.loword(irqWindowCount)
    rtl
@startExitRoutine:
    rep #$20
    .a16
    tsc
    and #$FF00
    tcd
    clc
    adc #$00F6
    tcs
    lda z:$FD
    sta z:$F7
    sep #$20
    .a8
    lda z:$FF
    sta z:$F9
    lda #$01
    sta a:TaskBlock::state,x
    inc a:.loword(irqWindowCount)
    cli
    dec a:.loword(irqWindowCount)
    rtl

; Frees one task from taskDeadHead per call: its heap blocks, timers, message queue, held
; messages and private block, then clears it and gives back its block and stack slot
; (Task_FreeSlot).
Task_ReapDead:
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
    ldx a:.loword(taskDeadHead)
    beq @return
    lda a:TaskBlock::link,x
    sta a:.loword(taskDeadHead)
    stx z:$01
    lda a:TaskBlock::id,x
    jsr Mem_FreeOwnedBy
    ldx z:$01
    lda a:TaskBlock::id,x
    jsr Timer_FreeOwnedBy
    ldy z:$01
    ldx a:TaskBlock::messageQueue,y
    jsr Msg_FreeQueue
    ldx z:$01
    lda a:TaskBlock::id,x
    jsr Msg_FreeHeldBy
    ldy z:$01
    ldx a:TaskBlock::privateBlock,y
    beq @markFree
    jsr Mem_Free
@markFree:
    ldx z:$01
    lda #$0000
    sta a:TaskBlock::state,x
    stz a:TaskBlock::id,x
    jsr Task_FreeSlot
@return:
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; A task's entry or exit routine returns here (Task_InitStack puts it on the task stack):
; marks the current task ending (state $10), moves it to taskDeadHead, lowers taskLiveCount
; and switches to the next task.
Task_ReturnTrampoline:
    sep #$20
    .a8
    sei
    lda #$7F
    pha
    plb
    ldx a:.loword(taskCurrent)
    lda #$10
    sta a:TaskBlock::state,x
    rep #$20
    .a16
    lda a:.loword(taskDeadHead)
    sta a:TaskBlock::link,x
    stx a:.loword(taskDeadHead)
    dec a:.loword(taskLiveCount)
    jmp Task_SwitchNext

; Builds a new task's start frame at the top of its stack page (bank 0, DB = 0 inside):
; $F7 entry - 1 and bank, $FA Task_ReturnTrampoline - 1 (bank $7E), $FD exit - 1 and bank,
; so RTL from S = page + $F6 starts the entry. In: X = stack page, Y = task descriptor in bank 0
; (+0 entry, +2 bank, +4 exit routine).
Task_InitStack:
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
    rep #$20
    .a16
    lda #$AA21
    sta a:$00FA,x
    lda a:$0000,y
    dec a
    sta a:$00F7,x
    lda a:$0004,y
    dec a
    sta a:$00FD,x
    sep #$20
    .a8
    lda #$7E
    sta a:$00FC,x
    lda a:$0002,y
    sta a:$00F9,x
    sta a:$00FF,x
    plb
    plp
    pld
    rts

; Gives task block X a stack slot: the first free byte of taskSlotInUse (set to A), which
; gives the task id (2-21) and its stack page (id * $100, TaskBlock::savedStack = page + $F6),
; and builds the start frame (Task_InitStack). In: A low = creator id, X = block, Y = descriptor.
; Out: X = block, or 0 when all 20 slots are taken.
Task_AllocSlot:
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
    sty z:$04
    sta z:$01
    stx z:$02
    ldx #$00AA
    ldy #$0014
@scanLoop:
    lda a:$0000,x
    beq @claimSlot
    inx
    dey
    bne @scanLoop
    ldx #$0000
    bra @return
@claimSlot:
    lda z:$01
    sta a:$0000,x
    tya
    sec
    sbc #$17
    eor #$FF
    ldx z:$02
    sta a:TaskBlock::id,x
    dec a
    xba
    lda #$00
    rep #$20
    .a16
    clc
    adc #$01F6
    sta a:TaskBlock::savedStack,x
    sec
    sbc #$00F6
    tax
    ldy z:$04
    jsr Task_InitStack
    sep #$20
    .a8
    ldx z:$02
@return:
    rep #$20
    .a16
    tsc
    clc
    adc #$0005
    tcs
    plp
    pld
    rts

; Gives back task block X: clears its taskSlotInUse byte (from the page of savedStack) and
; pushes the block onto taskFreeHead.
Task_FreeSlot:
    phd
    php
    rep #$30
    .a16
    .i16
    txy
    lda a:TaskBlock::savedStack,x
    sec
    sbc #$0200
    and #$FF00
    xba
    clc
    adc #$00AA
    tax
    sep #$20
    .a8
    stz a:$0000,x
    rep #$20
    .a16
    lda a:.loword(taskFreeHead)
    sta a:TaskBlock::link,y
    sty a:.loword(taskFreeHead)
    plp
    pld
    rts

; Creates a task (not yet ready) from a 10-byte descriptor, copied to the frame: +0 entry,
; +2 bank, +3 priority, +4 exit routine, +8 private block size. Takes a block from taskFreeHead,
; sets creatorId (current task, or 1), stack slot, priority, state 8, a timer and the private
; block (Mem_AllocFilled, when the size is nonzero). In: A low = descriptor bank, X = address.
; Out: X = task block, 0 when none is free.
Task_Create:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$000B
    tcd
    tcs
    lda $0C,s
    sep #$20
    .a8
    ldy #$000A
    phy
    pha
    phx
    lda #$00
    pha
    rep #$20
    .a16
    tdc
    clc
    adc #$0004
    pha
    jsr Util_CopyFar
    tsc
    clc
    adc #$0008
    tcs
    ldx a:.loword(taskFreeHead)
    beq @return
    stx z:$02
    ldy a:TaskBlock::link,x
    sty a:.loword(taskFreeHead)
    stz a:TaskBlock::link,x
    sep #$20
    .a8
    lda #$01
    ldx a:.loword(taskCurrent)
    beq @storeCreator
    lda a:TaskBlock::id,x
@storeCreator:
    ldx z:$02
    sta a:TaskBlock::creatorId,x
    rep #$20
    .a16
    tdc
    clc
    adc #$0004
    tay
    sep #$20
    .a8
    lda a:TaskBlock::creatorId,x
    jsr Task_AllocSlot
    lda z:$07
    sta a:TaskBlock::priority,x
    lda #$08
    sta a:TaskBlock::state,x
    lda a:TaskBlock::id,x
    rep #$20
    .a16
    jsr Timer_Alloc
    txa
    ldx z:$02
    sta a:TaskBlock::timer,x
    ldx z:$0C
    beq @storeBlock
    jsr Mem_AllocFilled
@storeBlock:
    txa
    ldx z:$02
    sta a:TaskBlock::privateBlock,x
@return:
    tsc
    clc
    adc #$000D
    tcs
    plp
    pld
    rts

; Creates a task (Task_Create) and makes it ready, counting it in taskLiveCount; interrupts off
; meanwhile. In: A low = descriptor bank, X = descriptor. Out: X = task block (0 = failed),
; A low = its id.
Task_Spawn:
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
    php
    sei
    jsr Task_Create
    txa
    beq @return
    jsr Task_InsertReady
    lda a:TaskBlock::id,x
    inc a:.loword(taskLiveCount)
@return:
    plp
    plb
    plp
    pld
    rts

; Waits for a message with the current task's timer running (resume, yield, stop). A
; timer message (type $FF) is freed and X = 0 returned; else X = the message.
Task_WaitOnTimer:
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
    ldy a:.loword(taskCurrent)
    ldx a:TaskBlock::timer,y
    jsr Timer_Resume
    jsr Task_Yield
    phx
    ldy a:.loword(taskCurrent)
    ldx a:TaskBlock::timer,y
    jsr Timer_Stop
    plx
    beq Task_WaitMessageDone
    lda a:MsgRecord::kind,x
    and #$FF
    cmp #$FF
    bne @return
    jsr Msg_Free
    ldx #$0000
@return:
    plp
    plb
    plp
    pld
    rts

; Waits for a message with a timeout: X = frames on the task's timer; X = 0 just yields once
; (an empty queue is marked $FFFF so the task stays ready). Out: X = message, or 0 when the
; timeout or nothing came (the task's own $FF timer message is freed).
Task_WaitMessage:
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
    txa
    bne @startTimer
    ldx a:.loword(taskCurrent)
    lda a:TaskBlock::messageQueue,x
    bne @yield
    lda #$FFFF
    sta a:TaskBlock::messageQueue,x
    bra @yield
@startTimer:
    ldy a:.loword(taskCurrent)
    ldx a:TaskBlock::timer,y
    tay
    jsr Timer_Start
@yield:
    jsr Task_Yield
    phx
    ldy a:.loword(taskCurrent)
    ldx a:TaskBlock::timer,y
    jsr Timer_Stop
    plx
    beq Task_WaitMessageDone
    lda a:MsgRecord::kind,x
    and #$00FF
    cmp #$00FF
    bne Task_WaitMessageDone
    ldy a:.loword(taskCurrent)
    lda a:TaskBlock::timer,y
    cmp a:MsgRecord::payload+1,x
    bne Task_WaitMessageDone
    jsr Msg_Free
    ldx #$0000

Task_WaitMessageDone:
    plp
    plb
    plp
    pld
    rts

; Gives up the rest of the frame (from Irq_Handler): marks an empty message queue $FFFF so
; the current task stays ready, then Task_Yield. Out: X = a message taken from the queue, or 0.
Task_Preempt:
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
    ldx a:.loword(taskCurrent)
    lda a:TaskBlock::messageQueue,x
    bne @yield
    lda #$FFFF
    sta a:TaskBlock::messageQueue,x
@yield:
    jsr Task_Yield
    plp
    plb
    plp
    pld
    rts

; Wakes task X: when it is waiting (state 4) unlinks it from taskYieldedHead, sets state 2
; and inserts it into the ready list; a waiting task missing from that list gets state $80.
; Other states are left alone. X preserved.
Task_MakeReady:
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
    lda a:TaskBlock::state,x
    cmp #$04
    bne @return
    rep #$20
    .a16
    txa
    ldx #$00A2
@findLoop:
    cmp a:TaskBlock::link,x
    beq @unlink
    ldy a:TaskBlock::link,x
    tyx
    bne @findLoop
    tax
    sep #$20
    .a8
    lda #$80
    sta a:TaskBlock::state,x
    bra @return
@unlink:
    tay
    lda a:TaskBlock::link,y
    sta a:TaskBlock::link,x
    sep #$20
    lda #$02
    sta a:TaskBlock::state,y
    tyx
    jsr Task_InsertReady
@return:
    plb
    plp
    pld
    rts

; Kills a task: finds it, wakes it and sets state $10, so that its next run starts its exit
; routine (Task_Resume). In: A low = task id. Interrupts off meanwhile.
Task_Kill:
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
    php
    sei
    jsr Task_FindById
    cpx #$0000
    beq @return
    jsr Task_MakeReady
    lda #$10
    sta a:TaskBlock::state,x
@return:
    plp
    plb
    plp
    pld
    rts

; Out: A low = the current task's creatorId (1 when no task runs). X = taskCurrent.
Task_GetParentId:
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
    ldx a:.loword(taskCurrent)
    beq @return
    lda a:TaskBlock::creatorId,x
@return:
    plb
    plp
    pld
    rts

; Out: A low = the current task's id (1 when no task runs). X = taskCurrent.
Task_GetCurrentId:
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
    ldx a:.loword(taskCurrent)
    beq @return
    lda a:TaskBlock::id,x
@return:
    plb
    plp
    pld
    rts

; Finds the task block with an id. In: A low = id. Out: X = block, 0 when not found (or A = 0).
Task_FindById:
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
    beq @notFound
    sta z:$01
    ldy #$0014
    ldx a:.loword(taskPool)
@scanLoop:
    lda a:TaskBlock::id,x
    and #$00FF
    cmp z:$01
    beq @return
    clc
    txa
    adc #$0010
    tax
    dey
    bne @scanLoop
@notFound:
    ldx #$0000
@return:
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Points D at the current task's stack page (S & $1F00), so a task can keep variables at the
; bottom of its page. A is clobbered.
Task_SetDirectPage:
    php
    rep #$20
    .a16
    tsc
    and #$1F00
    tcd
    plp
    rts

; Out: X = the current task's private block (+8). Unreferenced.
Task_GetPrivateBlock:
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
    ldy a:.loword(taskCurrent)
    ldx a:TaskBlock::privateBlock,y
    plb
    plp
    pld
    rts

; Out: X = the current task's timer (+$C). Unreferenced.
Task_GetTimer:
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
    ldy a:.loword(taskCurrent)
    ldx a:TaskBlock::timer,y
    plb
    plp
    pld
    rts

; Boot set-up: clears and reserves 7F:0000-032D (Boot_ClearBss), unpacks BootData_Lz to 7E:5000,
; resets the PPU write queue and registers, Defer_Init, seeds the RNG from four SRAM words
; (30:6001/6401/6801/6C01 XORed), sets up the task, message, timer, pad, DMA, VRAM, palette,
; tile-area and tilemap systems, unpacks TitleFoliage_Lz (7E:2000), TitleLogo_Lz (7E:4000)
; and TitleFont_Lz (7E:4C00) and queues INIDISP = 0. DMAs run at once meanwhile
; (dmaRunImmediately).
Boot_Init:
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
    lda #$032E
    sec
    sbc #$0000
    tax
    jsr Boot_ClearBss
    lda #$007E
    ldy #$5000
    xba
    ora #^BootData_Lz
    ldx #.loword(BootData_Lz)
    jsl Lz_DecompressFar
    jsr Ppu_InitQueue
    jsr Ppu_LoadDefaults
    jsr Ppu_FlushQueue
    jsr Ppu_CommitShadow
    jsr Defer_Init
    inc a:.loword(dmaRunImmediately)
    lda f:$306001
    eor f:$306401
    eor f:$306801
    eor f:$306C01
    tax
    jsr Rng_Seed
    jsr Task_InitPool
    jsr Msg_InitPool
    jsr Timer_InitPool
    jsr Joy_Init
    jsr Dma_Init
    jsr Vram_Init
    jsr Pal_Init
    jsr Tile_InitAreas
    jsr Tmap_Init
    lda #$007E
    ldy #$2000
    xba
    ora #^TitleFoliage_Lz
    ldx #.loword(TitleFoliage_Lz)
    jsl Lz_DecompressFar
    lda #$007E
    ldy #$4000
    xba
    ora #^TitleLogo_Lz
    ldx #.loword(TitleLogo_Lz)
    jsl Lz_DecompressFar
    lda #$007E
    ldy #$4C00
    xba
    ora #^TitleFont_Lz
    ldx #.loword(TitleFont_Lz)
    jsl Lz_DecompressFar
    lda #$0000
    jsr Ppu_BeginWrite
    lda #$0000
    sta a:PpuWriteNode::value,x
    jsr Ppu_QueueWrite
    dec a:.loword(dmaRunImmediately)
    plb
    plp
    pld
    rts

; Sets and restores the data bank: no net effect. Called after the scheduler returns.
Boot_Finish:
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
    rts

; If tap-status bit 6 is set while the screen is at full brightness: sound command $F6, then
; toggles the pause marker every $30 frames (own timer), dropping pad messages and passing
; other messages back to itself, until the bit clears; removes the marker, sound command $F7.
; X preserved (Title_WaitForMessage's timeout).
Title_HandlePause:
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
    phx
    jsr Joy_GetTapStatus
    and #$40
    beq @return
    jsr Ppu_GetShadow
    lda a:<INIDISP,x
    cmp #$0F
    bne @return
    lda #$F6
    sta f:soundCommand
    jsl Sound_Command
    jsr Task_GetCurrentId
    jsr Timer_Alloc
    stx z:$02
    lda #$FF
    sta z:$01
@toggleMarker:
    lda z:$01
    jsr Title_UpdatePauseMarker
    ldy #$0030
    ldx z:$02
    jsr Timer_Start
@waitLoop:
    jsr Joy_GetTapStatus
    and #$40
    beq @unpaused
    jsr Msg_Receive
    lda a:MsgRecord::kind,x
    cmp #$FF
    beq @timerExpired
    cmp #$FE
    beq @dropPadMessage
    phx
    jsr Task_GetCurrentId
    plx
    jsr Msg_Send
    bra @waitLoop
@dropPadMessage:
    jsr Msg_Free
    bra @waitLoop
@timerExpired:
    jsr Msg_Free
    lda z:$01
    eor #$FF
    sta z:$01
    bra @toggleMarker
@unpaused:
    lda z:$01
    beq @freeTimer
    eor #$FF
    jsr Title_UpdatePauseMarker
@freeTimer:
    ldx z:$02
    jsr Timer_Free
    lda #$F7
    sta f:soundCommand
    jsl Sound_Command
@return:
    plx
    pla
    pla
    pla
    plp
    pld
    rts

; In: X = frames (0 = use the task's timer). Waits for a message after pause handling.
; A controller message ($FE) with payload 1 (button) returns A = 0, X = 0; other
; controller messages are dropped and the wait repeats. Out: X = message, or 0 with
; A = 1 on timeout.
Title_WaitForMessage:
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
@waitLoop:
    jsr Title_HandlePause
    cpx #$0000
    beq @waitTimer
    jsr Task_WaitMessage
    bra @checkMessage
@waitTimer:
    jsr Task_WaitOnTimer
@checkMessage:
    cpx #$0000
    beq @timedOut
    lda a:MsgRecord::kind,x
    sec
    sbc #$FE
    bne @return
    lda a:MsgRecord::payload+1,x
    cmp #$01
    beq @buttonPressed
    jsr Msg_Free
    ldx #$0000
    bra @waitLoop
@buttonPressed:
    jsr Msg_Free
    ldx #$0000
    lda #$00
    bra @return
@timedOut:
    lda #$01
@return:
    plb
    plp
    pld
    rts

; Boot entry (C1:4CF6): Boot_Init, runs the title task (descriptor 7E:6488) under the scheduler,
; then enters the game: Stub_Ui_Init, Stub_RingMenu_Init and JML Stub_Title_RunFileSelect.
Boot_Main:
    jsr Boot_Init
    .i16
    ldx #$6488
    .a8
    lda #$7E
    jsr Task_Spawn
    jsr Task_RunScheduler
    jsr Boot_Finish
    jsl Stub_Ui_Init
    jsl Stub_RingMenu_Init
    jml Stub_Title_RunFileSelect

; Alternative boot entry (C1:4D0B): Boot_Init and runs the second sequence (task 7E:5EC3)
; under the scheduler, then continues with Boot_Main (set-up again, title).
Boot_MainAlternate:
    jsr Boot_Init
    .i16
    ldx #$5EC3
    .a8
    lda #$7E
    jsr Task_Spawn
    jsr Task_RunScheduler
    jsr Boot_Finish
    jmp Boot_Main

; Zero-fills 7F:0000 to X - 1 (Util_Fill) and reserves that range as the first heap blocks
; (Mem_Alloc). In: X = size.
Boot_ClearBss:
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
    phx
    txy
    ldx #$0000
    lda #$00
    jsr Util_Fill
    plx
    jsr Mem_Alloc
    plb
    plp
    pld
    rts
