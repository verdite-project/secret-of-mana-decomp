; combat/reactions.s
; C0:4E6B-C0:5437
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Combat_QueueDamageReaction, Combat_QueueMpLossReaction, Combat_QueueHealReaction
.export Combat_ResolvePendingHits

; JSL form of Combat_QueueMissReaction.
Combat_QueueMissReactionFar:
    jsr Combat_QueueMissReaction
    rtl

; Queues a random dodge reaction (0-2 + $0C; + $11 for characters and Shadow X) unless a
; reaction or HP change is pending or a $C57D status is set. In: X = actor.
Combat_QueueMissReaction:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #STATUS_TANGLED|STATUS_IMMOBILE|STATUS_UNCONSCIOUS|STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_BARREL|STATUS_ENGULFED|STATUS_DEAD|$01
    sep #$20
    .a8
    bne @done
    lda a:.loword(actors+Actor::reaction),x
    bmi @checkHpChange
    rts
@checkHpChange:
    lda a:.loword(actors+Actor::hpChangeKind),x
    bne @done
    jsr Random_Next
    sta f:WRMPYA
    lda #$03
    sta f:WRMPYB
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_SHADOW_X|ACTOR_KIND_CHARACTER
    bne @characterDodge
    lda #$0C
    bra @setDodge
@characterDodge:
    lda #$11
@setDodge:
    clc
    adc f:RDMPYH
    sta a:.loword(actors+Actor::reaction),x
@done:
    rts

; HP reached 0 (from Combat_QueueDamageReaction): reaction = drReaction + 1, status low byte = 2
; (flinch bit 1; the other low status bits are cleared), flinchTimer $20.
Combat_QueueKnockOutReaction:
    sep #$20
    .a8
    lda z:<drReaction
    inc a
    sta a:.loword(actors+Actor::reaction),x
    lda #$02
    sta a:.loword(actors+Actor::status),x
    lda #$20
    sta a:.loword(actors+Actor::flinchTimer),x
    rts

; After damage (In: X = actor, damageAmount): unless a $C578 status is set, reaction $0D for
; characters and Shadow X, $08 for other monsters; HP 0 goes to Combat_QueueKnockOutReaction.
; Otherwise + 1 and flinch bit 1 instead of bit 0 for more than hpMax / 4, and flinchTimer
; max(damage / 8, 6) (1 for characters); reaction set through Combat_SetReaction.
Combat_QueueDamageReaction:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #$FFFF ^ (STATUS_FLINCH|STATUS_TANGLED|STATUS_CONFUSED|STATUS_PYGMY|STATUS_TRANSFORMED|STATUS_MOOGLE|STATUS_POISONED)
    sep #$20
    .a8
    bne @done
    lda #$01
    sta z:<drFlinchBits
    lda #$0D
    sta z:<drReaction
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_SHADOW_X|ACTOR_KIND_CHARACTER
    bne @checkKnockOut
    lda #$08
    sta z:<drReaction
@checkKnockOut:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hp),x
    beq Combat_QueueKnockOutReaction
    lda a:.loword(actors+Actor::hpMax),x
    lsr a
    lsr a
    sta z:<drQuarterHp
    cmp z:<damageAmount
    bcs @flinchFrames
    inc z:<drReaction
    asl z:<drFlinchBits
@flinchFrames:
    lda z:<damageAmount
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    cmp #$06
    bcs @storeFrames
    lda #$06
@storeFrames:
    sta z:<drFlinchFrames
    lda z:<drReaction
    jsr Combat_SetReaction
    lda a:.loword(actors+Actor::status),x
    and #$FF ^ STATUS_FLINCH
    ora z:<drFlinchBits
    sta a:.loword(actors+Actor::status),x
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @monsterFlinch
    lda #$01
    bra @setFlinchTimer
@monsterFlinch:
    lda z:<drFlinchFrames
@setFlinchTimer:
    sta a:.loword(actors+Actor::flinchTimer),x
@done:
    rts

; Reaction after an MP loss unless a $C578 status is set: $0D for characters and Shadow X, $08 for
; other monsters, + 1 when more than mpMax / 4; flinchTimer 3. In: X = actor, damageAmount.
Combat_QueueMpLossReaction:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #$FFFF ^ (STATUS_FLINCH|STATUS_TANGLED|STATUS_CONFUSED|STATUS_PYGMY|STATUS_TRANSFORMED|STATUS_MOOGLE|STATUS_POISONED)
    sep #$20
    .a8
    bne @done
    lda #$08
    sta z:<mlReaction
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_SHADOW_X|ACTOR_KIND_CHARACTER
    beq @checkQuarterMp
    lda #$0D
    sta z:<mlReaction
