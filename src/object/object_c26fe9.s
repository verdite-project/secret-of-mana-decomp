; object/object_c26fe9.s
; C2:6FE9-C2:7802
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export DarkLichPart_WaitParentDeath, DarkLichPart_End, DarkLichPart_MatchParentAction
.export DarkLichPart_CyclePalettes, MechRider_Init, MechRider_ChooseIdleList, MechRider_ChooseAttack
.export MechRider_OnDeath, MechRider_SetShotPalette, MechRider_DeathStart, MechRider_DeathExplosions
.export MechRider_DeathFade, MechRider_AlignWithTargetRow, MechRider_TestNearTargetX
.export MechRider_StepWithSlide, MechRider_StartBob, MechRider_Bob, MechRider_SpawnShot
.export GreatViper_Init, GreatViper_ChooseIdleList, GreatViper_ChooseAttack
.export GreatViper_ChooseHitList, GreatViper_SwallowTarget, GreatViper_MoveWeaving
.export GreatViper_MoveWeavingMirrored

; DarkLichPart state 2: when the parent reaches state 6, animation $133 and state + 1.
DarkLichPart_WaitParentDeath:
    ldx z:<setupCurObject
    ldy a:SetupObject::params,x
    lda a:SetupObject::state,y
    .a16
    cmp #$0006
    bcc @loc_C26FFF
    lda #$0133
    jsr SetupObj_SetAnimation
    inc a:SetupObject::state,x
@loc_C26FFF:
    clc
    rts

; DarkLichPart state 3: frees the record (carry set).
DarkLichPart_End:
    sec
    rts

; Sets the part's animation from the parent's currentAction (table DC:E4A9) when it changed (params+4).
DarkLichPart_MatchParentAction:
    lda a:BossObject::currentAction,y
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1193,x
    ldx z:<setupCurObject
    cmp a:SetupObject::params+4,x
    beq @loc_C27019
    sta a:SetupObject::params+4,x
    jsr SetupObj_SetAnimation
@loc_C27019:
    rts

; On odd frames, while the parent has an animation: animation $133 cycles row 13 only
; (DarkLichPart_CycleRow13); else by animation - $FA (DarkLichPart_CycleRoutines).
DarkLichPart_CyclePalettes:
    lda a:SetupObject::stateTimer,x
    .a16
    bit #$0001
    beq @loc_C2703A
    lda a:SetupObject::animScript,y
    beq @loc_C2703A
    lda a:SetupObject::animScript,x
    cmp #$0133
    beq DarkLichPart_CycleRow13
    sec
    sbc #$00FA
    bmi @loc_C2703A
    asl a
    tax
    jmp (.loword(DarkLichPart_CycleRoutines),x)
@loc_C2703A:
    rts

; Word table: palette-cycle routines for part animations $FA, $FB, $FC (all three rows).
DarkLichPart_CycleRoutines:
    .addr .loword(DarkLichPart_CycleThreeRows)
    .addr .loword(DarkLichPart_CycleThreeRows)
    .addr .loword(DarkLichPart_CycleRow13)

; Sets palette rows 6, 7 and 13 from the step (params+2, 0-3) of DarkLichPart_Row6Ids / Row7Ids / Row13Ids;
; step + 1.
DarkLichPart_CycleThreeRows:
    ldx z:<setupCurObject
    lda a:SetupObject::params+2,x
    tax
    phx
    lda f:DarkLichPart_Row6Ids,x
    .a16
    and #$00FF
    .i16
    ldx #$0006
    jsr Setup_SetPaletteRow
    plx
    phx
    lda f:DarkLichPart_Row7Ids,x
    and #$00FF
    ldx #$0007
    jsr Setup_SetPaletteRow
    plx
    lda f:DarkLichPart_Row13Ids,x
    and #$00FF
    ldx #$000D
    jsr Setup_SetPaletteRow
    ldx z:<setupCurObject
    inc a:SetupObject::params+2,x
    lda a:SetupObject::params+2,x
    and #$0003
    sta a:SetupObject::params+2,x
    rts

