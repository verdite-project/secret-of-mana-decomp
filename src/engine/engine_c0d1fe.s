; engine/engine_c0d1fe.s
; C0:D1FE-C0:E1A8  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Field_MoveActors, Camera_ApplyStep, Layer_AutoScroll, Entity_LoadList
.export Object_InitPaletteAndMonsterFar, Entity_SpawnScrolledIn, Object_Remove
.export Object_InitMonsterFar, Party_SetPaletteOffsetsFar

; Moves every map object: slots $0600-$17FF, or $0600-$0BFF when mapEntityMode bit 7.
; Does nothing while objectSetupMode bit 7 (the set-up interpreter moves them then).
Object_MoveAll:
    rep #$10
    .i16
    sep #$20
    .a8
    bit z:objectSetupMode
    bpl @loc_C0D207
    rts
@loc_C0D207:
    ldx #$0600
@loc_C0D20A:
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
    bmi @loc_C0D223
    cpx #$1800
    bcc @loc_C0D20A
    rts
@loc_C0D223:
    cpx #$0C00
    bcc @loc_C0D20A
    rts

; Moves one object by its speeds: Actor_ApplyZSpeed, Actor_ApplyGroundEffects, then the
; x/y step with tile collision (Actor_CheckTargetTile) and Actor_ApplyMove. In: X = actor.
Object_Move:
    sep #$20
    .a8
    stx z:moveActor
    lda a:.loword(actors+Actor::slotState),x
    bne @loc_C0D233
@loc_C0D232:
    rts
@loc_C0D233:
    bmi @loc_C0D232
    lda a:.loword(actors+54),x
    beq @loc_C0D243
    dec a:.loword(actors+55),x
    bmi @loc_C0D240
    rts
@loc_C0D240:
    sta a:.loword(actors+55),x
@loc_C0D243:
    lda a:.loword(actors+Actor::effectState),x
    bmi @loc_C0D250
    lda a:.loword(actors+Actor::zSpeed),x
    beq @loc_C0D250
    jsr Actor_ApplyZSpeed
@loc_C0D250:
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
    bpl @loc_C0D27E
    ldy z:cameraX2
    sty z:moveCameraX
    ldy z:cameraY2
    sty z:moveCameraY
@loc_C0D27E:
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
    bne @loc_C0D296
    rts
@loc_C0D296:
    ldx z:moveActor
    sep #$20
    bit z:mapEntityMode
    bpl @loc_C0D2A4
    lda a:.loword(actors+Actor::typeRecord+4),x
    asl a
    bcc @loc_C0D2BE
@loc_C0D2A4:
    jsr Actor_CheckTargetTile
    bcs @loc_C0D2C1
    sep #$20
    rep #$10
    .i16
    ldx z:moveActor
    lda z:ram_7E0000
    and #$04
    bne @loc_C0D2BE
    lda z:ram_7E0001
    and #$07
    beq @loc_C0D2BE
    sta a:.loword(actors+142),x
@loc_C0D2BE:
    jsr Actor_ApplyMove
@loc_C0D2C1:
    rts

; Adds A (zSpeed) to height, clamped to 0-$7F; zSpeed is zeroed at either limit.
Actor_ApplyZSpeed:
    bmi @loc_C0D2D1
    clc
    adc a:.loword(actors+Actor::height),x
    bpl @loc_C0D2DC
    stz a:.loword(actors+Actor::zSpeed),x
    .a8
    lda #$7F
    bra @loc_C0D2DC
@loc_C0D2D1:
    clc
    adc a:.loword(actors+Actor::height),x
    bpl @loc_C0D2DC
    stz a:.loword(actors+Actor::zSpeed),x
    lda #$00
@loc_C0D2DC:
    sta a:.loword(actors+Actor::height),x
    rts

; Applies the tile under the actor: forced-move bits in +$29 and the tile kind in +$48
; (high nibble): $D0 starts the tile's event (Event_TriggerFar) when allowed, $30 pushes
; like a conveyor, $40 plays an ambient sound (C1:D28F). In: X = actor.
Actor_ApplyGroundEffects:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:moveActor
    lda a:.loword(actors+Actor::moveOverride),x
    beq @loc_C0D316
    bit #$01
    beq @loc_C0D2F3
    and #$8A
    stz z:moveSpeedX
@loc_C0D2F3:
    bit #$02
    beq @loc_C0D2FB
    and #$85
    stz z:moveSpeedY
@loc_C0D2FB:
    bit #$04
    beq @loc_C0D306
    xba
    lda a:.loword(actors+58),x
    sta z:moveSpeedX
    xba
@loc_C0D306:
    bit #$08
    beq @loc_C0D311
    xba
    lda a:.loword(actors+59),x
    sta z:moveSpeedY
    xba
@loc_C0D311:
    and #$80
    sta a:.loword(actors+Actor::moveOverride),x
@loc_C0D316:
    sep #$20
    lda a:.loword(actors+Actor::effectState),x
    bne @loc_C0D38E
    lda a:.loword(actors+Actor::actionKind),x
    bne @loc_C0D38E
    lda z:partyScriptControl
    bmi @loc_C0D38E
    lda z:eventState
    beq @loc_C0D339
    cpx #$0600
    bcc @loc_C0D335
    cpx z:eventOtherActor
    beq @loc_C0D38E
    bne @loc_C0D359
@loc_C0D335:
    cpx z:eventTriggerActor
    beq @loc_C0D38E
@loc_C0D339:
    lda a:.loword(actors+Actor::chargeGauge+1),x
    bne @loc_C0D345
    lda a:.loword(actors+Actor::chargeGauge),x
    cmp #$02
    bcc @loc_C0D359
@loc_C0D345:
    lda z:moveSpeedX
    beq @loc_C0D34F
    asl a
    lda #$02
    ror a
    sta z:moveSpeedX
@loc_C0D34F:
    lda z:moveSpeedY
    beq @loc_C0D359
    asl a
    lda #$02
    ror a
    sta z:moveSpeedY
@loc_C0D359:
    lda a:.loword(actors+72),x
    sta z:ram_7E0000
    and #$F0
    beq @loc_C0D38E
    cmp #$D0
    bne @loc_C0D372
    bit a:.loword(actors+Actor::typeRecord+1),x
    bpl @loc_C0D38E
    lda z:eventState
    bne @loc_C0D38E
    brl @loc_C0D449
@loc_C0D372:
    cmp #$20
    beq @loc_C0D391
    cmp #$30
    beq @loc_C0D3DD
    cmp #$40
    bne @loc_C0D38E
    lda z:ram_7E0000
    and #$0F
    ora #$70
    cmp z:queuedSound
    beq @loc_C0D38E
    ora #$80
    jsl Field_QueueActorSoundIfIdleFar
@loc_C0D38E:
    brl Actor_SelectMoveAnimation
@loc_C0D391:
    lda z:frameCounter
    and #$04
    beq @loc_C0D3B1
    lda #$02
    and z:ram_7E0000
    beq @loc_C0D3AE
    lda z:frameCounter
    lsr a
    bcs @loc_C0D3AE
    lsr z:ram_7E0000
    lda z:moveSpeedX
    beq @loc_C0D3AE
    bcs @loc_C0D3AC
    eor #$80
@loc_C0D3AC:
    sta z:moveSpeedY
@loc_C0D3AE:
    brl Actor_SelectMoveAnimation
@loc_C0D3B1:
    lda z:ram_7E0000
    and #$02
    beq @loc_C0D3D6
    lda z:moveSpeedX
    beq @loc_C0D3D3
