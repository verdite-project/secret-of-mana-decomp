; bosses/vampire.s
; C2:6B1B-C2:6DE7
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Vampire_Init, Vampire_ChooseIdleList, Vampire_ChooseAttack, Vampire_OnDeath
.export Vampire_SpawnShot, Vampire_SpawnEffect, Vampire_GrabTarget, Vampire_ReleaseTarget
.export Vampire_Rise, Vampire_TestRisen, Vampire_AccelerateTowardTarget, Vampire_SteerTowardTarget

; Vampire_Record Init hook: z $40; with spawnParam non-zero sets flags bits 0-1 (SETUPOBJ_CAMERA_MASK) to 1.
Vampire_Init:
    .a16
    lda #$0040
    sta a:SetupObject::z,x
    lda a:SetupObject::spawnParam,x
    beq @done
    lda a:SetupObject::flags,x
    and #$FFFF ^ SETUPOBJ_CAMERA_MASK
    ora #$0001
    sta a:SetupObject::flags,x
@done:
    rts

; Vampire_Record ChooseIdleList hook: targets the nearest character (4 directions). Mode 0: two times in
; three the list for targetDir at Vampire_IdleListsByDirection, else Vampire_IdleList05. Mode != 0: Vampire_IdleList06
; one time in four, else Vampire_IdleList07.
Vampire_ChooseIdleList:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::mode,x
    bne @modeSet
    .a16
    lda #$0002
    jsr SetupRng_Range
    beq @rareList
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Vampire_IdleListsByDirection,x
    rts
@rareList:
    lda #.loword(Vampire_IdleList05)
    rts
@modeSet:
    lda #$0003
    jsr SetupRng_Range
    beq @rareModeList
    lda #.loword(Vampire_IdleList07)
    rts
@rareModeList:
    lda #.loword(Vampire_IdleList06)
    rts

; Vampire_Record ChooseAttack hook: mode 0: closer than 4 tiles and not targetDir 3, the list for targetDir at
; Vampire_AttackListsByDirection, else Vampire_AttackList09. Mode != 0: one of three lists at Vampire_AttackListsParam0 (spawnParam
; 0) or one of six at Vampire_AttackListsParam1 (spawnParam non-zero). Carry clear.
Vampire_ChooseAttack:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::mode,x
    bne @modeSet
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcs @farList
    lda a:BossObject::targetDir,x
    cmp #$0003
    beq @farList
    asl a
    tax
    lda f:Vampire_AttackListsByDirection,x
    clc
    rts
@farList:
    lda #.loword(Vampire_AttackList09)
    clc
    rts
@modeSet:
    lda a:SetupObject::spawnParam,x
    bne @buffy
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:Vampire_AttackListsParam0,x
    clc
    rts
@buffy:
    lda #$0005
    jsr SetupRng_Range
    asl a
    tax
    lda f:Vampire_AttackListsParam1,x
    clc
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Vampire OnDeath hook: nothing.
Vampire_OnDeath:
    rts

; Action call (op $10): spawns a VampireShot (flags $A901) $20 above self (mapY - $20) with the speed for
; targetDir (VampireShot_SpeedByDirection, x and y words), the same target slot and params = self.
; The table is the 8-way one VampireShot_Home steers by, read here with the Vampire's 4-way targetDir
; (1 down, 2 left, 3 up get the entries for down-right, down, down-left).
Vampire_SpawnShot:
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
    lda f:VampireShot_SpeedByDirection,x
    sta z:<spawnXSpeed
    lda f:VampireShot_SpeedByDirection+2,x
    sta z:<spawnYSpeed
    .i16
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT|SETUPOBJ_CELL_TILES|$101
    ldx #.loword(VampireShot_Update)
    jsr SetupObj_Allocate
    bcs @done
    lda z:<spawnX
    sta a:SetupObject::mapX,x
    lda z:<spawnY
    sec
    .a16
    sbc #$0020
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
    rts

