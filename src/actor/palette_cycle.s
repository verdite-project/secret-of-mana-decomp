; actor/palette_cycle.s
; C1:C9F1-C1:CB38  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Character_LoadPalette8DIfCycling, Character_SetPaletteCycle, Actor_RestorePalettesOfY
.export Actor_ResetAttackIfActive, Actor_StopMotion, AnimScript_ExecCmdFar

; Called from Party_UpdateAttackGauge when the gauge step reaches $40: if the character's palette
; cycle runs (colorCycle bit 3), colorCycle = 8 and palette $8D is loaded through
; Character_LoadCyclePalette (bra); otherwise nothing. What palette $8D looks like is not checked.
; In: X = actor. RTL.
Character_LoadPalette8DIfCycling:
    lda a:.loword(actors+Actor::colorCycle),x
    .a8
    bit #$08
    bne @cycling
    rtl
@cycling:
    lda #$8D
    sta z:paletteLoadId
    lda #$08
    sta a:.loword(actors+Actor::colorCycle),x
    bra Character_LoadCyclePalette

; Starts or stops a character's palette cycle. Carry clear = start: palette $57/$5A/$5D for X =
; $0000/$0200/other (no object check here) into paletteLoadId and colorCycle+1 (base); colorCycle+2 =
; base+2, colorCycle+3 = base+1; colorCycle = $89, then Actor_LoadPaletteById. Carry set = stop: for characters only,
; Actor_RestorePalette when colorCycle bit 3. In: X = actor. Entered with jsl; RTL.
Character_SetPaletteCycle:
    bcc @start
    .i16
    cpx #3*.sizeof(Actor)
    bcs @return
    lda a:.loword(actors+Actor::colorCycle),x
    .a8
    bit #$08
    beq @stopDone
    jsr Actor_RestorePalette
@stopDone:
    sep #$20
@return:
    rtl
@start:
    lda #$57
    cpx #$0000
    beq @havePalette
    lda #$5A
    cpx #$0200
    beq @havePalette
    lda #$5D
@havePalette:
    sta z:paletteLoadId
    lda #$CD
    pha
    and #$03
    inc a
    clc
    adc z:paletteLoadId
    sta a:.loword(actors+Actor::colorCycle+2),x
    lda z:paletteLoadId
    sta a:.loword(actors+Actor::colorCycle+1),x
    inc a
    sta a:.loword(actors+Actor::colorCycle+3),x
    pla
    and #$04
    lsr a
    lsr a
    ora #$88
    sta a:.loword(actors+Actor::colorCycle),x

; Shared tail: Actor_LoadPaletteById with paletteLoadId; RTL.
Character_LoadCyclePalette:
    jsr Actor_LoadPaletteById
    sep #$20
    .a8
    rtl

; Actor_RestorePalettes for actor Y (keeps X and Y).
Actor_RestorePalettesOfY:
    phy
    phx
    tyx
    jsr Actor_RestorePalettes
    plx
    ply
    rts

; Actor_ResetAttackState when actionKind bit 7 is set; skipped for objects (X >= $0600) while
; objectSetupMode bit 7. In: X = actor.
Actor_ResetAttackIfActive:
    sep #$20
    .a8
    bit z:objectSetupMode
    bpl @testAttack
    .i16
    cpx #3*.sizeof(Actor)
    bcs @done
@testAttack:
    lda a:.loword(actors+Actor::actionKind),x
    bpl @done
    jsr Actor_ResetAttackState
@done:
    rts

; Stops actor X: Actor_ResetAttackState when actionKind bit 7, and again when chargeGauge is nonzero,
; Actor_RestorePalettes, clears zSpeed, animStepActive, xSpeed, ySpeed, diagonalMove and aiMoveActive and
; sets animKey = $FF. Objects while objectSetupMode bit 7 only get colorCycle and colorCycle2
; cleared. A 8-bit on exit.
Actor_StopMotion:
    sep #$20
    .a8
    bit z:objectSetupMode
    bpl @stopActor
    .i16
    cpx #3*.sizeof(Actor)
    bcc @stopActor
    stz a:.loword(actors+Actor::colorCycle2),x
    stz a:.loword(actors+Actor::colorCycle),x
    rts
