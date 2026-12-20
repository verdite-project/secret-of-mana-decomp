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

; Op $0F k, dx, dy (three bytes, dx and dy signed): spawns projectile kind k at self + (dx, dy) toward
; targetSlot (SetupObj_SpawnProjectile); dx is negated when SETUPOBJ_HFLIP is set. Out: X = self.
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
    bpl @dxPositive
    lda #$FF
    sta z:<(setupScratch+1)
@dxPositive:
    iny
    lda [<setupScriptPtr],y
    sta z:<(setupScratch+2)
    bpl @dyPositive
    lda #$FF
    sta z:<(setupScratch+3)
@dyPositive:
    iny
    rep #$20
    .a16
    phy
    ldy a:BossObject::targetSlot,x
    lda a:SetupObject::flags,x
    bit #$0040
    beq @spawn
    lda z:<setupScratch
    eor #$FFFF
    inc a
    sta z:<setupScratch
@spawn:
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

; Jumps to routine A (stored in setupScriptArg, jump through it).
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
; Stub_AnimScript_ExecCmdFar with X = that actor and A = command << 8 | operand. Not the action-script
; interpreter.
Setup_RunAnimCommand:
    ldx a:setupAnimCommandActor
    bmi @done
    jsl Stub_AnimScript_ExecCmdFar
@done:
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
@nextCharacter:
    lda z:<(setupTemp+12)
    xba
    asl a
    adc #$E000
    tay
    lda a:Actor::slotState,y
    and #$00FF
    cmp #$0001
    bne @skipCharacter
    lda a:Actor::status,y
    bit #$8000
    bne @skipCharacter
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
@skipCharacter:
    inc z:<(setupTemp+12)
    lda z:<(setupTemp+12)
    cmp #$0003
    bcc @nextCharacter
    sep #$20
    .a8
    lda z:<(setupTemp+10)
    sta a:Actor::spellTargetCount,x
    bra @done
@objects:
    bit #$01
    bne @allObjects
    lda #$01
    sta a:Actor::spellTargetCount,x
    lda z:<setupCurIndex
    clc
    adc #$04
    sta a:Actor::spellTargets,x
    bra @done
@allObjects:
    rep #$20
    .a16
    stz z:<(setupTemp+10)
    stz z:<(setupTemp+12)
@nextObject:
    lda z:<(setupTemp+12)
    xba
    asl a
    adc #$E600
    tay
    lda a:Actor::slotState,y
    and #$00FF
    cmp #$0001
    bne @skipObject
    lda a:Actor::status,y
    bit #$8000
    bne @skipObject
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
@skipObject:
    inc z:<(setupTemp+12)
    lda z:<(setupTemp+12)
    cmp #$0003
    bcc @nextObject
    sep #$20
    .a8
    lda z:<(setupTemp+10)
    sta a:Actor::spellTargetCount,x
    bra @done
@done:
    rep #$20
    .a16
    rts

; targetSlot = nearest character, targetDir = its direction 0-7 (SetupObj_GetDirection8ToTarget).
; In: setupCurObject. Out: X = self.
SetupObj_TargetNearestDir8:
    ldx z:<setupCurObject
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    sta a:BossObject::targetDir,x
    rts

; targetSlot = nearest character, targetDir = its direction 0-3 (SetupObj_GetDirection4ToTarget).
; In: setupCurObject. Out: X = self.
SetupObj_TargetNearestDir4:
    ldx z:<setupCurObject
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:BossObject::targetDir,x
    rts

; Carry clear when character A (low byte) is lined up with the current object: |dx| < 16 or |dy| < 8.
; Out: X = setupCurObject.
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
    bpl @dxAbs
    eor #$FFFF
    inc a
@dxAbs:
    cmp #$0010
    bcc @done
    lda a:SetupObject::mapY,x
    sec
    sbc z:<(setupScratch+2)
    bpl @dyAbs
    eor #$FFFF
    inc a
@dyAbs:
    cmp #$0008
@done:
    rts

; Death effects (called by SetupObj_DeathFade / DeathFadeWithCall): sprite script 0 (or $133 for a
; SETUPOBJ_BG_FRAME object), then spawns the burst (SetupBurst_Update, at mapX, mapY + centerYOffset) and
; its canvas-clearing object (SetupCanvas_Update). In: X = self. Out: X = the canvas record. Failed
; allocations are not tested.
SetupObj_StartDeathEffects:
    lda a:SetupObject::flags,x
    .a16
    bit #$0008
    bne @bgFrame
    lda #$0000
    jsr SetupObj_SetAnimation
    bra @spawnBurst
@bgFrame:
    lda #$0133
    jsr SetupObj_SetAnimation
@spawnBurst:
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
; slotState 1, screenY $07FF, sprite script 1, 256 particles (SetupBurst_InitParticles), requests the
; canvas upload (setupGfxUploadPending), sound effect $15. Carry clear.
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

; Burst state 1, 75 frames: moves the particles (fewer each frame: 256 - 3 * stateTimer) by their speeds
; and plots those that stay inside the 128 x 64 canvas (SetupBurst_PlotParticle; a particle that would
; leave keeps its old position and is not plotted); requests the upload. DB = $7F during the loop. Then
; frees itself (carry set).
SetupBurst_Step:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$004B
    bcc @running
    sec
    rts
@running:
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
    bcs @skipParticle
    sta a:BurstParticle::posX,y
    lda a:BurstParticle::ySpeed,y
    clc
    adc a:BurstParticle::posY,y
    cmp #$4000
    bcs @skipParticle
    sta a:BurstParticle::posY,y
    sep #$20
    .a8
    lda a:BurstParticle::posX+1,y
    rep #$20
    .a16
    jsr SetupBurst_PlotParticle
@skipParticle:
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