@loc_C0D3BB:
    stz z:moveSpeedX
    stz z:moveSpeedY
    bit z:queuedSound
    bmi @loc_C0D3D3
    lda a:.loword(actors+Actor::controllerMask),x
    beq @loc_C0D3D3
    lda z:frameCounter
    and #$07
    bne @loc_C0D3D3
    lda #$EF
    jsr Field_QueueActorSound
@loc_C0D3D3:
    brl Actor_SelectMoveAnimation
@loc_C0D3D6:
    lda z:moveSpeedY
    bne @loc_C0D3BB
    brl Actor_SelectMoveAnimation
@loc_C0D3DD:
    lda z:ram_7E0000
    pha
    jsr Actor_SelectMoveAnimation
    sep #$20
    pla
    and #$0F
    pha
    lsr a
    lsr a
    inc a
    sta z:ram_7E0000
    pla
    and #$03
    beq @loc_C0D435
    dec a
    beq @loc_C0D421
    dec a
    beq @loc_C0D40D
    lda z:moveSpeedX
    bpl @loc_C0D400
    eor #$7F
    inc a
@loc_C0D400:
    clc
    adc z:ram_7E0000
    bpl @loc_C0D40A
    eor #$7F
    inc a
    ora #$80
@loc_C0D40A:
    sta z:moveSpeedX
    rts
@loc_C0D40D:
    lda z:moveSpeedX
    bpl @loc_C0D414
    eor #$7F
    inc a
@loc_C0D414:
    sec
    sbc z:ram_7E0000
    bpl @loc_C0D41E
    eor #$7F
    inc a
    ora #$80
@loc_C0D41E:
    sta z:moveSpeedX
    rts
@loc_C0D421:
    lda z:moveSpeedY
    bpl @loc_C0D428
    eor #$7F
    inc a
@loc_C0D428:
    clc
    adc z:ram_7E0000
    bpl @loc_C0D432
    eor #$7F
    inc a
    ora #$80
@loc_C0D432:
    sta z:moveSpeedY
    rts
@loc_C0D435:
    lda z:moveSpeedY
    bpl @loc_C0D43C
    eor #$7F
    inc a
@loc_C0D43C:
    sec
    sbc z:ram_7E0000
    bpl @loc_C0D446
    eor #$7F
    inc a
    ora #$80
@loc_C0D446:
    sta z:moveSpeedY
    rts
@loc_C0D449:
    lda a:.loword(actors+Actor::actionKind),x
    ora a:.loword(actors+Actor::height),x
    bne @loc_C0D479
    rep #$20
    .a16
    lda a:.loword(actors+91),x
    sta z:eventTriggerActor
    stx z:eventOtherActor
    stz z:moveSpeedX
    stz a:.loword(actors+Actor::xSpeed),x
    lda a:.loword(actors+72),x
    stz a:.loword(actors+72),x
    pha
    and #$000F
    sta z:ram_7E0000
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    and #$0FF0
    ora z:ram_7E0000
    jsl Event_TriggerFar
@loc_C0D479:
    rts

; Clears the forced-move byte +$29 (shared exit of Actor_SelectMoveAnimation).
Actor_ClearForcedMove:
    sep #$20
    .a8
    lda #$00
    sta a:.loword(actors+Actor::moveOverride),x
    rts

; Picks facing and animId from the speeds: 0 standing, 1 walking, 2 running, others for
; special movement. In: X = actor.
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
    bne @loc_C0D4F8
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
    beq @loc_C0D4B3
    brl @loc_C0D531
@loc_C0D4B3:
    lda a:.loword(actors+29),x
    bit #$30
    beq @loc_C0D4C1
    and #$80
    sta a:.loword(actors+29),x
    bra @loc_C0D4E0
@loc_C0D4C1:
    lda a:.loword(actors+Actor::xSpeed),x
    beq @loc_C0D4D0
    bmi @loc_C0D4CC
    lda #$02
    bra @loc_C0D4DD
@loc_C0D4CC:
    lda #$82
    bra @loc_C0D4DD
@loc_C0D4D0:
    lda a:.loword(actors+Actor::ySpeed),x
    beq @loc_C0D4E0
    bmi @loc_C0D4DB
    lda #$01
    bra @loc_C0D4DD
@loc_C0D4DB:
    lda #$00
@loc_C0D4DD:
    sta a:.loword(actors+Actor::facing),x
@loc_C0D4E0:
    lda z:moveSpeedX
    bne @loc_C0D4FE
    lda z:moveSpeedY
    bne @loc_C0D4FE
    lda a:.loword(actors+Actor::moveOverride),x
    bmi @loc_C0D52A
    bit z:mapEntityMode
    bpl @loc_C0D4FA
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    bne @loc_C0D4FA
    lda #$03
@loc_C0D4F8:
    bra @loc_C0D526
@loc_C0D4FA:
    lda #$00
    bra @loc_C0D526
@loc_C0D4FE:
    xba
    lda a:.loword(actors+Actor::moveOverride),x
    bpl @loc_C0D50B
    stz a:.loword(actors+Actor::moveOverride),x
    lda #$08
    bne @loc_C0D526
@loc_C0D50B:
    bit z:mapEntityMode
    bpl @loc_C0D51B
    lda a:.loword(actors+Actor::chargeGauge),x
    ora a:.loword(actors+Actor::chargeGauge+1),x
    beq @loc_C0D51B
    lda #$04
    bra @loc_C0D526
@loc_C0D51B:
    xba
    and #$7F
    cmp #$03
    lda #$01
    bcc @loc_C0D526
    lda #$02
@loc_C0D526:
    sta a:.loword(actors+Actor::animId),x
    rts
@loc_C0D52A:
    stz a:.loword(actors+Actor::moveOverride),x
    lda #$08
    bne @loc_C0D526
@loc_C0D531:
    lda z:mapChangeState
    bne @loc_C0D57C
    lda a:.loword(actors+Actor::status+1),x
    bpl @loc_C0D556
    lda z:moveSpeedX
    asl a
    cmp #$06
    bcc @loc_C0D548
    lda #$04
    asl z:moveSpeedX
    ror a
    sta z:moveSpeedX
@loc_C0D548:
    lda z:moveSpeedY
    asl a
    cmp #$06
    bcc @loc_C0D556
    lda #$04
    asl z:moveSpeedY
    ror a
    sta z:moveSpeedY
@loc_C0D556:
    lda a:.loword(actors+Actor::status),x
    ora a:.loword(actors+Actor::status+1),x
    bit #$04
    beq @loc_C0D57C
    lda z:moveSpeedX
    asl a
    cmp #$04
    bcc @loc_C0D56E
    lda #$02
    asl z:moveSpeedX
    ror a
    sta z:moveSpeedX
@loc_C0D56E:
    lda z:moveSpeedY
    asl a
    cmp #$04
    bcc @loc_C0D57C
    lda #$02
    asl z:moveSpeedY
    ror a
    sta z:moveSpeedY
@loc_C0D57C:
    lda a:.loword(actors+Actor::xSpeed),x
    beq @loc_C0D58B
    bmi @loc_C0D587
    lda #$02
    bra @loc_C0D598
@loc_C0D587:
    lda #$82
    bra @loc_C0D598
@loc_C0D58B:
    lda a:.loword(actors+Actor::ySpeed),x
    beq @loc_C0D59B
    bmi @loc_C0D596
    lda #$01
    bra @loc_C0D598
@loc_C0D596:
    lda #$00
@loc_C0D598:
    sta a:.loword(actors+Actor::facing),x
