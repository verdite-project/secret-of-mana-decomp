; module_b/module_b_c8e0b0.s
; C8:E0B0-C8:EFF0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C8"

.export Treasure_Open, Treasure_TriggerTrap, Combat_ApplyStatus, Combat_SelectAttackRecordFar
.export Spell_ApplyToTarget

; Opens a treasure chest. In: A (16-bit) = record of the opener, X = the chest. Far,
; entry Treasure_OpenEntry. The opener flinches and gets kindFlags bits 1-2 (marks it for
; Treasure_TriggerTrap); the chest's weaponHitBy = opener slot. For a closed chest
; (hpMax 0) with drop byte 1 bits 4-7 * 8 >= the opener's agility, an even random byte
; leaves the trap armed (BattleMsg_QueueTrapName); otherwise the trap is disarmed
; (reward byte 0 = 0) and Treasure_GiveDrop runs.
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

Treasure_Return:
    plp
    plb
    pld
    rtl

; Gives the drop of the chest: random(64) < drop byte 2 bits 3-5 picks drop_b (byte 4),
; else drop_a (byte 3); bits 6-7 say which of the two is gold. Items < $80 go to the
; inventory (C0:6420; "<item>!" or "won't fit"), $80+ are weapon orbs (reward byte 1;
; reward byte 0 = 8, or item $40 once the orbs of that weapon are complete), gold goes
; to Gold_AddOrSubtract ("GP inside"). In: X = monster type * 5.
Treasure_GiveDrop:
    lda f:Stats_MonsterDrops+2,x
    sta z:<ram_7E03AC
    .a8
    and #$38
    lsr a
    lsr a
    lsr a
    sta z:<ram_7E03A4
    jsl Random_NextLong
    and #$3F
    cmp z:<ram_7E03A4
    php
    lda z:<ram_7E03AC
    and #$C0
    bne @loc_C8E14B
    jmp @loc_C8E1CC
@loc_C8E14B:
    cmp #$40
    beq @loc_C8E162
    cmp #$80
    beq @loc_C8E171
    plp
    bcc @loc_C8E15C
    lda f:Stats_MonsterDrops+3,x
    bra @giveItem
@loc_C8E15C:
    lda f:Stats_MonsterDrops+4,x
    bra @giveGold
@loc_C8E162:
    plp
    bcc @loc_C8E16B
    lda f:Stats_MonsterDrops+3,x
    bra @giveItem
@loc_C8E16B:
    lda f:Stats_MonsterDrops+4,x
    bra @giveItem
@loc_C8E171:
    plp
    bcc @loc_C8E17A
    lda f:Stats_MonsterDrops+3,x
    bra @giveGold
@loc_C8E17A:
    lda f:Stats_MonsterDrops+4,x
@giveItem:
    sta z:<ram_7E03A4
    cmp #$00
    bmi @giveWeaponOrb
    jsl Inventory_AddItemEntry
    lda a:.loword(eventFlags+15)
    bne @itemWontFit
    lda z:<ram_7E03A4
    clc
    adc #$48
    sta z:<ram_7E03A6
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
    sta z:<ram_7E03A6
    lda a:.loword(eventFlags+184),y
    inc a
    cmp z:<ram_7E03A6
    bcc @loc_C8E1BA
    lda #$40
    bra @giveItem
@loc_C8E1BA:
    lda #$08
    sta a:.loword(actors+Actor::reward),x
    rts
@itemWontFit:
    lda z:<ram_7E03A4
    clc
    adc #$48
    sta z:<ram_7E03A6
    jsl BattleMsg_QueueItemWontFit
    rts
@loc_C8E1CC:
    plp
    bcc @loc_C8E1D5
    lda f:Stats_MonsterDrops+3,x
    bra @giveGold
@loc_C8E1D5:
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

; Springs the trap of a chest. In: X = chest, Y = opener (swapped before
; Combat_SetActorPair). The character marked by Treasure_Open (kindFlags bit 2) is the
; victim: its flinch, pending damage and hits are cleared, effectPower = level * 2,
; then Treasure_TrapHandlers[reward byte 0] runs. Far, entry Treasure_TriggerTrapEntry.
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
    sta z:<ram_7E03A4
    .i16
    ldx #$0000
    stx z:<ram_7E03B4
@loc_C8E201:
    ldx z:<ram_7E03B4
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$04
    beq @loc_C8E213
    lda z:<ram_7E03B5
    lsr a
    sta z:<subjectSlot
    stx z:<subjectActor
    bra @loc_C8E21B
@loc_C8E213:
    inc z:<ram_7E03B5
    inc z:<ram_7E03B5
    dec z:<ram_7E03A4
    bne @loc_C8E201
@loc_C8E21B:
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

; Weapon orb (kind 8): runs C1:8000 with A = $05 << 8 | orb number.
Treasure_GiveWeaponOrb:
    .a8
    lda #$05
    xba
    lda a:.loword(actors+Actor::reward+1),y
    jsl Stub_Event_TriggerFarResetDP
    rts

