; object/projectiles.s
; C2:98DA-C2:A000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export ProjectileEffect_Update, ProjectileShot_Update, ProjectileColorCycle_Update
.export ProjectileAllEffect_Update, ProjectileFlash_Update, ProjectilePull_Update
.export ProjectileNoCellTiles_Update, ProjectileDrop_Update

; slotState 1, mapXSub / mapYSub / zSub / z 0, Actor::layerFlags = 1.
Projectile_InitRecord:
    .a16
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    stz a:SetupObject::mapXSub,x
    stz a:SetupObject::mapYSub,x
    stz a:SetupObject::zSub,x
    stz a:SetupObject::z,x
    sep #$20
    .a8
    lda #$01
    sta a:Actor::layerFlags,x
    rep #$20
    .a16
    rts

; Unless the target's status has any of $C568 or an effect runs on it, reaction $19 on the target.
Projectile_StartTargetReaction:
    ldy a:Projectile::target,x
    lda a:Actor::status,y
    .a16
    and #STATUS_IMMOBILE|STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_BARREL|STATUS_ENGULFED|STATUS_DEAD
    bne @done
    sep #$20
    .a8
    lda a:Actor::effectState,y
    bne @restoreM
    lda #$19
    sta a:Actor::reaction,y
@restoreM:
    rep #$20
    .a16
@done:
    rts

; Unless the target's status has any of $C568: status bit 0 (part of STATUS_FLINCH) set and
; flinchTimer $20: the target is held while the projectile shows.
Projectile_HoldTarget:
    ldy a:Projectile::target,x
    lda a:Actor::status,y
    .a16
    and #STATUS_IMMOBILE|STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_BARREL|STATUS_ENGULFED|STATUS_DEAD
    bne @done
    sep #$20
    .a8
    lda #$01
    ora a:Actor::status,y
    sta a:Actor::status,y
    lda #$20
    sta a:Actor::flinchTimer,y
    rep #$20
    .a16
@done:
    rts

; Clears status bit 0 of the target (Projectile_HoldTarget).
Projectile_ReleaseTarget:
    ldy a:Projectile::target,x
    sep #$20
    .a8
    lda #$FE
    and a:Actor::status,y
    sta a:Actor::status,y
    rep #$20
    .a16
    rts

; Action handler: stands on the target's xPos / yPos.
Projectile_StickToTarget:
    ldy a:Projectile::target,x
    lda a:Actor::xPos,y
    sta a:SetupObject::mapX,x
    lda a:Actor::yPos,y
    sta a:SetupObject::mapY,x
    rts

; Handler of kinds 0-2, 4-9, 16-20, 25, 26 (an effect shown on the target): frees self when the parent
; is dead, else ProjectileEffect_States[state].
ProjectileEffect_Update:
    ldy a:Projectile::parent,x
    lda a:Actor::status,y
    bmi Projectile_FreeOrphan
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ProjectileEffect_States),x)

; Handler of kinds 10-15: a shot that flies at the target (ProjectileShot_States).
ProjectileShot_Update:
    ldy a:Projectile::parent,x
    lda a:Actor::status,y
    bmi Projectile_FreeOrphan
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ProjectileShot_States),x)

; Handler of kind 27: an effect on the target with a rotating colour row.
; In: X = self. Frees itself (Projectile_FreeOrphan) when the parent's status has STATUS_DEAD;
; otherwise jumps to ProjectileColorCycle_States by state (X = state * 2 on the jump).
ProjectileColorCycle_Update:
    ldy a:Projectile::parent,x
    lda a:Actor::status,y
    bmi Projectile_FreeOrphan
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ProjectileColorCycle_States),x)

; Handler of kinds 21-24: an effect on one or all three characters at once.
ProjectileAllEffect_Update:
    ldy a:Projectile::parent,x
    lda a:Actor::status,y
    bmi Projectile_FreeOrphan
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ProjectileAllEffect_States),x)

