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

; In: A = block row, X = task to ask. Sends message type 3 with the row and waits for
; the reply; if its payload is non-zero, re-uploads the palette and restarts the output
; tiles for row * $20 tiles.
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
    sta a:.loword(ram_7F0003),x
    lda z:$03
    sta a:.loword(ram_7F0004),x
    lda z:$01
    jsr Msg_Send
    jsr Msg_Receive
    lda a:.loword(ram_7F0003),x
    beq @loc_7E9FFC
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
@loc_7E9FFC:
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

; In: A = creator task, X = bit stream. Decodes 12 rows of 16 macroblocks (DB = 0); the
; high byte of the creator word seeds the luminance DC (00:0110). Stream in 00:0116.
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
@loc_7EA039:
    ldx z:$05
    jsr Pic_RequestRow
    lda #$0010
    sta z:$01
@loc_7EA043:
    jsr Pic_DecodeMacroblock
    jsr Pic_ConvertMacroblock
    dec z:$01
    bne @loc_7EA043
    lda z:$03
    inc a
    sta z:$03
    cmp #$000C
    bne @loc_7EA039
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Allocates $600 bytes for the Huffman tree (7F:008A).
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

; In: A = bank, X = address of the tree description. Reads a node count and, per node,
; two child bytes, turned into pointers into the node table (values past the node
; range become leaf slots); then the leaf values. Out: A = first word of the stream.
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
@loc_7EA0C8:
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
    bcc @loc_7EA0E4
    sec
    sbc z:$0A
    lsr a
    clc
    adc z:$0A
@loc_7EA0E4:
    sta a:.loword(ram_7F0000),x
    lda z:$0D
    and #$00FF
    inc a
    asl a
    asl a
    clc
    adc z:$08
    cmp z:$0A
    bcc @loc_7EA0FD
    sec
    sbc z:$0A
    lsr a
    clc
    adc z:$0A
@loc_7EA0FD:
    sta a:.loword(ram_7F0002),x
    clc
    txa
    adc #$0004
    tax
    dec z:$04
    bne @loc_7EA0C8
    lda z:$06
    sta z:$04
    ldx z:$0A
@loc_7EA110:
    lda [$01],y
    iny
    and #$00FF
    sta a:.loword(ram_7F0000),x
    inx
    inx
    dec z:$04
    bne @loc_7EA110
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
    sta a:.loword(ram_7F0002),x
    rep #$20
    .a16
    tya
    sta a:.loword(ram_7F0000),x
    stz a:.loword(ram_7F0004),x
    stz a:.loword(ram_7F0006),x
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
    lda a:.loword(ram_7F0000),x
    sta z:$01
    lda a:.loword(ram_7F0002),x
    sta z:$03
    ldy a:.loword(huffTree)
@loc_7EA166:
    lda a:.loword(ram_7F0006),x
    bit #$00FF
    bne @loc_7EA17F
    clc
    adc #$0010
    sta a:.loword(ram_7F0006),x
    lda [$01]
    xba
    sta a:.loword(ram_7F0004),x
    inc z:$01
    inc z:$01
@loc_7EA17F:
    dec a:.loword(ram_7F0006),x
    asl a:.loword(ram_7F0004),x
    bcc @loc_7EA189
    iny
    iny
@loc_7EA189:
    lda a:.loword(ram_7F0000),y
    tay
    lda a:.loword(ram_7F0000),y
    bit #$FF00
    bne @loc_7EA166
    tay
    lda z:$01
    sta a:.loword(ram_7F0000),x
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
    lda a:.loword(ram_7F0007),x
    bit #$80
    bne @loc_7EA1BF
    jsr Huff_DecodeSymbol
    sta a:.loword(ram_7F0007),x
@loc_7EA1BF:
    bit #$80
    beq @loc_7EA1CE
    dec a
    sta a:.loword(ram_7F0007),x
    lda #$00
    xba
    lda #$00
    bra @loc_7EA1DE
