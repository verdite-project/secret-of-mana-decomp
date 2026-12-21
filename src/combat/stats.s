; combat/stats.s
; C0:4358-C0:4E6B
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Stats_AwardWeaponExp, Stats_SkillExpPerLevel, Stats_AwardPartyExp, Gold_AwardMonsterGold
.export Stats_Recalculate, Stats_RecalculateMonster, Stats_LoadAttackRecord, Combat_ResetPartyState
.export Stats_ReequipPartyWeapons, Stats_InitCharacter, Stats_ClearCombatFields

; Weapon experience for a kill: (9 - killer's weaponLevel), halved when the monster's level is
; below the killer's, goes to the killer, half of that to the two characters other than the
; monster's weaponHitBy. Nothing when weaponHitBy is negative. In: X = monster, Y = killer.
; X and Y are not preserved.
Stats_AwardWeaponExp:
    .a8
    lda #$09
    sec
    sbc a:.loword(actors+Actor::weaponLevel),y
    sta z:<awGain
    lda a:.loword(actors+Actor::level),x
    cmp a:.loword(actors+Actor::level),y
    bcs @checkHitters
    lsr z:<awGain
@checkHitters:
    lda a:.loword(actors+Actor::weaponHitBy),x
    bpl @checkHitterSlot
    rts
@checkHitterSlot:
    bne @hitterNotSlot0
    jsr Stats_AddWeaponExp
    lsr z:<awGain
    .i16
    ldy #$0200
    jsr Stats_AddWeaponExp
    ldy #$0400
    jsr Stats_AddWeaponExp
    rts
@hitterNotSlot0:
    cmp #$02
    beq @hitterSlot2
    jsr Stats_AddWeaponExp
    lsr z:<awGain
    ldy #$0000
    jsr Stats_AddWeaponExp
    ldy #$0400
    jsr Stats_AddWeaponExp
    rts
@hitterSlot2:
    jsr Stats_AddWeaponExp
    lsr z:<awGain
    ldy #$0000
    jsr Stats_AddWeaponExp
    ldy #$0200
    jsr Stats_AddWeaponExp
    rts

Stats_SkillExpPerLevel:
    .byte $63, $63, $63, $63, $63, $63, $63, $63, $63, $63, $63

; Adds awGain weapon experience to character Y for the type of its current weapon, if its
; slotState is 1 and it is alive. At the level cap (weaponLevel = eventFlags+176[type] + 1) the
; experience is set to 0. Reaching Stats_SkillExpPerLevel (99) raises the type's nibble of
; weaponLevels (exp capped instead at level 8), recalculates stats, queues "Weapon Skill up"
; and plays sound $CE.
Stats_AddWeaponExp:
    lda a:.loword(actors+Actor::slotState),y
    .a8
    cmp #SLOT_ACTIVE
    beq @checkAlive
    rts
@checkAlive:
    lda a:.loword(actors+Actor::status+1),y
    bpl @addExp
    rts
@addExp:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::weaponLevel),y
    and #$00FF
    tax
    sep #$20
    .a8
    lda f:Stats_SkillExpPerLevel,x
    sta z:<weExpNeeded
    lda a:.loword(actors+Actor::weaponType),y
    tax
    lda a:.loword(eventFlags+176),x
    inc a
    sta z:<weLevelCap
    sty z:<weActor
    sty z:<weTypeIndex
    lda a:.loword(actors+Actor::weaponLevel),y
    cmp z:<weLevelCap
    bne @belowCap
    stz z:<weNewExp
    jmp Stats_StoreWeaponExp
@belowCap:
    lda a:.loword(actors+Actor::weaponType),y
    sta z:<weTypeIndex
    ldy z:<weTypeIndex
    lda a:.loword(actors+Actor::weaponExp),y
    clc
    adc z:<weGain
    sta z:<weNewExp
    ldy z:<weActor
    lda z:<weNewExp
    cmp z:<weExpNeeded
    bcc Stats_StoreWeaponExp
    lda a:.loword(actors+Actor::weaponLevel),y
    cmp #$08
    bne @levelUp
    lda z:<weExpNeeded
    sta z:<weNewExp
    bra Stats_StoreWeaponExp
@levelUp:
    stz z:<weNewExp
    lda a:.loword(actors+Actor::weaponType),y
    sta z:<weExpNeeded
    lsr a
    sta z:<weTypeIndex
    ldy z:<weTypeIndex
    lda z:<weExpNeeded
    bit #$01
    bne @oddType
    lda a:.loword(actors+Actor::weaponLevels),y
    clc
    adc #$10
    sta a:.loword(actors+Actor::weaponLevels),y
    bra @storeLevel
@oddType:
    lda a:.loword(actors+Actor::weaponLevels),y
    inc a
    sta a:.loword(actors+Actor::weaponLevels),y
@storeLevel:
    jsr Stats_StoreWeaponExp
    ldx z:<weActor
    jsl Stats_Recalculate
    jsr BattleMsg_QueueWeaponSkillUp
    lda #$CE
    jsr Combat_PlaySound
    rts

; Stores weNewExp as the weapon experience of the current weapon type of character weActor.
Stats_StoreWeaponExp:
    ldy z:<weActor
    lda a:.loword(actors+Actor::weaponType),y
    sta z:<weTypeIndex
    ldy z:<weTypeIndex
    lda z:<weNewExp
    sta a:.loword(actors+Actor::weaponExp),y
    rts
    ; REP #$10 falling into the next routine; nothing branches, jumps or points here.
@unreachedIndex16:
    rep #$10
    .i16

; Adds the monster's (subjectActor) exp to every character with slotState 1 and HP > 0
; (clamped to 9,999,999) and raises the level while exp >= expNext, up to level byte $62:
; stats, full HP, message "reaches Lv", sound $AF, combatEvents bit 6. The walk uses the
; high byte of sourceActor (4, 2, 0) and leaves it $FE: sourceActor is lost.
Stats_AwardPartyExp:
    .a8
    lda #$04
    sta z:<(sourceActor+1)
@nextCharacter:
    ldx z:<sourceActor
    lda a:.loword(actors+Actor::slotState),x
    cmp #SLOT_ACTIVE
    bne @skipCharacter
    ldy a:.loword(actors+Actor::hp),x
    beq @skipCharacter
    bra @addExp
@skipCharacter:
    dec z:<(sourceActor+1)
    dec z:<(sourceActor+1)
    bpl @nextCharacter
    rts
