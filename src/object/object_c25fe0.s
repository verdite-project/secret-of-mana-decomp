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

; Death state 4 of record 5 (extra state table DD4F, BossObject::extraStates): death animation $AE,
; state + 1, lets a held target go (BitingLizard_ReleaseTarget); falls into DeathWaitKill.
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
    bne @loc_C2600D
    stz a:SetupObject::stateTimer,x
    inc a:SetupObject::state,x
    lda a:SetupObject::defeatEvent,x
    jsr SetupObj_TriggerEvent
    ldx z:<setupCurObject
    jsl Stub_Combat_KillMonster
@loc_C2600D:
    clc
    rts

; Death state 6: after $18 frames sets drawFlags bit 2 and removes the shadow; state + 1.
BitingLizard_DeathFlicker:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @loc_C2602B
    stz a:SetupObject::stateTimer,x
    inc a:SetupObject::state,x
    lda a:SetupObject::drawFlags,x
    ora #$0004
    sta a:SetupObject::drawFlags,x
    stz a:SetupObject::shadowSize,x
@loc_C2602B:
    clc
    rts

; Death state 7: after another $18 frames frees the record (carry set).
BitingLizard_DeathEnd:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @loc_C26039
    sec
    rts
@loc_C26039:
    clc
    rts

; Record 5 Init hook (Tonpole $71 and Biting Lizard $7A with spawnParam 0, Snap Dragon $5F with 1):
; frame bank C7, mode = spawnParam, sizeIndex $10. Executed (coverage).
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

; Idle list in mode 0: $DD60 while damage level < 2; at half hp mode 1 and list $DD63 (the
; change into the lizard form; its stats come from BitingLizard_LoadLizardStats).
BitingLizard_IdleListMode0:
    ldx z:<setupCurObject
    jsr SetupObj_GetDamageLevel
    .a16
    cmp #$0002
    bcs @loc_C26067
    lda #.loword(ScriptedObj_Data_b+2319)
    rts
@loc_C26067:
    ldx z:<setupCurObject
    lda #$0001
    sta a:BossObject::mode,x
    lda #.loword(ScriptedObj_Data_b+2322)
    rts

; Idle list in mode 1: targets the nearest character; closer than 3 tiles the list for targetDir from
; DC:E27A unless it equals params (the last one), then DC:E282; 3 tiles: DC:E282; farther:
; DC:E28A.
BitingLizard_IdleListMode1:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0003
    bcs @loc_C26094
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+634,x
    ldx z:<setupCurObject
    cmp a:SetupObject::params,x
    beq @loc_C26099
    rts
@loc_C26094:
    cmp #$0004
    bcs @loc_C260A3
@loc_C26099:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+642,x
    rts
@loc_C260A3:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+650,x
    rts

; Unreferenced: returns the list for targetDir from DC:E292 (a fourth idle-list choice of record 5
; that no table entry points at).
sub_C260AD:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+658,x
    rts

; Idle list in mode 2: $DD77.
BitingLizard_IdleListMode2:
    .a16
    lda #.loword(ScriptedObj_Data_b+2342)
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

; Attack in mode 0: list $DD82, carry clear.
BitingLizard_AttackMode0:
    .a16
    lda #.loword(ScriptedObj_Data_b+2353)
    clc
    rts

; Attack in mode 1: near (distance class < 2) one time in three the list for targetDir at DC:E27A;
; up to class 3, when not aligned, self on screen (x $40-$BF, y $40-$9F), on the target's layer and
; the target free (no effect, not displayFlags, reaction not $24): mode 2 and the grab list for
; targetDir at DC:E29A; else at damage level >= 2 $DD84 (spawnParam 0) or $DD92 (1), carry clear;
; otherwise carry set (idle list).
BitingLizard_AttackMode1:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistanceClass
    .a16
    cmp #$0002
    bcs @loc_C260FB
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C260F3
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+634,x
    clc
    rts
@loc_C260F3:
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistanceClass
@loc_C260FB:
    cmp #$0004
    bcs @loc_C26157
    lda a:BossObject::targetSlot,x
    jsr SetupObj_TestAlignedWith
    bcs @loc_C26157
    lda a:Actor::screenX,x
    cmp #$0040
    bcc @loc_C26157
    cmp #$00C0
    bcs @loc_C26157
    lda a:Actor::screenY,x
    cmp #$0040
    bcc @loc_C26157
    cmp #$00A0
    bcs @loc_C26157
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    adc #$E000
    tay
    lda a:Actor::layerFlags,y
    cmp a:Actor::layerFlags,x
    bne @loc_C26157
    lda a:Actor::effectState,y
    bne @loc_C26157
    lda a:Actor::displayFlags,y
    bne @loc_C26157
    lda a:Actor::reaction,y
    cmp #$0024
    beq @loc_C26157
    lda #$0002
    sta a:BossObject::mode,x
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+666,x
    clc
    rts
