; actor/sprite_pieces.s
; C1:924C-C1:950D  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Sprite_BuildMirroredPieces, Actor_ApplyRefreshFlags

; Far: builds a four-way symmetric sprite in actor X's spritePieceBuffers (4-byte pieces x, y,
; tile, attr): copies piece 9's x/y to piece 27 and its tile/attr to pieces 24-26 (piece 27's is not written), mirrors pieces 0-2
; vertically into 9-11 (y' = -16 - y, v-flip), pieces 3-5 horizontally into 12-14, vertically into
; 18-20 and both ways into 21-23, pieces 6-8 horizontally into 15-17. In: X = actor. Out: X =
; actor / 2. RTL.
Sprite_BuildMirroredPieces:
    rep #$20
    .a16
    txa
    lsr a
    tax
    lda a:.loword(spritePieceBuffers+38),x
    sta a:.loword(spritePieceBuffers+98),x
    sta a:.loword(spritePieceBuffers+102),x
    sta a:.loword(spritePieceBuffers+106),x
    lda a:.loword(spritePieceBuffers+36),x
    sta a:.loword(spritePieceBuffers+108),x
    lda a:.loword(spritePieceBuffers),x
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+36),x
    lda a:.loword(spritePieceBuffers+2),x
    eor #$8000
    sta a:.loword(spritePieceBuffers+38),x
    lda a:.loword(spritePieceBuffers+4),x
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+40),x
    lda a:.loword(spritePieceBuffers+6),x
    eor #$8000
    sta a:.loword(spritePieceBuffers+42),x
    lda a:.loword(spritePieceBuffers+8),x
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+44),x
    lda a:.loword(spritePieceBuffers+10),x
    eor #$8000
    sta a:.loword(spritePieceBuffers+46),x
    lda a:.loword(spritePieceBuffers+12),x
    pha
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+72),x
    pla
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers+48),x
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+84),x
    lda a:.loword(spritePieceBuffers+14),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+50),x
    eor #$C000
    sta a:.loword(spritePieceBuffers+74),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+86),x
    lda a:.loword(spritePieceBuffers+16),x
    pha
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+76),x
    pla
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers+52),x
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+88),x
    lda a:.loword(spritePieceBuffers+18),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+54),x
    eor #$C000
    sta a:.loword(spritePieceBuffers+78),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+90),x
    lda a:.loword(spritePieceBuffers+20),x
    pha
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+80),x
    pla
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers+56),x
    clc
    adc #$0F00
    eor #$FF00
    sta a:.loword(spritePieceBuffers+92),x
    lda a:.loword(spritePieceBuffers+22),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+58),x
    eor #$C000
    sta a:.loword(spritePieceBuffers+82),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+94),x
    lda a:.loword(spritePieceBuffers+24),x
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers+60),x
    lda a:.loword(spritePieceBuffers+26),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+62),x
    lda a:.loword(spritePieceBuffers+28),x
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers+64),x
    lda a:.loword(spritePieceBuffers+30),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+66),x
    lda a:.loword(spritePieceBuffers+32),x
    sep #$20
    .a8
    clc
    adc #$0F
    eor #$FF
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers+68),x
    lda a:.loword(spritePieceBuffers+34),x
    eor #$4000
    sta a:.loword(spritePieceBuffers+70),x
    rtl

; Applies the refresh flags returned by Combat_UpdateActor (code 4) to actor X. Bit 0 (type
; changed): Actor_ClearActionState, Ai_StartFar, HUD icons for characters, Actor_LoadPalette,
; Object_LoadTypeRecord, Actor_LoadAttackRecordFar. Bit 2: baseColorSet = 0, Actor_ClearActionState,
; Actor_LoadWeaponGraphicsFar. Bit 1 (status changed): Y high bit 7 -> clears the action (charge
; too for characters); a downed character drops its controller (Controller_ToggleCharacterFar);
; with all three characters down or absent, Event_TriggerFar $07FF. Else Y high bit 5 ->
; Actor_LoadPalette; a change in status+1 bits $41 or status bits $60 hands a character to the AI
; (controllerMask -> heldControllerMask, Ai_StartFar) or back to its controller.
; In: A 8-bit = flags, X = actor, Y = status change (high = status+1 bits, low = status bits).
Actor_ApplyRefreshFlags:
    phy
    .a8
    bit #$01
    beq @notTypeChange
    pha
    phx
    jsr Actor_ClearActionState
    sep #$20
    lda a:.loword(actors+Actor::typeId),x
    jsl Ai_StartFar
    plx
    .i16
    cpx #3*.sizeof(Actor)
    bcs @reloadType
    phx
    phb
    lda #$00
    pha
    plb
    jsl Hud_LoadIconTilesSyncedFar
    plb
    rep #$10
    plx
@reloadType:
    jsr Actor_LoadPalette
    jsr Object_LoadTypeRecord
    jsl Actor_LoadAttackRecordFar
    sep #$20
    pla
@notTypeChange:
    bit #$04                            ; bit 2: reload weapon tiles
    beq @testStatus
    pha
    phx
    stz a:.loword(actors+Actor::baseColorSet),x
    jsr Actor_ClearActionState
    jsl Actor_LoadWeaponGraphicsFar
    sep #$20
    plx
    pla
