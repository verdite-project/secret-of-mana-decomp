; object/bosses/spring_beak.s
; C2:66A0-C2:6B1B
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export SpringBeak_Init, SpringBeak_ChooseIdleList, SpringBeak_ChooseAttack, SpringBeak_OnDeath
.export SpringBeak_RotateColors, SpringBeak_StartLeap, SpringBeak_SnapToLeapPoint, SpringBeak_Fly
.export SpringBeak_TestLanded

; SpringBeak_Record Init hook: frame bank C7, z $80, mode 0; spawns two SpringBeakPart records (flags $3821,
; params = self, params+2 = 0 / 1; allocation failure is not checked); setupAnimCommandActor = $FFFF.
SpringBeak_Init:
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0080
    sta a:SetupObject::z,x
    stz a:BossObject::mode,x
    stx z:<setupScratch
    .i16
    ldy #$3821
    ldx #.loword(SpringBeakPart_Update)
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::params,x
    stz a:SetupObject::params+2,x
    ldy #$3821
    ldx #.loword(SpringBeakPart_Update)
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::params,x
    lda #$0001
    sta a:SetupObject::params+2,x
    lda z:<setupAllOnes
    sta a:setupAnimCommandActor
    rts

; Spring Beak ChooseIdleList hook: by mode bits 4-7 (SpringBeak_IdleListRoutines).
SpringBeak_ChooseIdleList:
    lda a:BossObject::mode,x
    lsr a
    lsr a
    lsr a
    lsr a
    asl a
    tax
    jmp (.loword(SpringBeak_IdleListRoutines),x)

; Word table: idle-list routines for mode bits 4-7 = 0, 1, 2.
SpringBeak_IdleListRoutines:
    .addr .loword(SpringBeak_IdleListMode0)
    .addr .loword(SpringBeak_IdleListMode1)
    .addr .loword(SpringBeak_IdleListMode2)

; Idle list (mode bits 4-7 = 0): targets the nearest character (8 directions); one time in two the list for
; targetDir at SpringBeak_IdleListsByDirection, else one of six at SpringBeak_RandomIdleLists.
SpringBeak_IdleListMode0:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    .a16
    lda #$0001
    jsr SetupRng_Range
    bne @randomList
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:SpringBeak_IdleListsByDirection,x
    rts
@randomList:
    ldx z:<setupCurObject
    lda #$0005
    jsr SetupRng_Range
    asl a
    tax
    lda f:SpringBeak_RandomIdleLists,x
    rts

; Idle list (mode bits 4-7 = 1): targets the nearest character; one time in two the list for targetDir
; (SpringBeak_IdleListsByDirection), else the list for mode bits 0-3 at SpringBeak_IdleListsByMode.
SpringBeak_IdleListMode1:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    .a16
    lda #$0001
    jsr SetupRng_Range
    bne @modeList
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:SpringBeak_IdleListsByDirection,x
    rts
@modeList:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    and #$000F
    asl a
    tax
    lda f:SpringBeak_IdleListsByMode,x
    ldx z:<setupCurObject
    rts

; Idle list (mode bits 4-7 = 2): targets the nearest character; one time in two the list for targetDir
; (SpringBeak_IdleListsByDirection), else SpringBeak_IdleList15.
SpringBeak_IdleListMode2:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    .a16
    lda #$0001
    jsr SetupRng_Range
    bne @fixedList
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:SpringBeak_IdleListsByDirection,x
    rts
@fixedList:
    lda #.loword(SpringBeak_IdleList15)
    rts

; Spring Beak ChooseAttack hook: targets the nearest character, then by spawnParam
; (SpringBeak_AttackRoutines).
SpringBeak_ChooseAttack:
    jsr SetupObj_TargetNearestDir8
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    jmp (.loword(SpringBeak_AttackRoutines),x)

; Word table: attack routines for spawnParam 0 (Spring Beak) and 1 (Axe Beak).
SpringBeak_AttackRoutines:
    .addr .loword(SpringBeak_ChooseAttackSpring)
    .addr .loword(SpringBeak_ChooseAttackAxe)

