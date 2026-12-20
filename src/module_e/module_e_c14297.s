; module_e/module_e_c14297.s
; C1:4297-C1:4D0F
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Fx_LoadColours, Fx_RotateColoursForward, Fx_SavePalette, Fx_RestorePalette
.export Fx_InitRegisterWrites, Fx_GetRegisterShadows, Fx_NewRegisterWrite, Fx_SubmitRegisterWrite
.export Fx_WriteQueuedRegisters, Fx_CommitRegisterShadows, Fx_RandomBelow, Fx_HighestSetBit
.export Fx_FillBytes, Fx_CopyBytes, Fx_StartLucentBeamThunk, Fx_FreeLucentBeamThunk
.export Fx_StepLucentBeamThunk, Fx_FreeStreaksThunk, Fx_StepStreaksThunk, Fx_InitFieldEffect
.export Fx_UpdateFieldEffect, Fx_ScaleByteBySine, Fx_ScaleByteByCosine, Fx_ScaleBySine
.export Fx_ScaleByCosine, Lz_Decompress, Boot_Reset, Boot_ResetToAlternate

; Copies colours into a palette slot.
Fx_LoadColours:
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
    lda #$7E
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
@loop:
    lda [$03],y
    sta a:$0000,x
    iny
    iny
    inx
    inx
    dec z:$01
    bne @loop
    plb
    tsc
    clc
    adc #$0007
    tcs
    plp
    pld
    rts

; Rotates the colours of a slot backward by one.
Fx_RotateColoursBackward:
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
    lda #$7E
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
@loop:
    lda a:$0002,x
    sta a:$0000,x
    inx
    inx
    dec z:$05
    bne @loop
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

; Rotates the colours of a slot forward by one.
Fx_RotateColoursForward:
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
    lda #$7E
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
@loop:
    dex
    dex
    lda a:$0000,x
    sta a:$0002,x
    dec z:$03
    bne @loop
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

; Returns the index (0-15) of a palette slot.
Fx_GetPaletteSlotIndex:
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
    rep #$20
    .a16
    txa
    sec
    sbc a:.loword(fxPalettes)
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

; Saves a palette slot to its copy at +$200.
Fx_SavePalette:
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
    rep #$20
    .a16
    txa
    clc
    adc #$0200
    tay
    lda #$0020
    jsr Fx_CopyBytes
    plb
    plp
    pld
    rts

; Restores a palette slot from its copy.
Fx_RestorePalette:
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
    rep #$20
    .a16
    txa
    clc
    adc #$0200
    txy
    tax
    lda #$0020
    jsr Fx_CopyBytes
    plb
    plp
    pld
    rts

; Allocates the register write nodes, the free list and the shadow array.
Fx_InitRegisterWrites:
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
    rep #$20
    .a16
    lda #$0000
    .i16
    ldx #$0060
    jsr Fx_AllocFilled
    stx a:.loword(fxRegShadows)
    sep #$20
    .a8
    lda #$0F
    sta a:FxRegShadows::inidisp,x
    lda #$30
    sta a:FxRegShadows::cgwsel,x
    lda #$E0
    sta a:FxRegShadows::coldata,x
    ldx #$0100
    jsr Fx_Alloc
    rep #$20
    .a16
    stx a:.loword(fxRegNodes)
    txa
    clc
    adc #$0004
    sta a:.loword(fxRegFreeList)
    tax
    ldy #$003E
@loop:
    clc
    adc #$0004
    sta a:FxRegWrite::nextFree,x
    tax
    dey
    bne @loop
    stz a:FxRegWrite::nextFree,x
    stz a:.loword(fxRegFrameList)
    lda #$842E
    sta a:.loword(fxRegFrameList+2)
    stz a:.loword(fxRegPersistentList)
    lda #$842A
    sta a:.loword(fxRegPersistentList+2)
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Writes a table of register values through the queue.
Fx_WriteRegisterTable:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    .i16
    ldx #.loword(Fx_RegisterInitTable)
    stx z:$02
    lda #$DC
    sta z:$04
    lda #$26
    sta z:$01
