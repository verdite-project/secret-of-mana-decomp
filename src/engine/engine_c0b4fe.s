; engine/engine_c0b4fe.s
; C0:B4FE-C0:C524  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Field_UpdateMapChange, Field_ApplyPads, Field_QueueActorSound
.export Field_QueueControlledActorSound, Field_RequestWorldMapLanding, Map_Load
.export Field_ClearDirectPage, Oam_HideUnused, Oam_BeginFrame, Controller_SwitchCharacter
.export Controller_ToggleCharacterFar, Controller_ToggleCharacter, Trigger_SetupForMap
.export Field_OpenRingMenu, Field_ShiftPartyAndPanCamera, Map_ReloadTileGraphics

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
    eor #$10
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
    beq @shakeYLarge
    lda z:frameCounter
    and #$01
    asl a
    sta z:shakeOffsetY
@shakeYLarge:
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
    beq @shakeXLarge
    lda z:frameCounter
    and #$01
    asl a
    sta z:shakeOffsetX
@shakeXLarge:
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
    lda #$02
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
    lda f:$C80000,x
    sta z:triggerEventWord
    plx
    bra @runTrigger
@nextActor:
    rep #$20
    txa
    sec
    sbc #$0200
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
    and #$01
    bne @clearPads
    lda z:mapChangeFlags
    and #$04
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
; padCharacters is shifted): clears actor byte $67; nothing more while actionKind, effectState or
; moveTimer is set. Right / Left of padHigh give xSpeed $02 / $82, Down / Up give ySpeed $02 / $82
; (Right and Down win). Without B held, padLow bits 4-5 are cleared. padLow bit 7 held: stored in
; actor byte $1D (nothing more when animId is 2), then bit 7 is dropped and, when actor byte $63
; bit 0 is set, attackRecoveryTimer = (100 - agility) / 2 + 50; padLow bit 7 released with byte $1D
; bit 7 still set also sets that timer. Then byte $1D = padLow and the speed word is stored.
; In: padLow, padHigh, padCharacters, DB = $7E, 8-bit A and index. Out: 16-bit index (A 16-bit
; after the speeds are stored).
Field_PadToActor:
    .i8
    ldx #$00
    txy
    lda z:padHigh
    .a8
    and #$03
    beq @readVertical
    ldx #$02
    and #$01
    bne @readVertical
    ldx #$82
@readVertical:
    lda z:padHigh
    and #$0C
    beq @checkBHeld
    ldy #$02
    and #$04
    bne @checkBHeld
    ldy #$82
@checkBHeld:
    bit z:padHigh
    bmi @pickActor
    lda #$30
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
    stz a:.loword(actors+103),x
    lda a:.loword(actors+Actor::actionKind),x
    ora a:.loword(actors+Actor::effectState),x
    ora a:.loword(actors+Actor::moveTimer),x
    beq @free
    rts
@free:
    lda z:padLow
    bpl @aNotHeld
    sta a:.loword(actors+29),x
    lda a:.loword(actors+Actor::animId),x
    cmp #$02
    beq @done
    lda #$80
    trb z:padLow
    lda a:.loword(actors+99),x
    lsr a
    bcc @storeButtons
    bcs @setRecovery
@aNotHeld:
    bit a:.loword(actors+29),x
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
    sta a:.loword(actors+29),x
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
; controllerMask but actor byte $85 set (the AI wants to charge) -> Character_ChargeAttackA8.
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
; objectSetupMode bit 7, down to $0600) for an idle one with actor byte $3D bit 7, a type (byte $3F
; & $70) of $40 (reach 8) or $50 / $60 (reach $1C), within reach (1 across the facing, 3 for left /
; right; distances in object bytes $50-$58 by party slot), on the same layer and height sum < 4.
; Type $60 must face the character; the others must be on the side it faces (side-flag byte bits
; 7 / 6) and, with no event running, stop and turn to face it. Then eventOtherActor = object,
; eventTriggerActor = X, both stop, and Event_TriggerFar runs object word $3E & $FFF. When nothing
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
    lda a:.loword(actors+61),y
    bpl @toNextObject
    lda a:.loword(actors+63),y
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
    cmp #$02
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
    lda a:.loword(actors+88),y
    sta z:talkSideFlags
    rep #$20
    .a16
    lda a:.loword(actors+86),y
    bra @testReach
@distanceFrom1:
    lda a:.loword(actors+85),y
    sta z:talkSideFlags
    rep #$20
    lda a:.loword(actors+83),y
    bra @testReach
@distanceFrom0:
    lda a:.loword(actors+82),y
    sta z:talkSideFlags
    rep #$20
    lda a:.loword(actors+80),y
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
    cmp #$02
    bcc @oppositeVertical
    eor #$80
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
    cmp #$01
    beq @facingDown
    cmp #$02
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
    sbc #$0200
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
    cmp #$02
    bcc @turnVertical
    eor #$80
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
    lda a:.loword(actors+62),y
    and #$0FFF
    jsl Event_TriggerFar
    plb
    rts

; mapChangeState bit 5 (a door walk, modes 1-4): when moveTimer of eventTriggerActor has run out,
; clears mapChangeState and doorWalkMode. In: D = 0. Out: index 16-bit.
Door_FinishWalk:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda f:actors+Actor::moveTimer,x
    bne @walking
    stz z:mapChangeState
    stz z:doorWalkMode