; Sets palette row 13 from DarkLichPart_Row13AltIds[step]; step + 1.
DarkLichPart_CycleRow13:
    ldx z:<setupCurObject
    lda a:SetupObject::params+2,x
    tax
    lda f:DarkLichPart_Row13AltIds,x
    .a16
    and #$00FF
    .i16
    ldx #$000D
    jsr Setup_SetPaletteRow
    ldx z:<setupCurObject
    inc a:SetupObject::params+2,x
    lda a:SetupObject::params+2,x
    and #$0003
    sta a:SetupObject::params+2,x
    rts

; 4 palette ids for row 6, one per cycle step.
DarkLichPart_Row6Ids:
    .byte $42, $43, $42, $43

; 4 palette ids for row 7.
DarkLichPart_Row7Ids:
    .byte $3F, $40, $41, $40

; 4 palette ids for row 13.
DarkLichPart_Row13Ids:
    .byte $3C, $3D, $3E, $3D

; 4 palette ids for row 13 during the death animation.
DarkLichPart_Row13AltIds:
    .byte $44, $45, $46, $45

; Mech Rider Init hook (record 7; three fights: type $60 spawnParam 0, $64 1, $72 2): z $20; the third
; clears extraStates (uses the default death states, not MechRider_DeathStart...).
MechRider_Init:
    .a16
    lda #$0020
    sta a:SetupObject::z,x
    lda a:SetupObject::spawnParam,x
    cmp #$0002
    bne @loc_C270C4
    stz a:BossObject::extraStates,x
@loc_C270C4:
    rts

; Mech Rider ChooseIdleList hook: targets the character in the nearest row (MechRider_TargetNearestRow);
; by side (target x left / right of self) and whether the target is 0-$1F above self in y:
; $EB6F / $EB73 (left) or $EB6D / $EB71 (right).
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
    sta z:<(setupScratch+2)
    lda a:Actor::xPos,y
    sta z:<setupScratch
    sec
    sbc a:SetupObject::mapX,x
    bpl @loc_C270F9
    lda a:SetupObject::mapY,x
    sec
    sbc z:<(setupScratch+2)
    sta z:<(setupScratch+4)
    bmi @loc_C270F5
    cmp #$0020
    bcs @loc_C270F5
    lda #.loword(ScriptedObj_Data_b+5918)
    rts
@loc_C270F5:
    lda #.loword(ScriptedObj_Data_b+5922)
    rts
@loc_C270F9:
    lda a:SetupObject::mapY,x
    sec
    sbc z:<(setupScratch+2)
    sta z:<(setupScratch+4)
    bmi @loc_C2710C
    cmp #$0020
    bcs @loc_C2710C
    lda #.loword(ScriptedObj_Data_b+5916)
    rts
@loc_C2710C:
    lda #.loword(ScriptedObj_Data_b+5920)
    rts

; Mech Rider ChooseAttack hook: targets the nearest row, Y = target actor (also in $0295), then by
; spawnParam (MechRider_AttackRoutines).
MechRider_ChooseAttack:
    jsr MechRider_TargetNearestRow
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tay
    sty z:<setupScratch
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    jmp (.loword(MechRider_AttackRoutines),x)

; Word table: attack routines for the first, second and third Mech Rider fight.
MechRider_AttackRoutines:
    .addr .loword(MechRider_ChooseAttackFirst)
    .addr .loword(MechRider_ChooseAttackSecond)
    .addr .loword(MechRider_ChooseAttackThird)

; First fight: target 0-$1F above: list DC:E4F9 (target to the right) or DC:E4FB; else with no buffs
; (Actor::buffs low byte) $EB99, otherwise DC:E4FD / DC:E4FF by side. Carry clear.
MechRider_ChooseAttackFirst:
    ldx z:<setupCurObject
    lda a:SetupObject::mapY,x
    sec
    sbc a:Actor::yPos,y
    bmi @loc_C27151
    .a16
    cmp #$0020
    bcs @loc_C27151
    lda a:SetupObject::mapX,x
    cmp a:Actor::xPos,y
    bcs @loc_C2714B
    lda f:ScriptedObj_ConstPool+1273
    clc
    rts
