; menu/sram.s
; C7:557A-C7:57D5
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export Save_LoadSlot, Save_WriteSlot

; Loads save slot menuCursor (from its backup copy if the primary is bad): writes the slot
; number to SRAM_LAST_SLOT; if the slot is unusable (menuModeFlags bit 2 from
; Save_LocateCursorSlot) returns; otherwise copies every SaveSlot block back to RAM, calls
; Stub_Combat_ResetPartyState with X = slot offset + 1, sets mapHeaderByte4 = $FE and
; loadedSaveChecksum. JSL (FileSubmenu_Confirm).
Save_LoadSlot:
    lda a:.loword(menuCursor)
    sta f:SRAM_LAST_SLOT
    jsr Save_LocateCursorSlot
    lda a:.loword(menuModeFlags)
    .a8
    bit #$04
    bne @done
    inx
    phx
    inx
    inx
    .i16
    ldy #.loword(characterNames)
    jsr Save_ReadBlock
    ldy #.loword(eventFlags)
    jsr Save_ReadPackedFlags
    ldy #.loword(actors+Actor::statBlock)
    jsr Save_ReadBlock
    ldy #.loword(actors+1*.sizeof(Actor)+Actor::statBlock)
    jsr Save_ReadBlock
    ldy #.loword(actors+2*.sizeof(Actor)+Actor::statBlock)
    jsr Save_ReadBlock
    jsr Save_ReadActorHeads
    jsr Save_ReadControllerConfig
    jsr Save_ReadControllerMask
    jsr Save_ReadWindowColours
    jsr Save_ReadEntrance
    jsr Save_ReadWindowPatterns
    jsr Save_ReadActionGridCells
    jsr Save_ReadReturnDoor
    plx
    phx
    jsl Stub_Combat_ResetPartyState
    lda #$FE
    sta f:mapHeaderByte4
    plx
    jsr Save_ReadChecksum
@done:
    rtl

; Writes the game to save slot menuCursor, both copies: every SaveSlot block, the save
; counters, returnDoor, then the markers and the checksum (Save_SealSlot). JSL
; (SaveMenu_ConfirmSave).
Save_WriteSlot:
    jsr Save_GetCursorSlotOffset
    phx
    inx
    inx
    inx
    .i16
    ldy #.loword(characterNames)
    jsr Save_WriteBlock
    ldy #.loword(eventFlags)
    jsr Save_WritePackedFlags
    ldy #.loword(actors+Actor::statBlock)
    jsr Save_WriteBlock
    ldy #.loword(actors+1*.sizeof(Actor)+Actor::statBlock)
    jsr Save_WriteBlock
    ldy #.loword(actors+2*.sizeof(Actor)+Actor::statBlock)
    jsr Save_WriteBlock
    jsr Save_WriteActorHeads
    jsr Save_WriteControllerConfig
    jsr Save_WriteControllerMask
    jsr Save_WriteWindowColours
    jsr Save_WriteEntrance
    jsr Save_WriteWindowPatterns
    jsr Save_UpdateCounters
    jsr Save_WriteReturnDoor
    plx
    jsr Save_SealSlot
    rtl

; Save counters: saveCount and latestSaveCount of slot menuCursor = latestSaveCount of the
; first usable slot + 1 (Save_FindLatestCounter; 100 wraps to 1), then that value goes into
; every usable slot (Save_StoreLatestCounter). menuCursor is preserved. Out: X = slot offset.
Save_UpdateCounters:
    lda a:.loword(menuCursor)
    sta a:.loword(savedMenuCursor)
    jsr Save_FindLatestCounter
    lda a:.loword(saveCounterValue)
    inc a
    .a8
    cmp #$64
    bcc @store
    lda #$01
