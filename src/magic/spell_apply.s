; magic/spell_apply.s
; C8:E6D4-C8:EFF0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C8_2"

.export Spell_ApplyToTarget

; Applies the caster's current spell to one target. In: X = caster, Y = target (inside, after
; Combat_SetActorPairFar, X = target and Y = caster). Both get hitCooldown $10;
; spellRecordPtr = the spell record. On the first target of the cast (all spellHitSlots free)
; the caster gains magic experience and pays the MP cost (byte $3F, MP not below 0). A target
; already in spellHitSlots, or with no free slot left, is skipped; nothing for a dead caster;
; dead targets only for spell $21 (Revivifier), type $EA, orbs and chests. Then lastHitBy /
; weaponHitBy are set; orbs and chests then only flag the caster's controller (controllerCharMask bit 7). Otherwise a boss
; gets moveTimer = spellId, character targets/casters have pendingDamage cleared,
; Spell_GetCasterMagicStats runs (a character caster's effectPower is then spell byte $3A), and (when
; spellTargetCount is nonzero) Spell_EffectHandlers[spellId] runs and newly set buffs are queued
; as messages. RTL.
Spell_ApplyToTarget:
    jsl Combat_SetActorPairFar
    .a8
    lda #$10
    sta a:.loword(actors+Actor::hitCooldown),x
    sta a:.loword(actors+Actor::hitCooldown),y
    lda a:.loword(actors+Actor::spellId),y
    sta f:WRMPYA
    lda #$40
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    sta z:<spellRecordPtr
    sep #$20
    .a8
    lda #$D0
    sta z:<(spellRecordPtr+2)
    lda a:.loword(actors+Actor::spellHitSlots),y
    bpl @checkTarget
    lda a:.loword(actors+Actor::spellHitSlots+1),y
    bpl @checkTarget
    lda a:.loword(actors+Actor::spellHitSlots+2),y
    bpl @checkTarget
    jsl Spell_GainMagicExp
    .i16
    ldy #.loword(Stats_Spells+63)
    lda [<spellRecordPtr],y
    ldy z:<sourceActor
    sta z:<saMpCost
    lda a:.loword(actors+Actor::mp),y
    sec
    sbc z:<saMpCost
    bpl @storeMp
    lda #$00
@storeMp:
    sta a:.loword(actors+Actor::mp),y
@checkTarget:
    stz z:<casterMagicStat
    stz z:<inflictStatus
    stz z:<(inflictStatus+1)
    ldx z:<sourceActor
    lda a:.loword(actors+Actor::spellLevel),x
    sta z:<skillLevel
    ldy #$0003
    lda z:<subjectSlot
@findHitSlot:
    cmp a:.loword(actors+Actor::spellHitSlots),x
    beq @return
    inx
    dey
    bne @findHitSlot
    bra @findFreeSlot
@return:
    rtl
@findFreeSlot:
    ldx z:<sourceActor
    ldy #$0003
@nextFreeSlot:
    lda a:.loword(actors+Actor::spellHitSlots),x
    bmi @addTarget
    inx
    dey
    bne @nextFreeSlot
    bra @return
@addTarget:
    lda z:<subjectSlot
    sta a:.loword(actors+Actor::spellHitSlots),x
    ldx z:<subjectActor
    ldy z:<sourceActor
    lda a:.loword(actors+Actor::status+1),y
    bmi @done
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_ORB_OR_CHEST
    bne @hit
    lda a:.loword(actors+Actor::spellId),y
    cmp #SPELL_REVIVIFIER
    beq @hit
    lda a:.loword(actors+Actor::typeId),x
    cmp #$EA
    beq @hit
    lda a:.loword(actors+Actor::status+1),x
    bpl @hit
@done:
    rtl
@hit:
    lda z:<sourceSlot
    sta a:.loword(actors+Actor::lastHitBy),x
    lda #$FF
    sta a:.loword(actors+Actor::weaponHitBy),x
    lda #$00
    xba
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_ORB_OR_CHEST
    beq @checkBoss
    lda a:.loword(actors+Actor::controllerMask),y
    beq @notControlled
    dec a
    cmp #$03
    bne @flagController
    dec a
@flagController:
    tax
    lda a:controllerCharMask,x
    ora #$80
    sta a:controllerCharMask,x
@notControlled:
    rtl
@checkBoss:
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_BOSS
    beq @checkTargetCharacter
    lda a:.loword(actors+Actor::spellId),y
    sta a:.loword(actors+Actor::moveTimer),x
@checkTargetCharacter:
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @checkCasterCharacter
    stz a:.loword(actors+Actor::pendingDamage),x
    stz a:.loword(actors+Actor::pendingDamage+1),x
@checkCasterCharacter:
    lda a:.loword(actors+Actor::kindFlags),y
    bpl @magicStats
    lda #$00
    sta a:.loword(actors+Actor::pendingDamage),y
    sta a:.loword(actors+Actor::pendingDamage+1),y
@magicStats:
    jsr Spell_GetCasterMagicStats
    lda a:.loword(actors+Actor::kindFlags),y
    bpl @runEffect
    ldy #.loword(Stats_Spells+58)
    lda [<spellRecordPtr],y
    ldy z:<sourceActor
    sta z:<effectPower
@runEffect:
    lda a:.loword(actors+Actor::spellTargetCount),y
    beq @noEffect
    lda a:.loword(actors+Actor::buffs),x
    pha
    lda #$00
    xba
    lda a:.loword(actors+Actor::spellId),y
    asl a
    tax
    jsr (.loword(Spell_EffectHandlers),x)
    sep #$20
    ldx z:<subjectActor
    pla
    eor #$FF
    and a:.loword(actors+Actor::buffs),x
    tay
    jsl BattleMsg_QueueBuffChanges