@loop:
    lda [$02]
    jsr Fx_NewRegisterWrite
    ldy #$0001
    lda [$02],y
    sta a:FxRegWrite::value,x
    stz a:FxRegWrite::value+1,x
    jsr Fx_SubmitRegisterWrite
    ldx z:$02
    inx
    inx
    stx z:$02
    dec z:$01
    bne @loop
    plb
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Returns the register shadow array (fxRegShadows).
Fx_GetRegisterShadows:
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
    ldx a:.loword(fxRegShadows)
    plb
    plp
    pld
    rts

; Takes a register write node from the free list. Out: X = node.
Fx_NewRegisterWrite:
    phd
    php
    rep #$30
    .a16
    .i16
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
    ldx a:.loword(fxRegFreeList)
    beq @return
    and #$00FF
    pha
    lda a:FxRegWrite::nextFree,x
    sta a:.loword(fxRegFreeList)
    pla
    sta a:FxRegWrite::register,x
    txy
    tax
    lda f:Fx_RegisterHighTargets,x
    and #$00FF
    beq @readShadow
    cmp #$0001
    beq @readShadow
    tax
@readShadow:
    txa
    clc
    adc a:.loword(fxRegShadows)
    tax
    lda a:$0000,x
    sta a:FxRegWrite::value,y
    tyx
@return:
    plb
    plp
    pld
    rts

; Returns a register write node to the free list.
Fx_FreeRegisterWrite:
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
    rep #$20
    .a16
    txa
    beq @return
    lda a:.loword(fxRegFreeList)
    sta a:FxRegWrite::nextFree,x
    stx a:.loword(fxRegFreeList)
@return:
    plb
    plp
    pld
    rts

; Appends a node to the persistent or the per-frame write list.
Fx_SubmitRegisterWrite:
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
    rep #$20
    .a16
    txa
    beq @return
    sec
    sbc a:.loword(fxRegNodes)
    sep #$20
    .a8
    ldy a:.loword(fxRegFrameList+2)
    sta a:FxRegWrite::next,y
    stz a:FxRegWrite::next,x
    rep #$20
    .a16
    stx a:.loword(fxRegFrameList+2)
@return:
    plb
    plp
    pld
    rts

; Writes the queued registers (from the NMI); the write mode of each register
; comes from DC:FC8E. Frees the per-frame list.
Fx_WriteQueuedRegisters:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0004
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda #$2100
    sta z:$01
    lda #$0000
    sta z:$03
    .i16
    ldy #$842A
@loop1:
    lda a:FxRegWrite::next,y
    and #$00FF
    beq @frameList
    clc
    adc a:.loword(fxRegNodes)
    tay
    pha
    lda a:FxRegWrite::register,y
    and #$00FF
    tax
    lda a:FxRegWrite::value,y
    sep #$20
    .a8
    txy
    bne @persistWrite
    ldx a:.loword(fxRegShadows)
    sta a:FxRegShadows::inidisp,x
    tyx
    ora #$80
@persistWrite:
    sta [$01],y
    lda f:Fx_RegisterHighTargets,x
    beq @persistNext
    cmp #$01
    bne @persistHighByte
    iny
@persistHighByte:
    xba
    sta [$01],y
@persistNext:
    ply
    rep #$20
    .a16
    bra @loop1
@frameList:
    ldy #$842E
@loop2:
    lda a:FxRegWrite::next,y
    and #$00FF
    beq @return
    clc
    adc a:.loword(fxRegNodes)
    tay
    pha
    lda a:FxRegWrite::register,y
    and #$00FF
    tax
    lda a:FxRegWrite::value,y
    sep #$20
    .a8
    txy
    bne @frameWrite
    ldx a:.loword(fxRegShadows)
    sta a:FxRegShadows::inidisp,x
    tyx
    ora #$80
