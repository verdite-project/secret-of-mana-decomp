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
    stx z:$10
    lda a:.loword(actors+Actor::slotState),x
    bne @loc_C0D233
@loc_C0D232:
    rts
@loc_C0D233:
    bmi @loc_C0D232
    lda a:$E036,x
    beq @loc_C0D243
    dec a:$E037,x
    bmi @loc_C0D240
    rts
@loc_C0D240:
    sta a:$E037,x
@loc_C0D243:
    lda a:.loword(actors+Actor::effectState),x
    bmi @loc_C0D250
    lda a:.loword(actors+Actor::zSpeed),x
    beq @loc_C0D250
    jsr Actor_ApplyZSpeed
@loc_C0D250:
    lda a:.loword(actors+Actor::xSpeed),x
    sta z:$1E
    lda a:.loword(actors+Actor::ySpeed),x
    sta z:$1F
    ldy z:cameraX1
    sty z:$16
    ldy z:cameraY1
    sty z:$18
    lda a:.loword(actors+Actor::shadowSize),x
    and #$03
    inc a
    asl a
    asl a
    clc
    adc #$06
    sta z:$1A
    lda a:.loword(actors+Actor::layerFlags),x
    sta z:$1B
    bpl @loc_C0D27E
    ldy z:cameraX2
    sty z:$16
    ldy z:cameraY2
    sty z:$18
@loc_C0D27E:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),x
    sta z:$12
    lda a:.loword(actors+Actor::yPos),x
    sta z:$14
    jsr Actor_ApplyGroundEffects
    sep #$20
    .a8
    lda z:$1F
    ora z:$1E
    bne @loc_C0D296
    rts
@loc_C0D296:
    ldx z:$10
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
    ldx z:$10
    lda z:$00
    and #$04
    bne @loc_C0D2BE
    lda z:$01
    and #$07
    beq @loc_C0D2BE
    sta a:$E08E,x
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
    ldx z:$10
    lda a:$E029,x
    beq @loc_C0D316
    bit #$01
    beq @loc_C0D2F3
    and #$8A
    stz z:$1E
@loc_C0D2F3:
    bit #$02
    beq @loc_C0D2FB
    and #$85
    stz z:$1F
@loc_C0D2FB:
    bit #$04
    beq @loc_C0D306
    xba
    lda a:$E03A,x
    sta z:$1E
    xba
@loc_C0D306:
    bit #$08
    beq @loc_C0D311
    xba
    lda a:$E03B,x
    sta z:$1F
    xba
@loc_C0D311:
    and #$80
    sta a:$E029,x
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
    lda a:$E01B,x
    bne @loc_C0D345
    lda a:$E01A,x
    cmp #$02
    bcc @loc_C0D359
@loc_C0D345:
    lda z:$1E
    beq @loc_C0D34F
    asl a
    lda #$02
    ror a
    sta z:$1E
@loc_C0D34F:
    lda z:$1F
    beq @loc_C0D359
    asl a
    lda #$02
    ror a
    sta z:$1F
@loc_C0D359:
    lda a:$E048,x
    sta z:$00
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
    lda z:$00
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
    and z:$00
    beq @loc_C0D3AE
    lda z:frameCounter
    lsr a
    bcs @loc_C0D3AE
    lsr z:$00
    lda z:$1E
    beq @loc_C0D3AE
    bcs @loc_C0D3AC
    eor #$80
@loc_C0D3AC:
    sta z:$1F
@loc_C0D3AE:
    brl Actor_SelectMoveAnimation
@loc_C0D3B1:
    lda z:$00
    and #$02
    beq @loc_C0D3D6
    lda z:$1E
    beq @loc_C0D3D3
@loc_C0D3BB:
    stz z:$1E
    stz z:$1F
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
    lda z:$1F
    bne @loc_C0D3BB
    brl Actor_SelectMoveAnimation
@loc_C0D3DD:
    lda z:$00
    pha
    jsr Actor_SelectMoveAnimation
    sep #$20
    pla
    and #$0F
    pha
    lsr a
    lsr a
    inc a
    sta z:$00
    pla
    and #$03
    beq @loc_C0D435
    dec a
    beq @loc_C0D421
    dec a
    beq @loc_C0D40D
    lda z:$1E
    bpl @loc_C0D400
    eor #$7F
    inc a
