; bosses/mech_rider.s
; C2:70B3-C2:74F9
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export MechRider_Init, MechRider_ChooseIdleList, MechRider_ChooseAttack, MechRider_OnDeath
.export MechRider_SetShotPalette, MechRider_DeathStart, MechRider_DeathExplosions
.export MechRider_DeathFade, MechRider_AlignWithTargetRow, MechRider_TestNearTargetX
.export MechRider_StepWithSlide, MechRider_StartBob, MechRider_Bob, MechRider_SpawnShot

; MechRider_Record Init hook: z $20; for spawnParam 2 clears BossObject::extraStates (no extra death states).
MechRider_Init:
    .a16
    lda #$0020
    sta a:SetupObject::z,x
    lda a:SetupObject::spawnParam,x
    cmp #$0002
    bne @done
    stz a:BossObject::extraStates,x
@done:
    rts

; MechRider_Record ChooseIdleList hook: targets the character in the nearest row (MechRider_TargetNearestRow);
; by side (target x left / right of self) and whether the target is 0-$1F above self in y:
; MechRider_IdleList02 / MechRider_IdleList04 (left) or MechRider_IdleList01 / MechRider_IdleList03 (right).
MechRider_ChooseIdleList:
    jsr MechRider_TargetNearestRow
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:Actor::yPos,y
    sta z:<targetCharY
    lda a:Actor::xPos,y
    sta z:<targetCharX
    sec
    sbc a:SetupObject::mapX,x
    bpl @targetRight
    lda a:SetupObject::mapY,x
    sec
    sbc z:<targetCharY
    sta z:<targetRise
    bmi @leftNotAbove
    cmp #$0020
    bcs @leftNotAbove
    lda #.loword(MechRider_IdleList02)
    rts
@leftNotAbove:
    lda #.loword(MechRider_IdleList04)
    rts
@targetRight:
    lda a:SetupObject::mapY,x
    sec
    sbc z:<targetCharY
    sta z:<targetRise
    bmi @rightNotAbove
    cmp #$0020
    bcs @rightNotAbove
    lda #.loword(MechRider_IdleList01)
    rts
@rightNotAbove:
    lda #.loword(MechRider_IdleList03)
    rts

; MechRider_Record ChooseAttack hook: targets the nearest row, Y = target actor (also in attackTargetActor), then
; by spawnParam (MechRider_AttackRoutines).
MechRider_ChooseAttack:
    jsr MechRider_TargetNearestRow
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sty z:<attackTargetActor
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    jmp (.loword(MechRider_AttackRoutines),x)

; Word table: attack routines for the first, second and third Mech Rider fight.
MechRider_AttackRoutines:
    .addr .loword(MechRider_ChooseAttackFirst)
    .addr .loword(MechRider_ChooseAttackSecond)
    .addr .loword(MechRider_ChooseAttackThird)

; Attack for spawnParam 0: target 0-$1F above: list at MechRider_FirstAttackLists (target to the right) or
; MechRider_FirstAttackLists+2; else, when self's Actor::buffs low byte is 0, MechRider_AttackList10, otherwise MechRider_FirstAttackLists+4 / MechRider_FirstAttackLists+6 by side.
; In: Y = target actor. Carry clear.
MechRider_ChooseAttackFirst:
    ldx z:<setupCurObject
    lda a:SetupObject::mapY,x
    sec
    sbc a:Actor::yPos,y
    bmi @notAbove
    .a16
    cmp #$0020
    bcs @notAbove
    lda a:SetupObject::mapX,x
    cmp a:Actor::xPos,y
    bcs @targetLeft
    lda f:MechRider_FirstAttackLists
    clc
    rts
@targetLeft:
    lda f:MechRider_FirstAttackLists+2
    clc
    rts
@notAbove:
    lda a:Actor::buffs,x
    and #$00FF
    bne @hasBuffs
    lda #.loword(MechRider_AttackList10)
    clc
    rts
@hasBuffs:
    lda a:SetupObject::mapX,x
    cmp a:Actor::xPos,y
    bcs @targetLeftBuffed
    lda f:MechRider_FirstAttackLists+4
    clc
    rts
@targetLeftBuffed:
    lda f:MechRider_FirstAttackLists+6
    clc
    rts

; Attack for spawnParam 1: target 0-$1F above: one of three lists by side (MechRider_SecondAboveRightLists target
; to the right, MechRider_SecondAboveLeftLists left); else, when self's Actor::buffs low byte is 0, MechRider_AttackList10; otherwise by side
; MechRider_SecondRightLists / MechRider_SecondLeftLists, choosing between two only at damage level >= 2. In: Y = target actor. Carry clear.
MechRider_ChooseAttackSecond:
    ldx z:<setupCurObject
    lda a:SetupObject::mapY,x
    sec
    sbc a:Actor::yPos,y
    bmi @notAbove
    .a16
    cmp #$0020
    bcs @notAbove
    lda a:SetupObject::mapX,x
    cmp a:Actor::xPos,y
    bcs @aboveLeft
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:MechRider_SecondAboveRightLists,x
    clc
    rts
