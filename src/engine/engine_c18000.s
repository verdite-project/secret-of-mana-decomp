; engine/engine_c18000.s
; C1:8000-C1:9017  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Stub_Event_TriggerFarResetDP, Stub_AnimScript_ExecCmdFar, Stub_Gfx_ExpandTilesWithColorSet
.export Stub_Spell_CastFar, Actor_ShowNumberFar, Actor_UpdateCombatIfActive, Actor_RunCombatUpdate
.export Effect_UpdateAnimation, Effect_UpdateMotion, Actor_LoadColorSet, Actor_LoadEffectColorSet
.export Actor_LoadBaseColorSetFar, Effect_LoadCommonTilesFar, Item_LoadEffectTiles
.export Spell_StartEffect, Spell_StartCasting

; Stub: jmp Event_TriggerFarResetDP (used by the orb/mana-magic code, set-up objects and treasure
; code to start an event).
Stub_Event_TriggerFarResetDP:
    jmp Event_TriggerFarResetDP

; Stub: jmp AnimScript_ExecCmdFar.
Stub_AnimScript_ExecCmdFar:
    jmp AnimScript_ExecCmdFar

; Stub: jmp Gfx_ExpandTilesForActor. No caller found in the ROM.
Stub_Gfx_ExpandTilesForActor:
    jmp Gfx_ExpandTilesForActor

; Stub: jmp Gfx_ExpandTilesWithColorSet (used by Fx_ExpandEffectTiles).
Stub_Gfx_ExpandTilesWithColorSet:
    jmp Gfx_ExpandTilesWithColorSet

; Stub: jmp Actor_StartActionAnim. No direct jsl found; kept with the table.
Stub_Actor_StartActionAnim:
    jmp Actor_StartActionAnim

; Stub: jmp Spell_CastFar (used by set-up objects and boss casters).
Stub_Spell_CastFar:
    jmp Spell_CastFar

; Stub: jmp Map_DrawScreenFarResetDP. No direct jsl found; kept with the table.
Stub_Map_DrawScreenFarResetDP:
    jmp Map_DrawScreenFarResetDP

; Starts a damage/heal number pop-up over actor X (Effect_StartNumberPopup), unless
; partyScriptControl bit 7. In: A low byte = colour set (-> effectColorSet), X = actor, Y = number
; (-> popupNumber). Also sets weaponTrailActive (+$61) = 1. Sets D = $0000 and DB = $7E;
; restores P, D and DB. RTL.
Actor_ShowNumberFar:
    jmp @start
@start:
    php
    phd
    phb
    sep #$20
    .a8
    xba
    lda #$00
    pha
    pha
    pld
    bit z:partyScriptControl
    bmi @done
    lda #$7E
    pha
    plb
    xba
    sta a:.loword(actors+Actor::effectColorSet),x
    lda #$01
    sta a:.loword(actors+Actor::weaponTrailActive),x
    sty z:popupNumber
    jsr Effect_StartNumberPopup
@done:
    plb
    pld
    plp
    rtl

; Far wrapper (via Stub_Map_DrawScreenFarResetDP): D = $0000 and DB = $00, then Map_DrawScreenFar;
; restores P, D and DB. RTL.
Map_DrawScreenFarResetDP:
    php
    phb
    phd
    rep #$20
    .a16
    lda #$0000
    tcd
    sep #$20
    .a8
    pha
    plb
    jsl Map_DrawScreenFar
    pld
    plb
    plp
    rtl

; Far wrapper (via Stub_Actor_StartActionAnim): starts action animation A for actor X: animId = A,
; xSpeed/ySpeed 0, Actor_StopMotion, actionKind = $40, +$64 = $80. Expects DB = $7E (it does not
; set D or DB). In: A low byte = animId, X = actor. Y and P preserved. RTL.
Actor_StartActionAnim:
    php
    phy
    sep #$20
    .a8
    sta a:.loword(actors+Actor::animId),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    jsr Actor_StopMotion
    lda #$40
    sta a:.loword(actors+Actor::actionKind),x
    lda #$80
    sta a:.loword(actors+100),x
    ply
    plp
    rtl

; Far wrapper (via Stub_Spell_CastFar): D = $0000, DB = $7E, then Spell_StartCasting and
; Spell_StartEffect; restores P, D and DB. RTL.
Spell_CastFar:
    php
    phb
    phd
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda #$0000
    tcd
    jsr Spell_StartCasting
    jsl Spell_StartEffect
    pld
    plb
    plp
    rtl

; Per-frame combat gate (Actor_UpdateAnimation): returns (rtl) during a map change or bg3SceneState,
; partyScriptControl bit 7, mapChangeFlags bit 2, for the actor held by a running event
; (eventTriggerActor for characters, eventOtherActor for objects), and for objects unless
; mapEntityMode bit 7. Otherwise falls through into Actor_RunCombatUpdate with A = 0.
; In: X = actor, D = $0000.
Actor_UpdateCombatIfActive:
    sep #$20
    .a8
    lda z:bg3SceneState
    ora z:mapChangeState
    bne @return
    lda z:partyScriptControl
    bmi @return
    lda z:mapChangeFlags
    and #$04
    bne @return
    lda z:eventState
    beq @testMapMode
    .i16
    cpx #$0600
    bcc @testTriggerActor
    cpx z:eventOtherActor
    bne @testMapMode
    beq @return
@testTriggerActor:
    cpx z:eventTriggerActor
    beq @return
@testMapMode:
    bit z:mapEntityMode
    bmi @run
    cpx #$0600
    bcc @run
@return:
    rtl
@run:
    lda #$00

