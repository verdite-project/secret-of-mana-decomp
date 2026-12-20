; combat/character.s
; C0:4C28-C0:4E6B
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Party_ResetCombatState, Party_ReequipWeapons, Character_Init, Stats_ClearCombatFields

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