@loc_7EA1CE:
    bit #$40
    beq @loc_7EA1DA
    ora #$80
    xba
    lda #$FF
    xba
    bra @loc_7EA1DE
@loc_7EA1DA:
    xba
    lda #$00
    xba
@loc_7EA1DE:
    plb
    plp
    pld
    rts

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
    sta f:ram_7E0104
    lda #$66
    sta f:ram_7E0105
    lda #$A2
    sta f:ram_7E0106
    lda #$7E
    sta f:ram_7E0107
    lda #$40
    sta f:nmiVector
    inc a:.loword(irqUseCount)
    lda f:TIMEUP
    lda f:RDNMI
@loc_7EA221:
    lda f:HVBJOY
    bit #$80
    bne @loc_7EA221
@loc_7EA229:
    lda f:HVBJOY
    bit #$80
    beq @loc_7EA229
    lda a:.loword(nmitimenShadow)
    ora #$20
    sta a:.loword(nmitimenShadow)
    sta f:NMITIMEN
    plb
    plp
    pld
    rts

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
    beq @loc_7EA256
    dec a:.loword(irqUseCount)
    bne @loc_7EA262
@loc_7EA256:
    lda a:.loword(nmitimenShadow)
    and #$DF
    sta a:.loword(nmitimenShadow)
    sta f:NMITIMEN
@loc_7EA262:
    plb
    plp
    pld
    rts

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
    bne @loc_7EA286
    jmp @loc_7EA2E2
@loc_7EA286:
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
@loc_7EA29F:
    lda z:<RDNMI
    and #$80
    beq @loc_7EA29F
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
    beq @loc_7EA2E2
    phx
    jsr Task_GetCurrentId
    plx
    jsr Msg_SendFront
@loc_7EA2E2:
    rep #$20
    .a16
    ply
    plx
    pla
    plb
    plp
    pld
    rti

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
    sta a:.loword(ram_7F0001),x
    plp
    pld
    rts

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
    bcs @loc_7EA385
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
    sta a:.loword(ram_7F0001),x
    bra @loc_7EA39F
@loc_7EA385:
    lda #$05
    sta z:$01
    ldx a:.loword(joyPads)
@loc_7EA38C:
    lda z:$02
    sta a:.loword(ram_7F0001),x
    clc
    rep #$20
    .a16
    txa
    adc #$0010
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_7EA38C
@loc_7EA39F:
    plb
    pla
    pla
    plp
    pld
    rts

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
    bcs @loc_7EA3D7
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
    stz a:.loword(ram_7F0001),x
    bra @loc_7EA3F6
@loc_7EA3D7:
    lda #$05
    sta z:$01
    ldx a:.loword(joyPads)
@loc_7EA3DE:
    lda z:$02
    cmp a:.loword(ram_7F0001),x
    bne @loc_7EA3E8
    stz a:.loword(ram_7F0001),x
@loc_7EA3E8:
    clc
    rep #$20
    .a16
    txa
    adc #$0010
    tax
    sep #$20
    .a8
    dec z:$01
    bne @loc_7EA3DE
@loc_7EA3F6:
    plb
    pla
    pla
    plp
    pld
    rts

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
    bcs @loc_7EA42F
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:.loword(joyPads)
    tax
    lda z:$01
    sta a:.loword(ram_7F0008),x
    bra @loc_7EA455
@loc_7EA42F:
    jsr Task_GetCurrentId
    and #$00FF
    sta z:$03
    ldy #$0005
    ldx a:.loword(joyPads)
@loc_7EA43D:
    lda a:.loword(ram_7F0001),x
    and #$00FF
    cmp z:$03
    bne @loc_7EA44C
    lda z:$01
    sta a:.loword(ram_7F0008),x
@loc_7EA44C:
    clc
    txa
    adc #$0010
    tax
    dey
    bne @loc_7EA43D
@loc_7EA455:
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

