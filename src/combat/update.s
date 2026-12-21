; combat/update.s
; C0:3800-C0:3F69
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C0"

.export Random_NextEntry, Spell_BeginCastEntry, Spell_HandleOrbOrManaMagicEntry
.export Combat_ResetPartyStateEntry, Treasure_TriggerTrapEntry, BattleMsg_QueueAttackNameEntry
.export Item_ApplyEffectEntry, Combat_UpdateActorEntry, Party_InitNewGameEntry, Combat_NoOpEntry
.export Stats_RecalculateEntry, Stats_InitCharacterEntry, Stats_RecalculateMonsterEntry
.export Stats_InitActorEntry, Combat_NoOpEntryB, Combat_InitWorkAreaEntry, Spell_HitTargetEntry
.export Gold_AddOrSubtractEntry, Stats_ReequipPartyWeaponsEntry, BattleMsg_UpdateEntry
.export Combat_ClearTransientStateEntry, Stats_SkillExpPercentEntry, Treasure_OpenEntry
.export Combat_NoOpEntryG, Stats_LoadAttackRecordEntry, Combat_KillMonsterEntry
.export Party_SaveTriggerPositionEntry, Random_BelowFar, Random_Below, Random_NextLong, Random_Next
.export Combat_SetActorPairFar, Combat_SetActorPair, Combat_PlaySoundFar, Combat_PlaySound
.export Gold_ClampWork, Gold_AddOrSubtract, Combat_ApplyConfusionControlsFar

; Public jump table of the combat module: one 3-byte JMP per slot, reached from system's
; Stub_* JMPs at C0:0018-C0:0072 (Stub_Random_Next -> here, ...); callers JSL the stub, so
; every target returns with RTL. Slots with no body go to Combat_NoOp (Combat_NoOpEntry...G).
Random_NextEntry:
    jmp Random_NextFar

; Jump-table slot (Stub_Spell_BeginCast): JMP Spell_BeginCastFar.
Spell_BeginCastEntry:
    jmp Spell_BeginCastFar

; Jump-table slot (Stub_Spell_HandleOrbOrManaMagic): JMP Spell_HandleOrbOrManaMagicFar.
Spell_HandleOrbOrManaMagicEntry:
    jmp Spell_HandleOrbOrManaMagicFar

; Jump-table slot (Stub_Combat_ResetPartyState): JMP Combat_ResetPartyState.
Combat_ResetPartyStateEntry:
    jmp Combat_ResetPartyState

; Jump-table slot (Stub_Treasure_TriggerTrap): JMP Treasure_TriggerTrapFar.
Treasure_TriggerTrapEntry:
    jmp Treasure_TriggerTrapFar

; Jump-table slot (Stub_BattleMsg_QueueAttackName): JMP BattleMsg_QueueAttackName.
BattleMsg_QueueAttackNameEntry:
    jmp BattleMsg_QueueAttackName

; Jump-table slot (Stub_Item_ApplyEffect): JMP Item_ApplyEffect.
Item_ApplyEffectEntry:
    jmp Item_ApplyEffect

; Jump-table slot (Stub_Combat_UpdateActor): JMP Combat_UpdateActor.
Combat_UpdateActorEntry:
    jmp Combat_UpdateActor

; Jump-table slot (Stub_Party_InitNewGame): JMP Party_InitNewGame.
Party_InitNewGameEntry:
    jmp Party_InitNewGame

; -> Combat_NoOp (a bare RTL); reached from Stub_Combat_NoOp.
Combat_NoOpEntry:
    jmp Combat_NoOp

; Jump-table slot (Stub_Stats_Recalculate): JMP Stats_Recalculate.
Stats_RecalculateEntry:
    jmp Stats_Recalculate

; Jump-table slot (Stub_Stats_InitCharacter): JMP Stats_InitCharacter.
Stats_InitCharacterEntry:
    jmp Stats_InitCharacter

