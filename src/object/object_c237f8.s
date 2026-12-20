; object/object_c237f8.s
; C2:37F8-C2:4FEB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export ActionOp_SetAnimation, ActionOp_SetSpeeds, ActionOp_SetMoveRoutine, ActionOp_SetStepRoutine
.export ActionOp_SetEndTest, ActionOp_SetDuration, ActionOp_SetHFlip, ActionOp_SetVFlip
.export ActionOp_ToggleHFlip, ActionOp_ToggleVFlip, ActionOp_ClearHFlip, ActionOp_ClearVFlip
.export ActionOp_SetAttackRecord, ActionOp_SetShadow, ActionOp_CastSpell, ActionOp_SpawnProjectile
.export ActionOp_Call, ActionOp_PokeField, ActionOp_AnimCommand, ActionOp_LoadAttack
.export ActionOp_PlaySfx, ActionOp_Goto, Setup_RunAnimCommand, SetupObj_SetSpellTargets
.export SetupObj_TargetNearestDir8, SetupObj_TargetNearestDir4, SetupObj_TestAlignedWith
.export SetupObj_StartDeathEffects, SetupObj_MarkHitOnTarget, SetupObj_RegisterHitForParent
.export DialogueAnchor_Update, Mantis_Init, Mantis_ChooseIdleList, Mantis_ChooseAttack
.export Mantis_SpawnHomingShot, SetupObj_MoveAndTestMap, SetupObj_TestShotDone, Kilroy_Init
.export Kilroy_ChooseIdleList, Kilroy_ChooseAttack, Kilroy_ChooseHitList, Kilroy_OnDeath
.export ColorRotateTask_Update, BlinkTask_Update, KettleKin_Init, KettleKin_ChooseIdleList
.export KettleKin_ChooseAttack, KettleKin_ChooseHitList, KettleKin_OnDeath, Minotaur_Init
.export Minotaur_ChooseIdleList, Minotaur_ChooseAttack, Minotaur_OnDeath
.export SetupObj_EndWhenNearOrTimeout, SetupObj_FadeToGlowPalettes, SetupObj_EndAfterGlow
.export SetupObj_FadeToNormalPalettes, SetupObj_StepWithSlideZero, Tropicallo_Update

; Op $00 w: start sprite script w (SetupObj_SetAnimation).
ActionOp_SetAnimation:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    iny
    iny
    jsr SetupObj_SetAnimation
    rts

; Op $01 w1..w6: xSpeedSub, xSpeed, ySpeedSub, ySpeed, zSpeedSub, zSpeed = w1..w6.
ActionOp_SetSpeeds:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    sta a:SetupObject::xSpeedSub,x
    iny
    iny
    lda [<setupScriptPtr],y
    sta a:SetupObject::xSpeed,x
    iny
    iny
    lda [<setupScriptPtr],y
    sta a:SetupObject::ySpeedSub,x
    iny
    iny
    lda [<setupScriptPtr],y
    sta a:SetupObject::ySpeed,x
    iny
    iny
    lda [<setupScriptPtr],y
    sta a:SetupObject::zSpeedSub,x
    iny
    iny
    lda [<setupScriptPtr],y
    sta a:SetupObject::zSpeed,x
    iny
    iny
    rts

; Op $02 w: actionHandler = w (movement routine run by SetupObj_RunActionHandler each frame).
ActionOp_SetMoveRoutine:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    sta a:SetupObject::actionHandler,x
    iny
    iny
    rts

; Op $03 w: actionStepRoutine = w (called each update frame while the action runs).
ActionOp_SetStepRoutine:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    sta a:BossObject::actionStepRoutine,x
    iny
    iny
    rts

; Op $04 w: actionEndTest = w (carry set from it ends the action).
ActionOp_SetEndTest:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    sta a:BossObject::actionEndTest,x
    iny
    iny
    rts

; Op $05 w: actionDuration = w frames.
ActionOp_SetDuration:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    sta a:BossObject::actionDuration,x
    iny
    iny
    rts

; Op $06: sets SETUPOBJ_HFLIP.
ActionOp_SetHFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    and #$FFBF
    ora #$0040
    sta a:SetupObject::flags,x
    rts

; Op $07: sets SETUPOBJ_VFLIP.
ActionOp_SetVFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    and #$FF7F
    ora #$0080
    sta a:SetupObject::flags,x
    rts

; Op $08: toggles SETUPOBJ_HFLIP.
ActionOp_ToggleHFlip:
    ldx z:<setupCurObject
    .a16
    lda #$0040
    eor a:SetupObject::flags,x
    sta a:SetupObject::flags,x
    rts

; Op $09: toggles SETUPOBJ_VFLIP.
ActionOp_ToggleVFlip:
    ldx z:<setupCurObject
    .a16
    lda #$0080
    eor a:SetupObject::flags,x
    sta a:SetupObject::flags,x
    rts

; Op $0A: clears SETUPOBJ_HFLIP.
ActionOp_ClearHFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    and #$FFBF
    sta a:SetupObject::flags,x
    rts

; Op $0B: clears SETUPOBJ_VFLIP.
ActionOp_ClearVFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    and #$FF7F
    sta a:SetupObject::flags,x
    rts

; Op $0C w: word at Actor::attackRecord = w (attackRecord and weaponType).
ActionOp_SetAttackRecord:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    sta a:Actor::attackRecord,x
    iny
    iny
    rts

; Op $0D w: shadowSize = w (0 removes the shadow).
ActionOp_SetShadow:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    sta a:SetupObject::shadowSize,x
    iny
    iny
    rts

; Op $0E w: prepares spell w (SetupObj_SetSpellTargets: low byte spell, high byte target bits);
; castPending = 1, so the spell is cast when the action ends.
ActionOp_CastSpell:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    iny
    iny
    phy
    jsr SetupObj_SetSpellTargets
    .a16
    lda #$0001
    sta a:BossObject::castPending,x
    ply
    rts

; Op $0F k, dx, dy (three bytes): spawns projectile kind k at self + (dx, dy) toward targetSlot
; (SetupObj_SpawnProjectile); dx is negated when SETUPOBJ_HFLIP is set.
ActionOp_SpawnProjectile:
    ldx z:<setupCurObject
    sep #$20
    .a8
    stz z:<(setupScratch+1)
    stz z:<(setupScratch+3)
    stz z:<(setupScratch+5)
    lda [<setupScriptPtr],y
    sta z:<(setupScratch+4)
    iny
    lda [<setupScriptPtr],y
    sta z:<setupScratch
    bpl @loc_C238E4
    lda #$FF
    sta z:<(setupScratch+1)
@loc_C238E4:
    iny
    lda [<setupScriptPtr],y
    sta z:<(setupScratch+2)
    bpl @loc_C238EF
    lda #$FF
    sta z:<(setupScratch+3)
@loc_C238EF:
    iny
    rep #$20
    .a16
    phy
    ldy a:BossObject::targetSlot,x
    lda a:SetupObject::flags,x
    bit #$0040
    beq @loc_C23906
    lda z:<setupScratch
    eor #$FFFF
    inc a
    sta z:<setupScratch
@loc_C23906:
    lda z:<(setupScratch+4)
    jsr SetupObj_SpawnProjectile
    ply
    ldx z:<setupCurObject
    rts

; Op $10 w: calls routine w (ActionOp_JumpToRoutine), which returns with RTS.
ActionOp_Call:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    iny
    iny
    phy
    jsr ActionOp_JumpToRoutine
    ply
    ldx z:<setupCurObject
    rts

; Jumps to routine A (setupScriptArg, JMP ($0233)).
ActionOp_JumpToRoutine:
    sta z:<setupScriptArg
    jmp (setupScriptArg)

; Op $11 o, v: word at self + o = v.
ActionOp_PokeField:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    clc
    adc z:<setupCurObject
    sta z:<setupScriptArg
    iny
    iny
    lda [<setupScriptPtr],y
    iny
    iny
    sta (<setupScriptArg)
    rts

; Op $12 w: Setup_RunAnimCommand w (an engine_3 animation command on setupAnimCommandActor).
ActionOp_AnimCommand:
    lda [<setupScriptPtr],y
    iny
    iny
    phy
    jsr Setup_RunAnimCommand
    ply
    ldx z:<setupCurObject
    rts

; Op $13 w: loads attack entry w for self (Stub_Stats_LoadAttackRecord, A = w, X = self).
ActionOp_LoadAttack:
    lda [<setupScriptPtr],y
    iny
    iny
    phy
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadAttackRecord
    ply
    ldx z:<setupCurObject
    rts

; Op $14 w: Setup_PlaySfx w (X = $000F).
ActionOp_PlaySfx:
    lda [<setupScriptPtr],y
    iny
    iny
    .i16
    ldx #$000F
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
    rts

; Op $15 w: continues the script at address w (bank $C2), Y = 0.
ActionOp_Goto:
    lda [<setupScriptPtr],y
    sta z:<setupScriptPtr
    ldy z:<setupZero
    rts

; Runs one engine_3 animation-script command on actor setupAnimCommandActor (nothing when it is negative):
; Stub_AnimScript_ExecCmdFar with A = command << 8 | operand. Not the action-script interpreter.
Setup_RunAnimCommand:
    ldx a:setupAnimCommandActor
    bmi @loc_C2396C
    jsl Stub_AnimScript_ExecCmdFar
@loc_C2396C:
    rts

; Prepares a spell cast by self: spellId = A low byte, clears spellSpirit and spellTargets, and sets
; spellTargets / spellTargetCount from the high byte: bit 1 clear = characters (bit 0 clear: targetSlot;
; set: every active living one), bit 1 set = set-up objects (bit 0 clear: self; set: every active one in
; slots 3-5). Targets are stored as slot + 1. In: A = spell word, X = self. M = 8 inside.
SetupObj_SetSpellTargets:
    sta z:<setupScratch
    sep #$20
    .a8
    lda z:<setupScratch
    sta a:Actor::spellId,x
    stz a:Actor::spellSpirit,x
    stz a:Actor::spellTargets,x
    stz a:Actor::spellTargets+1,x
    stz a:Actor::spellTargets+2,x
    lda z:<(setupScratch+1)
    bit #$02
    bne @objects
    bit #$01
    bne @allCharacters
    lda #$01
    sta a:Actor::spellTargetCount,x
    lda a:BossObject::targetSlot,x
    inc a
    sta a:Actor::spellTargets,x
    rep #$20
    .a16
    rts
@allCharacters:
    rep #$20
    stz z:<(setupTemp+10)
    stz z:<(setupTemp+12)
@loc_C239A1:
    lda z:<(setupTemp+12)
    xba
    asl a
    adc #$E000
    tay
    lda a:Actor::slotState,y
    and #$00FF
    cmp #$0001
    bne @loc_C239D0
    lda a:Actor::status,y
    bit #$8000
    bne @loc_C239D0
    lda z:<setupCurObject
    clc
    adc z:<(setupTemp+10)
    tax
    sep #$20
    .a8
    lda z:<(setupTemp+12)
    inc a
    sta a:Actor::spellTargets,x
    rep #$20
    .a16
    inc z:<(setupTemp+10)
    ldx z:<setupCurObject
@loc_C239D0:
    inc z:<(setupTemp+12)
    lda z:<(setupTemp+12)
    cmp #$0003
    bcc @loc_C239A1
    sep #$20
    .a8
    lda z:<(setupTemp+10)
    sta a:Actor::spellTargetCount,x
    bra @loc_C23A3E