@testStatus:
    ply
    bit #$02
    bne @statusChange
@return:
    rts
@statusChange:
    rep #$20                            ; bit 1: status change
    .a16
    tya
    sep #$20
    .a8
    xba
    bpl @otherStatusBits
    jsr Actor_ClearActionState
    cpx #3*.sizeof(Actor)
    bcs @testDown
    jsl Actor_ResetAttackCharge
@testDown:
    lda a:.loword(actors+Actor::status+1),x
    bpl @checkPartyWiped
    stz a:.loword(actors+Actor::aiMoveActive),x
    cpx #3*.sizeof(Actor)
    bcs @return
    lda a:.loword(actors+Actor::controllerMask),x
    bne @dropController
    lda a:.loword(actors+Actor::heldControllerMask),x
    beq @checkPartyWiped
@dropController:
    stz a:.loword(actors+Actor::controllerMask),x
    stz a:.loword(actors+Actor::heldControllerMask),x
    phx
    sep #$10
    .i8
    dec a
    cmp #$03
    bcc @haveController
    lda #$02
@haveController:
    tax
    stz z:controllerCharMask,x
    jsl Controller_ToggleCharacterFar
    rep #$10
    .i16
    plx
@checkPartyWiped:
    lda a:.loword(actors+Actor::slotState) ; all three characters down or absent -> event $7FF
    beq @testChar1
    bmi @testChar1
    lda a:.loword(actors+Actor::status+1)
    bpl @done
@testChar1:
    lda a:.loword(actors+$200+Actor::slotState)
    beq @testChar2
    bmi @testChar2
    lda a:.loword(actors+$200+Actor::status+1)
    bpl @done
@testChar2:
    lda a:.loword(actors+$400+Actor::slotState)
    beq @partyWiped
    bmi @partyWiped
    lda a:.loword(actors+$400+Actor::status+1)
    bpl @done
@partyWiped:
    phx
    rep #$20
    .a16
    stz z:eventTriggerActor
    lda #$07FF
    jsl Event_TriggerFar
    rep #$10
    plx
@done:
    rts
@otherStatusBits:
    .a8
    bit #$20
    beq @testControlStatus
    pha
    xba
    pha
    jsr Actor_LoadPalette
    sep #$20
    pla
    xba
    pla
@testControlStatus:
    bit #$41
    bne @controlStatusChanged
    xba
    bit #$60
    beq @noControlChange
@controlStatusChanged:
    cpx #3*.sizeof(Actor)
    bcs @keepState
    lda a:.loword(actors+Actor::status+1),x
    bit #.hibyte(STATUS_SPACED_OUT|STATUS_ENGULFED)
    bne @lostControl
    lda a:.loword(actors+Actor::status),x
    bit #STATUS_FROZEN|STATUS_PETRIFIED
    beq @regainControl
@lostControl:
    lda a:.loword(actors+Actor::heldControllerMask),x
    bne @keepState
    lda a:.loword(actors+Actor::controllerMask),x
    bne @giveToAi
@keepState:
    rts
@giveToAi:
    sta a:.loword(actors+Actor::heldControllerMask),x
    stz a:.loword(actors+Actor::controllerMask),x
    stz a:.loword(actors+Actor::aiWaitAnimEnd),x
    stz a:.loword(actors+Actor::aiMoveFrames),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    phx
    lda a:.loword(actors+Actor::typeId),x
    jsl Ai_StartFar
    plx
    rts
@regainControl:
    lda a:.loword(actors+Actor::heldControllerMask),x
    bne @restoreController
@noRegain:
    rts
@restoreController:
    stz a:.loword(actors+Actor::heldControllerMask),x
    sta z:regainControllerMask
    lda a:.loword(actors+Actor::controllerMask),x
    bne @noRegain
    lda #$00
    xba
    lda z:regainControllerMask
    dec a
    cmp #$03
    bcc @haveControllerIndex
    lda #$02
@haveControllerIndex:
    tay
    lda a:controllerCharMask,y
    beq @noRegain
    lda z:regainControllerMask
    sta a:.loword(actors+Actor::controllerMask),x
    stz a:.loword(actors+Actor::diagonalMove),x
    phx
    pla
    pla
    bne @storeCharBit
    lda #$01
@storeCharBit:
    sta a:controllerCharMask,y
@noControlChange:
    rts

; Stops actor X (Actor_StopMotion) and clears actionKind, animId, effectPieceCount, effectState,
; weaponTrailActive, aiWaitAnimEnd, aiMoveFrames and moveTimer. Expects A 8-bit (its sep #$20 is skipped
; when effectState is 0).
Actor_ClearActionState:
    jsr Actor_StopMotion
    lda a:.loword(actors+Actor::effectState),x
    beq @clearFields
    sep #$20
    .a8
@clearFields:
    stz a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::animId),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    stz a:.loword(actors+Actor::effectState),x
    stz a:.loword(actors+Actor::weaponTrailActive),x
    stz a:.loword(actors+Actor::aiWaitAnimEnd),x
    stz a:.loword(actors+Actor::aiMoveFrames),x
    stz a:.loword(actors+Actor::moveTimer),x
    rts
