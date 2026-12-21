; event/flow_ops.s
; C1:E9C4-C1:EE83  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Event_OpEnd, Event_OpYield, Event_OpReturn, Event_OpGatherParty
.export Event_OpToggleCharacterDisplayBit7, Event_OpHoldParty, Event_OpReleaseParty
.export Event_OpWaitMoves, Event_OpRefreshObjects, Event_OpRebuildMap, Event_OpSaveMap
.export Event_OpClearSavedMap, Event_OpWarpSavedMap, Event_OpShopSell, Event_OpShopForge
.export Event_OpJump, Event_OpWarp, Event_OpTriggerSpot, Event_OpTriggerWorldSpot, Event_OpGiveItem
.export Event_OpSystem, Event_OpCall, Event_OpWait, Event_OpIncFlag, Event_OpDecFlag
.export Event_OpPartyAdd, Event_OpPartyRemove, Event_OpScreenEffect, Event_OpShopBuy
.export Event_OpRestore

; Opcode $00: ends the script and releases the party (clears eventState, partyScriptControl,
; eventGatherPending, eventOtherActor, controllerNewButtons and bit 7 of each controllerCharMask byte);
; ends the frame (RTS). Also the tail of Event_OpTriggerSpot and Event_OpSystem 3/4.
Event_OpEnd:
    stz z:partyScriptControl
    stz z:eventState
    stz z:eventGatherPending
    stz z:eventOtherActor
    stz z:eventOtherActor+1
    stz z:controllerNewButtons
    stz z:controllerNewButtons+1
    stz z:controllerNewButtons+2
    lda z:controllerCharMask
    .a8
    and #$7F
    sta z:controllerCharMask
    lda z:controllerCharMask+1
    and #$7F
    sta z:controllerCharMask+1
    lda z:controllerCharMask+2
    and #$7F
    sta z:controllerCharMask+2
    rts

; Opcode $01: skips the opcode and ends the frame.
Event_OpYield:
    rep #$20
    .a16
    inc z:eventScriptPtr
    rts

; Opcode $02: returns from a script call (eventScriptPtr = eventReturnPtr) and continues with the next opcode.
Event_OpReturn:
    lda z:eventReturnPtr
    sta z:eventScriptPtr
    lda z:eventReturnPtr+1
    sta z:eventScriptPtr+1
    lda z:eventReturnPtr+2
    sta z:eventScriptPtr+2
    brl Event_Update

; Opcode $03: stops the characters other than eventTriggerActor (Actor_StopMotion), sets eventGatherPending
; and enters wait state EVENT_WAIT_GATHER (Event_WaitGather); steps 1 byte and ends the frame.
Event_OpGatherParty:
    .a8
    lda #EVENT_WAIT_GATHER
    sta z:eventGatherPending
    sta z:eventState
    rep #$10
    .i16
    ldx #$0000
    cpx z:eventTriggerActor
    beq @testChar1
    jsr Actor_StopMotion
@testChar1:
    ldx #$0200
    cpx z:eventTriggerActor
    beq @testChar2
    jsr Actor_StopMotion
@testChar2:
    ldx #$0400
    cpx z:eventTriggerActor
    beq @done
    jsr Actor_StopMotion
@done:
    rep #$20
    .a16
    inc z:eventScriptPtr
    rts

; Opcodes $04 / $05: toggles bit 7 of displayFlags of the three characters and ends the frame.
; What bit 7 shows is not established.
Event_OpToggleCharacterDisplayBit7:
    lda a:.loword(actors+Actor::displayFlags)
    .a8
    eor #$80
    sta a:.loword(actors+Actor::displayFlags)
    lda a:.loword(actors+$200+Actor::displayFlags)
    eor #$80
    sta a:.loword(actors+$200+Actor::displayFlags)
    lda a:.loword(actors+$400+Actor::displayFlags)
    eor #$80
    sta a:.loword(actors+$400+Actor::displayFlags)
    rep #$20
    .a16
    inc z:eventScriptPtr
    rts

; Opcode $06: sets partyScriptControl bit 7 and calls Party_StopIfIdle; when it returns carry clear the
; opcode is stepped over (Event_YieldNext), otherwise it is retried next frame. Ends the frame.
Event_OpHoldParty:
    .a8
    lda #$80
    tsb z:partyScriptControl
    jsl Party_StopIfIdle
    bcc Event_YieldNext
    rts

