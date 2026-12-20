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
    jmp @loc_C18018
@loc_C18018:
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
    bmi @loc_C18039
    lda #$7E
    pha
    plb
    xba
    sta a:.loword(actors+Actor::effectColorSet),x
    lda #$01
    sta a:$E061,x
    sty z:$1E
    jsr Effect_StartNumberPopup
@loc_C18039:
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
    bne @loc_C180B7
    lda z:partyScriptControl
    bmi @loc_C180B7
    lda z:mapChangeFlags
    and #$04
    bne @loc_C180B7
    lda z:eventState
    beq @loc_C180AE
    .i16
    cpx #$0600
    bcc @loc_C180AA
    cpx z:eventOtherActor
    bne @loc_C180AE
    beq @loc_C180B7
@loc_C180AA:
    cpx z:eventTriggerActor
    beq @loc_C180B7
@loc_C180AE:
    bit z:mapEntityMode
    bmi @loc_C180B8
    cpx #$0600
    bcc @loc_C180B8
@loc_C180B7:
    rtl
@loc_C180B8:
    lda #$00

; Runs Combat_UpdateActor (C0:002D) for actor X and acts on its event code:
; 0 = nothing; 1 = show a number (Y = value, X returned = colour set);
; 2 = hit reaction: action id = B | $80, stop motion, $1C = $40, $30 = $FF;
; 3 = redraw the HUD numbers; 4 = apply refresh flags (A bits 0-3).
; In: X = actor. Entered with jsl; returns with rtl.
Actor_RunCombatUpdate:
    phx
    jsl sub_C0002D
    sep #$20
    .a8
    cmp #$00
    beq @done
    cmp #$01
    bne @notNumber
    txa
    plx
    sta a:.loword(actors+Actor::effectColorSet),x
    sty z:$1E
    jsr Effect_StartNumberPopup
    rtl
@notNumber:
    cmp #$02                            ; code 2: hit reaction
    bne @notReaction
    plx
    xba
    ora #$80
    sta a:$E011,x
    jsr Actor_ResetAttackIfActive
    lda #$40
    sta a:$E01C,x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    lda #$FF
    sta a:$E030,x
    rtl
@notReaction:
    cmp #$03                            ; code 3: HUD numbers changed
    bne @notHudChange
    jsr Hud_RedrawNumbers
    rep #$10
    .i16
    plx
@loc_C180FD:
    rtl
@notHudChange:
    cmp #$04                            ; code 4: refresh flags in the low nibble
    bne @done
    txa
    plx
    bit #$0F
    beq @loc_C180FD
    jsr Actor_ApplyRefreshFlags
    rtl
@done:
    plx
    rtl

; Starts the number pop-up effect (EFFECT_NUMBER) on actor X; loads the digit
; tiles first if no effect was running, then builds the number tiles. Returns
; at once if another effect is running. In: X = actor, z:$1E = number.
Effect_StartNumberPopup:
    stx z:$14
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectState),x
    beq @loc_C1811C
    cmp #EFFECT_NUMBER
    beq @loc_C1811F
    rts
@loc_C1811C:
    jsr Effect_LoadDigitTiles
@loc_C1811F:
    ldx z:$14
    jsr Actor_LoadEffectColorSet
    rep #$10
    .i16
    ldx z:$14
    sep #$20
    lda #$03
    sta a:.loword(actors+Actor::effectPieceCount),x
    lda #EFFECT_NUMBER
    sta a:.loword(actors+Actor::effectState),x
    rep #$20
    .a16
    lda a:$E092,x
    and #$3000
    ora a:$E086,x
    sta a:$E0D2,x
    clc
    adc #$0002
    sta a:$E0D6,x
    clc
    adc #$0002
    bit #$0010
    beq @loc_C18155
    adc #$0010
@loc_C18155:
    sta a:$E0DA,x
    lda #$00F4
    sta a:$E0D0,x
    lda #$00FC
    sta a:$E0D4,x
    lda #$0004
    sta a:$E0D8,x
    stz a:$E118,x
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    sta a:$E11A,x
    lda #$2808
    sta a:$E11C,x
    stz a:$E11E,x
    jsr Effect_BuildNumberTiles
    cpx #$0600
    bcs @loc_C1818A
    jsr Hud_RedrawNumbers
@loc_C1818A:
    rep #$10
    ldx z:$14
    rts

; Per-frame effect animation, chosen by effectState bits 5-7: casting
; animation, missiles or effect on target. In: A = effectState, X = actor.
; Entered with jsl (C0:F1EC).
Effect_UpdateAnimation:
    sep #$20
    .a8
    stz a:$E00C,x
    and #EFFECT_STATE_MASK
    cmp #EFFECT_CAST_ANIM
    bne @loc_C1819E
    jsr Effect_AnimateCaster
    rtl
@loc_C1819E:
    cmp #EFFECT_MISSILES
    bne @loc_C181A6
    jsr Effect_AnimateMissiles
    rtl
@loc_C181A6:
    cmp #EFFECT_ON_TARGET
    bne @loc_C181AE
    jsr Effect_AnimateOnTarget
    rtl
@loc_C181AE:
    rtl

; Effect on target (EFFECT_ON_TARGET): steps the effect script, moves the
; target, and when the script ends restores the target's saved state.
Effect_AnimateOnTarget:
    lda a:$E110,x
    .a8
    cmp #$05
    bne @loc_C181BC
    lda a:$E114,x
    beq @loc_C181BC
    rts
@loc_C181BC:
    jsr Effect_StepScript
    bcs @loc_C181C2
    rts
@loc_C181C2:
    sep #$20
    lda a:$E121,x
    pha
    stz a:.loword(actors+Actor::effectState),x
    stz a:$E00C,x
    stz a:.loword(actors+Actor::effectPieceCount),x
    txy
    jsr Effect_RestoreTargetState
    jsr Effect_RestoreActorGraphics
    sep #$20
    pla
    cmp #$06
    bne @loc_C181F1
    rep #$20
    .a16
    lda a:returnDoor
    beq @loc_C181ED
    ora #$0800
    jsl Event_TriggerFar
