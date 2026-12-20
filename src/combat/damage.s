; combat/damage.s
; C0:3F69-C0:4358
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Spell_CheckMpCost, Spell_HandleOrbOrManaMagic, Combat_ApplyPendingChanges
.export Combat_KillMonster, Stats_SkillExpPercent, Combat_OnHpZero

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
    lda a:.loword(actors+Actor::buffs),x
    bit #$1000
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
    lda #$EFFF
    and a:.loword(actors+Actor::buffs),x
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

; Converts skill experience to a percentage of the experience of the current level.
; In: A = experience, X = actor, Y = weapon type / spirit (0-7; the nibble of
; weaponLevels selected by Y). Out: A = A * 99 / Stats_SkillExpPerLevel[level]. Far.
Stats_SkillExpPercent:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    pha
    lda #$0300
    tcd
    pla
    and #$00FF
    sep #$20
    .a8
    sta f:WRMPYA
    lda #$63
    sta f:WRMPYB
    lda #$7E
    pha
    plb
    sty z:<sePairIndex
    rep #$20
    .a16
    txa
    sep #$20
    .a8
    tya
    lsr a
    tay
    lda #$00
    xba
    lda a:.loword(actors+Actor::weaponLevels),y
    sta z:<seLevelPair
    lda #$01
    bit z:<sePairIndex
    bne @lowNibble
    lsr z:<seLevelPair
    lsr z:<seLevelPair
    lsr z:<seLevelPair
    lsr z:<seLevelPair
@lowNibble:
    lda z:<seLevelPair
    and #$0F
    tax
    rep #$20
    .a16
    lda f:RDMPYL
    sta f:WRDIVL
    sep #$20
    .a8
    lda f:Stats_SkillExpPerLevel,x
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda f:RDDIVL
    plp
    plb
    pld
    rtl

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
; (Treasure_TrapByLevelBand) or fixedTrap; reward = trap kind, deathInfo = monster type.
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