@addExp:
    ldy z:<subjectActor
    rep #$20
    .a16
    lda a:.loword(actors+Actor::exp),y
    clc
    adc a:.loword(actors+Actor::exp),x
    sta z:<numberWork
    sep #$20
    .a8
    lda #$00
    adc a:.loword(actors+Actor::exp+2),x
    sta z:<(numberWork+2)
    jsr Gold_ClampWork
    rep #$20
    .a16
    lda z:<numberWork
    sta a:.loword(actors+Actor::exp),x
    sep #$20
    .a8
    lda z:<(numberWork+2)
    sta a:.loword(actors+Actor::exp+2),x
@checkLevelUp:
    lda a:.loword(actors+Actor::level),x
    cmp #$62
    beq @noLevelUp
    lda a:.loword(actors+Actor::expNext+2),x
    cmp a:.loword(actors+Actor::exp+2),x
    beq @compareExpLow
    bcs @noLevelUp
@compareExpLow:
    bcc @raiseLevel
    rep #$20
    .a16
    lda a:.loword(actors+Actor::expNext),x
    cmp a:.loword(actors+Actor::exp),x
    beq @raiseLevel
    bcs @noLevelUp
@raiseLevel:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::level),x
    inc a
    sta a:.loword(actors+Actor::level),x
    jsl Stats_Recalculate
    jsr BattleMsg_QueueLevelUp
    lda #$AF
    jsr Combat_PlaySound
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hpMax),x
    sta a:.loword(actors+Actor::hp),x
    sep #$20
    .a8
    lda z:<combatEvents
    ora #COMBAT_EVENT_REFRESH_PARTY
    sta z:<combatEvents
    jmp @checkLevelUp
@noLevelUp:
    sep #$20
    dec z:<(sourceActor+1)
    dec z:<(sourceActor+1)
    bmi @done
    jmp @nextCharacter
@done:
    rts

; Adds the monster's reward (gold) to the party's gold, clamped to 9,999,999.
Gold_AwardMonsterGold:
    ldx z:<subjectActor
    rep #$20
    .a16
    lda a:.loword(actors+Actor::reward),x
    clc
    adc a:.loword(gold)
    sta z:<numberWork
    sep #$20
    .a8
    lda #$00
    adc a:.loword(gold+2)
    sta z:<(numberWork+2)
    jsr Gold_ClampWork
    rep #$20
    .a16
    lda z:<numberWork
    sta a:.loword(gold)
    sep #$20
    .a8
    lda z:<(numberWork+2)
    sta a:.loword(gold+2)
    rts

; Sets D = $0300, DB = $7E and selects the record for the Stats_ routines.
; In: X = actor (masked to $1FFF). Out: statsActor, statsSlot; X = statsActor.
Stats_SelectActor:
    rep #$30
    .a16
    .i16
    lda #$0300
    tcd
    txa
    and #$1FFF
    sta z:<statsActor
    tax
    sep #$20
    .a8
    xba
    lsr a
    sta z:<statsSlot
    lda #$7E
    pha
    plb
    rts

