; bosses/tropicallo.s
; C2:44A8-C2:4AFB
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export Tropicallo_Update

; Handler of Tropicallo / Boreal Face (spawned from set-up scripts, Setup_Scripts): Y = offset of its piece
; list from setupPieceLists (setupCurPieces - $F800), then Tropicallo_States[state]. Several states move
; pieces 3 and 4 of the list (setupPieceLists+13..+20 + Y; piece n starts at byte 1 + 4n).
Tropicallo_Update:
    lda z:<setupCurPieces
    sec
    .a16
    sbc #$F800
    tay
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(Tropicallo_States),x)

; States of Tropicallo (17).
Tropicallo_States:
    .addr .loword(Tropicallo_Start)
    .addr .loword(Tropicallo_WaitAppear)
    .addr .loword(Tropicallo_Ready)
    .addr .loword(Tropicallo_SpawnBramblers)
    .addr .loword(Tropicallo_StartThrow)
    .addr .loword(Tropicallo_ExtendPieces)
    .addr .loword(Tropicallo_ReleaseShot)
    .addr .loword(Tropicallo_LowerPieces)
    .addr .loword(Tropicallo_EndThrow)
    .addr .loword(Tropicallo_SwingPiecesThenCast)
    .addr .loword(Tropicallo_PullPiecesBack)
    .addr .loword(Tropicallo_Reappear)
    .addr .loword(Tropicallo_Idle)
    .addr .loword(Tropicallo_WaitForPieces)
    .addr .loword(SetupObj_CheckDefeated)
    .addr .loword(SetupObj_DeathExplosions)
    .addr .loword(Tropicallo_FinishDeath)

; State 0: frame bank $C7, params+0/+10/+12/+14 cleared, sizeIndex 3, sprite script 0, centerYOffset -16 /
; height 16, attack entry $1C + spawnParam (Stub_Stats_LoadAttackRecord), state $0B (Tropicallo_Reappear).
Tropicallo_Start:
    ldx z:<setupCurObject
    jsr SetupObj_SelectFrameBankC7
    stz a:SetupObject::params,x
    stz a:SetupObject::params+10,x
    stz a:SetupObject::params+12,x
    stz a:SetupObject::params+14,x
    .a16
    lda #$0003
    sta a:SetupObject::sizeIndex,x
    lda #$0000
    jsr SetupObj_SetAnimation
    lda #TROPICALLO_REAPPEAR
    sta a:SetupObject::state,x
    lda #$FFF0
    sta a:SetupObject::centerYOffset,x
    eor z:<setupAllOnes
    inc a
    sta a:Actor::height,x
    lda #$001C
    clc
    adc a:SetupObject::spawnParam,x
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    clc
    rts

; State 1: when the sprite script ends: state 2, sizeIndex 3, stateTimer, params+2 and actionTable cleared.
Tropicallo_WaitAppear:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @done
    .a16
    lda #TROPICALLO_READY
    sta a:SetupObject::state,x
    lda #$0003
    sta a:SetupObject::sizeIndex,x
    stz a:SetupObject::stateTimer,x
    stz a:SetupObject::params+2,x
    stz a:SetupObject::actionTable,x
@done:
    clc
    rts

; Spawns a TropicalloBlink_Update object (bosses, flags $2000) carrying self's spawnParam, params+4 = self.
; No reference found (no static caller, its address is not in the bank $C2 data). In: X = self.
Tropicallo_SpawnBlink:
    lda a:SetupObject::spawnParam,x
    sta z:<blinkSpawnParam
    .i16
    ldy #SETUPOBJ_UPPER_SLOT
    ldx #.loword(TropicalloBlink_Update)
    jsr SetupObj_Allocate
    lda z:<blinkSpawnParam
    sta a:SetupObject::spawnParam,x
    lda z:<setupCurObject
    sta a:SetupObject::params+4,x
    rts