; Handler of kind 3: an effect on the target with a flashing colour row.
ProjectileFlash_Update:
    ldy a:Projectile::parent,x
    lda a:Actor::status,y
    bmi Projectile_FreeOrphan
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ProjectileFlash_States),x)

; Handler of kind 28 (Doom's Wall): holds the target and pulls it beside the parent.
ProjectilePull_Update:
    ldy a:Projectile::parent,x
    lda a:Actor::status,y
    bmi Projectile_FreeOrphan
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ProjectilePull_States),x)

; Handler of kind 29: an effect on the target (start like Projectile_Start with SETUPOBJ_CELL_TILES cleared).
ProjectileNoCellTiles_Update:
    ldy a:Projectile::parent,x
    lda a:Actor::status,y
    bmi Projectile_FreeOrphan
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ProjectileNoCellTiles_States),x)

; Handler of kind 30 (Doom's Wall): an object that drops onto the target.
ProjectileDrop_Update:
    ldy a:Projectile::parent,x
    lda a:Actor::status,y
    bmi Projectile_FreeOrphan
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ProjectileDrop_States),x)

; The parent is dead: carry set (free).
Projectile_FreeOrphan:
    sec
    rts

ProjectileEffect_States:
    .addr .loword(Projectile_Start)
    .addr .loword(Projectile_WaitStartAnim)
    .addr .loword(Projectile_HoldUntilAnimEnd)

ProjectileShot_States:
    .addr .loword(Projectile_Start)
    .addr .loword(ProjectileShot_WaitStartAnim)
    .addr .loword(ProjectileShot_Fly)

ProjectileColorCycle_States:
    .addr .loword(Projectile_Start)
    .addr .loword(ProjectileColorCycle_Begin)
    .addr .loword(ProjectileColorCycle_Hold)

ProjectileAllEffect_States:
    .addr .loword(Projectile_Start)
    .addr .loword(ProjectileAllEffect_Begin)
    .addr .loword(ProjectileAllEffect_Hold)

ProjectileFlash_States:
    .addr .loword(Projectile_Start)
    .addr .loword(Projectile_WaitStartAnim)
    .addr .loword(Projectile_HoldAndFlash)

ProjectilePull_States:
    .addr .loword(ProjectilePull_Start)
    .addr .loword(ProjectilePull_Begin)
    .addr .loword(ProjectilePull_Pull)
    .addr .loword(ProjectilePull_WaitEnd)

ProjectileNoCellTiles_States:
    .addr .loword(ProjectileNoCellTiles_Start)
    .addr .loword(ProjectileNoCellTiles_Begin)
    .addr .loword(ProjectileNoCellTiles_Hold)

ProjectileDrop_States:
    .addr .loword(ProjectileDrop_Start)
    .addr .loword(ProjectileDrop_Fall)
    .addr .loword(ProjectileDrop_WaitEnd)

; State 0: Stub_BattleMsg_QueueAttackName with A = kind, sprite script = word [kind] at
; Projectile_StartAnims, start sound (Projectile_PlayStartSound), state 1, word $22 (Actor::screenY)
; = $07FF, Projectile_InitRecord. Carry clear.
Projectile_Start:
    ldx z:<setupCurObject
    lda a:Projectile::kind,x
    jsl Stub_BattleMsg_QueueAttackName
    ldx z:<setupCurObject
    lda a:Projectile::kind,x
    asl a
    tax
    lda f:Projectile_StartAnims,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    jsr Projectile_PlayStartSound
    inc a:SetupObject::state,x
    .a16
    lda #$07FF
    sta a:Actor::screenY,x
    jsr Projectile_InitRecord
    clc
    rts

; Plays the sound word [kind] at Projectile_StartSounds (X = $0F) if it is not 0. In: X = self;
; out: X = setupCurObject.
Projectile_PlayStartSound:
    lda a:Projectile::kind,x
    asl a
    tax
    lda f:Projectile_StartSounds,x
    beq @done
    .i16
    ldx #$000F
    jsr Setup_PlaySfx