@objects:
    bit #$01
    bne @allObjects
    lda #$01
    sta a:Actor::spellTargetCount,x
    lda z:<setupCurIndex
    clc
    adc #$04
    sta a:Actor::spellTargets,x
    bra @loc_C23A3E
@allObjects:
    rep #$20
    .a16
    stz z:<(setupTemp+10)
    stz z:<(setupTemp+12)
@loc_C239FB:
    lda z:<(setupTemp+12)
    xba
    asl a
    adc #$E600
    tay
    lda a:Actor::slotState,y
    and #$00FF
    cmp #$0001
    bne @loc_C23A2C
    lda a:Actor::status,y
    bit #$8000
    bne @loc_C23A2C
    lda z:<setupCurObject
    clc
    adc z:<(setupTemp+10)
    tax
    sep #$20
    .a8
    lda z:<(setupTemp+12)
    clc
    adc #$04
    sta a:Actor::spellTargets,x
    rep #$20
    .a16
    inc z:<(setupTemp+10)
    ldx z:<setupCurObject
@loc_C23A2C:
    inc z:<(setupTemp+12)
    lda z:<(setupTemp+12)
    cmp #$0003
    bcc @loc_C239FB
    sep #$20
    .a8
    lda z:<(setupTemp+10)
    sta a:Actor::spellTargetCount,x
    bra @loc_C23A3E
@loc_C23A3E:
    rep #$20
    .a16
    rts

; targetSlot = nearest character, targetDir = its direction 0-7 (SetupObj_GetDirection8ToTarget).
SetupObj_TargetNearestDir8:
    ldx z:<setupCurObject
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    sta a:BossObject::targetDir,x
    rts

; targetSlot = nearest character, targetDir = its direction 0-3 (SetupObj_GetDirection4ToTarget).
SetupObj_TargetNearestDir4:
    ldx z:<setupCurObject
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:BossObject::targetDir,x
    rts

; Carry clear when character A is lined up with self: |dx| < 16 or |dy| < 8.
SetupObj_TestAlignedWith:
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::xPos,x
    sta z:<setupScratch
    lda a:Actor::yPos,x
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sec
    sbc z:<setupScratch
    bpl @loc_C23A85
    eor #$FFFF
    inc a
@loc_C23A85:
    cmp #$0010
    bcc @loc_C23A99
    lda a:SetupObject::mapY,x
    sec
    sbc z:<(setupScratch+2)
    bpl @loc_C23A96
    eor #$FFFF
    inc a
@loc_C23A96:
    cmp #$0008
@loc_C23A99:
    rts

; Death effects (called by SetupObj_DeathFade / DeathFadeWithCall): sprite script 0 (or $133 for a
; SETUPOBJ_BG_FRAME object), then spawns the burst (SetupBurst_Update, at mapX, mapY + centerYOffset) and
; its canvas-clearing object (SetupCanvas_Update).
SetupObj_StartDeathEffects:
    lda a:SetupObject::flags,x
    .a16
    bit #$0008
    bne @loc_C23AAA
    lda #$0000
    jsr SetupObj_SetAnimation
    bra @loc_C23AB0
@loc_C23AAA:
    lda #$0133
    jsr SetupObj_SetAnimation
@loc_C23AB0:
    lda a:SetupObject::mapX,x
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::centerYOffset,x
    sta z:<(setupScratch+2)
    .i16
    ldx #.loword(SetupBurst_Update)
    ldy #$2A21
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
    ldx #.loword(SetupCanvas_Update)
    ldy #$2100
    jsr SetupObj_Allocate
    rts

; Handler of the death burst: SetupBurst_States[state].
SetupBurst_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SetupBurst_States),x)

; States of the death burst.
SetupBurst_States:
    .addr .loword(SetupBurst_Start)
    .addr .loword(SetupBurst_Step)

; Burst state 0: colours 14/15 of sprite row 7 = red / white, colorCycle = $EFB4, paletteRows = row 15,
; slotState 1, screenY $07FF, sprite script 1, 256 particles (SetupBurst_InitParticles), uploads the
; canvas, sound effect $15.
SetupBurst_Start:
    .a16
    lda #$001F
    sta a:spritePaletteShadow+252
    lda #$7FFF
    sta a:spritePaletteShadow+254
    ldx z:<setupCurObject
    lda #$EFB4
    sta a:Actor::colorCycle,x
    lda #$000F
    sta a:SetupObject::paletteRows,x
    lda #$0001
    sta a:Actor::slotState,x
    lda #$07FF
    sta a:Actor::screenY,x
    lda #$0001
    jsr SetupObj_SetAnimation
    inc a:SetupObject::state,x
    jsr SetupBurst_InitParticles
    lda #$0001
    sta a:setupGfxUploadPending
    lda #$0015
    .i16
    ldx #$000F
    jsr Setup_PlaySfx
    clc
    rts

; Burst state 1, 75 frames: moves the particles (fewer each frame: 256 - 3 * stateTimer) by their
; speeds and plots those still inside the canvas (SetupBurst_PlotParticle); requests the upload. Then
; frees itself.
SetupBurst_Step:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$004B
    bcc @loc_C23B36
    sec
    rts
@loc_C23B36:
    asl a
    asl a
    asl a
    sta z:<(setupTemp+2)
    asl a
    clc
    adc z:<(setupTemp+2)
    sta z:<(setupTemp+2)
    lda #$2800
    sec
    sbc z:<(setupTemp+2)
    sta z:<(setupTemp+2)
    phb
    sep #$20
    .a8
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    lda #$2000
    sta z:<setupTemp
@nextParticle:
    ldy z:<setupTemp
    lda a:BurstParticle::xSpeed,y
    clc
    adc a:BurstParticle::posX,y
    cmp #$8000
    bcs @loc_C23B81
    sta a:BurstParticle::posX,y
    lda a:BurstParticle::ySpeed,y
    clc
    adc a:BurstParticle::posY,y
    cmp #$4000
    bcs @loc_C23B81
    sta a:BurstParticle::posY,y
    sep #$20
    .a8
    lda a:BurstParticle::posX+1,y
    rep #$20
    .a16
    jsr SetupBurst_PlotParticle
@loc_C23B81:
    lda z:<setupTemp
    clc
    adc #$0008
    sta z:<setupTemp
    cmp z:<(setupTemp+2)
    bcc @nextParticle
    plb
    ldx z:<setupCurObject
    lda #$0001
    sta a:setupGfxUploadPending
    clc
    rts

; Fills burstParticles: 256 entries at the canvas origin with speed (cos, sin) of a random angle times a
; random radius times $2C0 (SetupRng_Range, Math_Cos / Math_Sin, Math_Multiply16).
SetupBurst_InitParticles:
    .a16
    lda #$2000
    sta z:<setupTemp
@nextParticle:
    lda z:<setupZero
    jsr SetupRng_Range
    sta z:<setupScratch
    jsr Math_Cos
    sta z:<(setupScratch+2)
    lda z:<setupScratch
    jsr Math_Sin
    sta z:<(setupScratch+4)
    lda z:<setupZero
    jsr SetupRng_Range
    jsr Math_Cos
    sta z:<mathOperandA
    lda #$02C0
    sta z:<mathOperandB
    jsr Math_Multiply16
    lda z:<(mathResult+1)
    sta z:<setupScratch
    sta z:<mathOperandA
    lda z:<(setupScratch+2)
    sta z:<mathOperandB
    jsr Math_Multiply16
    lda z:<(mathResult+1)
    sta z:<(setupScratch+2)
    lda z:<setupScratch
    sta z:<mathOperandA
    lda z:<(setupScratch+4)
    sta z:<mathOperandB
    jsr Math_Multiply16
    lda z:<(mathResult+1)
    sta z:<(setupScratch+4)
    sep #$20
    .a8
    phb
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    ldy z:<setupTemp
    lda z:<setupZero
    sta a:BurstParticle::posX,y
    sta a:BurstParticle::posY,y
    lda z:<(setupScratch+2)
    sta a:BurstParticle::xSpeed,y
    lda z:<(setupScratch+4)
    sta a:BurstParticle::ySpeed,y
    plb
    lda z:<setupTemp
    clc
    adc #$0008
    sta z:<setupTemp
    cmp #$2800
    bcc @nextParticle
    rts

; Sets one pixel of the canvas (setupGfxBuffer, 4bpp tiles in 16 x 16 cells) in plane 1, and in plane 0
; for particles in the second half of each 16-byte pair. In: A = x | y << 8 (whole pixels), $021A = particle.
SetupBurst_PlotParticle:
    sta z:<setupScratch
    .a16
    and #$FF00
    xba
    lsr a
    lsr a
    lsr a
    xba
    asl a
    sta z:<(setupScratch+2)
    lda z:<setupScratch
    and #$00FF
    lsr a
    lsr a
    lsr a
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc z:<(setupScratch+2)
    sta z:<(setupScratch+2)
    lda z:<(setupScratch+1)
    and #$0007
    asl a
    clc
    adc z:<(setupScratch+2)
    adc #$6000
    sta z:<setupCallVector
    sep #$30
    .a8
    .i8
    lda z:<setupScratch
    and #$07
    tax
    lda f:SetupBurst_PixelMasks,x
    sta z:<(setupScratch+4)
    lda z:<setupTemp
    bit #$08
    beq @loc_C23C55
    ldy #$00
    lda z:<(setupScratch+4)
    ora (<setupCallVector),y
    sta (<setupCallVector),y
@loc_C23C55:
    ldy #$01
    lda z:<(setupScratch+4)
    ora (<setupCallVector),y
    sta (<setupCallVector),y
    ldy #$10
    lda z:<(setupScratch+4)
    ora (<setupCallVector),y
    sta (<setupCallVector),y
    ldy #$11
    lda z:<(setupScratch+4)
    ora (<setupCallVector),y
    sta (<setupCallVector),y
    rep #$30
    .a16
    .i16
    rts

; Bit of each pixel 0-7 in a tile row.
SetupBurst_PixelMasks:
    .byte $80, $40, $20, $10, $08, $04, $02, $01

; Handler of the canvas clearer spawned with the death burst: SetupCanvas_States[state].
SetupCanvas_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SetupCanvas_States),x)

; States of the canvas clearer.
SetupCanvas_States:
    .addr .loword(SetupCanvas_Start)
    .addr .loword(SetupCanvas_Clear)

; Canvas state 0: state + 1, then runs on into state 1.
SetupCanvas_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x

; Canvas state 1: for 84 frames clears setupGfxBuffer ($2000 bytes in bank $7F); then frees itself.
SetupCanvas_Clear:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0054
    bcs @loc_C23CA9
    phb
    sep #$20
    .a8
    lda #$7F
    pha
    plb
    rep #$20
    .a16
    .i16
    ldx #$1FFE
@loc_C23C9F:
    stz a:.loword(setupGfxBuffer),x
    dex
    dex
    bpl @loc_C23C9F
    plb
    clc
    rts
@loc_C23CA9:
    sec
    rts

; Marks a contact between self and its target (targetSlot): self's bit in the target's pendingHits, the
; target's bit in self's struckMask. Used by action scripts (routine address in op $02/$03).
SetupObj_MarkHitOnTarget:
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    txa
    sec
    sbc #$E600
    lsr a
    xba
    tax
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:Actor::pendingHits,y
    sta a:Actor::pendingHits,y
    rep #$20
    .a16
    ldx z:<setupCurObject
    tya
    sec
    sbc #$E000
    lsr a
    xba
    tax
    ldy z:<setupCurObject
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:Actor::struckMask,y
    sta a:Actor::struckMask,y
    rep #$20
    .a16
    ldx z:<setupCurObject
    rts