; State 2: after 12 frames: if params+2 is set, faces the nearest character (flip bits from the word table
; Tropicallo_FlipByDirection [dir 8]), sprite script $72, state 4; else state 3, params+10 = 0.
Tropicallo_Ready:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$000C
    bcc @done
    lda a:SetupObject::params+2,x
    beq @noFlag
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    jsr SetupObj_GetDirection8ToTarget
    asl a
    tax
    lda f:Tropicallo_FlipByDirection,x
    sta z:<flipBits
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    and #$FFFF ^ (SETUPOBJ_HFLIP|SETUPOBJ_VFLIP)
    ora z:<flipBits
    sta a:SetupObject::flags,x
    lda #TROPICALLO_START_THROW
    sta a:SetupObject::state,x
    lda #$0072
    jsr SetupObj_SetAnimation
    bra @done
@noFlag:
    lda #TROPICALLO_SPAWN_BRAMBLERS
    sta a:SetupObject::state,x
    stz a:SetupObject::params+10,x
@done:
    clc
    rts

; State 3: Tropicallo (spawnParam 0) that has spawned two already: params+14 = 1, no spawn. Otherwise, when
; actor slot 4 is not active, allocates a Brambler (Brambler_Update, flags $1811, spot 0 of
; Tropicallo_BramblerSpots, targetSlot 0, hp 1, params+0 = self) and the same for slot 5 (flags $1911,
; spot 4, targetSlot 1); params+0 counts them. Then state 2, params+2 = 1. Original slip: after the
; first spawn X = 1, so the second spot is looked up with the word at 7E:0043 (joypadHeld+1) as spawnParam.
Tropicallo_SpawnBramblers:
    ldx z:<setupCurObject
    lda a:SetupObject::spawnParam,x
    bne @trySpawn
    lda a:SetupObject::params,x
    .a16
    cmp #$0002
    bcc @trySpawn
    lda #$0001
    sta a:SetupObject::params+14,x
    bra @finish
@trySpawn:
    lda a:.loword(actors+$800+Actor::slotState)
    bit #$0001
    bne @trySlot5
    lda #$0000
    jsr Tropicallo_GetBramblerSpot
    inc a:SetupObject::params,x
    .i16
    ldy #SETUPOBJ_SOLID|SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|$1
    ldx #.loword(Brambler_Update)
    jsr SetupObj_Allocate
    lda z:<bramblerSpotX
    sta a:SetupObject::mapX,x
    lda z:<bramblerSpotY
    sta a:SetupObject::mapY,x
    stz a:BossObject::targetSlot,x
    lda z:<setupCurObject
    sta a:SetupObject::params,x
    lda #$0001
    sta a:Actor::hp,x
    tax
@trySlot5:
    lda a:.loword(actors+$A00+Actor::slotState)
    bit #$0001
    bne @finish
    lda #$0004
    jsr Tropicallo_GetBramblerSpot
    inc a:SetupObject::params,x
    ldy #SETUPOBJ_SOLID|SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|$101
    ldx #.loword(Brambler_Update)
    jsr SetupObj_Allocate
    lda z:<bramblerSpotX
    sta a:SetupObject::mapX,x
    lda z:<bramblerSpotY
    sta a:SetupObject::mapY,x
    lda #$0001
    sta a:BossObject::targetSlot,x
    lda z:<setupCurObject
    sta a:SetupObject::params,x
    lda #$0001
    sta a:Actor::hp,x
@finish:
    ldx z:<setupCurObject
    lda #TROPICALLO_READY
    sta a:SetupObject::state,x
    lda #$0001
    sta a:SetupObject::params+2,x
    stz a:SetupObject::stateTimer,x
    clc
    rts

; Brambler spot: bramblerSpotX / bramblerSpotY = x, y at Tropicallo_BramblerSpots + spawnParam * 8 + A.
; In: A = 0 or 4, X = Tropicallo record (spawnParam). Out: X = setupCurObject.
Tropicallo_GetBramblerSpot:
    sta z:<bramblerSpotX
    lda a:SetupObject::spawnParam,x
    asl a
    asl a
    asl a
    clc
    adc z:<bramblerSpotX
    tax
    lda f:Tropicallo_BramblerSpots,x
    sta z:<bramblerSpotX
    lda f:Tropicallo_BramblerSpots+2,x
    sta z:<bramblerSpotY
    ldx z:<setupCurObject
    rts

