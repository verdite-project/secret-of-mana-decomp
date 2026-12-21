; combat/status.s
; C8:E301-C8:E6D4
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C8_2"

.export Combat_ApplyStatus, Combat_SelectAttackRecordFar

; Applies inflictStatus (minus statusProtect, which is also stripped from the current status) to
; actor X and settles the result: revival (Combat_OnRevive), death (only STATUS_DEAD kept),
; conflicting statuses, timers (statusDuration = effectPower / 4 - magicDefense / 2, at least
; 20), a cleared confusion (Combat_ApplyConfusionControlsFar), stats, statusTickCounter = 5, form
; and attack record; queues the status messages while any character is present and alive.
; Returns at once when nothing changed. In: X = actor, D = $0300. Out: newStatus = bits that
; took effect; inflictStatus = 0; a new frozen, petrified, spaced-out, barrel or engulfed status
; sets kindFlags bit 1. A 8-bit on return. RTL.
Combat_ApplyStatus:
    rep #$20
    .a16
    stz z:<newStatus
    lda z:<inflictStatus
    ora z:<newStatus
    sta z:<newStatus
    lda a:.loword(actors+Actor::statusProtect),x
    eor #$FFFF
    sta z:<saProtectMask
    and z:<newStatus
    sta z:<newStatus
    stz z:<inflictStatus
    ora a:.loword(actors+Actor::status),x
    and z:<saProtectMask
    sta a:.loword(actors+Actor::status),x
    lda a:.loword(actors+Actor::statusApplied),x
    sta z:<saApplied
    eor #$FFFF ^ STATUS_FLINCH
    and a:.loword(actors+Actor::status),x
    ora z:<newStatus
    sta z:<newStatus
    lda a:.loword(actors+Actor::status),x
    and #$FFFF ^ STATUS_FLINCH
    cmp a:.loword(actors+Actor::statusApplied),x
    bne @statusChanged
    lda z:<newStatus
    bne @settleStatus
    sep #$20
    .a8
    rtl
@statusChanged:
    lda a:.loword(actors+Actor::refreshFlags),x
    .a16
    ora #REFRESH_STATUS
    sta a:.loword(actors+Actor::refreshFlags),x
@settleStatus:
    lda #$FFFF
    sta z:<saNoReaction
    lda a:.loword(actors+Actor::status),x
    eor #$FFFF
    and a:.loword(actors+Actor::statusApplied),x
    sta z:<saCleared
    bpl @checkDead
    jsr Combat_OnRevive
    rep #$20
@checkDead:
    lda a:.loword(actors+Actor::status),x
    bpl @checkNewDeath
    and #STATUS_DEAD
    sta a:.loword(actors+Actor::status),x
    lda z:<newStatus
    and #STATUS_DEAD
    sta z:<newStatus
@checkNewDeath:
    lda z:<newStatus
    bpl @resolveConflicts
    lda #STATUS_DEAD
    sta z:<newStatus
    sta a:.loword(actors+Actor::status),x
    stz z:<saNoReaction
@resolveConflicts:
    lda a:.loword(actors+Actor::status),x
    and #$FFFF ^ STATUS_FLINCH
    sta a:.loword(actors+Actor::statusApplied),x
    jsr Combat_ResolveImmobileStatus
    jsr Combat_ResolveFormStatus
    jsr Combat_ResolvePoisonStatus
    lda z:<newStatus
    and a:.loword(actors+Actor::status),x
    sta z:<newStatus
    bit #STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_BARREL|STATUS_ENGULFED
    beq @statusDuration
    lda a:.loword(actors+Actor::kindFlags),x
    ora #$0002
    sta a:.loword(actors+Actor::kindFlags),x
@statusDuration:
    lda a:.loword(actors+Actor::magicDefense),x
    lsr a
    sta z:<sdResist
    lda z:<effectPower
    lsr a
    lsr a
    sec
    sbc z:<sdResist
    sep #$20
    .a8
    bpl @clampDuration
    lda #$00
@clampDuration:
    cmp #$14
    bcs @storeDuration
    lda #$14
@storeDuration:
    sta z:<statusDuration
    lda z:<(newStatus+1)
    bit #.hibyte(STATUS_POISONED|STATUS_ENGULFED)
    beq @checkForm
    lda z:<statusDuration
    sta a:.loword(actors+Actor::poisonTimer),x
    lda z:<(newStatus+1)
