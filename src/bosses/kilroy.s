; bosses/kilroy.s
; C2:3F78-C2:41F8
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Kilroy_Init, Kilroy_ChooseIdleList, Kilroy_CheckHalfHp, Kilroy_ChooseAttack
.export Kilroy_ChooseHitList, Kilroy_OnDeath, KilroyTop_Update, ColorRotateTask_Update
.export BlinkTask_Update

; Kilroy initRoutine: frame bank $C7, z = 16, mode = 0, spawns its upper part (KilroyTop_Update,
; flags $3801, params+0 = self). In: X = self. Out: X = the upper part.
Kilroy_Init:
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0010
    sta a:SetupObject::z,x
    stz a:BossObject::mode,x
    .i16
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$1
    ldx #.loword(KilroyTop_Update)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:SetupObject::params,x
    rts

; Kilroy idleRoutine: aims (dir 4); while mode is 0 checks for half HP (Kilroy_CheckHalfHp); list = word at
; Kilroy_IdleListsByDirection + targetDir * 2 + mode. In: X = self. Out: A = list. targetSlot is stored through
; the X SetupObj_FindNearestCharacter leaves (character 2's record when slot 2 was skipped).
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

; Kilroy decideRoutine: while mode is 0 checks for half HP first (Kilroy_CheckHalfHp); aims (dir 4); target distance (SetupObj_GetTargetDistance16) >= 4: list Kilroy_AttackList10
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
    lda #SLOT_ACTIVE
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
    sta z:<parentAction
    lda a:BossObject::targetDir,y
    sta z:<parentTargetDir
    lda z:<parentAction
    cmp a:SetupObject::params+2,x
    bne @actionChanged
    lda z:<parentTargetDir
    cmp a:BossObject::targetDir,x
    beq @done
@actionChanged:
    lda z:<parentAction
    sta a:SetupObject::params+2,x
    lda z:<parentTargetDir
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
    sta z:<flipBits
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    and #$FFFF ^ (SETUPOBJ_HFLIP|SETUPOBJ_VFLIP)
    ora z:<flipBits
    sta a:SetupObject::flags,x
    lda #SLOT_ACTIVE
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

; State 1: on every update (stateTimer reads 1 each time, as it is reset to 0 after each rotation) rotates sprite colours 12-15 of row 6 (spritePaletteShadow + $D8..$DE) up by one
; (colour 15 moves to 12).
ColorRotateTask_Rotate:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0001
    bne @done
    lda a:spritePaletteShadow+216
    sta z:<wrappedColour
    lda a:spritePaletteShadow+222
    sta a:spritePaletteShadow+216
    lda a:spritePaletteShadow+220
    sta a:spritePaletteShadow+222
    lda a:spritePaletteShadow+218
    sta a:spritePaletteShadow+220
    lda z:<wrappedColour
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

; State 0: state + 1, stateTimer = 0; carry clear (keeps the record).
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
