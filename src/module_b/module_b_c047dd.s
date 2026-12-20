; module_b/module_b_c047dd.s
; C0:47DD-C0:57C9
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Stats_ClassifyActor, Stats_SetEquipPointers, Stats_GetWeaponLevel, Stats_ApplyWeapon
.export Stats_ComputeCritical, Stats_ApplyArmorElements, Stats_ApplyMonsterElements
.export Stats_ApplyArmor, Stats_ApplyWeaponBonuses, Stats_ApplyArmorBonuses, Stats_ClampAttributes
.export Stats_ClampDerived, Party_ResetCombatState, Party_ReequipWeapons, Character_Init
.export Combat_QueueDamageReaction, Combat_QueueMpLossReaction, Combat_QueueHealReaction
.export Combat_ResolvePendingHits, Math_MulPercentFar, Math_Mul8x16Far, Item_ApplyEffect
.export Stats_InitActor, Party_InitNewGame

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
    and #$0E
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
    cmp #$57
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
    cmp #$83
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
    bit #$40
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
; weaponType is 1, sets attackElement = $80 and manaSwordPower = (sum of the 8 weaponExp) / 100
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
    lda #$80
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
    sta z:<apTemp
    phy
    .i16
    ldy #.loword(Stats_Weapons+7)
    lda [<weaponRecordPtr],y
    ply
    clc
    adc z:<apTemp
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
    sta z:<apTemp
    lda a:.loword(actors+Actor::weaponType),x
    and #$80
    ora z:<apTemp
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
    ora #$0800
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
; the armour byte shares a set bit with the byte at $0040 (bg3ScrollY; the code is BIT abs, where
; BIT #$40 = armour bit 6 was probably meant). In: A = armour byte 0, X = statsActor.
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
    bit #$08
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
Party_ResetCombatState:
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
    lda #$FF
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
Party_ReequipWeapons:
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
    bit #$C760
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
; Character_StartingEquipmentTable (the three armours and the weapon, each also added to the
; inventory through Inventory_AddEquippedItemEntry, weapon as item + $80), then recalculates.
; In: X = record. RTL (jump-table slot; caller NameEntry_StoreName).
Character_Init:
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
    lda #$80
    sta a:.loword(actors+Actor::kindFlags),y
    lda f:$C00000,x
    sta a:.loword(actors+Actor::armor),y
    lda f:$C00001,x
    sta a:.loword(actors+Actor::armor+1),y
    lda f:$C00002,x
    sta a:.loword(actors+Actor::armor+2),y
    lda f:$C00003,x
    sta a:.loword(actors+Actor::attackRecord),y
    sta a:.loword(actors+Actor::weapon),y
    inc z:<statsSlot
    lda f:$C00000,x
    beq @addArmor2
    ldx z:<statsSlot
    jsl Inventory_AddEquippedItemEntry
@addArmor2:
    ldx z:<ciEquipEntry
    lda f:$C00001,x
    beq @addArmor3
    ldx z:<statsSlot
    jsl Inventory_AddEquippedItemEntry
@addArmor3:
    ldx z:<ciEquipEntry
    lda f:$C00002,x
    beq @addWeapon
    ldx z:<statsSlot
    jsl Inventory_AddEquippedItemEntry
@addWeapon:
    ldx z:<ciEquipEntry
    lda f:$C00003,x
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

; Zeroes record bytes $170-$1FF; lastHitBy = $0F, weaponHitBy / reaction / $1FC = $FF.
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
    sta a:.loword(actors+508),x
    rts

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
    bit #$C57D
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
    bit #$81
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
    bit #$C578
    sep #$20
    .a8
    bne @done
    lda #$01
    sta z:<drFlinchBits
    lda #$0D
    sta z:<drReaction
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$81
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
    and #$FC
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
    bit #$C578
    sep #$20
    .a8
    bne @done
    lda #$08
    sta z:<mlReaction
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$81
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
    bit #$C578
    sep #$20
    .a8
    bne @done
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$81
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
    bit #$04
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
    bit #$04
    beq @checkEvadeDown
    lda z:<hitEvade
    clc
    adc z:<gdEvadeDelta
    sta z:<hitEvade
    bra @clampEvade
@checkEvadeDown:
    bit #$08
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
    bit #$0001
    beq @checkDefenseDown
    lda z:<hitDefense
    clc
    adc z:<gdDefenseDelta
    sta z:<hitDefense
    bra @checkPygmy
@checkDefenseDown:
    bit #$0002
    beq @checkPygmy
    lda z:<hitDefense
    sec
    sbc z:<gdDefenseDelta
    sta z:<hitDefense
@checkPygmy:
    lda a:.loword(actors+Actor::status+1),x
    bit #$0002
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

; Hit roll. hitChance = attacker's hitRate (- 1/16 under STATUS_TANGLED, +/- 1/4 by BUFF_HIT_*,
; 99 at most, halved while attackRecoveryTimer runs). Y = attacker, hitEvade from
; Combat_GetDefense. Out: carry set (hit) when hitChance >= evade / 2 + random(evade / 2).
Combat_RollHit:
    lda a:.loword(actors+Actor::hitRate),y
    sta z:<hitChance
    lda a:.loword(actors+Actor::status),y
    .a8
    bit #$04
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
    bit #$10
    beq @checkHitDown
    lda z:<hitChance
    clc
    adc z:<rhBuffDelta
    sta z:<hitChance
    bra @clampHit
