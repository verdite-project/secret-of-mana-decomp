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

; Copies colours into a palette slot. In: X = slot, Y = source address, A low byte = first colour
; (bits 4-7) and count - 1 (bits 0-3), A high byte = source bank.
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

; Rotates colours first..last of a slot one place down (colour first moves to last); nothing
; unless last > first. In: X = slot, A low byte = first, A high byte = last.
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

; Rotates colours first..last of a slot one place up (colour last moves to first); nothing
; unless last > first. In: X = slot, A low byte = first, A high byte = last.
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

; Returns the number of palette slot X, masked to 0-7 (slots 8-15 come back as 0-7). Out: A.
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

; Copies a palette slot's 32 bytes to its saved copy at +$200. In: X = slot.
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

; Copies a palette slot's saved copy (+$200) back into the slot. In: X = slot.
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

; Sets up the register-write queue: fxRegShadows ($60 bytes zeroed, then inidisp $0F, cgwsel $30,
; coldata $E0), fxRegNodes (64 nodes of 4 bytes; nodes 1-63 chained on fxRegFreeList) and empty
; frame and persistent lists (head 0, tail = the list itself).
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
    lda #.loword(fxRegFrameList)
    sta a:.loword(fxRegFrameList+2)
    stz a:.loword(fxRegPersistentList)
    lda #.loword(fxRegPersistentList)
    sta a:.loword(fxRegPersistentList+2)
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Queues the 38 register / value byte pairs of Fx_RegisterInitTable as register writes.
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

; Out: X = fxRegShadows (the register shadow array).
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

; Takes a register-write node from fxRegFreeList and fills in register A and, as its value, the
; register's current word in fxRegShadows (at register, or at the Fx_RegisterHighTargets entry
; when that is above 1). In: A low byte = register ($21xx low byte). Out: X = node, or 0 when
; the free list is empty.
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

; Returns register-write node X to fxRegFreeList (0 = nothing).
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

; Appends register-write node X to the frame list (fxRegFrameList; written at the next NMI only);
; 0 = nothing.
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

; Called from Fx_Nmi: writes the value of every node of the persistent list, then of the frame
; list, to $2100 + register. Register 0 (INIDISP) is copied to fxRegShadows and written with bit 7
; (forced blank) set. Fx_RegisterHighTargets per register: 0 = low byte only, 1 = high byte to the
; next register, else high byte written to the same register again. Frees nothing.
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
    ldy #.loword(fxRegPersistentList)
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
    ldy #.loword(fxRegFrameList)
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

; Called from Fx_Nmi: copies the value of every node of the persistent list, then of the frame
; list, into fxRegShadows (low byte at register; Fx_RegisterHighTargets 1: high byte at register + 1;
; above 1: the word at that entry), then returns the frame list's nodes to fxRegFreeList and
; empties it.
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
    ldy #.loword(fxRegPersistentList)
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
    ldy #.loword(fxRegFrameList)
@loop2:
    lda a:FxRegWrite::next,y
    and #$00FF
    beq @frameEnd
    clc
    adc a:.loword(fxRegNodes)
    tax
    pha
    cpy #.loword(fxRegFrameList)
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
    cpy #.loword(fxRegFrameList)
    beq @resetFrameList
    lda a:.loword(fxRegFreeList)
    sta a:FxRegWrite::nextFree,y
    sty a:.loword(fxRegFreeList)
@resetFrameList:
    stz a:.loword(fxRegFrameList)
    lda #.loword(fxRegFrameList)
    sta a:.loword(fxRegFrameList+2)
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Returns a random byte (Stub_Random_Next with DB = $7E). Out: A low byte.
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

; Returns a random number below A (A = 0 means 256): masks random bytes to the next power of two
; and retries until the value is below the limit. In: A low byte = limit. Out: A low byte (0 for
; limit 1).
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

; Out: A = X = 1 << (A & 15).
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

; Returns the index (0-15) of the highest set bit of X, or $FFFF if X = 0. Out: A.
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

; Copies A bytes from X to Y in bank DB, low addresses first (one byte if A is odd, then words).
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

; Out: A = X = the low byte of A sign-extended to 16 bits.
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

; JSL Fx_StartLucentBeamFar, RTS: a bank-C1 entry for the effect code; Fx_SpellKindHandlers kind 6.
Fx_StartLucentBeamThunk:
    jsl Fx_StartLucentBeamFar
    rts

; JSL Fx_FreeLucentBeamFar, RTS: a bank-C1 entry for the effect code; end handler stored by Fx_StartLucentBeam.
Fx_FreeLucentBeamThunk:
    jsl Fx_FreeLucentBeamFar
    rts

