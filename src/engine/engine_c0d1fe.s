; engine/engine_c0d1fe.s
; C0:D1FE-C0:E1A8  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Field_MoveActors, Camera_ApplyStep, Layer_AutoScroll, Entity_LoadList
.export Object_InitPaletteAndMonsterFar, Entity_SpawnScrolledIn, Object_Remove
.export Object_InitMonsterFar, Object_SetPaletteOffsets3To5Far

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
    adc #$0200
    tax
    sep #$20
    .a8
    bit z:mapEntityMode
    bmi @shortList
    cpx #$1800
    bcc @nextObject
    rts
@shortList:
    cpx #$0C00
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
    lda a:.loword(actors+54),x
    beq @applyZ
    dec a:.loword(actors+55),x
    bmi @reloadSkip
    rts
@reloadSkip:
    sta a:.loword(actors+55),x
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
; from it). moveOverride bits 0/1 zero moveSpeedX/Y, bits 2/3 force them from +$3A/+$3B; only bit 7
; is kept. Unless the actor is busy (effectState, actionKind), the party is scripted or it is the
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
    lda a:.loword(actors+58),x
    sta z:moveSpeedX
    xba
@testForceY:
    bit #$08
    beq @keepOverrideFlag
    xba
    lda a:.loword(actors+59),x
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
    cpx #$0600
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
    lda a:.loword(actors+91),x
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
; status bit 15 caps moveSpeedX/Y to 3 and status bit 2 / bit 10 caps them to 2 (unless
; mapChangeState), with their own animIds (0/1, or 0/4).
Actor_SelectMoveAnimation:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:moveActor
    cpx #$0600
    bcs Actor_ClearForcedMove
    lda a:.loword(actors+Actor::actionKind),x
    ora a:.loword(actors+Actor::effectState),x
    bne Actor_ClearForcedMove
    lda a:.loword(actors+47),x
    bne @useFixedAnim
    lda a:.loword(actors+103),x
    bne Actor_ClearForcedMove
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #$4160
    bne Actor_ClearForcedMove
    bit #$8404
    sep #$20
    .a8
    beq @normalMove
    brl @statusMove
@normalMove:
    lda a:.loword(actors+29),x
    bit #$30
    beq @faceFromSpeed
    and #$80
    sta a:.loword(actors+29),x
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
    lda #$00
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
    lda #$00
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
Field_MoveActors:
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
    lda a:.loword(actors+54),x
    beq @applyZ
    dec a:.loword(actors+55),x
    bmi @reloadSkip
    rts
@reloadSkip:
    sta a:.loword(actors+55),x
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
; either value; Actor_CheckTargetTile cancels the step on carry set. Ends A 8-bit, X 16-bit.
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

; Collision test for the step of actor moveActor. Runs Map_TestActorStep (for a character not
; when eventFlags+1 bit 0, a door walk below mode 5, partyScriptControl / eventGatherPending bit 7,
; or an event while a character has displayFlags bit 7); for a character whose step was deflected
; (moveDeflectedX/Y) it re-runs Party_LimitToScreen on the single-axis step. Then reads the target
; cell from the layer map (7F:0000, or 7F:4000 for moveLayerFlags bit 7) and its 4 property bytes
; (7F:B800 / 7F:BC00), and updates moveLayerFlags (props bit 3: layer switch, bits 0-2: level).
; Out: carry set = blocked; clear = targetCellIndex, targetTileNumber, targetTileProps(2) set.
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
    bit #$20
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
    cpx #$0600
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
    sta a:.loword(actors+73),x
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
    cpx #$0600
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
    cpx #$0600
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

; Scrolls the camera after a character's step (not during a map change, nor while lastDoor is 0).
; Falls into Camera_ApplyStep, or takes Camera_ApplyStepLayer2First when moveLayerFlags bit 7.
Camera_ScrollWithParty:
    sep #$30
    .a8
    .i8
    lda z:mapChangeState
    beq @checkDoor
@return:
    rts
@checkDoor:
    lda a:lastDoor
    ora a:lastDoor+1
    beq @return
    lda z:moveLayerFlags
    bmi Camera_ApplyStepLayer2First     ; moveLayerFlags bit 7: scroll layer 2 before layer 1

; Applies cameraStepX / cameraStepY: layer 1 by the full step (Camera_ScrollLayer1X/Y), layer 2 by
; the step scaled through Camera_ScaleStepForLayer (skipped when it returns carry set; the scaled step is written back to cameraStepX/Y).
; Also reached by jmp from Camera_Move. In: A/X/Y 8-bit inside.
Camera_ApplyStep:
    lda z:cameraStepX
    beq @layer1Y
    jsr Camera_ScrollLayer1X
@layer1Y:
    sep #$30
    .a8
    .i8
    lda z:cameraStepY
    beq @layer2X
    jsr Camera_ScrollLayer1Y