@loc_C181ED:
    sep #$20
    .a8
    stz z:doorMode
@loc_C181F1:
    rts

; Ends the on-target effect: restores the actor fields saved at $121-$135,
; graphics and colour set, and clears effectState.
Effect_RestoreTargetState:
    phx
    phy
    tyx
    ldy a:.loword(actors+Actor::pendingSpellCaster),x
    lda a:$E118,x
    .a8
    cmp #$01
    bne @loc_C18208
    lda a:$E121,x
    jsl sub_C00033
    bra @loc_C1820C
@loc_C18208:
    jsl sub_C0001E
@loc_C1820C:
    ply
    plx
    sep #$20
    jsr Actor_RestorePalettesOfY
    lda a:$E128,y
    sta a:$E01C,y
    lda a:$E129,y
    sta a:.loword(actors+Actor::animCallActive),y
    lda #$FF
    sta a:.loword(actors+Actor::zSpeed),y
    rep #$20
    .a16
    lda a:$E12E,y
    sta a:$E104,y
    lda a:$E124,y
    sta a:$E106,y
    lda a:$E134,y
    sta a:.loword(actors+Actor::xSpeed),y
    lda a:$E122,y
    sta a:.loword(actors+Actor::zSpeed),y
    lda a:$E12A,y
    sta a:.loword(actors+Actor::animReturnPos),y
    rts

; Character cast animation (EFFECT_CAST_ANIM): steps the effect script.
Effect_AnimateCaster:
    jsr Effect_StepScript
    bcs @loc_C1824B
    rts
@loc_C1824B:
    jmp Spell_LaunchMissiles

; Missile effect (EFFECT_MISSILES): steps the script and updates the missiles.
Effect_AnimateMissiles:
    jsr Effect_StepScript
    bcs @loc_C1825E
    lda a:$E110,x
    .a8
    cmp #$04
    bne @loc_C1825D
    brl Spell_RotateMissiles
@loc_C1825D:
    rts
@loc_C1825E:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::effectScriptStart),x
    sta a:.loword(actors+Actor::effectScriptPtr),x
    sep #$20
    .a8
    lda a:$E110,x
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
    sta z:$02
    lda a:.loword(actors+Actor::animDelay),x
    beq @loc_C18285
    dec a
    sta a:.loword(actors+Actor::animDelay),x
    clc
    rts
@loc_C18285:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::effectScriptPtr),x
    sta z:$00
@nextCommand:
    sep #$20
    .a8
    lda [$00]
    bpl @loc_C18297
    jsr Effect_ExecScriptCommand
    bcs @nextCommand
@loc_C18297:
    sep #$20
    lda a:.loword(actors+Actor::effectState),x
    cmp #EFFECT_ON_TARGET
    bne @frameByte
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xSpeed),x
    sta a:$E11C,x
    lda a:$E036,x
    sta a:$E11E,x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:$E036,x
@frameByte:
    rep #$20
    lda z:$00
    inc a
    inc a
    sta a:.loword(actors+Actor::effectScriptPtr),x
    sep #$20
    .a8
    inc a:$E00C,x
    rep #$20
    .a16
    lda [$00]
    sep #$20
    .a8
    pha
    asl a
    sta a:$E028,x
    pla
    and #$07
    cmp #$04
    bcc @loc_C182D6
    lda #$00
@loc_C182D6:
    sta a:.loword(actors+Actor::animDelay),x
    xba
    cmp #$FF
    beq @endFrame
    rep #$20
    .a16
    and #$00FF
    asl a
    sta a:$E026,x
    sep #$20
    .a8
    stz a:$E025,x
    clc
    rts
@endFrame:
    stz a:$E00C,x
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
    beq @loc_C18313
    stz a:.loword(actors+Actor::animCallActive),x
    rep #$20
    .a16
    lda a:.loword(actors+Actor::animReturnPos),x
    sta z:$00
    sec
    rts
@loc_C18313:
    brl Effect_ExitScriptEnded
@notEnd:
    .a8
    cmp #$B0
    bcs @loc_C18320
    jsl AnimScript_Cmd1Byte
    sec
    rts
@loc_C18320:
    cmp #$F0
    bcs @loc_C1832A
    jsl AnimScript_Cmd2Byte
    sec
    rts
@loc_C1832A:
    cmp #$F8
    bcs @loc_C18334
    jsl AnimScript_Cmd3Byte
    sec
    rts
@loc_C18334:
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
    bne @loc_C1834D
    jsr Spell_UpdateMissiles
    rtl
@loc_C1834D:
    cmp #EFFECT_ON_TARGET
    bne @loc_C18354
    jsr Effect_MoveOnTarget
@loc_C18354:
    rtl
@numberBounce:
    lda a:$E11F,x
    bne @loc_C18376
    lda a:$E11E,x
    clc
    adc a:$E11C,x
    sta a:$E11E,x
    bne Effect_PositionNumberPopup
    asl a:$E11C,x
    lda a:$E11D,x
    lsr a
    sta a:$E11D,x
    cmp #$02
    bcs Effect_PositionNumberPopup
    lda #$FF
@loc_C18376:
    sec
    sbc #$07
    sta a:$E11F,x
    bcc Effect_EndNumberPopup
    bra Effect_CloseNumberDigits

; Lone rtl; nothing branches or jumps here.
sub_C18380:
    rtl

; Moves the number pop-up along an arc: offset = sine (C0:FD22, phase $11E) *
; amplitude $11D, stored in $11A. Reached by jmp from Effect_UpdateMotion (jsl
; frame), so it returns with rtl.
Effect_PositionNumberPopup:
    lda a:$E11E,x
    bpl @loc_C18388
    .a8
    eor #$FF
@loc_C18388:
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
    bcc @loc_C1839F
    lda #$FF
@loc_C1839F:
    sta f:WRMPYA
    lda a:$E11D,x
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
    sta a:$E11A,x
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:$E11A,x
    sta a:$E11A,x
    pla
    sep #$20
    .a8
    lsr a
    sta a:$E0D1,x
    lsr a
    sta a:$E0D9,x
    jsr Effect_LoadNumberColors
    rtl

