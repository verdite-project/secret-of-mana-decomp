; party/controllers.s
; C0:BCF3-C0:C059  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Controller_SwitchCharacter, Controller_ToggleCharacterFar, Controller_ToggleCharacter
.export Trigger_SetupForMap, Field_OpenRingMenu

; Select on controller Y (0-2): gives the controller the next free character after its own
; (0 -> 1, 2; 1 -> 2, 0; 2 or none -> 0, 1) through Controller_TakeCharacter, with
; switchFromActor = the actor it drove. In: Y = controller, DB saved. Out: 16-bit index; rts.
Controller_SwitchCharacter:
    sep #$20
    .a8
    rep #$10
    .i16
    stz z:switchFirstChoice
    stz z:switchSecondChoice
    stz z:switchFromActor
    phb
    lda #$7E
    pha
    plb
    lda a:controllerCharMask,y
    lsr a
    bcs @fromChar0
    lsr a
    bcs @fromChar1
    lda #$00
    sta z:switchFirstChoice+1
    lda #$02
    sta z:switchSecondChoice+1
    lda #$04
    bra @tryTake
@fromChar1:
    lda #$04
    sta z:switchFirstChoice+1
    lda #$00
    sta z:switchSecondChoice+1
    lda #$02
    bra @tryTake
@fromChar0:
    lda #$02
    sta z:switchFirstChoice+1
    lda #$04
    sta z:switchSecondChoice+1
    lda #$00
@tryTake:
    sta z:switchFromActor+1
    ldx z:switchFirstChoice
    jsr Controller_TakeCharacter
    bcs @done
    ldx z:switchSecondChoice
    jsr Controller_TakeCharacter
@done:
    plb
    rts

; Gives character X (actor offset) to controller Y when its slot is live, status has none of $C160
; and it has no controllerMask / heldControllerMask: controllerCharMask[Y] = character bit, actor
; controllerMask = controller bit (1, 2, 4), diagonalMove = 0; the old actor (switchFromActor)
; loses both masks and, when it had no heldControllerMask, gets its AI back (Actor_RestartAi);
; then Hud_DrawControllerMarks (DB = 0). Carry set on success, clear on failure.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Controller_TakeCharacter:
    lda a:.loword(actors+Actor::slotState),x
    beq Controller_TakeCharacterFail
    bmi Controller_TakeCharacterFail
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    and #STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_ENGULFED|STATUS_DEAD
    sep #$20
    .a8
    bne Controller_TakeCharacterFail
    lda a:.loword(actors+Actor::controllerMask),x
    ora a:.loword(actors+Actor::heldControllerMask),x
    bne Controller_TakeCharacterFail
    stx z:takeActor
    lda z:takeActor+1
    bne @storeMask
    inc a
@storeMask:
    sta a:controllerCharMask,y
    tya
    inc a
    cmp #$03
    bne @storeActorMask
    lda #$04
@storeActorMask:
    sta a:.loword(actors+Actor::controllerMask),x
    lda #$00
    sta a:.loword(actors+Actor::diagonalMove),x
    ldx z:switchFromActor
    stz a:.loword(actors+Actor::controllerMask),x
    lda a:.loword(actors+Actor::heldControllerMask),x
    stz a:.loword(actors+Actor::heldControllerMask),x

; Shared tail of Controller_TakeCharacter: with Z clear (the old heldControllerMask) skips
; Actor_RestartAi, then Hud_DrawControllerMarks, carry set. No jump from elsewhere found.
Controller_TakeCharacterFinish:
    bne @redrawMarks
    jsr Actor_RestartAi
    sep #$20
    .a8
@redrawMarks:
    phb
    lda #$00
    pha
    plb
    jsr Hud_DrawControllerMarks
    plb
    sec
    rts

; Failure exit of Controller_TakeCharacter: carry clear, rts.
Controller_TakeCharacterFail:
    clc
    rts

; Clears controllerMask and heldControllerMask of character 0 (actor slot 0) and restarts its AI;
; the caller has already cleared the controller's controllerCharMask.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra Controller_ReleaseActor.
Controller_ReleaseCharacter0:
    rep #$10
    .i16
    ldx #$0000
    bra Controller_ReleaseActor

; Same for character 1.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra Controller_ReleaseActor.
Controller_ReleaseCharacter1:
    rep #$10
    .i16
    ldx #$0200
    bra Controller_ReleaseActor

; Same for character 2.
; Entered with A 8-bit, X/Y 8-bit (traced); falls through into the next routine.
Controller_ReleaseCharacter2:
    rep #$10
    .i16
    ldx #$0400

