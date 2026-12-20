; object/object_c24feb.s
; C2:4FEB-C2:5FE0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export TropicalloShot_Chase, TropicalloShot_Burst, TropicalloShot_Bounce, TropicalloBlink_Update
.export Aegagropilon_Init, Aegagropilon_ChooseIdleList, Aegagropilon_ChooseAttack
.export Aegagropilon_ChooseHitList, Aegagropilon_OnDeath, Aegagropilon_MoveWithGravity
.export Aegagropilon_TestHigh, Aegagropilon_SwallowTarget, Aegagropilon_MarkHitOnTarget
.export Aegagropilon_ReleaseTarget, SpikeyTiger_Init, SpikeyTiger_ChooseIdleList
.export SpikeyTiger_ChooseAttack, SpikeyTiger_ChooseHitList, SpikeyTiger_OnDeath
.export SpikeyTiger_StartDeath, SpikeyTiger_DeathStep, SpikeyTiger_EndEffect, SpikeyTiger_PinTarget
.export SpikeyTiger_ReleaseTarget, SetupObj_AimAtTargetSpeed12, SetupObj_MoveRebounding
.export SetupObj_SteerTowardTarget, SetupObj_LandBelowHeight32, Jabberwocky_Start

; TropicalloShot state 1 (state table of TropicalloShot_Update, object_2): flies toward the shot's target
; (targetSlot) with SetupObj_AccelerateInDirection (8 directions, table TropicalloShot_AccelByDirection,
; maximum speed 2) until it is within $20 of it (SetupObj_GetTargetDistance) and lower than $40 above
; the ground; then lands: state + 1, shadow, action handler, z and params+2 cleared, sprite script
; $170 (burst), palette row 15 = $48. Carry clear.
TropicalloShot_Chase:
    ldx z:<setupCurObject
    lda a:SetupObject::targetSlot,x
    jsr SetupObj_GetTargetDistance
    ldx z:<setupCurObject
    .a16
    cmp #$0020
    bcs @chase
    lda a:SetupObject::z,x
    cmp #$0040
    bcc @land
@chase:
    lda a:SetupObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    lda #$0002
    sta z:<setupTemp
    lda #.bankbyte(TropicalloShot_AccelByDirection) << 8
    sta z:<(setupCallVector+1)
    lda #.loword(TropicalloShot_AccelByDirection)
    sta z:<setupCallVector
    jsr SetupObj_AccelerateInDirection
    clc
    rts
@land:
    inc a:SetupObject::state,x
    stz a:SetupObject::shadowSize,x
    stz a:SetupObject::actionHandler,x
    stz a:SetupObject::z,x
    stz a:SetupObject::params+2,x
    lda #$0170
    jsr SetupObj_SetAnimation
    lda #$0048
    .i16
    ldx #$000F
    jsr Setup_SetPaletteRow
    clc
    rts

; TropicalloShot state 2: registers one hit for the parent (SetupObj_RegisterHitForParent, once:
; params+2 = done) while the burst animation plays; when animDelay reaches 0 it gives palette
; row 15 back to the parent's colours (3 * parent spawnParam + $22), sets the parent's
; params+8 = 1 (shot finished) and frees itself (carry set).
TropicalloShot_Burst:
    ldx z:<setupCurObject
    lda a:SetupObject::params+2,x
    bne @waitBurst
    jsr SetupObj_RegisterHitForParent
    bcc @waitBurst
    .a16
    lda #$0001
    sta a:SetupObject::params+2,x
@waitBurst:
    lda a:SetupObject::animDelay,x
    bne @done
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
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    lda #$0001
    sta a:SetupObject::params+8,x
    sec
    rts
@done:
    clc
    rts

; TropicalloShot action handler: z += zSpeed (8.8 with zSub); on reaching the ground it plays
; sound $1C and reverses zSpeed (bounce); steps on the map without speed (SetupObj_StepWithSlide)
; and pulls zSpeed down by 1 (gravity).
TropicalloShot_Bounce:
    lda a:SetupObject::zSub,x
    clc
    adc a:SetupObject::zSpeedSub,x
    sta a:SetupObject::zSub,x
    lda a:SetupObject::z,x
    adc a:SetupObject::zSpeed,x
    bpl @storeZ
    .a16
    lda #$001C
    .i16
    ldx #$000F
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
    lda a:SetupObject::zSpeed,x
    eor #$FFFF
    inc a
    sta a:SetupObject::zSpeed,x
    lda #$0000
@storeZ:
    sta a:SetupObject::z,x
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    lda a:SetupObject::zSpeed,x
    sec
    sbc #$0001
    sta a:SetupObject::zSpeed,x
    rts

; Handler of a palette blinker (spawned by Tropicallo_SpawnBlink, which nothing calls): dispatches state
; (TropicalloBlink_States). params+4 = the Tropicallo record.
TropicalloBlink_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(TropicalloBlink_States),x)

; States of TropicalloBlink_Update: Start, ShowFirst, ShowSecond (the last two alternate).
TropicalloBlink_States:
    .addr .loword(TropicalloBlink_Start)
    .addr .loword(TropicalloBlink_ShowFirst)
    .addr .loword(TropicalloBlink_ShowSecond)

; TropicalloBlink state 0: palette ids params = 5 * spawnParam + $22, params+2 = 5 * spawnParam
; + $20; state + 1.
TropicalloBlink_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    lda a:SetupObject::spawnParam,x
    asl a
    asl a
    clc
    adc a:SetupObject::spawnParam,x
    clc
    .a16
    adc #$0022
    sta a:SetupObject::params,x
    lda a:SetupObject::spawnParam,x
    asl a
    asl a
    clc
    adc a:SetupObject::spawnParam,x
    adc #$0020
    sta a:SetupObject::params+2,x
    clc
    rts

; TropicalloBlink state 1: at stateTimer 12 fades palette row 15 to palette params (SetupObj_SpawnPaletteTask,
; 8 steps) and goes to state 2; frees itself (carry set) once the Tropicallo (params+4) is in state 4 or
; later (Tropicallo_StartThrow on).
TropicalloBlink_ShowFirst:
    ldx z:<setupCurObject
    lda a:SetupObject::params+4,x
    tax
    lda a:SetupObject::state,x
    .a16
    cmp #$0004
    bcs @free
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    cmp #$000C
    bne @done
    lda a:SetupObject::params,x
    tax
    lda #$0008
    .i16
    ldy #$000F
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@done:
    clc
    rts
@free:
    sec
    rts

; TropicalloBlink state 2: the same with params+2, back to state 1.
TropicalloBlink_ShowSecond:
    ldx z:<setupCurObject
    lda a:SetupObject::params+4,x
    tax
    lda a:SetupObject::state,x
    .a16
    cmp #$0004
    bcs @free
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    cmp #$000C
    bne @done
    lda a:SetupObject::params+2,x
    tax
    lda #$0008
    .i16
    ldy #$000F
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    dec a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@done:
    clc
    rts
@free:
    sec
    rts

; Aegagropilon initRoutine: frame bank $C7, groundOffset $2A, sizeIndex $11, attack entry $5F
; (Stub_Stats_LoadAttackRecord); spawns two AegagropilonPart_Update records (flags $3801) with
; params+0 = self, params+2 = part index 0 / 1. Failed allocations are not tested.
Aegagropilon_Init:
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$002A
    sta a:SetupObject::groundOffset,x
    lda #$0011
    sta a:SetupObject::sizeIndex,x
    lda #$005F
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    stx z:<setupScratch
    .i16
    ldx #.loword(AegagropilonPart_Update)
    ldy #$3801
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::params,x
    lda #$0000
    sta a:SetupObject::params+2,x
    ldx #.loword(AegagropilonPart_Update)
    ldy #$3801
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::params,x
    lda #$0001
    sta a:SetupObject::params+2,x
    rts

; Aegagropilon ChooseIdleList hook: by the low byte of mode (Aegagropilon_IdleListRoutines).
Aegagropilon_ChooseIdleList:
    lda a:BossObject::mode,x
    .a16
    and #$00FF
    asl a
    tax
    jmp (.loword(Aegagropilon_IdleListRoutines),x)

; Word table: idle-list routines for mode 0 and 1.
Aegagropilon_IdleListRoutines:
    .addr .loword(Aegagropilon_IdleListMode0)
    .addr .loword(Aegagropilon_IdleListMode1)

; Idle list in mode 0: targets the nearest character (4 directions); Aegagropilon_IdleList02 once mode bit 15 is set
; (Aegagropilon_AttackMode1) or on a 1-in-3 chance, else Aegagropilon_WalkLists[targetDir]. Out: A = list.
Aegagropilon_IdleListMode0:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::mode,x
    .a16
    bit #$8000
    beq @rollChance
    lda #.loword(Aegagropilon_IdleList02)
    rts
@rollChance:
    lda #$0002
    jsr SetupRng_Range
    bne @walkList
    lda #.loword(Aegagropilon_IdleList02)
    rts
@walkList:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Aegagropilon_WalkLists,x
    rts