@aboveLeft:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:MechRider_SecondAboveLeftLists,x
    clc
    rts
@notAbove:
    lda a:Actor::buffs,x
    and #$00FF
    bne @hasBuffs
    lda #.loword(MechRider_AttackList10)
    clc
    rts
@hasBuffs:
    lda a:SetupObject::mapX,x
    cmp a:Actor::xPos,y
    bcs @targetLeft
    jsr SetupObj_GetDamageLevel
    cmp #$0002
    bcc @rightOneList
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:MechRider_SecondRightLists,x
    clc
    rts
@rightOneList:
    lda f:MechRider_SecondRightLists
    clc
    rts
@targetLeft:
    jsr SetupObj_GetDamageLevel
    cmp #$0002
    bcc @leftOneList
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:MechRider_SecondLeftLists,x
    clc
    rts
@leftOneList:
    lda f:MechRider_SecondLeftLists
    clc
    rts

; Attack for spawnParam 2: target 0-$1F above: one of two by side (MechRider_ThirdAboveRightLists right / MechRider_ThirdAboveLeftLists
; left); else without self's COMBAT_FLAG_WALL MechRider_AttackList11; when self's buffs low byte is 0 MechRider_AttackList10;
; otherwise by side and damage level (< 2 / >= 2): right MechRider_ThirdRightLists / MechRider_ThirdRightLists+2, left MechRider_ThirdLeftLists / MechRider_ThirdLeftLists+2.
; In: Y = target actor. Carry clear.
MechRider_ChooseAttackThird:
    ldx z:<setupCurObject
    lda a:SetupObject::mapY,x
    sec
    sbc a:Actor::yPos,y
    bmi @notAbove
    .a16
    cmp #$0020
    bcs @notAbove
    lda a:SetupObject::mapX,x
    cmp a:Actor::xPos,y
    bcs @aboveLeft
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:MechRider_ThirdAboveRightLists,x
    clc
    rts
@aboveLeft:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:MechRider_ThirdAboveLeftLists,x
    clc
    rts
@notAbove:
    lda a:Actor::combatFlags,x
    bit #COMBAT_FLAG_WALL
    bne @hasCombatBit6
    lda #.loword(MechRider_AttackList11)
    clc
    rts
@hasCombatBit6:
    lda a:Actor::buffs,x
    and #$00FF
    bne @hasBuffs
    lda #.loword(MechRider_AttackList10)
    clc
    rts
@hasBuffs:
    lda a:SetupObject::mapX,x
    cmp a:Actor::xPos,y
    bcs @targetLeft
    jsr SetupObj_GetDamageLevel
    cmp #$0002
    bcc @rightLowDamage
    lda f:MechRider_ThirdRightLists+2
    clc
    rts
@rightLowDamage:
    lda f:MechRider_ThirdRightLists
    clc
    rts
@targetLeft:
    jsr SetupObj_GetDamageLevel
    cmp #$0002
    bcc @leftLowDamage
    lda f:MechRider_ThirdLeftLists+2
    clc
    rts
@leftLowDamage:
    lda f:MechRider_ThirdLeftLists
    clc
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Mech Rider OnDeath hook: nothing.
MechRider_OnDeath:
    rts

; Action call: palette row 15 = $58.
MechRider_SetShotPalette:
    .i16
    ldx #$000F
    .a16
    lda #$0058
    jsr Setup_SetPaletteRow
    rts

; Death state 4 (MechRider_ExtraStates; spawnParam 0 and 1 only, spawnParam 2 has none): waits until self
; has no effect; then state + 1, animation $10A, mirroring from mode (flags bit 6 = mode != 0, bits 7 and
; 10 cleared), palette rows shifted down one byte, SetupObj_StartDeath. Carry clear.
MechRider_DeathStart:
    ldx z:<setupCurObject
    lda a:Actor::effectState,x
    .a16
    and #$00FF
    bne @done
    inc a:SetupObject::state,x
    lda #$010A
    jsr SetupObj_SetAnimation
    lda a:BossObject::mode,x
    bne @mirrored
    lda a:SetupObject::flags,x
    and #$FFFF ^ (SETUPOBJ_HFLIP|SETUPOBJ_VFLIP|SETUPOBJ_MAP_COLLISION)
    sta a:SetupObject::flags,x
    bra @shiftRows