; Runs Stub_Combat_UpdateActor for actor X and acts on its result code A: 0 nothing; 1 number
; pop-up (returned X = colour set -> effectColorSet, Y = number); 2 hit reaction (animId = B | $80,
; Actor_ResetAttackIfActive, actionKind = $40, xSpeed/ySpeed 0, animKey = $FF); 3 redraw the HUD
; numbers; 4 Actor_ApplyRefreshFlags when returned X & $0F. In: X = actor (kept). RTL.
Actor_RunCombatUpdate:
    phx
    jsl Stub_Combat_UpdateActor
    sep #$20
    .a8
    cmp #$00
    beq @done
    cmp #$01
    bne @notNumber
    txa
    plx
    sta a:.loword(actors+Actor::effectColorSet),x
    sty z:popupNumber
    jsr Effect_StartNumberPopup
    rtl
@notNumber:
    cmp #$02                            ; code 2: hit reaction
    bne @notReaction
    plx
    xba
    ora #$80
    sta a:.loword(actors+Actor::animId),x
    jsr Actor_ResetAttackIfActive
    lda #$40
    sta a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
    rtl
@notReaction:
    cmp #$03                            ; code 3: HUD numbers changed
    bne @notHudChange
    jsr Hud_RedrawNumbers
    rep #$10
    .i16
    plx
@return:
    rtl
@notHudChange:
    cmp #$04                            ; code 4: refresh flags in the low nibble
    bne @done
    txa
    plx
    bit #$0F
    beq @return
    jsr Actor_ApplyRefreshFlags
    rtl
@done:
    plx
    rtl

; Starts the number pop-up (EFFECT_NUMBER) on actor X: only when no effect runs (then the digit
; tiles are loaded, Effect_LoadDigitTiles) or a pop-up already runs. Loads the effect colour set,
; sets 3 effect pieces (x -12, -4, +4; tiles from effectTileWord), effectX 0, effectY = typeRecord+4
; & $7F, popupPhaseStep $2808, popupPhase 0, builds the digit tiles (Effect_BuildNumberTiles) and
; for a character redraws the HUD numbers. In: X = actor, popupNumber. Out: X = effectActor = actor.
Effect_StartNumberPopup:
    stx z:effectActor
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectState),x
    beq @loadDigits
    cmp #EFFECT_NUMBER
    beq @build
    rts
@loadDigits:
    jsr Effect_LoadDigitTiles
@build:
    ldx z:effectActor
    jsr Actor_LoadEffectColorSet
    rep #$10
    .i16
    ldx z:effectActor
    sep #$20
    lda #$03
    sta a:.loword(actors+Actor::effectPieceCount),x
    lda #EFFECT_NUMBER
    sta a:.loword(actors+Actor::effectState),x
    rep #$20
    .a16
    lda a:.loword(actors+Actor::framePieces+2),x
    and #$3000
    ora a:.loword(actors+Actor::effectTileWord),x
    sta a:.loword(actors+Actor::effectPieces+2),x
    clc
    adc #$0002
    sta a:.loword(actors+Actor::effectPieces+6),x
    clc
    adc #$0002
    bit #$0010
    beq @storeThirdTile
    adc #$0010
@storeThirdTile:
    sta a:.loword(actors+Actor::effectPieces+10),x
    lda #$00F4
    sta a:.loword(actors+Actor::effectPieces),x
    lda #$00FC
    sta a:.loword(actors+Actor::effectPieces+4),x
    lda #$0004
    sta a:.loword(actors+Actor::effectPieces+8),x
    stz a:.loword(actors+Actor::effectX),x
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    sta a:.loword(actors+Actor::effectY),x
    lda #$2808
    sta a:.loword(actors+Actor::popupPhaseStep),x
    stz a:.loword(actors+Actor::popupPhase),x
    jsr Effect_BuildNumberTiles
    cpx #$0600
    bcs @done
    jsr Hud_RedrawNumbers
@done:
    rep #$10
    ldx z:effectActor
    rts

; Per-frame effect animation of actor X (Actor_BuildWeaponPieces, jsl): clears frameChanged, then by
; effectState & $E0: EFFECT_CAST_ANIM Effect_AnimateCaster, EFFECT_MISSILES Effect_AnimateMissiles,
; EFFECT_ON_TARGET Effect_AnimateOnTarget, others nothing. In: A = effectState. RTL.
Effect_UpdateAnimation:
    sep #$20
    .a8
    stz a:.loword(actors+Actor::frameChanged),x
    and #EFFECT_STATE_MASK
    cmp #EFFECT_CAST_ANIM
    bne @notCasting
    jsr Effect_AnimateCaster
    rtl
@notCasting:
    cmp #EFFECT_MISSILES
    bne @notMissiles
    jsr Effect_AnimateMissiles
    rtl
@notMissiles:
    cmp #EFFECT_ON_TARGET
    bne @done
    jsr Effect_AnimateOnTarget
    rtl
@done:
    rtl

; Effect on target (EFFECT_ON_TARGET) for actor X: steps the effect script (Effect_StepScript); skipped
; for effectKind 5 while pieceAnimFlags is nonzero. When the script ends it clears effectState,
; frameChanged and effectPieceCount, then Effect_RestoreTargetState (Y = X) and
; Effect_RestoreActorGraphics; after item effect 6 it triggers event returnDoor | $800 (when returnDoor
; is set) and clears doorMode.
Effect_AnimateOnTarget:
    lda a:.loword(actors+Actor::effectKind),x
    .a8
    cmp #$05
    bne @stepScript
    lda a:.loword(actors+Actor::pieceAnimFlags),x
    beq @stepScript
    rts
@stepScript:
    jsr Effect_StepScript
    bcs @scriptEnded
    rts
@scriptEnded:
    sep #$20
    lda a:.loword(actors+Actor::effectItemId),x
    pha
    stz a:.loword(actors+Actor::effectState),x
    stz a:.loword(actors+Actor::frameChanged),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    txy
    jsr Effect_RestoreTargetState
    jsr Effect_RestoreActorGraphics
    sep #$20
    pla
    cmp #$06
    bne @done
    rep #$20
    .a16
    lda a:returnDoor
    beq @clearDoorMode
    ora #$0800
    jsl Event_TriggerFar
@clearDoorMode:
    sep #$20
    .a8
    stz z:doorMode
@done:
    rts