; Applies inflictStatus (minus statusProtect) to actor X and settles the result:
; revival (Combat_OnRevive), death (only STATUS_DEAD kept), conflicting statuses,
; timers (statusDuration = effectPower / 4 - magicDefense / 2, at least 20), stats,
; form and attack record; queues the status messages while a character is alive.
; Out: newStatus = bits that took effect. Far (JSL).
Combat_ApplyStatus:
    rep #$20
    .a16
    stz z:<newStatus
    lda z:<inflictStatus
    ora z:<newStatus
    sta z:<newStatus
    lda a:.loword(actors+Actor::statusProtect),x
    eor #$FFFF
    sta z:<ram_7E03A4
    and z:<newStatus
    sta z:<newStatus
    stz z:<inflictStatus
    ora a:.loword(actors+Actor::status),x
    and z:<ram_7E03A4
    sta a:.loword(actors+Actor::status),x
    lda a:.loword(actors+Actor::statusApplied),x
    sta z:<ram_7E03A6
    eor #$FFFC
    and a:.loword(actors+Actor::status),x
    ora z:<newStatus
    sta z:<newStatus
    lda a:.loword(actors+Actor::status),x
    and #$FFFC
    cmp a:.loword(actors+Actor::statusApplied),x
    bne @statusChanged
    lda z:<newStatus
    bne @loc_C8E34B
    sep #$20
    .a8
    rtl
@statusChanged:
    lda a:.loword(actors+Actor::refreshFlags),x
    .a16
    ora #REFRESH_STATUS
    sta a:.loword(actors+Actor::refreshFlags),x
@loc_C8E34B:
    lda #$FFFF
    sta z:<ram_7E03B0
    lda a:.loword(actors+Actor::status),x
    eor #$FFFF
    and a:.loword(actors+Actor::statusApplied),x
    sta z:<ram_7E03AE
    bpl @loc_C8E362
    jsr Combat_OnRevive
    rep #$20
@loc_C8E362:
    lda a:.loword(actors+Actor::status),x
    bpl @loc_C8E374
    and #STATUS_DEAD
    sta a:.loword(actors+Actor::status),x
    lda z:<newStatus
    and #$8000
    sta z:<newStatus
@loc_C8E374:
    lda z:<newStatus
    bpl @loc_C8E382
    lda #STATUS_DEAD
    sta z:<newStatus
    sta a:.loword(actors+Actor::status),x
    stz z:<ram_7E03B0
@loc_C8E382:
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
    beq @loc_C8E3A9
    lda a:.loword(actors+Actor::kindFlags),x
    ora #$0002
    sta a:.loword(actors+Actor::kindFlags),x
@loc_C8E3A9:
    lda a:.loword(actors+Actor::magicDefense),x
    lsr a
    sta z:<ram_7E03A4
    lda z:<effectPower
    lsr a
    lsr a
    sec
    sbc z:<ram_7E03A4
    sep #$20
    .a8
    bpl @loc_C8E3BC
    lda #$00
@loc_C8E3BC:
    cmp #$14
    bcs @loc_C8E3C2
    lda #$14
@loc_C8E3C2:
    sta z:<statusDuration
    lda z:<(newStatus+1)
    bit #$60
    beq @loc_C8E3D1
    lda z:<statusDuration
    sta a:.loword(actors+Actor::poisonTimer),x
    lda z:<(newStatus+1)
@loc_C8E3D1:
    bit #$1C
    beq @loc_C8E3DA
    lda z:<statusDuration
    sta a:.loword(actors+Actor::formTimer),x
@loc_C8E3DA:
    rep #$20
    .a16
    lda z:<newStatus
    bit #$0180
    sep #$20
    .a8
    beq @loc_C8E3EA
    lda z:<statusDuration
    sta a:.loword(actors+Actor::confusionTimer),x
@loc_C8E3EA:
    lda z:<newStatus
    bit #$7C
    beq @loc_C8E3F5
    lda z:<statusDuration
    sta a:.loword(actors+Actor::immobileTimer),x
@loc_C8E3F5:
    lda z:<ram_7E03B0
    bne @loc_C8E3FE
    lda #$FF
    sta a:.loword(actors+Actor::reaction),x
@loc_C8E3FE:
    lda z:<ram_7E03AE
    bpl @loc_C8E406
    jsl Party_ApplyConfusionControlsFar
@loc_C8E406:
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
    beq @loc_C8E427
    ldy a:.loword(actors+Actor::hp)
    bne @queueMessages
@loc_C8E427:
    lda a:.loword(actors+$200+Actor::slotState)
    beq @loc_C8E431
    ldy a:.loword(actors+$200+Actor::hp)
    bne @queueMessages
@loc_C8E431:
    lda a:.loword(actors+$400+Actor::slotState)
    beq @loc_C8E43B
    ldy a:.loword(actors+$400+Actor::hp)
    bne @queueMessages
@loc_C8E43B:
    rtl
@queueMessages:
    jsl BattleMsg_QueueStatusChanges
    rtl