@loc_C2714B:
    lda f:ScriptedObj_ConstPool+1275
    clc
    rts
@loc_C27151:
    lda a:Actor::buffs,x
    and #$00FF
    bne @loc_C2715E
    lda #.loword(ScriptedObj_Data_b+5960)
    clc
    rts
@loc_C2715E:
    lda a:SetupObject::mapX,x
    cmp a:Actor::xPos,y
    bcs @loc_C2716C
    lda f:ScriptedObj_ConstPool+1277
    clc
    rts
@loc_C2716C:
    lda f:ScriptedObj_ConstPool+1279
    clc
    rts

; Second fight: target 0-$1F above: one of three lists by side (DC:E501 / DC:E507); else no buffs: $EB99;
; otherwise by side DC:E50D / DC:E511, choosing between two only at damage level >= 2. Carry clear.
MechRider_ChooseAttackSecond:
    ldx z:<setupCurObject
    lda a:SetupObject::mapY,x
    sec
    sbc a:Actor::yPos,y
    bmi @loc_C271A6
    .a16
    cmp #$0020
    bcs @loc_C271A6
    lda a:SetupObject::mapX,x
    cmp a:Actor::xPos,y
    bcs @loc_C27198
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1281,x
    clc
    rts
@loc_C27198:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1287,x
    clc
    rts
@loc_C271A6:
    lda a:Actor::buffs,x
    and #$00FF
    bne @loc_C271B3
    lda #.loword(ScriptedObj_Data_b+5960)
    clc
    rts
@loc_C271B3:
    lda a:SetupObject::mapX,x
    cmp a:Actor::xPos,y
    bcs @loc_C271D7
    jsr SetupObj_GetDamageLevel
    cmp #$0002
    bcc @loc_C271D1
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1293,x
    clc
    rts
@loc_C271D1:
    lda f:ScriptedObj_ConstPool+1293
    clc
    rts
@loc_C271D7:
    jsr SetupObj_GetDamageLevel
    cmp #$0002
    bcc @loc_C271ED
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1297,x
    clc
    rts
@loc_C271ED:
    lda f:ScriptedObj_ConstPool+1297
    clc
    rts

; Third fight: target 0-$1F above: one of two by side (DC:E515 / DC:E519); else without combatFlags bit 6
; $EB9B; no buffs $EB99; otherwise by side and damage level (< 2 / >= 2) DC:E51D / E51F, E521 / E523.
MechRider_ChooseAttackThird:
    ldx z:<setupCurObject
    lda a:SetupObject::mapY,x
    sec
    sbc a:Actor::yPos,y
    bmi @loc_C27227
    .a16
    cmp #$0020
    bcs @loc_C27227
    lda a:SetupObject::mapX,x
    cmp a:Actor::xPos,y
    bcs @loc_C27219
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1301,x
    clc
    rts
@loc_C27219:
    lda #$0001
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1305,x
    clc
    rts
@loc_C27227:
    lda a:Actor::combatFlags,x
    bit #$0040
    bne @loc_C27234
    lda #.loword(ScriptedObj_Data_b+5962)
    clc
    rts
@loc_C27234:
    lda a:Actor::buffs,x
    and #$00FF
    bne @loc_C27241
    lda #.loword(ScriptedObj_Data_b+5960)
    clc
    rts
@loc_C27241:
    lda a:SetupObject::mapX,x
    cmp a:Actor::xPos,y
    bcs @loc_C2725D
    jsr SetupObj_GetDamageLevel
    cmp #$0002
    bcc @loc_C27257
    lda f:ScriptedObj_ConstPool+1311
    clc
    rts