; Idle list in mode 1: Aegagropilon_IdleList01.
Aegagropilon_IdleListMode1:
    .a16
    lda #.loword(Aegagropilon_IdleList01)
    rts

; Aegagropilon ChooseAttack hook: by the low byte of mode (Aegagropilon_AttackRoutines).
Aegagropilon_ChooseAttack:
    lda a:BossObject::mode,x
    .a16
    and #$00FF
    asl a
    tax
    jmp (.loword(Aegagropilon_AttackRoutines),x)

; Word table: attack routines for mode 0 and 1.
Aegagropilon_AttackRoutines:
    .addr .loword(Aegagropilon_AttackMode0)
    .addr .loword(Aegagropilon_AttackMode1)

; Attack in mode 0: aims (dir 4); with mode bit 15 set, targetDir 1 and target distance
; (SetupObj_GetTargetDistance16) < 2: Aegagropilon_AttackList04; else when the 8-way direction to the target is 4 or
; more: Aegagropilon_AttackList02; else without Actor::combatFlags bit 6: Aegagropilon_AttackList01; else when the target's status
; is clear one of the two words at C2:DADA (ScriptedObj_Data_b+$689) at random, otherwise Aegagropilon_IdleList02.
; Out: carry clear, A = list.
Aegagropilon_AttackMode0:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::mode,x
    .a16
    bit #$8000
    beq @notLanding
    lda a:BossObject::targetDir,x
    cmp #$0001
    bne @notLanding
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0002
    bcs @notLanding
    lda #.loword(Aegagropilon_AttackList04)
    clc
    rts
@notLanding:
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    cmp #$0004
    bcc @notBelow
    lda #.loword(Aegagropilon_AttackList02)
    clc
    rts
@notBelow:
    ldx z:<setupCurObject
    lda a:Actor::combatFlags,x
    bit #$0040
    bne @hasCombatBit6
    lda #.loword(Aegagropilon_AttackList01)
    clc
    rts
@hasCombatBit6:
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
    asl a
    tax
    lda f:Aegagropilon_WalkLists+8,x
    clc
    rts
@targetHasStatus:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda #.loword(Aegagropilon_IdleList02)
    clc
    rts

; Attack in mode 1: the first time (sets mode bit 15) one of the four words at C2:DADE (ScriptedObj_Data_b
; +$68D) at random, carry clear; after that Aegagropilon_AttackList03 with the carry left by Aegagropilon_ChooseAttack
; (its asl of mode's low byte: clear for mode 1). Out: A = list.
Aegagropilon_AttackMode1:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    .a16
    bit #$8000
    beq @firstTime
    lda #.loword(Aegagropilon_AttackList03)
    rts
@firstTime:
    ora #$8000
    sta a:BossObject::mode,x
    lda #$0003
    jsr SetupRng_Range
    asl a
    tax
    lda f:Aegagropilon_WalkLists+12,x
    clc
    rts

; Aegagropilon hitRoutine: the word at C2:DAE6 (ScriptedObj_Data_b+$695) indexed by the low byte of mode.
; Out: A = list.
Aegagropilon_ChooseHitList:
    lda a:BossObject::mode,x
    .a16
    and #$00FF
    asl a
    tax
    lda f:Aegagropilon_WalkLists+20,x
    rts

; Aegagropilon OnDeath hook: nothing.
Aegagropilon_OnDeath:
    rts

; Aegagropilon move routine (op $02): z += zSpeed (16.16 with zSub), clamped at the ground (z, zSub and
; both zSpeed words cleared); zSpeed += setupGravity, then SetupObj_MoveSubpixelWithCollision. In: X = self.
Aegagropilon_MoveWithGravity:
    lda a:SetupObject::zSpeedSub,x
    clc
    adc a:SetupObject::zSub,x
    sta a:SetupObject::zSub,x
    lda a:SetupObject::zSpeed,x
    adc a:SetupObject::z,x
    sta a:SetupObject::z,x
    bpl @addGravity
    stz a:SetupObject::zSub,x
    stz a:SetupObject::z,x
    stz a:SetupObject::zSpeedSub,x
    stz a:SetupObject::zSpeed,x
@addGravity:
    lda a:SetupObject::zSpeedSub,x
    clc
    adc a:setupGravity
    sta a:SetupObject::zSpeedSub,x
    lda a:SetupObject::zSpeed,x
    adc a:setupGravity+2
    sta a:SetupObject::zSpeed,x
    jsr SetupObj_MoveSubpixelWithCollision
    rts

; Aegagropilon end test (op $04): carry set while z >= $200 (high in the air). In: X = self.
Aegagropilon_TestHigh:
    lda a:SetupObject::z,x
    .a16
    cmp #$0200
    rts

; Op $10 routine (Aegagropilon_Action14 / 15): holds the swallowed target (SetupObj_SwallowTarget, which
; leaves Y = target actor) at self's map position; when the target is free (status, effectState and
; displayFlags clear) puts it into reaction $24 (status bit 0, flinchTimer $20). In: X = self.
Aegagropilon_SwallowTarget:
    jsr SetupObj_SwallowTarget
    lda a:SetupObject::mapX,x
    sta a:Actor::xPos,y
    lda a:SetupObject::mapY,x
    sta a:Actor::yPos,y
    lda a:Actor::status,y
    bne @done
    sep #$20
    .a8
    lda a:Actor::effectState,y
    bne @restoreM
    lda a:Actor::displayFlags,y
    bne @restoreM
    lda a:Actor::reaction,y
    lda #$24
    sta a:Actor::reaction,y
    lda #$01
    ora a:Actor::status,y
    sta a:Actor::status,y
    lda #$20
    sta a:Actor::flinchTimer,y
@restoreM:
    rep #$20
    .a16
@done:
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Marks a hit on the target (BossObject::targetSlot): ORs the target slot's bit into self's pendingHits and
; self's bit (record index from actors+$600) into the target actor's struckMask. The mirror of
; SetupObj_MarkHitOnTarget, which puts self's bit into the target's pendingHits. Called by op $10 of
; Aegagropilon_Action16. In: X = self. Out: X = setupCurObject.
Aegagropilon_MarkHitOnTarget:
    lda a:BossObject::targetSlot,x
    txy
    tax
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:Actor::pendingHits,y
    sta a:Actor::pendingHits,y
    rep #$20
    .a16
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    adc #.loword(actors)
    tay
    lda z:<setupCurObject
    sec
    sbc #.loword(actors+$600)
    lsr a
    xba
    tax
    sep #$20
    .a8
    lda f:SetupObj_BitMasks,x
    ora a:Actor::struckMask,y
    sta a:Actor::struckMask,y
    rep #$20
    .a16
    ldx z:<setupCurObject
    rts

; Lets the target go: reaction $0E (unless the target has an effect, or bit 7 of self's status low byte is
; set), flinchTimer 1, displayFlags bit 7 cleared. Op $10 of Aegagropilon_Action16. In: X = self.
Aegagropilon_ReleaseTarget:
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sep #$20
    .a8
    lda a:Actor::effectState,y
    bne @setFlinch
    lda a:Actor::status,x
    bmi @setFlinch
    lda #$0E
    sta a:Actor::reaction,y
@setFlinch:
    lda #$01
    sta a:Actor::flinchTimer,y
    lda #$7F
    and a:Actor::displayFlags,y
    sta a:Actor::displayFlags,y
    rep #$20
    .a16
    rts

; Handler of the two Aegagropilon parts: dispatches state (AegagropilonPart_States).
AegagropilonPart_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(AegagropilonPart_States),x)

; States of AegagropilonPart_Update: Start, Run.
AegagropilonPart_States:
    .addr .loword(AegagropilonPart_Start)
    .addr .loword(AegagropilonPart_Run)

; AegagropilonPart state 0: frame bank $C7, slotState 1, sprite script $87 (kept in params+4), action
; handler AegagropilonPart_FollowParent; part 1 gets SETUPOBJ_HFLIP; falls through into AegagropilonPart_Run.
AegagropilonPart_Start:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    inc a:SetupObject::state,x
    .a16
    lda #$0001
    sta a:Actor::slotState,x
    lda #$0087
    sta a:SetupObject::params+4,x
    jsr SetupObj_SetAnimation
    lda #.loword(AegagropilonPart_FollowParent)
    sta a:SetupObject::actionHandler,x
    lda a:SetupObject::params+2,x
    beq AegagropilonPart_Run
    lda a:SetupObject::flags,x
    ora #$0040
    sta a:SetupObject::flags,x

; AegagropilonPart state 1: follows the parent's current action (AegagropilonPart_MatchParentAction) until
; the parent (params+0) reaches state 6 (its death fade), then frees itself (carry set).
AegagropilonPart_Run:
    ldx z:<setupCurObject
    ldy a:SetupObject::params,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0006
    bcs @free
    jsr AegagropilonPart_MatchParentAction
    clc
    rts
@free:
    sec
    rts

