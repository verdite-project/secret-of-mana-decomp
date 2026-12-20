; module_b/module_b_c8e0b0.s
; C8:E0B0-C8:EFF0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C8_2"

.export Treasure_Open, Treasure_TriggerTrap, Combat_ApplyStatus, Combat_SelectAttackRecordFar
.export Spell_ApplyToTarget

; Opens a treasure chest. In: A (16-bit) = record of the opener, X = the chest. RTL (jump-table
; slot; caller Event_OpSystem). The opener flinches (status bit 0, flinchTimer 2), gets kindFlags
; bits 1-2 (marks it for Treasure_TriggerTrap) and weaponHitBy = the chest's slot. For a closed
; chest (hpMax 0) with Stats_MonsterDrops byte 1 (of the type in deathInfo) bits 4-7 * 8 >= the
; opener's agility, an even random byte leaves the trap armed (BattleMsg_QueueTrapName);
; otherwise the trap is disarmed (reward byte 0 = 0, HP high byte = $FF) and Treasure_GiveDrop
; runs.
Treasure_Open:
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
    sta z:<sourceActor
    stx z:<subjectActor
    tay
    sep #$20
    .a8
    lda a:.loword(actors+Actor::status),y
    ora #$01
    sta a:.loword(actors+Actor::status),y
    lda #$02
    sta a:.loword(actors+Actor::flinchTimer),y
    lda a:.loword(actors+Actor::kindFlags),y
    ora #$06
    sta a:.loword(actors+Actor::kindFlags),y
    lda z:<(subjectActor+1)
    lsr a
    sta a:.loword(actors+Actor::weaponHitBy),y
    lda a:.loword(actors+Actor::hpMax),x
    pha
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
    pla
    bne @openSafely
    lda f:Stats_MonsterDrops+1,x
    and #$F0
    lsr a
    cmp a:.loword(actors+Actor::agility),y
    bcs @rollTrap
@openSafely:
    phx
    ldx z:<subjectActor
    stz a:.loword(actors+Actor::reward),x
    lda #$FF
    sta a:.loword(actors+Actor::hp+1),x
    plx
    jsr Treasure_GiveDrop
    bra Treasure_Return
@rollTrap:
    jsl Random_NextLong
    bit #$01
    bne @openSafely
    ldx z:<subjectActor
    jsl BattleMsg_QueueTrapName

; Shared exit (PLP / PLB / PLD / RTL) of Treasure_Open, also reached from Treasure_TriggerTrap.
Treasure_Return:
    plp
    plb
    pld
    rtl

; Gives the drop of the chest: random(64) < drop byte 2 bits 3-5 picks drop_b (byte 4), else
; drop_a (byte 3); bits 6-7 say which kind they are (0 or 2: gold, 1: items, 3: a = item,
; b = gold). Items < $80 go to the inventory (Inventory_AddItemEntry; "<item>!", or "won't fit"
; when it sets eventFlags+15), $80+ are weapon orbs (reward byte 1 = orb; reward byte 0 = 8 for
; Treasure_GiveWeaponOrb, or item $40 instead once eventFlags+184[orb] + 1 >= eventFlags+192[orb]),
; gold goes to Gold_AddOrSubtract ("GP inside"). In: X = monster type * 5, subjectActor = chest.
Treasure_GiveDrop:
    lda f:Stats_MonsterDrops+2,x
    sta z:<gdDropByte
    .a8
    and #$38
    lsr a
    lsr a
    lsr a
    sta z:<gdChance
    jsl Random_NextLong
    and #$3F
    cmp z:<gdChance
    php
    lda z:<gdDropByte
    and #$C0
    bne @checkGoldFlags
    jmp @goldFirst
@checkGoldFlags:
    cmp #$40
    beq @itemOrItem
    cmp #$80
    beq @goldOrGold
    plp
    bcc @dropBGold
    lda f:Stats_MonsterDrops+3,x
    bra @giveItem
@dropBGold:
    lda f:Stats_MonsterDrops+4,x
    bra @giveGold
@itemOrItem:
    plp
    bcc @dropBItem
    lda f:Stats_MonsterDrops+3,x
    bra @giveItem
@dropBItem:
    lda f:Stats_MonsterDrops+4,x
    bra @giveItem
@goldOrGold:
    plp
    bcc @dropBGoldOnly
    lda f:Stats_MonsterDrops+3,x
    bra @giveGold
@dropBGoldOnly:
    lda f:Stats_MonsterDrops+4,x
