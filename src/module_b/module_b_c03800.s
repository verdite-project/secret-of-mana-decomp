; module_b/module_b_c03800.s
; C0:3800-C0:47DD
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Random_NextEntry, Spell_BeginCastEntry, Spell_HandleOrbOrManaMagicEntry
.export Party_ResetCombatStateEntry, Treasure_TriggerTrapEntry, BattleMsg_QueueAttackNameEntry
.export Item_ApplyEffectEntry, Combat_UpdateActorEntry, Party_InitNewGameEntry, Combat_NoOpEntry
.export Stats_RecalculateEntry, Character_InitEntry, Stats_RecalculateMonsterEntry
.export Stats_InitActorEntry, Combat_NoOpEntryB, Combat_InitWorkAreaEntry, Spell_HitTargetEntry
.export Gold_AddOrSubtractEntry, Party_ReequipWeaponsEntry, BattleMsg_UpdateEntry
.export Combat_ClearTransientStateEntry, Stats_SkillExpPercentEntry, Treasure_OpenEntry
.export Combat_NoOpEntryG, Stats_LoadAttackRecordEntry, Combat_KillMonsterEntry
.export Party_SaveTriggerPositionEntry, Random_BelowFar, Random_NextLong, Random_Next
.export Combat_SetActorPairFar, Combat_PlaySoundFar, Gold_AddOrSubtract
.export Party_ApplyConfusionControlsFar, Spell_CheckMpCost, Stats_SelectActor, Stats_Recalculate
.export Stats_RecalculateMonster, Stats_LoadCharacterLevel

; Public jump table of the combat module. ui_1's stubs at C0:0018-0072 JMP here
; (C0:0018 -> C0:3800, C0:001B -> C0:3803, ...); callers JSL the ui_1 stub. Entries
; that only reach Combat_NoOp (C0:381B, 382A, 3830-3839, 3851) are left unnamed.
Random_NextEntry:
    jmp Random_NextFar

Spell_BeginCastEntry:
    jmp Spell_BeginCastFar

Spell_HandleOrbOrManaMagicEntry:
    jmp Spell_HandleOrbOrManaMagicFar

Party_ResetCombatStateEntry:
    jmp Party_ResetCombatState

Treasure_TriggerTrapEntry:
    jmp Treasure_TriggerTrapFar

BattleMsg_QueueAttackNameEntry:
    jmp BattleMsg_QueueAttackName

Item_ApplyEffectEntry:
    jmp Item_ApplyEffect

Combat_UpdateActorEntry:
    jmp Combat_UpdateActor

Party_InitNewGameEntry:
    jmp Party_InitNewGame

; -> Combat_NoOp (a bare RTL); reached from Stub_Combat_NoOp.
Combat_NoOpEntry:
    jmp Combat_NoOp

Stats_RecalculateEntry:
    jmp Stats_Recalculate

Character_InitEntry:
    jmp Character_Init

Stats_RecalculateMonsterEntry:
    jmp Stats_RecalculateMonster

Stats_InitActorEntry:
    jmp Stats_InitActor

; -> Combat_NoOp; reached from Stub_Combat_NoOpB (no caller).
Combat_NoOpEntryB:
    jmp Combat_NoOp

Combat_InitWorkAreaEntry:
    jmp Combat_InitWorkArea

; -> Combat_NoOp; no stub of the public table leads here.
Combat_NoOpEntryC:
    jmp Combat_NoOp

; -> Combat_NoOp; no stub of the public table leads here.
Combat_NoOpEntryD:
    jmp Combat_NoOp

; -> Combat_NoOp; no stub of the public table leads here.
Combat_NoOpEntryE:
    jmp Combat_NoOp

; -> Combat_NoOp; no stub of the public table leads here.
Combat_NoOpEntryF:
    jmp Combat_NoOp

Spell_HitTargetEntry:
    jmp Spell_HitTargetFar

Gold_AddOrSubtractEntry:
    jmp Gold_AddOrSubtract

Party_ReequipWeaponsEntry:
    jmp Party_ReequipWeapons

BattleMsg_UpdateEntry:
    jmp BattleMsg_Update

Combat_ClearTransientStateEntry:
    jmp Combat_ClearTransientState

Stats_SkillExpPercentEntry:
    jmp Stats_SkillExpPercent

Treasure_OpenEntry:
    jmp Treasure_OpenFar

; -> Combat_NoOp; reached from Stub_Combat_NoOpC (no caller).
Combat_NoOpEntryG:
    jmp Combat_NoOp

Stats_LoadAttackRecordEntry:
    jmp Stats_LoadAttackRecord

Combat_KillMonsterEntry:
    jmp Combat_KillMonster

Party_SaveTriggerPositionEntry:
    jmp Party_SaveTriggerPosition

; RTL; target of the unused entries of the jump table.
Combat_NoOp:
    rtl

; JML trampolines from the jump table into banks C0, C8 and D0.
Spell_HandleOrbOrManaMagicFar:
    jml Spell_HandleOrbOrManaMagic

Spell_BeginCastFar:
    jml Spell_BeginCast

Spell_HitTargetFar:
    jml Spell_HitTarget

Treasure_OpenFar:
    jml Treasure_Open

Treasure_TriggerTrapFar:
    jml Treasure_TriggerTrap

; Random_Next callable with JSL from any context: saves D, DB and P, sets D = $0300.
; Out: A = random byte.
Random_NextFar:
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
    jsr Random_Next
    plp
    plb
    pld
    rtl

