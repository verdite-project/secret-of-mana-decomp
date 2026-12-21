; bosses/mana_beast.s
; C2:8F20-C2:98DA
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export ManaBeast_UnpackPhase2Graphics, ManaBeast_Update

; Set-up script routine of type $7F (`run code:C28F20` in phase 2): unpacks graphics entry $19 to high
; VRAM, or $18 when the Mana Beast record's ManaBeast::phase ($E600 + $B6) is set
; (Setup_UnpackEntryToVramHigh).
ManaBeast_UnpackPhase2Graphics:
    lda a:.loword(actors+3*.sizeof(Actor)+ManaBeast::phase)
    bne @secondSet
    .a16
    lda #$0019
    jsr Setup_UnpackEntryToVramHigh
    rts
@secondSet:
    lda #$0018
    jsr Setup_UnpackEntryToVramHigh
    rts

; Handler of the Mana Beast (set-up type $7F): refills MP, M7SEL = $C0, setupBgUploadMode 2, then
; ManaBeast_States[state] (21 states; the flow is in docs/modules/bosses.md).
ManaBeast_Update:
    .a16
    lda #$6363
    sta a:Actor::mp,x
    sep #$20
    .a8
    lda #M7SEL_OUTSIDE_TILE0
    sta f:M7SEL
    rep #$20
    .a16
    lda #$0002
    sta a:setupBgUploadMode
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ManaBeast_States),x)

ManaBeast_States:
    .addr .loword(ManaBeast_Start)
    .addr .loword(ManaBeast_ZoomOutOfView)
    .addr .loword(ManaBeast_WaitTurnAnim)
    .addr .loword(ManaBeast_StartDive)
    .addr .loword(ManaBeast_DiveAtParty)
    .addr .loword(ManaBeast_ShrinkAway)
    .addr .loword(ManaBeast_DescendFromTop)
    .addr .loword(ManaBeast_FlyAcross)
    .addr .loword(ManaBeast_StartFlyIn)
    .addr .loword(ManaBeast_RecoverFromDive)
    .addr .loword(ManaBeast_StartFall)
    .addr .loword(ManaBeast_Hover)
    .addr .loword(ManaBeast_ShrinkToRise)
    .addr .loword(ManaBeast_AscendFromBottom)
    .addr .loword(ManaBeast_ShowRisingForm)
    .addr .loword(ManaBeast_ShowFlyByForm)
    .addr .loword(ManaBeast_FinalZoom)
    .addr .loword(ManaBeast_RestartFlyIn)
    .addr .loword(ManaBeast_CheckDefeated)
    .addr .loword(ManaBeast_DeathBurst)
    .addr .loword(ManaBeast_TriggerDefeatEvent)

; State 0: frame bank $C7, slotState 1, Actor::layerFlags = 2, M7SEL, matrix; allocates ManaBeastGlow_Update
; and DialogueAnchor_Update; next state 8.
ManaBeast_Start:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #MANABEAST_START_FLY_IN
    sta a:SetupObject::state,x
    lda #$0002
    sta a:Actor::layerFlags,x
    sep #$20
    .a8
    lda #M7SEL_OUTSIDE_TILE0
    sta f:M7SEL
    rep #$20
    .a16
    jsr ManaBeast_UpdateMatrix
    .i16
    ldx #.loword(ManaBeastGlow_Update)
    ldy #SETUPOBJ_FIXED_SCREEN_Y|SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$101
    jsr SetupObj_Allocate
    ldx #.loword(DialogueAnchor_Update)
    ldy #SETUPOBJ_FIXED_SCREEN_Y|SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT|$200
    jsr SetupObj_Allocate
    clc
    rts

; State 1: scale + $20 until $800 (flies off), then hidden (slotState 0), scale $200, script $111, state 2.
ManaBeast_ZoomOutOfView:
    ldx z:<setupCurObject
    lda a:ManaBeast::scale,x
    clc
    .a16
    adc #$0020
    sta a:ManaBeast::scale,x
    cmp #$0800
    bcc @updateMatrix
    inc a:SetupObject::state,x
    stz a:Actor::slotState,x
    stz a:SetupObject::stateTimer,x
    stz a:SetupObject::actionHandler,x
    lda #$0200
    sta a:ManaBeast::scale,x
    lda #$0111
    jsr SetupObj_SetAnimation
    lda #$000E
    sta a:setupMode7Matrix+8
    lda #$000A
    sta a:setupMode7Matrix+10
@updateMatrix:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; Action handler (set by ManaBeast_StartFlyIn and ManaBeast_RestartFlyIn): x, y += speeds (16.16:
; mapX.mapXSub += xSpeed.xSpeedSub, the same for y); then y speed - $0.0100 (1/256 pixel) per frame.
; In: X = self.
ManaBeast_MoveDecelerating:
    lda a:SetupObject::mapXSub,x
    clc
    adc a:SetupObject::xSpeedSub,x
    sta a:SetupObject::mapXSub,x
    lda a:SetupObject::mapX,x
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapYSub,x
    clc
    adc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    lda a:SetupObject::ySpeedSub,x
    sec
    .a16
    sbc #$0100
    sta a:SetupObject::ySpeedSub,x
    lda a:SetupObject::ySpeed,x
    sbc #$0000
    sta a:SetupObject::ySpeed,x
    rts