; For a projectile: when SetupObj_FindStruckCharacter finds a character not yet in the parent's (params+0)
; struckMask, records the hit for the parent (its struckMask, the character's pendingHits). Carry set then.
SetupObj_RegisterHitForParent:
    jsr SetupObj_FindStruckCharacter
    bcc @loc_C23D30
    ldy a:SetupObject::params,x
    sep #$20
    .a8
    ldx z:<(setupTemp+10)
    lda f:SetupObj_BitMasks,x
    and a:Actor::struckMask,y
    bne @loc_C23D30
    lda f:SetupObj_BitMasks,x
    ora a:Actor::struckMask,y
    sta a:Actor::struckMask,y
    rep #$20
    .a16
    lda z:<(setupTemp+10)
    xba
    asl a
    clc
    adc #$E000
    tay
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    sec
    sbc #$E600
    lsr a
    xba
    tax
    lda f:SetupObj_BitMasks,x
    sep #$20
    .a8
    ora a:Actor::pendingHits,y
    sta a:Actor::pendingHits,y
    rep #$20
    .a16
    ldx z:<setupCurObject
    sec
    rts
@loc_C23D30:
    rep #$20
    clc
    rts

; Handler that keeps a dialogue window bound to its record: state 0 calls Dialogue_BindWindowObjectFar
; once, then (C0:00A2, an RTL) nothing. Never frees itself; Setup_RunPhase2 clears these records.
DialogueAnchor_Update:
    lda a:SetupObject::state,x
    bne @loc_C23D42
    inc a:SetupObject::state,x
    jsl Jump_Dialogue_BindWindowObjectFar
    clc
    rts
@loc_C23D42:
    jsl Jump_Ui_NoOp
    clc
    rts

; Mantis Ant / Metal Mantis initRoutine: frame bank $C7; for spawnParam 0 spawns MantisProp_Update.
Mantis_Init:
    jsr SetupObj_SelectFrameBankC7
    lda a:SetupObject::spawnParam,x
    bne @loc_C23D59
    .i16
    ldx #.loword(MantisProp_Update)
    ldy #$2901
    jsr SetupObj_Allocate
@loc_C23D59:
    rts

; Mantis idleRoutine: aims (dir 8); near (distance class < 2) and on a 1-in-3 chance list $D0AA (2/3) or
; $D09E (1/3) (bank $C2), else the walk list DC:E000[targetDir]. Out: A = list.
Mantis_ChooseIdleList:
    jsr SetupObj_TargetNearestDir8
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistanceClass
    .a16
    cmp #$0002
    bcs @loc_C23D80
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C23D80
    lda #$0002
    jsr SetupRng_Range
    beq @loc_C23D7C
    lda #.loword(ScriptedObj_Data+42)
    rts
@loc_C23D7C:
    lda #.loword(ScriptedObj_Data+30)
    rts
@loc_C23D80:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool,x
    rts

; Mantis decideRoutine: Mantis_AttackChoosers[spawnParam] (0 = Mantis Ant, 1 = Metal Mantis).
Mantis_ChooseAttack:
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    jmp (.loword(Mantis_AttackChoosers),x)

; Attack choosers of the two Mantis variants.
Mantis_AttackChoosers:
    .addr .loword(Mantis_ChooseAttackAnt)
    .addr .loword(Mantis_ChooseAttackMetal)

; Mantis Ant attack choice: none (carry set) when targetDir = 6; far: list $D0BA or $D0BD; middle: $D0BF;
; near: DC:E010[targetDir]. Out: carry clear, A = list.
Mantis_ChooseAttackAnt:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    lda a:BossObject::targetDir,x
    .a16
    cmp #$0006
    bne @loc_C23DA7
    sec
    rts
@loc_C23DA7:
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistanceClass
    cmp #$0004
    bcc @loc_C23DC4
    lda #$0002
    jsr SetupRng_Range
    beq @loc_C23DBF
    lda #.loword(ScriptedObj_Data+58)
    clc
    rts
@loc_C23DBF:
    lda #.loword(ScriptedObj_Data+61)
    clc
    rts
@loc_C23DC4:
    cmp #$0003
    bcc @loc_C23DCE
    lda #.loword(ScriptedObj_Data+63)
    clc
    rts
@loc_C23DCE:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+16,x
    clc
    rts

; Metal Mantis attack choice: far: $D0BA or DC:E020[random]; middle: DC:E024[random]; near: DC:E010[targetDir].
Mantis_ChooseAttackMetal:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistanceClass
    .a16
    cmp #$0003
    bcc @loc_C23E06
    lda #$0002
    jsr SetupRng_Range
    beq @loc_C23DF8
    lda #.loword(ScriptedObj_Data+58)
    clc
    rts
@loc_C23DF8:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+32,x
    clc
    rts
@loc_C23E06:
    cmp #$0002
    bcc @loc_C23E19
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+36,x
    clc
    rts
@loc_C23E19:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+16,x
    clc
    rts

; Stray RTS between Mantis_ChooseAttackMetal and MantisProp_Update; nothing refers to it.
sub_C23E26:
    rts

; Handler of the object Mantis_Init spawns: MantisProp_States[state].
MantisProp_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(MantisProp_States),x)

; States of the Mantis companion object.
MantisProp_States:
    .addr .loword(MantisProp_Start)
    .addr .loword(MantisProp_WaitTimer)
    .addr .loword(MantisProp_WaitEventFlag)
    .addr .loword(MantisProp_Idle)

; State 0: placed at map (334, 318), slotState 1, sprite script $E7, shadow size 1.
MantisProp_Start:
    ldx z:<setupCurObject
    .a16
    lda #$014E
    sta a:SetupObject::mapX,x
    lda #$013E
    sta a:SetupObject::mapY,x
    inc a:SetupObject::state,x
    lda #$0001
    sta a:Actor::slotState,x
    lda #$00E7
    jsr SetupObj_SetAnimation
    lda #$0001
    jsr SetupObj_SpawnShadow

; State 1: after 16 frames, state + 1.
MantisProp_WaitTimer:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0010
    bcc @loc_C23E67
    inc a:SetupObject::state,x
@loc_C23E67:
    clc
    rts

; State 2: when eventFlags byte $FF bit 0 is clear: sprite script $E6, state 3.
MantisProp_WaitEventFlag:
    ldx z:<setupCurObject
    lda f:eventFlags+255
    .a16
    bit #$0001
    bne MantisProp_Idle
    inc a:SetupObject::state,x
    lda #$00E6
    jsr SetupObj_SetAnimation

; State 3: nothing (keeps the record).
MantisProp_Idle:
    clc
    rts

; Spawns a homing shot (HomingShot_Update, flags $2801) at self + (-12, +4), speed DC:E028[targetDir],
; targetSlot copied, params+0 = self. Called from a Mantis action script (op $10).
Mantis_SpawnHomingShot:
    lda a:SetupObject::mapX,x
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sta z:<(setupScratch+2)
    lda a:BossObject::targetSlot,x
    sta z:<(setupScratch+8)
    stx z:<(setupScratch+10)
    lda a:BossObject::targetDir,x
    asl a
    asl a
    tax
    lda f:ScriptedObj_ConstPool+40,x
    sta z:<(setupScratch+4)
    lda f:ScriptedObj_ConstPool+42,x
    sta z:<(setupScratch+6)
    .i16
    ldy #$2801
    ldx #.loword(HomingShot_Update)
    jsr SetupObj_Allocate
    bcs @loc_C23ED3
    lda z:<setupScratch
    sec
    .a16
    sbc #$000C
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    clc
    adc #$0004
    sta a:SetupObject::mapY,x
    lda z:<(setupScratch+4)
    sta a:SetupObject::xSpeed,x
    lda z:<(setupScratch+6)
    sta a:SetupObject::ySpeed,x
    lda z:<(setupScratch+8)
    sta a:BossObject::targetSlot,x
    lda z:<(setupScratch+10)
    sta a:SetupObject::params,x
@loc_C23ED3:
    ldx z:<setupCurObject
    rts

; Handler of the homing shot: HomingShot_States[state].
HomingShot_Update:
    ldx z:<setupCurObject
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(HomingShot_States),x)

; States of the homing shot.
HomingShot_States:
    .addr .loword(HomingShot_Start)
    .addr .loword(HomingShot_Home)

; Shot state 0: sprite script $17, slotState 1, layerFlags of its target, actionHandler
; SetupObj_MoveAndTestMap; runs on into state 1.
HomingShot_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$0017
    jsr SetupObj_SetAnimation
    stz a:SetupObject::params+2,x
    lda #$0001
    sta a:Actor::slotState,x
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    adc #$E000
    tay
    sep #$20
    .a8
    lda a:Actor::layerFlags,y
    sta a:Actor::layerFlags,x
    rep #$20
    .a16
    lda #.loword(SetupObj_MoveAndTestMap)
    sta a:SetupObject::actionHandler,x

; Shot state 1: every 3rd frame turns toward the target (dir 8) and accelerates (SetupObj_AccelerateInDirection,
; table DC:E048, maximum 4); screenY = mapY; carry set (free) when SetupObj_TestShotDone.
HomingShot_Home:
    ldx z:<setupCurObject
    inc a:SetupObject::params+2,x
    lda a:SetupObject::params+2,x
    .a16
    cmp #$0003
    bcs @loc_C23F3F
    stz a:SetupObject::params+2,x
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    lda #$0004
    sta z:<setupTemp
    lda #$DC00
    sta z:<(setupCallVector+1)
    lda #$E048
    sta z:<setupCallVector
    jsr SetupObj_AccelerateInDirection
@loc_C23F3F:
    lda a:SetupObject::mapY,x
    sta a:Actor::screenY,x
    jsr SetupObj_TestShotDone
    bcs @loc_C23F4B
    rts
@loc_C23F4B:
    rts

; Action handler: mapX += xSpeed, mapY += ySpeed, then SetupObj_TestMapCollision (carry = blocked).
SetupObj_MoveAndTestMap:
    lda a:SetupObject::mapX,x
    clc
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    rts

; Carry set when the shot should end: its parent (params+0) is dead or it hit a character
; (SetupObj_RegisterHitForParent).
SetupObj_TestShotDone:
    lda a:SetupObject::params,x
    tax
    lda a:Actor::status,x
    bmi @loc_C23F76
    jsr SetupObj_RegisterHitForParent
    bcs @loc_C23F76
    ldx z:<setupCurObject
    clc
    rts
@loc_C23F76:
    sec
    rts

; Kilroy initRoutine: frame bank $C7, z = 16, mode = 0, spawns its upper part (KilroyTop_Update,
; flags $3801, params+0 = self).
Kilroy_Init:
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0010
    sta a:SetupObject::z,x
    stz a:BossObject::mode,x
    .i16
    ldy #$3801
    ldx #.loword(KilroyTop_Update)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:BossObject::actionList,x
    rts

; Kilroy idleRoutine: aims (dir 4), checks for half HP, list = DC:E068[targetDir * 2 + mode].
Kilroy_ChooseIdleList:
    jsr SetupObj_FindNearestCharacter
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:BossObject::targetDir,x
    lda a:BossObject::mode,x
    bne @loc_C23FA7
    jsr Kilroy_CheckHalfHp