@loc_C0D59B:
    lda a:.loword(actors+Actor::status+1),x
    bpl @loc_C0D5AC
    lda z:moveSpeedX
    ora z:moveSpeedY
    cmp #$01
    lda #$00
    rol a
    brl @loc_C0D526
@loc_C0D5AC:
    bit #$04
    beq @loc_C0D5B5
    lda #$04
    brl @loc_C0D526
@loc_C0D5B5:
    lda z:moveSpeedX
    ora z:moveSpeedY
    beq @loc_C0D5BD
    lda #$04
@loc_C0D5BD:
    brl @loc_C0D526

; Field step for all actors (Field_RunFrame): skipped while partyScriptControl bit 6;
; sets DB = $7E, runs C1:CD4E, moves the three characters (Party_MoveCharacter) and the
; objects (Object_MoveAll).
Field_MoveActors:
    sep #$20
    .a8
    bit z:partyScriptControl
    bvc @loc_C0D5C7
    rts
@loc_C0D5C7:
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

; Moves one character: speeds, z, ground effects, collision, screen limits. In: X = actor.
Party_MoveCharacter:
    sep #$20
    .a8
    rep #$10
    .i16
    stx z:moveActor
    lda a:.loword(actors+Actor::hideTimer),x
    beq @loc_C0D5FB
    bmi @loc_C0D5FB
@loc_C0D5FA:
    rts
@loc_C0D5FB:
    lda a:.loword(actors+Actor::slotState),x
    beq @loc_C0D5FA
    bmi @loc_C0D5FA
    lda a:.loword(actors+54),x
    beq @loc_C0D610
    dec a:.loword(actors+55),x
    bmi @loc_C0D60D
    rts
@loc_C0D60D:
    sta a:.loword(actors+55),x
@loc_C0D610:
    lda a:.loword(actors+Actor::effectState),x
    bmi @loc_C0D61D
    lda a:.loword(actors+Actor::zSpeed),x
    beq @loc_C0D61D
    jsr Actor_ApplyZSpeed
@loc_C0D61D:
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
    bpl @loc_C0D642
    ldy z:cameraX2
    sty z:moveCameraX
    ldy z:cameraY2
    sty z:moveCameraY
@loc_C0D642:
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
    beq @loc_C0D65C
    jsr Party_MoveWithCollision
@loc_C0D65C:
    rts

; Moves a character with tile collision and records the tile under it (groundTile,
; triggerTile) for the trigger test. In: X = actor.
Party_MoveWithCollision:
    jsr Party_LimitToScreen
    jsr Actor_CheckTargetTile
    bcs @loc_C0D6B1
    rep #$10
    .i16
    sep #$20
    .a8
    ldx z:moveActor
    lda z:mapChangeState
    ora z:eventState
    bne @loc_C0D695
    lda a:.loword(actors+Actor::controllerMask),x
    beq @loc_C0D695
    lda a:.loword(actors+Actor::displayFlags),x
    bmi @loc_C0D695
    lda z:ram_7E0006
    cmp a:.loword(actors+Actor::groundTile),x
    beq @loc_C0D688
    sta a:.loword(actors+Actor::triggerTile),x
    sta a:.loword(actors+Actor::groundTile),x
@loc_C0D688:
    lda z:ram_7E0001
    and #$10
    beq @loc_C0D695
    stx z:eventTriggerActor
    lda #$80
    sta a:.loword(actors+Actor::returnTileFlag),x
@loc_C0D695:
    lda #$00
    sta a:.loword(actors+Actor::controllerMask+1),x
    lda z:ram_7E0000
    and #$04
    bne @loc_C0D6A9
    lda z:ram_7E0001
    and #$07
    beq @loc_C0D6A9
    sta a:.loword(actors+142),x
@loc_C0D6A9:
    jsr Actor_ApplyMove
    jsr Camera_ScrollWithParty
    clc
    rts
@loc_C0D6B1:
    rep #$10
    sep #$20
    ldx z:moveActor
    lda a:.loword(actors+Actor::controllerMask),x
    ora a:.loword(actors+Actor::moveTimer),x
    bne @loc_C0D6C6
    lda a:.loword(actors+Actor::controllerMask+1),x
    inc a
    sta a:.loword(actors+Actor::controllerMask+1),x
@loc_C0D6C6:
    sec
    rts

; Keeps a character inside the area the camera can follow (cancels the step otherwise).
Party_LimitToScreen:
    sep #$30
    .a8
    .i8
    lda z:mapChangeState
    beq @loc_C0D6CF
    rts
@loc_C0D6CF:
    lda z:moveSpeedX
    beq @loc_C0D70E
    jsr Move_TestLeaveScreenX
    bcc @loc_C0D70E
    sep #$20
    rep #$10
    .i16
    ldx z:moveActor
    lda a:.loword(actors+Actor::controllerMask),x
    bne @loc_C0D6E7
    stz z:moveSpeedX
    bra @loc_C0D70E
@loc_C0D6E7:
    lda z:moveActor+1
    beq @loc_C0D702
    cmp #$02
    beq @loc_C0D6FA
    ldx #$0000
    jsr Move_CancelIfOtherLeavesX
    ldx #$0200
    bra @loc_C0D70B
@loc_C0D6FA:
    ldx #$0000
    jsr Move_CancelIfOtherLeavesX
    bra @loc_C0D708
@loc_C0D702:
    ldx #$0200
    jsr Move_CancelIfOtherLeavesX
@loc_C0D708:
    ldx #$0400
@loc_C0D70B:
    jsr Move_CancelIfOtherLeavesX
@loc_C0D70E:
    sep #$20
    lda z:moveSpeedY
    beq @loc_C0D74B
    jsr Move_TestLeaveScreenY
    bcc @loc_C0D74B
    sep #$20
    rep #$10
    ldx z:moveActor
    lda a:.loword(actors+Actor::controllerMask),x
    beq @loc_C0D74C
    lda z:moveActor+1
    beq @loc_C0D73F
    cmp #$02
    beq @loc_C0D737
    ldx #$0000
    jsr Move_CancelIfOtherLeavesY
    ldx #$0200
    bra @loc_C0D748
@loc_C0D737:
    ldx #$0000
    jsr Move_CancelIfOtherLeavesY
    bra @loc_C0D745
@loc_C0D73F:
    ldx #$0200
    jsr Move_CancelIfOtherLeavesY
@loc_C0D745:
    ldx #$0400
@loc_C0D748:
    jmp Move_CancelIfOtherLeavesY
@loc_C0D74B:
    rts
@loc_C0D74C:
    stz z:moveSpeedY
    rts

; Tests the tile the actor is about to enter: layer cells 7F:0000 / 7F:4000 and tile
; properties 7F:B800 / 7F:BC00, then C1:B93E. Out: carry set = blocked.
Actor_CheckTargetTile:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$7F
    sta z:moveTileProps+2
    sta z:moveLayerCells+2
    lda z:moveLayerFlags
    bmi @loc_C0D769
    ldx #$0000
    stx z:moveLayerCells
    ldx #$B800
    stx z:moveTileProps
    bra @loc_C0D773
@loc_C0D769:
    ldx #$4000
    stx z:moveLayerCells
    ldx #$BC00
    stx z:moveTileProps
@loc_C0D773:
    ldx #$0000
    stx z:moveDeflectedY
    sep #$20
    lda z:moveActor+1
    cmp #$06
    bcs @loc_C0D7AA
    lda a:.loword(eventFlags+1)
    lsr a
    bcs @loc_C0D7A7
    lda z:mapChangeState
    bit #$20
    beq @loc_C0D792
    lda z:doorWalkMode
    cmp #$05
    bcc @loc_C0D7A7