; JSL form of Random_Below (D must already be $0300).
Random_BelowFar:
    jsr Random_Below
    rtl

; Random number below a limit: A * Random_Next / 256 through the hardware multiplier.
; In: A = limit (8-bit). Out: A = 0 .. limit-1.
Random_Below:
    sta f:WRMPYA
    jsr Random_Next
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    rts

; JSL form of Random_Next for callers that already run with D = $0300.
Random_NextLong:
    jsr Random_Next
    rtl

; Next byte of a lagged-Fibonacci generator: adds randomState[i] to randomState[i-1]
; (15 bytes, wrapping) and advances randomIndex. Uses z:$CC (D = $0300).
; Out: A = random byte. Preserves X, Y and P (other than A).
Random_Next:
    phx
    phy
    php
    sep #$10
    .i8
    ldx a:randomIndex
    lda a:randomState,x
    sta z:<rnByte
    dex
    bpl @addLaggedByte
    ldx #$0E
@addLaggedByte:
    lda a:randomState,x
    clc
    adc z:<rnByte
    sta a:randomState,x
    xba
    inc a:randomIndex
    .a8
    lda #$0F
    cmp a:randomIndex
    bne @done
    stz a:randomIndex
@done:
    xba
    plp
    ply
    plx
    rts

; Clears the combat work area $0380-$03FF and the battle message records, then seeds
; randomState with a 16-bit LFSR, retrying until every bit appears in some state byte.
; In: A (16-bit) = seed, 0 = use $7524. Far (JSL), entry Combat_InitWorkAreaEntry.
Combat_InitWorkArea:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    pha
    lda #$0300
    tcd
    lda #$0000
    ldx #$0000
    ldy #$0010
@clearWorkArea:
    sta a:combatEvents,x
    sta a:combatEvents+$20,x
    sta a:combatEvents+$40,x
    sta a:combatEvents+$60,x
    inx
    inx
    dey
    bne @clearWorkArea
    ldx #$FE00
    ldy #$0063
@clearMessages:
    sta a:$0000,x
    inx
    inx
    dey
    bne @clearMessages
    pla
    sta z:<riLfsr
    bne @storeSeed
    lda #$7524
@storeSeed:
    sta z:<riLfsr
@fillState:
    ldx #$03F1
    sep #$20
    .a8
    lda #$0F
    sta z:<riBytesLeft
@nextBit:
    rep #$20
    .a16
    lda z:<riLfsr
    and #$4001
    beq @shiftNoFeedback
    eor #$4001
    beq @shiftNoFeedback
    lda z:<riLfsr
    ora #$8000
    lsr a
    sta z:<riLfsr
    bra @testLowBit
@shiftNoFeedback:
    lda z:<riLfsr
    lsr a
    sta z:<riLfsr
@testLowBit:
    bit #$0001
    beq @nextBit
    lsr a
    sep #$20
    .a8
    sta a:$0000,x
    inx
    dec z:<riBytesLeft
    bne @nextBit
    sep #$20
    ldx #$03F1
    lda #$0F
    sta z:<riBytesLeft
    lda #$00
@orStateBytes:
    ora a:$0000,x
    inx
    dec z:<riBytesLeft
    bne @orStateBytes
    cmp #$FF
    bne @fillState
    stz a:randomIndex
    plp
    plb
    pld
    rtl

; JSL form of Combat_SetActorPair.
Combat_SetActorPairFar:
    jsr Combat_SetActorPair
    rtl

; Records two actors for the combat routines and sets D = $0300, DB = $7E.
; In: X = source actor (attacker / caster), Y = subject actor (any address, masked
; to $1FFF). Out: sourceActor/sourceSlot, subjectActor/subjectSlot set,
; X = subject, Y = source. A 8-bit, index 16-bit on return.
Combat_SetActorPair:
    rep #$30
    .a16
    .i16
    lda #$0300
    tcd
    txa
    and #$1FFF
    sta z:<sourceActor
    tya
    and #$1FFF
    sta z:<subjectActor
    sep #$20
    .a8
    lda z:<(sourceActor+1)
    lsr a
    sta z:<sourceSlot
    lda z:<(subjectActor+1)
    lsr a
    sta z:<subjectSlot
    lda #$7E
    pha
    plb
    ldx z:<subjectActor
    ldy z:<sourceActor
    rts

; JSL form of Combat_PlaySound.
Combat_PlaySoundFar:
    jsr Combat_PlaySound
    rtl

; Plays a sound effect: sound command 2 with operand A, $0F, 0 (JSL Sound_Command).
; In: A = sound effect number. Expects DB = $7E or $00.
Combat_PlaySound:
    sta a:soundOperands
    .a8
    lda #$02
    sta a:soundCommand
    lda #$0F
    sta a:soundOperands+1
    lda #$00
    sta a:soundOperands+2
    jsl Sound_Command
    rts

; Clamps the 24-bit value at numberWork to 9,999,999 ($98967F). A 8-bit in and out.
Gold_ClampWork:
    lda z:<(numberWork+2)
    .a8
    cmp #$98
    rep #$20
    .a16
    bcc @done
    beq @compareLow
    bcs @clampToMax
@compareLow:
    lda #$967F
    cmp z:<numberWork
    bcs @done
    lda #$967F
    sta z:<numberWork
    sep #$20
    .a8
    rts
@clampToMax:
    sep #$20
    lda #$98
    sta z:<(numberWork+2)
    rep #$20
    .a16
    lda #$967F
    sta z:<numberWork