@giveItem:
    sta z:<gdItem
    cmp #$00
    bmi @giveWeaponOrb
    jsl Inventory_AddItemEntry
    lda a:.loword(eventFlags+15)
    bne @itemWontFit
    lda z:<gdItem
    clc
    adc #$48
    sta z:<gdArg
    jsl BattleMsg_QueueItemObtained
    rts
@giveWeaponOrb:
    ldx z:<subjectActor
    sec
    sbc #$80
    sta a:.loword(actors+Actor::reward+1),x
    rep #$20
    .a16
    and #$00FF
    sep #$20
    .a8
    tay
    lda a:.loword(eventFlags+192),y
    sta z:<gdArg
    lda a:.loword(eventFlags+184),y
    inc a
    cmp z:<gdArg
    bcc @orbsIncomplete
    lda #$40
    bra @giveItem
@orbsIncomplete:
    lda #$08
    sta a:.loword(actors+Actor::reward),x
    rts
@itemWontFit:
    lda z:<gdItem
    clc
    adc #$48
    sta z:<gdArg
    jsl BattleMsg_QueueItemWontFit
    rts
@goldFirst:
    plp
    bcc @dropBGoldFirst
    lda f:Stats_MonsterDrops+3,x
    bra @giveGold
@dropBGoldFirst:
    lda f:Stats_MonsterDrops+4,x
@giveGold:
    rep #$20
    .a16
    and #$00FF
    phx
    pha
    jsl Gold_AddOrSubtract
    pla
    plx
    sep #$20
    .a8
    jsl BattleMsg_QueueGoldInside
    rts

; Springs the trap of a chest. In: X = the opener (AI target A), Y = the chest (the actor running
; the AI); they are swapped before Combat_SetActorPair, so the chest is the source and Y = chest
; after it. The victim is the first character with kindFlags bit 2 (set by Treasure_Open), else
; the opener: lastHitBy = chest slot, flinch, pending damage and hits are cleared, kindFlags
; bit 2 cleared, effectPower = (level * 2) & $FF; then Treasure_TrapHandlers[chest's reward
; byte 0] runs and Combat_ApplyStatus. RTL (jump-table slot).
Treasure_TriggerTrap:
    phd
    phb
    php
    phx
    phy
    plx
    ply
    jsl Combat_SetActorPairFar
    .a8
    lda #$03
    sta z:<ttCount
    .i16
    ldx #$0000
    stx z:<ttActor
@findVictim:
    ldx z:<ttActor
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$04
    beq @nextCharacter
    lda z:<(ttActor+1)
    lsr a
    sta z:<subjectSlot
    stx z:<subjectActor
    bra @springTrap
@nextCharacter:
    inc z:<(ttActor+1)
    inc z:<(ttActor+1)
    dec z:<ttCount
    bne @findVictim
@springTrap:
    ldx z:<subjectActor
    lda z:<sourceSlot
    sta a:.loword(actors+Actor::lastHitBy),x
    lda a:.loword(actors+Actor::status),x
    and #$FC
    sta a:.loword(actors+Actor::status),x
    stz a:.loword(actors+Actor::pendingDamage),x
    stz a:.loword(actors+Actor::pendingDamage+1),x
    stz a:.loword(actors+Actor::pendingHits),x
    lda a:.loword(actors+Actor::kindFlags),x
    and #$FB
    sta a:.loword(actors+Actor::kindFlags),x
    rep #$20
    .a16
    lda a:.loword(actors+Actor::level),x
    asl a
    and #$00FF
    sta z:<effectPower
    sep #$20
    .a8
    lda a:.loword(actors+Actor::reward),y
    asl a
    tax
    jsr (.loword(Treasure_TrapHandlers),x)
    ldx z:<subjectActor
    jsl Combat_ApplyStatus
    jmp Treasure_Return

Treasure_TrapHandlers:
    .addr .loword(Treasure_TrapNone)
    .addr .loword(Treasure_TrapRiotGas)
    .addr .loword(Treasure_TrapDamage)
    .addr .loword(Treasure_TrapPoisonNeedles)
    .addr .loword(Treasure_TrapDamage)
    .addr .loword(Treasure_TrapStone)
    .addr .loword(Treasure_TrapDoom)
    .addr .loword(Treasure_TrapNone)
    .addr .loword(Treasure_GiveWeaponOrb)

; Trap kinds 0 and 7: no effect here.
Treasure_TrapNone:
    rts

