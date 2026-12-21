; bosses/jabberwocky.s
; C2:56DB-C2:5FE0
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Jabberwocky_Start

; Jabberwocky / Hydra first update handler (installed by set-up scripts, Setup_Scripts; not a scripted-object
; record): frame bank $C7, cooldown $20; Hydra (spawnParam non-zero) gets camera bits (SETUPOBJ_CAMERA_MASK)
; = 2; hp threshold, think delay; z and groundOffset 0, shadowSize and sizeIndex 4, slotState 1;
; spawns a shadow (SetupShadow_Update, flags $3801, size 4) and two heads (JabberHead_Start, flags $3821,
; headIndex 1 then 0, screenY $7FF, layerFlags 1, body = self) whose records go into head1 / head0;
; sprite script $18, updateHandler = Jabberwocky_Update, state + 1, attack entry $60. Failed allocations
; are not tested. In: X = self.
Jabberwocky_Start:
    jsr SetupObj_SelectFrameBankC7
    .a16
    lda #$0020
    sta a:Jabberwocky::cooldown,x
    lda a:SetupObject::spawnParam,x
    bne @hydraPalette
    bra @setup
@hydraPalette:
    lda a:SetupObject::flags,x
    and #$FFFF ^ SETUPOBJ_CAMERA_MASK
    ora #$0002
    sta a:SetupObject::flags,x
@setup:
    jsr Jabberwocky_SetHpThreshold
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::z,x
    stz a:SetupObject::groundOffset,x
    lda #$0004
    sta a:SetupObject::shadowSize,x
    sta a:SetupObject::sizeIndex,x
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    .i16
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$1
    ldx #.loword(SetupShadow_Update)
    jsr SetupObj_Allocate
    lda z:<setupCurObject
    sta a:SetupObject::params,x
    lda #$0004
    sta a:SetupObject::shadowSize,x
    lda #$0001
    sta z:<spawnHeadIndex
@nextHead:
    ldx #.loword(JabberHead_Start)
    ldy #SETUPOBJ_FIXED_SCREEN_Y|SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$1
    jsr SetupObj_Allocate
    lda z:<spawnHeadIndex
    sta a:JabberHead::headIndex,x
    lda #$07FF
    sta a:Actor::screenY,x
    lda #$0001
    sta a:Actor::layerFlags,x
    lda z:<setupCurObject
    sta a:JabberHead::body,x
    lda z:<spawnHeadIndex
    asl a
    clc
    adc z:<setupCurObject
    tay
    txa
    sta a:Jabberwocky::head0,y
    dec z:<spawnHeadIndex
    bpl @nextHead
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

; Jabberwocky update handler: faces the target; when no head has a command pending, decides
; (Jabberwocky_Decide), and when still no head has one, checks damage (Jabberwocky_CheckDamage).
; In: X = self. Carry clear. After a shot Jabberwocky_Decide returns with X not self
; (SetupObj_SpawnProjectile), and the second head test reads head0 / head1 through that X.
Jabberwocky_Update:
    jsr Jabberwocky_FaceTarget
    jsr Jabberwocky_TestHeadsBusy
    bcs @done
    jsr Jabberwocky_Decide
    jsr Jabberwocky_TestHeadsBusy
    bcs @done
    jsr Jabberwocky_CheckDamage
@done:
    clc
    rts

; Carry set when either head still has a command (JabberHead::command != 0). In: X = body.
Jabberwocky_TestHeadsBusy:
    ldy a:Jabberwocky::head0,x
    lda a:JabberHead::command,y
    bne @busy
    ldy a:Jabberwocky::head1,x
    lda a:JabberHead::command,y
    bne @busy
    clc
    rts
@busy:
    sec
    rts

