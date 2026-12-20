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

; Per-frame map-change handling: debug ($2B), screen shake, queuedSound; then
; mapChangeFlags bit 2 (Mode 7 scene, then restart), mapChangeState bit 7 (to the
; world map), bit 6 (door: Door_StartTransition), bit 5 (Door_FinishWalk); actor
; returnTileFlag -> Field_ReturnToSavedMap; then the
; party trigger tiles: tile under an actor >= firstTriggerTile runs the map's
; trigger word through Event_TriggerFar with eventTriggerActor = that actor.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Field_UpdateMapChange:
    sep #$30
    .a8
    .i8
    lda z:ram_7E002B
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
    stz z:ram_7E002B
@shake:
    stz z:shakeOffsetX
    stz z:shakeOffsetY
    lda z:screenShake
    beq @playQueuedSound
    bpl @shakeX
    bit #$40
    beq @loc_C0B52D
    lda z:frameCounter
    and #$01
    asl a
    sta z:shakeOffsetY
@loc_C0B52D:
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
    beq @loc_C0B548
    lda z:frameCounter
    and #$01
    asl a
    sta z:shakeOffsetX
@loc_C0B548:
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
    lda a:ram_7E0119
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
    bne @loc_C0B59D
    jsr Fade_OutFast
@loc_C0B59D:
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
    bcc @loc_C0B5D9
    lda #$80
    bra @loc_C0B5DB
@loc_C0B5D9:
    lda #$7F
@loc_C0B5DB:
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
    beq @loc_C0B637
    rts
@loc_C0B637:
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
    sta z:ram_7E0000
    lda z:mapHeaderFlags
    and #$04
    lsr a
    adc z:ram_7E0000
    sta z:ram_7E0000
    lda #$00
    sta f:actors+Actor::triggerTile,x
    sta z:ram_7E0001
    rep #$20
    .a16
    lda z:mapId
    asl a
    phx
    tax
    lda f:Map_TriggerPointers,x
    clc
    adc z:ram_7E0000
    tax
    lda f:$C80000,x
    sta z:ram_7E0000
    plx
    bra @loc_C0B683
@nextActor:
    rep #$20
    txa
    sec
    sbc #$0200
    tax
    bpl @triggerLoop
    rts
@loc_C0B683:
    rep #$20
    lda #$0000
    sta f:actors+Actor::xSpeed,x
    sta f:actors+Actor::zSpeed,x
    lda z:ram_7E0000
    and #$0FFF
    stx z:eventTriggerActor
    jsl Event_TriggerFar
    rts

; Feeds each controller's pad to the actors it drives (controllerCharMask).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Field_ApplyPads:
    sep #$30
    .a8
    .i8
    bit z:partyScriptControl
    bvs @loc_C0B6B6
    bmi @loc_C0B6C6
    lda z:mapChangeState
    ora z:bg3SceneState
    bne @loc_C0B6B6
    lda z:screenEffects
    and #$01
    bne @loc_C0B6B6
    lda z:mapChangeFlags
    and #$04
    beq @loc_C0B6C7
@loc_C0B6B6:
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
@loc_C0B6C6:
    rts
@loc_C0B6C7:
    jsr Field_HandleActionButtons
    sep #$30
    phb
    lda #$7E
    pha
    plb
    lda z:joypadHeld
    sta z:ram_7E0012
    lda z:joypadHeld+1
    sta z:ram_7E0010
    lda z:controllerCharMask
    beq @loc_C0B6E4
    bmi @loc_C0B6E4
    sta z:ram_7E0011
    jsr Field_PadToActor
@loc_C0B6E4:
    sep #$30
    lda z:joypadHeld+2
    sta z:ram_7E0012
    lda z:joypadHeld+3
    sta z:ram_7E0010
    lda z:controllerCharMask+1
    beq @loc_C0B6F9
    bmi @loc_C0B6F9
    sta z:ram_7E0011
    jsr Field_PadToActor
@loc_C0B6F9:
    sep #$30
    lda z:joypadHeld+4
    sta z:ram_7E0012
    lda z:joypadHeld+5
    sta z:ram_7E0010
    lda z:controllerCharMask+2
    beq @loc_C0B70E
    bmi @loc_C0B70E
    sta z:ram_7E0011
    jsr Field_PadToActor
@loc_C0B70E:
    plb
    rts

; Converts one pad word to movement / facing of actor X.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Field_PadToActor:
    .i8
    ldx #$00
    txy
    lda z:ram_7E0010
    .a8
    and #$03
    beq @loc_C0B721
    ldx #$02
    and #$01
    bne @loc_C0B721
    ldx #$82
@loc_C0B721:
    lda z:ram_7E0010
    and #$0C
    beq @loc_C0B72F
    ldy #$02
    and #$04
    bne @loc_C0B72F
    ldy #$82
@loc_C0B72F:
    bit z:ram_7E0010
    bmi @loc_C0B737
    lda #$30
    trb z:ram_7E0012
@loc_C0B737:
    tya
    xba
    txa
    rep #$10
    .i16
    lsr z:ram_7E0011
    bcs @loc_C0B74E
    lsr z:ram_7E0011
    bcs @loc_C0B749
    ldx #$0400
    bra @loc_C0B751
@loc_C0B749:
    ldx #$0200
    bra @loc_C0B751
@loc_C0B74E:
    ldx #$0000