; Attack for spawnParam 0: one time in three, when the target's status word is clear, one of two lists at
; SpringBeak_SpringStatusAttackLists; else one of four at SpringBeak_SpringAttackLists. Carry clear.
SpringBeak_ChooseAttackSpring:
    .a16
    lda #$0002
    jsr SetupRng_Range
    bne @otherList
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    adc #$E000
    tay
    lda a:Actor::status,y
    bne @otherList
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:SpringBeak_SpringStatusAttackLists,x
    clc
    rts
@otherList:
    lda #$0003
    jsr SetupRng_Range
    asl a
    tax
    lda f:SpringBeak_SpringAttackLists,x
    clc
    rts

; Attack for spawnParam 1: one of seven lists at SpringBeak_AxeAttackLists. Carry clear.
SpringBeak_ChooseAttackAxe:
    .a16
    lda #$0006
    jsr SetupRng_Range
    asl a
    tax
    lda f:SpringBeak_AxeAttackLists,x
    clc
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Spring Beak OnDeath hook: nothing.
SpringBeak_OnDeath:
    rts

; Action step (op $03): rotates five colours of the sprite palette shadow (offsets $CE-$D6) by one place
; toward the lower offset (the first goes to $D6).
SpringBeak_RotateColors:
    lda a:spritePaletteShadow+206
    sta z:<setupScratch
    lda a:spritePaletteShadow+208
    sta a:spritePaletteShadow+206
    lda a:spritePaletteShadow+210
    sta a:spritePaletteShadow+208
    lda a:spritePaletteShadow+212
    sta a:spritePaletteShadow+210
    lda a:spritePaletteShadow+214
    sta a:spritePaletteShadow+212
    lda z:<setupScratch
    sta a:spritePaletteShadow+214
    rts

; Action call (op $10): starts a leap from the own position (setupScratch / setupScratch+4) to the leap point
; (SpringBeak_GetLeapPoint, Math_UnitVector) and computes the speeds (SpringBeak_ComputeLeapSpeeds).
SpringBeak_StartLeap:
    lda a:SetupObject::mapX,x
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sta z:<(setupScratch+4)
    jsr SpringBeak_GetLeapPoint
    jsr Math_UnitVector
    jsr SpringBeak_ComputeLeapSpeeds
    rts

; Leap point by spawnParam (SpringBeak_LeapPointRoutines). Out: setupScratch+8 / +12 = target x / y.
SpringBeak_GetLeapPoint:
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    jmp (.loword(SpringBeak_LeapPointRoutines),x)

; Word table: leap-point routines for the Spring Beak and the Axe Beak.
SpringBeak_LeapPointRoutines:
    .addr .loword(SpringBeak_GetLeapPointSpring)
    .addr .loword(SpringBeak_GetLeapPointAxe)

; Leap point for spawnParam 0: mode 0: the fixed point at SpringBeak_SpringLeapPoint0 / SpringBeak_SpringLeapPoint0+2; mode bit 5
; clear: the point for mode bits 0-3 at SpringBeak_SpringLeapPoints; set: at SpringBeak_SpringLeapPointsBit5. Out: setupScratch+8 / +12, X = self.
SpringBeak_GetLeapPointSpring:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    bne @modeSet
    lda f:SpringBeak_SpringLeapPoint0
    sta z:<(setupScratch+8)
    lda f:SpringBeak_SpringLeapPoint0+2
    sta z:<(setupScratch+12)
    rts
@modeSet:
    .a16
    bit #$0020
    bne @modeBit5
    and #$000F
    asl a
    asl a
    tax
    lda f:SpringBeak_SpringLeapPoints,x
    sta z:<(setupScratch+8)
    lda f:SpringBeak_SpringLeapPoints+2,x
    sta z:<(setupScratch+12)
    ldx z:<setupCurObject
    rts
@modeBit5:
    and #$000F
    asl a
    asl a
    tax
    lda f:SpringBeak_SpringLeapPointsBit5,x
    sta z:<(setupScratch+8)
    lda f:SpringBeak_SpringLeapPointsBit5+2,x
    sta z:<(setupScratch+12)
    ldx z:<setupCurObject
    rts