@loc_C23FA7:
    lda a:BossObject::targetDir,x
    asl a
    clc
    adc a:BossObject::mode,x
    tax
    lda f:ScriptedObj_ConstPool+104,x
    rts

; When HP <= hpMax / 2: mode = 8, z = 32, carry set. Carry clear otherwise.
Kilroy_CheckHalfHp:
    lda a:Actor::hpMax,x
    lsr a
    cmp a:Actor::hp,x
    bcc @loc_C23FD8
    .a16
    lda #$0008
    sta a:BossObject::mode,x
    lda a:SetupObject::spawnParam,x
    bne @loc_C23FD1
    lda #$0020
    sta a:SetupObject::z,x
    bra @loc_C23FD7
@loc_C23FD1:
    lda #$0020
    sta a:SetupObject::z,x
@loc_C23FD7:
    sec
@loc_C23FD8:
    rts

; Kilroy decideRoutine: far (distance >= 4): list $D25C ($D270 at half HP) on a 1-in-256 chance, else carry
; set; near: one of three lists DC:E078 / E080 / E088 (DC:E090 / E098 / E0A0 at half HP) by targetDir.
Kilroy_ChooseAttack:
    lda a:BossObject::mode,x
    bne @halfHp
    jsr Kilroy_CheckHalfHp
    bcs @halfHp
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcc @nearTarget
    lda #$0000
    jsr SetupRng_Range
    bne @loc_C23FFE
    lda #.loword(ScriptedObj_Data+476)
    clc
    rts
@loc_C23FFE:
    sec
    rts
@nearTarget:
    lda #$0002
    jsr SetupRng_Range
    ldx z:<setupCurObject
    and #$00FF
    bne @loc_C24018
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+120,x
    clc
    rts
@loc_C24018:
    cmp #$0001
    bne @loc_C24028
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+128,x
    clc
    rts
@loc_C24028:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+136,x
    clc
    rts
@halfHp:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0004
    bcc @loc_C24050
    lda #$0000
    jsr SetupRng_Range
    bne @loc_C2404E
    lda #.loword(ScriptedObj_Data+496)
    clc
    rts
@loc_C2404E:
    sec
    rts
@loc_C24050:
    lda #$0002
    jsr SetupRng_Range
    ldx z:<setupCurObject
    and #$00FF
    bne @loc_C24068
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+144,x
    clc
    rts
@loc_C24068:
    cmp #$0001
    bne @loc_C24078
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+152,x
    clc
    rts
@loc_C24078:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+160,x
    clc
    rts

; Kilroy hitRoutine: list $D226, or $D228 at half HP.
Kilroy_ChooseHitList:
    lda a:BossObject::mode,x
    bne @loc_C2408C
    .a16
    lda #.loword(ScriptedObj_Data+422)
    rts
@loc_C2408C:
    lda #.loword(ScriptedObj_Data+424)
    rts

; Kilroy deathRoutine: nothing.
Kilroy_OnDeath:
    rts

; Handler of Kilroy's upper part (also spawned by Kettle Kin): KilroyTop_States[state].
KilroyTop_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(KilroyTop_States),x)

; States of the upper part.
KilroyTop_States:
    .addr .loword(KilroyTop_Start)
    .addr .loword(KilroyTop_MatchAction)

; State 0: frame bank $C7, z = 0, sprite script $34, slotState 1, actionHandler KilroyTop_FollowParent.
KilroyTop_Start:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    stz a:SetupObject::z,x
    .a16
    lda #$0034
    sta a:SetupObject::params+6,x
    jsr SetupObj_SetAnimation
    lda #$0001
    sta a:Actor::slotState,x
    inc a:SetupObject::state,x
    stz a:SetupObject::params+2,x
    stz a:BossObject::targetDir,x
    lda #.loword(KilroyTop_FollowParent)
    sta a:SetupObject::actionHandler,x

; State 1: frees itself when the parent's state is 6 or more; when the parent's currentAction or targetDir
; changes, picks the sprite script from DC:E0A8 / DC:E0D0 (by spawnParam) and flip bits from DC:E103
; (0 = keep, $FF = hide: slotState 0).
KilroyTop_MatchAction:
    ldx z:<setupCurObject
    ldy a:SetupObject::params,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0006
    bcc @loc_C240D2
    sec
    rts
@loc_C240D2:
    lda a:BossObject::currentAction,y
    sta z:<(setupScratch+8)
    lda a:BossObject::targetDir,y
    sta z:<(setupScratch+10)
    lda z:<(setupScratch+8)
    cmp a:SetupObject::params+2,x
    bne @loc_C240EA
    lda z:<(setupScratch+10)
    cmp a:BossObject::targetDir,x
    beq @loc_C24141
@loc_C240EA:
    lda z:<(setupScratch+8)
    sta a:SetupObject::params+2,x
    lda z:<(setupScratch+10)
    sta a:BossObject::targetDir,x
    lda a:SetupObject::spawnParam,y
    bne @loc_C24103
    lda a:SetupObject::params+2,x
    tax
    lda f:ScriptedObj_ConstPool+168,x
    bra @loc_C2410B
@loc_C24103:
    lda a:SetupObject::params+2,x
    tax
    lda f:ScriptedObj_ConstPool+208,x
@loc_C2410B:
    and #$00FF
    beq @loc_C24141
    cmp #$00FF
    bne @loc_C2411C
    ldx z:<setupCurObject
    stz a:Actor::slotState,x
    clc
    rts
@loc_C2411C:
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    lda a:SetupObject::params+2,x
    tax
    lda f:ScriptedObj_ConstPool+259,x
    and #$00C0
    sta z:<setupScratch
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    and #$FF3F
    ora z:<setupScratch
    sta a:SetupObject::flags,x
    lda #$0001
    sta a:Actor::slotState,x
@loc_C24141:
    clc
    rts

; Action handler: position of the parent, screenY 8 above the parent's.
KilroyTop_FollowParent:
    ldy a:SetupObject::params,x
    lda a:SetupObject::mapX,y
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    sta a:SetupObject::mapY,x
    lda a:Actor::screenY,y
    sec
    .a16
    sbc #$0008
    sta a:Actor::screenY,x
    rts

; Handler of a colour-rotating task (set-up scripts of Kilroy and Kettle Kin): ColorRotateTask_States.
ColorRotateTask_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ColorRotateTask_States),x)

; States of the colour-rotating task.
ColorRotateTask_States:
    .addr .loword(ColorRotateTask_Start)
    .addr .loword(ColorRotateTask_Rotate)

; State 0: state + 1, stateTimer = 0.
ColorRotateTask_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    clc
    rts

; State 1: every 2nd frame rotates sprite colours 12-15 of row 6 (spritePaletteShadow + $D8..$DE) by one.
ColorRotateTask_Rotate:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0001
    bne @loc_C2419E
    lda a:spritePaletteShadow+216
    sta z:<setupScratch
    lda a:spritePaletteShadow+222
    sta a:spritePaletteShadow+216
    lda a:spritePaletteShadow+220
    sta a:spritePaletteShadow+222
    lda a:spritePaletteShadow+218
    sta a:spritePaletteShadow+220
    lda z:<setupScratch
    sta a:spritePaletteShadow+218
    ldx z:<setupCurObject
    stz a:SetupObject::stateTimer,x
@loc_C2419E:
    clc
    rts

; Handler of a blinking task (set-up script of Kilroy): BlinkTask_States[state].
BlinkTask_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(BlinkTask_States),x)

; States of the blinking task.
BlinkTask_States:
    .addr .loword(BlinkTask_Start)
    .addr .loword(BlinkTask_FadeFirst)
    .addr .loword(BlinkTask_FadeSecond)

; State 0: state + 1, stateTimer = 0.
BlinkTask_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    clc
    rts

; State 1: after 6 frames starts a 3-step palette task (palette $15, row/options $8F0D), state 2.
BlinkTask_FadeFirst:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0006
    bne @loc_C241D6
    lda #$0003
    .i16
    ldx #$0015
    ldy #$8F0D
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@loc_C241D6:
    clc
    rts

; State 2: after 6 frames the same with palette $12, back to state 1.
BlinkTask_FadeSecond:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0006
    bne @loc_C241F6
    lda #$0003
    .i16
    ldx #$0012
    ldy #$8F0D
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    dec a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@loc_C241F6:
    clc
    rts

; Kettle Kin initRoutine (same code as Kilroy_Init).
KettleKin_Init:
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0010
    sta a:SetupObject::z,x
    stz a:BossObject::mode,x
    .i16
    ldy #$3801
    ldx #.loword(KilroyTop_Update)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:BossObject::actionList,x
    rts

; Kettle Kin idleRoutine: as Kilroy's with table DC:E136.
KettleKin_ChooseIdleList:
    jsr SetupObj_FindNearestCharacter
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:BossObject::targetDir,x
    lda a:BossObject::mode,x
    bne @loc_C24227
    jsr Kilroy_CheckHalfHp
@loc_C24227:
    lda a:BossObject::targetDir,x
    asl a
    clc
    adc a:BossObject::mode,x
    tax
    lda f:ScriptedObj_ConstPool+310,x
    rts

; Kettle Kin decideRoutine: far: $D4B3 ($D4CB at half HP) on a 1-in-256 chance, else carry set; near:
; DC:E146 / DC:E14E [targetDir] or $D4B5 (DC:E156 / E15E or $D4CD at half HP).
KettleKin_ChooseAttack:
    lda a:BossObject::mode,x
    bne @loc_C24289
    jsr Kilroy_CheckHalfHp
    bcs @loc_C24289
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcc @loc_C2425C
    lda #$0000
    jsr SetupRng_Range
    bne @loc_C2425A
    lda #.loword(ScriptedObj_Data_b+98)
    clc
    rts
@loc_C2425A:
    sec
    rts
@loc_C2425C:
    lda #$0002
    jsr SetupRng_Range
    ldx z:<setupCurObject
    and #$00FF
    bne @loc_C24274
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+326,x
    clc
    rts
@loc_C24274:
    cmp #$0001
    bne @loc_C24284
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+334,x
    clc
    rts
@loc_C24284:
    lda #.loword(ScriptedObj_Data_b+100)
    clc
    rts
@loc_C24289:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0004
    bcc @loc_C242A6
    lda #$0000
    jsr SetupRng_Range
    bne @loc_C242A4
    lda #.loword(ScriptedObj_Data_b+122)
    clc
    rts
@loc_C242A4:
    sec
    rts
@loc_C242A6:
    lda #$0002
    jsr SetupRng_Range
    ldx z:<setupCurObject
    and #$00FF
    bne @loc_C242BE
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+342,x
    clc
    rts
@loc_C242BE:
    cmp #$0001
    bne @loc_C242CE
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+350,x
    clc
    rts
@loc_C242CE:
    lda #.loword(ScriptedObj_Data_b+124)
    clc
    rts

; Kettle Kin hitRoutine: $D46D, or $D46F at half HP.
KettleKin_ChooseHitList:
    lda a:BossObject::mode,x
    bne @loc_C242DC
    .a16
    lda #.loword(ScriptedObj_Data_b+28)
    rts
@loc_C242DC:
    lda #.loword(ScriptedObj_Data_b+30)
    rts

; Kettle Kin deathRoutine: nothing.
KettleKin_OnDeath:
    rts