@loc_C0B751:
    tay
    stz a:.loword(actors+103),x
    lda a:.loword(actors+Actor::actionKind),x
    ora a:.loword(actors+Actor::effectState),x
    ora a:.loword(actors+Actor::moveTimer),x
    beq @loc_C0B761
    rts
@loc_C0B761:
    lda z:ram_7E0012
    bpl @loc_C0B77B
    sta a:.loword(actors+29),x
    lda a:.loword(actors+Actor::animId),x
    cmp #$02
    beq @loc_C0B798
    lda #$80
    trb z:ram_7E0012
    lda a:.loword(actors+99),x
    lsr a
    bcc @loc_C0B78D
    bcs @loc_C0B780
@loc_C0B77B:
    bit a:.loword(actors+29),x
    bpl @loc_C0B78F
@loc_C0B780:
    lda #$64
    sec
    sbc a:.loword(actors+Actor::agility),x
    lsr a
    clc
    adc #$32
    sta a:.loword(actors+Actor::attackRecoveryTimer),x
@loc_C0B78D:
    lda z:ram_7E0012
@loc_C0B78F:
    sta a:.loword(actors+29),x
    rep #$20
    .a16
    tya
    sta a:.loword(actors+Actor::xSpeed),x
@loc_C0B798:
    rts

; Action buttons of each controller's character (with mapEntityMode bit 7): attack button held
; -> Character_ChargeAttack, else Character_ReleaseCharge; characters without a controller
; whose +$85 is set -> Character_ChargeAttackA8;
; B (bit 3 of controllerNewButtons) interacts through Field_TryTalk.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Field_HandleActionButtons:
    jsl Party_HandleDashInput
    lda z:partyScriptControl
    beq @loc_C0B7A2
    rts
@loc_C0B7A2:
    sep #$30
    .a8
    .i8
    lda z:controllerCharMask
    beq @loc_C0B7C9
    bmi @loc_C0B7C9
    lda #$08
    trb z:controllerNewButtons
    beq @loc_C0B7B7
    lda z:controllerCharMask
    jsr Field_TryTalk
    bra @loc_C0B7C9
@loc_C0B7B7:
    bit z:mapEntityMode
    bpl @loc_C0B7C9
    lda z:controllerCharMask
    bit z:joypadHeld+1
    bpl @loc_C0B7C6
    jsr Character_ChargeAttack
    bra @loc_C0B7C9
@loc_C0B7C6:
    jsr Character_ReleaseCharge
@loc_C0B7C9:
    sep #$30
    lda z:controllerCharMask+1
    beq @loc_C0B7F0
    bmi @loc_C0B7F0
    lda #$08
    trb z:controllerNewButtons+1
    beq @loc_C0B7DE
    lda z:controllerCharMask+1
    jsr Field_TryTalk
    bra @loc_C0B7F0
@loc_C0B7DE:
    bit z:mapEntityMode
    bpl @loc_C0B7F0
    lda z:controllerCharMask+1
    bit z:joypadHeld+3
    bpl @loc_C0B7ED
    jsr Character_ChargeAttack
    bra @loc_C0B7F0
@loc_C0B7ED:
    jsr Character_ReleaseCharge
@loc_C0B7F0:
    sep #$30
    lda z:controllerCharMask+2
    beq @loc_C0B817
    bmi @loc_C0B817
    lda #$08
    trb z:controllerNewButtons+2
    beq @loc_C0B805
    lda z:controllerCharMask+2
@talkCharacter3:
    jsr Field_TryTalk
    bra @loc_C0B817
@loc_C0B805:
    bit z:mapEntityMode
    bpl @loc_C0B817
    lda z:controllerCharMask+2
    bit z:joypadHeld+5
    bpl @loc_C0B814
    jsr Character_ChargeAttack
    bra @loc_C0B817
@loc_C0B814:
    jsr Character_ReleaseCharge
@loc_C0B817:
    sep #$20
    bit z:mapEntityMode
    bpl @loc_C0B850
    lda f:actors+Actor::controllerMask
    bne @loc_C0B82E
    lda f:actors+133
    beq @loc_C0B82E
    lda #$01
    jsr Character_ChargeAttackA8
@loc_C0B82E:
    lda f:actors+1*.sizeof(Actor)+Actor::controllerMask
    bne @loc_C0B83F
    lda f:actors+645
    beq @loc_C0B83F
    lda #$02
    jsr Character_ChargeAttackA8
@loc_C0B83F:
    lda f:actors+2*.sizeof(Actor)+Actor::controllerMask
    bne @loc_C0B850
    lda f:actors+1157
    beq @loc_C0B850
    lda #$04
    jsr Character_ChargeAttackA8
@loc_C0B850:
    rts

; Looks for an object in front of actor X and runs its interaction (map object
; record bytes 6-7: action id and interaction type).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Field_TryTalk:
    rep #$10
    .i16
    sta z:talkCharacterBits
    ldx #$0000
    lsr a
    bcs @loc_C0B864
    ldx #$0200
    lsr a
    bcs @loc_C0B864
    ldx #$0400
@loc_C0B864:
    phx
    jsr Party_ClearBarrelStatus
    sep #$20
    .a8
    plx
    stx z:ram_7E0010
    ldy #$1600
    bit z:mapEntityMode
    bpl @loc_C0B87E
    ldy #$0A00
    bit z:objectSetupMode
    bpl @loc_C0B87E
    ldy #$0800
@loc_C0B87E:
    phb
    lda #$7E
    pha
    plb