@loc_C26157:
    jsr SetupObj_GetDamageLevel
    cmp #$0002
    bcc @loc_C2616E
    lda a:SetupObject::spawnParam,x
    bne @loc_C26169
    lda #.loword(ScriptedObj_Data_b+2355)
    clc
    rts
@loc_C26169:
    lda #.loword(ScriptedObj_Data_b+2369)
    clc
    rts
@loc_C2616E:
    sec
    rts

; Attack in mode 2: list $DD60, carry clear.
BitingLizard_AttackMode2:
    .a16
    lda #.loword(ScriptedObj_Data_b+2319)
    clc
    rts

; Record 5 ChooseHitList hook: list for mode from DC:E2A2.
BitingLizard_ChooseHitList:
    lda a:BossObject::mode,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+674,x
    rts

; Record 5 OnDeath hook: lets a held target go.
BitingLizard_OnDeath:
    jsr BitingLizard_ReleaseTarget
    rts

; Action call: loads special attack $25 (spawnParam 0) or $26 (spawnParam 1).
BitingLizard_LoadAttack:
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    bne @loc_C26192
    .a16
    lda #$0025
    jsl Stub_Stats_LoadAttackRecord
    rts
@loc_C26192:
    lda #$0026
    jsl Stub_Stats_LoadAttackRecord
    rts

; Action end test: carry set for spawnParam 1, or when the nearest character is closer than 4 tiles.
; Executed (coverage).
BitingLizard_TestNearTarget:
    lda a:SetupObject::spawnParam,x
    bne @loc_C261AF
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcc @loc_C261AF
    clc
    rts
@loc_C261AF:
    sec
    rts

; Action step: random xSpeed and ySpeed, each -1, 0 or 1 (SetupRng_Range 2, minus 1). The local
; randomYSpeed entry sets only the y part from a random value (x from $0295). Executed (coverage).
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

; Grab step: when the target is free (no effect, displayFlags clear, reaction not $24) puts it into
; reaction $24 (status bit 0, flinchTimer $20); otherwise skips the next list byte (actionListNext + 1)
; and goes back to mode 1.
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
    bne @loc_C26202
    lda a:Actor::displayFlags,y
    bne @loc_C26202
    lda a:Actor::reaction,y
    cmp #$24
    beq @loc_C26202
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
@loc_C26202:
    rep #$20
    inc z:<actionListNext
    lda #$0001
    sta a:BossObject::mode,x
    rts

; Swallow step shared with Aegagropilon: when the target shows animation $A4 (grabbed) and has no
; effect and no displayFlags, hides it (displayFlags bit 7), status bit 0, flinchTimer $20.
; Out: Y = target actor.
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
    bne @loc_C2623F
    lda a:Actor::animId,y
    cmp #$A4
    bne @loc_C2623F
    lda a:Actor::displayFlags,y
    bne @loc_C2623F
    lda #$80
    ora a:Actor::displayFlags,y
    sta a:Actor::displayFlags,y
    lda #$01
    ora a:Actor::status,y
    sta a:Actor::status,y
    lda #$20
    sta a:Actor::flinchTimer,y
@loc_C2623F:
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
    bne @loc_C26263
    lda a:Actor::status,x
    bmi @loc_C26263
    lda #$0E
    sta a:Actor::reaction,y
@loc_C26263:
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

; Palette row from paletteRows (low byte) = $31 + 2 * spawnParam; plays song 4.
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

; Gigas Init hook (record 3; Frost Gigas $5E spawnParam 0, Fire Gigas $74 1, Thunder Gigas $7D 2):
; currentAction 1, mode 0.
Gigas_Init:
    .a16
    lda #$0001
    sta a:BossObject::currentAction,x
    stz a:BossObject::mode,x
    rts

; Gigas ChooseIdleList hook: right after an attack (mode != 0, cleared here) one time in two, else one
; time in five, picks a random character slot 0-2 as target and returns $DFC2; otherwise targets
; the nearest character and returns the list for its 4-way direction ($DFBC for odd directions,
; $DFBE / $DFC0 by bit 1).
Gigas_ChooseIdleList:
    lda a:BossObject::mode,x
    beq @loc_C262D2
    stz a:BossObject::mode,x
    .a16
    lda #$0001
    jsr SetupRng_Range
    beq @loc_C262DA
@loc_C262D2:
    lda #$0004
    jsr SetupRng_Range
    bne @loc_C262E9
@loc_C262DA:
    lda #$0002
    jsr SetupRng_Range
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    lda #.loword(ScriptedObj_Data_b+2929)
    rts