@loc_C0D400:
    clc
    adc z:$00
    bpl @loc_C0D40A
    eor #$7F
    inc a
    ora #$80
@loc_C0D40A:
    sta z:$1E
    rts
@loc_C0D40D:
    lda z:$1E
    bpl @loc_C0D414
    eor #$7F
    inc a
@loc_C0D414:
    sec
    sbc z:$00
    bpl @loc_C0D41E
    eor #$7F
    inc a
    ora #$80
@loc_C0D41E:
    sta z:$1E
    rts
@loc_C0D421:
    lda z:$1F
    bpl @loc_C0D428
    eor #$7F
    inc a
@loc_C0D428:
    clc
    adc z:$00
    bpl @loc_C0D432
    eor #$7F
    inc a
    ora #$80
@loc_C0D432:
    sta z:$1F
    rts
@loc_C0D435:
    lda z:$1F
    bpl @loc_C0D43C
    eor #$7F
    inc a
@loc_C0D43C:
    sec
    sbc z:$00
    bpl @loc_C0D446
    eor #$7F
    inc a
    ora #$80
@loc_C0D446:
    sta z:$1F
    rts
@loc_C0D449:
    lda a:.loword(actors+Actor::actionKind),x
    ora a:.loword(actors+Actor::height),x
    bne @loc_C0D479
    rep #$20
    .a16
    lda a:$E05B,x
    sta z:eventTriggerActor
    stx z:eventOtherActor
    stz z:$1E
    stz a:.loword(actors+Actor::xSpeed),x
    lda a:$E048,x
    stz a:$E048,x
    pha
    and #$000F
    sta z:$00
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    and #$0FF0
    ora z:$00
    jsl Event_TriggerFar
@loc_C0D479:
    rts

; Clears the forced-move byte +$29 (shared exit of Actor_SelectMoveAnimation).
Actor_ClearForcedMove:
    sep #$20
    .a8
    lda #$00
    sta a:$E029,x
    rts

; Picks facing and animId from the speeds: 0 standing, 1 walking, 2 running, others for
; special movement. In: X = actor.
Actor_SelectMoveAnimation:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:$10
    cpx #$0600
    bcs Actor_ClearForcedMove
    lda a:.loword(actors+Actor::actionKind),x
    ora a:.loword(actors+Actor::effectState),x
    bne Actor_ClearForcedMove
    lda a:$E02F,x
    bne @loc_C0D4F8
    lda a:$E067,x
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
    lda a:$E01D,x
    bit #$30
    beq @loc_C0D4C1
    and #$80
    sta a:$E01D,x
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
    lda z:$1E
    bne @loc_C0D4FE
    lda z:$1F
    bne @loc_C0D4FE
    lda a:$E029,x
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
    lda a:$E029,x
    bpl @loc_C0D50B
    stz a:$E029,x
    lda #$08
    bne @loc_C0D526
@loc_C0D50B:
    bit z:mapEntityMode
    bpl @loc_C0D51B
    lda a:$E01A,x
    ora a:$E01B,x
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
    stz a:$E029,x
    lda #$08
    bne @loc_C0D526
@loc_C0D531:
    lda z:mapChangeState
    bne @loc_C0D57C
    lda a:.loword(actors+Actor::status+1),x
    bpl @loc_C0D556
    lda z:$1E
    asl a
    cmp #$06
    bcc @loc_C0D548
    lda #$04
    asl z:$1E
    ror a
    sta z:$1E
@loc_C0D548:
    lda z:$1F
    asl a
    cmp #$06
    bcc @loc_C0D556
    lda #$04
    asl z:$1F
    ror a
    sta z:$1F
@loc_C0D556:
    lda a:.loword(actors+Actor::status),x
    ora a:.loword(actors+Actor::status+1),x
    bit #$04
    beq @loc_C0D57C
    lda z:$1E
    asl a
    cmp #$04
    bcc @loc_C0D56E
    lda #$02
    asl z:$1E
    ror a
    sta z:$1E
@loc_C0D56E:
    lda z:$1F
    asl a
    cmp #$04
    bcc @loc_C0D57C
    lda #$02
    asl z:$1F
    ror a
    sta z:$1F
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
    lda z:$1E
    ora z:$1F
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
    lda z:$1E
    ora z:$1F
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
    stx z:$10
    lda a:.loword(actors+Actor::hideTimer),x
    beq @loc_C0D5FB
    bmi @loc_C0D5FB