@done:
    ldx z:<setupCurObject
    rts

; State 1: when the start animation ends: state 2, actionHandler = Projectile_StickToTarget, first target.
Projectile_WaitStartAnim:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @done
    inc a:SetupObject::state,x
    .a16
    lda #.loword(Projectile_StickToTarget)
    sta a:SetupObject::actionHandler,x
    jsr Projectile_StartOnTarget
@done:
    clc
    rts

; State 2: holds the target; when the animation ends registers the hit and goes on to the next target
; (carry from Projectile_NextTarget: set = free when no target is left).
Projectile_HoldUntilAnimEnd:
    ldx z:<setupCurObject
    jsr Projectile_HoldTarget
    lda a:SetupObject::animDelay,x
    bne @waiting
    jsr Projectile_RegisterHit
    jsr Projectile_NextTarget
    rts
@waiting:
    clc
    rts

; targetSlot + 1, stateTimer 0, Projectile_InitRecord, Projectile_ShowOnTarget.
Projectile_StartOnTarget:
    inc a:Projectile::targetSlot,x
    stz a:SetupObject::stateTimer,x
    jsr Projectile_InitRecord
    jsr Projectile_ShowOnTarget
    rts

; With targetSlot bit 2 (all characters) below 7: target = record of slot targetSlot & 3, targetSlot + 1,
; skipping characters that are inactive or dead; shows the effect there (carry clear). Else carry set (free).
Projectile_NextTarget:
    ldx z:<setupCurObject
    lda a:Projectile::targetSlot,x
    .a16
    bit #$0004
    beq @free
    cmp #$0007
    bcs @free
    and #$0003
    xba
    asl a
    clc
    adc #.loword(actors)
    sta a:Projectile::target,x
    inc a:Projectile::targetSlot,x
    tax
    lda a:Actor::slotState,x
    cmp #SLOT_ACTIVE
    bne Projectile_NextTarget
    lda a:Actor::status,x
    bmi Projectile_NextTarget
    ldx z:<setupCurObject
    stz a:SetupObject::stateTimer,x
    jsr Projectile_InitRecord
    jsr Projectile_ShowOnTarget
    clc
    rts
@free:
    sec
    rts

; Sprite script = word [kind] at Projectile_HitAnims, hit sound, stands on the target,
; flashColor = paletteId, reaction $19 on the target (Projectile_StartTargetReaction).
Projectile_ShowOnTarget:
    ldx z:<setupCurObject
    lda a:Projectile::kind,x
    asl a
    tax
    lda f:Projectile_HitAnims,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    jsr Projectile_PlayHitSound
    jsr Projectile_StickToTarget
    lda a:Projectile::paletteId,x
    sta a:Projectile::flashColor,x
    jsr Projectile_StartTargetReaction
    ldx z:<setupCurObject
    rts

; Plays the sound word [kind] at Projectile_HitSounds (X = $0F) if it is not 0. In: X = self;
; out: X = setupCurObject.
Projectile_PlayHitSound:
    lda a:Projectile::kind,x
    asl a
    tax
    lda f:Projectile_HitSounds,x
    beq @done
    .i16
    ldx #$000F
    jsr Setup_PlaySfx
@done:
    ldx z:<setupCurObject
    rts

; Shot state 1: when the start animation ends: state 2, Actor::layerFlags 0, aims (ProjectileShot_Aim).
ProjectileShot_WaitStartAnim:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @done
    inc a:SetupObject::state,x
    stz a:Actor::layerFlags,x
    jsr ProjectileShot_Aim
@done:
    clc
    rts