Tropicallo_BramblerSpots:
    .word $0158, $0250, $01B8, $0250
    .word $00B8, $0100, $0148, $0100

; State 4: when the sprite script ends: y offsets of pieces 4 and 3 = $A0 / $D0 (also kept as 8.8 in
; params+4 / +6), speeds and stateTimer 0, state 5. In: Y = piece-list offset.
Tropicallo_StartThrow:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @done
    inc a:SetupObject::state,x
    sep #$20
    .a8
    lda #$A0
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::offsetY),y
    lda #$D0
    sta a:.loword(setupPieceLists+PieceList::pieces+$C+SpritePiece::offsetY),y
    rep #$20
    .a16
    stz a:SetupObject::stateTimer,x
    stz a:SetupObject::xSpeed,x
    stz a:SetupObject::ySpeed,x
    lda #$A000
    sta a:SetupObject::params+4,x
    lda #$D000
    sta a:SetupObject::params+6,x
@done:
    clc
    rts

; State 5: unless hit (Tropicallo_TestHit): moves pieces 3 and 4 out (Tropicallo_MovePiecesOut); at frame 6
; instead sets their y offsets to $DE / $C1, the tile low byte of piece 4 to $40, and state $0C
; (Tropicallo_Idle). In: Y = piece-list offset.
Tropicallo_ExtendPieces:
    ldx z:<setupCurObject
    jsr Tropicallo_TestHit
    bcs @done
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0006
    bne @movePieces
    lda #TROPICALLO_IDLE
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    sep #$20
    .a8
    lda #$C1
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::offsetY),y
    lda #$DE
    sta a:.loword(setupPieceLists+PieceList::pieces+$C+SpritePiece::offsetY),y
    lda #$40
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::tile),y
    rep #$20
    .a16
    clc
    rts
@movePieces:
    jsr Tropicallo_MovePiecesOut
@done:
    clc
    rts

; Moves pieces 4 and 3 out: their y offsets are kept as 8.8 in params+4 / +6 with speeds in xSpeed /
; ySpeed (accelerated by $02C0 / $0160 each call); the high bytes go to the pieces' y offset bytes.
; In: X = self, Y = piece-list offset.
Tropicallo_MovePiecesOut:
    lda a:SetupObject::xSpeed,x
    clc
    .a16
    adc #$02C0
    sta a:SetupObject::xSpeed,x
    lda a:SetupObject::ySpeed,x
    clc
    adc #$0160
    sta a:SetupObject::ySpeed,x
    lda a:SetupObject::params+4,x
    clc
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::params+4,x
    lda a:SetupObject::params+6,x
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::params+6,x
    sep #$20
    .a8
    lda a:SetupObject::params+5,x
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::offsetY),y
    lda a:SetupObject::params+7,x
    sta a:.loword(setupPieceLists+PieceList::pieces+$C+SpritePiece::offsetY),y
    rep #$20
    .a16
    rts

; State 6: unless dead (Tropicallo_TestDead). On frame 3 loads attack $1C + spawnParam, params+8 = 0 and
; throws a shot (TropicalloShot_Update, flags $A801, at self, params+0 = self, targetSlot copied, sound $3D).
; When the sprite script ends: pieces 3 and 4 reset (y $DE / $C1, piece 4 tile byte $40) and state $0C;
; $0D instead when params+14 is 0 and the low byte of actionTable (reused as a flag, set by
; Tropicallo_PullPiecesBack) is non-zero. In: Y = piece-list offset.
Tropicallo_ReleaseShot:
    ldx z:<setupCurObject
    jsr Tropicallo_TestDead
    bcs @exit
    lda a:SetupObject::animDelay,x
    bne @checkRelease
    lda a:SetupObject::params+14,x
    beq @throwDone
    .a16
    lda #TROPICALLO_IDLE
    sta a:SetupObject::state,x
    sep #$20
    .a8
    lda #$C1
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::offsetY),y
    lda #$DE
    sta a:.loword(setupPieceLists+PieceList::pieces+$C+SpritePiece::offsetY),y
    lda #$40
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::tile),y
    rep #$20
    .a16
@exit:
    clc
    rts
