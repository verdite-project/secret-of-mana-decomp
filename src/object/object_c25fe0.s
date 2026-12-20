; object/object_c25fe0.s
; C2:5FE0-C2:6FE9
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export BitingLizard_DeathStart, BitingLizard_DeathFlicker, BitingLizard_DeathEnd, BitingLizard_Init
.export BitingLizard_ChooseIdleList, BitingLizard_ChooseAttack, BitingLizard_ChooseHitList
.export BitingLizard_OnDeath, BitingLizard_LoadAttack, BitingLizard_TestNearTarget
.export SetupObj_SetRandomSpeed, BitingLizard_GrabTarget, SetupObj_SwallowTarget
.export BitingLizard_SpitTarget, BitingLizard_ReleaseTarget, BitingLizard_LoadLizardStats
.export BitingLizard_RestorePalette, Gigas_Init, Gigas_ChooseIdleList, Gigas_ChooseAttack
.export Gigas_OnDeath, Gigas_ChaseTarget, Gigas_SpawnOrbs, Hexas_Init, Hexas_ChooseIdleList
.export Hexas_ChooseAttack, Hexas_OnDeath, Hexas_SetPaletteRow15, Hexas_StepWithSlide
.export Hexas_StartRowFade, SpringBeak_Init, SpringBeak_ChooseIdleList, SpringBeak_ChooseAttack
.export SpringBeak_OnDeath, SpringBeak_RotateColors, SpringBeak_StartLeap
.export SpringBeak_SnapToLeapPoint, SpringBeak_Fly, SpringBeak_TestLanded, Vampire_Init
.export Vampire_ChooseIdleList, Vampire_ChooseAttack, Vampire_OnDeath, Vampire_SpawnShot
.export Vampire_SpawnEffect, Vampire_GrabTarget, Vampire_ReleaseTarget, Vampire_Rise
.export Vampire_TestRisen, Vampire_AccelerateTowardTarget, Vampire_SteerTowardTarget, DarkLich_Init
.export DarkLich_ChooseIdleList, DarkLich_ChooseAttack, DarkLich_ChooseHitList, DarkLich_OnDeath
.export DarkLich_BlendLayer2, DarkLich_RestoreLayers, DarkLich_FadeRowsToZero
.export DarkLich_FadeRowsToGlow, DarkLich_FadeRowsToNormal

; Biting Lizard death state 4 (BitingLizard_ExtraStates, BossObject::extraStates): death animation $AE,
; state + 1, stateTimer 0, lets a held target go (BitingLizard_ReleaseTarget); falls through into
; BitingLizard_DeathWaitKill.
BitingLizard_DeathStart:
    ldx z:<setupCurObject
    .a16
    lda #$00AE
    jsr SetupObj_SetAnimation
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    jsr BitingLizard_ReleaseTarget

; Death state 5: after $24 frames triggers the defeat event (SetupObj_TriggerEvent) and calls
; Stub_Combat_KillMonster, state + 1. Carry clear.
BitingLizard_DeathWaitKill:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0024
    bne @done
    stz a:SetupObject::stateTimer,x
    inc a:SetupObject::state,x
    lda a:SetupObject::defeatEvent,x
    jsr SetupObj_TriggerEvent
    ldx z:<setupCurObject
    jsl Stub_Combat_KillMonster
@done:
    clc
    rts

; Death state 6: after $18 frames sets drawFlags bit 2 and removes the shadow; state + 1.
BitingLizard_DeathFlicker:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @done
    stz a:SetupObject::stateTimer,x
    inc a:SetupObject::state,x
    lda a:SetupObject::drawFlags,x
    ora #$0004
    sta a:SetupObject::drawFlags,x
    stz a:SetupObject::shadowSize,x
@done:
    clc
    rts

; Death state 7: after another $18 frames frees the record (carry set).
BitingLizard_DeathEnd:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @waiting
    sec
    rts
@waiting:
    clc
    rts

; BitingLizard_Record Init hook: frame bank C7, mode = spawnParam (0 tadpole form, 1 lizard form),
; sizeIndex $10. In: X = self. Executed (coverage).
BitingLizard_Init:
    jsr SetupObj_SelectFrameBankC7
    lda a:SetupObject::spawnParam,x
    sta a:BossObject::mode,x
    .a16
    lda #$0010
    sta a:SetupObject::sizeIndex,x
    rts