; Recalculates all derived stats of an actor. Far (JSL); X = actor.
; Characters: level row, equipment pointers, weapon level, armour and weapon bonuses,
; clamp, weapon, critical, elements, armour, clamp, status chance. Non-combat objects:
; nothing. Others continue at Stats_RecalculateMonsterBody.
; Out: X = the actor masked to $1FFF (not the caller's X); Y not preserved; D, DB, P restored.
Stats_Recalculate:
    phd
    phb
    php
    jsr Stats_SelectActor
    jsr Stats_ClassifyActor
    lda a:.loword(actors+Actor::kindFlags),x
    .a8
    bit #ACTOR_KIND_NONCOMBAT
    beq @checkCharacter
    jmp Stats_RecalculateDone
@checkCharacter:
    lda a:.loword(actors+Actor::kindFlags),x
    bmi @recalcCharacter
    jmp Stats_RecalculateMonsterBody
@recalcCharacter:
    jsr Stats_LoadCharacterLevel
    jsr Stats_SetEquipPointers
    jsr Stats_GetWeaponLevel
    jsr Stats_ApplyArmorBonuses
    jsr Stats_ApplyWeaponBonuses
    jsr Stats_ClampAttributes
    jsr Stats_ApplyWeapon
    jsr Stats_ComputeCritical
    jsr Stats_ApplyArmorElements
    jsr Stats_ApplyArmor
    jsr Stats_ClampDerived
    phy
    .i16
    ldy #.loword(Stats_Weapons+11)
    lda [<weaponRecordPtr],y
    ply
    sta a:.loword(actors+Actor::statusChance),x

; Common exit of the Stats_Recalculate family: PLP / PLB / PLD / RTL.
Stats_RecalculateDone:
    plp
    plb
    pld
    rtl
    ; REP #$10 falling into the next routine; nothing branches, jumps or points here.
@unreachedIndex16:
    rep #$10
    .i16

; Recalculates a monster (X = actor; skipped for orbs, chests and non-combat objects);
; sets REFRESH_STATS. Bosses go to Stats_ApplyAttackRecord. Others: weapon level,
; monster record, weapon record, bonuses, critical = weapon byte 6, status chance,
; elements, status protection | $1200, clamp.
Stats_RecalculateMonster:
    phd
    phb
    php
    jsr Stats_SelectActor
    jsr Stats_ClassifyActor
    lda a:.loword(actors+Actor::kindFlags),x
    .a8
    bit #ACTOR_KIND_ORB_OR_CHEST|ACTOR_KIND_NONCOMBAT
    beq @markStats
    jmp Stats_RecalculateDone
@markStats:
    lda a:.loword(actors+Actor::refreshFlags),x
    ora #REFRESH_STATS
    sta a:.loword(actors+Actor::refreshFlags),x

; Monster part of Stats_Recalculate / Stats_RecalculateMonster (see Stats_RecalculateMonster).
Stats_RecalculateMonsterBody:
    lda a:.loword(actors+Actor::kindFlags),x
    .a8
    bit #ACTOR_KIND_BOSS
    bne Stats_ApplyAttackRecord
    jsr Stats_GetWeaponLevel
    jsr Stats_ReloadMonsterRecord
    jsr Stats_SetEquipPointers
    jsr Stats_ApplyWeaponBonuses
    jsr Stats_ClampAttributes
    jsr Stats_ApplyWeapon
    phy
    .i16
    ldy #.loword(Stats_Weapons+6)
    lda [<weaponRecordPtr],y
    ply
    sta a:.loword(actors+Actor::criticalRate),x
    phy
    ldy #.loword(Stats_Weapons+11)
    lda [<weaponRecordPtr],y
    ply
    sta a:.loword(actors+Actor::statusChance),x
    jsr Stats_ApplyMonsterElements
    lda a:.loword(actors+Actor::statusProtect+1),x
    ora #.hibyte(STATUS_MOOGLE|STATUS_PYGMY)
    sta a:.loword(actors+Actor::statusProtect+1),x
    jsr Stats_ClampDerived
    plp
    plb
    pld
    rtl

; Loads an attack record (Stats_SpecialAttacks, 7 bytes each) as the actor's attack: A is
; stored as attackRecord and weapon, then (Stats_ApplyAttackRecord) the monster record is
; reloaded (its bytes 23-24 replace weapon / weaponAlt), attributes clamped, elements applied, statusProtect |= $1200, and from the record:
; species, hit, attack + strength, status, status chance; attackLevel and weaponLevel from
; weaponLevels. In: A = record, X = actor. RTL (jump-table slot).
Stats_LoadAttackRecord:
    phd
    phb
    php
    sep #$20
    .a8
    pha
    jsr Stats_SelectActor
    pla
    sta a:.loword(actors+Actor::attackRecord),x
    sta a:.loword(actors+Actor::weapon),x

; Second half of Stats_LoadAttackRecord; also the boss path of Stats_RecalculateMonster.
Stats_ApplyAttackRecord:
    jsr Stats_ClassifyActor
    jsr Stats_ReloadMonsterRecord
    jsr Stats_SetEquipPointers
    jsr Stats_ClampAttributes
    jsr Stats_ApplyMonsterElements
    lda a:.loword(actors+Actor::statusProtect+1),x
    .a8
    ora #.hibyte(STATUS_PYGMY|STATUS_MOOGLE)
    sta a:.loword(actors+Actor::statusProtect+1),x
    txy
    lda a:.loword(actors+Actor::attackRecord),x
    sta f:WRMPYA
    lda #$07
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    tax
    lda f:Stats_SpecialAttacks+4,x
    sta a:.loword(actors+Actor::attackStatus),y
    lda f:Stats_SpecialAttacks,x
    sta a:.loword(actors+Actor::attackSpecies),y
    sep #$20
    .a8
    lda f:Stats_SpecialAttacks+2,x
    sta a:.loword(actors+Actor::hitRate),y
    lda f:Stats_SpecialAttacks+3,x
    clc
    adc a:.loword(actors+Actor::strength),y
    sta a:.loword(actors+Actor::attackPower),y
    lda f:Stats_SpecialAttacks+6,x
    sta a:.loword(actors+Actor::statusChance),y
    lda a:.loword(actors+Actor::weaponLevels),y
    sta a:.loword(actors+Actor::weaponLevel),y
    sta a:.loword(actors+Actor::attackLevel),y
    tyx
    jsr Stats_ClampDerived
    plp
    plb
    pld
    rtl

; Loads the character level row: hpMax, mpMax, the five attributes (Stats_CharacterLevels +
; (baseType - $80) * $318 + level * 8) and expNext (Stats_ExpToNextLevel + level * 3). A character
; whose bit is not exactly the low nibble of any controllerCharMask byte gets the 2-bit fields
; of Stats_AllyAttributeBonus[aiGridCell[statsSlot]] (the action-grid cell chosen for that
; character) on strength, agility and constitution
; (1 = +1, 2 = +2, 3 = -1). In: X = statsActor. Out: X = statsActor.
Stats_LoadCharacterLevel:
    lda a:.loword(actors+Actor::baseType),x
    sec
    .a8
    sbc #$80
    rep #$20
    .a16
    and #$00FF
    tay
    lda #$0318
    sta z:<levelRowStride
    lda #$0000
@multiplyRow:
    dey
    bmi @haveRowOffset
    clc
    adc z:<levelRowStride
    bra @multiplyRow
@haveRowOffset:
    sta z:<clCharOffset
    lda a:.loword(actors+Actor::level),x
    and #$00FF
    asl a
    asl a
    asl a
    clc
    adc z:<clCharOffset
    txy
    tax
    lda f:Stats_CharacterLevels,x
    sta a:.loword(actors+Actor::hpMax),y
    sep #$20
    .a8
    lda f:Stats_CharacterLevels+2,x
    sta a:.loword(actors+Actor::mpMax),y
    lda f:Stats_CharacterLevels+3,x
    sta a:.loword(actors+Actor::strength),y
    lda f:Stats_CharacterLevels+4,x
    sta a:.loword(actors+Actor::agility),y
    lda f:Stats_CharacterLevels+5,x
    sta a:.loword(actors+Actor::constitution),y
    lda f:Stats_CharacterLevels+6,x
    sta a:.loword(actors+Actor::intelligence),y
    lda f:Stats_CharacterLevels+7,x
    sta a:.loword(actors+Actor::wisdom),y
    lda a:.loword(actors+Actor::level),y
    sta f:WRMPYA
    lda #$03
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    tax
    lda f:Stats_ExpToNextLevel,x
    sta a:.loword(actors+Actor::expNext),y
    sep #$20
    .a8
    lda f:Stats_ExpToNextLevel+2,x
    sta a:.loword(actors+Actor::expNext+2),y
    ldx z:<statsActor
    lda z:<statsSlot
    inc a
    cmp #$03
    bne @findController
    inc a
@findController:
    sta z:<wantedCharBit
    lda a:controllerCharMask
    and #$0F
    cmp z:<wantedCharBit
    beq @done
    lda a:controllerCharMask+1
    and #$0F
    cmp z:<wantedCharBit
    beq @done
    lda a:controllerCharMask+2
    and #$0F
    cmp z:<wantedCharBit
    beq @done
    bra @applyAllyBonus
@done:
    rts
@applyAllyBonus:
    lda #$00
    xba
    lda z:<statsSlot
    tay
    lda a:.loword(aiGridCell),y
    tax
    lda f:Stats_AllyAttributeBonus,x
    sta z:<allyBonusBits
    lda #$03
    sta z:<clAttributesLeft
    ldx z:<statsActor
@nextAttribute:
    lda z:<allyBonusBits
    and #$03
    beq @nextBonus
    cmp #$01
    bne @checkPlusTwo
    inc a:.loword(actors+Actor::strength),x
    bra @nextBonus
@checkPlusTwo:
    cmp #$02
    bne @minusOne
    inc a:.loword(actors+Actor::strength),x
    inc a:.loword(actors+Actor::strength),x
    bra @nextBonus
@minusOne:
    dec a:.loword(actors+Actor::strength),x
@nextBonus:
    lsr z:<allyBonusBits
    lsr z:<allyBonusBits
    inx
    dec z:<clAttributesLeft
    bne @nextAttribute
    ldx z:<statsActor
    rts

Stats_AllyAttributeBonus:
    .byte $35, $04, $04, $17, $32, $00, $00, $23, $32, $00, $00, $23, $35, $04, $04, $17

; Copies the combat fields of the monster record (Stats_Monsters, 29 bytes) of baseType, or of
; typeId while STATUS_TRANSFORMED (unless typeId >= $80): four attributes (not constitution), evade, defences,
; absorbFlags/baseElements, spellPower, statusProtect, weapon / weaponAlt, and combatFlags bit 1
; (cleared first) from record byte 25 bit 0. In/Out: X = statsActor.
Stats_ReloadMonsterRecord:
    lda a:.loword(actors+Actor::combatFlags),x
    .a8
    and #$FD
    sta a:.loword(actors+Actor::combatFlags),x
    lda a:.loword(actors+Actor::status+1),x
    bit #.hibyte(STATUS_TRANSFORMED)
    beq @useBaseType
    lda a:.loword(actors+Actor::typeId),x
    bmi @useBaseType
    bra @loadRecord
@useBaseType:
    lda a:.loword(actors+Actor::baseType),x
@loadRecord:
    sta f:WRMPYA
    lda #$1D
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    tax
    ldy z:<statsActor
    lda f:Stats_Monsters+4,x
    sta a:.loword(actors+Actor::strength),y
    lda f:Stats_Monsters+6,x
    sta a:.loword(actors+Actor::intelligence),y
    lda f:Stats_Monsters+8,x
    sta a:.loword(actors+Actor::evade),y
    lda f:Stats_Monsters+10,x
    sta a:.loword(actors+Actor::defense+1),y
    lda f:Stats_Monsters+12,x
    sta a:.loword(actors+Actor::magicDefense),y
    lda f:Stats_Monsters+14,x
    sta a:.loword(actors+Actor::absorbFlags),y
    lda f:Stats_Monsters+9,x
    sta a:.loword(actors+Actor::defense),y
    lda f:Stats_Monsters+12,x
    sta a:.loword(actors+Actor::magicDefense),y
    lda f:Stats_Monsters+18,x
    sta a:.loword(actors+Actor::spellPower),y
    lda f:Stats_Monsters+20,x
    sta a:.loword(actors+Actor::statusProtect),y
    lda f:Stats_Monsters+25,x
    and #$0001
    asl a
    ora a:.loword(actors+Actor::combatFlags),y
    sta a:.loword(actors+Actor::combatFlags),y
    lda f:Stats_Monsters+23,x
    sta a:.loword(actors+Actor::weapon),y
    tyx
    sep #$20
    .a8
    rts

; Sets hitSound from the type record (Ai_TypeTable byte 15 of typeId) and rebuilds kindFlags
; from baseType (see ACTOR_KIND_*; bits 1-3 kept). damageBonus = eventFlags+252 for characters,
; eventFlags+251 for monsters other than Shadow X (which return before it); orbs and chests also
; get status = STATUS_FROZEN. In: statsActor.
Stats_ClassifyActor:
    lda a:.loword(actors+Actor::typeId),x
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    .a8
    lda f:Ai_TypeTable+15,x
    ldx z:<statsActor
    sta a:.loword(actors+Actor::hitSound),x
    lda a:.loword(actors+Actor::kindFlags),x
    and #$FF ^ (ACTOR_KIND_SHADOW_X|ACTOR_KIND_ORB_OR_CHEST|ACTOR_KIND_NONCOMBAT|ACTOR_KIND_BOSS|ACTOR_KIND_CHARACTER)
    sta a:.loword(actors+Actor::kindFlags),x
    lda a:.loword(actors+Actor::baseType),x
    bmi @character
    cmp #$2E
    beq @markShadowX
    cmp #$3F
    beq @markShadowX
    cmp #$20
    beq @markShadowX
    bra @monsterOrObject
@markShadowX:
    lda a:.loword(actors+Actor::kindFlags),x
    ora #ACTOR_KIND_SHADOW_X
    sta a:.loword(actors+Actor::kindFlags),x
    rts
@monsterOrObject:
    lda a:.loword(eventFlags+251)
    sta a:.loword(actors+Actor::damageBonus),x
    lda a:.loword(actors+Actor::baseType),x
    cmp #AI_TYPE_FIRST_BOSS
    bcc @checkOrbOrChest
    lda a:.loword(actors+Actor::kindFlags),x
    ora #ACTOR_KIND_BOSS
    sta a:.loword(actors+Actor::kindFlags),x
@done:
    rts
@checkOrbOrChest:
    cmp #$55
    bcc @done
    lda a:.loword(actors+Actor::kindFlags),x
    ora #ACTOR_KIND_ORB_OR_CHEST
    sta a:.loword(actors+Actor::kindFlags),x
    lda #STATUS_FROZEN
    sta a:.loword(actors+Actor::status),x
    rts
@character:
    lda a:.loword(actors+Actor::baseType),x
    cmp #AI_TYPE_FIRST_NONCOMBAT
    bcs @nonCombat
    lda a:.loword(actors+Actor::kindFlags),x
    ora #ACTOR_KIND_CHARACTER
    sta a:.loword(actors+Actor::kindFlags),x
    lda a:.loword(eventFlags+252)
    sta a:.loword(actors+Actor::damageBonus),x
    rts
@nonCombat:
    lda a:.loword(actors+Actor::kindFlags),x
    ora #ACTOR_KIND_NONCOMBAT
    sta a:.loword(actors+Actor::kindFlags),x
    rts

; Sets armorRecordPtrs to the three armour records and (not for bosses)
; weaponRecordPtr to weapon or weaponAlt; characters copy weapon byte 0 to weaponType.
Stats_SetEquipPointers:
    .a8
    lda #$D0
    sta z:<(armorRecordPtrs+8)
    sta z:<(armorRecordPtrs+5)
    sta z:<(armorRecordPtrs+2)
    sta z:<(weaponRecordPtr+2)
    lda #$0A
    sta f:WRMPYA
    lda a:.loword(actors+Actor::armor),x
    sta f:WRMPYB
    rep #$20
    .a16
    nop
    nop
    nop
    lda f:RDMPYL
    sta z:<(armorRecordPtrs+6)
    sep #$20
    .a8
    lda a:.loword(actors+Actor::armor+1),x
    sta f:WRMPYB
    rep #$20
    .a16
    nop
    nop
    nop
    lda f:RDMPYL
    sta z:<(armorRecordPtrs+3)
    sep #$20
    .a8
    lda a:.loword(actors+Actor::armor+2),x
    sta f:WRMPYB
    rep #$20
    .a16
    nop
    nop
    nop
    lda f:RDMPYL
    sta z:<armorRecordPtrs
    sep #$20
    .a8
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_BOSS
    beq @setWeaponPointer
    rts
@setWeaponPointer:
    ldy z:<statsActor
    lda a:.loword(actors+Actor::weaponType),x
    bpl @haveWeaponSlot
    iny
@haveWeaponSlot:
    lda a:.loword(actors+Actor::weapon),y
    sta f:WRMPYA
    lda #$0C
    sta f:WRMPYB
    rep #$20
    .a16
    nop
    nop
    nop
    lda f:RDMPYL
    sta z:<weaponRecordPtr
    sep #$20
    .a8
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @done
    phy
    .i16
    ldy #.loword(Stats_Weapons)
    lda [<weaponRecordPtr],y
    ply
    sta a:.loword(actors+Actor::weaponType),x
@done:
    rts

; weaponLevel = the weaponLevels nibble of weaponType (characters) or of type 1 (others). For
; actor slot 0 also clears manaSwordPower and, when both Mana Magic timers run and its
; weaponType is 1, sets attackElement = ELEMENT_TREE and manaSwordPower = (sum of the 8 weaponExp) / 100
; + (sum of the 8 level nibbles) / 8. In: X = actor.
Stats_GetWeaponLevel:
    .a8
    lda #$00
    xba
    stx z:<wlTypeIndex
    lda a:.loword(actors+Actor::weaponType),x
    sta z:<wlWeaponType
    lda a:.loword(actors+Actor::kindFlags),x
    bmi @readLevelPair
    lda #$01
    sta z:<wlWeaponType
@readLevelPair:
    lda z:<wlWeaponType
    lsr a
    sta z:<wlTypeIndex
    ldy z:<wlTypeIndex
    lda a:.loword(actors+Actor::weaponLevels),y
    sta z:<wlLevelPair
    lda #$01
    bit z:<wlWeaponType
    bne @lowNibble
    lsr z:<wlLevelPair
    lsr z:<wlLevelPair
    lsr z:<wlLevelPair
    lsr z:<wlLevelPair
@lowNibble:
    lda z:<wlLevelPair
    and #$0F
    sta a:.loword(actors+Actor::weaponLevel),x
    lda z:<statsSlot
    beq @character0
@done:
    rts
@character0:
    stz a:.loword(manaSwordPower)
    jsr Stats_CheckManaSwordTimers
    bcc @done
    lda a:.loword(actors+Actor::weaponType)
    cmp #$01
    beq @computeManaPower
    rts
@computeManaPower:
    lda #ELEMENT_TREE
    sta a:.loword(actors+Actor::attackElement),x
    rep #$20
    .a16
    stz z:<wlExpSum
    .i16
    ldy #$0007
@sumExp:
    lda a:.loword(actors+Actor::weaponExp),y
    and #$00FF
    clc
    adc z:<wlExpSum
    sta z:<wlExpSum
    dey
    bpl @sumExp
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$64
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
    sta z:<wlExpSum
    lda #$07
    sta z:<wlTypeCounter
    lda #$00
    sta z:<wlLevelSum
    xba
@sumLevels:
    lda z:<wlTypeCounter
    lsr a
    php
    tay
    lda a:.loword(actors+Actor::weaponLevels),y
    sta z:<wlLevelNibble
    plp
    bcs @addNibble
    lsr z:<wlLevelNibble
    lsr z:<wlLevelNibble
    lsr z:<wlLevelNibble
    lsr z:<wlLevelNibble
@addNibble:
    lda z:<wlLevelNibble
    and #$0F
    clc
    adc z:<wlLevelSum
    sta z:<wlLevelSum
    dec z:<wlTypeCounter
    bpl @sumLevels
    lda z:<wlLevelSum
    lsr a
    lsr a
    lsr a
    clc
    adc z:<wlExpSum
    sta a:.loword(manaSwordPower)
    rts

; Carry set when both Mana Magic timers are running.
Stats_CheckManaSwordTimers:
    lda a:.loword(manaMagicTimerB)
    bne @checkTimerA
    clc
    rts
@checkTimerA:
    lda a:.loword(manaMagicTimerA)
    bne @bothRunning
    clc
    rts
@bothRunning:
    sec
    rts

; hitRate = weapon byte 7 + agility / 4 (99 at most), attackPower = byte 8 + strength; when
; neither Mana Magic timer (word read of manaMagicTimerA) runs and saberHits is 0, clears
; attackElement and sets attackStatus = bytes 9-10; attackSpecies = byte 5.
; Out: A = weapon byte 0 | (weaponType & $80).
Stats_ApplyWeapon:
    lda a:.loword(actors+Actor::agility),x
    lsr a
    lsr a
    sta z:<agilityQuarter
    phy
    .i16
    ldy #.loword(Stats_Weapons+7)
    lda [<weaponRecordPtr],y
    ply
    clc
    adc z:<agilityQuarter
    .a8
    cmp #$63
    bcc @storeHitRate
    lda #$63
@storeHitRate:
    sta a:.loword(actors+Actor::hitRate),x
    phy
    ldy #.loword(Stats_Weapons+8)
    lda [<weaponRecordPtr],y
    ply
    clc
    adc a:.loword(actors+Actor::strength),x
    sta a:.loword(actors+Actor::attackPower),x
    rep #$20
    .a16
    lda a:.loword(manaMagicTimerA)
    sep #$20
    .a8
    bne @setSpecies
    lda a:.loword(actors+Actor::saberHits),x
    bne @setSpecies
    stz a:.loword(actors+Actor::attackElement),x
    rep #$20
    .a16
    phy
    ldy #.loword(Stats_Weapons+9)
    lda [<weaponRecordPtr],y
    ply
    sta a:.loword(actors+Actor::attackStatus),x
    sep #$20
    .a8
@setSpecies:
    phy
    ldy #.loword(Stats_Weapons+5)
    lda [<weaponRecordPtr],y
    ply
    sta a:.loword(actors+Actor::attackSpecies),x
    phy
    ldy #.loword(Stats_Weapons)
    lda [<weaponRecordPtr],y
    ply
    sta z:<returnedWeaponBits
    lda a:.loword(actors+Actor::weaponType),x
    and #$80
    ora z:<returnedWeaponBits
    rts

; criticalRate = 3 * weaponLevel + weapon byte 6, halved for weapon types above 4.
Stats_ComputeCritical:
    lda a:.loword(actors+Actor::weaponLevel),x
    asl a
    clc
    adc a:.loword(actors+Actor::weaponLevel),x
    sta z:<crRate
    .i16
    ldy #.loword(Stats_Weapons+6)
    clc
    adc [<weaponRecordPtr],y
    sta z:<crRate
    .a8
    lda #$04
    cmp a:.loword(actors+Actor::weaponType),x
    bcs @storeCritical
    lsr z:<crRate
@storeCritical:
    lda z:<crRate
    sta a:.loword(actors+Actor::criticalRate),x
    rts

; Elements of the three armour pieces (byte 6, OR) -> resistMask high byte; their
; opposite elements (pairs swapped) -> weakMask high byte.
Stats_ApplyArmorElements:
    .i16
    ldy #.loword(Stats_Armor+6)
    lda [<(armorRecordPtrs+6)],y
    ora [<(armorRecordPtrs+3)],y
    ora [<armorRecordPtrs],y
    sta a:.loword(actors+Actor::resistMask+1),x
    stz a:.loword(actors+Actor::resistMask),x
    sta z:<aeResist
    asl a
    .a8
    and #$2A
    sta z:<aeSwapped
    lda z:<aeResist
    lsr a
    and #$15
    ora z:<aeSwapped
    and #$3F
    sta a:.loword(actors+Actor::weakMask+1),x
    stz a:.loword(actors+Actor::weakMask),x
    rts

; The same from baseElements for monsters (resistMask high byte, weakMask high byte; the weakMask
; low byte is left as it is).
Stats_ApplyMonsterElements:
    lda a:.loword(actors+Actor::baseElements),x
    sta z:<meBaseElements
    sta a:.loword(actors+Actor::resistMask+1),x
    lda a:.loword(actors+Actor::absorbFlags),x
    stz a:.loword(actors+Actor::resistMask),x
    lda z:<meBaseElements
    asl a
    .a8
    and #$2A
    sta z:<meSwappedBits
    lda z:<meBaseElements
    lsr a
    and #$15
    ora z:<meSwappedBits
    and #$3F
    sta a:.loword(actors+Actor::weakMask+1),x
    rts

; Evade = agility / 4 + the three armours' byte 2, magic evade = wisdom / 4 + bytes 4, defence =
; constitution + bytes 1, magic defence = wisdom + bytes 3 (16-bit sums), status protection = OR
; of bytes 7-8 | STATUS_TRANSFORMED.
Stats_ApplyArmor:
    .i16
    ldy #.loword(Stats_Armor+2)
    lda a:.loword(actors+Actor::agility),x
    lsr a
    lsr a
    clc
    adc [<(armorRecordPtrs+6)],y
    clc
    adc [<(armorRecordPtrs+3)],y
    clc
    adc [<armorRecordPtrs],y
    sta a:.loword(actors+Actor::evade),x
    lda a:.loword(actors+Actor::wisdom),x
    lsr a
    lsr a
    ldy #.loword(Stats_Armor+4)
    clc
    adc [<(armorRecordPtrs+6)],y
    clc
    adc [<(armorRecordPtrs+3)],y
    clc
    adc [<armorRecordPtrs],y
    sta a:.loword(actors+Actor::magicEvade),x
    .a8
    lda #$00
    sta z:<(aaBaseStat+1)
    sta z:<(aaArmorStat2+1)
    sta z:<(aaArmorStat1+1)
    lda a:.loword(actors+Actor::constitution),x
    sta z:<aaBaseStat
    ldy #.loword(Stats_Armor+1)
    lda [<(armorRecordPtrs+6)],y
    sta z:<aaArmorStat2
    lda [<(armorRecordPtrs+3)],y
    sta z:<aaArmorStat1
    lda [<armorRecordPtrs],y
    rep #$20
    .a16
    and #$00FF
    clc
    adc z:<aaBaseStat
    clc
    adc z:<aaArmorStat2
    clc
    adc z:<aaArmorStat1
    sta a:.loword(actors+Actor::defense),x
    sep #$20
    .a8
    lda a:.loword(actors+Actor::wisdom),x
    sta z:<aaBaseStat
    ldy #.loword(Stats_Armor+3)
    lda [<(armorRecordPtrs+6)],y
    sta z:<aaArmorStat2
    lda [<(armorRecordPtrs+3)],y
    sta z:<aaArmorStat1
    lda [<armorRecordPtrs],y
    rep #$20
    .a16
    and #$00FF
    clc
    adc z:<aaBaseStat
    clc
    adc z:<aaArmorStat2
    clc
    adc z:<aaArmorStat1
    sta a:.loword(actors+Actor::magicDefense),x
    ldy #.loword(Stats_Armor+7)
    lda [<(armorRecordPtrs+6)],y
    ora [<(armorRecordPtrs+3)],y
    ora [<armorRecordPtrs],y
    ora #STATUS_TRANSFORMED
    sta a:.loword(actors+Actor::statusProtect),x
    sep #$20
    .a8
    rts

; Adds the 2-bit bonus codes of weapon bytes 1-2 (Stats_BonusValues) to the attributes.
Stats_ApplyWeaponBonuses:
    .a8
    lda #$00
    xba
    txy
    phy
    .i16
    ldy #.loword(Stats_Weapons+2)
    lda [<weaponRecordPtr],y
    ply
    and #$03
    tax
    lda f:Stats_BonusValues,x
    clc
    adc a:.loword(actors+Actor::strength),y
    sta a:.loword(actors+Actor::strength),y
    phy
    ldy #.loword(Stats_Weapons+1)
    lda [<weaponRecordPtr],y
    ply
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    tax
    lda f:Stats_BonusValues,x
    clc
    adc a:.loword(actors+Actor::agility),y
    sta a:.loword(actors+Actor::agility),y
    phy
    ldy #.loword(Stats_Weapons+1)
    lda [<weaponRecordPtr],y
    ply
    lsr a
    lsr a
    lsr a
    lsr a
    and #$03
    tax
    lda f:Stats_BonusValues,x
    clc
    adc a:.loword(actors+Actor::constitution),y
    sta a:.loword(actors+Actor::constitution),y
    phy
    ldy #.loword(Stats_Weapons+1)
    lda [<weaponRecordPtr],y
    ply
    lsr a
    lsr a
    and #$03
    tax
    lda f:Stats_BonusValues,x
    clc
    adc a:.loword(actors+Actor::intelligence),y
    sta a:.loword(actors+Actor::intelligence),y
    phy
    ldy #.loword(Stats_Weapons+1)
    lda [<weaponRecordPtr],y
    ply
    and #$03
    tax
    lda f:Stats_BonusValues,x
    clc
    adc a:.loword(actors+Actor::wisdom),y
    sta a:.loword(actors+Actor::wisdom),y
    ldx z:<statsActor
    rts

Stats_BonusValues:
    .byte $00, $01, $05, $FB

; Stats_AddArmorBonusBits for each of the three armour records (byte 0).
Stats_ApplyArmorBonuses:
    .i16
    ldy #.loword(Stats_Armor)
    lda [<(armorRecordPtrs+6)],y
    jsr Stats_AddArmorBonusBits
    lda [<(armorRecordPtrs+3)],y
    jsr Stats_AddArmorBonusBits
    lda [<armorRecordPtrs],y
    jsr Stats_AddArmorBonusBits
    rts

; Armour byte 0 bits 4-1: +5 to strength, agility, constitution, intelligence; -2 instead when
; the armour byte shares a set bit with bg3ScrollY (BIT abs with DB = $7E from
; Stats_SelectActor reads that RAM cell; the mask test BIT #$40, armour bit 6, is the likely
; intent). In: A = armour byte 0, X = statsActor.
Stats_AddArmorBonusBits:
    sta z:<abBits
    .a8
    lda #$04
    sta z:<abAttributesLeft
    lda #$05
    sta z:<abDelta
    lda z:<abBits
    bit a:bg3ScrollY
    beq @nextAttribute
    lda #$FE
    sta z:<abDelta
@nextAttribute:
    lda z:<abBits
    bit #$10
    beq @nextBit
    lda z:<abDelta
    clc
    adc a:.loword(actors+Actor::strength),x
    sta a:.loword(actors+Actor::strength),x
@nextBit:
    asl z:<abBits
    inx
    dec z:<abAttributesLeft
    bne @nextAttribute
    ldx z:<statsActor
    rts

; Agility - 1/16 under STATUS_IMMOBILE, then the five attributes to 1-99.
Stats_ClampAttributes:
    lda a:.loword(actors+Actor::status),x
    .a8
    bit #STATUS_IMMOBILE
    beq @clampAttributes
    lda a:.loword(actors+Actor::agility),x
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:<caCount
    lda a:.loword(actors+Actor::agility),x
    sec
    sbc z:<caCount
    sta a:.loword(actors+Actor::agility),x
@clampAttributes:
    lda #$05
    sta z:<caCount
@nextAttribute:
    lda #$63
    cmp a:.loword(actors+Actor::strength),x
    bcs @checkMin
    sta a:.loword(actors+Actor::strength),x
@checkMin:
    lda #$01
    cmp a:.loword(actors+Actor::strength),x
    bcc @next
    sta a:.loword(actors+Actor::strength),x
@next:
    inx
    dec z:<caCount
    bne @nextAttribute
    ldx z:<statsActor
    rts
    ; REP #$10 falling into the next routine; nothing branches, jumps or points here.
@unreachedIndex16:
    rep #$10
    .i16

; Defence and magic defence to 999, evade and magic evade to 99.
Stats_ClampDerived:
    rep #$20
    .a16
    lda #$03E7
    cmp a:.loword(actors+Actor::magicDefense),x
    bcs @clampDefense
    sta a:.loword(actors+Actor::magicDefense),x
@clampDefense:
    lda #$03E7
    cmp a:.loword(actors+Actor::defense),x
    bcs @clampEvade
    sta a:.loword(actors+Actor::defense),x
@clampEvade:
    sep #$20
    .a8
    lda #$63
    cmp a:.loword(actors+Actor::evade),x
    bcs @clampMagicEvade
    sta a:.loword(actors+Actor::evade),x
@clampMagicEvade:
    lda #$63
    cmp a:.loword(actors+Actor::magicEvade),x
    bcs @done
    sta a:.loword(actors+Actor::magicEvade),x
@done:
    rts

; Resets the three characters: clears pendingDamage, pendingHeal, pendingMpLoss/MpGain,
; saberHits, hpChangeKind, sets reaction and weaponHitBy to $FF, and clears the word at
; manaMagicTimerA + X (the timers only for X = 0; $200 / $400 later in RAM for the others);
; copies controllerConfig back to controllerConfigCopy, recalculates the three and gives dead
; ones reaction $2F and combatFlags bit 3. RTL (jump-table slot; caller Save_LoadSlot).
Combat_ResetPartyState:
    phd
    phb
    php
    jsr Stats_SelectActor
    rep #$20
    .a16
    .i16
    ldx #$0000
    stx z:<rcActor
    lda #$0003
    sta z:<rcCharsLeft
@clearCharacter:
    lda #$0000
    sta a:.loword(actors+Actor::pendingDamage),x
    sta a:.loword(actors+Actor::pendingHeal),x
    sta a:.loword(actors+Actor::pendingMpLoss),x
    sta a:.loword(manaMagicTimerA),x
    sep #$20
    .a8
    sta a:.loword(actors+Actor::reaction),x
    sta a:.loword(actors+Actor::saberHits),x
    sta a:.loword(actors+Actor::hpChangeKind),x
    lda #REACTION_NONE
    sta a:.loword(actors+Actor::reaction),x
    sta a:.loword(actors+Actor::weaponHitBy),x
    rep #$20
    .a16
    inc z:<(rcActor+1)
    inc z:<(rcActor+1)
    ldx z:<rcActor
    dec z:<rcCharsLeft
    bne @clearCharacter
    sep #$20
    .a8
    lda a:controllerConfig
    sta a:.loword(controllerConfigCopy)
    lda a:controllerConfig+1
    sta a:.loword(controllerConfigCopy+1)
    lda a:controllerConfig+2
    sta a:.loword(controllerConfigCopy+2)
    ldx #$0000
    jsl Stats_Recalculate
    ldx #$0200
    jsl Stats_Recalculate
    ldx #$0400
    jsl Stats_Recalculate
    ldx #$0000
    stx z:<rcActor
    ldy #$0003
@markKnockedOut:
    lda a:.loword(actors+Actor::status+1),x
    bpl @nextCharacter
    lda #$2F
    sta a:.loword(actors+Actor::reaction),x
    lda a:.loword(actors+Actor::combatFlags),x
    ora #$08
    sta a:.loword(actors+Actor::combatFlags),x
@nextCharacter:
    inc z:<(rcActor+1)
    inc z:<(rcActor+1)
    ldx z:<rcActor
    dey
    bne @markKnockedOut
    plp
    plb
    pld
    rtl

; For each character, looks through weapon types 7..0 for an owned weapon (weaponGrades not $FF,
; grade bits nonzero; index = type * 9 + grade) whose record byte 0 equals the character's
; weaponType, and equips it (weapon, REFRESH_STATS; also attackRecord unless a $C760 status is
; set); then recalculates the three. RTL (jump-table slot; caller Event_OpSystem).
Stats_ReequipPartyWeapons:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    lda #$0300
    tcd
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    ldy #$0000
    sty z:<rwActor
    stz z:<(rwWeaponType+1)
    lda #$03
    sta z:<rwCharsLeft
@nextCharacter:
    lda #$07
    sta z:<rwWeaponType
    lda a:.loword(actors+Actor::weaponType),y
    sta z:<rwCurrentType
@nextWeaponType:
    ldx z:<rwWeaponType
    lda a:.loword(weaponGrades),x
    cmp #$FF
    beq @nextType
    and #$3F
    beq @nextType
    sta z:<rwGrade
    lda z:<rwWeaponType
    sta f:WRMPYA
    lda #$09
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYL
    clc
    adc z:<rwGrade
    sta z:<rwWeaponIndex
    sta f:WRMPYA
    lda #$0C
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
    lda f:Stats_Weapons,x
    cmp z:<rwCurrentType
    beq @found
@nextType:
    dec z:<rwWeaponType
    bpl @nextWeaponType
    bra @next
@found:
    ldx z:<rwWeaponType
    lda z:<rwWeaponIndex
    sta a:.loword(actors+Actor::weapon),y
    sta z:<rwFoundWeapon
    lda a:.loword(actors+Actor::refreshFlags),y
    ora #REFRESH_STATS
    sta a:.loword(actors+Actor::refreshFlags),y
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),y
    bit #STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_PYGMY|STATUS_BARREL|STATUS_ENGULFED|STATUS_DEAD
    sep #$20
    .a8
    bne @next
    lda z:<rwFoundWeapon
    sta a:.loword(actors+Actor::attackRecord),y
    sta a:.loword(actors+Actor::weapon),y
