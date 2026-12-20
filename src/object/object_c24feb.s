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

; TropicalloShot state 1 (state table of TropicalloShot_Update, object_2): flies toward the
; Tropicallo shot's target (linkedSlot) with SetupObj_AccelerateInDirection (8 directions,
; speed table DC:E663) until it is within $20 of it and lower than $40 above the ground; then
; lands: state + 1, shadow and action handler off, burst animation $170, palette row 15 = $48.
TropicalloShot_Chase:
    ldx z:<setupCurObject
    lda a:SetupObject::linkedSlot,x
    jsr SetupObj_GetTargetDistance
    ldx z:<setupCurObject
    .a16
    cmp #$0020
    bcs @loc_C25002
    lda a:SetupObject::z,x
    cmp #$0040
    bcc @loc_C25021
@loc_C25002:
    lda a:SetupObject::linkedSlot,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    lda #$0002
    sta z:<setupTemp
    lda #$DC00
    sta z:<(setupCallVector+1)
    lda #$E663
    sta z:<setupCallVector
    jsr SetupObj_AccelerateInDirection
    clc
    rts
@loc_C25021:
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
    bne @loc_C25053
    jsr SetupObj_RegisterHitForParent
    bcc @loc_C25053
    .a16
    lda #$0001
    sta a:SetupObject::params+2,x
@loc_C25053:
    lda a:SetupObject::animDelay,x
    bne @loc_C2507B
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
@loc_C2507B:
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
    bpl @loc_C250A7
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
@loc_C250A7:
    sta a:SetupObject::z,x
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    lda a:SetupObject::zSpeed,x
    sec
    sbc #$0001
    sta a:SetupObject::zSpeed,x
    rts

; Handler of a palette blinker spawned by the Tropicallo code (C2:4535): dispatches state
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

; TropicalloBlink state 1: every 12 frames fades palette row 15 to params (SetupObj_SpawnPaletteTask,
; 8 steps) and goes to state 2; frees itself (carry set) once the Tropicallo reaches state 4 (dying).
TropicalloBlink_ShowFirst:
    ldx z:<setupCurObject
    lda a:SetupObject::params+4,x
    tax
    lda a:SetupObject::state,x
    .a16
    cmp #$0004
    bcs @loc_C2511D
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    cmp #$000C
    bne @loc_C2511B
    lda a:SetupObject::params,x
    tax
    lda #$0008
    .i16
    ldy #$000F
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@loc_C2511B:
    clc
    rts
@loc_C2511D:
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
    bcs @loc_C2514E
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    cmp #$000C
    bne @loc_C2514C
    lda a:SetupObject::params+2,x
    tax
    lda #$0008
    .i16
    ldy #$000F
    jsr SetupObj_SpawnPaletteTask
    ldx z:<setupCurObject
    dec a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
@loc_C2514C:
    clc
    rts
@loc_C2514E:
    sec
    rts

; Aegagropilon Init hook: frame bank C7, groundOffset $2A, sizeIndex $11, special attack $5F;
; spawns two AegagropilonPart records (flags $3801) with params = self, params+2 = part index 0 / 1.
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

; Idle list in mode 0: targets the nearest character (4 directions); once mode bit 15 is set (Aegagropilon_AttackMode1)
; or one time in three list $D902, else the walk list for targetDir (table DC:DAD2).
Aegagropilon_IdleListMode0:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::mode,x
    .a16
    bit #$8000
    beq @loc_C251B1
    lda #.loword(ScriptedObj_Data_b+1201)
    rts
@loc_C251B1:
    lda #$0002
    jsr SetupRng_Range
    bne @loc_C251BD
    lda #.loword(ScriptedObj_Data_b+1201)
    rts
@loc_C251BD:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_Data_b+1665,x
    rts

; Idle list in mode 1: list $D900.
Aegagropilon_IdleListMode1:
    .a16
    lda #.loword(ScriptedObj_Data_b+1199)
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

; Attack in mode 0: with mode bit 15 set, facing up (targetDir 1) and closer than 2 tiles:
; $D916 (land on the target); target below (direction8 >= 4): $D908; not combatFlags bit 6:
; $D906; else one of two lists at DC:DADA when the target's status is clear, $D902 when not.
; Always carry clear.
Aegagropilon_AttackMode0:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::mode,x
    .a16
    bit #$8000
    beq @loc_C251FF
    lda a:BossObject::targetDir,x
    cmp #$0001
    bne @loc_C251FF
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0002
    bcs @loc_C251FF
    lda #.loword(ScriptedObj_Data_b+1221)
    clc
    rts
@loc_C251FF:
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    cmp #$0004
    bcc @loc_C2520F
    lda #.loword(ScriptedObj_Data_b+1207)
    clc
    rts
@loc_C2520F:
    ldx z:<setupCurObject
    lda a:Actor::combatFlags,x
    bit #$0040
    bne @loc_C2521E
    lda #.loword(ScriptedObj_Data_b+1205)
    clc
    rts