; Record 5 ChooseIdleList hook: by mode (BitingLizard_IdleListRoutines). Executed (coverage).
BitingLizard_ChooseIdleList:
    lda a:BossObject::mode,x
    asl a
    tax
    jmp (.loword(BitingLizard_IdleListRoutines),x)

; Word table: idle-list routines for mode 0 (tadpole), 1 (lizard), 2 (holding a target).
BitingLizard_IdleListRoutines:
    .addr .loword(BitingLizard_IdleListMode0)
    .addr .loword(BitingLizard_IdleListMode1)
    .addr .loword(BitingLizard_IdleListMode2)

; Idle list in mode 0: BitingLizard_IdleList01 while damage level < 2; at half hp mode 1 and BitingLizard_IdleList02 (the change
; into the lizard form; its stats come from BitingLizard_LoadLizardStats).
BitingLizard_IdleListMode0:
    ldx z:<setupCurObject
    jsr SetupObj_GetDamageLevel
    .a16
    cmp #$0002
    bcs @halfHp
    lda #.loword(BitingLizard_IdleList01)
    rts
@halfHp:
    ldx z:<setupCurObject
    lda #$0001
    sta a:BossObject::mode,x
    lda #.loword(BitingLizard_IdleList02)
    rts

; Idle list in mode 1: targets the nearest character (SetupObj_TargetNearestDir4); closer than 3 tiles the
; list for targetDir at BitingLizard_NearLists unless it equals params (the current list), then
; the one at BitingLizard_IdleLists; at 3 tiles the one at BitingLizard_IdleLists; farther the one at BitingLizard_FarIdleLists. Out: A = list.
BitingLizard_IdleListMode1:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0003
    bcs @notNear
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:BitingLizard_NearLists,x
    ldx z:<setupCurObject
    cmp a:SetupObject::params,x
    beq @secondList
    rts
@notNear:
    cmp #$0004
    bcs @farList
@secondList:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:BitingLizard_IdleLists,x
    rts
@farList:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:BitingLizard_FarIdleLists,x
    rts

; Unreferenced: returns the list for targetDir at Unused_BitingLizard_IdleLists, a fourth table after the three
; that BitingLizard_IdleListMode1 reads; no table entry points at the routine.
Unused_BitingLizard_IdleListByDir:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Unused_BitingLizard_IdleLists,x
    rts

; Idle list in mode 2 (holding a target): BitingLizard_IdleList11.
BitingLizard_IdleListMode2:
    .a16
    lda #.loword(BitingLizard_IdleList11)
    rts

; Record 5 ChooseAttack hook: by mode (BitingLizard_AttackRoutines). Executed (coverage).
BitingLizard_ChooseAttack:
    lda a:BossObject::mode,x
    asl a
    tax
    jmp (.loword(BitingLizard_AttackRoutines),x)

; Word table: attack routines for mode 0, 1, 2.
BitingLizard_AttackRoutines:
    .addr .loword(BitingLizard_AttackMode0)
    .addr .loword(BitingLizard_AttackMode1)
    .addr .loword(BitingLizard_AttackMode2)

; Attack in mode 0: list BitingLizard_AttackList05, carry clear.
BitingLizard_AttackMode0:
    .a16
    lda #.loword(BitingLizard_AttackList05)
    clc
    rts

; Attack in mode 1: near (distance class < 2) one time in three the list for targetDir at
; BitingLizard_NearLists. Otherwise, at distance class < 4, when SetupObj_TestAlignedWith returns
; carry clear, self is on screen (x $40-$BF, y $40-$9F), on the target's layer and the target is free
; (no effect, no displayFlags, reaction not $24): mode 2 and the grab list for targetDir at BitingLizard_GrabLists.
; Else at damage level >= 2 BitingLizard_AttackList06 (spawnParam 0) or BitingLizard_AttackList11 (1), carry clear; otherwise
; carry set (no attack).
BitingLizard_AttackMode1:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistanceClass
    .a16
    cmp #$0002
    bcs @tryGrab
    lda #$0002
    jsr SetupRng_Range
    bne @notClose
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:BitingLizard_NearLists,x
    clc
    rts
