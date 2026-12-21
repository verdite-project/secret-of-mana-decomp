; bosses/lime_slime.s
; C2:8455-C2:8AFC
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export LimeSlime_Update

; Handler of the slime (set-up types $6A Lime Slime, $7C Dread Slime = spawnParam 0 / 1): refills its
; MP ($63 / $63) every frame, then LimeSlime_States[state].
LimeSlime_Update:
    .a16
    lda #$6363
    sta a:Actor::mp,x
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(LimeSlime_States),x)

; States: 0 start, 1 creep, 2 attack, 3 hit pause, 4 check defeated, 5 explosions, 6 fade.
LimeSlime_States:
    .addr .loword(LimeSlime_Start)
    .addr .loword(LimeSlime_Creep)
    .addr .loword(LimeSlime_Attack)
    .addr .loword(LimeSlime_HitPause)
    .addr .loword(LimeSlime_CheckDefeated)
    .addr .loword(SetupObj_DeathExplosions)
    .addr .loword(SetupObj_DeathFade)

; State 0: counterSpell = $FF, sprite script $10B, drawFlags = 8, sizeIndex 8, thinkDelay
; (frameCounter 0), clears element and blobsThrown, centerYOffset -12, height 12,
; setupAnimCommandActor = -1; allocates the Mode 7 body (LimeSlimeBody_Update, slime = self) 16 pixels
; above, sizes it (LimeSlime_UpdateSize), and allocates LimeSlimeFlash_Update and a
; DialogueAnchor_Update record; runs on into LimeSlime_Creep.
LimeSlime_Start:
    ldx z:<setupCurObject
    sep #$20
    .a8
    lda #$FF
    sta a:LimeSlime::counterSpell,x
    rep #$20
    .a16
    inc a:SetupObject::state,x
    lda #$010B
    jsr SetupObj_SetAnimation
    lda #SETUPOBJ_DRAW_LOW_PRIORITY
    sta a:SetupObject::drawFlags,x
    lda #$0008
    sta a:SetupObject::sizeIndex,x
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::frameCounter,x
    stz a:LimeSlime::element,x
    stz a:LimeSlime::blobsThrown,x
    lda #$FFF4
    sta a:SetupObject::centerYOffset,x
    eor z:<setupAllOnes
    inc a
    sta a:Actor::height,x
    lda z:<setupAllOnes
    sta a:setupAnimCommandActor
    lda a:SetupObject::mapX,x
    sta z:<spawnX
    lda a:SetupObject::mapY,x
    sec
    sbc #$0010
    sta z:<spawnY
    lda a:SetupObject::spawnParam,x
    sta z:<bodySpawnParam
    txa
    sta z:<bodySlime
    .i16
    ldx #.loword(LimeSlimeBody_Update)
    ldy #SETUPOBJ_MODE7|SETUPOBJ_BG_FRAME|SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT|$101
    jsr SetupObj_Allocate
    lda z:<spawnX
    sta a:SetupObject::mapX,x
    lda z:<spawnY
    sta a:SetupObject::mapY,x
    lda z:<bodySpawnParam
    sta a:SetupObject::spawnParam,x
    lda z:<bodySlime
    sta a:LimeSlimeBody::slime,x
    txa
    ldx z:<setupCurObject
    sta a:LimeSlime::body,x
    jsr LimeSlime_UpdateSize
    ldx #.loword(LimeSlimeFlash_Update)
    ldy #SETUPOBJ_FIXED_SCREEN_Y|SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|SETUPOBJ_CELL_TILES|$1
    jsr SetupObj_Allocate
    ldx #.loword(DialogueAnchor_Update)
    ldy #SETUPOBJ_FIXED_SCREEN_Y|SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT|$200
    jsr SetupObj_Allocate

; State 1: a hit goes to state 3; at thinkDelay state 2; Lime Slime changes its element after a blob was
; thrown (LimeSlime_ChangeElement); then steps toward the farthest character.
LimeSlime_Creep:
    ldx z:<setupCurObject
    jsr LimeSlime_TestHit
    bcs @move
    lda a:SetupObject::frameCounter,x
    cmp a:BossObject::thinkDelay,x
    bcc @notThinking
    inc a:SetupObject::state,x
    clc
    rts