; Leap point for spawnParam 1: the same with SpringBeak_AxeLeapPoint0, SpringBeak_AxeLeapPoints and SpringBeak_AxeLeapPointsBit5.
SpringBeak_GetLeapPointAxe:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    bne @modeSet
    lda f:SpringBeak_AxeLeapPoint0
    sta z:<(setupScratch+8)
    lda f:SpringBeak_AxeLeapPoint0+2
    sta z:<(setupScratch+12)
    rts
@modeSet:
    .a16
    bit #$0020
    bne @modeBit5
    and #$000F
    asl a
    asl a
    tax
    lda f:SpringBeak_AxeLeapPoints,x
    sta z:<(setupScratch+8)
    lda f:SpringBeak_AxeLeapPoints+2,x
    sta z:<(setupScratch+12)
    ldx z:<setupCurObject
    rts
@modeBit5:
    and #$000F
    asl a
    asl a
    tax
    lda f:SpringBeak_AxeLeapPointsBit5,x
    sta z:<(setupScratch+8)
    lda f:SpringBeak_AxeLeapPointsBit5+2,x
    sta z:<(setupScratch+12)
    ldx z:<setupCurObject
    rts

; Leap speeds for a flight of 60 frames: t = length (setupScratch+24) / 60 (16.16, Math_Divide32); xSpeed /
; ySpeed (with Sub) = t * unit vector (setupScratch+16 / +20, Math_MultiplySigned32); zSpeed =
; |setupGravity| * 30 (half the flight up, half down).
SpringBeak_ComputeLeapSpeeds:
    stz z:<mathOperandA
    lda z:<(setupScratch+24)
    sta z:<(mathOperandA+2)
    .a16
    lda #$003C
    sta z:<mathOperandB
    stz z:<(mathOperandB+2)
    jsr Math_Divide32
    lda z:<mathResult
    sta z:<setupTemp
    sta z:<mathOperandA
    lda z:<(mathResult+2)
    sta z:<(setupTemp+2)
    sta z:<(mathOperandA+2)
    lda z:<(setupScratch+16)
    sta z:<mathOperandB
    lda z:<(setupScratch+18)
    sta z:<(mathOperandB+2)
    jsr Math_MultiplySigned32
    ldx z:<setupCurObject
    lda z:<(mathResult+2)
    sta a:SetupObject::xSpeedSub,x
    lda z:<(mathResult+4)
    sta a:SetupObject::xSpeed,x
    lda z:<setupTemp
    sta z:<mathOperandA
    lda z:<(setupTemp+2)
    sta z:<(mathOperandA+2)
    lda z:<(setupScratch+20)
    sta z:<mathOperandB
    lda z:<(setupScratch+22)
    sta z:<(mathOperandB+2)
    jsr Math_MultiplySigned32
    ldx z:<setupCurObject
    lda z:<(mathResult+2)
    sta a:SetupObject::ySpeedSub,x
    lda z:<(mathResult+4)
    sta a:SetupObject::ySpeed,x
    lda a:setupGravity
    sta z:<mathOperandA
    lda a:setupGravity+2
    sta z:<(mathOperandA+2)
    lda z:<(mathOperandA+2)
    bpl @gravityAbs
    sec
    lda z:<setupZero
    sbc z:<mathOperandA
    sta z:<mathOperandA
    lda z:<setupZero
    sbc z:<(mathOperandA+2)
    sta z:<(mathOperandA+2)
@gravityAbs:
    lda #$001E
    sta z:<mathOperandB
    stz z:<(mathOperandB+2)
    jsr Math_Multiply32
    ldx z:<setupCurObject
    lda z:<mathResult
    sta a:SetupObject::zSpeedSub,x
    lda z:<(mathResult+2)
    sta a:SetupObject::zSpeed,x
    rts

; Action call: puts self exactly on the leap point, by spawnParam (SpringBeak_SnapRoutines).
SpringBeak_SnapToLeapPoint:
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    jmp (.loword(SpringBeak_SnapRoutines),x)

