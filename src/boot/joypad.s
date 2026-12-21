; boot/joypad.s
; 7E:A1E2-7E:A826
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BOOT"

.export Irq_Install, Irq_Release, Joy_Init, Joy_Claim, Joy_Release, Joy_SetMask, Joy_SetNotifyTask
.export Joy_ClearNotifyTask, Joy_GetTapStatus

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
    bit #HVBJOY_VBLANK
    bne @waitVblankEnd
@waitVblank:
    lda f:HVBJOY
    bit #HVBJOY_VBLANK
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
@padsLeft = $01
@taskId = $02                           ; Task_GetCurrentId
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
    sta z:@taskId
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
    lda z:@taskId
    sta a:JoyPadRecord::owner,x
    bra @return
@claimAll:
    lda #$05
    sta z:@padsLeft
    ldx a:.loword(joyPads)
@claimLoop:
    lda z:@taskId
    sta a:JoyPadRecord::owner,x
    clc
    rep #$20
    .a16
    txa
    adc #$0010
    tax
    sep #$20
    .a8
    dec z:@padsLeft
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
@padsLeft = $01
@taskId = $02                           ; Task_GetCurrentId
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
    sta z:@taskId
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
    sta z:@padsLeft
    ldx a:.loword(joyPads)
@releaseLoop:
    lda z:@taskId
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
    dec z:@padsLeft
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
@mask = $01                             ; X at entry
@enteredA = $03                         ; stack: A at entry, the copy the prologue pushed
@taskId = $03                           ; Task_GetCurrentId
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
    stx z:@mask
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
    lda z:@mask
    sta a:JoyPadRecord::pressMask,x
    bra @return
@ownedPads:
    jsr Task_GetCurrentId
    and #$00FF
    sta z:@taskId
    ldy #$0005
    ldx a:.loword(joyPads)
@padLoop:
    lda a:JoyPadRecord::owner,x
    and #$00FF
    cmp z:@taskId
    bne @nextPad
    lda z:@mask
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
@mask = $01                             ; X at entry
@enteredA = $03                         ; stack: A at entry, the copy the prologue pushed
@taskId = $03                           ; Task_GetCurrentId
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
    stx z:@mask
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
    lda z:@mask
    sta a:JoyPadRecord::releaseMask,x
    bra @return
@ownedPads:
    jsr Task_GetCurrentId
    and #$00FF
    sta z:@taskId
    ldy #$0005
    ldx a:.loword(joyPads)
@padLoop:
    lda a:JoyPadRecord::owner,x
    and #$00FF
    cmp z:@taskId
    bne @nextPad
    lda z:@mask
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
; status was pulled, so it gets the saved P byte, not the status. Out: A = new status,
; but 0 when it changed while joyNotifyTask is 0.
Joy_PollTapStatus:
@savedP = $01                           ; stack: read for payload+2 after the status was pulled (retail slip)
@tapStatus = $01                        ; stack: detection bits: port 1 bit 0, port 2 bit 1, cleared by the latch-low polls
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
    sta z:<JOYSER0
    ldy #$0008
@pollPort1High:
    lda z:<JOYSER0
    and #$02
    beq @port1HighDone
    dey
    bne @pollPort1High
@port1HighDone:
    pha
    ldy #$0008
@pollPort2High:
    lda z:<JOYSER1
    and #$02
    beq @combineHigh
    dey
    bne @pollPort2High
@combineHigh:
    asl a
    ora @tapStatus,s
    sta @tapStatus,s
    stz z:<JOYSER0
    ldy #$0008
@pollPort1Low:
    lda z:<JOYSER0
    and #$02
    beq @port1LowDone
    dey
    bne @pollPort1Low
    eor #$FF
    and @tapStatus,s
    sta @tapStatus,s
@port1LowDone:
    ldy #$0008
@pollPort2Low:
    lda z:<JOYSER1
    and #$02
    beq @storeStatus
    dey
    bne @pollPort2Low
    asl a
    eor #$FF
    and @tapStatus,s
    sta @tapStatus,s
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
    lda @savedP,s
    sta a:MsgRecord::payload+2,x
    lda a:.loword(joyNotifyTask)
    jsr Msg_Send
    lda a:.loword(joyTapStatus)
@return:
    plp
    pld
    rts