; Ends the on-target effect for actor Y: calls Stub_Combat_NoOp (A = effectItemId) when effectX = 1,
; else Stub_Spell_HandleOrbOrManaMagic (X = actor, Y = pendingSpellCaster); then restores the colour
; set (Actor_RestorePalettesOfY) and the fields saved at $121-$135 (actionKind, animCallActive,
; colorCycle2, speeds, zSpeed, animReturnPos). Does not clear effectState or reload graphics:
; Effect_AnimateOnTarget does that. In: Y = actor. X and Y preserved; ends A 16-bit.
Effect_RestoreTargetState:
    phx
    phy
    tyx
    ldy a:.loword(actors+Actor::pendingSpellCaster),x
    lda a:.loword(actors+Actor::effectX),x
    .a8
    cmp #$01
    bne @notKind1
    lda a:.loword(actors+Actor::effectItemId),x
    jsl Stub_Combat_NoOp
    bra @restoreFields
@notKind1:
    jsl Stub_Spell_HandleOrbOrManaMagic
@restoreFields:
    ply
    plx
    sep #$20
    jsr Actor_RestorePalettesOfY
    lda a:.loword(actors+Actor::savedActionKind),y
    sta a:.loword(actors+Actor::actionKind),y
    lda a:.loword(actors+Actor::savedAnimCallActive),y
    sta a:.loword(actors+Actor::animCallActive),y
    lda #$FF
    sta a:.loword(actors+Actor::zSpeed),y
    rep #$20
    .a16
    lda a:.loword(actors+Actor::savedColorCycle2),y
    sta a:.loword(actors+Actor::colorCycle2),y
    lda a:.loword(actors+Actor::savedColorCycle2Hi),y
    sta a:.loword(actors+Actor::colorCycle2+2),y
    lda a:.loword(actors+Actor::savedSpeeds),y
    sta a:.loword(actors+Actor::xSpeed),y
    lda a:.loword(actors+Actor::savedZSpeed),y
    sta a:.loword(actors+Actor::zSpeed),y
    lda a:.loword(actors+Actor::savedAnimReturnPos),y
    sta a:.loword(actors+Actor::animReturnPos),y
    rts

; Cast animation (EFFECT_CAST_ANIM) of actor X: steps the effect script; when it ends, tail-jumps to
; Spell_LaunchMissiles.
Effect_AnimateCaster:
    jsr Effect_StepScript
    bcs @launch
    rts
@launch:
    jmp Spell_LaunchMissiles

; Missile effect (EFFECT_MISSILES) of actor X: steps the effect script; effectKind 4 then rotates the
; missiles (Spell_RotateMissiles, brl). When the script ends it restarts it from effectScriptStart
; (effectKind 4 also steers them, Spell_SteerMissiles) and steps again.
Effect_AnimateMissiles:
    jsr Effect_StepScript
    bcs @restartScript
    lda a:.loword(actors+Actor::effectKind),x
    .a8
    cmp #$04
    bne @done
    brl Spell_RotateMissiles
@done:
    rts
@restartScript:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::effectScriptStart),x
    sta a:.loword(actors+Actor::effectScriptPtr),x
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectKind),x
    cmp #$04
    bne Effect_AnimateMissiles
    jsr Spell_SteerMissiles
    sep #$20
    bra Effect_AnimateMissiles

; Steps actor X's effect script (effectScriptPtr, bank $D1): waits animDelay frames, runs command
; bytes ($80+, Effect_ExecScriptCommand), then takes a 2-byte frame entry: frameFlags = byte 0 << 1,
; animDelay = byte 0 & 7 (values 4-7 give 0), weaponPieceIndex = byte 1 * 2 with weaponOffset 0, or
; no pieces for byte 1 = $FF. On a target (EFFECT_ON_TARGET) it moves the speeds and +$36 into
; effectSpeedX / effectMoveDelay and clears them. Out: carry set = script ended, clear otherwise.
Effect_StepScript:
    .a8
    lda #$D1
    sta z:animScriptPtr+2
    lda a:.loword(actors+Actor::animDelay),x
    beq @readScript
    dec a
    sta a:.loword(actors+Actor::animDelay),x
    clc
    rts
@readScript:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::effectScriptPtr),x
    sta z:animScriptPtr
@nextCommand:
    sep #$20
    .a8
    lda [animScriptPtr]
    bpl @notCommand
    jsr Effect_ExecScriptCommand
    bcs @nextCommand
@notCommand:
    sep #$20
    lda a:.loword(actors+Actor::effectState),x
    cmp #EFFECT_ON_TARGET
    bne @frameByte
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xSpeed),x
    sta a:.loword(actors+Actor::effectSpeedX),x
    lda a:.loword(actors+54),x
    sta a:.loword(actors+Actor::effectMoveDelay),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+54),x
@frameByte:
    rep #$20
    lda z:animScriptPtr
    inc a
    inc a
    sta a:.loword(actors+Actor::effectScriptPtr),x
    sep #$20
    .a8
    inc a:.loword(actors+Actor::frameChanged),x
    rep #$20
    .a16
    lda [animScriptPtr]
    sep #$20
    .a8
    pha
    asl a
    sta a:.loword(actors+Actor::frameFlags),x
    pla
    and #$07
    cmp #$04
    bcc @storeDelay
    lda #$00
@storeDelay:
    sta a:.loword(actors+Actor::animDelay),x
    xba
    cmp #$FF
    beq @endFrame
    rep #$20
    .a16
    and #$00FF
    asl a
    sta a:.loword(actors+Actor::weaponPieceIndex),x
    sep #$20
    .a8
    stz a:.loword(actors+Actor::weaponOffset),x
    clc
    rts
@endFrame:
    stz a:.loword(actors+Actor::frameChanged),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    clc
    rts

; Exit for a finished effect script: pulls the return address into Effect_StepScript (ply) and
; returns with carry set to Effect_StepScript's caller.
Effect_ExitScriptEnded:
    ply
    sec
    rts

