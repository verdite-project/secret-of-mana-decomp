; actor/movement.s
; C0:D1FE-C0:DA6E  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Actor_MoveAll

; Moves every map object for this frame (Object_Move on actor slots 3-11, or slots 3-5 when
; mapEntityMode bit 7). Does nothing while objectSetupMode bit 7. In: D = $0000, DB = $7E.
Object_MoveAll:
    rep #$10
    .i16
    sep #$20
    .a8
    bit z:objectSetupMode
    bpl @start
    rts
@start:
    ldx #$0600
@nextObject:
    phx
    jsr Object_Move
    rep #$30
    .a16
    plx
    txa
    clc
    adc #.sizeof(Actor)
    tax
    sep #$20
    .a8
    bit z:mapEntityMode
    bmi @shortList
    cpx #12*.sizeof(Actor)
    bcc @nextObject
    rts
@shortList:
    cpx #6*.sizeof(Actor)
    bcc @nextObject
    rts

; Moves one map object for this frame. Honours the frame-skip counter (+$36 reload, +$37 count),
; applies zSpeed (Actor_ApplyZSpeed) unless effectState bit 7, fills the move scratch (speeds,
; camera of its layer, footprint from shadowSize), applies ground effects and, when it moves, tests
; the target tile (Actor_CheckTargetTile; in mapEntityMode bit 7 only for objects with
; typeRecord+4 bit 7), stores the tile's props+1 bits 0-2 in +$8E and commits the step
; (Actor_ApplyMove). A blocked step is dropped. In: X = actor (16-bit index); stored in moveActor.
Object_Move:
    sep #$20
    .a8
    stx z:moveActor
    lda a:.loword(actors+Actor::slotState),x
    bne @active
@return:
    rts
@active:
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
    lda a:.loword(actors+Actor::shadowSize),x
    and #$03
    inc a
    asl a
    asl a
    clc
    adc #$06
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
    bne @moving
    rts
@moving:
    ldx z:moveActor
    sep #$20
    bit z:mapEntityMode
    bpl @checkTile
    lda a:.loword(actors+Actor::typeRecord+4),x
    asl a
    bcc @applyMove
@checkTile:
    jsr Actor_CheckTargetTile
    bcs @done
    sep #$20
    rep #$10
    .i16
    ldx z:moveActor
    lda z:targetTileProps
    and #$04
    bne @applyMove
    lda z:targetTileProps+1
    and #$07
    beq @applyMove
    sta a:.loword(actors+Actor::groundAttr),x
@applyMove:
    jsr Actor_ApplyMove
@done:
    rts