@stopActor:
    lda a:.loword(actors+Actor::actionKind),x
    bpl @testCharge
    jsr Actor_ResetAttackState
@testCharge:
    lda a:.loword(actors+Actor::chargeGauge),x
    ora a:.loword(actors+Actor::chargeGauge+1),x
    beq @restorePalettes
    jsr Actor_ResetAttackState
@restorePalettes:
    jsr Actor_RestorePalettes
    stz a:.loword(actors+Actor::zSpeed),x
    stz a:.loword(actors+Actor::animStepActive),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    stz a:.loword(actors+Actor::diagonalMove),x
    stz a:.loword(actors+Actor::aiMoveActive),x
    lda #ANIM_KEY_RESTART
    sta a:.loword(actors+Actor::animKey),x
    rts

; Ends actor X's colour effects: Actor_RestorePalette when colorCycle bit 7 (not for objects while
; objectSetupMode bit 7), and baseColorSet reloaded (Actor_LoadColorSet) when colorCycle2 bit 7.
; Expects A 8-bit.
Actor_RestorePalettes:
    bit z:objectSetupMode
    bpl @testCycle
    .i16
    cpx #3*.sizeof(Actor)
    bcs @testColorSet
@testCycle:
    lda a:.loword(actors+Actor::colorCycle),x
    bpl @testColorSet
    jsr Actor_RestorePalette
    sep #$20
    .a8
@testColorSet:
    lda a:.loword(actors+Actor::colorCycle2),x
    bpl @done
    lda a:.loword(actors+Actor::baseColorSet),x
    jsr Actor_LoadColorSet
    sep #$20
@done:
    rts

; Clears chargeGauge, attackLevel and dashGaugeFlags; attackRecoveryTimer = (100 - agility) / 2 + 50.
; In: X = actor, A 8-bit.
Actor_ResetAttackState:
    stz a:.loword(actors+Actor::chargeGauge),x
    stz a:.loword(actors+Actor::chargeGauge+1),x
    stz a:.loword(actors+Actor::attackLevel),x
    .a8
    lda #$64
    sec
    sbc a:.loword(actors+Actor::agility),x
    lsr a
    clc
    adc #$32
    sta a:.loword(actors+Actor::attackRecoveryTimer),x
    stz a:.loword(actors+Actor::dashGaugeFlags),x
    rts

; Not referenced: redraws the objects for the menu (Oam_RedrawObjectsForMenuFar), waits for NMI, runs
; a spell effect (Fx_RunSpellEffectFar with the caller's X and Y), clears OAM and waits for NMI again.
Unused_Spell_RunEffectOverMenu:
    phb
    phy
    phx
    jsl Oam_RedrawObjectsForMenuFar
    sep #$20
    .a8
    lda #NMI_REQUEST_FRAME
    sta z:nmiRequest
@waitRedrawNmi:
    bit z:nmiRequest
    bne @waitRedrawNmi
    rep #$20
    .a16
    plx
    ply
    phx
    jsl Fx_RunSpellEffectFar
    plx
    jsl Oam_ClearFar
    plb
    sep #$20
    .a8
    lda #NMI_REQUEST_WAIT
    sta z:nmiRequest
@waitClearNmi:
    bit z:nmiRequest
    bne @waitClearNmi
    rts

; Far (Stub_AnimScript_ExecCmdFar): runs one animation-script command. In: A high byte = command, A
; low byte = its operand (-> animCmdOperands). Sets D = $0000, DB = $7E; commands below $B0 go to
; AnimScript_ExecCmd1Byte, the rest to AnimScript_ExecCmd2Byte. Restores P, D and DB; RTL.
AnimScript_ExecCmdFar:
    php
    phd
    phb
    rep #$20
    .a16
    pha
    lda #$0000
    tcd
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    pla
    sta z:animCmdOperands
    pla
    cmp #$B0
    bcs @twoByte
    jsl AnimScript_ExecCmd1Byte
    bra @done
@twoByte:
    jsl AnimScript_ExecCmd2Byte
@done:
    plb
    pld
    plp
    rtl