; Runs an effect-script command for Effect_StepScript. In: A (8-bit) = command byte ($80+). $FF:
; returns from a sub-script (animCallActive, animReturnPos) or ends the script
; (Effect_ExitScriptEnded). Others go to the animation-script handlers: AnimScript_Cmd1Byte
; ($80-$AF), Cmd2Byte ($B0-$EF), Cmd3Byte ($F0-$F7), Cmd4Byte ($F8-$FE). Out: carry set = go on.
Effect_ExecScriptCommand:
    .a8
    cmp #$FF
    bne @notEnd
    lda #$00
    sta a:.loword(actors+Actor::animDelay),x
    lda a:.loword(actors+Actor::animCallActive),x
    beq @scriptEnded
    stz a:.loword(actors+Actor::animCallActive),x
    rep #$20
    .a16
    lda a:.loword(actors+Actor::animReturnPos),x
    sta z:animScriptPtr
    sec
    rts
@scriptEnded:
    brl Effect_ExitScriptEnded
@notEnd:
    .a8
    cmp #$B0
    bcs @cmdB0Up
    jsl AnimScript_Cmd1Byte
    sec
    rts
@cmdB0Up:
    cmp #$F0
    bcs @cmdF0Up
    jsl AnimScript_Cmd2Byte
    sec
    rts
@cmdF0Up:
    cmp #$F8
    bcs @cmdF8Up
    jsl AnimScript_Cmd3Byte
    sec
    rts
@cmdF8Up:
    jsl AnimScript_Cmd4Byte
    sec
    rts

; Per-frame motion of actor X's effect, by effectState & EFFECT_STATE_MASK: EFFECT_MISSILES ->
; Spell_UpdateMissiles, EFFECT_ON_TARGET -> Effect_MoveOnTarget, EFFECT_NUMBER -> pop-up bounce:
; popupPhase += popupPhaseStep; each time the phase wraps to 0 the step doubles and popupAmplitude
; halves, and once the amplitude is below 2 the fade starts (popupFadeTimer from $F8, -7 a frame;
; Effect_CloseNumberDigits, then Effect_EndNumberPopup when it borrows); otherwise
; Effect_PositionNumberPopup. In: X = actor. A 8-bit on exit. Entered with jsl; RTL.
Effect_UpdateMotion:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectState),x
    and #EFFECT_STATE_MASK
    cmp #EFFECT_NUMBER
    beq @numberBounce
    cmp #EFFECT_MISSILES
    bne @notMissiles
    jsr Spell_UpdateMissiles
    rtl
@notMissiles:
    cmp #EFFECT_ON_TARGET
    bne @done
    jsr Effect_MoveOnTarget
@done:
    rtl
@numberBounce:
    lda a:.loword(actors+Actor::popupFadeTimer),x
    bne @countDownClose
    lda a:.loword(actors+Actor::popupPhase),x
    clc
    adc a:.loword(actors+Actor::popupPhaseStep),x
    sta a:.loword(actors+Actor::popupPhase),x
    bne Effect_PositionNumberPopup
    asl a:.loword(actors+Actor::popupPhaseStep),x
    lda a:.loword(actors+Actor::popupAmplitude),x
    lsr a
    sta a:.loword(actors+Actor::popupAmplitude),x
    cmp #$02
    bcs Effect_PositionNumberPopup
    lda #$FF
@countDownClose:
    sec
    sbc #$07
    sta a:.loword(actors+Actor::popupFadeTimer),x
    bcc Effect_EndNumberPopup
    bra Effect_CloseNumberDigits
    ; Lone RTL after the routine's last instruction; nothing branches, jumps or points here.
@unreachedRtl:
    rtl

; Places the bouncing number: rise = hi(min(SineQuarterTable[|popupPhase| & $7F], $FF) *
; popupAmplitude); effectY = (typeRecord+4 & $7F) - rise, effectPieces+1 = rise / 2, effectPieces+9 =
; rise / 4; then Effect_LoadNumberColors. Reached by branch from Effect_UpdateMotion; RTL.
; In: X = actor.
Effect_PositionNumberPopup:
    lda a:.loword(actors+Actor::popupPhase),x
    bpl @absPhase
    .a8
    eor #$FF
@absPhase:
    rep #$20
    .a16
    and #$007F
    asl a
    asl a
    phx
    tax
    lda f:SineQuarterTable,x
    plx
    cmp #$0100
    sep #$20
    .a8
    bcc @storeSine
    lda #$FF
@storeSine:
    sta f:WRMPYA
    lda a:.loword(actors+Actor::popupAmplitude),x
    sta f:WRMPYB
    nop
    nop
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    xba
    pha
    and #$00FF
    eor #$FFFF
    inc a
    sta a:.loword(actors+Actor::effectY),x
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::effectY),x
    sta a:.loword(actors+Actor::effectY),x
    pla
    sep #$20
    .a8
    lsr a
    sta a:.loword(actors+Actor::effectPieces+1),x
    lsr a
    sta a:.loword(actors+Actor::effectPieces+9),x
    jsr Effect_LoadNumberColors
    rtl

; Fade step of the number pop-up: while A (popupFadeTimer) < $38, moves effectPieces+0 up and
; effectPieces+8 down one step each toward effectPieces+4 (outer digits close in), then
; Effect_LoadNumberColors. In: A 8-bit, X = actor. Reached by bra from Effect_UpdateMotion; RTL.
Effect_CloseNumberDigits:
    .a8
    cmp #$38
    bcs @loadColors
    lda a:.loword(actors+Actor::effectPieces),x
    cmp a:.loword(actors+Actor::effectPieces+4),x
    beq @testRightDigit
    inc a:.loword(actors+Actor::effectPieces),x
@testRightDigit:
    lda a:.loword(actors+Actor::effectPieces+8),x
    cmp a:.loword(actors+Actor::effectPieces+4),x
    beq @loadColors
    dec a:.loword(actors+Actor::effectPieces+8),x
@loadColors:
    jsr Effect_LoadNumberColors
    rtl