; Opcode $07: gives the party back to the player (clears partyScriptControl bit 7); falls through into
; Event_YieldNext.
Event_OpReleaseParty:
    lda z:partyScriptControl
    .a8
    and #$7F
    sta z:partyScriptControl

; Steps over the opcode and ends the frame.
Event_YieldNext:
    rep #$20
    .a16
    inc z:eventScriptPtr
    rts

; Opcode $08: waits until scripted moves are done.
Event_OpWaitMoves:
    .a8
    lda #EVENT_WAIT_MOVES
    sta z:eventState
    rep #$20
    .a16
    inc z:eventScriptPtr
    rts

; Opcode $09: re-checks the objects of the map (Event_RefreshObject) from slot 11 (slot 5 when mapEntityMode
; bit 7) down to slot 3; steps 1 byte and ends the frame.
Event_OpRefreshObjects:
    rep #$10
    .i16
    ldx #$1600
    bit z:mapEntityMode
    bpl @nextObject
    ldx #$0A00
@nextObject:
    stx z:refreshActor
    jsr Event_RefreshObject
    rep #$20
    .a16
    lda z:refreshActor
    sec
    sbc #.sizeof(Actor)
    tax
    cmp #$0600
    bcs @nextObject
    inc z:eventScriptPtr
    rts

; Re-evaluates one object's flag condition (Entity_CheckFlagCondition with Y = entityOffset) and removes it
; (Entity_RemoveObject) when the condition fails or the slot is already empty. In: X = object. RTS.
Event_RefreshObject:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @remove
    ldy a:.loword(actors+Actor::entityOffset),x
    jsl Entity_CheckFlagCondition
    bcs @done
@remove:
    jsl Entity_RemoveObject
@done:
    rts

; Opcode $0A: steps 1 byte, then Map_RefreshLayersFar with carry set (reloads the map frames, renumbers the
; trigger tiles and redraws the screen); ends the frame.
Event_OpRebuildMap:
    rep #$20
    .a16
    inc z:eventScriptPtr
    sec
    jsl Map_RefreshLayersFar
    rts

; Opcode $0B: stores lastDoor in returnDoor; steps 1 byte and ends the frame.
; Never runs: no event script uses opcode $0B.
Event_OpSaveMap:
    rep #$20
    .a16
    lda a:lastDoor
    sta a:returnDoor
    bra Event_AdvanceYield

; Opcode $0C: clears returnDoor; steps 1 byte and ends the frame.
; Never runs: no event script uses opcode $0C.
Event_OpClearSavedMap:
    rep #$20
    .a16
    stz a:returnDoor
    bra Event_AdvanceYield

; Opcode $0D: steps 1 byte and changes map through door returnDoor (tail-jumps to Event_Trigger with
; returnDoor | $0800).
; Never runs: no event script uses opcode $0D.
Event_OpWarpSavedMap:
    rep #$20
    .a16
    inc z:eventScriptPtr
    lda a:returnDoor
    ora #EVENT_ID_DOOR
    brl Event_Trigger

; Opcode $0E: opens the sell menu: Event_BeginShopMenu (X = eventOtherActor), Stub_Shop_OpenSell with
; A = mapHeaderBit8, then Event_EndShopMenu. Steps 1 byte.
Event_OpShopSell:
    rep #$30
    .a16
    .i16
    inc z:eventScriptPtr
    ldx z:eventOtherActor
    jsr Event_BeginShopMenu
    lda z:mapHeaderBit8
    and #$00FF
    jsl Stub_Shop_OpenSell
    brl Event_EndShopMenu

; Opcode $0F: opens the forge menu: Event_BeginShopMenu (X = eventOtherActor), Stub_Shop_OpenForge with
; A = mapHeaderBit8, then Event_EndShopMenu. Steps 1 byte.
Event_OpShopForge:
    rep #$30
    .a16
    .i16
    inc z:eventScriptPtr
    ldx z:eventOtherActor
    jsr Event_BeginShopMenu
    lda z:mapHeaderBit8
    and #$00FF
    jsl Stub_Shop_OpenForge
    brl Event_EndShopMenu

; Steps over the opcode and ends the frame.
; Never runs: reached only from the handlers of opcodes $0B and $0C, which no event script uses.
Event_AdvanceYield:
    rep #$20
    .a16
    inc z:eventScriptPtr
    rts