; Pop-up digit spacing: while A < $38, moves $D0 up and $D8 down toward $D4, then
; reloads the number colours. Returns with rtl (Effect_UpdateMotion frame).
Effect_CloseNumberDigits:
    .a8
    cmp #$38
    bcs @loc_C183F5
    lda a:$E0D0,x
    cmp a:$E0D4,x
    beq @loc_C183EA
    inc a:$E0D0,x
@loc_C183EA:
    lda a:$E0D8,x
    cmp a:$E0D4,x
    beq @loc_C183F5
    dec a:$E0D8,x
@loc_C183F5:
    jsr Effect_LoadNumberColors
    rtl

; Ends the number pop-up: clears $0C, pendingHits, effectState and the piece
; count. Objects in the $5C bit 7 mode get byte $01 = 1; others get $0C = 1,
; their base colour set back and their stream entries cleared. Returns with rtl.
Effect_EndNumberPopup:
    sep #$20
    .a8
    stz a:$E00C,x
    stz a:.loword(actors+Actor::pendingHits),x
    stz a:.loword(actors+Actor::effectState),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    bit z:objectSetupMode
    bpl @loc_C18416
    .i16
    cpx #$0600
    bcc @loc_C18416
    lda #$01
    sta a:$E001,x
    rtl
@loc_C18416:
    lda #$01
    sta a:$E00C,x
    stx z:$14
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
    sta z:$08
    lda z:$1E
    cmp #$0032
    bcs @loc_C18440
    bra @smallDigits
@loc_C18440:
    cmp #$00C8
    bcs @loc_C1844D
    lda z:$08
    clc
    adc #$0280
    sta z:$08
@loc_C1844D:
    lda z:$04
    bmi @loc_C18464
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$08
    sta a:$0000,y
    clc
    adc #$0020
    sta a:$0004,y
@loc_C18464:
    lda z:$02
    bmi @loc_C1847B
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$08
    sta a:$0008,y
    clc
    adc #$0020
    sta a:$000C,y
@loc_C1847B:
    lda z:$00
    bmi @loc_C18492
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$08
    sta a:$0010,y
    clc
    adc #$0020
    sta a:$0014,y
@loc_C18492:
    rts
@smallDigits:
    lda z:$08
    clc
    adc #$0500
    sta z:$08
    lda z:$04
    bmi @loc_C184AA
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$08
    sta a:$0000,y
@loc_C184AA:
    lda z:$02
    bmi @loc_C184B9
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$08
    sta a:$0008,y
@loc_C184B9:
    lda z:$00
    bmi @loc_C184C8
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc z:$08
    sta a:$0010,y
@loc_C184C8:
    rts

; Splits z:$1E into decimal digits with the divider (z:$00 = ones, z:$02 =
; tens, z:$04 = hundreds, $CB00 = blank). Exits through Effect_CenterOneDigit
; or Effect_OffsetThreeDigits for 1 or 2 digit numbers.
Effect_SplitNumberDigits:
    rep #$20
    .a16
    lda #$CB00
    sta z:$02
    sta z:$04
    lda z:$1E
    sta f:WRDIVL
    sep #$20
    .a8
    jsr Math_DivideLoadedBy10
    sta z:$00
    stz z:$01
    lda f:RDDIVL
    beq Effect_CenterOneDigit
    jsr Math_DivideByteBy10
    sta z:$02
    stz z:$03
    lda f:RDDIVL
    beq Effect_OffsetThreeDigits
    sta z:$04
    stz z:$05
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
    lda z:$00
    sta z:$02
    lda #$CB00
    sta z:$00
    rts

; Two digits: offsets them so they stay centred.
Effect_OffsetThreeDigits:
    rep #$20
    .a16
    lda #$FFFC
    sta a:$E118,x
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
    lda a:$E11F,x
    beq @loc_C1857C
    cmp #$E0
    bcs @loc_C18592
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    eor #$07
    cmp #$03
    bcs @loc_C18598
    bcc @loc_C18592
@loc_C1857C:
    lda a:$E11C,x
    cmp #$08
    bne @loc_C18592
    lda a:$E11E,x
    cmp #$80
    bcs @loc_C18596
    cmp #$30
    bcs @loc_C18592
    lda #$00
    bra @loc_C18598
@loc_C18592:
    lda #$01
    bra @loc_C18598
@loc_C18596:
    lda #$02
@loc_C18598:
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
    lda f:data_D1F602,x
    sta a:spritePaletteShadow+2,y
    lda f:data_D1F604,x
    sta a:spritePaletteShadow+4,y
    lda f:data_D1F606,x
    sta a:spritePaletteShadow+6,y
    lda f:data_D1F608,x
    sta a:spritePaletteShadow+8,y
    plx
    sep #$20
    .a8
    rts

; Loads actor z:$14's effectColorSet. Jumps to Actor_LoadColorSet.
Actor_LoadEffectColorSet:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx z:$14
    lda a:.loword(actors+Actor::effectColorSet),x
    jmp Actor_LoadColorSet

; Far: loads actor z:$14's baseColorSet. Entered with jsl.
Actor_LoadBaseColorSetFar:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx z:$14
    lda a:.loword(actors+Actor::baseColorSet),x
    jsr Actor_LoadColorSet
    rtl

; Loads the digit tiles for a number pop-up into effectTileBuffer.
Effect_LoadDigitTiles:
    rep #$30
    .a16
    .i16
    stx z:$14
    lda #$0032
    sta z:$08
    lda #$0800
    sta z:$00
    ldy #$F100
    lda #$00D1
    jsl Gfx_ExpandTilesForActor
    rts

; Loads the caster's spell-effect tiles (spellId and $111). Jumps on to the
; common tiles.
Spell_LoadCasterTiles:
    rep #$30
    .a16
    .i16
    stx z:$14
    lda #$0040
    sta z:$08
    lda z:$01
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:$00
    asl a
    adc z:$00
    adc #$DF00
    tay
    lda #$0000
    sta z:$00
    lda #$00D0
    jsl Gfx_ExpandTilesForActor
    jmp Actor_LoadEffectColorSet