; As Joy_SetMask for the pad record's second mask (+$A): A = pad 0-4, or 5 = every pad
; owned by the current task; X = mask. Unreferenced.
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
    bcs @loc_7EA492
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:.loword(joyPads)
    tax
    lda z:$01
    sta a:.loword(ram_7F000A),x
    bra @loc_7EA4B8
@loc_7EA492:
    jsr Task_GetCurrentId
    and #$00FF
    sta z:$03
    ldy #$0005
    ldx a:.loword(joyPads)
@loc_7EA4A0:
    lda a:.loword(ram_7F0001),x
    and #$00FF
    cmp z:$03
    bne @loc_7EA4AF
    lda z:$01
    sta a:.loword(ram_7F000A),x
@loc_7EA4AF:
    clc
    txa
    adc #$0010
    tax
    dey
    bne @loc_7EA4A0
@loc_7EA4B8:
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

; Makes the current task the receiver of tap-status messages (7F:0097).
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

; Polls the multitap detection lines: with WRIO = $FF and = $00, reads bit 1 of JOYSER0
; and JOYSER1 up to 8 times each; the result (bits 5 and 6) goes to 7F:0096. When it
; changes, sends message type $FE, payload 3 and the status to the task in 7F:0097.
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
@loc_7EA500:
    lda z:$16
    and #$02
    beq @loc_7EA509
    dey
    bne @loc_7EA500
@loc_7EA509:
    pha
    ldy #$0008
@loc_7EA50D:
    lda z:$17
    and #$02
    beq @loc_7EA516
    dey
    bne @loc_7EA50D
@loc_7EA516:
    asl a
    ora $01,s
    sta $01,s
    stz z:$16
    ldy #$0008
@loc_7EA520:
    lda z:$16
    and #$02
    beq @loc_7EA52F
    dey
    bne @loc_7EA520
    eor #$FF
    and $01,s
    sta $01,s
@loc_7EA52F:
    ldy #$0008
@loc_7EA532:
    lda z:$17
    and #$02
    beq @loc_7EA542
    dey
    bne @loc_7EA532
    asl a
    eor #$FF
    and $01,s
    sta $01,s
@loc_7EA542:
    pla
    asl a
    asl a
    asl a
    asl a
    asl a
    cmp a:.loword(joyTapStatus)
    beq @loc_7EA570
    sta a:.loword(joyTapStatus)
    lda a:.loword(joyNotifyTask)
    beq @loc_7EA570
    jsr Msg_Alloc
    lda #$FE
    sta a:.loword(ram_7F0002),x
    lda #$03
    sta a:.loword(ram_7F0004),x
    lda $01,s
    sta a:.loword(ram_7F0005),x
    lda a:.loword(joyNotifyTask)
    jsr Msg_Send
    lda a:.loword(joyTapStatus)
@loc_7EA570:
    plp
    pld
    rts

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

; Port-1 reader for the second pad of the port: JOY3 | 7F:0094. Table 7E:A60D.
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
@loc_7EA5D6:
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
    bne @loc_7EA5D6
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

; Port-1 reader for no pad: returns 7F:0094. Table 7E:A60D.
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

data_7EA60D:
    .addr .loword(Joy_ReadPort1Auto)
    .addr .loword(Joy_ReadPort1Data2)
    .addr .loword(Joy_ReadPort1Serial)
    .addr .loword(Joy_ReadPort1None)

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

; Port-2 reader for the second pad of the port: JOY4 | 7F:0094. Table 7E:A6AF.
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
@loc_7EA678:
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
    bne @loc_7EA678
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

; Port-2 reader for no pad: returns 7F:0094. Table 7E:A6AF.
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

data_7EA6AF:
    .addr .loword(Joy_ReadPort2Auto)
    .addr .loword(Joy_ReadPort2Data2)
    .addr .loword(Joy_ReadPort2Serial)
    .addr .loword(Joy_ReadPort2None)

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
    beq @loc_7EA6D8
    cpx #$0008
    bcs @loc_7EA6CE
    jsr (.loword(data_7EA60D),x)
    bra @loc_7EA6FC