@checkQuarterMp:
    lda a:.loword(actors+Actor::mpMax),x
    lsr a
    lsr a
    cmp z:<damageAmount
    bcs @setReaction
    inc z:<mlReaction
@setReaction:
    lda z:<mlReaction
    jsr Combat_SetReaction
    lda #$03
    sta a:.loword(actors+Actor::flinchTimer),x
@done:
    rts

; Reaction after healing unless a $C578 status is set: $2B for characters and Shadow X, $12 for
; other monsters (Combat_SetReaction). In: X = actor.
Combat_QueueHealReaction:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #$FFFF ^ (STATUS_FLINCH|STATUS_TANGLED|STATUS_CONFUSED|STATUS_PYGMY|STATUS_TRANSFORMED|STATUS_MOOGLE|STATUS_POISONED)
    sep #$20
    .a8
    bne @done
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_SHADOW_X|ACTOR_KIND_CHARACTER
    bne @character
    lda #$12
    jsr Combat_SetReaction
@done:
    rts
@character:
    lda #$2B
    jsr Combat_SetReaction
    rts

; reaction = A unless an HP change is still being shown.
Combat_SetReaction:
    pha
    lda a:.loword(actors+Actor::hpChangeKind),x
    beq @setReaction
    pla
    rts
@setReaction:
    pla
    sta a:.loword(actors+Actor::reaction),x
    rts

; Resolves the weapon hits recorded in pendingHits of the subject (X = subjectActor, D = $0300):
; nothing (pendingHits cleared) under STATUS_BARREL or at HP 0. Bits 0-2 stand for slots 3-5
; when the subject is a character, slots 0-2 otherwise; for each set bit whose slot has HP,
; rolls the hit: a hit sets weaponHitBy and computes the species factor, the damage and the
; inflicted status; a miss queues a dodge reaction. Ends with Combat_ApplyStatus. RTL.
Combat_ResolvePendingHits:
    lda a:.loword(actors+Actor::status+1),x
    .a8
    bit #.hibyte(STATUS_BARREL)
    bne @noHits
    ldy a:.loword(actors+Actor::hp),x
    beq @noHits
    lda a:.loword(actors+Actor::pendingHits),x
    bne @resolveHits
@noHits:
    stz a:.loword(actors+Actor::pendingHits),x
    rtl
@resolveHits:
    sta z:<phAttackerBits
    stz a:.loword(actors+Actor::pendingHits),x
    jsr Combat_GetDefense
    lda #$02
    sta z:<phAttackerIndex
    stz z:<sourceActor
@nextAttacker:
    lsr z:<phAttackerBits
    bcs @attackerHit
    dec z:<phAttackerIndex
    bpl @nextAttacker
    jmp @applyStatus
@attackerHit:
    lda #$05
    sta z:<phSlotBase
    lda a:.loword(actors+Actor::kindFlags),x
    bmi @haveSlotBase
    lda #$02
    sta z:<phSlotBase
@haveSlotBase:
    lda z:<phSlotBase
    sec
    sbc z:<phAttackerIndex
    sta z:<sourceSlot
    asl a
    sta z:<(sourceActor+1)
    ldy z:<sourceActor
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hp),y
    sep #$20
    .a8
    beq @next
    jsr Combat_RollHit
    bcc @missed
    lda z:<sourceSlot
    sta a:.loword(actors+Actor::weaponHitBy),x
    jsr Combat_CheckSpecies
    jsr Combat_ComputeDamage
    jsr Combat_RollStatus
    bra @next
@missed:
    jsl Combat_QueueMissReactionFar
@next:
    dec z:<phAttackerIndex
    bpl @nextAttacker
@applyStatus:
    jsl Combat_ApplyStatus
    rtl

; hitEvade = evade +/- 1/4 (BUFF_EVADE_*), at most 99; hitDefense = defence +/- 1/4
; (BUFF_DEFENSE_*), / 4 under STATUS_PYGMY, at most 999. X = target.
Combat_GetDefense:
    lda a:.loword(actors+Actor::evade),x
    sta z:<hitEvade
    lsr a
    lsr a
    sta z:<gdEvadeDelta
    lda a:.loword(actors+Actor::buffs),x
    .a8
    bit #BUFF_EVADE_UP
    beq @checkEvadeDown
    lda z:<hitEvade
    clc
    adc z:<gdEvadeDelta
    sta z:<hitEvade
    bra @clampEvade
