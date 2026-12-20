; module_b/module_b_c03800.s
; C0:3800-C0:47DD
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Random_NextEntry, Spell_BeginCastEntry, Spell_HandleOrbOrManaMagicEntry
.export Party_ResetCombatStateEntry, Treasure_TriggerTrapEntry, BattleMsg_QueueAttackNameEntry
.export Item_ApplyEffectEntry, Combat_UpdateActorEntry, Party_InitNewGameEntry, sub_C0381B
.export Stats_RecalculateEntry, Character_InitEntry, Stats_RecalculateMonsterEntry
.export Stats_InitActorEntry, sub_C0382A, Combat_InitWorkAreaEntry, Spell_HitTargetEntry
.export Gold_AddOrSubtractEntry, Party_ReequipWeaponsEntry, BattleMsg_UpdateEntry
.export Combat_ClearTransientStateEntry, Stats_SkillExpPercentEntry, Treasure_OpenEntry, sub_C03851
.export Stats_LoadAttackRecordEntry, Combat_KillMonsterEntry, Party_SaveTriggerPositionEntry
.export Random_BelowFar, Random_NextLong, Random_Next, Combat_SetActorPairFar, Combat_PlaySoundFar
.export Gold_AddOrSubtract, Party_ApplyConfusionControlsFar, Spell_CheckMpCost, Stats_SelectActor
.export Stats_Recalculate, Stats_RecalculateMonster, Stats_LoadCharacterLevel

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

sub_C0381B:
    jmp Combat_NoOp

Stats_RecalculateEntry:
    jmp Stats_Recalculate

Character_InitEntry:
    jmp Character_Init

Stats_RecalculateMonsterEntry:
    jmp Stats_RecalculateMonster

Stats_InitActorEntry:
    jmp Stats_InitActor

sub_C0382A:
    jmp Combat_NoOp

Combat_InitWorkAreaEntry:
    jmp Combat_InitWorkArea

sub_C03830:
    jmp Combat_NoOp

sub_C03833:
    jmp Combat_NoOp

sub_C03836:
    jmp Combat_NoOp

sub_C03839:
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

sub_C03851:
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
    sta z:<ram_7E03CC
    dex
    bpl @addLaggedByte
    ldx #$0E
@addLaggedByte:
    lda a:randomState,x
    clc
    adc z:<ram_7E03CC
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
    sta a:battleMsgDelay,x
    sta a:weaponRecordPtr,x
    sta a:ram_7E03E0,x
    inx
    inx
    dey
    bne @clearWorkArea
    ldx #$FE00
    ldy #$0063
@clearMessages:
    sta a:ram_7E0000,x
    inx
    inx
    dey
    bne @clearMessages
    pla
    sta z:<ram_7E03B4
    bne @loc_C03908
    lda #$7524
@loc_C03908:
    sta z:<ram_7E03B4
@fillState:
    ldx #$03F1
    sep #$20
    .a8
    lda #$0F
    sta z:<ram_7E03B2
@nextBit:
    rep #$20
    .a16
    lda z:<ram_7E03B4
    and #$4001
    beq @loc_C0392B
    eor #$4001
    beq @loc_C0392B
    lda z:<ram_7E03B4
    ora #$8000
    lsr a
    sta z:<ram_7E03B4
    bra @loc_C03930
@loc_C0392B:
    lda z:<ram_7E03B4
    lsr a
    sta z:<ram_7E03B4
@loc_C03930:
    bit #$0001
    beq @nextBit
    lsr a
    sep #$20
    .a8
    sta a:ram_7E0000,x
    inx
    dec z:<ram_7E03B2
    bne @nextBit
    sep #$20
    ldx #$03F1
    lda #$0F
    sta z:<ram_7E03B2
    lda #$00
@orStateBytes:
    ora a:ram_7E0000,x
    inx
    dec z:<ram_7E03B2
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

; Clamps the 24-bit value at goldWork to 9,999,999 ($98967F). A 8-bit in and out.
Gold_ClampWork:
    lda z:<(goldWork+2)
    .a8
    cmp #$98
    rep #$20
    .a16
    bcc @done
    beq @loc_C039B0
    bcs @clampToMax
@loc_C039B0:
    lda #$967F
    cmp z:<goldWork
    bcs @done
    lda #$967F
    sta z:<goldWork
    sep #$20
    .a8
    rts