@loc_7EA6CE:
    sec
    rep #$20
    .a16
    txa
    sbc #$0006
    tax
    sep #$20
    .a8
@loc_7EA6D8:
    cpx #$0000
    beq @loc_7EA6E8
    bit #$80
    beq @loc_7EA6E8
    dex
    dex
    jsr (.loword(data_7EA6AF),x)
    bra @loc_7EA6FC
@loc_7EA6E8:
    rep #$20
    .a16
    cpx #$0002
    beq @loc_7EA6F1
    bcs @loc_7EA6F7
@loc_7EA6F1:
    lda f:JOY1L,x
    bra @loc_7EA6FA
@loc_7EA6F7:
    lda #$0001
@loc_7EA6FA:
    sep #$20
    .a8
@loc_7EA6FC:
    plp
    pld
    rts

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
    bne @loc_7EA71E
    jmp @loc_7EA80A
@loc_7EA71E:
    jsr Joy_PollTapStatus
    lda #$0005
    sta z:$01
    ldx #$0000
    ldy a:.loword(joyPads)
@loc_7EA72C:
    stx z:$07
    sty z:$09
    jsr Joy_ReadPad
    cmp #$3030
    beq @loc_7EA740
    bit #$000F
    beq @loc_7EA74B
    jmp @loc_7EA7E9
@loc_7EA740:
    lda #$0000
    pha
    lda f:data_C0FFFC
    dec a
    pha
    rtl
@loc_7EA74B:
    sta z:$05
    eor #$FFF0
    sta z:$03
    lda a:.loword(ram_7F0002),y
    eor z:$05
    and z:$05
    sta a:.loword(ram_7F0004),y
    and a:.loword(ram_7F0008),y
    beq @loc_7EA798
    lda a:.loword(ram_7F0001),y
    and #$00FF
    cmp #$0002
    bcc @loc_7EA798
    jsr Msg_Alloc
    sep #$20
    .a8
    lda #$FE
    sta a:.loword(ram_7F0002),x
    lda #$01
    sta a:.loword(ram_7F0004),x
    lda #$05
    sec
    sbc z:$01
    sta a:.loword(ram_7F0005),x
    rep #$20
    .a16
    ldy z:$09
    lda a:.loword(ram_7F0004),y
    and a:.loword(ram_7F0008),y
    sta a:.loword(ram_7F0006),x
    lda a:.loword(ram_7F0001),y
    jsr Msg_Send
    ldy z:$09
@loc_7EA798:
    lda a:.loword(ram_7F0002),y
    eor z:$05
    and z:$03
    sta a:.loword(ram_7F0006),y
    and a:.loword(ram_7F000A),y
    beq @loc_7EA7DE
    lda a:.loword(ram_7F0001),y
    and #$00FF
    cmp #$0002
    bcc @loc_7EA7DE
    jsr Msg_Alloc
    sep #$20
    .a8
    lda #$FE
    sta a:.loword(ram_7F0002),x
    lda #$02
    sta a:.loword(ram_7F0004),x
    lda #$05
    sec
    sbc z:$01
    sta a:.loword(ram_7F0005),x
    rep #$20
    .a16
    ldy z:$09
    lda a:.loword(ram_7F0006),y
    and a:.loword(ram_7F000A),y
    sta a:.loword(ram_7F0006),x
    lda a:.loword(ram_7F0001),y
    jsr Msg_Send
    ldy z:$09
@loc_7EA7DE:
    sep #$20
    .a8
    lda #$01
    sta a:.loword(ram_7F0000),y
    rep #$20
    .a16
    bra @loc_7EA7F4
@loc_7EA7E9:
    stz z:$05
    sep #$20
    .a8
    lda #$00
    sta a:.loword(ram_7F0000),y
    rep #$20
    .a16