; Loads the effect tiles shared by all effects into the actor's tile block.
Effect_LoadCommonTiles:
    rep #$30
    .a16
    .i16
    ldx z:$14
    lda #$0040
    sta z:$08
    lda #$0800
    sta z:$00
    ldy #$BA00
    lda #$00D4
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
    stx z:$14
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
    sta z:$08
    pla
    sep #$20
    .a8
    .i16
    ldy #$0002
    xba
    sta z:$0A
    and #$0F
    cmp #$08
    bcc @loc_C1867B
    iny
    iny
    bit z:$0A
    bpl @loc_C1867B
    iny
    iny
@loc_C1867B:
    rep #$20
    .a16
    tya
    clc
    adc z:$08
    tax
    lda f:Stats_Spells,x

; Second entry: loads tiles from a 16-bit word in A (C1:86C6).
Gfx_LoadEffectTilesByWord:
    ldx z:$14
    pha
    .a16
    and #$07FF
    asl a
    asl a
    asl a
    sta z:$00
    asl a
    adc z:$00
    tay
    pla
    bit #$0800
    bne @withCommonTiles
    lda #$007F
    sta z:$08
    lda #$0000
    sta z:$00
    lda #$00D4
    jsl Gfx_ExpandTilesForActor
    ldx z:$14
    rts
@withCommonTiles:
    lda #$0040
    sta z:$08
    lda #$0000
    sta z:$00
    lda #$00D4
    jsl Gfx_ExpandTilesForActor
    jsr Effect_LoadCommonTiles
    ldx z:$14
    rts

; Loads an item's effect tiles: word from D0:4158 + X. In: Y = actor.
Item_LoadEffectTiles:
    rep #$20
    .a16
    sty z:$14
    lda f:data_D04158,x
    jmp Gfx_LoadEffectTilesByWord

; Builds A = $111 (high) / spellId (low) for actor X. Falls into
; Spell_GetEffectBlockOffset.
Spell_GetCasterEffectBlock:
    sep #$20
    .a8
    lda a:$E111,x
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
    sta z:$18
    pla
    sep #$20
    .a8
    xba
    cmp #$88
    bne @loc_C186F4
    lda #$30
    bra @loc_C186FF
@loc_C186F4:
    rep #$20
    .a16
    and #$000E
    asl a
    asl a
    clc
    adc #$0008
@loc_C186FF:
    rep #$20
    and #$003F
    ora z:$18
    rts

; Starts a spell's effect on the caster (EFFECT_CAST_ANIM) or straight on its
; target(s): reads the spell record (Stats_Spells), loads effect tiles and
; script. In: X = caster. Entered with jsl.
Spell_StartEffect:
    sep #$20
    .a8
    stz a:.loword(actors+Actor::animDelay),x
    stz a:$E025,x
    stz a:.loword(actors+Actor::effectPieceCount),x
    bit z:partyScriptControl
    bpl @loc_C1871A
    stz a:.loword(actors+Actor::effectState),x
    rtl
@loc_C1871A:
    .i16
    cpx #$0600
    bcc @character
    jsr Spell_LaunchMissiles
    rtl
@character:
    stx z:$14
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
    lda f:data_D02A82,x
    sta a:$E06A,y
    lda f:data_D02A80,x
    sta z:$00
    sep #$20
    .a8
    cpy #$0400
    bcc @loc_C18769
    lsr a
    lsr a
    lsr a
    lsr a
@loc_C18769:
    ora #$F0
    sta a:.loword(actors+Actor::effectColorSet),y
    tyx
    rep #$20
    .a16
    jsr Spell_LoadCasterTiles
    rtl

; Launches the missiles of a spell (EFFECT_MISSILES on the missile actor).
Spell_LaunchMissiles:
    stx z:$14
    sep #$20
    .a8
    stz a:.loword(actors+Actor::animDelay),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    jsr Spell_SetupMissiles
    bcs @loc_C18787
    jmp Spell_HitAllTargets
@loc_C18787:
    sep #$20
    lda a:$E111,x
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
    lda f:data_D02AA2,x
    sta a:$E06A,y
    lda f:data_D02AA4,x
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
    sta a:$E121,y
    sta a:.loword(actors+Actor::pendingSpellHit),y
    lda z:partyScriptControl
    bmi @loc_C187E3
    lda z:eventState
    beq @start
    .i16
    cpy #$0600
    bcc @loc_C187DF
    cpy z:eventOtherActor
    bne @start
    beq @loc_C187E3
@loc_C187DF:
    cpy z:eventTriggerActor
    bne @start
@loc_C187E3:
    rts
@start:
    lda a:.loword(actors+Actor::pendingSpellKind),y
    sta a:$E110,y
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
    lda a:$E01C,y
    sta a:$E128,y
    lda a:.loword(actors+Actor::animCallActive),y
    sta a:$E129,y
    lda #$40
    sta a:$E01C,y
    lda #$00
    sta a:$E114,y
    sta a:.loword(actors+Actor::animCallActive),y
    sta a:.loword(actors+Actor::animDelay),y
    sta a:$E00C,y
    sta a:$E025,y
    sta a:.loword(actors+Actor::effectPieceCount),y
    rep #$20
    .a16
    lda a:$E104,y
    sta a:$E12E,y
    lda a:$E106,y
    sta a:$E124,y
    lda a:.loword(actors+Actor::animReturnPos),y
    sta a:$E12A,y
    lda a:.loword(actors+Actor::xSpeed),y
    sta a:$E134,y
    lda a:.loword(actors+Actor::zSpeed),y
    sta a:$E122,y
    lda f:data_D02AA6,x
    sta a:.loword(actors+Actor::effectScriptPtr),y
    lda f:data_D02AA2,x
    sta a:$E06A,y
    lda #$0000
    sta a:$E104,y
    sta a:.loword(actors+Actor::xSpeed),y
    sta a:.loword(actors+Actor::zSpeed),y
    sta a:$E118,y
    sta a:$E11A,y
    sta a:$E11C,y
    sta a:$E11E,y
    sep #$20
    .a8
    lda a:$E110,y
    cmp #$07
    bne @loc_C18891
    lda #$00
    sta a:$E110,y
    lda #$C0
    sta a:$E11A,y
    lda #$FF
    sta a:$E11B,y