@throwDone:
    lda #TROPICALLO_IDLE
    sta a:SetupObject::state,x
    sep #$20
    .a8
    lda a:SetupObject::actionTable,x
    beq @resetPieces
    inc a:SetupObject::state,x
@resetPieces:
    lda #$C1
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::offsetY),y
    lda #$DE
    sta a:.loword(setupPieceLists+PieceList::pieces+$C+SpritePiece::offsetY),y
    lda #$40
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::tile),y
    rep #$20
    .a16
@checkRelease:
    lda a:SetupObject::stateTimer,x
    cmp #$0003
    bne @done
    ldx z:<setupCurObject
    lda #$001C
    clc
    adc a:SetupObject::spawnParam,x
    jsl Stub_Stats_LoadAttackRecord
    ldx z:<setupCurObject
    lda a:BossObject::targetSlot,x
    sta z:<throwTargetSlot
    stz a:SetupObject::params+8,x
    lda a:SetupObject::mapX,x
    sta z:<spawnX
    lda a:SetupObject::mapY,x
    sta z:<spawnY
    stx z:<throwOwner
    .i16
    ldy #SETUPOBJ_ANIMATED|SETUPOBJ_UPPER_SLOT|SETUPOBJ_CELL_TILES|$1
    ldx #.loword(TropicalloShot_Update)
    jsr SetupObj_Allocate
    bcs @done
    lda z:<spawnX
    sta a:SetupObject::mapX,x
    lda z:<spawnY
    sta a:SetupObject::mapY,x
    lda z:<throwOwner
    sta a:SetupObject::params,x
    lda z:<throwTargetSlot
    sta a:BossObject::targetSlot,x
    lda #$003D
    ldx #$000F
    jsr Setup_PlaySfx
@done:
    clc
    rts

; State 7: moves pieces 4 and 3 down by 2 / 1 pixels a frame (y offsets grow) until piece 4's y offset
; is $D8 or more, then sprite script $73, state 8. In: Y = piece-list offset.
Tropicallo_LowerPieces:
    ldx z:<setupCurObject
    sep #$20
    .a8
    lda a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::offsetY),y
    clc
    adc #$02
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::offsetY),y
    lda a:.loword(setupPieceLists+PieceList::pieces+$C+SpritePiece::offsetY),y
    clc
    adc #$01
    sta a:.loword(setupPieceLists+PieceList::pieces+$C+SpritePiece::offsetY),y
    rep #$20
    .a16
    lda a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::offsetY-1),y ; word read for its high byte: piece 4's y offset
    cmp #$D800
    bcc @done
    lda #TROPICALLO_END_THROW
    sta a:SetupObject::state,x
    lda #$0073
    jsr SetupObj_SetAnimation
@done:
    clc
    rts

; State 8: when the sprite script ends: state $0B (Tropicallo_Reappear), sizeIndex 0, stateTimer 0.
Tropicallo_EndThrow:
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    bne @done
    .a16
    lda #TROPICALLO_REAPPEAR
    sta a:SetupObject::state,x
    stz a:SetupObject::sizeIndex,x
    stz a:SetupObject::stateTimer,x
@done:
    clc
    rts

; State 9: unless dead, swings pieces 3 and 4 (Tropicallo_SwingPieces) for 24 frames; then
; Tropicallo_CastSpell, state $0C, and the x offsets of pieces 4 and 3 are put back from savedPiece4X /
; savedPiece3X (BossObject bytes $7A/$7B, saved by Tropicallo_Idle), piece 4 tile byte $40.
Tropicallo_SwingPiecesThenCast:
    ldx z:<setupCurObject
    jsr Tropicallo_TestDead
    bcs @done
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bcc @swing
    jsr Tropicallo_CastSpell
    ldx z:<setupCurObject
    lda #TROPICALLO_IDLE
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    lda z:<setupCurPieces
    sec
    sbc #$F800
    tay
    sep #$20
    .a8
    lda a:BossObject::savedPiece4X,x
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::offsetX),y
    lda a:BossObject::savedPiece3X,x
    sta a:.loword(setupPieceLists+PieceList::pieces+$C+SpritePiece::offsetX),y
    lda #$40
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::tile),y
    rep #$20
    .a16
    clc
    rts
