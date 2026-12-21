; menu/sram.s
; C7:557A-C7:5979
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export Save_LoadSlot, Save_WriteSlot, Menu_UnhighlightItem, Menu_HighlightItem
.export Menu_LoadHighlightColours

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

; Removes the highlight from item menuCursor: palette bits of its frame (menuFrameList) set to
; 0, then the body shared with Menu_HighlightItem (cursor sound except in state 6, tilemap
; upload). JSL from the cursor movers of menu.
Menu_UnhighlightItem:
    .a8
    lda #$00
    sta a:.loword(itemPaletteBits)
    bra Menu_SetItemPalette

; Highlights item menuCursor: the tiles of its frame rectangle (menuFrameList: position, size)
; get palette 6 (Menu_LoadHighlightColours); plays the cursor sound except in state 6;
; requests the tilemap upload. JSL.
Menu_HighlightItem:
    .a8
    lda #$18
    sta a:.loword(itemPaletteBits)

; Common body: itemPaletteBits = palette bits ($00 or $18).
Menu_SetItemPalette:
    rep #$20
    .a16
    lda a:.loword(menuCursor)
    and #$00FF
    asl a
    asl a
    tax
    lda a:.loword(menuFrameList),x
    pha
    lda a:.loword(menuFrameList+2),x
    sta a:.loword(windowHeight)
    sep #$20
    .a8
    lda a:.loword(windowHeight)
    inc a
    inc a
    sta a:.loword(loopRows)
    plx
@nextRow:
    lda a:.loword(windowWidth)
    inc a
    inc a
    sta a:.loword(loopColumns)
    phx
@nextCell:
    lda a:.loword(menuTilemap+1),x
    and #$E3
    ora a:.loword(itemPaletteBits)
    sta a:.loword(menuTilemap+1),x
    inx
    inx
    dec a:.loword(loopColumns)
    bne @nextCell
    rep #$20
    .a16
    pla
    clc
    adc #$0040
    tax
    sep #$20
    .a8
    dec a:.loword(loopRows)
    bne @nextRow
    lda a:.loword(menuState)
    cmp #MENU_STATE_CONTROLLER
    beq @done
    jsl Ui_PlayCursorSoundFar
@done:
    lda #MENU_UPLOAD_TILEMAP
    tsb a:.loword(menuFlags)
    rtl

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

; Loads 3 colours from Pal_MenuColourSets+$30 into CGRAM 25-27 (palette 6, used for the
; highlight). JSL.
Menu_LoadHighlightColours:
    .a8
    lda #$19
    sta f:CGADD
    lda #$00
    xba
    lda #$30
    tax
    lda #$06
@copyByte:
    xba
    lda f:Pal_MenuColourSets,x
    sta f:CGDATA
    inx
    xba
    dec a
    bne @copyByte
    rtl
