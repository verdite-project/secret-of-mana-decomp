; magic/spell_cast.s
; D0:4C82-D0:4ED0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export Spell_HitTarget, Spell_BeginCast, Spell_GainMagicExp

; A spell reaches a target. In: X = caster, Y = target. Far, entry Spell_HitTargetEntry; RTL.
; A dead character target gets combatFlags bit 3. Without COMBAT_FLAG_WALL on the target, for
; spellId $20/$23 (Mana Magic) or $26 (Dispel Magic), or when the target is not in the caster's
; spellTargets, runs Spell_ApplyToTarget; Out A = 0, X = 0. Otherwise the Wall uses a charge
; (flag cleared at 0); if mapEntityMode bit 7 is set and a living, active actor on the side
; opposite the target (kindFlags $30 clear) is less than 240 pixels away (|dx| + |dy|), queues
; "Repelled the magic" and returns A = $FF, X = that actor; else applies the spell normally.
Spell_HitTarget:
    phd
    phb
    php
    jsl Combat_SetActorPairFar
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @checkWall
    lda a:.loword(actors+Actor::status+1),x
    bpl @checkWall
    lda a:.loword(actors+Actor::combatFlags),x
    .a8
    ora #$08
    sta a:.loword(actors+Actor::combatFlags),x
@checkWall:
    lda a:.loword(actors+Actor::combatFlags),x
    bit #COMBAT_FLAG_WALL
    bne @hasWall
@apply:
    ldy z:<subjectActor
    ldx z:<sourceActor
    jsl Spell_ApplyToTarget
    lda #$00
    .i16
    ldx #$0000
@return:
    plp
    plb
    pld
    rtl
@hasWall:
    lda a:.loword(actors+Actor::spellId),y
    cmp #$20
    beq @apply
    cmp #$23
    beq @apply
    cmp #$26
    beq @apply
    ldx #$0003
    lda z:<subjectSlot
    inc a
@findTarget:
    cmp a:.loword(actors+Actor::spellTargets),y
    beq @reflect
    iny
    dex
    bne @findTarget
    bra @apply
@reflect:
    ldy z:<subjectActor
    ldx z:<sourceActor
    lda a:.loword(actors+Actor::wallCharges),y
    dec a
    sta a:.loword(actors+Actor::wallCharges),y
    bne @pickSide
    lda a:.loword(actors+Actor::combatFlags),y
    and #$FF ^ COMBAT_FLAG_WALL
    sta a:.loword(actors+Actor::combatFlags),y
@pickSide:
    lda a:.loword(actors+Actor::kindFlags),y
    bmi @targetIsCharacter
    ldx #$0000
    bra @searchBounceTarget
@targetIsCharacter:
    ldx #$0600
@searchBounceTarget:
    lda #$03
    sta z:<rtCandidatesLeft
    jsl Random_NextLong
    rep #$20
    .a16
    stx z:<rtSideBase
    and #$0003
    asl a
    asl a
    asl a
    sta z:<rtOffsetIndex
    lda a:.loword(actors+Actor::xPos),y
    sta z:<rtSourceX
    lda a:.loword(actors+Actor::yPos),y
    sta z:<rtSourceY
    sep #$20
    .a8
@nextCandidate:
    rep #$20
    .a16
    lda z:<rtOffsetIndex
    tax
    lda f:Spell_ReflectSlotOffsets,x
    clc
    adc z:<rtSideBase
    tax
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    cmp #SLOT_ACTIVE
    bne @skipCandidate
    lda a:.loword(actors+Actor::status+1),x
    bmi @skipCandidate
    lda a:.loword(actors+Actor::kindFlags),x
    bit #ACTOR_KIND_ORB_OR_CHEST|ACTOR_KIND_NONCOMBAT
    bne @skipCandidate
    lda a:mapEntityMode
    bpl @skipCandidate
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),x
    sec
    sbc z:<rtSourceX
    bpl @haveDistX
    eor #$FFFF
    inc a
@haveDistX:
    sta z:<rtDistX
    lda a:.loword(actors+Actor::yPos),x
    sec
    sbc z:<rtSourceY
    bpl @haveDistY
    eor #$FFFF
    inc a
@haveDistY:
    sta z:<rtDistY
    clc
    adc z:<rtDistX
    cmp #$00F0
    sep #$20
    .a8
    bcs @skipCandidate
    phx
    jsl BattleMsg_QueueMagicRepelled
    plx
    lda #$FF
    jmp @return
@skipCandidate:
    inc z:<rtSkipCount
    inc z:<rtSkipCount
    inc z:<rtOffsetIndex
    inc z:<rtOffsetIndex
    dec z:<rtCandidatesLeft
    bne @nextCandidate
    jmp @apply

Spell_ReflectSlotOffsets:
    .word $0000, $0200, $0400, $0000
    .word $0200, $0400, $0000, $0000
    .word $0400, $0200, $0000, $0000
    .word $0200, $0400, $0000, $0000

; Starts a cast: spellHitSlots all $FF, Spell_GetMagicLevel, Spell_SetCastLevel, then starts
; spellId * $40 on the multiplier and jumps on to Spell_CheckMpCost, which returns (RTL) for it.
; In: X = caster, Y = target. Far, entry Spell_BeginCastEntry. Out: A = $FF not enough MP.
Spell_BeginCast:
    phd
    phb
    php
    jsl Combat_SetActorPairFar
    ldx z:<sourceActor
    .a8
    lda #$FF
    sta a:.loword(actors+Actor::spellHitSlots),x
    sta a:.loword(actors+Actor::spellHitSlots+1),x
    sta a:.loword(actors+Actor::spellHitSlots+2),x
    jsr Spell_GetMagicLevel
    ldx z:<sourceActor
    jsr Spell_SetCastLevel
    ldx z:<sourceActor
    lda a:.loword(actors+Actor::spellId),x
    sta f:WRMPYA
    lda #$40
    sta f:WRMPYB
    jml Spell_CheckMpCost