; Jump-table slot (Stub_Stats_RecalculateMonster): JMP Stats_RecalculateMonster.
Stats_RecalculateMonsterEntry:
    jmp Stats_RecalculateMonster

; Jump-table slot (Stub_Stats_InitActor): JMP Stats_InitActor.
Stats_InitActorEntry:
    jmp Stats_InitActor

; -> Combat_NoOp; reached from Stub_Combat_NoOpB (no caller).
Combat_NoOpEntryB:
    jmp Combat_NoOp

; Jump-table slot (Stub_Combat_InitWorkArea): JMP Combat_InitWorkArea.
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

; Jump-table slot (Stub_Spell_HitTarget): JMP Spell_HitTargetFar.
Spell_HitTargetEntry:
    jmp Spell_HitTargetFar

; Jump-table slot (Stub_Gold_AddOrSubtract): JMP Gold_AddOrSubtract.
Gold_AddOrSubtractEntry:
    jmp Gold_AddOrSubtract

; Jump-table slot (Stub_Stats_ReequipPartyWeapons): JMP Stats_ReequipPartyWeapons.
Stats_ReequipPartyWeaponsEntry:
    jmp Stats_ReequipPartyWeapons

; Jump-table slot (Stub_BattleMsg_Update): JMP BattleMsg_Update.
BattleMsg_UpdateEntry:
    jmp BattleMsg_Update

; Jump-table slot (Stub_Combat_ClearTransientState): JMP Combat_ClearTransientState.
Combat_ClearTransientStateEntry:
    jmp Combat_ClearTransientState

; Jump-table slot (Stub_Stats_SkillExpPercent): JMP Stats_SkillExpPercent.
Stats_SkillExpPercentEntry:
    jmp Stats_SkillExpPercent

; Jump-table slot (Stub_Treasure_Open): JMP Treasure_OpenFar.
Treasure_OpenEntry:
    jmp Treasure_OpenFar

; -> Combat_NoOp; reached from Stub_Combat_NoOpC (no caller).
Combat_NoOpEntryG:
    jmp Combat_NoOp

; Jump-table slot (Stub_Stats_LoadAttackRecord): JMP Stats_LoadAttackRecord.
Stats_LoadAttackRecordEntry:
    jmp Stats_LoadAttackRecord

; Jump-table slot (Stub_Combat_KillMonster): JMP Combat_KillMonster.
Combat_KillMonsterEntry:
    jmp Combat_KillMonster

; Jump-table slot (Stub_Party_SaveTriggerPosition): JMP Party_SaveTriggerPosition.
Party_SaveTriggerPositionEntry:
    jmp Party_SaveTriggerPosition

; RTL; target of the unused entries of the jump table.
Combat_NoOp:
    rtl

; JML trampolines from the jump table into banks C0, C8 and D0; this one -> Spell_HandleOrbOrManaMagic.
Spell_HandleOrbOrManaMagicFar:
    jml Spell_HandleOrbOrManaMagic

; JML to Spell_BeginCast (bank D0).
Spell_BeginCastFar:
    jml Spell_BeginCast

; JML to Spell_HitTarget (bank D0).
Spell_HitTargetFar:
    jml Spell_HitTarget

; JML to Treasure_Open (bank C8).
Treasure_OpenFar:
    jml Treasure_Open

; JML to Treasure_TriggerTrap (bank C8).
Treasure_TriggerTrapFar:
    jml Treasure_TriggerTrap

; JSL form of Random_Next: saves D, DB and P, sets D = $0300 (DB is not set: it must map
; low RAM, bank $00-$3F or $7E). Out: A (8-bit) = random byte; X, Y preserved.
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
; (15 bytes, wrapping) and advances randomIndex. Uses z:$CC (D = $0300); DB must map low RAM.
; In: A 8-bit. Out: A = the new randomState[i-1], A high byte = $0F. Preserves X, Y and P.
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