; Fills burstParticles: 256 entries at the canvas origin (0, 0), speed = (cos a, sin a) * r with a random
; a of 0-$FF (a quarter turn of Math_Cos / Math_Sin's 1024 steps, so both speeds are >= 0) and
; r = cos(random 0-$FF) * $2C0 / 256 (Math_Multiply16, 8.8). DB = $7F around the stores.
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

; Sets one pixel of the 128 x 64 canvas at 7F:6000 (8 x 8 4bpp tiles, 16 tiles per row): planes 1-3 always,
; plane 0 for odd particles, so the pixel takes colour 14 (even particle) or 15 (odd).
; In: A = x | y << 8 (whole pixels), setupTemp = particle address (bit 3 = odd), DB = $7F.
; Uses setupCallVector as the byte pointer. Returns with 16-bit A and index.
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
    beq @plane1
    ldy #$00
    lda z:<(setupScratch+4)
    ora (<setupCallVector),y
    sta (<setupCallVector),y
@plane1:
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

; Canvas state 0: state + 1; falls through into SetupCanvas_Clear (state 1).
SetupCanvas_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x

; Canvas state 1: for 84 frames clears setupGfxBuffer ($2000 bytes in bank $7F) every frame; then frees itself.
SetupCanvas_Clear:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0054
    bcs @finished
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
@clearLoop:
    stz a:.loword(setupGfxBuffer),x
    dex
    dex
    bpl @clearLoop
    plb
    clc
    rts
@finished:
    sec
    rts

; Marks a contact between self and its target (targetSlot): self's bit (record index) in the target's
; pendingHits, the target's bit in self's struckMask. In: X = self. Out: X = setupCurObject. Called from
; action scripts (op $10) of Aegagropilon, Spikey Tiger, Biting Lizard, Vampire and Great Viper.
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
; In: setupCurObject = projectile (X is not read). Out: carry, 16-bit A; X = setupCurObject on a hit.
SetupObj_RegisterHitForParent:
    jsr SetupObj_FindStruckCharacter
    bcc @noHit
    ldy a:SetupObject::params,x
    sep #$20
    .a8
    ldx z:<(setupTemp+10)
    lda f:SetupObj_BitMasks,x
    and a:Actor::struckMask,y
    bne @noHit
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
@noHit:
    rep #$20
    clc
    rts

; Handler that keeps a dialogue window bound to its record: state 0 calls Jump_Dialogue_BindWindowObjectFar
; once, then Jump_Ui_NoOp (an RTL) every frame. Never frees itself; Setup_RunPhase2 clears these records.
DialogueAnchor_Update:
    lda a:SetupObject::state,x
    bne @bound
    inc a:SetupObject::state,x
    jsl Jump_Dialogue_BindWindowObjectFar
    clc
    rts
@bound:
    jsl Jump_Ui_NoOp
    clc
    rts

; Mantis Ant / Metal Mantis initRoutine: frame bank $C7; for spawnParam 0 spawns a MantisProp_Update
; object (flags $2901). In: X = self.
Mantis_Init:
    jsr SetupObj_SelectFrameBankC7
    lda a:SetupObject::spawnParam,x
    bne @done
    .i16
    ldx #.loword(MantisProp_Update)
    ldy #$2901
    jsr SetupObj_Allocate
@done:
    rts

; Mantis idleRoutine: aims (dir 8); near (distance class < 2) and on a 1-in-3 chance list Mantis_IdleList06 (2/3)
; or Mantis_IdleList01 (1/3), else the walk list ScriptedObj_ConstPool[targetDir]. In: X = self. Out: A = list.
Mantis_ChooseIdleList:
    jsr SetupObj_TargetNearestDir8
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistanceClass
    .a16
    cmp #$0002
    bcs @walkList
    lda #$0002
    jsr SetupRng_Range
    bne @walkList
    lda #$0002
    jsr SetupRng_Range
    beq @rareList
    lda #.loword(Mantis_IdleList06)
    rts
@rareList:
    lda #.loword(Mantis_IdleList01)
    rts
@walkList:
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

; Mantis Ant attack choice: none (carry set) when targetDir = 6; distance class >= 4: Mantis_AttackList04 (2/3) or
; Mantis_AttackList05 (1/3); class 3: Mantis_AttackList06; nearer: word Mantis_AttackListsByDirection[targetDir].
; Out: carry clear, A = list.
Mantis_ChooseAttackAnt:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    lda a:BossObject::targetDir,x
    .a16
    cmp #$0006
    bne @canAttack
    sec
    rts
@canAttack:
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistanceClass
    cmp #$0004
    bcc @notFar
    lda #$0002
    jsr SetupRng_Range
    beq @farListB
    lda #.loword(Mantis_AttackList04)
    clc
    rts
@farListB:
    lda #.loword(Mantis_AttackList05)
    clc
    rts
@notFar:
    cmp #$0003
    bcc @nearTarget
    lda #.loword(Mantis_AttackList06)
    clc
    rts
@nearTarget:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Mantis_AttackListsByDirection,x
    clc
    rts

; Metal Mantis attack choice: distance class >= 3: Mantis_AttackList04 (2/3) or Mantis_MetalFarAttackLists[random 0-1]
; (1/3); class 2: Mantis_MetalMidAttackLists[random 0-1]; nearer: Mantis_AttackListsByDirection[targetDir].
; Out: carry clear, A = list.
Mantis_ChooseAttackMetal:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistanceClass
    .a16
    cmp #$0003
    bcc @notFar
    lda #$0002
    jsr SetupRng_Range
    beq @farRandomList
    lda #.loword(Mantis_AttackList04)
    clc
    rts
@farRandomList:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:Mantis_MetalFarAttackLists,x
    clc
    rts
@notFar:
    cmp #$0002
    bcc @nearTarget
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:Mantis_MetalMidAttackLists,x
    clc
    rts
@nearTarget:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Mantis_AttackListsByDirection,x
    clc
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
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

; State 0: placed at map (334, 318), slotState 1, sprite script $E7, shadow size 1; falls through into
; MantisProp_WaitTimer (state 1).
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
    bcc @done
    inc a:SetupObject::state,x
@done:
    clc
    rts

; State 2: when eventFlags byte $FF bit 0 is clear: sprite script $E6, state 3. Falls through into
; MantisProp_Idle (carry clear).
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

; Spawns a homing shot (HomingShot_Update, flags $2801) at self + (-12, +4), speed = the (x, y) pair
; Mantis_HomingShotSpeeds[targetDir], targetSlot copied, params+0 = self. Called from a Mantis action
; script (op $10, Mantis_Action10). In: X = self. Out: X = self.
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
    lda f:Mantis_HomingShotSpeeds,x
    sta z:<(setupScratch+4)
    lda f:Mantis_HomingShotSpeeds+2,x
    sta z:<(setupScratch+6)
    .i16
    ldy #$2801
    ldx #.loword(HomingShot_Update)
    jsr SetupObj_Allocate
    bcs @done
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
@done:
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

; Shot state 0: sprite script $17, params+2 = 0, slotState 1, layerFlags of its target, actionHandler
; SetupObj_MoveAndTestMap; falls through into HomingShot_Home (state 1).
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

; Shot state 1: every frame turns toward the target (dir 8) and accelerates (SetupObj_AccelerateInDirection,
; table HomingShot_AccelByDirection, maximum 4; the params+2 counter is reset each time and never reaches
; 3); screenY = mapY; carry set (free) when SetupObj_TestShotDone.
HomingShot_Home:
    ldx z:<setupCurObject
    inc a:SetupObject::params+2,x
    lda a:SetupObject::params+2,x
    .a16
    cmp #$0003
    bcs @testDone
    stz a:SetupObject::params+2,x
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    lda #$0004
    sta z:<setupTemp
    lda #.bankbyte(HomingShot_AccelByDirection) << 8
    sta z:<(setupCallVector+1)
    lda #.loword(HomingShot_AccelByDirection)
    sta z:<setupCallVector
    jsr SetupObj_AccelerateInDirection
@testDone:
    lda a:SetupObject::mapY,x
    sta a:Actor::screenY,x
    jsr SetupObj_TestShotDone
    bcs @shotDone
    rts
@shotDone:
    rts

; Action handler: mapX += xSpeed, mapY += ySpeed, then SetupObj_TestMapCollision (carry = blocked). In: X = self.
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

; Carry set when the shot should end: its parent (params+0) is dead (X = parent then) or it hit a character
; (SetupObj_RegisterHitForParent; X = self). Carry clear: X = self.
SetupObj_TestShotDone:
    lda a:SetupObject::params,x
    tax
    lda a:Actor::status,x
    bmi @shotDone
    jsr SetupObj_RegisterHitForParent
    bcs @shotDone
    ldx z:<setupCurObject
    clc
    rts
@shotDone:
    sec
    rts

; Kilroy initRoutine: frame bank $C7, z = 16, mode = 0, spawns its upper part (KilroyTop_Update,
; flags $3801, params+0 = self). In: X = self. Out: X = the upper part.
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

; Kilroy idleRoutine: aims (dir 4); while mode is 0 checks for half HP (Kilroy_CheckHalfHp); list = word at
; Kilroy_IdleListsByDirection + targetDir * 2 + mode. In: X = self. Out: A = list.
Kilroy_ChooseIdleList:
    jsr SetupObj_FindNearestCharacter
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:BossObject::targetDir,x
    lda a:BossObject::mode,x
    bne @pickList
    jsr Kilroy_CheckHalfHp
@pickList:
    lda a:BossObject::targetDir,x
    asl a
    clc
    adc a:BossObject::mode,x
    tax
    lda f:Kilroy_IdleListsByDirection,x
    rts

; When hp <= hpMax / 2: mode = 8, z = 32, carry set. Carry clear otherwise. In: X = self.
Kilroy_CheckHalfHp:
    lda a:Actor::hpMax,x
    lsr a
    cmp a:Actor::hp,x
    bcc @done
    .a16
    lda #$0008
    sta a:BossObject::mode,x
    lda a:SetupObject::spawnParam,x
    bne @spawnParamSet
    lda #$0020
    sta a:SetupObject::z,x
    bra @halfHp
@spawnParamSet:
    lda #$0020
    sta a:SetupObject::z,x
@halfHp:
    sec
@done:
    rts

; Kilroy decideRoutine: aims (dir 4); target distance (SetupObj_GetTargetDistance16) >= 4: list Kilroy_AttackList10
; (Kilroy_AttackList20 at half HP) on a 1-in-256 chance, else carry set; nearer: one of three word tables
; Kilroy_AttackLists1 / Kilroy_AttackLists2 / Kilroy_AttackLists3 (Kilroy_HalfHpAttackLists1 / Kilroy_HalfHpAttackLists2 / Kilroy_HalfHpAttackLists3 at half HP) at random, by targetDir.
; Out: carry clear, A = list.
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
    bne @noAttack
    lda #.loword(Kilroy_AttackList10)
    clc
    rts
@noAttack:
    sec
    rts
@nearTarget:
    lda #$0002
    jsr SetupRng_Range
    ldx z:<setupCurObject
    and #$00FF
    bne @notFirstList
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Kilroy_AttackLists1,x
    clc
    rts
@notFirstList:
    cmp #$0001
    bne @thirdList
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Kilroy_AttackLists2,x
    clc
    rts
@thirdList:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Kilroy_AttackLists3,x
    clc
    rts
@halfHp:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0004
    bcc @nearTargetHalfHp
    lda #$0000
    jsr SetupRng_Range
    bne @noAttackHalfHp
    lda #.loword(Kilroy_AttackList20)
    clc
    rts
@noAttackHalfHp:
    sec
    rts
@nearTargetHalfHp:
    lda #$0002
    jsr SetupRng_Range
    ldx z:<setupCurObject
    and #$00FF
    bne @notFirstListHalfHp
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Kilroy_HalfHpAttackLists1,x
    clc
    rts
@notFirstListHalfHp:
    cmp #$0001
    bne @thirdListHalfHp
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Kilroy_HalfHpAttackLists2,x
    clc
    rts
@thirdListHalfHp:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Kilroy_HalfHpAttackLists3,x
    clc
    rts

; Kilroy hitRoutine: Kilroy_HitList, or Kilroy_HitListHalfHp at half HP (mode set). Out: A = list.
Kilroy_ChooseHitList:
    lda a:BossObject::mode,x
    bne @halfHp
    .a16
    lda #.loword(Kilroy_HitList)
    rts
@halfHp:
    lda #.loword(Kilroy_HitListHalfHp)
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

; State 0: frame bank $C7, z = 0, sprite script $34 (also kept in params+6), slotState 1, params+2 and
; targetDir = 0, actionHandler KilroyTop_FollowParent; falls through into KilroyTop_MatchAction (state 1).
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
; changes, takes the byte for the parent's currentAction from KilroyTop_AnimByActionParam0 (parent's
; spawnParam 0) or KilroyTop_AnimByActionParam1: 0 = keep, $FF = hide (slotState 0), else the sprite script, with flip bits
; (& $C0) from KilroyTop_FlipByAction. Carry clear while kept.
KilroyTop_MatchAction:
    ldx z:<setupCurObject
    ldy a:SetupObject::params,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0006
    bcc @parentAlive
    sec
    rts