@loc_C2521E:
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    adc #$E000
    tay
    lda a:Actor::status,y
    bne @loc_C2523B
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_Data_b+1673,x
    clc
    rts
@loc_C2523B:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda #.loword(ScriptedObj_Data_b+1201)
    clc
    rts

; Attack in mode 1: once (sets mode bit 15) one of four lists at DC:DADE (carry clear); after
; that $D911 with carry unchanged.
Aegagropilon_AttackMode1:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    .a16
    bit #$8000
    beq @loc_C25256
    lda #.loword(ScriptedObj_Data_b+1216)
    rts
@loc_C25256:
    ora #$8000
    sta a:BossObject::mode,x
    lda #$0003
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_Data_b+1677,x
    clc
    rts

; Aegagropilon ChooseHitList hook: list for the low byte of mode (table DC:DAE6).
Aegagropilon_ChooseHitList:
    lda a:BossObject::mode,x
    .a16
    and #$00FF
    asl a
    tax
    lda f:ScriptedObj_Data_b+1685,x
    rts

; Aegagropilon OnDeath hook: nothing.
Aegagropilon_OnDeath:
    rts

; Aegagropilon move routine: z += zSpeed (32-bit), clamped at the ground (all z words cleared);
; zSpeed += setupGravity, then SetupObj_MoveSubpixelWithCollision.
Aegagropilon_MoveWithGravity:
    lda a:SetupObject::zSpeedSub,x
    clc
    adc a:SetupObject::zSub,x
    sta a:SetupObject::zSub,x
    lda a:SetupObject::zSpeed,x
    adc a:SetupObject::z,x
    sta a:SetupObject::z,x
    bpl @loc_C25299
    stz a:SetupObject::zSub,x
    stz a:SetupObject::z,x
    stz a:SetupObject::zSpeedSub,x
    stz a:SetupObject::zSpeed,x
@loc_C25299:
    lda a:SetupObject::zSpeedSub,x
    clc
    adc a:setupGravity
    sta a:SetupObject::zSpeedSub,x
    lda a:SetupObject::zSpeed,x
    adc a:setupGravity+2
    sta a:SetupObject::zSpeed,x
    jsr SetupObj_MoveSubpixelWithCollision
    rts

; Aegagropilon end test: carry set while z >= $200 (high in the air).
Aegagropilon_TestHigh:
    lda a:SetupObject::z,x
    .a16
    cmp #$0200
    rts

; Aegagropilon step routine: holds the swallowed target (SetupObj_SwallowTarget) at its own map
; position; when the target is free (status, effectState and displayFlags clear) puts it into
; reaction $24 (status bit 0, flinchTimer $20). Y = target actor.
Aegagropilon_SwallowTarget:
    jsr SetupObj_SwallowTarget
    lda a:SetupObject::mapX,x
    sta a:Actor::xPos,y
    lda a:SetupObject::mapY,x
    sta a:Actor::yPos,y
    lda a:Actor::status,y
    bne @loc_C252EE
    sep #$20
    .a8
    lda a:Actor::effectState,y
    bne @loc_C252EC
    lda a:Actor::displayFlags,y
    bne @loc_C252EC
    lda a:Actor::reaction,y
    lda #$24
    sta a:Actor::reaction,y
    lda #$01
    ora a:Actor::status,y
    sta a:Actor::status,y
    lda #$20
    sta a:Actor::flinchTimer,y
@loc_C252EC:
    rep #$20
    .a16
@loc_C252EE:
    rts

; Lone RTS between two routines; nothing references it (likely an emptied hook).
sub_C252EF:
    rts

; Marks a hit on the target (BossObject::targetSlot): its bit in the target's pendingHits and self's
; bit (record index from E600) in the target actor's struckMask. Same as SetupObj_MarkHitOnTarget
; but without its tests.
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
    adc #$E000
    tay
    lda z:<setupCurObject
    sec
    sbc #$E600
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