@mirrored:
    lda a:SetupObject::flags,x
    and #$FFFF ^ (SETUPOBJ_HFLIP|SETUPOBJ_VFLIP|SETUPOBJ_MAP_COLLISION)
    ora #SETUPOBJ_HFLIP
    sta a:SetupObject::flags,x
@shiftRows:
    sep #$20
    .a8
    lda a:SetupObject::paletteRows+1,x
    sta a:SetupObject::paletteRows,x
    stz a:SetupObject::paletteRows+1,x
    stz a:SetupObject::paletteRows+2,x
    rep #$20
    .a16
    jsr SetupObj_StartDeath
@done:
    clc
    rts

; Death state 5: at frame $18 triggers event $7F8 and calls Stub_Combat_KillMonster; until frame $30 an explosion at a
; random offset every 4th frame and palette-row cycling; then no shadow, state + 1, animation
; command $8A00.
MechRider_DeathExplosions:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bne @checkExplosions
    lda #$07F8
    jsr SetupObj_TriggerEvent
    ldx z:<setupCurObject
    jsl Stub_Combat_KillMonster
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
@checkExplosions:
    cmp #$0030
    bcs @finished
    and #$0003
    bne @cycle
    jsr SetupObj_SpawnAtRandomOffset
@cycle:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@finished:
    stz a:SetupObject::shadowSize,x
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    lda #$8A00
    jsr Setup_RunAnimCommand
    clc
    rts

; Death states 6 and 7: SetupObj_DeathFadeWithCall.
MechRider_DeathFade:
    jsr SetupObj_DeathFadeWithCall
    rts

; Targets the living character (slotState 1, status bit 15 clear) of slots 0-2 whose y is closest to
; self's y (BossObject::targetSlot; slot 0 when none).
MechRider_TargetNearestRow:
    lda a:SetupObject::mapY,x
    sta z:<rowY
    .a16
    lda #$07FF
    sta z:<bestRowDistance
    stz z:<bestRowSlot
    .i16
    ldy #$0000
@nextCharacter:
    tya
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::slotState,x
    and #$00FF
    cmp #SLOT_ACTIVE
    bne @skipCharacter
    lda a:Actor::status,x
    bmi @skipCharacter
    lda a:Actor::yPos,x
    sec
    sbc z:<rowY
    bpl @compare
    eor z:<setupAllOnes
    inc a
@compare:
    cmp z:<bestRowDistance
    bcs @skipCharacter
    sta z:<bestRowDistance
    sty z:<bestRowSlot
@skipCharacter:
    iny
    cpy #$0003
    bcc @nextCharacter
    ldx z:<setupCurObject
    lda z:<bestRowSlot
    sta a:BossObject::targetSlot,x
    rts

; Action end test (op $04) that also moves: when the target is not 0-$1F above self, steps 2 pixels toward
; its y (SetupObj_StepWithSlide, ySpeed restored to 0) and returns carry clear; carry set when aligned.
MechRider_AlignWithTargetRow:
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:SetupObject::mapY,x
    sec
    sbc a:Actor::yPos,y
    bmi @stepTowardY
    cmp #$0020
    bcc @aligned
@stepTowardY:
    lda a:Actor::yPos,y
    sec
    sbc a:SetupObject::mapY,x
    bmi @stepUp
    lda #$0002
    sta a:SetupObject::ySpeed,x
    bra @step
@stepUp:
    lda #$FFFE
    sta a:SetupObject::ySpeed,x
@step:
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    stz a:SetupObject::ySpeed,x
    clc
    rts
@aligned:
    sec
    rts

; Action end test: carry set when the target is closer than $40 in x.
MechRider_TestNearTargetX:
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    lda a:Actor::xPos,y
    sec
    sbc a:SetupObject::mapX,x
    bpl @compare
    eor z:<setupAllOnes
    inc a
@compare:
    cmp #$0040
    bcc @near
    clc
    rts
@near:
    sec
    rts

; Action move routine: SetupObj_StepWithSlide with A = 0 (slide allowed): steps by xSpeed / ySpeed.
MechRider_StepWithSlide:
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    rts

; Action call: starts the bob: bobCentreY = own y (centre), bobAngle = 0 (angle).
MechRider_StartBob:
    lda a:SetupObject::mapY,x
    sta a:bobCentreY
    stz a:bobAngle
    rts

; Action move routine: y moves toward centre + 32 * sin(angle) (ySpeed = the difference, step with
; slide); angle + $20 per frame.
MechRider_Bob:
    lda a:bobAngle
    jsr Math_Sin
    sta z:<mathOperandA
    .a16
    lda #$0020
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    ldx z:<setupCurObject
    lda z:<(mathResult+1)
    clc
    adc a:bobCentreY
    sec
    sbc a:SetupObject::mapY,x
    sta a:SetupObject::ySpeed,x
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    lda a:bobAngle
    clc
    adc #$0020
    sta a:bobAngle
    rts