; Minotaur / Gorgon Bull initRoutine: frame bank $C7, mode = 0.
Minotaur_Init:
    jsr SetupObj_SelectFrameBankC7
    stz a:BossObject::mode,x
    rts

; Minotaur idleRoutine: aims (dir 4); near: DC:E166 or DC:E16E by chance, far: DC:E176 [targetDir].
Minotaur_ChooseIdleList:
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:BossObject::targetDir,x
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistanceClass
    .a16
    cmp #$0002
    bcs @loc_C24318
    lda #$0002
    jsr SetupRng_Range
    ldx z:<setupCurObject
    and #$00FF
    beq @loc_C24324
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+358,x
    rts
@loc_C24318:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+374,x
    rts
@loc_C24324:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+366,x
    rts

; When HP <= hpMax / 2: mode = 8, carry set.
Minotaur_CheckHalfHp:
    lda a:Actor::hpMax,x
    lsr a
    cmp a:Actor::hp,x
    bcc @loc_C24340
    .a16
    lda #$0008
    sta a:BossObject::mode,x
    sec
@loc_C24340:
    rts

; Minotaur decideRoutine: on reaching half HP DC:E17E[spawnParam]; else by distance class and chance one of
; DC:E182 / E18A / E1AA / E1CA (indexed with spawnParam * 16 + mode, kept in $0358); otherwise, on a
; 1-in-17 chance, $D6A3 / $D6A5 / $D6C8, else carry set (idle list).
Minotaur_ChooseAttack:
    lda a:BossObject::mode,x
    bne @loc_C24356
    jsr Minotaur_CheckHalfHp
    bcc @loc_C24356
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+382,x
    clc
    rts
@loc_C24356:
    lda a:SetupObject::spawnParam,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc a:BossObject::mode,x
    sta a:setupWorkA
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:BossObject::targetDir,x
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistanceClass
    .a16
    cmp #$0001
    bcs @loc_C2439F
    lda #$0001
    jsr SetupRng_Range
    bne @loc_C2439F
    lda #$0001
    jsr SetupRng_Range
    asl a
    sta z:<setupTemp
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    asl a
    asl a
    clc
    adc z:<setupTemp
    tax
    lda f:ScriptedObj_ConstPool+386,x
    clc
    rts
@loc_C2439F:
    cmp #$0002
    bcs @loc_C243CE
    lda #$0001
    jsr SetupRng_Range
    beq @loc_C243BD
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    clc
    adc a:setupWorkA
    tax
    lda f:ScriptedObj_ConstPool+394,x
    clc
    rts
@loc_C243BD:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    clc
    adc a:setupWorkA
    tax
    lda f:ScriptedObj_ConstPool+426,x
    clc
    rts
@loc_C243CE:
    lda a:BossObject::targetSlot,x
    jsr SetupObj_TestAlignedWith
    bcs @loc_C243E9
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    clc
    adc a:setupWorkA
    tax
    lda f:ScriptedObj_ConstPool+458,x
    beq @loc_C243E9
    clc
    rts
@loc_C243E9:
    lda #$0010
    jsr SetupRng_Range
    bne @loc_C2440F
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C243FE
    lda #.loword(ScriptedObj_Data_b+594)
    clc
    rts
@loc_C243FE:
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    bne @loc_C2440A
    lda #.loword(ScriptedObj_Data_b+596)
    clc
    rts
@loc_C2440A:
    lda #.loword(ScriptedObj_Data_b+631)
    clc
    rts
@loc_C2440F:
    sec
    rts

; Stray RTS before Minotaur_OnDeath; nothing refers to it.
sub_C24411:
    rts

; Minotaur deathRoutine: nothing.
Minotaur_OnDeath:
    rts

; Action end test: done at once for spawnParam 0; else after 60 frames, or from frame 24 on when the
; target is closer than 5 (SetupObj_GetTargetDistance16).
SetupObj_EndWhenNearOrTimeout:
    lda a:SetupObject::spawnParam,x
    beq @loc_C24433
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @loc_C24435
    cmp #$003C
    bcs @loc_C24433
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0005
    bcs @loc_C24435
@loc_C24433:
    sec
    rts
@loc_C24435:
    clc
    rts

; For spawnParam 1: paletteRowIds 13/14 = $1C/$1D and palette tasks fading rows 13 and 14 to them (16 steps).
SetupObj_FadeToGlowPalettes:
    lda a:SetupObject::spawnParam,x
    beq @loc_C24466
    sep #$20
    .a8
    .i16
    ldx #$000D
    lda #$1C
    sta a:paletteRowIds,x
    inx
    lda #$1D
    sta a:paletteRowIds,x
    rep #$20
    .a16
    ldx #$001C
    ldy #$000D
    lda #$0010
    jsr SetupObj_SpawnPaletteTask
    ldx #$001D
    ldy #$000E
    lda #$0010
    jsr SetupObj_SpawnPaletteTask
@loc_C24466:
    rts

; Action end test: done at once for spawnParam 0, else after 16 frames.
SetupObj_EndAfterGlow:
    lda a:SetupObject::spawnParam,x
    beq @loc_C24475
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0010
    bcs @loc_C24475
    rts
@loc_C24475:
    sec
    rts

; paletteRowIds 13/14 = $1E/$1F and palette tasks fading rows 13 and 14 to palette $1E (22 steps).
SetupObj_FadeToNormalPalettes:
    sep #$20
    .a8
    .i16
    ldx #$000D
    lda #$1E
    sta a:paletteRowIds,x
    inx
    lda #$1F
    sta a:paletteRowIds,x
    rep #$20
    .a16
    ldx #$001E
    ldy #$000D
    lda #$0016
    jsr SetupObj_SpawnPaletteTask
    ldx #$001E
    ldy #$000E
    lda #$0016
    jsr SetupObj_SpawnPaletteTask
    rts

; SetupObj_StepWithSlide with A = 0 (action-script routine).
SetupObj_StepWithSlideZero:
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    rts

; Handler of Tropicallo / Boreal Face (set-up spawn_main): Y = offset of its piece list in 7E:F800,
; then Tropicallo_States[state]. Several states move pieces 3 and 4 of its frame (bytes $F80D-$F813 + Y),
; name-n called the limb; review-c renamed its routines to "pieces" (identity not shown).
Tropicallo_Update:
    lda z:<setupCurPieces
    sec
    .a16
    sbc #$F800
    tay
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(Tropicallo_States),x)

; States of Tropicallo (17).
Tropicallo_States:
    .addr .loword(Tropicallo_Start)
    .addr .loword(Tropicallo_WaitAppear)
    .addr .loword(Tropicallo_Ready)
    .addr .loword(Tropicallo_SpawnBramblers)
    .addr .loword(Tropicallo_StartThrow)
    .addr .loword(Tropicallo_ExtendPieces)
    .addr .loword(Tropicallo_ReleaseShot)
    .addr .loword(Tropicallo_RaisePieces)
    .addr .loword(Tropicallo_EndThrow)
    .addr .loword(Tropicallo_CirclePiecesThenCast)
    .addr .loword(Tropicallo_PullPiecesBack)
    .addr .loword(Tropicallo_Reappear)
    .addr .loword(Tropicallo_Idle)
    .addr .loword(Tropicallo_WaitForPieces)
    .addr .loword(SetupObj_CheckDefeated)
    .addr .loword(SetupObj_DeathExplosions)
    .addr .loword(Tropicallo_FinishDeath)

; State 0: frame bank $C7, params cleared, sizeIndex 3, sprite script 0, centerYOffset -16 / height 16,
; attack entry $1C + spawnParam, state $0B.
Tropicallo_Start:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    stz a:SetupObject::params,x
    stz a:SetupObject::params+10,x
    stz a:SetupObject::params+12,x
    stz a:SetupObject::params+14,x
    .a16
    lda #$0003
    sta a:SetupObject::sizeIndex,x
    lda #$0000
    jsr SetupObj_SetAnimation
    lda #$000B
    sta a:SetupObject::state,x
    lda #$FFF0
    sta a:SetupObject::centerYOffset,x
    eor z:<setupAllOnes
    inc a
    sta a:Actor::height,x
    lda #$001C
    clc
    adc a:SetupObject::spawnParam,x
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    clc
    rts

; State 1: when the sprite script ends: state 2, sizeIndex 3.
Tropicallo_WaitAppear:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C24533
    .a16
    lda #$0002
    sta a:SetupObject::state,x
    lda #$0003
    sta a:SetupObject::sizeIndex,x
    stz a:SetupObject::stateTimer,x
    stz a:SetupObject::params+2,x
    stz a:SetupObject::actionTable,x
@loc_C24533:
    clc
    rts

; Spawns an object with handler C2:50BA (object_3, flags $2000) carrying self's spawnParam, params+4 = self.
; No reference found (no static caller, its address is not in the bank $C2 data); purpose of the child unknown.
sub_C24535:
    lda a:SetupObject::spawnParam,x
    sta z:<setupScratch
    .i16
    ldy #$2000
    ldx #.loword(TropicalloBlink_Update)
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::spawnParam,x
    lda z:<setupCurObject
    sta a:SetupObject::params+4,x
    rts

; State 2: after 12 frames: if params+2 is set, faces the nearest character (flip bits DC:E5FB[dir 8]),
; sprite script $72, state 4; else state 3.
Tropicallo_Ready:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$000C
    bcc @loc_C24594
    lda a:SetupObject::params+2,x
    beq @loc_C2458B
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1531,x
    sta z:<setupScratch
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    and #$FF3F
    ora z:<setupScratch
    sta a:SetupObject::flags,x
    lda #$0004
    sta a:SetupObject::state,x
    lda #$0072
    jsr SetupObj_SetAnimation
    bra @loc_C24594
@loc_C2458B:
    lda #$0003
    sta a:SetupObject::state,x
    stz a:SetupObject::params+10,x
@loc_C24594:
    clc
    rts

; State 3: spawns a Brambler in record 4 and/or 5 when free (Tropicallo_BramblerSpots, flags $1811/$1911);
; Tropicallo (spawnParam 0) stops after two; then state 2.
Tropicallo_SpawnBramblers:
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    bne @loc_C245AD
    lda a:SetupObject::params,x
    .a16
    cmp #$0002
    bcc @loc_C245AD
    lda #$0001
    sta a:SetupObject::params+14,x
    bra @loc_C24615
@loc_C245AD:
    lda a:.loword(entityListCount)
    bit #$0001
    bne @loc_C245E0
    lda #$0000
    jsr Tropicallo_GetBramblerSpot
    inc a:SetupObject::params,x
    .i16
    ldy #$1811
    ldx #.loword(Brambler_Update)
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
    stz a:BossObject::targetSlot,x
    lda z:<setupCurObject
    sta a:SetupObject::params,x
    lda #$0001
    sta a:Actor::hp,x
    tax
@loc_C245E0:
    lda a:.loword(actors+$A00+Actor::slotState)
    bit #$0001
    bne @loc_C24615
    lda #$0004
    jsr Tropicallo_GetBramblerSpot
    inc a:SetupObject::params,x
    ldy #$1911
    ldx #.loword(Brambler_Update)
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
    lda #$0001
    sta a:BossObject::targetSlot,x
    lda z:<setupCurObject
    sta a:SetupObject::params,x
    lda #$0001
    sta a:Actor::hp,x
@loc_C24615:
    ldx z:<setupCurObject
    lda #$0002
    sta a:SetupObject::state,x
    lda #$0001
    sta a:SetupObject::params+2,x
    stz a:SetupObject::stateTimer,x
    clc
    rts