; Clears the combat work area $0380-$03FF and the first $C6 bytes of battleMessages
; (records 0-5 and part of 6; DB is not set, so it relies on DB = $7E), then seeds randomState
; with a 15-bit LFSR (bit 14 xor bit 0 fed back into bit 14), retrying until every bit appears in some state byte; randomIndex = 0.
; In: A (16-bit) = seed, 0 = use $7524. RTL (jump-table slot Combat_InitWorkAreaEntry).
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
    ldx #.loword(battleMessages)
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
    lda #SOUND_CMD_PLAY_SFX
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
; gives character 0 to controller 0 (controllerCharMask byte 0 = $81); then applies pending status (Combat_ApplyStatus)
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
; In: X = actor (masked to $1FFF), A low byte = $FF for the status-only path
; (Combat_UpdateActorStatusOnly). RTL (jump-table slot Combat_UpdateActorEntry); D = $0300 inside;
; DB is saved but not set: the caller's must be $7E.
; While effectState = EFFECT_CASTING it counts castPoseFrames to $40 and then clears effectState. Does nothing
; while hitCooldown runs (clears pendingHits when it ends). kindFlags & $36 set (request bit 1
; or 2, an orb or chest, a non-combat actor): only the
; bit 1 / bit 2 checks of Combat_UpdateActorCheckKind (code 2 or 0). Otherwise
; (Combat_UpdateActorFull) checks the trigger area, confusion, applies status, resolves
; weapon hits, ticks status timers, applies pending HP/MP changes and reactions.
; Out: A = 0 nothing; 1 show an HP/MP change (X = hpChangeKind, Y = hpChangeValue);
; 2 start a reaction (A high byte = reaction, or a fixed $xx02 code); 3 the party
; display changed (characters only); 4 refresh (X low byte = old refreshFlags, now cleared;
; X high byte = A's high byte at that point, not flags). On codes 0, 2 and 3 X = the masked actor.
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
    cmp #EFFECT_CASTING
    bne @resetEffectCounter
    inc a:.loword(actors+Actor::castPoseFrames),x
    lda a:.loword(actors+Actor::castPoseFrames),x
    cmp #$40
    bne @checkCooldown
    stz a:.loword(actors+Actor::effectState),x
@resetEffectCounter:
    stz a:.loword(actors+Actor::castPoseFrames),x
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
    bit #$06|ACTOR_KIND_ORB_OR_CHEST|ACTOR_KIND_NONCOMBAT
    beq Combat_UpdateActorFull

; kindFlags bit 1: once effectState is $40 or has no bit of $E0 set, clears it and returns code 2.
; Otherwise (bit 1 clear or the effect still running) returns code 2 while weaponHitBy is a
; live type-$EA actor, else clears bit 2 and returns 0.
Combat_UpdateActorCheckKind:
    .a8
    bit #$02
    beq @checkWeaponHitter
    lda a:.loword(actors+Actor::effectState),x
    cmp #EFFECT_NUMBER
    beq @clearKindBit1
    bit #EFFECT_STATE_MASK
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

; Full update path of Combat_UpdateActor (see its header); ends at Combat_UpdateActorReturn.
Combat_UpdateActorFull:
    jsr Party_CheckLeftTriggerArea
    lda a:.loword(actors+Actor::status),x
    bpl @applyStatus
    jsr Combat_ApplyConfusionControls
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
    cmp #EFFECT_NUMBER
    beq @checkStatusChange
    bit #EFFECT_STATE_MASK
    beq @checkStatusChange
    jmp @checkPartyChange
@checkStatusChange:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    eor a:.loword(actors+Actor::statusSeen),x
    bit #$FFFF ^ (STATUS_FLINCH|STATUS_TANGLED|STATUS_IMMOBILE|STATUS_UNCONSCIOUS|STATUS_CONFUSED|STATUS_TRANSFORMED|STATUS_POISONED)
    sep #$20
    .a8
    bne @checkStatusSeen
    lda a:.loword(actors+Actor::reaction),x
    bmi @checkHpChange
    rep #$20
    .a16
    lda a:.loword(actors+Actor::statusSeen),x
    ora a:.loword(actors+Actor::status),x
    bit #STATUS_UNCONSCIOUS|STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_BARREL|STATUS_ENGULFED|STATUS_DEAD
    sep #$20
    .a8
    beq @sendReaction
    lda #REACTION_NONE
    sta a:.loword(actors+Actor::reaction),x
    bra @checkHpChange
@sendReaction:
    lda a:.loword(actors+Actor::reaction),x
    xba
    lda #REACTION_NONE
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
    bit #STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_BARREL|STATUS_ENGULFED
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
    bit #STATUS_UNCONSCIOUS
    beq @detectChanges
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_SHADOW_X|ACTOR_KIND_CHARACTER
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
    lda #COMBAT_EVENT_REFRESH_PARTY
    trb z:<combatEvents
    beq @noPartyChange
    lda #$03
    bra @returnCode
@noPartyChange:
    lda #$00
@returnCode:
    jmp Combat_UpdateActorReturn

; Ticks the status timers of the subject actor. Every frame: statusTickCounter counts down
; (when it reaches 0 on a dead character: REFRESH_STATS and attackRecord = $F1) and the flinch
; ticks. Every fourth frame the immobile, confusion, form, poison and buff timers tick, for
; actor slot 0 the two Mana Magic timers (Stats_EndManaSword when one runs out), and a set
; combatFlags bit 2 is cleared, queueing the "recovery failed" message if any status remains.
; In: X = subjectActor, D = $0300, A 8-bit.
Combat_TickStatusTimers:
    dec a:.loword(actors+Actor::statusTickCounter),x
    bne @tickFlinch
    lda a:.loword(actors+Actor::status+1),x
    bpl @tickFlinch
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @tickFlinch
    .a8
    lda #REFRESH_STATS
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
    ora #REFRESH_STATS
    sta a:.loword(actors+Actor::refreshFlags),x
    jsl Stats_Recalculate
    jsl BattleMsg_QueueMagicFaded
    ldx z:<subjectActor
    rts

; Ticks flinchTimer while STATUS_FLINCH is set (held at 1 while an hpChangeKind is pending);
; when it runs out the flinch bits clear and, with HP 0, the actor is marked dead (status
; high byte = $80); characters also get the knock-out reaction $2F and combatEvents bit 6.
; HP at 0 without a flinch: characters are knocked out the same way; others become dead,
; get REFRESH_STATUS, statusApplied/statusSeen cleared, keep only the $8003 status bits and
; run Combat_OnHpZero. In: X = subjectActor.
Combat_TickFlinch:
    lda a:.loword(actors+Actor::status),x
    .a8
    bit #STATUS_FLINCH
    beq @noFlinch
    dec a:.loword(actors+Actor::flinchTimer),x
    bne @done
    lda a:.loword(actors+Actor::hpChangeKind),x
    beq @endFlinch
    inc a:.loword(actors+Actor::flinchTimer),x
    rts
@endFlinch:
    lda a:.loword(actors+Actor::status),x
    and #$FF ^ STATUS_FLINCH
    sta a:.loword(actors+Actor::status),x
    ldy a:.loword(actors+Actor::hp),x
    bne @done
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @markDead
@knockOut:
    lda #$2F
    sta a:.loword(actors+Actor::reaction),x
    lda z:<combatEvents
    ora #COMBAT_EVENT_REFRESH_PARTY
    sta z:<combatEvents
@markDead:
    lda #.hibyte(STATUS_DEAD)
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
    lda #.hibyte(STATUS_DEAD)
    sta a:.loword(actors+Actor::status+1),x
    lda a:.loword(actors+Actor::refreshFlags),x
    ora #REFRESH_STATUS
    sta a:.loword(actors+Actor::refreshFlags),x
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(actors+Actor::statusApplied),x
    sta a:.loword(actors+Actor::statusSeen),x
    lda a:.loword(actors+Actor::status),x
    and #STATUS_FLINCH|STATUS_DEAD
    sta a:.loword(actors+Actor::status),x
    jsr Combat_OnHpZero
    rts

; Ticks immobileTimer while any of status bits 1-6 is set; clears bits 2-6 (tangled ..
; petrified) when it runs out.
Combat_TickImmobileStatus:
    lda a:.loword(actors+Actor::status),x
    .a8
    bit #$7E
    beq @done
    dec a:.loword(actors+Actor::immobileTimer),x
    bne @done
    lda a:.loword(actors+Actor::status),x
    and #STATUS_FLINCH|STATUS_CONFUSED
    sta a:.loword(actors+Actor::status),x
@done:
    rts

; Ticks confusionTimer; clears STATUS_CONFUSED and STATUS_SPACED_OUT when it runs out.
Combat_TickConfusionStatus:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #STATUS_CONFUSED|STATUS_SPACED_OUT
    sep #$20
    .a8
    beq @done
    dec a:.loword(actors+Actor::confusionTimer),x
    bne @done
    rep #$20
    .a16
    and #$FFFF ^ (STATUS_CONFUSED|STATUS_SPACED_OUT)
    sta a:.loword(actors+Actor::status),x
    sep #$20
    .a8
@done:
    rts

; Ticks formTimer; clears STATUS_TRANSFORMED and STATUS_MOOGLE when it runs out.
Combat_TickFormStatus:
    lda a:.loword(actors+Actor::status+1),x
    .a8
    bit #.hibyte(STATUS_TRANSFORMED|STATUS_MOOGLE)
    beq @done
    dec a:.loword(actors+Actor::formTimer),x
    bne @done
    and #.hibyte($FFFF ^ (STATUS_TRANSFORMED|STATUS_MOOGLE))
    sta a:.loword(actors+Actor::status+1),x
@done:
    rts

; Ticks poisonTimer for STATUS_POISONED / STATUS_ENGULFED: each tick sets combatEvents bit 6,
; takes 1 HP and plays sound $39; clears both bits when the timer ends or HP is down to 1
; (HP never goes below 1).
Combat_TickPoisonStatus:
    lda a:.loword(actors+Actor::status+1),x
    .a8
    bit #.hibyte(STATUS_POISONED|STATUS_ENGULFED)
    beq @done
    dec a:.loword(actors+Actor::poisonTimer),x
    beq @cure
    lda z:<combatEvents
    ora #COMBAT_EVENT_REFRESH_PARTY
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
    and #.hibyte($FFFF ^ (STATUS_POISONED|STATUS_ENGULFED))
    sta a:.loword(actors+Actor::status+1),x
    rts

; Ticks the four buff timers (defence, evade, hit, attack) and clears the matching
; BUFF pair when one runs out; queues "magic faded" when the last buff ends.
Combat_TickBuffTimers:
    lda a:.loword(actors+Actor::buffs),x
    php
    .a8
    bit #BUFF_DEFENSE_UP|BUFF_DEFENSE_DOWN
    beq @tickEvade
    dec a:.loword(actors+Actor::defenseBuffTimer),x
    bne @tickEvade
    and #$FF ^ (BUFF_DEFENSE_UP|BUFF_DEFENSE_DOWN)
    sta a:.loword(actors+Actor::buffs),x
@tickEvade:
    bit #BUFF_EVADE_UP|BUFF_EVADE_DOWN
    beq @tickHit
    dec a:.loword(actors+Actor::evadeBuffTimer),x
    bne @tickHit
    and #$FF ^ (BUFF_EVADE_UP|BUFF_EVADE_DOWN)
    sta a:.loword(actors+Actor::buffs),x
@tickHit:
    bit #BUFF_HIT_UP|BUFF_HIT_DOWN
    beq @tickAttack
    dec a:.loword(actors+Actor::hitBuffTimer),x
    bne @tickAttack
    and #$FF ^ (BUFF_HIT_UP|BUFF_HIT_DOWN)
    sta a:.loword(actors+Actor::buffs),x
@tickAttack:
    bit #BUFF_ATTACK_UP|BUFF_ATTACK_DOWN
    beq @checkAllFaded
    dec a:.loword(actors+Actor::attackBuffTimer),x
    bne @checkAllFaded
    and #$FF ^ (BUFF_ATTACK_UP|BUFF_ATTACK_DOWN)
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

; If the subject has COMBAT_FLAG_WATCH_POSITION: when it leaves the box -12..+11 pixels around
; the point stored by Party_SaveTriggerPosition, clears event flag 3 and the flag.
; In: X = subjectActor, subjectSlot = its slot (the triggerPositions index).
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

; For the controller whose controllerCharMask has bit 7 (the one that triggered the event),
; turns the character bit in the mask's low nibble into a character index, sets
; COMBAT_FLAG_WATCH_POSITION on that character and stores its position in triggerPositions.
; Does nothing when no controller has bit 7. RTL (jump-table slot; caller Event_OpSystem).
; D = $0300 inside; DB is saved but not set: the caller's must be $7E.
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
    bne @storeCharSlot
    dec a
@storeCharSlot:
    sta z:<tpCharSlot
    asl a
    xba
    tax
    xba
    lda a:.loword(actors+Actor::combatFlags),x
    ora #COMBAT_FLAG_WATCH_POSITION
    sta a:.loword(actors+Actor::combatFlags),x
    lda z:<tpCharSlot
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

; Handles refreshFlags and compares status with statusSeen. REFRESH_TYPE or REFRESH_STATS:
; clears saberHits and recalculates stats. REFRESH_STATUS (skipped for kindFlags bit 6):
; a character whose dead bit changed gets combatFlags bit 3; newly set $4160 statuses set
; kindFlags bit 1; kindFlags bit 3 (for Combat_SendStatusReaction) is set by new $5760
; statuses on an actor no controller drives, by new $4160 statuses on a controlled one;
; then statusSeen = status. refreshFlags are not cleared. In: X = actor, D = $0300.
; Out: Y = status ^ statusSeen before the update (0 when REFRESH_STATUS was not handled); A 8-bit.
Combat_DetectStatusChanges:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::refreshFlags),x
    bit #REFRESH_TYPE|REFRESH_STATS
    beq @checkStatusRefresh
    stz a:.loword(actors+Actor::saberHits),x
    jsl Stats_Recalculate
