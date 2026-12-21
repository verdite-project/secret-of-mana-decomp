; magic/missiles.s
; C1:8898-C1:924C  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Spell_SetMissileStartOffset, Spell_StartCasting, Spell_SteerMissiles, Spell_RotateMissiles
.export Spell_SetupMissiles, Spell_HitAllTargets, Spell_UpdateMissiles, Effect_RestoreActorGraphics
.export Spell_GetTripleSprite, Spell_GetMissileSprite, Effect_MoveOnTarget

; Puts actor X's effect point 24 pixels in front of it by facing: effectX = -24/+24 (left/right)
; or effectY = -24/+24 (up/down), the other coordinate 0. A 16-bit on exit.
Spell_SetMissileStartOffset:
    sep #$20
    .a8
    lda #$00
    xba
    lda a:.loword(actors+Actor::facing),x
    rep #$20
    .a16
    beq @up
    bmi @left
    dec a
    beq @down
    lda #$0018
    bra @storeX
@left:
    lda #$FFE8
@storeX:
    sta a:.loword(actors+Actor::effectX),x
    stz a:.loword(actors+Actor::effectY),x
    rts
@down:
    lda #$0018
    bra @storeY
@up:
    lda #$FFE8
@storeY:
    sta a:.loword(actors+Actor::effectY),x
    stz a:.loword(actors+Actor::effectX),x
    rts

; Starts casting (EFFECT_CASTING) for actor X (AI_ACTION_CAST path of Ai_RunAndApplyAction, the
; menu path, Spell_CastFar). Does nothing while partyScriptControl bit 7, when X is
; eventTriggerActor of a running event, when slotState is 0 or negative, or when an effect runs.
; castFlags = spellLevel & $0F, + $80 if spellTargets+1/+2 name another target; pendingSpellHit
; = 0. Objects: Spell_SetMissileStartOffset. Characters: effectColorSet $CE (slot 2: $CF), actionKind
; $40, animKey $FF, animId $94, speeds 0, common tiles and colours. Out: X = effectActor, A 8-bit.
Spell_StartCasting:
    sep #$20
    .a8
    stx z:effectActor
    bit z:partyScriptControl
    bmi @cannotCast
    lda z:eventState
    beq @testSlot
    cpx z:eventTriggerActor
    beq @cannotCast
@testSlot:
    lda a:.loword(actors+Actor::slotState),x
    beq @cannotCast
    bmi @cannotCast
    lda a:.loword(actors+Actor::effectState),x
    beq @start
@cannotCast:
    rts
@start:
    stz a:.loword(actors+Actor::castFlags),x
    lda a:.loword(actors+Actor::spellTargets+1),x
    ora a:.loword(actors+Actor::spellTargets+2),x
    and #$07
    beq @storeLevel
    lda #$80
    sta a:.loword(actors+Actor::castFlags),x
@storeLevel:
    lda a:.loword(actors+Actor::spellLevel),x
    and #$0F
    ora a:.loword(actors+Actor::castFlags),x
    sta a:.loword(actors+Actor::castFlags),x
    stz a:.loword(actors+Actor::pendingSpellHit),x
    .i16
    cpx #3*.sizeof(Actor)
    bcc @character
    jsr Spell_SetMissileStartOffset
    sep #$20
    lda #EFFECT_CASTING
    sta a:.loword(actors+Actor::effectState),x
    rep #$10
    ldx z:effectActor
    rts
@character:
    sep #$20
    lda #$CE
    cpx #$0400
    bcc @storeColorSet
    inc a
@storeColorSet:
    sta a:.loword(actors+Actor::effectColorSet),x
    lda #$40
    sta a:.loword(actors+Actor::actionKind),x
    lda #ANIM_KEY_RESTART
    sta a:.loword(actors+Actor::animKey),x
    lda #$94
    sta a:.loword(actors+Actor::animId),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    stz a:.loword(actors+Actor::zSpeed),x
    lda #EFFECT_CASTING
    sta a:.loword(actors+Actor::effectState),x
    jsr Effect_LoadCommonTiles
    jsr Actor_LoadEffectColorSet
    rep #$10
    ldx z:effectActor
    rts

; chainStepTimer = 5, then falls into Spell_SteerMissilesStep.
; Never runs: used only for missile kind 4, and no Stats_Spells record has kind 3 or 4.
Spell_SteerMissiles:
    .a8
    lda #$05
    sta a:.loword(actors+Actor::chainStepTimer),x

; Moves the missile chain one link toward its target: the link at chainSlot is placed at the
; previous link's effectX/effectY plus the screen distance to the target (missileSlots target of
; slot 0), clamped to +-30 per axis; chainSlot then steps $00/$10/$20. When the distance is under
; 8 on both axes or the target's slotState is 0 or negative, Spell_RecordPendingHit: carry set ->
; A becomes the target and the queued targets are cleared ($80); carry clear -> the next queued
; target moves up, or with none left the three slot kinds are cleared. In: X = caster.
; Never runs: reached only from Spell_SteerMissiles and Spell_RotateMissiles (missile kind 4).
Spell_SteerMissilesStep:
    lda a:.loword(actors+Actor::chainSlot),x
    sta z:chainSlotNew
    sec
    .a8
    sbc #$10
    bpl @storePrevSlot
    lda #$20
