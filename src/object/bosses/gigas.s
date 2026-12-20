; object/bosses/gigas.s
; C2:62B8-C2:6501
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Gigas_Init, Gigas_ChooseIdleList, Gigas_ChooseAttack, Gigas_OnDeath, Gigas_ChaseTarget
.export Gigas_SpawnOrbs

; Gigas_Record Init hook: currentAction 1, mode 0.
Gigas_Init:
    .a16
    lda #$0001
    sta a:BossObject::currentAction,x
    stz a:BossObject::mode,x
    rts

; Gigas_Record ChooseIdleList hook: right after an attack (mode != 0, cleared here) a 1-in-2 roll, then
; (also when that fails, or not after an attack) a 1-in-5 roll; either success picks a random
; character slot 0-2 as target and returns Gigas_IdleList04. Otherwise targets the nearest character and
; returns the list for its 4-way direction (Gigas_IdleList01 for odd directions, Gigas_IdleList02 / Gigas_IdleList03
; by bit 1).
Gigas_ChooseIdleList:
    lda a:BossObject::mode,x
    beq @rollOneInFive
    stz a:BossObject::mode,x
    .a16
    lda #$0001
    jsr SetupRng_Range
    beq @randomTarget
@rollOneInFive:
    lda #$0004
    jsr SetupRng_Range
    bne @nearestTarget
@randomTarget:
    lda #$0002
    jsr SetupRng_Range
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    lda #.loword(Gigas_IdleList04)
    rts
@nearestTarget:
    ldx z:<setupCurObject
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:BossObject::targetDir,x
    bit #$0001
    beq @evenDir
    lda #.loword(Gigas_IdleList01)
    rts
@evenDir:
    bit #$0002
    bne @dirBit1
    lda #.loword(Gigas_IdleList02)
    rts
@dirBit1:
    lda #.loword(Gigas_IdleList03)
    rts

; Gigas_Record ChooseAttack hook: mode = $FFFF; targets the nearest character; at 4-way direction 1 and
; distance class < 3: the list for spawnParam at Gigas_CloseAttackLists. Else one time in three
; the list for spawnParam at Gigas_ChanceAttackLists; otherwise a random one of two lists for spawnParam 0 (Gigas_AttackListsParam0) or 1
; (Gigas_AttackListsParam1), or for spawnParam 2 one of three at Gigas_AttackListsParam2, where Gigas_AttackList06 is only taken when the
; target's status word is clear (else mode 0 and carry set). Carry clear when a list is returned.
Gigas_ChooseAttack:
    ldx z:<setupCurObject
    lda z:<setupAllOnes
    sta a:BossObject::mode,x
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:BossObject::targetDir,x
    .a16
    cmp #$0001
    bne @notNearFacingUp
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistanceClass
    cmp #$0003
    bcs @notNearFacingUp
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    lda f:Gigas_CloseAttackLists,x
    clc
    rts
@notNearFacingUp:
    lda #$0002
    jsr SetupRng_Range
    bne @kindList
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    lda f:Gigas_ChanceAttackLists,x
    clc
    rts
@kindList:
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    bne @notFrost
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:Gigas_AttackListsParam0,x
    clc
    rts
@notFrost:
    cmp #$0002
    beq @thunder
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:Gigas_AttackListsParam1,x
    clc
    rts
@thunder:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:Gigas_AttackListsParam2,x
    cmp #.loword(Gigas_AttackList06)
    bne @done
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    adc #$E000
    tay
    lda a:Actor::status,y
    bne @targetHasStatus
    lda #.loword(Gigas_AttackList06)
@done:
    clc
    rts
@targetHasStatus:
    stz a:BossObject::mode,x
    sec
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Gigas OnDeath hook: nothing.
Gigas_OnDeath:
    rts

; Action step (op $03): targets the nearest character and accelerates toward it in its 8-way direction
; (SetupObj_AccelerateInDirection, setupTemp 4, speed table Gigas_ChaseAccelByDirection), then steps
; with slide (SetupObj_StepWithSlide, no speed).
Gigas_ChaseTarget:
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    .a16
    lda #$0004
    sta z:<setupTemp
    lda #.bankbyte(Gigas_ChaseAccelByDirection) << 8
    sta z:<(setupCallVector+1)
    lda #.loword(Gigas_ChaseAccelByDirection)
    sta z:<setupCallVector
    jsr SetupObj_AccelerateInDirection
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    rts

; Action call (op $10): spawns up to 6 GigasOrb records (flags $A901; stops when no record is free): per
; orb its centre offset (params+6 / +8, from GigasOrb_CenterOffsets), start angles (params /
; params+2, from GigasOrb_StartAnglesX / GigasOrb_StartAnglesY) and params+10 = self.
Gigas_SpawnOrbs:
    lda z:<setupCurObject
    sta z:<setupScratch
    .a16
    lda #$0000
    sta z:<setupTemp