@layer2X:
    sep #$30
    lda z:cameraStepX
    beq @layer2Y
    ldx #$20
    jsr Camera_ScaleStepForLayer
    bcs @layer2Y
    sta z:cameraStepX
    jsr Camera_ScrollLayer2X
    sep #$30
@layer2Y:
    lda z:cameraStepY
    beq @done
    ldx #$30
    jsr Camera_ScaleStepForLayer
    bcs @done
    sta z:cameraStepY
    jsr Camera_ScrollLayer2Y
@done:
    rts

; Same as Camera_ApplyStep with the layers swapped: layer 2 by the full step first, then layer 1
; scaled.
Camera_ApplyStepLayer2First:
    lda z:cameraStepX
    beq @layer2Y
    jsr Camera_ScrollLayer2X
@layer2Y:
    sep #$30
    .a8
    .i8
    lda z:cameraStepY
    beq @layer1X
    jsr Camera_ScrollLayer2Y
    sep #$30
@layer1X:
    lda z:cameraStepX
    beq @layer1Y
    ldx #$00
    jsr Camera_ScaleStepForLayer
    bcs @layer1Y
    sta z:cameraStepX
    jsr Camera_ScrollLayer1X
    sep #$30
@layer1Y:
    lda z:cameraStepY
    beq @done
    ldx #$10
    jsr Camera_ScaleStepForLayer
    bcs @done
    sta z:cameraStepY
    jsr Camera_ScrollLayer1Y
@done:
    rts

; Scales a sign-magnitude camera step by a layer's follow mode (layerScrollState+0,x): 0 locked,
; 1 half (a step of 1 alternates 0/1 by the counter at +1,x), 2 same, other values double.
; In: A (8-bit) = step, X = layerScrollState offset ($00/$10 layer 1 x/y, $20/$30 layer 2 x/y).
; Out: carry set = locked (no step); clear = A = scaled step.
Camera_ScaleStepForLayer:
    sta z:layerStepIn
    lda a:layerScrollState,x
    bne @notLocked
    sec
    rts
@notLocked:
    .a8
    cmp #$01
    bne @notHalf
    lda z:layerStepIn
    and #$7F
    lsr a
    bne @applySign
    inc a:layerScrollState+1,x
    lda a:layerScrollState+1,x
    and #$01
@applySign:
    asl a
    asl z:layerStepIn
    ror a
    clc
    rts
@notHalf:
    cmp #$02
    bne @double
    lda z:layerStepIn
    clc
    rts
@double:
    lda z:layerStepIn
    asl a
    asl a
    asl z:layerStepIn
    ror a
    clc
    rts

; Per-frame automatic layer scroll: for each of the 4 layerScrollState entries (layer 1 x/y,
; layer 2 x/y) mode byte +2: 0 none, 2 constant speed (Layer_AutoScrollConstant), any other
; value sine wave (Layer_AutoScrollWave).
Layer_AutoScroll:
    sep #$30
    .a8
    .i8
    ldx #$00
@nextLayer:
    lda a:layerScrollState+2,x
    beq @advance
    cmp #$01
    bne @notWave
    jsr Layer_AutoScrollWave
    bra @advance
@notWave:
    cmp #$02
    bne @otherMode
    jsr Layer_AutoScrollConstant
    bra @advance
@otherMode:
    jsr Layer_AutoScrollWave
@advance:
    sep #$30
    txa
    clc
    adc #$10
    tax
    cmp #$40
    bcc @nextLayer
    rts

; Sine-wave auto scroll of entry X: phase (+10) += speed (+14) mod $400; the quarter-wave sample
; (SineQuarterTable, mirrored by phase bit 8, negative for bit 9) times amplitude +12 through the
; M7A/M7B multiplier; the fraction accumulates in +6, the whole part (at most 8) becomes the step,
; applied by Layer_AddAutoScroll (bra). No step: plain rts. In: X = layerScrollState offset.
Layer_AutoScrollWave:
    rep #$30
    .a16
    .i16
    lda a:layerScrollState+14,x
    clc
    adc a:layerScrollState+10,x
    and #$03FF
    sta a:layerScrollState+10,x
    sta z:wavePhase
    sep #$20
    .a8
    lsr z:wavePhase+1
    bcc @quarterIndex
    eor #$FF
    inc a
@quarterIndex:
    rep #$20
    .a16
    and #$00FF
    asl a
    tay
    lda a:.loword(SineQuarterTable),y
    sep #$30
    .a8
    .i8
    sta a:M7A
    xba
    sta a:M7A
    lda a:layerScrollState+12,x
    sta a:M7B
    lda a:MPYL
    clc
    adc a:layerScrollState+6,x
    sta a:layerScrollState+6,x
    lda a:MPYM
    ldy a:MPYH
    adc #$00
    beq @noStep
    cmp #$09
    bcc @applySign
    lda #$08