; Riot gas: one of STATUS_PYGMY, STATUS_MOOGLE, STATUS_UNCONSCIOUS at random.
Treasure_TrapRiotGas:
    jsl Random_NextLong
    sta f:WRMPYA
    .a8
    lda #$03
    sta f:WRMPYB
    lda #$00
    xba
    nop
    nop
    lda f:RDMPYH
    asl a
    tax
    rep #$20
    .a16
    lda f:Treasure_RiotGasStatuses,x
    ldx z:<subjectActor
    ora a:.loword(actors+Actor::status),x
    sta a:.loword(actors+Actor::status),x
    sep #$20
    .a8
    rts

Treasure_RiotGasStatuses:
    .word $0200, $1000, $0010

; Punch glove / bomb: pendingDamage = level + random(8) + 1.
Treasure_TrapDamage:
    ldx z:<subjectActor
    jsl Random_NextLong
    rep #$20
    .a16
    and #$0007
    clc
    adc a:.loword(actors+Actor::level),x
    and #$00FF
    inc a
    sta a:.loword(actors+Actor::pendingDamage),x
    sep #$20
    .a8
    rts

; Poison needles: STATUS_POISONED.
Treasure_TrapPoisonNeedles:
    ldx z:<subjectActor
    lda a:.loword(actors+Actor::status+1),x
    .a8
    ora #.hibyte(STATUS_POISONED)
    sta a:.loword(actors+Actor::status+1),x
    rts

; Stone trap: STATUS_PETRIFIED.
Treasure_TrapStone:
    ldx z:<subjectActor
    .a8
    lda #STATUS_PETRIFIED
    ora a:.loword(actors+Actor::status),x
    sta a:.loword(actors+Actor::status),x
    rts

; Doom trap: one time in eight pendingDamage = HP; otherwise HP = 1 and "Still alive".
Treasure_TrapDoom:
    ldx z:<subjectActor
    jsl Random_NextLong
    .a8
    bit #$07
    bne @survive
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hp),x
    sta a:.loword(actors+Actor::pendingDamage),x
    stz a:.loword(actors+Actor::pendingHeal),x
    sep #$20
    .a8
    rts
@survive:
    lda #$01
    sta a:.loword(actors+Actor::hp),x
    stz a:.loword(actors+Actor::hp+1),x
    lda z:<combatEvents
    ora #$40
    sta z:<combatEvents
    jsl BattleMsg_QueueStillAlive
    rts