@frameWrite:
    sta [$01],y
    lda f:Fx_RegisterHighTargets,x
    beq @frameNext
    cmp #$01
    bne @frameHighByte
    iny
@frameHighByte:
    xba
    sta [$01],y
@frameNext:
    ply
    rep #$20
    .a16
    bra @loop2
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

; Copies the register shadows to the game's shadow bytes (tmShadow, ...).
Fx_CommitRegisterShadows:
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
    rep #$20
    .a16
    lda a:.loword(fxRegShadows)
    sta z:$01
    .i16
    ldy #$842A
@loop1:
    lda a:FxRegWrite::next,y
    and #$00FF
    beq @frameList
    clc
    adc a:.loword(fxRegNodes)
    tax
    pha
    lda a:FxRegWrite::register,x
    and #$00FF
    tay
    lda a:FxRegWrite::value,x
    sep #$20
    .a8
    sta ($01),y
    tyx
    lda f:Fx_RegisterHighTargets,x
    beq @persistNext
    cmp #$01
    bne @persistAltShadow
    iny
    xba
    sta ($01),y
    bra @persistNext
@persistAltShadow:
    lda ($01),y
    rep #$20
    .a16
    pha
    lda f:Fx_RegisterHighTargets,x
    and #$00FF
    tay
    pla
    sta ($01),y
    sep #$20
    .a8
@persistNext:
    ply
    rep #$20
    .a16
    bra @loop1
@frameList:
    ldy #$842E
@loop2:
    lda a:FxRegWrite::next,y
    and #$00FF
    beq @frameEnd
    clc
    adc a:.loword(fxRegNodes)
    tax
    pha
    cpy #$842E
    beq @frameSkipFree
    lda a:.loword(fxRegFreeList)
    sta a:FxRegWrite::nextFree,y
    sty a:.loword(fxRegFreeList)
@frameSkipFree:
    lda a:FxRegWrite::register,x
    and #$00FF
    tay
    lda a:FxRegWrite::value,x
    sep #$20
    .a8
    sta ($01),y
    tyx
    lda f:Fx_RegisterHighTargets,x
    beq @frameNext
    cmp #$01
    bne @frameAltShadow
    iny
    xba
    sta ($01),y
    bra @frameNext
@frameAltShadow:
    lda ($01),y
    rep #$20
    .a16
    pha
    lda f:Fx_RegisterHighTargets,x
    and #$00FF
    tay
    pla
    sta ($01),y
    sep #$20
    .a8
@frameNext:
    ply
    rep #$20
    .a16
    bra @loop2
@frameEnd:
    cpy #$842E
    beq @resetFrameList
    lda a:.loword(fxRegFreeList)
    sta a:FxRegWrite::nextFree,y
    sty a:.loword(fxRegFreeList)
@resetFrameList:
    stz a:.loword(fxRegFrameList)
    lda #$842E
    sta a:.loword(fxRegFrameList+2)
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Returns a random byte (jsl C0:0018).
Fx_RandomByte:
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
    jsl Stub_Random_Next
    plb
    plp
    pld
    rts

; Returns a random number below A (A = 0 means 256): masks random bytes to the
; next power of two and retries until the value is below the limit.
Fx_RandomBelow:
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
    and #$00FF
    bne @haveLimit
    lda #$0100
@haveLimit:
    sta z:$01
    dec a
    beq @return
    tax
    jsr Fx_HighestSetBit
    sec
    sbc #$0008
    eor #$FFFF
    inc a
    tay
    lda #$01FF
@loop1:
    lsr a
    dey
    bne @loop1
    sta z:$03
@loop2:
    jsr Fx_RandomByte
    and z:$03
    cmp z:$01
    bcs @loop2
@return:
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