@loc_C0B883:
    sep #$20
    lda a:.loword(actors+Actor::slotState),y
    bne @loc_C0B88D
@loc_C0B88A:
    brl @loc_C0B959
@loc_C0B88D:
    bmi @loc_C0B88A
    lda a:.loword(actors+Actor::actionKind),y
    ora a:.loword(actors+Actor::effectState),y
    bne @loc_C0B88A
    lda a:.loword(actors+61),y
    bpl @loc_C0B88A
    lda a:.loword(actors+63),y
    sta z:talkObjectType
    and #$70
    cmp #$40
    bne @loc_C0B8AB
    lda #$08
    bra @loc_C0B8B5
@loc_C0B8AB:
    cmp #$50
    beq @loc_C0B8B3
    cmp #$60
    bne @loc_C0B88A
@loc_C0B8B3:
    lda #$1C
@loc_C0B8B5:
    sta z:talkReachX
    sta z:talkReachY
    lda a:.loword(actors+Actor::facing),x
    cmp #$02
    bcs @loc_C0B8C6
    lda #$01
    sta z:talkReachX
    bra @loc_C0B8CA
@loc_C0B8C6:
    lda #$03
    sta z:talkReachY
@loc_C0B8CA:
    cpx #$0000
    beq @loc_C0B8EC
    cpx #$0200
    beq @loc_C0B8E0
    lda a:.loword(actors+88),y
    sta z:talkSideFlags
    rep #$20
    .a16
    lda a:.loword(actors+86),y
    bra @loc_C0B8F6
@loc_C0B8E0:
    lda a:.loword(actors+85),y
    sta z:talkSideFlags
    rep #$20
    lda a:.loword(actors+83),y
    bra @loc_C0B8F6
@loc_C0B8EC:
    lda a:.loword(actors+82),y
    sta z:talkSideFlags
    rep #$20
    lda a:.loword(actors+80),y
@loc_C0B8F6:
    sep #$20
    .a8
    cmp z:talkReachX
    bcs @loc_C0B959
    xba
    cmp z:talkReachY
    bcs @loc_C0B959
    lda a:.loword(actors+Actor::layerFlags),x
    eor a:.loword(actors+Actor::layerFlags),y
    bmi @loc_C0B959
    and #$03
    cmp #$03
    beq @loc_C0B959
    lda a:.loword(actors+Actor::height),x
    clc
    adc a:.loword(actors+Actor::height),y
    cmp #$04
    bcs @loc_C0B959
    lda z:talkObjectType
    and #$70
    cmp #$60
    bcc @loc_C0B936
    lda a:.loword(actors+Actor::facing),x
    cmp #$02
    bcc @loc_C0B92D
    eor #$80
    bra @loc_C0B92F
@loc_C0B92D:
    eor #$01
@loc_C0B92F:
    cmp a:.loword(actors+Actor::facing),y
    bne @loc_C0B959
    bra @loc_C0B995
@loc_C0B936:
    lda a:.loword(actors+Actor::facing),x
    beq @loc_C0B94F
    cmp #$01
    beq @loc_C0B955
    cmp #$02
    beq @loc_C0B949
    bit z:talkSideFlags
    bvs @loc_C0B959
    bvc @loc_C0B976
@loc_C0B949:
    bit z:talkSideFlags
    bvc @loc_C0B959
    bvs @loc_C0B976
@loc_C0B94F:
    bit z:talkSideFlags
    bmi @loc_C0B959
    bpl @loc_C0B976
@loc_C0B955:
    bit z:talkSideFlags
    bmi @loc_C0B976
@loc_C0B959:
    rep #$20
    .a16
    tya
    sec
    sbc #$0200
    tay
    cmp #$0600
    bcc @loc_C0B969
    brl @loc_C0B883
@loc_C0B969:
    plb
    sep #$20
    .a8
    bit z:mapEntityMode
    bmi @loc_C0B971
    rts
@loc_C0B971:
    lda z:talkCharacterBits
    brl Character_StartSwing
@loc_C0B976:
    lda z:eventState
    bne @loc_C0B969
    lda #$00
    sta a:.loword(actors+Actor::moveTimer),y
    sta a:.loword(actors+Actor::actionKind),y
    sta a:.loword(actors+Actor::animId),y
    lda a:.loword(actors+Actor::facing),x
    cmp #$02
    bcc @loc_C0B990
    eor #$80
    bra @loc_C0B992
@loc_C0B990:
    eor #$01
@loc_C0B992:
    sta a:.loword(actors+Actor::facing),y
@loc_C0B995:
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

; mapChangeState bit 5 (a door walk, modes 1-4): when the walk timer +$0A of
; eventTriggerActor has run out, clears mapChangeState and the walk direction ($E1).
; In: D = 0. Out: index 16-bit.
Door_FinishWalk:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda f:actors+Actor::moveTimer,x
    bne @loc_C0B9C4
    stz z:mapChangeState
    stz z:doorWalkMode
@loc_C0B9C4:
    rts