; Adds A (zSpeed) to the actor's height, clamping to 0-$7F; zSpeed is zeroed when it clamps.
; In: A (8-bit) = zSpeed with N set from it (the caller's lda), X = actor.
Actor_ApplyZSpeed:
    bmi @falling
    clc
    adc a:.loword(actors+Actor::height),x
    bpl @store
    stz a:.loword(actors+Actor::zSpeed),x
    .a8
    lda #$7F
    bra @store
@falling:
    clc
    adc a:.loword(actors+Actor::height),x
    bpl @store
    stz a:.loword(actors+Actor::zSpeed),x
    lda #$00
@store:
    sta a:.loword(actors+Actor::height),x
    rts

; Applies moveOverride and the ground tile to the move speeds of actor moveActor (X is reloaded
; from it). moveOverride bits 0/1 zero moveSpeedX/Y (and cancel bit 2/3 for that axis), bits 2/3 force them
; from pushSpeedX/pushSpeedY; only bit 7 is kept. Unless the actor is busy (effectState, actionKind), the party is scripted or it is the
; event's actor: a charge gauge of 2 or more slows both speeds to 1; groundEffect high nibble $D0
; triggers the tile's event (Event_TriggerFar; eventTriggerActor = +$5B, eventOtherActor = X) when
; typeRecord+1 bit 7 and no event runs; $20 deflects or stops the step by frame phase (sound $EF
; for a controlled character); $30 is a conveyor (step (n >> 2) + 1 in direction n & 3, low
; nibble n); $40 queues ambient sound $70 | n (Field_QueueActorSoundIfIdleFar). Most paths end in
; Actor_SelectMoveAnimation (brl); the conveyor calls it first. Out: moveSpeedX/Y adjusted.
Actor_ApplyGroundEffects:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:moveActor
    lda a:.loword(actors+Actor::moveOverride),x
    beq @checkTileEffects
    bit #$01
    beq @testLockY
    and #$8A
    stz z:moveSpeedX
@testLockY:
    bit #$02
    beq @testForceX
    and #$85
    stz z:moveSpeedY
@testForceX:
    bit #$04
    beq @testForceY
    xba
    lda a:.loword(actors+Actor::pushSpeedX),x
    sta z:moveSpeedX
    xba
@testForceY:
    bit #$08
    beq @keepOverrideFlag
    xba
    lda a:.loword(actors+Actor::pushSpeedY),x
    sta z:moveSpeedY
    xba
@keepOverrideFlag:
    and #$80
    sta a:.loword(actors+Actor::moveOverride),x
@checkTileEffects:
    sep #$20
    lda a:.loword(actors+Actor::effectState),x
    bne @selectAnimation
    lda a:.loword(actors+Actor::actionKind),x
    bne @selectAnimation
    lda z:partyScriptControl
    bmi @selectAnimation
    lda z:eventState
    beq @checkCharge
    cpx #3*.sizeof(Actor)
    bcc @checkTriggerActor
    cpx z:eventOtherActor
    beq @selectAnimation
    bne @readTileKind
@checkTriggerActor:
    cpx z:eventTriggerActor
    beq @selectAnimation
@checkCharge:
    lda a:.loword(actors+Actor::chargeGauge+1),x
    bne @chargeSlowX
    lda a:.loword(actors+Actor::chargeGauge),x
    cmp #$02
    bcc @readTileKind
@chargeSlowX:
    lda z:moveSpeedX
    beq @chargeSlowY
    asl a
    lda #$02
    ror a
    sta z:moveSpeedX
@chargeSlowY:
    lda z:moveSpeedY
    beq @readTileKind
    asl a
    lda #$02
    ror a
    sta z:moveSpeedY
@readTileKind:
    lda a:.loword(actors+Actor::groundEffect),x
    sta z:groundEffectCopy
    and #$F0
    beq @selectAnimation
    cmp #$D0
    bne @notEventTile
    bit a:.loword(actors+Actor::typeRecord+1),x
    bpl @selectAnimation
    lda z:eventState
    bne @selectAnimation
    brl @eventTile
@notEventTile:
    cmp #$20
    beq @tileKind20
    cmp #$30
    beq @conveyor
    cmp #$40
    bne @selectAnimation
    lda z:groundEffectCopy
    and #$0F
    ora #$70
    cmp z:queuedSound
    beq @selectAnimation
    ora #$80
    jsl Field_QueueActorSoundIfIdleFar
@selectAnimation:
    brl Actor_SelectMoveAnimation
@tileKind20:
    lda z:frameCounter
    and #$04
    beq @kind20StopPhase
    lda #$02
    and z:groundEffectCopy
    beq @driftDone
    lda z:frameCounter
    lsr a
    bcs @driftDone
    lsr z:groundEffectCopy
    lda z:moveSpeedX
    beq @driftDone
    bcs @storeDriftY
    eor #$80
@storeDriftY:
    sta z:moveSpeedY
@driftDone:
    brl Actor_SelectMoveAnimation
@kind20StopPhase:
    lda z:groundEffectCopy
    and #$02
    beq @testMovingY
    lda z:moveSpeedX
    beq @stopDone
@stopAndBuzz:
    stz z:moveSpeedX
    stz z:moveSpeedY
    bit z:queuedSound
    bmi @stopDone
    lda a:.loword(actors+Actor::controllerMask),x
    beq @stopDone
    lda z:frameCounter
    and #$07
    bne @stopDone
    lda #$EF
    jsr Field_QueueActorSound
@stopDone:
    brl Actor_SelectMoveAnimation
@testMovingY:
    lda z:moveSpeedY
    bne @stopAndBuzz
    brl Actor_SelectMoveAnimation
@conveyor:
    lda z:groundEffectCopy
    pha
    jsr Actor_SelectMoveAnimation
    sep #$20
    pla
    and #$0F
    pha
    lsr a
    lsr a
    inc a
    sta z:conveyorStep
    pla
    and #$03
    beq @conveyorYMinus
    dec a
    beq @conveyorYPlus
    dec a
    beq @conveyorXMinus
    lda z:moveSpeedX
    bpl @addPushX
    eor #$7F
    inc a
@addPushX:
    clc
    adc z:conveyorStep
    bpl @storeAddX
    eor #$7F
    inc a
    ora #$80
@storeAddX:
    sta z:moveSpeedX
    rts
@conveyorXMinus:
    lda z:moveSpeedX
    bpl @subPushX
    eor #$7F
    inc a
@subPushX:
    sec
    sbc z:conveyorStep
    bpl @storeSubX
    eor #$7F
    inc a
    ora #$80
@storeSubX:
    sta z:moveSpeedX
    rts
@conveyorYPlus:
    lda z:moveSpeedY
    bpl @addPushY
    eor #$7F
    inc a
@addPushY:
    clc
    adc z:conveyorStep
    bpl @storeAddY
    eor #$7F
    inc a
    ora #$80
@storeAddY:
    sta z:moveSpeedY
    rts
@conveyorYMinus:
    lda z:moveSpeedY
    bpl @subPushY
    eor #$7F
    inc a
@subPushY:
    sec
    sbc z:conveyorStep
    bpl @storeSubY
    eor #$7F
    inc a
    ora #$80
@storeSubY:
    sta z:moveSpeedY
    rts
@eventTile:
    lda a:.loword(actors+Actor::actionKind),x
    ora a:.loword(actors+Actor::height),x
    bne @noTrigger
    rep #$20
    .a16
    lda a:.loword(actors+Actor::pushedBy),x
    sta z:eventTriggerActor
    stx z:eventOtherActor
    stz z:moveSpeedX
    stz a:.loword(actors+Actor::xSpeed),x
    lda a:.loword(actors+Actor::groundEffect),x
    stz a:.loword(actors+Actor::groundEffect),x
    pha
    and #$000F
    sta z:groundEventLow
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    and #$0FF0
    ora z:groundEventLow
    jsl Event_TriggerFar
@noTrigger:
    rts

; Clears the actor's moveOverride (the exit Actor_SelectMoveAnimation takes when it picks no
; animation). In: X = actor.
Actor_ClearForcedMove:
    sep #$20
    .a8
    lda #$00
    sta a:.loword(actors+Actor::moveOverride),x
    rts