@notClose:
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistanceClass
@tryGrab:
    cmp #$0004
    bcs @noGrab
    lda a:BossObject::targetSlot,x
    jsr SetupObj_TestAlignedWith
    bcs @noGrab
    lda a:Actor::screenX,x
    cmp #$0040
    bcc @noGrab
    cmp #$00C0
    bcs @noGrab
    lda a:Actor::screenY,x
    cmp #$0040
    bcc @noGrab
    cmp #$00A0
    bcs @noGrab
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    adc #$E000
    tay
    lda a:Actor::layerFlags,y
    cmp a:Actor::layerFlags,x
    bne @noGrab
    lda a:Actor::effectState,y
    bne @noGrab
    lda a:Actor::displayFlags,y
    bne @noGrab
    lda a:Actor::reaction,y
    cmp #$0024
    beq @noGrab
    lda #$0002
    sta a:BossObject::mode,x
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:BitingLizard_GrabLists,x
    clc
    rts
@noGrab:
    jsr SetupObj_GetDamageLevel
    cmp #$0002
    bcc @noAttack
    lda a:SetupObject::spawnParam,x
    bne @spawnParam1
    lda #.loword(BitingLizard_AttackList06)
    clc
    rts
@spawnParam1:
    lda #.loword(BitingLizard_AttackList11)
    clc
    rts
@noAttack:
    sec
    rts

; Attack in mode 2: list BitingLizard_IdleList01, carry clear.
BitingLizard_AttackMode2:
    .a16
    lda #.loword(BitingLizard_IdleList01)
    clc
    rts

; BitingLizard_Record ChooseHitList hook: the list for mode at BitingLizard_HitListsByMode.
BitingLizard_ChooseHitList:
    lda a:BossObject::mode,x
    asl a
    tax
    lda f:BitingLizard_HitListsByMode,x
    rts

; Record 5 OnDeath hook: lets a held target go.
BitingLizard_OnDeath:
    jsr BitingLizard_ReleaseTarget
    rts

; Action call: loads special attack $25 (spawnParam 0) or $26 (spawnParam 1).
BitingLizard_LoadAttack:
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    bne @spawnParam1
    .a16
    lda #$0025
    jsl Stub_Stats_LoadAttackRecord
    rts
@spawnParam1:
    lda #$0026
    jsl Stub_Stats_LoadAttackRecord
    rts

; Action end test: carry set for spawnParam 1, or when the nearest character is closer than 4 tiles.
; In: X = self. Executed (coverage).
BitingLizard_TestNearTarget:
    lda a:SetupObject::spawnParam,x
    bne @done
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcc @done
    clc
    rts
@done:
    sec
    rts

; Action call (op $10): xSpeed and ySpeed each random -1, 0 or 1 (SetupRng_Range 2, minus 1). The local
; randomYSpeed entry makes only the y part random and takes x from setupScratch. Executed (coverage).
SetupObj_SetRandomSpeed:
    .a16
    lda #$0002
    jsr SetupRng_Range
    dec a
    sta z:<setupScratch
@randomYSpeed:
    lda #$0002
    jsr SetupRng_Range
    dec a
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda z:<setupScratch
    sta a:SetupObject::xSpeed,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::ySpeed,x
    rts

; Action call (op $10): when the target is free (no effect, displayFlags clear, reaction not $24) puts it
; into reaction $24 (status bit 0, flinchTimer $20); otherwise skips the next list byte
; (actionListNext + 1) and goes back to mode 1. In: X = self.
BitingLizard_GrabTarget:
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
    bne @notFree
    lda a:Actor::displayFlags,y
    bne @notFree
    lda a:Actor::reaction,y
    cmp #$24
    beq @notFree
    lda #$24
    sta a:Actor::reaction,y
    lda #$01
    ora a:Actor::status,y
    sta a:Actor::status,y
    lda #$20
    sta a:Actor::flinchTimer,y
    rep #$20
    .a16
    rts
@notFree:
    rep #$20
    inc z:<actionListNext
    lda #$0001
    sta a:BossObject::mode,x
    rts

