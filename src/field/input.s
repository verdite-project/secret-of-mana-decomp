; field/input.s
; C0:B4FE-C0:B9B6  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Field_UpdateMapChange, Field_ApplyPads

; Per-frame map-change handling: the debug combo (debugComboCount = $27 with R held and
; mapEntityMode bit 7: Field_FlashMarkerTiles), screen shake (shakeOffsetX/Y from screenShake, low 5
; bits a timer), queuedSound (bit 7: played every 4 frames with soundPan); then mapChangeFlags bit 2
; (Mode 7 scene: from frame $80 Fade_OutFast and the camera moving, then Mode7Scene_Run,
; mapChangeFlags = $83, brl Field_RunMainLoop), mapChangeState bit 7 (after the fade: flightSpin
; $80 or $7F by state bit 0, flightAltitude $44, jmp WorldMap_Run), bit 6 (doorMode
; DOOR_MODE_RESTART: restart the main loop after the fade; else Door_StartTransition), bit 5
; (Door_FinishWalk); a returnTileFlag on actor slots 0-2 -> Field_ReturnToSavedMap (X = actor);
; then, with no event running, the first of actor slots 2-0 on the ground whose triggerTile >=
; firstTriggerTile: clears it and its speeds and runs the map's trigger word (Map_TriggerPointers,
; +2 with mapHeaderFlags bit 2) & $FFF through Event_TriggerFar with eventTriggerActor = it.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts unless it leaves the loop.
Field_UpdateMapChange:
    sep #$30
    .a8
    .i8
    lda z:debugComboCount
    cmp #$27
    bne @shake
    bit z:mapEntityMode
    bpl @clearDebug
    lda z:joypadHeld
    eor #JOY_R
    bne @shake
    jsl Field_FlashMarkerTiles
    sep #$20
@clearDebug:
    stz z:debugComboCount
@shake:
    stz z:shakeOffsetX
    stz z:shakeOffsetY
    lda z:screenShake
    beq @playQueuedSound
    bpl @shakeX
    bit #$40
    beq @shakeYBg2
    lda z:frameCounter
    and #$01
    asl a
    sta z:shakeOffsetY
@shakeYBg2:
    lda #$20
    bit z:screenShake
    beq @shakeTimer
    lda z:frameCounter
    and #$01
    asl a
    asl a
    tsb z:shakeOffsetY
    bra @shakeTimer
@shakeX:
    bit #$40
    beq @shakeXBg2
    lda z:frameCounter
    and #$01
    asl a
    sta z:shakeOffsetX
@shakeXBg2:
    lda #$20
    bit z:screenShake
    beq @shakeTimer
    lda z:frameCounter
    and #$01
    asl a
    asl a
    tsb z:shakeOffsetX
@shakeTimer:
    lda z:screenShake
    bit #$1F
    beq @playQueuedSound
    dec a
    sta z:screenShake
    and #$1F
    bne @playQueuedSound
    stz z:screenShake
@playQueuedSound:
    lda z:queuedSound
    bpl @checkMode7Scene
    lda z:frameCounter
    and #$03
    bne @checkMode7Scene
    lda z:queuedSound
    and #$7F
    sta z:queuedSound
    sta a:soundOperands
    lda #SOUND_CMD_PLAY_SFX
    sta a:soundCommand
    stz a:soundOperands+1
    lda a:soundPan
    sta a:soundOperands+2
    jsl Sound_Command
@checkMode7Scene:
    sep #$20
    lda #MAP_CHANGE_MODE7_SCENE
    bit z:mapChangeFlags
    beq @checkFlight
    lda z:frameCounter
    bpl @done
    cmp #$80
    bne @scrollCamera
    jsr Fade_OutFast
@scrollCamera:
    sep #$20
    lda #$88
    sta z:cameraStepY
    stz z:cameraStepX
    jsr Camera_Move
    sep #$20
    lda z:screenEffects
    and #SCREEN_FX_FADE
    bne @done
    jsr Screen_ForceBlank
    jsl Mode7Scene_Run
    sep #$20
    lda #MAP_CHANGE_KEEP_CAMERA|BG3_SCENE_SCROLL_OUT
    sta z:mapChangeFlags
    brl Field_RunMainLoop
@done:
    rts
@checkFlight:
    bit z:mapChangeState
    bpl @checkDoor
    lda z:screenEffects
    and #SCREEN_FX_FADE
    bne @done
    sta z:screenEffects
    sta a:NMITIMEN
    lda z:mapChangeState
    lsr a
    bcc @stateBit0Clear
    lda #$80
    bra @storeSpin