; Picks a character's facing and animId from its movement (actor moveActor; X is reloaded from
; it). Objects (slot 3+), busy actors (actionKind, effectState, +$67, status & $4160) only get
; moveOverride cleared (Actor_ClearForcedMove). +$2F nonzero is used as the animId. Facing comes from
; xSpeed/ySpeed unless +$1D bits 4-5. animId: 0 standing, 1 walking (speed < 3), 2 running, 3
; standing ready in mapEntityMode bit 7, 4 charging there, 8 when moveOverride bit 7. Status $8404:
; status bit 15 turns a moveSpeedX/Y of 3+ into 2, status bit 2 / bit 10 turns 2+ into 1 (sign kept;
; not while mapChangeState), with their own animIds (bit 15: 0/1; bit 10: always 4; bit 2 only: 0/4).
Actor_SelectMoveAnimation:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:moveActor
    cpx #3*.sizeof(Actor)
    bcs Actor_ClearForcedMove
    lda a:.loword(actors+Actor::actionKind),x
    ora a:.loword(actors+Actor::effectState),x
    bne Actor_ClearForcedMove
    lda a:.loword(actors+Actor::forcedAnimId),x
    bne @useFixedAnim
    lda a:.loword(actors+Actor::aiMoveActive),x
    bne Actor_ClearForcedMove
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_ENGULFED
    bne Actor_ClearForcedMove
    bit #STATUS_TANGLED|STATUS_BARREL|STATUS_DEAD
    sep #$20
    .a8
    beq @normalMove
    brl @statusMove