@walking:
    rts

; Door transition by doorMode & DOOR_MODE_MASK, for eventTriggerActor (X):
; 0: doorMode |= DOOR_MODE_RESTART and jmp Fade_Out (the map change runs once the fade ends).
; Other modes set eventGatherPending ($80; $40 from mode 5 up).
; 1-4: doorWalkMode = mode, mapChangeState |= MAP_STATE_DOOR_WALK (Door_FinishWalk); moveTimer of X
; = $20 and all three party actors walk up / down / right / left; an actor already off screen
; (displayFlags bit 7, screen x or y >= $100) fades at once instead.
; 5-$0A: Door_QueueModeSound, the party walks up (ySpeed $82, moveTimer of X = $10), doorMode low
; bits = DOOR_MODE_RESTART, Fade_Out, then brl Door_ReplaceTilesAbove with the pattern from
; Door_QueueModeSound.
; $0B-$1D: doorWalkMode = mode, moveTimer of X = $18, doorMode low bits = DOOR_MODE_RESTART, the party
; walks up, down, down-left, up-right, down-right ($0B-$0F) or up-left, then jmp Fade_OutFast.
; DOOR_MODE_WAIT: waits for moveTimer of X, then as 0. (DOOR_MODE_RESTART is handled by
; Field_UpdateMapChange.) In: D = 0. Out: A 8-bit, index 16-bit.
Door_StartTransition:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda z:doorMode
    and #DOOR_MODE_MASK
    bne @notFade
@fadeNow:
    sep #$20
    lda z:doorMode
    ora #DOOR_MODE_RESTART
    sta z:doorMode
    jmp Fade_Out
@notFade:
    pha
    lda #$80
    sta z:eventGatherPending
    pla
    cmp #DOOR_MODE_WAIT
    bne @notWait
    lda f:actors+Actor::moveTimer,x
    beq @fadeNow
    rts
@notWait:
    cmp #DOOR_MODE_TILES_FIRST
    bcs @notWalk
    sta z:doorWalkMode
    dec a
    sta z:doorWalkDirection
    lda #MAP_STATE_DOOR_WALK
    tsb z:mapChangeState
    lda f:actors+Actor::displayFlags,x
    bmi @offScreen
    rep #$20
    .a16
    lda f:actors+Actor::screenX,x
    cmp #$0100
    bcs @offScreen
    lda f:actors+Actor::screenY,x
    cmp #$0100
    bcc @setWalk
@offScreen:
    sep #$20
    .a8
    lda #$20
    sta f:actors+Actor::moveTimer,x
    bra @fadeNow
@setWalk:
    sep #$20
    ldy #$8200
    lda z:doorWalkDirection
    beq @startWalk
    ldy #$0200
    dec a
    beq @startWalk
    ldy #$0002
    dec a
    beq @startWalk
    ldy #$0082
@startWalk:
    lda #$20
    sta f:actors+Actor::moveTimer,x
    rep #$20
    .a16
    tya
    sta f:actors+Actor::xSpeed
    sta f:actors+1*.sizeof(Actor)+Actor::xSpeed
    sta f:actors+2*.sizeof(Actor)+Actor::xSpeed
    rts
@notWalk:
    lsr z:eventGatherPending
    .a8
    cmp #DOOR_MODE_DIAGONAL_FIRST
    bcs @diagonalWalk
    jsr Door_QueueModeSound
    xba
    pha
    lda #$82
    sta f:actors+Actor::ySpeed
    sta f:actors+1*.sizeof(Actor)+Actor::ySpeed
    sta f:actors+2*.sizeof(Actor)+Actor::ySpeed
    lda #$00
    sta f:actors+Actor::xSpeed
    sta f:actors+1*.sizeof(Actor)+Actor::xSpeed
    sta f:actors+2*.sizeof(Actor)+Actor::xSpeed
    lda #$10
    sta f:actors+Actor::moveTimer,x
    lda z:doorMode
    and #$FF^DOOR_MODE_MASK
    ora #DOOR_MODE_RESTART
    sta z:doorMode
    phx
    jsr Fade_Out
    plx
    pla
    brl Door_ReplaceTilesAbove
    .byte $60
@diagonalWalk:
    sta z:doorWalkMode
    pha
    lda #$18
    sta f:actors+Actor::moveTimer,x
    lda z:doorMode
    and #$FF^DOOR_MODE_MASK
    ora #DOOR_MODE_RESTART
    sta z:doorMode
    pla
    ldy #$8200
    cmp #$0B
    beq @setSpeeds
    ldy #$0200
    cmp #$0C
    beq @setSpeeds
    ldy #$0282
    cmp #$0D
    beq @setSpeeds
    ldy #$8202
    cmp #$0E
    beq @setSpeeds
    ldy #$0202
    cmp #$0F
    beq @setSpeeds
    ldy #$8282
@setSpeeds:
    rep #$20
    .a16
    tya
    sta f:actors+Actor::xSpeed
    sta f:actors+1*.sizeof(Actor)+Actor::xSpeed
    sta f:actors+2*.sizeof(Actor)+Actor::xSpeed
    jmp Fade_OutFast

