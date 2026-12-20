; object/bosses/brambler.s
; C2:4AFB-C2:4F7D
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Brambler_Update

; Handler of a Brambler (spawned by Tropicallo): counts the parent's params+10 up every frame (Tropicallo_Ready
; clears it), Y = piece-list offset, Brambler_States[state].
Brambler_Update:
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+10,x
    lda z:<setupCurPieces
    sec
    .a16
    sbc #$F800
    tay
    ldx z:<setupCurObject
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(Brambler_States),x)

; States of the Brambler.
Brambler_States:
    .addr .loword(Brambler_Start)
    .addr .loword(Brambler_StartVine)
    .addr .loword(Brambler_EndAttack)
    .addr .loword(Brambler_WaitEmerge)
    .addr .loword(Brambler_GrowVine)
    .addr .loword(Brambler_HoldVine)
    .addr .loword(Brambler_RetractVine)
    .addr .loword(Brambler_WaitHitDisplay)
    .addr .loword(Brambler_Rest)
    .addr .loword(Brambler_Die)

; State 0: slotState 1, groundOffset 0, screenY = mapY, sprite script 0, sizeIndex 2, framePieces+2 = $3000,
; z and speeds 0, facing 1, Stats_InitActor $67, attack entry $1E, state 3.
Brambler_Start:
    ldx z:<setupCurObject
    .a16
    lda #SLOT_ACTIVE
    sta a:Actor::slotState,x
    stz a:SetupObject::groundOffset,x
    lda a:SetupObject::mapY,x
    sta a:Actor::screenY,x
    lda #BRAMBLER_WAIT_EMERGE
    sta a:SetupObject::state,x
    lda #$0000
    jsr SetupObj_SetAnimation
    lda #$0002
    sta a:SetupObject::sizeIndex,x
    lda #$3000
    sta a:Actor::framePieces+2,x
    stz a:SetupObject::z,x
    stz a:SetupObject::xSpeed,x
    stz a:SetupObject::ySpeed,x
    sep #$20
    .a8
    stz a:Actor::initClearedByte,x
    stz a:Actor::colorCycle2Delay,x
    stz a:Actor::typeRecord+4,x
    lda #FACING_DOWN
    sta a:Actor::facing,x
    rep #$20
    .a16
    lda #$0067
    jsl Stub_Stats_InitActor
    ldx z:<setupCurObject
    lda #$001E
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    clc
    rts

; State 1: counts the parent's params+12 up; when the sprite script ends: state 4, sizeIndex 2, segment
; count (params+2) and vine end (params+4 / +6) cleared, params+8 = address of piece 0's tile word
; (setupCurPieces + 3), vine direction params+10 = 6, params+12 = 0, targetSlot = nearest character,
; pendingHits = 0. In: Y = piece-list offset.
Brambler_StartVine:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @done
    .a16
    lda #BRAMBLER_GROW_VINE
    sta a:SetupObject::state,x
    lda #$0002
    sta a:SetupObject::sizeIndex,x
    stz a:SetupObject::stateTimer,x
    stz a:SetupObject::params+2,x
    stz a:SetupObject::params+4,x
    stz a:SetupObject::params+6,x
    tya
    clc
    adc #$F803
    sta a:SetupObject::params+8,x
    lda #$0006
    sta a:SetupObject::params+10,x
    stz a:SetupObject::params+12,x
    jsr Brambler_FindTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    stz a:Actor::pendingHits,x
@done:
    clc
    rts

; State 2: counts the parent's params+12 up; when the sprite script ends: state 3, speeds 0, sprite script 0,
; sizeIndex 0.
Brambler_EndAttack:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @done
    inc a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    stz a:SetupObject::xSpeed,x
    stz a:SetupObject::ySpeed,x
    .a16
    lda #$0000
    jsr SetupObj_SetAnimation
    stz a:SetupObject::sizeIndex,x
@done:
    clc
    rts

; A = nearest character slot (SetupObj_FindNearestCharacter); X = setupCurObject, or slot 2's record (7E:E400)
; when slot 2 was skipped (not active or dead).
Brambler_FindTarget:
    jsr SetupObj_FindNearestCharacter
    rts

; State 3: after 36 frames: sprite script $77, state 1.
Brambler_WaitEmerge:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0024
    bcc @waiting
    lda #BRAMBLER_START_VINE
    sta a:SetupObject::state,x
    lda #$0077
    jsr SetupObj_SetAnimation
    stz a:SetupObject::stateTimer,x
    clc
    rts
@waiting:
    clc
    rts