; Targets the nearest character (targetSlot). While self is hit / stunned (status bits $8003, effectState
; bits 5-7), while the cooldown runs (decremented here) or when thinkDelay is 0, keeps sprite script
; $18; else targetDir = 8-way direction to the target and sprite script $18 + low nibble of
; Jabberwocky_FacingAnims[dir], whose high byte gives flags bits 6-7 (flips) when the script changes.
Jabberwocky_FaceTarget:
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:SetupObject::targetSlot,x
    lda a:Actor::status,x
    .a16
    bit #STATUS_FLINCH|STATUS_DEAD
    bne @restAnim
    lda a:Actor::effectState,x
    bit #EFFECT_STATE_MASK
    bne @restAnim
    lda a:Jabberwocky::cooldown,x
    bne @cooldown
    lda a:BossObject::thinkDelay,x
    lsr a
    lsr a
    cmp a:BossObject::thinkDelay,x
    bcc @faceTarget
@restAnim:
    lda #$0018
    cmp a:SetupObject::animScript,x
    beq @keepAnim
    jsr SetupObj_SetAnimation
@keepAnim:
    rts
@cooldown:
    dec a:Jabberwocky::cooldown,x
    bra @restAnim
@faceTarget:
    lda a:SetupObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetDir,x
    asl a
    tax
    lda f:Jabberwocky_FacingAnims,x
    ldx z:<setupCurObject
    sta z:<facingEntry
    and #$000F
    clc
    adc #$0018
    cmp a:SetupObject::animScript,x
    beq @done
    jsr SetupObj_SetAnimation
    lda a:SetupObject::flags,x
    and #$FFFF ^ (SETUPOBJ_HFLIP|SETUPOBJ_VFLIP)
    sta z:<flagsWithoutFlips
    lda z:<(facingEntry+1)
    and #$00C0
    ora z:<flagsWithoutFlips
    sta a:SetupObject::flags,x
@done:
    rts

; 8 words, one per direction: low nibble = animation offset, bits 14-15 = flip bits for flags.
Jabberwocky_FacingAnims:
    .word $0004, $0003, $0001, $4003, $4004, $0002, $0002, $0002

; Jabberwocky decision, once frameCounter passes thinkDelay (then reset): target distance
; (SetupObj_GetTargetDistance16) < 8 and 7 times in 8: cooldown 8, attack entry $60-$63 at random,
; the head on the target's side (head1 when the target's x >= own x, else head0) gets JABBERHEAD_LUNGE
; and the target slot. Else: cooldown $20, both heads JABBERHEAD_RETURN; then 2 times in 3 sets
; targetSlot = 4 (as a projectile slot: bit 2 = every character in turn, from slot 0; the body's own
; targetSlot stays 4 until Jabberwocky_FaceTarget's next call) and fires (Jabberwocky_FireAtTarget: $09 for the Jabberwocky, $00 or $1B at random for
; the Hydra); otherwise casts $0107 while hp > hpMax / 4, else $020B (Jabberwocky_CastSpell).
Jabberwocky_Decide:
    ldx z:<setupCurObject
    lda a:BossObject::thinkDelay,x
    cmp a:SetupObject::frameCounter,x
    bcc @decide
    rts
@decide:
    stz a:SetupObject::frameCounter,x
    lda a:SetupObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    ldx z:<setupCurObject
    .a16
    cmp #$0008
    bcs @rangedAttack
    lda #$0007
    jsr SetupRng_Range
    ldx z:<setupCurObject
    cmp #$0000
    beq @rangedAttack
    lda #$0008
    sta a:Jabberwocky::cooldown,x
    lda #$0003
    jsr SetupRng_Range
    clc
    adc #$0060
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    lda a:SetupObject::targetSlot,x
    asl a
    xba
    clc
    adc #$E000
    tay
    lda a:Actor::xPos,y
    cmp a:SetupObject::mapX,x
    bcc @targetLeft
    ldy a:Jabberwocky::head1,x
    lda #JABBERHEAD_LUNGE
    sta a:JabberHead::command,y
    lda a:SetupObject::targetSlot,x
    sta a:SetupObject::targetSlot,y
    rts
@targetLeft:
    ldy a:Jabberwocky::head0,x
    lda #JABBERHEAD_LUNGE
    sta a:JabberHead::command,y
    lda a:SetupObject::targetSlot,x
    sta a:SetupObject::targetSlot,y
    rts