@parentAlive:
    lda a:BossObject::currentAction,y
    sta z:<(setupScratch+8)
    lda a:BossObject::targetDir,y
    sta z:<(setupScratch+10)
    lda z:<(setupScratch+8)
    cmp a:SetupObject::params+2,x
    bne @actionChanged
    lda z:<(setupScratch+10)
    cmp a:BossObject::targetDir,x
    beq @done
@actionChanged:
    lda z:<(setupScratch+8)
    sta a:SetupObject::params+2,x
    lda z:<(setupScratch+10)
    sta a:BossObject::targetDir,x
    lda a:SetupObject::spawnParam,y
    bne @spawnParamSet
    lda a:SetupObject::params+2,x
    tax
    lda f:KilroyTop_AnimByActionParam0,x
    bra @applyAnim
@spawnParamSet:
    lda a:SetupObject::params+2,x
    tax
    lda f:KilroyTop_AnimByActionParam1,x
@applyAnim:
    and #$00FF
    beq @done
    cmp #$00FF
    bne @setAnim
    ldx z:<setupCurObject
    stz a:Actor::slotState,x
    clc
    rts
@setAnim:
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    lda a:SetupObject::params+2,x
    tax
    lda f:KilroyTop_FlipByAction,x
    and #$00C0
    sta z:<setupScratch
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    and #$FF3F
    ora z:<setupScratch
    sta a:SetupObject::flags,x
    lda #$0001
    sta a:Actor::slotState,x
@done:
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

; Handler of a colour-rotating task (spawned from set-up scripts, Setup_Scripts): ColorRotateTask_States.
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

; State 1: every 2nd frame rotates sprite colours 12-15 of row 6 (spritePaletteShadow + $D8..$DE) up by one
; (colour 15 moves to 12).
ColorRotateTask_Rotate:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0001
    bne @done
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
@done:
    clc
    rts