; Action call: spawns a MechRiderShot (flags $B801) at own position + (30, -40) with speed (4, -4) (x
; offset and speed negated when mirrored), the same target slot, params = self; palette row 15 = $58.
MechRider_SpawnShot:
    lda a:SetupObject::mapX,x
    sta z:<spawnX
    lda a:SetupObject::mapY,x
    sta z:<spawnY
    lda a:BossObject::targetSlot,x
    sta z:<spawnTargetSlot
    stx z:<spawnParent
    .a16
    lda #$001E
    sta z:<riderShotDx
    lda #$0004
    sta z:<riderShotXSpeed
    lda #$FFFC
    sta z:<riderShotYSpeed
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_HFLIP
    beq @spawn
    lda z:<riderShotDx
    eor z:<setupAllOnes
    inc a
    sta z:<riderShotDx
    lda z:<riderShotXSpeed
    eor z:<setupAllOnes
    inc a
    sta z:<riderShotXSpeed
@spawn:
    lda #$FFD8
    sta z:<riderShotDy
    .i16
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|SETUPOBJ_CELL_TILES|$1
    ldx #.loword(MechRiderShot_Update)
    jsr SetupObj_Allocate
    bcs @done
    lda z:<spawnX
    clc
    adc z:<riderShotDx
    sta a:SetupObject::mapX,x
    lda z:<spawnY
    clc
    adc z:<riderShotDy
    sta a:SetupObject::mapY,x
    lda z:<spawnTargetSlot
    sta a:BossObject::targetSlot,x
    lda z:<riderShotXSpeed
    sta a:SetupObject::xSpeed,x
    lda z:<riderShotYSpeed
    sta a:SetupObject::ySpeed,x
    lda z:<spawnParent
    sta a:SetupObject::params,x
    jsr MechRider_SetShotPalette
@done:
    ldx z:<setupCurObject
    rts

; Handler of the Mech Rider's homing shot: dispatches state (MechRiderShot_States).
MechRiderShot_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(MechRiderShot_States),x)

; States of MechRiderShot_Update: Start, Home, WaitEnd.
MechRiderShot_States:
    .addr .loword(MechRiderShot_Start)
    .addr .loword(MechRiderShot_Home)
    .addr .loword(MechRiderShot_WaitEnd)

; MechRiderShot state 0: animation $104, params+2 0, slotState 1, action handler SetupObj_MoveAndTestMap;
; state + 1. Carry clear.
MechRiderShot_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$0104
    jsr SetupObj_SetAnimation
    stz a:SetupObject::params+2,x
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #.loword(SetupObj_MoveAndTestMap)
    sta a:SetupObject::actionHandler,x
    clc
    rts

; MechRiderShot state 1: accelerates toward the target (maxAxisSpeed 4, table MechRiderShot_AccelByDirection);
; animation and mirroring for the 8-way direction of its speed (Math_Direction8; MechRiderShot_AnimByDirection / MechRiderShot_FlipByDirection); drawn
; at its map y; when SetupObj_TestShotDone says done: explosion animation $15C, unpacks entry $27 to
; RAM, state + 1, no action handler. Carry clear.
MechRiderShot_Home:
    ldx z:<setupCurObject
    lda a:SetupObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    .a16
    lda #$0004
    sta z:<maxAxisSpeed
    lda #.bankbyte(MechRiderShot_AccelByDirection) << 8
    sta z:<(setupCallVector+1)
    lda #.loword(MechRiderShot_AccelByDirection)
    sta z:<setupCallVector
    jsr SetupObj_AccelerateInDirection
    lda a:SetupObject::xSpeed,x
    sta z:<mathOperandA
    lda a:SetupObject::ySpeed,x
    sta z:<mathOperandB
    stz z:<mathResult
    stz z:<mathRemainder
    jsr Math_Direction8
    asl a
    tax
    lda f:MechRiderShot_FlipByDirection,x
    sta z:<shotFlipBits
    lda f:MechRiderShot_AnimByDirection,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    lda a:SetupObject::flags,x
    and #$FFFF ^ (SETUPOBJ_HFLIP|SETUPOBJ_VFLIP)
    ora z:<shotFlipBits
    sta a:SetupObject::flags,x
    lda a:SetupObject::mapY,x
    sta a:Actor::screenY,x
    jsr SetupObj_TestShotDone
    bcs @shotDone
    rts
@shotDone:
    lda #$015C
    jsr SetupObj_SetAnimation
    lda #$0027
    jsr Setup_UnpackEntryToRam
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::actionHandler,x
    clc
    rts

; MechRiderShot state 2: frees the record (carry set) when the animation has ended (animDelay 0).
MechRiderShot_WaitEnd:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @waiting
    sec
    rts
@waiting:
    clc
    rts