@loc_C262E9:
    ldx z:<setupCurObject
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    sta a:BossObject::targetDir,x
    bit #$0001
    beq @loc_C26302
    lda #.loword(ScriptedObj_Data_b+2923)
    rts
@loc_C26302:
    bit #$0002
    bne @loc_C2630B
    lda #.loword(ScriptedObj_Data_b+2925)
    rts
@loc_C2630B:
    lda #.loword(ScriptedObj_Data_b+2927)
    rts

; Gigas ChooseAttack hook: mode = $FFFF; targets the nearest character; facing up (direction 1) and
; near (distance class < 3): list for spawnParam from DC:E2BD. Else one time in three the list for
; spawnParam from DC:E2B7; otherwise a random one of two lists per kind (DC:E2A9 Frost, DC:E2AD Fire)
; or, for the Thunder Gigas, one of three at DC:E2B1 where $DFD4 is only taken when the target's
; status is clear (else mode 0, carry set). Carry clear when a list is returned.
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
    bne @loc_C26341
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistanceClass
    cmp #$0003
    bcs @loc_C26341
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+701,x
    clc
    rts
@loc_C26341:
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C26356
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+695,x
    clc
    rts
@loc_C26356:
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    bne @loc_C2636B
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+681,x
    clc
    rts
@loc_C2636B:
    cmp #$0002
    beq @loc_C2637E
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+685,x
    clc
    rts
@loc_C2637E:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+689,x
    cmp #$DFD4
    bne @loc_C263A3
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    adc #$E000
    tay
    lda a:Actor::status,y
    bne @loc_C263A5
    lda #.loword(ScriptedObj_Data_b+2947)
@loc_C263A3:
    clc
    rts
@loc_C263A5:
    stz a:BossObject::mode,x
    sec
    rts

; Lone RTS; nothing references it.
sub_C263AA:
    rts

; Gigas OnDeath hook: nothing.
Gigas_OnDeath:
    rts

; Gigas move routine: targets the nearest character and accelerates toward it in its 8-way direction
; (SetupObj_AccelerateInDirection, step 4, speed table DC:E2F3), then steps with slide.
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
    lda #$DC00
    sta z:<(setupCallVector+1)
    lda #$E2F3
    sta z:<setupCallVector
    jsr SetupObj_AccelerateInDirection
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    rts

; Action call: spawns up to 6 GigasOrb records (flags $A901): per orb its centre offset (params+6/+8,
; from DC:E2C3), start angles (params / params+2, from DC:E2DB / DC:E2E7) and params+10 = self.
Gigas_SpawnOrbs:
    lda z:<setupCurObject
    sta z:<setupScratch
    .a16
    lda #$0000
    sta z:<setupTemp
@loc_C263DD:
    .i16
    ldy #$A901
    ldx #.loword(GigasOrb_Update)
    jsr SetupObj_Allocate
    bcs @loc_C2641C
    txy
    lda z:<setupTemp
    asl a
    asl a
    tax
    lda f:ScriptedObj_ConstPool+707,x
    sta a:SetupObject::params+6,y
    lda f:ScriptedObj_ConstPool+709,x
    sta a:SetupObject::params+8,y
    lda z:<setupTemp
    asl a
    tax
    lda f:ScriptedObj_ConstPool+731,x
    sta a:SetupObject::params,y
    lda f:ScriptedObj_ConstPool+743,x
    sta a:SetupObject::params+2,y
    lda z:<setupScratch
    sta a:SetupObject::params+10,y
    inc z:<setupTemp
    lda z:<setupTemp
    cmp #$0006
    bne @loc_C263DD
@loc_C2641C:
    rts

; Handler of a Gigas orb: frees itself (carry set) when the Gigas (params+10) is dead (status bit 15);
; else dispatches state (GigasOrb_States).
GigasOrb_Update:
    ldy a:SetupObject::params+10,x
    lda a:Actor::status,y
    bmi @loc_C2642D
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(GigasOrb_States),x)
@loc_C2642D:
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

; GigasOrb state 1: radius + 4 per frame up to $50 while circling; then state + 1, timer 0.
GigasOrb_Expand:
    ldx z:<setupCurObject
    jsr GigasOrb_AdvanceAngles
    ldx z:<setupCurObject
    lda a:SetupObject::params+4,x
    clc
    .a16
    adc #$0004
    cmp #$0050
    bcs @loc_C26466
    sta a:SetupObject::params+4,x
    jsr GigasOrb_Place
    clc
    rts
@loc_C26466:
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x

; GigasOrb state 2: circles at full radius for $50 frames, then state + 1.
GigasOrb_Hold:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0050
    bcs @loc_C26480
    jsr GigasOrb_AdvanceAngles
    ldx z:<setupCurObject
    jsr GigasOrb_Place
    clc
    rts
@loc_C26480:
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
    bmi @loc_C2649B
    sta a:SetupObject::params+4,x
    jsr GigasOrb_Place
    clc
    rts