@loc_C18891:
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
    beq @loc_C188BD
    bmi @loc_C188AE
    dec a
    beq @loc_C188B8
    lda #$0018
    bra @loc_C188B1
@loc_C188AE:
    lda #$FFE8
@loc_C188B1:
    sta a:$E118,x
    stz a:$E11A,x
    rts
@loc_C188B8:
    lda #$0018
    bra @loc_C188C0
@loc_C188BD:
    lda #$FFE8
@loc_C188C0:
    sta a:$E11A,x
    stz a:$E118,x
    rts

; Starts casting (EFFECT_CASTING) for actor X: the AI_ACTION_CAST path
; (Ai_RunAndApplyAction) and the menu path both arrive here.
Spell_StartCasting:
    sep #$20
    .a8
    stx z:$14
    bit z:partyScriptControl
    bmi @loc_C188E3
    lda z:eventState
    beq @loc_C188D7
    cpx z:eventTriggerActor
    beq @loc_C188E3
@loc_C188D7:
    lda a:$E000,x
    beq @loc_C188E3
    bmi @loc_C188E3
    lda a:.loword(actors+Actor::effectState),x
    beq @loc_C188E4
@loc_C188E3:
    rts
@loc_C188E4:
    stz a:$E111,x
    lda a:.loword(actors+Actor::spellTargets+1),x
    ora a:.loword(actors+Actor::spellTargets+2),x
    and #$07
    beq @loc_C188F6
    lda #$80
    sta a:$E111,x
@loc_C188F6:
    lda a:.loword(actors+Actor::spellLevel),x
    and #$0F
    ora a:$E111,x
    sta a:$E111,x
    stz a:.loword(actors+Actor::pendingSpellHit),x
    .i16
    cpx #$0600
    bcc @character
    jsr Spell_SetMissileStartOffset
    sep #$20
    lda #EFFECT_CASTING
    sta a:.loword(actors+Actor::effectState),x
    rep #$10
    ldx z:$14
    rts
@character:
    sep #$20
    lda #$CE
    cpx #$0400
    bcc @loc_C18922
    inc a
@loc_C18922:
    sta a:.loword(actors+Actor::effectColorSet),x
    lda #$40
    sta a:$E01C,x
    lda #$FF
    sta a:$E030,x
    lda #$94
    sta a:$E011,x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    stz a:.loword(actors+Actor::zSpeed),x
    lda #EFFECT_CASTING
    sta a:.loword(actors+Actor::effectState),x
    jsr Effect_LoadCommonTiles
    jsr Actor_LoadEffectColorSet
    rep #$10
    ldx z:$14
    rts

; Steers each missile toward its target for one frame.
Spell_SteerMissiles:
    .a8
    lda #$05
    sta a:$E124,x

; Second entry: steers one missile (Y = missile record).
Spell_SteerMissilesStep:
    lda a:$E11E,x
    sta z:$0E
    sec
    .a8
    sbc #$10
    bpl @loc_C1895E
    lda #$20
@loc_C1895E:
    sta z:$0C
    stz z:$0D
    stz z:$0F
    rep #$20
    .a16
    txa
    ora z:$0C
    tay
    lda a:$E118,y
    clc
    adc a:.loword(actors+Actor::screenX),x
    sta z:$04
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::screenY),x
    adc a:$E11A,y
    sta z:$06
    phy
    ldy a:$E116,x
    lda a:.loword(actors+Actor::typeRecord+4),y
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),y
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::screenY),y
    sec
    sbc z:$06
    sta z:$06
    lda a:.loword(actors+Actor::screenX),y
    sec
    sbc z:$04
    sta z:$04
    ply
    phx
    txa
    ora z:$0E
    tax
    lda z:$04
    bpl @loc_C189BF
    cmp #$FFE2
    bcs @loc_C189C7
    lda #$FFE2
    bra @loc_C189C7
@loc_C189BF:
    cmp #$001E
    bcc @loc_C189C7
    lda #$001E
@loc_C189C7:
    clc
    adc a:$E118,y
    sta a:$E118,x
    lda z:$06
    bpl @loc_C189DC
    cmp #$FFE2
    bcs @loc_C189E4
    lda #$FFE2
    bra @loc_C189E4
@loc_C189DC:
    cmp #$001E
    bcc @loc_C189E4
    lda #$001E
@loc_C189E4:
    clc
    adc a:$E11A,y
    sta a:$E11A,x
    plx
    sep #$20
    .a8
    lda a:$E11E,x
    clc
    adc #$10
    cmp #$30
    bcc @loc_C189FA
    lda #$00
@loc_C189FA:
    sta a:$E11E,x
    rep #$20
    .a16
    lda z:$04
    bpl @loc_C18A06
    eor #$FFFF
@loc_C18A06:
    cmp #$0008
    bcs @loc_C18A17
    lda z:$06
    bpl @loc_C18A12
    eor #$FFFF
@loc_C18A12:
    cmp #$0008
    bcc @loc_C18A24
@loc_C18A17:
    sep #$20
    .a8
    ldy a:$E116,x
    lda a:$E000,y
    beq @loc_C18A24
    bmi @loc_C18A24
    rts
@loc_C18A24:
    ldy a:$E116,x
    phx
    jsr Spell_RecordPendingHit
    plx
    stx z:$14
    bcs @loc_C18A51
    rep #$20
    .a16
    lda a:$E126,x
    bpl @loc_C18A41
    stz a:$E110,x
    stz a:$E120,x
    stz a:$E130,x
    rts
@loc_C18A41:
    sta a:$E116,x
    lda a:$E136,x
    sta a:$E126,x
    lda #$8000
    sta a:$E136,x
    rts
@loc_C18A51:
    rep #$20
    sta a:$E116,x
    sep #$20
    .a8
    lda #$80
    sta a:$E127,x
    sta a:$E137,x
    rts

; Sets up missiles that spread out from the caster.
Spell_SetupSpreadMissiles:
    lda a:$E137,x
    cmp a:$E117,x
    bne @loc_C18A6C
    stz a:$E130,x