@store:
    sta a:.loword(saveCounterValue)
    pha
    lda a:.loword(savedMenuCursor)
    sta a:.loword(menuCursor)
    jsr Save_GetCursorSlotOffset
    pla
    sta f:SRAM_SLOTS+SaveSlot::saveCount,x
    sta f:SRAM_SLOTS_BACKUP+SaveSlot::saveCount,x
    sta f:SRAM_SLOTS+SaveSlot::latestSaveCount,x
    sta f:SRAM_SLOTS_BACKUP+SaveSlot::latestSaveCount,x
    jsr Save_StoreLatestCounter
    lda a:.loword(savedMenuCursor)
    sta a:.loword(menuCursor)
    rts

; Writes saveCounterValue into latestSaveCount of every usable slot (both copies) and reseals it
; at the primary offset (Save_SealSlot sums the primary copy even when only the backup was
; good, so such a slot gets the bad copy's checksum in both copies);
; clears menuModeFlags bit 2, leaves menuCursor = 4. X preserved.
Save_StoreLatestCounter:
    phx
    .i16
    ldy #SAVE_SLOT_COUNT
    stz a:.loword(menuCursor)
@nextSlot:
    jsr Save_LocateCursorSlot
    .a8
    lda #$04
    bit a:.loword(menuModeFlags)
    bne @skip
    jsr Save_GetCursorSlotOffset
    lda a:.loword(saveCounterValue)
    sta f:SRAM_SLOTS+SaveSlot::latestSaveCount,x
    sta f:SRAM_SLOTS_BACKUP+SaveSlot::latestSaveCount,x
    jsr Save_SealSlot
@skip:
    lda #$04
    trb a:.loword(menuModeFlags)
    inc a:.loword(menuCursor)
    dey
    bne @nextSlot
    plx
    rts

; Out: saveCounterValue = latestSaveCount of the first usable slot (0 when none), X = its
; offset; menuCursor = that slot (4 when none).
Save_FindLatestCounter:
    stz a:.loword(menuCursor)
@nextSlot:
    jsr Save_LocateCursorSlot
    .a8
    lda #$04
    bit a:.loword(menuModeFlags)
    beq @found
    trb a:.loword(menuModeFlags)
    lda a:.loword(menuCursor)
    inc a
    sta a:.loword(menuCursor)
    cmp #SAVE_SLOT_COUNT
    bne @nextSlot
    lda #$00
    bra @store
@found:
    lda f:SRAM_SLOTS+SaveSlot::latestSaveCount,x
@store:
    sta a:.loword(saveCounterValue)
    rts

; Seals the slot at X (both copies): head and tail markers, checksum of the primary copy.
Save_SealSlot:
    .a8
    lda #SAVE_HEAD_MARKER
    sta f:SRAM_SLOTS+SaveSlot::headMarker,x
    sta f:SRAM_SLOTS_BACKUP+SaveSlot::headMarker,x
    lda #SAVE_TAIL_MARKER
    sta f:SRAM_SLOTS+SaveSlot::tailMarker,x
    sta f:SRAM_SLOTS_BACKUP+SaveSlot::tailMarker,x
    jsr Save_ComputeChecksum
    rep #$20
    .a16
    lda a:.loword(saveChecksum)
    sta f:SRAM_SLOTS+SaveSlot::checksum,x
    sta f:SRAM_SLOTS_BACKUP+SaveSlot::checksum,x
    sep #$20
    .a8
    rts

; Writes returnDoor to savedReturnDoor of the slot at X (both copies).
Save_WriteReturnDoor:
    rep #$20
    .a16
    lda f:returnDoor
    sta f:SRAM_SLOTS+SaveSlot::savedReturnDoor,x
    sta f:SRAM_SLOTS_BACKUP+SaveSlot::savedReturnDoor,x
    sep #$20
    .a8
    rts

; Copies 128 bytes from 7E:Y to the slot at X (both copies). Out: X, Y advanced.
Save_WriteBlock:
    .a8
    lda #$80
@copyByte:
    xba
    lda a:$0000,y
    sta f:SRAM_SLOTS,x
    sta f:SRAM_SLOTS_BACKUP,x
    inx
    iny
    xba
    dec a
    bne @copyByte
    rts

; Packs the 256 event flags at Y (low nibbles) into 128 bytes at the slot (both copies).
Save_WritePackedFlags:
    .a8
    lda #$80
    sta a:.loword(uiLoopCount)
@packPair:
    lda a:$0000,y
    asl a
    asl a
    asl a
    asl a
    sta a:.loword(packedHighNibble)
    lda a:$0001,y
    and #$0F
    ora a:.loword(packedHighNibble)
    sta f:SRAM_SLOTS,x
    sta f:SRAM_SLOTS_BACKUP,x
    iny
    iny
    inx
    dec a:.loword(uiLoopCount)
    bne @packPair
    rts

; Copies Actor bytes 0-5 of the three characters to the slot.
Save_WriteActorHeads:
    .i16
    ldy #.loword(actors)
    jsr Save_WriteActorHead
    ldy #.loword(actors+1*.sizeof(Actor))
    jsr Save_WriteActorHead
    ldy #.loword(actors+2*.sizeof(Actor))
    jsr Save_WriteActorHead
    rts

; Copies controllerConfig (3 bytes) to the slot. Sets DB = 0 for the copy.
Save_WriteControllerConfig:
    phb
    .a8
    lda #$00
    pha
    plb
    lda #$03
    .i16
    ldy #$0000
@copyByte:
    xba
    lda a:controllerConfig,y
    sta f:SRAM_SLOTS,x
    sta f:SRAM_SLOTS_BACKUP,x
    inx
    iny
    xba
    dec a
    bne @copyByte
    plb
    rts

; Writes one byte to the slot: the low nibble of the first controllerCharMask byte (controllers
; 0-2) whose bit 7 is set, or 1 when none is. Save_ReadControllerMask restores it to
; controller 0.
Save_WriteControllerMask:
    lda z:controllerCharMask
    .a8
    bit #$80
    bne @store
    lda z:controllerCharMask+1
    bit #$80
    bne @store
    lda z:controllerCharMask+2
    bit #$80
    bne @store
    lda #$01
@store:
    and #$0F
    sta f:SRAM_SLOTS,x
    sta f:SRAM_SLOTS_BACKUP,x
    inx
    rts

; Copies windowColours and windowStyle (17 bytes) to the slot.
Save_WriteWindowColours:
    .i16
    ldy #$0000
    .a8
    lda #$11
@copyByte:
    xba
    lda a:.loword(windowColours),y
    sta f:SRAM_SLOTS,x
    sta f:SRAM_SLOTS_BACKUP,x
    inx
    iny
    xba
    dec a
    bne @copyByte
    rts

; Copies the 12 bytes from windowPatterns (patterns, actionGridCells and one more) to the slot;
; the last byte is overwritten by saveCount afterwards.
Save_WriteWindowPatterns:
    .i16
    ldy #$0000
    .a8
    lda #$0C
@copyByte:
    xba
    lda a:.loword(windowPatterns),y
    sta f:SRAM_SLOTS,x
    sta f:SRAM_SLOTS_BACKUP,x
    inx
    iny
    xba
    dec a
    bne @copyByte
    rts

; Copies menuEntrance (2 bytes) to the slot.
Save_WriteEntrance:
    rep #$20
    .a16
    lda a:.loword(menuEntrance)
    sta f:SRAM_SLOTS,x
    sta f:SRAM_SLOTS_BACKUP,x
    inx
    inx
    sep #$20
    .a8
    rts

; Copies 6 bytes from 7E:Y to the slot at X (both copies).
Save_WriteActorHead:
    .a8
    lda #$06
@copyByte:
    xba
    lda a:$0000,y
    sta f:SRAM_SLOTS,x
    sta f:SRAM_SLOTS_BACKUP,x
    iny
    inx
    xba
    dec a
    bne @copyByte
    rts

; Out: X = menuCursor * SAVE_SLOT_SIZE (offset of the cursor's slot).
Save_GetCursorSlotOffset:
    rep #$20
    .a16
    lda a:.loword(menuCursor)
    and #$00FF
    xba
    asl a
    asl a
    tax
    sep #$20
    .a8
    rts