; Door modes 5-$0A: queues sound $E8, $E9, $EA, $EB, $EB, $EC for actor X (other modes
; $EC) and returns B (high byte of A) = tile pattern for Door_ReplaceTilesAbove (0, 1, 2,
; 3, 0, 1). In: A = doorMode & $1F, 8-bit A, X = actor. Ends in Field_QueueActorSound.
Door_QueueModeSound:
    .a8
    cmp #$05
    beq @mode5
    cmp #$06
    beq @mode6
    cmp #$07
    beq @mode7
    cmp #$08
    beq @mode8
    cmp #$09
    beq @mode9
    lda #$01
    xba
    lda #$EC
    bra Field_QueueActorSound
@mode9:
    lda #$00
    xba
    lda #$EB
    bra Field_QueueActorSound
@mode8:
    lda #$03
    xba
    lda #$EB
    bra Field_QueueActorSound
@mode7:
    lda #$02
    xba
    lda #$EA
    bra Field_QueueActorSound
@mode6:
    lda #$01
    xba
    lda #$E9
    bra Field_QueueActorSound
@mode5:
    lda #$00
    xba
    lda #$E8

; Queues sound A in queuedSound with soundPan from the screen x of actor X (the high nibble of the
; low byte, in both nibbles; soundPanNibble keeps it). In: 8-bit A, X = actor offset. B is
; preserved; returns with rts.
Field_QueueActorSound:
    sta z:queuedSound
    lda f:actors+Actor::screenX,x
    .a8
    and #$F0
    sta a:soundPanNibble
    lsr a
    lsr a
    lsr a
    lsr a
    ora a:soundPanNibble
    sta a:soundPan
    rts

; Field_QueueActorSound, but only when actor X is driven by a controller
; (controllerMask >= 1). In: A = sound, 8-bit A.
Field_QueueControlledActorSound:
    pha
    lda f:actors+Actor::controllerMask,x
    .a8
    cmp #$01
    pla
    bcs Field_QueueActorSound
    rts

; Writes metatile $B2 (and / or $B6 one cell right) into the layer map (bank $7F, rows of $80 bytes)
; in the cell above actor X and $B3 / $B7 into the actor's own cell (layer 2 when layerFlags bit 7),
; then queues the row for redrawing (pendingRowFlags $41 / $C0, pendingRowOffset = actor y - camera y
; of that layer, wrapped, - 2). Pattern A: 0 = $B2/$B3, 1 = $B6/$B7, 2 = both side by side, 3 = both,
; one cell left. In: A = pattern, X = actor, 8-bit A, 16-bit index. DB = $7E inside, restored.
Door_ReplaceTilesAbove:
    phb
    pha
    .a8
    lda #$7E
    pha
    plb
    lda #$7F
    sta z:doorCellPtr+2
    lda #$41
    sta z:pendingRowFlags
    lda a:.loword(actors+Actor::layerFlags),x
    .i16
    ldy #$0000
    asl a
    bcc @setLayerBase
    lda #$C0
    sta z:pendingRowFlags
    ldy #$4000
@setLayerBase:
    sty z:doorLayerBase
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),x
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:doorColumn
    lda a:.loword(actors+Actor::yPos),x
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:doorColumn
    clc
    adc z:doorLayerBase
    sec
    sbc #$0080
    sta z:doorCellPtr
    sep #$20
    .a8
    pla
    beq @firstPairOnly
    dec a
    beq @secondPairOnly
    dec a
    beq @bothPairs
    ldy z:doorCellPtr
    dey
    sty z:doorCellPtr
@bothPairs:
    ldy #$0001
    lda #$B2
    sta [doorCellPtr]
    lda #$B6
    sta [doorCellPtr],y
    ldy #$0080
    lda #$B3
    sta [doorCellPtr],y
    iny
    lda #$B7
    bra @storeLowerTile
@secondPairOnly:
    lda #$B6
    sta [doorCellPtr]
    ldy #$0080
    lda #$B7
    bra @storeLowerTile
@firstPairOnly:
    lda #$B2
    sta [doorCellPtr]
    ldy #$0080
    lda #$B3
@storeLowerTile:
    sta [doorCellPtr],y
    lda z:pendingRowFlags
    asl a
    rep #$20
    .a16
    lda a:.loword(actors+Actor::yPos),x
    bcc @layer1Row
    sec
    sbc z:cameraY2
    bcs @storeRowOffset
    adc z:layer2PixelHeight
    bra @storeRowOffset
@layer1Row:
    sec
    sbc z:cameraY1
    bcs @storeRowOffset
    adc z:layer1PixelHeight
@storeRowOffset:
    sep #$20
    .a8
    sec
    sbc #$02
    sta z:pendingRowOffset
    plb
    rts

; An actor stepped on a tile with attribute bit 4 (returnTileFlag, set by Party_MoveWithCollision):
; stops the three party actors, clears zSpeed of X, eventTriggerActor = X (when no event runs),
; Camera_RestoreBackup (mapId and camera from the backup at 7E:CE00), doorMode = $A0,
; mapChangeState = MAP_STATE_DOOR, mapChangeFlags = MAP_CHANGE_KEEP_CAMERA: the saved map is loaded
; again with the saved camera. In: X = actor offset, 16-bit index. Out: 8-bit A; rts.
Field_ReturnToSavedMap:
    rep #$20
    .a16
    lda #$0000
    sta f:actors+Actor::xSpeed
    sta f:actors+1*.sizeof(Actor)+Actor::xSpeed
    sta f:actors+2*.sizeof(Actor)+Actor::xSpeed
    sta f:actors+Actor::zSpeed,x
    sep #$20
    .a8
    lda z:eventState
    bne @restoreCamera
    stx z:eventTriggerActor