; Ends the number pop-up of actor X: clears frameChanged, pendingHits, effectState and
; effectPieceCount. Objects (X >= $600) while objectSetupMode bit 7 only get actors+1 = 1; others
; get frameChanged = 1, effectActor = X, their base colour set back (Actor_LoadBaseColorSetFar) and
; their stream entries blanked (Effect_ClearStreamEntries; A 16-bit on exit). RTL.
Effect_EndNumberPopup:
    sep #$20
    .a8
    stz a:.loword(actors+Actor::frameChanged),x
    stz a:.loword(actors+Actor::pendingHits),x
    stz a:.loword(actors+Actor::effectState),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    bit z:objectSetupMode
    bpl @restoreActor
    .i16
    cpx #$0600
    bcc @restoreActor
    lda #$01
    sta a:.loword(actors+1),x
    rtl
@restoreActor:
    lda #$01
    sta a:.loword(actors+Actor::frameChanged),x
    stx z:effectActor
    jsl Actor_LoadBaseColorSetFar
    jsr Effect_ClearStreamEntries
    rtl

; Writes the digit tiles of popupNumber into actor X's stream entries (Y = effectStreamPtr after
; Effect_ClearStreamEntries); tile base popupTileBase = X * 8 + $2800. Below 50: small digits (base +
; $500, one entry per digit at +0/+8/+$10); 50-199: large digits at base + $280; 200 and up: large
; digits at base (two entries per digit, second +$20). Blank ($CB00) digits are skipped.
; In: X = actor. A/X/Y 16-bit on exit.
Effect_BuildNumberTiles:
    jsr Effect_SplitNumberDigits
    jsr Effect_ClearStreamEntries
    rep #$30
    .a16
    .i16
    txa
    asl a
    asl a
    asl a
    clc
    adc #$2800
    sta z:popupTileBase
    lda z:popupNumber
    cmp #$0032
    bcs @notSmall
    bra @smallDigits
@notSmall:
    cmp #$00C8
    bcs @placeDigits
    lda z:popupTileBase
    clc
    adc #$0280
    sta z:popupTileBase
@placeDigits:
    lda z:popupDigitLeft
    bmi @middleDigit
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:popupTileBase
    sta a:$0000,y
    clc
    adc #$0020
    sta a:$0004,y
@middleDigit:
    lda z:popupDigitMiddle
    bmi @rightDigit
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:popupTileBase
    sta a:$0008,y
    clc
    adc #$0020
    sta a:$000C,y
@rightDigit:
    lda z:popupDigitRight
    bmi @done
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:popupTileBase
    sta a:$0010,y
    clc
    adc #$0020
    sta a:$0014,y
@done:
    rts
@smallDigits:
    lda z:popupTileBase
    clc
    adc #$0500
    sta z:popupTileBase
    lda z:popupDigitLeft
    bmi @smallMiddle
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:popupTileBase
    sta a:$0000,y
@smallMiddle:
    lda z:popupDigitMiddle
    bmi @smallRight
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:popupTileBase
    sta a:$0008,y
@smallRight:
    lda z:popupDigitRight
    bmi @smallDone
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:popupTileBase
    sta a:$0010,y
@smallDone:
    rts

; Splits popupNumber into decimal digits with the hardware divider: popupDigitRight = ones,
; popupDigitMiddle = tens, popupDigitLeft = hundreds; unused digits stay $CB00 (blank). One-digit
; numbers exit through Effect_CenterOneDigit, two-digit ones through Effect_OffsetTwoDigits.
; In: X = actor (for Effect_OffsetTwoDigits).
Effect_SplitNumberDigits:
    rep #$20
    .a16
    lda #$CB00
    sta z:popupDigitMiddle
    sta z:popupDigitLeft
    lda z:popupNumber
    sta f:WRDIVL
    sep #$20
    .a8
    jsr Math_DivideLoadedBy10
    sta z:popupDigitRight
    stz z:popupDigitRight+1
    lda f:RDDIVL
    beq Effect_CenterOneDigit
    jsr Math_DivideByteBy10
    sta z:popupDigitMiddle
    stz z:popupDigitMiddle+1
    lda f:RDDIVL
    beq Effect_OffsetTwoDigits
    sta z:popupDigitLeft
    stz z:popupDigitLeft+1
    rts

; Divides the 8-bit A (the previous quotient) by 10: WRDIVL = A, WRDIVH = 0, then falls into
; Math_DivideLoadedBy10. Out: A = remainder, quotient in RDDIVL.
Math_DivideByteBy10:
    sta f:WRDIVL
    .a8
    lda #$00
    sta f:WRDIVH

; Divides the dividend already in WRDIVL/H by 10 (hardware divider) and waits.
; Out: A (8-bit) = remainder (RDMPYL), quotient in RDDIVL.
Math_DivideLoadedBy10:
    .a8
    lda #$0A
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda f:RDMPYL
    rts

; One digit: moves popupDigitRight to popupDigitMiddle and blanks the right digit ($CB00), so the
; digit is centred. A 16-bit on exit.
Effect_CenterOneDigit:
    rep #$20
    .a16
    lda z:popupDigitRight
    sta z:popupDigitMiddle
    lda #$CB00
    sta z:popupDigitRight
    rts

; Two digits: effectX of actor X = -4 (shifts the pair so it stays centred). A 16-bit on exit.
Effect_OffsetTwoDigits:
    rep #$20
    .a16
    lda #$FFFC
    sta a:.loword(actors+Actor::effectX),x
    rts

; Blanks the 16 words of actor X's tileStreamList entries ($CB00 each).
; In: X = actor. Out: Y = effectStreamPtr, A 16-bit.
Effect_ClearStreamEntries:
    rep #$20
    .a16
    ldy a:.loword(actors+Actor::effectStreamPtr),x
    lda #$CB00
    sta a:$0000,y
    sta a:$0002,y
    sta a:$0004,y
    sta a:$0006,y
    sta a:$0008,y
    sta a:$000A,y
    sta a:$000C,y
    sta a:$000E,y
    sta a:$0010,y
    sta a:$0012,y
    sta a:$0014,y
    sta a:$0016,y
    sta a:$0018,y
    sta a:$001A,y
    sta a:$001C,y
    sta a:$001E,y
    rts