@loc_C27257:
    lda f:ScriptedObj_ConstPool+1309
    clc
    rts
@loc_C2725D:
    jsr SetupObj_GetDamageLevel
    cmp #$0002
    bcc @loc_C2726B
    lda f:ScriptedObj_ConstPool+1315
    clc
    rts
@loc_C2726B:
    lda f:ScriptedObj_ConstPool+1313
    clc
    rts

; Lone RTS; nothing references it.
sub_C27271:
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

; Death state 4 of the first two Mech Riders (extra state table EB63): waits until self has no effect;
; then state + 1, animation $10A, mirroring from mode (flags bit 6 = mode != 0, bits 7 and 10
; cleared), palette rows shifted down one byte, SetupObj_StartDeath. Carry clear.
MechRider_DeathStart:
    ldx z:<setupCurObject
    lda a:Actor::effectState,x
    .a16
    and #$00FF
    bne @loc_C272BF
    inc a:SetupObject::state,x
    lda #$010A
    jsr SetupObj_SetAnimation
    lda a:BossObject::mode,x
    bne @loc_C272A0
    lda a:SetupObject::flags,x
    and #$FB3F
    sta a:SetupObject::flags,x
    bra @loc_C272AC
@loc_C272A0:
    lda a:SetupObject::flags,x
    and #$FB3F
    ora #$0040
    sta a:SetupObject::flags,x
@loc_C272AC:
    sep #$20
    .a8
    lda a:SetupObject::paletteRows+1,x
    sta a:SetupObject::paletteRows,x
    stz a:SetupObject::paletteRows+1,x
    stz a:SetupObject::paletteRows+2,x
    rep #$20
    .a16
    jsr SetupObj_StartDeath
@loc_C272BF:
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
    bne @loc_C272DC
    lda #$07F8
    jsr SetupObj_TriggerEvent
    ldx z:<setupCurObject
    jsl Stub_Combat_KillMonster
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
@loc_C272DC:
    cmp #$0030
    bcs @loc_C272EE
    and #$0003
    bne @loc_C272E9
    jsr SetupObj_SpawnAtRandomOffset
@loc_C272E9:
    jsr SetupObj_CyclePaletteRows
    clc
    rts
@loc_C272EE:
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
    sta z:<setupScratch
    .a16
    lda #$07FF
    sta z:<(setupScratch+2)
    stz z:<(setupScratch+4)
    .i16
    ldy #$0000
@loc_C27312:
    tya
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::slotState,x
    and #$00FF
    cmp #$0001
    bne @loc_C2733D
    lda a:Actor::status,x
    bmi @loc_C2733D
    lda a:Actor::yPos,x
    sec
    sbc z:<setupScratch
    bpl @loc_C27335
    eor z:<setupAllOnes
    inc a
@loc_C27335:
    cmp z:<(setupScratch+2)
    bcs @loc_C2733D
    sta z:<(setupScratch+2)
    sty z:<(setupScratch+4)
@loc_C2733D:
    iny
    cpy #$0003
    bcc @loc_C27312
    ldx z:<setupCurObject
    lda z:<(setupScratch+4)
    sta a:BossObject::targetSlot,x
    rts

; Action move routine / end test: when the target is not 0-$1F above self, steps 2 pixels toward its y
; (SetupObj_StepWithSlide, ySpeed restored to 0) and returns carry clear; carry set when aligned.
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
    bmi @loc_C27365
    cmp #$0020
    bcc @loc_C27386
@loc_C27365:
    lda a:Actor::yPos,y
    sec
    sbc a:SetupObject::mapY,x
    bmi @loc_C27376
    lda #$0002
    sta a:SetupObject::ySpeed,x
    bra @loc_C2737C
@loc_C27376:
    lda #$FFFE
    sta a:SetupObject::ySpeed,x
@loc_C2737C:
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    stz a:SetupObject::ySpeed,x
    clc
    rts