; Entry: clears controllerMask and heldControllerMask of actor X, then
; Actor_RestartAi. In: X = actor offset (16-bit index).
Controller_ReleaseActor:
    sep #$20
    .a8
    lda #$00
    sta f:actors+Actor::controllerMask,x
    sta f:actors+Actor::heldControllerMask,x

; Restarts the AI of actor X for its typeId (Ai_StartFar).
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Actor_RestartAi:
    sep #$20
    .a8
    lda f:actors+Actor::typeId,x
    jsl Ai_StartFar
    rts

; Far entry of Controller_ToggleCharacter (DB = 0). Called from Joypad_ReadHardware (multitap
; change), Actor_ApplyRefreshFlags and Event_OpPartyRemove. In: X = controller.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rtl.
Controller_ToggleCharacterFar:
    phb
    .a8
    lda #$00
    pha
    plb
    jsr Controller_ToggleCharacter
    plb
    rtl

; Controller X takes or drops a character (skipped while controllerCharMask,x is
; negative), then Hud_DrawControllerMarks.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with brl Hud_DrawControllerMarks.
Controller_ToggleCharacter:
    lda z:controllerCharMask,x
    bpl Controller_ReassignAndMark

; Shared rts (Controller_ToggleCharacter skipping a held controller; Controller_ReassignCharacter's
; nothing-to-do exits).
Controller_ReturnRts:
    rts

; Controller_ToggleCharacter body: Controller_ReassignCharacter, then Hud_DrawControllerMarks.
Controller_ReassignAndMark:
    jsr Controller_ReassignCharacter
    brl Hud_DrawControllerMarks

; A (and Z) = controllerCharMask of controller X. With a character: nothing while that actor is
; busy (actionKind / effectState; for character bit 4 it reads actor slot 4, $0800, not $0400);
; else drops it (controllerCharMask = 0, Controller_ReleaseCharacterN) when another controller
; still drives someone. With none: takes the first character Controller_CanTakeCharacter, then
; Controller_CanKeepCharacter allows (carry clear; tried 0, 1, 2): controllerCharMask = its bit,
; controllerNewButtons cleared, actor controllerMask = controller bit (1, 2, 4) and diagonalMove = 0,
; or heldControllerMask when status has bits $60 or status+1 bits $41.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Controller_ReassignCharacter:
    beq @checkController
    stx z:reassignController
    dec a
    .a8
    cmp #$03
    bne @actorOffset
    lda #$04
@actorOffset:
    asl a
    xba
    lda #$00
    rep #$10
    .i16
    tax
    lda f:actors+Actor::actionKind,x
    ora f:actors+Actor::effectState,x
    sep #$10
    .i8
    bne Controller_ReturnRts
    ldx z:reassignController
@checkController:
    ldy z:controllerCharMask,x
    beq @takeFirstFree
    cpx #$00
    beq @checkOthersFor0
    cpx #$01
    beq @checkOthersFor1
    lda z:controllerCharMask
    bne @drop
    lda z:controllerCharMask+1
    bne @drop
    beq Controller_ReturnRts
@checkOthersFor1:
    lda z:controllerCharMask
    bne @drop
    lda z:controllerCharMask+2
    bne @drop
    beq Controller_ReturnRts
@checkOthersFor0:
    lda z:controllerCharMask+1
    bne @drop
    lda z:controllerCharMask+2
    beq Controller_ReturnRts
@drop:
    stz z:controllerCharMask,x
    tya
    ldy #$00
    lsr a
    bcs @releaseChar0
    lsr a
    bcs @releaseChar1
    brl Controller_ReleaseCharacter2
@releaseChar1:
    brl Controller_ReleaseCharacter1
@releaseChar0:
    brl Controller_ReleaseCharacter0
@takeFirstFree:
    txa
    inc a
    cmp #$03
    bne @storeMask
    lda #$04
@storeMask:
    sta z:takeControllerBit
    phb
    lda #$7E
    pha
    plb
    lda #$00
    jsl Controller_CanTakeCharacter
    bcc @takeChar0
    lda #$02
    jsl Controller_CanTakeCharacter
    bcc @takeChar1
    lda #$04
    jsl Controller_CanTakeCharacter
    bcc @takeChar2
    lda #$00
    jsl Controller_CanKeepCharacter
    bcc @takeChar0
    lda #$02
    jsl Controller_CanKeepCharacter
    bcc @takeChar1
    lda #$04
    jsl Controller_CanKeepCharacter
    bcc @takeChar2
    plb
    rts
@takeChar2:
    lda #$04
    bra @assign
@takeChar1:
    lda #$02
    bra @assign
@takeChar0:
    lda #$01
@assign:
    sta z:controllerCharMask,x
    cmp #$01
    bne @clearNewButtons
    lda #$00
