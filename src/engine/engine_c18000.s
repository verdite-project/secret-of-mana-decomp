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

; Stub: jmp Event_TriggerFarResetDP (C1:E753). Called by the orb/mana-magic
; code and treasure code to start an event (A = event id).
Stub_Event_TriggerFarResetDP:
    jmp Event_TriggerFarResetDP

; Stub: jmp AnimScript_ExecCmdFar.
Stub_AnimScript_ExecCmdFar:
    jmp AnimScript_ExecCmdFar

; Stub: jmp Gfx_ExpandTilesForActor. No caller found in the ROM.
Stub_Gfx_ExpandTilesForActor:
    jmp Gfx_ExpandTilesForActor

; Stub: jmp Gfx_ExpandTilesWithColorSet (module_e_1 / weapon tile code).
Stub_Gfx_ExpandTilesWithColorSet:
    jmp Gfx_ExpandTilesWithColorSet

; Stub: jmp Actor_StartActionAnim. No direct jsl found; kept with the table.
Stub_Actor_StartActionAnim:
    jmp Actor_StartActionAnim

; Stub: jmp Spell_CastFar.
Stub_Spell_CastFar:
    jmp Spell_CastFar

; Stub: jmp Map_DrawScreenFarResetDP. No direct jsl found; kept with the table.
Stub_Map_DrawScreenFarResetDP:
    jmp Map_DrawScreenFarResetDP

; Starts a damage/heal number pop-up over an actor, unless partyScriptControl
; bit 7 is set. In: A = colour set, X = actor, Y = number. Entered with jsl;
; sets D = $0000, DB = $7E and restores both. Sets $E061,x = 1.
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

; Far wrapper (via the stub at C1:8012): D = $0000, then draws the map screen.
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

; Far wrapper (via C1:800C): D = $0000, DB = $7E, then starts an action
; animation for actor X.
Actor_StartActionAnim:
    php
    phy
    sep #$20
    .a8
    sta a:$E011,x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    jsr Actor_StopMotion
    lda #$40
    sta a:$E01C,x
    lda #$80
    sta a:$E064,x
    ply
    plp
    rtl

; Far wrapper (via C1:800F): D = $0000, DB = $7E, then starts a spell cast.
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

; Per-frame combat update gate, called from the actor animation update
; (C0:F4CB). Returns at once while a map change, partyScriptControl bit 7,
; mapChangeFlags bit 2 or $52 is active, and for the actors held by a running
; event. Objects ($0600+) only run on 3-object battle maps (mapEntityMode bit 7).
; In: X = actor, D = $0000. Falls through into Actor_RunCombatUpdate with A = 0.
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

; Runs Combat_UpdateActor (C0:002D) for actor X and acts on its event code:
; 0 = nothing; 1 = show a number (Y = value, X returned = colour set);
; 2 = hit reaction: action id = B | $80, stop motion, $1C = $40, $30 = $FF;
; 3 = redraw the HUD numbers; 4 = apply refresh flags (A bits 0-3).
; In: X = actor. Entered with jsl; returns with rtl.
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

; Starts the number pop-up effect (EFFECT_NUMBER) on actor X; loads the digit
; tiles first if no effect was running, then builds the number tiles. Returns
; at once if another effect is running. In: X = actor, popupNumber = number.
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

; Per-frame effect animation, chosen by effectState bits 5-7: casting
; animation, missiles or effect on target. In: A = effectState, X = actor.
; Entered with jsl (C0:F1EC).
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

; Effect on target (EFFECT_ON_TARGET): steps the effect script, moves the
; target, and when the script ends restores the target's saved state.
; Skips the step for effectKind 5 with pieceAnimFlags. When the script ends it clears effectState,
; frameChanged and effectPieceCount, then Effect_RestoreTargetState and Effect_RestoreActorGraphics;
; after item effect 6 it triggers event returnDoor | $800 (when returnDoor is set) and clears doorMode.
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
; else Stub_Spell_HandleOrbOrManaMagic; then restores the colour set (Actor_RestorePalettesOfY) and the
; actor fields saved at $121-$135. Does not clear effectState or reload graphics: Effect_AnimateOnTarget
; does that.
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