; Door transition by doorMode & $1F, for eventTriggerActor (X):
; 0: doorMode |= $1F and Fade_Out (the map change runs once the fade ends).
; 1-4: the party walks in a direction for $20 frames (+$0A, speeds), mapChangeState |= $20
; (Door_FinishWalk); an actor already off screen or with +$0E bit 7 fades at once.
; 5-$0A: Door_QueueModeSound, party walks up (ySpeed $82), Fade_Out, then
; Door_ReplaceTilesAbove with the pattern from Door_QueueModeSound.
; $0B-$1D: the party walks in one of six directions (+$0A = $18) and Fade_OutFast.
; $1E: waits for +$0A, then as 0. ($1F is handled by Field_UpdateMapChange.)
; In: D = 0. Out: A 8-bit, index 16-bit.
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
    sta z:ram_7E0000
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
    lda z:ram_7E0000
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
    beq @loc_C0BAC3
    ldy #$0200
    cmp #$0C
    beq @loc_C0BAC3
    ldy #$0282
    cmp #$0D
    beq @loc_C0BAC3
    ldy #$8202
    cmp #$0E
    beq @loc_C0BAC3
    ldy #$0202
    cmp #$0F
    beq @loc_C0BAC3
    ldy #$8282
@loc_C0BAC3:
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
    beq @loc_C0BB0C
    cmp #$06
    beq @loc_C0BB05
    cmp #$07
    beq @loc_C0BAFE
    cmp #$08
    beq @loc_C0BAF7
    cmp #$09
    beq @loc_C0BAF0
    lda #$01
    xba
    lda #$EC
    bra Field_QueueActorSound
@loc_C0BAF0:
    lda #$00
    xba
    lda #$EB
    bra Field_QueueActorSound
@loc_C0BAF7:
    lda #$03
    xba
    lda #$EB
    bra Field_QueueActorSound
@loc_C0BAFE:
    lda #$02
    xba
    lda #$EA
    bra Field_QueueActorSound
@loc_C0BB05:
    lda #$01
    xba
    lda #$E9
    bra Field_QueueActorSound
@loc_C0BB0C:
    lda #$00
    xba
    lda #$E8

; Queues sound A in queuedSound with the pan ($0118/$0119) from the screen x of
; actor X. In: 8-bit A, X = actor offset. B is preserved.
Field_QueueActorSound:
    sta z:queuedSound
    lda f:actors+Actor::screenX,x
    .a8
    and #$F0
    sta a:ram_7E0118
    lsr a
    lsr a
    lsr a
    lsr a
    ora a:ram_7E0118
    sta a:ram_7E0119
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

; Writes metatiles $B2/$B3 (column) and/or $B6/$B7 into the layer map (bank $7F, rows of
; $80 bytes) in the cell row above actor X (layer 2 when +$0B bit 7), then queues that
; row for redrawing (pendingRowFlags, pendingRowOffset = actor y - camera y - 2).
; Pattern A: 0 = $B2/$B3, 1 = $B6/$B7, 2 = both side by side, 3 = both, one cell left.
; In: A = pattern, X = actor, 8-bit A. DB saved and restored.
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
    bcc @loc_C0BB50
    lda #$C0
    sta z:pendingRowFlags
    ldy #$4000
@loc_C0BB50:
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
    beq @loc_C0BBA3
    dec a
    beq @loc_C0BB98
    dec a
    beq @loc_C0BB81
    ldy z:doorCellPtr
    dey
    sty z:doorCellPtr
@loc_C0BB81:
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
    bra @loc_C0BBAC
@loc_C0BB98:
    lda #$B6
    sta [doorCellPtr]
    ldy #$0080
    lda #$B7
    bra @loc_C0BBAC
@loc_C0BBA3:
    lda #$B2
    sta [doorCellPtr]
    ldy #$0080
    lda #$B3
@loc_C0BBAC:
    sta [doorCellPtr],y
    lda z:pendingRowFlags
    asl a
    rep #$20
    .a16
    lda a:.loword(actors+Actor::yPos),x
    bcc @loc_C0BBC1
    sec
    sbc z:cameraY2
    bcs @loc_C0BBC8
    adc z:layer2PixelHeight
    bra @loc_C0BBC8
@loc_C0BBC1:
    sec
    sbc z:cameraY1
    bcs @loc_C0BBC8
    adc z:layer1PixelHeight
@loc_C0BBC8:
    sep #$20
    .a8
    sec
    sbc #$02
    sta z:pendingRowOffset
    plb
    rts

; An actor stepped on a tile with attribute bit 4 (returnTileFlag, set by Party_MoveWithCollision): stops the
; party, clears its zSpeed, eventTriggerActor = X (when no event runs), Camera_RestoreBackup
; (mapId and camera from the backup at 7E:CE00), doorMode = $A0, mapChangeState = $40,
; mapChangeFlags = $80: the saved map is loaded again with the saved camera.
; In: X = actor offset, 16-bit index.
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
    bne @loc_C0BBEE
    stx z:eventTriggerActor
@loc_C0BBEE:
    jsl Camera_RestoreBackup
    sep #$20
    lda #$A0
    sta z:doorMode
    lda #MAP_STATE_DOOR
    sta z:mapChangeState
    lda #MAP_CHANGE_KEEP_CAMERA
    sta z:mapChangeFlags
@unreachedRts:
    rts                                 ; unreached rts (Field_ReturnToSavedMap ends before it)

; Fade_OutFast, then mapChangeState = MAP_STATE_FLIGHT | MAP_STATE_FLIGHT_LANDING ($81):
; Field_UpdateMapChange then enters the world map in a landing spin (flightSpin $80) at the
; flightX/flightY the caller set (spot triggers $0D00+, Event_OpSystem 3/4). Was Map_RequestLoad:
; it does not load a field map. 16-bit A on entry; returns with rtl.
Field_RequestWorldMapLanding:
    jsr Fade_OutFast
    sep #$20
    .a8
    lda #MAP_STATE_FLIGHT|MAP_STATE_FLIGHT_LANDING
    sta z:mapChangeState
    rtl