@notThinking:
    lda a:SetupObject::spawnParam,x
    bne @move
    lda a:LimeSlime::blobsThrown,x
    .a16
    cmp #$0001
    bcc @move
    stz a:LimeSlime::blobsThrown,x
    jsr LimeSlime_ChangeElement
@move:
    jsr LimeSlime_MoveTowardTarget
    clc
    rts

; Picks a new element 0-3 (SetupRng_Range 3; nothing when it equals the current one): Actor
; absorbFlags / baseElements word from LimeSlime_Elements, paletteRowIds+7 and colour row 13 = palette
; $5B + element (with a 16-step fade task), sound $86. stateTimer = 0 first. X is not loaded for
; Setup_PlaySfx: its operand word is what SetupObj_SpawnPaletteTask left in X (the task record).
LimeSlime_ChangeElement:
    stz a:SetupObject::stateTimer,x
    .a16
    lda #$0003
    jsr SetupRng_Range
    ldx z:<setupCurObject
    cmp a:LimeSlime::element,x
    beq @done
    sta a:LimeSlime::element,x
    asl a
    tax
    lda f:LimeSlime_Elements,x
    ldx z:<setupCurObject
    sta a:Actor::absorbFlags,x
    lda a:LimeSlime::element,x
    clc
    adc #$005B
    .i16
    ldx #$0007
    sep #$20
    .a8
    sta a:paletteRowIds,x
    rep #$20
    .a16
    txy
    tax
    lda #$0010
    jsr SetupObj_SpawnPaletteTask
    lda #$0086
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
    lda a:LimeSlime::element,x
    clc
    adc #$005B
    ldx #$000D
    jsr Setup_SetPaletteRow
@done:
    rts

; Elements by LimeSlime::element: word stored at Actor::absorbFlags (absorbFlags, baseElements).
LimeSlime_Elements:
    .word $0110, $0010, $0810, $0410

; On a hit (SetupObj_TakeHitReaction after SetupObj_TakeEntityOffsetHigh): state 3, hitFlag = $FFFF, stateTimer 0. Carry set then.
LimeSlime_TestHit:
    jsr SetupObj_TakeEntityOffsetHigh
    jsr SetupObj_TakeHitReaction
    bcc @done
    ldx z:<setupCurObject
    .a16
    lda #LIMESLIME_HIT_PAUSE
    sta a:SetupObject::state,x
    lda z:<setupAllOnes
    sta a:LimeSlime::hitFlag,x
    stz a:SetupObject::stateTimer,x
    sec
@done:
    rts

; targetSlot = farthest character, direction 0-7 to it, mapX / mapY += LimeSlime_StepOffsets[dir].
LimeSlime_MoveTowardTarget:
    jsr SetupObj_FindFarthestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    asl a
    asl a
    tax
    lda f:LimeSlime_StepOffsets,x
    sta z:<moveStepX
    lda f:LimeSlime_StepOffsets+2,x
    sta z:<moveStepY
    ldx z:<setupCurObject
    lda z:<moveStepX
    clc
    adc a:SetupObject::mapX,x
    sta a:SetupObject::mapX,x
    lda z:<moveStepY
    clc
    adc a:SetupObject::mapY,x
    sta a:SetupObject::mapY,x
    rts

; Step per direction 0-7: x, y words (read as two interleaved word columns at +0 and +2).
LimeSlime_StepOffsets:
    .word $0001, $0000
    .word $0001, $0001
    .word $0000, $0001
    .word $FFFF, $0001
    .word $FFFF, $0000
    .word $FFFF, $FFFF
    .word $0000, $FFFF
    .word $0001, $FFFF

; State 2: new thinkDelay, targetSlot = farthest. Lime Slime: 1 in 4 casts one of LimeSlime_LimeSpells,
; else throws a blob (blobsThrown + 1). Dread Slime: casts back counterSpell if it is set
; (LimeSlime_TakeCounterSpell), else 50% one of LimeSlime_DreadSpells. Back to state 1.
LimeSlime_Attack:
    ldx z:<setupCurObject
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::frameCounter,x
    jsr SetupObj_FindFarthestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    lda a:SetupObject::spawnParam,x
    bne @dreadSlime
    .a16
    lda #$0003
    jsr SetupRng_Range
    bne @throwBlob
    jsr LimeSlime_CastRandomSpell
    ldx z:<setupCurObject
    dec a:SetupObject::state,x
    clc
    rts
