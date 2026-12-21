; combat/damage.s
; C0:4004-C0:419C
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Combat_ApplyPendingChanges, Combat_KillMonster

; Applies one pending change of the subject per frame, first match wins: pendingHeal
; (capped 999) to HP; pendingDamage (999) to barrierHp when the barrier is up (combatFlags
; bit 4) and weaponHitBy is set (plays sound $2F, drops the barrier at 0, no hpChangeKind),
; else to HP (Combat_OnHpZero at 0); pendingMpGain (99); pendingMpLoss (99). Sets hpChangeKind /
; hpChangeValue and queues the reaction. Skipped while a reaction or an hpChangeKind is
; pending, effectState has an $E0 bit, or the actor is dead. In: X = subjectActor, D = $0300.
Combat_ApplyPendingChanges:
    lda a:.loword(actors+Actor::reaction),x
    bpl @done
    lda a:.loword(actors+Actor::hpChangeKind),x
    bne @done
    lda a:.loword(actors+Actor::effectState),x
    .a8
    bit #EFFECT_STATE_MASK
    bne @done
    lda a:.loword(actors+Actor::status+1),x
    bpl @checkHeal
@done:
    rts
@checkHeal:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::pendingHeal),x
    beq @checkDamage
    lda #$03E7
    cmp a:.loword(actors+Actor::pendingHeal),x
    bcs @healCapped
    sta a:.loword(actors+Actor::pendingHeal),x
@healCapped:
    lda a:.loword(actors+Actor::pendingHeal),x
    clc
    adc a:.loword(actors+Actor::hp),x
    cmp a:.loword(actors+Actor::hpMax),x
    bcc @storeHp
    lda a:.loword(actors+Actor::hpMax),x
@storeHp:
    sta a:.loword(actors+Actor::hp),x
    lda a:.loword(actors+Actor::pendingHeal),x
    sta a:.loword(actors+Actor::hpChangeValue),x
    stz a:.loword(actors+Actor::pendingHeal),x
    sep #$20
    .a8
    jsr Combat_QueueHealReaction
    lda #HP_CHANGE_HP_GAINED
    sta a:.loword(actors+Actor::hpChangeKind),x
    rts
@checkDamage:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::pendingDamage),x
    bne @capDamage
    jmp @checkMpGain
@capDamage:
    lda #$03E7
    cmp a:.loword(actors+Actor::pendingDamage),x
    bcs @checkBarrier
    sta a:.loword(actors+Actor::pendingDamage),x
@checkBarrier:
    lda a:.loword(actors+Actor::buffs),x ; 16-bit read: the high byte is combatFlags
    bit #COMBAT_FLAG_BARRIER<<8
    beq @damageHp
    sep #$20
    .a8
    lda a:.loword(actors+Actor::weaponHitBy),x
    bmi @damageHp
    lda a:.loword(actors+Actor::hitSound),x
    pha
    lda #$2F
    sta a:.loword(actors+Actor::hitSound),x
    jsr Combat_PlayHitSound
    pla
    sta a:.loword(actors+Actor::hitSound),x
    rep #$20
    .a16
    lda a:.loword(actors+Actor::barrierHp),x
    sec
    sbc a:.loword(actors+Actor::pendingDamage),x
    bcs @storeBarrier
    lda #$0000
@storeBarrier:
    sta a:.loword(actors+Actor::barrierHp),x
    bne @barrierDone
    lda #$FFFF ^ (COMBAT_FLAG_BARRIER<<8)
    and a:.loword(actors+Actor::buffs),x ; 16-bit: clears COMBAT_FLAG_BARRIER in combatFlags, the high byte
    sta a:.loword(actors+Actor::buffs),x
@barrierDone:
    rep #$20
    stz a:.loword(actors+Actor::pendingDamage),x
    sep #$20
    .a8
    rts
@damageHp:
    sep #$20
    jsr Combat_PlayHitSound
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hp),x
    sec
    sbc a:.loword(actors+Actor::pendingDamage),x
    bcs @storeHpLeft
    lda #$0000
@storeHpLeft:
    sta a:.loword(actors+Actor::hp),x
    bne @reportDamage
    jsr Combat_OnHpZero