; Action call (op $10) and step (op $03), also called by Aegagropilon_SwallowTarget: when the target
; shows animation $A4 (grabbed) and has no effect and no displayFlags, hides it (displayFlags bit 7),
; status bit 0, flinchTimer $20. In: X = self. Out: Y = target actor.
SetupObj_SwallowTarget:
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
    bne @done
    lda a:Actor::animId,y
    cmp #$A4
    bne @done
    lda a:Actor::displayFlags,y
    bne @done
    lda #$80
    ora a:Actor::displayFlags,y
    sta a:Actor::displayFlags,y
    lda #$01
    ora a:Actor::status,y
    sta a:Actor::status,y
    lda #$20
    sta a:Actor::flinchTimer,y
@done:
    rep #$20
    .a16
    rts

; Spits the target out: mode 1; reaction $0E unless the target has an effect or self's status bit 7
; is set; flinchTimer 1, displayFlags bit 7 cleared (visible again).
BitingLizard_SpitTarget:
    .a16
    lda #$0001
    sta a:BossObject::mode,x
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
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

; Lets the target go (flinchTimer 1, visible again) and restores palette and music
; (BitingLizard_RestorePalette).
BitingLizard_ReleaseTarget:
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sep #$20
    .a8
    lda #$01
    sta a:Actor::flinchTimer,y
    lda #$7F
    and a:Actor::displayFlags,y
    sta a:Actor::displayFlags,y
    rep #$20
    .a16
    jsr BitingLizard_RestorePalette
    rts

; Action call: re-initialises self's stats as monster type $7A (Biting Lizard, Stub_Stats_InitActor):
; the Tonpole's grown-up form.
BitingLizard_LoadLizardStats:
    ldx z:<setupCurObject
    .a16
    lda #$007A
    jsl Stub_Stats_InitActor
    rts

; Sets palette $31 + 2 * spawnParam into self's palette row (low byte of paletteRows; Setup_SetPaletteRow)
; and plays song 4.
BitingLizard_RestorePalette:
    ldx z:<setupCurObject
    lda a:SetupObject::paletteRows,x
    .a16
    and #$00FF
    tay
    lda a:SetupObject::spawnParam,x
    asl a
    clc
    adc #$0031
    tyx
    jsr Setup_SetPaletteRow
    lda #$0004
    jsr Setup_PlaySong
    rts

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

; Hexas_Record Init hook: z $3F; spawns the HexasPart record (flags $B901, its params = self; allocation
; failure is not checked). X is then left on the new part, so the following mode clear and the load of
; special attack $64 (Stub_Stats_LoadAttackRecord) are done with X = the part.
Hexas_Init:
    .a16
    lda #$003F
    sta a:SetupObject::z,x
    .i16
    ldy #$B901
    ldx #.loword(HexasPart_Update)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:SetupObject::params,x
    stz a:BossObject::mode,x
    lda #$0064
    jsl Stub_Stats_LoadAttackRecord
    rts

; Hexas_Record ChooseIdleList hook: targets the nearest character (8 directions); closer than 6 tiles the
; list for targetDir at Hexas_NearIdleLists, 8 or more at Hexas_FarIdleLists, else Hexas_IdleList05.
Hexas_ChooseIdleList:
    jsr SetupObj_TargetNearestDir8
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0006
    bcs @notNear
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Hexas_NearIdleLists,x
    rts
@notNear:
    cmp #$0008
    bcc @middleList
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:Hexas_FarIdleLists,x
    rts
@middleList:
    lda #.loword(Hexas_IdleList05)
    rts

; Hexas_Record ChooseAttack hook: targets the nearest character; one time in three, when mode bit 15 is
; set, a random one of five lists (Hexas_RandomAttackLists) unless its number equals the low byte of
; mode; otherwise by the low byte of mode (Hexas_AttackRoutines). Carry clear.
Hexas_ChooseAttack:
    jsr SetupObj_TargetNearestDir8
    .a16
    lda #$0002
    jsr SetupRng_Range
    bne @byMode
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    bit #$8000
    beq @byMode
    lda a:BossObject::mode,x
    and #$00FF
    sta z:<bossTemp
    lda #$0004
    jsr SetupRng_Range
    ldx z:<setupCurObject
    cmp z:<bossTemp
    beq @byMode
    asl a
    tax
    lda f:Hexas_RandomAttackLists,x
    clc
    rts
