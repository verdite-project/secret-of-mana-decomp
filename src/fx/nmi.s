; fx/nmi.s
; C1:2EEC-C1:302E
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Fx_InstallNmiHandler, Fx_RestoreNmiHandler, Fx_WaitFrame, Fx_ExpandEffectTiles, Fx_ZeroWord

; Installs Fx_Nmi: saves the 4 NMI vector bytes (fxSavedNmiVector), writes a JML Fx_Nmi in their
; place, increments fxNmiDepth, sets VTIME = $C0 and clears RDNMI. Every call saves and rewrites
; the vector (a second call would save the JML itself).
Fx_InstallNmiHandler:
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
    lda #$00C0
    sta f:VTIMEL
    lda f:nmiVector
    sta a:.loword(fxSavedNmiVector)
    lda f:nmiVector+2
    sta a:.loword(fxSavedNmiVector+2)
    sep #$20
    .a8
    lda #$5C
    sta f:nmiVector
    lda #.lobyte(Fx_Nmi)
    sta f:nmiVector+1
    lda #.hibyte(Fx_Nmi)
    sta f:nmiVector+2
    lda #.bankbyte(Fx_Nmi)
    sta f:nmiVector+3
    inc a:.loword(fxNmiDepth)
    lda f:RDNMI
    plb
    plp
    pld
    rts

; Restores the saved NMI vector when fxNmiDepth drops to 0 (or is already 0).
Fx_RestoreNmiHandler:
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
    lda a:.loword(fxNmiDepth)
    beq @restore
    dec a:.loword(fxNmiDepth)
    bne @done
@restore:
    rep #$20
    .a16
    lda a:.loword(fxSavedNmiVector)
    sta f:nmiVector
    lda a:.loword(fxSavedNmiVector+2)
    sta f:nmiVector+2
    sep #$20
    .a8
@done:
    plb
    plp
    pld
    rts

; NMI handler of the effect engine: copies the TM / TS / BGMODE shadows; with fxNmiDepth 0 it stops
; there. Otherwise, when no frame is pending (fxFramesPending 0): clears nmiRequest, under forced
; blank kicks and executes the DMA queue and writes the queued PPU registers, sets full brightness,
; then retires the queue, commits the register shadows, queues the OAM upload and a CGRAM upload of
; colours 0-11 from bgPaletteShadow. fxFramesPending + 1 whenever fxNmiDepth is not 0. RTI.
Fx_Nmi:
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
    pha
    phx
    phy
    sep #$20
    .a8
    lda f:tmShadow
    sta f:TM
    lda f:tsShadow
    sta f:TS
    lda f:bgModeShadow
    sta f:BGMODE
    lda a:.loword(fxNmiDepth)
    beq @done
    lda a:.loword(fxFramesPending)
    bne @countFrame
    lda f:RDNMI
    lda #$00
    sta f:nmiRequest
    lda #INIDISP_FORCE_BLANK
    sta f:INIDISP
    jsr Fx_KickDmaQueue
    jsr Fx_ExecuteDmaQueue
    jsr Fx_WriteQueuedRegisters
    lda #INIDISP_BRIGHTNESS_MAX
    sta f:INIDISP
    jsr Fx_RetireDmaQueue
    jsr Fx_CommitRegisterShadows
    jsr Fx_QueueOamUpload
    lda #FX_DMA_CGRAM
    jsr Fx_AllocDmaDescriptor
    stz a:FxDma::source+2,x
    stz a:FxDma::dest,x
    rep #$20
    .a16
    lda #.loword(bgPaletteShadow)
    sta a:FxDma::source,x
    lda #$0018
    sta a:FxDma::size,x
    jsr Fx_SubmitDmaDescriptor
@countFrame:
    inc a:.loword(fxFramesPending)
@done:
    rep #$20
    ply
    plx
    pla
    plb
    plp
    pld
    rti

; Waits for the next Fx_Nmi frame: fxWaitingForFrame + 1 while waiting, then consumes one
; fxFramesPending.
Fx_WaitFrame:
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
    inc a:.loword(fxWaitingForFrame)
@wait:
    lda f:TIMEUP
    lda a:.loword(fxFramesPending)
    beq @wait
    dec a:.loword(fxFramesPending)
    dec a:.loword(fxWaitingForFrame)
    plb
    plp
    pld
    rts

; Calls Gfx_ExpandTilesWithColorSet (Stub_Gfx_ExpandTilesWithColorSet) with DB = $D4, D = 0 and X - $2000;
; A is passed through. Used by Fx_LoadEffect. Saves D, P and DB.
Fx_ExpandEffectTiles:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$D4
    pha
    plb
    pla
    rep #$20
    .a16
    pha
    lda #$0000
    tcd
    sec
    txa
    sbc #$2000
    tax
    pla
    sep #$20
    .a8
    jsl Stub_Gfx_ExpandTilesWithColorSet
    plb
    plp
    pld
    rts

; A zero word used as a DMA source to clear VRAM.
Fx_ZeroWord:
    .word $0000