; Opcodes $10-$17: jump to script (opcode & 7) * $100 + operand: clears eventState so that Event_Trigger
; starts it, and continues with it in the same frame when it started (eventState non-zero), which is
; always the case (every id up to $7FF is a script); otherwise the frame would end.
Event_OpJump:
    stz z:eventState
    rep #$20
    .a16
    lda z:eventOpcode
    xba
    and #$07FF
    jsr Event_Trigger
    sep #$20
    .a8
    lda z:eventState
    bne @continue
    rts
@continue:
    brl Event_Update

; Opcodes $18-$1B: steps 2 bytes and changes map through door (opcode & 3) * $100 + operand (tail-jumps to
; Event_Trigger with $0800 added).
Event_OpWarp:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    lda z:eventOpcode
    xba
    and #$03FF
    ora #EVENT_ID_DOOR
    brl Event_Trigger

; Opcode $1C: steps 2 bytes, triggers id $0C00 + operand (Event_Trigger: flight to the Map_SpotsC00 cell),
; then ends the script (Event_OpEnd).
Event_OpTriggerSpot:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    lda z:eventOperand
    and #$00FF
    ora #$0C00
    jsr Event_Trigger
    sep #$20
    .a8
    brl Event_OpEnd

; Opcode $1D: steps 2 bytes, sets flightMode = (flightMode & $F0) | operand bit 6 (as bit 0) and tail-jumps
; to Event_Trigger with id $0D00 + (operand & $3F) (landing at the Map_SpotsD00 record,
; Field_RequestWorldMapLanding).
Event_OpTriggerWorldSpot:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    sep #$20
    .a8
    lda z:flightMode
    and #$F0
    bit z:eventOperand
    bvc @storeFlightMode
    ora #$01
@storeFlightMode:
    sta z:flightMode
    rep #$20
    .a16
    lda z:eventOperand
    and #$003F
    ora #$0D00
    brl Event_Trigger

; Opcode $1E: steps 2 bytes, gives item operand (Stub_Inventory_AddItem, X = eventTriggerActor) and
; continues with the next opcode.
Event_OpGiveItem:
    rep #$10
    .i16
    ldx z:eventScriptPtr
    inx
    inx
    stx z:eventScriptPtr
    ldx z:eventTriggerActor
    lda z:eventOperand
    jsl Stub_Inventory_AddItem
    brl Event_Update

; Opcode $1F: steps 2 bytes and runs system command operand: 0-2 Stub_Menu_RunScreen (X = command, A = 0)
; then Screen_RestoreAfterMenu; 3 / 4 flightX = flightY = $0D80, flightMode = 2 / $84,
; Field_RequestWorldMapLanding and Event_OpEnd; 5 nothing; 6 Stub_Menu_RunSaveScreen (A = lastDoor) then
; Screen_RestoreAfterMenu; 7 jml Reset_Entry; 8-11 Stub_Stats_ReequipPartyWeapons; 12 Stub_Treasure_Open
; (A = eventTriggerActor, X = eventOtherActor); 16 Stub_Party_SaveTriggerPosition (A = eventTriggerActor);
; 13-15 and 17+ jml Stub_Boot_ReloadProgram. Ends the frame.
Event_OpSystem:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    sep #$20
    .a8
    lda z:eventOperand
    cmp #$03
    bcs @sub3Up
    tax
    lda #$00
    jsl Stub_Menu_RunScreen
    jsr Screen_RestoreAfterMenu
    rts
@sub3Up:
    cmp #$05
    bcs @sub5Up
    cmp #$03
    bne @sub4
    rep #$20
    .a16
    lda #$0D80
    sta z:flightX
    lda #$0D80
    sta z:flightY
    sep #$20
    .a8
    lda #$02
    bra @startFlight
@sub4:
    rep #$20
    .a16
    lda #$0D80
    sta z:flightX
    lda #$0D80
    sta z:flightY
    sep #$20
    .a8
    lda #$84
@startFlight:
    sta z:flightMode
    jsl Field_RequestWorldMapLanding
    brl Event_OpEnd
@sub5Up:
    bne @sub6Up
    rts
@sub6Up:
    cmp #$06
    bne @sub7Up
    rep #$20
    .a16
    lda a:lastDoor
    jsl Stub_Menu_RunSaveScreen
    jsr Screen_RestoreAfterMenu
    rts
@sub7Up:
    .a8
    cmp #$07
    bne @sub8Up
    jml Reset_Entry