@throwBlob:
    jsr LimeSlime_ThrowBlob
    ldx z:<setupCurObject
    inc a:LimeSlime::blobsThrown,x
    dec a:SetupObject::state,x
    clc
    rts
@dreadSlime:
    jsr LimeSlime_TakeCounterSpell
    bcs @noCounterSpell
    and #$00FF
    ora #$0000
    jsr SetupObj_SetSpellTargets
    jsl Stub_Spell_BeginCast
    and #$00FF
    bne @done
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
    bra @done
@noCounterSpell:
    lda #$0001
    jsr SetupRng_Range
    bne @done
    lda #$0003
    jsr SetupRng_Range
    tax
    lda f:LimeSlime_DreadSpells,x
    and #$00FF
    ora #$0000
    ldx z:<setupCurObject
    jsr SetupObj_SetSpellTargets
    jsl Stub_Spell_BeginCast
    and #$00FF
    bne @done
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@done:
    ldx z:<setupCurObject
    dec a:SetupObject::state,x
    clc
    rts

; If counterSpell is one of the 10 ids of LimeSlime_CounterSpells: sets it to $FF and
; returns it in A with carry clear; else carry set. M = X = 8 inside (X = 16 on return).
LimeSlime_TakeCounterSpell:
    lda a:LimeSlime::counterSpell,x
    sep #$30
    .a8
    .i8
    sta z:<counterSpellId
    ldx #$00
@nextId:
    lda f:LimeSlime_CounterSpells,x
    cmp z:<counterSpellId
    beq @found
    inx
    cpx #$0A
    bcc @nextId
    rep #$30
    .a16
    .i16
    ldx z:<setupCurObject
    sec
    rts
@found:
    rep #$10
    ldx z:<setupCurObject
    .a8
    lda #$FF
    sta a:LimeSlime::counterSpell,x
    lda z:<counterSpellId
    rep #$20
    .a16
    clc
    rts

; Spell ids the Dread Slime casts back (LimeSlime_TakeCounterSpell).
LimeSlime_CounterSpells:
    .byte $01, $00, $06, $08, $0D, $0C, $13, $12, $1F, $28

LimeSlime_DreadSpells:
    .byte $07, $07, $07, $07

; Casts a random one of LimeSlime_LimeSpells (7 bytes, random 0-6) at the target.
LimeSlime_CastRandomSpell:
    .a16
    lda #$0006
    jsr SetupRng_Range
    tax
    lda f:LimeSlime_LimeSpells,x
    and #$00FF
    ora #$0000
    ldx z:<setupCurObject
    jsr SetupObj_SetSpellTargets
    jsl Stub_Spell_BeginCast
    and #$00FF
    bne @done
    lda z:<setupCurObject
    and #$1FFF
    tax
    jsl Stub_Spell_CastFar
@done:
    rts

LimeSlime_LimeSpells:
    .byte $24, $24, $24, $25, $25, $25, $26

; Throws a blob: clears struckMask, attack LimeSlime_BlobAttacks[element] (Stub_Stats_LoadAttackRecord),
; allocates LimeSlimeBlob_Update at self (targetSlot, slime = self, target record), gravity on.
LimeSlime_ThrowBlob:
    ldx z:<setupCurObject
    sep #$20
    .a8
    stz a:Actor::struckMask,x
    rep #$20
    .a16
    lda a:LimeSlime::element,x
    tax
    lda f:LimeSlime_BlobAttacks,x
    and #$00FF
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sta z:<spawnX
    lda a:SetupObject::mapY,x
    sta z:<spawnY
    lda a:BossObject::targetSlot,x
    sta z:<blobTargetSlot
    xba
    asl a
    clc
    adc #$E000
    sta z:<blobTarget
    .i16
    ldx #.loword(LimeSlimeBlob_Update)
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT|SETUPOBJ_CELL_TILES|$201
    jsr SetupObj_Allocate
    lda z:<spawnX
    sta a:SetupObject::mapX,x
    lda z:<spawnY
    sta a:SetupObject::mapY,x
    lda z:<blobTargetSlot
    sta a:BossObject::targetSlot,x
    lda z:<setupCurObject
    sta a:LimeSlimeBlob::slime,x
    lda z:<blobTarget
    sta a:LimeSlimeBlob::target,x
    lda #SETUPOBJ_DRAW_GRAVITY
    sta a:SetupObject::drawFlags,x
    stz a:SetupObject::xSpeed,x
    stz a:SetupObject::ySpeed,x
    rts