; Picks the number pop-up's shade and loads colour set effectColorSet | shade. Rising
; (popupFadeTimer 0): shade 1 unless popupPhaseStep = 8, then 0 while popupPhase < $30, 1 below $80,
; 2 from $80. Fading: shade 1 from $E0, else (timer >> 5) ^ 7 (or 1 if that is below 3).
; Falls into Actor_LoadColorSet. In: X = actor.
Effect_LoadNumberColors:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::popupFadeTimer),x
    beq @rising
    cmp #$E0
    bcs @shade1
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    eor #$07
    cmp #$03
    bcs @addShade
    bcc @shade1
@rising:
    lda a:.loword(actors+Actor::popupPhaseStep),x
    cmp #$08
    bne @shade1
    lda a:.loword(actors+Actor::popupPhase),x
    cmp #$80
    bcs @shade2
    cmp #$30
    bcs @shade1
    lda #$00
    bra @addShade
@shade1:
    lda #$01
    bra @addShade
@shade2:
    lda #$02
@addShade:
    ora a:.loword(actors+Actor::effectColorSet),x

; Copies colour set A (Anim_ColorSets + A * 10, 5 colours) into spritePaletteShadow at the
; actor's colorSetOffset. In: A 8-bit = colour set, X = actor. Out: Y = colorSetOffset, A 8-bit;
; X preserved.
Actor_LoadColorSet:
    phx
    sta f:WRMPYA
    .a8
    lda #$0A
    sta f:WRMPYB
    ldy a:.loword(actors+Actor::colorSetOffset),x
    nop
    rep #$20
    .a16
    lda f:RDMPYL
    tax
    lda f:Anim_ColorSets,x
    sta a:spritePaletteShadow,y
    lda f:Anim_ColorSets+2,x
    sta a:spritePaletteShadow+2,y
    lda f:Anim_ColorSets+4,x
    sta a:spritePaletteShadow+4,y
    lda f:Anim_ColorSets+6,x
    sta a:spritePaletteShadow+6,y
    lda f:Anim_ColorSets+8,x
    sta a:spritePaletteShadow+8,y
    plx
    sep #$20
    .a8
    rts

; Loads actor effectActor's effectColorSet (jmp Actor_LoadColorSet). Out: X = effectActor,
; X 16-bit, A 8-bit.
Actor_LoadEffectColorSet:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx z:effectActor
    lda a:.loword(actors+Actor::effectColorSet),x
    jmp Actor_LoadColorSet

; Far: loads actor effectActor's baseColorSet (Actor_LoadColorSet). Out: X = effectActor. RTL.
Actor_LoadBaseColorSetFar:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx z:effectActor
    lda a:.loword(actors+Actor::baseColorSet),x
    jsr Actor_LoadColorSet
    rtl

; Expands the 50 digit tiles (Anim_Scripts+38144) into actor X's effectTileBuffer slot at
; offset $0800 (Gfx_ExpandTilesForActor). In: X = actor (-> effectActor).
Effect_LoadDigitTiles:
    rep #$30
    .a16
    .i16
    stx z:effectActor
    lda #$0032
    sta z:expandTileCount
    lda #$0800
    sta z:expandDestOffset
    ldy #.loword(Gfx_EffectDigitTiles-24)
    lda #^(Gfx_EffectDigitTiles-24)
    jsl Gfx_ExpandTilesForActor
    rts

; Expands the caster's 64 spell tiles: Gfx_CasterTiles + spiritCasterEntry+1 * 48 into actor X's
; tile slot at offset 0, then jumps to Actor_LoadEffectColorSet. In: X = actor (-> effectActor),
; spiritCasterEntry (set by Spell_StartEffect).
Spell_LoadCasterTiles:
    rep #$30
    .a16
    .i16
    stx z:effectActor
    lda #$0040
    sta z:expandTileCount
    lda z:spiritCasterEntry+1
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:casterBlockTimes16
    asl a
    adc z:casterBlockTimes16
    adc #.loword(Gfx_CasterTiles)
    tay
    lda #$0000
    sta z:expandDestOffset
    lda #^Gfx_CasterTiles
    jsl Gfx_ExpandTilesForActor
    jmp Actor_LoadEffectColorSet

; Expands the 64 effect tiles shared by casting, spells and item effects (Gfx_WeaponTiles2+27864)
; into actor effectActor's tile slot at offset $0800. In: effectActor. Out: X = effectActor.
Effect_LoadCommonTiles:
    rep #$30
    .a16
    .i16
    ldx z:effectActor
    lda #$0040
    sta z:expandTileCount
    lda #$0800
    sta z:expandDestOffset
    ldy #.loword(Gfx_WeaponTiles2+27864)
    lda #^(Gfx_WeaponTiles2+27864)
    jsl Gfx_ExpandTilesForActor
    rts

; Far: Effect_LoadCommonTiles, then Actor_LoadEffectColorSet. RTL.
Effect_LoadCommonTilesFar:
    jsr Effect_LoadCommonTiles
    jsr Actor_LoadEffectColorSet
    rtl

; Expands a spell's effect tiles. In: A 16-bit: low byte & $7F = spell (Stats_Spells record,
; $40 bytes), high byte = selector (-> effectTileSelector): tile word at record +2 when its low
; nibble is below 8, else +4, or +6 when bit 7 is also set; X = actor (-> effectActor). Falls into
; Gfx_LoadEffectTilesByWord with that word.
Spell_LoadEffectTiles:
    stx z:effectActor
    rep #$20
    .a16
    pha
    and #$007F
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta z:spellRecordOffset
    pla
    sep #$20
    .a8
    .i16
    ldy #$0002
    xba
    sta z:effectTileSelector
    and #$0F
    cmp #$08
    bcc @readRecord
    iny
    iny
    bit z:effectTileSelector
    bpl @readRecord
    iny
    iny