@sub8Up:
    cmp #$0C
    bcs @sub12Up
    jsl Stub_Stats_ReequipPartyWeapons
    rts
@sub12Up:
    bne @sub13Up
    rep #$30
    .a16
    .i16
    lda z:eventTriggerActor
    ldx z:eventOtherActor
    jsl Stub_Treasure_Open
    rts
@sub13Up:
    .a8
    cmp #$10
    bne @reloadProgram
    rep #$30
    .a16
    lda z:eventTriggerActor
    jsl Stub_Party_SaveTriggerPosition
    rts
@reloadProgram:
    jml Stub_Boot_ReloadProgram

; Opcodes $20-$27: call script (opcode & 7) * $100 + operand and come back (one level): eventReturnPtr =
; the next opcode, eventState = EVENT_STATE_IN_CALL, Event_Trigger; continues with the called script in
; the same frame when eventState is non-zero.
Event_OpCall:
    lda z:eventScriptPtr+2
    sta z:eventReturnPtr+2
    .a8
    lda #EVENT_STATE_IN_CALL
    sta z:eventState
    rep #$20
    .a16
    lda z:eventScriptPtr
    clc
    adc #$0002
    sta z:eventReturnPtr
    sep #$20
    .a8
    lda z:eventOpcode
    and #$07
    xba
    lda z:eventOperand
    jsr Event_Trigger
    sep #$20
    lda z:eventState
    bne @continue
    rts
@continue:
    brl Event_Update

; Opcode $28: operand 0 waits for a button (EVENT_WAIT_BUTTON; clears controllerNewButtons of
; eventTriggerActor's controller), otherwise waits operand frames (eventWaitTimer, EVENT_WAIT_TIMER).
; Steps 2 bytes and ends the frame. The controller index is controllerMask - 1 (3 -> 2) with no test for
; a mask of 0, which gives index $FF (the 0 then goes to 7E:01CB; Event_WaitButton uses controller 0 there).
Event_OpWait:
    lda z:eventOperand
    bne @timed
    .a8
    lda #EVENT_WAIT_BUTTON
    sta z:eventState
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::controllerMask),x
    dec a
    cmp #$03
    bne @haveController
    lda #$02
@haveController:
    sep #$20
    tax
    lda #$00
    sta z:controllerNewButtons,x
    bra @advance
@timed:
    sta z:eventWaitTimer
    lda #EVENT_WAIT_TIMER
    sta z:eventState
@advance:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    rts

; Opcode $29: increments the low nibble of eventFlags[operand] (stops at 15) and continues. Flag 0 at 0
; is special: with mapEntityMode bit 7 clear it sets that bit, clears controllerNewButtons and leaves the
; flag 0 (continues); with bit 7 set it sets the flag to 1, runs IrisEffect_Run and tail-jumps to
; Hud_RebuildSynced (ends the frame).
Event_OpIncFlag:
    ldx z:eventOperand
    beq @flag0
    lda a:.loword(eventFlags),x
@increment:
    inc a
    .a8
    and #$0F
    bne @storeValue
    lda #$0F
@storeValue:
    sta z:flagNibble
    bra Event_StoreFlagNibble
@flag0:
    lda a:.loword(eventFlags),x
    bne @increment
    lda z:mapEntityMode
    bmi @enableHud
    eor #$80
    sta z:mapEntityMode
    stz z:controllerNewButtons
    stz z:controllerNewButtons+1
    stz z:controllerNewButtons+2
    stz z:flagNibble
    bra Event_StoreFlagNibble
@enableHud:
    inc a:.loword(eventFlags),x
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    jsl IrisEffect_Run
    jmp Hud_RebuildSynced

; Opcode $2A: decrements the low nibble of eventFlags[operand] (stops at 0), falls into
; Event_StoreFlagNibble and continues.
Event_OpDecFlag:
    ldx z:eventOperand
    lda a:.loword(eventFlags),x
    .a8
    and #$0F
    dec a
    bpl @storeValue
    lda #$00
@storeValue:
    sta z:flagNibble

; Stores flagNibble in the low nibble of eventFlags,x, steps 2 bytes and continues with the next opcode.
Event_StoreFlagNibble:
    lda a:.loword(eventFlags),x
    .a8
    and #$F0
    ora z:flagNibble
    sta a:.loword(eventFlags),x
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    brl Event_Update