@swing:
    jsr Tropicallo_SwingPieces
@done:
    clc
    rts

; Picks a spell word from Tropicallo_SpellWords: entry 0-2 at random when the damage level
; (SetupObj_GetDamageLevel) is 2 or more, else 0-1 when the target has any status bit, else 1-2;
; prepares it (SetupObj_SetSpellTargets) and starts it (Stub_Spell_BeginCast; result 0: Stub_Spell_CastFar
; with X = self & $1FFF). In: X = self. On a live Tropicallo the status test does not see targetSlot:
; SetupObj_GetDamageLevel returns X = 0 (Math_Divide16's 8-bit index loop), so the slot is the word at 7E:00A9.
Tropicallo_CastSpell:
    jsr SetupObj_GetDamageLevel
    .a16
    cmp #$0002
    bcs @badlyHurt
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
    inc a
    bra @pickSpell
@targetHasStatus:
    lda #$0001
    jsr SetupRng_Range
    bra @pickSpell
@badlyHurt:
    lda #$0002
    jsr SetupRng_Range
@pickSpell:
    asl a
    tax
    lda f:Tropicallo_SpellWords,x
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

Tropicallo_SpellWords:
    .word $030B, $011F, $011E

; Swings pieces 3 and 4 sideways: with angle a = params+4 (+$40 per call, 1024 steps), piece 3 x offset =
; 3 sin(a) - 8 and piece 4 x offset = -2 sin(a) - 20 (- 12 with SETUPOBJ_HFLIP); sin(a + $200) is used for
; the second, so the two move in opposite directions on a line, not on a circle. Every 4th frame piece 4's
; tile byte is set to $44 (the value Tropicallo_Idle already wrote). In: X = self, Y = piece-list offset.
Tropicallo_SwingPieces:
    .a16
    lda #$0014
    sta z:<piece4Shift
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_HFLIP
    beq @calcOffsets
    lda #$000C
    sta z:<piece4Shift
@calcOffsets:
    lda a:SetupObject::params+4,x
    jsr Math_Sin
    sta z:<piece3OffsetX
    ldx z:<setupCurObject
    lda a:SetupObject::params+4,x
    clc
    adc #$0200
    jsr Math_Sin
    sta z:<piece4OffsetX
    lda z:<piece3OffsetX
    sta z:<mathOperandA
    lda #$0003
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sec
    sbc #$0008
    sta z:<piece3OffsetX
    lda z:<piece4OffsetX
    sta z:<mathOperandA
    lda #$0002
    sta z:<mathOperandB
    jsr Math_MultiplySigned16
    lda z:<(mathResult+1)
    sec
    sbc z:<piece4Shift
    sta z:<piece4OffsetX
    ldx z:<setupCurObject
    lda a:SetupObject::params+4,x
    clc
    adc #$0040
    sta a:SetupObject::params+4,x
    sep #$20
    .a8
    lda z:<piece4OffsetX
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::offsetX),y
    lda z:<piece3OffsetX
    sta a:.loword(setupPieceLists+PieceList::pieces+$C+SpritePiece::offsetX),y
    rep #$20
    .a16
    lda a:SetupObject::stateTimer,x
    and #$0003
    bne @flashEvery8
    sep #$20
    .a8
    lda #$44
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::tile),y
    rep #$20
    .a16
@flashEvery8:
    lda a:SetupObject::stateTimer,x
    and #$0007
    bne @done
    sep #$20
    .a8
    lda #$44
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::tile),y
    rep #$20
    .a16
@done:
    rts

