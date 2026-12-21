; actor/movement.s
; C0:D1FE-C0:D5ED  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Actor_ApplyZSpeed, Actor_ApplyGroundEffects, Actor_MoveAll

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
; typeRecord+4 bit 7), stores the tile's props+1 bits 0-2 in +$8E (groundAttr; only when they are non-zero and props bit 2 is clear) and commits the step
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
; typeRecord+1 bit 7, no event runs and the height low byte is 0 (this path returns without Actor_SelectMoveAnimation); $20 deflects or stops the step by frame phase (sound $EF
; for a controlled character); $30 is a conveyor (step (n >> 2) + 1 in direction n & 3: 0 up, 1 down, 2 left, 3 right; low
; nibble n); $40 queues ambient sound $70 | n (passed as $F0 | n to Field_QueueActorSoundIfIdleFar; not when queuedSound already equals $70 | n). Most paths end in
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
; xSpeed/ySpeed unless +$1D bits 4-5 (padButtons, then cut to its bit 7). animId: 0 standing, 1 walking (speed < 3), 2 running, 3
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
    bcc @capYTo2
    lda #$04
    asl z:moveSpeedX
    ror a
    sta z:moveSpeedX
@capYTo2:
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
    bcc @capYTo1
    lda #$02
    asl z:moveSpeedX
    ror a
    sta z:moveSpeedX
@capYTo1:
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