@loc_7EA7F4:
    lda z:$05
    sta a:.loword(ram_7F0002),y
    ldx z:$07
    inx
    inx
    clc
    tya
    adc #$0010
    tay
    dec z:$01
    beq @loc_7EA80A
    jmp @loc_7EA72C
@loc_7EA80A:
    plb
    tsc
    clc
    adc #$000A
    tcs
    plp
    pld
    rts

; Out: A = the tap status (7F:0096; bit 6 is the pause condition, see Title_HandlePause).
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
@loc_7EA848:
    txa
    clc
    adc #$0010
    sta a:.loword(ram_7F0000),x
    tax
    dey
    bne @loc_7EA848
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
    lda a:.loword(ram_7F0004),x
    sta a:.loword(taskIdleId)
    rep #$20
    .a16
    lda a:.loword(taskReadyHead)
    sta a:.loword(ram_7F0000),x
    jmp loc_7EA961

Task_IdleMain:
    rep #$20
    .a16
@loc_7EA8C0:
    .i16
    ldx #$0000
    jsr Task_WaitMessage
    lda a:.loword(taskLiveCount)
    bne @loc_7EA8C0
    lda a:.loword(schedCallerStack)
    tcs
    jsr Irq_Release
    plb
    plp
    pld
    rts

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
    lda a:.loword(ram_7F0003),x
    phx
    ldx #$00A0
@loc_7EA8E6:
    stx z:$01
    ldy a:.loword(ram_7F0000),x
    beq @loc_7EA8F3
    tyx
    cmp a:.loword(ram_7F0003),x
    bcs @loc_7EA8E6
@loc_7EA8F3:
    rep #$20
    .a16
    ldx z:$01
    lda a:.loword(ram_7F0000),x
    sta z:$01
    pla
    sta a:.loword(ram_7F0000),x
    tax
    lda z:$01
    sta a:.loword(ram_7F0000),x
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

Task_YieldFar:
    jsr Task_Yield
    rtl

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
    sta a:.loword(ram_7F0006),x
    sep #$20
    .a8
    ldy a:.loword(ram_7F000A),x
    beq @loc_7EA938
    lda #$02
    sta a:.loword(ram_7F0002),x
    jsr Task_InsertReady
    bra loc_7EA948
@loc_7EA938:
    lda #$04
    sta a:.loword(ram_7F0002),x
    rep #$20
    .a16
    lda a:.loword(taskYieldedHead)
    sta a:.loword(ram_7F0000),x
    stx a:.loword(taskYieldedHead)

loc_7EA948:
    rep #$20
    .a16
    ldx a:.loword(taskReadyHead)
    bne loc_7EA961
    sep #$20
    .a8
    .i16
    ldx #$600A
    lda #$7E
    jsr Task_Create
    lda a:.loword(ram_7F0004),x
    sta a:.loword(taskIdleId)
    rep #$20
    .a16

loc_7EA961:
    lda a:.loword(ram_7F0000),x
    sta a:.loword(taskReadyHead)
    stz a:.loword(ram_7F0000),x
    stx a:.loword(taskCurrent)
    lda a:.loword(ram_7F0006),x
    tcs
    sep #$20
    .a8
    lda a:.loword(ram_7F0002),x
    cmp #$08
    beq @loc_7EA997
    cmp #$10
    beq @loc_7EA9A4
    lda #$01
    sta a:.loword(ram_7F0002),x
    rep #$20
    .a16
    ldy a:.loword(ram_7F000A),x
    tyx
    jsr Msg_Take
    ldy a:.loword(taskCurrent)
    sta a:.loword(ram_7F000A),y
    plp
    plb
    plp
    pld
    rts
@loc_7EA997:
    .a8
    lda #$01
    sta a:.loword(ram_7F0002),x
    inc a:.loword(ram_7F008E)
    cli
    dec a:.loword(ram_7F008E)
    rtl
