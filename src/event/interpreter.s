; event/interpreter.s
; C1:E753-C1:E9C4  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Event_TriggerFarResetDP, Event_TriggerFar, Event_Trigger, Event_UpdateFar, Event_Update

; Far entry of Event_Trigger for code that runs with another D or DB: sets
; D = 0 and DB = $7E. In: A (16 bit) = script id.
Event_TriggerFarResetDP:
    php
    phd
    phb
    rep #$20
    .a16
    pha
    lda #$0000
    tcd
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    pla
    jsr Event_Trigger
    plb
    pld
    plp
    rtl

; Far entry of Event_Trigger: sets DB = $7E. In: A (16-bit) = event id. X preserved. RTL, with 8-bit A and 16-bit X/Y.
Event_TriggerFar:
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    jsr Event_Trigger
    plb
    rtl

; Starts event A. Ids below EVENT_ID_DOOR are scripts (EventScripts_Low in bank $C9, from
; EVENT_ID_SECOND_BANK EventScripts_High in $CA), started only when eventState is idle or in-call: it sets
; eventScriptPtr and eventState = RUNNING; from idle it also marks eventTriggerActor's controller in
; controllerCharMask (bit 7), stops that actor unless a map change runs, and calls Event_ResetActorState.
; $0800-$0BFF take door id & $3FF (lastDoor; mapId, doorTargetX/Y from Map_Doors; mapChangeState = $40,
; mapChangeFlags = 0, Camera_SaveStateAndBackup first). $0C00-$0CFF: flight to the Map_SpotsC00 cell
; (flightX/Y, heading 0, mapChangeFlags = 4, Camera_SaveState); $0D00-$0D7F: landing at the Map_SpotsD00
; record (flightX/Y, flightTargetCellX, Field_RequestWorldMapLanding); both skipped while mapChangeState
; bit 7 (a 16-bit bit of the byte before it). Higher ids: nothing. Every path
; clears controllerNewButtons except a script started from in-call. In: A (16-bit) = id. X preserved. RTS.
Event_Trigger:
    rep #$30
    .a16
    .i16
    phx
    cmp #EVENT_ID_DOOR
    bcs @doorId
    sta z:triggerEventId
    lda z:eventState
    and #$00FF
    beq @accepted
    cmp #EVENT_STATE_IN_CALL
    beq @accepted
    brl @finish
@accepted:
    lda z:triggerEventId
    cmp #EVENT_ID_SECOND_BANK
    php
    and #$03FF
    asl a
    tax
    plp
    bcs @secondBank
    lda f:EventScripts_Low,x
    sta z:eventScriptPtr
    sep #$20
    .a8
    lda #$C9
    bra @storeBank
@secondBank:
    lda f:EventScripts_High,x
    sta z:eventScriptPtr
    sep #$20
    lda #$CA
@storeBank:
    sta z:eventScriptPtr+2
    lda z:eventState
    cmp #EVENT_STATE_RUNNING
    lda #EVENT_STATE_RUNNING
    sta z:eventState
    bcc @jumpStartScript
    plx
    rts
@jumpStartScript:
    brl @startScript
@doorId:
    .a16
    cmp #$0C00
    bcs @spotC00
    pha
    jsl Camera_SaveStateAndBackup
    rep #$20
    pla
    and #$03FF
    sta a:lastDoor
    asl a
    asl a
    tax
    lda f:Map_Doors,x
    and #$01FF
    sta z:mapId
    lda f:Map_Doors+1,x
    and #$00FF
    lsr a
    sta z:doorTargetX
    lda f:Map_Doors+2,x
    sta z:doorTargetY
    sep #$20
    .a8
    lda #MAP_STATE_DOOR
    sta z:mapChangeState
    stz z:mapChangeFlags
    brl @finish
@spotC00:
    .a16
    cmp #$0D00
    bcs @spotD00
    bit z:mapChangeState-1              ; 16-bit bit: N = mapChangeState bit 7
    bmi @spotC00Done
    and #$00FF
    asl a
    tax
    lda f:Map_SpotsC00,x
    sta z:spotCellX
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:flightX
    lda z:spotCellY
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:flightY
    stz z:flightHeading
    sep #$20
    .a8
    lda #MAP_CHANGE_MODE7_SCENE
    sta z:mapChangeFlags
    jsl Camera_SaveState