@rangedAttack:
    lda #$0020
    sta a:Jabberwocky::cooldown,x
    ldy a:Jabberwocky::head0,x
    lda #JABBERHEAD_RETURN
    sta a:JabberHead::command,y
    ldy a:Jabberwocky::head1,x
    sta a:JabberHead::command,y
    lda #$0002
    jsr SetupRng_Range
    sta z:<hydraShotChoice
    ldx z:<setupCurObject
    cmp #$0000
    beq @castSpell
    lda #$0004
    sta a:SetupObject::targetSlot,x
    lda a:SetupObject::spawnParam,x
    bne @hydraShot
    lda #$0009
    jsr Jabberwocky_FireAtTarget
    rts
@hydraShot:
    dec z:<hydraShotChoice
    lda z:<hydraShotChoice
    beq @secondShot
    lda #$0000
    bra @fire
@secondShot:
    lda #$001B
@fire:
    jsr Jabberwocky_FireAtTarget
    rts
@castSpell:
    lda a:Actor::hpMax,x
    lsr a
    lsr a
    cmp a:Actor::hp,x
    bcs @lowHpSpell
    lda #$0107
    jsr Jabberwocky_CastSpell
    rts
@lowHpSpell:
    lda #$020B
    jsr Jabberwocky_CastSpell
    rts

; Loads attack entry A and spawns projectile kind A (SetupObj_SpawnProjectile) at self, no offset
; (shotX / shotY = 0), with Y = targetSlot (4 from Jabberwocky_Decide: target record of slot 0,
; Projectile::targetSlot 4 = every character in turn). In: A = kind. Out: X is not self.
Jabberwocky_FireAtTarget:
    sta z:<fireKind
    ldx z:<setupCurObject
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    ldy a:SetupObject::targetSlot,x
    stz z:<shotX
    stz z:<shotY
    lda z:<fireKind
    jsr SetupObj_SpawnProjectile
    rts

; Prepares spell A (low byte = spell, high byte = target mode; SetupObj_SetSpellTargets) and sets
; setupPendingCaster = self; with 0 MP it pulls its return address and so returns from its caller.
Jabberwocky_CastSpell:
    ldx z:<setupCurObject
    sta z:<castSpellWord
    sep #$20
    .a8
    lda a:Actor::mp,x
    rep #$20
    .a16
    beq @noMp
    lda z:<castSpellWord
    jsr SetupObj_SetSpellTargets
    lda z:<setupCurObject
    sta a:setupPendingCaster
    rts
@noMp:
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
    bne @hydraDivisor
    lda #$02
    bra @divide
@hydraDivisor:
    lda #$06
@divide:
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
    bpl @storeThreshold
    lda #$0000
@storeThreshold:
    sta a:Jabberwocky::hpThreshold,x
    rts

; Damage check (X = body). When hp has fallen to hpThreshold (non-zero): new threshold
; (Jabberwocky_SetHpThreshold), params+10 saved in savedValue, and a head that is not lost withers
; (JABBERHEAD_WITHER): head0 first when the compared x is >= own x, else head1 first, then head0 again;
; all lost: the hit check below. The x is read at 7E:0002 + $200 * targetSlot (the actors base is never
; added: an original slip). Otherwise, when SetupObj_TakeHitReaction reports a hit, both heads get
; JABBERHEAD_RECOIL. When status bit 15 (dead) is set, both heads get JABBERHEAD_DIE and the update
; handler becomes Jabberwocky_DeathUpdate, state 0.
Jabberwocky_CheckDamage:
    ldx z:<setupCurObject
    lda a:Jabberwocky::hpThreshold,x
    beq @checkHit
    cmp a:Actor::hp,x
    bcc @checkHit
    jsr Jabberwocky_SetHpThreshold
    lda a:SetupObject::params+10,x
    sta a:Jabberwocky::savedValue,x
    ldx z:<setupCurObject
    lda a:SetupObject::targetSlot,x
    asl a
    xba
    tay
    lda a:Actor::xPos,y
    cmp a:SetupObject::mapX,x
    bcc @tryHead1
    ldy a:Jabberwocky::head0,x
    lda a:JabberHead::lost,y
    bmi @tryHead1
    .a16
    lda #JABBERHEAD_WITHER
    sta a:JabberHead::command,y
    bra @checkDead
