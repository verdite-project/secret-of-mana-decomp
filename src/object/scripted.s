; object/scripted.s
; C2:3372-C2:3ADB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export ScriptedObj_SetThinkDelay, SetupObj_SpawnShadow, SetupObj_SpawnProjectile
.export SetupObj_SpawnFromRecord, SetupObj_TestDead, SetupObj_TestHitDisplayDone
.export SetupObj_TestEntityOffsetHigh, SetupObj_MoveWithCollision
.export SetupObj_MoveSubpixelWithCollision, SetupObj_TestLanded, Setup_RunAnimCommand
.export SetupObj_SetSpellTargets, SetupObj_TargetNearestDir8, SetupObj_TargetNearestDir4
.export SetupObj_TestAlignedWith, SetupObj_StartDeathEffects

; thinkDelay = (100 - agility) / 2 (Actor::agility of self). In: X = self.
ScriptedObj_SetThinkDelay:
    lda a:Actor::agility,x
    .a16
    and #$00FF
    sta z:<selfAgility
    lda #$0064
    sec
    sbc z:<selfAgility
    lsr a
    sta a:BossObject::thinkDelay,x
    rts

; Spawns the shadow of self: shadowSize = sizeIndex = A, allocates a SetupShadow_Update record (flags =
; self's flags & 7 | $2800) placed at self, params+0 = setupCurObject. In: A = shadow size, X = self
; (= setupCurObject). Out: X = shadow record, A = self. A failed allocation is not tested.
SetupObj_SpawnShadow:
    sta a:SetupObject::shadowSize,x
    sta a:SetupObject::sizeIndex,x
    sta z:<newShadowSize
    lda a:SetupObject::mapX,x
    sta z:<shadowX
    lda a:SetupObject::mapY,x
    sta z:<shadowY
    lda a:SetupObject::flags,x
    .a16
    and #SETUPOBJ_CAMERA_MASK|SETUPOBJ_MODE7
    ora #SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT
    tay
    .i16
    ldx #.loword(SetupShadow_Update)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:SetupObject::params,x
    lda z:<newShadowSize
    sta a:SetupObject::shadowSize,x
    lda z:<shadowX
    sta a:SetupObject::mapX,x
    lda z:<shadowY
    sta a:SetupObject::mapY,x
    lda z:<setupCurObject
    rts

; Spawns a projectile of kind A at self + (dx, dy) toward the character Y.
; In: A = kind, Y = target slot in bits 0-1 (bit 2, kept in Projectile::targetSlot, makes the effect
; go to every character in turn or to all three), X = self, shotX / shotY = dx, dy (dy is also raised
; by z / 2). Handler = word Projectile_HandlersByKind[kind], flags = self's flags & 3 | $AA20; Projectile::parent = self,
; target = target actor record, targetSlot = Y, kind = A, paletteId = word Projectile_PaletteIds[kind] (struct
; Projectile, object); loads the kind's graphics set (Setup_UnpackSetListToRam) and the palette into
; colour row 15. Out: carry set either way (from SetupObj_Allocate when no record was free, else from
; Setup_CopyPaletteRow's last cpy); X is not the projectile on exit (CopyPaletteRow leaves X = paletteId * 2).
SetupObj_SpawnProjectile:
    sta z:<shotKind
    sty z:<shotTargetSlot
    lda a:SetupObject::mapX,x
    clc
    adc z:<shotX
    sta z:<shotX
    lda a:SetupObject::z,x
    lsr a
    sta z:<shotParent
    lda a:SetupObject::mapY,x
    clc
    adc z:<shotY
    sec
    sbc z:<shotParent
    sta z:<shotY
    stx z:<shotParent
    tya
    .a16
    and #$0003
    xba
    asl a
    clc
    adc #.loword(actors)
    sta z:<shotTarget
    lda a:SetupObject::flags,x
    and #SETUPOBJ_CAMERA_MASK
    ora #SETUPOBJ_FIXED_SCREEN_Y|SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT|SETUPOBJ_CELL_TILES|$200
    tay
    lda z:<shotKind
    asl a
    tax
    lda f:Projectile_HandlersByKind,x
    tax
    jsr SetupObj_Allocate
    bcs @done
    lda z:<shotUnusedRead
    lda z:<shotX
    sta a:SetupObject::mapX,x
    lda z:<shotY
    sta a:SetupObject::mapY,x
    lda z:<shotParent
    sta a:Projectile::parent,x
    lda z:<shotTarget
    sta a:Projectile::target,x
    lda z:<shotTargetSlot
    sta a:Projectile::targetSlot,x
    lda z:<shotKind
    sta a:Projectile::kind,x
    phx
    jsr Setup_UnpackSetListToRam
    lda z:<shotKind
    asl a
    tax
    lda f:Projectile_PaletteIds,x
    plx
    sta a:Projectile::paletteId,x
    .i16
    ldx #$000F
    jsr Setup_CopyPaletteRow
@done:
    rts

; Spawns a scripted object from record A of ScriptedObj_Records (13 words in bank $C2; set-up opcode
; spawn_main_record): word 0 = allocation flags, handler ScriptedObj_Update; then drawFlags,
; initRoutine, idleRoutine, decideRoutine, hitRoutine, startList, hitList, actionTable, shadowSize,
; deathRoutine, centerYOffset (Actor::height = its negation), extraStates. Out: X = record.
; A failed allocation is not tested.
SetupObj_SpawnFromRecord:
    asl a
    tax
    .a16
    lda #$C200
    sta z:<(setupCallVector+1)
    lda f:ScriptedObj_Records,x
    sta z:<setupCallVector
    .i16
    ldy #$0000
    lda [<setupCallVector],y
    iny
    iny
    phy
    tay
    ldx #.loword(ScriptedObj_Update)
    jsr SetupObj_Allocate
    ply
    lda [<setupCallVector],y
    sta a:SetupObject::drawFlags,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:BossObject::initRoutine,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:BossObject::idleRoutine,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:BossObject::decideRoutine,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:BossObject::hitRoutine,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:BossObject::startList,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:BossObject::hitList,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:SetupObject::actionTable,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:SetupObject::shadowSize,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:SetupObject::deathRoutine,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:SetupObject::centerYOffset,x
    eor z:<setupAllOnes
    inc a
    sta a:Actor::height,x
    iny
    iny
    lda [<setupCallVector],y
    sta a:BossObject::extraStates,x
    iny
    iny
    rts

; Carry set when the object X is dead (Actor::status bit 15).
SetupObj_TestDead:
    lda a:Actor::status,x
    bmi @isDead
    clc
    rts
@isDead:
    sec
    rts

; Carry clear while a hit display is due: stateTimer < 60 and (an HP change is pending or the damage
; number effect (effectState $40) runs); carry set otherwise. In: X = self. Also an action-script end
; test (op $04) of many bosses' hit-reaction actions (Mantis_Action03, Kilroy_Action22, ...).
SetupObj_TestHitDisplayDone:
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$003C
    bcs @done
    lda a:Actor::hpChangeKind,x
    and #$00FF
    bne @displayDue
    lda a:Actor::effectState,x
    and #$00FF
    cmp #EFFECT_NUMBER
    beq @displayDue
@done:
    sec
    rts
@displayDue:
    clc
    rts

; Handler of the scripted objects (records from SetupObj_SpawnFromRecord): states 0-3 run action lists
; (ScriptedObj_States); states 4 and up jump through extraStates[state - 4] (bank $C2, via
; setupCallVector) when extraStates is set, else to the death states. In: X = self.
; Format: docs/formats/action-scripts.md.
ScriptedObj_Update:
    lda a:SetupObject::state,x
    .a16
    cmp #SCRIPTEDOBJ_CHECK_DEFEATED
    bcc @ownStates
    lda a:BossObject::extraStates,x
    beq @ownStates
    sta z:<setupCallVector
    lda #$00C2
    sta z:<setupCallVectorBank
    lda a:SetupObject::state,x
    sec
    sbc #$0004
    asl a
    tay
    lda [<setupCallVector],y
    sta z:<setupCallVector
    jmp (setupCallVector)
@ownStates:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(ScriptedObj_States),x)

; States of a scripted object: 0 start, 1 choose a list, 2 next action, 3 perform it, 4-6 death
; (SetupObj_CheckDefeated, SetupObj_DeathExplosions, SetupObj_DeathFadeWithCall).
ScriptedObj_States:
    .addr .loword(ScriptedObj_Start)
    .addr .loword(ScriptedObj_ChooseList)
    .addr .loword(ScriptedObj_RunNextAction)
    .addr .loword(ScriptedObj_PerformAction)
    .addr .loword(SetupObj_CheckDefeated)
    .addr .loword(SetupObj_DeathExplosions)
    .addr .loword(SetupObj_DeathFadeWithCall)

; State 0: thinkDelay, frameCounter = 0, currentAction = $FF, shadow (shadowSize), initRoutine;
; actionList = startList, castPending / actionDuration / actionStepRoutine / actionEndTest cleared,
; listKind = ACTION_LIST_IDLE, state 2; tail-jumps to ScriptedObj_RunNextAction.
ScriptedObj_Start:
    ldx z:<setupCurObject
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::frameCounter,x
    .a16
    lda #$00FF
    sta a:BossObject::currentAction,x
    lda a:SetupObject::shadowSize,x
    beq @noShadow
    jsr SetupObj_SpawnShadow
@noShadow:
    jsr ScriptedObj_CallInitRoutine
    ldx z:<setupCurObject
    lda a:BossObject::startList,x
    sta a:BossObject::actionList,x
    stz a:BossObject::actionListPos,x
    lda #SCRIPTEDOBJ_RUN_NEXT_ACTION
    sta a:SetupObject::state,x
    stz a:BossObject::castPending,x
    stz a:BossObject::actionDuration,x
    stz a:BossObject::actionStepRoutine,x
    stz a:BossObject::actionEndTest,x
    lda #ACTION_LIST_IDLE
    sta a:BossObject::listKind,x
    jmp ScriptedObj_RunNextAction

; State 1: actionList = ScriptedObj_PickList, position 0, state 2; falls into ScriptedObj_RunNextAction.
ScriptedObj_ChooseList:
    ldx z:<setupCurObject
    jsr ScriptedObj_PickList
    ldx z:<setupCurObject
    sta a:BossObject::actionList,x
    stz a:BossObject::actionListPos,x
    inc a:SetupObject::state,x

; State 2: reads the next action number of actionList (bank $C2). $FF: back to state 1 (new list).
; Else ScriptedObj_RunAction, stateTimer = 0, state 3; runs on into ScriptedObj_PerformAction.
ScriptedObj_RunNextAction:
    ldx z:<setupCurObject
    .a16
    lda #$C200
    sta z:<(setupScriptPtr+1)
    lda a:BossObject::actionList,x
    sta z:<setupScriptPtr
    ldy a:BossObject::actionListPos,x
    lda [<setupScriptPtr],y
    and #$00FF
    cmp #ACTION_LIST_END
    beq @listEnded
    iny
    sty z:<actionListNext
    jsr ScriptedObj_RunAction
    lda z:<actionListNext
    sta a:BossObject::actionListPos,x
    stz a:SetupObject::stateTimer,x
    inc a:SetupObject::state,x
    jmp ScriptedObj_PerformAction
@listEnded:
    dec a:SetupObject::state,x
    jmp ScriptedObj_ChooseList

; State 3: calls actionStepRoutine (if set), then ScriptedObj_TestActionDone; when the action is done,
; requests the spell cast if castPending was set and goes back to state 2. Carry clear (keep the record).
ScriptedObj_PerformAction:
    ldx z:<setupCurObject
    lda a:BossObject::actionStepRoutine,x
    beq @testDone
    jsr ScriptedObj_CallRoutine
@testDone:
    ldx z:<setupCurObject
    jsr ScriptedObj_TestActionDone
    bcc @done
    ldx z:<setupCurObject
    lda a:BossObject::castPending,x
    beq @noCast
    jsr ScriptedObj_RequestCast
    ldx z:<setupCurObject
    stz a:BossObject::castPending,x
@noCast:
    dec a:SetupObject::state,x
@done:
    clc
    rts

; setupPendingCaster = self (setupCurObject): Setup_UpdateObjects then casts self's prepared spell.
ScriptedObj_RequestCast:
    lda z:<setupCurObject
    sta a:setupPendingCaster
    rts

; Calls initRoutine through setupCallVector if it is set (the routine returns with RTS).
ScriptedObj_CallInitRoutine:
    ldx z:<setupCurObject
    lda a:BossObject::initRoutine,x
    beq @done
    sta z:<setupCallVector
    jmp (setupCallVector)
@done:
    rts

; Chooses the next action list. In: X = self. listKind HIT and dead: state 4, drops its return address and
; jumps to SetupObj_CheckDefeated (which then returns to ScriptedObj_ChooseList's caller). After an attack
; list (listKind 0): restarts thinkDelay and frameCounter. When frameCounter has reached thinkDelay:
; decideRoutine; carry clear = A is its list (listKind ATTACK). Otherwise listKind IDLE and tail-jump to
; idleRoutine, which returns the list. Out: A = list address (0 when idleRoutine is 0).
ScriptedObj_PickList:
    lda a:BossObject::listKind,x
    .a16
    cmp #ACTION_LIST_HIT
    bne @notDying
    jsr SetupObj_TestDead
    bcc @notDying
    lda #SCRIPTEDOBJ_CHECK_DEFEATED
    sta a:SetupObject::state,x
    pla
    jmp SetupObj_CheckDefeated
@notDying:
    ldx z:<setupCurObject
    lda a:BossObject::listKind,x
    bne @checkThinkDelay
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::frameCounter,x
@checkThinkDelay:
    lda a:SetupObject::frameCounter,x
    cmp a:BossObject::thinkDelay,x
    bcc @idleList
    stz a:BossObject::listKind,x
    jsr ScriptedObj_CallDecideRoutine
    bcc @haveList
    ldx z:<setupCurObject
@idleList:
    lda #ACTION_LIST_IDLE
    sta a:BossObject::listKind,x
    jmp @callIdleRoutine
@haveList:
    rts
@callIdleRoutine:
    lda a:BossObject::idleRoutine,x
    beq @noIdleRoutine
    sta z:<setupCallVector
    jmp (setupCallVector)
@noIdleRoutine:
    rts

; Calls decideRoutine through setupCallVector; returns at once (carry unchanged) if it is 0.
ScriptedObj_CallDecideRoutine:
    lda a:BossObject::decideRoutine,x
    beq @done
    sta z:<setupCallVector
    jmp (setupCallVector)
@done:
    rts

; Calls hitRoutine through setupCallVector; returns at once if it is 0. Unreferenced.
ScriptedObj_CallHitRoutine:
    lda a:BossObject::hitRoutine,x
    beq @done
    sta z:<setupCallVector
    jmp (setupCallVector)
@done:
    rts

; Carry set when the running action is over. In: X = self. actionEndTest (if set) is called first: carry
; set ends the action; with carry clear the other checks still run, except the two time-outs below. A
; hit (SetupObj_TakeHitReaction) during an idle list, or a fatal one during an attack list, starts the
; hit list (hitRoutine's list or hitList, listKind HIT, thinkDelay = 0; carry set); death during a hit
; list sets state 4 (carry clear). actionDuration frames (stateTimer) end the action. Without an end
; test: an idle or hit list's action ends once frameCounter >= thinkDelay (unless actionFlags bit 0),
; otherwise, with no actionDuration, when the sprite script ends (animDelay = 0).
ScriptedObj_TestActionDone:
    lda a:BossObject::actionEndTest,x
    beq @noEndTest
    jsr ScriptedObj_CallRoutine
    bcc @noEndTest
    rts
@noEndTest:
    lda a:BossObject::listKind,x
    .a16
    cmp #ACTION_LIST_HIT
    beq @dying
    jsr SetupObj_TakeHitReaction
    bcc @notHit
    lda a:BossObject::listKind,x
    bne @startHitReaction
    jsr SetupObj_TestDead
    bcc @notHit
@startHitReaction:
    lda #ACTION_LIST_HIT
    sta a:BossObject::listKind,x
    stz a:BossObject::thinkDelay,x
    lda a:BossObject::hitRoutine,x
    beq @useHitList
    jsr ScriptedObj_CallRoutine
    ldx z:<setupCurObject
    bra @setList
@useHitList:
    lda a:BossObject::hitList,x
@setList:
    sta a:BossObject::actionList,x
    stz a:BossObject::actionListPos,x
    sec
    rts
@dying:
    jsr SetupObj_TestDead
    bcc @notHit
    lda #SCRIPTEDOBJ_CHECK_DEFEATED
    sta a:SetupObject::state,x
    clc
    rts
@notHit:
    lda a:BossObject::actionDuration,x
    beq @durationNotReached
    lda a:SetupObject::stateTimer,x
    cmp a:BossObject::actionDuration,x
    bcc @durationNotReached
    rts
@durationNotReached:
    lda a:BossObject::actionEndTest,x
    bne @notDone
    lda a:BossObject::listKind,x
    beq @waitAnimation
    lda a:BossObject::actionFlags,x
    bit #$0001
    bne @waitAnimation
    lda a:SetupObject::frameCounter,x
    cmp a:BossObject::thinkDelay,x
    bcc @waitAnimation
    rts
@waitAnimation:
    lda a:BossObject::actionDuration,x
    bne @notDone
    lda a:SetupObject::animDelay,x
    bne @notDone
    sec
    rts
@notDone:
    clc
    rts

; Calls the routine at address A in bank $C2 (stores it in setupScriptPtr and jumps through it); it returns with RTS.
ScriptedObj_CallRoutine:
    sta z:<setupScriptPtr
    jmp (setupScriptPtr)

; Action end test (op $04 of the action script Minotaur_ActionTail1C): carry = SetupObj_TakeEntityOffsetHigh.
SetupObj_TestEntityOffsetHigh:
    jsr SetupObj_TakeEntityOffsetHigh
    rts

; Moves self by xSpeed / ySpeed (whole pixels): each axis is undone and nudged
; (SetupObj_NudgeVertical / Horizontal) when map or character collision blocks it. In: X = self.
; Also an action move routine (op $02) of many bosses' actions.
SetupObj_MoveWithCollision:
    lda a:SetupObject::mapX,x
    clc
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @undoX
    jsr SetupObj_TestCharacterCollision
    bcc @moveY
@undoX:
    lda a:SetupObject::mapX,x
    sec
    sbc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_NudgeVertical
@moveY:
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @undoY
    jsr SetupObj_TestCharacterCollision
    bcc @done
@undoY:
    lda a:SetupObject::mapY,x
    sec
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_NudgeHorizontal
@done:
    rts

; As SetupObj_MoveWithCollision with sub-pixel speeds (xSpeedSub / ySpeedSub added to mapXSub / mapYSub).
SetupObj_MoveSubpixelWithCollision:
    lda a:SetupObject::mapXSub,x
    clc
    adc a:SetupObject::xSpeedSub,x
    sta a:SetupObject::mapXSub,x
    lda a:SetupObject::mapX,x
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @undoX
    jsr SetupObj_TestCharacterCollision
    bcc @moveY
@undoX:
    lda a:SetupObject::mapXSub,x
    sec
    sbc a:SetupObject::xSpeedSub,x
    sta a:SetupObject::mapXSub,x
    lda a:SetupObject::mapX,x
    sbc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_NudgeVertical
@moveY:
    lda a:SetupObject::mapYSub,x
    clc
    adc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @undoY
    jsr SetupObj_TestCharacterCollision
    bcc @done
@undoY:
    lda a:SetupObject::mapYSub,x
    sec
    sbc a:SetupObject::ySpeedSub,x
    sta a:SetupObject::mapYSub,x
    lda a:SetupObject::mapY,x
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_NudgeHorizontal
@done:
    rts

; Action end test (op $04): carry set (and z, zSub, actionHandler cleared) once z is 0 or below: the object
; has landed. In: X = self.
SetupObj_TestLanded:
    lda a:SetupObject::z,x
    beq @landed
    bpl @inAir
@landed:
    stz a:SetupObject::zSub,x
    stz a:SetupObject::z,x
    stz a:SetupObject::actionHandler,x
    sec
    rts
@inAir:
    clc
    rts

; The action-script interpreter: starts action A of self. Same as currentAction: nothing. Otherwise
; currentAction = A, script = actionTable[A] (bank $C2, pointer in setupScriptPtr), clears actionHandler,
; the six speeds, actionDuration, actionStepRoutine, actionEndTest and actionFlags, then runs the whole
; script at once: opcode bytes through ActionOp_Handlers, $FF ends. In: A = action, X = self. Y = script offset.
ScriptedObj_RunAction:
    cmp a:BossObject::currentAction,x
    beq @done
    sta a:BossObject::currentAction,x
    asl a
    tay
    .a16
    lda #$C200
    sta z:<(setupScriptPtr+1)
    lda a:SetupObject::actionTable,x
    sta z:<setupScriptPtr
    lda [<setupScriptPtr],y
    sta z:<setupScriptPtr
    stz a:SetupObject::actionHandler,x
    stz a:SetupObject::xSpeedSub,x
    stz a:SetupObject::xSpeed,x
    stz a:SetupObject::ySpeedSub,x
    stz a:SetupObject::ySpeed,x
    stz a:SetupObject::zSpeedSub,x
    stz a:SetupObject::zSpeed,x
    stz a:BossObject::actionDuration,x
    stz a:BossObject::actionStepRoutine,x
    stz a:BossObject::actionEndTest,x
    stz a:BossObject::actionFlags,x
    .i16
    ldy #$0000
@nextOpcode:
    lda [<setupScriptPtr],y
    and #$00FF
    cmp #ACTION_LIST_END
    beq @done
    iny
    jsr ScriptedObj_DispatchOp
    bra @nextOpcode
@done:
    rts

; Jumps to the handler of opcode A (ActionOp_Handlers). Handlers get Y = offset of the first operand and
; return Y past their operands (operands are words read with lda [setupScriptPtr],y unless stated). X is
; clobbered; the handlers reload it from setupCurObject.
ScriptedObj_DispatchOp:
    asl a
    tax
    jmp (.loword(ActionOp_Handlers),x)

; Opcode handlers of the action-script interpreter, opcodes $00-$15.
ActionOp_Handlers:
    .addr .loword(ActionOp_SetAnimation)
    .addr .loword(ActionOp_SetSpeeds)
    .addr .loword(ActionOp_SetMoveRoutine)
    .addr .loword(ActionOp_SetStepRoutine)
    .addr .loword(ActionOp_SetEndTest)
    .addr .loword(ActionOp_SetDuration)
    .addr .loword(ActionOp_SetHFlip)
    .addr .loword(ActionOp_SetVFlip)
    .addr .loword(ActionOp_ToggleHFlip)
    .addr .loword(ActionOp_ToggleVFlip)
    .addr .loword(ActionOp_ClearHFlip)
    .addr .loword(ActionOp_ClearVFlip)
    .addr .loword(ActionOp_SetAttackRecord)
    .addr .loword(ActionOp_SetShadow)
    .addr .loword(ActionOp_CastSpell)
    .addr .loword(ActionOp_SpawnProjectile)
    .addr .loword(ActionOp_Call)
    .addr .loword(ActionOp_PokeField)
    .addr .loword(ActionOp_AnimCommand)
    .addr .loword(ActionOp_LoadAttack)
    .addr .loword(ActionOp_PlaySfx)
    .addr .loword(ActionOp_Goto)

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
    and #$FFFF ^ SETUPOBJ_HFLIP
    ora #SETUPOBJ_HFLIP
    sta a:SetupObject::flags,x
    rts

; Op $07: sets SETUPOBJ_VFLIP.
; Never runs: no action script uses opcode $07.
ActionOp_SetVFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    and #$FFFF ^ SETUPOBJ_VFLIP
    ora #SETUPOBJ_VFLIP
    sta a:SetupObject::flags,x
    rts

; Op $08: toggles SETUPOBJ_HFLIP.
; Never runs: no action script uses opcode $08.
ActionOp_ToggleHFlip:
    ldx z:<setupCurObject
    .a16
    lda #$0040
    eor a:SetupObject::flags,x
    sta a:SetupObject::flags,x
    rts

; Op $09: toggles SETUPOBJ_VFLIP.
; Never runs: no action script uses opcode $09.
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
    and #$FFFF ^ SETUPOBJ_HFLIP
    sta a:SetupObject::flags,x
    rts

; Op $0B: clears SETUPOBJ_VFLIP.
; Never runs: no action script uses opcode $0B.
ActionOp_ClearVFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    and #$FFFF ^ SETUPOBJ_VFLIP
    sta a:SetupObject::flags,x
    rts

; Op $0C w: word at Actor::attackRecord = w (attackRecord and weaponType).
; Never runs: no action script uses opcode $0C.
ActionOp_SetAttackRecord:
    ldx z:<setupCurObject
    lda [<setupScriptPtr],y
    sta a:Actor::attackRecord,x
    iny
    iny
    rts

; Op $0D w: shadowSize = w (0 removes the shadow).
; Never runs: no action script uses opcode $0D.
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
    stz z:<(shotX+1)
    stz z:<(shotY+1)
    stz z:<(opShotKind+1)
    lda [<setupScriptPtr],y
    sta z:<opShotKind
    iny
    lda [<setupScriptPtr],y
    sta z:<shotX
    bpl @dxPositive
    lda #$FF
    sta z:<(shotX+1)
@dxPositive:
    iny
    lda [<setupScriptPtr],y
    sta z:<shotY
    bpl @dyPositive
    lda #$FF
    sta z:<(shotY+1)
@dyPositive:
    iny
    rep #$20
    .a16
    phy
    ldy a:BossObject::targetSlot,x
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_HFLIP
    beq @spawn
    lda z:<shotX
    eor #$FFFF
    inc a
    sta z:<shotX
@spawn:
    lda z:<opShotKind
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

; Op $12 w: Setup_RunAnimCommand w (an actor animation command on setupAnimCommandActor).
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

; Runs one actor animation-script command on actor setupAnimCommandActor (nothing when it is negative):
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
; set: every active living one), bit 1 set = set-up objects (bit 0 clear: self; set: every active living one in
; slots 3-5). Targets are stored as slot + 1. In: A = spell word, X = self. M = 8 inside.
SetupObj_SetSpellTargets:
    sta z:<spellWord
    sep #$20
    .a8
    lda z:<spellWord
    sta a:Actor::spellId,x
    stz a:Actor::spellSpirit,x
    stz a:Actor::spellTargets,x
    stz a:Actor::spellTargets+1,x
    stz a:Actor::spellTargets+2,x
    lda z:<(spellWord+1)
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
    stz z:<spellTargetsFound
    stz z:<spellSlotTried
@nextCharacter:
    lda z:<spellSlotTried
    xba
    asl a
    adc #.loword(actors)
    tay
    lda a:Actor::slotState,y
    and #$00FF
    cmp #SLOT_ACTIVE
    bne @skipCharacter
    lda a:Actor::status,y
    bit #STATUS_DEAD
    bne @skipCharacter
    lda z:<setupCurObject
    clc
    adc z:<spellTargetsFound
    tax
    sep #$20
    .a8
    lda z:<spellSlotTried
    inc a
    sta a:Actor::spellTargets,x
    rep #$20
    .a16
    inc z:<spellTargetsFound
    ldx z:<setupCurObject
@skipCharacter:
    inc z:<spellSlotTried
    lda z:<spellSlotTried
    cmp #$0003
    bcc @nextCharacter
    sep #$20
    .a8
    lda z:<spellTargetsFound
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
    stz z:<spellTargetsFound
    stz z:<spellSlotTried
@nextObject:
    lda z:<spellSlotTried
    xba
    asl a
    adc #.loword(actors+3*.sizeof(Actor))
    tay
    lda a:Actor::slotState,y
    and #$00FF
    cmp #SLOT_ACTIVE
    bne @skipObject
    lda a:Actor::status,y
    bit #STATUS_DEAD
    bne @skipObject
    lda z:<setupCurObject
    clc
    adc z:<spellTargetsFound
    tax
    sep #$20
    .a8
    lda z:<spellSlotTried
    clc
    adc #$04
    sta a:Actor::spellTargets,x
    rep #$20
    .a16
    inc z:<spellTargetsFound
    ldx z:<setupCurObject
@skipObject:
    inc z:<spellSlotTried
    lda z:<spellSlotTried
    cmp #$0003
    bcc @nextObject
    sep #$20
    .a8
    lda z:<spellTargetsFound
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
    adc #.loword(actors)
    tax
    lda a:Actor::xPos,x
    sta z:<actorX
    lda a:Actor::yPos,x
    sta z:<actorY
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sec
    sbc z:<actorX
    bpl @dxAbs
    eor #$FFFF
    inc a
@dxAbs:
    cmp #$0010
    bcc @done
    lda a:SetupObject::mapY,x
    sec
    sbc z:<actorY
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
    bit #SETUPOBJ_BG_FRAME
    bne @bgFrame
    lda #$0000
    jsr SetupObj_SetAnimation
    bra @spawnBurst
@bgFrame:
    lda #$0133
    jsr SetupObj_SetAnimation
@spawnBurst:
    lda a:SetupObject::mapX,x
    sta z:<burstX
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::centerYOffset,x
    sta z:<burstY
    .i16
    ldx #.loword(SetupBurst_Update)
    ldy #SETUPOBJ_FIXED_SCREEN_Y|SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT|$201
    jsr SetupObj_Allocate
    lda z:<burstX
    sta a:SetupObject::mapX,x
    lda z:<burstY
    sta a:SetupObject::mapY,x
    ldx #.loword(SetupCanvas_Update)
    ldy #SETUPOBJ_UPPER_SLOT|$100
    jsr SetupObj_Allocate
    rts