@done:
    sep #$20
    .a8
    rts

; Adds to or subtracts from the party's gold. Far (JSL), entry Gold_AddOrSubtractEntry.
; In: A (16-bit) = amount, X = GOLD_SUBTRACT ($37) to subtract, anything else adds.
; Adding clamps at 9,999,999. Subtracting more than the party has leaves gold alone,
; sets event flag $0F to 1 and returns A = $FF.
Gold_AddOrSubtract:
    phd
    phb
    php
    rep #$10
    .i16
    sep #$20
    .a8
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    pha
    lda #$0300
    tcd
    pla
    cpx #GOLD_SUBTRACT
    beq @subtract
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
    plp
    plb
    pld
    rtl
@subtract:
    sta z:<gsAmount
    lda a:.loword(gold)
    sec
    sbc z:<gsAmount
    sta z:<gsNewGold
    sep #$20
    lda a:.loword(gold+2)
    sbc #$00
    bcs @storeGold
    lda #$01
    sta a:.loword(eventFlags+15)
    lda #$FF
    bra @done
@storeGold:
    sta a:.loword(gold+2)
    lda z:<gsNewGold
    sta a:.loword(gold)
    lda z:<(gsNewGold+1)
    sta a:.loword(gold+1)
@done:
    plp
    plb
    pld
    rtl

; Entered from Combat_UpdateActor when A = $FF: if no controller drives a character,
; gives character 0 to controller 0; then applies pending status (Combat_ApplyStatus)
; and Combat_DetectStatusChanges, and returns code 4 if refreshFlags were set.
Combat_UpdateActorStatusOnly:
    .a16
    lda #$0300
    tcd
    txa
    and #$1FFF
    sta z:<subjectActor
    tax
    sep #$20
    .a8
    xba
    lsr a
    sta z:<subjectSlot
    lda a:controllerCharMask
    bne @applyStatus
    lda a:controllerCharMask+1
    bne @applyStatus
    lda a:controllerCharMask+2
    bne @applyStatus
    lda #$81
    sta a:controllerCharMask
    lda #$01
    sta a:.loword(actors+Actor::controllerMask)
@applyStatus:
    jsl Combat_ApplyStatus
    jsr Combat_DetectStatusChanges
    lda a:.loword(actors+Actor::refreshFlags),x
    beq @return
    stz a:.loword(actors+Actor::refreshFlags),x
    tax
    lda #$04
@return:
    jmp Combat_UpdateActorReturn

; Per-frame combat update of one actor; returns one event for the caller to act on.
; In: X = actor (masked to $1FFF), A = $FF for the status-only path. Far (JSL).
; Does nothing while hitCooldown runs (clears pendingHits when it ends). Otherwise
; (Combat_UpdateActorFull) checks the trigger area, confusion, applies status, resolves
; weapon hits, ticks status timers, applies pending HP/MP changes and reactions.
; Out: A = 0 nothing; 1 show an HP/MP change (X = hpChangeKind, Y = hpChangeValue);
; 2 start a reaction (A high byte = reaction, or a fixed $xx02 code); 3 the party
; display changed (characters only); 4 refresh (X = old refreshFlags).
Combat_UpdateActor:
    phd
    phb
    php
    rep #$30
    .a16
    .i16
    and #$00FF
    cmp #$00FF
    beq Combat_UpdateActorStatusOnly
    lda #$0300
    tcd
    stz z:<effectPower
    txa
    and #$1FFF
    sta z:<subjectActor
    tax
    sep #$20
    .a8
    xba
    lsr a
    sta z:<subjectSlot
    lda a:.loword(actors+Actor::effectState),x
    cmp #$20
    bne @resetEffectCounter
    inc a:.loword(actors+508),x
    lda a:.loword(actors+508),x
    cmp #$40
    bne @checkCooldown
    stz a:.loword(actors+Actor::effectState),x
@resetEffectCounter:
    stz a:.loword(actors+508),x
@checkCooldown:
    lda a:.loword(actors+Actor::hitCooldown),x
    beq @noCooldown
    dec a:.loword(actors+Actor::hitCooldown),x
    bne @returnNothing
    stz a:.loword(actors+Actor::pendingHits),x
@returnNothing:
    lda #$00
    bra Combat_UpdateActorReturn
@noCooldown:
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$36
    beq Combat_UpdateActorFull

Combat_UpdateActorCheckKind:
    .a8
    bit #$02
    beq @checkWeaponHitter
    lda a:.loword(actors+Actor::effectState),x
    cmp #$40
    beq @clearKindBit1
    bit #$E0
    bne @checkWeaponHitter
@clearKindBit1:
    lda a:.loword(actors+Actor::kindFlags),x
    and #$FD
    sta a:.loword(actors+Actor::kindFlags),x
@returnReaction:
    rep #$20
    .a16
    lda #$0002
    bra Combat_UpdateActorReturn
@checkWeaponHitter:
    lda a:.loword(actors+Actor::weaponHitBy),x
    bmi @clearKindBit2
    asl a
    xba
    .a8
    lda #$00
    tay
    lda a:.loword(actors+Actor::typeId),y
    cmp #$EA
    bne @clearKindBit2
    lda a:.loword(actors+Actor::slotState),y
    beq @clearKindBit2
    bra @returnReaction
@clearKindBit2:
    lda a:.loword(actors+Actor::kindFlags),x
    and #$FB
    sta a:.loword(actors+Actor::kindFlags),x
    lda #$00