@checkHitDown:
    bit #$20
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

; damageMultiplier from attackSpecies/attackElement against the target's resistMask (1)
; and weakMask (4), else 2. Counts down the attacker's saberHits; at 0 removes the saber.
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
    ora #$04
    sta a:.loword(actors+Actor::refreshFlags),y
@done:
    rts

; Wakes the target (STATUS_UNCONSCIOUS); if the attack's status is not in statusProtect,
; random(100) < statusChance and damage is pending, sets inflictStatus.
Combat_RollStatus:
    lda a:.loword(actors+Actor::status),x
    .a8
    bit #$10
    beq @checkProtect
    and #$EF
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
; with the target's absorbFlags bit 5 the other way round (attacker damaged, target healed).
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
    bit #$0040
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
    bit #$0080
    beq @checkAttackUp
    lda z:<damageAmount
    sec
    sbc z:<adBuffDelta
    sta z:<damageAmount
    bra @saberBonus
@checkAttackUp:
    bit #$0040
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
    bit #$0002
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

; Defence roll: random(100) < evade adds random(defence / 16), else defence * 5/4 *
; evade %. Result in defenseRoll (999 at most).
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
    bit #$10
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

; JSL form of Math_MulPercent.
Math_MulPercentFar:
    jsr Math_MulPercent
    rtl

; mpResult (16-bit) = mpPercent (8-bit) * mpValue (16-bit) / 100, through the hardware
; multiplier and two divisions. Uses mpProduct / mpQuotient; D = $0300.
Math_MulPercent:
    stz z:<(mpProduct+2)
    lda z:<mpPercent
    sta f:WRMPYA
    lda z:<mpValue
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    sta z:<mpProduct
    sep #$20
    .a8
    lda z:<(mpValue+1)
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    clc
    adc z:<(mpProduct+1)
    sta z:<(mpProduct+1)
    sta f:WRDIVL
    sep #$20
    .a8
    lda #$64
    sta f:WRDIVB
    stz z:<mpQuotient
    nop
    nop
    nop
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDDIVL
    sta z:<(mpQuotient+1)
    sep #$20
    .a8
    lda f:RDMPYL
    xba
    lda z:<mpProduct
    rep #$20
    .a16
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
    rep #$20
    .a16
    lda f:RDDIVL
    clc
    adc z:<mpQuotient
    sta z:<mpResult
    sep #$20
    .a8
    rts

; JSL form of Math_Mul8x16.
Math_Mul8x16Far:
    jsr Math_Mul8x16
    rtl

; m8Product (24-bit) = m8Factor (8-bit) * m8Value (16-bit). D = $0300.
Math_Mul8x16:
    lda z:<m8Factor
    sta f:WRMPYA
    lda z:<m8Value
    sta f:WRMPYB
    rep #$20
    .a16
    stz z:<(m8Product+1)
    nop
    nop
    lda f:RDMPYL
    sta z:<m8Product
    sep #$20
    .a8
    lda z:<(m8Value+1)
    sta f:WRMPYB
    rep #$20
    .a16
    nop
    nop
    nop
    lda f:RDMPYL
    clc
    adc z:<(m8Product+1)
    sta z:<(m8Product+1)
    sep #$20
    .a8
    rts