@applySign:
    lsr z:wavePhase+1
    bcc Layer_AddAutoScroll
    ora #$80
    bra Layer_AddAutoScroll
@noStep:
    rts

; Constant-speed auto scroll of entry X: adds speed word +6 to the fraction byte +4; the carry
; into the high byte is the step, negative when +5 bit 7. Falls into Layer_AddAutoScroll.
; In: X = layerScrollState offset, A/X 8-bit.
Layer_AutoScrollConstant:
    lda a:layerScrollState+4,x
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:layerScrollState+6,x
    sep #$20
    .a8
    sta a:layerScrollState+4,x
    lda a:layerScrollState+5,x
    bpl @positive
    xba
    ora #$80
    bra Layer_AddAutoScroll
@positive:
    xba

; Applies auto-scroll step A to the layer of entry X: stores it in cameraStepX (X = $00, $20) or
; cameraStepY ($10, $30) and tail-jumps to Camera_ScrollLayer1X/1Y/2X/2Y.
Layer_AddAutoScroll:
    .i8
    cpx #$00
    bne @notLayer1X
    sta z:cameraStepX
    jmp Camera_ScrollLayer1X
@notLayer1X:
    cpx #$10
    bne @notLayer1Y
    sta z:cameraStepY
    jmp Camera_ScrollLayer1Y
@notLayer1Y:
    cpx #$20
    bne @layer2Y
    sta z:cameraStepX
    jmp Camera_ScrollLayer2X
@layer2Y:
    sta z:cameraStepY
    jmp Camera_ScrollLayer2Y

; Scrolls layer 1 horizontally by cameraStepX (sign-magnitude; right at most 15, left at most
; 127): cameraX1 wrapped at layer1PixelWidth, bg1ScrollX mod 512. Draws nothing itself.
Camera_ScrollLayer1X:
    sep #$30
    .a8
    .i8
    lda z:cameraStepX
    bmi @scrollLeft
    rep #$20
    .a16
    and #$000F
    pha
    clc
    adc z:cameraX1
    cmp z:layer1PixelWidth
    bcc @storeCamera
    sbc z:layer1PixelWidth
@storeCamera:
    sta z:cameraX1
    pla
    clc
    adc z:bg1ScrollX
    and #$01FF
    sta z:bg1ScrollX
    rts
@scrollLeft:
    rep #$20
    and #$007F
    sta z:scrollBackDistance
    lda z:bg1ScrollX
    sec
    sbc z:scrollBackDistance
    and #$01FF
    sta z:bg1ScrollX
    lda z:cameraX1
    sec
    sbc z:scrollBackDistance
    bcs @storeCameraLeft
    adc z:layer1PixelWidth
@storeCameraLeft:
    sta z:cameraX1
    rts

; Scrolls layer 1 vertically by cameraStepY (sign-magnitude, at most 15 either way): cameraY1
; wrapped at layer1PixelHeight, bg1ScrollY mod 512. Draws nothing itself.
Camera_ScrollLayer1Y:
    sep #$30
    .a8
    .i8
    lda z:cameraStepY
    bmi @scrollUp
    rep #$20
    .a16
    and #$000F
    pha
    clc
    adc z:cameraY1
    cmp z:layer1PixelHeight
    bcc @storeCamera
    sbc z:layer1PixelHeight
@storeCamera:
    sta z:cameraY1
    pla
    clc
    adc z:bg1ScrollY
    and #$01FF
    sta z:bg1ScrollY
    rts
@scrollUp:
    rep #$20
    and #$000F
    sta z:scrollBackDistance
    lda z:bg1ScrollY
    sec
    sbc z:scrollBackDistance
    and #$01FF
    sta z:bg1ScrollY
    lda z:cameraY1
    sec
    sbc z:scrollBackDistance
    bcs @storeCameraUp
    adc z:layer1PixelHeight
@storeCameraUp:
    sta z:cameraY1
    rts

; Scrolls layer 2 horizontally by cameraStepX (sign-magnitude, at most 15): cameraX2 wrapped at
; layer2PixelWidth, bg2ScrollX mod 512. Does nothing while layer2Present is 0.
Camera_ScrollLayer2X:
    sep #$30
    .a8
    .i8
    lda z:layer2Present
    bne @present
    rts
@present:
    lda z:cameraStepX
    bmi @scrollLeft
    rep #$20
    .a16
    and #$000F
    pha
    clc
    adc z:cameraX2
    cmp z:layer2PixelWidth
    bcc @storeCamera
    sbc z:layer2PixelWidth
@storeCamera:
    sta z:cameraX2
    pla
    clc
    adc z:bg2ScrollX
    and #$01FF
    sta z:bg2ScrollX
    rts