@tryHead1:
    ldy a:Jabberwocky::head1,x
    lda a:JabberHead::lost,y
    bmi @tryHead0
    lda #JABBERHEAD_WITHER
    sta a:JabberHead::command,y
    bra @checkDead
@tryHead0:
    ldy a:Jabberwocky::head0,x
    lda a:JabberHead::lost,y
    bmi @checkHit
    lda #JABBERHEAD_WITHER
    sta a:JabberHead::command,y
    bra @checkDead
@checkHit:
    jsr SetupObj_TakeHitReaction
    bcc @checkDead
    ldx z:<setupCurObject
    ldy a:Jabberwocky::head0,x
    lda #JABBERHEAD_RECOIL
    sta a:JabberHead::command,y
    ldy a:Jabberwocky::head1,x
    sta a:JabberHead::command,y
@checkDead:
    ldx z:<setupCurObject
    lda a:Actor::status,x
    bmi @dead
    rts
@dead:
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

; First update handler of a head (also after it regrows): clears its motion, offsets, lost flag, history
; index and weapon box, slotState 1, update handler JabberHead_StartIdle; clears the 128 words of neck
; history at jabberNeckHistory + $200 * headIndex and builds the sprite pieces. In: X = head. Carry clear.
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
    lda #SLOT_ACTIVE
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
@clearWord:
    sta a:.loword(jabberNeckHistory),x
    inx
    inx
    dey
    bne @clearWord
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

; Command 6 (head lost): lost - 1 ($FFFF from 0), no action handler, step 0, update handler JabberHead_Wither; regrow timer
; $40 for the Hydra, $FFFF for the Jabberwocky (65535 frames). Falls through into JabberHead_Wither.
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