; Common exit of Combat_UpdateActor: restores P, DB, D and returns the code in A.
Combat_UpdateActorReturn:
    sep #$20
    .a8
    cmp #$00
    bne @returnCode
    plp
    plb
    pld
    rtl
@returnCode:
    plp
    plb
    pld
    rtl

Combat_UpdateActorFull:
    jsr Party_CheckLeftTriggerArea
    lda a:.loword(actors+Actor::status),x
    bpl @applyStatus
    jsr Party_ApplyConfusionControls
@applyStatus:
    jsl Combat_ApplyStatus
    jsl Combat_ResolvePendingHits
    jsr Combat_TickStatusTimers
    ldx z:<subjectActor
    jsl Combat_ApplyStatus
    jsr Combat_ApplyPendingChanges
    sep #$20
    .a8
    jsr Combat_SendStatusReaction
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$02
    beq @checkEffectState
    jmp Combat_UpdateActorCheckKind
@checkEffectState:
    lda a:.loword(actors+Actor::effectState),x
    cmp #$40
    beq @checkStatusChange
    bit #$E0
    beq @checkStatusChange
    jmp @checkPartyChange
@checkStatusChange:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    eor a:.loword(actors+Actor::statusSeen),x
    bit #$D760
    sep #$20
    .a8
    bne @checkStatusSeen
    lda a:.loword(actors+Actor::reaction),x
    bmi @checkHpChange
    rep #$20
    .a16
    lda a:.loword(actors+Actor::statusSeen),x
    ora a:.loword(actors+Actor::status),x
    bit #$C570
    sep #$20
    .a8
    beq @sendReaction
    lda #$FF
    sta a:.loword(actors+Actor::reaction),x
    bra @checkHpChange
@sendReaction:
    lda a:.loword(actors+Actor::reaction),x
    xba
    lda #$FF
    sta a:.loword(actors+Actor::reaction),x
    lda #$02
    jmp Combat_UpdateActorReturn
@checkHpChange:
    lda a:.loword(actors+Actor::hpChangeKind),x
    beq @checkStatusSeen
    lda #$00
    xba
    ldy a:.loword(actors+Actor::hpChangeValue),x
    lda a:.loword(actors+Actor::hpChangeKind),x
    stz a:.loword(actors+Actor::hpChangeKind),x
    tax
    lda #$01
    jmp Combat_UpdateActorReturn
@checkStatusSeen:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::statusSeen),x
    bit #$4560
    sep #$20
    .a8
    bne @detectChanges
    lda a:.loword(actors+Actor::combatFlags),x
    bit #$08
    beq @checkCombatBit0
    and #$F7
    sta a:.loword(actors+Actor::combatFlags),x
    lda a:.loword(actors+Actor::status+1),x
    rep #$20
    .a16
    bmi @returnKnockOut
    lda #$2B02
    jmp Combat_UpdateActorReturn
@returnKnockOut:
    lda #$2F02
    jmp Combat_UpdateActorReturn
@checkCombatBit0:
    lda a:.loword(actors+Actor::combatFlags),x
    .a8
    bit #$01
    beq @detectChanges
    and #$FE
    sta a:.loword(actors+Actor::combatFlags),x
    lda a:.loword(actors+Actor::status),x
    bit #$10
    beq @detectChanges
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$81
    rep #$20
    .a16
    beq @notCharacter
    lda #$0F02
    jmp Combat_UpdateActorReturn
@notCharacter:
    lda #$0A02
    jmp Combat_UpdateActorReturn
@detectChanges:
    jsr Combat_DetectStatusChanges
    lda a:.loword(actors+Actor::refreshFlags),x
    beq @checkPartyChange
    stz a:.loword(actors+Actor::refreshFlags),x
    tax
    .a8
    lda #$04
    jmp Combat_UpdateActorReturn
@checkPartyChange:
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @noPartyChange
    lda #$40
    trb z:<combatEvents
    beq @noPartyChange
    lda #$03
    bra @returnCode
@noPartyChange:
    lda #$00
@returnCode:
    jmp Combat_UpdateActorReturn

; Ticks the status timers of the subject actor. statusTickCounter counts frames; on
; every fourth frame the immobile, confusion, form, poison and buff timers tick and,
; for character 0, the two Mana Magic timers (Stats_EndManaSword when one runs out).
; In: X = subjectActor, D = $0300.
Combat_TickStatusTimers:
    dec a:.loword(actors+Actor::statusTickCounter),x
    bne @tickFlinch
    lda a:.loword(actors+Actor::status+1),x
    bpl @tickFlinch
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @tickFlinch
    .a8
    lda #$04
    ora a:.loword(actors+Actor::refreshFlags),x
    sta a:.loword(actors+Actor::refreshFlags),x
    lda #$F1
    sta a:.loword(actors+Actor::attackRecord),x
@tickFlinch:
    jsr Combat_TickFlinch
    lda a:.loword(actors+Actor::statusTickCounter),x
    and #$03
    bne @done
    jsr Combat_TickImmobileStatus
    jsr Combat_TickConfusionStatus
    jsr Combat_TickFormStatus
    jsr Combat_TickPoisonStatus
    jsr Combat_TickBuffTimers
    lda z:<subjectSlot
    bne @checkRecoveryMsg
    lda a:.loword(manaMagicTimerB)
    beq @tickTimerA
    dec a:.loword(manaMagicTimerB)
    bne @tickTimerA
    jsr Stats_EndManaSword
@tickTimerA:
    lda a:.loword(manaMagicTimerA)
    beq @checkRecoveryMsg
    dec a:.loword(manaMagicTimerA)
    bne @checkRecoveryMsg
    jsr Stats_EndManaSword