@storePrevSlot:
    sta z:chainSlotPrev
    stz z:chainSlotPrev+1
    stz z:chainSlotNew+1
    rep #$20
    .a16
    txa
    ora z:chainSlotPrev
    tay
    lda a:.loword(actors+Actor::effectX),y
    clc
    adc a:.loword(actors+Actor::screenX),x
    sta z:missileScreenX
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::screenY),x
    adc a:.loword(actors+Actor::effectY),y
    sta z:missileScreenY
    phy
    ldy a:.loword(actors+Actor::missileSlots+MissileSlot::target),x
    lda a:.loword(actors+Actor::typeRecord+4),y
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),y
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::screenY),y
    sec
    sbc z:missileScreenY
    sta z:chainDistY
    lda a:.loword(actors+Actor::screenX),y
    sec
    sbc z:missileScreenX
    sta z:chainDistX
    ply
    phx
    txa
    ora z:chainSlotNew
    tax
    lda z:chainDistX
    bpl @clampRightX
    cmp #$FFE2
    bcs @addX
    lda #$FFE2
    bra @addX
@clampRightX:
    cmp #$001E
    bcc @addX
    lda #$001E
@addX:
    clc
    adc a:.loword(actors+Actor::effectX),y
    sta a:.loword(actors+Actor::effectX),x
    lda z:chainDistY
    bpl @clampDownY
    cmp #$FFE2
    bcs @addY
    lda #$FFE2
    bra @addY
@clampDownY:
    cmp #$001E
    bcc @addY
    lda #$001E
@addY:
    clc
    adc a:.loword(actors+Actor::effectY),y
    sta a:.loword(actors+Actor::effectY),x
    plx
    sep #$20
    .a8
    lda a:.loword(actors+Actor::chainSlot),x
    clc
    adc #$10
    cmp #$30
    bcc @storeSlot
    lda #$00
@storeSlot:
    sta a:.loword(actors+Actor::chainSlot),x
    rep #$20
    .a16
    lda z:chainDistX
    bpl @absX
    eor #$FFFF
@absX:
    cmp #$0008
    bcs @notArrived
    lda z:chainDistY
    bpl @absY
    eor #$FFFF
@absY:
    cmp #$0008
    bcc @arrived
@notArrived:
    sep #$20
    .a8
    ldy a:.loword(actors+Actor::missileSlots+MissileSlot::target),x
    lda a:.loword(actors+Actor::slotState),y
    beq @arrived
    bmi @arrived
    rts
@arrived:
    ldy a:.loword(actors+Actor::missileSlots+MissileSlot::target),x
    phx
    jsr Spell_RecordPendingHit
    plx
    stx z:effectActor
    bcs @storeNewTarget
    rep #$20
    .a16
    lda a:.loword(actors+Actor::missileSlots+$10+MissileSlot::target),x
    bpl @nextTarget
    stz a:.loword(actors+Actor::missileSlots+MissileSlot::kind),x
    stz a:.loword(actors+Actor::missileSlots+$10+MissileSlot::kind),x
    stz a:.loword(actors+Actor::missileSlots+$20+MissileSlot::kind),x
    rts
@nextTarget:
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::target),x
    lda a:.loword(actors+Actor::missileSlots+$20+MissileSlot::target),x
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::target),x
    lda #$8000
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::target),x
    rts
@storeNewTarget:
    rep #$20
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::target),x
    sep #$20
    .a8
    lda #$80
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::target+1),x
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::target+1),x
    rts

; Lines up the three missiles in front of caster X: copies slot 0's kind word into slots 1-2,
; clears chainSlot and chainStepTimer, sets trailOffset $10/$08/$00 and trailBytesDelay 0/$0404/
; $0404, blanks 16 words of spritePieceBuffers+96 + X/2, and places slots 1-2 at 12 and 30 pixels
; beyond slot 0 along facing. The two tests at the start, which zero the kind of slot 1 / 2 when its target
; is slot 0's, are undone by that copy. Out: carry set. Reached by brl from Spell_SetupMissiles.
; Never runs: used only for missile kind 4, and no Stats_Spells record has kind 3 or 4.
Spell_SetupSpreadMissiles:
    lda a:.loword(actors+Actor::missileSlots+$20+MissileSlot::target+1),x
    cmp a:.loword(actors+Actor::missileSlots+MissileSlot::target+1),x
    bne @testSlot1
    stz a:.loword(actors+Actor::missileSlots+$20+MissileSlot::kind),x
@testSlot1:
    lda a:.loword(actors+Actor::missileSlots+$10+MissileSlot::target+1),x
    cmp a:.loword(actors+Actor::missileSlots+MissileSlot::target+1),x
    bne @copyRecords
    stz a:.loword(actors+Actor::missileSlots+$10+MissileSlot::kind),x
@copyRecords:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::kind),x
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::kind),x
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::kind),x
    stz a:.loword(actors+Actor::effectWork+30),x
    stz a:.loword(actors+Actor::chainSlot),x
    stz a:.loword(actors+Actor::missileSlots+$20+MissileSlot::trailOffset),x
    lda #$0008
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::trailOffset),x
    lda #$0010
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::trailOffset),x
    stz a:.loword(actors+Actor::missileSlots+MissileSlot::trailBytesDelay),x
    lda #$0404
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::trailBytesDelay),x
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::trailBytesDelay),x
    stz a:.loword(actors+Actor::chainStepTimer),x
    lda a:.loword(actors+Actor::effectX),x
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::posX),x
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::posX),x
    lda a:.loword(actors+Actor::missileSlots+$10+MissileSlot::posY),x
    sta a:.loword(actors+Actor::effectY),x
    txa
    lsr a
    tay
    lda #$0010
    sta z:streamWordsLeft
    lda #$CB00