; State 2: when the animation ends, script $112, state 3 and setupMode7Matrix+8 / +10 = $0C / 6; every frame
; ManaBeast_UpdateMatrix, carry clear (keeps the record).
ManaBeast_WaitTurnAnim:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @updateMatrix
    stz a:SetupObject::stateTimer,x
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    .a16
    lda #$0112
    jsr SetupObj_SetAnimation
    lda #$000C
    sta a:setupMode7Matrix+8
    lda #$0006
    sta a:setupMode7Matrix+10
@updateMatrix:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; State 3: at frame 60 scale $300, script $116, rows 4-7 <- palettes $62-$65, sound $D6, state 4. Setup_PlaySfx
; gets X = self as its operand word (so in ManaBeast_StartFall and ManaBeast_ShowFlyByForm), not the $000F of
; ActionOp_PlaySfx.
ManaBeast_StartDive:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$003C
    bne @updateMatrix
    stz a:SetupObject::stateTimer,x
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    lda #$0300
    sta a:ManaBeast::scale,x
    lda #$0116
    jsr SetupObj_SetAnimation
    lda #$0018
    sta a:setupMode7Matrix+8
    lda #$0018
    sta a:setupMode7Matrix+10
    lda #$0062
    .i16
    ldx #$0004
    jsr Setup_CopyPaletteRow
    lda #$0063
    ldx #$0005
    jsr Setup_CopyPaletteRow
    lda #$0064
    ldx #$0006
    jsr Setup_CopyPaletteRow
    lda #$0065
    ldx #$0007
    jsr Setup_CopyPaletteRow
    ldx z:<setupCurObject
    lda #$00D6
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
@updateMatrix:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; State 4: angle + $80, scale - $18; below $10: state 9, attack $72, hits every character.
ManaBeast_DiveAtParty:
    ldx z:<setupCurObject
    lda a:ManaBeast::angle,x
    clc
    .a16
    adc #$0080
    sta a:ManaBeast::angle,x
    lda a:ManaBeast::scale,x
    sec
    sbc #$0018
    sta a:ManaBeast::scale,x
    cmp #$0010
    bcs @updateMatrix
    lda #MANABEAST_RECOVER_FROM_DIVE
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    stz a:ManaBeast::scale,x
    lda #$0072
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    jsr ManaBeast_HitAllCharacters
@updateMatrix:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; Marks a hit on all three characters: self's bit (SetupObj_BitMasks[setupCurIndex]) into each
; character's pendingHits, struckMask = 7. M = 8 inside.
ManaBeast_HitAllCharacters:
    sep #$20
    .a8
    ldx z:<setupCurIndex
    lda f:SetupObj_BitMasks,x
    sta z:<selfHitBit
    ora a:.loword(actors+Actor::pendingHits)
    sta a:.loword(actors+Actor::pendingHits)
    lda z:<selfHitBit
    ora a:.loword(actors+$200+Actor::pendingHits)
    sta a:.loword(actors+$200+Actor::pendingHits)
    lda z:<selfHitBit
    ora a:.loword(actors+$400+Actor::pendingHits)
    sta a:.loword(actors+$400+Actor::pendingHits)
    ldx z:<setupCurObject
    lda #$07
    sta a:Actor::struckMask,x
    rep #$20
    .a16
    rts

; State 5: scale - $40 until negative, then script $117, scale $80, mapX 0, state 14, unpacks set $1F to
; RAM, attack $71, hits every character. The 1 meant for phase is stored through the X = 0 that
; Setup_UnpackEntryToRam returns: it lands on the word at 7E:00B6 (bg2ScrollY), and phase keeps its old value
; until ManaBeast_ShowRisingForm sets it.
ManaBeast_ShrinkAway:
    ldx z:<setupCurObject
    lda a:ManaBeast::scale,x
    sec
    .a16
    sbc #$0040
    sta a:ManaBeast::scale,x
    bpl @updateMatrix
    stz a:SetupObject::stateTimer,x
    lda #$0117
    jsr SetupObj_SetAnimation
    lda #$0080
    sta a:ManaBeast::scale,x
    stz a:SetupObject::actionHandler,x
    stz a:SetupObject::mapX,x
    lda #MANABEAST_SHOW_RISING_FORM
    sta a:SetupObject::state,x
    lda #$001F
    jsr Setup_UnpackEntryToRam
    lda #$0001
    sta a:ManaBeast::phase,x            ; X = 0 here (Setup_UnpackEntryToRam): the word at 7E:00B6
    lda #$0071
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    jsr ManaBeast_HitAllCharacters
    ldx z:<setupCurObject
@updateMatrix:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; Action handler (set by ManaBeast_StartFall): y += speed (16.16, mapY.mapYSub += ySpeed.ySpeedSub);
; then y speed - $0.0100 (1/256 pixel) per frame. In: X = self.
ManaBeast_MoveYDecelerating:
    lda a:SetupObject::mapYSub,x
    clc
    adc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    lda a:SetupObject::ySpeedSub,x
    sec
    .a16
    sbc #$0100
    sta a:SetupObject::ySpeedSub,x
    lda a:SetupObject::ySpeed,x
    sbc #$0000
    sta a:SetupObject::ySpeed,x
    rts