; Handler of a blinking task (spawned from a set-up script, Setup_Scripts): BlinkTask_States[state].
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

; State 1: after 6 frames starts a 3-step palette task (SetupObj_SpawnPaletteTask: palette $15, target
; $8F0D = one colour, index 15 of row 13), state 2.
BlinkTask_FadeFirst:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0006
    bne @done
    lda #$0003
    .i16
    ldx #$0015
    ldy #$8F0D
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@done:
    clc
    rts

; State 2: after 6 frames the same with palette $12, back to state 1.
BlinkTask_FadeSecond:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0006
    bne @done
    lda #$0003
    .i16
    ldx #$0012
    ldy #$8F0D
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    dec a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@done:
    clc
    rts

; Kettle Kin initRoutine (same code as Kilroy_Init): also spawns a KilroyTop_Update upper part.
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

; Kettle Kin idleRoutine: as Kilroy's with the word table KettleKin_IdleListsByDirection. Out: A = list.
KettleKin_ChooseIdleList:
    jsr SetupObj_FindNearestCharacter
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:BossObject::targetDir,x
    lda a:BossObject::mode,x
    bne @pickList
    jsr Kilroy_CheckHalfHp
@pickList:
    lda a:BossObject::targetDir,x
    asl a
    clc
    adc a:BossObject::mode,x
    tax
    lda f:KettleKin_IdleListsByDirection,x
    rts

; Kettle Kin decideRoutine: as Kilroy's: far: KettleKin_AttackList06 (KettleKin_AttackList13 at half HP) on a 1-in-256 chance,
; else carry set; near, at random: KettleKin_AttackLists1 / KettleKin_AttackLists2 [targetDir] or KettleKin_AttackList07
; (KettleKin_HalfHpAttackLists1 / KettleKin_HalfHpAttackLists2 or KettleKin_AttackList14 at half HP). Out: carry clear, A = list.
KettleKin_ChooseAttack:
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
    bne @noAttack
    lda #.loword(KettleKin_AttackList06)
    clc
    rts
@noAttack:
    sec
    rts
@nearTarget:
    lda #$0002
    jsr SetupRng_Range
    ldx z:<setupCurObject
    and #$00FF
    bne @notFirstList
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:KettleKin_AttackLists1,x
    clc
    rts
@notFirstList:
    cmp #$0001
    bne @thirdList
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:KettleKin_AttackLists2,x
    clc
    rts
@thirdList:
    lda #.loword(KettleKin_AttackList07)
    clc
    rts
@halfHp:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0004
    bcc @nearTargetHalfHp
    lda #$0000
    jsr SetupRng_Range
    bne @noAttackHalfHp
    lda #.loword(KettleKin_AttackList13)
    clc
    rts
@noAttackHalfHp:
    sec
    rts
@nearTargetHalfHp:
    lda #$0002
    jsr SetupRng_Range
    ldx z:<setupCurObject
    and #$00FF
    bne @notFirstListHalfHp
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:KettleKin_HalfHpAttackLists1,x
    clc
    rts
@notFirstListHalfHp:
    cmp #$0001
    bne @thirdListHalfHp
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:KettleKin_HalfHpAttackLists2,x
    clc
    rts
@thirdListHalfHp:
    lda #.loword(KettleKin_AttackList14)
    clc
    rts

; Kettle Kin hitRoutine: KettleKin_HitList, or KettleKin_HitListHalfHp at half HP (mode set). Out: A = list.
KettleKin_ChooseHitList:
    lda a:BossObject::mode,x
    bne @halfHp
    .a16
    lda #.loword(KettleKin_HitList)
    rts
@halfHp:
    lda #.loword(KettleKin_HitListHalfHp)
    rts

; Kettle Kin deathRoutine: nothing.
KettleKin_OnDeath:
    rts

; Minotaur / Gorgon Bull initRoutine: frame bank $C7, mode = 0. In: X = self.
Minotaur_Init:
    jsr SetupObj_SelectFrameBankC7
    stz a:BossObject::mode,x
    rts

; Minotaur idleRoutine: aims (dir 4); distance class < 2: word Minotaur_NearIdleLists1 (2/3) or Minotaur_NearIdleLists2
; (1/3) [targetDir]; farther: Minotaur_FarIdleLists [targetDir]. Out: A = list.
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
    bcs @farTarget
    lda #$0002
    jsr SetupRng_Range
    ldx z:<setupCurObject
    and #$00FF
    beq @nearOtherList
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Minotaur_NearIdleLists1,x
    rts
@farTarget:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Minotaur_FarIdleLists,x
    rts
@nearOtherList:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Minotaur_NearIdleLists2,x
    rts

; When hp <= hpMax / 2: mode = 8, carry set. Carry clear otherwise. In: X = self.
Minotaur_CheckHalfHp:
    lda a:Actor::hpMax,x
    lsr a
    cmp a:Actor::hp,x
    bcc @done
    .a16
    lda #$0008
    sta a:BossObject::mode,x
    sec
@done:
    rts

; Minotaur decideRoutine. On first reaching half HP: list Minotaur_HalfHpAttackLists[spawnParam]. Else aims
; (dir 4), setupWorkA = spawnParam * 16 + mode, and by distance class: 0, on a coin flip: Minotaur_CloseAttackLists
; [spawnParam * 2 + random 0-1]; 0 or 1: Minotaur_NearAttackLists1 or Minotaur_NearAttackLists2 (coin flip) [targetDir + setupWorkA / 2];
; 2 and up: Minotaur_AlignedAttackLists [same index] when lined up (SetupObj_TestAlignedWith) and that entry is non-zero,
; else on a 1-in-17 chance Minotaur_AttackList11 (1/3) or Minotaur_AttackList12 / Minotaur_AttackList27 (by spawnParam), else
; carry set (no attack). Out: carry clear, A = list. (Word tables; indices above are word indices.)
Minotaur_ChooseAttack:
    lda a:BossObject::mode,x
    bne @notNewlyHalfHp
    jsr Minotaur_CheckHalfHp
    bcc @notNewlyHalfHp
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    lda f:Minotaur_HalfHpAttackLists,x
    clc
    rts
@notNewlyHalfHp:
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
    bcs @notClosest
    lda #$0001
    jsr SetupRng_Range
    bne @notClosest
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
    lda f:Minotaur_CloseAttackLists,x
    clc
    rts
@notClosest:
    cmp #$0002
    bcs @farTarget
    lda #$0001
    jsr SetupRng_Range
    beq @otherMiddleList
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    clc
    adc a:setupWorkA
    tax
    lda f:Minotaur_NearAttackLists1,x
    clc
    rts
@otherMiddleList:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    clc
    adc a:setupWorkA
    tax
    lda f:Minotaur_NearAttackLists2,x
    clc
    rts
@farTarget:
    lda a:BossObject::targetSlot,x
    jsr SetupObj_TestAlignedWith
    bcs @tryRareList
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    clc
    adc a:setupWorkA
    tax
    lda f:Minotaur_AlignedAttackLists,x
    beq @tryRareList
    clc
    rts