@clampToMax:
    sep #$20
    lda #$98
    sta z:<(goldWork+2)
    rep #$20
    .a16
    lda #$967F
    sta z:<goldWork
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
    sta z:<goldWork
    sep #$20
    .a8
    lda #$00
    adc a:.loword(gold+2)
    sta z:<(goldWork+2)
    jsr Gold_ClampWork
    rep #$20
    .a16
    lda z:<goldWork
    sta a:.loword(gold)
    sep #$20
    .a8
    lda z:<(goldWork+2)
    sta a:.loword(gold+2)
    plp
    plb
    pld
    rtl
@subtract:
    sta z:<ram_7E03AE
    lda a:.loword(gold)
    sec
    sbc z:<ram_7E03AE
    sta z:<ram_7E03A6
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
    lda z:<ram_7E03A6
    sta a:.loword(gold)
    lda z:<ram_7E03A7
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
    beq @loc_C03A76
    stz a:.loword(actors+Actor::refreshFlags),x
    tax
    lda #$04
@loc_C03A76:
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
    bne @loc_C03AAD
    inc a:.loword(actors+508),x
    lda a:.loword(actors+508),x
    cmp #$40
    bne @checkCooldown
    stz a:.loword(actors+Actor::effectState),x
@loc_C03AAD:
    stz a:.loword(actors+508),x
@checkCooldown:
    lda a:.loword(actors+Actor::hitCooldown),x
    beq @loc_C03AC1
    dec a:.loword(actors+Actor::hitCooldown),x
    bne @loc_C03ABD
    stz a:.loword(actors+Actor::pendingHits),x
@loc_C03ABD:
    lda #$00
    bra Combat_UpdateActorReturn
@loc_C03AC1:
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$36
    beq Combat_UpdateActorFull

loc_C03AC8:
    .a8
    bit #$02
    beq @loc_C03AE6
    lda a:.loword(actors+Actor::effectState),x
    cmp #$40
    beq @loc_C03AD7
    bit #$E0
    bne @loc_C03AE6
@loc_C03AD7:
    lda a:.loword(actors+Actor::kindFlags),x
    and #$FD
    sta a:.loword(actors+Actor::kindFlags),x
@loc_C03ADF:
    rep #$20
    .a16
    lda #$0002
    bra Combat_UpdateActorReturn
@loc_C03AE6:
    lda a:.loword(actors+Actor::weaponHitBy),x
    bmi @loc_C03AFE
    asl a
    xba
    .a8
    lda #$00
    tay
    lda a:.loword(actors+Actor::typeId),y
    cmp #$EA
    bne @loc_C03AFE
    lda a:.loword(actors+Actor::slotState),y
    beq @loc_C03AFE
    bra @loc_C03ADF
@loc_C03AFE:
    lda a:.loword(actors+Actor::kindFlags),x
    and #$FB
    sta a:.loword(actors+Actor::kindFlags),x
    lda #$00

; Common exit of Combat_UpdateActor: restores P, DB, D and returns the code in A.
Combat_UpdateActorReturn:
    sep #$20
    .a8
    cmp #$00
    bne @loc_C03B12
    plp
    plb
    pld
    rtl
@loc_C03B12:
    plp
    plb
    pld
    rtl

Combat_UpdateActorFull:
    jsr Party_CheckLeftTriggerArea
    lda a:.loword(actors+Actor::status),x
    bpl @loc_C03B21
    jsr Party_ApplyConfusionControls
@loc_C03B21:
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
    beq @loc_C03B44
    jmp loc_C03AC8
@loc_C03B44:
    lda a:.loword(actors+Actor::effectState),x
    cmp #$40
    beq @loc_C03B52
    bit #$E0
    beq @loc_C03B52
    jmp @loc_C03C05
@loc_C03B52:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    eor a:.loword(actors+Actor::statusSeen),x
    bit #$D760
    sep #$20
    .a8
    bne @loc_C03BA1
    lda a:.loword(actors+Actor::reaction),x
    bmi @loc_C03B8A
    rep #$20
    .a16
    lda a:.loword(actors+Actor::statusSeen),x
    ora a:.loword(actors+Actor::status),x
    bit #$C570
    sep #$20
    .a8
    beq @loc_C03B7C
    lda #$FF
    sta a:.loword(actors+Actor::reaction),x
    bra @loc_C03B8A
@loc_C03B7C:
    lda a:.loword(actors+Actor::reaction),x
    xba
    lda #$FF
    sta a:.loword(actors+Actor::reaction),x
    lda #$02
    jmp Combat_UpdateActorReturn