; State 6: y + 2 a frame until $160, then state 11.
ManaBeast_DescendFromTop:
    ldx z:<setupCurObject
    lda a:SetupObject::mapY,x
    clc
    .a16
    adc #$0002
    sta a:SetupObject::mapY,x
    lda #$0160
    cmp a:SetupObject::mapY,x
    bcs @updateMatrix
    stz a:SetupObject::stateTimer,x
    lda #MANABEAST_HOVER
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@updateMatrix:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; State 7 (fly-by): when x passes $128 once (spin = $FFFF): pendingHits = 1 for the three characters,
; attack $6F; at x <= $28 state 17, no action handler, scale $80.
ManaBeast_FlyAcross:
    ldx z:<setupCurObject
    lda a:ManaBeast::spin,x
    bne @checkLeftEdge
    lda a:SetupObject::mapX,x
    .a16
    cmp #$0128
    bcs @checkLeftEdge
    lda z:<setupAllOnes
    sta a:ManaBeast::spin,x
    sep #$20
    .a8
    lda #$01
    sta a:.loword(actors+Actor::pendingHits)
    lda #$01
    sta a:.loword(actors+$200+Actor::pendingHits)
    lda #$01
    sta a:.loword(actors+$400+Actor::pendingHits)
    rep #$20
    .a16
    lda #$006F
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
@checkLeftEdge:
    lda #$0028
    cmp a:SetupObject::mapX,x
    bcc @updateMatrix
    stz a:SetupObject::stateTimer,x
    lda #MANABEAST_RESTART_FLY_IN
    sta a:SetupObject::state,x
    stz a:SetupObject::actionHandler,x
    lda #$0080
    sta a:ManaBeast::scale,x
@updateMatrix:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; Fades colour rows 4-7 to palette $66 over $BB steps (four palette tasks).
ManaBeast_FadeBodyToDark:
    .a16
    lda #$00BB
    .i16
    ldx #$0066
    ldy #$0004
    jsr SetupObj_SpawnPaletteTask
    lda #$00BB
    ldx #$0066
    ldy #$0005
    jsr SetupObj_SpawnPaletteTask
    lda #$00BB
    ldx #$0066
    ldy #$0006
    jsr SetupObj_SpawnPaletteTask
    lda #$00BB
    ldx #$0066
    ldy #$0007
    jsr SetupObj_SpawnPaletteTask
    rts

; Action handler (set by ManaBeast_ShowFlyByForm): x, y += speeds (16.16), no deceleration. In: X = self.
ManaBeast_Move:
    lda a:SetupObject::mapXSub,x
    clc
    adc a:SetupObject::xSpeedSub,x
    sta a:SetupObject::mapXSub,x
    lda a:SetupObject::mapX,x
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapYSub,x
    clc
    adc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    rts

; State 8: after 60 frames: at ($108, $160), angle, phase and scale 0, script $114, state 1, speeds
; x $0.3000 and y $0.8000 (ManaBeast_MoveDecelerating), Mode 7 centre ($30, $18), darkens rows 4-7
; (ManaBeast_FadeBodyToDark), sound $D6 (Setup_PlaySfx's operand word is the X ManaBeast_UpdateMatrix
; leaves, $0100 for angle 0; so in ManaBeast_RestartFlyIn).
ManaBeast_StartFlyIn:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$003C
    bcc @done
    lda #$0108
    sta a:SetupObject::mapX,x
    lda #$0160
    sta a:SetupObject::mapY,x
    stz a:ManaBeast::angle,x
    stz a:ManaBeast::phase,x
    lda #$0114
    jsr SetupObj_SetAnimation
    stz a:ManaBeast::scale,x
    lda #MANABEAST_ZOOM_OUT_OF_VIEW
    sta a:SetupObject::state,x
    lda #$3000
    sta a:SetupObject::xSpeedSub,x
    stz a:SetupObject::xSpeed,x
    lda #$8000
    sta a:SetupObject::ySpeedSub,x
    stz a:SetupObject::ySpeed,x
    lda #.loword(ManaBeast_MoveDecelerating)
    sta a:SetupObject::actionHandler,x
    lda #$0030
    sta a:setupMode7Matrix+8
    lda #$0018
    sta a:setupMode7Matrix+10
    jsr ManaBeast_FadeBodyToDark
    jsr ManaBeast_UpdateMatrix
    lda #$00D6
    jsr Setup_PlaySfx
@done:
    clc
    rts

; State 9: after 12 frames scale $200, script $112, rows 4-7 <- palette $66, state 10.
ManaBeast_RecoverFromDive:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$000C
    bcc @done
    stz a:SetupObject::stateTimer,x
    inc a:SetupObject::state,x
    lda #$0200
    sta a:ManaBeast::scale,x
    lda #$0112
    jsr SetupObj_SetAnimation
    lda #$000C
    sta a:setupMode7Matrix+8
    lda #$0006
    sta a:setupMode7Matrix+10
    lda #$0066
    .i16
    ldx #$0004
    jsr Setup_CopyPaletteRow
    lda #$0066
    ldx #$0005
    jsr Setup_CopyPaletteRow
    lda #$0066
    ldx #$0006
    jsr Setup_CopyPaletteRow
    lda #$0066
    ldx #$0007
    jsr Setup_CopyPaletteRow