; Opcode $2B: adds character (operand & $0F) to the party: slotState = 1 (word store: +1 cleared),
; position of eventOtherActor, speeds 0, layerFlags / groundAttr / groundTile of eventTriggerActor, facing opposite
; to eventTriggerActor's, animKey = $FF; starts its AI (Ai_StartFar) and tail-jumps to Hud_RebuildSynced.
; Steps 2 bytes.
Event_OpPartyAdd:
    rep #$30
    .a16
    .i16
    ldy z:eventTriggerActor
    lda z:eventOperand-1                ; 16-bit lda: and #$0F00 keeps eventOperand bits 0-3
    and #$0F00
    asl a
    tax
    lda #SLOT_ACTIVE
    sta a:.loword(actors+Actor::slotState),x
    ldy z:eventOtherActor
    lda a:.loword(actors+Actor::xPos),y
    sta a:.loword(actors+Actor::xPos),x
    lda a:.loword(actors+Actor::yPos),y
    sta a:.loword(actors+Actor::yPos),x
    lda #$0000
    sta a:.loword(actors+Actor::xSpeed),x
    sta a:.loword(actors+Actor::zSpeed),x
    ldy z:eventTriggerActor
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    sep #$20
    .a8
    lda a:.loword(actors+Actor::layerFlags),y
    sta a:.loword(actors+Actor::layerFlags),x
    lda a:.loword(actors+Actor::groundAttr),y
    sta a:.loword(actors+Actor::groundAttr),x
    lda a:.loword(actors+Actor::groundTile),y
    sta a:.loword(actors+Actor::groundTile),x
    lda a:.loword(actors+Actor::facing),y
    cmp #FACING_RIGHT
    bcc @oppositeVertical
    eor #FACING_LEFT_BIT
    bra @storeFacing
@oppositeVertical:
    eor #$01
@storeFacing:
    sta a:.loword(actors+Actor::facing),x
    lda #ANIM_KEY_RESTART
    sta a:.loword(actors+Actor::animKey),x
    lda a:.loword(actors+Actor::typeId),x
    jsl Ai_StartFar
    jmp Hud_RebuildSynced

; Opcode $2C: removes character (operand & $0F) from the party: slotState = $80 (word store: +1 cleared);
; if a controller drove it, clears its controllerMask and that controller's controllerCharMask byte and calls
; Controller_ToggleCharacterFar. Steps 2 bytes and tail-jumps to Hud_RebuildSynced.
Event_OpPartyRemove:
    rep #$30
    .a16
    .i16
    lda z:eventOperand-1                ; 16-bit lda: and #$0F00 keeps eventOperand bits 0-3
    and #$0F00
    asl a
    tax
    lda #SLOT_OFF
    sta a:.loword(actors+Actor::slotState),x
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    sep #$20
    .a8
    lda a:.loword(actors+Actor::controllerMask),x
    beq @rebuildHud
    stz a:.loword(actors+Actor::controllerMask),x
    and #$0F
    dec a
    cmp #$03
    bne @haveController
    lda #$02
@haveController:
    sep #$10
    .i8
    tax
    lda #$00
    sta z:controllerCharMask,x
    jsl Controller_ToggleCharacterFar
@rebuildHud:
    jmp Hud_RebuildSynced

; Opcode $2D: screen and palette functions by the operand: 0 start a flash (effectCounter = 0, brightness saved
; in flashSavedBrightness, screenEffects bit 2), 1 effectCounter = 1, 2 / 3 / 4 screenShake = $E0 / $60 / 0,
; 5 / 6 / $80-$8F start a tint fade toward the colour word that follows (paletteAltSource = $20 / $60 / low
; nibble; Palette_SaveForFade; tintColour = 0; steps 4), 7 fade the tint back (paletteAltSource bit 7, only
; when it is non-zero), 8 screenEffects bit 3 (camera recentre) and wait (EVENT_WAIT_SCREEN). 5, 6, $80-$8F,
; 8 and 7 with a tint end the frame; the rest step 2 and continue with Event_Update. (event-script.md, op_2D)
Event_OpScreenEffect:
    lda z:eventOperand
    bpl @below80
    .a8
    cmp #$90
    bcs @jumpContinue
    and #$0F
    bra @startTint
@jumpContinue:
    brl @continue
@below80:
    bne @notFlash
    lda #$00
    sta a:effectCounter
    lda z:brightness
    sta a:flashSavedBrightness
    lda #SCREEN_FX_FLASH
    tsb z:screenEffects
    bra @continue
