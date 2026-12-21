; magic/entry.s
; C1:8000-C1:8089  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Stub_Event_TriggerFarResetDP, Stub_AnimScript_ExecCmdFar, Stub_Gfx_ExpandTilesWithColorSet
.export Stub_Spell_CastFar, Actor_ShowNumberFar

; Stub: jmp Event_TriggerFarResetDP (used by the orb/mana-magic code, set-up objects and treasure
; code to start an event).
Stub_Event_TriggerFarResetDP:
    jmp Event_TriggerFarResetDP

; Stub: jmp AnimScript_ExecCmdFar.
Stub_AnimScript_ExecCmdFar:
    jmp AnimScript_ExecCmdFar

; Stub: jmp Gfx_ExpandTilesForActor. No caller found in the ROM.
Stub_Gfx_ExpandTilesForActor:
    jmp Gfx_ExpandTilesForActor

; Stub: jmp Gfx_ExpandTilesWithColorSet (used by Fx_ExpandEffectTiles).
Stub_Gfx_ExpandTilesWithColorSet:
    jmp Gfx_ExpandTilesWithColorSet

; Stub: jmp Actor_StartActionAnim. No direct jsl found; kept with the table.
; Never runs: nothing calls this stub.
Stub_Actor_StartActionAnim:
    jmp Actor_StartActionAnim

; Stub: jmp Spell_CastFar (used by set-up objects and boss casters).
Stub_Spell_CastFar:
    jmp Spell_CastFar

; Stub: jmp Map_DrawScreenFarResetDP. No direct jsl found; kept with the table.
; Never runs: nothing calls this stub.
Stub_Map_DrawScreenFarResetDP:
    jmp Map_DrawScreenFarResetDP

; Starts a damage/heal number pop-up over actor X (Effect_StartNumberPopup), unless
; partyScriptControl bit 7. In: A low byte = colour set (-> effectColorSet), X = actor, Y = number
; (-> popupNumber). Also sets weaponTrailActive = 1. Sets D = $0000 and DB = $7E;
; restores P, D and DB. RTL.
Actor_ShowNumberFar:
    jmp @start
@start:
    php
    phd
    phb
    sep #$20
    .a8
    xba
    lda #$00
    pha
    pha
    pld
    bit z:partyScriptControl
    bmi @done
    lda #$7E
    pha
    plb
    xba
    sta a:.loword(actors+Actor::effectColorSet),x
    lda #$01
    sta a:.loword(actors+Actor::weaponTrailActive),x
    sty z:popupNumber
    jsr Effect_StartNumberPopup
@done:
    plb
    pld
    plp
    rtl

; Far wrapper (via Stub_Map_DrawScreenFarResetDP): D = $0000 and DB = $00, then Map_DrawScreenFar;
; restores P, D and DB. RTL.
; Never runs: reached only through Stub_Map_DrawScreenFarResetDP, which nothing calls.
Map_DrawScreenFarResetDP:
    php
    phb
    phd
    rep #$20
    .a16
    lda #$0000
    tcd
    sep #$20
    .a8
    pha
    plb
    jsl Map_DrawScreenFar
    pld
    plb
    plp
    rtl

; Far wrapper (via Stub_Actor_StartActionAnim): starts action animation A for actor X: animId = A,
; xSpeed/ySpeed 0, Actor_StopMotion, actionKind = $40, aiWaitAnimEnd = $80. Expects DB = $7E (it does not
; set D or DB). In: A low byte = animId, X = actor. Y and P preserved. RTL.
; Never runs: reached only through Stub_Actor_StartActionAnim, which nothing calls.
Actor_StartActionAnim:
    php
    phy
    sep #$20
    .a8
    sta a:.loword(actors+Actor::animId),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    jsr Actor_StopMotion
    lda #$40
    sta a:.loword(actors+Actor::actionKind),x
    lda #$80
    sta a:.loword(actors+Actor::aiWaitAnimEnd),x
    ply
    plp
    rtl

; Far wrapper (via Stub_Spell_CastFar): D = $0000, DB = $7E, then Spell_StartCasting and
; Spell_StartEffect; restores P, D and DB. RTL.
Spell_CastFar:
    php
    phb
    phd
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda #$0000
    tcd
    jsr Spell_StartCasting
    jsl Spell_StartEffect
    pld
    plb
    plp
    rtl