@normalMove:
    lda a:.loword(actors+Actor::padButtons),x
    bit #$30
    beq @faceFromSpeed
    and #$80
    sta a:.loword(actors+Actor::padButtons),x
    bra @pickAnim
@faceFromSpeed:
    lda a:.loword(actors+Actor::xSpeed),x
    beq @faceFromY
    bmi @faceLeft
    lda #$02
    bra @storeFacing
@faceLeft:
    lda #$82
    bra @storeFacing
@faceFromY:
    lda a:.loword(actors+Actor::ySpeed),x
    beq @pickAnim
    bmi @faceUp
    lda #$01
    bra @storeFacing
@faceUp:
    lda #FACING_UP
@storeFacing:
    sta a:.loword(actors+Actor::facing),x
@pickAnim:
    lda z:moveSpeedX
    bne @moving
    lda z:moveSpeedY
    bne @moving
    lda a:.loword(actors+Actor::moveOverride),x
    bmi @overrideAnim
    bit z:mapEntityMode
    bpl @standing
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    bne @standing
    lda #$03
@useFixedAnim:
    bra @storeAnim
@standing:
    lda #$00
    bra @storeAnim
@moving:
    xba
    lda a:.loword(actors+Actor::moveOverride),x
    bpl @notOverride
    stz a:.loword(actors+Actor::moveOverride),x
    lda #$08
    bne @storeAnim
@notOverride:
    bit z:mapEntityMode
    bpl @walkOrRun
    lda a:.loword(actors+Actor::chargeGauge),x
    ora a:.loword(actors+Actor::chargeGauge+1),x
    beq @walkOrRun
    lda #$04
    bra @storeAnim
@walkOrRun:
    xba
    and #$7F
    cmp #$03
    lda #$01
    bcc @storeAnim
    lda #$02
@storeAnim:
    sta a:.loword(actors+Actor::animId),x
    rts
@overrideAnim:
    stz a:.loword(actors+Actor::moveOverride),x
    lda #$08
    bne @storeAnim
@statusMove:
    lda z:mapChangeState
    bne @statusFacing
    lda a:.loword(actors+Actor::status+1),x
    bpl @testSlowStatus
    lda z:moveSpeedX
    asl a
    cmp #$06
    bcc @capYTo3
    lda #$04
    asl z:moveSpeedX
    ror a
    sta z:moveSpeedX
@capYTo3:
    lda z:moveSpeedY
    asl a
    cmp #$06
    bcc @testSlowStatus
    lda #$04
    asl z:moveSpeedY
    ror a
    sta z:moveSpeedY
@testSlowStatus:
    lda a:.loword(actors+Actor::status),x
    ora a:.loword(actors+Actor::status+1),x
    bit #$04
    beq @statusFacing
    lda z:moveSpeedX
    asl a
    cmp #$04
    bcc @capYTo2
    lda #$02
    asl z:moveSpeedX
    ror a
    sta z:moveSpeedX
@capYTo2:
    lda z:moveSpeedY
    asl a
    cmp #$04
    bcc @statusFacing
    lda #$02
    asl z:moveSpeedY
    ror a
    sta z:moveSpeedY
@statusFacing:
    lda a:.loword(actors+Actor::xSpeed),x
    beq @statusFaceFromY
    bmi @statusFaceLeft
    lda #$02
    bra @statusStoreFacing
@statusFaceLeft:
    lda #$82
    bra @statusStoreFacing
@statusFaceFromY:
    lda a:.loword(actors+Actor::ySpeed),x
    beq @statusPickAnim
    bmi @statusFaceUp
    lda #$01
    bra @statusStoreFacing
@statusFaceUp:
    lda #FACING_UP
@statusStoreFacing:
    sta a:.loword(actors+Actor::facing),x
