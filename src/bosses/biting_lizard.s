; bosses/biting_lizard.s
; C2:5FE0-C2:62B8
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export BitingLizard_DeathStart, BitingLizard_DeathWaitKill, BitingLizard_DeathFlicker
.export BitingLizard_DeathEnd, BitingLizard_Init, BitingLizard_ChooseIdleList
.export BitingLizard_ChooseAttack, BitingLizard_ChooseHitList, BitingLizard_OnDeath
.export BitingLizard_LoadAttack, BitingLizard_TestNearTarget, BitingLizard_SetRandomSpeed
.export BitingLizard_GrabTarget, SetupObj_SwallowTarget, BitingLizard_SpitTarget
.export BitingLizard_ReleaseTarget, BitingLizard_LoadLizardStats, BitingLizard_RestorePalette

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

; Death state 6: after $18 frames sets drawFlags bit 2 and removes the shadow; state + 1. Carry clear
; (keeps the record).
BitingLizard_DeathFlicker:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @done
    stz a:SetupObject::stateTimer,x
    inc a:SetupObject::state,x
    lda a:SetupObject::drawFlags,x
    ora #SETUPOBJ_DRAW_FLICKER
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
; list for targetDir at BitingLizard_NearLists unless it equals actionList (the current list), then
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
    cmp a:BossObject::actionList,x      ; X = self: the cell is BossObject::actionList (the list that runs)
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
; The layer and the three "free" tests are 16-bit and take in the byte after each cell (frameChanged of
; both records, weaponTrailActive, hideTimer, damageBonus: a non-zero damageBonus makes the reaction
; test succeed whatever the reaction); BitingLizard_GrabTarget repeats the three on bytes.
; Else at damage level >= 2 BitingLizard_AttackList06 (spawnParam 0) or BitingLizard_AttackList11 (1), carry clear
; (the spawnParam read uses the X = 0 that SetupObj_GetDamageLevel returns: controller 1's joypadHeld word at 7E:0042); otherwise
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
; randomYSpeed entry makes only the y part random and takes x from newXSpeed. Executed (coverage).
BitingLizard_SetRandomSpeed:
    .a16
    lda #$0002
    jsr SetupRng_Range
    dec a
    sta z:<newXSpeed
@randomYSpeed:
    lda #$0002
    jsr SetupRng_Range
    dec a
    sta z:<newYSpeed
    ldx z:<setupCurObject
    lda z:<newXSpeed
    sta a:SetupObject::xSpeed,x
    lda z:<newYSpeed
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
    lda #REACTION_RELEASED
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