; Direction 0-15 = angle to the target / 16: sprite script, flip bits and speeds (x sub, x, y sub, y)
; from the ProjectileShot_Dir* tables; actionHandler = Projectile_Move; hit sound.
ProjectileShot_Aim:
    lda a:Projectile::targetSlot,x
    jsr SetupObj_GetAngleToTarget
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:<shotDirection
    asl a
    tax
    lda f:ProjectileShot_DirAnims,x
    sta z:<shotDirAnim
    lda f:ProjectileShot_DirFlips,x
    sta z:<shotDirFlips
    txa
    asl a
    asl a
    tax
    lda f:ProjectileShot_DirSpeeds,x
    sta z:<shotXSpeedSub
    lda f:ProjectileShot_DirSpeeds+2,x
    sta z:<shotXSpeed
    lda f:ProjectileShot_DirSpeeds+4,x
    sta z:<shotYSpeedSub
    lda f:ProjectileShot_DirSpeeds+6,x
    sta z:<shotYSpeed
    ldx z:<setupCurObject
    lda z:<shotXSpeedSub
    sta a:SetupObject::xSpeedSub,x
    lda z:<shotXSpeed
    sta a:SetupObject::xSpeed,x
    lda z:<shotYSpeedSub
    sta a:SetupObject::ySpeedSub,x
    lda z:<shotYSpeed
    sta a:SetupObject::ySpeed,x
    lda a:SetupObject::flags,x
    .a16
    and #$FFFF ^ (SETUPOBJ_HFLIP|SETUPOBJ_VFLIP)
    ora z:<shotDirFlips
    sta a:SetupObject::flags,x
    lda z:<shotDirAnim
    jsr SetupObj_SetAnimation
    lda #.loword(Projectile_Move)
    sta a:SetupObject::actionHandler,x
    stz a:SetupObject::stateTimer,x
    jsr Projectile_PlayHitSound
    rts

; Shot sprite script per direction 0-15 (word).
ProjectileShot_DirAnims:
    .word $0175, $0176, $0177, $0178, $0179, $0178, $0177, $0176
    .word $0175, $0176, $0177, $0178, $0179, $0178, $0177, $0176

; Shot flip bits per direction 0-15 (word, ORed into flags).
ProjectileShot_DirFlips:
    .word $0000, $0000, $0000, $0000, $0040, $0040, $0040, $0040
    .word $00C0, $00C0, $00C0, $00C0, $0080, $0080, $0080, $0080

; Shot speeds per direction 0-15: xSpeedSub, xSpeed, ySpeedSub, ySpeed (4 words).
ProjectileShot_DirSpeeds:
    .word $0000, $0003, $0000, $0000
    .word $991B, $0002, $8000, $0001
    .word $1F0E, $0002, $1F0E, $0002
    .word $8000, $0001, $991B, $0002
    .word $0000, $0000, $0000, $0003
    .word $8000, $FFFE, $991B, $0002
    .word $E0F2, $FFFD, $1F0E, $0002
    .word $66E5, $FFFD, $8000, $0001
    .word $0000, $FFFD, $0000, $0000
    .word $66E5, $FFFD, $8000, $FFFE
    .word $E0F2, $FFFD, $E0F2, $FFFD
    .word $8000, $FFFE, $66E5, $FFFD
    .word $0000, $0000, $0000, $FFFD
    .word $8000, $0001, $66E5, $FFFD
    .word $1F0E, $0002, $E0F2, $FFFD
    .word $991B, $0002, $8000, $FFFE

; Action handler (set by ProjectileShot_Aim): x, y += speeds (16.16: mapX.mapXSub += xSpeed.xSpeedSub, the
; same for y). In: X = self.
Projectile_Move:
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

; Shot state 2: carry set (free) when it hit a character (SetupObj_RegisterHitForParent) or after $24 frames.
ProjectileShot_Fly:
    ldx z:<setupCurObject
    jsr SetupObj_RegisterHitForParent
    bcs @done
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0024
@done:
    rts