; Loads map mapId: Map_InstallInterruptVectors, Map_LoadHeader, Map_BuildLayers,
; C2:AA5C, C1:FD4E, C2:A6C5, C1:DC8F, C0:DCDC, C1:E0D7, C0:E355, then BG1 scroll and
; the IRQ line.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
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
    stx a:ram_7E0120
    ldx #$0F00
    ldy #$0101
    jsr Fade_Start
    jsl sub_C1F29C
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
    bne @loc_C0BC80
    jsl SplitScreen_Setup
@loc_C0BC80:
    jsl Stub_Combat_ClearTransientState
    rts

; Copies the two jml at Field_NmiTrampoline / Field_IrqTrampoline to nmiVector.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
Map_InstallInterruptVectors:
    sep #$30
    .a8
    .i8
    ldx #$07
@loc_C0BC89:
    lda a:.loword(Field_NmiTrampoline),x
    sta a:nmiVector,x
    dex
    bpl @loc_C0BC89
    rts

; Data: jml Field_Nmi, copied to $0100.
Field_NmiTrampoline:
    .byte $5C
    .faraddr Field_Nmi

; Data: jml Field_Irq, copied to $0104.
Field_IrqTrampoline:
    .byte $5C
    .faraddr Field_Irq

; Clears direct page $02-$CF.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Field_ClearDirectPage:
    sep #$30
    .a8
    .i8
    ldx #$CE
    rep #$20
    .a16
    lda #$0000
@loc_C0BCA4:
    sta z:ram_7E0000,x
    dex
    dex
    bne @loc_C0BCA4
    rts

; Moves the OAM entries from oamIndex to the end of oamBuffer off screen.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts.
Oam_HideUnused:
    rep #$30
    .a16
    .i16
    ldx z:oamIndex
    lda #$E0FF
@loc_C0BCB2:
    cpx a:ram_7E0120
    bcs @loc_C0BCC3
    sta a:oamBuffer,x
    inx
    inx
    inx
    inx
    cpx #$01FC
    bcc @loc_C0BCB2
@loc_C0BCC3:
    sta a:oamBuffer,x
    lda z:oamIndex
    sta a:ram_7E0120
    rts

; Starts the frame's sprite list: oamIndex = 0, clears oamHighBuffer, and runs
; Fx_UpdateFieldEffectFar when event flag $F7 is set.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts.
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
@loc_C0BCDC:
    stz a:oamBuffer,x
    inx
    inx
    cpx #$0220
    bcc @loc_C0BCDC
    sep #$20
    .a8
    lda f:eventFlags+247
    beq @loc_C0BCF2
    jsl Fx_UpdateFieldEffectFar
@loc_C0BCF2:
    rts

; Select on controller Y: gives the controller the next free character.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Controller_SwitchCharacter:
    sep #$20
    .a8
    rep #$10
    .i16
    stz z:ram_7E0000
    stz z:ram_7E0002
    stz z:ram_7E0004
    phb
    lda #$7E
    pha
    plb
    lda a:controllerCharMask,y
    lsr a
    bcs @loc_C0BD23
    lsr a
    bcs @loc_C0BD17
    lda #$00
    sta z:ram_7E0001
    lda #$02
    sta z:ram_7E0003
    lda #$04
    bra @loc_C0BD2D
@loc_C0BD17:
    lda #$04
    sta z:ram_7E0001
    lda #$00
    sta z:ram_7E0003
    lda #$02
    bra @loc_C0BD2D
@loc_C0BD23:
    lda #$02
    sta z:ram_7E0001
    lda #$04
    sta z:ram_7E0003
    lda #$00
@loc_C0BD2D:
    sta z:ram_7E0005
    ldx z:ram_7E0000
    jsr Controller_TakeCharacter
    bcs @loc_C0BD3B
    ldx z:ram_7E0002
    jsr Controller_TakeCharacter
@loc_C0BD3B:
    plb
    rts

; Gives character X to controller Y if it is alive and free (status, +$2C, +$8C):
; sets controllerCharMask, actor controllerMask, takes it from the old controller,
; restarts the AI of a released actor, redraws the marks. Carry set on success.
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
    stx z:ram_7E0000
    lda z:ram_7E0001
    bne @loc_C0BD5F
    inc a
@loc_C0BD5F:
    sta a:controllerCharMask,y
    tya
    inc a
    cmp #$03
    bne @loc_C0BD6A
    lda #$04
@loc_C0BD6A:
    sta a:.loword(actors+Actor::controllerMask),x
    lda #$00
    sta a:.loword(actors+19),x
    ldx z:ram_7E0004
    stz a:.loword(actors+Actor::controllerMask),x
    lda a:.loword(actors+Actor::heldControllerMask),x
    stz a:.loword(actors+Actor::heldControllerMask),x

; Shared tail (also jumped to from C2:8136).
Controller_TakeCharacterFinish:
    bne @loc_C0BD84
    jsr Actor_RestartAi
    sep #$20
    .a8
@loc_C0BD84:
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

; Releases character 0 from every controller and hands it back to its AI.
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

; Far entry of Controller_ToggleCharacter (DB = 0). Called from Joy_ReadHardware
; (multitap change), C1:939C and Event_OpPartyRemove.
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