@loc_C0D5FA:
    rts
@loc_C0D5FB:
    lda a:.loword(actors+Actor::slotState),x
    beq @loc_C0D5FA
    bmi @loc_C0D5FA
    lda a:$E036,x
    beq @loc_C0D610
    dec a:$E037,x
    bmi @loc_C0D60D
    rts
@loc_C0D60D:
    sta a:$E037,x
@loc_C0D610:
    lda a:.loword(actors+Actor::effectState),x
    bmi @loc_C0D61D
    lda a:.loword(actors+Actor::zSpeed),x
    beq @loc_C0D61D
    jsr Actor_ApplyZSpeed
@loc_C0D61D:
    lda a:.loword(actors+Actor::xSpeed),x
    sta z:$1E
    lda a:.loword(actors+Actor::ySpeed),x
    sta z:$1F
    ldy z:cameraX1
    sty z:$16
    ldy z:cameraY1
    sty z:$18
    lda #$0C
    sta z:$1A
    lda a:.loword(actors+Actor::layerFlags),x
    sta z:$1B
    bpl @loc_C0D642
    ldy z:cameraX2
    sty z:$16
    ldy z:cameraY2
    sty z:$18
@loc_C0D642:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),x
    sta z:$12
    lda a:.loword(actors+Actor::yPos),x
    sta z:$14
    jsr Actor_ApplyGroundEffects
    sep #$20
    .a8
    lda z:$1F
    ora z:$1E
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
    ldx z:$10
    lda z:mapChangeState
    ora z:eventState
    bne @loc_C0D695
    lda a:.loword(actors+Actor::controllerMask),x
    beq @loc_C0D695
    lda a:.loword(actors+Actor::displayFlags),x
    bmi @loc_C0D695
    lda z:$06
    cmp a:.loword(actors+Actor::groundTile),x
    beq @loc_C0D688
    sta a:.loword(actors+Actor::triggerTile),x
    sta a:.loword(actors+Actor::groundTile),x
@loc_C0D688:
    lda z:$01
    and #$10
    beq @loc_C0D695
    stx z:eventTriggerActor
    lda #$80
    sta a:$E04A,x
@loc_C0D695:
    lda #$00
    sta a:.loword(actors+Actor::controllerMask+1),x
    lda z:$00
    and #$04
    bne @loc_C0D6A9
    lda z:$01
    and #$07
    beq @loc_C0D6A9
    sta a:$E08E,x
@loc_C0D6A9:
    jsr Actor_ApplyMove
    jsr Camera_ScrollWithParty
    clc
    rts
@loc_C0D6B1:
    rep #$10
    sep #$20
    ldx z:$10
    lda a:.loword(actors+Actor::controllerMask),x
    ora a:$E00A,x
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
    lda z:$1E
    beq @loc_C0D70E
    jsr Move_TestLeaveScreenX
    bcc @loc_C0D70E
    sep #$20
    rep #$10
    .i16
    ldx z:$10
    lda a:.loword(actors+Actor::controllerMask),x
    bne @loc_C0D6E7
    stz z:$1E
    bra @loc_C0D70E
@loc_C0D6E7:
    lda z:$11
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
    lda z:$1F
    beq @loc_C0D74B
    jsr Move_TestLeaveScreenY
    bcc @loc_C0D74B
    sep #$20
    rep #$10
    ldx z:$10
    lda a:.loword(actors+Actor::controllerMask),x
    beq @loc_C0D74C
    lda z:$11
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
    stz z:$1F
    rts

; Tests the tile the actor is about to enter: layer cells 7F:0000 / 7F:4000 and tile
; properties 7F:B800 / 7F:BC00, then C1:B93E. Out: carry set = blocked.
Actor_CheckTargetTile:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$7F
    sta z:$0F
    sta z:$0C
    lda z:$1B
    bmi @loc_C0D769
    ldx #$0000
    stx z:$0A
    ldx #$B800
    stx z:$0D
    bra @loc_C0D773
@loc_C0D769:
    ldx #$4000
    stx z:$0A
    ldx #$BC00
    stx z:$0D
@loc_C0D773:
    ldx #$0000
    stx z:$1C
    sep #$20
    lda z:$11
    cmp #$06
    bcs @loc_C0D7AA
    lda a:$CF01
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
    stz z:$1E
    sec
    rts