; State 4: counts the parent's params+12 up; unless hit (Brambler_TestHit), every 4 frames adds a vine
; segment (Brambler_AddVineSegment) up to 12; then weaponBoxSize = 0 and state 5.
Brambler_GrowVine:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    ldx z:<setupCurObject
    jsr Brambler_TestHit
    bcs @done
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0004
    bne @done
    lda a:SetupObject::params+2,x
    cmp #$000C
    bcs @vineFull
    stz a:SetupObject::stateTimer,x
    jsr Brambler_AddVineSegment
@done:
    clc
    rts
@vineFull:
    stz a:SetupObject::weaponBoxSize,x
    lda #BRAMBLER_HOLD_VINE
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    clc
    rts

; State 5: counts the parent's params+12 up; unless hit, after 6 frames: state 6, params+8 = address of the
; last segment's tile word.
Brambler_HoldVine:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    ldx z:<setupCurObject
    jsr Brambler_TestHit
    bcs @done
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0006
    bne @done
    stz a:SetupObject::stateTimer,x
    lda #BRAMBLER_RETRACT_VINE
    sta a:SetupObject::state,x
    lda a:SetupObject::params+2,x
    asl a
    asl a
    clc
    adc #$0003
    adc z:<setupCurPieces
    sta a:SetupObject::params+8,x
@done:
    clc
    rts

; State 6: counts the parent's params+12 up; unless hit, every 4 frames removes the last segment (piece
; count - 1, the new last segment gets its straight tile from Brambler_StraightVineTiles unless its
; direction nibble is 2) and toggles piece 0's h-flip. With no segment left: sprite script $78 and
; state 2 when params+12 is set (after a hit, Brambler_WaitHitDisplay), else state 8.
Brambler_RetractVine:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    ldx z:<setupCurObject
    jsr Brambler_TestHit
    bcs @done
    lda a:SetupObject::params+2,x
    beq @vineGone
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0004
    bne @done
    sep #$20
    .a8
    lda a:.loword(setupPieceLists+PieceList::pieces+SpritePiece::tile+1),y
    eor #$40
    sta a:.loword(setupPieceLists+PieceList::pieces+SpritePiece::tile+1),y
    rep #$20
    .a16
    lda a:SetupObject::params+8,x
    sec
    sbc #$0004
    sta a:SetupObject::params+8,x
    tay
    lda a:$0000,y
    and #$000F
    sep #$20
    .a8
    cmp #$02
    beq @keepTile
    lsr a
    tax
    lda f:Brambler_StraightVineTiles,x
    sta a:$0000,y
@keepTile:
    rep #$20
    .a16
    ldx z:<setupCurObject
    dec a:SetupObject::params+2,x
    stz a:SetupObject::stateTimer,x
    lda z:<setupCurIndex
    xba
    lsr a
    tax
    dec a:.loword(setupPieceLists+PieceList::count),x
@done:
    clc
    rts
@vineGone:
    lda a:SetupObject::params+12,x
    beq @rest
    lda #$0078
    jsr SetupObj_SetAnimation
    lda #BRAMBLER_END_ATTACK
    sta a:SetupObject::state,x
    clc
    rts
@rest:
    lda #BRAMBLER_REST
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    clc
    rts

; State 7: after the hit display (SetupObj_TestHitDisplayDone): state 6 with params+12 = 6, or state 9 when
; self is dead or the parent is in state $0F (SetupObj_DeathExplosions).
Brambler_WaitHitDisplay:
    ldx z:<setupCurObject
    jsr SetupObj_TestHitDisplayDone
    bcc @done
    .a16
    lda #BRAMBLER_RETRACT_VINE
    sta a:SetupObject::state,x
    sta a:SetupObject::params+12,x
    stz a:SetupObject::stateTimer,x
    jsr SetupObj_TestDead
    bcs @die
    lda a:SetupObject::params,x
    tax
    lda a:SetupObject::state,x
    cmp #TROPICALLO_DEATH_EXPLOSIONS
    bne @done
@die:
    ldx z:<setupCurObject
    stz a:SetupObject::stateTimer,x
    lda #BRAMBLER_DIE
    sta a:SetupObject::state,x
@done:
    clc
    rts

; State 8: counts the parent's params+12 up; after 32 frames: new target, state 1. Original slip: X still
; holds the parent when Brambler_TestHit is called, so the hit test (and the hit reaction it takes) is
; the parent's.
Brambler_Rest:
    ldx z:<setupCurObject
    lda a:SetupObject::params,x
    tax
    inc a:SetupObject::params+12,x
    jsr Brambler_TestHit
    bcs @done
    .a16
    lda #$0020
    sta z:<restFrames
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    cmp z:<restFrames
    bcc @done
    jsr Brambler_FindTarget
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    lda #BRAMBLER_START_VINE
    sta a:SetupObject::state,x
@done:
    clc
    rts