@scrollLeft:
    rep #$20
    and #$000F
    sta z:scrollBackDistance
    lda z:bg2ScrollX
    sec
    sbc z:scrollBackDistance
    and #$01FF
    sta z:bg2ScrollX
    lda z:cameraX2
    sec
    sbc z:scrollBackDistance
    bcs @storeCameraLeft
    adc z:layer2PixelWidth
@storeCameraLeft:
    sta z:cameraX2
    rts

; Scrolls layer 2 vertically by cameraStepY (at most 15): cameraY2 wrapped at layer2PixelHeight,
; bg2ScrollY mod 512. Does nothing while layer2Present is 0.
Camera_ScrollLayer2Y:
    sep #$30
    .a8
    .i8
    lda z:layer2Present
    bne @present
    rts
@present:
    lda z:cameraStepY
    bmi @scrollUp
    rep #$20
    .a16
    and #$000F
    pha
    clc
    adc z:cameraY2
    cmp z:layer2PixelHeight
    bcc @storeCamera
    sbc z:layer2PixelHeight
@storeCamera:
    sta z:cameraY2
    pla
    clc
    adc z:bg2ScrollY
    and #$01FF
    sta z:bg2ScrollY
    rts
@scrollUp:
    rep #$20
    and #$000F
    sta z:scrollBackDistance
    lda z:bg2ScrollY
    sec
    sbc z:scrollBackDistance
    and #$01FF
    sta z:bg2ScrollY
    lda z:cameraY2
    sec
    sbc z:scrollBackDistance
    bcs @storeCameraUp
    adc z:layer2PixelHeight
@storeCameraUp:
    sta z:cameraY2
    rts

; Loads the map's entity list (Map_Load): entityCount = entityListCount (hangs for ever when it
; is 49 or more), record bank from entityListPointer+2, then Object_ClearAll, Entity_CopyList and
; Entity_SpawnInitial. Sets DB = $7E for the duration.
Entity_LoadList:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda a:.loword(entityListCount)
    sta z:entityCount
@hangIfTooMany:
    cmp #$31
    bcs @hangIfTooMany
    lda a:.loword(entityListPointer+2)
    sta z:entityRecordPtr+2
    jsr Object_ClearAll
    jsr Entity_CopyList
    jsr Entity_SpawnInitial
    plb
    rts

; Copies entityCount 8-byte entity records (entityRecordPtr, set by Object_ClearAll) into the
; 16-byte entityTable entries (Entity_CopyRecord). When mapChangeFlags bit 7 was set (it is
; cleared here) the positions saved at cameraSaveState+$70 (3 bytes per entity, all 48) replace
; entityTable +10/+11/+12.
Entity_CopyList:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$0000
    stz z:entityScanIndex
    lda z:entityCount
    sta z:entityRecordsLeft
    bne @copyLoop
    lda #$80
    trb z:mapChangeFlags
    rts
@copyLoop:
    jsr Entity_CopyRecord
    rep #$20
    .a16
    lda z:entityRecordPtr
    clc
    adc #$0008
    sta z:entityRecordPtr
    txa
    clc
    adc #$0010
    tax
    sep #$20
    .a8
    dec z:entityRecordsLeft
    bne @copyLoop
    lda #$80
    trb z:mapChangeFlags
    bne @restorePositions
    rts
@restorePositions:
    rep #$20
    .a16
    ldx #$0000
    txy
@restoreLoop:
    lda a:.loword(cameraSaveState+112),y
    sta a:.loword(entityTable+10),x
    sep #$20
    .a8
    lda a:.loword(cameraSaveState+114),y
    sta a:.loword(entityTable+12),x
    rep #$20
    .a16
    txa
    clc
    adc #$0010
    tax
    iny
    iny
    iny
    cpy #$0090
    bcc @restoreLoop
    rts

; Copies one 8-byte record from [entityRecordPtr] into entityTable+8..+15 at X, sets +7 = bit 7
; of the record's y byte | (bit 7 of its x byte) >> 1, and +0 = 1 (present, not spawned).
; In: X = entityTable offset. A 16-bit inside.
Entity_CopyRecord:
    .i16
    ldy #$0000
    rep #$20
    .a16
    lda [entityRecordPtr],y
    sta a:.loword(entityTable+8),x
    iny
    iny
    lda [entityRecordPtr],y
    sta a:.loword(entityTable+10),x
    pha
    iny
    iny
    lda [entityRecordPtr],y
    sta a:.loword(entityTable+12),x
    iny
    iny
    lda [entityRecordPtr],y
    sta a:.loword(entityTable+14),x
    pla
    sep #$20
    .a8
    lsr a
    sta z:entityXFlagBit
    xba
    and #$80
    ora z:entityXFlagBit
    and #$C0
    sta a:.loword(entityTable+7),x
    lda #$01
    sta a:.loword(entityTable),x
    rts