LimeSlime_BlobAttacks:
    .byte $53, $54, $55, $56

; State 3: after 12 frames state 4 if dead (SetupObj_TestDead), else state 1, hitFlag 0, new size.
LimeSlime_HitPause:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$000C
    bcc @done
    jsr SetupObj_TestDead
    bcc @alive
    inc a:SetupObject::state,x
    clc
    rts
@alive:
    lda #LIMESLIME_CREEP
    sta a:SetupObject::state,x
    stz a:LimeSlime::hitFlag,x
    jsr LimeSlime_UpdateSize
@done:
    clc
    rts

; LimeSlime_SizeRoutines[spawnParam]: sets the body's targetScale and self's sizeIndex from the HP.
LimeSlime_UpdateSize:
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    jmp (.loword(LimeSlime_SizeRoutines),x)

LimeSlime_SizeRoutines:
    .addr .loword(LimeSlime_GrowWithDamage)
    .addr .loword(LimeSlime_ShrinkWithDamage)

; Lime Slime grows as it loses HP: ratio = (hpMax - hp) * 256 / hpMax; targetScale = ratio + $80,
; sizeIndex = 8 + min(4, ratio * 4 / 256).
LimeSlime_GrowWithDamage:
    ldx z:<setupCurObject
    stz z:<mathOperandA
    stz z:<(mathOperandA+2)
    stz z:<(mathOperandB+2)
    lda a:Actor::hpMax,x
    sta z:<mathOperandB
    sec
    sbc a:Actor::hp,x
    sta z:<(mathOperandA+1)
    jsr Math_Divide32
    lda z:<mathResult
    clc
    .a16
    adc #$0080
    sta z:<slimeScale
    ldx z:<setupCurObject
    lda a:LimeSlime::body,x
    tax
    lda z:<slimeScale
    sta a:LimeSlimeBody::targetScale,x
    lda #$0004
    sta z:<mathOperandA
    lda z:<mathResult
    sta z:<mathOperandB
    jsr Math_Multiply16
    lda z:<(mathResult+1)
    cmp #$0004
    bcc @setSize
    lda #$0004
@setSize:
    ldx z:<setupCurObject
    clc
    adc #$0008
    sta a:SetupObject::sizeIndex,x
    rts

; Dread Slime shrinks as it loses HP: ratio = hp * 256 / hpMax; targetScale = ratio * $CC / 256 + $33,
; sizeIndex = 12 + min(4, targetScale * 4 / 256).
LimeSlime_ShrinkWithDamage:
    ldx z:<setupCurObject
    stz z:<mathOperandA
    stz z:<(mathOperandA+2)
    stz z:<(mathOperandB+2)
    lda a:Actor::hp,x
    sta z:<(mathOperandA+1)
    lda a:Actor::hpMax,x
    sta z:<mathOperandB
    jsr Math_Divide32
    lda z:<mathResult
    sta z:<slimeScale
    sta z:<mathOperandA
    .a16
    lda #$00CC
    sta z:<mathOperandB
    jsr Math_Multiply16
    lda z:<(mathResult+1)
    clc
    adc #$0033
    sta z:<slimeScale
    ldx z:<setupCurObject
    lda a:LimeSlime::body,x
    tax
    lda z:<slimeScale
    sta a:LimeSlimeBody::targetScale,x
    lda #$0004
    sta z:<mathOperandA
    lda z:<slimeScale
    sta z:<mathOperandB
    jsr Math_Multiply16
    lda z:<(mathResult+1)
    cmp #$0004
    bcc @setSize
    lda #$0004
@setSize:
    ldx z:<setupCurObject
    clc
    adc #$000C
    sta a:SetupObject::sizeIndex,x
    rts