@checkEvadeDown:
    bit #BUFF_EVADE_DOWN
    beq @clampEvade
    lda z:<hitEvade
    sec
    sbc z:<gdEvadeDelta
    sta z:<hitEvade
@clampEvade:
    lda #$63
    cmp z:<hitEvade
    bcs @defense
    sta z:<hitEvade
@defense:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::defense),x
    sta z:<hitDefense
    lsr a
    lsr a
    sta z:<gdDefenseDelta
    lda a:.loword(actors+Actor::buffs),x
    bit #BUFF_DEFENSE_UP
    beq @checkDefenseDown
    lda z:<hitDefense
    clc
    adc z:<gdDefenseDelta
    sta z:<hitDefense
    bra @checkPygmy
@checkDefenseDown:
    bit #BUFF_DEFENSE_DOWN
    beq @checkPygmy
    lda z:<hitDefense
    sec
    sbc z:<gdDefenseDelta
    sta z:<hitDefense
@checkPygmy:
    lda a:.loword(actors+Actor::status+1),x
    bit #.hibyte(STATUS_PYGMY)
    beq @clampDefense
    lda z:<hitDefense
    lsr a
    lsr a
    sta z:<hitDefense
@clampDefense:
    lda #$03E7
    cmp z:<hitDefense
    bcs @done
    sta z:<hitDefense
@done:
    sep #$20
    .a8
    rts

; Hit roll. hitChance = attacker's hitRate (- 1/16 under STATUS_TANGLED; +/- a delta by BUFF_HIT_UP /
; BUFF_HIT_DOWN: hitChance / 4 under STATUS_TANGLED, otherwise the status low byte / 4, because A still
; holds that byte at C0:5076; 99 at most, halved while attackRecoveryTimer runs). Y = attacker, hitEvade from
; Combat_GetDefense. Out: carry set (hit) when hitChance >= evade / 2 + random(evade / 2).
Combat_RollHit:
    lda a:.loword(actors+Actor::hitRate),y
    sta z:<hitChance
    lda a:.loword(actors+Actor::status),y
    .a8
    bit #STATUS_TANGLED
    beq @hitBuffs
    lda z:<hitChance
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:<rhRoll
    lda z:<hitChance
    sec
    sbc z:<rhRoll
    sta z:<hitChance
@hitBuffs:
    lsr a
    lsr a
    sta z:<rhBuffDelta
    lda a:.loword(actors+Actor::buffs),y
    bit #BUFF_HIT_UP
    beq @checkHitDown
    lda z:<hitChance
    clc
    adc z:<rhBuffDelta
    sta z:<hitChance
    bra @clampHit
@checkHitDown:
    bit #BUFF_HIT_DOWN
    beq @clampHit
    lda z:<hitChance
    sec
    sbc z:<rhBuffDelta
    sta z:<hitChance
@clampHit:
    lda #$63
    cmp z:<hitChance
    bcs @checkRecovery
    sta z:<hitChance
@checkRecovery:
    lda a:.loword(actors+Actor::attackRecoveryTimer),y
    beq @roll
    lda z:<hitChance
    lsr a
    sta z:<hitChance
@roll:
    jsl Random_NextLong
    sta f:WRMPYA
    lda z:<hitEvade
    lsr a
    sta f:WRMPYB
    sta z:<rhRoll
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    clc
    adc z:<rhRoll
    sta z:<rhRoll
    lda z:<hitChance
    cmp z:<rhRoll
    rts

; damageMultiplier from the attackSpecies/attackElement word of the target itself (read with X,
; the target, like the masks; the attacker's word in Y is never read) against the target's resistMask (1)
; and weakMask (4), else 2. Counts down the attacker's saberHits; at 0 removes the saber.
; In: X = target, Y = attacker (both kept).
Combat_CheckSpecies:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::attackSpecies),x
    bit a:.loword(actors+Actor::resistMask),x
    beq @checkWeak
    sep #$20
    .a8
    lda #$01
    sta z:<damageMultiplier
    bra @countSaber
@checkWeak:
    bit a:.loword(actors+Actor::weakMask),x
    beq @normalDamage
    sep #$20
    lda #$04
    sta z:<damageMultiplier
    bra @countSaber
@normalDamage:
    sep #$20
    lda #$02
    sta z:<damageMultiplier