; JSL Fx_StepLucentBeamFar, RTS: a bank-C1 entry for the effect code; step handler stored by Fx_StartLucentBeam.
Fx_StepLucentBeamThunk:
    jsl Fx_StepLucentBeamFar
    rts

; JSL Fx_StartStreaksFar, RTS. Unreferenced: Fx_StartEvilGate calls Fx_StartStreaksFar directly.
Fx_StartStreaksThunk:
    jsl Fx_StartStreaksFar
    rts

; JSL Fx_FreeStreaksFar, RTS: a bank-C1 entry for the effect code; end handler stored by Fx_StartStreaks.
Fx_FreeStreaksThunk:
    jsl Fx_FreeStreaksFar
    rts

; JSL Fx_StepStreaksFar, RTS: a bank-C1 entry for the effect code; step handler stored by Fx_StartStreaks.
Fx_StepStreaksThunk:
    jsl Fx_StepStreaksFar
    rts

; Starts the field effect (Fx_InitFieldEffectFar): heap with $238 engine bytes, sprite pool
; (single sprites, group priority $0F) and Fx_InitFieldParticles, whose record goes to fxFieldEffect.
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

; Hides the first 24 OAM entries (oamBuffer bytes $0000-$0061 = $F0, 6 bytes of oamHighBuffer = 0)
; and sets oamIndex = $60 / oamHighIndex = 6 so the game's own sprites come after them.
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

; Updates the field effect each frame (Fx_UpdateFieldEffectFar) while eventFlags+$F7 bits 0-3 = n
; is non-zero: interval (+$10E) = Fx_FieldSpawnIntervals[n - 1], the countdown (+$10C) is capped to
; it, then Fx_ResetOamBuffer, Fx_UpdateFieldParticles and nmiRequest bit 3. n = 0: nothing.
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

; Sine of angle A (256 steps) from Fx_SineTable (a quarter wave), in sign-magnitude 8.8: low byte =
; |sine| * 256, high byte $00 positive / $FF negative ($0100 / $FF00 = +1 / -1).
; In: A low byte = angle. Out: A. X is not kept.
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

; Cosine of angle A (Fx_Sine of A + $40); same format.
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

; Multiplies a byte by the sine of an angle. In: A low byte = angle, A high byte = value (0-255).
; Out: A = value * sine as signed 8.8 (high byte = whole part).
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

; Multiplies a byte by the cosine of an angle. In: A low byte = angle, A high byte = value (0-255).
; Out: A = value * cosine as signed 8.8 (high byte = whole part).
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

; Multiplies a signed 16-bit value by the sine of an angle. In: A low byte = angle, X = value.
; Out: X = whole part of the product, A low byte = fraction. At sine +1 / -1 it returns
; +|value| / -|value|: the value's own sign is dropped.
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

; Multiplies a signed 16-bit value by the cosine of an angle. In: A low byte = angle, X = value.
; Out: X = whole part of the product, A low byte = fraction. At cosine +1 / -1 it returns
; +|value| / -|value|: the value's own sign is dropped.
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

; The copy loop of the decompressor; Lz_Decompress copies it to its stack frame and patches the
; MVN bank operands and the displacement of the bne (by the stream's type byte, which picks how
; many of the five lsr run, i.e. how many token bits give the length) at run time. Never runs
; from the ROM.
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

; Decompresses an LZ stream (Lz_DecompressFar; format in docs/formats/lz.md). Reads the 4-byte
; header (byte 0 = type: patches the loop and picks Lz_TypeMasks; bytes 2-3 = unpacked size, big
; endian), copies Lz_CopyLoopTemplate into the frame and enters it by RTL; ends through Lz_Exit.
; In: X = source address, A low byte = source bank, A high byte = destination bank, Y =
; destination address.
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

; Return point of the decompressor: Lz_FetchToken's end path drops its own return address, so its
; RTL lands here; restores DB, P and D and returns (rts) to Lz_Decompress's caller.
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

; Reads the next token byte at X (DB = source bank, D = Lz_Decompress's frame); JSL from the stack
; copy of the loop. Bit 7 clear: Z set, A = literal count - 1. Bit 7 set: also reads the next byte,
; z:$03 = offset + 1 (token bits under the type mask : that byte), A = token & $7F, Z clear.
; Once Y has reached the end (z:$05) it drops its return address and its RTL goes to Lz_Exit.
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

; Reset path (Boot_ResetFar): S = $01FF, DB = 0, Boot_LoadProgram, then jumps to Boot_Main.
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

; As Boot_Reset (Boot_ResetToAlternateFar), but enters Boot_MainAlternate.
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