; Returns 1 << A.
Fx_BitMask:
    phd
    php
    rep #$30
    .a16
    .i16
    and #$000F
    tax
    lda #$0001
    cpx #$0000
    beq @return
@loop:
    asl a
    dex
    bne @loop
@return:
    tax
    plp
    pld
    rts

; Returns the index of the highest set bit of A, or $FF if A = 0.
Fx_HighestSetBit:
    phd
    php
    rep #$20
    .a16
    txa
    .i16
    ldx #$0010
@loop:
    asl a
    bcs @found
    dex
    bne @loop
    lda #$FFFF
    bra @return
@found:
    txa
    dec a
@return:
    plp
    pld
    rts

; Fills memory. In: X = address, Y = count, A = byte.
Fx_FillBytes:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    pha
    sta a:$0000,x
    tya
    and #$01
    beq @fillWords
    inx
    dey
    beq @done
@fillWords:
    lda $01,s
    xba
    lda $01,s
    rep #$20
    .a16
@loop:
    sta a:$0000,x
    inx
    inx
    dey
    dey
    bne @loop
@done:
    sep #$20
    .a8
    pla
    plp
    pld
    rts

; Copies memory (MVN). In: source, destination and count on the stack.
Fx_CopyBytes:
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
    cmp #$0000
    beq @done
    bit #$0001
    beq @copyWords
    pha
    sep #$20
    .a8
    lda a:$0000,x
    sta a:$0000,y
    rep #$20
    .a16
    inx
    iny
    pla
    dec a
    beq @done
@copyWords:
    lsr a
    sta z:$01
@loop:
    lda a:$0000,x
    sta a:$0000,y
    inx
    inx
    iny
    iny
    dec z:$01
    bne @loop
@done:
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Unreferenced: copies a count of bytes between two 24-bit addresses passed on the stack (destination
; at S+$0C after the frame, source at +$0F, count at +$12): one byte first if the count is odd, then
; words, through [dp],y. Own 6-byte frame; DB = 0.
Unused_Fx_CopyBytesLong:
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
    phb
    lda #$00
    pha
    plb
    rep #$20
    .a16
    ldx z:$12
    beq @done
    lda z:$0C
    sta z:$01
    lda z:$0E
    sta z:$03
    lda z:$10
    sta z:$05
    .i16
    ldy #$0000
    txa
    bit #$0001
    beq @copyWords
    sep #$20
    .a8
    lda [$04],y
    sta [$01],y
    rep #$20
    .a16
    iny
    txa
    dec a
    beq @done
@copyWords:
    lsr a
    tax
@wordLoop:
    lda [$04],y
    sta [$01],y
    iny
    iny
    dex
    bne @wordLoop
@done:
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Sign-extends the byte in A to 16 bits.
Fx_SignExtendByte:
    phd
    php
    rep #$30
    .a16
    .i16
    bit #$0080
    beq @positive
    ora #$FF00
    bra @return
@positive:
    and #$00FF
@return:
    tax
    plp
    pld
    rts

; JSL D3:F831 Fx_StartLucentBeamFar, RTS: a bank-C1 entry for the effect code; Fx_SpellKindHandlers kind 6.
Fx_StartLucentBeamThunk:
    jsl Fx_StartLucentBeamFar
    rts

; JSL D3:F97F Fx_FreeLucentBeamFar, RTS: a bank-C1 entry for the effect code; end handler stored by Fx_StartLucentBeam (D3:F8A4).
Fx_FreeLucentBeamThunk:
    jsl Fx_FreeLucentBeamFar
    rts

; JSL D3:FD0D Fx_StepLucentBeamFar, RTS: a bank-C1 entry for the effect code; step handler stored by Fx_StartLucentBeam (D3:F89E).
Fx_StepLucentBeamThunk:
    jsl Fx_StepLucentBeamFar
    rts