; Kind 27 state 1: state 2, stateTimer 0, paletteTimer 0, word $22 (Actor::screenY) 0, actionHandler =
; Projectile_StickToTarget (the Projectile_RotateColors store before it is overwritten), first target
; (Projectile_StartOnTarget). Carry clear.
ProjectileColorCycle_Begin:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    .a16
    lda #.loword(Projectile_RotateColors)
    sta a:SetupObject::actionHandler,x
    stz a:Projectile::paletteTimer,x
    stz a:Actor::screenY,x
    lda #.loword(Projectile_StickToTarget)
    sta a:SetupObject::actionHandler,x
    jsr Projectile_StartOnTarget
    clc
    rts

; Kind 27 state 2: holds the target; after 12 frames registers the hit, actionHandler =
; Projectile_RotateColors, paletteTimer 0, next target (carry from Projectile_NextTarget; set = free).
ProjectileColorCycle_Hold:
    ldx z:<setupCurObject
    jsr Projectile_HoldTarget
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$000C
    bcc @done
    jsr Projectile_RegisterHit
    ldx z:<setupCurObject
    lda #.loword(Projectile_RotateColors)
    sta a:SetupObject::actionHandler,x
    stz a:Projectile::paletteTimer,x
    jsr Projectile_NextTarget
@done:
    rts

; Every other frame rotates colours 1-15 of sprite row 7 one place.
Projectile_RotateColors:
    inc a:Projectile::paletteTimer,x
    lda a:Projectile::paletteTimer,x
    .a16
    bit #$0001
    bne @done
    lda a:spritePaletteShadow+254
    sta z:<wrappedColour
    .i16
    ldx #$001C
@shiftColor:
    lda a:spritePaletteShadow+224,x
    sta a:spritePaletteShadow+226,x
    dex
    dex
    bne @shiftColor
    lda z:<wrappedColour
    sta a:spritePaletteShadow+226
@done:
    rts

; Kind 21-24 state 1: when the start animation ends: state 2, script 0, reaction on the target(s).
ProjectileAllEffect_Begin:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @done
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    .a16
    lda #$0000
    jsr SetupObj_SetAnimation
    jsr Projectile_StartReactionAll
@done:
    clc
    rts

; Projectile_StartTargetReaction on the target, or on all three characters when targetSlot bit 2 is set.
Projectile_StartReactionAll:
    lda a:Projectile::targetSlot,x
    .a16
    bit #$0004
    bne @allCharacters
    jsr Projectile_StartTargetReaction
    rts
@allCharacters:
    lda #.loword(actors)
    sta a:Projectile::target,x
    jsr Projectile_StartTargetReaction
    ldx z:<setupCurObject
    lda #.loword(actors+.sizeof(Actor))
    sta a:Projectile::target,x
    jsr Projectile_StartTargetReaction
    ldx z:<setupCurObject
    lda #.loword(actors+2*.sizeof(Actor))
    sta a:Projectile::target,x
    jsr Projectile_StartTargetReaction
    rts

; Projectile_HoldTarget on the target or all three characters.
Projectile_HoldAll:
    lda a:Projectile::targetSlot,x
    .a16
    bit #$0004
    bne @allCharacters
    jsr Projectile_HoldTarget
    rts
@allCharacters:
    lda #.loword(actors)
    sta a:Projectile::target,x
    jsr Projectile_HoldTarget
    ldx z:<setupCurObject
    lda #.loword(actors+.sizeof(Actor))
    sta a:Projectile::target,x
    jsr Projectile_HoldTarget
    ldx z:<setupCurObject
    lda #.loword(actors+2*.sizeof(Actor))
    sta a:Projectile::target,x
    jsr Projectile_HoldTarget
    rts

; Kind 21-24 state 2: holds; after 3 frames registers the hit on the target(s) and frees self.
ProjectileAllEffect_Hold:
    ldx z:<setupCurObject
    jsr Projectile_HoldAll
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0003
    bcc @done
    jsr Projectile_RegisterHitAll
    sec