@loc_7EA9A4:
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
    sta a:.loword(ram_7F0002),x
    inc a:.loword(ram_7F008E)
    cli
    dec a:.loword(ram_7F008E)
    rtl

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
    beq @loc_7EAA1A
    lda a:.loword(ram_7F0000),x
    sta a:.loword(taskDeadHead)
    stx z:$01
    lda a:.loword(ram_7F0004),x
    jsr Mem_FreeOwnedBy
    ldx z:$01
    lda a:.loword(ram_7F0004),x
    jsr Timer_FreeOwnedBy
    ldy z:$01
    ldx a:.loword(ram_7F000A),y
    jsr Msg_FreeQueue
    ldx z:$01
    lda a:.loword(ram_7F0004),x
    jsr Msg_FreeHeldBy
    ldy z:$01
    ldx a:.loword(ram_7F0008),y
    beq @loc_7EAA0C
    jsr Mem_Free
@loc_7EAA0C:
    ldx z:$01
    lda #$0000
    sta a:.loword(ram_7F0002),x
    stz a:.loword(ram_7F0004),x
    jsr Task_FreeSlot
@loc_7EAA1A:
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

Task_ReturnTrampoline:
    sep #$20
    .a8
    sei
    lda #$7F
    pha
    plb
    ldx a:.loword(taskCurrent)
    lda #$10
    sta a:.loword(ram_7F0002),x
    rep #$20
    .a16
    lda a:.loword(taskDeadHead)
    sta a:.loword(ram_7F0000),x
    stx a:.loword(taskDeadHead)
    dec a:.loword(taskLiveCount)
    jmp loc_7EA948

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
@loc_7EAA93:
    lda a:.loword(ram_7F0000),x
    beq @loc_7EAAA1
    inx
    dey
    bne @loc_7EAA93
    ldx #$0000
    bra @loc_7EAACC
@loc_7EAAA1:
    lda z:$01
    sta a:.loword(ram_7F0000),x
    tya
    sec
    sbc #$17
    eor #$FF
    ldx z:$02
    sta a:.loword(ram_7F0004),x
    dec a
    xba
    lda #$00
    rep #$20
    .a16
    clc
    adc #$01F6
    sta a:.loword(ram_7F0006),x
    sec
    sbc #$00F6
    tax
    ldy z:$04
    jsr Task_InitStack
    sep #$20
    .a8
    ldx z:$02
@loc_7EAACC:
    rep #$20
    .a16
    tsc
    clc
    adc #$0005
    tcs
    plp
    pld
    rts

Task_FreeSlot:
    phd
    php
    rep #$30
    .a16
    .i16
    txy
    lda a:.loword(ram_7F0006),x
    sec
    sbc #$0200
    and #$FF00
    xba
    clc
    adc #$00AA
    tax
    sep #$20
    .a8
    stz a:.loword(ram_7F0000),x
    rep #$20
    .a16
    lda a:.loword(taskFreeHead)
    sta a:.loword(ram_7F0000),y
    sty a:.loword(taskFreeHead)
    plp
    pld
    rts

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
    beq @loc_7EAB7F
    stx z:$02
    ldy a:.loword(ram_7F0000),x
    sty a:.loword(taskFreeHead)
    stz a:.loword(ram_7F0000),x
    sep #$20
    .a8
    lda #$01
    ldx a:.loword(taskCurrent)
    beq @loc_7EAB45
    lda a:.loword(ram_7F0004),x
@loc_7EAB45:
    ldx z:$02
    sta a:.loword(ram_7F0005),x
    rep #$20
    .a16
    tdc
    clc
    adc #$0004
    tay
    sep #$20
    .a8
    lda a:.loword(ram_7F0005),x
    jsr Task_AllocSlot
    lda z:$07
    sta a:.loword(ram_7F0003),x
    lda #$08
    sta a:.loword(ram_7F0002),x
    lda a:.loword(ram_7F0004),x
    rep #$20
    .a16
    jsr Timer_Alloc
    txa
    ldx z:$02
    sta a:.loword(ram_7F000C),x
    ldx z:$0C
    beq @loc_7EAB79
    jsr Mem_AllocFilled