; Out: $0295/$0297 = Brambler spot A (0 or 4) of spawnParam.
Tropicallo_GetBramblerSpot:
    sta z:<setupScratch
    lda a:SetupObject::spawnParam,x
    asl a
    asl a
    asl a
    clc
    adc z:<setupScratch
    tax
    lda f:Tropicallo_BramblerSpots,x
    sta z:<setupScratch
    lda f:Tropicallo_BramblerSpots+2,x
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    rts

Tropicallo_BramblerSpots:
    .word $0158, $0250, $01B8, $0250
    .word $00B8, $0100, $0148, $0100

; State 4: when the sprite script ends: limb at $A0/$D0, state 5.
Tropicallo_StartThrow:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C24680
    inc a:SetupObject::state,x
    sep #$20
    .a8
    lda #$A0
    sta a:.loword(setupPieceLists+18),y
    lda #$D0
    sta a:.loword(setupPieceLists+14),y
    rep #$20
    .a16
    stz a:SetupObject::stateTimer,x
    stz a:SetupObject::xSpeed,x
    stz a:SetupObject::ySpeed,x
    lda #$A000
    sta a:SetupObject::params+4,x
    lda #$D000
    sta a:SetupObject::params+6,x
@loc_C24680:
    clc
    rts

; State 5: unless hit: moves the limb out (Tropicallo_MovePiecesOut); after 6 frames state $0C.
Tropicallo_ExtendPieces:
    ldx z:<setupCurObject
    jsr Tropicallo_TestHit
    bcs @loc_C246B2
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0006
    bne @loc_C246AF
    lda #$000C
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    sep #$20
    .a8
    lda #$C1
    sta a:.loword(setupPieceLists+18),y
    lda #$DE
    sta a:.loword(setupPieceLists+14),y
    lda #$40
    sta a:.loword(setupPieceLists+19),y
    rep #$20
    .a16
    clc
    rts
@loc_C246AF:
    jsr Tropicallo_MovePiecesOut
@loc_C246B2:
    clc
    rts

; Accelerates the limb ($02C0, $0160) and moves it (params+4 / +6 as 8.8 positions) into the piece bytes.
Tropicallo_MovePiecesOut:
    lda a:SetupObject::xSpeed,x
    clc
    .a16
    adc #$02C0
    sta a:SetupObject::xSpeed,x
    lda a:SetupObject::ySpeed,x
    clc
    adc #$0160
    sta a:SetupObject::ySpeed,x
    lda a:SetupObject::params+4,x
    clc
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::params+4,x
    lda a:SetupObject::params+6,x
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::params+6,x
    sep #$20
    .a8
    lda a:SetupObject::params+5,x
    sta a:.loword(setupPieceLists+18),y
    lda a:SetupObject::params+7,x
    sta a:.loword(setupPieceLists+14),y
    rep #$20
    .a16
    rts

; State 6: unless dead: on frame 3 loads attack $1C + spawnParam and throws a shot (TropicalloShot_Update,
; flags $A801, sound $3D); when the sprite script ends, state $0C (or $0D).
Tropicallo_ReleaseShot:
    ldx z:<setupCurObject
    jsr Tropicallo_TestDead
    bcs @loc_C24717
    lda a:SetupObject::animDelay,x
    bne @loc_C2473A
    lda a:SetupObject::params+14,x
    beq @loc_C24719
    .a16
    lda #$000C
    sta a:SetupObject::state,x
    sep #$20
    .a8
    lda #$C1
    sta a:.loword(setupPieceLists+18),y
    lda #$DE
    sta a:.loword(setupPieceLists+14),y
    lda #$40
    sta a:.loword(setupPieceLists+19),y
    rep #$20
    .a16
@loc_C24717:
    clc
    rts
@loc_C24719:
    lda #$000C
    sta a:SetupObject::state,x
    sep #$20
    .a8
    lda a:SetupObject::actionTable,x
    beq @loc_C24729
    inc a:SetupObject::state,x
@loc_C24729:
    lda #$C1
    sta a:.loword(setupPieceLists+18),y
    lda #$DE
    sta a:.loword(setupPieceLists+14),y
    lda #$40
    sta a:.loword(setupPieceLists+19),y
    rep #$20
    .a16
@loc_C2473A:
    lda a:SetupObject::stateTimer,x
    cmp #$0003
    bne @loc_C2478D
    ldx z:<setupCurObject
    lda #$001C
    clc
    adc a:SetupObject::spawnParam,x
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    sta z:<(setupScratch+6)
    stz a:SetupObject::params+8,x
    lda a:SetupObject::mapX,x
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sta z:<(setupScratch+2)
    stx z:<(setupScratch+4)
    .i16
    ldy #$A801
    ldx #.loword(TropicalloShot_Update)
    jsr SetupObj_Allocate
    bcs @loc_C2478D
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
    lda z:<(setupScratch+4)
    sta a:SetupObject::params,x
    lda z:<(setupScratch+6)
    sta a:BossObject::targetSlot,x
    lda #$003D
    ldx #$000F
    jsr Setup_PlaySfx
@loc_C2478D:
    clc
    rts

; State 7: raises the limb until its y >= $D8, then sprite script $73, state 8.
Tropicallo_RaisePieces:
    ldx z:<setupCurObject
    sep #$20
    .a8
    lda a:.loword(setupPieceLists+18),y
    clc
    adc #$02
    sta a:.loword(setupPieceLists+18),y
    lda a:.loword(setupPieceLists+14),y
    clc
    adc #$01
    sta a:.loword(setupPieceLists+14),y
    rep #$20
    .a16
    lda a:.loword(setupPieceLists+17),y
    cmp #$D800
    bcc @loc_C247BB
    lda #$0008
    sta a:SetupObject::state,x
    lda #$0073
    jsr SetupObj_SetAnimation
@loc_C247BB:
    clc
    rts

; State 8: when the sprite script ends: state $0B.
Tropicallo_EndThrow:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C247D0
    .a16
    lda #$000B
    sta a:SetupObject::state,x
    stz a:SetupObject::sizeIndex,x
    stz a:SetupObject::stateTimer,x
@loc_C247D0:
    clc
    rts

; State 9: the limb circles (Tropicallo_CirclePieces) for 24 frames, then Tropicallo_CastSpell and state $0C.
Tropicallo_CirclePiecesThenCast:
    ldx z:<setupCurObject
    jsr Tropicallo_TestDead
    bcs @loc_C24810
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @loc_C2480D
    jsr Tropicallo_CastSpell
    ldx z:<setupCurObject
    lda #$000C
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    lda z:<setupCurPieces
    sec
    sbc #$F800
    tay
    sep #$20
    .a8
    lda a:BossObject::savedPiece4X,x
    sta a:.loword(setupPieceLists+17),y
    lda a:BossObject::savedPiece3X,x
    sta a:.loword(setupPieceLists+13),y
    lda #$40
    sta a:.loword(setupPieceLists+19),y
    rep #$20
    .a16
    clc
    rts
@loc_C2480D:
    jsr Tropicallo_CirclePieces
@loc_C24810:
    clc
    rts