@done:
    clc
    rts

; State 10: at frame 60 state 5, shown, scale $800, angle 0, script $113, y speed $0.C000 slowing
; (ManaBeast_MoveYDecelerating), Mode 7 centre ($30, $20), rows 4-7 fade back to palettes $62-$65,
; sound $D6.
ManaBeast_StartFall:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$003C
    bne @updateMatrix
    stz a:SetupObject::stateTimer,x
    lda #MANABEAST_SHRINK_AWAY
    sta a:SetupObject::state,x
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    stz a:SetupObject::stateTimer,x
    lda #$0800
    sta a:ManaBeast::scale,x
    stz a:ManaBeast::angle,x
    lda #$0113
    jsr SetupObj_SetAnimation
    stz a:SetupObject::xSpeedSub,x
    stz a:SetupObject::xSpeed,x
    lda #$C000
    sta a:SetupObject::ySpeedSub,x
    stz a:SetupObject::ySpeed,x
    lda #.loword(ManaBeast_MoveYDecelerating)
    sta a:SetupObject::actionHandler,x
    lda #$0030
    sta a:setupMode7Matrix+8
    lda #$0020
    sta a:setupMode7Matrix+10
    lda #$005D
    .i16
    ldx #$0062
    ldy #$0004
    jsr SetupObj_SpawnPaletteTask
    lda #$005D
    ldx #$0063
    ldy #$0005
    jsr SetupObj_SpawnPaletteTask
    lda #$005D
    ldx #$0064
    ldy #$0006
    jsr SetupObj_SpawnPaletteTask
    lda #$005D
    ldx #$0065
    ldy #$0007
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    lda #$00D6
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
@updateMatrix:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; State 11: dead: state 18 and rows 13 / 14 fade to palettes $84 / $85. At thinkDelay casts a spell
; (ManaBeast_ChooseSpell); after $F0 frames state 12.
ManaBeast_Hover:
    ldx z:<setupCurObject
    lda a:Actor::status,x
    bmi @dead
    lda a:SetupObject::frameCounter,x
    cmp a:BossObject::thinkDelay,x
    bcc @checkTimer
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::frameCounter,x
    jsr ManaBeast_ChooseSpell
@checkTimer:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$00F0
    bcc @done
    inc a:SetupObject::state,x
@done:
    clc
    rts
@dead:
    lda #MANABEAST_CHECK_DEFEATED
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    .i16
    ldx #$0084
    ldy #$000D
    lda #$0078
    jsr SetupObj_SpawnPaletteTask
    ldx #$0085
    ldy #$000E
    lda #$0078
    jsr SetupObj_SpawnPaletteTask
    clc
    rts

; targetSlot = nearest (8 directions); without COMBAT_FLAG_WALL on self casts Wall on itself (index 0), with it the attack
; branch (ManaBeast_ChooseAttackSpell).
ManaBeast_ChooseSpell:
    jsr SetupObj_TargetNearestDir8
    ldx z:<setupCurObject
    lda a:Actor::combatFlags,x
    .a16
    bit #COMBAT_FLAG_WALL
    bne ManaBeast_ChooseAttackSpell
    lda #$0000
    bra ManaBeast_CastSpellByIndex

; Not referenced: with buffs set the attack branch, else a random one of indexes 1-4 (Defender, Lunar Boost, Speed Up, Lucid Barrier on itself).
ManaBeast_ChooseSpellByBuffs:
    lda a:Actor::buffs,x
    .a16
    and #$00FF
    bne ManaBeast_ChooseAttackSpell
    lda #$0003
    jsr SetupRng_Range
    inc a
    bra ManaBeast_CastSpellByIndex

; Attack spells, used once self has Wall: when the target character has COMBAT_FLAG_WALL, Dispel Magic (index 5);
; else one time in three Lucent Beam (index 6), otherwise nothing. In: X = self.
ManaBeast_ChooseAttackSpell:
    ; wall branch: target has COMBAT_FLAG_WALL -> spell 5; else 1 in 3 spell 6, otherwise nothing
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:Actor::combatFlags,y
    bit #COMBAT_FLAG_WALL
    bne @dispel
    lda #$0002
    jsr SetupRng_Range
    beq @lucentBeam
    rts
@lucentBeam:
    lda #$0006
    bra ManaBeast_CastSpellByIndex
@dispel:
    lda #$0005

; Jumps to ManaBeast_SpellRoutines[A]: the spell word for index A, then ManaBeast_CastSpell.
ManaBeast_CastSpellByIndex:
    ; A = index into ManaBeast_SpellRoutines
    asl a
    tax
    jmp (.loword(ManaBeast_SpellRoutines),x)

; Each entry loads a spell word (SetupObj_SetSpellTargets) and casts it (ManaBeast_CastSpell).
ManaBeast_SpellRoutines:
    .addr .loword(ManaBeast_CastWallOnSelf)
    .addr .loword(ManaBeast_CastDefenderOnSelf)
    .addr .loword(ManaBeast_CastLunarBoostOnSelf)
    .addr .loword(ManaBeast_CastSpeedUpOnSelf)
    .addr .loword(ManaBeast_CastLucidBarrierOnSelf)
    .addr .loword(ManaBeast_CastDispelMagic)
    .addr .loword(ManaBeast_CastLucentBeam)