; State $0A (knock-back): moves pieces 3 and 4 (Tropicallo_MovePiecesFast) until piece 4's y offset is $C2
; or more; then resets them (y $DE / $C1, piece 4 tile byte $40), state 7 and actionTable = 7 (flag read by
; Tropicallo_ReleaseShot), or state $0E (SetupObj_CheckDefeated) when dead. In: Y = piece-list offset.
Tropicallo_PullPiecesBack:
    ldx z:<setupCurObject
    lda a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::offsetY-1),y ; word read for its high byte: piece 4's y offset
    .a16
    cmp #$C200
    bcc @movePieces
    lda #TROPICALLO_LOWER_PIECES
    sta a:SetupObject::state,x
    sta a:SetupObject::actionTable,x
    stz a:SetupObject::stateTimer,x
    sep #$20
    .a8
    lda #$C1
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::offsetY),y
    lda #$DE
    sta a:.loword(setupPieceLists+PieceList::pieces+$C+SpritePiece::offsetY),y
    lda #$40
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::tile),y
    rep #$20
    .a16
    lda a:Actor::status,x
    bpl @done
    lda #TROPICALLO_CHECK_DEFEATED
    sta a:SetupObject::state,x
@done:
    clc
    rts
@movePieces:
    jsr Tropicallo_MovePiecesFast
    clc
    rts

; As Tropicallo_MovePiecesOut with accelerations $0600 / $0400 (the knock-back's fall back).
Tropicallo_MovePiecesFast:
    lda a:SetupObject::xSpeed,x
    clc
    .a16
    adc #$0600
    sta a:SetupObject::xSpeed,x
    lda a:SetupObject::ySpeed,x
    clc
    adc #$0400
    sta a:SetupObject::ySpeed,x
    lda a:SetupObject::params+4,x
    clc
    adc a:SetupObject::xSpeed,x
    sta a:SetupObject::params+4,x
    lda a:SetupObject::params+6,x
    clc
    adc a:SetupObject::ySpeed,x
    sta a:SetupObject::params+6,x
    sep #$20
    .a8
    lda a:SetupObject::params+5,x
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::offsetY),y
    lda a:SetupObject::params+7,x
    sta a:.loword(setupPieceLists+PieceList::pieces+$C+SpritePiece::offsetY),y
    rep #$20
    .a16
    rts

; Carry set when self is dead; then branches into Tropicallo_StartKnockback (inside Tropicallo_TestHit).
; In: X = self, Y = piece-list offset.
Tropicallo_TestDead:
    lda a:Actor::status,x
    bmi Tropicallo_StartKnockback
    clc
    rts

; Carry set (knock-back started) on a hit (SetupObj_TakeHitReaction; SetupObj_TakeEntityOffsetHigh is
; called first and its carry ignored). In: X = self, Y = piece-list offset.
Tropicallo_TestHit:
    jsr SetupObj_TakeEntityOffsetHigh
    jsr SetupObj_TakeHitReaction
    bcc Tropicallo_TestHitDone

; Starts the knock-back: state $0A, limb speeds and position reset, piece 4 tile byte $80. Carry set.
Tropicallo_StartKnockback:
    ldx z:<setupCurObject
    .a16
    lda #TROPICALLO_PULL_PIECES_BACK
    sta a:SetupObject::state,x
    stz a:SetupObject::stateTimer,x
    stz a:SetupObject::animDelay,x
    lda #$EB00
    sta a:SetupObject::xSpeed,x
    lda #$F200
    sta a:SetupObject::ySpeed,x
    lda #$C100
    sta a:SetupObject::params+4,x
    lda #$DE00
    sta a:SetupObject::params+6,x
    sep #$20
    .a8
    lda #$C1
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::offsetY),y
    lda #$DE
    sta a:.loword(setupPieceLists+PieceList::pieces+$C+SpritePiece::offsetY),y
    lda #$80
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::tile),y
    rep #$20
    .a16
    sec

Tropicallo_TestHitDone:
    rts

; State $0B: after 24 frames reappears: state 1, sprite script $74, position = one of 12 spots of
; Tropicallo_ReappearSpots (16 entries of (x, y) per spawnParam) at random.
Tropicallo_Reappear:
    ldx z:<setupCurObject
    lda a:SetupObject::stateTimer,x
    .a16
    cmp #$0018
    bne @done
    lda #TROPICALLO_WAIT_APPEAR
    sta a:SetupObject::state,x
    lda #$0074
    jsr SetupObj_SetAnimation
    lda a:SetupObject::spawnParam,x
    xba
    lsr a
    lsr a
    sta z:<spotTableOffset
    lda #$000B
    jsr SetupRng_Range
    asl a
    asl a
    clc
    adc z:<spotTableOffset
    tax
    lda f:Tropicallo_ReappearSpots,x
    sta z:<reappearX
    lda f:Tropicallo_ReappearSpots+2,x
    sta z:<reappearY
    ldx z:<setupCurObject
    lda z:<reappearX
    sta a:SetupObject::mapX,x
    lda z:<reappearY
    sta a:SetupObject::mapY,x