@readRecord:
    rep #$20
    .a16
    tya
    clc
    adc z:spellRecordOffset
    tax
    lda f:Stats_Spells,x

; Expands effect tiles from bank $D4 by tile word A: offset (A & $7FF) * 24. Bit 11 clear: $7F
; tiles at slot offset 0; bit 11 set: 64 tiles, then Effect_LoadCommonTiles at $0800.
; In: A 16-bit, effectActor. Out: X = effectActor. Also entered by jmp from Item_LoadEffectTiles.
Gfx_LoadEffectTilesByWord:
    ldx z:effectActor
    pha
    .a16
    and #$07FF
    asl a
    asl a
    asl a
    sta z:tileIndexTimes8
    asl a
    adc z:tileIndexTimes8
    tay
    pla
    bit #$0800
    bne @withCommonTiles
    lda #$007F
    sta z:expandTileCount
    lda #$0000
    sta z:expandDestOffset
    lda #$00D4
    jsl Gfx_ExpandTilesForActor
    ldx z:effectActor
    rts
@withCommonTiles:
    lda #$0040
    sta z:expandTileCount
    lda #$0000
    sta z:expandDestOffset
    lda #$00D4
    jsl Gfx_ExpandTilesForActor
    jsr Effect_LoadCommonTiles
    ldx z:effectActor
    rts

; Expands an item's effect tiles: word Stats_Items+8 + X (jmp Gfx_LoadEffectTilesByWord).
; In: X = item record offset, Y = actor (-> effectActor).
Item_LoadEffectTiles:
    rep #$20
    .a16
    sty z:effectActor
    lda f:Stats_Items+8,x
    jmp Gfx_LoadEffectTilesByWord

; A = castFlags (high) / spellId (low) of actor X; falls into Spell_GetEffectBlockOffset.
Spell_GetCasterEffectBlock:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::castFlags),x
    xba
    lda a:.loword(actors+Actor::spellId),x

; Converts A (low = spell, high = effect kind) into the Stats_Spells offset of that effect's
; sub-record: (low & $7F) * 64 (also left in effectBlockBase) plus $30 when high = $88, else
; ((high & $0E) * 4 + 8) & $3F. Out: A 16-bit.
Spell_GetEffectBlockOffset:
    rep #$20
    .a16
    pha
    and #$007F
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta z:effectBlockBase
    pla
    sep #$20
    .a8
    xba
    cmp #$88
    bne @notKind88
    lda #$30
    bra @combine
@notKind88:
    rep #$20
    .a16
    and #$000E
    asl a
    asl a
    clc
    adc #$0008
@combine:
    rep #$20
    and #$003F
    ora z:effectBlockBase
    rts

; Starts the effect of the spell actor X has cast: clears animDelay, weaponOffset and
; effectPieceCount (effectState too, and stops, while partyScriptControl bit 7). Objects go to
; Spell_LaunchMissiles. Characters: Spell_SetMissileStartOffset, effectState = EFFECT_CAST_ANIM,
; effectScriptPtr = word 0 of the Stats_Spells record, weaponPieceTable and spiritCasterEntry from
; Spell_SpiritCasterTable[spellSpirit & 7], effectColorSet = $F0 | colour nibble (low nibble for
; slots 0-1, high for slot 2), then Spell_LoadCasterTiles. In: X = caster. Entered with jsl; RTL.
Spell_StartEffect:
    sep #$20
    .a8
    stz a:.loword(actors+Actor::animDelay),x
    stz a:.loword(actors+Actor::weaponOffset),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    bit z:partyScriptControl
    bpl @allowed
    stz a:.loword(actors+Actor::effectState),x
    rtl
@allowed:
    .i16
    cpx #$0600
    bcc @character
    jsr Spell_LaunchMissiles
    rtl
@character:
    stx z:effectActor
    jsr Spell_SetMissileStartOffset
    sep #$20
    lda #EFFECT_CAST_ANIM
    sta a:.loword(actors+Actor::effectState),x
    lda a:.loword(actors+Actor::spellId),x
    txy
    rep #$20
    .a16
    and #$007F
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    rep #$20
    lda f:Stats_Spells,x
    sta a:.loword(actors+Actor::effectScriptPtr),y
    lda a:.loword(actors+Actor::spellSpirit),y
    and #$0007
    asl a
    asl a
    tax
    lda f:Spell_SpiritCasterTable+2,x
    sta a:.loword(actors+Actor::weaponPieceTable),y
    lda f:Spell_SpiritCasterTable,x
    sta z:spiritCasterEntry
    sep #$20
    .a8
    cpy #$0400
    bcc @storeColorSet
    lsr a
    lsr a
    lsr a
    lsr a
@storeColorSet:
    ora #$F0
    sta a:.loword(actors+Actor::effectColorSet),y
    tyx
    rep #$20
    .a16
    jsr Spell_LoadCasterTiles
    rtl

; Launches the spell missiles of caster X: effectActor = X, clears animDelay and effectPieceCount,
; Spell_SetupMissiles; with no missile (carry clear) jumps to Spell_HitAllTargets. Otherwise loads the
; effect tiles and, from the caster's effect sub-record, effectColorSet (+0), weaponPieceTable (+2)
; and effectScriptPtr/effectScriptStart (+4), sets effectState = EFFECT_MISSILES on the caster and
; jumps to Actor_LoadColorSet.
Spell_LaunchMissiles:
    stx z:effectActor
    sep #$20
    .a8
    stz a:.loword(actors+Actor::animDelay),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    jsr Spell_SetupMissiles
    bcs @hasMissiles
    jmp Spell_HitAllTargets
@hasMissiles:
    sep #$20
    lda a:.loword(actors+Actor::castFlags),x
    xba
    lda a:.loword(actors+Actor::spellId),x
    jsr Spell_LoadEffectTiles
    jsr Spell_GetCasterEffectBlock
    txy
    tax
    sep #$20
    lda f:Stats_Spells,x
    sta a:.loword(actors+Actor::effectColorSet),y
    lda #EFFECT_MISSILES
    sta a:.loword(actors+Actor::effectState),y
    rep #$20
    .a16
    lda f:Stats_Spells+2,x
    sta a:.loword(actors+Actor::weaponPieceTable),y
    lda f:Stats_Spells+4,x
    sta a:.loword(actors+Actor::effectScriptPtr),y
    sta a:.loword(actors+Actor::effectScriptStart),y
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectColorSet),y
    tyx
    jmp Actor_LoadColorSet