; Picks a spell word from Tropicallo_SpellWords (by damage level and the target's status), prepares it
; (SetupObj_SetSpellTargets) and starts it (Spell_BeginCastFar; result 0: Stub_Spell_CastFar).
Tropicallo_CastSpell:
    jsr SetupObj_GetDamageLevel
    .a16
    cmp #$0002
    bcs @loc_C2483A
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    adc #$E000
    tay
    lda a:Actor::status,y
    bne @loc_C24832
    lda #$0001
    jsr SetupRng_Range
    inc a
    bra @loc_C24840
@loc_C24832:
    lda #$0001
    jsr SetupRng_Range
    bra @loc_C24840
@loc_C2483A:
    lda #$0002
    jsr SetupRng_Range
@loc_C24840:
    asl a
    tax
    lda f:Tropicallo_SpellWords,x
    ldx z:<setupCurObject
    jsr SetupObj_SetSpellTargets
    jsl Stub_Spell_BeginCast
    and #$00FF
    bne @loc_C2485E
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@loc_C2485E:
    rts

Tropicallo_SpellWords:
    .word $030B, $011F, $011E

; Moves the limb on a circle (Math_Sin, Math_MultiplySigned16), flashing its attribute every 4th frame.
Tropicallo_CirclePieces:
    .a16
    lda #$0014
    sta z:<(setupScratch+4)
    lda a:SetupObject::flags,x
    bit #$0040
    beq @loc_C24877
    lda #$000C
    sta z:<(setupScratch+4)
@loc_C24877:
    lda a:SetupObject::params+4,x
    jsr Math_Sin
    sta z:<setupScratch
    ldx z:<setupCurObject
    lda a:SetupObject::params+4,x
    clc
    adc #$0200
    jsr Math_Sin
    sta z:<(setupScratch+2)
    lda z:<setupScratch
    sta z:<mathOperandA
    lda #$0003
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sec
    sbc #$0008
    sta z:<setupScratch
    lda z:<(setupScratch+2)
    sta z:<mathOperandA
    lda #$0002
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sec
    sbc z:<(setupScratch+4)
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda a:SetupObject::params+4,x
    clc
    adc #$0040
    sta a:SetupObject::params+4,x
    sep #$20
    .a8
    lda z:<(setupScratch+2)
    sta a:.loword(setupPieceLists+17),y
    lda z:<setupScratch
    sta a:.loword(setupPieceLists+13),y
    rep #$20
    .a16
    lda a:SetupObject::stateTimer,x
    and #$0003
    bne @loc_C248DF
    sep #$20
    .a8
    lda #$44
    sta a:.loword(setupPieceLists+19),y
    rep #$20
    .a16
@loc_C248DF:
    lda a:SetupObject::stateTimer,x
    and #$0007
    bne @loc_C248F0
    sep #$20
    .a8
    lda #$44
    sta a:.loword(setupPieceLists+19),y
    rep #$20
    .a16
@loc_C248F0:
    rts

; State $0A: pulls the limb back; at x >= $C2 resets it, state 7 (or $0E when dead).
Tropicallo_PullPiecesBack:
    ldx z:<setupCurObject
    lda a:.loword(setupPieceLists+17),y
    .a16
    cmp #$C200
    bcc @loc_C24927
    lda #$0007
    sta a:SetupObject::state,x
    sta a:SetupObject::actionTable,x
    stz a:SetupObject::stateTimer,x
    sep #$20
    .a8
    lda #$C1
    sta a:.loword(setupPieceLists+18),y
    lda #$DE
    sta a:.loword(setupPieceLists+14),y
    lda #$40
    sta a:.loword(setupPieceLists+19),y
    rep #$20
    .a16
    lda a:Actor::status,x
    bpl @loc_C24925
    lda #$000E
    sta a:SetupObject::state,x
@loc_C24925:
    clc
    rts
@loc_C24927:
    jsr Tropicallo_MovePiecesFast
    clc
    rts

; Moves the limb fast ($0600, $0400 acceleration).
Tropicallo_MovePiecesFast:
    lda a:SetupObject::xSpeed,x
    clc
    .a16
    adc #$0600
    sta a:SetupObject::xSpeed,x
    lda a:SetupObject::ySpeed,x
    clc
    adc #$0400
    sta a:SetupObject::ySpeed,x
    lda a:SetupObject::params+4,x
    clc
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::params+4,x
    lda a:SetupObject::params+6,x
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::params+6,x
    sep #$20
    .a8
    lda a:SetupObject::params+5,x
    sta a:.loword(setupPieceLists+18),y
    lda a:SetupObject::params+7,x
    sta a:.loword(setupPieceLists+14),y
    rep #$20
    .a16
    rts

; Carry set (and knock-back started) when self is dead.
Tropicallo_TestDead:
    lda a:Actor::status,x
    bmi Tropicallo_StartKnockback
    clc
    rts

; Carry set (knock-back started) on a hit (sub_C2051C, SetupObj_TakeHitReaction).
Tropicallo_TestHit:
    jsr sub_C2051C
    jsr SetupObj_TakeHitReaction
    bcc loc_C249AE

; Starts the knock-back: state $0A, limb speeds and position reset, attribute $80. Carry set.
Tropicallo_StartKnockback:
    ldx z:<setupCurObject
    .a16
    lda #$000A
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    stz a:SetupObject::animDelay,x
    lda #$EB00
    sta a:SetupObject::xSpeed,x
    lda #$F200
    sta a:SetupObject::ySpeed,x
    lda #$C100
    sta a:SetupObject::params+4,x
    lda #$DE00
    sta a:SetupObject::params+6,x
    sep #$20
    .a8
    lda #$C1
    sta a:.loword(setupPieceLists+18),y
    lda #$DE
    sta a:.loword(setupPieceLists+14),y
    lda #$80
    sta a:.loword(setupPieceLists+19),y
    rep #$20
    .a16
    sec

loc_C249AE:
    rts

; State $0B: after 24 frames reappears: state 1, sprite script $74, position from Tropicallo_ReappearSpots.
Tropicallo_Reappear:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bne @loc_C249F1
    lda #$0001
    sta a:SetupObject::state,x
    lda #$0074
    jsr SetupObj_SetAnimation
    lda a:SetupObject::spawnParam,x
    xba
    lsr a
    lsr a
    sta z:<setupScratch
    lda #$000B
    jsr SetupRng_Range
    asl a
    asl a
    clc
    adc z:<setupScratch
    tax
    lda f:Tropicallo_ReappearSpots,x
    sta z:<setupScratch
    lda f:Tropicallo_ReappearSpots+2,x
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
@loc_C249F1:
    clc
    rts

Tropicallo_ReappearSpots:
    .word $0180, $0260, $0130, $0240, $01D0, $0240, $0180, $0260
    .word $0130, $0240, $01D0, $0240, $0180, $0260, $0130, $0240
    .word $01D0, $0240, $0180, $0260, $0130, $0240, $01D0, $0240
    .word $0000, $0000, $0000, $0000, $0000, $0000, $0000, $0000
    .word $00B0, $00A0, $0140, $00A0, $00B0, $0150, $0150, $0150
    .word $00B0, $00A0, $0140, $00A0, $00B0, $0150, $0150, $0150
    .word $00B0, $00A0, $0140, $00A0, $00B0, $0150, $0150, $0150

; State $0C: unless hit, when thinkDelay has passed: aims; for spawnParam 1, far and on a chance, state 9
; (limb swing); else state 6, sprite script $76 (throw).
Tropicallo_Idle:
    ldx z:<setupCurObject
    jsr Tropicallo_TestHit
    bcs @loc_C24AD4
    lda a:SetupObject::frameCounter,x
    cmp a:BossObject::thinkDelay,x
    bcc @loc_C24AD4
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::frameCounter,x
    stz a:SetupObject::stateTimer,x
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    lda a:SetupObject::spawnParam,x
    beq @loc_C24AC6
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    ldx z:<setupCurObject
    .a16
    cmp #$0006
    bcc @loc_C24AC6
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C24AC6
    ldx z:<setupCurObject
    lda #$0009
    sta a:SetupObject::state,x
    stz a:SetupObject::params+4,x
    lda z:<setupCurPieces
    sec
    sbc #$F800
    tay
    sep #$20
    .a8
    lda a:.loword(setupPieceLists+17),y
    sta a:BossObject::savedPiece4X,x
    lda a:.loword(setupPieceLists+13),y
    sta a:BossObject::savedPiece3X,x
    lda #$44
    sta a:.loword(setupPieceLists+19),y
    rep #$20
    .a16
    clc
    rts
@loc_C24AC6:
    ldx z:<setupCurObject
    lda #$0006
    sta a:SetupObject::state,x
    lda #$0076
    jsr SetupObj_SetAnimation
@loc_C24AD4:
    clc
    rts

; State $0D: unless hit, state 7 when params+8 is set.
Tropicallo_WaitForPieces:
    ldx z:<setupCurObject
    jsr Tropicallo_TestHit
    bcs @loc_C24AE8
    lda a:SetupObject::params+8,x
    beq @loc_C24AE8
    .a16
    lda #$0007
    sta a:SetupObject::state,x
@loc_C24AE8:
    clc
    rts

; State $10: SetupObj_DeathFade, then triggers defeatEvent and frees the record.
Tropicallo_FinishDeath:
    ldx z:<setupCurObject
    jsr SetupObj_DeathFade
    bcc @loc_C24AFA
    ldx z:<setupCurObject
    lda a:SetupObject::defeatEvent,x
    jsr SetupObj_TriggerEvent
    sec
@loc_C24AFA:
    rts

; Handler of a Brambler (spawned by Tropicallo): counts the parent's params+$0C up (alive signal), Y = piece
; list offset, Brambler_States[state].
Brambler_Update:
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+10,x
    lda z:<setupCurPieces
    sec
    .a16
    sbc #$F800
    tay
    ldx z:<setupCurObject
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(Brambler_States),x)

; States of the Brambler.
Brambler_States:
    .addr .loword(Brambler_Start)
    .addr .loword(Brambler_StartVine)
    .addr .loword(Brambler_EndAttack)
    .addr .loword(Brambler_WaitEmerge)
    .addr .loword(Brambler_GrowVine)
    .addr .loword(Brambler_HoldVine)
    .addr .loword(Brambler_RetractVine)
    .addr .loword(Brambler_WaitHitDisplay)
    .addr .loword(Brambler_Rest)
    .addr .loword(Brambler_Die)

; State 0: slotState 1, screenY = mapY, sizeIndex 2, Stats_InitActor $67 (Brambler), attack entry $1E,
; facing 1, state 3.
Brambler_Start:
    ldx z:<setupCurObject
    .a16
    lda #$0001
    sta a:Actor::slotState,x
    stz a:SetupObject::groundOffset,x
    lda a:SetupObject::mapY,x
    sta a:Actor::screenY,x
    lda #$0003
    sta a:SetupObject::state,x
    lda #$0000
    jsr SetupObj_SetAnimation
    lda #$0002
    sta a:SetupObject::sizeIndex,x
    lda #$3000
    sta a:$0092,x
    stz a:SetupObject::z,x
    stz a:SetupObject::xSpeed,x
    stz a:SetupObject::ySpeed,x
    sep #$20
    .a8
    stz a:$0046,x
    stz a:$0047,x
    stz a:Actor::typeRecord+4,x
    lda #$01
    sta a:Actor::facing,x
    rep #$20
    .a16
    lda #$0067
    jsl Stub_Stats_InitActor
    ldx z:<setupCurObject
    lda #$001E
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    clc
    rts

; State 1: when the sprite script ends: vine end = pieces + 3, six segments, nearest target, state 4.
Brambler_StartVine:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C24BC3
    .a16
    lda #$0004
    sta a:SetupObject::state,x
    lda #$0002
    sta a:SetupObject::sizeIndex,x
    stz a:SetupObject::stateTimer,x
    stz a:SetupObject::params+2,x
    stz a:SetupObject::params+4,x
    stz a:SetupObject::params+6,x
    tya
    clc
    adc #$F803
    sta a:SetupObject::params+8,x
    lda #$0006
    sta a:SetupObject::params+10,x
    stz a:SetupObject::params+12,x
    jsr Brambler_FindTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    stz a:Actor::pendingHits,x
@loc_C24BC3:
    clc
    rts

; State 2: when the sprite script ends: state 3, sprite script 0.
Brambler_EndAttack:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @loc_C24BEA
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    stz a:SetupObject::xSpeed,x
    stz a:SetupObject::ySpeed,x
    .a16
    lda #$0000
    jsr SetupObj_SetAnimation
    stz a:SetupObject::sizeIndex,x
@loc_C24BEA:
    clc
    rts

; A = nearest character slot.
Brambler_FindTarget:
    jsr SetupObj_FindNearestCharacter
    rts

; State 3: after 36 frames: sprite script $77, state 1.
Brambler_WaitEmerge:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0024
    bcc @loc_C24C0B
    lda #$0001
    sta a:SetupObject::state,x
    lda #$0077
    jsr SetupObj_SetAnimation
    stz a:SetupObject::stateTimer,x
    clc
    rts
@loc_C24C0B:
    clc
    rts

; State 4: every 4 frames adds a vine segment (up to 12), then state 5.
Brambler_GrowVine:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    ldx z:<setupCurObject
    jsr Brambler_TestHit
    bcs @loc_C24C33
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0004
    bne @loc_C24C33
    lda a:SetupObject::params+2,x
    cmp #$000C
    bcs @loc_C24C35
    stz a:SetupObject::stateTimer,x
    jsr Brambler_AddVineSegment
@loc_C24C33:
    clc
    rts
@loc_C24C35:
    stz a:SetupObject::weaponBoxSize,x
    lda #$0005
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    clc
    rts

; State 5: after 6 frames: state 6.
Brambler_HoldVine:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    ldx z:<setupCurObject
    jsr Brambler_TestHit
    bcs @loc_C24C72
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0006
    bne @loc_C24C72
    stz a:SetupObject::stateTimer,x
    lda #$0006
    sta a:SetupObject::state,x
    lda a:SetupObject::params+2,x
    asl a
    asl a
    clc
    adc #$0003
    adc z:<setupCurPieces
    sta a:SetupObject::params+8,x
@loc_C24C72:
    clc
    rts

; State 6: every 4 frames removes a segment; then sprite script $78 and state 2, or state 8.
Brambler_RetractVine:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    ldx z:<setupCurObject
    jsr Brambler_TestHit
    bcs @loc_C24CCF
    lda a:SetupObject::params+2,x
    beq @loc_C24CD1
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0004
    bne @loc_C24CCF
    sep #$20
    .a8
    lda a:.loword(setupPieceLists+4),y
    eor #$40
    sta a:.loword(setupPieceLists+4),y
    rep #$20
    .a16
    lda a:SetupObject::params+8,x
    sec
    sbc #$0004
    sta a:SetupObject::params+8,x
    tay
    lda a:$0000,y
    and #$000F
    sep #$20
    .a8
    cmp #$02
    beq @loc_C24CBD
    lsr a
    tax
    lda f:ScriptedObj_ConstPool+1591,x
    sta a:$0000,y
@loc_C24CBD:
    rep #$20
    .a16
    ldx z:<setupCurObject
    dec a:SetupObject::params+2,x
    stz a:SetupObject::stateTimer,x
    lda z:<setupCurIndex
    xba
    lsr a
    tax
    dec a:.loword(setupPieceLists),x
@loc_C24CCF:
    clc
    rts
@loc_C24CD1:
    lda a:SetupObject::params+12,x
    beq @loc_C24CE4
    lda #$0078
    jsr SetupObj_SetAnimation
    lda #$0002
    sta a:SetupObject::state,x
    clc
    rts