@next:
    inc z:<(rwActor+1)
    inc z:<(rwActor+1)
    ldy z:<rwActor
    dec z:<rwCharsLeft
    beq @recalculate
    jmp @nextCharacter
@recalculate:
    ldx #$0000
    jsl Stats_Recalculate
    ldx #$0200
    jsl Stats_Recalculate
    ldx #$0400
    jsl Stats_Recalculate
    plp
    plb
    pld
    rtl

; Creates character slot X / $200: clears the stat fields, type $80 + slot, level row, full HP
; and MP, kindFlags = $80, refreshFlags = 7, starting equipment from the bank-C0 entry of
; Character_StartingEquipmentTable (the three armours and the weapon; each armour that is not 0 and the weapon are also added to the
; inventory through Inventory_AddEquippedItemEntry, weapon as item + $80), then recalculates.
; In: X = record. RTL (jump-table slot; caller NameEntry_StoreName).
Stats_InitCharacter:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    lda #$0300
    tcd
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    stx z:<statsActor
    jsr Stats_ClearCombatFields
    ldx z:<statsActor
    sep #$20
    lda z:<(statsActor+1)
    lsr a
    sta z:<statsSlot
    clc
    adc #$80
    sta a:.loword(actors+Actor::typeId),x
    sta a:.loword(actors+Actor::baseType),x
    jsr Stats_LoadCharacterLevel
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hpMax),x
    sta a:.loword(actors+Actor::hp),x
    lda #$0000
    sep #$20
    .a8
    lda a:.loword(actors+Actor::mpMax),x
    sta a:.loword(actors+Actor::mp),x
    lda #REFRESH_TYPE | REFRESH_STATUS | REFRESH_STATS
    sta a:.loword(actors+Actor::refreshFlags),x
    lda z:<statsSlot
    asl a
    tax
    rep #$20
    .a16
    lda f:Character_StartingEquipmentTable,x
    sta z:<ciEquipEntry
    tax
    ldy z:<statsActor
    sep #$20
    .a8
    lda #ACTOR_KIND_CHARACTER
    sta a:.loword(actors+Actor::kindFlags),y
    lda f:StartingEquipment::armor + (^Character_StartingEquipment << 16),x
    sta a:.loword(actors+Actor::armor),y
    lda f:StartingEquipment::armor + 1 + (^Character_StartingEquipment << 16),x
    sta a:.loword(actors+Actor::armor+1),y
    lda f:StartingEquipment::armor + 2 + (^Character_StartingEquipment << 16),x
    sta a:.loword(actors+Actor::armor+2),y
    lda f:StartingEquipment::weapon + (^Character_StartingEquipment << 16),x
    sta a:.loword(actors+Actor::attackRecord),y
    sta a:.loword(actors+Actor::weapon),y
    inc z:<statsSlot
    lda f:StartingEquipment::armor + (^Character_StartingEquipment << 16),x
    beq @addArmor2
    ldx z:<statsSlot
    jsl Inventory_AddEquippedItemEntry