; Uses item A (low nibble; Item_EffectHandlers has 13 entries) on actor X: hitCooldown $10,
; combatEvents bit 6, clears pendingDamage and pendingHits, then jumps through
; Item_EffectHandlers with A = item * 16 (offset of its Stats_Items record) and Y = actor; every
; handler ends with RTL. Jump-table slot; caller RingMenu_UseItem.
Item_ApplyEffect:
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
    and #$000F
    sta z:<ieEffect
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    lda #$10
    sta a:.loword(actors+Actor::hitCooldown),x
    lda z:<combatEvents
    ora #$40
    sta z:<combatEvents
    lda z:<ieEffect
    asl a
    txy
    stz a:.loword(actors+Actor::pendingDamage),x
    stz a:.loword(actors+Actor::pendingDamage+1),x
    stz a:.loword(actors+Actor::pendingHits),x
    tax
    asl a
    asl a
    asl a
    jmp (.loword(Item_EffectHandlers),x)

Item_EffectHandlers:
    .addr .loword(Item_RestoreHp)
    .addr .loword(Item_RestoreHp)
    .addr .loword(Item_RestoreAllHp)
    .addr .loword(Item_RestoreMp)
    .addr .loword(Item_CureStatus)
    .addr .loword(Item_Revive)
    .addr .loword(Item_EffectDone)
    .addr .loword(Item_EffectDone)
    .addr .loword(Item_ToggleMoogle)
    .addr .loword(Item_TogglePygmy)
    .addr .loword(Item_SetBarrel)
    .addr .loword(Item_EffectDone)
    .addr .loword(Item_EffectDone)

; pendingHeal += item byte 2 (living targets only). In: A = item * 16, Y = actor. Falls through
; into Item_EffectDone.
Item_RestoreHp:
    tax
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hp),y
    beq Item_EffectDone
    lda f:Stats_Items+2,x
    and #$00FF
    clc
    adc a:.loword(actors+Actor::pendingHeal),y
    sta a:.loword(actors+Actor::pendingHeal),y

; Shared exit of the item handlers (also the handler of items with no effect here).
Item_EffectDone:
    plp
    plb
    pld
    rtl

; pendingHeal = hpMax.
Item_RestoreAllHp:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hpMax),y
    sta a:.loword(actors+Actor::pendingHeal),y
    bra Item_EffectDone

; pendingMpGain += item byte 2 (alive targets only).
Item_RestoreMp:
    rep #$20
    .a16
    tax
    lda a:.loword(actors+Actor::hp),y
    beq Item_EffectDone
    sep #$20
    .a8
    lda f:Stats_Items+2,x
    and #$FF
    clc
    adc a:.loword(actors+Actor::pendingMpGain),y
    sta a:.loword(actors+Actor::pendingMpGain),y
    bra Item_EffectDone

; Ends every status timer (set to 1) and clears the status except STATUS_DEAD.
Item_CureStatus:
    .a8
    lda #$01
    sta a:.loword(actors+Actor::immobileTimer),y
    sta a:.loword(actors+Actor::confusionTimer),y
    sta a:.loword(actors+Actor::flinchTimer),y
    sta a:.loword(actors+Actor::formTimer),y
    sta a:.loword(actors+Actor::poisonTimer),y
    lda #$00
    sta a:.loword(actors+Actor::status),y
    lda a:.loword(actors+Actor::status+1),y
    and #$80
    sta a:.loword(actors+Actor::status+1),y

; Exit of Item_CureStatus, also reached from the toggles when their bit was cleared.
Item_CureStatusDone:
    bra Item_EffectDone

; Clears STATUS_DEAD, HP = pendingHeal = hpMax, clears pendingDamage and pendingMpLoss/MpGain.
Item_Revive:
    lda a:.loword(actors+Actor::status+1),y
    .a8
    and #$7F
    sta a:.loword(actors+Actor::status+1),y
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hpMax),y
    sta a:.loword(actors+Actor::pendingHeal),y
    sta a:.loword(actors+Actor::hp),y
    lda #$0000
    sta a:.loword(actors+Actor::pendingDamage),y
    sta a:.loword(actors+Actor::pendingMpLoss),y
    jmp Item_EffectDone