@loc_C24CE4:
    lda #$0008
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    clc
    rts

; State 7: after the hit display (SetupObj_TestHitDisplayDone): state 6, or 9 when dead or the parent dies.
Brambler_WaitHitDisplay:
    ldx z:<setupCurObject
    jsr SetupObj_TestHitDisplayDone
    bcc @loc_C24D1E
    .a16
    lda #$0006
    sta a:SetupObject::state,x
    sta a:SetupObject::params+12,x
    stz a:SetupObject::stateTimer,x
    jsr SetupObj_TestDead
    bcs @loc_C24D13
    lda a:SetupObject::params,x
    tax
    lda a:SetupObject::state,x
    cmp #$000F
    bne @loc_C24D1E
@loc_C24D13:
    ldx z:<setupCurObject
    stz a:SetupObject::stateTimer,x
    lda #$0009
    sta a:SetupObject::state,x
@loc_C24D1E:
    clc
    rts

; State 8: after 32 frames: new target, state 1.
Brambler_Rest:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    jsr Brambler_TestHit
    bcs @loc_C24D4A
    .a16
    lda #$0020
    sta z:<setupScratch
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    cmp z:<setupScratch
    bcc @loc_C24D4A
    jsr Brambler_FindTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    lda #$0001
    sta a:SetupObject::state,x
@loc_C24D4A:
    clc
    rts

; State 9: seven frames of death tiles (Brambler_DeathTiles) into the segment pieces; then slotState 0,
; combatEvents bit 7 cleared, carry set (free).
Brambler_Die:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0007
    bcs @loc_C24D9A
    asl a
    tax
    ldy z:<setupCurPieces
    lda a:$0000,y
    and #$00FF
    beq @loc_C24D98
    sta z:<setupScratch
    tya
    clc
    adc #$0003
    tay
    phy
    lda f:Brambler_DeathTiles,x
    sta z:<(setupScratch+2)
    sep #$10
    .i8
    and #$01FF
    jsr SetupObj_AllocateCellLow
    rep #$10
    .i16
    lda z:<(setupScratch+2)
    and #$FE00
    ora #$000A
    sta z:<(setupScratch+2)
    ply
    ldx z:<setupZero
@loc_C24D88:
    lda z:<(setupScratch+2)
    sta a:$0000,y
    tya
    clc
    adc #$0004
    tay
    inx
    cpx z:<setupScratch
    bcc @loc_C24D88
@loc_C24D98:
    clc
    rts
@loc_C24D9A:
    stz a:Actor::slotState,x
    sep #$20
    .a8
    lda a:combatEvents
    and #$7F
    sta a:combatEvents
    rep #$20
    .a16
    sec
    rts

Brambler_DeathTiles:
    .word $1DAA, $1DAA, $1DAC, $1DAE, $9DAE, $9DAC, $9DAA

; Carry set (state 7) on a hit or when the parent is in state $0F.
Brambler_TestHit:
    jsr sub_C2051C
    jsr SetupObj_TakeHitReaction
    bcs @loc_C24DCD
    lda a:SetupObject::params,x
    tax
    lda a:SetupObject::state,x
    .a16
    cmp #$000F
    bne @loc_C24DDA
@loc_C24DCD:
    ldx z:<setupCurObject
    lda #$0007
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    sec
    rts
@loc_C24DDA:
    ldx z:<setupCurObject
    clc
    rts

; Adds a vine segment piece toward the target (Brambler_BendLastSegment, Brambler_StepVineEnd,
; Brambler_AimVineSegment) and makes it the weapon box.
Brambler_AddVineSegment:
    ldy a:SetupObject::params+8,x
    jsr Brambler_BendLastSegment
    jsr Brambler_StepVineEnd
    phy
    jsr Brambler_AimVineSegment
    ply
    lda z:<setupCurIndex
    xba
    lsr a
    tax
    inc a:.loword(setupPieceLists),x
    sep #$20
    .a8
    lda a:.loword(setupPieceLists+4),x
    eor #$40
    sta a:.loword(setupPieceLists+4),x
    lda z:<(setupScratch+2)
    sta a:$0002,y
    lda z:<(setupScratch+4)
    sta a:$0003,y
    ldx z:<setupCurObject
    lda z:<(setupScratch+2)
    clc
    adc #$08
    sta a:SetupObject::weaponBoxOffset,x
    lda z:<(setupScratch+4)
    clc
    adc #$08
    sta a:SetupObject::weaponBoxOffset+1,x
    lda #$02
    sta a:SetupObject::weaponBoxSize,x
    sta a:SetupObject::weaponBoxSize+1,x
    rep #$20
    .a16
    lda z:<setupScratch
    sta a:$0004,y
    tya
    clc
    adc #$0004
    sta a:SetupObject::params+8,x
    inc a:SetupObject::params+2,x
    rts

; Changes the last segment to its bent tile (DC:E633).
Brambler_BendLastSegment:
    lda a:SetupObject::params+2,x
    beq @loc_C24E4E
    sep #$20
    .a8
    lda a:$0000,y
    and #$0F
    lsr a
    tax
    lda f:ScriptedObj_ConstPool+1587,x
    sta a:$0000,y
    rep #$20
    .a16
    ldx z:<setupCurObject
@loc_C24E4E:
    rts

; Moves the vine end by DC:E643/E645[direction] with the flip signs.
Brambler_StepVineEnd:
    lda a:$0000,y
    .a16
    and #$000F
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1603,x
    sta z:<setupScratch
    lda f:ScriptedObj_ConstPool+1605,x
    sta z:<(setupScratch+2)
    lda a:$0000,y
    bit #$4000
    beq @loc_C24E73
    lda z:<setupScratch
    eor #$FFFF
    inc a
    sta z:<setupScratch
@loc_C24E73:
    lda a:$0000,y
    bit #$8000
    beq @loc_C24E83
    lda z:<(setupScratch+2)
    eor #$FFFF
    inc a
    sta z:<(setupScratch+2)
@loc_C24E83:
    ldx z:<setupCurObject
    lda a:SetupObject::params+4,x
    clc
    adc z:<setupScratch
    sta a:SetupObject::params+4,x
    lda a:SetupObject::params+6,x
    clc
    adc z:<(setupScratch+2)
    sta a:SetupObject::params+6,x
    rts

; Direction of the next segment toward the target (Math_Direction8, Brambler_TurnToward); tile and offset
; from DC:E62B..E655.
Brambler_AimVineSegment:
    lda a:SetupObject::mapX,x
    clc
    adc a:SetupObject::params+4,x
    sta z:<mathResult
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::params+6,x
    sta z:<mathRemainder
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tax
    lda a:Actor::xPos,x
    sta z:<mathOperandA
    lda a:Actor::yPos,x
    sta z:<mathOperandB
    jsr Math_Direction8
    jsr Brambler_TurnToward
    sta a:SetupObject::params+10,x
    tax
    sep #$20
    .a8
    lda f:ScriptedObj_ConstPool+1579,x
    sta z:<setupScratch
    lda f:ScriptedObj_ConstPool+1595,x
    sta z:<(setupScratch+1)
    lda z:<setupScratch
    and #$0F
    asl a
    tax
    rep #$20
    .a16
    lda f:ScriptedObj_ConstPool+1619,x
    sta z:<(setupScratch+2)
    lda f:ScriptedObj_ConstPool+1621,x
    sta z:<(setupScratch+4)
    lda z:<setupScratch
    bit #$4000
    beq @loc_C24EF9
    lda #$FFF0
    sec
    sbc z:<(setupScratch+2)
    sta z:<(setupScratch+2)
@loc_C24EF9:
    lda z:<setupScratch
    bit #$8000
    beq @loc_C24F08
    lda #$FFF0
    sec
    sbc z:<(setupScratch+4)
    sta z:<(setupScratch+4)
@loc_C24F08:
    lda z:<setupScratch
    ora #$1C00
    sta z:<setupScratch
    ldx z:<setupCurObject
    lda z:<(setupScratch+2)
    clc
    adc a:SetupObject::params+4,x
    sta z:<(setupScratch+2)
    lda z:<(setupScratch+4)
    clc
    adc a:SetupObject::params+6,x
    sta z:<(setupScratch+4)
    rts

; Turns the vine direction (params+$0A, 0-7) one step toward direction A; random on an opposite direction.
Brambler_TurnToward:
    ldx z:<setupCurObject
    sta z:<setupScratch
    lda a:SetupObject::params+10,x
    sta z:<(setupScratch+2)
    lda z:<setupScratch
    sec
    sbc z:<(setupScratch+2)
    beq @loc_C24F5D
    bmi @loc_C24F45
    .a16
    cmp #$0004
    beq @loc_C24F61
    bcc @loc_C24F54
    lda z:<(setupScratch+2)
    clc
    adc #$0008
    sta z:<(setupScratch+2)
    bra @loc_C24F54
@loc_C24F45:
    cmp #$FFFC
    beq @loc_C24F61
    bcs @loc_C24F54
    lda z:<setupScratch
    clc
    adc #$0008
    sta z:<setupScratch
@loc_C24F54:
    lda z:<setupScratch
    sec
    sbc z:<(setupScratch+2)
    bmi @loc_C24F69
    bra @loc_C24F73
@loc_C24F5D:
    lda a:SetupObject::params+10,x
    rts
@loc_C24F61:
    lda #$0001
    jsr SetupRng_Range
    beq @loc_C24F73
@loc_C24F69:
    ldx z:<setupCurObject
    lda a:SetupObject::params+10,x
    dec a
    and #$0007
    rts
@loc_C24F73:
    ldx z:<setupCurObject
    lda a:SetupObject::params+10,x
    inc a
    and #$0007
    rts

; Handler of Tropicallo's shot: screenY = mapY, TropicalloShot_States[state] (states 1-2 are in object_3).
TropicalloShot_Update:
    lda a:SetupObject::mapY,x
    sta a:Actor::screenY,x
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(TropicalloShot_States),x)

; States of Tropicallo's shot.
TropicalloShot_States:
    .addr .loword(TropicalloShot_Start)
    .addr .loword(TropicalloShot_Chase)
    .addr .loword(TropicalloShot_Burst)

; State 0: z = $80, slotState 1, sprite script $75, actionHandler C2:507D, speeds cleared, zSpeed $10,
; shadow size 1, colour row 15 from the parent's spawnParam ($22 + 3n).
TropicalloShot_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$0080
    sta a:SetupObject::z,x
    lda #$0001
    sta a:Actor::slotState,x
    lda a:SetupObject::mapY,x
    sta a:Actor::screenY,x
    lda #$0075
    jsr SetupObj_SetAnimation
    stz a:SetupObject::shadowSize,x
    lda #.loword(TropicalloShot_Bounce)
    sta a:SetupObject::actionHandler,x
    stz a:SetupObject::xSpeedSub,x
    stz a:SetupObject::xSpeed,x
    stz a:SetupObject::ySpeedSub,x
    stz a:SetupObject::ySpeed,x
    stz a:SetupObject::zSpeedSub,x
    lda #$0010
    sta a:SetupObject::zSpeed,x
    lda #$0001
    jsr SetupObj_SpawnShadow
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    lda a:SetupObject::spawnParam,x
    asl a
    clc
    adc a:SetupObject::spawnParam,x
    adc #$0022
    .i16
    ldx #$000F
    jsr Setup_SetPaletteRow
    clc
    rts
