; party/movement.s
; C0:D5ED-C0:D74F  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Party_MoveCharacter, Party_LimitToScreen

; Moves one character for this frame: skips it while hideTimer is positive or its slot is not
; active, honours the frame-skip counter (moveSkipDelay / moveSkipTimer), applies a nonzero zSpeed (not while effectState bit 7), fills the move scratch
; (footprint 12), applies ground effects and, when it still moves, Party_MoveWithCollision.
; In: X = actor (16-bit index); stored in moveActor.
Party_MoveCharacter:
    sep #$20
    .a8
    rep #$10
    .i16
    stx z:moveActor
    lda a:.loword(actors+Actor::hideTimer),x
    beq @checkSlot
    bmi @checkSlot
@return:
    rts
@checkSlot:
    lda a:.loword(actors+Actor::slotState),x
    beq @return
    bmi @return
    lda a:.loword(actors+Actor::moveSkipDelay),x
    beq @applyZ
    dec a:.loword(actors+Actor::moveSkipTimer),x
    bmi @reloadSkip
    rts
@reloadSkip:
    sta a:.loword(actors+Actor::moveSkipTimer),x
@applyZ:
    lda a:.loword(actors+Actor::effectState),x
    bmi @loadSpeeds
    lda a:.loword(actors+Actor::zSpeed),x
    beq @loadSpeeds
    jsr Actor_ApplyZSpeed
@loadSpeeds:
    lda a:.loword(actors+Actor::xSpeed),x
    sta z:moveSpeedX
    lda a:.loword(actors+Actor::ySpeed),x
    sta z:moveSpeedY
    ldy z:cameraX1
    sty z:moveCameraX
    ldy z:cameraY1
    sty z:moveCameraY
    lda #$0C
    sta z:moveFootprint
    lda a:.loword(actors+Actor::layerFlags),x
    sta z:moveLayerFlags
    bpl @loadPosition
    ldy z:cameraX2
    sty z:moveCameraX
    ldy z:cameraY2
    sty z:moveCameraY
@loadPosition:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),x
    sta z:moveX
    lda a:.loword(actors+Actor::yPos),x
    sta z:moveY
    jsr Actor_ApplyGroundEffects
    sep #$20
    .a8
    lda z:moveSpeedY
    ora z:moveSpeedX
    beq @done
    jsr Party_MoveWithCollision
@done:
    rts

; Moves character moveActor with the screen limits (Party_LimitToScreen) and tile collision
; (Actor_CheckTargetTile), then commits the step and scrolls the camera. A controlled character that is not hidden,
; outside map changes and events, records a new tile in groundTile and triggerTile and, on a tile
; with props+1 bit 4, sets eventTriggerActor and returnTileFlag. Clears blockedStepCount when it
; moves, and stores a nonzero props+1 & 7 in groundAttr when props bit 2 is clear; a blocked step increments it for an uncontrolled character with moveTimer 0.
; Out: carry clear = moved, set = blocked.
Party_MoveWithCollision:
    jsr Party_LimitToScreen
    jsr Actor_CheckTargetTile
    bcs @blocked
    rep #$10
    .i16
    sep #$20
    .a8
    ldx z:moveActor
    lda z:mapChangeState
    ora z:eventState
    bne @clearBlockedCount
    lda a:.loword(actors+Actor::controllerMask),x
    beq @clearBlockedCount
    lda a:.loword(actors+Actor::displayFlags),x
    bmi @clearBlockedCount
    lda z:targetTileNumber
    cmp a:.loword(actors+Actor::groundTile),x
    beq @sameTile
    sta a:.loword(actors+Actor::triggerTile),x
    sta a:.loword(actors+Actor::groundTile),x
@sameTile:
    lda z:targetTileProps+1
    and #$10
    beq @clearBlockedCount
    stx z:eventTriggerActor
    lda #$80
    sta a:.loword(actors+Actor::returnTileFlag),x
@clearBlockedCount:
    lda #$00
    sta a:.loword(actors+Actor::blockedStepCount),x
    lda z:targetTileProps
    and #$04
    bne @applyMove
    lda z:targetTileProps+1
    and #$07
    beq @applyMove
    sta a:.loword(actors+Actor::groundAttr),x
@applyMove:
    jsr Actor_ApplyMove
    jsr Camera_ScrollWithParty
    clc
    rts
@blocked:
    rep #$10
    sep #$20
    ldx z:moveActor
    lda a:.loword(actors+Actor::controllerMask),x
    ora a:.loword(actors+Actor::moveTimer),x
    bne @returnBlocked
    lda a:.loword(actors+Actor::blockedStepCount),x
    inc a
    sta a:.loword(actors+Actor::blockedStepCount),x
@returnBlocked:
    sec
    rts

; Screen limits for the step of character moveActor (no-op while mapChangeState). When the x step
; passes the scroll margin (Move_TestLeaveScreenX): an uncontrolled character loses moveSpeedX; a
; controlled one keeps it unless the camera scroll would push one of the other two characters out
; of the window (Move_CancelIfOtherLeavesX). The same for y. Out: carry is what the last test
; left: set when a step passed the margin, but the Move_CancelIfOtherLeaves* calls can leave
; either value; Actor_CheckTargetTile cancels the step on carry set. Widths at exit depend on the
; path: X stays 8-bit when no margin test passed (mapChangeState, no step, carry clear), and the
; Move_CancelIfOtherLeavesY tail exit leaves A 16-bit unless it cancelled or the slot is inactive.
Party_LimitToScreen:
    sep #$30
    .a8
    .i8
    lda z:mapChangeState
    beq @testX
    rts
@testX:
    lda z:moveSpeedX
    beq @testY
    jsr Move_TestLeaveScreenX
    bcc @testY
    sep #$20
    rep #$10
    .i16
    ldx z:moveActor
    lda a:.loword(actors+Actor::controllerMask),x
    bne @checkOthersX
    stz z:moveSpeedX
    bra @testY
@checkOthersX:
    lda z:moveActor+1
    beq @slot0X
    cmp #$02
    beq @slot1X
    ldx #$0000
    jsr Move_CancelIfOtherLeavesX
    ldx #$0200
    bra @checkLastX
@slot1X:
    ldx #$0000
    jsr Move_CancelIfOtherLeavesX
    bra @checkSlot2X
@slot0X:
    ldx #$0200
    jsr Move_CancelIfOtherLeavesX
@checkSlot2X:
    ldx #$0400
@checkLastX:
    jsr Move_CancelIfOtherLeavesX
@testY:
    sep #$20
    lda z:moveSpeedY
    beq @return
    jsr Move_TestLeaveScreenY
    bcc @return
    sep #$20
    rep #$10
    ldx z:moveActor
    lda a:.loword(actors+Actor::controllerMask),x
    beq @stopY
    lda z:moveActor+1
    beq @slot0Y
    cmp #$02
    beq @slot1Y
    ldx #$0000
    jsr Move_CancelIfOtherLeavesY
    ldx #$0200
    bra @checkLastY
@slot1Y:
    ldx #$0000
    jsr Move_CancelIfOtherLeavesY
    bra @checkSlot2Y
@slot0Y:
    ldx #$0200
    jsr Move_CancelIfOtherLeavesY
@checkSlot2Y:
    ldx #$0400
@checkLastY:
    jmp Move_CancelIfOtherLeavesY
@return:
    rts
@stopY:
    stz z:moveSpeedY
    rts