@loc_C0D7B7:
    sep #$20
    .a8
    lda z:$11
    cmp #$06
    bcs @loc_C0D7F3
    lda z:$1C
    beq @loc_C0D7DA
    lda z:$1E
    beq @loc_C0D7F3
    lda z:$1F
    sta z:$1C
    stz z:$1F
    jsr Party_LimitToScreen
    bcs @loc_C0D7B1
    sep #$20
    lda z:$1C
    sta z:$1F
    bra @loc_C0D7F3
@loc_C0D7DA:
    lda z:$1D
    beq @loc_C0D7F3
    lda z:$1F
    beq @loc_C0D7F3
    lda z:$1E
    sta z:$1D
    stz z:$1E
    jsr Party_LimitToScreen
    bcs @loc_C0D7B1
    sep #$20
    lda z:$1D
    sta z:$1E
@loc_C0D7F3:
    sep #$20
    rep #$10
    lda z:$1E
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @loc_C0D80D
    clc
    adc z:$12
    cmp z:layer1PixelWidth
    bcc @loc_C0D818
    sbc z:layer1PixelWidth
    bra @loc_C0D818
@loc_C0D80D:
    eor #$FFFF
    sec
    adc z:$12
    bpl @loc_C0D818
    clc
    adc z:layer1PixelWidth
@loc_C0D818:
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:$08
    sep #$20
    .a8
    lda z:$1F
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @loc_C0D836
    clc
    adc z:$14
    cmp z:layer1PixelHeight
    bcc @loc_C0D841
    sbc z:layer1PixelHeight
    bra @loc_C0D841
@loc_C0D836:
    eor #$FFFF
    sec
    adc z:$14
    bpl @loc_C0D841
    clc
    adc z:layer1PixelHeight
@loc_C0D841:
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:$08
    sta z:$08
    tay
    lda [$0A],y
    and #$00FF
    sta z:$06
    asl a
    asl a
    tay
    lda [$0D],y
    sta z:$00
    iny
    iny
    lda [$0D],y
    sta z:$04
    sep #$20
    .a8
    lda z:$00
    and #$08
    beq @loc_C0D876
    and z:$1B
    bne @loc_C0D88E
    lda z:$1B
    eor #$88
    and #$F8
    sta z:$1B
    bra @loc_C0D88E
@loc_C0D876:
    lda z:$00
    and #$07
    cmp #$03
    bcc @loc_C0D884
    lda z:$1B
    and #$F7
    bra @loc_C0D88C
@loc_C0D884:
    sta z:$00
    lda z:$1B
    and #$F0
    ora z:$00
@loc_C0D88C:
    sta z:$1B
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
    lda z:$1B
    and #$08
    beq @loc_C0D8AE
    lda a:.loword(actors+Actor::controllerMask),x
    bne @loc_C0D8AE
    phx
    ldx z:leaderActor
    asl z:$1B
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    ror z:$1B
    plx
@loc_C0D8AE:
    lda z:$1B
    sta a:.loword(actors+Actor::layerFlags),x
    lda z:$04
    cmp a:$E04D,x
    beq @loc_C0D8C5
    sta a:$E04D,x
    sta a:$E048,x
    lda z:$05
    sta a:$E049,x
@loc_C0D8C5:
    lda z:$1E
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
    sbc z:$16
    bcs @loc_C0D8FE
    adc z:layer1PixelWidth
@loc_C0D8FE:
    bit z:$1D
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
    lda z:$1F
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
    sbc z:$18
    bcs @loc_C0D94D
    adc z:layer1PixelHeight
@loc_C0D94D:
    bit z:$1E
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
    lda z:$1E
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @loc_C0D97B
    sta z:$00
    adc z:$12
    cmp z:layer1PixelWidth
    bcc @loc_C0D989
    sbc z:layer1PixelWidth
    bra @loc_C0D989
@loc_C0D97B:
    eor #$FFFF
    inc a
    sta z:$00
    clc
    adc z:$12
    bpl @loc_C0D989
    clc
    adc z:layer1PixelWidth
@loc_C0D989:
    sec
    sbc z:$16
    bcs @loc_C0D990
    adc z:layer1PixelWidth
@loc_C0D990:
    bit z:$1D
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
    lda z:$00
    eor #$FFFF
    inc a
    sta z:$00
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
    lda z:$00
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
    sbc z:$16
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
    stz z:$1E
    rts