@fillStream:
    sta a:.loword(spritePieceBuffers+96),y
    iny
    iny
    dec z:streamWordsLeft
    bne @fillStream
    sep #$20
    .a8
    lda #$00
    xba
    lda a:.loword(actors+Actor::facing),x
    rep #$20
    .a16
    beq @up
    bmi @left
    dec a
    beq @down
    lda a:.loword(actors+Actor::effectX),x
    clc
    adc #$000C
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::posX),x
    clc
    adc #$0012
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::posX),x
    bra @done
@left:
    lda a:.loword(actors+Actor::effectX),x
    sec
    sbc #$000C
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::posX),x
    sec
    sbc #$0012
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::posX),x
    bra @done
@up:
    lda a:.loword(actors+Actor::effectY),x
    sec
    sbc #$000C
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::posY),x
    sec
    sbc #$0012
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::posY),x
    bra @done
@down:
    lda a:.loword(actors+Actor::effectY),x
    clc
    adc #$000C
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::posY),x
    clc
    adc #$0012
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::posY),x
@done:
    sec
    rts

; Missile slot rotation: returns at once if slot 0's trailBytes & $7F is 0; else each slot's
; trailOffset += its trailBytes (mod $40), and slot 0's trailBytes passes to slots 1 and 2 through
; trailBytesDelay. When chainStepTimer counts down to 2 or 0, continues in
; Spell_SteerMissilesStep (brl). In: X = caster.
; Never runs: used only for missile kind 4, and no Stats_Spells record has kind 3 or 4.
Spell_RotateMissiles:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::trailBytes),x
    and #$007F
    bne @rotate
    rts
@rotate:
    clc
    adc a:.loword(actors+Actor::missileSlots+MissileSlot::trailOffset),x
    and #$003F
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::trailOffset),x
    lda a:.loword(actors+Actor::missileSlots+$10+MissileSlot::trailOffset),x
    clc
    adc a:.loword(actors+Actor::missileSlots+$10+MissileSlot::trailBytes),x
    and #$003F
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::trailOffset),x
    lda a:.loword(actors+Actor::missileSlots+$20+MissileSlot::trailOffset),x
    clc
    adc a:.loword(actors+Actor::missileSlots+$20+MissileSlot::trailBytes),x
    and #$003F
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::trailOffset),x
    sep #$20
    .a8
    lda a:.loword(actors+Actor::missileSlots+$20+MissileSlot::trailBytesDelay),x
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::trailBytes),x
    lda a:.loword(actors+Actor::missileSlots+$10+MissileSlot::trailBytes),x
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::trailBytesDelay),x
    lda a:.loword(actors+Actor::missileSlots+$10+MissileSlot::trailBytesDelay),x
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::trailBytes),x
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::trailBytes),x
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::trailBytesDelay),x
    lda a:.loword(actors+Actor::chainStepTimer),x
    beq @done
    dec a
    sta a:.loword(actors+Actor::chainStepTimer),x
    beq @steer
    cmp #$02
    beq @steer
@done:
    rts
@steer:
    brl Spell_SteerMissilesStep

; Sets up caster X's three missile slots: slot 1/2 posX = effectX +8/-8, posY = effectY +5/+8, slot 0
; effectY -= 8; every slot's kind = byte +1 of the caster's effect sub-record; castFlags level 8
; sets partyScriptControl bit 6; empty spellTargets+1/+2 take spellTargets+0; each slot's target =
; actor offset of (spellTargets+n & 7) - 1. Kind 0 or above 4: duplicate targets of slots 1-2 get
; target high byte $80 (none), carry clear (no missiles). Kind 4: Spell_SetupSpreadMissiles (brl).
; Kinds 1-3: delays 5/$0F/$19, maxSpeed $70, speed 0, headings from facing; carry set.
Spell_SetupMissiles:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::effectX),x
    clc
    adc #$0008
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::posX),x
    sec
    sbc #$0010
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::posX),x
    lda a:.loword(actors+Actor::effectY),x
    clc
    adc #$0005
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::posY),x
    adc #$0003
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::posY),x
    sec
    sbc #$0010
    sta a:.loword(actors+Actor::effectY),x
    stz a:.loword(actors+Actor::missileSlots+MissileSlot::fracX),x
    txy
    jsr Spell_GetCasterEffectBlock
    tax
    sep #$20
    .a8
    lda f:Stats_Spells+1,x
    tyx
    pha
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::kind),x
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::kind),x
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::kind),x
    lda a:.loword(actors+Actor::castFlags),x
    and #$0F
    cmp #$08
    bne @testTarget1
    lda #$40
    tsb z:partyScriptControl
@testTarget1:
    lda a:.loword(actors+Actor::spellTargets+1),x
    bne @testTarget2
    lda a:.loword(actors+Actor::spellTargets),x
    sta a:.loword(actors+Actor::spellTargets+1),x
@testTarget2:
    lda a:.loword(actors+Actor::spellTargets+2),x
    bne @countTargets
    lda a:.loword(actors+Actor::spellTargets),x
    sta a:.loword(actors+Actor::spellTargets+2),x
@countTargets:
    lda a:.loword(actors+Actor::spellTargets),x
    and #$07
    dec a
    asl a
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::target+1),x
    stz a:.loword(actors+Actor::missileSlots+MissileSlot::target),x
    lda a:.loword(actors+Actor::spellTargets+1),x
    and #$07
    dec a
    asl a
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::target+1),x
    stz a:.loword(actors+Actor::missileSlots+$10+MissileSlot::target),x
    lda a:.loword(actors+Actor::spellTargets+2),x
    and #$07
    dec a
    asl a
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::target+1),x
    stz a:.loword(actors+Actor::missileSlots+$20+MissileSlot::target),x
    pla
    bne @testSpread