; Initial spawn at map load: for each object slot (3-11, or 3-5 in mapEntityMode bit 7) sets the
; spawn window (Entity_SetSpawnWindow) and scans the whole list from entry 0 for an entity to put
; in it (Entity_FindSpawnable). Stops early once objectSetupMode bit 7 (a set-up object ran).
Entity_SpawnInitial:
    sep #$20
    .a8
    .i16
    ldx #$0600
    sep #$20
    lda z:mapEntityMode
    asl a
    lda #$09
    bcc @setSlotCount
    lda #$03
@setSlotCount:
    ldy #$0000
@nextSlot:
    pha
    lda z:entityCount
    sta z:entityScanLeft
    phy
    jsr Entity_SetSpawnWindow
    jsr Entity_FindSpawnable
    rep #$20
    .a16
    ply
    txa
    clc
    adc #$0200
    tax
    sep #$20
    .a8
    pla
    bit z:objectSetupMode
    bmi @done
    dec a
    bne @nextSlot
@done:
    rts

; Scans entityTable from entry Y for an entity that may spawn into actor slot X: stops at an empty
; entry (+0 = 0), skips spawned ones (+0 bit 7), tries the rest (Entity_TrySpawn), at most
; entityScanLeft entries and not past entry 48. In: X = actor slot, Y = entityTable offset.
; Out: carry set = spawned (Y = its entry), clear = none; running off entry 48 also returns set.
Entity_FindSpawnable:
    sep #$20
    .a8
    lda a:.loword(entityTable),y
    beq @noneLeft
    bmi @nextEntity
    jsr Entity_TrySpawn
    bcc @nextEntity
    rts
@noneLeft:
    clc
    rts
@nextEntity:
    sep #$20
    dec z:entityScanLeft
    beq @noneLeft
    rep #$20
    .a16
    tya
    clc
    adc #$0010
    tay
    cmp #$0300
    bcc Entity_FindSpawnable
    rts

; Tries to spawn entity Y into actor slot X. The entity's flag condition must hold
; (Object_CheckFlagCondition) and, unless entityTable+7 bit 6, it must be inside the spawn window
; (Entity_IsInWindow). Types $57-$7F are set-up objects: objectSetupMode = $80, setupSpawnX/Y =
; tile x/y * 16, Setup_RunMapObjectsFar runs the type's script. Other types fill actor X:
; slotState 1, a previous offscreen occupant's position saved (Entity_SavePosition), fields
; +$02-$61 cleared, +$3C-$3F = entityTable+12-15, typeId, frameBank ($D2 when type bit 7, else
; $D3), type record, position tile * 16 + 8, facing and layer from +$3C, entity links (entityOffset,
; entityTable+2, +0 = $81). Normally it then sets palette bits from +$3C, Object_SetSpritePriority and
; Ai_StartFar; in mapEntityMode bit 7 it calls Object_SetSpritePriority and falls through into
; Object_InitPaletteAndMonster (palette, monster stats, AI). Out: carry set = spawned, clear = not.
Entity_TrySpawn:
    sep #$20
    .a8
    lda a:.loword(entityTable+7),y
    and #$40
    beq @windowed
    jsl Object_CheckFlagCondition
    bcs @spawn
    bcc @noSpawn
@windowed:
    jsl Object_CheckFlagCondition
    bcc @noSpawn
    jsr Entity_IsInWindow
    bcs @spawn
@noSpawn:
    rts
@spawn:
    sep #$20
    lda a:.loword(entityTable+13),y
    cmp #$57
    bcc @normalObject
    cmp #$80
    bcs @normalObject
    lda #$80
    sta z:objectSetupMode
    rep #$20
    .a16
    lda a:.loword(entityTable+10),y
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sta a:setupSpawnX
    lda a:.loword(entityTable+11),y
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sta a:setupSpawnY
    lda a:.loword(entityTable+13),y
    and #$00FF
    jsl Setup_RunMapObjectsFar
    sep #$20
    .a8
    sec
    rts
@normalObject:
    lda #$01
    sta a:.loword(actors+Actor::slotState),x
    stz a:.loword(actors+1),x
    lda a:.loword(actors+Actor::offscreen),x
    beq @clearRecord
    jsr Entity_SavePosition
@clearRecord:
    rep #$20
    .a16
    phx
    phy
    .i16
    ldy #$0030