; A = controller's character: drops it (if another controller still drives
; someone), or, with none, takes the first character C2:B59D / C2:B5C9 allow.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Controller_ReassignCharacter:
    beq @loc_C0BDF0
    stx z:ram_7E0000
    dec a
    .a8
    cmp #$03
    bne @loc_C0BDDB
    lda #$04
@loc_C0BDDB:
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
    ldx z:ram_7E0000
@loc_C0BDF0:
    ldy z:controllerCharMask,x
    beq @loc_C0BE2C
    cpx #$00
    beq @loc_C0BE10
    cpx #$01
    beq @loc_C0BE06
    lda z:controllerCharMask
    bne @loc_C0BE18
    lda z:controllerCharMask+1
    bne @loc_C0BE18
    beq Controller_ReturnRts
@loc_C0BE06:
    lda z:controllerCharMask
    bne @loc_C0BE18
    lda z:controllerCharMask+2
    bne @loc_C0BE18
    beq Controller_ReturnRts
@loc_C0BE10:
    lda z:controllerCharMask+1
    bne @loc_C0BE18
    lda z:controllerCharMask+2
    beq Controller_ReturnRts
@loc_C0BE18:
    stz z:controllerCharMask,x
    tya
    ldy #$00
    lsr a
    bcs @loc_C0BE29
    lsr a
    bcs @loc_C0BE26
    brl Controller_ReleaseCharacter2
@loc_C0BE26:
    brl Controller_ReleaseCharacter1
@loc_C0BE29:
    brl Controller_ReleaseCharacter0
@loc_C0BE2C:
    txa
    inc a
    cmp #$03
    bne @loc_C0BE34
    lda #$04
@loc_C0BE34:
    sta z:ram_7E0000
    phb
    lda #$7E
    pha
    plb
    lda #$00
    jsl Controller_CanTakeCharacter
    bcc @loc_C0BE75
    lda #$02
    jsl Controller_CanTakeCharacter
    bcc @loc_C0BE71
    lda #$04
    jsl Controller_CanTakeCharacter
    bcc @loc_C0BE6D
    lda #$00
    jsl Controller_CanKeepCharacter
    bcc @loc_C0BE75
    lda #$02
    jsl Controller_CanKeepCharacter
    bcc @loc_C0BE71
    lda #$04
    jsl Controller_CanKeepCharacter
    bcc @loc_C0BE6D
    plb
    rts
@loc_C0BE6D:
    lda #$04
    bra @loc_C0BE77
@loc_C0BE71:
    lda #$02
    bra @loc_C0BE77
@loc_C0BE75:
    lda #$01
@loc_C0BE77:
    sta z:controllerCharMask,x
    cmp #$01
    bne @loc_C0BE7F
    lda #$00
@loc_C0BE7F:
    stz z:controllerNewButtons,x
    xba
    phx
    lda #$00
    rep #$10
    .i16
    tax
    lda a:.loword(actors+Actor::status)+1,x
    and #$41
    bne @loc_C0BEA0
    lda a:.loword(actors+Actor::status),x
    and #$60
    bne @loc_C0BEA0
    lda z:ram_7E0000
    sta a:.loword(actors+Actor::controllerMask),x
    stz a:.loword(actors+19),x
    bra @loc_C0BEA5
@loc_C0BEA0:
    lda z:ram_7E0000
    sta a:.loword(actors+Actor::heldControllerMask),x
@loc_C0BEA5:
    sep #$10
    .i8
    plx
    plb
    rts

; After a map load: firstTriggerTile = $C0 - (mapHeaderFlags & 3); runs the first
; trigger word of the map when mapHeaderFlags bit 2 is set.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Trigger_SetupForMap:
    sep #$20
    .a8
    lda f:eventFlags
    bne @loc_C0BEC8
    lda z:mapEntityMode
    bpl @loc_C0BEC8
    and #$7F
    sta z:mapEntityMode
    lda f:actors+4*.sizeof(Actor)+Actor::tileBank
    sta f:actors+6*.sizeof(Actor)+Actor::tileBank
    lda #$04
    sta f:actors+6*.sizeof(Actor)+Actor::framePieceCount
@loc_C0BEC8:
    lda z:mapHeaderFlags
    and #$03
    eor #$FF
    sec
    adc #$C0
    sta z:firstTriggerTile
    lda z:mapHeaderFlags
    and #$04
    bne @loc_C0BEDA
@loc_C0BED9:
    rts
@loc_C0BEDA:
    lda z:mapChangeFlags
    bmi @loc_C0BED9
    and #$03
    cmp #$03
    bne @loc_C0BEE5
    rts
@loc_C0BEE5:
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

; Opens the ring menu for actor Y: waits a frame, RingMenu_ScrollCamera (carry
; clear), C0:E32C, C1:CB38 (the menu), C0:E355, then scrolls back.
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
    beq @loc_C0BF0F
    plx
    ply
    rts
@loc_C0BF0F:
    stx z:eventTriggerActor
    lda #NMI_REQUEST_FRAME
    tsb z:nmiRequest
@loc_C0BF15:
    bit z:nmiRequest
    bne @loc_C0BF15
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
    bne @loc_C0BF37
    sec
    brl RingMenu_ScrollCamera
@loc_C0BF37:
    rts

; Draws the controller number above each HUD record (BG3 tiles at $5Bxx).
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Hud_DrawControllerMarks:
    sep #$20
    .a8
    lda f:eventFlags
    bne @loc_C0BF41
    rts