; STATUS_DEAD was removed: clears status and pending changes; a character no controller
; drives restarts its AI (C1:0020, A = $80 + slot). The controller test uses the
; immediates #$D9-#$DB & 7 (1, 2, 3) instead of the RAM bytes, so only character 2 ever
; restarts (looks like an original bug: lda # for lda).
Combat_OnRevive:
    .a16
    lda #$0000
    sta z:<newStatus
    sta a:.loword(actors+Actor::status),x
    sta z:<ram_7E03B0
    sta a:.loword(actors+Actor::pendingDamage),x
    sta a:.loword(actors+Actor::pendingMpLoss),x
    sep #$20
    .a8
    lda a:.loword(actors+Actor::kindFlags),x
    bmi @loc_C8E459
    rts
@loc_C8E459:
    lda z:<subjectSlot
    inc a
    cmp #$03
    bne @loc_C8E461
    inc a
@loc_C8E461:
    sta z:<ram_7E03AC
    lda #$D9
    and #$07
    cmp z:<ram_7E03AC
    beq @loc_C8E486
    lda #$DA
    and #$07
    cmp z:<ram_7E03AC
    beq @loc_C8E486
    lda #$DB
    and #$07
    cmp z:<ram_7E03AC
    beq @loc_C8E486
    lda z:<subjectSlot
    clc
    adc #$80
    jsl Ai_StartFar
    ldx z:<subjectActor
@loc_C8E486:
    rts

; Keeps one immobilising status: petrified (HP halved + 1) beats frozen beats
; unconscious (sets combatFlags bit 0) beats immobile beats tangled.
Combat_ResolveImmobileStatus:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #$0040
    beq @loc_C8E49E
    and #$9AC0
    sta a:.loword(actors+Actor::status),x
    lsr a:.loword(actors+Actor::hp),x
    inc a:.loword(actors+Actor::hp),x
    rts
@loc_C8E49E:
    bit #$0020
    beq @loc_C8E4AA
    and #$9AE0
    sta a:.loword(actors+Actor::status),x
    rts
@loc_C8E4AA:
    bit #$0010
    beq @loc_C8E4BF
    and #$FBF0
    sta a:.loword(actors+Actor::status),x
    lda a:.loword(actors+Actor::combatFlags),x
    ora #$0001
    sta a:.loword(actors+Actor::combatFlags),x
    rts
@loc_C8E4BF:
    bit #$0008
    beq @loc_C8E4CB
    and #$FBF0
    sta a:.loword(actors+Actor::status),x
    rts
@loc_C8E4CB:
    bit #$0004
    beq @loc_C8E4D6
    and #$FFFC
    sta a:.loword(actors+Actor::status),x
@loc_C8E4D6:
    rts

; Moogle beats transformed, transformed beats barrel; drops the losers.
Combat_ResolveFormStatus:
    lda a:.loword(actors+Actor::status),x
    .a16
    bit #$1000
    beq @loc_C8E4E6
    and #$92FF
    sta a:.loword(actors+Actor::status),x
    rts
@loc_C8E4E6:
    bit #$0800
    beq @loc_C8E4FE
    bit #$0260
    bne @loc_C8E4F7
    and #$9A13
    sta a:.loword(actors+Actor::status),x
    rts
@loc_C8E4F7:
    and #$F7FF
    sta a:.loword(actors+Actor::status),x
    rts
@loc_C8E4FE:
    bit #$0400
    beq @loc_C8E50E
    bit #$617B
    beq @loc_C8E50E
    and #$FBFF
    sta a:.loword(actors+Actor::status),x
@loc_C8E50E:
    rts

; Engulfed clears poisoned; poisoned is dropped under $1860 statuses.
Combat_ResolvePoisonStatus:
    lda a:.loword(actors+Actor::status),x
    .a16
    bit #$4000
    beq @loc_C8E51E
    and #$DAFF
    sta a:.loword(actors+Actor::status),x
    rts
@loc_C8E51E:
    bit #$2000
    beq @loc_C8E52E
    bit #$1860
    beq @loc_C8E52E
    and #$DFFF
    sta a:.loword(actors+Actor::status),x
@loc_C8E52E:
    rts

; Picks typeId from the status: characters petrified / frozen / dead / moogle / pygmy use
; the special types $EC / $EE / $E4 + slot / baseType + $70 (+3) / + $76; monsters
; frozen use $83 and transformed a random Combat_TransformTypes entry (stats reloaded).
; Sets REFRESH_TYPE when typeId changes.
Combat_UpdateStatusForm:
    stz z:<ram_7E03A4
    lda a:.loword(actors+Actor::status+1),x
    .a8
    bit #$02
    beq @loc_C8E53A
    inc z:<ram_7E03A4
@loc_C8E53A:
    lda a:.loword(actors+Actor::kindFlags),x
    bmi @loc_C8E542
    jmp @monster
@loc_C8E542:
    lda a:.loword(actors+Actor::status),x
    bit #$40
    beq @loc_C8E550
    lda #$EC
    clc
    adc z:<ram_7E03A4
    bra @setType
@loc_C8E550:
    bit #$20
    beq @loc_C8E55B
    lda #$EE
    clc
    adc z:<ram_7E03A4
    bra @setType
@loc_C8E55B:
    lda a:.loword(actors+Actor::status+1),x
    bpl @loc_C8E568
    lda z:<subjectSlot
    clc
    adc #$E4
    jmp @setType
@loc_C8E568:
    bit #$10
    beq @loc_C8E583
    lda a:.loword(actors+Actor::baseType),x
    clc
    adc #$70
    sta z:<ram_7E03A6
    lda z:<ram_7E03A4
    beq @loc_C8E57F
    lda z:<ram_7E03A6
    clc
    adc #$03
    sta z:<ram_7E03A6
@loc_C8E57F:
    lda z:<ram_7E03A6
    bra @setType
@loc_C8E583:
    lda z:<ram_7E03A4
    beq @loc_C8E58F
    lda a:.loword(actors+Actor::baseType),x
    clc
    adc #$76
    bra @setType
@loc_C8E58F:
    lda a:.loword(actors+Actor::baseType),x
@setType:
    cmp a:.loword(actors+Actor::typeId),x
    beq @loc_C8E5A2
    sta a:.loword(actors+Actor::typeId),x
    lda a:.loword(actors+Actor::refreshFlags),x
    ora #REFRESH_TYPE
    sta a:.loword(actors+Actor::refreshFlags),x
@loc_C8E5A2:
    rts
@monster:
    lda a:.loword(actors+Actor::status+1),x
    bpl @loc_C8E5A9
    rts
@loc_C8E5A9:
    lda a:.loword(actors+Actor::status),x
    bit #$20
    beq @loc_C8E5B4
    lda #$83
    bra @setType
@loc_C8E5B4:
    lda a:.loword(actors+Actor::status+1),x
    bit #$08
    beq @loc_C8E58F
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
    sta z:<ram_7E03A4
    lda a:.loword(actors+Actor::weaponType),x
    bpl @loc_C8E5ED
    lda a:.loword(actors+Actor::weaponAlt),x
    sta z:<ram_7E03A4
@loc_C8E5ED:
    lda z:<ram_7E03A4
    sta a:.loword(actors+Actor::attackRecord),x

loc_C8E5F2:
    rts

Combat_TransformTypes:
    .byte $00, $02, $04, $06, $08, $0C, $16, $17

; JSL form of Combat_SelectAttackRecord.
Combat_SelectAttackRecordFar:
    jsr Combat_SelectAttackRecord
    rtl

; Picks attackRecord from the status (dead, petrified, flinching, frozen / moogle,
; barrel, pygmy use fixed records $F1-$FF) or weapon / weaponAlt; sets REFRESH_STATS
; when it changes. Bosses are left alone.
Combat_SelectAttackRecord:
    lda a:.loword(actors+Actor::kindFlags),x
    .a8
    bit #$40
    bne loc_C8E5F2
    stz z:<ram_7E03A4
    lda a:.loword(actors+Actor::status+1),x
    bpl @loc_C8E631
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @loc_C8E628
    lda z:<(newStatus+1)
    beq @loc_C8E623
    lda #$1E
    sta a:.loword(actors+Actor::statusTickCounter),x
    stz a:.loword(actors+Actor::hpChangeKind),x
    lda #$FF
    jmp @setRecord
@loc_C8E623:
    lda #$F1
    jmp @setRecord
@loc_C8E628:
    bit #$01
    bne @loc_C8E64F
    lda #$00
    jmp @setRecord
@loc_C8E631:
    bit #$02
    beq @loc_C8E637
    inc z:<ram_7E03A4
@loc_C8E637:
    bit #$40
    beq @loc_C8E650
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$81
    bne @loc_C8E647
    lda #$F6
    jmp @setRecord
@loc_C8E647:
    lda #$FD
    clc
    adc z:<ram_7E03A4
    jmp @setRecord
@loc_C8E64F:
    rts
@loc_C8E650:
    bit #$01
    beq @loc_C8E67A
    lda #$F7
    sta z:<ram_7E03A6
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$81
    bne @loc_C8E663
    lda #$F2
    sta z:<ram_7E03A6
@loc_C8E663:
    stz z:<ram_7E03A4
    lda z:<skillLevel
    cmp #$04
    bcc @loc_C8E673
    inc z:<ram_7E03A4
    cmp #$08
    bcc @loc_C8E673
    inc z:<ram_7E03A4
@loc_C8E673:
    lda z:<ram_7E03A4
    clc
    adc z:<ram_7E03A6
    bra @setRecord
@loc_C8E67A:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #$1060
    sep #$20
    .a8
    beq @loc_C8E695
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$81
    bne @loc_C8E691
    lda #$00
    bra @setRecord
@loc_C8E691:
    lda #$F1
    bra @setRecord
@loc_C8E695:
    lda a:.loword(actors+Actor::status+1),x
    bit #$04
    beq @loc_C8E6AE
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$81
    bne @loc_C8E6A7
    lda #$F5
    bra @setRecord
@loc_C8E6A7:
    lda #$FB
    clc
    adc z:<ram_7E03A4
    bra @setRecord
@loc_C8E6AE:
    lda z:<ram_7E03A4
    beq @loc_C8E6B6
    lda #$FA
    bra @setRecord
@loc_C8E6B6:
    lda a:.loword(actors+Actor::weaponType),x
    bpl @loc_C8E6C0
    lda a:.loword(actors+Actor::weaponAlt),x
    bra @setRecord
@loc_C8E6C0:
    lda a:.loword(actors+Actor::weapon),x
@setRecord:
    cmp a:.loword(actors+Actor::attackRecord),x
    beq @loc_C8E6D3
    sta a:.loword(actors+Actor::attackRecord),x
    lda #$04
    ora a:.loword(actors+Actor::refreshFlags),x
    sta a:.loword(actors+Actor::refreshFlags),x
@loc_C8E6D3:
    rts

; Applies the caster's current spell to one target. In: X = caster, Y = target. Both get
; hitCooldown $10; spellRecordPtr = the spell record. On the first target of the cast
; the caster gains magic experience and pays the MP cost. A target already in
; spellHitSlots is skipped; dead targets only for Revivifier. Orbs and chests flag the
; caster's controller (controllerCharMask bit 7) instead. Then Spell_EffectHandlers
; [spellId] runs and the buff changes are queued as messages. Far (JSL).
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
    ldy #$2ADF
    lda [<spellRecordPtr],y
    ldy z:<sourceActor
    sta z:<ram_7E03A4
    lda a:.loword(actors+Actor::mp),y
    sec
    sbc z:<ram_7E03A4
    bpl @loc_C8E724
    lda #$00
@loc_C8E724:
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
@loc_C8E739:
    cmp a:.loword(actors+Actor::spellHitSlots),x
    beq @loc_C8E744
    inx
    dey
    bne @loc_C8E739
    bra @loc_C8E745
@loc_C8E744:
    rtl
@loc_C8E745:
    ldx z:<sourceActor
    ldy #$0003
@loc_C8E74A:
    lda a:.loword(actors+Actor::spellHitSlots),x
    bmi @addTarget
    inx
    dey
    bne @loc_C8E74A
    bra @loc_C8E744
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
    beq @loc_C8E7A7
    lda a:.loword(actors+Actor::controllerMask),y
    beq @loc_C8E7A6
    dec a
    cmp #$03
    bne @loc_C8E79D
    dec a
@loc_C8E79D:
    tax
    lda a:controllerCharMask,x
    ora #$80
    sta a:controllerCharMask,x
@loc_C8E7A6:
    rtl
@loc_C8E7A7:
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$40
    beq @loc_C8E7B4
    lda a:.loword(actors+Actor::spellId),y
    sta a:.loword(actors+Actor::moveTimer),x
@loc_C8E7B4:
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @loc_C8E7BF
    stz a:.loword(actors+Actor::pendingDamage),x
    stz a:.loword(actors+Actor::pendingDamage+1),x
@loc_C8E7BF:
    lda a:.loword(actors+Actor::kindFlags),y
    bpl @loc_C8E7CC
    lda #$00
    sta a:.loword(actors+Actor::pendingDamage),y
    sta a:.loword(actors+Actor::pendingDamage+1),y
@loc_C8E7CC:
    jsr Spell_GetCasterMagicStats
    lda a:.loword(actors+Actor::kindFlags),y
    bpl @loc_C8E7DD
    ldy #$2ADA
    lda [<spellRecordPtr],y
    ldy z:<sourceActor
    sta z:<effectPower
@loc_C8E7DD:
    lda a:.loword(actors+Actor::spellTargetCount),y
    beq @loc_C8E800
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
@loc_C8E800:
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

; casterMagicStat / effectPower: intelligence and spellPower byte 0 for spells of the
; first three spirits (spellId / 6 < 3), wisdom and byte 1 for the others.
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
    bcc @loc_C8E883
    lda a:.loword(actors+Actor::spellPower+1),y
    sta z:<effectPower
    lda a:.loword(actors+Actor::wisdom),y
    sta z:<casterMagicStat
    rts
@loc_C8E883:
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
    ldy #$2ADD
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
    ldy #$2ADC
    lda [<spellRecordPtr],y
    ldy z:<sourceActor
    bit a:.loword(actors+Actor::resistMask+1),x
    beq @loc_C8E8B1
    .a8
    lda #$01
    sta z:<damageMultiplier
    rts
@loc_C8E8B1:
    bit a:.loword(actors+Actor::weakMask+1),x
    beq @loc_C8E8BB
    lda #$04
    sta z:<damageMultiplier
    rts
@loc_C8E8BB:
    lda #$02
    sta z:<damageMultiplier
    rts

; Spell damage: hitChance = spell byte $3B + casterMagicStat / 4 (99 at most);
; (effectPower + casterMagicStat) * (skillLevel + 2) / 2, hit-rate roll as for weapons,
; * damageMultiplier / 2 / spellTargetCount, 999 at most -> damageAmount, effectPower;
; statusDuration = damage / 4.
Spell_ComputeDamage:
    jsr Spell_RollMagicDefense
    lda z:<casterMagicStat
    lsr a
    lsr a
    sta z:<hitChance
    .i16
    ldy #$2ADB
    lda [<spellRecordPtr],y
    ldy z:<sourceActor
    clc
    adc z:<hitChance
    .a8
    cmp #$63
    bcc @loc_C8E8D9
    lda #$63
@loc_C8E8D9:
    sta z:<hitChance
    lda z:<effectPower
    clc
    adc z:<casterMagicStat
    sta z:<ram_7E03D4
    stz z:<ram_7E03D5
    lda z:<skillLevel
    clc
    adc #$02
    sta z:<goldWork
    jsl Math_Mul8x16Far
    rep #$20
    .a16
    lda z:<ram_7E03CC
    lsr a
    cmp #$03E7
    bcc @loc_C8E8FC
    lda #$03E7
@loc_C8E8FC:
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
    bra @loc_C8E951
@scaleByHitRate:
    lda z:<damageAmount
    sta z:<ram_7E03A8
    sep #$20
    .a8
    lda z:<hitChance
    sta z:<ram_7E03A6
    jsl Math_MulPercentFar
    rep #$20
    .a16
    lda z:<ram_7E03A4
    sta z:<damageAmount
@loc_C8E951:
    lda z:<damageMultiplier
    and #$00FF
    sta z:<ram_7E03A4
    lda #$0000
@loc_C8E95B:
    clc
    adc z:<damageAmount
    dec z:<ram_7E03A4
    bne @loc_C8E95B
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
    bcc @loc_C8E985
    lda #$03E7
@loc_C8E985:
    sta z:<damageAmount
    sta z:<effectPower
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:<statusDuration
    rts

; Magic defence roll (as Combat_RollDefense with magicEvade / magicDefense).
Spell_RollMagicDefense:
    .a8
    lda #$65
    jsl Random_BelowFar
    cmp a:.loword(actors+Actor::magicEvade),x
    rep #$20
    .a16
    bcs @loc_C8E9C0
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
    bcc @loc_C8E9BB
    lda #$03E7
@loc_C8E9BB:
    sta z:<defenseRoll
    sep #$20
    .a8
    rts
@loc_C8E9C0:
    lda a:.loword(actors+Actor::magicDefense),x
    lsr a
    lsr a
    clc
    adc a:.loword(actors+Actor::magicDefense),x
    sta z:<ram_7E03A8
    sep #$20
    lda a:.loword(actors+Actor::magicEvade),x
    sta z:<ram_7E03A6
    jsl Math_MulPercentFar
    rep #$20
    .a16
    lda z:<ram_7E03A4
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
    bpl @loc_C8E9EB
    lda #$0001
@loc_C8E9EB:
    bne @loc_C8E9F0
    lda #$0001
@loc_C8E9F0:
    sta z:<damageAmount
    clc
    adc a:.loword(actors+Actor::pendingDamage),x
    sta a:.loword(actors+Actor::pendingDamage),x
    sep #$20
    .a8
    rts

; Clears STATUS_PYGMY and shortens the five status timers by effectPower / 4 (at least
; 1); level 8, or level 4+ on a single target, ends them all. Sets combatFlags bit 2.
Spell_ShortenStatusTimers:
    lda a:.loword(actors+Actor::status+1),x
    .a8
    and #$FD
    sta a:.loword(actors+Actor::status+1),x
    lda z:<skillLevel
    cmp #$08
    bne @loc_C8EA29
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
@loc_C8EA29:
    cmp #$04
    bcc @loc_C8EA36
    lda a:.loword(actors+Actor::spellTargetCount),y
    cmp #$01
    bne @loc_C8EA36
    bra @cureAll
@loc_C8EA36:
    rep #$20
    .a16
    lda z:<effectPower
    lsr a
    lsr a
    sep #$20
    .a8
    sta z:<ram_7E03A4
    lda #$05
    sta z:<ram_7E03B2
@loc_C8EA44:
    lda a:.loword(actors+Actor::immobileTimer),x
    sec
    sbc z:<ram_7E03A4
    bcs @loc_C8EA4E
    lda #$00
@loc_C8EA4E:
    bne @loc_C8EA52
    lda #$01
@loc_C8EA52:
    sta a:.loword(actors+Actor::immobileTimer),x
    inx
    dec z:<ram_7E03B2
    bne @loc_C8EA44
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

; Saber spells: A = element for Spell_ApplySaber.
Spell_StoneSaber:
    .a8
    lda #ELEMENT_EARTH
    pha
    bra Spell_ApplySaber

Spell_IceSaber:
    .a8
    lda #ELEMENT_WATER
    pha
    bra Spell_ApplySaber

Spell_FlameSaber:
    .a8
    lda #ELEMENT_FIRE
    pha
    bra Spell_ApplySaber

Spell_ThunderSaber:
    .a8
    lda #ELEMENT_WIND
    pha
    bra Spell_ApplySaber

Spell_LightSaber:
    .a8
    lda #ELEMENT_LIGHT
    pha
    bra Spell_ApplySaber

Spell_MoonSaber:
    .a8
    lda #ELEMENT_MOON
    pha

; Gives the target's weapon the element (attackElement), the spell's status, saberHits =
; 4 * (level + 1) and saberPower = level; ends the Mana Magic timers.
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
    ldy #$2ADD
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

; HP drain: damage (at most the target's HP) to the target, the same to the caster's
; pendingHeal; caster hitCooldown $20.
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
    beq @loc_C8EB77
    sep #$20
    .a8
    ldx z:<sourceActor
    jsr Spell_RollMagicDefense
    rep #$20
    .a16
    ldx z:<sourceActor
    ldy z:<subjectActor
@loc_C8EB77:
    lda z:<damageAmount
    sec
    sbc z:<defenseRoll
    bpl @loc_C8EB81
    lda #$0001
@loc_C8EB81:
    bne @loc_C8EB86
    lda #$0001
@loc_C8EB86:
    cmp a:.loword(actors+Actor::hp),x
    bcc @loc_C8EB8E
    lda a:.loword(actors+Actor::hp),x
@loc_C8EB8E:
    sta z:<ram_7E03A4
    sta a:.loword(actors+Actor::pendingDamage),x
    lda z:<ram_7E03A4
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
    beq @loc_C8EC0E
    jsl BattleMsg_QueueAnalysis
    rts
@loc_C8EC0E:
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
    beq @loc_C8EC33
    bcs @loc_C8EC3A
@loc_C8EC33:
    ldx z:<subjectActor
    lda #$FF
    sta a:.loword(actors+Actor::hpMax),x
@loc_C8EC3A:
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
    bpl @loc_C8EC54
    lda #$0000
@loc_C8EC54:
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
    bne @loc_C8EC73
    lda #$01
@loc_C8EC73:
    cmp a:.loword(actors+Actor::mp),x
    bcc @loc_C8EC7B
    lda a:.loword(actors+Actor::mp),x
@loc_C8EC7B:
    sta z:<ram_7E03A4
    lda a:.loword(actors+Actor::pendingMpLoss),x
    clc
    adc z:<ram_7E03A4
    sta a:.loword(actors+Actor::pendingMpLoss),x
    lda a:.loword(actors+Actor::pendingMpGain),y
    clc
    adc z:<ram_7E03A4
    sta a:.loword(actors+Actor::pendingMpGain),y
    rts
@reversed:
    lda f:RDDIVL
    bne @loc_C8EC98
    lda #$01
@loc_C8EC98:
    cmp a:.loword(actors+Actor::mp),y
    bcc @loc_C8ECA0
    lda a:.loword(actors+Actor::mp),y
@loc_C8ECA0:
    sta z:<ram_7E03A4
    lda a:.loword(actors+Actor::pendingMpLoss),y
    clc
    adc z:<ram_7E03A4
    sta a:.loword(actors+Actor::pendingMpLoss),y
    lda a:.loword(actors+Actor::pendingMpGain),x
    clc
    adc z:<ram_7E03A4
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
    sta z:<ram_7E03A4
    lda a:.loword(actors+Actor::saberPower),x
    .a8
    and #$0F
    ora z:<ram_7E03A4
    sta a:.loword(actors+Actor::saberPower),x
    rts

; Starts manaMagicTimerA (statusDuration) when character 0 holds a sword.
Spell_ManaMagicTimerA:
    ldx z:<subjectActor
    lda a:.loword(actors+Actor::weaponType)
    .a8
    cmp #$01
    beq @loc_C8ECF4
    rts
@loc_C8ECF4:
    stz a:.loword(actors+Actor::saberHits)
    lda #$04
    sta z:<damageMultiplier
    jsr Spell_ComputeDamage
    lda z:<statusDuration
    sta a:.loword(manaMagicTimerA)
    rts

; Revives a character or boss: cures statuses, clears STATUS_DEAD, pendingHeal =
; damage / (9 - level).
Spell_Revivifier:
    ldx z:<subjectActor
    lda a:.loword(actors+Actor::kindFlags),x
    .a8
    bit #$C0
    beq @loc_C8ED52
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
    bne @loc_C8ED4D
    inc a:.loword(actors+Actor::hp),x
@loc_C8ED4D:
    stz a:.loword(actors+Actor::pendingDamage),x
    sep #$20
    .a8
@loc_C8ED52:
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
    beq @loc_C8ED72
    rts
@loc_C8ED72:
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
    beq @loc_C8EDC1
    lda #$0001
@loc_C8EDC1:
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
    bne @loc_C8EDFB
@dispelAll:
    lda #$01
    sta a:.loword(actors+Actor::attackBuffTimer),x
    sta a:.loword(actors+Actor::hitBuffTimer),x
    sta a:.loword(actors+Actor::evadeBuffTimer),x
    sta a:.loword(actors+Actor::defenseBuffTimer),x
    stz a:.loword(actors+Actor::saberHits),x
    stz a:.loword(actors+Actor::wallCharges),x
    jmp @loc_C8EE8D
@loc_C8EDFB:
    cmp #$04
    bcc @loc_C8EE08
    lda a:.loword(actors+Actor::spellTargetCount),y
    cmp #$01
    bne @loc_C8EE08
    bra @dispelAll
@loc_C8EE08:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::magicDefense),x
    lsr a
    sta z:<ram_7E03A4
    lda z:<effectPower
    lsr a
    lsr a
    sec
    sbc z:<ram_7E03A4
    bcs @loc_C8EE1C
    lda #$0000
@loc_C8EE1C:
    sep #$20
    .a8
    sta z:<ram_7E03A4
    lda a:.loword(actors+Actor::attackBuffTimer),x
    sec
    sbc z:<ram_7E03A4
    bcs @loc_C8EE2A
    lda #$00
@loc_C8EE2A:
    bne @loc_C8EE2E
    lda #$01
@loc_C8EE2E:
    sta a:.loword(actors+Actor::attackBuffTimer),x
    lda a:.loword(actors+Actor::hitBuffTimer),x
    sec
    sbc z:<ram_7E03A4
    bcs @loc_C8EE3B
    lda #$00
@loc_C8EE3B:
    bne @loc_C8EE3F
    lda #$01
@loc_C8EE3F:
    sta a:.loword(actors+Actor::hitBuffTimer),x
    lda a:.loword(actors+Actor::evadeBuffTimer),x
    sec
    sbc z:<ram_7E03A4
    bcs @loc_C8EE4C
    lda #$00
@loc_C8EE4C:
    bne @loc_C8EE50
    lda #$01
@loc_C8EE50:
    sta a:.loword(actors+Actor::evadeBuffTimer),x
    lda a:.loword(actors+Actor::defenseBuffTimer),x
    sec
    sbc z:<ram_7E03A4
    bcs @loc_C8EE5D
    lda #$00
@loc_C8EE5D:
    bne @loc_C8EE61
    lda #$01
@loc_C8EE61:
    sta a:.loword(actors+Actor::defenseBuffTimer),x
    ldx z:<subjectActor
    lda z:<skillLevel
    inc a
    asl a
    asl a
    sta z:<ram_7E03A4
    lda a:.loword(actors+Actor::saberHits),x
    sec
    sbc z:<ram_7E03A4
    bpl @loc_C8EE77
    lda #$00
@loc_C8EE77:
    sta a:.loword(actors+Actor::saberHits),x
    lda z:<skillLevel
    inc a
    inc a
    sta z:<ram_7E03A4
    lda a:.loword(actors+Actor::wallCharges),x
    sec
    sbc z:<ram_7E03A4
    bpl @loc_C8EE8A
    lda #$00
@loc_C8EE8A:
    sta a:.loword(actors+Actor::wallCharges),x
@loc_C8EE8D:
    lda a:.loword(actors+Actor::wallCharges),x
    bne @loc_C8EE9A
    lda a:.loword(actors+Actor::combatFlags),x
    and #$FF ^ COMBAT_FLAG_WALL
    sta a:.loword(actors+Actor::combatFlags),x
@loc_C8EE9A:
    lda a:.loword(actors+Actor::saberHits),x
    bne @loc_C8EEAB
    lda a:.loword(actors+Actor::refreshFlags),x
    ora #$04
    sta a:.loword(actors+Actor::refreshFlags),x
    jsl Stats_Recalculate
@loc_C8EEAB:
    lda a:.loword(actors+Actor::combatFlags),x
    bit #COMBAT_FLAG_WALL
    beq @loc_C8EEB6
    jsl BattleMsg_QueueWallStays
@loc_C8EEB6:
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
    bcs @loc_C8EEE6
    sta z:<damageAmount
@loc_C8EEE6:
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
    sty z:<ram_7E03CC
@loc_C8EF30:
    ldy z:<ram_7E03CC
    lda a:.loword(actors+Actor::status+1),y
    bmi @loc_C8EF41
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hpMax),y
    sta a:.loword(actors+Actor::pendingHeal),y
    sep #$20
    .a8