; Lets the target go: reaction $0E (unless the target has an effect or self's status bit 7 is set),
; flinchTimer 1, displayFlags bit 7 cleared.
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
    bne @loc_C25344
    lda a:Actor::status,x
    bmi @loc_C25344
    lda #$0E
    sta a:Actor::reaction,y
@loc_C25344:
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

; AegagropilonPart state 0: frame bank C7, slotState 1, animation $87 (kept in params+4), action
; handler AegagropilonPart_FollowParent; part 1 gets flags bit 6 (drawn mirrored); falls into Run.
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

; AegagropilonPart state 1: follows the parent's current action (MatchParentAction) until the
; parent (params) reaches state 6 (death over), then frees itself (carry set).
AegagropilonPart_Run:
    ldx z:<setupCurObject
    ldy a:SetupObject::params,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0006
    bcs @loc_C2539D
    jsr AegagropilonPart_MatchParentAction
    clc
    rts
@loc_C2539D:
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

; Sets the part's animation from the parent's currentAction: table DC:E1EA for part 0, DC:E21C
; for part 1; only when it changed (params+4). Y = parent.
AegagropilonPart_MatchParentAction:
    lda a:SetupObject::params+2,x
    bne @loc_C253DA
    lda a:BossObject::currentAction,y
    asl a
    tax
    lda f:ScriptedObj_ConstPool+490,x
    ldx z:<setupCurObject
    cmp a:SetupObject::params+4,x
    beq @loc_C253F0
    sta a:SetupObject::params+4,x
    jsr SetupObj_SetAnimation
    bra @loc_C253F0
@loc_C253DA:
    lda a:BossObject::currentAction,y
    asl a
    tax
    lda f:ScriptedObj_ConstPool+540,x
    ldx z:<setupCurObject
    cmp a:SetupObject::params+4,x
    beq @loc_C253F0
    sta a:SetupObject::params+4,x
    jsr SetupObj_SetAnimation
@loc_C253F0:
    rts

; Spikey Tiger / Blue Spike Init hook (record 12; types $5B spawnParam 0, $6B spawnParam 1): frame
; bank C7, mode 0, params+14 = 0 (Blue Spike's low-hp attack not used yet), z = $400 (starts in
; the air), shadowSize 5.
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
    beq @loc_C2540B
@loc_C2540B:
    rts

; Spikey Tiger ChooseIdleList hook: targets the nearest character (4 directions); list for targetDir
; from DC:E24E when closer than 3 tiles, else from DC:E256.
SpikeyTiger_ChooseIdleList:
    jsr SetupObj_TargetNearestDir4
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0003
    bcs @loc_C25424
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+590,x
    rts
@loc_C25424:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+598,x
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

; Spikey Tiger attack choice. Mode 0 (on the ground): one time in four clears hitReaction bits
; 4-7 and takes one of two lists at DC:E262; else, closer than 3 tiles with the target in front
; (direction8 outside 3-6) $DB26, otherwise one of two lists at DC:E25E. Mode != 0: two times in
; three, if hitReaction bits 5-6 are clear, one of three lists at DC:E266; else clears hitReaction
; bits 4-7 and returns $DB29. Carry clear.
SpikeyTiger_ChooseAttackTiger:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    bne @loc_C25497
    .a16
    lda #$0003
    jsr SetupRng_Range
    bne @loc_C25465
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    and #$FF0F
    sta a:SetupObject::hitReaction,x
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+610,x
    clc
    rts
@loc_C25465:
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0003
    bcs @loc_C25489
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    cmp #$0003
    bcc @loc_C25484
    cmp #$0007
    bcc @loc_C25489
@loc_C25484:
    lda #.loword(ScriptedObj_Data_b+1749)
    clc
    rts
@loc_C25489:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+606,x
    clc
    rts
@loc_C25497:
    lda #$0002
    jsr SetupRng_Range
    beq @loc_C254B7
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    bit #$0060
    bne @loc_C254B7
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+614,x
    clc
    rts
@loc_C254B7:
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    and #$FF0F
    sta a:SetupObject::hitReaction,x
    lda #.loword(ScriptedObj_Data_b+1752)
    clc
    rts

; Blue Spike attack choice: the first time its damage level reaches 3 (hp <= 1/3 of hpMax,
; SetupObj_GetDamageLevel) sets params+14 and returns $DB38; otherwise as the Tiger with the
; tables DC:E270 / DC:E26C / DC:E274 and $DB48 in place of $DB29.
SpikeyTiger_ChooseAttackBlueSpike:
    ldx z:<setupCurObject
    lda a:SetupObject::params+14,x
    bne @loc_C254E3
    jsr SetupObj_GetDamageLevel
    ldx z:<setupCurObject
    .a16
    cmp #$0003
    bcc @loc_C254E3
    lda #$0001
    sta a:SetupObject::params+14,x
    lda #.loword(ScriptedObj_Data_b+1767)
    clc
    rts
@loc_C254E3:
    ldx z:<setupCurObject
    lda a:BossObject::mode,x
    bne @loc_C2553D
    lda #$0003
    jsr SetupRng_Range
    bne @loc_C2550B
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    and #$FF0F
    sta a:SetupObject::hitReaction,x
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+624,x
    clc
    rts
@loc_C2550B:
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0003
    bcs @loc_C2552F
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    cmp #$0003
    bcc @loc_C2552A
    cmp #$0007
    bcc @loc_C2552F
@loc_C2552A:
    lda #.loword(ScriptedObj_Data_b+1749)
    clc
    rts
@loc_C2552F:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+620,x
    clc
    rts
@loc_C2553D:
    lda #$0002
    jsr SetupRng_Range
    beq @loc_C2555D
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    bit #$0060
    bne @loc_C2555D
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+628,x
    clc
    rts
@loc_C2555D:
    ldx z:<setupCurObject
    lda a:SetupObject::hitReaction,x
    and #$FF0F
    sta a:SetupObject::hitReaction,x
    lda #.loword(ScriptedObj_Data_b+1783)
    clc
    rts

; Spikey Tiger ChooseHitList hook: list $DB08.
SpikeyTiger_ChooseHitList:
    .a16
    lda #.loword(ScriptedObj_Data_b+1719)
    rts

; Spikey Tiger OnDeath hook: nothing.
SpikeyTiger_OnDeath:
    rts

; Spikey Tiger death step: SetupObj_StartDeath.
SpikeyTiger_StartDeath:
    jsr SetupObj_StartDeath
    rts

; Spikey Tiger death step routine: every 4th frame spawns an explosion at a random spot
; (SetupObj_SpawnAtRandomWithPalette); cycles the palette rows. Carry clear.
SpikeyTiger_DeathStep:
    lda a:SetupObject::stateTimer,x
    .a16
    and #$0003
    bne @loc_C25581
    jsr SetupObj_SpawnAtRandomWithPalette
@loc_C25581:
    jsr SetupObj_CyclePaletteRows
    clc
    rts

; Ends an effect on self: effectState 0, animation command $8A00, palette rows 13 and 14 = $2F.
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

; Spikey Tiger step routine: pins the target (BossObject::targetSlot) when it is free (status
; bits $C568 and effectState clear): reaction 7, status bit 0, flinchTimer $20, position = own
; map position + (16, 1).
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
    bne @loc_C255E0
    sep #$20
    .a8
    lda a:Actor::effectState,y
    bne @loc_C255E0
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
@loc_C255E0:
    rep #$20
    rts

; Lets the pinned target go: y + 2, reaction $0E unless it has an effect, flinchTimer 1.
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
    bne @loc_C25603
    lda #$0E
    sta a:Actor::reaction,y
@loc_C25603:
    lda #$01
    sta a:Actor::flinchTimer,y
    rep #$20
    .a16
    rts

; Action step: aims the velocity at the target with speed 12 (SetupObj_AimVelocityAtTarget).
SetupObj_AimAtTargetSpeed12:
    .a16
    lda #$000C
    jsr SetupObj_AimVelocityAtTarget
    rts

; Action move routine: moves x then y by xSpeed / ySpeed; on a map wall or a character
; (SetupObj_TestMapCollision / SetupObj_TestCharacterCollision) undoes that axis's step and
; reverses its speed (rebounds).
SetupObj_MoveRebounding:
    lda a:SetupObject::mapX,x
    clc
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C25626
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C2563A
@loc_C25626:
    lda a:SetupObject::mapX,x
    sec
    sbc a:SetupObject::xSpeed,x
    sta a:SetupObject::mapX,x
    lda a:SetupObject::xSpeed,x
    .a16
    eor #$FFFF
    inc a
    sta a:SetupObject::xSpeed,x
@loc_C2563A:
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @loc_C2564E
    jsr SetupObj_TestCharacterCollision
    bcc @loc_C25662
@loc_C2564E:
    lda a:SetupObject::mapY,x
    sec
    sbc a:SetupObject::ySpeed,x
    sta a:SetupObject::mapY,x
    lda a:SetupObject::ySpeed,x
    eor #$FFFF
    inc a
    sta a:SetupObject::ySpeed,x
@loc_C25662:
    rts

; Action move routine: speed toward the target (BossObject::targetSlot) by its 8-way direction
; (Math_Direction8) from SetupObj_SteerSpeeds, then SetupObj_MoveWithCollision.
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

; Action end test: when z <= $20 lands (z, zSub, actionHandler cleared) and returns carry set;
; carry clear while higher. Executed at run time (coverage).
SetupObj_LandBelowHeight32:
    lda a:SetupObject::z,x
    sec
    .a16
    sbc #$0020
    beq @loc_C256CE
    bpl @loc_C256D9
@loc_C256CE:
    stz a:SetupObject::zSub,x
    stz a:SetupObject::z,x
    stz a:SetupObject::actionHandler,x
    sec
    rts
@loc_C256D9:
    clc
    rts

; Jabberwocky / Hydra state 0 (handler installed by the set-up scripts of types $5C spawnParam 0 and
; $6D spawnParam 1; not a scripted-object record): frame bank C7, cooldown $20, Hydra gets flags
; bits 0-1 = 2 (palette); hp threshold, think delay; on the ground, shadowSize and sizeIndex 4;
; spawns a shadow (SetupShadow_Update, size 4) and two heads (JabberHead_Start, flags $3821,
; headIndex 1 then 0, screenY $7FF, layerFlags 1, body = self) whose records go into head0 / head1;
; animation $18, handler Jabberwocky_Update, state + 1, special attack $60.
Jabberwocky_Start:
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0020
    sta a:Jabberwocky::cooldown,x
    lda a:SetupObject::spawnParam,x
    bne @loc_C256EB
    bra @loc_C256F7
@loc_C256EB:
    lda a:SetupObject::flags,x
    and #$FFFC
    ora #$0002
    sta a:SetupObject::flags,x
@loc_C256F7:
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
@loc_C2572B:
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
    bpl @loc_C2572B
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

; Jabberwocky handler: faces the target; while neither head has a command pending decides an attack
; (Jabberwocky_Decide), then checks damage. Carry clear.
Jabberwocky_Update:
    jsr Jabberwocky_FaceTarget
    jsr Jabberwocky_TestHeadsBusy
    bcs @loc_C25788
    jsr Jabberwocky_Decide
    jsr Jabberwocky_TestHeadsBusy
    bcs @loc_C25788
    jsr Jabberwocky_CheckDamage
@loc_C25788:
    clc
    rts

; Carry set when either head still has a command (JabberHead::command != 0).
Jabberwocky_TestHeadsBusy:
    ldy a:Jabberwocky::head0,x
    lda a:JabberHead::command,y
    bne @loc_C2579C
    ldy a:Jabberwocky::head1,x
    lda a:JabberHead::command,y
    bne @loc_C2579C
    clc
    rts
@loc_C2579C:
    sec
    rts

; Targets the nearest character (linkedSlot). While self is hit / stunned (status bits $8003,
; effectState bits 5-7) or the cooldown runs (decremented here), keeps the rest animation $18;
; else sets targetDir = 8-way direction to the target and the facing animation $18 + low nibble of
; Jabberwocky_FacingAnims[dir], whose high byte gives the flags bits 6-7 (mirroring).
Jabberwocky_FaceTarget:
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:SetupObject::linkedSlot,x
    lda a:Actor::status,x
    .a16
    bit #$8003
    bne @loc_C257C5
    lda a:Actor::effectState,x
    bit #$00E0
    bne @loc_C257C5
    lda a:Jabberwocky::cooldown,x
    bne @loc_C257D1
    lda a:BossObject::thinkDelay,x
    lsr a
    lsr a
    cmp a:BossObject::thinkDelay,x
    bcc @loc_C257D6
@loc_C257C5:
    lda #$0018
    cmp a:SetupObject::animScript,x
    beq @loc_C257D0
    jsr SetupObj_SetAnimation
@loc_C257D0:
    rts
@loc_C257D1:
    dec a:Jabberwocky::cooldown,x
    bra @loc_C257C5
@loc_C257D6:
    lda a:SetupObject::linkedSlot,x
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
    beq @loc_C2580C
    jsr SetupObj_SetAnimation
    lda a:SetupObject::flags,x
    and #$FF3F
    sta z:<(bossTemp+2)
    lda z:<(bossTemp+1)
    and #$00C0
    ora z:<(bossTemp+2)
    sta a:SetupObject::flags,x
@loc_C2580C:
    rts

; 8 words, one per direction: low nibble = animation offset, bits 14-15 = flip bits for flags.
Jabberwocky_FacingAnims:
    .word $0004, $0003, $0001, $4003, $4004, $0002, $0002, $0002

; Jabberwocky decision, once frameCounter passes thinkDelay (then reset): target closer than 8 tiles
; and 7 times in 8: cooldown 8, special attack $60-$63, the head on the target's side (head1
; when the target's x >= own x, else head0) gets JABBERHEAD_LUNGE and the target slot. Else:
; cooldown $20, both heads JABBERHEAD_RETURN; then two times in three fires a projectile
; (Jabberwocky_FireAtTarget: $09 for Jabberwocky; Hydra alternates $00 / $1B); otherwise casts
; a spell: $0107 while hp > hpMax / 4, $020B when lower (Jabberwocky_CastSpell).
Jabberwocky_Decide:
    ldx z:<setupCurObject
    lda a:BossObject::thinkDelay,x
    cmp a:SetupObject::frameCounter,x
    bcc @loc_C25828
    rts
@loc_C25828:
    stz a:SetupObject::frameCounter,x
    lda a:SetupObject::linkedSlot,x
    jsr SetupObj_GetTargetDistance16
    ldx z:<setupCurObject
    .a16
    cmp #$0008
    bcs @loc_C2588F
    lda #$0007
    jsr SetupRng_Range
    ldx z:<setupCurObject
    cmp #$0000
    beq @loc_C2588F
    lda #$0008
    sta a:Jabberwocky::cooldown,x
    lda #$0003
    jsr SetupRng_Range
    clc
    adc #$0060
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    lda a:SetupObject::linkedSlot,x
    asl a
    xba
    clc
    adc #$E000
    tay
    lda a:Actor::xPos,y
    cmp a:SetupObject::mapX,x
    bcc @loc_C2587F
    ldy a:Jabberwocky::head1,x
    lda #JABBERHEAD_LUNGE
    sta a:JabberHead::command,y
    lda a:SetupObject::linkedSlot,x
    sta a:SetupObject::linkedSlot,y
    rts
@loc_C2587F:
    ldy a:Jabberwocky::head0,x
    lda #JABBERHEAD_LUNGE
    sta a:JabberHead::command,y
    lda a:SetupObject::linkedSlot,x
    sta a:SetupObject::linkedSlot,y
    rts
@loc_C2588F:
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
    beq @loc_C258D7
    lda #$0004
    sta a:SetupObject::linkedSlot,x
    lda a:SetupObject::spawnParam,x
    bne @loc_C258C5
    lda #$0009
    jsr Jabberwocky_FireAtTarget
    rts
@loc_C258C5:
    dec z:<bossTemp
    lda z:<bossTemp
    beq @loc_C258D0
    lda #$0000
    bra @loc_C258D3
@loc_C258D0:
    lda #$001B
@loc_C258D3:
    jsr Jabberwocky_FireAtTarget
    rts
@loc_C258D7:
    lda a:Actor::hpMax,x
    lsr a
    lsr a
    cmp a:Actor::hp,x
    bcs @loc_C258E8
    lda #$0107
    jsr Jabberwocky_CastSpell
    rts
@loc_C258E8:
    lda #$020B
    jsr Jabberwocky_CastSpell
    rts

; Loads special attack A and spawns its projectile (SetupObj_SpawnProjectile) at the target in
; linkedSlot with no offset ($0295 / $0297 = 0).
Jabberwocky_FireAtTarget:
    sta z:<bossTemp
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    ldy a:SetupObject::linkedSlot,x
    stz z:<setupScratch
    stz z:<(setupScratch+2)
    lda z:<bossTemp
    jsr SetupObj_SpawnProjectile
    rts

; Casts spell A (low byte = spell, high byte = target mode; SetupObj_SetSpellTargets) and marks self
; as the pending caster; with 0 MP it pulls the return address and so returns from its caller.
Jabberwocky_CastSpell:
    ldx z:<setupCurObject
    sta z:<bossTemp
    sep #$20
    .a8
    lda a:Actor::mp,x
    rep #$20
    .a16
    beq @loc_C2591E
    lda z:<bossTemp
    jsr SetupObj_SetSpellTargets
    lda z:<setupCurObject
    sta a:setupPendingCaster
    rts
@loc_C2591E:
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
    bne @loc_C25932
    lda #$02
    bra @loc_C25934
@loc_C25932:
    lda #$06
@loc_C25934:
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
    bpl @loc_C2594D
    lda #$0000
@loc_C2594D:
    sta a:Jabberwocky::hpThreshold,x
    rts

; Damage check: when hp has fallen to hpThreshold a head withers (JABBERHEAD_WITHER): the one on the
; target's side if it is not lost, else the other, else head0 again (none if all lost); new
; threshold, params+10 saved in savedValue. Otherwise, when SetupObj_TakeHitReaction reports a hit,
; both heads recoil. When status bit 15 (dead) is set, both heads get JABBERHEAD_DIE and the
; handler becomes Jabberwocky_DeathUpdate, state 0.
Jabberwocky_CheckDamage:
    ldx z:<setupCurObject
    lda a:Jabberwocky::hpThreshold,x
    beq @loc_C259A6
    cmp a:Actor::hp,x
    bcc @loc_C259A6
    jsr Jabberwocky_SetHpThreshold
    lda a:SetupObject::params+10,x
    sta a:Jabberwocky::savedValue,x
    ldx z:<setupCurObject
    lda a:SetupObject::linkedSlot,x
    asl a
    xba
    tay
    lda a:Actor::xPos,y
    cmp a:SetupObject::mapX,x
    bcc @loc_C25986
    ldy a:Jabberwocky::head0,x
    lda a:JabberHead::lost,y
    bmi @loc_C25986
    .a16
    lda #JABBERHEAD_WITHER
    sta a:JabberHead::command,y
    bra @loc_C259BC
@loc_C25986:
    ldy a:Jabberwocky::head1,x
    lda a:JabberHead::lost,y
    bmi @loc_C25996
    lda #JABBERHEAD_WITHER
    sta a:JabberHead::command,y
    bra @loc_C259BC
@loc_C25996:
    ldy a:Jabberwocky::head0,x
    lda a:JabberHead::lost,y
    bmi @loc_C259A6
    lda #JABBERHEAD_WITHER
    sta a:JabberHead::command,y
    bra @loc_C259BC
@loc_C259A6:
    jsr SetupObj_TakeHitReaction
    bcc @loc_C259BC
    ldx z:<setupCurObject
    ldy a:Jabberwocky::head0,x
    lda #JABBERHEAD_RECOIL
    sta a:JabberHead::command,y
    ldy a:Jabberwocky::head1,x
    sta a:JabberHead::command,y
@loc_C259BC:
    ldx z:<setupCurObject
    lda a:Actor::status,x
    bmi @loc_C259C4
    rts
@loc_C259C4:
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

; JabberHead handler, start: clears its motion, offsets, lost flag and weapon box, slotState 1,
; handler JabberHead_StartIdle; clears the 128-word neck history at jabberNeckHistory (7E:F500) + $200 * headIndex
; and builds the sprite pieces. Also re-entered after a head regrows.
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
@loc_C25A2A:
    sta a:.loword(jabberNeckHistory),x
    inx
    inx
    dey
    bne @loc_C25A2A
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

; Command 6 (head lost): lost = $FFFF, no action handler, step 0, handler JabberHead_Wither;
; regrow timer $40 for the Hydra, $FFFF (never) for the Jabberwocky.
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

; Withering head: each frame moves the tile numbers of the 6 neck pieces (setupCurPieces + $14,
; from the end) along a sequence $1AA4.. capped at $1AAA (step + 2 per frame), plays sound $15;
; when the last piece is done the handler becomes JabberHead_WaitRegrow. A pending
; JABBERHEAD_DIE is still obeyed. Carry clear.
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
@loc_C25A79:
    lda z:<bossTemp
    and #$01FF
    cmp #$00AA
    bcc @loc_C25A88
    lda #$1AAA
    bra @loc_C25A8A
@loc_C25A88:
    lda z:<bossTemp
@loc_C25A8A:
    sta a:SpritePiece::tile+1,x
    lda z:<bossTemp
    sec
    sbc #$0002
    sta z:<bossTemp
    and #$01FF
    cmp #$00A4
    bcc @loc_C25AAC
    dex
    dex
    dex
    dex
    dey
    bne @loc_C25A79
    ldx z:<setupCurObject
    lda #.loword(JabberHead_WaitRegrow)
    sta a:SetupObject::updateHandler,x
@loc_C25AAC:
    ldx z:<setupCurObject
    inc a:JabberHead::step,x
    inc a:JabberHead::step,x
    lda #$0015
    ldx #$000F
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
    lda a:JabberHead::command,x
    cmp #$0004
    bne @loc_C25ACA
    jsr JabberHead_TakeCommand
@loc_C25ACA:
    stz a:JabberHead::command,x
    clc
    rts

; Lost head: hides the pieces (slotState 0) and counts the timer down; at 0 the head regrows
; (handler JabberHead_Start, lost cleared, new body hp threshold). Obeys JABBERHEAD_DIE.
JabberHead_WaitRegrow:
    ldy z:<setupCurPieces
    .a16
    lda #$0000
    sta a:PieceList::count,y
    dec a:JabberHead::timer,x
    bne @loc_C25AEC
    lda #.loword(JabberHead_Start)
    sta a:SetupObject::updateHandler,x
    stz a:JabberHead::lost,x
    lda a:JabberHead::body,x
    tax
    jsr Jabberwocky_SetHpThreshold
@loc_C25AEC:
    lda a:JabberHead::command,x
    cmp #$0004
    bne @loc_C25AF7
    jsr JabberHead_TakeCommand
@loc_C25AF7:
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

; Recoil action handler: after $40 frames, or as soon as the body is no longer hit (status bits 0-1),
; the head goes on with a lunge (when the body's frameCounter has passed half its thinkDelay)
; or idles. Meanwhile every 32 steps picks a new sway point as velocity, shows the head tile of
; the step (JabberHead_DirectionTiles), moves, updates the neck and opens the mouth.
JabberHead_Recoil:
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0040
    beq @loc_C25B23
    ldy a:JabberHead::body,x
    lda a:Actor::status,y
    bit #$0003
    bne @loc_C25B3D
@loc_C25B23:
    ldy a:JabberHead::body,x
    lda a:BossObject::thinkDelay,y
    lsr a
    cmp a:SetupObject::frameCounter,y
    bcs @loc_C25B37
    lda #.loword(JabberHead_StartLunge)
    sta a:SetupObject::updateHandler,x
    bra @loc_C25B3D
@loc_C25B37:
    lda #.loword(JabberHead_StartIdle)
    sta a:SetupObject::updateHandler,x
@loc_C25B3D:
    lda a:JabberHead::step,x
    bit #$001F
    bne @loc_C25B54
    jsr JabberHead_PickSwayTarget
    lda a:JabberHead::targetX,x
    sta a:JabberHead::velocityX,x
    lda a:JabberHead::targetY,x
    sta a:JabberHead::velocityY,x
@loc_C25B54:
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
    bne @loc_C25B84
    sec
    rts
@loc_C25B84:
    clc
    rts

; Command 3: aims a lunge at the target in linkedSlot from the head's position (body + offset high
; bytes, Math_Angle256): targetX/Y = 8 * cos / sin (the push), velocity = -4 * cos / sin (a
; short pull-back first); action handler JabberHead_Lunge, handler JabberHead_LungeUpdate.
JabberHead_StartLunge:
    lda a:SetupObject::linkedSlot,x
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
    bpl @loc_C25BA8
    ora #$FF00
@loc_C25BA8:
    clc
    adc a:SetupObject::mapX,x
    sta z:<mathResult
    lda a:JabberHead::offsetY,x
    php
    xba
    and #$00FF
    plp
    bpl @loc_C25BBC
    ora #$FF00
@loc_C25BBC:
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

; Lunge action handler: advances the neck history, places and redraws the neck, open mouth, arms
; the bite box, steers toward the lunge velocity; when |offsetX| or |offsetY| reaches $3800 closes
; the mouth, stops and returns (handler JabberHead_StartReturn). A new command interrupts it.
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
@loc_C25C2A:
    lda a:JabberHead::offsetX,x
    bpl @loc_C25C33
    eor #$FFFF
    inc a
@loc_C25C33:
    cmp #$3800
    bcs @loc_C25C43
    inx
    inx
    dey
    bne @loc_C25C2A
    ldx z:<setupCurObject
    jsr JabberHead_TakeCommand
    rts
@loc_C25C43:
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

; Command 5 / end of a lunge: action handler JabberHead_Return, handler JabberHead_WaitReturn.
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
    bcc @loc_C25C7E
    lda #.loword(JabberHead_StartIdle)
    sta a:SetupObject::updateHandler,x
@loc_C25C7E:
    clc
    rts

; Return action handler: velocity = (rest offset for headIndex - offset) / 16 on both axes; moves.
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
    bne @loc_C25CE7
    jsr JabberHead_PickSwayTarget
@loc_C25CE7:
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
    beq @loc_C25D07
    bit #$00E0
    beq @loc_C25D07
    rts
@loc_C25D07:
    ldx z:<setupCurObject
    .i16
    ldy #$0002
@loc_C25D0C:
    lda a:JabberHead::velocityX,x
    clc
    adc a:JabberHead::offsetX,x
    sta z:<bossTemp
    bpl @loc_C25D1B
    eor #$FFFF
    inc a
@loc_C25D1B:
    cmp #$5000
    bcs @loc_C25D25
    lda z:<bossTemp
    sta a:JabberHead::offsetX,x
@loc_C25D25:
    inx
    inx
    dey
    bne @loc_C25D0C
    ldx z:<setupCurObject
    rts

; Velocity += (target - velocity) / 32 on both axes, then JabberHead_ApplyVelocity.
JabberHead_SteerToTarget:
    ldx z:<setupCurObject
    .i16
    ldy #$0002
@loc_C25D32:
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
    bne @loc_C25D32
    jsr JabberHead_ApplyVelocity
    rts

; Puts the head record at the base of its neck: body x - 6 (head 0) or + 6 (head 1), body y - $20.
JabberHead_PlaceAtNeckBase:
    ldx z:<setupCurObject
    ldy a:JabberHead::body,x
    lda a:JabberHead::headIndex,x
    bne @loc_C25D72
    lda a:SetupObject::mapX,y
    sec
    .a16
    sbc #$0006
    sta a:SetupObject::mapX,x
    bra @loc_C25D7C
@loc_C25D72:
    lda a:SetupObject::mapX,y
    clc
    adc #$0006
    sta a:SetupObject::mapX,x
@loc_C25D7C:
    lda a:SetupObject::mapY,y
    sec
    sbc #$0020
    sta a:SetupObject::mapY,x
    rts

; Finds the nearest character from the head's real position (record + offset high bytes, restored
; after): linkedSlot, targetDir, headTile = JabberHead_DirectionTiles[targetDir].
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
    bpl @loc_C25D9F
    ora #$FF00