@checkForm:
    bit #.hibyte(STATUS_BARREL|STATUS_TRANSFORMED|STATUS_MOOGLE)
    beq @checkConfusion
    lda z:<statusDuration
    sta a:.loword(actors+Actor::formTimer),x
@checkConfusion:
    rep #$20
    .a16
    lda z:<newStatus
    bit #STATUS_CONFUSED|STATUS_SPACED_OUT
    sep #$20
    .a8
    beq @checkImmobile
    lda z:<statusDuration
    sta a:.loword(actors+Actor::confusionTimer),x
@checkImmobile:
    lda z:<newStatus
    bit #$FF ^ (STATUS_FLINCH|STATUS_CONFUSED)
    beq @checkReaction
    lda z:<statusDuration
    sta a:.loword(actors+Actor::immobileTimer),x
@checkReaction:
    lda z:<saNoReaction
    bne @checkConfusionCleared
    lda #REACTION_NONE
    sta a:.loword(actors+Actor::reaction),x
@checkConfusionCleared:
    lda z:<saCleared
    bpl @recalculate
    jsl Combat_ApplyConfusionControlsFar
@recalculate:
    jsl Stats_Recalculate
    sep #$20
    lda #$05
    sta a:.loword(actors+Actor::statusTickCounter),x
    jsr Combat_UpdateStatusForm
    jsr Combat_SelectAttackRecord
    lda z:<combatEvents
    ora #COMBAT_EVENT_REFRESH_PARTY
    sta z:<combatEvents
    lda a:.loword(actors+Actor::slotState)
    beq @checkCharacter1
    ldy a:.loword(actors+Actor::hp)
    bne @queueMessages
@checkCharacter1:
    lda a:.loword(actors+$200+Actor::slotState)
    beq @checkCharacter2
    ldy a:.loword(actors+$200+Actor::hp)
    bne @queueMessages
@checkCharacter2:
    lda a:.loword(actors+$400+Actor::slotState)
    beq @done
    ldy a:.loword(actors+$400+Actor::hp)
    bne @queueMessages
@done:
    rtl
@queueMessages:
    jsl BattleMsg_QueueStatusChanges
    rtl

; STATUS_DEAD was removed: clears status, newStatus and pendingDamage / pendingMpLoss; a character
; no controller drives restarts its AI (Ai_StartFar, A = $80 + slot). The test compares the
; character's bit (1, 2, 4 for slots 0-2) with each controller's mask & 7, but loads the
; immediates #<controllerCharMask .. +2 ($D9-$DB, & 7 = 1, 2, 3) instead of the three
; controllerCharMask bytes, so slots 0 and 1 never restart and slot 2 always does (an
; immediate load where the RAM bytes were meant).
Combat_OnRevive:
    .a16
    lda #$0000
    sta z:<newStatus
    sta a:.loword(actors+Actor::status),x
    sta z:<rvNoReaction
    sta a:.loword(actors+Actor::pendingDamage),x
    sta a:.loword(actors+Actor::pendingMpLoss),x
    sep #$20
    .a8
    lda a:.loword(actors+Actor::kindFlags),x
    bmi @character
    rts
@character:
    lda z:<subjectSlot
    inc a
    cmp #$03
    bne @storeSlotNumber
    inc a
@storeSlotNumber:
    sta z:<rvCharBit
    lda #<controllerCharMask
    and #$07
    cmp z:<rvCharBit
    beq @done
    lda #<(controllerCharMask+1)
    and #$07
    cmp z:<rvCharBit
    beq @done
    lda #<(controllerCharMask+2)
    and #$07
    cmp z:<rvCharBit
    beq @done
    lda z:<subjectSlot
    clc
    adc #$80
    jsl Ai_StartFar
    ldx z:<subjectActor
@done:
    rts