@loc_C8EF41:
    dec z:<ram_7E03CD
    dec z:<ram_7E03CD
    bpl @loc_C8EF30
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
    sty z:<ram_7E03CC
@loc_C8EF79:
    ldy z:<ram_7E03CC
    lda a:.loword(actors+Actor::status),y
    .a8
    ora #$80
    sta a:.loword(actors+Actor::status),y
    dec z:<ram_7E03CD
    dec z:<ram_7E03CD
    bpl @loc_C8EF79
    rts

; STATUS_MOOGLE on slots 0-5.
Spell_LunarMagicMoogleAll:
    .i16
    ldy #$0A00
    sty z:<ram_7E03CC
@loc_C8EF8F:
    ldy z:<ram_7E03CC
    lda a:.loword(actors+Actor::status+1),y
    .a8
    ora #$10
    sta a:.loword(actors+Actor::status+1),y
    dec z:<ram_7E03CD
    dec z:<ram_7E03CD
    bpl @loc_C8EF8F
    rts

; STATUS_PYGMY on slots 0-2.
Spell_LunarMagicPygmyParty:
    .i16
    ldy #$0400
    sty z:<ram_7E03CC
@loc_C8EFA5:
    ldy z:<ram_7E03CC
    lda a:.loword(actors+Actor::status+1),y
    .a8
    ora #$02
    sta a:.loword(actors+Actor::status+1),y
    dec z:<ram_7E03CD
    dec z:<ram_7E03CD
    bpl @loc_C8EFA5
    rts

