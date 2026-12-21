; actor/combat_gate.s
; C1:8089-C1:810E  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Actor_UpdateCombatIfActive, Actor_RunCombatUpdate

; Per-frame combat gate (Actor_UpdateAnimation): returns (rtl) during a map change or bg3SceneState,
; partyScriptControl bit 7, mapChangeFlags bit 2, for the actor held by a running event
; (eventTriggerActor for characters, eventOtherActor for objects), and for objects unless
; mapEntityMode bit 7. Otherwise falls through into Actor_RunCombatUpdate with A = 0.
; In: X = actor, D = $0000.
Actor_UpdateCombatIfActive:
    sep #$20
    .a8
    lda z:bg3SceneState
    ora z:mapChangeState
    bne @return
    lda z:partyScriptControl
    bmi @return
    lda z:mapChangeFlags
    and #MAP_CHANGE_MODE7_SCENE
    bne @return
    lda z:eventState
    beq @testMapMode
    .i16
    cpx #3*.sizeof(Actor)
    bcc @testTriggerActor
    cpx z:eventOtherActor
    bne @testMapMode
    beq @return
@testTriggerActor:
    cpx z:eventTriggerActor
    beq @return
@testMapMode:
    bit z:mapEntityMode
    bmi @run
    cpx #3*.sizeof(Actor)
    bcc @run
@return:
    rtl
@run:
    lda #$00

; Runs Stub_Combat_UpdateActor for actor X and acts on its result code A: 0 nothing; 1 number
; pop-up (returned X = colour set -> effectColorSet, Y = number); 2 hit reaction (animId = B | $80,
; Actor_ResetAttackIfActive, actionKind = $40, xSpeed/ySpeed 0, animKey = $FF); 3 redraw the HUD
; numbers; 4 Actor_ApplyRefreshFlags when returned X & $0F. In: X = actor (kept). RTL.
Actor_RunCombatUpdate:
    phx
    jsl Stub_Combat_UpdateActor
    sep #$20
    .a8
    cmp #$00
    beq @done
    cmp #$01
    bne @notNumber
    txa
    plx
    sta a:.loword(actors+Actor::effectColorSet),x
    sty z:popupNumber
    jsr Effect_StartNumberPopup
    rtl
@notNumber:
    cmp #$02                            ; code 2: hit reaction
    bne @notReaction
    plx
    xba
    ora #$80
    sta a:.loword(actors+Actor::animId),x
    jsr Actor_ResetAttackIfActive
    lda #$40
    sta a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    lda #ANIM_KEY_RESTART
    sta a:.loword(actors+Actor::animKey),x
    rtl
@notReaction:
    cmp #$03                            ; code 3: HUD numbers changed
    bne @notHudChange
    jsr Hud_RedrawNumbers
    rep #$10
    .i16
    plx
@return:
    rtl
@notHudChange:
    cmp #$04                            ; code 4: refresh flags in the low nibble
    bne @done
    txa
    plx
    bit #$0F
    beq @return
    jsr Actor_ApplyRefreshFlags
    rtl
@done:
    plx
    rtl