@notFlash:
    cmp #$01
    bne @notCounter
    lda #$01
    sta a:effectCounter
    bra @continue
@notCounter:
    cmp #$02
    bne @notShakeE0
    lda #$E0
    sta z:screenShake
    bra @continue
@notShakeE0:
    cmp #$03
    bne @notShake60
    lda #$60
    sta z:screenShake
    bra @continue
@notShake60:
    cmp #$04
    bne @notStopShake
    stz z:screenShake
    bra @continue
@notStopShake:
    cmp #$05
    bne @notTint20
    lda #$20
    bra @startTint
@notTint20:
    cmp #$06
    bne @notTint60
    lda #$60
@startTint:
    pha
    jsl Palette_SaveForFade
    pla
    sta z:paletteAltSource
    rep #$20
    .a16
    .i8
    ldy #$02
    lda [eventScriptPtr],y
    sta a:fadeTargetColour
    stz a:tintColour
    lda z:eventScriptPtr
    clc
    adc #$0004
    sta z:eventScriptPtr
    rts
@notTint60:
    .a8
    cmp #$07
    bne @notTintBack
    lda z:paletteAltSource
    beq @continue
    ora #$80
    sta z:paletteAltSource
@endFrame:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    rts
@notTintBack:
    .a8
    cmp #$08
    bne @continue
    lda #SCREEN_FX_RECENTRE
    tsb z:screenEffects
    lda #EVENT_WAIT_SCREEN
    sta z:eventState
    bra @endFrame
@continue:
    rep #$20
    .a16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    brl Event_Update

; Opcode $2E: opens the buy menu: Event_BeginShopMenu (X = eventOtherActor), Stub_Shop_OpenBuy with
; A = mapHeaderBit8, Y = operand (shop), then Event_EndShopMenu. Steps 2 bytes.
Event_OpShopBuy:
    rep #$30
    .a16
    .i16
    inc z:eventScriptPtr
    inc z:eventScriptPtr
    lda z:eventOperand
    and #$00FF
    tay
    ldx z:eventOtherActor
    jsr Event_BeginShopMenu
    lda z:mapHeaderBit8
    and #$00FF
    jsl Stub_Shop_OpenBuy
    brl Event_EndShopMenu

; Opcode $2F: restores HP (operand bits 6-7 clear: hp = hpMax), MP (bit 7: mp = mpMax) or status (bit 6:
; Event_RunCombatUpdate). Target from the low bits: 0 eventTriggerActor, 1-3 character n-1, 4+ all three.
; Steps 2 bytes and continues.
Event_OpRestore:
    rep #$10
    .i16
    ldy z:eventScriptPtr
    iny
    iny
    sty z:eventScriptPtr
    ldx z:eventTriggerActor
    lda z:eventOperand
    bmi @mpBit
    .a8
    cmp #$40
    bcs @statusBit
    and #$3F
    beq @restoreHp
    cmp #$04
    bcs @restoreAllHp
    dec a
    asl a
    xba
    lda #$00
    tax
@restoreHp:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hpMax),x
    sta a:.loword(actors+Actor::hp),x
    bra @continue
@restoreAllHp:
    rep #$20
    lda a:.loword(actors+Actor::hpMax)
    sta a:.loword(actors+Actor::hp)
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::hpMax)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::hp)
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::hpMax)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::hp)
    bra @continue
@mpBit:
    .a8
    and #$7F
    beq @restoreMp
    cmp #$04
    bcs @restoreAllMp
    dec a
    asl a
    xba
    lda #$00
    tax
@restoreMp:
    lda a:.loword(actors+Actor::mpMax),x
    sta a:.loword(actors+Actor::mp),x
    bra @continue
@restoreAllMp:
    lda a:.loword(actors+Actor::mpMax)
    sta a:.loword(actors+Actor::mp)
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::mpMax)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::mp)
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::mpMax)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::mp)
@continue:
    brl Event_Update
@statusBit:
    and #$3F
    beq @restoreStatus
    cmp #$04
    bcs @restoreAllStatus
    dec a
    asl a
    xba
    lda #$00
    tax
@restoreStatus:
    jsr Event_RunCombatUpdate
    brl Event_Update
@restoreAllStatus:
    ldx #$0000
    jsr Event_RunCombatUpdate
    ldx #$0200
    jsr Event_RunCombatUpdate
    ldx #$0400
    jsr Event_RunCombatUpdate
    brl Event_Update