@countSaber:
    lda a:.loword(actors+Actor::saberHits),y
    beq @done
    dec a
    sta a:.loword(actors+Actor::saberHits),y
    beq @saberEnded
    rts
@saberEnded:
    lda a:.loword(actors+Actor::saberPower),y
    and #$F0
    sta a:.loword(actors+Actor::saberPower),y
    phy
    phx
    tyx
    jsl Stats_Recalculate
    jsl BattleMsg_QueueMagicFaded
    plx
    ply
    lda a:.loword(actors+Actor::refreshFlags),y
    ora #REFRESH_STATS
    sta a:.loword(actors+Actor::refreshFlags),y
@done:
    rts

; Wakes the target (STATUS_UNCONSCIOUS); if the attack's status is not in statusProtect,
; random(100) < statusChance and damage is pending, sets inflictStatus.
Combat_RollStatus:
    lda a:.loword(actors+Actor::status),x
    .a8
    bit #STATUS_UNCONSCIOUS
    beq @checkProtect
    and #$FF ^ STATUS_UNCONSCIOUS
    sta a:.loword(actors+Actor::status),x
@checkProtect:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::attackStatus),y
    bit a:.loword(actors+Actor::statusProtect),x
    bne @done
    sep #$20
    .a8
    lda #$64
    jsl Random_BelowFar
    cmp a:.loword(actors+Actor::statusChance),y
    bcs @done
    rep #$20
    .a16
    lda a:.loword(actors+Actor::pendingDamage),x
    beq @done
    lda a:.loword(actors+Actor::attackStatus),y
    sta z:<inflictStatus
@done:
    sep #$20
    .a8
    rts

; Damage of a weapon hit (X = target, Y = attacker): sets lastHitBy and barrierCut, then attack,
; defence roll, critical, barrier; damage minus defenseRoll <= 0 gives a dodge reaction (and a
; "0" for non-characters with nothing pending). Otherwise the damage is added to the target's
; pendingDamage; with attackElement bit 6 (moon saber) also to the attacker's pendingHeal, and
; with the target's absorbFlags bit 5 the other way round (attacker damaged, target healed,
; and the attacker's lastHitBy = its own slot).
Combat_ComputeDamage:
    lda a:.loword(actors+Actor::barrierReduction),x
    sta z:<barrierCut
    lda z:<sourceSlot
    sta a:.loword(actors+Actor::lastHitBy),x
    rep #$20
    .a16
    lda z:<hitDefense
    sta z:<defenseRoll
    sep #$20
    .a8
    jsr Combat_ComputeAttackDamage
    jsr Combat_RollDefense
    jsr Combat_ApplyCriticalOrCharge
    jsr Combat_ApplyBarrier
    rep #$20
    .a16
    lda z:<damageAmount
    sec
    sbc z:<defenseRoll
    beq @noDamage
    bpl @dealDamage
@noDamage:
    sep #$20
    .a8
    jsl Combat_QueueMissReactionFar
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @showZero
    rts
@showZero:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::pendingDamage),x
    sep #$20
    .a8
    bne @done
    lda a:.loword(actors+Actor::hpChangeKind),x
    bne @done
    stz a:.loword(actors+Actor::hpChangeValue),x
    stz a:.loword(actors+Actor::hpChangeValue+1),x
    lda #HP_CHANGE_HP_LOST
    sta a:.loword(actors+Actor::hpChangeKind),x
@done:
    rts
@dealDamage:
    sta z:<damageAmount
    lda a:.loword(actors+Actor::attackElement),y
    .a16
    bit #ELEMENT_MOON
    beq @plainDamage
    lda a:.loword(actors+Actor::absorbFlags),x
    bit #$0020
    bne @reversed
    lda z:<damageAmount
    clc
    adc a:.loword(actors+Actor::pendingDamage),x
    sta a:.loword(actors+Actor::pendingDamage),x
    lda z:<damageAmount
    clc
    adc a:.loword(actors+Actor::pendingHeal),y
    sta a:.loword(actors+Actor::pendingHeal),y
    bra @return
@reversed:
    lda z:<damageAmount
    clc
    adc a:.loword(actors+Actor::pendingDamage),y
    sta a:.loword(actors+Actor::pendingDamage),y
    lda z:<damageAmount
    clc
    adc a:.loword(actors+Actor::pendingHeal),x
    sta a:.loword(actors+Actor::pendingHeal),x
    sep #$20
    .a8
    lda z:<sourceSlot
    sta a:.loword(actors+Actor::lastHitBy),y
    bra @return