; JSL D3:FD3F Fx_StartStreaksFar, RTS. Unreferenced: Fx_StartEvilGate calls Fx_StartStreaksFar directly.
Fx_StartStreaksThunk:
    jsl Fx_StartStreaksFar
    rts

; JSL D3:FE39 Fx_FreeStreaksFar, RTS: a bank-C1 entry for the effect code; end handler stored by Fx_StartStreaks (D3:FD9F).
Fx_FreeStreaksThunk:
    jsl Fx_FreeStreaksFar
    rts

; JSL D3:FFB9 Fx_StepStreaksFar, RTS: a bank-C1 entry for the effect code; step handler stored by Fx_StartStreaks (D3:FD99).
Fx_StepStreaksThunk:
    jsl Fx_StepStreaksFar
    rts

; Starts the field effect (far entry C1:0030; eventFlags+$F7).
Fx_InitFieldEffect:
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
    rep #$20
    .a16
    lda #$8438
    sec
    sbc #$8200
    tax
    jsr Fx_InitHeap
    lda #$0F03
    jsr Fx_InitSprites
    jsl Fx_InitFieldParticles
    stx a:.loword(fxFieldEffect)
    plb
    plp
    pld
    rts

; Clears the OAM buffer (all sprites off screen).
Fx_ResetOamBuffer:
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
    lda #$00
    pha
    plb
    rep #$20
    .a16
    lda #$F0F0
    sta a:oamBuffer
    .i16
    ldx #$0800
    ldy #$0801
    lda #$005E
    mvn $000000,$000000
    lda #$0000
    sta a:oamHighBuffer
    ldx #$0A00
    ldy #$0A01
    lda #$0004
    mvn $000000,$000000
    lda #$0060
    sta f:oamIndex
    lda #$0006
    sta f:oamHighIndex
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Updates the field effect each frame (far entry C1:0034).
Fx_UpdateFieldEffect:
    phd
    php
    rep #$30
    .a16
    .i16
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
    lda f:eventFlags+247
    and #$000F
    beq @return
    dec a
    asl a
    tax
    lda f:Fx_FieldSpawnIntervals,x
    ldx a:.loword(fxFieldEffect)
    sta a:$010E,x
    cmp a:$010C,x
    bcs @intervalSet
    sta a:$010C,x
@intervalSet:
    sep #$20
    .a8
    jsr Fx_ResetOamBuffer
    ldx a:.loword(fxFieldEffect)
    jsl Fx_UpdateFieldParticles
    lda f:nmiRequest
    ora #$08
    sta f:nmiRequest
@return:
    plb
    plp
    pld
    rts

; Sine of angle A (0-255) from the table at DC:FEA8, 8.8 fixed point.
Fx_Sine:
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
    stz z:$01
    and #$00FF
    bit #$0080
    beq @testQuarter
    sec
    sbc #$0080
    beq @testQuarter
    dec z:$01
@testQuarter:
    bit #$0040
    beq @lookup
    sec
    sbc #$0080
    eor #$FFFF
    inc a
@lookup:
    asl a
    tax
    lda f:Fx_SineTable,x
    asl z:$01
    bcc @positive
    ora #$FF00
@positive:
    plb
    sep #$20
    .a8
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Cosine of angle A (Fx_Sine of A + $40).
Fx_Cosine:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    clc
    adc #$40
    jsr Fx_Sine
    plb
    plp
    pld
    rts

; Scales a byte by the sine of an angle.
Fx_ScaleByteBySine:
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
    xba
    sta z:$02
    xba
    jsr Fx_Sine
    cmp #$00
    beq @wholeSine
    xba
    sta z:$01
    xba
    xba
    lda z:$02
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$01
    bcc @return
    rep #$20
    .a16
    eor #$FFFF
    inc a
    sep #$20
    .a8
    bra @return
@wholeSine:
    xba
    bmi @minusOne
    beq @return
    lda z:$02
    xba
    bra @return