; Withering head: each frame writes tile words of a sequence $1AA4 + step, capped at $1AAA, 2 lower per piece,
; into pieces 5 down to 0 (setupCurPieces + $14 backward) while the value stays >= $xA4; step + 2 per
; frame, sound $15; when all 6 are written the update handler becomes JabberHead_WaitRegrow. A pending
; JABBERHEAD_DIE is obeyed, any other command dropped (after a DIE the clear of command goes through
; JabberHead_TakeCommand's X = 8 to the word at 7E:0089). Carry clear.
JabberHead_Wither:
    .a16
    lda #$1AA4
    clc
    adc a:JabberHead::step,x
    sta z:<witherTile
    lda z:<setupCurPieces
    clc
    adc #$0014
    tax
    .i16
    ldy #$0006
@nextPiece:
    lda z:<witherTile
    and #$01FF
    cmp #$00AA
    bcc @useStep
    lda #$1AAA
    bra @storeTile
@useStep:
    lda z:<witherTile
@storeTile:
    sta a:PieceList::pieces+SpritePiece::tile,x
    lda z:<witherTile
    sec
    sbc #$0002
    sta z:<witherTile
    and #$01FF
    cmp #$00A4
    bcc @advance
    dex
    dex
    dex
    dex
    dey
    bne @nextPiece
    ldx z:<setupCurObject
    lda #.loword(JabberHead_WaitRegrow)
    sta a:SetupObject::updateHandler,x
@advance:
    ldx z:<setupCurObject
    inc a:JabberHead::step,x
    inc a:JabberHead::step,x
    lda #$0015
    ldx #$000F
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
    lda a:JabberHead::command,x
    cmp #JABBERHEAD_DIE
    bne @done
    jsr JabberHead_TakeCommand
@done:
    stz a:JabberHead::command,x
    clc
    rts

; Lost head: piece count 0 (nothing drawn) and counts timer down; at 0 the head regrows (update handler
; JabberHead_Start, lost cleared, new body hp threshold; X is left on the body, so that frame's command
; test and clear hit the body record's byte $81). Obeys JABBERHEAD_DIE, drops other commands; after a
; DIE is taken the clear goes through JabberHead_TakeCommand's X (8) and lands on the word at 7E:0089.
JabberHead_WaitRegrow:
    ldy z:<setupCurPieces
    .a16
    lda #$0000
    sta a:PieceList::count,y
    dec a:JabberHead::timer,x
    bne @checkCommand
    lda #.loword(JabberHead_Start)
    sta a:SetupObject::updateHandler,x
    stz a:JabberHead::lost,x
    lda a:JabberHead::body,x
    tax
    jsr Jabberwocky_SetHpThreshold
@checkCommand:
    lda a:JabberHead::command,x
    cmp #JABBERHEAD_DIE
    bne @done
    jsr JabberHead_TakeCommand
@done:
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

; Recoil action handler: after $40 frames, or as soon as the body's status bits 0-1 are clear, the update
; handler becomes JabberHead_StartLunge (the body's frameCounter past half its thinkDelay) or
; JabberHead_StartIdle. Every frame: every 32 steps picks a new sway point as velocity, shows the
; head tile of the step (JabberHead_DirectionTiles), moves, updates the neck and opens the mouth.
JabberHead_Recoil:
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0040
    beq @endRecoil
    ldy a:JabberHead::body,x
    lda a:Actor::status,y
    bit #STATUS_FLINCH
    bne @sway
@endRecoil:
    ldy a:JabberHead::body,x
    lda a:BossObject::thinkDelay,y
    lsr a
    cmp a:SetupObject::frameCounter,y
    bcs @idle
    lda #.loword(JabberHead_StartLunge)
    sta a:SetupObject::updateHandler,x
    bra @sway
@idle:
    lda #.loword(JabberHead_StartIdle)
    sta a:SetupObject::updateHandler,x
@sway:
    lda a:JabberHead::step,x
    bit #$001F
    bne @showTile
    jsr JabberHead_PickSwayTarget
    lda a:JabberHead::targetX,x
    sta a:JabberHead::velocityX,x
    lda a:JabberHead::targetY,x
    sta a:JabberHead::velocityY,x
@showTile:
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
    bne @done
    sec
    rts
@done:
    clc
    rts

; Command 3: aims a lunge at the character in targetSlot from the head record's mapX / mapY plus the signed
; high bytes of offsetX / offsetY (Math_Angle256): targetX/Y = 8 * cos / sin (the push), velocity =
; -4 * cos / sin (a short pull-back first); action handler JabberHead_Lunge, update handler
; JabberHead_LungeUpdate, into which it falls through.
JabberHead_StartLunge:
    lda a:SetupObject::targetSlot,x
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
    bpl @addX
    ora #$FF00
@addX:
    clc
    adc a:SetupObject::mapX,x
    sta z:<mathResult
    lda a:JabberHead::offsetY,x
    php
    xba
    and #$00FF
    plp
    bpl @addY
    ora #$FF00
@addY:
    clc
    adc a:SetupObject::mapY,x
    sta z:<mathRemainder
    jsr Math_Angle256
    asl a
    asl a
    sta z:<lungeAngle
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
    lda z:<lungeAngle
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

; Lunge action handler: advances the neck history, places the head at the neck base, follows the neck,
; rebuilds the pieces, opens the mouth, arms the bite box and steers toward the lunge push (targetX/Y).
; When |offsetX| or |offsetY| reaches $3800: closes the mouth, clears target and velocity, update
; handler JabberHead_StartReturn, takes a pending command and clears the weapon box (through the X
; JabberHead_TakeCommand leaves: when a command was taken, the word at 7E:00C2 + 2 * command); otherwise only
; takes a pending command (which can cut the lunge short).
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
@nextAxis:
    lda a:JabberHead::offsetX,x
    bpl @testLimit
    eor #$FFFF
    inc a
@testLimit:
    cmp #$3800
    bcs @reachedEnd
    inx
    inx
    dey
    bne @nextAxis
    ldx z:<setupCurObject
    jsr JabberHead_TakeCommand
    rts
@reachedEnd:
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

; Command 5 / end of a lunge: action handler JabberHead_Return, update handler JabberHead_WaitReturn,
; stateTimer 0; falls through into JabberHead_WaitReturn.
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
    bcc @done
    lda #.loword(JabberHead_StartIdle)
    sta a:SetupObject::updateHandler,x
@done:
    clc
    rts

; Return action handler: updates the neck (JabberHead_UpdateNeck), then velocity = (rest offset for
; headIndex - offset) / 16 on both axes and moves (JabberHead_ApplyVelocity). Carry clear.
JabberHead_Return:
    jsr JabberHead_UpdateNeck
    ldx z:<setupCurObject
    lda a:JabberHead::headIndex,x
    asl a
    asl a
    tax
    lda f:JabberHead_RestOffsetX,x
    sta z:<restOffsetX
    lda f:JabberHead_RestOffsetY,x
    sta z:<restOffsetY
    ldx z:<setupCurObject
    lda z:<restOffsetX
    sec
    sbc a:JabberHead::offsetX,x
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    sta a:JabberHead::velocityX,x
    lda z:<restOffsetY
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
    bne @face
    jsr JabberHead_PickSwayTarget
@face:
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
    cmp #EFFECT_NUMBER
    beq @apply
    bit #EFFECT_STATE_MASK
    beq @apply
    rts
@apply:
    ldx z:<setupCurObject
    .i16
    ldy #$0002
@nextAxis:
    lda a:JabberHead::velocityX,x
    clc
    adc a:JabberHead::offsetX,x
    sta z:<newOffset
    bpl @testLimit
    eor #$FFFF
    inc a
@testLimit:
    cmp #$5000
    bcs @skipAxis
    lda z:<newOffset
    sta a:JabberHead::offsetX,x
@skipAxis:
    inx
    inx
    dey
    bne @nextAxis
    ldx z:<setupCurObject
    rts

; Velocity += (target - velocity) / 32 on both axes, then JabberHead_ApplyVelocity.
JabberHead_SteerToTarget:
    ldx z:<setupCurObject
    .i16
    ldy #$0002
@nextAxis:
    lda a:JabberHead::targetX,x
    sec
    sbc a:JabberHead::velocityX,x
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    jsr Math_HalveSigned
    sta z:<velocityStep
    lda a:JabberHead::velocityX,x
    clc
    adc z:<velocityStep
    sta a:JabberHead::velocityX,x
    inx
    inx
    dey
    bne @nextAxis
    jsr JabberHead_ApplyVelocity
    rts

; Puts the head record at the base of its neck: body x - 6 (head 0) or + 6 (head 1), body y - $20.
JabberHead_PlaceAtNeckBase:
    ldx z:<setupCurObject
    ldy a:JabberHead::body,x
    lda a:JabberHead::headIndex,x
    bne @rightHead
    lda a:SetupObject::mapX,y
    sec
    .a16
    sbc #$0006
    sta a:SetupObject::mapX,x
    bra @setY
@rightHead:
    lda a:SetupObject::mapX,y
    clc
    adc #$0006
    sta a:SetupObject::mapX,x
@setY:
    lda a:SetupObject::mapY,y
    sec
    sbc #$0020
    sta a:SetupObject::mapY,x
    rts

; Finds the nearest character from the head's real position (record + offset high bytes, restored
; after): targetSlot, targetDir, headTile = JabberHead_DirectionTiles[targetDir].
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
    bpl @addX
    ora #$FF00
@addX:
    clc
    adc a:SetupObject::mapX,x
    sta a:SetupObject::mapX,x
    lda a:JabberHead::offsetY,x
    php
    xba
    and #$00FF
    plp
    bpl @addY
    ora #$FF00
@addY:
    clc
    adc a:SetupObject::mapY,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:SetupObject::targetSlot,x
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
    sta z:<swayAngle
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
    adc z:<swayAngle
    ldx z:<setupCurObject
    sta z:<swayAngle
    jsr Math_Cos
    asl a
    ldx z:<setupCurObject
    sta a:JabberHead::targetX,x
    lda z:<swayAngle
    jsr Math_Sin
    sta z:<swaySine
    lda #$007F
    jsr SetupRng_Range
    clc
    adc z:<swaySine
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

; When the head (setupCurObject) has a command: clears the weapon box and action handler at X (the
; head, except on JabberHead_WaitRegrow's regrow frame), consumes the command, sets update handler and
; state to JabberHead_CommandHandlers[command] and closes the mouth. Out: Y = head when there was no
; command; when one was taken, X = 2 * command and Y = setupCurPieces + $15 (left by JabberHead_CloseMouth).
; Carry clear.
JabberHead_TakeCommand:
    ldy z:<setupCurObject
    lda a:JabberHead::command,y
    bne @haveCommand
    clc
    rts
@haveCommand:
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

; Neck physics: writes the 4 joint positions of the current history entry (jabberNeckHistory + $200 *
; headIndex + 4 * historyIndex + $40 * joint; x, y words): joint 0 = average of the head offset and
; joint 1's previous position, joints 1-2 = average of the previous positions of the two neighbouring
; joints, joint 3 = half of joint 2's previous position (pulled toward the base). "Previous" is the
; history entry before the current one.
JabberHead_FollowNeck:
    ldx z:<setupCurObject
    lda a:JabberHead::headIndex,x
    xba
    asl a
    sta z:<headHistoryBase
    lda a:JabberHead::historyIndex,x
    dec a
    bpl @havePrevious
    .a16
    lda #$000F
@havePrevious:
    asl a
    asl a
    sta z:<prevEntryOffset
    lda a:JabberHead::offsetX,x
    sta z:<jointX
    lda a:JabberHead::offsetY,x
    sta z:<jointY
    stz z:<jointIndex
    bra @testLastJoint
@nextJoint:
    lda z:<jointIndex
    dec a
    xba
    lsr a
    lsr a
    clc
    adc z:<headHistoryBase
    adc z:<prevEntryOffset
    tay
    lda a:.loword(jabberNeckHistory),y
    sta z:<jointX
    lda a:.loword(jabberNeckHistory+2),y
    sta z:<jointY
@testLastJoint:
    lda z:<jointIndex
    inc a
    cmp #$0004
    bne @average
    lda z:<jointX
    jsr Math_HalveSigned
    sta z:<jointX
    lda z:<jointY
    jsr Math_HalveSigned
    sta z:<jointY
    bra @storeJoint
@average:
    xba
    lsr a
    lsr a
    clc
    adc z:<headHistoryBase
    adc z:<prevEntryOffset
    tay
    lda a:.loword(jabberNeckHistory),y
    clc
    adc z:<jointX
    jsr Math_HalveSigned
    sta z:<jointX
    lda a:.loword(jabberNeckHistory+2),y
    clc
    adc z:<jointY
    jsr Math_HalveSigned
    sta z:<jointY
@storeJoint:
    lda z:<jointIndex
    xba
    lsr a
    lsr a
    sta z:<jointOffset
    lda a:JabberHead::historyIndex,x
    asl a
    asl a
    clc
    adc z:<jointOffset
    adc z:<headHistoryBase
    tay
    lda z:<jointX
    sta a:.loword(jabberNeckHistory),y
    lda z:<jointY
    sta a:.loword(jabberNeckHistory+2),y
    inc z:<jointIndex
    lda z:<jointIndex
    cmp #$0004
    bne @nextJoint
    rts

; Builds the 6-piece sprite list of a head at setupCurPieces: the base piece (tile $1AA0 at -8, -9), 4 neck
; pieces (tile $1AA0) at the high bytes - 8 of joints 3 down to 0 of the current history entry, then the
; head (offset high bytes - $10, tile headTile). Out: X = head.
JabberHead_BuildPieces:
    ldy z:<setupCurObject
    lda a:JabberHead::headIndex,y
    xba
    asl a
    sta z:<headHistoryBase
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
    sta z:<neckJoint
@nextNeckPiece:
    ldy z:<setupCurObject
    lda a:JabberHead::historyIndex,y
    asl a
    asl a
    sta z:<entryOffset
    lda z:<neckJoint
    xba
    lsr a
    lsr a
    clc
    adc z:<entryOffset
    adc z:<headHistoryBase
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
    dec z:<neckJoint
    bpl @nextNeckPiece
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
