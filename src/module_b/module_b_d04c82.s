; module_b/module_b_d04c82.s
; D0:4C82-D0:4ED0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export Spell_HitTarget, Spell_BeginCast, Spell_GainMagicExp

; A spell reaches a target. In: X = caster, Y = target. Far, entry Spell_HitTargetEntry.
; Unless the target has COMBAT_FLAG_WALL (and the spell is not Mana Magic or Dispel
; Magic), runs Spell_ApplyToTarget and returns A = 0. A Wall uses a charge and, when an
; opposing actor is within 240 pixels and RAM $00ED bit 7 is set, queues "Repelled the
; magic" and returns A = $FF, X = the actor the spell bounces to.
Spell_HitTarget:
    phd
    phb
    php
    jsl Combat_SetActorPairFar
    lda a:.loword(actors+Actor::kindFlags),x
    bpl @loc_D04C9B
    lda a:.loword(actors+Actor::status+1),x
    bpl @loc_D04C9B
    lda a:.loword(actors+Actor::combatFlags),x
    .a8
    ora #$08
    sta a:.loword(actors+Actor::combatFlags),x
@loc_D04C9B:
    lda a:.loword(actors+Actor::combatFlags),x
    bit #COMBAT_FLAG_WALL
    bne @loc_D04CB3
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
@loc_D04CB3:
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
@loc_D04CC8:
    cmp a:.loword(actors+Actor::spellTargets),y
    beq @reflect
    iny
    dex
    bne @loc_D04CC8
    bra @apply
@reflect:
    ldy z:<subjectActor
    ldx z:<sourceActor
    lda a:.loword(actors+Actor::wallCharges),y
    dec a
    sta a:.loword(actors+Actor::wallCharges),y
    bne @loc_D04CE8
    lda a:.loword(actors+Actor::combatFlags),y
    and #$FF ^ COMBAT_FLAG_WALL
    sta a:.loword(actors+Actor::combatFlags),y
@loc_D04CE8:
    lda a:.loword(actors+Actor::kindFlags),y
    bmi @loc_D04CF2
    ldx #$0000
    bra @loc_D04CF5
@loc_D04CF2:
    ldx #$0600
@loc_D04CF5:
    lda #$03
    sta z:<ram_7E03B2
    jsl Random_NextLong
    rep #$20
    .a16
    stx z:<goldWork
    and #$0003
    asl a
    asl a
    asl a
    sta z:<ram_7E03D4
    lda a:.loword(actors+Actor::xPos),y
    sta z:<ram_7E03AC
    lda a:.loword(actors+Actor::yPos),y
    sta z:<ram_7E03AE
    sep #$20
    .a8
@nextCandidate:
    rep #$20
    .a16
    lda z:<ram_7E03D4
    tax
    lda f:Spell_ReflectSlotOffsets,x
    clc
    adc z:<goldWork
    tax
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    cmp #$01
    bne @skipCandidate
    lda a:.loword(actors+Actor::status+1),x
    bmi @skipCandidate
    lda a:.loword(actors+Actor::kindFlags),x
    bit #$30
    bne @skipCandidate
    lda a:mapEntityMode
    bpl @skipCandidate
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),x
    sec
    sbc z:<ram_7E03AC
    bpl @loc_D04D4A
    eor #$FFFF
    inc a
@loc_D04D4A:
    sta z:<ram_7E03A8
    lda a:.loword(actors+Actor::yPos),x
    sec
    sbc z:<ram_7E03AE
    bpl @loc_D04D58
    eor #$FFFF
    inc a
@loc_D04D58:
    sta z:<ram_7E03AA
    clc
    adc z:<ram_7E03A8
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
    inc z:<ram_7E03CD
    inc z:<ram_7E03CD
    inc z:<ram_7E03D4
    inc z:<ram_7E03D4
    dec z:<ram_7E03B2
    bne @nextCandidate
    jmp @apply

Spell_ReflectSlotOffsets:
    .word $0000, $0200, $0400, $0000
    .word $0200, $0400, $0000, $0000
    .word $0400, $0200, $0000, $0000
    .word $0200, $0400, $0000, $0000

; Starts a cast: clears spellHitSlots, takes the magic level (Spell_GetMagicLevel), sets
; spellLevel and continues in Spell_CheckMpCost. In: X = caster. Far, entry
; Spell_BeginCastEntry. Out: A = $FF not enough MP.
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

; Magic experience for a character caster: 9 - skillLevel (halved unless RAM $00ED
; bit 7) to magicExp of spellSpirit; 100 raises the level nibble (up to the cap
; 7E:CFFC), "Magic Skill up", sound $CF. Y = caster.
Spell_GainMagicExp:
    lda a:.loword(actors+Actor::kindFlags),y
    bmi @loc_D04DD3
    rtl