; Spell word $0222: spell $22 (WALL in assets/tables/spells.tsv) on itself (high byte 2 = set-up objects, bit 0 clear = self).
ManaBeast_CastWallOnSelf:
    .a16
    lda #$0222
    bra ManaBeast_CastSpell

; Spell word $0205: spell $05 (DEFENDER) on itself.
; Never runs: index 1 of ManaBeast_SpellRoutines is chosen only by ManaBeast_ChooseSpellByBuffs, which nothing references.
ManaBeast_CastDefenderOnSelf:
    .a16
    lda #$0205
    bra ManaBeast_CastSpell

; Spell word $021C: spell $1C (LUNAR BOOST) on itself.
; Never runs: index 2 of ManaBeast_SpellRoutines is chosen only by ManaBeast_ChooseSpellByBuffs, which nothing references.
ManaBeast_CastLunarBoostOnSelf:
    .a16
    lda #$021C
    bra ManaBeast_CastSpell

; Spell word $0204: spell $04 (SPEED UP) on itself.
; Never runs: index 3 of ManaBeast_SpellRoutines is chosen only by ManaBeast_ChooseSpellByBuffs, which nothing references.
ManaBeast_CastSpeedUpOnSelf:
    .a16
    lda #$0204
    bra ManaBeast_CastSpell

; Spell word $0229: spell $29 (LUCID BARRIER) on itself.
; Never runs: index 4 of ManaBeast_SpellRoutines is chosen only by ManaBeast_ChooseSpellByBuffs, which nothing references.
ManaBeast_CastLucidBarrierOnSelf:
    .a16
    lda #$0229
    bra ManaBeast_CastSpell

; Spell word $0026: spell $26 (DISPEL MAGIC) on the target character.
ManaBeast_CastDispelMagic:
    .a16
    lda #$0026
    bra ManaBeast_CastSpell

; Spell word $0028: spell $28 (LUCENT BEAM) on the target character; runs on into ManaBeast_CastSpell.
ManaBeast_CastLucentBeam:
    .a16
    lda #$0028

; Prepares spell word A for self (SetupObj_SetSpellTargets) and starts it (Stub_Spell_BeginCast; when the
; low byte it returns is 0, effectState = 0 and Stub_Spell_CastFar with X = setupCurObject & $1FFF).
ManaBeast_CastSpell:
    ; prepare the spell word in A; if Stub_Spell_BeginCast returns 0, effectState 0 and Stub_Spell_CastFar
    ldx z:<setupCurObject
    jsr SetupObj_SetSpellTargets
    jsl Stub_Spell_BeginCast
    .a16
    and #$00FF
    bne @done
    ldx z:<setupCurObject
    stz a:Actor::effectState,x
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@done:
    rts

; State 12: scale - 8 until negative, then script $117, scale $80, mapX 0, state 15, set $20 to RAM. The clear
; meant for phase goes through the X = 0 that Setup_UnpackEntryToRam returns (the word at 7E:00B6, bg2ScrollY);
; ManaBeast_ShowFlyByForm clears phase.
ManaBeast_ShrinkToRise:
    ldx z:<setupCurObject
    lda a:ManaBeast::scale,x
    sec
    .a16
    sbc #$0008
    sta a:ManaBeast::scale,x
    bpl @updateMatrix
    stz a:SetupObject::stateTimer,x
    lda #$0080
    sta a:ManaBeast::scale,x
    stz a:SetupObject::mapX,x
    lda #$0117
    jsr SetupObj_SetAnimation
    lda #MANABEAST_SHOW_FLY_BY_FORM
    sta a:SetupObject::state,x
    lda #$0020
    jsr Setup_UnpackEntryToRam
    stz a:ManaBeast::phase,x            ; X = 0 here (Setup_UnpackEntryToRam): the word at 7E:00B6
    ldx z:<setupCurObject
@updateMatrix:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; State 13: y - 2 a frame until $160, then state 11.
ManaBeast_AscendFromBottom:
    ldx z:<setupCurObject
    lda a:SetupObject::mapY,x
    sec
    .a16
    sbc #$0002
    sta a:SetupObject::mapY,x
    lda #$0160
    cmp a:SetupObject::mapY,x
    bcc @updateMatrix
    stz a:SetupObject::stateTimer,x
    lda #MANABEAST_HOVER
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@updateMatrix:
    jsr ManaBeast_UpdateMatrix
    clc
    rts

; State 14: unpacks set $1F (and clears setupPhase2Flag) when the flag is set; after 9 frames scale $80,
; script $110, layer 2, phase 1, Mode 7 centre ($40, $40), then 7 in 17 (SetupRng_Range $10 < 7) state 6 at
; ($128, $70) (from the top), else state 13 at ($128, $250) (from the bottom). Before that queues one $800
; block of the map per frame (ManaBeast_QueueMapUpload).
ManaBeast_ShowRisingForm:
    lda a:setupPhase2Flag
    beq @checkTimer
    .a16
    lda #$001F
    jsr Setup_UnpackEntryToRam
    stz a:setupPhase2Flag