@noEffect:
    rtl

Spell_EffectHandlers:
    .addr .loword(Spell_Damage)
    .addr .loword(Spell_Damage)
    .addr .loword(Spell_SpeedDown)
    .addr .loword(Spell_StoneSaber)
    .addr .loword(Spell_SpeedUp)
    .addr .loword(Spell_Defender)
    .addr .loword(Spell_Damage)
    .addr .loword(Spell_AcidStorm)
    .addr .loword(Spell_EnergyAbsorb)
    .addr .loword(Spell_IceSaber)
    .addr .loword(Spell_Remedy)
    .addr .loword(Spell_CureWater)
    .addr .loword(Spell_Damage)
    .addr .loword(Spell_Damage)
    .addr .loword(Spell_Damage)
    .addr .loword(Spell_FlameSaber)
    .addr .loword(Spell_FireBouquet)
    .addr .loword(Spell_DamageAndStatus)
    .addr .loword(Spell_Damage)
    .addr .loword(Spell_Damage)
    .addr .loword(Spell_InflictStatus)
    .addr .loword(Spell_ThunderSaber)
    .addr .loword(Spell_InflictStatus)
    .addr .loword(Spell_Analyzer)
    .addr .loword(Spell_InflictStatus)
    .addr .loword(Spell_MagicAbsorb)
    .addr .loword(Spell_LunarMagic)
    .addr .loword(Spell_MoonSaber)
    .addr .loword(Spell_LunarBoost)
    .addr .loword(Spell_MoonEnergy)
    .addr .loword(Spell_InflictStatus)
    .addr .loword(Spell_Damage)
    .addr .loword(Spell_ManaMagicTimerA)
    .addr .loword(Spell_Revivifier)
    .addr .loword(Spell_Wall)
    .addr .loword(Spell_ManaMagicTimerB)
    .addr .loword(Spell_EvilGate)
    .addr .loword(Spell_Damage)
    .addr .loword(Spell_DispelMagic)
    .addr .loword(Spell_LightSaber)
    .addr .loword(Spell_Damage)
    .addr .loword(Spell_LucidBarrier)

; casterMagicStat / effectPower: intelligence and spellPower byte 0 when spellId mod 6 < 3
; (the remainder is read from RDMPYL after the division), wisdom and byte 1 otherwise. Y = caster.
Spell_GetCasterMagicStats:
    lda a:.loword(actors+Actor::spellId),y
    sta f:WRDIVL
    .a8
    lda #$00
    sta f:WRDIVH
    lda #$06
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda f:RDMPYL
    cmp #$03
    bcc @firstThreeSpells
    lda a:.loword(actors+Actor::spellPower+1),y
    sta z:<effectPower
    lda a:.loword(actors+Actor::wisdom),y
    sta z:<casterMagicStat
    rts
@firstThreeSpells:
    lda a:.loword(actors+Actor::intelligence),y
    sta z:<casterMagicStat
    lda a:.loword(actors+Actor::spellPower),y
    sta z:<effectPower
    rts

; inflictStatus = spell word $3D, then Combat_ApplyStatus.
Spell_InflictStatusBits:
    rep #$20
    .a16
    .i16
    ldy #.loword(Stats_Spells+61)
    lda [<spellRecordPtr],y
    ldy z:<sourceActor
    sta z:<inflictStatus
    sep #$20
    .a8
    jsl Combat_ApplyStatus
    rts

; damageMultiplier from spell byte $3C against the high bytes of the target's resistMask (1) /
; weakMask (4); 2 when neither matches.
Spell_CheckElement:
    .i16
    ldy #.loword(Stats_Spells+60)
    lda [<spellRecordPtr],y
    ldy z:<sourceActor
    bit a:.loword(actors+Actor::resistMask+1),x
    beq @checkWeak
    .a8
    lda #$01
    sta z:<damageMultiplier
    rts
@checkWeak:
    bit a:.loword(actors+Actor::weakMask+1),x
    beq @normalDamage
    lda #$04
    sta z:<damageMultiplier
    rts
@normalDamage:
    lda #$02
    sta z:<damageMultiplier
    rts

; Spell damage: Spell_RollMagicDefense first; hitChance = spell byte $3B + casterMagicStat / 4
; (99 at most); (effectPower + casterMagicStat, an 8-bit sum) * (skillLevel + 2) / 2, 999 at
; most; then random(101) < hitChance adds damageBonus^2 + random(damage / 16), else damage *
; hitChance %; * damageMultiplier / 2 / spellTargetCount, 999 at most -> damageAmount,
; effectPower; statusDuration = damage / 4. X = target, Y = caster.
Spell_ComputeDamage:
    jsr Spell_RollMagicDefense
    lda z:<casterMagicStat
    lsr a
    lsr a
    sta z:<hitChance
    .i16
    ldy #.loword(Stats_Spells+59)
    lda [<spellRecordPtr],y
    ldy z:<sourceActor
    clc
    adc z:<hitChance
    .a8
    cmp #$63
    bcc @storeHitChance
    lda #$63
@storeHitChance:
    sta z:<hitChance
    lda z:<effectPower
    clc
    adc z:<casterMagicStat
    sta z:<cdBase
    stz z:<(cdBase+1)
    lda z:<skillLevel
    clc
    adc #$02
    sta z:<cdFactor
    jsl Math_Mul8x16Far
    rep #$20
    .a16
    lda z:<cdProduct
    lsr a
    cmp #$03E7
    bcc @storeDamage
    lda #$03E7