@loc_C2649B:
    sec
    rts

; Advances the orb's angles (params + $2A, params+2 + $20) and returns their sine in $0295 and cosine
; in $0297 (Math_Sin / Math_Cos): different speeds give a looping (Lissajous) path.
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

; Hexas Init hook (record 9, type $6F): z $3F; spawns the HexasPart record (flags $B901, params =
; self); mode 0; special attack $64.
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

; Hexas ChooseIdleList hook: targets the nearest character (8 directions); closer than 6 tiles the
; list for targetDir from DC:E314, 8 or more from DC:E31C, else $E146.
Hexas_ChooseIdleList:
    jsr SetupObj_TargetNearestDir8
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0006
    bcs @loc_C26538
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+788,x
    rts
@loc_C26538:
    cmp #$0008
    bcc @loc_C26547
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+796,x
    rts
@loc_C26547:
    lda #.loword(ScriptedObj_Data_b+3317)
    rts

; Hexas ChooseAttack hook: when mode bit 15 is set, one time in three a random one of five lists
; (DC:E324) other than the current mode number; otherwise by the low byte of mode
; (Hexas_AttackRoutines). Carry clear.
Hexas_ChooseAttack:
    jsr SetupObj_TargetNearestDir8
    .a16
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C2657C
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    bit #$8000
    beq @loc_C2657C
    lda a:BossObject::mode,x
    and #$00FF
    sta z:<bossTemp
    lda #$0004
    jsr SetupRng_Range
    ldx z:<setupCurObject
    cmp z:<bossTemp
    beq @loc_C2657C
    asl a
    tax
    lda f:ScriptedObj_ConstPool+804,x
    clc
    rts
@loc_C2657C:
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

; Attack in mode 0: one of two lists at DC:E32E.
Hexas_AttackMode0:
    .a16
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+814,x
    clc
    rts

; Attack in mode 1: one of three lists at DC:E332.
Hexas_AttackMode1:
    .a16
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+818,x
    clc
    rts

; Attack in mode 2: one of three lists at DC:E338.
Hexas_AttackMode2:
    .a16
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+824,x
    clc
    rts

; Attack in mode 3: one of three lists at DC:E33E.
Hexas_AttackMode3:
    .a16
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+830,x
    clc
    rts

; Attack in mode 4: one of three lists at DC:E344.
Hexas_AttackMode4:
    .a16
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+836,x
    clc
    rts

; Unreferenced CLC / RTS (would act as an end test that never ends).
sub_C265D9:
    clc
    rts

; Lone RTS; nothing references it.
sub_C265DB:
    rts

; Hexas OnDeath hook: nothing.
Hexas_OnDeath:
    rts

; Action call: palette row 15 = $38.
Hexas_SetPaletteRow15:
    .a16
    lda #$0038
    .i16
    ldx #$000F
    jsr Setup_SetPaletteRow
    rts

; Action move routine: SetupObj_StepWithSlide without speed (setupZero).
Hexas_StepWithSlide:
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    rts

; Action call: palette row 14 fades to palette $78 + mode (paletteRowIds[14] set, SetupObj_SpawnPaletteTask
; over $20 steps); sound $86.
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
    bcs @loc_C26676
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
@loc_C26676:
    sec
    rts

; Looks the parent's pieceXOffset (in $0299) up in the 4 bytes at DC:E34A; when found sets the animation
; from DC:E34E for that index (carry clear), else carry set. Runs with 8-bit A and index inside.
HexasPart_MatchParentFrame:
    sep #$30
    .a8
    .i8
    ldx #$00
@loc_C2667C:
    lda f:ScriptedObj_ConstPool+842,x
    cmp z:<(setupScratch+4)
    beq @loc_C2668D
    inx
    cpx #$04
    bne @loc_C2667C
    rep #$30
    .a16
    .i16
    sec
    rts
@loc_C2668D:
    txa
    rep #$30
    and #$00FF
    asl a
    tax
    lda f:ScriptedObj_ConstPool+846,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    clc
    rts

; Spring Beak Init hook (record 13; Spring Beak $5D spawnParam 0, Axe Beak $76 1): frame bank C7, z $80,
; mode 0; spawns two SpringBeakPart records (flags $3821, params = self, params+2 = 0 / 1);
; setupAnimCommandActor = $FFFF.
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

; Idle list (mode group 0): targets the nearest character (8 directions); one time in two the list for
; targetDir from DC:E356, else one of six at DC:E366.
SpringBeak_IdleListMode0:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    .a16
    lda #$0001
    jsr SetupRng_Range
    bne @loc_C26704
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+854,x
    rts
@loc_C26704:
    ldx z:<setupCurObject
    lda #$0005
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+870,x
    rts