@byMode:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    and #$00FF
    asl a
    tax
    jmp (.loword(Hexas_AttackRoutines),x)

; Word table: attack routines for mode 0-4.
Hexas_AttackRoutines:
    .addr .loword(Hexas_AttackMode0)
    .addr .loword(Hexas_AttackMode1)
    .addr .loword(Hexas_AttackMode2)
    .addr .loword(Hexas_AttackMode3)
    .addr .loword(Hexas_AttackMode4)

; Attack in mode 0: one of two lists at Hexas_AttackListsMode0.
Hexas_AttackMode0:
    .a16
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:Hexas_AttackListsMode0,x
    clc
    rts

; Attack in mode 1: one of three lists at Hexas_AttackListsMode1.
Hexas_AttackMode1:
    .a16
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:Hexas_AttackListsMode1,x
    clc
    rts

; Attack in mode 2: one of three lists at Hexas_AttackListsMode2.
Hexas_AttackMode2:
    .a16
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:Hexas_AttackListsMode2,x
    clc
    rts

; Attack in mode 3: one of three lists at Hexas_AttackListsMode3.
Hexas_AttackMode3:
    .a16
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:Hexas_AttackListsMode3,x
    clc
    rts

; Attack in mode 4: one of three lists at Hexas_AttackListsMode4.
Hexas_AttackMode4:
    .a16
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:Hexas_AttackListsMode4,x
    clc
    rts
    ; CLC / RTS after the routine's return; nothing refers to it (an end test that never ends).
@unreachedClearCarry:
    clc
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Hexas OnDeath hook: nothing.
Hexas_OnDeath:
    rts

; Action call (op $10): palette $38 into palette row 15 (Setup_SetPaletteRow).
Hexas_SetPaletteRow15:
    .a16
    lda #$0038
    .i16
    ldx #$000F
    jsr Setup_SetPaletteRow
    rts

; Action step (op $03): SetupObj_StepWithSlide without speed (setupZero).
Hexas_StepWithSlide:
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    rts

; Action call (op $10): palette row 14 to palette $78 + mode (paletteRowIds[14] set, then
; SetupObj_SpawnPaletteTask with mode $20); sound $86 (X = $0F).
Hexas_StartRowFade:
    lda a:BossObject::mode,x
    clc
    .a16
    adc #$0078
    .i16
    ldx #$000E
    sep #$20
    .a8
    sta a:paletteRowIds,x
    rep #$20
    .a16
    txy
    tax
    lda #$0020
    jsr SetupObj_SpawnPaletteTask
    lda #$0086
    ldx #$000F
    jsr Setup_PlaySfx
    rts

; Handler of the Hexas part: dispatches state (HexasPart_States).
HexasPart_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(HexasPart_States),x)

; States of HexasPart_Update: Start, FollowParent.
HexasPart_States:
    .addr .loword(HexasPart_Start)
    .addr .loword(HexasPart_FollowParent)

; HexasPart state 0: slotState 1, animation $C7, z 0, state + 1; falls into FollowParent.
HexasPart_Start:
    ldx z:<setupCurObject
    .a16
    lda #$0001
    sta a:Actor::slotState,x
    lda #$00C7
    jsr SetupObj_SetAnimation
    stz a:SetupObject::z,x
    inc a:SetupObject::state,x

; HexasPart state 1: registers hits for the parent; stays at the parent's map position with its
; mirroring (flags bits 6-7) and matches its frame; frees itself (carry set) once the parent reaches
; state 6.
HexasPart_FollowParent:
    ldx z:<setupCurObject
    jsr SetupObj_RegisterHitForParent
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    lda a:SetupObject::state,x
    .a16
    cmp #$0006
    bcs @free
    lda a:SetupObject::mapX,x
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sta z:<(setupScratch+2)
    lda a:SetupObject::pieceXOffset,x
    sta z:<(setupScratch+4)
    lda a:SetupObject::flags,x
    and #$00C0
    sta z:<(setupScratch+6)
    ldx z:<setupCurObject
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
    lda a:SetupObject::flags,x
    and #$FF3F
    ora z:<(setupScratch+6)
    sta a:SetupObject::flags,x
    jsr HexasPart_MatchParentFrame
    clc
    rts
