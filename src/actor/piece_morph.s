; actor/piece_morph.s
; C2:A2E8-C2:A6C5  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Actor_ClearMotionState, Object_FindFreeOrOffscreenSlot, Object_CloneActor
.export Sprite_StepPieceMorph, Sprite_StartPieceMorph

; Clears an actor's motion, animation and display words for Party_InitCharacter: most words of
; +$06-$59 (not +$0C/$0E, +$24-$2B, +$32-$35, +$3A-$3F), effectState, framePieceCount / effectPieceCount,
; colorCycle, colorCycle2 and pendingSpellHit; animKey = $FF so the next frame looks its script up.
; In: X = actor (16-bit). Leaves 16-bit A. RTL.
Actor_ClearMotionState:
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(actors+Actor::xSpeed),x
    sta a:.loword(actors+Actor::zSpeed),x
    sta a:.loword(actors+Actor::moveTimer),x
    sta a:.loword(actors+Actor::facing),x
    sta a:.loword(actors+Actor::animDelay),x
    sta a:.loword(actors+20),x
    sta a:.loword(actors+Actor::animScriptPos),x
    sta a:.loword(actors+Actor::animScriptStart),x
    sta a:.loword(actors+Actor::chargeGauge),x
    sta a:.loword(actors+Actor::actionKind),x
    sta a:.loword(actors+30),x
    sta a:.loword(actors+Actor::screenX),x
    sta a:.loword(actors+Actor::screenY),x
    sta a:.loword(actors+Actor::controllerMask),x
    sta a:.loword(actors+Actor::trailHitMask),x
    sta a:.loword(actors+Actor::animKey),x
    sta a:.loword(actors+Actor::moveSkipDelay),x
    sta a:.loword(actors+56),x
    sta a:.loword(actors+Actor::animStep),x
    sta a:.loword(actors+Actor::scriptedActionPending),x
    sta a:.loword(actors+Actor::entityFlags),x
    sta a:.loword(actors+Actor::height+1),x
    sta a:.loword(actors+Actor::groundEffect),x
    sta a:.loword(actors+Actor::returnTileFlag),x
    sta a:.loword(actors+Actor::groundTile),x
    sta a:.loword(actors+Actor::contactLatches),x
    sta a:.loword(actors+Actor::charOffsets),x
    sta a:.loword(actors+Actor::charOffsets+2),x
    sta a:.loword(actors+Actor::charOffsets+4),x
    sta a:.loword(actors+Actor::charOffsets+6),x
    sta a:.loword(actors+Actor::charOffsets+8),x
    sta a:.loword(actors+Actor::effectState),x
    sta a:.loword(actors+Actor::framePieceCount),x
    sta a:.loword(actors+Actor::colorCycle),x
    sta a:.loword(actors+Actor::colorCycle2),x
    sta a:.loword(actors+Actor::pendingSpellHit),x
    lda #ANIM_KEY_RESTART
    sta a:.loword(actors+Actor::animKey),x
    rtl

; Finds a slot for a cloned object (only when mapEntityMode bit 7): from slot 5 down to 3, the first
; that is free, or (not X itself) has screenX outside -32..287 or screenY outside -32..255.
; In: X = source actor, 8-bit A, 16-bit X/Y. Out: carry set = found, Y = slot; cloneSourceActor = X
; once an occupied slot has been tested (not set when slot 5 is free or the mode bit is clear). A is 8-bit
; on return, except 16-bit when an occupied off-screen slot is taken. RTL.
Object_FindFreeOrOffscreenSlot:
    clc
    bit z:mapEntityMode
    bpl @notFound
    .i16
    ldy #$0A00
@nextSlot:
    lda a:.loword(actors+Actor::slotState),y
    beq @found
    rep #$20
    .a16
    stx z:cloneSourceActor
    cpy z:cloneSourceActor
    beq @skipSlot
    lda a:.loword(actors+Actor::screenX),y
    cmp #$0120
    bcc @testY
    cmp #$FFE0
    bcc @found
@testY:
    lda a:.loword(actors+Actor::screenY),y
    cmp #$0100
    bcc @skipSlot
    cmp #$FFE0
    bcc @found
@skipSlot:
    tya
    sec
    sbc #.sizeof(Actor)
    tay
    sep #$20
    .a8
    cpy #3*.sizeof(Actor)
    bcs @nextSlot
@notFound:
    rtl
@found:
    sec
    rtl