@loc_C0D792:
    lda z:partyScriptControl
    ora z:eventGatherPending
    bmi @loc_C0D7A7
    lda z:eventState
    beq @loc_C0D7AA
    lda a:.loword(actors+Actor::displayFlags)
    ora a:.loword(actors+1*.sizeof(Actor)+Actor::displayFlags)
    ora a:.loword(actors+2*.sizeof(Actor)+Actor::displayFlags)
    bpl @loc_C0D7AA
@loc_C0D7A7:
    brl @loc_C0D7F3
@loc_C0D7AA:
    jsl Map_TestActorStep
    bcc @loc_C0D7B7
    rts
@loc_C0D7B1:
    rep #$20
    .a16
    stz z:moveSpeedX
    sec
    rts
@loc_C0D7B7:
    sep #$20
    .a8
    lda z:moveActor+1
    cmp #$06
    bcs @loc_C0D7F3
    lda z:moveDeflectedY
    beq @loc_C0D7DA
    lda z:moveSpeedX
    beq @loc_C0D7F3
    lda z:moveSpeedY
    sta z:moveDeflectedY
    stz z:moveSpeedY
    jsr Party_LimitToScreen
    bcs @loc_C0D7B1
    sep #$20
    lda z:moveDeflectedY
    sta z:moveSpeedY
    bra @loc_C0D7F3
@loc_C0D7DA:
    lda z:moveDeflectedX
    beq @loc_C0D7F3
    lda z:moveSpeedY
    beq @loc_C0D7F3
    lda z:moveSpeedX
    sta z:moveDeflectedX
    stz z:moveSpeedX
    jsr Party_LimitToScreen
    bcs @loc_C0D7B1
    sep #$20
    lda z:moveDeflectedX
    sta z:moveSpeedX
@loc_C0D7F3:
    sep #$20
    rep #$10
    lda z:moveSpeedX
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @loc_C0D80D
    clc
    adc z:moveX
    cmp z:layer1PixelWidth
    bcc @loc_C0D818
    sbc z:layer1PixelWidth
    bra @loc_C0D818
@loc_C0D80D:
    eor #$FFFF
    sec
    adc z:moveX
    bpl @loc_C0D818
    clc
    adc z:layer1PixelWidth
@loc_C0D818:
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:ram_7E0008
    sep #$20
    .a8
    lda z:moveSpeedY
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @loc_C0D836
    clc
    adc z:moveY
    cmp z:layer1PixelHeight
    bcc @loc_C0D841
    sbc z:layer1PixelHeight
    bra @loc_C0D841
@loc_C0D836:
    eor #$FFFF
    sec
    adc z:moveY
    bpl @loc_C0D841
    clc
    adc z:layer1PixelHeight
@loc_C0D841:
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:ram_7E0008
    sta z:ram_7E0008
    tay
    lda [moveLayerCells],y
    and #$00FF
    sta z:ram_7E0006
    asl a
    asl a
    tay
    lda [moveTileProps],y
    sta z:ram_7E0000
    iny
    iny
    lda [moveTileProps],y
    sta z:ram_7E0004
    sep #$20
    .a8
    lda z:ram_7E0000
    and #$08
    beq @loc_C0D876
    and z:moveLayerFlags
    bne @loc_C0D88E
    lda z:moveLayerFlags
    eor #$88
    and #$F8
    sta z:moveLayerFlags
    bra @loc_C0D88E
@loc_C0D876:
    lda z:ram_7E0000
    and #$07
    cmp #$03
    bcc @loc_C0D884
    lda z:moveLayerFlags
    and #$F7
    bra @loc_C0D88C
@loc_C0D884:
    sta z:ram_7E0000
    lda z:moveLayerFlags
    and #$F0
    ora z:ram_7E0000
@loc_C0D88C:
    sta z:moveLayerFlags
@loc_C0D88E:
    clc
    rts

; Commits a step: stores the layer flags, wraps the position at the layer size and sets
; cameraStepX / cameraStepY when the leader passes the scroll margins.
Actor_ApplyMove:
    sep #$20
    .a8
    .i16
    cpx #$0600
    bcs @loc_C0D8AE
    lda z:moveLayerFlags
    and #$08
    beq @loc_C0D8AE
    lda a:.loword(actors+Actor::controllerMask),x
    bne @loc_C0D8AE
    phx
    ldx z:leaderActor
    asl z:moveLayerFlags
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    ror z:moveLayerFlags
    plx
@loc_C0D8AE:
    lda z:moveLayerFlags
    sta a:.loword(actors+Actor::layerFlags),x
    lda z:ram_7E0004
    cmp a:.loword(actors+77),x
    beq @loc_C0D8C5
    sta a:.loword(actors+77),x
    sta a:.loword(actors+72),x
    lda z:ram_7E0005
    sta a:.loword(actors+73),x
@loc_C0D8C5:
    lda z:moveSpeedX
    sta z:cameraStepX
    beq @loc_C0D912
    bmi @loc_C0D8DE
    rep #$20
    .a16
    and #$007F
    clc
    adc a:.loword(actors+Actor::xPos),x
    cmp z:layer1PixelWidth
    bcc @loc_C0D8EF
    sbc z:layer1PixelWidth
    bra @loc_C0D8EF
@loc_C0D8DE:
    rep #$20
    and #$007F
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::xPos),x
    bpl @loc_C0D8EF
    clc
    adc z:layer1PixelWidth
@loc_C0D8EF:
    sta a:.loword(actors+Actor::xPos),x
    cpx #$0600
    bcs @loc_C0D90E
    sec
    sbc z:moveCameraX
    bcs @loc_C0D8FE
    adc z:layer1PixelWidth
@loc_C0D8FE:
    bit z:moveDeflectedX
    bpl @loc_C0D909
    cmp #$0038
    bcs @loc_C0D90E
    bcc @loc_C0D912
@loc_C0D909:
    cmp #$00C8
    bcs @loc_C0D912
@loc_C0D90E:
    sep #$20
    .a8
    stz z:cameraStepX
@loc_C0D912:
    sep #$20
    lda z:moveSpeedY
    sta z:cameraStepY
    beq @loc_C0D961
    bmi @loc_C0D92D
    rep #$20
    .a16
    and #$007F
    clc
    adc a:.loword(actors+Actor::yPos),x
    cmp z:layer1PixelHeight
    bcc @loc_C0D93E
    sbc z:layer1PixelHeight
    bra @loc_C0D93E
@loc_C0D92D:
    rep #$20
    and #$007F
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::yPos),x
    bpl @loc_C0D93E
    clc
    adc z:layer1PixelHeight
@loc_C0D93E:
    sta a:.loword(actors+Actor::yPos),x
    cpx #$0600
    bcs @loc_C0D961
    sec
    sbc z:moveCameraY
    bcs @loc_C0D94D
    adc z:layer1PixelHeight
@loc_C0D94D:
    bit z:moveSpeedX
    bpl @loc_C0D958
    cmp #$0048
    bcs @loc_C0D95D
    bcc @loc_C0D961
@loc_C0D958:
    cmp #$00B0
    bcs @loc_C0D961
@loc_C0D95D:
    sep #$20
    .a8
    stz z:cameraStepY
@loc_C0D961:
    rts

; Tests whether the step would take the character off the horizontal screen window.
Move_TestLeaveScreenX:
    sep #$30
    .a8
    .i8
    lda z:moveSpeedX
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @loc_C0D97B
    sta z:ram_7E0000
    adc z:moveX
    cmp z:layer1PixelWidth
    bcc @loc_C0D989
    sbc z:layer1PixelWidth
    bra @loc_C0D989