@done:
    rts

; Projectile_RegisterHit on the target or all three characters.
Projectile_RegisterHitAll:
    lda a:Projectile::targetSlot,x
    .a16
    bit #$0004
    bne @allCharacters
    jsr Projectile_RegisterHit
    rts
@allCharacters:
    lda #.loword(actors)
    sta a:Projectile::target,x
    jsr Projectile_RegisterHit
    ldx z:<setupCurObject
    lda #.loword(actors+.sizeof(Actor))
    sta a:Projectile::target,x
    jsr Projectile_RegisterHit
    ldx z:<setupCurObject
    lda #.loword(actors+2*.sizeof(Actor))
    sta a:Projectile::target,x
    jsr Projectile_RegisterHit
    rts

; Kind 3 state 2: holds the target; colour row 15 = flashColor, stepping between paletteId - 1 and + 1;
; at the end of the animation registers the hit and goes on to the next target.
Projectile_HoldAndFlash:
    ldx z:<setupCurObject
    jsr Projectile_HoldTarget
    lda a:SetupObject::animDelay,x
    bne @flash
    jsr Projectile_RegisterHit
    jsr Projectile_NextTarget
    rts
@flash:
    lda a:Projectile::paletteId,x
    inc a
    inc a
    sta z:<flashColorLimit
    lda a:Projectile::flashColor,x
    inc a
    cmp z:<flashColorLimit
    bcc @storeColor
    lda a:Projectile::paletteId,x
    dec a
@storeColor:
    sta a:Projectile::flashColor,x
    .i16
    ldx #$000F
    jsr Setup_SetPaletteRow
    clc
    rts

; Kind 28 state 0: pullSide = parent's WallFace::shotSide, sprite script = word [kind] at
; Projectile_StartAnims, start sound, state 1, word $22 (Actor::screenY) = $07FF,
; SETUPOBJ_CELL_TILES cleared, Projectile_InitRecord. Carry clear.
ProjectilePull_Start:
    ldx z:<setupCurObject
    ldy a:Projectile::parent,x
    lda a:WallFace::shotSide,y
    sta a:Projectile::pullSide,x
    lda a:Projectile::kind,x
    asl a
    tax
    lda f:Projectile_StartAnims,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    jsr Projectile_PlayStartSound
    inc a:SetupObject::state,x
    .a16
    lda #$07FF
    sta a:Actor::screenY,x
    lda a:SetupObject::flags,x
    and #$FFFF ^ SETUPOBJ_CELL_TILES
    sta a:SetupObject::flags,x
    jsr Projectile_InitRecord
    clc
    rts

; Kind 28 state 1: state 2, sticks to the target, first target.
ProjectilePull_Begin:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    stz a:Projectile::paletteTimer,x
    stz a:Actor::screenY,x
    .a16
    lda #.loword(Projectile_StickToTarget)
    sta a:SetupObject::actionHandler,x
    jsr Projectile_StartOnTarget
    clc
    rts

; Kind 28 state 2: holds the target and steps it toward the pull point (ProjectilePull_StepTarget). Releases
; after 60 frames, or once target y < parent y + $28, or target x < parent x - $50 (pullSide 0) /
; x >= parent x + $50 (pullSide set): script $124, state 3, reaction $24 (Projectile_StartReleaseReaction).
; Carry clear.
ProjectilePull_Pull:
    ldx z:<setupCurObject
    jsr Projectile_HoldTarget
    jsr ProjectilePull_StepTarget
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$003C
    bcs @release
    lda a:Projectile::pullSide,x
    bne @rightSide
    ldy a:Projectile::target,x
    lda a:Projectile::parent,x
    tax
    lda a:Actor::yPos,y
    sec
    sbc #$0028
    cmp a:SetupObject::mapY,x
    bcc @release
    lda a:Actor::xPos,y
    clc
    adc #$0050
    cmp a:SetupObject::mapX,x
    bcc @release
    bra @done