; Copies actor X to slot Y with MVN except +$6C-$6F and +$86-$8B; Y's oamAttr keeps its low nibble
; (palette) and takes X's high nibble; then resets Y's animKey ($FF), colorCycle, colorCycle2, piece
; counts, actionKind, moveTimer, aiMoveFrames and aiWaitAnimEnd. In: 16-bit X/Y. Out: X = Y (the new slot), DB = $7E
; (MVN), 8-bit A. RTL.
Object_CloneActor:
    rep #$20
    .a16
    phx
    phy
    txa
    ora #$E000
    tax
    tya
    ora #$E000
    tay
    lda #$006B
    mvn $7E0000,$7E0000
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    lda #$0015
    mvn $7E0000,$7E0000
    tya
    clc
    adc #$0006
    tay
    txa
    clc
    adc #$0006
    tax
    lda #$0173
    mvn $7E0000,$7E0000
    ply
    plx
    sep #$20
    .a8
    lda a:.loword(actors+Actor::oamAttr),x
    and #$F0
    sta z:clonePriorityBits
    lda a:.loword(actors+Actor::oamAttr),y
    and #$0F
    ora z:clonePriorityBits
    sta a:.loword(actors+Actor::oamAttr),y
    lda #ANIM_KEY_RESTART
    sta a:.loword(actors+Actor::animKey),y
    tyx
    stz a:.loword(actors+Actor::colorCycle2),x
    stz a:.loword(actors+Actor::colorCycle),x
    stz a:.loword(actors+Actor::framePieceCount),x
    stz a:.loword(actors+Actor::effectPieceCount),x
    stz a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::moveTimer),x
    stz a:.loword(actors+Actor::aiWaitAnimEnd),x
    stz a:.loword(actors+Actor::aiMoveFrames),x
    rtl

; Steps a piece morph one frame: each of the spritePieceBuffers+$60 pieces of effectPieces moves by its
; whole step (buffer +0/+1) and its fraction accumulators (+2/+3, add +$32/+$33) wrap at the frame
; count (+$61), moving the piece one more pixel the way of the sign bytes (+$30/+$31).
; In: X = actor, 16-bit X, buffer = spritePieceBuffers + X/2. X preserved, 8-bit A. RTL.
Sprite_StepPieceMorph:
    rep #$20
    .a16
    phx
    txa
    lsr a
    tay
    lda a:.loword(spritePieceBuffers+96),y
    sta z:morphPiecesLeft
    sep #$20
    .a8
    lda z:morphPiecesLeft
    bne @nextPiece
    plx
    rtl
@nextPiece:
    lda a:.loword(spritePieceBuffers),y
    clc
    adc a:.loword(actors+Actor::effectPieces),x
    sta a:.loword(actors+Actor::effectPieces),x
    lda a:.loword(spritePieceBuffers+1),y
    clc
    adc a:.loword(actors+Actor::effectPieces+1),x
    sta a:.loword(actors+Actor::effectPieces+1),x
    lda a:.loword(spritePieceBuffers+2),y
    clc
    adc a:.loword(spritePieceBuffers+50),y
    cmp z:morphStepModulus
    bcc @storeFractionX
    sbc z:morphStepModulus
    sta a:.loword(spritePieceBuffers+2),y
    lda a:.loword(spritePieceBuffers+48),y
    bmi @stepLeft
    inc a:.loword(actors+Actor::effectPieces),x
    bra @stepY
@stepLeft:
    dec a:.loword(actors+Actor::effectPieces),x
    bra @stepY
@storeFractionX:
    sta a:.loword(spritePieceBuffers+2),y
@stepY:
    lda a:.loword(spritePieceBuffers+3),y
    clc
    adc a:.loword(spritePieceBuffers+51),y
    cmp z:morphStepModulus
    bcc @storeFractionY
    sbc z:morphStepModulus
    sta a:.loword(spritePieceBuffers+3),y
    lda a:.loword(spritePieceBuffers+49),y
    bmi @stepUp
    inc a:.loword(actors+Actor::effectPieces+1),x
    bra @advance
@stepUp:
    dec a:.loword(actors+Actor::effectPieces+1),x
    bra @advance
@storeFractionY:
    sta a:.loword(spritePieceBuffers+3),y
@advance:
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    dec z:morphPiecesLeft
    bne @nextPiece
    plx
    rtl

; Starts a piece morph for Actor_BuildWeaponPieces. In: spriteActor. effectKind < 5:
; Sprite_SetupPieceMorph; else animDelay = 0, pieceAnimFlags = $40 and pieceAnimCount =
; effectPieceCount - 4 (at least 0). Out: X = spriteActor. 8-bit A. RTL.
Sprite_StartPieceMorph:
    ldx z:spriteActor
    lda a:.loword(actors+Actor::effectKind),x
    .a8
    cmp #$05
    bcs @kind5Up
    jsr Sprite_SetupPieceMorph
    ldx z:spriteActor
    rtl
@kind5Up:
    stz a:.loword(actors+Actor::animDelay),x
    lda #$40
    sta a:.loword(actors+Actor::pieceAnimFlags),x
    lda a:.loword(actors+Actor::effectPieceCount),x
    sec
    sbc #$04
    bpl @storeCount
    lda #$00