@loc_C27386:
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
    bpl @loc_C2739E
    eor z:<setupAllOnes
    inc a
@loc_C2739E:
    cmp #$0040
    bcc @loc_C273A5
    clc
    rts
@loc_C273A5:
    sec
    rts

; Action move routine: SetupObj_StepWithSlide without speed.
MechRider_StepWithSlide:
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    rts

; Action call: starts the bob: setupWorkB = own y (centre), setupWorkA = 0 (angle).
MechRider_StartBob:
    lda a:SetupObject::mapY,x
    sta a:setupWorkB
    stz a:setupWorkA
    rts

; Action move routine: y moves toward centre + 32 * sin(angle) (ySpeed = the difference, step with
; slide); angle + $20 per frame.
MechRider_Bob:
    lda a:setupWorkA
    jsr Math_Sin
    sta z:<mathOperandA
    .a16
    lda #$0020
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    ldx z:<setupCurObject
    lda z:<(mathResult+1)
    clc
    adc a:setupWorkB
    sec
    sbc a:SetupObject::mapY,x
    sta a:SetupObject::ySpeed,x
    lda z:<setupZero
    jsr SetupObj_StepWithSlide
    lda a:setupWorkA
    clc
    adc #$0020
    sta a:setupWorkA
    rts

; Action call: spawns a MechRiderShot (flags $B801) at own position + (30, -40) with speed (4, -4) (x
; offset and speed negated when mirrored), the same target slot, params = self; palette row 15 = $58.
MechRider_SpawnShot:
    lda a:SetupObject::mapX,x
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sta z:<(setupScratch+2)
    lda a:BossObject::targetSlot,x
    sta z:<(setupScratch+8)
    stx z:<(setupScratch+10)
    .a16
    lda #$001E
    sta z:<(setupScratch+4)
    lda #$0004
    sta z:<(setupScratch+12)
    lda #$FFFC
    sta z:<(setupScratch+14)
    lda a:SetupObject::flags,x
    bit #$0040
    beq @loc_C2741C
    lda z:<(setupScratch+4)
    eor z:<setupAllOnes
    inc a
    sta z:<(setupScratch+4)
    lda z:<(setupScratch+12)
    eor z:<setupAllOnes
    inc a
    sta z:<(setupScratch+12)
@loc_C2741C:
    lda #$FFD8
    sta z:<(setupScratch+6)
    .i16
    ldy #$B801
    ldx #.loword(MechRiderShot_Update)
    jsr SetupObj_Allocate
    bcs @loc_C27453
    lda z:<setupScratch
    clc
    adc z:<(setupScratch+4)
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+2)
    clc
    adc z:<(setupScratch+6)
    sta a:SetupObject::mapY,x
    lda z:<(setupScratch+8)
    sta a:BossObject::targetSlot,x
    lda z:<(setupScratch+12)
    sta a:SetupObject::xSpeed,x
    lda z:<(setupScratch+14)
    sta a:SetupObject::ySpeed,x
    lda z:<(setupScratch+10)
    sta a:SetupObject::params,x
    jsr MechRider_SetShotPalette
@loc_C27453:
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

; MechRiderShot state 0: animation $104, slotState 1, action handler SetupObj_MoveAndTestMap; state + 1.
MechRiderShot_Start:
    ldx z:<setupCurObject
    inc a:SetupObject::state,x
    .a16
    lda #$0104
    jsr SetupObj_SetAnimation
    stz a:SetupObject::params+2,x
    lda #$0001
    sta a:Actor::slotState,x
    lda #.loword(SetupObj_MoveAndTestMap)
    sta a:SetupObject::actionHandler,x
    clc
    rts