@free:
    sec
    rts

; Looks the low byte of the parent's pieceXOffset (in setupScratch+4) up in the 4 bytes at
; HexasPart_ParentOffsets; when found sets the animation from the word table at HexasPart_AnimByParentOffset for that index
; (carry clear, X = self), else carry set. Runs with 8-bit A and index inside.
HexasPart_MatchParentFrame:
    sep #$30
    .a8
    .i8
    ldx #$00
@nextKey:
    lda f:HexasPart_ParentOffsets,x
    cmp z:<(setupScratch+4)
    beq @found
    inx
    cpx #$04
    bne @nextKey
    rep #$30
    .a16
    .i16
    sec
    rts
@found:
    txa
    rep #$30
    and #$00FF
    asl a
    tax
    lda f:HexasPart_AnimByParentOffset,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    clc
    rts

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

; Vampire_Record Init hook: z $40; with spawnParam non-zero sets flags bits 0-1 (SETUPOBJ_CAMERA_MASK) to 1.
Vampire_Init:
    .a16
    lda #$0040
    sta a:SetupObject::z,x
    lda a:SetupObject::spawnParam,x
    beq @done
    lda a:SetupObject::flags,x
    and #$FFFC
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
Vampire_SpawnShot:
    lda a:SetupObject::mapX,x
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sta z:<(setupScratch+2)
    lda a:BossObject::targetSlot,x
    sta z:<(setupScratch+8)
    stx z:<(setupScratch+10)
    lda a:BossObject::targetDir,x
    asl a
    asl a
    tax
    lda f:VampireShot_SpeedByDirection,x
    sta z:<(setupScratch+4)
    lda f:VampireShot_SpeedByDirection+2,x
    sta z:<(setupScratch+6)
    .i16
    ldy #$A901
    ldx #.loword(VampireShot_Update)
    jsr SetupObj_Allocate
    bcs @done
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sec
    .a16
    sbc #$0020
    sta a:SetupObject::mapY,x
    lda z:<(setupScratch+4)
    sta a:SetupObject::xSpeed,x
    lda z:<(setupScratch+6)
    sta a:SetupObject::ySpeed,x
    lda z:<(setupScratch+8)
    sta a:BossObject::targetSlot,x
    lda z:<(setupScratch+10)
    sta a:SetupObject::params,x
@done:
    rts