@loc_C03B8A:
    lda a:.loword(actors+Actor::hpChangeKind),x
    beq @loc_C03BA1
    lda #$00
    xba
    ldy a:.loword(actors+Actor::hpChangeValue),x
    lda a:.loword(actors+Actor::hpChangeKind),x
    stz a:.loword(actors+Actor::hpChangeKind),x
    tax
    lda #$01
    jmp Combat_UpdateActorReturn
@loc_C03BA1:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::statusSeen),x
    bit #$4560
    sep #$20
    .a8
    bne @loc_C03BF4
    lda a:.loword(actors+Actor::combatFlags),x
    bit #$08
    beq @loc_C03BCC
    and #$F7
    sta a:.loword(actors+Actor::combatFlags),x
    lda a:.loword(actors+Actor::status+1),x
    rep #$20
    .a16
    bmi @loc_C03BC6
    lda #$2B02
    jmp Combat_UpdateActorReturn
@loc_C03BC6:
    lda #$2F02
    jmp Combat_UpdateActorReturn
@loc_C03BCC:
    lda a:.loword(actors+Actor::combatFlags),x
    .a8
    bit #$01
    beq @loc_C03BF4
    and #$FE
    sta a:.loword(actors+Actor::combatFlags),x
    lda a:.loword(actors+Actor::status),x
    bit #$10
    beq @loc_C03BF4
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$81
    rep #$20
    .a16
    beq @loc_C03BEE
    lda #$0F02
    jmp Combat_UpdateActorReturn
@loc_C03BEE:
    lda #$0A02
    jmp Combat_UpdateActorReturn
@loc_C03BF4:
    jsr Combat_DetectStatusChanges
    lda a:.loword(actors+Actor::refreshFlags),x
    beq @loc_C03C05
    stz a:.loword(actors+Actor::refreshFlags),x
    tax
    .a8
    lda #$04
    jmp Combat_UpdateActorReturn
@loc_C03C05:
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @loc_C03C14
    lda #$40
    trb z:<combatEvents
    beq @loc_C03C14
    lda #$03
    bra @loc_C03C16
@loc_C03C14:
    lda #$00
@loc_C03C16:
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
    bne @loc_C03C6C
    lda a:.loword(manaMagicTimerB)
    beq @loc_C03C5F
    dec a:.loword(manaMagicTimerB)
    bne @loc_C03C5F
    jsr Stats_EndManaSword
@loc_C03C5F:
    lda a:.loword(manaMagicTimerA)
    beq @loc_C03C6C
    dec a:.loword(manaMagicTimerA)
    bne @loc_C03C6C
    jsr Stats_EndManaSword
@loc_C03C6C:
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
    beq @loc_C03CDD
    dec a:.loword(actors+Actor::flinchTimer),x
    bne @done
    lda a:.loword(actors+Actor::hpChangeKind),x
    beq @loc_C03CBA
    inc a:.loword(actors+Actor::flinchTimer),x
    rts
@loc_C03CBA:
    lda a:.loword(actors+Actor::status),x
    and #$FC
    sta a:.loword(actors+Actor::status),x
    ldy a:.loword(actors+Actor::hp),x
    bne @done
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @loc_C03CD7
@knockOut:
    lda #$2F
    sta a:.loword(actors+Actor::reaction),x
    lda z:<combatEvents
    ora #$40
    sta z:<combatEvents
@loc_C03CD7:
    lda #$80
    sta a:.loword(actors+Actor::status+1),x
@done:
    rts
@loc_C03CDD:
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @loc_C03CED
    lda a:.loword(actors+Actor::status+1),x
    bmi @done
    ldy a:.loword(actors+Actor::hp),x
    beq @knockOut
    rts
@loc_C03CED:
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
    beq @loc_C03D30
    dec a:.loword(actors+Actor::immobileTimer),x
    bne @loc_C03D30
    lda a:.loword(actors+Actor::status),x
    and #$83
    sta a:.loword(actors+Actor::status),x
@loc_C03D30:
    rts

; Ticks confusionTimer; clears STATUS_CONFUSED and STATUS_SPACED_OUT when it runs out.
Combat_TickConfusionStatus:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #$0180
    sep #$20
    .a8
    beq @loc_C03D4C
    dec a:.loword(actors+Actor::confusionTimer),x
    bne @loc_C03D4C
    rep #$20
    .a16
    and #$FE7F
    sta a:.loword(actors+Actor::status),x
    sep #$20
    .a8
@loc_C03D4C:
    rts