@statusPickAnim:
    lda a:.loword(actors+Actor::status+1),x
    bpl @statusSlowAnim
    lda z:moveSpeedX
    ora z:moveSpeedY
    cmp #$01
    lda #$00
    rol a
    brl @storeAnim
@statusSlowAnim:
    bit #$04
    beq @statusOtherAnim
    lda #$04
    brl @storeAnim
@statusOtherAnim:
    lda z:moveSpeedX
    ora z:moveSpeedY
    beq @statusStoreAnim
    lda #$04
@statusStoreAnim:
    brl @storeAnim

; Field step for all actors (Field_RunFrame): skipped while partyScriptControl bit 6. Sets DB = $7E
; (restored on exit), runs Party_UpdateObjectContacts, moves the three characters
; (Party_MoveCharacter) and the objects (Object_MoveAll).
Actor_MoveAll:
    sep #$20
    .a8
    bit z:partyScriptControl
    bvc @run
    rts
@run:
    phb
    lda #$7E
    pha
    plb
    jsl Party_UpdateObjectContacts
    rep #$10
    .i16
    ldx #$0000
    jsr Party_MoveCharacter
    rep #$10
    ldx #$0200
    jsr Party_MoveCharacter
    rep #$10
    ldx #$0400
    jsr Party_MoveCharacter
    jsr Object_MoveAll
    plb
    rts

; Moves one character for this frame: skips it while hideTimer is positive or its slot is not
; active, honours the frame-skip counter (+$36/+$37), applies zSpeed, fills the move scratch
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
; (Actor_CheckTargetTile), then commits the step and scrolls the camera. A controlled character,
; outside map changes and events, records a new tile in groundTile and triggerTile and, on a tile
; with props+1 bit 4, sets eventTriggerActor and returnTileFlag. Clears controllerMask+1 when it
; moves; a blocked step increments it for an uncontrolled character with moveTimer 0.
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
    bne @clearContact
    lda a:.loword(actors+Actor::controllerMask),x
    beq @clearContact
    lda a:.loword(actors+Actor::displayFlags),x
    bmi @clearContact
    lda z:targetTileNumber
    cmp a:.loword(actors+Actor::groundTile),x
    beq @sameTile
    sta a:.loword(actors+Actor::triggerTile),x
    sta a:.loword(actors+Actor::groundTile),x
@sameTile:
    lda z:targetTileProps+1
    and #$10
    beq @clearContact
    stx z:eventTriggerActor
    lda #$80
    sta a:.loword(actors+Actor::returnTileFlag),x
@clearContact:
    lda #$00
    sta a:.loword(actors+Actor::controllerMask+1),x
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
    lda a:.loword(actors+Actor::controllerMask+1),x
    inc a
    sta a:.loword(actors+Actor::controllerMask+1),x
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
; Move_CancelIfOtherLeavesY tail exit leaves A 16-bit unless it cancelled.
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

; Collision test for the step of actor moveActor. Runs Map_TestActorStep (for a character not when
; eventFlags+1 bit 0, a door walk below mode 5, partyScriptControl / eventGatherPending bit 7, or an
; event while a character has displayFlags bit 7); for a character whose step was deflected
; (moveDeflectedX/Y) it re-runs Party_LimitToScreen on the single-axis step. Then reads the target
; cell from the layer map (7F:0000, or 7F:4000 for moveLayerFlags bit 7) and its 4 property bytes
; (layer1TileProps / layer2TileProps), and updates moveLayerFlags (props bit 3: layer switch, bits
; 0-2: level). Out: carry set = blocked; clear = targetCellIndex, targetTileNumber, targetTileProps(2)
; set.
Actor_CheckTargetTile:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$7F
    sta z:moveTileProps+2
    sta z:moveLayerCells+2
    lda z:moveLayerFlags
    bmi @layer2
    ldx #$0000
    stx z:moveLayerCells
    ldx #$B800
    stx z:moveTileProps
    bra @setUp
@layer2:
    ldx #$4000
    stx z:moveLayerCells
    ldx #$BC00
    stx z:moveTileProps
