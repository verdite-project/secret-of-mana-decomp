; bosses/mantis_ant.s
; C2:3D48-C2:3F78
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Mantis_Init, Mantis_ChooseIdleList, Mantis_ChooseAttack, Mantis_SpawnHomingShot
.export SetupObj_MoveAndTestMap, SetupObj_TestShotDone

; Mantis Ant / Metal Mantis initRoutine: frame bank $C7; for spawnParam 0 spawns a MantisProp_Update
; object (flags $2901). In: X = self.
Mantis_Init:
    jsr SetupObj_SelectFrameBankC7
    lda a:SetupObject::spawnParam,x
    bne @done
    .i16
    ldx #.loword(MantisProp_Update)
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT|$101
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
    lda #SLOT_ACTIVE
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
    sta z:<spawnX
    lda a:SetupObject::mapY,x
    sta z:<spawnY
    lda a:BossObject::targetSlot,x
    sta z:<spawnTargetSlot
    stx z:<spawnParent
    lda a:BossObject::targetDir,x
    asl a
    asl a
    tax
    lda f:Mantis_HomingShotSpeeds,x
    sta z:<spawnXSpeed
    lda f:Mantis_HomingShotSpeeds+2,x
    sta z:<spawnYSpeed
    .i16
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT|$1
    ldx #.loword(HomingShot_Update)
    jsr SetupObj_Allocate
    bcs @done
    lda z:<spawnX
    sec
    .a16
    sbc #$000C
    sta a:SetupObject::mapX,x
    lda z:<spawnY
    clc
    adc #$0004
    sta a:SetupObject::mapY,x
    lda z:<spawnXSpeed
    sta a:SetupObject::xSpeed,x
    lda z:<spawnYSpeed
    sta a:SetupObject::ySpeed,x
    lda z:<spawnTargetSlot
    sta a:BossObject::targetSlot,x
    lda z:<spawnParent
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
    lda #SLOT_ACTIVE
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
    sta z:<maxAxisSpeed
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
; (SetupObj_RegisterHitForParent; X = self). Carry clear: X = self. In: X = self.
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