@storeDamage:
    sta z:<damageAmount
    sep #$20
    .a8
    lda #$65
    jsl Random_BelowFar
    cmp z:<hitChance
    rep #$20
    .a16
    bcs @scaleByHitRate
    sep #$20
    .a8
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
    sta z:<damageAmount
    bra @applyMultiplier
@scaleByHitRate:
    lda z:<damageAmount
    sta z:<cdValue
    sep #$20
    .a8
    lda z:<hitChance
    sta z:<cdPercent
    jsl Math_MulPercentFar
    rep #$20
    .a16
    lda z:<cdResult
    sta z:<damageAmount
@applyMultiplier:
    lda z:<damageMultiplier
    and #$00FF
    sta z:<dmCount
    lda #$0000
@multiply:
    clc
    adc z:<damageAmount
    dec z:<dmCount
    bne @multiply
    lsr a
    sta f:WRDIVL
    sep #$20
    .a8
    lda a:.loword(actors+Actor::spellTargetCount),y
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
    cmp #$03E7
    bcc @storeResult
    lda #$03E7
@storeResult:
    sta z:<damageAmount
    sta z:<effectPower
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:<statusDuration
    rts

; Magic defence roll: random(101) < magicEvade gives magicDefense + random(magicDefense / 16)
; (999 at most), else magicDefense * 5/4 * magicEvade %. Out: defenseRoll. X = target.
Spell_RollMagicDefense:
    .a8
    lda #$65
    jsl Random_BelowFar
    cmp a:.loword(actors+Actor::magicEvade),x
    rep #$20
    .a16
    bcs @scaleByEvade
    lda a:.loword(actors+Actor::magicDefense),x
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
    adc a:.loword(actors+Actor::magicDefense),x
    cmp #$03E7
    bcc @storeRoll
    lda #$03E7
@storeRoll:
    sta z:<defenseRoll
    sep #$20
    .a8
    rts
@scaleByEvade:
    lda a:.loword(actors+Actor::magicDefense),x
    lsr a
    lsr a
    clc
    adc a:.loword(actors+Actor::magicDefense),x
    sta z:<mdValue
    sep #$20
    lda a:.loword(actors+Actor::magicEvade),x
    sta z:<mdPercent
    jsl Math_MulPercentFar
    rep #$20
    .a16
    lda z:<mdResult
    sta z:<defenseRoll
    sep #$20
    .a8
    rts

; pendingDamage += damageAmount - defenseRoll (at least 1).
Spell_ApplyDamage:
    rep #$20
    .a16
    lda z:<damageAmount
    sec
    sbc z:<defenseRoll
    bpl @atLeastOne
    lda #$0001
@atLeastOne:
    bne @addDamage
    lda #$0001
@addDamage:
    sta z:<damageAmount
    clc
    adc a:.loword(actors+Actor::pendingDamage),x
    sta a:.loword(actors+Actor::pendingDamage),x
    sep #$20
    .a8
    rts

; Clears STATUS_PYGMY. skillLevel 8, or 4+ on a single target: sets the five status timers to 1
; and keeps only the dead and barrel status bits ($8400). Otherwise shortens the five timers
; by effectPower / 4 (not below 1) and sets combatFlags bit 2 (the recovery check of
; Combat_TickStatusTimers). X = target, Y = caster.
Spell_ShortenStatusTimers:
    lda a:.loword(actors+Actor::status+1),x
    .a8
    and #.hibyte($FFFF ^ STATUS_PYGMY)
    sta a:.loword(actors+Actor::status+1),x
    lda z:<skillLevel
    cmp #$08
    bne @checkSingleTarget
@cureAll:
    lda #$01
    sta a:.loword(actors+Actor::immobileTimer),x
    sta a:.loword(actors+Actor::confusionTimer),x
    sta a:.loword(actors+Actor::flinchTimer),x
    sta a:.loword(actors+Actor::formTimer),x
    sta a:.loword(actors+Actor::poisonTimer),x
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    and #STATUS_BARREL|STATUS_DEAD
    sta a:.loword(actors+Actor::status),x
    sep #$20
    .a8
    rts
@checkSingleTarget:
    cmp #$04
    bcc @shortenTimers
    lda a:.loword(actors+Actor::spellTargetCount),y
    cmp #$01
    bne @shortenTimers
    bra @cureAll
@shortenTimers:
    rep #$20
    .a16
    lda z:<effectPower
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:<tsAmount
    lda #$05
    sta z:<tsLeft
@nextTimer:
    lda a:.loword(actors+Actor::immobileTimer),x
    sec
    sbc z:<tsAmount
    bcs @timerAtLeastOne
    lda #$00
@timerAtLeastOne:
    bne @storeTimer
    lda #$01
@storeTimer:
    sta a:.loword(actors+Actor::immobileTimer),x
    inx
    dec z:<tsLeft
    bne @nextTimer
    ldx z:<subjectActor
    ldx z:<subjectActor
    ldy z:<sourceActor
    lda a:.loword(actors+Actor::combatFlags),x
    ora #$04
    sta a:.loword(actors+Actor::combatFlags),x
    rts

; skillLevel = skillLevel / spellTargetCount.
Spell_DivideLevelByTargets:
    .a8
    lda #$00
    sta f:WRDIVH
    lda z:<skillLevel
    sta f:WRDIVL
    lda a:.loword(actors+Actor::spellTargetCount),y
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
    sta z:<skillLevel
    rts