@loc_7EAB79:
    txa
    ldx z:$02
    sta a:.loword(ram_7F0008),x
@loc_7EAB7F:
    tsc
    clc
    adc #$000D
    tcs
    plp
    pld
    rts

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
    beq @loc_7EABA8
    jsr Task_InsertReady
    lda a:.loword(ram_7F0004),x
    inc a:.loword(taskLiveCount)
@loc_7EABA8:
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
    ldx a:.loword(ram_7F000C),y
    jsr Timer_Resume
    jsr Task_Yield
    phx
    ldy a:.loword(taskCurrent)
    ldx a:.loword(ram_7F000C),y
    jsr Timer_Stop
    plx
    beq loc_7EAC3F
    lda a:.loword(ram_7F0002),x
    and #$FF
    cmp #$FF
    bne @loc_7EABE2
    jsr Msg_Free
    ldx #$0000
@loc_7EABE2:
    plp
    plb
    plp
    pld
    rts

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
    bne @loc_7EAC09
    ldx a:.loword(taskCurrent)
    lda a:.loword(ram_7F000A),x
    bne @loc_7EAC13
    lda #$FFFF
    sta a:.loword(ram_7F000A),x
    bra @loc_7EAC13
@loc_7EAC09:
    ldy a:.loword(taskCurrent)
    ldx a:.loword(ram_7F000C),y
    tay
    jsr Timer_Start
@loc_7EAC13:
    jsr Task_Yield
    phx
    ldy a:.loword(taskCurrent)
    ldx a:.loword(ram_7F000C),y
    jsr Timer_Stop
    plx
    beq loc_7EAC3F
    lda a:.loword(ram_7F0002),x
    and #$00FF
    cmp #$00FF
    bne loc_7EAC3F
    ldy a:.loword(taskCurrent)
    lda a:.loword(ram_7F000C),y
    cmp a:.loword(ram_7F0004),x
    bne loc_7EAC3F
    jsr Msg_Free
    ldx #$0000

loc_7EAC3F:
    plp
    plb
    plp
    pld
    rts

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
    lda a:.loword(ram_7F000A),x
    bne @loc_7EAC61
    lda #$FFFF
    sta a:.loword(ram_7F000A),x
@loc_7EAC61:
    jsr Task_Yield
    plp
    plb
    plp
    pld
    rts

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
    lda a:.loword(ram_7F0002),x
    cmp #$04
    bne @loc_7EACA8
    rep #$20
    .a16
    txa
    ldx #$00A2
@loc_7EAC81:
    cmp a:.loword(ram_7F0000),x
    beq @loc_7EAC96
    ldy a:.loword(ram_7F0000),x
    tyx
    bne @loc_7EAC81
    tax
    sep #$20
    .a8
    lda #$80
    sta a:.loword(ram_7F0002),x
    bra @loc_7EACA8
@loc_7EAC96:
    tay
    lda a:.loword(ram_7F0000),y
    sta a:.loword(ram_7F0000),x
    sep #$20
    lda #$02
    sta a:.loword(ram_7F0002),y
    tyx
    jsr Task_InsertReady
@loc_7EACA8:
    plb
    plp
    pld
    rts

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
    beq @loc_7EACCB
    jsr Task_MakeReady
    lda #$10
    sta a:.loword(ram_7F0002),x
@loc_7EACCB:
    plp
    plb
    plp
    pld
    rts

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
    beq @loc_7EACE5
    lda a:.loword(ram_7F0005),x
@loc_7EACE5:
    plb
    plp
    pld
    rts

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
    beq @loc_7EACFE
    lda a:.loword(ram_7F0004),x
@loc_7EACFE:
    plb
    plp
    pld
    rts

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
    beq @loc_7EAD36
    sta z:$01
    ldy #$0014
    ldx a:.loword(taskPool)