; Idle list (group 1): one time in two the list for targetDir (DC:E356), else the list for mode bits
; 0-3 from DC:E372.
SpringBeak_IdleListMode1:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    .a16
    lda #$0001
    jsr SetupRng_Range
    bne @loc_C2672C
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+854,x
    rts
@loc_C2672C:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    and #$000F
    asl a
    tax
    lda f:ScriptedObj_ConstPool+882,x
    ldx z:<setupCurObject
    rts

; Idle list (group 2): one time in two the list for targetDir (DC:E356), else $E347.
SpringBeak_IdleListMode2:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir8
    .a16
    lda #$0001
    jsr SetupRng_Range
    bne @loc_C26756
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+854,x
    rts
@loc_C26756:
    lda #.loword(ScriptedObj_Data_b+3830)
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

; Spring Beak attack: one time in three, when the target's status is clear, one of two lists at DC:E386;
; else one of four at DC:E37E. Carry clear.
SpringBeak_ChooseAttackSpring:
    .a16
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C26790
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    adc #$E000
    tay
    lda a:Actor::status,y
    bne @loc_C26790
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+902,x
    clc
    rts
@loc_C26790:
    lda #$0003
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+894,x
    clc
    rts

; Axe Beak attack: one of seven lists at DC:E38A. Carry clear.
SpringBeak_ChooseAttackAxe:
    .a16
    lda #$0006
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+906,x
    clc
    rts

; Lone RTS; nothing references it.
sub_C267AC:
    rts

; Spring Beak OnDeath hook: nothing.
SpringBeak_OnDeath:
    rts

; Action call: rotates five colours of the sprite palette shadow (offsets $CE-$D6) by one place.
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

; Action call: starts a leap from the own position to the leap point (SpringBeak_GetLeapPoint,
; Math_UnitVector) and computes the speeds (SpringBeak_ComputeLeapSpeeds).
SpringBeak_StartLeap:
    lda a:SetupObject::mapX,x
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sta z:<(setupScratch+4)
    jsr SpringBeak_GetLeapPoint
    jsr Math_UnitVector
    jsr SpringBeak_ComputeLeapSpeeds
    rts

; Leap point by spawnParam (SpringBeak_LeapPointRoutines). Out: $029D / $02A1 = target x / y.
SpringBeak_GetLeapPoint:
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    jmp (.loword(SpringBeak_LeapPointRoutines),x)

; Word table: leap-point routines for the Spring Beak and the Axe Beak.
SpringBeak_LeapPointRoutines:
    .addr .loword(SpringBeak_GetLeapPointSpring)
    .addr .loword(SpringBeak_GetLeapPointAxe)

; Spring Beak leap point: mode 0: the fixed point DC:E398/E39A; mode bit 5 clear: point (mode bits 0-3)
; from DC:E3A0; set: from DC:E3D0.
SpringBeak_GetLeapPointSpring:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    bne @loc_C26805
    lda f:ScriptedObj_ConstPool+920
    sta z:<(setupScratch+8)
    lda f:ScriptedObj_ConstPool+922
    sta z:<(setupScratch+12)
    rts
@loc_C26805:
    .a16
    bit #$0020
    bne @loc_C2681F
    and #$000F
    asl a
    asl a
    tax
    lda f:ScriptedObj_ConstPool+928,x
    sta z:<(setupScratch+8)
    lda f:ScriptedObj_ConstPool+930,x
    sta z:<(setupScratch+12)
    ldx z:<setupCurObject
    rts
@loc_C2681F:
    and #$000F
    asl a
    asl a
    tax
    lda f:ScriptedObj_ConstPool+976,x
    sta z:<(setupScratch+8)
    lda f:ScriptedObj_ConstPool+978,x
    sta z:<(setupScratch+12)
    ldx z:<setupCurObject
    rts

; Axe Beak leap point: the same with DC:E39C, DC:E3B8 and DC:E3D8.
SpringBeak_GetLeapPointAxe:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    bne @loc_C26848
    lda f:ScriptedObj_ConstPool+924
    sta z:<(setupScratch+8)
    lda f:ScriptedObj_ConstPool+926
    sta z:<(setupScratch+12)
    rts
@loc_C26848:
    .a16
    bit #$0020
    bne @loc_C26862
    and #$000F
    asl a
    asl a
    tax
    lda f:ScriptedObj_ConstPool+952,x
    sta z:<(setupScratch+8)
    lda f:ScriptedObj_ConstPool+954,x
    sta z:<(setupScratch+12)
    ldx z:<setupCurObject
    rts
@loc_C26862:
    and #$000F
    asl a
    asl a
    tax
    lda f:ScriptedObj_ConstPool+984,x
    sta z:<(setupScratch+8)
    lda f:ScriptedObj_ConstPool+986,x
    sta z:<(setupScratch+12)
    ldx z:<setupCurObject
    rts