; AegagropilonPart action handler: stays at the parent's map position, y + $28, z + $50.
AegagropilonPart_FollowParent:
    ldy a:SetupObject::params,x
    lda a:SetupObject::mapY,y
    clc
    .a16
    adc #$0028
    sta a:SetupObject::mapY,x
    lda a:SetupObject::mapX,y
    sta a:SetupObject::mapX,x
    lda a:SetupObject::z,y
    clc
    adc #$0050
    sta a:SetupObject::z,x
    rts

; Sets the part's sprite script from the parent's currentAction: word table AegagropilonPart_AnimByActionPart0 for
; part 0, AegagropilonPart_AnimByActionPart1 for part 1; only when it changed (params+4). In: X = part, Y = parent. Out: X = part.
AegagropilonPart_MatchParentAction:
    lda a:SetupObject::params+2,x
    bne @part1
    lda a:BossObject::currentAction,y
    asl a
    tax
    lda f:AegagropilonPart_AnimByActionPart0,x
    ldx z:<setupCurObject
    cmp a:SetupObject::params+4,x
    beq @done
    sta a:SetupObject::params+4,x
    jsr SetupObj_SetAnimation
    bra @done
@part1:
    lda a:BossObject::currentAction,y
    asl a
    tax
    lda f:AegagropilonPart_AnimByActionPart1,x
    ldx z:<setupCurObject
    cmp a:SetupObject::params+4,x
    beq @done
    sta a:SetupObject::params+4,x
    jsr SetupObj_SetAnimation
@done:
    rts

; Spikey Tiger / Blue Spike initRoutine: frame bank $C7, mode 0, params+14 = 0 (Blue Spike's low-HP list
; not given yet), z = $400 (starts in the air), shadowSize 5. In: X = self.
SpikeyTiger_Init:
    jsr SetupObj_SelectFrameBankC7
    stz a:BossObject::mode,x
    stz a:SetupObject::params+14,x
    .a16
    lda #$0400
    sta a:SetupObject::z,x
    lda #$0005
    sta a:SetupObject::shadowSize,x
    lda a:SetupObject::spawnParam,x
    beq @done
@done:
    rts

; Spikey Tiger ChooseIdleList hook: targets the nearest character (4 directions); list for targetDir
; from SpikeyTiger_NearIdleLists when closer than 3 tiles, else from SpikeyTiger_FarIdleLists.
SpikeyTiger_ChooseIdleList:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0003
    bcs @farList
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:SpikeyTiger_NearIdleLists,x
    rts
@farList:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:SpikeyTiger_FarIdleLists,x
    rts

; Spikey Tiger ChooseAttack hook: targets the nearest character, then by spawnParam
; (SpikeyTiger_AttackRoutines: Tiger, Blue Spike).
SpikeyTiger_ChooseAttack:
    jsr SetupObj_TargetNearestDir4
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    jmp (.loword(SpikeyTiger_AttackRoutines),x)

; Word table: attack routines for spawnParam 0 (Spikey Tiger) and 1 (Blue Spike).
SpikeyTiger_AttackRoutines:
    .addr .loword(SpikeyTiger_ChooseAttackTiger)
    .addr .loword(SpikeyTiger_ChooseAttackBlueSpike)

; Spikey Tiger attack choice. Mode 0: on a 1-in-4 chance clears hitReaction bits 4-7 and takes one of the two
; words at SpikeyTiger_TigerChanceAttackLists; else, target distance < 3 and 8-way direction 0-2 or 7:
; SpikeyTiger_AttackList07, otherwise one of the two words at SpikeyTiger_TigerAttackLists. Mode non-zero: on a 2-in-3 chance, if hitReaction
; bits 5-6 are clear, one of the three words at SpikeyTiger_TigerModeAttackLists; else clears hitReaction bits 4-7 and returns
; SpikeyTiger_AttackList08. Out: carry clear, A = list.
SpikeyTiger_ChooseAttackTiger:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    bne @airborne
    .a16
    lda #$0003
    jsr SetupRng_Range
    bne @notRandomAttack
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    and #$FF0F
    sta a:SetupObject::hitReaction,x
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:SpikeyTiger_TigerChanceAttackLists,x
    clc
    rts
@notRandomAttack:
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0003
    bcs @otherList
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    cmp #$0003
    bcc @inFront
    cmp #$0007
    bcc @otherList
@inFront:
    lda #.loword(SpikeyTiger_AttackList07)
    clc
    rts
@otherList:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:SpikeyTiger_TigerAttackLists,x
    clc
    rts
@airborne:
    lda #$0002
    jsr SetupRng_Range
    beq @fallbackList
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    bit #$0060
    bne @fallbackList
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:SpikeyTiger_TigerModeAttackLists,x
    clc
    rts
@fallbackList:
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    and #$FF0F
    sta a:SetupObject::hitReaction,x
    lda #.loword(SpikeyTiger_AttackList08)
    clc
    rts

; Blue Spike attack choice: the first time its damage level reaches 3 (hp <= 1/3 of hpMax,
; SetupObj_GetDamageLevel) sets params+14 and returns SpikeyTiger_AttackList11; otherwise as the Tiger with the word
; tables SpikeyTiger_BlueSpikeChanceAttackLists / SpikeyTiger_BlueSpikeAttackLists / SpikeyTiger_BlueSpikeModeAttackLists and SpikeyTiger_AttackList15 in place of SpikeyTiger_AttackList08.
; Out: carry clear, A = list.
SpikeyTiger_ChooseAttackBlueSpike:
    ldx z:<setupCurObject
    lda a:SetupObject::params+14,x
    bne @notLowHp
    jsr SetupObj_GetDamageLevel
    ldx z:<setupCurObject
    .a16
    cmp #$0003
    bcc @notLowHp
    lda #$0001
    sta a:SetupObject::params+14,x
    lda #.loword(SpikeyTiger_AttackList11)
    clc
    rts
@notLowHp:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    bne @airborne
    lda #$0003
    jsr SetupRng_Range
    bne @notRandomAttack
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    and #$FF0F
    sta a:SetupObject::hitReaction,x
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:SpikeyTiger_BlueSpikeChanceAttackLists,x
    clc
    rts
@notRandomAttack:
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0003
    bcs @otherList
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    cmp #$0003
    bcc @inFront
    cmp #$0007
    bcc @otherList
@inFront:
    lda #.loword(SpikeyTiger_AttackList07)
    clc
    rts
@otherList:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:SpikeyTiger_BlueSpikeAttackLists,x
    clc
    rts
@airborne:
    lda #$0002
    jsr SetupRng_Range
    beq @fallbackList
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    bit #$0060
    bne @fallbackList
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:SpikeyTiger_BlueSpikeModeAttackLists,x
    clc
    rts
@fallbackList:
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    and #$FF0F
    sta a:SetupObject::hitReaction,x
    lda #.loword(SpikeyTiger_AttackList15)
    clc
    rts

; Spikey Tiger hitRoutine: SpikeyTiger_HitList.
SpikeyTiger_ChooseHitList:
    .a16
    lda #.loword(SpikeyTiger_HitList)
    rts

; Spikey Tiger OnDeath hook: nothing.
SpikeyTiger_OnDeath:
    rts

; Op $10 routine (SpikeyTiger_Action02): SetupObj_StartDeath.
SpikeyTiger_StartDeath:
    jsr SetupObj_StartDeath
    rts

; Op $03 step routine (SpikeyTiger_Action02): every 4th frame an explosion at a random spot
; (SetupObj_SpawnAtRandomWithPalette); cycles the palette rows (SetupObj_CyclePaletteRows). Carry clear.
SpikeyTiger_DeathStep:
    lda a:SetupObject::stateTimer,x
    .a16
    and #$0003
    bne @cycle
    jsr SetupObj_SpawnAtRandomWithPalette
@cycle:
    jsr SetupObj_CyclePaletteRows
    clc
    rts

; Op $10 routine (SpikeyTiger_Action0D): ends an effect on self: effectState 0, animation command $8A00
; (Setup_RunAnimCommand), palette rows 13 and 14 = $2F.
SpikeyTiger_EndEffect:
    stz a:Actor::effectState,x
    .a16
    lda #$8A00
    jsr Setup_RunAnimCommand
    lda #$002F
    .i16
    ldx #$000D
    jsr Setup_SetPaletteRow
    lda #$002F
    ldx #$000E
    jsr Setup_SetPaletteRow
    rts

; Op $03 step routine (SpikeyTiger_Action15): pins the target (BossObject::targetSlot) when it is free (status
; bits $C568 and effectState clear): reaction 7, status bit 0, flinchTimer $20, position = self's map
; position + (16, 1). In: X = self.
SpikeyTiger_PinTarget:
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:Actor::status,y
    and #$C568
    bne @done
    sep #$20
    .a8
    lda a:Actor::effectState,y
    bne @done
    lda #$07
    sta a:Actor::reaction,y
    lda #$01
    ora a:Actor::status,y
    sta a:Actor::status,y
    lda #$20
    sta a:Actor::flinchTimer,y
    rep #$20
    .a16
    lda a:SetupObject::mapX,x
    clc
    adc #$0010
    sta a:Actor::xPos,y
    lda a:SetupObject::mapY,x
    inc a
    sta a:Actor::yPos,y