@loc_C18A6C:
    lda a:$E127,x
    cmp a:$E117,x
    bne @loc_C18A77
    stz a:$E120,x
@loc_C18A77:
    rep #$20
    .a16
    lda a:$E110,x
    sta a:$E120,x
    sta a:$E130,x
    stz a:$E12E,x
    stz a:$E11E,x
    stz a:$E13C,x
    lda #$0008
    sta a:$E12C,x
    lda #$0010
    sta a:$E11C,x
    stz a:$E112,x
    lda #$0404
    sta a:$E122,x
    sta a:$E132,x
    stz a:$E124,x
    lda a:$E118,x
    sta a:$E128,x
    sta a:$E138,x
    lda a:$E12A,x
    sta a:$E11A,x
    txa
    lsr a
    tay
    lda #$0010
    sta z:$00
    lda #$CB00
@loc_C18AC0:
    sta a:$C060,y
    iny
    iny
    dec z:$00
    bne @loc_C18AC0
    sep #$20
    .a8
    lda #$00
    xba
    lda a:.loword(actors+Actor::facing),x
    rep #$20
    .a16
    beq @loc_C18B00
    bmi @loc_C18AED
    dec a
    beq @loc_C18B13
    lda a:$E118,x
    clc
    adc #$000C
    sta a:$E128,x
    clc
    adc #$0012
    sta a:$E138,x
    bra @loc_C18B24
@loc_C18AED:
    lda a:$E118,x
    sec
    sbc #$000C
    sta a:$E128,x
    sec
    sbc #$0012
    sta a:$E138,x
    bra @loc_C18B24
@loc_C18B00:
    lda a:$E11A,x
    sec
    sbc #$000C
    sta a:$E12A,x
    sec
    sbc #$0012
    sta a:$E13A,x
    bra @loc_C18B24
@loc_C18B13:
    lda a:$E11A,x
    clc
    adc #$000C
    sta a:$E12A,x
    clc
    adc #$0012
    sta a:$E13A,x
@loc_C18B24:
    sec
    rts

; Rotates the missiles around the caster.
Spell_RotateMissiles:
    rep #$20
    .a16
    lda a:$E113,x
    and #$007F
    bne @loc_C18B31
    rts
@loc_C18B31:
    clc
    adc a:$E11C,x
    and #$003F
    sta a:$E11C,x
    lda a:$E12C,x
    clc
    adc a:$E123,x
    and #$003F
    sta a:$E12C,x
    lda a:$E13C,x
    clc
    adc a:$E133,x
    and #$003F
    sta a:$E13C,x
    sep #$20
    .a8
    lda a:$E132,x
    sta a:$E133,x
    lda a:$E123,x
    sta a:$E132,x
    lda a:$E122,x
    sta a:$E123,x
    lda a:$E113,x
    sta a:$E122,x
    lda a:$E124,x
    beq @loc_C18B7E
    dec a
    sta a:$E124,x
    beq @loc_C18B7F
    cmp #$02
    beq @loc_C18B7F
@loc_C18B7E:
    rts
@loc_C18B7F:
    brl Spell_SteerMissilesStep

; Sets up the three missile records at actor $110/$120/$130.
Spell_SetupMissiles:
    rep #$20
    .a16
    lda a:$E118,x
    clc
    adc #$0008
    sta a:$E128,x
    sec
    sbc #$0010
    sta a:$E138,x
    lda a:$E11A,x
    clc
    adc #$0005
    sta a:$E12A,x
    adc #$0003
    sta a:$E13A,x
    sec
    sbc #$0010
    sta a:$E11A,x
    stz a:$E11C,x
    txy
    jsr Spell_GetCasterEffectBlock
    tax
    sep #$20
    .a8
    lda f:data_D02AA1,x
    tyx
    pha
    sta a:$E110,x
    sta a:$E120,x
    sta a:$E130,x
    lda a:$E111,x
    and #$0F
    cmp #$08
    bne @loc_C18BD2
    lda #$40
    tsb z:partyScriptControl
@loc_C18BD2:
    lda a:.loword(actors+Actor::spellTargets+1),x
    bne @loc_C18BDD
    lda a:.loword(actors+Actor::spellTargets),x
    sta a:.loword(actors+Actor::spellTargets+1),x
@loc_C18BDD:
    lda a:.loword(actors+Actor::spellTargets+2),x
    bne @loc_C18BE8
    lda a:.loword(actors+Actor::spellTargets),x
    sta a:.loword(actors+Actor::spellTargets+2),x
@loc_C18BE8:
    lda a:.loword(actors+Actor::spellTargets),x
    and #$07
    dec a
    asl a
    sta a:$E117,x
    stz a:$E116,x
    lda a:.loword(actors+Actor::spellTargets+1),x
    and #$07
    dec a
    asl a
    sta a:$E127,x
    stz a:$E126,x
    lda a:.loword(actors+Actor::spellTargets+2),x
    and #$07
    dec a
    asl a
    sta a:$E137,x
    stz a:$E136,x
    pla
    bne @loc_C18C2E
@loc_C18C12:
    lda a:.loword(actors+Actor::spellTargets),x
    cmp a:.loword(actors+Actor::spellTargets+2),x
    bne @loc_C18C1F
    lda #$80
    sta a:$E137,x
@loc_C18C1F:
    lda a:.loword(actors+Actor::spellTargets),x
    cmp a:.loword(actors+Actor::spellTargets+1),x
    bne @loc_C18C2C
    lda #$80
    sta a:$E127,x
@loc_C18C2C:
    clc
    rts
@loc_C18C2E:
    cmp #$04
    bne @loc_C18C35
    brl Spell_SetupSpreadMissiles
@loc_C18C35:
    bcs @loc_C18C12
    lda #$05
    sta a:$E114,x
    lda #$0F
    sta a:$E124,x
    lda #$19
    sta a:$E134,x
    lda #$70
    sta a:$E115,x
    sta a:$E125,x
    sta a:$E135,x
    stz a:$E113,x
    stz a:$E123,x
    stz a:$E133,x
    lda a:.loword(actors+Actor::facing),x
    bmi @loc_C18C73
    beq @loc_C18C81
    cmp #$01
    beq @loc_C18C85
    lda #$C0
    sta a:$E112,x
    lda #$00
    sta a:$E122,x
    lda #$40
    bra @loc_C18C91