@loc_C0D97B:
    eor #$FFFF
    inc a
    sta z:ram_7E0000
    clc
    adc z:moveX
    bpl @loc_C0D989
    clc
    adc z:layer1PixelWidth
@loc_C0D989:
    sec
    sbc z:moveCameraX
    bcs @loc_C0D990
    adc z:layer1PixelWidth
@loc_C0D990:
    bit z:moveDeflectedX
    bmi @loc_C0D99B
    cmp #$00C8
    bcs @loc_C0D9A2
    clc
    rts
@loc_C0D99B:
    cmp #$0038
    bcc @loc_C0D9A2
    clc
    rts
@loc_C0D9A2:
    rep #$20
    lda z:ram_7E0000
    eor #$FFFF
    inc a
    sta z:ram_7E0000
    sec
    rts

; Cancels the x step when another character would leave the screen because of it.
Move_CancelIfOtherLeavesX:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @loc_C0D9E2
    bmi @loc_C0D9E2
    rep #$20
    .a16
    lda z:ram_7E0000
    clc
    bpl @loc_C0D9C8
    adc a:.loword(actors+Actor::xPos),x
    bpl @loc_C0D9D1
    clc
    adc z:layer1PixelWidth
    bra @loc_C0D9D1
@loc_C0D9C8:
    adc a:.loword(actors+Actor::xPos),x
    cmp z:layer1PixelWidth
    bcc @loc_C0D9D1
    sbc z:layer1PixelWidth
@loc_C0D9D1:
    sec
    sbc z:moveCameraX
    bcs @loc_C0D9D8
    adc z:layer1PixelWidth
@loc_C0D9D8:
    cmp #$0038
    bcc @loc_C0D9E3
    cmp #$00C8
    bcs @loc_C0D9E3
@loc_C0D9E2:
    rts
@loc_C0D9E3:
    sep #$20
    .a8
    stz z:moveSpeedX
    rts

; Vertical version of Move_TestLeaveScreenX.
Move_TestLeaveScreenY:
    sep #$30
    .a8
    .i8
    lda z:moveSpeedY
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @loc_C0DA01
    sta z:ram_7E0000
    adc z:moveY
    cmp z:layer1PixelHeight
    bcc @loc_C0DA0F
    sbc z:layer1PixelHeight
    bra @loc_C0DA0F
@loc_C0DA01:
    eor #$FFFF
    inc a
    sta z:ram_7E0000
    clc
    adc z:moveY
    bpl @loc_C0DA0F
    clc
    adc z:layer1PixelHeight
@loc_C0DA0F:
    sec
    sbc z:moveCameraY
    bcs @loc_C0DA16
    adc z:layer1PixelHeight
@loc_C0DA16:
    bit z:moveSpeedX
    bmi @loc_C0DA21
    cmp #$00B0
    bcs @loc_C0DA28
    clc
    rts
@loc_C0DA21:
    cmp #$0048
    bcc @loc_C0DA28
    clc
    rts
@loc_C0DA28:
    rep #$20
    lda z:ram_7E0000
    eor #$FFFF
    inc a
    sta z:ram_7E0000
    sec
    rts

; Vertical version of Move_CancelIfOtherLeavesX.
Move_CancelIfOtherLeavesY:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @loc_C0DA68
    bmi @loc_C0DA68
    rep #$20
    .a16
    lda z:ram_7E0000
    clc
    bpl @loc_C0DA4E
    adc a:.loword(actors+Actor::yPos),x
    bpl @loc_C0DA57
    clc
    adc z:layer1PixelHeight
    bra @loc_C0DA57
@loc_C0DA4E:
    adc a:.loword(actors+Actor::yPos),x
    cmp z:layer1PixelHeight
    bcc @loc_C0DA57
    sbc z:layer1PixelHeight
@loc_C0DA57:
    sec
    sbc z:moveCameraY
    bcs @loc_C0DA5E
    adc z:layer1PixelHeight
@loc_C0DA5E:
    cmp #$0048
    bcc @loc_C0DA69
    cmp #$00B0
    bcs @loc_C0DA69
@loc_C0DA68:
    rts
@loc_C0DA69:
    sep #$20
    .a8
    stz z:moveSpeedY
    rts

; Scrolls the camera after the party moved: applies cameraStepX / cameraStepY to each
; layer through Camera_ScaleStepForLayer and the Camera_ScrollLayer* routines.
Camera_ScrollWithParty:
    sep #$30
    .a8
    .i8
    lda z:mapChangeState
    beq @loc_C0DA75
@loc_C0DA74:
    rts
@loc_C0DA75:
    lda a:lastDoor
    ora a:lastDoor+1
    beq @loc_C0DA74
    lda z:ram_7E001B
    bmi Camera_ApplyStepLayer2First     ; bit 7 of $1B: scroll layer 2 before layer 1

; Entry used by engine_2 (C0:D1FB): apply the pending camera step.
Camera_ApplyStep:
    lda z:cameraStepX
    beq @loc_C0DA88
    jsr Camera_ScrollLayer1X
@loc_C0DA88:
    sep #$30
    .a8
    .i8
    lda z:cameraStepY
    beq @loc_C0DA91
    jsr Camera_ScrollLayer1Y
@loc_C0DA91:
    sep #$30
    lda z:cameraStepX
    beq @loc_C0DAA5
    ldx #$20
    jsr Camera_ScaleStepForLayer
    bcs @loc_C0DAA5
    sta z:cameraStepX
    jsr Camera_ScrollLayer2X
    sep #$30
@loc_C0DAA5:
    lda z:cameraStepY
    beq @loc_C0DAB5
    ldx #$30
    jsr Camera_ScaleStepForLayer
    bcs @loc_C0DAB5
    sta z:cameraStepY
    jsr Camera_ScrollLayer2Y
@loc_C0DAB5:
    rts

; Same as Camera_ApplyStep but scrolls layer 2 before layer 1 (taken when $1B bit 7 is set).
Camera_ApplyStepLayer2First:
    lda z:cameraStepX
    beq @loc_C0DABD
    jsr Camera_ScrollLayer2X
@loc_C0DABD:
    sep #$30
    .a8
    .i8
    lda z:cameraStepY
    beq @loc_C0DAC8
    jsr Camera_ScrollLayer2Y
    sep #$30
@loc_C0DAC8:
    lda z:cameraStepX
    beq @loc_C0DADA
    ldx #$00
    jsr Camera_ScaleStepForLayer
    bcs @loc_C0DADA
    sta z:cameraStepX
    jsr Camera_ScrollLayer1X
    sep #$30
@loc_C0DADA:
    lda z:cameraStepY
    beq @loc_C0DAEA
    ldx #$10
    jsr Camera_ScaleStepForLayer
    bcs @loc_C0DAEA
    sta z:cameraStepY
    jsr Camera_ScrollLayer1Y
@loc_C0DAEA:
    rts

; Scales a camera step by the layer's follow mode in layerScrollState: 0 locked,
; 1 half speed, 2 same speed, 3 double.
Camera_ScaleStepForLayer:
    sta z:ram_7E0000
    lda a:layerScrollState,x
    bne @loc_C0DAF4
    sec
    rts
@loc_C0DAF4:
    .a8
    cmp #$01
    bne @loc_C0DB0D
    lda z:ram_7E0000
    and #$7F
    lsr a
    bne @loc_C0DB07
    inc a:layerScrollState+1,x
    lda a:layerScrollState+1,x
    and #$01
