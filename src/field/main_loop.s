; field/main_loop.s
; C0:B03F-C0:B21C  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Field_RunMainLoop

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

; One field frame, in this order: Field_RunDialogueFrame; Event_UpdateFar (while eventState is
; nonzero, only in FIELD_PHASE_EVENT); Oam_BeginFrame; Field_UpdateBg3Scene;
; Screen_UpdateEffects; Layer_AutoScroll; Joypad_Poll; Field_ApplyPads; Actor_MoveAll;
; Field_UpdateMapChange (may leave the loop); Map_UpdateScrollRequests; TileAnim_Update;
; TileAnim2_Update; PaletteAnim_Update; Party_UpdateFrame; Field_RunPhaseTask;
; Object_DrawAll; Oam_HideUnused. D = 0, DB = 0.
; Entered with A 8-bit, X/Y 16-bit (traced); ends with brl Oam_HideUnused.
Field_RunFrame:
    jsl Field_RunDialogueFrame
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
    jsr Joypad_Poll
    jsr Field_ApplyPads
    jsr Actor_MoveAll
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
; 0 Object_AnimateGroup1 + Object_SortDrawLists; 1 Field_EndSpellHold +
; Object_AnimateGroup2; 2 Object_AnimateGroup3 + Field_HandleMenuButtons;
; 3 Actor_AnimateParty; 4 Palette_StepTint (only while paletteAltSource is set) +
; Actor_BuildWeaponPiecesSlots12. Each tail is a jmp. D = 0.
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
    jmp Actor_BuildWeaponPiecesSlots12
@animateParty:
    jmp Actor_AnimateParty
@animateGroup1:
    jsr Object_AnimateGroup1
    jmp Object_SortDrawLists
@endSpellHold:
    jsr Field_EndSpellHold
    jmp Object_AnimateGroup2
@animateGroup3:
    jsr Object_AnimateGroup3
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
; Then for controllers 0-2 (X = controller): B held clears every new press but B; otherwise, if the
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