; Ticks formTimer; clears STATUS_TRANSFORMED and STATUS_MOOGLE when it runs out.
Combat_TickFormStatus:
    lda a:.loword(actors+Actor::status+1),x
    .a8
    bit #$18
    beq @loc_C03D5E
    dec a:.loword(actors+Actor::formTimer),x
    bne @loc_C03D5E
    and #$E7
    sta a:.loword(actors+Actor::status+1),x
@loc_C03D5E:
    rts

; Ticks poisonTimer for STATUS_POISONED / STATUS_ENGULFED: each tick takes 1 HP (not
; below 1), plays sound $39 and sets combatEvents bit 6; clears both at the end.
Combat_TickPoisonStatus:
    lda a:.loword(actors+Actor::status+1),x
    .a8
    bit #$60
    beq @loc_C03D85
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
@loc_C03D85:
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
    beq @loc_C03DA3
    dec a:.loword(actors+Actor::defenseBuffTimer),x
    bne @loc_C03DA3
    and #$FC
    sta a:.loword(actors+Actor::buffs),x
@loc_C03DA3:
    bit #$0C
    beq @loc_C03DB1
    dec a:.loword(actors+Actor::evadeBuffTimer),x
    bne @loc_C03DB1
    and #$F3
    sta a:.loword(actors+Actor::buffs),x
@loc_C03DB1:
    bit #$30
    beq @loc_C03DBF
    dec a:.loword(actors+Actor::hitBuffTimer),x
    bne @loc_C03DBF
    and #$CF
    sta a:.loword(actors+Actor::buffs),x
@loc_C03DBF:
    bit #$C0
    beq @loc_C03DCD
    dec a:.loword(actors+Actor::attackBuffTimer),x
    bne @loc_C03DCD
    and #$3F
    sta a:.loword(actors+Actor::buffs),x
@loc_C03DCD:
    plp
    beq @loc_C03DDB
    lda a:.loword(actors+Actor::buffs),x
    bne @loc_C03DDB
    jsl BattleMsg_QueueMagicFaded
    ldx z:<subjectActor
@loc_C03DDB:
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
    sta z:<ram_7E03A4
    sec
    sbc #$0018
    sta z:<ram_7E03A6
    lda a:.loword(triggerPositions+2),y
    clc
    adc #$000C
    sta z:<ram_7E03A8
    sec
    sbc #$0018
    sta z:<ram_7E03AA
    lda a:.loword(actors+Actor::xPos),x
    cmp z:<ram_7E03A4
    bcs @leftArea
    cmp z:<ram_7E03A6
    bcc @leftArea
    lda a:.loword(actors+Actor::yPos),x
    cmp z:<ram_7E03A8
    bcs @leftArea
    cmp z:<ram_7E03AA
    bcc @leftArea
    bra @loc_C03E30
@leftArea:
    sep #$20
    .a8
    stz a:.loword(eventFlags+3)
    lda a:.loword(actors+Actor::combatFlags),x
    and #$FF ^ COMBAT_FLAG_WATCH_POSITION
    sta a:.loword(actors+Actor::combatFlags),x
@loc_C03E30:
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
    bmi @loc_C03E53
    lda a:controllerCharMask+1
    bmi @loc_C03E53
    lda a:controllerCharMask+2
    bmi @loc_C03E53
    jmp @done
@loc_C03E53:
    and #$0F
    dec a
    cmp #$03
    bne @loc_C03E5B
    dec a
@loc_C03E5B:
    sta z:<ram_7E03A4
    asl a
    xba
    tax
    xba
    lda a:.loword(actors+Actor::combatFlags),x
    ora #COMBAT_FLAG_WATCH_POSITION
    sta a:.loword(actors+Actor::combatFlags),x
    lda z:<ram_7E03A4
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
    beq @loc_C03E90
    stz a:.loword(actors+Actor::saberHits),x
    jsl Stats_Recalculate
@loc_C03E90:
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
    bpl @loc_C03EB7
    lda a:.loword(actors+Actor::refreshFlags),x
    bpl @loc_C03EB7
    lda a:.loword(actors+Actor::combatFlags),x
    ora #$0008
    sta a:.loword(actors+Actor::combatFlags),x
@loc_C03EB7:
    tya
    and a:.loword(actors+Actor::status),x
    sta z:<ram_7E03AC
    bit #$4160
    beq @loc_C03ECB
    lda a:.loword(actors+Actor::kindFlags),x
    ora #$0002
    sta a:.loword(actors+Actor::kindFlags),x