; Port-1 reader for a plain pad: Out: A = JOY1 (auto-read). Also stores 0 to 00:0094 (DB = 0),
; not to joyForcedBits (7F:0094). Entry 0 of Joy_Port1ReadHandlers. Returns with P = 0:
; the 16-bit clear of the 4-byte frame's line2Word also zeroes the saved P byte.
Joy_ReadPort1Auto:
@padWord = $02
@line2Word = $04                        ; 0, stored to 00:0094; high byte is the saved P (clearing it makes PLP give P = 0)
@returnA = $04                          ; stack: the epilogue's PLA pulls it into A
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
    stz z:@padWord
    stz z:@line2Word
    lda f:JOY1L
    sta z:@padWord
    lda z:@line2Word
    sta a:$0094
    lda z:@padWord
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
@bitsLeft = $01
@padWord = $02                          ; data line 1
@line2Word = $04                        ; data line 2 (stored to 00:0094)
@returnA = $04                          ; stack: the epilogue's PLA pulls it into A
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
    stz z:@padWord
    stz z:@line2Word
    sep #$20
    .a8
    lda #$BF
    sta f:WRIO
    lda #$10
    sta z:@bitsLeft
@bitLoop:
    lda a:JOYSER0
    ror a
    rep #$20
    .a16
    rol z:@padWord
    ror a
    rol z:@line2Word
    sep #$20
    .a8
    dec z:@bitsLeft
    bne @bitLoop
    lda #$FF
    sta f:WRIO
    rep #$20
    .a16
    lda z:@line2Word
    sta a:$0094
    lda z:@padWord
    plb
    sta @returnA,s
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
; not to joyForcedBits. Entry 0 of Joy_Port2ReadHandlers. Returns with P = 0, as
; Joy_ReadPort1Auto.
Joy_ReadPort2Auto:
@padWord = $02
@line2Word = $04                        ; 0, stored to 00:0094; high byte is the saved P (clearing it makes PLP give P = 0)
@returnA = $04                          ; stack: the epilogue's PLA pulls it into A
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
    stz z:@padWord
    stz z:@line2Word
    lda f:JOY2L
    sta z:@padWord
    lda z:@line2Word
    sta a:$0094
    lda z:@padWord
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
@bitsLeft = $01
@padWord = $02                          ; data line 1
@line2Word = $04                        ; data line 2 (stored to 00:0094)
@returnA = $04                          ; stack: the epilogue's PLA pulls it into A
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
    stz z:@padWord
    stz z:@line2Word
    sep #$20
    .a8
    lda #$7F
    sta f:WRIO
    lda #$10
    sta z:@bitsLeft
@bitLoop:
    lda a:JOYSER1
    ror a
    rep #$20
    .a16
    rol z:@padWord
    ror a
    rol z:@line2Word
    sep #$20
    .a8
    dec z:@bitsLeft
    bne @bitLoop
    lda #$FF
    sta f:WRIO
    rep #$20
    .a16
    lda z:@line2Word
    sta a:$0094
    lda z:@padWord
    plb
    sta @returnA,s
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
@padsLeft = $01                         ; 5 - padsLeft = pad number
@releasedCandidates = $03               ; held word ^ $FFF0: buttons up now
@heldNow = $05                          ; Joy_ReadPad word, 0 when no pad
@padIndex = $07                         ; pad * 2 (Joy_ReadPad argument)
@pad = $09                              ; JoyPadRecord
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
    sta z:@padsLeft
    ldx #$0000
    ldy a:.loword(joyPads)
@padLoop:
    stx z:@padIndex
    sty z:@pad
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
    sta z:@heldNow
    eor #$FFF0
    sta z:@releasedCandidates
    lda a:JoyPadRecord::held,y
    eor z:@heldNow
    and z:@heldNow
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
    sbc z:@padsLeft
    sta a:MsgRecord::payload+2,x
    rep #$20
    .a16
    ldy z:@pad
    lda a:JoyPadRecord::pressed,y
    and a:JoyPadRecord::pressMask,y
    sta a:MsgRecord::payload+3,x
    lda a:JoyPadRecord::owner,y
    jsr Msg_Send
    ldy z:@pad
@checkReleased:
    lda a:JoyPadRecord::held,y
    eor z:@heldNow
    and z:@releasedCandidates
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
    sbc z:@padsLeft
    sta a:MsgRecord::payload+2,x
    rep #$20
    .a16
    ldy z:@pad
    lda a:JoyPadRecord::released,y
    and a:JoyPadRecord::releaseMask,y
    sta a:MsgRecord::payload+3,x
    lda a:JoyPadRecord::owner,y
    jsr Msg_Send
    ldy z:@pad
@markConnected:
    sep #$20
    .a8
    lda #$01
    sta a:JoyPadRecord::connected,y
    rep #$20
    .a16
    bra @storeHeld
@noPad:
    stz z:@heldNow
    sep #$20
    .a8
    lda #$00
    sta a:JoyPadRecord::connected,y
    rep #$20
    .a16
@storeHeld:
    lda z:@heldNow
    sta a:JoyPadRecord::held,y
    ldx z:@padIndex
    inx
    inx
    clc
    tya
    adc #$0010
    tay
    dec z:@padsLeft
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

; Out: A = joyTapStatus (bit 6: a multitap in controller port 1, see Title_HoldWhileTapInPort1).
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