@restoreCamera:
    jsl Camera_RestoreBackup
    sep #$20
    lda #$A0
    sta z:doorMode
    lda #MAP_STATE_DOOR
    sta z:mapChangeState
    lda #MAP_CHANGE_KEEP_CAMERA
    sta z:mapChangeFlags
@return:
    rts

; Fade_OutFast, then mapChangeState = MAP_STATE_FLIGHT | MAP_STATE_FLIGHT_LANDING ($81):
; Field_UpdateMapChange then enters the world map in a landing spin (flightSpin $80) at the
; flightX/flightY the caller set (spot triggers $0D00+, Event_OpSystem 3/4). It does not load a
; field map. 16-bit A on entry, 8-bit A out; returns with rtl.
Field_RequestWorldMapLanding:
    jsr Fade_OutFast
    sep #$20
    .a8
    lda #MAP_STATE_FLIGHT|MAP_STATE_FLIGHT_LANDING
    sta z:mapChangeState
    rtl

; Loads map mapId: Map_InstallInterruptVectors, Map_LoadHeader, Map_BuildLayers,
; Map_ApplyDisplaySettingsFar, Map_SetBgRegistersFar, Map_ApplyScrollPresetFar, Party_InitForMap,
; Entity_LoadList, Hud_RebuildFar, Oam_Clear (oamUsedEnd = $200), Fade_Start (X = $0F00, Y = $0101),
; Field_InitDialogueWindowHdma; then dialogueRequests = 0, flightMode bits 0-3 cleared, BG1 scroll
; registers from bg1ScrollX/Y (low byte, high 0), bg3SceneState = mapChangeFlags &
; MAP_CHANGE_BG3_SCENE, IRQ position H $B8 / V $C4, SplitScreen_Setup when lastDoor is 0, and
; Stub_Combat_ClearTransientState.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts (8-bit A and index).
Map_Load:
    jsr Map_InstallInterruptVectors
    jsr Map_LoadHeader
    jsr Map_BuildLayers
    jsl Map_ApplyDisplaySettingsFar
    jsl Map_SetBgRegistersFar
    jsl Map_ApplyScrollPresetFar
    jsl Party_InitForMap
    jsr Entity_LoadList
    jsl Hud_RebuildFar
    jsr Oam_Clear
    rep #$10
    .i16
    ldx #$0200
    stx a:oamUsedEnd
    ldx #$0F00
    ldy #$0101
    jsr Fade_Start
    jsl Field_InitDialogueWindowHdma
    sep #$20
    .a8
    stz a:dialogueRequests
    sep #$30
    .i8
    lda #$0F
    trb z:flightMode
    lda z:bg1ScrollX
    sta a:BG1HOFS
    stz a:BG1HOFS
    lda z:bg1ScrollY
    sta a:BG1VOFS
    stz a:BG1VOFS
    lda z:mapChangeFlags
    and #MAP_CHANGE_BG3_SCENE
    sta z:bg3SceneState
    lda #$B8
    sta a:HTIMEL
    stz a:HTIMEH
    lda #$C4
    sta a:VTIMEL
    stz a:VTIMEH
    lda a:lastDoor
    ora a:lastDoor+1
    bne @skipSplitScreen
    jsl SplitScreen_Setup
@skipSplitScreen:
    jsl Stub_Combat_ClearTransientState
    rts

; Copies the 8 bytes at Field_NmiTrampoline (the NMI and IRQ jml, Field_IrqTrampoline second) to
; nmiVector.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts (8-bit A and index).
Map_InstallInterruptVectors:
    sep #$30
    .a8
    .i8
    ldx #$07
@copyLoop:
    lda a:.loword(Field_NmiTrampoline),x
    sta a:nmiVector,x
    dex
    bpl @copyLoop
    rts

; Data: jml Field_Nmi, copied to $0100.
Field_NmiTrampoline:
    .byte $5C
    .faraddr Field_Nmi

; Data: jml Field_Irq, copied to $0104.
Field_IrqTrampoline:
    .byte $5C
    .faraddr Field_Irq

; Clears direct page $02-$CF (words, from $CE down).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts (16-bit A).
Field_ClearDirectPage:
    sep #$30
    .a8
    .i8
    ldx #$CE
    rep #$20
    .a16
    lda #$0000
@clearLoop:
    sta z:lowDirectPage,x
    dex
    dex
    bne @clearLoop
    rts

; Moves the OAM entries from oamIndex up to last frame's end (oamUsedEnd; at most entry $1FC, and
; always one) off screen (x $FF, y $E0), then oamUsedEnd = oamIndex.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts.
Oam_HideUnused:
    rep #$30
    .a16
    .i16
    ldx z:oamIndex
    lda #$E0FF
@hideLoop:
    cpx a:oamUsedEnd
    bcs @last
    sta a:oamBuffer,x
    inx
    inx
    inx
    inx
    cpx #$01FC
    bcc @hideLoop
@last:
    sta a:oamBuffer,x
    lda z:oamIndex
    sta a:oamUsedEnd
    rts