@loc_C18C73:
    lda #$C0
    sta a:$E112,x
    lda #$40
    sta a:$E122,x
    lda #$80
    bra @loc_C18C91
@loc_C18C81:
    lda #$C0
    bra @loc_C18C87
@loc_C18C85:
    lda #$40
@loc_C18C87:
    sta a:$E112,x
    lda #$00
    sta a:$E122,x
    lda #$80
@loc_C18C91:
    sta a:$E132,x
    sec
    rts

; Applies a spell to the targets in $116/$126/$136 (Y < 0 = none) once the
; missiles have arrived; kinds $110 >= 8 first run Fx_RunSpellEffectFar.
; In: z:$14 = caster.
Spell_HitAllTargets:
    ldx z:$14
    sep #$20
    .a8
    lda a:$E110,x
    cmp #$08
    bcc @loc_C18CB9
    pha
    phx
    jsl Oam_RedrawObjectsForMenuFar
    sep #$20
    plx
    pla
    stx z:$14
    jsl Fx_RunSpellEffectFar
    jsl Oam_ClearFar
    sep #$20
    ldx z:$14
@loc_C18CB9:
    stz a:.loword(actors+Actor::effectState),x
    ldy a:$E116,x
    phx
    jsr Spell_RecordPendingHit
    rep #$10
    .i16
    plx
    bcc @loc_C18CCB
    jsr Spell_HitTargetInA
@loc_C18CCB:
    ldy a:$E126,x
    bmi @loc_C18CED
    phx
    jsr Spell_RecordPendingHit
    rep #$10
    plx
    bcc @loc_C18CDC
    jsr Spell_HitTargetInA
@loc_C18CDC:
    ldy a:$E136,x
    bmi @loc_C18CED
    phx
    jsr Spell_RecordPendingHit
    rep #$10
    plx
    bcc @loc_C18CED
    jsr Spell_HitTargetInA
@loc_C18CED:
    sep #$20
    lda a:.loword(actors+Actor::pendingSpellHit),x
    bpl @loc_C18CF8
    txy
    jmp Effect_StartOnTarget
@loc_C18CF8:
    cpx #$0600
    bcs @loc_C18D08
    lda a:.loword(actors+Actor::effectState),x
    bne @loc_C18D08
    stz a:$E104,x
    jmp Effect_RestoreActorGraphics
@loc_C18D08:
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
    bmi @loc_C18D1F
    .i16
    cpy #$0600
    bcc @loc_C18D1F
@notHit:
    clc
    rts
@loc_C18D1F:
    lda a:$E000,y
    beq @notHit
    bmi @notHit
    rep #$20
    .a16
    lda a:$E116,x
    phx
    phy
    jsl sub_C00054
    rep #$20
    and #$00FF
    beq @loc_C18D3F
    cmp #$0080
    txa
    ply
    plx
    rts
@loc_C18D3F:
    ply
    plx
    sep #$20
    .a8
    lda #$80
    sta a:.loword(actors+Actor::pendingSpellHit),y
    lda a:.loword(actors+Actor::spellId),x
    sta a:.loword(actors+Actor::pendingSpellId),y
    lda a:$E110,x
    sta a:.loword(actors+Actor::pendingSpellKind),y
    lda a:$E111,x
    sta a:.loword(actors+Actor::pendingSpellFlags),y
    phx
    lda a:.loword(actors+Actor::effectState),y
    beq @loc_C18D75
    cmp #EFFECT_NUMBER
    beq @loc_C18D75
    cmp #EFFECT_ON_TARGET
    bne @loc_C18D6D
    jsr Effect_RestoreTargetState
    bra @loc_C18D75
@loc_C18D6D:
    rep #$20
    .a16
    pla
    sta a:.loword(actors+Actor::pendingSpellCaster),y
    clc
    rts
@loc_C18D75:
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
    lda a:$E110,x
    ora a:$E120,x
    ora a:$E130,x
    beq @loc_C18D8D
    bra Spell_UpdateMissileSlots
@loc_C18D8D:
    rep #$20
    .a16
    sep #$20
    .a8
    stz a:$E104,x
    lda a:.loword(actors+Actor::pendingSpellHit),x
    bpl @loc_C18D9D
    txy
    jmp Effect_StartOnTarget
@loc_C18D9D:
    sep #$20
    stz a:.loword(actors+Actor::effectState),x
    .i16
    cpx #$0600
    bcc Effect_RestoreActorGraphics
    bit z:mapEntityMode
    bpl loc_C18DBE

; Reloads the actor's normal graphics and colour set after an effect.
Effect_RestoreActorGraphics:
    sep #$20
    .a8
    .i16
    cpx #$0600
    bcc @loc_C18DB6
    bit z:objectSetupMode
    bmi loc_C18DBF
@loc_C18DB6:
    jsl Actor_LoadWeaponGraphicsFar
    rep #$10
    ldx z:$14

loc_C18DBE:
    rts

loc_C18DBF:
    .a8
    lda #$02
    sta a:$E001,x
    rts

; Runs Spell_UpdateMissile for missile records Y = 0, $10, $20 (none when $110
; = 4); the last call is a fallthrough into Spell_UpdateMissile.
Spell_UpdateMissileSlots:
    sep #$20
    .a8
    lda a:$E110,x
    cmp #$04
    bne @loc_C18DCF
    rts
@loc_C18DCF:
    .i16
    ldy #$0000
    jsr Spell_UpdateMissile
    ldy #$0010
    jsr Spell_UpdateMissile
    ldy #$0020

; Moves one missile, tests arrival at its target.
Spell_UpdateMissile:
    sty z:$00
    rep #$20
    .a16
    txa
    ora z:$00
    tay
    sep #$20
    .a8
    lda a:$E110,y
    beq @loc_C18DF6
    lda a:$E114,y
    beq @loc_C18DF7
    dec a
    sta a:$E114,y