; MechRiderShot state 1: accelerates toward the target (step 4, table DC:E545); animation and mirroring
; for the 8-way direction of its speed (DC:E525 / DC:E535); drawn at its map y; when
; SetupObj_TestShotDone says done: explosion animation $15C, unpacks entry $27 to RAM, state + 1,
; no action handler.
MechRiderShot_Home:
    ldx z:<setupCurObject
    lda a:SetupObject::linkedSlot,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    .a16
    lda #$0004
    sta z:<setupTemp
    lda #$DC00
    sta z:<(setupCallVector+1)
    lda #$E545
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
    lda f:ScriptedObj_ConstPool+1333,x
    sta z:<(setupScratch+2)
    lda f:ScriptedObj_ConstPool+1317,x
    ldx z:<setupCurObject
    jsr SetupObj_SetAnimation
    lda a:SetupObject::flags,x
    and #$FF3F
    ora z:<(setupScratch+2)
    sta a:SetupObject::flags,x
    lda a:SetupObject::mapY,x
    sta a:Actor::screenY,x
    jsr SetupObj_TestShotDone
    bcs @loc_C274D8
    rts
@loc_C274D8:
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
    bne @loc_C274F7
    sec
    rts
@loc_C274F7:
    clc
    rts

; Great Viper Init hook (record 10; Great Viper $69 spawnParam 0, Dragon Worm $7B 1): frame bank C7, path
; origin (setupWorkA / setupWorkB) = own position, sizeIndex 2, layerFlags 2, z 0; spawns the body
; chain: GreatViperSegment records (5 for the Dragon Worm, 6 for the Great Viper; flags $1801 for
; the first two, $3801 after), then two GreatViperTail records (spawnParam 0 / 1). Each piece gets
; params = the piece before it (the head for the first), params+2 = its lag (multiples of $CC) and
; params+4 = a size / spacing value (1, 2, 4, then 8).
GreatViper_Init:
    jsr SetupObj_SelectFrameBankC7
    lda a:SetupObject::mapX,x
    sta a:setupWorkA
    lda a:SetupObject::mapY,x
    sta a:setupWorkB
    .a16
    lda #$0002
    sta a:SetupObject::sizeIndex,x
    sta a:Actor::layerFlags,x
    stz a:SetupObject::z,x
    .i16
    ldy #$1801
    ldx #.loword(GreatViperSegment_Update)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:SetupObject::params,x
    lda #$0000
    sta a:SetupObject::params+2,x
    lda #$0001
    sta a:SetupObject::params+4,x
    stx z:<setupScratch
    ldy #$1801
    ldx #.loword(GreatViperSegment_Update)
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::params,x
    lda #$00CC
    sta a:SetupObject::params+2,x
    lda #$0002
    sta a:SetupObject::params+4,x
    stx z:<setupScratch
    ldy #$3801
    ldx #.loword(GreatViperSegment_Update)
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::params,x
    lda #$0198
    sta a:SetupObject::params+2,x
    lda #$0004
    sta a:SetupObject::params+4,x
    stx z:<setupScratch
    ldy #$3801
    ldx #.loword(GreatViperSegment_Update)
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::params,x
    lda #$0264
    sta a:SetupObject::params+2,x
    lda #$0008
    sta a:SetupObject::params+4,x
    stx z:<setupScratch
    ldy #$3801
    ldx #.loword(GreatViperSegment_Update)
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::params,x
    lda #$0330
    sta a:SetupObject::params+2,x
    lda #$0008
    sta a:SetupObject::params+4,x
    stx z:<setupScratch
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    bne @loc_C275C3
    ldy #$3801
    ldx #.loword(GreatViperSegment_Update)
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::params,x
    lda #$03FC
    sta a:SetupObject::params+2,x
    lda #$0008
    sta a:SetupObject::params+4,x
    stx z:<setupScratch
@loc_C275C3:
    ldy #$3801
    ldx #.loword(GreatViperTail_Update)
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::params,x
    lda #$04C8
    sta a:SetupObject::params+2,x
    lda #$0008
    sta a:SetupObject::params+4,x
    stz a:SetupObject::spawnParam,x
    stx z:<setupScratch
    ldy #$3801
    ldx #.loword(GreatViperTail_Update)
    jsr SetupObj_Allocate
    lda z:<setupScratch
    sta a:SetupObject::params,x
    lda #$0594
    sta a:SetupObject::params+2,x
    lda #$0008
    sta a:SetupObject::params+4,x
    lda #$0001
    sta a:SetupObject::spawnParam,x
    stx z:<setupScratch
    rts