@checkRecoveryMsg:
    lda a:.loword(actors+Actor::combatFlags),x
    bit #$04
    beq @done
    and #$FB
    sta a:.loword(actors+Actor::combatFlags),x
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    sep #$20
    .a8
    beq @done
    jsl BattleMsg_QueueRecoveryFailed
    ldx z:<subjectActor
@done:
    rts

; Ends the Mana Sword: gives character 0 back manaSwordSavedWeapon, reselects its
; attack record, recalculates its stats and queues the "magic faded" message.
Stats_EndManaSword:
    lda a:.loword(manaSwordSavedWeapon)
    sta a:.loword(actors+Actor::weapon)
    jsl Combat_SelectAttackRecordFar
    lda a:.loword(actors+Actor::refreshFlags),x
    .a8
    ora #$04
    sta a:.loword(actors+Actor::refreshFlags),x
    jsl Stats_Recalculate
    jsl BattleMsg_QueueMagicFaded
    ldx z:<subjectActor
    rts

; Ticks flinchTimer while STATUS_FLINCH is set; when it runs out with HP 0 the actor is
; marked dead (status high byte $80) and characters get the knock-out reaction $2F.
; HP at 0 without a flinch: characters are knocked out the same way; others become dead,
; get REFRESH_STATUS, keep only the $8003 status bits and run Combat_OnHpZero.
Combat_TickFlinch:
    lda a:.loword(actors+Actor::status),x
    .a8
    bit #$03
    beq @noFlinch
    dec a:.loword(actors+Actor::flinchTimer),x
    bne @done
    lda a:.loword(actors+Actor::hpChangeKind),x
    beq @endFlinch
    inc a:.loword(actors+Actor::flinchTimer),x
    rts
@endFlinch:
    lda a:.loword(actors+Actor::status),x
    and #$FC
    sta a:.loword(actors+Actor::status),x
    ldy a:.loword(actors+Actor::hp),x
    bne @done
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @markDead
@knockOut:
    lda #$2F
    sta a:.loword(actors+Actor::reaction),x
    lda z:<combatEvents
    ora #$40
    sta z:<combatEvents
@markDead:
    lda #$80
    sta a:.loword(actors+Actor::status+1),x
@done:
    rts
@noFlinch:
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @notCharacter
    lda a:.loword(actors+Actor::status+1),x
    bmi @done
    ldy a:.loword(actors+Actor::hp),x
    beq @knockOut
    rts
@notCharacter:
    lda a:.loword(actors+Actor::status+1),x
    bmi @done
    ldy a:.loword(actors+Actor::hp),x
    bne @done
    lda #$80
    sta a:.loword(actors+Actor::status+1),x
    lda a:.loword(actors+Actor::refreshFlags),x
    ora #$02
    sta a:.loword(actors+Actor::refreshFlags),x
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(actors+Actor::statusApplied),x
    sta a:.loword(actors+Actor::statusSeen),x
    lda a:.loword(actors+Actor::status),x
    and #$8003
    sta a:.loword(actors+Actor::status),x
    jsr Combat_OnHpZero
    rts

; Ticks immobileTimer; clears status bits 2-6 when it runs out.
Combat_TickImmobileStatus:
    lda a:.loword(actors+Actor::status),x
    .a8
    bit #$7E
    beq @done
    dec a:.loword(actors+Actor::immobileTimer),x
    bne @done
    lda a:.loword(actors+Actor::status),x
    and #$83
    sta a:.loword(actors+Actor::status),x
@done:
    rts

; Ticks confusionTimer; clears STATUS_CONFUSED and STATUS_SPACED_OUT when it runs out.
Combat_TickConfusionStatus:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #$0180
    sep #$20
    .a8
    beq @done
    dec a:.loword(actors+Actor::confusionTimer),x
    bne @done
    rep #$20
    .a16
    and #$FE7F
    sta a:.loword(actors+Actor::status),x
    sep #$20
    .a8
@done:
    rts

; Ticks formTimer; clears STATUS_TRANSFORMED and STATUS_MOOGLE when it runs out.
Combat_TickFormStatus:
    lda a:.loword(actors+Actor::status+1),x
    .a8
    bit #$18
    beq @done
    dec a:.loword(actors+Actor::formTimer),x
    bne @done
    and #$E7
    sta a:.loword(actors+Actor::status+1),x
@done:
    rts

; Ticks poisonTimer for STATUS_POISONED / STATUS_ENGULFED: each tick takes 1 HP (not
; below 1), plays sound $39 and sets combatEvents bit 6; clears both at the end.
Combat_TickPoisonStatus:
    lda a:.loword(actors+Actor::status+1),x
    .a8
    bit #$60
    beq @done
    dec a:.loword(actors+Actor::poisonTimer),x
    beq @cure
    lda z:<combatEvents
    ora #$40
    sta z:<combatEvents
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hp),x
    beq @cure
    dec a
    beq @cure
    sta a:.loword(actors+Actor::hp),x
    sep #$20
    .a8
    lda #$39
    jsr Combat_PlaySound
@done:
    rts
@cure:
    sep #$20
    lda a:.loword(actors+Actor::status+1),x
    and #$9F
    sta a:.loword(actors+Actor::status+1),x
    rts

