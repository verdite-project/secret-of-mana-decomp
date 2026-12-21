; combat/items.s
; C0:5437-C0:57C9
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Math_MulPercentFar, Math_MulPercent, Math_Mul8x16Far, Math_Mul8x16, Item_ApplyEffect
.export Stats_InitActor, Party_InitNewGame, Character_StartingEquipment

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
    ora #COMBAT_EVENT_REFRESH_PARTY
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
    and #.hibyte(STATUS_DEAD)
    sta a:.loword(actors+Actor::status+1),y

; Exit of Item_CureStatus, also reached from the toggles when their bit was cleared.
Item_CureStatusDone:
    bra Item_EffectDone

; Clears STATUS_DEAD, HP = pendingHeal = hpMax, clears pendingDamage and pendingMpLoss/MpGain.
Item_Revive:
    lda a:.loword(actors+Actor::status+1),y
    .a8
    and #.hibyte($FFFF ^ STATUS_DEAD)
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
; The masked actor is kept in sourceActor, whose old value is lost.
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
    bit #ACTOR_KIND_SHADOW_X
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

; New game: fills characterNames and the $38 bytes after it (the inventory lists through weaponGrades; $5C bytes) with $FF ($FE ends
; the three lists) and loads gold (low word only), eventFlags+252 (word), aiBehaviour (3 bytes) and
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