; Character cast animation (EFFECT_CAST_ANIM): steps the effect script.
Effect_AnimateCaster:
    jsr Effect_StepScript
    bcs @launch
    rts
@launch:
    jmp Spell_LaunchMissiles

; Missile effect (EFFECT_MISSILES): steps the script and updates the missiles.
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

; Steps actor X's effect script (bank $D1, effectScriptPtr): waits animDelay
; frames, reads a frame byte (< $F0) or runs a command byte. Out: carry set =
; script ended.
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

; Exit for a finished effect script: sets carry and returns.
Effect_ExitScriptEnded:
    ply
    sec
    rts

; Runs an effect script command ($F0-$FF): loop start, loop back, sub-script
; call/return (animCallActive, animReturnPos), end.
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

; Per-frame motion of an actor's effect: number pop-up rise, missile or
; on-target movement, chosen by effectState. In: X = actor. Entered with jsl.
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

; Moves the number pop-up along an arc: offset = sine (C0:FD22, phase $11E) *
; amplitude $11D, stored in $11A. Reached by jmp from Effect_UpdateMotion (jsl
; frame), so it returns with rtl.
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

; Pop-up digit spacing: while A < $38, moves $D0 up and $D8 down toward $D4, then
; reloads the number colours. Returns with rtl (Effect_UpdateMotion frame).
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

; Ends the number pop-up: clears $0C, pendingHits, effectState and the piece
; count. Objects in the $5C bit 7 mode get byte $01 = 1; others get $0C = 1,
; their base colour set back and their stream entries cleared. Returns with rtl.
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

; Builds the tile stream entries for the digits of z:$1E. Numbers below 50 and
; 200 select different digit styles. In: X = actor.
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

; Splits z:$1E into decimal digits with the divider (z:$00 = ones, z:$02 =
; tens, z:$04 = hundreds, $CB00 = blank). Exits through Effect_CenterOneDigit
; or Effect_OffsetTwoDigits for 1 or 2 digit numbers.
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

; Divides the 8-bit quotient in RDDIVL by 10. Out: A = remainder. Falls into
; Math_DivideLoadedBy10.
Math_DivideByteBy10:
    sta f:WRDIVL
    .a8
    lda #$00
    sta f:WRDIVH

; Divides the dividend already in WRDIVL/H by 10 (hardware divider) and waits.
; Out: A = remainder (RDMPYL), quotient in RDDIVL.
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

; One digit: centres it in the pop-up.
Effect_CenterOneDigit:
    rep #$20
    .a16
    lda z:popupDigitRight
    sta z:popupDigitMiddle
    lda #$CB00
    sta z:popupDigitRight
    rts

; Two digits: actor +$118 = -4 (shifts the pair so it stays centred).
Effect_OffsetTwoDigits:
    rep #$20
    .a16
    lda #$FFFC
    sta a:.loword(actors+Actor::effectX),x
    rts

; Clears actor X's effect entries in tileStreamList (effectStreamPtr).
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

; Loads the number colours into the actor's palette row. Falls into
; Actor_LoadColorSet.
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

; Copies colour set A (D1:F600 + A * 10, 5 colours) into spritePaletteShadow at
; the actor's colorSetOffset. In: A = colour set, X = actor.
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

; Loads actor effectActor's effectColorSet. Jumps to Actor_LoadColorSet.
Actor_LoadEffectColorSet:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx z:effectActor
    lda a:.loword(actors+Actor::effectColorSet),x
    jmp Actor_LoadColorSet

; Far: loads actor effectActor's baseColorSet. Entered with jsl.
Actor_LoadBaseColorSetFar:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx z:effectActor
    lda a:.loword(actors+Actor::baseColorSet),x
    jsr Actor_LoadColorSet
    rtl