@markDuplicates:
    lda a:.loword(actors+Actor::spellTargets),x
    cmp a:.loword(actors+Actor::spellTargets+2),x
    bne @testDuplicate1
    lda #$80
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::target+1),x
@testDuplicate1:
    lda a:.loword(actors+Actor::spellTargets),x
    cmp a:.loword(actors+Actor::spellTargets+1),x
    bne @directHit
    lda #$80
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::target+1),x
@directHit:
    clc
    rts
@testSpread:
    cmp #$04
    bne @testKind
    brl Spell_SetupSpreadMissiles
@testKind:
    bcs @markDuplicates
    lda #$05
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::delay),x
    lda #$0F
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::delay),x
    lda #$19
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::delay),x
    lda #$70
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::maxSpeed),x
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::maxSpeed),x
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::maxSpeed),x
    stz a:.loword(actors+Actor::missileSlots+MissileSlot::speed),x
    stz a:.loword(actors+Actor::missileSlots+$10+MissileSlot::speed),x
    stz a:.loword(actors+Actor::missileSlots+$20+MissileSlot::speed),x
    lda a:.loword(actors+Actor::facing),x
    bmi @facingLeft
    beq @facingUp
    cmp #FACING_DOWN
    beq @facingDown
    lda #$C0
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::heading),x
    lda #$00
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::heading),x
    lda #$40
    bra @storeThirdHeading
@facingLeft:
    lda #$C0
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::heading),x
    lda #$40
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::heading),x
    lda #$80
    bra @storeThirdHeading
@facingUp:
    lda #$C0
    bra @storeHeading
@facingDown:
    lda #$40
@storeHeading:
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::heading),x
    lda #$00
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::heading),x
    lda #$80
@storeThirdHeading:
    sta a:.loword(actors+Actor::missileSlots+$20+MissileSlot::heading),x
    sec
    rts

; Applies the spell at once (no missiles): X = effectActor; effectKind 8 and up first runs
; Fx_RunSpellEffectFar between Oam_RedrawObjectsForMenuFar and Oam_ClearFar. Clears effectState, then
; Spell_RecordPendingHit for the slot 0 target and the slot 1/2 targets that are not negative (a
; redirected hit, carry set, is recorded again on target A by Spell_HitTargetInA). A caster with its
; own pendingSpellHit bit 7 then gets Effect_StartOnTarget; a character caster with no effect left
; gets colorCycle2 = 0 and Effect_RestoreActorGraphics. In: effectActor = caster.
Spell_HitAllTargets:
    ldx z:effectActor
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectKind),x
    cmp #$08
    bcc @hitTargets
    pha
    phx
    jsl Oam_RedrawObjectsForMenuFar
    sep #$20
    plx
    pla
    stx z:effectActor
    jsl Fx_RunSpellEffectFar
    jsl Oam_ClearFar
    sep #$20
    ldx z:effectActor
@hitTargets:
    stz a:.loword(actors+Actor::effectState),x
    ldy a:.loword(actors+Actor::missileSlots+MissileSlot::target),x
    phx
    jsr Spell_RecordPendingHit
    rep #$10
    .i16
    plx
    bcc @secondTarget
    jsr Spell_HitTargetInA
@secondTarget:
    ldy a:.loword(actors+Actor::missileSlots+$10+MissileSlot::target),x
    bmi @testOnTarget
    phx
    jsr Spell_RecordPendingHit
    rep #$10
    plx
    bcc @thirdTarget
    jsr Spell_HitTargetInA
@thirdTarget:
    ldy a:.loword(actors+Actor::missileSlots+$20+MissileSlot::target),x
    bmi @testOnTarget
    phx
    jsr Spell_RecordPendingHit
    rep #$10
    plx
    bcc @testOnTarget
    jsr Spell_HitTargetInA
@testOnTarget:
    sep #$20
    lda a:.loword(actors+Actor::pendingSpellHit),x
    bpl @restoreCaster
    txy
    jmp Effect_StartOnTarget
@restoreCaster:
    cpx #3*.sizeof(Actor)
    bcs @done
    lda a:.loword(actors+Actor::effectState),x
    bne @done
    stz a:.loword(actors+Actor::colorCycle2),x
    jmp Effect_RestoreActorGraphics
@done:
    rts

; Records the redirected hit on target A: Y = A, Spell_RecordPendingHit; X preserved, X 16-bit.
Spell_HitTargetInA:
    tay
    phx
    jsr Spell_RecordPendingHit
    rep #$10
    .i16
    plx
    rts

; Spell hit by caster X on target Y. No hit (carry clear) when Y is an object outside
; mapEntityMode bit 7 or Y's slotState is 0 or negative. Calls Stub_Spell_HitTarget (A = slot 0
; target): a nonzero low byte returns at once with carry = (byte >= $80) and A = the X it returned.
; Otherwise records pendingSpellHit = $80, pendingSpellId, pendingSpellKind (effectKind),
; pendingSpellFlags (castFlags) and pendingSpellCaster = X on Y, and starts Effect_StartOnTarget
; when Y has no effect or a number pop-up (an on-target effect is first ended by
; Effect_RestoreTargetState); carry clear.
Spell_RecordPendingHit:
    sep #$20
    .a8
    bit z:mapEntityMode
    bmi @testSlot
    .i16
    cpy #3*.sizeof(Actor)
    bcc @testSlot
@notHit:
    clc
    rts
@testSlot:
    lda a:.loword(actors+Actor::slotState),y
    beq @notHit
    bmi @notHit
    rep #$20
    .a16
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::target),x
    phx
    phy
    jsl Stub_Spell_HitTarget
    rep #$20
    and #$00FF
    beq @record
    cmp #$0080
    txa
    ply
    plx
    rts