; Starts the spell effect on target Y (EFFECT_ON_TARGET) unless partyScriptControl bit 7 or Y is
; held by a running event: clears effectItemId and pendingSpellHit, effectKind = pendingSpellKind,
; loads tiles and the effect sub-record of pendingSpellId/pendingSpellFlags (effectColorSet +0,
; weaponPieceTable +2, effectScriptPtr +6); saves actionKind, animCallActive, colorCycle2,
; animReturnPos and speeds into the saved* fields, sets actionKind = $40 and clears motion and
; effect fields; kind 7 becomes kind 0 with effectY = -$40. Jumps to Actor_LoadColorSet (X = Y).
Effect_StartOnTarget:
    sep #$20
    .a8
    lda #$00
    sta a:.loword(actors+Actor::effectItemId),y
    sta a:.loword(actors+Actor::pendingSpellHit),y
    lda z:partyScriptControl
    bmi @held
    lda z:eventState
    beq @start
    .i16
    cpy #$0600
    bcc @characterTarget
    cpy z:eventOtherActor
    bne @start
    beq @held
@characterTarget:
    cpy z:eventTriggerActor
    bne @start
@held:
    rts
@start:
    lda a:.loword(actors+Actor::pendingSpellKind),y
    sta a:.loword(actors+Actor::effectKind),y
    lda a:.loword(actors+Actor::pendingSpellFlags),y
    xba
    lda a:.loword(actors+Actor::pendingSpellId),y
    rep #$20
    .a16
    pha
    tyx
    jsr Spell_LoadEffectTiles
    txy
    rep #$20
    pla
    jsr Spell_GetEffectBlockOffset
    tax
    sep #$20
    .a8
    lda f:Stats_Spells,x
    sta a:.loword(actors+Actor::effectColorSet),y
    lda #EFFECT_ON_TARGET
    sta a:.loword(actors+Actor::effectState),y
    lda a:.loword(actors+Actor::actionKind),y
    sta a:.loword(actors+Actor::savedActionKind),y
    lda a:.loword(actors+Actor::animCallActive),y
    sta a:.loword(actors+Actor::savedAnimCallActive),y
    lda #$40
    sta a:.loword(actors+Actor::actionKind),y
    lda #$00
    sta a:.loword(actors+Actor::pieceAnimFlags),y
    sta a:.loword(actors+Actor::animCallActive),y
    sta a:.loword(actors+Actor::animDelay),y
    sta a:.loword(actors+Actor::frameChanged),y
    sta a:.loword(actors+Actor::weaponOffset),y
    sta a:.loword(actors+Actor::effectPieceCount),y
    rep #$20
    .a16
    lda a:.loword(actors+Actor::colorCycle2),y
    sta a:.loword(actors+Actor::savedColorCycle2),y
    lda a:.loword(actors+Actor::colorCycle2+2),y
    sta a:.loword(actors+Actor::savedColorCycle2Hi),y
    lda a:.loword(actors+Actor::animReturnPos),y
    sta a:.loword(actors+Actor::savedAnimReturnPos),y
    lda a:.loword(actors+Actor::xSpeed),y
    sta a:.loword(actors+Actor::savedSpeeds),y
    lda a:.loword(actors+Actor::zSpeed),y
    sta a:.loword(actors+Actor::savedZSpeed),y
    lda f:Stats_Spells+6,x
    sta a:.loword(actors+Actor::effectScriptPtr),y
    lda f:Stats_Spells+2,x
    sta a:.loword(actors+Actor::weaponPieceTable),y
    lda #$0000
    sta a:.loword(actors+Actor::colorCycle2),y
    sta a:.loword(actors+Actor::xSpeed),y
    sta a:.loword(actors+Actor::zSpeed),y
    sta a:.loword(actors+Actor::effectX),y
    sta a:.loword(actors+Actor::effectY),y
    sta a:.loword(actors+Actor::effectSpeedX),y
    sta a:.loword(actors+Actor::effectMoveDelay),y
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectKind),y
    cmp #$07
    bne @loadColors
    lda #$00
    sta a:.loword(actors+Actor::effectKind),y
    lda #$C0
    sta a:.loword(actors+Actor::effectY),y
    lda #$FF
    sta a:.loword(actors+Actor::effectY+1),y
@loadColors:
    lda a:.loword(actors+Actor::effectColorSet),y
    tyx
    jmp Actor_LoadColorSet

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
    cpx #$0600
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
    lda #$FF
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
; beyond slot 0 along facing. Out: carry set. Reached by brl from Spell_SetupMissiles.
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
    bne @straightMissiles
    lda #$80
    sta a:.loword(actors+Actor::missileSlots+$10+MissileSlot::target+1),x
@straightMissiles:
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
    cmp #$01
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
    cpx #$0600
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
    cpy #$0600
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
    cpx #$0600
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
    cpx #$0600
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
; instead byte +$01 = 2 (Effect_EndNumberPopup stores 1 there in the same mode).
Effect_FlagSetupObjectRestore:
    .a8
    lda #$02
    sta a:.loword(actors+1),x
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
; top; when the larger leg's low byte is below $18 returns carry clear (arrived). Else, from speed
; $20 up, turns missileHeading toward the Math_AtanTable angle by max(3, (~leg) >> 5) (snaps when
; within 4), and computes missileStepX/Y = speed * SineQuarterTable / 2 >> 8 plus fraction
; (missileFracX/Y), / 8, signed by quadrant. Out: carry set. In: X = caster, missileHeading/
; missileSpeed, missileFracX/Y.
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
    bit z:steerTargetAngle+1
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