@loc_C25D9F:
    clc
    adc a:SetupObject::mapX,x
    sta a:SetupObject::mapX,x
    lda a:JabberHead::offsetY,x
    php
    xba
    and #$00FF
    plp
    bpl @loc_C25DB4
    ora #$FF00
@loc_C25DB4:
    clc
    adc a:SetupObject::mapY,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:SetupObject::linkedSlot,x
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

; When the head has a command: clears the weapon box and action handler, consumes the command and sets
; handler (and state) to JabberHead_CommandHandlers[command], closes the mouth. Y = self. Carry clear.
JabberHead_TakeCommand:
    ldy z:<setupCurObject
    lda a:JabberHead::command,y
    bne @loc_C25EA6
    clc
    rts
@loc_C25EA6:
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

; Neck physics: for each of the 4 neck joints the new position is the average of the joint's previous
; position (history entry before the current one) and the next joint's new position, starting from
; the head offset; the 4th joint is half of the 3rd (pulled toward the base). Writes the current
; history entry: jabberNeckHistory + $200 * headIndex + 4 * historyIndex + $40 * joint (x, y words).
JabberHead_FollowNeck:
    ldx z:<setupCurObject
    lda a:JabberHead::headIndex,x
    xba
    asl a
    sta z:<(bossTemp+6)
    lda a:JabberHead::historyIndex,x
    dec a
    bpl @loc_C25EDB
    .a16
    lda #$000F
@loc_C25EDB:
    asl a
    asl a
    sta z:<(bossTemp+8)
    lda a:JabberHead::offsetX,x
    sta z:<bossTemp
    lda a:JabberHead::offsetY,x
    sta z:<(bossTemp+2)
    stz z:<(bossTemp+10)
    bra @loc_C25F03
@loc_C25EED:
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
@loc_C25F03:
    lda z:<(bossTemp+10)
    inc a
    cmp #$0004
    bne @loc_C25F1B
    lda z:<bossTemp
    jsr Math_HalveSigned
    sta z:<bossTemp
    lda z:<(bossTemp+2)
    jsr Math_HalveSigned
    sta z:<(bossTemp+2)
    bra @loc_C25F3A
@loc_C25F1B:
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
@loc_C25F3A:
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
    bne @loc_C25EED
    rts

; Builds the 6-piece sprite list of a head at setupCurPieces: the base piece ($1AA0 at -8,-9), 4 neck
; pieces at the joint positions of the current history entry (- 8), the head (offset - $10, tile
; headTile).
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
@loc_C25F87:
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
    bpl @loc_C25F87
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