@addArmor2:
    ldx z:<ciEquipEntry
    lda f:StartingEquipment::armor + 1 + (^Character_StartingEquipment << 16),x
    beq @addArmor3
    ldx z:<statsSlot
    jsl Inventory_AddEquippedItemEntry
@addArmor3:
    ldx z:<ciEquipEntry
    lda f:StartingEquipment::armor + 2 + (^Character_StartingEquipment << 16),x
    beq @addWeapon
    ldx z:<statsSlot
    jsl Inventory_AddEquippedItemEntry
@addWeapon:
    ldx z:<ciEquipEntry
    lda f:StartingEquipment::weapon + (^Character_StartingEquipment << 16),x
    clc
    adc #$80
    ldx z:<statsSlot
    jsl Inventory_AddEquippedItemEntry
    ldx z:<statsActor
    jsl Stats_Recalculate
    plp
    plb
    pld
    rtl

Character_StartingEquipmentTable:
    .addr .loword(Character_StartingEquipment)
    .addr .loword(Character_StartingEquipment+4)
    .addr .loword(Character_StartingEquipment+8)

; Zeroes record bytes $170-$1FF; lastHitBy = $0F, weaponHitBy / reaction / castPoseFrames = $FF.
Stats_ClearCombatFields:
    phx
    rep #$20
    .a16
    lda #$0000
    .i16
    ldy #$0009
@clearWords:
    sta a:.loword(actors+Actor::spellId),x
    sta a:.loword(actors+Actor::hp),x
    sta a:.loword(actors+Actor::attackSpecies),x
    sta a:.loword(actors+Actor::defense+1),x
    sta a:.loword(actors+Actor::wallCharges),x
    sta a:.loword(actors+Actor::deathInfo),x
    sta a:.loword(actors+Actor::magicExp+4),x
    sta a:.loword(actors+Actor::statusApplied),x
    inx
    inx
    dey
    bne @clearWords
    sep #$20
    .a8
    plx
    lda #$0F
    sta a:.loword(actors+Actor::lastHitBy),x
    lda #$FF
    sta a:.loword(actors+Actor::weaponHitBy),x
    sta a:.loword(actors+Actor::reaction),x
    sta a:.loword(actors+Actor::castPoseFrames),x
    rts