; Settles the immobilising statuses, first match wins: petrified keeps only the $9AC0 bits and
; sets HP = HP / 2 + 1; frozen keeps only $9AE0; unconscious clears bits 0-3 and STATUS_BARREL
; and sets combatFlags bit 0; immobile uses the same $FBF0 mask, which clears STATUS_IMMOBILE
; itself; tangled clears the flinch bits.
Combat_ResolveImmobileStatus:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #STATUS_PETRIFIED
    beq @checkFrozen
    and #STATUS_PETRIFIED|STATUS_CONFUSED|STATUS_PYGMY|STATUS_TRANSFORMED|STATUS_MOOGLE|STATUS_DEAD
    sta a:.loword(actors+Actor::status),x
    lsr a:.loword(actors+Actor::hp),x
    inc a:.loword(actors+Actor::hp),x
    rts
@checkFrozen:
    bit #STATUS_FROZEN
    beq @checkUnconscious
    and #STATUS_FROZEN|STATUS_PETRIFIED|STATUS_CONFUSED|STATUS_PYGMY|STATUS_TRANSFORMED|STATUS_MOOGLE|STATUS_DEAD
    sta a:.loword(actors+Actor::status),x
    rts
@checkUnconscious:
    bit #STATUS_UNCONSCIOUS
    beq @checkImmobile
    and #$FFFF ^ (STATUS_FLINCH|STATUS_TANGLED|STATUS_IMMOBILE|STATUS_BARREL)
    sta a:.loword(actors+Actor::status),x
    lda a:.loword(actors+Actor::combatFlags),x
    ora #$0001
    sta a:.loword(actors+Actor::combatFlags),x
    rts
@checkImmobile:
    bit #STATUS_IMMOBILE
    beq @checkTangled
    and #$FFFF ^ (STATUS_FLINCH|STATUS_TANGLED|STATUS_IMMOBILE|STATUS_BARREL)
    sta a:.loword(actors+Actor::status),x
    rts
@checkTangled:
    bit #STATUS_TANGLED
    beq @done
    and #$FFFF ^ STATUS_FLINCH
    sta a:.loword(actors+Actor::status),x
@done:
    rts

; Settles the form statuses, first match wins: STATUS_MOOGLE keeps only the $92FF bits (drops
; spaced-out, barrel, transformed, poisoned, engulfed); STATUS_TRANSFORMED is dropped under
; pygmy / frozen / petrified, else keeps only $9A13; STATUS_BARREL is dropped under any $617B
; status. In: X = actor, A 16-bit.
Combat_ResolveFormStatus:
    lda a:.loword(actors+Actor::status),x
    .a16
    bit #STATUS_MOOGLE
    beq @checkTransformed
    and #$FFFF ^ (STATUS_SPACED_OUT|STATUS_BARREL|STATUS_TRANSFORMED|STATUS_POISONED|STATUS_ENGULFED)
    sta a:.loword(actors+Actor::status),x
    rts
@checkTransformed:
    bit #STATUS_TRANSFORMED
    beq @checkBarrel
    bit #STATUS_FROZEN|STATUS_PETRIFIED|STATUS_PYGMY
    bne @dropTransformed
    and #STATUS_FLINCH|STATUS_UNCONSCIOUS|STATUS_PYGMY|STATUS_TRANSFORMED|STATUS_MOOGLE|STATUS_DEAD
    sta a:.loword(actors+Actor::status),x
    rts
@dropTransformed:
    and #$FFFF ^ STATUS_TRANSFORMED
    sta a:.loword(actors+Actor::status),x
    rts
@checkBarrel:
    bit #STATUS_BARREL
    beq @done
    bit #$617B
    beq @done
    and #$FFFF ^ STATUS_BARREL
    sta a:.loword(actors+Actor::status),x
@done:
    rts

; STATUS_ENGULFED clears spaced-out, barrel and poisoned ($DAFF); otherwise STATUS_POISONED is
; dropped under $1860 statuses (moogle, transformed, frozen, petrified). In: X = actor, A 16-bit.
Combat_ResolvePoisonStatus:
    lda a:.loword(actors+Actor::status),x
    .a16
    bit #STATUS_ENGULFED
    beq @checkPoisoned
    and #$FFFF ^ (STATUS_SPACED_OUT|STATUS_BARREL|STATUS_POISONED)
    sta a:.loword(actors+Actor::status),x
    rts
@checkPoisoned:
    bit #STATUS_POISONED
    beq @done
    bit #STATUS_FROZEN|STATUS_PETRIFIED|STATUS_TRANSFORMED|STATUS_MOOGLE
    beq @done
    and #$FFFF ^ STATUS_POISONED
    sta a:.loword(actors+Actor::status),x