@plainDamage:
    lda z:<damageAmount
    clc
    adc a:.loword(actors+Actor::pendingDamage),x
    sta a:.loword(actors+Actor::pendingDamage),x
@return:
    sep #$20
    rts

; Raw damage: for actor slot 0 manaSwordPower is first added to attackLevel (stored back);
; attackPower * (2 * attackLevel + 4) / 4, +/- 1/4 by BUFF_ATTACK_*, + raw / (10 - saber
; level) with a saber, * damageMultiplier / 2, 999 at most (1 when the attacker is
; STATUS_PYGMY); then random(101) < hitChance adds damageBonus^2 + random(damage / 16), else
; damage * hitChance %. Out: damageAmount = effectPower = result (999 at most).
Combat_ComputeAttackDamage:
    lda z:<sourceSlot
    bne @attackPower
    lda a:.loword(manaSwordPower)
    beq @attackPower
    clc
    adc a:.loword(actors+Actor::attackLevel),y
    sta a:.loword(actors+Actor::attackLevel),y
@attackPower:
    lda a:.loword(actors+Actor::attackPower),y
    sta z:<adAttackPower
    stz z:<(adAttackPower+1)
    sep #$20
    .a8
    lda a:.loword(actors+Actor::attackLevel),y
    asl a
    sta z:<skillLevel
    clc
    adc #$04
    sta z:<adLevelFactor
    jsr Math_Mul8x16
    rep #$20
    .a16
    lda z:<adProduct
    lsr a
    lsr a
    sta z:<damageAmount
    sta f:WRDIVL
    lsr a
    lsr a
    sta z:<adBuffDelta
    lda a:.loword(actors+Actor::buffs),y
    bit #BUFF_ATTACK_DOWN
    beq @checkAttackUp
    lda z:<damageAmount
    sec
    sbc z:<adBuffDelta
    sta z:<damageAmount
    bra @saberBonus
@checkAttackUp:
    bit #BUFF_ATTACK_UP
    beq @saberBonus
    lda z:<damageAmount
    clc
    adc z:<adBuffDelta
    sta z:<damageAmount
@saberBonus:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::saberPower),y
    and #$0F
    beq @applyMultiplier
    sta z:<adCount
    lda #$0A
    sec
    sbc z:<adCount
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDDIVL
    clc
    adc z:<damageAmount
    sta z:<damageAmount
@applyMultiplier:
    rep #$20
    lda z:<damageMultiplier
    and #$00FF
    sta z:<adCount
    lda #$0000
@multiply:
    clc
    adc z:<damageAmount
    dec z:<adCount
    bne @multiply
    lsr a
    cmp #$03E7
    bcc @checkPygmy
    lda #$03E7
@checkPygmy:
    sta z:<damageAmount
    lda a:.loword(actors+Actor::status+1),y
    bit #.hibyte(STATUS_PYGMY)
    beq @rollBonus
    lda #$0001
    sta z:<damageAmount
@rollBonus:
    sep #$20
    .a8
    lda #$65
    jsl Random_BelowFar
    cmp z:<hitChance
    bcs @scaleByHitRate
    lda a:.loword(actors+Actor::damageBonus),y
    sta f:WRMPYA
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    clc
    adc z:<damageAmount
    sta z:<damageAmount
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    jsl Random_BelowFar
    rep #$20
    .a16
    and #$00FF
    clc
    adc z:<damageAmount
    bra @clampResult
@scaleByHitRate:
    lda z:<hitChance
    sta z:<adHitPercent
    rep #$20
    lda z:<damageAmount
    sta z:<adDamageIn
    sep #$20
    .a8
    jsr Math_MulPercent
    rep #$20
    .a16
    lda z:<adCount
@clampResult:
    cmp #$03E7
    bcc @storeResult
    lda #$03E7
@storeResult:
    sta z:<damageAmount
    sta z:<effectPower
    sep #$20
    .a8
    rts

; Defence roll: random(100) < evade adds random(defence / 16), else defence * evade % (a
; defence * 5/4 is computed but never stored, so Math_MulPercent gets the plain defence).
; Result in defenseRoll (999 at most).
Combat_RollDefense:
    .a8
    lda #$64
    jsl Random_BelowFar
    cmp z:<hitEvade
    rep #$20
    .a16
    bcs @scaleByEvade
    lda z:<defenseRoll
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    jsl Random_BelowFar
    rep #$20
    .a16
    and #$00FF
    clc
    adc z:<defenseRoll
    bra @clampResult