; Action call (op $10): spawns a VampireEffect (flags $A920 plus self's flags bits 0-1, the camera bits) at
; the own position and z, params = self; allocation failure is not checked.
Vampire_SpawnEffect:
    lda a:SetupObject::mapX,x
    sta z:<spawnX
    lda a:SetupObject::mapY,x
    sta z:<spawnY
    lda a:SetupObject::z,x
    sta z:<spawnZ
    stx z:<effectParent
    lda a:SetupObject::flags,x
    .a16
    and #SETUPOBJ_CAMERA_MASK
    ora #SETUPOBJ_FIXED_SCREEN_Y|SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT|SETUPOBJ_CELL_TILES|$100
    tay
    .i16
    ldx #.loword(VampireEffect_Update)
    jsr SetupObj_Allocate
    lda z:<spawnX
    sta a:SetupObject::mapX,x
    lda z:<spawnY
    sta a:SetupObject::mapY,x
    lda z:<spawnZ
    sta a:SetupObject::z,x
    lda z:<effectParent
    sta a:SetupObject::params,x
    rts

; Action step and mover (op $03 and op $02 of Vampire_Action0A): when the target is free (status bits $C568
; and effectState clear) puts it into reaction $19 (status bit 0, flinchTimer $20, height $18) at the
; own position, y + 1 (held up by the Vampire). In: X = self.
Vampire_GrabTarget:
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:Actor::status,y
    and #STATUS_IMMOBILE|STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_BARREL|STATUS_ENGULFED|STATUS_DEAD
    bne @done
    sep #$20
    .a8
    lda a:Actor::effectState,y
    bne @done
    lda #$19
    sta a:Actor::reaction,y
    lda #$01
    ora a:Actor::status,y
    sta a:Actor::status,y
    lda #$20
    sta a:Actor::flinchTimer,y
    lda #$18
    sta a:Actor::height,y
    rep #$20
    .a16
    lda a:SetupObject::mapX,x
    sta a:Actor::xPos,y
    lda a:SetupObject::mapY,x
    inc a
    sta a:Actor::yPos,y
@done:
    rep #$20
    rts

; Lets the grabbed target go: y + 2, reaction REACTION_RELEASED unless it has an effect, flinchTimer 1.
Vampire_ReleaseTarget:
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:Actor::yPos,y
    clc
    adc #$0002
    sta a:Actor::yPos,y
    sep #$20
    .a8
    lda a:Actor::effectState,y
    bne @setFlinch
    lda #REACTION_RELEASED
    sta a:Actor::reaction,y
@setFlinch:
    lda #$01
    sta a:Actor::flinchTimer,y
    rep #$20
    .a16
    rts

; Handler of the Vampire effect sprite: dispatches state (VampireEffect_States).
VampireEffect_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(VampireEffect_States),x)

; States of VampireEffect_Update: Start, Wait.
VampireEffect_States:
    .addr .loword(VampireEffect_Start)
    .addr .loword(VampireEffect_Wait)

; VampireEffect state 0: state + 1, animation $D9, slotState 1, screenY $7FF (drawn in front); falls through
; into VampireEffect_Wait.
VampireEffect_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$00D9
    jsr SetupObj_SetAnimation
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #$07FF
    sta a:Actor::screenY,x

; VampireEffect state 1: carry set (free) after $26 frames.
VampireEffect_Wait:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0026
    rts

; Action move routine: z += zSpeed, then SetupObj_MoveWithCollision.
Vampire_Rise:
    lda a:SetupObject::zSpeed,x
    clc
    adc a:SetupObject::z,x
    sta a:SetupObject::z,x
    jsr SetupObj_MoveWithCollision
    rts

; Action end test: carry set once z >= $60.
Vampire_TestRisen:
    lda a:SetupObject::z,x
    .a16
    cmp #$0060
    rts