@loc_C18DF6:
    rts
@loc_C18DF7:
    lda a:$E113,y
    cmp a:$E115,y
    bcs @loc_C18E04
    inc a
    inc a
    sta a:$E113,y
@loc_C18E04:
    phy
    lda a:$E117,y
    xba
    lda #$00
    tay
    lda a:$E000,y
    beq @loc_C18E13
    bpl @loc_C18E1A
@loc_C18E13:
    lda #$00
    ply
    sta a:$E110,y
    rts
@loc_C18E1A:
    ply
    rep #$20
    .a16
    lda a:$E112,y
    sta z:$02
    lda a:$E11C,y
    and #$0F0F
    sta z:$0C
    lda a:$E118,y
    clc
    adc a:.loword(actors+Actor::screenX),x
    sta z:$04
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::screenY),x
    clc
    adc a:$E11A,y
    sta z:$06
    lda a:$E116,y
    phy
    tay
    jsr Spell_SteerTowardTarget
    ply
    bcc @loc_C18E74
    rep #$20
    lda z:$02
    sta a:$E112,y
    lda z:$0C
    sta a:$E11C,y
    lda z:$04
    clc
    adc a:$E118,y
    sta a:$E118,y
    lda z:$06
    clc
    adc a:$E11A,y
    sta a:$E11A,y
    rts
@loc_C18E74:
    rep #$20
    lda a:$E116,y
    phy
    phx
    tay
    jsr Spell_RecordPendingHit
    bcs @loc_C18E8B
    plx
    ply
    sep #$20
    .a8
    lda #$00
    sta a:$E110,y
    rts
@loc_C18E8B:
    plx
    ply
    rep #$20
    .a16
    sta a:$E116,y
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
    sbc z:$06
    sta z:$08
    lda a:.loword(actors+Actor::screenX),y
    sec
    sbc z:$04
    sta z:$0A
    bpl @loc_C18ED1
    eor #$FFFF
    inc a
    sta z:$0A
    lda z:$08
    bmi @loc_C18EC6
    lda #$0040
    bra @loc_C18EDE
@loc_C18EC6:
    eor #$FFFF
    inc a
    sta z:$08
    lda #$0080
    bra @loc_C18EEF
@loc_C18ED1:
    lda z:$08
    bpl @loc_C18EEC
    eor #$FFFF
    inc a
    sta z:$08
    lda #$00C0
@loc_C18EDE:
    pha
    lda z:$0A
    pha
    lda z:$08
    sta z:$0A
    pla
    sta z:$08
    pla
    bra @loc_C18EEF
@loc_C18EEC:
    lda #$0000
@loc_C18EEF:
    sta z:$00
    lda z:$08
    cmp z:$0A
    bcc @loc_C18F06
    pha
    lda z:$0A
    sta z:$08
    pla
    sta z:$0A
    lda #$8000
    tsb z:$00
    lda z:$08
@loc_C18F06:
    asl a
    asl a
    asl a
    asl a
    sta f:WRDIVL
    sep #$20
    .a8
    lda z:$0A
    cmp #$18
    bcs @loc_C18F18
    clc
    rts
@loc_C18F18:
    sta f:WRDIVB
    eor #$FF
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    cmp #$03
    bcs @loc_C18F29
    lda #$03
@loc_C18F29:
    sta z:$0A
    lda #$00
    xba
    lda f:RDDIVL
    cmp #$11
    bcc @loc_C18F38
    lda #$10
@loc_C18F38:
    phx
    tax
    lda z:$03
    cmp #$20
    bcc @loc_C18F6B
    lda f:Math_AtanTable,x
    bit z:$01
    bpl @loc_C18F4A
    eor #$3F
@loc_C18F4A:
    ora z:$00
    sec
    sbc z:$02
    beq @loc_C18F6B
    bpl @loc_C18F60
    cmp #$FB
    bcs @loc_C18F66
    lda z:$02
    sec
    sbc z:$0A
    sta z:$02
    bra @loc_C18F6B
@loc_C18F60:
    cmp #$05
    bcc @loc_C18F67
    lda z:$0A
@loc_C18F66:
    clc
@loc_C18F67:
    adc z:$02
    sta z:$02
@loc_C18F6B:
    lda z:$03
    sta f:WRMPYA
    rep #$20
    .a16
    lda z:$02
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
    bit z:$01
    bvc @loc_C18F8B
    phy
    phx
    ply
    plx
@loc_C18F8B:
    lda f:SineQuarterTable,x
    lsr a
    sta z:$0A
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
    bit z:$02
    bpl @loc_C18FAB
    bvs @loc_C18FC1
    bvc @loc_C18FAD
@loc_C18FAB:
    bvc @loc_C18FC1
@loc_C18FAD:
    lda f:RDMPYH
    clc
    adc z:$0C
    sta z:$0C
    lsr a
    lsr a
    lsr a
    rep #$20
    .a16
    eor #$FFFF
    inc a
    bra @loc_C18FCF
@loc_C18FC1:
    lda f:RDMPYH
    clc
    adc z:$0C
    sta z:$0C
    lsr a
    lsr a
    lsr a
    rep #$20
@loc_C18FCF:
    sta z:$04
    sep #$20
    .a8
    lda z:$0A
    sta f:WRMPYB
    lda #$00
    xba
    bit z:$02
    bpl @loc_C18FF4
    lda f:RDMPYH
    clc
    adc z:$0D
    sta z:$0D
    lsr a
    lsr a
    lsr a
    rep #$20
    .a16
    eor #$FFFF
    inc a
    bra @loc_C19002
@loc_C18FF4:
    lda f:RDMPYH
    clc
    adc z:$0D
    sta z:$0D
    lsr a
    lsr a
    lsr a
    rep #$20
@loc_C19002:
    sta z:$06
    sec
    rts

; Arctangent table: atan(i / 16) for i = 0..16 in 1/256 turns ($20 = 45 degrees);
; used by Spell_SteerTowardTarget.
Math_AtanTable:
    .byte $00, $02, $05, $07, $0A, $0C, $0E, $10, $13, $15, $16, $18, $1A, $1B, $1D, $1E
    .byte $20