; State 9: for 7 frames writes the death tile Brambler_DeathTiles[stateTimer] (cell allocated with
; SetupObj_AllocateCellLow; word & $FE00 | $0A) into every piece's tile word; then slotState 0,
; combatEvents bit 7 cleared, carry set (free).
Brambler_Die:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0007
    bcs @finished
    asl a
    tax
    ldy z:<setupCurPieces
    lda a:$0000,y
    and #$00FF
    beq @done
    sta z:<vinePieceCount
    tya
    clc
    adc #$0003
    tay
    phy
    lda f:Brambler_DeathTiles,x
    sta z:<deathTileWord
    sep #$10
    .i8
    and #$01FF
    jsr SetupObj_AllocateCellLow
    rep #$10
    .i16
    lda z:<deathTileWord
    and #$FE00
    ora #$000A
    sta z:<deathTileWord
    ply
    ldx z:<setupZero
@nextSegment:
    lda z:<deathTileWord
    sta a:$0000,y
    tya
    clc
    adc #$0004
    tay
    inx
    cpx z:<vinePieceCount
    bcc @nextSegment
@done:
    clc
    rts
@finished:
    stz a:Actor::slotState,x
    sep #$20
    .a8
    lda a:combatEvents
    and #$FF ^ COMBAT_EVENT_BOSS_DIED
    sta a:combatEvents
    rep #$20
    .a16
    sec
    rts

Brambler_DeathTiles:
    .word $1DAA, $1DAA, $1DAC, $1DAE, $9DAE, $9DAC, $9DAA

; Carry set (state 7, stateTimer 0) on a hit (SetupObj_TakeHitReaction; SetupObj_TakeEntityOffsetHigh's
; carry is ignored) or when the parent (params+0) is in state $0F. In: X = self. Out: X = setupCurObject.
Brambler_TestHit:
    jsr SetupObj_TakeEntityOffsetHigh
    jsr SetupObj_TakeHitReaction
    bcs @hit
    lda a:SetupObject::params,x
    tax
    lda a:SetupObject::state,x
    .a16
    cmp #TROPICALLO_DEATH_EXPLOSIONS
    bne @notHit
@hit:
    ldx z:<setupCurObject
    lda #BRAMBLER_WAIT_HIT_DISPLAY
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    sec
    rts
@notHit:
    ldx z:<setupCurObject
    clc
    rts

; Adds a vine segment piece toward the target (Brambler_BendLastSegment, Brambler_StepVineEnd,
; Brambler_AimVineSegment): piece count + 1, piece 0's h-flip toggled, the new piece's x, y and tile
; after the last one; the weapon box (2 x 2) is put on it; params+8 advanced by 4, params+2 + 1.
; In: X = self.
Brambler_AddVineSegment:
    ldy a:SetupObject::params+8,x
    jsr Brambler_BendLastSegment
    jsr Brambler_StepVineEnd
    phy
    jsr Brambler_AimVineSegment
    ply
    lda z:<setupCurIndex
    xba
    lsr a
    tax
    inc a:.loword(setupPieceLists+PieceList::count),x
    sep #$20
    .a8
    lda a:.loword(setupPieceLists+PieceList::pieces+SpritePiece::tile+1),x
    eor #$40
    sta a:.loword(setupPieceLists+PieceList::pieces+SpritePiece::tile+1),x
    lda z:<vinePieceX
    sta a:$0002,y
    lda z:<vinePieceY
    sta a:$0003,y
    ldx z:<setupCurObject
    lda z:<vinePieceX
    clc
    adc #$08
    sta a:SetupObject::weaponBoxOffset,x
    lda z:<vinePieceY
    clc
    adc #$08
    sta a:SetupObject::weaponBoxOffset+1,x
    lda #$02
    sta a:SetupObject::weaponBoxSize,x
    sta a:SetupObject::weaponBoxSize+1,x
    rep #$20
    .a16
    lda z:<vineTileWord
    sta a:$0004,y
    tya
    clc
    adc #$0004
    sta a:SetupObject::params+8,x
    inc a:SetupObject::params+2,x
    rts

; Replaces the last segment's tile byte with its bent form (Brambler_BentVineTiles [direction nibble / 2])
; when there is a segment. In: Y = address of that tile word.
Brambler_BendLastSegment:
    lda a:SetupObject::params+2,x
    beq @done
    sep #$20
    .a8
    lda a:$0000,y
    and #$0F
    lsr a
    tax
    lda f:Brambler_BentVineTiles,x
    sta a:$0000,y
    rep #$20
    .a16
    ldx z:<setupCurObject
@done:
    rts