@clearLoop:
    stz a:.loword(actors+Actor::xPos),x
    inx
    inx
    dey
    bne @clearLoop
    ply
    plx
    lda a:.loword(entityTable+14),y
    sta a:.loword(actors+62),x
    lda a:.loword(entityTable+12),y
    sta a:.loword(actors+60),x
    sep #$20
    .a8
    stz a:.loword(actors+Actor::height),x
    stz a:.loword(actors+Actor::effectState),x
    stz a:.loword(actors+Actor::weaponTrailActive),x
    stz a:.loword(actors+Actor::baseColorSet),x
    stz a:.loword(actors+Actor::colorCycle),x
    stz a:.loword(actors+Actor::colorCycle2),x
    stz a:.loword(actors+Actor::pendingSpellHit),x
    xba
    sta a:.loword(actors+Actor::typeId),x
    asl a
    lda #$D2
    bcs @setFrameBank
    inc a
@setFrameBank:
    sta a:.loword(actors+Actor::frameBank),x
    lda #$00
    sta a:.loword(actors+Actor::framePieceCount),x
    jsl Object_LoadTypeRecordFar
    rep #$20
    .a16
    lda f:Anim_FrameListPointers+32
    sta a:.loword(actors+Actor::animListPtr),x
    lda a:.loword(entityTable+10),y
    and #$007F
    asl a
    sec
    rol a
    asl a
    asl a
    sta a:.loword(actors+Actor::xPos),x
    lda a:.loword(entityTable+11),y
    and #$007F
    asl a
    sec
    rol a
    asl a
    asl a
    sta a:.loword(actors+Actor::yPos),x
    tya
    sta a:.loword(actors+Actor::entityOffset),x
    txa
    sta a:.loword(entityTable+2),y
    sep #$20
    .a8
    lda a:.loword(entityTable+7),y
    sta a:.loword(actors+Actor::entityFlags),x
    lda #$81
    sta a:.loword(entityTable),y
    lda a:.loword(actors+60),x
    pha
    asl a
    asl a
    asl a
    asl a
    and #$80
    sta a:.loword(actors+Actor::layerFlags),x
    pla
    pha
    asl a
    rol a
    rol a
    and #$03
    cmp #$03
    bne @testFaceLeft
    lda #$02
    bra @storeFacing
@testFaceLeft:
    cmp #$02
    bne @storeFacing
    lda #$82
@storeFacing:
    sta a:.loword(actors+Actor::facing),x
    lda a:.loword(actors+Actor::typeRecord+1),x
    and #$20
    beq @initAnim
    lda #$00
    sta a:.loword(actors+Actor::facing),x
@initAnim:
    lda #$00
    sta a:.loword(actors+Actor::animId),x
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
    pla
    bit z:mapEntityMode
    bpl @setPalette
    brl @initPaletteAndMonster
@setPalette:
    and #$30
    lsr a
    lsr a
    lsr a
    sta z:oamAttrBits
    lda a:.loword(actors+Actor::oamAttr),x
    and #$F9
    ora z:oamAttrBits
    sta a:.loword(actors+Actor::oamAttr),x
    and #$0E
    asl a
    asl a
    asl a
    asl a
    rep #$20
    .a16
    and #$00FF
    inc a
    inc a
    sta a:.loword(actors+Actor::paletteOffset),x
    jsr Object_SetSpritePriority
    rep #$10
    phx
    sep #$20
    .a8
    lda a:.loword(actors+61),x
    jsl Ai_StartFar
    plx
    sec
    rts
@initPaletteAndMonster:
    jsr Object_SetSpritePriority

; Actor_LoadPaletteFar, then Object_InitMonster (stats, weapon graphics, AI) for actor X.
; Out: carry set; X = effectActor (see Object_InitMonster).
Object_InitPaletteAndMonster:
    jsl Actor_LoadPaletteFar
    jsr Object_InitMonster
    sec
    rts

; Far entry of Object_InitPaletteAndMonster. RTL.
Object_InitPaletteAndMonsterFar:
    jsr Object_InitPaletteAndMonster
    rtl

; Sets the OAM priority bits (oamAttr bits 4-5) of actor X from +$3C bits 0-2: values 4-7 give
; priority (value & 3); values 0-3 give priority 2, then Actor_ReadGroundTileFar.
Object_SetSpritePriority:
    sep #$20
    .a8
    lda a:.loword(actors+60),x
    and #$07
    cmp #$04
    bcs @priorityFromFlags
    lda #$20
    lda a:.loword(actors+Actor::oamAttr),x
    and #$CF
    ora #$20
    sta a:.loword(actors+Actor::oamAttr),x
    jsl Actor_ReadGroundTileFar
    rts
@priorityFromFlags:
    and #$03
    lsr a
    ror a
    ror a
    lsr a
    lsr a
    sta z:oamAttrBits
    lda a:.loword(actors+Actor::oamAttr),x
    and #$CF
    ora z:oamAttrBits
    sta a:.loword(actors+Actor::oamAttr),x
    rts