@record:
    ply
    plx
    sep #$20
    .a8
    lda #$80
    sta a:.loword(actors+Actor::pendingSpellHit),y
    lda a:.loword(actors+Actor::spellId),x
    sta a:.loword(actors+Actor::pendingSpellId),y
    lda a:.loword(actors+Actor::effectKind),x
    sta a:.loword(actors+Actor::pendingSpellKind),y
    lda a:.loword(actors+Actor::castFlags),x
    sta a:.loword(actors+Actor::pendingSpellFlags),y
    phx
    lda a:.loword(actors+Actor::effectState),y
    beq @startEffect
    cmp #EFFECT_NUMBER
    beq @startEffect
    cmp #EFFECT_ON_TARGET
    bne @busy
    jsr Effect_RestoreTargetState
    bra @startEffect
@busy:
    rep #$20
    .a16
    pla
    sta a:.loword(actors+Actor::pendingSpellCaster),y
    clc
    rts
@startEffect:
    rep #$20
    pla
    sta a:.loword(actors+Actor::pendingSpellCaster),y
    jsr Effect_StartOnTarget
    clc
    rts

; Per-frame missile step of caster X: while any slot's kind is set, Spell_UpdateMissileSlots (bra).
; With none left: colorCycle2 = 0; a pending spell hit on X (pendingSpellHit bit 7) starts
; Effect_StartOnTarget on X; otherwise effectState = 0 and characters, and objects in
; mapEntityMode bit 7, fall into Effect_RestoreActorGraphics.
Spell_UpdateMissiles:
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::kind),x
    ora a:.loword(actors+Actor::missileSlots+$10+MissileSlot::kind),x
    ora a:.loword(actors+Actor::missileSlots+$20+MissileSlot::kind),x
    beq @noMissiles
    bra Spell_UpdateMissileSlots
@noMissiles:
    rep #$20
    .a16
    sep #$20
    .a8
    stz a:.loword(actors+Actor::colorCycle2),x
    lda a:.loword(actors+Actor::pendingSpellHit),x
    bpl @endEffect
    txy
    jmp Effect_StartOnTarget
@endEffect:
    sep #$20
    stz a:.loword(actors+Actor::effectState),x
    .i16
    cpx #3*.sizeof(Actor)
    bcc Effect_RestoreActorGraphics
    bit z:mapEntityMode
    bpl Effect_RestoreGraphicsDone

; Reloads actor X's normal graphics and colour set after an effect (Actor_LoadWeaponGraphicsFar),
; except for objects while objectSetupMode bit 7 (Effect_FlagSetupObjectRestore). In: X = actor.
; Out: X = effectActor, X 16-bit.
Effect_RestoreActorGraphics:
    sep #$20
    .a8
    .i16
    cpx #3*.sizeof(Actor)
    bcc @reload
    bit z:objectSetupMode
    bmi Effect_FlagSetupObjectRestore
@reload:
    jsl Actor_LoadWeaponGraphicsFar
    rep #$10
    ldx z:effectActor

; rts shared with Spell_UpdateMissiles (objects outside mapEntityMode bit 7).
Effect_RestoreGraphicsDone:
    rts

; Set-up interpreter objects (objectSetupMode bit 7, X >= $0600) skip the weapon-graphics reload;
; instead slotState+1 = 2 (Effect_EndNumberPopup stores 1 there in the same mode).
Effect_FlagSetupObjectRestore:
    .a8
    lda #$02
    sta a:.loword(actors+Actor::slotState+1),x
    rts

; Runs Spell_UpdateMissile for slots Y = 0, $10, $20 (the last by falling through); nothing when
; effectKind = 4 (spread missiles move through Spell_SteerMissiles). In: X = caster.
Spell_UpdateMissileSlots:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectKind),x
    cmp #$04
    bne @updateSlots
    rts
@updateSlots:
    .i16
    ldy #$0000
    jsr Spell_UpdateMissile
    ldy #$0010
    jsr Spell_UpdateMissile
    ldy #$0020

; Moves missile slot Y of caster X: nothing while its kind is 0; counts its delay down first; then
; speed += 2 up to maxSpeed. A target whose slotState is 0 or negative ends the slot (kind 0).
; Otherwise Spell_SteerTowardTarget: still flying -> heading, fracX/fracY and effectX/effectY
; advance; arrived -> Spell_RecordPendingHit (redirected: target = A; else kind = 0).
Spell_UpdateMissile:
    sty z:missileSlotOffset
    rep #$20
    .a16
    txa
    ora z:missileSlotOffset
    tay
    sep #$20
    .a8
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::kind),y
    beq @done
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::delay),y
    beq @move
    dec a
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::delay),y
@done:
    rts
@move:
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::speed),y
    cmp a:.loword(actors+Actor::missileSlots+MissileSlot::maxSpeed),y
    bcs @testTarget
    inc a
    inc a
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::speed),y
@testTarget:
    phy
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::target+1),y
    xba
    lda #$00
    tay
    lda a:.loword(actors+Actor::slotState),y
    beq @targetGone
    bpl @steer
@targetGone:
    lda #$00
    ply
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::kind),y
    rts