@checkTimer:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    cmp #$0009
    bcc @queueMap
    stz a:SetupObject::stateTimer,x
    lda #$0080
    sta a:ManaBeast::scale,x
    lda #$0110
    jsr SetupObj_SetAnimation
    lda #$0002
    sta a:Actor::layerFlags,x
    lda #$0001
    sta a:ManaBeast::phase,x
    lda #$0040
    sta a:setupMode7Matrix+8
    lda #$0040
    sta a:setupMode7Matrix+10
    lda #$0010
    jsr SetupRng_Range
    cmp #$0007
    bcs @fromBottom
    ldx z:<setupCurObject
    lda #MANABEAST_DESCEND_FROM_TOP
    sta a:SetupObject::state,x
    lda #$0128
    sta a:SetupObject::mapX,x
    lda #$0070
    sta a:SetupObject::mapY,x
    bra @done
@fromBottom:
    ldx z:<setupCurObject
    lda #MANABEAST_ASCEND_FROM_BOTTOM
    sta a:SetupObject::state,x
    lda #$0128
    sta a:SetupObject::mapX,x
    lda #$0250
    sta a:SetupObject::mapY,x
    bra @done
@queueMap:
    jsr ManaBeast_QueueMapUpload
@done:
    clc
    rts

; State 15: unpacks set $20 when setupPhase2Flag is set; after 9 frames moves (ManaBeast_Move) from
; x $228 with xSpeed -8, script $115, state 7, sound $D6; before that queues map blocks.
ManaBeast_ShowFlyByForm:
    lda a:setupPhase2Flag
    beq @checkTimer
    .a16
    lda #$0020
    jsr Setup_UnpackEntryToRam
    stz a:setupPhase2Flag
@checkTimer:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    cmp #$0009
    bcc @queueMap
    stz a:SetupObject::stateTimer,x
    lda #.loword(ManaBeast_Move)
    sta a:SetupObject::actionHandler,x
    lda #$0080
    sta a:ManaBeast::scale,x
    lda #$0115
    jsr SetupObj_SetAnimation
    stz a:ManaBeast::phase,x
    stz a:ManaBeast::spin,x
    lda #MANABEAST_FLY_ACROSS
    sta a:SetupObject::state,x
    lda #$0228
    sta a:SetupObject::mapX,x
    lda #$FFF8
    sta a:SetupObject::xSpeed,x
    stz a:SetupObject::xSpeedSub,x
    stz a:SetupObject::ySpeed,x
    stz a:SetupObject::ySpeedSub,x
    lda #$0038
    sta a:setupMode7Matrix+8
    lda #$0020
    sta a:setupMode7Matrix+10
    lda #$00D6
    jsr Setup_PlaySfx
    bra @done
@queueMap:
    jsr ManaBeast_QueueMapUpload
@done:
    clc
    rts

; setupMapUploadPending = 1, source = $4000 + (stateTimer - 1) * $800, destination (stateTimer - 1) * $800.
; In: X = self.
ManaBeast_QueueMapUpload:
    .a16
    lda #$0001
    sta a:setupMapUploadPending
    lda a:SetupObject::stateTimer,x
    dec a
    xba
    asl a
    asl a
    asl a
    sta z:<mapUploadOffset
    clc
    adc #$4000
    sta a:setupMapUploadSource
    lda z:<mapUploadOffset
    sta a:setupMapUploadDest
    rts

; State 16 (final zoom): spinStep + 3 (max $20) into spin. First half (phase 0): x scale (scale) - 1 a
; frame (not below 0), the y scale (held in ManaBeast::angle) grows by a step rising 3 a frame; at $1000 or
; more phase = $FFFF, y scale $8000. Second half: x scale grows by a step rising 3 a frame; at $1000 or
; more x scale $8000, triggers defeatEvent and frees (carry set). Matrix by ManaBeast_UpdateMatrixXY.
ManaBeast_FinalZoom:
    ldx z:<setupCurObject
    .a16
    lda #$0003
    clc
    adc a:ManaBeast::spinStep,x
    cmp #$0020
    bcc @storeSpinStep
    lda #$0020
@storeSpinStep:
    sta a:ManaBeast::spinStep,x
    lda a:ManaBeast::spin,x
    clc
    adc a:ManaBeast::spinStep,x
    sta a:ManaBeast::spin,x
    lda a:ManaBeast::phase,x
    bne @secondHalf
    lda #$0001
    sta a:ManaBeast::scaleXStep,x
    lda a:ManaBeast::scale,x
    sec
    sbc a:ManaBeast::scaleXStep,x
    bpl @storeScaleX
    lda z:<setupZero
@storeScaleX:
    sta a:ManaBeast::scale,x
    lda #$0003
    clc
    adc a:ManaBeast::scaleYStep,x
    sta a:ManaBeast::scaleYStep,x
    lda a:ManaBeast::angle,x
    clc
    adc a:ManaBeast::scaleYStep,x
    cmp #$1000
    sta a:ManaBeast::angle,x
    bcc @updateMatrix
    lda z:<setupAllOnes
    sta a:ManaBeast::phase,x
    stz a:ManaBeast::scaleXStep,x
    lda #$8000
    sta a:ManaBeast::angle,x
    bra @updateMatrix