@loc_7EAD23:
    lda a:.loword(ram_7F0004),x
    and #$00FF
    cmp z:$01
    beq @loc_7EAD39
    clc
    txa
    adc #$0010
    tax
    dey
    bne @loc_7EAD23
@loc_7EAD36:
    ldx #$0000
@loc_7EAD39:
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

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
    ldx a:.loword(ram_7F0008),y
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
    ldx a:.loword(ram_7F000C),y
    plb
    plp
    pld
    rts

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
    inc a:.loword(ram_7F0010)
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
    ora #^data_DCF240
    ldx #.loword(data_DCF240)
    jsl Lz_DecompressFar
    lda #$007E
    ldy #$4000
    xba
    ora #^data_DCE800
    ldx #.loword(data_DCE800)
    jsl Lz_DecompressFar
    lda #$007E
    ldy #$4C00
    xba
    ora #^data_C7C1C0
    ldx #.loword(data_C7C1C0)
    jsl Lz_DecompressFar
    lda #$0000
    jsr Ppu_BeginWrite
    lda #$0000
    sta a:.loword(ram_7F0002),x
    jsr Ppu_QueueWrite
    dec a:.loword(ram_7F0010)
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

; In: X = frames. If tap-status bit 6 is set while the screen is at full brightness:
; sound command $F6, then toggles the pause marker every $30 frames, passing other
; messages back to itself, until the bit clears; removes the marker, sound command $F7.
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
    beq @loc_7EAEBD
    jsr Ppu_GetShadow
    lda a:.loword(ram_7F0000),x
    cmp #$0F
    bne @loc_7EAEBD
    lda #$F6
    sta f:soundCommand
    jsl Sound_Command
    jsr Task_GetCurrentId
    jsr Timer_Alloc
    stx z:$02
    lda #$FF
    sta z:$01
@loc_7EAE69:
    lda z:$01
    jsr Title_UpdatePauseMarker
    ldy #$0030
    ldx z:$02
    jsr Timer_Start
@loc_7EAE76:
    jsr Joy_GetTapStatus
    and #$40
    beq @loc_7EAEA5
    jsr Msg_Receive
    lda a:.loword(ram_7F0002),x
    cmp #$FF
    beq @loc_7EAE9A
    cmp #$FE
    beq @loc_7EAE95
    phx
    jsr Task_GetCurrentId
    plx
    jsr Msg_Send
    bra @loc_7EAE76
@loc_7EAE95:
    jsr Msg_Free
    bra @loc_7EAE76
@loc_7EAE9A:
    jsr Msg_Free
    lda z:$01
    eor #$FF
    sta z:$01
    bra @loc_7EAE69
@loc_7EAEA5:
    lda z:$01
    beq @loc_7EAEAE
    eor #$FF
    jsr Title_UpdatePauseMarker
@loc_7EAEAE:
    ldx z:$02
    jsr Timer_Free
    lda #$F7
    sta f:soundCommand
    jsl Sound_Command
@loc_7EAEBD:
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
@loc_7EAECF:
    jsr Title_HandlePause
    cpx #$0000
    beq @loc_7EAEDC
    jsr Task_WaitMessage
    bra @loc_7EAEDF
@loc_7EAEDC:
    jsr Task_WaitOnTimer
@loc_7EAEDF:
    cpx #$0000
    beq @loc_7EAF05
    lda a:.loword(ram_7F0002),x
    sec
    sbc #$FE
    bne @loc_7EAF07
    lda a:.loword(ram_7F0004),x
    cmp #$01
    beq @loc_7EAEFB
    jsr Msg_Free
    ldx #$0000
    bra @loc_7EAECF
@loc_7EAEFB:
    jsr Msg_Free
    ldx #$0000
    lda #$00
    bra @loc_7EAF07
@loc_7EAF05:
    lda #$01
@loc_7EAF07:
    plb
    plp
    pld
    rts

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
    jsl sub_C00012
    jml Stub_Title_RunFileSelect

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