@steer:
    ply
    rep #$20
    .a16
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::heading),y
    sta z:missileHeading
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::fracX),y
    and #$0F0F
    sta z:missileFracX
    lda a:.loword(actors+Actor::effectX),y
    clc
    adc a:.loword(actors+Actor::screenX),x
    sta z:missileScreenX
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::screenY),x
    clc
    adc a:.loword(actors+Actor::effectY),y
    sta z:missileScreenY
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::target),y
    phy
    tay
    jsr Spell_SteerTowardTarget
    ply
    bcc @arrived
    rep #$20
    lda z:missileHeading
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::heading),y
    lda z:missileFracX
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::fracX),y
    lda z:missileStepX
    clc
    adc a:.loword(actors+Actor::effectX),y
    sta a:.loword(actors+Actor::effectX),y
    lda z:missileStepY
    clc
    adc a:.loword(actors+Actor::effectY),y
    sta a:.loword(actors+Actor::effectY),y
    rts
@arrived:
    rep #$20
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::target),y
    phy
    phx
    tay
    jsr Spell_RecordPendingHit
    bcs @nextTarget
    plx
    ply
    sep #$20
    .a8
    lda #$00
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::kind),y
    rts
@nextTarget:
    plx
    ply
    rep #$20
    .a16
    sta a:.loword(actors+Actor::missileSlots+MissileSlot::target),y
    rts

; Steers a missile toward target Y. Measures from (missileScreenX, missileScreenY) to the target's
; top; when the larger leg's low byte is below $18 returns carry clear (arrived). Else, from speed $20
; up, turns missileHeading toward the Math_AtanTable angle by max(3, (~leg) >> 5) (snaps when the
; difference is -5..+4), and computes missileStepX/Y = speed * SineQuarterTable / 2 >> 8 plus fraction
; (missileFracX/Y), / 8, signed by quadrant (odd quadrants, missileHeading bit 6, swap the sine and
; cosine). Out: carry set. In: X = caster, missileHeading/missileSpeed, missileFracX/Y.
Spell_SteerTowardTarget:
    sep #$20
    .a8
    rep #$20
    .a16
    lda a:.loword(actors+Actor::typeRecord+4),y
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),y
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::screenY),y
    sec
    sbc z:missileScreenY
    sta z:steerDistY
    lda a:.loword(actors+Actor::screenX),y
    sec
    sbc z:missileScreenX
    sta z:steerDistX
    bpl @targetRight
    eor #$FFFF
    inc a
    sta z:steerDistX
    lda z:steerDistY
    bmi @leftUp
    lda #$0040
    bra @swapAxes
@leftUp:
    eor #$FFFF
    inc a
    sta z:steerDistY
    lda #$0080
    bra @storeQuadrant
@targetRight:
    lda z:steerDistY
    bpl @rightDown
    eor #$FFFF
    inc a
    sta z:steerDistY
    lda #$00C0
@swapAxes:
    pha
    lda z:steerDistX
    pha
    lda z:steerDistY
    sta z:steerAdjacentLeg
    pla
    sta z:steerOppositeLeg
    pla
    bra @storeQuadrant
@rightDown:
    lda #$0000
@storeQuadrant:
    sta z:steerTargetAngle
    lda z:steerOppositeLeg
    cmp z:steerAdjacentLeg
    bcc @divide
    pha
    lda z:steerAdjacentLeg
    sta z:steerOppositeLeg
    pla
    sta z:steerAdjacentLeg
    lda #$8000
    tsb z:steerTargetAngle
    lda z:steerMinorDist
@divide:
    asl a
    asl a
    asl a
    asl a
    sta f:WRDIVL
    sep #$20
    .a8
    lda z:steerMajorDist
    cmp #$18
    bcs @farEnough
    clc
    rts
@farEnough:
    sta f:WRDIVB
    eor #$FF
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$03
    bcs @storeTurnStep
    lda #$03
@storeTurnStep:
    sta z:steerTurnStep
    lda #$00
    xba
    lda f:RDDIVL
    cmp #$11
    bcc @lookupAngle
    lda #$10
@lookupAngle:
    phx
    tax
    lda z:missileSpeed
    cmp #$20
    bcc @computeSteps
    lda f:Math_AtanTable,x
    bit z:steerTargetAngle+1
    bpl @addQuadrant
    eor #$3F
@addQuadrant:
    ora z:steerTargetAngle
    sec
    sbc z:missileHeading
    beq @computeSteps
    bpl @turnPositive
    cmp #$FB
    bcs @snapToTarget
    lda z:missileHeading
    sec
    sbc z:steerTurnStep
    sta z:missileHeading
    bra @computeSteps
@turnPositive:
    cmp #$05
    bcc @addTurn
    lda z:steerTurnStep
@snapToTarget:
    clc
@addTurn:
    adc z:missileHeading
    sta z:missileHeading
@computeSteps:
    lda z:missileSpeed
    sta f:WRMPYA
    rep #$20
    .a16
    lda z:missileHeading
    and #$003F
    asl a
    asl a
    asl a
    tax
    phy
    eor #$01FE
    inc a
    inc a
    tay
    bit z:missileHeading-1              ; 16-bit bit: V = missileHeading bit 6 (odd quadrant: sine and cosine swap)
    bvc @readSine
    phy
    phx
    ply
    plx
@readSine:
    lda f:SineQuarterTable,x
    lsr a
    sta z:steerSineY
    tyx
    lda f:SineQuarterTable,x
    lsr a
    ply
    plx
    sep #$20
    .a8
    sta f:WRMPYB
    lda #$00
    xba
    bit z:missileHeading
    bpl @testXQuadrant
    bvs @positiveX
    bvc @negativeX
@testXQuadrant:
    bvc @positiveX
@negativeX:
    lda f:RDMPYH
    clc
    adc z:missileFracX
    sta z:missileFracX
    lsr a
    lsr a
    lsr a
    rep #$20
    .a16
    eor #$FFFF
    inc a
    bra @storeStepX