@setUp:
    ldx #$0000
    stx z:moveDeflectedY
    sep #$20
    lda z:moveActor+1
    cmp #$06
    bcs @testStep
    lda a:.loword(eventFlags+1)
    lsr a
    bcs @skipStepTest
    lda z:mapChangeState
    bit #MAP_STATE_DOOR_WALK
    beq @checkScriptControl
    lda z:doorWalkMode
    cmp #$05
    bcc @skipStepTest
@checkScriptControl:
    lda z:partyScriptControl
    ora z:eventGatherPending
    bmi @skipStepTest
    lda z:eventState
    beq @testStep
    lda a:.loword(actors+Actor::displayFlags)
    ora a:.loword(actors+1*.sizeof(Actor)+Actor::displayFlags)
    ora a:.loword(actors+2*.sizeof(Actor)+Actor::displayFlags)
    bpl @testStep
@skipStepTest:
    brl @readTile
@testStep:
    jsl Map_TestActorStep
    bcc @stepOpen
    rts
@cancelStep:
    rep #$20
    .a16
    stz z:moveSpeedX
    sec
    rts
@stepOpen:
    sep #$20
    .a8
    lda z:moveActor+1
    cmp #$06
    bcs @readTile
    lda z:moveDeflectedY
    beq @testDeflectX
    lda z:moveSpeedX
    beq @readTile
    lda z:moveSpeedY
    sta z:moveDeflectedY
    stz z:moveSpeedY
    jsr Party_LimitToScreen
    bcs @cancelStep
    sep #$20
    lda z:moveDeflectedY
    sta z:moveSpeedY
    bra @readTile
@testDeflectX:
    lda z:moveDeflectedX
    beq @readTile
    lda z:moveSpeedY
    beq @readTile
    lda z:moveSpeedX
    sta z:moveDeflectedX
    stz z:moveSpeedX
    jsr Party_LimitToScreen
    bcs @cancelStep
    sep #$20
    lda z:moveDeflectedX
    sta z:moveSpeedX
@readTile:
    sep #$20
    rep #$10
    lda z:moveSpeedX
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @stepLeft
    clc
    adc z:moveX
    cmp z:layer1PixelWidth
    bcc @storeColumn
    sbc z:layer1PixelWidth
    bra @storeColumn
@stepLeft:
    eor #$FFFF
    sec
    adc z:moveX
    bpl @storeColumn
    clc
    adc z:layer1PixelWidth
@storeColumn:
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:targetCellIndex
    sep #$20
    .a8
    lda z:moveSpeedY
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @stepUp
    clc
    adc z:moveY
    cmp z:layer1PixelHeight
    bcc @makeIndex
    sbc z:layer1PixelHeight
    bra @makeIndex
@stepUp:
    eor #$FFFF
    sec
    adc z:moveY
    bpl @makeIndex
    clc
    adc z:layer1PixelHeight
@makeIndex:
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:targetCellIndex
    sta z:targetCellIndex
    tay
    lda [moveLayerCells],y
    and #$00FF
    sta z:targetTileNumber
    asl a
    asl a
    tay
    lda [moveTileProps],y
    sta z:targetTileProps
    iny
    iny
    lda [moveTileProps],y
    sta z:targetTileProps2
    sep #$20
    .a8
    lda z:targetTileProps
    and #$08
    beq @notLayerSwitch
    and z:moveLayerFlags
    bne @done
    lda z:moveLayerFlags
    eor #$88
    and #$F8
    sta z:moveLayerFlags
    bra @done
@notLayerSwitch:
    lda z:targetTileProps
    and #$07
    cmp #$03
    bcc @setLayerLevel
    lda z:moveLayerFlags
    and #$F7
    bra @storeLayerFlags
@setLayerLevel:
    sta z:targetLayerLevel
    lda z:moveLayerFlags
    and #$F0
    ora z:targetLayerLevel
@storeLayerFlags:
    sta z:moveLayerFlags
@done:
    clc
    rts

