; field/main_loop.s
; C0:B03F-C0:B4FE  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Field_RunMainLoop, Character_ReleaseCharge, Actor_StartAttackFar, Actor_StartSwingFar
.export Character_StartSwing, Party_ClearBarrelStatus, Character_ChargeAttackA8
.export Character_ChargeAttack

; Field main loop (entered with jmp; never returns). S = $01FF, sei, Screen_ForceBlank,
; Field_ClearDirectPage, Map_Load, Party_LoadWeaponGraphics, Trigger_SetupForMap; waits for vblank,
; NMITIMEN = NMITIMEN_GAME, waits for the first NMI, fieldFramePhase = 0; then per frame:
; Field_RunFrame, nmiRequest bit 0 and wait for Field_Nmi to clear it, then
; fieldFramePhase = (fieldFramePhase + 1) mod FIELD_PHASE_COUNT.
; Entered with A 8-bit, X/Y 16-bit (traced); ends with bra @frameLoop.
Field_RunMainLoop:
    rep #$10
    .i16
    ldx #$01FF
    txs
    sei
    jsr Screen_ForceBlank
    jsr Field_ClearDirectPage
    jsr Map_Load
    jsr Party_LoadWeaponGraphics
    jsr Trigger_SetupForMap
    sep #$30
    .a8
    .i8
@waitVblank:
    bit a:RDNMI
    bpl @waitVblank
    bit a:RDNMI
    lda #NMITIMEN_GAME
    sta a:NMITIMEN
    lda #NMI_REQUEST_WAIT
    sta z:nmiRequest
@waitFirstNmi:
    bit z:nmiRequest
    bne @waitFirstNmi
    stz z:fieldFramePhase
    stz z:fieldLoopClearedByte
@frameLoop:
    jsr Field_RunFrame
    sep #$20
    lda #NMI_REQUEST_FRAME
    tsb z:nmiRequest
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi
    lda z:fieldFramePhase
    inc a
    sta z:fieldFramePhase
    cmp #FIELD_PHASE_COUNT
    bcc @nextFrame
    lda #$00
    sta z:fieldFramePhase
@nextFrame:
    bra @frameLoop

; One field frame, in this order: Dialogue_RunFrame; Event_UpdateFar (while eventState is
; nonzero, only in FIELD_PHASE_EVENT); Oam_BeginFrame; Field_UpdateBg3Scene;
; Screen_UpdateEffects; Layer_AutoScroll; Joy_Poll; Field_ApplyPads; Field_MoveActors;
; Field_UpdateMapChange (may leave the loop); Map_UpdateScrollRequests; TileAnim_Update;
; TileAnim2_Update; PaletteAnim_Update; Party_UpdateFrame; Field_RunPhaseTask;
; Object_DrawAll; Oam_HideUnused. D = 0, DB = 0.
; Entered with A 8-bit, X/Y 16-bit (traced); ends with brl Oam_HideUnused.
Field_RunFrame:
    jsl Dialogue_RunFrame
    sep #$20
    .a8
    lda z:eventState
    beq @noEvent
    lda z:fieldFramePhase
    cmp #FIELD_PHASE_EVENT
    bne @noEvent
    jsl Event_UpdateFar
@noEvent:
    jsr Oam_BeginFrame
    jsr Field_UpdateBg3Scene
    jsr Screen_UpdateEffects
    jsr Layer_AutoScroll
    jsr Joy_Poll
    jsr Field_ApplyPads
    jsr Field_MoveActors
    jsr Field_UpdateMapChange
    jsr Map_UpdateScrollRequests
    jsl TileAnim_Update
    jsl TileAnim2_Update
    jsl PaletteAnim_Update
    jsr Party_UpdateFrame
    jsr Field_RunPhaseTask
    jsr Object_DrawAll
    brl Oam_HideUnused

; Spreads the slower jobs over the FIELD_PHASE_COUNT phases by fieldFramePhase:
; 0 Field_AnimateObjectsGroup1 + Object_SortDrawLists; 1 Field_EndSpellHold +
; Field_AnimateObjectsGroup2; 2 Field_AnimateObjectsGroup3 + Field_HandleMenuButtons;
; 3 Field_AnimateParty; 4 Palette_StepTint (only while paletteAltSource is set) +
; Party_BuildWeaponPiecesSlots12. Each tail is a jmp. D = 0.
; Entered with A 16-bit, X/Y 16-bit (traced); sets 8-bit A.
Field_RunPhaseTask:
    sep #$20
    .a8
    lda z:fieldFramePhase
    beq @animateGroup1
    dec a
    beq @endSpellHold
    dec a
    beq @animateGroup3
    dec a
    beq @animateParty
    lda z:paletteAltSource
    beq @weaponPieces
    jsl Palette_StepTint