@stateBit0Clear:
    lda #$7F
@storeSpin:
    sta z:flightSpin
    stz z:mapChangeState
    lda #$44
    sta z:flightAltitude
    jmp WorldMap_Run
@checkDoor:
    bit z:mapChangeState
    bvc @checkDoorWalk
    lda z:doorMode
    and #DOOR_MODE_MASK
    cmp #DOOR_MODE_RESTART
    beq @doorRestart
    brl Door_StartTransition
@doorRestart:
    lda z:screenEffects
    and #SCREEN_FX_FADE
    bne @done
    sta z:screenEffects
    sta a:NMITIMEN
    stz z:mapChangeState
    brl Field_RunMainLoop
@checkDoorWalk:
    lda z:mapChangeState
    bit #MAP_STATE_DOOR_WALK
    beq @checkReturnTile
    brl Door_FinishWalk
@checkReturnTile:
    rep #$10
    .i16
    ldx #$0000
    lda f:actors+Actor::returnTileFlag
    bne @returnTile
    ldx #$0200
    lda f:actors+1*.sizeof(Actor)+Actor::returnTileFlag
    bne @returnTile
    ldx #$0400
    lda f:actors+2*.sizeof(Actor)+Actor::returnTileFlag
    bne @returnTile
    beq @checkTriggers
@returnTile:
    brl Field_ReturnToSavedMap
@checkTriggers:
    rep #$10
    lda z:eventState
    beq @scanTriggers
    rts
@scanTriggers:
    ldx #$0400
@triggerLoop:
    sep #$20
    lda f:actors+Actor::height,x
    bne @nextActor
    lda f:actors+Actor::triggerTile,x
    cmp z:firstTriggerTile
    bcc @nextActor
    sbc z:firstTriggerTile
    asl a
    sta z:triggerListOffset
    lda z:mapHeaderFlags
    and #$04
    lsr a
    adc z:triggerListOffset
    sta z:triggerListOffset
    lda #$00
    sta f:actors+Actor::triggerTile,x
    sta z:triggerListOffset+1
    rep #$20
    .a16
    lda z:mapId
    asl a
    phx
    tax
    lda f:Map_TriggerPointers,x
    clc
    adc z:triggerListOffset
    tax
    lda f:^Map_TriggerPointers << 16,x
    sta z:triggerEventWord
    plx
    bra @runTrigger
@nextActor:
    rep #$20
    txa
    sec
    sbc #.sizeof(Actor)
    tax
    bpl @triggerLoop
    rts
@runTrigger:
    rep #$20
    lda #$0000
    sta f:actors+Actor::xSpeed,x
    sta f:actors+Actor::zSpeed,x
    lda z:triggerEventWord
    and #$0FFF
    stx z:eventTriggerActor
    jsl Event_TriggerFar
    rts

; Feeds the three pads to the characters they drive. Clears joypadHeld and controllerNewButtons
; instead when partyScriptControl bit 6, mapChangeState, bg3SceneState, screenEffects bit 0 or
; mapChangeFlags bit 2 is set; does nothing with partyScriptControl bit 7. Else
; Field_HandleActionButtons, then, with DB = $7E, Field_PadToActor for each pad whose
; controllerCharMask byte is non-zero with bit 7 clear (padLow / padHigh = joypadHeld word,
; padCharacters = the mask).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Field_ApplyPads:
    sep #$30
    .a8
    .i8
    bit z:partyScriptControl
    bvs @clearPads
    bmi @return
    lda z:mapChangeState
    ora z:bg3SceneState
    bne @clearPads
    lda z:screenEffects
    and #SCREEN_FX_FADE
    bne @clearPads
    lda z:mapChangeFlags
    and #MAP_CHANGE_MODE7_SCENE
    beq @applyPads
@clearPads:
    rep #$20
    .a16
    stz z:joypadHeld
    stz z:joypadHeld+2
    stz z:joypadHeld+4
    sep #$20
    .a8
    stz z:controllerNewButtons
    stz z:controllerNewButtons+1
    stz z:controllerNewButtons+2
@return:
    rts
@applyPads:
    jsr Field_HandleActionButtons
    sep #$30
    phb
    lda #$7E
    pha
    plb
    lda z:joypadHeld
    sta z:padLow
    lda z:joypadHeld+1
    sta z:padHigh
    lda z:controllerCharMask
    beq @pad2
    bmi @pad2
    sta z:padCharacters
    jsr Field_PadToActor
