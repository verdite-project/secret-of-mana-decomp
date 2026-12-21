; combat/defeat.s
; C0:4203-C0:4358
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Combat_OnHpZero, Monster_HandleDefeat

; Called when HP has reached 0 (In: X = subjectActor, D = $0300): clears the buffs and combat
; flags, removes the slot from every target list (Combat_ForgetSlot). Non-bosses branch into
; Monster_HandleDefeat; a boss sets combatEvents bit 7, clears the characters' statuses except
; $8200, becomes STATUS_DEAD and resets the battle state (Combat_ClearTransientState).
Combat_OnHpZero:
    sep #$20
    .a8
    stz a:.loword(actors+Actor::combatFlags),x
    stz a:.loword(actors+Actor::buffs),x
    jsr Combat_ForgetSlot
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_BOSS
    beq Monster_HandleDefeat
    lda z:<combatEvents
    ora #COMBAT_EVENT_BOSS_DIED
    sta z:<combatEvents
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status)
    and #STATUS_PYGMY|STATUS_DEAD
    sta a:.loword(actors+Actor::status)
    lda a:.loword(actors+$200+Actor::status)
    and #STATUS_PYGMY|STATUS_DEAD
    sta a:.loword(actors+$200+Actor::status)
    lda a:.loword(actors+$400+Actor::status)
    and #STATUS_PYGMY|STATUS_DEAD
    sta a:.loword(actors+$400+Actor::status)
    lda #STATUS_DEAD
    sta a:.loword(actors+Actor::status),x
    sep #$20
    .a8
    jsl Combat_ClearTransientState
    ldx z:<subjectActor
    rts

; Rewards and remains of a defeated monster (X = monster, lastHitBy = killer): if the
; killer is a character, weapon experience, party experience and gold. Then (not a
; boss, character or Shadow X) the monster becomes death object $F9 + deathInfo bits 1-4
; and, when chestChance passes, a chest with a trap chosen by level band
; (Treasure_TrapByLevelBand) or fixedTrap; reward = trap kind, deathInfo = monster type,
; combatFlags = COMBAT_FLAG_CHEST, level and the low byte of hpMax = 0. Out: X = the monster.
Monster_HandleDefeat:
    lda a:.loword(actors+Actor::lastHitBy),x
    .a8
    cmp #$03
    bcs @checkRemains
    sta z:<sourceSlot
    asl a
    sta z:<(sourceActor+1)
    ldy z:<sourceActor
    jsr Stats_AwardWeaponExp
    jsr Stats_AwardPartyExp
    jsr Gold_AwardMonsterGold
    ldx z:<subjectActor
@checkRemains:
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_SHADOW_X|ACTOR_KIND_BOSS|ACTOR_KIND_CHARACTER
    bne @done
    lda #.hibyte(STATUS_DEAD)
    sta a:.loword(actors+Actor::status+1),x
    stz a:.loword(actors+Actor::status),x
    lda a:.loword(actors+Actor::deathInfo),x
    and #$1E
    lsr a
    clc
    adc #$F9
    sta a:.loword(actors+Actor::typeId),x
    stz a:.loword(actors+Actor::attackRecord),x
    lda a:.loword(actors+Actor::refreshFlags),x
    ora #REFRESH_TYPE|REFRESH_STATUS|REFRESH_STATS
    sta a:.loword(actors+Actor::refreshFlags),x
    jsl Combat_ApplyStatus
    jsr Random_Next
    and #$3F
    inc a
    sta z:<mdChestRoll
    lda a:.loword(actors+Actor::chestChance),x
    sta z:<mdChestChance
    bit #$40
    bne @makeChest
    and #$3F
    cmp z:<mdChestRoll
    bcs @makeChest
    ldx z:<subjectActor
@done:
    rts
@makeChest:
    lda z:<mdChestChance
    bpl @setChest
    dec a:.loword(actors+Actor::hp),x
@setChest:
    lda #COMBAT_FLAG_CHEST
    sta a:.loword(actors+Actor::combatFlags),x
    stz a:.loword(actors+Actor::buffs),x
    lda a:.loword(actors+Actor::fixedTrap),x
    beq @rollTrap
    dec a
    bra @storeTrap
@rollTrap:
    lda #$03
    jsr Random_Below
    sta z:<mdChestChance
    lda a:.loword(actors+Actor::level),x
    cmp #$0A
    bcc @pickTrap
    lda #$02
    sta z:<mdChestChance
    lda a:.loword(actors+Actor::level),x
    cmp #$0F
    bcc @pickTrap
    inc z:<mdChestChance
    cmp #$19
    bcc @pickTrap
    inc z:<mdChestChance
    cmp #$1E
    bcc @pickTrap
    inc z:<mdChestChance
    cmp #$24
    bcc @pickTrap
    inc z:<mdChestChance
    jsr Random_Next
    cmp #$20
    bcs @pickTrap
    inc z:<mdChestChance
@pickTrap:
    phx
    lda #$00
    xba
    lda z:<mdChestChance
    tax
    lda f:Treasure_TrapByLevelBand,x
    plx
@storeTrap:
    sta a:.loword(actors+Actor::reward),x
    lda a:.loword(actors+Actor::baseType),x
    sta a:.loword(actors+Actor::deathInfo),x
    stz a:.loword(actors+Actor::level),x
    stz a:.loword(actors+Actor::hpMax),x
    rts

Treasure_TrapByLevelBand:
    .byte $02, $03, $04, $01, $05, $07, $06, $00

; Removes subjectSlot from the records of slots 0-5: a matching aiTargetA / aiTargetB becomes $FF,
; a matching lastHitBy $0F; a matching weaponHitBy writes $FF into lastHitBy (not weaponHitBy).
Combat_ForgetSlot:
    stz z:<fsActor
    stz z:<(fsActor+1)
    .a8
    lda #$06
    sta z:<fsRecordsLeft
@nextRecord:
    ldy z:<fsActor
    lda z:<subjectSlot
    cmp a:.loword(actors+Actor::aiTargetA),y
    bne @checkTargetB
    lda #AI_TARGET_NONE
    sta a:.loword(actors+Actor::aiTargetA),y
@checkTargetB:
    lda z:<subjectSlot
    cmp a:.loword(actors+Actor::aiTargetB),y
    bne @checkLastHit
    lda #AI_TARGET_NONE
    sta a:.loword(actors+Actor::aiTargetB),y
@checkLastHit:
    lda z:<subjectSlot
    cmp a:.loword(actors+Actor::lastHitBy),y
    bne @checkWeaponHit
    lda #$0F
    sta a:.loword(actors+Actor::lastHitBy),y
@checkWeaponHit:
    lda z:<subjectSlot
    cmp a:.loword(actors+Actor::weaponHitBy),y
    bne @nextSlot
    lda #$FF
    sta a:.loword(actors+Actor::lastHitBy),y
@nextSlot:
    inc z:<(fsActor+1)
    inc z:<(fsActor+1)
    dec z:<fsRecordsLeft
    bne @nextRecord
    rts