; Ticks the four buff timers (defence, evade, hit, attack) and clears the matching
; BUFF pair when one runs out; queues "magic faded" when the last buff ends.
Combat_TickBuffTimers:
    lda a:.loword(actors+Actor::buffs),x
    php
    .a8
    bit #$03
    beq @tickEvade
    dec a:.loword(actors+Actor::defenseBuffTimer),x
    bne @tickEvade
    and #$FC
    sta a:.loword(actors+Actor::buffs),x
@tickEvade:
    bit #$0C
    beq @tickHit
    dec a:.loword(actors+Actor::evadeBuffTimer),x
    bne @tickHit
    and #$F3
    sta a:.loword(actors+Actor::buffs),x
@tickHit:
    bit #$30
    beq @tickAttack
    dec a:.loword(actors+Actor::hitBuffTimer),x
    bne @tickAttack
    and #$CF
    sta a:.loword(actors+Actor::buffs),x
@tickAttack:
    bit #$C0
    beq @checkAllFaded
    dec a:.loword(actors+Actor::attackBuffTimer),x
    bne @checkAllFaded
    and #$3F
    sta a:.loword(actors+Actor::buffs),x
@checkAllFaded:
    plp
    beq @done
    lda a:.loword(actors+Actor::buffs),x
    bne @done
    jsl BattleMsg_QueueMagicFaded
    ldx z:<subjectActor
@done:
    rts

; If the subject has COMBAT_FLAG_WATCH_POSITION: when it is more than 12 pixels from
; the point stored by Party_SaveTriggerPosition, clears event flag 3 and the flag.
; In: X = subjectActor, subjectSlot = controller index.
Party_CheckLeftTriggerArea:
    lda a:.loword(actors+Actor::combatFlags),x
    .a8
    bit #COMBAT_FLAG_WATCH_POSITION
    beq @done
    lda #$00
    xba
    lda z:<subjectSlot
    asl a
    asl a
    tay
    rep #$20
    .a16
    lda a:.loword(triggerPositions),y
    clc
    adc #$000C
    sta z:<taRight
    sec
    sbc #$0018
    sta z:<taLeft
    lda a:.loword(triggerPositions+2),y
    clc
    adc #$000C
    sta z:<taBottom
    sec
    sbc #$0018
    sta z:<taTop
    lda a:.loword(actors+Actor::xPos),x
    cmp z:<taRight
    bcs @leftArea
    cmp z:<taLeft
    bcc @leftArea
    lda a:.loword(actors+Actor::yPos),x
    cmp z:<taBottom
    bcs @leftArea
    cmp z:<taTop
    bcc @leftArea
    bra @restoreActor
@leftArea:
    sep #$20
    .a8
    stz a:.loword(eventFlags+3)
    lda a:.loword(actors+Actor::combatFlags),x
    and #$FF ^ COMBAT_FLAG_WATCH_POSITION
    sta a:.loword(actors+Actor::combatFlags),x
@restoreActor:
    sep #$20
    ldx z:<subjectActor
@done:
    rts

; For the controller whose controllerCharMask has bit 7 (the one that triggered the
; event), sets COMBAT_FLAG_WATCH_POSITION on its character and stores the character's
; position in triggerPositions. Far (JSL); called by the event VM.
Party_SaveTriggerPosition:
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
    xba
    lda a:controllerCharMask
    bmi @foundTrigger
    lda a:controllerCharMask+1
    bmi @foundTrigger
    lda a:controllerCharMask+2
    bmi @foundTrigger
    jmp @done
@foundTrigger:
    and #$0F
    dec a
    cmp #$03
    bne @storeController
    dec a
@storeController:
    sta z:<tpController
    asl a
    xba
    tax
    xba
    lda a:.loword(actors+Actor::combatFlags),x
    ora #COMBAT_FLAG_WATCH_POSITION
    sta a:.loword(actors+Actor::combatFlags),x
    lda z:<tpController
    asl a
    asl a
    tay
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),x
    sta a:.loword(triggerPositions),y
    lda a:.loword(actors+Actor::yPos),x
    sta a:.loword(triggerPositions+2),y
@done:
    plp
    plb
    pld
    rtl

; Handles refreshFlags and compares status with statusSeen: recalculates stats when
; REFRESH_TYPE or REFRESH_STATS is set; on REFRESH_STATUS marks kindFlags bits 1 / 3
; for newly set $4160 / $5760 statuses (sent to the AI by Combat_SendStatusReaction).
; Out: Y = changed status bits (0 when nothing to do).
Combat_DetectStatusChanges:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::refreshFlags),x
    bit #$05
    beq @checkStatusRefresh
    stz a:.loword(actors+Actor::saberHits),x
    jsl Stats_Recalculate
@checkStatusRefresh:
    lda a:.loword(actors+Actor::refreshFlags),x
    bit #$02
    beq @noChange
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$40
    bne @noChange
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    eor a:.loword(actors+Actor::statusSeen),x
    tay
    bpl @markNewBits
    lda a:.loword(actors+Actor::refreshFlags),x
    bpl @markNewBits
    lda a:.loword(actors+Actor::combatFlags),x
    ora #$0008
    sta a:.loword(actors+Actor::combatFlags),x
@markNewBits:
    tya
    and a:.loword(actors+Actor::status),x
    sta z:<dsNewBits
    bit #$4160
    beq @checkController
    lda a:.loword(actors+Actor::kindFlags),x
    ora #$0002
    sta a:.loword(actors+Actor::kindFlags),x