@pad2:
    sep #$30
    lda z:joypadHeld+2
    sta z:padLow
    lda z:joypadHeld+3
    sta z:padHigh
    lda z:controllerCharMask+1
    beq @pad3
    bmi @pad3
    sta z:padCharacters
    jsr Field_PadToActor
@pad3:
    sep #$30
    lda z:joypadHeld+4
    sta z:padLow
    lda z:joypadHeld+5
    sta z:padHigh
    lda z:controllerCharMask+2
    beq @done
    bmi @done
    sta z:padCharacters
    jsr Field_PadToActor
@done:
    plb
    rts

; Turns one pad into the walk of the lowest character in padCharacters (actor slot 0, 1 or 2;
; padCharacters is shifted): clears aiMoveActive; nothing more while actionKind, effectState or
; moveTimer is set. Right / Left of padHigh give xSpeed $02 / $82, Down / Up give ySpeed $02 / $82
; (Right and Down win). Without B held, padLow bits 4-5 are cleared. padLow bit 7 held: stored in
; padButtons (nothing more when animId is 2), then bit 7 is dropped and, when dashGaugeFlags
; bit 0 is set, attackRecoveryTimer = (100 - agility) / 2 + 50; padLow bit 7 released with padButtons
; bit 7 still set also sets that timer. Then padButtons = padLow and the speed word is stored.
; In: padLow, padHigh, padCharacters, DB = $7E, 8-bit A and index. Out: 16-bit index (A 16-bit
; after the speeds are stored).
Field_PadToActor:
    .i8
    ldx #$00
    txy
    lda z:padHigh
    .a8
    and #.hibyte(JOY_RIGHT|JOY_LEFT)
    beq @readVertical
    ldx #$02
    and #.hibyte(JOY_RIGHT)
    bne @readVertical
    ldx #$82
@readVertical:
    lda z:padHigh
    and #.hibyte(JOY_DOWN|JOY_UP)
    beq @checkBHeld
    ldy #$02
    and #.hibyte(JOY_DOWN)
    bne @checkBHeld
    ldy #$82
@checkBHeld:
    bit z:padHigh
    bmi @pickActor
    lda #JOY_L|JOY_R
    trb z:padLow
@pickActor:
    tya
    xba
    txa
    rep #$10
    .i16
    lsr z:padCharacters
    bcs @actor0
    lsr z:padCharacters
    bcs @actor1
    ldx #$0400
    bra @applyToActor
@actor1:
    ldx #$0200
    bra @applyToActor
@actor0:
    ldx #$0000
@applyToActor:
    tay
    stz a:.loword(actors+Actor::aiMoveActive),x
    lda a:.loword(actors+Actor::actionKind),x
    ora a:.loword(actors+Actor::effectState),x
    ora a:.loword(actors+Actor::moveTimer),x
    beq @free
    rts
@free:
    lda z:padLow
    bpl @aNotHeld
    sta a:.loword(actors+Actor::padButtons),x
    lda a:.loword(actors+Actor::animId),x
    cmp #$02
    beq @done
    lda #JOY_A
    trb z:padLow
    lda a:.loword(actors+Actor::dashGaugeFlags),x
    lsr a
    bcc @storeButtons
    bcs @setRecovery
@aNotHeld:
    bit a:.loword(actors+Actor::padButtons),x
    bpl @storeFlags
@setRecovery:
    lda #$64
    sec
    sbc a:.loword(actors+Actor::agility),x
    lsr a
    clc
    adc #$32
    sta a:.loword(actors+Actor::attackRecoveryTimer),x
@storeButtons:
    lda z:padLow
@storeFlags:
    sta a:.loword(actors+Actor::padButtons),x
    rep #$20
    .a16
    tya
    sta a:.loword(actors+Actor::xSpeed),x
@done:
    rts

; Action buttons: Party_HandleDashInput, then nothing more while partyScriptControl is set. For
; each pad driving a character (controllerCharMask byte non-zero, bit 7 clear): a new press of
; controllerNewButtons bit 3 (cleared here) -> Field_TryTalk with A = the mask; else, with
; mapEntityMode bit 7, B held (joypadHeld high byte bit 7) -> Character_ChargeAttack, released ->
; Character_ReleaseCharge. Then, with mapEntityMode bit 7, actor slots 0-2 that have no
; controllerMask but aiHoldCharge set (the AI wants to charge) -> Character_ChargeAttackA8.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Field_HandleActionButtons:
    jsl Party_HandleDashInput
    lda z:partyScriptControl
    beq @controller1
    rts