; Commits the step of actor X: stores moveLayerFlags in layerFlags (an uncontrolled character on a
; bit-3 tile takes bit 7 from the leader's), records a changed ground effect (targetTileProps2 into
; lastGroundEffect, groundEffect, +$49), and adds the sign-magnitude speeds to xPos/yPos wrapped
; at the layer size. For a character (slot 0-2) cameraStepX/Y = the speed when the new screen
; position is past the scroll margin in the move direction (x $38/$C8, y $48/$B0), else 0; for an
; object they are 0. In: X = actor, move scratch.
Actor_ApplyMove:
    sep #$20
    .a8
    .i16
    cpx #3*.sizeof(Actor)
    bcs @storeLayerFlags
    lda z:moveLayerFlags
    and #$08
    beq @storeLayerFlags
    lda a:.loword(actors+Actor::controllerMask),x
    bne @storeLayerFlags
    phx
    ldx z:leaderActor
    asl z:moveLayerFlags
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    ror z:moveLayerFlags
    plx
@storeLayerFlags:
    lda z:moveLayerFlags
    sta a:.loword(actors+Actor::layerFlags),x
    lda z:targetTileProps2
    cmp a:.loword(actors+Actor::lastGroundEffect),x
    beq @stepX
    sta a:.loword(actors+Actor::lastGroundEffect),x
    sta a:.loword(actors+Actor::groundEffect),x
    lda z:targetTileProps2+1
    sta a:.loword(actors+Actor::groundEventHigh),x
@stepX:
    lda z:moveSpeedX
    sta z:cameraStepX
    beq @stepY
    bmi @stepLeft
    rep #$20
    .a16
    and #$007F
    clc
    adc a:.loword(actors+Actor::xPos),x
    cmp z:layer1PixelWidth
    bcc @storeX
    sbc z:layer1PixelWidth
    bra @storeX
@stepLeft:
    rep #$20
    and #$007F
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::xPos),x
    bpl @storeX
    clc
    adc z:layer1PixelWidth
@storeX:
    sta a:.loword(actors+Actor::xPos),x
    cpx #3*.sizeof(Actor)
    bcs @noScrollX
    sec
    sbc z:moveCameraX
    bcs @testMarginX
    adc z:layer1PixelWidth
@testMarginX:
    bit z:moveDeflectedX                ; 16-bit bit of $1D-$1E: N = moveSpeedX sign
    bpl @movingRight
    cmp #$0038
    bcs @noScrollX
    bcc @stepY
@movingRight:
    cmp #$00C8
    bcs @stepY
@noScrollX:
    sep #$20
    .a8
    stz z:cameraStepX
@stepY:
    sep #$20
    lda z:moveSpeedY
    sta z:cameraStepY
    beq @done
    bmi @stepUp
    rep #$20
    .a16
    and #$007F
    clc
    adc a:.loword(actors+Actor::yPos),x
    cmp z:layer1PixelHeight
    bcc @storeY
    sbc z:layer1PixelHeight
    bra @storeY
@stepUp:
    rep #$20
    and #$007F
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::yPos),x
    bpl @storeY
    clc
    adc z:layer1PixelHeight
@storeY:
    sta a:.loword(actors+Actor::yPos),x
    cpx #3*.sizeof(Actor)
    bcs @done
    sec
    sbc z:moveCameraY
    bcs @testMarginY
    adc z:layer1PixelHeight
@testMarginY:
    bit z:moveSpeedX                    ; 16-bit bit of $1E-$1F: N = moveSpeedY sign
    bpl @movingDown
    cmp #$0048
    bcs @noScrollY
    bcc @done
@movingDown:
    cmp #$00B0
    bcs @done
@noScrollY:
    sep #$20
    .a8
    stz z:cameraStepY
@done:
    rts

; Tests whether the x step takes the moving character past the scroll margin: new screen x >= $C8
; moving right, < $38 moving left (screen x = moveX + step - moveCameraX, wrapped).
; Out: carry set = past it, leaveStepX = minus the signed step; clear = not, leaveStepX = the step.
; Ends A 16-bit, X 8-bit.
Move_TestLeaveScreenX:
    sep #$30
    .a8
    .i8
    lda z:moveSpeedX
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @stepLeft
    sta z:leaveStepX
    adc z:moveX
    cmp z:layer1PixelWidth
    bcc @toScreen
    sbc z:layer1PixelWidth
    bra @toScreen