; Plain damage spell: element, damage, pendingDamage.
Spell_Damage:
    ldx z:<subjectActor
    jsr Spell_CheckElement
    jsr Spell_ComputeDamage
    jsr Spell_ApplyDamage
    rts

; Element, damage roll, inflict spell status (no HP damage).
Spell_SpeedDown:
    ldx z:<subjectActor
    jsr Spell_CheckElement
    jsr Spell_ComputeDamage
    jsr Spell_InflictStatusBits
    rts

; Saber spells: push the element and branch to Spell_ApplySaber; this one ELEMENT_EARTH.
Spell_StoneSaber:
    .a8
    lda #ELEMENT_EARTH
    pha
    bra Spell_ApplySaber

; Saber spell: pushes ELEMENT_WATER, then Spell_ApplySaber.
Spell_IceSaber:
    .a8
    lda #ELEMENT_WATER
    pha
    bra Spell_ApplySaber

; Saber spell: pushes ELEMENT_FIRE, then Spell_ApplySaber.
Spell_FlameSaber:
    .a8
    lda #ELEMENT_FIRE
    pha
    bra Spell_ApplySaber

; Saber spell: pushes ELEMENT_WIND, then Spell_ApplySaber.
Spell_ThunderSaber:
    .a8
    lda #ELEMENT_WIND
    pha
    bra Spell_ApplySaber

; Saber spell: pushes ELEMENT_LIGHT, then Spell_ApplySaber.
Spell_LightSaber:
    .a8
    lda #ELEMENT_LIGHT
    pha
    bra Spell_ApplySaber

; Saber spell: pushes ELEMENT_MOON and falls through into Spell_ApplySaber.
Spell_MoonSaber:
    .a8
    lda #ELEMENT_MOON
    pha

; ORs the pushed element (pulled from the stack) into the target's attackElement and the
; spell's status, after clearing saberHits and recalculating; damage computed with
; damageMultiplier 4; skillLevel / spellTargetCount gives saberHits = 4 * (level + 1) and the
; saberPower low nibble = level; ends both Mana Magic timers.
Spell_ApplySaber:
    ldx z:<subjectActor
    stz a:.loword(actors+Actor::saberHits),x
    phy
    phx
    jsl Stats_Recalculate
    plx
    ply
    .a8
    lda #$04
    sta z:<damageMultiplier
    jsr Spell_ComputeDamage
    pla
    ora a:.loword(actors+Actor::attackElement),x
    sta a:.loword(actors+Actor::attackElement),x
    rep #$20
    .a16
    stz a:.loword(manaMagicTimerA)
    .i16
    ldy #.loword(Stats_Spells+61)
    lda [<spellRecordPtr],y
    ldy z:<sourceActor
    ora a:.loword(actors+Actor::attackStatus),x
    sta a:.loword(actors+Actor::attackStatus),x
    sep #$20
    .a8
    jsr Spell_DivideLevelByTargets
    lda z:<skillLevel
    inc a
    asl a
    asl a
    sta a:.loword(actors+Actor::saberHits),x
    lda a:.loword(actors+Actor::saberPower),x
    and #$F0
    ora z:<skillLevel
    sta a:.loword(actors+Actor::saberPower),x
    rts

; BUFF_EVADE_UP and BUFF_HIT_UP for statusDuration.
Spell_SpeedUp:
    ldx z:<subjectActor
    .a8
    lda #$04
    sta z:<damageMultiplier
    jsr Spell_ComputeDamage
    lda a:.loword(actors+Actor::buffs),x
    and #~(BUFF_EVADE_UP|BUFF_EVADE_DOWN|BUFF_HIT_UP|BUFF_HIT_DOWN)&$FF
    ora #BUFF_EVADE_UP | BUFF_HIT_UP
    sta a:.loword(actors+Actor::buffs),x
    lda z:<statusDuration
    sta a:.loword(actors+Actor::evadeBuffTimer),x
    sta a:.loword(actors+Actor::hitBuffTimer),x
    rts

; BUFF_DEFENSE_UP for statusDuration.
Spell_Defender:
    ldx z:<subjectActor
    .a8
    lda #$04
    sta z:<damageMultiplier
    jsr Spell_ComputeDamage
    lda a:.loword(actors+Actor::buffs),x
    and #$FF ^ (BUFF_DEFENSE_UP|BUFF_DEFENSE_DOWN)
    ora #BUFF_DEFENSE_UP
    sta a:.loword(actors+Actor::buffs),x
    lda z:<statusDuration
    sta a:.loword(actors+Actor::defenseBuffTimer),x
    rts

; Damage and BUFF_DEFENSE_DOWN.
Spell_AcidStorm:
    ldx z:<subjectActor
    jsr Spell_CheckElement
    jsr Spell_ComputeDamage
    jsr Spell_ApplyDamage
    lda a:.loword(actors+Actor::buffs),x
    .a8
    and #$FF ^ (BUFF_DEFENSE_UP|BUFF_DEFENSE_DOWN)
    ora #BUFF_DEFENSE_DOWN
    sta a:.loword(actors+Actor::buffs),x
    lda z:<statusDuration
    sta a:.loword(actors+Actor::defenseBuffTimer),x
    rts

; HP drain: caster hitCooldown $20; damage minus defenseRoll (at least 1, at most the victim's
; HP) becomes the target's pendingDamage (stored, not added) and is added to the caster's
; pendingHeal. With the target's absorbFlags bit 5 it is reversed: defence rolled against
; the caster, who loses the HP to the target.
Spell_EnergyAbsorb:
    ldx z:<subjectActor
    .a8
    lda #$20
    sta a:.loword(actors+Actor::hitCooldown),y
    jsr Spell_CheckElement
    jsr Spell_ComputeDamage
    lda a:.loword(actors+Actor::absorbFlags),x
    bit #$20
    rep #$20
    .a16
    beq @drainAmount
    sep #$20
    .a8
    ldx z:<sourceActor
    jsr Spell_RollMagicDefense
    rep #$20
    .a16
    ldx z:<sourceActor
    ldy z:<subjectActor