@done:
    rts

; Picks typeId from the status. Characters: petrified $EC / frozen $EE (+1 each when also
; pygmy), dead $E4 + slot, moogle baseType + $70 (+3 when pygmy), pygmy baseType + $76, else
; baseType. Monsters: dead unchanged; frozen $83; transformed a random Combat_TransformTypes
; entry (always: REFRESH_TYPE|STATUS|STATS, Stats_Recalculate, attackRecord = weapon or
; weaponAlt), else baseType. Otherwise REFRESH_TYPE is set when typeId changes.
Combat_UpdateStatusForm:
    stz z:<sfVariant
    lda a:.loword(actors+Actor::status+1),x
    .a8
    bit #.hibyte(STATUS_PYGMY)
    beq @checkKind
    inc z:<sfVariant
@checkKind:
    lda a:.loword(actors+Actor::kindFlags),x
    bmi @character
    jmp @monster
@character:
    lda a:.loword(actors+Actor::status),x
    bit #STATUS_PETRIFIED
    beq @checkFrozen
    lda #$EC
    clc
    adc z:<sfVariant
    bra @setType
@checkFrozen:
    bit #STATUS_FROZEN
    beq @checkDead
    lda #$EE
    clc
    adc z:<sfVariant
    bra @setType
@checkDead:
    lda a:.loword(actors+Actor::status+1),x
    bpl @checkMoogle
    lda z:<subjectSlot
    clc
    adc #$E4
    jmp @setType
@checkMoogle:
    bit #.hibyte(STATUS_MOOGLE)
    beq @checkPygmy
    lda a:.loword(actors+Actor::baseType),x
    clc
    adc #$70
    sta z:<sfType
    lda z:<sfVariant
    beq @useMoogleType
    lda z:<sfType
    clc
    adc #$03
    sta z:<sfType
@useMoogleType:
    lda z:<sfType
    bra @setType
@checkPygmy:
    lda z:<sfVariant
    beq @useBaseType
    lda a:.loword(actors+Actor::baseType),x
    clc
    adc #$76
    bra @setType
@useBaseType:
    lda a:.loword(actors+Actor::baseType),x
@setType:
    cmp a:.loword(actors+Actor::typeId),x
    beq @done
    sta a:.loword(actors+Actor::typeId),x
    lda a:.loword(actors+Actor::refreshFlags),x
    ora #REFRESH_TYPE
    sta a:.loword(actors+Actor::refreshFlags),x
@done:
    rts
@monster:
    lda a:.loword(actors+Actor::status+1),x
    bpl @checkMonsterFrozen
    rts
@checkMonsterFrozen:
    lda a:.loword(actors+Actor::status),x
    bit #STATUS_FROZEN
    beq @checkTransformed
    lda #$83
    bra @setType
@checkTransformed:
    lda a:.loword(actors+Actor::status+1),x
    bit #.hibyte(STATUS_TRANSFORMED)
    beq @useBaseType
    sep #$20
    jsl Random_NextLong
    rep #$20
    .a16
    and #$0007
    tax
    sep #$20
    .a8
    lda f:Combat_TransformTypes,x
    ldx z:<subjectActor
    sta a:.loword(actors+Actor::typeId),x
    lda a:.loword(actors+Actor::refreshFlags),x
    ora #REFRESH_TYPE|REFRESH_STATUS|REFRESH_STATS
    sta a:.loword(actors+Actor::refreshFlags),x
    jsl Stats_Recalculate
    lda a:.loword(actors+Actor::weapon),x
    sta z:<sfRecord
    lda a:.loword(actors+Actor::weaponType),x
    bpl @storeRecord
    lda a:.loword(actors+Actor::weaponAlt),x
    sta z:<sfRecord
@storeRecord:
    lda z:<sfRecord
    sta a:.loword(actors+Actor::attackRecord),x

; Shared RTS (also the boss exit of Combat_SelectAttackRecord).
Combat_UpdateStatusFormDone:
    rts

Combat_TransformTypes:
    .byte $00, $02, $04, $06, $08, $0C, $16, $17

; JSL form of Combat_SelectAttackRecord.
Combat_SelectAttackRecordFar:
    jsr Combat_SelectAttackRecord
    rtl