@done:
    rep #$20
    rts

; Op $10 routine (SpikeyTiger_Action16): lets the pinned target go: y + 2, reaction $0E unless it has an
; effect, flinchTimer 1. In: X = self.
SpikeyTiger_ReleaseTarget:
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
    lda #$0E
    sta a:Actor::reaction,y
@setFlinch:
    lda #$01
    sta a:Actor::flinchTimer,y
    rep #$20
    .a16
    rts

; Op $10 routine (Aegagropilon_Action0D / 0E, SpikeyTiger_Action14): aims the speed at the target once,
; speed 12 (SetupObj_AimVelocityAtTarget).
SetupObj_AimAtTargetSpeed12:
    .a16
    lda #$000C
    jsr SetupObj_AimVelocityAtTarget
    rts

; Action move routine (op $02): moves x then y by xSpeed / ySpeed; on a map wall or a character
; (SetupObj_TestMapCollision / SetupObj_TestCharacterCollision) undoes that axis's step and reverses
; its speed (rebounds). In: X = self.
SetupObj_MoveRebounding:
    lda a:SetupObject::mapX,x
    clc
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @reboundX
    jsr SetupObj_TestCharacterCollision
    bcc @moveY
@reboundX:
    lda a:SetupObject::mapX,x
    sec
    sbc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    lda a:SetupObject::xSpeed,x
    .a16
    eor #$FFFF
    inc a
    sta a:SetupObject::xSpeed,x
@moveY:
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @reboundY
    jsr SetupObj_TestCharacterCollision
    bcc @done
@reboundY:
    lda a:SetupObject::mapY,x
    sec
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    lda a:SetupObject::ySpeed,x
    eor #$FFFF
    inc a
    sta a:SetupObject::ySpeed,x
@done:
    rts

; Action move routine (op $02): speed toward the target (BossObject::targetSlot) by its 8-way direction
; (Math_Direction8) from SetupObj_SteerSpeeds / SetupObj_SteerSpeedsY, then SetupObj_MoveWithCollision.
; In: X = self.
SetupObj_SteerTowardTarget:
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
    lda f:SetupObj_SteerSpeeds,x
    sta z:<setupScratch
    lda f:SetupObj_SteerSpeedsY,x
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda z:<setupScratch
    sta a:SetupObject::xSpeed,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::ySpeed,x
    jsr SetupObj_MoveWithCollision
    rts

; 8 pairs of words: xSpeed, ySpeed for each Math_Direction8 direction (read with stride 4;
; SetupObj_SteerSpeedsY is the second word of each pair).
SetupObj_SteerSpeeds:
    .word $0002

; The ySpeed words of SetupObj_SteerSpeeds (second word of each pair).
SetupObj_SteerSpeedsY:
    .word $0000, $0002
    .word $0002, $0000
    .word $0002, $FFFE
    .word $0002, $FFFE
    .word $0000, $FFFE
    .word $FFFE, $0000
    .word $FFFE, $0002
    .word $FFFE

; Action end test (op $04, SpikeyTiger_Action11): when z <= $20 lands (z, zSub, actionHandler cleared) and
; returns carry set; carry clear while higher.
SetupObj_LandBelowHeight32:
    lda a:SetupObject::z,x
    sec
    .a16
    sbc #$0020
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

; Jabberwocky / Hydra first update handler (installed by set-up scripts, Setup_Scripts; not a scripted-object
; record): frame bank $C7, cooldown $20; Hydra (spawnParam non-zero) gets camera bits (SETUPOBJ_CAMERA_MASK)
; = 2; hp threshold, think delay; z and groundOffset 0, shadowSize and sizeIndex 4, slotState 1;
; spawns a shadow (SetupShadow_Update, flags $3801, size 4) and two heads (JabberHead_Start, flags $3821,
; headIndex 1 then 0, screenY $7FF, layerFlags 1, body = self) whose records go into head1 / head0;
; sprite script $18, updateHandler = Jabberwocky_Update, state + 1, attack entry $60. Failed allocations
; are not tested. In: X = self.
Jabberwocky_Start:
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0020
    sta a:Jabberwocky::cooldown,x
    lda a:SetupObject::spawnParam,x
    bne @hydraPalette
    bra @setup
@hydraPalette:
    lda a:SetupObject::flags,x
    and #$FFFC
    ora #$0002
    sta a:SetupObject::flags,x
@setup:
    jsr Jabberwocky_SetHpThreshold
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::z,x
    stz a:SetupObject::groundOffset,x
    lda #$0004
    sta a:SetupObject::shadowSize,x
    sta a:SetupObject::sizeIndex,x
    lda #$0001
    sta a:Actor::slotState,x
    .i16
    ldy #$3801
    ldx #.loword(SetupShadow_Update)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:SetupObject::params,x
    lda #$0004
    sta a:SetupObject::shadowSize,x
    lda #$0001
    sta z:<(bossTemp+2)
@nextHead:
    ldx #.loword(JabberHead_Start)
    ldy #$3821
    jsr SetupObj_Allocate
    lda z:<(bossTemp+2)
    sta a:JabberHead::headIndex,x
    lda #$07FF
    sta a:Actor::screenY,x
    lda #$0001
    sta a:Actor::layerFlags,x
    lda z:<setupCurObject
    sta a:JabberHead::body,x
    lda z:<(bossTemp+2)
    asl a
    clc
    adc z:<setupCurObject
    tay
    txa
    sta a:Jabberwocky::head0,y
    dec z:<(bossTemp+2)
    bpl @nextHead
    ldx z:<setupCurObject
    lda #$0018
    jsr SetupObj_SetAnimation
    ldx z:<setupCurObject
    lda #.loword(Jabberwocky_Update)
    sta a:SetupObject::updateHandler,x
    inc a:SetupObject::state,x
    lda #$0060
    jsl Stub_Stats_LoadAttackRecord
    clc
    rts

; Jabberwocky update handler: faces the target; when no head has a command pending, decides
; (Jabberwocky_Decide), and when still no head has one, checks damage (Jabberwocky_CheckDamage).
; In: X = self. Carry clear.
Jabberwocky_Update:
    jsr Jabberwocky_FaceTarget
    jsr Jabberwocky_TestHeadsBusy
    bcs @done
    jsr Jabberwocky_Decide
    jsr Jabberwocky_TestHeadsBusy
    bcs @done
    jsr Jabberwocky_CheckDamage
@done:
    clc
    rts

; Carry set when either head still has a command (JabberHead::command != 0). In: X = body.
Jabberwocky_TestHeadsBusy:
    ldy a:Jabberwocky::head0,x
    lda a:JabberHead::command,y
    bne @busy
    ldy a:Jabberwocky::head1,x
    lda a:JabberHead::command,y
    bne @busy
    clc
    rts
@busy:
    sec
    rts

; Targets the nearest character (targetSlot). While self is hit / stunned (status bits $8003, effectState
; bits 5-7), while the cooldown runs (decremented here) or when thinkDelay is 0, keeps sprite script
; $18; else targetDir = 8-way direction to the target and sprite script $18 + low nibble of
; Jabberwocky_FacingAnims[dir], whose high byte gives flags bits 6-7 (flips) when the script changes.
Jabberwocky_FaceTarget:
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:SetupObject::targetSlot,x
    lda a:Actor::status,x
    .a16
    bit #$8003
    bne @restAnim
    lda a:Actor::effectState,x
    bit #$00E0
    bne @restAnim
    lda a:Jabberwocky::cooldown,x
    bne @cooldown
    lda a:BossObject::thinkDelay,x
    lsr a
    lsr a
    cmp a:BossObject::thinkDelay,x
    bcc @faceTarget
@restAnim:
    lda #$0018
    cmp a:SetupObject::animScript,x
    beq @keepAnim
    jsr SetupObj_SetAnimation
@keepAnim:
    rts
@cooldown:
    dec a:Jabberwocky::cooldown,x
    bra @restAnim
@faceTarget:
    lda a:SetupObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    asl a
    tax
    lda f:Jabberwocky_FacingAnims,x
    ldx z:<setupCurObject
    sta z:<bossTemp
    and #$000F
    clc
    adc #$0018
    cmp a:SetupObject::animScript,x
    beq @done
    jsr SetupObj_SetAnimation
    lda a:SetupObject::flags,x
    and #$FF3F
    sta z:<(bossTemp+2)
    lda z:<(bossTemp+1)
    and #$00C0
    ora z:<(bossTemp+2)
    sta a:SetupObject::flags,x
@done:
    rts

; 8 words, one per direction: low nibble = animation offset, bits 14-15 = flip bits for flags.
Jabberwocky_FacingAnims:
    .word $0004, $0003, $0001, $4003, $4004, $0002, $0002, $0002