@minusOne:
    lda z:$02
    eor #$FF
    inc a
    xba
@return:
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Scales a byte by the cosine of an angle.
Fx_ScaleByteByCosine:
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
    xba
    sta z:$02
    xba
    jsr Fx_Cosine
    cmp #$00
    beq @wholeCosine
    xba
    sta z:$01
    xba
    xba
    lda z:$02
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$01
    bcc @return
    rep #$20
    .a16
    eor #$FFFF
    inc a
    sep #$20
    .a8
    bra @return
@wholeCosine:
    xba
    bmi @minusOne
    beq @return
    lda z:$02
    xba
    bra @return
@minusOne:
    lda z:$02
    eor #$FF
    inc a
    xba
@return:
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Scales a 16-bit value by the sine of an angle.
Fx_ScaleBySine:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0007
    tcd
    tcs
    lda $08,s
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
    sta z:$01
    stz z:$02
    txa
    bpl @storeMagnitude
    eor #$FFFF
    inc a
    dec z:$02
@storeMagnitude:
    sta z:$04
    sep #$20
    .a8
    lda z:$01
    jsr Fx_Sine
    cmp #$00
    beq @wholeSine
    xba
    eor z:$02
    sta z:$02
    xba
    sta z:$09
    xba
    lda z:$04
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$02
    rep #$20
    .a16
    bcc @storeLowProduct
    eor #$FFFF
    inc a
@storeLowProduct:
    sta z:$06
    sep #$20
    .a8
    stz z:$08
    xba
    and #$80
    beq @highProduct
    dec z:$08
@highProduct:
    ldx z:$07
    lda z:$05
    beq @loadLow
    xba
    lda z:$09
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$02
    rep #$20
    .a16
    bcc @addHigh
    eor #$FFFF
    inc a
@addHigh:
    clc
    adc z:$07
    tax
    sep #$20
    .a8
@loadLow:
    lda z:$06
    bra @return
@wholeSine:
    xba
    bmi @minusOne
    beq @zero
    ldx z:$04
    lda #$00
    bra @return
@minusOne:
    rep #$20
    .a16
    lda z:$04
    eor #$FFFF
    inc a
    tax
    sep #$20
    .a8
    lda #$00
    bra @return
@zero:
    ldx #$0000
@return:
    plb
    rep #$20
    .a16
    sta $08,s
    tsc
    clc
    adc #$0007
    tcs
    pla
    plp
    pld
    rts

; Scales a 16-bit value by the cosine of an angle.
Fx_ScaleByCosine:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0007
    tcd
    tcs
    lda $08,s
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
    sta z:$01
    stz z:$02
    txa
    bpl @storeMagnitude
    eor #$FFFF
    inc a
    dec z:$02
@storeMagnitude:
    sta z:$04
    sep #$20
    .a8
    lda z:$01
    jsr Fx_Cosine
    cmp #$00
    beq @wholeCosine
    xba
    eor z:$02
    sta z:$02
    xba
    sta z:$09
    xba
    lda z:$04
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$02
    rep #$20
    .a16
    bcc @storeLowProduct
    eor #$FFFF
    inc a
@storeLowProduct:
    sta z:$06
    sep #$20
    .a8
    stz z:$08
    xba
    and #$80
    beq @highProduct
    dec z:$08
@highProduct:
    ldx z:$07
    lda z:$05
    beq @loadLow
    xba
    lda z:$09
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$02
    rep #$20
    .a16
    bcc @addHigh
    eor #$FFFF
    inc a
@addHigh:
    clc
    adc z:$07
    tax
    sep #$20
    .a8
@loadLow:
    lda z:$06
    bra @return
@wholeCosine:
    xba
    bmi @minusOne
    beq @zero
    ldx z:$04
    lda #$00
    bra @return
@minusOne:
    rep #$20
    .a16
    lda z:$04
    eor #$FFFF
    inc a
    tax
    sep #$20
    .a8
    lda #$00
    bra @return