@positiveX:
    lda f:RDMPYH
    clc
    adc z:missileFracX
    sta z:missileFracX
    lsr a
    lsr a
    lsr a
    rep #$20
@storeStepX:
    sta z:missileStepX
    sep #$20
    .a8
    lda z:steerSineY
    sta f:WRMPYB
    lda #$00
    xba
    bit z:missileHeading
    bpl @positiveY
    lda f:RDMPYH
    clc
    adc z:missileFracY
    sta z:missileFracY
    lsr a
    lsr a
    lsr a
    rep #$20
    .a16
    eor #$FFFF
    inc a
    bra @storeStepY
@positiveY:
    lda f:RDMPYH
    clc
    adc z:missileFracY
    sta z:missileFracY
    lsr a
    lsr a
    lsr a
    rep #$20
@storeStepY:
    sta z:missileStepY
    sec
    rts

; Arctangent table: atan(i / 16) for i = 0..16 in 1/256 turns ($20 = 45 degrees);
; used by Spell_SteerTowardTarget.
Math_AtanTable:
    .byte $00, $02, $05, $07, $0A, $0C, $0E, $10, $13, $15, $16, $18, $1A, $1B, $1D, $1E
    .byte $20

; Far (Spell_DrawMissileSprites): piece list for kind-3 missiles of actor drawActor. Unless the
; three slots' kinds OR to exactly 3 returns carry clear. Copies the x, y word of piece 27
; (spritePieceBuffers+108) into pieces 24-26 (their other two bytes are kept), sets drawOriginX/Y 24 pixels in front of the actor by facing (Y at its top),
; then Spell_OffsetTriplePiece for slots 0/$10/$20. Out: X = spritePieceBuffers address of piece
; 24 ($C060 | drawActor / 2), A = drawPieceCount, carry set if at least one piece. RTL.
; Everything after the first test never runs: no Stats_Spells record has kind 3, and all three slots get one kind.
Spell_GetTripleSprite:
    sep #$20
    .a8
    ldx z:drawActor
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::kind),x
    ora a:.loword(actors+Actor::missileSlots+$10+MissileSlot::kind),x
    ora a:.loword(actors+Actor::missileSlots+$20+MissileSlot::kind),x
    cmp #$03
    beq @threeMissiles
    clc
    rtl
@threeMissiles:
    rep #$20
    .a16
    txa
    lsr a
    tay
    lda a:.loword(spritePieceBuffers+108),y
    sta a:.loword(spritePieceBuffers+96),y
    sta a:.loword(spritePieceBuffers+100),y
    sta a:.loword(spritePieceBuffers+104),y
    lda #$0000
    sep #$20
    .a8
    lda a:.loword(actors+Actor::facing),x
    rep #$20
    .a16
    beq @up
    bmi @left
    dec a
    beq @down
    lda #$0018
    bra @horizontalOffset
@left:
    lda #$FFE8
@horizontalOffset:
    .i16
    ldy #$0000
    bra @addScreenX
@down:
    ldy #$0018
    bra @verticalOffset
@up:
    ldy #$FFE8
@verticalOffset:
    lda #$0000
@addScreenX:
    clc
    adc a:.loword(actors+Actor::screenX),x
    sta z:drawOriginX
    sty z:drawOriginY
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    sec
    adc z:drawOriginY
    clc
    adc a:.loword(actors+Actor::screenY),x
    sta z:drawOriginY
    rep #$20
    stz z:drawPieceCount
    lda z:drawActor
    lsr a
    ora #$0060
    tax
    ldy z:drawActor
    jsr Spell_OffsetTriplePiece
    rep #$20
    lda z:drawActor
    ora #$0010
    tay
    jsr Spell_OffsetTriplePiece
    rep #$20
    lda z:drawActor
    ora #$0020
    tay
    jsr Spell_OffsetTriplePiece
    rep #$20
    lda z:drawActor
    lsr a
    ora #$C060
    tax
    lda z:drawPieceCount
    cmp #$0001
    rtl

; Places one kind-3 missile piece at X (x, y bytes) for slot Y (drawActor + 0/$10/$20) when the
; slot's delay is 0, kind 3 and speed below $50: slot 0 y -8, slot $10 x +8 / y +5, slot $20 x -8 /
; y +8; then drawPieceCount++ and X += 4. Otherwise nothing.
; Never runs: used only for kind-3 missiles, and no Stats_Spells record has kind 3 or 4.
Spell_OffsetTriplePiece:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::delay),y
    bne @done
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::kind),y
    cmp #$03
    beq @active
@done:
    rts
@active:
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::speed),y
    cmp #$50
    bcs @done
    tya
    beq @firstPiece
    cmp #$10
    beq @secondPiece
    lda a:.loword(spritePieceBuffers),x
    sec
    sbc #$08
    sta a:.loword(spritePieceBuffers),x
    lda a:.loword(spritePieceBuffers+1),x
    clc
    adc #$08
    bra @storeY
@secondPiece:
    lda a:.loword(spritePieceBuffers),x
    clc
    adc #$08
    sta a:.loword(spritePieceBuffers),x
    lda a:.loword(spritePieceBuffers+1),x
    clc
    adc #$05
    bra @storeY
@firstPiece:
    lda a:.loword(spritePieceBuffers+1),x
    sec
    sbc #$08
@storeY:
    sta a:.loword(spritePieceBuffers+1),x
    inc z:drawPieceCount
    inx
    inx
    inx
    inx
    rts