@spotC00Done:
    brl @finish
@spotD00:
    .a16
    cmp #$0D80
    bcs @idAboveD80
    bit z:mapChangeState-1              ; 16-bit bit: N = mapChangeState bit 7
    bmi @spotD00Done
    and #$007F
    asl a
    asl a
    tax
    lda f:Map_SpotsD00,x
    sta z:spotCellX
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:flightX
    lda z:spotCellY
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:flightY
    lda f:Map_SpotsD00+2,x
    sta a:flightTargetCellX
    jsl Field_RequestWorldMapLanding
@spotD00Done:
    brl @finish
@idAboveD80:
    cmp #$0E00
    bcs @idAboveE00
    brl @finish
@idAboveE00:
    cmp #$0F00
    bcs @finish
    brl @finish
@finish:
    rep #$10
    sep #$20
    .a8
    stz z:controllerNewButtons
    stz z:controllerNewButtons+1
    stz z:controllerNewButtons+2
    plx
    rts
@startScript:
    rep #$10
    sep #$20
    stz z:controllerNewButtons
    stz z:controllerNewButtons+1
    stz z:controllerNewButtons+2
    ldx z:eventTriggerActor
    ldy #$0000
    lda a:.loword(actors+Actor::controllerMask),x
    and #$07
    beq @testMapChange
    lsr a
    beq @markController
    iny
    lsr a
    beq @markController
    iny
@markController:
    lda a:controllerCharMask,y
    ora #$80
    sta a:controllerCharMask,y
@testMapChange:
    lda z:mapChangeState
    bne @resetState
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(actors+Actor::xSpeed),x
    sta a:.loword(actors+Actor::zSpeed),x
@resetState:
    jsr Event_ResetActorState
    plx
    rts

; Far entry of Event_Update: sets DB = $7E.
Event_UpdateFar:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    jsr Event_Update
    plb
    rtl

; Runs the event VM for one frame: a wait state's handler (Event_WaitHandlers) while eventState has bit 7
; set, otherwise the handler of the next opcode (eventOpcode = the next 2 script bytes; all opcodes $50
; and up are text). Handlers run with A/X/Y 8 bit and jump back here to continue, or rts to end the
; frame. Skipped while a fade runs (screenEffects bit 0), mapChangeState or bg3SceneState is non-zero, or
; mapChangeFlags bit 2.
Event_Update:
    sep #$30
    .a8
    .i8
    lda z:screenEffects
    and #SCREEN_FX_FADE
    ora z:mapChangeState
    ora z:bg3SceneState
    beq @active
@done:
    rts
@active:
    lda z:mapChangeFlags
    and #MAP_CHANGE_MODE7_SCENE
    bne @done
    lda z:eventState
    bpl @runOpcode
    asl a
    tax
    jmp (.loword(Event_WaitHandlers),x)
@runOpcode:
    rep #$20
    .a16
    lda [eventScriptPtr]
    sta z:eventOpcode
    sep #$20
    .a8
    cmp #$50
    bcc @dispatchOpcode
    lda #$50
@dispatchOpcode:
    asl a
    tax
    jmp (.loword(Event_OpcodeHandlers),x)

Event_WaitHandlers:
    ; handlers of eventState $80-$8F
    .addr .loword(Event_WaitGather)
    .addr .loword(Event_WaitText)
    .addr .loword(Event_WaitTimer)
    .addr .loword(Event_WaitButton)
    .addr .loword(Event_WaitNone)
    .addr .loword(Event_WaitMovesDone)
    .addr .loword(Event_WaitScreenRequest)
    .addr .loword(Event_WaitNoneUnused)
    .addr .loword(Event_WaitNoneUnused)
    .addr .loword(Event_WaitNoneUnused)
    .addr .loword(Event_WaitNoneUnused)
    .addr .loword(Event_WaitNoneUnused)
    .addr .loword(Event_WaitNoneUnused)
    .addr .loword(Event_WaitNoneUnused)
    .addr .loword(Event_WaitNoneUnused)
    .addr .loword(Event_WaitNoneUnused)