@drainAmount:
    lda z:<damageAmount
    sec
    sbc z:<defenseRoll
    bpl @atLeastOne
    lda #$0001
@atLeastOne:
    bne @capAtHp
    lda #$0001
@capAtHp:
    cmp a:.loword(actors+Actor::hp),x
    bcc @storeDrain
    lda a:.loword(actors+Actor::hp),x
@storeDrain:
    sta z:<eaAmount
    sta a:.loword(actors+Actor::pendingDamage),x
    lda z:<eaAmount
    clc
    adc a:.loword(actors+Actor::pendingHeal),y
    sta a:.loword(actors+Actor::pendingHeal),y
    sep #$20
    .a8
    rts

; Spell_ShortenStatusTimers and the confusion controls.
Spell_Remedy:
    ldx z:<subjectActor
    .a8
    lda #$04
    sta z:<damageMultiplier
    jsr Spell_ComputeDamage
    jsr Spell_DivideLevelByTargets
    jsr Spell_ShortenStatusTimers
    jsl Combat_ApplyConfusionControlsFar
    rts

; pendingHeal += spell damage.
Spell_CureWater:
    ldx z:<subjectActor
    .a8
    lda #$04
    sta z:<damageMultiplier
    jsr Spell_ComputeDamage
    rep #$20
    .a16
    lda a:.loword(actors+Actor::pendingHeal),x
    clc
    adc z:<damageAmount
    sta a:.loword(actors+Actor::pendingHeal),x
    sep #$20
    .a8
    rts

; Damage and BUFF_ATTACK_DOWN.
Spell_FireBouquet:
    ldx z:<subjectActor
    jsr Spell_CheckElement
    jsr Spell_ComputeDamage
    jsr Spell_ApplyDamage
    lda a:.loword(actors+Actor::buffs),x
    .a8
    and #$FF ^ (BUFF_ATTACK_UP|BUFF_ATTACK_DOWN)
    ora #BUFF_ATTACK_DOWN
    sta a:.loword(actors+Actor::buffs),x
    lda z:<statusDuration
    sta a:.loword(actors+Actor::attackBuffTimer),x
    rts

; Damage and the spell's status.
Spell_DamageAndStatus:
    ldx z:<subjectActor
    jsr Spell_CheckElement
    jsr Spell_ComputeDamage
    jsr Spell_ApplyDamage
    jsr Spell_InflictStatusBits
    rts

; Element, damage roll and the spell's status only.
Spell_InflictStatus:
    ldx z:<subjectActor
    jsr Spell_CheckElement
    jsr Spell_ComputeDamage
    jsr Spell_InflictStatusBits
    rts

; A type $EA target (magic-locked object) opens (hpMax = $FF) when its drop byte 1 low
; nibble <= skillLevel; any other target gets BattleMsg_QueueAnalysis.
Spell_Analyzer:
    ldx z:<subjectActor
    lda a:.loword(actors+Actor::typeId),x
    .a8
    cmp #$EA
    beq @magicLock
    jsl BattleMsg_QueueAnalysis
    rts
@magicLock:
    lda a:.loword(actors+Actor::deathInfo),x
    sta f:WRMPYA
    lda #$05
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    tax
    sep #$20
    .a8
    lda f:Stats_MonsterDrops+1,x
    and #$0F
    cmp z:<skillLevel
    beq @unlock
    bcs @done
@unlock:
    ldx z:<subjectActor
    lda #$FF
    sta a:.loword(actors+Actor::hpMax),x
@done:
    rts