@loc_C03ECB:
    lda a:.loword(actors+Actor::controllerMask),x
    bit #$000F
    bne @loc_C03EE6
    lda z:<ram_7E03AC
    bit #$5760
    beq @loc_C03EF7
    sep #$20
    .a8
    lda a:.loword(actors+Actor::kindFlags),x
    ora #$08
    sta a:.loword(actors+Actor::kindFlags),x
    bra @loc_C03EF7
@loc_C03EE6:
    lda z:<ram_7E03AC
    .a16
    bit #$4160
    beq @loc_C03EF7
    sep #$20
    .a8
    lda a:.loword(actors+Actor::kindFlags),x
    ora #$08
    sta a:.loword(actors+Actor::kindFlags),x
@loc_C03EF7:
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
    bmi @loc_C03F1E
    inc a
@loc_C03F1E:
    jsl Ai_CallReactionFar
    ldx z:<subjectActor
@done:
    sep #$20
    rts

sub_C03F27:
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
    stz z:<ram_7E03B4
    .a8
    lda #$04
    sta z:<ram_7E03B5
    lda #$00
    xba
@nextCharacter:
    ldy z:<ram_7E03B4
    lda a:.loword(actors+Actor::status),y
    bpl @skip
    lda a:.loword(actors+Actor::controllerMask),y
    beq @skip
    dec a
    cmp #$03
    bne @loc_C03F59
    dec a
@loc_C03F59:
    tay
    lda a:controllerConfig,y
    eor #$03
    sta a:controllerConfig,y
@skip:
    dec z:<ram_7E03B5
    dec z:<ram_7E03B5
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
    sta z:<ram_7E03A4
    lda a:.loword(actors+Actor::mp),x
    sec
    sbc z:<ram_7E03A4
    bpl @loc_C03F8C
    lda #$FF
    bra Combat_RestoreAndReturnFar
@loc_C03F8C:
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
    beq @loc_C03FBE
    lda a:.loword(actors+Actor::spellId),x
    sta a:.loword(actors+Actor::level),y
    rep #$20
    .a16
    lda a:.loword(actors+62),y
    and #$0FFF
    jsl Stub_Event_TriggerFarResetDP
    bra Combat_RestoreAndReturnFar
@loc_C03FBE:
    ldx z:<subjectActor
    lda a:.loword(actors+Actor::spellId),x
    .a8
    cmp #$20
    beq @loc_C03FCD
    cmp #$23
    beq @loc_C03FCD
    bra Combat_RestoreAndReturnFar
@loc_C03FCD:
    lda a:.loword(manaMagicTimerB)
    bne @loc_C03FD4
    bra Combat_RestoreAndReturnFar
@loc_C03FD4:
    lda a:.loword(manaMagicTimerA)
    bne @equipManaSword
    bra Combat_RestoreAndReturnFar
@equipManaSword:
    .i16
    ldx #$0000
    lda a:.loword(actors+Actor::weapon)
    cmp #WEAPON_MANA_SWORD
    beq @loc_C03FEA
    sta a:.loword(manaSwordSavedWeapon)
    lda #WEAPON_MANA_SWORD
@loc_C03FEA:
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
    bpl @loc_C0401B
@done:
    rts
@loc_C0401B:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::pendingHeal),x
    beq @checkDamage
    lda #$03E7
    cmp a:.loword(actors+Actor::pendingHeal),x
    bcs @loc_C0402D
    sta a:.loword(actors+Actor::pendingHeal),x
@loc_C0402D:
    lda a:.loword(actors+Actor::pendingHeal),x
    clc
    adc a:.loword(actors+Actor::hp),x
    cmp a:.loword(actors+Actor::hpMax),x
    bcc @loc_C0403C
    lda a:.loword(actors+Actor::hpMax),x
@loc_C0403C:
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
    bne @loc_C0405D
    jmp @checkMpGain
@loc_C0405D:
    lda #$03E7
    cmp a:.loword(actors+Actor::pendingDamage),x
    bcs @loc_C04068
    sta a:.loword(actors+Actor::pendingDamage),x
@loc_C04068:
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
    bcs @loc_C04095
    lda #$0000
@loc_C04095:
    sta a:.loword(actors+Actor::barrierHp),x
    bne @loc_C040A3
    lda #$EFFF
    and a:.loword(actors+Actor::buffs),x
    sta a:.loword(actors+Actor::buffs),x
@loc_C040A3:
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
    bcs @loc_C040BE
    lda #$0000