Event_OpcodeHandlers:
    ; handlers of opcodes $00-$50
    .addr .loword(Event_OpEnd)
    .addr .loword(Event_OpYield)
    .addr .loword(Event_OpReturn)
    .addr .loword(Event_OpGatherParty)
    .addr .loword(Event_OpToggleCharacterDisplayBit7)
    .addr .loword(Event_OpToggleCharacterDisplayBit7)
    .addr .loword(Event_OpHoldParty)
    .addr .loword(Event_OpReleaseParty)
    .addr .loword(Event_OpWaitMoves)
    .addr .loword(Event_OpRefreshObjects)
    .addr .loword(Event_OpRebuildMap)
    .addr .loword(Event_OpSaveMap)
    .addr .loword(Event_OpClearSavedMap)
    .addr .loword(Event_OpWarpSavedMap)
    .addr .loword(Event_OpShopSell)
    .addr .loword(Event_OpShopForge)
    .addr .loword(Event_OpJump)
    .addr .loword(Event_OpJump)
    .addr .loword(Event_OpJump)
    .addr .loword(Event_OpJump)
    .addr .loword(Event_OpJump)
    .addr .loword(Event_OpJump)
    .addr .loword(Event_OpJump)
    .addr .loword(Event_OpJump)
    .addr .loword(Event_OpWarp)
    .addr .loword(Event_OpWarp)
    .addr .loword(Event_OpWarp)
    .addr .loword(Event_OpWarp)
    .addr .loword(Event_OpTriggerSpot)
    .addr .loword(Event_OpTriggerWorldSpot)
    .addr .loword(Event_OpGiveItem)
    .addr .loword(Event_OpSystem)
    .addr .loword(Event_OpCall)
    .addr .loword(Event_OpCall)
    .addr .loword(Event_OpCall)
    .addr .loword(Event_OpCall)
    .addr .loword(Event_OpCall)
    .addr .loword(Event_OpCall)
    .addr .loword(Event_OpCall)
    .addr .loword(Event_OpCall)
    .addr .loword(Event_OpWait)
    .addr .loword(Event_OpIncFlag)
    .addr .loword(Event_OpDecFlag)
    .addr .loword(Event_OpPartyAdd)
    .addr .loword(Event_OpPartyRemove)
    .addr .loword(Event_OpScreenEffect)
    .addr .loword(Event_OpShopBuy)
    .addr .loword(Event_OpRestore)
    .addr .loword(Event_OpSetFlag)
    .addr .loword(Event_OpStartAction)
    .addr .loword(Event_OpWalk)
    .addr .loword(Event_OpSetBackdrop)
    .addr .loword(Event_OpStartActionNoWait)
    .addr .loword(Event_OpRedrawHud)
    .addr .loword(Event_OpAddSubGold)
    .addr .loword(Event_OpAddSubGold)
    .addr .loword(Event_OpIfTrigger)
    .addr .loword(Event_OpSetActorByte)
    .addr .loword(Event_OpSetAnimStep)
    .addr .loword(Event_OpIfController)
    .addr .loword(Event_OpIfPlayerCount)
    .addr .loword(Event_OpStall3D)
    .addr .loword(Event_OpStall3E)
    .addr .loword(Event_OpStall3F)
    .addr .loword(Event_OpSound)
    .addr .loword(Event_OpDrawMapPiece)
    .addr .loword(Event_OpIfFlagInRange)
    .addr .loword(Event_OpCombineFlag)
    .addr .loword(Event_OpStall44)
    .addr .loword(Event_OpStall45)
    .addr .loword(Event_OpStall46)
    .addr .loword(Event_OpStall47)
    .addr .loword(Event_OpCombineFlags)
    .addr .loword(Event_OpIfActorByte)
    .addr .loword(Event_OpIfActorByte)
    .addr .loword(Event_OpIfActorByte)
    .addr .loword(Event_OpIfActorByte)
    .addr .loword(Event_OpIfActorByte)
    .addr .loword(Event_OpIfActorByte)
    .addr .loword(Event_OpStall4F)
    .addr .loword(Event_OpText)