@controller1:
    sep #$30
    .a8
    .i8
    lda z:controllerCharMask
    beq @controller2
    bmi @controller2
    lda #$08
    trb z:controllerNewButtons
    beq @pad1Attack
    lda z:controllerCharMask
    jsr Field_TryTalk
    bra @controller2
@pad1Attack:
    bit z:mapEntityMode
    bpl @controller2
    lda z:controllerCharMask
    bit z:joypadHeld+1
    bpl @pad1Release
    jsr Character_ChargeAttack
    bra @controller2
@pad1Release:
    jsr Character_ReleaseCharge
@controller2:
    sep #$30
    lda z:controllerCharMask+1
    beq @controller3
    bmi @controller3
    lda #$08
    trb z:controllerNewButtons+1
    beq @pad2Attack
    lda z:controllerCharMask+1
    jsr Field_TryTalk
    bra @controller3
@pad2Attack:
    bit z:mapEntityMode
    bpl @controller3
    lda z:controllerCharMask+1
    bit z:joypadHeld+3
    bpl @pad2Release
    jsr Character_ChargeAttack
    bra @controller3
@pad2Release:
    jsr Character_ReleaseCharge
@controller3:
    sep #$30
    lda z:controllerCharMask+2
    beq @aiCharge
    bmi @aiCharge
    lda #$08
    trb z:controllerNewButtons+2
    beq @pad3Attack
    lda z:controllerCharMask+2
@talkCharacter3:
    jsr Field_TryTalk
    bra @aiCharge
@pad3Attack:
    bit z:mapEntityMode
    bpl @aiCharge
    lda z:controllerCharMask+2
    bit z:joypadHeld+5
    bpl @pad3Release
    jsr Character_ChargeAttack
    bra @aiCharge
@pad3Release:
    jsr Character_ReleaseCharge
@aiCharge:
    sep #$20
    bit z:mapEntityMode
    bpl @done
    lda f:actors+Actor::controllerMask
    bne @aiSecond
    lda f:actors+Actor::aiHoldCharge
    beq @aiSecond
    lda #$01
    jsr Character_ChargeAttackA8
@aiSecond:
    lda f:actors+1*.sizeof(Actor)+Actor::controllerMask
    bne @aiThird
    lda f:actors+$200+Actor::aiHoldCharge
    beq @aiThird
    lda #$02
    jsr Character_ChargeAttackA8
@aiThird:
    lda f:actors+2*.sizeof(Actor)+Actor::controllerMask
    bne @done
    lda f:actors+$400+Actor::aiHoldCharge
    beq @done
    lda #$04
    jsr Character_ChargeAttackA8
@done:
    rts

; Interaction button of the character with bit A (1, 2, 4; actor X): Party_ClearBarrelStatus, then
; looks through object slots (from $1600 in towns, from $0A00 / $0800 with mapEntityMode bit 7 /
; objectSetupMode bit 7, down to $0600) for an idle one with spawnTypeId bit 7, a type (objectEvent+1
; & $70) of $40 (reach 8) or $50 / $60 (reach $1C), within reach (1 across the facing, 3 for left /
; right; distances in charOffsets ($50-$58) by party slot), on the same layer and height sum < 4.
; Type $60 must face the character; the others must be on the side it faces (side-flag byte bits
; 7 / 6) and, with no event running, stop and turn to face it. Then eventOtherActor = object,
; eventTriggerActor = X, both stop, and Event_TriggerFar runs objectEvent & $FFF. When nothing
; is found (or an event is running for the non-$60 types), brl Character_StartSwing with
; mapEntityMode bit 7, else rts. In: A = character bit, 8-bit A. Out: 16-bit index.
Field_TryTalk:
    rep #$10
    .i16
    sta z:talkCharacterBits
    ldx #$0000
    lsr a
    bcs @haveActor
    ldx #$0200
    lsr a
    bcs @haveActor
    ldx #$0400
@haveActor:
    phx
    jsr Party_ClearBarrelStatus
    sep #$20
    .a8
    plx
    stx z:talkActorCopy
    ldy #$1600
    bit z:mapEntityMode
    bpl @scanObjects
    ldy #$0A00
    bit z:objectSetupMode
    bpl @scanObjects
    ldy #$0800
@scanObjects:
    phb
    lda #$7E
    pha
    plb
@objectLoop:
    sep #$20
    lda a:.loword(actors+Actor::slotState),y
    bne @active
@toNextObject:
    brl @nextObject