@loc_C0BF41:
    rep #$10
    .i16
    lda #$02
    sta z:nmiRequest
@loc_C0BF47:
    bit z:nmiRequest
    bne @loc_C0BF47
    stz a:VMAIN
    lda #$5B
    xba
    lda a:hudCharacters+5
    beq @loc_C0BF5C
    ldx #$0000
    jsr Hud_DrawControllerMark
@loc_C0BF5C:
    lda a:hudCharacters+21
    beq @loc_C0BF67
    ldx #$0200
    jsr Hud_DrawControllerMark
@loc_C0BF67:
    lda a:hudCharacters+37
    beq @loc_C0BF72
    ldx #$0400
    jsr Hud_DrawControllerMark
@loc_C0BF72:
    rts

; One HUD controller mark: tile $21-$23 for controller 1-3, $16 for none.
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
    bne @loc_C0BF8A
    lda f:actors+Actor::heldControllerMask,x
    beq @loc_C0BF9C
@loc_C0BF8A:
    lsr a
    bcs @loc_C0BF94
    lsr a
    bcs @loc_C0BF98
    lda #$23
    bra @loc_C0BF9E
@loc_C0BF94:
    lda #$21
    bra @loc_C0BF9E
@loc_C0BF98:
    lda #$22
    bra @loc_C0BF9E
@loc_C0BF9C:
    lda #$16
@loc_C0BF9E:
    sta a:VMDATAL
    rts

; Carry clear: moves the camera down so no party member is above screen y $64
; (room for the ring); carry set: moves it back by the saved amount ($1F).
; Entered with A 8-bit, X/Y 16-bit (traced); falls through into the next routine.
RingMenu_ScrollCamera:
    sep #$20
    .a8
    bcs @loc_C0C024
    lda f:actors+Actor::screenY,x
    sta z:ringPartyTopY
    lda f:actors+Actor::slotState
    beq @loc_C0BFC4
    bmi @loc_C0BFC4
    lda f:actors+Actor::controllerMask
    bne @loc_C0BFC4
    lda f:actors+Actor::screenY
    cmp z:ringPartyTopY
    bcs @loc_C0BFC4
    sta z:ringPartyTopY
@loc_C0BFC4:
    lda f:actors+1*.sizeof(Actor)+Actor::slotState
    beq @loc_C0BFDC
    bmi @loc_C0BFDC
    lda f:actors+1*.sizeof(Actor)+Actor::controllerMask
    bne @loc_C0BFDC
    lda f:actors+1*.sizeof(Actor)+Actor::screenY
    cmp z:ringPartyTopY
    bcs @loc_C0BFDC
    sta z:ringPartyTopY
@loc_C0BFDC:
    lda f:actors+2*.sizeof(Actor)+Actor::slotState
    beq @loc_C0BFF4
    bmi @loc_C0BFF4
    lda f:actors+2*.sizeof(Actor)+Actor::controllerMask
    bne @loc_C0BFF4
    lda f:actors+2*.sizeof(Actor)+Actor::screenY
    cmp z:ringPartyTopY
    bcs @loc_C0BFF4
    sta z:ringPartyTopY
@loc_C0BFF4:
    lda z:ringPartyTopY
    cmp #$64
    bcc @loc_C0C000
    lda #$00
    sta z:ringCameraShift
    clc
    rts
@loc_C0C000:
    lda #$64
    sec
    sbc z:ringPartyTopY
    cmp #$1C
    bcc @loc_C0C00B
    lda #$1C
@loc_C0C00B:
    sta z:ringCameraShift
    cmp #$0F
    bcs @loc_C0C015
    ora #$80
    bra Camera_StepAndRedraw
@loc_C0C015:
    lda #$8E
    jsr Camera_StepAndRedraw
    lda z:ringCameraShift
    sec
    sbc #$0E
    ora #$80
    brl Camera_StepAndRedraw
@loc_C0C024:
    lda z:ringCameraShift
    bne @loc_C0C029
    rts
@loc_C0C029:
    cmp #$0F
    bcc Camera_StepAndRedraw
    lda #$0E
    jsr Camera_StepAndRedraw
    lda z:ringCameraShift
    sec
    sbc #$0E

; One camera step of A pixels (cameraStepY), redraw of strips and sprites, NMI wait.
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
@loc_C0C053:
    bit z:nmiRequest
    bne @loc_C0C053
    sec
    rts

; Only when lastDoor = $80FF: moves the party $400 pixels left (Party_WrapX), then
; scrolls the camera after them in 128 frames of -8 pixels (cameraStepX = $88, sign and
; magnitude), redrawing strips and sprites and waiting for the NMI each frame, with the
; party facing 8 (+$0F). Called by Field_UpdateBg3Scene in state 1. Returns 8-bit A/X.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Field_ShiftPartyAndPanCamera:
    sep #$20
    .a8
    lda a:lastDoor+1
    eor #$80
    bne @loc_C0C069
    lda a:lastDoor
    cmp #$FF
    beq @loc_C0C06A
@loc_C0C069:
    rts
@loc_C0C06A:
    jsl Party_WrapX
    sep #$20
    lda #$80
    sta z:ram_7E001F
@loc_C0C074:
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
@loc_C0C09D:
    bit z:nmiRequest
    bne @loc_C0C09D
    dec z:ram_7E001F
    bne @loc_C0C074
    sep #$30
    .i8
    rts