; STATUS_TRANSFORMED on slots 3-5.
Spell_LunarMagicTransformEnemies:
    .i16
    ldy #$0600
    sty z:<ram_7E03CC
@loc_C8EFBB:
    ldy z:<ram_7E03CC
    lda a:.loword(actors+Actor::status+1),y
    .a8
    ora #$08
    sta a:.loword(actors+Actor::status+1),y
    inc z:<ram_7E03CD
    inc z:<ram_7E03CD
    lda z:<ram_7E03CD
    cmp #$0C
    bne @loc_C8EFBB
    rts

; STATUS_UNCONSCIOUS on slots 0-5.
Spell_LunarMagicSleepAll:
    .i16
    ldy #$0A00
    sty z:<ram_7E03CC
@loc_C8EFD5:
    ldy z:<ram_7E03CC
    lda a:.loword(actors+Actor::status),y
    .a8
    ora #$10
    sta a:.loword(actors+Actor::status),y
    dec z:<ram_7E03CD
    dec z:<ram_7E03CD
    bpl @loc_C8EFD5
    rts

; Halves the caster's mpMax. Entry 8 of Spell_LunarMagicEffects, which Spell_LunarMagic never
; selects (its index is 0-7); no other reference.
Spell_LunarMagicHalveMaxMp:
    ldy z:<sourceActor
    lda a:.loword(actors+Actor::mpMax),y
    lsr a
    sta a:.loword(actors+Actor::mpMax),y
    rts