@zero:
    ldx #$0000
@return:
    plb
    rep #$20
    .a16
    sta $08,s
    tsc
    clc
    adc #$0007
    tcs
    pla
    plp
    pld
    rts
    .res 156, $FF

; Masks for the token types of the LZ stream.
Lz_TypeMasks:
    .byte $1F, $0F, $07, $03, $01, $00

; The copy loop of the decompressor; Lz_Decompress copies it to the stack and
; patches the MVN bank operands at run time. Never runs from the ROM.
Lz_CopyLoopTemplate:
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    .a8
    adc #$02
    sta z:$01
    rep #$20
    .a16
    tya
    sec
    sbc z:$03
    phx
    tax
    lda z:$01
    mvn $000000,$000000
    plx
    inc a
    sep #$20
    .a8
@loop:
    plb
    jsl Lz_FetchToken
    phb
    bne Lz_CopyLoopTemplate
    mvn $000000,$000000
    inc a
    xba
    bra @loop

; Decompresses an LZ stream (far entry C1:0014). Source and destination as in
; docs/formats/lz.md; the copy loop runs from a stack copy of Lz_CopyLoopTemplate.
Lz_Decompress:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0031
    tcd
    tcs
    lda $32,s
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
    phy
    phx
    pha
    tdc
    clc
    adc #$0008
    tay
    ldx #.loword(Lz_CopyLoopTemplate)
    lda #$0029
    mvn Lz_CopyLoopTemplate,$000000
    pla
    sep #$20
    .a8
    pha
    plb
    sta z:$2D
    xba
    sta z:$2C
    sta z:$1D
    sta z:$1E
    stz z:$02
    rep #$20
    .a16
    lda $01,s
    tax
    lda a:$0002,x
    xba
    clc
    adc $03,s
    sta z:$05
    sep #$20
    .a8
    lda a:$0000,x
    clc
    adc z:$2A
    sta z:$2A
    lda #$00
    xba
    lda a:$0000,x
    tax
    lda f:Lz_TypeMasks,x
    sta z:$07
    plx
    ply
    lda #$C1
    pha
    rep #$20
    .a16
    clc
    txa
    adc #$0004
    tax
    lda #.loword(Lz_Exit)-1
    pha
    sep #$20
    .a8
    lda #$00
    pha
    rep #$20
    .a16
    tdc
    clc
    adc #$0023
    pha
    sep #$20
    .a8
    lda #$00
    xba
    rtl

; Return point of the decompressor (pushed as Lz_Exit-1).
Lz_Exit:
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0033
    tcs
    plp
    pld
    rts

; Fetches the next token of the LZ stream.
Lz_FetchToken:
    lda a:$0000,x
    inx
    cpy z:$05
    bcs @finished
    .a8
    bit #$80
    beq @return
    and #$7F
    pha
    and z:$07
    xba
    lda a:$0000,x
    inx
    rep #$20
    .a16
    inc a
    sta z:$03
    sep #$20
    .a8
    pla
    rep #$02
@return:
    rtl
@finished:
    pla
    pla
    pla
    rtl

; Reset path (far entry C1:0010): S = $01FF, DB = 0, loads the boot program and
; jumps to Boot_Main (7E:AF0B).
Boot_Reset:
    rep #$10
    .i16
    rep #$20
    .a16
    lda #$01FF
    tcs
    sep #$20
    .a8
    lda #$00
    pha
    plb
    jsr Boot_LoadProgram
    jml Boot_Main

; As Boot_Reset (far entry C1:0018), but enters Boot_MainAlternate (7E:AF28).
Boot_ResetToAlternate:
    rep #$10
    .i16
    rep #$20
    .a16
    lda #$01FF
    tcs
    sep #$20
    .a8
    lda #$00
    pha
    plb
    jsr Boot_LoadProgram
    jml Boot_MainAlternate