; Jabberwocky decision, once frameCounter passes thinkDelay (then reset): target distance
; (SetupObj_GetTargetDistance16) < 8 and 7 times in 8: cooldown 8, attack entry $60-$63 at random,
; the head on the target's side (head1 when the target's x >= own x, else head0) gets JABBERHEAD_LUNGE
; and the target slot. Else: cooldown $20, both heads JABBERHEAD_RETURN; then 2 times in 3 sets
; targetSlot = 4 and fires (Jabberwocky_FireAtTarget: $09 for the Jabberwocky, $00 or $1B at random for
; the Hydra); otherwise casts $0107 while hp > hpMax / 4, $020B when lower (Jabberwocky_CastSpell).
Jabberwocky_Decide:
    ldx z:<setupCurObject
    lda a:BossObject::thinkDelay,x
    cmp a:SetupObject::frameCounter,x
    bcc @decide
    rts
@decide:
    stz a:SetupObject::frameCounter,x
    lda a:SetupObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    ldx z:<setupCurObject
    .a16
    cmp #$0008
    bcs @rangedAttack
    lda #$0007
    jsr SetupRng_Range
    ldx z:<setupCurObject
    cmp #$0000
    beq @rangedAttack
    lda #$0008
    sta a:Jabberwocky::cooldown,x
    lda #$0003
    jsr SetupRng_Range
    clc
    adc #$0060
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    lda a:SetupObject::targetSlot,x
    asl a
    xba
    clc
    adc #$E000
    tay
    lda a:Actor::xPos,y
    cmp a:SetupObject::mapX,x
    bcc @targetLeft
    ldy a:Jabberwocky::head1,x
    lda #JABBERHEAD_LUNGE
    sta a:JabberHead::command,y
    lda a:SetupObject::targetSlot,x
    sta a:SetupObject::targetSlot,y
    rts
@targetLeft:
    ldy a:Jabberwocky::head0,x
    lda #JABBERHEAD_LUNGE
    sta a:JabberHead::command,y
    lda a:SetupObject::targetSlot,x
    sta a:SetupObject::targetSlot,y
    rts
@rangedAttack:
    lda #$0020
    sta a:Jabberwocky::cooldown,x
    ldy a:Jabberwocky::head0,x
    lda #JABBERHEAD_RETURN
    sta a:JabberHead::command,y
    ldy a:Jabberwocky::head1,x
    sta a:JabberHead::command,y
    lda #$0002
    jsr SetupRng_Range
    sta z:<bossTemp
    ldx z:<setupCurObject
    cmp #$0000
    beq @castSpell
    lda #$0004
    sta a:SetupObject::targetSlot,x
    lda a:SetupObject::spawnParam,x
    bne @hydraShot
    lda #$0009
    jsr Jabberwocky_FireAtTarget
    rts
@hydraShot:
    dec z:<bossTemp
    lda z:<bossTemp
    beq @secondShot
    lda #$0000
    bra @fire
@secondShot:
    lda #$001B
@fire:
    jsr Jabberwocky_FireAtTarget
    rts
@castSpell:
    lda a:Actor::hpMax,x
    lsr a
    lsr a
    cmp a:Actor::hp,x
    bcs @lowHpSpell
    lda #$0107
    jsr Jabberwocky_CastSpell
    rts
@lowHpSpell:
    lda #$020B
    jsr Jabberwocky_CastSpell
    rts

; Loads attack entry A and spawns projectile kind A (SetupObj_SpawnProjectile) at self, no offset
; (setupScratch+0 / +2 = 0), toward the character in targetSlot.
Jabberwocky_FireAtTarget:
    sta z:<bossTemp
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    ldy a:SetupObject::targetSlot,x
    stz z:<setupScratch
    stz z:<(setupScratch+2)
    lda z:<bossTemp
    jsr SetupObj_SpawnProjectile
    rts

; Prepares spell A (low byte = spell, high byte = target mode; SetupObj_SetSpellTargets) and sets
; setupPendingCaster = self; with 0 MP it pulls its return address and so returns from its caller.
Jabberwocky_CastSpell:
    ldx z:<setupCurObject
    sta z:<bossTemp
    sep #$20
    .a8
    lda a:Actor::mp,x
    rep #$20
    .a16
    beq @noMp
    lda z:<bossTemp
    jsr SetupObj_SetSpellTargets
    lda z:<setupCurObject
    sta a:setupPendingCaster
    rts
@noMp:
    pla
    rts

; hpThreshold = hp - hpMax / 2 (Jabberwocky) or hp - hpMax / 6 (Hydra), at least 0, with the
; hardware divider: the hp at which a head is lost next. In: X = body record.
Jabberwocky_SetHpThreshold:
    lda a:Actor::hpMax,x
    sta f:WRDIVL
    sep #$20
    .a8
    lda a:SetupObject::spawnParam,x
    bne @hydraDivisor
    lda #$02
    bra @divide
@hydraDivisor:
    lda #$06
@divide:
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    rep #$20
    .a16
    lda a:Actor::hp,x
    sec
    sbc f:RDDIVL
    bpl @storeThreshold
    lda #$0000
@storeThreshold:
    sta a:Jabberwocky::hpThreshold,x
    rts

; Damage check (X = body). When hp has fallen to hpThreshold (non-zero): new threshold
; (Jabberwocky_SetHpThreshold), params+10 saved in savedValue, and a head that is not lost withers
; (JABBERHEAD_WITHER): head0 first when the compared x is >= own x, else head1 first, then head0 again;
; all lost: the hit check below. The x is read at 7E:0002 + $200 * targetSlot (the actors base is never
; added: an original slip). Otherwise, when SetupObj_TakeHitReaction reports a hit, both heads get
; JABBERHEAD_RECOIL. When status bit 15 (dead) is set, both heads get JABBERHEAD_DIE and the update
; handler becomes Jabberwocky_DeathUpdate, state 0.
Jabberwocky_CheckDamage:
    ldx z:<setupCurObject
    lda a:Jabberwocky::hpThreshold,x
    beq @checkHit
    cmp a:Actor::hp,x
    bcc @checkHit
    jsr Jabberwocky_SetHpThreshold
    lda a:SetupObject::params+10,x
    sta a:Jabberwocky::savedValue,x
    ldx z:<setupCurObject
    lda a:SetupObject::targetSlot,x
    asl a
    xba
    tay
    lda a:Actor::xPos,y
    cmp a:SetupObject::mapX,x
    bcc @tryHead1
    ldy a:Jabberwocky::head0,x
    lda a:JabberHead::lost,y
    bmi @tryHead1
    .a16
    lda #JABBERHEAD_WITHER
    sta a:JabberHead::command,y
    bra @checkDead
@tryHead1:
    ldy a:Jabberwocky::head1,x
    lda a:JabberHead::lost,y
    bmi @tryHead0
    lda #JABBERHEAD_WITHER
    sta a:JabberHead::command,y
    bra @checkDead
@tryHead0:
    ldy a:Jabberwocky::head0,x
    lda a:JabberHead::lost,y
    bmi @checkHit
    lda #JABBERHEAD_WITHER
    sta a:JabberHead::command,y
    bra @checkDead
@checkHit:
    jsr SetupObj_TakeHitReaction
    bcc @checkDead
    ldx z:<setupCurObject
    ldy a:Jabberwocky::head0,x
    lda #JABBERHEAD_RECOIL
    sta a:JabberHead::command,y
    ldy a:Jabberwocky::head1,x
    sta a:JabberHead::command,y
@checkDead:
    ldx z:<setupCurObject
    lda a:Actor::status,x
    bmi @dead
    rts
@dead:
    ldy a:Jabberwocky::head0,x
    lda #JABBERHEAD_DIE
    sta a:JabberHead::command,y
    ldy a:Jabberwocky::head1,x
    sta a:JabberHead::command,y
    lda #.loword(Jabberwocky_DeathUpdate)
    sta a:SetupObject::updateHandler,x
    stz a:SetupObject::state,x
    rts

; Jabberwocky death handler: dispatches state (Jabberwocky_DeathStates).
Jabberwocky_DeathUpdate:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(Jabberwocky_DeathStates),x)

; Death states of the body (3 words): SetupObj_CheckDefeated, SetupObj_DeathExplosions,
; SetupObj_DeathFade. The third word is also entry 0 of JabberHead_CommandHandlers (never used).
Jabberwocky_DeathStates:
    .addr .loword(SetupObj_CheckDefeated)
    .addr .loword(SetupObj_DeathExplosions)

; Word table indexed by 2 * JabberHead::command (JabberHead_TakeCommand; entry 0 overlaps the body's
; last death state): 1 StartIdle, 2 StartRecoil, 3 StartLunge, 4 WaitBodyDeath, 5 StartReturn,
; 6 StartWither (JABBERHEAD_* constants).
JabberHead_CommandHandlers:
    .addr .loword(SetupObj_DeathFade)
    .addr .loword(JabberHead_StartIdle)
    .addr .loword(JabberHead_StartRecoil)
    .addr .loword(JabberHead_StartLunge)
    .addr .loword(JabberHead_WaitBodyDeath)
    .addr .loword(JabberHead_StartReturn)
    .addr .loword(JabberHead_StartWither)