; Leap speeds for a flight of 60 frames: t = length ($02AD) / 60 (16.16, Math_Divide32); xSpeed /
; ySpeed (with Sub) = t * unit vector ($02A5 / $02A9, Math_MultiplySigned32); zSpeed = |setupGravity| * 30
; (half the flight up, half down).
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
    bpl @loc_C268E4
    sec
    lda z:<setupZero
    sbc z:<mathOperandA
    sta z:<mathOperandA
    lda z:<setupZero
    sbc z:<(mathOperandA+2)
    sta z:<(mathOperandA+2)
@loc_C268E4:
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
    bne @loc_C2691D
    lda f:ScriptedObj_ConstPool+920
    sta a:SetupObject::mapX,x
    lda f:ScriptedObj_ConstPool+922
    sta a:SetupObject::mapY,x
    rts
@loc_C2691D:
    .a16
    bit #$0020
    bne @loc_C26941
    and #$000F
    asl a
    asl a
    tax
    lda f:ScriptedObj_ConstPool+928,x
    sta z:<setupScratch
    lda f:ScriptedObj_ConstPool+930,x
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
    rts
@loc_C26941:
    and #$000F
    asl a
    asl a
    tax
    lda f:ScriptedObj_ConstPool+976,x
    sta z:<setupScratch
    lda f:ScriptedObj_ConstPool+978,x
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
    bne @loc_C26976
    lda f:ScriptedObj_ConstPool+924
    sta a:SetupObject::mapX,x
    lda f:ScriptedObj_ConstPool+926
    sta a:SetupObject::mapY,x
    rts
@loc_C26976:
    .a16
    bit #$0020
    bne @loc_C2699A
    and #$000F
    asl a
    asl a
    tax
    lda f:ScriptedObj_ConstPool+952,x
    sta z:<setupScratch
    lda f:ScriptedObj_ConstPool+954,x
    sta z:<(setupScratch+2)
    ldx z:<setupCurObject
    lda z:<setupScratch
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    sta a:SetupObject::mapY,x
    rts
@loc_C2699A:
    and #$000F
    asl a
    asl a
    tax
    lda f:ScriptedObj_ConstPool+984,x
    sta z:<setupScratch
    lda f:ScriptedObj_ConstPool+986,x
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
    bcs @loc_C269E0
    stz a:SetupObject::zSub,x
    lda #$0080
    sta a:SetupObject::z,x
    stz a:SetupObject::zSpeedSub,x
    stz a:SetupObject::zSpeed,x
@loc_C269E0:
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
    bmi @loc_C26A01
    .a16
    cmp #$0081
    bcs @loc_C26A0F
@loc_C26A01:
    stz a:SetupObject::actionHandler,x
    stz a:SetupObject::zSub,x
    lda #$0080
    sta a:SetupObject::z,x
    sec
    rts
@loc_C26A0F:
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

; SpringBeakPart state 1: copies the parent's mirroring (flags bit 6); when the parent's pieceYOffset
; byte changes (kept in params+4) looks it up in SpringBeakPart_FrameKeys and sets the matching
; animation from SpringBeakPart_Anims; frees itself (carry set) once the parent reaches state 6.
SpringBeakPart_Run:
    ldx z:<setupCurObject
    ldy a:SetupObject::params,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0006
    bcs @loc_C26A88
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
    beq @loc_C26A84
    sta a:SetupObject::params+4,x
    .i16
    ldx #$0000
@loc_C26A6A:
    cmp f:SpringBeakPart_FrameKeys,x
    beq @loc_C26A76
    inx
    cpx #$0004
    bcc @loc_C26A6A
@loc_C26A76:
    rep #$20
    .a16
    txa
    asl a
    tax
    lda f:SpringBeakPart_Anims,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
@loc_C26A84:
    rep #$20
    clc
    rts
@loc_C26A88:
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
    beq @loc_C26AD2
    lda z:<(setupScratch+8)
    eor z:<setupAllOnes
    inc a
    sta z:<(setupScratch+8)
@loc_C26AD2:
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
    bne @loc_C26B09
    lda z:<(setupScratch+6)
    clc
    adc #$0008
    bra @loc_C26B0F
@loc_C26B09:
    lda z:<(setupScratch+6)
    sec
    sbc #$0008
@loc_C26B0F:
    sta a:Actor::screenY,x
    rts

; x, y offset words of the two Spring Beak parts from the body (stride 4).
SpringBeakPart_Offsets:
    .word $FFF6

; The y words of SpringBeakPart_Offsets.
SpringBeakPart_OffsetsY:
    .word $000C, $0006
    .word $0008

