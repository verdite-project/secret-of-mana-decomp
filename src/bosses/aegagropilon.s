; bosses/aegagropilon.s
; C2:5150-C2:53F1
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Aegagropilon_Init, Aegagropilon_ChooseIdleList, Aegagropilon_ChooseAttack
.export Aegagropilon_ChooseHitList, Aegagropilon_OnDeath, Aegagropilon_MoveWithGravity
.export Aegagropilon_TestHigh, Aegagropilon_SwallowTarget, Aegagropilon_MarkHitOnTarget
.export Aegagropilon_ReleaseTarget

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
    stx z:<selfObject
    .i16
    ldx #.loword(AegagropilonPart_Update)
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$1
    jsr SetupObj_Allocate
    lda z:<selfObject
    sta a:SetupObject::params,x
    lda #$0000
    sta a:SetupObject::params+2,x
    ldx #.loword(AegagropilonPart_Update)
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$1
    jsr SetupObj_Allocate
    lda z:<selfObject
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
    ; Never runs: chosen only with mode $8000, which this object never gets: its mode writes store $0000, $0001 and $8000 (action $17, in none of its lists), and bit 15 only over low byte 1.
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
; more: Aegagropilon_AttackList02; else without COMBAT_FLAG_WALL in Actor::combatFlags: Aegagropilon_AttackList01; else when the target's status
; is clear one of the two words of Aegagropilon_WallAttackLists at random, otherwise Aegagropilon_IdleList02.
; Out: carry clear, A = list.
Aegagropilon_AttackMode0:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::mode,x
    .a16
    bit #$8000
    beq @notLanding
    ; Never runs: mode $8000 never arises for this object (see Aegagropilon_IdleListMode0), so Aegagropilon_AttackList04 is never chosen.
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
    bcc @targetRightOrBelow
    lda #.loword(Aegagropilon_AttackList02)
    clc
    rts
@targetRightOrBelow:
    ldx z:<setupCurObject
    lda a:Actor::combatFlags,x
    bit #COMBAT_FLAG_WALL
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
    lda f:Aegagropilon_WallAttackLists,x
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

; Attack in mode 1: the first time (sets mode bit 15) one of the four words of Aegagropilon_FirstAttackListsMode1
; at random, carry clear; after that Aegagropilon_AttackList03 with the carry left by Aegagropilon_ChooseAttack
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
    lda f:Aegagropilon_FirstAttackListsMode1,x
    clc
    rts

; Aegagropilon hitRoutine: the word of Aegagropilon_HitListsByMode indexed by the low byte of mode.
; Out: A = list.
Aegagropilon_ChooseHitList:
    lda a:BossObject::mode,x
    .a16
    and #$00FF
    asl a
    tax
    lda f:Aegagropilon_HitListsByMode,x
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
; Never runs: only actions $14 and $15 of Aegagropilon_AttackList04 lead here, and that list is chosen only with mode $8000, which this object never gets.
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
; Never runs: only action $16 of Aegagropilon_AttackList04 leads here, and that list is chosen only with mode $8000, which this object never gets.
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

; Lets the target go: reaction REACTION_RELEASED (unless the target has an effect, or bit 7 of self's status low byte is
; set), flinchTimer 1, displayFlags bit 7 cleared. Op $10 of Aegagropilon_Action16. In: X = self.
; Never runs: only action $16 of Aegagropilon_AttackList04 leads here, and that list is chosen only with mode $8000, which this object never gets.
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
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #$0087
    sta a:SetupObject::params+4,x
    jsr SetupObj_SetAnimation
    lda #.loword(AegagropilonPart_FollowParent)
    sta a:SetupObject::actionHandler,x
    lda a:SetupObject::params+2,x
    beq AegagropilonPart_Run
    lda a:SetupObject::flags,x
    ora #SETUPOBJ_HFLIP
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
