; magic/mp_and_mana_magic.s
; C0:3F69-C0:4004
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Spell_CheckMpCost, Spell_HandleOrbOrManaMagic

; Second half of Spell_BeginCast (entered by JML with the hardware product spell * 64
; ready): compares the caster's MP with the spell's cost (spell byte $3F); when it is
; enough queues the "<spell> Lv n" message. Returns through Combat_RestoreAndReturnFar.
; Out: A = $FF not enough MP, 0 otherwise.
Spell_CheckMpCost:
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    tax
    lda #$0000
    sep #$20
    .a8
    lda f:Stats_Spells+63,x
    ldx z:<sourceActor
    sta z:<cmMpCost
    lda a:.loword(actors+Actor::mp),x
    sec
    sbc z:<cmMpCost
    bpl @enoughMp
    lda #$FF
    bra Combat_RestoreAndReturnFar
@enoughMp:
    jsl BattleMsg_QueueSpellLevel
    lda #$00
    bra Combat_RestoreAndReturnFar

; Called when a spell effect ends on its target (Effect_RestoreTargetState, through the jump
; table). In: X = target, Y = caster (swapped by Combat_SetActorPair, so inside X = caster,
; Y = target). Clears both hitCooldowns. An ACTOR_KIND_ORB_OR_CHEST target stores the caster's
; spellId in its level byte and triggers the event in its objectEvent & $FFF
; (Stub_Event_TriggerFarResetDP). A Mana Magic spell ($20, $23) with both Mana Magic timers
; running gives character 0 the Mana Sword (WEAPON_MANA_SWORD, old weapon saved in
; manaSwordSavedWeapon), reselects its attack record, recalculates and triggers event 8. RTL.
Spell_HandleOrbOrManaMagic:
    phd
    phb
    php
    jsl Combat_SetActorPairFar
    .a8
    lda #$00
    sta a:.loword(actors+Actor::hitCooldown),x
    sta a:.loword(actors+Actor::hitCooldown),y
    lda a:.loword(actors+Actor::kindFlags),y
    bit #ACTOR_KIND_ORB_OR_CHEST
    beq @checkManaMagic
    lda a:.loword(actors+Actor::spellId),x
    sta a:.loword(actors+Actor::level),y
    rep #$20
    .a16
    lda a:.loword(actors+Actor::objectEvent),y
    and #$0FFF
    jsl Stub_Event_TriggerFarResetDP
    bra Combat_RestoreAndReturnFar
@checkManaMagic:
    ldx z:<subjectActor
    lda a:.loword(actors+Actor::spellId),x
    .a8
    cmp #$20
    beq @checkTimerB
    cmp #$23
    beq @checkTimerB
    bra Combat_RestoreAndReturnFar
@checkTimerB:
    lda a:.loword(manaMagicTimerB)
    bne @checkTimerA
    bra Combat_RestoreAndReturnFar
@checkTimerA:
    lda a:.loword(manaMagicTimerA)
    bne @equipManaSword
    bra Combat_RestoreAndReturnFar
@equipManaSword:
    .i16
    ldx #$0000
    lda a:.loword(actors+Actor::weapon)
    cmp #WEAPON_MANA_SWORD
    beq @setWeapon
    sta a:.loword(manaSwordSavedWeapon)
    lda #WEAPON_MANA_SWORD
@setWeapon:
    sta a:.loword(actors+Actor::weapon)
    jsl Combat_SelectAttackRecordFar
    jsl Stats_Recalculate
    rep #$20
    .a16
    lda #$0008
    jsl Stub_Event_TriggerFarResetDP
    bra Combat_RestoreAndReturnFar

; Shared epilogue: PLP / PLB / PLD / RTL.
Combat_RestoreAndReturnFar:
    plp
    plb
    pld
    rtl