; Tests whether entity Y's tile position lies in the spawn window: spawnLeft1/spawnTop1, or
; spawnLeft2/spawnTop2 when entityTable+12 bit 3, with size spawnWidth x spawnHeight. Both wrap
; with layer1Width/Height. Out: carry set = inside.
Entity_IsInWindow:
    sep #$20
    .a8
    lda a:.loword(entityTable+12),y
    and #$08
    bne @layer2Window
    lda a:.loword(entityTable+10),y
    and #$7F
    sec
    sbc z:spawnLeft1
    bcs @testWidth
    adc z:layer1Width
@testWidth:
    cmp z:spawnWidth
    bcs @outside
    lda a:.loword(entityTable+11),y
    and #$7F
    sec
    sbc z:spawnTop1
    bcs @testHeight
    adc z:layer1Height
@testHeight:
    cmp z:spawnHeight
    bcs @outside
    sec
    rts
@outside:
    clc
    rts
@layer2Window:
    lda a:.loword(entityTable+10),y
    and #$7F
    sec
    sbc z:spawnLeft2
    bcs @testWidth2
    adc z:layer1Width
@testWidth2:
    cmp z:spawnWidth
    bcs @outside
    lda a:.loword(entityTable+11),y
    and #$7F
    sec
    sbc z:spawnTop2
    bcs @testHeight2
    adc z:layer1Height
@testHeight2:
    cmp z:spawnHeight
    bcs @outside
    sec
    rts

; Scroll spawning (Actor_UpdateAnimation): unless a map change, bg3SceneState, mapChangeFlags bit 2
; or no entities, sets the strip window (Entity_SetScrollWindow), advances entityScanIndex by
; n = entityCount / 8 + 1 (mod entityCount) and tail-jumps to Entity_FindSpawnable for n entries
; from there. In: X = the actor slot to fill. Out: Entity_FindSpawnable's carry.
Entity_SpawnScrolledIn:
    sep #$20
    .a8
    lda z:mapChangeState
    ora z:bg3SceneState
    bne @return
    lda z:mapChangeFlags
    and #$04
    bne @return
    lda z:entityCount
    bne @scan
@return:
    rts
@scan:
    jsr Entity_SetScrollWindow
    sep #$20
    lda z:entityCount
    lsr a
    lsr a
    lsr a
    inc a
    sta z:entityScanLeft
    clc
    adc z:entityScanIndex
    cmp z:entityCount
    bcc @storeIndex
    sbc z:entityCount
@storeIndex:
    sta z:entityScanIndex
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    tay
    jmp Entity_FindSpawnable

; Removes object X (Event_RefreshObject): when its slot is active, frees it and saves its position
; (Entity_SavePosition); clears offscreen; then rescans the whole entity list with a whole-map
; window so a waiting entity can take slot X. RTL.
Object_Remove:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @freed
    stz a:.loword(actors+Actor::slotState),x
    jsr Entity_SavePosition
@freed:
    sep #$20
    stz a:.loword(actors+Actor::offscreen),x
    lda z:entityCount
    sta z:entityScanLeft
    .i16
    ldy #$0000
    rep #$20
    .a16
    stz z:spawnLeft1
    stz z:spawnLeft2
    lda #$FFFF
    sta z:spawnWidth
    jsr Entity_FindSpawnable
    rtl

; Far entry of Object_InitMonster. RTL.
Object_InitMonsterFar:
    jsr Object_InitMonster
    rtl

; Monster set-up of object X: Stub_Stats_InitActor with A = type (+$3D), Actor_LoadWeaponGraphics,
; then Ai_StartFar with A = +$3D of the actor in effectActor. Out: X = effectActor.
Object_InitMonster:
    sep #$20
    .a8
    phx
    lda a:.loword(actors+61),x
    jsl Stub_Stats_InitActor
    rep #$10
    .i16
    plx
    jsr Actor_LoadWeaponGraphics
    rep #$10
    ldx z:effectActor
    sep #$20
    lda a:.loword(actors+61),x
    phx
    jsl Ai_StartFar
    plx
    rts

; Sets the spawn strip for scroll spawning on the side the leader (leaderActor) is moving to
; (8 directions, from its xSpeed/ySpeed); a standing leader cycles left/right/up/down every 4
; frames. Each case branches to Entity_PositionSpawnWindow with A = height << 8 | y offset and
; spawnOffsetX = width << 8 | x offset (tiles).
Entity_SetScrollWindow:
    rep #$30
    .a16
    .i16
    ldy z:leaderActor
    lda a:.loword(actors+Actor::xSpeed),y
    sep #$20
    .a8
    xba
    bne @movingVertically
    xba
    beq @standing
    bpl @right
    bmi @left
@movingVertically:
    bpl @movingDown
    xba
    beq @up
    bmi @upLeft
    bpl @upRight
@movingDown:
    xba
    beq @down
    bmi @downLeft
    bpl @downRight
@standing:
    lda z:frameCounter
    lsr a
    lsr a
    and #$03
    beq @left
    dec a
    beq @right
    dec a
    beq @up
    bra @down