@done:
    clc
    rts

Tropicallo_ReappearSpots:
    .word $0180, $0260, $0130, $0240, $01D0, $0240, $0180, $0260
    .word $0130, $0240, $01D0, $0240, $0180, $0260, $0130, $0240
    .word $01D0, $0240, $0180, $0260, $0130, $0240, $01D0, $0240
    .word $0000, $0000, $0000, $0000, $0000, $0000, $0000, $0000
    .word $00B0, $00A0, $0140, $00A0, $00B0, $0150, $0150, $0150
    .word $00B0, $00A0, $0140, $00A0, $00B0, $0150, $0150, $0150
    .word $00B0, $00A0, $0140, $00A0, $00B0, $0150, $0150, $0150

; State $0C: unless hit, when thinkDelay has passed: restarts thinkDelay, targetSlot = nearest character;
; for a non-zero spawnParam, a target distance (SetupObj_GetTargetDistance16) of 6 or more and a 1-in-3
; chance: state 9 (swing), params+4 = 0, the x offsets of pieces 4 and 3 saved in savedPiece4X /
; savedPiece3X, piece 4 tile byte $44; else state 6, sprite script $76 (throw).
Tropicallo_Idle:
    ldx z:<setupCurObject
    jsr Tropicallo_TestHit
    bcs @done
    lda a:SetupObject::frameCounter,x
    cmp a:BossObject::thinkDelay,x
    bcc @done
    jsr ScriptedObj_SetThinkDelay
    stz a:SetupObject::frameCounter,x
    stz a:SetupObject::stateTimer,x
    jsr SetupObj_FindNearestCharacter
    ldx z:<setupCurObject
    sta a:BossObject::targetSlot,x
    lda a:SetupObject::spawnParam,x
    beq @startThrow
    lda a:BossObject::targetSlot,x
    jsr SetupObj_GetTargetDistance16
    ldx z:<setupCurObject
    .a16
    cmp #$0006
    bcc @startThrow
    lda #$0002
    jsr SetupRng_Range
    bne @startThrow
    ldx z:<setupCurObject
    lda #TROPICALLO_SWING_PIECES_THEN_CAST
    sta a:SetupObject::state,x
    stz a:SetupObject::params+4,x
    lda z:<setupCurPieces
    sec
    sbc #$F800
    tay
    sep #$20
    .a8
    lda a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::offsetX),y
    sta a:BossObject::savedPiece4X,x
    lda a:.loword(setupPieceLists+PieceList::pieces+$C+SpritePiece::offsetX),y
    sta a:BossObject::savedPiece3X,x
    lda #$44
    sta a:.loword(setupPieceLists+PieceList::pieces+$10+SpritePiece::tile),y
    rep #$20
    .a16
    clc
    rts
@startThrow:
    ldx z:<setupCurObject
    lda #TROPICALLO_RELEASE_SHOT
    sta a:SetupObject::state,x
    lda #$0076
    jsr SetupObj_SetAnimation
@done:
    clc
    rts

; State $0D: unless hit, state 7 when params+8 is set.
Tropicallo_WaitForPieces:
    ldx z:<setupCurObject
    jsr Tropicallo_TestHit
    bcs @done
    lda a:SetupObject::params+8,x
    beq @done
    .a16
    lda #TROPICALLO_LOWER_PIECES
    sta a:SetupObject::state,x
@done:
    clc
    rts

; State $10: SetupObj_DeathFade, then triggers defeatEvent and frees the record.
Tropicallo_FinishDeath:
    ldx z:<setupCurObject
    jsr SetupObj_DeathFade
    bcc @done
    ldx z:<setupCurObject
    lda a:SetupObject::defeatEvent,x
    jsr SetupObj_TriggerEvent
    sec
@done:
    rts