@loc_C0DB07:
    asl a
    asl z:ram_7E0000
    ror a
    clc
    rts
@loc_C0DB0D:
    cmp #$02
    bne @loc_C0DB15
    lda z:ram_7E0000
    clc
    rts
@loc_C0DB15:
    lda z:ram_7E0000
    asl a
    asl a
    asl z:ram_7E0000
    ror a
    clc
    rts

; Per-frame automatic layer scroll (layerScrollState modes): wave or constant speed.
Layer_AutoScroll:
    sep #$30
    .a8
    .i8
    ldx #$00
@loc_C0DB22:
    lda a:layerScrollState+2,x
    beq @loc_C0DB3C
    cmp #$01
    bne @loc_C0DB30
    jsr Layer_AutoScrollWave
    bra @loc_C0DB3C
@loc_C0DB30:
    cmp #$02
    bne @loc_C0DB39
    jsr Layer_AutoScrollConstant
    bra @loc_C0DB3C
@loc_C0DB39:
    jsr Layer_AutoScrollWave
@loc_C0DB3C:
    sep #$30
    txa
    clc
    adc #$10
    tax
    cmp #$40
    bcc @loc_C0DB22
    rts

; Automatic scroll with a sine wave (SineQuarterTable, multiplied with M7A/M7B).
Layer_AutoScrollWave:
    rep #$30
    .a16
    .i16
    lda a:layerScrollState+14,x
    clc
    adc a:layerScrollState+10,x
    and #$03FF
    sta a:layerScrollState+10,x
    sta z:ram_7E0000
    sep #$20
    .a8
    lsr z:ram_7E0001
    bcc @loc_C0DB62
    eor #$FF
    inc a
@loc_C0DB62:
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
    beq @loc_C0DB9D
    cmp #$09
    bcc @loc_C0DB95
    lda #$08
@loc_C0DB95:
    lsr z:ram_7E0001
    bcc Layer_AddAutoScroll
    ora #$80
    bra Layer_AddAutoScroll
@loc_C0DB9D:
    rts

; Automatic scroll at a constant speed.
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
    bpl @loc_C0DBB9
    xba
    ora #$80
    bra Layer_AddAutoScroll
@loc_C0DBB9:
    xba

; Adds the computed scroll step to the layer (shared tail of the two above).
Layer_AddAutoScroll:
    .i8
    cpx #$00
    bne @loc_C0DBC3
    sta z:cameraStepX
    jmp Camera_ScrollLayer1X
@loc_C0DBC3:
    cpx #$10
    bne @loc_C0DBCC
    sta z:cameraStepY
    jmp Camera_ScrollLayer1Y
@loc_C0DBCC:
    cpx #$20
    bne @loc_C0DBD5
    sta z:cameraStepX
    jmp Camera_ScrollLayer2X
@loc_C0DBD5:
    sta z:cameraStepY
    jmp Camera_ScrollLayer2Y

; Scrolls layer 1 horizontally by A pixels: moves cameraX1 and requests a column redraw.
Camera_ScrollLayer1X:
    sep #$30
    .a8
    .i8
    lda z:cameraStepX
    bmi @loc_C0DBFB
    rep #$20
    .a16
    and #$000F
    pha
    clc
    adc z:cameraX1
    cmp z:layer1PixelWidth
    bcc @loc_C0DBEF
    sbc z:layer1PixelWidth
@loc_C0DBEF:
    sta z:cameraX1
    pla
    clc
    adc z:bg1ScrollX
    and #$01FF
    sta z:bg1ScrollX
    rts
@loc_C0DBFB:
    rep #$20
    and #$007F
    sta z:ram_7E0000
    lda z:bg1ScrollX
    sec
    sbc z:ram_7E0000
    and #$01FF
    sta z:bg1ScrollX
    lda z:cameraX1
    sec
    sbc z:ram_7E0000
    bcs @loc_C0DC15
    adc z:layer1PixelWidth
@loc_C0DC15:
    sta z:cameraX1
    rts

; Scrolls layer 1 vertically (row redraw).
Camera_ScrollLayer1Y:
    sep #$30
    .a8
    .i8
    lda z:cameraStepY
    bmi @loc_C0DC39
    rep #$20
    .a16
    and #$000F
    pha
    clc
    adc z:cameraY1
    cmp z:layer1PixelHeight
    bcc @loc_C0DC2D
    sbc z:layer1PixelHeight
@loc_C0DC2D:
    sta z:cameraY1
    pla
    clc
    adc z:bg1ScrollY
    and #$01FF
    sta z:bg1ScrollY
    rts
@loc_C0DC39:
    rep #$20
    and #$000F
    sta z:ram_7E0000
    lda z:bg1ScrollY
    sec
    sbc z:ram_7E0000
    and #$01FF
    sta z:bg1ScrollY
    lda z:cameraY1
    sec
    sbc z:ram_7E0000
    bcs @loc_C0DC53
    adc z:layer1PixelHeight
@loc_C0DC53:
    sta z:cameraY1
    rts

; Scrolls layer 2 horizontally.
Camera_ScrollLayer2X:
    sep #$30
    .a8
    .i8
    lda z:layer2Present
    bne @loc_C0DC5D
    rts
@loc_C0DC5D:
    lda z:cameraStepX
    bmi @loc_C0DC7C
    rep #$20
    .a16
    and #$000F
    pha
    clc
    adc z:cameraX2
    cmp z:layer2PixelWidth
    bcc @loc_C0DC70
    sbc z:layer2PixelWidth
@loc_C0DC70:
    sta z:cameraX2
    pla
    clc
    adc z:bg2ScrollX
    and #$01FF
    sta z:bg2ScrollX
    rts
@loc_C0DC7C:
    rep #$20
    and #$000F
    sta z:ram_7E0000
    lda z:bg2ScrollX
    sec
    sbc z:ram_7E0000
    and #$01FF
    sta z:bg2ScrollX
    lda z:cameraX2
    sec
    sbc z:ram_7E0000
    bcs @loc_C0DC96
    adc z:layer2PixelWidth
@loc_C0DC96:
    sta z:cameraX2
    rts

; Scrolls layer 2 vertically.
Camera_ScrollLayer2Y:
    sep #$30
    .a8
    .i8
    lda z:layer2Present
    bne @loc_C0DCA0
    rts
@loc_C0DCA0:
    lda z:cameraStepY
    bmi @loc_C0DCBF
    rep #$20
    .a16
    and #$000F
    pha
    clc
    adc z:cameraY2
    cmp z:layer2PixelHeight
    bcc @loc_C0DCB3
    sbc z:layer2PixelHeight
@loc_C0DCB3:
    sta z:cameraY2
    pla
    clc
    adc z:bg2ScrollY
    and #$01FF
    sta z:bg2ScrollY
    rts
@loc_C0DCBF:
    rep #$20
    and #$000F
    sta z:ram_7E0000
    lda z:bg2ScrollY
    sec
    sbc z:ram_7E0000
    and #$01FF
    sta z:bg2ScrollY
    lda z:cameraY2
    sec
    sbc z:ram_7E0000
    bcs @loc_C0DCD9
    adc z:layer2PixelHeight
@loc_C0DCD9:
    sta z:cameraY2
    rts

; Loads the map's entity list after a map change: count from entityListCount into
; entityCount (hangs above 48), Object_ClearAll, Entity_CopyList, Entity_SpawnInitial.
Entity_LoadList:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda a:.loword(entityListCount)
    sta z:entityCount
@loc_C0DCE8:
    cmp #$31
    bcs @loc_C0DCE8
    lda a:.loword(entityListPointer+2)
    sta z:ram_7E000F
    jsr Object_ClearAll
    jsr Entity_CopyList
    jsr Entity_SpawnInitial
    plb
    rts