@active:
    bmi @toNextObject
    lda a:.loword(actors+Actor::actionKind),y
    ora a:.loword(actors+Actor::effectState),y
    bne @toNextObject
    lda a:.loword(actors+Actor::spawnTypeId),y
    bpl @toNextObject
    lda a:.loword(actors+Actor::objectEvent+1),y
    sta z:talkObjectType
    and #$70
    cmp #$40
    bne @notType40
    lda #$08
    bra @setReach
@notType40:
    cmp #$50
    beq @wideReach
    cmp #$60
    bne @toNextObject
@wideReach:
    lda #$1C
@setReach:
    sta z:talkReachX
    sta z:talkReachY
    lda a:.loword(actors+Actor::facing),x
    cmp #FACING_RIGHT
    bcs @facingSide
    lda #$01
    sta z:talkReachX
    bra @pickDistance
@facingSide:
    lda #$03
    sta z:talkReachY
@pickDistance:
    cpx #$0000
    beq @distanceFrom0
    cpx #$0200
    beq @distanceFrom1
    lda a:.loword(actors+Actor::charOffsets+8),y
    sta z:talkSideFlags
    rep #$20
    .a16
    lda a:.loword(actors+Actor::charOffsets+6),y
    bra @testReach
@distanceFrom1:
    lda a:.loword(actors+Actor::charOffsets+5),y
    sta z:talkSideFlags
    rep #$20
    lda a:.loword(actors+Actor::charOffsets+3),y
    bra @testReach
@distanceFrom0:
    lda a:.loword(actors+Actor::charOffsets+2),y
    sta z:talkSideFlags
    rep #$20
    lda a:.loword(actors+Actor::charOffsets),y
@testReach:
    sep #$20
    .a8
    cmp z:talkReachX
    bcs @nextObject
    xba
    cmp z:talkReachY
    bcs @nextObject
    lda a:.loword(actors+Actor::layerFlags),x
    eor a:.loword(actors+Actor::layerFlags),y
    bmi @nextObject
    and #$03
    cmp #$03
    beq @nextObject
    lda a:.loword(actors+Actor::height),x
    clc
    adc a:.loword(actors+Actor::height),y
    cmp #$04
    bcs @nextObject
    lda z:talkObjectType
    and #$70
    cmp #$60
    bcc @testSide
    lda a:.loword(actors+Actor::facing),x
    cmp #FACING_RIGHT
    bcc @oppositeVertical
    eor #FACING_LEFT_BIT
    bra @compareFacing
@oppositeVertical:
    eor #$01
@compareFacing:
    cmp a:.loword(actors+Actor::facing),y
    bne @nextObject
    bra @trigger
@testSide:
    lda a:.loword(actors+Actor::facing),x
    beq @facingUp
    cmp #FACING_DOWN
    beq @facingDown
    cmp #FACING_RIGHT
    beq @facingRight
    bit z:talkSideFlags
    bvs @nextObject
    bvc @talk
@facingRight:
    bit z:talkSideFlags
    bvc @nextObject
    bvs @talk
@facingUp:
    bit z:talkSideFlags
    bmi @nextObject
    bpl @talk
@facingDown:
    bit z:talkSideFlags
    bmi @talk
@nextObject:
    rep #$20
    .a16
    tya
    sec
    sbc #.sizeof(Actor)
    tay
    cmp #$0600
    bcc @noneFound
    brl @objectLoop
@noneFound:
    plb
    sep #$20
    .a8
    bit z:mapEntityMode
    bmi @swing
    rts
@swing:
    lda z:talkCharacterBits
    brl Character_StartSwing
@talk:
    lda z:eventState
    bne @noneFound
    lda #$00
    sta a:.loword(actors+Actor::moveTimer),y
    sta a:.loword(actors+Actor::actionKind),y
    sta a:.loword(actors+Actor::animId),y
    lda a:.loword(actors+Actor::facing),x
    cmp #FACING_RIGHT
    bcc @turnVertical
    eor #FACING_LEFT_BIT
    bra @storeFacing
@turnVertical:
    eor #$01
@storeFacing:
    sta a:.loword(actors+Actor::facing),y
@trigger:
    rep #$20
    .a16
    sty z:eventOtherActor
    stx z:eventTriggerActor
    lda #$0000
    sta a:.loword(actors+Actor::xSpeed),x
    sta a:.loword(actors+Actor::zSpeed),x
    sta a:.loword(actors+Actor::xSpeed),y
    sta a:.loword(actors+Actor::zSpeed),y
    lda a:.loword(actors+Actor::objectEvent),y
    and #$0FFF
    jsl Event_TriggerFar
    plb
    rts