; Vampire Init hook (record 4; Vampire $62 spawnParam 0, Buffy $78 1): z $40; Buffy gets flags bits 0-1
; = 1 (palette).
Vampire_Init:
    .a16
    lda #$0040
    sta a:SetupObject::z,x
    lda a:SetupObject::spawnParam,x
    beq @loc_C26B32
    lda a:SetupObject::flags,x
    and #$FFFC
    ora #$0001
    sta a:SetupObject::flags,x
@loc_C26B32:
    rts

; Vampire ChooseIdleList hook: targets the nearest character (4 directions). Mode 0: two times in three
; the list for targetDir from DC:E3E0, else $E5D6. Mode != 0: $E5D9 one time in four, else $E5DC.
Vampire_ChooseIdleList:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::mode,x
    bne @loc_C26B53
    .a16
    lda #$0002
    jsr SetupRng_Range
    beq @loc_C26B4F
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+992,x
    rts
@loc_C26B4F:
    lda #.loword(ScriptedObj_Data_b+4485)
    rts
@loc_C26B53:
    lda #$0003
    jsr SetupRng_Range
    beq @loc_C26B5F
    lda #.loword(ScriptedObj_Data_b+4491)
    rts
@loc_C26B5F:
    lda #.loword(ScriptedObj_Data_b+4488)
    rts

; Vampire ChooseAttack hook: mode 0: closer than 4 tiles and not targetDir 3, the list for targetDir from
; DC:E3E8, else $E5F0. Mode != 0: one of three lists at DC:E3EE (Vampire) or one of six at DC:E3F4
; (Buffy). Carry clear.
Vampire_ChooseAttack:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::mode,x
    bne @loc_C26B8B
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0004
    bcs @loc_C26B86
    lda a:BossObject::targetDir,x
    cmp #$0003
    beq @loc_C26B86
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1000,x
    clc
    rts
@loc_C26B86:
    lda #.loword(ScriptedObj_Data_b+4511)
    clc
    rts
@loc_C26B8B:
    lda a:SetupObject::spawnParam,x
    bne @loc_C26B9E
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1006,x
    clc
    rts
@loc_C26B9E:
    lda #$0005
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1012,x
    clc
    rts

; Lone RTS; nothing references it.
sub_C26BAC:
    rts

; Vampire OnDeath hook: nothing.
Vampire_OnDeath:
    rts

; Action call: spawns a VampireShot (flags $A901) 32 above self with the speed for targetDir (DC:E440),
; the same target slot and params = self.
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
    lda f:ScriptedObj_ConstPool+1088,x
    sta z:<(setupScratch+4)
    lda f:ScriptedObj_ConstPool+1090,x
    sta z:<(setupScratch+6)
    .i16
    ldy #$A901
    ldx #.loword(VampireShot_Update)
    jsr SetupObj_Allocate
    bcs @loc_C26BFE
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
@loc_C26BFE:
    rts

; Action call: spawns a VampireEffect (flags $A920 + own palette bits) at the own position and z,
; params = self.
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

; Grab step: when the target is free (status bits $C568 and effectState clear) puts it into reaction $19
; (status bit 0, flinchTimer $20, height $18) at the own position, y + 1 (held up by the Vampire).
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
    bne @loc_C26C74
    sep #$20
    .a8
    lda a:Actor::effectState,y
    bne @loc_C26C74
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
@loc_C26C74:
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
    bne @loc_C26C97
    lda #$0E
    sta a:Actor::reaction,y
@loc_C26C97:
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

; VampireEffect state 0: animation $D9, slotState 1, screenY $7FF (drawn in front); falls into Wait.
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

; Action move routine: targetDir = 4-way direction to the target; adds the acceleration for it
; (DC:E400, 4 words: x, y as 16.16) to the speeds and moves with collision.
Vampire_AccelerateTowardTarget:
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    asl a
    asl a
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1024,x
    sta z:<setupScratch
    lda f:ScriptedObj_ConstPool+1026,x
    sta z:<(setupScratch+2)
    lda f:ScriptedObj_ConstPool+1028,x
    sta z:<(setupScratch+4)
    lda f:ScriptedObj_ConstPool+1030,x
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

; Action move routine: speed toward the target by its 8-way direction from DC:E420, move with collision.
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
    lda f:ScriptedObj_ConstPool+1056,x
    sta z:<setupScratch
    lda f:ScriptedObj_ConstPool+1058,x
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

; VampireShot state 0: animation $E5, z 0, slotState 1, the target's layer, action handler
; SetupObj_MoveAndTestMap; falls into Home.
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
    lda a:SetupObject::linkedSlot,x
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

