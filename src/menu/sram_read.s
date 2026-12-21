; menu/sram_read.s
; C7:583C-C7:595C
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export Save_LocateCursorSlot, Save_ReadBlock, Save_ReadPackedFlags, Save_ReadActorHeads
.export Save_ReadControllerConfig, Save_ReadReturnDoor, Save_ReadControllerMask
.export Save_ReadWindowColours, Save_ReadWindowPatterns, Save_ReadEntrance, Save_ReadChecksum
.export Save_ReadActionGridCells

; Out: X = offset of slot menuCursor, + SAVE_BACKUP_OFFSET when only its backup copy is good;
; menuModeFlags bit 2 set when both copies are bad (empty slot).
Save_LocateCursorSlot:
    lda a:.loword(saveSlotStatus)
    sta a:.loword(saveSlotBits)
    lda a:.loword(menuCursor)
    pha
    rep #$20
    .a16
    and #$00FF
    xba
    asl a
    asl a
    tax
    sep #$20
    .a8
    pla
    beq @checkStatus
@shiftStatus:
    lsr a:.loword(saveSlotBits)
    lsr a:.loword(saveSlotBits)
    dec a
    bne @shiftStatus
@checkStatus:
    lda a:.loword(saveSlotBits)
    bit #$01
    beq @done
    bit #$02
    bne @empty
    rep #$20
    .a16
    txa
    clc
    adc #SAVE_BACKUP_OFFSET
    tax
    sep #$20
    .a8
    bra @done
@empty:
    lda #$04
    tsb a:.loword(menuModeFlags)
@done:
    rts

; Copies 128 bytes from the slot at X to 7E:Y.
Save_ReadBlock:
    .a8
    lda #$80
@copyByte:
    xba
    lda f:SRAM_SLOTS,x
    sta a:$0000,y
    inx
    iny
    xba
    dec a
    bne @copyByte
    rts

; Unpacks 128 slot bytes into 256 event flags at 7E:Y (high nibble first).
Save_ReadPackedFlags:
    .a8
    lda #$80
@unpackByte:
    xba
    lda f:SRAM_SLOTS,x
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:$0000,y
    iny
    pla
    and #$0F
    sta a:$0000,y
    iny
    inx
    xba
    dec a
    bne @unpackByte
    rts

; Copies the three saved Actor heads (6 bytes) back to the actor records.
Save_ReadActorHeads:
    .i16
    ldy #.loword(actors)
    .a8
    lda #$03
    sta a:.loword(uiLoopCount)
@nextActor:
    lda #$06
    phy
@copyByte:
    xba
    lda f:SRAM_SLOTS,x
    sta a:$0000,y
    inx
    iny
    xba
    dec a
    bne @copyByte
    rep #$20
    .a16
    pla
    clc
    adc #$0200
    tay
    sep #$20
    .a8
    dec a:.loword(uiLoopCount)
    bne @nextActor
    rts

; Copies the saved controllerConfig back. Sets DB = 0 for the copy.
Save_ReadControllerConfig:
    phb
    .a8
    lda #$00
    pha
    plb
    .i16
    ldy #$0000
    lda #$03
@copyByte:
    xba
    lda f:SRAM_SLOTS,x
    sta a:controllerConfig,y
    inx
    iny
    xba
    dec a
    bne @copyByte
    plb
    rts

; Skips the two save counters and restores returnDoor.
Save_ReadReturnDoor:
    inx
    inx
    rep #$20
    .a16
    lda f:SRAM_SLOTS,x
    sta f:returnDoor
    sep #$20
    .a8
    rts

; Restores controllerCharMask of controller 0 from the slot; controllers 1 and 2 get 0.
Save_ReadControllerMask:
    lda f:SRAM_SLOTS,x
    inx
    sta z:controllerCharMask
    stz z:controllerCharMask+1
    stz z:controllerCharMask+2
    rts

; Restores windowColours and windowStyle.
Save_ReadWindowColours:
    .i16
    ldy #$0000
    .a8
    lda #$11
@copyByte:
    xba
    lda f:SRAM_SLOTS,x
    sta a:.loword(windowColours),y
    inx
    iny
    xba
    dec a
    bne @copyByte
    rts

; Restores the 8 windowPatterns.
Save_ReadWindowPatterns:
    .i16
    ldy #$0000
    .a8
    lda #$08
@copyByte:
    xba
    lda f:SRAM_SLOTS,x
    sta a:.loword(windowPatterns),y
    inx
    iny
    xba
    dec a
    bne @copyByte
    rts

; Restores menuEntrance.
Save_ReadEntrance:
    rep #$20
    .a16
    lda f:SRAM_SLOTS,x
    sta a:.loword(menuEntrance)
    sep #$20
    .a8
    inx
    inx
    rts

; Out: loadedSaveChecksum = the checksum word at X.
Save_ReadChecksum:
    rep #$20
    .a16
    lda f:SRAM_SLOTS,x
    sta a:.loword(loadedSaveChecksum)
    sep #$20
    .a8
    rts

; Restores actionGridCells.
Save_ReadActionGridCells:
    .i16
    ldy #$0000
    .a8
    lda #$03
@copyByte:
    xba
    lda f:SRAM_SLOTS,x
    sta a:.loword(actionGridCells),y
    inx
    iny
    xba
    dec a
    bne @copyByte
    rts