; Vertical version of Move_TestLeaveScreenX.
Move_TestLeaveScreenY:
    sep #$30
    .a8
    .i8
    lda z:$1F
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @loc_C0DA01
    sta z:$00
    adc z:$14
    cmp z:layer1PixelHeight
    bcc @loc_C0DA0F
    sbc z:layer1PixelHeight
    bra @loc_C0DA0F
@loc_C0DA01:
    eor #$FFFF
    inc a
    sta z:$00
    clc
    adc z:$14
    bpl @loc_C0DA0F
    clc
    adc z:layer1PixelHeight
@loc_C0DA0F:
    sec
    sbc z:$18
    bcs @loc_C0DA16
    adc z:layer1PixelHeight
@loc_C0DA16:
    bit z:$1E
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
    lda z:$00
    eor #$FFFF
    inc a
    sta z:$00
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
    lda z:$00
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
    sbc z:$18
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
    stz z:$1F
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
    lda z:$1B
    bmi loc_C0DAB6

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

loc_C0DAB6:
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
    sta z:$00
    lda a:layerScrollState,x
    bne @loc_C0DAF4
    sec
    rts
@loc_C0DAF4:
    .a8
    cmp #$01
    bne @loc_C0DB0D
    lda z:$00
    and #$7F
    lsr a
    bne @loc_C0DB07
    inc a:layerScrollState+1,x
    lda a:layerScrollState+1,x
    and #$01
@loc_C0DB07:
    asl a
    asl z:$00
    ror a
    clc
    rts
@loc_C0DB0D:
    cmp #$02
    bne @loc_C0DB15
    lda z:$00
    clc
    rts
@loc_C0DB15:
    lda z:$00
    asl a
    asl a
    asl z:$00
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
    sta z:$00
    sep #$20
    .a8
    lsr z:$01
    bcc @loc_C0DB62
    eor #$FF
    inc a
@loc_C0DB62:
    rep #$20
    .a16
    and #$00FF
    asl a
    tay
    lda a:$FD22,y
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
    lsr z:$01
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
    sta z:$00
    lda z:bg1ScrollX
    sec
    sbc z:$00
    and #$01FF
    sta z:bg1ScrollX
    lda z:cameraX1
    sec
    sbc z:$00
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
    sta z:$00
    lda z:bg1ScrollY
    sec
    sbc z:$00
    and #$01FF
    sta z:bg1ScrollY
    lda z:cameraY1
    sec
    sbc z:$00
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
    sta z:$00
    lda z:bg2ScrollX
    sec
    sbc z:$00
    and #$01FF
    sta z:bg2ScrollX
    lda z:cameraX2
    sec
    sbc z:$00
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
    sta z:$00
    lda z:bg2ScrollY
    sec
    sbc z:$00
    and #$01FF
    sta z:bg2ScrollY
    lda z:cameraY2
    sec
    sbc z:$00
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
    sta z:$0F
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
    sta z:$04
    bne @loc_C0DD10
    lda #$80
    trb z:mapChangeFlags
    rts
@loc_C0DD10:
    jsr Entity_CopyRecord
    rep #$20
    .a16
    lda z:$0D
    clc
    adc #$0008
    sta z:$0D
    txa
    clc
    adc #$0010
    tax
    sep #$20
    .a8
    dec z:$04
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
    lda [$0D],y
    sta a:.loword(entityTable+8),x
    iny
    iny
    lda [$0D],y
    sta a:.loword(entityTable+10),x
    pha
    iny
    iny
    lda [$0D],y
    sta a:.loword(entityTable+12),x
    iny
    iny
    lda [$0D],y
    sta a:.loword(entityTable+14),x
    pla
    sep #$20
    .a8
    lsr a
    sta z:$00
    xba
    and #$80
    ora z:$00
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
    sta z:$0C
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
    dec z:$0C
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
    sta a:$0300
    lda a:.loword(entityTable+11),y
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sta a:$0302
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
    lda f:data_D0FFF0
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
    sta z:$00
    lda a:.loword(actors+Actor::oamAttr),x
    and #$F9
    ora z:$00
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
    sta z:$00
    lda a:.loword(actors+Actor::oamAttr),x
    and #$CF
    ora z:$00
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
    sbc z:$04
    bcs @loc_C0DF9A
    adc z:layer1Width