; Moves the vine end (params+4 / +6) by the (x, y) step Brambler_VineSteps / Brambler_VineSteps+2 [direction nibble
; of the last tile], negated per axis by the tile's h-flip / v-flip bits. In: Y = address of the tile word.
Brambler_StepVineEnd:
    lda a:$0000,y
    .a16
    and #$000F
    asl a
    tax
    lda f:Brambler_VineSteps,x
    sta z:<vineStepX
    lda f:Brambler_VineSteps+2,x
    sta z:<vineStepY
    lda a:$0000,y
    bit #$4000
    beq @noHflip
    lda z:<vineStepX
    eor #$FFFF
    inc a
    sta z:<vineStepX
@noHflip:
    lda a:$0000,y
    bit #$8000
    beq @addStep
    lda z:<vineStepY
    eor #$FFFF
    inc a
    sta z:<vineStepY
@addStep:
    ldx z:<setupCurObject
    lda a:SetupObject::params+4,x
    clc
    adc z:<vineStepX
    sta a:SetupObject::params+4,x
    lda a:SetupObject::params+6,x
    clc
    adc z:<vineStepY
    sta a:SetupObject::params+6,x
    rts

; Direction of the next segment, from the vine end to the target (Math_Direction8, Brambler_TurnToward), into
; params+10. Out: vineTileWord = tile word (bytes from Brambler_VineTileByDirection / Brambler_VineAttrByDirection [direction],
; | $1C00), vinePieceX / vinePieceY = the piece's x, y offset (Brambler_VinePieceOffsets / Brambler_VinePieceOffsets+2 [tile
; nibble], mirrored as -16 - offset by the flips, plus the vine end). In: X = self.
Brambler_AimVineSegment:
    lda a:SetupObject::mapX,x
    clc
    adc a:SetupObject::params+4,x
    sta z:<mathResult
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::params+6,x
    sta z:<mathRemainder
    lda a:BossObject::targetSlot,x
    xba
    asl a
    clc
    .a16
    adc #$E000
    tax
    lda a:Actor::xPos,x
    sta z:<mathOperandA
    lda a:Actor::yPos,x
    sta z:<mathOperandB
    jsr Math_Direction8
    jsr Brambler_TurnToward
    sta a:SetupObject::params+10,x
    tax
    sep #$20
    .a8
    lda f:Brambler_VineTileByDirection,x
    sta z:<vineTileWord
    lda f:Brambler_VineAttrByDirection,x
    sta z:<(vineTileWord+1)
    lda z:<vineTileWord
    and #$0F
    asl a
    tax
    rep #$20
    .a16
    lda f:Brambler_VinePieceOffsets,x
    sta z:<vinePieceX
    lda f:Brambler_VinePieceOffsets+2,x
    sta z:<vinePieceY
    lda z:<vineTileWord
    bit #$4000
    beq @noHflip
    lda #$FFF0
    sec
    sbc z:<vinePieceX
    sta z:<vinePieceX
@noHflip:
    lda z:<vineTileWord
    bit #$8000
    beq @addVineEnd
    lda #$FFF0
    sec
    sbc z:<vinePieceY
    sta z:<vinePieceY
@addVineEnd:
    lda z:<vineTileWord
    ora #$1C00
    sta z:<vineTileWord
    ldx z:<setupCurObject
    lda z:<vinePieceX
    clc
    adc a:SetupObject::params+4,x
    sta z:<vinePieceX
    lda z:<vinePieceY
    clc
    adc a:SetupObject::params+6,x
    sta z:<vinePieceY
    rts

; One step of the vine direction (params+10, 0-7) toward direction A, the shorter way round; at random
; when A is opposite. Out: A = the new direction (not stored), X = setupCurObject.
Brambler_TurnToward:
    ldx z:<setupCurObject
    sta z:<wantedDirection
    lda a:SetupObject::params+10,x
    sta z:<vineDirection
    lda z:<wantedDirection
    sec
    sbc z:<vineDirection
    beq @same
    bmi @negativeDiff
    .a16
    cmp #$0004
    beq @opposite
    bcc @compare
    lda z:<vineDirection
    clc
    adc #$0008
    sta z:<vineDirection
    bra @compare
@negativeDiff:
    cmp #$FFFC
    beq @opposite
    bcs @compare
    lda z:<wantedDirection
    clc
    adc #$0008
    sta z:<wantedDirection
@compare:
    lda z:<wantedDirection
    sec
    sbc z:<vineDirection
    bmi @decDirection
    bra @incDirection
@same:
    lda a:SetupObject::params+10,x
    rts
@opposite:
    lda #$0001
    jsr SetupRng_Range
    beq @incDirection
@decDirection:
    ldx z:<setupCurObject
    lda a:SetupObject::params+10,x
    dec a
    and #$0007
    rts
@incDirection:
    ldx z:<setupCurObject
    lda a:SetupObject::params+10,x
    inc a
    and #$0007
    rts