@clearNewButtons:
    stz z:controllerNewButtons,x
    xba
    phx
    lda #$00
    rep #$10
    .i16
    tax
    lda a:.loword(actors+Actor::status)+1,x
    and #.hibyte(STATUS_SPACED_OUT|STATUS_ENGULFED)
    bne @hold
    lda a:.loword(actors+Actor::status),x
    and #STATUS_FROZEN|STATUS_PETRIFIED
    bne @hold
    lda z:takeControllerBit
    sta a:.loword(actors+Actor::controllerMask),x
    stz a:.loword(actors+Actor::diagonalMove),x
    bra @done
@hold:
    lda z:takeControllerBit
    sta a:.loword(actors+Actor::heldControllerMask),x
@done:
    sep #$10
    .i8
    plx
    plb
    rts

; After a map load: when event flag 0 is still clear and mapEntityMode bit 7 is set, clears that bit
; and copies tileBank of actor slot 4 to slot 6 (framePieceCount 4). Then firstTriggerTile = $C0 -
; (mapHeaderFlags & 3), and with mapHeaderFlags bit 2 (unless mapChangeFlags bit 7 or
; mapChangeFlags & 3 = 3) runs the map's first trigger word (bank $C8 at Map_TriggerPointers[mapId])
; & $FFF through Event_TriggerFar.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Trigger_SetupForMap:
    sep #$20
    .a8
    lda f:eventFlags
    bne @setFirstTrigger
    lda z:mapEntityMode
    bpl @setFirstTrigger
    and #$7F
    sta z:mapEntityMode
    lda f:actors+4*.sizeof(Actor)+Actor::tileBank
    sta f:actors+6*.sizeof(Actor)+Actor::tileBank
    lda #$04
    sta f:actors+6*.sizeof(Actor)+Actor::framePieceCount
@setFirstTrigger:
    lda z:mapHeaderFlags
    and #$03
    eor #$FF
    sec
    adc #$C0
    sta z:firstTriggerTile
    lda z:mapHeaderFlags
    and #$04
    bne @checkMapChange
@return:
    rts
@checkMapChange:
    lda z:mapChangeFlags
    bmi @return
    and #MAP_CHANGE_BG3_SCENE
    cmp #MAP_CHANGE_BG3_SCENE
    bne @runFirstTrigger
    rts
@runFirstTrigger:
    rep #$30
    .a16
    .i16
    lda z:mapId
    asl a
    tax
    lda f:Map_TriggerPointers,x
    tax
    lda f:^Map_TriggerPointers << 16,x
    and #$0FFF
    jsl Event_TriggerFar
    rts

; Opens the ring menu for actor Y (nothing while it has actionKind / effectState):
; eventTriggerActor = Y, waits a frame, RingMenu_ScrollCamera (carry clear),
; Oam_RedrawObjectsForMenu, Field_RunRingMenu (X / Y as on entry), Oam_Clear, then scrolls back
; (RingMenu_ScrollCamera, carry set) unless mapChangeFlags has MAP_CHANGE_MODE7_SCENE.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Field_OpenRingMenu:
    sep #$20
    .a8
    phx
    phy
    plx
    phx
    lda f:actors+Actor::actionKind,x
    ora f:actors+Actor::effectState,x
    beq @open
    plx
    ply
    rts
@open:
    stx z:eventTriggerActor
    lda #NMI_REQUEST_FRAME
    tsb z:nmiRequest
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi
    clc
    jsr RingMenu_ScrollCamera
    jsr Oam_RedrawObjectsForMenu
    rep #$10
    .i16
    ply
    plx
    jsl Field_RunRingMenu
    jsr Oam_Clear
    sep #$20
    lda #MAP_CHANGE_MODE7_SCENE
    bit z:mapChangeFlags
    bne @skipScrollBack
    sec
    brl RingMenu_ScrollCamera
@skipScrollBack:
    rts

; Draws the controller mark of each HUD record (record byte 5 = low byte of its BG3 address $5Bxx; 0 =
; no record) through Hud_DrawControllerMark, actor slots 0-2; only once event flag 0 is set. Waits
; for an NMI (nmiRequest = 2) first and writes VRAM low bytes (VMAIN 0).
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Hud_DrawControllerMarks:
    sep #$20
    .a8
    lda f:eventFlags
    bne @draw
    rts
@draw:
    rep #$10
    .i16
    lda #NMI_REQUEST_WAIT
    sta z:nmiRequest
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi
    stz a:VMAIN
    lda #$5B
    xba
    lda a:hudCharacters+5
    beq @record2
    ldx #$0000
    jsr Hud_DrawControllerMark