@checkStatusRefresh:
    lda a:.loword(actors+Actor::refreshFlags),x
    bit #REFRESH_STATUS
    beq @noChange
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_BOSS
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
    bit #STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_ENGULFED
    beq @checkController
    lda a:.loword(actors+Actor::kindFlags),x
    ora #$0002
    sta a:.loword(actors+Actor::kindFlags),x
@checkController:
    lda a:.loword(actors+Actor::controllerMask),x
    bit #$000F
    bne @controlled
    lda z:<dsNewBits
    bit #STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_PYGMY|STATUS_BARREL|STATUS_MOOGLE|STATUS_ENGULFED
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
    bit #STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_ENGULFED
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

; If kindFlags bit 3 is set, clears it and calls the AI reaction (Ai_CallReactionFar) with A = 1
; for characters (kindFlags bit 7), 2 for others; X reloaded from subjectActor. A 8-bit on return.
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

; JSL form of Combat_ApplyConfusionControls.
Combat_ApplyConfusionControlsFar:
    jsr Combat_ApplyConfusionControls
    rtl

; Copies the three per-controller bytes of controllerConfigCopy to controllerConfig and flips
; bits 0-1 of the byte of each controller whose character (slots 2, 1, 0) is STATUS_CONFUSED.
Combat_ApplyConfusionControls:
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