@tryRareList:
    lda #$0010
    jsr SetupRng_Range
    bne @noAttack
    lda #$0002
    jsr SetupRng_Range
    bne @notRareA
    lda #.loword(Minotaur_AttackList11)
    clc
    rts
@notRareA:
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    bne @spawnParamSet
    lda #.loword(Minotaur_AttackList12)
    clc
    rts
@spawnParamSet:
    lda #.loword(Minotaur_AttackList27)
    clc
    rts
@noAttack:
    sec
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Minotaur deathRoutine: nothing.
Minotaur_OnDeath:
    rts

; Action end test (op $04, Minotaur_Action34): done at once for spawnParam 0; else after 60 frames, or from
; frame 24 on when the target is closer than 5 (SetupObj_GetTargetDistance16); re-aims each test from
; frame 24 (SetupObj_TargetNearestDir4 rewrites targetSlot / targetDir). In: X = self.
SetupObj_EndWhenNearOrTimeout:
    lda a:SetupObject::spawnParam,x
    beq @done
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @notDone
    cmp #$003C
    bcs @done
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0005
    bcs @notDone
@done:
    sec
    rts
@notDone:
    clc
    rts

; Op $10 routine (Minotaur_Action35): for spawnParam non-zero, paletteRowIds 13/14 = $1C/$1D and palette tasks
; fading rows 13 and 14 to them (16 steps). In: X = self.
SetupObj_FadeToGlowPalettes:
    lda a:SetupObject::spawnParam,x
    beq @done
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
@done:
    rts

; Action end test (op $04, Minotaur_Action35): done at once for spawnParam 0, else after 16 frames. In: X = self.
SetupObj_EndAfterGlow:
    lda a:SetupObject::spawnParam,x
    beq @done
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0010
    bcs @done
    rts
@done:
    sec
    rts

; Op $10 routine (Minotaur_Action33): paletteRowIds 13/14 = $1E/$1F and palette tasks fading rows 13 and 14,
; both to palette $1E (22 steps).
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

; SetupObj_StepWithSlide with A = 0 (action move routine, op $02 of Minotaur_ActionTail21).
SetupObj_StepWithSlideZero:
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    rts

; Handler of Tropicallo / Boreal Face (spawned from set-up scripts, Setup_Scripts): Y = offset of its piece
; list from setupPieceLists (setupCurPieces - $F800), then Tropicallo_States[state]. Several states move
; pieces 3 and 4 of the list (setupPieceLists+13..+20 + Y; piece n starts at byte 1 + 4n).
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
    .addr .loword(Tropicallo_SwingPiecesThenCast)
    .addr .loword(Tropicallo_PullPiecesBack)
    .addr .loword(Tropicallo_Reappear)
    .addr .loword(Tropicallo_Idle)
    .addr .loword(Tropicallo_WaitForPieces)
    .addr .loword(SetupObj_CheckDefeated)
    .addr .loword(SetupObj_DeathExplosions)
    .addr .loword(Tropicallo_FinishDeath)

; State 0: frame bank $C7, params+0/+10/+12/+14 cleared, sizeIndex 3, sprite script 0, centerYOffset -16 /
; height 16, attack entry $1C + spawnParam (Stub_Stats_LoadAttackRecord), state $0B (Tropicallo_Reappear).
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

; State 1: when the sprite script ends: state 2, sizeIndex 3, stateTimer, params+2 and actionTable cleared.
Tropicallo_WaitAppear:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @done
    .a16
    lda #$0002
    sta a:SetupObject::state,x
    lda #$0003
    sta a:SetupObject::sizeIndex,x
    stz a:SetupObject::stateTimer,x
    stz a:SetupObject::params+2,x
    stz a:SetupObject::actionTable,x
@done:
    clc
    rts

; Spawns a TropicalloBlink_Update object (object_3, flags $2000) carrying self's spawnParam, params+4 = self.
; No reference found (no static caller, its address is not in the bank $C2 data). In: X = self.
Tropicallo_SpawnBlink:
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

; State 2: after 12 frames: if params+2 is set, faces the nearest character (flip bits from the word table
; Tropicallo_FlipByDirection [dir 8]), sprite script $72, state 4; else state 3, params+10 = 0.
Tropicallo_Ready:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$000C
    bcc @done
    lda a:SetupObject::params+2,x
    beq @noFlag
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    asl a
    tax
    lda f:Tropicallo_FlipByDirection,x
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
    bra @done
@noFlag:
    lda #$0003
    sta a:SetupObject::state,x
    stz a:SetupObject::params+10,x
@done:
    clc
    rts

; State 3: Tropicallo (spawnParam 0) that has spawned two already: params+14 = 1, no spawn. Otherwise, when
; actor slot 4 is not active, allocates a Brambler (Brambler_Update, flags $1811, spot 0 of
; Tropicallo_BramblerSpots, targetSlot 0, hp 1, params+0 = self) and the same for slot 5 (flags $1911,
; spot 4, targetSlot 1); params+0 counts them. Then state 2, params+2 = 1. Original slip: after the
; first spawn X = 1, so the second spot is looked up with the byte at 7E:0043 as spawnParam.
Tropicallo_SpawnBramblers:
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    bne @trySpawn
    lda a:SetupObject::params,x
    .a16
    cmp #$0002
    bcc @trySpawn
    lda #$0001
    sta a:SetupObject::params+14,x
    bra @finish
@trySpawn:
    lda a:.loword(actors+$800+Actor::slotState)
    bit #$0001
    bne @trySlot5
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
@trySlot5:
    lda a:.loword(actors+$A00+Actor::slotState)
    bit #$0001
    bne @finish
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
@finish:
    ldx z:<setupCurObject
    lda #$0002
    sta a:SetupObject::state,x
    lda #$0001
    sta a:SetupObject::params+2,x
    stz a:SetupObject::stateTimer,x
    clc
    rts

; Brambler spot: setupScratch+0 / +2 = x, y at Tropicallo_BramblerSpots + spawnParam * 8 + A.
; In: A = 0 or 4, X = Tropicallo record (spawnParam). Out: X = setupCurObject.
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

; State 4: when the sprite script ends: y offsets of pieces 4 and 3 = $A0 / $D0 (also kept as 8.8 in
; params+4 / +6), speeds and stateTimer 0, state 5. In: Y = piece-list offset.
Tropicallo_StartThrow:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @done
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
@done:
    clc
    rts

; State 5: unless hit (Tropicallo_TestHit): moves pieces 3 and 4 out (Tropicallo_MovePiecesOut); at frame 6
; instead sets their y offsets to $DE / $C1, the tile low byte of piece 4 to $40, and state $0C
; (Tropicallo_Idle). In: Y = piece-list offset.
Tropicallo_ExtendPieces:
    ldx z:<setupCurObject
    jsr Tropicallo_TestHit
    bcs @done
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0006
    bne @movePieces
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
@movePieces:
    jsr Tropicallo_MovePiecesOut