; Action mover (op $02): targetDir = 4-way direction to the target; adds the acceleration for it
; (Vampire_AccelByDirection, 4 words: x, y as 16.16) to the speeds and moves with collision.
Vampire_AccelerateTowardTarget:
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    asl a
    asl a
    asl a
    tax
    lda f:Vampire_AccelByDirection,x
    sta z:<vampAccelX
    lda f:Vampire_AccelByDirection+2,x
    sta z:<(vampAccelX+2)
    lda f:Vampire_AccelByDirection+4,x
    sta z:<vampAccelY
    lda f:Vampire_AccelByDirection+6,x
    sta z:<(vampAccelY+2)
    ldx z:<setupCurObject
    lda a:SetupObject::xSpeedSub,x
    clc
    adc z:<vampAccelX
    sta a:SetupObject::xSpeedSub,x
    lda a:SetupObject::xSpeed,x
    adc z:<(vampAccelX+2)
    sta a:SetupObject::xSpeed,x
    lda a:SetupObject::ySpeedSub,x
    clc
    adc z:<vampAccelY
    sta a:SetupObject::ySpeedSub,x
    lda a:SetupObject::ySpeed,x
    adc z:<(vampAccelY+2)
    sta a:SetupObject::ySpeed,x
    jsr SetupObj_MoveWithCollision
    rts

; Action mover (op $02): speed toward the target by its 8-way direction (Math_Direction8, from self to the
; target) from Vampire_SteerSpeeds; moves with collision.
Vampire_SteerTowardTarget:
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:Actor::xPos,y
    sta z:<mathOperandA
    lda a:Actor::yPos,y
    sta z:<mathOperandB
    lda a:SetupObject::mapX,x
    sta z:<mathResult
    lda a:SetupObject::mapY,x
    sta z:<mathRemainder
    jsr Math_Direction8
    asl a
    asl a
    tax
    lda f:Vampire_SteerSpeeds,x
    sta z:<steerSpeedX
    lda f:Vampire_SteerSpeeds+2,x
    sta z:<steerSpeedY
    ldx z:<setupCurObject
    lda z:<steerSpeedX
    sta a:SetupObject::xSpeed,x
    lda z:<steerSpeedY
    sta a:SetupObject::ySpeed,x
    jsr SetupObj_MoveWithCollision
    rts

; Handler of the Vampire's shot: dispatches state (VampireShot_States).
VampireShot_Update:
    ldx z:<setupCurObject
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(VampireShot_States),x)

; States of VampireShot_Update: Start, Home.
VampireShot_States:
    .addr .loword(VampireShot_Start)
    .addr .loword(VampireShot_Home)

; VampireShot state 0: animation $E5, params+2 and z 0, slotState 1, the target's layer, action handler
; SetupObj_MoveAndTestMap; falls through into VampireShot_Home.
VampireShot_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$00E5
    jsr SetupObj_SetAnimation
    stz a:SetupObject::params+2,x
    stz a:SetupObject::z,x
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda a:SetupObject::targetSlot,x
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

; VampireShot state 1: re-aims at the target (targetSlot) with SetupObj_AccelerateInDirection (maxAxisSpeed 2,
; table VampireShot_SpeedByDirection) every frame (the counter in params+2 is cleared each time it is
; below 3, so it never reaches 3); draws at its map y; the carry of SetupObj_TestShotDone is returned
; (set = free).
VampireShot_Home:
    ldx z:<setupCurObject
    inc a:SetupObject::params+2,x
    lda a:SetupObject::params+2,x
    .a16
    cmp #$0003
    bcs @testDone
    stz a:SetupObject::params+2,x
    lda a:SetupObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    lda #$0002
    sta z:<maxAxisSpeed
    lda #.bankbyte(VampireShot_SpeedByDirection) << 8
    sta z:<(setupCallVector+1)
    lda #.loword(VampireShot_SpeedByDirection)
    sta z:<setupCallVector
    jsr SetupObj_AccelerateInDirection
@testDone:
    lda a:SetupObject::mapY,x
    sta a:Actor::screenY,x
    jsr SetupObj_TestShotDone
    bcs @done
@done:
    rts