; Picks attackRecord from the status, first match wins; bosses are left alone. Dead: a
; character $FF when it just died (newStatus high byte; also statusTickCounter $1E,
; hpChangeKind 0), else $F1; a monster 0 (Shadow X keep theirs). Engulfed: $FD (+1 pygmy) for
; characters and Shadow X, $F6 others. Spaced out: $F7 / $F2 + 0-2 by skillLevel (< 4, < 8).
; Frozen, petrified or moogle: $F1 / 0. Barrel: $FB (+1 pygmy) / $F5. Pygmy: $FA. Else weapon,
; or weaponAlt when weaponType bit 7. Sets REFRESH_STATS when it changes. In: X = actor.
Combat_SelectAttackRecord:
    lda a:.loword(actors+Actor::kindFlags),x
    .a8
    bit #ACTOR_KIND_BOSS
    bne Combat_UpdateStatusFormDone
    stz z:<arVariant
    lda a:.loword(actors+Actor::status+1),x
    bpl @notDead
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @monsterDead
    lda z:<(newStatus+1)
    beq @deadRecord
    lda #$1E
    sta a:.loword(actors+Actor::statusTickCounter),x
    stz a:.loword(actors+Actor::hpChangeKind),x
    lda #$FF
    jmp @setRecord
@deadRecord:
    lda #$F1
    jmp @setRecord
@monsterDead:
    bit #ACTOR_KIND_SHADOW_X
    bne @keepRecord
    lda #$00
    jmp @setRecord
@notDead:
    bit #.hibyte(STATUS_PYGMY)
    beq @checkEngulfed
    inc z:<arVariant
@checkEngulfed:
    bit #.hibyte(STATUS_ENGULFED)
    beq @checkSpacedOut
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_SHADOW_X|ACTOR_KIND_CHARACTER
    bne @characterEngulfed
    lda #$F6
    jmp @setRecord
@characterEngulfed:
    lda #$FD
    clc
    adc z:<arVariant
    jmp @setRecord
@keepRecord:
    rts
@checkSpacedOut:
    bit #.hibyte(STATUS_SPACED_OUT)
    beq @checkFrozenOrMoogle
    lda #$F7
    sta z:<arBase
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_SHADOW_X|ACTOR_KIND_CHARACTER
    bne @spacedOutLevel
    lda #$F2
    sta z:<arBase
@spacedOutLevel:
    stz z:<arVariant
    lda z:<skillLevel
    cmp #$04
    bcc @spacedOutRecord
    inc z:<arVariant
    cmp #$08
    bcc @spacedOutRecord
    inc z:<arVariant
@spacedOutRecord:
    lda z:<arVariant
    clc
    adc z:<arBase
    bra @setRecord
@checkFrozenOrMoogle:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #STATUS_FROZEN|STATUS_PETRIFIED|STATUS_MOOGLE
    sep #$20
    .a8
    beq @checkBarrel
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_SHADOW_X|ACTOR_KIND_CHARACTER
    bne @characterFrozen
    lda #$00
    bra @setRecord
@characterFrozen:
    lda #$F1
    bra @setRecord
@checkBarrel:
    lda a:.loword(actors+Actor::status+1),x
    bit #.hibyte(STATUS_BARREL)
    beq @checkPygmy
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_SHADOW_X|ACTOR_KIND_CHARACTER
    bne @characterBarrel
    lda #$F5
    bra @setRecord
@characterBarrel:
    lda #$FB
    clc
    adc z:<arVariant
    bra @setRecord
@checkPygmy:
    lda z:<arVariant
    beq @weaponRecord
    lda #$FA
    bra @setRecord
@weaponRecord:
    lda a:.loword(actors+Actor::weaponType),x
    bpl @mainWeapon
    lda a:.loword(actors+Actor::weaponAlt),x
    bra @setRecord
@mainWeapon:
    lda a:.loword(actors+Actor::weapon),x
@setRecord:
    cmp a:.loword(actors+Actor::attackRecord),x
    beq @done
    sta a:.loword(actors+Actor::attackRecord),x
    lda #REFRESH_STATS
    ora a:.loword(actors+Actor::refreshFlags),x
    sta a:.loword(actors+Actor::refreshFlags),x
@done:
    rts