; Copies the map's entity records into entityTable; when mapChangeFlags bit 7 the saved
; positions at 7E:CD70 replace the record positions (returning to a map).
Entity_CopyList:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$0000
    stz z:entityScanIndex
    lda z:entityCount
    sta z:ram_7E0004
    bne @loc_C0DD10
    lda #$80
    trb z:mapChangeFlags
    rts
@loc_C0DD10:
    jsr Entity_CopyRecord
    rep #$20
    .a16
    lda z:ram_7E000D
    clc
    adc #$0008
    sta z:ram_7E000D
    txa
    clc
    adc #$0010
    tax
    sep #$20
    .a8
    dec z:ram_7E0004
    bne @loc_C0DD10
    lda #$80
    trb z:mapChangeFlags
    bne @loc_C0DD30
    rts
@loc_C0DD30:
    rep #$20
    .a16
    ldx #$0000
    txy
@loc_C0DD36:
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
    bcc @loc_C0DD36
    rts

; Copies one 8-byte entity record into entityTable and sets its flags.
Entity_CopyRecord:
    .i16
    ldy #$0000
    rep #$20
    .a16
    lda [ram_7E000D],y
    sta a:.loword(entityTable+8),x
    iny
    iny
    lda [ram_7E000D],y
    sta a:.loword(entityTable+10),x
    pha
    iny
    iny
    lda [ram_7E000D],y
    sta a:.loword(entityTable+12),x
    iny
    iny
    lda [ram_7E000D],y
    sta a:.loword(entityTable+14),x
    pla
    sep #$20
    .a8
    lsr a
    sta z:ram_7E0000
    xba
    and #$80
    ora z:ram_7E0000
    and #$C0
    sta a:.loword(entityTable+7),x
    lda #$01
    sta a:.loword(entityTable),x
    rts

; Spawns every entity inside the spawn window at map load (Entity_SetSpawnWindow).
Entity_SpawnInitial:
    sep #$20
    .a8
    .i16
    ldx #$0600
    sep #$20
    lda z:mapEntityMode
    asl a
    lda #$09
    bcc @loc_C0DD9B
    lda #$03
@loc_C0DD9B:
    ldy #$0000
@loc_C0DD9E:
    pha
    lda z:entityCount
    sta z:ram_7E000C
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
    bmi @loc_C0DDBD
    dec a
    bne @loc_C0DD9E
@loc_C0DDBD:
    rts

; Scans entityTable from entityScanIndex for an entity that may spawn now.
Entity_FindSpawnable:
    sep #$20
    .a8
    lda a:.loword(entityTable),y
    beq @loc_C0DDCD
    bmi @loc_C0DDCF
    jsr Entity_TrySpawn
    bcc @loc_C0DDCF
    rts
@loc_C0DDCD:
    clc
    rts
@loc_C0DDCF:
    sep #$20
    dec z:ram_7E000C
    beq @loc_C0DDCD
    rep #$20
    .a16
    tya
    clc
    adc #$0010
    tay
    cmp #$0300
    bcc Entity_FindSpawnable
    rts

; Spawns one entity into a free object slot. Types $57-$7F are set-up objects: their
; script runs through the interpreter at C2:0000 ($0300/$0302 = position, objectSetupMode
; = $80). Others: Object_CheckFlagCondition, type record, frame bank $D2/$D3, palette,
; monster stats and AI (Object_InitPaletteAndMonster).
Entity_TrySpawn:
    sep #$20
    .a8
    lda a:.loword(entityTable+7),y
    and #$40
    beq @loc_C0DDF4
    jsl Object_CheckFlagCondition
    bcs @loc_C0DE00
    bcc @loc_C0DDFF
@loc_C0DDF4:
    jsl Object_CheckFlagCondition
    bcc @loc_C0DDFF
    jsr Entity_IsInWindow
    bcs @loc_C0DE00
@loc_C0DDFF:
    rts
@loc_C0DE00:
    sep #$20
    lda a:.loword(entityTable+13),y
    cmp #$57
    bcc @loc_C0DE3B
    cmp #$80
    bcs @loc_C0DE3B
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
    sta a:ram_7E0300
    lda a:.loword(entityTable+11),y
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sta a:ram_7E0302
    lda a:.loword(entityTable+13),y
    and #$00FF
    jsl Setup_RunMapObjectsFar
    sep #$20
    .a8
    sec
    rts
@loc_C0DE3B:
    lda #$01
    sta a:.loword(actors+Actor::slotState),x
    stz a:.loword(actors+1),x
    lda a:.loword(actors+67),x
    beq @loc_C0DE4B
    jsr Entity_SavePosition
@loc_C0DE4B:
    rep #$20
    .a16
    phx
    phy
    .i16
    ldy #$0030
@loc_C0DE52:
    stz a:.loword(actors+Actor::xPos),x
    inx
    inx
    dey
    bne @loc_C0DE52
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
    bcs @loc_C0DE89
    inc a
@loc_C0DE89:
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
    bne @loc_C0DEEB
    lda #$02
    bra @loc_C0DEF1
@loc_C0DEEB:
    cmp #$02
    bne @loc_C0DEF1
    lda #$82
@loc_C0DEF1:
    sta a:.loword(actors+Actor::facing),x
    lda a:.loword(actors+Actor::typeRecord+1),x
    and #$20
    beq @loc_C0DF00
    lda #$00
    sta a:.loword(actors+Actor::facing),x
@loc_C0DF00:
    lda #$00
    sta a:.loword(actors+Actor::animId),x
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
    pla
    bit z:mapEntityMode
    bpl @loc_C0DF12
    brl @loc_C0DF45
@loc_C0DF12:
    and #$30
    lsr a
    lsr a
    lsr a
    sta z:ram_7E0000
    lda a:.loword(actors+Actor::oamAttr),x
    and #$F9
    ora z:ram_7E0000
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
@loc_C0DF45:
    jsr Object_SetSpritePriority

; Actor_LoadPaletteFar + Object_InitMonster. Out: carry set.
Object_InitPaletteAndMonster:
    jsl Actor_LoadPaletteFar
    jsr Object_InitMonster
    sec
    rts

Object_InitPaletteAndMonsterFar:
    jsr Object_InitPaletteAndMonster
    rtl

; Sets the OAM priority bits (oamAttr bits 4-5) from the entity flags.
Object_SetSpritePriority:
    sep #$20
    .a8
    lda a:.loword(actors+60),x
    and #$07
    cmp #$04
    bcs @loc_C0DF71
    lda #$20
    lda a:.loword(actors+Actor::oamAttr),x
    and #$CF
    ora #$20
    sta a:.loword(actors+Actor::oamAttr),x
    jsl Actor_ReadGroundTileFar
    rts
@loc_C0DF71:
    and #$03
    lsr a
    ror a
    ror a
    lsr a
    lsr a
    sta z:ram_7E0000
    lda a:.loword(actors+Actor::oamAttr),x
    and #$CF
    ora z:ram_7E0000
    sta a:.loword(actors+Actor::oamAttr),x
    rts

; Tests whether an entity's position lies inside the current spawn window. Out: carry.
Entity_IsInWindow:
    sep #$20
    .a8
    lda a:.loword(entityTable+12),y
    and #$08
    bne @loc_C0DFB2
    lda a:.loword(entityTable+10),y
    and #$7F
    sec
    sbc z:spawnLeft1
    bcs @loc_C0DF9A
    adc z:layer1Width