@nextOrb:
    .i16
    ldy #$A901
    ldx #.loword(GigasOrb_Update)
    jsr SetupObj_Allocate
    bcs @done
    txy
    lda z:<setupTemp
    asl a
    asl a
    tax
    lda f:GigasOrb_CenterOffsets,x
    sta a:SetupObject::params+6,y
    lda f:GigasOrb_CenterOffsets+2,x
    sta a:SetupObject::params+8,y
    lda z:<setupTemp
    asl a
    tax
    lda f:GigasOrb_StartAnglesX,x
    sta a:SetupObject::params,y
    lda f:GigasOrb_StartAnglesY,x
    sta a:SetupObject::params+2,y
    lda z:<setupScratch
    sta a:SetupObject::params+10,y
    inc z:<setupTemp
    lda z:<setupTemp
    cmp #$0006
    bne @nextOrb
@done:
    rts

; Handler of a Gigas orb: frees itself (carry set) when the Gigas (params+10) is dead (status bit 15);
; else dispatches state (GigasOrb_States).
GigasOrb_Update:
    ldy a:SetupObject::params+10,x
    lda a:Actor::status,y
    bmi @parentDead
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(GigasOrb_States),x)
@parentDead:
    sec
    rts

; States of GigasOrb_Update: Start, Expand, Hold, Shrink.
GigasOrb_States:
    .addr .loword(GigasOrb_Start)
    .addr .loword(GigasOrb_Expand)
    .addr .loword(GigasOrb_Hold)
    .addr .loword(GigasOrb_Shrink)

; GigasOrb state 0: animation $C0, slotState 1, radius (params+4) 1; state + 1, falls into Expand.
GigasOrb_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$00C0
    jsr SetupObj_SetAnimation
    lda #$0001
    sta a:Actor::slotState,x
    sta a:SetupObject::params+4,x

; GigasOrb state 1: radius + 4 per frame while it stays below $50, circling; then state + 1, stateTimer 0,
; falling through into GigasOrb_Hold.
GigasOrb_Expand:
    ldx z:<setupCurObject
    jsr GigasOrb_AdvanceAngles
    ldx z:<setupCurObject
    lda a:SetupObject::params+4,x
    clc
    .a16
    adc #$0004
    cmp #$0050
    bcs @startHold
    sta a:SetupObject::params+4,x
    jsr GigasOrb_Place
    clc
    rts
@startHold:
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x

; GigasOrb state 2: circles at full radius for $50 frames, then state + 1 and falls through into
; GigasOrb_Shrink.
GigasOrb_Hold:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0050
    bcs @startShrink
    jsr GigasOrb_AdvanceAngles
    ldx z:<setupCurObject
    jsr GigasOrb_Place
    clc
    rts
@startShrink:
    inc a:SetupObject::state,x

; GigasOrb state 3: radius - 4 per frame while circling; frees itself (carry set) below 0.
GigasOrb_Shrink:
    ldx z:<setupCurObject
    jsr GigasOrb_AdvanceAngles
    ldx z:<setupCurObject
    lda a:SetupObject::params+4,x
    sec
    .a16
    sbc #$0004
    bmi @free
    sta a:SetupObject::params+4,x
    jsr GigasOrb_Place
    clc
    rts
@free:
    sec
    rts

; Advances the orb's angles (params + $2A, params+2 + $20) and returns their sine in setupScratch and
; cosine in setupScratch+2 (Math_Sin / Math_Cos): different speeds give a looping (Lissajous) path.
; In: X = orb.
GigasOrb_AdvanceAngles:
    lda a:SetupObject::params,x
    clc
    .a16
    adc #$002A
    sta a:SetupObject::params,x
    jsr Math_Sin
    sta z:<setupScratch
    ldx z:<setupCurObject
    lda a:SetupObject::params+2,x
    clc
    adc #$0020
    sta a:SetupObject::params+2,x
    jsr Math_Cos
    sta z:<(setupScratch+2)
    rts

; Places the orb: Gigas position + centre offset + radius * sin (x) / radius * cos (y), 8.8 products
; (Math_MultiplySigned16).
GigasOrb_Place:
    lda a:SetupObject::params+10,x
    tax
    lda a:SetupObject::mapX,x
    sta z:<(setupScratch+4)
    lda a:SetupObject::mapY,x
    sta z:<(setupScratch+6)
    ldx z:<setupCurObject
    lda a:SetupObject::params+4,x
    sta z:<mathOperandA
    lda z:<setupScratch
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    ldx z:<setupCurObject
    clc
    adc a:SetupObject::params+6,x
    adc z:<(setupScratch+4)
    sta a:SetupObject::mapX,x
    lda a:SetupObject::params+4,x
    sta z:<mathOperandA
    lda z:<(setupScratch+2)
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    ldx z:<setupCurObject
    clc
    adc a:SetupObject::params+8,x
    adc z:<(setupScratch+6)
    sta a:SetupObject::mapY,x
    rts