; VampireShot state 1: every third frame re-aims at the target (linkedSlot) with
; SetupObj_AccelerateInDirection (step 2, table DC:E440); draws at its map y; the carry of
; SetupObj_TestShotDone is returned (set = free).
VampireShot_Home:
    ldx z:<setupCurObject
    inc a:SetupObject::params+2,x
    lda a:SetupObject::params+2,x
    .a16
    cmp #$0003
    bcs @loc_C26DDB
    stz a:SetupObject::params+2,x
    lda a:SetupObject::linkedSlot,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    lda #$0002
    sta z:<setupTemp
    lda #$DC00
    sta z:<(setupCallVector+1)
    lda #$E440
    sta z:<setupCallVector
    jsr SetupObj_AccelerateInDirection
@loc_C26DDB:
    lda a:SetupObject::mapY,x
    sta a:Actor::screenY,x
    jsr SetupObj_TestShotDone
    bcs @loc_C26DE6
@loc_C26DE6:
    rts

; Dark Lich Init hook (record 8, type $79): spawns the DarkLichPart record (flags $2909, params = self);
; mode 0.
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

; Dark Lich ChooseIdleList hook. Mode bit 0 clear: one time in five $E85C, else the list for the
; target's 4-way direction from DC:E461 (closer than 8 tiles) or DC:E469. Bit 0 set: targets the
; nearest character; bit 15 clear: one time in five $E860, else DC:E479 for targetDir (0 = one of
; two at DC:E471); bit 15 set: DC:E481 for targetDir (0 = one of two at DC:E475).
DarkLich_ChooseIdleList:
    lda a:BossObject::mode,x
    .a16
    bit #$0001
    bne @loc_C26E33
    lda #$0004
    jsr SetupRng_Range
    beq @loc_C26E2F
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0008
    bcs @loc_C26E25
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1121,x
    rts
@loc_C26E25:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1129,x
    rts
@loc_C26E2F:
    lda #.loword(ScriptedObj_Data_b+5131)
    rts
@loc_C26E33:
    ldx z:<setupCurObject
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::mode,x
    bit #$8000
    bne @loc_C26E67
    lda #$0004
    jsr SetupRng_Range
    beq @loc_C26E63
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1145,x
    beq @loc_C26E56
    rts
@loc_C26E56:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1137,x
    rts
@loc_C26E63:
    lda #.loword(ScriptedObj_Data_b+5135)
    rts
@loc_C26E67:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1153,x
    beq @loc_C26E75
    rts
@loc_C26E75:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1141,x
    rts

; Dark Lich ChooseAttack hook. Mode bit 0 clear: toggles bit 15 and takes one of seven lists at DC:E489
; (bit 15 now clear) or one of nine at DC:E497 (now set). Bit 0 set: $E894 while bit 15 is clear,
; else carry set (idle list).
DarkLich_ChooseAttack:
    lda a:BossObject::mode,x
    .a16
    bit #$0001
    bne @loc_C26EAE
    eor #$8000
    sta a:BossObject::mode,x
    bmi @loc_C26EA0
    lda #$0006
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1161,x
    clc
    rts
@loc_C26EA0:
    lda #$0008
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1175,x
    clc
    rts
@loc_C26EAE:
    bit #$8000
    bne @loc_C26EB8
    lda #.loword(ScriptedObj_Data_b+5187)
    clc
    rts
@loc_C26EB8:
    sec
    rts

; Dark Lich ChooseHitList hook: $E84A (mode bit 0 clear) or $E84C (set).
DarkLich_ChooseHitList:
    lda a:BossObject::mode,x
    .a16
    bit #$0001
    bne @loc_C26EC6
    lda #.loword(ScriptedObj_Data_b+5113)
    rts
@loc_C26EC6:
    lda #.loword(ScriptedObj_Data_b+5115)
    rts

; Dark Lich OnDeath hook: nothing.
DarkLich_OnDeath:
    rts

; Action call: BG2 off the main screen and on the sub screen, colour math on BG1 (TM / TS / CGADSUB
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

; Action call: palette rows 6 and 7 fade to palette 0 over $36 steps (paletteRowIds 0, two palette tasks).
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

; Action call: palette row 13 = $44; rows 6 and 7 fade to $44 / $3F over $36 steps; unpacks entry $25
; to RAM (Setup_UnpackEntryToRam).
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

; Action call: palette row 13 = $3C; rows 6 and 7 fade to $42 / $3F over $36 steps.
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

; DarkLichPart state 1: at the parent's map position, matches its action and cycles the palettes;
; when the parent reaches state 4 (dying) state + 1.
DarkLichPart_FollowParent:
    ldx z:<setupCurObject
    ldy a:SetupObject::params,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0004
    bcs @loc_C26FE4
    lda a:SetupObject::mapX,y
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    sta a:SetupObject::mapY,x
    jsr DarkLichPart_MatchParentAction
    jsr DarkLichPart_CyclePalettes
    clc
    rts
@loc_C26FE4:
    inc a:SetupObject::state,x
    clc
    rts