; MP drain: (effectPower - defence roll) / 10 (at least 1, at most the target's MP)
; moves from target to caster; reversed by absorbFlags bit 6.
Spell_MagicAbsorb:
    ldx z:<subjectActor
    .a8
    lda #$20
    sta a:.loword(actors+Actor::hitCooldown),y
    jsr Spell_CheckElement
    jsr Spell_ComputeDamage
    rep #$20
    .a16
    lda z:<effectPower
    sec
    sbc z:<defenseRoll
    bpl @divideByTen
    lda #$0000
@divideByTen:
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$0A
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    lda a:.loword(actors+Actor::absorbFlags),x
    bit #$40
    bne @reversed
    lda f:RDDIVL
    bne @capAtMp
    lda #$01
@capAtMp:
    cmp a:.loword(actors+Actor::mp),x
    bcc @storeDrain
    lda a:.loword(actors+Actor::mp),x
@storeDrain:
    sta z:<maAmount
    lda a:.loword(actors+Actor::pendingMpLoss),x
    clc
    adc z:<maAmount
    sta a:.loword(actors+Actor::pendingMpLoss),x
    lda a:.loword(actors+Actor::pendingMpGain),y
    clc
    adc z:<maAmount
    sta a:.loword(actors+Actor::pendingMpGain),y
    rts
@reversed:
    lda f:RDDIVL
    bne @capAtCasterMp
    lda #$01
@capAtCasterMp:
    cmp a:.loword(actors+Actor::mp),y
    bcc @storeReversed
    lda a:.loword(actors+Actor::mp),y
@storeReversed:
    sta z:<maAmount
    lda a:.loword(actors+Actor::pendingMpLoss),y
    clc
    adc z:<maAmount
    sta a:.loword(actors+Actor::pendingMpLoss),y
    lda a:.loword(actors+Actor::pendingMpGain),x
    clc
    adc z:<maAmount
    sta a:.loword(actors+Actor::pendingMpGain),x
    rts

; BUFF_ATTACK_UP and BUFF_EVADE_DOWN for statusDuration.
Spell_LunarBoost:
    ldx z:<subjectActor
    .a8
    lda #$04
    sta z:<damageMultiplier
    jsr Spell_ComputeDamage
    lda a:.loword(actors+Actor::buffs),x
    and #BUFF_DEFENSE_UP|BUFF_DEFENSE_DOWN|BUFF_HIT_UP|BUFF_HIT_DOWN
    ora #BUFF_ATTACK_UP | BUFF_EVADE_DOWN
    sta a:.loword(actors+Actor::buffs),x
    lda z:<statusDuration
    sta a:.loword(actors+Actor::attackBuffTimer),x
    sta a:.loword(actors+Actor::evadeBuffTimer),x
    rts

; Guaranteed critical hits: saberPower high nibble = level + 1.
Spell_MoonEnergy:
    ldx z:<subjectActor
    jsr Spell_DivideLevelByTargets
    lda z:<skillLevel
    inc a
    asl a
    asl a
    asl a
    asl a
    sta z:<moLevel
    lda a:.loword(actors+Actor::saberPower),x
    .a8
    and #$0F
    ora z:<moLevel
    sta a:.loword(actors+Actor::saberPower),x
    rts

; Starts manaMagicTimerA (statusDuration) when character 0 holds a sword, and clears its saberHits.
Spell_ManaMagicTimerA:
    ldx z:<subjectActor
    lda a:.loword(actors+Actor::weaponType)
    .a8
    cmp #$01
    beq @holdsSword
    rts
@holdsSword:
    stz a:.loword(actors+Actor::saberHits)
    lda #$04
    sta z:<damageMultiplier
    jsr Spell_ComputeDamage
    lda z:<statusDuration
    sta a:.loword(manaMagicTimerA)
    rts

; Revives a character or boss (kindFlags $C0; others untouched): damage with damageMultiplier 4,
; level per target, Spell_ShortenStatusTimers, clears STATUS_DEAD, pendingHeal =
; damage / (9 - level), HP 0 becomes 1, pendingDamage cleared.
Spell_Revivifier:
    ldx z:<subjectActor
    lda a:.loword(actors+Actor::kindFlags),x
    .a8
    bit #ACTOR_KIND_BOSS|ACTOR_KIND_CHARACTER
    beq @done
    lda #$04
    sta z:<damageMultiplier
    jsr Spell_ComputeDamage
    jsr Spell_DivideLevelByTargets
    jsr Spell_ShortenStatusTimers
    lda a:.loword(actors+Actor::status+1),x
    and #.hibyte($FFFF ^ STATUS_DEAD)
    sta a:.loword(actors+Actor::status+1),x
    rep #$20
    .a16
    lda z:<damageAmount
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$09
    sec
    sbc z:<skillLevel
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
    sta a:.loword(actors+Actor::pendingHeal),x
    lda a:.loword(actors+Actor::hp),x
    bne @clearDamage
    inc a:.loword(actors+Actor::hp),x
@clearDamage:
    stz a:.loword(actors+Actor::pendingDamage),x
    sep #$20
    .a8
@done:
    rts

; COMBAT_FLAG_WALL with wallCharges = level + 2.
Spell_Wall:
    ldx z:<subjectActor
    jsr Spell_DivideLevelByTargets
    lda a:.loword(actors+Actor::combatFlags),x
    .a8
    ora #COMBAT_FLAG_WALL
    sta a:.loword(actors+Actor::combatFlags),x
    lda z:<skillLevel
    inc a
    inc a
    sta a:.loword(actors+Actor::wallCharges),x
    rts

; Starts manaMagicTimerB (statusDuration) when character 0 holds a sword, and clears its saberHits.
Spell_ManaMagicTimerB:
    ldx z:<subjectActor
    lda a:.loword(actors+Actor::weaponType)
    .a8
    cmp #$01
    beq @holdsSword
    rts
@holdsSword:
    stz a:.loword(actors+Actor::saberHits)
    lda #$04
    sta z:<damageMultiplier
    jsr Spell_ComputeDamage
    lda z:<statusDuration
    sta a:.loword(manaMagicTimerB)
    rts

; Damage (HP + hpMax) / 2 / (10 - level); bosses take 1.
Spell_EvilGate:
    ldx z:<subjectActor
    jsr Spell_DivideLevelByTargets
    jsr Spell_ComputeDamage
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hp),x
    clc
    adc a:.loword(actors+Actor::hpMax),x
    lsr a
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$0A
    sec
    sbc z:<skillLevel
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
    sta z:<damageAmount
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_BOSS
    php
    lda z:<damageAmount
    plp
    beq @addDamage
    lda #$0001
@addDamage:
    clc
    adc a:.loword(actors+Actor::pendingDamage),x
    sta a:.loword(actors+Actor::pendingDamage),x
    sep #$20
    .a8
    rts

; Shortens or ends the buff timers, saberHits and wallCharges; attackLevel = 0;
; recalculates when the saber ends; "Can't undo Wall" while a Wall remains.
Spell_DispelMagic:
    ldx z:<subjectActor
    stz a:.loword(actors+Actor::attackLevel),x
    jsr Spell_CheckElement
    jsr Spell_ComputeDamage
    lda a:.loword(actors+Actor::refreshFlags),x
    .a8
    ora #REFRESH_STATS
    sta a:.loword(actors+Actor::refreshFlags),x
    lda z:<skillLevel
    cmp #$08
    bne @checkSingleTarget