@done:
    clc
    rts

; Moves pieces 4 and 3 out: their y offsets are kept as 8.8 in params+4 / +6 with speeds in xSpeed /
; ySpeed (accelerated by $02C0 / $0160 each call); the high bytes go to the pieces' y offset bytes.
; In: X = self, Y = piece-list offset.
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

; State 6: unless dead (Tropicallo_TestDead). On frame 3 loads attack $1C + spawnParam, params+8 = 0 and
; throws a shot (TropicalloShot_Update, flags $A801, at self, params+0 = self, targetSlot copied, sound $3D).
; When the sprite script ends: pieces 3 and 4 reset (y $DE / $C1, piece 4 tile byte $40) and state $0C;
; $0D instead when params+14 is 0 and the low byte of actionTable (reused as a flag, set by
; Tropicallo_PullPiecesBack) is non-zero. In: Y = piece-list offset.
Tropicallo_ReleaseShot:
    ldx z:<setupCurObject
    jsr Tropicallo_TestDead
    bcs @exit
    lda a:SetupObject::animDelay,x
    bne @checkRelease
    lda a:SetupObject::params+14,x
    beq @throwDone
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
@exit:
    clc
    rts
@throwDone:
    lda #$000C
    sta a:SetupObject::state,x
    sep #$20
    .a8
    lda a:SetupObject::actionTable,x
    beq @resetPieces
    inc a:SetupObject::state,x
@resetPieces:
    lda #$C1
    sta a:.loword(setupPieceLists+18),y
    lda #$DE
    sta a:.loword(setupPieceLists+14),y
    lda #$40
    sta a:.loword(setupPieceLists+19),y
    rep #$20
    .a16
@checkRelease:
    lda a:SetupObject::stateTimer,x
    cmp #$0003
    bne @done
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
    bcs @done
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
@done:
    clc
    rts

; State 7: moves pieces 4 and 3 down by 2 / 1 pixels a frame (y offsets grow) until piece 4's y offset
; is $D8 or more, then sprite script $73, state 8. In: Y = piece-list offset.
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
    bcc @done
    lda #$0008
    sta a:SetupObject::state,x
    lda #$0073
    jsr SetupObj_SetAnimation
@done:
    clc
    rts

; State 8: when the sprite script ends: state $0B (Tropicallo_Reappear), sizeIndex 0, stateTimer 0.
Tropicallo_EndThrow:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @done
    .a16
    lda #$000B
    sta a:SetupObject::state,x
    stz a:SetupObject::sizeIndex,x
    stz a:SetupObject::stateTimer,x
@done:
    clc
    rts

; State 9: unless dead, swings pieces 3 and 4 (Tropicallo_SwingPieces) for 24 frames; then
; Tropicallo_CastSpell, state $0C, and the x offsets of pieces 4 and 3 are put back from savedPiece4X /
; savedPiece3X (BossObject bytes $7A/$7B, saved by Tropicallo_Idle), piece 4 tile byte $40.
Tropicallo_SwingPiecesThenCast:
    ldx z:<setupCurObject
    jsr Tropicallo_TestDead
    bcs @done
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @circle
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
@circle:
    jsr Tropicallo_SwingPieces
@done:
    clc
    rts

; Picks a spell word from Tropicallo_SpellWords: entry 0-2 at random when the damage level
; (SetupObj_GetDamageLevel) is 2 or more, else 0-1 when the target has any status bit, else 1-2;
; prepares it (SetupObj_SetSpellTargets) and starts it (Stub_Spell_BeginCast; result 0: Stub_Spell_CastFar
; with X = self & $1FFF). In: X = self.
Tropicallo_CastSpell:
    jsr SetupObj_GetDamageLevel
    .a16
    cmp #$0002
    bcs @badlyHurt
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    adc #$E000
    tay
    lda a:Actor::status,y
    bne @targetHasStatus
    lda #$0001
    jsr SetupRng_Range
    inc a
    bra @pickSpell
@targetHasStatus:
    lda #$0001
    jsr SetupRng_Range
    bra @pickSpell
@badlyHurt:
    lda #$0002
    jsr SetupRng_Range
@pickSpell:
    asl a
    tax
    lda f:Tropicallo_SpellWords,x
    ldx z:<setupCurObject
    jsr SetupObj_SetSpellTargets
    jsl Stub_Spell_BeginCast
    and #$00FF
    bne @done
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@done:
    rts

Tropicallo_SpellWords:
    .word $030B, $011F, $011E

; Swings pieces 3 and 4 sideways: with angle a = params+4 (+$40 per call, 1024 steps), piece 3 x offset =
; 3 sin(a) - 8 and piece 4 x offset = -2 sin(a) - 20 (- 12 with SETUPOBJ_HFLIP); sin(a + $200) is used for
; the second, so the two move in opposite directions on a line, not on a circle. Every 4th frame piece 4's
; tile byte is set to $44 (the value Tropicallo_Idle already wrote). In: X = self, Y = piece-list offset.
Tropicallo_SwingPieces:
    .a16
    lda #$0014
    sta z:<(setupScratch+4)
    lda a:SetupObject::flags,x
    bit #$0040
    beq @calcCircle
    lda #$000C
    sta z:<(setupScratch+4)
@calcCircle:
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
    bne @flashEvery8
    sep #$20
    .a8
    lda #$44
    sta a:.loword(setupPieceLists+19),y
    rep #$20
    .a16
@flashEvery8:
    lda a:SetupObject::stateTimer,x
    and #$0007
    bne @done
    sep #$20
    .a8
    lda #$44
    sta a:.loword(setupPieceLists+19),y
    rep #$20
    .a16
@done:
    rts

; State $0A (knock-back): moves pieces 3 and 4 (Tropicallo_MovePiecesFast) until piece 4's y offset is $C2
; or more; then resets them (y $C1 / $DE, tile byte $40), state 7 and actionTable = 7 (flag read by
; Tropicallo_ReleaseShot), or state $0E (SetupObj_CheckDefeated) when dead. In: Y = piece-list offset.
Tropicallo_PullPiecesBack:
    ldx z:<setupCurObject
    lda a:.loword(setupPieceLists+17),y
    .a16
    cmp #$C200
    bcc @movePieces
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
    bpl @done
    lda #$000E
    sta a:SetupObject::state,x
@done:
    clc
    rts
@movePieces:
    jsr Tropicallo_MovePiecesFast
    clc
    rts