@checkController:
    lda a:.loword(actors+Actor::controllerMask),x
    bit #$000F
    bne @controlled
    lda z:<dsNewBits
    bit #$5760
    beq @saveStatusSeen
    sep #$20
    .a8
    lda a:.loword(actors+Actor::kindFlags),x
    ora #$08
    sta a:.loword(actors+Actor::kindFlags),x
    bra @saveStatusSeen
@controlled:
    lda z:<dsNewBits
    .a16
    bit #$4160
    beq @saveStatusSeen
    sep #$20
    .a8
    lda a:.loword(actors+Actor::kindFlags),x
    ora #$08
    sta a:.loword(actors+Actor::kindFlags),x
@saveStatusSeen:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    sta a:.loword(actors+Actor::statusSeen),x
    sep #$20
    .a8
    rts
@noChange:
    sep #$20
    .i16
    ldy #$0000
    rts

; If kindFlags bit 3 is set, clears it and calls the AI reaction (Ai_CallReactionFar,
; C1:0024) with A = 1 for characters, 2 for others.
Combat_SendStatusReaction:
    lda a:.loword(actors+Actor::kindFlags),x
    .a8
    bit #$08
    beq @done
    and #$F7
    sta a:.loword(actors+Actor::kindFlags),x
    lda a:.loword(actors+Actor::kindFlags),x
    php
    lda #$01
    plp
    bmi @callReaction
    inc a
@callReaction:
    jsl Ai_CallReactionFar
    ldx z:<subjectActor
@done:
    sep #$20
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; JSL form of Party_ApplyConfusionControls.
Party_ApplyConfusionControlsFar:
    jsr Party_ApplyConfusionControls
    rtl

; Copies the three per-controller bytes at 7E:CC6D to $00EE-$00F0 and flips bits 0-1
; of the byte of each controller whose character is STATUS_CONFUSED.
Party_ApplyConfusionControls:
    lda a:.loword(controllerConfigCopy)
    sta a:controllerConfig
    lda a:.loword(controllerConfigCopy+1)
    sta a:controllerConfig+1
    lda a:.loword(controllerConfigCopy+2)
    sta a:controllerConfig+2
    stz z:<cfActor
    .a8
    lda #$04
    sta z:<(cfActor+1)
    lda #$00
    xba
@nextCharacter:
    ldy z:<cfActor
    lda a:.loword(actors+Actor::status),y
    bpl @skip
    lda a:.loword(actors+Actor::controllerMask),y
    beq @skip
    dec a
    cmp #$03
    bne @flipControls
    dec a
@flipControls:
    tay
    lda a:controllerConfig,y
    eor #$03
    sta a:controllerConfig,y
@skip:
    dec z:<(cfActor+1)
    dec z:<(cfActor+1)
    bpl @nextCharacter
    rts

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

; Called when a spell lands. In: X = caster, Y = target. Clears both hitCooldowns.
; An ACTOR_KIND_ORB_OR_CHEST target stores the caster's spellId in its level byte and
; runs C1:8000 with its entity id (field $3E & $FFF). A Mana Magic spell ($20, $23) with
; both Mana Magic timers running gives character 0 the Mana Sword (WEAPON_MANA_SWORD).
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
    bit #$10
    beq @checkManaMagic
    lda a:.loword(actors+Actor::spellId),x
    sta a:.loword(actors+Actor::level),y
    rep #$20
    .a16
    lda a:.loword(actors+62),y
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
; (capped 999) to HP, pendingDamage (999) to the barrier or HP, pendingMpGain (99),
; pendingMpLoss (99). Sets hpChangeKind / hpChangeValue and queues the reaction.
; Skipped while a reaction or an hpChangeKind is pending, the actor is dead, or field $60 has $E0 bits.
Combat_ApplyPendingChanges:
    lda a:.loword(actors+Actor::reaction),x
    bpl @done
    lda a:.loword(actors+Actor::hpChangeKind),x
    bne @done
    lda a:.loword(actors+Actor::effectState),x
    .a8
    bit #$E0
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
    lda #$02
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

; Kills a monster outright: clears the battle message state, runs Monster_HandleDefeat,
; clears combatEvents bit 7 and the pendingHits of the three characters.
; In: X = attacker, Y = monster (passed to Combat_SetActorPair). Far (JSL).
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
    and #$7F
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

; Called when HP has reached 0: clears the buffs and combat flags, removes the slot from
; every target list (Combat_ForgetSlot). Non-bosses go to Monster_HandleDefeat; a boss
; sets combatEvents bit 7, clears the characters' statuses except $8200, becomes
; STATUS_DEAD and resets the battle state (Combat_ClearTransientState).
Combat_OnHpZero:
    sep #$20
    .a8
    stz a:.loword(actors+Actor::combatFlags),x
    stz a:.loword(actors+Actor::buffs),x
    jsr Combat_ForgetSlot
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$40
    beq Monster_HandleDefeat
    lda z:<combatEvents
    ora #$80
    sta z:<combatEvents
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status)
    and #$8200
    sta a:.loword(actors+Actor::status)
    lda a:.loword(actors+$200+Actor::status)
    and #$8200
    sta a:.loword(actors+$200+Actor::status)
    lda a:.loword(actors+$400+Actor::status)
    and #$8200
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
    bit #$C1
    bne @done
    lda #$80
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
    ora #$07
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

; Removes subjectSlot from aiTargetA / aiTargetB / lastHitBy of the records of slots 0-5.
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
    lda #$FF
    sta a:.loword(actors+Actor::aiTargetA),y
@checkTargetB:
    lda z:<subjectSlot
    cmp a:.loword(actors+Actor::aiTargetB),y
    bne @checkLastHit
    lda #$FF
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