; Great Viper ChooseIdleList hook: one time in four the list for the current targetDir (DC:E56F); else
; targets the nearest character, takes its quadrant (mathQuadrant), and when that is opposite to
; the current direction turns by one quadrant either way at random; list for the new targetDir
; from DC:E567. Carry clear.
GreatViper_ChooseIdleList:
    .a16
    lda #$0003
    jsr SetupRng_Range
    bne @loc_C27619
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1391,x
    rts
@loc_C27619:
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    lda z:<mathQuadrant
    sta z:<setupScratch
    ldx z:<setupCurObject
    sec
    sbc a:BossObject::targetDir,x
    bpl @loc_C27633
    eor z:<setupAllOnes
    inc a
@loc_C27633:
    cmp #$0002
    bne @loc_C27652
    lda #$0001
    jsr SetupRng_Range
    bne @loc_C2764A
    lda z:<setupScratch
    inc a
    and #$0003
    sta z:<setupScratch
    bra @loc_C27652
@loc_C2764A:
    lda z:<setupScratch
    dec a
    and #$0003
    sta z:<setupScratch
@loc_C27652:
    lda z:<setupScratch
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1383,x
    clc
    rts

; Great Viper ChooseAttack hook: targets the nearest character, targetDir = its quadrant. Great Viper:
; closer than 3 tiles DC:E585[dir]; 6 tiles or more one time in eight $ED63; else DC:E577[dir].
; Dragon Worm: closer than 3 tiles DC:E58D[dir], else one of three at DC:E57F. Carry clear.
GreatViper_ChooseAttack:
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection4ToTarget
    lda z:<mathQuadrant
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    lda a:SetupObject::spawnParam,x
    bne @loc_C276AD
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    .a16
    cmp #$0003
    bcs @loc_C2768E
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1413,x
    clc
    rts
@loc_C2768E:
    cmp #$0006
    bcc @loc_C276A0
    lda #$0007
    jsr SetupRng_Range
    bne @loc_C276A0
    lda #.loword(ScriptedObj_Data_b+6418)
    clc
    rts
@loc_C276A0:
    ldx z:<setupCurObject
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1399,x
    clc
    rts
@loc_C276AD:
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    cmp #$0003
    bcs @loc_C276C3
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1421,x
    clc
    rts
@loc_C276C3:
    lda #$0002
    jsr SetupRng_Range
    asl a
    tax
    lda f:ScriptedObj_ConstPool+1407,x
    clc
    rts

; Great Viper ChooseHitList hook: GreatViper_HitLists[targetDir].
GreatViper_ChooseHitList:
    lda a:BossObject::targetDir,x
    asl a
    tax
    lda f:GreatViper_HitLists,x
    rts

; 4 words: action-list addresses (bank DC) of the hit list per quadrant.
GreatViper_HitLists:
    .word $ED25, $ED27, $ED2B, $ED29

; Swallow step: when the target has no effect and no displayFlags puts it into reaction $24, hidden
; (displayFlags bit 7), status bit 0, flinchTimer $20.
GreatViper_SwallowTarget:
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
    bne @loc_C27713
    lda a:Actor::displayFlags,y
    bne @loc_C27713
    lda #$24
    sta a:Actor::reaction,y
    lda #$80
    ora a:Actor::displayFlags,y
    sta a:Actor::displayFlags,y
    lda #$01
    ora a:Actor::status,y
    sta a:Actor::status,y
    lda #$20
    sta a:Actor::flinchTimer,y
@loc_C27713:
    rep #$20
    .a16
    rts