; State 4: once no effect runs on self, state + 1 and SetupObj_StartDeath.
LimeSlime_CheckDefeated:
    ldx z:<setupCurObject
    lda a:Actor::effectState,x
    .a16
    and #$00FF
    bne @done
    inc a:SetupObject::state,x
    jsr SetupObj_StartDeath
@done:
    clc
    rts

; Not referenced (not in LimeSlime_States; like ManaBeast_DeathBurst, but ending at frame $30 with only
; state + 1): explosions every 4 frames and palette cycling up to frame $30, the monster's death at
; frame $18, then no shadow, state + 1, stateTimer 0 and animation command $8A00.
LimeSlime_DeathBurstUnused:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bne @checkExplosions
    jsl Stub_Combat_KillMonster
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
@checkExplosions:
    cmp #$0030
    bcs @finished
    and #$0003
    bne @cycle
    jsr SetupObj_SpawnAtRandomWithPalette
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

; Not referenced (copy of ManaBeast_TriggerDefeatEvent): unless bit 7 of a controllerCharMask byte or
; dialogueRequests bit 5 is set (then carry clear, wait), triggers defeatEvent (if any) and frees the
; record (carry set).
LimeSlime_TriggerDefeatEventUnused:
    lda a:controllerCharMask
    ora a:controllerCharMask+1
    ora a:controllerCharMask+2
    .a16
    bit #$0080
    bne @wait
    lda a:dialogueRequests
    bit #DIALOGUE_REQ_WINDOW
    bne @wait
    ldx z:<setupCurObject
    lda a:SetupObject::defeatEvent,x
    beq @free
    jsr SetupObj_TriggerEvent
@free:
    sec
    rts
@wait:
    clc
    rts

; Handler of the slime's Mode 7 body: LimeSlimeBody_States[state].
LimeSlimeBody_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(LimeSlimeBody_States),x)

LimeSlimeBody_States:
    .addr .loword(LimeSlimeBody_Start)
    .addr .loword(LimeSlimeBody_Follow)
    .addr .loword(LimeSlimeBody_Free)

; State 0: slotState 1, state 1, sprite script $10F, wobbleAngle and rotation 0, scale = targetScale,
; Mode 7 centre ($30, $20) in setupMode7Matrix (written twice), M7SEL = $C0; runs on into
; LimeSlimeBody_Follow.
LimeSlimeBody_Start:
    ldx z:<setupCurObject
    .a16
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    inc a:SetupObject::state,x
    lda #$010F
    jsr SetupObj_SetAnimation
    stz a:LimeSlimeBody::wobbleAngle,x
    stz a:LimeSlimeBody::rotation,x
    lda a:LimeSlimeBody::targetScale,x
    sta a:LimeSlimeBody::scale,x
    lda #$0030
    sta a:setupMode7Matrix+8
    lda #$0020
    sta a:setupMode7Matrix+10
    lda #$0030
    sta a:setupMode7Matrix+8
    lda #$0020
    sta a:setupMode7Matrix+10
    sep #$20
    .a8
    lda #M7SEL_OUTSIDE_TILE0
    sta f:M7SEL
    rep #$20
    .a16

; State 1: stands 16 above the slime, steps the scale, writes the Mode 7 matrix (scale + wobble, angle
; rotation) to setupMode7Matrix; when the slime reaches state 6 goes to state 2 with script $17B.
LimeSlimeBody_Follow:
    ldx z:<setupCurObject
    ldy a:LimeSlimeBody::slime,x
    lda a:SetupObject::mapX,y
    sta a:SetupObject::mapX,x
    lda a:SetupObject::mapY,y
    sec
    .a16
    sbc #$0010
    sta a:SetupObject::mapY,x
    jsr LimeSlimeBody_StepScale
    ldx z:<setupCurObject
    lda a:LimeSlimeBody::wobbleAngle,x
    jsr Math_Sin
    sta z:<mathOperandA
    ldx z:<setupCurObject
    ldy a:LimeSlimeBody::slime,x
    lda a:LimeSlime::hitFlag,y
    bne @hitWobble
    lda a:LimeSlimeBody::wobbleAngle,x
    clc
    adc #$0040
    sta a:LimeSlimeBody::wobbleAngle,x
    lda #$001E
    bra @applyWobble