; First update handler of a head (also after it regrows): clears its motion, offsets, lost flag, history
; index and weapon box, slotState 1, update handler JabberHead_StartIdle; clears the 128 words of neck
; history at jabberNeckHistory + $200 * headIndex and builds the sprite pieces. In: X = head. Carry clear.
JabberHead_Start:
    stz a:SetupObject::animDelay,x
    stz a:JabberHead::lost,x
    stz a:JabberHead::velocityX,x
    stz a:JabberHead::velocityY,x
    stz a:SetupObject::weaponBoxOffset,x
    stz a:SetupObject::weaponBoxSize,x
    stz a:JabberHead::offsetX,x
    stz a:JabberHead::offsetY,x
    stz a:JabberHead::historyIndex,x
    .a16
    lda #$0001
    sta a:Actor::slotState,x
    lda #.loword(JabberHead_StartIdle)
    sta a:SetupObject::updateHandler,x
    .i16
    ldy #$0080
@clearHistory:
    lda a:JabberHead::headIndex,x
    xba
    asl a
    tax
    lda #$0000
@clearWord:
    sta a:.loword(jabberNeckHistory),x
    inx
    inx
    dey
    bne @clearWord
    ldx z:<setupCurObject
    jsr JabberHead_BuildPieces
    clc
    rts

; Rest offset of each head from the body: x word for head 0 / 1 (2 bytes, with ...Y overlapping).
JabberHead_RestOffsetX:
    .word $FC00

; Rest offset table, y words (head 0 / 1) and further words read with the head index.
JabberHead_RestOffsetY:
    .word $E800, $0400, $E800

; Command 6 (head lost): lost = $FFFF, no action handler, step 0, update handler JabberHead_Wither; regrow timer
; $40 for the Hydra, $FFFF for the Jabberwocky (65535 frames). Falls through into JabberHead_Wither.
JabberHead_StartWither:
    dec a:JabberHead::lost,x
    stz a:SetupObject::actionHandler,x
    stz a:JabberHead::step,x
    .a16
    lda #.loword(JabberHead_Wither)
    sta a:SetupObject::updateHandler,x
    ldy a:JabberHead::body,x
    lda a:SetupObject::spawnParam,y
    bne @regrowTimer
    lda #$FFFF
    sta a:JabberHead::timer,x
    bra JabberHead_Wither
@regrowTimer:
    lda #$0040
    sta a:JabberHead::timer,x

; Withering head: each frame writes tile words of a sequence $1AA4 + step, capped at $1AAA, 2 lower per piece,
; into pieces 5 down to 0 (setupCurPieces + $14 backward) while the value stays >= $xA4; step + 2 per
; frame, sound $15; when all 6 are written the update handler becomes JabberHead_WaitRegrow. A pending
; JABBERHEAD_DIE is obeyed, any other command dropped. Carry clear.
JabberHead_Wither:
    .a16
    lda #$1AA4
    clc
    adc a:JabberHead::step,x
    sta z:<bossTemp
    lda z:<setupCurPieces
    clc
    adc #$0014
    tax
    .i16
    ldy #$0006
@nextPiece:
    lda z:<bossTemp
    and #$01FF
    cmp #$00AA
    bcc @useStep
    lda #$1AAA
    bra @storeTile
@useStep:
    lda z:<bossTemp
@storeTile:
    sta a:SpritePiece::tile+1,x
    lda z:<bossTemp
    sec
    sbc #$0002
    sta z:<bossTemp
    and #$01FF
    cmp #$00A4
    bcc @advance
    dex
    dex
    dex
    dex
    dey
    bne @nextPiece
    ldx z:<setupCurObject
    lda #.loword(JabberHead_WaitRegrow)
    sta a:SetupObject::updateHandler,x
@advance:
    ldx z:<setupCurObject
    inc a:JabberHead::step,x
    inc a:JabberHead::step,x
    lda #$0015
    ldx #$000F
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
    lda a:JabberHead::command,x
    cmp #$0004
    bne @done
    jsr JabberHead_TakeCommand
@done:
    stz a:JabberHead::command,x
    clc
    rts