@dispelAll:
    lda #$01
    sta a:.loword(actors+Actor::attackBuffTimer),x
    sta a:.loword(actors+Actor::hitBuffTimer),x
    sta a:.loword(actors+Actor::evadeBuffTimer),x
    sta a:.loword(actors+Actor::defenseBuffTimer),x
    stz a:.loword(actors+Actor::saberHits),x
    stz a:.loword(actors+Actor::wallCharges),x
    jmp @checkWall
@checkSingleTarget:
    cmp #$04
    bcc @shortenBuffs
    lda a:.loword(actors+Actor::spellTargetCount),y
    cmp #$01
    bne @shortenBuffs
    bra @dispelAll
@shortenBuffs:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::magicDefense),x
    lsr a
    sta z:<dpAmount
    lda z:<effectPower
    lsr a
    lsr a
    sec
    sbc z:<dpAmount
    bcs @storeAmount
    lda #$0000
@storeAmount:
    sep #$20
    .a8
    sta z:<dpAmount
    lda a:.loword(actors+Actor::attackBuffTimer),x
    sec
    sbc z:<dpAmount
    bcs @attackAtLeastOne
    lda #$00
@attackAtLeastOne:
    bne @storeAttackTimer
    lda #$01
@storeAttackTimer:
    sta a:.loword(actors+Actor::attackBuffTimer),x
    lda a:.loword(actors+Actor::hitBuffTimer),x
    sec
    sbc z:<dpAmount
    bcs @hitAtLeastOne
    lda #$00
@hitAtLeastOne:
    bne @storeHitTimer
    lda #$01
@storeHitTimer:
    sta a:.loword(actors+Actor::hitBuffTimer),x
    lda a:.loword(actors+Actor::evadeBuffTimer),x
    sec
    sbc z:<dpAmount
    bcs @evadeAtLeastOne
    lda #$00
@evadeAtLeastOne:
    bne @storeEvadeTimer
    lda #$01
@storeEvadeTimer:
    sta a:.loword(actors+Actor::evadeBuffTimer),x
    lda a:.loword(actors+Actor::defenseBuffTimer),x
    sec
    sbc z:<dpAmount
    bcs @defenseAtLeastOne
    lda #$00
@defenseAtLeastOne:
    bne @storeDefenseTimer
    lda #$01
@storeDefenseTimer:
    sta a:.loword(actors+Actor::defenseBuffTimer),x
    ldx z:<subjectActor
    lda z:<skillLevel
    inc a
    asl a
    asl a
    sta z:<dpAmount
    lda a:.loword(actors+Actor::saberHits),x
    sec
    sbc z:<dpAmount
    bpl @storeSaberHits
    lda #$00
@storeSaberHits:
    sta a:.loword(actors+Actor::saberHits),x
    lda z:<skillLevel
    inc a
    inc a
    sta z:<dpAmount
    lda a:.loword(actors+Actor::wallCharges),x
    sec
    sbc z:<dpAmount
    bpl @storeWallCharges
    lda #$00
@storeWallCharges:
    sta a:.loword(actors+Actor::wallCharges),x
@checkWall:
    lda a:.loword(actors+Actor::wallCharges),x
    bne @checkSaber
    lda a:.loword(actors+Actor::combatFlags),x
    and #$FF ^ COMBAT_FLAG_WALL
    sta a:.loword(actors+Actor::combatFlags),x
@checkSaber:
    lda a:.loword(actors+Actor::saberHits),x
    bne @checkWallStays
    lda a:.loword(actors+Actor::refreshFlags),x
    ora #REFRESH_STATS
    sta a:.loword(actors+Actor::refreshFlags),x
    jsl Stats_Recalculate
@checkWallStays:
    lda a:.loword(actors+Actor::combatFlags),x
    bit #COMBAT_FLAG_WALL
    beq @done
    jsl BattleMsg_QueueWallStays
@done:
    rts

; COMBAT_FLAG_BARRIER: barrierHp = damage (at most hpMax), barrierReduction =
; defence / 2 / spellTargetCount.
Spell_LucidBarrier:
    ldx z:<subjectActor
    .a8
    lda #$04
    sta z:<damageMultiplier
    jsr Spell_ComputeDamage
    lda a:.loword(actors+Actor::combatFlags),x
    ora #COMBAT_FLAG_BARRIER
    sta a:.loword(actors+Actor::combatFlags),x
    rep #$20
    .a16
    lda a:.loword(actors+Actor::defense),x
    lsr a
    sta f:WRDIVL
    sep #$20
    .a8
    lda a:.loword(actors+Actor::spellTargetCount),y
    sta f:WRDIVB
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hpMax),x
    cmp z:<damageAmount
    bcs @storeBarrier
    sta z:<damageAmount
@storeBarrier:
    lda z:<damageAmount
    sta a:.loword(actors+Actor::barrierHp),x
    sep #$20
    .a8
    lda f:RDDIVL
    sta a:.loword(actors+Actor::barrierReduction),x
    rts

; One of the random effects of Spell_LunarMagicEffects with its message. The index is
; Random_Below(8), 0-7: the ninth entry (Spell_LunarMagicHalveMaxMp) is never chosen here.
Spell_LunarMagic:
    ldx z:<subjectActor
    jsr Spell_CheckElement
    jsr Spell_ComputeDamage
    .a8
    lda #$08
    jsl Random_BelowFar
    rep #$20
    .a16
    and #$000F
    sep #$20
    .a8
    pha
    jsl BattleMsg_QueueEffectText
    lda #$00
    xba
    pla
    asl a
    tax
    jsr (.loword(Spell_LunarMagicEffects),x)
    rts