; Loads the digit tiles for a number pop-up into effectTileBuffer.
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

; Loads the caster's spell-effect tiles (spellId and $111). Jumps on to the
; common tiles.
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

; Loads the effect tiles shared by all effects into the actor's tile block.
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

; Far: Effect_LoadCommonTiles. Entered with jsl.
Effect_LoadCommonTilesFar:
    jsr Effect_LoadCommonTiles
    jsr Actor_LoadEffectColorSet
    rtl

; Loads a block of effect tiles: A = tile index (bits 0-6, $40 bytes each),
; B = source bank/offset selector. In: X = actor.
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

; Second entry: loads tiles from a 16-bit word in A (C1:86C6).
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

; Loads an item's effect tiles: word from D0:4158 + X. In: Y = actor.
Item_LoadEffectTiles:
    rep #$20
    .a16
    sty z:effectActor
    lda f:Stats_Items+8,x
    jmp Gfx_LoadEffectTilesByWord

; Builds A = $111 (high) / spellId (low) for actor X. Falls into
; Spell_GetEffectBlockOffset.
Spell_GetCasterEffectBlock:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::castFlags),x
    xba
    lda a:.loword(actors+Actor::spellId),x

; Converts an effect block number (A low = index, A high = kind) into a
; tile offset in z:$18 and a bank selector.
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

; Starts a spell's effect on the caster (EFFECT_CAST_ANIM) or straight on its
; target(s): reads the spell record (Stats_Spells), loads effect tiles and
; script. In: X = caster. Entered with jsl.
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

; Launches the missiles of a spell (EFFECT_MISSILES on the missile actor).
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

; Starts the effect on the target (EFFECT_ON_TARGET): saves target state at
; $121-$135, $1C = $40, loads tiles and colour set. In: Y = target.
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

; Sets the missiles' starting offsets from the caster.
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

; Starts casting (EFFECT_CASTING) for actor X: the AI_ACTION_CAST path
; (Ai_RunAndApplyAction) and the menu path both arrive here.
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

; Steers each missile toward its target for one frame.
Spell_SteerMissiles:
    .a8
    lda #$05
    sta a:.loword(actors+Actor::chainStepTimer),x

; Second entry: steers one missile (Y = missile record).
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

; Sets up missiles that spread out from the caster.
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

; Rotates the missiles around the caster.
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

; Sets up the three missile records at actor $110/$120/$130.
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

; Applies a spell to the targets in $116/$126/$136 (Y < 0 = none) once the
; missiles have arrived; kinds $110 >= 8 first run Fx_RunSpellEffectFar.
; In: z:$14 = caster.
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

; Applies the spell to the target actor in A.
Spell_HitTargetInA:
    tay
    phx
    jsr Spell_RecordPendingHit
    rep #$10
    .i16
    plx
    rts

; Records a pending spell hit on target Y (pendingSpellHit, Kind, Id, Flags,
; Caster) and starts its number or on-target effect.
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

; Updates actor X's missiles while any of $110/$120/$130 is set. When none is
; left: a pending spell hit starts Effect_StartOnTarget; otherwise effectState
; is cleared and the actor's graphics restored.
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

; Reloads the actor's normal graphics and colour set after an effect.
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

Effect_RestoreGraphicsDone:
    rts

; Set-up interpreter objects (objectSetupMode bit 7, X >= $0600) skip the weapon-graphics reload;
; instead byte +$01 = 2 (Effect_EndNumberPopup stores 1 there in the same mode).
Effect_FlagSetupObjectRestore:
    .a8
    lda #$02
    sta a:.loword(actors+1),x
    rts

; Runs Spell_UpdateMissile for missile records Y = 0, $10, $20 (none when $110
; = 4); the last call is a fallthrough into Spell_UpdateMissile.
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

; Moves one missile, tests arrival at its target.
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

; Turns a missile's heading toward its target (angle from Math_AtanTable).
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