@hitWobble:
    lda a:LimeSlimeBody::wobbleAngle,x
    clc
    adc #$0100
    sta a:LimeSlimeBody::wobbleAngle,x
    lda #$000F
@applyWobble:
    sta z:<mathOperandB
    jsr Math_DivideSigned16
    ldx z:<setupCurObject
    lda z:<mathResult
    clc
    adc a:LimeSlimeBody::scale,x
    sta z:<matrixScale
    ldx z:<setupCurObject
    lda a:LimeSlimeBody::rotation,x
    jsr Math_Sin
    sta z:<matrixSin
    ldx z:<setupCurObject
    lda a:LimeSlimeBody::rotation,x
    jsr Math_Cos
    sta z:<matrixCos
    lda z:<matrixCos
    sta z:<mathOperandA
    lda z:<matrixScale
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<matrixA
    lda z:<matrixSin
    sta z:<mathOperandA
    lda z:<matrixScale
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<matrixB
    lda z:<matrixSin
    eor z:<setupAllOnes
    inc a
    sta z:<mathOperandA
    lda z:<matrixScale
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sta z:<matrixC
    lda z:<matrixA
    sta a:setupMode7Matrix
    lda z:<matrixB
    sta a:setupMode7Matrix+2
    lda z:<matrixC
    sta a:setupMode7Matrix+4
    lda z:<matrixA
    sta a:setupMode7Matrix+6
    ldx z:<setupCurObject
    ldy a:LimeSlimeBody::slime,x
    lda a:SetupObject::state,y
    cmp #LIMESLIME_DEATH_FADE
    bne @done
    inc a:SetupObject::state,x
    lda #$017B
    jsr SetupObj_SetAnimation
@done:
    clc
    rts

; State 2: frees the record.
LimeSlimeBody_Free:
    sec
    rts

; LimeSlimeBody_ScaleSteppers[spawnParam]: steps scale by 1 toward targetScale.
LimeSlimeBody_StepScale:
    lda a:SetupObject::spawnParam,x
    asl a
    tax
    jmp (.loword(LimeSlimeBody_ScaleSteppers),x)

LimeSlimeBody_ScaleSteppers:
    .addr .loword(LimeSlimeBody_GrowStep)
    .addr .loword(LimeSlimeBody_ShrinkStep)

; Lime Slime: scale + 1 up to targetScale.
LimeSlimeBody_GrowStep:
    ldx z:<setupCurObject
    lda a:LimeSlimeBody::scale,x
    cmp a:LimeSlimeBody::targetScale,x
    bcs @reached
    inc a:LimeSlimeBody::scale,x
    rts
@reached:
    lda a:LimeSlimeBody::targetScale,x
    sta a:LimeSlimeBody::scale,x
    rts

; Dread Slime: scale - 1 down to targetScale.
LimeSlimeBody_ShrinkStep:
    ldx z:<setupCurObject
    lda a:LimeSlimeBody::scale,x
    cmp a:LimeSlimeBody::targetScale,x
    beq @reached
    bcc @reached
    dec a:LimeSlimeBody::scale,x
    rts
@reached:
    lda a:LimeSlimeBody::targetScale,x
    sta a:LimeSlimeBody::scale,x
    rts

; Handler of a slime blob (LimeSlime_ThrowBlob): LimeSlimeBlob_States[state].
LimeSlimeBlob_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(LimeSlimeBlob_States),x)

LimeSlimeBlob_States:
    .addr .loword(LimeSlimeBlob_Start)
    .addr .loword(LimeSlimeBlob_Launch)
    .addr .loword(LimeSlimeBlob_Fly)
    .addr .loword(LimeSlimeBlob_Land)

; State 0: slotState 1, state 1, sprite script $10C; runs on into LimeSlimeBlob_Launch.
LimeSlimeBlob_Start:
    ldx z:<setupCurObject
    .a16
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    inc a:SetupObject::state,x
    lda #$010C
    jsr SetupObj_SetAnimation