@storeCount:
    sta a:.loword(actors+Actor::pieceAnimCount),x
    rtl

; Sets up a piece morph toward the first frame of the effect script (effectScriptPtr, bank $D1,
; commands skipped by AnimScript_SkipCommand; $FF there returns at once with carry set). The frame's
; piece list (weaponPieceTable) gives the target offsets (7-bit signed, doubled when header bit 4, mirrored by the
; frame byte's flips) into spritePieceBuffers + X/2; extra start pieces keep their own position.
; Sets buffer +$60 = actor's piece count, +$61 = frames (animDelay * 5 + 5), pieceAnimFlags = $80,
; and per piece the step, fraction and signs (Sprite_ComputePieceStep). In: X = spriteActor (16-bit).
; Leaves 8-bit A. RTS.
Sprite_SetupPieceMorph:
    rep #$20
    .a16
    lda #$00D1
    sta z:morphScriptPtr+2
    lda a:.loword(actors+Actor::effectScriptPtr),x
    sta z:morphScriptPtr
@skipCommands:
    sep #$20
    .a8
    lda [morphScriptPtr]
    bpl @frameByte
    jsr AnimScript_SkipCommand
    bra @skipCommands
@frameByte:
    rep #$20
    .a16
    lda [morphScriptPtr]
    sep #$20
    .a8
    asl a
    sta z:morphFrameByte
    xba
    rep #$20
    .a16
    and #$00FF
    asl a
    adc a:.loword(actors+Actor::weaponPieceTable),x
    sta z:spriteFramePtr
    lda [spriteFramePtr]
    sta z:spriteFramePtr
    sep #$20
    .a8
    stz z:morphPieceFlags
    lda [spriteFramePtr]
    sta z:morphListHeader
    asl a
    asl a
    sta z:morphListFlags
    lda z:morphListHeader
    and #$0F
    sta z:morphTargetCount
    bne @scanTargets
    rts
@scanTargets:
    asl a
    asl a
    rep #$20
    .a16
    and #$00FF
    tax
    inc z:spriteFramePtr
@scanEntry:
    lda [spriteFramePtr]
    bit #$0080
    bne @runEntry
    inc z:spriteFramePtr
    dex
    bne @scanEntry
    beq @listStart
@runEntry:
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    bit #$0040
    beq @plainRun
    and #$003F
    tay
@countFlaggedRun:
    dex
    beq @listStart
    dey
    bmi @scanEntry
    bra @countFlaggedRun
@plainRun:
    and #$003F
    tay
@countPlainRun:
    dex
    beq @listStart
    dey
    bpl @countPlainRun
    bmi @scanEntry
@listStart:
    rep #$30
    .i16
    ldx z:spriteActor
    lda a:.loword(actors+Actor::effectPieceCount),x
    and #$000F
    pha
    lda z:morphTargetCount
    and #$000F
    tay
    sta z:morphTargetCountCopy
    lda z:morphFrameByte
    and #$00C0
    sta z:morphFlipFlags
    txa
    lsr a
    tax
    pla
    sep #$20
    .a8
    cmp z:morphTargetCount
    beq @nextTargetPiece
    bcc @nextTargetPiece
    sbc z:morphTargetCount
@skipExtra:
    inx
    inx
    inx
    inx
    dec a
    bne @skipExtra
@nextTargetPiece:
    rep #$20
    .a16
    lda [spriteFramePtr]
    inc z:spriteFramePtr
    inc z:spriteFramePtr
    sep #$20
    .a8
    xba
    asl a
    ror z:morphPieceFlags
    xba
    asl a
    ror z:morphPieceFlags
    cmp #$80
    bcc @positiveY
    bit z:morphListFlags
    bvs @negativeYScaled
    ror a
@negativeYScaled:
    clc
    bit z:morphFlipFlags
    bmi @mirrorY
    bpl @decodeX
@positiveY:
    bit z:morphListFlags
    bvs @positiveYScaled
    lsr a
@positiveYScaled:
    clc
    bit z:morphFlipFlags
    bpl @decodeX
@mirrorY:
    clc
    adc #$0F
    eor #$FF
@decodeX:
    xba
    bpl @positiveX
    bit z:morphListFlags
    bvs @negativeXScaled
    sec
    ror a
@negativeXScaled:
    clc
    bit z:morphFlipFlags
    bvs @mirrorX
    bvc @storePiece
@positiveX:
    bit z:morphListFlags
    bvs @positiveXScaled
    lsr a
@positiveXScaled:
    clc
    bit z:morphFlipFlags
    bvc @storePiece
@mirrorX:
    clc
    adc #$0F
    eor #$FF
@storePiece:
    rep #$20
    .a16
    sta a:.loword(spritePieceBuffers),x
    inx
    inx
    inx
    inx
    dey
    bne @nextTargetPiece
    ldx z:spriteActor
    txa
    lsr a
    tay
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectPieceCount),x
    and #$0F
    cmp z:morphTargetCount
    beq @storePieceCount
    bcs @storePieceCount
    sta z:morphTargetCount