@loc_C040BE:
    sta a:.loword(actors+Actor::hp),x
    bne @loc_C040C6
    jsr Combat_OnHpZero
@loc_C040C6:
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
    bcs @loc_C040EF
    sta a:.loword(actors+Actor::pendingMpGain),x
@loc_C040EF:
    lda a:.loword(actors+Actor::pendingMpGain),x
    clc
    adc a:.loword(actors+Actor::mp),x
    bcc @loc_C040FA
    lda #$63
@loc_C040FA:
    cmp a:.loword(actors+Actor::mpMax),x
    bcc @loc_C04102
    lda a:.loword(actors+Actor::mpMax),x
@loc_C04102:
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
    beq @loc_C04156
    lda #$63
    cmp a:.loword(actors+Actor::pendingMpLoss),x
    bcs @loc_C0412B
    sta a:.loword(actors+Actor::pendingMpLoss),x
@loc_C0412B:
    lda a:.loword(actors+Actor::pendingMpLoss),x
    sta z:<ram_7E03A4
    lda a:.loword(actors+Actor::mp),x
    sec
    sbc z:<ram_7E03A4
    bcs @loc_C0413A
    lda #$00
@loc_C0413A:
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
@loc_C04156:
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
    bne @loc_C0416F
    inc a
@loc_C0416F:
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
    sty z:<ram_7E03A4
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
    sta z:<ram_7E03A6
    lda #$01
    bit z:<ram_7E03A4
    bne @loc_C041DA
    lsr z:<ram_7E03A6
    lsr z:<ram_7E03A6
    lsr z:<ram_7E03A6
    lsr z:<ram_7E03A6
@loc_C041DA:
    lda z:<ram_7E03A6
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
    bcs @loc_C04260
    sta z:<sourceSlot
    asl a
    sta z:<(sourceActor+1)
    ldy z:<sourceActor
    jsr Stats_AwardWeaponExp
    jsr Stats_AwardPartyExp
    jsr Gold_AwardMonsterGold
    ldx z:<subjectActor
@loc_C04260:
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
    sta z:<ram_7E03A8
    lda a:.loword(actors+Actor::chestChance),x
    sta z:<ram_7E03A4
    bit #$40
    bne @makeChest
    and #$3F
    cmp z:<ram_7E03A8
    bcs @makeChest
    ldx z:<subjectActor
@done:
    rts
@makeChest:
    lda z:<ram_7E03A4
    bpl @loc_C042AB
    dec a:.loword(actors+Actor::hp),x
@loc_C042AB:
    lda #COMBAT_FLAG_CHEST
    sta a:.loword(actors+Actor::combatFlags),x
    stz a:.loword(actors+Actor::buffs),x
    lda a:.loword(actors+Actor::fixedTrap),x
    beq @loc_C042BB
    dec a
    bra @storeTrap
@loc_C042BB:
    lda #$03
    jsr Random_Below
    sta z:<ram_7E03A4
    lda a:.loword(actors+Actor::level),x
    cmp #$0A
    bcc @pickTrap
    lda #$02
    sta z:<ram_7E03A4
    lda a:.loword(actors+Actor::level),x
    cmp #$0F
    bcc @pickTrap
    inc z:<ram_7E03A4
    cmp #$19
    bcc @pickTrap
    inc z:<ram_7E03A4
    cmp #$1E
    bcc @pickTrap
    inc z:<ram_7E03A4
    cmp #$24
    bcc @pickTrap
    inc z:<ram_7E03A4
    jsr Random_Next
    cmp #$20
    bcs @pickTrap
    inc z:<ram_7E03A4
@pickTrap:
    phx
    lda #$00
    xba
    lda z:<ram_7E03A4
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
    stz z:<ram_7E03A6
    stz z:<ram_7E03A7
    .a8
    lda #$06
    sta z:<ram_7E03B2
@nextRecord:
    ldy z:<ram_7E03A6
    lda z:<subjectSlot
    cmp a:.loword(actors+Actor::aiTargetA),y
    bne @loc_C0432B
    lda #$FF
    sta a:.loword(actors+Actor::aiTargetA),y
@loc_C0432B:
    lda z:<subjectSlot
    cmp a:.loword(actors+Actor::aiTargetB),y
    bne @loc_C04337
    lda #$FF
    sta a:.loword(actors+Actor::aiTargetB),y