; State 1: when the animation ends: state 2, script $10D, z $10, zSpeed $1E, actionHandler =
; SetupObj_MoveAndTestMap (gravity is on).
LimeSlimeBlob_Launch:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @done
    inc a:SetupObject::state,x
    .a16
    lda #$010D
    jsr SetupObj_SetAnimation
    lda #$0010
    sta a:SetupObject::z,x
    lda #$001E
    sta a:SetupObject::zSpeed,x
    sta a:LimeSlimeBlob::lastZSpeed,x
    lda #.loword(SetupObj_MoveAndTestMap)
    sta a:SetupObject::actionHandler,x
@done:
    clc
    rts

; State 2: at the top of the jump (zSpeed turned negative) jumps to the target's x, y; on landing
; (z 0) state 3, script $10E, stops.
LimeSlimeBlob_Fly:
    ldx z:<setupCurObject
    lda a:SetupObject::zSpeed,x
    bpl @checkLanded
    lda a:LimeSlimeBlob::lastZSpeed,x
    bmi @checkLanded
    ldy a:LimeSlimeBlob::target,x
    lda a:Actor::xPos,y
    sta a:SetupObject::mapX,x
    lda a:Actor::yPos,y
    sta a:SetupObject::mapY,x
@checkLanded:
    lda a:SetupObject::zSpeed,x
    sta a:LimeSlimeBlob::lastZSpeed,x
    lda a:SetupObject::z,x
    bne @done
    inc a:SetupObject::state,x
    .a16
    lda #$010E
    jsr SetupObj_SetAnimation
    stz a:SetupObject::z,x
    stz a:SetupObject::actionHandler,x
    stz a:LimeSlimeBlob::lastZSpeed,x
@done:
    clc
    rts

; State 3: until it has hit (SetupObj_TestShotDone, then lastZSpeed = $FFFF); frees self when the
; animation ends.
LimeSlimeBlob_Land:
    ldx z:<setupCurObject
    lda a:LimeSlimeBlob::lastZSpeed,x
    bne @checkAnim
    jsr SetupObj_TestShotDone
    bcc @checkAnim
    ldx z:<setupCurObject
    lda z:<setupAllOnes
    sta a:LimeSlimeBlob::lastZSpeed,x
@checkAnim:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @waiting
    sec
    rts
@waiting:
    clc
    rts

Unused_DirectionVectors:
    .incbin "assets/misc/unused_dir_vectors.bin"

; Handler of the slime's palette cycler: LimeSlimeFlash_States[state].
LimeSlimeFlash_Update:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(LimeSlimeFlash_States),x)

LimeSlimeFlash_States:
    .addr .loword(LimeSlimeFlash_Start)
    .addr .loword(LimeSlimeFlash_Cycle)

; State 0: position ($C0, $C0), state 1, slotState 1, sprite script $173, step 0, drawFlags = 8, word $22
; (Actor::screenY) = 0; runs on into LimeSlimeFlash_Cycle.
LimeSlimeFlash_Start:
    ldx z:<setupCurObject
    .a16
    lda #$00C0
    sta a:SetupObject::mapX,x
    lda #$00C0
    sta a:SetupObject::mapY,x
    inc a:SetupObject::state,x
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    lda #$0173
    jsr SetupObj_SetAnimation
    stz a:LimeSlimeFlash::step,x
    lda #SETUPOBJ_DRAW_LOW_PRIORITY
    sta a:SetupObject::drawFlags,x
    stz a:Actor::screenY,x

; State 1: every 2 frames colour row 14 = LimeSlimeFlash_PaletteIds[step], step 0-5 cyclic.
LimeSlimeFlash_Cycle:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0002
    bcc @done
    lda a:LimeSlimeFlash::step,x
    tax
    lda f:LimeSlimeFlash_PaletteIds,x
    and #$00FF
    .i16
    ldx #$000E
    jsr Setup_SetPaletteRow
    ldx z:<setupCurObject
    stz a:SetupObject::stateTimer,x
    inc a:LimeSlimeFlash::step,x
    lda a:LimeSlimeFlash::step,x
    cmp #$0006
    bcc @done
    stz a:LimeSlimeFlash::step,x
@done:
    clc
    rts

LimeSlimeFlash_PaletteIds:
    .byte $7E, $7F, $80, $81, $80, $7F