@record2:
    lda a:hudCharacters+21
    beq @record3
    ldx #$0200
    jsr Hud_DrawControllerMark
@record3:
    lda a:hudCharacters+37
    beq @done
    ldx #$0400
    jsr Hud_DrawControllerMark
@done:
    rts

; One HUD controller mark at VRAM word A - $21 (row above, one column left): tile $21 / $22 / $23
; for controller 1 / 2 / 3 (controllerMask, else heldControllerMask of actor X), $16 for none.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Hud_DrawControllerMark:
    rep #$20
    .a16
    sec
    sbc #$0021
    sta a:VMADDL
    sep #$20
    .a8
    lda f:actors+Actor::controllerMask,x
    bne @pickTile
    lda f:actors+Actor::heldControllerMask,x
    beq @noController
@pickTile:
    lsr a
    bcs @controller1
    lsr a
    bcs @controller2
    lda #$23
    bra @storeTile
@controller1:
    lda #$21
    bra @storeTile
@controller2:
    lda #$22
    bra @storeTile
@noController:
    lda #$16
@storeTile:
    sta a:VMDATAL
    rts

; Carry clear: ringPartyTopY = the smallest screen y of actor X and the live party actors without a
; controller; when it is above $64, scrolls the view up (cameraStepY with bit 7) by up to $1C pixels
; (ringCameraShift; two steps when $0F or more) so the party sits below the ring; else
; ringCameraShift = 0, carry clear. Carry set: scrolls back down by ringCameraShift.
; Entered with A 8-bit, X/Y 16-bit (traced); falls through into Camera_StepAndRedraw.
RingMenu_ScrollCamera:
    sep #$20
    .a8
    bcs @scrollBack
    lda f:actors+Actor::screenY,x
    sta z:ringPartyTopY
    lda f:actors+Actor::slotState
    beq @checkSlot1
    bmi @checkSlot1
    lda f:actors+Actor::controllerMask
    bne @checkSlot1
    lda f:actors+Actor::screenY
    cmp z:ringPartyTopY
    bcs @checkSlot1
    sta z:ringPartyTopY
@checkSlot1:
    lda f:actors+1*.sizeof(Actor)+Actor::slotState
    beq @checkSlot2
    bmi @checkSlot2
    lda f:actors+1*.sizeof(Actor)+Actor::controllerMask
    bne @checkSlot2
    lda f:actors+1*.sizeof(Actor)+Actor::screenY
    cmp z:ringPartyTopY
    bcs @checkSlot2
    sta z:ringPartyTopY
@checkSlot2:
    lda f:actors+2*.sizeof(Actor)+Actor::slotState
    beq @testTop
    bmi @testTop
    lda f:actors+2*.sizeof(Actor)+Actor::controllerMask
    bne @testTop
    lda f:actors+2*.sizeof(Actor)+Actor::screenY
    cmp z:ringPartyTopY
    bcs @testTop
    sta z:ringPartyTopY
@testTop:
    lda z:ringPartyTopY
    cmp #$64
    bcc @shiftDown
    lda #$00
    sta z:ringCameraShift
    clc
    rts
@shiftDown:
    lda #$64
    sec
    sbc z:ringPartyTopY
    cmp #$1C
    bcc @storeShift
    lda #$1C
@storeShift:
    sta z:ringCameraShift
    cmp #$0F
    bcs @twoSteps
    ora #$80
    bra Camera_StepAndRedraw
@twoSteps:
    lda #$8E
    jsr Camera_StepAndRedraw
    lda z:ringCameraShift
    sec
    sbc #$0E
    ora #$80
    brl Camera_StepAndRedraw
@scrollBack:
    lda z:ringCameraShift
    bne @stepBack
    rts
@stepBack:
    cmp #$0F
    bcc Camera_StepAndRedraw
    lda #$0E
    jsr Camera_StepAndRedraw
    lda z:ringCameraShift
    sec
    sbc #$0E

; One camera step of A (cameraStepY, sign and magnitude; cameraStepX = 0): Camera_Move,
; Map_UpdateScrollRequests, Oam_BeginFrame, Object_DrawAll, Oam_HideUnused, Oam_BeginFrame, then
; waits for the NMI. Out: carry set.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Camera_StepAndRedraw:
    sta z:cameraStepY
    stz z:cameraStepX
    jsr Camera_Move
    jsr Map_UpdateScrollRequests
    jsr Oam_BeginFrame
    jsr Object_DrawAll
    jsr Oam_HideUnused
    jsr Oam_BeginFrame
    sep #$20
    .a8
    lda #NMI_REQUEST_FRAME
    sta z:nmiRequest
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi
    sec
    rts