; As Tropicallo_MovePiecesOut with accelerations $0600 / $0400 (the knock-back's fall back).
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

; Carry set when self is dead; then branches into Tropicallo_StartKnockback (inside Tropicallo_TestHit).
; In: X = self, Y = piece-list offset.
Tropicallo_TestDead:
    lda a:Actor::status,x
    bmi Tropicallo_StartKnockback
    clc
    rts

; Carry set (knock-back started) on a hit (SetupObj_TakeHitReaction; SetupObj_TakeEntityOffsetHigh is
; called first and its carry ignored). In: Y = piece-list offset.
Tropicallo_TestHit:
    jsr SetupObj_TakeEntityOffsetHigh
    jsr SetupObj_TakeHitReaction
    bcc Tropicallo_TestHitDone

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

Tropicallo_TestHitDone:
    rts

; State $0B: after 24 frames reappears: state 1, sprite script $74, position = one of 12 spots of
; Tropicallo_ReappearSpots (16 entries of (x, y) per spawnParam) at random.
Tropicallo_Reappear:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bne @done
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
@done:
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

; State $0C: unless hit, when thinkDelay has passed: restarts thinkDelay, targetSlot = nearest character;
; for a non-zero spawnParam, a target distance (SetupObj_GetTargetDistance16) of 6 or more and a 1-in-3
; chance: state 9 (swing), params+4 = 0, the x offsets of pieces 4 and 3 saved in savedPiece4X /
; savedPiece3X, piece 4 tile byte $44; else state 6, sprite script $76 (throw).
Tropicallo_Idle:
    ldx z:<setupCurObject
    jsr Tropicallo_TestHit
    bcs @done
    lda a:SetupObject::frameCounter,x
    cmp a:BossObject::thinkDelay,x
    bcc @done
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::frameCounter,x
    stz a:SetupObject::stateTimer,x
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    lda a:SetupObject::spawnParam,x
    beq @startThrow
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    ldx z:<setupCurObject
    .a16
    cmp #$0006
    bcc @startThrow
    lda #$0002
    jsr SetupRng_Range
    bne @startThrow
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
@startThrow:
    ldx z:<setupCurObject
    lda #$0006
    sta a:SetupObject::state,x
    lda #$0076
    jsr SetupObj_SetAnimation
@done:
    clc
    rts

; State $0D: unless hit, state 7 when params+8 is set.
Tropicallo_WaitForPieces:
    ldx z:<setupCurObject
    jsr Tropicallo_TestHit
    bcs @done
    lda a:SetupObject::params+8,x
    beq @done
    .a16
    lda #$0007
    sta a:SetupObject::state,x
@done:
    clc
    rts

; State $10: SetupObj_DeathFade, then triggers defeatEvent and frees the record.
Tropicallo_FinishDeath:
    ldx z:<setupCurObject
    jsr SetupObj_DeathFade
    bcc @done
    ldx z:<setupCurObject
    lda a:SetupObject::defeatEvent,x
    jsr SetupObj_TriggerEvent
    sec
@done:
    rts

; Handler of a Brambler (spawned by Tropicallo): counts the parent's params+10 up every frame (Tropicallo_Ready
; clears it), Y = piece-list offset, Brambler_States[state].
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

; State 0: slotState 1, groundOffset 0, screenY = mapY, sprite script 0, sizeIndex 2, record word $92 = $3000,
; z and speeds 0, facing 1, Stats_InitActor $67, attack entry $1E, state 3.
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
    stz a:Actor::colorCycle2Delay,x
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

; State 1: counts the parent's params+12 up; when the sprite script ends: state 4, sizeIndex 2, segment
; count (params+2) and vine end (params+4 / +6) cleared, params+8 = address of piece 0's tile word
; (setupCurPieces + 3), vine direction params+10 = 6, params+12 = 0, targetSlot = nearest character,
; pendingHits = 0. In: Y = piece-list offset.
Brambler_StartVine:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @done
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
@done:
    clc
    rts

; State 2: counts the parent's params+12 up; when the sprite script ends: state 3, speeds 0, sprite script 0,
; sizeIndex 0.
Brambler_EndAttack:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @done
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    stz a:SetupObject::xSpeed,x
    stz a:SetupObject::ySpeed,x
    .a16
    lda #$0000
    jsr SetupObj_SetAnimation
    stz a:SetupObject::sizeIndex,x
@done:
    clc
    rts

; A = nearest character slot (SetupObj_FindNearestCharacter); X = setupCurObject.
Brambler_FindTarget:
    jsr SetupObj_FindNearestCharacter
    rts

; State 3: after 36 frames: sprite script $77, state 1.
Brambler_WaitEmerge:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0024
    bcc @waiting
    lda #$0001
    sta a:SetupObject::state,x
    lda #$0077
    jsr SetupObj_SetAnimation
    stz a:SetupObject::stateTimer,x
    clc
    rts
@waiting:
    clc
    rts

; State 4: counts the parent's params+12 up; unless hit (Brambler_TestHit), every 4 frames adds a vine
; segment (Brambler_AddVineSegment) up to 12; then weaponBoxSize = 0 and state 5.
Brambler_GrowVine:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    ldx z:<setupCurObject
    jsr Brambler_TestHit
    bcs @done
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0004
    bne @done
    lda a:SetupObject::params+2,x
    cmp #$000C
    bcs @vineFull
    stz a:SetupObject::stateTimer,x
    jsr Brambler_AddVineSegment
@done:
    clc
    rts
@vineFull:
    stz a:SetupObject::weaponBoxSize,x
    lda #$0005
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    clc
    rts

; State 5: counts the parent's params+12 up; unless hit, after 6 frames: state 6, params+8 = address of the
; last segment's tile word.
Brambler_HoldVine:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    ldx z:<setupCurObject
    jsr Brambler_TestHit
    bcs @done
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0006
    bne @done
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
@done:
    clc
    rts

; State 6: counts the parent's params+12 up; unless hit, every 4 frames removes the last segment (piece
; count - 1, the new last segment gets its straight tile from Brambler_StraightVineTiles unless its
; direction nibble is 2) and toggles piece 0's h-flip. With no segment left: sprite script $78 and
; state 2 when params+12 is set (after a hit, Brambler_WaitHitDisplay), else state 8.
Brambler_RetractVine:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    ldx z:<setupCurObject
    jsr Brambler_TestHit
    bcs @done
    lda a:SetupObject::params+2,x
    beq @vineGone
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0004
    bne @done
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
    beq @keepTile
    lsr a
    tax
    lda f:Brambler_StraightVineTiles,x
    sta a:$0000,y
@keepTile:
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
@done:
    clc
    rts
@vineGone:
    lda a:SetupObject::params+12,x
    beq @rest
    lda #$0078
    jsr SetupObj_SetAnimation
    lda #$0002
    sta a:SetupObject::state,x
    clc
    rts
@rest:
    lda #$0008
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    clc
    rts

; State 7: after the hit display (SetupObj_TestHitDisplayDone): state 6 with params+12 = 6, or state 9 when
; self is dead or the parent is in state $0F (SetupObj_DeathExplosions).
Brambler_WaitHitDisplay:
    ldx z:<setupCurObject
    jsr SetupObj_TestHitDisplayDone
    bcc @done
    .a16
    lda #$0006
    sta a:SetupObject::state,x
    sta a:SetupObject::params+12,x
    stz a:SetupObject::stateTimer,x
    jsr SetupObj_TestDead
    bcs @die
    lda a:SetupObject::params,x
    tax
    lda a:SetupObject::state,x
    cmp #$000F
    bne @done