@weaponPieces:
    jmp Party_BuildWeaponPiecesSlots12
@animateParty:
    jmp Field_AnimateParty
@animateGroup1:
    jsr Field_AnimateObjectsGroup1
    jmp Object_SortDrawLists
@endSpellHold:
    jsr Field_EndSpellHold
    jmp Field_AnimateObjectsGroup2
@animateGroup3:
    jsr Field_AnimateObjectsGroup3
    jmp Field_HandleMenuButtons

; Phase 1 task: ends the spell hold. partyScriptControl bit 6 is set by the spell code
; (Spell_SetupMissiles, effect kind 8); it is cleared here once no live actor (slotState 1-$7F; slots
; 0-5 when mapEntityMode bit 7 is set, else slots 0-2) has effectState >= $C0.
; In: D = 0. Out: A 8-bit, X 16-bit changed.
Field_EndSpellHold:
    sep #$20
    .a8
    bit z:partyScriptControl
    bvs @holding
@return:
    rts
@holding:
    rep #$10
    .i16
    ldx #$0A00
    bit z:mapEntityMode
    bmi @slotLoop
    ldx #$0400
@slotLoop:
    lda f:actors+Actor::slotState,x
    beq @nextSlot
    bmi @nextSlot
    lda f:actors+Actor::effectState,x
    cmp #EFFECT_ON_TARGET
    bcs @return
@nextSlot:
    rep #$20
    .a16
    txa
    sec
    sbc #.sizeof(Actor)
    tax
    sep #$20
    .a8
    bpl @slotLoop
    lda #$40
    trb z:partyScriptControl
    rts

; Menu buttons, run in phase 2. Only when eventFlags+0 is nonzero. Counts debugComboCount when R is
; pressed with A+L+R held and no event runs. Nothing while a fade (screenEffects bit 0),
; mapChangeFlags bit 2, partyScriptControl, mapChangeState, eventState or bg3SceneState is set.
; Then for controllers 1-3 (X = controller): B held clears every new press but B; otherwise, if the
; controller drives a character, Y opens the ring menu (Field_OpenRingMenu, X = Y = actor
; (controllerCharMask & 6) << 8), X picks the next character (Field_SelectNextCharacter, ring menu
; on carry clear), Select -> Controller_SwitchCharacter (Y = controller); Start (also without a
; character) -> Controller_ToggleCharacter. The first action found leaves by brl.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Field_HandleMenuButtons:
    sep #$30
    .a8
    .i8
    lda f:eventFlags
    bne @debugCombo
    rts
@debugCombo:
    lda z:eventState
    bne @testBlocked
    lda #$10
    trb z:controllerNewButtons
    beq @testBlocked
    eor z:joypadHeld
    eor #$A0
    bne @testBlocked
    inc z:debugComboCount
@testBlocked:
    lda z:screenEffects
    asl a
    asl a
    ora z:mapChangeFlags
    and #$04
    ora z:partyScriptControl
    ora z:mapChangeState
    ora z:eventState
    ora z:bg3SceneState
    beq @controller1
    rts
@controller1:
    ldx #$00
    bit z:joypadHeld+1
    bpl @pad1Menus
    lda #$F7
    trb z:controllerNewButtons
    bra @pad1TestToggle
@pad1Menus:
    lda z:controllerCharMask
    beq @pad1TestToggle
    lda #$04
    trb z:controllerNewButtons
    beq @pad1TestNext
    brl @openRingMenu
@pad1TestNext:
    lda #$40
    trb z:controllerNewButtons
    beq @pad1TestSwitch
    brl @nextCharacterMenu
@pad1TestSwitch:
    lda #$02
    trb z:controllerNewButtons
    beq @pad1TestToggle
    ldy #$00
    brl Controller_SwitchCharacter
@pad1TestToggle:
    lda #$01
    trb z:controllerNewButtons
    beq @controller2
    brl Controller_ToggleCharacter
@controller2:
    ldx #$01
    bit z:joypadHeld+3
    bpl @pad2Menus
    lda #$F7
    trb z:controllerNewButtons+1
    bra @pad2TestToggle
@pad2Menus:
    lda z:controllerCharMask+1
    beq @pad2TestToggle
    lda #$04
    trb z:controllerNewButtons+1
    beq @pad2TestNext
    brl @openRingMenu
@pad2TestNext:
    lda #$40
    trb z:controllerNewButtons+1
    beq @pad2TestSwitch
    brl @nextCharacterMenu
@pad2TestSwitch:
    lda #$02
    trb z:controllerNewButtons+1
    beq @pad2TestToggle
    ldy #$01
    brl Controller_SwitchCharacter