; Magic experience for a character caster (Y): below the cap (eventFlags+252, 8 counts as 9)
; adds 9 - skillLevel (halved unless mapEntityMode bit 7) to the magicExp of spellSpirit; at
; 100 the level nibble rises and exp restarts at 0, with "Magic Skill up" and sound $CF
; (level 8 stays at 99). RTL; Out Y = sourceActor.
Spell_GainMagicExp:
    lda a:.loword(actors+Actor::kindFlags),y
    bmi @character
    rtl
@character:
    jsr Spell_GetMagicLevel
    lda a:.loword(eventFlags+252)
    .a8
    cmp #$08
    bne @storeCap
    inc a
@storeCap:
    sta z:<mxLevelCap
    lda z:<skillLevel
    cmp z:<mxLevelCap
    bcc @addExp
    lda z:<skillExp
    sta z:<mxNewExp
    bra @storeExp
@addExp:
    lda #$09
    sec
    sbc z:<skillLevel
    sta z:<mxGain
    lda a:mapEntityMode
    bmi @readExp
    lsr z:<mxGain
@readExp:
    lda a:.loword(actors+Actor::spellSpirit),y
    sta z:<mxIndex
    ldy z:<mxIndex
    lda a:.loword(actors+Actor::magicExp),y
    sta z:<skillExp
    clc
    adc z:<mxGain
    sta z:<mxNewExp
    cmp #$64
    bcc @storeExp
    lda #$08
    cmp z:<skillLevel
    bne @levelUp
    lda #$63
    sta z:<mxNewExp
    jmp @storeExp
@levelUp:
    stz z:<mxNewExp
    inc z:<skillLevel
    ldy z:<sourceActor
    lda a:.loword(actors+Actor::spellSpirit),y
    bit #$01
    bne @oddSpirit
    lsr a
    sta z:<mxIndex
    ldy z:<mxIndex
    lda a:.loword(actors+Actor::magicLevels),y
    clc
    adc #$10
    sta a:.loword(actors+Actor::magicLevels),y
    bra @announceLevel
@oddSpirit:
    lsr a
    sta z:<mxIndex
    ldy z:<mxIndex
    lda a:.loword(actors+Actor::magicLevels),y
    inc a
    sta a:.loword(actors+Actor::magicLevels),y
@announceLevel:
    lda z:<mxNewExp
    pha
    phx
    phy
    ldx z:<sourceActor
    jsl BattleMsg_QueueMagicSkillUp
    lda #$CF
    jsl Combat_PlaySoundFar
    ply
    sty z:<mxIndex
    plx
    pla
    sta z:<mxNewExp
@storeExp:
    ldy z:<sourceActor
    lda a:.loword(actors+Actor::spellSpirit),y
    sta z:<mxIndex
    ldy z:<mxIndex
    lda z:<mxNewExp
    sta a:.loword(actors+Actor::magicExp),y
    ldy z:<sourceActor
    rtl

; skillLevel / skillExp of the caster Y: for characters the spellSpirit nibble of magicLevels
; (high nibble for even spirits) and its magicExp; others byte 0 of both. Out: Y = sourceActor.
Spell_GetMagicLevel:
    lda a:.loword(actors+Actor::kindFlags),y
    bmi @character
    lda a:.loword(actors+Actor::magicLevels),y
    sta z:<skillLevel
    lda a:.loword(actors+Actor::magicExp),y
    sta z:<skillExp
    rts
@character:
    ldy z:<sourceActor
    sty z:<mxIndex
    lda a:.loword(actors+Actor::spellSpirit),y
    sta z:<mxIndex
    ldy z:<mxIndex
    lda a:.loword(actors+Actor::magicExp),y
    sta z:<skillExp
    lsr z:<mxIndex
    php
    ldy z:<mxIndex
    lda a:.loword(actors+Actor::magicLevels),y
    sta z:<mxLevelPair
    plp
    bcs @lowNibble
    lsr z:<mxLevelPair
    lsr z:<mxLevelPair
    lsr z:<mxLevelPair
    lsr z:<mxLevelPair
@lowNibble:
    lda z:<mxLevelPair
    .a8
    and #$0F
    sta z:<skillLevel
    ldy z:<sourceActor
    rts

; spellLevel of caster X = skillLevel; a character or boss at level 8 casts at 7 unless
; random(1-128) < skillExp.
Spell_SetCastLevel:
    lda a:.loword(actors+Actor::kindFlags),x
    .a8
    bit #ACTOR_KIND_BOSS|ACTOR_KIND_CHARACTER
    bne @characterOrBoss
@storeLevel:
    lda z:<skillLevel
    sta a:.loword(actors+Actor::spellLevel),x
    rts
@characterOrBoss:
    lda z:<skillLevel
    cmp #$08
    bne @storeCastLevel
    jsl Random_NextLong
    lsr a
    inc a
    cmp z:<skillExp
    bcc @storeLevel
    lda z:<skillLevel
    dec a
@storeCastLevel:
    sta a:.loword(actors+Actor::spellLevel),x
    rts