@loc_C0DF9A:
    cmp z:$08
    bcs @loc_C0DFB0
    lda a:.loword(entityTable+11),y
    and #$7F
    sec
    sbc z:$05
    bcs @loc_C0DFAA
    adc z:layer1Height
@loc_C0DFAA:
    cmp z:$09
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
    sbc z:$06
    bcs @loc_C0DFBE
    adc z:layer1Width
@loc_C0DFBE:
    cmp z:$08
    bcs @loc_C0DFB0
    lda a:.loword(entityTable+11),y
    and #$7F
    sec
    sbc z:$07
    bcs @loc_C0DFCE
    adc z:layer1Height
@loc_C0DFCE:
    cmp z:$09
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
    sta z:$0C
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
    sta z:$0C
    .i16
    ldy #$0000
    rep #$20
    .a16
    stz z:$04
    stz z:$06
    lda #$FFFF
    sta z:$08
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
    jsl Stub_Stats_InitMonster
    rep #$10
    .i16
    plx
    jsr Actor_LoadWeaponGraphics
    rep #$10
    ldx z:$14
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
    sta z:$00
    lda #$1008
    bra Entity_ClampSpawnWindow
@loc_C0E097:
    rep #$20
    lda #$06F8
    sta z:$00
    lda #$1008
    bra Entity_ClampSpawnWindow
@loc_C0E0A3:
    rep #$20
    lda #$0612
    sta z:$00
    lda #$10F8
    bra Entity_ClampSpawnWindow
@loc_C0E0AF:
    rep #$20
    lda #$06F8
    sta z:$00
    lda #$10F8
    bra Entity_ClampSpawnWindow
@loc_C0E0BB:
    rep #$20
    lda #$14FE
    sta z:$00
    lda #$06F8
    bra Entity_ClampSpawnWindow
@loc_C0E0C7:
    rep #$20
    lda #$14FE
    sta z:$00
    lda #$0612
    bra Entity_ClampSpawnWindow
@loc_C0E0D3:
    rep #$20
    lda #$0612
    sta z:$00
    lda #$12FE
    bra Entity_ClampSpawnWindow
@loc_C0E0DF:
    rep #$20
    lda #$06F8
    sta z:$00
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
    stz z:$04
    stz z:$06
    lda #$FFFF
    sta z:$08
    rts
@loc_C0E103:
    .a8
    cmp #$0A
    bcc @loc_C0E0F7
@loc_C0E107:
    rep #$20
    .a16
    lda #$20F8
    sta z:$00
    lda #$20F8

; Clamps the window to the map (shared tail).
Entity_ClampSpawnWindow:
    sep #$20
    .a8
    xba
    sta z:$09
    lda z:$01
    sta z:$08
    xba
    sta z:$01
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
    bit z:$00
    bpl @loc_C0E134
    adc z:$00
    bpl @loc_C0E13C
    adc z:layer1Width
    bra @loc_C0E13C
@loc_C0E134:
    adc z:$00
    cmp z:layer1Width
    bcc @loc_C0E13C
    sbc z:layer1Width
@loc_C0E13C:
    sta z:$04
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
    bit z:$01
    bpl @loc_C0E155
    adc z:$01
    bpl @loc_C0E15D
    adc z:layer1Height
    bra @loc_C0E15D
@loc_C0E155:
    adc z:$01
    cmp z:layer1Height
    bcc @loc_C0E15D
    sbc z:layer1Height
@loc_C0E15D:
    sta z:$05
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
    bit z:$00
    bpl @loc_C0E176
    adc z:$00
    bpl @loc_C0E17E
    adc z:layer2Width
    bra @loc_C0E17E
@loc_C0E176:
    adc z:$00
    cmp z:layer2Width
    bcc @loc_C0E17E
    sbc z:layer2Width
@loc_C0E17E:
    sta z:$06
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
    bit z:$01
    bpl @loc_C0E197
    adc z:$01
    bpl @loc_C0E19F
    adc z:layer2Height
    bra @loc_C0E19F
@loc_C0E197:
    adc z:$01
    cmp z:layer2Height
    bcc @loc_C0E19F
    sbc z:layer2Height
@loc_C0E19F:
    sta z:$07
    rts

Party_SetPaletteOffsetsFar:
    rep #$20
    .a16
    jsr Party_SetPaletteOffsets
    rtl
