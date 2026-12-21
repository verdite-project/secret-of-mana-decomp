; actor/attack.s
; C0:B21C-C0:B31F  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Character_ReleaseCharge, Actor_StartAttackFar, Actor_StartSwingFar, Character_StartSwing

; Attack button not held for the character with bit A (1, 2, 4): with a charge level (attackLevel)
; sets useAiTarget = 0 and falls through into Actor_StartAttack to release the charged attack;
; otherwise, when the actor is idle (actionKind 0) and chargeGauge is nonzero, clears the gauge and
; the HUD record (Hud_ClearCharacterRecord). Nothing while effectState = $40.
; In: A = character bit, 8-bit A. Out: X = actor offset ((A & 6) << 8), index 16-bit.
Character_ReleaseCharge:
    rep #$10
    .i16
    .a8
    and #$06
    xba
    lda #$00
    tax
    lda f:actors+Actor::effectState,x
    cmp #EFFECT_NUMBER
    beq @return
    lda f:actors+Actor::attackLevel,x
    bne @release
    lda f:actors+Actor::actionKind,x
    bne @return
    lda f:actors+Actor::chargeGauge,x
    beq @return
    lda #$00
    sta f:actors+Actor::chargeGauge,x
    brl Hud_ClearCharacterRecord
@return:
    rts
@release:
    stz z:useAiTarget

; Starts a charged attack for actor X when it is idle (effectState, weaponTrailActive, actionKind all
; zero): animKey = $FF, actionKind = ACTION_CHARGED_ATTACK, moveSkipDelay and padButtons = 0, xSpeed /
; ySpeed = 0, animId from AttackAnim_Choose (carry = bit 7 of useAiTarget, shifted out), then
; Actor_SetPaletteCycleOn. In: X = actor offset (16-bit index), 8-bit A, useAiTarget = $FF from the
; AI / 0 from the pad (Character_ReleaseCharge). DB = 0.
Actor_StartAttack:
    lda f:actors+Actor::effectState,x
    ora f:actors+Actor::weaponTrailActive,x
    ora f:actors+Actor::actionKind,x
    beq @start
    rts
@start:
    .a8
    lda #ANIM_KEY_RESTART
    sta f:actors+Actor::animKey,x
    lda #ACTION_CHARGED_ATTACK
    sta f:actors+Actor::actionKind,x
    lda #$00
    sta f:actors+Actor::moveSkipDelay,x
    sta f:actors+Actor::padButtons,x
    sta f:actors+Actor::xSpeed,x
    sta f:actors+Actor::ySpeed,x
    asl z:useAiTarget
    jsl AttackAnim_Choose
    sep #$20
    sta f:actors+Actor::animId,x
    jsr Actor_SetPaletteCycleOn
    rts

; Far entry (jml from Ai_RunAndApplyAction for AI_ACTION_ATTACK): useAiTarget = $FF, DB = 0, then
; Actor_StartAttack. In: X = actor. Returns with rtl.
Actor_StartAttackFar:
    .a8
    lda #$FF
    sta z:useAiTarget
    phb
    lda #$00
    pha
    plb
    jsr Actor_StartAttack
    plb
    rtl

; Far entry (jml from Ai_RunAndApplyAction for AI actions 3 and 6): DB = 0, then
; Actor_StartSwing. In: X = actor. Returns with rtl.
Actor_StartSwingFar:
    phb
    .a8
    lda #$00
    pha
    plb
    jsr Actor_StartSwing
    plb
    rtl

; Uncharged attack for the character with bit A (1, 2, 4): X = actor offset ((A & 6) << 8), then
; falls through into Actor_StartSwing. Entered with brl from Field_TryTalk when nothing to talk to
; was found. In: 8-bit A. Sets 16-bit index.
Character_StartSwing:
    rep #$10
    .i16
    .a8
    and #$06
    xba
    lda #$00
    tax

; Starts an uncharged attack (ACTION_SWING) for actor X when actionKind and weaponTrailActive are 0:
; animKey = $FF, moveSkipDelay = 0, speeds 0, animId from AttackAnim_Choose with carry clear (status
; STATUS_PYGMY: 0/1 alternating with frameCounter instead), Actor_SetPaletteCycleOn; then
; chargeGauge = 1 (the gauge starts filling), or, when attackRecoveryTimer is set, branches into
; Hud_ClearCharacterRecord. In: X = actor offset, 8-bit A, 16-bit index, DB = 0.
Actor_StartSwing:
    lda f:actors+Actor::actionKind,x
    ora f:actors+Actor::weaponTrailActive,x
    beq @start
    rts
@start:
    .a8
    lda #ANIM_KEY_RESTART
    sta f:actors+Actor::animKey,x
    lda #ACTION_SWING
    sta f:actors+Actor::actionKind,x
    lda #$00
    sta f:actors+Actor::moveSkipDelay,x
    sta f:actors+Actor::xSpeed,x
    sta f:actors+Actor::ySpeed,x
    lda f:actors+Actor::status+1,x
    bit #.hibyte(STATUS_PYGMY)
    beq @chooseAnim
    lda z:frameCounter
    lsr a
    and #$01
    bra @storeAnim
@chooseAnim:
    clc
    jsl AttackAnim_Choose
    sep #$20
@storeAnim:
    sta f:actors+Actor::animId,x
    jsr Actor_SetPaletteCycleOn
    lda f:actors+Actor::attackRecoveryTimer,x
    bne Hud_ClearCharacterRecord
    lda #$01
    sta f:actors+Actor::chargeGauge,x
    rts

; Resets the HUD record of the character in X (hudCharacters + 16 * slot): word +6 = $2817, bytes
; +0-+4 = 0. Out: Y = record offset.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Hud_ClearCharacterRecord:
    rep #$20
    .a16
    txa
    xba
    asl a
    asl a
    asl a
    tay
    lda #$2817
    sta a:hudCharacters+6,y
    lda #$0000
    sta a:hudCharacters,y
    sta a:hudCharacters+2,y
    sta a:hudCharacters+3,y
    sep #$20
    .a8
    rts

; Character_SetPaletteCycle with carry set and DB = $7E (the attack palette effect).
; In: X = actor. Preserves DB.
Actor_SetPaletteCycleOn:
    phb
    .a8
    lda #$7E
    pha
    plb
    sec
    jsl Character_SetPaletteCycle
    plb
    rts