@rightSide:
    ldy a:Projectile::target,x
    lda a:Projectile::parent,x
    tax
    lda a:Actor::yPos,y
    sec
    sbc #$0028
    cmp a:SetupObject::mapY,x
    bcc @release
    lda a:Actor::xPos,y
    sec
    sbc #$0050
    cmp a:SetupObject::mapX,x
    bcc @done
@release:
    ldx z:<setupCurObject
    lda #$0124
    jsr SetupObj_SetAnimation
    inc a:SetupObject::state,x
    jsr Projectile_StartReleaseReaction
@done:
    clc
    rts

; Kind 28 state 3: when the animation ends registers the hit and frees self; else keeps holding.
ProjectilePull_WaitEnd:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @hold
    jsr Projectile_RegisterHit
    sec
    rts
@hold:
    jsr Projectile_HoldTarget
    clc
    rts

; Unless the target's status has any of $C568 or an effect runs on it, reaction $24 on the target.
Projectile_StartReleaseReaction:
    ldy a:Projectile::target,x
    lda a:Actor::status,y
    .a16
    and #STATUS_IMMOBILE|STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_BARREL|STATUS_ENGULFED|STATUS_DEAD
    bne @done
    sep #$20
    .a8
    lda a:Actor::effectState,y
    bne @restoreM
    lda #$24
    sta a:Actor::reaction,y
@restoreM:
    rep #$20
    .a16
@done:
    rts

; Moves the target a step (Math_UnitVector result * 4) toward the parent's x -/+ $50 (pullSide), y + $28.
ProjectilePull_StepTarget:
    ldx z:<setupCurObject
    ldy a:Projectile::target,x
    lda a:Actor::xPos,y
    sta z:<vecFromX
    lda a:Actor::yPos,y
    sta z:<vecFromY
    lda a:Projectile::pullSide,x
    bne @rightSide
    ldy a:Projectile::parent,x
    lda a:SetupObject::mapX,y
    sec
    .a16
    sbc #$0050
    sta z:<vecToX
    lda a:SetupObject::mapY,y
    clc
    adc #$0028
    sta z:<vecToY
    bra @step
@rightSide:
    ldy a:Projectile::parent,x
    lda a:SetupObject::mapX,y
    clc
    adc #$0050
    sta z:<vecToX
    lda a:SetupObject::mapY,y
    clc
    adc #$0028
    sta z:<vecToY
@step:
    jsr Math_UnitVector
    asl z:<unitX
    rol z:<(unitX+2)
    asl z:<unitX
    rol z:<(unitX+2)
    asl z:<unitY
    rol z:<(unitY+2)
    asl z:<unitY
    rol z:<(unitY+2)
    ldx z:<setupCurObject
    ldy a:Projectile::target,x
    lda z:<(unitX+2)
    clc
    adc a:Actor::xPos,y
    sta a:Actor::xPos,y
    lda z:<(unitY+2)
    clc
    adc a:Actor::yPos,y
    sta a:Actor::yPos,y
    rts

; Kind 29 state 0: like Projectile_Start with SETUPOBJ_CELL_TILES cleared.
ProjectileNoCellTiles_Start:
    ldx z:<setupCurObject
    lda a:Projectile::kind,x
    jsl Stub_BattleMsg_QueueAttackName
    ldx z:<setupCurObject
    lda a:Projectile::kind,x
    asl a
    tax
    lda f:Projectile_StartAnims,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    jsr Projectile_PlayStartSound
    inc a:SetupObject::state,x
    .a16
    lda #$07FF
    sta a:Actor::screenY,x
    lda a:SetupObject::flags,x
    and #$FFFF ^ SETUPOBJ_CELL_TILES
    sta a:SetupObject::flags,x
    jsr Projectile_InitRecord
    clc
    rts