; Toggles STATUS_MOOGLE; formTimer $FF when set.
Item_ToggleMoogle:
    .a8
    lda #.hibyte(STATUS_MOOGLE)
    eor a:.loword(actors+Actor::status+1),y
    sta a:.loword(actors+Actor::status+1),y
    lda a:.loword(actors+Actor::status+1),y
    bit #.hibyte(STATUS_MOOGLE)
    beq Item_CureStatusDone
    lda #$FF
    sta a:.loword(actors+Actor::formTimer),y
    plp
    plb
    pld
    rtl

; Toggles STATUS_PYGMY; formTimer $FF when set.
Item_TogglePygmy:
    .a8
    lda #.hibyte(STATUS_PYGMY)
    eor a:.loword(actors+Actor::status+1),y
    sta a:.loword(actors+Actor::status+1),y
    lda a:.loword(actors+Actor::status+1),y
    bit #.hibyte(STATUS_PYGMY)
    beq Item_CureStatusDone
    lda #$FF
    sta a:.loword(actors+Actor::formTimer),y
    jmp Item_EffectDone

; Sets STATUS_BARREL.
Item_SetBarrel:
    .a8
    lda #.hibyte(STATUS_BARREL)
    ora a:.loword(actors+Actor::status+1),y
    sta a:.loword(actors+Actor::status+1),y
    jmp Item_EffectDone

; Creates the combat state of actor X as object type A. Monsters (A < $80): clears the
; stat fields, copies the monster record and chestChance, recalculates; Shadow X get
; frameBank $D2. A >= $80: type only, status cleared, refresh. Far, Stats_InitActorEntry.
Stats_InitActor:
    phd
    phb
    php
    sep #$20
    .a8
    pha
    rep #$20
    .a16
    lda #$0300
    tcd
    txa
    and #$1FFF
    tay
    sty z:<sourceActor
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    ldx z:<sourceActor
    pla
    sta z:<iaType
    bpl @initMonster
    jmp @initNonMonster
@initMonster:
    sta f:WRMPYA
    lda #$1D
    sta f:WRMPYB
    jsr Stats_ClearCombatFields
    rep #$20
    .a16
    ldy z:<sourceActor
    lda f:RDMPYL
    tax
    lda f:Stats_Monsters+1,x
    sta a:.loword(actors+Actor::hp),y
    sta a:.loword(actors+Actor::hpMax),y
    lda f:Stats_Monsters+14,x
    sta a:.loword(actors+Actor::absorbFlags),y
    lda f:Stats_Monsters+9,x
    sta a:.loword(actors+Actor::defense),y
    lda f:Stats_Monsters+12,x
    sta a:.loword(actors+Actor::magicDefense),y
    lda f:Stats_Monsters+20,x
    sta a:.loword(actors+Actor::statusProtect),y
    lda f:Stats_Monsters+23,x
    sta a:.loword(actors+Actor::weapon),y
    lda f:Stats_Monsters+4,x
    sta a:.loword(actors+Actor::strength),y
    lda f:Stats_Monsters+6,x
    sta a:.loword(actors+Actor::intelligence),y
    lda f:Stats_Monsters+16,x
    sta a:.loword(actors+Actor::exp),y
    lda f:Stats_Monsters+27,x
    sta a:.loword(actors+Actor::reward),y
    sep #$20
    .a8
    lda z:<iaType
    sta a:.loword(actors+Actor::typeId),y
    sta a:.loword(actors+Actor::baseType),y
    lda f:Stats_Monsters,x
    sta a:.loword(actors+Actor::level),y
    lda f:Stats_Monsters+3,x
    sta a:.loword(actors+Actor::mp),y
    sta a:.loword(actors+Actor::mpMax),y
    lda f:Stats_Monsters+8,x
    sta a:.loword(actors+Actor::evade),y
    lda f:Stats_Monsters+11,x
    sta a:.loword(actors+Actor::magicEvade),y
    lda f:Stats_Monsters+25,x
    sta a:.loword(actors+Actor::deathInfo),y
    sta z:<iaDeathInfo
    and #$01
    sta a:.loword(actors+Actor::combatFlags),y
    lda z:<iaDeathInfo
    and #$80
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora a:.loword(actors+Actor::combatFlags),y
    sta a:.loword(actors+Actor::combatFlags),y
    lda z:<iaDeathInfo
    and #$40
    lsr a
    lsr a
    lsr a
    lsr a
    ora a:.loword(actors+Actor::combatFlags),y
    sta a:.loword(actors+Actor::combatFlags),y
    lda f:Stats_Monsters+26,x
    and #$0F
    sta a:.loword(actors+Actor::magicLevels),y
    lda f:Stats_Monsters+26,x
    lsr a
    lsr a
    lsr a
    lsr a
    sta a:.loword(actors+Actor::weaponLevels),y
    lda a:.loword(actors+Actor::weapon),y
    sta a:.loword(actors+Actor::attackRecord),y
    ldx z:<sourceActor
    jsl Stats_RecalculateMonster
    lda a:.loword(actors+Actor::baseType),x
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
    ldy z:<sourceActor
    lda f:Stats_MonsterDrops,x
    sta a:.loword(actors+Actor::chestChance),y
    ldx z:<sourceActor
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$01
    bne @setFrameBank