@stepLeft:
    eor #$FFFF
    inc a
    sta z:leaveStepX
    clc
    adc z:moveX
    bpl @toScreen
    clc
    adc z:layer1PixelWidth
@toScreen:
    sec
    sbc z:moveCameraX
    bcs @testMargin
    adc z:layer1PixelWidth
@testMargin:
    bit z:moveDeflectedX                ; 16-bit bit of $1D-$1E: N = moveSpeedX sign
    bmi @movingLeft
    cmp #$00C8
    bcs @leaves
    clc
    rts
@movingLeft:
    cmp #$0038
    bcc @leaves
    clc
    rts
@leaves:
    rep #$20
    lda z:leaveStepX
    eor #$FFFF
    inc a
    sta z:leaveStepX
    sec
    rts

; Zeroes moveSpeedX when shifting party character X by leaveStepX would put it outside screen x
; $38-$C7 (relative to moveCameraX). Inactive slots are skipped. In: X = actor (16-bit index).
Move_CancelIfOtherLeavesX:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @done
    bmi @done
    rep #$20
    .a16
    lda z:leaveStepX
    clc
    bpl @stepRight
    adc a:.loword(actors+Actor::xPos),x
    bpl @toScreen
    clc
    adc z:layer1PixelWidth
    bra @toScreen
@stepRight:
    adc a:.loword(actors+Actor::xPos),x
    cmp z:layer1PixelWidth
    bcc @toScreen
    sbc z:layer1PixelWidth
@toScreen:
    sec
    sbc z:moveCameraX
    bcs @testWindow
    adc z:layer1PixelWidth
@testWindow:
    cmp #$0038
    bcc @cancel
    cmp #$00C8
    bcs @cancel
@done:
    rts
@cancel:
    sep #$20
    .a8
    stz z:moveSpeedX
    rts

; Y version of Move_TestLeaveScreenX: margins $B0 moving down, $48 moving up; result in leaveStepY.
Move_TestLeaveScreenY:
    sep #$30
    .a8
    .i8
    lda z:moveSpeedY
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @stepUp
    sta z:leaveStepY
    adc z:moveY
    cmp z:layer1PixelHeight
    bcc @toScreen
    sbc z:layer1PixelHeight
    bra @toScreen
@stepUp:
    eor #$FFFF
    inc a
    sta z:leaveStepY
    clc
    adc z:moveY
    bpl @toScreen
    clc
    adc z:layer1PixelHeight
@toScreen:
    sec
    sbc z:moveCameraY
    bcs @testMargin
    adc z:layer1PixelHeight
@testMargin:
    bit z:moveSpeedX                    ; 16-bit bit of $1E-$1F: N = moveSpeedY sign
    bmi @movingUp
    cmp #$00B0
    bcs @leaves
    clc
    rts
@movingUp:
    cmp #$0048
    bcc @leaves
    clc
    rts
@leaves:
    rep #$20
    lda z:leaveStepY
    eor #$FFFF
    inc a
    sta z:leaveStepY
    sec
    rts

; Y version of Move_CancelIfOtherLeavesX: zeroes moveSpeedY outside screen y $48-$AF.
Move_CancelIfOtherLeavesY:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @done
    bmi @done
    rep #$20
    .a16
    lda z:leaveStepY
    clc
    bpl @stepDown
    adc a:.loword(actors+Actor::yPos),x
    bpl @toScreen
    clc
    adc z:layer1PixelHeight
    bra @toScreen
@stepDown:
    adc a:.loword(actors+Actor::yPos),x
    cmp z:layer1PixelHeight
    bcc @toScreen
    sbc z:layer1PixelHeight
@toScreen:
    sec
    sbc z:moveCameraY
    bcs @testWindow
    adc z:layer1PixelHeight
@testWindow:
    cmp #$0048
    bcc @cancel
    cmp #$00B0
    bcs @cancel
@done:
    rts
@cancel:
    sep #$20
    .a8
    stz z:moveSpeedY
    rts
