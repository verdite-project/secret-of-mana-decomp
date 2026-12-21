; fx/registers.s
; C1:43F1-C1:46B0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Fx_InitRegisterWrites, Fx_GetRegisterShadows, Fx_NewRegisterWrite, Fx_SubmitRegisterWrite
.export Fx_WriteQueuedRegisters, Fx_CommitRegisterShadows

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
; Never runs: nothing references it.
Fx_WriteRegisterTable:
@pairsLeft = $01
@tableEntry = $02                       ; long pointer into Fx_RegisterInitTable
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
    stx z:@tableEntry
    lda #$DC
    sta z:@tableEntry+2
    lda #$26
    sta z:@pairsLeft
@loop:
    lda [@tableEntry]
    jsr Fx_NewRegisterWrite
    ldy #$0001
    lda [@tableEntry],y
    sta a:FxRegWrite::value,x
    stz a:FxRegWrite::value+1,x
    jsr Fx_SubmitRegisterWrite
    ldx z:@tableEntry
    inx
    inx
    stx z:@tableEntry
    dec z:@pairsLeft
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
    ; Never runs: only CGWSEL, CGADSUB and COLDATA are queued, and their Fx_RegisterHighTargets entries are 0.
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
; Never runs: nothing references it.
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
@registerBase = $01                     ; long pointer $00:2100 (bank written with a word store of 0)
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
    sta z:@registerBase
    lda #$0000
    sta z:@registerBase+2
    .i16
    ldy #.loword(fxRegPersistentList)
@loop1:
    lda a:FxRegWrite::next,y
    and #$00FF
    beq @frameList
    ; Never runs: nothing puts a node on fxRegPersistentList, so this loop ends at once.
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
    sta [@registerBase],y
    lda f:Fx_RegisterHighTargets,x
    beq @persistNext
    cmp #$01
    bne @persistHighByte
    iny
@persistHighByte:
    xba
    sta [@registerBase],y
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
    ; Never runs: register 0 (INIDISP) is never queued (only CGWSEL, CGADSUB and COLDATA are).
    ldx a:.loword(fxRegShadows)
    sta a:FxRegShadows::inidisp,x
    tyx
    ora #$80
@frameWrite:
    sta [@registerBase],y
    lda f:Fx_RegisterHighTargets,x
    beq @frameNext
    ; Never runs: the queued registers' Fx_RegisterHighTargets entries are 0.
    cmp #$01
    bne @frameHighByte
    iny
@frameHighByte:
    xba
    sta [@registerBase],y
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
@shadows = $01                          ; fxRegShadows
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
    sta z:@shadows
    .i16
    ldy #.loword(fxRegPersistentList)
@loop1:
    lda a:FxRegWrite::next,y
    and #$00FF
    beq @frameList
    ; Never runs: nothing puts a node on fxRegPersistentList, so this loop ends at once.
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
    sta (@shadows),y
    tyx
    lda f:Fx_RegisterHighTargets,x
    beq @persistNext
    cmp #$01
    bne @persistAltShadow
    iny
    xba
    sta (@shadows),y
    bra @persistNext
@persistAltShadow:
    lda (@shadows),y
    rep #$20
    .a16
    pha
    lda f:Fx_RegisterHighTargets,x
    and #$00FF
    tay
    pla
    sta (@shadows),y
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
    sta (@shadows),y
    tyx
    lda f:Fx_RegisterHighTargets,x
    beq @frameNext
    ; Never runs: the queued registers' Fx_RegisterHighTargets entries are 0.
    cmp #$01
    bne @frameAltShadow
    iny
    xba
    sta (@shadows),y
    bra @frameNext
@frameAltShadow:
    lda (@shadows),y
    rep #$20
    .a16
    pha
    lda f:Fx_RegisterHighTargets,x
    and #$00FF
    tay
    pla
    sta (@shadows),y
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