; Field NMI (through $0100). INIDISP forced blank, HDMA off; BGMODE/TM from
; bgModeShadow/tmShadow when bit 2 of bgModeShadow; CGRAM DMA when nmiRequest &
; 5 or the dialogue path; OAM DMA when nmiRequest & 9; with bit 0: frameCounter++,
; Map_UploadTilemapStrips, Field_NmiUploadHudAndTiles, C1:950D, Field_NmiSetScroll;
; then Field_NmiDialogueWindow, HDMAEN, INIDISP = brightness, nmiRequest = 0.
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

; Writes BG1-BG3 scroll registers from the scroll variables and the shake bits.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts.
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
    bne @loc_C0C1A0
    lda z:bg2ScrollX
    sta a:BG2HOFS
    lda z:bg2ScrollX+1
    sta a:BG2HOFS
    lda z:bg2ScrollY
    bra @loc_C0C1B6
@loc_C0C1A0:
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
@loc_C0C1B6:
    sta a:BG2VOFS
    stz a:BG2VOFS
    lda z:bg3ScrollX
    sta a:BG3HOFS
    lda z:ram_7E003F
    sta a:BG3HOFS
    lda z:bg3ScrollY
    sta a:BG3VOFS
    stz a:BG3VOFS
    rts

; Field IRQ (through $0104): at the IRQ line switches to BGMODE 9 (BG3 priority)
; and TM = $14, for the HUD / dialogue band.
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

; Dialogue VRAM request (Stub_Dialogue_UploadVram), then sets up the HDMA window
; channels 0/1 for the dialogue box when it opens.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Field_NmiDialogueWindow:
    sep #$20
    .a8
    lda #$04
    bit a:dialogueRequests
    beq @loc_C0C1F4
    jsl Stub_Dialogue_UploadVram
@loc_C0C1F4:
    sep #$20
    lda a:dialogueRequests
    and #$20
    bne @loc_C0C1FE
@loc_C0C1FD:
    rts
@loc_C0C1FE:
    lda z:hdmaenShadow
    and #$03
    bne @loc_C0C1FD
    rep #$20
    .a16
    lda a:lastDoor
    beq @loc_C0C1FD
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

; NMI uploads: HUD character tiles, the BG3 picture column (Field_DrawBg3SceneColumn), animated tiles
; (tileAnimFlags), the second tile animation list at 7F:8200.
; Entered with A 8-bit, X/Y 16-bit (traced); ends with jmp @loc_C0C35F.
Field_NmiUploadHudAndTiles:
    rep #$10
    .i16
    sep #$20
    .a8
    lda #$5B
    xba
    stz a:VMAIN
    lda a:hudCharacters+5
    beq @loc_C0C275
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
@loc_C0C275:
    lda a:hudCharacters+21
    beq @loc_C0C2A8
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
@loc_C0C2A8:
    lda a:hudCharacters+37
    beq @loc_C0C2DB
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
@loc_C0C2DB:
    lda z:bg3SceneState
    beq @loc_C0C304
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
@loc_C0C304:
    sep #$30
    .i8
    lda z:tileAnimFlags
    bpl @loc_C0C337
    and #$7F
    sta z:tileAnimFlags
    rep #$20
    .a16
    ldx #$80
    stx a:VMAIN
    lda z:tileAnimSource
    beq @loc_C0C337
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
@loc_C0C337:
    sep #$30
    .a8
    lda z:tileAnim2Count
    bmi @loc_C0C33E
    rts
@loc_C0C33E:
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
@loc_C0C359:
    lda f:tileAnim2Records+TileAnim2Record::uploadPending,x
    bne @loc_C0C368
@loc_C0C35F:
    txa
    clc
    adc #$10
    tax
    dey
    bne @loc_C0C359
    rts
@loc_C0C368:
    lda f:tileAnim2Records+TileAnim2Record::mode,x
    cmp #$08
    bcs @loc_C0C3C1
    cmp #$02
    bcc @loc_C0C39A
    cmp #$04
    bcs @loc_C0C39A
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
    bra @loc_C0C35F
@loc_C0C39A:
    cmp #$04
    beq @loc_C0C3CD
    cmp #$05
    beq @loc_C0C3CD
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
    bra @loc_C0C35F
@loc_C0C3C1:
    cmp #$0A
    beq @loc_C0C3ED
    cmp #$0B
    beq @loc_C0C3ED
    cmp #$0D
    beq @loc_C0C3ED
@loc_C0C3CD:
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
    jmp @loc_C0C35F
@loc_C0C3ED:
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
    jmp @loc_C0C35F

; Restores BG palette colours 1-7 from bgPaletteCopy.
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
    sta z:ram_7E001D
    sep #$30
    .a8
    .i8
    lda #$C8
    sta z:ram_7E001F
    ldy #$01
    lda [ram_7E001D],y
    sta z:ram_7E001B
    ldy #$00
    lda [ram_7E001D],y
    sta z:ram_7E001C
    jsl Map_LoadTileGraphics
    rtl

; Reads the 8-byte header of map mapId from Map_ObjectPointers and runs each
; byte's handler; stores the object list address and count in 7E:E802 / E800.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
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
    bne @loc_C0C4F3
    lda #$08
    sta z:ram_7E0099
@loc_C0C4F3:
    sep #$30
    ldy #$06
    lda [mapHeaderPtr],y
    sta z:ram_7E0094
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