; Word table: snap routines for the Spring Beak and the Axe Beak.
SpringBeak_SnapRoutines:
    .addr .loword(SpringBeak_SnapToLeapPointSpring)
    .addr .loword(SpringBeak_SnapToLeapPointAxe)

; Spring Beak: map position = its leap point (same choice as SpringBeak_GetLeapPointSpring).
SpringBeak_SnapToLeapPointSpring:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    bne @modeSet
    lda f:SpringBeak_SpringLeapPoint0
    sta a:SetupObject::mapX,x
    lda f:SpringBeak_SpringLeapPoint0+2
    sta a:SetupObject::mapY,x
    rts
@modeSet:
    .a16
    bit #$0020
    bne @modeBit5
    and #$000F
    asl a
    asl a
    tax
    lda f:SpringBeak_SpringLeapPoints,x
    sta z:<setupScratch
    lda f:SpringBeak_SpringLeapPoints+2,x
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
    rts
@modeBit5:
    and #$000F
    asl a
    asl a
    tax
    lda f:SpringBeak_SpringLeapPointsBit5,x
    sta z:<setupScratch
    lda f:SpringBeak_SpringLeapPointsBit5+2,x
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
    rts

; Axe Beak: map position = its leap point (same choice as SpringBeak_GetLeapPointAxe).
SpringBeak_SnapToLeapPointAxe:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    bne @modeSet
    lda f:SpringBeak_AxeLeapPoint0
    sta a:SetupObject::mapX,x
    lda f:SpringBeak_AxeLeapPoint0+2
    sta a:SetupObject::mapY,x
    rts
@modeSet:
    .a16
    bit #$0020
    bne @modeBit5
    and #$000F
    asl a
    asl a
    tax
    lda f:SpringBeak_AxeLeapPoints,x
    sta z:<setupScratch
    lda f:SpringBeak_AxeLeapPoints+2,x
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
    rts
@modeBit5:
    and #$000F
    asl a
    asl a
    tax
    lda f:SpringBeak_AxeLeapPointsBit5,x
    sta z:<setupScratch
    lda f:SpringBeak_AxeLeapPointsBit5+2,x
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
    rts

; Leap move routine: z += zSpeed (32-bit) but not below $80 (its flying height; speeds cleared there);
; zSpeed += setupGravity; SetupObj_MoveSubpixelWithCollision.
SpringBeak_Fly:
    lda a:SetupObject::zSpeedSub,x
    clc
    adc a:SetupObject::zSub,x
    sta a:SetupObject::zSub,x
    lda a:SetupObject::zSpeed,x
    adc a:SetupObject::z,x
    sta a:SetupObject::z,x
    .a16
    cmp #$0080
    bcs @addGravity
    stz a:SetupObject::zSub,x
    lda #$0080
    sta a:SetupObject::z,x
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

; Leap end test: when z is back at or below $81 sets z = $80, clears zSub and the action handler and
; returns carry set; carry clear while higher.
SpringBeak_TestLanded:
    lda a:SetupObject::z,x
    bmi @landed
    .a16
    cmp #$0081
    bcs @inAir
@landed:
    stz a:SetupObject::actionHandler,x
    stz a:SetupObject::zSub,x
    lda #$0080
    sta a:SetupObject::z,x
    sec
    rts
@inAir:
    clc
    rts

; Handler of the two Spring Beak parts: dispatches state (SpringBeakPart_States).
SpringBeakPart_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SpringBeakPart_States),x)

; States of SpringBeakPart_Update: Start, Run.
SpringBeakPart_States:
    .addr .loword(SpringBeakPart_Start)
    .addr .loword(SpringBeakPart_Run)

; SpringBeakPart state 0: frame bank C7, slotState 1, state + 1, animation $14A, action handler
; SpringBeakPart_FollowParent; falls into Run.
SpringBeakPart_Start:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0001
    sta a:Actor::slotState,x
    inc a:SetupObject::state,x
    lda #$014A
    jsr SetupObj_SetAnimation
    lda #.loword(SpringBeakPart_FollowParent)
    sta a:SetupObject::actionHandler,x