@reportDamage:
    rep #$20
    lda a:.loword(actors+Actor::pendingDamage),x
    sta a:.loword(actors+Actor::hpChangeValue),x
    sta z:<damageAmount
    stz a:.loword(actors+Actor::pendingDamage),x
    sep #$20
    .a8
    jsr Combat_QueueDamageReaction
    lda #HP_CHANGE_HP_LOST
    sta a:.loword(actors+Actor::hpChangeKind),x
    rts
@checkMpGain:
    sep #$20
    lda a:.loword(actors+Actor::pendingMpGain),x
    beq @checkMpLoss
    lda #$63
    cmp a:.loword(actors+Actor::pendingMpGain),x
    bcs @mpGainCapped
    sta a:.loword(actors+Actor::pendingMpGain),x
@mpGainCapped:
    lda a:.loword(actors+Actor::pendingMpGain),x
    clc
    adc a:.loword(actors+Actor::mp),x
    bcc @clampMpMax
    lda #$63
@clampMpMax:
    cmp a:.loword(actors+Actor::mpMax),x
    bcc @storeMp
    lda a:.loword(actors+Actor::mpMax),x
@storeMp:
    sta a:.loword(actors+Actor::mp),x
    lda a:.loword(actors+Actor::pendingMpGain),x
    sta a:.loword(actors+Actor::hpChangeValue),x
    stz a:.loword(actors+Actor::hpChangeValue+1),x
    stz a:.loword(actors+Actor::pendingMpGain),x
    sep #$20
    jsr Combat_QueueHealReaction
    lda #HP_CHANGE_MP_GAINED
    sta a:.loword(actors+Actor::hpChangeKind),x
    rts
@checkMpLoss:
    lda a:.loword(actors+Actor::pendingMpLoss),x
    beq @nothingPending
    lda #$63
    cmp a:.loword(actors+Actor::pendingMpLoss),x
    bcs @mpLossCapped
    sta a:.loword(actors+Actor::pendingMpLoss),x
@mpLossCapped:
    lda a:.loword(actors+Actor::pendingMpLoss),x
    sta z:<pcMpLoss
    lda a:.loword(actors+Actor::mp),x
    sec
    sbc z:<pcMpLoss
    bcs @storeMpLeft
    lda #$00
@storeMpLeft:
    sta a:.loword(actors+Actor::mp),x
    lda a:.loword(actors+Actor::pendingMpLoss),x
    sta z:<damageAmount
    stz z:<(damageAmount+1)
    sta a:.loword(actors+Actor::hpChangeValue),x
    stz a:.loword(actors+Actor::hpChangeValue+1),x
    stz a:.loword(actors+Actor::pendingMpLoss),x
    jsr Combat_QueueMpLossReaction
    lda #HP_CHANGE_MP_LOST
    sta a:.loword(actors+Actor::hpChangeKind),x
    rts
@nothingPending:
    rts

; Plays the subject's hitSound, panned by the high nibble of screenX.
Combat_PlayHitSound:
    .a8
    lda #SOUND_CMD_PLAY_SFX
    sta a:soundCommand
    lda a:.loword(actors+Actor::hitSound),x
    sta a:soundOperands
    lda #$0F
    sta a:soundOperands+1
    lda a:.loword(actors+Actor::screenX),x
    and #$F0
    bne @setPan
    inc a
@setPan:
    sta a:soundOperands+2
    jsl Sound_Command
    rts

; Kills a monster outright: clears the transient combat state (Combat_ClearTransientState),
; runs Monster_HandleDefeat, clears combatEvents bit 7 and the pendingHits of the three
; characters. In: X = monster (copied to Y, so the monster is both source and subject of
; Combat_SetActorPair; the caller's Y is ignored). RTL (jump-table slot).
Combat_KillMonster:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    txy
    jsr Combat_SetActorPair
    jsl Combat_ClearTransientState
    ldx z:<subjectActor
    jsr Monster_HandleDefeat
    lda z:<combatEvents
    .a8
    and #$FF ^ COMBAT_EVENT_BOSS_DIED
    sta z:<combatEvents
    stz a:.loword(actors+Actor::pendingHits)
    stz a:.loword(actors+$200+Actor::pendingHits)
    stz a:.loword(actors+$400+Actor::pendingHits)
    plp
    plb
    pld
    rtl