@secondHalf:
    lda #$0003
    clc
    adc a:ManaBeast::scaleXStep,x
    sta a:ManaBeast::scaleXStep,x
    clc
    adc a:ManaBeast::scale,x
    cmp #$1000
    bcc @storeScaleXGrow
    lda #$8000
    sta a:ManaBeast::scale,x
    lda a:SetupObject::defeatEvent,x
    jsr SetupObj_TriggerEvent
    ldx z:<setupCurObject
    jsr ManaBeast_UpdateMatrixXY
    sec
    rts
@storeScaleXGrow:
    sta a:ManaBeast::scale,x
@updateMatrix:
    jsr ManaBeast_UpdateMatrixXY
    clc
    rts

; State 17: after 12 frames back to state 1 like ManaBeast_StartFlyIn.
ManaBeast_RestartFlyIn:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$000C
    bcc @done
    lda #MANABEAST_ZOOM_OUT_OF_VIEW
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    stz a:ManaBeast::scale,x
    lda #$0114
    jsr SetupObj_SetAnimation
    lda #$0108
    sta a:SetupObject::mapX,x
    lda #$0160
    sta a:SetupObject::mapY,x
    lda #$3000
    sta a:SetupObject::xSpeedSub,x
    stz a:SetupObject::xSpeed,x
    lda #$8000
    sta a:SetupObject::ySpeedSub,x
    stz a:SetupObject::ySpeed,x
    lda #.loword(ManaBeast_MoveDecelerating)
    sta a:SetupObject::actionHandler,x
    jsr ManaBeast_FadeBodyToDark
    lda #$0030
    sta a:setupMode7Matrix+8
    lda #$0018
    sta a:setupMode7Matrix+10
    jsr ManaBeast_UpdateMatrix
    lda #$00D6
    jsr Setup_PlaySfx
@done:
    clc
    rts

; State 18: once no effect runs: state 19, ManaBeast_StartDeath, music volume $F0.
ManaBeast_CheckDefeated:
    ldx z:<setupCurObject
    lda a:Actor::effectState,x
    .a16
    and #$00FF
    bne @done
    inc a:SetupObject::state,x
    jsr ManaBeast_StartDeath
    lda #$00F0
    jsr Setup_SetMusicVolume
@done:
    clc
    rts

; effectState = EFFECT_CASTING, stateTimer 0, colour rows of paletteRows <- palette $87, set $27 to
; RAM, animation command $8B00, SetupObj_DoNothing. In: X = self; out: X = setupCurObject.
ManaBeast_StartDeath:
    sep #$20
    .a8
    lda #EFFECT_CASTING
    sta a:Actor::effectState,x
    rep #$20
    .a16
    stz a:SetupObject::stateTimer,x
    .i16
    ldy #$0000
@nextRow:
    lda a:SetupObject::paletteRows,x
    and #$00FF
    beq @rowsDone
    phx
    phy
    tax
    lda #$0087
    jsr Setup_SetPaletteRow
    ply
    plx
    inx
    iny
    cpy #$0004
    bcc @nextRow
@rowsDone:
    lda #$0027
    jsr Setup_UnpackEntryToRam
    lda #$8B00
    jsr Setup_RunAnimCommand
    jsr SetupObj_DoNothing
    ldx z:<setupCurObject
    rts

; State 19: monster death at frame $18, explosions every 4 frames and palette cycling to frame $34; then
; state 16, scales reset, rows 4-7 fade to palette $86 over $1E0 steps, animation command $8A00.
ManaBeast_DeathBurst:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bne @checkExplosions
    ldx z:<setupCurObject
    jsl Stub_Combat_KillMonster
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
@checkExplosions:
    cmp #$0034
    bcs @finished
    and #$0003
    bne @cycle
    jsr SetupObj_SpawnAtRandomWithPalette
@cycle:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@finished:
    stz a:SetupObject::shadowSize,x
    lda #MANABEAST_FINAL_ZOOM
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    lda #$0080
    sta a:ManaBeast::scale,x
    sta a:ManaBeast::angle,x
    stz a:ManaBeast::spin,x
    stz a:ManaBeast::phase,x
    stz a:ManaBeast::scaleXStep,x
    stz a:ManaBeast::scaleYStep,x
    stz a:ManaBeast::spinStep,x
    .i16
    ldx #$0086
    ldy #$0004
    lda #$01E0
    jsr SetupObj_SpawnPaletteTask
    ldx #$0086
    ldy #$0005
    lda #$01E0
    jsr SetupObj_SpawnPaletteTask
    ldx #$0086
    ldy #$0006
    lda #$01E0
    jsr SetupObj_SpawnPaletteTask
    ldx #$0086
    ldy #$0007
    lda #$01E0
    jsr SetupObj_SpawnPaletteTask
    lda #$8A00
    jsr Setup_RunAnimCommand
    clc
    rts

; State 20: as GreatViper_TriggerDefeatEvent but frees the record even without an event. No state leads to
; state 20.
; Never runs: nothing sets the Mana Beast's state to $14 (its state writes are fixed values up to $12, increments that end at $13, and $13 goes to $10).
ManaBeast_TriggerDefeatEvent:
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    .a16
    bit #$0080
    bne @wait
    lda a:dialogueRequests
    bit #DIALOGUE_REQ_WINDOW
    bne @wait
    ldx z:<setupCurObject
    lda a:SetupObject::defeatEvent,x
    beq @free
    jsr SetupObj_TriggerEvent