@loc_C04337:
    lda z:<subjectSlot
    cmp a:.loword(actors+Actor::lastHitBy),y
    bne @loc_C04343
    lda #$0F
    sta a:.loword(actors+Actor::lastHitBy),y
@loc_C04343:
    lda z:<subjectSlot
    cmp a:.loword(actors+Actor::weaponHitBy),y
    bne @loc_C0434F
    lda #$FF
    sta a:.loword(actors+Actor::lastHitBy),y
@loc_C0434F:
    inc z:<ram_7E03A7
    inc z:<ram_7E03A7
    dec z:<ram_7E03B2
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
    sta z:<ram_7E03A6
    lda a:.loword(actors+Actor::level),x
    cmp a:.loword(actors+Actor::level),y
    bcs @loc_C0436A
    lsr z:<ram_7E03A6
@loc_C0436A:
    lda a:.loword(actors+Actor::weaponHitBy),x
    bpl @loc_C04370
    rts
@loc_C04370:
    bne @loc_C04384
    jsr Stats_AddWeaponExp
    lsr z:<ram_7E03A6
    .i16
    ldy #$0200
    jsr Stats_AddWeaponExp
    ldy #$0400
    jsr Stats_AddWeaponExp
    rts
@loc_C04384:
    cmp #$02
    beq @loc_C0439A
    jsr Stats_AddWeaponExp
    lsr z:<ram_7E03A6
    ldy #$0000
    jsr Stats_AddWeaponExp
    ldy #$0400
    jsr Stats_AddWeaponExp
    rts
@loc_C0439A:
    jsr Stats_AddWeaponExp
    lsr z:<ram_7E03A6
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
    beq @loc_C043BF
    rts
@loc_C043BF:
    lda a:.loword(actors+Actor::status+1),y
    bpl @loc_C043C5
    rts
@loc_C043C5:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::weaponLevel),y
    and #$00FF
    tax
    sep #$20
    .a8
    lda f:Stats_SkillExpPerLevel,x
    sta z:<ram_7E03D8
    lda a:.loword(actors+Actor::weaponType),y
    tax
    lda a:.loword(eventFlags+176),x
    inc a
    sta z:<ram_7E03B0
    sty z:<ram_7E03CC
    sty z:<ram_7E03D4
    lda a:.loword(actors+Actor::weaponLevel),y
    cmp z:<ram_7E03B0
    bne @loc_C043F0
    stz z:<goldWork
    jmp Stats_StoreWeaponExp
@loc_C043F0:
    lda a:.loword(actors+Actor::weaponType),y
    sta z:<ram_7E03D4
    ldy z:<ram_7E03D4
    lda a:.loword(actors+Actor::weaponExp),y
    clc
    adc z:<ram_7E03A6
    sta z:<goldWork
    ldy z:<ram_7E03CC
    lda z:<goldWork
    cmp z:<ram_7E03D8
    bcc Stats_StoreWeaponExp
    lda a:.loword(actors+Actor::weaponLevel),y
    cmp #$08
    bne @levelUp
    lda z:<ram_7E03D8
    sta z:<goldWork
    bra Stats_StoreWeaponExp
@levelUp:
    stz z:<goldWork
    lda a:.loword(actors+Actor::weaponType),y
    sta z:<ram_7E03D8
    lsr a
    sta z:<ram_7E03D4
    ldy z:<ram_7E03D4
    lda z:<ram_7E03D8
    bit #$01
    bne @loc_C04431
    lda a:.loword(actors+Actor::weaponLevels),y
    clc
    adc #$10
    sta a:.loword(actors+Actor::weaponLevels),y
    bra @loc_C04438
@loc_C04431:
    lda a:.loword(actors+Actor::weaponLevels),y
    inc a
    sta a:.loword(actors+Actor::weaponLevels),y
@loc_C04438:
    jsr Stats_StoreWeaponExp
    ldx z:<ram_7E03CC
    jsl Stats_Recalculate
    jsr BattleMsg_QueueWeaponSkillUp
    lda #$CE
    jsr Combat_PlaySound
    rts

; Stores dD0 as the weapon experience of the weapon type of character dCC.
Stats_StoreWeaponExp:
    ldy z:<ram_7E03CC
    lda a:.loword(actors+Actor::weaponType),y
    sta z:<ram_7E03D4
    ldy z:<ram_7E03D4
    lda z:<goldWork
    sta a:.loword(actors+Actor::weaponExp),y
    rts

sub_C04459:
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
    bne @loc_C0446F
    ldy a:.loword(actors+Actor::hp),x
    beq @loc_C0446F
    bra @addExp