; Far (Spell_DrawMissileSprites): piece list for missile slot Y (drawActor + 0/$10/$20). Carry clear
; for kind 0, kinds 1-3 still in their delay, and kinds above 4. Sets drawOriginX/Y from the slot's
; effectX/effectY; X = $C000 | drawActor / 2. Kind 1: drawPieceCount = effectPieceCount & $0F, carry
; = count nonzero. Kinds 2-3: 3 pieces at X + Spell_GetMissileFrameOffset(heading), carry set.
; Kind 4: X += trailOffset, count = trailBytes >> 2, carry = count nonzero. RTL.
Spell_GetMissileSprite:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::kind),y
    beq @none
    cmp #$04
    bcs @hasSprite
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::delay),y
    beq @hasSprite
@none:
    clc
    rtl
@hasSprite:
    rep #$20
    .a16
    ldx z:drawActor
    lda a:.loword(actors+Actor::effectPieceCount),x
    and #$000F
    sta z:drawPieceCount
    lda a:.loword(actors+Actor::effectX),y
    clc
    adc a:.loword(actors+Actor::screenX),x
    sta z:drawOriginX
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::effectY),y
    adc a:.loword(actors+Actor::screenY),x
    sta z:drawOriginY
    lda z:drawActor
    lsr a
    ora #$C000
    tax
    sep #$20
    .a8
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::kind),y
    cmp #$01
    bne @notKind1
    lda z:drawPieceCount
    beq @noPieces
    sec
    rtl
@noPieces:
    clc
    rtl
@notKind1:
    cmp #$04
    bcs @kind4Up
    lda #$03
    sta z:drawPieceCount
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::heading),y
    jsr Spell_GetMissileFrameOffset
    sec
    rtl
@kind4Up:
    bne @kindAbove4
    rep #$20
    .a16
    lda z:drawActor
    lsr a
    ora a:.loword(actors+Actor::missileSlots+MissileSlot::trailOffset),y
    ora #$C000
    tax
    sep #$20
    .a8
    lda a:.loword(actors+Actor::missileSlots+MissileSlot::trailBytes),y
    lsr a
    lsr a
    sta z:drawPieceCount
    beq @noneLeft
    sec
    rtl
@noneLeft:
    clc
    rtl
@kindAbove4:
    clc
    rtl

; X |= piece-list offset for heading A, in eight $20-wide sectors centred on $00, $20, ... $E0:
; $18, $48, $24, $54, $3C, $30, none (sector $C0), $0C. In: A 8-bit. Out: X.
Spell_GetMissileFrameOffset:
    .a8
    cmp #$10
    bcs @from10
    bra @sector0
@from10:
    cmp #$30
    bcs @from30
    bra @sector1
@from30:
    cmp #$50
    bcs @from50
    bra @sector2
@from50:
    cmp #$70
    bcs @from70
    bra @sector3
@from70:
    cmp #$90
    bcs @from90
    bra @sector4
@from90:
    cmp #$B0
    bcs @fromB0
    bra @sector5
@fromB0:
    cmp #$D0
    bcs @fromD0
    bra @sector6NoOffset
@fromD0:
    cmp #$F0
    bcs @sector0
    bra @sector7
@sector0:
    lda #$18
    bra @addOffset
@sector1:
    lda #$48
    bra @addOffset
@sector2:
    lda #$24
    bra @addOffset
@sector3:
    lda #$54
    bra @addOffset
@sector4:
    lda #$3C
    bra @addOffset
@sector5:
    lda #$30
    bra @addOffset
@sector6NoOffset:
    rts
@sector7:
    lda #$0C
@addOffset:
    rep #$20
    .a16
    and #$00FF
    sta z:frameOffsetBits
    txa
    ora z:frameOffsetBits
    tax
    rts

; Moves actor X's on-target effect by its own speed: every effectMoveDelay + 1 frames (each frame
; when 0; effectMoveTimer counts) effectX += effectSpeedX and effectY += effectSpeedY (sign-magnitude
; bytes). Then pieceAnimFlags bit 7 -> Sprite_StepPieceMorph; bit 6 -> Actor_StepSwingArcFar for
; effectKind 5, else pieceAnimCount++. In: A 8-bit, X = actor.
Effect_MoveOnTarget:
    lda a:.loword(actors+Actor::effectMoveDelay),x
    beq @applyXSpeed
    dec a:.loword(actors+Actor::effectMoveTimer),x
    bpl @testMorph
    sta a:.loword(actors+Actor::effectMoveTimer),x
@applyXSpeed:
    lda a:.loword(actors+Actor::effectSpeedX),x
    beq @applyYSpeed
    .a8
    cmp #$80
    rep #$20
    .a16
    bcc @positiveX
    and #$007F
    eor #$FFFF
    inc a
    bra @addX
@positiveX:
    and #$007F
@addX:
    clc
    adc a:.loword(actors+Actor::effectX),x
    sta a:.loword(actors+Actor::effectX),x
@applyYSpeed:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectSpeedY),x
    beq @testMorph
    cmp #$80
    rep #$20
    .a16
    bcc @positiveY
    and #$007F
    eor #$FFFF
    inc a
    bra @addY
@positiveY:
    and #$007F
@addY:
    clc
    adc a:.loword(actors+Actor::effectY),x
    sta a:.loword(actors+Actor::effectY),x
@testMorph:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::pieceAnimFlags),x
    bpl @testSwing
    jsl Sprite_StepPieceMorph
    rts
@testSwing:
    bit #$40
    beq @done
    lda a:.loword(actors+Actor::effectKind),x
    cmp #$05
    beq @swingArc
    inc a:.loword(actors+Actor::pieceAnimCount),x
@done:
    rts
@swingArc:
    jsl Actor_StepSwingArcFar
    rts