@loc_D04DD3:
    jsr Spell_GetMagicLevel
    lda a:.loword(eventFlags+252)
    .a8
    cmp #$08
    bne @loc_D04DDE
    inc a
@loc_D04DDE:
    sta z:<ram_7E03A6
    lda z:<skillLevel
    cmp z:<ram_7E03A6
    bcc @loc_D04DEC
    lda z:<skillExp
    sta z:<ram_7E03A8
    bra @storeExp
@loc_D04DEC:
    lda #$09
    sec
    sbc z:<skillLevel
    sta z:<ram_7E03AC
    lda a:mapEntityMode
    bmi @loc_D04DFA
    lsr z:<ram_7E03AC
@loc_D04DFA:
    lda a:.loword(actors+Actor::spellSpirit),y
    sta z:<ram_7E03CC
    ldy z:<ram_7E03CC
    lda a:.loword(actors+Actor::magicExp),y
    sta z:<skillExp
    clc
    adc z:<ram_7E03AC
    sta z:<ram_7E03A8
    cmp #$64
    bcc @storeExp
    lda #$08
    cmp z:<skillLevel
    bne @levelUp
    lda #$63
    sta z:<ram_7E03A8
    jmp @storeExp
@levelUp:
    stz z:<ram_7E03A8
    inc z:<skillLevel
    ldy z:<sourceActor
    lda a:.loword(actors+Actor::spellSpirit),y
    bit #$01
    bne @loc_D04E39
    lsr a
    sta z:<ram_7E03CC
    ldy z:<ram_7E03CC
    lda a:.loword(actors+Actor::magicLevels),y
    clc
    adc #$10
    sta a:.loword(actors+Actor::magicLevels),y
    bra @loc_D04E45
@loc_D04E39:
    lsr a
    sta z:<ram_7E03CC
    ldy z:<ram_7E03CC
    lda a:.loword(actors+Actor::magicLevels),y
    inc a
    sta a:.loword(actors+Actor::magicLevels),y
@loc_D04E45:
    lda z:<ram_7E03A8
    pha
    phx
    phy
    ldx z:<sourceActor
    jsl BattleMsg_QueueMagicSkillUp
    lda #$CF
    jsl Combat_PlaySoundFar
    ply
    sty z:<ram_7E03CC
    plx
    pla
    sta z:<ram_7E03A8
@storeExp:
    ldy z:<sourceActor
    lda a:.loword(actors+Actor::spellSpirit),y
    sta z:<ram_7E03CC
    ldy z:<ram_7E03CC
    lda z:<ram_7E03A8
    sta a:.loword(actors+Actor::magicExp),y
    ldy z:<sourceActor
    rtl

; skillLevel / skillExp of the caster Y: the magicLevels nibble and magicExp of
; spellSpirit (characters) or byte 0 of both (others).
Spell_GetMagicLevel:
    lda a:.loword(actors+Actor::kindFlags),y
    bmi @loc_D04E7E
    lda a:.loword(actors+Actor::magicLevels),y
    sta z:<skillLevel
    lda a:.loword(actors+Actor::magicExp),y
    sta z:<skillExp
    rts
@loc_D04E7E:
    ldy z:<sourceActor
    sty z:<ram_7E03CC
    lda a:.loword(actors+Actor::spellSpirit),y
    sta z:<ram_7E03CC
    ldy z:<ram_7E03CC
    lda a:.loword(actors+Actor::magicExp),y
    sta z:<skillExp
    lsr z:<ram_7E03CC
    php
    ldy z:<ram_7E03CC
    lda a:.loword(actors+Actor::magicLevels),y
    sta z:<goldWork
    plp
    bcs @loc_D04EA3
    lsr z:<goldWork
    lsr z:<goldWork
    lsr z:<goldWork
    lsr z:<goldWork
@loc_D04EA3:
    lda z:<goldWork
    .a8
    and #$0F
    sta z:<skillLevel
    ldy z:<sourceActor
    rts

; spellLevel = skillLevel; characters and bosses at level 8 sometimes cast at 7.
Spell_SetCastLevel:
    lda a:.loword(actors+Actor::kindFlags),x
    .a8
    bit #$C0
    bne @loc_D04EB9
@loc_D04EB3:
    lda z:<skillLevel
    sta a:.loword(actors+Actor::spellLevel),x
    rts
@loc_D04EB9:
    lda z:<skillLevel
    cmp #$08
    bne @loc_D04ECC
    jsl Random_NextLong
    lsr a
    inc a
    cmp z:<skillExp
    bcc @loc_D04EB3
    lda z:<skillLevel
    dec a
@loc_D04ECC:
    sta a:.loword(actors+Actor::spellLevel),x
    rts
