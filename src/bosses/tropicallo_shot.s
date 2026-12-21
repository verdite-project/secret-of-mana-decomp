; bosses/tropicallo_shot.s
; C2:4F7D-C2:5150
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export TropicalloShot_Update, TropicalloBlink_Update

; Handler of Tropicallo's shot: screenY = mapY, TropicalloShot_States[state] (states 1-2 are in bosses).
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
; (bosses), speeds cleared, zSpeed $10, shadow size 1 (SetupObj_SpawnShadow), colour row 15 =
; palette $22 + 3 * the parent's spawnParam (Setup_SetPaletteRow). Carry clear.
TropicalloShot_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$0080
    sta a:SetupObject::z,x
    lda #SLOT_ACTIVE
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

; TropicalloShot state 1 (state table of TropicalloShot_Update, bosses): flies toward the shot's target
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
    sta z:<maxAxisSpeed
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
; params+8 = 1 (shot finished) and frees itself (carry set). X is not reloaded after
; SetupObj_RegisterHitForParent, which returns X = hitCharacter when that character is already in the
; parent's struckMask: animDelay and params+0 are then read at 7E:009E / 7E:00B0 + slot.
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

; TropicalloShot action handler: z += zSpeed (16.16 with zSub / zSpeedSub); on reaching the ground it plays
; sound $1C and reverses zSpeed (bounce); steps on the map by xSpeed / ySpeed (SetupObj_StepWithSlide, A = 0)
; and pulls zSpeed down by 1 (gravity). In: X = self.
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
; Never runs: the blinker is spawned only by Tropicallo_SpawnBlink, which nothing calls.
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
; Never runs: the blinker is spawned only by Tropicallo_SpawnBlink, which nothing calls.
TropicalloBlink_ShowFirst:
    ldx z:<setupCurObject
    lda a:SetupObject::params+4,x
    tax
    lda a:SetupObject::state,x
    .a16
    cmp #TROPICALLO_START_THROW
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
; Never runs: the blinker is spawned only by Tropicallo_SpawnBlink, which nothing calls.
TropicalloBlink_ShowSecond:
    ldx z:<setupCurObject
    lda a:SetupObject::params+4,x
    tax
    lda a:SetupObject::state,x
    .a16
    cmp #TROPICALLO_START_THROW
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