; Weapon experience for a kill: (9 - killer's weaponLevel), halved when the monster's
; level is below the killer's, goes to the killer, half of it to the other two
; characters (weaponHitBy of the monster tells which two).
; In: X = monster, Y = killer.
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
    bpl @checkKiller
    rts
@checkKiller:
    bne @killerNotSlot0
    jsr Stats_AddWeaponExp
    lsr z:<awGain
    .i16
    ldy #$0200
    jsr Stats_AddWeaponExp
    ldy #$0400
    jsr Stats_AddWeaponExp
    rts
@killerNotSlot0:
    cmp #$02
    beq @killerSlot2
    jsr Stats_AddWeaponExp
    lsr z:<awGain
    ldy #$0000
    jsr Stats_AddWeaponExp
    ldy #$0400
    jsr Stats_AddWeaponExp
    rts
@killerSlot2:
    jsr Stats_AddWeaponExp
    lsr z:<awGain
    ldy #$0000
    jsr Stats_AddWeaponExp
    ldy #$0200
    jsr Stats_AddWeaponExp
    rts

Stats_SkillExpPerLevel:
    .byte $63, $63, $63, $63, $63, $63, $63, $63, $63, $63, $63

; Adds dA6 weapon experience to character Y for its weapon type, if active and alive.
; At the level cap (7E:CFB0 + type, + 1) nothing is added. Reaching 99 raises the level
; nibble (up to 8), recalculates stats, queues "Weapon Skill up" and plays sound $CE.
Stats_AddWeaponExp:
    lda a:.loword(actors+Actor::slotState),y
    .a8
    cmp #$01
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

; Stores dD0 as the weapon experience of the weapon type of character dCC.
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

; Adds the monster's exp to every active, living character (clamped to 9,999,999) and
; raises the level while exp >= expNext (level 99 at most): stats, full HP, message
; "reaches Lv", sound $AF, combatEvents bit 6.
Stats_AwardPartyExp:
    .a8
    lda #$04
    sta z:<(sourceActor+1)
@nextCharacter:
    ldx z:<sourceActor
    lda a:.loword(actors+Actor::slotState),x
    cmp #$01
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
    ora #$40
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
Stats_Recalculate:
    phd
    phb
    php
    jsr Stats_SelectActor
    jsr Stats_ClassifyActor
    lda a:.loword(actors+Actor::kindFlags),x
    .a8
    bit #$20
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
    bit #$30
    beq @markStats
    jmp Stats_RecalculateDone
@markStats:
    lda a:.loword(actors+Actor::refreshFlags),x
    ora #REFRESH_STATS
    sta a:.loword(actors+Actor::refreshFlags),x

Stats_RecalculateMonsterBody:
    lda a:.loword(actors+Actor::kindFlags),x
    .a8
    bit #$40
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
    ora #$12
    sta a:.loword(actors+Actor::statusProtect+1),x
    jsr Stats_ClampDerived
    plp
    plb
    pld
    rtl

; Loads an attack record (D0:BDC1, 7 bytes) as the actor's attack: species, hit, attack
; + strength, status, status chance; attackLevel and weaponLevel from weaponLevels.
; In: A = record, X = actor. Far (JSL), entry Stats_LoadAttackRecordEntry.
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

Stats_ApplyAttackRecord:
    jsr Stats_ClassifyActor
    jsr Stats_ReloadMonsterRecord
    jsr Stats_SetEquipPointers
    jsr Stats_ClampAttributes
    jsr Stats_ApplyMonsterElements
    lda a:.loword(actors+Actor::statusProtect+1),x
    .a8
    ora #$12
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

; Loads the character level row: hpMax, mpMax, the five attributes (D0:4210 + (type -
; $80) * $318 + level * 8) and expNext (D0:4B58 + level * 3). A character no controller
; drives gets the 2-bit bonuses of Stats_AllyAttributeBonus[7E:CC7A + slot] on
; strength, agility and constitution.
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
    sta z:<clTemp
    lda #$0000
@multiplyRow:
    dey
    bmi @haveRowOffset
    clc
    adc z:<clTemp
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
    sta z:<clTemp
    lda a:controllerCharMask
    and #$0F
    cmp z:<clTemp
    beq @done
    lda a:controllerCharMask+1
    and #$0F
    cmp z:<clTemp
    beq @done
    lda a:controllerCharMask+2
    and #$0F
    cmp z:<clTemp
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
    sta z:<clTemp
    lda #$03
    sta z:<clAttributesLeft
    ldx z:<statsActor
@nextAttribute:
    lda z:<clTemp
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
    lsr z:<clTemp
    lsr z:<clTemp
    inx
    dec z:<clAttributesLeft
    bne @nextAttribute
    ldx z:<statsActor
    rts

Stats_AllyAttributeBonus:
    .byte $35, $04, $04, $17, $32, $00, $00, $23, $32, $00, $00, $23, $35, $04, $04, $17

; Copies the combat fields of the monster record (D0:1C00, 29 bytes) of baseType, or of
; typeId while STATUS_TRANSFORMED: attributes, evade, defences, absorbFlags,
; baseElements, spellPower, statusProtect, weapon / weaponAlt, combatFlags bit 1.
Stats_ReloadMonsterRecord:
    lda a:.loword(actors+Actor::combatFlags),x
    .a8
    and #$FD
    sta a:.loword(actors+Actor::combatFlags),x
    lda a:.loword(actors+Actor::status+1),x
    bit #$08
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
