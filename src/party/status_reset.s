; party/status_reset.s
; C2:AFD0-C2:B091  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Party_ClearBarrelStatusFar, Actor_ResetAttackCharge, Party_StopIfIdle

; Party_ClearCharacterBarrelStatus for characters 0-2 (far body of Party_ClearBarrelStatus, which sets DB = $7E). RTL.
Party_ClearBarrelStatusFar:
    .i16
    ldx #$0000
    jsr Party_ClearCharacterBarrelStatus
    ldx #$0200
    jsr Party_ClearCharacterBarrelStatus
    ldx #$0400
    jsr Party_ClearCharacterBarrelStatus
    rtl

; Ends the Barrel status of an active character: when status+1 bit 2 (STATUS_BARREL) is set and none of
; $C1, clears it; then, with effectState = 0, cancels actionKind and animId (unless actionKind is 0 or
; $20), sets animKey = $FF and reloads the weapon graphics (Actor_LoadWeaponGraphicsFar).
; In: X = actor (16-bit). Leaves 8-bit A. RTS.
Party_ClearCharacterBarrelStatus:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @done
    bmi @done
    lda a:.loword(actors+Actor::status+1),x
    bit #.hibyte(STATUS_SPACED_OUT|STATUS_ENGULFED|STATUS_DEAD)
    beq @testBarrel
@done:
    rts
@testBarrel:
    bit #.hibyte(STATUS_BARREL)
    beq @done
    eor #.hibyte(STATUS_BARREL)
    sta a:.loword(actors+Actor::status+1),x
    lda a:.loword(actors+Actor::effectState),x
    bne @done
    lda a:.loword(actors+Actor::actionKind),x
    beq @reloadGraphics
    cmp #ACTION_SWING
    beq @reloadGraphics
    stz a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::animId),x
@reloadGraphics:
    lda #ANIM_KEY_RESTART
    sta f:actors+Actor::animKey,x
    phx
    jsl Actor_LoadWeaponGraphicsFar
    plx
    rts

; Ends an attack charge (Ai_RunAndApplyAction action 7, Actor_ApplyRefreshFlags): clears aiHoldCharge
; (the AI hold-charge flag), chargeGauge and attackLevel; for a character with attackRecoveryTimer = 0
; also resets its hudCharacters entry (+0..+4 = 0, +6 = $2817). In: X = actor, 8-bit A,
; 16-bit X. Y preserved. RTL.
Actor_ResetAttackCharge:
    stz a:.loword(actors+Actor::aiHoldCharge),x
    stz a:.loword(actors+Actor::chargeGauge),x
    stz a:.loword(actors+Actor::chargeGauge+1),x
    stz a:.loword(actors+Actor::attackLevel),x
    .i16
    cpx #3*.sizeof(Actor)
    bcs @done
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    bne @done
    rep #$20
    .a16
    txa
    xba
    asl a
    asl a
    asl a
    phy
    tay
    lda #$2817
    sta a:hudCharacters+6,y
    lda #$0000
    sta a:hudCharacters,y
    sta a:hudCharacters+2,y
    sta a:hudCharacters+3,y
    ply
    sep #$20
    .a8
@done:
    rtl

; Stops the party if all are idle. Out: carry set when any character is busy (effectState
; nonzero); otherwise zeroes their speeds and padButtons, carry clear. Leaves 8-bit A, 16-bit X/Y. RTL.
Party_StopIfIdle:
    rep #$10
    .i16
    ldx #$0400
@nextCharacter:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @skipCharacter
    bmi @skipCharacter
    lda a:.loword(actors+Actor::effectState),x
    bne @busy
@skipCharacter:
    rep #$20
    .a16
    txa
    sec
    sbc #.sizeof(Actor)
    tax
    bpl @nextCharacter
    stz a:.loword(actors+Actor::xSpeed)
    stz a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    stz a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    stz a:.loword(actors+Actor::zSpeed)
    stz a:.loword(actors+1*.sizeof(Actor)+Actor::zSpeed)
    stz a:.loword(actors+2*.sizeof(Actor)+Actor::zSpeed)
    sep #$20
    .a8
    stz a:.loword(actors+Actor::padButtons)
    stz a:.loword(actors+$200+Actor::padButtons)
    stz a:.loword(actors+$400+Actor::padButtons)
    clc
    rtl
@busy:
    sec
    rtl