@loc_C0446F:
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
    sta z:<goldWork
    sep #$20
    .a8
    lda #$00
    adc a:.loword(actors+Actor::exp+2),x
    sta z:<(goldWork+2)
    jsr Gold_ClampWork
    rep #$20
    .a16
    lda z:<goldWork
    sta a:.loword(actors+Actor::exp),x
    sep #$20
    .a8
    lda z:<(goldWork+2)
    sta a:.loword(actors+Actor::exp+2),x
@checkLevelUp:
    lda a:.loword(actors+Actor::level),x
    cmp #$62
    beq @noLevelUp
    lda a:.loword(actors+Actor::expNext+2),x
    cmp a:.loword(actors+Actor::exp+2),x
    beq @loc_C044AE
    bcs @noLevelUp
@loc_C044AE:
    bcc @loc_C044BC
    rep #$20
    .a16
    lda a:.loword(actors+Actor::expNext),x
    cmp a:.loword(actors+Actor::exp),x
    beq @loc_C044BC
    bcs @noLevelUp
@loc_C044BC:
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
    bmi @loc_C044EF
    jmp @nextCharacter
@loc_C044EF:
    rts

; Adds the monster's reward (gold) to the party's gold, clamped to 9,999,999.
Gold_AwardMonsterGold:
    ldx z:<subjectActor
    rep #$20
    .a16
    lda a:.loword(actors+Actor::reward),x
    clc
    adc a:.loword(gold)
    sta z:<goldWork
    sep #$20
    .a8
    lda #$00
    adc a:.loword(gold+2)
    sta z:<(goldWork+2)
    jsr Gold_ClampWork
    rep #$20
    .a16
    lda z:<goldWork
    sta a:.loword(gold)
    sep #$20
    .a8
    lda z:<(goldWork+2)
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
    beq @loc_C04543
    jmp Stats_RecalculateDone
@loc_C04543:
    lda a:.loword(actors+Actor::kindFlags),x
    bmi @loc_C0454B
    jmp Stats_RecalculateMonsterBody
@loc_C0454B:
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
    ldy #$100B
    lda [<weaponRecordPtr],y
    ply
    sta a:.loword(actors+Actor::statusChance),x

Stats_RecalculateDone:
    plp
    plb
    pld
    rtl

sub_C0457A:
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
    beq @loc_C0458F
    jmp Stats_RecalculateDone
@loc_C0458F:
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
    ldy #$1006
    lda [<weaponRecordPtr],y
    ply
    sta a:.loword(actors+Actor::criticalRate),x
    phy
    ldy #$100B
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
    sta z:<ram_7E03A4
    lda #$0000
@loc_C04663:
    dey
    bmi @loc_C0466B
    clc
    adc z:<ram_7E03A4
    bra @loc_C04663
@loc_C0466B:
    sta z:<ram_7E03B4
    lda a:.loword(actors+Actor::level),x
    and #$00FF
    asl a
    asl a
    asl a
    clc
    adc z:<ram_7E03B4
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
    bne @loc_C046DF
    inc a
@loc_C046DF:
    sta z:<ram_7E03A4
    lda a:controllerCharMask
    and #$0F
    cmp z:<ram_7E03A4
    beq @done
    lda a:controllerCharMask+1
    and #$0F
    cmp z:<ram_7E03A4
    beq @done
    lda a:controllerCharMask+2
    and #$0F
    cmp z:<ram_7E03A4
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
    sta z:<ram_7E03A4
    lda #$03
    sta z:<ram_7E03A6
    ldx z:<statsActor
@nextAttribute:
    lda z:<ram_7E03A4
    and #$03
    beq @loc_C04733
    cmp #$01
    bne @loc_C04724
    inc a:.loword(actors+Actor::strength),x
    bra @loc_C04733
@loc_C04724:
    cmp #$02
    bne @loc_C04730
    inc a:.loword(actors+Actor::strength),x
    inc a:.loword(actors+Actor::strength),x
    bra @loc_C04733
@loc_C04730:
    dec a:.loword(actors+Actor::strength),x
@loc_C04733:
    lsr z:<ram_7E03A4
    lsr z:<ram_7E03A4
    inx
    dec z:<ram_7E03A6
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
    beq @loc_C04765
    lda a:.loword(actors+Actor::typeId),x
    bmi @loc_C04765
    bra @loc_C04768
@loc_C04765:
    lda a:.loword(actors+Actor::baseType),x
@loc_C04768:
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