@scaleByEvade:
    lda z:<defenseRoll
    sta z:<rdValue
    lsr a
    lsr a
    clc
    adc z:<rdValue
    sep #$20
    .a8
    lda z:<hitEvade
    sta z:<rdPercent
    jsr Math_MulPercent
    rep #$20
    .a16
    lda z:<rdResult
@clampResult:
    cmp #$03E7
    bcc @storeResult
    lda #$03E7
@storeResult:
    sta z:<defenseRoll
    sep #$20
    .a8
    rts

; Critical: a guaranteed one while saberPower's high nibble counts (decremented), or random <
; criticalRate (doubled on an unconscious target; + 10 for slot 1, + 5 for the other
; characters, nothing for monsters) doubles damageAmount and queues "gets whacked". While the
; attacker's attackRecoveryTimer runs it is replaced by the charged formula: damage / 2 *
; (d - attackRecoveryTimer) / d with d = (99 - agility) / 2 + $50. X = target, Y = attacker.
Combat_ApplyCriticalOrCharge:
    lda a:.loword(actors+Actor::saberPower),y
    .a8
    bit #$F0
    bne @saberCritical
    lda a:.loword(actors+Actor::attackRecoveryTimer),y
    bne @chargedAttack
    lda a:.loword(actors+Actor::criticalRate),y
    sta z:<ccCritChance
    lda a:.loword(actors+Actor::status),x
    bit #STATUS_UNCONSCIOUS
    beq @attackerBonus
    asl z:<ccCritChance
@attackerBonus:
    lda a:.loword(actors+Actor::kindFlags),y
    bpl @rollCritical
    lda z:<sourceSlot
    cmp #$01
    bne @otherCharacter
    lda z:<ccCritChance
    clc
    adc #$0A
    sta z:<ccCritChance
    bra @rollCritical
@otherCharacter:
    lda z:<ccCritChance
    clc
    adc #$05
    sta z:<ccCritChance
@rollCritical:
    jsl Random_NextLong
    cmp z:<ccCritChance
    bcc @critical
    rts
@saberCritical:
    sec
    sbc #$10
    sta a:.loword(actors+Actor::saberPower),y
    bra @critical
@critical:
    jsl BattleMsg_QueueCritical
    ldx z:<subjectActor
    ldy z:<sourceActor
    rep #$20
    .a16
    asl z:<damageAmount
    sep #$20
    .a8
    rts
@chargedAttack:
    rep #$20
    .a16
    lsr z:<damageAmount
    stz z:<ccChargeProduct
    stz z:<ccChargeQuotient
    sep #$20
    .a8
    stz z:<(ccChargeProduct+2)
    stz z:<(ccChargeQuotient+2)
    lda a:.loword(actors+Actor::agility),y
    sta z:<ccChargeDivisor
    lda #$63
    sec
    sbc z:<ccChargeDivisor
    lsr a
    clc
    adc #$50
    sta z:<ccChargeDivisor
    lda a:.loword(actors+Actor::attackRecoveryTimer),y
    sta z:<ccRecoveryLeft
    lda z:<ccChargeDivisor
    sec
    sbc z:<ccRecoveryLeft
    sta f:WRMPYA
    lda z:<damageAmount
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    sta z:<ccChargeProduct
    sep #$20
    .a8
    lda z:<(damageAmount+1)
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    clc
    adc z:<(ccChargeProduct+1)
    sta z:<(ccChargeProduct+1)
    sta f:WRDIVL
    sep #$20
    .a8
    lda z:<ccChargeDivisor
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDDIVL
    sta z:<(ccChargeQuotient+1)
    sep #$20
    .a8
    lda f:RDMPYL
    xba
    lda z:<ccChargeProduct
    rep #$20
    .a16
    sta f:WRDIVL
    sep #$20
    .a8
    lda z:<ccChargeDivisor
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDDIVL
    clc
    adc z:<ccChargeQuotient
    sta z:<damageAmount
    sep #$20
    .a8
    rts

; Under COMBAT_FLAG_BARRIER subtracts barrierCut from the damage, defence roll 0.
Combat_ApplyBarrier:
    lda a:.loword(actors+Actor::combatFlags),x
    .a8
    bit #COMBAT_FLAG_BARRIER
    beq @done
    rep #$20
    .a16
    lda z:<barrierCut
    and #$00FF
    sta z:<brCut
    lda z:<damageAmount
    sec
    sbc z:<brCut
    sta z:<damageAmount
    stz z:<defenseRoll
    sep #$20
    .a8
@done:
    rts