; Action move routine: moves the path origin by the speeds, advances the wave angle (mode + $20) and
; sets x = origin x + 8 * sin, y = origin y + 8 * sin (a diagonal weave).
GreatViper_MoveWeaving:
    jsr GreatViper_MovePathOrigin
    lda a:BossObject::mode,x
    clc
    .a16
    adc #$0020
    sta a:BossObject::mode,x
    jsr GreatViper_SetXFromPath
    jsr GreatViper_SetYFromPath
    rts

; The same weave mirrored in y (y = origin y - 8 * sin).
GreatViper_MoveWeavingMirrored:
    jsr GreatViper_MovePathOrigin
    lda a:BossObject::mode,x
    clc
    .a16
    adc #$0020
    sta a:BossObject::mode,x
    jsr GreatViper_SetXFromPath
    jsr GreatViper_SetYFromPathMirrored
    rts

; Path origin (setupWorkA / setupWorkB) += xSpeed / ySpeed.
GreatViper_MovePathOrigin:
    lda a:setupWorkA
    clc
    adc a:SetupObject::xSpeed,x
    sta a:setupWorkA
    lda a:setupWorkB
    clc
    adc a:SetupObject::ySpeed,x
    sta a:setupWorkB
    rts

; mapX = setupWorkA + 8 * sin(mode) (8.8 product, Math_MultiplySigned16).
GreatViper_SetXFromPath:
    lda a:BossObject::mode,x
    jsr Math_Sin
    sta z:<mathOperandA
    .a16
    lda #$0008
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    ldx z:<setupCurObject
    lda z:<(mathResult+1)
    clc
    adc a:setupWorkA
    sta a:SetupObject::mapX,x
    rts

; mapY = setupWorkB + 8 * sin(mode).
GreatViper_SetYFromPath:
    lda a:BossObject::mode,x
    jsr Math_Sin
    sta z:<mathOperandA
    .a16
    lda #$0008
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    ldx z:<setupCurObject
    lda a:setupWorkB
    clc
    adc z:<(mathResult+1)
    sta a:SetupObject::mapY,x
    rts

; mapY = setupWorkB - 8 * sin(mode).
GreatViper_SetYFromPathMirrored:
    lda a:BossObject::mode,x
    jsr Math_Sin
    sta z:<mathOperandA
    .a16
    lda #$0008
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    ldx z:<setupCurObject
    lda a:setupWorkB
    sec
    sbc z:<(mathResult+1)
    sta a:SetupObject::mapY,x
    rts

; Handler of a Great Viper body segment: dispatches state (GreatViperSegment_States).
GreatViperSegment_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(GreatViperSegment_States),x)

; States of GreatViperSegment_Update: GreatViperSegment_Start, then routines in object_4 (C2:7802...).
GreatViperSegment_States:
    .addr .loword(GreatViperSegment_Start)
    .addr .loword(GreatViperSegment_Follow)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_WaitBurstEnd)

; Handler of the last two Great Viper pieces: dispatches state (GreatViperTail_States).
GreatViperTail_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(GreatViperTail_States),x)

; States of GreatViperTail_Update: GreatViperSegment_Start, then routines in object_4.
GreatViperTail_States:
    .addr .loword(GreatViperTail_Start)
    .addr .loword(GreatViperTail_Follow)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_StartBurst)
    .addr .loword(GreatViperSegment_WaitBurstEnd)

; Segment state 0: frame bank C7, at the position of the piece before it, animation $13C, slotState 1,
; state + 1, action handler C2:7938 (object_4). Carry clear.
GreatViperSegment_Start:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    ldy a:SetupObject::params,x
    lda a:SetupObject::mapX,y
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    sta a:SetupObject::mapY,x
    .a16
    lda #$013C
    jsr SetupObj_SetAnimation
    lda #$0001
    sta a:Actor::slotState,x
    inc a:SetupObject::state,x
    lda #.loword(GreatViperSegment_FollowPath)
    sta a:SetupObject::actionHandler,x
    clc
    rts