@pad2TestToggle:
    lda #$01
    trb z:controllerNewButtons+1
    beq @controller3
    brl Controller_ToggleCharacter
@controller3:
    ldx #$02
    bit z:joypadHeld+5
    bpl @pad3Menus
    lda #$F7
    trb z:controllerNewButtons+2
    bra @pad3TestToggle
@pad3Menus:
    lda z:controllerCharMask+2
    beq @pad3TestToggle
    lda #$04
    trb z:controllerNewButtons+2
    beq @pad3TestNext
    brl @openRingMenu
@pad3TestNext:
    lda #$40
    trb z:controllerNewButtons+2
    beq @pad3TestSwitch
    brl @nextCharacterMenu
@pad3TestSwitch:
    lda #$02
    trb z:controllerNewButtons+2
    beq @pad3TestToggle
    ldy #$02
    brl Controller_SwitchCharacter
@pad3TestToggle:
    lda #$01
    trb z:controllerNewButtons+2
    beq @done
    brl Controller_ToggleCharacter
@done:
    rts
@openRingMenu:
    lda z:controllerCharMask,x
    and #$06
    xba
    lda #$00
    rep #$30
    .a16
    .i16
    tax
    tay
@toRingMenu:
    brl Field_OpenRingMenu
@nextCharacterMenu:
    jsl Field_SelectNextCharacter
    bcc @toRingMenu
    rts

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

; Party_ClearBarrelStatusFar with DB = $7E: Actor_ClearBarrelStatus for actor slots 0-2 (a live
; character with STATUS_BARREL and none of the status+1 bits $C1 loses it; with effectState 0 also
; an action other than ACTION_SWING is cancelled and the weapon graphics reloaded). Called by
; Field_TryTalk. Preserves DB; X changed.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Party_ClearBarrelStatus:
    phb
    .a8
    lda #$7E
    pha
    plb
    jsl Party_ClearBarrelStatusFar
    plb
    rts

; Character_ChargeAttack, then 8-bit A. Used by Field_HandleActionButtons for a
; character without a controller whose aiHoldCharge is set (the AI asked for a charge).
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
Character_ChargeAttackA8:
    jsr Character_ChargeAttack
    sep #$20
    .a8
    rts

; Fills the charge gauge of the character with bit A (1, 2, 4) while the attack button is held (or the
; AI asked, aiHoldCharge). The highest level is weaponLevel for a controlled character (aiHoldCharge
; cleared), aiChargeLevel[slot] for an AI one (0: nothing, aiHoldCharge cleared). Nothing while STATUS_PYGMY,
; actionKind, weaponTrailActive or attackRecoveryTimer is set. Every other frame (actor byte $1F)
; the chargeGauge low byte steps 0-CHARGE_GAUGE_MAX; past it the level (high byte) goes up with
; SFX_CHARGE_LEVEL, and at the highest level the gauge stays full (chargeFull = 1); SFX_CHARGE_TICK
; every 4 steps (Field_QueueControlledActorSound plays them for controlled characters).
; attackLevel = level. Updates the HUD gauge bytes (hudCharacters + 16 * slot) and two gauge colours
; (BG colours 6-7 for slot 0, 10-11 slot 1, 14-15 slot 2, in bgPaletteShadow, or bgPaletteCopy
; while dialogueRequests bit 5 is set), alternating with frameCounter. In: A = character bit,
; 8-bit A. Out: 16-bit index; A 16-bit, or still 8-bit when nothing is charged (the early rts).
Character_ChargeAttack:
    rep #$10
    .i16
    ldx #$0000
    txy
    lsr a
    bcs @haveActor
    ldx #$0200
    ldy #$0010
    lsr a
    bcs @haveActor
    ldx #$0400
    ldy #$0020
@haveActor:
    lda f:actors+Actor::controllerMask,x
    beq @aiCharacter
    .a8
    lda #$00
    sta f:actors+Actor::aiHoldCharge,x
    lda f:actors+Actor::weaponLevel,x
    beq @done
    bne @canCharge
@aiCharacter:
    cpx #$0000
    bne @aiSecond
    lda f:aiChargeLevel
    beq @noCharge
    bne @canCharge
@aiSecond:
    cpx #$0200
    bne @aiThird
    lda f:aiChargeLevel+1
    beq @noCharge
    bne @canCharge
@aiThird:
    lda f:aiChargeLevel+2
    bne @canCharge
@noCharge:
    sta f:actors+Actor::aiHoldCharge,x
@done:
    rts
@canCharge:
    sta z:chargeMaxLevel
    lda f:actors+Actor::status+1,x
    and #.hibyte(STATUS_PYGMY)
    ora f:actors+Actor::actionKind,x
    ora f:actors+Actor::weaponTrailActive,x
    ora f:actors+Actor::attackRecoveryTimer,x
    bne @done
    lda f:actors+31,x
    dec a
    sta f:actors+31,x
    bmi @step