; Action call (op $10): spawns a VampireEffect (flags $A920 plus self's flags bits 0-1, the camera bits) at
; the own position and z, params = self; allocation failure is not checked.
Vampire_SpawnEffect:
    lda a:SetupObject::mapX,x
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sta z:<(setupScratch+2)
    lda a:SetupObject::z,x
    sta z:<(setupScratch+4)
    stx z:<(setupScratch+6)
    lda a:SetupObject::flags,x
    .a16
    and #$0003
    ora #$A920
    tay
    .i16
    ldx #.loword(VampireEffect_Update)
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
    lda z:<(setupScratch+4)
    sta a:SetupObject::z,x
    lda z:<(setupScratch+6)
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
    and #$C568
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

; Lets the grabbed target go: y + 2, reaction $0E unless it has an effect, flinchTimer 1.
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
    lda #$0E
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
    lda #$0001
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
    sta z:<setupScratch
    lda f:Vampire_AccelByDirection+2,x
    sta z:<(setupScratch+2)
    lda f:Vampire_AccelByDirection+4,x
    sta z:<(setupScratch+4)
    lda f:Vampire_AccelByDirection+6,x
    sta z:<(setupScratch+6)
    ldx z:<setupCurObject
    lda a:SetupObject::xSpeedSub,x
    clc
    adc z:<setupScratch
    sta a:SetupObject::xSpeedSub,x
    lda a:SetupObject::xSpeed,x
    adc z:<(setupScratch+2)
    sta a:SetupObject::xSpeed,x
    lda a:SetupObject::ySpeedSub,x
    clc
    adc z:<(setupScratch+4)
    sta a:SetupObject::ySpeedSub,x
    lda a:SetupObject::ySpeed,x
    adc z:<(setupScratch+6)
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
    sta z:<setupScratch
    lda f:Vampire_SteerSpeeds+2,x
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda z:<setupScratch
    sta a:SetupObject::xSpeed,x
    lda z:<(setupScratch+2)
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
    lda #$0001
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

; VampireShot state 1: re-aims at the target (targetSlot) with SetupObj_AccelerateInDirection (setupTemp 2,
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
    sta z:<setupTemp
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

; DarkLich_Record Init hook: spawns the DarkLichPart record (flags $2909, its params = self; allocation
; failure is not checked). X is then left on the new part, so the following mode clear hits the part.
DarkLich_Init:
    stx z:<setupScratch
    .i16
    ldx #.loword(DarkLichPart_Update)
    ldy #$2909
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::params,x
    stz a:BossObject::mode,x
    rts

; DarkLich_Record ChooseIdleList hook. Mode bit 0 clear: one time in five DarkLich_IdleList08, else targets the
; nearest character and takes the list for its 4-way direction at DarkLich_NearIdleLists (closer
; than 8 tiles) or DarkLich_FarIdleLists. Bit 0 set: targets the nearest character; bit 15 clear: one time in five
; DarkLich_IdleList09, else the entry for targetDir at DarkLich_IdleListsMode1 (an entry of 0 means one of two at DarkLich_IdlePairMode1); bit 15
; set: the entry at DarkLich_IdleListsMode1Bit15 (0 means one of two at DarkLich_IdlePairMode1Bit15).
DarkLich_ChooseIdleList:
    lda a:BossObject::mode,x
    .a16
    bit #$0001
    bne @modeBit0
    lda #$0004
    jsr SetupRng_Range
    beq @rareList
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0008
    bcs @farList
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:DarkLich_NearIdleLists,x
    rts
@farList:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:DarkLich_FarIdleLists,x
    rts
@rareList:
    lda #.loword(DarkLich_IdleList08)
    rts
@modeBit0:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::mode,x
    bit #$8000
    bne @modeBit15
    lda #$0004
    jsr SetupRng_Range
    beq @rareListBit0
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:DarkLich_IdleListsMode1,x
    beq @randomPair
    rts
@randomPair:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:DarkLich_IdlePairMode1,x
    rts
@rareListBit0:
    lda #.loword(DarkLich_IdleList09)
    rts
@modeBit15:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:DarkLich_IdleListsMode1Bit15,x
    beq @randomPairBit15
    rts
@randomPairBit15:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:DarkLich_IdlePairMode1Bit15,x
    rts

; DarkLich_Record ChooseAttack hook. Mode bit 0 clear: toggles bit 15 and takes one of seven lists at
; DarkLich_AttackLists1 (bit 15 now clear) or one of nine at DarkLich_AttackLists2 (now set). Bit 0 set:
; DarkLich_AttackList17 while bit 15 is clear, else carry set (no attack).
DarkLich_ChooseAttack:
    lda a:BossObject::mode,x
    .a16
    bit #$0001
    bne @modeBit0
    eor #$8000
    sta a:BossObject::mode,x
    bmi @bit15Set
    lda #$0006
    jsr SetupRng_Range
    asl a
    tax
    lda f:DarkLich_AttackLists1,x
    clc
    rts
@bit15Set:
    lda #$0008
    jsr SetupRng_Range
    asl a
    tax
    lda f:DarkLich_AttackLists2,x
    clc
    rts
@modeBit0:
    bit #$8000
    bne @noAttack
    lda #.loword(DarkLich_AttackList17)
    clc
    rts
@noAttack:
    sec
    rts

; DarkLich_Record ChooseHitList hook: DarkLich_HitList (mode bit 0 clear) or DarkLich_HitListMode1 (set).
DarkLich_ChooseHitList:
    lda a:BossObject::mode,x
    .a16
    bit #$0001
    bne @modeBit0
    lda #.loword(DarkLich_HitList)
    rts
@modeBit0:
    lda #.loword(DarkLich_HitListMode1)
    rts

; Dark Lich OnDeath hook: nothing.
DarkLich_OnDeath:
    rts

; Action step (op $03): BG2 off the main screen and on the sub screen, colour math on BG1 (TM / TS / CGADSUB
; from their shadows with bit 1 cleared / set, bit 0 set): the Dark Lich's see-through phase.
DarkLich_BlendLayer2:
    sep #$20
    .a8
    lda a:tmShadow
    and #$FD
    sta f:TM
    lda a:tsShadow
    ora #$02
    sta f:TS
    lda a:cgadsubShadow
    ora #$01
    sta f:CGADSUB
    rep #$20
    .a16
    rts

; Action call: writes the TM / TS / CGADSUB shadows back to the registers.
DarkLich_RestoreLayers:
    sep #$20
    .a8
    lda a:tmShadow
    sta f:TM
    lda a:tsShadow
    sta f:TS
    lda a:cgadsubShadow
    sta f:CGADSUB
    rep #$20
    .a16
    rts

; Action call (op $10): palette rows 6 and 7 to palette 0 (paletteRowIds 0, two palette tasks of mode $36,
; SetupObj_SpawnPaletteTask).
DarkLich_FadeRowsToZero:
    sep #$20
    .a8
    lda #$00
    .i16
    ldx #$0006
    sta a:paletteRowIds,x
    inx
    sta a:paletteRowIds,x
    rep #$20
    .a16
    ldx #$0000
    ldy #$0006
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    ldx #$0000
    ldy #$0007
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    rts

; Action call (op $10): palette row 13 = $44; rows 6 and 7 to palettes $44 / $3F by palette tasks of mode $36
; (paletteRowIds 6 and 7 are both set to $44); unpacks entry $25 to RAM (Setup_UnpackEntryToRam).
DarkLich_FadeRowsToGlow:
    .a16
    lda #$0044
    .i16
    ldx #$000D
    jsr Setup_SetPaletteRow
    sep #$20
    .a8
    lda #$44
    ldx #$0006
    sta a:paletteRowIds,x
    lda #$44
    inx
    sta a:paletteRowIds,x
    rep #$20
    .a16
    ldx #$0044
    ldy #$0006
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    ldx #$003F
    ldy #$0007
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    lda #$0025
    jsr Setup_UnpackEntryToRam
    rts

; Action call (op $10): palette row 13 = $3C; rows 6 and 7 to palettes $42 / $3F by palette tasks of mode $36.
DarkLich_FadeRowsToNormal:
    .a16
    lda #$003C
    .i16
    ldx #$000D
    jsr Setup_SetPaletteRow
    sep #$20
    .a8
    lda #$42
    ldx #$0006
    sta a:paletteRowIds,x
    lda #$3F
    inx
    sta a:paletteRowIds,x
    rep #$20
    .a16
    ldx #$0042
    ldy #$0006
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    ldx #$003F
    ldy #$0007
    lda #$0036
    jsr SetupObj_SpawnPaletteTask
    rts

; Handler of the Dark Lich part: dispatches state (DarkLichPart_States).
DarkLichPart_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(DarkLichPart_States),x)

; States of DarkLichPart_Update: Start, FollowParent, WaitParentDeath, End.
DarkLichPart_States:
    .addr .loword(DarkLichPart_Start)
    .addr .loword(DarkLichPart_FollowParent)
    .addr .loword(DarkLichPart_WaitParentDeath)
    .addr .loword(DarkLichPart_End)

; DarkLichPart state 0: animation $FA, slotState 1, palette step and animation memory 0; falls into
; FollowParent.
DarkLichPart_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$00FA
    jsr SetupObj_SetAnimation
    lda #$0001
    sta a:Actor::slotState,x
    stz a:SetupObject::params+2,x
    stz a:SetupObject::params+4,x

; DarkLichPart state 1: at the parent's map position, matches its action and cycles the palettes (Y = parent
; for both); when the parent's state is 4 or more (death states) state + 1.
DarkLichPart_FollowParent:
    ldx z:<setupCurObject
    ldy a:SetupObject::params,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0004
    bcs @parentDying
    lda a:SetupObject::mapX,y
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    sta a:SetupObject::mapY,x
    jsr DarkLichPart_MatchParentAction
    jsr DarkLichPart_CyclePalettes
    clc
    rts
@parentDying:
    inc a:SetupObject::state,x
    clc
    rts
