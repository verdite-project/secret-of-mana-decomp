; field/ring_menu_open.s
; C0:BEFC-C0:C059  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Field_OpenRingMenu, Hud_DrawControllerMarks

; Opens the ring menu for actor Y (nothing while it has actionKind / effectState; that return leaves X and Y exchanged):
; eventTriggerActor = Y, waits a frame, Field_ScrollCameraForRingMenu (carry clear),
; Oam_RedrawObjectsForMenu, Field_RunRingMenu (X / Y as on entry), Oam_Clear, then scrolls back
; (Field_ScrollCameraForRingMenu, carry set) unless mapChangeFlags has MAP_CHANGE_MODE7_SCENE.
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
    jsr Field_ScrollCameraForRingMenu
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
    brl Field_ScrollCameraForRingMenu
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
Field_ScrollCameraForRingMenu:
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