@storePieceCount:
    sta a:.loword(spritePieceBuffers+96),y
    lda a:.loword(actors+Actor::animDelay),x
    sta z:morphDelay
    asl a
    asl a
    adc z:morphDelay
    adc #$05
    sta z:morphStepDivisor
    sta a:.loword(spritePieceBuffers+97),y
    lda #$80
    sta a:.loword(actors+Actor::pieceAnimFlags),x
    lda a:.loword(spritePieceBuffers+96),y
    cmp z:morphTargetCount
    beq @nextStep
    bcc @nextStep
    sbc z:morphTargetCount
    sta z:morphExtraPieces
    phx
    phy
@copyExtraPiece:
    lda a:.loword(actors+Actor::effectPieces),x
    sta a:.loword(spritePieceBuffers),y
    lda a:.loword(actors+Actor::effectPieces+1),x
    sta a:.loword(spritePieceBuffers+1),y
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    dec z:morphExtraPieces
    bne @copyExtraPiece
    ply
    plx
@nextStep:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::effectPieces),x
    sta z:morphDelta
    lda a:.loword(spritePieceBuffers),y
    jsr Sprite_ComputePieceStep
    rep #$20
    sta a:.loword(spritePieceBuffers),y
    lda z:morphStepFraction
    sta a:.loword(spritePieceBuffers+2),y
    sta a:.loword(spritePieceBuffers+50),y
    lda z:morphDelta
    sta a:.loword(spritePieceBuffers+48),y
    sep #$20
    .a8
    iny
    iny
    iny
    iny
    inx
    inx
    inx
    inx
    dec z:morphTargetCount
    bne @nextStep
    rts

; Divides one piece's target - start distance by morphStepDivisor for x and y. In: A (16-bit) =
; target x / y, morphDelta = start x / y. Out: A = signed whole steps (x low, y high), morphDelta =
; signed distances (x, y), morphStepFraction = remainders. 8-bit A mode. RTS.
Sprite_ComputePieceStep:
    sep #$20
    .a8
    sec
    sbc z:morphDelta
    sta z:morphDelta
    bpl @divideX
    eor #$FF
    inc a
@divideX:
    sta f:WRDIVL
    lda #$00
    sta f:WRDIVH
    lda z:morphStepDivisor
    sta f:WRDIVB
    xba
    sec
    sbc z:morphDelta+1
    sta z:morphDelta+1
    bpl @divideY
    eor #$FF
    inc a
@divideY:
    pha
    nop
    nop
    lda f:RDDIVL
    sta z:morphStepX
    lda f:RDMPYL
    sta z:morphStepFraction
    pla
    sta f:WRDIVL
    lda #$00
    sta f:WRDIVH
    lda z:morphStepDivisor
    sta f:WRDIVB
    lda z:morphStepX
    bit z:morphDelta
    bpl @haveStepX
    eor #$FF
    inc a
@haveStepX:
    xba
    nop
    nop
    nop
    nop
    lda f:RDMPYL
    sta z:morphStepFraction+1
    lda f:RDDIVL
    bit z:morphDelta+1
    bpl @haveStepY
    eor #$FF
    inc a
@haveStepY:
    xba
    rts

; ply drops the return address of the AnimScript_SkipCommand call, then sec / rts: the caller
; (Sprite_SetupPieceMorph) itself returns at once with carry set (ignored by Sprite_StartPieceMorph).
AnimScript_DropCaller:
    ply
    sec
    rts

; Skips one animation-script command: 1 byte for $80-$AF, 2 for $B0-$EF, 3 for $F0-$F7, 4 for
; $F8-$FE, added to the pointer at DP $00 (morphScriptPtr); $FF goes to AnimScript_DropCaller.
; In: A = command (8-bit). Leaves 16-bit A. RTS.
AnimScript_SkipCommand:
    .a8
    cmp #$FF
    beq AnimScript_DropCaller
    cmp #$B0
    bcs @notOneByte
    lda #$01
    bra @advance
@notOneByte:
    cmp #$F0
    bcs @notTwoByte
    lda #$02
    bra @advance
@notTwoByte:
    cmp #$F8
    bcs @fourBytes
    lda #$03
    bra @advance
@fourBytes:
    lda #$04
@advance:
    rep #$20
    .a16
    and #$0007
    clc
    adc z:animScriptPtr
    sta z:animScriptPtr
    rts