@return:
    plp
    plb
    pld
    rtl
@setFrameBank:
    lda #$D2
    sta a:.loword(actors+Actor::frameBank),x
    bra @return
@initNonMonster:
    sta a:.loword(actors+Actor::typeId),y
    sta a:.loword(actors+Actor::baseType),y
    rep #$20
    .a16
    stz a:.loword(actors+Actor::status),x
    stz a:.loword(actors+Actor::statusApplied),x
    stz a:.loword(actors+Actor::statusSeen),x
    sep #$20
    .a8
    stz a:.loword(actors+Actor::attackRecord),x
    stz a:.loword(actors+Actor::weaponAlt),x
    stz a:.loword(actors+Actor::weapon),x
    stz a:.loword(actors+Actor::kindFlags),x
    lda #REFRESH_TYPE | REFRESH_STATUS | REFRESH_STATS
    sta a:.loword(actors+Actor::refreshFlags),x
    jsl Stats_Recalculate
    plp
    plb
    pld
    rtl

; New game: fills characterNames and the inventory lists after it ($5C bytes) with $FF ($FE ends
; the three lists) and loads gold, eventFlags+252 (word), aiBehaviour (3 bytes) and
; aiGridCell (3 bytes) from Party_NewGameDefaults. RTL (jump-table slot).
Party_InitNewGame:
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
    ldx #.loword(characterNames)
    lda #$FF
    ldy #$0024
@fillNames:
    sta a:$0000,x
    inx
    dey
    bne @fillNames
    lda #$FF
    ldy #$0038
@fillInventory:
    sta a:$0000,x
    inx
    dey
    bne @fillInventory
    lda #$FE
    sta a:.loword(inventoryHead+11)
    sta a:.loword(inventoryBody+11)
    sta a:.loword(inventoryAccessory+11)
    rep #$20
    .a16
    lda f:Party_NewGameDefaults
    sta a:.loword(gold)
    lda f:Party_NewGameDefaults+2
    sta a:.loword(eventFlags+252)
    lda f:Party_NewGameDefaults+4
    sta a:.loword(aiBehaviour)
    sep #$20
    .a8
    lda f:Party_NewGameDefaults+6
    sta a:.loword(aiBehaviour+2)
    lda f:Party_NewGameDefaults+7
    sta a:.loword(aiGridCell)
    lda f:Party_NewGameDefaults+8
    sta a:.loword(aiGridCell+1)
    lda f:Party_NewGameDefaults+9
    sta a:.loword(aiGridCell+2)
    plp
    plb
    pld
    rtl

Party_NewGameDefaults:
    .byte $00, $00, $00, $00, $03, $03, $03, $0F, $0F, $0F

Character_StartingEquipment:
    .byte $00, $16, $00, $09
    .byte $00, $17, $00, $00
    .byte $00, $18, $00, $36