@loc_C0DF9A:
    cmp z:spawnWidth
    bcs @loc_C0DFB0
    lda a:.loword(entityTable+11),y
    and #$7F
    sec
    sbc z:spawnTop1
    bcs @loc_C0DFAA
    adc z:layer1Height
@loc_C0DFAA:
    cmp z:spawnHeight
    bcs @loc_C0DFB0
    sec
    rts
@loc_C0DFB0:
    clc
    rts
@loc_C0DFB2:
    lda a:.loword(entityTable+10),y
    and #$7F
    sec
    sbc z:spawnLeft2
    bcs @loc_C0DFBE
    adc z:layer1Width
@loc_C0DFBE:
    cmp z:spawnWidth
    bcs @loc_C0DFB0
    lda a:.loword(entityTable+11),y
    and #$7F
    sec
    sbc z:spawnTop2
    bcs @loc_C0DFCE
    adc z:layer1Height
@loc_C0DFCE:
    cmp z:spawnHeight
    bcs @loc_C0DFB0
    sec
    rts

; Spawns the entities that scrolled into the window (Entity_SetScrollWindow), one scan step.
Entity_SpawnScrolledIn:
    sep #$20
    .a8
    lda z:mapChangeState
    ora z:bg3SceneState
    bne @loc_C0DFE6
    lda z:mapChangeFlags
    and #$04
    bne @loc_C0DFE6
    lda z:entityCount
    bne @loc_C0DFE7
@loc_C0DFE6:
    rts
@loc_C0DFE7:
    jsr Entity_SetScrollWindow
    sep #$20
    lda z:entityCount
    lsr a
    lsr a
    lsr a
    inc a
    sta z:ram_7E000C
    clc
    adc z:entityScanIndex
    cmp z:entityCount
    bcc @loc_C0DFFD
    sbc z:entityCount
@loc_C0DFFD:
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

; Removes an object (event VM, Event_RefreshObject): saves its position in entityTable,
; frees the slot and rescans the whole list so a waiting entity can take it. RTL.
Object_Remove:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @loc_C0E019
    stz a:.loword(actors+Actor::slotState),x
    jsr Entity_SavePosition
@loc_C0E019:
    sep #$20
    stz a:.loword(actors+67),x
    lda z:entityCount
    sta z:ram_7E000C
    .i16
    ldy #$0000
    rep #$20
    .a16
    stz z:ram_7E0004
    stz z:ram_7E0006
    lda #$FFFF
    sta z:ram_7E0008
    jsr Entity_FindSpawnable
    rtl

Object_InitMonsterFar:
    jsr Object_InitMonster
    rtl

; Monster set-up for a new object: Stub_Stats_InitMonster with its type, weapon graphics,
; Ai_StartFar. In: X = actor.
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
    ldx z:ram_7E0014
    sep #$20
    lda a:.loword(actors+61),x
    phx
    jsl Ai_StartFar
    plx
    rts

; Sets the spawn strip in the direction the leader (leaderActor) is moving.
Entity_SetScrollWindow:
    rep #$30
    .a16
    .i16
    ldy z:leaderActor
    lda a:.loword(actors+Actor::xSpeed),y
    sep #$20
    .a8
    xba
    bne @loc_C0E06B
    xba
    beq @loc_C0E07B
    bpl @loc_C0E0D3
    bmi @loc_C0E0DF
@loc_C0E06B:
    bpl @loc_C0E074
    xba
    beq @loc_C0E0BB
    bmi @loc_C0E0AF
    bpl @loc_C0E0A3
@loc_C0E074:
    xba
    beq @loc_C0E0C7
    bmi @loc_C0E097
    bpl @loc_C0E08B
@loc_C0E07B:
    lda z:frameCounter
    lsr a
    lsr a
    and #$03
    beq @loc_C0E0DF
    dec a
    beq @loc_C0E0D3
    dec a
    beq @loc_C0E0BB
    bra @loc_C0E0C7
@loc_C0E08B:
    rep #$20
    .a16
    lda #$0612
    sta z:spawnOffsetX
    lda #$1008
    bra Entity_ClampSpawnWindow
@loc_C0E097:
    rep #$20
    lda #$06F8
    sta z:spawnOffsetX
    lda #$1008
    bra Entity_ClampSpawnWindow
@loc_C0E0A3:
    rep #$20
    lda #$0612
    sta z:spawnOffsetX
    lda #$10F8
    bra Entity_ClampSpawnWindow
@loc_C0E0AF:
    rep #$20
    lda #$06F8
    sta z:spawnOffsetX
    lda #$10F8
    bra Entity_ClampSpawnWindow
@loc_C0E0BB:
    rep #$20
    lda #$14FE
    sta z:spawnOffsetX
    lda #$06F8
    bra Entity_ClampSpawnWindow
@loc_C0E0C7:
    rep #$20
    lda #$14FE
    sta z:spawnOffsetX
    lda #$0612
    bra Entity_ClampSpawnWindow
@loc_C0E0D3:
    rep #$20
    lda #$0612
    sta z:spawnOffsetX
    lda #$12FE
    bra Entity_ClampSpawnWindow
@loc_C0E0DF:
    rep #$20
    lda #$06F8
    sta z:spawnOffsetX
    lda #$12FE
    bra Entity_ClampSpawnWindow

; Sets the spawn window around the screen for the initial spawn.
Entity_SetSpawnWindow:
    sep #$20
    .a8
    lda z:entityCount
    bit z:mapEntityMode
    bpl @loc_C0E103
    cmp #$04
    bcs @loc_C0E107
@loc_C0E0F7:
    rep #$20
    .a16
    stz z:spawnLeft1
    stz z:spawnLeft2
    lda #$FFFF
    sta z:spawnWidth
    rts
@loc_C0E103:
    .a8
    cmp #$0A
    bcc @loc_C0E0F7
@loc_C0E107:
    rep #$20
    .a16
    lda #$20F8
    sta z:spawnOffsetX
    lda #$20F8

; Clamps the window to the map (shared tail).
Entity_ClampSpawnWindow:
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
    bpl @loc_C0E134
    adc z:spawnOffsetX
    bpl @loc_C0E13C
    adc z:layer1Width
    bra @loc_C0E13C
@loc_C0E134:
    adc z:spawnOffsetX
    cmp z:layer1Width
    bcc @loc_C0E13C
    sbc z:layer1Width
@loc_C0E13C:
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
    bpl @loc_C0E155
    adc z:spawnOffsetY
    bpl @loc_C0E15D
    adc z:layer1Height
    bra @loc_C0E15D
@loc_C0E155:
    adc z:spawnOffsetY
    cmp z:layer1Height
    bcc @loc_C0E15D
    sbc z:layer1Height
@loc_C0E15D:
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
    bpl @loc_C0E176
    adc z:spawnOffsetX
    bpl @loc_C0E17E
    adc z:layer2Width
    bra @loc_C0E17E
@loc_C0E176:
    adc z:spawnOffsetX
    cmp z:layer2Width
    bcc @loc_C0E17E
    sbc z:layer2Width
@loc_C0E17E:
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
    bpl @loc_C0E197
    adc z:spawnOffsetY
    bpl @loc_C0E19F
    adc z:layer2Height
    bra @loc_C0E19F
@loc_C0E197:
    adc z:spawnOffsetY
    cmp z:layer2Height
    bcc @loc_C0E19F
    sbc z:layer2Height
@loc_C0E19F:
    sta z:spawnTop2
    rts

Party_SetPaletteOffsetsFar:
    rep #$20
    .a16
    jsr Party_SetPaletteOffsets
    rtl