; Kind 29 state 1: state 2, sticks to the target, first target.
ProjectileNoCellTiles_Begin:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    stz a:Projectile::paletteTimer,x
    stz a:Actor::screenY,x
    .a16
    lda #.loword(Projectile_StickToTarget)
    sta a:SetupObject::actionHandler,x
    jsr Projectile_StartOnTarget
    clc
    rts

; Kind 29 state 2: holds; at the end of the animation registers the hit and goes on to the next target.
ProjectileNoCellTiles_Hold:
    ldx z:<setupCurObject
    jsr Projectile_HoldTarget
    lda a:SetupObject::animDelay,x
    bne @done
    jsr Projectile_RegisterHit
    ldx z:<setupCurObject
    stz a:Projectile::paletteTimer,x
    jsr Projectile_NextTarget
@done:
    rts

; Kind 30 state 0: Stub_BattleMsg_QueueAttackName with A = kind, script $126, state 1, z $200, word $22
; (Actor::screenY) = $07FF, SETUPOBJ_CELL_TILES cleared, drawFlags = SETUPOBJ_DRAW_GRAVITY, slotState 1,
; Actor::layerFlags 1, hit sound, animation command $8B00. Carry clear.
ProjectileDrop_Start:
    ldx z:<setupCurObject
    lda a:Projectile::kind,x
    jsl Stub_BattleMsg_QueueAttackName
    ldx z:<setupCurObject
    .a16
    lda #$0126
    jsr SetupObj_SetAnimation
    inc a:SetupObject::state,x
    lda #$0200
    sta a:SetupObject::z,x
    lda #$07FF
    sta a:Actor::screenY,x
    lda a:SetupObject::flags,x
    and #$FFFF ^ SETUPOBJ_CELL_TILES
    sta a:SetupObject::flags,x
    lda #SETUPOBJ_DRAW_GRAVITY
    sta a:SetupObject::drawFlags,x
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    sep #$20
    .a8
    lda #$01
    sta a:Actor::layerFlags,x
    rep #$20
    .a16
    jsr Projectile_PlayHitSound
    lda #$8B00
    jsr Setup_RunAnimCommand
    clc
    rts

; Kind 30 state 1: falls; at z 0 script $127, state 2; reaction and hold on the target, sticks to it.
ProjectileDrop_Fall:
    ldx z:<setupCurObject
    lda a:SetupObject::z,x
    bne @holdTarget
    inc a:SetupObject::state,x
    .a16
    lda #$0127
    jsr SetupObj_SetAnimation
@holdTarget:
    jsr Projectile_StartTargetReaction
    jsr Projectile_HoldTarget
    jsr Projectile_StickToTarget
    clc
    rts

; Kind 30 state 2: at the end of the animation registers the hit, animation command $8A00, frees self.
ProjectileDrop_WaitEnd:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @hold
    jsr Projectile_RegisterHit
    .a16
    lda #$8A00
    jsr Setup_RunAnimCommand
    sec
    rts
@hold:
    jsr Projectile_StartTargetReaction
    jsr Projectile_HoldTarget
    jsr Projectile_StickToTarget
    clc
    rts

; Releases the target and records the hit: the parent's bit (SetupObj_BitMasks by parent record) into the
; target's pendingHits and the target's bit into self's struckMask. M = 8 inside.
Projectile_RegisterHit:
    jsr Projectile_ReleaseTarget
    ldy a:Projectile::target,x
    lda a:Projectile::parent,x
    sec
    .a16
    sbc #.loword(actors+3*.sizeof(Actor))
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
    lda a:Projectile::target,x
    sec
    sbc #.loword(actors)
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
    rts
    ; Repeats the last three instructions of the routine (sta struckMask,y / rep #$20 / rts); unreached.
@unreachedTail:
    sta a:Actor::struckMask,y
    rep #$20
    rts
    .byte $FF, $00