; Lost head: piece count 0 (nothing drawn) and counts timer down; at 0 the head regrows (update handler
; JabberHead_Start, lost cleared, new body hp threshold; X is left on the body, so that frame's command
; test and clear hit the body record's byte $81). Obeys JABBERHEAD_DIE, drops other commands.
JabberHead_WaitRegrow:
    ldy z:<setupCurPieces
    .a16
    lda #$0000
    sta a:PieceList::count,y
    dec a:JabberHead::timer,x
    bne @checkCommand
    lda #.loword(JabberHead_Start)
    sta a:SetupObject::updateHandler,x
    stz a:JabberHead::lost,x
    lda a:JabberHead::body,x
    tax
    jsr Jabberwocky_SetHpThreshold
@checkCommand:
    lda a:JabberHead::command,x
    cmp #$0004
    bne @done
    jsr JabberHead_TakeCommand
@done:
    stz a:JabberHead::command,x
    clc
    rts

; Command 2 (body hit): action handler JabberHead_Recoil, step 0, handler JabberHead_Wait.
JabberHead_StartRecoil:
    .a16
    lda #.loword(JabberHead_Recoil)
    sta a:SetupObject::actionHandler,x
    stz a:JabberHead::step,x
    lda #.loword(JabberHead_Wait)
    sta a:SetupObject::updateHandler,x
    stz a:SetupObject::stateTimer,x

; Head handler that only waits (the action handler moves the head). Carry clear.
JabberHead_Wait:
    clc
    rts

; Recoil action handler: after $40 frames, or as soon as the body's status bits 0-1 are clear, the update
; handler becomes JabberHead_StartLunge (the body's frameCounter past half its thinkDelay) or
; JabberHead_StartIdle. Every frame: every 32 steps picks a new sway point as velocity, shows the
; head tile of the step (JabberHead_DirectionTiles), moves, updates the neck and opens the mouth.
JabberHead_Recoil:
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0040
    beq @endRecoil
    ldy a:JabberHead::body,x
    lda a:Actor::status,y
    bit #$0003
    bne @sway
@endRecoil:
    ldy a:JabberHead::body,x
    lda a:BossObject::thinkDelay,y
    lsr a
    cmp a:SetupObject::frameCounter,y
    bcs @idle
    lda #.loword(JabberHead_StartLunge)
    sta a:SetupObject::updateHandler,x
    bra @sway
@idle:
    lda #.loword(JabberHead_StartIdle)
    sta a:SetupObject::updateHandler,x
@sway:
    lda a:JabberHead::step,x
    bit #$001F
    bne @showTile
    jsr JabberHead_PickSwayTarget
    lda a:JabberHead::targetX,x
    sta a:JabberHead::velocityX,x
    lda a:JabberHead::targetY,x
    sta a:JabberHead::velocityY,x
@showTile:
    lda a:JabberHead::step,x
    inc a
    sta a:JabberHead::step,x
    lsr a
    and #$000E
    tax
    lda f:JabberHead_DirectionTiles,x
    ldx z:<setupCurObject
    sta a:JabberHead::headTile,x
    jsr JabberHead_ApplyVelocity
    jsr JabberHead_UpdateNeck
    jsr JabberHead_OpenMouth
    clc
    rts

; Command 4 (body dying): no action handler; frees the head (carry set) once the body reaches death
; state 2.
JabberHead_WaitBodyDeath:
    stz a:SetupObject::actionHandler,x
    ldy a:JabberHead::body,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0002
    bne @done
    sec
    rts
@done:
    clc
    rts

; Command 3: aims a lunge at the character in targetSlot from the head record's mapX / mapY plus the signed
; high bytes of offsetX / offsetY (Math_Angle256): targetX/Y = 8 * cos / sin (the push), velocity =
; -4 * cos / sin (a short pull-back first); action handler JabberHead_Lunge, update handler
; JabberHead_LungeUpdate, into which it falls through.
JabberHead_StartLunge:
    lda a:SetupObject::targetSlot,x
    asl a
    xba
    clc
    .a16
    adc #$E000
    tay
    lda a:Actor::xPos,y
    sta z:<mathOperandA
    lda a:Actor::yPos,y
    sta z:<mathOperandB
    lda a:JabberHead::offsetX,x
    php
    xba
    and #$00FF
    plp
    bpl @addX
    ora #$FF00
@addX:
    clc
    adc a:SetupObject::mapX,x
    sta z:<mathResult
    lda a:JabberHead::offsetY,x
    php
    xba
    and #$00FF
    plp
    bpl @addY
    ora #$FF00
@addY:
    clc
    adc a:SetupObject::mapY,x
    sta z:<mathRemainder
    jsr Math_Angle256
    asl a
    asl a
    sta z:<(bossTemp+2)
    jsr Math_Cos
    pha
    ldx z:<setupCurObject
    asl a
    asl a
    asl a
    sta a:JabberHead::targetX,x
    pla
    eor #$FFFF
    inc a
    asl a
    asl a
    sta a:JabberHead::velocityX,x
    lda z:<(bossTemp+2)
    jsr Math_Sin
    ldx z:<setupCurObject
    pha
    asl a
    asl a
    asl a
    sta a:JabberHead::targetY,x
    pla
    eor #$FFFF
    inc a
    asl a
    asl a
    sta a:JabberHead::velocityY,x
    lda #.loword(JabberHead_Lunge)
    sta a:SetupObject::actionHandler,x
    lda #.loword(JabberHead_LungeUpdate)
    sta a:SetupObject::updateHandler,x
    stz a:SetupObject::stateTimer,x

; Head handler during a lunge: keeps facing the target. Carry clear.
JabberHead_LungeUpdate:
    jsr JabberHead_FaceTarget
    clc
    rts

; Lunge action handler: advances the neck history, places the head at the neck base, follows the neck,
; rebuilds the pieces, opens the mouth, arms the bite box and steers toward the lunge push (targetX/Y).
; When |offsetX| or |offsetY| reaches $3800: closes the mouth, clears target and velocity, update
; handler JabberHead_StartReturn, takes a pending command and clears the weapon box; otherwise only
; takes a pending command (which can cut the lunge short).
JabberHead_Lunge:
    lda a:JabberHead::historyIndex,x
    inc a
    .a16
    and #$000F
    sta a:JabberHead::historyIndex,x
    jsr JabberHead_PlaceAtNeckBase
    jsr JabberHead_FollowNeck
    jsr JabberHead_BuildPieces
    jsr JabberHead_OpenMouth
    jsr JabberHead_ArmBite
    jsr JabberHead_SteerToTarget
    .i16
    ldy #$0002
@nextAxis:
    lda a:JabberHead::offsetX,x
    bpl @testLimit
    eor #$FFFF
    inc a
@testLimit:
    cmp #$3800
    bcs @reachedEnd
    inx
    inx
    dey
    bne @nextAxis
    ldx z:<setupCurObject
    jsr JabberHead_TakeCommand
    rts
@reachedEnd:
    ldx z:<setupCurObject
    jsr JabberHead_CloseMouth
    stz a:JabberHead::targetY,x
    stz a:JabberHead::targetX,x
    stz a:JabberHead::velocityX,x
    stz a:JabberHead::velocityY,x
    lda #.loword(JabberHead_StartReturn)
    sta a:SetupObject::updateHandler,x
    jsr JabberHead_TakeCommand
    stz a:SetupObject::weaponBoxSize,x
    rts

; Command 5 / end of a lunge: action handler JabberHead_Return, update handler JabberHead_WaitReturn,
; stateTimer 0; falls through into JabberHead_WaitReturn.
JabberHead_StartReturn:
    .a16
    lda #.loword(JabberHead_Return)
    sta a:SetupObject::actionHandler,x
    lda #.loword(JabberHead_WaitReturn)
    sta a:SetupObject::updateHandler,x
    stz a:SetupObject::stateTimer,x

; Head handler while returning: after 16 frames handler JabberHead_StartIdle. Carry clear.
JabberHead_WaitReturn:
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0010
    bcc @done
    lda #.loword(JabberHead_StartIdle)
    sta a:SetupObject::updateHandler,x
@done:
    clc
    rts

; Return action handler: updates the neck (JabberHead_UpdateNeck), then velocity = (rest offset for
; headIndex - offset) / 16 on both axes and moves (JabberHead_ApplyVelocity). Carry clear.
JabberHead_Return:
    jsr JabberHead_UpdateNeck
    ldx z:<setupCurObject
    lda a:JabberHead::headIndex,x
    asl a
    asl a
    tax
    lda f:JabberHead_RestOffsetX,x
    sta z:<(bossTemp+2)
    lda f:JabberHead_RestOffsetY,x
    sta z:<bossTemp
    ldx z:<setupCurObject
    lda z:<(bossTemp+2)
    sec
    sbc a:JabberHead::offsetX,x
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    sta a:JabberHead::velocityX,x
    lda z:<bossTemp
    sec
    sbc a:JabberHead::offsetY,x
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    sta a:JabberHead::velocityY,x
    jsr JabberHead_ApplyVelocity
    clc
    rts

; Command 1: action handler JabberHead_Sway, handler JabberHead_WaitIdle (offsetX nudged by 1).
JabberHead_StartIdle:
    inc a:JabberHead::offsetX,x
    .a16
    lda #.loword(JabberHead_Sway)
    sta a:SetupObject::actionHandler,x
    lda #.loword(JabberHead_WaitIdle)
    sta a:SetupObject::updateHandler,x

; Idle head handler: nothing (JabberHead_Sway moves the head). Carry clear.
JabberHead_WaitIdle:
    clc
    rts

; Idle action handler: every 32 frames a new sway point (JabberHead_PickSwayTarget); faces the
; target, updates the neck, steers toward the sway point.
JabberHead_Sway:
    dec a:JabberHead::timer,x
    lda a:JabberHead::timer,x
    .a16
    bit #$001F
    bne @face
    jsr JabberHead_PickSwayTarget
@face:
    jsr JabberHead_FaceTarget
    jsr JabberHead_UpdateNeck
    jsr JabberHead_SteerToTarget
    rts

; Adds velocityX/Y to offsetX/Y (8.8), each axis only while |result| < $5000; skipped while the body
; is in an effect (effectState bits 5-7, except exactly $40).
JabberHead_ApplyVelocity:
    ldx z:<setupCurObject
    ldy a:JabberHead::body,x
    lda a:Actor::effectState,y
    .a16
    and #$00FF
    cmp #$0040
    beq @apply
    bit #$00E0
    beq @apply
    rts
@apply:
    ldx z:<setupCurObject
    .i16
    ldy #$0002
@nextAxis:
    lda a:JabberHead::velocityX,x
    clc
    adc a:JabberHead::offsetX,x
    sta z:<bossTemp
    bpl @testLimit
    eor #$FFFF
    inc a
@testLimit:
    cmp #$5000
    bcs @skipAxis
    lda z:<bossTemp
    sta a:JabberHead::offsetX,x
@skipAxis:
    inx
    inx
    dey
    bne @nextAxis
    ldx z:<setupCurObject
    rts

; Velocity += (target - velocity) / 32 on both axes, then JabberHead_ApplyVelocity.
JabberHead_SteerToTarget:
    ldx z:<setupCurObject
    .i16
    ldy #$0002
@nextAxis:
    lda a:JabberHead::targetX,x
    sec
    sbc a:JabberHead::velocityX,x
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    sta z:<bossTemp
    lda a:JabberHead::velocityX,x
    clc
    adc z:<bossTemp
    sta a:JabberHead::velocityX,x
    inx
    inx
    dey
    bne @nextAxis
    jsr JabberHead_ApplyVelocity
    rts

; Puts the head record at the base of its neck: body x - 6 (head 0) or + 6 (head 1), body y - $20.
JabberHead_PlaceAtNeckBase:
    ldx z:<setupCurObject
    ldy a:JabberHead::body,x
    lda a:JabberHead::headIndex,x
    bne @rightHead
    lda a:SetupObject::mapX,y
    sec
    .a16
    sbc #$0006
    sta a:SetupObject::mapX,x
    bra @setY
@rightHead:
    lda a:SetupObject::mapX,y
    clc
    adc #$0006
    sta a:SetupObject::mapX,x
@setY:
    lda a:SetupObject::mapY,y
    sec
    sbc #$0020
    sta a:SetupObject::mapY,x
    rts

; Finds the nearest character from the head's real position (record + offset high bytes, restored
; after): targetSlot, targetDir, headTile = JabberHead_DirectionTiles[targetDir].
JabberHead_FaceTarget:
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    pha
    lda a:SetupObject::mapY,x
    pha
    lda a:JabberHead::offsetX,x
    php
    xba
    .a16
    and #$00FF
    plp
    bpl @addX
    ora #$FF00
@addX:
    clc
    adc a:SetupObject::mapX,x
    sta a:SetupObject::mapX,x
    lda a:JabberHead::offsetY,x
    php
    xba
    and #$00FF
    plp
    bpl @addY
    ora #$FF00
@addY:
    clc
    adc a:SetupObject::mapY,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:SetupObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    asl a
    tax
    lda f:JabberHead_DirectionTiles,x
    ldx z:<setupCurObject
    sta a:JabberHead::headTile,x
    pla
    sta a:SetupObject::mapY,x
    pla
    sta a:SetupObject::mapX,x
    rts

; 8 words: head tile and attribute word for each 8-way direction.
JabberHead_DirectionTiles:
    .word $3A28, $3A24, $3A20, $7A24, $7A28, $7A24, $7A20, $3A24

; Picks a sway point: angle from the current offset toward the head's rest offset (Math_Angle256)
; plus a random -$40..$3F; targetX = 2 * cos, targetY = sin + random 0-$7F.
JabberHead_PickSwayTarget:
    .a16
    lda #$007F
    jsr SetupRng_Range
    sec
    sbc #$0040
    sta z:<bossTemp
    ldy z:<setupCurObject
    lda a:JabberHead::headIndex,y
    asl a
    asl a
    tax
    lda f:JabberHead_RestOffsetX,x
    sta z:<mathOperandA
    lda f:JabberHead_RestOffsetY,x
    sta z:<mathOperandB
    lda a:JabberHead::offsetX,y
    sta z:<mathResult
    lda a:JabberHead::offsetY,y
    sta z:<mathRemainder
    jsr Math_Angle256
    asl a
    asl a
    clc
    adc z:<bossTemp
    ldx z:<setupCurObject
    sta z:<bossTemp
    jsr Math_Cos
    asl a
    ldx z:<setupCurObject
    sta a:JabberHead::targetX,x
    lda z:<bossTemp
    jsr Math_Sin
    sta z:<bossTemp
    lda #$007F
    jsr SetupRng_Range
    clc
    adc z:<bossTemp
    ldx z:<setupCurObject
    sta a:JabberHead::targetY,x
    rts

; Neck update: advances the history index (16 entries), takes a pending command, places the head at
; the neck base, follows the neck and rebuilds the pieces.
JabberHead_UpdateNeck:
    ldx z:<setupCurObject
    lda a:JabberHead::historyIndex,x
    inc a
    .a16
    and #$000F
    sta a:JabberHead::historyIndex,x
    jsr JabberHead_TakeCommand
    jsr JabberHead_PlaceAtNeckBase
    jsr JabberHead_FollowNeck
    jsr JabberHead_BuildPieces
    rts

; Arms the bite: weapon box at the head's offset (high bytes), size 16 x 16, and registers a hit for
; the body (SetupObj_RegisterHitForParent).
JabberHead_ArmBite:
    ldx z:<setupCurObject
    sep #$20
    .a8
    lda a:JabberHead::offsetX+1,x
    sta a:SetupObject::weaponBoxOffset,x
    lda a:JabberHead::offsetY+1,x
    sta a:SetupObject::weaponBoxOffset+1,x
    lda #$10
    sta a:SetupObject::weaponBoxSize,x
    sta a:SetupObject::weaponBoxSize+1,x
    rep #$20
    .a16
    jsr SetupObj_RegisterHitForParent
    rts

; Sets bit 6 of the head piece's tile word (piece 5 of setupCurPieces): open mouth.
JabberHead_OpenMouth:
    lda z:<setupCurPieces
    clc
    .a16
    adc #$0015
    tay
    lda a:SpritePiece::tile,y
    ora #$0040
    sta a:SpritePiece::tile,y
    rts

; Clears that bit: closed mouth.
JabberHead_CloseMouth:
    lda z:<setupCurPieces
    clc
    .a16
    adc #$0015
    tay
    lda a:SpritePiece::tile,y
    and #$FFBF
    sta a:SpritePiece::tile,y
    rts

; When the head (setupCurObject) has a command: clears the weapon box and action handler at X (the
; head, except on JabberHead_WaitRegrow's regrow frame), consumes the command, sets update handler and
; state to JabberHead_CommandHandlers[command] and closes the mouth. Out: Y = head; X = 2 * command
; when one was taken. Carry clear.
JabberHead_TakeCommand:
    ldy z:<setupCurObject
    lda a:JabberHead::command,y
    bne @haveCommand
    clc
    rts
@haveCommand:
    stz a:SetupObject::weaponBoxSize,x
    stz a:SetupObject::actionHandler,x
    asl a
    tax
    .a16
    lda #$0000
    sta a:JabberHead::command,y
    lda f:JabberHead_CommandHandlers,x
    sta a:SetupObject::updateHandler,y
    sta a:SetupObject::state,y
    jsr JabberHead_CloseMouth
    clc
    rts

; Arithmetic shift right of A by one (keeps the sign). Leaf maths helper.
Math_HalveSigned:
    rol a
    php
    ror a
    plp
    ror a
    rts

; Neck physics: writes the 4 joint positions of the current history entry (jabberNeckHistory + $200 *
; headIndex + 4 * historyIndex + $40 * joint; x, y words): joint 0 = average of the head offset and
; joint 1's previous position, joints 1-2 = average of the previous positions of the two neighbouring
; joints, joint 3 = half of joint 2's previous position (pulled toward the base). "Previous" is the
; history entry before the current one.
JabberHead_FollowNeck:
    ldx z:<setupCurObject
    lda a:JabberHead::headIndex,x
    xba
    asl a
    sta z:<(bossTemp+6)
    lda a:JabberHead::historyIndex,x
    dec a
    bpl @havePrevious
    .a16
    lda #$000F
@havePrevious:
    asl a
    asl a
    sta z:<(bossTemp+8)
    lda a:JabberHead::offsetX,x
    sta z:<bossTemp
    lda a:JabberHead::offsetY,x
    sta z:<(bossTemp+2)
    stz z:<(bossTemp+10)
    bra @testLastJoint
@nextJoint:
    lda z:<(bossTemp+10)
    dec a
    xba
    lsr a
    lsr a
    clc
    adc z:<(bossTemp+6)
    adc z:<(bossTemp+8)
    tay
    lda a:.loword(jabberNeckHistory),y
    sta z:<bossTemp
    lda a:.loword(jabberNeckHistory+2),y
    sta z:<(bossTemp+2)
@testLastJoint:
    lda z:<(bossTemp+10)
    inc a
    cmp #$0004
    bne @average
    lda z:<bossTemp
    jsr Math_HalveSigned
    sta z:<bossTemp
    lda z:<(bossTemp+2)
    jsr Math_HalveSigned
    sta z:<(bossTemp+2)
    bra @storeJoint
@average:
    xba
    lsr a
    lsr a
    clc
    adc z:<(bossTemp+6)
    adc z:<(bossTemp+8)
    tay
    lda a:.loword(jabberNeckHistory),y
    clc
    adc z:<bossTemp
    jsr Math_HalveSigned
    sta z:<bossTemp
    lda a:.loword(jabberNeckHistory+2),y
    clc
    adc z:<(bossTemp+2)
    jsr Math_HalveSigned
    sta z:<(bossTemp+2)
@storeJoint:
    lda z:<(bossTemp+10)
    xba
    lsr a
    lsr a
    sta z:<(bossTemp+4)
    lda a:JabberHead::historyIndex,x
    asl a
    asl a
    clc
    adc z:<(bossTemp+4)
    adc z:<(bossTemp+6)
    tay
    lda z:<bossTemp
    sta a:.loword(jabberNeckHistory),y
    lda z:<(bossTemp+2)
    sta a:.loword(jabberNeckHistory+2),y
    inc z:<(bossTemp+10)
    lda z:<(bossTemp+10)
    cmp #$0004
    bne @nextJoint
    rts

; Builds the 6-piece sprite list of a head at setupCurPieces: the base piece (tile $1AA0 at -8, -9), 4 neck
; pieces (tile $1AA0) at the high bytes - 8 of joints 3 down to 0 of the current history entry, then the
; head (offset high bytes - $10, tile headTile). Out: X = head.
JabberHead_BuildPieces:
    ldy z:<setupCurObject
    lda a:JabberHead::headIndex,y
    xba
    asl a
    sta z:<(bossTemp+6)
    ldx z:<setupCurPieces
    .a16
    lda #$0006
    sta a:PieceList::count,x
    inx
    lda #$F7F8
    sta a:SpritePiece::offsetX,x
    lda #$1AA0
    sta a:SpritePiece::tile,x
    inx
    inx
    inx
    inx
    lda #$0003
    sta z:<(bossTemp+8)
@nextNeckPiece:
    ldy z:<setupCurObject
    lda a:JabberHead::historyIndex,y
    asl a
    asl a
    sta z:<(bossTemp+4)
    lda z:<(bossTemp+8)
    xba
    lsr a
    lsr a
    clc
    adc z:<(bossTemp+4)
    adc z:<(bossTemp+6)
    tay
    sep #$20
    .a8
    lda a:.loword(jabberNeckHistory+1),y
    sec
    sbc #$08
    sta a:SpritePiece::offsetX,x
    lda a:.loword(jabberNeckHistory+3),y
    sec
    sbc #$08
    sta a:SpritePiece::offsetY,x
    rep #$20
    .a16
    lda #$1AA0
    sta a:SpritePiece::tile,x
    inx
    inx
    inx
    inx
    dec z:<(bossTemp+8)
    bpl @nextNeckPiece
    ldy z:<setupCurObject
    sep #$20
    .a8
    lda a:JabberHead::offsetX+1,y
    sec
    sbc #$10
    sta a:SpritePiece::offsetX,x
    lda a:JabberHead::offsetY+1,y
    sec
    sbc #$10
    sta a:SpritePiece::offsetY,x
    rep #$20
    .a16
    lda a:JabberHead::headTile,y
    sta a:SpritePiece::tile,x
    ldx z:<setupCurObject
    rts