; SpringBeakPart state 1: copies the parent's mirroring (flags bit 6); when the low byte of the parent's
; pieceYOffset changes (kept in params+4) looks it up in the 4 bytes of SpringBeakPart_FrameKeys and sets
; the matching animation from SpringBeakPart_Anims (not found: entry 4, the word after the four); frees
; itself (carry set) once the parent's state is 6 or more.
SpringBeakPart_Run:
    ldx z:<setupCurObject
    ldy a:SetupObject::params,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0006
    bcs @free
    ldy a:SetupObject::params,x
    lda a:SetupObject::flags,y
    and #$0040
    sta z:<setupScratch
    lda a:SetupObject::flags,x
    and #$FFBF
    ora z:<setupScratch
    sta a:SetupObject::flags,x
    sep #$20
    .a8
    lda a:SetupObject::pieceYOffset,y
    cmp a:SetupObject::params+4,x
    beq @done
    sta a:SetupObject::params+4,x
    .i16
    ldx #$0000
@nextKey:
    cmp f:SpringBeakPart_FrameKeys,x
    beq @setAnim
    inx
    cpx #$0004
    bcc @nextKey
@setAnim:
    rep #$20
    .a16
    txa
    asl a
    tax
    lda f:SpringBeakPart_Anims,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
@done:
    rep #$20
    clc
    rts
@free:
    sec
    rts

; 4 bytes: parent frame values (pieceYOffset) that select a part animation.
SpringBeakPart_FrameKeys:
    .byte $00, $06, $0C, $12

; 5 words: part animation for each frame key (the 5th when none matched).
SpringBeakPart_Anims:
    .word $0150, $014F, $014E, $014D, $0000

; SpringBeakPart action handler: position = parent + offset for the part index (SpringBeakPart_Offsets,
; x negated when the parent is mirrored) + the parent's pieceYOffset on y; same z and layer; part 0
; is drawn 8 lines in front (screenY + 8), part 1 8 behind.
SpringBeakPart_FollowParent:
    ldx z:<setupCurObject
    ldy a:SetupObject::params,x
    lda a:SetupObject::params+2,x
    asl a
    asl a
    tax
    lda a:SetupObject::mapX,y
    sta z:<setupScratch
    lda a:SetupObject::mapY,y
    sta z:<(setupScratch+2)
    lda a:SetupObject::z,y
    sta z:<(setupScratch+4)
    lda a:Actor::screenY,y
    sta z:<(setupScratch+6)
    lda f:SpringBeakPart_Offsets,x
    sta z:<(setupScratch+8)
    lda f:SpringBeakPart_OffsetsY,x
    sta z:<(setupScratch+10)
    lda a:SetupObject::flags,y
    .a16
    bit #$0040
    beq @notMirrored
    lda z:<(setupScratch+8)
    eor z:<setupAllOnes
    inc a
    sta z:<(setupScratch+8)
@notMirrored:
    ldx z:<setupCurObject
    sep #$20
    .a8
    stz z:<(setupScratch+13)
    lda a:SetupObject::pieceYOffset,y
    sta z:<(setupScratch+12)
    rep #$20
    .a16
    lda z:<setupScratch
    clc
    adc z:<(setupScratch+8)
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    clc
    adc z:<(setupScratch+10)
    adc z:<(setupScratch+12)
    sta a:SetupObject::mapY,x
    lda z:<(setupScratch+4)
    sta a:SetupObject::z,x
    lda a:Actor::layerFlags,y
    sta a:Actor::layerFlags,x
    lda a:SetupObject::params+2,x
    bne @part1Behind
    lda z:<(setupScratch+6)
    clc
    adc #$0008
    bra @storeScreenY
@part1Behind:
    lda z:<(setupScratch+6)
    sec
    sbc #$0008
@storeScreenY:
    sta a:Actor::screenY,x
    rts

; x, y offset words of the two Spring Beak parts from the body (stride 4).
SpringBeakPart_Offsets:
    .word $FFF6

; The y words of SpringBeakPart_Offsets.
SpringBeakPart_OffsetsY:
    .word $000C, $0006
    .word $0008