Spell_LunarMagicEffects:
    .addr .loword(Spell_LunarMagicHealAll)
    .addr .loword(Spell_LunarMagicBuffAll)
    .addr .loword(Spell_LunarMagicDebuffAll)
    .addr .loword(Spell_LunarMagicConfuseAll)
    .addr .loword(Spell_LunarMagicMoogleAll)
    .addr .loword(Spell_LunarMagicPygmyParty)
    .addr .loword(Spell_LunarMagicTransformEnemies)
    .addr .loword(Spell_LunarMagicSleepAll)
    .addr .loword(Spell_LunarMagicHalveMaxMp)

; pendingHeal = hpMax for every living actor in slots 0-5.
Spell_LunarMagicHealAll:
    .i16
    ldy #$0A00
    sty z:<lmActor
@nextActor:
    ldy z:<lmActor
    lda a:.loword(actors+Actor::status+1),y
    bmi @next
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hpMax),y
    sta a:.loword(actors+Actor::pendingHeal),y
    sep #$20
    .a8
@next:
    dec z:<(lmActor+1)
    dec z:<(lmActor+1)
    bpl @nextActor
    rts

; All four BUFF_*_UP on the target.
Spell_LunarMagicBuffAll:
    ldx z:<subjectActor
    lda z:<statusDuration
    sta a:.loword(actors+Actor::attackBuffTimer),x
    sta a:.loword(actors+Actor::hitBuffTimer),x
    sta a:.loword(actors+Actor::evadeBuffTimer),x
    sta a:.loword(actors+Actor::defenseBuffTimer),x
    .a8
    lda #BUFF_DEFENSE_UP | BUFF_EVADE_UP | BUFF_HIT_UP | BUFF_ATTACK_UP
    sta a:.loword(actors+Actor::buffs),x
    rts

; All four BUFF_*_DOWN on the target.
Spell_LunarMagicDebuffAll:
    ldx z:<subjectActor
    lda z:<statusDuration
    sta a:.loword(actors+Actor::attackBuffTimer),x
    sta a:.loword(actors+Actor::hitBuffTimer),x
    sta a:.loword(actors+Actor::evadeBuffTimer),x
    sta a:.loword(actors+Actor::defenseBuffTimer),x
    .a8
    lda #BUFF_DEFENSE_DOWN | BUFF_EVADE_DOWN | BUFF_HIT_DOWN | BUFF_ATTACK_DOWN
    sta a:.loword(actors+Actor::buffs),x
    rts

; STATUS_CONFUSED on slots 0-5.
Spell_LunarMagicConfuseAll:
    .i16
    ldy #$0A00
    sty z:<lmActor
@nextActor:
    ldy z:<lmActor
    lda a:.loword(actors+Actor::status),y
    .a8
    ora #STATUS_CONFUSED
    sta a:.loword(actors+Actor::status),y
    dec z:<(lmActor+1)
    dec z:<(lmActor+1)
    bpl @nextActor
    rts

; STATUS_MOOGLE on slots 0-5.
Spell_LunarMagicMoogleAll:
    .i16
    ldy #$0A00
    sty z:<lmActor
@nextActor:
    ldy z:<lmActor
    lda a:.loword(actors+Actor::status+1),y
    .a8
    ora #.hibyte(STATUS_MOOGLE)
    sta a:.loword(actors+Actor::status+1),y
    dec z:<(lmActor+1)
    dec z:<(lmActor+1)
    bpl @nextActor
    rts

; STATUS_PYGMY on slots 0-2.
Spell_LunarMagicPygmyParty:
    .i16
    ldy #$0400
    sty z:<lmActor
@nextActor:
    ldy z:<lmActor
    lda a:.loword(actors+Actor::status+1),y
    .a8
    ora #.hibyte(STATUS_PYGMY)
    sta a:.loword(actors+Actor::status+1),y
    dec z:<(lmActor+1)
    dec z:<(lmActor+1)
    bpl @nextActor
    rts

; STATUS_TRANSFORMED on slots 3-5.
Spell_LunarMagicTransformEnemies:
    .i16
    ldy #$0600
    sty z:<lmActor
@nextActor:
    ldy z:<lmActor
    lda a:.loword(actors+Actor::status+1),y
    .a8
    ora #.hibyte(STATUS_TRANSFORMED)
    sta a:.loword(actors+Actor::status+1),y
    inc z:<(lmActor+1)
    inc z:<(lmActor+1)
    lda z:<(lmActor+1)
    cmp #$0C
    bne @nextActor
    rts

; STATUS_UNCONSCIOUS on slots 0-5.
Spell_LunarMagicSleepAll:
    .i16
    ldy #$0A00
    sty z:<lmActor
@nextActor:
    ldy z:<lmActor
    lda a:.loword(actors+Actor::status),y
    .a8
    ora #STATUS_UNCONSCIOUS
    sta a:.loword(actors+Actor::status),y
    dec z:<(lmActor+1)
    dec z:<(lmActor+1)
    bpl @nextActor
    rts

; Halves the caster's mpMax. Entry 8 of Spell_LunarMagicEffects, which Spell_LunarMagic never
; selects (its index is 0-7); no other reference.
Spell_LunarMagicHalveMaxMp:
    ldy z:<sourceActor
    lda a:.loword(actors+Actor::mpMax),y
    lsr a
    sta a:.loword(actors+Actor::mpMax),y
    rts