@drawGauge:
    brl @setPalette
@step:
    stz z:chargeFull
    lda #$01
    sta f:actors+31,x
    lda z:chargeMaxLevel
    xba
    lda #CHARGE_GAUGE_MAX
    rep #$20
    .a16
    cmp f:actors+Actor::chargeGauge,x
    beq @drawGauge
@stepLoop:
    lda f:actors+Actor::chargeGauge,x
    xba
    sta z:chargeLevel
    sta z:chargeLevelBefore
    xba
    sep #$20
    .a8
    inc a
    cmp #CHARGE_GAUGE_MAX+1
    bcc @storeGauge
    lda #SFX_CHARGE_LEVEL
    jsr Field_QueueControlledActorSound
    lda #$00
    xba
    inc a
    sta z:chargeLevel
    cmp z:chargeMaxLevel
    xba
    bcc @storeGauge
    lda #CHARGE_GAUGE_MAX
    inc z:chargeFull
@storeGauge:
    rep #$20
    .a16
    sta f:actors+Actor::chargeGauge,x
    sep #$20
    .a8
    and #$03
    cmp #$01
    bne @noTick
    lda #SFX_CHARGE_TICK
    jsr Field_QueueControlledActorSound
@noTick:
    lda z:chargeSteps
    sta a:WRDIVL
    stz a:WRDIVH
    lda #$09
    sta a:WRDIVB
    lda #$00
    xba
    sta f:actors+Actor::attackLevel,x
    lda z:chargeLevel
    clc
    adc #$18
    sta a:hudCharacters+6,y
    lda f:actors+Actor::weaponLevel,x
    clc
    adc #$28
    sta a:hudCharacters+7,y
    tya
    clc
    adc a:RDDIVL
    phy
    tay
    lda z:chargeLevelBefore
    asl a
    asl a
    asl a
    clc
    adc z:chargeLevelBefore
    adc #$38
    adc a:RDMPYL
    sta a:hudCharacters,y
    xba
    lda z:bgModeShadow
    bit #$04
    bne @hudDone
    bit #$02
    beq @hudDone
    cpx #$0000
    beq @hudDone
    lda #$48
    cpx #$0200
    beq @addRowOffset
    lda #$90
@addRowOffset:
    clc
    adc a:hudCharacters,y
    sta a:hudCharacters,y
@hudDone:
    ply
    xba
    cmp #$40
    bne @stepped
    lda z:chargeMaxLevel
    xba
    lda #CHARGE_GAUGE_MAX
    rep #$20
    .a16
    cmp f:actors+Actor::chargeGauge,x
    beq @stepped
    brl @stepLoop
@stepped:
    sep #$20
    .a8
    lda z:chargeFull
    beq @notFull
    rep #$20
    .a16
    lda f:Pal_HudColours+40
    sta a:hudCharacters+8,y
    sta a:hudCharacters+10,y
    lda f:Pal_HudColours+42
    sta a:hudCharacters+12,y
    sta a:hudCharacters+14,y
    bra @setPalette
@notFull:
    lda z:chargeLevel
    asl a
    asl a
    lsr z:chargeLevel
    rep #$20
    and #$003F
    tax
    bcc @oddStep
    lda f:Pal_HudColours+4,x
    sta a:hudCharacters+8,y
    lda f:Pal_HudColours+6,x
    sta a:hudCharacters+12,y
    lda f:Pal_HudColours,x
    sta a:hudCharacters+10,y
    sta a:hudCharacters+14,y
    bra @setPalette
@oddStep:
    lda f:Pal_HudColours+4,x
    sta a:hudCharacters+10,y
    lda f:Pal_HudColours+6,x
    sta a:hudCharacters+14,y
    lda #$0000
    cpx #$0000
    beq @storeColours
    lda f:Pal_HudColours,x
@storeColours:
    sta a:hudCharacters+8,y
    sta a:hudCharacters+12,y
@setPalette:
    rep #$20
    tya
    lsr a
    tax
    lda z:frameCounter
    lsr a
    bcc @evenFrame
    iny
    iny
    iny
    iny
@evenFrame:
    lda f:dialogueRequests
    and #DIALOGUE_REQ_WINDOW
    bne @dialoguePalette
    lda a:hudCharacters+8,y
    sta a:bgPaletteShadow+12,x
    lda a:hudCharacters+10,y
    sta a:bgPaletteShadow+14,x
    rts
@dialoguePalette:
    lda a:hudCharacters+8,y
    sta f:bgPaletteCopy+12,x
    lda a:hudCharacters+10,y
    sta f:bgPaletteCopy+14,x
    rts