@die:
    ldx z:<setupCurObject
    stz a:SetupObject::stateTimer,x
    lda #$0009
    sta a:SetupObject::state,x
@done:
    clc
    rts

; State 8: counts the parent's params+12 up; after 32 frames: new target, state 1. Original slip: X still
; holds the parent when Brambler_TestHit is called, so the hit test (and the hit reaction it takes) is
; the parent's.
Brambler_Rest:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    jsr Brambler_TestHit
    bcs @done
    .a16
    lda #$0020
    sta z:<setupScratch
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    cmp z:<setupScratch
    bcc @done
    jsr Brambler_FindTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    lda #$0001
    sta a:SetupObject::state,x
@done:
    clc
    rts

; State 9: for 7 frames writes the death tile Brambler_DeathTiles[stateTimer] (cell allocated with
; SetupObj_AllocateCellLow; word & $FE00 | $0A) into every piece's tile word; then slotState 0,
; combatEvents bit 7 cleared, carry set (free).
Brambler_Die:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0007
    bcs @finished
    asl a
    tax
    ldy z:<setupCurPieces
    lda a:$0000,y
    and #$00FF
    beq @done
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
@nextSegment:
    lda z:<(setupScratch+2)
    sta a:$0000,y
    tya
    clc
    adc #$0004
    tay
    inx
    cpx z:<setupScratch
    bcc @nextSegment
@done:
    clc
    rts
@finished:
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

; Carry set (state 7, stateTimer 0) on a hit (SetupObj_TakeHitReaction; SetupObj_TakeEntityOffsetHigh's
; carry is ignored) or when the parent (params+0) is in state $0F. In: X = self. Out: X = setupCurObject.
Brambler_TestHit:
    jsr SetupObj_TakeEntityOffsetHigh
    jsr SetupObj_TakeHitReaction
    bcs @hit
    lda a:SetupObject::params,x
    tax
    lda a:SetupObject::state,x
    .a16
    cmp #$000F
    bne @notHit
@hit:
    ldx z:<setupCurObject
    lda #$0007
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    sec
    rts
@notHit:
    ldx z:<setupCurObject
    clc
    rts

; Adds a vine segment piece toward the target (Brambler_BendLastSegment, Brambler_StepVineEnd,
; Brambler_AimVineSegment): piece count + 1, piece 0's h-flip toggled, the new piece's x, y and tile
; after the last one; the weapon box (2 x 2) is put on it; params+8 advanced by 4, params+2 + 1.
; In: X = self.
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

; Replaces the last segment's tile byte with its bent form (Brambler_BentVineTiles [direction nibble / 2])
; when there is a segment. In: Y = address of that tile word.
Brambler_BendLastSegment:
    lda a:SetupObject::params+2,x
    beq @done
    sep #$20
    .a8
    lda a:$0000,y
    and #$0F
    lsr a
    tax
    lda f:Brambler_BentVineTiles,x
    sta a:$0000,y
    rep #$20
    .a16
    ldx z:<setupCurObject
@done:
    rts

; Moves the vine end (params+4 / +6) by the (x, y) step Brambler_VineSteps / Brambler_VineSteps+2 [direction nibble
; of the last tile], negated per axis by the tile's h-flip / v-flip bits. In: Y = address of the tile word.
Brambler_StepVineEnd:
    lda a:$0000,y
    .a16
    and #$000F
    asl a
    tax
    lda f:Brambler_VineSteps,x
    sta z:<setupScratch
    lda f:Brambler_VineSteps+2,x
    sta z:<(setupScratch+2)
    lda a:$0000,y
    bit #$4000
    beq @noHflip
    lda z:<setupScratch
    eor #$FFFF
    inc a
    sta z:<setupScratch
@noHflip:
    lda a:$0000,y
    bit #$8000
    beq @addStep
    lda z:<(setupScratch+2)
    eor #$FFFF
    inc a
    sta z:<(setupScratch+2)
@addStep:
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

; Direction of the next segment, from the vine end to the target (Math_Direction8, Brambler_TurnToward), into
; params+10. Out: setupScratch = tile word (bytes from Brambler_VineTileByDirection / Brambler_VineAttrByDirection [direction],
; | $1C00), setupScratch+2 / +4 = the piece's x, y offset (Brambler_VinePieceOffsets / Brambler_VinePieceOffsets+2 [tile
; nibble], mirrored as -16 - offset by the flips, plus the vine end). In: X = self.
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
    lda f:Brambler_VineTileByDirection,x
    sta z:<setupScratch
    lda f:Brambler_VineAttrByDirection,x
    sta z:<(setupScratch+1)
    lda z:<setupScratch
    and #$0F
    asl a
    tax
    rep #$20
    .a16
    lda f:Brambler_VinePieceOffsets,x
    sta z:<(setupScratch+2)
    lda f:Brambler_VinePieceOffsets+2,x
    sta z:<(setupScratch+4)
    lda z:<setupScratch
    bit #$4000
    beq @noHflip
    lda #$FFF0
    sec
    sbc z:<(setupScratch+2)
    sta z:<(setupScratch+2)
@noHflip:
    lda z:<setupScratch
    bit #$8000
    beq @addVineEnd
    lda #$FFF0
    sec
    sbc z:<(setupScratch+4)
    sta z:<(setupScratch+4)
@addVineEnd:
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

; One step of the vine direction (params+10, 0-7) toward direction A, the shorter way round; at random
; when A is opposite. Out: A = the new direction (not stored), X = setupCurObject.
Brambler_TurnToward:
    ldx z:<setupCurObject
    sta z:<setupScratch
    lda a:SetupObject::params+10,x
    sta z:<(setupScratch+2)
    lda z:<setupScratch
    sec
    sbc z:<(setupScratch+2)
    beq @same
    bmi @negativeDiff
    .a16
    cmp #$0004
    beq @opposite
    bcc @compare
    lda z:<(setupScratch+2)
    clc
    adc #$0008
    sta z:<(setupScratch+2)
    bra @compare
@negativeDiff:
    cmp #$FFFC
    beq @opposite
    bcs @compare
    lda z:<setupScratch
    clc
    adc #$0008
    sta z:<setupScratch
@compare:
    lda z:<setupScratch
    sec
    sbc z:<(setupScratch+2)
    bmi @decDirection
    bra @incDirection
@same:
    lda a:SetupObject::params+10,x
    rts
@opposite:
    lda #$0001
    jsr SetupRng_Range
    beq @incDirection
@decDirection:
    ldx z:<setupCurObject
    lda a:SetupObject::params+10,x
    dec a
    and #$0007
    rts
@incDirection:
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

; State 0: z = $80, slotState 1, screenY = mapY, sprite script $75, actionHandler TropicalloShot_Bounce
; (object_3), speeds cleared, zSpeed $10, shadow size 1 (SetupObj_SpawnShadow), colour row 15 =
; palette $22 + 3 * the parent's spawnParam (Setup_SetPaletteRow). Carry clear.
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