; Weapon orb (kind 8): triggers event $0500 | orb number (chest's reward byte 1) through
; Stub_Event_TriggerFarResetDP. In: Y = chest.
Treasure_GiveWeaponOrb:
    .a8
    lda #$05
    xba
    lda a:.loword(actors+Actor::reward+1),y
    jsl Stub_Event_TriggerFarResetDP
    rts

; Applies inflictStatus (minus statusProtect, which is also stripped from the current status) to
; actor X and settles the result: revival (Combat_OnRevive), death (only STATUS_DEAD kept),
; conflicting statuses, timers (statusDuration = effectPower / 4 - magicDefense / 2, at least
; 20), a cleared confusion (Party_ApplyConfusionControlsFar), stats, statusTickCounter = 5, form
; and attack record; queues the status messages while any character is present and alive.
; Returns at once when nothing changed. In: X = actor, D = $0300. Out: newStatus = bits that
; took effect. RTL.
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
    eor #$FFFC
    and a:.loword(actors+Actor::status),x
    ora z:<newStatus
    sta z:<newStatus
    lda a:.loword(actors+Actor::status),x
    and #$FFFC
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
    and #$8000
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
    and #$FFFC
    sta a:.loword(actors+Actor::statusApplied),x
    jsr Combat_ResolveImmobileStatus
    jsr Combat_ResolveFormStatus
    jsr Combat_ResolvePoisonStatus
    lda z:<newStatus
    and a:.loword(actors+Actor::status),x
    sta z:<newStatus
    bit #$4560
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
    bit #$60
    beq @checkForm
    lda z:<statusDuration
    sta a:.loword(actors+Actor::poisonTimer),x
    lda z:<(newStatus+1)
@checkForm:
    bit #$1C
    beq @checkConfusion
    lda z:<statusDuration
    sta a:.loword(actors+Actor::formTimer),x
@checkConfusion:
    rep #$20
    .a16
    lda z:<newStatus
    bit #$0180
    sep #$20
    .a8
    beq @checkImmobile
    lda z:<statusDuration
    sta a:.loword(actors+Actor::confusionTimer),x
@checkImmobile:
    lda z:<newStatus
    bit #$7C
    beq @checkReaction
    lda z:<statusDuration
    sta a:.loword(actors+Actor::immobileTimer),x
@checkReaction:
    lda z:<saNoReaction
    bne @checkConfusionCleared
    lda #$FF
    sta a:.loword(actors+Actor::reaction),x
@checkConfusionCleared:
    lda z:<saCleared
    bpl @recalculate
    jsl Party_ApplyConfusionControlsFar
@recalculate:
    jsl Stats_Recalculate
    sep #$20
    lda #$05
    sta a:.loword(actors+Actor::statusTickCounter),x
    jsr Combat_UpdateStatusForm
    jsr Combat_SelectAttackRecord
    lda z:<combatEvents
    ora #$40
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
; no controller drives restarts its AI (Ai_StartFar, A = $80 + slot). The controller test uses
; the immediates #$D9-#$DB & 7 (1, 2, 3) instead of the RAM bytes, so only character 2 ever
; restarts (looks like an original bug: lda # for lda).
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
    sta z:<rvSlotNumber
    lda #$D9
    and #$07
    cmp z:<rvSlotNumber
    beq @done
    lda #$DA
    and #$07
    cmp z:<rvSlotNumber
    beq @done
    lda #$DB
    and #$07
    cmp z:<rvSlotNumber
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
    bit #$0040
    beq @checkFrozen
    and #$9AC0
    sta a:.loword(actors+Actor::status),x
    lsr a:.loword(actors+Actor::hp),x
    inc a:.loword(actors+Actor::hp),x
    rts
@checkFrozen:
    bit #$0020
    beq @checkUnconscious
    and #$9AE0
    sta a:.loword(actors+Actor::status),x
    rts
@checkUnconscious:
    bit #$0010
    beq @checkImmobile
    and #$FBF0
    sta a:.loword(actors+Actor::status),x
    lda a:.loword(actors+Actor::combatFlags),x
    ora #$0001
    sta a:.loword(actors+Actor::combatFlags),x
    rts
@checkImmobile:
    bit #$0008
    beq @checkTangled
    and #$FBF0
    sta a:.loword(actors+Actor::status),x
    rts
@checkTangled:
    bit #$0004
    beq @done
    and #$FFFC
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
    bit #$1000
    beq @checkTransformed
    and #$92FF
    sta a:.loword(actors+Actor::status),x
    rts
@checkTransformed:
    bit #$0800
    beq @checkBarrel
    bit #$0260
    bne @dropTransformed
    and #$9A13
    sta a:.loword(actors+Actor::status),x
    rts
@dropTransformed:
    and #$F7FF
    sta a:.loword(actors+Actor::status),x
    rts
@checkBarrel:
    bit #$0400
    beq @done
    bit #$617B
    beq @done
    and #$FBFF
    sta a:.loword(actors+Actor::status),x
@done:
    rts

; STATUS_ENGULFED clears spaced-out, barrel and poisoned ($DAFF); otherwise STATUS_POISONED is
; dropped under $1860 statuses (moogle, frozen, petrified). In: X = actor, A 16-bit.
Combat_ResolvePoisonStatus:
    lda a:.loword(actors+Actor::status),x
    .a16
    bit #$4000
    beq @checkPoisoned
    and #$DAFF
    sta a:.loword(actors+Actor::status),x
    rts
@checkPoisoned:
    bit #$2000
    beq @done
    bit #$1860
    beq @done
    and #$DFFF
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
    bit #$02
    beq @checkKind
    inc z:<sfVariant
@checkKind:
    lda a:.loword(actors+Actor::kindFlags),x
    bmi @character
    jmp @monster
@character:
    lda a:.loword(actors+Actor::status),x
    bit #$40
    beq @checkFrozen
    lda #$EC
    clc
    adc z:<sfVariant
    bra @setType
@checkFrozen:
    bit #$20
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
    bit #$10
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
    bit #$20
    beq @checkTransformed
    lda #$83
    bra @setType
@checkTransformed:
    lda a:.loword(actors+Actor::status+1),x
    bit #$08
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
    ora #$07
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
; hpChangeKind 0), else $F1; a monster 0 (Shadow X keep theirs). Petrified: $FD (+1 pygmy) for
; characters and Shadow X, $F6 others. Flinch bit 0: $F7 / $F2 + 0-2 by skillLevel (< 4, < 8).
; Frozen, petrified or moogle: $F1 / 0. Barrel: $FB (+1 pygmy) / $F5. Pygmy: $FA. Else weapon,
; or weaponAlt when weaponType bit 7. Sets REFRESH_STATS when it changes. In: X = actor.
Combat_SelectAttackRecord:
    lda a:.loword(actors+Actor::kindFlags),x
    .a8
    bit #$40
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
    bit #$01
    bne @keepRecord
    lda #$00
    jmp @setRecord
@notDead:
    bit #$02
    beq @checkPetrified
    inc z:<arVariant
@checkPetrified:
    bit #$40
    beq @checkFlinch
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$81
    bne @characterPetrified
    lda #$F6
    jmp @setRecord
@characterPetrified:
    lda #$FD
    clc
    adc z:<arVariant
    jmp @setRecord
@keepRecord:
    rts
@checkFlinch:
    bit #$01
    beq @checkFrozenOrMoogle
    lda #$F7
    sta z:<arBase
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$81
    bne @flinchLevel
    lda #$F2
    sta z:<arBase
@flinchLevel:
    stz z:<arVariant
    lda z:<skillLevel
    cmp #$04
    bcc @flinchRecord
    inc z:<arVariant
    cmp #$08
    bcc @flinchRecord
    inc z:<arVariant
@flinchRecord:
    lda z:<arVariant
    clc
    adc z:<arBase
    bra @setRecord
@checkFrozenOrMoogle:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #$1060
    sep #$20
    .a8
    beq @checkBarrel
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$81
    bne @characterFrozen
    lda #$00
    bra @setRecord
@characterFrozen:
    lda #$F1
    bra @setRecord
@checkBarrel:
    lda a:.loword(actors+Actor::status+1),x
    bit #$04
    beq @checkPygmy
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$81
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
    lda #$04
    ora a:.loword(actors+Actor::refreshFlags),x
    sta a:.loword(actors+Actor::refreshFlags),x
@done:
    rts

; Applies the caster's current spell to one target. In: X = caster, Y = target (inside, after
; Combat_SetActorPairFar, X = target and Y = caster). Both get hitCooldown $10;
; spellRecordPtr = the spell record. On the first target of the cast (all spellHitSlots free)
; the caster gains magic experience and pays the MP cost (byte $3F, MP not below 0). A target
; already in spellHitSlots, or with no free slot left, is skipped; nothing for a dead caster;
; dead targets only for spell $21 (Revivifier) or type $EA. Orbs and chests flag the caster's
; controller (controllerCharMask bit 7) instead. Then lastHitBy / weaponHitBy are set, a boss
; gets moveTimer = spellId, character targets/casters have pendingDamage cleared, and (when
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
    bit #$10
    bne @hit
    lda a:.loword(actors+Actor::spellId),y
    cmp #$21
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
    bit #$10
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
    bit #$40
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
    bcc @firstSpirits
    lda a:.loword(actors+Actor::spellPower+1),y
    sta z:<effectPower
    lda a:.loword(actors+Actor::wisdom),y
    sta z:<casterMagicStat
    rts
@firstSpirits:
    lda a:.loword(actors+Actor::intelligence),y
    sta z:<casterMagicStat
    lda a:.loword(actors+Actor::spellPower),y
    sta z:<effectPower
    rts

; inflictStatus = spell byte $3D, then Combat_ApplyStatus.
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

; damageMultiplier from spell byte $3C against the target's resistMask (1) / weakMask (4).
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
    and #$FD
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
    and #$8400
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
    and #$C3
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
    and #$FC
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
    and #$FC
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
    jsl Party_ApplyConfusionControlsFar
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
    and #$3F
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
    and #$33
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

; Starts manaMagicTimerA (statusDuration) when character 0 holds a sword.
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
    bit #$C0
    beq @done
    lda #$04
    sta z:<damageMultiplier
    jsr Spell_ComputeDamage
    jsr Spell_DivideLevelByTargets
    jsr Spell_ShortenStatusTimers
    lda a:.loword(actors+Actor::status+1),x
    and #$7F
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

; Starts manaMagicTimerB (statusDuration) when character 0 holds a sword.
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
    bit #$0040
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
    ora #$04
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
    ora #$04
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
    ora #$80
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
    ora #$10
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
    ora #$02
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
    ora #$08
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
    ora #$10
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