@downRight:
    rep #$20
    .a16
    lda #$0612
    sta z:spawnOffsetX
    lda #$1008
    bra Entity_PositionSpawnWindow
@downLeft:
    rep #$20
    lda #$06F8
    sta z:spawnOffsetX
    lda #$1008
    bra Entity_PositionSpawnWindow
@upRight:
    rep #$20
    lda #$0612
    sta z:spawnOffsetX
    lda #$10F8
    bra Entity_PositionSpawnWindow
@upLeft:
    rep #$20
    lda #$06F8
    sta z:spawnOffsetX
    lda #$10F8
    bra Entity_PositionSpawnWindow
@up:
    rep #$20
    lda #$14FE
    sta z:spawnOffsetX
    lda #$06F8
    bra Entity_PositionSpawnWindow
@down:
    rep #$20
    lda #$14FE
    sta z:spawnOffsetX
    lda #$0612
    bra Entity_PositionSpawnWindow
@right:
    rep #$20
    lda #$0612
    sta z:spawnOffsetX
    lda #$12FE
    bra Entity_PositionSpawnWindow
@left:
    rep #$20
    lda #$06F8
    sta z:spawnOffsetX
    lda #$12FE
    bra Entity_PositionSpawnWindow

; Sets the spawn window for the initial spawn: the whole map (spawnLeft/Top = 0, size $FF) when
; there are fewer than 10 entities (4 in mapEntityMode bit 7), else 32 x 32 tiles starting 8 tiles
; left of and above the camera (falls into Entity_PositionSpawnWindow).
Entity_SetSpawnWindow:
    sep #$20
    .a8
    lda z:entityCount
    bit z:mapEntityMode
    bpl @normalMode
    cmp #$04
    bcs @aroundScreen
@wholeMap:
    rep #$20
    .a16
    stz z:spawnLeft1
    stz z:spawnLeft2
    lda #$FFFF
    sta z:spawnWidth
    rts
@normalMode:
    .a8
    cmp #$0A
    bcc @wholeMap
@aroundScreen:
    rep #$20
    .a16
    lda #$20F8
    sta z:spawnOffsetX
    lda #$20F8

; Stores the window size (spawnWidth, spawnHeight) and places the window: spawnLeft1/spawnTop1 =
; layer 1 camera tile + offset, spawnLeft2/spawnTop2 likewise for layer 2, each wrapped at the
; layer's size. In: A = height << 8 | y offset, spawnOffsetX = width << 8 | x offset.
Entity_PositionSpawnWindow:
    sep #$20
    .a8
    xba
    sta z:spawnHeight
    lda z:spawnWidthArg
    sta z:spawnWidth
    xba
    sta z:spawnOffsetY
    rep #$20
    .a16
    lda z:cameraX1
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    clc
    bit z:spawnOffsetX
    bpl @addRight1
    adc z:spawnOffsetX
    bpl @storeLeft1
    adc z:layer1Width
    bra @storeLeft1
@addRight1:
    adc z:spawnOffsetX
    cmp z:layer1Width
    bcc @storeLeft1
    sbc z:layer1Width
@storeLeft1:
    sta z:spawnLeft1
    rep #$20
    .a16
    lda z:cameraY1
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    clc
    bit z:spawnOffsetY
    bpl @addDown1
    adc z:spawnOffsetY
    bpl @storeTop1
    adc z:layer1Height
    bra @storeTop1
@addDown1:
    adc z:spawnOffsetY
    cmp z:layer1Height
    bcc @storeTop1
    sbc z:layer1Height
@storeTop1:
    sta z:spawnTop1
    rep #$20
    .a16
    lda z:cameraX2
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    clc
    bit z:spawnOffsetX
    bpl @addRight2
    adc z:spawnOffsetX
    bpl @storeLeft2
    adc z:layer2Width
    bra @storeLeft2
@addRight2:
    adc z:spawnOffsetX
    cmp z:layer2Width
    bcc @storeLeft2
    sbc z:layer2Width
@storeLeft2:
    sta z:spawnLeft2
    rep #$20
    .a16
    lda z:cameraY2
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    clc
    bit z:spawnOffsetY
    bpl @addDown2
    adc z:spawnOffsetY
    bpl @storeTop2
    adc z:layer2Height
    bra @storeTop2
@addDown2:
    adc z:spawnOffsetY
    cmp z:layer2Height
    bcc @storeTop2
    sbc z:layer2Height
@storeTop2:
    sta z:spawnTop2
    rts

; Far entry of Object_SetPaletteOffsets3To5 (sets A 16-bit). RTL.
Object_SetPaletteOffsets3To5Far:
    rep #$20
    .a16
    jsr Object_SetPaletteOffsets3To5
    rtl