; Starts the frame's sprite list: oamIndex = 0, oamHighBit = 1, oamHighIndex = 0, clears the
; high table (oamBuffer + $200 - $21F), and runs Fx_UpdateFieldEffectFar when event flag $F7 is set.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts (8-bit A).
Oam_BeginFrame:
    rep #$30
    .a16
    .i16
    lda #$0001
    sta z:oamHighBit
    stz z:oamHighIndex
    stz z:oamIndex
    stz z:oamIndex+1
    ldx #$0200
@clearHighLoop:
    stz a:oamBuffer,x
    inx
    inx
    cpx #$0220
    bcc @clearHighLoop
    sep #$20
    .a8
    lda f:eventFlags+247
    beq @done
    jsl Fx_UpdateFieldEffectFar
@done:
    rts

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
; controllerMask = controller bit (1, 2, 4), actor byte $13 = 0; the old actor (switchFromActor)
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
    and #$C160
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
    sta a:.loword(actors+19),x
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

; Far entry of Controller_ToggleCharacter (DB = 0). Called from Joy_ReadHardware (multitap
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
; controllerNewButtons cleared, actor controllerMask = controller bit (1, 2, 4) and byte $13 = 0,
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
    and #$41
    bne @hold
    lda a:.loword(actors+Actor::status),x
    and #$60
    bne @hold
    lda z:takeControllerBit
    sta a:.loword(actors+Actor::controllerMask),x
    stz a:.loword(actors+19),x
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
    and #$03
    cmp #$03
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
    lda f:$C80000,x
    and #$0FFF
    jsl Event_TriggerFar
    rts

; Opens the ring menu for actor Y (nothing while it has actionKind / effectState):
; eventTriggerActor = Y, waits a frame, RingMenu_ScrollCamera (carry clear),
; Oam_RedrawObjectsForMenu, Menu_CallAndApply (X / Y as on entry), Oam_Clear, then scrolls back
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
    jsl Menu_CallAndApply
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
    lda #$02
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

; Only when lastDoor = $80FF: puts the party $400 pixels left of actor slot 0 (Party_WrapX), then
; scrolls the camera after them in 128 frames of -8 pixels (cameraStepX = $88, sign and magnitude),
; redrawing strips and sprites and waiting for the NMI each frame, with hideTimer of the three
; party actors set to 8. Jumped to by Field_UpdateBg3Scene when the scene reaches its shown
; scroll with bg3SceneState below 2.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts (8-bit A and index).
Field_ShiftPartyAndPanCamera:
    sep #$20
    .a8
    lda a:lastDoor+1
    eor #$80
    bne @return
    lda a:lastDoor
    cmp #$FF
    beq @shift
@return:
    rts
@shift:
    jsl Party_WrapX
    sep #$20
    lda #$80
    sta z:panFramesLeft
@panLoop:
    lda #$88
    sta z:cameraStepX
    stz z:cameraStepY
    jsr Camera_Move
    jsr Map_UpdateScrollRequests
    jsr Oam_BeginFrame
    jsr Object_DrawAll
    jsr Oam_HideUnused
    sep #$20
    lda #$08
    sta f:actors+Actor::hideTimer
    sta f:actors+1*.sizeof(Actor)+Actor::hideTimer
    sta f:actors+2*.sizeof(Actor)+Actor::hideTimer
    lda #NMI_REQUEST_FRAME
    sta z:nmiRequest
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi
    dec z:panFramesLeft
    bne @panLoop
    sep #$30
    .i8
    rts

; Field NMI (through nmiVector). INIDISP forced blank, HDMA off; BGMODE/TM from bgModeShadow/tmShadow
; when bit 2 of bgModeShadow. CGRAM DMA of 512 bytes from 7E:0600 (7E:BE00 with paletteAltSource)
; when dialogueRequests bit 5, when lastDoor is set and hdmaenShadow had bits 0-1 (cleared, after
; Field_NmiRestoreBgPalette), or when nmiRequest & 5; OAM DMA ($220 bytes from oamBuffer) when
; nmiRequest & 9; with bit 0: frameCounter++, Map_UploadTilemapStrips, Field_NmiUploadHudAndTiles,
; Sprite_StreamTiles, Field_NmiSetScroll; then Field_NmiDialogueWindow, HDMAEN = hdmaenShadow,
; INIDISP = brightness, nmiRequest = 0. Saves and restores A, X, Y, D, DB.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rti.
Field_Nmi:
    rep #$30
    .a16
    .i16
    pha
    phx
    phy
    phd
    phb
    lda #$0000
    tcd
    sep #$20
    .a8
    pha
    plb
    lda a:RDNMI
    lda #$8F
    sta a:INIDISP
    stz a:HDMAEN
    lda z:bgModeShadow
    bit #$04
    beq @paletteChoice
    sta a:BGMODE
    lda z:tmShadow
    sta a:TM
@paletteChoice:
    lda a:dialogueRequests
    bit #$20
    bne @uploadPalette
    lda a:lastDoor
    ora a:lastDoor+1
    beq @checkPaletteRequest
    lda #$03
    trb z:hdmaenShadow
    beq @checkPaletteRequest
    jsr Field_NmiRestoreBgPalette
    bra @uploadPalette
@checkPaletteRequest:
    lda z:nmiRequest
    bit #NMI_REQUEST_FRAME|NMI_REQUEST_PALETTE
    beq @checkOam
@uploadPalette:
    lda #$00
    sta a:CGADD
    ldx #$0600
    lda z:paletteAltSource
    beq @setPaletteSource
    ldx #$BE00
@setPaletteSource:
    stx a:A1TL7
    ldx #$2200
    stx a:DMAP7
    lda #$7E
    sta a:A1B7
    ldx #$0200
    stx a:DASL7
    lda #$80
    sta a:MDMAEN
@checkOam:
    lda #NMI_REQUEST_FRAME|NMI_REQUEST_OAM
    bit z:nmiRequest
    beq @checkFrame
    ldx #$0000
    stx a:OAMADDL
    ldx #$0800
    stx a:A1TL7
    ldx #$0400
    stx a:DMAP7
    stz a:A1B7
    ldx #$0220
    stx a:DASL7
    lda #$80
    sta a:MDMAEN
@checkFrame:
    lda #NMI_REQUEST_FRAME
    bit z:nmiRequest
    beq @dialogueWindow
    rep #$20
    .a16
    inc z:frameCounter
    jsr Map_UploadTilemapStrips
    jsr Field_NmiUploadHudAndTiles
    jsl Sprite_StreamTiles
    jsr Field_NmiSetScroll
@dialogueWindow:
    jsr Field_NmiDialogueWindow
    sep #$20
    .a8
    lda z:hdmaenShadow
    sta a:HDMAEN
    lda z:brightness
    sta a:INIDISP
    lda #$FF
    trb z:nmiRequest
    rep #$30
    .a16
    plb
    pld
    ply
    plx
    pla
    rti

; Writes the BG1-BG3 scroll registers: BG1 from bg1ScrollX/Y with bit 1 of shakeOffsetX/Y XORed into
; the low byte; BG2 from bg2ScrollX/Y, with bit 2 of shakeOffsetX/Y (as 2) XORed in when
; layer2Present; BG3 from bg3ScrollX/Y. Vertical high bytes of BG2 and BG3 are 0.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts (8-bit A).
Field_NmiSetScroll:
    sep #$20
    .a8
    lda z:shakeOffsetX
    and #$02
    eor z:bg1ScrollX
    sta a:BG1HOFS
    lda z:bg1ScrollX+1
    sta a:BG1HOFS
    lda z:shakeOffsetY
    and #$02
    eor z:bg1ScrollY
    sta a:BG1VOFS
    lda z:bg1ScrollY+1
    sta a:BG1VOFS
    lda z:layer2Present
    bne @layer2Shake
    lda z:bg2ScrollX
    sta a:BG2HOFS
    lda z:bg2ScrollX+1
    sta a:BG2HOFS
    lda z:bg2ScrollY
    bra @storeBg2V
@layer2Shake:
    lda z:shakeOffsetX
    and #$04
    lsr a
    eor z:bg2ScrollX
    sta a:BG2HOFS
    lda z:bg2ScrollX+1
    sta a:BG2HOFS
    lda z:shakeOffsetY
    and #$04
    lsr a
    eor z:bg2ScrollY
@storeBg2V:
    sta a:BG2VOFS
    stz a:BG2VOFS
    lda z:bg3ScrollX
    sta a:BG3HOFS
    lda z:bg3ScrollX+1
    sta a:BG3HOFS
    lda z:bg3ScrollY
    sta a:BG3VOFS
    stz a:BG3VOFS
    rts

; Field IRQ (through the second jml of nmiVector): at the IRQ line switches to BGMODE 9 (mode 1, BG3
; priority) and TM = $14 (BG3 and sprites), for the HUD band.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rti.
Field_Irq:
    sep #$20
    .a8
    phb
    pha
    lda #$00
    pha
    plb
    lda a:TIMEUP
    lda #$09
    sta a:BGMODE
    lda #$14
    sta a:TM
    pla
    plb
    rti

; Dialogue VRAM request (dialogueRequests bit 2: Stub_Dialogue_UploadVram); then, while the box is
; open (bit 5) on a map with lastDoor set and HDMA channels 0-1 still off, sets them up: channel 0
; writes CGADD from table 00:05DB, channel 1 writes CGDATA twice per line indirectly (table 00:05D0,
; data bank $7E) - per-line colour changes for the box - and sets hdmaenShadow bits 0-1.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Field_NmiDialogueWindow:
    sep #$20
    .a8
    lda #$04
    bit a:dialogueRequests
    beq @checkWindow
    jsl Stub_Dialogue_UploadVram
@checkWindow:
    sep #$20
    lda a:dialogueRequests
    and #$20
    bne @windowOpen
@return:
    rts
@windowOpen:
    lda z:hdmaenShadow
    and #$03
    bne @return
    rep #$20
    .a16
    lda a:lastDoor
    beq @return
    lda #$05D0
    sta a:A1TL1
    lda #$05DB
    sta a:A1TL0
    sta a:A2AL0
    lda #$2242
    sta a:DMAP1
    lda #$2100
    sta a:DMAP0
    sep #$20
    .a8
    stz a:A1B0
    stz a:A1B1
    lda #$7E
    sta a:DASB1
    lda #$03
    tsb z:hdmaenShadow
    rts

; NMI uploads: for each HUD record with byte 5 set, seven tile bytes (record bytes 6, 7, 0-4) to the
; VRAM low bytes at $5Bxx; with bg3SceneState, the BG3 picture column ($18 bytes from 7F:FF00, built
; by Field_DrawBg3SceneColumn) to bg3SceneVram; with tileAnimFlags bit 7 (cleared), $80 bytes from
; bank $DC tileAnimSource to tileAnimVram; with tileAnim2Count bit 7 (cleared), each pending record
; of tileAnim2Records (7F:8200, $10 bytes each): modes 2-3 two VRAM words, $0A/$0B/$0D four words
; (tileAnim2WordUploads), modes 0-1 / 6-7 $20 bytes and the other modes $40 bytes by DMA from
; bank $7F. uploadPending is not cleared here.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts (8-bit A and index).
Field_NmiUploadHudAndTiles:
    rep #$10
    .i16
    sep #$20
    .a8
    lda #$5B
    xba
    stz a:VMAIN
    lda a:hudCharacters+5
    beq @record2
    tax
    stx a:VMADDL
    lda a:hudCharacters+6
    sta a:VMDATAL
    lda a:hudCharacters+7
    sta a:VMDATAL
    lda a:hudCharacters
    sta a:VMDATAL
    lda a:hudCharacters+1
    sta a:VMDATAL
    lda a:hudCharacters+2
    sta a:VMDATAL
    lda a:hudCharacters+3
    sta a:VMDATAL
    lda a:hudCharacters+4
    sta a:VMDATAL
@record2:
    lda a:hudCharacters+21
    beq @record3
    tax
    stx a:VMADDL
    lda a:hudCharacters+22
    sta a:VMDATAL
    lda a:hudCharacters+23
    sta a:VMDATAL
    lda a:hudCharacters+16
    sta a:VMDATAL
    lda a:hudCharacters+17
    sta a:VMDATAL
    lda a:hudCharacters+18
    sta a:VMDATAL
    lda a:hudCharacters+19
    sta a:VMDATAL
    lda a:hudCharacters+20
    sta a:VMDATAL
@record3:
    lda a:hudCharacters+37
    beq @bg3Column
    tax
    stx a:VMADDL
    lda a:hudCharacters+38
    sta a:VMDATAL
    lda a:hudCharacters+39
    sta a:VMDATAL
    lda a:hudCharacters+32
    sta a:VMDATAL
    lda a:hudCharacters+33
    sta a:VMDATAL
    lda a:hudCharacters+34
    sta a:VMDATAL
    lda a:hudCharacters+35
    sta a:VMDATAL
    lda a:hudCharacters+36
    sta a:VMDATAL
@bg3Column:
    lda z:bg3SceneState
    beq @animTiles
    lda #$81
    sta a:VMAIN
    ldx #$1801
    stx a:DMAP7
    lda #$7F
    sta a:A1B7
    ldx #$FF00
    stx a:A1TL7
    ldx z:bg3SceneVram
    stx a:VMADDL
    lda #$18
    sta a:DASL7
    lda #$80
    sta a:MDMAEN
@animTiles:
    sep #$30
    .i8
    lda z:tileAnimFlags
    bpl @animList2
    and #$7F
    sta z:tileAnimFlags
    rep #$20
    .a16
    ldx #$80
    stx a:VMAIN
    lda z:tileAnimSource
    beq @animList2
    sta a:A1TL7
    ldx #$DC
    stx a:A1B7
    lda z:tileAnimVram
    sta a:VMADDL
    lda #$0080
    sta a:DASL7
    lda #$1801
    sta a:DMAP7
    ldx #$80
    stx a:MDMAEN
@animList2:
    sep #$30
    .a8
    lda z:tileAnim2Count
    bmi @uploadList2
    rts
@uploadList2:
    and #$0F
    sta z:tileAnim2Count
    tay
    lda #$01
    sta a:DMAP7
    lda #$18
    sta a:BBAD7
    lda #$7F
    sta a:A1B7
    lda #$80
    sta a:VMAIN
    ldx #$00
@recordLoop:
    lda f:tileAnim2Records+TileAnim2Record::uploadPending,x
    bne @uploadRecord
@nextRecord:
    txa
    clc
    adc #$10
    tax
    dey
    bne @recordLoop
    rts
@uploadRecord:
    lda f:tileAnim2Records+TileAnim2Record::mode,x
    cmp #$08
    bcs @modeAbove7
    cmp #$02
    bcc @notWordMode
    cmp #$04
    bcs @notWordMode
    rep #$20
    .a16
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::vram0,x
    sta a:VMADDL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::data0,x
    sta a:VMDATAL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::vram1,x
    sta a:VMADDL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::data1,x
    sta a:VMDATAL
    sep #$20
    .a8
    bra @nextRecord
@notWordMode:
    cmp #$04
    beq @upload64
    cmp #$05
    beq @upload64
    rep #$20
    .a16
    lda f:tileAnim2Records+TileAnim2Record::uploadVram,x
    sta a:VMADDL
    lda f:tileAnim2Records+TileAnim2Record::uploadSource,x
    sta a:A1TL7
    lda #$0020
    sta a:DASL7
    sep #$20
    .a8
    lda #$80
    sta a:MDMAEN
    bra @nextRecord
@modeAbove7:
    cmp #$0A
    beq @fourWords
    cmp #$0B
    beq @fourWords
    cmp #$0D
    beq @fourWords
@upload64:
    rep #$20
    .a16
    lda f:tileAnim2Records+TileAnim2Record::uploadSource,x
    sta a:A1TL7
    lda f:tileAnim2Records+TileAnim2Record::uploadVram,x
    sta a:VMADDL
    lda #$0040
    sta a:DASL7
    sep #$20
    .a8
    lda #$80
    sta a:MDMAEN
    jmp @nextRecord
@fourWords:
    rep #$20
    .a16
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::vram0,x
    sta a:VMADDL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::data0,x
    sta a:VMDATAL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::vram1,x
    sta a:VMADDL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::data1,x
    sta a:VMDATAL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::vram2,x
    sta a:VMADDL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::data2,x
    sta a:VMDATAL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::vram3,x
    sta a:VMADDL
    lda f:tileAnim2WordUploads+TileAnim2WordUpload::data3,x
    sta a:VMDATAL
    sep #$20
    .a8
    jmp @nextRecord

; Restores BG colours 1-7 of bgPaletteShadow from bgPaletteCopy (DB = $7E inside, restored).
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Field_NmiRestoreBgPalette:
    phb
    .a8
    lda #$7E
    pha
    plb
    ldx a:.loword(bgPaletteCopy+2)
    stx a:bgPaletteShadow+2
    ldx a:.loword(bgPaletteCopy+4)
    stx a:bgPaletteShadow+4
    ldx a:.loword(bgPaletteCopy+6)
    stx a:bgPaletteShadow+6
    ldx a:.loword(bgPaletteCopy+8)
    stx a:bgPaletteShadow+8
    ldx a:.loword(bgPaletteCopy+10)
    stx a:bgPaletteShadow+10
    ldx a:.loword(bgPaletteCopy+12)
    stx a:bgPaletteShadow+12
    ldx a:.loword(bgPaletteCopy+14)
    stx a:bgPaletteShadow+14
    plb
    rts

; Handler of map header byte 3 (empty).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Map_HeaderByte3Stub:
    rts

; Far: reloads the tile graphics of map mapId (Screen_ReloadState).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rtl.
Map_ReloadTileGraphics:
    rep #$30
    .a16
    .i16
    lda z:mapId
    asl a
    tax
    lda f:Map_ObjectPointers,x
    sta z:mapHeaderPtr
    sep #$30
    .a8
    .i8
    lda #$C8
    sta z:mapHeaderPtr+2
    ldy #$01
    lda [mapHeaderPtr],y
    sta z:mapHeaderByte1
    ldy #$00
    lda [mapHeaderPtr],y
    sta z:mapHeaderArg
    jsl Map_LoadTileGraphics
    rtl

; Reads the 8-byte header of map mapId (bank $C8 at Map_ObjectPointers[mapId]): byte 3 ->
; mapHeaderFlags; bytes 0-1 -> Map_LoadTileGraphics, TileAnim_Setup, TileAnim2_Setup; byte 1 ->
; PaletteAnim_Setup; byte 2 -> Tileset_Load; byte 3 -> Map_HeaderByte3Stub; byte 4 ->
; Map_SetHeaderByte4; byte 5 -> displaySettingByte, and mapHeaderBit8 = 8 when its bits 6-7 are %01;
; byte 6 -> mapHeaderByte6; byte 7 -> Map_LoadNpcPalettes. The entity records follow the header:
; entityListPointer = header + 8, entityListCount = (next map's pointer - that) / 8.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts (16-bit A and index).
Map_LoadHeader:
    rep #$30
    .a16
    .i16
    lda z:mapId
    asl a
    tax
    lda f:Map_ObjectPointers,x
    sta z:mapHeaderPtr
    lda f:Map_ObjectPointers+2,x
    pha
    sep #$30
    .a8
    .i8
    lda #$C8
    sta z:mapHeaderPtr+2
    ldy #$03
    lda [mapHeaderPtr],y
    sta z:mapHeaderFlags
    ldy #$01
    lda [mapHeaderPtr],y
    sta z:mapHeaderByte1
    ldy #$00
    lda [mapHeaderPtr],y
    sta z:mapHeaderArg
    jsl Map_LoadTileGraphics
    jsl TileAnim_Setup
    jsl TileAnim2_Setup
    sep #$30
    ldy #$01
    lda [mapHeaderPtr],y
    sta z:mapHeaderArg
    jsl PaletteAnim_Setup
    sep #$30
    ldy #$02
    lda [mapHeaderPtr],y
    sta z:mapHeaderArg
    jsl Tileset_Load
    sep #$30
    ldy #$03
    lda [mapHeaderPtr],y
    jsr Map_HeaderByte3Stub
    sep #$30
    ldy #$04
    lda [mapHeaderPtr],y
    jsl Map_SetHeaderByte4
    sep #$30
    ldy #$05
    lda [mapHeaderPtr],y
    sta z:displaySettingByte
    and #$C0
    cmp #$40
    bne @readByte6
    lda #$08
    sta z:mapHeaderBit8
@readByte6:
    sep #$30
    ldy #$06
    lda [mapHeaderPtr],y
    sta z:mapHeaderByte6
    sep #$30
    ldy #$07
    lda [mapHeaderPtr],y
    jsr Map_LoadNpcPalettes
    rep #$20
    .a16
    lda z:mapHeaderPtr
    clc
    adc #$0008
    sta f:entityListPointer
    lda z:mapHeaderPtr+2
    sta f:entityListPointer+2
    pla
    sec
    sbc f:entityListPointer
    lsr a
    lsr a
    lsr a
    sta f:entityListCount
    rts
