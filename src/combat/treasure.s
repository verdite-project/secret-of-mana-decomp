; combat/treasure.s
; C8:E0B0-C8:E301
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C8_2"

.export Treasure_Open, Treasure_TriggerTrap

; Opens a treasure chest. In: A (16-bit) = record of the opener, X = the chest. RTL (jump-table
; slot; caller Event_OpSystem). The opener flinches (status bit 0, flinchTimer 2), gets kindFlags
; bits 1-2 (marks it for Treasure_TriggerTrap) and weaponHitBy = the chest's slot. For a closed
; chest (hpMax 0) with Stats_MonsterDrops byte 1 (of the type in deathInfo) bits 4-7 * 8 >= the
; opener's agility, an even random byte leaves the trap armed (BattleMsg_QueueTrapName);
; otherwise the trap is disarmed (reward byte 0 = 0, HP high byte = $FF) and Treasure_GiveDrop
; runs. Sets D = $0300; DB is saved but not set (the caller's must be $7E). A and X are used
; as record offsets without masking.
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
; drop_a (byte 3); bits 6-7 say which kind they are (0: gold, 1: items, 2: a = gold, b = item,
; 3: a = item, b = gold). Items < $80 go to the inventory (Inventory_AddItemEntry; "<item>!", or "won't fit"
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
    bne @checkKind
    jmp @goldFirst
@checkKind:
    cmp #$40
    beq @itemOrItem
    cmp #$80
    beq @goldOrItem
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
@goldOrItem:
    plp
    bcc @goldOrItemDropB
    lda f:Stats_MonsterDrops+3,x
    bra @giveGold
@goldOrItemDropB:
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
    and #$FF ^ STATUS_FLINCH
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
    ora #COMBAT_EVENT_REFRESH_PARTY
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