@free:
    sec
    rts
@wait:
    clc
    rts

; Writes the Mode 7 matrix for scale and angle: A = scale * cos, B = scale * sin, C = -scale * sin,
; D = A (setupMode7Matrix, 8.8 products). In: setupCurObject (X is reloaded from it). Out: X = the index
; of the cosine lookup (Math_SinQuarterTurn, 0-$101), not self.
ManaBeast_UpdateMatrix:
    ldx z:<setupCurObject
    lda a:ManaBeast::scale,x
    sta z:<matrixScale
    lda a:ManaBeast::angle,x
    jsr Math_Sin
    sta z:<matrixSin
    ldx z:<setupCurObject
    lda a:ManaBeast::angle,x
    jsr Math_Cos
    sta z:<matrixCos
    lda z:<matrixCos
    sta z:<mathOperandA
    lda z:<matrixScale
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<matrixA
    lda z:<matrixSin
    sta z:<mathOperandA
    lda z:<matrixScale
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<matrixB
    lda z:<matrixSin
    eor z:<setupAllOnes
    inc a
    sta z:<mathOperandA
    lda z:<matrixScale
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<matrixC
    lda z:<matrixA
    sta a:setupMode7Matrix
    lda z:<matrixB
    sta a:setupMode7Matrix+2
    lda z:<matrixC
    sta a:setupMode7Matrix+4
    lda z:<matrixA
    sta a:setupMode7Matrix+6
    rts

; Mode 7 matrix with x scale (scale), y scale (ManaBeast::angle) and rotation spin: A = sx cos, B = sx sin,
; C = -sy sin, D = sy cos (setupMode7Matrix, 8.8 products). In: setupCurObject. Out: X is not self (as
; ManaBeast_UpdateMatrix).
ManaBeast_UpdateMatrixXY:
    ldx z:<setupCurObject
    lda a:ManaBeast::scale,x
    sta z:<matrixScaleX
    lda a:ManaBeast::angle,x
    sta z:<matrixScaleY
    lda a:ManaBeast::spin,x
    jsr Math_Sin
    sta z:<xyMatrixSin
    ldx z:<setupCurObject
    lda a:ManaBeast::spin,x
    jsr Math_Cos
    sta z:<xyMatrixCos
    sta z:<mathOperandA
    lda z:<matrixScaleX
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<xyMatrixA
    lda z:<xyMatrixSin
    sta z:<mathOperandA
    lda z:<matrixScaleX
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<xyMatrixB
    lda z:<xyMatrixSin
    eor z:<setupAllOnes
    inc a
    sta z:<mathOperandA
    lda z:<matrixScaleY
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<xyMatrixC
    lda z:<xyMatrixCos
    sta z:<mathOperandA
    lda z:<matrixScaleY
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<xyMatrixD
    lda z:<xyMatrixA
    sta a:setupMode7Matrix
    lda z:<xyMatrixB
    sta a:setupMode7Matrix+2
    lda z:<xyMatrixC
    sta a:setupMode7Matrix+4
    lda z:<xyMatrixD
    sta a:setupMode7Matrix+6
    rts

; Handler of the Mana Beast's glow sprite: ManaBeastGlow_States[state].
ManaBeastGlow_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ManaBeastGlow_States),x)

ManaBeastGlow_States:
    .addr .loword(ManaBeastGlow_Start)
    .addr .loword(ManaBeastGlow_Cycle)

; State 0: at ($128, $190), state 1, slotState 1, script $172, params and word $22 (Actor::screenY) 0;
; runs on into ManaBeastGlow_Cycle.
ManaBeastGlow_Start:
    ldx z:<setupCurObject
    .a16
    lda #$0128
    sta a:SetupObject::mapX,x
    lda #$0190
    sta a:SetupObject::mapY,x
    inc a:SetupObject::state,x
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #$0172
    jsr SetupObj_SetAnimation
    stz a:SetupObject::params,x
    stz a:Actor::screenY,x

; State 1: rotates the glow colours each frame.
ManaBeastGlow_Cycle:
    jsr ManaBeastGlow_RotateColors
    clc
    rts

; Rotates sprite colours 12-15 of sprite rows 5 and 6 one place (spritePaletteShadow).
ManaBeastGlow_RotateColors:
    lda a:spritePaletteShadow+190
    sta z:<wrappedColour
    lda a:spritePaletteShadow+188
    sta a:spritePaletteShadow+190
    lda a:spritePaletteShadow+186
    sta a:spritePaletteShadow+188
    lda a:spritePaletteShadow+184
    sta a:spritePaletteShadow+186
    lda z:<wrappedColour
    sta a:spritePaletteShadow+184
    lda a:spritePaletteShadow+222
    sta z:<wrappedColour
    lda a:spritePaletteShadow+220
    sta a:spritePaletteShadow+222
    lda a:spritePaletteShadow+218
    sta a:spritePaletteShadow+220
    lda a:spritePaletteShadow+216
    sta a:spritePaletteShadow+218
    lda z:<wrappedColour
    sta a:spritePaletteShadow+216
    rts
